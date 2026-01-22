/*
 * Scrabble for Game Boy
 * Main entry point and game loop
 */

#include "scrabble.h"
#include "dawg.h"
#include "graphics.h"
#include "input.h"
#include "hardware.h"
#include <string.h>

/* Game state */
static GameState game;
static MoveList ai_moves;
static CursorState cursor;

/* Game mode */
typedef enum {
    MODE_TITLE,
    MODE_PLAY_HUMAN,
    MODE_AI_THINKING,
    MODE_GAME_OVER
} GameMode;

static GameMode game_mode;

/*
 * Initialize a new game.
 */
static void new_game(void) {
    game_init(&game);
    game_mode = MODE_PLAY_HUMAN;

    /* Reset cursor */
    cursor.board_row = 7;
    cursor.board_col = 7;
    cursor.rack_pos = 0;
    cursor.mode = 0;
    cursor.dir = DIR_HORIZONTAL;

    /* Draw initial state */
    gfx_draw_board(&game.board);
    gfx_draw_rack(&game.players[game.current_player].rack, cursor.rack_pos);
    gfx_draw_sidebar(&game);
}

/*
 * AI makes a move.
 * Generates all moves and picks the highest-scoring one.
 */
static void ai_play(void) {
    Player *player = &game.players[game.current_player];

    gfx_show_thinking();
    gfx_update();

    /* Generate moves */
    generate_moves(&game.board, &player->rack, &ai_moves);

    gfx_clear_thinking();

    if (ai_moves.count == 0) {
        /* No valid moves - pass */
        game_pass(&game);
    } else {
        /* Play the best move (first in sorted list) */
        Move *best = &ai_moves.moves[0];

        /* Score was computed during generation but verify */
        best->score = score_move(&game.board, best);

        game_play_move(&game, best);
    }

    /* Update display */
    gfx_draw_board(&game.board);
    gfx_draw_sidebar(&game);

    if (game_is_over(&game)) {
        game_mode = MODE_GAME_OVER;
    } else {
        game_mode = MODE_PLAY_HUMAN;
        gfx_draw_rack(&game.players[game.current_player].rack, 0);
    }
}

/*
 * Handle human player input.
 * For now, this is a simple implementation - human passes and AI plays.
 * A full implementation would allow tile placement via cursor.
 */
static void human_input(void) {
    input_update();

    /* D-pad moves cursor */
    if (input_just_pressed(BTN_UP)) {
        if (cursor.mode == 0 && cursor.board_row > 0) {
            cursor.board_row--;
        }
    }
    if (input_just_pressed(BTN_DOWN)) {
        if (cursor.mode == 0 && cursor.board_row < BOARD_DIM - 1) {
            cursor.board_row++;
        } else if (cursor.mode == 1) {
            /* Switch back to board mode */
            cursor.mode = 0;
        }
    }
    if (input_just_pressed(BTN_LEFT)) {
        if (cursor.mode == 0 && cursor.board_col > 0) {
            cursor.board_col--;
        } else if (cursor.mode == 1 && cursor.rack_pos > 0) {
            cursor.rack_pos--;
            gfx_draw_rack(&game.players[game.current_player].rack, cursor.rack_pos);
        }
    }
    if (input_just_pressed(BTN_RIGHT)) {
        if (cursor.mode == 0 && cursor.board_col < BOARD_DIM - 1) {
            cursor.board_col++;
        } else if (cursor.mode == 1 && cursor.rack_pos < RACK_SIZE - 1) {
            cursor.rack_pos++;
            gfx_draw_rack(&game.players[game.current_player].rack, cursor.rack_pos);
        }
    }

    /* SELECT toggles cursor between board and rack */
    if (input_just_pressed(BTN_SELECT)) {
        cursor.mode ^= 1;
        if (cursor.mode == 1) {
            gfx_draw_rack(&game.players[game.current_player].rack, cursor.rack_pos);
        }
    }

    /* B toggles play direction */
    if (input_just_pressed(BTN_B)) {
        cursor.dir ^= 1;
    }

    /* START passes turn (for testing - makes AI play) */
    if (input_just_pressed(BTN_START)) {
        game_pass(&game);

        if (game_is_over(&game)) {
            game_mode = MODE_GAME_OVER;
        } else {
            /* AI's turn */
            game_mode = MODE_AI_THINKING;
        }
    }

    /* A button: in a full implementation, this would place a tile */
    /* For now, pressing A when on rack makes AI generate moves for human */
    if (input_just_pressed(BTN_A)) {
        /* Generate and show best moves for current player */
        Player *player = &game.players[game.current_player];

        gfx_show_thinking();
        generate_moves(&game.board, &player->rack, &ai_moves);
        gfx_clear_thinking();

        if (ai_moves.count > 0) {
            /* Auto-play the best move */
            Move *best = &ai_moves.moves[0];
            best->score = score_move(&game.board, best);
            game_play_move(&game, best);

            gfx_draw_board(&game.board);
            gfx_draw_sidebar(&game);

            if (game_is_over(&game)) {
                game_mode = MODE_GAME_OVER;
            } else {
                /* AI's turn */
                game_mode = MODE_AI_THINKING;
            }
        }
    }
}

/*
 * Show title screen and wait for start.
 */
static void title_screen(void) {
    /* Clear screen */
    for (uint8_t y = 0; y < 18; y++) {
        for (uint8_t x = 0; x < 20; x++) {
            VRAM_MAP_0[y * 32 + x] = 44;  /* Space tile */
        }
    }

    /* Draw title */
    gfx_draw_string(4, 6, "SCRABBLE");
    gfx_draw_string(3, 10, "PRESS START");

    /* Wait for START */
    while (1) {
        input_update();
        if (input_just_pressed(BTN_START)) {
            break;
        }
        gfx_vsync();
    }
}

/*
 * Show game over screen.
 */
static void game_over_screen(void) {
    gfx_draw_string(16, 12, "GAME");
    gfx_draw_string(16, 13, "OVER");

    /* Show winner */
    if (game.players[0].score > game.players[1].score) {
        gfx_draw_string(16, 15, "P1WIN");
    } else if (game.players[1].score > game.players[0].score) {
        gfx_draw_string(16, 15, "P2WIN");
    } else {
        gfx_draw_string(16, 15, "TIE");
    }

    /* Wait for START to restart */
    while (1) {
        input_update();
        if (input_just_pressed(BTN_START)) {
            game_mode = MODE_TITLE;
            break;
        }
        gfx_vsync();
    }
}

/*
 * Main entry point.
 */
void main(void) {
    /* Initialize systems */
    /* Initialize graphics first, then DAWG (order matters for some emulators) */
    gfx_init();
    dawg_init();

    /* Seed RNG from DIV register (pseudo-random based on timing) */
    rng_seed(DIV_REG | ((uint16_t)DIV_REG << 8));

    game_mode = MODE_TITLE;

    /* Main loop */
    while (1) {
        switch (game_mode) {
            case MODE_TITLE:
                title_screen();
                new_game();
                break;

            case MODE_PLAY_HUMAN:
                human_input();
                break;

            case MODE_AI_THINKING:
                ai_play();
                break;

            case MODE_GAME_OVER:
                game_over_screen();
                break;
        }

        gfx_vsync();
    }
}
