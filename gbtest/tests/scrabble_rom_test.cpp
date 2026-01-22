/**
 * gbtest - Scrabble Test ROM Tests
 *
 * This test runs the Scrabble test ROM that validates:
 * 1. DAWG initialization and word validation
 * 2. Board setup and tile placement
 * 3. Memory structure correctness
 *
 * The ROM performs its own tests and stores results at known memory
 * locations, which we then verify here.
 *
 * Follows the same patterns as prime_sieve_test and gxtest.
 */

#include "gbtest.h"
#include "scrabble_test_rom.h"
#include "scrabble_test_symbols.h"
#include <chrono>

namespace {

using namespace GB::TestRoms;
using namespace ScrabbleTestSym;

class ScrabbleRomTest : public GB::Test {
protected:
    void SetUp() override {
        // Load ROM from embedded byte array
        ASSERT_TRUE(emu.LoadRom(SCRABBLE_TEST_ROM, SCRABBLE_TEST_ROM_SIZE))
            << "Failed to load embedded Scrabble test ROM";
    }

    // Wait for test completion
    bool WaitForCompletion(int maxFrames = 120) {
        int result = emu.RunUntil([this]() {
            return ReadWord(done_flag) == DONE_VALUE;
        }, maxFrames);
        return result >= 0;
    }

    // Read a 32-bit word from memory (little-endian)
    uint32_t ReadDword(uint16_t addr) const {
        uint32_t val = 0;
        val |= emu.ReadByte(addr);
        val |= emu.ReadByte(addr + 1) << 8;
        val |= emu.ReadByte(addr + 2) << 16;
        val |= emu.ReadByte(addr + 3) << 24;
        return val;
    }
};

/**
 * Test that the ROM loads and the emulator initializes correctly
 */
TEST_F(ScrabbleRomTest, RomLoads) {
    EXPECT_EQ(emu.GetFrameCount(), 0u);
}

/**
 * Test that the ROM completes within a reasonable number of frames
 */
TEST_F(ScrabbleRomTest, TestsComplete) {
    const int MAX_FRAMES = 120;  // ~2 seconds

    int completion_frame = emu.RunUntil([this]() {
        return ReadWord(done_flag) == DONE_VALUE;
    }, MAX_FRAMES);

    EXPECT_GE(completion_frame, 0)
        << "Tests did not complete within " << MAX_FRAMES << " frames";

    uint16_t done = ReadWord(done_flag);
    EXPECT_EQ(done, DONE_VALUE)
        << "Done flag should be 0xDEAD, got 0x" << std::hex << done;
}

/**
 * Test DAWG root was found
 */
TEST_F(ScrabbleRomTest, DawgRootExists) {
    ASSERT_TRUE(WaitForCompletion()) << "Tests did not complete";

    uint32_t root = ReadDword(dawg_root_index);
    EXPECT_GT(root, 0u) << "DAWG root index should be non-zero";
}

/**
 * Test valid words are recognized
 */
TEST_F(ScrabbleRomTest, DawgValidWords) {
    ASSERT_TRUE(WaitForCompletion()) << "Tests did not complete";

    EXPECT_EQ(ReadByte(dawg_test_valid_cat), 1) << "CAT should be valid";
    EXPECT_EQ(ReadByte(dawg_test_valid_dog), 1) << "DOG should be valid";
    EXPECT_EQ(ReadByte(dawg_test_valid_za), 1) << "ZA should be valid";
    EXPECT_EQ(ReadByte(dawg_test_valid_qi), 1) << "QI should be valid";
}

/**
 * Test invalid words are rejected
 */
TEST_F(ScrabbleRomTest, DawgInvalidWords) {
    ASSERT_TRUE(WaitForCompletion()) << "Tests did not complete";

    EXPECT_EQ(ReadByte(dawg_test_invalid_xyz), 1)
        << "XYZ should be correctly identified as invalid";
    EXPECT_EQ(ReadByte(dawg_test_invalid_qq), 1)
        << "QQ should be correctly identified as invalid";
}

/**
 * Test all DAWG word tests passed
 */
TEST_F(ScrabbleRomTest, AllDawgTestsPassed) {
    ASSERT_TRUE(WaitForCompletion()) << "Tests did not complete";

    uint8_t tested = ReadByte(dawg_words_tested);
    uint8_t passed = ReadByte(dawg_words_passed);

    EXPECT_EQ(tested, EXPECTED_WORDS_TESTED)
        << "Expected " << (int)EXPECTED_WORDS_TESTED << " word tests";
    EXPECT_EQ(passed, tested)
        << "All word tests should pass: " << (int)passed << "/" << (int)tested;
}

/**
 * Test board was initialized correctly
 */
TEST_F(ScrabbleRomTest, BoardInitialized) {
    ASSERT_TRUE(WaitForCompletion()) << "Tests did not complete";

    EXPECT_EQ(ReadByte(board_test_init_ok), 1)
        << "Board initialization should succeed";
}

/**
 * Test word was placed on board correctly
 */
TEST_F(ScrabbleRomTest, BoardWordPlaced) {
    ASSERT_TRUE(WaitForCompletion()) << "Tests did not complete";

    EXPECT_EQ(ReadByte(board_word_placed), 1)
        << "Word placement should succeed";

    // Center tile should be 'T' (20)
    EXPECT_EQ(ReadByte(board_center_tile), 20)
        << "Center tile should be T (20)";

    // Tiles count should be 3 (C, A, T)
    EXPECT_EQ(ReadByte(board_tiles_count), 3)
        << "Three tiles should be placed";
}

/**
 * Test board memory can be read directly
 */
TEST_F(ScrabbleRomTest, BoardMemoryReadable) {
    ASSERT_TRUE(WaitForCompletion()) << "Tests did not complete";

    // Read the placed word directly from board memory
    // CAT at positions (7,5), (7,6), (7,7)
    uint8_t c = ReadByte(board_letters + 7 * BOARD_DIM + 5);
    uint8_t a = ReadByte(board_letters + 7 * BOARD_DIM + 6);
    uint8_t t = ReadByte(board_letters + 7 * BOARD_DIM + 7);

    EXPECT_EQ(c, 3) << "Position (7,5) should have C";
    EXPECT_EQ(a, 1) << "Position (7,6) should have A";
    EXPECT_EQ(t, 20) << "Position (7,7) should have T";
}

/**
 * Test adjacent squares are empty
 */
TEST_F(ScrabbleRomTest, BoardAdjacentEmpty) {
    ASSERT_TRUE(WaitForCompletion()) << "Tests did not complete";

    // Check squares adjacent to the placed word are empty
    EXPECT_EQ(ReadByte(board_letters + 7 * BOARD_DIM + 4), EMPTY_SQUARE)
        << "Position (7,4) should be empty";
    EXPECT_EQ(ReadByte(board_letters + 7 * BOARD_DIM + 8), EMPTY_SQUARE)
        << "Position (7,8) should be empty";
    EXPECT_EQ(ReadByte(board_letters + 6 * BOARD_DIM + 6), EMPTY_SQUARE)
        << "Position (6,6) should be empty";
    EXPECT_EQ(ReadByte(board_letters + 8 * BOARD_DIM + 6), EMPTY_SQUARE)
        << "Position (8,6) should be empty";
}

/**
 * Test DAWG bank switching occurred
 */
TEST_F(ScrabbleRomTest, DawgBankSwitching) {
    ASSERT_TRUE(WaitForCompletion()) << "Tests did not complete";

    uint16_t switches = ReadWord(dawg_bank_switches);
    // At minimum, we need to switch to bank 1 for root access
    EXPECT_GE(switches, 1u) << "At least one bank switch should occur";
}

/**
 * Performance test: measure how fast the tests run
 */
TEST_F(ScrabbleRomTest, PerformanceBenchmark) {
    auto start = std::chrono::high_resolution_clock::now();

    int frames = emu.RunUntil([this]() {
        return ReadWord(done_flag) == DONE_VALUE;
    }, 1000);

    auto end = std::chrono::high_resolution_clock::now();
    auto duration = std::chrono::duration_cast<std::chrono::microseconds>(end - start);

    ASSERT_GE(frames, 0) << "Tests should complete";

    std::cout << "Scrabble tests completed in " << frames << " frame(s)" << std::endl;
    std::cout << "Wall clock time: " << duration.count() << " microseconds" << std::endl;

    if (frames > 0) {
        double fps = (frames * 1000000.0) / duration.count();
        std::cout << "Effective frame rate: " << fps << " FPS" << std::endl;
    }
}

/**
 * Test save/load state preserves test results
 */
TEST_F(ScrabbleRomTest, SaveStatePreservesResults) {
    ASSERT_TRUE(WaitForCompletion()) << "Tests did not complete";

    // Record current state
    uint8_t cat_valid = ReadByte(dawg_test_valid_cat);
    uint8_t board_ok = ReadByte(board_word_placed);

    // Save state
    auto state = emu.SaveState();
    ASSERT_FALSE(state.empty()) << "Save state should not be empty";

    // Reset emulator
    emu.Reset();

    // Restore state
    ASSERT_TRUE(emu.LoadState(state)) << "Failed to load state";

    // Verify results preserved
    EXPECT_EQ(ReadByte(dawg_test_valid_cat), cat_valid);
    EXPECT_EQ(ReadByte(board_word_placed), board_ok);
    EXPECT_EQ(ReadWord(done_flag), DONE_VALUE);
}

/**
 * Stress test: run the tests multiple times
 */
TEST_F(ScrabbleRomTest, RepeatedExecution) {
    const int ITERATIONS = 5;

    for (int iter = 0; iter < ITERATIONS; iter++) {
        emu.Reset();

        int frames = emu.RunUntil([this]() {
            return ReadWord(done_flag) == DONE_VALUE;
        }, 120);

        ASSERT_GE(frames, 0) << "Iteration " << iter << " failed to complete";

        // Quick sanity checks
        EXPECT_EQ(ReadByte(dawg_words_passed), EXPECTED_WORDS_TESTED)
            << "All word tests should pass on iteration " << iter;
        EXPECT_EQ(ReadByte(board_word_placed), 1)
            << "Board word should be placed on iteration " << iter;
    }
}

} // namespace
