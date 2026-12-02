**Deutsch** · [English](ble-protocol.md)

# Smart Garden – Bluetooth-LE-Protokoll (Entwurf v0.1)

> **Stand 2026-12-02:** Die Firmware hat diesen Entwurf übernommen. Maßgeblich ist jetzt
> [`firmware/docs/BLE.md`](../firmware/docs/BLE.md) (Abweichungen dort mit [FW] markiert, z. B. `water_ok`,
> Ergebnis unter `last`, Kopplungsmodus). Die App unterstützt diese Fassung.

Schnittstelle zwischen Firmware (ESP32, BLE-GATT-Server) und Handy-App (Expo/React Native, BLE-Client).
Erster Entwurf von der App-Seite, mit der Firmware abgestimmt. Die JSON-Nutzdaten sind bewusst
dieselben wie bei einer späteren WLAN-/HTTP-API, damit die Firmware sie nur einmal erzeugen muss.

## Grundlagen

- Gerät wirbt mit Namen `SmartGarden-XXXX` (XXXX = letzte 2 Bytes der MAC) und der Service-UUID unten.
- App verbindet, fordert MTU 512 an (Android; iOS handelt selbst aus, meist 185).
- Alle Nutzdaten sind UTF-8-JSON. Lange Werte (bis 512 Byte) werden über normale Long-Reads/-Writes übertragen, das erledigt der BLE-Stack (NimBLE) automatisch.
- Notifications tragen **keine** großen Daten, sondern nur einen Zähler. Die App liest danach den Wert. So spielt die MTU keine Rolle.
- Einheiten stehen im Feldnamen (`_c`, `_pct`, `_s`, `_min`). Fehlende Sensoren = `null` oder Feld weglassen; die App blendet die Kachel dann aus.
- Sicherheit v0.1: „Just Works“-Pairing mit Bonding. Später optional Passkey (6-stellige Zahl im Display/Log).

## GATT

Service `6e7a0001-5347-4152-4445-4e0000000001`

| Characteristic | UUID | Eigenschaften | Inhalt |
|---|---|---|---|
| Status | `6e7a0002-5347-4152-4445-4e0000000001` | read, notify | Status-JSON (unten) |
| Command | `6e7a0003-5347-4152-4445-4e0000000001` | write (mit Antwort) | Befehl-JSON |
| Schedule | `6e7a0004-5347-4152-4445-4e0000000001` | read, write | Zeitplan-JSON |
| History | `6e7a0005-5347-4152-4445-4e0000000001` | read | eine Seite Verlauf |
| Settings | `6e7a0006-5347-4152-4445-4e0000000001` | read, write | Einstellungen-JSON |

Zusätzlich der Standard-Service Device Information (0x180A) mit Firmware-Version (0x2A26) ist willkommen, aber nicht nötig.

### Status (read / notify)

Notify sendet `{"u":17}` (Änderungszähler, ≤ 20 Byte), höchstens alle 2 s und sofort nach jedem Befehl. Read liefert:

```json
{
  "fw": "0.1.0", "up": 12345,
  "s": { "air_temp_c": 22.4, "humidity_pct": 58, "water_level_pct": 72, "water_temp_c": 19.8, "light_lux": 15200 },
  "light": { "on": true, "brightness_pct": 80, "mode": "auto" },
  "pump":  { "on": false, "mode": "auto" },
  "fan":   { "on": false, "mode": "auto" },
  "alerts": ["water_low"]
}
```

- `mode`: `auto` = Zeitplan steuert, `manual` = vom Nutzer übersteuert.
- `pump`, `fan` fehlen, wenn die Hardware sie nicht hat.
- `alerts`: Codes; bekannte Codes: `water_low`, `temp_high`, `sensor_error`, `time_not_set`.

### Command (write)

```json
{ "cmd": "light", "on": true, "brightness_pct": 60, "mode": "manual" }
{ "cmd": "light", "mode": "auto" }
{ "cmd": "pump", "on": true, "duration_s": 30 }
{ "cmd": "fan",  "on": false, "mode": "manual" }
{ "cmd": "time", "epoch": 1764702240, "tz": "CET-1CEST,M3.5.0,M10.5.0/3" }
{ "cmd": "history", "hours": 24, "page": 0 }
```

- Felder außer `cmd` sind optional.
- `pump` mit `duration_s` schaltet nach Ablauf aus und kehrt zu `auto` zurück.
- `time`: Die App setzt nach jedem Verbinden die Uhrzeit (POSIX-TZ-String), so braucht das Gerät kein WLAN/NTP für den Zeitplan.
- `history` wählt die Seite, die danach über die History-Characteristic gelesen wird.
- Ungültiger Befehl: Write mit Fehler beantworten (ATT-Fehler 0x80 „Application Error“).

### Schedule (read / write)

```json
{
  "light": { "on": "06:00", "off": "22:00", "brightness_pct": 80, "sunrise_min": 15 },
  "pump":  { "interval_min": 120, "duration_s": 30 },
  "fan":   { "max_humidity_pct": 75, "max_temp_c": 28 },
  "alerts":{ "water_low_pct": 20, "max_temp_c": 32 }
}
```
Zeiten in lokaler Zeit (aus dem `time`-Befehl). Wird im Flash (NVS) gespeichert.

### History (read)

Nach `{"cmd":"history","hours":24,"page":k}` liefert ein Read eine Seite mit bis zu 12 Punkten (passt in 512 Byte):

```json
{ "page": 0, "pages": 12, "interval_s": 600,
  "cols": ["t","air_temp_c","humidity_pct","water_level_pct","water_temp_c"],
  "rows": [[1764694800,22.1,57,73,19.6],[1764695400,22.0,57,73,19.6]] }
```
`t` = Unix-Zeit. Seite 0 = älteste Werte. Vorschlag: ein Messpunkt alle 10 min, Ringpuffer 48 h = 288 Punkte.

### Settings (read / write)

```json
{ "name": "Smart Garden", "plant_profile": "kraeuter", "wifi_ssid": "MeinWLAN", "wifi_pass": "…" }
```
`wifi_pass` ist nur schreibbar und wird beim Lesen nie zurückgegeben. WLAN ist optional (z. B. für MQTT/Home Assistant); der Garten funktioniert ohne.

## Offene Punkte für Hardware/Firmware

- Welche Sensoren kommen tatsächlich rein (Wasserstand, Wassertemperatur, Lux)?
- Gibt es Pumpe und Lüfter?
- Ein dimmbarer Lichtkanal oder mehrere (z. B. weiß + rot)? Dann wird `light` zu einer Liste von Kanälen.
