#!/bin/bash
set -euo pipefail

version="${1:?usage: scripts/build-dmg.sh <version>}"
root="$(cd "$(dirname "$0")/.." && pwd)"
derived_data="$root/build"
dmg="$derived_data/Odit-$version.dmg"
staging="$(mktemp -d)"
trap 'rm -rf "$staging"' EXIT

xcodebuild \
  -project "$root/Odit.xcodeproj" \
  -scheme Odit \
  -configuration Release \
  -derivedDataPath "$derived_data" \
  -destination 'generic/platform=macOS' \
  MARKETING_VERSION="$version" \
  ONLY_ACTIVE_ARCH=NO \
  -quiet \
  build

cp -R "$derived_data/Build/Products/Release/Odit.app" "$staging/"
ln -s /Applications "$staging/Applications"
rm -f "$dmg"
diskutil image create from --format UDZO --volumeName "Odit $version" "$staging" "$dmg"

echo "$dmg"
