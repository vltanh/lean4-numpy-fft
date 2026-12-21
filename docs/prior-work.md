# Prior work and source evidence

[Results](results.md) · [Manuscript](paper/main.pdf) · [Verification](verification.md)

At $n=p^2$, the direct radix cost and the test $P(n)^2\le n$ are both public. The question for PocketFFT is whether the test forces the expensive stages even when the other plan is cheaper. The [constructors](../experiments/vendor/pocketfft_hdronly.h#L2523-L2577) answer it. Equality returns the mixed-radix plan before the score calculation. On this input, increasing the accuracy of the scores cannot affect the choice.

## What the documentation promises

| Source | Scope |
| --- | --- |
| [NumPy 1.17.0 release notes](https://numpy.org/doc/stable/release/1.17.0-notes.html#replacement-of-the-fftpack-based-fft-module-by-the-pocketfft-library) | Explains the switch from FFTPACK and the intended protection against large prime factors. At a large prime **length** the selector reaches the comparison. |
| [PocketFFT README at 33ae5dc9](https://github.com/mreineck/pocketfft/blob/33ae5dc94c9cdc7f1c78346504a85de87cadaa12/README.md) | Attributes quasilinear worst-case work at sizes with large prime factors to Bluestein. A prime square has an arbitrarily large factor at the boundary of the bypass. |
| [Sakai et al., IEEE Access (2023)](https://doi.org/10.1109/ACCESS.2023.3319400), [full text](https://www.researchgate.net/publication/374225860_Machine_Learning_Approach_for_Frozen_Tuna_Freshness_Inspection_using_Low-frequency_A-mode_Ultrasound) | Page 107383 describes automatic selection for arbitrary NumPy lengths and gives the worst-case bound. Page 107384 specifies NumPy 1.25.0. The complexity claim is background to the ultrasound study. Its classification results are outside this analysis. |
| [SciPy 1.17.0 FFT notes](https://docs.scipy.org/doc/scipy-1.17.0/reference/generated/scipy.fft.fft.html) | Gives an explicit upper bound for poorly factorizable sizes. [SciPy 1.18.0](https://docs.scipy.org/doc/scipy/release/1.18.0-notes.html) switched the backend to `ducc0.fft`. The results here apply to the audited PocketFFT selector. |

If “large” means strictly above $\sqrt n$, the comparison does protect that class of lengths. The contradiction concerns the extension to **all** lengths. All asymptotics use unbounded lengths and exact arithmetic. Measured time, compiler optimizations and the mathematical accuracy of the DFT are separate questions.

## Source versions

| Code | What can be inferred |
| --- | --- |
| NumPy [1.17.0](https://github.com/numpy/numpy/blob/v1.17.0/numpy/fft/pocketfft.c#L2080-L2146) and [1.25.0](https://github.com/numpy/numpy/blob/v1.25.0/numpy/fft/_pocketfft.c#L2088-L2154) | The C selectors use the square-root test. The [complex](https://github.com/numpy/numpy/blob/v1.25.0/numpy/fft/_pocketfft.c#L808), [real forward](https://github.com/numpy/numpy/blob/v1.25.0/numpy/fft/_pocketfft.c#L1299) and [real backward](https://github.com/numpy/numpy/blob/v1.25.0/numpy/fft/_pocketfft.c#L1598) loops in 1.25.0 give the same order of growth on prime squares. |
| [NumPy submodule pin](https://github.com/numpy/numpy/commit/760a1892ce1505bd8620d3f79917b0f98b99db48) and [C++ header](https://github.com/mreineck/pocketfft/blob/33ae5dc94c9cdc7f1c78346504a85de87cadaa12/pocketfft_hdronly.h) | The exact polynomials refer to this header, included [locally](../experiments/vendor/pocketfft_hdronly.h). The [experiment guide](../experiments/README.md#source-provenance) gives the digest and loop locations. |
| NumPy wrappers [2.3.5](https://github.com/numpy/numpy/blob/v2.3.5/numpy/fft/_pocketfft_umath.cpp#L124), [2.5.0](https://github.com/numpy/numpy/blob/v2.5.0/numpy/fft/_pocketfft_umath.cpp#L124) and [2.5.5](https://github.com/numpy/numpy/blob/v2.5.5/numpy/fft/_pocketfft_umath.cpp#L124) | The complex and real wrappers use the corresponding header plans. A call to `fft` on real data uses the complex plan. The [timings](../experiments/timings.json) use 2.3.5. |
| [PocketFFT at 2b80f5e8](https://github.com/mreineck/pocketfft/blob/2b80f5e8f323e5c5f5aa8f4f579265d9c364728d/pocketfft_hdronly.h#L2679-L2725) | The gate appears in both constructors. Transferring exact counts to a different header would require checking its kernels too. |

## Closest implementation reports

The [OpenTURNS review](https://github.com/openturns/openturns/pull/3454#pullrequestreview-6079808038) directly connects a missed comparison to quadratic generic work. On a machine with 32-bit `size_t`, the prime length $146543$ has $146543^2\bmod 2^{32}=14369$. The wrapped product makes the branch succeed. Testing $P(n)\le\lfloor n/P(n)\rfloor$ prevents that overflow. At $p^2$ the division still returns $p$, so the prime-square example survives the proposed fix. These mechanisms give different exponents and have different remedies.

| Discussion | Evidence and distinction |
| --- | --- |
| [NumPy issue 11885](https://github.com/numpy/numpy/issues/11885), [PR 11888](https://github.com/numpy/numpy/pull/11888), [SciPy issue 10175](https://github.com/scipy/scipy/issues/10175) and [PR 10238](https://github.com/scipy/scipy/pull/10238) | Adoption, near-prime lengths and benchmarking. A benchmark concentrating on prime lengths can miss the equality case. |
| [OpenTURNS branch review](https://github.com/openturns/openturns/pull/3454#discussion_r4705213515), [SimulatoKit PR 45](https://github.com/EMSuite/SimulatoKit/pull/45) and [GNU Radio PR 144](https://github.com/gnuradio/gnuradio4-blocks/pull/144) | Descriptions of the tests or related selection rules. SimulatoKit describes the small-size and square-root shortcuts with a different comparison formula. GNU Radio discusses a heuristic for its own backend choice. |
| [PlotJuggler PR 363](https://github.com/PlotJuggler/pj-official-plugins/pull/363) | Identifies $O(np)$ work for a large factor in KissFFT, discusses memory for Bluestein and attributes an all-length quasilinear guarantee to PocketFFT. |
| [OTFFT issue 17](https://github.com/DEWETRON/otfft/issues/17#issuecomment-7142274475) and [KissFFT PR 138](https://github.com/mborgerding/kissfft/pull/138) | OTFFT describes sending complex sizes with a prime factor above 100 to Bluestein. The KissFFT proposal tests a cutoff of 20 before comparing costs. Fixed cutoffs have precedent. Here the certificates concern the particular weighted scores and eligible convolution lengths of PocketFFT. |
| [Knopp, *Faster than the West* (2026)](https://arxiv.org/abs/2612.00427) | The FFTL design supports prime radices through 73 on the CPU and can separate a smooth factor before applying Bluestein to the remainder. This changes the decomposition. The patches here retain the original kernels and alter when to compare. |

## Arithmetic cost and the distribution of lengths

[Cooley and Tukey (1965)](https://doi.org/10.1090/S0025-5718-1965-0178586-1) express the cost through the radices of a factorization. A direct radix-$p$ module costs order $p^2$ per group, as in the [GSL mixed-radix manual](https://www.math.utah.edu/software/gsl/gsl-ref_225.html). At length $p^2$ each of the repeated stages has $p$ groups. The resulting $n^{3/2}$ order follows immediately once the selector is known to use these stages.

[Rader (1968)](https://doi.org/10.1109/PROC.1968.6477) reduces prime-length DFTs to cyclic convolution. [Bluestein (1970)](https://doi.org/10.1109/TAU.1970.1162132) describes arbitrary-length convolution as well as a separate square-length construction. The execution counted here never reaches Bluestein on a prime square. [Frigo and Johnson (2005)](https://doi.org/10.1109/JPROC.2004.840301) describe FFTW3's search over decompositions. Its planning strategy is different.

[Diaconis (1980), sections 2–4](https://doi.org/10.1016/0196-6774(80)90022-X) and his [1981 summary](https://doi.org/10.1007/978-1-4613-9464-8_7) are the closest classical work on the distribution of FFT costs. Write $A(n)$ for the sum of prime factors with multiplicity and $P(n)$ for the largest. The difference appears already in the leading arithmetic term.

| Model | Leading work up to a constant | Order of the mean through $X$ |
| --- | --- | --- |
| Unrestricted direct mixed radix | $nA(n)$ | $X^2/\log X$ |
| Audited selector | $nA(n)\mathbf 1_{P(n)^2\le n}$, with additive $O(n\log n)$ error | $X^{3/2}/\log X$ |

When the large factor triggers comparison, the whole leading contribution disappears. For example, at $n=3q$ with $q\ge17$ prime, retaining the small prime would contribute 3 to a truncated factor sum. The restricted sum here is zero. This distinction accounts for the subtraction in Theorem 7 and its negative second coefficient.

[Alladi and Erdős (1977)](https://www.renyi.hu/~p_erdos/1977-15.pdf) compare additive sums with the largest and subsequent prime factors. [Erdős and Ivić (1980)](https://www.renyi.hu/~p_erdos/1980-08.pdf) study sums involving the largest factor and related functions. [Naslund (2013), Theorem 1](https://math.colgate.edu/~integers/n81/n81.pdf) expands the unrestricted mean of $P(n)$. Theorem 7 weights by $n$, imposes a moving square-root cutoff and accounts for repeated factors in the error term.

Dickman's 1930 smooth-number law gives the one-variable density $\rho(2)=1-\log 2$ for the shortcut. See [Hildebrand and Tenenbaum (1993)](https://jtnb.centre-mersenne.org/item/10.5802/jtnb.101/) for the distribution of smooth integers. [The joint Dickman law for consecutive integers](https://github.com/openai/math/tree/main/preprints/The-joint-Dickman-law-for-consecutive-integers-September-24-2026) and its [Lean scope](https://github.com/openai/math/blob/main/lean/docs/012.md) give the external input for Corollary 9 alone. Its natural-density normalization by $\log n$ in the second coordinate is equivalent in the limit to using $\log(n+1)$. The sharp adjacent-ratio theorem uses a separate product argument.

## Formal precedents

| Development | Property checked |
| --- | --- |
| [Ballarin, Isabelle/HOL (2005)](https://isa-afp.org/entries/FFT.html) | FFT and inverse via Vandermonde matrices, including inversion up to scale. |
| [Théry, *Revisiting the Fast Fourier Transform in Rocq*](https://arxiv.org/abs/2210.05225) | Correctness of polynomial FFT algorithms in the MathComp setting. |
| [CLRS-Lean, iterative FFT costs](https://tanktechnology.github.io/CLRS-Lean/CLRSLean/FourthEdition/Chapter_30/Section_30_3_Efficient_FFT_Implementations/IterativeFFT/Costs/) | Counts bit-reversal moves separately from radix-two butterfly arithmetic, with shared products. |
| [FasterFft, 64-point circuit](https://github.com/illusion-pasture-program/faster-fft/blob/main/FasterFft/Fft64.lean) | `fft64_correct` and `fft64_cost` connect a fixed circuit with the DFT and a count of 1,140 operations. |
| [This Challenge](../Palomar/Challenge.lean) | Work of a length-dependent mixed-radix selector, including the generic stages, budgets and repair rules. Functional correctness of a Fourier circuit lies outside the claim. |

## Search scope

The search through 21 December 2026 covered article and preprint indexes, full-text arXiv search, library documentation, [PocketFFT issues](https://github.com/mreineck/pocketfft/issues) and [pull requests](https://github.com/mreineck/pocketfft/pulls), downstream discussions, GitHub repositories, the Archive of Formal Proofs, and web-indexed Lean Zulip and Palomar pages. Search terms combined `PocketFFT`, `NumPy`, `SciPy`, `Bluestein`, `largest_prime_factor`, `passg`, `prime square`, `repeated factor`, `sqrt`, `overflow`, `worst case`, `n^(3/2)`, `Diaconis`, `additive function`, `smooth numbers`, `Dickman`, `FFT cost` and proof assistant names.

The search located descriptions of the gate, an overflow counterexample and earlier fixed-threshold strategies. It did not locate an earlier explicit derivation of the unbounded prime-square failure for this selector or an independent formalization of that failure. Search indexes and public discussions are incomplete. These findings do not establish priority.
