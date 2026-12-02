/// Erzeugt einen POSIX-TZ-String (z. B. "<+01>-1<+02>-2,M3.5.0/2,M10.5.0/3")
/// aus der Zeitzone des Handys, damit das Gerät Sommer-/Winterzeit selbst
/// umstellen kann, auch wenn das Handy wochenlang nicht verbunden ist.
library;

typedef OffsetAt = Duration Function(DateTime utc);

Duration _localOffset(DateTime utc) => DateTime.fromMillisecondsSinceEpoch(
  utc.millisecondsSinceEpoch,
).timeZoneOffset;

String _two(int v) => v.toString().padLeft(2, '0');

/// Name im POSIX-Format, z. B. "<+01>" oder "<+0530>".
String _name(Duration off) {
  final m = off.inMinutes.abs();
  final sign = off.isNegative ? '-' : '+';
  return '<$sign${_two(m ~/ 60)}${m % 60 == 0 ? '' : _two(m % 60)}>';
}

/// POSIX zählt Offsets westlich von UTC positiv, also umgekehrt.
String _posixOffset(Duration off) {
  final m = -off.inMinutes;
  final sign = m < 0 ? '-' : '';
  final a = m.abs();
  return '$sign${a ~/ 60}${a % 60 == 0 ? '' : ':${_two(a % 60)}'}';
}

class _Transition {
  _Transition(this.wall, this.to);
  final DateTime
  wall; // Ortszeit unmittelbar vor der Umstellung (als UTC-Feld).
  final Duration to;
}

String _rule(DateTime wall) {
  final daysInMonth = DateTime.utc(wall.year, wall.month + 1, 0).day;
  final week = wall.day + 7 > daysInMonth ? 5 : (wall.day - 1) ~/ 7 + 1;
  final dow = wall.weekday % 7; // POSIX: 0 = Sonntag
  final time = wall.minute == 0
      ? '${wall.hour}'
      : '${wall.hour}:${_two(wall.minute)}';
  return 'M${wall.month}.$week.$dow/$time';
}

String posixTz({int? year, OffsetAt offsetAt = _localOffset}) {
  final y = year ?? DateTime.now().year;
  final transitions = <_Transition>[];
  var t = DateTime.utc(y, 1, 1);
  var prev = offsetAt(t);
  final end = DateTime.utc(y + 1, 1, 1);
  // Stundenweise durchs Jahr; Umstellungen liegen auf vollen Viertelstunden.
  while (t.isBefore(end)) {
    final next = t.add(const Duration(hours: 1));
    final off = offsetAt(next);
    if (off != prev) {
      // Genauen Zeitpunkt auf 15 Minuten eingrenzen.
      var exact = t;
      while (offsetAt(exact) == prev) {
        exact = exact.add(const Duration(minutes: 15));
      }
      transitions.add(_Transition(exact.add(prev), off));
      prev = off;
    }
    t = next;
  }

  final janOff = offsetAt(DateTime.utc(y, 1, 1));
  if (transitions.length != 2) {
    return '${_name(janOff)}${_posixOffset(janOff)}';
  }
  // Normalzeit = kleinerer Offset; Sommerzeit = größerer.
  final a = transitions[0], b = transitions[1];
  final toDst = a.to > b.to ? a : b;
  final toStd = identical(toDst, a) ? b : a;
  final std = toStd.to, dst = toDst.to;
  return '${_name(std)}${_posixOffset(std)}'
      '${_name(dst)}${_posixOffset(dst)}'
      ',${_rule(toDst.wall)},${_rule(toStd.wall)}';
}
