#!/usr/bin/env python3
"""PRINT/HOME/INKEY$ em tela grafica x TEXT na ROM A (ajuste
21/12/2026): PRINT legivel na grade sobre GR/GR6/HGR/HGR2 com o
payload TXPRN carregado (autoativacao sem limpar o desenho, sem
travar comando grafico), HOME sem sair do modo grafico (com e sem
payload), VTAB sem fantasma, COLUMN explicito inalterado, INKEY$
identico em TEXT e grafico, diferencial TEXT antes/depois.
Uso: ~/workspace/projects/mc1000-rom-analise/.venv/bin/python \
     test_print_home_inkey.py"""
import os, sys, zipfile
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(HERE), 'clear2'))
from test_clear2 import Session, ERR
sys.path.insert(0, HERE)
from test_inkey import AY
sys.path.insert(0, os.path.expanduser('~/workspace/projects/texto64-mc1000/src'))
from font import glyph_nibbles, FONT

ROM = open(os.path.join(HERE, 'mc1000a-coluna-sem-usr-16k.bin'), 'rb').read()
BLOB = open(os.path.expanduser(
    '~/workspace/projects/texto-sem-usr-mc1000/textosemusr.bin'), 'rb').read()
BLOB_OLD = open(os.path.expanduser(
    '~/workspace/projects/texto-unificado-mc1000/textounificado.bin'),
    'rb').read()
z = zipfile.ZipFile('/tmp/MC1000_ROM_A.789a3f30.zip')
ROM_ANT = z.read('mc1000.ic17') + z.read('mc1000.ic12')

MODE, TXFLAG, ACTMODE, GFX = 0x00DB, 0x00D8, 0x00D7, 0x0358
CURSOR, LCNT, PORTA, COLOR = 0x015B, 0x015D, 0x00F5, 0x00F6
ok = tot = 0


def check(name, cond, extra=''):
    global ok, tot
    tot += 1
    ok += bool(cond)
    print(('OK  ' if cond else 'FAIL'), name, '' if cond else extra)


def fresh(rom=ROM):
    s = Session(rom)
    s.ay = AY(s)
    s.keys = []
    orig = s.run_until

    def run_until(targets, max_ticks=80_000_000):
        m = s.m
        while True:
            r = orig(list(targets) + [0xC31B], max_ticks)
            if r != 0xC31B:
                return r
            m.a = s.keys.pop(0) if s.keys else 13
            s.ret_from()
    s.run_until = run_until
    s.boot()
    return s


def run_slice(s, ticks=2_000_000):
    """Roda fatia de ticks ou ate prompt; devolve 'prompt'/'budget'."""
    m = s.m
    for t in (0xC897, 0xD856, 0xD88D, 0xC31B):
        m.set_breakpoint(t)
    left = ticks
    while left > 0:
        m.ticks_to_stop = 50_000
        m.run()
        left -= 50_000
        if m.pc == 0xC897:
            s.out.append(m.c)
            m.step_over_breakpoint()
        elif m.pc == 0xC31B:
            m.a = s.keys.pop(0) if s.keys else 13
            s.ret_from()
        elif m.pc == 0xD856:
            s.err = ERR.get(m.e, m.e)
            m.step_over_breakpoint()
        elif m.pc == 0xD88D:
            for t in (0xC897, 0xD856, 0xD88D, 0xC31B):
                m.clear_breakpoint(t)
            return 'prompt'
    for t in (0xC897, 0xD856, 0xD88D, 0xC31B):
        m.clear_breakpoint(t)
    return 'budget'


# ---------- decodificacao da grade ----------
GLYPH = {tuple(glyph_nibbles(ch)): ch for ch in FONT}


def cell_color(s, col, row, frente):
    out = []
    for r in range(6):
        b = s.rd(0x8000 + (row * 6 + r) * 32 + col)
        v = 0
        for p in range(4):
            if ((b >> (6 - 2 * p)) & 3) == frente:
                v |= 0x8 >> p
        out.append(v)
    return out


def cell_mono(s, col, row):
    return [(s.rd(0x8000 + (row * 6 + r) * 32 + col // 2)
             >> (4 if col % 2 == 0 else 0)) & 0x0F for r in range(6)]


def decode_color(s, rows=32, cols=32):
    frente = s.rd(COLOR) & 3
    lines = []
    for row in range(rows):
        lines.append(''.join(
            GLYPH.get(tuple(cell_color(s, c, row, frente)), '?')
            for c in range(cols)).rstrip())
    return lines


def decode_mono(s, rows=32, cols=64):
    lines = []
    for row in range(rows):
        lines.append(''.join(
            GLYPH.get(tuple(cell_mono(s, c, row)), '?')
            for c in range(cols)).rstrip())
    return lines


def carrega_payload(s):
    s.tape = [('TXPRN', BLOB, True)]
    r, o, e = s.direct('GR6:COLUMN 32')
    assert e is None and s.rd(TXFLAG) != 0, (o, e)
    s.direct('TEXT')


def main():
    # ===== A sem payload: PRINT cru preservado, HOME corrigido =====
    s = fresh()
    r, o, e = s.direct('GR6:PRINT CHR$(85);CHR$(170);CHR$(255);')
    vram = s.mem(0x8000, 6144)
    check('sem payload GR6: PRINT cru (blit) preservado, MODE=0',
          e is None and b'\x55\xaa\xff' in vram and s.rd(MODE) == 0,
          f'{o!r} {e} MODE={s.rd(MODE)}')
    for cmd, gfx, nome in [('GR', 1, 'GR'), ('GR6', 3, 'GR6'),
                           ('HGR', 2, 'HGR'), ('HGR2', 2, 'HGR2')]:
        s = fresh()
        s.direct(f'{cmd}:COLOR2=2:PLOT 0,0 TO 60,60')
        porta = s.rd(PORTA)
        r, o, e = s.direct('HOME')
        vram = s.mem(0x8000, 6144)
        check(f'sem payload {nome}: HOME limpa, fica no modo, '
              'cursor canto',
              e is None and s.rd(GFX) == gfx and s.rd(PORTA) == porta
              and porta != 0x01 and set(vram) == {0}
              and s.r16(CURSOR) == 0x8000 and s.rd(LCNT) == 0,
              f'{e} GFX={s.rd(GFX)} porta={hex(s.rd(PORTA))}/'
              f'{hex(porta)} cursor={hex(s.r16(CURSOR))}')
        r, o, e = s.direct('COLOR2=2:PLOT 0,0')
        check(f'sem payload {nome}: PLOT apos HOME visivel',
              e is None and s.rd(0x8000) != 0, f'{e} {hex(s.rd(0x8000))}')

    # ===== A com payload: autoativacao legivel =====
    s = fresh()
    carrega_payload(s)
    s.direct('GR6:COLOR2=2:PLOT 0,180 TO 127,180')
    desenho = s.mem(0x8000 + 180 * 32, 32)
    r, o, e = s.direct('PRINT "AB";42')
    frente = s.rd(COLOR) & 3
    check('GR6 auto: PRINT legivel AB42 na grade',
          e is None and cell_color(s, 0, 0, frente) == glyph_nibbles('A')
          and cell_color(s, 1, 0, frente) == glyph_nibbles('B')
          and 'AB 42' in decode_color(s)[0],
          f'{e} {decode_color(s)[:2]}')
    check('GR6 auto: ACTMODE=$82 MODE=2 sem trava $000F=0',
          s.rd(ACTMODE) == 0x82 and s.rd(MODE) == 2 and s.rd(0x000F) == 0,
          (hex(s.rd(ACTMODE)), s.rd(MODE), s.rd(0x000F)))
    check('GR6 auto: desenho preservado fora da grade de texto',
          s.mem(0x8000 + 180 * 32, 32) == desenho)
    r, o, e = s.direct('COLOR2=1:PLOT 10,100:CIRCLE 64,96,20')
    check('GR6 auto: PLOT/CIRCLE sem ?TI', e is None, f'{o!r} {e}')
    r, o, e = s.direct('HOME')
    check('GR6 auto: HOME limpa grade, fica em GR6, cursor canto',
          e is None and s.rd(GFX) == 3 and s.rd(MODE) == 2
          and decode_color(s)[0] == ''
          and set(s.mem(0x8000 + 180 * 32, 32)) == {0},
          f'{e} GFX={s.rd(GFX)} {decode_color(s)[:1]}')
    r, o, e = s.direct('COLOR2=2:PLOT 0,0:PRINT "DEPOIS"')
    check('GR6 auto: PLOT+PRINT apos HOME',
          e is None and 'DEPOIS' in decode_color(s)[0],
          f'{e} {decode_color(s)[:1]}')

    # cursor herdado, VTAB sem fantasma
    s = fresh()
    carrega_payload(s)
    s.direct('GR6:POKE 347,0:POKE 348,129:POKE 349,3:PRINT "A";')
    check('GR6 auto: cursor herdado linha 8 coluna 3',
          decode_color(s)[8].startswith('   A'),
          decode_color(s)[6:10])
    s = fresh()
    carrega_payload(s)
    s.direct('GR6:PRINT VTAB(5);"X";')
    vram = s.mem(0x8000, 6144)
    check('GR6 auto: VTAB(5) X na linha 5, sem fantasma $80',
          decode_color(s)[5].startswith('X') and 0x80 not in vram,
          decode_color(s)[4:7])

    # quebra, TAB/SPC, zonas, INVERSE, scroll
    s = fresh()
    carrega_payload(s)
    s.direct('GR6:PRINT "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcd"')
    linhas = decode_color(s)
    check('GR6 auto: quebra de linha na grade',
          linhas[0] == 'O123456789ABCDEFGHIJKLMNOPQRSTVV'  # glifo 0=O, U=V
          and linhas[1].startswith('WXYZabcd'), linhas[:3])
    s.direct('HOME:PRINT TAB(5);"X";SPC(3);"Y"')
    linha = decode_color(s)[0]
    check('GR6 auto: TAB(5) coluna 6, SPC(3) avanca 3',
          linha.index('X') == 5 and linha.index('Y') == 9, repr(linha))  # igual TEXT
    s.direct('HOME:PRINT 1,2')
    linha = decode_color(s)[0]
    check('GR6 auto: zonas PRINT 1,2', '1' in linha and '2' in linha
          and linha.index('2') > linha.index('1') + 4, repr(linha))
    s.direct('HOME:INVERSE:PRINT "A";:NORMAL:PRINT "B";')
    frente = s.rd(COLOR) & 3
    inv = cell_color(s, 0, 0, 0)  # glifo na cor do fundo
    check('GR6 auto: INVERSE troca frente/fundo, NORMAL volta',
          inv == glyph_nibbles('A')
          and cell_color(s, 1, 0, frente) == glyph_nibbles('B'),
          (inv, glyph_nibbles('A')))
    s.direct('HOME:FOR I=1 TO 40:PRINT "L";I:NEXT')
    linhas = decode_color(s)
    junto = '\n'.join(linhas)
    check('GR6 auto: scroll da grade (L40 visivel, L1 saiu)',
          'L 4O' in junto and 'L1\n' not in junto + '\n'  # glifo 0=O
          and not linhas[0].startswith('L1'), linhas[:2] + linhas[-2:])

    # INPUT e erro legiveis em GR6
    s = fresh()
    carrega_payload(s)
    s.load_program([(10, 'GR6'), (20, 'INPUT "N=";N'),
                    (30, 'PRINT "N=";N')])
    s.keys = [ord(c) for c in '42\r']
    r, o, e = s.direct('RUN')
    junto = '\n'.join(decode_color(s))
    check('GR6 auto: INPUT prompt/eco/resultado legiveis',
          e is None and 'N=42' in junto.replace(' ', ''),
          f'{e} {junto[:120]!r}')
    s = fresh()
    carrega_payload(s)
    r, o, e = s.direct('GR6:PRINT 1/0')
    junto = '\n'.join(decode_color(s))
    check('GR6 auto: erro legivel na grade, segue em GR6',
          e is not None and '?' in junto and s.rd(GFX) == 3,
          f'{e} {junto[:80]!r}')

    # comando grafico apos auto: desativa e reativa na grade nova
    s = fresh()
    carrega_payload(s)
    s.direct('GR6:PRINT "UM"')
    r, o, e = s.direct('HGR:PRINT "DOIS"')
    check('auto GR6->HGR: reativa mono ACTMODE=$81 legivel',
          e is None and s.rd(ACTMODE) == 0x81 and s.rd(MODE) == 1
          and 'DOIS' in decode_mono(s)[0],
          f'{e} ACT={hex(s.rd(ACTMODE))} {decode_mono(s)[:1]}')
    porta = s.rd(PORTA)
    r, o, e = s.direct('HGR2:PRINT "VERDE"')
    check('auto HGR2: mono legivel, porta verde preservada',
          e is None and s.rd(ACTMODE) == 0x81
          and 'VERDE' in decode_mono(s)[0] and s.rd(PORTA) != 0x01,
          f'{e} porta={hex(s.rd(PORTA))} {decode_mono(s)[:1]}')
    s.direct('TEXT')
    r, o, e = s.direct('PRINT "TEXTO"')
    check('TEXT apos auto: texto original, MODE=0',
          e is None and s.rd(MODE) == 0 and s.rd(GFX) == 0
          and b'TEXTO' in s.mem(0x8000, 512), f'{e} MODE={s.rd(MODE)}')

    # GR grade 32x10, faixa inferior intacta no scroll
    s = fresh()
    carrega_payload(s)
    s.direct('GR:COLOR2=2:PLOT 0,60 TO 127,60')
    faixa = s.mem(0x8000 + 60 * 32, 32)
    s.direct('PRINT "GR"')
    check('GR auto: grade colorida legivel ACTMODE=$82',
          s.rd(ACTMODE) == 0x82 and 'GR' in decode_color(s, rows=10)[0],
          decode_color(s, rows=10)[:1])
    s.direct('FOR I=1 TO 15:PRINT "L";I:NEXT')
    check('GR auto: scroll so da grade, faixa inferior intacta',
          s.mem(0x8000 + 60 * 32, 32) == faixa
          and 'L 15' in '\n'.join(decode_color(s, rows=10)),
          decode_color(s, rows=10))

    # COLUMN explicito inalterado: limpa, trava grafico ?TI
    s = fresh()
    carrega_payload(s)
    s.direct('GR6:COLOR2=2:PLOT 0,180 TO 127,180:COLUMN 32')
    check('COLUMN 32 explicito: limpa desenho, ACTMODE=2, trava',
          s.rd(ACTMODE) == 2 and s.rd(0x000F) == 1
          and set(s.mem(0x8000 + 180 * 32, 32)) == {0},
          (hex(s.rd(ACTMODE)), s.rd(0x000F)))
    r, o, e = s.direct('GR')
    check('COLUMN explicito: GR da ?TI', e == 'TI', f'{o!r} {e}')
    r, o, e = s.direct('COLOR2=1:PLOT 5,5:PRINT "OK"')
    check('COLUMN explicito: PLOT sobre texto + PRINT',
          e is None and 'OK' in decode_color(s)[0], f'{e}')

    # ===== INKEY$ identico TEXT x grafico =====
    KEYS = [('W', {7: 0x04}), ('A', {1: 0x01}), ('S', {3: 0x04}),
            ('D', {4: 0x01}), ('Q', {1: 0x04}), ('RETURN', {3: 0x08}),
            ('5', {5: 0x10}), ('ESPACO', {4: 0x08}),
            ('SHIFT+W', {7: 0x44})]
    esperado = [87, 65, 83, 68, 81, 13, 53, 32, 119]
    for cmd, nome in [('', 'TEXT'), ('GR', 'GR'), ('GR6', 'GR6'),
                      ('HGR', 'HGR'), ('HGR2', 'HGR2')]:
        s = fresh()
        linhas = [(10, cmd or 'TEXT'),
                  (20, 'FOR I=1 TO 9'),
                  (30, 'K$=INKEY$:IF K$="" THEN 30'),
                  (40, 'POKE 11999+I,ASC(K$)'),
                  (50, 'IF INKEY$<>"" THEN 50'),
                  (60, 'NEXT I'),
                  (70, 'TEXT:PRINT "FIM"')]
        s.load_program(linhas)
        s.out = []
        s.tokenize('RUN')
        m = s.m
        s.w16(0x0347, 0xFFFF)
        sp = s.r16(0x0345)
        m.sp = sp - 4
        s.w16(sp - 2, 0)
        s.w16(sp - 4, 0xD8FF)
        m.pc = 0xDD7D
        m.hl = 0x01FF
        for nome_tecla, key in KEYS:
            s.ay.pressed = dict(key)
            for _ in range(20):
                if run_slice(s, 500_000) == 'prompt':
                    break
                # avanca quando a tecla foi consumida e espera soltar
                if s.rd(12000 + KEYS.index((nome_tecla, key))) != 0:
                    break
            s.ay.pressed = {}
            for _ in range(20):
                if run_slice(s, 500_000) == 'prompt':
                    break
        for _ in range(40):
            if run_slice(s, 500_000) == 'prompt':
                break
        codigos = [s.rd(12000 + i) for i in range(9)]
        check(f'INKEY$ {nome}: WASDQ RETURN 5 espaco SHIFT+W',
              codigos == esperado, codigos)
    for cmd, nome in [('', 'TEXT'), ('GR6', 'GR6')]:
        s = fresh()
        if cmd:
            s.direct(cmd)
        r, o, e = s.direct('PRINT LEN(INKEY$)')
        check(f'INKEY$ {nome} sem tecla: "" sem bloquear',
              e is None and '0' in o, f'{o!r} {e}')

    # ===== diferencial TEXT antes/depois =====
    seq = ['HOME:PRINT "OLA";1+2', 'PRINT TAB(5);"X";SPC(3);"Y"',
           'INVERSE:PRINT "INV":NORMAL:PRINT "NOR"',
           'PRINT VTAB(3);"V";', 'PRINT', 'PRINT 1,2,3',
           'HOME:PRINT "FIM";']
    for com_payload in (False, True):
        estados = []
        for rom, blob in [(ROM_ANT, BLOB_OLD), (ROM, BLOB)]:
            s = fresh(rom)
            if com_payload:
                s.tape = [('TXPRN', blob, True)]
                s.direct('GR6:COLUMN 32')
                s.direct('TEXT')
            for cmd in seq:
                s.direct(cmd)
            s.keys = [ord(c) for c in '7\r']
            s.direct('INPUT "N=";N:PRINT N')
            estados.append((s.mem(0x8000, 512), s.r16(CURSOR),
                            s.rd(LCNT), s.rd(PORTA), s.rd(GFX),
                            s.rd(MODE)))
        check(f'diferencial TEXT {"com" if com_payload else "sem"} '
              'payload: VRAM/cursor/LCNT/porta identicos',
              estados[0] == estados[1],
              [(e[1], e[2], hex(e[3])) for e in estados])

    print(f'\n{ok}/{tot}')
    return 0 if ok == tot else 1


if __name__ == '__main__':
    sys.exit(main())
