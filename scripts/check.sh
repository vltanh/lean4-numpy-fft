#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

lake build
lake env lean scripts/Audit.lean | tee .lake/axiom-report.txt
diff -u docs/axiom-report.txt .lake/axiom-report.txt
lake env lean --run scripts/Replay.lean
python3 scripts/check_sync.py
lake env lake comparator --config=Palomar/comparator.json --paranoid
