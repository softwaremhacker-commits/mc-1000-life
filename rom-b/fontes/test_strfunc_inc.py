#!/usr/bin/env python3
"""Funcoes de string antes/depois do CLEAR2 (ROM B incorporada).

Regressao: com os inteiros ativos, STR$/CHR$/LEFT$/RIGHT$/MID$
imprimiam e nao voltavam ao prompt (frame do gate sobre a
pilha original do despacho de funcoes, que essas funcoes
desempilham com POP BC/EX (SP),HL + $E714). Cobre tambem o
mesmo caminho: CHR$/SIN/TAN com argumento inteiro (promove
p/ float), TYPE=1 na saida de funcao de string (concatenacao
como operando direito, LEN(STR$(...)), relacional) e STR$
exato de AB%/AB! (inclusive extremos int32).
Uso: ~/workspace/projects/mc1000-rom-analise/.venv/bin/python \
     test_strfunc_inc.py"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import test_inc as t
from test_inc import fresh, check

TYPE = 0x038C

# --- equivalencia antes/depois do CLEAR2 ---
CASOS = [
    ('PRINT STR$(42)', ' 42'),
    ('PRINT STR$(-7)', '-7'),
    ('PRINT STR$(42.5)', ' 42.5'),
    ('PRINT CHR$(65)', 'A'),
    ('PRINT CHR$(64+1)', 'A'),
    ('PRINT LEFT$("ABCDEF",2)', 'AB'),
    ('PRINT RIGHT$("ABCDEF",2)', 'EF'),
    ('PRINT MID$("ABCDEF",2,3)', 'BCD'),
    ('PRINT MID$("ABCDEF",2)', 'BCDEF'),
    ('PRINT "N="+STR$(42)', 'N= 42'),
    ('PRINT STR$(42)+"!"', ' 42!'),
    ('PRINT CHR$(65)+CHR$(66)', 'AB'),
    ('PRINT "X"+LEFT$("ABC",2)', 'XAB'),
    ('PRINT "X"+MID$("ABC",2,1)', 'XB'),
    ('PRINT LEN(STR$(42))', ' 3 '),
    ('PRINT LEN(CHR$(66))', ' 1 '),
    ('PRINT ASC(STR$(42))', ' 32 '),
    ('PRINT VAL(STR$(42))', ' 42 '),
    ('PRINT STR$(42)=" 42"', '-1 '),
    ('PRINT LEFT$(STR$(12345),3)', ' 12'),
    ('PRINT MID$(CHR$(65)+"BC",2,1)', 'B'),
    ('PRINT SIN(0)', ' 0 '),
    ('PRINT TAN(0)', ' 0 '),
    ('PRINT COS(0)', ' 1 '),
    ('PRINT LEN("ABC")+1', ' 4 '),
    ('PRINT ASC("A")+1', ' 66 '),
    ('A$="X"+STR$(1+2)+"Y":PRINT A$', 'X 3Y'),
]
for cmd, esp in CASOS:
    saidas = []
    for pre in ([], ['CLEAR2']):
        s = fresh()
        for x in pre:
            s.direct(x)
        r, o, e = s.direct(cmd)
        saidas.append((r, o, e, s.bank))
    check(f'{cmd} igual antes/depois do CLEAR2 e volta ao prompt',
          saidas[0][1] == saidas[1][1] and esp in saidas[1][1]
          and saidas[1][2] is None and saidas[1][3] == 0
          and saidas[1][0] == 0xD88D,
          f'antes={saidas[0]!r} depois={saidas[1]!r}')

# --- TYPE na saida: 1 p/ string, 0 p/ numerico, 3 p/ VAL exato ---
s = fresh()
s.direct('CLEAR2')
for cmd, tipo in [('PRINT STR$(42)', 1), ('PRINT CHR$(65)', 1),
                  ('PRINT LEFT$("ABC",2)', 1),
                  ('PRINT RIGHT$("ABC",1)', 1),
                  ('PRINT MID$("ABC",2,1)', 1),
                  ('PRINT LEN("ABC")', 0), ('PRINT ASC("A")', 0),
                  ('PRINT SIN(0)', 0),
                  ('PRINT VAL("2000000000")', 3)]:
    r, o, e = s.direct(cmd)
    check(f'TYPE apos {cmd} = {tipo}',
          e is None and s.rd(TYPE) == tipo,
          f'{o!r} {e} TYPE={s.rd(TYPE)}')

# --- STR$ exato de AB%/AB! ---
s = fresh()
s.direct('CLEAR2')
s.direct('AB!=2000000000')
r, o, e = s.direct('CD$=STR$(AB!)')
check('CD$=STR$(AB!) conclui', e is None and r == 0xD88D, f'{o!r} {e}')
r, o, e = s.direct('PRINT CD$;LEN(CD$)')
check('CD$ exato 2000000000 (11 com o espaco)',
      e is None and ' 2000000000 11 ' in o, f'{o!r} {e}')
r, o, e = s.direct('PRINT "V="+STR$(AB!+1)')
check('STR$(AB!+1) exato em concatenacao',
      e is None and 'V= 2000000001' in o, f'{o!r} {e}')
s.direct('AB%=-12345')
r, o, e = s.direct('PRINT STR$(AB%)')
check('STR$(AB%) exato', e is None and '-12345' in o, f'{o!r} {e}')
r, o, e = s.direct('PRINT STR$(2147483647)')
check('STR$ do maior int32 exato',
      e is None and ' 2147483647' in o, f'{o!r} {e}')
s.direct('AB!=-2147483647-1')
r, o, e = s.direct('PRINT STR$(AB!)')
check('STR$ do menor int32 exato',
      e is None and '-2147483648' in o, f'{o!r} {e}')
s.direct('AB%=66')
r, o, e = s.direct('PRINT CHR$(AB%);MID$("ABCDEF",2,AB%-64)')
check('CHR$(AB%) e MID$ com 3o arg inteiro',
      e is None and 'BBC' in o, f'{o!r} {e}')

# --- em programa: CLEAR2 + laco montando string ---
s = fresh()
s.load_program([(10, 'CLEAR2'),
                (20, 'A$=""'),
                (30, 'FOR I%=1 TO 5'),
                (40, 'A$=A$+CHR$(64+I%)'),
                (50, 'NEXT I%'),
                (60, 'PRINT A$;LEN(A$)'),
                (70, 'AB!=2000000000:PRINT STR$(AB!+1)')])
r, o, e = s.direct('RUN')
check('programa: CLEAR2, CHR$ em laco FOR I%, STR$(AB!+1)',
      e is None and 'ABCDE 5 ' in o and ' 2000000001' in o,
      f'{o!r} {e}')

s = fresh()
s.direct('CLEAR2')
s.load_program([(10, 'FOR I%=1 TO 50'),
                (20, 'A$=STR$(I%)+CHR$(65)+LEFT$("XYZ",2)'),
                (30, 'NEXT I%'),
                (40, 'PRINT A$')])
r, o, e = s.direct('RUN')
check('laco de 50x STR$+CHR$+LEFT$ apos CLEAR2',
      e is None and ' 50AXY' in o, f'{o!r} {e}')

# --- SD: nome por expressao de string e PRINT p/ arquivo ---
s = fresh()
s.direct('CLEAR2')
r, o, e = s.direct('SAVE CHR$(80)+"2.BAS"')
check('SAVE CHR$(80)+"2.BAS" apos CLEAR2',
      e is None and 'P2.BAS' in s.ch.files, f'{o!r} {e} {list(s.ch.files)}')
s.direct('PR#3')
s.direct('SAVE "STR.TXT"')
r, o, e = s.direct('PRINT STR$(42);CHR$(66)')
s.direct('EXIT')
check('PRINT STR$/CHR$ p/ arquivo SD (PR#3)',
      e is None and bytes(s.ch.files.get('STR.TXT', b'')) == b' 42B\r\n',
      f'{o!r} {e} {s.ch.files.get("STR.TXT")!r}')

# --- COLUMN 80 com funcao de string ---
s = fresh()
s.direct('CLEAR2')
r, o, e = s.direct('COLUMN 80:PRINT STR$(42);CHR$(65)')
check('COLUMN 80: PRINT STR$/CHR$ apos CLEAR2',
      e is None and ' 42A' in o, f'{o!r} {e}')
r, o, e = s.direct('TEXT:PRINT "OK"')
check('TEXT apos COLUMN 80', e is None and 'OK' in o, f'{o!r} {e}')

print(f'\n{t.ok}/{t.tot}')
sys.exit(0 if t.ok == t.tot else 1)
