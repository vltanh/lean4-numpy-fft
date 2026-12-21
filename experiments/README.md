# Reproducing the PocketFFT experiments

[Manuscript](../docs/paper/main.pdf) · [Result map](../docs/results.md) · [Source and literature review](../docs/prior-work.md)

The experiments use local copies of the header. They measure plan choices, scalar arithmetic, numerical differences and elapsed time separately.

## Counts and comparisons

Run from the repository root with Python 3.10 or newer, NumPy, Bash, `diff` and a 64-bit C++ compiler supporting C++17 and C++20. The script uses `g++` by default and accepts `CXX`.

```sh
bash scripts/experiments.sh
```

The [script](../scripts/experiments.sh) builds in a fresh directory under `.lake/experiments/`. It compares deterministic outputs against the tracked CSV files, runs the integer cross-check and both instrumented patch tests, and summarizes the recorded timings.

| Program | Input and test | Record |
| --- | --- | --- |
| [operators.cpp](operators.cpp) | Instantiates the unmodified header with a scalar type that counts binary data operations. Tests both directions of complex and real transforms at prime squares. [Lean replay](../scripts/Replay.lean) checks the same grid and execution totals. | [operators.csv](operators.csv) |
| [caps.cpp](caps.cpp) | Compares the certified shortcuts against the floating-point score test. Skips include the exception below 50. | [caps.csv](caps.csv) |
| [census.cpp](census.cpp) | Sieves largest prime factors through $10^7$ and evaluates the original cost and smooth-size functions. The shortcut column excludes $n<50$. The upper band requires $P(n)\ge\sqrt n/2$ on this branch. The last column counts successors selecting complex Bluestein. | [census.csv](census.csv) |
| [crosscheck.py](crosscheck.py) | Recomputes reversals with integer scores, a prime-power sieve and a sorted enumeration of smooth lengths. Checks the manuscript's census columns at every recorded endpoint. | [census.csv](census.csv) |
| [mean.py](mean.py) | Computes the distinct-prime sum in Theorem 7 by least divisors and independently by prime prefix sums for $T-R$. | [mean.csv](mean.csv) |
| [check.py](check.py) and [audit.cpp](audit.cpp) | Check the header digest and patch content, insert product counters at the inner loops and compare the results with the predicted central products. Test relative output differences in both directions. | [counts.csv](counts.csv) |

A zero central-product count means that the selected path performs no generic central sums. Bluestein still performs convolution arithmetic. The table shows the larger forward cases. The footer counts executions, so a change of algorithm in both directions contributes twice. Relative output differences can vary by compiler.

## Timings

From this directory, run `python3 benchmark.py` for a small NumPy test. The full benchmark needs SciPy. The C++ timing script needs `patch` and a POSIX shell.

```sh
python3 benchmark.py --full --scipy > new_timings.json
sh time_patch.sh > new_patch_times.csv
python3 summarize.py
```

[benchmark.py](benchmark.py) uses the same random sequence for neighboring lengths. It compares a direct NumPy call to a split at the **same** length, including phase computation and reordering. A neighboring length changes the frequency grid. [timings.json](timings.json) records the environment and samples used in the manuscript.

[time_patch.sh](time_patch.sh) builds [time_patch.cpp](time_patch.cpp) with the original header and the [cutoff-11 patch](planner.patch). It times plan creation, forward execution and destruction, excluding input preparation. [patch_times.csv](patch_times.csv) records the measurements with GCC 14.2 on Linux x86-64. The [summary](summarize.py) reads the tracked timing files. Results depend on the machine, compiler, load, workspace and reuse of plans.

## Source provenance

The [vendored header](vendor/pocketfft_hdronly.h) is the [upstream source at 33ae5dc9](https://github.com/mreineck/pocketfft/blob/33ae5dc94c9cdc7f1c78346504a85de87cadaa12/pocketfft_hdronly.h). It retains the copyright notice, redistribution terms and disclaimer. Its SHA-256 digest is `50f4ddbe60432325f560c706b6f1c49f9e0949fc7f20ae6499f2299e37d9790c`. [NumPy's submodule update](https://github.com/numpy/numpy/commit/760a1892ce1505bd8620d3f79917b0f98b99db48) references this revision. The [SciPy copy](https://github.com/scipy/pocketfft/blob/9367142748fcc9696a1c9e5a99b76ed9897c9daa/pocketfft_hdronly.h) has Git blob identifier `66eea0680817e09fb1331ce9729490115dd225a6`.

| Header location | Role |
| --- | --- |
| [375–431](vendor/pocketfft_hdronly.h#L375-L431) | Largest factor, weighted score and convolution-size search |
| [1365–1508](vendor/pocketfft_hdronly.h#L1365-L1508) | Generic complex execution |
| [1804–1943](vendor/pocketfft_hdronly.h#L1804-L1943), [2127–2260](vendor/pocketfft_hdronly.h#L2127-L2260) | Generic real forward and backward execution |
| [2410–2508](vendor/pocketfft_hdronly.h#L2410-L2508) | Bluestein path |
| [2523–2577](vendor/pocketfft_hdronly.h#L2523-L2577) | Constructors affected by [planner.patch](planner.patch) and [certified.patch](certified.patch) |
