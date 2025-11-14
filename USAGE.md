# SpotifyHyperlink - Usage Guide

## Quick Start

### 1. Build the App

```bash
cd /Users/kbrethower/code/buddy
xcodebuild -project SpotifyHyperlink.xcodeproj -scheme SpotifyHyperlink -configuration Release build
```

Or use the provided script:

```bash
./build.sh
```

### 2. Run the App

The built app will be at:
```
/Users/kbrethower/Library/Developer/Xcode/DerivedData/SpotifyHyperlink-.../Build/Products/Release/SpotifyHyperlink.app
```

Or from the local build directory:
```
./build/Build/Products/Release/SpotifyHyperlink.app
```

Double-click to launch. The app will appear in your menu bar with a music note icon (♫).

### 3. Configure Spotify API

First time setup:

1. Click the music note icon in the menu bar
2. Select "Settings..."
3. Create a Spotify app at: https://developer.spotify.com/dashboard
4. Set redirect URI to: `http://127.0.0.1:8888/callback`
5. Copy your Client ID and Client Secret
6. Paste them into the Settings window
7. Click "Login" - your browser will open for OAuth authorization
8. Authorize the app

### 4. Use the App

Once configured:

1. Play a song in Spotify
2. Press **⌘⇧L** (Command + Shift + L) anywhere
3. The current track will be inserted as a markdown link:
   ```
   [Song Name - Artist Name](https://open.spotify.com/track/...)
   ```

### Menu Bar Options

Click the menu bar icon to access:

- **Current Track** - Shows what's playing
- **Enabled/Disabled** - Toggle the app on/off
- **Insert Link (⌘⇧L)** - Manual hotkey option
- **Settings...** - Configure Spotify credentials
- **Quit** - Exit the app

### Features

- ✅ Works in any text field (Messages, Slack, email, etc.)
- ✅ Polls Spotify every 30 seconds for current track
- ✅ Inserts markdown-formatted links
- ✅ No invasive permissions required
- ✅ Tokens stored securely in Keychain
- ✅ Auto-refreshes expired tokens

### Troubleshooting

**App doesn't insert link:**
- Make sure a song is playing in Spotify
- Check that the app is "Enabled" in the menu
- Verify you're logged in (check Settings)

**OAuth fails:**
- Double-check your Client ID and Secret
- Verify redirect URI is exactly: `http://127.0.0.1:8888/callback`
- Try logging out and logging in again

**No song detected:**
- Wait up to 30 seconds for the app to poll Spotify
- Make sure Spotify is actually playing (not paused)
- Check your Spotify API app has the correct scopes enabled

### Technical Details

- Uses Carbon API for global hotkey registration (⌘⇧L)
- Stores OAuth tokens securely in macOS Keychain
- Polls Spotify Web API every 30 seconds
- Simulates ⌘V to paste the link after copying to clipboard
- Runs as LSUIElement (no Dock icon, menu bar only)

### No Permissions Required

Unlike the previous version, this app:
- ❌ Does NOT need Accessibility permissions
- ❌ Does NOT need Input Monitoring permissions
- ❌ Does NOT monitor your typing
- ✅ Only needs Spotify OAuth (one-time)

The app now uses standard macOS hotkey APIs which don't require special permissions.

