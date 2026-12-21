# Worst-case and average work of PocketFFT in NumPy

[PDF](main.pdf) · [Main source](main.tex) · [References](references.tex) · [Results by theorem](../results.md) · [Prior work and source versions](../prior-work.md)

| Topic | Manuscript sources |
| --- | --- |
| Claim and historical context | [Introduction](sections/introduction.tex), [prior work](sections/prior-work.tex) |
| Generic kernels and selector | [Exact counts](sections/counts.tex), [arithmetic reduction](sections/reduction.tex) |
| Limits and frequencies | [Spectrum and strict exceedances](sections/spectrum.tex), [moments](sections/moments.tex), [expansion of the mean](sections/mean.tex) |
| Neighboring lengths | [Extreme ratios and typical exponents](sections/adjacent.tex), [joint density](sections/repair.tex) |
| Planner design | [Repair criterion](sections/repair.tex), [score certificate](sections/certificate.tex), [optimal change budgets](sections/budget.tex) |
| Evidence and scope | [Measurements](sections/measurements.tex), [census](sections/census.tex), [formalization](sections/formalization.tex), [implications](sections/implications.tex) |

From the repository root, follow the [build instructions](../verification.md#experiments-and-paper).
