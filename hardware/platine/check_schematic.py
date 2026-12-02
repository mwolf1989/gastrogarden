"""Prueft, ob Schaltplan und netlist.py (also auch die Platine) dieselben Verbindungen haben.

Exportiert die Netzliste aus gastrogarden.kicad_sch mit kicad-cli und vergleicht Netz fuer Netz.
Aufruf: python3 check_schematic.py   (Rueckgabewert 0 = identisch)
"""
import os
import re
import subprocess
import sys
import tempfile

sys.path.insert(0, os.path.dirname(__file__))
from netlist import PARTS  # noqa: E402

HERE = os.path.dirname(os.path.abspath(__file__))


def main():
    with tempfile.TemporaryDirectory() as d:
        net = os.path.join(d, "gg.net")
        subprocess.run(["kicad-cli", "sch", "export", "netlist", "-o", net,
                        os.path.join(HERE, "gastrogarden.kicad_sch")], check=True, capture_output=True)
        text = open(net).read()
    sch = {}
    for m in re.finditer(r'\(net \(code "\d+"\) \(name "([^"]*)"\)(.*?)\)\s*(?=\(net |\)\s*\)\s*$)', text, re.S):
        name = m.group(1).lstrip("/")
        nodes = {(r, p) for r, p in re.findall(r'\(node \(ref "([^"]+)"\) \(pin "([^"]+)"', m.group(2))}
        if name.startswith("unconnected-") or name.startswith("Net-("):
            continue
        sch[name] = nodes
    ref = {}
    for r, (_, _, _, pads) in PARTS.items():
        for p, n in pads.items():
            ref.setdefault(n, set()).add((r, p))
    ok = True
    for n in sorted(set(sch) | set(ref)):
        a, b = sch.get(n, set()), ref.get(n, set())
        if a != b:
            ok = False
            print(f"{n}: nur im Schaltplan {sorted(a - b)}, nur in netlist.py {sorted(b - a)}")
    print("Schaltplan und netlist.py stimmen ueberein" if ok else "Abweichungen gefunden")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
