;--------------------------------------------------------
; File Created by SDCC : free open source ISO C Compiler
; Version 4.5.1 #15267 (Mac OS X ppc)
;--------------------------------------------------------
	.module game
	
;--------------------------------------------------------
; Public variables in this module
;--------------------------------------------------------
	.globl _memset
	.globl _board_compute_cross_set
	.globl _board_apply_move
	.globl _board_init
	.globl _TILE_COUNTS
	.globl _TILE_SCORES
	.globl _rng_seed
	.globl _rack_init
	.globl _rack_add_tile
	.globl _rack_remove_tile
	.globl _rack_has_tile
	.globl _bag_init
	.globl _bag_shuffle
	.globl _bag_draw
	.globl _bag_refill_rack
	.globl _bag_return_tiles
	.globl _score_move
	.globl _game_init
	.globl _game_play_move
	.globl _game_pass
	.globl _game_exchange
	.globl _game_is_over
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
_rng_state:
	.ds 2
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
;src/game.c:40: void rng_seed(uint16_t seed) {
;	---------------------------------
; Function rng_seed
; ---------------------------------
_rng_seed::
;src/game.c:42: rng_state = seed ? seed : 12345;
	ld	a, d
	or	a, e
	jr	NZ, 00104$
	ld	de, #0x3039
00104$:
	ld	hl, #_rng_state
	ld	a, e
	ld	(hl+), a
	ld	(hl), d
;src/game.c:43: }
	ret
_TILE_SCORES:
	.db #0x00	; 0
	.db #0x01	; 1
	.db #0x03	; 3
	.db #0x03	; 3
	.db #0x02	; 2
	.db #0x01	; 1
	.db #0x04	; 4
	.db #0x02	; 2
	.db #0x04	; 4
	.db #0x01	; 1
	.db #0x08	; 8
	.db #0x05	; 5
	.db #0x01	; 1
	.db #0x03	; 3
	.db #0x01	; 1
	.db #0x01	; 1
	.db #0x03	; 3
	.db #0x0a	; 10
	.db #0x01	; 1
	.db #0x01	; 1
	.db #0x01	; 1
	.db #0x01	; 1
	.db #0x04	; 4
	.db #0x04	; 4
	.db #0x08	; 8
	.db #0x04	; 4
	.db #0x0a	; 10
_TILE_COUNTS:
	.db #0x02	; 2
	.db #0x09	; 9
	.db #0x02	; 2
	.db #0x02	; 2
	.db #0x04	; 4
	.db #0x0c	; 12
	.db #0x02	; 2
	.db #0x03	; 3
	.db #0x02	; 2
	.db #0x09	; 9
	.db #0x01	; 1
	.db #0x01	; 1
	.db #0x04	; 4
	.db #0x02	; 2
	.db #0x06	; 6
	.db #0x08	; 8
	.db #0x02	; 2
	.db #0x01	; 1
	.db #0x06	; 6
	.db #0x04	; 4
	.db #0x06	; 6
	.db #0x04	; 4
	.db #0x02	; 2
	.db #0x02	; 2
	.db #0x01	; 1
	.db #0x02	; 2
	.db #0x01	; 1
;src/game.c:45: static uint16_t rng_next(void) {
;	---------------------------------
; Function rng_next
; ---------------------------------
_rng_next:
;src/game.c:46: rng_state ^= rng_state << 7;
	ld	a, (_rng_state)
	ld	hl, #_rng_state + 1
	ld	c, (hl)
	dec	hl
	add	a, a
	rl	c
	add	a, a
	rl	c
	add	a, a
	rl	c
	add	a, a
	rl	c
	add	a, a
	rl	c
	add	a, a
	rl	c
	add	a, a
	rl	c
	xor	a, (hl)
	ld	(hl+), a
	ld	a, c
	xor	a, (hl)
;src/game.c:47: rng_state ^= rng_state >> 9;
	ld	(hl-), a
	srl	a
	ld	c, a
	ld	a, (hl)
	xor	a, c
;src/game.c:48: rng_state ^= rng_state << 8;
	ld	(hl+), a
	xor	a, (hl)
;src/game.c:49: return rng_state;
	ld	(hl-), a
	ld	a, (hl+)
	ld	c, a
	ld	b, (hl)
;src/game.c:50: }
	ret
;src/game.c:53: static uint8_t rng_range(uint8_t n) {
;	---------------------------------
; Function rng_range
; ---------------------------------
_rng_range:
	dec	sp
	ldhl	sp,	#0
	ld	(hl), a
;src/game.c:55: uint16_t r = rng_next();
	call	_rng_next
;src/game.c:56: return (uint8_t)(((uint16_t)(r & 0xFF) * n) >> 8);
	xor	a, a
	ld	e, c
	ld	d, a
	ldhl	sp,	#0
	ld	c, (hl)
	xor	a, a
	ld	b, a
	call	__mulint
	ld	a, b
;src/game.c:57: }
	inc	sp
	ret
;src/game.c:63: void rack_init(Rack *rack) {
;	---------------------------------
; Function rack_init
; ---------------------------------
_rack_init::
;src/game.c:64: memset(rack->counts, 0, ALPHABET_SIZE);
	ld	c,e
	ld	b,d
	ld	hl, #0x001b
	push	hl
	ld	l, h
	push	hl
	push	de
	call	_memset
	add	sp, #6
;src/game.c:65: rack->total = 0;
	ld	hl, #0x001b
	add	hl, bc
	ld	(hl), #0x00
;src/game.c:66: }
	ret
;src/game.c:68: void rack_add_tile(Rack *rack, MachineLetter tile) {
;	---------------------------------
; Function rack_add_tile
; ---------------------------------
_rack_add_tile::
;src/game.c:69: rack->counts[tile]++;
	ld	l, a
	ld	h, #0x00
	add	hl, de
	inc	(hl)
;src/game.c:70: rack->total++;
	ld	hl, #0x001b
	add	hl, de
	inc	(hl)
;src/game.c:71: }
	ret
;src/game.c:73: uint8_t rack_remove_tile(Rack *rack, MachineLetter tile) {
;	---------------------------------
; Function rack_remove_tile
; ---------------------------------
_rack_remove_tile::
;src/game.c:74: if (rack->counts[tile] == 0) return 0;
	ld	l, a
	ld	h, #0x00
	add	hl, de
	ld	a, (hl)
	or	a,a
	ret	Z
;src/game.c:75: rack->counts[tile]--;
	dec	a
	ld	(hl), a
;src/game.c:76: rack->total--;
	ld	hl, #0x001b
	add	hl, de
	dec	(hl)
;src/game.c:77: return 1;
	ld	a, #0x01
;src/game.c:78: }
	ret
;src/game.c:80: uint8_t rack_has_tile(const Rack *rack, MachineLetter tile) {
;	---------------------------------
; Function rack_has_tile
; ---------------------------------
_rack_has_tile::
;src/game.c:81: return rack->counts[tile] > 0;
	ld	l, a
	ld	h, #0x00
	add	hl, de
	ld	a, (hl)
	or	a, a
	ld	a, #0x01
	ret	NZ
	xor	a, a
;src/game.c:82: }
	ret
;src/game.c:88: void bag_init(Bag *bag) {
;	---------------------------------
; Function bag_init
; ---------------------------------
_bag_init::
	add	sp, #-9
	ld	c, e
	ld	b, d
;src/game.c:89: bag->count = 0;
	ld	hl, #0x0064
	add	hl, bc
	inc	sp
	inc	sp
	ld	(hl), #0x00
	push	hl
;src/game.c:92: for (uint8_t letter = 0; letter < ALPHABET_SIZE; letter++) {
	ldhl	sp,	#2
	ld	a, c
	ld	(hl+), a
	ld	(hl), b
	ldhl	sp,	#7
	ld	(hl), #0x00
00107$:
	ldhl	sp,	#7
	ld	a, (hl)
	sub	a, #0x1b
	jr	NC, 00109$
;src/game.c:93: for (uint8_t j = 0; j < TILE_COUNTS[letter]; j++) {
	ld	de, #_TILE_COUNTS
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
	ldhl	sp,	#8
	ld	(hl), #0x00
00104$:
	ldhl	sp,#4
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	a, (de)
	ld	c, a
	ldhl	sp,	#8
	ld	a, (hl)
	sub	a, c
	jr	NC, 00108$
;src/game.c:94: bag->tiles[bag->count++] = letter;
	dec	hl
	dec	hl
	pop	de
	push	de
	ld	a, (de)
	ld	(hl), a
	inc	a
	pop	hl
	push	hl
	ld	(hl), a
	ldhl	sp,	#6
	ld	e, (hl)
	ld	d, #0x00
	ldhl	sp,	#2
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	add	hl, de
	ld	c, l
	ld	b, h
	ldhl	sp,	#7
;src/game.c:93: for (uint8_t j = 0; j < TILE_COUNTS[letter]; j++) {
	ld	a, (hl+)
	ld	(bc), a
	inc	(hl)
	jr	00104$
00108$:
;src/game.c:92: for (uint8_t letter = 0; letter < ALPHABET_SIZE; letter++) {
	ldhl	sp,	#7
	inc	(hl)
	jr	00107$
00109$:
;src/game.c:97: }
	add	sp, #9
	ret
;src/game.c:99: void bag_shuffle(Bag *bag) {
;	---------------------------------
; Function bag_shuffle
; ---------------------------------
_bag_shuffle::
	add	sp, #-6
	ld	c, e
	ld	b, d
;src/game.c:101: for (uint8_t i = bag->count - 1; i > 0; i--) {
	ld	hl, #0x0064
	add	hl, bc
	ld	a, (hl)
	dec	a
	ldhl	sp,	#5
	ld	(hl), a
00103$:
	ldhl	sp,	#5
	ld	a, (hl)
	or	a, a
	jr	Z, 00105$
;src/game.c:102: uint8_t j = rng_range(i + 1);
	ld	a, (hl)
	inc	a
	push	bc
	call	_rng_range
	ldhl	sp,	#6
	ld	(hl), a
	pop	bc
;src/game.c:103: MachineLetter tmp = bag->tiles[i];
	ldhl	sp,	#5
	ld	l, (hl)
	ld	h, #0x00
	add	hl, bc
	inc	sp
	inc	sp
	ld	e, l
	ld	d, h
	push	de
	ld	a, (de)
	ldhl	sp,	#2
;src/game.c:104: bag->tiles[i] = bag->tiles[j];
	ld	(hl+), a
	inc	hl
	ld	l, (hl)
	ld	h, #0x00
	add	hl, bc
	push	hl
	ld	a, l
	ldhl	sp,	#5
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#4
	ld	(hl-), a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	a, (de)
	pop	hl
	push	hl
	ld	(hl), a
;src/game.c:105: bag->tiles[j] = tmp;
	ldhl	sp,	#3
	ld	a, (hl+)
	ld	e, a
	ld	a, (hl-)
	dec	hl
	ld	d, a
	ld	a, (hl)
	ld	(de), a
;src/game.c:101: for (uint8_t i = bag->count - 1; i > 0; i--) {
	ldhl	sp,	#5
	dec	(hl)
	jr	00103$
00105$:
;src/game.c:107: }
	add	sp, #6
	ret
;src/game.c:109: MachineLetter bag_draw(Bag *bag) {
;	---------------------------------
; Function bag_draw
; ---------------------------------
_bag_draw::
;src/game.c:110: if (bag->count == 0) return EMPTY_SQUARE;
	ld	hl, #0x0064
	add	hl, de
	ld	a, (hl)
	or	a,a
	ret	Z
;src/game.c:111: return bag->tiles[--bag->count];
	dec	a
	ld	(hl), a
	ld	l, a
	ld	h, #0x00
	add	hl, de
	ld	a, (hl)
;src/game.c:112: }
	ret
;src/game.c:114: void bag_refill_rack(Bag *bag, Rack *rack) {
;	---------------------------------
; Function bag_refill_rack
; ---------------------------------
_bag_refill_rack::
	add	sp, #-6
	ldhl	sp,	#4
	ld	a, e
	ld	(hl+), a
	ld	(hl), d
	ldhl	sp,	#2
	ld	a, c
	ld	(hl+), a
;src/game.c:115: while (rack->total < RACK_SIZE && bag->count > 0) {
	ld	a, b
	ld	(hl+), a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	hl, #0x0064
	add	hl, de
	inc	sp
	inc	sp
	push	hl
	ldhl	sp,#2
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	hl, #0x001b
	add	hl, de
	ld	c, l
	ld	b, h
00102$:
	ld	a, (bc)
	sub	a, #0x07
	jr	NC, 00105$
	pop	de
	push	de
	ld	a, (de)
	or	a, a
	jr	Z, 00105$
;src/game.c:116: MachineLetter tile = bag_draw(bag);
	push	bc
	ldhl	sp,	#6
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	call	_bag_draw
;src/game.c:117: rack_add_tile(rack, tile);
	ldhl	sp,	#4
	ld	e, (hl)
	inc	hl
	ld	d, (hl)
	call	_rack_add_tile
	pop	bc
	jr	00102$
00105$:
;src/game.c:119: }
	add	sp, #6
	ret
;src/game.c:121: void bag_return_tiles(Bag *bag, const MachineLetter *tiles, uint8_t count) {
;	---------------------------------
; Function bag_return_tiles
; ---------------------------------
_bag_return_tiles::
	add	sp, #-7
	ldhl	sp,	#4
	ld	a, e
	ld	(hl+), a
	ld	(hl), d
	ldhl	sp,	#2
	ld	a, c
	ld	(hl+), a
;src/game.c:122: for (uint8_t i = 0; i < count; i++) {
	ld	a, b
	ld	(hl+), a
	ld	a, (hl)
	ldhl	sp,	#0
	ld	(hl), a
	ldhl	sp,	#5
	ld	a, (hl)
	ldhl	sp,	#1
	ld	(hl), a
	ldhl	sp,	#6
	ld	(hl), #0x00
00103$:
	ldhl	sp,	#6
	ld	a, (hl)
	ldhl	sp,	#9
	sub	a, (hl)
	jr	NC, 00101$
;src/game.c:123: bag->tiles[bag->count++] = tiles[i];
	ldhl	sp,#4
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	hl, #0x0064
	add	hl, de
	ld	c, l
	ld	b, h
	ld	a, (bc)
	ld	e, a
	inc	a
	ld	(bc), a
	ld	d, #0x00
	pop	hl
	push	hl
	add	hl, de
	ld	c, l
	ld	b, h
	ldhl	sp,#2
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ldhl	sp,	#6
	ld	l, (hl)
	ld	h, #0x00
	add	hl, de
	ld	e, l
	ld	d, h
	ld	a, (de)
	ld	(bc), a
;src/game.c:122: for (uint8_t i = 0; i < count; i++) {
	ldhl	sp,	#6
	inc	(hl)
	jr	00103$
00101$:
;src/game.c:125: bag_shuffle(bag);
	ldhl	sp,	#4
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	call	_bag_shuffle
;src/game.c:126: }
	add	sp, #7
	pop	hl
	inc	sp
	jp	(hl)
;src/game.c:133: static uint8_t get_letter_mult(uint8_t bonus) {
;	---------------------------------
; Function get_letter_mult
; ---------------------------------
_get_letter_mult:
;src/game.c:134: if (bonus == BONUS_DL) return 2;
	cp	a, #0x01
	jr	NZ, 00102$
	ld	a, #0x02
	ret
00102$:
;src/game.c:135: if (bonus == BONUS_TL) return 3;
	sub	a, #0x02
;src/game.c:136: return 1;
	ld	a, #0x03
	ret	Z
	ld	a, #0x01
;src/game.c:137: }
	ret
;src/game.c:140: static uint8_t get_word_mult(uint8_t bonus) {
;	---------------------------------
; Function get_word_mult
; ---------------------------------
_get_word_mult:
;src/game.c:141: if (bonus == BONUS_DW || bonus == BONUS_CENTER) return 2;
	cp	a, #0x03
	jr	Z, 00101$
	cp	a, #0x05
	jr	NZ, 00102$
00101$:
	ld	a, #0x02
	ret
00102$:
;src/game.c:142: if (bonus == BONUS_TW) return 3;
	sub	a, #0x04
;src/game.c:143: return 1;
	ld	a, #0x03
	ret	Z
	ld	a, #0x01
;src/game.c:144: }
	ret
;src/game.c:150: Score score_move(const Board *board, const Move *move) {
;	---------------------------------
; Function score_move
; ---------------------------------
_score_move::
	add	sp, #-32
	ldhl	sp,	#24
	ld	a, e
	ld	(hl+), a
	ld	(hl), d
	ldhl	sp,	#22
	ld	a, c
	ld	(hl+), a
	ld	(hl), b
;src/game.c:151: int16_t main_word_score = 0;
	xor	a, a
	ldhl	sp,	#2
	ld	(hl+), a
	ld	(hl), a
;src/game.c:152: int16_t cross_word_total = 0;
	xor	a, a
	ldhl	sp,	#26
	ld	(hl+), a
	ld	(hl), a
;src/game.c:153: uint8_t word_multiplier = 1;
	ldhl	sp,	#4
	ld	(hl), #0x01
;src/game.c:156: uint8_t row = move->row_start;
	ldhl	sp,#22
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	hl, #0x0002
	add	hl, de
	push	hl
	ld	a, l
	ldhl	sp,	#32
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#31
	ld	(hl-), a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	a, (de)
	ldhl	sp,	#28
	ld	(hl), a
;src/game.c:157: uint8_t col = move->col_start;
	ldhl	sp,#22
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	hl, #0x0003
	add	hl, de
	push	hl
	ld	a, l
	ldhl	sp,	#32
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#31
	ld	(hl-), a
	ld	a, (hl+)
	ld	e, a
	ld	a, (hl-)
	dec	hl
	ld	d, a
	ld	a, (de)
	ld	(hl), a
;src/game.c:159: for (uint8_t i = 0; i < move->tiles_length; i++) {
	ldhl	sp,#22
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	hl, #0x0007
	add	hl, de
	push	hl
	ld	a, l
	ldhl	sp,	#7
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#6
	ld	(hl), a
	ldhl	sp,#24
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	hl, #0x00e1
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
	inc	hl
	ld	(hl-), a
	ld	a, (hl+)
	inc	hl
	ld	(hl), a
	ldhl	sp,#22
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	hl, #0x0006
	add	hl, de
	push	hl
	ld	a, l
	ldhl	sp,	#13
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#12
	ld	(hl-), a
	ld	a, (hl+)
	inc	hl
	ld	(hl-), a
	ld	a, (hl+)
	inc	hl
	ld	(hl), a
	ldhl	sp,#22
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	hl, #0x0005
	add	hl, de
	push	hl
	ld	a, l
	ldhl	sp,	#17
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#16
	ld	(hl), a
	ldhl	sp,	#30
	xor	a, a
	ld	(hl+), a
	ld	(hl), a
00113$:
	ldhl	sp,#15
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	a, (de)
	ld	c, a
	ldhl	sp,	#31
	ld	a, (hl)
	sub	a, c
	jp	NC, 00109$
;src/game.c:160: uint8_t idx = row * BOARD_DIM + col;
	ldhl	sp,	#28
	ld	a, (hl+)
	ld	c, a
	add	a, a
	add	a, a
	add	a, a
	add	a, a
	sub	a, c
	ld	c, (hl)
	add	a, c
	ldhl	sp,	#20
	ld	(hl), a
;src/game.c:161: MachineLetter tile = move->tiles[i];
	ldhl	sp,#5
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ldhl	sp,	#31
	ld	l, (hl)
	ld	h, #0x00
	add	hl, de
	ld	c, l
	ld	b, h
	ld	a, (bc)
	ldhl	sp,	#21
	ld	(hl), a
;src/game.c:167: main_word_score += tile_score;
	ldhl	sp,	#2
	ld	a, (hl)
	ldhl	sp,	#18
	ld	(hl), a
	ldhl	sp,	#3
	ld	a, (hl)
	ldhl	sp,	#19
;src/game.c:163: if (tile == PLAYED_THROUGH_MARKER) {
	ld	(hl+), a
	inc	hl
	ld	a, (hl)
	inc	a
	jr	NZ, 00104$
;src/game.c:165: MachineLetter existing = board->letters[idx];
	ldhl	sp,	#20
	ld	e, (hl)
	ld	d, #0x00
	ldhl	sp,	#24
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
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
	ldhl	sp,	#21
	ld	(hl), a
;src/game.c:166: uint8_t tile_score = IS_BLANKED(existing) ? 0 : TILE_SCORES[UNBLANKED(existing)];
	push	hl
	bit	7, (hl)
	pop	hl
	jr	Z, 00117$
	ldhl	sp,	#21
	ld	(hl), #0x00
	jr	00118$
00117$:
	ldhl	sp,	#21
	res	7, (hl)
	ld	e, (hl)
	ld	d, #0x00
	ld	hl, #_TILE_SCORES
	add	hl, de
	push	hl
	ld	a, l
	ldhl	sp,	#22
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#21
	ld	(hl-), a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	a, (de)
	ld	(hl), a
00118$:
;src/game.c:167: main_word_score += tile_score;
	ldhl	sp,	#21
	ld	a, (hl)
	ldhl	sp,	#2
	ld	(hl+), a
	xor	a, a
	ld	(hl-), a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ldhl	sp,	#18
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	add	hl, de
	push	hl
	ld	a, l
	ldhl	sp,	#22
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#21
	ld	(hl-), a
	ld	a, (hl)
	ldhl	sp,	#2
	ld	(hl), a
	ldhl	sp,	#21
	ld	a, (hl)
	ldhl	sp,	#3
	ld	(hl), a
	jp	00105$
00104$:
;src/game.c:170: tiles_played++;
	ldhl	sp,	#30
	inc	(hl)
;src/game.c:171: uint8_t tile_score = IS_BLANKED(tile) ? 0 : TILE_SCORES[UNBLANKED(tile)];
	push	hl
	ldhl	sp,	#23
	bit	7, (hl)
	pop	hl
	jr	Z, 00119$
	xor	a, a
	jr	00120$
00119$:
	ldhl	sp,	#21
	ld	l, (hl)
	res	7, l
	ld	h, #0x00
	ld	de, #_TILE_SCORES
	add	hl, de
	ld	a, (hl)
00120$:
	ldhl	sp,	#21
;src/game.c:172: uint8_t bonus = GET_BONUS(board, idx);
	ld	(hl-), a
	ld	e, (hl)
	srl	e
	push	hl
	bit	0, (hl)
	pop	hl
	jr	Z, 00121$
	ld	d, #0x00
	ldhl	sp,	#9
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	add	hl, de
	ld	c, l
	ld	b, h
	ld	a, (bc)
	swap	a
	and	a, #0x0f
	jr	00122$
00121$:
	ld	d, #0x00
	ldhl	sp,	#7
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	add	hl, de
	ld	c, l
	ld	b, h
	ld	a, (bc)
	and	a, #0x0f
00122$:
	ldhl	sp,	#17
;src/game.c:174: uint8_t letter_mult = get_letter_mult(bonus);
	ld	(hl), a
	call	_get_letter_mult
	ld	e, a
;src/game.c:175: main_word_score += tile_score * letter_mult;
	ldhl	sp,	#21
	ld	a, (hl)
	call	__muluchar
	ldhl	sp,	#20
	ld	a, c
	ld	(hl+), a
	ld	(hl), b
	ldhl	sp,#18
	ld	a, (hl+)
	ld	e, a
	ld	a, (hl+)
	ld	d, a
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	add	hl, de
	ld	c, l
	ld	a, h
	ldhl	sp,	#2
	ld	(hl), c
	inc	hl
	ld	(hl), a
;src/game.c:176: word_multiplier *= get_word_mult(bonus);
	ldhl	sp,	#17
	ld	a, (hl)
	call	_get_word_mult
	ld	e, a
	ldhl	sp,	#4
	ld	a, (hl)
;src/game.c:180: CrossSet cs = board_compute_cross_set(board, row, col,
	call	__muluchar
	ldhl	sp,	#4
	ld	(hl), c
	ldhl	sp,	#0
	ld	c, l
	ld	b, h
	ldhl	sp,#11
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	a, (de)
	push	bc
	push	af
	inc	sp
	ldhl	sp,	#32
	ld	a, (hl-)
	push	af
	inc	sp
	ld	a, (hl)
	ldhl	sp,	#28
	ld	e, (hl)
	inc	hl
	ld	d, (hl)
	call	_board_compute_cross_set
;src/game.c:184: if (cross_score >= 0) {
	pop	bc
	push	bc
	bit	7, b
	jr	NZ, 00105$
;src/game.c:186: int16_t cross_total = tile_score * letter_mult + cross_score;
	ldhl	sp,	#20
	ld	a, (hl-)
	dec	hl
	ld	(hl), a
	ldhl	sp,	#21
	ld	a, (hl-)
	dec	hl
	ld	(hl-), a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	pop	hl
	push	hl
	add	hl, de
	push	hl
	ld	a, l
	ldhl	sp,	#22
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#21
	ld	(hl), a
;src/game.c:187: cross_total *= get_word_mult(bonus);
	ldhl	sp,	#17
	ld	a, (hl)
	call	_get_word_mult
	ld	c, a
	ld	b, #0x00
	ldhl	sp,	#20
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
;src/game.c:188: cross_word_total += cross_total;
	call	__mulint
	ldhl	sp,	#26
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	add	hl, bc
	push	hl
	ld	a, l
	ldhl	sp,	#28
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#27
	ld	(hl), a
00105$:
;src/game.c:192: if (move->dir == DIR_HORIZONTAL) {
	ldhl	sp,#13
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	a, (de)
	or	a, a
	jr	NZ, 00107$
;src/game.c:193: col++;
	ldhl	sp,	#29
	inc	(hl)
	jr	00114$
00107$:
;src/game.c:195: row++;
	ldhl	sp,	#28
	inc	(hl)
00114$:
;src/game.c:159: for (uint8_t i = 0; i < move->tiles_length; i++) {
	ldhl	sp,	#31
	inc	(hl)
	jp	00113$
00109$:
;src/game.c:199: Score total = main_word_score * word_multiplier + cross_word_total;
	ldhl	sp,	#4
	ld	a, (hl-)
	dec	hl
	ld	c, a
	xor	a, a
	ld	b, a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	call	__mulint
	ldhl	sp,	#26
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	add	hl, bc
	ld	c, l
	ld	b, h
;src/game.c:202: if (tiles_played == RACK_SIZE) {
	ldhl	sp,	#30
	ld	a, (hl)
	sub	a, #0x07
	jr	NZ, 00111$
;src/game.c:203: total += 50;
	ld	hl, #0x0032
	add	hl, bc
	ld	c, l
	ld	b, h
00111$:
;src/game.c:206: return total;
;src/game.c:207: }
	add	sp, #32
	ret
;src/game.c:213: void game_init(GameState *game) {
;	---------------------------------
; Function game_init
; ---------------------------------
_game_init::
	add	sp, #-9
	ldhl	sp,	#6
	ld	a, e
	ld	(hl+), a
;src/game.c:214: board_init(&game->board);
	ld	a, d
	ld	(hl-), a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	call	_board_init
;src/game.c:215: bag_init(&game->bag);
	ldhl	sp,#6
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	hl, #0x0191
	add	hl, de
	inc	sp
	inc	sp
	ld	e, l
	ld	d, h
	push	de
	call	_bag_init
;src/game.c:216: bag_shuffle(&game->bag);
	pop	de
	push	de
	call	_bag_shuffle
;src/game.c:218: for (uint8_t p = 0; p < 2; p++) {
	ldhl	sp,#6
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	hl, #0x0153
	add	hl, de
	push	hl
	ld	a, l
	ldhl	sp,	#4
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#3
	ld	(hl), a
	ldhl	sp,	#8
	ld	(hl), #0x00
00103$:
	ldhl	sp,	#8
;src/game.c:219: rack_init(&game->players[p].rack);
	ld	a,(hl)
	cp	a,#0x02
	jr	NC, 00101$
	ld	c, a
	add	a, a
	add	a, a
	add	a, a
	add	a, a
	add	a, a
	sub	a, c
	ld	e, a
	ld	d, #0x00
	ldhl	sp,	#2
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	add	hl, de
	ld	c, l
	ld	b, h
	ldhl	sp,	#4
	ld	a, c
	ld	(hl+), a
	ld	a, b
	ld	(hl-), a
	push	bc
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	call	_rack_init
	pop	bc
;src/game.c:220: game->players[p].score = 0;
	ld	hl, #0x001c
	add	hl, bc
	xor	a, a
	ld	(hl+), a
	ld	(hl), a
;src/game.c:221: game->players[p].player_num = p;
	ld	hl, #0x001e
	add	hl, bc
	ld	c, l
	ld	b, h
	ldhl	sp,	#8
	ld	a, (hl)
	ld	(bc), a
;src/game.c:222: bag_refill_rack(&game->bag, &game->players[p].rack);
	ldhl	sp,	#4
	ld	a, (hl+)
	ld	c, a
	ld	b, (hl)
	pop	de
	push	de
	call	_bag_refill_rack
;src/game.c:218: for (uint8_t p = 0; p < 2; p++) {
	ldhl	sp,	#8
	inc	(hl)
	jr	00103$
00101$:
;src/game.c:225: game->current_player = 0;
	ldhl	sp,#6
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	hl, #0x01f6
	add	hl, de
	ld	c, l
	ld	b, h
	xor	a, a
	ld	(bc), a
;src/game.c:226: game->passes = 0;
	ldhl	sp,#6
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	hl, #0x01f7
	add	hl, de
	ld	c, l
	ld	b, h
	xor	a, a
	ld	(bc), a
;src/game.c:227: game->game_over = 0;
	ldhl	sp,#6
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	hl, #0x01f8
	add	hl, de
	ld	c, l
	ld	b, h
	xor	a, a
	ld	(bc), a
;src/game.c:228: }
	add	sp, #9
	ret
;src/game.c:234: uint8_t game_play_move(GameState *game, const Move *move) {
;	---------------------------------
; Function game_play_move
; ---------------------------------
_game_play_move::
	add	sp, #-18
	ldhl	sp,	#16
	ld	a, e
	ld	(hl+), a
	ld	(hl), d
	ldhl	sp,	#14
	ld	a, c
	ld	(hl+), a
;src/game.c:235: if (game->game_over) return 0;
	ld	a, b
	ld	(hl+), a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	hl, #0x01f8
	add	hl, de
	inc	sp
	inc	sp
	ld	e, l
	ld	d, h
	push	de
	ld	a, (de)
	ldhl	sp,	#13
	ld	(hl), a
	or	a, a
	jr	Z, 00102$
	xor	a, a
	jp	00118$
00102$:
;src/game.c:237: Player *player = &game->players[game->current_player];
	ldhl	sp,#16
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	hl, #0x0153
	add	hl, de
	push	hl
	ld	a, l
	ldhl	sp,	#4
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#3
	ld	(hl), a
	ldhl	sp,#16
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	hl, #0x01f6
	add	hl, de
	push	hl
	ld	a, l
	ldhl	sp,	#6
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#5
	ld	(hl-), a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	a, (de)
	ld	c, a
	add	a, a
	add	a, a
	add	a, a
	add	a, a
	add	a, a
	sub	a, c
	ld	e, a
	ld	d, #0x00
	ldhl	sp,	#2
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	add	hl, de
	push	hl
	ld	a, l
	ldhl	sp,	#8
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#7
	ld	(hl), a
;src/game.c:240: for (uint8_t i = 0; i < move->tiles_length; i++) {
	ldhl	sp,#14
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	hl, #0x0007
	add	hl, de
	push	hl
	ld	a, l
	ldhl	sp,	#12
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#11
	ld	(hl), a
	ldhl	sp,#14
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	hl, #0x0005
	add	hl, de
	push	hl
	ld	a, l
	ldhl	sp,	#14
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#13
	ld	(hl), a
	ld	c, #0x00
00113$:
	ldhl	sp,#12
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	a, (de)
	ld	b, a
	ld	a, c
	sub	a, b
	jr	NC, 00107$
;src/game.c:241: MachineLetter tile = move->tiles[i];
	dec	hl
	dec	hl
	dec	hl
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	l, c
	ld	h, #0x00
	add	hl, de
	ld	e, l
	ld	d, h
	ld	a, (de)
;src/game.c:242: if (tile != PLAYED_THROUGH_MARKER) {
	cp	a, #0xff
	jr	Z, 00114$
;src/game.c:244: MachineLetter rack_tile = IS_BLANKED(tile) ? BLANK_TILE : tile;
	bit	7, a
	jr	Z, 00120$
	xor	a, a
00120$:
;src/game.c:245: if (!rack_remove_tile(&player->rack, rack_tile)) {
	ldhl	sp,	#6
	ld	e, (hl)
	inc	hl
	ld	d, (hl)
	push	bc
	call	_rack_remove_tile
	pop	bc
;src/game.c:246: return 0;  /* Tile not in rack - invalid move */
	or	a,a
	jp	Z, 00118$
00114$:
;src/game.c:240: for (uint8_t i = 0; i < move->tiles_length; i++) {
	inc	c
	jr	00113$
00107$:
;src/game.c:252: board_apply_move(&game->board, move);
	ldhl	sp,	#16
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ldhl	sp,	#14
	ld	a, (hl+)
	ld	c, a
	ld	b, (hl)
	call	_board_apply_move
;src/game.c:255: player->score += move->score;
	ldhl	sp,#6
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	hl, #0x001c
	add	hl, de
	push	hl
	ld	a, l
	ldhl	sp,	#10
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#9
	ld	(hl-), a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	a, (de)
	ld	c, a
	inc	de
	ld	a, (de)
	ld	b, a
	ldhl	sp,#14
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	a, (de)
	ld	l, a
	inc	de
	ld	a, (de)
	ld	h, a
	add	hl, bc
	ld	c, l
	ld	b, h
	ldhl	sp,	#8
	ld	a, (hl+)
	ld	h, (hl)
	ld	l, a
	ld	a, c
	ld	(hl+), a
	ld	(hl), b
;src/game.c:258: bag_refill_rack(&game->bag, &player->rack);
	ldhl	sp,	#6
	ld	a, (hl)
	ldhl	sp,	#10
	ld	(hl), a
	ldhl	sp,	#7
	ld	a, (hl)
	ldhl	sp,	#11
	ld	(hl), a
	ldhl	sp,#16
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	hl, #0x0191
	add	hl, de
	push	hl
	ld	a, l
	ldhl	sp,	#14
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#13
	ld	(hl), a
	ldhl	sp,	#10
	ld	a, (hl+)
	ld	c, a
	ld	a, (hl+)
	ld	b, a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	call	_bag_refill_rack
;src/game.c:261: game->passes = 0;
	ldhl	sp,#16
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	hl, #0x01f7
	add	hl, de
	ld	c, l
	ld	b, h
	xor	a, a
	ld	(bc), a
;src/game.c:264: game->current_player ^= 1;
	ldhl	sp,#4
	ld	a, (hl+)
	ld	e, a
	ld	a, (hl-)
	ld	d, a
	ld	a, (de)
	xor	a, #0x01
	ld	e, (hl)
	inc	hl
	ld	h, (hl)
	ld	l, e
	ld	(hl), a
;src/game.c:267: if (player->rack.total == 0 && game->bag.count == 0) {
	ldhl	sp,#6
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	hl, #0x001b
	add	hl, de
	push	hl
	ld	a, l
	ldhl	sp,	#14
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#13
	ld	(hl-), a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	a, (de)
	ld	(hl), a
	or	a, a
	jp	NZ, 00110$
	ldhl	sp,#16
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	hl, #0x01f5
	add	hl, de
	ld	c, l
	ld	b, h
	ld	a, (bc)
	or	a, a
	jp	NZ, 00110$
;src/game.c:268: game->game_over = 1;
	pop	hl
	ld	(hl), #0x01
	push	hl
;src/game.c:271: Player *opponent = &game->players[game->current_player];
	ldhl	sp,#4
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	a, (de)
	ld	c, a
	add	a, a
	add	a, a
	add	a, a
	add	a, a
	add	a, a
	sub	a, c
	ld	e, a
	ld	d, #0x00
	ldhl	sp,	#2
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	add	hl, de
	push	hl
	ld	a, l
	ldhl	sp,	#13
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#12
	ld	(hl), a
;src/game.c:272: int16_t remaining = 0;
	xor	a, a
	ldhl	sp,	#6
	ld	(hl+), a
	ld	(hl), a
;src/game.c:273: for (uint8_t letter = 0; letter < ALPHABET_SIZE; letter++) {
	ldhl	sp,	#13
	ld	(hl), #0x00
00116$:
;src/game.c:274: remaining += opponent->rack.counts[letter] * TILE_SCORES[letter];
	ldhl	sp,	#6
	ld	a, (hl)
	ldhl	sp,	#2
	ld	(hl), a
	ldhl	sp,	#7
	ld	a, (hl)
	ldhl	sp,	#3
	ld	(hl), a
;src/game.c:273: for (uint8_t letter = 0; letter < ALPHABET_SIZE; letter++) {
	ldhl	sp,	#13
	ld	a, (hl)
	sub	a, #0x1b
	jr	NC, 00108$
;src/game.c:274: remaining += opponent->rack.counts[letter] * TILE_SCORES[letter];
	dec	hl
	dec	hl
	ld	a, (hl+)
	ld	e, a
	ld	a, (hl+)
	ld	d, a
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
	ld	de, #_TILE_SCORES
	ldhl	sp,	#13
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
	ld	a, (hl-)
	dec	hl
	dec	hl
	ld	d, a
	ld	a, (de)
	ld	c, a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	a, (de)
	ld	e, c
	call	__muluchar
	ldhl	sp,	#2
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	add	hl, bc
	ld	c, l
	ld	a, h
	ldhl	sp,	#6
	ld	(hl), c
	inc	hl
	ld	(hl), a
;src/game.c:273: for (uint8_t letter = 0; letter < ALPHABET_SIZE; letter++) {
	ldhl	sp,	#13
	inc	(hl)
	jr	00116$
00108$:
;src/game.c:276: player->score += remaining * 2;
	ldhl	sp,#8
	ld	a, (hl+)
	ld	e, a
	ld	a, (hl+)
	ld	d, a
	ld	a, (de)
	ld	(hl+), a
	inc	de
	ld	a, (de)
	ld	(hl), a
	ldhl	sp,	#2
	ld	a, (hl)
	ldhl	sp,	#12
	ld	(hl), a
	ldhl	sp,	#3
	ld	a, (hl)
	ldhl	sp,	#13
	ld	(hl-), a
	sla	(hl)
	inc	hl
	rl	(hl)
	dec	hl
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ldhl	sp,	#10
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	add	hl, de
	push	hl
	ld	a, l
	ldhl	sp,	#8
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#7
	ld	(hl-), a
	ld	a, (hl)
	ldhl	sp,	#12
	ld	(hl), a
	ldhl	sp,	#7
	ld	a, (hl)
	ldhl	sp,	#13
	ld	(hl), a
	ldhl	sp,	#8
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ldhl	sp,	#12
	ld	a, (hl+)
	ld	(de), a
	inc	de
	ld	a, (hl)
	ld	(de), a
00110$:
;src/game.c:279: return 1;
	ld	a, #0x01
00118$:
;src/game.c:280: }
	add	sp, #18
	ret
;src/game.c:285: void game_pass(GameState *game) {
;	---------------------------------
; Function game_pass
; ---------------------------------
_game_pass::
	add	sp, #-11
	ld	c, e
	ld	b, d
;src/game.c:286: if (game->game_over) return;
	ld	hl, #0x01f8
	add	hl, bc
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
	ld	a, (de)
	or	a, a
	jp	NZ, 00113$
;src/game.c:288: game->passes++;
	ld	hl, #0x01f7
	add	hl, bc
	ld	e, l
	ld	d, h
	ld	a, (de)
	inc	a
	ld	(de), a
;src/game.c:289: game->current_player ^= 1;
	ld	hl, #0x01f6
	add	hl, bc
	ld	a, (hl)
	xor	a, #0x01
	ld	(hl), a
;src/game.c:292: if (game->passes >= 6) {
	ld	a, (de)
	sub	a, #0x06
	jp	C, 00113$
;src/game.c:293: game->game_over = 1;
	ldhl	sp,	#9
	ld	a, (hl+)
	ld	h, (hl)
	ld	l, a
	ld	(hl), #0x01
;src/game.c:296: for (uint8_t p = 0; p < 2; p++) {
	ld	hl, #0x0153
	add	hl, bc
	ld	c, l
	ld	b, h
	ldhl	sp,	#9
	ld	(hl), #0x00
00111$:
	ldhl	sp,	#9
	ld	a, (hl)
	sub	a, #0x02
	jp	NC, 00113$
;src/game.c:297: Player *player = &game->players[p];
	ld	a, (hl)
	ld	e, a
	add	a, a
	add	a, a
	add	a, a
	add	a, a
	add	a, a
	sub	a, e
	ld	l, a
	ld	h, #0x00
	add	hl, bc
	push	hl
	ld	a, l
	ldhl	sp,	#4
	ld	(hl), a
	pop	hl
	ld	a, h
	ldhl	sp,	#3
;src/game.c:298: int16_t remaining = 0;
	ld	(hl+), a
	xor	a, a
	ld	(hl+), a
	ld	(hl), a
;src/game.c:299: for (uint8_t letter = 0; letter < ALPHABET_SIZE; letter++) {
	ldhl	sp,	#10
	ld	(hl), #0x00
00108$:
	ldhl	sp,	#10
	ld	a, (hl)
	sub	a, #0x1b
	jr	NC, 00103$
;src/game.c:300: remaining += player->rack.counts[letter] * TILE_SCORES[letter];
	ldhl	sp,#2
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ldhl	sp,	#10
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
	ld	(hl), a
	ld	de, #_TILE_SCORES
	ldhl	sp,	#10
	ld	l, (hl)
	ld	h, #0x00
	add	hl, de
	ld	e, l
	ld	d, h
	ld	a, (de)
	ldhl	sp,	#8
	ld	(hl-), a
	dec	hl
	ld	a, (hl+)
	ld	e, a
	ld	a, (hl+)
	ld	d, a
	ld	a, (de)
	push	bc
	ld	e, (hl)
	call	__muluchar
	ldhl	sp,	#9
	ld	a, c
	ld	(hl+), a
	ld	(hl), b
	pop	bc
	ldhl	sp,	#4
	ld	a, (hl+)
	ld	e, a
	ld	a, (hl+)
	inc	hl
	ld	d, a
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	add	hl, de
	ld	e, l
	ld	a, h
	ldhl	sp,	#4
	ld	(hl), e
	inc	hl
	ld	(hl), a
;src/game.c:299: for (uint8_t letter = 0; letter < ALPHABET_SIZE; letter++) {
	ldhl	sp,	#10
	inc	(hl)
	jr	00108$
00103$:
;src/game.c:302: player->score -= remaining;
	ldhl	sp,#2
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	hl, #0x001c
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
	ldhl	sp,	#0
	ld	(hl+), a
	inc	de
	ld	a, (de)
	ld	(hl), a
	pop	de
	push	de
	ldhl	sp,	#4
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	ld	a, e
	sub	a, l
	ld	e, a
	ld	a, d
	sbc	a, h
	ldhl	sp,	#3
	ld	(hl-), a
	ld	(hl), e
	ldhl	sp,	#7
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ldhl	sp,	#2
	ld	a, (hl+)
	ld	(de), a
	inc	de
	ld	a, (hl)
	ld	(de), a
;src/game.c:296: for (uint8_t p = 0; p < 2; p++) {
	ldhl	sp,	#9
	inc	(hl)
	jp	00111$
00113$:
;src/game.c:305: }
	add	sp, #11
	ret
;src/game.c:311: uint8_t game_exchange(GameState *game, const MachineLetter *tiles, uint8_t count) {
;	---------------------------------
; Function game_exchange
; ---------------------------------
_game_exchange::
	add	sp, #-10
	ldhl	sp,	#7
	ld	a, e
	ld	(hl+), a
	ld	(hl), d
	ldhl	sp,	#5
	ld	a, c
	ld	(hl+), a
;src/game.c:312: if (game->game_over) return 0;
	ld	a, b
	ld	(hl+), a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	hl, #0x01f8
	add	hl, de
	ld	c, l
	ld	b, h
	ld	a, (bc)
	or	a, a
	jr	Z, 00102$
	xor	a, a
	jp	00115$
00102$:
;src/game.c:313: if (game->bag.count < RACK_SIZE) return 0;  /* Need 7+ tiles in bag */
	ldhl	sp,#7
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	hl, #0x01f5
	add	hl, de
	ld	c, l
	ld	b, h
	ld	a, (bc)
	sub	a, #0x07
	jr	NC, 00104$
	xor	a, a
	jp	00115$
00104$:
;src/game.c:315: Player *player = &game->players[game->current_player];
	ldhl	sp,#7
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	hl, #0x0153
	add	hl, de
	ld	c, l
	ld	b, h
	ldhl	sp,#7
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	hl, #0x01f6
	add	hl, de
	inc	sp
	inc	sp
	ld	e, l
	ld	d, h
	push	de
	ld	a, (de)
	ld	e, a
	add	a, a
	add	a, a
	add	a, a
	add	a, a
	add	a, a
	sub	a, e
	add	a, c
	ld	c, a
	ld	a, #0x00
	adc	a, b
	ld	b, a
;src/game.c:318: for (uint8_t i = 0; i < count; i++) {
	ldhl	sp,	#2
	ld	(hl), #0x00
	ldhl	sp,	#9
	ld	(hl), #0x00
00113$:
;src/game.c:319: if (!rack_remove_tile(&player->rack, tiles[i])) {
	ldhl	sp,	#3
	ld	a, c
	ld	(hl+), a
	ld	(hl), b
;src/game.c:318: for (uint8_t i = 0; i < count; i++) {
	ldhl	sp,	#9
	ld	a, (hl)
	ldhl	sp,	#12
	sub	a, (hl)
	jr	NC, 00108$
;src/game.c:319: if (!rack_remove_tile(&player->rack, tiles[i])) {
	ldhl	sp,#5
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ldhl	sp,	#9
	ld	l, (hl)
	ld	h, #0x00
	add	hl, de
	ld	e, l
	ld	d, h
	ld	a, (de)
	push	bc
	ldhl	sp,	#5
	ld	e, (hl)
	inc	hl
	ld	d, (hl)
	call	_rack_remove_tile
	pop	bc
;src/game.c:321: for (uint8_t j = 0; j < i; j++) {
	or	a, a
	jr	NZ, 00114$
	ld	c, a
00110$:
	ld	a, c
	ldhl	sp,	#2
	sub	a, (hl)
	jr	NC, 00105$
;src/game.c:322: rack_add_tile(&player->rack, tiles[j]);
	ldhl	sp,#5
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	l, c
	ld	h, #0x00
	add	hl, de
	ld	e, l
	ld	d, h
	ld	a, (de)
	push	bc
	ldhl	sp,	#5
	ld	e, (hl)
	inc	hl
	ld	d, (hl)
	call	_rack_add_tile
	pop	bc
;src/game.c:321: for (uint8_t j = 0; j < i; j++) {
	inc	c
	jr	00110$
00105$:
;src/game.c:324: return 0;
	xor	a, a
	jr	00115$
00114$:
;src/game.c:318: for (uint8_t i = 0; i < count; i++) {
	ldhl	sp,	#9
	inc	(hl)
	ld	a, (hl)
	ldhl	sp,	#2
	ld	(hl), a
	jr	00113$
00108$:
;src/game.c:329: bag_refill_rack(&game->bag, &player->rack);
	ldhl	sp,#7
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	hl, #0x0191
	add	hl, de
	ld	e, l
	ld	d, h
	push	de
	ldhl	sp,	#5
	ld	a, (hl+)
	ld	c, a
	ld	b, (hl)
	call	_bag_refill_rack
	pop	de
;src/game.c:332: bag_return_tiles(&game->bag, tiles, count);
	ldhl	sp,	#12
	ld	a, (hl)
	push	af
	inc	sp
	ldhl	sp,	#6
	ld	a, (hl+)
	ld	c, a
	ld	b, (hl)
	call	_bag_return_tiles
;src/game.c:335: game->passes++;
	ldhl	sp,#7
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	hl, #0x01f7
	add	hl, de
	ld	c, l
	ld	b, h
	ld	a, (bc)
	inc	a
	ld	(bc), a
;src/game.c:336: game->current_player ^= 1;
	pop	de
	push	de
	ld	a, (de)
	xor	a, #0x01
	pop	hl
	push	hl
	ld	(hl), a
;src/game.c:338: return 1;
	ld	a, #0x01
00115$:
;src/game.c:339: }
	add	sp, #10
	pop	hl
	inc	sp
	jp	(hl)
;src/game.c:341: uint8_t game_is_over(const GameState *game) {
;	---------------------------------
; Function game_is_over
; ---------------------------------
_game_is_over::
;src/game.c:342: return game->game_over;
	ld	hl, #0x01f8
	add	hl, de
	ld	a, (hl)
;src/game.c:343: }
	ret
	.area _CODE
	.area _INITIALIZER
__xinit__rng_state:
	.dw #0x3039
	.area _CABS (ABS)
