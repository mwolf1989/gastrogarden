**Deutsch** · [English](BLE.en.md)

# BLE-Schnittstelle: Umsetzung in der Firmware

Grundlage ist der Protokoll-Entwurf [`docs/ble-protokoll.md`](../../docs/ble-protokoll.md) (v0.1).
Die Firmware setzt ihn so um. Abweichungen und Ergänzungen sind mit **[FW]** markiert.

## Werbung und Verbindung

- Name `SmartGarden-XXXX` (letzte 2 Byte der BT-MAC) steht in der **Scan-Antwort**, die Service-UUID im Advertising-Paket. **[FW]** Beides zusammen passt nicht in 31 Byte. Die App sollte nach der Service-UUID filtern.
- MTU bis 517, Werte bis 512 Byte per Long-Read/-Write.
- Mehrere Handys gleichzeitig sind möglich.
- Device Information (0x180A): 0x2A26 Firmware-Version, 0x2A24 Hardware-Variante (`gn16-c3` klein, `gn12-c3` groß mit Pumpe, `gn11-s3` alte Referenz), 0x2A29 Hersteller.

## Kopplung (Sicherheit)

- „Just Works“ mit Bonding und LE Secure Connections.
- **[FW]** Status und History sind ohne Kopplung lesbar. Command, Schedule und Settings verlangen eine verschlüsselte Verbindung, die App koppelt dann automatisch.
- **[FW]** Neue Handys dürfen sich nur im **Kopplungsmodus** koppeln: 5 min nach dem Einschalten, solange noch kein Handy gekoppelt ist, oder 2 min nach 3 s Druck auf den BOOT-Taster. Die Status-LED blinkt dann schnell. Sonst bricht die Firmware die Kopplung ab. Die App sollte dann den Hinweis „Taste am Gerät 3 Sekunden drücken“ zeigen.

## GATT

Service `6e7a0001-5347-4152-4445-4e0000000001`

| Characteristic | UUID | Eigenschaften |
|---|---|---|
| Status | `6e7a0002-…` | read, notify |
| Command | `6e7a0003-…` | write (verschlüsselt), **[FW]** read = Antwort auf den letzten Befehl |
| Schedule | `6e7a0004-…` | read, write (verschlüsselt) |
| History | `6e7a0005-…` | read |
| Settings | `6e7a0006-…` | read, write (beides verschlüsselt) |

## Fehler bei Schreibzugriffen **[FW]**

NimBLE kann einen Write im Callback nicht mehr mit einem ATT-Fehler ablehnen. Darum gilt:

- Jeder Write wird angenommen. Das Ergebnis steht danach im Status unter `last` und wird sofort per Notify gemeldet:
  `"last": {"cmd": "pump", "ok": false, "err": "Wasserstand zu niedrig"}`.
  Für Schedule und Settings heißt `cmd` dann `"schedule"` bzw. `"settings"`.
- Nach einem Befehl kann die App auch die Command-Characteristic lesen: `{"cmd":"light","ok":true}`.
- Ein ungültiger Schedule/Settings-Write ändert nichts (alles oder nichts).

## Status

```json
{
  "u": 17, "fw": "0.1.0", "up": 12345, "t": 1764702240,
  "s": { "air_temp_c": 22.4, "humidity_pct": 58, "water_ok": true, "water_level_pct": null,
         "water_temp_c": 19.8, "light_lux": null },
  "light": { "on": true, "brightness_pct": 80, "channels_pct": [80], "mode": "auto" },
  "alerts": [],
  "last": { "cmd": "light", "ok": true }
}
```

- Notify: `{"u":17}`, höchstens alle 2 s, nach Befehlen sofort, sonst spätestens alle 10 s.
- **[FW]** `t`: Uhrzeit des Geräts (Unix), 0 = nicht gestellt.
- **[FW]** `s.water_ok`: Die kleine Version hat nur einen Schwimmer „Wasser leer“. `water_level_pct` ist dort immer `null`. Die App zeigt dann „Wasser ok / nachfüllen“ statt Prozent.
- **[FW]** `light.channels_pct`: eine Zahl je Lichtkanal (kleine Version 1 Kanal, große 2: weiß, rot). `brightness_pct` ist die Gesamthelligkeit.
- `pump` und `fan` fehlen bei der kleinen Version (Kratky, kein Lüfter). Die große Version GN 1/2 (`gn12`) hat `pump` ohne `fan`: `{"on":false,"mode":"auto","next_s":1200,"blocked":"night"}`. **[FW]** `pump.blocked`: warum die Pumpe gerade nicht laufen darf: `water_low` (Schwimmer leer), `night` (Nachtruhe), `off` (Pumpenplan aus) oder `null`. Die App erkennt die große Version daran, dass `pump` im Status steht. Die alte Referenz GN 1/1 hat zusätzlich `fan.speed_pct`.
- `alerts`: `water_low`, `temp_high`, `sensor_error` (Luftsensor fehlt/antwortet nicht), `time_not_set`.

## Befehle

```json
{ "cmd": "light", "on": true, "brightness_pct": 60, "mode": "manual" }
{ "cmd": "light", "on": true, "minutes": 60 }
{ "cmd": "light", "mode": "auto" }
{ "cmd": "time", "epoch": 1764702240, "tz": "CET-1CEST,M3.5.0,M10.5.0/3" }
{ "cmd": "history", "hours": 24, "page": 0 }
{ "cmd": "reboot" }
{ "cmd": "factory_reset" }
```

Nur mit Pumpe (GN 1/2): `{"cmd":"pump","on":true,"duration_s":30}`. Ein Handlauf ist auch nachts erlaubt, aber nie bei leerem Wasser. Nur GN 1/1: `{"cmd":"fan","speed_pct":70}`, `{"cmd":"fan","mode":"auto"}`.

- `light` mit `on` oder `brightness_pct` schaltet auf `manual`. **[FW]** Optional `minutes`: danach zurück zu `auto`. Ohne `minutes` endet `manual` am nächsten Schaltpunkt des Zeitplans.
- Ohne gestellte Uhr bleibt das Licht im Automatikbetrieb aus. Die App sollte nach jedem Verbinden `time` senden.
- **[FW]** `reboot`, `factory_reset` ergänzt.

## Schedule

```json
{
  "light":  { "on": "06:00", "off": "22:00", "brightness_pct": 80, "sunrise_min": 15, "channels_pct": [100] },
  "pump":   { "interval_min": 60, "duration_s": 15, "day_only": true },
  "fan":    { "speed_pct": 30, "max_humidity_pct": 75, "max_temp_c": 28 },
  "alerts": { "water_low_pct": 20, "max_temp_c": 32 }
}
```

- Teil-Updates erlaubt, z. B. nur `{"light":{"off":"21:00"}}`.
- `sunrise_min` gilt für Sonnenauf- **und** -untergang. `off` darf vor `on` liegen (Licht über Mitternacht).
- **[FW]** `light.channels_pct`: Mischung der Kanäle bei voller Helligkeit. `pump.interval_min = 0` schaltet den Pumpenplan ab. **[FW]** `pump.day_only`: automatische Läufe nur zwischen `light.on` und `light.off` (Standard bei `gn12`: an, 60 min / 15 s). `fan.speed_pct` ist die Grunddrehzahl.
- `pump`/`fan` werden bei der kleinen Version gespeichert, aber nicht genutzt.

## History

```json
{ "page": 0, "pages": 12, "interval_s": 600,
  "cols": ["t","air_temp_c","humidity_pct","water_temp_c","water_ok","light_pct"],
  "rows": [[1764694800,22.1,57,19.6,1,80]] }
```

- Ein Punkt alle 10 min, Ringpuffer 48 h (288 Punkte), 12 Zeilen je Seite, Seite 0 = älteste.
- **[FW]** Spalten `water_ok` (1/0) und `light_pct` statt `water_level_pct`. Fehlende Werte sind `null`.
- **[FW]** Der Verlauf liegt im RAM und ist nach einem Stromausfall leer. Er beginnt erst, wenn die Uhr gestellt ist.

## Settings

```json
{ "name": "Smart Garden", "plant_profile": "kraeuter", "tz": "CET-1CEST,M3.5.0,M10.5.0/3",
  "wifi_ssid": "MeinWLAN", "mqtt_host": "192.168.1.10", "mqtt_port": 1883, "mqtt_user": "" }
```

- Schreibbar zusätzlich `wifi_pass` und `mqtt_pass`; beide werden nie zurückgegeben.
- **[FW]** `tz` und `mqtt_*` ergänzt. Leeres `wifi_ssid` schaltet WLAN ab.
