#include "machine.h"
#include <stdlib.h>
#include <string.h>
#include <ctype.h>

/* ---------- memoria ---------- */
static int vram_window(Machine *m) { return !(m->port80 & 1); }

static uint8_t mem_read(void *ctx, uint16_t addr) {
    Machine *m = ctx;
    if (addr >= 0xC000) {
        m->boot_overlay = 0;
        if (m->exp_pl48) return m->rom_b[m->bank * 16384 + (addr - 0xC000)];
        return m->rom_a[addr - 0xC000];
    }
    if (m->boot_overlay && addr < 0x4000) {
        if (m->exp_pl48) return m->rom_b[addr];
        return m->rom_a[addr];
    }
    if (addr >= 0x8000 && addr < 0xA000 && vram_window(m))
        return m->vram[addr - 0x8000];
    if (m->exp_pl48) return m->ram[addr];              /* $0000-$BFFF */
    if (m->exp_em1000) return m->ram[addr];            /* 64 KiB externos */
    if (addr < 0x4000) return m->ram[addr];            /* 16 KiB internos */
    return 0xFF;
}
static void mem_write(void *ctx, uint16_t addr, uint8_t val) {
    Machine *m = ctx;
    if (addr >= 0xC000) {
        if (m->exp_em1000 && !m->exp_pl48) m->ram[addr] = val; /* sob a ROM */
        return;
    }
    if (addr >= 0x8000 && addr < 0xA000) {
        if (vram_window(m)) {
            m->vram[addr - 0x8000] = val;
            if (m->exp_em1000 && !m->exp_pl48)
                m->ram[addr] = val;   /* copia fantasma da EM1000 */
            return;
        }
        if (!m->exp_pl48 && !m->exp_em1000) return;
        m->ram[addr] = val;
        return;
    }
    if (m->exp_pl48 || m->exp_em1000 || addr < 0x4000) m->ram[addr] = val;
}

/* ---------- teclado / joystick na matriz ---------- */
static uint8_t matrix_row(Machine *m, int row) {
    uint8_t bits = m->keys[row] & 0x3F;
    if (m->joy_enabled) {
        /* joystick 1 em paralelo a linha 1: I/Q/Y/1/9 (col 1,2,3,4,5)
         * cima=I baixo=Q esquerda=Y direita=1 botao=9
         * joystick 2 na linha 0: H/P/X/0/@ (col 1,2,3,4,0) */
        if (row == 1) {
            if (m->joy1 & 1) bits |= 1 << 1;
            if (m->joy1 & 2) bits |= 1 << 2;
            if (m->joy1 & 4) bits |= 1 << 3;
            if (m->joy1 & 8) bits |= 1 << 4;
            if (m->joy1 & 16) bits |= 1 << 5;
        }
        if (row == 0) {
            if (m->joy2 & 1) bits |= 1 << 1;
            if (m->joy2 & 2) bits |= 1 << 2;
            if (m->joy2 & 4) bits |= 1 << 3;
            if (m->joy2 & 8) bits |= 1 << 4;
            if (m->joy2 & 16) bits |= 1 << 0;
        }
    }
    return bits;
}
void machine_key(Machine *m, int row, int col, int down) {
    if (row < 0 || row > 7 || col < 0 || col > 5) return;
    if (down) m->keys[row] |= (uint8_t)(1 << col);
    else m->keys[row] &= (uint8_t)~(1 << col);
}
/* codigo da tecla sem shift/ctrl: base da coluna + linha
 * col0 @ABCDEFG col1 HIJKLMNO col2 PQRSTUVW col3 XYZ[\]^_
 * col4 01234567 col5 89:;<=>?  ([\] = ENTER/espaco/DEL) */
static const char *col_chars[6] = {
    "@ABCDEFG", "HIJKLMNO", "PQRSTUVW", "XYZ[\\]^_", "01234567", "89:;,-./"
};
void machine_type_char(Machine *m, int ch, int down) {
    int c, r;
    if (ch == '\r' || ch == '\n') ch = '[';
    else if (ch == ' ') ch = '\\';
    else if (ch == 0x7F || ch == 0x08) ch = ']';
    else if (ch >= 'a' && ch <= 'z') ch = ch - 'a' + 'A';
    for (c = 0; c < 6; c++)
        for (r = 0; r < 8; r++)
            if (col_chars[c][r] == ch) { machine_key(m, r, c, down); return; }
    /* pontuacao com shift: col4 shift = espaco !"#$%&' ; col5 = ()*+,-./
     * col0-3 shift = `abcdefg hijklmno pqrstuvw xyz{|}~ DEL */
    {
        static const char *shift_chars[6] = {
            "`abcdefg", "hijklmno", "pqrstuvw", "xyz{|}~\x7f",
            " !\"#$%&'", "()*+<=>?"
        };
        for (c = 0; c < 6; c++)
            for (r = 0; r < 8; r++)
                if (shift_chars[c][r] == ch && ch != ' ') {
                    m->key_shift = down;
                    machine_key(m, r, c, down);
                    return;
                }
    }
}

/* ---------- AY-3-8910 ---------- */
static uint8_t ay_read(Machine *m) {
    int reg = m->ay_sel & 0x0F;
    if (reg == 14) return m->ay_reg[14];
    if (reg == 15) {
        uint8_t v = 0xFF;
        uint8_t sel = m->ay_reg[14];
        int row;
        for (row = 0; row < 8; row++)
            if (!(sel & (1 << row))) v &= (uint8_t)~matrix_row(m, row);
        if (m->key_shift) v &= ~0x40;
        if (m->key_ctrl) v &= ~0x80;
        if (!m->ear_level) v &= ~0x80;   /* EAR forca o bit 7 */
        return v;
    }
    return m->ay_reg[reg];
}
static void ay_write(Machine *m, uint8_t val) {
    int reg = m->ay_sel & 0x0F;
    static const uint8_t mask[16] = {
        0xFF,0x0F,0xFF,0x0F,0xFF,0x0F,0x1F,0xFF,
        0x1F,0x1F,0x1F,0xFF,0xFF,0x0F,0xFF,0xFF
    };
    m->ay_reg[reg] = (uint8_t)(val & mask[reg]);
    if (reg == 13) {  /* redispara envelope */
        m->ay_env_step = 0;
        m->ay_env_hold = 0;
        m->ay_env_cnt = 0;
        m->ay_env_level = (val & 4) ? 0 : 15;
    }
    if (reg == 14) {  /* bit 7 = MIC do cassete */
        int mic = (val >> 7) & 1;
        if (mic != m->mic_level) {
            m->mic_level = mic;
            if (m->tape_state == 2) {
                uint64_t cyc = m->cpu.cycles;
                if (m->rec_start_cycle == 0) m->rec_start_cycle = cyc;
                uint32_t pos = (uint32_t)((cyc - m->rec_start_cycle) *
                                          44100ULL / MC_CPU_HZ);
                if (pos >= m->rec_cap) {
                    size_t nc = m->rec_cap ? m->rec_cap * 2 : 44100;
                    while (nc <= pos) nc *= 2;
                    m->rec_data = realloc(m->rec_data, nc);
                    memset(m->rec_data + m->rec_cap,
                           m->mic_level ? 224 : 32, nc - m->rec_cap);
                    m->rec_cap = nc;
                }
                if (pos > m->rec_len) {
                    memset(m->rec_data + m->rec_len,
                           mic ? 32 : 224, pos - m->rec_len);
                    m->rec_len = pos;
                }
            }
        }
    }
}
static const int ay_vol[16] = {
    0, 231, 327, 463, 655, 926, 1310, 1853,
    2621, 3707, 5242, 7413, 10485, 14826, 20971, 32767
};
static void ay_sample(Machine *m) {
    /* clock do AY = metade da CPU; amostra a 44100 Hz */
    int ch, sum = 0;
    uint8_t mixer = m->ay_reg[7];
    for (ch = 0; ch < 3; ch++) {
        int period = m->ay_reg[ch * 2] | ((m->ay_reg[ch * 2 + 1] & 0x0F) << 8);
        if (period == 0) period = 1;
        m->ay_tone_cnt[ch] += MC_CPU_HZ / 2 / 44100;
        while (m->ay_tone_cnt[ch] >= (uint32_t)period * 16) {
            m->ay_tone_cnt[ch] -= (uint32_t)period * 16;
            m->ay_tone_out[ch] ^= 1;
        }
    }
    {
        int np = m->ay_reg[6] & 0x1F;
        if (np == 0) np = 1;
        m->ay_noise_cnt += MC_CPU_HZ / 2 / 44100;
        while (m->ay_noise_cnt >= (uint32_t)np * 16) {
            m->ay_noise_cnt -= (uint32_t)np * 16;
            int bit = ((m->ay_lfsr >> 0) ^ (m->ay_lfsr >> 3)) & 1;
            m->ay_lfsr = (m->ay_lfsr >> 1) | (bit << 16);
            m->ay_noise_out = m->ay_lfsr & 1;
        }
    }
    {
        int ep = m->ay_reg[11] | (m->ay_reg[12] << 8);
        if (ep == 0) ep = 1;
        m->ay_env_cnt += MC_CPU_HZ / 2 / 44100;
        while (m->ay_env_cnt >= (uint32_t)ep * 256) {
            m->ay_env_cnt -= (uint32_t)ep * 256;
            if (!m->ay_env_hold) {
                uint8_t shape = m->ay_reg[13];
                int cont = shape & 8, att = shape & 4, alt = shape & 2, hold = shape & 1;
                m->ay_env_step++;
                if (m->ay_env_step >= 16) {
                    if (!cont) { m->ay_env_level = 0; m->ay_env_hold = 1; }
                    else if (hold) {
                        m->ay_env_level = alt ? (att ? 0 : 15) : (att ? 15 : 0);
                        m->ay_env_hold = 1;
                    } else {
                        m->ay_env_step = 0;
                        if (alt) m->ay_reg[13] ^= 4;
                    }
                }
                if (!m->ay_env_hold)
                    m->ay_env_level = (m->ay_reg[13] & 4) ?
                        m->ay_env_step : 15 - m->ay_env_step;
            }
        }
    }
    for (ch = 0; ch < 3; ch++) {
        int tone_off = (mixer >> ch) & 1;
        int noise_off = (mixer >> (ch + 3)) & 1;
        int on = (tone_off || m->ay_tone_out[ch]) &&
                 (noise_off || m->ay_noise_out);
        int vol = m->ay_reg[8 + ch];
        int level = (vol & 0x10) ? m->ay_env_level : (vol & 0x0F);
        if (on) sum += ay_vol[level];
    }
    int16_t s = (int16_t)(sum / 3);
    int next = (m->audio_head + 1) % 8192;
    if (next != m->audio_tail) {
        m->audio_buf[m->audio_head] = s;
        m->audio_head = next;
    }
}
int machine_audio(Machine *m, int16_t *out, int max) {
    int n = 0;
    while (n < max && m->audio_tail != m->audio_head) {
        out[n++] = m->audio_buf[m->audio_tail];
        m->audio_tail = (m->audio_tail + 1) % 8192;
    }
    return n;
}

/* ---------- PS/2 bit a bit (modelo provado em test_io.py) ---------- */
void machine_ps2_feed(Machine *m, uint8_t code) {
    int next = (m->ps2_frame_head + 1) % 64;
    if (next == m->ps2_frame_tail) return;
    uint8_t *bits = m->ps2_frames[m->ps2_frame_head];
    int i, ones = 0;
    bits[0] = 0;
    for (i = 0; i < 8; i++) {
        bits[1 + i] = (uint8_t)((code >> i) & 1);
        ones += bits[1 + i];
    }
    bits[9] = (uint8_t)(1 ^ (ones & 1));   /* paridade impar */
    bits[10] = 1;
    m->ps2_frame_head = next;
}
static void ps2_out(Machine *m, uint8_t val) {
    int old = m->ps2_host_pull;
    m->ps2_host_pull = val & 3;
    if ((val & 2) && m->ps2_frame_head != m->ps2_frame_tail &&
        !m->ps2_host_active) {
        m->ps2_frame_tail = (m->ps2_frame_tail + 1) % 64; /* inibido: abandona */
        m->ps2_bit = m->ps2_phase = 0;
        m->ps2_gap = 2;
    }
    if ((val & 3) == 1 && (old & 2)) {
        m->ps2_host_active = 1;
        m->ps2_host_rx_n = 0;
        m->ps2_host_phase = 0;
    }
}
static uint8_t ps2_in(Machine *m) {
    int data_pull = m->ps2_host_pull & 1;
    int clk_pull = m->ps2_host_pull & 2;
    if (!m->ps2_present) return (uint8_t)((data_pull ? 0 : 1) | (clk_pull ? 0 : 2));
    if (m->ps2_host_active) {
        int phase = m->ps2_host_phase;
        int clk = phase < 2 ? 1 : 0;
        int n = m->ps2_host_rx_n;
        int data = (n >= 11) ? 0 : (data_pull ? 0 : 1);  /* ACK do teclado */
        m->ps2_host_phase++;
        if (m->ps2_host_phase == 4) {
            m->ps2_host_phase = 0;
            if (n < 11) {
                m->ps2_host_rx[m->ps2_host_rx_n++] = data_pull ? 0 : 1;
            } else {
                int i, byte = 0;
                for (i = 0; i < 8; i++) byte |= m->ps2_host_rx[1 + i] << i;
                m->ps2_host_active = 0;
                if (byte == 0xED) { /* proximo byte e o valor dos LEDs */ }
                machine_ps2_feed(m, 0xFA);
                if (byte == 0xFF) machine_ps2_feed(m, 0xAA);
                /* guarda LEDs: byte apos ED tratado pelo chamador via fila;
                 * aqui registramos qualquer byte com bits de LED se vier
                 * logo apos ED — simplificacao: ver ps2_leds no manual */
                m->ps2_leds = byte;
            }
        }
        return (uint8_t)(data | (clk << 1));
    }
    if (clk_pull) return (uint8_t)(data_pull ? 0 : 1);
    if (m->ps2_frame_head == m->ps2_frame_tail)
        return (uint8_t)((data_pull ? 0 : 1) | 2);
    if (m->ps2_gap > 0) {
        m->ps2_gap--;
        return (uint8_t)((data_pull ? 0 : 1) | 2);
    }
    uint8_t *bits = m->ps2_frames[m->ps2_frame_tail];
    int clk = m->ps2_phase < 2 ? 1 : 0;
    int data = data_pull ? 0 : bits[m->ps2_bit];
    m->ps2_phase++;
    if (m->ps2_phase == 4) {
        m->ps2_phase = 0;
        m->ps2_bit++;
        if (m->ps2_bit == 11) {
            m->ps2_bit = 0;
            m->ps2_frame_tail = (m->ps2_frame_tail + 1) % 64;
            m->ps2_gap = 2;
        }
    }
    return (uint8_t)(data | (clk << 1));
}

/* ---------- UART 16C550 indexada ---------- */
void machine_serial_rx(Machine *m, const uint8_t *data, int n) {
    int i;
    for (i = 0; i < n; i++) {
        int next = (m->serial_rx_head + 1) % 8192;
        if (next == m->serial_rx_tail) break;
        m->serial_rx[m->serial_rx_head] = data[i];
        m->serial_rx_head = next;
    }
}
int machine_serial_tx(Machine *m, uint8_t *out, int max) {
    int n = 0;
    while (n < max && m->serial_tx_tail != m->serial_tx_head) {
        out[n++] = m->serial_tx[m->serial_tx_tail];
        m->serial_tx_tail = (m->serial_tx_tail + 1) % 8192;
    }
    return n;
}
int machine_serial_baud(Machine *m) {
    int div = m->uart_dll | (m->uart_dlm << 8);
    if (div == 0) return 9600;
    return 115200 / div;
}
static void uart_out(Machine *m, int port, uint8_t val) {
    if (port == 0x0E) { m->uart_index = val & 7; return; }
    int reg = m->uart_index, dlab = m->uart_lcr & 0x80;
    switch (reg) {
    case 0:
        if (dlab) m->uart_dll = val;
        else {
            int next = (m->serial_tx_head + 1) % 8192;
            if (next != m->serial_tx_tail) {
                m->serial_tx[m->serial_tx_head] = val;
                m->serial_tx_head = next;
            }
            m->uart_thre_busy = 3;
        }
        break;
    case 1: if (dlab) m->uart_dlm = val; else m->uart_ier = val; break;
    case 2:
        m->uart_fcr = val;
        if (val & 2) m->serial_rx_tail = m->serial_rx_head;
        break;
    case 3: m->uart_lcr = val; break;
    case 4: m->uart_mcr = val; break;
    case 7: m->uart_scr = val; break;
    }
}
static uint8_t uart_in(Machine *m) {
    int reg = m->uart_index, dlab = m->uart_lcr & 0x80;
    switch (reg) {
    case 0:
        if (dlab) return m->uart_dll;
        if (m->serial_rx_tail != m->serial_rx_head) {
            uint8_t v = m->serial_rx[m->serial_rx_tail];
            m->serial_rx_tail = (m->serial_rx_tail + 1) % 8192;
            return v;
        }
        return 0;
    case 1: return dlab ? m->uart_dlm : m->uart_ier;
    case 2: return (m->uart_fcr & 1) ? 0xC1 : 0x01;
    case 3: return m->uart_lcr;
    case 4: return m->uart_mcr;
    case 5: {
        uint8_t lsr = (m->serial_rx_tail != m->serial_rx_head) ? 0x01 : 0x00;
        if (m->uart_thre_busy > 0) m->uart_thre_busy--;
        else lsr |= 0x60;    /* THRE+TEMT */
        return lsr; }
    case 6: return (uint8_t)(m->serial_msr ? m->serial_msr : 0xB0);
    default: return m->uart_scr;
    }
}

/* ---------- impressora ---------- */
static void print_byte(Machine *m, uint8_t b) {
    if (m->print_len < (int)sizeof(m->print_buf))
        m->print_buf[m->print_len++] = b;
}
static void cent_out(Machine *m, int port, uint8_t val) {
    if (port == 0x0C) { m->cent_data = val; return; }
    if ((val & 1) && !(m->cent_ctrl & 1)) {      /* strobe */
        print_byte(m, m->cent_data);
        m->cent_busy = 5;
    }
    if ((val & 4) && !(m->cent_ctrl & 4)) m->cent_busy = 3;  /* INIT */
    m->cent_ctrl = val;
}
static uint8_t cent_in(Machine *m) {
    if (m->cent_busy > 0) { m->cent_busy--; return 0xD8; }  /* BUSY */
    return 0x58;   /* pronta: /ACK1 PE0 SELECT1 /ERROR1 BUSY0 */
}

/* ---------- portas ---------- */
static uint8_t io_read(void *ctx, uint16_t port) {
    Machine *m = ctx;
    int p = port & 0xFF;
    switch (p) {
    case 0x04: /* IP1000: bit0 busy */
        return m->exp_ip1000 ? 0x00 : 0x01;
    case 0x05: return 0xFF;
    case 0x08: case 0x09:
        return m->exp_pl48 ? ch376_in(&m->ch376, p) : 0xFF;
    case 0x0B: return m->exp_pl48 ? ps2_in(m) : 0xFF;
    case 0x0C: return m->exp_pl48 ? cent_in(m) : 0xFF;
    case 0x0F: return m->exp_pl48 ? uart_in(m) : 0xFF;
    case 0x40: { uint8_t v = ay_read(m);
#ifdef EMU_DEBUG
        if (m->ay_sel == 15 && v != 0xFF) {
            static int shown = 0;
            if (shown++ < 20)
                fprintf(stderr, "AY15=%02X reg14=%02X PC=%04X ear=%d shift=%d ctrl=%d\n",
                        v, m->ay_reg[14], m->cpu.pc, m->ear_level, m->key_shift, m->key_ctrl);
        }
#endif
        return v; }
    default: return 0xFF;
    }
}
static void io_write(void *ctx, uint16_t port, uint8_t val) {
    Machine *m = ctx;
    int p = port & 0xFF;
    switch (p) {
    case 0x04: /* IP1000: strobe */
        if (m->exp_ip1000) print_byte(m, m->ip_data);
        break;
    case 0x05: m->ip_data = val; break;
    case 0x08: case 0x09:
        if (m->exp_pl48) ch376_out(&m->ch376, p, val);
        break;
    case 0x0A:
        if (m->exp_pl48) m->bank = val & 3;
        break;
    case 0x0B: if (m->exp_pl48) ps2_out(m, val); break;
    case 0x0C: case 0x0D:
        if (m->exp_pl48) cent_out(m, p, val);
        break;
    case 0x0E: case 0x0F:
        if (m->exp_pl48) {
#ifdef EMU_DEBUG
            fprintf(stderr, "UART out %02X=%02X PC=%04X bank=%d\n", p, val, m->cpu.pc, m->bank);
#endif
            uart_out(m, p, val);
        }
        break;
    case 0x20: m->ay_sel = val; break;
    case 0x60: ay_write(m, val); break;
    case 0x80: m->port80 = val; break;
    default: break;
    }
}

/* ---------- inicializacao ---------- */
void machine_init(Machine *m) {
    memset(m, 0, sizeof(*m));
    m->cpu.ctx = m;
    m->cpu.mem_read = mem_read;
    m->cpu.mem_write = mem_write;
    m->cpu.io_read = io_read;
    m->cpu.io_write = io_write;
    m->joy_enabled = 1;
    m->ps2_present = 1;
    m->ear_level = 1;
    m->tape_speed = 1.0;
    m->ay_lfsr = 0x1FFFF;
    m->exp_ip1000 = 1;
}
static int read_file(const char *path, uint8_t *dst, int size) {
    FILE *f = fopen(path, "rb");
    if (!f) return 0;
    int n = (int)fread(dst, 1, size, f);
    fclose(f);
    return n == size;
}
int machine_load_rom_a(Machine *m, const char *dir) {
    char path[1024];
    snprintf(path, sizeof(path), "%s/mc1000.ic17", dir);
    int lo = read_file(path, m->rom_a, 8192);
    snprintf(path, sizeof(path), "%s/mc1000.ic12", dir);
    int hi = read_file(path, m->rom_a + 8192, 8192);
    if (lo && hi) { m->rom_a_ok = 1; return 1; }
    const char *names[] = { "mc1000a.bin", "rom-a.bin", "mc1000.bin", NULL };
    int i;
    for (i = 0; names[i]; i++) {
        snprintf(path, sizeof(path), "%s/%s", dir, names[i]);
        if (read_file(path, m->rom_a, 16384)) { m->rom_a_ok = 1; return 1; }
    }
    m->rom_a_ok = 0;
    return 0;
}
int machine_load_rom_b(Machine *m, const char *dir) {
    char path[1024];
    const char *names[] = { "pl48-27c512.bin", "rom-b.bin", "mc1000b.bin", NULL };
    int i;
    for (i = 0; names[i]; i++) {
        snprintf(path, sizeof(path), "%s/%s", dir, names[i]);
        if (read_file(path, m->rom_b, 65536)) { m->rom_b_ok = 1; return 1; }
    }
    m->rom_b_ok = 0;
    return 0;
}
void machine_set_sd_folder(Machine *m, const char *folder) {
    ch376_init(&m->ch376, folder);
    ch376_set_card(&m->ch376, 1);
}
void machine_reset(Machine *m) {
    /* SRAM ao ligar: conteudo indefinido; $FF e um estado
     * possivel. A ROM B inicializa IOFUNC=$FF no boot frio e o
     * GETKEY o regrava, sem depender deste valor. */
    memset(m->ram, 0xFF, sizeof(m->ram));
    memset(m->vram, 0xFF, sizeof(m->vram));
    memset(m->ay_reg, 0, sizeof(m->ay_reg));
    m->bank = 0;
    m->port80 = 0x01;
    m->boot_overlay = 1;
    m->print_len = 0;
    m->cent_busy = 0;
    m->serial_rx_head = m->serial_rx_tail = 0;
    m->serial_tx_head = m->serial_tx_tail = 0;
    m->uart_index = 0;
    m->uart_lcr = m->uart_mcr = m->uart_ier = m->uart_fcr = 0;
    m->uart_dll = m->uart_dlm = 0;
    m->ps2_frame_head = m->ps2_frame_tail = 0;
    m->ps2_bit = m->ps2_phase = m->ps2_gap = 0;
    m->ps2_host_active = 0;
    m->ps2_host_pull = 0;
    z80_reset(&m->cpu);
    m->cpu.pc = 0xC000;
    m->cpu.sp = 0x0200;
    m->irq_next = m->cpu.cycles + MC_CPU_HZ / MC_IRQ_HZ;
}
void machine_warm_reset(Machine *m) {
    m->bank = 0;
    m->cpu.pc = 0xC003;
    m->cpu.halted = 0;
}
void machine_run(Machine *m, int cycles) {
    int done = 0;
    while (done < cycles) {
        /* player de fita: avanca a posicao conforme o estado */
        if (m->tape_state == 1 && m->tape_data) {
            double adv = 0; /* calculado por instrucao abaixo */
            (void)adv;
        }
        /* Compatibilidade declarada (ROM A): o tratador de IRQ
         * muda o registrador selecionado do AY (para 7) e nao o
         * restaura, e a varredura da A escreve a linha sem
         * atomicidade; uma IRQ no meio faz a linha ir p/ o
         * registrador errado. Na ROM B a varredura e atomica e
         * nao precisa disto. O simulador preserva a selecao do
         * AY atraves da IRQ (salva no reconhecimento, restaura
         * no RETI) p/ a ROM A e p/ sequencias AY do usuario. */
        int reti = (mem_read(m, m->cpu.pc) == 0xED &&
                    mem_read(m, (uint16_t)(m->cpu.pc + 1)) == 0x4D);
        if (m->cpu.irq_line && m->cpu.iff1 && !m->cpu.ei_delay &&
            m->ay_sel_sp < 4)
            m->ay_sel_stack[m->ay_sel_sp++] = m->ay_sel;
        int c = z80_step(&m->cpu);
        if (reti && m->ay_sel_sp > 0)
            m->ay_sel = m->ay_sel_stack[--m->ay_sel_sp];
        done += c;
        if (m->tape_state == 1 && m->tape_data) {
            /* Velocidade de play declarada: ajuste automatico. A
             * janela de calibracao da ROM A (16..33 contagens no
             * pulso curto) e marginal p/ a fita na velocidade
             * nominal do proprio SAVE; a ROM B alargou p/ 16..39
             * e carrega sem ajuste. O player mede a meia-onda
             * curta do lider e ajusta a velocidade p/ o
             * equivalente a 15 amostras, de modo que fitas
             * normais (16/31), rapidas (14/27) e as gravadas
             * pelo proprio EMU1000 calibram tambem na ROM A. */
            m->tape_sample_pos += (double)c * m->tape_rate / MC_CPU_HZ * m->tape_speed;
            if (m->tape_sample_pos >= m->tape_len) {
                m->tape_sample_pos = m->tape_len;
                m->tape_state = 0;      /* fim da fita: para */
                m->ear_level = 1;
            } else {
                int16_t s = m->tape_data[(uint32_t)m->tape_sample_pos];
                m->ear_level = s > 0 ? 1 : 0;
            }
        } else if (m->tape_state == 3 || m->tape_state == 4) {
            double adv = (double)c * m->tape_rate / MC_CPU_HZ * 20.0;
            m->tape_sample_pos += (m->tape_state == 3) ? adv : -adv;
            if (m->tape_sample_pos <= 0) {
                m->tape_sample_pos = 0;
                m->tape_state = 0;
            }
            if (m->tape_sample_pos >= m->tape_len) {
                m->tape_sample_pos = m->tape_len;
                m->tape_state = 0;
            }
            m->ear_level = 1;
        } else {
            m->ear_level = 1;
        }
        m->audio_acc += (double)c * 44100.0 / MC_CPU_HZ;
        while (m->audio_acc >= 1.0) {
            m->audio_acc -= 1.0;
            ay_sample(m);
        }
        if (m->cpu.cycles >= m->irq_next) {
            /* NE555 ~367 Hz: pulso curto; pulsos perdidos durante
             * DI longo nao se acumulam (sem tempestade de IRQ) */
            m->irq_next = m->cpu.cycles + MC_CPU_HZ / MC_IRQ_HZ;
            m->cpu.irq_line = 1;
        } else if (m->cpu.cycles >= m->irq_next - MC_CPU_HZ / MC_IRQ_HZ + 200) {
            m->cpu.irq_line = 0;
        }
    }
}

/* ---------- player de fita (WAV) ---------- */
static uint16_t rd16le(const uint8_t *p) { return (uint16_t)(p[0] | (p[1] << 8)); }
static uint32_t rd32le(const uint8_t *p) {
    return (uint32_t)p[0] | ((uint32_t)p[1] << 8) |
           ((uint32_t)p[2] << 16) | ((uint32_t)p[3] << 24);
}
int machine_tape_insert(Machine *m, const char *path) {
    FILE *f = fopen(path, "rb");
    if (!f) return 0;
    fseek(f, 0, SEEK_END);
    long size = ftell(f);
    fseek(f, 0, SEEK_SET);
    uint8_t *buf = malloc(size > 0 ? size : 1);
    if (fread(buf, 1, size, f) != (size_t)size) { fclose(f); free(buf); return 0; }
    fclose(f);
    if (size < 44 || memcmp(buf, "RIFF", 4) || memcmp(buf + 8, "WAVE", 4)) {
        free(buf); return 0;
    }
    int rate = 44100, channels = 1, bits = 8;
    const uint8_t *data = NULL;
    uint32_t data_len = 0;
    long off = 12;
    while (off + 8 <= size) {
        uint32_t chunk = rd32le(buf + off + 4);
        if (!memcmp(buf + off, "fmt ", 4) && chunk >= 16) {
            channels = rd16le(buf + off + 10);
            rate = (int)rd32le(buf + off + 12);
            bits = rd16le(buf + off + 22);
        } else if (!memcmp(buf + off, "data", 4)) {
            data = buf + off + 8;
            data_len = chunk;
            if (off + 8 + (long)data_len > size)
                data_len = (uint32_t)(size - off - 8);
            break;
        }
        off += 8 + chunk + (chunk & 1);
    }
    if (!data || channels < 1 || (bits != 8 && bits != 16)) { free(buf); return 0; }
    int frame = channels * (bits / 8);
    uint32_t frames = data_len / frame;
    free(m->tape_data);
    m->tape_data = malloc(frames * sizeof(int16_t));
    uint32_t i;
    for (i = 0; i < frames; i++) {
        const uint8_t *p = data + i * frame;
        m->tape_data[i] = (bits == 8) ? (int16_t)((p[0] - 128) << 8)
                                      : (int16_t)rd16le(p);
    }
    free(buf);
    m->tape_len = frames;
    m->tape_rate = rate;
    m->tape_channels = channels;
    m->tape_bits = bits;
    m->tape_sample_pos = 0;
    m->tape_state = 0;
    snprintf(m->tape_path, sizeof(m->tape_path), "%s", path);
    /* ajuste de velocidade: mediana das meias-ondas curtas do
     * lider (gaps de 10..22 amostras a 44100 Hz, escalados pela
     * taxa do arquivo) -> alvo de 15 amostras a 44100 Hz */
    m->tape_speed = 1.0;
    {
        uint32_t hist[64] = {0};
        uint32_t cnt = 0, i2;
        int prev = m->tape_data[0] > 0;
        uint32_t last = 0;
        double scale = 44100.0 / rate;
        for (i2 = 1; i2 < frames && cnt < 4000; i2++) {
            int cur = m->tape_data[i2] > 0;
            if (cur != prev) {
                if (last) {
                    double g = (i2 - last) * scale;
                    if (g >= 10 && g <= 22) { hist[(int)(g + 0.5)]++; cnt++; }
                }
                last = i2; prev = cur;
            }
        }
        if (cnt > 200) {
            uint32_t acc = 0; int med = 14, gi;
            for (gi = 0; gi < 64; gi++) {
                acc += hist[gi];
                if (acc >= cnt / 2) { med = gi; break; }
            }
            m->tape_speed = med / 15.0;
            if (m->tape_speed < 0.8) m->tape_speed = 0.8;
            if (m->tape_speed > 1.3) m->tape_speed = 1.3;
        }
    }
    return 1;
}
static void tape_save_recording(Machine *m) {
    if (!m->rec_data || m->rec_len == 0 || !m->tape_path[0]) return;
    /* Limpeza declarada do player: o bit MIC e o mesmo bit 7 da
     * varredura do teclado, entao gravar antes/depois do SAVE
     * captura ruido de varredura. Ao parar, o WAV e aparado para
     * o sinal de cassete: do inicio do tom lider (sequencia longa
     * de meias-ondas curtas) ate o fim dos dados (primeira pausa
     * longa apos o lider). Sem lider reconhecivel, grava tudo. */
    size_t begin = 0, end = m->rec_len, i;
    size_t *tr = malloc((m->rec_len / 8 + 2) * sizeof(size_t));
    size_t ntr = 0;
    if (tr) {
        for (i = 1; i < m->rec_len; i++)
            if ((m->rec_data[i] > 128) != (m->rec_data[i-1] > 128))
                tr[ntr++] = i;
        size_t k;
        for (k = 0; k + 200 < ntr; k++) {
            int ok = 1; size_t j;
            for (j = k; j < k + 200; j++) {
                size_t g = tr[j+1] - tr[j];
                if (g < 10 || g > 22) { ok = 0; break; }
            }
            if (ok) {
                begin = tr[k] > 441 ? tr[k] - 441 : 0;
                end = m->rec_len;
                for (j = k + 200; j + 1 < ntr; j++)
                    if (tr[j+1] - tr[j] > 40) { end = tr[j] + 441; break; }
                if (end > m->rec_len) end = m->rec_len;
                break;
            }
        }
        free(tr);
    }
    size_t body = end - begin;
    size_t total = 44100 + body + 22050;
    FILE *f = fopen(m->tape_path, "wb");
    if (!f) return;
    uint8_t hdr[44];
    memset(hdr, 0, sizeof(hdr));
    memcpy(hdr, "RIFF", 4);
    uint32_t riff = (uint32_t)(36 + total);
    hdr[4] = riff; hdr[5] = riff >> 8; hdr[6] = riff >> 16; hdr[7] = riff >> 24;
    memcpy(hdr + 8, "WAVEfmt ", 8);
    hdr[16] = 16; hdr[20] = 1; hdr[22] = 1;
    hdr[24] = 44100 & 0xFF; hdr[25] = (44100 >> 8) & 0xFF;
    hdr[28] = 44100 & 0xFF; hdr[29] = (44100 >> 8) & 0xFF;
    hdr[32] = 1; hdr[34] = 8;
    memcpy(hdr + 36, "data", 4);
    hdr[40] = total; hdr[41] = total >> 8; hdr[42] = total >> 16; hdr[43] = total >> 24;
    fwrite(hdr, 1, 44, f);
    for (i = 0; i < 44100; i++) fputc(128, f);   /* 1 s de silencio */
    fwrite(m->rec_data + begin, 1, body, f);
    for (i = 0; i < 22050; i++) fputc(128, f);   /* 0,5 s no fim */
    fclose(f);
}
void machine_tape_eject(Machine *m) {
    if (m->tape_state == 2) tape_save_recording(m);
    m->tape_state = 0;
    free(m->tape_data); m->tape_data = NULL;
    m->tape_len = 0; m->tape_sample_pos = 0;
    m->tape_path[0] = 0;
    free(m->rec_data); m->rec_data = NULL;
    m->rec_len = m->rec_cap = 0;
}
void machine_tape_play(Machine *m) {
    if (m->tape_state == 2) tape_save_recording(m);
    if (m->tape_data) m->tape_state = 1;
}
void machine_tape_stop(Machine *m) {
    if (m->tape_state == 2) {
        tape_save_recording(m);
        /* recarrega o que foi gravado p/ poder dar play */
        char path[512];
        snprintf(path, sizeof(path), "%s", m->tape_path);
        double pos = m->tape_sample_pos;
        machine_tape_insert(m, path);
        m->tape_sample_pos = pos;
    }
    m->tape_state = 0;
    m->ear_level = 1;
}
int machine_tape_record(Machine *m, const char *path) {
    machine_tape_eject(m);
    snprintf(m->tape_path, sizeof(m->tape_path), "%s", path);
    m->rec_len = 0;
    m->rec_start_cycle = 0;
    m->tape_state = 2;
    m->tape_rate = 44100;
    return 1;
}
void machine_tape_rewind(Machine *m) {
    if (m->tape_state == 2) machine_tape_stop(m);
    if (m->tape_data) m->tape_state = 4;
}
void machine_tape_ff(Machine *m) {
    if (m->tape_state == 2) machine_tape_stop(m);
    if (m->tape_data) m->tape_state = 3;
}
double machine_tape_seconds(Machine *m) {
    return m->tape_rate ? (double)m->tape_len / m->tape_rate : 0;
}
double machine_tape_position(Machine *m) {
    if (m->tape_state == 2)
        return m->rec_start_cycle ?
            (double)(m->cpu.cycles - m->rec_start_cycle) / MC_CPU_HZ : 0;
    return m->tape_rate ? m->tape_sample_pos / m->tape_rate : 0;
}

/* ---------- video MC6847 ---------- */
/* fonte 5x7 dos 64 caracteres internos, na ordem dos codigos
 * @ A-Z [ \ ] ^ _ espaco ! " # $ % & ' ( ) * + , - . / 0-9 : ; < = > ? */
static const char *font64[64] = {
 ".###.#...##.####.#.##.####.....###.", /* @ */
 ".#...#...##...#######...##...##...#", /* A */
 "####.#...##...#####.#...##...#####.", /* B */
 ".###.#...##....#....#....#...#.###.", /* C */
 "###..#..#.#...##...##...##..#.###..", /* D */
 "######....#....####.#....#....#####", /* E */
 "######....#....####.#....#....#....", /* F */
 ".###.#...##....#.####...##...#.###.", /* G */
 "#...##...##...#######...##...##...#", /* H */
 ".###...#....#....#....#....#...###.", /* I */
 "..###...#....#....#....#.#..#..##..", /* J */
 "#...##..#.#.#..##...#.#..#..#.#...#", /* K */
 "#....#....#....#....#....#....#####", /* L */
 "#...###.###.#.##.#.##...##...##...#", /* M */
 "#...###..###..##.#.##..###..###...#", /* N */
 ".#...#...##...##...##...##...#.#...", /* O */
 "####.#...##...#####.#....#....#....", /* P */
 ".###.#...##...##...##.#.##..#..##.#", /* Q */
 "####.#...##...#####.#.#..#..#.#...#", /* R */
 ".#####....#.....###.....#....#####.", /* S */
 "#####..#....#....#....#....#....#..", /* T */
 "#...##...##...##...##...##...#.###.", /* U */
 "#...##...##...##...##...#.#.#...#..", /* V */
 "#...##...##...##.#.##.#.###.###...#", /* W */
 "#...#.#.#...#....#....#...#.#.#...#", /* X */
 "#...##...#.#.#...#....#....#....#..", /* Y */
 "#####....#...#...#...#...#....#####", /* Z */
 ".###..#....#....#....#....#....###.", /* [ */
 "#....##....#.....#.....#....##....#", /* barra */
 ".###....#....#....#....#....#..###.", /* ] */
 "..#...#.#..........................", /* ^ */
 "..............................#####", /* _ */
 "...................................", /*   */
 "..#....#....#....#....#.........#..", /* ! */
 ".#.#..#.#..#.#.....................", /* " */
 ".#.#..#.#.#####.#.#.#####.#.#..#.#.", /* # */
 "..#...#####.#...###...#.#####...#..", /* $ */
 "##..###.#.....#...#...#...#...#..##", /* % */
 ".#...#.#..#.#...#...#.#.##..#..##.#", /* & */
 "..#....#...#.......................", /* ' */
 "...#...#...#....#....#.....#.....#.", /* ( */
 ".#.....#.....#....#....#...#...#...", /* ) */
 ".....#.#.#.###.#####.###.#.#.#.....", /* * */
 ".......#....#..#####..#....#.......", /* + */
 ".....................##...##...#...", /* , */
 "...............#####...............", /* - */
 "..........................##...##..", /* . */
 "....#....#...#...#...#...#....#....", /* / */
 ".###.#..###.#.###..##...##...#.###.", /* 0 */
 "..#...##....#....#....#....#...###.", /* 1 */
 ".###.#...#....#...#...#...#...#####", /* 2 */
 "#####...#...#.....#.....##...#.###.", /* 3 */
 "...#...##..#.#.#..#.#####...#....#.", /* 4 */
 "######....####.....#....##...#.###.", /* 5 */
 "..#...#...#....####.#...##...#.###.", /* 6 */
 "#####....#...#...#....#....#....#..", /* 7 */
 ".###.#...##...#.###.#...##...#.###.", /* 8 */
 ".###.#...##...#.####....#...#...#..", /* 9 */
 "......##...##........##...##.......", /* : */
 "......##...##........##...##...#...", /* ; */
 "....#...#...#...#.....#.....#.....#", /* < */
 "..........#####.....#####..........", /* = */
 ".#.....#.....#.....#...#...#...#...", /* > */
 ".###.#...#....#...#...#.........#..", /* ? */
};
static const uint32_t pal1[4] = { 0x00C000, 0xFFFF00, 0x4040FF, 0xFF0000 };
static const uint32_t pal2[4] = { 0xFFFFC0, 0x00FFFF, 0xFF00FF, 0xFF8000 };
static const uint32_t semi_pal[8] = {
    0x00C000, 0xFFFF00, 0x4040FF, 0xFF0000,
    0xFFFFC0, 0x00FFFF, 0xFF00FF, 0xFF8000
};

void machine_render(Machine *m) {
    uint8_t p = m->port80;
    int css = (p >> 1) & 1;
    int x, y;
    if (!(p & 0x80)) {
        /* alfanumerico/semigrafico 32x16; bit7 da VRAM = INV */
        uint32_t fg = css ? 0xFFC418 : 0x00FF00;
        uint32_t bg = css ? 0x401000 : 0x004000;
        int semi = (p >> 6) & 1;
        int cx, cy;
        for (cy = 0; cy < 16; cy++)
            for (cx = 0; cx < 32; cx++) {
                uint8_t b = m->vram[cy * 32 + cx];
                int inv = (b >> 7) & 1;
                if (semi) {
                    uint32_t col = semi_pal[(b >> 4) & 7];
                    int q;
                    for (q = 0; q < 4; q++) {
                        uint32_t c = (b & (1 << q)) ? col : 0x000000;
                        int qx = cx * 8 + (q & 1) * 4;
                        int qy = cy * 12 + (q >> 1) * 6;
                        int dx, dy;
                        for (dy = 0; dy < 6; dy++)
                            for (dx = 0; dx < 4; dx++)
                                m->fb[(qy + dy) * MC_FB_W + qx + dx] = c;
                    }
                } else {
                    const char *g = font64[b & 0x3F];
                    int dx, dy;
                    for (dy = 0; dy < 12; dy++)
                        for (dx = 0; dx < 8; dx++) {
                            int on = 0;
                            if (dx >= 1 && dx < 6 && dy >= 2 && dy < 9)
                                on = g[(dy - 2) * 5 + (dx - 1)] == '#';
                            m->fb[(cy * 12 + dy) * MC_FB_W + cx * 8 + dx] =
                                (on != inv) ? fg : bg;
                        }
                }
            }
        return;
    }
    /* grafico: GM2-GM0 nos bits 4-2 */
    int gm = (p >> 2) & 7;
    static const struct { int w, h, bpp, bpl; } modes[8] = {
        {64, 64, 2, 16},    /* CG1 */
        {128, 64, 1, 16},   /* RG1 */
        {128, 64, 2, 32},   /* CG2 = GR */
        {128, 96, 1, 16},   /* RG2 */
        {128, 96, 2, 32},   /* CG3 */
        {128, 192, 1, 16},  /* RG3 */
        {128, 192, 2, 32},  /* CG6 = GR6 */
        {256, 192, 1, 32}   /* RG6 = HGR/HGR2 */
    };
    int w = modes[gm].w, h = modes[gm].h, bpp = modes[gm].bpp, bpl = modes[gm].bpl;
    const uint32_t *pal = css ? pal2 : pal1;
    uint32_t rg_fg = css ? 0xFFFFFF : 0x00FF00;
    uint32_t rg_bg = css ? 0x000000 : 0x004000;
    for (y = 0; y < MC_FB_H; y++) {
        int sy = y * h / MC_FB_H;
        for (x = 0; x < MC_FB_W; x++) {
            int sx = x * w / MC_FB_W;
            uint32_t c;
            if (bpp == 2) {
                uint8_t b = m->vram[sy * bpl + sx / 4];
                int idx = (b >> (6 - 2 * (sx & 3))) & 3;
                c = pal[idx];
            } else {
                uint8_t b = m->vram[sy * bpl + sx / 8];
                c = (b & (0x80 >> (sx & 7))) ? rg_fg : rg_bg;
            }
            m->fb[y * MC_FB_W + x] = c;
        }
    }
}
