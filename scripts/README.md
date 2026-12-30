# Figures and worked examples

Run these commands from the repository root with Python 3.10 or later. The generators use the standard library. The SVG, CSV and JSON files are kept in the repository so the decks also compile directly with Typst.

```sh
python3 scripts/rebuild.py
python3 scripts/rebuild.py --check
```

The first command writes the assets and runs the tests. The second runs the generators in a temporary directory, compares each output byte for byte with the stored file, then tests numerical values and drawing coordinates. The build workflow runs this check before compiling the slides.

When adding a computed figure, put its inputs and equations in a `build_*.py` script and test a known result in `test_examples.py`. Use a fixed seed and record the parameters for stochastic experiments. Keep measured values separate from simulations, with the original units, summary statistic and source.

## Numerical experiments

- [T-12 and T-13](build_complex_systems_figures.py) use the same bridge geometry. The branches measure 400 and 800 drawing units between the junctions. The response curves use exponent 2 and thresholds 1 and 4.
- The logistic map is `x[t+1] = r * x[t] * (1 - x[t])`. [The CSV](../data/logistic.csv) includes step zero and 64 updates for each run. The three plots of iterates show steps 0–32. The sensitivity plot shows the absolute difference for steps 0–60 at `r = 3.9`, starting from 0.23 and 0.230001. The calculation uses 90 decimal digits and the CSV displays 18 places.
- The bifurcation plot starts each of 1,201 runs at 0.23 with `r = 2.800, 2.801, …, 4.000`. It discards steps 1–1,000 and plots steps 1,001–1,128. It uses 720 decimal digits to limit error growth and merges overlapping marks only at drawing resolution. [Tests](test_examples.py) recompute selected columns at higher precision.
- The entropy plot uses base-two logarithms with zero contribution from events of probability zero. T-14 uses the actual adjacency sets for the figures, shortest paths, clustering and reachability after a failure.

## Other assets

- [Worked examples](build_examples.py) supply [Typst table values](../data/examples.json), including graph searches, Bayesian localisation, controller outputs, action values, Boolean dynamics, decoding probabilities and token costs. The costs are illustrative. T-15 and T-16 share the timestamps in [the incident log](../themes/belval-incident.typ).
- T-09 plots the observed medians from [Wittlinger, Wehner and Wolf (2006), Fig. 3A](https://doi.org/10.1126/science.1126912). The RRT illustration uses a fixed tree, sample and extension limit.
- [Reasoning examples](build_reasoning_figures.py) derive a two-step relation from two sales and find a shortest counterexample to mutual exclusion. The atomic variant checks every reachable state.
- [Autonomy diagrams](build_autonomy_figures.py) are schematics. The optional extraction from Odell's original PDF requires PyMuPDF and the source document. The default build leaves that excerpt, photographs and other source illustrations unchanged.
