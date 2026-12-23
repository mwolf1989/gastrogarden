[Deutsch](README.md) · **English**

# Firmware

Firmware for the open-source smart garden in a stainless steel GN container. It controls the grow light on a
schedule, reads the sensors and talks to the phone app via Bluetooth LE. Wi-Fi is optional and only used for
the time (NTP) and Home Assistant (MQTT).

Flashing for beginners, step by step: [`docs/assembly-guide.md`](../docs/assembly-guide.md#7-flash-the-firmware).

## Hardware variants

| Variant | Build | Controller | Features |
|---|---|---|---|
| **GN 1/6 (current)** | `pio run -e gn16` | control board with Seeed XIAO ESP32C3 | 1 LED channel 12 V, 2 bars ~12 W together, AHT20/SHT40, DS18B20, "water low" float switch, Kratky without pump |
| **GN 1/2 with pump** | `pio run -e gn12` | same control board | as GN 1/6, plus 12 V pump on J4 (drip irrigation, 15 s every 60 min, daytime only, dry-run protection via the float), 2 LED bars on J3. See [`docs/large-version.md`](../docs/large-version.md) |
| **Lite GN 1/6 / GN 1/2** | `pio run -e lite16` / `lite12` | ready-made ESP32 relay board (2 relays, e.g. LC Technology "ESP32 Relay X2") | light on/off on a schedule only on relay 1, no sensors, optional float switch on IO27; `lite12` switches the pump on relay 2. See [`docs/lite.en.md`](../docs/lite.en.md) |
| GN 1/1 (old reference) | `pio run -e gn11` | ESP32-S3-DevKitC-1 | 2 LED channels, pump with dry-run protection, fan |

Pinout: `include/pins.h` (from the hardware document). Change it only there.

## Features

- Light schedule with on/off time, sunrise and sunset (linear dimming), also across midnight, gamma correction.
- Manual override via app, Home Assistant or button; back to automatic at the next switching point or when it expires.
- Sensors are detected automatically (SHT40 or AHT20, DS18B20, optional BH1750). Missing sensors report `null`.
- Debounced float switch; alarm `water_low`, status LED blinks slowly.
- History of the last 48 h in RAM (every 10 min).
- BLE GATT server according to `docs/BLE.md` ([English](docs/BLE.en.md)), pairing only in pairing mode.
- Optional Wi-Fi: NTP time, MQTT with Home Assistant auto-discovery (sensors, light, light automation, water-low alarm).
- Settings stored permanently in flash (NVS).

## Operation on the device (BOOT button)

| Press | Effect |
|---|---|
| short | light on/off (manual, until the next switching point) |
| 3 s | pairing mode for 2 min (LED blinks fast) |
| 10 s | factory reset, delete all pairings, restart |

## Build and flash

```bash
pip install platformio
pio run -e gn16 -t upload      # flash the XIAO via USB-C (if it fails: hold BOOT, press RESET)
pio device monitor             # log at 115200 baud
pio test -e native             # logic tests on the PC
```

On first start with real hardware, check:
1. Float switch: if the status reports `water_ok: false` with a full tank, set `FLOAT_EMPTY_LEVEL` to `HIGH` in `include/pins.h` (or turn the float over on its stem).
2. The log shows which sensors were detected (`Klima=1` SHT40, `2` AHT20).

## Code structure

| File | Contents |
|---|---|
| `lib/garden_logic` | light curve, pump schedule, time format. No Arduino, with tests in `test/` |
| `src/hardware.*` | PWM, sensors, button, LED |
| `src/controller.*` | control logic, status/history JSON, commands. BLE and MQTT only use this layer |
| `src/settings.*` | schedule and device settings, NVS |
| `src/ble_api.*` | GATT server |
| `src/net.*` | Wi-Fi, NTP, MQTT/Home Assistant |

## MQTT topics

Base `smartgarden/<id>` (id = last 3 bytes of the MAC): `status` (status JSON), `light` and `light/set` (HA JSON schema),
`light/auto/set` (ON/OFF), `cmd` (commands as over BLE), `result`, `avail`.

## Status

Version 0.1.0, not yet tested on real hardware. GitHub builds all variants (`gn16`, `gn12`, `lite16`, `lite12`, `gn11`) and runs the
logic tests on every change. Compiled does not mean tested on hardware.

Ready-made firmware without a toolchain: open the latest green "Firmware" run in the repository's **Actions** tab
and download the `firmware-gn16` artifact (large version: `firmware-gn12`). It contains `gastrogarden-gn16-komplett.bin` and an `ANLEITUNG.txt`
for flashing in the browser (Chrome or Edge, esptool-js, address 0x0).

Code comments and log messages are in German.
