#!/usr/bin/env bash
set -euo pipefail

SCHEME='AppNamePlaceholder'
DESTINATION='platform=iOS Simulator,OS=latest,name=iPhone 17'

./test_core.sh

TMP_OUTPUT=$(mktemp)
trap 'rm -f "$TMP_OUTPUT"' EXIT

run_app_tests() {
  xcodebuild test -scheme "$SCHEME" -sdk iphonesimulator -destination "$DESTINATION" -disableAutomaticPackageResolution CODE_SIGNING_ALLOWED='NO'
}

count_tests() {
  awk '
    /Executed [0-9]+ tests?/ {
      xctest=$2
    }
    match($0, /Test run with [0-9]+ tests?/) {
      split(substr($0, RSTART, RLENGTH), words, " ")
      swift=words[4]
    }
    END {
      print xctest+swift+0
    }
  ' "$TMP_OUTPUT"
}

report_passed_tests() {
  echo "✅ All app tests passed: $(count_tests) tests."
}

failure_verdict() {
  if grep -q "Test run.*failed\|Test Suite.*failed\|recorded an issue" "$TMP_OUTPUT"; then
    echo "❌ App tests failed."
  else
    echo "❌ App build failed."
  fi
}

report_failure() {
  xcbeautify --renderer github-actions < "$TMP_OUTPUT" | grep '^::' || true
  failure_verdict
}

print_warnings() {
  grep "recorded a warning" "$TMP_OUTPUT"
}

has_warnings() {
  print_warnings > /dev/null
}

report_warnings() {
  print_warnings
  echo "❌ App tests recorded warnings. Warnings fail the build."
}

if ! run_app_tests > "$TMP_OUTPUT" 2>&1; then
  report_failure
  exit 1
fi
if has_warnings; then
  report_warnings
  exit 1
fi
report_passed_tests
