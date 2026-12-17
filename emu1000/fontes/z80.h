/* Nucleo Z80 do EMU1000 — instrucoes documentadas completas
 * (base, CB, ED, DD/FD e DD/FD+CB), interrupcoes IM0/IM1/IM2,
 * NMI, HALT, registradores alternativos, R e contagem de ciclos. */
#ifndef EMU1000_Z80_H
#define EMU1000_Z80_H
#include <stdint.h>

typedef struct Z80 {
    uint16_t af, bc, de, hl;
    uint16_t af2, bc2, de2, hl2;
    uint16_t ix, iy, sp, pc;
    uint8_t i, r;
    int iff1, iff2, im, halted, ei_delay;
    int irq_line;          /* 1 = pedido de IRQ ativo (nivel) */
    uint8_t irq_data;      /* barramento no reconhecimento (IM0/IM2) */
    int nmi_pending;
    uint64_t cycles;
    void *ctx;
    uint8_t (*mem_read)(void *ctx, uint16_t addr);
    void (*mem_write)(void *ctx, uint16_t addr, uint8_t val);
    uint8_t (*io_read)(void *ctx, uint16_t port);
    void (*io_write)(void *ctx, uint16_t port, uint8_t val);
} Z80;

void z80_reset(Z80 *z);
/* Executa uma instrucao (ou atende interrupcao); devolve ciclos gastos. */
int z80_step(Z80 *z);

#endif
