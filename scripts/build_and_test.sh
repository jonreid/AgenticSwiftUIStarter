#!/usr/bin/env bash
set -euo pipefail

SCHEME='AppNamePlaceholder'
SIMULATOR='iPhone 17'
TESTS_LABEL='App'

main() {
  scripts/test_core.sh
  source scripts/test_reporting.sh
  build_and_report app_xcodebuild build-for-testing
  run_and_report app_xcodebuild test-without-building
}

app_xcodebuild() {
  xcodebuild "$1" \
    -scheme "$SCHEME" \
    -sdk iphonesimulator \
    -destination "platform=iOS Simulator,OS=latest,name=$SIMULATOR" \
    -disableAutomaticPackageResolution \
    CODE_SIGNING_ALLOWED='NO'
}

report_failure() {
  xcbeautify --renderer github-actions < "$TEST_OUTPUT" | grep '^::' || true
  failure_verdict
}

report_warnings() {
  print_warnings
  warnings_verdict
}

main "$@"
