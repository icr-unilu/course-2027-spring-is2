#!/usr/bin/env python3
"""Build the plots and worked network examples for T-12 through T-14."""
import csv
from decimal import Decimal as D, localcontext
from itertools import combinations
from math import cos, pi, sin, log2, fsum, hypot
from pathlib import Path

from diagram_support import ACCENT, INK, text, save_svg

IMAGES = Path(__file__).resolve().parents[1] / "images"
TEAL = "#167969"
GRID = "#d1dcde"


def logistic(x, r):
    return r * x * (1 - x)


def orbit(r, initial, steps, precision=90):
    """Include step zero. Decimal strings avoid injecting input rounding noise."""
    with localcontext() as ctx:
        ctx.prec = precision
        rate = D(str(r))
        states = [D(str(initial))]
        for _ in range(steps):
            states.append(logistic(states[-1], rate))
        return states


def line(start, end, color=INK, width=2):
    return (
        f'<line x1="{start[0]:.2f}" y1="{start[1]:.2f}" '
        f'x2="{end[0]:.2f}" y2="{end[1]:.2f}" '
        f'stroke="{color}" stroke-width="{width}"/>'
    )


def dot(position, radius, color, stroke="none"):
    return (
        f'<circle cx="{position[0]:.2f}" cy="{position[1]:.2f}" r="{radius}" '
        f'fill="{color}" stroke="{stroke}" stroke-width="2"/>'
    )


def polyline(points, color, width=3, dash="none"):
    coordinates = " ".join(f"{x:.2f},{y:.2f}" for x, y in points)
    return (
        f'<polyline points="{coordinates}" fill="none" stroke="{color}" '
        f'stroke-width="{width}" stroke-dasharray="{dash}" '
        'stroke-linecap="round" stroke-linejoin="round"/>'
    )


def axes(x, y, width, height, x_ticks, y_ticks, x_label="", y_label=""):
    elements = []
    for fraction, label in y_ticks:
        offset = y + height * (1 - fraction)
        elements.append(line((x, offset), (x + width, offset), GRID))
        elements.append(text(x - 9, offset + 7, label, 19, "end"))
    for fraction, label in x_ticks:
        offset = x + width * fraction
        elements.append(line((offset, y + height), (offset, y + height + 5)))
        elements.append(text(offset, y + height + 26, label, 19))
    elements.extend([
        line((x, y), (x, y + height)),
        line((x, y + height), (x + width, y + height)),
        text(x + width / 2, y + height + 57, x_label, 23),
        text(x, y - 10, y_label, 20, "start"),
    ])
    return "".join(elements)


Y_TICKS = [(0, "0"), (.5, "0.5"), (1, "1")]
RATES = ("2.8", "3.2", "3.9")
DATA = IMAGES.parent / "data"


def logistic_plots():
    destination = IMAGES / "T-13"
    DATA.mkdir(exist_ok=True)
    runs = [orbit(r, "0.23", 64) for r in RATES]
    nearby = orbit("3.9", "0.230001", 64)
    with (DATA / "logistic.csv").open("w", newline="") as out:
        writer = csv.writer(out, lineterminator="\n")
        writer.writerow(["t", *(f"r={r} x0=0.23" for r in RATES), "r=3.9 x0=0.230001"])
        for t, values in enumerate(zip(*runs, nearby)):
            writer.writerow([t, *(f"{value:.18f}" for value in values)])

    # The function graph is continuous in x. Its iterates are discrete in t.
    a, b, w, h = 70, 52, 866, 274
    xy = lambda x, y: (a + w*x, b + h*(1-y))
    graph = axes(a, b, w, h, Y_TICKS, Y_TICKS, "x", "f(x)")
    graph += polyline([xy(0, 0), xy(1, 1)], INK, 2, "8 6")
    for r, col in zip((2.8, 3.2, 3.9), (TEAL, "#6451a4", "#c65c12")):
        graph += polyline([xy(i/500, logistic(i/500, r)) for i in range(501)], col, 4)
        graph += dot(xy(1-1/r, 1-1/r), 5, col, "#fff")
    for i, (name, col) in enumerate([("y = x", INK), ("r = 2.8", TEAL),
                                    ("r = 3.2", "#6451a4"), ("r = 3.9", "#c65c12")]):
        x = 183 + i * 196
        graph += polyline([(x, 21), (x+45, 21)], col, 4, "8 6" if not i else "none")
        graph += text(x+55, 28, name, 23, "start", col)
    save_svg(destination / "logistic-function.svg", graph, 395)

    plots = []
    for i, (r, run, title, col) in enumerate(zip(
        RATES, runs, ("Fixed point", "Period two", "Irregular"),
        (TEAL, "#6451a4", "#c65c12"),
    )):
        x, y, w, h = 53 + 333*i, 74, 257, 202
        plots.append(text(x+w/2, 28, f"{title} · r = {r}", 23))
        plots.append(axes(x, y, w, h, [(j/32, str(j)) for j in range(0,33,8)],
                          Y_TICKS, "t", "x(t)"))
        for t in range(33):
            plots.append(dot((x + w*t/32, y + h*(1-float(run[t]))), 3.65, col))
    save_svg(destination / "logistic-trajectories.svg", "".join(plots), 342)

    # Plot absolute separation rather than two nearly superposed time series.
    x, y, w, h = 95, 55, 855, 233
    ticks = [(k / 7, "10⁻" + "⁰¹²³⁴⁵⁶⁷"[7 - k]) for k in (0, 2, 4, 6)] + [(1, "1")]
    plot = axes(x, y, w, h, [(t/60,str(t)) for t in range(0,61,10)],
                ticks, "t", "Absolute separation (log scale)")
    for t, (u, v) in enumerate(zip(runs[-1][:61], nearby)):
        d = abs(u-v)
        assert D("1e-7") <= d <= 1
        plot += dot((x + w*t/60, y - h*float(d.log10())/7), 4.2, TEAL)
    save_svg(destination / "logistic-sensitivity.svg", plot, 356)

    # 1201 decimal parameter values. Each column represents one value of r.
    x, y, w, h = 70, 45, 893, 292
    plot = axes(x, y, w, h, [(i/6, f"{2.8 + .2*i:.1f}") for i in range(7)],
                Y_TICKS, "r", "x(t)")
    marks = []
    for i in range(1201):
        r = D("2.800") + D(i) / 1000
        # On [0,1] the derivative has magnitude at most 4. Even 4**1128
        # can amplify rounding by fewer than 680 decimal orders of magnitude.
        # Keep a generous margin beyond the resolution used to draw each mark.
        states = orbit(r, "0.23", 1128, precision=720)[1001:]
        # Merge identical marks at drawing resolution only after iteration.
        for py in sorted({round(y+h*(1-float(s)), 2) for s in states}):
            marks.append(f"M{x+w*i/1200:.2f},{py:.2f}h.04")
    plot += (f'<path d="{"".join(marks)}" stroke="{TEAL}" stroke-width="1.25" '
             'stroke-linecap="round" opacity=".8"/>')
    save_svg(destination / "logistic-bifurcation.svg", plot, 406)


def binary_entropy(p):
    if not 0 <= p <= 1:
        raise ValueError("Probability outside [0,1]")
    return -fsum(q*log2(q) for q in (p, 1-p) if q)


def response(s, theta):
    return s**2 / (s**2 + theta**2)


def choice_plots():
    x, y, w, h = 100, 60, 810, 318
    def point(p, value):
        return x + w*p, y + h*(1-value)

    ticks = [(j/4, str(j/4)) for j in range(5)]
    plot = axes(x, y, w, h, ticks, Y_TICKS, "p = P(left)", "H(X) in bits")
    plot += polyline([point(i/500, binary_entropy(i/500)) for i in range(501)], TEAL, 4)
    for p in (0, .1, .5, .9, 1):
        value = binary_entropy(p)
        px, py = point(p, value)
        plot += dot((px,py), 7, ACCENT, "#fff")
        if p in (.1,.9):
            plot += text(px + (20 if p < .5 else -20), py + 12, f"{value:.3f}", 27,
                         "start" if p < .5 else "end")
    save_svg(IMAGES / "T-13/binary-entropy.svg", plot, 450)

    plot = axes(x, y, w, h, [(j/8,str(j)) for j in range(0,9,2)],
                Y_TICKS, "Stimulus s", "P(start)")
    plot += polyline([point(.25,0),point(.25,1)], "#697877", 2, "5 6")
    for theta, col, off in [(1, TEAL, -43), (4, "#c65c12", 39)]:
        plot += polyline([point(i/400, response(i/50, theta)) for i in range(401)], col, 5)
        plot += text(*point(.78, response(6.24, theta)-.1), f"θ = {theta}", 30, "start", col)
        value = response(2, theta)
        px, py = point(.25, value)
        plot += dot((px,py), 8, col, "#fff")
        plot += text(px+46, py+off, str(value), 27)
    save_svg(IMAGES / "T-12/response-threshold.svg", plot, 450)


def bridge():
    """Between the two junctions the straight branch is L and the bypass 2L."""
    left, top, length = 300, 85, 400
    right = left + length
    bottom = top + length/2
    short = [(left, top), (right, top)]
    long = [(left, top), (left, bottom), (right, bottom), (right, top)]
    def distance(nodes):
        return sum(hypot(a-c, b-d) for (a,b),(c,d) in zip(nodes, nodes[1:]))
    assert distance(long) == 2*distance(short)
    body = line((143,top),(left,top),INK,6) + line((right,top),(857,top),INK,6)
    body += polyline(long, "#c65c12", 8) + polyline(short, TEAL, 8)
    for x in (left,right):
        body += dot((x,top),11,INK)
    body += text(73,top+11,"Nest",40) + text(926,top+11,"Food",40)
    body += text(500,49,"Short branch · L",39,"middle",TEAL)
    body += text(500,345,"Long branch · 2L",39,"middle","#a94d0a")
    save_svg(IMAGES / "T-12/double-bridge.svg", body, 367)


def draw_network(positions, edges, source=None, shortcuts=(), centre=None):
    marked = set(shortcuts)
    picture = [
        line(positions[a], positions[b], ACCENT if (a, b) in marked else INK,
             4 if (a, b) in marked else 2.5)
        for a, b in sorted(edges)
    ]
    for node, position in enumerate(positions):
        color = ACCENT if node == source else "#edf3f4"
        picture.append(dot(position, 12, color, INK))
        if node == centre:
            picture.append(text(position[0] - 25, position[1] + 8, "A", 26))
    return "".join(picture)


def ring(n, centre_x, centre_y, radius):
    return [
        (centre_x + radius * sin(2 * pi * i / n),
         centre_y - radius * cos(2 * pi * i / n))
        for i in range(n)
    ]


FLEET = {
    # Undirected edges, source, relay removed during the exercise.
    "Path": ({(i, i + 1) for i in range(5)}, 0, 2),
    "Star": ({(0, i) for i in range(1, 6)}, 1, 0),
}


def distances(edges, source, offline=None):
    """Synchronous flood. The first arrival follows a shortest path."""
    graph = {}
    for a, b in edges:
        if offline not in (a, b):
            graph.setdefault(a, []).append(b)
            graph.setdefault(b, []).append(a)
    reached = {source: 0}
    queue = [source]
    for node in queue:
        for neighbour in graph.get(node, ()):
            if neighbour not in reached:
                reached[neighbour] = reached[node] + 1
                queue.append(neighbour)
    return reached


def metrics(n, edges):
    neighbours = [set() for _ in range(n)]
    for a, b in edges:
        neighbours[a].add(b)
        neighbours[b].add(a)
    total_distance = 0
    clustering = 0.0
    for node, adjacent in enumerate(neighbours):
        pairs = list(combinations(adjacent, 2))
        if pairs:
            clustering += sum(b in neighbours[a] for a, b in pairs) / len(pairs)
        reached = distances(edges, node)
        if len(reached) != n:
            raise ValueError("The mean shortest path here requires a connected graph.")
        total_distance += sum(reached.values())
    return clustering / n, total_distance / (n * (n - 1))


def flock_neighbours():
    # Coordinates are illustrative. Scaling preserves every distance rank.
    offsets = [(18, -8), (-23, 8), (49, 12), (-46, -23),
               (12, 49), (-13, -52), (81, -26), (-92, 24)]
    bird = "M-9 -5 Q-3 -5 0 0 Q4 -8 12 -8 Q6 -4 1 4 Q-4 0 -9 -5Z"
    marks = []
    counts = [sum(scale * hypot(x, y) <= 65 for x, y in offsets) for scale in (1, 2)]
    assert counts == [6, 2]
    for centre, scale, label in [(248, 1, "Compact flock"), (746, 2, "Same flock, spread out")]:
        marks.append(text(centre, 28, label, 26))
        marks.append(f'<circle cx="{centre}" cy="150" r="65" fill="#edf3f4" '
                     'stroke="#647b80" stroke-width="2" stroke-dasharray="6 4"/>')
        for dx, dy in [(0, 0), *offsets]:
            color = ACCENT if (dx, dy) == (0, 0) else INK
            x, y = centre + scale * dx, 150 + scale * dy
            marks.append(f'<path d="{bird}" transform="translate({x} {y})" fill="{color}"/>')
    save_svg(IMAGES / "T-14/flock-neighbours.svg", "".join(marks), 270)


def network_plots():
    destination = IMAGES / "T-14"
    path = [(65 + i * 75, 164) for i in range(6)]
    star = [(740, 164), *ring(5, 740, 164, 92)]
    compare = draw_network(path, FLEET["Path"][0], source=FLEET["Path"][1])
    compare += draw_network(star, FLEET["Star"][0], source=FLEET["Star"][1])
    compare += text(252, 50, "Path", 28) + text(740, 50, "Star", 28)
    save_svg(destination / "same-rule.svg", compare, 285)

    positions = [(500, 140), (250, 50), (730, 50), (510, 255)]
    clustering = draw_network(positions, {(0, 1), (0, 2), (0, 3), (1, 2)},
                              centre=0, shortcuts={(1, 2)})
    save_svg(destination / "clustering.svg", clustering, 280)

    n = 20
    lattice = {tuple(sorted((i, (i + jump) % n))) for i in range(n) for jump in (1, 2)}
    removed = {(0, 2), (6, 8), (12, 14)}
    added = {(0, 10), (6, 16), (2, 12)}
    rewired = (lattice - removed) | added
    compare = ""
    for centre, edges, marked, title in [
        (245, lattice, (), "Ring lattice"),
        (755, rewired, added, "Three rewired edges"),
    ]:
        compare += draw_network(ring(n, centre, 195, 115), edges, shortcuts=marked)
        c, length = metrics(n, edges)
        compare += text(centre, 40, title, 30)
        compare += text(centre, 360, f"Clustering {c:.2f}  ·  Mean path {length:.2f}", 25)
    save_svg(destination / "shortcuts.svg", compare, 388)


if __name__ == "__main__":
    logistic_plots()
    choice_plots()
    bridge()
    network_plots()
    flock_neighbours()
