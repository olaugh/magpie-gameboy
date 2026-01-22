/*
 * Move generation for Game Boy Scrabble
 *
 * Uses anchor-based left-to-right generation (Appel & Jacobson style)
 * adapted for DAWG (not GADDAG).
 *
 * Algorithm overview:
 * 1. For each row (horizontal) and column (vertical), find anchors
 * 2. An anchor is an empty square adjacent to an existing tile (or center on first move)
 * 3. For each anchor, generate all legal moves that pass through it
 * 4. Left part: extend left from anchor (limited by previous anchor or board edge)
 * 5. Right part: extend right, placing tiles and checking cross-sets
 * 6. Record moves when a valid word is completed
 *
 * Key difference from GADDAG:
 * - DAWG only encodes words left-to-right, no separator
 * - We must verify the entire word path, not rely on bidirectional encoding
 * - For moves extending left of anchor, we validate the left prefix separately
 */

#include "scrabble.h"
#include "dawg.h"
#include <string.h>

/* Move generation state (global to avoid stack pressure on GB) */
static struct {
    const Board *board;
    Rack rack;                      /* Working copy of player rack */
    MoveList *moves;                /* Output move list */

    /* Current traversal state */
    uint8_t current_row;            /* Row being processed (or col for vertical) */
    uint8_t dir;                    /* DIR_HORIZONTAL or DIR_VERTICAL */
    uint8_t anchor_col;             /* Current anchor column */
    uint8_t left_limit;             /* Leftmost column we can extend to */

    /* Word being built */
    MachineLetter word[BOARD_DIM];  /* Current word tiles */
    uint8_t word_len;               /* Length of word so far */
    uint8_t word_start;             /* Starting column of word */
    uint8_t tiles_played;           /* Fresh tiles placed */

    /* Scoring accumulators */
    int16_t main_score;             /* Main word score (before word mult) */
    int16_t cross_scores;           /* Cross-word scores */
    uint8_t word_mult;              /* Word multiplier accumulator */

    /* Pre-computed row data for current row */
    MachineLetter row_letters[BOARD_DIM];
    CrossSet row_cross_sets[BOARD_DIM];
    int16_t row_cross_scores[BOARD_DIM];
    uint8_t row_bonuses[BOARD_DIM];
} gen;

/*
 * Initialize move list
 */
void movelist_init(MoveList *moves) {
    moves->count = 0;
    moves->min_score = 0;
}

/*
 * Insert move into list, maintaining sorted order by score.
 * Only keeps top MAX_MOVES moves.
 */
void movelist_insert(MoveList *moves, const Move *move) {
    /* If list is full and move is worse than minimum, skip */
    if (moves->count >= MAX_MOVES && move->score <= moves->min_score) {
        return;
    }

    /* Find insertion point (descending order by score) */
    uint8_t pos = 0;
    while (pos < moves->count && moves->moves[pos].score > move->score) {
        pos++;
    }

    /* If list is full, we're replacing the last element */
    if (moves->count >= MAX_MOVES) {
        /* Shift elements down to make room, dropping the last one */
        for (uint8_t i = MAX_MOVES - 1; i > pos; i--) {
            moves->moves[i] = moves->moves[i - 1];
        }
    } else {
        /* Shift elements down to make room */
        for (uint8_t i = moves->count; i > pos; i--) {
            moves->moves[i] = moves->moves[i - 1];
        }
        moves->count++;
    }

    /* Insert new move */
    moves->moves[pos] = *move;

    /* Update minimum score */
    if (moves->count >= MAX_MOVES) {
        moves->min_score = moves->moves[MAX_MOVES - 1].score;
    }
}

/*
 * Cache row data for efficient access during generation.
 * For vertical moves, we transpose so "row" means column.
 */
static void cache_row(uint8_t row, uint8_t dir) {
    gen.current_row = row;
    gen.dir = dir;

    for (uint8_t col = 0; col < BOARD_DIM; col++) {
        uint8_t r, c;
        if (dir == DIR_HORIZONTAL) {
            r = row;
            c = col;
        } else {
            /* Transpose: row becomes column index */
            r = col;
            c = row;
        }

        uint8_t idx = r * BOARD_DIM + c;
        gen.row_letters[col] = gen.board->letters[idx];
        gen.row_bonuses[col] = GET_BONUS(gen.board, idx);

        /* Compute cross-set for this position */
        gen.row_cross_sets[col] = board_compute_cross_set(
            gen.board, r, c, dir, &gen.row_cross_scores[col]);
    }
}

/*
 * Record a valid move.
 * Called when we've completed a word that includes the anchor.
 */
static void record_move(void) {
    Move move;

    /* Compute final score */
    Score score = gen.main_score * gen.word_mult + gen.cross_scores;
    if (gen.tiles_played == RACK_SIZE) {
        score += 50;  /* Bingo bonus */
    }

    /* Quick rejection if score is too low */
    if (gen.moves->count >= MAX_MOVES && score <= gen.moves->min_score) {
        return;
    }

    move.score = score;
    move.tiles_played = gen.tiles_played;
    move.tiles_length = gen.word_len;
    move.dir = gen.dir;

    /* Set start position */
    if (gen.dir == DIR_HORIZONTAL) {
        move.row_start = gen.current_row;
        move.col_start = gen.word_start;
    } else {
        /* Transpose back */
        move.row_start = gen.word_start;
        move.col_start = gen.current_row;
    }

    /* Copy word tiles */
    memcpy(move.tiles, gen.word, gen.word_len);

    movelist_insert(gen.moves, &move);
}

/*
 * Get letter multiplier
 */
static uint8_t letter_mult(uint8_t bonus) {
    if (bonus == BONUS_DL) return 2;
    if (bonus == BONUS_TL) return 3;
    return 1;
}

/*
 * Get word multiplier
 */
static uint8_t word_mult_for_bonus(uint8_t bonus) {
    if (bonus == BONUS_DW || bonus == BONUS_CENTER) return 2;
    if (bonus == BONUS_TW) return 3;
    return 1;
}

/*
 * Extend right from current position.
 * node: current DAWG node
 * col: current column
 * anchor_col: the anchor we're generating from
 * passed_anchor: whether we've placed at or passed the anchor
 *
 * Recursively tries placing each valid letter, extending the word.
 */
static void extend_right(uint32_t node, uint8_t col, uint8_t anchor_col,
                          uint8_t passed_anchor) {
    /* Past end of board? */
    if (col >= BOARD_DIM) {
        /* If we've passed anchor and have a valid word, record it */
        if (passed_anchor && gen.word_len >= 2 && gen.tiles_played > 0) {
            /* Check if current node accepts (word is complete) */
            /* Actually, we check when placing the last letter */
        }
        return;
    }

    MachineLetter existing = gen.row_letters[col];

    if (existing != EMPTY_SQUARE) {
        /* Square is occupied - must play through this letter */
        MachineLetter letter = UNBLANKED(existing);
        uint32_t next = dawg_follow_arc(node, letter);

        if (next != 0) {
            /* Valid continuation */
            gen.word[gen.word_len] = PLAYED_THROUGH_MARKER;
            uint8_t tile_score = IS_BLANKED(existing) ? 0 : TILE_SCORES[letter];
            gen.main_score += tile_score;
            gen.word_len++;

            /* Check if this forms a complete word */
            if (dawg_letter_accepts(node, letter)) {
                uint8_t new_passed = passed_anchor || (col >= anchor_col);
                if (new_passed && gen.word_len >= 2 && gen.tiles_played > 0) {
                    /* Check if next square is empty or off-board (word boundary) */
                    if (col + 1 >= BOARD_DIM || gen.row_letters[col + 1] == EMPTY_SQUARE) {
                        record_move();
                    }
                }
            }

            /* Continue extending */
            extend_right(next, col + 1, anchor_col,
                        passed_anchor || (col >= anchor_col));

            /* Backtrack */
            gen.word_len--;
            gen.main_score -= tile_score;
        }
    } else {
        /* Square is empty - try placing a tile from rack */
        CrossSet cross_set = gen.row_cross_sets[col];

        /* No valid letters for this cross-set? Stop extending. */
        if (cross_set == EMPTY_CROSS_SET) {
            /* But first, if we have a valid word, record it */
            if (passed_anchor && gen.word_len >= 2 && gen.tiles_played > 0) {
                /* Word ends here - already recorded when last letter was placed */
            }
            return;
        }

        uint8_t bonus = gen.row_bonuses[col];
        uint8_t lmult = letter_mult(bonus);
        uint8_t wmult = word_mult_for_bonus(bonus);
        int16_t cross_score = gen.row_cross_scores[col];

        /* Try each letter A-Z */
        for (MachineLetter letter = ML_A; letter <= ML_Z; letter++) {
            /* Check cross-set */
            if (!(cross_set & (1UL << letter))) continue;

            /* Check DAWG continuation */
            uint32_t next = dawg_follow_arc(node, letter);
            if (next == 0 && !dawg_letter_accepts(node, letter)) continue;

            /* Check if we have this tile in rack */
            if (gen.rack.counts[letter] > 0) {
                /* Use regular tile */
                gen.rack.counts[letter]--;
                gen.rack.total--;

                uint8_t tile_score = TILE_SCORES[letter];
                int16_t score_add = tile_score * lmult;
                int16_t cross_add = 0;
                if (cross_score >= 0) {
                    cross_add = (tile_score * lmult + cross_score) * wmult;
                }

                gen.word[gen.word_len] = letter;
                gen.main_score += score_add;
                gen.cross_scores += cross_add;
                gen.word_mult *= wmult;
                gen.tiles_played++;
                gen.word_len++;

                /* Check if this forms a complete word */
                if (dawg_letter_accepts(node, letter)) {
                    uint8_t new_passed = passed_anchor || (col >= anchor_col);
                    if (new_passed && gen.word_len >= 2) {
                        /* Check if next square is empty or off-board (word boundary) */
                        if (col + 1 >= BOARD_DIM || gen.row_letters[col + 1] == EMPTY_SQUARE) {
                            record_move();
                        }
                    }
                }

                /* Continue extending if there's a valid arc */
                if (next != 0) {
                    extend_right(next, col + 1, anchor_col,
                                passed_anchor || (col >= anchor_col));
                }

                /* Backtrack */
                gen.word_len--;
                gen.tiles_played--;
                gen.word_mult /= wmult;
                gen.cross_scores -= cross_add;
                gen.main_score -= score_add;

                gen.rack.counts[letter]++;
                gen.rack.total++;
            }

            /* Try using blank for this letter */
            if (gen.rack.counts[BLANK_TILE] > 0) {
                gen.rack.counts[BLANK_TILE]--;
                gen.rack.total--;

                /* Blank scores 0 points */
                int16_t cross_add = 0;
                if (cross_score >= 0) {
                    cross_add = cross_score * wmult;  /* Blank contributes 0 */
                }

                gen.word[gen.word_len] = BLANKED(letter);
                gen.cross_scores += cross_add;
                gen.word_mult *= wmult;
                gen.tiles_played++;
                gen.word_len++;

                /* Check if this forms a complete word */
                if (dawg_letter_accepts(node, letter)) {
                    uint8_t new_passed = passed_anchor || (col >= anchor_col);
                    if (new_passed && gen.word_len >= 2) {
                        if (col + 1 >= BOARD_DIM || gen.row_letters[col + 1] == EMPTY_SQUARE) {
                            record_move();
                        }
                    }
                }

                /* Continue extending if there's a valid arc */
                if (next != 0) {
                    extend_right(next, col + 1, anchor_col,
                                passed_anchor || (col >= anchor_col));
                }

                /* Backtrack */
                gen.word_len--;
                gen.tiles_played--;
                gen.word_mult /= wmult;
                gen.cross_scores -= cross_add;

                gen.rack.counts[BLANK_TILE]++;
                gen.rack.total++;
            }
        }

        /* If we didn't place anything, we've ended the word */
        /* (Valid words were recorded when placing the last letter) */
    }
}

/*
 * Extend left from anchor, building a prefix.
 * After building prefix, continue right to complete the word.
 *
 * node: current DAWG node (tracking the reversed prefix path)
 * col: current column (decreasing as we go left)
 * limit: leftmost column we can extend to
 */
static void extend_left(uint32_t node, uint8_t col, uint8_t limit) {
    /*
     * First, try extending right from current position.
     * The prefix we've built (if any) is in gen.word[0..gen.word_len-1].
     * We need to validate it against the DAWG before extending right.
     */

    /* Validate prefix if we have one */
    if (gen.word_len > 0) {
        /* Check that prefix is a valid DAWG path */
        uint32_t check_node = dawg_get_root();
        for (uint8_t i = 0; i < gen.word_len; i++) {
            MachineLetter ml = gen.word[i];
            if (ml == PLAYED_THROUGH_MARKER) {
                /* This shouldn't happen in left extension */
                return;
            }
            MachineLetter letter = UNBLANKED(ml);
            check_node = dawg_follow_arc(check_node, letter);
            if (check_node == 0) return;  /* Invalid prefix */
        }
        /* Extend right from validated prefix */
        extend_right(check_node, gen.anchor_col, gen.anchor_col, 0);
    } else {
        /* No prefix - start extending right from root */
        extend_right(dawg_get_root(), gen.anchor_col, gen.anchor_col, 0);
    }

    /* Stop if we've reached the limit */
    if (col < limit || col == 0) return;
    if (col > 0 && col - 1 < limit) return;

    /* Check if the square to our left is empty (we can extend into it) */
    uint8_t left_col = col - 1;
    if (gen.row_letters[left_col] != EMPTY_SQUARE) return;

    /* Check cross-set for left position */
    CrossSet cross_set = gen.row_cross_sets[left_col];
    if (cross_set == EMPTY_CROSS_SET) return;

    uint8_t bonus = gen.row_bonuses[left_col];
    uint8_t lmult = letter_mult(bonus);
    uint8_t wmult = word_mult_for_bonus(bonus);
    int16_t cross_score = gen.row_cross_scores[left_col];

    /* Save current state */
    uint8_t saved_word_len = gen.word_len;
    uint8_t saved_word_start = gen.word_start;
    uint8_t saved_tiles_played = gen.tiles_played;
    int16_t saved_main_score = gen.main_score;
    int16_t saved_cross_scores = gen.cross_scores;
    uint8_t saved_word_mult = gen.word_mult;

    /* Try each letter */
    for (MachineLetter letter = ML_A; letter <= ML_Z; letter++) {
        /* Check cross-set */
        if (!(cross_set & (1UL << letter))) continue;

        /* Check if we have this tile */
        if (gen.rack.counts[letter] > 0) {
            gen.rack.counts[letter]--;
            gen.rack.total--;

            uint8_t tile_score = TILE_SCORES[letter];
            int16_t score_add = tile_score * lmult;
            int16_t cross_add = 0;
            if (cross_score >= 0) {
                cross_add = (tile_score * lmult + cross_score) * wmult;
            }

            /* Shift existing word right and insert at beginning */
            for (int8_t i = gen.word_len; i > 0; i--) {
                gen.word[i] = gen.word[i - 1];
            }
            gen.word[0] = letter;
            gen.word_start = left_col;
            gen.word_len++;
            gen.tiles_played++;
            gen.main_score += score_add;
            gen.cross_scores += cross_add;
            gen.word_mult *= wmult;

            /* Recurse to try extending further left */
            extend_left(node, left_col, limit);

            /* Backtrack */
            gen.word_len = saved_word_len;
            gen.word_start = saved_word_start;
            gen.tiles_played = saved_tiles_played;
            gen.main_score = saved_main_score;
            gen.cross_scores = saved_cross_scores;
            gen.word_mult = saved_word_mult;

            gen.rack.counts[letter]++;
            gen.rack.total++;
        }

        /* Try using blank */
        if (gen.rack.counts[BLANK_TILE] > 0) {
            gen.rack.counts[BLANK_TILE]--;
            gen.rack.total--;

            int16_t cross_add = 0;
            if (cross_score >= 0) {
                cross_add = cross_score * wmult;
            }

            for (int8_t i = gen.word_len; i > 0; i--) {
                gen.word[i] = gen.word[i - 1];
            }
            gen.word[0] = BLANKED(letter);
            gen.word_start = left_col;
            gen.word_len++;
            gen.tiles_played++;
            gen.cross_scores += cross_add;
            gen.word_mult *= wmult;

            extend_left(node, left_col, limit);

            /* Backtrack */
            gen.word_len = saved_word_len;
            gen.word_start = saved_word_start;
            gen.tiles_played = saved_tiles_played;
            gen.main_score = saved_main_score;
            gen.cross_scores = saved_cross_scores;
            gen.word_mult = saved_word_mult;

            gen.rack.counts[BLANK_TILE]++;
            gen.rack.total++;
        }
    }
}

/*
 * Generate moves for a single anchor.
 */
static void generate_anchor(uint8_t anchor_col, uint8_t left_limit) {
    gen.anchor_col = anchor_col;
    gen.left_limit = left_limit;

    /* Reset word state */
    gen.word_len = 0;
    gen.word_start = anchor_col;
    gen.tiles_played = 0;
    gen.main_score = 0;
    gen.cross_scores = 0;
    gen.word_mult = 1;

    /* Check if there are tiles to the left of anchor (existing prefix) */
    if (anchor_col > 0 && gen.row_letters[anchor_col - 1] != EMPTY_SQUARE) {
        /* There's an existing tile to the left - collect the prefix */
        int8_t prefix_start = anchor_col - 1;
        while (prefix_start > 0 && gen.row_letters[prefix_start - 1] != EMPTY_SQUARE) {
            prefix_start--;
        }

        /* Traverse DAWG with existing prefix */
        uint32_t node = dawg_get_root();
        for (int8_t col = prefix_start; col < anchor_col; col++) {
            MachineLetter letter = UNBLANKED(gen.row_letters[col]);
            gen.word[gen.word_len] = PLAYED_THROUGH_MARKER;
            uint8_t tile_score = IS_BLANKED(gen.row_letters[col]) ? 0 : TILE_SCORES[letter];
            gen.main_score += tile_score;
            gen.word_len++;

            node = dawg_follow_arc(node, letter);
            if (node == 0) return;  /* Invalid prefix - can't generate from this anchor */
        }
        gen.word_start = prefix_start;

        /* Extend right only (can't extend left past existing tiles) */
        extend_right(node, anchor_col, anchor_col, 0);
    } else {
        /* No existing prefix - can extend left then right */
        extend_left(dawg_get_root(), anchor_col, left_limit);
    }
}

/*
 * Generate all moves for a single row (or column if dir is vertical).
 */
static void generate_row(uint8_t row, uint8_t dir) {
    cache_row(row, dir);

    /* Find anchors and generate moves */
    uint8_t last_anchor = 0;  /* Left limit for current anchor */

    for (uint8_t col = 0; col < BOARD_DIM; col++) {
        if (gen.row_letters[col] != EMPTY_SQUARE) {
            /* Occupied square - update left limit */
            last_anchor = col + 1;
            continue;
        }

        /* Check if this empty square is an anchor */
        uint8_t is_anchor = 0;

        /* Adjacent to tile above/below (in cross direction)? */
        uint8_t r, c;
        if (dir == DIR_HORIZONTAL) {
            r = row;
            c = col;
            /* Check up and down */
            if ((r > 0 && gen.board->letters[(r-1) * BOARD_DIM + c] != EMPTY_SQUARE) ||
                (r < BOARD_DIM-1 && gen.board->letters[(r+1) * BOARD_DIM + c] != EMPTY_SQUARE)) {
                is_anchor = 1;
            }
        } else {
            /* Vertical - row is actually the column, col is the row position */
            r = col;
            c = row;
            /* Check left and right (which is up/down in original orientation) */
            if ((c > 0 && gen.board->letters[r * BOARD_DIM + c - 1] != EMPTY_SQUARE) ||
                (c < BOARD_DIM-1 && gen.board->letters[r * BOARD_DIM + c + 1] != EMPTY_SQUARE)) {
                is_anchor = 1;
            }
        }

        /* Adjacent to tile on left or right? */
        if (col > 0 && gen.row_letters[col - 1] != EMPTY_SQUARE) {
            is_anchor = 1;
        }
        if (col < BOARD_DIM - 1 && gen.row_letters[col + 1] != EMPTY_SQUARE) {
            is_anchor = 1;
        }

        /* First move: center square is anchor */
        if (gen.board->tiles_played == 0 && col == 7 && row == 7) {
            is_anchor = 1;
        }

        if (is_anchor) {
            generate_anchor(col, last_anchor);
        }
    }
}

/*
 * Generate all legal moves for the given rack.
 */
void generate_moves(const Board *board, const Rack *rack, MoveList *moves) {
    gen.board = board;
    memcpy(&gen.rack, rack, sizeof(Rack));
    gen.moves = moves;

    movelist_init(moves);

    /* Generate for each row (horizontal moves) */
    for (uint8_t row = 0; row < BOARD_DIM; row++) {
        generate_row(row, DIR_HORIZONTAL);
    }

    /* Generate for each column (vertical moves) */
    for (uint8_t col = 0; col < BOARD_DIM; col++) {
        generate_row(col, DIR_VERTICAL);
    }
}
