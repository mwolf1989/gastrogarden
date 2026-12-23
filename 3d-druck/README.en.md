[Deutsch](README.md) · **English**

# 3D printing: housing and lamp

A housing for a stainless steel GN food pan, with a planting lid, room for the electronics and a grow lamp. There are two sizes:

- **GN 1/6, 100 mm** (default, matching the HENDI container): one narrow housing, the electronics sit in a bay at the back.
- **GN 1/2, 150 mm**: push-fit system with two side modules and a lamp arch.

Step-by-step assembly: [`docs/assembly-guide.md`](../docs/assembly-guide.md).

![GN 1/6 view](ansicht_gn1_6.jpg)

> **Status (23 December 2026):** The small garden has been redesigned. The new housing has **not been printed yet**; everything here has only been checked on the computer. Parts of the old version with two side modules do not fit it, except `net_pot`, `plug_pot`, `float_stalk` and `gauge_ring`. If you are still building the old version, its files are in the [state of 22 December](https://github.com/mwolf1989/gastrogarden/tree/2cdf4268fe8211e7be5d1d4d6b0c8645c4c83901/3d-druck).

## Three styles to choose from

![Apple, Braun and Riffel, GN 1/6 at the top, GN 1/2 at the bottom](stile.jpg)

| Style | Folder GN 1/6 | Folder GN 1/2 | In short |
|---|---|---|---|
| **Apple** (default) | `stl_gn1_6/` | `stl_gn1_2/` | light, soft roundings, round arch |
| **Braun** | `stl_gn1_6_braun/` | `stl_gn1_2_braun/` | light grey boxes with small edges, slim rectangular arch, hole grid, orange colour dot `dot` |
| **Riffel** (fluted) | `stl_gn1_6_riffel/` | `stl_gn1_2_riffel/` | vertical flutes |

Each folder holds a complete set. Do not mix styles: posts, arms and hoods have different corner radii in each style.

**GN 1/6:** all three styles share the same mechanics inside and the same outer dimensions. `connector`, `relay_tray` and `gauge_ring` are identical; plant baskets, blanking plugs and float holders are interchangeable too. Colour suggestion from the pictures: Apple white with a silver grey lamp, Braun light grey with anthracite, Riffel cream with sage green and an orange plug.

**GN 1/2:** Apple and Braun use the same mechanics (snap covers, spacer rings, snap bumps on the arch). Riffel is the older system with sleeves and `lock_pin`. You can tell the frames apart on the side where the modules sit: Apple has round ridges there that stick out 5 mm, Braun is completely flat, Riffel has flutes on the outside. The Braun arch profile is 20 × 32 mm with tight corners. Colour suggestion for Braun: light grey for the housing, anthracite for lid and arch, `dot` in orange. In the OpenSCAD model, choose the style with `look = "apple"`, `"braun"` or `"riffel"`.

## Design GN 1/6

Left and right are always as seen from the front. **The front is the side with the plants.**

![Back of GN 1/6](rueck_gn1_6.jpg)

- **Housing (`housing`)**: one part instead of a frame plus two modules. The container hangs by its rolled rim on a ledge running all around, 10 mm above the table. The recesses at the top on both sides are for lifting the container out. They are also the overflow: excess water is meant to run out there instead of into the electronics bay. At the bottom on both sides there are grip recesses for carrying.
- **Electronics bay**: at the back of the housing, 31 mm deep. The control board (66 × 40 mm, 4 × M3 spaced 59 × 33 mm) stands upright on the left on 5 mm standoffs, about 23 mm above the bay floor. The XIAO's USB-C socket faces up and can be reached once the cover is off; the DC socket faces the middle. The floor has three drains.
- **Back panel (`back_panel`)**: slides into two grooves from above, no screws. It has ventilation holes at the top and bottom and an open notch for the power cable at the bottom in the middle. The power plug can stay in when you open the bay.
- **Planting lid (`lid`)**: rests on the rolled rim and keeps the water dark. It has two 47 mm holes for the plant baskets, a 30 mm hole for the filler tube, a 25 mm hole for `float_stalk` and a 7 mm hole for the DS18B20. 4.5 mm of steel rim stay visible all around.
- **Cover (`lid_cover`)**: a 13 mm high cover from the lid to the end of the electronics bay. It hides the float holder, probe and cables, guides the water past the cables through a tube and keeps the back panel in its grooves. Simply lift it off for maintenance.
- **Lamp**: two posts (`post`) sit 76 mm deep in the housing and carry two arms (`arm`), each joined with a `connector`. They hold the hood (`lamp_hood`) directly above the plants. Everything is secured from the back with countersunk screws. The hood takes **two** aluminium profiles 17 × 8 × 150 mm with an LED bar each, held by three screwed clamp plates (`led_clamp`), and has ventilation holes. Lite has its own hood with three LED strips. Keyed: a rib in post, arm and spacer only fits the groove in the connector, and short grooves at the back show the right side. The LED cables run down through the right arm and post into the electronics bay.
- **Lamp height**: exactly one spacer goes under each post: `post_spacer_6` (lowest position), `post_spacer_26` or `post_spacer_46`. Without a spacer the screws miss their holes.

![GN 1/6 electronics bay without back panel and cover](technikfach_gn1_6.jpg)

![GN 1/6 lamp from below with two LED bars](lampe_gn1_6.jpg)

## Design GN 1/2

Seen from the front, the control board is in the **right** module and the USB-C window faces the front.

- **Look (`look = "apple"`, default)**: a light-coloured block with soft edges, a 6 mm rounding at the top and a 2 mm chamfer at the bottom as a shadow gap. The side modules (140 mm wide) are narrower than the frame and sit set back on the ends. Frame and modules have a 5 mm outer skin. The lamp arch has a D profile (round at the front, flat at the back) and a 65 mm bend radius; all snap and plug joints are on the back. Everything prints without supports. `look = "riffel"` gives the fluted version, any other value the old smooth one.
- **Frame**: the GN container hangs by its rolled rim on a ledge running all around. 10 mm of air below the container bottom. Finger recesses on the long sides for lifting it out.
- **Lid**: rests on the rolled rim, flush with the top of the frame. It has holes for the plant baskets, a refill port with plug, a 25 mm hole for the float holder `float_stalk` and a 7 mm hole for the DS18B20.
- **Side modules**: two identical parts, slid on left and right. An 80 mm deep socket for the lamp arch sits on top. Inside, the control board with a plugged-in Seeed XIAO ESP32C3 (66 × 40 mm, about 16 mm tall) sits on 5 mm standoffs on the bottom. The bottom edge with DC socket and terminals faces the outer cover: the DC socket sits behind an 11 mm hole in the cover. The XIAO's USB-C socket lines up with a window (16 × 12 mm) in the module wall. The XIAO's adhesive antenna goes on the inside of the plastic cover. The outer cover snaps in with four tabs; to remove it, pull at the finger recess at the bottom. The hole grid at its top is the ventilation, with the AHT20/SHT40 behind it. The window in the other module can be closed with tape or a plug.
- **Cable route**: notches in frame, module and lid line up. The sensor cables run from the lid directly into the module with the board. The LED cable runs inside the hollow arch down into the module.
- **Lamp arch**: hollow profile, plugged together from posts, corner bends and cross bar. The `plug` connectors snap with wedge catches into the holes on the back of the profiles, no screws. Crush ribs on their sides even out print tolerances (0.3 mm base clearance). Keyed: a V-rib inside the profile (on the side facing the middle of the arch) only fits the connector's groove, and short grooves on the back of each end show that side. The posts have a snap hole at both ends; the left one goes in upside down. Check: [`pruefung/bogen.sh`](pruefung/README.en.md). The height is set with 0, 1 or 2 printed spacer rings (`post_spacer`, 25 mm) dropped into the socket before the post. A 100 mm extension is optional.

![Push-fit system GN 1/2](stecksystem_gn1_2.png)

With the large preset (`gn = "1/2"`, sets `tl = true`) nothing is screwed:

- **Frame quarters**: At each joint a block on the inside of the wall carries a vertical dovetail.
  The grooves are open at the bottom; each quarter slides down from above. Order q1 (two tongues), q2,
  q3, q4 (two grooves); the container rim also rests on all four quarters.
- **Lid quarters**: round puzzle tabs in the plate, with a 1.5 mm floor in the neighbouring part that
  carries the tab. Lay them in the order q1 (floors only), q2, q4, q3 (two tabs). The ribs under the joints stay for stiffness.
- **Side modules**: two dovetail rails on the outside of the frame, matching grooves inside the module
  (open at the bottom). The module slides on from above.
- **Outer covers**: four snap tabs with a small bump, recesses in the module walls.
- **Control board**: sits on four 3 mm pins instead of screws.
- **LED carrier**: two channels for two aluminium profiles, held by two clips (`led_clip`) that are
  pressed over the cross bar and snap in under the carrier plate.
- **Pump**: distributor `pump_hub` (spigot for 8/12 mm hose, 8 outlets for 4/6 mm) and float holder
  `float_stalk` (holds the float so low that "empty" only comes at about 3 cm of water left). For GN 1/2 the
  plant basket has a notch in its rim for the drip hose.

The clearance of all push-fit joints is set at the top in `fit` (0.2 mm per side). It has only been checked
on the computer that no parts overlap; nothing has been printed yet. Print one pair of quarters as a test first.

## Dimensions

| | GN 1/6 (default) | GN 1/2 |
|---|---|---|
| Container (rim) | 176 × 162 × 100 mm | 325 × 265 × 150 mm |
| Housing or frame outside | 202 × 210 × 116 mm | 336 × 286 × 166 mm |
| Total width | 202 mm | about 456 mm with modules and outer covers |
| Total height with rubber feet | about 355 / 375 / 395 mm depending on position | about 470 mm |
| LED underside above lid | 218 / 238 / 258 mm | 242 / 267 / 292 mm |
| with extension | – | +100 mm |
| Plant spots | 2 | 8 |
| Housing and lid split? | no, 1 part each | yes, 4 quarters each, push-fit without tools |
| Pump | no (Kratky) | yes, distributor `pump_hub` in the middle of the lid |

## Parts list GN 1/6

Applies to all three styles. The files are already oriented for the bed and print without supports.

| File | Qty | Note |
|---|---|---|
| `housing` | 1 | standing. 202 × 210 mm: a 220 mm bed leaves 5 mm for a brim |
| `lid` | 1 | top side on the bed, 100 % infill, opaque |
| `lid_cover` | 1 | cover, top side on the bed |
| `back_panel` | 1 | flat |
| `post` | 2 | lying |
| `arm` | 2 | lying |
| `connector` | 2 | lying, 100 % infill. Do the fit test first |
| `passtest/` | first | `connector_play_01` and `connector_play_03`: the same connector with 0.1 or 0.3 mm clearance per side. `connector` has 0.2 mm |
| `lamp_hood` | 1 | opening down |
| `led_clamp` | 3 | clamp plates for the aluminium profiles, flat, 100 % infill |
| `post_spacer_6`, `_26`, `_46` | 2 of the chosen position | lamp low, middle or high |
| `plug_fill` | 1 | plug for the filler tube |
| `float_stalk` | 1 | standing, collar down. Holds the float deep in the container |
| `net_pot` | 2 | plant basket for coco plugs (Ø 34 mm dry), bottom on the bed |
| `plug_pot` | as needed | blanking plug for an empty plant hole |
| `dot` | Braun only: 1 | orange colour dot, flat |
| `lid_cover_lite` | (1) | [Lite](../docs/lite.en.md) only, instead of `lid_cover`: with a 24 mm hole for the water level indicator |
| `relay_tray` | (1) | Lite only: carrier for the relay board instead of the control board |
| `lamp_hood_lite` | (1) | Lite only, instead of `lamp_hood`: 203 mm wide, for three LED strips on a 40 × 2 × 150 mm aluminium flat bar |
| `led_tab_lite` | (3) | Lite only, instead of `led_clamp`: holding tabs, 100 % infill |
| `gauge_ring` | (1) | Lite only, instead of `float_stalk`: holds the water level indicator in the 25 mm hole, collar down |

**Screws (GN 1/6), all without nuts, they cut into the plastic:**

| What for | Screw | Qty |
|---|---|---|
| Housing to posts, posts and arms to connectors | M3 × 10 countersunk, better 3 × 10 countersunk screws for plastic | 6 |
| Lamp hood to arms | M3 × 8 countersunk (no longer, otherwise it sticks into the cable channel) | 2 |
| LED profiles: clamp plates to the hood (Lite: holding tabs) | M3 × 8 countersunk | 3 |
| Control board | M3 × 8 (Lite: relay tray with 4 × M3 × 8 countersunk) | 4 |

Plus the M10 nut from the float switch.

**Filament GN 1/6:** calculated at about 770 g (Riffel), 790 g (Apple) or 835 g (Braun) in ABS with the settings below. PETG is heavier, about 940 to 1020 g. So a 1 kg spool of PETG may just fall short.

## Parts list GN 1/2 (Apple; for Braun and Riffel see "Three styles")

| File | Qty | Note |
|---|---|---|
| `frame_q1..q4` | 1 each | standing, no supports. Quarters push together |
| `lid_q1..q4` | 1 each | top side on the bed. Quarters fit together like a puzzle |
| `side_module` | 2 | lying on its inner side |
| `module_cover` | 2 | outer cover. Visible side on the bed, snap tabs up |
| `post` | 2 | lying, flat back on the bed. 260 mm, diagonally on the bed |
| `dot` | Braun only: 1 | orange colour dot, flat |
| `post_spacer` | 0 to 4 | spacer ring for the height position, 0, 1 or 2 per post |
| `post_ext` | 0 or 2 | lying, optional, for tall plants (+2 `plug`) |
| `bend` | 2 | flat |
| `bar_l` + `bar_r` | 1 each | lying, flat back on the bed |
| `plug` | 5 | connector, hollow for cables (0.3 mm clearance, Riffel 0.2 mm) |
| `passtest/` | first | `fit_test` + `plug_spiel_02/03/04` (2/3/4 notches = 0.2/0.3/0.4 mm clearance): test first, then print the level that fits instead of `plug` |
| `led_carrier` | 1 | as in the file: channel up |
| `led_clip` | 2 | flat, clips for the LED carrier |
| `plug_fill` | 1 | plug for the refill port, underside on the bed |
| `pump_hub` | 1 | spigot down, no supports |
| `float_stalk` | 1 | standing, collar down. Holds the float deep in the container |
| `relay_tray` | (1) | [Lite version](../docs/lite.en.md) only: carrier plate for the relay board instead of the control board, flat |
| `gauge_ring` | (1) | Lite only: holds a hydroponics water level indicator in the 25 mm hole instead of `float_stalk`, collar down |
| `…_lite` | – | on Lite, replace the parts of the same name: `lid_q1_lite` … `lid_q4_lite` (no probe hole), `side_module_lite` (no USB window), `module_cover_lite` (right, sleeve for the DC socket), `module_cover_blind_lite` (left). Export with `-D lite=true`, details in [lite.en.md](../docs/lite.en.md) |
| `net_pot` | one per plant spot | plant basket for coco plugs (Ø 34 mm dry), bottom on the bed |
| `plug_pot` | as needed | blanking plug for empty plant holes |

**Material (both sizes):** PETG, ASA or ABS, not PLA (moisture, LED heat, UV). Housing, frame and modules 3 walls, 15 to 20 % gyroid. On GN 1/6, posts, arms and connectors with 4 walls, the connectors with 100 % infill. Print the lid opaque: a light lid as in the pictures only works if a torch does not shine through (e.g. 100 % infill); otherwise use a dark colour. For the Apple look, matte light filaments look best; a fine layer height (0.15 mm) makes the roundings smoother.

## Assumptions, please check

0. **Control board**: dimensions from the board design with XIAO ESP32C3 (`hardware/`, PR #11). Position and height of the USB-C socket come from Seeed information, not measured.
1. **Container dimensions**: the rim dimensions follow the GN standard. Body dimensions, corner radii, taper and the height of the rolled rim (6 mm) are estimated. Please measure the real container before printing, especially the outer rim dimensions and the body width right below the rim.
2. **Print bed**: everything fits on 220 × 220 mm. The GN 1/6 housing is the largest single part at 210 mm.
3. **Growing medium**: coco plugs (e.g. Plantura, Ø 34 mm dry, about 36 to 40 mm when soaked) in the printed plant basket `net_pot` (inside 39.8 mm at the bottom, 42.8 mm at the top, 50 mm deep). Bought 2" net pots (Ø 50 mm) still fit the 47 mm hole. With GN 1/6 the basket bottom hangs about 56 mm above the container bottom: at the start, fill until the coco plug stands in the water at the bottom (about 1.1 l); after that the level drops, as intended with Kratky.
4. **Tipping GN 1/6**: simulated only. With 600 ml of water all three styles stayed upright under a steady horizontal push of 4.5 N at the top of the lamp (about 450 g); from about 5 N they tipped over. Empty, they withstood 3 N. The wider Lite hood gives practically the same figures. Four rubber feet (about Ø 12 × 4 mm) in the recesses under the housing are part of the design. A jumping cat or a child pulling at it can knock it over; in such homes put it against a wall or on a base plate.
5. **Lamp GN 1/6**: calculated with a load of 50 N per arm and a target safety factor of 2. Estimated result: arms 2.0 (Apple), 2.3 (Braun) and 2.3 (Riffel), connector 2.0, so the Apple arm and the connector have no reserve above the target. The hold of the screws in the plastic has not been checked. So carry the garden by the grip recesses, not by the lamp.
6. **Heat GN 1/6**: two bars give off about 12 W together. How warm the hood gets has been neither calculated nor measured. Keep an eye on it during the first hours at full light.
7. **Cables GN 1/6**: the cables of both bars must pass through the channel in the connector (5.2 × 6.7 mm). Whether that works with the cables you buy has not been tried. The M3 × 10 from the housing into the post sticks out about 1 mm inside: do not pinch a cable when driving it in.
8. **LED profile**: designed for 17 × 8 mm aluminium profiles, no more than 17.4 mm wide.
9. **Lite LED connectors**: assumed to be 20 × 15 × 7 mm. Measure them before printing `lamp_hood_lite`.

## Customise and re-export

**GN 1/6:** the editable files are in [`quelle_gn1_6/`](quelle_gn1_6/README.en.md), as STEP for any CAD program and as parametric Partdown source.

**GN 1/2 as well as `net_pot`, `plug_pot`, `float_stalk` and `gauge_ring`:** [`smart_garden.scad`](smart_garden.scad) (OpenSCAD):

```bash
openscad -D 'gn="1/2"' -D 'part="frame_q1"' -o frame_q1.stl smart_garden.scad
openscad -D 'gn="1/2"' -o ansicht.png smart_garden.scad       # overall view
openscad -D 'gn="1/6"' -D 'part="gauge_ring"' -o gauge_ring.stl smart_garden.scad
```

All part names are listed at the end of the `.scad` file. `post_pos` (0 to 2) selects the height position for the preview. With `gn="1/6"` and other parts the model still produces the **old** small housing with two side modules, which does not match the STL files in `stl_gn1_6*`.
