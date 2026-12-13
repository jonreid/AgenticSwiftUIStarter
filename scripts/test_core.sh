#!/usr/bin/env bash
set -euo pipefail

TESTS_LABEL='Core'

main() {
  parse_options "$@"
  source scripts/test_reporting.sh
  cd AppNamePlaceholderCore
  build_and_report swift build --build-tests ${CI:+--disable-index-store}
  compile_strings_if_requested
  run_and_report swift test --skip-build
}

parse_options() {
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
}

usage() {
  cat >&2 <<'EOF'
Usage: scripts/test_core.sh [--strings | -h]

Run the AppNamePlaceholderCore test suite. Output stays small on either success
or failure.

Options:
  --strings   Compile Localizable.xcstrings into the test bundle first.
              Needed when tests assert on localized strings; without it,
              lookups fall back to their keys instead of their values.
  -h, --help  Show this help and exit.
EOF
}

compile_strings_if_requested() {
  if [[ "$COMPILE_STRINGS" == true ]]; then
    compile_strings_and_report
  fi
}

compile_strings_and_report() {
  echo "Compiling $TESTS_LABEL strings..."
  local start=$SECONDS
  run_quietly compile_strings_bundle
  echo "Compiled $TESTS_LABEL strings in $(elapsed_since "$start")."
}

compile_strings_bundle() {
  local bundle
  bundle="$(swift build --show-bin-path)/AppNamePlaceholderCore_AppNamePlaceholderCore.bundle"
  xcrun xcstringstool compile Sources/AppNamePlaceholderCore/Resources/Localizable.xcstrings --output-directory "$bundle"
}

report_failure() {
  print_relevant_output
  failure_verdict
}

report_warnings() {
  print_relevant_output
  warnings_verdict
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

drop_build_output() {
  awk 'NR==FNR { if (/^Build complete!/) last = FNR; next } FNR > last' "$TEST_OUTPUT" "$TEST_OUTPUT"
}

main "$@"
