#!/usr/bin/env bash
set -euo pipefail

SCHEME='AppNamePlaceholder'
SIMULATOR='iPhone 17'
TESTS_LABEL='App'

main() {
  scripts/test_core.sh
  source scripts/test_reporting.sh
  find_simulator
  build_and_report app_xcodebuild build-for-testing
  boot_simulator
  probe_xcodebuild_stall
  run_and_report app_xcodebuild test-without-building
}

probe_xcodebuild_stall() {
  time_probe 'xcodebuild startup' xcodebuild -version
  time_probe 'destination lookup' xcodebuild -showdestinations -scheme "$SCHEME"
}

time_probe() {
  local label=$1
  shift
  local start=$SECONDS
  run_capturing "$@" || true
  echo "Probe $label took $(elapsed_since "$start")."
}

find_simulator() {
  if ! SIMULATOR_UDID="$(latest_simulator_udid)"; then
    echo "❌ No available $SIMULATOR simulator."
    exit 1
  fi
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

latest_simulator_udid() {
  xcrun simctl list devices available \
    | grep "^ *$SIMULATOR (" \
    | tail -1 \
    | grep -oE '[0-9A-F]{8}(-[0-9A-F]{4}){3}-[0-9A-F]{12}'
}

app_xcodebuild() {
  xcodebuild "$1" \
    -scheme "$SCHEME" \
    -sdk iphonesimulator \
    -destination "platform=iOS Simulator,id=$SIMULATOR_UDID" \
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
