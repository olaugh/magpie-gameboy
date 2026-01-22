# Prime Sieve Test ROM for gbtest
# GBDK-2020 Makefile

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
PROJECT = prime_sieve

# Compiler flags
# -Wl-j generates .noi symbol file
# -Wl-m generates .map file
CFLAGS = -msm83:gb -Wf--opt-code-speed -Wl-j -Wl-m

# Build ROM
all: $(PROJECT).gb $(PROJECT)_rom.h $(PROJECT)_symbols.h

$(PROJECT).gb: main.c
	$(CC) $(CFLAGS) -o $@ $<

# Generate ROM header (embeds ROM bytes as C array)
$(PROJECT)_rom.h: $(PROJECT).gb
	python3 ../../tools/bin2h.py $< $@ --namespace GB::TestRoms --name PRIME_SIEVE_ROM

# Note: $(PROJECT)_symbols.h is hand-maintained with the known addresses
# since we use pointer-based access to fixed memory locations.
# The gb_symbols.py tool can be used for ROMs with actual symbol exports.

# Copy headers to test directory
install: $(PROJECT)_rom.h $(PROJECT)_symbols.h
	cp $(PROJECT)_rom.h ../../tests/
	cp $(PROJECT)_symbols.h ../../tests/

clean:
	rm -f $(PROJECT).gb $(PROJECT)_rom.h $(PROJECT)_symbols.h
	rm -f *.o *.lst *.map *.sym *.noi *.ihx *.lk *.asm

.PHONY: all clean install
