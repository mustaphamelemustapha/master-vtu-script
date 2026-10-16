#!/bin/sh

# Fail this script if any subcommand fails.
set -e

echo "=== MELE DATA: Xcode Cloud CI Setup for Flutter ==="

# 1. Determine Flutter project path
if [ -d "$CI_PRIMARY_REPOSITORY_PATH/mobile-core" ]; then
    PROJECT_DIR="$CI_PRIMARY_REPOSITORY_PATH/mobile-core"
elif [ -d "$CI_WORKSPACE_PATH/mobile-core" ]; then
    PROJECT_DIR="$CI_WORKSPACE_PATH/mobile-core"
else
    PROJECT_DIR="$(cd "$(dirname "$0")/../.." && pwd)"
fi

echo "Project directory: $PROJECT_DIR"
cd "$PROJECT_DIR"

# 2. Install Flutter if not already present
if ! command -v flutter >/dev/null 2>&1; then
    echo "Installing Flutter SDK (stable channel)..."
    git clone https://github.com/flutter/flutter.git --depth 1 -b stable "$HOME/flutter"
    export PATH="$PATH:$HOME/flutter/bin"
fi

echo "Flutter version:"
flutter --version

# 3. Pre-cache iOS artifacts and fetch pub packages
echo "Running flutter precache & pub get..."
flutter precache --ios
flutter pub get

# 4. Install CocoaPods dependencies
echo "Installing CocoaPods..."
if ! command -v pod >/dev/null 2>&1; then
    HOMEBREW_NO_AUTO_UPDATE=1 brew install cocoapods
fi

cd "$PROJECT_DIR/ios"
pod install

echo "=== Xcode Cloud CI Setup Complete ==="
exit 0
