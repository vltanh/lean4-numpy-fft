import csv
import json
import statistics
from pathlib import Path

root = Path(__file__).resolve().parent
with (root / "patch_times.csv").open() as f:
    rows = list(csv.reader(f))[1:]
for n in dict.fromkeys(r[0] for r in rows):
    samples = [row[2:] for row in rows if row[0] == n]
    t = [statistics.median(map(float, col)) for col in zip(*samples)]
    print(
        n,
        "original and patched times for complex and real plans (ms)",
        *(round(x, 3) for x in t),
        "speedups",
        round(t[0] / t[1], 3),
        round(t[2] / t[3], 3),
    )
for v in json.loads((root / "timings.json").read_text())["benchmarks"]:
    m = {k: statistics.median(s) for k, s in v["times_ms"].items()}
    assert m == v["median_ms"]
    a, b, c, d, e, f, g, h, i = m.values()
    print(
        v["n"],
        "NumPy FFT, neighbor, split, rFFT, rFFT neighbor (ms)",
        *(round(x, 2) for x in [a, b, i, c, d]),
        "same length ratio",
        round(a / i, 3),
        "rFFT adjacent ratio",
        round(c / d, 3),
    )
