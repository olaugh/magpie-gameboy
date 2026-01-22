/*
 * Game logic for Game Boy Scrabble
 * Rack, bag, scoring, and game flow
 */

#include "scrabble.h"
#include <string.h>

/* Tile point values (standard Scrabble)
 * Index 0 = blank (0 points), 1-26 = A-Z */
const uint8_t TILE_SCORES[ALPHABET_SIZE] = {
    0,  /* Blank */
    1,  /* A */ 3,  /* B */ 3,  /* C */ 2,  /* D */ 1,  /* E */
    4,  /* F */ 2,  /* G */ 4,  /* H */ 1,  /* I */ 8,  /* J */
    5,  /* K */ 1,  /* L */ 3,  /* M */ 1,  /* N */ 1,  /* O */
    3,  /* P */ 10, /* Q */ 1,  /* R */ 1,  /* S */ 1,  /* T */
    1,  /* U */ 4,  /* V */ 4,  /* W */ 8,  /* X */ 4,  /* Y */
    10  /* Z */
};

/* Tile counts in bag (standard Scrabble)
 * Index 0 = blank (2), 1-26 = A-Z */
const uint8_t TILE_COUNTS[ALPHABET_SIZE] = {
    2,  /* Blank */
    9,  /* A */ 2,  /* B */ 2,  /* C */ 4,  /* D */ 12, /* E */
    2,  /* F */ 3,  /* G */ 2,  /* H */ 9,  /* I */ 1,  /* J */
    1,  /* K */ 4,  /* L */ 2,  /* M */ 6,  /* N */ 8,  /* O */
    2,  /* P */ 1,  /* Q */ 6,  /* R */ 4,  /* S */ 6,  /* T */
    4,  /* U */ 2,  /* V */ 2,  /* W */ 1,  /* X */ 2,  /* Y */
    1   /* Z */
};

/* =========================================
 * Random Number Generator
 * Simple 16-bit xorshift (fast on GB's 8-bit CPU)
 * ========================================= */

static uint16_t rng_state = 12345;

void rng_seed(uint16_t seed) {
    /* Ensure non-zero state */
    rng_state = seed ? seed : 12345;
}

static uint16_t rng_next(void) {
    rng_state ^= rng_state << 7;
    rng_state ^= rng_state >> 9;
    rng_state ^= rng_state << 8;
    return rng_state;
}

/* Random number in range [0, n) */
static uint8_t rng_range(uint8_t n) {
    /* Simple rejection sampling for small n */
    uint16_t r = rng_next();
    return (uint8_t)(((uint16_t)(r & 0xFF) * n) >> 8);
}

/* =========================================
 * Rack Functions
 * ========================================= */

void rack_init(Rack *rack) {
    memset(rack->counts, 0, ALPHABET_SIZE);
    rack->total = 0;
}

void rack_add_tile(Rack *rack, MachineLetter tile) {
    rack->counts[tile]++;
    rack->total++;
}

uint8_t rack_remove_tile(Rack *rack, MachineLetter tile) {
    if (rack->counts[tile] == 0) return 0;
    rack->counts[tile]--;
    rack->total--;
    return 1;
}

uint8_t rack_has_tile(const Rack *rack, MachineLetter tile) {
    return rack->counts[tile] > 0;
}

/* =========================================
 * Bag Functions
 * ========================================= */

void bag_init(Bag *bag) {
    bag->count = 0;

    /* Fill bag with standard tile distribution */
    for (uint8_t letter = 0; letter < ALPHABET_SIZE; letter++) {
        for (uint8_t j = 0; j < TILE_COUNTS[letter]; j++) {
            bag->tiles[bag->count++] = letter;
        }
    }
}

void bag_shuffle(Bag *bag) {
    /* Fisher-Yates shuffle */
    for (uint8_t i = bag->count - 1; i > 0; i--) {
        uint8_t j = rng_range(i + 1);
        MachineLetter tmp = bag->tiles[i];
        bag->tiles[i] = bag->tiles[j];
        bag->tiles[j] = tmp;
    }
}

MachineLetter bag_draw(Bag *bag) {
    if (bag->count == 0) return EMPTY_SQUARE;
    return bag->tiles[--bag->count];
}

void bag_refill_rack(Bag *bag, Rack *rack) {
    while (rack->total < RACK_SIZE && bag->count > 0) {
        MachineLetter tile = bag_draw(bag);
        rack_add_tile(rack, tile);
    }
}

void bag_return_tiles(Bag *bag, const MachineLetter *tiles, uint8_t count) {
    for (uint8_t i = 0; i < count; i++) {
        bag->tiles[bag->count++] = tiles[i];
    }
    bag_shuffle(bag);
}

/* =========================================
 * Scoring
 * ========================================= */

/* Get letter multiplier for a bonus square */
static uint8_t get_letter_mult(uint8_t bonus) {
    if (bonus == BONUS_DL) return 2;
    if (bonus == BONUS_TL) return 3;
    return 1;
}

/* Get word multiplier for a bonus square */
static uint8_t get_word_mult(uint8_t bonus) {
    if (bonus == BONUS_DW || bonus == BONUS_CENTER) return 2;
    if (bonus == BONUS_TW) return 3;
    return 1;
}

/*
 * Score a move on the board
 * Assumes the move is valid and hasn't been applied yet
 */
Score score_move(const Board *board, const Move *move) {
    int16_t main_word_score = 0;
    int16_t cross_word_total = 0;
    uint8_t word_multiplier = 1;
    uint8_t tiles_played = 0;

    uint8_t row = move->row_start;
    uint8_t col = move->col_start;

    for (uint8_t i = 0; i < move->tiles_length; i++) {
        uint8_t idx = row * BOARD_DIM + col;
        MachineLetter tile = move->tiles[i];

        if (tile == PLAYED_THROUGH_MARKER) {
            /* Existing tile - add to main word score, no bonus */
            MachineLetter existing = board->letters[idx];
            uint8_t tile_score = IS_BLANKED(existing) ? 0 : TILE_SCORES[UNBLANKED(existing)];
            main_word_score += tile_score;
        } else {
            /* Fresh tile - apply bonuses */
            tiles_played++;
            uint8_t tile_score = IS_BLANKED(tile) ? 0 : TILE_SCORES[UNBLANKED(tile)];
            uint8_t bonus = GET_BONUS(board, idx);

            uint8_t letter_mult = get_letter_mult(bonus);
            main_word_score += tile_score * letter_mult;
            word_multiplier *= get_word_mult(bonus);

            /* Check for cross-word */
            int16_t cross_score;
            CrossSet cs = board_compute_cross_set(board, row, col,
                                                   move->dir, &cross_score);
            (void)cs;  /* We just need cross_score */

            if (cross_score >= 0) {
                /* There's a cross-word */
                int16_t cross_total = tile_score * letter_mult + cross_score;
                cross_total *= get_word_mult(bonus);
                cross_word_total += cross_total;
            }
        }

        if (move->dir == DIR_HORIZONTAL) {
            col++;
        } else {
            row++;
        }
    }

    Score total = main_word_score * word_multiplier + cross_word_total;

    /* Bingo bonus for using all 7 tiles */
    if (tiles_played == RACK_SIZE) {
        total += 50;
    }

    return total;
}

/* =========================================
 * Game Logic
 * ========================================= */

void game_init(GameState *game) {
    board_init(&game->board);
    bag_init(&game->bag);
    bag_shuffle(&game->bag);

    for (uint8_t p = 0; p < 2; p++) {
        rack_init(&game->players[p].rack);
        game->players[p].score = 0;
        game->players[p].player_num = p;
        bag_refill_rack(&game->bag, &game->players[p].rack);
    }

    game->current_player = 0;
    game->passes = 0;
    game->game_over = 0;
}

/*
 * Play a move
 * Returns 1 if successful
 */
uint8_t game_play_move(GameState *game, const Move *move) {
    if (game->game_over) return 0;

    Player *player = &game->players[game->current_player];

    /* Remove tiles from rack */
    for (uint8_t i = 0; i < move->tiles_length; i++) {
        MachineLetter tile = move->tiles[i];
        if (tile != PLAYED_THROUGH_MARKER) {
            /* For blanked tiles, remove a blank from rack */
            MachineLetter rack_tile = IS_BLANKED(tile) ? BLANK_TILE : tile;
            if (!rack_remove_tile(&player->rack, rack_tile)) {
                return 0;  /* Tile not in rack - invalid move */
            }
        }
    }

    /* Apply move to board */
    board_apply_move(&game->board, move);

    /* Add score */
    player->score += move->score;

    /* Refill rack from bag */
    bag_refill_rack(&game->bag, &player->rack);

    /* Reset pass counter */
    game->passes = 0;

    /* Switch player */
    game->current_player ^= 1;

    /* Check for game over (player emptied rack and bag is empty) */
    if (player->rack.total == 0 && game->bag.count == 0) {
        game->game_over = 1;

        /* Add opponent's remaining tiles to winner, doubled */
        Player *opponent = &game->players[game->current_player];
        int16_t remaining = 0;
        for (uint8_t letter = 0; letter < ALPHABET_SIZE; letter++) {
            remaining += opponent->rack.counts[letter] * TILE_SCORES[letter];
        }
        player->score += remaining * 2;
    }

    return 1;
}

/*
 * Pass turn
 */
void game_pass(GameState *game) {
    if (game->game_over) return;

    game->passes++;
    game->current_player ^= 1;

    /* Game ends after 6 consecutive passes (3 per player) */
    if (game->passes >= 6) {
        game->game_over = 1;

        /* Subtract remaining tiles from each player */
        for (uint8_t p = 0; p < 2; p++) {
            Player *player = &game->players[p];
            int16_t remaining = 0;
            for (uint8_t letter = 0; letter < ALPHABET_SIZE; letter++) {
                remaining += player->rack.counts[letter] * TILE_SCORES[letter];
            }
            player->score -= remaining;
        }
    }
}

/*
 * Exchange tiles
 * Returns 1 if successful
 */
uint8_t game_exchange(GameState *game, const MachineLetter *tiles, uint8_t count) {
    if (game->game_over) return 0;
    if (game->bag.count < RACK_SIZE) return 0;  /* Need 7+ tiles in bag */

    Player *player = &game->players[game->current_player];

    /* Remove tiles from rack */
    for (uint8_t i = 0; i < count; i++) {
        if (!rack_remove_tile(&player->rack, tiles[i])) {
            /* Rollback on failure */
            for (uint8_t j = 0; j < i; j++) {
                rack_add_tile(&player->rack, tiles[j]);
            }
            return 0;
        }
    }

    /* Draw new tiles first */
    bag_refill_rack(&game->bag, &player->rack);

    /* Return exchanged tiles to bag */
    bag_return_tiles(&game->bag, tiles, count);

    /* Counts as a pass for consecutive tracking */
    game->passes++;
    game->current_player ^= 1;

    return 1;
}

uint8_t game_is_over(const GameState *game) {
    return game->game_over;
}
