#!/usr/bin/env python3
"""Build the plots for T-13."""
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



if __name__ == "__main__":
    logistic_plots()
