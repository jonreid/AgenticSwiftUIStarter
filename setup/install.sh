#!/usr/bin/env bash
set -euo pipefail

main() {
  cd "$(dirname "$0")/.."
  require_homebrew
  install_tools
  install_git_hooks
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

install_git_hooks() {
  if ! git rev-parse --git-dir >/dev/null 2>&1; then
    echo "Not a git repo; skipping git hooks." >&2
    return 0
  fi
  install_git_hook pre-commit scripts/pre_commit_checks.sh
  install_git_hook post-commit scripts/post_commit_checks.sh
  install_git_hook pre-push scripts/check_smells.sh
}

install_git_hook() {
  local name="$1" script="$2"
  local hook
  hook="$(git rev-parse --git-path "hooks/$name")"
  cat > "$hook" <<EOF
#!/usr/bin/env bash
set -euo pipefail

$script
EOF
  chmod +x "$hook"
  echo "Installed $name hook."
}

resolve_packages() {
  echo "Resolving Swift package dependencies..."
  xcodebuild -resolvePackageDependencies >/dev/null
  echo "Resolved Package.resolved (build scripts skip resolution)."
}

main "$@"
