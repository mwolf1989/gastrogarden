"""Exportiert DSN, routet mit Freerouting, importiert SES, fuellt Flaechen, prueft DRC.

Aufruf: /usr/bin/python3 route.py /pfad/zu/freerouting-1.9.0.jar
"""
import os
import re
import subprocess
import sys

import pcbnew

sys.path.insert(0, os.path.dirname(__file__))
from netlist import POWER_NETS  # noqa: E402

HERE = os.path.dirname(os.path.abspath(__file__))
PCB = os.path.join(HERE, "gastrogarden.kicad_pcb")
DSN = "/tmp/gastrogarden.dsn"
SES = "/tmp/gastrogarden.ses"


def add_power_class(dsn_text):
    """Leistungsnetze bekommen eine eigene Klasse mit 0,6 mm Leiterbahnbreite."""
    # GND nicht als Flaeche behandeln: Freerouting verlegt auch GND, damit kein Pad
    # auf einer abgeschnittenen Kupferinsel landet. Die Flaechen kommen danach dazu.
    dsn_text = re.sub(r"\(plane GND \(polygon[^)]*\)\)\s*", "", dsn_text)
    power = POWER_NETS - {"GND"}
    i = dsn_text.index("(class kicad_default")
    j = dsn_text.index("(circuit", i)
    tokens = dsn_text[i + len("(class kicad_default"):j].split()
    keep = [t for t in tokens if t.strip('"') not in power and t != '""']
    pw = [t for t in tokens if t.strip('"') in power]
    default = "(class kicad_default " + " ".join(keep) + "\n      "
    cls = ("(class Power " + " ".join(pw) + "\n      (circuit (use_via Via[0-1]_600:300_um))\n"
           "      (rule (width 600) (clearance 150))\n    )\n    ")
    return dsn_text[:i] + cls + default + dsn_text[j:]


def parse_sexpr(text):
    tokens = re.findall(r'\(|\)|"[^"]*"|[^\s()]+', text)
    stack = [[]]
    for t in tokens:
        if t == "(":
            stack.append([])
        elif t == ")":
            done = stack.pop()
            stack[-1].append(done)
        else:
            stack[-1].append(t.strip('"'))
    return stack[0][0]


def find_all(node, key):
    for child in node:
        if isinstance(child, list) and child and child[0] == key:
            yield child


def import_ses(board, path):
    """Uebernimmt Leiterbahnen und Vias aus der Freerouting-Sitzung (pcbnew.ImportSpecctraSES
    funktioniert in KiCad 7 nur innerhalb des Editors)."""
    ses = parse_sexpr(open(path).read())
    routes = next(find_all(ses, "routes"))
    res = next(find_all(routes, "resolution"))
    scale = {"um": 1000, "mm": 1000000}[res[1]] / int(res[2])  # -> nm
    layers = {"F.Cu": pcbnew.F_Cu, "B.Cu": pcbnew.B_Cu}
    to_pt = lambda x, y: pcbnew.VECTOR2I(int(float(x) * scale), int(-float(y) * scale))  # noqa: E731
    count = 0
    for net in find_all(next(find_all(routes, "network_out")), "net"):
        ni = board.FindNet(net[1])
        for wire in find_all(net, "wire"):
            for path in find_all(wire, "path"):
                layer, width, coords = path[1], float(path[2]), path[3:]
                pts = [to_pt(coords[i], coords[i + 1]) for i in range(0, len(coords), 2)]
                for a, b in zip(pts, pts[1:]):
                    t = pcbnew.PCB_TRACK(board)
                    t.SetStart(a)
                    t.SetEnd(b)
                    t.SetWidth(int(width * scale))
                    t.SetLayer(layers[layer])
                    t.SetNet(ni)
                    board.Add(t)
                    count += 1
        for via in find_all(net, "via"):
            v = pcbnew.PCB_VIA(board)
            v.SetPosition(to_pt(via[2], via[3]))
            v.SetWidth(pcbnew.FromMM(0.6))
            v.SetDrill(pcbnew.FromMM(0.3))
            v.SetLayerPair(pcbnew.F_Cu, pcbnew.B_Cu)
            v.SetNet(ni)
            board.Add(v)
    return count


def add_stitching(board, pitch=2.5, margin=1.2):
    """Setzt GND-Vias im Raster ueberall dort, wo sie niemandem im Weg sind,
    damit die GND-Flaechen oben und unten zusammenhaengen."""
    mm = pcbnew.FromMM
    gnd = board.FindNet("GND")
    keep = mm(0.3 + 0.4)  # Via-Radius 0,3 + Abstand 0,4
    obstacles = []
    for fp in board.GetFootprints():
        for pad in fp.Pads():
            if pad.GetNetname() != "GND" or pad.HasHole():
                for layer in (pcbnew.F_Cu, pcbnew.B_Cu):
                    if pad.IsOnLayer(layer):
                        obstacles.append(pad.GetEffectiveShape(layer))
        cy = fp.GetCourtyard(pcbnew.F_CrtYd)
    for t in board.GetTracks():
        if t.GetNetname() != "GND" or t.Type() == pcbnew.PCB_VIA_T:
            obstacles.append(t.GetEffectiveShape())
    holes = [fp for fp in board.GetFootprints() if fp.GetReference().startswith("H")]
    bb = board.GetBoardEdgesBoundingBox()
    n = 0
    y = bb.GetTop() + mm(margin)
    while y < bb.GetBottom() - mm(margin):
        x = bb.GetLeft() + mm(margin)
        while x < bb.GetRight() - mm(margin):
            p = pcbnew.VECTOR2I(int(x), int(y))
            ok = all(not o.Collide(p, keep) for o in obstacles)
            ok = ok and all((h.GetPosition() - p).EuclideanNorm() > mm(3.8) for h in holes)
            if ok:
                v = pcbnew.PCB_VIA(board)
                v.SetPosition(p)
                v.SetWidth(mm(0.6))
                v.SetDrill(mm(0.3))
                v.SetLayerPair(pcbnew.F_Cu, pcbnew.B_Cu)
                v.SetNet(gnd)
                board.Add(v)
                obstacles.append(v.GetEffectiveShape())
                n += 1
            x += mm(pitch)
        y += mm(pitch)
    return n


def stitch_islands(board):
    """Setzt in jede GND-Insel ohne Durchkontaktierung einen Via (feines Raster)."""
    mm = pcbnew.FromMM
    gnd = board.FindNet("GND")
    vias = [t.GetPosition() for t in board.GetTracks() if t.Type() == pcbnew.PCB_VIA_T and t.GetNetname() == "GND"]
    vias += [p.GetPosition() for fp in board.GetFootprints() for p in fp.Pads()
             if p.GetNetname() == "GND" and p.HasHole()]
    obstacles = []
    for fp in board.GetFootprints():
        for pad in fp.Pads():
            if pad.GetNetname() != "GND" or pad.HasHole():
                for layer in (pcbnew.F_Cu, pcbnew.B_Cu):
                    if pad.IsOnLayer(layer):
                        obstacles.append(pad.GetEffectiveShape(layer))
    for t in board.GetTracks():
        if t.GetNetname() != "GND" or t.Type() == pcbnew.PCB_VIA_T:
            obstacles.append(t.GetEffectiveShape())
    keep = mm(0.3 + 0.4)
    added = 0
    for z in board.Zones():
        if z.GetIsRuleArea():
            continue
        for layer in (z.GetLayer(),):
            polys = z.GetFilledPolysList(layer)
            for i in range(polys.OutlineCount()):
                if any(polys.Contains(v, i) for v in vias):
                    continue
                bb = polys.Outline(i).BBox()
                done = False
                y = bb.GetTop()
                while y <= bb.GetBottom() and not done:
                    x = bb.GetLeft()
                    while x <= bb.GetRight() and not done:
                        p = pcbnew.VECTOR2I(int(x), int(y))
                        if polys.Contains(p, i) and all(not o.Collide(p, keep) for o in obstacles):
                            v = pcbnew.PCB_VIA(board)
                            v.SetPosition(p)
                            v.SetWidth(mm(0.6))
                            v.SetDrill(mm(0.3))
                            v.SetLayerPair(pcbnew.F_Cu, pcbnew.B_Cu)
                            v.SetNet(gnd)
                            board.Add(v)
                            obstacles.append(v.GetEffectiveShape())
                            vias.append(p)
                            added += 1
                            done = True
                        x += mm(0.2)
                    y += mm(0.2)
    return added


def unconnected(board):
    board.BuildConnectivity()
    return board.GetConnectivity().GetUnconnectedCount(False)


def route_once(jar, out, passes=100):
    board = pcbnew.LoadBoard(PCB)
    for t in list(board.GetTracks()):
        if not t.IsLocked():
            board.Remove(t)
    if not pcbnew.ExportSpecctraDSN(board, DSN):
        raise SystemExit("DSN-Export fehlgeschlagen")
    with open(DSN) as f:
        txt = f.read()
    with open(DSN, "w") as f:
        f.write(add_power_class(txt))
    subprocess.run(["xvfb-run", "-a", "java", "-jar", jar, "-de", DSN, "-do", SES,
                    "-mp", str(passes), "-dct", "0", "-da"], check=True, timeout=900, cwd="/tmp",
                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    import_ses(board, SES)
    pcbnew.ZONE_FILLER(board).Fill(board.Zones())
    add_stitching(board)
    pcbnew.ZONE_FILLER(board).Fill(board.Zones())
    stitch_islands(board)
    pcbnew.ZONE_FILLER(board).Fill(board.Zones())
    board.Save(out)
    print("UNCONNECTED", unconnected(board))


def main(jar):
    """Routet mehrmals (Freerouting ist nicht deterministisch) und behaelt das beste Ergebnis.
    Jeder Versuch laeuft in einem eigenen Prozess."""
    import shutil
    tries = int(os.environ.get("ROUTE_TRIES", "6"))
    best = None
    for i in range(tries):
        out = f"/tmp/gg_try{i}.kicad_pcb"
        r = subprocess.run([sys.executable, __file__, jar, "--once", out], capture_output=True, text=True)
        m = re.search(r"UNCONNECTED (\d+)", r.stdout)
        if not m:
            print(f"Versuch {i + 1} fehlgeschlagen:", r.stderr[-500:])
            continue
        n = int(m.group(1))
        print(f"Versuch {i + 1}: {n} offene Verbindungen", flush=True)
        if best is None or n < best[0]:
            best = (n, out)
        if n == 0:
            break
    shutil.copy(best[1], PCB)
    board = pcbnew.LoadBoard(PCB)
    pcbnew.WriteDRCReport(board, os.path.join(HERE, "drc.rpt"), pcbnew.EDA_UNITS_MILLIMETRES, True)
    print("fertig, offene Verbindungen:", best[0], "- DRC-Bericht: drc.rpt")


if __name__ == "__main__":
    if len(sys.argv) > 3 and sys.argv[2] == "--once":
        route_once(sys.argv[1], sys.argv[3])
    else:
        main(sys.argv[1])
