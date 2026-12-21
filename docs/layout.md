# Repository guide

[Results by theorem](results.md) · [Prior work](prior-work.md) · [Verification](verification.md)

## Lean library

[`NumpyFFT.lean`](../NumpyFFT.lean) re-exports the development. The namespace `NumpyFFT` contains the cost model and proofs. Follow the imports downward for hypotheses or read the table in order to build up the argument.

| Module | Role |
| --- | --- |
| [Defs](../NumpyFFT/Defs.lean) | Prime factors, loop costs, plan selection, budgets and asymptotic predicates shared with the Challenge. |
| [Factors](../NumpyFFT/Factors.lean) | Least divisors, product and primality invariants, unbounded primes and factorization of powers. |
| [Planner](../NumpyFFT/Planner.lean) | Bypass decisions, exact prime-square counts and a concrete execution at $1009^2$. |
| [Loops](../NumpyFFT/Loops.lean) | Unrolled inner rows and the relation from block counts to stage polynomials. |
| [Counterexample](../NumpyFFT/Counterexample.lean) | Logarithmic estimates, unbounded ratio and transfer by domination. |
| [Bounds](../NumpyFFT/Bounds.lean) | Envelope for factor lists, upper bounds on stage sums and estimates of the weighted score. |
| [Repair](../NumpyFFT/Repair.lean) | Lower bounds, comparison budgets, the forced-set criterion and the finite all-length upper bound. |
| [Threshold](../NumpyFFT/Threshold.lean) | Diverging and fixed cutoffs for forced lengths. |
| [Reduction](../NumpyFFT/Reduction.lean) | Reduction to the restricted factor sum with explicit errors. |
| [Gap](../NumpyFFT/Gap.lean) | Least-factor estimate and upper gap outside prime squares. |
| [Certificate](../NumpyFFT/Certificate.lean) | Integer power inequalities and agreement with the full score comparison. |

## Independent statements

[Challenge](../Palomar/Challenge.lean) imports `Std`. Its definitions match [Defs](../NumpyFFT/Defs.lean) verbatim. The theorems live in `NumpyFFTChallenge`. [Solution](../Palomar/Solution.lean) imports the library and proves the same statements. Compile them as separate modules because they declare the same names.

[Comparator](../Palomar/comparator.json) selects the theorems of record. [Metadata](../Palomar/formalization.yaml) relates each one to a label in the [manuscript](paper/main.tex). The labels identify where an estimate is used. The alignment notes specify the part of the result proved by the corresponding Lean declaration.

## Reproduction

| Location | Contents |
| --- | --- |
| [scripts](../scripts/) | Verification entry points, the transitive axiom audit, trace replay and consistency checks. |
| [experiments](../experiments/README.md) | Pinned header, planner patches, operation counts, decision census, arithmetic sums and timing records. |
| [docs/paper](paper/) | [Section index](paper/README.md), [LaTeX](paper/main.tex) and [PDF](paper/main.pdf) of the manuscript. |
| [docs/figures](figures/) | Normalized limit set used in the README and result map. |
| [Workflows](../.github/workflows/) | Build and verification jobs, plus a manually dispatched Palomar mechanical preflight. |
