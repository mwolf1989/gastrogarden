[Deutsch](BLE.md) · **English**

# BLE interface: implementation in the firmware

Based on the protocol draft [`docs/ble-protocol.md`](../../docs/ble-protocol.md) (v0.1).
This is how the firmware implements it. Deviations and additions are marked **[FW]**.

## Advertising and connection

- The name `SmartGarden-XXXX` (last 2 bytes of the BT MAC) is in the **scan response**, the service UUID in the advertising packet. **[FW]** Both together don't fit into 31 bytes. The app should filter by service UUID.
- MTU up to 517, values up to 512 bytes via long read/write.
- Several phones at the same time are possible.
- Device Information (0x180A): 0x2A26 firmware version, 0x2A24 hardware variant (`gn16-c3` small, `gn12-c3` large with pump, `gn11-s3` old reference), 0x2A29 manufacturer.

## Pairing (security)

- "Just Works" with bonding and LE Secure Connections.
- **[FW]** Status and History can be read without pairing. Command, Schedule and Settings require an encrypted connection; the app then pairs automatically.
- **[FW]** New phones may only pair in **pairing mode**: 5 min after power-on as long as no phone is paired yet, or 2 min after holding the BOOT button for 3 s. The status LED then blinks fast. Otherwise the firmware aborts pairing. The app should then show the hint "Hold the button on the device for 3 seconds".

## GATT

Service `6e7a0001-5347-4152-4445-4e0000000001`

| Characteristic | UUID | Properties |
|---|---|---|
| Status | `6e7a0002-…` | read, notify |
| Command | `6e7a0003-…` | write (encrypted), **[FW]** read = response to the last command |
| Schedule | `6e7a0004-…` | read, write (encrypted) |
| History | `6e7a0005-…` | read |
| Settings | `6e7a0006-…` | read, write (both encrypted) |

## Errors on writes **[FW]**

NimBLE can no longer reject a write with an ATT error inside the callback. Therefore:

- Every write is accepted. The result then appears in the status under `last` and is reported immediately via notify:
  `"last": {"cmd": "pump", "ok": false, "err": "Wasserstand zu niedrig"}` (error texts are German).
  For Schedule and Settings, `cmd` is then `"schedule"` or `"settings"`.
- After a command the app can also read the Command characteristic: `{"cmd":"light","ok":true}`.
- An invalid Schedule/Settings write changes nothing (all or nothing).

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

- Notify: `{"u":17}`, at most every 2 s, immediately after commands, otherwise at least every 10 s.
- **[FW]** `t`: device time (Unix), 0 = not set.
- **[FW]** `s.water_ok`: The small version only has a "water low" float switch. `water_level_pct` is always `null` there. The app then shows "water ok / refill" instead of a percentage.
- **[FW]** `light.channels_pct`: one number per light channel (small version 1 channel, large 2: white, red). `brightness_pct` is the overall brightness.
- `pump` and `fan` are missing in the small version (Kratky, no fan). The large version GN 1/2 (`gn12`) has `pump` without `fan`: `{"on":false,"mode":"auto","next_s":1200,"blocked":"night"}`. **[FW]** `pump.blocked`: why the pump may not run right now: `water_low` (float empty), `night` (quiet at night), `off` (pump schedule off) or `null`. The app recognises the large version by `pump` being present in the status. The old GN 1/1 reference also has `fan.speed_pct`.
- `alerts`: `water_low`, `temp_high`, `sensor_error` (air sensor missing/not responding), `time_not_set`.

## Commands

```json
{ "cmd": "light", "on": true, "brightness_pct": 60, "mode": "manual" }
{ "cmd": "light", "on": true, "minutes": 60 }
{ "cmd": "light", "mode": "auto" }
{ "cmd": "time", "epoch": 1764702240, "tz": "CET-1CEST,M3.5.0,M10.5.0/3" }
{ "cmd": "history", "hours": 24, "page": 0 }
{ "cmd": "reboot" }
{ "cmd": "factory_reset" }
```

Only with pump (GN 1/2): `{"cmd":"pump","on":true,"duration_s":30}`. A manual run is allowed at night too, but never when the water is empty. GN 1/1 only: `{"cmd":"fan","speed_pct":70}`, `{"cmd":"fan","mode":"auto"}`.

- `light` with `on` or `brightness_pct` switches to `manual`. **[FW]** Optional `minutes`: back to `auto` afterwards. Without `minutes`, `manual` ends at the next switching point of the schedule.
- Without the clock set, the light stays off in automatic mode. The app should send `time` after every connection.
- **[FW]** `reboot`, `factory_reset` added.

## Schedule

```json
{
  "light":  { "on": "06:00", "off": "22:00", "brightness_pct": 80, "sunrise_min": 15, "channels_pct": [100] },
  "pump":   { "interval_min": 60, "duration_s": 15, "day_only": true },
  "fan":    { "speed_pct": 30, "max_humidity_pct": 75, "max_temp_c": 28 },
  "alerts": { "water_low_pct": 20, "max_temp_c": 32 }
}
```

- Partial updates are allowed, e.g. only `{"light":{"off":"21:00"}}`.
- `sunrise_min` applies to sunrise **and** sunset. `off` may be before `on` (light across midnight).
- **[FW]** `light.channels_pct`: channel mix at full brightness. `pump.interval_min = 0` disables the pump schedule. **[FW]** `pump.day_only`: automatic runs only between `light.on` and `light.off` (default for `gn12`: on, 60 min / 15 s). `fan.speed_pct` is the base speed.
- `pump`/`fan` are stored in the small version but not used.

## History

```json
{ "page": 0, "pages": 12, "interval_s": 600,
  "cols": ["t","air_temp_c","humidity_pct","water_temp_c","water_ok","light_pct"],
  "rows": [[1764694800,22.1,57,19.6,1,80]] }
```

- One point every 10 min, ring buffer 48 h (288 points), 12 rows per page, page 0 = oldest.
- **[FW]** Columns `water_ok` (1/0) and `light_pct` instead of `water_level_pct`. Missing values are `null`.
- **[FW]** The history is kept in RAM and is empty after a power cut. It only starts once the clock is set.

## Settings

```json
{ "name": "Smart Garden", "plant_profile": "kraeuter", "tz": "CET-1CEST,M3.5.0,M10.5.0/3",
  "wifi_ssid": "MyWiFi", "mqtt_host": "192.168.1.10", "mqtt_port": 1883, "mqtt_user": "" }
```

- Additionally writable: `wifi_pass` and `mqtt_pass`; neither is ever returned.
- **[FW]** `tz` and `mqtt_*` added. An empty `wifi_ssid` turns Wi-Fi off.
