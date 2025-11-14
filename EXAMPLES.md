# SpotifyHyperlink Usage Examples

## Real-World Scenarios

### Scenario 1: Messaging a Friend
**What you're listening to:** "Bohemian Rhapsody" by Queen

**What you type:**
```
Hey! You need to hear this song, it's incredible!
```

**What gets inserted:**
```markdown
Hey! You need to hear [this song](https://open.spotify.com/track/...), it's incredible!
```

### Scenario 2: Slack Message
**What you're listening to:** "Blinding Lights" by The Weeknd

**What you type:**
```
Currently obsessed with Blinding Lights
```

**What gets inserted:**
```
Currently obsessed with <https://open.spotify.com/track/...|Blinding Lights>
```

### Scenario 3: Email to Colleague
**What you're listening to:** "Time" by Pink Floyd

**What you type:**
```
I've been focusing better with Pink Floyd playing
```

**What gets inserted:**
```markdown
I've been focusing better with [Pink Floyd](https://open.spotify.com/track/...) playing
```

### Scenario 4: Natural References
**What you're listening to:** "Stairway to Heaven" by Led Zeppelin

**What you type:**
```
this track never gets old
the song is a masterpiece
```

**What gets inserted:**
```markdown
[this track](https://open.spotify.com/track/...) never gets old
[the song](https://open.spotify.com/track/...) is a masterpiece
```

## Match Types Explained

### 1. Exact Title Match
Matches the complete song title.

**Currently Playing:** "Purple Rain"

| You Type | Matches? | Why |
|----------|----------|-----|
| "Purple Rain is amazing" | ✅ Yes | Exact title match |
| "purple rain" | ✅ Yes | Case insensitive |
| "Check out Purple Rain" | ✅ Yes | Title anywhere in text |
| "Purple" | ❌ No | Incomplete (use fuzzy mode) |

### 2. Artist Match
Matches the artist name.

**Currently Playing:** "Karma Police" by Radiohead

| You Type | Matches? | Why |
|----------|----------|-----|
| "Radiohead is brilliant" | ✅ Yes | Exact artist match |
| "Love this Radiohead song" | ✅ Yes | Artist mention |
| "radio" | ❌ No | Too short/partial |

### 3. Natural References
Matches common phrases people use to reference songs.

**Currently Playing:** Any song

| You Type | Matches? | Pattern |
|----------|----------|---------|
| "this song" | ✅ Yes | Natural reference |
| "this track" | ✅ Yes | Natural reference |
| "the song" | ✅ Yes | Natural reference |
| "the track" | ✅ Yes | Natural reference |
| "this music" | ✅ Yes | Natural reference |
| "a song" | ❌ No | Too vague |
| "song" (alone) | ❌ No | Needs article |

### 4. Fuzzy Matching (Medium/Fuzzy Mode)
Matches significant words from the title (4+ characters).

**Currently Playing:** "Bohemian Rhapsody"

| You Type | Matches? | Sensitivity | Why |
|----------|----------|-------------|-----|
| "bohemian" | ✅ Yes | Medium/Fuzzy | Word ≥4 chars |
| "rhapsody" | ✅ Yes | Medium/Fuzzy | Word ≥4 chars |
| "bohe" | ❌ No | Any | Not full word |
| "rhap" | ❌ No | Any | Not full word |

## Formatting by Application

### Detected App Formats

#### Slack
```
Input:  "loving this song"
Output: loving <https://open.spotify.com/track/abc123|this song>
```

#### Discord
```
Input:  "listening to The Beatles"
Output: listening to <https://open.spotify.com/track/abc123|The Beatles>
```

#### Markdown Editors (Obsidian, Typora, etc.)
```
Input:  "great track by Adele"
Output: great track by [Adele](https://open.spotify.com/track/abc123)
```

#### iMessage, Mail, Notes
```
Input:  "this song rocks"
Output: [this song](https://open.spotify.com/track/abc123) rocks
```

## Timing Examples

The app waits for you to complete your thought before inserting the link.

### ✅ Good Timing
```
You type: "this song is great"
         ↓ (space after "great")
App waits: 400ms
         ↓
Replaces: "this song" → "[this song](url)"
Result: "[this song](url) is great"
```

### 🔄 Multiple Matches
```
You type: "The Beatles made this song"
         ↓
First match found: "The Beatles"
App replaces: "[The Beatles](url) made this song"
         ↓
Second match: "this song" (still waiting...)
Final: "[The Beatles](url) made [this song](url)"
```

## Sensitivity Setting Examples

### Currently Playing: "Hotel California" by Eagles

#### Exact Mode
| Input | Match? |
|-------|--------|
| "Hotel California" | ✅ |
| "Eagles" | ✅ |
| "this song" | ✅ |
| "Hotel" | ❌ |
| "California" | ❌ |

#### Medium Mode (Default)
| Input | Match? |
|-------|--------|
| "Hotel California" | ✅ |
| "Eagles" | ✅ |
| "this song" | ✅ |
| "Hotel" | ✅ (fuzzy) |
| "California" | ✅ (fuzzy) |

#### Fuzzy Mode
| Input | Match? |
|-------|--------|
| "Hotel California" | ✅ |
| "Eagles" | ✅ |
| "this song" | ✅ |
| "Hotel" | ✅ |
| "California" | ✅ |
| "Cali" | ❌ (too short) |

## Edge Cases

### Special Characters in Titles
**Currently Playing:** "Don't Stop Me Now"

```
You type: "Don't Stop Me Now is epic"
Matches: ✅ Yes (handles apostrophes)
```

### Long Titles
**Currently Playing:** "Smells Like Teen Spirit"

```
You type: "teen spirit" (in fuzzy mode)
Matches: ✅ Yes (partial match of multi-word title)
```

### Featuring Artists
**Currently Playing:** "Levitating (feat. DaBaby)"

```
You type: "Levitating is fire"
Matches: ✅ Yes (matches main title, ignores (feat.))
```

## Manual Insert Examples

Sometimes you want to insert the link without typing the song name:

### Scenario: Sharing without Context
**What you're listening to:** "Wonderwall" by Oasis

**What you type:** "Check this out" + press ⌘⇧L

**Result:**
```markdown
Check this out [Wonderwall](https://open.spotify.com/track/...)
```

### Scenario: Quick Share in Chat
**What you're listening to:** "Lose Yourself" by Eminem

**Action:** Press ⌘⇧L

**Result:**
```markdown
[Lose Yourself](https://open.spotify.com/track/...)
```

## Pro Tips

### Tip 1: Let It Finish
```
❌ Don't: Type "this song" then immediately backspace
✅ Do: Type "this song is great" and let the app insert the link
```

### Tip 2: Use Natural Language
```
❌ Don't: Copy paste song names robotically
✅ Do: Write naturally: "loving this track"
```

### Tip 3: Sensitivity Settings
```
Writing code comments? Use Exact mode (fewer false positives)
Casual chatting? Use Fuzzy mode (catches more references)
```

### Tip 4: Manual Insert for Precision
```
When exact format matters: Use ⌘⇧L instead of auto-detection
```

## Common Patterns

### Sharing New Discovery
```
"Just discovered [Artist Name] and wow!"
"Have you heard [Song Title]?"
"[this song] is my new obsession"
```

### Recommending Music
```
"You'd love [Artist Name]"
"Check out [Song Title]"
"[this track] would be perfect for your playlist"
```

### Discussing Music
```
"[Song Title] has the best guitar solo"
"The production on [this song] is insane"
"[Artist Name] never disappoints"
```

## Workflow Integration

### Writing a Blog Post
```markdown
I've been listening to [Midnight City](spotify-url) while writing. 
The energy from [this track](spotify-url) helps me focus.
```

### Curating a Playlist Note
```markdown
Workout Mix Ideas:
- [Eye of the Tiger](spotify-url)
- Currently vibing to [this song](spotify-url)
- [Survivor](spotify-url) for cardio
```

### Team Standup
```slack
🎵 Currently jamming to <spotify-url|Pumped Up Kicks> 
Got the new feature done ahead of schedule!
```

## Testing the App

### Quick Test Checklist
1. ✅ Play a song with simple title: "Yesterday"
2. ✅ Type: "yesterday was great" → Should hyperlink
3. ✅ Type: "this song" → Should hyperlink
4. ✅ Press ⌘⇧L → Should insert link
5. ✅ Open Slack, type: "loving Beatles" → Check format

### Advanced Test
1. ✅ Play song with long title: "Bohemian Rhapsody"
2. ✅ Set to Fuzzy mode
3. ✅ Type: "bohemian" → Should match
4. ✅ Switch to Exact mode
5. ✅ Type: "bohemian" → Should NOT match
6. ✅ Type: "Bohemian Rhapsody" → Should match

That's everything you need to know about using SpotifyHyperlink! 🎵

