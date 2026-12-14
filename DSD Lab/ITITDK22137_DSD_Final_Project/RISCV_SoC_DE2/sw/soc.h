/* soc.h  register map of the SoC (must agree with the address decoder in soc_top.v) */
#ifndef SOC_H
#define SOC_H
#include <stdint.h>
#define REG(addr)       (*(volatile uint32_t *)(addr))   /* volatile: every access really goes to the bus */
 
#define GPIO_LED        REG(0x10000000)      /* R/W  LED outputs [15:0]                     */
#define GPIO_SW         REG(0x10000004)      /* R    switch inputs [15:0], synchronized     */
#define TIMER_COUNT     REG(0x10001000)      /* R    free-running clock-cycle counter       */
#define TIMER_COMPARE   REG(0x10001004)      /* R/W  match value                            */
#define TIMER_STATUS    REG(0x10001008)      /* R/W1C bit 0: COUNT reached COMPARE          */
#define UART_TXDATA     REG(0x10002000)      /* W    writing starts the transmission        */
#define UART_STATUS     REG(0x10002004)      /* R    bit 0: transmitter busy                */
#define POP_OPERAND     REG(0x10003000)      /* R/W  operand of the popcount accelerator    */
#define POP_RESULT      REG(0x10003004)      /* R    number of 1 bits in the operand        */
#define DMA_SRC         REG(0x10004000)      /* R/W  source address        (Lab Exercise 13) */
#define DMA_DST         REG(0x10004004)      /* R/W  destination address                     */
#define DMA_LEN         REG(0x10004008)      /* R/W  number of words                         */
#define DMA_CTRL        REG(0x1000400C)      /* W: bit 0 start;  R: bit 0 busy, bit 1 done   */
#define SIMCTRL         REG(0x1000F000)      /* simulation only: a write ends the simulation */
 
#ifndef CLK_HZ
#define CLK_HZ 100000000u                    /* Basys 3: 100 MHz; DE10-Lite: build with CLK_HZ=50000000 */
#endif
#endif
