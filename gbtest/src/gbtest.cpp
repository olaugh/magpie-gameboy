/**
 * gbtest implementation using Peanut-GB
 */

#include "gbtest.h"
#include <fstream>
#include <cstring>

// Peanut-GB configuration - must be before including peanut_gb.h
#define ENABLE_LCD 1      // Enable LCD for pixel-level testing
#define ENABLE_SOUND 0    // Disable sound for headless
#define PEANUT_GB_HIGH_LCD_ACCURACY 1
#define PEANUT_GB_USE_DOUBLE_WIDTH_PALETTE 0
#define PEANUT_GB_12_COLOUR 0  // Use simple 2-bit shades

// Include Peanut-GB header first to get type definitions
#include "peanut_gb.h"

// ROM and RAM storage for Peanut-GB callbacks
static std::vector<uint8_t> g_rom_data;
static std::vector<uint8_t> g_cart_ram;

// Framebuffer for LCD output (160x144 pixels, 2-bit per pixel)
static uint8_t g_framebuffer[144][160];

// Peanut-GB callbacks (defined after peanut_gb.h is included)
static uint8_t gb_rom_read_cb(struct gb_s* gb, const uint_fast32_t addr) {
    (void)gb;
    if (addr < g_rom_data.size()) {
        return g_rom_data[addr];
    }
    return 0xFF;
}

static uint8_t gb_cart_ram_read_cb(struct gb_s* gb, const uint_fast32_t addr) {
    (void)gb;
    if (addr < g_cart_ram.size()) {
        return g_cart_ram[addr];
    }
    return 0xFF;
}

static void gb_cart_ram_write_cb(struct gb_s* gb, const uint_fast32_t addr, const uint8_t val) {
    (void)gb;
    if (addr < g_cart_ram.size()) {
        g_cart_ram[addr] = val;
    }
}

static void gb_error_cb(struct gb_s* gb, const enum gb_error_e err, const uint16_t val) {
    (void)gb;
    // Handle errors - for tests, we might want to log or abort
    switch (err) {
        case GB_INVALID_OPCODE:
            fprintf(stderr, "gbtest: Invalid opcode at PC=%04X\n", val);
            break;
        case GB_INVALID_READ:
            fprintf(stderr, "gbtest: Invalid read at addr=%04X\n", val);
            break;
        case GB_INVALID_WRITE:
            fprintf(stderr, "gbtest: Invalid write at addr=%04X\n", val);
            break;
        default:
            break;
    }
}

// LCD line drawing callback - captures pixels to framebuffer
static void gb_lcd_draw_line_cb(struct gb_s* gb, const uint8_t* pixels, const uint_fast8_t line) {
    (void)gb;
    if (line < 144) {
        // Copy pixel data (2-bit shade per pixel)
        memcpy(g_framebuffer[line], pixels, 160);
    }
}

// Now include Peanut-GB implementation
#define PEANUT_GB_IMPLEMENTATION
#include "peanut_gb.h"

namespace GB {

struct Emulator::Impl {
    struct gb_s gb;
    Input currentInput;
    uint64_t frameCount = 0;
    bool initialized = false;

    // Cart RAM size (up to 128KB for MBC5)
    static constexpr size_t CART_RAM_SIZE = 128 * 1024;
};

Emulator::Emulator() : impl(std::make_unique<Impl>()) {
    g_cart_ram.resize(Impl::CART_RAM_SIZE, 0);
}

Emulator::~Emulator() = default;

bool Emulator::LoadRom(const std::string& path) {
    std::ifstream file(path, std::ios::binary | std::ios::ate);
    if (!file) {
        return false;
    }

    size_t size = file.tellg();
    file.seekg(0, std::ios::beg);

    g_rom_data.resize(size);
    if (!file.read(reinterpret_cast<char*>(g_rom_data.data()), size)) {
        return false;
    }

    return LoadRom(g_rom_data.data(), size);
}

bool Emulator::LoadRom(const uint8_t* data, size_t size) {
    g_rom_data.assign(data, data + size);
    g_cart_ram.assign(Impl::CART_RAM_SIZE, 0);

    // Clear framebuffer
    memset(g_framebuffer, 0, sizeof(g_framebuffer));

    enum gb_init_error_e err = gb_init(&impl->gb, gb_rom_read_cb, gb_cart_ram_read_cb,
                                        gb_cart_ram_write_cb, gb_error_cb, nullptr);
    if (err != GB_INIT_NO_ERROR) {
        return false;
    }

    // Initialize LCD with our callback
    gb_init_lcd(&impl->gb, gb_lcd_draw_line_cb);

    impl->initialized = true;
    impl->frameCount = 0;
    return true;
}

void Emulator::Reset() {
    if (impl->initialized) {
        gb_reset(&impl->gb);
        impl->frameCount = 0;
    }
}

void Emulator::HardReset() {
    // Reload ROM from existing data
    if (!g_rom_data.empty()) {
        LoadRom(g_rom_data.data(), g_rom_data.size());
    }
}

void Emulator::RunFrames(int frames) {
    if (!impl->initialized) return;

    for (int i = 0; i < frames; i++) {
        // Run one frame worth of CPU cycles (~70224 cycles for DMG)
        gb_run_frame(&impl->gb);
        impl->frameCount++;
    }
}

void Emulator::RunCycles(uint64_t cycles) {
    if (!impl->initialized) return;

    // Peanut-GB doesn't expose cycle-exact running easily,
    // so we approximate with frames
    uint64_t frames = (cycles + 70223) / 70224;
    RunFrames(static_cast<int>(frames));
}

int Emulator::RunUntilMemoryEquals(uint16_t addr, uint8_t value, int maxFrames) {
    return RunUntil([this, addr, value]() {
        return ReadByte(addr) == value;
    }, maxFrames);
}

int Emulator::RunUntil(std::function<bool()> condition, int maxFrames) {
    if (!impl->initialized) return -1;

    for (int i = 0; i < maxFrames; i++) {
        if (condition()) {
            return i;
        }
        RunFrames(1);
    }
    return -1;  // Timeout
}

uint8_t Emulator::ReadByte(uint16_t addr) const {
    if (!impl->initialized) return 0xFF;
    return __gb_read(const_cast<struct gb_s*>(&impl->gb), addr);
}

uint16_t Emulator::ReadWord(uint16_t addr) const {
    // Little-endian
    return ReadByte(addr) | (ReadByte(addr + 1) << 8);
}

void Emulator::WriteByte(uint16_t addr, uint8_t value) {
    if (!impl->initialized) return;
    __gb_write(&impl->gb, addr, value);
}

void Emulator::WriteWord(uint16_t addr, uint16_t value) {
    WriteByte(addr, value & 0xFF);
    WriteByte(addr + 1, value >> 8);
}

uint8_t* Emulator::GetWorkRam() {
    if (!impl->initialized) return nullptr;
    return impl->gb.wram;
}

const uint8_t* Emulator::GetWorkRam() const {
    if (!impl->initialized) return nullptr;
    return impl->gb.wram;
}

uint8_t* Emulator::GetHighRam() {
    if (!impl->initialized) return nullptr;
    // hram_io contains HRAM at offset 0x80 (addresses $FF80-$FFFE)
    return impl->gb.hram_io + 0x80;
}

const uint8_t* Emulator::GetHighRam() const {
    if (!impl->initialized) return nullptr;
    return impl->gb.hram_io + 0x80;
}

uint8_t* Emulator::GetVRam() {
    if (!impl->initialized) return nullptr;
    return impl->gb.vram;
}

const uint8_t* Emulator::GetVRam() const {
    if (!impl->initialized) return nullptr;
    return impl->gb.vram;
}

uint8_t Emulator::GetCurrentRomBank() const {
    if (!impl->initialized) return 0;
    return static_cast<uint8_t>(impl->gb.selected_rom_bank);
}

void Emulator::SetRomBank(uint8_t bank) {
    if (!impl->initialized) return;
    // Write to MBC5 bank register
    WriteByte(0x2000, bank);
}

uint8_t Emulator::ReadRomByte(uint32_t romAddr) const {
    if (romAddr < g_rom_data.size()) {
        return g_rom_data[romAddr];
    }
    return 0xFF;
}

// CPU state accessors - using Peanut-GB's union structure
uint8_t Emulator::GetA() const {
    if (!impl->initialized) return 0;
    return impl->gb.cpu_reg.a;
}

uint8_t Emulator::GetF() const {
    if (!impl->initialized) return 0;
    return impl->gb.cpu_reg.f.reg;
}

uint8_t Emulator::GetB() const {
    if (!impl->initialized) return 0;
    return impl->gb.cpu_reg.bc.bytes.b;
}

uint8_t Emulator::GetC() const {
    if (!impl->initialized) return 0;
    return impl->gb.cpu_reg.bc.bytes.c;
}

uint8_t Emulator::GetD() const {
    if (!impl->initialized) return 0;
    return impl->gb.cpu_reg.de.bytes.d;
}

uint8_t Emulator::GetE() const {
    if (!impl->initialized) return 0;
    return impl->gb.cpu_reg.de.bytes.e;
}

uint8_t Emulator::GetH() const {
    if (!impl->initialized) return 0;
    return impl->gb.cpu_reg.hl.bytes.h;
}

uint8_t Emulator::GetL() const {
    if (!impl->initialized) return 0;
    return impl->gb.cpu_reg.hl.bytes.l;
}

uint16_t Emulator::GetAF() const {
    return (static_cast<uint16_t>(GetA()) << 8) | GetF();
}

uint16_t Emulator::GetBC() const {
    if (!impl->initialized) return 0;
    return impl->gb.cpu_reg.bc.reg;
}

uint16_t Emulator::GetDE() const {
    if (!impl->initialized) return 0;
    return impl->gb.cpu_reg.de.reg;
}

uint16_t Emulator::GetHL() const {
    if (!impl->initialized) return 0;
    return impl->gb.cpu_reg.hl.reg;
}

uint16_t Emulator::GetSP() const {
    if (!impl->initialized) return 0;
    return impl->gb.cpu_reg.sp.reg;
}

uint16_t Emulator::GetPC() const {
    if (!impl->initialized) return 0;
    return impl->gb.cpu_reg.pc.reg;
}

void Emulator::SetInput(const Input& input) {
    impl->currentInput = input;
    // Peanut-GB uses a different input scheme - need to set the joypad state
    // This is done via the gb_s structure's direct.joypad field
    impl->gb.direct.joypad = input.toButtonState();
}

void Emulator::PressButton(Button button) {
    switch (button) {
        case Button::A: impl->currentInput.a = true; break;
        case Button::B: impl->currentInput.b = true; break;
        case Button::Start: impl->currentInput.start = true; break;
        case Button::Select: impl->currentInput.select = true; break;
        case Button::Up: impl->currentInput.up = true; break;
        case Button::Down: impl->currentInput.down = true; break;
        case Button::Left: impl->currentInput.left = true; break;
        case Button::Right: impl->currentInput.right = true; break;
    }
    SetInput(impl->currentInput);
}

void Emulator::ReleaseButton(Button button) {
    switch (button) {
        case Button::A: impl->currentInput.a = false; break;
        case Button::B: impl->currentInput.b = false; break;
        case Button::Start: impl->currentInput.start = false; break;
        case Button::Select: impl->currentInput.select = false; break;
        case Button::Up: impl->currentInput.up = false; break;
        case Button::Down: impl->currentInput.down = false; break;
        case Button::Left: impl->currentInput.left = false; break;
        case Button::Right: impl->currentInput.right = false; break;
    }
    SetInput(impl->currentInput);
}

void Emulator::ReleaseAllButtons() {
    impl->currentInput = Input();
    SetInput(impl->currentInput);
}

std::vector<uint8_t> Emulator::SaveState() const {
    // Simple state save - just serialize the gb_s structure
    std::vector<uint8_t> state(sizeof(impl->gb));
    memcpy(state.data(), &impl->gb, sizeof(impl->gb));
    return state;
}

bool Emulator::LoadState(const std::vector<uint8_t>& state) {
    if (state.size() != sizeof(impl->gb)) {
        return false;
    }
    memcpy(&impl->gb, state.data(), sizeof(impl->gb));
    return true;
}

uint64_t Emulator::GetFrameCount() const {
    return impl->frameCount;
}

uint64_t Emulator::GetCycleCount() const {
    // Approximate
    return impl->frameCount * 70224;
}

const uint8_t* Emulator::GetFramebuffer() const {
    return &g_framebuffer[0][0];
}

uint8_t Emulator::GetPixel(int x, int y) const {
    if (x < 0 || x >= 160 || y < 0 || y >= 144) {
        return 0;
    }
    return g_framebuffer[y][x] & 0x03;  // Mask to 2-bit shade
}

void Emulator::DumpFramebufferRegion(int x, int y, int width, int height) const {
    // ASCII art characters for 4 shades: white, light, dark, black
    const char shades[] = " .-#";

    printf("Framebuffer region (%d,%d) %dx%d:\n", x, y, width, height);
    for (int row = y; row < y + height && row < 144; row++) {
        printf("%3d: ", row);
        for (int col = x; col < x + width && col < 160; col++) {
            uint8_t pixel = g_framebuffer[row][col] & 0x03;
            printf("%c", shades[pixel]);
        }
        printf("\n");
    }
}

} // namespace GB
