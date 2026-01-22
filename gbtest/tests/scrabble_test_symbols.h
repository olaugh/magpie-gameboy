/**
 * Memory addresses for Scrabble Test ROM
 * These match the defines in main.c
 *
 * Memory layout (Work RAM):
 *   $C700:         Done flag ($DEAD when complete)
 *   $C710-$C71F:   DAWG test results
 *   $C720-$C72F:   Board test results
 *   $C730-$C73F:   Cross-set test results
 *   $C740-$C74F:   Error tracking
 *   $C800-$C8E0:   Board letters (225 bytes)
 *   $C8E1:         Board tiles played count
 */

#pragma once

#include <cstdint>

namespace ScrabbleTestSym {

    // Done flag at $C700
    constexpr uint16_t done_flag = 0xC700;
    constexpr uint16_t DONE_VALUE = 0xDEAD;

    // DAWG test results at $C710
    constexpr uint16_t dawg_root_index = 0xC710;      // uint32_t - Root node index
    constexpr uint16_t dawg_test_valid_cat = 0xC714;  // uint8_t - 1 if CAT valid
    constexpr uint16_t dawg_test_valid_dog = 0xC715;  // uint8_t - 1 if DOG valid
    constexpr uint16_t dawg_test_valid_za = 0xC716;   // uint8_t - 1 if ZA valid
    constexpr uint16_t dawg_test_valid_qi = 0xC717;   // uint8_t - 1 if QI valid
    constexpr uint16_t dawg_test_invalid_xyz = 0xC718; // uint8_t - 1 if XYZ correctly invalid
    constexpr uint16_t dawg_test_invalid_qq = 0xC719;  // uint8_t - 1 if QQ correctly invalid
    constexpr uint16_t dawg_words_tested = 0xC71A;    // uint8_t - Number of words tested
    constexpr uint16_t dawg_words_passed = 0xC71B;    // uint8_t - Number of tests passed

    // Board test results at $C720
    constexpr uint16_t board_test_init_ok = 0xC720;   // uint8_t - 1 if init succeeded
    constexpr uint16_t board_center_tile = 0xC721;    // uint8_t - Tile at center (7,7)
    constexpr uint16_t board_word_placed = 0xC722;    // uint8_t - 1 if word placed ok
    constexpr uint16_t board_tiles_count = 0xC723;    // uint8_t - tiles_played counter

    // Cross-set result at $C730
    constexpr uint16_t cross_set_result = 0xC730;     // uint32_t - Cross-set bitmap

    // Error tracking at $C740
    constexpr uint16_t last_error_code = 0xC740;      // uint8_t
    constexpr uint16_t dawg_bank_switches = 0xC742;   // uint16_t - Bank switch count

    // Board memory at $C800
    constexpr uint16_t board_letters = 0xC800;        // 225 bytes
    constexpr uint16_t BOARD_SIZE = 225;
    constexpr uint16_t BOARD_DIM = 15;

    // Letter encoding (matching scrabble.h)
    constexpr uint8_t EMPTY_SQUARE = 0;
    constexpr uint8_t ML_A = 1;
    constexpr uint8_t ML_Z = 26;

    // Expected test counts
    constexpr uint8_t EXPECTED_WORDS_TESTED = 6;

} // namespace ScrabbleTestSym
