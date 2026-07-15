#!/usr/bin/env bash
# parse_percent.sh — convert a "used/total" ratio string into an integer percent.
#
# Usage: parse_percent "40/50"  -> prints 80
#
# FIXED implementation: validates input and never crashes.
set -euo pipefail

parse_percent() {
  local input="${1-}"

  # Guard: must be exactly "int/int".
  if [[ ! "$input" =~ ^[0-9]+/[0-9]+$ ]]; then
    echo "error: expected 'used/total' with non-negative integers, got: '${input}'" >&2
    return 2
  fi

  local used="${input%%/*}"
  local total="${input##*/}"

  # Guard: avoid division-by-zero crash.
  if [[ "$total" -eq 0 ]]; then
    echo "error: total must not be zero" >&2
    return 3
  fi

  echo $(( used * 100 / total ))
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
  parse_percent "${1-}"
fi
