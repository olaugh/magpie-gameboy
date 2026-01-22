/*
 * Graphics and display for Game Boy Scrabble
 *
 * Uses the Game Boy's tile-based PPU with:
 * - 6x6 pixel tiles for the board (using 8x8 hardware tiles)
 * - Background layer for board and UI
 * - Sprites for cursor and animated elements
 */

#include "graphics.h"
#include "hardware.h"
#include <string.h>

/*
 * Tile indices in VRAM:
 * 0-25: Letters A-Z (6x6 in 8x8 tile)
 * 26: Blank tile (displayed as space or underscore)
 * 27-31: Bonus square graphics (DL, TL, DW, TW, center)
 * 32: Empty square
 * 33-42: Digits 0-9
 * 43-52: More punctuation/symbols as needed
 */

#define VRAM_TILE_A      0
#define VRAM_TILE_BLANK  26
#define VRAM_TILE_DL     27
#define VRAM_TILE_TL     28
#define VRAM_TILE_DW     29
#define VRAM_TILE_TW     30
#define VRAM_TILE_CENTER 31
#define VRAM_TILE_EMPTY  32
#define VRAM_TILE_0      33
#define VRAM_TILE_CURSOR 43
#define VRAM_TILE_SPACE  44

/*
 * 6x6 font data for letters A-Z.
 * Stored as 8x8 tiles with 6x6 content in top-left.
 * Each tile is 16 bytes (2 bytes per row, 8 rows).
 *
 * Font tiles are generated procedurally in gfx_init() from
 * the mini_font[] bitmap data below, so this array is unused.
 */

/* Simple 5x5 font bitmap (1 bit per pixel) for letters A-Z */
static const uint8_t mini_font[26][5] = {
    {0x0E, 0x11, 0x1F, 0x11, 0x11}, /* A */
    {0x1E, 0x11, 0x1E, 0x11, 0x1E}, /* B */
    {0x0F, 0x10, 0x10, 0x10, 0x0F}, /* C */
    {0x1E, 0x11, 0x11, 0x11, 0x1E}, /* D */
    {0x1F, 0x10, 0x1E, 0x10, 0x1F}, /* E */
    {0x1F, 0x10, 0x1E, 0x10, 0x10}, /* F */
    {0x0F, 0x10, 0x13, 0x11, 0x0F}, /* G */
    {0x11, 0x11, 0x1F, 0x11, 0x11}, /* H */
    {0x0E, 0x04, 0x04, 0x04, 0x0E}, /* I */
    {0x01, 0x01, 0x01, 0x11, 0x0E}, /* J */
    {0x11, 0x12, 0x1C, 0x12, 0x11}, /* K */
    {0x10, 0x10, 0x10, 0x10, 0x1F}, /* L */
    {0x11, 0x1B, 0x15, 0x11, 0x11}, /* M */
    {0x11, 0x19, 0x15, 0x13, 0x11}, /* N */
    {0x0E, 0x11, 0x11, 0x11, 0x0E}, /* O */
    {0x1E, 0x11, 0x1E, 0x10, 0x10}, /* P */
    {0x0E, 0x11, 0x15, 0x12, 0x0D}, /* Q */
    {0x1E, 0x11, 0x1E, 0x12, 0x11}, /* R */
    {0x0F, 0x10, 0x0E, 0x01, 0x1E}, /* S */
    {0x1F, 0x04, 0x04, 0x04, 0x04}, /* T */
    {0x11, 0x11, 0x11, 0x11, 0x0E}, /* U */
    {0x11, 0x11, 0x11, 0x0A, 0x04}, /* V */
    {0x11, 0x11, 0x15, 0x1B, 0x11}, /* W */
    {0x11, 0x0A, 0x04, 0x0A, 0x11}, /* X */
    {0x11, 0x0A, 0x04, 0x04, 0x04}, /* Y */
    {0x1F, 0x02, 0x04, 0x08, 0x1F}, /* Z */
};

/* Digit font 0-9 */
static const uint8_t digit_font[10][5] = {
    {0x0E, 0x11, 0x11, 0x11, 0x0E}, /* 0 */
    {0x04, 0x0C, 0x04, 0x04, 0x0E}, /* 1 */
    {0x0E, 0x01, 0x0E, 0x10, 0x1F}, /* 2 */
    {0x1E, 0x01, 0x0E, 0x01, 0x1E}, /* 3 */
    {0x11, 0x11, 0x1F, 0x01, 0x01}, /* 4 */
    {0x1F, 0x10, 0x1E, 0x01, 0x1E}, /* 5 */
    {0x0F, 0x10, 0x1E, 0x11, 0x0E}, /* 6 */
    {0x1F, 0x01, 0x02, 0x04, 0x04}, /* 7 */
    {0x0E, 0x11, 0x0E, 0x11, 0x0E}, /* 8 */
    {0x0E, 0x11, 0x0F, 0x01, 0x0E}, /* 9 */
};

/*
 * Convert 1-bit font data to 2bpp tile format.
 * Places the font in the upper-left of an 8x8 tile with padding.
 */
static void create_tile_from_font(uint8_t *dest, const uint8_t *font_5x5,
                                   uint8_t fg_color, uint8_t bg_color) {
    /* Clear tile (16 bytes for 8x8 2bpp) */
    memset(dest, 0, 16);

    for (uint8_t y = 0; y < 5; y++) {
        uint8_t row = font_5x5[y];
        uint8_t lo = 0, hi = 0;

        for (uint8_t x = 0; x < 5; x++) {
            uint8_t bit = (row >> (4 - x)) & 1;
            uint8_t color = bit ? fg_color : bg_color;

            /* GB 2bpp format: two planes interleaved */
            if (color & 1) lo |= (0x80 >> x);
            if (color & 2) hi |= (0x80 >> x);
        }

        /* Fill remaining 3 columns with background */
        for (uint8_t x = 5; x < 8; x++) {
            if (bg_color & 1) lo |= (0x80 >> x);
            if (bg_color & 2) hi |= (0x80 >> x);
        }

        dest[y * 2] = lo;
        dest[y * 2 + 1] = hi;
    }

    /* Fill remaining 3 rows with background */
    for (uint8_t y = 5; y < 8; y++) {
        uint8_t fill = 0;
        if (bg_color & 1) fill = 0xFF;
        dest[y * 2] = fill;
        fill = 0;
        if (bg_color & 2) fill = 0xFF;
        dest[y * 2 + 1] = fill;
    }
}

/*
 * Create a solid colored tile.
 */
static void create_solid_tile(uint8_t *dest, uint8_t color) {
    uint8_t lo = (color & 1) ? 0xFF : 0x00;
    uint8_t hi = (color & 2) ? 0xFF : 0x00;

    for (uint8_t i = 0; i < 8; i++) {
        dest[i * 2] = lo;
        dest[i * 2 + 1] = hi;
    }
}

/*
 * Create a bonus square tile with a symbol.
 */
static void create_bonus_tile(uint8_t *dest, uint8_t bonus_type) {
    uint8_t bg_color, fg_color;

    switch (bonus_type) {
        case BONUS_DL:
            bg_color = COLOR_LIGHT;
            fg_color = COLOR_DARK;
            break;
        case BONUS_TL:
            bg_color = COLOR_DARK;
            fg_color = COLOR_WHITE;
            break;
        case BONUS_DW:
            bg_color = COLOR_LIGHT;
            fg_color = COLOR_BLACK;
            break;
        case BONUS_TW:
            bg_color = COLOR_DARK;
            fg_color = COLOR_WHITE;
            break;
        case BONUS_CENTER:
            bg_color = COLOR_LIGHT;
            fg_color = COLOR_BLACK;
            break;
        default:
            bg_color = COLOR_WHITE;
            fg_color = COLOR_BLACK;
    }

    /* Simple star pattern for bonus squares */
    static const uint8_t star_pattern[5] = {
        0x04, /* ..X.. */
        0x1F, /* XXXXX */
        0x0E, /* .XXX. */
        0x1F, /* XXXXX */
        0x04, /* ..X.. */
    };

    create_tile_from_font(dest, star_pattern, fg_color, bg_color);
}

/*
 * Initialize graphics system.
 */
void gfx_init(void) {
    /* Wait for VBlank before touching LCD */
    while (LY_REG < 144);

    /* Turn off LCD for safe VRAM access */
    LCDC_REG = 0;

    /* Set up palette (4 shades of gray) */
    BGP_REG = 0xE4;   /* 11 10 01 00 = black, dark, light, white */
    OBP0_REG = 0xE4;
    OBP1_REG = 0xE4;

    /* Generate letter tiles (A-Z) */
    uint8_t tile_buf[16];
    for (uint8_t i = 0; i < 26; i++) {
        create_tile_from_font(tile_buf, mini_font[i], COLOR_BLACK, COLOR_WHITE);
        memcpy(&VRAM_TILES_0[(VRAM_TILE_A + i) * 16], tile_buf, 16);
    }

    /* Blank tile (underscore or space) */
    create_solid_tile(tile_buf, COLOR_WHITE);
    memcpy(&VRAM_TILES_0[VRAM_TILE_BLANK * 16], tile_buf, 16);

    /* Bonus tiles */
    create_bonus_tile(tile_buf, BONUS_DL);
    memcpy(&VRAM_TILES_0[VRAM_TILE_DL * 16], tile_buf, 16);

    create_bonus_tile(tile_buf, BONUS_TL);
    memcpy(&VRAM_TILES_0[VRAM_TILE_TL * 16], tile_buf, 16);

    create_bonus_tile(tile_buf, BONUS_DW);
    memcpy(&VRAM_TILES_0[VRAM_TILE_DW * 16], tile_buf, 16);

    create_bonus_tile(tile_buf, BONUS_TW);
    memcpy(&VRAM_TILES_0[VRAM_TILE_TW * 16], tile_buf, 16);

    create_bonus_tile(tile_buf, BONUS_CENTER);
    memcpy(&VRAM_TILES_0[VRAM_TILE_CENTER * 16], tile_buf, 16);

    /* Empty square */
    create_solid_tile(tile_buf, COLOR_WHITE);
    memcpy(&VRAM_TILES_0[VRAM_TILE_EMPTY * 16], tile_buf, 16);

    /* Digit tiles (0-9) */
    for (uint8_t i = 0; i < 10; i++) {
        create_tile_from_font(tile_buf, digit_font[i], COLOR_BLACK, COLOR_WHITE);
        memcpy(&VRAM_TILES_0[(VRAM_TILE_0 + i) * 16], tile_buf, 16);
    }

    /* Cursor tile (inverted or highlighted) */
    static const uint8_t cursor_pattern[5] = {
        0x1F, 0x11, 0x11, 0x11, 0x1F  /* Box outline */
    };
    create_tile_from_font(tile_buf, cursor_pattern, COLOR_BLACK, COLOR_LIGHT);
    memcpy(&VRAM_TILES_0[VRAM_TILE_CURSOR * 16], tile_buf, 16);

    /* Space tile */
    create_solid_tile(tile_buf, COLOR_WHITE);
    memcpy(&VRAM_TILES_0[VRAM_TILE_SPACE * 16], tile_buf, 16);

    /* Clear background map */
    memset(VRAM_MAP_0, VRAM_TILE_SPACE, 32 * 32);

    /* Set scroll to 0 */
    SCX_REG = 0;
    SCY_REG = 0;

    /* Enable LCD with background */
    LCDC_REG = LCDC_ON | LCDC_BG_ON | LCDC_TILE_SEL;
}

/*
 * Get VRAM tile index for a board square.
 */
static uint8_t get_tile_index(MachineLetter letter, uint8_t bonus) {
    if (letter == EMPTY_SQUARE) {
        /* Show bonus square type */
        switch (bonus) {
            case BONUS_DL: return VRAM_TILE_DL;
            case BONUS_TL: return VRAM_TILE_TL;
            case BONUS_DW: return VRAM_TILE_DW;
            case BONUS_TW: return VRAM_TILE_TW;
            case BONUS_CENTER: return VRAM_TILE_CENTER;
            default: return VRAM_TILE_EMPTY;
        }
    } else {
        /* Letter tile (handle blanks) */
        MachineLetter l = UNBLANKED(letter);
        if (l >= ML_A && l <= ML_Z) {
            return VRAM_TILE_A + l - 1;
        }
        return VRAM_TILE_BLANK;
    }
}

/*
 * Draw a single board tile.
 * With 6x6 tiles we use one background tile per board square.
 * Board starts at BG map position (0,0).
 */
void gfx_draw_tile(uint8_t row, uint8_t col, MachineLetter letter, uint8_t bonus) {
    /* Wait for safe VRAM access (VBlank or HBlank) */
    while ((STAT_REG & 0x03) != 0 && (STAT_REG & 0x03) != 1);

    uint8_t tile_idx = get_tile_index(letter, bonus);
    VRAM_MAP_0[row * 32 + col] = tile_idx;
}

/*
 * Draw the entire board.
 * Board is 15x15 tiles starting at BG position (0,0).
 */
void gfx_draw_board(const Board *board) {
    for (uint8_t row = 0; row < BOARD_DIM; row++) {
        for (uint8_t col = 0; col < BOARD_DIM; col++) {
            uint8_t idx = row * BOARD_DIM + col;
            MachineLetter letter = board->letters[idx];
            uint8_t bonus = GET_BONUS(board, idx);
            gfx_draw_tile(row, col, letter, bonus);
        }
    }
}

/*
 * Draw cursor highlight.
 * Uses sprite overlay for cursor.
 */
void gfx_draw_cursor(const CursorState *cursor) {
    /* For now, just redraw the tile with inverted colors */
    /* A full implementation would use sprites */
    (void)cursor;
}

/*
 * Clear cursor highlight.
 */
void gfx_clear_cursor(const CursorState *cursor) {
    (void)cursor;
}

/*
 * Draw player rack in the bottom area.
 */
void gfx_draw_rack(const Rack *rack, uint8_t selected) {
    /* Draw rack tiles at row 17 (below board) */
    uint8_t rack_row = 17;
    uint8_t rack_col = 0;

    /* First, clear the rack area */
    for (uint8_t i = 0; i < RACK_SIZE; i++) {
        VRAM_MAP_0[rack_row * 32 + rack_col + i] = VRAM_TILE_SPACE;
    }

    /* Draw tiles from rack counts */
    uint8_t pos = 0;
    for (uint8_t letter = 0; letter < ALPHABET_SIZE && pos < RACK_SIZE; letter++) {
        for (uint8_t count = 0; count < rack->counts[letter] && pos < RACK_SIZE; count++) {
            uint8_t tile_idx;
            if (letter == BLANK_TILE) {
                tile_idx = VRAM_TILE_BLANK;
            } else {
                tile_idx = VRAM_TILE_A + letter - 1;
            }

            /* Highlight selected tile */
            if (pos == selected) {
                /* Could use different tile or sprite overlay */
            }

            VRAM_MAP_0[rack_row * 32 + rack_col + pos] = tile_idx;
            pos++;
        }
    }
}

/*
 * Draw sidebar with scores and info.
 * Sidebar starts at BG column 16.
 */
void gfx_draw_sidebar(const GameState *game) {
    /* Player 1 score at row 0, col 16 */
    gfx_draw_string(16, 0, "P1");
    gfx_draw_number(16, 1, game->players[0].score);

    /* Player 2 score at row 3, col 16 */
    gfx_draw_string(16, 3, "P2");
    gfx_draw_number(16, 4, game->players[1].score);

    /* Tiles remaining */
    gfx_draw_string(16, 6, "BAG");
    gfx_draw_number(16, 7, game->bag.count);

    /* Current player indicator */
    gfx_draw_string(16, 9, game->current_player == 0 ? ">P1" : ">P2");
}

/*
 * Draw a number at BG position.
 */
void gfx_draw_number(uint8_t x, uint8_t y, int16_t number) {
    char buf[8];
    uint8_t pos = 0;

    if (number < 0) {
        buf[pos++] = '-';
        number = -number;
    }

    /* Convert to string (reversed) */
    char temp[6];
    uint8_t len = 0;
    if (number == 0) {
        temp[len++] = '0';
    } else {
        while (number > 0 && len < 6) {
            temp[len++] = '0' + (number % 10);
            number /= 10;
        }
    }

    /* Reverse into buf */
    while (len > 0) {
        buf[pos++] = temp[--len];
    }
    buf[pos] = '\0';

    gfx_draw_string(x, y, buf);
}

/*
 * Draw a string at BG position.
 */
void gfx_draw_string(uint8_t x, uint8_t y, const char *str) {
    while (*str && x < 32) {
        char c = *str++;
        uint8_t tile_idx;

        if (c >= 'A' && c <= 'Z') {
            tile_idx = VRAM_TILE_A + (c - 'A');
        } else if (c >= 'a' && c <= 'z') {
            tile_idx = VRAM_TILE_A + (c - 'a');
        } else if (c >= '0' && c <= '9') {
            tile_idx = VRAM_TILE_0 + (c - '0');
        } else if (c == '>') {
            tile_idx = VRAM_TILE_CURSOR;
        } else {
            tile_idx = VRAM_TILE_SPACE;
        }

        VRAM_MAP_0[y * 32 + x] = tile_idx;
        x++;
    }
}

/*
 * Show thinking indicator.
 */
void gfx_show_thinking(void) {
    gfx_draw_string(16, 11, "THINK");
}

/*
 * Clear thinking indicator.
 */
void gfx_clear_thinking(void) {
    gfx_draw_string(16, 11, "     ");
}

/*
 * Update display (currently a no-op since we write directly to VRAM).
 */
void gfx_update(void) {
    /* Could implement double-buffering here if needed */
}

/*
 * Wait for VBlank.
 */
void gfx_vsync(void) {
    while (LY_REG >= 144);  /* Wait for VBlank to end */
    while (LY_REG < 144);   /* Wait for VBlank to start */
}
