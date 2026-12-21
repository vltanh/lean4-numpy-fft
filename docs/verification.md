# Verification

Run commands from the repository root. [Lean 4.37.1](../lean-toolchain) provides Lake, the standard library and Comparator. The [manifest](../lake-manifest.json) has no external Lean packages. Python 3 with PyYAML is used for the consistency checks. Sandboxed Comparator requires Linux, Bubblewrap and an unprivileged account that can create user namespaces.

## Local proof checks

```sh
bash scripts/check.sh
```

The [script](../scripts/check.sh) runs the following checks in order.

| Command | What it checks |
| --- | --- |
| `lake build` | Elaborates the library and Palomar modules. Only [Challenge](../Palomar/Challenge.lean) has intentional `sorry` proofs. |
| `lake env lean scripts/Audit.lean` | Follows axiom dependencies of every library and Solution declaration, including private definitions and auxiliary proofs. Only `propext`, `Classical.choice` and `Quot.sound` are permitted. The script compares the printed results with the [recorded report](axiom-report.txt). |
| `lake env lean --run scripts/Replay.lean` | Checks the prime grid, lengths and complex and real execution columns of [operators.csv](../experiments/operators.csv) against the polynomials. This is a test of data, separate from the proofs. |
| `python3 scripts/check_sync.py` | Compares shared definitions, theorem lists, metadata alignment, README coverage, axiom report, audit imports and the manuscript index. Checks the header digest and local documentation paths. |
| `lake env lake comparator --config=Palomar/comparator.json --paranoid` | Compares the standalone statements and the proofs, including replay by Lean's bundled independent kernels. |

The [audit](../scripts/Audit.lean) uses `import all` to make proof bodies visible. It imports the Solution and excludes the Challenge. When editing the model, keep the opening of the Challenge identical to [Defs](../NumpyFFT/Defs.lean). When the theorem set changes, update the [configuration](../Palomar/comparator.json), [alignment](../Palomar/formalization.yaml) and [README](../README.md#results). Inspect the audit output before refreshing the recorded report.

## Experiments and paper

```sh
bash scripts/experiments.sh
mkdir -p .lake/paper
tectonic --keep-logs --outdir .lake/paper docs/paper/main.tex
```

The [experiment guide](../experiments/README.md) lists dependencies, methods and optional timings. Tectonic writes the manuscript to `.lake/paper/main.pdf`. The [CI workflow](../.github/workflows/lean.yml) runs the proof checks, reproduces deterministic experiments and compiles the LaTeX source with pdfLaTeX.

## Palomar files

| Input | Repository value |
| --- | --- |
| Repository | [formal-audit/lean4-numpy-fft](https://github.com/formal-audit/lean4-numpy-fft) |
| Comparator path | [`Palomar/comparator.json`](../Palomar/comparator.json) |
| Metadata path | [`Palomar/formalization.yaml`](../Palomar/formalization.yaml) |
| Statement module | [`Palomar.Challenge`](../Palomar/Challenge.lean) |
| Proof module | [`Palomar.Solution`](../Palomar/Solution.lean) |

The [manual mechanical preflight](../.github/workflows/palomar_preflight.yml) calls the pinned [PalomarSubmission workflow](https://github.com/PalomarRegistry/PalomarSubmission/blob/3b141ab0924673aa660985e7c1b3ac51442e5663/README.md) for the selected public commit. The workflow requires a declaration of the caller's relationship to the project. A preflight report applies to the exact commit it checks. Rendering and editorial review take place separately.
