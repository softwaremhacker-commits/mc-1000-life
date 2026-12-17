#include "z80.h"
#include <string.h>

#define A_(z) ((uint8_t)((z)->af >> 8))
#define F_(z) ((uint8_t)((z)->af & 0xFF))
#define SETA(z,v) ((z)->af = (uint16_t)(((v) << 8) | ((z)->af & 0xFF)))
#define SETF(z,v) ((z)->af = (uint16_t)(((z)->af & 0xFF00) | ((v) & 0xFF)))
#define FS 0x80
#define FZ 0x40
#define FY 0x20
#define FH 0x10
#define FX 0x08
#define FP 0x04
#define FN 0x02
#define FC 0x01

static uint8_t rd(Z80 *z, uint16_t a) { return z->mem_read(z->ctx, a); }
static void wr(Z80 *z, uint16_t a, uint8_t v) { z->mem_write(z->ctx, a, v); }
static uint8_t fetch(Z80 *z) { uint8_t v = rd(z, z->pc); z->pc++; return v; }
static uint16_t fetch16(Z80 *z) { uint8_t lo = fetch(z); return (uint16_t)(lo | (fetch(z) << 8)); }
static uint16_t rd16(Z80 *z, uint16_t a) { return (uint16_t)(rd(z, a) | (rd(z, (uint16_t)(a + 1)) << 8)); }
static void wr16(Z80 *z, uint16_t a, uint16_t v) { wr(z, a, (uint8_t)v); wr(z, (uint16_t)(a + 1), (uint8_t)(v >> 8)); }
static void push(Z80 *z, uint16_t v) { z->sp -= 2; wr16(z, z->sp, v); }
static uint16_t pop(Z80 *z) { uint16_t v = rd16(z, z->sp); z->sp += 2; return v; }

static const uint8_t parity_tab[256] = {
#define P2(n) n, n^1, n^1, n
#define P4(n) P2(n), P2(n^1), P2(n^1), P2(n)
#define P6(n) P4(n), P4(n^1), P4(n^1), P4(n)
    P6(1), P6(0), P6(0), P6(1)
};
static uint8_t szp(uint8_t v) {
    return (uint8_t)((v & FS) | (v == 0 ? FZ : 0) | (v & (FY | FX)) |
                     (parity_tab[v] ? FP : 0));
}
static uint8_t sz(uint8_t v) {
    return (uint8_t)((v & FS) | (v == 0 ? FZ : 0) | (v & (FY | FX)));
}

/* registradores 8 bits: 0 B 1 C 2 D 3 E 4 H 5 L 6 (HL) 7 A;
 * com prefixo DD/FD, 4/5 viram IXH/IXL (ou IYH/IYL) salvo em (IX+d) */
static uint16_t *idxreg(Z80 *z, int pfx) { return pfx == 0xDD ? &z->ix : &z->iy; }

static uint8_t get_r(Z80 *z, int pfx, int r, uint16_t addr) {
    switch (r) {
    case 0: return (uint8_t)(z->bc >> 8);
    case 1: return (uint8_t)z->bc;
    case 2: return (uint8_t)(z->de >> 8);
    case 3: return (uint8_t)z->de;
    case 4: return pfx ? (uint8_t)(*idxreg(z, pfx) >> 8) : (uint8_t)(z->hl >> 8);
    case 5: return pfx ? (uint8_t)*idxreg(z, pfx) : (uint8_t)z->hl;
    case 6: return rd(z, addr);
    default: return A_(z);
    }
}
static void set_r(Z80 *z, int pfx, int r, uint16_t addr, uint8_t v) {
    uint16_t *p;
    switch (r) {
    case 0: z->bc = (uint16_t)((v << 8) | (z->bc & 0xFF)); break;
    case 1: z->bc = (uint16_t)((z->bc & 0xFF00) | v); break;
    case 2: z->de = (uint16_t)((v << 8) | (z->de & 0xFF)); break;
    case 3: z->de = (uint16_t)((z->de & 0xFF00) | v); break;
    case 4:
        p = pfx ? idxreg(z, pfx) : &z->hl;
        *p = (uint16_t)((v << 8) | (*p & 0xFF)); break;
    case 5:
        p = pfx ? idxreg(z, pfx) : &z->hl;
        *p = (uint16_t)((*p & 0xFF00) | v); break;
    case 6: wr(z, addr, v); break;
    default: SETA(z, v); break;
    }
}
static uint16_t get_rp(Z80 *z, int pfx, int rp) {
    switch (rp) {
    case 0: return z->bc;
    case 1: return z->de;
    case 2: return pfx ? *idxreg(z, pfx) : z->hl;
    default: return z->sp;
    }
}
static void set_rp(Z80 *z, int pfx, int rp, uint16_t v) {
    switch (rp) {
    case 0: z->bc = v; break;
    case 1: z->de = v; break;
    case 2: if (pfx) *idxreg(z, pfx) = v; else z->hl = v; break;
    default: z->sp = v; break;
    }
}
static uint16_t get_rp2(Z80 *z, int pfx, int rp) {
    return rp == 3 ? z->af : get_rp(z, pfx, rp);
}
static void set_rp2(Z80 *z, int pfx, int rp, uint16_t v) {
    if (rp == 3) z->af = v; else set_rp(z, pfx, rp, v);
}
static int cond(Z80 *z, int c) {
    uint8_t f = F_(z);
    switch (c) {
    case 0: return !(f & FZ);
    case 1: return !!(f & FZ);
    case 2: return !(f & FC);
    case 3: return !!(f & FC);
    case 4: return !(f & FP);
    case 5: return !!(f & FP);
    case 6: return !(f & FS);
    default: return !!(f & FS);
    }
}

static void alu(Z80 *z, int op, uint8_t v) {
    uint8_t a = A_(z), f = F_(z), r;
    int res;
    switch (op) {
    case 0: case 1: { /* ADD/ADC */
        int c = (op == 1 && (f & FC)) ? 1 : 0;
        res = a + v + c; r = (uint8_t)res;
        SETF(z, (uint8_t)(sz(r) | ((a ^ v ^ r) & FH) |
             (((a ^ r) & (v ^ r) & 0x80) ? FP : 0) | (res > 0xFF ? FC : 0)));
        SETA(z, r); break; }
    case 2: case 3: case 7: { /* SUB/SBC/CP */
        int c = (op == 3 && (f & FC)) ? 1 : 0;
        res = a - v - c; r = (uint8_t)res;
        uint8_t nf = (uint8_t)(sz(r) | ((a ^ v ^ r) & FH) |
             (((a ^ v) & (a ^ r) & 0x80) ? FP : 0) | FN | (res < 0 ? FC : 0));
        if (op == 7) nf = (uint8_t)((nf & ~(FY | FX)) | (v & (FY | FX)));
        SETF(z, nf);
        if (op != 7) SETA(z, r);
        break; }
    case 4: r = (uint8_t)(a & v); SETA(z, r); SETF(z, (uint8_t)(szp(r) | FH)); break;
    case 5: r = (uint8_t)(a ^ v); SETA(z, r); SETF(z, szp(r)); break;
    default: r = (uint8_t)(a | v); SETA(z, r); SETF(z, szp(r)); break;
    }
}
static uint8_t inc8(Z80 *z, uint8_t v) {
    uint8_t r = (uint8_t)(v + 1);
    SETF(z, (uint8_t)(sz(r) | ((v & 0x0F) == 0x0F ? FH : 0) |
         (v == 0x7F ? FP : 0) | (F_(z) & FC)));
    return r;
}
static uint8_t dec8(Z80 *z, uint8_t v) {
    uint8_t r = (uint8_t)(v - 1);
    SETF(z, (uint8_t)(sz(r) | ((v & 0x0F) == 0 ? FH : 0) |
         (v == 0x80 ? FP : 0) | FN | (F_(z) & FC)));
    return r;
}
static void add16(Z80 *z, uint16_t *dst, uint16_t v) {
    int res = *dst + v;
    SETF(z, (uint8_t)((F_(z) & (FS | FZ | FP)) |
         (((*dst ^ v ^ res) >> 8) & FH) | ((res >> 8) & (FY | FX)) |
         (res > 0xFFFF ? FC : 0)));
    *dst = (uint16_t)res;
}
static void adc16(Z80 *z, uint16_t v) {
    int c = (F_(z) & FC) ? 1 : 0;
    int res = z->hl + v + c;
    uint16_t r = (uint16_t)res;
    SETF(z, (uint8_t)(((r >> 8) & FS) | (r == 0 ? FZ : 0) |
         ((r >> 8) & (FY | FX)) | (((z->hl ^ v ^ r) >> 8) & FH) |
         (((z->hl ^ r) & (v ^ r) & 0x8000) ? FP : 0) |
         (res > 0xFFFF ? FC : 0)));
    z->hl = r;
}
static void sbc16(Z80 *z, uint16_t v) {
    int c = (F_(z) & FC) ? 1 : 0;
    int res = z->hl - v - c;
    uint16_t r = (uint16_t)res;
    SETF(z, (uint8_t)(((r >> 8) & FS) | (r == 0 ? FZ : 0) |
         ((r >> 8) & (FY | FX)) | (((z->hl ^ v ^ r) >> 8) & FH) |
         (((z->hl ^ v) & (z->hl ^ r) & 0x8000) ? FP : 0) | FN |
         (res < 0 ? FC : 0)));
    z->hl = r;
}
static void daa(Z80 *z) {
    uint8_t a = A_(z), f = F_(z);
    int corr = 0, carry = f & FC;
    if ((f & FH) || (!(f & FN) && (a & 0x0F) > 9)) corr |= 0x06;
    if (carry || (!(f & FN) && a > 0x99)) { corr |= 0x60; carry = FC; }
    if (f & FN) a = (uint8_t)(a - corr); else a = (uint8_t)(a + corr);
    SETA(z, a);
    SETF(z, (uint8_t)(szp(a) | (f & FN) | carry));
}

static uint8_t rot(Z80 *z, int op, uint8_t v) {
    uint8_t r; int c;
    switch (op) {
    case 0: c = v >> 7; r = (uint8_t)((v << 1) | c); break;               /* RLC */
    case 1: c = v & 1; r = (uint8_t)((v >> 1) | (c << 7)); break;         /* RRC */
    case 2: c = v >> 7; r = (uint8_t)((v << 1) | (F_(z) & FC)); break;    /* RL */
    case 3: c = v & 1; r = (uint8_t)((v >> 1) | ((F_(z) & FC) << 7)); break; /* RR */
    case 4: c = v >> 7; r = (uint8_t)(v << 1); break;                     /* SLA */
    case 5: c = v & 1; r = (uint8_t)((v >> 1) | (v & 0x80)); break;       /* SRA */
    case 6: c = v >> 7; r = (uint8_t)((v << 1) | 1); break;               /* SLL */
    default: c = v & 1; r = (uint8_t)(v >> 1); break;                     /* SRL */
    }
    SETF(z, (uint8_t)(szp(r) | (c ? FC : 0)));
    return r;
}

/* CB; addr usado quando r==6 (HL ou IX+d). Devolve ciclos. */
static int exec_cb(Z80 *z, int pfx, uint16_t addr, int have_addr) {
    uint8_t op = fetch(z);
    int r = op & 7, y = (op >> 3) & 7;
    int mem = (r == 6);
    uint16_t a = have_addr ? addr : z->hl;
    if (op < 0x40) {
        uint8_t v = get_r(z, mem ? 0 : pfx, r, a);
        v = rot(z, y, v);
        set_r(z, mem ? 0 : pfx, r, a, v);
        return mem ? (have_addr ? 23 : 15) : 8;
    } else if (op < 0x80) { /* BIT */
        uint8_t v = get_r(z, mem ? 0 : pfx, r, a);
        uint8_t f = (uint8_t)((F_(z) & FC) | FH);
        if (!(v & (1 << y))) f |= FZ | FP;
        if (y == 7 && (v & 0x80)) f |= FS;
        if (mem) f |= (uint8_t)((a >> 8) & (FY | FX));
        else f |= (uint8_t)(v & (FY | FX));
        SETF(z, f);
        return mem ? (have_addr ? 20 : 12) : 8;
    } else { /* RES/SET */
        uint8_t v = get_r(z, mem ? 0 : pfx, r, a);
        if (op < 0xC0) v = (uint8_t)(v & ~(1 << y));
        else v = (uint8_t)(v | (1 << y));
        set_r(z, mem ? 0 : pfx, r, a, v);
        return mem ? (have_addr ? 23 : 15) : 8;
    }
}

static int exec_ed(Z80 *z) {
    uint8_t op = fetch(z);
    int y = (op >> 3) & 7, rp = (op >> 4) & 3;
    uint8_t v;
    if (op >= 0x40 && op < 0x80) {
        switch (op & 0xC7) {
        case 0x40: /* IN r,(C) */
            v = z->io_read(z->ctx, z->bc);
            if (y != 6) set_r(z, 0, y, 0, v);
            SETF(z, (uint8_t)(szp(v) | (F_(z) & FC)));
            return 12;
        case 0x41: /* OUT (C),r */
            v = (y == 6) ? 0 : get_r(z, 0, y, 0);
            z->io_write(z->ctx, z->bc, v);
            return 12;
        case 0x42: /* SBC HL,rp */
            if (!(op & 8)) sbc16(z, get_rp(z, 0, rp));
            else adc16(z, get_rp(z, 0, rp));
            return 15;
        case 0x43: { /* LD (nn),rp / LD rp,(nn) */
            uint16_t a = fetch16(z);
            if (!(op & 8)) wr16(z, a, get_rp(z, 0, rp));
            else set_rp(z, 0, rp, rd16(z, a));
            return 20; }
        case 0x44: /* NEG e variantes */
            v = A_(z); SETA(z, 0); alu(z, 2, v); return 8;
        case 0x45: /* RETN/RETI */
            z->pc = pop(z); z->iff1 = z->iff2; return 14;
        case 0x46: /* IM */
            z->im = (y == 2 || y == 6) ? 1 : (y == 3 || y == 7) ? 2 : 0;
            return 8;
        case 0x47: /* LD I,A / LD R,A / LD A,I / LD A,R */
            if (y == 0) z->i = A_(z);
            else if (y == 1) z->r = A_(z);
            else if (y == 2 || y == 3) {
                v = (y == 2) ? z->i : z->r;
                SETA(z, v);
                SETF(z, (uint8_t)(sz(v) | (z->iff2 ? FP : 0) | (F_(z) & FC)));
            } else if (y == 4) { /* RRD */
                uint8_t m = rd(z, z->hl), a = A_(z);
                wr(z, z->hl, (uint8_t)((a << 4) | (m >> 4)));
                SETA(z, (uint8_t)((a & 0xF0) | (m & 0x0F)));
                SETF(z, (uint8_t)(szp(A_(z)) | (F_(z) & FC)));
                return 18;
            } else if (y == 5) { /* RLD */
                uint8_t m = rd(z, z->hl), a = A_(z);
                wr(z, z->hl, (uint8_t)((m << 4) | (a & 0x0F)));
                SETA(z, (uint8_t)((a & 0xF0) | (m >> 4)));
                SETF(z, (uint8_t)(szp(A_(z)) | (F_(z) & FC)));
                return 18;
            }
            return 9;
        }
    }
    if (op >= 0xA0 && op < 0xC0 && !(op & 0x04)) {
        int rep = (op & 0x10) != 0;
        int dir = (op & 0x08) ? -1 : 1;
        switch (op & 0xE7) {
        case 0xA0: { /* LDI/LDD/LDIR/LDDR */
            uint8_t b = rd(z, z->hl);
            wr(z, z->de, b);
            z->hl = (uint16_t)(z->hl + dir);
            z->de = (uint16_t)(z->de + dir);
            z->bc--;
            uint8_t f = (uint8_t)((F_(z) & (FS | FZ | FC)) |
                          ((b + A_(z)) & FX) | (((b + A_(z)) << 4) & FY));
            if (z->bc) f |= FP;
            SETF(z, f);
            if (rep && z->bc) { z->pc -= 2; return 21; }
            return 16; }
        case 0xA1: { /* CPI/CPD/CPIR/CPDR */
            uint8_t b = rd(z, z->hl);
            uint8_t a = A_(z);
            int res = a - b;
            z->hl = (uint16_t)(z->hl + dir);
            z->bc--;
            uint8_t f = (uint8_t)(((uint8_t)res & FS) | (res == 0 ? FZ : 0) |
                          ((a ^ b ^ res) & FH) | FN | (F_(z) & FC));
            int t = res - ((f & FH) ? 1 : 0);
            f |= (uint8_t)((t & FX) | ((t << 4) & FY));
            if (z->bc) f |= FP;
            SETF(z, f);
            if (rep && z->bc && res != 0) { z->pc -= 2; return 21; }
            return 16; }
        case 0xA2: { /* INI/IND/INIR/INDR */
            v = z->io_read(z->ctx, z->bc);
            wr(z, z->hl, v);
            z->hl = (uint16_t)(z->hl + dir);
            uint8_t b = (uint8_t)((z->bc >> 8) - 1);
            z->bc = (uint16_t)((b << 8) | (z->bc & 0xFF));
            int t = v + ((z->bc + dir) & 0xFF);
            SETF(z, (uint8_t)(sz(b) | FN | (t > 0xFF ? FC | FH : 0) |
                          (parity_tab[(t & 7) ^ b] ? FP : 0)));
            if (rep && b) { z->pc -= 2; return 21; }
            return 16; }
        case 0xA3: { /* OUTI/OUTD/OTIR/OTDR */
            v = rd(z, z->hl);
            uint8_t b = (uint8_t)((z->bc >> 8) - 1);
            z->bc = (uint16_t)((b << 8) | (z->bc & 0xFF));
            z->io_write(z->ctx, z->bc, v);
            z->hl = (uint16_t)(z->hl + dir);
            int t = v + (z->hl & 0xFF);
            SETF(z, (uint8_t)(sz(b) | FN | (t > 0xFF ? FC | FH : 0) |
                          (parity_tab[(t & 7) ^ b] ? FP : 0)));
            if (rep && b) { z->pc -= 2; return 21; }
            return 16; }
        }
    }
    return 8; /* ED nao documentado = NOP */
}

static int exec_main(Z80 *z, int pfx) {
    uint8_t op = fetch(z);
    int x = op >> 6, y = (op >> 3) & 7, zz = op & 7;
    uint16_t addr = z->hl;
    int have_addr = 0;
    if (pfx && ((x == 1 && (y == 6 || zz == 6)) ||
                (x == 0 && (zz == 4 || zz == 5 || zz == 6) && y == 6) ||
                (x == 2 && zz == 6))) {
        addr = (uint16_t)(*idxreg(z, pfx) + (int8_t)fetch(z));
        have_addr = 1;
    }
    if (x == 1) {
        if (op == 0x76) { z->halted = 1; return 4; }
        uint8_t v = get_r(z, (y == 6 || zz == 6) && have_addr ? 0 : pfx,
                          zz, addr);
        set_r(z, (y == 6 || zz == 6) && have_addr ? 0 : pfx, y, addr, v);
        return have_addr ? 19 : (y == 6 || zz == 6) ? 7 : 4;
    }
    if (x == 2) {
        uint8_t v = get_r(z, have_addr ? 0 : pfx, zz, addr);
        alu(z, y, v);
        return have_addr ? 19 : zz == 6 ? 7 : 4;
    }
    if (x == 0) {
        switch (zz) {
        case 0:
            if (y == 0) return 4;                       /* NOP */
            if (y == 1) { uint16_t t = z->af; z->af = z->af2; z->af2 = t; return 4; }
            if (y == 2) { int8_t d = (int8_t)fetch(z);  /* DJNZ */
                uint8_t b = (uint8_t)((z->bc >> 8) - 1);
                z->bc = (uint16_t)((b << 8) | (z->bc & 0xFF));
                if (b) { z->pc = (uint16_t)(z->pc + d); return 13; }
                return 8; }
            if (y == 3) { int8_t d = (int8_t)fetch(z);  /* JR */
                z->pc = (uint16_t)(z->pc + d); return 12; }
            { int8_t d = (int8_t)fetch(z);              /* JR cc */
              if (cond(z, y - 4)) { z->pc = (uint16_t)(z->pc + d); return 12; }
              return 7; }
        case 1:
            if (!(y & 1)) { set_rp(z, pfx, y >> 1, fetch16(z)); return pfx ? 14 : 10; }
            { uint16_t *dst = pfx ? idxreg(z, pfx) : &z->hl;
              add16(z, dst, get_rp(z, pfx, y >> 1)); return pfx ? 15 : 11; }
        case 2: {
            uint16_t a;
            switch (y) {
            case 0: wr(z, z->bc, A_(z)); return 7;
            case 1: SETA(z, rd(z, z->bc)); return 7;
            case 2: wr(z, z->de, A_(z)); return 7;
            case 3: SETA(z, rd(z, z->de)); return 7;
            case 4: a = fetch16(z);
                wr16(z, a, pfx ? *idxreg(z, pfx) : z->hl); return pfx ? 20 : 16;
            case 5: a = fetch16(z);
                if (pfx) *idxreg(z, pfx) = rd16(z, a); else z->hl = rd16(z, a);
                return pfx ? 20 : 16;
            case 6: a = fetch16(z); wr(z, a, A_(z)); return 13;
            default: a = fetch16(z); SETA(z, rd(z, a)); return 13;
            } }
        case 3: {
            int rp = y >> 1;
            uint16_t v = get_rp(z, pfx, rp);
            v = (uint16_t)(v + ((y & 1) ? -1 : 1));
            set_rp(z, pfx, rp, v);
            return pfx ? 10 : 6; }
        case 4: { /* INC r */
            uint8_t v = get_r(z, have_addr ? 0 : pfx, y, addr);
            set_r(z, have_addr ? 0 : pfx, y, addr, inc8(z, v));
            return have_addr ? 23 : y == 6 ? 11 : 4; }
        case 5: { /* DEC r */
            uint8_t v = get_r(z, have_addr ? 0 : pfx, y, addr);
            set_r(z, have_addr ? 0 : pfx, y, addr, dec8(z, v));
            return have_addr ? 23 : y == 6 ? 11 : 4; }
        case 6: { /* LD r,n */
            uint8_t v = fetch(z);
            set_r(z, have_addr ? 0 : pfx, y, addr, v);
            return have_addr ? 19 : y == 6 ? 10 : 7; }
        default: /* zz==7: RLCA RRCA RLA RRA DAA CPL SCF CCF */
            switch (y) {
            case 0: { uint8_t a = A_(z); int c = a >> 7;
                a = (uint8_t)((a << 1) | c); SETA(z, a);
                SETF(z, (uint8_t)((F_(z) & (FS | FZ | FP)) | (a & (FY | FX)) | (c ? FC : 0)));
                return 4; }
            case 1: { uint8_t a = A_(z); int c = a & 1;
                a = (uint8_t)((a >> 1) | (c << 7)); SETA(z, a);
                SETF(z, (uint8_t)((F_(z) & (FS | FZ | FP)) | (a & (FY | FX)) | (c ? FC : 0)));
                return 4; }
            case 2: { uint8_t a = A_(z); int c = a >> 7;
                a = (uint8_t)((a << 1) | (F_(z) & FC)); SETA(z, a);
                SETF(z, (uint8_t)((F_(z) & (FS | FZ | FP)) | (a & (FY | FX)) | (c ? FC : 0)));
                return 4; }
            case 3: { uint8_t a = A_(z); int c = a & 1;
                a = (uint8_t)((a >> 1) | ((F_(z) & FC) << 7)); SETA(z, a);
                SETF(z, (uint8_t)((F_(z) & (FS | FZ | FP)) | (a & (FY | FX)) | (c ? FC : 0)));
                return 4; }
            case 4: daa(z); return 4;
            case 5: { uint8_t a = (uint8_t)~A_(z); SETA(z, a);
                SETF(z, (uint8_t)((F_(z) & (FS | FZ | FP | FC)) | FH | FN | (a & (FY | FX))));
                return 4; }
            case 6: SETF(z, (uint8_t)((F_(z) & (FS | FZ | FP)) | (A_(z) & (FY | FX)) | FC));
                return 4;
            default: { int c = F_(z) & FC;
                SETF(z, (uint8_t)((F_(z) & (FS | FZ | FP)) | (A_(z) & (FY | FX)) |
                     (c ? FH : FC)));
                return 4; }
            }
        }
    }
    /* x == 3 */
    switch (zz) {
    case 0: /* RET cc */
        if (cond(z, y)) { z->pc = pop(z); return 11; }
        return 5;
    case 1:
        if (!(y & 1)) { set_rp2(z, pfx, y >> 1, pop(z)); return pfx ? 14 : 10; }
        switch (y >> 1) {
        case 0: z->pc = pop(z); return 10;                       /* RET */
        case 1: { uint16_t t;                                    /* EXX */
            t = z->bc; z->bc = z->bc2; z->bc2 = t;
            t = z->de; z->de = z->de2; z->de2 = t;
            t = z->hl; z->hl = z->hl2; z->hl2 = t; return 4; }
        case 2: z->pc = pfx ? *idxreg(z, pfx) : z->hl; return pfx ? 8 : 4;
        default: z->sp = pfx ? *idxreg(z, pfx) : z->hl; return pfx ? 10 : 6;
        }
    case 2: { /* JP cc,nn */
        uint16_t a = fetch16(z);
        if (cond(z, y)) z->pc = a;
        return 10; }
    case 3:
        switch (y) {
        case 0: z->pc = fetch16(z); return 10;                   /* JP nn */
        case 1: return exec_cb(z, pfx, addr, have_addr);        /* CB */
        case 2: { uint8_t p = fetch(z);                          /* OUT (n),A */
            z->io_write(z->ctx, (uint16_t)((A_(z) << 8) | p), A_(z)); return 11; }
        case 3: { uint8_t p = fetch(z);                          /* IN A,(n) */
            SETA(z, z->io_read(z->ctx, (uint16_t)((A_(z) << 8) | p))); return 11; }
        case 4: { uint16_t v = rd16(z, z->sp);                   /* EX (SP),HL */
            uint16_t *dst = pfx ? idxreg(z, pfx) : &z->hl;
            wr16(z, z->sp, *dst); *dst = v; return pfx ? 23 : 19; }
        case 5: { uint16_t t = z->de; z->de = z->hl; z->hl = t; return 4; }
        case 6: z->iff1 = z->iff2 = 0; return 4;                 /* DI */
        default: z->iff1 = z->iff2 = 1; z->ei_delay = 1; return 4; /* EI */
        }
    case 4: { /* CALL cc,nn */
        uint16_t a = fetch16(z);
        if (cond(z, y)) { push(z, z->pc); z->pc = a; return 17; }
        return 10; }
    case 5:
        if (!(y & 1)) { push(z, get_rp2(z, pfx, y >> 1)); return pfx ? 15 : 11; }
        if (y == 1) { uint16_t a = fetch16(z);                   /* CALL nn */
            push(z, z->pc); z->pc = a; return 17; }
        return 4; /* DD/FD/ED tratados fora */
    case 6: alu(z, y, fetch(z)); return 7;                       /* ALU n */
    default: push(z, z->pc); z->pc = (uint16_t)(y * 8); return 11; /* RST */
    }
}

void z80_reset(Z80 *z) {
    void *ctx = z->ctx;
    uint8_t (*mr)(void *, uint16_t) = z->mem_read;
    void (*mw)(void *, uint16_t, uint8_t) = z->mem_write;
    uint8_t (*ior)(void *, uint16_t) = z->io_read;
    void (*iow)(void *, uint16_t, uint8_t) = z->io_write;
    memset(z, 0, sizeof(*z));
    z->ctx = ctx; z->mem_read = mr; z->mem_write = mw;
    z->io_read = ior; z->io_write = iow;
    z->af = z->bc = z->de = z->hl = 0xFFFF;
    z->af2 = z->bc2 = z->de2 = z->hl2 = 0xFFFF;
    z->ix = z->iy = 0xFFFF;
    z->sp = 0xFFFF; z->pc = 0;
}

int z80_step(Z80 *z) {
    int cyc;
    if (z->nmi_pending) {
        z->nmi_pending = 0;
        z->halted = 0;
        z->iff2 = z->iff1; z->iff1 = 0;
        push(z, z->pc); z->pc = 0x0066;
        z->r = (uint8_t)((z->r & 0x80) | ((z->r + 1) & 0x7F));
        z->cycles += 11;
        return 11;
    }
    if (z->ei_delay) z->ei_delay = 0;
    else if (z->irq_line && z->iff1) {
        z->irq_line = 0;   /* pulso consumido no reconhecimento */
        z->halted = 0;
        z->iff1 = z->iff2 = 0;
        push(z, z->pc);
        if (z->im == 2) {
            uint16_t vec = (uint16_t)((z->i << 8) | (z->irq_data & 0xFE));
            z->pc = rd16(z, vec);
            cyc = 19;
        } else if (z->im == 1) {
            z->pc = 0x0038; cyc = 13;
        } else { /* IM0: executa o opcode do barramento (RST n tipico) */
            uint8_t op = z->irq_data;
            if ((op & 0xC7) == 0xC7) z->pc = (uint16_t)(op & 0x38);
            else z->pc = 0x0038;
            cyc = 13;
        }
        z->r = (uint8_t)((z->r & 0x80) | ((z->r + 1) & 0x7F));
        z->cycles += cyc;
        return cyc;
    }
    if (z->halted) { z->cycles += 4; return 4; }
    uint8_t op = rd(z, z->pc);
    if (op == 0xDD || op == 0xFD) {
        int pfx = op;
        z->pc++;
        z->r = (uint8_t)((z->r & 0x80) | ((z->r + 1) & 0x7F));
        uint8_t op2 = rd(z, z->pc);
        if (op2 == 0xCB) {
            z->pc++;
            int8_t d = (int8_t)fetch(z);
            uint16_t addr = (uint16_t)(*idxreg(z, pfx) + d);
            cyc = exec_cb(z, pfx, addr, 1) + 4;
        } else if (op2 == 0xDD || op2 == 0xFD || op2 == 0xED) {
            cyc = 4; /* prefixo repetido: o ultimo vale (aprox.) */
            if (op2 == 0xED) { z->pc++; cyc += exec_ed(z); }
        } else {
            cyc = exec_main(z, pfx) + 4;
        }
    } else if (op == 0xED) {
        z->pc++;
        z->r = (uint8_t)((z->r & 0x80) | ((z->r + 1) & 0x7F));
        cyc = exec_ed(z) + 4;
    } else {
        z->r = (uint8_t)((z->r & 0x80) | ((z->r + 1) & 0x7F));
        cyc = exec_main(z, 0);
    }
    z->cycles += cyc;
    return cyc;
}
