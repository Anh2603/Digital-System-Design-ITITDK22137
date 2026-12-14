/* lab07_gpio.c  GPIO: copy the switches to the LEDs, then a running light whose speed is set by the switches */
#include "drv.h"
#ifdef SIM
#define STEPS 6
#define DELAY(sw) 20                              /* short delay in simulation */
#else
#define DELAY(sw) ((CLK_HZ / 500u) + ((sw) & 0xF) * (CLK_HZ / 1000u))   /* about 30-170 ms per step at 100 MHz */
#endif
 
static void delay(uint32_t n) { for (volatile uint32_t i = 0; i < n; i++) ; }
 
int main(void) {
    uint32_t sw = GPIO_SW;
    GPIO_LED = sw;                                 /* show the switches once */
    delay(DELAY(sw));
    uint32_t pattern = 1;
#ifdef SIM
    for (int k = 0; k < STEPS; k++) {
#else
    for (;;) {
#endif
        GPIO_LED = pattern;
        pattern = (pattern == 0x8000) ? 1 : pattern << 1;
        delay(DELAY(GPIO_SW));
    }
#ifdef SIM
    sim_exit(0);
#endif
    return 0;
}
