/*
 * DAWG (Directed Acyclic Word Graph) for Game Boy
 *
 * Node format (32 bits, little-endian):
 *   Bits 31-24: Letter (8 bits, 0-26 where 0=unused, 1-26=A-Z)
 *   Bit 23: Accepts flag (this path forms a valid word ending)
 *   Bit 22: Is-End flag (last sibling in arc list)
 *   Bits 21-0: Arc index (pointer to children, 22 bits = 4M nodes max)
 *
 * The DAWG is stored in banked ROM starting at bank 1.
 * With MBC5, we have a 16KB window at $4000-$7FFF.
 * Each bank holds 4096 nodes (16KB / 4 bytes per node).
 *
 * Node 0's arc_index points to the DAWG root.
 *
 * Generated from NWL23 using magpie's convert tool:
 *   magpie convert text2dawg NWL23
 */

#ifndef DAWG_H
#define DAWG_H

#include <stdint.h>
#include "scrabble.h"
#include "dawg_banks.h"  /* Generated: DAWG_TOTAL_NODES, DAWG_TOTAL_BANKS, etc. */

/* DAWG node bit field definitions */
#define DAWG_LETTER_SHIFT   24
#define DAWG_ACCEPTS_FLAG   0x00800000
#define DAWG_IS_END_FLAG    0x00400000
#define DAWG_ARC_INDEX_MASK 0x003FFFFF

/* Node accessor macros (work on 32-bit node value) */
#define DAWG_LETTER(node)    ((uint8_t)((node) >> DAWG_LETTER_SHIFT))
#define DAWG_ACCEPTS(node)   (((node) & DAWG_ACCEPTS_FLAG) != 0)
#define DAWG_IS_END(node)    (((node) & DAWG_IS_END_FLAG) != 0)
#define DAWG_ARC_INDEX(node) ((node) & DAWG_ARC_INDEX_MASK)

/*
 * Banking configuration
 *
 * MBC5 memory map:
 *   $0000-$3FFF: Bank 0 (fixed) - contains code
 *   $4000-$7FFF: Bank 1-N (switchable) - contains DAWG
 *
 * Bank switching: write bank number to $2000-$2FFF (low 8 bits)
 *                 write to $3000-$3FFF for bits 8+ (we don't need this)
 *
 * DAWG layout:
 *   - Starts at bank 1 (bank 0 reserved for code)
 *   - 4096 nodes per bank (16KB / 4 bytes)
 *   - ~600KB DAWG = ~38 banks
 */

#define DAWG_BANK_SIZE      0x4000      /* 16KB */
/* DAWG_NODES_PER_BANK defined in dawg_banks.h */
#define DAWG_BANK_START     DAWG_FIRST_BANK  /* First bank with DAWG data */
#define DAWG_WINDOW_ADDR    0x4000      /* Switchable bank window */

/* Bank switch register (MBC5) */
#define MBC5_BANK_LO        ((volatile uint8_t *)0x2000)
#define MBC5_BANK_HI        ((volatile uint8_t *)0x3000)

/* Pointer to DAWG bank window (cast for node access) */
#define DAWG_WINDOW         ((const uint32_t *)DAWG_WINDOW_ADDR)

/* Current bank tracking - declared in dawg.c */
extern uint8_t dawg_current_bank;

/*
 * Switch to the bank containing a given node index.
 * Returns the local offset within the bank.
 */
static inline uint16_t dawg_switch_bank(uint32_t node_index) {
    uint8_t bank = (uint8_t)(node_index >> 12) + DAWG_BANK_START;
    if (bank != dawg_current_bank) {
        dawg_current_bank = bank;
        *MBC5_BANK_LO = bank;
    }
    return (uint16_t)(node_index & 0x0FFF);
}

/*
 * Read a DAWG node by index (handles bank switching)
 */
static inline uint32_t dawg_get_node(uint32_t node_index) {
    uint16_t offset = dawg_switch_bank(node_index);
    return DAWG_WINDOW[offset];
}

/*
 * Get DAWG root index (stored in node 0's arc_index)
 */
uint32_t dawg_get_root(void);

/*
 * Follow arc to child with given letter.
 * Returns arc_index of matching child, or 0 if not found.
 */
uint32_t dawg_follow_arc(uint32_t node_index, MachineLetter letter);

/*
 * Check if following a letter from a node leads to a word ending.
 * Returns 1 if the arc accepts, 0 otherwise.
 */
uint8_t dawg_letter_accepts(uint32_t node_index, MachineLetter letter);

/*
 * Check if a sequence of letters forms a valid word.
 * Returns 1 if valid, 0 otherwise.
 */
uint8_t dawg_is_valid_word(const MachineLetter *letters, uint8_t count);

/*
 * Get letter set at node (bitmap of valid next letters).
 * Bit N is set if letter N (1-26 for A-Z) has an arc from this node.
 * Returns the letter set.
 */
CrossSet dawg_get_letter_set(uint32_t node_index);

/*
 * Get accepting letter set at node.
 * Only includes letters whose arcs have the accepts flag set.
 */
CrossSet dawg_get_accepting_set(uint32_t node_index);

/*
 * Initialize DAWG system (call once at startup)
 */
void dawg_init(void);

#endif /* DAWG_H */
