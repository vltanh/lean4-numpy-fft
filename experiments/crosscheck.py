"""Independent integer-arithmetic census. Run on a 64-bit host with NumPy.
The score is scaled by 10 so the weight 1.1 becomes exact.
"""

import csv
from pathlib import Path

import numpy as np


def smooth(limit, factors=(2, 3, 5, 7, 11)):
    if not factors:
        yield 1, 0
        return
    p = factors[0]
    t = 1
    weight = 0
    while t <= limit:
        for v, s in smooth(limit // t, factors[1:]):
            yield v * t, s + weight
        weight += (10 if p <= 5 else 11) * p
        t *= p


def check(end):
    data = sorted(smooth(4 * end))
    smooth_n, weights = np.array(data, dtype=np.int64).T
    # On the square-root branch all prime factors are at most sqrt(end).
    # Remove only those primes and reject all unresolved residuals.
    from math import isqrt

    primes = []
    for q in range(2, isqrt(end) + 1):
        if all(q % p for p in primes if p * p <= q):
            primes.append(q)
    count = np.zeros(5, dtype=np.int64)
    block = 250000
    for lo in range(50, end + 1, block):
        hi = min(end + 1, lo + block)
        n = np.arange(lo, hi, dtype=np.int64)
        rem = n.copy()
        w = np.zeros_like(n)
        largest = np.zeros_like(n)
        for p in primes:
            if p * p >= hi:
                break
            largest[(-lo) % p :: p] = p
            power = p
            while power < hi:
                rem[(-lo) % power :: power] //= p
                w[(-lo) % power :: power] += (10 if p <= 5 else 11) * p
                power *= p
        gate = (rem == 1) & (largest**2 <= n)
        idx = np.searchsorted(smooth_n, 2 * n[gate] - 1)
        b = 3 * smooth_n[idx] * weights[idx]
        c = n[gate] * w[gate]
        count += (
            len(c),
            (c > b).sum(),
            (c > 2 * b).sum(),
            (c > 5 * b).sum(),
            (c == b).sum(),
        )
    return count.tolist()


if __name__ == "__main__":
    csvpath = Path(__file__).with_name("census.csv")
    with csvpath.open() as f:
        rows = list(csv.DictReader(f))
    for row in rows:
        end = int(row["max_n"])
        totals = check(end)
        expected = [
            int(row[k])
            for k in [
                "square_root_gate_n_ge_50",
                "complex_reversals",
                "real_reversals",
                "complex_gt_5x",
            ]
        ]
        print(
            end,
            "exact",
            totals[:4],
            "C++ double",
            expected,
            "complex exact ties",
            totals[4],
        )
        if totals[:4] != expected:
            raise ValueError("Census disagrees with recorded output")
