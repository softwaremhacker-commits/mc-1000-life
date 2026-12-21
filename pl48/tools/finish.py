#!/usr/bin/env python3
"""DRC + connectivity report, Gerbers/drill, board render SVG/PNG."""
import os, re, subprocess, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import pcbnew

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PCB = os.path.join(ROOT, "pl48.kicad_pcb")

def drc():
    board = pcbnew.LoadBoard(PCB)
    pcbnew.ZONE_FILLER(board).Fill(board.Zones())
    # remove GND stitching vias that landed in a removed pour island
    # (not touching filled copper on either face)
    islands = []
    for z in board.Zones():
        if z.GetNetname() != "GND":
            continue
        lay = z.GetLayer()
        polys = z.GetFilledPolysList(lay)
        for i in range(polys.OutlineCount()):
            chain = polys.Outline(i)
            pts = [(pcbnew.ToMM(chain.CPoint(k).x),
                    pcbnew.ToMM(chain.CPoint(k).y))
                   for k in range(chain.PointCount())]
            if len(pts) >= 3:
                xs = [q[0] for q in pts]; ys = [q[1] for q in pts]
                islands.append((lay, pts, (min(xs), min(ys), max(xs), max(ys))))
    def in_island(lay, x, y):
        for (l, pts, bb) in islands:
            if l != lay or not (bb[0] <= x <= bb[2] and bb[1] <= y <= bb[3]):
                continue
            c = False
            for i in range(len(pts)):
                x1, y1 = pts[i]; x2, y2 = pts[(i + 1) % len(pts)]
                if (y1 > y) != (y2 > y) and x < (x2-x1)*(y-y1)/(y2-y1)+x1:
                    c = not c
            if c:
                return True
        return False
    removed = 0
    for t in list(board.GetTracks()):
        if t.GetClass() == "PCB_VIA" and t.GetNetname() == "GND":
            pos = t.GetPosition()
            x, y = pcbnew.ToMM(pos.x), pcbnew.ToMM(pos.y)
            # keep vias with a track endpoint on them (stub/PCS-style)
            has_track = any(
                u.GetClass() == "PCB_TRACK" and u.GetNetname() == "GND" and
                min(abs(pcbnew.ToMM(u.GetStart().x)-x)+abs(pcbnew.ToMM(u.GetStart().y)-y),
                    abs(pcbnew.ToMM(u.GetEnd().x)-x)+abs(pcbnew.ToMM(u.GetEnd().y)-y)) < 0.01
                for u in board.GetTracks())
            if not has_track and not (in_island(pcbnew.F_Cu, x, y) and
                                      in_island(pcbnew.B_Cu, x, y)):
                board.Remove(t); removed += 1
    print(f"dangling GND stitching vias removed: {removed}")
    if removed:
        pcbnew.ZONE_FILLER(board).Fill(board.Zones())
    board.Save(PCB)
    board.BuildConnectivity()
    conn = board.GetConnectivity()
    unconn = -1  # via kicad-cli drc report
    tracks = [t for t in board.GetTracks() if t.GetClass() == "PCB_TRACK"]
    vias = [t for t in board.GetTracks() if t.GetClass() == "PCB_VIA"]
    widths = sorted({round(pcbnew.ToMM(t.GetWidth()), 3) for t in tracks})
    via_sizes = sorted({(round(pcbnew.ToMM(v.GetWidth()), 3),
                         round(pcbnew.ToMM(v.GetDrill()), 3)) for v in vias})
    # unconnected nets detail
    nets_total = {}
    for fp in board.GetFootprints():
        for pad in fp.Pads():
            if pad.GetNetname():
                nets_total.setdefault(pad.GetNetname(), 0)
                nets_total[pad.GetNetname()] += 1
    # ratsnest: connectivity GetUnconnectedCount + list via ratsnest edges
    unconn_nets = {}
    try:
        for item in conn.GetRatsnestForBoard():
            pass
    except Exception:
        pass
    report = os.path.join(ROOT, "drc-report.txt")
    ok = False
    try:
        ok = pcbnew.WriteDRCReport(board, report, pcbnew.EDA_UNITS_MILLIMETRES, True)
    except Exception as e:
        print("WriteDRCReport failed:", e)
    print(f"tracks={len(tracks)} vias={len(vias)} widths={widths} via_sizes={via_sizes}")
    print(f"unconnected items={unconn} nets={len(nets_total)} drc_report_ok={ok}")
    if os.path.exists(report):
        txt = open(report).read()
        print(txt[:2000])
    counts = {}
    unconn_nets = []
    if os.path.exists(report):
        txt = open(report).read()
        for m in re.finditer(r"^\[([a-z_]+)\]", txt, re.M):
            counts[m.group(1)] = counts.get(m.group(1), 0) + 1
        for m in re.finditer(r"\[unconnected_items\][^@]*@[^:]*: [^\[]*\[([^\]]+)\]", txt):
            unconn_nets.append(m.group(1))
    print("DRC counts:", counts)
    print("unconnected nets:", sorted(set(unconn_nets)))
    with open(os.path.join(ROOT, "routing-report.txt"), "w") as f:
        f.write(f"tracks={len(tracks)} vias={len(vias)}\n")
        f.write(f"track widths mm: {widths}\nvia dia/drill mm: {via_sizes}\n")
        f.write(f"unconnected items (connectivity): {unconn}\n")
        f.write(f"nets with pads: {len(nets_total)}\n")
        f.write(f"DRC violation counts: {counts}\n")
        f.write(f"unconnected nets: {sorted(set(unconn_nets))}\n")
    return unconn

def gerbers():
    out = os.path.join(ROOT, "gerbers")
    os.makedirs(out, exist_ok=True)
    for fn in os.listdir(out):
        os.remove(os.path.join(out, fn))
    layers = "F.Cu,B.Cu,F.Mask,B.Mask,F.Paste,B.Paste,F.Silkscreen,B.Silkscreen,Edge.Cuts"
    subprocess.run(["kicad-cli", "pcb", "export", "gerbers", "--output", out,
                    "--layers", layers, PCB], check=True)
    subprocess.run(["kicad-cli", "pcb", "export", "drill", "--output", out + "/",
                    "--format", "excellon", "--excellon-units", "mm",
                    "--generate-map", "--map-format", "gerberx2", PCB], check=True)
    print("gerbers:", sorted(os.listdir(out)))

def render():
    svg = os.path.join(ROOT, "pl48-board.svg")
    subprocess.run(["kicad-cli", "pcb", "export", "svg", "--output", svg,
                    "--layers", "F.Cu,B.Cu,F.Silkscreen,Edge.Cuts",
                    "--page-size-mode", "2", PCB], check=True)
    # PNG via rsvg-convert or convert if available
    for cmd in (["rsvg-convert", "-w", "2200", svg, "-o",
                 os.path.join(ROOT, "pl48-board.png")],
                ["convert", "-density", "200", svg,
                 os.path.join(ROOT, "pl48-board.png")]):
        try:
            subprocess.run(cmd, check=True, capture_output=True)
            print("png via", cmd[0]); break
        except Exception as e:
            print("png failed", cmd[0], e)

if __name__ == "__main__":
    drc(); gerbers(); render()
