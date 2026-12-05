#!/usr/bin/env bash
set -euo pipefail

BUNDLE_ID="com.kyuuriq.dopamineultra"
APP="build-sim/Build/Products/Debug-iphonesimulator/DopamineUltra.app"
OUT="Screenshots"

test -d "$APP"
mkdir -p "$OUT"

DEVICE_TYPE="iPhone 16 Pro"
if ! xcrun simctl list devicetypes | grep -q "$DEVICE_TYPE"; then
  DEVICE_TYPE=$(xcrun simctl list devicetypes | grep -oE 'iPhone 1[5-9]( Pro)?' | head -1)
fi
test -n "$DEVICE_TYPE"

DEVICE_ID=$(xcrun simctl create "Dopamine Ultra Screenshots" "$DEVICE_TYPE")
trap 'xcrun simctl shutdown "$DEVICE_ID" >/dev/null 2>&1 || true; xcrun simctl delete "$DEVICE_ID" >/dev/null 2>&1 || true' EXIT

xcrun simctl boot "$DEVICE_ID"
xcrun simctl bootstatus "$DEVICE_ID" -b >/dev/null
xcrun simctl status_bar "$DEVICE_ID" override \
  --time "9:41" \
  --batteryState charged \
  --batteryLevel 100 \
  --wifiBars 3 \
  --cellularBars 4
xcrun simctl install "$DEVICE_ID" "$APP"
sleep 1

capture() {
  local name="$1"
  echo "Capturing $name"
  xcrun simctl launch --terminate-running-process "$DEVICE_ID" "$BUNDLE_ID" -duPreview "$name" >/dev/null
  sleep 2
  xcrun simctl io "$DEVICE_ID" screenshot "$OUT/$name.png" >/dev/null
}

for name in \
  launch-ru \
  package-ru \
  main-ru \
  success-ru \
  sim-ru \
  failure-en \
  settings-ru \
  environment-en \
  credits-en \
  main-en \
  main-light-en
do
  capture "$name"
done

ls -lh "$OUT"
