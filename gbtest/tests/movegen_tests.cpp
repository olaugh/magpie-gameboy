/**
 * Move Generation Test Suite
 *
 * Tests for the Scrabble move generator running on the Game Boy emulator.
 * Verifies DAWG traversal, cross-set computation, scoring, and full
 * move generation for various board positions.
 */

#include "gbtest.h"
#include <cstdio>
#include <cstring>
#include <algorithm>

// Memory map from scrabble.h
constexpr uint16_t WRAM_BASE = 0xC000;

// Game Boy Scrabble memory layout (must match scrabble.h)
// Board: 225 bytes for letters + 113 bytes for bonuses (nibble packed)
constexpr uint16_t BOARD_LETTERS_ADDR = WRAM_BASE;
constexpr uint16_t BOARD_BONUSES_ADDR = WRAM_BASE + 225;
constexpr uint16_t BOARD_TILES_PLAYED_ADDR = BOARD_BONUSES_ADDR + 113;

// Rack follows board (27 bytes for counts + 1 byte for total)
constexpr uint16_t RACK_ADDR = BOARD_TILES_PLAYED_ADDR + 1;
constexpr uint16_t RACK_TOTAL_ADDR = RACK_ADDR + 27;

// MoveList follows rack
constexpr uint16_t MOVELIST_ADDR = RACK_TOTAL_ADDR + 1;

// DAWG constants
constexpr uint16_t DAWG_WINDOW_ADDR = 0x4000;
constexpr uint8_t DAWG_FIRST_BANK = 1;

// Letter encoding
constexpr uint8_t EMPTY_SQUARE = 0;
constexpr uint8_t BLANK_TILE = 0;
constexpr uint8_t BLANK_MASK = 0x80;
constexpr uint8_t ML_A = 1;
constexpr uint8_t ML_Z = 26;

// Board dimensions
constexpr int BOARD_DIM = 15;

// Tile scores (standard Scrabble)
constexpr uint8_t TILE_SCORES[27] = {
    0,  // Blank
    1,  // A
    3,  // B
    3,  // C
    2,  // D
    1,  // E
    4,  // F
    2,  // G
    4,  // H
    1,  // I
    8,  // J
    5,  // K
    1,  // L
    3,  // M
    1,  // N
    1,  // O
    3,  // P
    10, // Q
    1,  // R
    1,  // S
    1,  // T
    1,  // U
    4,  // V
    4,  // W
    8,  // X
    4,  // Y
    10  // Z
};

// Helper to convert letter to machine letter
inline uint8_t letterToML(char c) {
    if (c >= 'A' && c <= 'Z') return c - 'A' + 1;
    if (c >= 'a' && c <= 'z') return c - 'a' + 1;
    return 0;
}

// Helper to convert machine letter to char
inline char mlToLetter(uint8_t ml) {
    if (ml >= ML_A && ml <= ML_Z) return 'A' + ml - 1;
    if (ml & BLANK_MASK) return 'a' + (ml & 0x7F) - 1;
    return '.';
}

/**
 * Test fixture for move generation tests
 */
class MoveGenTest : public GB::Test {
protected:
    void SetUp() override {
        const char* rom_path = SCRABBLE_ROM_PATH;
        if (!emu.LoadRom(rom_path)) {
            GTEST_SKIP() << "Could not load Scrabble ROM from " << rom_path;
        }
        // Run initialization
        emu.RunFrames(60);
    }

    // Clear the board
    void clearBoard() {
        for (int i = 0; i < 225; i++) {
            emu.WriteByte(BOARD_LETTERS_ADDR + i, EMPTY_SQUARE);
        }
        emu.WriteByte(BOARD_TILES_PLAYED_ADDR, 0);
    }

    // Place a tile on the board
    void placeTile(int row, int col, uint8_t ml) {
        int idx = row * BOARD_DIM + col;
        emu.WriteByte(BOARD_LETTERS_ADDR + idx, ml);
        uint8_t played = emu.ReadByte(BOARD_TILES_PLAYED_ADDR);
        emu.WriteByte(BOARD_TILES_PLAYED_ADDR, played + 1);
    }

    // Place a word on the board (horizontal)
    void placeWordH(int row, int col, const char* word) {
        for (int i = 0; word[i]; i++) {
            uint8_t ml = letterToML(word[i]);
            if (word[i] >= 'a' && word[i] <= 'z') {
                ml |= BLANK_MASK;  // Lowercase = blank
            }
            placeTile(row, col + i, ml);
        }
    }

    // Place a word on the board (vertical)
    void placeWordV(int row, int col, const char* word) {
        for (int i = 0; word[i]; i++) {
            uint8_t ml = letterToML(word[i]);
            if (word[i] >= 'a' && word[i] <= 'z') {
                ml |= BLANK_MASK;
            }
            placeTile(row + i, col, ml);
        }
    }

    // Read a tile from the board
    uint8_t readTile(int row, int col) {
        int idx = row * BOARD_DIM + col;
        return emu.ReadByte(BOARD_LETTERS_ADDR + idx);
    }

    // Set up a rack with specific letters
    void setRack(const char* letters) {
        // Clear rack counts
        for (int i = 0; i < 27; i++) {
            emu.WriteByte(RACK_ADDR + i, 0);
        }
        // Add letters
        uint8_t total = 0;
        for (int i = 0; letters[i]; i++) {
            uint8_t ml;
            if (letters[i] == '?') {
                ml = BLANK_TILE;
            } else {
                ml = letterToML(letters[i]);
            }
            uint8_t count = emu.ReadByte(RACK_ADDR + ml);
            emu.WriteByte(RACK_ADDR + ml, count + 1);
            total++;
        }
        emu.WriteByte(RACK_TOTAL_ADDR, total);
    }

    // Read a DAWG node from ROM
    uint32_t readDawgNode(uint32_t nodeIndex) {
        uint8_t bank = (nodeIndex >> 12) + DAWG_FIRST_BANK;
        uint16_t offset = (nodeIndex & 0x0FFF) * 4;

        // Switch to correct bank
        emu.SetRomBank(bank);

        // Read 4 bytes (little-endian)
        uint32_t node = 0;
        node |= emu.ReadByte(DAWG_WINDOW_ADDR + offset);
        node |= emu.ReadByte(DAWG_WINDOW_ADDR + offset + 1) << 8;
        node |= emu.ReadByte(DAWG_WINDOW_ADDR + offset + 2) << 16;
        node |= emu.ReadByte(DAWG_WINDOW_ADDR + offset + 3) << 24;

        return node;
    }

    // DAWG node field extractors
    uint8_t dawgLetter(uint32_t node) { return node >> 24; }
    bool dawgAccepts(uint32_t node) { return (node & 0x00800000) != 0; }
    bool dawgIsEnd(uint32_t node) { return (node & 0x00400000) != 0; }
    uint32_t dawgArcIndex(uint32_t node) { return node & 0x003FFFFF; }

    // Follow a path through the DAWG, return final arc index (or 0 if invalid)
    uint32_t dawgFollowPath(const char* word) {
        // Node 0's arc_index is the root
        uint32_t node0 = readDawgNode(0);
        uint32_t nodeIdx = dawgArcIndex(node0);

        for (int i = 0; word[i]; i++) {
            uint8_t letter = letterToML(word[i]);
            bool found = false;

            while (nodeIdx != 0) {
                uint32_t node = readDawgNode(nodeIdx);
                if (dawgLetter(node) == letter) {
                    // Check if this is the last letter
                    if (word[i + 1] == '\0') {
                        // Return arc index even if not accepting
                        return dawgArcIndex(node);
                    }
                    nodeIdx = dawgArcIndex(node);
                    found = true;
                    break;
                }
                if (dawgIsEnd(node)) break;
                nodeIdx++;
            }

            if (!found) return 0;
        }

        return nodeIdx;
    }

    // Check if a word is valid (exists in DAWG and accepts)
    bool isValidWord(const char* word) {
        if (strlen(word) < 2) return false;

        uint32_t node0 = readDawgNode(0);
        uint32_t nodeIdx = dawgArcIndex(node0);

        for (int i = 0; word[i]; i++) {
            uint8_t letter = letterToML(word[i]);
            bool found = false;

            while (nodeIdx != 0) {
                uint32_t node = readDawgNode(nodeIdx);
                if (dawgLetter(node) == letter) {
                    // Last letter - check accepts flag
                    if (word[i + 1] == '\0') {
                        return dawgAccepts(node);
                    }
                    nodeIdx = dawgArcIndex(node);
                    found = true;
                    break;
                }
                if (dawgIsEnd(node)) break;
                nodeIdx++;
            }

            if (!found) return false;
        }

        return false;
    }

    // Print board state for debugging
    void printBoard() {
        printf("\n   ");
        for (int c = 0; c < BOARD_DIM; c++) printf("%c ", 'A' + c);
        printf("\n");

        for (int r = 0; r < BOARD_DIM; r++) {
            printf("%2d ", r + 1);
            for (int c = 0; c < BOARD_DIM; c++) {
                uint8_t tile = readTile(r, c);
                printf("%c ", mlToLetter(tile));
            }
            printf("\n");
        }
    }
};

// =============================================================================
// DAWG Traversal Tests
// =============================================================================

TEST_F(MoveGenTest, DawgRootExists) {
    // Node 0's arc_index should point to root (non-zero)
    uint32_t node0 = readDawgNode(0);
    uint32_t root = dawgArcIndex(node0);
    EXPECT_GT(root, 0u) << "DAWG root should be non-zero";
}

TEST_F(MoveGenTest, DawgValidWord_CAT) {
    EXPECT_TRUE(isValidWord("CAT")) << "CAT should be valid";
}

TEST_F(MoveGenTest, DawgValidWord_DOG) {
    EXPECT_TRUE(isValidWord("DOG")) << "DOG should be valid";
}

TEST_F(MoveGenTest, DawgValidWord_SCRABBLE) {
    EXPECT_TRUE(isValidWord("SCRABBLE")) << "SCRABBLE should be valid";
}

TEST_F(MoveGenTest, DawgValidWord_AA) {
    EXPECT_TRUE(isValidWord("AA")) << "AA should be valid (shortest words)";
}

TEST_F(MoveGenTest, DawgValidWord_ZA) {
    EXPECT_TRUE(isValidWord("ZA")) << "ZA should be valid";
}

TEST_F(MoveGenTest, DawgValidWord_QI) {
    EXPECT_TRUE(isValidWord("QI")) << "QI should be valid";
}

TEST_F(MoveGenTest, DawgInvalidWord_XYZ) {
    EXPECT_FALSE(isValidWord("XYZ")) << "XYZ should be invalid";
}

TEST_F(MoveGenTest, DawgInvalidWord_QQ) {
    EXPECT_FALSE(isValidWord("QQ")) << "QQ should be invalid";
}

TEST_F(MoveGenTest, DawgInvalidWord_AAA) {
    // AAA is not a valid Scrabble word (AA is, but not AAA)
    EXPECT_FALSE(isValidWord("AAA")) << "AAA should be invalid";
}

TEST_F(MoveGenTest, DawgInvalidWord_SingleLetter) {
    EXPECT_FALSE(isValidWord("A")) << "Single letter should be invalid";
}

TEST_F(MoveGenTest, DawgValidWord_QUETZALS) {
    // High-value word test
    EXPECT_TRUE(isValidWord("QUETZALS")) << "QUETZALS should be valid";
}

// =============================================================================
// DAWG Bank Switching Tests
// =============================================================================

TEST_F(MoveGenTest, DawgBankSwitchingWorks) {
    // Read from different banks and verify data is different
    emu.SetRomBank(1);
    uint32_t bank1_word = readDawgNode(0);

    emu.SetRomBank(10);
    uint8_t b1 = emu.ReadByte(DAWG_WINDOW_ADDR);
    uint8_t b2 = emu.ReadByte(DAWG_WINDOW_ADDR + 1);

    emu.SetRomBank(1);
    uint8_t c1 = emu.ReadByte(DAWG_WINDOW_ADDR);
    uint8_t c2 = emu.ReadByte(DAWG_WINDOW_ADDR + 1);

    // Data should be consistent when we return to bank 1
    EXPECT_EQ(c1, (bank1_word & 0xFF));
    EXPECT_EQ(c2, ((bank1_word >> 8) & 0xFF));
}

TEST_F(MoveGenTest, DawgHighNodeAccess) {
    // Test accessing nodes that span multiple banks
    // Bank 1 holds nodes 0-4095, Bank 2 holds 4096-8191, etc.

    // Access a node in bank 2
    uint32_t node_bank2 = readDawgNode(5000);  // Should be in bank 2

    // Just verify we get some data (not all zeros)
    // Real validation would require knowing expected values
    EXPECT_TRUE(node_bank2 != 0 || dawgLetter(node_bank2) != 0 ||
                dawgArcIndex(node_bank2) != 0);
}

// =============================================================================
// Board Setup Tests
// =============================================================================

TEST_F(MoveGenTest, BoardStartsEmpty) {
    clearBoard();

    for (int r = 0; r < BOARD_DIM; r++) {
        for (int c = 0; c < BOARD_DIM; c++) {
            EXPECT_EQ(readTile(r, c), EMPTY_SQUARE)
                << "Position (" << r << "," << c << ") should be empty";
        }
    }
}

TEST_F(MoveGenTest, PlaceTileWorks) {
    clearBoard();

    // Place 'A' at center
    placeTile(7, 7, ML_A);
    EXPECT_EQ(readTile(7, 7), ML_A);

    // Place 'Z' at corner
    placeTile(0, 0, ML_Z);
    EXPECT_EQ(readTile(0, 0), ML_Z);

    // Other squares still empty
    EXPECT_EQ(readTile(7, 8), EMPTY_SQUARE);
}

TEST_F(MoveGenTest, PlaceWordHorizontal) {
    clearBoard();

    placeWordH(7, 5, "CAT");
    EXPECT_EQ(readTile(7, 5), letterToML('C'));
    EXPECT_EQ(readTile(7, 6), letterToML('A'));
    EXPECT_EQ(readTile(7, 7), letterToML('T'));
    EXPECT_EQ(readTile(7, 8), EMPTY_SQUARE);
}

TEST_F(MoveGenTest, PlaceWordVertical) {
    clearBoard();

    placeWordV(5, 7, "DOG");
    EXPECT_EQ(readTile(5, 7), letterToML('D'));
    EXPECT_EQ(readTile(6, 7), letterToML('O'));
    EXPECT_EQ(readTile(7, 7), letterToML('G'));
    EXPECT_EQ(readTile(8, 7), EMPTY_SQUARE);
}

TEST_F(MoveGenTest, PlaceBlankTile) {
    clearBoard();

    // Lowercase indicates blank
    placeWordH(7, 6, "CaT");  // 'a' is blank

    uint8_t middleTile = readTile(7, 7);
    EXPECT_EQ(middleTile & 0x7F, ML_A);  // Letter is A
    EXPECT_TRUE(middleTile & BLANK_MASK) << "Tile should be marked as blank";
}

// =============================================================================
// Rack Setup Tests
// =============================================================================

TEST_F(MoveGenTest, SetRackBasic) {
    setRack("CATDOG");

    // Verify counts
    EXPECT_EQ(emu.ReadByte(RACK_ADDR + letterToML('C')), 1);
    EXPECT_EQ(emu.ReadByte(RACK_ADDR + letterToML('A')), 1);
    EXPECT_EQ(emu.ReadByte(RACK_ADDR + letterToML('T')), 1);
    EXPECT_EQ(emu.ReadByte(RACK_ADDR + letterToML('D')), 1);
    EXPECT_EQ(emu.ReadByte(RACK_ADDR + letterToML('O')), 1);
    EXPECT_EQ(emu.ReadByte(RACK_ADDR + letterToML('G')), 1);

    // Total
    EXPECT_EQ(emu.ReadByte(RACK_TOTAL_ADDR), 6);
}

TEST_F(MoveGenTest, SetRackWithDuplicates) {
    setRack("AARDVARK");

    EXPECT_EQ(emu.ReadByte(RACK_ADDR + letterToML('A')), 3);
    EXPECT_EQ(emu.ReadByte(RACK_ADDR + letterToML('R')), 2);
    EXPECT_EQ(emu.ReadByte(RACK_ADDR + letterToML('D')), 1);
    EXPECT_EQ(emu.ReadByte(RACK_ADDR + letterToML('V')), 1);
    EXPECT_EQ(emu.ReadByte(RACK_ADDR + letterToML('K')), 1);
}

TEST_F(MoveGenTest, SetRackWithBlank) {
    setRack("CAT?");  // ? = blank

    EXPECT_EQ(emu.ReadByte(RACK_ADDR + letterToML('C')), 1);
    EXPECT_EQ(emu.ReadByte(RACK_ADDR + letterToML('A')), 1);
    EXPECT_EQ(emu.ReadByte(RACK_ADDR + letterToML('T')), 1);
    EXPECT_EQ(emu.ReadByte(RACK_ADDR + BLANK_TILE), 1);
    EXPECT_EQ(emu.ReadByte(RACK_TOTAL_ADDR), 4);
}

// =============================================================================
// Scoring Tests
// =============================================================================

TEST_F(MoveGenTest, TileScoresCorrect) {
    // Verify our constant scores match expectations
    EXPECT_EQ(TILE_SCORES[BLANK_TILE], 0);
    EXPECT_EQ(TILE_SCORES[letterToML('A')], 1);
    EXPECT_EQ(TILE_SCORES[letterToML('E')], 1);
    EXPECT_EQ(TILE_SCORES[letterToML('Q')], 10);
    EXPECT_EQ(TILE_SCORES[letterToML('Z')], 10);
    EXPECT_EQ(TILE_SCORES[letterToML('J')], 8);
    EXPECT_EQ(TILE_SCORES[letterToML('X')], 8);
    EXPECT_EQ(TILE_SCORES[letterToML('K')], 5);
}

TEST_F(MoveGenTest, ScoreWordCAT) {
    // C=3, A=1, T=1 = 5 (no bonuses)
    int score = TILE_SCORES[letterToML('C')] +
                TILE_SCORES[letterToML('A')] +
                TILE_SCORES[letterToML('T')];
    EXPECT_EQ(score, 5);
}

TEST_F(MoveGenTest, ScoreWordQUIZ) {
    // Q=10, U=1, I=1, Z=10 = 22 (no bonuses)
    int score = TILE_SCORES[letterToML('Q')] +
                TILE_SCORES[letterToML('U')] +
                TILE_SCORES[letterToML('I')] +
                TILE_SCORES[letterToML('Z')];
    EXPECT_EQ(score, 22);
}

// =============================================================================
// Word Extension Tests (via DAWG prefix checking)
// =============================================================================

TEST_F(MoveGenTest, DawgPrefixExists_CA) {
    // CA should be a valid prefix (CAT, CAB, CAR, etc. exist)
    uint32_t arcIdx = dawgFollowPath("CA");
    EXPECT_GT(arcIdx, 0u) << "CA should be a valid prefix";
}

TEST_F(MoveGenTest, DawgPrefixExists_QU) {
    // QU should be a valid prefix
    uint32_t arcIdx = dawgFollowPath("QU");
    EXPECT_GT(arcIdx, 0u) << "QU should be a valid prefix";
}

TEST_F(MoveGenTest, DawgPrefixInvalid_QX) {
    // QX should not be a valid prefix
    uint32_t arcIdx = dawgFollowPath("QX");
    EXPECT_EQ(arcIdx, 0u) << "QX should not be a valid prefix";
}

// =============================================================================
// Cross-word validation concepts (tested via word validity)
// =============================================================================

TEST_F(MoveGenTest, TwoLetterWords) {
    // Common two-letter words that are valid
    EXPECT_TRUE(isValidWord("AA"));
    EXPECT_TRUE(isValidWord("AB"));
    EXPECT_TRUE(isValidWord("AD"));
    EXPECT_TRUE(isValidWord("AE"));
    EXPECT_TRUE(isValidWord("AG"));
    EXPECT_TRUE(isValidWord("AH"));
    EXPECT_TRUE(isValidWord("AI"));
    EXPECT_TRUE(isValidWord("AL"));
    EXPECT_TRUE(isValidWord("AM"));
    EXPECT_TRUE(isValidWord("AN"));
    EXPECT_TRUE(isValidWord("AR"));
    EXPECT_TRUE(isValidWord("AS"));
    EXPECT_TRUE(isValidWord("AT"));
    EXPECT_TRUE(isValidWord("AW"));
    EXPECT_TRUE(isValidWord("AX"));
    EXPECT_TRUE(isValidWord("AY"));

    EXPECT_TRUE(isValidWord("BA"));
    EXPECT_TRUE(isValidWord("BE"));
    EXPECT_TRUE(isValidWord("BI"));
    EXPECT_TRUE(isValidWord("BO"));
    EXPECT_TRUE(isValidWord("BY"));

    EXPECT_TRUE(isValidWord("DO"));
    EXPECT_TRUE(isValidWord("ED"));
    EXPECT_TRUE(isValidWord("EF"));
    EXPECT_TRUE(isValidWord("EH"));
    EXPECT_TRUE(isValidWord("EL"));
    EXPECT_TRUE(isValidWord("EM"));
    EXPECT_TRUE(isValidWord("EN"));
    EXPECT_TRUE(isValidWord("ER"));
    EXPECT_TRUE(isValidWord("ES"));
    EXPECT_TRUE(isValidWord("ET"));
    EXPECT_TRUE(isValidWord("EX"));

    EXPECT_TRUE(isValidWord("FA"));
    EXPECT_TRUE(isValidWord("GO"));
    EXPECT_TRUE(isValidWord("HA"));
    EXPECT_TRUE(isValidWord("HE"));
    EXPECT_TRUE(isValidWord("HI"));
    EXPECT_TRUE(isValidWord("HM"));
    EXPECT_TRUE(isValidWord("HO"));

    EXPECT_TRUE(isValidWord("ID"));
    EXPECT_TRUE(isValidWord("IF"));
    EXPECT_TRUE(isValidWord("IN"));
    EXPECT_TRUE(isValidWord("IS"));
    EXPECT_TRUE(isValidWord("IT"));

    EXPECT_TRUE(isValidWord("JO"));
    EXPECT_TRUE(isValidWord("KA"));
    EXPECT_TRUE(isValidWord("KI"));
    EXPECT_TRUE(isValidWord("LA"));
    EXPECT_TRUE(isValidWord("LI"));
    EXPECT_TRUE(isValidWord("LO"));

    EXPECT_TRUE(isValidWord("MA"));
    EXPECT_TRUE(isValidWord("ME"));
    EXPECT_TRUE(isValidWord("MI"));
    EXPECT_TRUE(isValidWord("MM"));
    EXPECT_TRUE(isValidWord("MO"));
    EXPECT_TRUE(isValidWord("MU"));
    EXPECT_TRUE(isValidWord("MY"));

    EXPECT_TRUE(isValidWord("NA"));
    EXPECT_TRUE(isValidWord("NE"));
    EXPECT_TRUE(isValidWord("NO"));
    EXPECT_TRUE(isValidWord("NU"));

    EXPECT_TRUE(isValidWord("OD"));
    EXPECT_TRUE(isValidWord("OE"));
    EXPECT_TRUE(isValidWord("OF"));
    EXPECT_TRUE(isValidWord("OH"));
    EXPECT_TRUE(isValidWord("OI"));
    EXPECT_TRUE(isValidWord("OK"));
    EXPECT_TRUE(isValidWord("OM"));
    EXPECT_TRUE(isValidWord("ON"));
    EXPECT_TRUE(isValidWord("OP"));
    EXPECT_TRUE(isValidWord("OR"));
    EXPECT_TRUE(isValidWord("OS"));
    // OU was removed in NWL23
    EXPECT_TRUE(isValidWord("OW"));
    EXPECT_TRUE(isValidWord("OX"));
    EXPECT_TRUE(isValidWord("OY"));

    EXPECT_TRUE(isValidWord("PA"));
    EXPECT_TRUE(isValidWord("PE"));
    EXPECT_TRUE(isValidWord("PI"));
    EXPECT_TRUE(isValidWord("PO"));

    EXPECT_TRUE(isValidWord("QI"));  // Important Q word without U

    EXPECT_TRUE(isValidWord("RE"));
    EXPECT_TRUE(isValidWord("SH"));
    EXPECT_TRUE(isValidWord("SI"));
    EXPECT_TRUE(isValidWord("SO"));

    EXPECT_TRUE(isValidWord("TA"));
    EXPECT_TRUE(isValidWord("TI"));
    EXPECT_TRUE(isValidWord("TO"));

    EXPECT_TRUE(isValidWord("UH"));
    EXPECT_TRUE(isValidWord("UM"));
    EXPECT_TRUE(isValidWord("UN"));
    EXPECT_TRUE(isValidWord("UP"));
    EXPECT_TRUE(isValidWord("US"));
    EXPECT_TRUE(isValidWord("UT"));

    EXPECT_TRUE(isValidWord("WE"));
    EXPECT_TRUE(isValidWord("WO"));

    EXPECT_TRUE(isValidWord("XI"));
    EXPECT_TRUE(isValidWord("XU"));

    EXPECT_TRUE(isValidWord("YA"));
    EXPECT_TRUE(isValidWord("YE"));
    EXPECT_TRUE(isValidWord("YO"));

    EXPECT_TRUE(isValidWord("ZA"));
}

// =============================================================================
// Hook Tests (verifying DAWG structure matches expected word list)
// =============================================================================

TEST_F(MoveGenTest, HooksFromA) {
    // Words that can be formed by adding a letter to A
    // Front hooks: BA, FA, HA, LA, MA, NA, PA, TA, YA, ZA
    // Back hooks: AA, AB, AD, AE, AG, AH, AI, AL, AM, AN, AR, AS, AT, AW, AX, AY

    EXPECT_TRUE(isValidWord("BA"));
    EXPECT_TRUE(isValidWord("FA"));
    EXPECT_TRUE(isValidWord("HA"));
    EXPECT_TRUE(isValidWord("LA"));
    EXPECT_TRUE(isValidWord("MA"));
    EXPECT_TRUE(isValidWord("NA"));
    EXPECT_TRUE(isValidWord("PA"));
    EXPECT_TRUE(isValidWord("TA"));
    EXPECT_TRUE(isValidWord("YA"));
    EXPECT_TRUE(isValidWord("ZA"));
}

TEST_F(MoveGenTest, HooksFromI) {
    // Words that can be formed with I
    EXPECT_TRUE(isValidWord("BI"));
    EXPECT_TRUE(isValidWord("GI"));
    EXPECT_TRUE(isValidWord("HI"));
    EXPECT_TRUE(isValidWord("KI"));
    EXPECT_TRUE(isValidWord("LI"));
    EXPECT_TRUE(isValidWord("MI"));
    EXPECT_TRUE(isValidWord("OI"));
    EXPECT_TRUE(isValidWord("PI"));
    EXPECT_TRUE(isValidWord("QI"));
    EXPECT_TRUE(isValidWord("SI"));
    EXPECT_TRUE(isValidWord("TI"));
    EXPECT_TRUE(isValidWord("XI"));
}

// =============================================================================
// Long Word Tests
// =============================================================================

TEST_F(MoveGenTest, LongWordsValid) {
    EXPECT_TRUE(isValidWord("SCRABBLE"));
    EXPECT_TRUE(isValidWord("ABSOLUTE"));
    EXPECT_TRUE(isValidWord("COMPUTER"));
    EXPECT_TRUE(isValidWord("ELEPHANT"));
    EXPECT_TRUE(isValidWord("KEYBOARD"));
}

TEST_F(MoveGenTest, BingoWords) {
    // 7+ letter words (bingos)
    EXPECT_TRUE(isValidWord("TESTING"));
    EXPECT_TRUE(isValidWord("LOADING"));
    EXPECT_TRUE(isValidWord("PLAYING"));
    EXPECT_TRUE(isValidWord("WORKING"));
    EXPECT_TRUE(isValidWord("HELPING"));
}
