#!/bin/bash

set -e

echo "🎵 Building Spotify Hyperlink..."

cd "$(dirname "$0")"

xcodebuild -project SpotifyHyperlink.xcodeproj \
    -scheme SpotifyHyperlink \
    -configuration Release \
    -derivedDataPath ./build \
    clean build

echo "✅ Build complete!"
echo "📦 App location: ./build/Build/Products/Release/SpotifyHyperlink.app"
echo ""
echo "To run the app:"
echo "  open ./build/Build/Products/Release/SpotifyHyperlink.app"

