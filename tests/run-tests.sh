#!/usr/bin/env bash
# Lightweight checks for the alias pack and the pre-push guard.
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
ZERO="0000000000000000000000000000000000000000"
HEAD_A="1111111111111111111111111111111111111111"
HEAD_B="2222222222222222222222222222222222222222"
failures=0

pass() { printf 'ok   %s\n' "$1"; }
fail() { printf 'fail %s\n' "$1"; failures=$((failures + 1)); }

check_syntax() {
  local script
  for script in bin/git-guard-push lib/alias_report.sh tests/run-tests.sh; do
    if bash -n "$ROOT/$script"; then
      pass "syntax $script"
    else
      fail "syntax $script"
    fi
  done
}

check_json() {
  if python3 -m json.tool "$ROOT/config/aliases.json" >/dev/null 2>&1; then
    pass "json config/aliases.json"
  else
    fail "json config/aliases.json"
  fi
}

check_alias_entries() {
  local count
  count=$(git config --file "$ROOT/gitconfig.aliases" --name-only --list |
    grep -E '^alias[.]' | wc -l | tr -d ' ')
  if [[ "$count" -ge 10 ]]; then
    pass "alias entries ($count)"
  else
    fail "alias entries ($count)"
  fi
}

expect_exit() {
  local want=$1 label=$2 line=$3
  local got=0
  printf '%s\n' "$line" | "$ROOT/bin/git-guard-push" >/dev/null 2>&1 || got=$?
  if [[ "$got" -eq "$want" ]]; then
    pass "$label"
  else
    fail "$label (exit $got, want $want)"
  fi
}

check_syntax
check_json
check_alias_entries

expect_exit 1 "delete protected branch" "(delete) $ZERO refs/heads/main $HEAD_A"
expect_exit 0 "new branch push" "$HEAD_A $HEAD_B refs/heads/topic $ZERO"

if printf '' | "$ROOT/bin/git-guard-push" --help >/dev/null 2>&1; then
  pass "help flag"
else
  fail "help flag"
fi

if [[ "$failures" -gt 0 ]]; then
  printf '\n%s check(s) failed\n' "$failures" >&2
  exit 1
fi
printf '\nall checks passed\n'
