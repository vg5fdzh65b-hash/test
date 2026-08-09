#!/bin/zsh

set -euo pipefail

repository_dir="${0:A:h:h}"
archive_path="$repository_dir/.build/Closer-AppStore.xcarchive"
export_path="$repository_dir/.build/AppStoreUpload"

cd "$repository_dir"

scripts/app_store_preflight.sh

print "Creating signed App Store archive …"
xcodebuild \
  -project Closer.xcodeproj \
  -scheme Closer \
  -configuration Release \
  -destination 'generic/platform=iOS' \
  -archivePath "$archive_path" \
  -allowProvisioningUpdates \
  archive

app_path="$archive_path/Products/Applications/Closer.app"
watch_app_path="$app_path/Watch/Closer Watch App.app"
if ! codesign --verify --deep --strict "$app_path"; then
  print "Archive was created but is not validly signed: $app_path" >&2
  exit 1
fi

if [[ ! -d "$watch_app_path" ]]; then
  print "Archive is missing the embedded Watch app: $watch_app_path" >&2
  exit 1
fi

app_build="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$app_path/Info.plist")"
watch_build="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$watch_app_path/Info.plist")"
if [[ "$app_build" != "$watch_build" ]]; then
  print "iPhone build ($app_build) and Watch build ($watch_build) do not match." >&2
  exit 1
fi

print "Signed archive verified."
print "Embedded Watch app verified (build $watch_build)."

print "Validating and uploading archive to App Store Connect …"
xcodebuild \
  -exportArchive \
  -archivePath "$archive_path" \
  -exportPath "$export_path" \
  -exportOptionsPlist Config/AppStoreExportOptions.plist \
  -allowProvisioningUpdates

print "Upload handed to App Store Connect successfully."
