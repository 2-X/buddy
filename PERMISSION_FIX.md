# Permission Loop Fix

## The Problem
You keep getting asked for Accessibility permissions even after adding the app in System Settings.

## Why This Happens
macOS only recognizes granted Accessibility permissions **after you quit and relaunch the app**. The permission check on app launch returns `false` until the app is completely restarted.

## The Solution

### Step-by-Step Fix

1. **Launch the app** (if not already running):
   ```bash
   open ./build/Build/Products/Release/SpotifyHyperlink.app
   ```

2. **When the permission alert appears:**
   - Click "Open Settings"
   - System Settings will open

3. **In System Settings:**
   - Go to Privacy & Security → Accessibility
   - Click the lock icon 🔒 and enter your password
   - If SpotifyHyperlink is already in the list, **REMOVE IT** (click the "-" button)
   - Click the "+" button
   - Navigate to: `/Users/kbrethower/code/buddy/build/Build/Products/Release/`
   - Select `SpotifyHyperlink.app` and click "Open"
   - **VERIFY** the checkbox next to SpotifyHyperlink is **ENABLED** (checked)

4. **Return to the app:**
   - The permission alert should still be showing
   - Click "Quit App" button

5. **Relaunch the app:**
   ```bash
   open ./build/Build/Products/Release/SpotifyHyperlink.app
   ```

6. **Success!**
   - The permission alert should NOT appear this time
   - The app should be working normally
   - You can proceed to add your Spotify token

## Key Changes Made

### Code Fix
The app now:
- Uses `AXIsProcessTrusted()` instead of `AXIsProcessTrustedWithOptions()` with prompt
- Shows a clearer alert with explicit instructions
- Includes a "Quit App" button to make it easy to restart
- No longer shows the confusing system dialog

### Before (Broken):
```swift
let options: NSDictionary = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true]
let accessEnabled = AXIsProcessTrustedWithOptions(options)
```

### After (Fixed):
```swift
let accessEnabled = AXIsProcessTrusted()
```

## Diagnostic Tool

If you're still having issues, run:
```bash
./fix_permissions.sh
```

This script will:
- Check if the app exists
- Show current TCC database entries
- Provide step-by-step instructions
- Optionally reset permissions (requires Terminal Full Disk Access)

## Why The Old Approach Failed

1. **Two dialogs**: System prompt + custom alert = confusion
2. **No restart guidance**: Users didn't know they needed to quit and relaunch
3. **Permission timing**: The check happened before macOS registered the grant
4. **Prompt on every launch**: Even after granting, it showed the prompt again

## Additional Troubleshooting

### Still Not Working?

1. **Check the app path is consistent:**
   ```bash
   ls -la ./build/Build/Products/Release/SpotifyHyperlink.app
   ```

2. **Verify bundle identifier:**
   ```bash
   mdls -name kMDItemCFBundleIdentifier ./build/Build/Products/Release/SpotifyHyperlink.app
   ```
   Should show: `com.spotifyhyperlink.app`

3. **Check TCC database:**
   ```bash
   sqlite3 "$HOME/Library/Application Support/com.apple.TCC/TCC.db" \
     "SELECT service, client, auth_value FROM access WHERE service='kTCCServiceAccessibility'"
   ```

4. **Kill all instances:**
   ```bash
   killall SpotifyHyperlink
   ```

5. **Clear derived data and rebuild:**
   ```bash
   ./build.sh
   ```

### Running from Xcode vs Command Line

- **Xcode**: App path changes on each build (DerivedData folder)
- **Command Line** (`./build.sh`): Consistent path in `./build/Build/Products/Release/`
- **Recommendation**: Use `./build.sh` for consistent app location

## Next Steps

Once permissions are working:
1. Add your Spotify token in Settings
2. Play a song on Spotify
3. Start typing song titles, artist names, or "this song"
4. Watch the magic happen! ✨

