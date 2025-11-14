# How SpotifyHyperlink Works

## Visual Overview

```
┌────────────────────────────────────────────────────────────────┐
│  USER'S EXPERIENCE                                             │
└────────────────────────────────────────────────────────────────┘

Step 1: Launch App
┌─────────────────┐
│   Menu Bar      │
│      🎵         │  ← App icon appears
└─────────────────┘

Step 2: Play Song on Spotify
┌─────────────────────────────────┐
│  Spotify                        │
│  ♫ Playing: "Bohemian Rhapsody" │
│              by Queen           │
└─────────────────────────────────┘
           │
           │ Every 30 seconds
           ▼
┌─────────────────────────────────┐
│  SpotifyHyperlink               │
│  Fetches current track info     │
└─────────────────────────────────┘

Step 3: User Types in Any App
┌─────────────────────────────────────────┐
│  iMessage / Slack / Email / Anything    │
│                                         │
│  User types: "loving this song"         │
│                                         │
└─────────────────────────────────────────┘
           │
           │ Monitors typing
           ▼
┌─────────────────────────────────┐
│  SpotifyHyperlink               │
│  Detects: "this song"           │
│  Matches: Current track         │
└─────────────────────────────────┘
           │
           │ Waits 400ms
           ▼
┌─────────────────────────────────────────┐
│  iMessage / Slack / Email / Anything    │
│                                         │
│  Auto-replaced:                         │
│  "loving [this song](spotify-url)"      │
│                                         │
└─────────────────────────────────────────┘

Result: Natural language with embedded Spotify link! 🎉
```

## Behind the Scenes

### The Magic Flow

```
┌─────────────────────────────────────────────────────────────────┐
│                        INITIALIZATION                           │
└─────────────────────────────────────────────────────────────────┘

App Launch
    │
    ├─→ Load Spotify token from Keychain
    ├─→ Check Accessibility permissions
    ├─→ Start keyboard monitoring (CGEventTap)
    ├─→ Start Spotify polling (every 30s)
    └─→ Show menu bar icon

┌─────────────────────────────────────────────────────────────────┐
│                    CONTINUOUS MONITORING                        │
└─────────────────────────────────────────────────────────────────┘

[Thread 1: Spotify Polling]
Timer fires every 30 seconds
    │
    ├─→ HTTP GET: /me/player/currently-playing
    │      └─→ Response: { song, artist, album, url }
    │
    └─→ Update internal state
           └─→ Menu bar shows: "♫ Song Name - Artist"

[Thread 2: Keyboard Monitoring]
User types anywhere on macOS
    │
    ├─→ CGEventTap captures keypress
    ├─→ Add character to buffer [last 20 chars]
    │
    └─→ Space or punctuation typed?
           │
           └─→ YES: Analyze buffer for matches

┌─────────────────────────────────────────────────────────────────┐
│                       MATCH DETECTION                           │
└─────────────────────────────────────────────────────────────────┘

Buffer contains: "I love this song so"
Current track: "Bohemian Rhapsody" by Queen

Run matching strategies:
    │
    ├─→ [1] Exact Title Match?
    │      "bohemian rhapsody" in buffer? → NO
    │
    ├─→ [2] Artist Match?
    │      "queen" in buffer? → NO
    │
    ├─→ [3] Natural Reference?
    │      "this song" in buffer? → YES! ✓
    │      └─→ Found at position 7-16
    │
    └─→ Match found! Proceed to replacement...

┌─────────────────────────────────────────────────────────────────┐
│                      TEXT REPLACEMENT                           │
└─────────────────────────────────────────────────────────────────┘

Match: "this song" at positions 7-16
    │
    ├─→ STEP 1: Wait 400ms (let user finish typing)
    │
    ├─→ STEP 2: Delete matched text
    │      Simulate 9 backspace keypresses
    │      "I love this song so" → "I love so"
    │
    ├─→ STEP 3: Detect frontmost app
    │      NSWorkspace.frontmostApplication
    │      Result: "Slack"
    │
    ├─→ STEP 4: Format hyperlink for app
    │      Slack format: <url|text>
    │      Generated: "<https://open.spotify.com/track/123|this song>"
    │
    └─→ STEP 5: Type formatted link
           Simulate keypresses for each character
           Final: "I love <https://open.spotify.com/track/123|this song> so"
```

## Real Example: Step by Step

```
═══════════════════════════════════════════════════════════════
SETUP
═══════════════════════════════════════════════════════════════
Spotify is playing: "Yesterday" by The Beatles
SpotifyHyperlink knows: {
  name: "Yesterday",
  artist: "The Beatles", 
  url: "https://open.spotify.com/track/abc123"
}

═══════════════════════════════════════════════════════════════
USER TYPES IN IMESSAGE
═══════════════════════════════════════════════════════════════

Keystroke 1: 't'  → Buffer: [t]
Keystroke 2: 'h'  → Buffer: [t,h]
Keystroke 3: 'i'  → Buffer: [t,h,i]
Keystroke 4: 's'  → Buffer: [t,h,i,s]
Keystroke 5: ' '  → Buffer: [t,h,i,s, ]
                   ↓
             Trigger: Check for matches
             Result: No match yet (need more context)

Keystroke 6: 's'  → Buffer: [t,h,i,s, ,s]
Keystroke 7: 'o'  → Buffer: [t,h,i,s, ,s,o]
Keystroke 8: 'n'  → Buffer: [t,h,i,s, ,s,o,n]
Keystroke 9: 'g'  → Buffer: [t,h,i,s, ,s,o,n,g]
Keystroke 10: ' ' → Buffer: [t,h,i,s, ,s,o,n,g, ]
                   ↓
             Trigger: Check for matches
             Match Found: "this song"! ✓

═══════════════════════════════════════════════════════════════
TEXT REPLACEMENT BEGINS
═══════════════════════════════════════════════════════════════

Wait 400ms...
    (User might still be typing)

Time's up! Replace now:

Current text in iMessage: "this song "
                          ^^^^^^^^^
                          9 characters to delete

Delete sequence:
    Backspace → "this song" → "this son"
    Backspace → "this son" → "this so"
    Backspace → "this so" → "this s"
    Backspace → "this s" → "this "
    Backspace → "this " → "this"
    Backspace → "this" → "thi"
    Backspace → "thi" → "th"
    Backspace → "th" → "t"
    Backspace → "t" → ""

Detect app: "Messages"
    ↓
Format: Markdown (default)
    ↓
Generate: "[this song](https://open.spotify.com/track/abc123)"

Type sequence:
    '[' → '['
    't' → '[t'
    'h' → '[th'
    'i' → '[thi'
    's' → '[this'
    ' ' → '[this '
    's' → '[this s'
    'o' → '[this so'
    'n' → '[this son'
    'g' → '[this song'
    ']' → '[this song]'
    '(' → '[this song]('
    'h' → '[this song](h'
    ... (continue for full URL)
    ')' → '[this song](https://open.spotify.com/track/abc123)'

═══════════════════════════════════════════════════════════════
FINAL RESULT
═══════════════════════════════════════════════════════════════

Before: "this song "
After:  "[this song](https://open.spotify.com/track/abc123) "

User continues typing: "is amazing"
Final:  "[this song](https://open.spotify.com/track/abc123) is amazing"
```

## What Makes It Feel Natural?

### 1. Invisible Until Needed
```
✓ Menu bar icon (subtle)
✓ No windows or popups
✓ Works in background
✓ Only appears in text you type
```

### 2. Respects Your Typing Flow
```
✓ Waits for you to finish (400ms)
✓ Doesn't interrupt mid-word
✓ Preserves surrounding text
✓ Maintains cursor position
```

### 3. Smart About Context
```
✓ Detects which app you're using
✓ Formats link appropriately
✓ Knows when you mean the song
✓ Ignores generic mentions
```

### 4. Stays Out of the Way
```
✓ Toggle off anytime
✓ Adjustable sensitivity
✓ Manual insert option (⌘⇧L)
✓ Clear status indicators
```

## Summary

SpotifyHyperlink is:
- A background utility that monitors your typing
- Polls Spotify to know what you're listening to
- Detects when you mention the current song
- Automatically converts mentions to hyperlinks
- Formats links based on which app you're using
- Does all this transparently and naturally

It's like having an assistant who knows what you're listening to and automatically makes your song references clickable! 🎵✨

