#!/usr/bin/env bash
set -euo pipefail

SCHEME='AppNamePlaceholder'
SIMULATOR='iPhone 17'

./test_core.sh

TESTS_LABEL='App'
source "$(dirname "$0")/test_reporting.sh"

run_app_tests() {
  xcodebuild test \
    -scheme "$SCHEME" \
    -sdk iphonesimulator \
    -destination "platform=iOS Simulator,OS=latest,name=$SIMULATOR" \
    -disableAutomaticPackageResolution \
    CODE_SIGNING_ALLOWED='NO'
}

report_failure() {
  xcbeautify --renderer github-actions < "$TMP_OUTPUT" | grep '^::' || true
  failure_verdict
}

report_warnings() {
  print_warnings
  warnings_verdict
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
