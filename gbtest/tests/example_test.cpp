/**
 * Example tests for gbtest framework
 */

#include "gbtest.h"

// Test that the emulator initializes correctly
TEST(EmulatorTest, DefaultConstruction) {
    GB::Emulator emu;
    // Emulator should start uninitialized
    EXPECT_EQ(emu.GetFrameCount(), 0);
}

// Test loading a minimal ROM
TEST(EmulatorTest, LoadMinimalRom) {
    GB::Emulator emu;

    // Create a minimal valid Game Boy ROM header
    // This is the minimum needed for Peanut-GB to accept the ROM
    std::vector<uint8_t> rom(32768, 0x00);  // 32KB minimum

    // Nintendo logo (required for boot)
    const uint8_t nintendo_logo[] = {
        0xCE, 0xED, 0x66, 0x66, 0xCC, 0x0D, 0x00, 0x0B,
        0x03, 0x73, 0x00, 0x83, 0x00, 0x0C, 0x00, 0x0D,
        0x00, 0x08, 0x11, 0x1F, 0x88, 0x89, 0x00, 0x0E,
        0xDC, 0xCC, 0x6E, 0xE6, 0xDD, 0xDD, 0xD9, 0x99,
        0xBB, 0xBB, 0x67, 0x63, 0x6E, 0x0E, 0xEC, 0xCC,
        0xDD, 0xDC, 0x99, 0x9F, 0xBB, 0xB9, 0x33, 0x3E
    };

    // Copy Nintendo logo at $104
    memcpy(&rom[0x104], nintendo_logo, sizeof(nintendo_logo));

    // Title at $134 (max 16 bytes)
    const char* title = "TESTROM";
    memcpy(&rom[0x134], title, strlen(title));

    // Cartridge type at $147 (0x00 = ROM only)
    rom[0x147] = 0x00;

    // ROM size at $148 (0x00 = 32KB)
    rom[0x148] = 0x00;

    // RAM size at $149 (0x00 = no RAM)
    rom[0x149] = 0x00;

    // Header checksum at $14D
    uint8_t checksum = 0;
    for (int i = 0x134; i <= 0x14C; i++) {
        checksum = checksum - rom[i] - 1;
    }
    rom[0x14D] = checksum;

    // Entry point at $100: JP $150
    rom[0x100] = 0xC3;  // JP
    rom[0x101] = 0x50;
    rom[0x102] = 0x01;

    // Simple program at $150: infinite loop
    rom[0x150] = 0x18;  // JR -2 (infinite loop)
    rom[0x151] = 0xFE;

    EXPECT_TRUE(emu.LoadRom(rom.data(), rom.size()));
    EXPECT_EQ(emu.GetFrameCount(), 0);
}

// Test running frames
TEST(EmulatorTest, RunFrames) {
    GB::Emulator emu;

    // Create minimal ROM (same as above)
    std::vector<uint8_t> rom(32768, 0x00);

    const uint8_t nintendo_logo[] = {
        0xCE, 0xED, 0x66, 0x66, 0xCC, 0x0D, 0x00, 0x0B,
        0x03, 0x73, 0x00, 0x83, 0x00, 0x0C, 0x00, 0x0D,
        0x00, 0x08, 0x11, 0x1F, 0x88, 0x89, 0x00, 0x0E,
        0xDC, 0xCC, 0x6E, 0xE6, 0xDD, 0xDD, 0xD9, 0x99,
        0xBB, 0xBB, 0x67, 0x63, 0x6E, 0x0E, 0xEC, 0xCC,
        0xDD, 0xDC, 0x99, 0x9F, 0xBB, 0xB9, 0x33, 0x3E
    };
    memcpy(&rom[0x104], nintendo_logo, sizeof(nintendo_logo));

    rom[0x147] = 0x00;
    rom[0x148] = 0x00;
    rom[0x149] = 0x00;

    uint8_t checksum = 0;
    for (int i = 0x134; i <= 0x14C; i++) {
        checksum = checksum - rom[i] - 1;
    }
    rom[0x14D] = checksum;

    rom[0x100] = 0xC3;
    rom[0x101] = 0x50;
    rom[0x102] = 0x01;
    rom[0x150] = 0x18;
    rom[0x151] = 0xFE;

    ASSERT_TRUE(emu.LoadRom(rom.data(), rom.size()));

    emu.RunFrames(10);
    EXPECT_EQ(emu.GetFrameCount(), 10);

    emu.RunFrames(5);
    EXPECT_EQ(emu.GetFrameCount(), 15);
}

// Test input handling
TEST(InputTest, ButtonState) {
    GB::Input input;

    // Default state should be all released
    EXPECT_FALSE(input.a);
    EXPECT_FALSE(input.b);
    EXPECT_FALSE(input.start);
    EXPECT_FALSE(input.select);
    EXPECT_FALSE(input.up);
    EXPECT_FALSE(input.down);
    EXPECT_FALSE(input.left);
    EXPECT_FALSE(input.right);

    // Test button state conversion (active low)
    EXPECT_EQ(input.toButtonState(), 0xFF);

    input.a = true;
    EXPECT_NE(input.toButtonState(), 0xFF);
}

// Test memory read/write with a program that writes to WRAM
TEST(EmulatorTest, MemoryReadWrite) {
    GB::Emulator emu;

    std::vector<uint8_t> rom(32768, 0x00);

    const uint8_t nintendo_logo[] = {
        0xCE, 0xED, 0x66, 0x66, 0xCC, 0x0D, 0x00, 0x0B,
        0x03, 0x73, 0x00, 0x83, 0x00, 0x0C, 0x00, 0x0D,
        0x00, 0x08, 0x11, 0x1F, 0x88, 0x89, 0x00, 0x0E,
        0xDC, 0xCC, 0x6E, 0xE6, 0xDD, 0xDD, 0xD9, 0x99,
        0xBB, 0xBB, 0x67, 0x63, 0x6E, 0x0E, 0xEC, 0xCC,
        0xDD, 0xDC, 0x99, 0x9F, 0xBB, 0xB9, 0x33, 0x3E
    };
    memcpy(&rom[0x104], nintendo_logo, sizeof(nintendo_logo));

    rom[0x147] = 0x00;
    rom[0x148] = 0x00;
    rom[0x149] = 0x00;

    uint8_t checksum = 0;
    for (int i = 0x134; i <= 0x14C; i++) {
        checksum = checksum - rom[i] - 1;
    }
    rom[0x14D] = checksum;

    // Program: LD A, $42; LD ($C000), A; infinite loop
    rom[0x100] = 0xC3;  // JP $150
    rom[0x101] = 0x50;
    rom[0x102] = 0x01;

    rom[0x150] = 0x3E;  // LD A, $42
    rom[0x151] = 0x42;
    rom[0x152] = 0xEA;  // LD ($C000), A
    rom[0x153] = 0x00;
    rom[0x154] = 0xC0;
    rom[0x155] = 0x18;  // JR -2 (infinite loop)
    rom[0x156] = 0xFE;

    ASSERT_TRUE(emu.LoadRom(rom.data(), rom.size()));

    // Run a frame to let the program execute
    emu.RunFrames(1);

    // Check that the value was written
    EXPECT_EQ(emu.ReadByte(0xC000), 0x42);

    // Test writing from test code
    emu.WriteByte(0xC001, 0x99);
    EXPECT_EQ(emu.ReadByte(0xC001), 0x99);
}
