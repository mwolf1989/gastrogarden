[Deutsch](lite.md) · **English**

# Lite version: ready-made relay board instead of our own board

The Lite version needs no custom board. A ready-made ESP32 board with two relays switches the light on a
schedule, and on the large version also the pump. The app connects over Bluetooth as usual. A mechanical
hydroponics water level indicator in the lid shows the water level. Nothing needs soldering.

## Lite or control board?

| | Lite (relay board) | Control board (XIAO) |
|---|---|---|
| Light | on/off on a schedule | dimmable, with sunrise and sunset |
| Pump (GN 1/2) | relay 2 | MOSFET output J4 |
| Sensors | none; read the level on the indicator | air, water temperature, float switch with app warning |
| Buying | single unit, in stock, about €10 to €15 | at least 5 from JLCPCB, about €60 to €90 (shared €10 to €16 plus XIAO) |
| Flashing | once with a USB-to-serial adapter | over USB-C on the XIAO |
| Noise | relay clicks when switching | silent |

## Shopping list (instead of items 1 and 1b of the normal list)

Prices are estimates; links are search links.

| Part | Qty | approx. € | What to look for | Amazon | AliExpress |
|---|---|---|---|---|---|
| **ESP32 relay board, 2 channels** (e.g. LC Technology "ESP32 Relay X2") | 1 | 8–15 | ESP32-WROOM, 2 relays, input that takes **12 V** (7–30 V or 5–60 V depending on seller), at most 45 × 90 mm | [Search](https://www.amazon.de/s?k=ESP32+relay+module+2+channel+DC+5-60V) | [Search](https://de.aliexpress.com/w/wholesale-ESP32-relay-x2-DC5-60V.html) |
| USB-to-serial adapter 3.3 V (CP2102 or CH340) with jumper wires | 1 | 3–5 | only for the first flash; set to **3.3 V** | [Search](https://www.amazon.de/s?k=CP2102+USB+TTL+adapter) | [Search](https://de.aliexpress.com/w/wholesale-CP2102-USB-TTL.html) |
| DC socket 5.5 × 2.1 mm with screw terminal | 1 | 1–2 | adapter socket, the power supply plugs in | [Search](https://www.amazon.de/s?k=DC+socket+5.5x2.1+screw+terminal) | [Search](https://de.aliexpress.com/w/wholesale-DC-female-5.5x2.1-screw-terminal.html) |
| Lever connectors (Wago 221, 3-way) | 2 | 2 | connect +12 V to board and relays without soldering | [Search](https://www.amazon.de/s?k=Wago+221-413) | – |
| Cable ties, up to 5 mm wide | 2 | – | hold the board on the tray | – | – |
| **Hydroponics water level indicator**, Leni size 12 cm (EAN 4004256260115, item P 6222) | 1 | 3–6 | for GN 1/6. For GN 1/2 (150 mm deep) a longer size, e.g. 19 cm (not checked) | [Search](https://www.amazon.de/s?k=Leni+Wasserstandsanzeiger+12+cm) | – |

Power supply, LED strip, container and everything else as in the [shopping list](shopping-list.md). Air
sensor, DS18B20, Qwiic cable and float switch are not needed.

## Printing

The Lite versions of the parts end in `_lite` and are in every style folder. They replace the normal
parts. Everything else (frame, arch, plant baskets, plugs) stays the same. `float_stalk` is not needed.

![Lite parts compared](../3d-druck/lite_teile.png)

| Part | Qty | instead of | What is different |
|---|---|---|---|
| `lid_lite` (GN 1/2: `lid_q1_lite` … `lid_q4_lite`) | 1 (4) | `lid` | no 7 mm hole for the temperature probe, no cable notch on the left. The right notch stays for the pump or a float switch |
| `side_module_lite` | 2 | `side_module` | no USB window at the front, the hole grid runs through |
| `module_cover_lite` | 1 | `module_cover` | right side. A sleeve inside holds the DC socket with screw terminal, its hole sits centred above the relay board. Visible side on the bed, sleeve up |
| `module_cover_blind_lite` | 1 | `module_cover` | left side, no hole |
| `relay_tray` | 1 | – | carrier plate, prints flat. Goes on the four standoffs in the right module instead of the control board |
| `gauge_ring` | 1 | `float_stalk` | print collar down. Holds the water level indicator in the lid's 25 mm hole |

**Refilling:** through the fill port (25 mm, plug `plug_fill`) until the indicator shows "Max".

The sleeve is 13.8 × 11.8 mm inside with a spring slot on top. Common sockets with screw terminals are
about 13 × 11 mm in cross-section (seller figures, not measured). Push the socket in from the inside until
it rests against the cover; the power plug goes in from outside through the 11 mm hole. If it does not
fit, change `dcl_in` in `smart_garden.scad` and re-export with `-D lite=true`.

The ring is made for a tube of about 18 mm diameter (seller's figure, not measured). If it does not fit,
change `gauge_d` in `3d-druck/smart_garden.scad` and re-export.

## Flash the firmware

The relay board usually has no USB, so flash it once with the USB-to-serial adapter, ideally before it goes
into the housing:

1. On GitHub, open the **Actions** tab, the latest green "Firmware" run, and download the artifact
   `firmware-lite16` (GN 1/2 with pump: `firmware-lite12`).
2. Connect the adapter to the board's pin header with jumper wires: **GND to GND, TX to RX, RX to TX**, 5 V to 5 V.
3. Hold the **IO0** button, plug in the adapter, release IO0.
4. In Chrome or Edge open [esptool-js](https://espressif.github.io/esptool-js/), "Connect",
   `gastrogarden-lite16-komplett.bin` at address **0x0**, "Program".
5. Unplug the adapter. The board's status LED blinks fast when you hold IO0 for 3 s (pairing mode).

Build it yourself: `pio run -e lite16 -t upload` (or `lite12`).

## Install and connect

1. Strap the board onto `relay_tray` with two cable ties, relay screw terminals towards the outer cover.
   The tray sits on the four standoffs in the right module, like the control board.
2. **Power:** push the DC socket with screw terminal into the sleeve on the right outer cover from inside, plug the power supply in from outside. From its **+** to a lever connector,
   from there to the board's power input (+) and to **COM** of relay 1 (on GN 1/2 also COM of relay 2). From
   **−** via the second lever connector to the board (−) and to minus of the LED strip (and the pump).
3. **Light:** **NO** of relay 1 to plus of the LED strip.
4. **Pump (GN 1/2 only):** **NO** of relay 2 to plus of the pump.
5. **Water level:** put `gauge_ring` into the 25 mm hole in the lid and push the indicator in until it stands
   on the bottom.

With Kratky the water level is meant to drop so the roots get air. Top up when the indicator shows "Min".

**Optional float switch:** if you have one, connect it to **IO27** and **GND** on the pin header (jumper wire
and lever connector). The app then warns when the tank is empty and the pump never runs dry. Without a float
switch the firmware always reports "water ok", and the GN 1/2 pump has no dry-run protection.

## What the app shows

Light, schedule and pump work as usual. The tiles for air and water temperature stay empty ("–").
Brightness and sunrise can be set but have no effect: the relay switches on when the ramp starts and off
when it ends.

## Not checked yet

- The pins (relay 1 GPIO16, relay 2 GPIO17, button IO0, LED GPIO23) come from the ESPHome device database
  for the LC Technology board. Other boards may use other pins: then adjust `firmware/include/pins.h`.
- Board dimensions vary by seller. A board up to 45 × 90 × 24 mm fits in every module of all three styles
  (checked with OpenSCAD in installed position).
- The Leni indicator's diameter (about 18 mm) and the right size for GN 1/2.
- The firmware compiles for the board but has not been tested on real hardware.
