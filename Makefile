# Scrabble for Game Boy
# GBDK-2020 Makefile

# Output directory for ROMs
OUT_DIR = out

# GBDK path - check multiple locations:
# 1. Explicitly set GBDK environment variable
# 2. Downloaded binary in gbdk-bin/gbdk
# 3. Submodule build in gbdk/build/gbdk
# 4. System install at /opt/gbdk
ifneq ($(wildcard $(CURDIR)/gbdk-bin/gbdk/bin/lcc),)
    GBDK ?= $(CURDIR)/gbdk-bin/gbdk
else ifneq ($(wildcard $(CURDIR)/gbdk/build/gbdk/bin/lcc),)
    GBDK ?= $(CURDIR)/gbdk/build/gbdk
else ifneq ($(wildcard /opt/gbdk/bin/lcc),)
    GBDK ?= /opt/gbdk
else
    GBDK ?= $(CURDIR)/gbdk-bin/gbdk
endif

CC = $(GBDK)/bin/lcc
EMU ?= mgba

# Project name
PROJECT = scrabble

# ROM configuration
# MBC5 with 8MB ROM support for DAWG lexicon
# 34 banks needed for DAWG + a few for code
# Note: 0x19 = MBC5 (no RAM needed since DAWG is in ROM)
MBC_TYPE = 0x19
ROM_BANKS = 64

# Source files
C_SRCS = src/main.c \
         src/board.c \
         src/game.c \
         src/dawg.c \
         src/movegen.c \
         src/graphics.c \
         src/input.c

# DAWG binary data
DAWG_BIN = data/dawg.bin

# Object files
C_OBJS = $(C_SRCS:.c=.o)

# Compiler flags
CFLAGS = -Iinc -Ires/dawg -msm83:gb -Wf--opt-code-speed

# Linker flags for GBDK
# -Wl-yo<banks> sets ROM bank count
# -Wm-yn sets game name, -Wm-yt sets cart type
# Note: removed -Wl-ya4 (no cart RAM needed) and -Wm-yc (DMG only, not CGB)
LFLAGS = -Wl-yo$(ROM_BANKS) -Wm-yn"$(PROJECT)" -Wm-yt$(MBC_TYPE)

# Default target - full ROM with DAWG data
all: $(OUT_DIR)/$(PROJECT).gb

# Create output directory
$(OUT_DIR):
	mkdir -p $(OUT_DIR)

# Full ROM: build code, then patch in DAWG data
$(OUT_DIR)/$(PROJECT).gb: $(OUT_DIR)/$(PROJECT)_code.gb $(DAWG_BIN) | $(OUT_DIR)
	python3 tools/patch_dawg.py $(OUT_DIR)/$(PROJECT)_code.gb $(DAWG_BIN) $@

# Code-only ROM (for testing without DAWG or as intermediate build)
$(OUT_DIR)/$(PROJECT)_code.gb: $(C_OBJS) | $(OUT_DIR)
	$(CC) $(LFLAGS) -o $@ $^

# Compile C files
%.o: %.c
	$(CC) $(CFLAGS) -c -o $@ $<

# Run full ROM in emulator
run: $(OUT_DIR)/$(PROJECT).gb
	$(EMU) $<

# Run code-only ROM in emulator (for testing)
run-code: $(OUT_DIR)/$(PROJECT)_code.gb
	$(EMU) $<

# Clean
clean:
	rm -f $(C_OBJS)
	rm -rf $(OUT_DIR)
	rm -f $(PROJECT).map $(PROJECT).sym

# Generate DAWG bank files from binary (optional, for reference)
dawg-split:
	python3 tools/split_dawg.py $(DAWG_BIN) res/dawg

# Show build info
info:
	@echo "C sources: $(C_SRCS)"
	@echo "DAWG binary: $(DAWG_BIN)"
	@echo "ROM banks: $(ROM_BANKS)"
	@echo "GBDK: $(GBDK)"

# Hello world test ROM (minimal display test)
$(OUT_DIR)/hello.gb: src/hello.o | $(OUT_DIR)
	$(CC) -Wm-yn"HELLO" -o $@ $<

src/hello.o: src/hello.c
	$(CC) -msm83:gb -c -o $@ $<

hello: $(OUT_DIR)/hello.gb

run-hello: $(OUT_DIR)/hello.gb
	$(EMU) $<

.PHONY: all clean run run-code dawg-split info setup check-gbdk hello run-hello

# Download pre-built GBDK (recommended - much faster than building from source)
setup:
	./tools/setup_gbdk.sh

# Check if GBDK is available
check-gbdk:
	@if [ ! -f "$(GBDK)/bin/lcc" ]; then \
		echo "GBDK not found at $(GBDK)"; \
		echo "Run 'make setup' to download pre-built GBDK"; \
		echo "Or set GBDK=/path/to/gbdk if installed elsewhere"; \
		exit 1; \
	else \
		echo "Using GBDK at $(GBDK)"; \
	fi
