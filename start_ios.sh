#!/bin/bash

set -e

DEVICE_NAME="iPhone 14"

echo "🔍 Searching for simulator: $DEVICE_NAME"

# Find device UDID
UDID=$(xcrun simctl list devices | grep "(Booted)" | awk -F '[()]' '{print $2}' | head -n 1)

if [ -z "$UDID" ]; then
  echo "❌ Simulator with name '$DEVICE_NAME' not found."
  exit 1
fi

echo "✅ Found device UDID: $UDID"

# Boot device if not already booted
BOOTED=$(xcrun simctl list devices | grep "$UDID" | grep -c "Booted")

if [ "$BOOTED" -eq 0 ]; then
  echo "🚀 Booting simulator..."
  xcrun simctl boot "$UDID"
else
  echo "✅ Simulator already booted."
fi

# Open the Simulator app
open -a Simulator

# Wait for the device to fully boot
echo "⏳ Waiting for simulator to finish booting..."
ATTEMPTS=0
while [[ "$(xcrun simctl spawn "$UDID" launchctl print system | grep -c "com.apple.springboard.services")" -eq 0 ]]; do
  sleep 2
  ((ATTEMPTS++))
  if [[ $ATTEMPTS -gt 20 ]]; then
    echo "❌ Timeout waiting for simulator to boot."
    exit 1
  fi
done

echo "🎉 Simulator '$DEVICE_NAME' is ready!"
