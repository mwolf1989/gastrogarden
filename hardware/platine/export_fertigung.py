"""Erzeugt die Bestelldateien fuer JLCPCB in fertigung/ (KiCad 7, /usr/bin/python3).

- Gerber und Bohrdaten (ueber kicad-cli)
- bom.csv   (Comment, Designator, Footprint, LCSC Part #)
- cpl.csv   (Designator, Mid X, Mid Y, Layer, Rotation)
Montageloecher werden nicht bestueckt und fehlen in BOM und CPL.
"""
import csv
import os
import shutil
import subprocess
import sys
from collections import OrderedDict

import pcbnew

sys.path.insert(0, os.path.dirname(__file__))
from netlist import PARTS  # noqa: E402

HERE = os.path.dirname(os.path.abspath(__file__))
PCB = os.path.join(HERE, "gastrogarden.kicad_pcb")
OUT = os.path.join(HERE, "fertigung")
GERBER = os.path.join(OUT, "gerber")


def main():
    shutil.rmtree(OUT, ignore_errors=True)
    os.makedirs(GERBER)
    layers = "F.Cu,B.Cu,F.Paste,B.Paste,F.Silkscreen,B.Silkscreen,F.Mask,B.Mask,Edge.Cuts"
    subprocess.run(["kicad-cli", "pcb", "export", "gerbers", "--layers", layers,
                    "--subtract-soldermask", "-o", GERBER + "/", PCB], check=True)
    subprocess.run(["kicad-cli", "pcb", "export", "drill", "--format", "excellon",
                    "--excellon-separate-th", "-o", GERBER + "/", PCB], check=True)
    shutil.make_archive(os.path.join(OUT, "gerber_jlcpcb"), "zip", GERBER)
    shutil.rmtree(GERBER)

    board = pcbnew.LoadBoard(PCB)
    origin = board.GetDesignSettings().GetAuxOrigin()
    bom = OrderedDict()
    with open(os.path.join(OUT, "cpl.csv"), "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["Designator", "Mid X", "Mid Y", "Layer", "Rotation"])
        for fp in sorted(board.GetFootprints(), key=lambda x: x.GetReference()):
            ref = fp.GetReference()
            if ref.startswith("H"):
                continue
            val, fpid, lcsc, _ = PARTS[ref]
            pos = fp.GetPosition()
            x = pcbnew.ToMM(pos.x - origin.x)
            y = -pcbnew.ToMM(pos.y - origin.y)
            layer = "Top" if fp.GetLayer() == pcbnew.F_Cu else "Bottom"
            w.writerow([ref, f"{x:.3f}mm", f"{y:.3f}mm", layer, f"{fp.GetOrientationDegrees():.0f}"])
            key = (val, fpid.split(":")[1], lcsc)
            bom.setdefault(key, []).append(ref)
    with open(os.path.join(OUT, "bom.csv"), "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["Comment", "Designator", "Footprint", "LCSC Part #"])
        for (val, fp, lcsc), refs in bom.items():
            w.writerow([val, ",".join(refs), fp, lcsc])
    print("Bestelldateien in", OUT)


if __name__ == "__main__":
    main()
