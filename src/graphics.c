/*
 * Graphics and display for Game Boy Scrabble
 *
 * Uses the Game Boy's tile-based PPU with:
 * - 8x8 pixel tiles using IBM VGA font
 * - Background layer for board and UI
 * - Sprites for cursor and animated elements
 */

#include "graphics.h"
#include "hardware.h"
#include <string.h>

/* GBDK VBlank sync function - waits for VBlank ISR to complete */
extern void wait_vbl_done(void);

/*
 * Tile indices in VRAM:
 * 0-25: Letters A-Z
 * 26: Blank tile (displayed as ?)
 * 27-30: Bonus square graphics (DL=', TL=", DW=-, TW==)
 * 31: Center star
 * 32: Empty square
 * 33-42: Digits 0-9
 * 43: Cursor
 * 44: Space
 * 45: Arrow
 */

#define VRAM_TILE_A      0
#define VRAM_TILE_BLANK  26
#define VRAM_TILE_DL     27   /* ' */
#define VRAM_TILE_TL     28   /* " */
#define VRAM_TILE_DW     29   /* - */
#define VRAM_TILE_TW     30   /* = */
#define VRAM_TILE_CENTER 31
#define VRAM_TILE_EMPTY  32
#define VRAM_TILE_0      33
#define VRAM_TILE_CURSOR 43
#define VRAM_TILE_SPACE  44
#define VRAM_TILE_ARROW  45

/*
 * IBM VGA 8x8 font (CP437) - 96 printable characters starting from space (32)
 * Each character is 8 bytes, one byte per row, MSB is leftmost pixel.
 */
static const uint8_t ibm_font[96][8] = {
    /* ' ' */ {0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00},
    /* '!' */ {0x18, 0x3C, 0x3C, 0x18, 0x18, 0x00, 0x18, 0x00},
    /* '"' */ {0x6C, 0x6C, 0x24, 0x00, 0x00, 0x00, 0x00, 0x00},
    /* '#' */ {0x6C, 0x6C, 0xFE, 0x6C, 0xFE, 0x6C, 0x6C, 0x00},
    /* '$' */ {0x18, 0x7E, 0xC0, 0x7C, 0x06, 0xFC, 0x18, 0x00},
    /* '%' */ {0x00, 0xC6, 0xCC, 0x18, 0x30, 0x66, 0xC6, 0x00},
    /* '&' */ {0x38, 0x6C, 0x38, 0x76, 0xDC, 0xCC, 0x76, 0x00},
    /* "'" */ {0x18, 0x18, 0x30, 0x00, 0x00, 0x00, 0x00, 0x00},
    /* '(' */ {0x0C, 0x18, 0x30, 0x30, 0x30, 0x18, 0x0C, 0x00},
    /* ')' */ {0x30, 0x18, 0x0C, 0x0C, 0x0C, 0x18, 0x30, 0x00},
    /* '*' */ {0x00, 0x66, 0x3C, 0xFF, 0x3C, 0x66, 0x00, 0x00},
    /* '+' */ {0x00, 0x18, 0x18, 0x7E, 0x18, 0x18, 0x00, 0x00},
    /* ',' */ {0x00, 0x00, 0x00, 0x00, 0x00, 0x18, 0x18, 0x30},
    /* '-' */ {0x00, 0x00, 0x00, 0x7E, 0x00, 0x00, 0x00, 0x00},
    /* '.' */ {0x00, 0x00, 0x00, 0x00, 0x00, 0x18, 0x18, 0x00},
    /* '/' */ {0x06, 0x0C, 0x18, 0x30, 0x60, 0xC0, 0x80, 0x00},
    /* '0' */ {0x7C, 0xCE, 0xDE, 0xF6, 0xE6, 0xC6, 0x7C, 0x00},
    /* '1' */ {0x18, 0x38, 0x18, 0x18, 0x18, 0x18, 0x7E, 0x00},
    /* '2' */ {0x7C, 0xC6, 0x06, 0x7C, 0xC0, 0xC0, 0xFE, 0x00},
    /* '3' */ {0xFC, 0x06, 0x06, 0x3C, 0x06, 0x06, 0xFC, 0x00},
    /* '4' */ {0x0C, 0xCC, 0xCC, 0xCC, 0xFE, 0x0C, 0x0C, 0x00},
    /* '5' */ {0xFE, 0xC0, 0xFC, 0x06, 0x06, 0xC6, 0x7C, 0x00},
    /* '6' */ {0x7C, 0xC0, 0xC0, 0xFC, 0xC6, 0xC6, 0x7C, 0x00},
    /* '7' */ {0xFE, 0x06, 0x06, 0x0C, 0x18, 0x30, 0x30, 0x00},
    /* '8' */ {0x7C, 0xC6, 0xC6, 0x7C, 0xC6, 0xC6, 0x7C, 0x00},
    /* '9' */ {0x7C, 0xC6, 0xC6, 0x7E, 0x06, 0x06, 0x7C, 0x00},
    /* ':' */ {0x00, 0x18, 0x18, 0x00, 0x00, 0x18, 0x18, 0x00},
    /* ';' */ {0x00, 0x18, 0x18, 0x00, 0x00, 0x18, 0x18, 0x30},
    /* '<' */ {0x0C, 0x18, 0x30, 0x60, 0x30, 0x18, 0x0C, 0x00},
    /* '=' */ {0x00, 0x00, 0x7E, 0x00, 0x7E, 0x00, 0x00, 0x00},
    /* '>' */ {0x60, 0x30, 0x18, 0x0C, 0x18, 0x30, 0x60, 0x00},
    /* '?' */ {0x3C, 0x66, 0x0C, 0x18, 0x18, 0x00, 0x18, 0x00},
    /* '@' */ {0x7C, 0xC6, 0xDE, 0xDE, 0xDE, 0xC0, 0x7C, 0x00},
    /* 'A' */ {0x38, 0x6C, 0xC6, 0xC6, 0xFE, 0xC6, 0xC6, 0x00},
    /* 'B' */ {0xFC, 0xC6, 0xC6, 0xFC, 0xC6, 0xC6, 0xFC, 0x00},
    /* 'C' */ {0x7C, 0xC6, 0xC0, 0xC0, 0xC0, 0xC6, 0x7C, 0x00},
    /* 'D' */ {0xF8, 0xCC, 0xC6, 0xC6, 0xC6, 0xCC, 0xF8, 0x00},
    /* 'E' */ {0xFE, 0xC0, 0xC0, 0xF8, 0xC0, 0xC0, 0xFE, 0x00},
    /* 'F' */ {0xFE, 0xC0, 0xC0, 0xF8, 0xC0, 0xC0, 0xC0, 0x00},
    /* 'G' */ {0x7C, 0xC6, 0xC0, 0xCE, 0xC6, 0xC6, 0x7E, 0x00},
    /* 'H' */ {0xC6, 0xC6, 0xC6, 0xFE, 0xC6, 0xC6, 0xC6, 0x00},
    /* 'I' */ {0x7E, 0x18, 0x18, 0x18, 0x18, 0x18, 0x7E, 0x00},
    /* 'J' */ {0x06, 0x06, 0x06, 0x06, 0xC6, 0xC6, 0x7C, 0x00},
    /* 'K' */ {0xC6, 0xCC, 0xD8, 0xF0, 0xD8, 0xCC, 0xC6, 0x00},
    /* 'L' */ {0xC0, 0xC0, 0xC0, 0xC0, 0xC0, 0xC0, 0xFE, 0x00},
    /* 'M' */ {0xC6, 0xEE, 0xFE, 0xFE, 0xD6, 0xC6, 0xC6, 0x00},
    /* 'N' */ {0xC6, 0xE6, 0xF6, 0xDE, 0xCE, 0xC6, 0xC6, 0x00},
    /* 'O' */ {0x7C, 0xC6, 0xC6, 0xC6, 0xC6, 0xC6, 0x7C, 0x00},
    /* 'P' */ {0xFC, 0xC6, 0xC6, 0xFC, 0xC0, 0xC0, 0xC0, 0x00},
    /* 'Q' */ {0x7C, 0xC6, 0xC6, 0xC6, 0xD6, 0xDE, 0x7C, 0x06},
    /* 'R' */ {0xFC, 0xC6, 0xC6, 0xFC, 0xD8, 0xCC, 0xC6, 0x00},
    /* 'S' */ {0x7C, 0xC6, 0xC0, 0x7C, 0x06, 0xC6, 0x7C, 0x00},
    /* 'T' */ {0x7E, 0x18, 0x18, 0x18, 0x18, 0x18, 0x18, 0x00},
    /* 'U' */ {0xC6, 0xC6, 0xC6, 0xC6, 0xC6, 0xC6, 0x7C, 0x00},
    /* 'V' */ {0xC6, 0xC6, 0xC6, 0xC6, 0x6C, 0x38, 0x10, 0x00},
    /* 'W' */ {0xC6, 0xC6, 0xD6, 0xFE, 0xFE, 0xEE, 0xC6, 0x00},
    /* 'X' */ {0xC6, 0xC6, 0x6C, 0x38, 0x6C, 0xC6, 0xC6, 0x00},
    /* 'Y' */ {0x66, 0x66, 0x66, 0x3C, 0x18, 0x18, 0x18, 0x00},
    /* 'Z' */ {0xFE, 0x06, 0x0C, 0x18, 0x30, 0x60, 0xFE, 0x00},
    /* '[' */ {0x3C, 0x30, 0x30, 0x30, 0x30, 0x30, 0x3C, 0x00},
    /* '\\' */ {0xC0, 0x60, 0x30, 0x18, 0x0C, 0x06, 0x02, 0x00},
    /* ']' */ {0x3C, 0x0C, 0x0C, 0x0C, 0x0C, 0x0C, 0x3C, 0x00},
    /* '^' */ {0x10, 0x38, 0x6C, 0xC6, 0x00, 0x00, 0x00, 0x00},
    /* '_' */ {0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0xFE},
    /* '`' */ {0x18, 0x18, 0x0C, 0x00, 0x00, 0x00, 0x00, 0x00},
    /* 'a' */ {0x00, 0x00, 0x7C, 0x06, 0x7E, 0xC6, 0x7E, 0x00},
    /* 'b' */ {0xC0, 0xC0, 0xFC, 0xC6, 0xC6, 0xC6, 0xFC, 0x00},
    /* 'c' */ {0x00, 0x00, 0x7C, 0xC6, 0xC0, 0xC6, 0x7C, 0x00},
    /* 'd' */ {0x06, 0x06, 0x7E, 0xC6, 0xC6, 0xC6, 0x7E, 0x00},
    /* 'e' */ {0x00, 0x00, 0x7C, 0xC6, 0xFE, 0xC0, 0x7C, 0x00},
    /* 'f' */ {0x1C, 0x36, 0x30, 0x7C, 0x30, 0x30, 0x30, 0x00},
    /* 'g' */ {0x00, 0x00, 0x7E, 0xC6, 0xC6, 0x7E, 0x06, 0x7C},
    /* 'h' */ {0xC0, 0xC0, 0xFC, 0xC6, 0xC6, 0xC6, 0xC6, 0x00},
    /* 'i' */ {0x18, 0x00, 0x38, 0x18, 0x18, 0x18, 0x3C, 0x00},
    /* 'j' */ {0x06, 0x00, 0x06, 0x06, 0x06, 0xC6, 0xC6, 0x7C},
    /* 'k' */ {0xC0, 0xC0, 0xCC, 0xD8, 0xF0, 0xD8, 0xCC, 0x00},
    /* 'l' */ {0x38, 0x18, 0x18, 0x18, 0x18, 0x18, 0x3C, 0x00},
    /* 'm' */ {0x00, 0x00, 0xEC, 0xFE, 0xD6, 0xD6, 0xC6, 0x00},
    /* 'n' */ {0x00, 0x00, 0xFC, 0xC6, 0xC6, 0xC6, 0xC6, 0x00},
    /* 'o' */ {0x00, 0x00, 0x7C, 0xC6, 0xC6, 0xC6, 0x7C, 0x00},
    /* 'p' */ {0x00, 0x00, 0xFC, 0xC6, 0xC6, 0xFC, 0xC0, 0xC0},
    /* 'q' */ {0x00, 0x00, 0x7E, 0xC6, 0xC6, 0x7E, 0x06, 0x06},
    /* 'r' */ {0x00, 0x00, 0xDC, 0xE6, 0xC0, 0xC0, 0xC0, 0x00},
    /* 's' */ {0x00, 0x00, 0x7E, 0xC0, 0x7C, 0x06, 0xFC, 0x00},
    /* 't' */ {0x30, 0x30, 0x7C, 0x30, 0x30, 0x36, 0x1C, 0x00},
    /* 'u' */ {0x00, 0x00, 0xC6, 0xC6, 0xC6, 0xC6, 0x7E, 0x00},
    /* 'v' */ {0x00, 0x00, 0xC6, 0xC6, 0xC6, 0x6C, 0x38, 0x00},
    /* 'w' */ {0x00, 0x00, 0xC6, 0xD6, 0xD6, 0xFE, 0x6C, 0x00},
    /* 'x' */ {0x00, 0x00, 0xC6, 0x6C, 0x38, 0x6C, 0xC6, 0x00},
    /* 'y' */ {0x00, 0x00, 0xC6, 0xC6, 0xC6, 0x7E, 0x06, 0x7C},
    /* 'z' */ {0x00, 0x00, 0xFE, 0x0C, 0x38, 0x60, 0xFE, 0x00},
    /* '{' */ {0x0E, 0x18, 0x18, 0x70, 0x18, 0x18, 0x0E, 0x00},
    /* '|' */ {0x18, 0x18, 0x18, 0x18, 0x18, 0x18, 0x18, 0x00},
    /* '}' */ {0x70, 0x18, 0x18, 0x0E, 0x18, 0x18, 0x70, 0x00},
    /* '~' */ {0x76, 0xDC, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00},
    /* DEL */ {0x00, 0x10, 0x38, 0x6C, 0xC6, 0xC6, 0xFE, 0x00},
};

/*
 * Convert 1bpp 8x8 font data to Game Boy 2bpp tile format.
 */
static void create_tile_from_ibm(uint8_t *dest, uint8_t char_code,
                                  uint8_t fg_color, uint8_t bg_color) {
    const uint8_t *glyph;

    if (char_code >= 32 && char_code < 128) {
        glyph = ibm_font[char_code - 32];
    } else {
        glyph = ibm_font[0]; /* Space for unknown */
    }

    for (uint8_t y = 0; y < 8; y++) {
        uint8_t row = glyph[y];
        uint8_t lo = 0, hi = 0;

        for (uint8_t x = 0; x < 8; x++) {
            uint8_t bit = (row >> (7 - x)) & 1;
            uint8_t color = bit ? fg_color : bg_color;

            /* GB 2bpp format: two planes interleaved */
            if (color & 1) lo |= (0x80 >> x);
            if (color & 2) hi |= (0x80 >> x);
        }

        dest[y * 2] = lo;
        dest[y * 2 + 1] = hi;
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
 * Initialize graphics system.
 */
void gfx_init(void) {
    /* Wait for VBlank before touching LCD */
    while (LY_REG < 144);

    /* Turn off LCD for safe VRAM access */
    LCDC_REG = 0;

    /* Set up palette (4 shades of gray) */
    /* 11 10 01 00 = black, dark, light, white */
    BGP_REG = 0xE4;
    OBP0_REG = 0xE4;
    OBP1_REG = 0xE4;

    uint8_t tile_buf[16];

    /* Generate letter tiles (A-Z) - black on white */
    for (uint8_t i = 0; i < 26; i++) {
        create_tile_from_ibm(tile_buf, 'A' + i, COLOR_BLACK, COLOR_WHITE);
        memcpy(&VRAM_TILES_0[(VRAM_TILE_A + i) * 16], tile_buf, 16);
    }

    /* Blank tile - show as ? (black on white) */
    create_tile_from_ibm(tile_buf, '?', COLOR_BLACK, COLOR_WHITE);
    memcpy(&VRAM_TILES_0[VRAM_TILE_BLANK * 16], tile_buf, 16);

    /* Premium square tiles using ASCII characters:
     * 2x bonuses: light gray background
     * 3x bonuses: dark gray background
     */
    /* DL (2L) = ' (apostrophe) - black on light */
    create_tile_from_ibm(tile_buf, '\'', COLOR_BLACK, COLOR_LIGHT);
    memcpy(&VRAM_TILES_0[VRAM_TILE_DL * 16], tile_buf, 16);

    /* TL (3L) = " (quote) - white on dark */
    create_tile_from_ibm(tile_buf, '"', COLOR_WHITE, COLOR_DARK);
    memcpy(&VRAM_TILES_0[VRAM_TILE_TL * 16], tile_buf, 16);

    /* DW (2W) = - (dash) - black on light */
    create_tile_from_ibm(tile_buf, '-', COLOR_BLACK, COLOR_LIGHT);
    memcpy(&VRAM_TILES_0[VRAM_TILE_DW * 16], tile_buf, 16);

    /* TW (3W) = = (equals) - white on dark */
    create_tile_from_ibm(tile_buf, '=', COLOR_WHITE, COLOR_DARK);
    memcpy(&VRAM_TILES_0[VRAM_TILE_TW * 16], tile_buf, 16);

    /* Center - use - like DW, black on light */
    create_tile_from_ibm(tile_buf, '-', COLOR_BLACK, COLOR_LIGHT);
    memcpy(&VRAM_TILES_0[VRAM_TILE_CENTER * 16], tile_buf, 16);

    /* Empty square - white/light dither pattern */
    /* Create a checkerboard dither between white (0) and light (1) */
    for (uint8_t row = 0; row < 8; row++) {
        uint8_t pattern = (row & 1) ? 0x55 : 0xAA;  /* Alternating checkerboard */
        /* For dither between color 0 and 1: lo plane has the pattern, hi plane is 0 */
        tile_buf[row * 2] = pattern;      /* lo plane: where light pixels are */
        tile_buf[row * 2 + 1] = 0x00;     /* hi plane: 0 for colors 0-1 */
    }
    memcpy(&VRAM_TILES_0[VRAM_TILE_EMPTY * 16], tile_buf, 16);

    /* Digit tiles (0-9) - black on white */
    for (uint8_t i = 0; i < 10; i++) {
        create_tile_from_ibm(tile_buf, '0' + i, COLOR_BLACK, COLOR_WHITE);
        memcpy(&VRAM_TILES_0[(VRAM_TILE_0 + i) * 16], tile_buf, 16);
    }

    /* Cursor tile - box outline, black on light */
    create_tile_from_ibm(tile_buf, '@', COLOR_BLACK, COLOR_LIGHT);
    memcpy(&VRAM_TILES_0[VRAM_TILE_CURSOR * 16], tile_buf, 16);

    /* Space tile - white */
    create_solid_tile(tile_buf, COLOR_WHITE);
    memcpy(&VRAM_TILES_0[VRAM_TILE_SPACE * 16], tile_buf, 16);

    /* Arrow tile - right-pointing arrow, black on white */
    create_tile_from_ibm(tile_buf, '>', COLOR_BLACK, COLOR_WHITE);
    memcpy(&VRAM_TILES_0[VRAM_TILE_ARROW * 16], tile_buf, 16);

    /* Clear background map */
    memset(VRAM_MAP_0, VRAM_TILE_SPACE, 32 * 32);

    /* Set scroll to 0 */
    SCX_REG = 0;
    SCY_REG = 0;

    /* Enable LCD with background */
    LCDC_REG = LCDC_ON | LCDC_BG_ON | LCDC_TILE_SEL;

    /* Wait for first VBlank after enabling LCD to ensure stable display */
    while (LY_REG >= 144);  /* Wait if currently in VBlank */
    while (LY_REG < 144);   /* Wait for VBlank to start */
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
 * With 8x8 tiles we use one background tile per board square.
 * Board starts at BG map position (0,0).
 * Note: Caller must ensure VRAM access is safe (LCD off or in VBlank).
 */
void gfx_draw_tile(uint8_t row, uint8_t col, MachineLetter letter, uint8_t bonus) {
    uint8_t tile_idx = get_tile_index(letter, bonus);
    VRAM_MAP_0[row * 32 + col] = tile_idx;
}

/*
 * Draw the entire board.
 * Board is 15x15 tiles (225 total) starting at BG position (0,0).
 *
 * NOTE: 225 tiles is too many for a single VBlank window (~20 tiles max).
 * We turn off the LCD for this bulk update, which is acceptable because
 * gfx_draw_board is only called during major transitions:
 * - Game start (new_game)
 * - After a move is played (ai_play, human move)
 *
 * For frequent updates (rack, sidebar), use VBlank window instead.
 */
void gfx_draw_board(const Board *board) {
    /* Wait for VBlank before turning off LCD (required for safe LCD disable) */
    while (LY_REG >= 144);  /* Wait for VBlank to end if we're in it */
    while (LY_REG < 144);   /* Wait for VBlank to start */

    /* Turn off LCD for safe VRAM access */
    uint8_t old_lcdc = LCDC_REG;
    LCDC_REG = 0;

    /* Draw all 225 tiles */
    for (uint8_t row = 0; row < BOARD_DIM; row++) {
        for (uint8_t col = 0; col < BOARD_DIM; col++) {
            uint8_t idx = row * BOARD_DIM + col;
            MachineLetter letter = board->letters[idx];
            uint8_t bonus = GET_BONUS(board, idx);
            gfx_draw_tile(row, col, letter, bonus);
        }
    }

    /* Re-enable LCD */
    LCDC_REG = old_lcdc;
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
 * Waits for VBlank (LY >= 144) for a safe VRAM write window.
 * 7 tiles easily fits in VBlank's ~4560 cycles.
 */
void gfx_draw_rack(const Rack *rack, uint8_t selected) {
    /* Draw rack tiles at row 17 (below board) */
    uint8_t rack_row = 16;
    uint8_t rack_col = 0;

    /* Build the tile data in RAM first, then copy during VBlank */
    uint8_t tiles[RACK_SIZE];
    uint8_t pos = 0;

    /* Build tile array from rack counts */
    for (uint8_t letter = 0; letter < ALPHABET_SIZE && pos < RACK_SIZE; letter++) {
        for (uint8_t count = 0; count < rack->counts[letter] && pos < RACK_SIZE; count++) {
            if (letter == BLANK_TILE) {
                tiles[pos] = VRAM_TILE_BLANK;
            } else {
                tiles[pos] = VRAM_TILE_A + letter - 1;
            }
            pos++;
        }
    }

    /* Fill remaining positions with spaces */
    while (pos < RACK_SIZE) {
        tiles[pos++] = VRAM_TILE_SPACE;
    }

    /* Wait for VBlank - poll until LY reaches line 144 */
    while (LY_REG >= 144);  /* If in VBlank, wait for it to end */
    while (LY_REG < 144);   /* Wait for VBlank to start */

    /* Now in VBlank - quickly write all 7 tiles */
    for (uint8_t i = 0; i < RACK_SIZE; i++) {
        VRAM_MAP_0[rack_row * 32 + rack_col + i] = tiles[i];
    }
}

/*
 * Helper to write a string to a RAM buffer.
 * Returns number of tiles written.
 */
static uint8_t sidebar_string(uint8_t *buf, const char *str) {
    uint8_t count = 0;
    while (*str) {
        char c = *str++;
        uint8_t tile_idx;

        if (c >= 'A' && c <= 'Z') {
            tile_idx = VRAM_TILE_A + (c - 'A');
        } else if (c >= 'a' && c <= 'z') {
            tile_idx = VRAM_TILE_A + (c - 'a');
        } else if (c >= '0' && c <= '9') {
            tile_idx = VRAM_TILE_0 + (c - '0');
        } else if (c == '>') {
            tile_idx = VRAM_TILE_ARROW;
        } else {
            tile_idx = VRAM_TILE_SPACE;
        }

        buf[count++] = tile_idx;
    }
    return count;
}

/*
 * Helper to write a number to a RAM buffer.
 * Returns number of tiles written.
 */
static uint8_t sidebar_number(uint8_t *buf, int16_t number) {
    char temp[8];
    uint8_t pos = 0;

    if (number < 0) {
        temp[pos++] = '-';
        number = -number;
    }

    /* Convert to string (reversed) */
    char digits[6];
    uint8_t len = 0;
    if (number == 0) {
        digits[len++] = '0';
    } else {
        while (number > 0 && len < 6) {
            digits[len++] = '0' + (number % 10);
            number /= 10;
        }
    }

    /* Reverse into temp */
    while (len > 0) {
        temp[pos++] = digits[--len];
    }
    temp[pos] = '\0';

    return sidebar_string(buf, temp);
}

/*
 * Draw sidebar with scores and info.
 * Sidebar starts at BG column 16.
 * Pre-builds all tile data in RAM, then writes during VBlank.
 * Split across two VBlank periods to ensure all writes complete.
 */
void gfx_draw_sidebar(const GameState *game) {
    /* Pre-build sidebar content in RAM */
    /* Each row can have up to 4 tiles */
    uint8_t row0[4], row1[4], row3[4], row4[4], row6[4], row7[4];
    uint8_t len0, len1, len3, len4, len6, len7;
    uint8_t i;

    /* Player 1: ">P1" if current, else " P1" */
    len0 = sidebar_string(row0, game->current_player == 0 ? ">P1" : " P1");
    len1 = sidebar_number(row1, game->players[0].score);

    /* Player 2: ">P2" if current, else " P2" */
    len3 = sidebar_string(row3, game->current_player == 1 ? ">P2" : " P2");
    len4 = sidebar_number(row4, game->players[1].score);

    /* Bag count */
    len6 = sidebar_string(row6, "BAG");
    len7 = sidebar_number(row7, game->bag.count);

    /* First VBlank: write player info */
    while (LY_REG >= 144);
    while (LY_REG < 144);

    for (i = 0; i < len0; i++) VRAM_MAP_0[0 * 32 + 16 + i] = row0[i];
    for (i = 0; i < len1; i++) VRAM_MAP_0[1 * 32 + 16 + i] = row1[i];
    for (i = 0; i < len3; i++) VRAM_MAP_0[3 * 32 + 16 + i] = row3[i];
    for (i = 0; i < len4; i++) VRAM_MAP_0[4 * 32 + 16 + i] = row4[i];

    /* Second VBlank: write bag info */
    while (LY_REG >= 144);
    while (LY_REG < 144);

    for (i = 0; i < len6; i++) VRAM_MAP_0[6 * 32 + 16 + i] = row6[i];
    for (i = 0; i < len7; i++) VRAM_MAP_0[7 * 32 + 16 + i] = row7[i];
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
            tile_idx = VRAM_TILE_ARROW;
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
 * Uses GBDK's wait_vbl_done() to properly sync after ISR/DMA.
 */
void gfx_vsync(void) {
    wait_vbl_done();
}
