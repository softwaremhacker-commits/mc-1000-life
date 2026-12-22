#!/usr/bin/env python3
"""Build PL48 incorporada: 27C512 64 KiB, 4 bancos paginados.
Banco 0 MC-1000B principal+DEBUG, 1 extensao SD, 2 driver SD +
texto XIP, 3 inteiros XIP. Bloco comum $FF9F-$FFFF identico nos
4 bancos; gate generico CALL/DW alvo/DB banco, pilha de bancos.
Nada carrega de fita/SD p/ CLEAR2/COLUMN/driver.

Sem argumentos: imagem da placa com cristal UART de 1,8432 MHz
(pl48-27c512.bin). Com --revc: imagem da placa rev C, cristal
UART de 11,0592 MHz (pl48-rom-b.bin), gerada da mesma base com
o unico ajuste de divisores x6 em io_inc.asm (variante gerada
io_inc_revc.asm; ver secao 0). As imagens nao se misturam.
Banco 0 com o pacote in-place da ROM T (21/12/2026,
correcoes/opt-ab), preservando cartao MC6845, PR#1/PR#2
e teclado sem rareamento."""
import binascii, hashlib, os, re, shutil, subprocess, sys, zipfile
sys.path.insert(0, os.path.expanduser(
    '~/workspace/projects/mc1000-rom-analise/correcoes/opt-ab'))
import opt_ab
assert sys.argv[1:] in ([], ['--revc']), sys.argv[1:]
REVC = sys.argv[1:] == ['--revc']
IMG_NAME = 'pl48-rom-b.bin' if REVC else 'pl48-27c512.bin'
HERE = os.path.dirname(os.path.abspath(__file__))
CORR = os.path.expanduser('~/workspace/projects/mc1000-rom-analise/correcoes')
CLEAR2 = os.path.join(CORR, 'clear2')
TOOLS = os.path.expanduser('~/workspace/projects/freeway-mc1000/tools/z88dk/bin')
ASM = f'{TOOLS}/z88dk-z80asm'
YOUR = os.path.expanduser('~/workspace/your_files')
INT_ENTRIES = ['parse_suffix','var_create','let_dispatch','store_dispatch',
 'alloc_size','array_found','offset_scale','gc_simple','gc_array',
 'primary_clear','eval_entry','op_push','check_numeric','op_add','op_sub',
 'op_mul','op_div','op_pow','op_and','op_or','op_rel','neg_tramp',
 'print_tramp','parse_num','func_entry','next_load','next_add',
 'error_entry','e51d_entry','check_string']
def run(*args):
    print('+', ' '.join(args)); subprocess.run(args, check=True, cwd=HERE)
def labels(mapfile):
    out = {}
    for line in open(os.path.join(HERE, mapfile)):
        m = re.match(r'^(\w+)\s+= \$([0-9A-Fa-f]+)', line)
        if m: out[m.group(1)] = int(m.group(2), 16)
    return out
def jp(a): return bytes([0xC3, a & 0xFF, a >> 8])
def call(a): return bytes([0xCD, a & 0xFF, a >> 8])
def fill(src, subs, out):
    for k, v in subs.items():
        src = src.replace('@%s@' % k, '$%04X' % v)
    assert '@' not in src, [l for l in src.splitlines() if '@' in l][:5]
    open(os.path.join(HERE, out), 'w').write(src)

run('python3', 'transform.py')
# 0) E/S banco 1 (Centronics/UART/PS2, org $C000)
IO_DIR = os.path.expanduser('~/workspace/projects/pl48-io')
if REVC:
    # Variante rev C (cristal UART 11,0592 MHz = 6 x 1,8432):
    # gerada de io_inc.asm por substituicoes exatas, cada uma
    # conferida como unica; io_inc.asm vigente nao e alterado.
    # Divisores da tabela x6, padrao 9600 12->72 nos dois
    # pontos de init (uart_ensure e fn_io_init) e funcao 20
    # preservando a unidade externa (divisor como para
    # 1,8432 MHz em IOVAL/IOVAL2) multiplicando por 6 so no
    # divisor interno (+6 B de E/S).
    io_src = open(f'{IO_DIR}/io_inc.asm').read()
    for old, new in [
        ('; cristal 1,8432 MHz: baud = 1843200/(16*divisor), exatos\n'
         'baud_table:\n'
         '        defw 384,192,96,48,24,12,6,3,2,1',
         '; cristal 11,0592 MHz (rev C): baud = 11059200/(16*divisor),\n'
         '; exatos; divisores x6 em relacao ao cristal de 1,8432 MHz\n'
         'baud_table:\n'
         '        defw 2304,1152,576,288,144,72,36,18,12,6'),
        ('        ld a,d\n'
         '        ld (IOVAL2),a\n'
         '        jp uart_init_div',
         '        ld a,d\n'
         '        ld (IOVAL2),a   ; unidade externa (1,8432 MHz)\n'
         '        ld h,d          ; rev C: divisor interno x6\n'
         '        ld l,e\n'
         '        add hl,hl       ; 2x\n'
         '        add hl,de       ; 3x\n'
         '        add hl,hl       ; 6x\n'
         '        ex de,hl\n'
         '        jp uart_init_div'),
        ('        ld de,12                ; padrao 9600 8N1',
         '        ld de,72                ; padrao 9600 8N1 (rev C)'),
        ('        push af\n'
         '        ld de,12\n'
         '        call uart_init_div',
         '        push af\n'
         '        ld de,72                ; 9600 (rev C)\n'
         '        call uart_init_div'),
    ]:
        assert io_src.count(old) == 1, old
        io_src = io_src.replace(old, new)
    io_src = ('; GERADO por build_inc.py --revc a partir de\n'
              '; ../pl48-io/io_inc.asm (cristal UART 11,0592 MHz,\n'
              '; divisores x6). Nao editar: editar io_inc.asm.\n'
              + io_src)
    open(f'{HERE}/io_inc_revc.asm', 'w').write(io_src)
    run(ASM, '-b', '-l', '-m', '-s', f'-o={HERE}/io_inc_revc.bin',
        f'{HERE}/io_inc_revc.asm')
    iolab = labels('io_inc_revc.map')
    io = open(f'{HERE}/io_inc_revc.bin', 'rb').read()
else:
    run(ASM, '-b', '-l', '-m', '-s', f'-o={IO_DIR}/io_inc.bin',
        f'{IO_DIR}/io_inc.asm')
    iolab = labels('../pl48-io/io_inc.map')
    io = open(f'{IO_DIR}/io_inc.bin', 'rb').read()
assert iolab['io_entry'] == 0xC000
assert 0xC000 + len(io) <= 0xF1BD, 'E/S invadiu bootstrap banco1'
print(f'E/S banco1: {len(io)} B $C000-${0xC000+len(io)-1:04X}')
# 1) driver banco 2
run(ASM, '-b', '-l', '-m', '-s', '-o=driver_inc.bin', 'driver_inc.asm')
dlab = labels('driver_inc.map')
drv = open(f'{HERE}/driver_inc.bin', 'rb').read()
TX_BASE = 0xC000 + len(drv)
print(f'driver banco2: {len(drv)} B $C000-${TX_BASE-1:04X}')
# 2) residente provisorio p/ enderecos dos stubs
res_src = open(f'{HERE}/residente8.asm').read()
dummy = {m: 0xC000 for m in re.findall(r'@(\w+)@', res_src)}
fill(res_src, dummy, 'residente8_tmp.asm')
run(ASM, '-b', '-l', '-m', '-s', '-o=residente8_tmp.bin', 'residente8_tmp.asm')
rlab = labels('residente8_tmp.map')
# 3) texto banco 2 apos o driver
tx_src = open(f'{HERE}/texto_inc.asm').read()
fill(tx_src, {'TX_BASE': TX_BASE, 'STUB_BLINK': rlab['stub_tx_blink'],
              'STUB_SHOW': rlab['stub_tx_show'],
              'STUB_HIDE': rlab['stub_tx_hide'],
              'STUB_RET': rlab['gr_ret_res']}, 'texto_gen.asm')
run(ASM, '-b', '-l', '-m', '-s', '-o=texto_inc.bin', 'texto_gen.asm')
tlab = labels('texto_inc.map')
tx = open(f'{HERE}/texto_inc.bin', 'rb').read()
print(f'texto banco2: {len(tx)} B ${TX_BASE:04X}-${TX_BASE+len(tx)-1:04X}')
assert TX_BASE + len(tx) <= 0xFF9F
# 4) inteiros banco 3
int_src = open(f'{HERE}/inteiros_inc.asm').read()
fill(int_src, {**{f'STUB_INT{i}': rlab[f'stub_int{i}'] for i in range(30)},
               'RET_CALLER': rlab['gate_tail'], 'OP_E2D3': 0xE2D3},
     'inteiros_gen.asm')
run(ASM, '-b', '-l', '-m', '-s', '-o=inteiros_inc.bin', 'inteiros_gen.asm')
ilab = labels('inteiros_inc.map')
inte = open(f'{HERE}/inteiros_inc.bin', 'rb').read()
print(f'inteiros banco3: {len(inte)} B $C000-${0xC000+len(inte)-1:04X}')
assert 0xC000 + len(inte) <= 0xFF9F
# 5) bootstrap banco 1
boot_src = open(f'{HERE}/bootstrap_inc.asm').read()
vecs = [rlab['suffix_stub'], 0xE395, 0xE484, 0xED2B,
        rlab['alloc_stub'], rlab['array_stub'], rlab['offset_stub'],
        0xE7D8, 0xED22, rlab['primary_stub'], 0xE2D0, rlab['oppush_stub'],
        0xE2BF, 0xEE72, 0xEA95, 0xEBCD, 0xEC2B, 0xEF8A, 0xE3DA, 0xE3D9,
        0xE414, rlab['neg_stub'], 0xEE96, 0xEDEF, rlab['func_stub'],
        0xED11, 0xEA8C, 0xD9C7, 0xEAFE, 0xE2C0]
boot_subs = {f'VEC{i}': v for i, v in enumerate(vecs)}
boot_subs.update({'DRV_DISPATCH': dlab['drv_dispatch'],
                'DRV_CHAR': dlab['drv_char'],
                'DRV_PR_CLOSE': dlab['drv_pr_close'],
                'DRV_BEXT': dlab['drv_bext'],
                'TX_BEXT': tlab['tx_bext'],
                'INT_BEXT': ilab['int_bext'],
                'GATE_TAIL': rlab['gate_tail'], 'GATE_B2': rlab['gate_b2'],
                'IRQ_GATE': rlab['irq_gate'],
                'TX_DEACTIVATE': tlab['deactivate'], 'TX_ACTIVATE': tlab['activate'],
                'STUB_TX_GR': rlab['stub_tx_gr'],
                'DO_CLEAR2': rlab['do_clear2'],
                'LIST_PRINT_RAM': rlab['list_print_ram']})
fill(boot_src, boot_subs, 'bootstrap_gen.asm')
run(ASM, '-b', '-l', '-m', '-s', '-o=bootstrap_inc.bin', 'bootstrap_gen.asm')
blab = labels('bootstrap_inc.map')
boot = open(f'{HERE}/bootstrap_inc.bin', 'rb').read()
boot_b = open(f'{HERE}/bootstrap_inc_boot2.bin', 'rb').read()
tokext = open(f'{HERE}/bootstrap_inc_tokext.bin', 'rb').read()
assert blab['tok_match'] == 0xD000
assert 0xC000 + len(io) <= 0xD000, 'E/S invadiu tokext banco1'
assert 0xD000 + len(tokext) <= 0xF1BD, 'tokext invadiu bootstrap banco1'
print(f'tokens $E0-$EC + exit_hook + B_EXT banco1: {len(tokext)} B $D000-${0xD000+len(tokext)-1:04X}')
BOOT_ADDR, BOOT2 = 0xF1BD, 0xF626
boot_a = boot[:0xF563-BOOT_ADDR].rstrip(b'\x00')
assert len(boot) == len(boot_a), 'bootstrap invadiu trampolins'
assert len(boot_a) <= 0xF563-BOOT_ADDR and len(boot_b) <= 0xF8AF-BOOT2
print(f'bootstrap banco1: {len(boot_a)}+{len(boot_b)} B folga '
      f'{0xF563-BOOT_ADDR-len(boot_a)}+{0xF8AF-BOOT2-len(boot_b)}')
# 6) residente final
subs = {}
for name, lab in [('INIT','init_handler'),('SAVE','save_hook'),
 ('LOAD','load_hook'),('LIST','list_hook'),('TLOAD','tload_hook'),
 ('PR','pr_hook'),('MAIN','main_pr'),
 ('PRINT','print_hook'),('INPUT','input_hook'),('EXIT','exit_hook'),
 ('ERR','err_hook'),('WARM','warm_hook'),
 ('LISTEXT','list_ext'),
 ('DEBUG','debug_hook'),('DEBUG_EXIT','debug_exit_hook'),
 ('LINEINPUT','lineinput_hook')]:
    subs['B1_'+name] = blab[lab]
for name, lab in [('INSTALL','install'),('DEACTIVATE','deactivate'),
 ('ACTIVATE','activate'),('PUTCHAR','putchar_print'),('VTAB','vtab'),
 ('BLINK','blink'),('SHOW','cursor_show'),('HIDE','cursor_hide'),
 ('GR','gr_chk')]:
    subs['TX_'+name] = tlab[lab]
for i, lab in enumerate(INT_ENTRIES):
    subs[f'INT{i}'] = ilab[lab]
subs['INT_ACTIVATE'] = ilab['int_activate']
subs['DRV_CHAR'] = dlab['drv_char']
subs['B1_IO'] = iolab['io_entry']
subs['B1_BEXT'] = blab['bext_dispatch']
fill(res_src, subs, 'residente8_gen.asm')
run(ASM, '-b', '-l', '-m', '-s', '-o=residente8.bin', 'residente8_gen.asm')
rlab = labels('residente8.map')
assert rlab['gate_b0'] == 0xFF9F
assert rlab['stub_bext'] == 0xC14E, hex(rlab['stub_bext'])
# 7) ganchos/stubs de tokens novos no banco 0 (areas do
# circle_check textual e dos desvios por digito GR6/HGR2/COLOR2)
tok0_src = open(f'{HERE}/tokext0.asm').read()
fill(tok0_src, {'TOK_MATCH': blab['tok_match'],
                'TOK_DISPATCH': blab['tok_dispatch'],
                'PRIM_BODY': blab['prim_body'],
                'STUB_TX_GR': rlab['stub_tx_gr']}, 'tokext0_gen.asm')
run(ASM, '-b', '-l', '-m', '-s', '-o=tokext0.bin', 'tokext0_gen.asm')
t0lab = labels('tokext0.map')
assert t0lab['tokz_stub'] == 0xF6D1 and t0lab['gr_handler'] == 0xF626
assert t0lab['let_bypass'] == 0xF631 and t0lab['color_handler'] == 0xF68B
assert t0lab['circle_term'] == 0xF682 and t0lab['hgr_handler'] == 0xF6B6
assert t0lab['str_type_tramp'] == 0xF6C1  # func_tramp (banco 3) insere na pilha
assert t0lab['prim_stub'] == 0xF638  # stub do primario (INKEY$) na sobra do grpatch
TOK0 = [('tokz',0xF6D1,0xF6FE,
         'e511f8f606061abec2f4f6132310f77efe20c2eaf623c3e0f6fe28c2f4f6d1d1c3fef6e1c37600434952434c45'),
        ('grpatch',0xF626,0xF63E,'fe36280bfe3a2802b7c03e01c3acd4cda0ddc03e03c3acd4'),
        ('colorpatch',0xF682,0xF68E,'fe322007cda0dd3e011801af'),
        ('hgrpatch',0xF6B6,0xF6C9,'fe32280afe3a2802b7c03e011805cda0ddc0af')]

rom = bytearray(open(f'{CLEAR2}/mc1000a-clear2-16k.bin', 'rb').read())
assert len(rom) == 16384
def apply(addr, new, note, expect=None, target=None):
    t = rom if target is None else target
    off = addr - 0xC000
    cur = bytes(t[off:off+len(new)])
    if expect is not None:
        assert cur == expect, (note, hex(addr), cur.hex(), expect.hex())
    t[off:off+len(new)] = new
    print(f'  ${addr:04X} {len(new):4d}B {note}')
FRAGS = [('frag_init',0xFF9F,97),('frag_check',0xF8AF,81),('frag_parse',0xFCB5,75),
 ('frag_cont',0xCC2C,80),('frag_func',0xCC7C,5),('frag_val',0xCC81,57),
 ('frag_act',0xCF41,53),('frag_warm',0xDB30,12),('frag_wcstore',0xEA18,5),
 ('frag_col80',0xC271,53),('frag_set',0xC23D,27),('frag_init2',0xC13A,26),
 ('frag_txtab',0xD386,17),('frag_inttab',0xEE7A,9),('frag_stubs1',0xCCDA,37),
 ('frag_stubs2',0xC0FF,32),('frag_stubs3',0xCAE2,30),('frag_warm2',0xCCBD,26),
 ('frag_cap',0xC19B,15),('frag_capb',0xC1B8,12),('frag_pn',0xE4AC,11),
 ('frag_pnb',0xD52B,13),('frag_acttx',0xC0CE,12),('frag_prim',0xE701,7),
 ('frag_text',0xC2A6,15),('frag_setcommon',0xC59D,13)]
total = cap_total = 0
for name, addr, cap in FRAGS:
    d = open(f'{HERE}/residente8_{name}.bin', 'rb').read()
    assert len(d) <= cap, (name, len(d), cap)
    apply(addr, d, f'{name} (sobra {cap-len(d)})')
    total += len(d); cap_total += cap
common_len = len(open(f'{HERE}/residente8_frag_init.bin','rb').read())
print(f'residente8: {total} B de {cap_total} folga {cap_total-total}; '
      f'bloco comum {common_len} B de 97')
for name, addr, end, expect in TOK0:
    d = open(f'{HERE}/tokext0_{name}.bin', 'rb').read()
    assert addr + len(d) <= end, (name, len(d), end - addr)
    apply(addr, d + b'\xff' * (end - addr - len(d)),
          f'tokext0 {name} ({len(d)}B, livre {end-addr-len(d)})',
          bytes.fromhex(expect))
S = {n: rlab['stub_'+n] for n in
     ['init','save','load','list','tload','pr','char','main','print',
      'input','exit','err','warm','debug','lineinput']}
HOOKS = [
 (0xD508, bytes([0xCA])+rlab['col80'].to_bytes(2,'little'), 'caaad3','COLUMN80'),
 (0xD516, jp(rlab['col32']), 'af18f4','COLUMN32'),
 (0xC897, jp(rlab['putchar_stub']), 'e5d5c5','PUTCHAR'),
 (0xE13A, jp(rlab['vtab_stub']), '43cd27','VTAB'),
 (0xD48C, jp(rlab['home_stub']), 'c0e5cd','HOME'),
 (0xD462, jp(rlab['text_stub']), 'c0af32','TEXT'),
 (0xD222, jp(0xF5EC), 'c03e01','SLOW'),
 (0xCFCE, jp(0xFBE4), 'c8e53a','SOUND'),
 (0xCF3A, jp(0xFF89), '324203','WIDTH'),
 (0xCEAE, bytes(3), '325303','paleta NOP'),
 (0xE9AA, jp(S['save']), 'fe2a20','SAVE gate'),
 (0xEA1D, jp(S['load']), 'fe2a20','LOAD gate'),
 (0xDC4F, jp(S['list']), 'cdfbde','LIST gate'),
 (0xD519, jp(S['tload']), 'c0c354','TLOAD gate'),
 (0xD49C, jp(S['pr']), '2bcda0','PR gate'),
 (0xF1A8, call(S['char']), '3a2801','CHAR gate F1A8'),
 (0xF1AE, b'\x00\x00\x00', 'cdcbc0','CHAR printer no hook'),
 (0xD898, call(S['main']), 'cd93d4','MAIN gate'),
 (0xD719, S['print'].to_bytes(2,'little'), '6de0','PRINT gate'),
 (0xD6F5, S['input'].to_bytes(2,'little'), '8ae1','INPUT gate'),
 (0xD6F3, S['exit'].to_bytes(2,'little'), '03c0','EXIT gate'),
 (0xDFD7, jp(t0lab['let_bypass']), 'cdd1f6','LET banco 0 (sem gate)'),
 (0xD856, call(S['err']), 'cdc100','ERR gate'),
 (0xFD29, jp(S['warm']), 'f33100','WARM gate'),
 (0xD755, S['debug'].to_bytes(2,'little'), 'f4f1','DEBUG gate'),
 (0xF31D, jp(rlab['stub_debug_exit']), 'c31cf2','Q do monitor -> restaura estado'),
 (0xD8A4, jp(S['lineinput']), '21ffff','LINEINPUT gate'),
 (0xDF1F, jp(0xDF22), 'c3aff8','CLEAR puro (CLEAR2 e token $E6)'),
 (0xC31B, jp(0xE971), '3a2e01','GETKEY -> trampolim IOFUNC=$FF'),
 (0xC395, jp(0xE979), '003e0e','varredura: linha AY atomica'),
 (0xC258, bytes.fromhex('112810'), '112210',
  'cassete: calibracao curta 16..39 (era 16..33)'),
 (0xFC80, bytes.fromhex('fe28'), 'fe22',
  'cassete: sincronismo curto <40 (era <34)'),
 # KEY_BEEP no corpo orfao do GETKEY original ($C31E, sem
 # chamadores desde o desvio p/ a E/S): bip de tecla so se a
 # flag $00F4 (BEEP/NOBEEP, PEEK 244) <> 0. Usado pelo
 # io_getkey (banco 1) e pelo key_check ($F593, bip na borda
 # durante a execucao). CHR$(7)/$C060 nao passam por aqui.
 (0xC31E, bytes.fromhex('3af400b7c8c3fcc0'),
  'b7ca33c33a06013c', 'KEY_BEEP stub (corpo orfao GETKEY)'),
 (0xF593, call(0xC31E), 'cdfcc0', 'key_check bip -> KEY_BEEP'),
 (0xDA18, jp(t0lab['tokz_stub']), 'd51190','tokenizador: casamento $E0-$EC'),
 (0xDD8D, jp(t0lab['disp_stub']) + b'\x00\x00', 'fe36d248d8',
  'despacho: tokens $E0-$EC'),
 (0xDCC9, jp(rlab['tok_list_stub']), 'f53e20','LIST: expansao $E0-$EC'),
 (0xD528, jp(t0lab['color_handler']), 'c382f6','COLOR puro'),
 (0xF775, call(t0lab['circle_term']) + b'\x00', 'cd11dc29',
  'CIRCLE X,Y,R: terminador sem parenteses'),
 (0xE375, jp(t0lab['prim_stub']) + b'\x00', 'd6c8302a',
  'primario: INKEY$ $E8 (corpo banco1, resto $E3A3/$E379)'),
 # FRE(1..4) so na B: JP p/ o stub de gate em $E95F (resto
 # da area do INP original, 6 B); corpo drv_fre no banco 2.
 # Nao-especial volta pelo gate_tail p/ $E608 com HL=
 # (STREND) e pilha identica: FRE(0)/FRE("") exatos.
 (0xE605, jp(0xE95F), '2abb03',
  'FRE gate banco2 (stub $E95F, resto INP)'),
]
for addr, new, expect, note in HOOKS:
    apply(addr, new, note, bytes.fromhex(expect))
# 6 vetores avulsos de salto (extensao A/B, mesmos enderecos
# da ROM A): JP de 3 B p/ rotina interna existente, sem codigo
# novo. So valem com o banco 0 paginado (regra geral: nao
# chamar vetor RAM/ROM direto de banco != 0 sem o gate);
# programa que os usa nao roda na ROM original.
# PLOT_POINT A=x B=y (modo $0358, cor $00F6, desenha/apaga
# $0354, sem limites, preserva BC/DE/HL); LINE_DRAW H=x1
# L=y1 A=x2 B=y2; GFX_CLEAR limpa 6 KiB de VRAM, preserva
# HL/DE; VRAM_SHOW/HIDE preservam AF e demais (portas
# $80/$12, sombra $00F5); PRINT_INT HL=0-65535 SEM SINAL
# ($EE8B faz XOR A, converte 00:HL; $FFD6 imprime 65494),
# sem CRLF, destroi FAC.
VETORES = [
 (0xCCB7, jp(0xD3DA), '61d5c9',
  'vetor PLOT_POINT (folga frag_val $CC81+54 de 57)'),
 (0xD48F, jp(0xD233), 'cec7e1',
  'vetor LINE_DRAW (cauda morta HOME apos gancho $D48C)'),
 (0xD4D9, jp(0xD4DC), 'c3acd4',
  'vetor GFX_CLEAR (JP $D4AC morto apos gancho $D4D6)'),
 (0xDB39, jp(0xC886), 'cc18f6',
  'vetor VRAM_SHOW (folga frag_warm $DB30+9 de 12)'),
 (0xF8A4, jp(0xC879), '000000',
  'vetor VRAM_HIDE (padding $F8A3-$F8A6, tabela $F8A7)'),
 (0xFCFD, jp(0xEE8B), '000000',
  'vetor PRINT_INT (folga frag_parse $FCB5+70 de 75)'),
]
for addr, new, expect, note in VETORES:
    apply(addr, new, note, bytes.fromhex(expect))
# INP/OUT/WAIT: stubs gate p/ o handler no banco 1 (E/S);
# resto das areas originais livre ($FF). Porta positiva segue
# o caminho original dentro do handler (ganchos RAM $033E/
# $0306); -1 serial, -2 PS/2, WAIT com tempo (PEEK 62).
def gate_stub(target, bank=1):
    return call(rlab[f'gate_b{bank}']) + target.to_bytes(2, 'little') + b'\xc9'
apply(0xE959, gate_stub(iolab['inp_entry']),
      'INP gate banco1',
      bytes.fromhex('cd9ce9323f03'))
apply(0xE95F, gate_stub(dlab['drv_fre'], bank=2),
      'FRE stub gate banco2 (resto area INP, 6B)',
      bytes.fromhex('cd3e03c33fe6'))
apply(0xE965, gate_stub(iolab['out_entry']),
      'OUT gate banco1', bytes.fromhex('cd87e9c30603'))
# Trampolins no resto da area do WAIT original ($E971-$E986):
# GETKEY grava IOFUNC=$FF antes do stub da mailbox (sem isso,
# apos uma funcao de E/S com o editor PS/2 desligado, a proxima
# tecla repetia a funcao anterior; e o boot frio dependia de a
# RAM ligar com $FF em $02D1). Varredura: escrita da linha no
# reg14 do AY atomica frente a IRQ de musica, que muda a
# selecao p/ 7 e nao restaura (a selecao nao e legivel no
# hardware); EI ao sair, como o $C465 original fazia na
# varredura. Sequencias AY do usuario seguem precisando de DI.
getkey_tramp = bytes([0x3E, 0xFF, 0x32, 0xD1, 0x02]) + jp(rlab['stub_io'])
scan_row = bytes.fromhex('f33e0ed32078d360fb') + jp(0xC39D)
assert len(getkey_tramp) == 8 and len(scan_row) == 12
apply(0xE96B, gate_stub(iolab['wait_entry']) + getkey_tramp + scan_row
      + b'\xff' * 2,
      'WAIT gate banco1 + GETKEY/varredura (resto livre 2)',
      bytes.fromhex('cd87e9f51e002bcda0dd2807cd11dc2c'
                    'cd99e9c1cd3e03aba028f9c9'))
# Pacote in-place da ROM T no banco 0 (float/IRQ/trace/
# SHAPE/CIRCLE/GFX_CLEAR/limpa-tela/scroll; despacho
# externo da A nao existe na B). Bancos 1-3 intactos,
# exceto o bloco comum $FF9F-$FFFF, que nao muda.
OPT_FREE = opt_ab.apply_opt(rom, apply, 'B')
# Delegacao TEXT do PRINT/VTAB (ajuste PRINT/HOME em grafico):
# caudas livres do opt-ab, aplicadas depois dele (expect $FF).
for _name, _addr, _cap in [('frag_auto_pc', 0xFB54, 17),
                           ('frag_auto_vtab', 0xF820, 20)]:
    _d = open(f'{HERE}/residente8_{_name}.bin', 'rb').read()
    assert len(_d) <= _cap, (_name, len(_d), _cap)
    apply(_addr, _d, f'{_name} (cauda opt-ab, sobra {_cap-len(_d)})',
          b'\xff' * len(_d))
# HGR puro: $F6C9 grava paleta/modo 2 e saltava p/ $D4AC;
# passa pelo gr_chk (auto desativa, COLUMN ?TI, sem fantasma)
apply(0xF6CE, jp(rlab['stub_tx_gr']), 'HGR -> gr_chk',
      bytes.fromhex('c3acd4'))
apply(0xD549, b'B', 'banner MC-1000B', b'A')
apply(0xCE95, call(S['init']), 'cold init gate', bytes.fromhex('cd9fff'))
apply(0xE392, jp(rlab['varload_stub']), 'leitura var stub',
      bytes.fromhex('c36ccc'))
apply(0xE4EC, (rlab['varload_stub'] + 3).to_bytes(2, 'little'),
      'sentinela criacao var', bytes.fromhex('6fcc'))
apply(0xFE02, call(rlab['warm_cap']), 'warm himem topo',
      bytes.fromhex('cd30db'))
bank0 = bytes(rom)
# Bancos 1-3 SEM copia do banco 0: so a extensao + bloco comum,
# resto $FF (apagado) livre p/ rotinas novas. Toda ida ao
# interpretador atravessa o gate p/ o banco 0.
def blank_bank():
    b = bytearray(b'\xff' * 16384)
    b[0xFF9F-0xC000:] = bank0[0xFF9F-0xC000:]
    return b
bank1 = blank_bank()
apply(0xC000, io, 'E/S Centronics/UART/PS2 banco1', target=bank1)
apply(0xD000, tokext, 'tokens $E0-$EC + exit_hook banco1', target=bank1)
apply(BOOT_ADDR, boot_a, 'bootstrap SD banco1', target=bank1)
apply(BOOT2, boot_b, 'bootstrap SD banco1 (grafica)', target=bank1)
bank1 = bytes(bank1)
bank2 = blank_bank()
apply(0xC000, drv, 'driver SD banco2 XIP', target=bank2)
apply(TX_BASE, tx, 'texto banco2 XIP', target=bank2)
bank2 = bytes(bank2)
bank3 = blank_bank()
apply(0xC000, inte, 'inteiros banco3 XIP', target=bank3)
bank3 = bytes(bank3)
banks = [bank0, bank1, bank2, bank3]
for i in range(1, 4):
    assert banks[i][0xFF9F-0xC000:] == bank0[0xFF9F-0xC000:], f'bloco comum banco{i}'
print('bloco comum identico nos 4 bancos:', common_len, 'B de 97')
img = b''.join(banks)
assert len(img) == 65536
open(f'{HERE}/{IMG_NAME}', 'wb').write(img)
if REVC:
    # So a imagem rev C: nao tocar pl48-27c512.bin (1,8432 MHz)
    # nem mc1000b-inc.bin/.zip (banco 0 da imagem padrao).
    shutil.copy(f'{HERE}/{IMG_NAME}', f'{YOUR}/{IMG_NAME}')
else:
    open(f'{HERE}/mc1000b-inc.bin', 'wb').write(bank0)
    ic17, ic12 = bank0[:8192], bank0[8192:]
    with zipfile.ZipFile(f'{HERE}/mc1000b-inc.zip', 'w', zipfile.ZIP_DEFLATED) as z:
        for name, d in [('mc1000.ic12', ic12), ('mc1000.ic17', ic17)]:
            info = zipfile.ZipInfo(name, date_time=(2026, 12, 16, 0, 0, 0))
            info.compress_type = zipfile.ZIP_DEFLATED
            z.writestr(info, d)
    for f in ['pl48-27c512.bin', 'mc1000b-inc.bin', 'mc1000b-inc.zip']:
        shutil.copy(f'{HERE}/{f}', f'{YOUR}/{f}')
for i, b in enumerate(banks):
    print(f'banco{i}: 16384B CRC32 {binascii.crc32(b)&0xffffffff:08x} '
          f'SHA256 {hashlib.sha256(b).hexdigest()}')
print(f'{IMG_NAME}: 65536B CRC32 {binascii.crc32(img)&0xffffffff:08x} '
      f'SHA256 {hashlib.sha256(img).hexdigest()}')
print(f'driver {len(drv)}B texto {len(tx)}B inteiros {len(inte)}B '
      f'bootstrap {len(boot_a)}+{len(boot_b)}B tokext {len(tokext)}B '
      f'residente {total}/{cap_total}')
print(f'E/S {len(io)}B banco1 stub_io ${rlab["stub_io"]:04X} '
      f'({rlab["stub_io"]}) char_prn ${rlab["char_prn"]:04X}')
# ocupacao por componente (bloco comum 97B em cada banco de
# extensao); livres = resto $FF do banco
ocup = [16384, len(io)+len(tokext)+len(boot_a)+len(boot_b)+97,
        len(drv)+len(tx)+97, len(inte)+97]
for i, o in enumerate(ocup):
    print(f'banco{i}: ocupados {o}B livres {16384-o}B')
print(f'livres bancos1-3: {sum(16384-o for o in ocup[1:])}B')
