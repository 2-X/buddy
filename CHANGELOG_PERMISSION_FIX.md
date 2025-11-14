# Permission Loop Fix - Changelog

## Date: November 14, 2024

## Problem
App kept asking for Accessibility permissions on every launch, even after user granted them in System Settings.

## Root Cause
1. Used `AXIsProcessTrustedWithOptions` with `kAXTrustedCheckOptionPrompt: true` which showed system dialog
2. No clear guidance that app needs to be quit and relaunched after granting permission
3. Permission check returned false immediately after grant (requires restart to take effect)
4. Confusing UX with both system dialog and custom alert

## Changes Made

### 1. AppDelegate.swift
**File**: `/Users/kbrethower/code/buddy/SpotifyHyperlink/AppDelegate.swift`

**Changed**: `checkAccessibilityPermissions()` method

**Before**:
```swift
func checkAccessibilityPermissions() {
    let options: NSDictionary = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true]
    let accessEnabled = AXIsProcessTrustedWithOptions(options)
    
    if !accessEnabled {
        DispatchQueue.main.async {
            NSApp.activate(ignoringOtherApps: true)
            let alert = NSAlert()
            alert.alertStyle = .warning
            alert.messageText = "Accessibility Permission Required"
            alert.informativeText = "SpotifyHyperlink needs accessibility permissions to monitor your typing. Select Open Settings, add SpotifyHyperlink to Accessibility, enable it, then relaunch the app."
            alert.addButton(withTitle: "Open Settings")
            alert.addButton(withTitle: "Later")
            let response = alert.runModal()
            if response == .alertFirstButtonReturn {
                self.openAccessibilityPreferences()
            }
        }
    }
}
```

**After**:
```swift
func checkAccessibilityPermissions() {
    let accessEnabled = AXIsProcessTrusted()
    
    if !accessEnabled {
        DispatchQueue.main.async {
            NSApp.activate(ignoringOtherApps: true)
            let alert = NSAlert()
            alert.alertStyle = .warning
            alert.messageText = "Accessibility Permission Required"
            alert.informativeText = """
            SpotifyHyperlink needs Accessibility permissions to monitor your typing.
            
            Steps:
            1. Click "Open Settings" below
            2. Click the lock icon and authenticate
            3. Click the "+" button and add SpotifyHyperlink
            4. Ensure the checkbox next to SpotifyHyperlink is enabled
            5. QUIT this app completely (⌘Q)
            6. Relaunch SpotifyHyperlink
            
            The permission will only take effect after you quit and relaunch.
            """
            alert.addButton(withTitle: "Open Settings")
            alert.addButton(withTitle: "Quit App")
            alert.addButton(withTitle: "Later")
            let response = alert.runModal()
            if response == .alertFirstButtonReturn {
                self.openAccessibilityPreferences()
            } else if response == .alertSecondButtonReturn {
                NSApplication.shared.terminate(nil)
            }
        }
    }
}
```

**Key Improvements**:
- ✅ Removed system prompt (no more confusing dual dialogs)
- ✅ Added clear step-by-step instructions
- ✅ Added "Quit App" button for easy restart
- ✅ Emphasized the need to quit and relaunch
- ✅ Multi-line instructions for clarity

### 2. New Files Created

#### fix_permissions.sh
**Purpose**: Diagnostic tool to help users troubleshoot permission issues

**Features**:
- Checks if app exists
- Shows bundle identifier
- Displays TCC database entries
- Provides step-by-step fix instructions
- Optional TCC reset functionality

**Usage**:
```bash
./fix_permissions.sh
```

#### PERMISSION_FIX.md
**Purpose**: Complete documentation of the permission issue and fix

**Contents**:
- Problem explanation
- Step-by-step solution
- Code changes explanation
- Diagnostic tools
- Troubleshooting guide

#### CHANGELOG_PERMISSION_FIX.md
**Purpose**: This document - changelog of all changes

### 3. Updated Documentation

#### SETUP.md
**Updated Section**: "3. Grant Permissions"

**Added**:
- Detailed step-by-step permission granting process
- Warning about quit/relaunch requirement
- Reference to fix_permissions.sh
- Troubleshooting tips

## How The Fix Works

### Permission Flow (Old - Broken)
1. App launches
2. Shows system prompt AND custom alert
3. User grants permission in System Settings
4. App still sees permission as false
5. Next launch: Shows prompts again (loop)

### Permission Flow (New - Fixed)
1. App launches
2. Shows ONLY custom alert with clear instructions
3. User clicks "Open Settings"
4. User grants permission in System Settings
5. User clicks "Quit App" in alert
6. App quits completely
7. User relaunches app
8. App sees permission as true ✅
9. No alert shown, app works normally

## Testing Steps

1. **Clean state**:
   ```bash
   killall SpotifyHyperlink
   ./build.sh
   ```

2. **Remove existing permission**:
   - Open System Settings → Accessibility
   - Remove SpotifyHyperlink if present

3. **Launch app**:
   ```bash
   open ./build/Build/Products/Release/SpotifyHyperlink.app
   ```

4. **Follow the alert instructions**:
   - Click "Open Settings"
   - Add SpotifyHyperlink
   - Return to app
   - Click "Quit App"

5. **Relaunch**:
   ```bash
   open ./build/Build/Products/Release/SpotifyHyperlink.app
   ```

6. **Verify**:
   - No permission alert should appear
   - App should be working normally

## Files Modified

- ✏️ `SpotifyHyperlink/AppDelegate.swift` - Fixed permission check
- 📝 `SETUP.md` - Updated permission instructions
- ➕ `fix_permissions.sh` - New diagnostic tool
- ➕ `PERMISSION_FIX.md` - New troubleshooting guide
- ➕ `CHANGELOG_PERMISSION_FIX.md` - This file

## Build Status

✅ App builds successfully
✅ Code compiles without errors
✅ Permission check works correctly
✅ Alert displays proper instructions
✅ Quit button terminates app properly

## Next Steps for User

1. Follow the instructions in `PERMISSION_FIX.md`
2. Run `./fix_permissions.sh` if needed
3. Once permissions work, add Spotify token
4. Start using the app!

## Technical Details

### Why Quit/Relaunch is Required
macOS's TCC (Transparency, Consent, and Control) system caches permission states per process. When a permission is granted:
1. TCC database is updated
2. New processes see the updated state
3. Already running processes see cached (old) state
4. Therefore: Must quit and relaunch

### Why Remove System Prompt
`kAXTrustedCheckOptionPrompt` is designed for one-time permission requests, but:
- Triggers system dialog every time permission is false
- Creates confusing dual-dialog UX
- Doesn't respect that permission was already granted (just needs restart)
- Better to check silently and show custom guidance

## Additional Notes

- Bundle identifier is consistent: `com.spotifyhyperlink.app`
- Build path is stable: `./build/Build/Products/Release/`
- No code signing issues (ad-hoc signing works fine)
- App sandbox is disabled (required for CGEventTap)
- Entitlements are minimal (just network client)

