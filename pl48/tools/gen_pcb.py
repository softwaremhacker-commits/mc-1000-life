#!/usr/bin/env python3
"""Generate pl48.kicad_pcb: placement + A* routing + GND pours."""
import math, os, sys, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import pcbnew
import circuit
from router import Router, PITCH

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FPDIR = "/usr/share/kicad/footprints"
BW = float(os.environ.get("PL48_BW", 140.0))
BH = float(os.environ.get("PL48_BH", 105.0))
LAYERS = int(os.environ.get("PL48_LAYERS", 2))
SX, SY = BW / 190.0, BH / 140.0
MM = pcbnew.FromMM

# ref -> (x, y, rot) centre of pads bbox, unless in ORIGIN_MODE
PLACE = {
    "J2": (24, 10, 180), "J3": (72, 10, 180),
    "U30": (10, 50, 0), "U1": (28.5, 45, 0), "U8": (28, 78, 0),
    "U21": (60, 18, 90), "U22": (82, 18, 90), "U26": (98, 18, 90),
    "U31": (48, 28, 0), "U32": (48, 39, 0), "U12": (48, 50, 0),
    "U20": (48, 63, 0), "U33": (48, 75, 0), "U13": (48, 87, 0),
    "Y2": (14, 83, 0),
    "U2": (72, 28, 0), "U10": (72, 42, 0), "U14": (72, 56, 0),
    "U17": (72, 73, 0), "U24": (72, 87, 0),
    "U27": (96, 28, 0), "U28": (96, 42, 0), "U18": (96, 56, 0),
    "U25": (96, 70, 0), "U29": (96, 81, 0), "U9": (98, 91, 0),
    "U19": (129, 90, 0),
    "U3": (118, 20, 0), "U15": (118, 30, 0), "U23": (118, 40, 0),
    "U4": (118, 50, 0), "U5": (118, 63, 0), "U16": (118, 73, 0),
    "U6": (118, 83, 0), "U7": (118, 93, 0),
    "Q1": (129, 34, 0), "Q2": (129, 40, 0), "D2": (129, 46, 0),
    "D3": (129, 52, 0), "Q3": (115, 14, 0), "D4": (120, 14, 0),
    "F1": (99, 99, 0), "F2": (129, 28, 0),
    "TP1": (38, 89, 0), "TP2": (38, 93, 0), "TP3": (126, 96, 0),
    "TP4": (8, 85, 0), "TP5": (36, 20, 0), "TP6": (38, 24, 0),
    "U11": (129, 75, 0),
}
ORIGIN_MODE = {"J1": (38, 98, 90), "J4": (129, 18, -90)}
PASSIVE_XY = {
    "C1": (48, 16, 0), "C2": (38, 79, 90), "C3": (60, 87, 90),
    "C6": (122, 24, 90), "R1": (115, 99.5, 0), "R2": (122, 65, 90),
}
SX = SY = 1.0

def make_minidin_footprint(board):
    fp = pcbnew.FOOTPRINT(board)
    fp.SetFPID(pcbnew.LIB_ID("PL48", "MiniDIN6_Generico"))
    # pads: front row (2,1) y=-5.2, mid (4,3) y=-2.6, back (6,5) y=0; x=+-2.75
    pads = {1: (-2.75, -5.2), 2: (2.75, -5.2), 3: (-2.75, -2.6), 4: (2.75, -2.6),
            5: (-2.75, 0.0), 6: (2.75, 0.0)}
    for num, (x, y) in pads.items():
        pad = pcbnew.PAD(fp)
        pad.SetNumber(str(num)); pad.SetShape(pcbnew.PAD_SHAPE_CIRCLE)
        pad.SetAttribute(pcbnew.PAD_ATTRIB_PTH)
        pad.SetSize(pcbnew.VECTOR2I(MM(1.7), MM(1.7)))
        pad.SetDrillSize(pcbnew.VECTOR2I(MM(0.9), MM(0.9)))
        pad.SetPosition(pcbnew.VECTOR2I(MM(x), MM(y)))
        pad.SetPos0(pcbnew.VECTOR2I(MM(x), MM(y)))
        pad.SetLayerSet(pcbnew.LSET.AllCuMask())
        fp.Add(pad)
    for sx in (-5.5, 5.5):  # shield tabs
        pad = pcbnew.PAD(fp)
        pad.SetNumber("7"); pad.SetShape(pcbnew.PAD_SHAPE_OVAL)
        pad.SetAttribute(pcbnew.PAD_ATTRIB_PTH)
        pad.SetSize(pcbnew.VECTOR2I(MM(1.6), MM(2.8)))
        pad.SetDrillSize(pcbnew.VECTOR2I(MM(0.8), MM(2.2)))
        pad.SetPosition(pcbnew.VECTOR2I(MM(sx), MM(-2.6)))
        pad.SetPos0(pcbnew.VECTOR2I(MM(sx), MM(-2.6)))
        pad.SetLayerSet(pcbnew.LSET.AllCuMask())
        fp.Add(pad)
    # silkscreen body outline 13.5 wide, opening to -y
    for (x1, y1, x2, y2) in [(-6.75, -9.5, 6.75, -9.5), (6.75, -9.5, 6.75, 2.5),
                             (6.75, 2.5, -6.75, 2.5), (-6.75, 2.5, -6.75, -9.5)]:
        seg = pcbnew.FP_SHAPE(fp)
        seg.SetShape(pcbnew.SHAPE_T_SEGMENT)
        seg.SetStart(pcbnew.VECTOR2I(MM(x1), MM(y1)))
        seg.SetEnd(pcbnew.VECTOR2I(MM(x2), MM(y2)))
        seg.SetLayer(pcbnew.F_SilkS); seg.SetWidth(MM(0.15))
        fp.Add(seg)
    ref = fp.Reference(); ref.SetPosition(pcbnew.VECTOR2I(0, MM(4.5)))
    val = fp.Value(); val.SetPosition(pcbnew.VECTOR2I(0, MM(6.5)))
    return fp

def load_fp(board, footprint):
    lib, name = footprint.split(":", 1)
    if lib == "PL48":
        return make_minidin_footprint(board)
    fp = pcbnew.FootprintLoad(os.path.join(FPDIR, lib + ".pretty"), name)
    assert fp, footprint
    fp.SetFPID(pcbnew.LIB_ID(lib, name))
    return fp

def pads_bbox(fp):
    xs, ys = [], []
    for pad in fp.Pads():
        p = pad.GetPosition(); s = pad.GetSize()
        xs += [pcbnew.ToMM(p.x) - pcbnew.ToMM(s.x) / 2, pcbnew.ToMM(p.x) + pcbnew.ToMM(s.x) / 2]
        ys += [pcbnew.ToMM(p.y) - pcbnew.ToMM(s.y) / 2, pcbnew.ToMM(p.y) + pcbnew.ToMM(s.y) / 2]
    return min(xs), min(ys), max(xs), max(ys)

def place_fp(fp, x, y, rot, mode="center"):
    fp.SetOrientationDegrees(rot)
    fp.SetPosition(pcbnew.VECTOR2I(0, 0))
    if mode == "center":
        bb = pads_bbox(fp)
        cx, cy = (bb[0] + bb[2]) / 2, (bb[1] + bb[3]) / 2
        fp.SetPosition(pcbnew.VECTOR2I(MM(x - cx), MM(y - cy)))
    elif mode == "bboxcenter":
        bb = pads_bbox(fp)
        cx, cy = (bb[0] + bb[2]) / 2, (bb[1] + bb[3]) / 2
        fp.SetPosition(pcbnew.VECTOR2I(MM(x - cx), MM(y - cy)))
    else:  # origin
        fp.SetPosition(pcbnew.VECTOR2I(MM(x), MM(y)))

def main():
    board = pcbnew.BOARD()
    board.SetCopperLayerCount(LAYERS)
    ds = board.GetDesignSettings()
    ds.m_MinClearance = MM(0.13)
    ds.m_TrackMinWidth = MM(0.09)
    ds.m_ViasMinSize = MM(0.5)
    ds.m_MinThroughDrill = MM(0.2)
    nc = ds.m_NetSettings.m_DefaultNetClass
    nc.SetClearance(MM(0.13)); nc.SetTrackWidth(MM(0.18))
    nc.SetViaDiameter(MM(0.5)); nc.SetViaDrill(MM(0.25))
    ds.m_CopperEdgeClearance = MM(0.3)

    comps = {c["ref"]: c for c in circuit.COMPS}
    fps = {}
    for c in circuit.COMPS:
        fp = load_fp(board, c["footprint"])
        fp.SetReference(c["ref"]); fp.SetValue(c["value"])
        board.Add(fp); fps[c["ref"]] = fp
    # mounting holes
    for i, (x, y) in enumerate([(4, 4), (BW - 4, 4), (4, BH - 4), (BW - 4, BH - 4)], 1):
        fp = load_fp(board, "MountingHole:MountingHole_3.2mm_M3")
        fp.SetReference(f"H{i}"); fp.SetValue("M3")
        board.Add(fp); fps[f"H{i}"] = fp
        place_fp(fp, x, y, 0)

    # fixed placement first (for anchor geometry)
    for ref, (x, y, rot) in PLACE.items():
        place_fp(fps[ref], x, y, rot)
    for ref, (x, y, rot) in ORIGIN_MODE.items():
        mode = "bboxcenter" if ref == "J1" else "origin"
        place_fp(fps[ref], x, y, rot, mode)

    anchor_geom = {}
    for ref, fp in fps.items():
        bb = pads_bbox(fp)
        anchor_geom[ref] = ((bb[0] + bb[2]) / 2, (bb[1] + bb[3]) / 2,
                            bb[2] - bb[0], bb[3] - bb[1])

    counters = {}
    for c in circuit.COMPS:
        ref = c["ref"]
        if ref in PLACE or ref in ORIGIN_MODE:
            continue
        if ref in PASSIVE_XY:
            x, y, rot = PASSIVE_XY[ref]
            place_fp(fps[ref], x, y, rot); continue
        anchor = c["anchor"] or "U1"
        ax, ay, aw, ah = anchor_geom.get(anchor, (95, 70, 10, 10))
        k = counters.get(anchor, 0); counters[anchor] = k + 1
        desc = c["desc"]
        if desc.startswith("Desacoplamento"):
            x = ax + aw / 2 + 1.7; y = ay - ah / 2 + 3.0; rot = 90
        elif "MAX232" in desc:
            x = ax + aw / 2 + 1.7; y = ay - 6.0 + k * 4.0; rot = 90
        elif anchor == "J2" and "Serie" in desc:
            x = 6 + k * 3.6; y = 17.5; rot = 90
        elif anchor == "J2":
            x = 6 + (k - 12) * 3.6; y = 21.5; rot = 90
        elif anchor == "J4":
            x = 124; y = 34 + k * 5; rot = 90
        elif anchor in ("Y1", "Y2"):
            x = ax + (k - 0.5) * 5; y = ay + ah / 2 + 3; rot = 0
        elif anchor == "U13":
            x = ax - 7 + k * 14; y = ay + 6; rot = 90
        else:
            x = ax + aw / 2 + 1.7; y = ay - ah / 2 + 3 + k * 4.0; rot = 90
        place_fp(fps[ref], x, y, rot)

    print('stage # ---- overlap resolution', flush=True)
    # ---- overlap resolution for movable passives ----
    movable = [r for r in fps if r[0] in "RC" or r in ("Q1", "Q2", "Q3", "D2", "D3", "D4")]
    fixed = [r for r in fps if r not in movable]
    _rect_cache = {}
    def rect(ref):
        if ref not in _rect_cache:
            bb = pads_bbox(fps[ref])
            pos = fps[ref].GetPosition()
            _rect_cache[ref] = (bb[0] - pcbnew.ToMM(pos.x) - 0.4, bb[1] - pcbnew.ToMM(pos.y) - 0.4,
                                bb[2] - pcbnew.ToMM(pos.x) + 0.4, bb[3] - pcbnew.ToMM(pos.y)  + 0.4)
        pos = fps[ref].GetPosition()
        px, py = pcbnew.ToMM(pos.x), pcbnew.ToMM(pos.y)
        r = _rect_cache[ref]
        return [r[0] + px, r[1] + py, r[2] + px, r[3] + py]
    def overlaps(r, o):
        return min(r[2], o[2]) - max(r[0], o[0]) > 0 and min(r[3], o[3]) - max(r[1], o[1]) > 0
    # fixed-fixed report
    ff = [(a, b) for i, a in enumerate(fixed) for b in fixed[i+1:] if overlaps(rect(a), rect(b))]
    print("fixed-fixed overlaps:", ff, flush=True)
    for it in range(200):
        moved = 0
        for ref in movable:
            for other in fixed + movable:
                if other == ref:
                    continue
                r, o = rect(ref), rect(other)
                if overlaps(r, o):
                    ox = min(r[2], o[2]) - max(r[0], o[0])
                    oy = min(r[3], o[3]) - max(r[1], o[1])
                    cx, cy = (r[0] + r[2]) / 2, (r[1] + r[3]) / 2
                    ocx, ocy = (o[0] + o[2]) / 2, (o[1] + o[3]) / 2
                    dx = dy = 0.0
                    if ox < oy:
                        dx = (ox + 0.05) * (1 if cx >= ocx else -1)
                    else:
                        dy = (oy + 0.05) * (1 if cy >= ocy else -1)
                    pos = fps[ref].GetPosition()
                    nx = min(max(pcbnew.ToMM(pos.x) + dx, 4), BW - 4)
                    ny = min(max(pcbnew.ToMM(pos.y) + dy, 4), BH - 4)
                    fps[ref].SetPosition(pcbnew.VECTOR2I(MM(nx), MM(ny)))
                    moved += 1
        if moved == 0:
            print(f"overlap resolved in {it} iterations"); break
    # any movable still overlapping: spiral search for free spot near anchor
    for ref in movable:
        if any(overlaps(rect(ref), rect(o)) for o in fixed + movable if o != ref):
            pos0 = fps[ref].GetPosition()
            x0, y0 = pcbnew.ToMM(pos0.x), pcbnew.ToMM(pos0.y)
            best = None
            for rad in range(0, 60):
                for ang in range(0, 360, 5):
                    x = x0 + rad * 1.27 * math.cos(math.radians(ang))
                    y = y0 + rad * 1.27 * math.sin(math.radians(ang))
                    if not (4 < x < BW - 4 and 4 < y < BH - 4):
                        continue
                    fps[ref].SetPosition(pcbnew.VECTOR2I(MM(x), MM(y)))
                    if not any(overlaps(rect(ref), rect(o)) for o in fixed + movable if o != ref):
                        best = (x, y); break
                if best:
                    break
            print(f"relocated {ref} -> {best}", flush=True)
    rem = [(a, b) for i, a in enumerate(movable) for b in fixed + movable[i+1:]
           if a != b and overlaps(rect(a), rect(b))]
    print("remaining movable overlaps:", rem[:20], flush=True)
    if os.environ.get("PL48_PLACE_ONLY"):
        for (x1, y1, x2, y2) in [(0,0,BW,0),(BW,0,BW,BH),(BW,BH,0,BH),(0,BH,0,0)]:
            seg = pcbnew.PCB_SHAPE(board); seg.SetShape(pcbnew.SHAPE_T_SEGMENT)
            seg.SetStart(pcbnew.VECTOR2I(MM(x1),MM(y1))); seg.SetEnd(pcbnew.VECTOR2I(MM(x2),MM(y2)))
            seg.SetLayer(pcbnew.Edge_Cuts); seg.SetWidth(MM(0.1)); board.Add(seg)
        board.Save(os.path.join(ROOT, "pl48.kicad_pcb")); print("placement only saved"); return

    print('stage # ---- nets ----', flush=True)
    # ---- nets ----
    net_objs = {}
    def net_obj(name):
        if name not in net_objs:
            n = pcbnew.NETINFO_ITEM(board, name)
            board.Add(n); net_objs[name] = n
        return net_objs[name]
    pads_router = []
    terminals = {}
    for c in circuit.COMPS:
        fp = fps[c["ref"]]
        seen = set()
        for pad in fp.Pads():
            num = pad.GetNumber()
            net = c["pins"].get(num)
            if net:
                pad.SetNet(net_obj(net))
            p = pad.GetPosition(); s = pad.GetSize()
            x, y = pcbnew.ToMM(p.x), pcbnew.ToMM(p.y)
            layers = set()
            if pad.IsOnLayer(pcbnew.F_Cu):
                layers.add(0)
            if pad.IsOnLayer(pcbnew.B_Cu):
                layers.add(1)
            if not layers:
                layers = {0}
            # pad size rotated: GetSize is unrotated? use bbox of pad
            bb = pad.GetBoundingBox()
            hw = pcbnew.ToMM(bb.GetWidth()) / 2; hh = pcbnew.ToMM(bb.GetHeight()) / 2
            pads_router.append(dict(net=net or f"NC_{c['ref']}_{num}_{x:.1f}_{y:.1f}",
                                    x=x, y=y, hw=hw, hh=hh, layers=layers))
            if net and (round(x, 2), round(y, 2)) not in seen:
                seen.add((round(x, 2), round(y, 2)))
                terminals.setdefault(net, []).append((x, y, layers))
    # mounting hole pads as obstacles
    for ref in ("H1", "H2", "H3", "H4"):
        for pad in fps[ref].Pads():
            p = pad.GetPosition(); bb = pad.GetBoundingBox()
            pads_router.append(dict(net=f"NC_{ref}", x=pcbnew.ToMM(p.x), y=pcbnew.ToMM(p.y),
                                    hw=pcbnew.ToMM(bb.GetWidth()) / 2,
                                    hh=pcbnew.ToMM(bb.GetHeight()) / 2, layers={0, 1}))

    print('stage # ---- routing ----', flush=True)
    # ---- routing ----
    # ---- outline (before DSN export) ----
    for (x1, y1, x2, y2) in [(0, 0, BW, 0), (BW, 0, BW, BH), (BW, BH, 0, BH), (0, BH, 0, 0)]:
        seg = pcbnew.PCB_SHAPE(board)
        seg.SetShape(pcbnew.SHAPE_T_SEGMENT)
        seg.SetStart(pcbnew.VECTOR2I(MM(x1), MM(y1)))
        seg.SetEnd(pcbnew.VECTOR2I(MM(x2), MM(y2)))
        seg.SetLayer(pcbnew.Edge_Cuts); seg.SetWidth(MM(0.1))
        board.Add(seg)
    # ---- routing ----
    if os.environ.get("PL48_ASTAR"):
        # Fallback A* router (tools/router.py): short nets first,
        # +5V pour on F.Cu, GND pour on B.Cu (+F.Cu), declare failures.
        from router import Router
        widths = {n: 0.5 for n in ("+5V_IN", "+5V_PS2", "+3V3")}
        for n in terminals:
            if n.startswith(("CENT_PIN", "RS_", "PS2_")):
                widths[n] = 0.35
        def area(net):
            ts = terminals[net]; xs = [t[0] for t in ts]; ys = [t[1] for t in ts]
            return (max(xs) - min(xs) + 5) * (max(ys) - min(ys) + 5)
        order = sorted([n for n in terminals if n not in ("+5V", "GND")], key=area)
        router = Router(BW, BH, pads_router, terminals)
        router.route_all(order, widths, time_budget=300)
        router.ripup_iterate(widths, rounds=2)
        print(f"A* failed terminals={len(router.failed)} "
              f"nets={sorted(set(f[0] for f in router.failed))}", flush=True)
        with open(os.path.join(ROOT, "astar-failed.txt"), "w") as f:
            for net, x, y in router.failed:
                f.write(f"{net} at {x:.1f},{y:.1f}\n")
        def add_track(x1, y1, x2, y2, layer, width, net):
            if abs(x1 - x2) < 0.001 and abs(y1 - y2) < 0.001:
                return
            tr = pcbnew.PCB_TRACK(board)
            tr.SetStart(pcbnew.VECTOR2I(MM(x1), MM(y1)))
            tr.SetEnd(pcbnew.VECTOR2I(MM(x2), MM(y2)))
            tr.SetWidth(MM(width))
            tr.SetLayer(pcbnew.F_Cu if layer == 0 else pcbnew.B_Cu)
            tr.SetNet(net_obj(net)); board.Add(tr)
        nseg = nvia = 0
        for net, paths in router.routed.items():
            w = widths.get(net, 0.25)
            for path in paths:
                pts = [(layer, router.xy(node)) for layer, node in path]
                run = [pts[0]]
                for prev, cur in zip(pts, pts[1:]):
                    if cur[0] != prev[0]:
                        add_track(run[0][1][0], run[0][1][1], prev[1][0], prev[1][1], prev[0], w, net); nseg += 1
                        via = pcbnew.PCB_VIA(board)
                        via.SetPosition(pcbnew.VECTOR2I(MM(cur[1][0]), MM(cur[1][1])))
                        via.SetWidth(MM(0.7)); via.SetDrill(MM(0.35))
                        via.SetLayerPair(pcbnew.F_Cu, pcbnew.B_Cu)
                        via.SetNet(net_obj(net)); board.Add(via); nvia += 1
                        run = [cur]
                    elif len(run) >= 2:
                        (l0, p0), (l1, p1) = run[-2], run[-1]
                        if (p1[0]-p0[0])*(cur[1][1]-p1[1]) == (p1[1]-p0[1])*(cur[1][0]-p1[0]):
                            run.append(cur)
                        else:
                            add_track(run[0][1][0], run[0][1][1], p1[0], p1[1], l1, w, net); nseg += 1
                            run = [prev, cur]
                    else:
                        run.append(cur)
                add_track(run[0][1][0], run[0][1][1], run[-1][1][0], run[-1][1][1], run[-1][0], w, net); nseg += 1
        for net, terms in terminals.items():
            if net in ("+5V", "GND"):
                continue
            w = widths.get(net, 0.25)
            for (x, y, layers) in terms:
                nx, ny = router.xy(router.snap(x, y))
                add_track(x, y, nx, ny, 0 if 0 in layers else 1, w, net)
        # GND SMD pads: via to B pour where possible
        gid = router.net_ids["GND"]
        for (x, y, layers) in terminals["GND"]:
            if layers == {0}:
                placed_via = False
                for rad in (1, 2, 3, 4):
                    for dx, dy in [(rad,0),(-rad,0),(0,rad),(0,-rad),(rad,rad),(-rad,-rad),(rad,-rad),(-rad,rad)]:
                        node = router.snap(x + dx * 0.635, y + dy * 0.635)
                        if router.via_ok(gid, node):
                            vx, vy = router.xy(node)
                            via = pcbnew.PCB_VIA(board)
                            via.SetPosition(pcbnew.VECTOR2I(MM(vx), MM(vy)))
                            via.SetWidth(MM(0.7)); via.SetDrill(MM(0.35))
                            via.SetLayerPair(pcbnew.F_Cu, pcbnew.B_Cu)
                            via.SetNet(net_obj("GND")); board.Add(via); nvia += 1
                            add_track(x, y, vx, vy, 0, 0.4, "GND")
                            router.via_occ[node] = gid
                            placed_via = True; break
                    if placed_via:
                        break
        print(f"A* tracks={nseg} vias={nvia}")
        pours = [(pcbnew.F_Cu, "+5V"), (pcbnew.B_Cu, "GND")]
    else:
        dsn = os.path.join(ROOT, "pl48.dsn")
        ses = os.path.join(ROOT, "pl48.ses")
        pcbnew.ExportSpecctraDSN(board, dsn)
        print("exported DSN", dsn, flush=True)
        import subprocess, glob
        cmd = [os.environ.get("FREEROUTING", "/tmp/fr/freerouting-cli"),
               "-de", dsn, "-do", ses, "-mp",
               os.environ.get("PL48_PASSES", "300"), "-mt", "4"]
        print("running", " ".join(cmd), flush=True)
        if os.environ.get("PL48_SKIP_ROUTE"):
            print("skipping freerouting, importing existing SES")
        else:
            txt = open(dsn).read()
            txt = txt.replace("(clearance 200.1)", "(clearance 130)")
            txt = txt.replace("(clearance 200.1 (type default_smd))",
                              "(clearance 130 (type default_smd))")
            txt = txt.replace("(clearance 50 (type smd_smd))",
                              "(clearance 130 (type smd_smd))")
            if not os.environ.get("PL48_ROUTE_GND"):
                # GND is carried by the two pours + stitching vias, not
                # routed: drop its net from the DSN (pads stay as obstacles)
                import re as _re
                txt = _re.sub(r"\(net GND\s+\(pins[^)]*\)\s*\)", "", txt)
                txt = txt.replace(" GND ", " ")
            # power nets get a wider class; remove them from the default
            power = ["+5V", "+5V_IN", "+5V_PS2", "+3V3"]
            for n in power:
                txt = txt.replace(" " + n + " ", " ")
            via = "Via[0-1]_600:300_um" if LAYERS == 2 else None
            import re as _re
            m = _re.search(r"\(use_via ([^)]+)\)", txt)
            via = m.group(1) if m else via
            pclass = ("    (class power " + " ".join(power) + "\n"
                      "      (circuit\n        (use_via " + via + ")\n      )\n"
                      "      (rule\n        (width 400)\n"
                      "        (clearance 130)\n      )\n    )\n")
            txt = txt.replace("  )\n  (wiring", pclass + "  )\n  (wiring")
            open(dsn, "w").write(txt)
            print("DSN edited: GND plane, power class 0.4mm, clearance 0.13")
        if os.environ.get("PL48_DSN_ONLY"):
            board.Save(os.path.join(ROOT, "pl48.kicad_pcb")); print("DSN only"); return
            import json as _json
            _settings = {"max_passes": 300, "num_threads": 1,
                         "board_update_strategy": "GREEDY",
                         "hybrid_ratio": "1:1",
                         "item_selection_strategy": "PRIORITIZED",
                         "save_intermediate_stages": True,
                         "optimization_improvement_threshold": 100.0,
                         "disable_logging": False,
                         "disable_analytics": True,
                         "dialog_confirmation_timeout": 5}
            for _d in (ROOT, "/tmp"):
                try:
                    open(os.path.join(_d, "freerouting.json"), "w").write(
                        _json.dumps(_settings, indent=2))
                except OSError:
                    pass
            if os.path.exists(ses):
                os.remove(ses)
            r = subprocess.run(cmd, capture_output=True, text=True,
                               timeout=1200, cwd=ROOT)
            print(r.stdout[-3000:]); print(r.stderr[-1000:])
        assert os.path.exists(ses), "freerouting produced no SES"
        # pcbnew.ImportSpecctraSES needs the GUI board; parse SES ourselves.
        from sexpr import parse as sexpr_parse
        tree = sexpr_parse(open(ses).read())
        def find(node, head):
            if isinstance(node, list):
                if node and node[0] == head:
                    return node
                for c in node:
                    r = find(c, head)
                    if r is not None:
                        return r
            return None
        network = find(tree, "network_out")
        nwire = nvia_ses = 0
        for net_node in network[1:]:
            if not (isinstance(net_node, list) and net_node[0] == "net"):
                continue
            name = net_node[1][1] if isinstance(net_node[1], tuple) else net_node[1]
            for item in net_node[2:]:
                if not isinstance(item, list):
                    continue
                if item[0] == "wire":
                    path = find(item, "path")
                    layer_name = path[1]
                    width = float(path[2]) / 10000.0
                    coords = [float(v) / 10000.0 for v in path[3:]]
                    layer = {"F.Cu": pcbnew.F_Cu, "B.Cu": pcbnew.B_Cu,
                             "In1.Cu": pcbnew.In1_Cu, "In2.Cu": pcbnew.In2_Cu}[layer_name]
                    for i in range(0, len(coords) - 3, 2):
                        x1, y1 = coords[i], -coords[i + 1]
                        x2, y2 = coords[i + 2], -coords[i + 3]
                        if abs(x1 - x2) < 0.001 and abs(y1 - y2) < 0.001:
                            continue
                        tr = pcbnew.PCB_TRACK(board)
                        tr.SetStart(pcbnew.VECTOR2I(MM(x1), MM(y1)))
                        tr.SetEnd(pcbnew.VECTOR2I(MM(x2), MM(y2)))
                        tr.SetWidth(MM(width)); tr.SetLayer(layer)
                        tr.SetNet(net_obj(name)); board.Add(tr); nwire += 1
                elif item[0] == "via":
                    x, y = float(item[2]) / 10000.0, -float(item[3]) / 10000.0
                    via = pcbnew.PCB_VIA(board)
                    via.SetPosition(pcbnew.VECTOR2I(MM(x), MM(y)))
                    via.SetWidth(MM(0.5)); via.SetDrill(MM(0.25))
                    via.SetLayerPair(pcbnew.F_Cu, pcbnew.B_Cu)
                    via.SetNet(net_obj(name)); board.Add(via); nvia_ses += 1
        print(f"imported SES wires={nwire} vias={nvia_ses}", flush=True)
        nseg = sum(1 for t in board.GetTracks() if t.GetClass() == "PCB_TRACK")
        nvia = sum(1 for t in board.GetTracks() if t.GetClass() == "PCB_VIA")
        print(f"tracks={nseg} vias={nvia}")
        pours = [(pcbnew.F_Cu, "GND"), (pcbnew.B_Cu, "GND")]
        if LAYERS == 4:
            pours += [(pcbnew.In1_Cu, "GND"), (pcbnew.In2_Cu, "+5V")]

    # ---- GND stitching vias (tie F/B pours; SMD GND pads get own via) ----
    if not os.environ.get("PL48_ASTAR") and not os.environ.get("PL48_ROUTE_GND"):
        pad_rects = []   # (x1,y1,x2,y2,net)
        smd_gnd = []
        for fp in board.GetFootprints():
            for pad in fp.Pads():
                bb = pad.GetBoundingBox()
                pad_rects.append((pcbnew.ToMM(bb.GetX()), pcbnew.ToMM(bb.GetY()),
                                  pcbnew.ToMM(bb.GetRight()), pcbnew.ToMM(bb.GetBottom()),
                                  pad.GetNetname()))
                if pad.GetNetname() == "GND" and pad.GetAttribute() == pcbnew.PAD_ATTRIB_SMD:
                    pos = pad.GetPosition()
                    smd_gnd.append((pcbnew.ToMM(pos.x), pcbnew.ToMM(pos.y)))
        segs = []        # non-GND tracks (x1,y1,x2,y2,halfwidth)
        via_pts = []
        for t in board.GetTracks():
            if t.GetClass() == "PCB_VIA":
                pos = t.GetPosition()
                via_pts.append((pcbnew.ToMM(pos.x), pcbnew.ToMM(pos.y)))
            elif t.GetNetname() != "GND":
                a, b_ = t.GetStart(), t.GetEnd()
                segs.append((pcbnew.ToMM(a.x), pcbnew.ToMM(a.y),
                             pcbnew.ToMM(b_.x), pcbnew.ToMM(b_.y),
                             pcbnew.ToMM(t.GetWidth()) / 2))
        keepouts = []
        for fp in board.GetFootprints():
            for zone in fp.Zones():
                if zone.GetIsRuleArea() and zone.GetDoNotAllowTracks():
                    bb = zone.GetBoundingBox()
                    keepouts.append((pcbnew.ToMM(bb.GetX()) - 0.4,
                                     pcbnew.ToMM(bb.GetY()) - 0.4,
                                     pcbnew.ToMM(bb.GetRight()) + 0.4,
                                     pcbnew.ToMM(bb.GetBottom()) + 0.4))
        print(f"keepout areas: {keepouts}", flush=True)
        def seg_dist(px, py, x1, y1, x2, y2):
            dx, dy = x2 - x1, y2 - y1
            L = dx * dx + dy * dy
            u = 0 if L == 0 else max(0, min(1, ((px - x1) * dx + (py - y1) * dy) / L))
            return math.hypot(px - (x1 + u * dx), py - (y1 + u * dy))
        from collections import defaultdict as _dd
        seg_bucket = _dd(list); pad_bucket = _dd(list)
        for _s in segs:
            for _i in range(int(min(_s[0], _s[2]) // 5) - 1, int(max(_s[0], _s[2]) // 5) + 2):
                for _j in range(int(min(_s[1], _s[3]) // 5) - 1, int(max(_s[1], _s[3]) // 5) + 2):
                    seg_bucket[(_i, _j)].append(_s)
        for _r in pad_rects:
            for _i in range(int(_r[0] // 5) - 1, int(_r[2] // 5) + 2):
                for _j in range(int(_r[1] // 5) - 1, int(_r[3] // 5) + 2):
                    pad_bucket[(_i, _j)].append(_r)
        def near_segs(x, y):
            return seg_bucket.get((int(x // 5), int(y // 5)), ())
        def near_pads(x, y):
            return pad_bucket.get((int(x // 5), int(y // 5)), ())
        def via_ok(x, y):
            if not (2.5 < x < BW - 2.5 and 2.5 < y < BH - 2.5):
                return False
            for (x1, y1, x2, y2) in keepouts:
                if x1 < x < x2 and y1 < y < y2:
                    return False
            for (x1, y1, x2, y2, net) in near_pads(x, y):
                m = 0.47 if net != "GND" else 0.45
                if x1 - m < x < x2 + m and y1 - m < y < y2 + m:
                    return False
            for (x1, y1, x2, y2, hw) in near_segs(x, y):
                if seg_dist(x, y, x1, y1, x2, y2) < hw + 0.47:
                    return False
            return all(math.hypot(x - vx, y - vy) > 1.1 for vx, vy in via_pts)
        def stub_ok(x1, y1, x2, y2):
            n = max(2, int(math.hypot(x2 - x1, y2 - y1) / 0.2))
            for i in range(1, n):
                px = x1 + (x2 - x1) * i / n; py = y1 + (y2 - y1) * i / n
                for (a, b_, c, d) in keepouts:
                    if a < px < c and b_ < py < d:
                        return False
                for (a, b_, c, d, net) in near_pads(px, py):
                    if net != "GND" and a - 0.31 < px < c + 0.31 and b_ - 0.31 < py < d + 0.31:
                        return False
                for (a, b_, c, d, hw) in near_segs(px, py):
                    if seg_dist(px, py, a, b_, c, d) < hw + 0.31:
                        return False
            return True
        def add_gnd_via(x, y):
            if any(math.hypot(x-vx, y-vy) < 0.65 for vx, vy in via_pts):
                return
            via = pcbnew.PCB_VIA(board)
            via.SetPosition(pcbnew.VECTOR2I(MM(x), MM(y)))
            via.SetWidth(MM(0.5)); via.SetDrill(MM(0.25))
            via.SetLayerPair(pcbnew.F_Cu, pcbnew.B_Cu)
            via.SetNet(net_obj("GND")); board.Add(via)
            via_pts.append((x, y))
        n_tied = n_missed = 0
        missed_pads = []
        for (px, py) in smd_gnd:
            placed = False
            for rad in (1.6, 2.2, 2.9, 3.6, 4.4, 5.3, 6.3, 7.4, 8.6):
                for ang in range(0, 360, 5):
                    x = px + rad * math.cos(math.radians(ang))
                    y = py + rad * math.sin(math.radians(ang))
                    if via_ok(x, y) and stub_ok(px, py, x, y):
                        add_gnd_via(x, y)
                        tr = pcbnew.PCB_TRACK(board)
                        tr.SetStart(pcbnew.VECTOR2I(MM(px), MM(py)))
                        tr.SetEnd(pcbnew.VECTOR2I(MM(x), MM(y)))
                        tr.SetWidth(MM(0.3)); tr.SetLayer(pcbnew.F_Cu)
                        tr.SetNet(net_obj("GND")); board.Add(tr)
                        placed = True; break
                if placed:
                    break
            n_tied += placed; n_missed += (not placed)
            if not placed:
                missed_pads.append((px, py))
        n_grid = 0
        gy = 5.0
        while gy < BH - 4:
            gx = 5.0
            while gx < BW - 4:
                if via_ok(gx, gy) and all(math.hypot(gx - vx, gy - vy) > 5.0
                                          for vx, vy in via_pts):
                    add_gnd_via(gx, gy); n_grid += 1
                gx += 0.635
            gy += 0.635

        # A* GND stubs for SMD pads the straight-stub search missed,
        # plus U14.3 whose pour island is enclosed on both faces
        import heapq as _hq2
        gnd_goals = [(x, y, False) for (x, y) in via_pts]
        _cy = 3.0
        while _cy < BH - 3:
            _cx = 3.0
            while _cx < BW - 3:
                if via_ok(_cx, _cy):
                    gnd_goals.append((_cx, _cy, True))
                _cx += 1.27
            _cy += 1.27
        for fp in board.GetFootprints():
            for pad in fp.Pads():
                if pad.GetNetname() == "GND" and \
                   pad.GetAttribute() == pcbnew.PAD_ATTRIB_PTH:
                    pos = pad.GetPosition()
                    gnd_goals.append((pcbnew.ToMM(pos.x), pcbnew.ToMM(pos.y), False))
        f_segs = []
        for t in board.GetTracks():
            if t.GetClass() == "PCB_TRACK" and t.GetNetname() != "GND" \
               and t.GetLayer() == pcbnew.F_Cu:
                a, b_ = t.GetStart(), t.GetEnd()
                f_segs.append((pcbnew.ToMM(a.x), pcbnew.ToMM(a.y),
                               pcbnew.ToMM(b_.x), pcbnew.ToMM(b_.y),
                               pcbnew.ToMM(t.GetWidth()) / 2))
        def gnd_astar_stub(px, py):
            # two-layer A* (0.2mm) from pad to nearest GND via/PTH pad
            step = 0.127; R = 26.0
            gx0, gy0 = px - R, py - R
            n = int(2 * R / step) + 1
            blocked = [bytearray(n * n), bytearray(n * n)]
            via_blocked = bytearray(n * n)
            def blk_rect(x1, y1, x2, y2, layers):
                i1 = max(0, int((x1-0.2-gx0)/step)); i2 = min(n-1, int((x2+0.2-gx0)/step)+1)
                j1 = max(0, int((y1-0.2-gy0)/step)); j2 = min(n-1, int((y2+0.2-gy0)/step)+1)
                for j in range(j1, j2+1):
                    for i in range(i1, i2+1):
                        cx, cy = gx0+i*step, gy0+j*step
                        if x1 <= cx <= x2 and y1 <= cy <= y2:
                            for lay in layers:
                                blocked[lay][j*n+i] = 1
                        if x1-0.2 <= cx <= x2+0.2 and y1-0.2 <= cy <= y2+0.2:
                            via_blocked[j*n+i] = 1
            for fp in board.GetFootprints():
                for pad in fp.Pads():
                    if pad.GetNetname() == "GND":
                        if pad.GetAttribute() == pcbnew.PAD_ATTRIB_PTH:
                            pos = pad.GetPosition()
                            vx, vy = pcbnew.ToMM(pos.x), pcbnew.ToMM(pos.y)
                            if abs(vx-px) < R+2 and abs(vy-py) < R+2:
                                i1 = max(0, int((vx-0.85-gx0)/step)); i2 = min(n-1, int((vx+0.85-gx0)/step)+1)
                                j1 = max(0, int((vy-0.85-gy0)/step)); j2 = min(n-1, int((vy+0.85-gy0)/step)+1)
                                for j in range(j1, j2+1):
                                    for i in range(i1, i2+1):
                                        if math.hypot(gx0+i*step-vx, gy0+j*step-vy) < 0.85:
                                            via_blocked[j*n+i] = 1
                        continue
                    bb = pad.GetBoundingBox()
                    if abs(pcbnew.ToMM(bb.GetX())+pcbnew.ToMM(bb.GetWidth())/2-px) > R+3: continue
                    if abs(pcbnew.ToMM(bb.GetY())+pcbnew.ToMM(bb.GetHeight())/2-py) > R+3: continue
                    layers = [0,1] if pad.GetAttribute() == pcbnew.PAD_ATTRIB_PTH else \
                        [0 if pad.IsOnLayer(pcbnew.F_Cu) else 1]
                    blk_rect(pcbnew.ToMM(bb.GetX())-0.22, pcbnew.ToMM(bb.GetY())-0.22,
                             pcbnew.ToMM(bb.GetRight())+0.22,
                             pcbnew.ToMM(bb.GetBottom())+0.22, layers)
            for (x1, y1, x2, y2) in keepouts:
                blk_rect(x1, y1, x2, y2, [0, 1])
            for t in board.GetTracks():
                if t.GetNetname() == "GND":
                    continue
                if t.GetClass() == "PCB_VIA":
                    pos = t.GetPosition()
                    vx, vy = pcbnew.ToMM(pos.x), pcbnew.ToMM(pos.y)
                    if abs(vx-px) < R+2 and abs(vy-py) < R+2:
                        blk_rect(vx-0.56, vy-0.56, vx+0.56, vy+0.56, [0, 1])
                else:
                    a, b_ = t.GetStart(), t.GetEnd()
                    x1, y1 = pcbnew.ToMM(a.x), pcbnew.ToMM(a.y)
                    x2, y2 = pcbnew.ToMM(b_.x), pcbnew.ToMM(b_.y)
                    if max(x1, x2) < px-R-3 or min(x1, x2) > px+R+3 or \
                       max(y1, y2) < py-R-3 or min(y1, y2) > py+R+3:
                        continue
                    lay = 0 if t.GetLayer() == pcbnew.F_Cu else 1
                    r = pcbnew.ToMM(t.GetWidth())/2 + 0.23
                    i1 = max(0, int((min(x1,x2)-r-0.2-gx0)/step)); i2 = min(n-1, int((max(x1,x2)+r+0.2-gx0)/step)+1)
                    j1 = max(0, int((min(y1,y2)-r-0.2-gy0)/step)); j2 = min(n-1, int((max(y1,y2)+r+0.2-gy0)/step)+1)
                    dx, dy = x2-x1, y2-y1; L = dx*dx+dy*dy
                    for j in range(j1, j2+1):
                        for i in range(i1, i2+1):
                            cx, cy = gx0+i*step, gy0+j*step
                            u = 0 if L == 0 else max(0, min(1, ((cx-x1)*dx+(cy-y1)*dy)/L))
                            dd = math.hypot(cx-(x1+u*dx), cy-(y1+u*dy))
                            if dd < r:
                                blocked[lay][j*n+i] = 1
                            if dd < r + 0.2:
                                via_blocked[j*n+i] = 1
            goals = {}
            for (vx, vy, need_via) in gnd_goals:
                if math.hypot(vx-px, vy-py) < 1.2 or abs(vx-px) > R or abs(vy-py) > R:
                    continue
                gi, gj = round((vx-gx0)/step), round((vy-gy0)/step)
                if 0 <= gi < n and 0 <= gj < n and not blocked[0][gj*n+gi]:
                    goals.setdefault((gi, gj), (vx, vy, need_via))
            start = (round((px-gx0)/step), round((py-gy0)/step))
            for j in range(n):
                for i in range(n):
                    if math.hypot(gx0+i*step-px, gy0+j*step-py) < 0.4:
                        blocked[0][j*n+i] = 0
            dist = {}; prev = {}; pq = []
            dist[(0, start)] = 0; _hq2.heappush(pq, (0, 0, start))
            found = None
            while pq:
                d, lay, (i, j) = _hq2.heappop(pq)
                if d > dist.get((lay, (i, j)), 1e18):
                    continue
                if (i, j) in goals and lay == 0:
                    found = (lay, (i, j)); break
                for di, dj in ((1,0),(-1,0),(0,1),(0,-1),(1,1),(1,-1),(-1,1),(-1,-1)):
                    ni, nj = i+di, j+dj
                    if not (0 <= ni < n and 0 <= nj < n) or blocked[lay][nj*n+ni]:
                        continue
                    if di and dj and (blocked[lay][j*n+ni] or blocked[lay][nj*n+i]):
                        continue
                    nd = d + step * math.hypot(di, dj)
                    if nd < dist.get((lay, (ni, nj)), 1e18):
                        dist[(lay, (ni, nj))] = nd; prev[(lay, (ni, nj))] = (lay, (i, j))
                        _hq2.heappush(pq, (nd, lay, (ni, nj)))
                other = 1 - lay
                if not blocked[other][j*n+i] and not via_blocked[j*n+i]:
                    nd = d + 1.5
                    if nd < dist.get((other, (i, j)), 1e18):
                        dist[(other, (i, j))] = nd; prev[(other, (i, j))] = (lay, (i, j))
                        _hq2.heappush(pq, (nd, other, (i, j)))
            if not found:
                print(f"  astar debug {px:.1f},{py:.1f} goals={len(goals)} "
                      f"visited={len(dist)}", flush=True)
                return False
            path = [found]
            while path[-1] in prev:
                path.append(prev[path[-1]])
            path.reverse()
            pts = [(lay, gx0+i*step, gy0+j*step) for lay, (i, j) in path]
            pts[0] = (pts[0][0], px, py)
            _gvx, _gvy, _need = goals[path[-1][1]]
            pts[-1] = (pts[-1][0], _gvx, _gvy)
            if _need:
                add_gnd_via(_gvx, _gvy)
            simp = [pts[0]]
            for a, b_, c in zip(pts, pts[1:], pts[2:]):
                if a[0] == b_[0] == c[0] and \
                   (b_[1]-a[1])*(c[2]-b_[2]) == (b_[2]-a[2])*(c[1]-b_[1]):
                    continue
                simp.append(b_)
            simp.append(pts[-1])
            for (l1, x1, y1), (l2, x2, y2) in zip(simp, simp[1:]):
                if l1 != l2:
                    add_gnd_via(x1, y1)
                elif abs(x1-x2) > 1e-6 or abs(y1-y2) > 1e-6:
                    tr = pcbnew.PCB_TRACK(board)
                    tr.SetStart(pcbnew.VECTOR2I(MM(x1), MM(y1)))
                    tr.SetEnd(pcbnew.VECTOR2I(MM(x2), MM(y2)))
                    tr.SetWidth(MM(0.18))
                    tr.SetLayer(pcbnew.F_Cu if l1 == 0 else pcbnew.B_Cu)
                    tr.SetNet(net_obj("GND")); board.Add(tr)
            return True
        n_astar = 0
        for (px, py) in missed_pads:
            ok = gnd_astar_stub(px, py)
            n_astar += ok
            print(f"GND A* stub at {px:.1f},{py:.1f}: {'ok' if ok else 'FAILED'}",
                  flush=True)
        print(f"GND stitching: SMD pads tied {n_tied}/{len(smd_gnd)} "
              f"(missed {n_missed}), grid vias {n_grid}", flush=True)
    # ---- pours ----
    for layer, net in pours:
        zone = pcbnew.ZONE(board)
        zone.SetLayer(layer); zone.SetNet(net_obj(net))
        zone.SetLocalClearance(MM(0.15)); zone.SetMinThickness(MM(0.13))
        zone.SetPadConnection(pcbnew.ZONE_CONNECTION_FULL)
        zone.SetIslandRemovalMode(pcbnew.ISLAND_REMOVAL_MODE_ALWAYS)
        outline = zone.Outline(); outline.NewOutline()
        for (x, y) in [(0.5, 0.5), (BW - 0.5, 0.5), (BW - 0.5, BH - 0.5), (0.5, BH - 0.5)]:
            outline.Append(MM(x), MM(y))
        board.Add(zone)
    # ZONE_FILLER segfaults in standalone pcbnew 7.0.11; KiCad/kicad-cli
    # fills zones on load/export. Zones are saved unfilled.
    # ---- silkscreen ----
    def silk(text, x, y, size=1.5, rot=0):
        t = pcbnew.PCB_TEXT(board)
        t.SetText(text); t.SetPosition(pcbnew.VECTOR2I(MM(x), MM(y)))
        t.SetLayer(pcbnew.F_SilkS)
        t.SetTextSize(pcbnew.VECTOR2I(MM(size), MM(size)))
        t.SetTextThickness(MM(0.25)); t.SetTextAngleDegrees(rot)
        board.Add(t)
    silk("PL48 rev C 140x105", 112, 5, 1.3)
    silk("DB25", 24, 5, 1.2)
    silk("DB9", 58, 5, 1.2)
    silk("PS/2 ($0B)", 124, 12, 1.1)
    silk("CH376S USB/SD ->", 118, 63, 1.1)
    silk("EXPANSAO MC-1000 50 vias", 38, BH - 8.5, 1.2)
    silk("FLASH PLCC-32", 28, 65, 1.0)
    silk("Preparado por Marcelo Coelho Silva", 100, BH - 2.5, 1.0)
    # pin1 marker J1
    for pad in fps["J1"].Pads():
        if pad.GetNumber() == "1":
            p = pad.GetPosition()
            silk("1", pcbnew.ToMM(p.x), pcbnew.ToMM(p.y) - 3.5, 1.6)
            print(f"J1 pin1 at {pcbnew.ToMM(p.x):.1f},{pcbnew.ToMM(p.y):.1f}")

    # reference/value text sizes
    for fp in fps.values():
        txt = fp.Reference()
        txt.SetTextSize(pcbnew.VECTOR2I(MM(0.85), MM(0.85)))
        txt.SetTextThickness(MM(0.15))
        fp.Value().SetVisible(False)

    path = os.path.join(ROOT, "pl48.kicad_pcb")
    print("saving board", flush=True)
    board.Save(path)
    print("saved", path)
    # save custom footprint to project lib
    libdir = os.path.join(ROOT, "pl48.pretty")
    os.makedirs(libdir, exist_ok=True)
    mini = make_minidin_footprint(board)
    mini.SetReference("J4"); mini.SetValue("MiniDIN6_PS2")
    pcbnew.FootprintSave(libdir, mini)
    print("saved custom footprint", libdir)
    # report failed
    board.BuildConnectivity()
    conn = board.GetConnectivity()
    with open(os.path.join(ROOT, "routing-report.txt"), "w") as f:
        f.write("tracks=%d vias=%d\n" % (nseg, nvia))
        try:
            f.write("unconnected items: %d\n" % conn.GetUnconnectedCount(False))
        except Exception as e:
            f.write("connectivity query failed: %s\n" % e)

if __name__ == "__main__":
    main()
