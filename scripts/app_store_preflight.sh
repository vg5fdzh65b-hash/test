#!/bin/zsh

set -u

repository_dir="${0:A:h:h}"
archive_path="$repository_dir/.build/Closer-AppStore.xcarchive"
failures=0
warnings=0

pass() { print "✅ $1" }
fail() { print "❌ $1"; failures=$((failures + 1)) }
warn() { print "⚠️  $1"; warnings=$((warnings + 1)) }

cd "$repository_dir"

print "Closer App Store preflight"
print ""

shared_scheme="Closer.xcodeproj/xcshareddata/xcschemes/Closer.xcscheme"
if [[ -f "$shared_scheme" ]] && xmllint --noout "$shared_scheme" >/dev/null 2>&1; then
  pass "Shared Closer scheme is committed for Xcode Cloud"
else
  fail "Shared Closer scheme is missing or invalid; Xcode Cloud cannot archive reliably"
fi

developer_dir="$(xcode-select -p 2>/dev/null || true)"
if [[ "$developer_dir" == *"Xcode.app/Contents/Developer"* ]]; then
  pass "Full Xcode is active: $developer_dir"
else
  fail "Full Xcode is not active. Run: sudo xcode-select -s /Applications/Xcode.app/Contents/Developer"
fi

macos_version="$(sw_vers -productVersion 2>/dev/null || true)"
macos_build="$(sw_vers -buildVersion 2>/dev/null || true)"
if [[ "$macos_build" == *[[:lower:]] ]]; then
  fail "Pre-release macOS detected: ${macos_version:-unknown} (${macos_build:-unknown}). Create App Store archives on a stable macOS release."
elif [[ -n "$macos_version" && -n "$macos_build" ]]; then
  pass "Stable macOS build: $macos_version ($macos_build)"
else
  fail "macOS version/build could not be read"
fi

settings="$(xcodebuild -project Closer.xcodeproj -scheme Closer -configuration Release -showBuildSettings 2>/dev/null || true)"
bundle_id="$(print -r -- "$settings" | awk -F ' = ' '/^[[:space:]]*PRODUCT_BUNDLE_IDENTIFIER = / { print $2; exit }')"
team_id="$(print -r -- "$settings" | awk -F ' = ' '/^[[:space:]]*DEVELOPMENT_TEAM = / { print $2; exit }')"
version="$(print -r -- "$settings" | awk -F ' = ' '/^[[:space:]]*MARKETING_VERSION = / { print $2; exit }')"
build_number="$(print -r -- "$settings" | awk -F ' = ' '/^[[:space:]]*CURRENT_PROJECT_VERSION = / { print $2; exit }')"
watch_settings="$(xcodebuild -project Closer.xcodeproj -target 'Closer Watch App' -configuration Release -showBuildSettings 2>/dev/null || true)"
watch_version="$(print -r -- "$watch_settings" | awk -F ' = ' '/^[[:space:]]*MARKETING_VERSION = / { print $2; exit }')"
watch_build_number="$(print -r -- "$watch_settings" | awk -F ' = ' '/^[[:space:]]*CURRENT_PROJECT_VERSION = / { print $2; exit }')"

if [[ -n "$bundle_id" && "$bundle_id" != com.example.* ]]; then
  pass "Final bundle ID: $bundle_id"
else
  fail "Bundle ID is still a placeholder: ${bundle_id:-not found}"
fi

if [[ -n "$team_id" ]]; then
  pass "Apple Development Team configured: $team_id"
else
  fail "No Apple Development Team is configured in the Closer target"
fi

if [[ -n "$version" && -n "$build_number" ]]; then
  pass "Version/build: $version ($build_number)"
else
  fail "Version or build number could not be read"
fi

if [[ "$watch_version" == "$version" && "$watch_build_number" == "$build_number" ]]; then
  pass "Watch version/build matches iPhone: $watch_version ($watch_build_number)"
else
  fail "Watch version/build (${watch_version:-unknown}, ${watch_build_number:-unknown}) does not match iPhone $version ($build_number)"
fi

identity_output="$(security find-identity -v -p codesigning 2>/dev/null || true)"
development_count="$(print -r -- "$identity_output" | awk '/"Apple Development:/ { count++ } END { print count + 0 }')"
distribution_count="$(print -r -- "$identity_output" | awk '/"Apple Distribution:/ { count++ } END { print count + 0 }')"

if [[ "$development_count" -gt 0 ]]; then
  pass "$development_count Apple Development identity/identities available"
else
  fail "No Apple Development identity is available in the login keychain"
fi

if [[ "$distribution_count" -gt 0 ]]; then
  pass "$distribution_count Apple Distribution identity/identities available"
else
  fail "No Apple Distribution identity is available; Personal Teams cannot upload to TestFlight"
fi

if [[ -d "$archive_path" ]]; then
  archive_bundle_id="$(/usr/libexec/PlistBuddy -c 'Print :ApplicationProperties:CFBundleIdentifier' "$archive_path/Info.plist" 2>/dev/null || true)"
  archive_version="$(/usr/libexec/PlistBuddy -c 'Print :ApplicationProperties:CFBundleShortVersionString' "$archive_path/Info.plist" 2>/dev/null || true)"
  archive_build="$(/usr/libexec/PlistBuddy -c 'Print :ApplicationProperties:CFBundleVersion' "$archive_path/Info.plist" 2>/dev/null || true)"
  archive_app="$archive_path/Products/Applications/Closer.app"
  archive_watch_app="$archive_app/Watch/Closer Watch App.app"
  if [[ -n "$archive_bundle_id" ]]; then
    pass "Archive exists: $archive_path ($archive_bundle_id)"
  else
    warn "Archive exists but has no readable application metadata"
  fi

  if [[ "$archive_version" == "$version" && "$archive_build" == "$build_number" ]]; then
    pass "Archive matches current version/build: $archive_version ($archive_build)"
  else
    warn "Archive (${archive_version:-unknown}, ${archive_build:-unknown}) does not match project $version ($build_number)"
  fi

  if [[ -d "$archive_watch_app" ]]; then
    archive_watch_version="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$archive_watch_app/Info.plist" 2>/dev/null || true)"
    archive_watch_build="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$archive_watch_app/Info.plist" 2>/dev/null || true)"
    archive_companion_id="$(/usr/libexec/PlistBuddy -c 'Print :WKCompanionAppBundleIdentifier' "$archive_watch_app/Info.plist" 2>/dev/null || true)"
    if [[ "$archive_watch_version" == "$archive_version" && "$archive_watch_build" == "$archive_build" && "$archive_companion_id" == "$bundle_id" ]]; then
      pass "Embedded Watch app matches version/build $archive_watch_version ($archive_watch_build) and companion $archive_companion_id"
    else
      fail "Embedded Watch metadata does not match the iOS archive"
    fi
  else
    fail "Archive is missing the embedded Watch app"
  fi
else
  warn "No archive found at $archive_path"
fi

required_screenshots=(
  "store/screenshots/de-DE/iphone-home.jpg"
  "store/screenshots/en-US/iphone-home.jpg"
  "store/screenshots/de-DE/ipad-home.jpg"
  "store/screenshots/en-US/ipad-home.jpg"
)

missing_screenshots=0
for screenshot in "${required_screenshots[@]}"; do
  [[ -f "$screenshot" ]] || missing_screenshots=$((missing_screenshots + 1))
done

if [[ "$missing_screenshots" -eq 0 ]]; then
  pass "All four localized iPhone/iPad screenshots exist"
else
  fail "$missing_screenshots required localized screenshot(s) missing"
fi

if plutil -lint CloserApp/de.lproj/Localizable.strings CloserApp/en.lproj/Localizable.strings >/dev/null 2>&1; then
  pass "German and English localization files are valid"
else
  fail "At least one localization file is invalid"
fi

if swift test --quiet >/dev/null 2>&1; then
  pass "CloserCore unit tests pass"
else
  fail "CloserCore unit tests failed; fix them before creating an App Store archive"
fi

if [[ -f CloserApp/PrivacyInfo.xcprivacy ]] && plutil -lint CloserApp/PrivacyInfo.xcprivacy >/dev/null 2>&1; then
  pass "Privacy manifest exists and is valid"
else
  fail "Privacy manifest is missing or invalid"
fi

print ""
if [[ "$failures" -eq 0 ]]; then
  print "READY: Local preflight passed with $warnings warning(s)."
  exit 0
fi

print "NOT READY: $failures blocking issue(s), $warnings warning(s)."
exit 1
