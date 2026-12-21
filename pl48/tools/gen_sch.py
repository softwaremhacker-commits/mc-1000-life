#!/usr/bin/env python3
"""Generate pl48.kicad_sch from circuit.py using installed KiCad libraries.
Every pin gets a global label with its net name (label-style schematic)."""
import copy, math, os, sys, uuid
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from sexpr import parse, dump, is_str, child, find_all
import circuit

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SYMDIR = "/usr/share/kicad/symbols"
SHEET_UUID = "11111111-2222-3333-4444-555555555555"
# derived symbols: requested name -> (lib, source name) same pinout
DERIVED = {"74HC32": ("74xx", "74LS32"), "74HC08": ("74xx", "74LS08"),
           "74HC30": ("74xx", "74LS30"), "74HC175": ("74xx", "74LS175"),
           "74LVC245": ("74xx", "74LS245")}
_libcache = {}

def load_lib(lib):
    if lib not in _libcache:
        tree = parse(open(f"{SYMDIR}/{lib}.kicad_sym").read())
        _libcache[lib] = {s[1][1]: s for s in tree[1:]
                          if isinstance(s, list) and s and s[0] == 'symbol'}
    return _libcache[lib]

def resolve(lib, name, depth=0):
    """Return symbol node with 'extends' resolved (deep copy)."""
    syms = load_lib(lib)
    assert name in syms, f"symbol {lib}:{name} not found"
    node = copy.deepcopy(syms[name])
    ext = child(node, 'extends')
    if ext and depth < 5:
        parent = resolve(lib, ext[1][1], depth + 1)
        # start from parent, override name + properties, keep child sub-symbols if any
        child_subs = [c for c in node[1:] if isinstance(c, list) and c[0] == 'symbol']
        child_props = {c[1][1]: c for c in node[1:]
                       if isinstance(c, list) and c[0] == 'property'}
        out = ['symbol', ('STR', name)]
        for c in parent[2:]:
            if isinstance(c, list) and c[0] == 'property' and c[1][1] in child_props:
                out.append(child_props.pop(c[1][1]))
            elif isinstance(c, list) and c[0] == 'symbol' and child_subs:
                continue
            elif isinstance(c, list) and c[0] == 'extends':
                continue
            else:
                out.append(c)
        for c in child_props.values():
            out.append(c)
        # rename parent sub-symbols to new base name
        pname = ext[1][1]
        for c in out[1:]:
            if isinstance(c, list) and c[0] == 'symbol' and c[1][1].startswith(pname + '_'):
                c[1] = ('STR', name + c[1][1][len(pname):])
        out += child_subs
        return out
    return node

def custom_symbol(name, pin_defs, w=25.4):
    """Box symbol. pin_defs: list of (number, pinname, side 'L'/'R', type)."""
    left = [p for p in pin_defs if p[2] == 'L']
    right = [p for p in pin_defs if p[2] == 'R']
    n = max(len(left), len(right))
    h = (n + 1) * 2.54
    def pins(lst, x, ang):
        out = []
        for i, (num, pname, side, typ) in enumerate(lst):
            y = h / 2 - 2.54 * (i + 1)
            out.append(['pin', typ, 'line', ['at', f"{x:.2f}", f"{y:.2f}", str(ang)],
                        ['length', '2.54'],
                        ['name', ('STR', pname), ['effects', ['font', ['size', '1.27', '1.27']]]],
                        ['number', ('STR', str(num)),
                         ['effects', ['font', ['size', '1.27', '1.27']]]]])
        return out
    sub = ['symbol', ('STR', f"{name}_1_1"),
           ['rectangle', ['start', f"{-w/2+2.54:.2f}", f"{h/2:.2f}"],
            ['end', f"{w/2-2.54:.2f}", f"{-h/2:.2f}"],
            ['stroke', ['width', '0.254'], ['type', 'default']],
            ['fill', ['type', 'background']]]]
    sub += pins(left, -w / 2, 0) + pins(right, w / 2, 180)
    props = []
    for pname, val, y, hide in [("Reference", "U", h / 2 + 2.54, False),
                                ("Value", name, -h / 2 - 2.54, False),
                                ("Footprint", "", 0, True), ("Datasheet", "~", 0, True),
                                ("Description", "", 0, True)]:
        eff = ['effects', ['font', ['size', '1.27', '1.27']]] + (['hide'] if hide else [])
        props.append(['property', ('STR', pname), ('STR', val), ['at', '0', str(y), '0'], eff])
    return ['symbol', ('STR', name), ['pin_names', ['offset', '1.016']],
            ['in_bom', 'yes'], ['on_board', 'yes']] + props + [sub]

CUSTOM = {}
def build_custom():
    CUSTOM["CH376S_MODULO"] = custom_symbol("CH376S_MODULO",
        [(i, n, 'L' if i % 2 else 'R', t) for i, (n, t) in enumerate([
            ("D0", "bidirectional"), ("GND", "power_in"),
            ("D1", "bidirectional"), ("GND", "power_in"),
            ("D2", "bidirectional"), ("+5V", "power_in"),
            ("D3", "bidirectional"), ("INT#", "output"),
            ("D4", "bidirectional"), ("A0", "input"),
            ("D5", "bidirectional"), ("CS#", "input"),
            ("D6", "bidirectional"), ("RD#", "input"),
            ("D7", "bidirectional"), ("WR#", "input")], start=1)], 30.48)
    CUSTOM["62256_DIP"] = custom_symbol("62256_DIP",
        [(i, n, 'L' if i <= 14 else 'R', t) for i, (n, t) in enumerate([
            ("A14", "input"), ("A12", "input"), ("A7", "input"), ("A6", "input"),
            ("A5", "input"), ("A4", "input"), ("A3", "input"), ("A2", "input"),
            ("A1", "input"), ("A0", "input"), ("DQ0", "bidirectional"),
            ("DQ1", "bidirectional"), ("DQ2", "bidirectional"), ("GND", "power_in"),
            ("DQ3", "bidirectional"), ("DQ4", "bidirectional"), ("DQ5", "bidirectional"),
            ("DQ6", "bidirectional"), ("DQ7", "bidirectional"), ("CE#", "input"),
            ("A10", "input"), ("OE#", "input"), ("A11", "input"), ("A9", "input"),
            ("A8", "input"), ("A13", "input"), ("WE#", "input"), ("VCC", "power_in")],
            start=1)], 30.48)
    CUSTOM["SST39SF040"] = custom_symbol("SST39SF040",
        [(i, n, 'L' if i <= 16 else 'R', t) for i, (n, t) in enumerate([
            ("A18", "input"), ("A16", "input"), ("A15", "input"), ("A12", "input"),
            ("A7", "input"), ("A6", "input"), ("A5", "input"), ("A4", "input"),
            ("A3", "input"), ("A2", "input"), ("A1", "input"), ("A0", "input"),
            ("DQ0", "bidirectional"), ("DQ1", "bidirectional"), ("DQ2", "bidirectional"),
            ("GND", "power_in"), ("DQ3", "bidirectional"), ("DQ4", "bidirectional"),
            ("DQ5", "bidirectional"), ("DQ6", "bidirectional"), ("DQ7", "bidirectional"),
            ("CE#", "input"), ("A10", "input"), ("OE#", "input"), ("A11", "input"),
            ("A9", "input"), ("A8", "input"), ("A13", "input"), ("A14", "input"),
            ("A17", "input"), ("WE#", "input"), ("VCC", "power_in")], start=1)], 30.48)
    _uart = ["D0","D1","D2","D3","D4","D5","D6","D7","RCLK","SIN","SOUT","CS0",
             "CS1","CS2#","BAUDOUT","XIN","XOUT","WR1#","WR2","GND","RD1#","RD2",
             "DDIS","TXRDY#","ADS#","A2","A1","A0","RXRDY#","INTRPT","OUT2#",
             "RTS#","DTR#","OUT1#","MR","CTS#","DSR#","DCD#","RI#","VCC"]
    _ut = ["bidirectional"]*8 + ["input","input","output","input","input","input",
          "output","input","output","input","input","power_in","input","input",
          "output","output","input","input","input","input","output","output",
          "output","output","output","output","input","input","input","input","input","power_in"]
    assert len(_uart)==len(_ut)==40
    CUSTOM["UART16C550_DIP40"] = custom_symbol("UART16C550_DIP40",
        [(i, n, 'L' if i <= 20 else 'R', t) for i, (n, t) in enumerate(zip(_uart, _ut), start=1)], 35.56)
    CUSTOM["DB9_Plug"] = custom_symbol("DB9_Plug",
        [(i, n, 'L', 'passive') for i, n in enumerate(
            ["DCD", "RXD", "TXD", "DTR", "GND", "DSR", "RTS", "CTS", "RI"], 1)], 20.32)
    CUSTOM["MiniDIN6"] = custom_symbol("MiniDIN6",
        [(1, "DATA", 'L', 'passive'), (2, "NC", 'L', 'passive'), (3, "GND", 'L', 'passive'),
         (4, "+5V", 'R', 'passive'), (5, "CLK", 'R', 'passive'), (6, "NC", 'R', 'passive'),
         (7, "SHIELD", 'R', 'passive')], 20.32)
    CUSTOM["BAV99"] = custom_symbol("BAV99",
        [(1, "A1", 'L', 'passive'), (2, "K2", 'R', 'passive'), (3, "K1/A2", 'R', 'passive')],
        15.24)

def get_symbol(lib, name):
    """Return (embedded node named 'lib:name', units dict unit->pins list).
    pins: dict number -> (x, y, angle, type) in symbol coords."""
    if lib == "PL48":
        node = copy.deepcopy(CUSTOM[name])
    elif name in DERIVED:
        slib, sname = DERIVED[name]
        node = resolve(slib, sname)
        node[1] = ('STR', name)
        for c in node[1:]:
            if isinstance(c, list) and c[0] == 'symbol' and c[1][1].startswith(sname + '_'):
                c[1] = ('STR', name + c[1][1][len(sname):])
            if isinstance(c, list) and c[0] == 'property' and c[1][1] == 'Value':
                c[2] = ('STR', name)
    else:
        node = resolve(lib, name)
    units = {}
    for c in node[1:]:
        if isinstance(c, list) and c[0] == 'symbol':
            parts = c[1][1].rsplit('_', 2)
            try:
                unit = int(parts[-2])
            except ValueError:
                unit = 1
            pins = {}
            for p in find_all(c, 'pin'):
                at = child(p, 'at'); num = child(p, 'number')[1][1]
                pins[num] = (float(at[1]), float(at[2]), float(at[3]) if len(at) > 3 else 0,
                             p[1])
            units.setdefault(unit, {}).update(pins)
    if not units:  # pins directly in symbol
        pins = {}
        for p in find_all(node, 'pin'):
            at = child(p, 'at'); num = child(p, 'number')[1][1]
            pins[num] = (float(at[1]), float(at[2]), float(at[3]) if len(at) > 3 else 0, p[1])
        units[1] = pins
    node[1] = ('STR', f"{lib}:{name}")
    return node, units

def bbox(units):
    xs = [p[0] for u in units.values() for p in u.values()]
    ys = [p[1] for u in units.values() for p in u.values()]
    if not xs:
        return (-5, -5, 5, 5)
    return (min(xs), min(ys), max(xs), max(ys))

def U():
    return str(uuid.uuid4())

def prop(name, val, x, y, hide=False, size=1.27):
    eff = ['effects', ['font', ['size', str(size), str(size)]]] + (['hide'] if hide else [])
    return ['property', ('STR', name), ('STR', val), ['at', f"{x:.2f}", f"{y:.2f}", '0'], eff]

def main():
    build_custom()
    comps = circuit.COMPS
    # collect symbols
    sym_nodes = {}; sym_units = {}
    for c in comps:
        key = (c["lib"], c["sym"])
        if key not in sym_nodes:
            node, units = get_symbol(*key)
            sym_nodes[key] = node; sym_units[key] = units
    # PWR_FLAG
    node, units = get_symbol("power", "PWR_FLAG")
    sym_nodes[("power", "PWR_FLAG")] = node; sym_units[("power", "PWR_FLAG")] = units

    # validate pin coverage
    for c in comps:
        allpins = {}
        for u in sym_units[(c["lib"], c["sym"])].values():
            allpins.update(u)
        missing = set(c["pins"]) - set(allpins)
        extra = set(allpins) - set(c["pins"])
        if missing or extra:
            print(f"WARN {c['ref']} {c['sym']}: pins not in symbol={sorted(missing)} "
                  f"symbol pins unassigned={sorted(extra)}")

    # ---- placement: shelf packing of units on A0 (1189x841) ----
    items = []  # (comp, unit, w, h, bb)
    for c in comps:
        units = sym_units[(c["lib"], c["sym"])]
        real = sorted(u for u in units if u >= 1) or [1]
        for u in real:
            bb = bbox({u: units.get(u, {}), 0: units.get(0, {})})
            w = (bb[2] - bb[0]) + 34   # room for labels both sides
            h = (bb[3] - bb[1]) + 12
            items.append([c, u, max(w, 30), max(h, 16), bb])
    PAGE_W, PAGE_H, MARG = 1189, 841, 25
    x, y, row_h = MARG, MARG + 30, 0
    placed = []
    for it in items:
        c, u, w, h, bb = it
        if x + w > PAGE_W - MARG:
            x = MARG; y += row_h + 8; row_h = 0
        cx = x - bb[0] + 17
        cy = y + bb[3] + 6
        placed.append((c, u, cx, cy))
        x += w + 6; row_h = max(row_h, h)
    print(f"schematic: {len(placed)} units, bottom y={y + row_h:.0f} (page {PAGE_H})")

    out_items = []
    def label(net, px, py, ang):
        # pin angle: 0=pin on left pointing right; label extends left of endpoint
        if ang == 0:
            justify, rot = 'right', 0
        elif ang == 180:
            justify, rot = 'left', 0
        elif ang == 90:
            justify, rot = 'right', 90
        else:
            justify, rot = 'left', 90
        shape = 'bidirectional'
        return ['global_label', ('STR', net), ['shape', shape],
                ['at', f"{px:.2f}", f"{py:.2f}", str(rot)],
                ['effects', ['font', ['size', '1.27', '1.27']], ['justify', justify]],
                ['uuid', ('STR', U())]]

    for c, u, cx, cy in placed:
        units = sym_units[(c["lib"], c["sym"])]
        pins = dict(units.get(0, {})); pins.update(units.get(u, {}))
        bb = bbox({u: units.get(u, {}), 0: units.get(0, {})})
        inst = ['symbol', ['lib_id', ('STR', f"{c['lib']}:{c['sym']}")],
                ['at', f"{cx:.2f}", f"{cy:.2f}", '0'], ['unit', str(u)],
                ['in_bom', 'yes'], ['on_board', 'yes'],
                ['dnp', 'no'], ['uuid', ('STR', U())],
                prop("Reference", c["ref"], cx, cy - bb[3] - 3.5),
                prop("Value", c["value"], cx, cy - bb[1] + 3.5),
                prop("Footprint", c["footprint"], cx, cy, True),
                prop("Datasheet", "~", cx, cy, True),
                prop("Description", c["desc"], cx, cy, True)]
        for num in pins:
            inst.append(['pin', ('STR', num), ['uuid', ('STR', U())]])
        inst.append(['instances', ['project', ('STR', 'pl48'),
                     ['path', ('STR', '/' + SHEET_UUID),
                      ['reference', ('STR', c["ref"])], ['unit', str(u)]]]])
        out_items.append(inst)
        for num, (px, py, ang, typ) in pins.items():
            wx, wy = cx + px, cy - py
            net = c["pins"].get(num, None)
            if net is None:
                out_items.append(['no_connect', ['at', f"{wx:.2f}", f"{wy:.2f}"],
                                  ['uuid', ('STR', U())]])
            else:
                out_items.append(label(net, wx, wy, ang))

    # PWR_FLAGs at bottom
    fx = MARG + 20; fy = PAGE_H - 30
    for i, net in enumerate(["+5V_IN", "+5V", "+5V_PS2", "+3V3", "GND"]):
        units = sym_units[("power", "PWR_FLAG")]
        pins = {}
        for u in units.values():
            pins.update(u)
        cx = fx + i * 45
        inst = ['symbol', ['lib_id', ('STR', 'power:PWR_FLAG')],
                ['at', f"{cx:.2f}", f"{fy:.2f}", '0'], ['unit', '1'],
                ['in_bom', 'yes'], ['on_board', 'no'],
                ['dnp', 'no'], ['uuid', ('STR', U())],
                prop("Reference", f"#FLG{i+1}", cx, fy - 8),
                prop("Value", "PWR_FLAG", cx, fy + 8),
                prop("Footprint", "", cx, fy, True), prop("Datasheet", "~", cx, fy, True),
                prop("Description", "", cx, fy, True)]
        for num in pins:
            inst.append(['pin', ('STR', num), ['uuid', ('STR', U())]])
        inst.append(['instances', ['project', ('STR', 'pl48'),
                     ['path', ('STR', '/' + SHEET_UUID),
                      ['reference', ('STR', f"#FLG{i+1}")], ['unit', '1']]]])
        out_items.append(inst)
        for num, (px, py, ang, typ) in pins.items():
            out_items.append(label(net, cx + px, fy - py, ang))

    notes = [
        "PL48 - expansao MC-1000: RAM 48KiB + ROM B paginada em flash + modulo CH376S USB/SD ($08/$09, banco $0A)",
        "+ RS-232 (16C550 $0E/$0F) + Centronics ($0C/$0D) + PS/2 ($0B). Decodificacao $08-$0F:",
        "U17 74HC688 (A7-A3=00001, enable /IORQ) + U18 74HC138. Esquematico por labels globais:",
        "cada pino rotulado com o nome da rede (_N = ativo baixo). Ver hardware.md.",
    ]
    for i, t in enumerate(notes):
        out_items.append(['text', ('STR', t), 
                          ['at', str(MARG), str(18 + i * 6), '0'],
                          ['effects', ['font', ['size', '2.5', '2.5']],
                           ['justify', 'left', 'bottom']], ['uuid', ('STR', U())]])

    sch = ['kicad_sch', ['version', '20230121'], ['generator', 'pl48-gen'],
           ['uuid', ('STR', SHEET_UUID)], ['paper', ('STR', 'A0')],
           ['title_block', ['title', ('STR', 'PL48 MC-1000')],
            ['date', ('STR', '2026-12-20')], ['rev', ('STR', 'C')],
            ['company', ('STR', 'Preparado por Marcelo Coelho Silva')]],
           ['lib_symbols'] + list(sym_nodes.values()),
           ['sheet_instances', ['path', ('STR', '/'), ['page', ('STR', '1')]]]]
    sch += out_items
    path = os.path.join(ROOT, "pl48.kicad_sch")
    open(path, "w").write(dump(sch) + "\n")
    print("wrote", path)

if __name__ == "__main__":
    main()
