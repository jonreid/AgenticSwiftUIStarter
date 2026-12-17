#!/usr/bin/env bash
set -euo pipefail

TESTS_LABEL='Core'

main() {
  parse_options "$@"
  source scripts/test_reporting.sh
  cd AppNamePlaceholderCore
  build_and_report swift build --build-tests ${CI:+--disable-index-store}
  run_and_report swift test --skip-build
}

parse_options() {
  case "${1:-}" in
    -h|--help)
      usage
      exit 0
      ;;
    "")
      ;;
    *)
      usage
      exit 1
      ;;
  esac
}

usage() {
  cat >&2 <<'EOF'
Usage: scripts/test_core.sh [-h]

Run the AppNamePlaceholderCore test suite. Output stays small on either success
or failure.

Options:
  -h, --help  Show this help and exit.
EOF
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
