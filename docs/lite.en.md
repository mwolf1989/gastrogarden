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

## Shopping list

Specific items on AliExpress, prices as of 5 December 2026 (they change often). Amazon could not be opened
while putting this together, so search links remain there. On AliExpress shipping is usually free only from
€10 order value, so best order everything at once.

### Electronics

| Part | Qty | € | Item | What to look for |
|---|---|---|---|---|
| **ESP32 relay board, 2 channels, DC 5–60 V** | 1 | 5.39 | [AliExpress (EYEWINK)](https://de.aliexpress.com/item/1005004191418371.html), same board: [LOTHYE, €8.39](https://de.aliexpress.com/item/1005004429619592.html) | **74 × 48 mm** per the seller's dimension drawing. "VCC" input 7–60 V, plus a 5 V output. Pin headers come **loose** (see Flash the firmware) |
| USB-to-serial adapter with jumper wires | 1 | 1.59 | [AliExpress (CP2104 with Dupont wires)](https://de.aliexpress.com/item/1005009224913166.html) | only for the first flash; 3.3 V signals |
| Plug-in power supply 12 V, 2 A, 5.5 × 2.1 mm | 1 | 2.89 | [AliExpress](https://de.aliexpress.com/item/1005007345020406.html) | choose the EU plug |
| DC socket 5.5 × 2.1 mm with screw terminal | 1 | 2.55 (5 pcs) | [AliExpress](https://de.aliexpress.com/item/1005002945660878.html), variant **"female"** | seller gives no dimensions. The sleeve in the outer cover is 13.8 × 11.8 mm inside |
| LED strip 12 V, 2835, **240 LEDs/m**, 1 m | 1 | 1.75 | [AliExpress](https://de.aliexpress.com/item/1005005975215427.html), variant 12 V, 240 LEDs/m, neutral or cool white | cut 150 mm (only at the marked cut points). See note on light |
| Connector for LED strip, 10 mm, 2-pin, with wire | 1 | 0.28 | [AliExpress](https://de.aliexpress.com/item/1005009641400926.html) | pick the width to match the strip (10 mm for 240 LEDs/m); clamps on without soldering |
| 2-core wire 0.5 mm², about 1 m | 1 | 2–4 | [Amazon (search)](https://www.amazon.de/s?k=Litze+2+adrig+0.5mm2+rot+schwarz) | extends the connector into the electronics module (cable path at least 60 cm) |
| Lever connectors Wago 221-413 (3-way), plus 1 × 221-412 | 3 | about 2 | [Amazon (search)](https://www.amazon.de/s?k=Wago+221-413), [AliExpress (set, "original" per seller)](https://de.aliexpress.com/item/1005012139261623.html) | 2 × 221-413 for +12 V and ground, 1 × 221-412 for the LED wire extension |
| Aluminium profile 17 × 8 mm with diffuser, 1 m | 1 | 4–8 | [Amazon (search)](https://www.amazon.de/s?k=Aluprofil+LED+17x8+Diffusor) or a DIY store | on AliExpress only in expensive 2 m packs; saw to 150 mm |
| Cable ties up to 5 mm wide | 2 | – | usually on hand | hold the board on `relay_tray` |

**Note on light:** A ready-made 150 mm 12 V full-spectrum bar with a soldered cable was not available on
AliExpress as a single part. So this uses a normal 12 V strip, double row with 240 LEDs per metre, in
neutral white (4000 K) or cool white (6000 K). White light is enough for herbs and lettuce. The seller gives
no wattage; strips of this kind usually draw about 20 W/m, so about 3 W on 150 mm (estimate). That is half
the planned 6 W: set the lamp to the lowest step. For more light, pick a brighter strip with higher power
(check the "W/m" figure). The strip sticks into the aluminium profile, the connector clips onto the cut end.

### Already on hand or as in the normal list

| Part | Qty | Where |
|---|---|---|
| Stainless container HENDI 806630, GN 1/6 | 1 | [Amazon](https://www.amazon.de/dp/B06Y27SG7J) |
| **Water level indicator** Leni size 12 cm (EAN 4004256260115) | 1 | [Amazon (search)](https://www.amazon.de/s?k=Leni+Wasserstandsanzeiger+12+cm); a longer size for GN 1/2 (not checked) |
| M3 screws: 8 × M3 × 10 with nut, 4 × M3 × 8, 2 × M3 × 8 countersunk | – | as in the [shopping list](shopping-list.md#3-3d-printing-and-screws) item 15 |
| Filament (ABS, PETG or ASA; no PLA) | about 1 kg | as in the shopping list item 14 |
| Coco pellets, hydro fertiliser, seeds | – | as in the shopping list items 10 and 11 |

Air sensor, DS18B20, Qwiic cable, float switch, control board and XIAO are not needed.

**Electronics total (AliExpress, without profile and wire):** about €15, with profile, wire and connectors about €25 to €30.

## Printing

The Lite versions of the parts end in `_lite` and are in every style folder. They replace the normal
parts. Everything else (frame, arch, plant baskets, plugs) stays the same. `float_stalk` is not needed.

**Left or right?** On GN 1/6 the plants are at the front, and the module with the relay board sits on the **left** as
seen from the front. On GN 1/2 it sits on the **right**. The table calls it the "electronics module" and the other one
the "empty module".

![GN 1/6 Lite garden with water level indicator](../3d-druck/lite_gn1_6.jpg)

| Part | Qty | instead of | What is different |
|---|---|---|---|
| `lid_lite` (GN 1/2: `lid_q1_lite` … `lid_q4_lite`) | 1 (4) | `lid` | no 7 mm hole for the temperature probe. GN 1/2: also no cable notch on the left, the right one stays for the pump |
| `lid_cover_lite` | GN 1/6 only: 1 | `lid_cover` | lid cover with a hole for the water level indicator |
| `side_module_lite` | 2 | `side_module` | no USB window, the hole grid runs through |
| `module_cover_lite` | 1 | `module_cover` | for the electronics module. A sleeve inside holds the DC socket with screw terminal, its hole sits centred above the relay board. Visible side on the bed, sleeve up |
| `module_cover_blind_lite` | 1 | `module_cover` | for the empty module, no hole |
| `relay_tray` | 1 | – | carrier plate, prints flat. Goes on the four standoffs in the electronics module instead of the control board |
| `gauge_ring` | 1 | `float_stalk` | print collar down. Holds the water level indicator in the lid's 25 mm hole |

**Refilling:** through the fill port (about 25 mm, plug `plug_fill`) until the indicator shows "Max".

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
2. Connect the adapter with jumper wires to the six holes of the programming header ("Burn interface", next to the buttons): **GND to GND, TX to RX, RX to TX**, 5 V to 5 V.
   The pin headers come loose with the board. Without soldering: put a 6-pin piece of header loosely into the holes,
   plug the jumper wires on and press the header slightly at an angle while flashing (about 1 minute) so all pins
   make contact. If it stops with an error, just try again.
3. Hold the **IO0** button, plug in the adapter, release IO0.
4. In Chrome or Edge open [esptool-js](https://espressif.github.io/esptool-js/), "Connect",
   `gastrogarden-lite16-komplett.bin` at address **0x0**, "Program".
5. Unplug the adapter. The board's status LED blinks fast when you hold IO0 for 3 s (pairing mode).

Build it yourself: `pio run -e lite16 -t upload` (or `lite12`).

## Install and connect

1. Strap the board onto `relay_tray` with two cable ties, relay screw terminals towards the outer cover.
   The tray sits on the four standoffs in the electronics module, like the control board.
2. **Power:** push the DC socket with screw terminal into the sleeve on the electronics module's outer cover from inside, plug the power supply in from outside. From its **+** to a lever connector,
   from there to the board's power input (+) and to **COM** of relay 1 (on GN 1/2 also COM of relay 2). From
   **−** via the second lever connector to the board (−) and to minus of the LED strip (and the pump).
3. **Light:** **NO** of relay 1 to plus of the LED strip.
4. **Pump (GN 1/2 only):** **NO** of relay 2 to plus of the pump.
5. **Water level:** put `gauge_ring` into the 25 mm hole in the lid; on GN 1/6 fit the lid cover `lid_cover_lite` over
   it. Then push the indicator in until it stands on the bottom.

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
- The board from the shopping list is 74 × 48 mm per the seller's dimension drawing (not measured). Checked
  with OpenSCAD in installed position: it fits every GN 1/6 module in all three styles and GN 1/2 Riffel. In
  GN 1/2 Apple and Braun, placed centred, it hits the reinforcement of the rail groove, because it is 3 mm
  wider than the 45 mm assumed so far. There it only fits if it overhangs the tray by 2 mm towards the outer
  cover and starts 10 to 11 mm from the front end of the tray; clearance to the wall is then only about
  0.6 mm. Measure the real board first. In general a board up to 45 × 90 × 24 mm fits every module.
- Dimensions of the DC socket with screw terminal (the seller gives none).
- The Leni indicator's diameter (about 18 mm) and the right size for GN 1/2.
- The firmware compiles for the board but has not been tested on real hardware.
