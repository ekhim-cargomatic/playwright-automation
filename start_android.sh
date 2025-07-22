#!/bin/bash

set -e

AVD_NAME="pixel_test_avd"
MAX_ATTEMPTS=24   # 24 * 5s = 2 minutes
INTERVAL=5
EMULATOR_BIN="$HOME/Library/Android/sdk/emulator/emulator"
AVD_DIR="$HOME/.android/avd/${AVD_NAME}.avd"
LOG_FILE="emulator_launch.log"

echo "📋 Starting emulator launch script..." | tee "$LOG_FILE"

# ✅ Check if emulator binary exists
if [ ! -f "$EMULATOR_BIN" ]; then
  echo "❌ Emulator binary not found at $EMULATOR_BIN" | tee -a "$LOG_FILE"
  exit 1
fi

# ✅ Check AVD architecture (must be arm64-v8a on M1/M2)
if grep -q "x86_64" "$AVD_DIR/config.ini"; then
  echo "❌ AVD $AVD_NAME uses x86_64 architecture, which is not supported on ARM Macs." | tee -a "$LOG_FILE"
  echo "💡 To fix this, follow these steps:" | tee -a "$LOG_FILE"
  echo "----------------------------------------------------------" | tee -a "$LOG_FILE"
  echo "1. Delete the incompatible AVD:" | tee -a "$LOG_FILE"
  echo "   avdmanager delete avd -n $AVD_NAME" | tee -a "$LOG_FILE"
  echo "" | tee -a "$LOG_FILE"
  echo "2. Install the ARM64 system image if not already installed:" | tee -a "$LOG_FILE"
  echo "   sdkmanager \"system-images;android-34;google_apis;arm64-v8a\"" | tee -a "$LOG_FILE"
  echo "" | tee -a "$LOG_FILE"
  echo "3. Create a new compatible AVD:" | tee -a "$LOG_FILE"
  echo "   echo \"no\" | avdmanager create avd -n $AVD_NAME -k \"system-images;android-34;google_apis;arm64-v8a\" -d pixel_5" | tee -a "$LOG_FILE"
  echo "----------------------------------------------------------" | tee -a "$LOG_FILE"
  echo "❌ Exiting emulator launch." | tee -a "$LOG_FILE"
  exit 1
fi

# ✅ Check if emulator is already connected
if adb devices | grep -w "device" > /dev/null; then
  echo "✅ Emulator already running. Skipping launch." | tee -a "$LOG_FILE"
else
  echo "📱 No device found. Launching emulator: $AVD_NAME..." | tee -a "$LOG_FILE"

  # Start emulator in background
  "$EMULATOR_BIN" -avd "$AVD_NAME" -no-snapshot -wipe-data -no-boot-anim -no-audio > /dev/null 2>&1 &

  echo "⏳ Waiting for emulator to fully boot..." | tee -a "$LOG_FILE"
  boot_completed=""
  attempt=0

  while [[ "$boot_completed" != "1" && $attempt -lt $MAX_ATTEMPTS ]]; do
    sleep $INTERVAL
    ((attempt++))
    boot_completed=$(adb shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')
    percent=$(( attempt * 100 / MAX_ATTEMPTS ))
    echo "  ⏱️ Boot check $attempt/$MAX_ATTEMPTS... ($percent%) boot_completed = $boot_completed" | tee -a "$LOG_FILE"
  done

  if [[ "$boot_completed" == "1" ]]; then
    echo "✅ Emulator $AVD_NAME booted successfully." | tee -a "$LOG_FILE"
  else
    echo "❌ Emulator failed to boot after $((MAX_ATTEMPTS * INTERVAL)) seconds." | tee -a "$LOG_FILE"
    exit 1
  fi
fi

# 🔍 Get the emulator's device ID
DEVICE_ID=$(adb devices | grep -w "device" | awk '{print $1}')
if [[ -z "$DEVICE_ID" ]]; then
  echo "❌ No device ID found even after emulator started." | tee -a "$LOG_FILE"
  exit 1
fi

echo "📱 Using emulator device ID: $DEVICE_ID" | tee -a "$LOG_FILE"

# ✍️ Write to temp file for other tools
echo "$DEVICE_ID" > emulator_device_id.txt
echo "📝 Device ID saved to emulator_device_id.txt" | tee -a "$LOG_FILE"

echo "✅ Emulator launch complete." | tee -a "$LOG_FILE"
