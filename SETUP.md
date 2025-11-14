# Spotify Hyperlink Setup Guide

## Overview
SpotifyHyperlink is a macOS menu bar app that automatically converts mentions of your currently playing Spotify song into hyperlinks while you type.

## Requirements
- macOS 13.0 or later
- Xcode 15.0 or later (for building)
- Spotify account with API access

## Building the App

### 1. Open the Project
```bash
cd /Users/kbrethower/code/buddy
open SpotifyHyperlink.xcodeproj
```

### 2. Build in Xcode
- Open the project in Xcode
- Select your development team in the project settings (if you want to run it)
- Build the project: Product → Build (⌘B)
- Run the app: Product → Run (⌘R)

### 3. Grant Permissions
When you first launch the app, you'll see a permission alert:

**Important Steps (must follow in order):**
1. Click "Open Settings" in the alert
2. System Settings will open to Privacy & Security → Accessibility
3. Click the lock icon and authenticate
4. Click the "+" button and add SpotifyHyperlink
5. Ensure the checkbox next to SpotifyHyperlink is **ENABLED**
6. Return to the app and click "Quit App" in the alert
7. Relaunch SpotifyHyperlink
8. The app should now work without showing the permission alert

**If you keep getting asked for permissions:**
- Run `./fix_permissions.sh` for diagnostic help
- Make sure to QUIT and RELAUNCH after granting permission
- The permission only takes effect after a complete restart

## Getting Your Spotify API Token

### Option 1: Quick Testing (Temporary Token - 1 hour)
1. Go to https://developer.spotify.com/console/get-users-currently-playing-track/
2. Click "Get Token"
3. Select the required scopes: `user-read-currently-playing` and `user-read-playback-state`
4. Click "Request Token"
5. Copy the token and paste it into the app's settings

### Option 2: Full OAuth Implementation (Recommended for Production)
For a production app, you would implement full OAuth flow:
1. Create a Spotify App at https://developer.spotify.com/dashboard
2. Get your Client ID and Client Secret
3. Implement OAuth 2.0 Authorization Code Flow
4. This current implementation uses a simpler token-based approach for quick setup

## Using the App

### First Time Setup
1. Launch SpotifyHyperlink
2. The menu bar icon (music note) will appear
3. Click the icon → Settings
4. Paste your Spotify API token
5. Click "Save Token"

### Daily Usage
1. Start playing a song on Spotify
2. Type naturally in any app
3. When you mention:
   - The song title (e.g., "Blinding Lights")
   - The artist name (e.g., "The Weeknd")
   - Natural references (e.g., "this song", "this track")
4. The app will automatically convert it to a hyperlink after you type a space or punctuation

### Hyperlink Formats
The app automatically detects which app you're using and formats accordingly:
- **Slack/Discord**: `<url|text>`
- **Markdown apps**: `[text](url)`
- **Other apps**: `[text](url)` (default)

### Menu Bar Controls
- **Current Track**: Shows what's currently playing
- **Enabled**: Toggle monitoring on/off
- **Insert Link (⌘⇧L)**: Manually insert current song link
- **Settings**: Configure token and sensitivity
- **Quit**: Exit the app

### Settings
- **Match Sensitivity**:
  - Exact: Only matches complete song title or artist name
  - Medium (default): Matches titles, artists, and natural references
  - Fuzzy: Also matches partial words (4+ characters)

## Troubleshooting

### "No track playing" showing
- Make sure Spotify is open and a song is playing
- Check that your API token is valid
- The app polls Spotify every 30 seconds, so wait a moment after changing songs

### Hyperlinks not appearing
- Verify Accessibility permissions are granted
- Check that the app is "Enabled" in the menu bar
- Make sure you're typing supported phrases (song title, artist, "this song", etc.)

### Token expired
- The quick testing tokens expire after 1 hour
- Go to Settings → Clear Token → Get a new token → Save Token

## Technical Details

### Architecture
- **AppDelegate**: Main app coordinator
- **MenuBarController**: Manages menu bar UI
- **SpotifyClient**: Handles Spotify API communication
- **KeyboardMonitor**: Monitors global typing using CGEventTap
- **TextMatcher**: Detects song references in typed text
- **TextReplacer**: Replaces text with hyperlinks
- **SettingsWindow**: Configuration UI

### Security
- API tokens are stored securely in macOS Keychain
- No data is sent anywhere except Spotify API
- All processing happens locally on your machine

### Permissions Explained
- **Accessibility**: Required to monitor keyboard events system-wide and simulate text replacement
- **Network**: Required to communicate with Spotify API

## Known Limitations
- Token from Spotify Console expires after 1 hour (for quick testing)
- Text replacement works best in native macOS text fields
- Some apps with custom text editors may not support automatic replacement
- Fuzzy matching may occasionally have false positives

## Future Enhancements
- Full OAuth flow for permanent authentication
- Excluded apps list
- Custom keyboard shortcut configuration
- Support for more chat/messaging app formats
- Better handling of special text editors

## Uninstalling
1. Quit the app from the menu bar
2. Drag SpotifyHyperlink.app to Trash
3. Remove from Accessibility permissions in System Preferences
4. Optional: Clear keychain entry for "com.spotifyhyperlink.token"

## Support
For issues or questions, check the GitHub repository or create an issue.

