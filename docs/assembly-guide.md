[Deutsch](aufbauanleitung.md) · **English**

# Assembly guide: one GN 1/6 garden

This guide takes you from ordering parts to your first plant. You need no prior knowledge and no soldering.
Everything is plugged in, screwed together or clamped into screw terminals. For the large version with
8 plants and a pump, what is different is described under [Large version: GN 1/2 with pump](large-version.md).

![GN 1/6 overview](../3d-druck/ansicht_gn1_6.jpg)

> **Honest status (December 2026):** The garden is still in early development. Nobody has built a
> complete one on real hardware yet. The firmware has not been compiled for the ESP32, the app is not yet
> in the App Store or on Google Play, the housing has been redesigned and not been printed yet, and two dimensions have not been measured (the container below the
> rim and the position of the USB-C socket on the XIAO). If you build one now, you are one of the first.
> Please report anything that doesn't fit as an issue in the repository.

Lite version with a ready-made relay board instead of the control board: separate guide in [lite.en.md](lite.en.md).

## Overview

| Step | What | Time |
|---|---|---|
| 1 | [Order parts](#1-order-parts) | about 30 min, delivery 1 to 3 weeks |
| 2 | [Print parts](#2-print-parts) | about 25 to 35 h print time, in the background |
| 3 | [Check container and housing](#3-check-container-and-housing) | 10 min |
| 4 | [Prepare the housing](#4-prepare-the-housing) | 15 min |
| 5 | [Build the lamp](#5-build-the-lamp) | 45 min |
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
- hacksaw or junior hacksaw for the aluminium profiles
- measuring jug (1 l) and a 5 ml syringe without needle
- computer with a USB-C cable (for the firmware), phone with Bluetooth (for the app)
- access to a 3D printer with at least a 220 × 220 mm bed that can print PETG

## 1. Order parts

Everything is listed with quantities, prices and links in the [shopping list](shopping-list.md). One garden
costs about €90 to €155 if you buy everything new; much of that is consumables such as filament and
fertiliser.

Order in this sequence, because delivery times differ a lot:

1. **Control board from JLCPCB** (about 2 weeks). The order files are ready in
   [`hardware/platine/fertigung/`](../hardware/platine/fertigung/), the click-by-click guide is in
   [`hardware/platine/README.en.md`](../hardware/platine/README.en.md#ordering-from-jlcpcb). JLCPCB makes at
   least 5 boards. If you find fellow builders, it gets cheaper for everyone.
2. **Parts from AliExpress** (1 to 3 weeks), if you order there: sensors, float switch, LED bars, aluminium
   profile.
3. **Parts from Amazon or a local shop** (1 to 2 days): container, power supply, coco plugs, fertiliser,
   seeds, screws, filament.

Pay special attention to two things:

- **XIAO ESP32C3 in the "Pre-Soldered" version** (with headers already soldered on, Seeed 102010633).
  The version without headers would need soldering.
- **Two identical LED bars for DC 12 V** with a cable already attached. Bars for 24 V or with their own driver will not
  work. The cables should be at least 60 cm long and thin, because both run through the lamp arm and post
  (too short or too thick? see [step 5](#5-build-the-lamp)).

## 2. Print parts

The ready-to-print files are in [`3d-druck/stl_gn1_6/`](../3d-druck/stl_gn1_6/) (Apple style). Braun and Riffel have their own folders, see [Three styles](../3d-druck/README.en.md#three-styles-to-choose-from). The table applies to all three. For the [Lite variant](lite.en.md#printing) some parts are swapped. All parts fit on a 220 mm
bed, are already oriented correctly in the file and print without supports.

| File | Qty | Note |
|---|---|---|
| `housing.stl` | 1 | the housing, 202 × 210 mm. Centre it on the bed; at 220 mm only 5 mm remain for a brim |
| `lid.stl` | 1 | planting lid, 100 % infill |
| `lid_cover.stl` | 1 | cover over lid and electronics bay |
| `back_panel.stl` | 1 | back panel |
| `post.stl` | 2 | posts, 4 walls |
| `arm.stl` | 2 | lamp arms, 4 walls |
| `connector.stl` | 2 | connectors, 100 % infill. Only after the fit test (see below) |
| `lamp_hood.stl` | 1 | lamp hood |
| `led_clamp.stl` | 3 | clamp plates for the LED profiles, 100 % infill |
| `post_spacer_6.stl` | 2 | spacers for the lowest lamp position |
| `post_spacer_26.stl`, `post_spacer_46.stl` | 2 each | for the middle and top position, can be printed later |
| `plug_fill.stl` | 1 | plug |
| `float_stalk.stl` | 1 | float holder |
| `net_pot.stl` | 2 | plant baskets |
| `plug_pot.stl` | as needed | for an empty plant hole |
| `dot.stl` | Braun only: 1 | in orange |

**Material:** PETG, ASA or ABS, not PLA. Over time PLA softens and becomes brittle from moisture, heat from
the lamp and light.

**Settings:** 3 walls, 15 % infill (gyroid), 0.2 mm layer height unless noted above. Print lid, cover and plug in a dark, opaque
colour (black is best). If light reaches the water, algae will grow.

**Fit test for the lamp:** printers and filaments differ. So first print one `connector.stl` and one
`post_spacer_26.stl`. Both have the same profile as post and arm. The rib inside the spacer
must face the groove in the connector, otherwise it will not go in. The connector should slide into the spacer with
light pressure and not wobble. If it jams, use `passtest/connector_play_03.stl` (0.3 mm clearance per side); if it
wobbles, use `passtest/connector_play_01.stl` (0.1 mm). `connector.stl` has 0.2 mm. The spacer should also slide
into the socket in the housing without force.

**Tip:** Then print the housing and check it against the container (step 3) before printing the rest.
The dimensions below the container rim are estimated. Better still: measure the container first and compare it with
[these values](../3d-druck/README.en.md#assumptions-please-check).

## 3. Check container and housing

1. Lower the empty container into the housing from above. Its rolled rim should rest all around on the ledge,
   like a pot in a water bath. There is a little air below the container's bottom.
2. The container must not jam or wobble. Using the recesses at the top on the left and right, you should be able to
   lift it out easily.
3. Put the lid on. It rests on the container rim and sits flush with the top of the housing. Four short ribs
   underneath keep it centred. A narrow strip of the steel rim stays visible all around; that is intended.
   The lid must lie flat, otherwise light gets into the water.

If it doesn't fit, please don't file or cut parts. Measure the container instead and report the
dimensions as an issue (or adjust the model yourself, see [`3d-druck/quelle_gn1_6/`](../3d-druck/quelle_gn1_6/README.en.md)).
The most important values are the outer dimensions of the rim and the container width right below the rim.

## 4. Prepare the housing

**The front is the side where the plants will be;** the open electronics bay is at the back. From here on, left and
right are always as seen from the front.

1. Stick four rubber feet (about 12 mm wide, 4 mm high) into the shallow recesses under the housing. They are part of
   the design: with the lamp the garden is almost 40 cm tall.
2. As a test, slide the back panel (`back_panel`) into the two grooves at the back from above until it stands at the bottom. The open
   notch for the power cable faces down. It should slide without force. Then pull it out again.
3. Braun: set the orange `dot` into the round recess at the front with a small drop of glue.
4. Always carry the garden by the grip recesses at the bottom left and right, never by the lamp.

## 5. Build the lamp

![Lamp from below with two LED bars](../3d-druck/lampe_gn1_6.jpg)

The lamp has two LED bars side by side. Their cables run inside the **right** arm and the right post down into the
electronics bay. So thread the cables through while you assemble it.

1. **Cut the aluminium profiles:** saw two pieces to 150 mm and remove the burr with a file or sandpaper.
2. **Stick in the LED bars:** peel the backing off the adhesive tape and stick one bar into each
   profile. Both cables should come out at the same end. Clip in the diffuser (the milky cover).
3. **Cables into the right arm:** the hood (`lamp_hood`) has a small cable chamber next to the tray at one end only. On the
   finished garden this end is on the right. Push both cables from the tray through the chamber into the hole for the arm
   and on through the right arm (`arm`). If it's hard, first push a stiff wire or a cable tie through and use it to pull
   the cables.
4. **Push the arms into the hood** until they stop (36 mm deep) and secure each from below with 1 × **M3 × 8 countersunk**.
   Do not use longer screws; they would stick into the cable channel.
5. **Fit the profiles:** place both aluminium profiles in the tray on either side of the three bars, light facing
   down. Put one clamp plate (`led_clamp`) into the pocket of each bar and fix it with 1 × **M3 × 8 countersunk** until the
   profiles no longer wobble. Don't pinch any cable.
6. **Add the posts:** thread the cables through the connector (`connector`) and the right post (`post`). Half of the
   connector goes into the arm, half into the post. Its thick side with the two screw holes faces the back. A rib in arm and post only fits the
   connector's groove: if it does not go in, turn it round and do not force it. At the back, two short grooves meet at the joint. On the
   post, the end with the single countersunk hole is the top; the three small holes are at the bottom. The left side is the
   same, just without cables.
7. **Screw together:** from the back, 2 × M3 × 10 countersunk per side, one into the arm and one into the post. The screws cut
   their own thread: start straight, turn slowly and stop as soon as the head sits flush.
8. **Choose the height:** start with the lowest position, i.e. `post_spacer_6` (the app tells you when to go higher).
   Exactly one spacer goes into **each** of the two sockets at the back of the housing, even for the lowest position. Same on
   both sides.
9. **Mount the lamp:** pull the cables through the right spacer and through the hole at the bottom of the socket into the
   electronics bay, then push both posts into the sockets until they stop.
10. **Secure it:** at the back of the housing, drive 1 × M3 × 10 countersunk per side into the post. The tip sticks out about
    1 mm inside. So on the right, keep the cables slightly taut and turn slowly. If a cable no longer moves
    afterwards, undo the screw and push the cable aside.

**Changing the height later:** unplug the power supply, disconnect the LED cables at J3, undo the two screws at the back of the housing,
pull the lamp out, swap the spacers and put everything back together.

**Cables too thick?** Both only fit through the connector together if they take up no more than 5 × 6.5 mm. Otherwise use
bars with thinner cable.

**Cable too short?** No soldering needed: extend it inside the
electronics bay with splicing connectors (e.g. WAGO 221-412) and two-core cable (0.5 mm²). Keep track of the colours:
red stays red (plus), black stays black (minus).

**Heat:** two bars give off twice as much heat as one. Don't cover the holes at the top of the hood, and during the
first hours at full light check now and then whether the hood gets hot.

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
   click). You'll stick the antenna itself to the inside of the back panel later, not to metal.
3. Look at the garden from behind and screw the board **upright** onto the four standoffs in the electronics bay with
   4 × M3 × 8 (on the left as seen from the front). The USB-C socket faces up; the power socket J1 and the screw terminals
   face the middle.

![Electronics bay from behind, without back panel and cover](../3d-druck/technikfach_gn1_6.jpg)

### Using screw terminals

Open the screw on top of the terminal with the small flat screwdriver, push the stripped cable end (about
5 mm of bare copper, strands twisted) all the way in and tighten the screw again. Then **pull gently on the
cable**: it must not slip out. No bare copper should stick out of the terminal.

### Sensors in the lid

![Lid, plant baskets, float holder and cover](../3d-druck/deckel_gn1_6.jpg)

1. **Float switch:** Press the M10 nut of the float switch into the hexagon at the bottom of the
   `float_stalk` holder. Thread the cable through the holder from below and screw the float into the nut
   (turn the whole float, a few turns are enough). Push the holder from above into the 25 mm hole in the lid;
   the collar rests on top. This way the float hangs deep in the container and only reports "empty" at about
   2 cm of water left, not as soon as the level drops below the plant baskets as intended with Kratky.
2. **Water temperature probe (DS18B20):** push the stainless steel tip down through the 7 mm hole far
   enough that it hangs in the water when the container is full, but doesn't touch the bottom.
3. Lay both cables across the top of the lid to the back and through the wide notch in the middle into the electronics bay.
4. The cover (`lid_cover`) only goes on once everything is connected and working (step 8).

### Connect

| What | Terminal | How |
|---|---|---|
| both LED bars | **J3** (bottom, second from left) | both red wires left (+12 V), both black wires right (−), two wires per terminal. If they do not fit together: join them with two WAGO 221-413 and run one short piece of cable each to the terminal. Mind the colours, otherwise the LED stays dark |
| Float switch | **J6** (bottom, fourth from left) | both wires, either way round |
| DS18B20 | **J5** (right edge, 3 poles) | from bottom to top: red (3.3 V), yellow or white (data), black (GND). The colours are usually given in the listing; check there if unsure |
| Air sensor SHT40 | **J7** (Qwiic, bottom right) | plug in the Qwiic cable, it only fits one way |
| Spare | J4 | stays empty (on the [large version](large-version.md) the pump goes here) |

**Left and right for the terminals** refer to the board as in the picture above. Installed, it stands upright; the labels
on the board help you find the right terminal.

**Air sensor:** Stick the SHT40 with a double-sided adhesive pad to the inside of the back panel, behind the lower hole
grid on the side **without** the board. Room air comes in there. Leave enough slack in the Qwiic cable that you can pull
the back panel out.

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
   phone is paired yet. Later (for example for a second phone) lift off the cover and hold the **BOOT**
   button on the XIAO for 3 seconds. The status LED then blinks fast and pairing is possible for
   2 minutes.
4. When connecting, the app sets the time and time zone on the garden. After that it shows air temperature,
   humidity, water temperature and water level.
5. **Test the lamp:** switch on the light in the app, or briefly press BOOT on the device.
6. **Stick the antenna and close up:** stick the adhesive antenna to the inside of the back panel, away from the
   stainless steel. Lay the power cable into the notch at the bottom and slide the back panel into its grooves from above.
7. **Fit the cover:** lay the cables flat on the lid and put the cover (`lid_cover`) on. Its filler tube goes into the
   30 mm hole in the lid, and two tabs reach into the electronics bay at the back. It also holds the back panel in place.
   Don't pinch any cable. Then insert the plug (`plug_fill`). To open, first lift off the cover, then pull the back panel up and out.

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
5. Leave it for a day and check that nothing drips and that housing and electronics bay stay dry.
6. **Stability check:** with about 0.6 l of water, push carefully against the top of the lamp while holding the garden. In
   the simulation all three styles tipped over from a steady push of about 500 g. With children or cats in the home, put the garden
   against a wall or on a larger base plate.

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
| Lamp stays dark | Red and black swapped at J3. The bars are not 12 V bars. Cable loose in the terminal (pull gently) |
| Lamp flickers | Power supply too weak (at least 1.5 A, better 2 A) or loose contact in the terminal |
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
