#!/bin/bash

set -e  # Stop on error

echo "📦 Installing global tools..."

# Install Homebrew
if ! command -v brew &> /dev/null; then
  echo "📥 Installing Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

# Install Node.js and npm
if ! command -v node &> /dev/null; then
  echo "📥 Installing Node.js..."
  brew install node
fi

# Install Appium
if ! command -v appium &> /dev/null; then
  echo "📥 Installing Appium globally..."
  npm install -g appium
else
  echo "✅ Appium already installed."
fi

# Install Android platform tools
if ! command -v adb &> /dev/null; then
  echo "📥 Installing Android Platform Tools..."
  brew install --cask android-platform-tools
else
  echo "✅ Android Platform Tools already installed."
fi

# Define SDK root
ANDROID_SDK_ROOT="$HOME/Library/Android/sdk"
CMDLINE_DIR="$ANDROID_SDK_ROOT/cmdline-tools/latest"

# Download Android Command Line Tools if missing
if [ ! -d "$CMDLINE_DIR" ]; then
  echo "📥 Downloading Android Command Line Tools..."
  mkdir -p "$ANDROID_SDK_ROOT/cmdline-tools"
  cd "$ANDROID_SDK_ROOT/cmdline-tools"
  curl -O https://dl.google.com/android/repository/commandlinetools-mac-11076708_latest.zip
  unzip -q commandlinetools-mac-11076708_latest.zip
  mv cmdline-tools latest
else
  echo "✅ Android Command Line Tools already installed."
fi

# Find sdkmanager path
SDKMANAGER=$(find "$ANDROID_SDK_ROOT" -name sdkmanager | head -n 1)

if [ ! -x "$SDKMANAGER" ]; then
  echo "❌ sdkmanager not found or not executable."
  exit 1
fi

# Set environment variables
export ANDROID_HOME="$ANDROID_SDK_ROOT"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export PATH="$(dirname "$SDKMANAGER"):$ANDROID_HOME/emulator:$ANDROID_HOME/platform-tools:$PATH"

# Persist env variables to .zshrc
ZSHRC="$HOME/.zshrc"
if [ ! -f "$ZSHRC" ]; then
  echo "📄 Creating ~/.zshrc file..."
  touch "$ZSHRC"
fi

if ! grep -q "ANDROID_HOME" "$ZSHRC"; then
  echo "🔧 Adding Android environment variables to ~/.zshrc..."
  {
    echo ''
    echo '# Android SDK setup'
    echo "export ANDROID_HOME=$ANDROID_SDK_ROOT"
    echo "export ANDROID_SDK_ROOT=\$ANDROID_HOME"
    echo "export PATH=$(dirname "$SDKMANAGER"):\$ANDROID_HOME/emulator:\$ANDROID_HOME/platform-tools:\$PATH"
  } >> "$ZSHRC"
  echo "✅ Android variables added to ~/.zshrc"
else
  echo "ℹ️ Android variables already set in ~/.zshrc"
fi

# Apply to current shell
source "$ZSHRC"

# Accept licenses
yes | "$SDKMANAGER" --licenses

# Install required packages
"$SDKMANAGER" "platform-tools" "emulator" "platforms;android-34" "build-tools;34.0.0" "system-images;android-34;google_apis;arm64-v8a"

# Create Android emulator if not exists
if ! "$ANDROID_HOME/emulator/emulator" -list-avds | grep -q "pixel_test_avd"; then
  echo "🛠️ Creating Android emulator 'pixel_test_avd'..."
  echo "no" | avdmanager create avd -n pixel_test_avd -k "system-images;android-34;google_apis;arm64-v8a" -d pixel_5
else
  echo "✅ Android emulator 'pixel_test_avd' already exists."
fi

# Start emulator in background
nohup "$ANDROID_HOME/emulator/emulator" -avd pixel_test_avd -no-snapshot -no-audio -no-boot-anim > /dev/null 2>&1 &
echo "🚀 Emulator 'pixel_test_avd' started in background."

# Check if uiautomator2 driver is installed
DRIVER_INSTALLED=$(appium driver list --installed --json | grep -q '"uiautomator2"' && echo "yes" || echo "no")

if [ "$DRIVER_INSTALLED" = "no" ]; then
  echo "📥 Installing Appium Android driver (uiautomator2)..."
  appium driver install uiautomator2
else
  echo "✅ Appium uiautomator2 driver already installed."
fi

# iOS Prerequisites
echo "📦 Installing iOS prerequisites..."

if ! command -v xcode-select &> /dev/null; then
  echo "❌ Xcode tools not found. Please install Xcode from the App Store."
  exit 1
fi

XCODE_PATH=$(xcode-select -p 2>/dev/null || echo "")
if [[ ! "$XCODE_PATH" == "/Applications/Xcode.app/Contents/Developer" ]]; then
  if [ -d "/Applications/Xcode.app" ]; then
    echo "🔧 Fixing xcode-select path..."
    sudo xcode-select --switch /Applications/Xcode.app
  else
    echo "❌ Xcode not installed at /Applications/Xcode.app. Please install from the App Store."
    exit 1
  fi
fi

# Accept Xcode license
sudo xcodebuild -license accept || echo "⚠️ Could not auto-accept Xcode license"

# Install CocoaPods using rbenv and latest Ruby
if ! command -v rbenv &> /dev/null; then
  echo "📥 Installing rbenv and ruby-build..."
  brew install rbenv ruby-build
fi

# Initialize rbenv in shell
if ! grep -q 'rbenv init' "$ZSHRC"; then
  echo 'eval "$(rbenv init - zsh)"' >> "$ZSHRC"
  source "$ZSHRC"
else
  echo "✅ rbenv already initialized in ~/.zshrc"
fi

# Install Ruby 3.2.2 if not already installed
if ! rbenv versions | grep -q "3.2.2"; then
  echo "📥 Installing Ruby 3.2.2..."
  rbenv install 3.2.2
else
  echo "✅ Ruby 3.2.2 already installed."
fi

# Set Ruby 3.2.2 as global default
rbenv global 3.2.2
eval "$(rbenv init -)"

# Install CocoaPods
if ! gem list -i cocoapods > /dev/null; then
  echo "📥 Installing CocoaPods with Ruby 3.2.2..."
  gem install cocoapods
  rbenv rehash
else
  echo "✅ CocoaPods already installed."
fi

echo ""
echo "🎉 Mobile test environment setup complete!"
echo "💡 Android env vars are now active. Restart terminal or run: source ~/.zshrc"
echo "💻 You can launch the emulator manually with:"
echo "  \$ANDROID_HOME/emulator/emulator -avd pixel_test_avd"
