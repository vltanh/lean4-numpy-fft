"""Reproduce default-call timings. No dependency except NumPy, optional SciPy.
Run python benchmark.py --full --scipy > new_timings.json for the full experiment.
"""

import json
import platform
import random
from argparse import ArgumentParser
from statistics import median
from time import perf_counter_ns

import numpy as np


def split_fft(x, p):
    """Same-length 1-D DFT with one Cooley–Tukey split, including twiddle setup."""
    m = len(x) // p
    a = np.fft.fft(x.reshape(m, p), axis=0)
    a *= np.exp(
        (-2j * np.pi / len(x)) * (np.arange(m)[:, None] * np.arange(p)[None, :])
    )
    return np.fft.fft(a, axis=1).T.copy().reshape(-1)


def compare(n, p, delta, reps, use_scipy):
    rng = np.random.default_rng(20261220 + n)
    x = rng.standard_normal(max(n, n + delta))
    tests = {}
    libraries = {"numpy": np.fft}
    if use_scipy:
        import scipy.fft

        libraries["scipy"] = scipy.fft
    for name, lib in libraries.items():
        for f in ["fft", "rfft"]:
            for s in (n, n + delta):
                tests[f"{name}.{f}({s})"] = (getattr(lib, f), (x[:s],))
    tests[f"numpy.split({n})"] = (split_fft, (x[:n], p))
    a = np.fft.fft(x[:n])
    b = split_fft(x[:n], p)
    err = float(np.sqrt((abs(a - b) ** 2).sum() / (abs(a) ** 2).sum()))
    if err > 1e-10 or not np.isfinite(err):
        raise ValueError(f"Different DFT, relative error {err}")
    del a, b
    times = {k: [] for k in tests}
    order = list(tests)
    shuffle = random.Random(100 + n)
    for rep in range(reps + 1):
        shuffle.shuffle(order)
        for key in order:
            f, args = tests[key]
            start = perf_counter_ns()
            y = f(*args)
            dt = (perf_counter_ns() - start) * 1e-6
            del y
            if rep:
                times[key].append(round(dt, 5))
    return {
        "n": n,
        "p": p,
        "adjacent": n + delta,
        "relative_l2_error": err,
        "median_ms": {k: median(t) for k, t in times.items()},
        "times_ms": times,
    }


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--full", action="store_true")
    parser.add_argument("--scipy", action="store_true")
    parser.add_argument("--reps", type=int, default=5)
    args = parser.parse_args()
    info = {
        "numpy": np.__version__,
        "python": platform.python_version(),
        "architecture": platform.machine(),
        "dtype": "float64",
        "warmups": 1,
        "repetitions": args.reps,
    }
    if args.scipy:
        import scipy

        info["scipy"] = scipy.__version__
    pairs = [(99999, 271, 1)]
    if args.full:
        pairs += [(1009**2, 1009, -1), (2073599, 1439, 1), (4409999, 2099, 1)]
    print('{"environment":', json.dumps(info), ',"benchmarks":[', flush=True)
    for i, case in enumerate(pairs):
        print(
            "," if i else "",
            json.dumps(compare(*case, args.reps, args.scipy), indent=2),
            flush=True,
        )
    print("]}")
