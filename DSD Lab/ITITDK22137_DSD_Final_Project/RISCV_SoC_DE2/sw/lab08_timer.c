/* lab08_timer.c  timer: measure the run time of a loop, then blink LED 0 with the compare register */
#include "drv.h"
#define RESULT ((volatile uint32_t *)0x00003000)
#ifdef SIM
#define HALF_PERIOD 500u                          /* 500 cycles in simulation */
#define BLINKS 4
#else
#define HALF_PERIOD (CLK_HZ / 2)                  /* 0.5 s: LED 0 blinks at 1 Hz */
#endif
 
int main(void) {
    /* 1. measure: how many clock cycles does a loop of 100 iterations take? */
    uint32_t t0 = TIMER_COUNT;
    for (volatile int i = 0; i < 100; i++) ;
    uint32_t t1 = TIMER_COUNT;
    RESULT[0] = t1 - t0;
 
    /* 2. blink LED 0 with an exact period: the next deadline is the previous deadline + HALF_PERIOD,
          so the time spent in the loop body does not accumulate (no drift) */
    uint32_t led = 0, deadline = TIMER_COUNT + HALF_PERIOD;
    TIMER_STATUS  = 1;                             /* clear an old match flag (write 1 to clear) */
    TIMER_COMPARE = deadline;
#ifdef SIM
    for (int k = 0; k < 2 * BLINKS; k++) {
#else
    for (;;) {
#endif
        while (!(TIMER_STATUS & 1)) ;              /* wait for the match */
        TIMER_STATUS = 1;
        deadline += HALF_PERIOD;                   /* program the next deadline at once */
        TIMER_COMPARE = deadline;
        led ^= 1;
        GPIO_LED = led | (GPIO_SW & 0xFFFE);       /* the other LEDs show the switches */
    }
#ifdef SIM
    RESULT[1] = TIMER_COUNT;
    sim_exit(0);
#endif
    return 0;
}
