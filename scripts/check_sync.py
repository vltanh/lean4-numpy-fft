"""Check the standalone statement, proof imports, result map and local links."""

import hashlib
import json
import re
from pathlib import Path

import yaml


def check(condition, message):
    if not condition:
        raise SystemExit(message)


def read(path):
    return Path(path).read_text(encoding="utf-8")


def check_statements():
    cfg = json.loads(read("Palomar/comparator.json"))
    metadata = yaml.safe_load(read("Palomar/formalization.yaml"))
    alignment = metadata["alignment"]
    targets = cfg["theorem_names"]
    check(len(targets) == len(set(targets)), "Duplicate comparison target")
    readme = read("README.md")
    for module in ("Challenge", "Solution"):
        check(
            cfg[module.lower() + "_module"] == f"Palomar.{module}",
            f"Wrong {module} module",
        )
        code = read(f"Palomar/{module}.lean")
        if module == "Challenge":
            check(
                code.startswith(read("NumpyFFT/Defs.lean")),
                "Challenge definitions differ from Defs",
            )
        names = re.findall(r"^theorem (\w+)\b", code, re.MULTILINE)
        qualified = [f"{alignment['namespace']}.{name}" for name in names]
        check(qualified == targets, f"{module} and Comparator targets differ")
        for name in names:
            check(f"`{name}`" in readme, f"Missing README entry for {name}")

    entries = alignment["statements"]
    check(
        [row["lean"] for row in entries] == targets,
        "Metadata and Comparator targets differ",
    )
    report = read("docs/axiom-report.txt").splitlines()
    check(
        [line.split()[0] for line in report] == sorted(targets),
        "Axiom report coverage differs",
    )

    paper = Path("docs/paper")
    sections = re.findall(r"\\input\{(sections/[^}]+)\}", read(paper / "main.tex"))
    sources = [paper / (section + ".tex") for section in sections]
    check(
        sorted(sources) == sorted((paper / "sections").glob("*.tex")),
        "Check manuscript inputs",
    )
    labels = re.findall(
        r"\\begin\{(theorem|lemma|corollary|proposition)\}(?:\[[^\]]*\])?\\label\{([^}]+)\}",
        "\n".join(read(path) for path in sources),
    )
    check(labels, "No manuscript statements found")
    index = re.findall(
        r"^\| ((?:Theorem|Lemma|Corollary|Proposition) \d+) \|",
        read("docs/results.md"),
        re.MULTILINE,
    )
    expected = [f"{kind.title()} {i}" for i, (kind, _) in enumerate(labels, 1)]
    check(index == expected, "Result index and manuscript numbering differ")
    source_labels = {label for _, label in labels}
    for row in entries:
        check(row["source"] in source_labels, f"Unknown source {row}")
        check(
            row["module"] == cfg["solution_module"] and row["status"] == "proved",
            f"Check {row}",
        )


def check_sources():
    imports = re.findall(
        r"^import all (\S+)$", read("scripts/Audit.lean"), re.MULTILINE
    )
    modules = {
        ".".join(f.with_suffix("").parts) for f in Path("NumpyFFT").rglob("*.lean")
    }
    check(
        set(imports) == modules | {"NumpyFFT", "Palomar.Solution"},
        "Audit imports differ",
    )
    header = Path("experiments/vendor/pocketfft_hdronly.h").read_bytes()
    check(
        hashlib.sha256(header).hexdigest()
        == "50f4ddbe60432325f560c706b6f1c49f9e0949fc7f20ae6499f2299e37d9790c",
        "Header differs",
    )
    for path in [
        Path("README.md"),
        Path("experiments/README.md"),
        *Path("docs").rglob("*.md"),
    ]:
        for link in re.findall(r"\]\(([^)\s]+)\)", read(path)):
            if "://" not in link:
                target = path.parent / link.split("#", 1)[0]
                check(target.exists(), f"Broken link in {path} to {link}")


if __name__ == "__main__":
    check_statements()
    check_sources()
    print("Statement coverage, source references and local paths agree.")
