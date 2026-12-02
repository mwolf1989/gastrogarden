# gastrogarden

Ein Open-Source Smart Garden für drinnen. Als Wanne dient ein Edelstahl-Gastronormbehälter (GN), darum herum
ein 3D-gedrucktes Gehäuse mit Lampenbogen. Ein ESP32 steuert das Pflanzenlicht und misst Luft und Wasser,
eine Handy-App verbindet sich per Bluetooth.

![Ansicht GN 1/6](3d-druck/ansicht_gn1_6.png)

## Aktuelle Version: GN 1/6

- Behälter HENDI GN 1/6, 100 mm tief, 1,6 l, Anbau nach Kratky (ohne Pumpe), 1 bis 2 Kräuter
- ESP32-C3 Super Mini, 12-V-LED-Leiste ca. 6 W (Samsung LM301H), AHT20 oder SHT40, DS18B20, Schwimmerschalter
- Bauteile geschätzt 45 bis 60 €

## Inhalt

| Ordner | Inhalt |
|---|---|
| [`3d-druck/`](3d-druck/) | Parametrisches OpenSCAD-Modell, STL-Dateien für GN 1/6 und GN 1/2 |
| [`firmware/`](firmware/) | ESP32-Firmware (PlatformIO): Lichtplan, Sensoren, BLE, optional MQTT/Home Assistant |
| [`app/`](app/) | Handy-App (Expo/React Native) für Android und iOS: führt Einsteiger vom Säen bis zur Ernte, verbindet sich per Bluetooth LE |
| [`docs/`](docs/) | BLE-Protokoll zwischen App und Firmware, [Einkaufsliste](docs/einkaufsliste.md) für einen Garten |
| [`hardware/`](hardware/) | Bauteile, Schaltung und Pinbelegung |

Die Firmware-Sicht auf das Protokoll mit allen Ergänzungen steht in [`firmware/docs/BLE.md`](firmware/docs/BLE.md).

## Stand

Frühe Entwicklung (Version 0.1). Noch nichts davon ist auf echter Hardware getestet, die Firmware wurde
noch nicht für den ESP32 kompiliert.

## Lizenz

MIT, siehe [LICENSE](LICENSE).
