#!/usr/bin/env bash
# Capture the App Store screenshot set on a 6.9" iPhone simulator.
#
# Apple requires 1320x2868 for the 6.9" iPhone display class and scales that
# source down for every smaller iPhone, so this one device covers the listing.
#
# Usage: ./tool/capture_screenshots.sh [device-name]

set -euo pipefail

DEVICE="${1:-iPhone 17 Pro Max}"
OUT_DIR="ios/fastlane/screenshots/en-US"

cd "$(dirname "$0")/.."

# integration_test ships native iOS code, and Flutter bundles plugin frameworks
# into release IPAs even when they are only dev_dependencies. So it lives here,
# added just for the capture run and removed again afterwards, rather than
# sitting in pubspec.yaml where it would leak into a shipping build.
restore_pubspec() {
  if [ -f pubspec.yaml.screenshot-bak ]; then
    mv pubspec.yaml.screenshot-bak pubspec.yaml
    rm -f pubspec.lock.screenshot-bak
    flutter pub get >/dev/null 2>&1 || true
    echo "==> Restored pubspec.yaml (integration_test removed again)"
  fi
}
trap restore_pubspec EXIT

echo "==> Temporarily adding integration_test"
cp pubspec.yaml pubspec.yaml.screenshot-bak
cp pubspec.lock pubspec.lock.screenshot-bak
python3 - <<'PY'
import re, sys

src = open('pubspec.yaml').read()

# Ignore comments — the pubspec explains why integration_test is absent.
declared = any(
    re.match(r'\s+integration_test:', line)
    for line in src.splitlines()
    if not line.lstrip().startswith('#')
)
if declared:
    sys.exit(0)

anchor = "dev_dependencies:\n  flutter_test:\n    sdk: flutter\n"
if anchor not in src:
    sys.exit('Could not find the flutter_test dev_dependency to anchor onto.')

open('pubspec.yaml', 'w').write(
    src.replace(anchor, anchor + "  integration_test:\n    sdk: flutter\n", 1)
)
PY
flutter pub get >/dev/null

echo "==> Booting simulator: $DEVICE"
UDID=$(xcrun simctl list devices available -j \
  | python3 -c "
import json,sys
name = '$DEVICE'
data = json.load(sys.stdin)['devices']
for runtime, devices in data.items():
    for d in devices:
        if d['name'] == name and d['isAvailable']:
            print(d['udid']); sys.exit(0)
sys.exit('Simulator not found: ' + name)
")

xcrun simctl boot "$UDID" 2>/dev/null || echo "    (already booted)"
xcrun simctl bootstatus "$UDID" -b >/dev/null 2>&1 || true
open -a Simulator

# Note: integration_test captures the Flutter surface only, so the iOS status
# bar does not appear in the output. That is fine for the App Store — Apple
# does not require one — and it means there is no clock or battery to normalise.

echo "==> Clearing previous screenshots"
rm -f "$OUT_DIR"/*.png
mkdir -p "$OUT_DIR"

echo "==> Driving the app and capturing"
flutter drive \
  --driver=test_driver/screenshot_driver.dart \
  --target=integration_test/app_store_screenshots_test.dart \
  -d "$UDID"

echo
echo "==> Stripping the alpha channel simctl adds (App Store Connect rejects it)"
dart run tool/flatten_screenshots.dart "$OUT_DIR"

echo
echo "==> Verifying dimensions (Apple requires exactly 1320x2868)"
fail=0
shopt -s nullglob
for f in "$OUT_DIR"/*.png; do
  dims=$(sips -g pixelWidth -g pixelHeight "$f" | awk '/pixel/{printf "%s", $2"x"} END{print ""}' | sed 's/x$//')
  alpha=$(sips -g hasAlpha "$f" | awk '/hasAlpha/{print $2}')
  status="ok"
  if [ "$dims" != "1320x2868" ]; then status="WRONG SIZE"; fail=1; fi
  if [ "$alpha" = "yes" ]; then status="$status / HAS ALPHA"; fail=1; fi
  printf "    %-24s %-12s alpha=%-4s %s\n" "$(basename "$f")" "$dims" "$alpha" "$status"
done

if [ "$fail" -ne 0 ]; then
  echo
  echo "One or more screenshots are not App Store ready. Fix before uploading."
  exit 1
fi

echo
echo "Screenshots ready in $OUT_DIR"
