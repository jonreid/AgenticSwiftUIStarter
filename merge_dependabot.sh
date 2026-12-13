#!/usr/bin/env bash
set -euo pipefail

main() {
  if ! gh pr merge --auto --rebase "$PR_URL"; then
    explain_token_setup
  fi
}

explain_token_setup() {
  echo '::warning::Dependabot auto-merge failed. Check that:'
  echo '- Settings → General → Allow auto-merge is on'
  echo '- Settings → Secrets and variables → Dependabot → GH_ACTION_TOKEN holds a classic PAT with repo and workflow scopes'
}

main "$@"
