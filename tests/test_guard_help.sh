#!/usr/bin/env bash
# Focused checks for the guard usage path and its exit status.
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
GUARD="$ROOT/bin/git-guard-push"

output=$("$GUARD" --help)
case $output in
  *ALLOW_FORCE_PUSH*) ;;
  *)
    printf 'usage text is missing the override flag\n' >&2
    exit 1
    ;;
esac

if "$GUARD" --help >/dev/null 2>&1; then
  printf 'help exits cleanly\n'
else
  printf 'help returned a non-zero status\n' >&2
  exit 1
fi
