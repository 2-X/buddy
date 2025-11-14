# SpotifyHyperlink Architecture

## Overview
SpotifyHyperlink is a native macOS menu bar application built with Swift that monitors global keyboard input and automatically converts mentions of the currently playing Spotify song into hyperlinks.

## System Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                         User Types                          │
└────────────────────────┬────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────┐
│                    KeyboardMonitor                          │
│  - CGEventTap monitors all keyboard events                  │
│  - Buffers last 20 characters typed                         │
│  - Fires onTextTyped callback on space/punctuation          │
└────────────────────────┬────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────┐
│                      AppDelegate                            │
│  - Receives typed text from KeyboardMonitor                 │
│  - Passes to TextMatcher for analysis                       │
│  - Coordinates all components                               │
└────────────────────────┬────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────┐
│                      TextMatcher                            │
│  - Compares typed text against current track info           │
│  - Runs multiple matching strategies:                       │
│    1. Exact title match                                     │
│    2. Artist name match                                     │
│    3. Natural reference ("this song", etc.)                 │
│    4. Fuzzy matching (partial words)                        │
│  - Returns TextMatch with matched text & type               │
└────────────────────────┬────────────────────────────────────┘
                         │ (if match found)
                         ▼
┌─────────────────────────────────────────────────────────────┐
│                      TextReplacer                           │
│  - Waits 400ms for user to finish typing                    │
│  - Simulates delete keypresses to remove matched text       │
│  - Detects frontmost application                            │
│  - Formats hyperlink based on app (Slack/Discord/Markdown)  │
│  - Types formatted hyperlink via CGEvent                    │
└─────────────────────────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────┐
│                    User Sees Result                         │
│  "this song" → "[this song](spotify-url)"                   │
└─────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────┐
│                    Parallel: Spotify Polling                │
│                                                             │
│  SpotifyClient polls every 30 seconds:                      │
│  1. GET /me/player/currently-playing                        │
│  2. Parse track name, artist, album, URL                    │
│  3. Update TextMatcher with new track info                  │
└─────────────────────────────────────────────────────────────┘
```

## Component Details

### 1. AppDelegate
**Responsibility:** Application lifecycle and component coordination

**Key Methods:**
- `applicationDidFinishLaunching()` - Initialize all components
- `startMonitoring()` - Begin keyboard monitoring and Spotify polling
- `stopMonitoring()` - Pause all monitoring
- `handleTextTyped()` - Process text from keyboard monitor
- `fetchCurrentTrack()` - Update current track from Spotify

**State:**
- `isEnabled: Bool` - Global on/off toggle
- `currentTrack: SpotifyTrack?` - Currently playing song
- `pollingTimer: Timer?` - 30-second Spotify poll timer

### 2. MenuBarController
**Responsibility:** Menu bar UI and user interaction

**Features:**
- Status item with music note icon
- Dynamic menu showing current track
- Enable/disable toggle
- Settings window launcher
- Manual insert trigger (⌘⇧L)

**UI Flow:**
```
Click Icon → Menu Opens
├── Current Track (dynamic)
├── ────────────
├── ✓ Enabled (toggle)
├── ────────────
├── Insert Link (⌘⇧L)
├── ────────────
├── Settings...
├── ────────────
└── Quit
```

### 3. SpotifyClient
**Responsibility:** Spotify API communication and authentication

**Key Methods:**
- `getCurrentlyPlaying(completion:)` - Fetch current track
- `setAccessToken()` - Store token in Keychain
- `clearToken()` - Remove token from Keychain
- `hasStoredToken()` - Check if authenticated

**API Integration:**
```
HTTP GET: https://api.spotify.com/v1/me/player/currently-playing
Headers: Authorization: Bearer {token}

Response:
{
  "item": {
    "name": "Song Name",
    "artists": [{"name": "Artist"}],
    "album": {"name": "Album"},
    "external_urls": {"spotify": "https://open.spotify.com/track/..."}
  }
}
```

**Security:**
- Tokens stored in macOS Keychain
- Service identifier: `com.spotifyhyperlink.token`
- Uses SecItemAdd/SecItemCopyMatching

### 4. KeyboardMonitor
**Responsibility:** Global keyboard event capture

**Implementation:**
- Uses `CGEventTap` with `.cgSessionEventTap`
- Monitors `.keyDown` events
- Buffers last 20 characters
- Handles backspace (keyCode 51)

**Event Flow:**
```
User types → CGEvent → handleKeyEvent()
                           ↓
                    Add to textBuffer[]
                           ↓
              Space/punctuation typed?
                           ↓
                    Call onTextTyped()
                           ↓
                    Pass buffered text
```

**Permissions Required:**
- Accessibility API access
- Checked via `AXIsProcessTrustedWithOptions()`

### 5. TextMatcher
**Responsibility:** Pattern matching and text analysis

**Match Priority:**
1. **Exact Title Match** (highest priority)
   - Full song title (case insensitive)
   - Example: "Blinding Lights" matches "blinding lights"

2. **Artist Match**
   - Full artist name (case insensitive)
   - Example: "The Weeknd" matches "the weeknd"

3. **Natural Reference**
   - Predefined phrases: "this song", "this track", "the song", etc.
   - Context-aware linking

4. **Fuzzy Match** (lowest priority, optional)
   - Significant words from title (≥4 characters)
   - Example: "Bohemian Rhapsody" matches "bohemian" or "rhapsody"

**Sensitivity Modes:**
```swift
enum MatchSensitivity {
    case exact   // Only #1 and #2
    case medium  // #1, #2, #3, and basic #4
    case fuzzy   // All, including aggressive fuzzy matching
}
```

### 6. TextReplacer
**Responsibility:** Text manipulation and hyperlink insertion

**Replacement Strategy:**
1. Delete matched text (simulate backspace)
2. Detect frontmost application
3. Format hyperlink based on app
4. Type formatted link (simulate keypresses)

**App-Specific Formatting:**
```swift
Slack/Discord: <url|text>
Markdown Apps: [text](url)
Default:       [text](url)
```

**Technical Details:**
- Uses `CGEvent(keyboardEventSource:virtualKey:keyDown:)`
- `keyboardSetUnicodeString()` for special characters
- 10ms delay between deletes, 5ms between character insertions
- Detects app via `NSWorkspace.shared.frontmostApplication`

### 7. SettingsWindow
**Responsibility:** User configuration interface

**UI Components:**
- Token input field (secure, stored in Keychain)
- Save/Clear token buttons
- Status label (token status)
- Sensitivity dropdown (Exact/Medium/Fuzzy)
- Hotkey information display

**Validation:**
- Token presence check
- Real-time status updates
- Secure display (shows "Token stored in Keychain" after save)

## Data Flow

### Startup Sequence
```
1. applicationDidFinishLaunching()
2. Initialize all components
3. Load token from Keychain
4. Check Accessibility permissions
5. If token exists:
   - Start KeyboardMonitor
   - Start Spotify polling (fetchCurrentTrack every 30s)
6. Display menu bar icon
```

### Active Monitoring Loop
```
Every 30 seconds:
    SpotifyClient.getCurrentlyPlaying()
        ↓
    Update currentTrack
        ↓
    TextMatcher.updateCurrentTrack()

Continuously:
    KeyboardMonitor captures typing
        ↓
    On space/punctuation:
        ↓
    onTextTyped(bufferedText)
        ↓
    TextMatcher.findMatch(text)
        ↓
    If match found:
        ↓
    Wait 400ms
        ↓
    TextReplacer.replaceText()
```

### Manual Insert Flow
```
User presses ⌘⇧L
    ↓
MenuBarController captures hotkey
    ↓
AppDelegate.manuallyInsertLink()
    ↓
TextReplacer.insertLink(currentTrack)
    ↓
Types: "[Song Name](spotify-url)"
```

## Threading Model

### Main Thread
- All UI operations (MenuBarController, SettingsWindow)
- AppDelegate state management
- KeyboardMonitor event callbacks

### Background Thread
- Spotify API network requests
- Completion handlers dispatched to main queue

### Event Tap Thread
- CGEventTap runs on current run loop
- Callbacks execute on main thread

## Security & Privacy

### Permissions
```xml
<key>NSAccessibilityUsageDescription</key>
Monitor typing to insert hyperlinks automatically

<key>NSAppleEventsUsageDescription</key>
Control keyboard to insert hyperlinks
```

### Sandboxing
- App Sandbox: **Disabled** (required for CGEventTap)
- Network Client: **Enabled** (Spotify API access)

### Entitlements
```xml
<key>com.apple.security.app-sandbox</key>
<false/>
<key>com.apple.security.network.client</key>
<true/>
```

### Data Storage
- **Spotify Token**: macOS Keychain (encrypted)
- **Settings**: UserDefaults (sensitivity preference)
- **No analytics**: All processing local

## Performance Considerations

### Optimization Strategies
1. **Text Buffer Limit**: Only keep last 20 characters
2. **Debouncing**: 400ms wait after match before replacing
3. **Polling Interval**: 30s for Spotify (API rate limit friendly)
4. **Match Priority**: Early exit on high-priority matches
5. **Lazy Loading**: Settings window created on demand

### Memory Footprint
- Minimal: ~10-15 MB active
- Text buffer: ~20 characters × 2 bytes = 40 bytes
- No image/media caching

### CPU Usage
- Idle: < 0.1% (event-driven)
- Typing: < 1% (match processing)
- Polling: < 0.5% every 30s (network request)

## Error Handling

### Graceful Degradation
```swift
No Token → Show setup instructions
No Spotify Track → Display "No track playing"
API Error → Continue with last known track
Permission Denied → Show alert with instructions
Network Error → Retry on next poll cycle
```

### User Feedback
- Status label in settings (token validity)
- Menu bar track display (connection status)
- System alerts (permission requests)

## Testing Strategy

### Unit Test Targets
1. TextMatcher pattern matching
2. SpotifyClient JSON parsing
3. TextReplacer format generation
4. KeyboardMonitor buffer management

### Integration Tests
1. End-to-end: Type → Match → Replace
2. App detection logic
3. Keychain read/write
4. Timer-based polling

### Manual Testing Checklist
- [ ] Build and launch
- [ ] Grant Accessibility permission
- [ ] Save Spotify token
- [ ] Play song on Spotify
- [ ] Type song title → Verify hyperlink
- [ ] Type "this song" → Verify hyperlink
- [ ] Test in Slack → Verify format
- [ ] Test ⌘⇧L hotkey
- [ ] Toggle enabled/disabled
- [ ] Change sensitivity settings

## Deployment

### Build Configuration
```bash
xcodebuild -project SpotifyHyperlink.xcodeproj \
    -scheme SpotifyHyperlink \
    -configuration Release \
    build
```

### Distribution
- Direct .app bundle distribution
- No code signing required for personal use
- For public distribution: Sign with Apple Developer ID

### System Requirements
- macOS 13.0+
- Accessibility permissions
- Active Spotify account
- Network connection

## Future Enhancements

### Planned Features
1. **Full OAuth Flow**
   - Permanent authentication
   - Automatic token refresh
   - Better user experience

2. **Excluded Apps List**
   - Per-app monitoring toggle
   - Whitelist/blacklist support

3. **Custom Keyboard Shortcuts**
   - Configurable hotkey
   - Multiple insert formats

4. **Enhanced Pattern Matching**
   - ML-based context detection
   - Album name matching
   - Playlist detection

5. **Advanced Formatting**
   - Custom link formats
   - Template system
   - Markdown variations

### Technical Debt
- Add comprehensive unit tests
- Implement proper logging system
- Add crash reporting
- Localization support

## Conclusion

SpotifyHyperlink demonstrates:
- Native macOS API integration (CGEventTap, Keychain)
- Real-time event processing
- RESTful API consumption
- User-friendly system tray design
- Security-conscious data handling

The architecture is modular, maintainable, and extensible for future enhancements.

