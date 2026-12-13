#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "Usage: $0 [prod|test|all]" >&2
  exit 1
}

mode="${1:-prod}"
paths=(.)
exclude_dirs="build,.build,DerivedData,ThirdParty,vendor"

case "$mode" in
  prod) exclude_dirs+=",AppNamePlaceholderTests,Tests" ;;
  test) paths=(AppNamePlaceholderTests AppNamePlaceholderCore/Tests) ;;
  all) ;;
  *) usage ;;
esac

cloc "${paths[@]}" --include-lang=Swift --exclude-dir="$exclude_dirs" | tail -3
