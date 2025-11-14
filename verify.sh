#!/bin/bash

echo "=========================================="
echo "SpotifyHyperlink - Project Verification"
echo "=========================================="
echo ""

all_good=true

check_file() {
    if [ -f "$1" ]; then
        echo "✅ $1"
    else
        echo "❌ $1 MISSING"
        all_good=false
    fi
}

echo "SWIFT SOURCE FILES:"
check_file "SpotifyHyperlink/AppDelegate.swift"
check_file "SpotifyHyperlink/MenuBarController.swift"
check_file "SpotifyHyperlink/SpotifyClient.swift"
check_file "SpotifyHyperlink/KeyboardMonitor.swift"
check_file "SpotifyHyperlink/TextMatcher.swift"
check_file "SpotifyHyperlink/TextReplacer.swift"
check_file "SpotifyHyperlink/SettingsWindow.swift"

echo ""
echo "PROJECT CONFIGURATION:"
check_file "SpotifyHyperlink.xcodeproj/project.pbxproj"
check_file "SpotifyHyperlink.xcodeproj/xcshareddata/xcschemes/SpotifyHyperlink.xcscheme"
check_file "SpotifyHyperlink/Info.plist"
check_file "SpotifyHyperlink/SpotifyHyperlink.entitlements"
check_file "SpotifyHyperlink/Assets.xcassets/Contents.json"
check_file "build.sh"

echo ""
echo "DOCUMENTATION:"
check_file "README.md"
check_file "SETUP.md"
check_file "QUICKSTART.md"
check_file "EXAMPLES.md"
check_file "HOW_IT_WORKS.md"
check_file "ARCHITECTURE.md"
check_file "PROJECT_SUMMARY.md"
check_file "GET_STARTED.md"

echo ""
echo "=========================================="
if [ "$all_good" = true ]; then
    echo "✅ ALL FILES PRESENT!"
    echo "=========================================="
    echo ""
    echo "You're ready to build! Next steps:"
    echo ""
    echo "1. Install Xcode from App Store"
    echo "2. Run: open SpotifyHyperlink.xcodeproj"
    echo "3. Press ⌘R to build and run"
    echo ""
    echo "See GET_STARTED.md for detailed instructions!"
else
    echo "❌ SOME FILES ARE MISSING"
    echo "=========================================="
    echo "Please check the output above."
fi
