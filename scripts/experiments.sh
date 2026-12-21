#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../experiments"
mkdir -p ../.lake/experiments
work=$(mktemp -d "$PWD/../.lake/experiments/check.XXXXXXXX")
export TMPDIR="$work"
echo "Experiment outputs in $work"

for name in operators caps census; do
  standard=c++17
  if [[ "$name" == operators ]]; then standard=c++20; fi
  "${CXX:-g++}" -O3 -std="$standard" "$name.cpp" -o "$work/$name"
  "$work/$name" > "$work/$name.csv"
  diff -u "$name.csv" "$work/$name.csv"
done

python3 mean.py > "$work/mean.csv"
diff -u mean.csv "$work/mean.csv"
python3 crosscheck.py
python3 check.py > "$work/simple.csv"
python3 check.py --certified > "$work/certified.csv"
diff -u "$work/simple.csv" "$work/certified.csv"
python3 summarize.py
