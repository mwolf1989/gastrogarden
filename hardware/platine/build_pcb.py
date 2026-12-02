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

# ref: (x, y, Drehung in Grad, Seite) relativ zur oberen linken Ecke
PLACE = {
    "U1": (40.0, 7.0, 0),      # Antenne ragt 6,2 mm ueber die Oberkante (Espressif-Empfehlung)
    "J2": (3.7, 13.0, 270),    # USB-C, Buchse zur linken Kante
    "J1": (14.0, 26.0, 0),     # DC-Buchse, Oeffnung zur linken Kante
    "R14": (13.5, 9.5, 0),
    "R15": (13.5, 11.5, 0),
    "D3": (12.0, 16.0, 0),
    "SW2": (12.0, 3.5, 0),
    "SW1": (21.0, 3.5, 0),
    "R1": (27.5, 2.0, 0),
    "C8": (27.5, 4.0, 0),
    "R2": (27.5, 6.0, 0),
    "R5": (27.5, 8.0, 0),
    "C6": (27.5, 10.0, 0),
    "C7": (27.5, 12.3, 0),
    "F1": (18.0, 19.5, 90),
    "D1": (18.0, 25.5, 90),
    "C2": (21.5, 22.0, 90),
    "C1": (21.5, 26.5, 90),
    "U2": (25.5, 21.0, 0),
    "C3": (25.5, 17.8, 0),
    "L1": (30.5, 21.0, 0),
    "C4": (30.5, 16.7, 0),
    "C5": (30.5, 25.2, 0),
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
    "J3": (20.0, 31.8, 0),     # LED 12 V
    "J4": (30.0, 31.8, 0),     # Reserve-Ausgang
    "J6": (40.0, 31.8, 0),     # Schwimmer
    "J7": (51.5, 36.5, 0),     # Qwiic
    "J5": (57.5, 27.0, 90),    # DS18B20, Kabel zur rechten Kante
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
            if ref == "U1" and pad.HasHole() and pad.GetDrillSize().x < MM(0.3):
                # Waermeleit-Vias im Modul-Pad auf JLCPCB-Standardbohrung 0,3 mm
                pad.SetDrillSize(pcbnew.VECTOR2I(MM(0.3), MM(0.3)))
                pad.SetSize(pcbnew.VECTOR2I(MM(0.5), MM(0.5)))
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

    # Feste Vorverlegung am USB-C: A- und B-Kontakte von D+ und D- zusammenfuehren
    # (Freerouting schafft das zwischen den 0,5-mm-Pads nicht). D+ ueber zwei Vias auf B.Cu.
    def track(net, layer, pts, w=0.15):
        for a, b in zip(pts, pts[1:]):
            t = pcbnew.PCB_TRACK(board)
            t.SetStart(pt(*a))
            t.SetEnd(pt(*b))
            t.SetWidth(MM(w))
            t.SetLayer(layer)
            t.SetNet(nets[net])
            t.SetLocked(True)
            board.Add(t)

    def via(net, x, y):
        v = pcbnew.PCB_VIA(board)
        v.SetPosition(pt(x, y))
        v.SetWidth(MM(0.6))
        v.SetDrill(MM(0.3))
        v.SetLayerPair(pcbnew.F_Cu, pcbnew.B_Cu)
        v.SetNet(nets[net])
        v.SetLocked(True)
        board.Add(v)

    usb = board.FindFootprintByReference("J2")
    pad = {p.GetNumber(): (pcbnew.ToMM(p.GetPosition().x) - X0, pcbnew.ToMM(p.GetPosition().y) - Y0)
           for p in usb.Pads()}
    xs = pad["A6"][0] + 0.55  # innerhalb des Pads starten
    yb7, ya6, ya7, yb6 = pad["B7"][1], pad["A6"][1], pad["A7"][1], pad["B6"][1]
    # D-: B7 nach oben auffaechern, A7 gerade, Verbindung senkrecht rechts davon
    track("USB_DN", pcbnew.F_Cu, [(xs, yb7), (xs + 0.6, yb7), (xs + 0.95, yb7 - 0.35), (xs + 2.3, yb7 - 0.35),
                                  (xs + 2.3, ya7), (xs, ya7)])
    track("USB_DN", pcbnew.F_Cu, [(xs + 2.3, ya7), (xs + 3.4, ya7)], w=0.25)
    via("USB_DN", xs + 3.4, ya7)
    # CC1 liegt ueber B7: Stichleitung aus dem Pad heraus, bevor D- auffaechert
    yc = pad["A5"][1]
    track("CC1", pcbnew.F_Cu, [(xs, yc), (xs + 0.45, yc), (xs + 0.8, yc - 0.5)])

    # D+: A6 und B6 je ueber einen Via, Verbindung auf B.Cu
    v1, v2 = (xs + 1.3, ya6 - 0.1), (xs + 0.8, yb6 + 0.3)
    track("USB_DP", pcbnew.F_Cu, [(xs, ya6), v1])
    track("USB_DP", pcbnew.F_Cu, [(xs, yb6), v2])
    via("USB_DP", *v1)
    via("USB_DP", *v2)
    track("USB_DP", pcbnew.B_Cu, [v1, v2], w=0.25)

    board.Save(OUT)
    print("gespeichert:", OUT)


if __name__ == "__main__":
    main()
