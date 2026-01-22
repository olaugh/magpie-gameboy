/**
 * Test rack display, specifically blank tile rendering
 */

#include "gbtest.h"
#include <cstdio>

class RackDisplayTest : public GB::Test {
protected:
    void SetUp() override {
        if (!emu.LoadRom("out/scrabble.gb")) {
            GTEST_SKIP() << "Could not load scrabble.gb";
        }
    }
};

// Check if a region contains the ? pattern for blank tiles
// The ? pattern is:
//   .XXX.  (0x0E)
//   ....X  (0x01)
//   ..XX.  (0x06)
//   .....  (0x00)
//   ..X..  (0x04)
bool hasQuestionMark(const GB::Emulator& emu, int startX, int startY) {
    // Check for characteristic ? shape
    // Row 0: pixels at x+1, x+2, x+3 should be dark
    // Row 4: pixel at x+2 should be dark (the dot)

    int darkCount = 0;
    for (int y = startY; y < startY + 5 && y < 144; y++) {
        for (int x = startX; x < startX + 5 && x < 160; x++) {
            if (emu.GetPixel(x, y) != 0) {
                darkCount++;
            }
        }
    }

    // ? should have roughly 7-8 dark pixels in a 5x5 area
    // (3 in top row, 1 in second, 2 in third, 0 in fourth, 1 in fifth)
    return darkCount >= 6 && darkCount <= 10;
}

TEST_F(RackDisplayTest, DumpTileData) {
    // Run to title screen
    emu.RunFrames(60);

    // Press START to begin game
    emu.PressButton(GB::Button::Start);
    emu.RunFrames(10);
    emu.ReleaseButton(GB::Button::Start);
    emu.RunFrames(30);

    printf("\n=== Rack Region (row 16, y=128-143) ===\n");
    emu.DumpFramebufferRegion(0, 128, 80, 8);

    printf("\n=== Full bottom area (y=120-143) ===\n");
    emu.DumpFramebufferRegion(0, 120, 160, 24);

    // Check what's in the rack area
    printf("\nRack tile analysis:\n");
    for (int tile = 0; tile < 7; tile++) {
        int x = tile * 8;
        int y = 128;  // Row 16 * 8 = 128

        int darkPixels = 0;
        for (int dy = 0; dy < 8; dy++) {
            for (int dx = 0; dx < 8; dx++) {
                if (emu.GetPixel(x + dx, y + dy) != 0) {
                    darkPixels++;
                }
            }
        }
        printf("Tile %d at (%d,%d): %d dark pixels\n", tile, x, y, darkPixels);
    }
}

TEST_F(RackDisplayTest, CheckBlankTilePattern) {
    // Run to title screen
    emu.RunFrames(60);

    // Dump tile 26 (VRAM_TILE_BLANK) from VRAM
    // Tile data starts at 0x8000, each tile is 16 bytes
    // Tile 26 is at 0x8000 + 26*16 = 0x81A0

    printf("\n=== VRAM Tile 26 (Blank tile) data ===\n");
    uint16_t tileAddr = 0x8000 + 26 * 16;
    printf("Tile address: 0x%04X\n", tileAddr);

    for (int row = 0; row < 8; row++) {
        uint8_t lo = emu.ReadByte(tileAddr + row * 2);
        uint8_t hi = emu.ReadByte(tileAddr + row * 2 + 1);

        printf("Row %d: lo=0x%02X hi=0x%02X  ", row, lo, hi);

        // Decode 2bpp to show pattern
        for (int bit = 7; bit >= 0; bit--) {
            uint8_t color = ((lo >> bit) & 1) | (((hi >> bit) & 1) << 1);
            char c = " .#@"[color];
            printf("%c", c);
        }
        printf("\n");
    }

    // Also check what tile index is at the rack position in the tilemap
    printf("\n=== Tilemap at rack row (row 16) ===\n");
    uint16_t mapAddr = 0x9800 + 16 * 32;  // Row 16 of tilemap
    for (int col = 0; col < 10; col++) {
        uint8_t tileIdx = emu.ReadByte(mapAddr + col);
        printf("Col %d: tile %d", col, tileIdx);
        if (tileIdx == 26) printf(" (BLANK)");
        else if (tileIdx < 26) printf(" (%c)", 'A' + tileIdx);
        else if (tileIdx >= 33 && tileIdx <= 42) printf(" (%c)", '0' + tileIdx - 33);
        else if (tileIdx == 44) printf(" (SPACE)");
        printf("\n");
    }
}

TEST_F(RackDisplayTest, VerifyBlankTileHasContent) {
    // Run to title screen (need enough frames for gfx_init to complete)
    emu.RunFrames(60);

    // Check tile 26 (blank) has non-zero content
    uint16_t tileAddr = 0x8000 + 26 * 16;

    int nonZeroBytes = 0;
    for (int i = 0; i < 16; i++) {
        uint8_t b = emu.ReadByte(tileAddr + i);
        if (b != 0) nonZeroBytes++;
    }

    printf("Blank tile (26) has %d non-zero bytes out of 16\n", nonZeroBytes);

    // The ? pattern should have non-zero bytes
    EXPECT_GT(nonZeroBytes, 0) << "Blank tile should have visible content (?)";
}

TEST_F(RackDisplayTest, ForceBlankInRackAndVerify) {
    // Run to title screen
    emu.RunFrames(60);

    // Press START to begin game
    emu.PressButton(GB::Button::Start);
    emu.RunFrames(10);
    emu.ReleaseButton(GB::Button::Start);
    emu.RunFrames(30);

    // Now manually write a blank tile to the tilemap at rack position
    // Row 16 starts at 0x9800 + 17*32 = 0x9A20
    // Write tile 26 (BLANK) at position 0
    uint16_t rackMapAddr = 0x9800 + 16 * 32;

    // First check current tilemap content
    printf("\nBefore forcing blank:\n");
    for (int i = 0; i < 7; i++) {
        printf("Col %d: tile %d\n", i, emu.ReadByte(rackMapAddr + i));
    }

    // Force tile 26 (blank/?) at first position
    emu.WriteByte(rackMapAddr + 0, 26);

    // Run a frame to render
    emu.RunFrames(1);

    printf("\nAfter forcing blank tile at position 0:\n");
    for (int i = 0; i < 7; i++) {
        printf("Col %d: tile %d\n", i, emu.ReadByte(rackMapAddr + i));
    }

    printf("\n=== Rack with forced blank ===\n");
    emu.DumpFramebufferRegion(0, 128, 64, 8);

    // Check that position 0 shows the ? pattern
    // The ? should have dark pixels at specific positions
    int darkAtPos0 = 0;
    for (int y = 128; y < 144; y++) {
        for (int x = 0; x < 8; x++) {
            if (emu.GetPixel(x, y) != 0) darkAtPos0++;
        }
    }

    printf("Dark pixels in first tile position: %d\n", darkAtPos0);

    // The IBM 8x8 ? pattern should have ~16 dark pixels
    EXPECT_GE(darkAtPos0, 10) << "Blank tile (?) should have visible dark pixels";
    EXPECT_LE(darkAtPos0, 25) << "Blank tile should not be overly filled";
}

TEST_F(RackDisplayTest, AllRackPositionsHaveVisiblePixels) {
    // Run to title screen
    emu.RunFrames(60);

    // Press START to begin game
    emu.PressButton(GB::Button::Start);
    emu.RunFrames(10);
    emu.ReleaseButton(GB::Button::Start);
    emu.RunFrames(30);

    printf("\n=== Checking all 7 rack positions for visible pixels ===\n");

    bool allPositionsVisible = true;
    int rackY = 128;  // Row 16 * 8

    for (int pos = 0; pos < 7; pos++) {
        int tileX = pos * 8;

        // Count dark pixels in this 8x8 tile
        int darkPixels = 0;
        for (int y = 0; y < 8; y++) {
            for (int x = 0; x < 8; x++) {
                if (emu.GetPixel(tileX + x, rackY + y) != 0) {
                    darkPixels++;
                }
            }
        }

        // Get the tile index from tilemap
        uint16_t rackMapAddr = 0x9800 + 16 * 32;
        uint8_t tileIdx = emu.ReadByte(rackMapAddr + pos);

        printf("Position %d: tile %d, %d dark pixels", pos, tileIdx, darkPixels);

        if (darkPixels < 5) {
            printf(" - FAIL: appears empty/white!\n");
            allPositionsVisible = false;
        } else {
            // Decode the letter
            if (tileIdx < 26) {
                printf(" - OK ('%c')\n", 'A' + tileIdx);
            } else if (tileIdx == 26) {
                printf(" - OK ('?')\n");
            } else {
                printf(" - tile %d\n", tileIdx);
            }
        }
    }

    printf("\n=== Rack framebuffer ===\n");
    emu.DumpFramebufferRegion(0, 128, 64, 8);

    EXPECT_TRUE(allPositionsVisible) << "All 7 rack positions should have visible letter tiles";
}

TEST_F(RackDisplayTest, DetailedRackAnalysis) {
    // Run to title screen
    emu.RunFrames(60);

    // Press START to begin game
    emu.PressButton(GB::Button::Start);
    emu.RunFrames(10);
    emu.ReleaseButton(GB::Button::Start);
    emu.RunFrames(30);

    uint16_t rackMapAddr = 0x9800 + 16 * 32;

    printf("\n=== Detailed Rack Analysis ===\n");
    printf("Tilemap row 16 (rack):\n");

    for (int col = 0; col < 7; col++) {
        uint8_t tileIdx = emu.ReadByte(rackMapAddr + col);
        printf("  Position %d: tile %d", col, tileIdx);

        // Decode what letter this should be
        if (tileIdx < 26) {
            printf(" (letter '%c')", 'A' + tileIdx);
        } else if (tileIdx == 26) {
            printf(" (BLANK '?')");
        } else if (tileIdx == 44) {
            printf(" (SPACE - empty!)");
        } else {
            printf(" (other: %d)", tileIdx);
        }

        // Check if this tile has any dark pixels
        uint16_t tileAddr = 0x8000 + tileIdx * 16;
        int nonZeroBytes = 0;
        for (int i = 0; i < 16; i++) {
            if (emu.ReadByte(tileAddr + i) != 0) nonZeroBytes++;
        }
        printf(" - %d/16 non-zero bytes in tile data\n", nonZeroBytes);
    }

    printf("\n=== Rack framebuffer ===\n");
    emu.DumpFramebufferRegion(0, 128, 64, 8);

    // Also dump the specific tile data for any tiles with 0 non-zero bytes
    printf("\n=== Checking for empty tiles ===\n");
    for (int col = 0; col < 7; col++) {
        uint8_t tileIdx = emu.ReadByte(rackMapAddr + col);
        uint16_t tileAddr = 0x8000 + tileIdx * 16;

        int nonZeroBytes = 0;
        for (int i = 0; i < 16; i++) {
            if (emu.ReadByte(tileAddr + i) != 0) nonZeroBytes++;
        }

        if (nonZeroBytes == 0) {
            printf("WARNING: Position %d has tile %d which is ALL ZEROS (empty)!\n", col, tileIdx);
        }
    }
}

TEST_F(RackDisplayTest, VerifyQuestionMarkPattern) {
    // Run graphics init (need enough frames for gfx_init to complete)
    emu.RunFrames(60);

    // Check the actual pixel pattern of tile 26 in VRAM
    // IBM VGA 8x8 font for '?' is: {0x3C, 0x66, 0x0C, 0x18, 0x18, 0x00, 0x18, 0x00}
    // When converted to GB 2bpp with black on white, both lo and hi planes
    // get the same pattern since black = color 3 = 0b11

    uint16_t tileAddr = 0x8000 + 26 * 16;

    printf("\n=== Checking ? pattern in tile 26 (IBM 8x8 font) ===\n");

    // Expected bytes for the IBM ? pattern (black=3 on white=0)
    // Each row: lo and hi both get the same bits since color 3 = 0b11
    uint8_t expectedRows[8] = {0x3C, 0x66, 0x0C, 0x18, 0x18, 0x00, 0x18, 0x00};

    bool patternMatch = true;
    for (int row = 0; row < 8; row++) {
        uint8_t lo = emu.ReadByte(tileAddr + row * 2);
        uint8_t hi = emu.ReadByte(tileAddr + row * 2 + 1);

        printf("Row %d: lo=0x%02X hi=0x%02X (expected 0x%02X)\n",
               row, lo, hi, expectedRows[row]);

        // Both lo and hi should match for color 3 (black)
        if (lo != expectedRows[row] || hi != expectedRows[row]) {
            patternMatch = false;
        }
    }

    EXPECT_TRUE(patternMatch) << "Tile 26 should contain the IBM ? pattern";
}

TEST_F(RackDisplayTest, ForceEachLetterAndVerifyVisible) {
    // Run to get graphics initialized
    emu.RunFrames(60);
    emu.PressButton(GB::Button::Start);
    emu.RunFrames(10);
    emu.ReleaseButton(GB::Button::Start);
    emu.RunFrames(30);

    uint16_t rackMapAddr = 0x9800 + 16 * 32;
    int rackY = 128;

    printf("\n=== Testing each letter tile (0-25) in rack position 0 ===\n");

    bool allVisible = true;

    for (int tileIdx = 0; tileIdx < 27; tileIdx++) {  // 0-25 = A-Z, 26 = blank
        // Force this tile into rack position 0
        emu.WriteByte(rackMapAddr, tileIdx);
        emu.RunFrames(1);

        // Count dark pixels
        int darkPixels = 0;
        for (int y = 0; y < 8; y++) {
            for (int x = 0; x < 8; x++) {
                if (emu.GetPixel(x, rackY + y) != 0) {
                    darkPixels++;
                }
            }
        }

        char label;
        if (tileIdx < 26) {
            label = 'A' + tileIdx;
        } else {
            label = '?';
        }

        if (darkPixels < 5) {
            printf("FAIL: Tile %d ('%c') has only %d dark pixels - INVISIBLE!\n",
                   tileIdx, label, darkPixels);
            allVisible = false;

            // Dump this tile's VRAM data
            printf("  Tile VRAM data at 0x%04X:\n", 0x8000 + tileIdx * 16);
            for (int row = 0; row < 8; row++) {
                uint8_t lo = emu.ReadByte(0x8000 + tileIdx * 16 + row * 2);
                uint8_t hi = emu.ReadByte(0x8000 + tileIdx * 16 + row * 2 + 1);
                printf("    Row %d: lo=0x%02X hi=0x%02X\n", row, lo, hi);
            }
        } else {
            printf("OK: Tile %d ('%c') has %d dark pixels\n", tileIdx, label, darkPixels);
        }
    }

    EXPECT_TRUE(allVisible) << "All letter tiles should be visible when placed in tilemap";
}

TEST_F(RackDisplayTest, VerifyAllLetterTiles) {
    // Run graphics init (need enough frames for gfx_init to complete)
    emu.RunFrames(60);

    printf("\n=== Verifying all 26 letter tiles have content ===\n");

    bool allValid = true;
    for (int letter = 0; letter < 26; letter++) {
        uint16_t tileAddr = 0x8000 + letter * 16;

        int nonZeroBytes = 0;
        for (int i = 0; i < 16; i++) {
            if (emu.ReadByte(tileAddr + i) != 0) nonZeroBytes++;
        }

        if (nonZeroBytes == 0) {
            printf("ERROR: Tile %d (letter '%c') is ALL ZEROS!\n", letter, 'A' + letter);
            allValid = false;
        } else {
            printf("Tile %d ('%c'): %d/16 non-zero bytes\n", letter, 'A' + letter, nonZeroBytes);
        }
    }

    // Also check specific tiles F, G, H (indices 5, 6, 7) more closely
    printf("\n=== Detailed check of F, G, H tiles (5, 6, 7) ===\n");
    for (int tileIdx = 5; tileIdx <= 7; tileIdx++) {
        printf("Tile %d ('%c'):\n", tileIdx, 'A' + tileIdx);
        uint16_t tileAddr = 0x8000 + tileIdx * 16;
        for (int row = 0; row < 8; row++) {
            uint8_t lo = emu.ReadByte(tileAddr + row * 2);
            uint8_t hi = emu.ReadByte(tileAddr + row * 2 + 1);
            printf("  Row %d: lo=0x%02X hi=0x%02X  ", row, lo, hi);
            for (int bit = 7; bit >= 0; bit--) {
                uint8_t color = ((lo >> bit) & 1) | (((hi >> bit) & 1) << 1);
                printf("%c", " .#@"[color]);
            }
            printf("\n");
        }
    }

    EXPECT_TRUE(allValid) << "All letter tiles should have non-zero content";
}

// Test that sidebar BAG count displays correctly
TEST_F(RackDisplayTest, SidebarBagCountVisible) {
    // Run to get past title screen
    emu.RunFrames(60);
    emu.PressButton(GB::Button::Start);
    emu.RunFrames(10);
    emu.ReleaseButton(GB::Button::Start);
    emu.RunFrames(30);

    // Check the BAG row (row 7) - should have digits starting at col 16
    // Row 7 is at Y = 7 * 8 = 56
    int bagY = 56;
    
    // Check first 3 positions at col 16, 17, 18 for digits
    std::cout << "Checking BAG count tiles at row 7, cols 16-18:" << std::endl;
    
    for (int pos = 0; pos < 3; pos++) {
        int tileX = (16 + pos) * 8;
        int darkPixels = 0;
        
        for (int y = 0; y < 8; y++) {
            for (int x = 0; x < 8; x++) {
                if (emu.GetPixel(tileX + x, bagY + y) != 0) {
                    darkPixels++;
                }
            }
        }
        
        // Get tile index from VRAM map (map 0 starts at offset 0x1800 in VRAM)
        const uint8_t* vram = emu.GetVRam();
        uint8_t tileIdx = vram[0x1800 + 7 * 32 + 16 + pos];
        
        std::cout << "  Position " << pos << " (col " << (16 + pos) << "): "
                  << "tile " << (int)tileIdx << ", " << darkPixels << " dark pixels";
        
        if (tileIdx >= 33 && tileIdx <= 42) {
            std::cout << " (digit '" << (char)('0' + tileIdx - 33) << "')";
        } else if (tileIdx == 44) {
            std::cout << " (SPACE - missing digit!)";
        }
        std::cout << std::endl;
        
        // First position should have a digit (not space) if bag count >= 10
        if (pos == 0) {
            EXPECT_NE(tileIdx, 44) << "First digit of BAG count is missing (space tile)!";
        }
    }
}
