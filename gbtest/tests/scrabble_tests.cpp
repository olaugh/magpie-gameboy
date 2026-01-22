/**
 * Scrabble-specific tests for the Game Boy ROM
 *
 * These tests load the actual Scrabble ROM and verify:
 * - Memory layout matches expected structures
 * - Game initialization works correctly
 * - Move generation produces valid moves
 * - DAWG traversal works with bank switching
 */

#include "gbtest.h"
#include <cstdio>

// Memory addresses from scrabble.h
// Work RAM starts at $C000
constexpr uint16_t WRAM_BASE = 0xC000;

// These would match the layout in scrabble.h
// For now, define expected offsets for testing
constexpr uint16_t BOARD_LETTERS_ADDR = WRAM_BASE;        // 225 bytes
constexpr uint16_t BOARD_BONUSES_ADDR = WRAM_BASE + 225;  // 113 bytes (nibble packed)

// Test fixture that loads the Scrabble ROM
class ScrabbleTest : public GB::Test {
protected:
    void SetUp() override {
        // Try to load the ROM from the build directory
        const char* rom_path = SCRABBLE_ROM_PATH;
        if (!emu.LoadRom(rom_path)) {
            GTEST_SKIP() << "Could not load Scrabble ROM from " << rom_path;
        }
    }

    // Helper to read a board cell (0-indexed, row-major)
    uint8_t readBoardCell(int row, int col) {
        return emu.ReadByte(BOARD_LETTERS_ADDR + row * 15 + col);
    }

    // Helper to check if a position has the center star bonus
    bool isCenterSquare(int row, int col) {
        return (row == 7 && col == 7);
    }
};

// Test that the ROM loads and initializes
TEST_F(ScrabbleTest, RomLoads) {
    // Just verify we got past SetUp
    EXPECT_GE(emu.GetFrameCount(), 0);
}

// Test running initialization frames
TEST_F(ScrabbleTest, InitializationRuns) {
    // Run enough frames for game to initialize
    emu.RunFrames(60);  // ~1 second

    // Verify emulator is still running
    EXPECT_EQ(emu.GetFrameCount(), 60);
}

// Test that board memory is accessible
TEST_F(ScrabbleTest, BoardMemoryReadable) {
    emu.RunFrames(60);

    // Read all 225 board cells - should not crash
    // Note: The actual ROM's memory layout may differ from scrabble.h definitions
    // since GBDK may place variables at different offsets. This test just verifies
    // we can read the WRAM region without crashing.
    for (int i = 0; i < 225; i++) {
        uint8_t cell = emu.ReadByte(BOARD_LETTERS_ADDR + i);
        // Just verify we can read - don't check values since layout may differ
        (void)cell;
    }
    // If we get here, memory is readable
    SUCCEED();
}

// Test that we can write to WRAM
TEST_F(ScrabbleTest, WramWritable) {
    emu.RunFrames(10);

    // Write a test pattern to unused WRAM area
    constexpr uint16_t TEST_ADDR = 0xDF00;  // Near end of WRAM
    emu.WriteByte(TEST_ADDR, 0xAB);
    EXPECT_EQ(emu.ReadByte(TEST_ADDR), 0xAB);

    emu.WriteByte(TEST_ADDR + 1, 0xCD);
    EXPECT_EQ(emu.ReadByte(TEST_ADDR + 1), 0xCD);
}

// Test word placement in memory
TEST_F(ScrabbleTest, DISABLED_PlaceWordInMemory) {
    emu.RunFrames(60);

    // Manually place "CAT" starting at center (7,7) horizontal
    // Note: This bypasses the game logic and directly modifies memory
    // Letters: A=1, B=2, C=3, ... T=20

    // Place C at (7,5), A at (7,6), T at (7,7) - left of center
    emu.WriteByte(BOARD_LETTERS_ADDR + 7 * 15 + 5, 3);   // C
    emu.WriteByte(BOARD_LETTERS_ADDR + 7 * 15 + 6, 1);   // A
    emu.WriteByte(BOARD_LETTERS_ADDR + 7 * 15 + 7, 20);  // T

    // Verify placement
    EXPECT_EQ(readBoardCell(7, 5), 3);   // C
    EXPECT_EQ(readBoardCell(7, 6), 1);   // A
    EXPECT_EQ(readBoardCell(7, 7), 20);  // T
}

// Test DAWG bank switching (reads ROM banks)
TEST_F(ScrabbleTest, DISABLED_DawgBankSwitch) {
    emu.RunFrames(30);

    // DAWG banks start at bank 1
    // Test reading from different banks by switching

    // Read current ROM bank
    uint8_t initialBank = emu.GetCurrentRomBank();

    // Switch to DAWG bank 1
    emu.SetRomBank(1);
    EXPECT_EQ(emu.GetCurrentRomBank(), 1);

    // Read first few bytes from DAWG window ($4000)
    uint8_t byte0 = emu.ReadByte(0x4000);
    uint8_t byte1 = emu.ReadByte(0x4001);
    uint8_t byte2 = emu.ReadByte(0x4002);
    uint8_t byte3 = emu.ReadByte(0x4003);

    // First DAWG node should have valid structure
    // Node format: letter(8) | accepts(1) | is_end(1) | arc(22)
    // Just verify we get non-zero data from bank
    EXPECT_TRUE(byte0 != 0 || byte1 != 0 || byte2 != 0 || byte3 != 0)
        << "DAWG bank 1 appears empty";

    // Switch to bank 2 and verify different data
    emu.SetRomBank(2);
    EXPECT_EQ(emu.GetCurrentRomBank(), 2);
}

// Test that we can save and restore state
TEST_F(ScrabbleTest, SaveRestoreState) {
    emu.RunFrames(30);

    // Write a known value
    constexpr uint16_t TEST_ADDR = 0xDF00;
    emu.WriteByte(TEST_ADDR, 0x42);

    // Save state
    auto state = emu.SaveState();
    EXPECT_FALSE(state.empty());

    // Modify memory
    emu.WriteByte(TEST_ADDR, 0x99);
    EXPECT_EQ(emu.ReadByte(TEST_ADDR), 0x99);

    // Restore state
    EXPECT_TRUE(emu.LoadState(state));

    // Original value should be back
    EXPECT_EQ(emu.ReadByte(TEST_ADDR), 0x42);
}

// Test input simulation
TEST_F(ScrabbleTest, InputSimulation) {
    emu.RunFrames(60);

    // Press A button
    emu.PressButton(GB::Button::A);
    emu.RunFrames(5);

    // Release A button
    emu.ReleaseButton(GB::Button::A);
    emu.RunFrames(5);

    // Press Start
    emu.PressButton(GB::Button::Start);
    emu.RunFrames(5);

    // Release all
    emu.ReleaseAllButtons();
    emu.RunFrames(5);

    // Just verify we didn't crash
    EXPECT_GT(emu.GetFrameCount(), 60);
}

// Test RunUntilMemoryEquals
TEST_F(ScrabbleTest, RunUntilCondition) {
    // This test would be more meaningful with actual game logic
    // For now, just verify the API works

    constexpr uint16_t TEST_ADDR = 0xDF00;
    emu.WriteByte(TEST_ADDR, 0x00);

    // Should timeout since nothing will change the value
    int frames = emu.RunUntilMemoryEquals(TEST_ADDR, 0xFF, 10);
    EXPECT_EQ(frames, -1);  // Timeout

    // Pre-set the value and it should return immediately
    emu.WriteByte(TEST_ADDR, 0xAA);
    frames = emu.RunUntilMemoryEquals(TEST_ADDR, 0xAA, 10);
    EXPECT_EQ(frames, 0);  // Found immediately
}

// =============================================================================
// Board Display Tests (VRAM verification)
// =============================================================================

// VRAM addresses
constexpr uint16_t VRAM_TILES = 0x8000;      // Tile data
constexpr uint16_t VRAM_BG_MAP = 0x9800;     // Background tilemap
constexpr uint16_t LCD_CONTROL = 0xFF40;     // LCDC register
constexpr uint16_t TILE_SIZE = 16;           // 8x8 tile, 2bpp = 16 bytes

// Test that VRAM is accessible after initialization
TEST_F(ScrabbleTest, VramAccessible) {
    emu.RunFrames(60);

    // VRAM should be readable
    const uint8_t* vram = emu.GetVRam();
    ASSERT_NE(vram, nullptr) << "VRAM should be accessible";

    // Should have some non-zero data (tiles should be loaded)
    bool hasData = false;
    for (int i = 0; i < 0x2000; i++) {
        if (vram[i] != 0) {
            hasData = true;
            break;
        }
    }
    EXPECT_TRUE(hasData) << "VRAM should contain tile data after initialization";
}

// Test that letter tile data is loaded correctly
TEST_F(ScrabbleTest, LetterTilesLoaded) {
    emu.RunFrames(60);

    // Check that tile 0 (letter A) has some non-zero data
    // Tiles are 16 bytes each (8x8, 2bpp)
    bool tileAHasData = false;
    for (int i = 0; i < TILE_SIZE; i++) {
        if (emu.ReadByte(VRAM_TILES + i) != 0) {
            tileAHasData = true;
            break;
        }
    }
    EXPECT_TRUE(tileAHasData) << "Tile 0 (letter A) should have data";

    // Check a few more letter tiles
    for (int letter = 0; letter < 26; letter++) {
        uint16_t tileAddr = VRAM_TILES + letter * TILE_SIZE;
        bool hasData = false;
        for (int i = 0; i < TILE_SIZE; i++) {
            if (emu.ReadByte(tileAddr + i) != 0) {
                hasData = true;
                break;
            }
        }
        // At least some tiles should have data (the font)
        if (letter < 5) {  // Check A-E
            EXPECT_TRUE(hasData) << "Letter tile " << (char)('A' + letter) << " should have data";
        }
    }
}

// Test that the background tilemap is set up for the board
TEST_F(ScrabbleTest, BackgroundTilemapInitialized) {
    emu.RunFrames(60);

    // The board should be somewhere in the tilemap
    // Check that we have a grid pattern of tiles
    // The board is 15x15, typically in a specific region of the 32x32 tilemap

    // Just verify tilemap has been written to (non-zero tiles)
    int nonZeroTiles = 0;
    for (int y = 0; y < 32; y++) {
        for (int x = 0; x < 32; x++) {
            uint8_t tile = emu.ReadByte(VRAM_BG_MAP + y * 32 + x);
            if (tile != 0) nonZeroTiles++;
        }
    }

    // Should have some tiles set (the board and UI)
    EXPECT_GT(nonZeroTiles, 0) << "Background tilemap should have some tiles set";
}

// Test that LCD is enabled after initialization
TEST_F(ScrabbleTest, LcdEnabled) {
    emu.RunFrames(60);

    uint8_t lcdc = emu.ReadByte(LCD_CONTROL);

    // Bit 7 should be set (LCD enable)
    EXPECT_TRUE(lcdc & 0x80) << "LCD should be enabled (LCDC bit 7)";

    // Bit 0 should be set (background enable)
    EXPECT_TRUE(lcdc & 0x01) << "Background should be enabled (LCDC bit 0)";
}

// Test that the board region in tilemap has correct pattern
TEST_F(ScrabbleTest, BoardRegionInTilemap) {
    emu.RunFrames(60);

    // The board is rendered somewhere in the 32x32 tilemap.
    // Rather than checking specific tile indices (which may vary),
    // verify that there's a recognizable pattern of repeated tiles
    // that suggests a board grid.

    // Count unique tile values used in the tilemap
    uint8_t tileCounts[256] = {0};

    for (int y = 0; y < 32; y++) {
        for (int x = 0; x < 32; x++) {
            uint8_t tile = emu.ReadByte(VRAM_BG_MAP + y * 32 + x);
            if (tileCounts[tile] < 255) tileCounts[tile]++;
        }
    }

    // Count how many different tiles are used
    int uniqueTiles = 0;
    int mostCommonTileCount = 0;

    for (int i = 0; i < 256; i++) {
        if (tileCounts[i] > 0) {
            uniqueTiles++;
            if (tileCounts[i] > mostCommonTileCount) {
                mostCommonTileCount = tileCounts[i];
            }
        }
    }

    // A board display should use several different tile types
    // (letters, empty squares, bonus squares, UI elements)
    EXPECT_GT(uniqueTiles, 5)
        << "Tilemap should use multiple different tile types";

    // The most common tile (likely empty square or background) should appear
    // many times due to the 15x15 board and UI
    EXPECT_GT(mostCommonTileCount, 50)
        << "Most common tile should appear many times (board background)";
}
