/*
 * Input handling for Game Boy Scrabble
 */

#ifndef INPUT_H
#define INPUT_H

#include <stdint.h>

/* Button bit masks (directly readable after input_update) */
#define BTN_A       0x01
#define BTN_B       0x02
#define BTN_SELECT  0x04
#define BTN_START   0x08
#define BTN_RIGHT   0x10
#define BTN_LEFT    0x20
#define BTN_UP      0x40
#define BTN_DOWN    0x80

/* Current button state (1 = pressed) */
extern uint8_t input_state;

/* Buttons that just became pressed this frame */
extern uint8_t input_pressed;

/* Buttons that just became released this frame */
extern uint8_t input_released;

/*
 * Read current input state.
 * Call once per frame before checking buttons.
 */
void input_update(void);

/*
 * Check if a button is currently held down.
 */
static inline uint8_t input_held(uint8_t button) {
    return (input_state & button) != 0;
}

/*
 * Check if a button was just pressed this frame.
 */
static inline uint8_t input_just_pressed(uint8_t button) {
    return (input_pressed & button) != 0;
}

/*
 * Check if a button was just released this frame.
 */
static inline uint8_t input_just_released(uint8_t button) {
    return (input_released & button) != 0;
}

/*
 * Wait for any button press (blocking).
 */
void input_wait_press(void);

/*
 * Wait for a specific button press (blocking).
 */
void input_wait_button(uint8_t button);

#endif /* INPUT_H */
