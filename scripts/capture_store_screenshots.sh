#!/bin/zsh

set -euo pipefail

repository_dir="${0:A:h:h}"
derived_data="$repository_dir/build/store-screenshots-derived-data"
output_dir="$repository_dir/store/screenshots"
runtime_key="com.apple.CoreSimulator.SimRuntime.iOS-26-5"

cd "$repository_dir"

xcodebuild \
  -project Closer.xcodeproj \
  -scheme Closer \
  -sdk iphonesimulator \
  -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath "$derived_data" \
  CODE_SIGNING_ALLOWED=NO \
  build >/tmp/closer-screenshot-build.log

app_path="$derived_data/Build/Products/Debug-iphonesimulator/Closer.app"
bundle_id="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$app_path/Info.plist")"
if [[ -z "$bundle_id" ]]; then
  echo "Could not read bundle identifier from $app_path" >&2
  exit 1
fi
mkdir -p "$output_dir/de-DE" "$output_dir/en-US"

device_id() {
  local device_name="$1"
  xcrun simctl list -j devices available | python3 -c '
import json, sys
data = json.load(sys.stdin)
runtime, name = sys.argv[1], sys.argv[2]
matches = [d["udid"] for d in data["devices"].get(runtime, []) if d["name"] == name and d.get("isAvailable")]
if not matches:
    raise SystemExit(f"No available simulator named {name} for {runtime}")
print(matches[0])
' "$runtime_key" "$device_name"
}

capture() {
  local device_name="$1"
  local locale="$2"
  local language="$3"
  local filename="$4"
  local appearance="$5"
  shift 5
  local udid
  local png_path
  local jpg_path
  udid="$(device_id "$device_name")"
  png_path="$output_dir/$filename"
  jpg_path="${png_path%.png}.jpg"

  xcrun simctl boot "$udid" 2>/dev/null || true
  xcrun simctl bootstatus "$udid" -b >/dev/null
  xcrun simctl status_bar "$udid" override \
    --time '9:41' \
    --batteryState charged \
    --batteryLevel 100 \
    --wifiBars 3 \
    --cellularBars 4
  xcrun simctl ui "$udid" appearance "$appearance"
  xcrun simctl uninstall "$udid" "$bundle_id" 2>/dev/null || true
  xcrun simctl install "$udid" "$app_path"
  xcrun simctl launch "$udid" "$bundle_id" \
    "$@" \
    -AppleLanguages "($language)" \
    -AppleLocale "$locale" >/dev/null
  # A freshly installed simulator app can need several seconds before its first
  # SwiftUI frame is rendered. Waiting here prevents blank store screenshots.
  sleep 12
  xcrun simctl io "$udid" screenshot "$png_path" >/dev/null
  sips -s format jpeg -s formatOptions 95 "$png_path" --out "$jpg_path" >/dev/null
  rm "$png_path"
  xcrun simctl terminate "$udid" "$bundle_id" >/dev/null
}

for device in "iPhone 17 Pro Max:iphone" "iPad Pro 13-inch (M5):ipad"; do
  device_name="${device%%:*}"
  prefix="${device##*:}"
  for language_pair in "de_DE:de:de-DE" "en_US:en:en-US"; do
    locale="${language_pair%%:*}"
    rest="${language_pair#*:}"
    language="${rest%%:*}"
    folder="${rest#*:}"
    capture "$device_name" "$locale" "$language" "$folder/$prefix-home.png" light -closerScreenshotMode
    capture "$device_name" "$locale" "$language" "$folder/$prefix-02-journey.png" light -closerScreenshotMode -closerJourneyMode -closerJourneyStep 1
    capture "$device_name" "$locale" "$language" "$folder/$prefix-03-stillness.png" light -closerScreenshotMode -closerStillnessMode -closerStillnessRunning
    capture "$device_name" "$locale" "$language" "$folder/$prefix-04-night.png" dark -closerScreenshotMode
    capture "$device_name" "$locale" "$language" "$folder/$prefix-05-reflect.png" light -closerInsightsMode
    xcrun simctl ui "$(device_id "$device_name")" appearance light
  done
done

echo "Store screenshots written to $output_dir"
