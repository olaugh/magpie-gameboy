/*
 * DAWG traversal with bank switching for Game Boy
 */

#include "dawg.h"
#include "scrabble.h"

/* Current bank tracking */
uint8_t dawg_current_bank = 0;

/*
 * Initialize DAWG system
 * Sets up initial bank state
 */
void dawg_init(void) {
    /* Start with bank 1 (DAWG starts at bank 1, bank 0 is code) */
    dawg_current_bank = DAWG_BANK_START;
    *MBC5_BANK_LO = DAWG_BANK_START;
}

/*
 * Get DAWG root index
 * Node 0's arc_index points to the root node
 */
uint32_t dawg_get_root(void) {
    uint32_t node0 = dawg_get_node(0);
    return DAWG_ARC_INDEX(node0);
}

/*
 * Follow arc from node_index to child with given letter.
 * Iterates through siblings until finding match or end.
 * Returns arc_index of matching child, or 0 if not found.
 */
uint32_t dawg_follow_arc(uint32_t node_index, MachineLetter letter) {
    if (node_index == 0) return 0;

    uint32_t i = node_index;
    for (;;) {
        uint32_t node = dawg_get_node(i);
        if (DAWG_LETTER(node) == letter) {
            return DAWG_ARC_INDEX(node);
        }
        if (DAWG_IS_END(node)) {
            return 0;
        }
        i++;
    }
}

/*
 * Check if following a letter from node_index leads to a word ending.
 * Returns 1 if the arc's accepts flag is set, 0 otherwise.
 */
uint8_t dawg_letter_accepts(uint32_t node_index, MachineLetter letter) {
    if (node_index == 0) return 0;

    uint32_t i = node_index;
    for (;;) {
        uint32_t node = dawg_get_node(i);
        if (DAWG_LETTER(node) == letter) {
            return DAWG_ACCEPTS(node) ? 1 : 0;
        }
        if (DAWG_IS_END(node)) {
            return 0;
        }
        i++;
    }
}

/*
 * Check if a sequence of letters forms a valid word.
 * Traverses from root, then checks if final letter accepts.
 */
uint8_t dawg_is_valid_word(const MachineLetter *letters, uint8_t count) {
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

/*
 * Get letter set at node.
 * Returns bitmap where bit N is set if letter N has an arc from this node.
 */
CrossSet dawg_get_letter_set(uint32_t node_index) {
    if (node_index == 0) return 0;

    CrossSet letter_set = 0;
    uint32_t i = node_index;

    for (;;) {
        uint32_t node = dawg_get_node(i);
        MachineLetter letter = DAWG_LETTER(node);
        if (letter >= ML_A && letter <= ML_Z) {
            letter_set |= (1UL << letter);
        }
        if (DAWG_IS_END(node)) break;
        i++;
    }

    return letter_set;
}

/*
 * Get accepting letter set at node.
 * Only includes letters whose arcs have the accepts flag set.
 */
CrossSet dawg_get_accepting_set(uint32_t node_index) {
    if (node_index == 0) return 0;

    CrossSet accept_set = 0;
    uint32_t i = node_index;

    for (;;) {
        uint32_t node = dawg_get_node(i);
        MachineLetter letter = DAWG_LETTER(node);
        if (letter >= ML_A && letter <= ML_Z && DAWG_ACCEPTS(node)) {
            accept_set |= (1UL << letter);
        }
        if (DAWG_IS_END(node)) break;
        i++;
    }

    return accept_set;
}
