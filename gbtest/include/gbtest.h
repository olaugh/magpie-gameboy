/**
 * gbtest - Headless Game Boy Test Harness
 *
 * A GoogleTest-compatible testing framework for Game Boy ROMs.
 * Similar to gxtest for Genesis, provides:
 * - Headless ROM execution
 * - Direct memory access
 * - CPU state inspection
 * - Input simulation
 * - Symbol-based testing support
 *
 * Uses Peanut-GB as the emulation core (MIT licensed, single-header).
 */

#ifndef GBTEST_H
#define GBTEST_H

#include <cstdint>
#include <string>
#include <vector>
#include <functional>
#include <gtest/gtest.h>

namespace GB {

/**
 * Input state for controller simulation
 */
struct Input {
    bool a = false;
    bool b = false;
    bool start = false;
    bool select = false;
    bool up = false;
    bool down = false;
    bool left = false;
    bool right = false;

    uint8_t toButtonState() const {
        uint8_t state = 0xFF;  // All buttons released (active low)
        if (a) state &= ~0x01;
        if (b) state &= ~0x02;
        if (select) state &= ~0x04;
        if (start) state &= ~0x08;
        if (right) state &= ~0x01;
        if (left) state &= ~0x02;
        if (up) state &= ~0x04;
        if (down) state &= ~0x08;
        return state;
    }
};

enum class Button {
    A, B, Start, Select, Up, Down, Left, Right
};

/**
 * Main emulator wrapper class
 */
class Emulator {
public:
    Emulator();
    ~Emulator();

    // ROM loading
    bool LoadRom(const std::string& path);
    bool LoadRom(const uint8_t* data, size_t size);

    // Execution control
    void Reset();
    void HardReset();
    void RunFrames(int frames);
    void RunCycles(uint64_t cycles);

    // Run until condition met (returns frames run, or -1 on timeout)
    int RunUntilMemoryEquals(uint16_t addr, uint8_t value, int maxFrames);
    int RunUntil(std::function<bool()> condition, int maxFrames);

    // Memory access (Game Boy memory map)
    uint8_t ReadByte(uint16_t addr) const;
    uint16_t ReadWord(uint16_t addr) const;  // Little-endian
    void WriteByte(uint16_t addr, uint8_t value);
    void WriteWord(uint16_t addr, uint16_t value);

    // Direct RAM access
    uint8_t* GetWorkRam();         // 8KB at $C000-$DFFF
    const uint8_t* GetWorkRam() const;
    uint8_t* GetHighRam();         // 127 bytes at $FF80-$FFFE
    const uint8_t* GetHighRam() const;
    uint8_t* GetVRam();            // 8KB at $8000-$9FFF
    const uint8_t* GetVRam() const;

    // ROM bank access (for banked ROM)
    uint8_t GetCurrentRomBank() const;
    void SetRomBank(uint8_t bank);
    uint8_t ReadRomByte(uint32_t romAddr) const;

    // CPU state
    uint8_t GetA() const;
    uint8_t GetF() const;
    uint8_t GetB() const;
    uint8_t GetC() const;
    uint8_t GetD() const;
    uint8_t GetE() const;
    uint8_t GetH() const;
    uint8_t GetL() const;
    uint16_t GetAF() const;
    uint16_t GetBC() const;
    uint16_t GetDE() const;
    uint16_t GetHL() const;
    uint16_t GetSP() const;
    uint16_t GetPC() const;

    // Input simulation
    void SetInput(const Input& input);
    void PressButton(Button button);
    void ReleaseButton(Button button);
    void ReleaseAllButtons();

    // State management
    std::vector<uint8_t> SaveState() const;
    bool LoadState(const std::vector<uint8_t>& state);

    // Frame info
    uint64_t GetFrameCount() const;
    uint64_t GetCycleCount() const;

    // Framebuffer access (160x144, 2-bit shade per pixel: 0=white, 3=black)
    const uint8_t* GetFramebuffer() const;
    uint8_t GetPixel(int x, int y) const;

    // Dump framebuffer as ASCII art (for debugging)
    void DumpFramebufferRegion(int x, int y, int width, int height) const;

private:
    struct Impl;
    std::unique_ptr<Impl> impl;
};

/**
 * Base test fixture providing emulator instance and convenience methods
 */
class Test : public ::testing::Test {
protected:
    Emulator emu;

    // Convenience memory access (delegated to emu)
    uint8_t ReadByte(uint16_t addr) const { return emu.ReadByte(addr); }
    uint16_t ReadWord(uint16_t addr) const { return emu.ReadWord(addr); }
    void WriteByte(uint16_t addr, uint8_t value) { emu.WriteByte(addr, value); }
    void WriteWord(uint16_t addr, uint16_t value) { emu.WriteWord(addr, value); }
};

} // namespace GB

#endif // GBTEST_H
