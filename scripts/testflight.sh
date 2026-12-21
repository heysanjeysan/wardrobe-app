#!/usr/bin/env bash
# Archives a signed Release build and uploads it to App Store Connect (TestFlight).
# Needs these environment variables (GitHub secrets):
#   ASC_KEY_ID, ASC_ISSUER_ID, ASC_KEY_P8 (text of the .p8 file), APPLE_TEAM_ID
# and BUILD_NUMBER (must go up with every upload).
set -euo pipefail

for v in ASC_KEY_ID ASC_ISSUER_ID ASC_KEY_P8 APPLE_TEAM_ID; do
  if [ -z "${!v:-}" ]; then
    echo "::notice::$v isn't set, so the TestFlight upload is skipped."
    exit 0
  fi
done

KEY_PATH="$RUNNER_TEMP/AuthKey_$ASC_KEY_ID.p8"
printf '%s\n' "$ASC_KEY_P8" > "$KEY_PATH"
trap 'rm -f "$KEY_PATH"' EXIT

AUTH=(-allowProvisioningUpdates
      -authenticationKeyPath "$KEY_PATH"
      -authenticationKeyID "$ASC_KEY_ID"
      -authenticationKeyIssuerID "$ASC_ISSUER_ID")

ARCHIVE=build/Wardrobe.xcarchive
EXPORT_OPTIONS="$RUNNER_TEMP/ExportOptions.plist"

cat > "$EXPORT_OPTIONS" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>method</key><string>app-store-connect</string>
  <key>destination</key><string>upload</string>
  <key>teamID</key><string>$APPLE_TEAM_ID</string>
  <key>signingStyle</key><string>automatic</string>
  <key>manageAppVersionAndBuildNumber</key><false/>
  <key>uploadSymbols</key><true/>
</dict>
</plist>
PLIST

# The archive is built unsigned. Automatic signing would want a development
# profile here, which needs a registered device. The export step below signs
# it for the App Store with Apple's cloud-managed distribution certificate.
echo "Archiving build $BUILD_NUMBER"
xcodebuild \
  -project Wardrobe.xcodeproj \
  -scheme Wardrobe \
  -configuration Release \
  -destination 'generic/platform=iOS' \
  -archivePath "$ARCHIVE" \
  DEVELOPMENT_TEAM="$APPLE_TEAM_ID" \
  CODE_SIGNING_ALLOWED=NO \
  CURRENT_PROJECT_VERSION="$BUILD_NUMBER" \
  archive 2>&1 | tee archive.log | grep -E "error:|ARCHIVE (SUCCEEDED|FAILED)" || true
test -d "$ARCHIVE" || { grep -E "error:" -A3 archive.log | head -60; exit 1; }

echo "Uploading to App Store Connect"
xcodebuild \
  -exportArchive \
  -archivePath "$ARCHIVE" \
  -exportOptionsPlist "$EXPORT_OPTIONS" \
  -exportPath build/export \
  "${AUTH[@]}" 2>&1 | tee export.log | grep -E "error|Upload|EXPORT (SUCCEEDED|FAILED)" || true
grep -q "EXPORT SUCCEEDED" export.log || { tail -60 export.log; exit 1; }
echo "Build $BUILD_NUMBER uploaded. It shows in TestFlight after Apple finishes processing (usually 5 to 15 minutes)."
