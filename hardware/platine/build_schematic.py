"""Erzeugt den KiCad-Schaltplan gastrogarden.kicad_sch aus netlist.py (KiCad 7).

Jedes Bauteil bekommt sein Symbol aus der KiCad-Bibliothek, jeder Pin eine kurze Leitung mit
einem Netz-Label. Verbindungen entstehen so über gleichnamige Labels, ganz ohne Linienwirrwarr.
Unbenutzte Pins bekommen ein No-Connect-Kreuz. Die Bauteile sind nach Funktion gruppiert.

Aufruf: python3 build_schematic.py   (danach check_schematic.py)
"""
import math
import os
import re
import sys
import uuid

sys.path.insert(0, os.path.dirname(__file__))
from netlist import PARTS  # noqa: E402

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "gastrogarden.kicad_sch")
SYM_DIR = os.environ.get("KICAD_SYM_DIR", "/usr/share/kicad/symbols")
NS = uuid.UUID("6b0f5b3e-2f6a-4c55-9a3e-6a2d1f0c0a01")  # feste UUIDs, damit Diffs klein bleiben


def uid(*parts):
    return str(uuid.uuid5(NS, "/".join(parts)))


# --- Symbolzuordnung: ref-Praefix oder ref -> (Bibliothek, Symbol) ----------------------
SYMBOL = {
    "R": ("Device", "R"), "C": ("Device", "C"), "L": ("Device", "L"),
    "D": ("Device", "D_Schottky"), "LED": ("Device", "LED"), "F": ("Device", "Polyfuse"),
    "Q": ("Transistor_FET", "BSS138"),  # gleiches Pinout wie AO3400A (G, S, D)
    "H": ("Mechanical", "MountingHole"),
    "J1": ("Connector", "Barrel_Jack_Switch"),
    "J3": ("Connector", "Screw_Terminal_01x02"), "J4": ("Connector", "Screw_Terminal_01x02"),
    "J5": ("Connector", "Screw_Terminal_01x03"), "J6": ("Connector", "Screw_Terminal_01x02"),
    "J7": ("Connector_Generic", "Conn_01x04"),
    "U2": ("Regulator_Linear", "L7805"),  # 78xx-Pinout, bestueckt ist das Schaltregler-Modul K7805
    # XIAO ESP32C3 auf zwei Buchsenleisten: je ein eigenes Symbol mit den XIAO-Pinnamen, siehe unten
    "J8": ("GastroGarden", "XIAO_ESP32C3_links"), "J9": ("GastroGarden", "XIAO_ESP32C3_rechts"),
}

# Platzierung in mm (A3 quer, 420 x 297) und Gruppen-Ueberschriften
PLACE = {
    # Versorgung
    "J1": (30, 50), "F1": (80, 45), "D1": (120, 38), "C1": (150, 55), "U2": (180, 55), "C4": (225, 55),
    "D3": (250, 48),
    # XIAO ESP32C3 mit Status-LED
    "J8": (290, 80), "J9": (335, 80), "R4": (300, 120), "R3": (320, 120), "LED1": (315, 140),
    # Ausgaenge
    "R6": (40, 200), "R7": (55, 210), "Q1": (75, 200), "J3": (100, 185),
    "R8": (40, 255), "R9": (55, 265), "Q2": (75, 255), "D4": (95, 250), "J4": (115, 240),
    # Sensoren
    "R10": (210, 200), "J5": (235, 205), "R11": (270, 200), "C9": (285, 215), "J6": (305, 205),
    "R12": (340, 200), "R13": (355, 200), "J7": (380, 210),
    # Befestigung
    "H1": (180, 265), "H2": (195, 265), "H3": (210, 265), "H4": (225, 265),
}
# Lage von Referenz und Wert relativ zum Symbol (dx, dy) fuer grosse Symbole; sonst rechts daneben
PROP_AT = {"J8": ((-5.08, -12.7), (-10.16, 12.7)), "J9": ((-5.08, -12.7), (-10.16, 12.7)),
           "U2": ((-7.62, -7.62), (-7.62, 7.62))}
HEADINGS = [
    ("Versorgung: 12 V (DC-Buchse), Verpolschutz, 5-V-Regler im 78xx-Format fuer den XIAO", 20, 22),
    ("Seeed Studio XIAO ESP32C3, aufgesteckt (USB-C am XIAO)", 260, 40),
    ("Ausgänge: LED-Leiste (GPIO7) und Reserve (GPIO10), Low-Side-MOSFETs", 20, 178),
    ("Sensoren: DS18B20 (1-Wire), Schwimmer, Qwiic (I²C)", 200, 185),
    ("Befestigung", 175, 252),
]

# XIAO-Pins je Buchsenleiste, Pin 1 neben USB-C (Draufsicht, USB-C oben)
XIAO_PINS = {
    "XIAO_ESP32C3_links": ["D0/GPIO2", "D1/GPIO3", "D2/GPIO4", "D3/GPIO5", "D4/GPIO6", "D5/GPIO7", "D6/GPIO21"],
    "XIAO_ESP32C3_rechts": ["5V", "GND", "3V3", "D10/GPIO10", "D9/GPIO9", "D8/GPIO8", "D7/GPIO20"],
}


def xiao_symbol(name):
    """Halbes XIAO als Rechteck: links-Leiste mit Pins nach links, rechts-Leiste mit Pins nach rechts."""
    names = XIAO_PINS[name]
    top, w = 2.54 * 4, 17.78
    left = name.endswith("links")
    pins = []
    for i, pn in enumerate(names):
        y = top - 2.54 * (i + 1)
        typ = "power_in" if pn in ("5V", "GND") else "power_out" if pn == "3V3" else "bidirectional"
        x, ang = ((-w / 2 - 2.54, 0) if left else (w / 2 + 2.54, 180))
        pins.append(f'      (pin {typ} line (at {x:.2f} {y:.2f} {ang}) (length 2.54)\n'
                    f'        (name "{pn}" (effects (font (size 1.27 1.27))))\n'
                    f'        (number "{i + 1}" (effects (font (size 1.27 1.27)))))')
    return (f'(symbol "GastroGarden:{name}" (in_bom yes) (on_board yes)\n'
            f'  (property "Reference" "J" (at 0 {top + 2.54:.2f} 0) (effects (font (size 1.27 1.27))))\n'
            f'  (property "Value" "{name}" (at 0 {-top - 2.54:.2f} 0) (effects (font (size 1.27 1.27))))\n'
            f'  (property "Footprint" "Connector_PinSocket_2.54mm:PinSocket_1x07_P2.54mm_Vertical" (at 0 0 0)'
            f' (effects (font (size 1.27 1.27)) hide))\n'
            f'  (symbol "{name}_0_1"\n'
            f'    (rectangle (start {-w / 2:.2f} {top:.2f}) (end {w / 2:.2f} {-top:.2f}) (stroke (width 0.254) (type default))'
            f' (fill (type background))))\n'
            f'  (symbol "{name}_1_1"\n' + "\n".join(pins) + "))")


def extract(lib, name):
    """Liest ein Symbol roh aus einer .kicad_sym-Datei (Klammern zaehlen)."""
    text = open(os.path.join(SYM_DIR, lib + ".kicad_sym")).read()
    m = re.search(r'\n  \(symbol "' + re.escape(name) + r'"', text)
    if not m:
        raise SystemExit(f"Symbol fehlt: {lib}:{name}")
    i, depth = m.start() + 3, 0
    for j in range(i, len(text)):
        if text[j] == "(":
            depth += 1
        elif text[j] == ")":
            depth -= 1
            if depth == 0:
                raw = text[i:j + 1]
                break
    if "(extends" in raw.split("\n", 1)[0]:
        raise SystemExit(f"abgeleitetes Symbol nicht unterstuetzt: {name}")
    return raw.replace(f'(symbol "{name}"', f'(symbol "{lib}:{name}"', 1)


def pins_of(raw):
    """Pins (Nummer -> (x, y, Winkel)) aus Einheit 1 bzw. 0, Darstellung 1."""
    pins = {}
    for sub in re.finditer(r'\(symbol "[^"]*_(\d+)_(\d+)"', raw):
        unit, style = sub.group(1), sub.group(2)
        if style != "1" or unit not in ("0", "1"):
            continue
        start, depth = sub.start(), 0
        for j in range(start, len(raw)):
            depth += raw[j] == "("
            depth -= raw[j] == ")"
            if depth == 0:
                block = raw[start:j]
                break
        for p in re.finditer(r'\(pin \w+ \w+\s*\(at ([-\d.]+) ([-\d.]+) (\d+)\).*?\(number "([^"]+)"', block, re.S):
            pins[p.group(4)] = (float(p.group(1)), float(p.group(2)), int(p.group(3)))
    return pins


def symbol_for(ref):
    if ref in SYMBOL:
        return SYMBOL[ref]
    return SYMBOL[re.match(r"[A-Z]+", ref).group(0)]


def snap(v):
    return round(v / 1.27) * 1.27


def main():
    root = uid("root")
    libs, pins = {}, {}
    for ref in PARTS:
        lib, name = symbol_for(ref)
        key = f"{lib}:{name}"
        if key not in libs:
            libs[key] = xiao_symbol(name) if lib == "GastroGarden" else extract(lib, name)
            pins[key] = pins_of(libs[key])

    out = [f'(kicad_sch (version 20230121) (generator build_schematic_py)\n',
           f'  (uuid {root})\n  (paper "A3")\n',
           '  (title_block (title "GastroGarden Steuerplatine") (date "2026-12-02") (rev "0.2")\n'
           '    (comment 1 "Erzeugt aus netlist.py mit build_schematic.py, nicht von Hand bearbeiten")\n'
           '    (comment 2 "Verbindungen ueber gleichnamige Netz-Labels"))\n',
           "  (lib_symbols\n" + "\n".join(libs.values()) + "\n  )\n"]

    for text, x, y in HEADINGS:
        out.append(f'  (text "{text}" (at {x} {y} 0) (effects (font (size 2.54 2.54) (thickness 0.4) bold)'
                   f' (justify left bottom)) (uuid {uid("h", text)}))\n')

    for ref, (val, fpid, lcsc, padnets) in PARTS.items():
        lib, name = symbol_for(ref)
        key = f"{lib}:{name}"
        x0, y0 = (snap(v) for v in PLACE[ref])
        u = uid("sym", ref)
        props = [("Reference", ref, -1), ("Value", val, 1), ("Footprint", fpid, None), ("LCSC", lcsc, None)]
        prop_txt = ""
        for i, (k, v, dy) in enumerate(props):
            hide = "" if dy is not None else " hide"
            xx, yy = x0 + 3.81, y0 + (dy * 5.08 if dy else 0)
            if ref in PROP_AT and i < 2:
                xx, yy = x0 + PROP_AT[ref][i][0], y0 + PROP_AT[ref][i][1]
            prop_txt += (f'    (property "{k}" "{v}" (at {xx:.2f} {yy:.2f} 0)'
                         f' (effects (font (size 1.27 1.27)) (justify left){hide}))\n')
        pin_uuid = "".join(f'    (pin "{n}" (uuid {uid("pin", ref, n)}))\n' for n in pins[key])
        out.append(f'  (symbol (lib_id "{key}") (at {x0:.2f} {y0:.2f} 0) (unit 1)\n'
                   f'    (in_bom yes) (on_board yes) (dnp no) (uuid {u})\n{prop_txt}{pin_uuid}'
                   f'    (instances (project "gastrogarden" (path "/{root}" (reference "{ref}") (unit 1)))))\n')

        for num, (px, py, ang) in pins[key].items():
            ex, ey = x0 + px, y0 - py  # Pin-Anschlusspunkt im Schaltplan (y nach unten)
            dx, dy = -math.cos(math.radians(ang)), math.sin(math.radians(ang))
            net = padnets.get(num)
            if ref.startswith("H"):
                continue
            if net is None:
                out.append(f'  (no_connect (at {ex:.2f} {ey:.2f}) (uuid {uid("nc", ref, num)}))\n')
                continue
            lx, ly = ex + dx * 2.54, ey + dy * 2.54
            out.append(f'  (wire (pts (xy {ex:.2f} {ey:.2f}) (xy {lx:.2f} {ly:.2f})) (stroke (width 0) (type default))'
                       f' (uuid {uid("w", ref, num)}))\n')
            la = {(-1, 0): 180, (1, 0): 0, (0, -1): 90, (0, 1): 270}[(round(dx), round(dy))]
            just = "right" if la in (180, 270) else "left"
            out.append(f'  (label "{net}" (at {lx:.2f} {ly:.2f} {la}) (fields_autoplaced)'
                       f' (effects (font (size 1.27 1.27)) (justify {just} bottom)) (uuid {uid("l", ref, num)}))\n')

    out.append(f'  (sheet_instances (path "/" (page "1")))\n)\n')
    with open(OUT, "w") as f:
        f.write("".join(out))
    print("gespeichert:", OUT)


if __name__ == "__main__":
    main()
