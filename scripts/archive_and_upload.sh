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

print "Validating and uploading archive to App Store Connect …"
xcodebuild \
  -exportArchive \
  -archivePath "$archive_path" \
  -exportPath "$export_path" \
  -exportOptionsPlist Config/AppStoreExportOptions.plist \
  -allowProvisioningUpdates

print "Upload handed to App Store Connect successfully."
