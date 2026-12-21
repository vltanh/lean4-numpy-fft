#!/bin/sh
set -eu
cd "$(dirname "$0")"
d=$(mktemp -d)
trap 'rm -rf -- "$d"' EXIT
patch -s -o "$d/repaired.h" vendor/pocketfft_hdronly.h < planner.patch
"${CXX:-g++}" -std=c++17 -O3 -I"$d" time_patch.cpp -o "$d/run"
"$d/run"
