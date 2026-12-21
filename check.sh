#!/bin/sh
set -eu
cd "$(dirname "$0")"
lake build
report=$(lake env lean Audit.lean) || { printf '%s\n' "$report"; exit 1; }
printf '%s\n' "$report"
if printf '%s\n' "$report" | grep -Eq 'sorryAx|ofReduceBool|ofReduceNat'; then
  exit 1
fi
lake env lean --run Replay.lean
