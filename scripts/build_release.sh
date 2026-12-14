#!/usr/bin/env bash
set -euo pipefail

SCHEME='AppNamePlaceholder'

xcodebuild \
  -configuration Release \
  -scheme "$SCHEME" \
  -sdk iphonesimulator \
  -destination 'generic/platform=iOS Simulator' \
  -disableAutomaticPackageResolution \
  ${SOURCE_PACKAGES_DIR:+-clonedSourcePackagesDirPath "$SOURCE_PACKAGES_DIR" -skipPackageUpdates} \
  CODE_SIGNING_ALLOWED='NO' \
  | xcbeautify --quiet --disable-logging
