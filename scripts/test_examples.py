"""Independent checks for the numerical examples and the rendered SVG coordinates."""
from collections import defaultdict
import csv
from decimal import Decimal as D, localcontext
import json
from math import dist, log10, log2
from pathlib import Path
import re
import unittest
from xml.etree import ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
VALUES = json.loads((ROOT / "data/examples.json").read_text(encoding="utf-8"))


def elements(name, kind):
    svg = ET.parse(ROOT / "images" / (name + ".svg"))
    return svg.findall(f".//{{*}}{kind}")


def points(polyline):
    return [tuple(map(float, s.split(","))) for s in polyline.get("points").split()]


def iterate(rate, initial, n, precision=150):
    """Use a different expression and more digits than the plot generator."""
    with localcontext() as ctx:
        ctx.prec = precision
        x = D(initial)
        result = [x]
        for _ in range(n):
            x = D(rate) * (x - x*x)
            result.append(x)
        return result


class CourseExamples(unittest.TestCase):
    def test_logistic_map(self):
        with (ROOT / "data/logistic.csv").open(newline="") as src:
            rows = list(csv.reader(src))[1:]
        rates = ("2.8", "3.2", "3.9", "3.9")
        runs = [iterate(r, seed, 64) for r, seed in zip(rates, [".23"]*3 + [".230001"])]
        self.assertEqual(len(rows), 65)
        for t, row in enumerate(rows):
            self.assertEqual(row, [str(t)] + [f"{run[t]:.18f}" for run in runs])

        # Verify the graph coordinates as well as the data used to create them.
        marks = elements("T-13/logistic-trajectories", "circle")
        self.assertEqual(len(marks), 3*33)
        for index, mark in enumerate(marks):
            column, t = divmod(index, 33)
            self.assertAlmostEqual(float(mark.get("cx")), 53+333*column+257*t/32, delta=.0051)
            self.assertAlmostEqual(float(mark.get("cy")), 276-202*float(runs[column][t]), delta=.0051)
        separation = elements("T-13/logistic-sensitivity", "circle")
        self.assertEqual(len(separation), 61)
        for t, mark in enumerate(separation):
            gap = abs(runs[2][t] - runs[3][t])
            self.assertAlmostEqual(float(mark.get("cy")), 55-233*log10(gap)/7, delta=.0051)
        curves = elements("T-13/logistic-function", "polyline")[1:4]
        self.assertEqual(len(curves), 3)
        for r, curve in zip(rates, curves):
            self.assertEqual(len(points(curve)), 501)
            for i, (x, y) in enumerate(points(curve)):
                u = i/500
                self.assertAlmostEqual(x, 70 + 866*u, delta=.0051)
                self.assertAlmostEqual(y, 326 - 274*float(r)*u*(1-u), delta=.0051)

    def test_bifurcation(self):
        path = max((p.get("d") for p in elements("T-13/logistic-bifurcation", "path")), key=len)
        columns = defaultdict(set)
        for x, y in re.findall(r"M([\d.]+),([\d.]+)h", path):
            columns[x].add(y)
        self.assertEqual(len(columns), 1201)
        # Re-evaluate fixed, periodic and chaotic cases including the endpoints.
        for i in (0, 200, 400, 770, 1000, 1100, 1200):
            r = D("2.8") + D(i)/1000
            values = iterate(r, ".23", 1128, precision=785)[1001:]
            expected = {f"{45 + 292*(1-float(x)):.2f}" for x in values}
            self.assertEqual(columns[f"{70+893*i/1200:.2f}"], expected)

    def test_foraging(self):
        branches = [points(p) for p in elements("T-12/double-bridge", "polyline")]
        self.assertEqual(len(branches), 2)
        lengths = sorted(sum(dist(a, b) for a, b in zip(row, row[1:])) for row in branches)
        self.assertEqual(lengths, [400, 800])
        medians = [(float(m.get("cx"))-225)/42 for m in elements("T-09/ant-odometer", "circle")]
        self.assertEqual(medians, [5.75, 10.20, 15.30])
        for curve, threshold in zip(elements("T-12/response-threshold", "polyline")[1:], [1, 4]):
            for i, (x, y) in enumerate(points(curve)):
                s = i/50
                self.assertAlmostEqual(y, 60+318/(1+(s/threshold)**2), delta=.0051)

    def test_entropy(self):
        curve, = elements("T-13/binary-entropy", "polyline")
        for i, (x, y) in enumerate(points(curve)):
            p = i/500
            h = -p*log2(p)-(1-p)*log2(1-p) if 0 < p < 1 else 0
            self.assertAlmostEqual(y, 378-318*h, delta=.0051)
        self.assertEqual([row[-1] for row in VALUES["dynamics"]["info"]], ["1 bit", "0 bits"])

    def test_robotics(self):
        data = VALUES["search"]
        self.assertEqual([row[-1] for row in data["results"]], ["6", "6", "6", "4", "4"])
        self.assertEqual(data["results"][-1][1], "A, B, C")
        self.assertEqual((data["late"], data["early"]), ("10", "6"))
        self.assertEqual(data["moves"], ["6", "5"])
        self.assertEqual(VALUES["learning"], {"target": "0.62", "q": "0.41", "ret": "0.62"})
        self.assertEqual([(r["rounds"], r["reached"]) for r in VALUES["fleet"]],
                         [("5", "2"), ("2", "1")])

    def test_incident(self):
        gen = VALUES["generation"]
        self.assertEqual([row[-1] for row in gen["table"]], [f"{i/46:.4f}" for i in (36, 9, 1)])
        self.assertEqual((gen["seconds"], gen["total"]), ("180", "0.0035"))


if __name__ == "__main__":
    unittest.main()
