import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_reactive_ble/flutter_reactive_ble.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../ble_garden_link.dart';
import '../garden_link.dart';

const _lastIdKey = 'last_garden_id';
const _lastNameKey = 'last_garden_name';

/// Startseite: Gärten in der Nähe suchen, verbinden oder Demo starten.
class ConnectScreen extends StatefulWidget {
  const ConnectScreen({
    super.key,
    required this.onConnected,
    this.enableBle = true,
  });

  final bool enableBle;

  final void Function(GardenLink link) onConnected;

  @override
  State<ConnectScreen> createState() => _ConnectScreenState();
}

class _ConnectScreenState extends State<ConnectScreen> {
  /// Bluetooth gibt es nur in den Handy-Apps, nicht in der Web-Vorschau.
  bool get _bleSupported =>
      widget.enableBle &&
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  BleStatus _status = BleStatus.unknown;
  StreamSubscription<BleStatus>? _statusSub;
  StreamSubscription<FoundGarden>? _scanSub;
  final _found = <String, FoundGarden>{};
  bool _scanning = false;
  String? _connectingId;
  String? _error;
  FoundGarden? _last;

  @override
  void initState() {
    super.initState();
    _loadLast();
    if (_bleSupported) _startBle();
  }

  Future<void> _startBle() async {
    // iOS fragt beim ersten Zugriff selbst; Android 12+ braucht eine Laufzeit-Abfrage.
    if (defaultTargetPlatform == TargetPlatform.android) {
      await [
        Permission.bluetoothScan,
        Permission.bluetoothConnect,
        Permission.locationWhenInUse, // nur Android 11 und älter relevant
      ].request();
    }
    if (!mounted) return;
    _statusSub = bleStatus.listen((s) {
      setState(() => _status = s);
      if (s == BleStatus.ready && !_scanning && _found.isEmpty) _scan();
    });
  }

  Future<void> _loadLast() async {
    try {
      final p = await SharedPreferences.getInstance();
      final id = p.getString(_lastIdKey);
      if (id != null && mounted) {
        setState(
          () => _last = FoundGarden(id, p.getString(_lastNameKey) ?? id, 0),
        );
      }
    } catch (_) {}
  }

  void _scan() {
    _scanSub?.cancel();
    setState(() {
      _found.clear();
      _scanning = true;
      _error = null;
    });
    _scanSub = scanForGardens().listen(
      (g) => setState(() => _found[g.id] = g),
      onError: (Object e) => setState(() {
        _scanning = false;
        _error = 'Suche fehlgeschlagen: $e';
      }),
    );
    Timer(const Duration(seconds: 12), _stopScan);
  }

  void _stopScan() {
    _scanSub?.cancel();
    _scanSub = null;
    if (mounted) setState(() => _scanning = false);
  }

  Future<void> _connect(FoundGarden g) async {
    _stopScan();
    setState(() {
      _connectingId = g.id;
      _error = null;
    });
    try {
      final link = await BleGardenLink.connect(g);
      final p = await SharedPreferences.getInstance();
      await p.setString(_lastIdKey, g.id);
      await p.setString(_lastNameKey, g.name);
      widget.onConnected(link);
    } catch (e) {
      if (mounted) {
        setState(() => _error = 'Verbindung zu ${g.name} fehlgeschlagen: $e');
      }
    } finally {
      if (mounted) setState(() => _connectingId = null);
    }
  }

  @override
  void dispose() {
    _statusSub?.cancel();
    _scanSub?.cancel();
    super.dispose();
  }

  String? get _statusHint => switch (_status) {
    BleStatus.ready => null,
    BleStatus.poweredOff => 'Bluetooth ist ausgeschaltet. Bitte einschalten.',
    BleStatus.unauthorized =>
      'Die App darf Bluetooth nicht nutzen. Bitte in den Einstellungen erlauben.',
    BleStatus.locationServicesDisabled =>
      'Standortdienste sind aus. Android braucht sie für die Bluetooth-Suche.',
    BleStatus.unsupported => 'Dieses Gerät unterstützt kein Bluetooth LE.',
    BleStatus.unknown => 'Bluetooth wird geprüft …',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final devices = _found.values.toList()
      ..sort((a, b) => b.rssi.compareTo(a.rssi));
    return Scaffold(
      appBar: AppBar(title: const Text('Smart Garden')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Icon(Icons.local_florist, size: 72, color: theme.colorScheme.primary),
          const SizedBox(height: 8),
          Text(
            'Garten verbinden',
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 4),
          Text(
            'Halte das Handy in die Nähe deines Gartens. Er erscheint hier automatisch.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          if (!_bleSupported)
            const _Hint(
              icon: Icons.info_outline,
              text:
                  'Bluetooth geht nur in der Android- und iOS-App. '
                  'Hier kannst du die App mit dem Demo-Garten ausprobieren.',
            )
          else if (_statusHint != null)
            _Hint(icon: Icons.bluetooth_disabled, text: _statusHint!),
          if (_error != null)
            _Hint(icon: Icons.error_outline, text: _error!, error: true),
          if (_bleSupported && _status == BleStatus.ready) ...[
            if (_last != null && !_found.containsKey(_last!.id))
              Card(
                child: ListTile(
                  leading: const Icon(Icons.history),
                  title: Text(_last!.name),
                  subtitle: const Text('Zuletzt verbunden'),
                  trailing: _connectingId == _last!.id
                      ? const SizedBox.square(
                          dimension: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.chevron_right),
                  onTap: _connectingId == null ? () => _connect(_last!) : null,
                ),
              ),
            for (final g in devices)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.yard),
                  title: Text(g.name),
                  subtitle: Text('Signal ${g.rssi} dBm'),
                  trailing: _connectingId == g.id
                      ? const SizedBox.square(
                          dimension: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.chevron_right),
                  onTap: _connectingId == null ? () => _connect(g) : null,
                ),
              ),
            const SizedBox(height: 8),
            if (_scanning)
              const Column(
                children: [
                  LinearProgressIndicator(),
                  SizedBox(height: 8),
                  Text('Suche Gärten in der Nähe …'),
                ],
              )
            else
              OutlinedButton.icon(
                onPressed: _scan,
                icon: const Icon(Icons.search),
                label: Text(
                  devices.isEmpty ? 'Erneut suchen' : 'Nochmal suchen',
                ),
              ),
          ],
          const SizedBox(height: 24),
          FilledButton.tonalIcon(
            onPressed: () => widget.onConnected(DemoGardenLink()),
            icon: const Icon(Icons.play_arrow),
            label: const Text('Demo-Garten ausprobieren'),
          ),
        ],
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint({required this.icon, required this.text, this.error = false});
  final IconData icon;
  final String text;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      color: error ? cs.errorContainer : cs.secondaryContainer,
      child: ListTile(leading: Icon(icon), title: Text(text)),
    );
  }
}
