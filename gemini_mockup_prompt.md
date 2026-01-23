# Gemini Prompt: Game Boy Scrabble Mockup

Create an interactive HTML/CSS/JavaScript mockup of a **Scrabble word game for the original Nintendo Game Boy (DMG)**. This should be a beautiful, polished, professional-looking recreation that feels authentic to the Game Boy era while being visually impressive.

---

## Game Boy Hardware Constraints (MUST follow)

The original Game Boy has strict limitations that must be respected:

### Display
- **Resolution**: 160×144 pixels exactly
- **Colors**: 4 shades of greenish-gray only (authentic DMG palette):
  - Lightest: `#9bbc0f` (nearly white)
  - Light: `#8bac0f`
  - Dark: `#306230`
  - Darkest: `#0f380f` (nearly black)
- **Tile-based graphics**: All visuals built from 8×8 pixel tiles
- **No anti-aliasing**: Crisp pixel edges only

### Controls (show on-screen)
- **D-pad**: 4-directional movement
- **A Button**: Confirm/place tile
- **B Button**: Cancel/toggle direction
- **START**: Pass turn / Pause
- **SELECT**: Switch view modes

### Typography
- Letters must fit in 5×5 or 6×6 pixel areas within 8×8 tiles
- No fancy fonts - simple pixel fonts only

---

## Game Design Requirements

### The Board
- Standard 15×15 Scrabble grid
- The board takes up most of the screen (~90×90 pixels suggested)
- **Bonus squares** must be visually distinct using the 4-shade palette:
  - Double Letter Score (DL)
  - Triple Letter Score (TL)
  - Double Word Score (DW)
  - Triple Word Score (TW)
  - Center star (★) - starting position
- Placed tiles show their letter clearly
- Current cursor position highlighted

### The Rack
- 7 tiles per player
- Show in a dedicated area (bottom of screen recommended)
- Selected tile should be highlighted
- Support for blank tiles (wildcards)

### Scoreboard/Status
- Show both player scores (HUMAN vs CPU)
- Indicate whose turn it is
- Tiles remaining in bag (optional)

### Visual Polish Within Constraints
Despite the limitations, make it look **premium and professional**:
- Clean, well-organized layout
- Satisfying visual feedback for tile placement
- Clear distinction between UI elements
- Authentic "Game Boy cartridge game" aesthetic
- Consider subtle screen border resembling the DMG bezel

---

## Gameplay Features

### Human vs Computer
- Human player goes first
- Computer opponent plays after human confirms turn
- AI should appear to "think" briefly before playing

### Core Mechanics to Implement
1. **Tile placement**: Drag or cursor-select tiles from rack to board
2. **Word direction**: Toggle horizontal/vertical placement
3. **Word validation**: Visual feedback for valid/invalid words
4. **Scoring**: Calculate and display points for each play
5. **Turn flow**: Place tiles → Confirm → Score → Draw new tiles → AI turn

### Game States
1. **Title Screen**: "SCRABBLE" with "PRESS START" - nice pixel art logo
2. **Main Game**: Board + rack + scores
3. **AI Thinking**: Brief "THINKING..." indicator
4. **Game Over**: Final scores, winner announcement

---

## Interactive Mockup Requirements

### Must Be Playable
- Clicking/tapping works for tile selection and placement
- Keyboard support for D-pad (arrow keys) and buttons (Z=A, X=B, Enter=Start, Shift=Select)
- Actual word placement that follows Scrabble rules
- Working score calculation

### Simple AI Opponent
- Doesn't need to be optimal
- Can use a small built-in word list
- Should make reasonable legal moves
- Add 1-2 second "thinking" delay for authenticity

### Polish Details
- Smooth cursor movement (but snappy, not floaty)
- Tile placement animation (subtle, quick)
- Score pop-up when words are formed
- Sound effects if possible (8-bit style bleeps)

---

## Example Layout (ASCII representation)

```
┌─────────────────────────────┐
│  HUMAN: 0045   CPU: 0038    │  <- Scores
├─────────────────────────────┤
│ ┌─────────────────────────┐ │
│ │ TW    TL    TW    TL TW │ │
│ │   DW      DL   DL   DW  │ │
│ │     DW  DL  H  DL DW    │ │  <- 15×15 Board
│ │       DW  E      DW     │ │     (simplified)
│ │ TL      TL L TL     TL  │ │
│ │   DL      ★L     DL     │ │  <- Center star
│ │     DL    O   DL        │ │
│ │ TW  DW DW DW DW DW  TW  │ │
│ └─────────────────────────┘ │
├─────────────────────────────┤
│  YOUR RACK:                 │
│  [A][E][I][R][S][T][_]      │  <- 7 tiles, _ = blank
│           ▲                 │  <- Selection cursor
│  [A]PLAY  [B]DIR  SEL:VIEW  │  <- Button hints
└─────────────────────────────┘
```

---

## Deliverables

Create a **single HTML file** containing:
1. Embedded CSS for all styling (Game Boy aesthetic)
2. Embedded JavaScript for game logic
3. A playable human vs AI Scrabble game
4. Authentic Game Boy look with the 4-color palette
5. Responsive scaling (the 160×144 game area should scale up for modern screens while maintaining pixel-perfect appearance using `image-rendering: pixelated`)

---

## Inspiration Notes

Think of classic Game Boy games like:
- Tetris (clean, readable, satisfying)
- Pokémon (good UI flow, clear menus)
- Dr. Mario (puzzle game clarity)

The goal is a mockup that looks like it could have been a **premium first-party Nintendo release** - polished, professional, and fun to play, while being 100% authentic to the original Game Boy's technical capabilities.

---

## Bonus Points
- Pixel-perfect Game Boy screen bezel/frame around the game
- CRT/LCD screen effect (subtle scanlines or pixel grid)
- "Cartridge label" design shown somewhere
- Boot-up animation mimicking Game Boy startup

Make it beautiful. Make it playable. Make it feel real.
