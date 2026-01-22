/**
 * Prime Sieve ROM for gbtest
 *
 * Computes the first 100 prime numbers using the Sieve of Eratosthenes
 * and stores them in work RAM for verification by the test harness.
 *
 * Memory layout (Work RAM at $C000):
 *   $C000 - $C257: Sieve array (600 bytes, 1 = composite)
 *   $C300 - $C3C7: Prime results (100 x 16-bit words, little-endian)
 *   $C500:         Prime count (16-bit word, little-endian)
 *   $C502:         Done flag ($DEAD when complete)
 *
 * Compile with GBDK-2020:
 *   lcc -msm83:gb -o prime_sieve.gb main.c
 */

#include <gbdk/platform.h>
#include <stdint.h>

/* Memory-mapped locations in work RAM (pointers to fixed addresses) */
#define SIEVE_ARRAY     ((volatile uint8_t*)0xC000)
#define PRIME_RESULTS   ((volatile uint16_t*)0xC300)
#define PRIME_COUNT     ((volatile uint16_t*)0xC500)
#define DONE_FLAG       ((volatile uint16_t*)0xC502)

/* Export symbols for test harness - these will appear in the .noi file */
/* We declare variables at the addresses so they appear as symbols */
volatile uint8_t sieve_array_sym;
volatile uint16_t prime_results_sym;
volatile uint16_t prime_count_sym;
volatile uint16_t done_flag_sym;

/* Constants */
#define SIEVE_SIZE    600   /* Check numbers 0-599 */
#define NUM_PRIMES    100   /* Find first 100 primes */
#define DONE_VALUE    0xDEAD

/**
 * Initialize the sieve array to all zeros (0 = potentially prime)
 */
void clear_sieve(void) {
    for (uint16_t i = 0; i < SIEVE_SIZE; i++) {
        SIEVE_ARRAY[i] = 0;
    }
}

/**
 * Mark 0 and 1 as composite (not prime)
 */
void mark_trivial_composites(void) {
    SIEVE_ARRAY[0] = 1;  /* 0 is not prime */
    SIEVE_ARRAY[1] = 1;  /* 1 is not prime */
}

/**
 * Run the Sieve of Eratosthenes algorithm
 * For each prime p, mark all multiples of p as composite
 */
void run_sieve(void) {
    /* Only need to check up to sqrt(SIEVE_SIZE) ~ 24 */
    for (uint8_t p = 2; p <= 24; p++) {
        /* Skip if already marked as composite */
        if (SIEVE_ARRAY[p]) {
            continue;
        }

        /* Mark all multiples of p as composite */
        for (uint16_t multiple = p * 2; multiple < SIEVE_SIZE; multiple += p) {
            SIEVE_ARRAY[multiple] = 1;
        }
    }
}

/**
 * Collect the first NUM_PRIMES primes from the sieve into the results array
 */
void collect_primes(void) {
    uint8_t count = 0;

    for (uint16_t n = 2; n < SIEVE_SIZE && count < NUM_PRIMES; n++) {
        if (SIEVE_ARRAY[n] == 0) {
            /* n is prime */
            PRIME_RESULTS[count] = n;
            count++;
        }
    }

    /* Store the count */
    *PRIME_COUNT = count;
}

/**
 * Main entry point
 */
void main(void) {
    /* Disable interrupts for faster computation */
    disable_interrupts();

    /* Step 1: Clear the sieve array */
    clear_sieve();

    /* Step 2: Mark 0 and 1 as not prime */
    mark_trivial_composites();

    /* Step 3: Run the Sieve of Eratosthenes */
    run_sieve();

    /* Step 4: Collect primes into the results array */
    collect_primes();

    /* Step 5: Set the done flag to signal completion */
    *DONE_FLAG = DONE_VALUE;

    /* Infinite loop - test harness will detect the done flag */
    while (1) {
        /* Empty loop - saves power on real hardware */
        __asm__("halt\n nop");
    }
}
