# Worst-case and average work of PocketFFT in NumPy

[Paper (PDF)](paper/numpy_fft.pdf) · [AMS LaTeX](paper/numpy_fft.tex) · [Proofs](NumpyFFT) · [Literature audit](AUDIT.md) · [Experiments](experiments/README.md)

The default one-dimensional `numpy.fft.fft` in the audited NumPy builds calls PocketFFT. At the square of a prime, its planner skips the comparison with Bluestein's algorithm. The signal values do not matter. This contradicts the published worst-case guarantee for that planner.

For a prime $p>11$, one unscaled complex transform of length $p^2$ executes exactly $4p^3+6p^2-16p+6$ real binary additions, subtractions and multiplications in the model. At $1009^2=1{,}018{,}081$ that is **4,115,067,264 operations**. The formula counts the execution before compiler optimization. It excludes addressing, planning, memory traffic and unary sign changes.

## Main results

- The maximum over $n\le X$ is asymptotic to $2\beta X^{3/2}$, where $\beta=2$ for complex and $1$ for real transforms. The mean over integer lengths is asymptotic to $(4\beta/5)X^{3/2}/\log X$. The paper gives every fixed positive moment and a mean expansion to all logarithmic orders.
- The limit points of $W(n)/(\beta n^{3/2})$ are $[0,4/3]\cup[\sqrt{2},3/2]\cup\{2\}$. Only prime squares approach 2. The paper counts strict exceedances, including at 1, 3/2 and 2.
- Changing the length by one sample can change the work by a factor of order $\sqrt n/\log n$, with order $X/\log X$ witnesses in $(X,2X]$ in either direction. Padding changes the DFT.
- A uniformly fast planner must change decisions on a set of lower density at least $1-\log 2$. The paper also solves the different optimization problem of minimizing mean work under a fixed budget of plan changes.

These results concern the original largest-prime-factor shortcut, in an unbounded arithmetic model. Ordinarily used smooth lengths already have quasilinear work. There is no allegation of an incorrect Fourier transform. The result does not apply automatically to other FFT implementations.

## Verify the formal results

With Lean 4.19.0 and Lake available, run

```sh
sh check.sh
```

There are no external Lean dependencies. The script builds the library, reports the axioms of 18 declarations, checks four concrete evaluations and compares 176 recorded C++ operation counts to the Lean polynomials. See [axiom-report.txt](axiom-report.txt).

| File | Checked statement |
| --- | --- |
| [Factors](NumpyFFT/Factors.lean) | Prime factorization, unbounded primes, prime powers |
| [Planner](NumpyFFT/Planner.lean) and [Loops](NumpyFFT/Loops.lean) | Shortcut, integer scores, unrolled block counts, exact square polynomials |
| [Counterexample](NumpyFFT/Counterexample.lean) | For every constant and cutoff, some prime square violates the bound for every fallback budget |
| [Bounds](NumpyFFT/Bounds.lean) and [Reduction](NumpyFFT/Reduction.lean) | Finite envelope and two-sided cost reduction with the leading coefficient |
| [Gap](NumpyFFT/Gap.lean) | Finite upper bound outside prime squares with normalized leading coefficient 3/2 |
| [Repair](NumpyFFT/Repair.lean) and [Threshold](NumpyFFT/Threshold.lean) | Necessary and sufficient repair condition, bounded cutoff, failure of every diverging cutoff |
| [Certificate](NumpyFFT/Certificate.lean) | Sufficient score certificates for 61 and 149 and next-prime integer inequalities |

**Scope.** Lean counts the generic stages of a selected mixed-radix plan. That count is exact on unscaled prime squares. The lower bound transfers to any work function dominating the model. The paper separately audits the C++ correspondence, specialized stages, convolution-size search and fallback work. Analytic limits, the irrational-rotation argument and the measured timings are outside the formalization. One explicitly identified corollary uses the 2026 joint Dickman preprint.

## Reproduce the results

The [experiment guide](experiments/README.md) gives build commands and the original header digest. The independent census covers ten million lengths. The [simple repair](experiments/planner.patch) uses a cutoff of 11. The [certified repair](experiments/certified.patch) skips more comparisons and gives the same decisions in the exact model. The thresholds are sharp given only the size and smoothness constraints on the convolution. They need not be the largest possible for the particular size search. Either patch can slow down individual transforms or increase temporary storage.

Build the manuscript with `cd paper && latexmk -pdf numpy_fft.tex` or `cd paper && tectonic numpy_fft.tex`. The checked-in PDF was built using Tectonic.

**Priority.** The classical radix cost and the planner test were public. The [search record](AUDIT.md) found no earlier explicit disproof of the all-length claim for this selector. That evidence cannot establish priority.
