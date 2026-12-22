[Deutsch](README.md) · **English**

# 3D printing: housing and lamp arch

Parametric OpenSCAD model for a frame around a stainless steel GN food pan, with a planting lid, two side
modules for the electronics and a plug-together lamp arch. There are two presets: **GN 1/6, 100 mm**
(default, matching the HENDI container) and **GN 1/2, 150 mm**.

Step-by-step assembly: [`docs/assembly-guide.md`](../docs/assembly-guide.md).

![GN 1/6 view](ansicht_gn1_6.jpg)

## Three styles to choose from

![Apple, Braun and Riffel](stile.jpg)

| Style | Folder GN 1/6 | Folder GN 1/2 | In short |
|---|---|---|---|
| **Apple** (default) | `stl_gn1_6/` | `stl_gn1_2/` | light, soft roundings, round arch, set-back modules |
| **Braun** | `stl_gn1_6_braun/` | `stl_gn1_2_braun/` | light grey boxes with small edges, slim rectangular arch, hole grid, orange colour dot `dot` |
| **Riffel** (fluted) | `stl_gn1_6_riffel/` | `stl_gn1_2_riffel/` | vertical flutes, older system with screws, sleeves and cross screw or `lock_pin` |

Each folder holds a complete set. Do not mix styles: frame, modules, outer covers and arch parts only fit within the same style. On GN 1/6 the lid, lid cover and lamp hood also differ slightly. Plant baskets, blanking plugs, float holder, `relay_tray` and `gauge_ring` are the same for all. You can tell the frames apart on the side where the modules sit: Apple has round ridges there on the left and right that stick out 5 mm (GN 1/6: 195 mm long), Braun is completely flat there (GN 1/6: 185 mm), Riffel has flutes on the outside. A Braun module on the Apple frame rests on the ridges and stands off. All variants can be fit-checked with [`pruefung/pruefen.sh`](pruefung/README.en.md). Apple and Braun use the same mechanics (snap covers, spacer rings, snap bumps on the arch). Riffel with GN 1/6 also needs screws: outer covers 8 × M3 × 8, height lock 2 × M3 × 35 with nut, arch connectors 8 × M3 × 6. In the model, choose the style with `look = "apple"`, `"braun"` or `"riffel"`.

**Braun in detail:** only a 1.5 mm rounding at the top, a 3 mm chamfer at the bottom as a shadow line. With GN 1/6 the modules are as wide as the frame; a fine V-groove separates the three blocks. Arch profile 13 × 22 mm (GN 1/2: 20 × 32 mm), tight corners. Hole grid on the front of the modules and at the top of the outer cover. The colour dot `dot` (Ø 6 mm) is printed in orange and pressed into the front of the right module (GN 1/6: the module without a window). Colour suggestion: light grey for the housing, anthracite for lid and arch.

## Design

**Front and back:** On GN 1/6 the plants are at the front and the electronics sit at the back under a lid cover. Seen from the front, the control board is in the **left** module (USB-C window at the back) and the air sensor in the right one. On GN 1/2 it is the other way round: board on the **right**, USB-C window at the front.

![Back of GN 1/6](rueck_gn1_6.jpg)

- **Look (`look = "apple"`, default)**: a light-coloured block with soft edges. A 6 mm rounding at the top, a
  2 mm chamfer at the bottom as a shadow gap, and side modules with a 12 mm corner radius. The frame has round corners; the modules (140 mm wide) are narrower and sit set back on the ends, the same for both sizes. Frame and modules
  have a 5 mm outer skin, so the GN 1/6 garden is 181 mm deep. The outer covers sit flush in a shallow recess
  and snap in without screws. The lamp arch has a D profile (round at the front, flat at the back) and large
  bend radii (GN 1/6: 55 mm, GN 1/2: 65 mm); all snap and plug joints are on the back. Everything prints
  without supports: roundings face up, there are 45° chamfers at the bottom and cavities have a 45° roof.
  Inner dimensions, board, container ledge, float holder and plant baskets are unchanged.
  `look = "riffel"` gives the fluted version, any other value the old smooth one. Colour suggestion from the
  pictures: white or light grey for the housing, silver grey for the arch; matte filaments look best.
- **Frame**: The GN container hangs by its rolled rim on a ledge running around the inside of the frame, as
  in a bain-marie. The ledge has a 45° chamfer underneath and prints without supports. 10 mm of air below the
  container bottom. Finger recesses on the long sides for lifting it out.
- **Lid**: Rests on the rolled rim, flush with the top of the frame, and keeps the water dark against algae.
  It has holes for the plant baskets (with a 45° countersink for the chamfer under the basket rim), a refill
  port with plug, a 25 mm hole for the float holder `float_stalk` and a 7 mm hole for the DS18B20.
  On GN 1/6 it is 4.5 mm smaller than the frame opening all around, so the steel rim stays visible. Four ribs
  keep it centred, and shallow pockets at the corners underneath leave room for the embossings in the container rim.
- **Lid cover (`lid_cover`, GN 1/6 only)**: A 13 mm high cover on the back of the lid. It hides the float holder,
  probe and cables; its sloped ends cover the cable notches. The filler tube passes through the lid, and the plug
  `plug_fill` sits flush at the top. Simply lift it off for maintenance.
- **Side modules**: Two identical parts on GN 1/2; on GN 1/6 `side_module` on the left and `side_module_lite`
  (no USB window) on the right. Screwed on left and right (GN 1/2: slid on). A 70 mm deep socket for the lamp arch sits on top (GN 1/2: 80 mm).
  Inside, the control board with a plugged-in Seeed XIAO ESP32C3 (66 × 40 mm, 4 × M3 spaced 59 × 33 mm,
  about 16 mm tall) sits on 5 mm standoffs on the bottom. The bottom edge with DC socket and terminals faces
  the outer cover: the DC socket sits behind an 11 mm hole in the cover, and the terminals are easy to reach
  once the cover is removed. The XIAO's USB-C socket lines up with a window (16 × 12 mm) in the module wall, at the back on GN 1/6 and at the front on GN 1/2. The XIAO's adhesive antenna goes on the inside of the plastic cover. About 15 mm remain towards
  the frame for the cables from the lid. The outer cover snaps in with four tabs; to remove it, pull at the finger recess at the bottom. The hole grid at its top is the ventilation. The AHT20/SHT40 sits
  in the other module behind the hole grid, far from the LED heat. On GN 1/2 that module has the same window,
  which can be closed with tape or a plug.
- **Cable route**: Notches in frame and module (GN 1/2: also in the lid) line up. The sensor cables run from the lid
  directly into the module with the board, on GN 1/6 hidden under the lid cover. The LED cable runs inside the hollow arch down into the module.
- **Lamp arch**: Hollow profile, plugged together from posts, corner bends and cross bar. The `plug`
  connectors snap with wedge catches into the holes on the back of the profiles, no screws. Crush ribs on
  their sides even out print tolerances (0.3 mm base clearance). Keyed: a V-rib inside the profile (on the
  side facing the middle of the arch) only fits the connector's groove, and short grooves on the back of
  each end show that side. The posts have a snap hole at both ends; the left one goes in upside down.
  Check: [`pruefung/bogen.sh`](pruefung/README.en.md). The height is set
  with 0, 1 or 2 printed spacer rings (`post_spacer`, 20 mm, GN 1/2: 25 mm) dropped into the socket before
  the post. A 100 mm extension is optional. The LED carrier (on GN 1/6 a closed hood as wide as the arch) takes a 17 × 8 mm aluminium profile with a
  150 mm LED bar and is screwed under the cross bar with two countersunk screws (60 mm apart) before the profile goes in (GN 1/2: two clips). With
  GN 1/6 the cross bar is shorter than the LED bar, so the cable hole sits at the bottom of the left corner
  bend.

## Dimensions

| | GN 1/6 (default) | GN 1/2 |
|---|---|---|
| Container (rim) | 176 × 162 × 100 mm | 325 × 265 × 150 mm |
| Frame outside | 195 × 181 × 116 mm (corners wrap around the modules) | 336 × 286 × 166 mm |
| Total width with modules and outer covers | about 305 mm | about 456 mm |
| Total height | about 380 mm | about 470 mm |
| LED underside above lid | 216 / 236 / 256 mm | 242 / 267 / 292 mm |
| with extension | +100 mm | +100 mm |
| Plant spots | 2 | 8 |
| Frame and lid split? | no, 1 part each | yes, 4 quarters each, push-fit without tools |
| Pump | no (Kratky) | yes, distributor `pump_hub` in the middle of the lid |

## GN 1/2: push-fit system without screws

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
- **Lamp arch**: The `plug` connectors have springy tongues with wedge catches that click into the existing
  3.3 mm holes of the profiles. The height is set with printed spacer rings (`post_spacer`) in the socket.
- **LED carrier**: two channels for two aluminium profiles, held by two clips (`led_clip`) that are
  pressed over the cross bar and snap in under the carrier plate.
- **Pump**: distributor `pump_hub` (spigot for 8/12 mm hose, 8 outlets for 4/6 mm) and float holder
  `float_stalk` (holds the float so low that "empty" only comes at about 3 cm of water left). For GN 1/2 the
  plant basket has a notch in its rim for the drip hose.

The clearance of all push-fit joints is set at the top in `fit` (0.2 mm per side). It has only been checked
on the computer that no parts overlap; nothing has been printed yet. Print one pair of quarters as a test first.

## Parts list (Apple; for Braun and Riffel see "Three styles")

| File | Qty | Note |
|---|---|---|
| `frame` or `frame_q1..q4` | 1 or 4 | standing, no supports. Quarters push together |
| `lid` or `lid_q1..q4` | 1 or 4 | top side on the bed. Quarters fit together like a puzzle |
| `lid_cover` | GN 1/6 only: 1 | cover over the electronics side, top side on the bed |
| `side_module` | 1 (GN 1/2: 2) | lying on its inner side. GN 1/6: left, plus 1 × `side_module_lite` on the right |
| `module_cover` | 1 (GN 1/2: 2) | outer cover. GN 1/6: left, plus 1 × `module_cover_blind_lite` on the right. Visible side on the bed, snap tabs up |
| `post` | 2 | lying, flat back on the bed. 235 mm (GN 1/2: 260 mm), diagonally on the bed |
| `dot` | Braun only: 1 | orange colour dot, flat |
| `post_spacer` | 0 to 4 | spacer ring for the height position, 0, 1 or 2 per post |
| `post_ext` | 0 or 2 | lying, optional, for tall plants (+2 `plug`) |
| `bend` | 2 | flat |
| `bar` or `bar_l` + `bar_r` | 1 or 2 | lying, flat back on the bed |
| `plug` | 4 (GN 1/2: 5) | connector, hollow for cables (0.3 mm clearance, Riffel 0.2 mm) |
| `passtest/` | first | `fit_test` + `plug_spiel_02/03/04` (2/3/4 notches = 0.2/0.3/0.4 mm clearance): test first, then print the level that fits instead of `plug` |
| `led_carrier` | 1 | as in the file: channel up, Apple GN 1/6 opening down |
| `plug_fill` | 1 | plug for the refill port, underside on the bed |
| `led_clip` | GN 1/2 only: 2 | flat, clips for the LED carrier |
| `pump_hub` | GN 1/2 only: 1 | spigot down, no supports |
| `float_stalk` | 1 | standing, collar down. Holds the float deep in the container |
| `relay_tray` | (1) | [Lite version](../docs/lite.en.md) only: carrier plate for the relay board instead of the control board, flat |
| `gauge_ring` | (1) | Lite only: holds a hydroponics water level indicator in the 25 mm hole instead of `float_stalk`, collar down |
| `…_lite` | – | on Lite, replace the parts of the same name: `lid_lite` (no probe hole), `lid_cover_lite` (GN 1/6, hole for the water level indicator), `side_module_lite` (no USB window), `module_cover_lite` (sleeve for the DC socket, left on GN 1/6, right on GN 1/2), `module_cover_blind_lite` (opposite side). Export with `-D lite=true`, details in [lite.en.md](../docs/lite.en.md) |
| `net_pot` | one per plant spot | plant basket for coco plugs (Ø 34 mm dry), bottom on the bed |
| `plug_pot` | as needed | blanking plug for empty plant holes |

**Material:** PETG or ASA, not PLA (moisture, LED heat, UV). Frame and modules 3 walls, 20 % gyroid. Print
the lid opaque: a light lid as in the pictures only works if a torch does not shine through (e.g. 100 % infill);
otherwise use a dark colour. For the Apple look, matte light filaments look best; the top roundings need no supports, but a fine layer height (0.15 mm) makes them smoother.

**Screws (GN 1/6):** Module to frame 4 × M3 × 10 with nut per module. Outer covers, height positions and arch
connectors no longer need screws. LED carrier
2 × M3 × 8 countersunk. Control board 4 × M3 × 8 (self-tapping into the standoffs). Plus the M10 nut from the float
switch.

## Assumptions, please check

0. **Control board**: Dimensions from the board design with XIAO ESP32C3 (`hardware/`, PR #11). Position and
   height of the USB-C socket come from Seeed information, not measured. Check after assembly and adjust
   `usb_pos`/`usb_win` or `dc_pos` if necessary.

1. **Container dimensions**: The rim dimensions follow the GN standard. Body dimensions, taper and the height
   of the rolled rim (6 mm) are estimated. Please measure the real container and enter the values at the top
   of `smart_garden.scad`, especially the outer rim dimensions and the body width right below the rim.
2. **Print bed**: The model splits everything over 220 mm (`bed = 220`). For a bigger printer, change the
   value.
3. **Growing medium**: Coco plugs (e.g. Plantura, Ø 34 mm dry, about 36 to 40 mm when soaked) in the printed
   plant basket `net_pot` (inside 39.8 mm at the bottom, 42.8 mm at the top, 50 mm deep). Bought 2" net pots
   (Ø 50 mm) still fit the 47 mm hole. With GN 1/6 the basket bottom hangs about 56 mm above the container
   bottom: at the start, fill until the coco plug stands in the water at the bottom (about 1.1 l); after that
   the level drops, as intended with Kratky.
4. **Stability GN 1/6**: The arch is almost 380 mm tall on a 171 mm deep footprint. That's enough for a 6 W
   LED and herbs. Four rubber feet (about Ø 12 × 4 mm) under the frame corners are part of the design; in homes with
   children or cats, better add a base plate as well.
5. **LED carrier**: It is designed for the 17 × 8 mm aluminium profile from the hardware document. For a
   different profile change `led_prof_w`/`led_prof_h`.

## Customise and re-export

```bash
openscad -D 'gn="1/6"' -D 'part="frame"' -o frame.stl smart_garden.scad
openscad -D 'gn="1/6"' -o ansicht.png smart_garden.scad   # overall view
```

All part names are listed at the end of the `.scad` file. `post_pos` (0 to 2) selects the height position
for the preview.
