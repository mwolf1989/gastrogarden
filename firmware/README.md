**Deutsch** · [English](README.en.md)

# Firmware

Firmware für den Open-Source Smart Garden im Edelstahl-GN-Behälter. Sie steuert das Pflanzenlicht nach Zeitplan,
liest die Sensoren und spricht per Bluetooth LE mit der Handy-App. WLAN ist optional und nur für die
Uhrzeit (NTP) und Home Assistant (MQTT) nötig.

Firmware aufspielen für Einsteiger, Schritt für Schritt: [`docs/aufbauanleitung.md`](../docs/aufbauanleitung.md#7-firmware-aufspielen).

## Hardware-Varianten

| Variante | Build | Controller | Ausstattung |
|---|---|---|---|
| **GN 1/6 (aktuell)** | `pio run -e gn16` | Steuerplatine mit Seeed XIAO ESP32C3 | 1 LED-Kanal 12 V, 2 Leisten zusammen ~12 W, AHT20/SHT40, DS18B20, Schwimmer „Wasser leer“, Kratky ohne Pumpe |
| **GN 1/2 mit Pumpe** | `pio run -e gn12` | dieselbe Steuerplatine | wie GN 1/6, dazu 12-V-Pumpe an J4 (Tropfbewässerung, alle 60 min 15 s, nur tagsüber, Trockenlaufschutz über den Schwimmer), 2 LED-Leisten an J3. Siehe [`docs/grosse-version.md`](../docs/grosse-version.md) |
| **Lite GN 1/6 / GN 1/2** | `pio run -e lite16` / `lite12` | fertiges ESP32-Relaisboard (2 Relais, z. B. LC Technology „ESP32 Relay X2“) | Licht nur an/aus nach Zeitplan an Relais 1, keine Sensoren, Schwimmer optional an IO27; `lite12` schaltet die Pumpe an Relais 2. Siehe [`docs/lite.md`](../docs/lite.md) |
| GN 1/1 (alte Referenz) | `pio run -e gn11` | ESP32-S3-DevKitC-1 | 2 LED-Kanäle, Pumpe mit Trockenlaufschutz, Lüfter |

Pinbelegung: `include/pins.h` (aus dem Hardware-Dokument). Nur dort ändern.

## Funktionen

- Lichtplan mit Ein-/Ausschaltzeit, Sonnenauf- und -untergang (lineares Dimmen), auch über Mitternacht, Gamma-Korrektur.
- Manuelles Übersteuern per App, Home Assistant oder Taster; zurück zu Automatik am nächsten Schaltpunkt oder nach Ablauf.
- Sensoren werden automatisch erkannt (SHT40 oder AHT20, DS18B20, optional BH1750). Fehlende Sensoren melden `null`.
- Schwimmer entprellt; Alarm `water_low`, Status-LED blinkt langsam.
- Verlauf der letzten 48 h im RAM (alle 10 min).
- BLE-GATT-Server nach `docs/BLE.md`, Kopplung nur im Kopplungsmodus.
- Optional WLAN: NTP-Zeit, MQTT mit Home-Assistant-Auto-Discovery (Sensoren, Licht, Lichtautomatik, Wasser-leer-Alarm).
- Einstellungen dauerhaft im Flash (NVS).

## Bedienung am Gerät (BOOT-Taster)

| Drücken | Wirkung |
|---|---|
| kurz | Licht an/aus (manuell, bis zum nächsten Schaltpunkt) |
| 3 s | Kopplungsmodus 2 min (LED blinkt schnell) |
| 10 s | Werkseinstellungen, alle Kopplungen löschen, Neustart |

## Bauen und Flashen

```bash
pip install platformio
pio run -e gn16 -t upload      # XIAO per USB-C flashen (klappt es nicht: BOOT halten, RESET drücken)
pio device monitor             # Log mit 115200 Baud
pio test -e native             # Logik-Tests auf dem PC
```

Beim ersten Start mit echter Hardware prüfen:
1. Schwimmer: Meldet der Status bei vollem Tank `water_ok: false`, in `include/pins.h` `FLOAT_EMPTY_LEVEL` auf `HIGH` setzen (oder den Schwimmer auf seiner Führung umdrehen).
2. Im Log steht, welche Sensoren erkannt wurden (`Klima=1` SHT40, `2` AHT20).

## Aufbau des Codes

| Datei | Inhalt |
|---|---|
| `lib/garden_logic` | Lichtkurve, Pumpenplan, Zeitformat. Ohne Arduino, mit Tests in `test/` |
| `src/hardware.*` | PWM, Sensoren, Taster, LED |
| `src/controller.*` | Regelung, Status/History-JSON, Befehle. BLE und MQTT nutzen nur diese Schicht |
| `src/settings.*` | Zeitplan und Geräteeinstellungen, NVS |
| `src/ble_api.*` | GATT-Server |
| `src/net.*` | WLAN, NTP, MQTT/Home Assistant |

## MQTT-Themen

Basis `smartgarden/<id>` (id = letzte 3 Byte der MAC): `status` (Status-JSON), `light` und `light/set` (HA-JSON-Schema),
`light/auto/set` (ON/OFF), `cmd` (Befehle wie über BLE), `result`, `avail`.

## Stand

Version 0.1.0, noch nicht auf echter Hardware getestet. GitHub baut bei jeder Änderung alle Varianten
(`gn16`, `gn12`, `lite16`, `lite12`, `gn11`) und lässt die Logik-Tests laufen. Kompiliert heißt aber nicht auf Hardware getestet.

Fertige Firmware ohne eigene Toolchain: im Reiter **Actions** des Repositorys den letzten grünen Lauf von
„Firmware“ öffnen und unten das Artefakt `firmware-gn16` laden (große Version: `firmware-gn12`). Darin liegt `gastrogarden-gn16-komplett.bin`
und eine `ANLEITUNG.txt` zum Aufspielen im Browser (Chrome oder Edge, esptool-js, Adresse 0x0).
