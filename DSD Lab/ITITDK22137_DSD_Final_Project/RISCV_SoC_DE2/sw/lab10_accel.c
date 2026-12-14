/* lab10_accel.c  hardware/software co-design: popcount in software and on the accelerator */
#include "drv.h"
#define N 64
 
static uint32_t popcount_sw(uint32_t x) { uint32_t n = 0; while (x) { n += x & 1; x >>= 1; } return n; }
static uint32_t popcount_hw(uint32_t x) { POP_OPERAND = x; return POP_RESULT; }
 
int main(void) {
    static uint32_t v[N];
    uint32_t lfsr = 0xACE1u;                          /* pseudo-random test values (32-bit LFSR) */
    for (int i = 0; i < N; i++) { lfsr = (lfsr >> 1) ^ (-(lfsr & 1u) & 0x80200003u); v[i] = lfsr; }
    v[0] = 0; v[1] = 0xFFFFFFFFu; v[2] = 0x80000001u;  /* corner cases */
 
    uint32_t s_sw = 0, s_hw = 0, errors = 0, t0, t1, t2;
    t0 = TIMER_COUNT;
    for (int i = 0; i < N; i++) s_sw += popcount_sw(v[i]);
    t1 = TIMER_COUNT;
    for (int i = 0; i < N; i++) s_hw += popcount_hw(v[i]);
    t2 = TIMER_COUNT;
    for (int i = 0; i < N; i++) if (popcount_sw(v[i]) != popcount_hw(v[i])) errors++;
 
    uart_puts("popcount of 64 words\n");
    uart_puts("software: sum = "); uart_putdec(s_sw); uart_puts(", cycles = "); uart_putdec(t1 - t0); uart_putc('\n');
    uart_puts("hardware: sum = "); uart_putdec(s_hw); uart_puts(", cycles = "); uart_putdec(t2 - t1); uart_putc('\n');
    uart_puts("mismatches = "); uart_putdec(errors); uart_putc('\n');
    uart_flush();
#ifdef SIM
    sim_exit(errors);
#else
    for (;;) ;
#endif
    return 0;
}
