[Deutsch](README.md) · **English**

# gastrogarden

An open-source smart garden for indoors. The tub is a stainless steel gastronorm (GN) food pan,
surrounded by a 3D-printed housing with a grow lamp. An ESP32 controls the grow light and measures air and
water, and a phone app connects via Bluetooth and walks beginners through it from sowing to harvest.
No soldering required.

![GN 1/6 view](3d-druck/ansicht_gn1_6.jpg)

**Build your own:** step by step in the [assembly guide](docs/assembly-guide.md), all parts in the
[shopping list](docs/shopping-list.md).

## Current version: GN 1/6

- HENDI 806630 container, GN 1/6, 100 mm deep, 1.6 l, Kratky method (no pump), 1 to 2 herbs in coco plugs
- ready-assembled control board with a plug-in Seeed XIAO ESP32C3, 12 V plug-in power supply
- narrow housing, 202 × 210 mm footprint, electronics in a bay at the back, in three styles
- two 12 V LED bars, about 12 W together, SHT40 air sensor, DS18B20 water temperature probe, "water low" float switch
- one garden costs about €90 to €155 if you buy everything new; electronics, board and container
  are about €45 to €85 of that

## Large version: GN 1/2 with pump (draft)

- GN 1/2 container, 150 mm deep, approx. 9.5 l, 8 plants; during the day a 12 V pump drips onto every
  plant basket once an hour, so you top up less often
- the same control board (pump on J4), 2 LED bars approx. 12 W together, 12 V power supply with 2 A
- housing as a push-fit system without screws or tools, every part fits on a 220 mm print bed
- electronics, board and container about €70 to €115. Everything about it: [`docs/large-version.md`](docs/large-version.md)

![Push-fit system GN 1/2](3d-druck/stecksystem_gn1_2.png)

## Contents

| Folder | Contents |
|---|---|
| [`docs/`](docs/) | [Assembly guide](docs/assembly-guide.md), [shopping list](docs/shopping-list.md), BLE protocol between app and firmware |
| [`3d-druck/`](3d-druck/README.en.md) | 3D printing: STL files for GN 1/6 and GN 1/2 plus the editable models (GN 1/6: STEP and Partdown, GN 1/2: OpenSCAD) |
| [`hardware/`](hardware/README.en.md) | Parts, control board (KiCad, order files for JLCPCB), pinout |
| [`firmware/`](firmware/README.en.md) | ESP32 firmware (PlatformIO): light schedule, sensors, BLE, optional MQTT/Home Assistant |
| [`app/`](app/README.en.md) | Phone app (Expo/React Native) for Android and iOS, connects via Bluetooth LE |

The firmware's view of the protocol, with all additions, is in [`firmware/docs/BLE.en.md`](firmware/docs/BLE.en.md).

Folder and file names are German because the project started in German: *3d-druck* = 3D printing,
*platine* = circuit board, *fertigung* = manufacturing files.

## Status

Early development (version 0.1). None of it has been tested on real hardware yet, the new GN 1/6 housing (December 2026) has not been printed yet, the firmware has not yet
been compiled for the ESP32, and the app is not yet in the app stores.

## Languages

The documentation is available in German and English. The English version of a file sits next to it and
ends in `.en.md` (for the shopping list and assembly guide: `shopping-list.md`, `assembly-guide.md`).
If you change something, please update both versions.

## License

MIT, see [LICENSE](LICENSE).
