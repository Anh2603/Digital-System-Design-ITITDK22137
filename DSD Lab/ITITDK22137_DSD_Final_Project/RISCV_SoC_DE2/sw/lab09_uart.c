/* lab09_uart.c  UART: text, decimal and hexadecimal output; a table of squares */
#include "drv.h"
 
int main(void) {
    uart_puts("RISC-V SoC lab 9: UART transmitter\n");
    uart_puts("switches = 0x"); uart_puthex(GPIO_SW); uart_putc('\n');
    uint32_t sq = 0;                                  /* RV32I has no multiplier: n^2 = (n-1)^2 + 2n - 1 */
    for (uint32_t n = 1; n <= 5; n++) {
        sq += (n << 1) - 1;
        uart_putdec(n); uart_puts(" squared = "); uart_putdec(sq); uart_putc('\n');
    }
    uart_puts("done\n");
    uart_flush();
#ifdef SIM
    sim_exit(0);
#else
    for (;;) { GPIO_LED = GPIO_SW; }
#endif
    return 0;
}
