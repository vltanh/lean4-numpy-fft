"""Two independent finite counts for the analytic mean expansion. Python 3.10+."""

from array import array
from bisect import bisect_right
from math import isqrt


def primes_upto(limit):
    sieve = bytearray([1]) * (limit + 1)
    sieve[:2] = b"\x00\x00"
    for p in range(2, isqrt(limit) + 1):
        if sieve[p]:
            sieve[p * p :: p] = bytes((limit - p * p) // p + 1)
    return [i for i, bit in enumerate(sieve) if bit]


def count_by_factors(limit):
    """Trial factorization with a table of least divisors. Includes multiplicity."""
    first = array("I", range(limit + 1))
    for p in range(2, isqrt(limit) + 1):
        if first[p] == p:
            for j in range(p * p, limit + 1, p):
                if first[j] == j:
                    first[j] = p
    distinct = repeats = 0
    for n in range(2, limit + 1):
        m, prev, a, b = n, 0, 0, 0
        while m > 1:
            p = first[m]
            if prev == p:
                b += p
            else:
                a += p
            prev = p
            m //= p
        if prev * prev <= n:
            distinct += n * a
            repeats += n * b
    return distinct, repeats


def subtraction(limit):
    """Sum over p <= m and subtract triples with q > p*r by prime prefix sums."""
    primes = primes_upto(limit // 2)
    prefix = [0]
    for q in primes:
        prefix.append(prefix[-1] + q)
    t = rsum = 0
    y = isqrt(limit)
    for p in primes[: bisect_right(primes, y)]:
        h = limit // p
        t += p * p * ((h * (h + 1) - (p - 1) * p) // 2)
        for r in range(1, y // p + 1):
            low, high = p * r, limit // (p * r)
            rsum += (
                r
                * p
                * p
                * (
                    prefix[bisect_right(primes, high)]
                    - prefix[bisect_right(primes, low)]
                )
            )
    return t, rsum


if __name__ == "__main__":
    print("X,T,R,distinct,repeated,sum_nS")
    for x in (100, 1000, 10_000, 100_000, 1_000_000, 10_000_000):
        a, b = count_by_factors(x)
        t, r = subtraction(x)
        if t - r != a:
            raise ValueError((x, t, r, a))
        print(x, t, r, a, b, a + b, sep=",")
