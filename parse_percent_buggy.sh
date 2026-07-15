#!/usr/bin/env bash
# parse_percent_buggy.sh — the ORIGINAL crashing implementation, kept to
# document and reproduce the failure. Do not use in production.
set -euo pipefail

parse_percent_buggy() {
  local input="${1-}"
  local used="${input%%/*}"
  local total="${input##*/}"
  # No validation: division-by-zero and non-numeric input abort the script.
  echo $(( used * 100 / total ))
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
  parse_percent_buggy "${1-}"
fi
