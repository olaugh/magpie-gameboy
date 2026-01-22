/*
 * Graphics and display for Game Boy Scrabble
 */

#ifndef GRAPHICS_H
#define GRAPHICS_H

#include <stdint.h>
#include "scrabble.h"

/*
 * Display layout for 160x144 screen:
 *
 * Board: 90x90 pixels (15x15 tiles at 6x6 each)
 * Positioned at top-left: (0, 0) to (89, 89)
 *
 * Sidebar: 70x144 pixels (90 to 159, 0 to 143)
 *   - Player scores
 *   - Current rack
 *   - Game info
 *
 * Bottom strip below board: 90x54 pixels (0 to 89, 90 to 143)
 *   - Rack tiles (larger display)
 *   - Selected letter cursor
 */

/* Tile dimensions on screen */
#define TILE_WIDTH 6
#define TILE_HEIGHT 6

/* Board screen position */
#define BOARD_X 0
#define BOARD_Y 0

/* Sidebar position */
#define SIDEBAR_X 90
#define SIDEBAR_Y 0
#define SIDEBAR_WIDTH 70
#define SIDEBAR_HEIGHT 144

/* Rack display position */
#define RACK_X 4
#define RACK_Y 96
#define RACK_TILE_SIZE 8  /* Rack tiles are larger for visibility */

/* Color palette indices */
#define COLOR_WHITE    0
#define COLOR_LIGHT    1
#define COLOR_DARK     2
#define COLOR_BLACK    3

/* Tile types for graphics */
typedef enum {
    GTILE_EMPTY,      /* Empty board square */
    GTILE_LETTER,     /* Letter tile */
    GTILE_DL,         /* Double letter bonus */
    GTILE_TL,         /* Triple letter bonus */
    GTILE_DW,         /* Double word bonus */
    GTILE_TW,         /* Triple word bonus */
    GTILE_CENTER,     /* Center star */
    GTILE_CURSOR,     /* Cursor highlight */
} GraphicsTileType;

/* Cursor position and state */
typedef struct {
    uint8_t board_row;     /* Board cursor row (0-14) */
    uint8_t board_col;     /* Board cursor column (0-14) */
    uint8_t rack_pos;      /* Rack cursor position (0-6) */
    uint8_t mode;          /* 0=board, 1=rack */
    uint8_t dir;           /* Placement direction */
} CursorState;

/* Initialize graphics system */
void gfx_init(void);

/* Draw the entire board */
void gfx_draw_board(const Board *board);

/* Draw a single board tile */
void gfx_draw_tile(uint8_t row, uint8_t col, MachineLetter letter, uint8_t bonus);

/* Draw cursor highlight */
void gfx_draw_cursor(const CursorState *cursor);

/* Clear cursor highlight */
void gfx_clear_cursor(const CursorState *cursor);

/* Draw player rack */
void gfx_draw_rack(const Rack *rack, uint8_t selected);

/* Draw scores and game info */
void gfx_draw_sidebar(const GameState *game);

/* Draw a number at position */
void gfx_draw_number(uint8_t x, uint8_t y, int16_t number);

/* Draw a string at position */
void gfx_draw_string(uint8_t x, uint8_t y, const char *str);

/* Show "thinking" indicator */
void gfx_show_thinking(void);

/* Clear "thinking" indicator */
void gfx_clear_thinking(void);

/* Update display (call after drawing) */
void gfx_update(void);

/* Wait for VBlank (for timing) */
void gfx_vsync(void);

#endif /* GRAPHICS_H */
