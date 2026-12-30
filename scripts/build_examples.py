#!/usr/bin/env python3
"""Compute the examples and tables used by the Typst sources. Standard library only."""
import json
from datetime import datetime
from decimal import Decimal as D
from fractions import Fraction
from math import dist
from itertools import product

from build_complex_systems_figures import (
    DATA, FLEET, GRID, IMAGES, TEAL, binary_entropy, distances, dot, line, orbit,
    polyline, response,
)
from diagram_support import ACCENT, INK, save_svg, text

def ant_odometer():
    # Observed group medians in metres, not simulated trajectories or raw data.
    # Wittlinger, Wehner & Wolf, Science 312 (2006), Fig. 3A, doi:10.1126/science.1126912.
    groups = [("Shortened legs", 5.75), ("Control", 10.20), ("Extended legs", 15.30)]
    x = lambda metres: 225 + 42 * metres
    body = text(x(10), 28, "Training distance", 23)
    body += polyline([(x(10), 40), (x(10), 229)], INK, 2, "6 6")
    for row, (group, median) in enumerate(groups):
        y = 69 + row * 64
        body += text(204, y + 9, group, 26, "end")
        body += line((x(0), y), (x(16), y), GRID)
        body += line((x(0), y), (x(median), y), TEAL, 6)
        body += dot((x(median), y), 9, TEAL)
        body += text(x(median) + 18, y + 8, f"{median:.2f}", 25, "start")
    body += line((x(0), 229), (x(16), 229))
    for value in range(0, 17, 2):
        body += line((x(value), 229), (x(value), 238))
        body += text(x(value), 262, str(value), 23)
    body += text(x(8), 299, "Distance from the feeder (m)", 26)
    save_svg(IMAGES / "T-09/ant-odometer.svg", body, 310)

def rrt_extension():
    """One deterministic planar RRT extension for a fixed sample and tree."""
    tree = [(118, 206), (245, 210), (342, 277), (487, 277), (326, 115)]
    sample, goal = (790, 231), (845, 85)
    near = min(tree, key=lambda p: dist(p, sample))
    ratio = min(1, 120 / dist(near, sample))
    new = tuple(a + ratio * (b-a) for a, b in zip(near, sample))
    # The entire segment is below the lower edge of the obstacle (SVG y increases down).
    assert min(near[1], new[1]) > 220
    body = '<rect x="28" y="12" width="944" height="334" rx="8" fill="#edf3f4"/>'
    body += '<rect x="407" y="48" width="172" height="172" rx="4" fill="#53666a"/>'
    body += text(493, 144, "Obstacle", 28, fill="white")
    for a, b in [(0, 1), (1, 2), (2, 3), (1, 4)]:
        body += line(tree[a], tree[b], INK, 4)
    body += polyline([new, sample], ACCENT, 3, "8 6")
    body += line(near, new, ACCENT, 6)
    for vertex in [*tree, goal, new, sample]:
        body += dot(vertex, 8, ACCENT if vertex in (new, sample) else INK)
    for point, label, offset in [(tree[0], "Start", -20), (near, "Nearest", 41),
                                 (new, "New vertex", 43), (sample, "Sample", -20),
                                 (goal, "Goal", -20)]:
        body += text(point[0], point[1] + offset, label, 25)
    save_svg(IMAGES / "T-09/rrt-step.svg", body, 359)

# A finite undirected graph. Edge weights are costs, independent of the drawing scale.
COSTS = {"AD": 3, "DC": 3, "AB": 2, "BC": 2}
H = {"A": 3, "B": 2, "C": 0, "D": 1.5}
GRID_MAP = ["######???", "#....A???", "#..#.#???", "#R.#..???", "#....B???", "######???"]

def search(strategy, start="A", blocked=False):
    """Select on removal. D precedes B and a discovered state is retained once in BFS/DFS."""
    graph = {v: {} for v in H}
    for (u, v), weight in COSTS.items():
        if blocked and {u, v} == {"B", "C"}:
            continue
        graph[u][v] = graph[v][u] = weight
        assert abs(H[u] - H[v]) <= weight
    frontier = [(start, 0)]
    visited, trace = [], []
    while frontier:
        route, cost = frontier.pop(0)
        node = route[-1]
        visited.append(node)
        if node == "C":
            row = [strategy, ", ".join(visited), " → ".join(route), str(cost)]
            return row, trace
        for neighbour, edge in graph[node].items():
            if neighbour in visited:
                continue
            g = cost + edge
            previous = next((p for p in frontier if p[0][-1] == neighbour), None)
            if previous:
                if strategy in ("BFS", "DFS") or g >= previous[1]:
                    continue
                frontier.remove(previous)
            frontier.append((route + neighbour, g))
        # Stable sort keeps neighbour order for equal priorities.
        def priority(item):
            path, g = item
            h = H[path[-1]]
            return {"BFS": len(path), "DFS": -len(path), "Greedy best-first": h,
                    "UCS": g, "A*": g + h}[strategy]
        frontier.sort(key=priority)
        trace.append((node, [(path[-1], g, H[path[-1]]) for path, g in frontier]))
    raise ValueError("No route")

def navigation():
    strategies = ("BFS", "DFS", "Greedy best-first", "UCS", "A*")
    results = [search(method)[0] for method in strategies]
    trace = search("A*")[1]
    first = [[n + " via A", str(g), str(h), str(g+h)] for n, g, h in trace[0][1]]
    rows = [[node, ", ".join(n for n, g, h in entries),
             ", ".join(f"f({n}) = {g+h}" for n, g, h in entries)]
            for node, entries in trace]
    returning = int(search("UCS", "B", blocked=True)[0][-1])
    early = search("UCS", "A", blocked=True)[0][-1]
    free = {(x, y): cell for y, row in enumerate(GRID_MAP) for x, cell in enumerate(row)
            if cell in ".RAB"}
    sites = {cell: pos for pos, cell in free.items() if cell != "."}
    grid_edges = [((x, y), v) for x, y in free for v in ((x+1, y), (x, y+1)) if v in free]
    steps = distances(grid_edges, sites["R"])
    widths = [str(2*(D("0.24")+gap)) for gap in (D("0.08"), D("0.05"))]
    return dict(widths=widths, costs={k: str(v) for k, v in COSTS.items()}, h=list(map(str, H.values())),
                grid=GRID_MAP, moves=[str(steps[sites[k]]) for k in "AB"], first=first,
                results=results, trace=rows, returning=str(returning),
                late=str(COSTS["AB"] + returning), early=early)

def localisation():
    b, d = D(".60") * D(".80"), D(".40") * D(".20")
    p, q = Fraction(b) / Fraction(b+d), Fraction(d) / Fraction(b+d)
    assert p+q == 1 and p.denominator == q.denominator
    return dict(b=f"{b:.2f}", d=f"{d:.2f}", total=f"{b+d:.2f}",
                nb=str(p.numerator), nd=str(q.numerator), den=str(p.denominator))

def coordination():
    rows = []
    for tick, avoid in enumerate([D("-1"), D("-0.6")], 1):
        mean = (1 + avoid) / 2
        rows.append([str(tick), f"({mean}, 0)", "(0, 0)"])
    def policy(threshold):
        return "avoidance" if .25 > threshold else "random walk"
    return dict(rows=rows, first=policy(.18), second=policy(.30))

def sorting():
    values = [7, 2, 10]
    return dict(input=str(values), numeric=str(sorted(values)),
                lexical=json.dumps(sorted(map(str, values))))

def route_models():
    choices = [(c, m) for c, m in product([False, True], repeat=2)
               if (c or m) and (not c or not m)]
    (c, m), = [pair for pair in choices if not pair[0]]
    return dict(c=str(c).lower(), m=str(m).lower(), count=str(len(choices)))

def learning():
    q, alpha, gamma = D("0.20"), D("0.50"), D("0.90")
    move, dock, best = D("-0.10"), D(1), D("0.8")
    target = move + gamma*best
    updated = q + alpha*(target-q)
    ret = move + gamma*move + gamma**2*dock
    return dict(ret=f"{ret:.2f}", target=f"{target:.2f}", q=f"{updated:.2f}")

def bits(n):
    return f"{n:g} bit" + ("" if n == 1 else "s")

def dynamics():
    reference, perturbed = (0, 0), (1, 0)
    hamming = []
    for label in ["Initial", "First update", "Second update"]:
        distance = sum(a != b for a, b in zip(reference, perturbed))
        hamming.append([label, str(reference), str(perturbed), bits(distance)])
        reference, perturbed = [(max(state),)*2 for state in (reference, perturbed)]
    # At stationarity both chains have fair marginals. The transition parameter is P(switch).
    info = []
    for label, switch in [("Alternation", 1), ("Independent choices", .5)]:
        marginal, conditional = binary_entropy(.5), binary_entropy(switch)
        info.append([label, bits(marginal), bits(conditional), bits(marginal-conditional)])
    x = orbit("2", ".25", 2)
    gap = abs(orbit("3.9", ".23", 20)[-1] - orbit("3.9", ".230001", 20)[-1])
    r = D("3.2")
    cycle = [(r+1+sign*((r+1)*(r-3)).sqrt())/(2*r) for sign in (-1, 1)]
    return dict(queue=str(max(0, 3+2-1)), x1=str(x[1].normalize()), x2=str(x[2].normalize()),
                fixed=f"{1-1/D('2.8'):.6f}", low=f"{cycle[0]:.6f}", high=f"{cycle[1]:.6f}",
                gap=f"{gap:.3f}", hamming=hamming, info=info, entropy=f"{binary_entropy(.1):.3f}")

def diffusion():
    rows = []
    for label, (edges, source, relay) in FLEET.items():
        arrival = distances(edges, source)
        survivors = distances(edges, source, relay)
        rows.append(dict(name=label, links=str(len(edges)), rounds=str(max(arrival.values())),
                         online=str(len(arrival)-1), reached=str(len(survivors))))
    return rows

def generation():
    base = [D("0.6"), D("0.3"), D("0.1")]
    weights = [p ** 2 for p in base]  # 1/T = 2
    table = [[word, f"{p:.2f}", f"{w/sum(weights):.4f}"]
             for word, p, w in zip(("stopped", "waited", "turned"), base, weights)]
    cost = []
    total = D(0)
    for name, tokens, rate in [("Input", 2000, 1), ("Output", 300, 5)]:
        charge = D(tokens)*rate / 1_000_000
        total += charge
        cost.append([name, f"{tokens:,}", str(rate), f"{charge:.4f}"])
    # Both lecture decks use the same event log.
    log = (DATA.parent / "themes/belval-incident.typ").read_text(encoding="utf-8")
    records = {row[0]: row[1:] for row in map(str.split, log.splitlines())
               if row and row[0] in ("E41", "E43")}
    assert records["E41"][1] == records["E43"][1] == "R07"
    start, end = [datetime.strptime(records[key][0], "%H:%M") for key in ("E41", "E43")]
    assert end >= start
    return dict(table=table, cost=cost, total=str(total), seconds=str((end-start).seconds))

if __name__ == "__main__":
    ant_odometer()
    rrt_extension()
    values = dict(sorting=sorting(), sat=route_models(), search=navigation(),
                  bayes=localisation(), control=coordination(), learning=learning(),
                  fleet=diffusion(), dynamics=dynamics(), generation=generation(),
                  swarm=dict(increase=f"{12/8-1:.0%}", before=f"{8/4:g}", after=f"{12/8:g}",
                             low=str(response(2, 1)), high=str(response(2, 4))))
    DATA.mkdir(exist_ok=True)
    (DATA / "examples.json").write_text(json.dumps(values, indent=2, ensure_ascii=False) + "\n",
                                        encoding="utf-8")
