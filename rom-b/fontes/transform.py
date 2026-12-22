#!/usr/bin/env python3
"""Gera fontes incorporados (XIP em bancos paginados) a partir dos
fontes originais da PL48 paginada. Uso: transform.py
Saidas: driver_inc.asm (banco 2, org $C000), texto_inc.asm
(banco 2, org @TX_BASE@), inteiros_inc.asm (banco 3, org $C000).
Callbacks p/ a ROM principal viram stubs no fim de cada payload:
CALL gate_common / DW endereco / DB 0 / RET (gate no bloco comum).
Estado mutavel vira EQU em RAM de sistema (sem baixar o himem)."""
import os, re
HERE = os.path.dirname(os.path.abspath(__file__))

def read(n): return open(os.path.join(HERE, n)).read()
def write(n, s): open(os.path.join(HERE, n), 'w').write(s)

ROMCALL = re.compile(r'\b(call|jp|jr)(\s+(?:nz|z|nc|c|po|pe|p|m),)?\s*\$([0-9A-Fa-f]{4})\b')

def callbacks(src, keep=()):
    """Substitui call/jp/jr $C000-$FFFF por stub cb_XXXX; devolve
    (src, stubs_asm). keep: enderecos nao substituidos (bloco comum)."""
    addrs = []
    def repl(m):
        a = int(m.group(3), 16)
        if a < 0xC000 or a in keep:
            return m.group(0)
        if a not in addrs: addrs.append(a)
        return f"{m.group(1)}{m.group(2) or ' '}cb_{a:04X}"
    src = ROMCALL.sub(repl, src)
    for m in re.finditer(r'\bcb_([0-9A-Fa-f]{4})\b', src):
        a = int(m.group(1), 16)
        if a not in addrs: addrs.append(a)
    stubs = '\n; ===== stubs de callback p/ a ROM principal (banco 0) =====\n'
    for a in sorted(addrs):
        stubs += (f"cb_{a:04X}:\n        call gate_b0\n"
                  f"        defw ${a:04X}\n        ret\n")
    return src, stubs

def cut(src, start_marker, end_marker):
    i = src.index(start_marker); j = src.index(end_marker, i)
    return src[:i] + src[j:]

# ---------------- driver SD (banco 2) ----------------
s = read('driver_orig.asm')
# remove cabecalho/instalador PIC/install_final ate drv_dispatch
s = cut(s, '        org DRV_BASE', 'drv_dispatch:')
s = s.replace('DRV_BASE equ $A000\nDRV_HIMEM equ $9FFF\nIOBUF_SZ equ 80',
              'IOBUF_SZ equ 14                 ; buffer de escrita por slot')
# equs de contexto/estado novos
s = re.sub(r'SAV_HL.*?disp_sp.*?\n', '', s, flags=re.S)
s = s.replace('gate_b0 equ $FF9F', '''disp_text equ $00CE
disp_sp   equ $00D0
SDFLAG    equ $006C
SDSTATE   equ $006D
SDRES     equ $00F0
SDERR     equ $00F1
SDCOUNT   equ $00F2
SDCOUNTH  equ $00F3
gate_b0 equ $FF9F''')
s = s.replace('ld hl,DRV_BASE-$0100    ; nao sobrescrever o driver','ld hl,$BF00             ; bloco $0100 nao invade a ROM')
# remove equs mortos
for dead in ['CAPCUR','DEST','NAMEPTR','ACTMODE','TXFLAG','MODE']:
    s = re.sub(rf'^{dead}\s+equ.*\n', '', s, flags=re.M)
s = s.replace('SAV_FAIL equ $00DC              ; 2 B ($00ED-$00EE)\n', '')
# remove drv_payload + bin_ext (payload nao carrega mais)
s = cut(s, '; ===== payload CLEAR2/COLUMN do SD', '; ===== estado e buffers =====')
# estado: defs/defb/defw finais viram EQU em RAM de sistema
state = '''
; ===== estado em RAM de sistema (sem baixar o himem) =====
; file2 $0040-$0063, file_size $0066, in_tmp $006A (pagina zero livre)
; NAMEBUF $01A5, cwd_path $01B2, contador de bytes alto
; $01D5/$01D6 (PEEK 469/470, zerado no boot das ROMs A e B),
; file1 $01D7 (area livre $019B-$01FC; buffer de escrita de
; 14 B liberou os 2 B do contador)
; IOBUF $0280 (buffer de linha do editor, transiente), vars $00DC-$00EF
xfer_dir   equ $006F
star_flag  equ xfer_dir
cur_file   equ $003C
seq_slot   equ $003D
seq_newmode equ $00DF
in_len     equ $00E0
in_isstr   equ $00E1
in_varaddr equ $00E2
in_text    equ $00E4
in_want    equ $00E6
pn_dot     equ $00E8
hdr_start  equ $00E9
hdr_end    equ $00EB
load_len   equ $00ED
in_tmp     equ $006A
file_size  equ $0066
IOBUF      equ $0280
NAMEBUF    equ $01A5
cwd_path   equ $01B2
file1      equ $01D7
file2      equ $0040
fre_mode   equ $00DF
fre_err    equ $00E0
fre_cur    equ $00E1
fre_count  equ $00E2
fre_plen   equ $00E6
fre_frame  equ $00E8
fre_tmp    equ $00EB
fre_seq    equ $00EF
SDCOUNT2   equ $01D5
SDCOUNT3   equ $01D6
op_desc    equ $00E4
op_code    equ $00DF
op_res     equ $00E0
op_cur     equ $00E1
op_seq     equ $00E6
op_flags   equ $00E7
op_frame   equ $00E9
op_tmp     equ $00EB
op_tmp2    equ $00ED
op_size    equ $0066
mc_pat     equ $02A0
mc_str     equ $02A2
mc_plen    equ $02A4
mc_slen    equ $02A5
mc_p       equ $02A6
mc_s       equ $02A7
mc_star_p  equ $02A8
mc_star_s  equ $02A9
mc_width   equ $02AA
op_dotflag equ $02AB
op_extlen  equ $02AC
op_frame2  equ $02AD
'''
s = cut(s, '; ===== estado e buffers =====', 'drv_end:')
s = s.replace('drv_end:', state + 'drv_end:')
s = s.replace('in_tmp:    defb 0\n','')
s = s.replace('F_BUF    equ 22                 ; buffer de escrita (80 B)\nFILE_SZ  equ 102',
              'F_BUF    equ 22                 ; buffer de escrita (14 B)\nFILE_SZ  equ 36')
s = s.replace('cp IOBUF_SZ', 'cp IOBUF_SZ')
# org + gate equ
s = s.replace('drv_dispatch:',
              'disp_text equ $00CE\ndisp_sp equ $00D0\nSDFLAG equ $006C\nSDSTATE equ $006D\nSDRES equ $00F0\nSDERR equ $00F1\nSDCOUNT equ $00F2\nSDCOUNTH equ $00F3\ngate_b0 equ $FF9F\ngate_b1 equ $FFA5\ngate_tail equ $FFD5\nIOFUNC equ $02D1\nIOARG equ $02D2\nIOVAL equ $02D5\nSER_PUSHF equ $01FB\nSER_PUSHC equ $01FC\n        org $C000\n'
              '; entradas: drv_dispatch, drv_char, drv_pr_close\n'
              'drv_dispatch:', 1)
# SAVE*/LOAD*: push hl antes do FIND_VAR ficava na pilha e o RET
# final saltava p/ o texto tokenizado (0203) em vez do gate_ret.
s = s.replace('''        ld ($03AC),a            ; modo matriz p/ FIND_VAR
        push hl
        call $E484              ; FIND_VAR''',
'''        ld ($03AC),a            ; modo matriz p/ FIND_VAR
        call $E484              ; FIND_VAR''')
# Cabecalhos gerados: sem SDDRV.BIN/fita/magic (incorporado)
import re as _re
s = _re.sub(r'^; SDDRV\.BIN.*?como o CLEAR2\.\n', """; Driver CH376 (SD/FAT) incorporado na ROM B, banco 2 XIP
; ($C000), sempre disponivel: nada carrega de fita nem de
; arquivo do cartao, sem magic/checksum, sem controle de
; carregado. Estado/buffers em RAM de sistema (file1 $01D5,
; file2 $0040, IOBUF $0280), himem sempre no topo.
; PR#3/PR#4 = dois arquivos SD simultaneos (PR#0 tela,
; PR#1 impressora, PR#2 tela+impressora, PR#5 serial
; RS-232): SAVE "NOME" abre saida (PRINT/LIST gravam),
; LOAD "NOME" abre leitura (INPUT le). EXIT [N]: sem
; parametro fecha os dois arquivos e volta ao PR#0 sob
; PR#3/PR#4/PR#5 (sob PR#0/1/2 e o warm reset, que tambem
; fecha os dois); EXIT 0 fecha os dois sem warm, EXIT 3/4
; fecha so o do PR#3/PR#4 (expressao numerica; ver cmd_exit).
; Sem PR#3/PR#4/PR#5, SAVE/LOAD "NOME" gravam/carregam o
; programa. Com PR#5, PRINT/LIST vao p/ a serial e INPUT le
; dela (mesmo parser de campos); SAVE/LOAD "NOME" nao
; operam (codigo 3, BASIC continua).
; FRE(1)=arquivos no diretorio corrente, FRE(2)=slots
; PR#3/PR#4 abertos (0..2, sem cartao), FRE(3)=bytes
; livres, FRE(4)=arquivos recursivo; erro=-1 + PEEK(241).
; FRE(0)/FRE("")/outros valores: historico exato.
; B_EXT faixa SD $10-$20 (drv_bext): despachante unico so
; da ROM B, stub $C14E no banco 0; slot 1/2 = PR#3/PR#4,
; estado compartilhado com o BASIC. $21 KILL, $22 RENAME,
; $23 COPY, $24 MOVE, $25 consulta LIST com filtro (sem
; imprimir); comandos KILL/RENAME/COPY/MOVE (tokens
; $E9-$EC) e LIST string com filtro */? ou nome exato
; silencioso reusam os mesmos nucleos (op_*). Contador de
; arquivos = PEEK(240) (LIST/FRE(1) gravam, FRE(5) le);
; contador de bytes 32 bits = PEEK(242/243) +
; PEEK(469/470) altos (LIST/FRE(3) gravam).
; Portas CH376: $08 dados, $09 comando/status, polling.
""", s, flags=_re.S)
# file1 ($01D7) e file2 ($0040) nao sao contiguos: slot_ix original
# somava FILE_SZ ao file1 e o slot 2 caia na tabela de topicos
# ($01FB), quebrando PR#4/dois arquivos.
s = s.replace('''slot_ix:                        ; A=1/2 -> IX=arquivo; preserva BC/HL
        ld ix,file1
        dec a
        ret z
        ld de,FILE_SZ
        add ix,de
        ret''',
'''slot_ix:                        ; A=1/2 -> IX=arquivo; preserva BC/HL
        ld ix,file1
        dec a
        ret z
        ld ix,file2
        ret''')
# TLOAD: a troca p/ o banco 0 e o salto p/ $0200 vao num
# trampolim em RAM no proprio driver (cmd_tload): trocar o
# banco no meio do codigo do banco 2 executaria os bytes do
# banco 0 no mesmo endereco.
# Vetores de inteiros em RAM apontam p/ stubs residentes (banco 0):
# chamar $00B5/$0079 direto do banco 2 executava codigo do driver
# no endereco do stub (INPUT AB% travava). Callback via gate_b0.
s = s.replace('call $00B5', 'call cb_00B5')
s = s.replace('call $0079', 'call cb_0079')
# SYNCHK tem byte inline: nao passa pelo callback generico
s = s.replace("""        call $DC11              ; SYNCHK ','
        defb ','""", """        ld a,(hl)               ; SYNCHK ',' local
        cp ','
        jp nz,$D848             ; ?SN
        call $DDA0""")
# operadores V13-V20: pilha [gate][TYPE][operando][alvo $E2DF][...]
# rearranja p/ [TYPE][operando][gate_tail][alvo][dummy x3][...]
s = s.replace("""op_common:
        ld (OPID),a""", """op_common:
        ld (OPID),a
        inc sp
        inc sp
        inc sp
        inc sp
        inc sp
        inc sp                  ; descarta frame do gate
        ex af,af'
        pop af                  ; TYPE salvo
        ex af,af'
        exx
        pop de                  ; operando
        pop hl
        pop bc                  ; alvo $E2DF
        push bc                 ; dummy x3
        push bc
        push bc
        push bc                 ; alvo
        ld bc,@RET_CALLER@      ; gate_tail
        push bc
        push hl                 ; operando
        push de
        exx
        ex af,af'
        push af                 ; TYPE
        ex af,af'
        ld a,(OPID)""")
# $ED04 empilha FAC acima do endereco de retorno (EX (SP),HL):
# nao pode passar pelo callback generico; replica local no banco 3
s = s.replace('call $ED04', 'call fac_push_local')
s = s.replace('payload_code:', """payload_code:
fac_push_local:                 ; replica de $ED04 (pilha de operandos)
        ex de,hl
        ld hl,($03BF)
        ex (sp),hl
        push hl
        ld hl,($03C1)
        ex (sp),hl
        push hl
        ex de,hl
        ret""", 1)
# pn_fb: $EDF2 espera [sinal AF][retorno] na pilha; rearranja
# p/ [sinal][gate_tail][chamador][dummy x3]
s = s.replace("""pn_fb:  pop hl
        xor a
        ld (TYPE),a
        ld a,(hl)
        cp '-'
        push af
        jp $EDF2""", """pn_fb:  pop hl
        xor a
        ld (TYPE),a
        inc sp
        inc sp
        inc sp
        inc sp
        inc sp
        inc sp                  ; descarta frame do gate
        exx
        pop bc                  ; chamador
        push bc                 ; dummy x3
        push bc
        push bc
        push bc                 ; chamador (alvo)
        ld bc,@RET_CALLER@      ; gate_tail
        push bc
        exx
        ld a,(hl)
        cp '-'
        push af                 ; sinal p/ $EDF2
        di                      ; trampolim RAM: $EDF2 ve [sinal][gate_tail]
        ex af,af'
        exx
        ld hl,pn_tramp_template
        ld de,$00D2
        ld bc,13
        ldir
        exx
        ex af,af'
        jp $00D2
pn_tramp_template:              ; di/push af/xor/ld CURBANK/out/pop af/ei/jp $EDF2
        defb $F3,$F5,$AF,$32,$3B,$00,$D3,$0A,$F1,$FB,$C3,$F2,$ED""")
# op_push V11: pilha de operandos p/ recursao $E2D3; descarta frame
# do gate e volta ao banco 0 via trampolim RAM $00D2
s = s.replace("""op_push:                ; em $E32D
        push bc""", """op_push:                ; em $E32D
        inc sp
        inc sp
        inc sp
        inc sp
        inc sp
        inc sp                  ; descarta frame do gate
        push bc""")
s = s.replace("""        ld hl,($03A8)
        jp $E2D3""", """        ld hl,($03A8)
        di                      ; trampolim RAM $00D2: a troca de banco
        ex af,af'               ; tem de executar em RAM, senao a proxima
        exx                     ; instrucao vem do banco novo (errado)
        ld hl,op_tramp_template
        ld de,$00D2
        ld bc,13
        ldir
        exx
        ex af,af'
        jp $00D2
op_tramp_template:              ; di/push af/xor/ld CURBANK/out/pop af/ei/jp $E2D3
        defb $F3,$F5,$AF,$32,$3B,$00,$D3,$0A,$F1,$FB,$C3,$D3,$E2""")
s = s.replace('        jr in_next\n','        jp in_next\n')
s = s.replace('''in_next:
        ld hl,(in_text)''',
'''in_next_qty:                    ; volta da atribuicao de string
        pop hl                  ; in_text salvo na pilha
        ld (in_text),hl
in_next:
        ld hl,(in_text)''')
# in_assign_str continuacao: DFF2 (banco 0) retorna p/ trampolim
# RAM que volta ao banco 2/in_next. Fica em $00DF (scratch SD),
# nao em $02D0: INPUT A$,n>80 sobrescrevia os dados em IOBUF
# $0280 com o template. in_text vai salvo na pilha (o template
# cobre $00DF-$00EA) e in_next_qty restaura.
s = s.replace("""        ld hl,in_next
        push hl                 ; continuacao""",
"""        ld ix,(in_text)         ; salvos: template cobre $00DF-$00EA
        ld iy,(in_varaddr)
        di                      ; continuacao RAM $00DF -> banco 2
        ex af,af'
        exx
        ld hl,in_cont_template
        ld de,$00DF
        ld bc,12
        ldir
        exx
        ex af,af'
        push ix                 ; in_text salvo (template cobre)
        ld hl,$00DF
        push hl                 ; continuacao (trampolim RAM)
        jp in_assign_go
in_cont_template:               ; di/ld a,2/CURBANK/out/ei/jp in_next
        defb $F3,$3E,$02,$32,$3B,$00,$D3,$0A,$FB,$C3
        defw in_next_qty
in_assign_go:""")
# in_assign_str: $DFF2 espera [texto][in_next]; trampolim RAM
s = s.replace('''        ld hl,(in_text)
        push hl                 ; texto (L_DFF2 devolve em HL)
        ld hl,(in_varaddr)''',
'''        push ix                 ; texto (L_DFF2 devolve em HL)
        push iy
        pop hl                  ; in_varaddr salvo em IY''')
s = s.replace("""        jp $DFF2                ; atribuicao de string do LET/INPUT""",
"""        di                      ; trampolim RAM $00D2 -> $DFF2
        ex af,af'
        exx
        ld hl,in_tramp_template
        ld de,$00D2
        ld bc,13
        ldir
        exx
        ex af,af'
        jp $00D2
in_tramp_template:              ; di/push af/xor/CURBANK/out/pop/ei/jp
        defb $F3,$F5,$AF,$32,$3B,$00,$D3,$0A,$F1,$FB,$C3,$F2,$DF""")
# cmd_listfile: list_entry/$FFAA antigos nao existem; DEFB via
# callback e corpo DC52 alcancado desempilhando gates (gate_ret)
s = s.replace("""        call set_print_bit
        ld bc,$FFF0             ; list_entry comum no banco 0 (termina
        push bc                 ; no MAIN_LOOP, que limpa o bit PRINT)
        jp $FFAA                ; gate_ret: banco 0 + RET""",
"""        call set_print_bit
        call $DEFB              ; GET_LINENO via callback banco 0
        ld bc,$DC52             ; corpo CMD_LIST banco 0 (termina no
        push bc                 ; MAIN_LOOP, que limpa o bit PRINT)
        jp gate_tail            ; $FFD5 comum: banco 0, RET p/ DC52""")
# oc_float: operador original espera [FAC][retorno]; trampolim RAM
# p/ banco 0 com pilha [FAC][gate_tail][alvo][dummy x3]
s = s.replace("""        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        jp (hl)""", """        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a                  ; HL = operador original (banco 0)
        di
        ex af,af'
        exx
        ld hl,oc_tramp_template
        ld de,$00D2
        ld bc,13
        ldir
        exx
        ex af,af'
        ld ($00DD),hl           ; operando do JP no trampolim
        jp $00D2
oc_tramp_template:              ; di/push af/xor/ld CURBANK/out/pop af/ei/jp alvo
        defb $F3,$F5,$AF,$32,$3B,$00,$D3,$0A,$F1,$FB,$C3,$00,$00""")
s, stubs = callbacks(s, keep=(0xFF9F,))
s += stubs
write('driver_inc.asm', s)
print('driver_inc.asm', len(s.splitlines()), 'linhas')

# ---------------- texto (banco 2, apos o driver) ----------------
s = read('texto_orig.asm')
import re as _re2
s = _re2.sub(r'^; =+\n; TEXTO.*?; ROM; em grafico sem modo ativo, suprimem\.\n; =+\n', '; Texto COLUMN 80/32 incorporado na ROM B, banco 2 XIP\n; (apos o driver SD), sempre disponivel: nada carrega de\n; fita/SD, sem magic/checksum. Estado $019B-$01A4,\n; ACTMODE $006B, MODE $006E. USR livre.\n', s, flags=_re2.S)
s = s.replace('        org $b2f6', 'gate_b0 equ $FF9F\n        org @TX_BASE@')
# JOBM/cursor vetores apontam p/ stubs residentes (banco 0)
s = s.replace('ld hl,blink\n        ld ($0131),hl',
              'ld hl,@STUB_BLINK@\n        ld ($0131),hl')
s = s.replace('ld hl,cursor_show\n        ld ($00f7),hl',
              'ld hl,@STUB_SHOW@\n        ld ($00f7),hl')
s = s.replace('ld hl,cursor_hide\n        ld ($00f9),hl',
              'ld hl,@STUB_HIDE@\n        ld ($00f9),hl')
# ACTMODE/MODE fora do trampolim RAM $00D2-$00DE (sobrescrevia
# MODE/SDFLAG/SDSTATE/xfer: CLEAR2+PR#3 travava com MODE=251)
s = s.replace('MODE    equ $00db', 'MODE    equ $006e')
s = s.replace('ACTMODE equ $00d7', 'ACTMODE equ $006b')
# estado/magic finais viram EQU $019B-$01A4
s = cut(s, 'magic:', 'end_routine:')
s = s.replace('end_routine:', '''; estado em RAM de sistema $019B-$01A4 (sem baixar o himem)
state    equ $019B
col      equ $019B
row      equ $019C
esc      equ $019D
escrow   equ $019E
drawinv  equ $019F
curvis   equ $01A0
curdelta equ $01A1
blinkcnt equ $01A2
ncols    equ $01A3
nlines   equ $01A4
end_routine:''')
# Saltos tail p/ o banco 0 nao podem passar pelo callback (frame
# do gate na pilha): gate_tail descarta o frame e salta ao alvo
# com a pilha do chamador (preserva AF/HL, destroi BC/DE).
s = s.replace('''        pop af
        jp $d4ac                ; GR comum da ROM''',
'''        pop af
        ld bc,$d4ac             ; GR comum via gate_tail
        push bc
        jp $ffd5''')
s = s.replace('''        ld (row),a
        jp $e120''',
'''        ld (row),a
        ld bc,$e120             ; continuacao PRINT via gate_tail
        push bc
        jp $ffd5''')
s = s.replace('''        cp e
        jp c,$def6              ; E > ultima: erro''',
'''        cp e
        jr nc,vtab_ok
        ld bc,$def6             ; ?PI via gate_tail
        push bc
        jp $ffd5
vtab_ok:''')
s, stubs = callbacks(s, keep=(0xFF9F, 0xFFD5))
s += stubs
write('texto_inc.asm', s)
print('texto_inc.asm', len(s.splitlines()), 'linhas')

# ---------------- inteiros (banco 3) ----------------
s = read('inteiros_orig.asm')
import re as _re3
s = _re3.sub(r'^; Payload CLEAR2.*?quando TYPE>=2\n', '; Inteiros exatos AB% (int16) / AB! (int32) incorporados\n; na ROM B, banco 3 XIP ($C000), sempre disponiveis via\n; CLEAR2: nada carrega de fita/SD, sem magic/checksum.\n; TYPE $038C: 0 float, 1 string, 2 int16, 3 int32.\n; FAC $03BF: float MBF ou int32 cru quando TYPE>=2.\n', s, flags=_re3.S)
# remove tabela JP + magic; entradas sao os rotulos do codigo
s = cut(s, '        org $B88C', 'payload_code:')
s = s.replace('payload_code:', 'gate_b0 equ $FF9F\n        org $C000\npayload_code:')
# SYNCHK tem byte inline: nao passa pelo callback generico
s = s.replace("""        call $DC11
        defb $C6""", """        ld a,(hl)               ; SYNCHK '=' local
        cp $C6
        jp nz,$D848             ; ?SN
        call $DDA0""")
# operadores V13-V20: pilha [gate][TYPE][operando][alvo $E2DF][...]
# rearranja p/ [TYPE][operando][gate_tail][alvo][dummy x3][...]
s = s.replace("""op_common:
        ld (OPID),a""", """op_common:
        ld (OPID),a
        inc sp
        inc sp
        inc sp
        inc sp
        inc sp
        inc sp                  ; descarta frame do gate
        ex af,af'
        pop af                  ; TYPE salvo
        ex af,af'
        exx
        pop de                  ; operando
        pop hl
        pop bc                  ; alvo $E2DF
        push bc                 ; dummy x3
        push bc
        push bc
        push bc                 ; alvo
        ld bc,@RET_CALLER@      ; gate_tail
        push bc
        push hl                 ; operando
        push de
        exx
        ex af,af'
        push af                 ; TYPE
        ex af,af'
        ld a,(OPID)""")
# $ED04 empilha FAC acima do endereco de retorno (EX (SP),HL):
# nao pode passar pelo callback generico; replica local no banco 3
s = s.replace('call $ED04', 'call fac_push_local')
s = s.replace('payload_code:', """payload_code:
fac_push_local:                 ; replica de $ED04 (pilha de operandos)
        ex de,hl
        ld hl,($03BF)
        ex (sp),hl
        push hl
        ld hl,($03C1)
        ex (sp),hl
        push hl
        ex de,hl
        ret""", 1)
# pn_fb: $EDF2 espera [sinal AF][retorno] na pilha; rearranja
# p/ [sinal][gate_tail][chamador][dummy x3]
s = s.replace("""pn_fb:  pop hl
        xor a
        ld (TYPE),a
        ld a,(hl)
        cp '-'
        push af
        jp $EDF2""", """pn_fb:  pop hl
        xor a
        ld (TYPE),a
        inc sp
        inc sp
        inc sp
        inc sp
        inc sp
        inc sp                  ; descarta frame do gate
        exx
        pop bc                  ; chamador
        push bc                 ; dummy x3
        push bc
        push bc
        push bc                 ; chamador (alvo)
        ld bc,@RET_CALLER@      ; gate_tail
        push bc
        exx
        ld a,(hl)
        cp '-'
        push af                 ; sinal p/ $EDF2
        di                      ; trampolim RAM: $EDF2 ve [sinal][gate_tail]
        ex af,af'
        exx
        ld hl,pn_tramp_template
        ld de,$00D2
        ld bc,13
        ldir
        exx
        ex af,af'
        jp $00D2
pn_tramp_template:              ; di/push af/xor/ld CURBANK/out/pop af/ei/jp $EDF2
        defb $F3,$F5,$AF,$32,$3B,$00,$D3,$0A,$F1,$FB,$C3,$F2,$ED""")
# op_push V11: pilha de operandos p/ recursao $E2D3; descarta frame
# do gate e volta ao banco 0 via trampolim RAM $00D2
s = s.replace("""op_push:                ; em $E32D
        push bc""", """op_push:                ; em $E32D
        inc sp
        inc sp
        inc sp
        inc sp
        inc sp
        inc sp                  ; descarta frame do gate
        push bc""")
s = s.replace("""        ld hl,($03A8)
        jp $E2D3""", """        ld hl,($03A8)
        di                      ; trampolim RAM $00D2: a troca de banco
        ex af,af'               ; tem de executar em RAM, senao a proxima
        exx                     ; instrucao vem do banco novo (errado)
        ld hl,op_tramp_template
        ld de,$00D2
        ld bc,13
        ldir
        exx
        ex af,af'
        jp $00D2
op_tramp_template:              ; di/push af/xor/ld CURBANK/out/pop af/ei/jp $E2D3
        defb $F3,$F5,$AF,$32,$3B,$00,$D3,$0A,$F1,$FB,$C3,$D3,$E2
op_table_local:                 ; copia da tabela de operadores $D757:
        defb 121                ; HL chega apontando p/ ela (banco 0),
        defw $0097              ; mas a leitura e no banco 3, sem copia
        defb 121                ; do banco 0: traduz o endereco p/ ca
        defw $009A
        defb 124
        defw $009D
        defb 124
        defw $00A0
        defb 127
        defw $00A3
        defb 80
        defw $00A6
        defb 70
        defw $00A9""")
# op_push le o vetor do operador da tabela $D757 via HL: traduz
# HL p/ a copia local antes de ler (banco 3 nao tem copia do 0)
s = s.replace("""        ld e,b
        ld d,c
        ld c,(hl)
        inc hl
        ld b,(hl)
        inc hl
        push bc
        ld hl,($03A8)""", """        ld e,b
        ld d,c
        push af
        ld a,h
        cp $E4                  ; relacional: HL=$E412, vetor V20
        jr z,op_rel_vec
        pop af
        push de
        ld de,op_table_local-$D757
        add hl,de               ; tabela local, nao a do banco 0
        pop de
        ld c,(hl)
        inc hl
        ld b,(hl)
        inc hl
        jr op_push_bc
op_rel_vec:
        pop af
        ld bc,$00AC
op_push_bc:
        push bc
        ld hl,($03A8)""")
# let_str: $DFF2 espera [texto][gate_tail][chamador]; trampolim RAM
s = s.replace("""        jr z,let_tm
        jp $DFF2""",
"""        jr z,let_tm
        di                      ; trampolim RAM $00D2 -> $DFF2
        ex af,af'
        exx
        ld hl,let_tramp_template
        ld de,$00D2
        ld bc,13
        ldir
        exx
        ex af,af'
        jp $00D2
let_tramp_template:             ; di/push af/xor/CURBANK/out/pop/ei/jp
        defb $F3,$F5,$AF,$32,$3B,$00,$D3,$0A,$F1,$FB,$C3,$F2,$DF""")
# oc_float: operador original espera [FAC][retorno]; trampolim RAM
# p/ banco 0 com pilha [FAC][gate_tail][alvo][dummy x3]
s = s.replace("""        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        jp (hl)""", """        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a                  ; HL = operador original (banco 0)
        di
        ex af,af'
        exx
        ld hl,oc_tramp_template
        ld de,$00D2
        ld bc,13
        ldir
        exx
        ex af,af'
        ld ($00DD),hl           ; operando do JP no trampolim
        jp $00D2
oc_tramp_template:              ; di/push af/xor/ld CURBANK/out/pop af/ei/jp alvo
        defb $F3,$F5,$AF,$32,$3B,$00,$D3,$0A,$F1,$FB,$C3,$00,$00""")
# func_tramp reescrito (indices da tabela $D561: 0 SGN ..
# 12 SIN, 13 TAN, 16 LEN, 17 STR$, 18 VAL, 19 ASC, 20 CHR$,
# 21 LEFT$, 22 RIGHT$, 23 MID$):
# - resultado numerico com arg numerico inteiro promove p/
#   float (inclusive SIN/TAN/CHR$, que a excecao antiga
#   >=16/12/13 deixava com o FAC inteiro cru: CHR$(65) dava
#   o caractere 0 e SIN(0) um numero enorme);
# - LEN/VAL/ASC (arg string): TYPE=0 na entrada (VAL
#   sobrescreve com 3 no inteiro exato), p/ o resultado
#   numerico nao herdar o TYPE do argumento;
# - STR$ nao converte (inteiro exato no print_tramp);
# - resultado string (STR$/CHR$/LEFT$/RIGHT$/MID$): TYPE
#   tem de virar 1 na saida, senao concatenacao como
#   operando direito ("N="+STR$(42)), LEN(STR$(42)) e
#   relacional com literal quebram no check_string/TYPE>=2
#   herdado do argumento inteiro. Como o handler retorna
#   pelo $E714 desempilhando o texto, insere-se o
#   str_type_tramp ($F6C1, banco 0, tokext0.asm) abaixo do
#   texto (1 arg) ou do descritor (varios args: o
#   EX (SP),HL do handler poe o texto sobre ele), e o
#   $E714 retorna ao trampolim, que poe TYPE=1 e retorna
#   ao chamador com AF/BC/DE/HL intactos.
# - a funcao tem de ver a pilha original do despacho
#   (1 arg: [$E38D][texto]; varios args: [texto][descritor],
#   mais o trampolim inserido abaixo), pois funcoes de
#   string nao retornam pelo $E38D: STR$/CHR$ fazem POP BC
#   (descartam o $E38D) e LEFT$/RIGHT$/MID$ trocam o topo
#   com EX (SP),HL. Frame de gate sobre essa pilha fazia o
#   POP/EX pegar o gate_ret/banco e o $E714 retornar p/
#   endereco errado (imprimia e nao voltava ao prompt).
#   Como a funcao e o chamador sao do banco 0, nao ha
#   retorno ao banco 3: basta voltar ao banco 0 pelo
#   gate_tail (func_entry ja descartou o frame do gate e o
#   $E3D3). gate_tail preserva AF/BC/DE/HL principais.
assert """func_tramp:
        push hl
        ld a,l
        rra
        ld (SIGNB),a
        pop hl
        ld a,(TYPE)
        cp 2
        jr c,ft_go
        ld a,(SIGNB)
        cp 12
        jr z,ft_go
        cp 13
        jr z,ft_go
        cp 16
        jr nc,ft_go
        push hl
        call int2float_if
        pop hl
ft_go:  ld bc,$D561
        jp $E3D3""" in s
s = s.replace("""func_tramp:
        push hl
        ld a,l
        rra
        ld (SIGNB),a
        pop hl
        ld a,(TYPE)
        cp 2
        jr c,ft_go
        ld a,(SIGNB)
        cp 12
        jr z,ft_go
        cp 13
        jr z,ft_go
        cp 16
        jr nc,ft_go
        push hl
        call int2float_if
        pop hl
ft_go:  ld bc,$D561
        jp $E3D3""", """func_tramp:
        push hl
        ld a,l
        rra
        ld (SIGNB),a            ; indice da funcao
        pop hl                  ; HL = 2*indice
        ld a,(SIGNB)
        cp 17
        jr z,ft_single          ; STR$: exato, sem converter
        cp 20
        jr c,ft_numeric         ; 0-16,18,19: resultado numerico
        jr z,ft_chr             ; CHR$
        jr ft_multi             ; LEFT$/RIGHT$/MID$
ft_numeric:
        cp 16
        jr z,ft_num0            ; LEN
        cp 18
        jr z,ft_num0            ; VAL
        cp 19
        jr z,ft_num0            ; ASC
        push hl                 ; arg inteiro promove p/ float
        call int2float_if
        pop hl
        jr ft_go
ft_num0:
        xor a
        ld (TYPE),a
        jr ft_go
ft_chr:
        push hl                 ; arg inteiro promove p/ float
        call int2float_if
        pop hl
ft_single:                      ; pilha [$E38D][texto][chamador]
        exx
        pop bc                  ; $E38D
        pop de                  ; texto
        ld hl,$F6C1             ; str_type_tramp (banco 0)
        push hl                 ; abaixo do texto
        push de
        push bc
        exx
        jr ft_go
ft_multi:                       ; pilha [texto][descritor][chamador]
        exx
        pop bc                  ; texto
        pop de                  ; descritor
        ld hl,$F6C1             ; str_type_tramp (banco 0)
        push hl                 ; abaixo do descritor
        push de
        push bc
        exx
ft_go:  ld bc,$D561
        exx
        push bc                 ; dummy x3 p/ o gate_tail
        push bc
        push bc
        ld bc,$E3D3
        push bc                 ; alvo do gate_tail
        exx
        jp @RET_CALLER@         ; gate_tail: banco 0, RET p/ $E3D3
                                ; com a pilha original do despacho""")
# gc_simple (string): $E7D8 manipula a pilha do GC (POP HL /
# EX (SP),HL); com o frame do gate sobre ela, corrompe o retorno.
# Descarta o frame via gate_tail e roda $E7D8 no banco 0 com a
# pilha original do GC, retornando p/ $E7A7. AF (S=1) preservado.
assert """        or a            ; S=1 p/ o RET P de $E7D8 (string)
        jp $E7D8""" in s
s = s.replace("""        or a            ; S=1 p/ o RET P de $E7D8 (string)
        jp $E7D8""", """        or a            ; S=1 p/ o RET P de $E7D8 (string)
        ld bc,$E7D8
        push bc         ; alvo p/ o gate_tail
        jp @RET_CALLER@ ; descarta frame do gate: $E7D8 no banco 0
                                ; com a pilha original do GC""")
# offset_scale: o original desempilha a base do array (POP BC);
# com o frame do gate sobre a pilha, pegava o gate_ret como base
# e o JP $E600 retornava no banco 3. Descarta o frame, replica
# $E600 (DE=elemento, HL=($03B1)) e volta ao chamador no banco 0
# via gate_tail. AF/BC principais preservados.
assert """offset_scale:           ; em $E5FC, HL indice, pilha base
        push af
        add hl,hl
        ld a,(TYPE)
        cp 2
        jr z,os_done
        add hl,hl
os_done:
        pop af
        pop bc
        add hl,bc
        jp $E600""" in s
s = s.replace("""offset_scale:           ; em $E5FC, HL indice, pilha base
        push af
        add hl,hl
        ld a,(TYPE)
        cp 2
        jr z,os_done
        add hl,hl
os_done:
        pop af
        pop bc
        add hl,bc
        jp $E600""", """offset_scale:           ; em $E5FC, HL indice, pilha base
        inc sp
        inc sp
        inc sp
        inc sp
        inc sp
        inc sp                  ; descarta frame do gate
        push af
        add hl,hl
        ld a,(TYPE)
        cp 2
        jr z,os_done
        add hl,hl
os_done:
        pop af
        pop bc                  ; base do array
        add hl,bc
        ex de,hl                ; DE = elemento (como $E600)
        ld hl,($03B1)           ; texto (como $E600)
        exx
        pop bc                  ; retorno do chamador (banco 0)
        push bc                 ; dummy x3 p/ gate_tail
        push bc
        push bc
        push bc                 ; alvo
        ld bc,@RET_CALLER@      ; gate_tail
        push bc
        exx
        ret                     ; gate_tail -> chamador no banco 0""")
s, stubs = callbacks(s, keep=(0xFF9F,))
s += '''
; ativacao: copia vetores p/ $0070 (stubs residentes banco 0)
int_activate:
        ld hl,int_stub_table
        ld de,$0070
        ld b,30
ia_lp:
        ld a,$C3
        ld (de),a
        inc de
        ldi
        ldi
        djnz ia_lp
        ld a,1
        ld ($00CA),a
        ret
int_stub_table:
''' + ''.join(f'        defw @STUB_INT{i}@\n' for i in range(30))
s += stubs
s = s.replace('''let_dispatch:
        pop de
        ld a,e
        cp $DA
        jp z,let_body
        push de
        jp defn_param''','''let_dispatch:
        pop de                  ; gate_ret
        pop de                  ; banco anterior
        pop de                  ; retorno do stub residente
        pop de                  ; $DFDA (LET) ou retorno DEF FN
        ld a,e
        cp $DA
        jr z,let_go
        exx
        ld de,@RET_CALLER@      ; gate_tail (bloco comum)
        push de                 ; dummy x3 p/ gate_tail
        push de
        push de
        exx
        push de                 ; retorno DEF FN (alvo)
        exx
        push de                 ; gate_tail
        exx
        jp defn_param
let_go:                         ; pilha: [$DD4E despachante][...]
        exx
        pop de                  ; alvo $DD4E
        push bc                 ; dummy x3
        push bc
        push bc
        push de                 ; alvo
        ld de,@RET_CALLER@
        push de                 ; gate_tail
        exx
        jp let_body''')
s = s.replace('''store_dispatch:
        pop de
        push de
        ld a,e''','''store_dispatch:
        pop de                  ; gate_ret
        pop de                  ; banco anterior
        pop de                  ; retorno do stub residente
        pop de                  ; retorno do chamador
        ld a,e
        exx
        ld de,@RET_CALLER@      ; gate_tail
        push de                 ; dummy x3
        push de
        push de
        exx
        push de                 ; retorno do chamador (alvo)
        exx
        push de                 ; gate_tail
        exx''')
# eval/e51d: insere [gate_tail][retorno real][dummy x3]
# acima dos operandos, preservando registradores principais
# (alternativos sao scratch do gate). error_entry mantem INC SP x6: o handler de erro
# reinicia pilha/banco via callback.
# func_entry: descarta o frame do gate (3 palavras) e o
# retorno $E3D3 do CALL ao vetor 24, deixando a pilha
# original do despacho de funcoes (ver ft_go acima): sem
# frame sobre ela, funcoes numericas retornam pelo $E38D e
# as de string pelo POP BC/EX (SP),HL + $E714, como na ROM
# original e na ROM A.
assert '''func_entry:
        inc sp
        inc sp
        jp func_tramp''' in s
s = s.replace('''func_entry:
        inc sp
        inc sp
        jp func_tramp''',
'''func_entry:
        inc sp
        inc sp
        inc sp
        inc sp
        inc sp
        inc sp                  ; descarta frame do gate
        inc sp
        inc sp                  ; descarta retorno $E3D3
        jp func_tramp''')
for _entry in ('eval_entry','e51d_entry'):
    _old = _entry + ':\n        inc sp\n        inc sp\n        jp '
    _new = (_entry + ':\n        inc sp\n        inc sp\n        inc sp\n'
            '        inc sp\n        inc sp\n        inc sp\n'
            '        exx\n        pop de\n        push bc\n        push bc\n'
            '        push bc\n        push de\n'
            '        ld de,@RET_CALLER@\n        push de\n        exx\n        jp ')
    assert _old in s, _entry
    s = s.replace(_old, _new)
s = s.replace('''error_entry:
        inc sp
        inc sp
        jp ''','''error_entry:
        inc sp
        inc sp
        inc sp
        inc sp
        inc sp
        inc sp
        jp ''')
write('inteiros_inc.asm', s)
print('inteiros_inc.asm', len(s.splitlines()), 'linhas')
