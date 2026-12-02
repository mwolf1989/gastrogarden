import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_garden/main.dart';
import 'package:smart_garden/src/garden_link.dart';
import 'package:smart_garden/src/models.dart';

void main() {
  group('Protokoll-JSON', () {
    test('Status wird gelesen, fehlende Sensoren bleiben null', () {
      final s = GardenStatus.fromJson({
        'fw': '0.1.0',
        'up': 90,
        's': {'air_temp_c': 22.4, 'humidity_pct': 58, 'water_empty': true},
        'light': {'on': true, 'brightness_pct': 80, 'mode': 'manual'},
        'alerts': ['water_empty'],
      });
      expect(s.sensors.airTempC, 22.4);
      expect(s.sensors.waterEmpty, isTrue);
      expect(s.sensors.waterTempC, isNull);
      expect(s.light.mode, ControlMode.manual);
      expect(s.alerts, ['water_empty']);
    });

    test('Zeitplan: Hin- und Rückweg, Lichtdauer über Mitternacht', () {
      final s = Schedule.fromJson({
        'light': {
          'on': '20:00',
          'off': '04:30',
          'brightness_pct': 60,
          'sunrise_min': 10,
        },
        'alerts': {'max_temp_c': 30},
      });
      expect(s.photoperiodHours, 8.5);
      final back = Schedule.fromJson(s.toJson());
      expect(back.toJson(), s.toJson());
      expect(s.toJson()['light']['on'], '20:00');
    });

    test('Verlaufsseite mit Spalten', () {
      final p = HistoryPage.fromJson({
        'page': 1,
        'pages': 3,
        'cols': ['t', 'air_temp_c', 'humidity_pct'],
        'rows': [
          [1764694800, 22.1, 57],
          [1764695400, null, 56],
        ],
      });
      expect(p.pages, 3);
      expect(p.points, hasLength(2));
      expect(p.points[1].values['air_temp_c'], isNull);
      expect(p.points[1].values['humidity_pct'], 56);
    });
  });

  test('Demo-Garten liefert kompletten Verlauf über alle Seiten', () async {
    final demo = DemoGardenLink();
    final pts = await demo.readHistory(hours: 24);
    expect(pts.length, greaterThan(140));
    await demo.close();
  });

  testWidgets('Demo starten zeigt Übersicht und Zeitplan', (tester) async {
    await tester.pumpWidget(const SmartGardenApp(enableBle: false));
    await tester.tap(find.text('Demo-Garten ausprobieren'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Licht'), findsWidgets);
    expect(find.text('Luftfeuchte'), findsOneWidget);
    await tester.tap(find.text('Zeitplan'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Einschalten'), findsOneWidget);
    await tester.tap(find.byTooltip('Trennen'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Garten verbinden'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
