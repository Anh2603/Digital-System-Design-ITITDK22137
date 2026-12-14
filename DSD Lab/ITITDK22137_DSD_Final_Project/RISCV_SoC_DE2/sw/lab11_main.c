/* lab11_main.c  system test of the complete SoC: UART, GPIO, timer and popcount accelerator */
#include "drv.h"
 
/* ---- software popcount ---- */
static uint32_t popcount_sw(uint32_t x) { uint32_t n = 0; while (x) { n += x & 1; x >>= 1; } return n; }
/* ---- the same function on the hardware accelerator ---- */
static uint32_t popcount_hw(uint32_t x) { POP_OPERAND = x; return POP_RESULT; }
 
static const uint32_t data[8] = {0xFFFFFFFF, 0x12345678, 0x80000001, 0x0F0F0F0F, 0xDEADBEEF, 0, 0xAAAAAAAA, 0x7FFFFFFF};
 
int main(void) {
    uart_puts("Hello from the SoC\n");
 
    /* GPIO: copy the switches to the LEDs, then show a pattern */
    uint32_t sw = GPIO_SW;
    GPIO_LED = sw;
    uart_puts("switches = 0x"); uart_puthex(sw); uart_putc('\n');
    for (uint32_t i = 0; i < 4; i++) GPIO_LED = 1u << i;
 
    /* popcount in software and in hardware, timed with the timer */
    uint32_t sum_sw = 0, sum_hw = 0, t0, t1, t2;
    t0 = TIMER_COUNT;
    for (int i = 0; i < 8; i++) sum_sw += popcount_sw(data[i]);
    t1 = TIMER_COUNT;
    for (int i = 0; i < 8; i++) sum_hw += popcount_hw(data[i]);
    t2 = TIMER_COUNT;
    uart_puts("popcount sw: sum = "); uart_putdec(sum_sw); uart_puts(", cycles = "); uart_putdec(t1 - t0); uart_putc('\n');
    uart_puts("popcount hw: sum = "); uart_putdec(sum_hw); uart_puts(", cycles = "); uart_putdec(t2 - t1); uart_putc('\n');
 
    /* timer compare: wait for a match event (polling the status register) */
    timer_wait(2000);
    uart_puts("timer match after 2000 cycles\n");
 
    GPIO_LED = (sum_sw == sum_hw) ? 0x00FF : 0xFF00;
    uart_puts(sum_sw == sum_hw ? "RESULT OK\n" : "RESULT ERROR\n");
    uart_flush();                                  /* let the last character leave */
#ifdef SIM
    sim_exit((sum_sw == sum_hw) ? 0 : 1);
#else
    for (;;) { GPIO_LED = GPIO_SW; }                /* board: keep copying the switches to the LEDs */
#endif
    return 0;
}
