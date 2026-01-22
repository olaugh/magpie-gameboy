#!/usr/bin/env python3
"""
Convert a binary file to a C/C++ header with embedded byte array.

Usage: bin2h.py input.bin output.h [--namespace NS] [--name NAME]

Similar to gxtest's bin2h.py for consistent patterns.
"""

import argparse
import os
import sys


def bin2h(input_path: str, output_path: str, namespace: str, name: str) -> None:
    """Convert binary file to C header."""

    with open(input_path, 'rb') as f:
        data = f.read()

    size = len(data)
    base_name = os.path.basename(input_path).replace('.', '_').upper()

    if not name:
        name = base_name

    header_guard = f"{name}_H"

    lines = []
    lines.append(f"// Auto-generated from {os.path.basename(input_path)}")
    lines.append(f"// Size: {size} bytes")
    lines.append("")
    lines.append(f"#ifndef {header_guard}")
    lines.append(f"#define {header_guard}")
    lines.append("")
    lines.append("#include <cstdint>")
    lines.append("#include <cstddef>")
    lines.append("")

    if namespace:
        parts = namespace.split("::")
        for part in parts:
            lines.append(f"namespace {part} {{")
        lines.append("")

    lines.append(f"constexpr size_t {name}_SIZE = {size};")
    lines.append("")
    lines.append(f"constexpr uint8_t {name}[] = {{")

    # Write bytes, 12 per line
    for i in range(0, size, 12):
        chunk = data[i:i+12]
        hex_bytes = ", ".join(f"0x{b:02X}" for b in chunk)
        if i + 12 < size:
            lines.append(f"    {hex_bytes},")
        else:
            lines.append(f"    {hex_bytes}")

    lines.append("};")

    if namespace:
        lines.append("")
        parts = namespace.split("::")
        for part in reversed(parts):
            lines.append(f"}} // namespace {part}")

    lines.append("")
    lines.append(f"#endif // {header_guard}")
    lines.append("")

    with open(output_path, 'w') as f:
        f.write("\n".join(lines))

    print(f"Generated {output_path} ({size} bytes)")


def main():
    parser = argparse.ArgumentParser(description="Convert binary to C header")
    parser.add_argument("input", help="Input binary file")
    parser.add_argument("output", help="Output header file")
    parser.add_argument("--namespace", "-n", default="", help="C++ namespace (e.g., GB::TestRoms)")
    parser.add_argument("--name", "-N", default="", help="Array name (default: derived from filename)")

    args = parser.parse_args()

    if not os.path.exists(args.input):
        print(f"Error: {args.input} not found", file=sys.stderr)
        sys.exit(1)

    bin2h(args.input, args.output, args.namespace, args.name)


if __name__ == "__main__":
    main()
