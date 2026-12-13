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
  start_sampling_processes
  boot_simulator
  run_and_report app_xcodebuild test-without-building
  report_process_samples
}

start_sampling_processes() {
  PROCESS_SAMPLES=$(mktemp)
  sample_processes > "$PROCESS_SAMPLES" &
  SAMPLER_PID=$!
}

sample_processes() {
  for _ in {1..30}; do
    echo "--- $(date +%T) load: $(sysctl -n vm.loadavg)"
    ps -c -Ao %cpu,rss,comm -r | head -9 || true
    sleep 10
  done
}

report_process_samples() {
  kill "$SAMPLER_PID" 2> /dev/null || true
  if [[ -n "${CI:-}" ]]; then
    echo "::group::Process samples"
    cat "$PROCESS_SAMPLES"
    echo "::endgroup::"
  fi
  rm -f "$PROCESS_SAMPLES"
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
