/*
 * Board operations for Game Boy Scrabble
 */

#include "scrabble.h"
#include "dawg.h"
#include <string.h>

/*
 * Standard Scrabble bonus square layout (quarter board, symmetric)
 * Row 0-7, Col 0-7, then mirror to full 15x15
 *
 * Key: 0=none, 1=DL, 2=TL, 3=DW, 4=TW, 5=center(DW)
 */
static const uint8_t BONUS_QUARTER[64] = {
    4, 0, 0, 1, 0, 0, 0, 4,  /* Row 0: TW at A1 and H1 */
    0, 3, 0, 0, 0, 2, 0, 0,  /* Row 1 */
    0, 0, 3, 0, 0, 0, 1, 0,  /* Row 2 */
    1, 0, 0, 3, 0, 0, 0, 1,  /* Row 3 */
    0, 0, 0, 0, 3, 0, 0, 0,  /* Row 4 */
    0, 2, 0, 0, 0, 2, 0, 0,  /* Row 5 */
    0, 0, 1, 0, 0, 0, 1, 0,  /* Row 6 */
    4, 0, 0, 1, 0, 0, 0, 5,  /* Row 7: TW at A8, center at H8 */
};

/*
 * Initialize board with bonus squares
 */
void board_init(Board *board) {
    /* Clear all tiles */
    memset(board->letters, 0, BOARD_SIZE);
    memset(board->bonuses, 0, sizeof(board->bonuses));
    board->tiles_played = 0;

    /* Set up bonus squares from quarter board */
    for (uint8_t row = 0; row < BOARD_DIM; row++) {
        for (uint8_t col = 0; col < BOARD_DIM; col++) {
            /* Map to quarter board coordinates */
            uint8_t qrow = (row < 8) ? row : (14 - row);
            uint8_t qcol = (col < 8) ? col : (14 - col);
            uint8_t bonus = BONUS_QUARTER[qrow * 8 + qcol];

            uint8_t idx = row * BOARD_DIM + col;
            SET_BONUS(board, idx, bonus);
        }
    }
}

/*
 * Place a tile on the board
 */
void board_place_tile(Board *board, uint8_t row, uint8_t col, MachineLetter tile) {
    uint8_t idx = row * BOARD_DIM + col;
    if (board->letters[idx] == EMPTY_SQUARE) {
        board->tiles_played++;
    }
    board->letters[idx] = tile;
}

/*
 * Get tile at position
 */
MachineLetter board_get_tile(const Board *board, uint8_t row, uint8_t col) {
    return board->letters[row * BOARD_DIM + col];
}

/*
 * Check if square is empty
 */
uint8_t board_is_empty(const Board *board, uint8_t row, uint8_t col) {
    return board->letters[row * BOARD_DIM + col] == EMPTY_SQUARE;
}

/*
 * Apply a move to the board
 */
void board_apply_move(Board *board, const Move *move) {
    uint8_t row = move->row_start;
    uint8_t col = move->col_start;

    for (uint8_t i = 0; i < move->tiles_length; i++) {
        MachineLetter tile = move->tiles[i];

        if (tile != PLAYED_THROUGH_MARKER) {
            board_place_tile(board, row, col, tile);
        }

        if (move->dir == DIR_HORIZONTAL) {
            col++;
        } else {
            row++;
        }
    }
}

/*
 * Compute cross-set for a square.
 *
 * The cross-set is the set of letters that can legally be placed at this
 * square considering the perpendicular words they would form.
 *
 * For a horizontal move, we check vertical cross-words.
 * For a vertical move, we check horizontal cross-words.
 *
 * Returns TRIVIAL_CROSS_SET if no adjacent tiles (any letter valid).
 * Returns EMPTY_CROSS_SET if the square is occupied.
 * Also computes cross_score: the score of the cross-word excluding the
 * placed tile itself (or -1 if no cross-word).
 */
CrossSet board_compute_cross_set(const Board *board, uint8_t row, uint8_t col,
                                  uint8_t dir, int16_t *cross_score) {
    uint8_t idx = row * BOARD_DIM + col;

    /* If square is occupied, no cross-set needed */
    if (board->letters[idx] != EMPTY_SQUARE) {
        *cross_score = -1;
        return EMPTY_CROSS_SET;
    }

    /* Determine perpendicular direction */
    int8_t dr = (dir == DIR_HORIZONTAL) ? 1 : 0;  /* Cross direction is vertical if playing horizontal */
    int8_t dc = (dir == DIR_HORIZONTAL) ? 0 : 1;

    /* Find prefix (tiles above/left of this square in cross direction) */
    MachineLetter prefix[BOARD_DIM];
    uint8_t prefix_len = 0;
    int8_t r = row - dr;
    int8_t c = col - dc;

    while (r >= 0 && c >= 0 && r < BOARD_DIM && c < BOARD_DIM) {
        uint8_t tidx = r * BOARD_DIM + c;
        if (board->letters[tidx] == EMPTY_SQUARE) break;
        r -= dr;
        c -= dc;
    }

    /* Now collect prefix in forward order */
    r += dr;
    c += dc;
    while (r != row || c != col) {
        uint8_t tidx = r * BOARD_DIM + c;
        prefix[prefix_len++] = UNBLANKED(board->letters[tidx]);
        r += dr;
        c += dc;
    }

    /* Find suffix (tiles below/right of this square in cross direction) */
    MachineLetter suffix[BOARD_DIM];
    uint8_t suffix_len = 0;
    r = row + dr;
    c = col + dc;

    while (r >= 0 && c >= 0 && r < BOARD_DIM && c < BOARD_DIM) {
        uint8_t tidx = r * BOARD_DIM + c;
        if (board->letters[tidx] == EMPTY_SQUARE) break;
        suffix[suffix_len++] = UNBLANKED(board->letters[tidx]);
        r += dr;
        c += dc;
    }

    /* No adjacent tiles? Any letter is valid */
    if (prefix_len == 0 && suffix_len == 0) {
        *cross_score = -1;  /* No cross-word */
        return TRIVIAL_CROSS_SET;
    }

    /* Compute cross-score (sum of adjacent tile values) */
    int16_t cs = 0;
    r = row - dr;
    c = col - dc;
    while (r >= 0 && c >= 0) {
        uint8_t tidx = r * BOARD_DIM + c;
        MachineLetter tile = board->letters[tidx];
        if (tile == EMPTY_SQUARE) break;
        if (!IS_BLANKED(tile)) {
            cs += TILE_SCORES[tile];
        }
        r -= dr;
        c -= dc;
    }
    r = row + dr;
    c = col + dc;
    while (r < BOARD_DIM && c < BOARD_DIM) {
        uint8_t tidx = r * BOARD_DIM + c;
        MachineLetter tile = board->letters[tidx];
        if (tile == EMPTY_SQUARE) break;
        if (!IS_BLANKED(tile)) {
            cs += TILE_SCORES[tile];
        }
        r += dr;
        c += dc;
    }
    *cross_score = cs;

    /*
     * Build cross-set: try each letter A-Z, check if prefix + letter + suffix
     * forms a valid word in the DAWG.
     */
    CrossSet cross_set = 0;

    /* Start from DAWG root, traverse prefix */
    uint32_t dawg_root = dawg_get_root();
    uint32_t node = dawg_root;

    for (uint8_t i = 0; i < prefix_len && node != 0; i++) {
        node = dawg_follow_arc(node, prefix[i]);
    }

    if (node == 0 && prefix_len > 0) {
        /* Prefix not in DAWG - no valid letters */
        return EMPTY_CROSS_SET;
    }

    if (node == 0) {
        node = dawg_root;
    }

    /* For each letter A-Z, check if letter + suffix forms a valid continuation */
    for (MachineLetter letter = ML_A; letter <= ML_Z; letter++) {
        uint32_t next = dawg_follow_arc(node, letter);
        if (next == 0) continue;

        /* Traverse suffix */
        uint32_t snode = next;
        uint8_t valid = 1;

        for (uint8_t i = 0; i < suffix_len && snode != 0; i++) {
            if (i == suffix_len - 1) {
                /* Last letter of suffix - check if this accepts */
                if (!dawg_letter_accepts(snode, suffix[i])) {
                    valid = 0;
                }
            } else {
                snode = dawg_follow_arc(snode, suffix[i]);
            }
        }

        if (snode == 0 && suffix_len > 0) {
            valid = 0;
        }

        /* No suffix - check if the letter itself accepts (after prefix) */
        if (suffix_len == 0) {
            /* Check if prefix + letter is a complete word */
            uint32_t check_node = (prefix_len > 0) ? node : dawg_root;
            if (!dawg_letter_accepts(check_node, letter)) {
                valid = 0;
            }
        }

        if (valid) {
            cross_set |= (1UL << letter);
        }
    }

    return cross_set;
}
