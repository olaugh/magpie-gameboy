/*
 * Input handling for Game Boy Scrabble
 */

#include "input.h"
#include "hardware.h"

/* Global input state */
uint8_t input_state = 0;
uint8_t input_pressed = 0;
uint8_t input_released = 0;

/* Previous frame's state for edge detection */
static uint8_t prev_state = 0;

/*
 * Read the joypad state.
 * GB joypad is read in two halves: d-pad and buttons.
 */
static uint8_t read_joypad(void) {
    uint8_t result = 0;

    /* Read d-pad (select bit 4) */
    JOYP_REG = 0x20;  /* Select d-pad */
    /* Short delay for register to settle (required on real hardware) */
    volatile uint8_t delay = JOYP_REG;
    delay = JOYP_REG;
    delay = JOYP_REG;
    delay = JOYP_REG;
    (void)delay;

    uint8_t dpad = JOYP_REG & 0x0F;
    /* Bits are active LOW, so invert */
    result = (~dpad & 0x0F) << 4;  /* D-pad in upper nibble */

    /* Read buttons (select bit 5) */
    JOYP_REG = 0x10;  /* Select buttons */
    delay = JOYP_REG;
    delay = JOYP_REG;
    delay = JOYP_REG;
    delay = JOYP_REG;

    uint8_t buttons = JOYP_REG & 0x0F;
    result |= (~buttons & 0x0F);  /* Buttons in lower nibble */

    /* Reset joypad register */
    JOYP_REG = 0x30;

    return result;
}

/*
 * Update input state.
 * Call once per frame.
 */
void input_update(void) {
    prev_state = input_state;
    input_state = read_joypad();

    /* Edge detection */
    input_pressed = input_state & ~prev_state;   /* Newly pressed */
    input_released = prev_state & ~input_state;  /* Newly released */
}

/*
 * Wait for any button press.
 */
void input_wait_press(void) {
    /* Wait for all buttons to be released first */
    do {
        input_update();
    } while (input_state != 0);

    /* Wait for a button press */
    do {
        input_update();
    } while (input_pressed == 0);
}

/*
 * Wait for a specific button.
 */
void input_wait_button(uint8_t button) {
    do {
        input_update();
    } while (!(input_pressed & button));
}
