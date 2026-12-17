/* EMU1000 — maquina CCE MC-1000 simulada.
 * Base: Z80A 3,579545 MHz, MC6847 (6 KiB VRAM), AY-3-8910
 * (som + matriz de teclado/joystick + cassete), IRQ ~367 Hz.
 * Expansoes com chave liga/desliga:
 *  - EM1000: RAM externa de 64 KiB (DSB64 alto, RAM interna
 *    suprimida; nao honra a comutacao VRAM/RAM da porta $80 —
 *    copia fantasma em $8000-$9FFF, como o hardware).
 *  - IP1000: interface de impressora Centronics (portas $04/$05).
 *  - PL48: 48 KiB, ROM B paginada (porta $0A), SD via CH376
 *    ($08/$09) a partir de pasta, PS/2 ($0B), Centronics
 *    ($0C/$0D), RS-232 UART 16C550 indexada ($0E/$0F).
 * Sem PL48: ROM A e 16 KiB (ou EM1000). Com PL48: ROM B e
 * 48 KiB; a EM1000 e ignorada (mesma porta de expansao). */
#ifndef EMU1000_MACHINE_H
#define EMU1000_MACHINE_H
#include <stdint.h>
#include <stdio.h>
#include "z80.h"
#include "ch376.h"

#define MC_CPU_HZ 3579545
#define MC_IRQ_HZ 368
#define MC_FB_W 256
#define MC_FB_H 192

typedef struct Machine {
    Z80 cpu;
    uint8_t ram[65536];      /* RAM (interna 16K / EM1000 64K / PL48 48K) */
    uint8_t vram[8192];      /* VRAM 6 KiB usados ($8000-$97FF) */
    uint8_t rom_a[16384];
    uint8_t rom_b[65536];    /* EEPROM paginada 4 x 16 KiB */
    int rom_a_ok, rom_b_ok;
    int exp_em1000, exp_ip1000, exp_pl48;
    int bank;                /* latch da porta $0A (0-3) */
    uint8_t port80;          /* modo de video/CSS/banco VRAM */
    int boot_overlay;        /* ROM sobreposta em $0000 ate 1o acesso $C000+ */

    /* AY-3-8910 */
    uint8_t ay_reg[16];
    int ay_sel;
    int ay_sel_stack[4]; int ay_sel_sp; /* preservado na IRQ */
    uint32_t ay_tone_cnt[3], ay_noise_cnt, ay_env_cnt;
    int ay_tone_out[3], ay_noise_out;
    uint32_t ay_lfsr;
    int ay_env_level, ay_env_step, ay_env_hold;
    double audio_acc;
    int16_t audio_buf[8192];
    int audio_head, audio_tail;   /* anel de amostras 44100 Hz */

    /* teclado: matriz 8 linhas x 6 colunas, shift, ctrl */
    uint8_t keys[8];         /* bits 0-5, 1 = pressionada */
    int key_shift, key_ctrl;
    int joy_enabled;
    uint8_t joy1, joy2;      /* bits: 0 cima 1 baixo 2 esq 3 dir 4 botao */

    /* cassete / player de fita */
    FILE *tape_fp;
    char tape_path[512];
    int tape_state;          /* 0 parado 1 play 2 gravando 3 avancando 4 rebobinando */
    int tape_rate, tape_channels, tape_bits;
    uint32_t tape_frames, tape_pos;  /* em amostras do arquivo */
    int16_t *tape_data;      /* amostras mono carregadas (play) */
    uint32_t tape_len;
    double tape_sample_pos;
    double tape_speed;       /* ajuste de velocidade do player */
    int ear_level;
    /* gravacao: transicoes do MIC com carimbo em ciclos */
    uint8_t *rec_data;
    size_t rec_len, rec_cap;
    uint64_t rec_start_cycle;
    int mic_level;
    uint64_t mic_last_change;

    /* impressora: bytes acumulados p/ o host (IP1000 e Centronics) */
    uint8_t print_buf[65536];
    int print_len;
    uint8_t cent_data, cent_ctrl;
    int cent_busy;           /* polls restantes de BUSY */
    uint8_t ip_data;

    /* PS/2 bit a bit (porta $0B: bit0 DATA, bit1 CLK; escrita 1 = puxa p/ baixo) */
    uint8_t ps2_frames[64][11];
    int ps2_frame_head, ps2_frame_tail;
    int ps2_bit, ps2_phase, ps2_gap;
    int ps2_host_pull;
    int ps2_host_rx[11], ps2_host_rx_n, ps2_host_phase, ps2_host_active;
    int ps2_leds;            /* ultimo valor de LED recebido */
    int ps2_present;         /* teclado PS/2 conectado (simulado) */

    /* UART 16C550 indexada ($0E indice, $0F registrador) */
    int uart_index;
    uint8_t uart_ier, uart_fcr, uart_lcr, uart_mcr, uart_scr;
    uint8_t uart_dll, uart_dlm;
    uint8_t serial_rx[8192];
    int serial_rx_head, serial_rx_tail;
    uint8_t serial_tx[8192];
    int serial_tx_head, serial_tx_tail;
    int uart_thre_busy;
    int serial_msr;          /* DCD/DSR/CTS/RI vindos do host */

    CH376 ch376;
    uint64_t irq_next;
    uint32_t fb[MC_FB_W * MC_FB_H];
} Machine;

void machine_init(Machine *m);
int machine_load_rom_a(Machine *m, const char *dir); /* ic17+ic12 ou .bin 16K */
int machine_load_rom_b(Machine *m, const char *dir); /* pl48-27c512.bin 64K */
void machine_set_sd_folder(Machine *m, const char *folder);
void machine_reset(Machine *m);        /* reset frio com as expansoes atuais */
void machine_warm_reset(Machine *m);   /* EXIT ($C003), preserva programa */
/* Executa ciclos de CPU; gera audio e IRQ. */
void machine_run(Machine *m, int cycles);
void machine_render(Machine *m);       /* preenche fb 256x192 RGB */
/* Tecla da matriz: linha 0-7, coluna 0-5. */
void machine_key(Machine *m, int row, int col, int down);
/* Caractere ASCII -> matriz (letras, digitos, pontuacao, CR, espaco, DEL). */
void machine_type_char(Machine *m, int ch, int down);
/* Enfileira scancode PS/2 (conjunto 2) p/ a porta $0B. */
void machine_ps2_feed(Machine *m, uint8_t code);
/* Host serial: entrega bytes recebidos / retira bytes a transmitir. */
void machine_serial_rx(Machine *m, const uint8_t *data, int n);
int machine_serial_tx(Machine *m, uint8_t *out, int max);
/* Baud atual da UART (divisor) e formato; p/ configurar a porta do host. */
int machine_serial_baud(Machine *m);
/* Player de fita */
int machine_tape_insert(Machine *m, const char *path); /* carrega WAV */
void machine_tape_eject(Machine *m);
void machine_tape_play(Machine *m);
void machine_tape_stop(Machine *m);
int machine_tape_record(Machine *m, const char *path); /* grava WAV novo */
void machine_tape_rewind(Machine *m);
void machine_tape_ff(Machine *m);
double machine_tape_seconds(Machine *m);
double machine_tape_position(Machine *m);
/* Audio: retira amostras 44100 Hz mono 16 bits. */
int machine_audio(Machine *m, int16_t *out, int max);

#endif
