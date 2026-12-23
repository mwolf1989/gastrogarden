[Deutsch](README.md) · **English**

# Control board (ready-assembled, no soldering)

**Status:** The electrical design has been reviewed (December 2026). The order files are in `fertigung/`
(= manufacturing files).

The board is ordered ready-assembled from JLCPCB. The ESP32 is not fixed to it: a
Seeed Studio XIAO ESP32C3 with pre-soldered headers (Seeed 102010633) is plugged into two socket
headers. Power supply, LED bar and sensors are only plugged in or clamped into screw terminals (3.5 mm).

![Board](vorschau.png)

## Key data

| | |
|---|---|
| Size | 66 × 40 mm, 2 layers, 1.6 mm |
| Mounting | 4 × M3, hole spacing 59 × 33 mm (3.5 mm from each edge) |
| Height | about 16 mm above the board with plugged-in XIAO (socket headers 8.5 mm), otherwise about 11 mm |
| Controller | Seeed Studio XIAO ESP32C3, plugged in, USB-C towards the left edge (`firmware/include/pins.h` applies) |
| Antenna | XIAO adhesive antenna on the U.FL connector, stick it to the inside of the plastic cover, away from the stainless steel |
| Power | 12 V via DC socket 5.5/2.1 mm (centre +). 5 V for the XIAO from a regulator in 78xx format. For flashing, USB-C on the XIAO alone is enough (then without LED power) |
| Fuse F1 | resettable PTC fuse 2 A, 16 V (1206L200/16NR, LCSC C22374899), enough for both versions |
| 5 V regulator | Footprint for 78xx (1 = input, 2 = GND, 3 = 5 V). Fitted: switching regulator module K7805-1000R3 (LCSC C2992391), 10 mm tall, stays cool. An LM7805 fits the same holes, gets warm and is about 20 mm tall |

Connections:

| Ref. | Where | What | Pins |
|---|---|---|---|
| J1 | bottom edge left, protrudes about 2 mm | 12 V power supply | centre +12 V |
| XIAO | left edge | USB-C for flashing, plugs into J8/J9 | J9 top: 5V, GND, 3V3, D10, D9, D8, D7; J8 bottom: D0 to D6 (pin 1 on the left, at the USB-C, in each case) |
| J3 | bottom edge | LED bar 12 V | 1 = +12 V, 2 = LED − (GPIO7) |
| J4 | bottom edge | 12 V output: pump of the large version GN 1/2, otherwise spare (fan) | 1 = +12 V, 2 = − (GPIO10) |
| J6 | bottom edge | float switch | 1 = signal (GPIO3), 2 = GND |
| J7 | bottom edge | Qwiic/STEMMA QT, e.g. Adafruit SHT40 | GND, 3V3, SDA (GPIO5), SCL (GPIO6) |
| J5 | right edge | DS18B20 | 1 = 3V3, 2 = data (GPIO4), 3 = GND |

Pin 1 is the left pin on the terminals along the bottom edge and the bottom pin on J5 (square pad in the
picture).

Reset and BOOT buttons are on the XIAO. The 3.3 V for the sensors comes from the XIAO's regulator.
A Schottky diode sits between the 5 V regulator and the XIAO's 5 V pin so that nothing is fed back when USB-C
is plugged in at the same time.

## Files

| File | Contents |
|---|---|
| `netlist.py` | parts, LCSC numbers and all connections (single source of truth) |
| `build_pcb.py` | builds `gastrogarden.kicad_pcb` from the netlist and places the parts |
| `route.py` | routes the traces with Freerouting (several attempts, best one wins), fills the GND zones, adds GND vias, writes `drc.rpt` |
| `export_fertigung.py` | writes `fertigung/`: Gerber ZIP, `bom.csv`, `cpl.csv` |
| `render.sh` | preview image |
| `gastrogarden.kicad_sch`, `schaltplan.pdf` | schematic (A3), generated from `netlist.py` |
| `build_schematic.py` | writes the schematic (parts with net labels, grouped by function) |
| `check_schematic.py` | compares the schematic's netlist with `netlist.py`, exit code 0 = identical |

Rebuild (KiCad 7, Freerouting 1.9.0, `xvfb-run`):

```sh
/usr/bin/python3 build_schematic.py && /usr/bin/python3 check_schematic.py
kicad-cli sch export pdf -o schaltplan.pdf gastrogarden.kicad_sch
/usr/bin/python3 build_pcb.py
/usr/bin/python3 route.py /path/to/freerouting-1.9.0.jar
/usr/bin/python3 export_fertigung.py
```

Check status (`drc.rpt`): all connections routed, no clearance or drill errors.
Only silkscreen warnings remain (text overlaps pads or the edge; JLCPCB trims that automatically).

## Ordering from JLCPCB

1. Upload `fertigung/gerber_jlcpcb.zip`, 2 layers, 1.6 mm, quantity 5.
2. Enable "PCB Assembly", top side, quantity 2 or 5.
3. Upload `fertigung/bom.csv` and `fertigung/cpl.csv`.
4. Check the rotation of every part in the preview (JLCPCB rotates some packages differently from KiCad).
5. For through-hole parts (DC socket, screw terminals, socket headers, 5 V module) also order through-hole
   assembly.
6. Buy the XIAO ESP32C3 **in the pre-soldered version** separately (Seeed, Amazon, AliExpress) and plug it in:
   USB-C faces the left edge, as shown on the silkscreen.

## Notes

- **Fuse F1 (since the large version):** now 2 A instead of 1.1 A in the same 1206 package, so the board and
  the placement file stay the same; only the BOM and the schematic have the new value. The large version
  GN 1/2 draws up to about 1.4 A with 2 LED bars and the pump, which would have tripped the old fuse. On
  2 December 2026 the new part was listed in the JLCPCB parts catalogue with about 108,000 in stock. The
  power supply still catches short circuits, the fuse protects the traces. **Boards with the 1.1 A fuse:** the small
  version now has two LED bars as well (about 1 A, about 1.1 A with the XIAO). That is right at the limit of the old
  fuse, which might trip. Connect only one bar there, or use a board with the 2 A fuse.
- **LCSC numbers:** looked up on lcsc.com on 2 December 2026. New in this version and in stock that day:
  K7805-1000R3 from YLPTEC (C2992391) and the socket headers KH-2.54FH-1X7P-H8.5 (C2932672). The
  10 kΩ resistor (C25804) was out of stock according to LCSC; JLCPCB has its own stock, so check when
  uploading the BOM and otherwise choose an equivalent 0603 resistor.
- **XIAO dimensions:** row spacing 15.24 mm and pitch 2.54 mm come from Seeed information and the Seeed forum,
  not from a dimensional drawing. The distance from the USB end to the first pin (assumed 2.9 mm here)
  determines how far the USB-C protrudes over the edge; it's worth measuring on a real XIAO for the housing.
- **Footprints without an exact match:** DC socket (DC-005, KiCad footprint `BarrelJack_Horizontal`) and the
  screw terminals (KF350-3.5, KiCad footprint Phoenix PT 1.5) are standard dimensions; check the pin
  positions in the JLCPCB preview.
- **Schematic:** [`schaltplan.pdf`](schaltplan.pdf) or `gastrogarden.kicad_sch` shows the same connections as
  the board (checked with `check_schematic.py`). Parts are connected by identically named net labels, not by
  drawn wires. The two XIAO socket headers have their own symbols with the XIAO pin names; the AO3400A uses
  the identically pinned BSS138 symbol and the K7805 the identically pinned L7805 symbol. No ERC was run,
  because `kicad-cli` in KiCad 7 can't do that yet.
