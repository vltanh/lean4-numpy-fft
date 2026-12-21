#!/bin/sh
set -eu
cd "$(dirname "$0")"
mkdir -p ../.lake/experiments
d=$(mktemp -d "$PWD/../.lake/experiments/timing.XXXXXXXX")
patch -s -o "$d/repaired.h" vendor/pocketfft_hdronly.h < planner.patch
"${CXX:-g++}" -std=c++17 -O3 -I"$d" time_patch.cpp -o "$d/run"
"$d/run"
