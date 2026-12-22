[Deutsch](aufbauanleitung.md) · **English**

# Assembly guide: one GN 1/6 garden

This guide takes you from ordering parts to your first plant. You need no prior knowledge and no soldering.
Everything is plugged in, screwed together or clamped into screw terminals. For the large version with
8 plants and a pump, what is different is described under [Large version: GN 1/2 with pump](large-version.md).

![GN 1/6 overview](../3d-druck/ansicht_gn1_6.jpg)

> **Honest status (December 2026):** The garden is still in early development. Nobody has built a
> complete one on real hardware yet. The firmware has not been compiled for the ESP32, the app is not yet
> in the App Store or on Google Play, and two dimensions have not been measured (the container below the
> rim and the position of the USB-C socket on the XIAO). If you build one now, you are one of the first.
> Please report anything that doesn't fit as an issue in the repository.

Lite version with a ready-made relay board instead of the control board: separate guide in [lite.en.md](lite.en.md).

## Overview

| Step | What | Time |
|---|---|---|
| 1 | [Order parts](#1-order-parts) | about 30 min, delivery 1 to 3 weeks |
| 2 | [Print parts](#2-print-parts) | about 25 to 35 h print time, in the background |
| 3 | [Check container and frame](#3-check-container-and-frame) | 10 min |
| 4 | [Assemble the housing](#4-assemble-the-housing) | 30 min |
| 5 | [Build the lamp arch](#5-build-the-lamp-arch) | 30 min |
| 6 | [Install and connect the control board](#6-install-and-connect-the-control-board) | 45 min |
| 7 | [Flash the firmware](#7-flash-the-firmware) | 30 min the first time |
| 8 | [First start and app](#8-first-start-and-app) | 15 min |
| 9 | [Water test](#9-water-test) | wait 1 day |
| 10 | [Your first plant](#10-your-first-plant) | 15 min, then 7 days of cress |

Help with problems: [Troubleshooting](#troubleshooting).

### Tools you need

- Phillips or hex screwdriver for M3 (depending on your screws)
- small flat screwdriver (2 to 2.5 mm) for the screw terminals
- small pliers or wire strippers, in case cable ends are not stripped yet
- hacksaw or junior hacksaw for the aluminium profile
- measuring jug (1 l) and a 5 ml syringe without needle
- computer with a USB-C cable (for the firmware), phone with Bluetooth (for the app)
- access to a 3D printer with at least a 220 × 220 mm bed that can print PETG

## 1. Order parts

Everything is listed with quantities, prices and links in the [shopping list](shopping-list.md). One garden
costs about €85 to €145 if you buy everything new; much of that is consumables such as filament and
fertiliser.

Order in this sequence, because delivery times differ a lot:

1. **Control board from JLCPCB** (about 2 weeks). The order files are ready in
   [`hardware/platine/fertigung/`](../hardware/platine/fertigung/), the click-by-click guide is in
   [`hardware/platine/README.en.md`](../hardware/platine/README.en.md#ordering-from-jlcpcb). JLCPCB makes at
   least 5 boards. If you find fellow builders, it gets cheaper for everyone.
2. **Parts from AliExpress** (1 to 3 weeks), if you order there: sensors, float switch, LED bar, aluminium
   profile.
3. **Parts from Amazon or a local shop** (1 to 2 days): container, power supply, coco plugs, fertiliser,
   seeds, screws, filament.

Pay special attention to three things:

- **XIAO ESP32C3 in the "Pre-Soldered" version** (with headers already soldered on, Seeed 102010633).
  The version without headers would need soldering.
- **LED bar for DC 12 V** with a cable already attached. Bars for 24 V or with their own driver will not
  work. The cable should be at least 60 cm long, because it runs through the whole lamp arch
  (too short? see [step 5](#5-build-the-lamp-arch)).
- **500 mm Qwiic cable** for the air sensor. The sensor sits in the right side module and the board in the
  left one, with the whole container in between.

## 2. Print parts

The ready-to-print files are in [`3d-druck/stl_gn1_6/`](../3d-druck/stl_gn1_6/) (Apple style). The Braun and Riffel styles have their own folders, see [Three styles](../3d-druck/README.en.md#three-styles-to-choose-from); the table below applies to Apple and Braun (Braun also 1 × `dot` in orange). For the [Lite variant](lite.en.md#printing), parts ending in `_lite` replace the normal ones. All parts fit on a 220 mm
bed and print without supports.

| File | Qty | How to place it on the bed |
|---|---|---|
| `frame.stl` | 1 | standing, as in the file |
| `lid.stl` | 1 | top side down (the file is already oriented that way) |
| `lid_cover.stl` | 1 | cover over the electronics side of the lid, top side down (the file is already oriented that way) |
| `side_module.stl` | 1 | left module with the board, lying on its inner side |
| `side_module_lite.stl` | 1 | right module, no USB window |
| `module_cover.stl` | 1 | left outer cover, visible side on the bed, snap tabs up |
| `module_cover_blind_lite.stl` | 1 | right outer cover, no hole for the power plug |
| `post.stl` | 2 | lying, flat back on the bed, diagonally |
| `post_spacer.stl` | 2 to 4 | spacer rings for the height, as in the file |
| `bend.stl` | 2 | flat |
| `bar.stl` | 1 | lying, flat back on the bed |
| `plug.stl` | 4 | as in the file; or the level that fit in the fit test (see below) |
| `led_carrier.stl` | 1 | lamp hood, as in the file (Apple: opening down, Braun and Riffel: opening up) |
| `plug_fill.stl` | 1 | as in the file |
| `net_pot.stl` | 2 | bottom on the bed |
| `plug_pot.stl` | as needed | for an empty plant hole |
| `post_ext.stl` | 0 or 2 | only for tall plants, then 2 more `plug` |

**Material:** PETG or ASA, not PLA. Over time PLA softens and becomes brittle from moisture, heat from
the lamp and light.

**Settings:** 3 walls, 20 % infill (gyroid), 0.2 mm layer height. Print lid, lid cover and refill plug in a dark, opaque
colour
(black is best). If light reaches the water, algae will grow.

**Fit test for the lamp arch:** printers and filaments differ. So before the arch, print the small fit
test from `passtest/` in your style's STL folder: `fit_test.stl` (two short profile pieces) and the three
connectors `plug_spiel_02`, `_03` and `_04`. The notches on the side give the level: 2 notches = 0.2 mm
clearance, 3 = 0.3 mm, 4 = 0.4 mm. Push each connector into both pieces. The right one only goes in one way,
slides with some pressure, clicks at both ends and doesn't pull out by hand. Then print 4 of that level
(6 with `post_ext`) instead of `plug.stl`. `plug.stl` equals 0.3 mm (Riffel: 0.2 mm). With Marcel's PETG,
0.2 and 0.3 mm both fit well.

**Tip:** Print the frame first and check it against the container (step 3) before printing the rest.
The dimensions below the container rim are estimated.

## 3. Check container and frame

1. Lower the empty container into the frame from above. Its rolled rim should rest all around on the ledge
   inside the frame, like a pot in a water bath. There is a little air below the container's bottom.
2. The container must not jam or wobble. Using the finger recesses on the long sides, you should be able to
   lift it out easily.
3. Put the lid on. It rests on the container rim and sits flush with the top of the frame. Four short ribs
   underneath keep it centred. A narrow strip of the steel rim stays visible all around; that is intended.
   The lid must lie flat, otherwise light gets into the water.

If it doesn't fit, please don't file or cut parts. Measure the container instead and report the
dimensions as an issue (or enter them at the top of [`3d-druck/smart_garden.scad`](../3d-druck/smart_garden.scad)
and export again, see [`3d-druck/README.en.md`](../3d-druck/README.en.md#customise-and-re-export)).
The most important values are the outer dimensions of the rim and the container width right below the rim.

## 4. Assemble the housing

![Side module with control board](../3d-druck/modul_gn1_6.png)

1. **Screw on the side modules.** Fix one side module on the left and one on the right of the frame, each
   with 4 × M3 × 10 and nuts. **The front is the side where the plants will be.** Seen from there,
   `side_module` goes on the left (with the board, its USB-C opening faces the back) and `side_module_lite` on
   the right (with the air sensor, no opening). From here on, left and right are always as seen from the front.
   The cable notches in the frame are at the back.
2. The cable notches in frame and modules line up. Later the cables run through them into the modules,
   hidden under the lid cover.
3. Do not fit the outer covers (`module_cover`) yet.
4. Stick four rubber feet (about 12 mm wide, 4 mm high) under the corners of the frame. With the lamp arch the
   garden is almost 40 cm tall and stands more securely this way.
5. Braun: press the orange `dot` into the front of the right module.

## 5. Build the lamp arch

The arch is hollow. The LED bar's cable runs inside the arch and the post down into the left side module.
So thread the cable through while you assemble the arch.

1. **Cut the aluminium profile** to 150 mm with the saw and remove the burr with a file or sandpaper.
2. **Stick in the LED bar:** peel the backing off the bar's adhesive tape and stick the bar into the
   profile. Clip in the diffuser (the milky cover).
3. **Assemble the arch:** plug posts, connectors (`plug`), bends and cross bar together until they click.
   The flat side of the profile is the back; that is where the connectors' catches snap into the holes. It
   can't go together the wrong way: inside the profile, on the side facing the middle of the arch, there is a
   small rib, and the connector has a matching groove. On the back, a short groove at each end shows that
   side. Assembled correctly, the grooves line up across each joint and all face the middle of the arch,
   like the marks on tent poles. Both posts are the same; the left one is simply turned upside down. If a
   connector won't go in, turn the part instead of pushing. It is tight at first because fine ribs on its
   sides squash a little; that is intended. No screws needed. To undo a joint, push the catch in through the
   hole with a toothpick.
4. **Lamp hood** (`led_carrier`): first thread the LED cable from below through the 8 mm hole at the left end of
   the hood and let the profile hang from it. Then screw the hood under the cross bar from below with 2 × M3 × 8 countersunk
   screws, opening facing down. This only works while the aluminium profile is not in yet: the screw heads
   sit countersunk in the hood, and the profile goes over them later.
5. **Thread the cable:** push it straight on through the hole just above the hood at the bottom of the left
   corner bend (`bend`), then down through the bend, the connector and the left post (`post`). If it's hard to
   push, first push a stiff wire or a cable tie up through the post and use it to pull the cable.
6. **Fit the profile:** press the aluminium profile with the LED bar into the hood until the snap bumps hold it,
   light facing down. The spare cable sits in the chamber at the end of the hood.
7. **Choose the height:** there are 3 height positions. Start with the lowest, i.e. without a spacer
   ring (the app tells you when to go higher). For the next position, drop one spacer ring (`post_spacer`)
   into each socket before mounting the arch, for the highest two. Same on both sides.
8. **Mount the arch:** insert the posts from above into the sockets of the side modules, flat side to the
   back. The post with the LED cable goes into the left module; the cable runs through the rings and
   comes out at the bottom of the socket into the module. To change the height, pull the arch out.

**Cable too short?** No soldering needed: extend it inside the side module with a splicing connector (e.g.
WAGO 221-412) and a piece of two-core cable (0.5 mm²). Keep track of the colours: red stays red (plus),
black stays black (minus).

## 6. Install and connect the control board

![Control board from above](../hardware/platine/vorschau.png)

Every connector is labelled in the picture above and on the board itself (J1, J3 and so on). Along the
bottom edge are the power socket J1, the screw terminals J3, J4 and J6 and the small Qwiic socket J7. On
the right edge is the three-pole terminal J5. "Left" and "right" always mean the board turned as in the
picture.

### Install the board

1. Plug the **XIAO ESP32C3** into the two socket headers. Its USB-C socket faces the left edge, as
   printed on the board ("<- USB-C"). All pins must go into the sockets, none beside them.
2. Press the small adhesive antenna that comes with the XIAO onto the U.FL connector on the XIAO (soft
   click). You'll stick the antenna itself to the inside of the outer cover later, not to metal.
3. Screw the board onto the standoffs in the left side module with 4 × M3 × 8. The USB-C socket then
   lines up with the opening in the rear wall, and the power socket faces the outer cover.

### Using screw terminals

Open the screw on top of the terminal with the small flat screwdriver, push the stripped cable end (about
5 mm of bare copper, strands twisted) all the way in and tighten the screw again. Then **pull gently on the
cable**: it must not slip out. No bare copper should stick out of the terminal.

### Sensors in the lid

![Lid, plant baskets, sensors and lid cover](../3d-druck/deckel_gn1_6.jpg)

1. **Float switch:** Press the M10 nut of the float switch into the hexagon at the bottom of the
   `float_stalk` holder. Thread the cable through the holder from below and screw the float into the nut
   (turn the whole float, a few turns are enough). Push the holder from above into the 25 mm hole in the lid;
   the collar rests on top. This way the float hangs deep in the container and only reports "empty" at about
   2 cm of water left, not as soon as the level drops below the plant baskets as intended with Kratky.
2. **Water temperature probe (DS18B20):** push the stainless steel tip down through the 7 mm hole far
   enough that it hangs in the water when the container is full, but doesn't touch the bottom.
3. Lay both cables across the top of the lid to the left and through the cable notch into the left module.
4. The lid cover (`lid_cover`) only goes on once everything is connected and working (step 8).

### Connect

| What | Terminal | How |
|---|---|---|
| LED bar | **J3** (bottom, second from left) | left red (+12 V), right black (−). Mind the colours here, otherwise the LED stays dark |
| Float switch | **J6** (bottom, fourth from left) | both wires, either way round |
| DS18B20 | **J5** (right edge, 3 poles) | from bottom to top: red (3.3 V), yellow or white (data), black (GND). The colours are usually given in the listing; check there if unsure |
| Air sensor SHT40 | **J7** (Qwiic, bottom right) | plug in the Qwiic cable, it only fits one way |
| Spare | J4 | stays empty (on the [large version](large-version.md) the pump goes here) |

**Air sensor:** In the right side module, stick the SHT40 with a double-sided adhesive pad on the inside,
behind the hole grid (the ventilation) at the top of the outer cover. There it measures room air and not the heat of the lamp.
The Qwiic cable runs through the right cable notch, across the back of the lid on top and through the left
notch to the board. Later it is hidden under the lid cover.

**Don't plug in the power supply yet.** The firmware comes first.

## 7. Flash the firmware

You only do this once. After that, settings come from the app.

> **Status:** The firmware has not yet been compiled for the ESP32. If you get errors while building,
> please report the message as an issue.

1. Install **Visual Studio Code** (free, [code.visualstudio.com](https://code.visualstudio.com/)).
2. In VS Code click "Extensions" on the left, search for **PlatformIO IDE** and install it. The first time
   this takes a few minutes.
3. Download the repository: on GitHub "Code" → "Download ZIP", then unzip it.
4. In VS Code choose "File" → "Open Folder…" and open the `firmware` folder (not the whole repository).
5. Connect the XIAO to the computer with a **USB-C cable**. The power supply doesn't need to be plugged in.
   Some USB-C cables only charge and don't carry data; if so, use another one.
6. In the blue bar at the bottom select the environment **`env:gn16`** and click the arrow (**Upload**).
7. It's done when the terminal shows `SUCCESS`.

If the upload fails: hold the **BOOT** button on the XIAO, briefly press **RESET**, release BOOT and start
the upload again.

Prefer the command line? See [`firmware/README.en.md`](../firmware/README.en.md#build-and-flash).

## 8. First start and app

1. **Plug in the power supply** (12 V into socket J1). The green status LED on the board lights up or
   blinks.
2. **Install the app.** The app is not yet in the App Store or on Google Play. Until then you have to
   build it yourself, see [`app/README.en.md`](../app/README.en.md#build). Without a garden you can try it
   with the built-in demo garden.
3. **Pair:** turn on Bluetooth on your phone, open the app and search for gardens. The garden is called
   `SmartGarden-XXXX`. During the first 5 minutes after plugging in, a new phone may pair, as long as no
   phone is paired yet. Later (for example for a second phone) take off the outer cover and hold the **BOOT**
   button on the XIAO for 3 seconds. The status LED then blinks fast and pairing is possible for
   2 minutes.
4. When connecting, the app sets the time and time zone on the garden. After that it shows air temperature,
   humidity, water temperature and water level.
5. **Test the lamp:** switch on the light in the app, or briefly press BOOT on the device.
6. **Stick the antenna and close up:** stick the adhesive antenna to the inside of the left outer cover,
   away from the stainless steel. Press in both outer covers until the four snap tabs click (to open, pull at the finger recess at the bottom). 
7. **Fit the lid cover:** lay the cables flat on the lid and press the cover onto the back of the lid. Its filler
   tube goes into the large hole, the small peg into the small one. The sloped ends hide the cable notches.
   Don't pinch any cable. Then insert the plug (`plug_fill`).

## 9. Water test

Before a plant moves in, test once with clear water.

1. Take out the plug and slowly pour 1 l of tap water through the filler tube.
2. The app must now show the water level as **"ok"** and a plausible water temperature (room temperature,
   about 18 to 24 °C).
3. Scoop the water out again with the measuring jug until only a small amount is left. Now the app must
   say **"refill"** and the status LED must blink slowly.
4. **Does the app show the exact opposite** ("refill" with a full container)? Then the float is upside
   down. On many of these float switches you can pull off the retaining clip at the bottom, put the float
   back on upside down and refit the clip. If that's not possible, set `FLOAT_EMPTY_LEVEL` to `HIGH` in
   `firmware/include/pins.h` and flash the firmware again.
5. Leave it for a day and check that nothing drips and the frame stays dry.

## 10. Your first plant

From here the app takes over. It guides you step by step through the start day and then tells you every day
what to do.

- **Start with cress.** The "Cress (test run)" plan takes only 7 days. That way you quickly see whether
  light, water and sensors work before you sow basil or lettuce.
- Enter the dose from the fertiliser bottle in the app once (millilitres per litre). After that the app
  works out every fertiliser amount for you. Use the 5 ml syringe to measure.
- The start day in short: soak the coco plugs in water, put them into the printed plant baskets, sow, fill
  the container with about 1.1 l of nutrient solution, put the baskets into the lid. The bottom of the plug
  stands in the water.
- After that **don't top up until the app tells you to.** The garden works on the Kratky principle: the
  water level drops over time and the roots grow down after the water. In the air between water and lid
  they breathe.
- Close empty plant holes with `plug_pot` so no light reaches the water.

![Plant basket for coco plugs](../3d-druck/pflanzkorb.png)

## Troubleshooting

| Problem | Possible cause and fix |
|---|---|
| Status LED stays dark | Power supply not plugged in properly or not delivering 12 V. XIAO not seated properly in the socket headers |
| Lamp stays off while only USB-C is connected | That's normal: USB-C powers only the XIAO; the lamp needs the 12 V power supply |
| Lamp stays dark | Red and black swapped at J3. The bar is not a 12 V bar. Cable loose in the terminal (pull gently) |
| Lamp flickers | Power supply too weak (at least 1.5 A) or loose contact in the terminal |
| App doesn't find the garden | Bluetooth and location permission (Android) on? Power supply plugged in? Antenna attached to the XIAO? |
| Pairing fails | Pairing window has ended: hold BOOT for 3 s, then reconnect within 2 min |
| Water temperature missing | Wires at J5 swapped or loose. Order from the bottom: 3.3 V, data, GND |
| Air values missing | Qwiic plug not fully in. Some clone sensors have the socket wired wrongly: try another sensor |
| Water level always the wrong way round | Turn the float over, see [step 9](#9-water-test) |
| Green film in the water | Light reaches the water: use a dark lid, close empty holes with `plug_pot`, close the refill port with `plug_fill` |
| Firmware upload fails | Different USB-C cable (data cable). Hold BOOT, press RESET, release BOOT, upload again |
| Reset everything | Hold BOOT for 10 seconds: factory settings, all pairings deleted, restart |

Stuck? Please open an issue in the repository, with a photo and what the app shows.

## More

- [Shopping list](shopping-list.md)
- [3D printing: dimensions, parts, customising](../3d-druck/README.en.md)
- [Hardware](../hardware/README.en.md) and [control board](../hardware/platine/README.en.md)
- [Firmware](../firmware/README.en.md), [app](../app/README.en.md)
