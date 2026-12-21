# Worst-case and average work of PocketFFT in NumPy, in Lean 4

[![Lean Action CI](https://github.com/formal-audit/lean4-numpy-fft/actions/workflows/lean.yml/badge.svg?branch=main)](https://github.com/formal-audit/lean4-numpy-fft/actions/workflows/lean.yml?query=branch%3Amain)

Why can a prime square be slower than a prime length? At $n=p^2$ the largest prime factor is exactly $\sqrt n$. That equality makes the [PocketFFT selector](experiments/vendor/pocketfft_hdronly.h#L2523-L2577) skip its comparison with Bluestein. Both radix-$p$ stages then use direct summation.

For $p=1009$, an unscaled complex transform of length $1{,}018{,}081$ takes **4,115,067,264 binary scalar operations** in the audited C++ source. This happens for every input signal. As $p$ grows, the count rules out the advertised $O(n\log n)$ worst-case bound for this selector.

[Manuscript (PDF)](docs/paper/main.pdf) · [Manuscript source](docs/paper/) · [Results by theorem](docs/results.md) · [Source versions and prior work](docs/prior-work.md) · [Experiments](experiments/README.md)

![Normalized work has limit intervals from zero to four thirds and from the square root of two to three halves. The isolated limit two comes from prime squares.](docs/figures/spectrum.svg)

*The manuscript classifies the limits of normalized work. On the square-root branch, write $n=rpq$ with $p\ge q$ the largest prime occurrences. The cofactor $r$ determines which interval can occur. Lean proves the finite upper gap outside prime squares.*

## Definitions

Let $P(n)$ be the largest prime factor and $A(n)$ the sum of prime factors with multiplicity. The selector forces mixed radix when $n<50$ or $P(n)^2\le n$. Otherwise it compares a weighted mixed-radix score with a convolution score. The leading contribution depends on the restricted sum

$$
S(n)=\mathbf 1_{P(n)^2\le n}\,A(n).
$$

The [integer model](NumpyFFT/Defs.lean) counts real binary additions, subtractions and multiplications in the generic stages of one unscaled execution. This count $Q(n,b)$ uses an integer comparison budget $b$. It is exact on prime squares with $p>11$. Full work $W(n)$ includes specialized stages and the Bluestein path. The coefficient $\beta$ is 2 for complex transforms and 1 for real transforms.

## Results

The [Challenge](Palomar/Challenge.lean) states the following results in `NumpyFFTChallenge`. The [Solution](Palomar/Solution.lean) proves them from the [library](NumpyFFT.lean).

| Declaration | Statement |
| --- | --- |
| `factor_spec`, `power_factors`, `bypass_power` | Factor lists multiply to the input and contain primes. Powers of a prime repeat its radix and bypass comparison from exponent two onward. |
| `loops_eq_stage` | The unrolled block counts equal the generic stage polynomial. |
| `square_exact`, `benchmark` | Exact counts at prime squares and at $1009^2$, for every comparison budget. |
| `counterexample`, `not_nearLinear` | For each bound and cutoff, a single prime square defeats the bound simultaneously for every budget. |
| `dominates_counterexample` | Any work function dominating the generic count inherits the obstruction. |
| `envelope`, `smooth_budget`, `all_lengths` | A product inequality and a smooth convolution bound give an explicit $O(n^{3/2})$ envelope. |
| `reduction` | For $n\ge50$ and admissible budgets, $\beta nS(n)-22H(n)\le Q(n,b)\le\beta nS(n)+2400H(n)$, with $H(n)=n(1+\lfloor\log_2 n\rfloor)$. |
| `off_square`, `counted_gap` | Away from prime squares, the leading upper coefficient drops from 2 to $3/2$ after normalization by $\beta n^{3/2}$. |
| `repair_iff` | Given a quasilinear comparison budget, generic work is quasilinear exactly when $A(n)=O(\log n)$ on forced lengths. |
| `no_growing_shortcut` | Every largest-factor cutoff tending to infinity fails, regardless of the budget. |
| `bounded_cutoff`, `patched` | Any fixed cutoff, in particular 11, suffices under admissible budgets. |
| `safe_cap`, `decision_iff` | Cutoffs 61 for complex and 149 for real preserve the exact score comparison at eligible convolution sizes. |
| `cap_next` | The certificate inequalities reverse at the next primes, 67 and 151. |

The paper derives the full-work limits by combining the stage counts with a source analysis and prime estimates. For lengths weighted uniformly through $X$,

$$
\max_{n\le X} W(n)\sim 2\beta X^{3/2},\qquad
\frac1X\sum_{n\le X} W(n)\sim\frac{4\beta}{5}\frac{X^{3/2}}{\log X}.
$$

The [result index](docs/results.md#manuscript-index) covers strict exceedances, positive moments, the logarithmic expansion of the mean, adjacent-length ratios and optimal budgets for plan changes. These analytic results, the correspondence to C++, convolution-size search, infinite sharpness argument and timings are outside Lean. The analysis concerns work before compiler optimization. It makes no assertion about errors in Fourier coefficients.

## Proof outline

At $p^2$, each stage has $p$ groups with a direct radix-$p$ kernel. Substituting the prefix products $1,p$ in the [loop counts](NumpyFFT/Loops.lean) gives the following totals.

| Transform | Work for prime $p>11$ | At $p=1009$ |
| --- | ---: | ---: |
| Complex, either direction | $4p^3+6p^2-16p+6$ | 4,115,067,264 |
| Real forward | $2p^3+2p^2-8p+4$ | 2,056,515,552 |
| Real backward | $2p^3+3p^2-8p+3$ | 2,057,533,632 |

Each polynomial is at least $p^3$. Unbounded primes make this larger than any constant multiple of $p^2\log(p^2)$. For the upper gap, remove the least factor from a shortcut length that is not a prime square at least 50 and bound the remaining sum by its product and largest factor.

| Step | Lean |
| --- | --- |
| Factor lengths and evaluate prime powers | [Factors](NumpyFFT/Factors.lean), [Planner](NumpyFFT/Planner.lean) |
| Exceed every quasilinear bound | [Counterexample](NumpyFFT/Counterexample.lean) |
| Bound stage errors and isolate prime squares | [Bounds](NumpyFFT/Bounds.lean), [Reduction](NumpyFFT/Reduction.lean), [Gap](NumpyFFT/Gap.lean) |
| Characterize forced lengths and certify comparisons | [Repair](NumpyFFT/Repair.lean), [Threshold](NumpyFFT/Threshold.lean), [Certificate](NumpyFFT/Certificate.lean) |

The [simple patch](experiments/planner.patch) uses 11. The [certified patch](experiments/certified.patch) saves more comparisons with the same exact decisions. Both retain the exception for $n<50$. The sharpness result uses only smoothness and size constraints on the convolution. Actual speed and storage depend on the machine and plan.

## Prior work

[Cooley and Tukey](https://doi.org/10.1090/S0025-5718-1965-0178586-1) relate work to radices. [Diaconis](https://doi.org/10.1016/0196-6774(80)90022-X) studies averages and distributions for unrestricted mixed radix. The square-root test removes the entire leading term when $P(n)>\sqrt n$. An [OpenTURNS review](https://github.com/openturns/openturns/pull/3454#pullrequestreview-6079808038) describes overflow in the same test on 32-bit machines. The prime-square example persists under exact arithmetic. [Literature, version boundaries and formal precedents](docs/prior-work.md)

## Verification

Lean 4.37.1 uses only the standard library. The verification script needs Python 3 with PyYAML and Linux with Bubblewrap for Comparator. Run from the repository root.

```sh
bash scripts/check.sh
```

[Verification guide](docs/verification.md) · [Axiom report](docs/axiom-report.txt) · [Comparator configuration](Palomar/comparator.json) · [Palomar metadata](Palomar/formalization.yaml)

## Layout

```text
NumpyFFT/     factors, selector, loop counts, cost bounds and repairs
Palomar/      Challenge, Solution, Comparator configuration and metadata
docs/         manuscript, figures, result map, prior work and verification
scripts/      axiom audit, operation replay and reproducibility checks
experiments/  pinned header, patches, instrumentation and data
```

[Repository guide](docs/layout.md)

## Credits

The-Anh Vu-Le maintains the repository. [Credits](docs/CREDITS.md)

## License

[Apache-2.0](LICENSE). The [PocketFFT header](experiments/vendor/pocketfft_hdronly.h) carries its own redistribution terms.
