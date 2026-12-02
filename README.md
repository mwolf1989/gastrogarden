**Deutsch** · [English](README.en.md)

# gastrogarden

Ein Open-Source Smart Garden für drinnen. Als Wanne dient ein Edelstahl-Gastronormbehälter (GN), darum herum
ein 3D-gedrucktes Gehäuse mit Lampenbogen. Ein ESP32 steuert das Pflanzenlicht und misst Luft und Wasser,
eine Handy-App verbindet sich per Bluetooth und führt auch Einsteiger vom Säen bis zur Ernte.
Gelötet wird nichts.

![Ansicht GN 1/6](3d-druck/ansicht_gn1_6.png)

**Nachbauen:** Schritt für Schritt in der [Aufbauanleitung](docs/aufbauanleitung.md), alle Teile in der
[Einkaufsliste](docs/einkaufsliste.md).

## Aktuelle Version: GN 1/6

- Behälter HENDI 806630, GN 1/6, 100 mm tief, 1,6 l, Anbau nach Kratky (ohne Pumpe), 1 bis 2 Kräuter
  in Kokos-Quelltöpfen
- fertig bestückte Steuerplatine mit aufgestecktem Seeed XIAO ESP32C3, 12-V-Steckernetzteil
- 12-V-LED-Leiste ca. 6 W, Luftsensor SHT40, Wassertemperatur DS18B20, Schwimmerschalter „Wasser leer“
- ein Garten kostet alles neu gekauft etwa 85 bis 145 €, davon Elektronik, Platine und Behälter etwa 40 bis 75 €

## Große Version: GN 1/2 mit Pumpe (Entwurf)

- Behälter GN 1/2, 150 mm tief, ca. 9,5 l, **8 Pflanzen**, eine 12-V-Pumpe tröpfelt tagsüber stündlich
  auf jeden Pflanzkorb, darum seltener nachfüllen
- dieselbe Steuerplatine (Pumpe an J4), 2 LED-Leisten zusammen ca. 12 W, 12-V-Netzteil mit 2 A
- Gehäuse als **Stecksystem ohne Schrauben und Werkzeug**, jedes Teil passt auf ein 220er-Druckbett
- Technik, Platine und Behälter etwa 70 bis 115 €. Alles dazu: [`docs/grosse-version.md`](docs/grosse-version.md)

![Stecksystem GN 1/2](3d-druck/stecksystem_gn1_2.png)

## Inhalt

| Ordner | Inhalt |
|---|---|
| [`docs/`](docs/) | [Aufbauanleitung](docs/aufbauanleitung.md), [Einkaufsliste](docs/einkaufsliste.md), BLE-Protokoll zwischen App und Firmware |
| [`3d-druck/`](3d-druck/) | Parametrisches OpenSCAD-Modell, STL-Dateien für GN 1/6 und GN 1/2 |
| [`hardware/`](hardware/) | Bauteile, Steuerplatine (KiCad, Bestelldateien für JLCPCB), Pinbelegung |
| [`firmware/`](firmware/) | ESP32-Firmware (PlatformIO): Lichtplan, Sensoren, BLE, optional MQTT/Home Assistant |
| [`app/`](app/) | Handy-App (Expo/React Native) für Android und iOS, verbindet sich per Bluetooth LE |

Die Firmware-Sicht auf das Protokoll mit allen Ergänzungen steht in [`firmware/docs/BLE.md`](firmware/docs/BLE.md).

## Stand

Frühe Entwicklung (Version 0.1). Noch nichts davon ist auf echter Hardware getestet, die Firmware wurde
noch nicht für den ESP32 kompiliert, und die App gibt es noch nicht in den App-Stores.

## Sprachen

Die Dokumentation gibt es auf Deutsch und Englisch. Die englische Fassung einer Datei liegt daneben und
endet auf `.en.md` (bei Einkaufsliste und Aufbauanleitung: `shopping-list.md`, `assembly-guide.md`).
Wer etwas ändert, ändert bitte beide Fassungen.

## Lizenz

MIT, siehe [LICENSE](LICENSE).
