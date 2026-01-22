;--------------------------------------------------------
; File Created by SDCC : free open source ISO C Compiler
; Version 4.5.1 #15267 (Mac OS X ppc)
;--------------------------------------------------------
	.module dawg
	
;--------------------------------------------------------
; Public variables in this module
;--------------------------------------------------------
	.globl _dawg_current_bank
	.globl _dawg_init
	.globl _dawg_get_root
	.globl _dawg_follow_arc
	.globl _dawg_letter_accepts
	.globl _dawg_is_valid_word
	.globl _dawg_get_letter_set
	.globl _dawg_get_accepting_set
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
_dawg_current_bank::
	.ds 1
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
;src/dawg.c:15: void dawg_init(void) {
;	---------------------------------
; Function dawg_init
; ---------------------------------
_dawg_init::
;src/dawg.c:17: dawg_current_bank = DAWG_BANK_START;
	ld	hl, #_dawg_current_bank
	ld	(hl), #0x01
;src/dawg.c:18: *MBC5_BANK_LO = DAWG_BANK_START;
	ld	hl, #0x2000
	ld	(hl), #0x01
;src/dawg.c:19: }
	ret
;src/dawg.c:25: uint32_t dawg_get_root(void) {
;	---------------------------------
; Function dawg_get_root
; ---------------------------------
_dawg_get_root::
;inc/dawg.h:87: uint16_t offset = dawg_switch_bank(node_index);
	ld	a, (#_dawg_current_bank)
	dec	a
	jr	Z, 00102$
	ld	hl, #_dawg_current_bank
	ld	(hl), #0x01
	ld	hl, #0x2000
	ld	(hl), #0x01
00102$:
;src/dawg.c:26: uint32_t node0 = dawg_get_node(0);
	ld	hl, #0x4000
	ld	a, (hl+)
	ld	c, a
	ld	a, (hl+)
	inc	hl
	ld	b, a
	ld	a, (hl-)
;src/dawg.c:27: return DAWG_ARC_INDEX(node0);
	ld	a, (hl)
	and	a, #0x3f
	ld	e, a
	ld	d, #0x00
;src/dawg.c:28: }
	ret
;src/dawg.c:35: uint32_t dawg_follow_arc(uint32_t node_index, MachineLetter letter) {
;	---------------------------------
; Function dawg_follow_arc
; ---------------------------------
_dawg_follow_arc::
	add	sp, #-9
;src/dawg.c:36: if (node_index == 0) return 0;
	ld	a, d
	or	a, e
	or	a, b
	or	a, c
	jr	NZ, 00120$
	ld	bc, #0x0000
	ld	d, b
	ld	e, c
	jp	00114$
;src/dawg.c:38: uint32_t i = node_index;
00120$:
	ldhl	sp,	#5
	ld	a, c
	ld	(hl+), a
	ld	a, b
	ld	(hl+), a
	ld	a, e
	ld	(hl+), a
	ld	(hl), d
00112$:
;inc/dawg.h:87: uint16_t offset = dawg_switch_bank(node_index);
	ldhl	sp,	#5
	ld	d, h
	ld	e, l
	ldhl	sp,	#0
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
;inc/dawg.h:75: uint8_t bank = (uint8_t)(node_index >> 12) + DAWG_BANK_START;
	ldhl	sp,	#6
	ld	a, (hl+)
	ld	c, a
	ld	a, (hl+)
	ld	b, a
	ld	e, (hl)
	ld	a, #0x04
00151$:
	srl	e
	rr	b
	rr	c
	dec	a
	jr	NZ, 00151$
	ldhl	sp,	#4
	ld	(hl), c
	ld	a, (hl)
	inc	a
;inc/dawg.h:87: uint16_t offset = dawg_switch_bank(node_index);
	ld	hl, #_dawg_current_bank
	cp	a, (hl)
	jr	Z, 00109$
	ld	(#_dawg_current_bank),a
	ld	(#0x2000),a
00109$:
	ldhl	sp,	#0
	ld	a, (hl+)
	ld	c, a
	ld	a, (hl)
	ld	l, c
	and	a, #0x0f
	ld	h, a
;src/dawg.c:40: uint32_t node = dawg_get_node(i);
	add	hl, hl
	add	hl, hl
	ld	a, h
	add	a, #0x40
	ld	c, a
	ld	e, l
	ld	d, c
	ld	a, (de)
	ldhl	sp,	#1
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
;src/dawg.c:41: if (DAWG_LETTER(node) == letter) {
	ld	c, (hl)
	ldhl	sp,	#11
	ld	a, (hl)
	sub	a, c
	jr	NZ, 00104$
;src/dawg.c:42: return DAWG_ARC_INDEX(node);
	ldhl	sp,	#1
	ld	a, (hl)
	ldhl	sp,	#5
	ld	(hl), a
	ldhl	sp,	#2
	ld	a, (hl)
	ldhl	sp,	#6
	ld	(hl), a
	ldhl	sp,	#3
	ld	a, (hl)
	and	a, #0x3f
	ldhl	sp,	#7
	ld	(hl+), a
	ld	(hl), #0x00
	ldhl	sp,	#5
	ld	c, (hl)
	inc	hl
	ld	b, (hl)
	inc	hl
	ld	e, (hl)
	ld	d, #0x00
	jr	00114$
00104$:
;src/dawg.c:44: if (DAWG_IS_END(node)) {
	push	hl
	ldhl	sp,	#5
	bit	6, (hl)
	pop	hl
	jr	Z, 00106$
;src/dawg.c:45: return 0;
	ld	bc, #0x0000
	ld	d, b
	ld	e, c
	jr	00114$
00106$:
;src/dawg.c:47: i++;
	ldhl	sp,	#5
	inc	(hl)
	jp	NZ, 00112$
	inc	hl
	inc	(hl)
	jp	NZ, 00112$
	inc	hl
	inc	(hl)
	jp	NZ, 00112$
	inc	hl
	inc	(hl)
	jp	00112$
00114$:
;src/dawg.c:49: }
	add	sp, #9
	pop	hl
	inc	sp
	jp	(hl)
;src/dawg.c:55: uint8_t dawg_letter_accepts(uint32_t node_index, MachineLetter letter) {
;	---------------------------------
; Function dawg_letter_accepts
; ---------------------------------
_dawg_letter_accepts::
	add	sp, #-17
	ldhl	sp,	#9
	ld	a, c
	ld	(hl+), a
	ld	a, b
	ld	(hl+), a
	ld	a, e
;src/dawg.c:56: if (node_index == 0) return 0;
	ld	(hl+), a
	ld	(hl), d
	dec	hl
	dec	hl
	or	a, d
	or	a, (hl)
	dec	hl
	or	a, (hl)
	jr	NZ, 00123$
	xor	a, a
	jp	00114$
;src/dawg.c:58: uint32_t i = node_index;
00123$:
	ldhl	sp,	#9
	ld	d, h
	ld	e, l
	ldhl	sp,	#13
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
00112$:
;inc/dawg.h:87: uint16_t offset = dawg_switch_bank(node_index);
	ldhl	sp,	#13
	ld	d, h
	ld	e, l
	ldhl	sp,	#0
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
;inc/dawg.h:75: uint8_t bank = (uint8_t)(node_index >> 12) + DAWG_BANK_START;
	ldhl	sp,	#14
	ld	a, (hl)
	ldhl	sp,	#5
	ld	(hl), a
	ldhl	sp,	#15
	ld	a, (hl)
	ldhl	sp,	#6
	ld	(hl), a
	ldhl	sp,	#16
	ld	a, (hl)
	ldhl	sp,	#7
	ld	(hl+), a
	ld	(hl), #0x00
	ld	a, #0x04
00160$:
	ldhl	sp,	#7
	srl	(hl)
	dec	hl
	rr	(hl)
	dec	hl
	rr	(hl)
	dec	a
	jr	NZ, 00160$
	ld	a, (hl)
	inc	a
;inc/dawg.h:87: uint16_t offset = dawg_switch_bank(node_index);
	ld	hl, #_dawg_current_bank
	cp	a, (hl)
	jr	Z, 00109$
	ld	(#_dawg_current_bank),a
	ld	(#0x2000),a
00109$:
	ldhl	sp,	#0
	ld	a, (hl)
	ldhl	sp,	#5
	ld	(hl), a
	ldhl	sp,	#1
	ld	a, (hl)
	ldhl	sp,	#6
	ld	(hl-), a
	ld	a, (hl+)
	inc	hl
	ld	(hl-), a
	ld	a, (hl+)
	inc	hl
	and	a, #0x0f
;src/dawg.c:60: uint32_t node = dawg_get_node(i);
	ld	(hl-), a
	ld	a, (hl-)
	dec	hl
	ld	(hl), a
	ldhl	sp,	#8
	ld	a, (hl-)
	dec	hl
	ld	(hl), a
	ld	a, #0x02
00163$:
	ldhl	sp,	#5
	sla	(hl)
	inc	hl
	rl	(hl)
	dec	a
	jr	NZ, 00163$
	dec	hl
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ld	hl, #0x4000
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
	ldhl	sp,	#5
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
;src/dawg.c:61: if (DAWG_LETTER(node) == letter) {
	ld	c, (hl)
	ldhl	sp,	#19
	ld	a, (hl)
	sub	a, c
	jr	NZ, 00104$
;src/dawg.c:62: return DAWG_ACCEPTS(node) ? 1 : 0;
	push	hl
	ldhl	sp,	#9
	bit	7, (hl)
	pop	hl
	jr	Z, 00116$
	ldhl	sp,	#16
	ld	(hl), #0x01
	jr	00117$
00116$:
	ldhl	sp,	#16
	ld	(hl), #0x00
00117$:
	ldhl	sp,	#16
	ld	a, (hl)
	jr	00114$
00104$:
;src/dawg.c:64: if (DAWG_IS_END(node)) {
	push	hl
	ldhl	sp,	#9
	bit	6, (hl)
	pop	hl
	jr	Z, 00106$
;src/dawg.c:65: return 0;
	xor	a, a
	jr	00114$
00106$:
;src/dawg.c:67: i++;
	ldhl	sp,	#13
	inc	(hl)
	jp	NZ, 00112$
	inc	hl
	inc	(hl)
	jp	NZ, 00112$
	inc	hl
	inc	(hl)
	jp	NZ, 00112$
	inc	hl
	inc	(hl)
	jp	00112$
00114$:
;src/dawg.c:69: }
	add	sp, #17
	pop	hl
	inc	sp
	jp	(hl)
;src/dawg.c:75: uint8_t dawg_is_valid_word(const MachineLetter *letters, uint8_t count) {
;	---------------------------------
; Function dawg_is_valid_word
; ---------------------------------
_dawg_is_valid_word::
	add	sp, #-12
	ldhl	sp,	#9
	ld	(hl), e
	inc	hl
	ld	(hl), d
	dec	hl
	dec	hl
;src/dawg.c:76: if (count == 0) return 0;
	ld	(hl), a
	or	a,a
	jp	Z, 00109$
;src/dawg.c:78: uint32_t node = dawg_get_root();
	call	_dawg_get_root
	ldhl	sp,	#2
	ld	a, c
	ld	(hl+), a
	ld	a, b
	ld	(hl+), a
	ld	a, e
	ld	(hl+), a
	ld	(hl), d
;src/dawg.c:81: for (uint8_t i = 0; i < count - 1; i++) {
	ldhl	sp,	#11
	ld	(hl), #0x00
00107$:
	ldhl	sp,	#8
	ld	a, (hl-)
	ld	c, a
	ld	b, #0x00
	ld	de, #0x0001
	ld	a, c
	sub	a, e
	ld	e, a
	ld	a, b
	sbc	a, d
	ld	(hl-), a
	ld	(hl), e
	ldhl	sp,	#11
	ld	c, (hl)
	ld	b, #0x00
	ldhl	sp,	#6
	ld	a, c
	sub	a, (hl)
	inc	hl
	ld	a, b
	sbc	a, (hl)
	ld	a, b
	ld	d, a
	bit	7, (hl)
	jr	Z, 00139$
	bit	7, d
	jr	NZ, 00140$
	cp	a, a
	jr	00140$
00139$:
	bit	7, d
	jr	Z, 00140$
	scf
00140$:
	jr	NC, 00105$
;src/dawg.c:82: node = dawg_follow_arc(node, letters[i]);
	ldhl	sp,#9
	ld	a, (hl+)
	ld	e, a
	ld	a, (hl+)
	ld	d, a
	ld	l, (hl)
	ld	h, #0x00
	add	hl, de
	ld	c, l
	ld	b, h
	ld	a, (bc)
	push	af
	inc	sp
	ldhl	sp,	#3
	ld	a, (hl+)
	ld	c, a
	ld	a, (hl+)
	ld	b, a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	call	_dawg_follow_arc
	ldhl	sp,	#2
	ld	a, c
	ld	(hl+), a
	ld	a, b
	ld	(hl+), a
	ld	a, e
	ld	(hl+), a
	ld	(hl), d
;src/dawg.c:83: if (node == 0) return 0;
	ldhl	sp,	#5
	ld	a, (hl-)
	or	a, (hl)
	dec	hl
	or	a, (hl)
	dec	hl
	or	a,(hl)
	jr	Z, 00109$
;src/dawg.c:81: for (uint8_t i = 0; i < count - 1; i++) {
	ldhl	sp,	#11
	inc	(hl)
	jr	00107$
00105$:
;src/dawg.c:87: return dawg_letter_accepts(node, letters[count - 1]);
	ldhl	sp,#9
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	ldhl	sp,	#6
	ld	a,	(hl+)
	ld	h, (hl)
	ld	l, a
	add	hl, de
	inc	sp
	inc	sp
	ld	e, l
	ld	d, h
	push	de
	ld	a, (de)
	ldhl	sp,	#11
	ld	(hl), a
	push	af
	inc	sp
	ldhl	sp,	#3
	ld	a, (hl+)
	ld	c, a
	ld	a, (hl+)
	ld	b, a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
	call	_dawg_letter_accepts
	ldhl	sp,#11
	ld	(hl), a
00109$:
;src/dawg.c:88: }
	add	sp, #12
	ret
;src/dawg.c:94: CrossSet dawg_get_letter_set(uint32_t node_index) {
;	---------------------------------
; Function dawg_get_letter_set
; ---------------------------------
_dawg_get_letter_set::
	add	sp, #-12
;src/dawg.c:95: if (node_index == 0) return 0;
	ld	a, d
	or	a, e
	or	a, b
	or	a, c
	jr	NZ, 00102$
	ld	bc, #0x0000
	ld	d, b
	ld	e, c
	jp	00115$
00102$:
;src/dawg.c:97: CrossSet letter_set = 0;
	xor	a, a
	ldhl	sp,	#4
	ld	(hl+), a
	ld	(hl+), a
	ld	(hl+), a
;src/dawg.c:110: return letter_set;
	ld	(hl+), a
	ld	a, c
	ld	(hl+), a
	ld	a, b
	ld	(hl+), a
	ld	a, e
	ld	(hl+), a
	ld	(hl), d
00113$:
;inc/dawg.h:87: uint16_t offset = dawg_switch_bank(node_index);
	ldhl	sp,	#8
	ld	d, h
	ld	e, l
	ldhl	sp,	#0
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
;inc/dawg.h:75: uint8_t bank = (uint8_t)(node_index >> 12) + DAWG_BANK_START;
	ldhl	sp,	#9
	ld	a, (hl+)
	ld	c, a
	ld	a, (hl+)
	ld	b, a
	ld	e, (hl)
	ld	a, #0x04
00160$:
	srl	e
	rr	b
	rr	c
	dec	a
	jr	NZ, 00160$
	ld	a, c
	inc	a
;inc/dawg.h:87: uint16_t offset = dawg_switch_bank(node_index);
	ld	hl, #_dawg_current_bank
	cp	a, (hl)
	jr	Z, 00110$
	ld	(#_dawg_current_bank),a
	ld	(#0x2000),a
00110$:
	pop	bc
	push	bc
	ld	l, c
	ld	a, b
	and	a, #0x0f
	ld	h, a
;src/dawg.c:101: uint32_t node = dawg_get_node(i);
	add	hl, hl
	add	hl, hl
	ld	a, h
	add	a, #0x40
	ld	c, a
	ld	e, l
	ld	d, c
	ld	a, (de)
	ldhl	sp,	#0
	ld	(hl+), a
	inc	de
	ld	a, (de)
	ld	(hl+), a
	inc	de
	ld	a, (de)
	ld	(hl+), a
	inc	de
	ld	a, (de)
	ld	(hl-), a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
;src/dawg.c:102: MachineLetter letter = DAWG_LETTER(node);
	ld	a, (hl)
;src/dawg.c:103: if (letter >= ML_A && letter <= ML_Z) {
	cp	a, #0x01
	jr	C, 00104$
	cp	a, #0x1b
	jr	NC, 00104$
;src/dawg.c:104: letter_set |= (1UL << letter);
	push	af
	ldhl	sp,	#2
	ld	a, #0x01
	ld	(hl+), a
	xor	a, a
	ld	(hl+), a
	ld	(hl+), a
	ld	(hl), a
	pop	af
00163$:
	ldhl	sp,	#0
	sla	(hl)
	inc	hl
	rl	(hl)
	inc	hl
	rl	(hl)
	inc	hl
	rl	(hl)
	dec	a
	jr	NZ,00163$
	ldhl	sp,	#4
	ld	a, (hl)
	ldhl	sp,	#0
	or	a, (hl)
	ldhl	sp,	#4
	ld	(hl+), a
	ld	a, (hl)
	ldhl	sp,	#1
	or	a, (hl)
	ldhl	sp,	#5
	ld	(hl+), a
	ld	a, (hl)
	ldhl	sp,	#2
	or	a, (hl)
	ldhl	sp,	#6
	ld	(hl+), a
	ld	a, (hl)
	ldhl	sp,	#3
	or	a, (hl)
	ldhl	sp,	#7
	ld	(hl), a
00104$:
;src/dawg.c:106: if (DAWG_IS_END(node)) break;
	bit	6, e
	jr	NZ, 00108$
;src/dawg.c:107: i++;
	ldhl	sp,	#8
	inc	(hl)
	jp	NZ, 00113$
	inc	hl
	inc	(hl)
	jp	NZ, 00113$
	inc	hl
	inc	(hl)
	jp	NZ, 00113$
	inc	hl
	inc	(hl)
	jp	00113$
00108$:
;src/dawg.c:110: return letter_set;
	ldhl	sp,	#4
	ld	a, (hl+)
	ld	c, a
	ld	a, (hl+)
	ld	b, a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
00115$:
;src/dawg.c:111: }
	add	sp, #12
	ret
;src/dawg.c:117: CrossSet dawg_get_accepting_set(uint32_t node_index) {
;	---------------------------------
; Function dawg_get_accepting_set
; ---------------------------------
_dawg_get_accepting_set::
	add	sp, #-16
;src/dawg.c:118: if (node_index == 0) return 0;
	ld	a, d
	or	a, e
	or	a, b
	or	a, c
	jr	NZ, 00102$
	ld	bc, #0x0000
	ld	d, b
	ld	e, c
	jp	00116$
00102$:
;src/dawg.c:120: CrossSet accept_set = 0;
	xor	a, a
	ldhl	sp,	#8
	ld	(hl+), a
	ld	(hl+), a
	ld	(hl+), a
;src/dawg.c:133: return accept_set;
	ld	(hl+), a
	ld	a, c
	ld	(hl+), a
	ld	a, b
	ld	(hl+), a
	ld	a, e
	ld	(hl+), a
	ld	(hl), d
00114$:
;inc/dawg.h:87: uint16_t offset = dawg_switch_bank(node_index);
	ldhl	sp,	#12
	ld	d, h
	ld	e, l
	ldhl	sp,	#4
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
;inc/dawg.h:75: uint8_t bank = (uint8_t)(node_index >> 12) + DAWG_BANK_START;
	ldhl	sp,	#13
	ld	a, (hl+)
	ld	c, a
	ld	a, (hl+)
	ld	b, a
	ld	e, (hl)
	ld	a, #0x04
00168$:
	srl	e
	rr	b
	rr	c
	dec	a
	jr	NZ, 00168$
	ld	a, c
	inc	a
;inc/dawg.h:87: uint16_t offset = dawg_switch_bank(node_index);
	ld	hl, #_dawg_current_bank
	cp	a, (hl)
	jr	Z, 00111$
	ld	(#_dawg_current_bank),a
	ld	(#0x2000),a
00111$:
	ldhl	sp,	#4
	ld	a, (hl+)
	ld	c, a
	ld	a, (hl)
	and	a, #0x0f
;src/dawg.c:124: uint32_t node = dawg_get_node(i);
	ld	l, c
	ld	h, a
	add	hl, hl
	add	hl, hl
	ld	bc, #0x4000
	add	hl, bc
	ld	e, l
	ld	d, h
	ld	a, (de)
	ldhl	sp,	#0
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
	ldhl	sp,	#0
	ld	d, h
	ld	e, l
	ldhl	sp,	#4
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
;src/dawg.c:125: MachineLetter letter = DAWG_LETTER(node);
	ldhl	sp,	#3
	ld	l, (hl)
;src/dawg.c:126: if (letter >= ML_A && letter <= ML_Z && DAWG_ACCEPTS(node)) {
	ld	a, l
	sub	a, #0x01
	jr	C, 00104$
	ld	a, #0x1a
	sub	a, l
	jr	C, 00104$
	push	hl
	ldhl	sp,	#4
	bit	7, (hl)
	pop	hl
	jr	Z, 00104$
;src/dawg.c:127: accept_set |= (1UL << letter);
	ld	bc, #0x0001
	ld	de, #0x0000
00172$:
	sla	c
	rl	b
	rl	e
	rl	d
	dec	l
	jr	NZ,00172$
	ldhl	sp,	#8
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
00104$:
;src/dawg.c:129: if (DAWG_IS_END(node)) break;
	push	hl
	ldhl	sp,	#8
	bit	6, (hl)
	pop	hl
	jr	NZ, 00109$
;src/dawg.c:130: i++;
	ldhl	sp,	#12
	inc	(hl)
	jp	NZ, 00114$
	inc	hl
	inc	(hl)
	jp	NZ, 00114$
	inc	hl
	inc	(hl)
	jp	NZ, 00114$
	inc	hl
	inc	(hl)
	jp	00114$
00109$:
;src/dawg.c:133: return accept_set;
	ldhl	sp,	#8
	ld	a, (hl+)
	ld	c, a
	ld	a, (hl+)
	ld	b, a
	ld	a, (hl+)
	ld	e, a
	ld	d, (hl)
00116$:
;src/dawg.c:134: }
	add	sp, #16
	ret
	.area _CODE
	.area _INITIALIZER
__xinit__dawg_current_bank:
	.db #0x00	; 0
	.area _CABS (ABS)
