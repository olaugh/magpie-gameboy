// Memory addresses for Prime Sieve ROM
// These match the defines in main.c
//
// Memory layout (Work RAM at $C000):
//   $C000 - $C257: Sieve array (600 bytes, 1 = composite)
//   $C300 - $C3C7: Prime results (100 x 16-bit words, little-endian)
//   $C500:         Prime count (16-bit word, little-endian)
//   $C502:         Done flag ($DEAD when complete)

#pragma once

#include <cstdint>

namespace Sym {

    // Sieve array: 600 bytes starting at $C000
    constexpr uint16_t sieve_array = 0xC000;
    constexpr uint16_t SIEVE_SIZE = 600;

    // Prime results: 100 x 16-bit words starting at $C300
    constexpr uint16_t prime_results = 0xC300;
    constexpr uint16_t NUM_PRIMES = 100;

    // Prime count: 16-bit word at $C500
    constexpr uint16_t prime_count = 0xC500;

    // Done flag: 16-bit word at $C502, set to 0xDEAD when complete
    constexpr uint16_t done_flag = 0xC502;
    constexpr uint16_t DONE_VALUE = 0xDEAD;

} // namespace Sym
