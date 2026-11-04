#!/bin/bash

# Ensure a client name is provided
if [ -z "$1" ]; then
  echo "Usage: ./deploy.sh <client_folder_name>"
  exit 1
fi

CLIENT="$1"
CONFIG_FILE="clients/$CLIENT/config.json"

if [ ! -f "$CONFIG_FILE" ]; then
  echo "Error: Config file not found at $CONFIG_FILE"
  exit 1
fi

# Parse config.json
APP_NAME=$(grep -o '"app_name": "[^"]*' "$CONFIG_FILE" | cut -d'"' -f4)
PRIMARY_COLOR=$(grep -o '"primary_color": "[^"]*' "$CONFIG_FILE" | cut -d'"' -f4)
API_BASE_URL=$(grep -o '"api_base_url": "[^"]*' "$CONFIG_FILE" | cut -d'"' -f4)
PACKAGE_NAME=$(grep -o '"package_name": "[^"]*' "$CONFIG_FILE" | cut -d'"' -f4)

echo "Deploying client: $APP_NAME ($CLIENT) with package $PACKAGE_NAME"

# Swap Package ID dynamically using sed if PACKAGE_NAME is provided
if [ -n "$PACKAGE_NAME" ]; then
  echo "Swapping package identifiers..."
  
  # Android
  sed -i '' -e "s/applicationId = \".*\"/applicationId = \"$PACKAGE_NAME\"/" android/app/build.gradle.kts
  
  # iOS
  sed -i '' -e "s/PRODUCT_BUNDLE_IDENTIFIER = .*;/PRODUCT_BUNDLE_IDENTIFIER = $PACKAGE_NAME;/" ios/Runner.xcodeproj/project.pbxproj
fi

# Swap launcher icon if it exists
if [ -f "clients/$CLIENT/logo.png" ]; then
  echo "Swapping launcher icon..."
  # Depending on your flutter setup, you might use flutter_launcher_icons here
  # For now, just overriding a common placeholder if set up manually:
  # cp "clients/$CLIENT/logo.png" "assets/app_icon.png"
fi

# Swap google-services.json if client provides one
if [ -f "clients/$CLIENT/google-services.json" ]; then
  echo "Applying custom google-services.json for Firebase..."
  cp "clients/$CLIENT/google-services.json" "android/app/google-services.json"
fi


# Run flutter build
echo "Running flutter build appbundle..."
flutter build appbundle --release \
  --dart-define=APP_NAME="$APP_NAME" \
  --dart-define=PRIMARY_COLOR="$PRIMARY_COLOR" \
  --dart-define=AXISVTU_API_BASE="$API_BASE_URL"

# Restore package identifiers & google-services
echo "Restoring git tree for package identifiers..."
git checkout android/app/build.gradle.kts 2>/dev/null || true
git checkout android/app/google-services.json 2>/dev/null || true
git checkout ios/Runner.xcodeproj/project.pbxproj 2>/dev/null || true

echo "Deployment complete for $APP_NAME."
