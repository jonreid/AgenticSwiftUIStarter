#!/usr/bin/env bash
set -euo pipefail

SCHEME='AppNamePlaceholder'
SIMULATOR='iPhone 17'
TESTS_LABEL='App'

main() {
  scripts/test_core.sh
  source scripts/test_reporting.sh
  find_simulator
  start_booting_simulator
  build_and_report app_xcodebuild build-for-testing
  await_simulator
  run_and_report app_xcodebuild test-without-building
}

find_simulator() {
  if ! SIMULATOR_UDID="$(latest_simulator_udid)"; then
    echo "❌ No available $SIMULATOR simulator."
    exit 1
  fi
}

start_booting_simulator() {
  echo "Booting $SIMULATOR simulator in background..."
  xcrun simctl boot "$SIMULATOR_UDID" > /dev/null 2>&1 &
}

await_simulator() {
  echo "Waiting for $SIMULATOR simulator..."
  local start=$SECONDS
  if ! run_capturing xcrun simctl bootstatus "$SIMULATOR_UDID" -b -d; then
    cat "$TEST_OUTPUT"
    echo "❌ $SIMULATOR simulator failed to boot."
    exit 1
  fi
  echo "$SIMULATOR simulator ready after $(elapsed_since "$start")."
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
