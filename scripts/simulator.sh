# shellcheck shell=bash
SIMULATOR='iPhone 17'

simulator_udid() {
  if ! latest_simulator_udid; then
    echo "❌ No available $SIMULATOR simulator." >&2
    return 1
  fi
}

latest_simulator_udid() {
  xcrun simctl list devices available \
    | grep "^ *$SIMULATOR (" \
    | tail -1 \
    | grep -oE '[0-9A-F]{8}(-[0-9A-F]{4}){3}-[0-9A-F]{12}'
}
