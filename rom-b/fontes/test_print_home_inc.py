#!/usr/bin/env python3
"""PRINT/HOME/INKEY$ em tela grafica x TEXT na ROM B incorporada
(espelho do ajuste 21/12/2026): PRINT legivel na grade sobre
GR/GR6/HGR/HGR2 sem COLUMN previo (texto residente, autoativacao
sem limpar o desenho nem travar comando grafico), HOME sem sair
do modo grafico, VTAB sem fantasma, COLUMN explicito inalterado,
PRINT p/ arquivo (PR#3) sem autoativar a tela, INKEY$ identico.
Uso: ~/workspace/projects/mc1000-rom-analise/.venv/bin/python \
     test_print_home_inc.py
Rev C: PL48_IMAGE=~/workspace/your_files/pl48-rom-b.bin \
       PL48_UART_DIV_FACTOR=6 ... test_print_home_inc.py"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import test_inc as t
from test_inc import fresh, check, txt
sys.path.insert(0, os.path.expanduser('~/workspace/projects/texto64-mc1000/src'))
from font import glyph_nibbles, FONT

MODE, ACTMODE, GFX = 0x006E, 0x006B, 0x0358
CURSOR, LCNT, PORTA, COLOR = 0x015B, 0x015D, 0x00F5, 0x00F6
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
    return [''.join(GLYPH.get(tuple(cell_color(s, c, row, frente)), '?')
                    for c in range(cols)).rstrip()
            for row in range(rows)]


def decode_mono(s, rows=32, cols=64):
    return [''.join(GLYPH.get(tuple(cell_mono(s, c, row)), '?')
                    for c in range(cols)).rstrip()
            for row in range(rows)]


def main():
    # GR6 direto, sem COLUMN: legivel, desenho preservado
    s = fresh()
    s.direct('GR6:COLOR2=2:PLOT 0,180 TO 127,180')
    desenho = s.mem(0x8000 + 180 * 32, 32)
    r, o, e = s.direct('PRINT "AB";42')
    check('GR6 auto: PRINT legivel sem COLUMN previo',
          e is None and 'AB 42' in '\n'.join(decode_color(s)),
          f'{e} {decode_color(s)[:2]}')
    check('GR6 auto: ACTMODE=$82 MODE=2 sem trava $000F=0',
          s.rd(ACTMODE) == 0x82 and s.rd(MODE) == 2 and s.rd(0x000F) == 0,
          (hex(s.rd(ACTMODE)), s.rd(MODE), s.rd(0x000F)))
    check('GR6 auto: desenho preservado',
          s.mem(0x8000 + 180 * 32, 32) == desenho)
    r, o, e = s.direct('COLOR2=1:PLOT 10,100:CIRCLE 64,96,20')
    check('GR6 auto: PLOT/CIRCLE sem ?TI', e is None, f'{o!r} {e}')
    r, o, e = s.direct('HOME')
    check('GR6 auto: HOME limpa grade, fica em GR6',
          e is None and s.rd(GFX) == 3 and s.rd(MODE) == 2
          and decode_color(s)[0] == ''
          and set(s.mem(0x8000 + 180 * 32, 32)) == {0},
          f'{e} GFX={s.rd(GFX)}')
    r, o, e = s.direct('COLOR2=2:PLOT 0,0:PRINT "DEPOIS"')
    check('GR6 auto: PLOT+PRINT apos HOME',
          e is None and 'DEPOIS' in decode_color(s)[0], f'{e}')

    # HOME sem modo de texto ativo (logo apos GR6)
    for cmd, gfx, nome in [('GR', 1, 'GR'), ('GR6', 3, 'GR6'),
                           ('HGR', 2, 'HGR'), ('HGR2', 2, 'HGR2')]:
        s = fresh()
        s.direct(f'{cmd}:COLOR2=2:PLOT 0,0 TO 60,60')
        porta = s.rd(PORTA)
        r, o, e = s.direct('HOME')
        check(f'{nome}: HOME sem PRINT antes limpa e fica no modo',
              e is None and s.rd(GFX) == gfx and s.rd(PORTA) == porta
              and porta != 0x01
              and set(s.mem(0x8000, 6144)) == {0},
              f'{e} GFX={s.rd(GFX)} porta={hex(s.rd(PORTA))}')
        r, o, e = s.direct('COLOR2=2:PLOT 0,0:PRINT "X"')
        check(f'{nome}: PLOT+PRINT apos HOME',
              e is None and s.rd(0x8000) != 0, f'{e}')

    # VTAB sem fantasma, cursor herdado
    s = fresh()
    s.direct('GR6:PRINT "";VTAB(5);"X";')
    check('GR6 auto: VTAB(5) X linha 5 sem fantasma $80',
          decode_color(s)[5].startswith('X')
          and 0x80 not in s.mem(0x8000, 6144), decode_color(s)[4:7])
    s = fresh()
    s.direct('GR6:POKE 347,0:POKE 348,129:POKE 349,3:PRINT "A";')
    check('GR6 auto: cursor herdado linha 8 coluna 3',
          decode_color(s)[8].startswith('   A'), decode_color(s)[6:10])

    # GR/HGR/HGR2 grades e reativacao entre modos
    s = fresh()
    s.direct('GR:COLOR2=2:PLOT 0,60 TO 127,60')
    faixa = s.mem(0x8000 + 60 * 32, 32)
    s.direct('PRINT "GR"')
    check('GR auto: grade 32x10 legivel ACTMODE=$82',
          s.rd(ACTMODE) == 0x82 and 'GR' in '\n'.join(decode_color(s, rows=10)),
          decode_color(s, rows=10)[:1])
    s.direct('FOR I=1 TO 15:PRINT "L";I:NEXT')
    check('GR auto: scroll so da grade, faixa inferior intacta',
          s.mem(0x8000 + 60 * 32, 32) == faixa
          and 'L 15' in '\n'.join(decode_color(s, rows=10)),
          decode_color(s, rows=10))
    r, o, e = s.direct('HGR:PRINT "MONO"')
    check('auto GR->HGR: reativa mono ACTMODE=$81',
          e is None and s.rd(ACTMODE) == 0x81 and s.rd(MODE) == 1
          and 'MONO' in decode_mono(s)[0],
          f'{e} ACT={hex(s.rd(ACTMODE))} {decode_mono(s)[:1]}')
    r, o, e = s.direct('HGR2:PRINT "VERDE"')
    check('auto HGR2: mono legivel, nao sai p/ texto',
          e is None and s.rd(ACTMODE) == 0x81 and s.rd(PORTA) != 0x01
          and 'VERDE' in decode_mono(s)[0],
          f'{e} porta={hex(s.rd(PORTA))} {decode_mono(s)[:1]}')
    r, o, e = s.direct('GR6:PRINT "COR"')
    check('auto HGR2->GR6: reativa colorido ACTMODE=$82',
          e is None and s.rd(ACTMODE) == 0x82
          and 'COR' in decode_color(s)[0], f'{e} {decode_color(s)[:1]}')
    s.direct('TEXT')
    r, o, e = s.direct('PRINT "TEXTO"')
    check('TEXT apos auto: original MODE=0',
          e is None and s.rd(MODE) == 0 and s.rd(GFX) == 0
          and b'TEXTO' in s.mem(0x8000, 512), f'{e}')

    # quebra/TAB/INVERSE/scroll GR6
    s = fresh()
    s.direct('GR6:PRINT "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcd"')
    linhas = [l for l in decode_color(s) if l]
    check('GR6 auto: quebra de linha',
          linhas[0] == 'O123456789ABCDEFGHIJKLMNOPQRSTVV'  # glifo 0=O, U=V
          and linhas[1].startswith('WXYZabcd'), linhas[:3])
    s.direct('HOME:PRINT "";TAB(5);"X";SPC(3);"Y"')
    linha = decode_color(s)[0]
    check('GR6 auto: TAB(5) coluna 6 SPC(3)',
          linha.index('X') == 5 and linha.index('Y') == 9, repr(linha))  # igual TEXT
    s.direct('HOME:INVERSE:PRINT "A";:NORMAL:PRINT "B";')
    frente = s.rd(COLOR) & 3
    check('GR6 auto: INVERSE/NORMAL',
          cell_color(s, 0, 0, 0) == glyph_nibbles('A')
          and cell_color(s, 1, 0, frente) == glyph_nibbles('B'))
    s.direct('HOME:FOR I=1 TO 40:PRINT "L";I:NEXT')
    junto = '\n'.join(decode_color(s))
    check('GR6 auto: scroll L40 visivel L1 saiu',
          'L 4O' in junto and not decode_color(s)[0].startswith('L1'),
          decode_color(s)[:2])

    # INPUT e erro legiveis
    s = fresh()
    s.load_program([(10, 'GR6'), (20, 'INPUT "N=";N'),
                    (30, 'PRINT "N=";N')])
    s.keys = [ord(c) for c in '42\r']
    r, o, e = s.direct('RUN')
    junto = '\n'.join(decode_color(s)).replace(' ', '')
    check('GR6 auto: INPUT legivel', e is None and 'N=42' in junto,
          f'{e} {junto[:80]!r}')
    s = fresh()
    r, o, e = s.direct('GR6:PRINT 1/0')
    junto = '\n'.join(decode_color(s))
    check('GR6 auto: erro legivel, segue GR6',
          e is not None and '?' in junto and s.rd(GFX) == 3,
          f'{e} {junto[:80]!r}')

    # COLUMN explicito inalterado
    s = fresh()
    s.direct('GR6:COLOR2=2:PLOT 0,180 TO 127,180:COLUMN 32')
    check('COLUMN 32 explicito: limpa, ACTMODE=2, trava',
          s.rd(ACTMODE) == 2 and s.rd(0x000F) == 1
          and set(s.mem(0x8000 + 180 * 32, 32)) == {0},
          (hex(s.rd(ACTMODE)), s.rd(0x000F)))
    r, o, e = s.direct('GR')
    check('COLUMN explicito: GR da ?TI', e == 'TI', f'{o!r} {e}')
    r, o, e = s.direct('COLOR2=1:PLOT 5,5:PRINT "OK"')
    check('COLUMN explicito: PLOT+PRINT',
          e is None and 'OK' in decode_color(s)[0], f'{e}')
    s = fresh()
    s.direct('HGR:COLUMN 80')
    check('COLUMN 80 explicito: ACTMODE=1 MODE=1 trava',
          s.rd(ACTMODE) == 1 and s.rd(MODE) == 1 and s.rd(0x000F) == 1,
          (hex(s.rd(ACTMODE)), s.rd(MODE)))

    # PRINT p/ arquivo PR#3 nao autoativa a tela
    s = fresh()
    s.direct('GR6:PR#3')
    s.direct('SAVE "A.TXT"')
    s.direct('PRINT "UM"')
    check('PR#3 arquivo: PRINT nao autoativa tela',
          s.rd(MODE) == 0 and s.rd(ACTMODE) == 0,
          (s.rd(MODE), hex(s.rd(ACTMODE))))
    s.direct('EXIT')
    s.direct('PR#0')
    check('PR#3 arquivo: conteudo gravado', 'UM' in txt(s, 'A.TXT'),
          repr(txt(s, 'A.TXT')))
    r, o, e = s.direct('PRINT "TELA"')
    check('apos PR#0: PRINT tela autoativa',
          e is None and s.rd(ACTMODE) == 0x82
          and 'TELA' in '\n'.join(decode_color(s)), f'{e} {decode_color(s)[:1]}')

    # INKEY$ identico TEXT x grafico (tecla na ultima checagem)
    for cmd, nome in [('', 'TEXT'), ('GR', 'GR'), ('GR6', 'GR6'),
                      ('HGR', 'HGR'), ('HGR2', 'HGR2')]:
        s = fresh()
        if cmd:
            s.direct(cmd)
        s.wr(0x011B, 87)
        s.wr(0x011C, 87)
        s.wr(0x011D, 0xFF)
        s.wr(0x011E, 87)
        r, o, e = s.direct('PRINT ASC(INKEY$+" ")')
        check(f'INKEY$ {nome}: W=87', e is None and '87' in o,
              f'{o!r} {e}')
        r, o, e = s.direct('PRINT LEN(INKEY$)')
        check(f'INKEY$ {nome} sem tecla: ""',
              e is None and o.strip().endswith('0'), f'{o!r} {e}')

    print(f'\n{t.ok}/{t.tot}')
    return 0 if t.ok == t.tot else 1


if __name__ == '__main__':
    sys.exit(main())
