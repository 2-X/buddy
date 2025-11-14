# SpotifyHyperlink Quick Start Guide

## 1️⃣ Build & Run
```bash
open SpotifyHyperlink.xcodeproj
```
Or use the build script:
```bash
./build.sh
open ./build/Build/Products/Release/SpotifyHyperlink.app
```

## 2️⃣ Grant Permissions
When prompted, allow **Accessibility** access:
- System Preferences → Privacy & Security → Accessibility
- Enable SpotifyHyperlink

## 3️⃣ Get Spotify Token
1. Visit: https://developer.spotify.com/console/get-users-currently-playing-track/
2. Click "Get Token"
3. Select scopes: `user-read-currently-playing` and `user-read-playback-state`
4. Click "Request Token"
5. Copy the token

## 4️⃣ Configure App
1. Click menu bar icon (music note)
2. Select "Settings..."
3. Paste your token
4. Click "Save Token"

## 5️⃣ Start Using!
Play a song on Spotify, then type naturally:
- **Song title**: "Blinding Lights" → auto-hyperlinked
- **Artist name**: "The Weeknd" → auto-hyperlinked
- **Natural refs**: "this song", "this track" → auto-hyperlinked

## Keyboard Shortcuts
- **⌘⇧L** - Manually insert current song link

## Match Examples

### ✅ Will Match
```
"I'm loving Blinding Lights right now"
"Have you heard The Weeknd's new album?"
"this song is amazing"
"listening to the track on repeat"
```

### ❌ Won't Match
```
"music" (too generic)
"song" (without "this" or "the")
"bli" (too short for fuzzy match)
```

## App Detection

### Slack / Discord
```
Input:  "Check out this song"
Output: <https://open.spotify.com/track/...|this song>
```

### Markdown Apps (Obsidian, Notion, etc.)
```
Input:  "Check out this song"
Output: Check out [this song](https://open.spotify.com/track/...)
```

### Other Apps
```
Input:  "Check out this song"
Output: Check out [this song](https://open.spotify.com/track/...)
```

## Settings

### Match Sensitivity
- **Exact**: Only full song/artist names
- **Medium** (default): Titles, artists, natural references
- **Fuzzy**: Also partial words (4+ chars)

## Troubleshooting

| Issue | Solution |
|-------|----------|
| No track showing | Make sure Spotify is playing, wait 30s |
| Not hyperlinking | Check Accessibility permissions granted |
| Token expired | Get new token (Console tokens last 1hr) |
| Wrong format | Check what app you're typing in |

## Menu Bar Controls
- **Current Track**: Shows now playing
- **Enabled** ✓: Toggle monitoring
- **Insert Link**: Manual link insertion
- **Settings**: Configure token & sensitivity
- **Quit**: Exit app

## Tips
1. Token expires in 1 hour (quick test mode)
2. Works best in native macOS text fields
3. Wait ~0.5s after typing for link to appear
4. Use ⌘⇧L for manual insertion anytime

## Next Steps
For production use, implement full OAuth flow instead of temporary tokens.

See **[SETUP.md](SETUP.md)** for detailed documentation.

