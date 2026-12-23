[Deutsch](README.md) · **English**

# Hardware: lights and sensors

Everything to buy for one garden, with links to Amazon and AliExpress: [`docs/shopping-list.md`](../docs/shopping-list.md).
How to connect everything: [`docs/assembly-guide.md`](../docs/assembly-guide.md).

The detailed hardware description (parts list, light calculation, circuit, dimensions) is currently still
kept in a shared document and will be moved here later.

## No soldering: ready-assembled control board

Nobody should have to solder. A small custom board (KiCad, in [`platine/`](platine/README.en.md)) is ordered
ready-assembled from an assembly service such as JLCPCB. LED, sensors and power supply are only plugged in
or clamped into screw terminals.

On the board:

- two socket headers for a plug-in Seeed Studio XIAO ESP32C3 (Wi-Fi, BLE, USB-C for flashing).
  The XIAO is available with headers already soldered on (Seeed 102010633, "Pre-Soldered"); it is
  plugged in and can be swapped in seconds if it fails
- DC socket 5.5/2.1 mm for 12 V, fuse and reverse polarity protection
- 5 V regulator in 78xx format for the XIAO: fitted is the switching regulator module K7805-1000R3 (barely
  gets warm); an LM7805 fits the same three holes, gets warm and at about 20 mm is taller than the housing
  allows
- MOSFET for the LED, a second one for the pump of the large version (otherwise spare, e.g. fan)
- screw terminals (3.5 mm) for LED, DS18B20 and float switch, pull-ups already on board
- Qwiic/STEMMA QT socket (JST-SH, 4-pin) for the air sensor
- status LED (reset and BOOT buttons are on the XIAO)

Plugged in, all with ready-made cables:

| Part | Connection | approx. € |
|---|---|---|
| Plug-in power supply 12 V, 2 A (at least 1.5 A) | DC socket | 8 |
| 2 LED bars 12 V LM301H, about 6 W each, with cable | LED screw terminal, both in parallel | 20 |
| 2 aluminium profiles 150 mm with diffuser | – | 6 |
| Adafruit SHT40 with Qwiic cable | Qwiic socket | 10 |
| DS18B20 waterproof, 3 wires | 1-Wire screw terminal | 3 |
| Float switch, 2 wires | float switch screw terminal | 3 |

**Cost (estimate, not looked up):** JLCPCB makes at least 5 boards, at least 2 of them assembled. 5 assembled
boards cost about €60 to €90 including shipping, i.e. €12 to €18 per board. With the plug-in parts
(about €50) one garden costs around €60 to €70 if you share the boards. Ordered alone, about €110 to €140
one-off.

**Pinout:** see below; `firmware/include/pins.h` applies. On the XIAO, GPIO3 to 7 are on D1 to D5, GPIO8, 9
and 10 on D8, D9 and D10. GPIO0 and 1 are not broken out on the XIAO; GPIO2 (D0) remains as analog spare.

**Space (from the board design in [`platine/`](platine/README.en.md)):** board 66 × 40 mm, 4 M3 holes spaced
59 × 33 mm (3.5 mm from each edge), as before. Height with plugged-in XIAO about 16 mm. The XIAO lies across
the left edge, its USB-C facing left (centre about 16 mm below the top edge, about 13 mm above the board). DC
socket (protrudes about 2 mm), screw terminals for LED, spare and float switch, and Qwiic along the bottom
edge, DS18B20 terminal on the right edge. The XIAO has no antenna on the board but a supplied adhesive
antenna on a U.FL connector; stick it to the inside of the plastic cover, away from the stainless steel.

Stopgap until the board arrives: an ESP32 dev board with headers already soldered on, on a screw-terminal
breakout board with Dupont jumper wires. No soldering, but bigger.

## Large version GN 1/2 with pump

The same board, nothing added. Differences (all in [`docs/large-version.md`](../docs/large-version.md)):

| | GN 1/6 | GN 1/2 |
|---|---|---|
| Power supply | 12 V, 2 A (at least 1.5 A) | 12 V, 2 A |
| Light on J3 | 2 identical bars in parallel, approx. 12 W together (approx. 1 A) | 2 identical bars in parallel, approx. 12 W together (approx. 1 A) |
| J4 | empty | 12 V submersible pump, brushless, 3 to 5 W, at most 0.4 A (flyback diode D4 is on the board) |
| Float | hangs on the `float_stalk` holder deep in the container, reports "empty" only at about 2 cm left | hangs on the `float_stalk` holder deep in the container, protects the pump from running dry |
| Air sensor | inside the back panel, at the bottom on the side without the board | top of the right module, short Qwiic cable |
| Firmware | `gn16` | `gn12` |

Large version current: at most approx. 1.4 A. That is why the board has a 2 A fuse (F1) since this version.

## Pinout (XIAO ESP32C3)

| GPIO | XIAO pin | Function | Connection on the board |
|---|---|---|---|
| 5 | D3 | I²C SDA | Qwiic J7 (SHT40 0x44 or AHT20 0x38) |
| 6 | D4 | I²C SCL | Qwiic J7, 100 kHz |
| 4 | D2 | 1-Wire DS18B20 | terminal J5, 4.7 kΩ pull-up to 3.3 V |
| 3 | D1 | float switch "water low" | terminal J6, internal pull-up, switch to GND |
| 7 | D5 | LED PWM | terminal J3 via MOSFET, LEDC 1 kHz, 12 bit |
| 10 | D10 | pump (GN 1/2), otherwise spare | terminal J4 via second MOSFET |
| 2 | D0 | analog spare | e.g. soil moisture |
| 8 | D8 | status LED | green LED on the control board, active LOW |
| 9 | D9 | button | BOOT button on the XIAO |

The same pinout is in the code in [`firmware/include/pins.h`](../firmware/include/pins.h).
