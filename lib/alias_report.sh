# shellcheck shell=bash
# Read-only helpers for inspecting the alias include file.
# Source this file from a shell or a test; it runs nothing on its own.

ALIAS_FILE=${ALIAS_FILE:-"$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/gitconfig.aliases"}

alias_names() {
  git config --file "$ALIAS_FILE" --name-only --list 2>/dev/null |
    grep -E '^alias[.]' | sed 's/^alias[.]//' | sort || true
}

alias_command() {
  local name=$1
  git config --file "$ALIAS_FILE" --get "alias.$name" 2>/dev/null
}

alias_count() {
  alias_names | wc -l | tr -d ' '
}

alias_missing_values() {
  local name missing=0
  while IFS= read -r name; do
    if [[ -z "$(alias_command "$name")" ]]; then
      printf 'empty alias: %s\n' "$name" >&2
      missing=1
    fi
  done < <(alias_names)
  return "$missing"
}

alias_report() {
  local name
  printf 'alias file: %s\n' "$ALIAS_FILE"
  printf 'aliases: %s\n' "$(alias_count)"
  while IFS= read -r name; do
    printf '  %-12s %s\n' "$name" "$(alias_command "$name")"
  done < <(alias_names)
}
