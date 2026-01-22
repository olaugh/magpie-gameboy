#!/usr/bin/env python3
"""
Generate C++ symbol header for Game Boy ROMs.

Extracts symbol addresses from GBDK's .noi, .sym, or map files and
generates a header with constexpr addresses for use in tests.

Usage:
    gb_symbols.py rom.gb output.h           # Looks for rom.sym or rom.noi
    gb_symbols.py rom.sym output.h          # Uses specific symbol file
    gb_symbols.py rom.noi output.h --noi    # Uses GBDK .noi format

Symbol formats supported:
    .sym (RGBDS):    BANK:ADDR NAME
    .noi (GBDK):     DEF NAME ADDR
    .map (GBDK):     Various formats

Similar to gxtest's elf2sym.py for Genesis.
"""

import argparse
import os
import re
import sys
from typing import Dict, List, Tuple


# Work RAM range for Game Boy
WRAM_START = 0xC000
WRAM_END = 0xDFFF
HRAM_START = 0xFF80
HRAM_END = 0xFFFE

# Symbols to exclude (linker-generated, etc.)
EXCLUDE_PATTERNS = [
    r'^_+$',              # Just underscores
    r'^__.*_start$',      # Linker segment starts
    r'^__.*_end$',        # Linker segment ends
    r'^__.*_size$',       # Linker sizes
    r'^_?_GSINIT.*',      # SDCC init
    r'^_?_GSFINAL.*',     # SDCC final
    r'^_?_INITIALIZER.*', # SDCC initializers
    r'^_?l__.*',          # SDCC linker symbols
    r'^_?s__.*',          # SDCC section symbols
    r'^___sdcc.*',        # SDCC internal
]


def should_exclude(name: str) -> bool:
    """Check if symbol should be excluded."""
    for pattern in EXCLUDE_PATTERNS:
        if re.match(pattern, name, re.IGNORECASE):
            return True
    return False


def is_ram_address(addr: int) -> bool:
    """Check if address is in RAM (testable)."""
    return (WRAM_START <= addr <= WRAM_END) or (HRAM_START <= addr <= HRAM_END)


def sanitize_name(name: str) -> str:
    """Convert symbol name to valid C++ identifier."""
    # Remove leading underscore (GBDK convention)
    if name.startswith('_') and len(name) > 1 and not name.startswith('__'):
        name = name[1:]

    # Replace invalid chars with underscore
    name = re.sub(r'[^a-zA-Z0-9_]', '_', name)

    # Ensure doesn't start with digit
    if name and name[0].isdigit():
        name = '_' + name

    return name


def parse_noi_file(path: str) -> Dict[str, int]:
    """Parse GBDK .noi file format: DEF NAME ADDR"""
    symbols = {}

    with open(path, 'r') as f:
        for line in f:
            line = line.strip()
            if not line or line.startswith(';'):
                continue

            # DEF _symbol_name 0xC000
            match = re.match(r'DEF\s+(\S+)\s+0x([0-9A-Fa-f]+)', line)
            if match:
                name = match.group(1)
                addr = int(match.group(2), 16)
                symbols[name] = addr

    return symbols


def parse_sym_file(path: str) -> Dict[str, int]:
    """Parse RGBDS .sym file format: BANK:ADDR NAME"""
    symbols = {}

    with open(path, 'r') as f:
        for line in f:
            line = line.strip()
            if not line or line.startswith(';'):
                continue

            # 00:C000 _symbol_name
            match = re.match(r'([0-9A-Fa-f]+):([0-9A-Fa-f]+)\s+(\S+)', line)
            if match:
                # bank = int(match.group(1), 16)
                addr = int(match.group(2), 16)
                name = match.group(3)
                symbols[name] = addr

    return symbols


def parse_map_file(path: str) -> Dict[str, int]:
    """Parse GBDK .map file format (various)."""
    symbols = {}

    with open(path, 'r') as f:
        for line in f:
            line = line.strip()

            # Try format: NAME = 0xADDR
            match = re.match(r'(\S+)\s*=\s*0x([0-9A-Fa-f]+)', line)
            if match:
                name = match.group(1)
                addr = int(match.group(2), 16)
                symbols[name] = addr
                continue

            # Try format: 0xADDR NAME
            match = re.match(r'0x([0-9A-Fa-f]+)\s+(\S+)', line)
            if match:
                addr = int(match.group(1), 16)
                name = match.group(2)
                symbols[name] = addr

    return symbols


def find_symbol_file(rom_path: str) -> Tuple[str, str]:
    """Find the symbol file for a ROM."""
    base = os.path.splitext(rom_path)[0]

    # Try different extensions
    for ext, fmt in [('.noi', 'noi'), ('.sym', 'sym'), ('.map', 'map')]:
        path = base + ext
        if os.path.exists(path):
            return path, fmt

    return None, None


def generate_header(symbols: Dict[str, int], output_path: str, namespace: str = "Sym") -> None:
    """Generate C++ header with symbol addresses."""

    # Filter to RAM addresses and exclude internal symbols
    filtered = {}
    for name, addr in symbols.items():
        if not is_ram_address(addr):
            continue
        if should_exclude(name):
            continue

        clean_name = sanitize_name(name)
        if clean_name and clean_name not in filtered:
            filtered[clean_name] = addr

    # Sort by address
    sorted_symbols = sorted(filtered.items(), key=lambda x: x[1])

    lines = []
    lines.append("// Auto-generated symbol addresses")
    lines.append("// For use with gbtest assertions")
    lines.append("")
    lines.append("#pragma once")
    lines.append("")
    lines.append("#include <cstdint>")
    lines.append("")
    lines.append(f"namespace {namespace} {{")
    lines.append("")

    for name, addr in sorted_symbols:
        lines.append(f"    constexpr uint16_t {name} = 0x{addr:04X};")

    lines.append("")
    lines.append(f"}} // namespace {namespace}")
    lines.append("")

    with open(output_path, 'w') as f:
        f.write("\n".join(lines))

    print(f"Generated {output_path} ({len(sorted_symbols)} symbols)")


def main():
    parser = argparse.ArgumentParser(description="Generate C++ symbol header for GB ROMs")
    parser.add_argument("input", help="Input ROM (.gb) or symbol file (.noi/.sym/.map)")
    parser.add_argument("output", help="Output header file")
    parser.add_argument("--namespace", "-n", default="Sym", help="C++ namespace (default: Sym)")
    parser.add_argument("--noi", action="store_true", help="Force .noi format")
    parser.add_argument("--sym", action="store_true", help="Force .sym format")
    parser.add_argument("--map", action="store_true", help="Force .map format")

    args = parser.parse_args()

    # Determine input file and format
    if args.input.endswith('.gb'):
        sym_path, sym_fmt = find_symbol_file(args.input)
        if not sym_path:
            print(f"Warning: No symbol file found for {args.input}")
            print("Creating empty symbols header")
            generate_header({}, args.output, args.namespace)
            return
    else:
        sym_path = args.input
        if args.noi:
            sym_fmt = 'noi'
        elif args.sym:
            sym_fmt = 'sym'
        elif args.map:
            sym_fmt = 'map'
        else:
            # Guess from extension
            ext = os.path.splitext(sym_path)[1].lower()
            sym_fmt = ext[1:] if ext else 'noi'

    if not os.path.exists(sym_path):
        print(f"Error: {sym_path} not found", file=sys.stderr)
        sys.exit(1)

    # Parse symbols
    print(f"Parsing {sym_path} (format: {sym_fmt})")
    if sym_fmt == 'noi':
        symbols = parse_noi_file(sym_path)
    elif sym_fmt == 'sym':
        symbols = parse_sym_file(sym_path)
    elif sym_fmt == 'map':
        symbols = parse_map_file(sym_path)
    else:
        print(f"Error: Unknown format {sym_fmt}", file=sys.stderr)
        sys.exit(1)

    print(f"Found {len(symbols)} total symbols")

    # Generate header
    generate_header(symbols, args.output, args.namespace)


if __name__ == "__main__":
    main()
