;--------------------------------------------------------
; File Created by SDCC : free open source ISO C Compiler
; Version 4.5.1 #15267 (Mac OS X ppc)
;--------------------------------------------------------
	.module input
	
;--------------------------------------------------------
; Public variables in this module
;--------------------------------------------------------
	.globl _input_released
	.globl _input_pressed
	.globl _input_state
	.globl _input_update
	.globl _input_wait_press
	.globl _input_wait_button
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
_input_state::
	.ds 1
_input_pressed::
	.ds 1
_input_released::
	.ds 1
_prev_state:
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
;src/input.c:20: static uint8_t read_joypad(void) {
;	---------------------------------
; Function read_joypad
; ---------------------------------
_read_joypad:
	dec	sp
;src/input.c:24: JOYP_REG = 0x20;  /* Select d-pad */
	ld	a, #0x20
	ldh	(#0xff00), a
;src/input.c:26: volatile uint8_t delay = JOYP_REG;
	ldh	a, (#0xff00)
	ldhl	sp,	#0
	ld	(hl), a
;src/input.c:27: delay = JOYP_REG;
	ldh	a, (#0xff00)
	ld	(hl), a
;src/input.c:28: delay = JOYP_REG;
	ldh	a, (#0xff00)
	ld	(hl), a
;src/input.c:29: delay = JOYP_REG;
	ldh	a, (#0xff00)
	ld	(hl), a
;src/input.c:30: (void)delay;
	ld	a, (hl)
;src/input.c:32: uint8_t dpad = JOYP_REG & 0x0F;
	ldh	a, (#0xff00)
	and	a, #0x0f
;src/input.c:34: result = (~dpad & 0x0F) << 4;  /* D-pad in upper nibble */
	cpl
	swap a
	and	a, #0xf0
	ld	c, a
;src/input.c:37: JOYP_REG = 0x10;  /* Select buttons */
	ld	a, #0x10
	ldh	(#0xff00), a
;src/input.c:38: delay = JOYP_REG;
	ldh	a, (#0xff00)
	ld	(hl), a
;src/input.c:39: delay = JOYP_REG;
	ldh	a, (#0xff00)
	ld	(hl), a
;src/input.c:40: delay = JOYP_REG;
	ldh	a, (#0xff00)
	ld	(hl), a
;src/input.c:41: delay = JOYP_REG;
	ldh	a, (#0xff00)
	ld	(hl), a
;src/input.c:43: uint8_t buttons = JOYP_REG & 0x0F;
	ldh	a, (#0xff00)
	and	a, #0x0f
;src/input.c:44: result |= (~buttons & 0x0F);  /* Buttons in lower nibble */
	cpl
	and	a, #0x0f
	or	a, c
;src/input.c:47: JOYP_REG = 0x30;
	ld	hl, #0xff00
	ld	(hl), #0x30
;src/input.c:49: return result;
;src/input.c:50: }
	inc	sp
	ret
;src/input.c:56: void input_update(void) {
;	---------------------------------
; Function input_update
; ---------------------------------
_input_update::
;src/input.c:57: prev_state = input_state;
	ld	a, (#_input_state)
	ld	(#_prev_state),a
;src/input.c:58: input_state = read_joypad();
	call	_read_joypad
	ld	(#_input_state),a
;src/input.c:61: input_pressed = input_state & ~prev_state;   /* Newly pressed */
	ld	a, (#_prev_state)
	cpl
	ld	hl, #_input_state
	and	a, (hl)
	ld	(#_input_pressed),a
;src/input.c:62: input_released = prev_state & ~input_state;  /* Newly released */
	ld	a, (#_input_state)
	cpl
	ld	hl, #_prev_state
	and	a, (hl)
	ld	(#_input_released),a
;src/input.c:63: }
	ret
;src/input.c:68: void input_wait_press(void) {
;	---------------------------------
; Function input_wait_press
; ---------------------------------
_input_wait_press::
;src/input.c:70: do {
00101$:
;src/input.c:71: input_update();
	call	_input_update
;src/input.c:72: } while (input_state != 0);
	ld	a, (#_input_state)
	or	a, a
	jr	NZ, 00101$
;src/input.c:75: do {
00104$:
;src/input.c:76: input_update();
	call	_input_update
;src/input.c:77: } while (input_pressed == 0);
	ld	a, (#_input_pressed)
	or	a, a
	jr	Z, 00104$
;src/input.c:78: }
	ret
;src/input.c:83: void input_wait_button(uint8_t button) {
;	---------------------------------
; Function input_wait_button
; ---------------------------------
_input_wait_button::
	ld	c, a
;src/input.c:84: do {
00101$:
;src/input.c:85: input_update();
	push	bc
	call	_input_update
	pop	bc
;src/input.c:86: } while (!(input_pressed & button));
	ld	a, (#_input_pressed)
	and	a, c
	jr	Z, 00101$
;src/input.c:87: }
	ret
	.area _CODE
	.area _INITIALIZER
__xinit__input_state:
	.db #0x00	; 0
__xinit__input_pressed:
	.db #0x00	; 0
__xinit__input_released:
	.db #0x00	; 0
__xinit__prev_state:
	.db #0x00	; 0
	.area _CABS (ABS)
