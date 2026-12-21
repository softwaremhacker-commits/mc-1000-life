"""Grid A* autorouter, 2 layers, pitch 0.635mm, Manhattan + vias.
Obstacles: pads (expanded by clearance+width/2), routed tracks (node occupancy),
vias (no other-net track/via/terminal in 4-neighbourhood)."""
import heapq, math, time
from array import array

PITCH = 0.635
CLR = 0.15

class Router:
    def __init__(self, board_w, board_h, pads, terminals):
        """pads: list of dicts {net, x,y, hw,hh (half size), layers set(0=F,1=B)}
           terminals: dict net -> list of (x,y,layers set)"""
        self.W = int(board_w / PITCH)
        self.H = int(board_h / PITCH)
        self.pads = pads
        self.terminals = terminals
        self.net_ids = {}
        self.id_nets = []
        for net in terminals:
            self.net_ids[net] = len(self.id_nets); self.id_nets.append(net)
        N = self.W * self.H
        self.occ = [array('i', [-1]) * N, array('i', [-1]) * N]
        self.occ_w = [array('f', [0]) * N, array('f', [0]) * N]
        self.via_occ = array('i', [-1]) * N
        self.pad_near = [[None]*N, [None]*N]  # layer -> node -> [(net_id, dist)]
        self._build_pad_near()
        self.term_nodes = {}         # node -> set(net_id)
        self.net_terminals = {}
        for net, terms in terminals.items():
            nid = self.net_ids[net]
            lst = []
            for (x, y, layers) in terms:
                node = self.snap(x, y)
                lst.append((node, layers, x, y))
                self.term_nodes.setdefault(node, set()).add(nid)
            self.net_terminals[net] = lst
        self.routed = {}             # net -> list of paths [(layer,node),...]
        self.failed = []

    def snap(self, x, y):
        i = min(max(int(round(x / PITCH)), 1), self.W - 2)
        j = min(max(int(round(y / PITCH)), 1), self.H - 2)
        return j * self.W + i

    def xy(self, node):
        return (node % self.W) * PITCH, (node // self.W) * PITCH

    def _build_pad_near(self):
        for pad in self.pads:
            nid = self.net_ids.get(pad['net'], -2)
            x, y, hw, hh = pad['x'], pad['y'], pad['hw'], pad['hh']
            i0 = max(1, int((x - hw - 1.3) / PITCH)); i1 = min(self.W - 2, int((x + hw + 1.3) / PITCH) + 1)
            j0 = max(1, int((y - hh - 1.3) / PITCH)); j1 = min(self.H - 2, int((y + hh + 1.3) / PITCH) + 1)
            for j in range(j0, j1 + 1):
                for i in range(i0, i1 + 1):
                    nx, ny = i * PITCH, j * PITCH
                    dx = max(abs(nx - x) - hw, 0.0); dy = max(abs(ny - y) - hh, 0.0)
                    dist = math.hypot(dx, dy)
                    if dist < 1.3:
                        node = j * self.W + i
                        for layer in pad['layers']:
                            lst = self.pad_near[layer][node]
                            if lst is None:
                                self.pad_near[layer][node] = [(nid, dist)]
                            else:
                                lst.append((nid, dist))

    def valid(self, nid, width, layer, node):
        occ = self.occ[layer][node]
        if occ != -1 and occ != nid:
            return False
        thr = width / 2 + CLR
        for (pn, dist) in (self.pad_near[layer][node] or ()):
            if pn != nid and dist < thr:
                return False
        W = self.W
        for nb in (node - 1, node + 1, node - W, node + W):
            if width > 0.35:
                o = self.occ[layer][nb]
                if o != -1 and o != nid and (width + self.occ_w[layer][nb]) / 2 + CLR > PITCH:
                    return False
        return True

    def via_ok(self, nid, node):
        if self.via_occ[node] != -1 and self.via_occ[node] != nid:
            return False
        # via centre to other pads: >= via_r + CLR = 0.6 from pad edge
        for layer in (0, 1):
            for (pn, dist) in (self.pad_near[layer][node] or ()):
                if dist < 0.52:      # via r0.35 + clr0.15; also keeps vias out of own pads
                    return False
        W = self.W
        for nb in (node - 1, node + 1, node - W, node + W, node):
            v = self.via_occ[nb]
            if v != -1 and v != nid:
                return False
        return True

    def astar(self, nid, width, sources, goal_node, goal_layers):
        """Reverse A*: from goal terminal to any tree node in sources.
        Returns path [(layer,node)] from tree to goal, or None."""
        W, H = self.W, self.H
        tree = sources
        # heuristic targets: sample of tree nodes
        tree_nodes = list({n for (l, n) in tree})
        step = max(1, len(tree_nodes) // 60)
        samples = [(n % W, n // W) for n in tree_nodes[::step]]
        def heur(i, j):
            return min(abs(i - si) + abs(j - sj) for si, sj in samples) * 26
        gscore = {}
        came = {}
        heap = []
        for layer in goal_layers:
            if self.valid(nid, width, layer, goal_node):
                gscore[(layer, goal_node)] = 0
                gi, gj = goal_node % W, goal_node // W
                heapq.heappush(heap, (heur(gi, gj), 0, layer, goal_node))
        visited = set()
        via_cache = {}
        while heap:
            f, g, layer, node = heapq.heappop(heap)
            key = (layer, node)
            if key in visited:
                continue
            visited.add(key)
            if key in tree:
                path = [key]
                while key in came:
                    key = came[key]; path.append(key)
                return path  # tree -> ... -> goal
            i, j = node % W, node // W
            other = 1 - layer
            if (other, node) not in visited:
                vok = via_cache.get(node)
                if vok is None:
                    vok = self.via_ok(nid, node); via_cache[node] = vok
                if vok and self.valid(nid, width, other, node):
                    ng = g + 180
                    if ng < gscore.get((other, node), 1 << 60):
                        gscore[(other, node)] = ng; came[(other, node)] = key
                        heapq.heappush(heap, (ng + heur(i, j), ng, other, node))
            for di, dj in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                ni, nj = i + di, j + dj
                if ni < 1 or nj < 1 or ni > W - 2 or nj > H - 2:
                    continue
                nnode = nj * W + ni
                nkey = (layer, nnode)
                if nkey in visited:
                    continue
                if not self.valid(nid, width, layer, nnode):
                    continue
                pen = 9 if (layer == 0 and dj != 0) or (layer == 1 and di != 0) else 0
                ng = g + 20 + pen
                if ng < gscore.get(nkey, 1 << 60):
                    gscore[nkey] = ng; came[nkey] = key
                    heapq.heappush(heap, (ng + heur(ni, nj), ng, layer, nnode))
        return None

    def route_net(self, net, width):
        nid = self.net_ids[net]
        terms = list(self.net_terminals[net])
        if len(terms) < 2:
            return True
        # start from terminal nearest centroid
        cx = sum(t[2] for t in terms) / len(terms)
        cy = sum(t[3] for t in terms) / len(terms)
        terms.sort(key=lambda t: (t[2] - cx) ** 2 + (t[3] - cy) ** 2)
        first = terms.pop(0)
        tree = {(layer, first[0]) for layer in first[1]}
        # mark terminal nodes occupied
        for layer in first[1]:
            if self.valid(nid, width, layer, first[0]):
                self.occ[layer][first[0]] = nid; self.occ_w[layer][first[0]] = width
        paths = []
        ok = True
        terms.sort(key=lambda t: (t[2] - first[2]) ** 2 + (t[3] - first[3]) ** 2)
        while terms:
            t = terms.pop(0)
            if any(n == t[0] for (l, n) in tree):
                continue
            path = self.astar(nid, width, tree, t[0], t[1])
            if path is None:
                ok = False
                self.failed.append((net, t[2], t[3]))
                continue
            paths.append(path)
            prev = None
            for (layer, node) in path:
                self.occ[layer][node] = nid; self.occ_w[layer][node] = width
                tree.add((layer, node))
                if prev is not None and prev[0] != layer:
                    self.via_occ[node] = nid
                prev = (layer, node)
            # goal terminal other layer too (THT)
            for layer in t[1]:
                if self.valid(nid, width, layer, t[0]):
                    self.occ[layer][t[0]] = nid; self.occ_w[layer][t[0]] = width
                    tree.add((layer, t[0]))
        self.routed[net] = paths
        return ok

    def rip_up(self, net):
        nid = self.net_ids[net]
        for layer in (0, 1):
            occ = self.occ[layer]
            for i in range(len(occ)):
                if occ[i] == nid:
                    occ[i] = -1; self.occ_w[layer][i] = 0
        for i in range(len(self.via_occ)):
            if self.via_occ[i] == nid:
                self.via_occ[i] = -1
        self.routed.pop(net, None)
        self.failed = [f for f in self.failed if f[0] != net]

    def route_all(self, order, widths, time_budget=600):
        t0 = time.time()
        for net in order:
            if time.time() - t0 > time_budget:
                print("router time budget exceeded at", net); break
            self.route_net(net, widths.get(net, 0.25))
        return self.failed

    def snapshot(self):
        import copy
        return ([a[:] for a in self.occ], [a[:] for a in self.occ_w],
                self.via_occ[:], copy.deepcopy(self.routed), list(self.failed))

    def restore(self, snap):
        self.occ = [a[:] for a in snap[0]]
        self.occ_w = [a[:] for a in snap[1]]
        self.via_occ = snap[2][:]
        import copy
        self.routed = copy.deepcopy(snap[3])
        self.failed = list(snap[4])

    def ripup_iterate(self, widths, rounds=8, seed=1):
        import random
        rng = random.Random(seed)
        best = self.snapshot(); best_failed = len(self.failed)
        print(f"ripup start failed={best_failed}", flush=True)
        for rnd in range(rounds):
            if best_failed == 0:
                break
            self.restore(best)
            failed_nets = sorted(set(f[0] for f in self.failed))
            candidates = [n for n in self.routed if n not in failed_nets]
            # prefer ripping nets with many vias / long paths (congestion)
            def score(n):
                vias = sum(1 for p in self.routed[n] for a, b in zip(p, p[1:]) if a[0] != b[0])
                length = sum(len(p) for p in self.routed[n])
                return vias * 30 + length + rng.random() * 200
            candidates.sort(key=score, reverse=True)
            ripped = candidates[:18 + rnd * 4]
            for n in ripped + failed_nets:
                self.rip_up(n)
            for n in failed_nets:
                self.route_net(n, widths.get(n, 0.25))
            for n in sorted(ripped, key=lambda n: len(self.net_terminals[n])):
                self.route_net(n, widths.get(n, 0.25))
            print(f"ripup round {rnd}: ripped={len(ripped)} failed={len(self.failed)} "
                  f"(best {best_failed})", flush=True)
            if len(self.failed) < best_failed:
                best = self.snapshot(); best_failed = len(self.failed)
        self.restore(best)
        return best_failed
