import 'package:flutter_test/flutter_test.dart';
import 'package:smart_garden/src/posix_tz.dart';

/// Europe/Berlin 2026: Sommerzeit 29.03. 01:00 UTC bis 25.10. 01:00 UTC.
Duration berlin(DateTime utc) {
  final start = DateTime.utc(2026, 3, 29, 1);
  final end = DateTime.utc(2026, 10, 25, 1);
  return !utc.isBefore(start) && utc.isBefore(end)
      ? const Duration(hours: 2)
      : const Duration(hours: 1);
}

/// America/New_York 2026: 08.03. 07:00 UTC bis 01.11. 06:00 UTC.
Duration newYork(DateTime utc) {
  final start = DateTime.utc(2026, 3, 8, 7);
  final end = DateTime.utc(2026, 11, 1, 6);
  return !utc.isBefore(start) && utc.isBefore(end)
      ? const Duration(hours: -4)
      : const Duration(hours: -5);
}

void main() {
  test('Berlin', () {
    expect(
      posixTz(year: 2026, offsetAt: berlin),
      '<+01>-1<+02>-2,M3.5.0/2,M10.5.0/3',
    );
  });
  test('New York', () {
    expect(
      posixTz(year: 2026, offsetAt: newYork),
      '<-05>5<-04>4,M3.2.0/2,M11.1.0/2',
    );
  });
  test('Ohne Sommerzeit (Indien)', () {
    expect(
      posixTz(
        year: 2026,
        offsetAt: (_) => const Duration(hours: 5, minutes: 30),
      ),
      '<+0530>-5:30',
    );
  });
}
