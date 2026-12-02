[Deutsch](ble-protokoll.md) · **English**

# Smart Garden – Bluetooth LE protocol (draft v0.1)

> **Status 2026-12-02:** The firmware has adopted this draft. The authoritative version is now
> [`firmware/docs/BLE.en.md`](../firmware/docs/BLE.en.md) (deviations marked [FW] there, e.g. `water_ok`,
> result under `last`, pairing mode). The app supports that version.

Interface between firmware (ESP32, BLE GATT server) and phone app (Expo/React Native, BLE client).
First draft from the app side, aligned with the firmware. The JSON payloads are deliberately the same as for
a later Wi-Fi/HTTP API, so the firmware only has to generate them once.

## Basics

- The device advertises with the name `SmartGarden-XXXX` (XXXX = last 2 bytes of the MAC) and the service UUID below.
- The app connects and requests MTU 512 (Android; iOS negotiates itself, usually 185).
- All payloads are UTF-8 JSON. Long values (up to 512 bytes) are transferred via normal long reads/writes; the BLE stack (NimBLE) handles that automatically.
- Notifications carry **no** large data, only a counter. The app then reads the value. That way the MTU doesn't matter.
- Units are in the field name (`_c`, `_pct`, `_s`, `_min`). Missing sensors = `null` or field omitted; the app then hides the tile.
- Security v0.1: "Just Works" pairing with bonding. Optionally a passkey later (6-digit number on display/log).

## GATT

Service `6e7a0001-5347-4152-4445-4e0000000001`

| Characteristic | UUID | Properties | Contents |
|---|---|---|---|
| Status | `6e7a0002-5347-4152-4445-4e0000000001` | read, notify | status JSON (below) |
| Command | `6e7a0003-5347-4152-4445-4e0000000001` | write (with response) | command JSON |
| Schedule | `6e7a0004-5347-4152-4445-4e0000000001` | read, write | schedule JSON |
| History | `6e7a0005-5347-4152-4445-4e0000000001` | read | one page of history |
| Settings | `6e7a0006-5347-4152-4445-4e0000000001` | read, write | settings JSON |

The standard Device Information service (0x180A) with firmware version (0x2A26) is welcome in addition, but not required.

### Status (read / notify)

Notify sends `{"u":17}` (change counter, ≤ 20 bytes), at most every 2 s and immediately after every command. Read returns:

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

- `mode`: `auto` = schedule in control, `manual` = overridden by the user.
- `pump`, `fan` are missing if the hardware doesn't have them.
- `alerts`: codes; known codes: `water_low`, `temp_high`, `sensor_error`, `time_not_set`.

### Command (write)

```json
{ "cmd": "light", "on": true, "brightness_pct": 60, "mode": "manual" }
{ "cmd": "light", "mode": "auto" }
{ "cmd": "pump", "on": true, "duration_s": 30 }
{ "cmd": "fan",  "on": false, "mode": "manual" }
{ "cmd": "time", "epoch": 1764702240, "tz": "CET-1CEST,M3.5.0,M10.5.0/3" }
{ "cmd": "history", "hours": 24, "page": 0 }
```

- Fields other than `cmd` are optional.
- `pump` with `duration_s` switches off when the time is up and returns to `auto`.
- `time`: the app sets the clock after every connection (POSIX TZ string), so the device needs no Wi-Fi/NTP for the schedule.
- `history` selects the page that is then read via the History characteristic.
- Invalid command: answer the write with an error (ATT error 0x80 "Application Error").

### Schedule (read / write)

```json
{
  "light": { "on": "06:00", "off": "22:00", "brightness_pct": 80, "sunrise_min": 15 },
  "pump":  { "interval_min": 120, "duration_s": 30 },
  "fan":   { "max_humidity_pct": 75, "max_temp_c": 28 },
  "alerts":{ "water_low_pct": 20, "max_temp_c": 32 }
}
```
Times are local time (from the `time` command). Stored in flash (NVS).

### History (read)

After `{"cmd":"history","hours":24,"page":k}` a read returns one page with up to 12 points (fits into 512 bytes):

```json
{ "page": 0, "pages": 12, "interval_s": 600,
  "cols": ["t","air_temp_c","humidity_pct","water_level_pct","water_temp_c"],
  "rows": [[1764694800,22.1,57,73,19.6],[1764695400,22.0,57,73,19.6]] }
```
`t` = Unix time. Page 0 = oldest values. Proposal: one data point every 10 min, ring buffer 48 h = 288 points.

### Settings (read / write)

```json
{ "name": "Smart Garden", "plant_profile": "kraeuter", "wifi_ssid": "MyWiFi", "wifi_pass": "…" }
```
`wifi_pass` is write-only and is never returned when reading. Wi-Fi is optional (e.g. for MQTT/Home Assistant); the garden works without it.

## Open points for hardware/firmware

- Which sensors are actually included (water level, water temperature, lux)?
- Is there a pump and a fan?
- One dimmable light channel or several (e.g. white + red)? Then `light` becomes a list of channels.
