#!/usr/bin/env bash
# repro.sh — demonstrate the crash in parse_percent_buggy.sh.
# Each case runs in a subshell so an abort does not kill this driver.
set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

run() {
  local label="$1" arg="$2"
  local out rc
  out="$(bash parse_percent_buggy.sh "$arg" 2>&1)"; rc=$?
  printf '%-16s arg=%-8q exit=%-3d out=%s\n' "$label" "$arg" "$rc" "$out"
}

echo "== buggy implementation =="
run "valid"      "40/50"
run "div-by-zero" "5/0"
run "malformed"   "abc"
