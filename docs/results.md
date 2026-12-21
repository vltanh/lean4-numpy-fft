# Results by theorem and evidence

[Manuscript](paper/main.pdf) · [Source](paper/main.tex) · [Challenge](../Palomar/Challenge.lean) · [Solution](../Palomar/Solution.lean) · [Measurements](../experiments/README.md)

The paper counts binary real additions, subtractions and multiplications on transform data during an unscaled execution. Unary signs, indexing, allocation, data movement and planning are excluded. A fused multiply-add contributes two operations. All length arithmetic is unbounded.

**$W(n)$** counts the full execution in the manuscript. **$Q(n,b)$** is Lean's `counted` for a transform kind and integer comparison threshold $b$. It counts the generic stages when the selector chooses mixed radix. Specialized stages and the Bluestein branch contribute zero to $Q$. The correspondence between C++ expressions and block costs is a source inspection. In particular $Q=W$ on the unscaled prime squares below. For other lengths, transfer requires pointwise domination $Q(n,b(n))\le W(n)$. The budget must reproduce the plan choice or otherwise guarantee this inequality. An upper bound for $W$ needs a separate estimate on the omitted work.

## Notation

| Symbol | Meaning | Lean definition in [Defs](../NumpyFFT/Defs.lean) |
| --- | --- | --- |
| $P(n)$ | Largest prime factor, with $P(1)=1$ | `largest (factors n)` |
| $A(n)$ | Sum of prime factors with multiplicity | `(factors n).sum` |
| $S(n)$ | $A(n)$ if $P(n)^2\le n$, otherwise zero | `restrictedSum n` |
| $\beta$ | 2 for complex transforms, 1 for either real direction | `beta kind` |
| $H(n)$ | $n(1+\lfloor\log_2 n\rfloor)$ for $n>0$ | `unitCost n` |
| $10G(n)$ | $n$ times the sum of weights $10p$ for $p\le5$, $11p$ otherwise | `score n` |
| $b$ admissible | Some positive 11-smooth $m\le4n$ has $b\le6(10G(m))$ | `Admissible n b` |
| $E$ | Lengths forced to take mixed radix before comparison | `force n = true` |
| $A(n)=O(\log n)$ on $E$ | An eventual bound by a constant times the bit length, restricted to $E$ | `Controlled force` |

For the paper's distribution results, $D(n)=S(n)/\sqrt n$ and $Z(n)=W(n)/(\beta n^{3/2})$. Unmarked logarithms are natural. Integer lengths through $X$ have equal weight. The resulting densities describe lengths, independently of the input signal or a particular workload.

## Manuscript index

| Result | Claim | Evidence |
| --- | --- | --- |
| Theorem 1 | Maximum $\sim 2\beta X^{3/2}$, mean $\sim (4\beta/5)X^{3/2}/\log X$, upper limit of $Z$ off prime squares $3/2$. | [Paper](paper/main.pdf#page=1). Lean gives the finite bounds and prime-square witnesses. The limits use prime estimates. |
| Theorem 2 | Exact complex and real polynomials for primes $p>11$ and failure of every all-length $O(n\log n)$ guarantee after the shortcut. | [Paper](paper/main.pdf#page=3), [stage sums](../NumpyFFT/Loops.lean), [square formulas](../NumpyFFT/Planner.lean) and [counterexample](../NumpyFFT/Counterexample.lean). The block costs come from the header. |
| Lemma 3 | $W(n)=\beta nS(n)+O(n\log n)$ and $W(n)\asymp n(\log n+S(n))$ for $n\ge2$. | [Paper](paper/main.pdf#page=3). [Lean](../NumpyFFT/Reduction.lean) bounds $Q$ for $n\ge50$. The paper handles specialized kernels, the convolution search and Bluestein. |
| Theorem 4 | The limit set of $Z$ is $[0,4/3]\cup[\sqrt2,3/2]\cup\{2\}$. The isolated limit requires eventual prime squares. The second interval requires eventual $2pq$ with primes $q\le p\le2q$. | [Paper](paper/main.pdf#page=4). [Lean](../NumpyFFT/Gap.lean) proves the finite upper gap outside prime squares. |
| Theorem 5 | Strict exceedances above $1\le t<3/2$ have order $X/\log^2 X$. At $3/2\le t\le2$ their count is asymptotic to $2\sqrt X/\log X$. | [Paper](paper/main.pdf#page=5), including the endpoint sieve at $3/2$. |
| Theorem 6 | For fixed $t>0$ the tail of $D$ or $Z$, multiplied by $\log X$, tends to $2\max(\log(1/t),0)$. Every fixed positive moment has an explicit leading term. | [Paper](paper/main.pdf#page=6), using prime sums, tail integration and partial summation. |
| Theorem 7 | The mean has a full inverse-logarithm expansion. Its leading coefficients after scaling by $\beta X^{3/2}$ are $4/5$ and $48/25-8\zeta(2)/5$. | [Paper](paper/main.pdf#page=7). The [integer check](../experiments/mean.py) tests the distinct-prime identity used in the proof. |
| Theorem 8 | For either fixed direction, the maximum adjacent ratio on $(X,2X]$ has order $\sqrt X/\log X$. A sufficiently small constant times that scale is attained at $\Theta(X/\log X)$ lengths. | [Paper](paper/main.pdf#page=8), using a product over an arithmetic progression and prime estimates. |
| Corollary 9 | For $r(n)\to\infty$ with $\log r(n)=o(\log n)$, either directed event of exceeding the neighbor by a factor $r(n)$ has density $(1-(\log 2)^2)/2$. | [Paper](paper/main.pdf#page=9), using the [joint Dickman law](https://github.com/openai/math/blob/main/lean/docs/012.md). |
| Proposition 10 | Forcing mixed radix on $E$ and comparing elsewhere has quasilinear work exactly when $A(n)=O(\log n)$ on $E$. | [Paper](paper/main.pdf#page=9) and [Lean criterion](../NumpyFFT/Repair.lean) for generic work. Including planning requires a sufficiently fast test for membership in $E$. |
| Theorem 11 | Cutoffs 61 and 149 preserve the respective score decisions. Raising them to the next primes fails infinitely often under the smoothness and size constraints alone. | [Paper](paper/main.pdf#page=10). [Lean](../NumpyFFT/Certificate.lean) proves sufficiency and the next-prime inequalities. Infinite sharpness uses irrational rotations. |
| Theorem 12 | An optimal plan-change budget has an explicit limiting cost. A fixed routing repair with quasilinear worst-case work must change a set of lower density at least $1-\log 2$, attained by the proposed repair. | [Paper](paper/main.pdf#page=11), integrating the cost tail and applying Dickman's law. |

## Exact counts and the lower bound

For $p>11$ prime and $n=p^2$, the radix list is $[p,p]$. The inner dimensions are $d=p$ in each stage, and the prefix products are $1$ and $p$. The [stage formula](../NumpyFFT/Defs.lean) uses $q=p-1$. Expanding the resulting polynomials gives the expressions below.

| Plan | $Q(p^2,b)$ for every $b$ | $p=1009$ |
| --- | ---: | ---: |
| Complex, either direction | $4p^3+6p^2-16p+6$ | 4,115,067,264 |
| Real forward | $2p^3+2p^2-8p+4$ | 2,056,515,552 |
| Real backward | $2p^3+3p^2-8p+3$ | 2,057,533,632 |

The quantifier order in `counterexample` matters. For each kind, constant $c$ and cutoff $N$, one prime $p>11$ has $p^2\ge N$ and $Q(p^2,b)>cH(p^2)$ **for every** $b$. The proof takes a prime above $N+11+2^{4c+4}$ and uses $k^2\le2^k$ for $k\ge4$.

## Finite bounds and the spectrum

For $n\ge50$, $B^2\ge n$ and an admissible budget, the library proves

$$
Q(n,b)\le4nB+2400H(n),\qquad
\beta nS(n)-22H(n)\le Q(n,b)\le\beta nS(n)+2400H(n).
$$

For $C^3\ge n$ outside prime squares,

$$
2S(n)\le3B+2C+2\lfloor\log_2 n\rfloor,\qquad
2Q(n,b)\le\beta n(3B+2C+2\lfloor\log_2 n\rfloor)+4800H(n).
$$

The first inequality uses only the factor list. On the shortcut, removing the least factor leaves a product at most $B^2/2$. The [envelope](../NumpyFFT/Bounds.lean) on the remaining factors yields the coefficient $3/2$.

For the full spectrum the paper writes $n=rpq$ on the shortcut, with $p\ge q$ the largest prime occurrences. At fixed $r$ the leading normalized work is $H_r(x)=(\sqrt x+1/\sqrt x)/\sqrt r$ for $x=p/q\in[1,r]$. Its image is $[2/\sqrt r,1+1/r]$. Prime estimates supply sequences approaching each value.

![Intervals of normalized work for cofactors r at least 3, r equal to 2 and r equal to 1.](figures/spectrum.svg)

## Frequencies, moments and changes of length

For strict exceedances $N_X(t)=\#\{n\le X:Z(n)>t\}$ with $1\le t<3/2$, the constant in $N_X(t)\sim C(t)X/\log^2 X$ is

$$
C(t)=\sum_{r\ge2}\frac{2}{r}\int_1^r \mathbf 1_{\{H_r(x)>t\}}\frac{dx}{x}.
$$

On $4/3<t<\sqrt2$ it equals $\log 2$. For $3/2<t\le2$ the count is $\pi(\sqrt X)+O_t(1)$. Even at 2 the strict inequality holds at sufficiently large prime squares because the lower terms in each polynomial have positive sum.

For $a>0$ fixed, the moment formula is

$$
\frac1X\sum_{n\le X}W(n)^a\sim\frac{4\beta^a}{a(2+3a)}\frac{X^{3a/2}}{\log X}.
$$

Taking $a=1$ gives the mean. The expansion in Theorem 7 has an independent derivation. Count distinct prime divisors below or at $\sqrt n$ in a sum $T$, then subtract the terms $R$ from lengths possessing a larger prime. The [saved sums](../experiments/mean.csv) separate $T-R$ from the contribution of repeated factors.

For the typical exponent, let $U_n=\log P(n)/\log n$. Then $\log(W(n)/n)/\log n=U_n\mathbf 1_{U_n\le1/2}+o(1)$. For $0<b<1/2$ the density of $W(n)>n^{1+b}$ is $\rho(2)-\rho(1/b)$, where $\rho$ is Dickman's function. The atom at exponent zero has mass $\log 2$. It accounts for the tied exponents removed from the adjacent-density formula in Corollary 9.

## Planner rules and optimal budgets

| Rule | Guarantee or obstruction |
| --- | --- |
| Replace $\le$ by $<$ in the square-root test | The witnesses of Theorem 8 have $P(n)<\sqrt n$ and survive. |
| Force when $P(n)\le g(n)$ for $g(n)\to\infty$ | Fix a large prime $p$ and then take a sufficiently large power $p^j$. Its factor sum divided by $\log(p^j)$ is $p/\log p$. No comparison budget can control the forced branch. |
| [Cutoff 11](../experiments/planner.patch) | The factor sum on forced lengths at least 50 is at most $11\lfloor\log_2 n\rfloor$. Any fixed cutoff works for quasilinear generic work under admissible budgets. |
| [Certified cutoffs](../experiments/certified.patch) | With $k=3$ for complex and $k=6$ for real, the thresholds $T_3=61,T_6=149$ imply $G(n)\le kG(m)$ for $n\ge2$, $P(n)\le T_k$, $m\ge2n-1$ and $P(m)\le11$. Both patches preserve the small-length exception. |

The finite certificate compares $3^{w(p)}$ to $p^{60k}$ on eligible factors of $n$ and $p^{30}$ to $3^{w(p)}$ on factors of $m$. The bridge is $n^{2n}\le m^m$. The first inequalities reverse at 67 and 151. The paper constructs infinitely many failing pairs using powers of three for $m$ with $m/(2n)\to1$. Whether the particular size search returns those $m$ is a separate question.

For a budget of $\lfloor bX/\log X\rfloor$ changed lengths with $b>0$, let $M_b(X)$ be the minimum total work including quasilinear replacements. The unique $z\in(0,1)$ satisfying $-2\log z-3+3z^{2/3}=b$ gives

$$
\lim_{X\to\infty}\frac{\log X}{\beta X^{5/2}}M_b(X)=2z-\frac65z^{5/3}.
$$

Changing $o(X/\log X)$ lengths preserves the leading mean. Repairing prime squares alone therefore has negligible effect on it.

## Experimental evidence

| Evidence | Observation |
| --- | --- |
| [Execution trace](../experiments/operators.csv) and [central products](../experiments/counts.csv) | The scalar overloads count data operations on the pristine header. The instrumented builds check central products and numerical agreement for the patches. |
| [Length census](../experiments/census.csv) | Through $10^7$, the original shortcut bypassed a comparison favoring Bluestein at 2,148,466 complex and 1,538,421 real lengths. Among 789,676 original shortcut lengths with $n\ge50$ and $P(n)\ge\sqrt n/2$, the next length selected complex Bluestein in 584,858 cases. |
| [Threshold census](../experiments/caps.csv) | Through $10^7$ the certified shortcuts skipped 147,275 complex and 453,662 real comparisons, including the small-length exception. There were no disagreements with the floating-point comparison on eligible inputs tested. |
| [Same-length split](../experiments/benchmark.py) and [timings](../experiments/timings.json) | At $1009^2$, the factored complex transform took 117.62 ms versus 1,685.16 ms for the default in the recorded run. The split uses batched prime-length transforms and a phase multiplication. Padding or dropping samples changes the DFT. |
| [Patch timings](../experiments/patch_times.csv) | Including setup, at $1009^2$ the cutoff-11 complex median fell from 1,475 to 400 ms and the real median rose from 266 to 406 ms. An arithmetic bound does not ensure a speedup on a given machine. |
