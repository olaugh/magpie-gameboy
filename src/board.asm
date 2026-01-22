;--------------------------------------------------------
; File Created by SDCC : free open source ISO C Compiler
; Version 4.5.1 #15267 (Mac OS X ppc)
;--------------------------------------------------------
	.module board
	
;--------------------------------------------------------
; Public variables in this module
;--------------------------------------------------------
	.globl _memset
	.globl _dawg_letter_accepts
	.globl _dawg_follow_arc
	.globl _dawg_get_root
	.globl _board_init
	.globl _board_place_tile
	.globl _board_get_tile
	.globl _board_is_empty
	.globl _board_apply_move
	.globl _board_compute_cross_set
;--------------------------------------------------------
; special function registers
;--------------------------------------------------------
	.area _HRAM
;--------------------------------------------------------
; ram data
;--------------------------------------------------------
	.area _DATA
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
;src/board.c:29: void board_init(Board *board) {
;	---------------------------------
; Function board_init
; ---------------------------------
_board_init::
	add	sp, #-7
;src/board.c:31: memset(board->letters, 0, BOARD_SIZE);
	ld	c,e
	ld	b,d
	ld	hl, #0x00e1
	push	hl
	ld	l, h
	push	hl
	push	de
	call	_memset
	add	sp, #6
;src/board.c:32: memset(board->bonuses, 0, sizeof(board->bonuses));
	ld	hl, #0x00e1
	add	hl, bc
	ld	de, #0x0071
	push	de
	ld	de, #0x0000
	push	de
	push	hl
	call	_memset
	add	sp, #6
;src/board.c:33: board->tiles_played = 0;
	ld	hl, #0x0152
	add	hl, bc
	ld	(hl), #0x00
;src/board.c:36: for (uint8_t row = 0; row < BOARD_DIM; row++) {
	ld	hl, #0x00e1
	add	hl, bc
	inc	sp
	inc	sp
	push	hl
	ldhl	sp,	#5
	ld	(hl), #0x00
00113$:
	ldhl	sp,	#5
;src/board.c:37: for (uint8_t col = 0; col < BOARD_DIM; col++) {
	ld	a,(hl)
	cp	a,#0x0f
	jp	NC,00115$
	sub	a, #0x08
	ld	a, #0x00
	rla
	ldhl	sp,	#2
	ld	(hl), a
	ldhl	sp,	#6
	ld	(hl), #0x00
00110$:
	ldhl	sp,	#6
	ld	a, (hl)
	sub	a, #0x0f
	jr	NC, 00114$
;src/board.c:39: uint8_t qrow = (row < 8) ? row : (14 - row);
	ldhl	sp,	#2
	ld	a, (hl)
	or	a, a
	jr	Z, 00117$
	ldhl	sp,	#5
	ld	a, (hl-)
	ld	(hl), a
	jr	00118$
00117$:
	ldhl	sp,	#5
	ld	a, (hl-)
	ld	(hl), a
	ld	a, #0x0e
	sub	a, (hl)
	ld	(hl), a
00118$:
	ldhl	sp,	#4
	ld	a, (hl-)
	ld	(hl), a
;src/board.c:40: uint8_t qcol = (col < 8) ? col : (14 - col);
	ldhl	sp,	#6
	ld	a, (hl-)
	dec	hl
	ld	(hl+), a
	inc	hl
	ld	a, (hl)
	sub	a, #0x08
	jr	NC, 00119$
	ld	c, (hl)
	jr	00120$
00119$:
	ld	a, #0x0e
	ldhl	sp,	#4
	sub	a, (hl)
	ld	c, a
00120$:
;src/board.c:41: uint8_t bonus = BONUS_QUARTER[qrow * 8 + qcol];
	ldhl	sp,	#3
	ld	a, (hl)
	add	a, a
	add	a, a
	add	a, a
	add	a, c
	ld	l, a
	ld	h, #0x00
	ld	de, #_BONUS_QUARTER
	add	hl, de
	ld	c, (hl)
;src/board.c:43: uint8_t idx = row * BOARD_DIM + col;
	ldhl	sp,	#5
	ld	a, (hl-)
	ld	e, a
	add	a, a
	add	a, a
	add	a, a
	add	a, a
	sub	a, e
	add	a, (hl)
	ld	b, a
;src/board.c:44: SET_BONUS(board, idx, bonus);
	ld	e, b
	srl	e
	ld	d, #0x00
	pop	hl
	push	hl
	add	hl, de
	ld	e, l
	ld	d, h
	ld	a, (de)
	bit	0, b
	jr	Z, 00102$
	and	a, #0x0f
	ld	b, a
	ld	a, c
	swap	a
	and	a, #0xf0
	or	a, b
	ld	(de), a
	jr	00105$
00102$:
	and	a, #0xf0
	or	a, c
	ld	(de), a
00105$:
;src/board.c:37: for (uint8_t col = 0; col < BOARD_DIM; col++) {
	ldhl	sp,	#6
	inc	(hl)
	jr	00110$
00114$:
;src/board.c:36: for (uint8_t row = 0; row < BOARD_DIM; row++) {
	ldhl	sp,	#5
	inc	(hl)
	jp	00113$
00115$:
;src/board.c:47: }
	add	sp, #7
	ret
_BONUS_QUARTER:
	.db #0x04	; 4
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x01	; 1
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x03	; 3
	.db #0x00	; 0
	.db #0x03	; 3
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x02	; 2
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x03	; 3
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x01	; 1
	.db #0x00	; 0
	.db #0x01	; 1
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x03	; 3
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x01	; 1
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x03	; 3
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x02	; 2
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x02	; 2
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x01	; 1
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x01	; 1
	.db #0x00	; 0
	.db #0x03	; 3
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x01	; 1
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x05	; 5
;src/board.c:52: void board_place_tile(Board *board, uint8_t row, uint8_t col, MachineLetter tile) {
;	---------------------------------
; Function board_place_tile
; ---------------------------------
_board_place_tile::
	ld	c, e
	ld	b, d
;src/board.c:53: uint8_t idx = row * BOARD_DIM + col;
	ld	e, a
	add	a, a
	add	a, a
	add	a, a
	add	a, a
	sub	a, e
	ldhl	sp,	#2
	ld	e, (hl)
	add	a, e
;src/board.c:54: if (board->letters[idx] == EMPTY_SQUARE) {
	add	a, c
	ld	e, a
	ld	a, #0x00
	adc	a, b
	ld	d, a
	ld	a, (de)
	or	a, a
	jr	NZ, 00102$
;src/board.c:55: board->tiles_played++;
	ld	hl, #0x0152
	add	hl, bc
	inc	(hl)
00102$:
;src/board.c:57: board->letters[idx] = tile;
	ldhl	sp,	#3
	ld	a, (hl)
	ld	(de), a
;src/board.c:58: }
	pop	hl
	pop	af
	jp	(hl)
;src/board.c:63: MachineLetter board_get_tile(const Board *board, uint8_t row, uint8_t col) {
;	---------------------------------
; Function board_get_tile
; ---------------------------------
_board_get_tile::
	push	de
;src/board.c:64: return board->letters[row * BOARD_DIM + col];
	ld	c, a
	ld	b, #0x00
	ld	l, c
	ld	h, b
	add	hl, hl
	add	hl, bc
	add	hl, hl
	add	hl, bc
	add	hl, hl
	add	hl, bc
	ld	c, l
	ld	b, h
	ldhl	sp,	#4
	ld	a, (hl)
	ld	e, #0x00
	add	a, c
	ld	c, a
	ld	a, e
	adc	a, b
	ld	b, a
	pop	hl
	push	hl
	add	hl, bc
	ld	c, l
	ld	b, h
	ld	a, (bc)
;src/board.c:65: }
	inc	sp
	inc	sp
	pop	hl
	inc	sp
	jp	(hl)
;src/board.c:70: uint8_t board_is_empty(const Board *board, uint8_t row, uint8_t col) {
;	---------------------------------
; Function board_is_empty
; ---------------------------------
_board_is_empty::
	push	de
;src/board.c:71: return board->letters[row * BOARD_DIM + col] == EMPTY_SQUARE;
	ld	c, a
	ld	b, #0x00
	ld	l, c
	ld	h, b
	add	hl, hl
	add	hl, bc
	add	hl, hl
	add	hl, bc
	add	hl, hl
	add	hl, bc
	ld	c, l
	ld	b, h
	ldhl	sp,	#4
	ld	a, (hl)
	ld	e, #0x00
	add	a, c
	ld	c, a
	ld	a, e
	adc	a, b
	ld	b, a
	pop	hl
	push	hl
	add	hl, bc
	ld	c, l
	ld	b, h
	ld	a, (bc)
	or	a, a
	ld	a, #0x01
	jr	Z, 00104$
	xor	a, a
00104$:
;src/board.c:72: }
	inc	sp
	inc	sp
	pop	hl
	inc	sp
	jp	(hl)
;src/board.c:77: void board_apply_move(Board *board, const Move *move) {
;	---------------------------------
; Function board_apply_move
; ---------------------------------
_board_apply_move::
	add	sp, #-11
	ldhl	sp,	#6
	ld	a, e
	ld	(hl+), a
;src/board.c:78: uint8_t row = move->row_start;
	ld	a, d
	ld	(hl+), a
	ld	e, c
	ld	d, b
	inc	de
	inc	de
	ld	a, (de)
;src/board.c:79: uint8_t col = move->col_start;
	ld	(hl+), a
	ld	e, c
	ld	d, b
	inc	de
	inc	de
	inc	de
	ld	a, (de)
	ld	(hl), a
;src/board.c:81: for (uint8_t i = 0; i < move->tiles_length; i++) {
	ld	hl, #0x0007
	add	hl, bc
	inc	sp
	inc	sp
	push	hl
	ld	hl, #0x0006
	add	hl, bc
	push	hl
	ld	a, l
	ldhl	sp,	#4
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#3
	ld	(hl), a
	ld	hl, #0x0005
	add	hl, bc
	push	hl
	ld	a, l
	ldhl	sp,	#6
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#5
	ld	(hl), a
	ldhl	sp,	#10
	ld	(hl), #0x00
00108$:
	ldhl	sp,#4
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	a, (de)
	ld	c, a
	ldhl	sp,	#10
	ld	a, (hl)
	sub	a, c
	jr	NC, 00110$
;src/board.c:82: MachineLetter tile = move->tiles[i];
	pop	de
	push	de
	ld	l, (hl)
	ld	h, #0x00
	add	hl, de
	ld	c, l
	ld	b, h
	ld	a, (bc)
;src/board.c:84: if (tile != PLAYED_THROUGH_MARKER) {
	cp	a, #0xff
	jr	Z, 00102$
;src/board.c:85: board_place_tile(board, row, col, tile);
	push	af
	inc	sp
	ldhl	sp,	#10
	ld	a, (hl-)
	push	af
	inc	sp
	ld	a, (hl-)
	dec	hl
	ld	e, (hl)
	inc	hl
	ld	d, (hl)
	call	_board_place_tile
00102$:
;src/board.c:88: if (move->dir == DIR_HORIZONTAL) {
	ldhl	sp,#2
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	a, (de)
	or	a, a
	jr	NZ, 00104$
;src/board.c:89: col++;
	ldhl	sp,	#9
	inc	(hl)
	jr	00109$
00104$:
;src/board.c:91: row++;
	ldhl	sp,	#8
	inc	(hl)
00109$:
;src/board.c:81: for (uint8_t i = 0; i < move->tiles_length; i++) {
	ldhl	sp,	#10
	inc	(hl)
	jr	00108$
00110$:
;src/board.c:94: }
	add	sp, #11
	ret
;src/board.c:110: CrossSet board_compute_cross_set(const Board *board, uint8_t row, uint8_t col,
;	---------------------------------
; Function board_compute_cross_set
; ---------------------------------
_board_compute_cross_set::
	add	sp, #-63
	ldhl	sp,	#59
	ld	(hl), e
	inc	hl
	ld	(hl), d
	dec	hl
	dec	hl
;src/board.c:112: uint8_t idx = row * BOARD_DIM + col;
	ld	(hl), a
	ld	c, a
	add	a, a
	add	a, a
	add	a, a
	add	a, a
	sub	a, c
	ld	c, a
	ldhl	sp,	#65
	ld	a, (hl)
	ldhl	sp,	#57
;src/board.c:115: if (board->letters[idx] != EMPTY_SQUARE) {
	ld	(hl+), a
	inc	hl
	add	a, c
	ld	e, a
	ld	d, #0x00
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	add	hl, de
	ld	c, l
	ld	b, h
	ld	a, (bc)
	ldhl	sp,	#62
	ld	(hl), a
	or	a, a
	jr	Z, 00102$
;src/board.c:116: *cross_score = -1;
	ldhl	sp,	#67
	ld	b, (hl)
	inc	hl
	ld	c, (hl)
	ld	l, b
	ld	h, c
	ld	(hl), #0xff
	inc	hl
	ld	(hl), #0xff
;src/board.c:117: return EMPTY_CROSS_SET;
	ld	bc, #0x0000
	ld	d, b
	ld	e, c
	jp	00177$
00102$:
;src/board.c:121: int8_t dr = (dir == DIR_HORIZONTAL) ? 1 : 0;  /* Cross direction is vertical if playing horizontal */
	ldhl	sp,	#66
	ld	a, (hl)
	or	a, a
	jr	NZ, 00179$
	ldhl	sp,	#62
	ld	(hl), #0x01
	jr	00180$
00179$:
	ldhl	sp,	#62
	ld	(hl), #0x00
00180$:
	ldhl	sp,	#62
	ld	a, (hl)
	ldhl	sp,	#46
	ld	(hl), a
;src/board.c:122: int8_t dc = (dir == DIR_HORIZONTAL) ? 0 : 1;
	ldhl	sp,	#66
	ld	a, (hl)
	or	a, a
	jr	NZ, 00181$
	ldhl	sp,	#62
	ld	(hl), #0x00
	jr	00182$
00181$:
	ldhl	sp,	#62
	ld	(hl), #0x01
00182$:
	ldhl	sp,	#62
	ld	a, (hl)
	ldhl	sp,	#47
	ld	(hl), a
;src/board.c:127: int8_t r = row - dr;
	ldhl	sp,	#58
	ld	a, (hl)
	ldhl	sp,	#55
	ld	(hl), a
	ldhl	sp,	#46
	sub	a, (hl)
	ldhl	sp,	#61
	ld	(hl), a
	ldhl	sp,	#54
	ld	(hl), a
;src/board.c:128: int8_t c = col - dc;
	ldhl	sp,	#57
	ld	a, (hl)
	ldhl	sp,	#47
	sub	a, (hl)
	ldhl	sp,	#62
	ld	(hl), a
	ldhl	sp,	#56
	ld	(hl), a
;src/board.c:130: while (r >= 0 && c >= 0 && r < BOARD_DIM && c < BOARD_DIM) {
00108$:
	ldhl	sp,	#54
	bit	7, (hl)
	jr	NZ, 00110$
	inc	hl
	inc	hl
	bit	7, (hl)
	jr	NZ, 00110$
	dec	hl
	dec	hl
	ld	a, (hl)
	sub	a, #0x0f
	jr	NC, 00110$
	inc	hl
	inc	hl
	ld	a, (hl)
	sub	a, #0x0f
	jr	NC, 00110$
;src/board.c:131: uint8_t tidx = r * BOARD_DIM + c;
	dec	hl
	dec	hl
	ld	a, (hl+)
	inc	hl
	ld	c, a
	add	a, a
	add	a, a
	add	a, a
	add	a, a
	sub	a, c
	add	a, (hl)
;src/board.c:132: if (board->letters[tidx] == EMPTY_SQUARE) break;
	ld	e, a
	ld	d, #0x00
	ldhl	sp,	#59
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	add	hl, de
	ld	c, l
	ld	b, h
	ld	a, (bc)
	or	a, a
	jr	Z, 00110$
;src/board.c:133: r -= dr;
	ldhl	sp,	#54
	ld	a, (hl)
	ldhl	sp,	#46
	sub	a, (hl)
	ldhl	sp,	#54
;src/board.c:134: c -= dc;
	ld	(hl+), a
	inc	hl
	ld	a, (hl)
	ldhl	sp,	#47
	sub	a, (hl)
	ldhl	sp,	#56
	ld	(hl), a
	jr	00108$
00110$:
;src/board.c:138: r += dr;
	ldhl	sp,	#54
	ld	a, (hl)
	ldhl	sp,	#46
	add	a, (hl)
	ld	c, a
;src/board.c:139: c += dc;
	ldhl	sp,	#56
	ld	a, (hl)
	ldhl	sp,	#47
	add	a, (hl)
	ld	b, a
;src/board.c:140: while (r != row || c != col) {
	ldhl	sp,	#56
	ld	(hl), #0x00
00112$:
	ld	a, c
	ldhl	sp,	#53
	ld	(hl+), a
	rlca
	sbc	a, a
	ld	(hl), a
	ldhl	sp,	#58
	ld	e, (hl)
	ld	d, #0x00
	ldhl	sp,	#53
	ld	a, (hl)
	sub	a, e
	jr	NZ, 00113$
	inc	hl
	ld	a, (hl)
	sub	a, d
	jr	NZ, 00113$
	ld	a, b
	ldhl	sp,	#53
	ld	(hl+), a
	rlca
	sbc	a, a
	ld	(hl), a
	ldhl	sp,	#65
	ld	e, (hl)
	ld	d, #0x00
	ldhl	sp,	#53
	ld	a, (hl)
	sub	a, e
	jr	NZ, 00535$
	inc	hl
	ld	a, (hl)
	sub	a, d
	jr	Z, 00234$
00535$:
00113$:
;src/board.c:141: uint8_t tidx = r * BOARD_DIM + c;
	ld	a, c
	add	a, a
	add	a, a
	add	a, a
	add	a, a
	sub	a, c
	add	a, b
	ldhl	sp,	#52
	ld	(hl), a
;src/board.c:142: prefix[prefix_len++] = UNBLANKED(board->letters[tidx]);
	push	hl
	ld	hl, #18
	add	hl, sp
	ld	e, l
	ld	d, h
	pop	hl
	ldhl	sp,	#56
	ld	l, (hl)
	ld	h, #0x00
	add	hl, de
	push	hl
	ld	a, l
	ldhl	sp,	#55
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#54
	ld	(hl+), a
	inc	hl
	inc	(hl)
	ldhl	sp,#59
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ldhl	sp,	#52
	ld	l, (hl)
	ld	h, #0x00
	add	hl, de
	ld	e, l
	ld	d, h
	ld	a, (de)
	res	7, a
	ldhl	sp,	#53
	ld	e, (hl)
	inc	hl
	ld	h, (hl)
	ld	l, e
	ld	(hl), a
;src/board.c:143: r += dr;
	ld	a, c
	ldhl	sp,	#46
	add	a, (hl)
;src/board.c:144: c += dc;
	inc	hl
	ld	c, a
	ld	a, b
	add	a, (hl)
	ld	b, a
	jr	00112$
00234$:
	ldhl	sp,	#56
	ld	a, (hl)
	ldhl	sp,	#48
	ld	(hl), a
;src/board.c:150: r = row + dr;
	ldhl	sp,	#55
	ld	a, (hl)
	ldhl	sp,	#46
	add	a, (hl)
	ldhl	sp,	#49
	ld	(hl), a
	ldhl	sp,	#56
;src/board.c:151: c = col + dc;
	ld	(hl+), a
	ld	a, (hl)
	ldhl	sp,	#47
	add	a, (hl)
	ldhl	sp,	#50
	ld	(hl), a
	ldhl	sp,	#57
	ld	(hl), a
;src/board.c:153: while (r >= 0 && c >= 0 && r < BOARD_DIM && c < BOARD_DIM) {
	ld	b, #0x00
00120$:
	ldhl	sp,	#56
	bit	7, (hl)
	jr	NZ, 00235$
	inc	hl
	bit	7, (hl)
	jr	NZ, 00235$
	dec	hl
	ld	a, (hl)
	sub	a, #0x0f
	jr	NC, 00235$
	inc	hl
	ld	a, (hl)
	sub	a, #0x0f
	jr	NC, 00235$
;src/board.c:154: uint8_t tidx = r * BOARD_DIM + c;
	dec	hl
	ld	a, (hl+)
	ld	e, a
	add	a, a
	add	a, a
	add	a, a
	add	a, a
	sub	a, e
	add	a, (hl)
;src/board.c:155: if (board->letters[tidx] == EMPTY_SQUARE) break;
	inc	hl
	inc	hl
	ld	e, a
	ld	d, #0x00
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	add	hl, de
	ld	e, l
	ld	d, h
	ld	a, (de)
	ld	c, a
	or	a, a
	jr	Z, 00235$
;src/board.c:156: suffix[suffix_len++] = UNBLANKED(board->letters[tidx]);
	ld	e, b
	ld	d, #0x00
	ld	hl, #31
	add	hl, sp
	add	hl, de
	inc	b
	res	7, c
	ld	(hl), c
;src/board.c:157: r += dr;
	ldhl	sp,	#56
	ld	a, (hl)
	ldhl	sp,	#46
	add	a, (hl)
	ldhl	sp,	#56
;src/board.c:158: c += dc;
	ld	(hl+), a
	ld	a, (hl)
	ldhl	sp,	#47
	add	a, (hl)
	ldhl	sp,	#57
	ld	(hl), a
	jr	00120$
00235$:
	ldhl	sp,	#51
	ld	(hl), b
;src/board.c:162: if (prefix_len == 0 && suffix_len == 0) {
	ldhl	sp,	#48
	ld	a, (hl)
	or	a, a
	jr	NZ, 00124$
	or	a, b
	jr	NZ, 00124$
;src/board.c:163: *cross_score = -1;  /* No cross-word */
	ldhl	sp,	#67
	ld	b, (hl)
	inc	hl
	ld	c, (hl)
	ld	l, b
	ld	h, c
	ld	(hl), #0xff
	inc	hl
	ld	(hl), #0xff
;src/board.c:164: return TRIVIAL_CROSS_SET;
	ld	bc, #0xfffe
	ld	de, #0x07ff
	jp	00177$
00124$:
;src/board.c:168: int16_t cs = 0;
	xor	a, a
	ldhl	sp,	#56
	ld	(hl+), a
	ld	(hl), a
;src/board.c:169: r = row - dr;
;src/board.c:170: c = col - dc;
;src/board.c:171: while (r >= 0 && c >= 0) {
00131$:
	ldhl	sp,	#61
	bit	7, (hl)
	jr	NZ, 00133$
	inc	hl
	bit	7, (hl)
	jr	NZ, 00133$
;src/board.c:172: uint8_t tidx = r * BOARD_DIM + c;
	dec	hl
	ld	a, (hl+)
	ld	c, a
	add	a, a
	add	a, a
	add	a, a
	add	a, a
	sub	a, c
	add	a, (hl)
;src/board.c:173: MachineLetter tile = board->letters[tidx];
	ld	e, a
	ld	d, #0x00
	ldhl	sp,	#59
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	add	hl, de
	ld	c, l
	ld	b, h
	ld	a, (bc)
	ldhl	sp,	#55
;src/board.c:174: if (tile == EMPTY_SQUARE) break;
	ld	(hl), a
	or	a, a
	jr	Z, 00133$
;src/board.c:175: if (!IS_BLANKED(tile)) {
	push	hl
	bit	7, (hl)
	pop	hl
	jr	NZ, 00129$
;src/board.c:176: cs += TILE_SCORES[tile];
	ldhl	sp,	#55
	ld	e, (hl)
	ld	d, #0x00
	ld	hl, #_TILE_SCORES
	add	hl, de
	push	hl
	ld	a, l
	ldhl	sp,	#56
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#55
	ld	(hl-), a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	a, (de)
	ld	(hl), a
	ldhl	sp,	#52
	ld	(hl+), a
	ld	(hl), #0x00
	ldhl	sp,	#56
	ld	a, (hl-)
	dec	hl
	ld	(hl), a
	ldhl	sp,	#57
	ld	a, (hl-)
	dec	hl
	ld	(hl-), a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ldhl	sp,	#52
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	add	hl, de
	push	hl
	ld	a, l
	ldhl	sp,	#58
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#57
	ld	(hl), a
00129$:
;src/board.c:178: r -= dr;
	ldhl	sp,	#61
	ld	a, (hl)
	ldhl	sp,	#46
	sub	a, (hl)
	ldhl	sp,	#61
;src/board.c:179: c -= dc;
	ld	(hl+), a
	ld	a, (hl)
	ldhl	sp,	#47
	sub	a, (hl)
	ldhl	sp,	#62
	ld	(hl), a
	jr	00131$
00133$:
;src/board.c:181: r = row + dr;
	ldhl	sp,	#49
;src/board.c:182: c = col + dc;
	ld	a, (hl+)
	ld	c, a
	ld	b, (hl)
;src/board.c:183: while (r < BOARD_DIM && c < BOARD_DIM) {
00139$:
	ld	a, c
	xor	a, #0x80
	sub	a, #0x8f
	jr	NC, 00141$
	ld	a, b
	xor	a, #0x80
	sub	a, #0x8f
	jr	NC, 00141$
;src/board.c:184: uint8_t tidx = r * BOARD_DIM + c;
	ld	a, c
	add	a, a
	add	a, a
	add	a, a
	add	a, a
	sub	a, c
	add	a, b
;src/board.c:185: MachineLetter tile = board->letters[tidx];
	ld	e, a
	ld	d, #0x00
	ldhl	sp,	#59
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	add	hl, de
	ld	e, l
	ld	d, h
	ld	a, (de)
;src/board.c:186: if (tile == EMPTY_SQUARE) break;
	or	a, a
	jr	Z, 00141$
;src/board.c:187: if (!IS_BLANKED(tile)) {
	bit	7, a
	jr	NZ, 00137$
;src/board.c:188: cs += TILE_SCORES[tile];
	ld	l, a
	ld	h, #0x00
	ld	de, #_TILE_SCORES
	add	hl, de
	ld	a, (hl)
	ldhl	sp,	#61
	ld	(hl+), a
	ld	(hl), #0x00
	ldhl	sp,	#56
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ldhl	sp,	#61
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	add	hl, de
	ld	e, l
	ld	a, h
	ldhl	sp,	#56
	ld	(hl), e
	inc	hl
	ld	(hl), a
00137$:
;src/board.c:190: r += dr;
	ld	a, c
	ldhl	sp,	#46
	add	a, (hl)
;src/board.c:191: c += dc;
	inc	hl
	ld	c, a
	ld	a, b
	add	a, (hl)
	ld	b, a
	jr	00139$
00141$:
;src/board.c:193: *cross_score = cs;
	ldhl	sp,	#67
	ld	a, (hl+)
	ld	c, a
	ld	b, (hl)
	ldhl	sp,	#56
	ld	a, (hl+)
	ld	(bc), a
	inc	bc
	ld	a, (hl)
	ld	(bc), a
;src/board.c:199: CrossSet cross_set = 0;
	xor	a, a
	ldhl	sp,	#54
	ld	(hl+), a
	ld	(hl+), a
	ld	(hl+), a
	ld	(hl), a
;src/board.c:202: uint32_t dawg_root = dawg_get_root();
	call	_dawg_get_root
	ldhl	sp,	#4
	ld	a, c
	ld	(hl+), a
	ld	a, b
	ld	(hl+), a
	ld	a, e
	ld	(hl+), a
	ld	(hl), d
;src/board.c:203: uint32_t node = dawg_root;
	ldhl	sp,	#4
	ld	d, h
	ld	e, l
	ldhl	sp,	#8
	ld	a, (de)
	ld	(hl+),	a
	inc	de
	ld	a, (de)
	ld	(hl+),	a
	inc	de
	ld	a, (de)
	ld	(hl+),	a
	inc	de
	ld	a, (de)
	ld	(hl), a
;src/board.c:205: for (uint8_t i = 0; i < prefix_len && node != 0; i++) {
	ldhl	sp,	#62
	ld	(hl), #0x00
00169$:
	ldhl	sp,	#62
	ld	a, (hl)
	ldhl	sp,	#48
	sub	a, (hl)
	jr	NC, 00142$
	ldhl	sp,	#11
	ld	a, (hl-)
	or	a, (hl)
	dec	hl
	or	a, (hl)
	dec	hl
	or	a, (hl)
	jr	Z, 00142$
;src/board.c:206: node = dawg_follow_arc(node, prefix[i]);
	push	hl
	ld	hl, #18
	add	hl, sp
	ld	e, l
	ld	d, h
	pop	hl
	ldhl	sp,	#62
	ld	l, (hl)
	ld	h, #0x00
	add	hl, de
	push	hl
	ld	a, l
	ldhl	sp,	#54
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#53
	ld	(hl-), a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	a, (de)
	push	af
	inc	sp
	ldhl	sp,	#9
	ld	a, (hl+)
	ld	c, a
	ld	a, (hl+)
	ld	b, a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	call	_dawg_follow_arc
	ldhl	sp,	#8
	ld	a, c
	ld	(hl+), a
	ld	a, b
	ld	(hl+), a
	ld	a, e
	ld	(hl+), a
	ld	(hl), d
;src/board.c:205: for (uint8_t i = 0; i < prefix_len && node != 0; i++) {
	ldhl	sp,	#62
	inc	(hl)
	jr	00169$
00142$:
;src/board.c:209: if (node == 0 && prefix_len > 0) {
	ldhl	sp,	#11
	ld	a, (hl-)
	or	a, (hl)
	dec	hl
	or	a, (hl)
	dec	hl
	or	a, (hl)
	jr	NZ, 00144$
	ldhl	sp,	#48
	ld	a, (hl)
	or	a, a
	jr	Z, 00144$
;src/board.c:211: return EMPTY_CROSS_SET;
	ld	bc, #0x0000
	ld	d, b
	ld	e, c
	jp	00177$
00144$:
;src/board.c:214: if (node == 0) {
	ldhl	sp,	#11
	ld	a, (hl-)
	or	a, (hl)
	dec	hl
	or	a, (hl)
	dec	hl
	or	a, (hl)
	jr	NZ, 00233$
;src/board.c:215: node = dawg_root;
	ldhl	sp,	#4
	ld	d, h
	ld	e, l
	ldhl	sp,	#8
	ld	a, (de)
	ld	(hl+),	a
	inc	de
	ld	a, (de)
	ld	(hl+),	a
	inc	de
	ld	a, (de)
	ld	(hl+),	a
	inc	de
	ld	a, (de)
	ld	(hl), a
;src/board.c:219: for (MachineLetter letter = ML_A; letter <= ML_Z; letter++) {
00233$:
	ldhl	sp,	#61
	ld	(hl), #0x01
00176$:
	ld	a, #0x1a
	ldhl	sp,	#61
	sub	a, (hl)
	jp	C, 00166$
;src/board.c:220: uint32_t next = dawg_follow_arc(node, letter);
	ld	a, (hl)
	push	af
	inc	sp
	ldhl	sp,	#9
	ld	a, (hl+)
	ld	c, a
	ld	a, (hl+)
	ld	b, a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	call	_dawg_follow_arc
	pop	hl
	push	bc
	ldhl	sp,	#2
	ld	a, e
	ld	(hl+), a
	ld	(hl), d
	ldhl	sp,	#0
	ld	d, h
	ld	e, l
	ldhl	sp,	#12
	ld	a, (de)
	ld	(hl+),	a
	inc	de
	ld	a, (de)
	ld	(hl+),	a
	inc	de
	ld	a, (de)
	ld	(hl+),	a
	inc	de
	ld	a, (de)
	ld	(hl), a
;src/board.c:221: if (next == 0) continue;
	ldhl	sp,	#3
	ld	a, (hl-)
	or	a, (hl)
	dec	hl
	or	a, (hl)
	dec	hl
	or	a, (hl)
	jp	Z, 00165$
;src/board.c:224: uint32_t snode = next;
;src/board.c:225: uint8_t valid = 1;
	ldhl	sp,	#50
	ld	(hl), #0x01
;src/board.c:227: for (uint8_t i = 0; i < suffix_len && snode != 0; i++) {
	ldhl	sp,	#62
	ld	(hl), #0x00
00173$:
	ldhl	sp,	#62
	ld	a, (hl)
	ldhl	sp,	#51
	sub	a, (hl)
	jr	NC, 00155$
	ldhl	sp,	#15
	ld	a, (hl-)
	or	a, (hl)
	dec	hl
	or	a, (hl)
	dec	hl
	or	a, (hl)
	jr	Z, 00155$
;src/board.c:228: if (i == suffix_len - 1) {
	ldhl	sp,	#51
	ld	a, (hl+)
	ld	(hl+), a
	xor	a, a
	ld	(hl-), a
	ld	a, (hl+)
	ld	c, a
	ld	b, (hl)
	dec	bc
	ldhl	sp,	#62
	ld	e, (hl)
	ld	d, #0x00
	ld	a, e
	sub	a, c
	jr	NZ, 00153$
	ld	a, d
	sub	a, b
	jr	NZ, 00153$
;src/board.c:230: if (!dawg_letter_accepts(snode, suffix[i])) {
	push	hl
	ld	hl, #33
	add	hl, sp
	ld	e, l
	ld	d, h
	pop	hl
	ldhl	sp,	#62
	ld	l, (hl)
	ld	h, #0x00
	add	hl, de
	ld	c, l
	ld	b, h
	ld	a, (bc)
	push	af
	inc	sp
	ldhl	sp,	#13
	ld	a, (hl+)
	ld	c, a
	ld	a, (hl+)
	ld	b, a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	call	_dawg_letter_accepts
	or	a, a
	jr	NZ, 00174$
;src/board.c:231: valid = 0;
	ldhl	sp,	#50
	ld	(hl), #0x00
	jr	00174$
00153$:
;src/board.c:234: snode = dawg_follow_arc(snode, suffix[i]);
	push	hl
	ld	hl, #33
	add	hl, sp
	ld	e, l
	ld	d, h
	pop	hl
	ldhl	sp,	#62
	ld	l, (hl)
	ld	h, #0x00
	add	hl, de
	ld	c, l
	ld	b, h
	ld	a, (bc)
	push	af
	inc	sp
	ldhl	sp,	#13
	ld	a, (hl+)
	ld	c, a
	ld	a, (hl+)
	ld	b, a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	call	_dawg_follow_arc
	ldhl	sp,	#12
	ld	a, c
	ld	(hl+), a
	ld	a, b
	ld	(hl+), a
	ld	a, e
	ld	(hl+), a
	ld	(hl), d
00174$:
;src/board.c:227: for (uint8_t i = 0; i < suffix_len && snode != 0; i++) {
	ldhl	sp,	#62
	inc	(hl)
	jr	00173$
00155$:
;src/board.c:238: if (snode == 0 && suffix_len > 0) {
	ldhl	sp,	#15
	ld	a, (hl-)
	or	a, (hl)
	dec	hl
	or	a, (hl)
	dec	hl
	or	a, (hl)
	jr	NZ, 00157$
	ldhl	sp,	#51
	ld	a, (hl)
	or	a, a
	jr	Z, 00157$
;src/board.c:239: valid = 0;
	dec	hl
	ld	(hl), #0x00
00157$:
;src/board.c:243: if (suffix_len == 0) {
	ldhl	sp,	#51
	ld	a, (hl)
	or	a, a
	jr	NZ, 00162$
;src/board.c:245: uint32_t check_node = (prefix_len > 0) ? node : dawg_root;
	ldhl	sp,	#48
	ld	a, (hl)
	or	a, a
	jr	Z, 00183$
	ldhl	sp,	#8
	ld	d, h
	ld	e, l
	ldhl	sp,	#12
	ld	a, (de)
	ld	(hl+),	a
	inc	de
	ld	a, (de)
	ld	(hl+),	a
	inc	de
	ld	a, (de)
	ld	(hl+),	a
	inc	de
	ld	a, (de)
	ld	(hl), a
	jr	00184$
00183$:
	ldhl	sp,	#4
	ld	d, h
	ld	e, l
	ldhl	sp,	#12
	ld	a, (de)
	ld	(hl+),	a
	inc	de
	ld	a, (de)
	ld	(hl+),	a
	inc	de
	ld	a, (de)
	ld	(hl+),	a
	inc	de
	ld	a, (de)
	ld	(hl), a
00184$:
	ldhl	sp,	#12
	ld	a, (hl+)
	ld	c, a
	ld	a, (hl+)
	ld	b, a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
;src/board.c:246: if (!dawg_letter_accepts(check_node, letter)) {
	ldhl	sp,	#61
	ld	a, (hl)
	push	af
	inc	sp
	call	_dawg_letter_accepts
	or	a, a
	jr	NZ, 00162$
;src/board.c:247: valid = 0;
	ldhl	sp,	#50
	ld	(hl), #0x00
00162$:
;src/board.c:251: if (valid) {
	ldhl	sp,	#50
	ld	a, (hl)
	or	a, a
	jr	Z, 00165$
;src/board.c:252: cross_set |= (1UL << letter);
	ldhl	sp,	#61
	ld	a, (hl)
	push	af
	ld	bc, #0x0001
	ld	de, #0x0000
	pop	af
00542$:
	sla	c
	rl	b
	rl	e
	rl	d
	dec	a
	jr	NZ,00542$
	ldhl	sp,	#54
	ld	a, (hl)
	or	a, c
	ld	(hl+), a
	ld	a, (hl)
	or	a, b
	ld	(hl+), a
	ld	a, (hl)
	or	a, e
	ld	(hl+), a
	ld	a, (hl)
	or	a, d
	ld	(hl), a
00165$:
;src/board.c:219: for (MachineLetter letter = ML_A; letter <= ML_Z; letter++) {
	ldhl	sp,	#61
	inc	(hl)
	jp	00176$
00166$:
;src/board.c:256: return cross_set;
	ldhl	sp,	#54
	ld	c, (hl)
	inc	hl
	ld	b, (hl)
	inc	hl
	ld	e, (hl)
	inc	hl
	ld	d, (hl)
00177$:
;src/board.c:257: }
	add	sp, #63
	pop	hl
	add	sp, #4
	jp	(hl)
	.area _CODE
	.area _INITIALIZER
	.area _CABS (ABS)
