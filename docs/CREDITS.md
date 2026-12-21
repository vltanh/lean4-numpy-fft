# Credits

The-Anh Vu-Le maintains the repository. The [source development](https://github.com/formal-audit/lean4-numpy-fft/commit/b84b3d429c30f273c7da9bd86c1368312169cd08) contains the manuscript, proof arguments, numerical experiments and planner patches.

Martin Reinecke and Peter Bell are the authors identified in the [PocketFFT header](../experiments/vendor/pocketfft_hdronly.h). The header retains its copyright notice and redistribution terms. [Prior work](prior-work.md) gives the mathematical and implementation references.

## Integration and verification on 21 December 2026

The session began at 08:15 Pacific time. Codex CLI 0.178.0 with GPT-6 used the [formalize-math-paper workflow](https://github.com/vltanh/formalize-math-paper) version 4.8.1 for Lean packaging, verification and documentation. Separate automated review examined the model against the manuscript and header, checked the scope of the Palomar statements and reviewed the literature and source links.

The local tools included Lean 4.37.1, Lake Comparator, Python, NumPy, GCC and Tectonic. The verification covered the proof library, integer model, operation trace and experimental checks. The review was automated. Time and expenditure across the original development were not tracked.
