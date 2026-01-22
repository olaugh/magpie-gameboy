# Scrabble for Game Boy

A Scrabble implementation for the original Game Boy (DMG), using GBDK-2020.

## Requirements

- **GBDK-2020**: Auto-downloaded by `make setup`, or install from https://github.com/gbdk-2020/gbdk-2020/releases
- **RGBDS** (optional): For assembling DAWG bank data - https://rgbds.gbdev.io/
- **DAWG lexicon**: Pre-generated from NWL23 (included in `res/dawg/`)
- **Emulator**: mgba, bgb, or SameBoy recommended for testing

## Generating the DAWG

The DAWG data is pre-generated in `res/dawg/`. To regenerate from a different lexicon:

1. Use magpie's convert tool to create a DAWG-only KWG:
   ```bash
   cd ~/sources/jan14-magpie/MAGPIE
   ./bin/magpie convert text2dawg NWL23  # or CSW21, etc.
   ```

2. Copy to this project and split into banks:
   ```bash
   cp ~/sources/jan14-magpie/MAGPIE/data/lexica/NWL23.kwg data/dawg.bin
   make dawg-split
   ```

The DAWG is 538KB (137,693 nodes) split across 34 ROM banks.

## Building

1. Download pre-built GBDK (first time only):
```bash
make setup
```
This downloads GBDK 4.3.0 for your platform (~50MB).

2. Build the ROM:
```bash
make test   # Code-only ROM (without DAWG banks)
```

3. Run in emulator:
```bash
make run
```

**Alternative GBDK setup:**
- System-wide install: `brew install gbdk` or download from https://github.com/gbdk-2020/gbdk-2020/releases
- Then: `make GBDK=/path/to/gbdk test`

## Project Structure

```
├── inc/              # Header files
│   ├── scrabble.h    # Core data structures and prototypes
│   ├── dawg.h        # DAWG lexicon access with ROM banking
│   ├── graphics.h    # Display routines
│   ├── input.h       # Joypad input handling
│   └── hardware.h    # Game Boy hardware registers
├── src/              # Source files
│   ├── main.c        # Entry point and game loop
│   ├── board.c       # Board state and operations
│   ├── game.c        # Game logic, rack, bag, scoring
│   ├── dawg.c        # DAWG traversal with bank switching
│   ├── movegen.c     # Move generation (anchor-based)
│   ├── graphics.c    # Tile-based graphics
│   └── input.c       # Joypad reading
├── res/              # Resources (tiles, DAWG data)
├── tools/            # Build tools
└── Makefile
```

## Architecture

### Memory Layout

- **ROM Bank 0** ($0000-$3FFF): Code and fixed data
- **ROM Banks 1-N** ($4000-$7FFF): DAWG lexicon (~38 banks for 600KB)
- **WRAM** ($C000-$DFFF): 8KB work RAM
  - Board: 225 bytes
  - Racks: 54 bytes
  - Bag: 101 bytes
  - Move generation state: ~1KB
  - Stack and scratch: ~2KB

### DAWG Format

Each node is 32 bits:
- Bits 31-24: Letter (1-26 for A-Z)
- Bit 23: Accepts flag (word ending)
- Bit 22: Is-End flag (last sibling)
- Bits 21-0: Arc index (child pointer)

### Move Generation

Uses anchor-based left-to-right generation (Appel & Jacobson algorithm):
1. Find anchors (empty squares adjacent to tiles)
2. For each anchor, extend left then right
3. Validate moves against DAWG and cross-sets
4. Keep top N moves by score

### Display

- 160×144 screen at 4 shades
- Board: 15×15 at 6×6 pixels per tile = 90×90 pixels
- Sidebar: Scores and game info
- Bottom: Rack display

## Controls

- **D-pad**: Move cursor
- **A**: Place tile / Generate move
- **B**: Toggle direction (horizontal/vertical)
- **SELECT**: Switch between board and rack
- **START**: Pass turn / Start game

## TODO

- [ ] Add DAWG data to ROM banks
- [ ] Implement tile placement UI
- [ ] Add sound effects
- [ ] Optimize move generation for speed
- [ ] Add difficulty levels (limit search depth)
- [ ] Save game to SRAM

## License

This is a hobby project for educational purposes.
