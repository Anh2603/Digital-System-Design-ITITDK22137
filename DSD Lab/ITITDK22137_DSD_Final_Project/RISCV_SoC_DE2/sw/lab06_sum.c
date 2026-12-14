/* lab06_sum.c  first C program: no peripherals, results are stored in RAM at 0x3000 */
#include <stdint.h>
#define RESULT ((volatile uint32_t *)0x00003000)        /* result area checked by the testbench */
 
static uint32_t data[10] = {17, 4, 99, 23, 8, 61, 42, 5, 76, 30};   /* .data: initialized variables */
static uint32_t buf[10];                                             /* .bss: cleared by crt0.S      */
 
static uint32_t sum(const uint32_t *p, int n) { uint32_t s = 0; for (int i = 0; i < n; i++) s += p[i]; return s; }
static uint32_t fib(int n) { uint32_t a = 0, b = 1; while (n--) { uint32_t t = a + b; a = b; b = t; } return a; }
static void sort(uint32_t *p, int n) {                   /* bubble sort */
    for (int i = 0; i < n - 1; i++)
        for (int j = 0; j < n - 1 - i; j++)
            if (p[j] > p[j + 1]) { uint32_t t = p[j]; p[j] = p[j + 1]; p[j + 1] = t; }
}
 
int main(void) {
    for (int i = 0; i < 10; i++) buf[i] = data[i];
    sort(buf, 10);
    RESULT[0] = sum(data, 10);                 /* 365 */
    RESULT[1] = fib(20);                       /* 6765 */
    RESULT[2] = buf[0];                        /* smallest: 4 */
    RESULT[3] = buf[9];                        /* largest: 99 */
    signed char c = -5; RESULT[4] = (uint32_t)(int32_t)c;   /* sign extension through lb: 0xFFFFFFFB */
    volatile uint8_t bytes[4]; bytes[0] = 0x11; bytes[1] = 0x22; bytes[2] = 0x33; bytes[3] = 0x44;
    RESULT[5] = *(volatile uint32_t *)bytes;   /* four sb, one lw: 0x44332211 (little endian) */
    return 0;
}
