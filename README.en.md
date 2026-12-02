[Deutsch](README.md) · **English**

# gastrogarden

An open-source smart garden for indoors. A stainless steel gastronorm (GN) food pan serves as the tub,
surrounded by a 3D-printed housing with a lamp arch. An ESP32 controls the grow light and measures air and
water, and a phone app connects via Bluetooth and guides even complete beginners from sowing to harvest.
No soldering required.

![GN 1/6 view](3d-druck/ansicht_gn1_6.png)

**Build your own:** step by step in the [assembly guide](docs/assembly-guide.md), all parts in the
[shopping list](docs/shopping-list.md).

## Current version: GN 1/6

- HENDI 806630 container, GN 1/6, 100 mm deep, 1.6 l, Kratky method (no pump), 1 to 2 herbs in coco plugs
- ready-assembled control board with a plug-in Seeed XIAO ESP32C3, 12 V plug-in power supply
- 12 V LED bar about 6 W, SHT40 air sensor, DS18B20 water temperature probe, "water low" float switch
- one garden costs about €85 to €145 if you buy everything new; electronics, board and container
  are about €40 to €75 of that

## Contents

| Folder | Contents |
|---|---|
| [`docs/`](docs/) | [Assembly guide](docs/assembly-guide.md), [shopping list](docs/shopping-list.md), BLE protocol between app and firmware |
| [`3d-druck/`](3d-druck/README.en.md) | 3D printing: parametric OpenSCAD model, STL files for GN 1/6 and GN 1/2 |
| [`hardware/`](hardware/README.en.md) | Parts, control board (KiCad, order files for JLCPCB), pinout |
| [`firmware/`](firmware/README.en.md) | ESP32 firmware (PlatformIO): light schedule, sensors, BLE, optional MQTT/Home Assistant |
| [`app/`](app/README.en.md) | Phone app (Expo/React Native) for Android and iOS, connects via Bluetooth LE |

The firmware's view of the protocol, with all additions, is in [`firmware/docs/BLE.en.md`](firmware/docs/BLE.en.md).

Folder and file names are German because the project started in German: *3d-druck* = 3D printing,
*platine* = circuit board, *fertigung* = manufacturing files.

## Status

Early development (version 0.1). None of it has been tested on real hardware yet, the firmware has not yet
been compiled for the ESP32, and the app is not yet in the app stores.

## Languages

The documentation is available in German and English. The English version of a file sits next to it and
ends in `.en.md` (for the shopping list and assembly guide: `shopping-list.md`, `assembly-guide.md`).
If you change something, please update both versions.

## License

MIT, see [LICENSE](LICENSE).
