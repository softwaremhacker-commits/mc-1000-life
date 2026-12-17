; MC-1000A COLUNA-SEM-USR -- residente CLEAR2 + COLUMN 80 (mono
; 64x32 HGR) + COLUMN 32 em GR/GR6 (colorido 32 colunas), com UM
; payload de texto so (TXPRN, 1430 B em $326A-$37FF, magic 'IA' em
; $37F2, 710 palavras validadas; himem $3269). Derivado do
; residente3 (coluna32): WIDTH volta a ser so largura (hook $CF3A
; JP width_chk $FF89, como na coluna64) e o gatilho colorido passa
; do WIDTH 32 p/ o COLUMN 32 em GR/GR6, a pedido do Marcelo.
; Loader generico parametrizado em RAM: $00CD CAPCUR (teto himem
; vigente, $FFFF=nenhum), $00CF DEST, $00D1 NAMEPTR, $00D3 MAGIC,
; $00D5 WORDS, $00D7 ACTMODE (0 int, 1 mono, 2 colorido), $00D8
; TXFLAG (payload TXPRN carregado em $326A: 0 nao, 1 sim), $00DB
; MODE (modo de texto ativo, posto pelo payload: 0 nenhum, 1 mono,
; 2 colorido). Tetos = base-1: o heap de strings inclui o byte do
; himem (1a string grava nele). Uma tabela so (tx_table, 10 B sem
; ACTMODE: set_common copia $00CD..$00D6 e preserva o ACTMODE
; pedido); magic/checksum unicos do TXPRN.
; Gatilhos: COLUMN 80 -> tx_go(1) (MODE=1: nada); COLUMN 32 com
; GFX_MODE ($0358) impar (1 GR, 3 GR6) e MODE != 2 -> tx_go(2)
; (MODE=2: nada, ja colorido; sair e TEXT ou COLUMN 80); COLUMN 32
; com GFX par (TEXT/HGR/HGR2, incl. mono ativo) -> deactivate se
; MODE != 0 e texto normal (HOME_INIT), como antes. WIDTH n em
; qualquer modo: so largura (width_chk valida 1..DLNG), nunca
; carrega nem ativa. tx_go: TXFLAG=1 e payload integro -> ativa
; via $3270 sem fita e sem CLEAR (variaveis preservadas; alternar
; mono<->colorido nunca pede fita de novo); senao tx_load desativa
; o modo vigente ($326D, se MODE != 0) e carrega da fita pelo
; mesmo caminho do COLUMN 80 (teto $3269, CLEAR, loader generico,
; blocos de outro nome pulados, ?FI se invalido, sem fita repete
; pedindo). act_tx grava TXFLAG=1 e chama $3270 (o activate le o
; ACTMODE). Contrato do payload: entradas $326A install, $326D
; deactivate, $3270 activate, $3273 putchar, $3276 vtab; HOME no
; modo ativo manda CHR$(26) ao putchar (home_stub); activate poe
; MODE=1 (mono, entra HGR) ou 2 (colorido, preserva GR/GR6/porta/
; paleta), DLNG/WIDTH_CUR da grade e PRESERVA HL; deactivate poe
; MODE=0, $000F=0, GFX_MODE=TEXT, DLNG=32, WIDTH_CUR=255 e
; preserva HL. $000F=1 trava GR/GR6/HGR/HGR2 com ?TI no modo de
; texto, mas PLOT/CIRCLE seguem permitidos e desenham sobre o
; texto: texto+grafico e comportamento querido. Paleta $0353:
; init2 poe 0 e o hook em $CEAE (NOP x3) impede o cold start de
; sobrescrever com $FF -- sem isso GR/GR6 logo apos o boot montava
; a porta $80 errada ($FE/$FC). Stubs PUTCHAR/VTAB/HOME/TEXT checam
; MODE != 0 e chamam o payload genericamente. Warm reset: MODE=0,
; TXFLAG preservado (reativacao sem fita p/ qualquer dos modos);
; boot frio zera TXFLAG/MODE (init2). Nenhum comando sacrificado.
; BEEP ON/OFF: comando novo reconhecido na cadeia do LET ($DFD7
; CALL beep_check, que cai p/ circle_check se nao for BEEP ON/OFF
; -- espacos opcionais entre BEEP e ON/OFF, igual a ROM B:
; BEEPON/BEEPOFF tambem sao comando; variavel BEEP segue p/ o LET).
; Flag $00F4 (PEEK 244, unificada A/B)
; (1=ligado, 0=desligado; boot frio liga no init2, warm reset
; e DEBUG preservam: $00F4 esta na area salva $0060-$00F6). So os
; dois bips de tecla passam por beep_key: KEY ($C329, editor/
; INPUT/prompt) e key_check ($F593, tecla durante o programa).
; CHR$(7), bip de fim de linha/margem, boot, SOUND/TEMPO e a
; decodificacao do teclado nao sao tocados. Codigo nos corpos
; orfaos $CFD1 (SOUND original, substituido por sound_new),
; $D3A1 (cauda da coordenada) e $C4F9 (cauda do SAVE), auditados
; sem chamadores; nenhum comando sacrificado.
; DEBUG: o monitor copia o modelo $F1BD p/ $00C0-$00F6 (vetores
; V26-V29, parametros, TXFLAG/MODE, sombra $00F5, COLOR $00F6) e
; usa pilha em $00C0 (o G desempilha a imagem de registradores a
; partir dai). Involucro dbg_*: entrada salva $0060-$00F6 em $0240
; (buffer do editor, transiente; cobre os vetores sob a pilha) e
; desativa o COLUMN se ativo; Q restaura e reativa. O stub do
; PUTCHAR valida MODE 1/2: a imagem do monitor poe $F1 em $00DB e
; a saida dele cai no PUTCHAR original. Build remenda o Q p/
; dbg_exit.
;
; Vetores V0..V29 em RAM $0070-$00C9 (JP destino), FLAG $00CA.
; Boot frio: resident_init poe os destinos originais (comportamento
; identico a variante sem sacrificios, AB%/AB! -> ?SN).
; CLEAR2: baixa himem p/ $3800, valida/carrega o payload INT32 da fita
; p/ $3800, ativa (LDIR da tabela de JP) e retorna de onde foi chamado.
; Payload: 1908 B, tabela 30 JP + 'IA' em $385A + codigo $3862,
; checksum soma16 das palavras LE == 0 (ver gen_payload.py).
IMGLEN_WORDS equ 954    ; 1908/2; build_clear2.py confere com payload.bin

; ===== $FF9F: init de vetores + tabela + tx_load2 (97/97) =====
        section frag_init
        org $FF9F
resident_init:                  ; CALL aqui em $CE95 (orig CALL $CEBA)
        call $CEBA              ; silencia AY, retorna A=0
        ld hl,vec_table
        ld de,$0070
        ld bc,$1E3C             ; B=30 vetores, C=60 (LDI consome BC)
        ld a,$C3                ; JP (LDI nao altera A)
init_lp:
        ld (de),a
        inc de
        ldi
        ldi
        djnz init_lp
        jp init2                ; estado frio unificado A/B (DE=$00CA)
vec_table:                      ; destinos originais V0..V29
        defw suffix_stub,$E395,$E484,$ED2B,alloc_stub,array_stub
        defw offset_stub,$E7D8,$ED22,primary_stub,$E2D0,oppush_stub
        defw $E2BF,$EE72,$EA95,$EBCD,$EC2B,$EF8A,$E3DA,$E3D9,$E414
        defw neg_stub,$EE96,$EDEF,func_stub,$ED11,$EA8C,$D9C7,$EAFE
        defw $E2C0
tx_load2:                       ; continuacao do tx_load (frag_capb)
        call nz,$326D           ; desativa modo vigente, se houver
        call set_common         ; parametros TXPRN (ACTMODE preservado)
        jp tx_load3
plain_noargs:
        jp pn2                  ; CLEAR sem args: limita se ativo

; ===== $F8AF: CLEAR2/CLEAR + stub + DEBUG (81/81) =====
        section frag_check
        org $F8AF
clear2_check:                   ; JP aqui em $DF1F; HL/A = char apos token
        cp '2'
        jp nz,plain_clear
        dec hl                  ; byte anterior: token (CLEAR2) ou espaco
        ld a,(hl)               ; (CLEAR 2 = string space 2, original)
        inc hl
        cp ' '
        jp z,plain_clear
        inc hl                  ; char seguinte: digito = CLEAR25 original
        ld a,(hl)
        dec hl
        sub '0'
        cp 10
        jp c,plain_clear
do_clear2:                      ; HL no '2', pilha: [retorno $DD4E]
        call set_int            ; parametros INT32 (preserva HL)
        pop bc
        ld ($00CB),bc           ; salva retorno (pagina zero livre;
                                ; $0370 e SAVBC dos operadores!)
        ld bc,clear2_cont
        push bc                 ; continuacao apos a cauda do CLEAR
        call $DDA0              ; CHRGET args; Z = sem args (0 ou ':')
        jp z,c2_noargs
        jp parse_args
; DEBUG: salva/restaura $0060-$00F6 em $0240. Entrada pelo despacho
; de comandos com carry=0 (token $B5: SUB $80/CP $36/RLCA); saida
; (Q, remendo em $F31D) com carry=1. Retorna A=MODE salvo.
dbg_swap:                       ; $0060-$00F6 <-> $0240 (151 B: imagem
        ld hl,$0060             ; do monitor + vetores sob a pilha
        ld de,$0240             ; dele, que nasce em $00C0 e empurra
        jr nc,dbg_copy          ; para baixo; o G desempilha a
        ex de,hl                ; imagem a partir de $00C0)
dbg_copy:
        ld bc,$0097
        ldir
        ld a,($02BB)            ; MODE salvo ($00DB na copia)
        or a
        ret
dbg_exit:                       ; Q do monitor: restaura e reativa
        ld sp,$0200             ; pilha fora da area restaurada
        scf                     ; (o RET do dbg_swap nao pode
        call dbg_swap           ; morar em $0060-$00F6)
        call nz,$3270           ; activate TXPRN (ACTMODE restaurado)
        jp $F21C                ; saida original do monitor
col32_exit:                     ; COLUMN 32 fora de GR/GR6: texto 32
        xor a
        jp $D50D                ; $000F=0 + HOME_INIT 32 colunas
; ===== $FCB5: parse/teto + nome + stub + tx_load5 (75/75) =====
        section frag_parse
        org $FCB5
plain2:                         ; CLEAR com args: teto se algo ativo
        ld a,($00CE)            ; CAPCUR alto $FF = nada ativo
        inc a
        jp z,$DF22              ; CLEAR original; senao parse_args
parse_args:                     ; HL = 1o char dos args, pilha intacta
        call $DEE7              ; DE = espaco de strings
        dec hl
        call $DDA0              ; Z = sem himem (0 ou ':')
        push hl                 ; texto apos os args
        ld hl,($0392)           ; himem padrao = atual (com teto abaixo)
        jr z,cap_himem
        pop hl
        call $DC11
        defb ','                ; SYNCHK virgula, HL no himem
        push de
        call $DEE7              ; DE = himem do usuario
        dec hl
        call $DDA0
        jp nz,$D848             ; lixo apos os args: ?SN
        ex (sp),hl              ; pilha: texto; HL = string
        ex de,hl                ; HL = himem, DE = string
cap_himem:
        jp cap2                 ; HL=min(HL,CAPCUR)
apply_clear:
        jp $DF41                ; valida, limpa vars, SP seguro, RET cont
c2_noargs:                      ; HL = ':'/0; preserva espaco de strings
        push hl
        ld hl,($0392)
        ld de,($0345)
        or a
        sbc hl,de               ; DE apos EX = string space atual
        ex de,hl
        ld hl,($00CD)           ; CAPCUR
        jr apply_clear
tape_name:
        defb "INT32",13
offset_stub:                    ; JP V6 em $E5FC (indice x4)
        add hl,hl
        add hl,hl
        pop bc
        add hl,bc
        jp $E600

; ============ $CC2C: continuacao/loader (69) + stubs (10) ============
; Codigo morto JSTICK (sem chamadores na ROM); $CC7E-$CC80 preservado.
        section frag_cont
        org $CC2C
clear2_cont:                    ; HL = texto, pilha: [0] (via $D9C7)
        push hl
        call validate
        jp z,activate           ; integro: ativa sem fita
        ld a,($00F5)            ; sombra da porta $80 (modo grafico)
        push af
        ld hl,($00D1)           ; NAMEPTR
        ld de,$018D
        ld bc,6
        ldir                    ; nome esperado p/ $EA6D
        ld hl,$C2B5             ; "REBOBINE A FITA E / REAPERTE O PLAY"
        call $C0DE
c2_retry:
        call $C162              ; lider + nome (nucleo corrigido)
        jr nz,c2_retry          ; timeout/paridade: mensagem + repete
        call $EA6D              ; nome confere (5 chars)?
        jr nz,c2_retry          ; outra fita: procura o proximo bloco
        ld hl,($00CF)           ; DEST forcado
        ld ($00FB),hl
        call $C188              ; cabecalho + dados -> $3800
        jr nz,c2_retry          ; erro de leitura: repete a busca
        pop af
        ld ($00F5),a
        out ($80),a             ; restaura modo de video
        call validate
        jp nz,c2_error          ; checksum/magico ruim: ?FI, sem ativar
        jp activate
varload_stub:                   ; JP aqui em $E392; sentinela $E4EC = +3
        call $E484
        jp $0073                ; V1: $E395 no boot, var_create ativo
alloc_stub:                     ; CALL V4 em $E584 (tamanho do elemento)
        ld de,4
        ret
wc_cap:                         ; warm ativo: himem = CAPCUR
        ld hl,($00CD)
        jp wc_store

; ============ $CC81: validacao (36) + stubs (21) ============
; Resto do JSTICK morto; $CCBA (shape) preservado.
        section frag_val
        org $CC81
validate:                       ; Z = payload integro em DEST
        ld hl,($00D3)           ; MAGIC (endereco do 'IA')
        ld a,(hl)
        cp 'I'
        ret nz
        inc hl
        ld a,(hl)
        cp 'A'
        ret nz
        ld hl,($00CF)           ; DEST
        ld bc,($00D5)           ; WORDS
        ld de,0
val_lp:
        ld a,(hl)
        add a,e
        ld e,a
        inc hl
        ld a,(hl)
        adc a,d
        ld d,a
        inc hl
        dec bc
        ld a,b
        or c
        jr nz,val_lp
        ld a,d
        or e                    ; soma16 das palavras == 0?
        ret
suffix_stub:                    ; JP V0 em $E4A9 (sufixo $/%/!)
        sub '$'
        jr nz,suf_go            ; %/! caem em $E4B7 -> ?SN, como original
        inc a
        ld ($0390),a
        rrca
        add a,c
        ld c,a
        call $DDA0
suf_go:
        jp $E4B7

; ============ $CF41: ativacao/erro (29) + stubs (23) ============
; Helpers mortos $CF41-$CF75; $CF76 (TEMPO/SOUND) preservado.
        section frag_act
        org $CF41
activate:
        ld a,($00D7)            ; ACTMODE
        or a
        jp nz,act_tx
        ld hl,$3800
        ld de,$0070
        ld bc,90
        ldir                    ; tabela de 30 JP do payload -> vetores
        inc a                   ; A=0 (ACTMODE inteiros) -> FLAG=1
        ld ($00CA),a
act_ret:                        ; pilha [texto]: troca pelo retorno
        ld hl,($00CB)           ; retorno $DD4E salvo
        ex (sp),hl              ; HL = texto apos os args
        ret                     ; prompt ou proxima instrucao
array_stub:                     ; CALL V5 em $E56E (array existente)
        ld a,($038F)
        ret
c2_error:                       ; pilha [texto] descartada pelo $D9C7
        ld e,34                 ; ?FI ERRO; programa preservado
        jp $D856
oppush_stub:                    ; JP V11 em $E32D (empilha operando)
        push bc
        ld bc,$E2DF
        push bc
        jp $E332
neg_stub:                       ; JP V21 em $E381 (menos unario)
        ld d,$7D
        call $E2D3
        jp $E386

; ===== $DB30: warm_cap + set_copy10 (12/12) =====
; Bloco morto do editor de linha. CALL aqui em $FE02 (warm_exit, orig
; LD ($0392),HL): se os inteiros estao ativos, himem volta a $3800 em
; vez do topo da RAM -- senao a pilha ($3CFF) desceria sobre o payload
; e o corromperia. Retorna a $FE05, que poe a pilha em himem-512.
        section frag_warm
        org $DB30
warm_cap:
        jp warm2
set_copy10:                     ; HL = tabela 10 B -> $00CD..$00D6
        ld de,$00CD             ; CAPCUR,DEST,NAMEPTR,MAGIC,WORDS
        ld bc,10                ; (ACTMODE $00D7 preservado)
        ldir
        ret

; ============ $EA18: cauda do warm_cap (4/5) ============
; Entrada de erro morta (sem chamadores).
        section frag_wcstore
        org $EA18
wc_store:
        ld ($0392),hl
        ret

; ================= fragmentos orfaos (auditoria CFG) =================
MAGIC_TX equ $37F2      ; payload TXPRN 1430 B: 'IA' em $37F2
WORDS_TX equ 710        ; prefixo validado 1420/2 (estado 10 B fora)

; --- $C271 (53/53): tx_go + col32 + set_common (orfao cas_byte) ---
        section frag_col80
        org $C271
col80:                          ; JP Z aqui em $D508 (sem placa 80)
        ld a,($00DB)            ; MODE=1 ja mono 64 colunas: nada
        dec a
        ret z
        ld a,1                  ; MODE=0 carrega (1a vez)/ativa;
                                ; MODE=2 colorido: troca sem fita
tx_go:                          ; A=1 (mono) ou 2 (colorido); HL=texto,
                                ; pilha [retorno $DD4E] (igual COLUMN)
        ld ($00D7),a            ; ACTMODE = modo pedido
        ld a,($00D8)            ; TXFLAG: payload TXPRN ja carregado?
        or a
        jp z,tx_load            ; nao: carrega da fita (uma vez so)
        push hl
        call set_common         ; parametros do TXPRN
        call validate           ; integro?
        pop hl
        jp nz,tx_load           ; corrompido: recarrega da fita
        jp $3270                ; ativa sem fita/sem CLEAR (alternar
                                ; mono<->colorido nunca pede fita);
                                ; activate preserva HL, RET $DD4E
col32:                          ; JP aqui em $D516; HL=texto,
                                ; pilha [retorno $DD4E]
        ld a,($00DB)            ; MODE: 1 mono, 2 colorido, 0 fora
        dec a
        jp z,col32_mono         ; mono: DIRETO p/ colorido GR6
        dec a
        ret z                   ; ja colorido: nada (sair e TEXT)
        ld a,($0358)            ; GFX_MODE impar = GR (1) ou GR6 (3):
        rra                     ; COLUMN 32 ativa o texto colorido
        jp nc,col32_exit        ; TEXT/HGR/HGR2: sai p/ o texto
        ld a,2
        jr tx_go                ; carrega (1a vez) ou ativa sem fita

; --- $C23D (27): set_int/set_copy (corpo orfao cas_cal) ---
        section frag_set
        org $C23D
set_int:                        ; preserva HL
        push hl
        ld a,($00CE)            ; CAPCUR alto < $38: teto menor vigente
        cp $38
        jr c,si_copy
        ld hl,$37FF
        ld ($00CD),hl
si_copy:
        ld hl,int_table
set_copy:                       ; tabela 9 B -> $00CF..$00D7
        ld de,$00CF
        ld bc,9
        ldir
        pop hl
        ret

; --- $C13A (26/26): init2 + paleta (corpo orfao cas_pulse) ---
        section frag_init2
        org $C13A
init2:                          ; boot frio, DE=$00CA; retorna A=0
        ld h,d                  ; HL=$00CA (fim da copia de vetores)
        ld l,e
        ld b,43                 ; zera $00CA-$00F4: FLAG, params,
        xor a                   ; ACTMODE/TXFLAG/MODE e a reserva
init2_lp:                       ; SD $00F0-$00F3 (240-243, como B)
        ld (hl),a
        inc hl
        djnz init2_lp
        dec hl                  ; $00F4 = BEEPFLAG unificado A/B
        inc (hl)                ; 1 = ligado (PEEK 244, como B)
        ld hl,$FFFF
        ld ($00CD),hl           ; CAPCUR = nenhum teto
        ld hl,$038B
        ld (hl),a               ; OVFLIT
        inc hl
        ld (hl),a               ; TYPE
        jp init2_tail           ; paleta CSS=0 + RET (frag_stubs3)

; --- $D386 (16/17): tx_table + nome (corpo orfao coord) ---
        section frag_txtab
        org $D386
tx_table:                       ; 10 B p/ $00CD..$00D6 + nome
        defw $3269,$326A,tape_name_tx,MAGIC_TX,WORDS_TX
tape_name_tx:
        defb "TXPRN",13

; --- $EE7A (9): int_table (corpo orfao fin_exp_sat) ---
        section frag_inttab
        org $EE7A
int_table:
        defw $3800,tape_name,$385A,IMGLEN_WORDS
        defb 0                  ; ACTMODE inteiros

; --- $CCDA (37/37): PUTCHAR/VTAB + col80 (orfao shape_coll) ---
        section frag_stubs1
        org $CCDA
putchar_stub:                   ; JP aqui em $C897; C=caractere
        ld a,($00DB)            ; MODE 1/2 = payload; 0 e o $F1 da
        dec a                   ; imagem do monitor = original
        cp 2
        jp c,$3273              ; putchar_print do payload TXPRN
        push hl
        push de
        push bc
        jp $C89A                ; PUTCHAR original apos o JP
vtab_stub:                      ; JP aqui em $E13A; E=linha
        ld a,($00DB)
        or a
        jp nz,$3276             ; vtab do payload TXPRN
        ld b,e
        call $E127              ; VTAB_CHECK (patch cobre $E13A-$E13C)
        jp $E13E
set_common:                     ; parametros do TXPRN p/ $00CD..$00D6
        ld hl,tx_table          ; (ACTMODE $00D7 preservado)
        jp set_copy10

; --- $C0FF (31/32): HOME/TEXT + cap_set (corpo orfao beep) ---
        section frag_stubs2
        org $C0FF
home_stub:                      ; JP aqui em $D48C
        ret nz
        ld a,($00DB)
        or a
        jr z,home_orig
        ld c,26                 ; HOME no modo ativo = CHR$(26) no
        jp $3273                ; putchar do payload (limpa e canto,
                                ; preserva HL/registros)
home_orig:
        push hl
        call $C7CE              ; HOME_INIT
        pop hl
        ret
text_tail:
        xor a
        ld ($0358),a            ; GFX_MODE=TEXT
        jp $D467
cap_set:                        ; HL = CAPCUR (vem do cap2)
        add hl,bc               ; desfaz o SBC (HL original)
        ld h,b
        ld l,c
        jp apply_clear

; --- $CAE2 (14/30): plain2 + tx_load4 (orfao del) ---
        section frag_stubs3
        org $CAE2
tx_load4:                       ; pilha [cont][retorno $DD4E]
        pop bc                  ; cont (clear2_cont)
        pop de                  ; retorno $DD4E
        ld ($00CB),de           ; salvo p/ act_ret
        push bc                 ; continuacao clear2_cont
        jp c2_noargs            ; teto $30FF + CLEAR + loader
col32_mono:                     ; mono -> colorido GR6 direto:
        call $326D              ; deactivate (MODE=0, $000F=0)
        ld a,3
        call $D4AC              ; entra GR6 (GFX=3, porta+paleta,
                                ; limpa VRAM; preserva HL)
        ld a,2
        jp tx_go                ; valida e ativa sem fita; payload
                                ; corrompido recarrega (tx_load)
init2_tail:                     ; A=0 (vem do init2)
        ld ($0353),a            ; paleta CSS=0 (hook NOP em $CEAE)
        ret

; --- $CCBD (26/26): warm2 (corpo orfao shape_draw) ---
        section frag_warm2
        org $CCBD
warm2:                          ; warm reset: desliga o modo de texto
        xor a
        ld ($00DB),a            ; MODE=0 (PUTCHAR volta a ROM);
                                ; TXFLAG preservado p/ reativar
        ld a,($00D8)            ; payload TXPRN carregado?
        or a
        jr z,warm_chk
        ld a,255
        ld ($0342),a            ; WIDTH_CUR padrao
        jr wc_cap               ; himem = CAPCUR (protege payload)
warm_chk:                       ; sem payload: inteiros ativos?
        ld a,($00CA)
        or a
        jr nz,wc_cap
        jp wc_store             ; nada ativo: himem = topo (HL)

; --- $C19B (14/15): cap2 (cabeca orfa cas_load) ---
        section frag_cap
        org $C19B
cap2:                           ; HL = min(HL,CAPCUR), DE preservado
        ld bc,($00CD)           ; CAPCUR
        or a
        sbc hl,bc               ; carry = HL < CAPCUR
        jp nc,cap_set           ; HL >= CAPCUR: limita
        add hl,bc               ; HL original
        jp apply_clear

; --- $C1B8 (12/12): tx_load (cabeca orfa cas_data) ---
        section frag_capb
        org $C1B8
tx_load:                        ; HL=texto, pilha [retorno $DD4E],
                                ; $00D7 = modo pedido (1 mono, 2 cor)
        ld bc,clear2_cont
        push bc                 ; continuacao apos a cauda do CLEAR
        push hl                 ; texto
        ld a,($00DB)            ; MODE 1/2: desativa antes de
        or a                    ; sobrescrever o payload ativo
        jp tx_load2             ; (call nz,$326D la; pilha intacta)

; --- $E4AC (11): pn2 (corpo orfao sufixo) ---
        section frag_pn
        org $E4AC
pn2:                            ; CLEAR sem args: limita se himem>CAPCUR
        push hl
        ld hl,($0392)
        ld bc,($00CD)
        jp pn2b

; --- $D52B (13): pn2b (corpo orfao COLOR) ---
        section frag_pnb
        org $D52B
pn2b:
        or a
        sbc hl,bc
        pop hl
        jp c,$D9B1
        jp z,$D9B1
        jp c2_noargs

; --- $C0CE (11/12): act_tx (corpo orfao impressora) ---
        section frag_acttx
        org $C0CE
act_tx:                         ; ACTMODE 1 (mono) ou 2 (colorido)
        ld a,1
        ld ($00D8),a            ; TXFLAG = TXPRN recem-carregado
        call $3270              ; activate do payload (le ACTMODE)
        jp act_ret

; --- $E701 (7): primary_stub (cauda orfa string) ---
        section frag_prim
        org $E701
primary_stub:                   ; JP V9 em $E344 (primario)
        xor a
        ld ($0390),a
        jp $E348

; --- $CC7C (5): func_stub (sobra + correcao #8 do JSTICK morto) ---
        section frag_func
        org $CC7C
func_stub:                      ; CALL V24 em $E3D0 (funcoes)
        ld bc,$D561
        ret

; --- $C2A6 (15/15): text_stub + tx_load3 (sobra frag_col80) ---
        section frag_text
        org $C2A6
text_stub:                      ; JP aqui em $D462
        ret nz
        ld a,($00DB)
        or a
        call nz,$326D           ; deactivate do payload TXPRN
        jp text_tail
tx_load3:                       ; pilha [texto][cont][retorno]
        pop hl                  ; texto
        jp tx_load4

; --- $C59D (13/13): plain_clear (cauda orfa IRQ, ex-warm2b) ---
        section frag_setcommon
        org $C59D
plain_clear:                    ; HL = primeiro char apos o token
        ld a,(hl)
        cp ':'
        jp z,plain_noargs
        or a
        jp nz,plain2            ; ativo? parse com teto CAPCUR
        jp pn2                  ; ativo e himem> CAPCUR? limita
; --- $C559 (6/6): entrada do DEBUG (comparador HL/DE morto) ---
        section frag_dbgin
        org $C559
debug_in:                       ; despacho DEBUG (carry=0): salva
        call dbg_swap           ; $0060-$00F6 -> $0240, A=MODE
        jp dbg_in2
; --- $F1EE (6/6): cauda da entrada (lacuna do modelo do monitor) ---
        section frag_dbgin2
        org $F1EE
dbg_in2:
        call nz,$326D           ; desativa COLUMN (monitor em TEXT)
        jp $F1F4                ; entrada original do monitor

; --- $CFD1 (64/65): beep_check (corpo orfao do SOUND original) ---
; Entrada: CALL aqui em $DFD7 (LET), HL no 1o char do comando,
; pilha [retorno $DFDA][retorno $DD4E]. Reconhece "BEEP" + ON/OFF
; com espacos opcionais entre as palavras (BEEPON/BEEPOFF valem,
; igual a ROM B) e antes do ':'/fim; ON chega como token $92 do
; tokenizador. Qualquer outra coisa restaura HL e cai p/
; circle_check, como antes: variavel BEEP (BEEP=5, BEEPOFF=5) e
; CIRCLE intactos. No acerto descarta os
; dois retornos e RET p/ $DD4E com HL no ':'/fim, igual aos demais
; comandos. B=0 (ON, resto do DJNZ) ou 1 (OFF) vira o BEEPFLAG.
        section frag_beep
        org $CFD1
beep_check:
        push hl
        ld de,beep_name
        ld b,4                  ; "BEEP" (espaco opcional: BEEPON casa)
bc_cmp: ld a,(de)
        cp (hl)
        jr nz,bc_not
        inc de
        inc hl
        djnz bc_cmp
bc_sp:  ld a,(hl)               ; espacos extras entre BEEP e ON/OFF
        cp ' '
        jr nz,bc_onoff
        inc hl
        jr bc_sp
bc_onoff:
        inc b                   ; ON: B=1 (flag unificada)
        cp $92                  ; token ON
        jr z,bc_dl
        cp 'O'
        jr nz,bc_not
        inc hl
        ld a,(hl)
        cp 'F'
        jr nz,bc_not
        inc hl
        ld a,(hl)
        cp 'F'
        jr nz,bc_not
        dec b                   ; OFF: B=0
bc_dl:  call $DDA0              ; CHRGET: pula espacos, A=delimitador
        or a
        jr z,bc_set             ; fim de linha
        cp ':'
        jr nz,bc_not            ; lixo depois: nao e o comando
bc_set: ld a,b
        ld ($00F4),a            ; BEEPFLAG: 1 ligado, 0 desligado
        pop de                  ; descarta HL salvo
        pop de                  ; descarta retorno $DFDA
        ret                     ; volta ao despacho $DD4E
bc_not: pop hl
        jp $F6D1                ; circle_check (CIRCLE ou LET)

; --- $D3A1 (8/9): beep_key (cauda orfa da coordenada original) ---
; Chamado so dos dois bips de tecla: $C329 (KEY) e $F593
; (key_check). Desligado: RET sem tocar em nada (A/flags nao sao
; usados pelos chamadores apos a chamada). Ligado: bip original.
        section frag_beepkey
        org $D3A1
beep_key:
        ld a,($00F4)
        or a
        ret z
        jp $C0FC                ; bip original (preserva AF/BC/HL)

; --- $C4F9 (5/5): nome do comando (cauda orfa do SAVE) ---
        section frag_beepname
        org $C4F9
beep_name:
        defb "BEEP "            ; so os 4 primeiros sao comparados
