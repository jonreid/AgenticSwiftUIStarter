#!/usr/bin/env bash
set -euo pipefail

source scripts/simulator.sh
udid="$(simulator_udid)"
echo "$HOME/Library/Developer/CoreSimulator/Devices/$udid"
