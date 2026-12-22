#!/usr/bin/env bash
set -euo pipefail

committed_by_claude() {
  [[ -n "${CLAUDECODE:-}" ]]
}

if ! committed_by_claude; then
  scripts/check_smells.sh
fi
