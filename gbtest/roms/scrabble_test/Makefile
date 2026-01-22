# Scrabble Test ROM for gbtest
# GBDK-2020 Makefile with DAWG data

# Use same GBDK location as main project
GBDK_ROOT := $(realpath ../../..)
ifneq ($(wildcard $(GBDK_ROOT)/gbdk-bin/gbdk/bin/lcc),)
    GBDK ?= $(GBDK_ROOT)/gbdk-bin/gbdk
else ifneq ($(wildcard /opt/gbdk/bin/lcc),)
    GBDK ?= /opt/gbdk
else
    $(error GBDK not found. Run 'make setup' in the main project directory)
endif

CC = $(GBDK)/bin/lcc

# Project
PROJECT = scrabble_test

# DAWG binary location (combined binary in data/)
DAWG_BIN = $(GBDK_ROOT)/data/dawg.bin

# ROM configuration (same as main project)
ROM_BANKS = 64
MBC_TYPE = 0x19

# Compiler flags
# -Wl-j generates .noi symbol file
# -Wl-m generates .map file
CFLAGS = -msm83:gb -Wf--opt-code-speed -Wl-j -Wl-m

# Linker flags for ROM
LFLAGS = -Wl-yo$(ROM_BANKS) -Wl-ya4 -Wm-yc -Wm-yt$(MBC_TYPE)

# Build ROM
all: $(PROJECT).gb $(PROJECT)_rom.h

# Build the code-only ROM first
$(PROJECT)_code.gb: main.c
	$(CC) $(CFLAGS) $(LFLAGS) -o $@ $<

# Patch in the DAWG data
$(PROJECT).gb: $(PROJECT)_code.gb $(DAWG_BIN)
	python3 $(GBDK_ROOT)/tools/patch_dawg.py $< $(DAWG_BIN) $@

# Generate ROM header (embeds ROM bytes as C array)
$(PROJECT)_rom.h: $(PROJECT).gb
	python3 ../../tools/bin2h.py $< $@ --namespace GB::TestRoms --name SCRABBLE_TEST_ROM

# Hand-maintained symbols file (we know the addresses we're using)
$(PROJECT)_symbols.h: main.c
	@echo "Symbols file should be created manually with known addresses"

# Copy headers to test directory
install: $(PROJECT)_rom.h $(PROJECT)_symbols.h
	cp $(PROJECT)_rom.h ../../tests/
	cp $(PROJECT)_symbols.h ../../tests/

clean:
	rm -f $(PROJECT).gb $(PROJECT)_code.gb $(PROJECT)_rom.h
	rm -f *.o *.lst *.map *.sym *.noi *.ihx *.lk *.asm

.PHONY: all clean install
