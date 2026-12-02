import 'dart:async';
import 'dart:math' as math;

import 'models.dart';
import 'posix_tz.dart';

/// Verbindung zu einem Garten. Es gibt eine echte BLE-Umsetzung
/// ([BleGardenLink]) und eine simulierte ([DemoGardenLink]) zum Ausprobieren
/// ohne Hardware.
abstract class GardenLink {
  /// Anzeigename des Geräts.
  String get name;

  /// Fehler beim Einrichten nach dem Verbinden (z. B. Uhrzeit setzen ohne
  /// Kopplung). Die Verbindung steht trotzdem.
  Object? setupError;

  /// Feuert, wenn sich der Status auf dem Gerät geändert hat.
  Stream<void> get statusChanged;

  /// Feuert einmal, wenn die Verbindung abbricht.
  Future<void> get disconnected;

  Future<GardenStatus> readStatus();
  Future<void> command(Map<String, dynamic> cmd);
  Future<Schedule> readSchedule();
  Future<void> writeSchedule(Schedule schedule);
  Future<Map<String, dynamic>> readSettings();
  Future<void> writeSettings(Map<String, dynamic> settings);

  /// Lädt eine Seite des Verlaufs (wählt die Seite per Befehl, liest dann).
  Future<HistoryPage> readHistoryPage({required int hours, required int page});

  Future<void> close();

  /// Lädt den kompletten Verlauf über alle Seiten.
  Future<List<HistoryPoint>> readHistory({int hours = 24}) async {
    final first = await readHistoryPage(hours: hours, page: 0);
    final points = [...first.points];
    for (var p = 1; p < first.pages; p++) {
      points.addAll((await readHistoryPage(hours: hours, page: p)).points);
    }
    return points;
  }

  /// Setzt Uhrzeit und Zeitzone des Geräts auf die des Handys.
  Future<void> syncTime() => command({
    'cmd': 'time',
    'epoch': DateTime.now().millisecondsSinceEpoch ~/ 1000,
    'tz': posixTz(),
  });
}

/// Simulierter Garten (schlanke Hardware: ein Lichtkanal, Luft- und
/// Wassertemperatur, Luftfeuchte, Schwimmer "Wasser leer"; keine Pumpe).
class DemoGardenLink extends GardenLink {
  DemoGardenLink() {
    _seedHistory();
    _timer = Timer.periodic(const Duration(seconds: 2), (_) => _tick());
  }

  @override
  String get name => 'Demo-Garten';

  final _changed = StreamController<void>.broadcast();
  final _closed = Completer<void>();
  late final Timer _timer;
  final _rnd = math.Random(7);
  final _history = <HistoryPoint>[];
  final _start = DateTime.now();

  Schedule _schedule = Schedule.defaults;
  Map<String, dynamic> _settings = {
    'name': 'Demo-Garten',
    'plant_profile': 'kraeuter',
    'wifi_ssid': '',
  };
  LightState _light = const LightState(
    on: true,
    brightnessPct: 80,
    mode: ControlMode.auto,
  );

  /// Wasserstand in Litern (GN 1/6: ca. 1,6 l). Der Schwimmer meldet "leer"
  /// unter 0,2 l.
  double _waterL = 0.5;
  int _historyHours = 24;
  int _historyPage = 0;

  @override
  Stream<void> get statusChanged => _changed.stream;

  @override
  Future<void> get disconnected => _closed.future;

  bool _lightScheduledOn(DateTime t) {
    final now = t.hour * 60 + t.minute;
    final on = _schedule.lightOn.minutes, off = _schedule.lightOff.minutes;
    return on <= off ? now >= on && now < off : now >= on || now < off;
  }

  Sensors _sensorsAt(DateTime t, {required bool lightOn}) {
    final h = t.hour + t.minute / 60;
    final day = math.sin((h - 6) / 24 * 2 * math.pi);
    final noise = _rnd.nextDouble() - 0.5;
    double r1(double v) => (v * 10).roundToDouble() / 10;
    return Sensors(
      airTempC: r1(21 + 2.5 * day + (lightOn ? 1.0 : 0) + noise * 0.3),
      humidityPct: (58 - 8 * day + noise * 2).roundToDouble(),
      waterEmpty: _waterL < 0.2,
      waterTempC: r1(19 + 1.2 * day),
    );
  }

  void _seedHistory() {
    final now = DateTime.now();
    for (var i = 48 * 6; i >= 0; i--) {
      final t = now.subtract(Duration(minutes: i * 10));
      final s = _sensorsAt(t, lightOn: _lightScheduledOn(t));
      _history.add(
        HistoryPoint(t, {
          'air_temp_c': s.airTempC,
          'humidity_pct': s.humidityPct,
          'water_temp_c': s.waterTempC,
          'water_ok': 1,
          'light_pct': _lightScheduledOn(t)
              ? _schedule.brightnessPct.toDouble()
              : 0,
        }),
      );
    }
  }

  void _tick() {
    // Verdunstung im Zeitraffer, damit die Warnung in der Demo auftaucht.
    _waterL = math.max(0, _waterL - 0.002);
    if (_light.mode == ControlMode.auto) {
      _light = LightState(
        on: _lightScheduledOn(DateTime.now()),
        brightnessPct: _schedule.brightnessPct,
        mode: ControlMode.auto,
      );
    }
    if (!_changed.isClosed) _changed.add(null);
  }

  Future<void> _latency() =>
      Future.delayed(Duration(milliseconds: 80 + _rnd.nextInt(120)));

  @override
  Future<GardenStatus> readStatus() async {
    await _latency();
    final s = _sensorsAt(DateTime.now(), lightOn: _light.on);
    return GardenStatus(
      firmware: '0.1.0-demo',
      uptimeS: DateTime.now().difference(_start).inSeconds + 86400,
      sensors: s,
      light: _light,
      alerts: [
        if (s.waterEmpty == true) 'water_low',
        if ((s.airTempC ?? 0) > _schedule.alertMaxTempC) 'temp_high',
      ],
    );
  }

  @override
  Future<void> command(Map<String, dynamic> cmd) async {
    await _latency();
    switch (cmd['cmd']) {
      case 'light':
        final auto = cmd['mode'] == 'auto';
        _light = LightState(
          on: cmd['on'] as bool? ?? _light.on,
          brightnessPct:
              (cmd['brightness_pct'] as num?)?.round() ?? _light.brightnessPct,
          mode: auto ? ControlMode.auto : ControlMode.manual,
        );
      case 'time':
        break;
      case 'history':
        _historyHours = (cmd['hours'] as num?)?.toInt() ?? 24;
        _historyPage = (cmd['page'] as num?)?.toInt() ?? 0;
      case 'demo_refill': // nur Demo: Wasser auffüllen
        _waterL = 1.4;
      default:
        throw ArgumentError('Unbekannter Befehl: ${cmd['cmd']}');
    }
    _tick();
  }

  @override
  Future<HistoryPage> readHistoryPage({
    required int hours,
    required int page,
  }) async {
    await command({'cmd': 'history', 'hours': hours, 'page': page});
    await _latency();
    final from = DateTime.now().subtract(Duration(hours: _historyHours));
    final pts = _history.where((p) => p.time.isAfter(from)).toList();
    const perPage = 12;
    final pages = math.max(1, (pts.length / perPage).ceil());
    final start = _historyPage * perPage;
    return HistoryPage(
      page: _historyPage,
      pages: pages,
      points: start >= pts.length
          ? const []
          : pts.sublist(start, math.min(pts.length, start + perPage)),
    );
  }

  @override
  Future<Schedule> readSchedule() async {
    await _latency();
    return _schedule;
  }

  @override
  Future<void> writeSchedule(Schedule schedule) async {
    await _latency();
    _schedule = Schedule.fromJson(schedule.toJson());
    _tick();
  }

  @override
  Future<Map<String, dynamic>> readSettings() async {
    await _latency();
    return {..._settings};
  }

  @override
  Future<void> writeSettings(Map<String, dynamic> settings) async {
    await _latency();
    _settings = {..._settings, ...settings}..remove('wifi_pass');
  }

  @override
  Future<void> close() async {
    _timer.cancel();
    await _changed.close();
    if (!_closed.isCompleted) _closed.complete();
  }
}
