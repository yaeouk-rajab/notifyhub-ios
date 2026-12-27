#!/usr/bin/env bash
# Builds the app in Release for the iOS Simulator, installs and launches it,
# checks it is still running, then zips it into dist/. This is not a device
# build: it is ad-hoc signed and cannot be installed on an iPhone.
#
# usage: simulator-release.sh <scheme> <bundle-id> <version>   (macOS only)
set -euo pipefail

scheme="${1:?scheme}" bundle="${2:?bundle id}" version="${3:?version}"

latest="$(find /Applications -maxdepth 1 -name 'Xcode_*.app' | sort -V | tail -1)"
sudo xcode-select -switch "${latest:-/Applications/Xcode.app}"
command -v xcodegen >/dev/null || brew install xcodegen
xcodegen generate

xcodebuild build -project "$scheme.xcodeproj" -scheme "$scheme" -configuration Release \
  -destination "generic/platform=iOS Simulator" -derivedDataPath build \
  MARKETING_VERSION="${version%%-*}"
app="build/Build/Products/Release-iphonesimulator/$scheme.app"

device="$(xcrun simctl list devices available -j | jq -r '
  [.devices | to_entries[] | select(.key | contains("SimRuntime.iOS-"))
   | (.key | capture("iOS-(?<v>[0-9-]+)$").v | split("-") | map(tonumber)) as $v
   | .value[] | select(.name | startswith("iPhone")) | {udid, $v}]
  | sort_by(.v) | last | .udid')"
xcrun simctl boot "$device"
xcrun simctl bootstatus "$device" -b
xcrun simctl install "$device" "$app"
launched="$(xcrun simctl launch "$device" "$bundle")"
pid="${launched##*: }"
sleep 15
# A Simulator app is a process on the host, so it must still be there.
ps -p "$pid" >/dev/null || { echo "::error::$bundle stopped after launching"; exit 1; }
echo "launched $bundle and it is still running"
xcrun simctl shutdown "$device"

mkdir -p dist
ditto -c -k --keepParent "$app" "dist/$scheme-$version-simulator.zip"
(cd dist && shasum -a 256 -- *.zip > SHA256SUMS)
