/*
 * Scrabble for Game Boy
 * Core definitions and data structures
 */

#ifndef SCRABBLE_H
#define SCRABBLE_H

#include <stdint.h>

/* Board dimensions */
#define BOARD_DIM 15
#define BOARD_SIZE (BOARD_DIM * BOARD_DIM)  /* 225 */

/* Rack and tile limits */
#define RACK_SIZE 7
#define MAX_TILES_IN_BAG 100
#define ALPHABET_SIZE 27  /* A-Z + blank */

/* Machine letter encoding */
typedef uint8_t MachineLetter;

enum {
    EMPTY_SQUARE = 0,           /* Empty board square */
    BLANK_TILE = 0,             /* Blank tile in rack/bag */
    BLANK_MASK = 0x80,          /* Bit set on blanked letters on board */
    UNBLANK_MASK = 0x7F,        /* Mask to get unblanked letter */
    PLAYED_THROUGH_MARKER = 0xFF /* Marker for played-through tiles in Move */
};

/* Letter macros */
#define ML_A 1
#define ML_Z 26

#define IS_BLANKED(ml) ((ml) & BLANK_MASK)
#define UNBLANKED(ml) ((ml) & UNBLANK_MASK)
#define BLANKED(ml) ((ml) | BLANK_MASK)

/* Direction */
#define DIR_HORIZONTAL 0
#define DIR_VERTICAL 1

/* Bonus square types - packed into nibbles */
typedef enum {
    BONUS_NONE = 0,
    BONUS_DL = 1,    /* Double letter */
    BONUS_TL = 2,    /* Triple letter */
    BONUS_DW = 3,    /* Double word */
    BONUS_TW = 4,    /* Triple word */
    BONUS_CENTER = 5 /* Center star (also DW) */
} BonusType;

/* Cross-set: bitmap of valid letters for a square (bits 1-26 for A-Z) */
typedef uint32_t CrossSet;
#define TRIVIAL_CROSS_SET 0x07FFFFFE  /* All letters valid (bits 1-26) */
#define EMPTY_CROSS_SET 0

/* Score type */
typedef int16_t Score;

/*
 * Board state
 * Single view (no Genesis SoA optimization needed on GB)
 * Row-major: index = row * 15 + col
 */
typedef struct {
    uint8_t letters[BOARD_SIZE];     /* Tiles on board (0 = empty) */
    uint8_t bonuses[113];            /* Bonus squares, nibble-packed */
    uint8_t tiles_played;            /* Total tiles on board */
} Board;

/* Bonus access macros for nibble-packed storage */
#define GET_BONUS(board, idx) \
    (((idx) & 1) ? ((board)->bonuses[(idx) >> 1] >> 4) : ((board)->bonuses[(idx) >> 1] & 0x0F))

#define SET_BONUS(board, idx, val) \
    do { \
        uint8_t *p = &(board)->bonuses[(idx) >> 1]; \
        if ((idx) & 1) *p = (*p & 0x0F) | ((val) << 4); \
        else *p = (*p & 0xF0) | (val); \
    } while(0)

/* Player rack - count-based for efficient lookup */
typedef struct {
    uint8_t counts[ALPHABET_SIZE];  /* Count of each letter (0=blank, 1-26=A-Z) */
    uint8_t total;                   /* Total tiles in rack */
} Rack;

/* Tile bag */
typedef struct {
    MachineLetter tiles[MAX_TILES_IN_BAG];
    uint8_t count;
} Bag;

/* A move */
#define MAX_MOVE_TILES 15

typedef struct {
    Score score;              /* Points scored */
    uint8_t row_start;        /* Starting row */
    uint8_t col_start;        /* Starting column */
    uint8_t tiles_played;     /* Number of fresh tiles placed */
    uint8_t tiles_length;     /* Total length of word on board */
    uint8_t dir;              /* DIR_HORIZONTAL or DIR_VERTICAL */
    MachineLetter tiles[MAX_MOVE_TILES];  /* Tiles in word (PLAYED_THROUGH_MARKER for existing) */
} Move;

/* Move list - top N moves only */
#define MAX_MOVES 20

typedef struct {
    Move moves[MAX_MOVES];
    uint8_t count;
    Score min_score;          /* Minimum score in list (for quick rejection) */
} MoveList;

/* Player state */
typedef struct {
    Rack rack;
    Score score;
    uint8_t player_num;       /* 0 or 1 */
} Player;

/* Game state */
typedef struct {
    Board board;
    Player players[2];
    Bag bag;
    uint8_t current_player;
    uint8_t passes;           /* Consecutive passes */
    uint8_t game_over;
} GameState;

/* Tile scores (standard Scrabble values) */
extern const uint8_t TILE_SCORES[ALPHABET_SIZE];

/* Tile distribution (standard Scrabble) */
extern const uint8_t TILE_COUNTS[ALPHABET_SIZE];

/* =========================================
 * Function prototypes
 * ========================================= */

/* Board functions (board.c) */
void board_init(Board *board);
void board_place_tile(Board *board, uint8_t row, uint8_t col, MachineLetter tile);
MachineLetter board_get_tile(const Board *board, uint8_t row, uint8_t col);
uint8_t board_is_empty(const Board *board, uint8_t row, uint8_t col);
void board_apply_move(Board *board, const Move *move);

/* Cross-set computation (board.c) */
CrossSet board_compute_cross_set(const Board *board, uint8_t row, uint8_t col,
                                  uint8_t dir, int16_t *cross_score);

/* Rack functions (game.c) */
void rack_init(Rack *rack);
void rack_add_tile(Rack *rack, MachineLetter tile);
uint8_t rack_remove_tile(Rack *rack, MachineLetter tile);
uint8_t rack_has_tile(const Rack *rack, MachineLetter tile);

/* Bag functions (game.c) */
void bag_init(Bag *bag);
void bag_shuffle(Bag *bag);
MachineLetter bag_draw(Bag *bag);
void bag_refill_rack(Bag *bag, Rack *rack);
void bag_return_tiles(Bag *bag, const MachineLetter *tiles, uint8_t count);

/* Move generation (movegen.c) */
void generate_moves(const Board *board, const Rack *rack, MoveList *moves);
void movelist_init(MoveList *moves);
void movelist_insert(MoveList *moves, const Move *move);

/* Scoring (game.c) */
Score score_move(const Board *board, const Move *move);

/* Game logic (game.c) */
void game_init(GameState *game);
uint8_t game_play_move(GameState *game, const Move *move);
void game_pass(GameState *game);
uint8_t game_exchange(GameState *game, const MachineLetter *tiles, uint8_t count);
uint8_t game_is_over(const GameState *game);

/* RNG (game.c) */
void rng_seed(uint16_t seed);

#endif /* SCRABBLE_H */
