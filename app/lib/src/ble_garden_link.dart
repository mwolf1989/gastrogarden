import 'dart:async';
import 'dart:convert';

import 'package:flutter_reactive_ble/flutter_reactive_ble.dart';

import 'garden_link.dart';
import 'models.dart';
import 'protocol.dart';

final _ble = FlutterReactiveBle();

/// Schreiben/Lesen scheiterte, meist weil das Handy noch nicht gekoppelt ist.
class PairingRequired implements Exception {
  PairingRequired(this.detail);
  final String detail;

  @override
  String toString() =>
      'Das Handy ist nicht mit dem Garten gekoppelt. Halte die Taste am Gerät '
      '3 Sekunden gedrückt, bis die LED schnell blinkt, und versuche es erneut.';
}

/// Das Gerät hat einen Befehl abgelehnt (Antwort mit "ok": false).
class DeviceRejected implements Exception {
  DeviceRejected(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Ein beim Scannen gefundener Garten.
class FoundGarden {
  const FoundGarden(this.id, this.name, this.rssi);
  final String id;
  final String name;
  final int rssi;
}

/// Zustand des Bluetooth-Adapters, z. B. um "Bluetooth einschalten" anzuzeigen.
Stream<BleStatus> get bleStatus => _ble.statusStream;

/// Sucht nach Gärten, die den Smart-Garden-Service bewerben.
Stream<FoundGarden> scanForGardens() => _ble
    .scanForDevices(
      withServices: [Uuid.parse(serviceUuid)],
      scanMode: ScanMode.lowLatency,
    )
    .map(
      (d) => FoundGarden(
        d.id,
        d.name.isEmpty ? advertisedNamePrefix : d.name,
        d.rssi,
      ),
    );

/// Verbindung zu einem echten Garten über Bluetooth LE.
class BleGardenLink extends GardenLink {
  BleGardenLink._(this.id, this.name);

  final String id;
  @override
  final String name;

  StreamSubscription<ConnectionStateUpdate>? _conn;
  StreamSubscription<List<int>>? _notify;
  final _changed = StreamController<void>.broadcast();
  final _closed = Completer<void>();

  /// Verbindet, handelt die MTU aus und abonniert Status-Notifications.
  static Future<BleGardenLink> connect(
    FoundGarden garden, {
    Duration timeout = const Duration(seconds: 15),
  }) async {
    final link = BleGardenLink._(garden.id, garden.name);
    final ready = Completer<void>();
    link._conn = _ble
        .connectToDevice(
          id: garden.id,
          servicesWithCharacteristicsToDiscover: {
            Uuid.parse(serviceUuid): [
              for (final c in [
                statusUuid,
                commandUuid,
                scheduleUuid,
                historyUuid,
                settingsUuid,
              ])
                Uuid.parse(c),
            ],
          },
          connectionTimeout: timeout,
        )
        .listen(
          (u) {
            if (u.connectionState == DeviceConnectionState.connected &&
                !ready.isCompleted) {
              ready.complete();
            } else if (u.connectionState ==
                DeviceConnectionState.disconnected) {
              if (!ready.isCompleted) {
                ready.completeError(
                  u.failure?.message ?? 'Verbindung fehlgeschlagen',
                );
              }
              link._markClosed();
            }
          },
          onError: (Object e) {
            if (!ready.isCompleted) ready.completeError(e);
            link._markClosed();
          },
        );

    try {
      await ready.future.timeout(timeout);
      try {
        await _ble.requestMtu(deviceId: garden.id, mtu: requestedMtu);
      } catch (_) {
        // iOS handelt die MTU selbst aus; Fehler hier sind unkritisch.
      }
      link._notify = _ble
          .subscribeToCharacteristic(link._char(statusUuid))
          .listen((_) => link._changed.add(null), onError: (_) {});
      try {
        await link.syncTime();
      } catch (e) {
        // Status ist auch ungekoppelt lesbar; die Oberfläche zeigt den Hinweis.
        link.setupError = e;
      }
      return link;
    } catch (_) {
      await link.close();
      rethrow;
    }
  }

  QualifiedCharacteristic _char(String uuid) => QualifiedCharacteristic(
    serviceId: Uuid.parse(serviceUuid),
    characteristicId: Uuid.parse(uuid),
    deviceId: id,
  );

  Future<Map<String, dynamic>> _readJson(String uuid) async {
    final bytes = await _ble.readCharacteristic(_char(uuid));
    final decoded = jsonDecode(utf8.decode(bytes));
    if (decoded is! Map) throw const FormatException('JSON-Objekt erwartet');
    return decoded.cast<String, dynamic>();
  }

  Future<void> _writeJson(String uuid, Map<String, dynamic> value) async {
    try {
      await _ble.writeCharacteristicWithResponse(
        _char(uuid),
        value: utf8.encode(jsonEncode(value)),
      );
    } catch (e) {
      // Command, Schedule und Settings verlangen eine gekoppelte Verbindung.
      // Ein neues Handy darf nur im Kopplungsmodus koppeln.
      throw PairingRequired('$e');
    }
  }

  /// Das Gerät nimmt jeden Write an und meldet das Ergebnis getrennt.
  void _check(CommandResult? r, String cmd) {
    if (r != null && r.cmd == cmd && !r.ok) {
      throw DeviceRejected(r.err ?? 'Gerät hat "$cmd" abgelehnt');
    }
  }

  void _markClosed() {
    if (!_closed.isCompleted) _closed.complete();
  }

  @override
  Stream<void> get statusChanged => _changed.stream;

  @override
  Future<void> get disconnected => _closed.future;

  @override
  Future<GardenStatus> readStatus() async =>
      GardenStatus.fromJson(await _readJson(statusUuid));

  @override
  Future<void> command(Map<String, dynamic> cmd) async {
    await _writeJson(commandUuid, cmd);
    final r = await _readJson(commandUuid);
    _check(CommandResult.fromJson(r), '${cmd['cmd']}');
  }

  @override
  Future<Schedule> readSchedule() async =>
      Schedule.fromJson(await _readJson(scheduleUuid));

  @override
  Future<void> writeSchedule(Schedule schedule) async {
    await _writeJson(scheduleUuid, schedule.toJson());
    _check((await readStatus()).last, 'schedule');
  }

  @override
  Future<Map<String, dynamic>> readSettings() async {
    try {
      return await _readJson(settingsUuid);
    } on FormatException {
      rethrow;
    } catch (e) {
      throw PairingRequired('$e');
    }
  }

  @override
  Future<void> writeSettings(Map<String, dynamic> settings) async {
    await _writeJson(settingsUuid, settings);
    _check((await readStatus()).last, 'settings');
  }

  @override
  Future<HistoryPage> readHistoryPage({
    required int hours,
    required int page,
  }) async {
    await command({'cmd': 'history', 'hours': hours, 'page': page});
    return HistoryPage.fromJson(await _readJson(historyUuid));
  }

  @override
  Future<void> close() async {
    await _notify?.cancel();
    await _conn?.cancel(); // Beendet die BLE-Verbindung.
    await _changed.close();
    _markClosed();
  }
}
