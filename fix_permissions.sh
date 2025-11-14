#!/bin/bash

set -e

echo "🔧 SpotifyHyperlink Permission Diagnostic Tool"
echo ""

APP_PATH="./build/Build/Products/Release/SpotifyHyperlink.app"
BUNDLE_ID="com.spotifyhyperlink.app"

if [ ! -d "$APP_PATH" ]; then
    echo "❌ App not found at $APP_PATH"
    echo "   Run ./build.sh first"
    exit 1
fi

echo "✅ App found at: $APP_PATH"
echo ""

echo "📋 Bundle Identifier: $BUNDLE_ID"
echo ""

echo "🔍 Checking current Accessibility permissions..."
echo ""

TCC_DB="$HOME/Library/Application Support/com.apple.TCC/TCC.db"

if [ -f "$TCC_DB" ]; then
    echo "Checking TCC database for existing entries..."
    sqlite3 "$TCC_DB" "SELECT service, client, auth_value, auth_reason FROM access WHERE service='kTCCServiceAccessibility' AND client LIKE '%${BUNDLE_ID}%'" 2>/dev/null || true
    echo ""
fi

echo "📝 Steps to fix permission loop:"
echo ""
echo "1. QUIT SpotifyHyperlink completely if it's running (⌘Q)"
echo "2. Open System Settings → Privacy & Security → Accessibility"
echo "3. If SpotifyHyperlink is already in the list:"
echo "   - Remove it (click the '-' button)"
echo "   - Close System Settings"
echo "4. Run the app: open \"$APP_PATH\""
echo "5. When the permission alert appears, click 'Open Settings'"
echo "6. Add SpotifyHyperlink using the '+' button"
echo "7. Ensure the checkbox is ENABLED"
echo "8. Click 'Quit App' button in the app's alert"
echo "9. Relaunch the app: open \"$APP_PATH\""
echo ""
echo "The app should now have permissions and work properly."
echo ""

echo "🚀 Optional: Reset TCC permissions for this app"
echo "   (This requires Full Disk Access for Terminal)"
echo ""
read -p "Do you want to reset permissions? (y/N): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "Attempting to reset TCC permissions..."
    tccutil reset Accessibility "$BUNDLE_ID" 2>&1 || echo "Note: You may need to grant Terminal Full Disk Access in System Settings"
    echo "✅ Reset complete. Now follow steps 1-9 above."
fi

