# Smart Garden – App

Handy-App (Android und iOS) zur Steuerung des Open-Source Smart Garden. Die App verbindet sich per
**Bluetooth LE** direkt mit dem Garten (ESP32-C3), ohne Cloud und ohne WLAN.

## Funktionen

- **Verbinden:** sucht Gärten in der Nähe (Filter auf die Service-UUID), merkt sich den letzten Garten.
- **Übersicht:** Licht an/aus und dimmen, zurück zum Zeitplan; Lufttemperatur, Luftfeuchte,
  Wassertemperatur und Schwimmer („Wasser OK / leer“); Warnungen.
- **Zeitplan:** Licht ein/aus (auch über Mitternacht), Helligkeit, sanfter Sonnenauf- und -untergang,
  Warnschwelle Temperatur.
- **Verlauf:** 24 oder 48 Stunden als Diagramm (Luft, Luftfeuchte, Wasser, Licht).
- **Einstellungen:** Name des Gartens, optional WLAN (nur für Home Assistant/MQTT).
- **Uhrzeit:** Nach jedem Verbinden setzt die App Uhrzeit und Zeitzone (POSIX-TZ mit
  Sommerzeit-Regel) auf dem Gerät. Der Zeitplan läuft danach auch ohne Handy weiter.
- **Demo-Garten:** simuliertes Gerät zum Ausprobieren ohne Hardware.

Protokoll: siehe `docs/BLE-PROTOKOLL.md` (Entwurf der App) und die Umsetzung der Firmware in
`docs/BLE-FIRMWARE.md` (Kopie aus dem Firmware-Ordner). Fehlende Sensoren blendet die App aus.

## Bauen

Voraussetzung: [Flutter](https://docs.flutter.dev/get-started/install) 3.32 oder neuer.

```sh
flutter pub get
flutter test              # Tests
flutter run               # auf angeschlossenem Handy
flutter build apk         # Android
flutter build ipa         # iOS (Mac mit Xcode nötig)
flutter run -d chrome     # Vorschau im Browser, nur Demo-Garten (kein Bluetooth)
```

## Aufbau

| Datei | Inhalt |
|---|---|
| `lib/src/protocol.dart` | UUIDs des GATT-Service |
| `lib/src/models.dart` | Status, Zeitplan, Verlauf als Dart-Klassen (JSON) |
| `lib/src/garden_link.dart` | Schnittstelle zum Gerät und Demo-Garten |
| `lib/src/ble_garden_link.dart` | Bluetooth-Umsetzung (flutter_reactive_ble) |
| `lib/src/garden_controller.dart` | Zustand für die Oberfläche |
| `lib/src/posix_tz.dart` | Zeitzone des Handys als POSIX-TZ-String |
| `lib/src/screens/` | Bildschirme |

## Kopplung

Lesen geht ohne Kopplung. Schalten, Zeitplan und Einstellungen brauchen eine gekoppelte Verbindung.
Ein neues Handy koppelt nur im Kopplungsmodus: in den ersten 5 Minuten nach dem Einschalten
(solange noch kein Handy gekoppelt ist) oder nach 3 Sekunden Druck auf die Taste am Gerät.
Die App zeigt den Hinweis, wenn die Kopplung abgelehnt wurde.

## Abhängigkeiten

Bewusst nur Pakete mit freier Lizenz: `flutter_reactive_ble` (BSD-3),
`permission_handler` (MIT), `shared_preferences` (BSD-3).
`flutter_blue_plus` wurde nicht genommen, weil es ab Version 2 eine eigene, nicht offene Lizenz
mit Gebühren für kommerzielle Nutzung und Telemetrie beim Bauen hat.
