#!/usr/bin/env bash
# Installs the built app on an iPhone simulator and screenshots each screen.
# Usage: scripts/screenshots.sh <path to Wardrobe.app> <output folder>
set -euo pipefail

APP_PATH="$1"
OUT_DIR="$2"
BUNDLE_ID="com.heysanjeysan.wardrobe"
mkdir -p "$OUT_DIR"

# Pick an iPhone on the newest iOS runtime (prefers a "Pro", not "Max").
UDID=$(xcrun simctl list devices available -j | python3 -c '
import json, sys
devices = json.load(sys.stdin)["devices"]
runtimes = sorted((k for k in devices if "iOS" in k), reverse=True)
for runtime in runtimes:
    phones = [d for d in devices[runtime] if d["name"].startswith("iPhone")]
    pros = [d for d in phones if "Pro" in d["name"] and "Max" not in d["name"]]
    pick = (pros or phones)
    if pick:
        print(pick[0]["udid"]); break
')
if [ -z "$UDID" ]; then
  echo "No iPhone simulator found" >&2
  xcrun simctl list devices available
  exit 1
fi
echo "Using simulator $UDID"
xcrun simctl list devices | grep "$UDID" || true

xcrun simctl boot "$UDID" || true
xcrun simctl bootstatus "$UDID" -b
xcrun simctl status_bar "$UDID" override --time "9:41" --batteryState charged --batteryLevel 100 --wifiBars 3 || true
xcrun simctl install "$UDID" "$APP_PATH"

shoot() {
  local appearance="$1" screen="$2"
  xcrun simctl ui "$UDID" appearance "$appearance"
  xcrun simctl launch --terminate-running-process "$UDID" "$BUNDLE_ID" -screenshot "$screen" >/dev/null
  sleep 6
  xcrun simctl io "$UDID" screenshot "$OUT_DIR/$appearance-$screen.png"
  echo "Saved $appearance-$screen.png"
}

for screen in wardrobe item edit size add settings empty; do
  shoot light "$screen"
done
for screen in wardrobe item; do
  shoot dark "$screen"
done

xcrun simctl terminate "$UDID" "$BUNDLE_ID" || true
