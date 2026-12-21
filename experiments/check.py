"""Build and execute an instrumented audit of the pinned original and patched C++ header."""

import argparse
import difflib
import hashlib
import os
import subprocess
import tempfile
from pathlib import Path

root = Path(__file__).resolve().parent
header = (root / "vendor/pocketfft_hdronly.h").read_bytes()
if (
    hashlib.sha256(header).hexdigest()
    != "50f4ddbe60432325f560c706b6f1c49f9e0949fc7f20ae6499f2299e37d9790c"
):
    raise ValueError("Expected upstream header at 33ae5dc9 with Unix line endings.")
s = header.decode()
original = "if (tmp*tmp <= length)"
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument(
    "--certified", action="store_true", help="check 61 and 149 instead of 11"
)
args = parser.parse_args()
c, r = (61, 149) if args.certified else (11, 11)
patchfile = "certified.patch" if args.certified else "planner.patch"
assert s.count(original) == 2
patched = s.replace(original, f"if (tmp <= {c})", 1).replace(
    original, f"if (tmp <= {r})", 1
)
diff = "".join(
    difflib.unified_diff(
        s.splitlines(True),
        patched.splitlines(True),
        "a/pocketfft_hdronly.h",
        "b/pocketfft_hdronly.h",
    )
)
if (root / patchfile).read_text() != diff:
    raise ValueError("Unexpected patch")
# Increment by the number of scalar products in the unrolled inner body.
# Mark the top-level branch in each constructor, including the late pack choice.
multiplications = {
    1410: 8,
    1426: 8,
    1438: 4,
    1861: 4,
    1878: 8,
    1892: 4,
    1902: 2,
    2178: 4,
    2195: 8,
    2209: 4,
    2219: 2,
}


def instrument(text, name):
    lines = text.splitlines(True)
    for j, k in multiplications.items():
        assert lines[j - 2].strip() == "{"
        lines[j - 1] = f"        products += {k};\n" + lines[j - 1]
    for j in [2530, 2537, 2539, 2567, 2574, 2576]:
        v = lines[j - 1].strip()
        assert v.startswith(("packplan=", "blueplan="))
        flag = "true" if v.startswith("blue") else "false"
        lines[j - 1] = f"        {{blue={flag}; {v}}}\n"
    code = "".join(lines).replace(
        "namespace pocketfft {",
        "namespace "
        + name
        + " { static unsigned long long products; static bool blue;",
    )
    return code


with tempfile.TemporaryDirectory() as tmp:
    for name, txt in [("base_fft", s), ("fixed_fft", patched)]:
        (Path(tmp) / (name + ".h")).write_text(instrument(txt, name))
    exe = Path(tmp) / "verify"
    subprocess.run(
        [
            os.environ.get("CXX", "g++"),
            "-std=c++17",
            "-O2",
            "-I",
            tmp,
            str(root / "audit.cpp"),
            "-o",
            str(exe),
        ],
        check=True,
    )
    subprocess.run([str(exe)], check=True)
