[Deutsch](grosse-version.md) · **English**

# Large version: GN 1/2 with pump

The large version has room for 8 plants instead of 2. During the day a small pump drips nutrient
solution onto every plant basket once an hour, so the water level may drop a long way before you have to
top up. Control board, sensors, firmware and app are the same as for the small version. The housing is a
push-fit system without screws or tools, and every part fits on a 220 × 220 mm print bed.

![Overall view GN 1/2](../3d-druck/ansicht_gn1_2.png)

> **Honest status (December 2026):** So far the large version only exists as a design. Nothing of it has
> been printed or tested on real hardware: not the push-fit system (clearance of the joints), not the pump,
> the drip distributor or the fill volumes. The firmware variant `gn12` has not been compiled for the ESP32
> yet. If you are the first to build it, print one pair of frame quarters as a test first.

For everything that is the same as for the small version (ordering the board, flashing the firmware, app,
first plant), follow the [assembly guide](assembly-guide.md). This page only covers what is different.

## Small and large compared

| | GN 1/6 (small) | GN 1/2 (large) |
|---|---|---|
| Container | HENDI 806630, 100 mm deep, 1.6 l | GN 1/2, 150 mm deep, approx. 9.5 l |
| Plants | 2 | 8 |
| Growing method | Kratky, no pump | drip irrigation with pump, Kratky as fallback |
| Light | 2 identical LED bars, approx. 12 W together | 2 identical LED bars, approx. 12 W together |
| Power supply | 12 V, 2 A (at least 1.5 A) | 12 V, 2 A |
| Topping up (rough estimate) | approx. 0.5 l every 1 to 2 weeks | approx. 4 to 5 l every 4 to 14 days, depending on plant size |
| Housing | housing and lid one part each, lamp screwed | frame and lid 4 quarters each, push-fit, no screws |
| Size with lamp | approx. 202 × 210 × 375 mm | approx. 456 × 286 × 470 mm |
| Firmware | `pio run -e gn16` | `pio run -e gn12` |
| Cost of electronics and container (estimate) | approx. €45 to €85 | approx. €70 to €115 |

## How the pump works

The pump sits on the bottom of the container. A hose runs through the middle of the lid into the printed
distributor (`pump_hub`). From there 8 thin hoses (4/6 mm) lead to the plant baskets, one per basket,
and the water drips onto the coir pellet. Whatever runs through falls back into the container.

- **Schedule:** every 60 minutes for 15 seconds, only between light on and light off. At night it is
  quiet, so nothing hums. If the clock is not set, it pumps anyway so nothing dries out.
- **Dry-run protection:** The float hangs on the `float_stalk` holder deep in the container and reports
  "empty" at about 3 cm of water left. The firmware then switches the pump off immediately, including a
  manual run.
- **Why it helps:** With Kratky the water level has to match the roots exactly. With the pump the pellet
  stays moist even when the level is far below the baskets. The app still gives the fill level for the
  phase; without the pump (for example if it fails) the garden keeps going like Kratky.
- **Settings:** via the app interface or Home Assistant, see
  [`firmware/docs/BLE.en.md`](../firmware/docs/BLE.en.md) (`pump.interval_min`, `pump.duration_s`, `pump.day_only`).

## Shopping list: what is different

Everything from the [shopping list of the small version](shopping-list.md) applies, with these changes.
Prices are estimates, links are search links (Amazon and AliExpress could not be opened directly).

| Part | Qty | approx. € | What to look for | Amazon | AliExpress |
|---|---|---|---|---|---|
| **Instead of** GN 1/6: stainless steel gastronorm container GN 1/2, 150 mm deep | 1 | 15–25 | outer size 325 × 265 mm, approx. 9.5 l | [Search](https://www.amazon.de/s?k=GN+1%2F2+150+mm+Edelstahl) | – |
| Plug-in power supply 12 V, **at least 2 A** (24 W), 1.5 A is not enough here | 1 | 7–10 | plug 5.5 × 2.1 mm, centre positive | [Search](https://www.amazon.de/s?k=Netzteil+12V+2A+5.5x2.1) | [Search](https://de.aliexpress.com/w/wholesale-12V-2A-power-adapter-5.5x2.1-EU.html) |
| LED bar 12 V, approx. 150 mm, approx. 6 W (the same as small) | 2 | 10–20 | cable at least 80 cm each, otherwise extend with WAGO | [Search](https://www.amazon.de/s?k=LED+Pflanzenlicht+Leiste+12V+Vollspektrum) | [Search](https://de.aliexpress.com/w/wholesale-LM301H-12V-led-bar.html) |
| Aluminium profile 17 × 8 mm with diffuser | 2 × 150 mm | 3–8 | one 0.5 m piece is enough for both | [Search](https://www.amazon.de/s?k=Aluprofil+LED+17x8+Diffusor) | [Search](https://de.aliexpress.com/w/wholesale-aluminum-led-profile-17x8.html) |
| **New:** mini submersible pump 12 V, brushless, approx. 3 to 5 W | 1 | 5–12 | at most 0.4 A, head at least 1 m, outlet approx. 8 mm, cable with bare ends and at least 1 m long, made for continuous use under water ("submersible"), e.g. type DC30A-1230 | [Search](https://www.amazon.de/s?k=12V+b%C3%BCrstenlose+Tauchpumpe+mini) | [Search](https://de.aliexpress.com/w/wholesale-DC30A-1230-12V-brushless-pump.html) |
| **New:** silicone hose 8 × 12 mm (inner × outer) | 0.5 m | 3–5 | fits the pump outlet and tightly into the distributor | [Search](https://www.amazon.de/s?k=Silikonschlauch+8x12) | [Search](https://de.aliexpress.com/w/wholesale-silicone-tube-8x12mm.html) |
| **New:** aquarium silicone hose 4 × 6 mm | 3 m | 3–5 | cut into 8 pieces with scissors | [Search](https://www.amazon.de/s?k=Aquarium+Silikonschlauch+4x6) | [Search](https://de.aliexpress.com/w/wholesale-silicone-tube-4x6mm-aquarium.html) |
| Qwiic cable | 1 | 1–3 | for the large version 200 to 300 mm is enough (sensor sits in the same module as the board) | [Search](https://www.amazon.de/s?k=Qwiic+Kabel+JST+SH+4+pin) | [Search](https://de.aliexpress.com/w/wholesale-qwiic-cable-jst-sh-4pin.html) |
| optional: WAGO 221-412 | 2 to 4 | 2–4 | to extend LED or float cables | [Search](https://www.amazon.de/s?k=WAGO+221-412) | – |
| Coir pellets ⌀ 3.4 cm | 1 pack | 5–8 | 8 per run | [Amazon](https://amzn.eu/d/09cLM0k4) | – |
| PETG filament | 2 spools (1 kg) | 30–40 | approx. 1.7 to 2.2 kg for all parts; one dark spool for the lid | [Search](https://www.amazon.de/s?k=PETG+Filament+1.75+1kg+schwarz) | [Search](https://de.aliexpress.com/w/wholesale-PETG-filament-1.75-1kg.html) |
| **Not needed:** M3 screw set | – | – | the large version does not need a single screw | – | – |

Control board, XIAO ESP32C3, SHT40 air sensor, DS18B20 and float switch (with its M10 nut) are the same as
for the small version.

**Rough total, everything bought new:** approx. €140 to €220. Of that, electronics, board and container are
approx. €70 to €115; the rest is filament, fertiliser and seeds that last for several runs.

**Power:** 2 LED bars approx. 1 A together, the pump approx. 0.3 A while running, the XIAO below 0.1 A.
At most approx. 1.4 A in total. Hence the 2 A power supply, and hence the board has a 2 A fuse since this
version (F1, see [`hardware/platine/README.en.md`](../hardware/platine/README.en.md)).

## Printing the parts

All files are in [`3d-druck/stl_gn1_2/`](../3d-druck/stl_gn1_2/) (Apple style); Braun is in `stl_gn1_2_braun/`, Riffel in `stl_gn1_2_riffel/`. Material PETG or ASA, not PLA.
Every part fits on a 220 × 220 mm print bed (Bambu Lab A1 and X1C, Prusa MK4, Ender 3 etc.).
The post is 260 mm long and lies diagonally.

| File | Qty | Note |
|---|---|---|
| `frame_q1` to `frame_q4` | 1 each | standing, no supports. With dovetail tongue and groove |
| `lid_q1` to `lid_q4` | 1 each | top face on the bed, dark filament. With puzzle tabs |
| `side_module` | 2 | lying on the inner face |
| `module_cover` | 2 | visible side on the bed, snap tabs up |
| `post` | 2 | lying, flat back on the bed, diagonal |
| `bend` | 2 | flat |
| `bar_l`, `bar_r` | 1 each | lying, flat back on the bed |
| `plug` | 5 | standing. With snap bumps, no screws |
| `led_carrier` | 1 | channels up |
| `led_clip` | 2 | flat |
| `post_spacer` | 0 to 4 | spacer rings for the height position |
| `pump_hub` | 1 | spigot down, no supports |
| `float_stalk` | 1 | standing, collar down |
| `net_pot` | up to 8 | bottom on the bed. With a notch for the drip hose |
| `plug_pot` | as needed | blanking plug for empty plant holes |
| `plug_fill` | 1 | plug for the refill port |
| optional `post_ext` | 2 | +100 mm for tall plants, plus 2 more `plug` |

**Test first:** print two neighbouring frame quarters (for example `frame_q1` and `frame_q2`) and push them
together. If it is too tight or too loose, change `fit` at the top of
[`3d-druck/smart_garden.scad`](../3d-druck/smart_garden.scad) (default 0.2 mm clearance per side) and export again.

## The push-fit system

![Push-fit system GN 1/2](../3d-druck/stecksystem_gn1_2.png)

Everything is pushed together vertically from above. Nothing is screwed.

![Frame: the last quarter (orange) slides in from above](../3d-druck/montage_gn1_2.png)

1. **Frame:** The joints have vertical dovetail tongues and grooves on the inside. The grooves are open
   at the bottom, so each new quarter slides down from above over the tongues of the parts already
   standing. The order is fixed: stand `frame_q1` (two tongues) on the table, slide `frame_q2` down next
   to it, then `frame_q3` next to q2, and finally `frame_q4` (two grooves) into the gap between q3 and q1.
   Slide each quarter down until it stands on the table. Afterwards, do not lift the frame by its top
   edge, lift it from below.
2. **Put the container in.** It hangs by its rim on the ledge all around and also holds the quarters
   together.
3. **Side modules:** On the outside of each short side of the frame there are two rails. Put the module
   onto the rails from above and slide it down until it stands on the table.
4. **Lid:** The four quarters are laid in from above like a puzzle. The round tabs are on top, underneath
   them a thin floor in the neighbouring part carries them. Order: `lid_q1` (floors only), then `lid_q2` and
   `lid_q4`, finally `lid_q3` (two tabs).
5. **Module covers:** press them in until the four snap tabs click. To open, pull at the finger recess at
   the bottom.
6. **Lamp arch:** The connectors (`plug`) have snap bumps that click into the holes on the flat back
   of the profiles. Push together until it clicks. To release, push the bump through the hole with a toothpick.
7. **Height:** without a ring the arch sits at the lowest position. For the next position, drop one spacer
   ring (`post_spacer`) into each socket before mounting the arch, for the highest two.
8. **LED carrier:** press both aluminium profiles into the channels, hold the carrier against the bottom of
   the cross bar and press the two clips (`led_clip`) down over the cross bar until the hooks snap in under
   the carrier plate.
9. **Control board:** is laid onto the four pins in the right module; the cables in the terminals hold it.

## Pump, hoses and float

1. **Float:** Press the M10 nut of the float switch into the hexagon at the bottom of the `float_stalk`
   holder. Thread the float cable through the holder from below and screw the float into the nut (turn the
   whole float, a few turns are enough). Push the holder from above into the large hole in the lid; the
   collar rests on top. If the cable does not reach the right module, extend it with a WAGO 221-412.
2. **Pump:** place it with its suction cups in the middle of the container bottom. Push the 8/12 hose onto
   the outlet and shorten it so that it just reaches above the lid.
3. **Distributor:** push the hose from below into the spigot of the distributor (`pump_hub`) and put the
   distributor into the hole in the middle of the lid.
4. **Drip hoses:** cut the 4/6 hose into 8 pieces with scissors, long enough from the distributor into each
   plant basket. Push one end tightly into an opening on top of the distributor and clip the other into the
   notch on the rim of the plant basket so it points at the pellet. If a place stays empty, hang its hose
   into the refill port.
5. **Cables:** pump, float and temperature cables run under the lid to the right cable notch and into the
   right module.

## Wiring: what is different

| What | Terminal | How |
|---|---|---|
| both LED bars | **J3** | both red wires left (+12 V), both black wires right (−), two wires per terminal. If they do not fit together: join them with two WAGO 221-413 and run one short piece of cable each to the terminal |
| Pump | **J4** | left red (+12 V), right black (−). Watch the colours here: brushless pumps have built-in electronics and can be damaged if connected the wrong way round |
| SHT40 air sensor | J7 | The sensor goes at the top of the right module behind the vents, far away from the board. The left module stays empty and can take up cables that are too long |

Float (J6) and DS18B20 (J5) as for the small version.

## Firmware and app

- **Firmware:** as in the [assembly guide](assembly-guide.md#7-flash-the-firmware), but with
  `pio run -e gn12 -t upload`. The `gn12` variant switches the pump on J4 and reports itself as `gn12-c3`.
- **Testing the pump:** Home Assistant has a "Pump" switch. Without Home Assistant it runs once for
  15 seconds right after power-on during the day.
- **App:** When connecting it recognises the large version because the garden reports a pump. It then uses
  the fill volumes of the large container, lists 8 plant baskets in the shopping list and shows a "Pump"
  tile (running, in X min, quiet at night, or off because the water is empty).

## Fill volumes (estimated, please measure)

The plant basket ends approx. 105 mm above the container bottom; 1 cm of water level is about 0.65 l.

| Phase | Fill level | Volume |
|---|---|---|
| Germination | pellet sits about 1 cm in the water | approx. 7 l |
| Growth | about 1 cm below the basket bottom | approx. 6 l |
| Harvest | about 2 cm below the basket bottom | approx. 5.5 l |
| Float reports "empty" | approx. 3 cm of water left | approx. 2 l |

If you measure, enter the values in [`app/assets/plans.json`](../app/assets/plans.json) under `tanks.gn12`.

## Open points

- Print the push-fit system and adjust the clearance (`fit`).
- Measure the GN 1/2 container below the rim (as for the small version).
- Choose a pump and check whether 15 seconds are enough for 8 baskets and whether the distributor shares
  the water evenly. If too much goes to the first baskets, shorten the duration or cut the hoses to equal
  length.
- Determine fill volumes and the float's switching point with a measuring jug.
- Compile firmware `gn12` for the ESP32 and test it on real hardware.
