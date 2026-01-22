/**
 * Scrabble Test ROM for gbtest
 *
 * A minimal test ROM that validates:
 * 1. DAWG initialization and word validation
 * 2. Board setup and tile placement
 * 3. Memory structure correctness
 *
 * Results are stored at fixed memory addresses for gbtest to verify.
 */

#include <gb/gb.h>
#include <stdint.h>
#include <string.h>

/* ==== Memory-mapped test results (fixed addresses for gbtest) ==== */
/* Using addresses in upper WRAM to avoid conflicts with shadow_OAM */

/* Test status flags at $C700 */
#define TEST_DONE_FLAG      ((volatile uint16_t*)0xC700)
#define DONE_VALUE          0xDEAD

/* DAWG test results at $C710 */
#define DAWG_ROOT_INDEX     ((volatile uint32_t*)0xC710)  /* Root node index */
#define DAWG_TEST_VALID_CAT ((volatile uint8_t*)0xC714)   /* 1 if CAT valid */
#define DAWG_TEST_VALID_DOG ((volatile uint8_t*)0xC715)   /* 1 if DOG valid */
#define DAWG_TEST_VALID_ZA  ((volatile uint8_t*)0xC716)   /* 1 if ZA valid */
#define DAWG_TEST_VALID_QI  ((volatile uint8_t*)0xC717)   /* 1 if QI valid */
#define DAWG_TEST_INVALID_XYZ ((volatile uint8_t*)0xC718) /* 1 if XYZ invalid (correct) */
#define DAWG_TEST_INVALID_QQ  ((volatile uint8_t*)0xC719) /* 1 if QQ invalid (correct) */
#define DAWG_WORDS_TESTED   ((volatile uint8_t*)0xC71A)   /* Number of words tested */
#define DAWG_WORDS_PASSED   ((volatile uint8_t*)0xC71B)   /* Number of tests passed */

/* Board test results at $C720 */
#define BOARD_TEST_INIT_OK  ((volatile uint8_t*)0xC720)   /* 1 if init succeeded */
#define BOARD_CENTER_TILE   ((volatile uint8_t*)0xC721)   /* Tile at center (7,7) */
#define BOARD_WORD_PLACED   ((volatile uint8_t*)0xC722)   /* 1 if word placed ok */
#define BOARD_TILES_COUNT   ((volatile uint8_t*)0xC723)   /* tiles_played counter */

/* Cross-set test results at $C730 */
#define CROSS_SET_RESULT    ((volatile uint32_t*)0xC730)  /* Cross-set bitmap */

/* Error tracking at $C740 */
#define LAST_ERROR_CODE     ((volatile uint8_t*)0xC740)
#define DAWG_BANK_SWITCHES  ((volatile uint16_t*)0xC742)  /* Bank switch count */

/* ==== Board storage at $C800 (away from GBDK internals) ==== */
#define BOARD_LETTERS       ((volatile uint8_t*)0xC800)
#define BOARD_TILES_PLAYED  ((volatile uint8_t*)0xC8E1)

/* ==== DAWG definitions (matching the main ROM) ==== */
#define DAWG_WINDOW_ADDR    0x4000
#define DAWG_WINDOW         ((const uint32_t*)DAWG_WINDOW_ADDR)
#define MBC5_BANK_LO        ((volatile uint8_t*)0x2000)

#define DAWG_LETTER_SHIFT   24
#define DAWG_ACCEPTS_FLAG   0x00800000
#define DAWG_IS_END_FLAG    0x00400000
#define DAWG_ARC_INDEX_MASK 0x003FFFFF

#define DAWG_LETTER(node)    ((uint8_t)((node) >> DAWG_LETTER_SHIFT))
#define DAWG_ACCEPTS(node)   (((node) & DAWG_ACCEPTS_FLAG) != 0)
#define DAWG_IS_END(node)    (((node) & DAWG_IS_END_FLAG) != 0)
#define DAWG_ARC_INDEX(node) ((node) & DAWG_ARC_INDEX_MASK)

#define DAWG_FIRST_BANK     1
#define DAWG_NODES_PER_BANK 4096

/* ==== Board definitions (matching scrabble.h) ==== */
#define BOARD_DIM 15
#define BOARD_SIZE (BOARD_DIM * BOARD_DIM)
#define EMPTY_SQUARE 0

/* Letter encoding: 1-26 for A-Z */
#define ML_A 1
#define ML_Z 26

/* ==== Global state ==== */
static uint8_t dawg_current_bank = 0;
static uint16_t bank_switch_count = 0;

/* ==== DAWG functions ==== */

/* Switch to the bank containing a given node index */
static uint16_t dawg_switch_bank(uint32_t node_index) {
    uint8_t bank = (uint8_t)(node_index >> 12) + DAWG_FIRST_BANK;
    if (bank != dawg_current_bank) {
        dawg_current_bank = bank;
        *MBC5_BANK_LO = bank;
        bank_switch_count++;
    }
    return (uint16_t)(node_index & 0x0FFF);
}

/* Read a DAWG node by index */
static uint32_t dawg_get_node(uint32_t node_index) {
    uint16_t offset = dawg_switch_bank(node_index);
    return DAWG_WINDOW[offset];
}

/* Initialize DAWG access */
static void dawg_init(void) {
    dawg_current_bank = DAWG_FIRST_BANK;
    *MBC5_BANK_LO = DAWG_FIRST_BANK;
    bank_switch_count = 0;
}

/* Get DAWG root index */
static uint32_t dawg_get_root(void) {
    uint32_t node0 = dawg_get_node(0);
    return DAWG_ARC_INDEX(node0);
}

/* Follow arc from node to child with given letter */
static uint32_t dawg_follow_arc(uint32_t node_index, uint8_t letter) {
    if (node_index == 0) return 0;

    uint32_t i = node_index;
    uint16_t count = 0;  /* Prevent infinite loop */
    while (count < 1000) {
        uint32_t node = dawg_get_node(i);
        if (DAWG_LETTER(node) == letter) {
            return DAWG_ARC_INDEX(node);
        }
        if (DAWG_IS_END(node)) {
            return 0;
        }
        i++;
        count++;
    }
    return 0;  /* Safety timeout */
}

/* Check if following a letter from node leads to word ending */
static uint8_t dawg_letter_accepts(uint32_t node_index, uint8_t letter) {
    if (node_index == 0) return 0;

    uint32_t i = node_index;
    uint16_t count = 0;  /* Prevent infinite loop */
    while (count < 1000) {
        uint32_t node = dawg_get_node(i);
        if (DAWG_LETTER(node) == letter) {
            return DAWG_ACCEPTS(node) ? 1 : 0;
        }
        if (DAWG_IS_END(node)) {
            return 0;
        }
        i++;
        count++;
    }
    return 0;  /* Safety timeout */
}

/* Check if a word is valid in the DAWG */
static uint8_t dawg_is_valid_word(const uint8_t *letters, uint8_t count) {
    if (count == 0) return 0;

    uint32_t node = dawg_get_root();

    /* Traverse all but last letter */
    for (uint8_t i = 0; i < count - 1; i++) {
        node = dawg_follow_arc(node, letters[i]);
        if (node == 0) return 0;
    }

    /* Check if last letter accepts */
    return dawg_letter_accepts(node, letters[count - 1]);
}

/* ==== Board functions ==== */

/* Initialize board to empty state */
static void board_init(void) {
    for (uint16_t i = 0; i < BOARD_SIZE; i++) {
        BOARD_LETTERS[i] = EMPTY_SQUARE;
    }
    *BOARD_TILES_PLAYED = 0;
}

/* Place a tile on the board */
static void board_place_tile(uint8_t row, uint8_t col, uint8_t tile) {
    uint16_t idx = row * BOARD_DIM + col;
    BOARD_LETTERS[idx] = tile;
    (*BOARD_TILES_PLAYED)++;
}

/* Read a tile from the board */
static uint8_t board_get_tile(uint8_t row, uint8_t col) {
    uint16_t idx = row * BOARD_DIM + col;
    return BOARD_LETTERS[idx];
}

/* ==== Test functions ==== */

/* Test DAWG word validation */
static void test_dawg_words(void) {
    uint8_t tests = 0;
    uint8_t passed = 0;

    /* Test valid words */

    /* CAT = C(3) A(1) T(20) */
    const uint8_t word_cat[] = {3, 1, 20};
    tests++;
    if (dawg_is_valid_word(word_cat, 3)) {
        *DAWG_TEST_VALID_CAT = 1;
        passed++;
    } else {
        *DAWG_TEST_VALID_CAT = 0;
    }

    /* DOG = D(4) O(15) G(7) */
    const uint8_t word_dog[] = {4, 15, 7};
    tests++;
    if (dawg_is_valid_word(word_dog, 3)) {
        *DAWG_TEST_VALID_DOG = 1;
        passed++;
    } else {
        *DAWG_TEST_VALID_DOG = 0;
    }

    /* ZA = Z(26) A(1) */
    const uint8_t word_za[] = {26, 1};
    tests++;
    if (dawg_is_valid_word(word_za, 2)) {
        *DAWG_TEST_VALID_ZA = 1;
        passed++;
    } else {
        *DAWG_TEST_VALID_ZA = 0;
    }

    /* QI = Q(17) I(9) */
    const uint8_t word_qi[] = {17, 9};
    tests++;
    if (dawg_is_valid_word(word_qi, 2)) {
        *DAWG_TEST_VALID_QI = 1;
        passed++;
    } else {
        *DAWG_TEST_VALID_QI = 0;
    }

    /* Test invalid words */

    /* XYZ = X(24) Y(25) Z(26) - should be invalid */
    const uint8_t word_xyz[] = {24, 25, 26};
    tests++;
    if (!dawg_is_valid_word(word_xyz, 3)) {
        *DAWG_TEST_INVALID_XYZ = 1;  /* Correctly identified as invalid */
        passed++;
    } else {
        *DAWG_TEST_INVALID_XYZ = 0;
    }

    /* QQ = Q(17) Q(17) - should be invalid */
    const uint8_t word_qq[] = {17, 17};
    tests++;
    if (!dawg_is_valid_word(word_qq, 2)) {
        *DAWG_TEST_INVALID_QQ = 1;  /* Correctly identified as invalid */
        passed++;
    } else {
        *DAWG_TEST_INVALID_QQ = 0;
    }

    *DAWG_WORDS_TESTED = tests;
    *DAWG_WORDS_PASSED = passed;
}

/* Test board initialization and tile placement */
static void test_board(void) {
    board_init();

    /* Verify center starts empty */
    uint8_t center = board_get_tile(7, 7);
    *BOARD_TEST_INIT_OK = (center == EMPTY_SQUARE) ? 1 : 0;

    /* Place "CAT" horizontally at center (7,5), (7,6), (7,7) */
    board_place_tile(7, 5, 3);   /* C */
    board_place_tile(7, 6, 1);   /* A */
    board_place_tile(7, 7, 20);  /* T */

    /* Verify tile at center */
    *BOARD_CENTER_TILE = board_get_tile(7, 7);

    /* Verify word was placed correctly */
    uint8_t ok = 1;
    if (board_get_tile(7, 5) != 3) ok = 0;   /* C */
    if (board_get_tile(7, 6) != 1) ok = 0;   /* A */
    if (board_get_tile(7, 7) != 20) ok = 0;  /* T */
    *BOARD_WORD_PLACED = ok;

    /* Store tiles count */
    *BOARD_TILES_COUNT = *BOARD_TILES_PLAYED;
}

/* ==== Main entry point ==== */

void main(void) {
    /* Disable LCD for faster execution */
    DISPLAY_OFF;

    /* Initialize DAWG */
    dawg_init();

    /* Store root index for verification */
    *DAWG_ROOT_INDEX = dawg_get_root();

    /* Run DAWG word tests */
    test_dawg_words();

    /* Run board tests */
    test_board();

    /* Store bank switch statistics */
    *DAWG_BANK_SWITCHES = bank_switch_count;

    /* Signal completion */
    *TEST_DONE_FLAG = DONE_VALUE;

    /* Halt - use vsync to be safe */
    while (1) {
        vsync();
    }
}
