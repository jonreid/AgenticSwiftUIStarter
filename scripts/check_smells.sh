#!/usr/bin/env bash
set -euo pipefail

main() {
  enter_project
  find_smells || reject
  if has_smells; then
    coach_fixes
    reject
  fi
}

enter_project() {
  cd "$(dirname "$0")/.."
}

find_smells() {
  smells=$(habit-sensors --all)
}

has_smells() {
  [[ "$smells" != '[]' ]]
}

coach_fixes() {
  habit-mapper <<<"$smells" >&2 || true
}

reject() {
  local show_stderr_to_claude=2
  exit "$show_stderr_to_claude"
}

main "$@"
