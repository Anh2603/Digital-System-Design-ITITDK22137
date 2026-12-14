/* lab13_dma.c  DMA controller: copy a block with the processor and with the DMA, compare the times */
#include "drv.h"
#define N 256
static uint32_t src[N], dst_cpu[N], dst_dma[N];
 
int main(void) {
    uint32_t v = 0xA5000000u;
    for (int i = 0; i < N; i++) { src[i] = v; v += 7u; }
 
    uint32_t t0 = TIMER_COUNT;
    for (int i = 0; i < N; i++) dst_cpu[i] = src[i];          /* software copy: load + store per word */
    uint32_t t1 = TIMER_COUNT;
 
    DMA_SRC = (uint32_t)src; DMA_DST = (uint32_t)dst_dma; DMA_LEN = N;
    DMA_CTRL = 1;                                              /* start */
    while (!(DMA_CTRL & 2)) ;                                  /* wait for done (an interrupt in a real system) */
    uint32_t t2 = TIMER_COUNT;
 
    uint32_t errors = 0;
    for (int i = 0; i < N; i++) if (dst_dma[i] != src[i] || dst_cpu[i] != src[i]) errors++;
    uart_puts("copy of 256 words\n");
    uart_puts("processor: cycles = "); uart_putdec(t1 - t0); uart_putc('\n');
    uart_puts("DMA:       cycles = "); uart_putdec(t2 - t1); uart_putc('\n');
    uart_puts("errors = "); uart_putdec(errors); uart_putc('\n');
    uart_flush();
#ifdef SIM
    sim_exit(errors);
#else
    for (;;) ;
#endif
    return 0;
}
