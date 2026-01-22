;--------------------------------------------------------
; File Created by SDCC : free open source ISO C Compiler
; Version 4.5.1 #15267 (Mac OS X ppc)
;--------------------------------------------------------
	.module graphics
	
;--------------------------------------------------------
; Public variables in this module
;--------------------------------------------------------
	.globl _memset
	.globl _memcpy
	.globl _gfx_init
	.globl _gfx_draw_tile
	.globl _gfx_draw_board
	.globl _gfx_draw_cursor
	.globl _gfx_clear_cursor
	.globl _gfx_draw_rack
	.globl _gfx_draw_sidebar
	.globl _gfx_draw_number
	.globl _gfx_draw_string
	.globl _gfx_show_thinking
	.globl _gfx_clear_thinking
	.globl _gfx_update
	.globl _gfx_vsync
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
;src/graphics.c:93: static void create_tile_from_font(uint8_t *dest, const uint8_t *font_5x5,
;	---------------------------------
; Function create_tile_from_font
; ---------------------------------
_create_tile_from_font:
	add	sp, #-14
	ldhl	sp,	#8
	ld	a, e
	ld	(hl+), a
	ld	(hl), d
	ldhl	sp,	#6
	ld	a, c
	ld	(hl+), a
;src/graphics.c:96: memset(dest, 0, 16);
	ld	a, b
	ld	(hl+), a
	ld	a, (hl+)
	ld	c, a
	ld	b, (hl)
	ld	de, #0x0010
	push	de
	ld	de, #0x0000
	push	de
	push	bc
	call	_memset
	add	sp, #6
;src/graphics.c:98: for (uint8_t y = 0; y < 5; y++) {
	ldhl	sp,	#17
	ld	a, (hl)
	and	a, #0x01
	ldhl	sp,	#0
	ld	(hl+), a
	ld	(hl), #0x00
	ldhl	sp,	#17
	ld	a, (hl)
	and	a, #0x02
	ldhl	sp,	#2
	ld	(hl+), a
	ld	(hl), #0x00
	ldhl	sp,	#10
	ld	(hl), #0x00
00124$:
	ldhl	sp,	#10
	ld	a, (hl)
	sub	a, #0x05
	jp	NC, 00111$
;src/graphics.c:99: uint8_t row = font_5x5[y];
	ldhl	sp,#6
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ldhl	sp,	#10
	ld	l, (hl)
	ld	h, #0x00
	add	hl, de
	ld	c, l
	ld	b, h
	ld	a, (bc)
	ld	c, a
;src/graphics.c:100: uint8_t lo = 0, hi = 0;
	ldhl	sp,	#11
	xor	a, a
	ld	(hl+), a
	ld	(hl), a
;src/graphics.c:102: for (uint8_t x = 0; x < 5; x++) {
	ld	e, #0x00
00118$:
	ld	a, e
	sub	a, #0x05
	jr	NC, 00105$
;src/graphics.c:103: uint8_t bit = (row >> (4 - x)) & 1;
	ld	a, #0x04
	sub	a, e
	push	af
	ld	b, c
	pop	af
	inc	a
	jr	00243$
00242$:
	srl	b
00243$:
	dec	a
	jr	NZ, 00242$
	bit	0, b
	jr	Z, 00131$
;src/graphics.c:104: uint8_t color = bit ? fg_color : bg_color;
	ldhl	sp,	#16
	ld	b, (hl)
	jr	00132$
00131$:
	ldhl	sp,	#17
	ld	b, (hl)
00132$:
;src/graphics.c:107: if (color & 1) lo |= (0x80 >> x);
	bit	0, b
	jr	Z, 00102$
	ld	a, e
	push	af
	ld	d, #0x80
	ld	l, #0x00
	pop	af
	inc	a
	jr	00247$
00246$:
	sra	l
	rr	d
00247$:
	dec	a
	jr	NZ, 00246$
	ldhl	sp,	#11
	ld	a, (hl)
	or	a, d
	ld	(hl), a
00102$:
;src/graphics.c:108: if (color & 2) hi |= (0x80 >> x);
	bit	1, b
	jr	Z, 00119$
	ld	a, e
	push	af
	ld	hl, #0x0080
	pop	af
	inc	a
	jr	00250$
00249$:
	sra	h
	rr	l
00250$:
	dec	a
	jr	NZ, 00249$
	ld	b, l
	ldhl	sp,	#12
	ld	a, (hl)
	or	a, b
	ld	(hl), a
00119$:
;src/graphics.c:102: for (uint8_t x = 0; x < 5; x++) {
	inc	e
	jr	00118$
00105$:
;src/graphics.c:112: for (uint8_t x = 5; x < 8; x++) {
	ldhl	sp,	#13
	ld	(hl), #0x05
00121$:
	ldhl	sp,	#13
	ld	a, (hl)
	sub	a, #0x08
	jr	NC, 00110$
;src/graphics.c:113: if (bg_color & 1) lo |= (0x80 >> x);
	xor	a, a
	ldhl	sp,	#0
	or	a, (hl)
	jr	Z, 00107$
	ldhl	sp,	#13
	ld	a, (hl)
	push	af
	ld	bc, #0x0080
	pop	af
00251$:
	sra	b
	rr	c
	dec	a
	jr	NZ, 00251$
	ldhl	sp,	#11
	ld	a, (hl)
	or	a, c
	ld	(hl), a
00107$:
;src/graphics.c:114: if (bg_color & 2) hi |= (0x80 >> x);
	xor	a, a
	ldhl	sp,	#2
	or	a, (hl)
	jr	Z, 00122$
	ldhl	sp,	#13
	ld	a, (hl)
	push	af
	ldhl	sp,	#6
	ld	a, #0x80
	ld	(hl+), a
	xor	a, a
	ld	(hl), a
	pop	af
00253$:
	ldhl	sp,	#5
	sra	(hl)
	dec	hl
	rr	(hl)
	dec	a
	jr	NZ, 00253$
	ldhl	sp,	#4
	ld	c, (hl)
	ldhl	sp,	#12
	ld	a, (hl)
	or	a, c
	ld	(hl), a
00122$:
;src/graphics.c:112: for (uint8_t x = 5; x < 8; x++) {
	ldhl	sp,	#13
	inc	(hl)
	jr	00121$
00110$:
;src/graphics.c:117: dest[y * 2] = lo;
	ldhl	sp,	#10
	ld	a, (hl-)
	ld	c, a
	xor	a, a
	ld	b, a
	sla	c
	rl	b
	ld	a, (hl-)
	ld	l, (hl)
	ld	h, a
	add	hl, bc
	ld	e, l
	ld	d, h
	ldhl	sp,	#11
	ld	a, (hl)
	ld	(de), a
;src/graphics.c:118: dest[y * 2 + 1] = hi;
	inc	bc
	ldhl	sp,	#8
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	add	hl, bc
	ld	c, l
	ld	b, h
	ldhl	sp,	#12
;src/graphics.c:98: for (uint8_t y = 0; y < 5; y++) {
	ld	a, (hl-)
	dec	hl
	ld	(bc), a
	inc	(hl)
	jp	00124$
00111$:
;src/graphics.c:122: for (uint8_t y = 5; y < 8; y++) {
	ldhl	sp,	#0
	ld	a, (hl)
	ldhl	sp,	#13
	ld	(hl), a
	ldhl	sp,	#2
	ld	a, (hl)
	ldhl	sp,	#11
	ld	(hl+), a
	ld	(hl), #0x05
00127$:
	ldhl	sp,	#12
	ld	a, (hl)
	sub	a, #0x08
	jr	NC, 00129$
;src/graphics.c:123: uint8_t fill = 0;
	dec	hl
	dec	hl
	ld	(hl), #0x00
;src/graphics.c:124: if (bg_color & 1) fill = 0xFF;
	ldhl	sp,	#13
	ld	a, (hl)
	or	a, a
	jr	Z, 00113$
	ldhl	sp,	#10
	ld	(hl), #0xff
00113$:
;src/graphics.c:125: dest[y * 2] = fill;
	ldhl	sp,	#12
	ld	c, (hl)
	ld	b, #0x00
	sla	c
	rl	b
	ldhl	sp,	#8
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	add	hl, bc
	ld	e, l
	ld	d, h
	ldhl	sp,	#10
	ld	a, (hl)
	ld	(de), a
;src/graphics.c:126: fill = 0;
;src/graphics.c:127: if (bg_color & 2) fill = 0xFF;
	xor	a, a
	ld	(hl+), a
	ld	a, (hl)
	or	a, a
	jr	Z, 00115$
	dec	hl
	ld	(hl), #0xff
00115$:
;src/graphics.c:128: dest[y * 2 + 1] = fill;
	inc	bc
	ldhl	sp,	#8
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	add	hl, bc
	ld	c, l
	ld	b, h
	ldhl	sp,	#10
;src/graphics.c:122: for (uint8_t y = 5; y < 8; y++) {
	ld	a, (hl+)
	inc	hl
	ld	(bc), a
	inc	(hl)
	jr	00127$
00129$:
;src/graphics.c:130: }
	add	sp, #14
	pop	hl
	pop	af
	jp	(hl)
_mini_font:
	.db #0x0e	; 14
	.db #0x11	; 17
	.db #0x1f	; 31
	.db #0x11	; 17
	.db #0x11	; 17
	.db #0x1e	; 30
	.db #0x11	; 17
	.db #0x1e	; 30
	.db #0x11	; 17
	.db #0x1e	; 30
	.db #0x0f	; 15
	.db #0x10	; 16
	.db #0x10	; 16
	.db #0x10	; 16
	.db #0x0f	; 15
	.db #0x1e	; 30
	.db #0x11	; 17
	.db #0x11	; 17
	.db #0x11	; 17
	.db #0x1e	; 30
	.db #0x1f	; 31
	.db #0x10	; 16
	.db #0x1e	; 30
	.db #0x10	; 16
	.db #0x1f	; 31
	.db #0x1f	; 31
	.db #0x10	; 16
	.db #0x1e	; 30
	.db #0x10	; 16
	.db #0x10	; 16
	.db #0x0f	; 15
	.db #0x10	; 16
	.db #0x13	; 19
	.db #0x11	; 17
	.db #0x0f	; 15
	.db #0x11	; 17
	.db #0x11	; 17
	.db #0x1f	; 31
	.db #0x11	; 17
	.db #0x11	; 17
	.db #0x0e	; 14
	.db #0x04	; 4
	.db #0x04	; 4
	.db #0x04	; 4
	.db #0x0e	; 14
	.db #0x01	; 1
	.db #0x01	; 1
	.db #0x01	; 1
	.db #0x11	; 17
	.db #0x0e	; 14
	.db #0x11	; 17
	.db #0x12	; 18
	.db #0x1c	; 28
	.db #0x12	; 18
	.db #0x11	; 17
	.db #0x10	; 16
	.db #0x10	; 16
	.db #0x10	; 16
	.db #0x10	; 16
	.db #0x1f	; 31
	.db #0x11	; 17
	.db #0x1b	; 27
	.db #0x15	; 21
	.db #0x11	; 17
	.db #0x11	; 17
	.db #0x11	; 17
	.db #0x19	; 25
	.db #0x15	; 21
	.db #0x13	; 19
	.db #0x11	; 17
	.db #0x0e	; 14
	.db #0x11	; 17
	.db #0x11	; 17
	.db #0x11	; 17
	.db #0x0e	; 14
	.db #0x1e	; 30
	.db #0x11	; 17
	.db #0x1e	; 30
	.db #0x10	; 16
	.db #0x10	; 16
	.db #0x0e	; 14
	.db #0x11	; 17
	.db #0x15	; 21
	.db #0x12	; 18
	.db #0x0d	; 13
	.db #0x1e	; 30
	.db #0x11	; 17
	.db #0x1e	; 30
	.db #0x12	; 18
	.db #0x11	; 17
	.db #0x0f	; 15
	.db #0x10	; 16
	.db #0x0e	; 14
	.db #0x01	; 1
	.db #0x1e	; 30
	.db #0x1f	; 31
	.db #0x04	; 4
	.db #0x04	; 4
	.db #0x04	; 4
	.db #0x04	; 4
	.db #0x11	; 17
	.db #0x11	; 17
	.db #0x11	; 17
	.db #0x11	; 17
	.db #0x0e	; 14
	.db #0x11	; 17
	.db #0x11	; 17
	.db #0x11	; 17
	.db #0x0a	; 10
	.db #0x04	; 4
	.db #0x11	; 17
	.db #0x11	; 17
	.db #0x15	; 21
	.db #0x1b	; 27
	.db #0x11	; 17
	.db #0x11	; 17
	.db #0x0a	; 10
	.db #0x04	; 4
	.db #0x0a	; 10
	.db #0x11	; 17
	.db #0x11	; 17
	.db #0x0a	; 10
	.db #0x04	; 4
	.db #0x04	; 4
	.db #0x04	; 4
	.db #0x1f	; 31
	.db #0x02	; 2
	.db #0x04	; 4
	.db #0x08	; 8
	.db #0x1f	; 31
_digit_font:
	.db #0x0e	; 14
	.db #0x11	; 17
	.db #0x11	; 17
	.db #0x11	; 17
	.db #0x0e	; 14
	.db #0x04	; 4
	.db #0x0c	; 12
	.db #0x04	; 4
	.db #0x04	; 4
	.db #0x0e	; 14
	.db #0x0e	; 14
	.db #0x01	; 1
	.db #0x0e	; 14
	.db #0x10	; 16
	.db #0x1f	; 31
	.db #0x1e	; 30
	.db #0x01	; 1
	.db #0x0e	; 14
	.db #0x01	; 1
	.db #0x1e	; 30
	.db #0x11	; 17
	.db #0x11	; 17
	.db #0x1f	; 31
	.db #0x01	; 1
	.db #0x01	; 1
	.db #0x1f	; 31
	.db #0x10	; 16
	.db #0x1e	; 30
	.db #0x01	; 1
	.db #0x1e	; 30
	.db #0x0f	; 15
	.db #0x10	; 16
	.db #0x1e	; 30
	.db #0x11	; 17
	.db #0x0e	; 14
	.db #0x1f	; 31
	.db #0x01	; 1
	.db #0x02	; 2
	.db #0x04	; 4
	.db #0x04	; 4
	.db #0x0e	; 14
	.db #0x11	; 17
	.db #0x0e	; 14
	.db #0x11	; 17
	.db #0x0e	; 14
	.db #0x0e	; 14
	.db #0x11	; 17
	.db #0x0f	; 15
	.db #0x01	; 1
	.db #0x0e	; 14
;src/graphics.c:135: static void create_solid_tile(uint8_t *dest, uint8_t color) {
;	---------------------------------
; Function create_solid_tile
; ---------------------------------
_create_solid_tile:
	add	sp, #-3
;src/graphics.c:136: uint8_t lo = (color & 1) ? 0xFF : 0x00;
	bit	0, a
	ld	c, #0xff
	jr	NZ, 00108$
	ld	c, #0x00
00108$:
	ldhl	sp,	#0
	ld	(hl), c
;src/graphics.c:137: uint8_t hi = (color & 2) ? 0xFF : 0x00;
	bit	1, a
	ld	a, #0xff
	jr	NZ, 00110$
	xor	a, a
00110$:
	ldhl	sp,	#1
;src/graphics.c:139: for (uint8_t i = 0; i < 8; i++) {
	ld	(hl+), a
	ld	(hl), #0x00
00103$:
	ldhl	sp,	#2
	ld	a, (hl)
	sub	a, #0x08
	jr	NC, 00105$
;src/graphics.c:140: dest[i * 2] = lo;
	ld	c, (hl)
	xor	a, a
	ld	l, c
	ld	h, a
	add	hl, hl
	ld	a, e
	add	a, l
	ld	c, a
	ld	a, d
	adc	a, h
	ld	b, a
	push	hl
	ldhl	sp,	#2
	ld	a, (hl)
	pop	hl
;src/graphics.c:141: dest[i * 2 + 1] = hi;
	inc	hl
	ld	(bc), a
	add	hl, de
	ld	c, l
	ld	b, h
	ldhl	sp,	#1
;src/graphics.c:139: for (uint8_t i = 0; i < 8; i++) {
	ld	a, (hl+)
	ld	(bc), a
	inc	(hl)
	jr	00103$
00105$:
;src/graphics.c:143: }
	add	sp, #3
	ret
;src/graphics.c:148: static void create_bonus_tile(uint8_t *dest, uint8_t bonus_type) {
;	---------------------------------
; Function create_bonus_tile
; ---------------------------------
_create_bonus_tile:
	ld	c, a
;src/graphics.c:151: switch (bonus_type) {
	ld	a, #0x05
	sub	a, c
	jr	C, 00106$
	ld	b, #0x00
	ld	hl, #00117$
	add	hl, bc
	add	hl, bc
	ld	c, (hl)
	inc	hl
	ld	h, (hl)
	ld	l, c
	jp	(hl)
00117$:
	.dw	00106$
	.dw	00101$
	.dw	00102$
	.dw	00103$
	.dw	00104$
	.dw	00105$
;src/graphics.c:152: case BONUS_DL:
00101$:
;src/graphics.c:153: bg_color = COLOR_LIGHT;
;src/graphics.c:154: fg_color = COLOR_DARK;
	ld	bc, #0x102
;src/graphics.c:155: break;
	jr	00107$
;src/graphics.c:156: case BONUS_TL:
00102$:
;src/graphics.c:157: bg_color = COLOR_DARK;
;src/graphics.c:158: fg_color = COLOR_WHITE;
	ld	bc, #0x200
;src/graphics.c:159: break;
	jr	00107$
;src/graphics.c:160: case BONUS_DW:
00103$:
;src/graphics.c:161: bg_color = COLOR_LIGHT;
;src/graphics.c:162: fg_color = COLOR_BLACK;
	ld	bc, #0x103
;src/graphics.c:163: break;
	jr	00107$
;src/graphics.c:164: case BONUS_TW:
00104$:
;src/graphics.c:165: bg_color = COLOR_DARK;
;src/graphics.c:166: fg_color = COLOR_WHITE;
	ld	bc, #0x200
;src/graphics.c:167: break;
	jr	00107$
;src/graphics.c:168: case BONUS_CENTER:
00105$:
;src/graphics.c:169: bg_color = COLOR_LIGHT;
;src/graphics.c:170: fg_color = COLOR_BLACK;
	ld	bc, #0x103
;src/graphics.c:171: break;
	jr	00107$
;src/graphics.c:172: default:
00106$:
;src/graphics.c:173: bg_color = COLOR_WHITE;
;src/graphics.c:174: fg_color = COLOR_BLACK;
	ld	bc, #0x3
;src/graphics.c:175: }
00107$:
;src/graphics.c:186: create_tile_from_font(dest, star_pattern, fg_color, bg_color);
	push	bc
	ld	bc, #_create_bonus_tile_star_pattern_10001_75
	call	_create_tile_from_font
;src/graphics.c:187: }
	ret
_create_bonus_tile_star_pattern_10001_75:
	.db #0x04	; 4
	.db #0x1f	; 31
	.db #0x0e	; 14
	.db #0x1f	; 31
	.db #0x04	; 4
;src/graphics.c:192: void gfx_init(void) {
;	---------------------------------
; Function gfx_init
; ---------------------------------
_gfx_init::
	add	sp, #-19
;src/graphics.c:194: while (LY_REG < 144);
00101$:
	ldh	a, (#0xff44)
	sub	a, #0x90
	jr	C, 00101$
;src/graphics.c:197: LCDC_REG = 0;
	xor	a, a
	ldh	(#0xff40), a
;src/graphics.c:200: BGP_REG = 0xE4;   /* 11 10 01 00 = black, dark, light, white */
	ld	a, #0xe4
	ldh	(#0xff47), a
;src/graphics.c:201: OBP0_REG = 0xE4;
	ld	a, #0xe4
	ldh	(#0xff48), a
;src/graphics.c:202: OBP1_REG = 0xE4;
	ld	a, #0xe4
	ldh	(#0xff49), a
;src/graphics.c:206: for (uint8_t i = 0; i < 26; i++) {
	ldhl	sp,	#18
	ld	(hl), #0x00
00107$:
	ldhl	sp,	#18
	ld	a, (hl)
	sub	a, #0x1a
	jr	NC, 00104$
;src/graphics.c:207: create_tile_from_font(tile_buf, mini_font[i], COLOR_BLACK, COLOR_WHITE);
	ld	c, (hl)
	ld	b, #0x00
	ld	l, c
	ld	h, b
	add	hl, hl
	add	hl, hl
	add	hl, bc
	ld	bc, #_mini_font
	add	hl, bc
	inc	sp
	inc	sp
	ld	c, l
	ld	b, h
	push	bc
	ld	hl, #0x03
	push	hl
	ld	hl, #4
	add	hl, sp
	ld	e, l
	ld	d, h
	call	_create_tile_from_font
;src/graphics.c:208: memcpy(&VRAM_TILES_0[(VRAM_TILE_A + i) * 16], tile_buf, 16);
	ld	hl, #2
	add	hl, sp
	ld	c, l
	ld	b, h
	ldhl	sp,	#18
	ld	e, (hl)
	xor	a, a
	ld	l, e
	ld	h, a
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	ld	e, l
	ld	a, h
	add	a, #0x80
	ld	hl, #0x0010
	push	hl
	ld	d, a
	call	_memcpy
;src/graphics.c:206: for (uint8_t i = 0; i < 26; i++) {
	ldhl	sp,	#18
	inc	(hl)
	jr	00107$
00104$:
;src/graphics.c:212: create_solid_tile(tile_buf, COLOR_WHITE);
	xor	a, a
	ld	hl, #2
	add	hl, sp
	ld	e, l
	ld	d, h
	call	_create_solid_tile
;src/graphics.c:213: memcpy(&VRAM_TILES_0[VRAM_TILE_BLANK * 16], tile_buf, 16);
	ld	de, #0x0010
	push	de
	ld	hl, #4
	add	hl, sp
	ld	c, l
	ld	b, h
	ld	de, #0x81a0
	call	_memcpy
;src/graphics.c:216: create_bonus_tile(tile_buf, BONUS_DL);
	ld	a, #0x01
	ld	hl, #2
	add	hl, sp
	ld	e, l
	ld	d, h
	call	_create_bonus_tile
;src/graphics.c:217: memcpy(&VRAM_TILES_0[VRAM_TILE_DL * 16], tile_buf, 16);
	ld	de, #0x0010
	push	de
	ld	hl, #4
	add	hl, sp
	ld	c, l
	ld	b, h
	ld	de, #0x81b0
	call	_memcpy
;src/graphics.c:219: create_bonus_tile(tile_buf, BONUS_TL);
	ld	a, #0x02
	ld	hl, #2
	add	hl, sp
	ld	e, l
	ld	d, h
	call	_create_bonus_tile
;src/graphics.c:220: memcpy(&VRAM_TILES_0[VRAM_TILE_TL * 16], tile_buf, 16);
	ld	de, #0x0010
	push	de
	ld	hl, #4
	add	hl, sp
	ld	c, l
	ld	b, h
	ld	de, #0x81c0
	call	_memcpy
;src/graphics.c:222: create_bonus_tile(tile_buf, BONUS_DW);
	ld	a, #0x03
	ld	hl, #2
	add	hl, sp
	ld	e, l
	ld	d, h
	call	_create_bonus_tile
;src/graphics.c:223: memcpy(&VRAM_TILES_0[VRAM_TILE_DW * 16], tile_buf, 16);
	ld	de, #0x0010
	push	de
	ld	hl, #4
	add	hl, sp
	ld	c, l
	ld	b, h
	ld	de, #0x81d0
	call	_memcpy
;src/graphics.c:225: create_bonus_tile(tile_buf, BONUS_TW);
	ld	a, #0x04
	ld	hl, #2
	add	hl, sp
	ld	e, l
	ld	d, h
	call	_create_bonus_tile
;src/graphics.c:226: memcpy(&VRAM_TILES_0[VRAM_TILE_TW * 16], tile_buf, 16);
	ld	de, #0x0010
	push	de
	ld	hl, #4
	add	hl, sp
	ld	c, l
	ld	b, h
	ld	de, #0x81e0
	call	_memcpy
;src/graphics.c:228: create_bonus_tile(tile_buf, BONUS_CENTER);
	ld	a, #0x05
	ld	hl, #2
	add	hl, sp
	ld	e, l
	ld	d, h
	call	_create_bonus_tile
;src/graphics.c:229: memcpy(&VRAM_TILES_0[VRAM_TILE_CENTER * 16], tile_buf, 16);
	ld	de, #0x0010
	push	de
	ld	hl, #4
	add	hl, sp
	ld	c, l
	ld	b, h
	ld	de, #0x81f0
	call	_memcpy
;src/graphics.c:232: create_solid_tile(tile_buf, COLOR_WHITE);
	xor	a, a
	ld	hl, #2
	add	hl, sp
	ld	e, l
	ld	d, h
	call	_create_solid_tile
;src/graphics.c:233: memcpy(&VRAM_TILES_0[VRAM_TILE_EMPTY * 16], tile_buf, 16);
	ld	de, #0x0010
	push	de
	ld	hl, #4
	add	hl, sp
	ld	c, l
	ld	b, h
	ld	de, #0x8200
	call	_memcpy
;src/graphics.c:236: for (uint8_t i = 0; i < 10; i++) {
	ldhl	sp,	#18
	ld	(hl), #0x00
00110$:
	ldhl	sp,	#18
	ld	a, (hl)
	sub	a, #0x0a
	jr	NC, 00105$
;src/graphics.c:237: create_tile_from_font(tile_buf, digit_font[i], COLOR_BLACK, COLOR_WHITE);
	ld	c, (hl)
	ld	b, #0x00
	ld	l, c
	ld	h, b
	add	hl, hl
	add	hl, hl
	add	hl, bc
	ld	de, #_digit_font
	add	hl, de
	ld	c, l
	ld	b, h
	ld	hl, #0x03
	push	hl
	ld	hl, #4
	add	hl, sp
	ld	e, l
	ld	d, h
	call	_create_tile_from_font
;src/graphics.c:238: memcpy(&VRAM_TILES_0[(VRAM_TILE_0 + i) * 16], tile_buf, 16);
	ldhl	sp,	#18
	ld	c, (hl)
	ld	b, #0x00
	ld	hl, #0x0021
	add	hl, bc
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	ld	e, l
	ld	a, h
	add	a, #0x80
	ld	bc, #0x0010
	push	bc
	ld	hl, #4
	add	hl, sp
	ld	c, l
	ld	b, h
	ld	d, a
	call	_memcpy
;src/graphics.c:236: for (uint8_t i = 0; i < 10; i++) {
	ldhl	sp,	#18
	inc	(hl)
	jr	00110$
00105$:
;src/graphics.c:245: create_tile_from_font(tile_buf, cursor_pattern, COLOR_BLACK, COLOR_LIGHT);
	ld	hl, #0x103
	push	hl
	ld	bc, #_gfx_init_cursor_pattern_10002_83
	ld	hl, #4
	add	hl, sp
	ld	e, l
	ld	d, h
	call	_create_tile_from_font
;src/graphics.c:246: memcpy(&VRAM_TILES_0[VRAM_TILE_CURSOR * 16], tile_buf, 16);
	ld	de, #0x0010
	push	de
	ld	hl, #4
	add	hl, sp
	ld	c, l
	ld	b, h
	ld	de, #0x82b0
	call	_memcpy
;src/graphics.c:249: create_solid_tile(tile_buf, COLOR_WHITE);
	xor	a, a
	ld	hl, #2
	add	hl, sp
	ld	e, l
	ld	d, h
	call	_create_solid_tile
;src/graphics.c:250: memcpy(&VRAM_TILES_0[VRAM_TILE_SPACE * 16], tile_buf, 16);
	ld	de, #0x0010
	push	de
	ld	hl, #4
	add	hl, sp
	ld	c, l
	ld	b, h
	ld	de, #0x82c0
	call	_memcpy
;src/graphics.c:253: memset(VRAM_MAP_0, VRAM_TILE_SPACE, 32 * 32);
	ld	de, #0x0400
	push	de
	ld	de, #0x002c
	push	de
	ld	de, #0x9800
	push	de
	call	_memset
	add	sp, #6
;src/graphics.c:256: SCX_REG = 0;
	xor	a, a
	ldh	(#0xff43), a
;src/graphics.c:257: SCY_REG = 0;
	xor	a, a
	ldh	(#0xff42), a
;src/graphics.c:260: LCDC_REG = LCDC_ON | LCDC_BG_ON | LCDC_TILE_SEL;
	ld	a, #0x91
	ldh	(#0xff40), a
;src/graphics.c:261: }
	add	sp, #19
	ret
_gfx_init_cursor_pattern_10002_83:
	.db #0x1f	; 31
	.db #0x11	; 17
	.db #0x11	; 17
	.db #0x11	; 17
	.db #0x1f	; 31
;src/graphics.c:266: static uint8_t get_tile_index(MachineLetter letter, uint8_t bonus) {
;	---------------------------------
; Function get_tile_index
; ---------------------------------
_get_tile_index:
;src/graphics.c:267: if (letter == EMPTY_SQUARE) {
	or	a, a
	jr	NZ, 00112$
;src/graphics.c:269: switch (bonus) {
	ld	a, #0x05
	sub	a, e
	jr	C, 00106$
	ld	d, #0x00
	ld	hl, #00144$
	add	hl, de
	add	hl, de
	ld	e, (hl)
	inc	hl
	ld	h, (hl)
	ld	l, e
	jp	(hl)
00144$:
	.dw	00106$
	.dw	00101$
	.dw	00102$
	.dw	00103$
	.dw	00104$
	.dw	00105$
;src/graphics.c:270: case BONUS_DL: return VRAM_TILE_DL;
00101$:
	ld	a, #0x1b
	ret
;src/graphics.c:271: case BONUS_TL: return VRAM_TILE_TL;
00102$:
	ld	a, #0x1c
	ret
;src/graphics.c:272: case BONUS_DW: return VRAM_TILE_DW;
00103$:
	ld	a, #0x1d
	ret
;src/graphics.c:273: case BONUS_TW: return VRAM_TILE_TW;
00104$:
	ld	a, #0x1e
	ret
;src/graphics.c:274: case BONUS_CENTER: return VRAM_TILE_CENTER;
00105$:
	ld	a, #0x1f
	ret
;src/graphics.c:275: default: return VRAM_TILE_EMPTY;
00106$:
	ld	a, #0x20
	ret
;src/graphics.c:276: }
00112$:
;src/graphics.c:279: MachineLetter l = UNBLANKED(letter);
	res	7, a
;src/graphics.c:280: if (l >= ML_A && l <= ML_Z) {
	cp	a, #0x01
	jr	C, 00109$
	cp	a, #0x1b
	jr	NC, 00109$
;src/graphics.c:281: return VRAM_TILE_A + l - 1;
	dec	a
	ret
00109$:
;src/graphics.c:283: return VRAM_TILE_BLANK;
	ld	a, #0x1a
;src/graphics.c:285: }
	ret
;src/graphics.c:292: void gfx_draw_tile(uint8_t row, uint8_t col, MachineLetter letter, uint8_t bonus) {
;	---------------------------------
; Function gfx_draw_tile
; ---------------------------------
_gfx_draw_tile::
	ld	b, a
	ld	c, e
;src/graphics.c:294: while ((STAT_REG & 0x03) != 0 && (STAT_REG & 0x03) != 1);
00102$:
	ldh	a, (#0xff41)
	and	a, #0x03
	jr	Z, 00104$
	ldh	a, (#0xff41)
	and	a, #0x03
	dec	a
	jr	NZ, 00102$
00104$:
;src/graphics.c:296: uint8_t tile_idx = get_tile_index(letter, bonus);
	push	bc
	ldhl	sp,	#5
	ld	a, (hl-)
	ld	e, a
	ld	a, (hl)
	call	_get_tile_index
	ld	e, a
	pop	bc
;src/graphics.c:297: VRAM_MAP_0[row * 32 + col] = tile_idx;
	ld	l, b
	xor	a, a
	ld	h, a
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	ld	b, #0x00
	add	hl, bc
	ld	c, l
	ld	b, h
	ld	hl, #0x9800
	add	hl, bc
	ld	(hl), e
;src/graphics.c:298: }
	pop	hl
	pop	af
	jp	(hl)
;src/graphics.c:304: void gfx_draw_board(const Board *board) {
;	---------------------------------
; Function gfx_draw_board
; ---------------------------------
_gfx_draw_board::
	add	sp, #-9
	ldhl	sp,	#5
	ld	a, e
	ld	(hl+), a
;src/graphics.c:305: for (uint8_t row = 0; row < BOARD_DIM; row++) {
	ld	a, d
	ld	(hl-), a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	hl, #0x00e1
	add	hl, de
	inc	sp
	inc	sp
	push	hl
	ldhl	sp,	#0
	ld	a, (hl+)
	inc	hl
	ld	(hl-), a
	ld	a, (hl+)
	inc	hl
	ld	(hl), a
	ldhl	sp,	#7
	ld	(hl), #0x00
00107$:
	ldhl	sp,	#7
	ld	a, (hl)
	sub	a, #0x0f
	jr	NC, 00109$
;src/graphics.c:306: for (uint8_t col = 0; col < BOARD_DIM; col++) {
	inc	hl
	ld	(hl), #0x00
00104$:
	ldhl	sp,	#8
	ld	a, (hl)
	sub	a, #0x0f
	jr	NC, 00108$
;src/graphics.c:307: uint8_t idx = row * BOARD_DIM + col;
	dec	hl
	ld	a, (hl+)
	ld	c, a
	add	a, a
	add	a, a
	add	a, a
	add	a, a
	sub	a, c
	ld	c, (hl)
;src/graphics.c:308: MachineLetter letter = board->letters[idx];
	dec	hl
	dec	hl
	dec	hl
	add	a, c
	ld	c, a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	l, c
	ld	h, #0x00
	add	hl, de
	ld	e, l
	ld	d, h
	ld	a, (de)
	ld	b, a
;src/graphics.c:309: uint8_t bonus = GET_BONUS(board, idx);
	ld	a, c
	srl	a
	ldhl	sp,	#4
	ld	(hl), a
	bit	0, c
	jr	Z, 00111$
	ldhl	sp,	#4
	ld	a, (hl-)
	ld	e, a
	ld	d, #0x00
	ld	a, (hl-)
	ld	l, (hl)
	ld	h, a
	add	hl, de
	ld	e, l
	ld	d, h
	ld	a, (de)
	swap	a
	and	a, #0x0f
	jr	00112$
00111$:
	ldhl	sp,	#4
	ld	e, (hl)
	ld	d, #0x00
	pop	hl
	push	hl
	add	hl, de
	ld	e, l
	ld	d, h
	ld	a, (de)
	and	a, #0x0f
00112$:
;src/graphics.c:310: gfx_draw_tile(row, col, letter, bonus);
	push	af
	inc	sp
	push	bc
	inc	sp
	ldhl	sp,	#10
	ld	a, (hl-)
	ld	e, a
	ld	a, (hl)
	call	_gfx_draw_tile
;src/graphics.c:306: for (uint8_t col = 0; col < BOARD_DIM; col++) {
	ldhl	sp,	#8
	inc	(hl)
	jr	00104$
00108$:
;src/graphics.c:305: for (uint8_t row = 0; row < BOARD_DIM; row++) {
	ldhl	sp,	#7
	inc	(hl)
	jr	00107$
00109$:
;src/graphics.c:313: }
	add	sp, #9
	ret
;src/graphics.c:319: void gfx_draw_cursor(const CursorState *cursor) {
;	---------------------------------
; Function gfx_draw_cursor
; ---------------------------------
_gfx_draw_cursor::
;src/graphics.c:322: (void)cursor;
;src/graphics.c:323: }
	ret
;src/graphics.c:328: void gfx_clear_cursor(const CursorState *cursor) {
;	---------------------------------
; Function gfx_clear_cursor
; ---------------------------------
_gfx_clear_cursor::
;src/graphics.c:329: (void)cursor;
;src/graphics.c:330: }
	ret
;src/graphics.c:335: void gfx_draw_rack(const Rack *rack, uint8_t selected) {
;	---------------------------------
; Function gfx_draw_rack
; ---------------------------------
_gfx_draw_rack::
	add	sp, #-4
	ldhl	sp,	#1
	ld	a, e
	ld	(hl+), a
	ld	(hl), d
;src/graphics.c:341: for (uint8_t i = 0; i < RACK_SIZE; i++) {
	ld	c, #0x00
00108$:
	ld	a, c
	sub	a, #0x07
	jr	NC, 00101$
;src/graphics.c:342: VRAM_MAP_0[rack_row * 32 + rack_col + i] = VRAM_TILE_SPACE;
	ld	e, c
	ld	d, #0x00
	ld	hl, #0x0220
	add	hl, de
	ld	a, h
	add	a, #0x98
	ld	h, a
	ld	(hl), #0x2c
;src/graphics.c:341: for (uint8_t i = 0; i < RACK_SIZE; i++) {
	inc	c
	jr	00108$
00101$:
;src/graphics.c:346: uint8_t pos = 0;
;src/graphics.c:347: for (uint8_t letter = 0; letter < ALPHABET_SIZE && pos < RACK_SIZE; letter++) {
	ld	bc, #0x0
00116$:
	ld	a, b
	sub	a, #0x1b
	jr	NC, 00118$
	ld	a, c
	sub	a, #0x07
	jr	NC, 00118$
;src/graphics.c:348: for (uint8_t count = 0; count < rack->counts[letter] && pos < RACK_SIZE; count++) {
	ldhl	sp,#1
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	l, b
	ld	h, #0x00
	add	hl, de
	ld	e, l
	ld	d, h
	ldhl	sp,	#3
	ld	(hl), #0x00
00112$:
	ld	a, (de)
	ldhl	sp,	#0
	ld	(hl), a
	ldhl	sp,	#3
	ld	a, (hl)
	ldhl	sp,	#0
	sub	a, (hl)
	jr	NC, 00130$
	ld	a, c
	sub	a, #0x07
	jr	NC, 00130$
;src/graphics.c:350: if (letter == BLANK_TILE) {
	ld	a, b
	or	a, a
	jr	NZ, 00103$
;src/graphics.c:351: tile_idx = VRAM_TILE_BLANK;
	ld	(hl), #0x1a
	jr	00104$
00103$:
;src/graphics.c:353: tile_idx = VRAM_TILE_A + letter - 1;
	ld	a, b
	dec	a
	ldhl	sp,	#0
	ld	(hl), a
00104$:
;src/graphics.c:361: VRAM_MAP_0[rack_row * 32 + rack_col + pos] = tile_idx;
	ld	a, c
	ld	h, #0x00
	add	a, #0x20
	ld	l, a
	ld	a, h
	adc	a, #0x02
	add	a, #0x98
	ld	h, a
	push	hl
	ldhl	sp,	#2
	ld	a, (hl)
	pop	hl
	ld	(hl), a
;src/graphics.c:362: pos++;
	inc	c
;src/graphics.c:348: for (uint8_t count = 0; count < rack->counts[letter] && pos < RACK_SIZE; count++) {
	ldhl	sp,	#3
	inc	(hl)
	jr	00112$
00130$:
;src/graphics.c:347: for (uint8_t letter = 0; letter < ALPHABET_SIZE && pos < RACK_SIZE; letter++) {
	inc	b
	jr	00116$
00118$:
;src/graphics.c:365: }
	add	sp, #4
	ret
;src/graphics.c:371: void gfx_draw_sidebar(const GameState *game) {
;	---------------------------------
; Function gfx_draw_sidebar
; ---------------------------------
_gfx_draw_sidebar::
;src/graphics.c:373: gfx_draw_string(16, 0, "P1");
	push	de
	ld	de, #___str_0
	push	de
	ld	e, #0x00
	ld	a, #0x10
	call	_gfx_draw_string
	pop	bc
;src/graphics.c:374: gfx_draw_number(16, 1, game->players[0].score);
	ld	hl, #0x016f
	add	hl, bc
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	push	bc
	push	hl
	ld	e, #0x01
	ld	a, #0x10
	call	_gfx_draw_number
;src/graphics.c:377: gfx_draw_string(16, 3, "P2");
	ld	de, #___str_1
	push	de
	ld	e, #0x03
	ld	a, #0x10
	call	_gfx_draw_string
	pop	bc
;src/graphics.c:378: gfx_draw_number(16, 4, game->players[1].score);
	ld	hl, #0x018e
	add	hl, bc
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	push	bc
	push	hl
	ld	e, #0x04
	ld	a, #0x10
	call	_gfx_draw_number
;src/graphics.c:381: gfx_draw_string(16, 6, "BAG");
	ld	de, #___str_2
	push	de
	ld	e, #0x06
	ld	a, #0x10
	call	_gfx_draw_string
	pop	bc
;src/graphics.c:382: gfx_draw_number(16, 7, game->bag.count);
	ld	hl, #0x01f5
	add	hl, bc
	ld	e, (hl)
	xor	a, a
	push	bc
	ld	d, a
	push	de
	ld	e, #0x07
	ld	a, #0x10
	call	_gfx_draw_number
	pop	bc
;src/graphics.c:385: gfx_draw_string(16, 9, game->current_player == 0 ? ">P1" : ">P2");
	ld	hl, #0x01f6
	add	hl, bc
	ld	a, (hl)
	or	a, a
	jr	NZ, 00103$
	ld	bc, #___str_3+0
	jr	00104$
00103$:
	ld	bc, #___str_4+0
00104$:
	push	bc
	ld	e, #0x09
	ld	a, #0x10
	call	_gfx_draw_string
;src/graphics.c:386: }
	ret
___str_0:
	.ascii "P1"
	.db 0x00
___str_1:
	.ascii "P2"
	.db 0x00
___str_2:
	.ascii "BAG"
	.db 0x00
___str_3:
	.ascii ">P1"
	.db 0x00
___str_4:
	.ascii ">P2"
	.db 0x00
;src/graphics.c:391: void gfx_draw_number(uint8_t x, uint8_t y, int16_t number) {
;	---------------------------------
; Function gfx_draw_number
; ---------------------------------
_gfx_draw_number::
	add	sp, #-20
	ldhl	sp,	#18
	ld	(hl-), a
	ld	(hl), e
;src/graphics.c:393: uint8_t pos = 0;
	ldhl	sp,	#14
	ld	(hl), #0x00
;src/graphics.c:395: if (number < 0) {
	ldhl	sp,	#22
	ld	a, (hl+)
	bit	7, (hl)
	jr	Z, 00102$
;src/graphics.c:396: buf[pos++] = '-';
	ldhl	sp,	#14
	ld	(hl), #0x01
	ldhl	sp,	#0
	ld	(hl), #0x2d
;src/graphics.c:397: number = -number;
	ld	de, #0x0000
	ldhl	sp,	#22
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	ld	a, e
	sub	a, l
	ld	e, a
	ld	a, d
	sbc	a, h
	ldhl	sp,	#23
	ld	(hl-), a
	ld	(hl), e
00102$:
;src/graphics.c:403: if (number == 0) {
	ldhl	sp,	#23
	ld	a, (hl-)
	or	a, (hl)
	jr	NZ, 00119$
;src/graphics.c:404: temp[len++] = '0';
	ld	b, #0x01
	ldhl	sp,	#8
	ld	(hl), #0x30
	jr	00121$
;src/graphics.c:406: while (number > 0 && len < 6) {
00119$:
	ldhl	sp,	#19
	ld	(hl), #0x00
00104$:
	ldhl	sp,	#22
	ld	a, (hl)
	ldhl	sp,	#15
	ld	(hl), a
	ldhl	sp,	#23
	ld	a, (hl)
	ldhl	sp,	#16
	ld	(hl-), a
	xor	a, a
	sub	a, (hl)
	inc	hl
	ld	a, #0x00
	sbc	a, (hl)
	ld	a, #0x00
	ld	d, a
	bit	7, (hl)
	jr	Z, 00166$
	bit	7, d
	jr	NZ, 00167$
	cp	a, a
	jr	00167$
00166$:
	bit	7, d
	jr	Z, 00167$
	scf
00167$:
	jr	NC, 00122$
	ldhl	sp,	#19
	ld	a, (hl)
	sub	a, #0x06
	jr	NC, 00122$
;src/graphics.c:407: temp[len++] = '0' + (number % 10);
	push	hl
	ld	hl, #10
	add	hl, sp
	ld	e, l
	ld	d, h
	pop	hl
	ldhl	sp,	#19
	ld	l, (hl)
	ld	h, #0x00
	add	hl, de
	ld	e, l
	ld	d, h
	ldhl	sp,	#19
	inc	(hl)
	push	de
	ld	bc, #0x000a
	ldhl	sp,	#17
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	call	__modsint
	pop	de
	ld	a, c
	add	a, #0x30
	ld	(de), a
;src/graphics.c:408: number /= 10;
	ld	bc, #0x000a
	ldhl	sp,	#15
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	call	__divsint
	ldhl	sp,	#22
	ld	a, c
	ld	(hl+), a
	ld	(hl), b
	jr	00104$
;src/graphics.c:413: while (len > 0) {
00122$:
	ldhl	sp,	#19
	ld	b, (hl)
00121$:
	ldhl	sp,	#14
	ld	c, (hl)
00110$:
;src/graphics.c:414: buf[pos++] = temp[--len];
	ld	e, c
	ld	d, #0x00
	ld	hl, #0
	add	hl, sp
	add	hl, de
	ld	e, l
	ld	d, h
;src/graphics.c:413: while (len > 0) {
	ld	a, b
	or	a, a
	jr	Z, 00112$
;src/graphics.c:414: buf[pos++] = temp[--len];
	inc	c
	dec	b
	push	de
	ld	e, b
	ld	d, #0x00
	ld	hl, #10
	add	hl, sp
	add	hl, de
	pop	de
	ld	a, (hl)
	ld	(de), a
	jr	00110$
00112$:
;src/graphics.c:416: buf[pos] = '\0';
	xor	a, a
	ld	(de), a
;src/graphics.c:418: gfx_draw_string(x, y, buf);
	ld	hl, #0
	add	hl, sp
	push	hl
	ldhl	sp,	#19
	ld	a, (hl+)
	ld	e, a
	ld	a, (hl)
	call	_gfx_draw_string
;src/graphics.c:419: }
	add	sp, #20
	pop	hl
	pop	af
	jp	(hl)
;src/graphics.c:424: void gfx_draw_string(uint8_t x, uint8_t y, const char *str) {
;	---------------------------------
; Function gfx_draw_string
; ---------------------------------
_gfx_draw_string::
	add	sp, #-5
	ldhl	sp,	#4
	ld	(hl-), a
	ld	(hl), e
;src/graphics.c:425: while (*str && x < 32) {
	ldhl	sp,	#7
	ld	a, (hl+)
	ld	c, a
	ld	b, (hl)
00117$:
	ld	a, (bc)
	ld	e, a
	or	a, a
	jp	Z, 00120$
	ldhl	sp,	#4
	ld	a, (hl)
	sub	a, #0x20
	jp	NC, 00120$
;src/graphics.c:426: char c = *str++;
	ld	l, e
	inc	bc
;src/graphics.c:429: if (c >= 'A' && c <= 'Z') {
	ld	a, l
	xor	a, #0x80
	sub	a, #0xc1
	jr	C, 00113$
	ld	a, #0x5a
	sub	a, l
	jr	C, 00113$
;src/graphics.c:430: tile_idx = VRAM_TILE_A + (c - 'A');
	ld	a, l
	add	a, #0xbf
	ldhl	sp,	#0
	ld	(hl), a
	jr	00114$
00113$:
;src/graphics.c:431: } else if (c >= 'a' && c <= 'z') {
	ld	a, l
	xor	a, #0x80
	sub	a, #0xe1
	jr	C, 00109$
	ld	a, #0x7a
	sub	a, l
	jr	C, 00109$
;src/graphics.c:432: tile_idx = VRAM_TILE_A + (c - 'a');
	ld	a, l
	add	a, #0x9f
	ldhl	sp,	#0
	ld	(hl), a
	jr	00114$
00109$:
;src/graphics.c:433: } else if (c >= '0' && c <= '9') {
	ld	a, l
	xor	a, #0x80
	sub	a, #0xb0
	jr	C, 00105$
	ld	a, #0x39
	sub	a, l
	jr	C, 00105$
;src/graphics.c:434: tile_idx = VRAM_TILE_0 + (c - '0');
	ld	a, l
	add	a, #0xf1
	ldhl	sp,	#0
	ld	(hl), a
	jr	00114$
00105$:
;src/graphics.c:435: } else if (c == '>') {
	ld	a, l
	sub	a, #0x3e
	jr	NZ, 00102$
;src/graphics.c:436: tile_idx = VRAM_TILE_CURSOR;
	ldhl	sp,	#0
	ld	(hl), #0x2b
	jr	00114$
00102$:
;src/graphics.c:438: tile_idx = VRAM_TILE_SPACE;
	ldhl	sp,	#0
	ld	(hl), #0x2c
00114$:
;src/graphics.c:441: VRAM_MAP_0[y * 32 + x] = tile_idx;
	ldhl	sp,	#3
	ld	a, (hl-)
	dec	hl
	ld	e, a
	xor	a, a
	sla	e
	adc	a, a
	sla	e
	adc	a, a
	sla	e
	adc	a, a
	sla	e
	adc	a, a
	sla	e
	adc	a, a
	ld	(hl), e
	inc	hl
	ld	(hl+), a
	inc	hl
	ld	e, (hl)
	ld	d, #0x00
	ldhl	sp,	#1
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	add	hl, de
	ld	e, l
	ld	d, h
	ld	hl, #0x9800
	add	hl, de
	ld	e, l
	ld	d, h
	ldhl	sp,	#0
	ld	a, (hl)
	ld	(de), a
;src/graphics.c:442: x++;
	ldhl	sp,	#4
	inc	(hl)
	jp	00117$
00120$:
;src/graphics.c:444: }
	add	sp, #5
	pop	hl
	pop	af
	jp	(hl)
;src/graphics.c:449: void gfx_show_thinking(void) {
;	---------------------------------
; Function gfx_show_thinking
; ---------------------------------
_gfx_show_thinking::
;src/graphics.c:450: gfx_draw_string(16, 11, "THINK");
	ld	de, #___str_5
	push	de
	ld	e, #0x0b
	ld	a, #0x10
	call	_gfx_draw_string
;src/graphics.c:451: }
	ret
___str_5:
	.ascii "THINK"
	.db 0x00
;src/graphics.c:456: void gfx_clear_thinking(void) {
;	---------------------------------
; Function gfx_clear_thinking
; ---------------------------------
_gfx_clear_thinking::
;src/graphics.c:457: gfx_draw_string(16, 11, "     ");
	ld	de, #___str_6
	push	de
	ld	e, #0x0b
	ld	a, #0x10
	call	_gfx_draw_string
;src/graphics.c:458: }
	ret
___str_6:
	.ascii "     "
	.db 0x00
;src/graphics.c:463: void gfx_update(void) {
;	---------------------------------
; Function gfx_update
; ---------------------------------
_gfx_update::
;src/graphics.c:465: }
	ret
;src/graphics.c:470: void gfx_vsync(void) {
;	---------------------------------
; Function gfx_vsync
; ---------------------------------
_gfx_vsync::
;src/graphics.c:471: while (LY_REG >= 144);  /* Wait for VBlank to end */
00101$:
	ldh	a, (#0xff44)
	sub	a, #0x90
	jr	NC, 00101$
;src/graphics.c:472: while (LY_REG < 144);   /* Wait for VBlank to start */
00104$:
	ldh	a, (#0xff44)
	sub	a, #0x90
	jr	C, 00104$
;src/graphics.c:473: }
	ret
	.area _CODE
	.area _INITIALIZER
	.area _CABS (ABS)
