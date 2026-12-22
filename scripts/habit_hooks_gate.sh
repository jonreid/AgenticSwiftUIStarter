#!/usr/bin/env bash
set -euo pipefail

main() {
  enter_project
  find_smells || block_commit
  if has_smells; then
    coach_fixes
    block_commit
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

block_commit() {
  local claude_hook_block=2
  exit "$claude_hook_block"
}

main "$@"
