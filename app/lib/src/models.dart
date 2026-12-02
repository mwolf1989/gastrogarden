/// Datenmodelle, die 1:1 den JSON-Objekten aus dem BLE-Protokoll entsprechen.
library;

double? _d(Object? v) => v is num ? v.toDouble() : null;
int? _i(Object? v) => v is num ? v.round() : null;

enum ControlMode { auto, manual }

ControlMode _mode(Object? v) =>
    v == 'manual' ? ControlMode.manual : ControlMode.auto;

class Sensors {
  const Sensors({
    this.airTempC,
    this.humidityPct,
    this.waterEmpty,
    this.waterTempC,
    this.lightLux,
  });

  final double? airTempC;
  final double? humidityPct;

  /// Schwimmerschalter: true = Wasser leer, null = kein Sensor.
  final bool? waterEmpty;
  final double? waterTempC;
  final double? lightLux;

  factory Sensors.fromJson(Map<String, dynamic> j) => Sensors(
    airTempC: _d(j['air_temp_c']),
    humidityPct: _d(j['humidity_pct']),
    waterEmpty: j['water_ok'] is bool
        ? !(j['water_ok'] as bool)
        : j['water_empty'] is bool
        ? j['water_empty'] as bool
        : null,
    waterTempC: _d(j['water_temp_c']),
    lightLux: _d(j['light_lux']),
  );

  Map<String, dynamic> toJson() => {
    'air_temp_c': airTempC,
    'humidity_pct': humidityPct,
    'water_ok': waterEmpty == null ? null : !waterEmpty!,
    'water_temp_c': waterTempC,
    'light_lux': lightLux,
  };
}

class LightState {
  const LightState({
    required this.on,
    required this.brightnessPct,
    required this.mode,
  });

  final bool on;
  final int brightnessPct;
  final ControlMode mode;

  factory LightState.fromJson(Map<String, dynamic> j) => LightState(
    on: j['on'] == true,
    brightnessPct: _i(j['brightness_pct']) ?? 0,
    mode: _mode(j['mode']),
  );

  Map<String, dynamic> toJson() => {
    'on': on,
    'brightness_pct': brightnessPct,
    'mode': mode.name,
  };
}

/// Antwort des Geräts auf einen Schreibzugriff, z. B. {"cmd":"light","ok":true}.
class CommandResult {
  const CommandResult({required this.cmd, required this.ok, this.err});
  final String cmd;
  final bool ok;
  final String? err;

  factory CommandResult.fromJson(Map<String, dynamic> j) => CommandResult(
    cmd: (j['cmd'] ?? '').toString(),
    ok: j['ok'] == true,
    err: j['err']?.toString(),
  );
}

class GardenStatus {
  const GardenStatus({
    required this.firmware,
    required this.uptimeS,
    required this.sensors,
    required this.light,
    this.alerts = const [],
    this.deviceTime,
    this.last,
  });

  final String firmware;
  final int uptimeS;
  final Sensors sensors;
  final LightState light;
  final List<String> alerts;

  /// Uhrzeit des Geräts; null = nicht gestellt.
  final DateTime? deviceTime;

  /// Ergebnis des letzten Schreibzugriffs.
  final CommandResult? last;

  factory GardenStatus.fromJson(Map<String, dynamic> j) => GardenStatus(
    firmware: (j['fw'] ?? '?').toString(),
    uptimeS: _i(j['up']) ?? 0,
    sensors: Sensors.fromJson(
      (j['s'] as Map?)?.cast<String, dynamic>() ?? const {},
    ),
    light: LightState.fromJson(
      (j['light'] as Map?)?.cast<String, dynamic>() ?? const {},
    ),
    alerts:
        (j['alerts'] as List?)?.map((e) => e.toString()).toList() ?? const [],
    deviceTime: (_i(j['t']) ?? 0) > 0
        ? DateTime.fromMillisecondsSinceEpoch(_i(j['t'])! * 1000)
        : null,
    last: j['last'] is Map
        ? CommandResult.fromJson((j['last'] as Map).cast())
        : null,
  );

  Map<String, dynamic> toJson() => {
    'fw': firmware,
    'up': uptimeS,
    's': sensors.toJson(),
    'light': light.toJson(),
    'alerts': alerts,
  };
}

/// Uhrzeit als "HH:MM" in Minuten seit Mitternacht.
class DayTime {
  const DayTime(this.minutes);
  final int minutes;

  factory DayTime.parse(Object? s, {int fallback = 0}) {
    final m = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(s?.toString() ?? '');
    if (m == null) return DayTime(fallback);
    return DayTime(int.parse(m[1]!) * 60 + int.parse(m[2]!));
  }

  int get hour => minutes ~/ 60;
  int get minute => minutes % 60;

  @override
  String toString() =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
}

class Schedule {
  const Schedule({
    required this.lightOn,
    required this.lightOff,
    required this.brightnessPct,
    required this.sunriseMin,
    required this.alertMaxTempC,
  });

  final DayTime lightOn;
  final DayTime lightOff;
  final int brightnessPct;
  final int sunriseMin;
  final double alertMaxTempC;

  static const defaults = Schedule(
    lightOn: DayTime(6 * 60),
    lightOff: DayTime(22 * 60),
    brightnessPct: 80,
    sunriseMin: 15,
    alertMaxTempC: 32,
  );

  /// Stunden, in denen das Licht pro Tag an ist.
  double get photoperiodHours {
    var diff = lightOff.minutes - lightOn.minutes;
    if (diff < 0) diff += 24 * 60;
    return diff / 60;
  }

  factory Schedule.fromJson(Map<String, dynamic> j) {
    final d = defaults;
    Map<String, dynamic> sub(String k) =>
        (j[k] as Map?)?.cast<String, dynamic>() ?? const {};
    final l = sub('light'), a = sub('alerts');
    return Schedule(
      lightOn: DayTime.parse(l['on'], fallback: d.lightOn.minutes),
      lightOff: DayTime.parse(l['off'], fallback: d.lightOff.minutes),
      brightnessPct: _i(l['brightness_pct']) ?? d.brightnessPct,
      sunriseMin: _i(l['sunrise_min']) ?? d.sunriseMin,
      alertMaxTempC: _d(a['max_temp_c']) ?? d.alertMaxTempC,
    );
  }

  Map<String, dynamic> toJson() => {
    'light': {
      'on': lightOn.toString(),
      'off': lightOff.toString(),
      'brightness_pct': brightnessPct,
      'sunrise_min': sunriseMin,
    },
    'alerts': {'max_temp_c': alertMaxTempC},
  };

  Schedule copyWith({
    DayTime? lightOn,
    DayTime? lightOff,
    int? brightnessPct,
    int? sunriseMin,
    double? alertMaxTempC,
  }) => Schedule(
    lightOn: lightOn ?? this.lightOn,
    lightOff: lightOff ?? this.lightOff,
    brightnessPct: brightnessPct ?? this.brightnessPct,
    sunriseMin: sunriseMin ?? this.sunriseMin,
    alertMaxTempC: alertMaxTempC ?? this.alertMaxTempC,
  );
}

/// Ein Messpunkt im Verlauf. Werte nach Spaltenname, z. B. "air_temp_c".
class HistoryPoint {
  const HistoryPoint(this.time, this.values);
  final DateTime time;
  final Map<String, double?> values;
}

/// Eine Seite aus der History-Characteristic.
class HistoryPage {
  const HistoryPage({
    required this.page,
    required this.pages,
    required this.points,
  });

  final int page;
  final int pages;
  final List<HistoryPoint> points;

  factory HistoryPage.fromJson(Map<String, dynamic> j) {
    final cols = (j['cols'] as List? ?? const []).map((e) => '$e').toList();
    final ti = cols.indexOf('t');
    final points = <HistoryPoint>[];
    for (final r in (j['rows'] as List? ?? const [])) {
      if (r is! List || ti < 0 || ti >= r.length) continue;
      final t = _i(r[ti]);
      if (t == null) continue;
      final values = <String, double?>{};
      for (var c = 0; c < cols.length && c < r.length; c++) {
        if (c != ti) values[cols[c]] = _d(r[c]);
      }
      points.add(
        HistoryPoint(DateTime.fromMillisecondsSinceEpoch(t * 1000), values),
      );
    }
    return HistoryPage(
      page: _i(j['page']) ?? 0,
      pages: _i(j['pages']) ?? 1,
      points: points,
    );
  }
}

/// Bekannte Warn-Codes und ihr Text.
String alertText(String code) => switch (code) {
  'water_low' || 'water_empty' => 'Wasser leer – bitte nachfüllen',
  'temp_high' => 'Temperatur zu hoch',
  'sensor_error' => 'Ein Sensor antwortet nicht',
  'time_not_set' => 'Uhrzeit des Geräts nicht gesetzt',
  _ => 'Warnung: $code',
};
