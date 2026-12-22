#!/usr/bin/env bash
set -euo pipefail

OLD="AppNamePlaceholder"
NEW="${1:-}"

main() {
  require_valid_name
  require_git_repo
  cd "$(git rev-parse --show-toplevel)"
  require_different_name
  require_clean_tree
  replace_name_in_files "setup/${0##*/}"
  rename_paths
  stage_changes
  remove_stale_build
  echo "Renamed $OLD -> $NEW. Review with: git status"
}

require_valid_name() {
  if [[ ! "$NEW" =~ ^[A-Za-z][A-Za-z0-9]*$ ]]; then
    echo "usage: ${0##*/} <NewAppName>   (letters and digits, starting with a letter)" >&2
    exit 1
  fi
}

require_git_repo() {
  if ! git rev-parse --git-dir >/dev/null 2>&1; then
    echo "Not a git repo. Run 'git init' first, or clone the template instead of downloading the ZIP." >&2
    exit 1
  fi
}

require_different_name() {
  if [[ "$NEW" == "$OLD" ]]; then
    echo "Already named $OLD" >&2
    exit 1
  fi
}

require_clean_tree() {
  if ! git diff --quiet || ! git diff --cached --quiet; then
    echo "Working tree not clean. Commit or stash first." >&2
    exit 1
  fi
}

replace_name_in_files() {
  local self="$1" file
  git grep -lI "$OLD" -- . ":!$self" | while IFS= read -r file; do
    sed -i '' "s/$OLD/$NEW/g" "$file"
  done
}

rename_paths() {
  local old_path
  while old_path=$(shallowest_path_with_old_name) && [[ -n "$old_path" ]]; do
    git mv "$old_path" "${old_path//$OLD/$NEW}"
  done
}

shallowest_path_with_old_name() {
  git ls-files | awk -F/ -v old="$OLD" '
    found { next }
    {
      for (i = 1; i <= NF; i++) {
        if (index($i, old)) {
          path = $1
          for (j = 2; j <= i; j++) path = path "/" $j
          print path
          found = 1
          next
        }
      }
    }
  '
}

stage_changes() {
  git add --update
}

remove_stale_build() {
  rm -rf "${NEW}Core/.build"
}

main "$@"
