/* drv.h  small drivers for the SoC peripherals (header-only, so every lab program is one C file) */
#ifndef DRV_H
#define DRV_H
#include "soc.h"
 
/* ---- UART: wait until the transmitter FSM is idle, then write one character ---- */
static inline void uart_putc(char c) { while (UART_STATUS & 1) ; UART_TXDATA = (uint8_t)c; }
static inline void uart_puts(const char *s) { while (*s) uart_putc(*s++); }
static inline void uart_flush(void) { while (UART_STATUS & 1) ; }
static inline void uart_puthex(uint32_t v) {
    for (int i = 28; i >= 0; i -= 4) uart_putc("0123456789ABCDEF"[(v >> i) & 0xF]);
}
static inline void uart_putdec(uint32_t v) {          /* RV32I has no divider: subtract powers of ten */
    static const uint32_t p10[] = {1000000000u, 100000000u, 10000000u, 1000000u, 100000u, 10000u, 1000u, 100u, 10u, 1u};
    int started = 0;
    for (int i = 0; i < 10; i++) {
        int d = 0;
        while (v >= p10[i]) { v -= p10[i]; d++; }
        if (d || started || i == 9) { uart_putc((char)('0' + d)); started = 1; }
    }
}

/* ---- timer: busy-wait for a number of clock cycles using the compare register ---- */
static inline void timer_wait(uint32_t cycles) {
    TIMER_STATUS  = 1;                                 /* clear an old match (write 1 to clear) */
    TIMER_COMPARE = TIMER_COUNT + cycles;
    while (!(TIMER_STATUS & 1)) ;
    TIMER_STATUS  = 1;
}
 
/* ---- end of a simulation run: report a value to the testbench ---- */
static inline void sim_exit(uint32_t code) { SIMCTRL = code; for (;;) ; }
#endif
