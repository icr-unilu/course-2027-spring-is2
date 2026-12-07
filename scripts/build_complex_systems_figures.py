#!/usr/bin/env python3
"""Build the plots and worked network examples for T-13 and T-14."""
from itertools import combinations
from math import cos, pi, sin
from pathlib import Path

from diagram_support import ACCENT, INK, text, save_svg

IMAGES = Path(__file__).resolve().parents[1] / "images"
TEAL = "#167969"
GRID = "#d1dcde"


def orbit(r, initial, steps):
    states = [initial]
    for _ in range(steps):
        x = states[-1]
        states.append(r * x * (1 - x))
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


def trace(r, initial, x, y, width, height, start, end, color, dash="none"):
    states = orbit(r, initial, end)
    points = [
        (x + width * (t - start) / (end - start), y + height * (1 - states[t]))
        for t in range(start, end + 1)
    ]
    return polyline(points, color, dash=dash)


def logistic_plots():
    destination = IMAGES / "T-13"
    plots = []
    for index, (r, title) in enumerate([(2.8, "Fixed point"), (3.2, "Two-cycle"), (3.9, "Irregular")]):
        x, y, w, h = 63 + 333 * index, 82, 240, 178
        plots.append(text(x + w / 2, 36, f"{title} · r={r}", 25))
        plots.append(axes(x, y, w, h, [(0, "40"), (1, "64")],
                          [(0, "0"), (.5, "0.5"), (1, "1")], "step", "state"))
        plots.append(trace(r, .23, x, y, w, h, 40, 64, TEAL))
    save_svg(destination / "logistic-trajectories.svg", "".join(plots), 330)

    x, y, w, h = 89, 84, 850, 220
    plots = [axes(x, y, w, h, [(0, "0"), (.5, "30"), (1, "60")],
                  [(0, "0"), (.5, "0.5"), (1, "1")], "step", "state")]
    for col, init, dash, key_x in [(TEAL, .23, "none", 320), (ACCENT, .230001, "7 6", 650)]:
        plots.append(trace(3.9, init, x, y, w, h, 0, 60, col, dash))
        plots.append(polyline([(key_x - 120, 35), (key_x - 75, 35)], col, dash=dash))
        plots.append(text(key_x, 42, f"initial {init}", 23))
    save_svg(destination / "logistic-sensitivity.svg", "".join(plots), 373)

    x, y, w, h = 89, 40, 850, 252
    plot = axes(x, y, w, h, [(0, "2.8"), (1/3, "3.2"), (2/3, "3.6"), (1, "4.0")],
                [(0, "0"), (.5, "0.5"), (1, "1")], "parameter r", "state")
    # Round to plot pixels so repeated points render as a single mark.
    marks = set()
    for i in range(801):
        r = 2.8 + 1.2 * i / 800
        for state in orbit(r, .23, 356)[301:]:
            marks.add((round(x + w * i / 800), round(y + h * (1 - state))))
    points = "".join(f"M{px},{py}h.5" for px, py in sorted(marks))
    plot += (
        f'<path d="{points}" stroke="{TEAL}" stroke-width="1.5" '
        'stroke-linecap="round" opacity=".8"/>'
    )
    save_svg(destination / "logistic-bifurcation.svg", plot, 363)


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
        reached = {node: 0}
        queue = [node]
        for a in queue:
            for b in neighbours[a] - reached.keys():
                reached[b] = reached[a] + 1
                queue.append(b)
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
    compare = draw_network(path, {(i, i + 1) for i in range(5)}, source=0)
    compare += draw_network(star, {(0, i) for i in range(1, 6)}, source=1)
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
    network_plots()
    flock_neighbours()
