#!/usr/bin/env python3
"""
Patch DAWG data into a pre-built Game Boy ROM.

Takes a ROM built without DAWG data and inserts the DAWG binary
at the appropriate bank offsets (banks 1-34, 16KB each).

Usage: patch_dawg.py <input.gb> <dawg.bin> <output.gb>
"""

import sys
import os

BANK_SIZE = 0x4000  # 16KB per bank
BANK_OFFSET = BANK_SIZE  # Bank 1 starts at 16KB (bank 0 is 0-16KB)

def patch_dawg(rom_path, dawg_path, output_path):
    """Insert DAWG data into ROM at bank offsets."""

    # Read the base ROM
    with open(rom_path, 'rb') as f:
        rom_data = bytearray(f.read())

    # Read DAWG data
    with open(dawg_path, 'rb') as f:
        dawg_data = f.read()

    dawg_size = len(dawg_data)
    num_banks = (dawg_size + BANK_SIZE - 1) // BANK_SIZE

    print(f"ROM size: {len(rom_data)} bytes ({len(rom_data) // BANK_SIZE} banks)")
    print(f"DAWG size: {dawg_size} bytes ({num_banks} banks needed)")

    # Calculate required ROM size (code bank 0 + DAWG banks)
    # Round up to power of 2 for proper ROM size
    required_size = BANK_SIZE + dawg_size  # Bank 0 + DAWG
    # Round up to next power of 2 or standard ROM size
    rom_sizes = [32*1024, 64*1024, 128*1024, 256*1024, 512*1024,
                 1024*1024, 2*1024*1024, 4*1024*1024, 8*1024*1024]
    target_size = min(s for s in rom_sizes if s >= required_size)

    print(f"Target ROM size: {target_size} bytes ({target_size // BANK_SIZE} banks)")

    # Extend ROM if needed
    if len(rom_data) < target_size:
        rom_data.extend(bytes(target_size - len(rom_data)))

    # Copy DAWG data into banks starting at bank 1
    for bank_num in range(num_banks):
        bank_id = bank_num + 1  # DAWG starts at bank 1
        src_offset = bank_num * BANK_SIZE
        dst_offset = bank_id * BANK_SIZE

        # Get bank's worth of data (or less for last bank)
        bank_data = dawg_data[src_offset:src_offset + BANK_SIZE]

        # Copy into ROM
        rom_data[dst_offset:dst_offset + len(bank_data)] = bank_data

        print(f"  Bank {bank_id}: {len(bank_data)} bytes at ROM offset 0x{dst_offset:06X}")

    # Update ROM header (optional - for proper emulator detection)
    # Byte 0x148: ROM size code
    size_codes = {
        32*1024: 0x00,
        64*1024: 0x01,
        128*1024: 0x02,
        256*1024: 0x03,
        512*1024: 0x04,
        1024*1024: 0x05,
        2*1024*1024: 0x06,
        4*1024*1024: 0x07,
        8*1024*1024: 0x08,
    }
    if target_size in size_codes:
        rom_data[0x148] = size_codes[target_size]
        print(f"Updated ROM size header to 0x{size_codes[target_size]:02X}")

    # Recalculate header checksum (byte 0x14D)
    checksum = 0
    for addr in range(0x134, 0x14D):
        checksum = (checksum - rom_data[addr] - 1) & 0xFF
    rom_data[0x14D] = checksum
    print(f"Updated header checksum to 0x{checksum:02X}")

    # Write output
    with open(output_path, 'wb') as f:
        f.write(rom_data)

    print(f"\nWrote {len(rom_data)} bytes to {output_path}")
    return True

if __name__ == "__main__":
    if len(sys.argv) != 4:
        print(f"Usage: {sys.argv[0]} <input.gb> <dawg.bin> <output.gb>")
        print("  input.gb  - Base ROM (code only)")
        print("  dawg.bin  - DAWG binary data")
        print("  output.gb - Output ROM with DAWG patched in")
        sys.exit(1)

    rom_path = sys.argv[1]
    dawg_path = sys.argv[2]
    output_path = sys.argv[3]

    if not os.path.exists(rom_path):
        print(f"Error: ROM file not found: {rom_path}")
        sys.exit(1)

    if not os.path.exists(dawg_path):
        print(f"Error: DAWG file not found: {dawg_path}")
        sys.exit(1)

    success = patch_dawg(rom_path, dawg_path, output_path)
    sys.exit(0 if success else 1)
