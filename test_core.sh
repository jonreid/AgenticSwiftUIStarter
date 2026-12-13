#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat >&2 <<'EOF'
Usage: test_core.sh [--strings | -h]

Run the AppNamePlaceholderCore test suite. Output stays small on either success
or failure.

Options:
  --strings   Compile Localizable.xcstrings into the test bundle first.
              Needed when tests assert on localized strings; without it,
              lookups fall back to their keys instead of their values.
  -h, --help  Show this help and exit.
EOF
}

case "${1:-}" in
  -h|--help)
    usage
    exit 0
    ;;
  --strings)
    COMPILE_STRINGS=true
    ;;
  "")
    COMPILE_STRINGS=false
    ;;
  *)
    usage
    exit 1
    ;;
esac

TESTS_LABEL='Core'
source "$(dirname "$0")/test_reporting.sh"

cd AppNamePlaceholderCore

compile_strings_bundle() {
  local bundle
  bundle="$(swift build --show-bin-path)/AppNamePlaceholderCore_AppNamePlaceholderCore.bundle"
  xcrun xcstringstool compile Sources/AppNamePlaceholderCore/Resources/Localizable.xcstrings --output-directory "$bundle"
}

run_core_tests() {
  if [[ "$COMPILE_STRINGS" == true ]]; then
    swift build --build-tests
    compile_strings_bundle
    swift test --skip-build
  else
    swift test
  fi
}

drop_build_output() {
  awk 'NR==FNR { if (/^Build complete!/) last = FNR; next } FNR > last' "$TMP_OUTPUT" "$TMP_OUTPUT"
}

print_relevant_output() {
  local -a noise_patterns
  noise_patterns=(
    'Suite [A-Z][A-Za-z0-9_]* started\.$'
    'Test ".*" started\.$'
    'Test case passing [0-9]+ arguments? .* started\.$'
    'Test .* passed after [0-9.]+ seconds\.$'
    'Suite [A-Z][A-Za-z0-9_]* passed after [0-9.]+ seconds\.$'
    "^Test Suite '[A-Z][A-Za-z0-9_. ]*' started at .*\\.\$"
    '^Test Case .* started\.$'
    '^Test Case .* passed \([0-9.]+ seconds\)\.$'
    '^[[:space:]]*Executed [0-9]+ tests?, with 0 failures \(0 unexpected\) in .*$'
    "^Test Suite '[A-Z][A-Za-z0-9_. ]*' passed at .*\\.\$"
  )
  drop_build_output | grep -Evf <(printf '%s\n' "${noise_patterns[@]}") || true
}

report_failure() {
  print_relevant_output
  failure_verdict
}

report_warnings() {
  print_relevant_output
  warnings_verdict
}

if ! run_core_tests > "$TMP_OUTPUT" 2>&1; then
  report_failure
  exit 1
fi
if has_warnings; then
  report_warnings
  exit 1
fi
report_passed_tests
