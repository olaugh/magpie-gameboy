;--------------------------------------------------------
; File Created by SDCC : free open source ISO C Compiler
; Version 4.5.1 #15267 (Mac OS X ppc)
;--------------------------------------------------------
	.module main
	
;--------------------------------------------------------
; Public variables in this module
;--------------------------------------------------------
	.globl _main
	.globl _input_update
	.globl _gfx_vsync
	.globl _gfx_update
	.globl _gfx_clear_thinking
	.globl _gfx_show_thinking
	.globl _gfx_draw_string
	.globl _gfx_draw_sidebar
	.globl _gfx_draw_rack
	.globl _gfx_draw_board
	.globl _gfx_init
	.globl _dawg_init
	.globl _rng_seed
	.globl _game_is_over
	.globl _game_pass
	.globl _game_play_move
	.globl _game_init
	.globl _score_move
	.globl _generate_moves
;--------------------------------------------------------
; special function registers
;--------------------------------------------------------
	.area _HRAM
;--------------------------------------------------------
; ram data
;--------------------------------------------------------
	.area _DATA
_game:
	.ds 505
_ai_moves:
	.ds 443
_cursor:
	.ds 5
_game_mode:
	.ds 1
;--------------------------------------------------------
; ram data
;--------------------------------------------------------
	.area _INITIALIZED
;--------------------------------------------------------
; absolute external ram data
;--------------------------------------------------------
	.area _DABS (ABS)
;--------------------------------------------------------
; global & static initialisations
;--------------------------------------------------------
	.area _HOME
	.area _GSINIT
	.area _GSFINAL
	.area _GSINIT
;--------------------------------------------------------
; Home
;--------------------------------------------------------
	.area _HOME
	.area _HOME
;--------------------------------------------------------
; code
;--------------------------------------------------------
	.area _CODE
;inc/dawg.h:74: static inline uint16_t dawg_switch_bank(uint32_t node_index) {
;	---------------------------------
; Function dawg_switch_bank
; ---------------------------------
_dawg_switch_bank:
	add	sp, #-2
	push	bc
	ldhl	sp,	#2
	ld	a, e
	ld	(hl+), a
;inc/dawg.h:75: uint8_t bank = (uint8_t)(node_index >> 12) + DAWG_BANK_START;
	ld	a, d
	ld	(hl-), a
	dec	hl
	ld	a, (hl+)
	ld	c, a
	ld	a, (hl+)
	ld	b, a
	ld	e, (hl)
	ld	a, #0x04
00112$:
	srl	e
	rr	b
	rr	c
	dec	a
	jr	NZ, 00112$
	ld	a, c
	inc	a
;inc/dawg.h:76: if (bank != dawg_current_bank) {
	ld	hl, #_dawg_current_bank
	cp	a, (hl)
	jr	Z, 00102$
;inc/dawg.h:77: dawg_current_bank = bank;
	ld	(#_dawg_current_bank),a
;inc/dawg.h:78: *MBC5_BANK_LO = bank;
	ld	(#0x2000),a
00102$:
;inc/dawg.h:80: return (uint16_t)(node_index & 0x0FFF);
	pop	bc
	push	bc
	ld	a, b
	and	a, #0x0f
	ld	b, a
;inc/dawg.h:81: }
	add	sp, #4
	ret
;inc/dawg.h:86: static inline uint32_t dawg_get_node(uint32_t node_index) {
;	---------------------------------
; Function dawg_get_node
; ---------------------------------
_dawg_get_node:
;inc/dawg.h:87: uint16_t offset = dawg_switch_bank(node_index);
	add	sp, #-2
	push	bc
	ldhl	sp,	#2
	ld	a, e
	ld	(hl+), a
	ld	(hl), d
;inc/dawg.h:75: uint8_t bank = (uint8_t)(node_index >> 12) + DAWG_BANK_START;
	ld	c, b
	ld	b, e
	ld	a, #0x04
00113$:
	srl	d
	rr	b
	rr	c
	dec	a
	jr	NZ, 00113$
	ld	a, c
	inc	a
;inc/dawg.h:87: uint16_t offset = dawg_switch_bank(node_index);
	ld	hl, #_dawg_current_bank
	cp	a, (hl)
	jr	Z, 00102$
	ld	(#_dawg_current_bank),a
	ld	(#0x2000),a
00102$:
	ldhl	sp,	#0
	ld	a, (hl+)
	ld	c, a
	ld	a, (hl)
	and	a, #0x0f
;inc/dawg.h:88: return DAWG_WINDOW[offset];
	ld	l, c
	ld	h, a
	add	hl, hl
	add	hl, hl
	ld	bc, #0x4000
	add	hl, bc
	ld	a, (hl+)
	ld	c, a
	ld	a, (hl+)
	inc	hl
	ld	b, a
	ld	a, (hl-)
	ld	l, (hl)
	ld	h, a
	ld	e, l
	ld	d, h
;inc/dawg.h:89: }
	add	sp, #4
	ret
;inc/input.h:38: static inline uint8_t input_held(uint8_t button) {
;	---------------------------------
; Function input_held
; ---------------------------------
_input_held:
;inc/input.h:39: return (input_state & button) != 0;
	ld	hl, #_input_state
	and	a, (hl)
	sub	a, #0x01
	ld	a, #0x00
	rla
	xor	a, #0x01
;inc/input.h:40: }
	ret
;inc/input.h:45: static inline uint8_t input_just_pressed(uint8_t button) {
;	---------------------------------
; Function input_just_pressed
; ---------------------------------
_input_just_pressed:
;inc/input.h:46: return (input_pressed & button) != 0;
	ld	hl, #_input_pressed
	and	a, (hl)
	sub	a, #0x01
	ld	a, #0x00
	rla
	xor	a, #0x01
;inc/input.h:47: }
	ret
;inc/input.h:52: static inline uint8_t input_just_released(uint8_t button) {
;	---------------------------------
; Function input_just_released
; ---------------------------------
_input_just_released:
;inc/input.h:53: return (input_released & button) != 0;
	ld	hl, #_input_released
	and	a, (hl)
	sub	a, #0x01
	ld	a, #0x00
	rla
	xor	a, #0x01
;inc/input.h:54: }
	ret
;src/main.c:31: static void new_game(void) {
;	---------------------------------
; Function new_game
; ---------------------------------
_new_game:
;src/main.c:32: game_init(&game);
	ld	de, #_game
	call	_game_init
;src/main.c:33: game_mode = MODE_PLAY_HUMAN;
	ld	hl, #_game_mode
	ld	(hl), #0x01
;src/main.c:36: cursor.board_row = 7;
	ld	hl, #_cursor
;src/main.c:37: cursor.board_col = 7;
	ld	a, #0x07
	ld	(hl+), a
	ld	(hl), #0x07
;src/main.c:38: cursor.rack_pos = 0;
	ld	hl, #(_cursor + 2)
;src/main.c:39: cursor.mode = 0;
	xor	a, a
	ld	(hl+), a
	ld	(hl), a
;src/main.c:40: cursor.dir = DIR_HORIZONTAL;
	ld	hl, #_cursor + 4
	ld	(hl), #0x00
;src/main.c:43: gfx_draw_board(&game.board);
	ld	de, #_game
	call	_gfx_draw_board
;src/main.c:44: gfx_draw_rack(&game.players[game.current_player].rack, cursor.rack_pos);
	ld	hl, #(_cursor + 2)
	ld	c, (hl)
	ld	a, (#(_game + 502) + 0)
	ld	e, a
	add	a, a
	add	a, a
	add	a, a
	add	a, a
	add	a, a
	sub	a, e
	add	a, #<((_game + 339))
	ld	e, a
	ld	a, #0x00
	adc	a, #>((_game + 339))
	ld	d, a
	ld	a, c
	call	_gfx_draw_rack
;src/main.c:45: gfx_draw_sidebar(&game);
	ld	de, #_game
;src/main.c:46: }
	jp	_gfx_draw_sidebar
;src/main.c:52: static void ai_play(void) {
;	---------------------------------
; Function ai_play
; ---------------------------------
_ai_play:
	dec	sp
	dec	sp
;src/main.c:53: Player *player = &game.players[game.current_player];
	ld	a, (#(_game + 502) + 0)
	ld	c, a
	add	a, a
	add	a, a
	add	a, a
	add	a, a
	add	a, a
	sub	a, c
	add	a, #<((_game + 339))
	ld	e, a
	ld	a, #0x00
	adc	a, #>((_game + 339))
	ldhl	sp,	#0
	ld	(hl), e
	inc	hl
	ld	(hl), a
;src/main.c:55: gfx_show_thinking();
	call	_gfx_show_thinking
;src/main.c:56: gfx_update();
	call	_gfx_update
;src/main.c:59: generate_moves(&game.board, &player->rack, &ai_moves);
	ld	de, #_ai_moves
	push	de
	ldhl	sp,	#2
	ld	a, (hl+)
	ld	c, a
	ld	b, (hl)
	ld	de, #_game
	call	_generate_moves
;src/main.c:61: gfx_clear_thinking();
	call	_gfx_clear_thinking
;src/main.c:63: if (ai_moves.count == 0) {
	ld	a, (#(_ai_moves + 440) + 0)
;src/main.c:65: game_pass(&game);
;src/main.c:63: if (ai_moves.count == 0) {
	or	a, a
	jr	NZ, 00102$
;src/main.c:65: game_pass(&game);
	ld	de, #_game
	call	_game_pass
	jr	00103$
00102$:
;src/main.c:68: Move *best = &ai_moves.moves[0];
;src/main.c:71: best->score = score_move(&game.board, best);
	ld	bc, #_ai_moves
	ld	de, #_game
	call	_score_move
	ld	hl, #_ai_moves
	ld	a, c
	ld	(hl+), a
	ld	(hl), b
;src/main.c:73: game_play_move(&game, best);
	ld	bc, #_ai_moves
	ld	de, #_game
	call	_game_play_move
00103$:
;src/main.c:77: gfx_draw_board(&game.board);
	ld	de, #_game
	call	_gfx_draw_board
;src/main.c:78: gfx_draw_sidebar(&game);
	ld	de, #_game
	call	_gfx_draw_sidebar
;src/main.c:80: if (game_is_over(&game)) {
	ld	de, #_game
	call	_game_is_over
	ldhl	sp,#1
	ld	(hl), a
	or	a, a
	jr	Z, 00105$
;src/main.c:81: game_mode = MODE_GAME_OVER;
	ld	hl, #_game_mode
	ld	(hl), #0x03
	jr	00107$
00105$:
;src/main.c:83: game_mode = MODE_PLAY_HUMAN;
	ld	hl, #_game_mode
	ld	(hl), #0x01
;src/main.c:84: gfx_draw_rack(&game.players[game.current_player].rack, 0);
	ld	a, (#(_game + 502) + 0)
	ldhl	sp,#1
	ld	(hl), a
	ld	c, a
	add	a, a
	add	a, a
	add	a, a
	add	a, a
	add	a, a
	sub	a, c
	ld	(hl), a
	ld	e, (hl)
	ld	d, #0x00
	ld	hl, #(_game + 339)
	add	hl, de
	inc	sp
	inc	sp
	push	hl
	xor	a, a
	pop	de
	jp	_gfx_draw_rack
00107$:
;src/main.c:86: }
	inc	sp
	inc	sp
	ret
;src/main.c:93: static void human_input(void) {
;	---------------------------------
; Function human_input
; ---------------------------------
_human_input:
;src/main.c:94: input_update();
	call	_input_update
;inc/input.h:46: return (input_pressed & button) != 0;
	ld	a, (#_input_pressed)
	and	a, #0x40
	sub	a, #0x01
	ld	a, #0x00
	rla
;src/main.c:97: if (input_just_pressed(BTN_UP)) {
	xor	a,#0x01
	jr	Z, 00105$
;src/main.c:98: if (cursor.mode == 0 && cursor.board_row > 0) {
	ld	a, (#(_cursor + 3) + 0)
	or	a, a
	jr	NZ, 00105$
	ld	hl, #_cursor
	ld	a, (hl)
	or	a, a
	jr	Z, 00105$
;src/main.c:99: cursor.board_row--;
	dec	a
	ld	(hl), a
00105$:
;inc/input.h:46: return (input_pressed & button) != 0;
	ld	a, (#_input_pressed)
	and	a, #0x80
	sub	a, #0x01
	ld	a, #0x00
	rla
;src/main.c:102: if (input_just_pressed(BTN_DOWN)) {
	xor	a,#0x01
	jr	Z, 00113$
;src/main.c:103: if (cursor.mode == 0 && cursor.board_row < BOARD_DIM - 1) {
	ld	hl, #_cursor + 3
	ld	c, (hl)
	ld	a, c
	or	a, a
	jr	NZ, 00109$
	ld	de, #_cursor
	ld	a, (de)
	cp	a, #0x0e
	jr	NC, 00109$
;src/main.c:104: cursor.board_row++;
	inc	a
	ld	(de), a
	jr	00113$
00109$:
;src/main.c:105: } else if (cursor.mode == 1) {
	dec	c
	jr	NZ, 00113$
;src/main.c:107: cursor.mode = 0;
	ld	(hl), #0x00
00113$:
;inc/input.h:46: return (input_pressed & button) != 0;
	ld	a, (#_input_pressed)
	and	a, #0x20
	sub	a, #0x01
	ld	a, #0x00
	rla
;src/main.c:110: if (input_just_pressed(BTN_LEFT)) {
	xor	a,#0x01
	jr	Z, 00122$
;src/main.c:111: if (cursor.mode == 0 && cursor.board_col > 0) {
	ld	a, (#(_cursor + 3) + 0)
	or	a, a
	jr	NZ, 00118$
	ld	hl, #_cursor + 1
	ld	c, (hl)
	inc	c
	dec	c
	jr	Z, 00118$
;src/main.c:112: cursor.board_col--;
	dec	c
	ld	(hl), c
	jr	00122$
00118$:
;src/main.c:113: } else if (cursor.mode == 1 && cursor.rack_pos > 0) {
	dec	a
	jr	NZ, 00122$
	ld	hl, #_cursor + 2
	ld	a, (hl)
	or	a, a
	jr	Z, 00122$
;src/main.c:114: cursor.rack_pos--;
	ld	c, a
	dec	c
	ld	(hl), c
;src/main.c:115: gfx_draw_rack(&game.players[game.current_player].rack, cursor.rack_pos);
	ld	a, (#(_game + 502) + 0)
	ld	e, a
	add	a, a
	add	a, a
	add	a, a
	add	a, a
	add	a, a
	sub	a, e
	add	a, #<((_game + 339))
	ld	e, a
	ld	a, #0x00
	adc	a, #>((_game + 339))
	ld	d, a
	ld	a, c
	call	_gfx_draw_rack
00122$:
;inc/input.h:46: return (input_pressed & button) != 0;
	ld	a, (#_input_pressed)
	and	a, #0x10
	sub	a, #0x01
	ld	a, #0x00
	rla
;src/main.c:118: if (input_just_pressed(BTN_RIGHT)) {
	xor	a,#0x01
	jr	Z, 00131$
;src/main.c:119: if (cursor.mode == 0 && cursor.board_col < BOARD_DIM - 1) {
	ld	hl, #_cursor + 3
	ld	c, (hl)
	ld	a, c
	or	a, a
	jr	NZ, 00127$
	ld	hl, #_cursor + 1
	ld	a, (hl)
	cp	a, #0x0e
	jr	NC, 00127$
;src/main.c:120: cursor.board_col++;
	inc	a
	ld	(hl), a
	jr	00131$
00127$:
;src/main.c:121: } else if (cursor.mode == 1 && cursor.rack_pos < RACK_SIZE - 1) {
	dec	c
	jr	NZ, 00131$
	ld	hl, #_cursor + 2
	ld	a, (hl)
	cp	a, #0x06
	jr	NC, 00131$
;src/main.c:122: cursor.rack_pos++;
	ld	c, a
	inc	c
	ld	(hl), c
;src/main.c:123: gfx_draw_rack(&game.players[game.current_player].rack, cursor.rack_pos);
	ld	a, (#(_game + 502) + 0)
	ld	e, a
	add	a, a
	add	a, a
	add	a, a
	add	a, a
	add	a, a
	sub	a, e
	add	a, #<((_game + 339))
	ld	e, a
	ld	a, #0x00
	adc	a, #>((_game + 339))
	ld	d, a
	ld	a, c
	call	_gfx_draw_rack
00131$:
;inc/input.h:46: return (input_pressed & button) != 0;
	ld	a, (#_input_pressed)
	and	a, #0x04
	sub	a, #0x01
	ld	a, #0x00
	rla
;src/main.c:128: if (input_just_pressed(BTN_SELECT)) {
	xor	a,#0x01
	jr	Z, 00135$
;src/main.c:129: cursor.mode ^= 1;
	ld	hl, #_cursor + 3
	ld	a, (hl)
	xor	a, #0x01
	ld	(hl), a
;src/main.c:130: if (cursor.mode == 1) {
	dec	a
	jr	NZ, 00135$
;src/main.c:131: gfx_draw_rack(&game.players[game.current_player].rack, cursor.rack_pos);
	ld	hl, #_cursor + 2
	ld	c, (hl)
	ld	a, (#(_game + 502) + 0)
	ld	e, a
	add	a, a
	add	a, a
	add	a, a
	add	a, a
	add	a, a
	sub	a, e
	add	a, #<((_game + 339))
	ld	e, a
	ld	a, #0x00
	adc	a, #>((_game + 339))
	ld	d, a
	ld	a, c
	call	_gfx_draw_rack
00135$:
;inc/input.h:46: return (input_pressed & button) != 0;
	ld	a, (#_input_pressed)
	and	a, #0x02
	sub	a, #0x01
	ld	a, #0x00
	rla
;src/main.c:136: if (input_just_pressed(BTN_B)) {
	xor	a,#0x01
	jr	Z, 00137$
;src/main.c:137: cursor.dir ^= 1;
	ld	bc, #_cursor+4
	ld	a, (bc)
	xor	a, #0x01
	ld	(bc), a
00137$:
;inc/input.h:46: return (input_pressed & button) != 0;
	ld	a, (#_input_pressed)
	and	a, #0x08
	sub	a, #0x01
	ld	a, #0x00
	rla
;src/main.c:141: if (input_just_pressed(BTN_START)) {
	xor	a,#0x01
	jr	Z, 00142$
;src/main.c:142: game_pass(&game);
	ld	de, #_game
	call	_game_pass
;src/main.c:144: if (game_is_over(&game)) {
	ld	de, #_game
	call	_game_is_over
	or	a, a
	jr	Z, 00139$
;src/main.c:145: game_mode = MODE_GAME_OVER;
	ld	hl, #_game_mode
	ld	(hl), #0x03
	jr	00142$
00139$:
;src/main.c:148: game_mode = MODE_AI_THINKING;
	ld	hl, #_game_mode
	ld	(hl), #0x02
00142$:
;inc/input.h:46: return (input_pressed & button) != 0;
	ld	a, (#_input_pressed)
	and	a, #0x01
	sub	a, #0x01
	ld	a, #0x00
	rla
;src/main.c:154: if (input_just_pressed(BTN_A)) {
	xor	a,#0x01
	ret	Z
;src/main.c:156: Player *player = &game.players[game.current_player];
	ld	a, (#(_game + 502) + 0)
	ld	c, a
	add	a, a
	add	a, a
	add	a, a
	add	a, a
	add	a, a
	sub	a, c
	add	a, #<((_game + 339))
	ld	c, a
	ld	a, #0x00
	adc	a, #>((_game + 339))
	ld	b, a
;src/main.c:158: gfx_show_thinking();
	push	bc
	call	_gfx_show_thinking
	pop	bc
;src/main.c:159: generate_moves(&game.board, &player->rack, &ai_moves);
	ld	de, #_ai_moves
	push	de
	ld	de, #_game
	call	_generate_moves
;src/main.c:160: gfx_clear_thinking();
	call	_gfx_clear_thinking
;src/main.c:162: if (ai_moves.count > 0) {
	ld	a, (#(_ai_moves + 440) + 0)
	or	a, a
	ret	Z
;src/main.c:164: Move *best = &ai_moves.moves[0];
;src/main.c:165: best->score = score_move(&game.board, best);
	ld	bc, #_ai_moves
	ld	de, #_game
	call	_score_move
	ld	hl, #_ai_moves
	ld	a, c
	ld	(hl+), a
	ld	(hl), b
;src/main.c:166: game_play_move(&game, best);
	ld	bc, #_ai_moves
	ld	de, #_game
	call	_game_play_move
;src/main.c:168: gfx_draw_board(&game.board);
	ld	de, #_game
	call	_gfx_draw_board
;src/main.c:169: gfx_draw_sidebar(&game);
	ld	de, #_game
	call	_gfx_draw_sidebar
;src/main.c:171: if (game_is_over(&game)) {
	ld	de, #_game
	call	_game_is_over
	or	a, a
	jr	Z, 00144$
;src/main.c:172: game_mode = MODE_GAME_OVER;
	ld	hl, #_game_mode
	ld	(hl), #0x03
	ret
00144$:
;src/main.c:175: game_mode = MODE_AI_THINKING;
	ld	hl, #_game_mode
	ld	(hl), #0x02
;src/main.c:179: }
	ret
;src/main.c:184: static void title_screen(void) {
;	---------------------------------
; Function title_screen
; ---------------------------------
_title_screen:
;src/main.c:186: for (uint8_t y = 0; y < 18; y++) {
	ld	c, #0x00
00113$:
	ld	a, c
	sub	a, #0x12
	jr	NC, 00102$
;src/main.c:187: for (uint8_t x = 0; x < 20; x++) {
	ld	b, #0x00
00110$:
	ld	a, b
	sub	a, #0x14
	jr	NC, 00114$
;src/main.c:188: VRAM_MAP_0[y * 32 + x] = 44;  /* Space tile */
	ld	l, c
	xor	a, a
	ld	h, a
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	ld	e, b
	ld	d, #0x00
	add	hl, de
	ld	e, l
	ld	d, h
	ld	hl, #0x9800
	add	hl, de
	ld	(hl), #0x2c
;src/main.c:187: for (uint8_t x = 0; x < 20; x++) {
	inc	b
	jr	00110$
00114$:
;src/main.c:186: for (uint8_t y = 0; y < 18; y++) {
	inc	c
	jr	00113$
00102$:
;src/main.c:193: gfx_draw_string(4, 6, "SCRABBLE");
	ld	bc, #___str_0
	push	bc
	ld	e, #0x06
	ld	a, #0x04
	call	_gfx_draw_string
;src/main.c:194: gfx_draw_string(3, 10, "PRESS START");
	ld	bc, #___str_1
	push	bc
	ld	e, #0x0a
	ld	a, #0x03
	call	_gfx_draw_string
;src/main.c:197: while (1) {
00106$:
;src/main.c:198: input_update();
	call	_input_update
;inc/input.h:46: return (input_pressed & button) != 0;
	ld	a, (#_input_pressed)
	and	a, #0x08
	sub	a, #0x01
	ld	a, #0x00
	rla
;src/main.c:199: if (input_just_pressed(BTN_START)) {
	xor	a,#0x01
	ret	NZ
;src/main.c:202: gfx_vsync();
	call	_gfx_vsync
;src/main.c:204: }
	jr	00106$
___str_0:
	.ascii "SCRABBLE"
	.db 0x00
___str_1:
	.ascii "PRESS START"
	.db 0x00
;src/main.c:209: static void game_over_screen(void) {
;	---------------------------------
; Function game_over_screen
; ---------------------------------
_game_over_screen:
	dec	sp
	dec	sp
;src/main.c:210: gfx_draw_string(16, 12, "GAME");
	ld	de, #___str_2
	push	de
	ld	e, #0x0c
	ld	a, #0x10
	call	_gfx_draw_string
;src/main.c:211: gfx_draw_string(16, 13, "OVER");
	ld	de, #___str_3
	push	de
	ld	e, #0x0d
	ld	a, #0x10
	call	_gfx_draw_string
;src/main.c:214: if (game.players[0].score > game.players[1].score) {
	ld	de, #(_game + 367)
	ld	a, (de)
	ldhl	sp,	#0
	ld	(hl+), a
	inc	de
	ld	a, (de)
	ld	(hl), a
	ld	hl, #_game + 398
	ld	a, (hl+)
	ld	c, a
	ld	b, (hl)
	ldhl	sp,	#0
	ld	a, c
	sub	a, (hl)
	inc	hl
	ld	a, b
	sbc	a, (hl)
	ld	a, b
	ld	d, a
	bit	7, (hl)
	jr	Z, 00143$
	bit	7, d
	jr	NZ, 00144$
	cp	a, a
	jr	00144$
00143$:
	bit	7, d
	jr	Z, 00144$
	scf
00144$:
	jr	NC, 00105$
;src/main.c:215: gfx_draw_string(16, 15, "P1WIN");
	ld	de, #___str_4
	push	de
	ld	e, #0x0f
	ld	a, #0x10
	call	_gfx_draw_string
	jr	00110$
00105$:
;src/main.c:216: } else if (game.players[1].score > game.players[0].score) {
	ldhl	sp,	#0
	ld	a, (hl+)
	sub	a, c
	ld	a, (hl)
	sbc	a, b
	ld	d, (hl)
	ld	a, b
	bit	7,a
	jr	Z, 00145$
	bit	7, d
	jr	NZ, 00146$
	cp	a, a
	jr	00146$
00145$:
	bit	7, d
	jr	Z, 00146$
	scf
00146$:
	jr	NC, 00102$
;src/main.c:217: gfx_draw_string(16, 15, "P2WIN");
	ld	de, #___str_5
	push	de
	ld	e, #0x0f
	ld	a, #0x10
	call	_gfx_draw_string
	jr	00110$
00102$:
;src/main.c:219: gfx_draw_string(16, 15, "TIE");
	ld	bc, #___str_6
	push	bc
	ld	e, #0x0f
	ld	a, #0x10
	call	_gfx_draw_string
;src/main.c:223: while (1) {
00110$:
;src/main.c:224: input_update();
	call	_input_update
;inc/input.h:46: return (input_pressed & button) != 0;
	ld	a, (#_input_pressed)
	and	a, #0x08
	sub	a, #0x01
	ld	a, #0x00
	rla
;src/main.c:225: if (input_just_pressed(BTN_START)) {
	xor	a,#0x01
	jr	Z, 00108$
;src/main.c:226: game_mode = MODE_TITLE;
	xor	a, a
	ld	(#_game_mode),a
;src/main.c:227: break;
	jr	00113$
00108$:
;src/main.c:229: gfx_vsync();
	call	_gfx_vsync
	jr	00110$
00113$:
;src/main.c:231: }
	inc	sp
	inc	sp
	ret
___str_2:
	.ascii "GAME"
	.db 0x00
___str_3:
	.ascii "OVER"
	.db 0x00
___str_4:
	.ascii "P1WIN"
	.db 0x00
___str_5:
	.ascii "P2WIN"
	.db 0x00
___str_6:
	.ascii "TIE"
	.db 0x00
;src/main.c:236: void main(void) {
;	---------------------------------
; Function main
; ---------------------------------
_main::
;src/main.c:238: dawg_init();
	call	_dawg_init
;src/main.c:239: gfx_init();
	call	_gfx_init
;src/main.c:242: rng_seed(DIV_REG | ((uint16_t)DIV_REG << 8));
	ldh	a, (#0xff04)
	ld	c, a
	ldh	a, (#0xff04)
	ld	d, a
	ld	e, c
	call	_rng_seed
;src/main.c:244: game_mode = MODE_TITLE;
	xor	a, a
	ld	(#_game_mode),a
;src/main.c:247: while (1) {
00107$:
;src/main.c:248: switch (game_mode) {
	ld	a, #0x03
	ld	hl, #_game_mode
	sub	a, (hl)
	jr	C, 00105$
	ld	c, (hl)
	ld	b, #0x00
	ld	hl, #00125$
	add	hl, bc
	add	hl, bc
	ld	c, (hl)
	inc	hl
	ld	h, (hl)
	ld	l, c
	jp	(hl)
00125$:
	.dw	00101$
	.dw	00102$
	.dw	00103$
	.dw	00104$
;src/main.c:249: case MODE_TITLE:
00101$:
;src/main.c:250: title_screen();
	call	_title_screen
;src/main.c:251: new_game();
	call	_new_game
;src/main.c:252: break;
	jr	00105$
;src/main.c:254: case MODE_PLAY_HUMAN:
00102$:
;src/main.c:255: human_input();
	call	_human_input
;src/main.c:256: break;
	jr	00105$
;src/main.c:258: case MODE_AI_THINKING:
00103$:
;src/main.c:259: ai_play();
	call	_ai_play
;src/main.c:260: break;
	jr	00105$
;src/main.c:262: case MODE_GAME_OVER:
00104$:
;src/main.c:263: game_over_screen();
	call	_game_over_screen
;src/main.c:265: }
00105$:
;src/main.c:267: gfx_vsync();
	call	_gfx_vsync
;src/main.c:269: }
	jr	00107$
	.area _CODE
	.area _INITIALIZER
	.area _CABS (ABS)
