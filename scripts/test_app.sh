#!/usr/bin/env bash
set -euo pipefail

SCHEME='AppNamePlaceholder'
TESTS_LABEL='App'

main() {
  source scripts/test_reporting.sh
  source scripts/simulator.sh
  SIMULATOR_UDID="$(simulator_udid)"
  build_and_report app_xcodebuild build-for-testing
  boot_simulator
  run_and_report app_xcodebuild test-without-building
}

boot_simulator() {
  echo "Booting $SIMULATOR simulator..."
  local start=$SECONDS
  if ! run_capturing xcrun simctl bootstatus "$SIMULATOR_UDID" -b -d; then
    cat "$TEST_OUTPUT"
    echo "❌ $SIMULATOR simulator failed to boot."
    exit 1
  fi
  echo "Booted $SIMULATOR simulator in $(elapsed_since "$start")."
}

app_xcodebuild() {
  xcodebuild "$1" \
    -scheme "$SCHEME" \
    -sdk iphonesimulator \
    -destination "platform=iOS Simulator,id=$SIMULATOR_UDID" \
    -disableAutomaticPackageResolution \
    ${SOURCE_PACKAGES_DIR:+-clonedSourcePackagesDirPath "$SOURCE_PACKAGES_DIR" -skipPackageUpdates} \
    CODE_SIGNING_ALLOWED='NO' \
    ${CI:+-enableCodeCoverage NO COMPILER_INDEX_STORE_ENABLE=NO}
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
