#!/usr/bin/env bash
# test_repro.sh — assert the fix works and the bug reproduces.
set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

fail=0
check() {
  local desc="$1" expect_rc="$2" expect_out="$3" got_out="$4" got_rc="$5"
  if [[ "$got_rc" -eq "$expect_rc" && "$got_out" == "$expect_out" ]]; then
    echo "ok   - $desc"
  else
    echo "FAIL - $desc (rc=$got_rc want=$expect_rc out='$got_out' want='$expect_out')"
    fail=1
  fi
}

# --- fixed implementation: must never crash ---
out=$(bash parse_percent.sh "40/50" 2>&1); rc=$?
check "fixed: valid returns 80"        0 "80" "$out" "$rc"

out=$(bash parse_percent.sh "5/0" 2>&1); rc=$?
check "fixed: zero total handled"      3 "error: total must not be zero" "$out" "$rc"

out=$(bash parse_percent.sh "abc" 2>&1); rc=$?
check "fixed: malformed handled"       2 "error: expected 'used/total' with non-negative integers, got: 'abc'" "$out" "$rc"

# --- buggy implementation: crash must still reproduce (non-zero exit) ---
bash parse_percent_buggy.sh "5/0" >/dev/null 2>&1; rc=$?
[[ "$rc" -ne 0 ]] && echo "ok   - buggy: div-by-zero crashes (rc=$rc)" || { echo "FAIL - buggy: div-by-zero did not crash"; fail=1; }

bash parse_percent_buggy.sh "abc" >/dev/null 2>&1; rc=$?
[[ "$rc" -ne 0 ]] && echo "ok   - buggy: malformed crashes (rc=$rc)" || { echo "FAIL - buggy: malformed did not crash"; fail=1; }

exit $fail
