# PocketFFT complexity audit

The research note is in [numpy_fft.pdf](../paper/numpy_fft.pdf). The result concerns one-dimensional PocketFFT plans with the largest-prime-factor shortcut. It is a work bound on the implementation. A defect in Fourier coefficients is outside this claim.

## Reproduce the checks

Run in this directory. The tests use Python 3.10 or newer, NumPy and a 64-bit C++ compiler (C++17 and C++20 modes). The complete timing run also needs SciPy. Building the note needs a standard LaTeX installation with amsart. No network access is needed if these tools and packages are installed.

```sh
g++ -O3 -std=c++20 operators.cpp -o operators
./operators > new_operators.csv
diff -u operators.csv new_operators.csv
g++ -O3 -std=c++17 caps.cpp -o caps
./caps > new_caps.csv
diff -u caps.csv new_caps.csv
python mean.py > new_mean.csv
diff -u mean.csv new_mean.csv
python summarize.py
python crosscheck.py
g++ -O3 -std=c++17 census.cpp -o census
./census > new_census.csv
diff -u census.csv new_census.csv
python check.py > new_counts.csv
python check.py --certified > new_certified_counts.csv
diff -u new_counts.csv new_certified_counts.csv
python benchmark.py --full --scipy > new_timings.json
sh time_patch.sh > new_patch_times.csv
(cd ../paper && latexmk -pdf numpy_fft.tex)
```

A quick NumPy-only test is `python benchmark.py`. It runs the smallest pair. For the main example, call `compare(1009**2,1009,-1,5,False)` from benchmark.py. The large cases can take several minutes. The C++ checks do not modify an installed Python package.

- **operators.cpp** counts every binary scalar operation on data for 44 prime squares in all four plan and direction combinations. It instantiates the unmodified header with a counting scalar. The type ignores numerical values and records the overloaded arithmetic. The input-independent loop bounds permit this check. The default Lean test replays the saved table against the exact polynomials.
- **caps.cpp** checks both certified thresholds against floating-point scores using a largest-prime sieve and the pinned size and cost routines. The skipped counts include the original exception below 50. Only eligible inputs can differ from always comparing.
- **mean.py** evaluates the exact distinct-prime identity from Theorem 7 by least-divisor factorization and separately by prime prefix sums, with arbitrary-precision integer totals.
- **census.cpp** counts decisions for lengths from 1 through 10,000,000. The shortcut column excludes n below 50. The final columns count shortcut lengths with largest prime factor at least half the square root and those whose successor fails the shortcut and selects Bluestein. Scores are not time measurements.
- **crosscheck.py** independently reproduces the four data columns in the paper using a prime-power sieve, sorted smooth lengths and exact integer arithmetic. It stops if the recorded counts disagree.
- **check.py and audit.cpp** verify the header digest and patch, insert scalar-product counters in temporary copies of the unrolled loops, compare their results against the formula for each selected plan and check relative output differences. The table shows the larger forward cases, and the footer summarizes all four directions and input-type combinations. A zero count means no products in the generic central sums. Bluestein still does arithmetic. Output differences can vary by compiler.
- **benchmark.py** generates the same random sequence for both lengths of each pair. Separate calls measure one direct NumPy transform, its neighbor, the same-length two-stage transform, real transforms and optional SciPy calls. The split includes all phase and reordering overhead. The full timing file is timings.json.
- **time_patch.sh and time_patch.cpp** build two uninstrumented variants in one process. They time plan construction, one forward transform and plan destruction, excluding input preparation. They require the patch utility and a POSIX shell. The file patch_times.csv contains the five timed rounds after one warm-up. The measurements used GCC 14.2 on Linux x86-64.
- **summarize.py** recomputes medians and ratios from the saved timing files. The default and split implementations are timed independently of the compiled source patch. Results depend on CPU, load, compiler and memory. The patch can regress some cases and can increase workspace.

## Source provenance

The unmodified [upstream header](https://github.com/mreineck/pocketfft/blob/33ae5dc94c9cdc7f1c78346504a85de87cadaa12/pocketfft_hdronly.h) is included under vendor with its original copyright notice, redistribution terms and disclaimer. The SHA-256 digest is 50f4ddbe60432325f560c706b6f1c49f9e0949fc7f20ae6499f2299e37d9790c. [NumPy's update](https://github.com/numpy/numpy/commit/760a1892ce1505bd8620d3f79917b0f98b99db48) references that commit. The [SciPy copy](https://github.com/scipy/pocketfft/blob/9367142748fcc9696a1c9e5a99b76ed9897c9daa/pocketfft_hdronly.h) had the same Git blob identifier, 66eea0680817e09fb1331ce9729490115dd225a6.

Use lines 375–431 for the cost and size functions, 1365–1508 for complex generic execution, 1804–1906 and 2127–2223 for real execution, 2410–2508 for Bluestein and 2523–2577 for the two constructors. [planner.patch](planner.patch) uses 11 for both types. [certified.patch](certified.patch) uses 61 for complex and 149 for real plans. Timing data for patches concern the first patch. Neither patch has been submitted upstream.

See the [literature and source audit](../AUDIT.md) for references and priority limitations.
