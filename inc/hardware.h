/*
 * Game Boy hardware definitions
 * Low-level hardware access for Scrabble
 */

#ifndef HARDWARE_H
#define HARDWARE_H

#include <stdint.h>

/* =========================================
 * Memory Map
 * =========================================
 * $0000-$3FFF: ROM Bank 0 (16KB, fixed)
 * $4000-$7FFF: ROM Bank 1-N (16KB, switchable)
 * $8000-$9FFF: VRAM (8KB)
 * $A000-$BFFF: External RAM (8KB, if present)
 * $C000-$DFFF: Work RAM (8KB)
 * $E000-$FDFF: Echo RAM (mirror of $C000-$DDFF)
 * $FE00-$FE9F: OAM (sprite attribute table)
 * $FF00-$FF7F: I/O registers
 * $FF80-$FFFE: High RAM (127 bytes)
 * $FFFF: Interrupt Enable register
 */

/* =========================================
 * LCD Registers
 * ========================================= */
#define LCDC_REG    (*(volatile uint8_t *)0xFF40)  /* LCD Control */
#define STAT_REG    (*(volatile uint8_t *)0xFF41)  /* LCD Status */
#define SCY_REG     (*(volatile uint8_t *)0xFF42)  /* Scroll Y */
#define SCX_REG     (*(volatile uint8_t *)0xFF43)  /* Scroll X */
#define LY_REG      (*(volatile uint8_t *)0xFF44)  /* LCD Y coordinate */
#define LYC_REG     (*(volatile uint8_t *)0xFF45)  /* LY Compare */
#define BGP_REG     (*(volatile uint8_t *)0xFF47)  /* BG Palette */
#define OBP0_REG    (*(volatile uint8_t *)0xFF48)  /* Object Palette 0 */
#define OBP1_REG    (*(volatile uint8_t *)0xFF49)  /* Object Palette 1 */
#define WY_REG      (*(volatile uint8_t *)0xFF4A)  /* Window Y */
#define WX_REG      (*(volatile uint8_t *)0xFF4B)  /* Window X */

/* LCDC bits */
#define LCDC_ON         0x80  /* LCD enable */
#define LCDC_WIN_MAP    0x40  /* Window tile map select (0=$9800, 1=$9C00) */
#define LCDC_WIN_ON     0x20  /* Window enable */
#define LCDC_TILE_SEL   0x10  /* BG/Window tile data select (0=$8800, 1=$8000) */
#define LCDC_BG_MAP     0x08  /* BG tile map select (0=$9800, 1=$9C00) */
#define LCDC_OBJ_SIZE   0x04  /* OBJ size (0=8x8, 1=8x16) */
#define LCDC_OBJ_ON     0x02  /* OBJ enable */
#define LCDC_BG_ON      0x01  /* BG enable */

/* =========================================
 * Input
 * ========================================= */
#define JOYP_REG    (*(volatile uint8_t *)0xFF00)

/* JOYP bits - directly readable button states (active LOW)
 * Note: These are the RAW hardware bits, not the processed values.
 * Use the defines in input.h for application code. */
#define JOYP_START   0x08
#define JOYP_SELECT  0x04
#define JOYP_B       0x02
#define JOYP_A       0x01
#define JOYP_DOWN    0x08
#define JOYP_UP      0x04
#define JOYP_LEFT    0x02
#define JOYP_RIGHT   0x01

/* JOYP selection bits (active LOW) */
#define JOYP_SEL_BUTTONS    0x20
#define JOYP_SEL_DPAD       0x10

/* =========================================
 * Timer
 * ========================================= */
#define DIV_REG     (*(volatile uint8_t *)0xFF04)  /* Divider register */
#define TIMA_REG    (*(volatile uint8_t *)0xFF05)  /* Timer counter */
#define TMA_REG     (*(volatile uint8_t *)0xFF06)  /* Timer modulo */
#define TAC_REG     (*(volatile uint8_t *)0xFF07)  /* Timer control */

/* =========================================
 * Interrupts
 * ========================================= */
#define IF_REG      (*(volatile uint8_t *)0xFF0F)  /* Interrupt flags */
#define IE_REG      (*(volatile uint8_t *)0xFFFF)  /* Interrupt enable */

/* Interrupt bits */
#define INT_VBLANK  0x01
#define INT_STAT    0x02
#define INT_TIMER   0x04
#define INT_SERIAL  0x08
#define INT_JOYPAD  0x10

/* =========================================
 * DMA
 * ========================================= */
#define DMA_REG     (*(volatile uint8_t *)0xFF46)  /* OAM DMA transfer */

/* =========================================
 * VRAM addresses
 * ========================================= */
#define VRAM_TILES_0    ((uint8_t *)0x8000)  /* Tile data block 0 */
#define VRAM_TILES_1    ((uint8_t *)0x8800)  /* Tile data block 1 */
#define VRAM_TILES_2    ((uint8_t *)0x9000)  /* Tile data block 2 */
#define VRAM_MAP_0      ((uint8_t *)0x9800)  /* BG tile map 0 */
#define VRAM_MAP_1      ((uint8_t *)0x9C00)  /* BG tile map 1 */

#define OAM_RAM         ((uint8_t *)0xFE00)  /* OAM (40 sprites * 4 bytes) */

/* =========================================
 * MBC5 Registers
 * ========================================= */
#define MBC5_RAM_EN     ((volatile uint8_t *)0x0000)  /* RAM enable ($0A to enable) */
#define MBC5_BANK_LO    ((volatile uint8_t *)0x2000)  /* ROM bank low 8 bits */
#define MBC5_BANK_HI    ((volatile uint8_t *)0x3000)  /* ROM bank bit 8 */
#define MBC5_RAM_BANK   ((volatile uint8_t *)0x4000)  /* RAM bank (0-15) */

/* =========================================
 * Utility macros
 * ========================================= */

/* Wait for VBlank */
#define WAIT_VBLANK() while (!(LY_REG >= 144))

/* Disable/enable LCD (only do during VBlank!) */
#define LCD_OFF() LCDC_REG &= ~LCDC_ON
#define LCD_ON()  LCDC_REG |= LCDC_ON

/* Disable/enable interrupts */
#define DI() __asm__("di")
#define EI() __asm__("ei")

#endif /* HARDWARE_H */
