"""Baut gastrogarden.kicad_pcb aus netlist.py (KiCad 7 Python, /usr/bin/python3).

Schritte: Bauteile platzieren und Netze zuweisen, Umriss und GND-Flaechen anlegen,
DSN exportieren. Geroutet wird danach mit Freerouting (siehe README.md).
"""
import os
import sys

import pcbnew

sys.path.insert(0, os.path.dirname(__file__))
from netlist import PARTS, POWER_NETS  # noqa: E402

FP_DIR = os.environ.get("KICAD_FP_DIR", "/usr/share/kicad/footprints")
OUT = os.path.join(os.path.dirname(__file__), "gastrogarden.kicad_pcb")

X0, Y0, W, H = 100.0, 100.0, 66.0, 40.0  # Platine 66 x 40 mm

# XIAO ESP32C3 liegt quer an der linken Kante, USB-C zeigt nach links (wie vorher die USB-C-Buchse).
# XIAO-Platine 21 x 17,5 mm; erster Pin ca. 2,9 mm vom USB-Ende, Reihenabstand 15,24 mm.
# Obere Reihe so weit unten, dass die Buchsenleiste den Schraubenkopf an H1 nicht beruehrt.
XIAO_PIN1_X, XIAO_ROW_TOP, XIAO_W, XIAO_L = 2.9, 8.8, 17.5, 21.0
XIAO_ROW_BOT = XIAO_ROW_TOP + 15.24

# ref: (x, y, Drehung in Grad) relativ zur oberen linken Ecke
PLACE = {
    # Buchsenleisten fuer den XIAO: J9 oben (5V, GND, 3V3, D10, D9, D8, D7), J8 unten (D0..D6), Pin 1 links
    "J9": (XIAO_PIN1_X, XIAO_ROW_TOP, 90),
    "J8": (XIAO_PIN1_X, XIAO_ROW_BOT, 90),
    "J1": (12.0, 27.9, 90),    # DC-Buchse an der Unterkante, Oeffnung nach unten (ragt ca. 2 mm ueber)
    "F1": (21.5, 26.5, 90),
    "D1": (25.0, 27.0, 90),
    "U2": (29.0, 5.5, 0),      # 78xx-Platz, Modul steht 10 mm hoch
    "C1": (27.5, 10.0, 0),
    "C4": (35.0, 10.0, 0),
    "D3": (39.5, 10.0, 0),
    "R6": (35.5, 16.5, 0),
    "R7": (35.5, 18.5, 0),
    "Q1": (35.5, 21.5, 0),
    "R8": (41.0, 16.5, 0),
    "R9": (41.0, 18.5, 0),
    "Q2": (41.0, 21.5, 0),
    "D4": (46.0, 20.0, 90),
    "LED1": (36.0, 25.5, 0),
    "R3": (36.0, 27.3, 0),
    "R4": (40.0, 25.5, 0),
    "R12": (44.0, 25.5, 0),
    "R13": (44.0, 27.3, 0),
    "R10": (50.0, 17.5, 90),
    "R11": (52.0, 17.5, 90),
    "C9": (52.0, 21.5, 90),
    "J3": (21.2, 35.2, 0),     # LED 12 V
    "J4": (31.2, 35.2, 0),     # Reserve-Ausgang
    "J6": (41.2, 35.2, 0),     # Schwimmer
    "J7": (51.5, 36.5, 0),     # Qwiic
    "J5": (61.2, 27.0, 90),    # DS18B20, Kabel zur rechten Kante
    "H1": (3.5, 3.5, 0),
    "H2": (62.5, 3.5, 0),
    "H3": (3.5, 36.5, 0),
    "H4": (62.5, 36.5, 0),
}

MM = pcbnew.FromMM


def pt(x, y):
    return pcbnew.VECTOR2I(MM(X0 + x), MM(Y0 + y))


def main():
    board = pcbnew.BOARD()
    ds = board.GetDesignSettings()
    ds.SetCopperLayerCount(2)
    ds.SetAuxOrigin(pt(0, H))  # Bezugspunkt fuer die Bestueckungsliste: Ecke unten links

    nets = {}
    for _, (_, _, _, pads) in PARTS.items():
        for n in pads.values():
            if n not in nets:
                ni = pcbnew.NETINFO_ITEM(board, n)
                board.Add(ni)
                nets[n] = ni
    ns = ds.m_NetSettings
    default = ns.m_DefaultNetClass
    default.SetTrackWidth(MM(0.25))
    default.SetClearance(MM(0.15))  # JLCPCB-Standard erlaubt 0,127 mm
    default.SetViaDiameter(MM(0.6))
    default.SetViaDrill(MM(0.3))
    for ref, (val, fpid, lcsc, pads) in PARTS.items():
        lib, name = fpid.split(":")
        fp = pcbnew.FootprintLoad(os.path.join(FP_DIR, lib + ".pretty"), name)
        if fp is None:
            raise SystemExit(f"Footprint fehlt: {fpid}")
        fp.SetReference(ref)
        fp.SetValue(val)
        fp.SetFPIDAsString(fpid)
        if lcsc:
            fp.SetProperty("LCSC", lcsc)
        x, y, rot = PLACE[ref]
        fp.SetPosition(pt(x, y))
        fp.SetOrientationDegrees(rot)
        fp.Reference().SetTextSize(pcbnew.VECTOR2I(MM(0.8), MM(0.8)))
        fp.Reference().SetTextThickness(MM(0.12))
        for pad in fp.Pads():
            n = pads.get(pad.GetNumber())
            if n:
                pad.SetNet(nets[n])
        board.Add(fp)

    # Umriss
    corners = [(0, 0), (W, 0), (W, H), (0, H)]
    for i in range(4):
        seg = pcbnew.PCB_SHAPE(board)
        seg.SetShape(pcbnew.SHAPE_T_SEGMENT)
        seg.SetLayer(pcbnew.Edge_Cuts)
        seg.SetWidth(MM(0.1))
        seg.SetStart(pt(*corners[i]))
        seg.SetEnd(pt(*corners[(i + 1) % 4]))
        board.Add(seg)

    # GND-Flaechen oben und unten
    for layer in (pcbnew.F_Cu, pcbnew.B_Cu):
        z = pcbnew.ZONE(board)
        z.SetLayer(layer)
        z.SetNet(nets["GND"])
        z.SetLocalClearance(MM(0.3))
        z.SetMinThickness(MM(0.25))
        z.SetPadConnection(pcbnew.ZONE_CONNECTION_FULL)
        o = z.Outline()
        o.NewOutline()
        for (x, y) in corners:
            o.Append(MM(X0 + x), MM(Y0 + y))
        board.Add(z)

    # Bestueckungsdruck: Umriss des aufgesteckten XIAO und Hinweis zur Steckrichtung
    yc = (XIAO_ROW_TOP + XIAO_ROW_BOT) / 2
    yt, yb, xr = yc - XIAO_W / 2, yc + XIAO_W / 2, XIAO_L
    for (x1, y1), (x2, y2) in [((0.3, yt), (xr, yt)), ((xr, yt), (xr, yb)), ((xr, yb), (0.3, yb))]:
        seg = pcbnew.PCB_SHAPE(board)
        seg.SetShape(pcbnew.SHAPE_T_SEGMENT)
        seg.SetLayer(pcbnew.F_SilkS)
        seg.SetWidth(MM(0.15))
        seg.SetStart(pt(x1, y1))
        seg.SetEnd(pt(x2, y2))
        board.Add(seg)
    for text, y in (("XIAO ESP32C3", yc - 1.0), ("<- USB-C", yc + 1.0)):
        t = pcbnew.PCB_TEXT(board)
        t.SetText(text)
        t.SetLayer(pcbnew.F_SilkS)
        t.SetTextSize(pcbnew.VECTOR2I(MM(1.0), MM(1.0)))
        t.SetTextThickness(MM(0.15))
        t.SetPosition(pt(xr / 2 + 1.5, y))
        board.Add(t)

    board.Save(OUT)
    print("gespeichert:", OUT)


if __name__ == "__main__":
    main()
