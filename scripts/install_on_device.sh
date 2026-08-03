#!/bin/zsh

set -euo pipefail

repository_dir="${0:A:h:h}"
device_udid="${1:-}"
device_build_dir="${TMPDIR%/}/CloserDeviceDerivedData"
app_path="$device_build_dir/Build/Products/Debug-iphoneos/Closer.app"

cd "$repository_dir"

if [[ -z "$device_udid" ]]; then
  device_udid="$(xcrun xctrace list devices 2>/dev/null | awk -F '[()]' '/iPhone.*\([0-9A-F]{25}\)$/ { print $(NF - 1); exit }')"
fi

if [[ -z "$device_udid" ]]; then
  print -u2 "No connected physical iPhone was found. Unlock and connect the device, then retry."
  exit 1
fi

print "Building Closer for iPhone $device_udid …"
xcodebuild \
  -project Closer.xcodeproj \
  -scheme Closer \
  -configuration Debug \
  -destination "id=$device_udid" \
  -derivedDataPath "$device_build_dir" \
  -allowProvisioningUpdates \
  build

codesign --verify --deep --strict --verbose=2 "$app_path"

print "Installing Closer …"
xcrun devicectl device install app --device "$device_udid" "$app_path"

print "Launching Closer …"
if ! xcrun devicectl device process launch \
  --device "$device_udid" \
  --terminate-existing \
  de.matthiasdirks.closer; then
  print -u2 "Closer is installed but iOS denied the first launch."
  print -u2 "On iPhone, open Settings > General > VPN & Device Management, trust the Apple Development profile, then rerun this script."
  exit 2
fi

print "Closer is installed and running on the iPhone."
