#!/bin/bash

set -e

# Ensure jq is installed for JSON parsing
if ! command -v jq &> /dev/null; then
  echo "📦 Installing 'jq' for JSON parsing..."
  brew install jq
else
  echo "✅ 'jq' is already installed."
fi

# Ensure Appium is installed
if ! command -v appium &> /dev/null; then
  echo "❌ Appium is not installed. Installing globally..."
  npm install -g appium@next --location=global
  if [ $? -ne 0 ]; then
    echo "❌ Failed to install Appium. Check your Node/npm setup."
    exit 1
  fi
else
  echo "✅ Appium is already installed. Version: $(appium -v)"
fi

# Install Appium Inspector (via Homebrew Cask)
if [ ! -d "/Applications/Appium Inspector.app" ] && [ ! -d "$HOME/Applications/Appium Inspector.app" ]; then
  echo "🔍 Appium Inspector not found. Installing via Homebrew Cask..."
  brew install --cask appium-inspector
else
  echo "✅ Appium Inspector is already installed."
fi

# Check and install uiautomator2 driver
echo "🔍 Checking if 'uiautomator2' driver is installed..."
if appium driver list --installed --json | grep -q '"uiautomator2"'; then
  echo "✅ 'uiautomator2' driver is already installed."
else
  echo "⬇️ Installing 'uiautomator2' driver..."
  appium driver install uiautomator2
fi

# Check and install xcuitest driver
echo "🔍 Checking if 'xcuitest' driver is installed..."
if appium driver list --installed --json | grep -q '"xcuitest"'; then
  echo "✅ 'xcuitest' driver is already installed."
else
  echo "⬇️ Installing 'xcuitest' driver..."
  appium driver install xcuitest
fi

# Start Appium server if not already running
if lsof -i :4723 | grep LISTEN > /dev/null; then
  echo "✅ Appium server is already running on port 4723"
else
  echo "🚀 Starting Appium server on port 4723..."
  nohup appium server > appium.log 2>&1 &
  sleep 5
  echo "✅ Appium started. Logs written to appium.log"
fi

# Launch Appium Inspector
if [ -d "/Applications/Appium Inspector.app" ]; then
  echo "📦 Launching Appium Inspector..."
  open -a "Appium Inspector"
elif [ -d "$HOME/Applications/Appium Inspector.app" ]; then
  echo "📦 Launching Appium Inspector from user directory..."
  open "$HOME/Applications/Appium Inspector.app"
else
  echo "⚠️ Could not find Appium Inspector to launch."
fi

# Run behave tests if specified
if [ "$1" == "run" ]; then
  echo "▶️ Running behave with @smoke tag..."
  behave -t @smoke
fi
