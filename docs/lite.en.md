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

## Shopping list (Amazon)

One GN 1/6 garden, complete, no soldering. The links open a search on amazon.de. **They are not checked**,
because Amazon could not be opened while writing this. So there are no prices here, only the details that must
match on the item you choose.

| # | Part | Qty | Amazon | Must match | Do not buy |
|---|---|---|---|---|---|
| 1 | **ESP32 relay board, 2 relays** | 1 | [Search](https://www.amazon.de/s?k=ESP32+Relais+Modul+2+Kanal+ESP32-WROOM-32E+DC+5-60V) | metal module marked **ESP32-WROOM-32** (or 32E), input DC 5–60 V or 7–60 V, board no larger than about 74 × 48 mm, screw terminals NO/COM/NC | ESP8266/ESP-12F (looks almost the same), 5 V only, 230 V input, 4 or 8 relays, relay module without ESP32 |
| 2 | USB-to-serial adapter with jumper wires | 1 | [Search](https://www.amazon.de/s?k=USB+TTL+Adapter+CP2102+3.3V+Dupont+Kabel) | chip CP2102, CP2104, CH340 or FT232, **3.3 V** signals, also a 5 V pin, female-to-female wires | RS232 or RS485 adapter, 5 V signals only |
| 3 | Plug-in power supply 12 V, 2 A | 1 | [Search](https://www.amazon.de/s?k=Steckernetzteil+12V+2A+5%2C5+x+2%2C1+mm+Hohlstecker) | 12 V **DC**, at least 1.5 A, barrel plug **5.5 × 2.1 mm**, centre positive, EU plug | 5.5 × 2.5 mm plug, 24 V, LED transformer with AC output |
| 4 | DC socket with screw terminal | 1 | [Search](https://www.amazon.de/s?k=DC+Buchse+5%2C5+x+2%2C1+mm+Schraubklemme+weiblich) | **socket** (female), 5.5 × 2.1 mm, cross-section no larger than **13 × 11 mm** (only essential for GN 1/2) | plug (male), wide types such as Delock 65524 (18 × 15 mm) |
| 5 | LED strip, 1 m is enough | 1 | [Search](https://www.amazon.de/s?k=LED+Streifen+12V+2835+240+LEDs%2Fm+4000K+10mm+IP20) | **12 V**, single colour 4000 to 6500 K, 240 LEDs/m, at least **14 W/m**, **10 mm** wide, IP20 (no silicone), cuttable every 2.5 cm or finer | 24 V, 5 V/USB, RGB or WS2812, narrow COB strips (5 or 8 mm), silicone sleeve (connector cannot grip) |
| 6 | Connector for the strip | 3 | [Search](https://www.amazon.de/s?k=LED+Streifen+Verbinder+10mm+2+polig+l%C3%B6tfrei+Streifen+zu+Kabel) | **2-pin**, **10 mm**, takes your own wire, no more than about **15 mm wide, 7 mm high** and 20 mm long from the end of the sheet | 8 mm, 3, 4 or 5 pins, strip to strip, L and T pieces |
| 7 | 2-core wire 0.32 mm² (22 AWG) | 4 m | [Search](https://www.amazon.de/s?k=Silikonkabel+2-adrig+22AWG+0%2C32mm%C2%B2+rot+schwarz+5m) | tinned copper, red/black, thin and soft: three wires run through lamp arm and post | CCA (copper-clad aluminium), 0.5 mm² or thicker |
| 8 | Lever connectors WAGO 221-413 and 221-415 | 1 × 221-413, 2 × 221-415 | [Search](https://www.amazon.de/s?k=WAGO+221-413+221-415) | 221-413 with 3 ports for +12 V (EAN of the single connector 4050821808442), 221-415 with 5 ports for ground and for the switched plus of the three strips | series 2273 (solid wire only) |
| 9 | Aluminium flat bar **40 × 2 mm** | 1 | [Search](https://www.amazon.de/s?k=Aluminium+Flachstange+40x2+mm) or a DIY store | carries and cools the LED strips; saw to 150 mm | wider than 40 mm, thicker than 2 mm, angle or U profile |
| 10 | Water level indicator Leni 12 cm | 1 | [Search](https://www.amazon.de/s?k=Leni+Wasserstandsanzeiger+12+cm) | size **12 cm**, EAN 4004256260115, tube about 18 mm thick | other lengths (7, 9, 19 cm) |
| 11 | Container HENDI 806630 | 1 | [Search](https://www.amazon.de/s?k=HENDI+806630) | **GN 1/6, 100 mm deep**, 176 × 162 mm, 1.6 l. [Product page](https://www.amazon.de/dp/B06Y27SG7J) | 65 or 150 mm deep, GN 1/9 |
| 12 | M3 screw set | 1 | [Search](https://www.amazon.de/s?k=M3+Schrauben+Set+Edelstahl+Zylinderkopf+Senkkopf+Muttern+8mm+10mm) | contains **6 × M3 × 10 countersunk** and **9 × M3 × 8 countersunk**. No nuts needed | set without countersunk screws |
| 13 | Filament ABS, PETG or ASA | 1 kg | [Search](https://www.amazon.de/s?k=ABS+Filament+1%2C75+mm+1kg) | 1.75 mm; a dark, opaque colour for the lid | PLA |
| 14 | Coco pellets | 1 pack | [Search](https://www.amazon.de/s?k=Plantura+Kokos+Quellt%C3%B6pfe) | ⌀ about **3.4 cm** (e.g. Plantura) | larger pellets, rock wool |
| 15 | Liquid hydro fertiliser | 1 | [Search](https://www.amazon.de/s?k=Hydroponik+D%C3%BCnger+fl%C3%BCssig+Einkomponenten) | one-part, for herbs and lettuce, with trace elements | ordinary plant food, multi-part set |
| 16 | Seeds | as you like | [Search](https://www.amazon.de/s?k=Kr%C3%A4uter+Saatgut+Basilikum+Petersilie+Schnittlauch) | cress, basil, leaf lettuce, rocket, parsley, chives | – |

Also from around the house: 3 cable ties up to 3 mm wide, a saw for the aluminium, a 5 ml syringe for dosing.
Also 4 self-adhesive rubber feet, 12 mm in diameter and 4 mm high.

**DC socket:** on GN 1/6 it is strapped to `relay_tray` with a cable tie, so its exact size does not matter. Only on **GN 1/2**
measure it before printing: the sleeve in `module_cover_lite` is 13.8 × 11.8 mm inside. Some
sockets are listed at 14 × 13 mm and will not fit. In that case change `dcl_in` in `smart_garden.scad`.

**Light:** the lamp has three strips of 15 cm each. At 14.4 W/m that is about 6.5 W in total, at 19 W/m about 8.6 W. The standard
version has two bars with about 12 W in total. So set the lamp to the lowest position (`post_spacer_6`). It should be enough for
herbs and cress, but this has not been tried.
By calculation, three strips give about 6 to 10 mol/m² at 16 hours a day. Basil needs about 8 to 10, commercially grown lettuce 12 to 16.

**Connecting the strips:** each strip gets one connector and its own wire of about 80 cm into the electronics bay. There the three
plus wires and the lead from the relay go into one 221-415, the three minus wires into the other.

### Matching items

Picked on 22 December 2026 from the details given on Amazon. Nobody has built a garden with them yet.

| Part | Item | € |
|---|---|---|
| Relay board | Uleqqin "LC-Relay-ESP32-2R-D5" | 12.99 |
| USB adapter | AYWHP CP2102 HW-598, 2 pcs | 7.99 |
| Power supply | Newding 12 V 2 A 24 W | 10.99 |
| DC socket | ERBO DC adapters, 20 pcs (10 sockets, 10 plugs) | 7.99 |
| LED strip | Tyun 12 V, 1200 LEDs, 4000K, 5 m | 14.99 |
| Connectors | RUNCCI-YUN screw connectors 2-pin, 10 mm, 12 pcs | 8.99 |
| Wire | Haerkn silicone wire 22 AWG, 2-core, 5 m | 6.98 |
| Lever connectors | WAGO 221-413, 50 pcs (you need one; the two 221-415 are extra) | 15.49 |

Air sensor, DS18B20, Qwiic cable, float switch, control board and XIAO are not needed.

### Alternative: electronics from AliExpress

Prices from 5 December 2026, shipping is usually free only from €10.

| Part | € | Item |
|---|---|---|
| ESP32 relay board, 74 × 48 mm per dimension drawing | 5.39 | [EYEWINK](https://de.aliexpress.com/item/1005004191418371.html), same board: [LOTHYE, €8.39](https://de.aliexpress.com/item/1005004429619592.html) |
| USB-to-serial adapter CP2104 with wires | 1.59 | [AliExpress](https://de.aliexpress.com/item/1005009224913166.html) |
| Power supply 12 V, 2 A (choose the EU plug) | 2.89 | [AliExpress](https://de.aliexpress.com/item/1005007345020406.html) |
| DC socket, 5 pcs, variant "female", no dimensions given | 2.55 | [AliExpress](https://de.aliexpress.com/item/1005002945660878.html) |
| LED strip 12 V, 2835, 240 LEDs/m, neutral or cool white, no wattage given | 1.75 | [AliExpress](https://de.aliexpress.com/item/1005005975215427.html) |
| Connector 10 mm, 2-pin, with wire | 0.28 | [AliExpress](https://de.aliexpress.com/item/1005009641400926.html) |

## Printing

### GN 1/6

Housing, back panel, lamp arms, posts, plant baskets and plug are the same as on the normal version. These parts are swapped; they
are in every style folder:

![GN 1/6 Lite garden with water level indicator](../3d-druck/lite_gn1_6.jpg)

| Part | Qty | instead of | What is different |
|---|---|---|---|
| `lid_cover_lite` | 1 | `lid_cover` | cover with a 24 mm hole for the water level indicator |
| `relay_tray` | 1 | control board | carrier for the relay board, stands upright on the four standoffs in the electronics bay. Room for boards up to about 74 × 48 mm and **21 mm height** |
| `gauge_ring` | 1 | `float_stalk` | print collar down. Holds the water level indicator in the lid's 25 mm hole |
| `lamp_hood_lite` | 1 | `lamp_hood` | 203 mm wide hood for three LED strips on an aluminium flat bar, opening down |
| `led_tab_lite` | 3 | `led_clamp` | tabs that hold the flat bar, 100 % infill |

**Measure the LED connectors before printing the hood.** Each has room for 20 mm length from the end of the sheet, 15 mm width and
7 mm height (assumed). If yours are longer, change `clip_l` in `lampe_lite.part.txt`, see [source](../3d-druck/quelle_gn1_6/README.en.md).

The `relay_tray` of the old version and the one of GN 1/2 do not fit here.

### GN 1/2

The Lite versions of the parts end in `_lite` and are in every style folder. They replace the normal
parts. Everything else (frame, arch, plant baskets, plugs) stays the same. `float_stalk` is not needed.
The module with the relay board sits on the **right** as seen from the front. The table calls it the "electronics module" and the
other one the "empty module".

| Part | Qty | instead of | What is different |
|---|---|---|---|
| `lid_q1_lite` … `lid_q4_lite` | 1 each | `lid_q1` … `lid_q4` | no 7 mm hole for the temperature probe, no cable notch on the left, the right one stays for the pump |
| `side_module_lite` | 2 | `side_module` | no USB window, the hole grid runs through |
| `module_cover_lite` | 1 | `module_cover` | for the electronics module. A sleeve inside holds the DC socket with screw terminal, its hole sits centred above the relay board. Visible side on the bed, sleeve up |
| `module_cover_blind_lite` | 1 | `module_cover` | for the empty module, no hole |
| `relay_tray` | 1 | – | carrier plate, prints flat. Goes on the four standoffs in the electronics module instead of the control board |
| `gauge_ring` | 1 | `float_stalk` | print collar down. Holds the water level indicator in the lid's 25 mm hole |

The sleeve in `module_cover_lite` is 13.8 × 11.8 mm inside with a spring slot on top. Common sockets with screw terminals are
about 13 × 11 mm in cross-section (seller figures, not measured). Push the socket in from the inside until
it rests against the cover; the power plug goes in from outside through the 11 mm hole. If it does not
fit, change `dcl_in` in `smart_garden.scad` and re-export with `-D lite=true`.

### Both sizes

**Refilling:** through the fill port (about 25 mm, plug `plug_fill`) until the indicator shows "Max".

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

## Build the lamp (GN 1/6)

This replaces steps 1 to 5 in the [assembly guide](assembly-guide.md#5-build-the-lamp). Continue there from step 6, with three
cables instead of two.

![Lite lamp from below with three LED strips](../3d-druck/lampe_lite_gn1_6.jpg)

1. Saw the 40 × 2 mm aluminium flat bar to 150 mm, deburr it and wipe it free of grease.
2. Cut three LED strips to about 16 cm, only at the marked places. Cut three wires to about 80 cm each.
3. Stick the strips lengthwise onto the sheet, 12 mm from centre to centre, the middle one exactly in the middle. Each strip
   overhangs by about 8 mm at its connector end: on the right for the front and back strip, on the left for the middle one,
   because the connectors are wider than the strips. Do not fit the connectors yet.
4. Push the arms into the hood (`lamp_hood_lite`) and secure each from below with 1 × M3 × 8 countersunk.
5. **Pull in all three wires together**, from the hole on the right of the hood through the right arm. Tape the ends, slightly
   staggered, to a stiff wire and pull them through. Then wire the connectors and fit them onto the strips. The wire of the left
   connector runs over the top of the sheet.
6. Lift the sheet straight into the hood, light facing down, and push it 3 mm forward until it rests on the three wedges. At the
   back, screw on the three tabs (`led_tab_lite`) with 1 × M3 × 8 countersunk each. The small ridge points up and sits behind the
   sheet. Don't pinch any wire.

## Install and connect

1. **Fix the board:**
   - **GN 1/6:** first thread three cable ties loosely through the slots in `relay_tray`, two for the board and one at the
     tongue. Then screw the tray upright onto the four standoffs in the electronics bay with 4 × M3 × 8 countersunk, tongue pointing
     down. Put the board on last and strap it down, because it covers the screws.
   - **GN 1/2:** strap the board onto `relay_tray` with two cable ties, relay screw terminals towards the outer cover. The tray sits on the four pins in the electronics module, like the control board.
2. **DC socket:** on GN 1/6 strap it to the tray's tongue with the third cable tie; the power cable runs through the
   notch at the bottom of the back panel. On GN 1/2 push it into the sleeve on the electronics module's outer cover from inside.
3. **Power and light:** the power supply is not plugged in yet. From **+** of the socket to a lever connector,
   from there to the board's power input (+) and to **COM** of relay 1 (on GN 1/2 also COM of relay 2). From
   **−** via a 221-415 to the board (−) and to minus of the LED strips (and the pump).
   **NO** of relay 1 to plus of the LED strips, on GN 1/6 via the second 221-415.
4. **Pump (GN 1/2 only):** **NO** of relay 2 to plus of the pump.
5. **Water level:** put `gauge_ring` into the 25 mm hole in the lid; on GN 1/6 fit the cover `lid_cover_lite` over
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
- The AliExpress board from the shopping list is 74 × 48 mm per the seller's dimension drawing (not measured). Checked
  with OpenSCAD in installed position: it fits GN 1/2 Riffel. In
  GN 1/2 Apple and Braun, placed centred, it hits the reinforcement of the rail groove, because it is 3 mm
  wider than the 45 mm assumed so far. There it only fits if it overhangs the tray by 2 mm towards the outer
  cover and starts 10 to 11 mm from the front end of the tray; clearance to the wall is then only about
  0.6 mm. Measure the real board first. In general a board up to 45 × 90 × 24 mm fits every GN 1/2 module.
- GN 1/6: the tray has room for 74 × 50 mm, with no more than about 21 mm of height above the tray. The height of the board with its relays has
  not been measured; check the listing before you buy.
- Dimensions of the DC socket and the LED connectors you buy (assumed 20 × 15 × 7 mm).
- Whether three 0.32 mm² wires fit comfortably through the channel in the connector (5.2 × 6.7 mm) together, and how warm the hood gets.
- The Leni indicator's diameter (about 18 mm) and length, and the right size for GN 1/2.
- The firmware compiles for the board but has not been tested on real hardware.
