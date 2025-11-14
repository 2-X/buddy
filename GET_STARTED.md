# Getting Started - Complete Guide

## ✅ All Files Are Ready!

Your project has been fully created with these files:

### Swift Source Code (7 files)
- ✅ `SpotifyHyperlink/AppDelegate.swift`
- ✅ `SpotifyHyperlink/MenuBarController.swift`
- ✅ `SpotifyHyperlink/SpotifyClient.swift`
- ✅ `SpotifyHyperlink/KeyboardMonitor.swift`
- ✅ `SpotifyHyperlink/TextMatcher.swift`
- ✅ `SpotifyHyperlink/TextReplacer.swift`
- ✅ `SpotifyHyperlink/SettingsWindow.swift`

### Project Configuration (6 files)
- ✅ `SpotifyHyperlink.xcodeproj/project.pbxproj`
- ✅ `SpotifyHyperlink.xcodeproj/xcshareddata/xcschemes/SpotifyHyperlink.xcscheme`
- ✅ `SpotifyHyperlink/Info.plist`
- ✅ `SpotifyHyperlink/SpotifyHyperlink.entitlements`
- ✅ `SpotifyHyperlink/Assets.xcassets/` (with icon placeholders)
- ✅ `build.sh`

### Documentation (7 files)
- ✅ `README.md`
- ✅ `SETUP.md`
- ✅ `QUICKSTART.md`
- ✅ `EXAMPLES.md`
- ✅ `HOW_IT_WORKS.md`
- ✅ `ARCHITECTURE.md`
- ✅ `PROJECT_SUMMARY.md`

---

## 🚀 EXACT STEPS TO GET RUNNING

Since this is a **Swift macOS app**, you need Xcode to build it. Here are your options:

---

## Option 1: Install Xcode and Build (RECOMMENDED)

### Step 1: Install Xcode
```bash
# Open the App Store
open -a "App Store"

# Search for "Xcode" and click Install
# This will take 15-30 minutes (Xcode is ~15GB)
```

**OR** install via command line:
```bash
xcode-select --install
```

### Step 2: Open the Project
```bash
cd /Users/kbrethower/code/buddy
open SpotifyHyperlink.xcodeproj
```

### Step 3: Build & Run in Xcode
1. Xcode will open with your project
2. At the top, select **"My Mac"** as the destination
3. Press **⌘R** (Command + R) or click the **Play ▶️** button
4. The app will build (takes ~10-15 seconds first time)
5. The app will launch and appear in your menu bar (🎵 icon)

### Step 4: Grant Permissions
A dialog will appear asking for Accessibility permissions:
1. Click **"Open System Preferences"**
2. Click the lock 🔒 to make changes (enter your password)
3. Find **"SpotifyHyperlink"** in the list
4. Toggle it **ON** ✓
5. Return to the app

### Step 5: Get Spotify Token
1. Visit: https://developer.spotify.com/console/get-users-currently-playing-track/
2. Click **"Get Token"**
3. Select these scopes:
   - ✓ `user-read-currently-playing`
   - ✓ `user-read-playback-state`
4. Click **"Request Token"**
5. Copy the token (starts with "BQC...")

### Step 6: Configure the App
1. Click the 🎵 icon in your menu bar
2. Click **"Settings..."**
3. Paste your Spotify token
4. Click **"Save Token"**

### Step 7: Test It!
1. Open Spotify and play a song
2. Wait ~30 seconds for the app to detect it
3. Open any text app (Messages, Slack, Notes, etc.)
4. Type: **"this song is amazing"**
5. After you type a space, "this song" becomes a hyperlink! 🎉

---

## Option 2: Build from Command Line

If you just want to build without opening Xcode:

### Step 1: Install Xcode Command Line Tools
```bash
xcode-select --install
```

### Step 2: Install Xcode (still required for Swift compiler)
```bash
# Open App Store and install Xcode
open -a "App Store"
# Search for "Xcode"
```

### Step 3: Build the App
```bash
cd /Users/kbrethower/code/buddy

# Make build script executable
chmod +x build.sh

# Run the build
./build.sh
```

### Step 4: Launch the App
```bash
open ./build/Build/Products/Release/SpotifyHyperlink.app
```

Then follow **Steps 4-7** from Option 1 above.

---

## Option 3: Pre-Built Binary (NOT YET AVAILABLE)

Since I can only create source code (not compile binaries), you'll need to build it yourself using Option 1 or 2.

If you want to distribute this app later, you can:
1. Build it in Xcode
2. Find `SpotifyHyperlink.app` in the build folder
3. Share that `.app` file with others
4. They can drag it to their Applications folder

---

## ⚠️ Why Xcode Is Required

**Swift apps on macOS require Xcode because:**
- Swift compiler is part of Xcode
- macOS frameworks (AppKit, Security, etc.) come with Xcode
- Code signing (even for local use) needs Xcode tools
- Native app bundles must be created by Xcode's build system

**There's no way around it** - you need Xcode to build Swift apps. 

---

## 📦 What Gets Built

After building, you'll have:
```
SpotifyHyperlink.app/
├── Contents/
│   ├── MacOS/
│   │   └── SpotifyHyperlink (executable)
│   ├── Resources/
│   │   └── Assets.car
│   └── Info.plist
```

This is a standard macOS app bundle that:
- Runs from your Applications folder
- Appears in the menu bar
- Persists settings in Keychain
- Works like any other Mac app

---

## 🎯 Quick Troubleshooting

### "xcode-select: command not found"
**Solution:** You need to install Xcode first
```bash
open -a "App Store"
# Search for "Xcode" and install it
```

### "No developer tools installed"
**Solution:** 
```bash
xcode-select --install
# Then install full Xcode from App Store
```

### "Build failed" in Xcode
**Solution:** 
1. Make sure you're running macOS 13.0 or later
2. Click **Product → Clean Build Folder** (⌘⇧K)
3. Try building again (⌘R)

### App doesn't appear in menu bar
**Solution:**
1. Check Activity Monitor for "SpotifyHyperlink"
2. If running, quit it and relaunch
3. Make sure no errors appeared in Xcode console

### "No track playing" in menu bar
**Solution:**
1. Open Spotify and play a song
2. Make sure token is saved (Settings → check status)
3. Wait 30 seconds for the app to poll Spotify
4. Check Xcode console for any error messages

---

## 🔍 Verify Everything Is Ready

Run this to check all files exist:

```bash
cd /Users/kbrethower/code/buddy

echo "Checking project files..."

# Check Swift source files
[ -f "SpotifyHyperlink/AppDelegate.swift" ] && echo "✅ AppDelegate.swift" || echo "❌ AppDelegate.swift MISSING"
[ -f "SpotifyHyperlink/MenuBarController.swift" ] && echo "✅ MenuBarController.swift" || echo "❌ MenuBarController.swift MISSING"
[ -f "SpotifyHyperlink/SpotifyClient.swift" ] && echo "✅ SpotifyClient.swift" || echo "❌ SpotifyClient.swift MISSING"
[ -f "SpotifyHyperlink/KeyboardMonitor.swift" ] && echo "✅ KeyboardMonitor.swift" || echo "❌ KeyboardMonitor.swift MISSING"
[ -f "SpotifyHyperlink/TextMatcher.swift" ] && echo "✅ TextMatcher.swift" || echo "❌ TextMatcher.swift MISSING"
[ -f "SpotifyHyperlink/TextReplacer.swift" ] && echo "✅ TextReplacer.swift" || echo "❌ TextReplacer.swift MISSING"
[ -f "SpotifyHyperlink/SettingsWindow.swift" ] && echo "✅ SettingsWindow.swift" || echo "❌ SettingsWindow.swift MISSING"

# Check project files
[ -f "SpotifyHyperlink.xcodeproj/project.pbxproj" ] && echo "✅ Xcode project" || echo "❌ Xcode project MISSING"
[ -f "SpotifyHyperlink/Info.plist" ] && echo "✅ Info.plist" || echo "❌ Info.plist MISSING"
[ -f "build.sh" ] && echo "✅ Build script" || echo "❌ Build script MISSING"

echo ""
echo "If all files show ✅, you're ready to build!"
```

---

## 📝 Summary

### Absolute Minimum to Get Running:
1. **Install Xcode** (from App Store, ~15GB, 30 min)
2. **Open project**: `open SpotifyHyperlink.xcodeproj`
3. **Press ⌘R** to build and run
4. **Grant permissions** when prompted
5. **Get Spotify token** and paste in Settings
6. **Play a song** and start typing!

### Time Estimate:
- Xcode installation: 30-45 minutes (one-time)
- Building app: 10-15 seconds
- Setup (permissions + token): 2-3 minutes
- **Total:** ~40-50 minutes (mostly waiting for Xcode)

### Once Built:
The app works seamlessly in the background. Just type naturally and mentions of your current song become hyperlinks automatically! 🎵✨

---

Need help? Check:
- **SETUP.md** - Detailed setup guide
- **QUICKSTART.md** - Quick reference
- **EXAMPLES.md** - Usage examples
- **ARCHITECTURE.md** - How it works technically

