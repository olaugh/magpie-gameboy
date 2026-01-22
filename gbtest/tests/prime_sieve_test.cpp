/**
 * gbtest - Prime Sieve Test
 *
 * This test runs a Game Boy ROM that computes the first 100 primes using
 * the Sieve of Eratosthenes, then verifies the results by reading them
 * directly from emulated memory.
 *
 * This demonstrates:
 * 1. Loading a ROM from an embedded byte array
 * 2. Running the emulator headlessly at maximum speed
 * 3. Polling memory for a completion flag using symbols
 * 4. Asserting on memory values using symbols to verify correctness
 *
 * Follows the same patterns as gxtest for Genesis.
 */

#include "gbtest.h"
#include "prime_sieve_rom.h"
#include "prime_sieve_symbols.h"
#include <chrono>

namespace {

using namespace GB::TestRoms;

// First 100 prime numbers for verification
constexpr uint16_t EXPECTED_PRIMES[] = {
    2, 3, 5, 7, 11, 13, 17, 19, 23, 29,
    31, 37, 41, 43, 47, 53, 59, 61, 67, 71,
    73, 79, 83, 89, 97, 101, 103, 107, 109, 113,
    127, 131, 137, 139, 149, 151, 157, 163, 167, 173,
    179, 181, 191, 193, 197, 199, 211, 223, 227, 229,
    233, 239, 241, 251, 257, 263, 269, 271, 277, 281,
    283, 293, 307, 311, 313, 317, 331, 337, 347, 349,
    353, 359, 367, 373, 379, 383, 389, 397, 401, 409,
    419, 421, 431, 433, 439, 443, 449, 457, 461, 463,
    467, 479, 487, 491, 499, 503, 509, 521, 523, 541,
};

class PrimeSieveTest : public GB::Test {
protected:
    void SetUp() override {
        // Load ROM from embedded byte array
        ASSERT_TRUE(emu.LoadRom(PRIME_SIEVE_ROM, PRIME_SIEVE_ROM_SIZE))
            << "Failed to load embedded prime sieve ROM";
    }

    // Wait for sieve computation to complete
    bool WaitForCompletion(int maxFrames = 120) {
        int result = emu.RunUntil([this]() {
            return ReadWord(Sym::done_flag) == Sym::DONE_VALUE;
        }, maxFrames);
        return result >= 0;
    }
};

/**
 * Test that the ROM loads and the emulator initializes correctly
 */
TEST_F(PrimeSieveTest, RomLoads) {
    EXPECT_EQ(emu.GetFrameCount(), 0u);
}

/**
 * Test that the sieve completes within a reasonable number of frames
 */
TEST_F(PrimeSieveTest, SieveCompletes) {
    // The sieve should complete quickly
    const int MAX_FRAMES = 120;  // ~2 seconds

    int completion_frame = emu.RunUntil([this]() {
        return ReadWord(Sym::done_flag) == Sym::DONE_VALUE;
    }, MAX_FRAMES);

    EXPECT_GE(completion_frame, 0)
        << "Sieve did not complete within " << MAX_FRAMES << " frames";

    // Verify the done flag is fully set
    uint16_t done_flag = ReadWord(Sym::done_flag);
    EXPECT_EQ(done_flag, Sym::DONE_VALUE)
        << "Done flag should be 0xDEAD, got 0x" << std::hex << done_flag;
}

/**
 * Test that the correct number of primes were found
 */
TEST_F(PrimeSieveTest, CorrectPrimeCount) {
    ASSERT_TRUE(WaitForCompletion()) << "Sieve did not complete";

    uint16_t count = ReadWord(Sym::prime_count);
    EXPECT_EQ(count, Sym::NUM_PRIMES)
        << "Expected " << Sym::NUM_PRIMES << " primes, found " << count;
}

/**
 * Test that all 100 primes are correctly computed
 */
TEST_F(PrimeSieveTest, AllPrimesCorrect) {
    ASSERT_TRUE(WaitForCompletion()) << "Sieve did not complete";

    // Verify each prime
    for (size_t i = 0; i < Sym::NUM_PRIMES; i++) {
        uint16_t addr = Sym::prime_results + (i * 2);
        uint16_t computed = ReadWord(addr);
        uint16_t expected = EXPECTED_PRIMES[i];

        EXPECT_EQ(computed, expected)
            << "Prime #" << (i + 1) << " mismatch at address 0x"
            << std::hex << addr << ": expected " << std::dec << expected
            << ", got " << computed;
    }
}

/**
 * Test specific prime values for quick sanity check
 */
TEST_F(PrimeSieveTest, SpotCheckPrimes) {
    ASSERT_TRUE(WaitForCompletion()) << "Sieve did not complete";

    // Check first prime (2)
    EXPECT_EQ(ReadWord(Sym::prime_results), 2) << "First prime should be 2";

    // Check 10th prime (29)
    EXPECT_EQ(ReadWord(Sym::prime_results + 18), 29) << "10th prime should be 29";

    // Check 25th prime (97)
    EXPECT_EQ(ReadWord(Sym::prime_results + 48), 97) << "25th prime should be 97";

    // Check 50th prime (229)
    EXPECT_EQ(ReadWord(Sym::prime_results + 98), 229) << "50th prime should be 229";

    // Check 100th prime (541)
    EXPECT_EQ(ReadWord(Sym::prime_results + 198), 541) << "100th prime should be 541";
}

/**
 * Performance test: measure how fast the sieve runs
 */
TEST_F(PrimeSieveTest, PerformanceBenchmark) {
    auto start = std::chrono::high_resolution_clock::now();

    // Run until completion
    int frames = emu.RunUntil([this]() {
        return ReadWord(Sym::done_flag) == Sym::DONE_VALUE;
    }, 1000);

    auto end = std::chrono::high_resolution_clock::now();
    auto duration = std::chrono::duration_cast<std::chrono::microseconds>(end - start);

    ASSERT_GE(frames, 0) << "Sieve should complete";

    // Log performance info (not a failure condition)
    std::cout << "Prime sieve completed in " << frames << " frame(s)" << std::endl;
    std::cout << "Wall clock time: " << duration.count() << " microseconds" << std::endl;

    if (frames > 0) {
        double fps = (frames * 1000000.0) / duration.count();
        std::cout << "Effective frame rate: " << fps << " FPS" << std::endl;
    }
}

/**
 * Test save/load state preserves computation results
 */
TEST_F(PrimeSieveTest, SaveStatePreservesResults) {
    ASSERT_TRUE(WaitForCompletion()) << "Sieve did not complete";

    // Save state
    auto state = emu.SaveState();
    ASSERT_FALSE(state.empty()) << "Save state should not be empty";

    // Record some prime values
    uint16_t prime1 = ReadWord(Sym::prime_results);
    uint16_t prime50 = ReadWord(Sym::prime_results + 98);
    uint16_t prime100 = ReadWord(Sym::prime_results + 198);

    // Reset emulator (clears memory)
    emu.Reset();

    // Restore state
    ASSERT_TRUE(emu.LoadState(state)) << "Failed to load state";

    // Verify primes are restored
    EXPECT_EQ(ReadWord(Sym::prime_results), prime1);
    EXPECT_EQ(ReadWord(Sym::prime_results + 98), prime50);
    EXPECT_EQ(ReadWord(Sym::prime_results + 198), prime100);
    EXPECT_EQ(ReadWord(Sym::done_flag), Sym::DONE_VALUE);
}

/**
 * Stress test: run the computation multiple times
 */
TEST_F(PrimeSieveTest, RepeatedExecution) {
    const int ITERATIONS = 10;

    for (int iter = 0; iter < ITERATIONS; iter++) {
        // Reset and run
        emu.Reset();

        int frames = emu.RunUntil([this]() {
            return ReadWord(Sym::done_flag) == Sym::DONE_VALUE;
        }, 120);

        ASSERT_GE(frames, 0) << "Iteration " << iter << " failed to complete";

        // Quick sanity check
        EXPECT_EQ(ReadWord(Sym::prime_count), Sym::NUM_PRIMES)
            << "Wrong prime count on iteration " << iter;
        EXPECT_EQ(ReadWord(Sym::prime_results + 198), 541)
            << "100th prime wrong on iteration " << iter;
    }
}

/**
 * Test memory layout matches expected addresses
 */
TEST_F(PrimeSieveTest, MemoryLayoutCorrect) {
    ASSERT_TRUE(WaitForCompletion()) << "Sieve did not complete";

    // Verify addresses are within expected ranges
    EXPECT_GE(Sym::sieve_array, 0xC000);
    EXPECT_LT(Sym::sieve_array + Sym::SIEVE_SIZE, 0xC300);

    EXPECT_EQ(Sym::prime_results, 0xC300);
    EXPECT_EQ(Sym::prime_count, 0xC500);
    EXPECT_EQ(Sym::done_flag, 0xC502);

    // Verify sieve array has expected pattern (composite numbers marked)
    // 0 and 1 should be marked as composite (value 1)
    EXPECT_EQ(ReadByte(Sym::sieve_array + 0), 1) << "0 should be marked composite";
    EXPECT_EQ(ReadByte(Sym::sieve_array + 1), 1) << "1 should be marked composite";

    // 2, 3, 5, 7 should be marked as prime (value 0)
    EXPECT_EQ(ReadByte(Sym::sieve_array + 2), 0) << "2 should be marked prime";
    EXPECT_EQ(ReadByte(Sym::sieve_array + 3), 0) << "3 should be marked prime";
    EXPECT_EQ(ReadByte(Sym::sieve_array + 5), 0) << "5 should be marked prime";
    EXPECT_EQ(ReadByte(Sym::sieve_array + 7), 0) << "7 should be marked prime";

    // 4, 6, 8, 9 should be composite
    EXPECT_EQ(ReadByte(Sym::sieve_array + 4), 1) << "4 should be marked composite";
    EXPECT_EQ(ReadByte(Sym::sieve_array + 6), 1) << "6 should be marked composite";
    EXPECT_EQ(ReadByte(Sym::sieve_array + 8), 1) << "8 should be marked composite";
    EXPECT_EQ(ReadByte(Sym::sieve_array + 9), 1) << "9 should be marked composite";
}

} // namespace
