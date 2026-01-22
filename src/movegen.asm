;--------------------------------------------------------
; File Created by SDCC : free open source ISO C Compiler
; Version 4.5.1 #15267 (Mac OS X ppc)
;--------------------------------------------------------
	.module movegen
	
;--------------------------------------------------------
; Public variables in this module
;--------------------------------------------------------
	.globl _memcpy
	.globl _dawg_letter_accepts
	.globl _dawg_follow_arc
	.globl _dawg_get_root
	.globl _board_compute_cross_set
	.globl _movelist_init
	.globl _movelist_insert
	.globl _generate_moves
;--------------------------------------------------------
; special function registers
;--------------------------------------------------------
	.area _HRAM
;--------------------------------------------------------
; ram data
;--------------------------------------------------------
	.area _DATA
_gen:
	.ds 179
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
;src/movegen.c:58: void movelist_init(MoveList *moves) {
;	---------------------------------
; Function movelist_init
; ---------------------------------
_movelist_init::
;src/movegen.c:59: moves->count = 0;
	ld	hl, #0x01b8
	add	hl, de
	ld	(hl), #0x00
;src/movegen.c:60: moves->min_score = 0;
	ld	hl, #0x01b9
	add	hl, de
	xor	a, a
	ld	(hl+), a
	ld	(hl), a
;src/movegen.c:61: }
	ret
;src/movegen.c:67: void movelist_insert(MoveList *moves, const Move *move) {
;	---------------------------------
; Function movelist_insert
; ---------------------------------
_movelist_insert::
	add	sp, #-16
	ldhl	sp,	#13
	ld	a, e
	ld	(hl+), a
	ld	(hl), d
	ldhl	sp,	#11
	ld	a, c
	ld	(hl+), a
;src/movegen.c:69: if (moves->count >= MAX_MOVES && move->score <= moves->min_score) {
	ld	a, b
	ld	(hl+), a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	hl, #0x01b8
	add	hl, de
	push	hl
	ld	a, l
	ldhl	sp,	#4
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#3
	ld	(hl-), a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	a, (de)
	ldhl	sp,	#9
	ld	(hl+), a
	sub	a, #0x14
	ld	a, #0x00
	rla
	ld	(hl), a
	bit	0, (hl)
	jr	NZ, 00102$
	inc	hl
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	a, (de)
	ldhl	sp,	#7
	ld	(hl+), a
	inc	de
	ld	a, (de)
	ld	(hl), a
	ldhl	sp,#13
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	hl, #0x01b9
	add	hl, de
	ld	a, (hl+)
	ld	c, a
	ld	b, (hl)
	ldhl	sp,	#7
	ld	a, c
	sub	a, (hl)
	inc	hl
	ld	a, b
	sbc	a, (hl)
	ld	a, b
	ld	d, a
	ld	e, (hl)
	bit	7, e
	jr	Z, 00203$
	bit	7, d
	jr	NZ, 00204$
	cp	a, a
	jr	00204$
00203$:
	bit	7, d
	jr	Z, 00204$
	scf
00204$:
;src/movegen.c:70: return;
	jp	NC, 00121$
00102$:
;src/movegen.c:75: while (pos < moves->count && moves->moves[pos].score > move->score) {
	ldhl	sp,	#13
	ld	a, (hl)
	ldhl	sp,	#0
	ld	(hl), a
	ldhl	sp,	#14
	ld	a, (hl)
	ldhl	sp,	#1
	ld	(hl), a
	ldhl	sp,	#15
	ld	(hl), #0x00
00105$:
	ldhl	sp,	#15
	ld	a, (hl)
	ldhl	sp,	#9
	sub	a, (hl)
	jr	NC, 00134$
	ldhl	sp,	#15
	ld	c, (hl)
	ld	b, #0x00
	ld	l, c
	ld	h, b
	add	hl, hl
	add	hl, hl
	add	hl, bc
	add	hl, hl
	add	hl, bc
	add	hl, hl
	push	hl
	ld	a, l
	ldhl	sp,	#7
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#6
	ld	(hl), a
	pop	de
	push	de
	ld	a, (hl-)
	ld	l, (hl)
	ld	h, a
	add	hl, de
	push	hl
	ld	a, l
	ldhl	sp,	#9
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#8
	ld	(hl-), a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	a, (de)
	ld	c, a
	inc	de
	ld	a, (de)
	ld	b, a
	ldhl	sp,#11
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	a, (de)
	ld	l, a
	inc	de
	ld	a, (de)
	ld	h, a
	ld	e, b
	ld	d, h
	ld	a, l
	sub	a, c
	ld	a, h
	sbc	a, b
	bit	7, e
	jr	Z, 00205$
	bit	7, d
	jr	NZ, 00206$
	cp	a, a
	jr	00206$
00205$:
	bit	7, d
	jr	Z, 00206$
	scf
00206$:
	jr	NC, 00134$
;src/movegen.c:76: pos++;
	ldhl	sp,	#15
	inc	(hl)
	jr	00105$
00134$:
	ldhl	sp,	#15
	ld	a, (hl)
	ldhl	sp,	#4
	ld	(hl), a
;src/movegen.c:80: if (moves->count >= MAX_MOVES) {
	ldhl	sp,	#10
	bit	0, (hl)
	jp	NZ, 00111$
;src/movegen.c:82: for (uint8_t i = MAX_MOVES - 1; i > pos; i--) {
	ldhl	sp,	#13
	ld	a, (hl)
	ldhl	sp,	#5
	ld	(hl), a
	ldhl	sp,	#14
	ld	a, (hl)
	ldhl	sp,	#6
	ld	(hl), a
	ldhl	sp,	#13
	ld	a, (hl)
	ldhl	sp,	#7
	ld	(hl), a
	ldhl	sp,	#14
	ld	a, (hl)
	ldhl	sp,	#8
	ld	(hl), a
	ldhl	sp,	#15
	ld	(hl), #0x13
00116$:
	ldhl	sp,	#4
	ld	a, (hl)
	ldhl	sp,	#15
	sub	a, (hl)
	jp	NC, 00112$
;src/movegen.c:83: moves->moves[i] = moves->moves[i - 1];
	ld	a, (hl)
	ldhl	sp,	#0
	ld	(hl+), a
	ld	(hl), #0x00
	pop	de
	push	de
	ld	hl, #0x0001
	ld	a, e
	sub	a, l
	ld	e, a
	ld	a, d
	sbc	a, h
	ldhl	sp,	#10
	ld	(hl-), a
	ld	a, e
	ld	(hl+), a
	dec	hl
	ld	a, (hl+)
	ld	c, a
	ld	b, (hl)
	ld	l, c
	ld	h, b
	add	hl, hl
	add	hl, hl
	add	hl, bc
	add	hl, hl
	add	hl, bc
	add	hl, hl
	push	hl
	ld	a, l
	ldhl	sp,	#11
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#10
	ld	(hl), a
	ldhl	sp,#5
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ldhl	sp,	#9
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	add	hl, de
	ld	c, l
	ld	b, h
	ldhl	sp,	#15
	ld	e, (hl)
	ld	d, #0x00
	ld	l, e
	ld	h, d
	add	hl, hl
	add	hl, hl
	add	hl, de
	add	hl, hl
	add	hl, de
	add	hl, hl
	push	hl
	ld	a, l
	ldhl	sp,	#11
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#10
	ld	(hl-), a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ldhl	sp,	#7
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	add	hl, de
	ld	e, l
	ld	d, h
	ld	hl, #0x0016
	push	hl
	call	___memcpy
;src/movegen.c:82: for (uint8_t i = MAX_MOVES - 1; i > pos; i--) {
	ldhl	sp,	#15
	dec	(hl)
	jr	00116$
00111$:
;src/movegen.c:87: for (uint8_t i = moves->count; i > pos; i--) {
	ldhl	sp,	#9
	ld	a, (hl)
	ldhl	sp,	#15
	ld	(hl-), a
	dec	hl
	ld	a, (hl)
	ldhl	sp,	#5
	ld	(hl), a
	ldhl	sp,	#14
	ld	a, (hl)
	ldhl	sp,	#6
	ld	(hl), a
	ldhl	sp,	#13
	ld	a, (hl)
	ldhl	sp,	#7
	ld	(hl), a
	ldhl	sp,	#14
	ld	a, (hl)
	ldhl	sp,	#8
	ld	(hl), a
00119$:
	ldhl	sp,	#4
	ld	a, (hl)
	ldhl	sp,	#15
	sub	a, (hl)
	jr	NC, 00109$
;src/movegen.c:88: moves->moves[i] = moves->moves[i - 1];
	ld	c, (hl)
	xor	a, a
	ld	b, a
	dec	bc
	ld	l, c
	ld	h, b
	add	hl, hl
	add	hl, hl
	add	hl, bc
	add	hl, hl
	add	hl, bc
	add	hl, hl
	ld	c, l
	ld	b, h
	ldhl	sp,	#5
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	add	hl, bc
	push	hl
	ld	a, l
	ldhl	sp,	#11
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#10
	ld	(hl), a
	ldhl	sp,	#15
	ld	c, (hl)
	ld	b, #0x00
	ld	l, c
	ld	h, b
	add	hl, hl
	add	hl, hl
	add	hl, bc
	add	hl, hl
	add	hl, bc
	add	hl, hl
	ld	c, l
	ld	b, h
	ldhl	sp,	#7
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	add	hl, bc
	ld	e, l
	ld	d, h
	ld	bc, #0x0016
	push	bc
	ldhl	sp,	#11
	ld	a, (hl+)
	ld	c, a
	ld	b, (hl)
	call	___memcpy
;src/movegen.c:87: for (uint8_t i = moves->count; i > pos; i--) {
	ldhl	sp,	#15
	dec	(hl)
	jr	00119$
00109$:
;src/movegen.c:90: moves->count++;
	ldhl	sp,#2
	ld	a, (hl+)
	ld	e, a
	ld	a, (hl-)
	ld	d, a
	ld	a, (de)
	inc	a
	ld	e, (hl)
	inc	hl
	ld	h, (hl)
	ld	l, e
	ld	(hl), a
00112$:
;src/movegen.c:94: moves->moves[pos] = *move;
	ldhl	sp,	#11
	ld	a, (hl-)
	dec	hl
	ld	(hl), a
	ldhl	sp,	#12
	ld	a, (hl-)
	dec	hl
	ld	(hl), a
	ldhl	sp,	#4
	ld	c, (hl)
	ld	b, #0x00
	ld	l, c
	ld	h, b
	add	hl, hl
	add	hl, hl
	add	hl, bc
	add	hl, hl
	add	hl, bc
	add	hl, hl
	ld	c, l
	ld	b, h
	ldhl	sp,	#13
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	add	hl, bc
	ld	e, l
	ld	d, h
	ld	bc, #0x0016
	push	bc
	ldhl	sp,	#11
	ld	a, (hl+)
	ld	c, a
	ld	b, (hl)
	call	___memcpy
;src/movegen.c:97: if (moves->count >= MAX_MOVES) {
	ldhl	sp,#2
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	a, (de)
	sub	a, #0x14
	jr	C, 00121$
;src/movegen.c:98: moves->min_score = moves->moves[MAX_MOVES - 1].score;
	ldhl	sp,#13
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	hl, #0x01b9
	add	hl, de
	push	hl
	ld	a, l
	ldhl	sp,	#11
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#10
	ld	(hl), a
	ldhl	sp,#13
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	hl, #0x01a2
	add	hl, de
	ld	a, (hl+)
	ld	c, a
	ld	b, (hl)
	ldhl	sp,	#9
	ld	a, (hl+)
	ld	h, (hl)
	ld	l, a
	ld	a, c
	ld	(hl+), a
	ld	(hl), b
00121$:
;src/movegen.c:100: }
	add	sp, #16
	ret
;src/movegen.c:106: static void cache_row(uint8_t row, uint8_t dir) {
;	---------------------------------
; Function cache_row
; ---------------------------------
_cache_row:
	add	sp, #-9
	ldhl	sp,	#7
	ld	(hl-), a
;src/movegen.c:107: gen.current_row = row;
	ld	a, e
	ld	(hl+), a
	ld	de, #(_gen + 32)
;src/movegen.c:108: gen.dir = dir;
	ld	a, (hl-)
	ld	(de), a
	ld	de, #(_gen + 33)
;src/movegen.c:110: for (uint8_t col = 0; col < BOARD_DIM; col++) {
	ld	a, (hl+)
	inc	hl
	ld	(de), a
	ld	(hl), #0x00
00106$:
	ldhl	sp,	#8
	ld	a, (hl)
	sub	a, #0x0f
	jp	NC, 00108$
;src/movegen.c:112: if (dir == DIR_HORIZONTAL) {
	dec	hl
	dec	hl
	ld	a, (hl)
	or	a, a
	jr	NZ, 00102$
;src/movegen.c:113: r = row;
	inc	hl
	ld	a, (hl)
	ldhl	sp,	#0
	ld	(hl), a
;src/movegen.c:114: c = col;
	ldhl	sp,	#8
	ld	a, (hl)
	ldhl	sp,	#1
	ld	(hl), a
	jr	00103$
00102$:
;src/movegen.c:117: r = col;
	ldhl	sp,	#8
	ld	a, (hl)
	ldhl	sp,	#0
	ld	(hl), a
;src/movegen.c:118: c = row;
	ldhl	sp,	#7
	ld	a, (hl)
	ldhl	sp,	#1
	ld	(hl), a
00103$:
;src/movegen.c:121: uint8_t idx = r * BOARD_DIM + c;
	ldhl	sp,	#0
	ld	a, (hl+)
	ld	c, a
	add	a, a
	add	a, a
	add	a, a
	add	a, a
	sub	a, c
	ld	c, (hl)
	add	a, c
	ld	c, a
;src/movegen.c:122: gen.row_letters[col] = gen.board->letters[idx];
	ld	de, #(_gen + 59)
	ldhl	sp,	#8
	ld	l, (hl)
	ld	h, #0x00
	add	hl, de
	push	hl
	ld	a, l
	ldhl	sp,	#6
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#5
	ld	(hl), a
	ld	hl, #_gen
	ld	a, (hl+)
	ld	b, a
	ld	h, (hl)
	ld	l, b
	ld	b, #0x00
	add	hl, bc
	ld	a, (hl)
	ldhl	sp,	#4
	ld	e, (hl)
	inc	hl
	ld	h, (hl)
	ld	l, e
	ld	(hl), a
;src/movegen.c:123: gen.row_bonuses[col] = GET_BONUS(gen.board, idx);
	ld	de, #(_gen + 164)
	ldhl	sp,	#8
	ld	l, (hl)
	ld	h, #0x00
	add	hl, de
	push	hl
	ld	a, l
	ldhl	sp,	#6
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#5
	ld	(hl), a
;src/movegen.c:122: gen.row_letters[col] = gen.board->letters[idx];
	ld	hl, #_gen
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
;src/movegen.c:123: gen.row_bonuses[col] = GET_BONUS(gen.board, idx);
	ld	b, c
	srl	b
	ld	de, #0x00e1
	add	hl, de
	ld	e, b
	ld	d, #0x00
	add	hl, de
	ld	a, (hl)
	bit	0, c
	jr	Z, 00110$
	swap	a
	and	a, #0x0f
	jr	00111$
00110$:
	and	a, #0x0f
00111$:
	ldhl	sp,	#4
	ld	e, (hl)
	inc	hl
	ld	h, (hl)
	ld	l, e
	ld	(hl), a
;src/movegen.c:126: gen.row_cross_sets[col] = board_compute_cross_set(
	ldhl	sp,	#8
	ld	a, (hl)
	add	a, a
	add	a, a
	add	a, #<((_gen + 74))
	ld	c, a
	ld	a, #0x00
	adc	a, #>((_gen + 74))
	ld	b, a
;src/movegen.c:127: gen.board, r, c, dir, &gen.row_cross_scores[col]);
	ld	a, (hl)
	add	a, a
	add	a, #<((_gen + 134))
	ld	e, a
	ld	a, #0x00
	adc	a, #>((_gen + 134))
	ldhl	sp,	#2
	ld	(hl), e
	inc	hl
	ld	(hl+), a
	ld	de, #_gen
	ld	a, (de)
	ld	(hl+), a
	inc	de
	ld	a, (de)
	ld	(hl), a
	push	bc
	ldhl	sp,	#4
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	push	de
	ldhl	sp,	#10
	ld	a, (hl)
	push	af
	inc	sp
	ldhl	sp,	#6
	ld	a, (hl-)
	push	af
	inc	sp
	ld	a, (hl)
	ldhl	sp,	#10
	ld	e, (hl)
	inc	hl
	ld	d, (hl)
	call	_board_compute_cross_set
	ld	l, c
	ld	h, b
	pop	bc
	ld	a, l
	ld	(bc), a
	inc	bc
	ld	a, h
	ld	(bc), a
	inc	bc
	ld	a, e
	ld	(bc), a
	inc	bc
	ld	a, d
	ld	(bc), a
;src/movegen.c:110: for (uint8_t col = 0; col < BOARD_DIM; col++) {
	ldhl	sp,	#8
	inc	(hl)
	jp	00106$
00108$:
;src/movegen.c:129: }
	add	sp, #9
	ret
;src/movegen.c:135: static void record_move(void) {
;	---------------------------------
; Function record_move
; ---------------------------------
_record_move:
	add	sp, #-26
;src/movegen.c:139: Score score = gen.main_score * gen.word_mult + gen.cross_scores;
	ld	hl, #_gen + 54
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	ld	bc, #_gen + 58
	ld	a, (bc)
	ld	b, #0x00
	ld	c, a
	ld	e, l
	ld	d, h
	call	__mulint
	ldhl	sp,	#24
	ld	a, c
	ld	(hl+), a
	ld	(hl), b
	ld	hl, #_gen + 56
	ld	a, (hl+)
	ld	c, a
	ld	b, (hl)
	ldhl	sp,	#24
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	add	hl, bc
	push	hl
	ld	a, l
	ldhl	sp,	#24
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#23
	ld	(hl), a
;src/movegen.c:140: if (gen.tiles_played == RACK_SIZE) {
	ld	a, (#(_gen + 53) + 0)
	sub	a, #0x07
	jr	NZ, 00102$
;src/movegen.c:141: score += 50;  /* Bingo bonus */
	dec	hl
	ld	a, (hl+)
	ld	c, a
	ld	b, (hl)
	ld	hl, #0x0032
	add	hl, bc
	ld	c, l
	ld	a, h
	ldhl	sp,	#22
	ld	(hl), c
	inc	hl
	ld	(hl), a
00102$:
;src/movegen.c:145: if (gen.moves->count >= MAX_MOVES && score <= gen.moves->min_score) {
	ld	de, #(_gen + 30)
	ld	a, (de)
	ldhl	sp,	#24
	ld	(hl+), a
	inc	de
	ld	a, (de)
	ld	(hl-), a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	hl, #0x01b8
	add	hl, de
	ld	c, l
	ld	b, h
	ld	a, (bc)
	sub	a, #0x14
	jr	C, 00104$
	ldhl	sp,#24
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	hl, #0x01b9
	add	hl, de
	ld	a, (hl+)
	ld	c, a
	ld	b, (hl)
	ldhl	sp,	#22
	ld	a, c
	sub	a, (hl)
	inc	hl
	ld	a, b
	sbc	a, (hl)
	ld	a, b
	ld	d, a
	ld	e, (hl)
	bit	7, e
	jr	Z, 00141$
	bit	7, d
	jr	NZ, 00142$
	cp	a, a
	jr	00142$
00141$:
	bit	7, d
	jr	Z, 00142$
	scf
00142$:
;src/movegen.c:146: return;
	jr	NC, 00109$
00104$:
;src/movegen.c:149: move.score = score;
	ldhl	sp,	#22
	ld	a, (hl)
	ldhl	sp,	#0
	ld	(hl), a
	ldhl	sp,	#23
	ld	a, (hl)
	ldhl	sp,	#1
	ld	(hl), a
;src/movegen.c:150: move.tiles_played = gen.tiles_played;
	ld	a, (#(_gen + 53) + 0)
	ldhl	sp,	#4
	ld	(hl), a
;src/movegen.c:151: move.tiles_length = gen.word_len;
	ld	a, (#(_gen + 51) + 0)
	ldhl	sp,#25
	ld	(hl), a
	ldhl	sp,	#5
;src/movegen.c:152: move.dir = gen.dir;
	ld	(hl+), a
	ld	a, (#(_gen + 33) + 0)
	ld	(hl), a
;src/movegen.c:155: if (gen.dir == DIR_HORIZONTAL) {
	ld	a, (#(_gen + 33) + 0)
;src/movegen.c:156: move.row_start = gen.current_row;
;src/movegen.c:157: move.col_start = gen.word_start;
;src/movegen.c:155: if (gen.dir == DIR_HORIZONTAL) {
	ldhl	sp,#25
	ld	(hl), a
	or	a, a
	jr	NZ, 00107$
;src/movegen.c:156: move.row_start = gen.current_row;
	ld	a, (#(_gen + 32) + 0)
	ldhl	sp,	#2
;src/movegen.c:157: move.col_start = gen.word_start;
	ld	(hl+), a
	ld	a, (#(_gen + 52) + 0)
	ld	(hl), a
	jr	00108$
00107$:
;src/movegen.c:160: move.row_start = gen.word_start;
	ld	a, (#(_gen + 52) + 0)
	ldhl	sp,	#2
;src/movegen.c:161: move.col_start = gen.current_row;
	ld	(hl+), a
	ld	a, (#(_gen + 32) + 0)
	ld	(hl), a
00108$:
;src/movegen.c:165: memcpy(move.tiles, gen.word, gen.word_len);
	ld	hl, #(_gen + 51)
	ld	c, (hl)
	ld	b, #0x00
	push	bc
	ld	bc, #(_gen + 36)
	ld	hl, #9
	add	hl, sp
	ld	e, l
	ld	d, h
	call	_memcpy
;src/movegen.c:167: movelist_insert(gen.moves, &move);
	ld	hl, #0
	add	hl, sp
	ld	c, l
	ld	b, h
	ld	hl, #(_gen + 30)
	ld	a,	(hl+)
	ld	h, (hl)
	ld	e, a
	ld	d, h
	call	_movelist_insert
00109$:
;src/movegen.c:168: }
	add	sp, #26
	ret
;src/movegen.c:173: static uint8_t letter_mult(uint8_t bonus) {
;	---------------------------------
; Function letter_mult
; ---------------------------------
_letter_mult:
;src/movegen.c:174: if (bonus == BONUS_DL) return 2;
	cp	a, #0x01
	jr	NZ, 00102$
	ld	a, #0x02
	ret
00102$:
;src/movegen.c:175: if (bonus == BONUS_TL) return 3;
	sub	a, #0x02
;src/movegen.c:176: return 1;
	ld	a, #0x03
	ret	Z
	ld	a, #0x01
;src/movegen.c:177: }
	ret
;src/movegen.c:182: static uint8_t word_mult_for_bonus(uint8_t bonus) {
;	---------------------------------
; Function word_mult_for_bonus
; ---------------------------------
_word_mult_for_bonus:
;src/movegen.c:183: if (bonus == BONUS_DW || bonus == BONUS_CENTER) return 2;
	cp	a, #0x03
	jr	Z, 00101$
	cp	a, #0x05
	jr	NZ, 00102$
00101$:
	ld	a, #0x02
	ret
00102$:
;src/movegen.c:184: if (bonus == BONUS_TW) return 3;
	sub	a, #0x04
;src/movegen.c:185: return 1;
	ld	a, #0x03
	ret	Z
	ld	a, #0x01
;src/movegen.c:186: }
	ret
;src/movegen.c:197: static void extend_right(uint32_t node, uint8_t col, uint8_t anchor_col,
;	---------------------------------
; Function extend_right
; ---------------------------------
_extend_right:
	add	sp, #-32
	ldhl	sp,	#27
	ld	a, c
	ld	(hl+), a
	ld	a, b
	ld	(hl+), a
	ld	a, e
	ld	(hl+), a
	ld	(hl), d
;src/movegen.c:200: if (col >= BOARD_DIM) {
	ldhl	sp,	#34
	ld	a, (hl)
	sub	a, #0x0f
;src/movegen.c:206: return;
	jp	NC, 00156$
;src/movegen.c:209: MachineLetter existing = gen.row_letters[col];
	ldhl	sp,	#34
	ld	a, (hl)
	ldhl	sp,	#0
	ld	(hl), a
	ld	de, #(_gen + 59)
	ld	l, (hl)
	ld	h, #0x00
	add	hl, de
	ld	c, l
	ld	b, h
	ld	a, (bc)
	ldhl	sp,	#26
;src/movegen.c:211: if (existing != EMPTY_SQUARE) {
;src/movegen.c:213: MachineLetter letter = UNBLANKED(existing);
	ld	(hl),a
	or	a,a
	jp	Z,00152$
	and	a, #0x7f
	ldhl	sp,	#31
;src/movegen.c:214: uint32_t next = dawg_follow_arc(node, letter);
	ld	(hl), a
	push	af
	inc	sp
	ldhl	sp,	#28
	ld	a, (hl+)
	ld	c, a
	ld	a, (hl+)
	ld	b, a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	call	_dawg_follow_arc
	ldhl	sp,	#21
	ld	a, c
	ld	(hl+), a
	ld	a, b
	ld	(hl+), a
	ld	a, e
	ld	(hl+), a
;src/movegen.c:216: if (next != 0) {
	ld	a,d
	ld	(hl),a
	or	a, e
	or	a, b
	or	a, c
	jp	Z, 00156$
;src/movegen.c:218: gen.word[gen.word_len] = PLAYED_THROUGH_MARKER;
	ld	bc, #_gen + 36
	ld	hl, #(_gen + 51)
	ld	l, (hl)
	ld	h, #0x00
	add	hl, bc
	ld	(hl), #0xff
;src/movegen.c:219: uint8_t tile_score = IS_BLANKED(existing) ? 0 : TILE_SCORES[letter];
	push	hl
	ldhl	sp,	#28
	bit	7, (hl)
	pop	hl
	jr	Z, 00164$
	xor	a, a
	jr	00165$
00164$:
	ld	de, #_TILE_SCORES
	ldhl	sp,	#31
	ld	l, (hl)
	ld	h, #0x00
	add	hl, de
	ld	c, l
	ld	b, h
	ld	a, (bc)
00165$:
	ld	b, a
;src/movegen.c:220: gen.main_score += tile_score;
	ld	hl, #(_gen + 54)
	ld	a, (hl+)
	ld	c, a
	ld	a, (hl)
	ldhl	sp,	#25
	ld	(hl), b
	inc	hl
	ld	(hl), #0x00
	ld	b, a
	ld	a, (hl-)
	ld	l, (hl)
	ld	h, a
	add	hl, bc
	ld	c, l
	ld	b, h
	ld	hl, #(_gen + 54)
	ld	a, c
	ld	(hl+), a
	ld	(hl), b
;src/movegen.c:221: gen.word_len++;
	ld	a, (#(_gen + 51) + 0)
	inc	a
	ld	(#(_gen + 51)),a
;src/movegen.c:224: if (dawg_letter_accepts(node, letter)) {
	ldhl	sp,	#31
	ld	a, (hl)
	push	af
	inc	sp
	ldhl	sp,	#28
	ld	a, (hl+)
	ld	c, a
	ld	a, (hl+)
	ld	b, a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	call	_dawg_letter_accepts
;src/movegen.c:228: if (col + 1 >= BOARD_DIM || gen.row_letters[col + 1] == EMPTY_SQUARE) {
	ldhl	sp,	#0
	ld	b, (hl)
	inc	b
;src/movegen.c:224: if (dawg_letter_accepts(node, letter)) {
	or	a, a
	jr	Z, 00111$
;src/movegen.c:225: uint8_t new_passed = passed_anchor || (col >= anchor_col);
	ldhl	sp,	#36
	ld	a, (hl)
	or	a, a
	jr	NZ, 00167$
	ldhl	sp,	#0
	ld	a, (hl)
	ldhl	sp,	#35
	sub	a, (hl)
	jr	NC, 00167$
	xor	a, a
	jr	00168$
00167$:
	ld	a, #0x01
00168$:
;src/movegen.c:226: if (new_passed && gen.word_len >= 2 && gen.tiles_played > 0) {
	or	a, a
	jr	Z, 00111$
	ld	a, (#(_gen + 51) + 0)
	sub	a, #0x02
	jr	C, 00111$
	ld	a, (#(_gen + 53) + 0)
	or	a, a
	jr	Z, 00111$
;src/movegen.c:228: if (col + 1 >= BOARD_DIM || gen.row_letters[col + 1] == EMPTY_SQUARE) {
	ldhl	sp,	#0
	ld	c, (hl)
	xor	a, a
	ld	l, c
	ld	h, a
	inc	hl
	ld	a, l
	sub	a, #0x0f
	ld	a, h
	sbc	a, #0x00
	jr	NC, 00103$
	ld	a, #<((_gen + 59))
	add	a, b
	ld	l, a
	ld	a, #>((_gen + 59))
	adc	a, #0x00
	ld	h, a
	ld	a, (hl)
	or	a, a
	jr	NZ, 00111$
00103$:
;src/movegen.c:229: record_move();
	push	bc
	call	_record_move
	pop	bc
00111$:
;src/movegen.c:236: passed_anchor || (col >= anchor_col));
	ldhl	sp,	#36
	ld	a, (hl)
	or	a, a
	jr	NZ, 00170$
	ldhl	sp,	#0
	ld	a, (hl)
	ldhl	sp,	#35
	sub	a, (hl)
	jr	NC, 00170$
	xor	a, a
	jr	00171$
00170$:
	ld	a, #0x01
00171$:
;src/movegen.c:235: extend_right(next, col + 1, anchor_col,
	push	af
	inc	sp
	ldhl	sp,	#36
	ld	a, (hl)
	push	af
	inc	sp
	push	bc
	inc	sp
	ldhl	sp,	#24
	ld	a, (hl+)
	ld	c, a
	ld	a, (hl+)
	ld	b, a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	call	_extend_right
;src/movegen.c:239: gen.word_len--;
	ld	a, (#(_gen + 51) + 0)
	dec	a
	ld	(#(_gen + 51)),a
;src/movegen.c:240: gen.main_score -= tile_score;
	ld	hl, #(_gen + 54)
	ld	a, (hl+)
	ld	c, a
	ld	b, (hl)
	ldhl	sp,#25
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	a, c
	sub	a, e
	ld	e, a
	ld	a, b
	sbc	a, d
	ld	c, e
	ld	b, a
	ld	hl, #(_gen + 54)
	ld	(hl), c
	inc	hl
	ld	(hl), b
	jp	00156$
00152$:
;src/movegen.c:244: CrossSet cross_set = gen.row_cross_sets[col];
	ld	bc, #_gen + 74
	ldhl	sp,	#0
	ld	a, (hl)
	add	a, a
	add	a, a
	ld	l, a
	ld	h, #0x00
	add	hl, bc
	ld	e, l
	ld	d, h
	ld	a, (de)
	ldhl	sp,	#23
	ld	(hl+), a
	inc	de
	ld	a, (de)
	ld	(hl+), a
	inc	de
	ld	a, (de)
	ld	(hl+), a
	inc	de
	ld	a, (de)
	ld	(hl), a
	ldhl	sp,	#23
	ld	d, h
	ld	e, l
	ldhl	sp,	#1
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
;src/movegen.c:247: if (cross_set == EMPTY_CROSS_SET) {
	ldhl	sp,	#26
	ld	a, (hl-)
	or	a, (hl)
	dec	hl
	or	a, (hl)
	dec	hl
	or	a, (hl)
;src/movegen.c:252: return;
	jp	Z, 00156$
;src/movegen.c:255: uint8_t bonus = gen.row_bonuses[col];
	ld	bc, #_gen + 164
	ldhl	sp,	#0
	ld	l, (hl)
	ld	h, #0x00
	add	hl, bc
	ld	c, l
	ld	b, h
	ld	a, (bc)
	ld	c, a
;src/movegen.c:256: uint8_t lmult = letter_mult(bonus);
	push	bc
	ld	a, c
	call	_letter_mult
	ldhl	sp,	#7
	ld	(hl), a
	pop	bc
;src/movegen.c:257: uint8_t wmult = word_mult_for_bonus(bonus);
	ld	a, c
	call	_word_mult_for_bonus
	ldhl	sp,	#6
	ld	(hl), a
;src/movegen.c:258: int16_t cross_score = gen.row_cross_scores[col];
	ld	bc, #_gen + 134
	ldhl	sp,	#0
	ld	a, (hl)
	add	a, a
	ld	l, a
	ld	h, #0x00
	add	hl, bc
	ld	e, l
	ld	d, h
	ld	a, (de)
	ldhl	sp,	#7
	ld	(hl+), a
	inc	de
	ld	a, (de)
	ld	(hl), a
;src/movegen.c:261: for (MachineLetter letter = ML_A; letter <= ML_Z; letter++) {
	ldhl	sp,	#0
	ld	a, (hl)
	ldhl	sp,	#35
	sub	a, (hl)
	ld	a, #0x00
	rla
	ldhl	sp,	#9
	ld	(hl), a
	ld	a, (hl+)
	ld	(hl-), a
	ld	a, (hl+)
	inc	hl
	ld	(hl-), a
	dec	hl
	ld	a, (hl)
	ldhl	sp,	#12
	ld	(hl), a
	ldhl	sp,	#31
	ld	(hl), #0x01
00155$:
	ld	a, #0x1a
	ldhl	sp,	#31
	sub	a, (hl)
	jp	C, 00156$
;src/movegen.c:263: if (!(cross_set & (1UL << letter))) continue;
	ld	a, (hl)
	push	af
	ldhl	sp,	#21
	ld	a, #0x01
	ld	(hl+), a
	xor	a, a
	ld	(hl+), a
	ld	(hl+), a
	ld	(hl), a
	pop	af
00482$:
	ldhl	sp,	#19
	sla	(hl)
	inc	hl
	rl	(hl)
	inc	hl
	rl	(hl)
	inc	hl
	rl	(hl)
	dec	a
	jr	NZ,00482$
	ldhl	sp,	#1
	ld	a, (hl)
	ldhl	sp,	#19
	and	a, (hl)
	ldhl	sp,	#23
	ld	(hl), a
	ldhl	sp,	#2
	ld	a, (hl)
	ldhl	sp,	#20
	and	a, (hl)
	ldhl	sp,	#24
	ld	(hl), a
	ldhl	sp,	#3
	ld	a, (hl)
	ldhl	sp,	#21
	and	a, (hl)
	ldhl	sp,	#25
	ld	(hl), a
	ldhl	sp,	#4
	ld	a, (hl)
	ldhl	sp,	#22
	and	a, (hl)
	ldhl	sp,	#26
	ld	(hl), a
	ld	a, (hl-)
	or	a, (hl)
	dec	hl
	or	a, (hl)
	dec	hl
	or	a, (hl)
	jp	Z, 00149$
;src/movegen.c:266: uint32_t next = dawg_follow_arc(node, letter);
	ldhl	sp,	#31
	ld	a, (hl)
	push	af
	inc	sp
	ldhl	sp,	#28
	ld	a, (hl+)
	ld	c, a
	ld	a, (hl+)
	ld	b, a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	call	_dawg_follow_arc
	ldhl	sp,	#13
	ld	a, c
	ld	(hl+), a
	ld	a, b
	ld	(hl+), a
	ld	a, e
	ld	(hl+), a
	ld	(hl), d
;src/movegen.c:267: if (next == 0 && !dawg_letter_accepts(node, letter)) continue;
	ldhl	sp,	#16
	ld	a, (hl-)
	or	a, (hl)
	dec	hl
	or	a, (hl)
	dec	hl
	or	a, (hl)
	jr	NZ, 00119$
	ldhl	sp,	#31
	ld	a, (hl)
	push	af
	inc	sp
	ldhl	sp,	#28
	ld	a, (hl+)
	ld	c, a
	ld	a, (hl+)
	ld	b, a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	call	_dawg_letter_accepts
	or	a, a
	jp	Z, 00149$
00119$:
;src/movegen.c:270: if (gen.rack.counts[letter] > 0) {
	ld	de, #(_gen + 2)
	ldhl	sp,	#31
	ld	l, (hl)
	ld	h, #0x00
	add	hl, de
	push	hl
	ld	a, l
	ldhl	sp,	#19
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#18
	ld	(hl-), a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	a, (de)
	ldhl	sp,	#26
;src/movegen.c:272: gen.rack.counts[letter]--;
	ld	(hl),a
	or	a,a
	jp	Z,00134$
	dec	a
	ldhl	sp,	#17
	ld	e, (hl)
	inc	hl
	ld	h, (hl)
	ld	l, e
	ld	(hl), a
;src/movegen.c:273: gen.rack.total--;
	ld	a, (#(_gen + 29) + 0)
	dec	a
	ld	(#(_gen + 29)),a
;src/movegen.c:275: uint8_t tile_score = TILE_SCORES[letter];
	ld	de, #_TILE_SCORES
	ldhl	sp,	#31
	ld	l, (hl)
	ld	h, #0x00
	add	hl, de
	ld	c, l
	ld	b, h
	ld	a, (bc)
;src/movegen.c:276: int16_t score_add = tile_score * lmult;
	ldhl	sp,	#5
	ld	e, (hl)
	call	__muluchar
	ldhl	sp,	#25
	ld	a, c
	ld	(hl+), a
	ld	a, b
	ld	(hl-), a
	ld	a, (hl)
	ldhl	sp,	#19
	ld	(hl), a
	ldhl	sp,	#26
	ld	a, (hl)
	ldhl	sp,	#20
;src/movegen.c:277: int16_t cross_add = 0;
	ld	(hl+), a
	xor	a, a
	ld	(hl+), a
	ld	(hl), a
;src/movegen.c:278: if (cross_score >= 0) {
	ldhl	sp,	#7
	ld	a, (hl+)
	bit	7, (hl)
	jr	NZ, 00122$
;src/movegen.c:279: cross_add = (tile_score * lmult + cross_score) * wmult;
	ldhl	sp,#25
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ldhl	sp,	#7
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	add	hl, de
	push	hl
	ld	a, l
	ldhl	sp,	#25
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#24
	ld	(hl), a
	ldhl	sp,	#6
	ld	a, (hl)
	ldhl	sp,	#25
	ld	(hl+), a
	xor	a, a
	ld	(hl-), a
	ld	a, (hl-)
	dec	hl
	ld	c, a
	ld	b, #0x00
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	call	__mulint
	ldhl	sp,	#21
	ld	a, c
	ld	(hl+), a
	ld	(hl), b
00122$:
;src/movegen.c:282: gen.word[gen.word_len] = letter;
	ld	a, (#(_gen + 51) + 0)
	ldhl	sp,#26
	ld	(hl), a
	ld	e, (hl)
	ld	d, #0x00
	ld	hl, #(_gen + 36)
	add	hl, de
	push	hl
	ld	a, l
	ldhl	sp,	#27
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#26
	ld	(hl-), a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ldhl	sp,	#31
	ld	a, (hl)
	ld	(de), a
;src/movegen.c:283: gen.main_score += score_add;
	ld	hl, #(_gen + 54)
	ld	a, (hl+)
	ld	c, a
	ld	b, (hl)
	ldhl	sp,	#19
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	add	hl, bc
	ld	c, l
	ld	b, h
	ld	hl, #(_gen + 54)
	ld	a, c
	ld	(hl+), a
	ld	(hl), b
;src/movegen.c:284: gen.cross_scores += cross_add;
	ld	hl, #(_gen + 56)
	ld	a, (hl+)
	ld	c, a
	ld	b, (hl)
	ldhl	sp,	#21
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	add	hl, bc
	ld	c, l
	ld	b, h
	ld	hl, #(_gen + 56)
	ld	a, c
	ld	(hl+), a
	ld	(hl), b
;src/movegen.c:285: gen.word_mult *= wmult;
	ld	a, (#(_gen + 58) + 0)
	ldhl	sp,	#6
	ld	e, (hl)
	call	__muluchar
	ld	hl, #(_gen + 58)
	ld	(hl), c
;src/movegen.c:286: gen.tiles_played++;
	ld	a, (#(_gen + 53) + 0)
	inc	a
	ld	hl, #(_gen + 53)
;src/movegen.c:287: gen.word_len++;
	ld	(hl-), a
	dec	hl
	ld	a, (#(_gen + 51) + 0)
	inc	a
	ld	(hl), a
;src/movegen.c:290: if (dawg_letter_accepts(node, letter)) {
	ldhl	sp,	#31
	ld	a, (hl)
	push	af
	inc	sp
	ldhl	sp,	#28
	ld	a, (hl+)
	ld	c, a
	ld	a, (hl+)
	ld	b, a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	call	_dawg_letter_accepts
	ld	c, a
	or	a, a
	jr	Z, 00130$
;src/movegen.c:291: uint8_t new_passed = passed_anchor || (col >= anchor_col);
	ldhl	sp,	#36
	ld	a, (hl)
	or	a, a
	jr	NZ, 00179$
	ldhl	sp,	#9
	bit	0, (hl)
	jr	Z, 00179$
	xor	a, a
	jr	00180$
00179$:
	ld	a, #0x01
00180$:
;src/movegen.c:292: if (new_passed && gen.word_len >= 2) {
	or	a, a
	jr	Z, 00130$
	ld	a, (#(_gen + 51) + 0)
	sub	a, #0x02
	jr	C, 00130$
;src/movegen.c:294: if (col + 1 >= BOARD_DIM || gen.row_letters[col + 1] == EMPTY_SQUARE) {
	ldhl	sp,	#0
	ld	c, (hl)
	xor	a, a
	ld	b, a
	inc	bc
	ld	a, c
	sub	a, #0x0f
	ld	a, b
	sbc	a, #0x00
	jr	NC, 00123$
	ld	l, (hl)
	inc	l
	ld	h, #0x00
	ld	de, #(_gen + 59)
	add	hl, de
	ld	a, (hl)
	or	a, a
	jr	NZ, 00130$
00123$:
;src/movegen.c:295: record_move();
	call	_record_move
00130$:
;src/movegen.c:301: if (next != 0) {
	ldhl	sp,	#16
	ld	a, (hl-)
	or	a, (hl)
	dec	hl
	or	a, (hl)
	dec	hl
	or	a, (hl)
	jr	Z, 00132$
;src/movegen.c:303: passed_anchor || (col >= anchor_col));
	ldhl	sp,	#36
	ld	a, (hl)
	or	a, a
	jr	NZ, 00182$
	ldhl	sp,	#10
	bit	0, (hl)
	jr	Z, 00182$
	xor	a, a
	jr	00183$
00182$:
	ld	a, #0x01
00183$:
;src/movegen.c:302: extend_right(next, col + 1, anchor_col,
	ldhl	sp,	#0
	ld	b, (hl)
	inc	b
	push	af
	inc	sp
	ldhl	sp,	#36
	ld	a, (hl)
	push	af
	inc	sp
	push	bc
	inc	sp
	ldhl	sp,	#16
	ld	a, (hl+)
	ld	c, a
	ld	a, (hl+)
	ld	b, a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	call	_extend_right
00132$:
;src/movegen.c:307: gen.word_len--;
	ld	a, (#(_gen + 51) + 0)
	dec	a
	ld	(#(_gen + 51)),a
;src/movegen.c:308: gen.tiles_played--;
	ld	a, (#(_gen + 53) + 0)
	ldhl	sp,#26
	ld	(hl), a
	dec	a
	ld	(#(_gen + 53)),a
;src/movegen.c:309: gen.word_mult /= wmult;
	ld	a, (#(_gen + 58) + 0)
	ldhl	sp,	#6
	ld	e, (hl)
	call	__divuchar
	ld	hl, #(_gen + 58)
	ld	(hl), c
;src/movegen.c:310: gen.cross_scores -= cross_add;
	ld	de, #(_gen + 56)
	ld	a, (de)
	ldhl	sp,	#23
	ld	(hl+), a
	inc	de
	ld	a, (de)
	ld	(hl-), a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ldhl	sp,	#21
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	ld	a, e
	sub	a, l
	ld	e, a
	ld	a, d
	sbc	a, h
	ldhl	sp,	#26
	ld	(hl-), a
	ld	(hl), e
	ld	de, #(_gen + 56)
	ld	a, (hl+)
	ld	(de), a
	inc	de
	ld	a, (hl)
	ld	(de), a
;src/movegen.c:311: gen.main_score -= score_add;
	ld	de, #(_gen + 54)
	ld	a, (de)
	ldhl	sp,	#23
	ld	(hl+), a
	inc	de
	ld	a, (de)
	ld	(hl-), a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ldhl	sp,	#19
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	ld	a, e
	sub	a, l
	ld	e, a
	ld	a, d
	sbc	a, h
	ldhl	sp,	#26
	ld	(hl-), a
	ld	(hl), e
	ld	de, #(_gen + 54)
	ld	a, (hl+)
	ld	(de), a
	inc	de
	ld	a, (hl)
	ld	(de), a
;src/movegen.c:313: gen.rack.counts[letter]++;
	ldhl	sp,#17
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	a, (de)
	ldhl	sp,	#26
	ld	(hl), a
	inc	a
	ldhl	sp,	#17
	ld	e, (hl)
	inc	hl
	ld	h, (hl)
	ld	l, e
	ld	(hl), a
;src/movegen.c:314: gen.rack.total++;
	ld	a, (#(_gen + 29) + 0)
	inc	a
	ld	(#(_gen + 29)),a
00134$:
;src/movegen.c:318: if (gen.rack.counts[BLANK_TILE] > 0) {
	ld	a, (#(_gen + 2) + 0)
	or	a, a
	jp	Z, 00149$
;src/movegen.c:319: gen.rack.counts[BLANK_TILE]--;
	dec	a
	ld	(#(_gen + 2)),a
;src/movegen.c:320: gen.rack.total--;
	ld	a, (#(_gen + 29) + 0)
	dec	a
	ld	(#(_gen + 29)),a
;src/movegen.c:323: int16_t cross_add = 0;
	xor	a, a
	ldhl	sp,	#24
	ld	(hl+), a
	ld	(hl), a
;src/movegen.c:324: if (cross_score >= 0) {
	ldhl	sp,	#7
	ld	a, (hl+)
	bit	7, (hl)
	jr	NZ, 00136$
;src/movegen.c:325: cross_add = cross_score * wmult;  /* Blank contributes 0 */
	dec	hl
	dec	hl
	ld	a, (hl+)
	ld	c, a
	xor	a, a
	ld	b, a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	call	__mulint
	ldhl	sp,	#24
	ld	a, c
	ld	(hl+), a
	ld	(hl), b
00136$:
;src/movegen.c:328: gen.word[gen.word_len] = BLANKED(letter);
	ld	a, (#(_gen + 51) + 0)
	add	a, #<((_gen + 36))
	ld	c, a
	ld	a, #0x00
	adc	a, #>((_gen + 36))
	ld	b, a
	ldhl	sp,	#31
	ld	a, (hl)
	set	7, a
	ld	(bc), a
;src/movegen.c:329: gen.cross_scores += cross_add;
	ld	hl, #(_gen + 56)
	ld	a, (hl+)
	ld	c, a
	ld	b, (hl)
	ldhl	sp,	#24
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	add	hl, bc
	ld	c, l
	ld	b, h
	ld	hl, #(_gen + 56)
	ld	a, c
	ld	(hl+), a
	ld	(hl), b
;src/movegen.c:330: gen.word_mult *= wmult;
	ld	a, (#(_gen + 58) + 0)
	ldhl	sp,	#6
	ld	e, (hl)
	call	__muluchar
	ld	hl, #(_gen + 58)
	ld	(hl), c
;src/movegen.c:331: gen.tiles_played++;
	ld	a, (#(_gen + 53) + 0)
	inc	a
	ld	hl, #(_gen + 53)
;src/movegen.c:332: gen.word_len++;
	ld	(hl-), a
	dec	hl
	ld	a, (#(_gen + 51) + 0)
	inc	a
	ld	(hl), a
;src/movegen.c:335: if (dawg_letter_accepts(node, letter)) {
	ldhl	sp,	#31
	ld	a, (hl)
	push	af
	inc	sp
	ldhl	sp,	#28
	ld	a, (hl+)
	ld	c, a
	ld	a, (hl+)
	ld	b, a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	call	_dawg_letter_accepts
	ldhl	sp,#26
	ld	(hl), a
	or	a, a
	jr	Z, 00144$
;src/movegen.c:336: uint8_t new_passed = passed_anchor || (col >= anchor_col);
	ldhl	sp,	#36
	ld	a, (hl)
	or	a, a
	jr	NZ, 00185$
	ldhl	sp,	#11
	bit	0, (hl)
	jr	Z, 00185$
	xor	a, a
	jr	00186$
00185$:
	ld	a, #0x01
00186$:
;src/movegen.c:337: if (new_passed && gen.word_len >= 2) {
	or	a, a
	jr	Z, 00144$
	ld	a, (#(_gen + 51) + 0)
	sub	a, #0x02
	jr	C, 00144$
;src/movegen.c:338: if (col + 1 >= BOARD_DIM || gen.row_letters[col + 1] == EMPTY_SQUARE) {
	ldhl	sp,	#0
	ld	c, (hl)
	xor	a, a
	ld	b, a
	inc	bc
	ld	a, c
	sub	a, #0x0f
	ld	a, b
	sbc	a, #0x00
	jr	NC, 00137$
	ld	l, (hl)
	inc	l
	ld	h, #0x00
	ld	de, #(_gen + 59)
	add	hl, de
	ld	a, (hl)
	or	a, a
	jr	NZ, 00144$
00137$:
;src/movegen.c:339: record_move();
	call	_record_move
00144$:
;src/movegen.c:345: if (next != 0) {
	ldhl	sp,	#16
	ld	a, (hl-)
	or	a, (hl)
	dec	hl
	or	a, (hl)
	dec	hl
	or	a, (hl)
	jr	Z, 00146$
;src/movegen.c:347: passed_anchor || (col >= anchor_col));
	ldhl	sp,	#36
	ld	a, (hl)
	or	a, a
	jr	NZ, 00188$
	ldhl	sp,	#12
	bit	0, (hl)
	jr	Z, 00188$
	xor	a, a
	jr	00189$
00188$:
	ld	a, #0x01
00189$:
;src/movegen.c:346: extend_right(next, col + 1, anchor_col,
	ldhl	sp,	#0
	ld	b, (hl)
	inc	b
	push	af
	inc	sp
	ldhl	sp,	#36
	ld	a, (hl)
	push	af
	inc	sp
	push	bc
	inc	sp
	ldhl	sp,	#16
	ld	a, (hl+)
	ld	c, a
	ld	a, (hl+)
	ld	b, a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	call	_extend_right
00146$:
;src/movegen.c:351: gen.word_len--;
	ld	a, (#(_gen + 51) + 0)
	dec	a
	ld	hl, #(_gen + 51)
;src/movegen.c:352: gen.tiles_played--;
	ld	(hl+), a
	inc	hl
	ld	a, (#(_gen + 53) + 0)
	dec	a
	ld	(hl), a
;src/movegen.c:353: gen.word_mult /= wmult;
	ld	a, (#(_gen + 58) + 0)
	ldhl	sp,	#6
	ld	e, (hl)
	call	__divuchar
	ld	hl, #(_gen + 58)
	ld	(hl), c
;src/movegen.c:354: gen.cross_scores -= cross_add;
	ld	hl, #(_gen + 56)
	ld	a, (hl+)
	ld	c, a
	ld	b, (hl)
	ldhl	sp,#24
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	a, c
	sub	a, e
	ld	e, a
	ld	a, b
	sbc	a, d
	ld	b, a
	ld	c, e
	ld	hl, #(_gen + 56)
	ld	a, c
	ld	(hl+), a
	ld	(hl), b
;src/movegen.c:356: gen.rack.counts[BLANK_TILE]++;
	ld	a, (#(_gen + 2) + 0)
	inc	a
	ld	(#(_gen + 2)),a
;src/movegen.c:357: gen.rack.total++;
	ld	a, (#(_gen + 29) + 0)
	inc	a
	ld	(#(_gen + 29)),a
00149$:
;src/movegen.c:261: for (MachineLetter letter = ML_A; letter <= ML_Z; letter++) {
	ldhl	sp,	#31
	inc	(hl)
	jp	00155$
00156$:
;src/movegen.c:364: }
	add	sp, #32
	pop	hl
	add	sp, #3
	jp	(hl)
;src/movegen.c:374: static void extend_left(uint32_t node, uint8_t col, uint8_t limit) {
;	---------------------------------
; Function extend_left
; ---------------------------------
_extend_left:
	add	sp, #-30
	ldhl	sp,	#25
	ld	a, c
	ld	(hl+), a
	ld	a, b
	ld	(hl+), a
	ld	a, e
	ld	(hl+), a
	ld	(hl), d
;src/movegen.c:382: if (gen.word_len > 0) {
	ld	a, (#(_gen + 51) + 0)
	or	a, a
	jr	Z, 00107$
;src/movegen.c:384: uint32_t check_node = dawg_get_root();
	call	_dawg_get_root
	ldhl	sp,	#21
	ld	a, c
	ld	(hl+), a
	ld	a, b
	ld	(hl+), a
	ld	a, e
	ld	(hl+), a
	ld	(hl), d
;src/movegen.c:385: for (uint8_t i = 0; i < gen.word_len; i++) {
	ld	c, #0x00
00134$:
	ld	hl, #(_gen + 51)
	ld	a, c
	sub	a, (hl)
	jr	NC, 00105$
;src/movegen.c:386: MachineLetter ml = gen.word[i];
	ld	hl, #(_gen + 36)
	ld	b, #0x00
	add	hl, bc
	ld	a, (hl)
;src/movegen.c:387: if (ml == PLAYED_THROUGH_MARKER) {
	cp	a, #0xff
	jp	Z, 00144$
;src/movegen.c:389: return;
;src/movegen.c:391: MachineLetter letter = UNBLANKED(ml);
	res	7, a
;src/movegen.c:392: check_node = dawg_follow_arc(check_node, letter);
	push	bc
	push	af
	inc	sp
	ldhl	sp,	#24
	ld	a, (hl+)
	ld	c, a
	ld	a, (hl+)
	ld	b, a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	call	_dawg_follow_arc
	ldhl	sp,	#23
	ld	a, c
	ld	(hl+), a
	ld	a, b
	ld	(hl+), a
	ld	a, e
	ld	(hl+), a
	ld	(hl), d
	pop	bc
;src/movegen.c:393: if (check_node == 0) return;  /* Invalid prefix */
	ldhl	sp,	#24
	ld	a, (hl-)
	or	a, (hl)
	dec	hl
	or	a, (hl)
	dec	hl
	or	a, (hl)
	jp	Z, 00144$
;src/movegen.c:385: for (uint8_t i = 0; i < gen.word_len; i++) {
	inc	c
	jr	00134$
00105$:
;src/movegen.c:396: extend_right(check_node, gen.anchor_col, gen.anchor_col, 0);
	ld	hl, #_gen + 34
	ld	b, (hl)
	xor	a, a
	push	af
	inc	sp
	ld	c, b
	push	bc
	ldhl	sp,	#24
	ld	a, (hl+)
	ld	c, a
	ld	a, (hl+)
	ld	b, a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	call	_extend_right
	jr	00108$
00107$:
;src/movegen.c:399: extend_right(dawg_get_root(), gen.anchor_col, gen.anchor_col, 0);
	ld	hl, #_gen + 34
	ld	l, (hl)
	push	hl
	call	_dawg_get_root
	pop	hl
	xor	a, a
	push	af
	inc	sp
	ld	a, l
	push	af
	ld	a, l
	inc	sp
	push	af
	inc	sp
	call	_extend_right
00108$:
;src/movegen.c:403: if (col < limit || col == 0) return;
	ldhl	sp,	#32
	ld	a, (hl+)
	sub	a, (hl)
	jp	C, 00144$
	dec	hl
	ld	a, (hl)
	or	a, a
	jp	Z, 00144$
;src/movegen.c:404: if (col > 0 && col - 1 < limit) return;
	ldhl	sp,	#32
	ld	a, (hl)
	or	a, a
	jr	Z, 00113$
	ld	a, (hl+)
	ld	c, a
	xor	a, a
	ld	b, a
	dec	bc
	ld	a, (hl)
	ldhl	sp,	#23
	ld	(hl+), a
	xor	a, a
	ld	(hl-), a
	ld	a, c
	sub	a, (hl)
	inc	hl
	ld	a, b
	sbc	a, (hl)
	ld	a, b
	ld	d, a
	ld	e, (hl)
	bit	7, e
	jr	Z, 00296$
	bit	7, d
	jr	NZ, 00297$
	cp	a, a
	jr	00297$
00296$:
	bit	7, d
	jr	Z, 00297$
	scf
00297$:
	jp	C, 00144$
00113$:
;src/movegen.c:407: uint8_t left_col = col - 1;
	ldhl	sp,	#32
	ld	a, (hl)
	dec	a
	ldhl	sp,	#0
	ld	(hl), a
;src/movegen.c:408: if (gen.row_letters[left_col] != EMPTY_SQUARE) return;
	ld	bc, #_gen + 59
	ld	l, (hl)
	ld	h, #0x00
	add	hl, bc
	ld	c, l
	ld	b, h
	ld	a, (bc)
	or	a, a
	jp	NZ, 00144$
;src/movegen.c:411: CrossSet cross_set = gen.row_cross_sets[left_col];
	ldhl	sp,	#0
	ld	a, (hl)
	add	a, a
	add	a, a
	ld	l, a
	ld	h, #0x00
	ld	de, #(_gen + 74)
	add	hl, de
	ld	e, l
	ld	d, h
	ld	a, (de)
	ldhl	sp,	#21
	ld	(hl+), a
	inc	de
	ld	a, (de)
	ld	(hl+), a
	inc	de
	ld	a, (de)
	ld	(hl+), a
	inc	de
	ld	a, (de)
	ld	(hl), a
	ldhl	sp,	#21
	ld	d, h
	ld	e, l
	ldhl	sp,	#1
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
;src/movegen.c:412: if (cross_set == EMPTY_CROSS_SET) return;
	ldhl	sp,	#24
	ld	a, (hl-)
	or	a, (hl)
	dec	hl
	or	a, (hl)
	dec	hl
	or	a, (hl)
	jp	Z, 00144$
;src/movegen.c:414: uint8_t bonus = gen.row_bonuses[left_col];
	ld	de, #(_gen + 164)
	ldhl	sp,	#0
	ld	l, (hl)
	ld	h, #0x00
	add	hl, de
	ld	c, l
	ld	b, h
	ld	a, (bc)
	ldhl	sp,	#29
;src/movegen.c:415: uint8_t lmult = letter_mult(bonus);
	ld	(hl), a
	call	_letter_mult
	ldhl	sp,	#5
	ld	(hl), a
;src/movegen.c:416: uint8_t wmult = word_mult_for_bonus(bonus);
	ldhl	sp,	#29
	ld	a, (hl)
	call	_word_mult_for_bonus
	ldhl	sp,	#6
	ld	(hl), a
;src/movegen.c:417: int16_t cross_score = gen.row_cross_scores[left_col];
	ld	bc, #_gen + 134
	ldhl	sp,	#0
	ld	a, (hl)
	add	a, a
	ld	l, a
	ld	h, #0x00
	add	hl, bc
	ld	e, l
	ld	d, h
	ld	a, (de)
	ldhl	sp,	#7
	ld	(hl+), a
	inc	de
	ld	a, (de)
	ld	(hl), a
;src/movegen.c:420: uint8_t saved_word_len = gen.word_len;
	ld	a, (#(_gen + 51) + 0)
	ldhl	sp,	#9
	ld	(hl), a
;src/movegen.c:421: uint8_t saved_word_start = gen.word_start;
	ld	a, (#(_gen + 52) + 0)
	ldhl	sp,	#10
	ld	(hl), a
;src/movegen.c:422: uint8_t saved_tiles_played = gen.tiles_played;
	ld	a, (#(_gen + 53) + 0)
	ldhl	sp,	#11
	ld	(hl), a
;src/movegen.c:423: int16_t saved_main_score = gen.main_score;
	ld	de, #(_gen + 54)
	ld	a, (de)
	ldhl	sp,	#12
	ld	(hl+), a
	inc	de
	ld	a, (de)
;src/movegen.c:424: int16_t saved_cross_scores = gen.cross_scores;
	ld	(hl+), a
	ld	de, #(_gen + 56)
	ld	a, (de)
	ld	(hl+), a
	inc	de
	ld	a, (de)
	ld	(hl), a
;src/movegen.c:425: uint8_t saved_word_mult = gen.word_mult;
	ld	a, (#(_gen + 58) + 0)
	ldhl	sp,	#16
	ld	(hl), a
;src/movegen.c:428: for (MachineLetter letter = ML_A; letter <= ML_Z; letter++) {
	ldhl	sp,	#29
	ld	(hl), #0x01
00143$:
	ld	a, #0x1a
	ldhl	sp,	#29
	sub	a, (hl)
	jp	C, 00144$
;src/movegen.c:430: if (!(cross_set & (1UL << letter))) continue;
	ld	a, (hl)
	push	af
	ld	bc, #0x0001
	ld	de, #0x0000
	pop	af
00298$:
	sla	c
	rl	b
	rl	e
	rl	d
	dec	a
	jr	NZ,00298$
	ldhl	sp,	#1
	ld	a, (hl+)
	and	a, c
	ld	c, a
	ld	a, (hl+)
	and	a, b
	ld	b, a
	ld	a, (hl+)
	and	a, e
	ld	e, a
	ld	a, (hl)
	and	a, d
	or	a, e
	or	a, b
	or	a, c
	jp	Z, 00131$
;src/movegen.c:433: if (gen.rack.counts[letter] > 0) {
	ld	de, #(_gen + 2)
	ldhl	sp,	#29
	ld	l, (hl)
	ld	h, #0x00
	add	hl, de
	push	hl
	ld	a, l
	ldhl	sp,	#19
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#18
	ld	(hl-), a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	a, (de)
	ld	c, a
	or	a, a
	jp	Z, 00125$
;src/movegen.c:434: gen.rack.counts[letter]--;
	dec	c
	ld	a, (hl-)
	ld	l, (hl)
	ld	h, a
	ld	(hl), c
;src/movegen.c:435: gen.rack.total--;
	ld	a, (#(_gen + 29) + 0)
	dec	a
	ld	(#(_gen + 29)),a
;src/movegen.c:437: uint8_t tile_score = TILE_SCORES[letter];
	ld	de, #_TILE_SCORES
	ldhl	sp,	#29
	ld	l, (hl)
	ld	h, #0x00
	add	hl, de
	ld	c, l
	ld	b, h
	ld	a, (bc)
;src/movegen.c:438: int16_t score_add = tile_score * lmult;
	ldhl	sp,	#5
	ld	e, (hl)
	call	__muluchar
	ldhl	sp,	#23
	ld	a, c
	ld	(hl+), a
	ld	a, b
	ld	(hl-), a
	ld	a, (hl)
	ldhl	sp,	#19
	ld	(hl), a
	ldhl	sp,	#24
	ld	a, (hl)
	ldhl	sp,	#20
;src/movegen.c:439: int16_t cross_add = 0;
	ld	(hl+), a
	xor	a, a
	ld	(hl+), a
	ld	(hl), a
;src/movegen.c:440: if (cross_score >= 0) {
	ldhl	sp,	#7
	ld	a, (hl+)
	bit	7, (hl)
	jr	NZ, 00122$
;src/movegen.c:441: cross_add = (tile_score * lmult + cross_score) * wmult;
	ldhl	sp,#23
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ldhl	sp,	#7
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	add	hl, de
	push	hl
	ld	a, l
	ldhl	sp,	#23
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#22
	ld	(hl), a
	ldhl	sp,	#6
	ld	a, (hl)
	ldhl	sp,	#23
	ld	(hl+), a
	xor	a, a
	ld	(hl-), a
	ld	a, (hl-)
	dec	hl
	ld	c, a
	ld	b, #0x00
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	call	__mulint
	ldhl	sp,	#21
	ld	a, c
	ld	(hl+), a
	ld	(hl), b
00122$:
;src/movegen.c:445: for (int8_t i = gen.word_len; i > 0; i--) {
	ld	hl, #(_gen + 51)
	ld	c, (hl)
00137$:
	ld	e, c
	xor	a, a
	ld	d, a
	sub	a, c
	bit	7, e
	jr	Z, 00300$
	bit	7, d
	jr	NZ, 00301$
	cp	a, a
	jr	00301$
00300$:
	bit	7, d
	jr	Z, 00301$
	scf
00301$:
	jr	NC, 00123$
;src/movegen.c:446: gen.word[i] = gen.word[i - 1];
	ld	a, #<((_gen + 36))
	add	a, c
	ld	e, a
	ld	a, #>((_gen + 36))
	adc	a, #0x00
	ld	d, a
	dec	c
	ld	hl, #(_gen + 36)
	ld	b, #0x00
	add	hl, bc
	ld	a, (hl)
	ld	(de), a
;src/movegen.c:445: for (int8_t i = gen.word_len; i > 0; i--) {
	jr	00137$
00123$:
;src/movegen.c:448: gen.word[0] = letter;
	ld	de, #(_gen + 36)
	ldhl	sp,	#29
	ld	a, (hl)
	ld	(de), a
;src/movegen.c:449: gen.word_start = left_col;
	ld	de, #(_gen + 52)
	ldhl	sp,	#0
	ld	a, (hl)
	ld	(de), a
;src/movegen.c:450: gen.word_len++;
	ld	a, (#(_gen + 51) + 0)
	inc	a
	ld	hl, #(_gen + 51)
;src/movegen.c:451: gen.tiles_played++;
	ld	(hl+), a
	inc	hl
	ld	a, (#(_gen + 53) + 0)
	inc	a
	ld	(hl), a
;src/movegen.c:452: gen.main_score += score_add;
	ld	hl, #(_gen + 54)
	ld	a, (hl+)
	ld	c, a
	ld	b, (hl)
	ldhl	sp,	#19
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	add	hl, bc
	ld	c, l
	ld	b, h
	ld	hl, #(_gen + 54)
	ld	a, c
	ld	(hl+), a
	ld	(hl), b
;src/movegen.c:453: gen.cross_scores += cross_add;
	ld	hl, #(_gen + 56)
	ld	a, (hl+)
	ld	c, a
	ld	b, (hl)
	ldhl	sp,	#21
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	add	hl, bc
	ld	c, l
	ld	b, h
	ld	hl, #(_gen + 56)
	ld	a, c
	ld	(hl+), a
	ld	(hl), b
;src/movegen.c:454: gen.word_mult *= wmult;
	ld	a, (#(_gen + 58) + 0)
	ldhl	sp,	#6
	ld	e, (hl)
	call	__muluchar
	ld	hl, #(_gen + 58)
	ld	(hl), c
;src/movegen.c:457: extend_left(node, left_col, limit);
	ldhl	sp,	#33
	ld	a, (hl)
	push	af
	inc	sp
	ldhl	sp,	#1
	ld	a, (hl)
	push	af
	inc	sp
	ldhl	sp,	#27
	ld	a, (hl+)
	ld	c, a
	ld	a, (hl+)
	ld	b, a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	call	_extend_left
;src/movegen.c:460: gen.word_len = saved_word_len;
	ld	de, #(_gen + 51)
	ldhl	sp,	#9
;src/movegen.c:461: gen.word_start = saved_word_start;
	ld	a, (hl+)
	ld	(de), a
	ld	de, #(_gen + 52)
;src/movegen.c:462: gen.tiles_played = saved_tiles_played;
	ld	a, (hl+)
	ld	(de), a
	ld	de, #(_gen + 53)
;src/movegen.c:463: gen.main_score = saved_main_score;
	ld	a, (hl+)
	ld	(de), a
	ld	de, #(_gen + 54)
	ld	a, (hl+)
	ld	(de), a
	inc	de
;src/movegen.c:464: gen.cross_scores = saved_cross_scores;
	ld	a, (hl+)
	ld	(de), a
	ld	de, #(_gen + 56)
	ld	a, (hl+)
	ld	(de), a
	inc	de
;src/movegen.c:465: gen.word_mult = saved_word_mult;
	ld	a, (hl+)
	ld	(de), a
	ld	de, #(_gen + 58)
;src/movegen.c:467: gen.rack.counts[letter]++;
	ld	a, (hl+)
	ld	(de), a
	ld	a, (hl+)
	ld	e, a
	ld	a, (hl-)
	ld	d, a
	ld	a, (de)
	inc	a
	ld	e, (hl)
	inc	hl
	ld	h, (hl)
	ld	l, e
	ld	(hl), a
;src/movegen.c:468: gen.rack.total++;
	ld	a, (#(_gen + 29) + 0)
	inc	a
	ld	(#(_gen + 29)),a
00125$:
;src/movegen.c:472: if (gen.rack.counts[BLANK_TILE] > 0) {
	ld	a, (#(_gen + 2) + 0)
	or	a, a
	jp	Z, 00131$
;src/movegen.c:473: gen.rack.counts[BLANK_TILE]--;
	dec	a
	ld	(#(_gen + 2)),a
;src/movegen.c:474: gen.rack.total--;
	ld	a, (#(_gen + 29) + 0)
	dec	a
	ld	(#(_gen + 29)),a
;src/movegen.c:476: int16_t cross_add = 0;
	xor	a, a
	ldhl	sp,	#20
	ld	(hl+), a
	ld	(hl), a
;src/movegen.c:477: if (cross_score >= 0) {
	ldhl	sp,	#7
	ld	a, (hl+)
	bit	7, (hl)
	jr	NZ, 00127$
;src/movegen.c:478: cross_add = cross_score * wmult;
	dec	hl
	dec	hl
	ld	a, (hl+)
	ld	c, a
	xor	a, a
	ld	b, a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	call	__mulint
	ldhl	sp,	#20
	ld	a, c
	ld	(hl+), a
	ld	(hl), b
00127$:
;src/movegen.c:481: for (int8_t i = gen.word_len; i > 0; i--) {
	ld	a, (#(_gen + 51) + 0)
	ldhl	sp,	#22
	ld	(hl), a
00140$:
	ldhl	sp,	#22
	ld	e, (hl)
	xor	a, a
	ld	d, a
	sub	a, (hl)
	bit	7, e
	jr	Z, 00302$
	bit	7, d
	jr	NZ, 00303$
	cp	a, a
	jr	00303$
00302$:
	bit	7, d
	jr	Z, 00303$
	scf
00303$:
	jr	NC, 00128$
;src/movegen.c:482: gen.word[i] = gen.word[i - 1];
	ld	de, #(_gen + 36)
	ldhl	sp,	#22
	ld	l, (hl)
	ld	h, #0x00
	add	hl, de
	push	hl
	ld	a, l
	ldhl	sp,	#25
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#24
	ld	(hl-), a
	dec	hl
	ld	c, (hl)
	dec	c
	ld	hl, #(_gen + 36)
	ld	b, #0x00
	add	hl, bc
	ld	a, (hl)
	ldhl	sp,	#23
	ld	e, (hl)
	inc	hl
	ld	h, (hl)
	ld	l, e
	ld	(hl), a
;src/movegen.c:481: for (int8_t i = gen.word_len; i > 0; i--) {
	ldhl	sp,	#22
	ld	(hl), c
	jr	00140$
00128$:
;src/movegen.c:484: gen.word[0] = BLANKED(letter);
	ldhl	sp,	#29
	ld	a, (hl)
	set	7, a
	ld	(#(_gen + 36)),a
;src/movegen.c:485: gen.word_start = left_col;
	ld	de, #(_gen + 52)
	ldhl	sp,	#0
	ld	a, (hl)
	ld	(de), a
;src/movegen.c:486: gen.word_len++;
	ld	a, (#(_gen + 51) + 0)
	inc	a
	ld	hl, #(_gen + 51)
;src/movegen.c:487: gen.tiles_played++;
	ld	(hl+), a
	inc	hl
	ld	a, (#(_gen + 53) + 0)
	inc	a
	ld	(hl), a
;src/movegen.c:488: gen.cross_scores += cross_add;
	ld	hl, #(_gen + 56)
	ld	a, (hl+)
	ld	c, a
	ld	b, (hl)
	ldhl	sp,	#20
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	add	hl, bc
	ld	c, l
	ld	b, h
	ld	hl, #(_gen + 56)
	ld	a, c
	ld	(hl+), a
	ld	(hl), b
;src/movegen.c:489: gen.word_mult *= wmult;
	ld	a, (#(_gen + 58) + 0)
	ldhl	sp,	#6
	ld	e, (hl)
	call	__muluchar
	ld	hl, #(_gen + 58)
	ld	(hl), c
;src/movegen.c:491: extend_left(node, left_col, limit);
	ldhl	sp,	#33
	ld	a, (hl)
	push	af
	inc	sp
	ldhl	sp,	#1
	ld	a, (hl)
	push	af
	inc	sp
	ldhl	sp,	#27
	ld	a, (hl+)
	ld	c, a
	ld	a, (hl+)
	ld	b, a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	call	_extend_left
;src/movegen.c:494: gen.word_len = saved_word_len;
	ld	de, #(_gen + 51)
	ldhl	sp,	#9
;src/movegen.c:495: gen.word_start = saved_word_start;
	ld	a, (hl+)
	ld	(de), a
	ld	de, #(_gen + 52)
;src/movegen.c:496: gen.tiles_played = saved_tiles_played;
	ld	a, (hl+)
	ld	(de), a
	ld	de, #(_gen + 53)
;src/movegen.c:497: gen.main_score = saved_main_score;
	ld	a, (hl+)
	ld	(de), a
	ld	de, #(_gen + 54)
	ld	a, (hl+)
	ld	(de), a
	inc	de
;src/movegen.c:498: gen.cross_scores = saved_cross_scores;
	ld	a, (hl+)
	ld	(de), a
	ld	de, #(_gen + 56)
	ld	a, (hl+)
	ld	(de), a
	inc	de
;src/movegen.c:499: gen.word_mult = saved_word_mult;
	ld	a, (hl+)
	ld	(de), a
	ld	de, #(_gen + 58)
	ld	a, (hl)
	ld	(de), a
;src/movegen.c:501: gen.rack.counts[BLANK_TILE]++;
	ld	a, (#(_gen + 2) + 0)
	inc	a
	ld	(#(_gen + 2)),a
;src/movegen.c:502: gen.rack.total++;
	ld	a, (#(_gen + 29) + 0)
	inc	a
	ld	(#(_gen + 29)),a
00131$:
;src/movegen.c:428: for (MachineLetter letter = ML_A; letter <= ML_Z; letter++) {
	ldhl	sp,	#29
	inc	(hl)
	jp	00143$
00144$:
;src/movegen.c:505: }
	add	sp, #30
	pop	hl
	pop	af
	jp	(hl)
;src/movegen.c:510: static void generate_anchor(uint8_t anchor_col, uint8_t left_limit) {
;	---------------------------------
; Function generate_anchor
; ---------------------------------
_generate_anchor:
	add	sp, #-11
	ldhl	sp,	#9
	ld	(hl-), a
;src/movegen.c:511: gen.anchor_col = anchor_col;
	ld	a, e
	ld	(hl+), a
	ld	de, #(_gen + 34)
;src/movegen.c:512: gen.left_limit = left_limit;
	ld	a, (hl-)
	ld	(de), a
	ld	de, #(_gen + 35)
	ld	a, (hl)
	ld	(de), a
;src/movegen.c:515: gen.word_len = 0;
	ld	hl, #(_gen + 51)
	ld	(hl), #0x00
;src/movegen.c:516: gen.word_start = anchor_col;
	ld	de, #(_gen + 52)
	ldhl	sp,	#9
	ld	a, (hl)
	ld	(de), a
;src/movegen.c:517: gen.tiles_played = 0;
	ld	hl, #_gen + 53
	ld	(hl), #0x00
;src/movegen.c:518: gen.main_score = 0;
	ld	hl, #(_gen + 54)
	xor	a, a
	ld	(hl+), a
;src/movegen.c:519: gen.cross_scores = 0;
	ld	(hl+), a
	xor	a, a
	ld	(hl+), a
;src/movegen.c:520: gen.word_mult = 1;
	ld	(hl+), a
	ld	(hl), #0x01
;src/movegen.c:523: if (anchor_col > 0 && gen.row_letters[anchor_col - 1] != EMPTY_SQUARE) {
	ldhl	sp,	#9
	ld	a, (hl)
	or	a, a
	jp	Z, 00109$
	ld	c, (hl)
	dec	c
	ld	hl, #(_gen + 59)
	ld	b, #0x00
	add	hl, bc
	ld	a, (hl)
	or	a, a
	jp	Z, 00109$
;src/movegen.c:525: int8_t prefix_start = anchor_col - 1;
	ldhl	sp,	#2
	ld	(hl), c
;src/movegen.c:526: while (prefix_start > 0 && gen.row_letters[prefix_start - 1] != EMPTY_SQUARE) {
00102$:
	ldhl	sp,	#2
	ld	e, (hl)
	xor	a, a
	ld	d, a
	sub	a, (hl)
	bit	7, e
	jr	Z, 00182$
	bit	7, d
	jr	NZ, 00183$
	cp	a, a
	jr	00183$
00182$:
	bit	7, d
	jr	Z, 00183$
	scf
00183$:
	jr	NC, 00104$
	ldhl	sp,	#2
	ld	a, (hl)
	dec	a
	ldhl	sp,	#10
	ld	(hl), a
	ld	de, #(_gen + 59)
	ld	l, (hl)
	ld	h, #0x00
	add	hl, de
	push	hl
	ld	a, l
	ldhl	sp,	#8
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#7
	ld	(hl-), a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	a, (de)
	or	a, a
	jr	Z, 00104$
;src/movegen.c:527: prefix_start--;
	ldhl	sp,	#10
	ld	a, (hl)
	ldhl	sp,	#2
	ld	(hl), a
	jr	00102$
00104$:
;src/movegen.c:531: uint32_t node = dawg_get_root();
	call	_dawg_get_root
	ldhl	sp,	#3
	ld	a, c
	ld	(hl+), a
	ld	a, b
	ld	(hl+), a
	ld	a, e
	ld	(hl+), a
	ld	(hl), d
;src/movegen.c:532: for (int8_t col = prefix_start; col < anchor_col; col++) {
	ldhl	sp,	#2
	ld	a, (hl)
	ldhl	sp,	#10
	ld	(hl), a
00113$:
	ldhl	sp,	#10
	ld	a, (hl)
	ldhl	sp,	#0
	ld	(hl+), a
	rlca
	sbc	a, a
	ld	(hl), a
	ldhl	sp,	#9
	ld	c, (hl)
	ld	b, #0x00
	ldhl	sp,	#0
	ld	a, (hl+)
	sub	a, c
	ld	a, (hl)
	sbc	a, b
	ld	d, (hl)
	ld	a, b
	bit	7,a
	jr	Z, 00184$
	bit	7, d
	jr	NZ, 00185$
	cp	a, a
	jr	00185$
00184$:
	bit	7, d
	jr	Z, 00185$
	scf
00185$:
	jr	NC, 00107$
;src/movegen.c:533: MachineLetter letter = UNBLANKED(gen.row_letters[col]);
	ld	de, #(_gen + 59)
	ldhl	sp,	#10
	ld	l, (hl)
	ld	h, #0x00
	add	hl, de
	ld	c, l
	ld	b, h
	ld	a, (bc)
	and	a, #0x7f
	ldhl	sp,	#7
	ld	(hl), a
;src/movegen.c:534: gen.word[gen.word_len] = PLAYED_THROUGH_MARKER;
	ld	hl, #(_gen + 51)
	ld	l, (hl)
	ld	h, #0x00
	ld	de, #(_gen + 36)
	add	hl, de
	ld	(hl), #0xff
;src/movegen.c:535: uint8_t tile_score = IS_BLANKED(gen.row_letters[col]) ? 0 : TILE_SCORES[letter];
	ld	a, (bc)
	rlca
	jr	NC, 00117$
	xor	a, a
	jr	00118$
00117$:
	ld	de, #_TILE_SCORES
	ldhl	sp,	#7
	ld	l, (hl)
	ld	h, #0x00
	add	hl, de
	ld	c, l
	ld	b, h
	ld	a, (bc)
00118$:
	ld	c, a
;src/movegen.c:536: gen.main_score += tile_score;
	ld	hl, #(_gen + 54)
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	ld	b, #0x00
	add	hl, bc
	ld	c, l
	ld	b, h
	ld	hl, #(_gen + 54)
	ld	a, c
	ld	(hl+), a
	ld	(hl), b
;src/movegen.c:537: gen.word_len++;
	ld	a, (#(_gen + 51) + 0)
	inc	a
	ld	(#(_gen + 51)),a
;src/movegen.c:539: node = dawg_follow_arc(node, letter);
	ldhl	sp,	#7
	ld	a, (hl)
	push	af
	inc	sp
	ldhl	sp,	#4
	ld	a, (hl+)
	ld	c, a
	ld	a, (hl+)
	ld	b, a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	call	_dawg_follow_arc
	ldhl	sp,	#3
	ld	a, c
	ld	(hl+), a
	ld	a, b
	ld	(hl+), a
	ld	a, e
	ld	(hl+), a
	ld	(hl), d
;src/movegen.c:540: if (node == 0) return;  /* Invalid prefix - can't generate from this anchor */
	ldhl	sp,	#6
	ld	a, (hl-)
	or	a, (hl)
	dec	hl
	or	a, (hl)
	dec	hl
	or	a, (hl)
	jr	Z, 00115$
;src/movegen.c:532: for (int8_t col = prefix_start; col < anchor_col; col++) {
	ldhl	sp,	#10
	inc	(hl)
	jp	00113$
00107$:
;src/movegen.c:542: gen.word_start = prefix_start;
	ld	de, #(_gen + 52)
	ldhl	sp,	#2
	ld	a, (hl)
	ld	(de), a
;src/movegen.c:545: extend_right(node, anchor_col, anchor_col, 0);
	xor	a, a
	push	af
	inc	sp
	ldhl	sp,	#10
	ld	d, (hl)
	ld	e, (hl)
	push	de
	ldhl	sp,	#6
	ld	a, (hl+)
	ld	c, a
	ld	a, (hl+)
	ld	b, a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	call	_extend_right
	jr	00115$
00109$:
;src/movegen.c:548: extend_left(dawg_get_root(), anchor_col, left_limit);
	call	_dawg_get_root
	ldhl	sp,	#8
	ld	a, (hl+)
	push	af
	inc	sp
	ld	a, (hl)
	push	af
	inc	sp
	call	_extend_left
00115$:
;src/movegen.c:550: }
	add	sp, #11
	ret
;src/movegen.c:555: static void generate_row(uint8_t row, uint8_t dir) {
;	---------------------------------
; Function generate_row
; ---------------------------------
_generate_row:
	add	sp, #-10
	ldhl	sp,	#8
	ld	(hl-), a
	ld	(hl), e
;src/movegen.c:556: cache_row(row, dir);
	ld	a, (hl+)
	ld	e, a
	ld	a, (hl)
	call	_cache_row
;src/movegen.c:559: uint8_t last_anchor = 0;  /* Left limit for current anchor */
	ldhl	sp,	#0
	ld	(hl), #0x00
;src/movegen.c:561: for (uint8_t col = 0; col < BOARD_DIM; col++) {
	ldhl	sp,	#8
	ld	a, (hl)
	sub	a, #0x07
	ld	a, #0x01
	jr	Z, 00248$
	xor	a, a
00248$:
	ldhl	sp,	#1
	ld	(hl), a
	ldhl	sp,	#9
	ld	(hl), #0x00
00131$:
	ldhl	sp,	#9
	ld	a, (hl)
	sub	a, #0x0f
	jp	NC, 00132$
;src/movegen.c:562: if (gen.row_letters[col] != EMPTY_SQUARE) {
	ld	de, #(_gen + 59)
	ld	l, (hl)
	ld	h, #0x00
	add	hl, de
	push	hl
	ld	a, l
	ldhl	sp,	#7
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#6
	ld	(hl-), a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	a, (de)
	or	a, a
	jr	Z, 00102$
;src/movegen.c:564: last_anchor = col + 1;
	ldhl	sp,	#9
	ld	a, (hl)
	inc	a
	ldhl	sp,	#0
	ld	(hl), a
;src/movegen.c:565: continue;
	jp	00128$
00102$:
;src/movegen.c:569: uint8_t is_anchor = 0;
	ldhl	sp,	#2
;src/movegen.c:577: if ((r > 0 && gen.board->letters[(r-1) * BOARD_DIM + c] != EMPTY_SQUARE) ||
	xor	a, a
	ld	(hl+), a
	ld	de, #_gen
	ld	a, (de)
	ld	(hl+), a
	inc	de
	ld	a, (de)
	ld	(hl), a
;src/movegen.c:573: if (dir == DIR_HORIZONTAL) {
	ldhl	sp,	#7
	ld	a, (hl)
	or	a, a
	jr	NZ, 00114$
;src/movegen.c:574: r = row;
	inc	hl
;src/movegen.c:575: c = col;
	ld	a, (hl+)
	ld	b, a
;src/movegen.c:577: if ((r > 0 && gen.board->letters[(r-1) * BOARD_DIM + c] != EMPTY_SQUARE) ||
	ld	a, (hl-)
	ld	c, a
	ld	a, (hl)
	or	a, a
	jr	Z, 00107$
	ld	e, (hl)
	ld	d, #0x00
	ld	l, e
	ld	h, d
	dec	hl
	ld	e, l
	ld	d, h
	add	hl, hl
	add	hl, de
	add	hl, hl
	add	hl, de
	add	hl, hl
	add	hl, de
	push	hl
	ld	a, l
	ldhl	sp,	#7
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#6
	ld	(hl), a
	ldhl	sp,	#9
	ld	e, (hl)
	ld	d, #0x00
	ldhl	sp,	#5
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	add	hl, de
	ld	e, l
	ld	d, h
	ldhl	sp,	#3
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	add	hl, de
	ld	e, l
	ld	d, h
	ld	a, (de)
	or	a, a
	jr	NZ, 00103$
00107$:
;src/movegen.c:578: (r < BOARD_DIM-1 && gen.board->letters[(r+1) * BOARD_DIM + c] != EMPTY_SQUARE)) {
	ld	a, b
	sub	a, #0x0e
	jp	NC, 00115$
	xor	a, a
	ld	l, b
	ld	h, a
	inc	hl
	ld	e, l
	ld	d, h
	add	hl, hl
	add	hl, de
	add	hl, hl
	add	hl, de
	add	hl, hl
	add	hl, de
	ld	b, #0x00
	add	hl, bc
	ld	c, l
	ld	b, h
	ldhl	sp,	#3
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	add	hl, bc
	ld	c, l
	ld	b, h
	ld	a, (bc)
	or	a, a
	jr	Z, 00115$
00103$:
;src/movegen.c:579: is_anchor = 1;
	ldhl	sp,	#2
	ld	(hl), #0x01
	jr	00115$
00114$:
;src/movegen.c:583: r = col;
	ldhl	sp,	#9
	ld	a, (hl)
	ldhl	sp,	#5
	ld	(hl), a
;src/movegen.c:584: c = row;
	ldhl	sp,	#8
	ld	a, (hl-)
	dec	hl
;src/movegen.c:586: if ((c > 0 && gen.board->letters[r * BOARD_DIM + c - 1] != EMPTY_SQUARE) ||
	ld	(hl+), a
	inc	hl
	ld	a, (hl)
	or	a, a
	jr	Z, 00112$
	inc	hl
	ld	c, (hl)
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
	ldhl	sp,	#8
	ld	a, (hl)
	ld	e, #0x00
	add	a, c
	ld	c, a
	ld	a, e
	adc	a, b
	ld	b, a
	dec	bc
	ldhl	sp,	#3
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	add	hl, bc
	ld	c, l
	ld	b, h
	ld	a, (bc)
	or	a, a
	jr	NZ, 00108$
00112$:
;src/movegen.c:587: (c < BOARD_DIM-1 && gen.board->letters[r * BOARD_DIM + c + 1] != EMPTY_SQUARE)) {
	ldhl	sp,	#6
	ld	a, (hl)
	sub	a, #0x0e
	jr	NC, 00115$
	dec	hl
	ld	c, (hl)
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
	ldhl	sp,	#6
	ld	a, (hl)
	ld	e, #0x00
	add	a, c
	ld	c, a
	ld	a, e
	adc	a, b
	ld	b, a
	inc	bc
	ldhl	sp,	#3
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	add	hl, bc
	ld	c, l
	ld	b, h
	ld	a, (bc)
	or	a, a
	jr	Z, 00115$
00108$:
;src/movegen.c:588: is_anchor = 1;
	ldhl	sp,	#2
	ld	(hl), #0x01
00115$:
;src/movegen.c:593: if (col > 0 && gen.row_letters[col - 1] != EMPTY_SQUARE) {
	ldhl	sp,	#9
	ld	a, (hl)
	or	a, a
	jr	Z, 00117$
	ld	l, (hl)
	dec	l
	ld	h, #0x00
	ld	de, #(_gen + 59)
	add	hl, de
	ld	a, (hl)
	or	a, a
	jr	Z, 00117$
;src/movegen.c:594: is_anchor = 1;
	ldhl	sp,	#2
	ld	(hl), #0x01
00117$:
;src/movegen.c:596: if (col < BOARD_DIM - 1 && gen.row_letters[col + 1] != EMPTY_SQUARE) {
	ldhl	sp,	#9
	ld	a, (hl)
	sub	a, #0x0e
	jr	NC, 00120$
	ld	l, (hl)
	inc	l
	ld	h, #0x00
	ld	de, #(_gen + 59)
	add	hl, de
	ld	a, (hl)
	or	a, a
	jr	Z, 00120$
;src/movegen.c:597: is_anchor = 1;
	ldhl	sp,	#2
	ld	(hl), #0x01
00120$:
;src/movegen.c:601: if (gen.board->tiles_played == 0 && col == 7 && row == 7) {
	ldhl	sp,#3
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	hl, #0x0152
	add	hl, de
	ld	c, l
	ld	b, h
	ld	a, (bc)
	ldhl	sp,	#6
	ld	(hl), a
	or	a, a
	jr	NZ, 00123$
	ldhl	sp,	#9
	ld	a, (hl)
	sub	a, #0x07
	jr	NZ, 00123$
	ldhl	sp,	#1
	ld	a, (hl)
	or	a, a
	jr	Z, 00123$
;src/movegen.c:602: is_anchor = 1;
	inc	hl
	ld	(hl), #0x01
00123$:
;src/movegen.c:605: if (is_anchor) {
	ldhl	sp,	#2
	ld	a, (hl)
	or	a, a
	jr	Z, 00128$
;src/movegen.c:606: generate_anchor(col, last_anchor);
	dec	hl
	dec	hl
	ld	e, (hl)
	ldhl	sp,	#9
	ld	a, (hl)
	call	_generate_anchor
00128$:
;src/movegen.c:561: for (uint8_t col = 0; col < BOARD_DIM; col++) {
	ldhl	sp,	#9
	inc	(hl)
	jp	00131$
00132$:
;src/movegen.c:609: }
	add	sp, #10
	ret
;src/movegen.c:614: void generate_moves(const Board *board, const Rack *rack, MoveList *moves) {
;	---------------------------------
; Function generate_moves
; ---------------------------------
_generate_moves::
	push	de
;src/movegen.c:615: gen.board = board;
	ld	de, #_gen
	ldhl	sp,	#0
	ld	a, (hl+)
	ld	(de), a
	inc	de
	ld	a, (hl)
	ld	(de), a
;src/movegen.c:616: memcpy(&gen.rack, rack, sizeof(Rack));
	ld	de, #0x001c
	push	de
	ld	de, #(_gen + 2)
	call	_memcpy
;src/movegen.c:617: gen.moves = moves;
	ld	de, #(_gen + 30)
	ldhl	sp,	#4
	ld	a, (hl+)
	ld	(de), a
	inc	de
;src/movegen.c:619: movelist_init(moves);
	ld	a, (hl-)
	ld	(de), a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	call	_movelist_init
;src/movegen.c:622: for (uint8_t row = 0; row < BOARD_DIM; row++) {
	ld	c, #0x00
00104$:
	ld	a, c
	sub	a, #0x0f
	jr	NC, 00101$
;src/movegen.c:623: generate_row(row, DIR_HORIZONTAL);
	push	bc
	ld	e, #0x00
	ld	a, c
	call	_generate_row
	pop	bc
;src/movegen.c:622: for (uint8_t row = 0; row < BOARD_DIM; row++) {
	inc	c
	jr	00104$
00101$:
;src/movegen.c:627: for (uint8_t col = 0; col < BOARD_DIM; col++) {
	ld	c, #0x00
00107$:
	ld	a, c
	sub	a, #0x0f
	jr	NC, 00109$
;src/movegen.c:628: generate_row(col, DIR_VERTICAL);
	push	bc
	ld	e, #0x01
	ld	a, c
	call	_generate_row
	pop	bc
;src/movegen.c:627: for (uint8_t col = 0; col < BOARD_DIM; col++) {
	inc	c
	jr	00107$
00109$:
;src/movegen.c:630: }
	inc	sp
	inc	sp
	pop	hl
	pop	af
	jp	(hl)
	.area _CODE
	.area _INITIALIZER
	.area _CABS (ABS)
