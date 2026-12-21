# Literature, source and verification audit

Search cutoff is December 20, 2026. The question was whether someone had already shown that the PocketFFT selector used by NumPy can take superlinearithmic work even when Bluestein is available. The contribution should be framed as a counterexample to an implementation guarantee. The broad cost phenomenon was known much earlier.

## What is being disputed?

| Evidence | Scope of statement |
| --- | --- |
| [NumPy 1.17 release notes](https://numpy.org/doc/stable/release/1.17.0-notes.html) | Introduces PocketFFT and explains how Bluestein is intended to preserve quasilinear time at lengths containing large prime factors. It does not state a new theorem about the mathematical DFT. |
| [PocketFFT README](https://github.com/mreineck/pocketfft/blob/33ae5dc94c9cdc7f1c78346504a85de87cadaa12/README.md) | Gives the worst-case complexity assurance for sizes with large prime factors. |
| [Sakai et al., IEEE Access 2023](https://doi.org/10.1109/ACCESS.2023.3319400), [author copy](https://researchmap.jp/akirasakai/published_papers/43608514/attachment_file.pdf) | Page 107383 describes automatic selection for arbitrary NumPy lengths and gives the worst-case bound. The methods list NumPy 1.25.0. This is a background statement. The paper's ultrasound classification results are outside the claim. |
| [SciPy 1.17.0 FFT notes](https://docs.scipy.org/doc/scipy-1.17.0/reference/generated/scipy.fft.fft.html) | Explicitly states a never-worse guarantee. [SciPy 1.18](https://docs.scipy.org/doc/scipy/release/1.18.0-notes.html) changed backends. No result here is attributed to the new backend. |

A single very large prime length is handled by the comparison. Prime squares have an unbounded prime factor yet skip it. If “large” is interpreted narrowly as strictly larger than the square root, the complexity argument for that restricted class is correct. The universal claim is false.

## The source chain

- [NumPy 1.17 C source](https://github.com/numpy/numpy/blob/v1.17.0/numpy/fft/pocketfft.c#L2080) has the complex and real tests at 2080 and 2140. The central loops start at 803, 1292 and 1591.
- [NumPy 1.25 C source](https://github.com/numpy/numpy/blob/v1.25.0/numpy/fft/_pocketfft.c#L2088) has the tests at 2088 and 2148. Inspect [complex execution](https://github.com/numpy/numpy/blob/v1.25.0/numpy/fft/_pocketfft.c#L808) and real execution at 1299 and 1598. Direct summation at the two radix-p stages gives the same lower-bound order. The complete operation polynomials in the paper are for the C++ header.
- The NumPy [C++ submodule update](https://github.com/numpy/numpy/commit/760a1892ce1505bd8620d3f79917b0f98b99db48) references [33ae5dc9](https://github.com/mreineck/pocketfft/blob/33ae5dc94c9cdc7f1c78346504a85de87cadaa12/pocketfft_hdronly.h#L2523). The [2.3.5](https://github.com/numpy/numpy/blob/v2.3.5/numpy/fft/_pocketfft_umath.cpp#L124) and [2.5.0](https://github.com/numpy/numpy/blob/v2.5.0/numpy/fft/_pocketfft_umath.cpp#L124) wrappers include this backend and request the corresponding complex and real plans on lines 124, 172 and 258. Timings used NumPy 2.3.5.
- See [experiments](experiments/README.md) for exact C++ source identifiers and numerical checks. Every asymptotic statement assumes exact length arithmetic without overflow or memory limits. Work counts use source-level arithmetic before vectorization, fusion or constant folding. In the lower bound the comparison calculation is unreachable.

## Prior results and the boundary of novelty

1. [Cooley and Tukey, 1965](https://doi.org/10.1090/S0025-5718-1965-0178586-1) give the factor-dependent cost of radix decomposition. [GSL](https://www.gnu.org/software/gsl/doc/html/fft.html) documents a quadratic general module. Direct radix-p work on a square length is an immediate classical consequence.
2. [Rader, 1968](https://doi.org/10.1109/PROC.1968.6477) handles primes by convolution. [Bluestein, 1970](https://doi.org/10.1109/TAU.1970.1162132) also describes a different square-length construction with exponent 3/2. In this counterexample the selector never runs Bluestein. [Frigo and Johnson, 2005](https://doi.org/10.1109/JPROC.2004.840301) describe a distinct planning strategy in FFTW3.
3. [Alladi and Erdős, 1977](https://www.renyi.hu/~p_erdos/1977-15.pdf) study the sum of prime factors. [Erdős and Ivić, 1980](https://www.renyi.hu/~p_erdos/1980-08.pdf) compare additive functions and the largest prime factor. Dickman's 1930 law supplies the one-variable limiting distribution.
4. [Diaconis, 1980](https://doi.org/10.1016/0196-6774(80)90022-X) analyzes classical FFT moments and distributions, including the unrestricted additive cost, and reviews fast treatment of prime stages. See also his [1981 summary](https://doi.org/10.1007/978-1-4613-9464-8_7). The arithmetic function for the selector here deletes the whole leading cost when the largest prime exceeds the square root. That changes the exponent of the mean. Our second-order subtraction is specific to this restriction.
5. [Joint Dickman law for consecutive integers](https://github.com/openai/math/tree/main/preprints/The-joint-Dickman-law-for-consecutive-integers-September-24-2026) and its [formalization scope](https://github.com/openai/math/blob/main/lean/docs/012.md) provide the external input to Corollary 9 alone. The sharp adjacent-ratio theorem is proved separately using elementary estimates on prime factors.

## Search log and strongest possible precedents

Web searches, full-text preprint searches, GitHub issue, pull-request and commit searches used combinations of PocketFFT, NumPy FFT, SciPy FFT, Bluestein, worst case, complexity, large prime factor, repeated factors, prime squares, square of a prime, semiprimes, slow composite, square root, sqrt, largest_prime_factor, n^1.5, n^(3/2), Dickman, Diaconis, average running time, and restricted sums of prime factors. We also surveyed upstream [issues](https://github.com/mreineck/pocketfft/issues?q=is%3Aissue) and [pull requests](https://github.com/mreineck/pocketfft/pulls?q=is%3Apr). Search rankings, indexes and discussion histories change.

- NumPy [11885](https://github.com/numpy/numpy/issues/11885) and [11888](https://github.com/numpy/numpy/pull/11888) concern adoption, near-prime inputs and benchmarks. [11886](https://github.com/numpy/numpy/issues/11886) concerns numerical accuracy. [17130](https://github.com/numpy/numpy/issues/17130) compares versions on batches of length two. [17839](https://github.com/numpy/numpy/issues/17839) and [32605](https://github.com/numpy/numpy/issues/32605) discuss optimization and backends.
- SciPy [10175](https://github.com/scipy/scipy/issues/10175), [10238](https://github.com/scipy/scipy/pull/10238) and [23436](https://github.com/scipy/scipy/pull/23436) trace adoption and replacement. We screened available comments in these SciPy and NumPy discussions for the planner condition and complexity arguments.
- [OpenTURNS 3454](https://github.com/openturns/openturns/pull/3454) and [GNU Radio blocks 144](https://github.com/gnuradio/gnuradio4-blocks/pull/144) describe the square-root condition. They are important precedents for knowledge of the branch. We did not locate the prime-square lower-bound argument there.
- [PlotJuggler plugins 363](https://github.com/PlotJuggler/pj-official-plugins/pull/363) explains the large-prime cost in KissFFT and invokes an all-length guarantee for PocketFFT. This comes particularly close to combining the needed observations.

**Priority assessment.** We found no prior public source explicitly combining the skipped comparison with the generic radix loops to refute this selector's guarantee. Earlier descriptions make independent discovery plausible. The original result is best presented as an implementation-specific correction with additional theorems on the exact counts, limit set, frequencies, mean, adjacent lengths and repair. No claim of historical priority, independent external peer review, or a general FFT impossibility follows from this audit.

## Independent checks

The arithmetic was checked by several routes in this project. None involves an external referee.

- An instrumented copy counted inner products. A separate template instantiation counted all binary data operations on a pristine header. Lean replays the latter trace against symbolic polynomials.
- A sieve calling the original floating-point planner utilities and a separate exact-integer implementation with enumerated smooth lengths agreed on the reported census at each cutoff through ten million.
- Two analytic proofs yield the same leading mean, one from integration of the tail and one by subtracting the contribution of rejected lengths. Factoring integers directly and evaluating the latter identity via prime prefix sums agree on the six reported cutoffs.
- Both patches were checked against the original numerical output in 4,136 comparisons each. The threshold proof in Lean uses integer powers in place of floating-point logarithms. The upper-bound argument for full work still requires the manual source audit described in the manuscript.
