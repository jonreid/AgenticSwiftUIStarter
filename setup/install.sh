#!/usr/bin/env bash
set -euo pipefail

main() {
  cd "$(dirname "$0")/.."
  require_homebrew
  install_tools
  install_pre_commit_hook
  resolve_packages
}

require_homebrew() {
  if ! command -v brew >/dev/null 2>&1; then
    echo "Homebrew not found. Install it from https://brew.sh then re-run ./setup/install.sh" >&2
    exit 1
  fi
}

install_tools() {
  brew bundle --file setup/Brewfile
}

install_pre_commit_hook() {
  local repo_root
  if ! repo_root="$(git rev-parse --show-toplevel 2>/dev/null)"; then
    echo "Not a git repo; skipping pre-commit hook." >&2
    return 0
  fi
  local hook="$repo_root/.git/hooks/pre-commit"
  cat > "$hook" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail

scripts/pre_commit_checks.sh
EOF
  chmod +x "$hook"
  echo "Installed pre-commit hook."
}

resolve_packages() {
  echo "Resolving Swift package dependencies..."
  xcodebuild -resolvePackageDependencies >/dev/null
  echo "Resolved Package.resolved (build scripts skip resolution)."
}

main "$@"
