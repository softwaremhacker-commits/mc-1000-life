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
; Finalizador de string $E714: o hook em $E71F chama str_type
; (frag_extgfx), que poe $0390=1 como o original e TYPE ($038C)=1,
; p/ o resultado string nao herdar TYPE>=2 do argumento inteiro
; (STR$ exato/CHR$ do CLEAR2; sem isso LEN(STR$(42)) e CHR$+CHR$
; quebravam). Antes do CLEAR2 nada le TYPE; boot frio zera (init2).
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
col32_mono:                     ; mono -> colorido GR6 direto
        call $326D              ; deactivate (MODE=0, $000F=0)
        ld a,3
        call $D4AC              ; entra GR6 (preserva HL)
        jp col32_tail
; ===== $F8AF: CLEAR2/CLEAR + stub + DEBUG (81/81) =====
        section frag_check
        org $F8AF
clear2_cmd:                     ; token $E6 CLEAR2, HL no 1o arg
        dec hl                  ; do_clear2 faz CHRGET p/ os args
do_clear2:                      ; HL no token, pilha: [retorno $DD4E]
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
ext_expand:                     ; LIST/EDIT: C=token-$7F, DE=retorno
        push de
        ld a,c
        sub $61                 ; token >= $E0?
        jr c,ext_exp_orig
        inc a                   ; contagem na tabela de extensao
        ld c,a
        ld de,ext_words
        ret                     ; varredura original (LIST/EDIT)
ext_exp_orig:
        ld de,$D591
        ret
col32_exit:                     ; COLUMN 32 fora de GR/GR6: texto 32
        xor a
        jp $D50D                ; $000F=0 + HOME_INIT 32 colunas
offset_stub:                    ; JP V6 em $E5FC (indice x4)
        add hl,hl
        add hl,hl
        pop bc
        add hl,bc
        jp $E600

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
cap_himem:                      ; HL=min(HL,CAPCUR), DE preservado
cap2:   ld bc,($00CD)           ; CAPCUR (carry=0: delimitador do
        sbc hl,bc               ; CHRGET anterior, 0 ou ':')
        jr c,cap_ok
        ld h,b                  ; HL = CAPCUR
        ld l,c
        jr cap_go
cap_ok: add hl,bc               ; HL original
cap_go: jp $DF41                ; cauda do CLEAR
c2_noargs:                      ; HL = ':'/0; preserva espaco de strings
        push hl
        ld hl,($0392)
        ld de,($0345)
        or a
        sbc hl,de               ; DE apos EX = string space atual
        ex de,hl
        ld hl,($00CD)           ; CAPCUR
        jp $DF41                ; valida, limpa vars, RET cont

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
        jr nz,act_tx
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
act_tx:                         ; ACTMODE 1 (mono) ou 2 (colorido)
        ld a,1
        ld ($00D8),a            ; TXFLAG = TXPRN recem-carregado
        call $3270              ; activate do payload (le ACTMODE)
        jr act_ret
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
col32_tail:
        ld a,2
        jp tx_go
ts_e:   pop hl                  ; texto apos os args
        dec hl
        jp $DDA0                ; HL/A no delimitador p/ o laco

; --- $CAE2 (14/30): plain2 + tx_load4 (orfao del) ---
        section frag_stubs3
        org $CAE2
tx_load:                        ; HL=texto, pilha [retorno $DD4E]
        ld bc,clear2_cont
        push bc                 ; continuacao apos a cauda do CLEAR
        push hl                 ; texto
        ld a,($00DB)            ; MODE 1/2: desativa antes de
        or a                    ; sobrescrever o payload ativo
        call nz,$326D
        call set_common         ; parametros TXPRN
        pop hl                  ; texto
        pop bc                  ; continuacao
        pop de                  ; retorno $DD4E
        ld ($00CB),de           ; salvo p/ act_ret
        push bc
        jp c2_noargs            ; teto $30FF + CLEAR + loader
array_stub:                     ; CALL V5 em $E56E (array existente)
        ld a,($038F)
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
beep_cmd:                       ; token $E1: liga bip de tecla
        ld a,1
        jr beep_set
nobeep_cmd:                     ; token $E2: desliga
        xor a
beep_set:                       ; A=valor, HL/A char apos o token
        ld b,a
        ld a,(hl)
        call $F635              ; delim_chk (graficos, build confere):
                                ; lixo volta direto ao laco (?SN)
        ld a,b
        ld ($00F4),a            ; BEEPFLAG/PEEK(244)
        ret

; --- $C1B8 (12/12): tx_load (cabeca orfa cas_data) ---
        section frag_capb
        org $C1B8
tape_name:
        defb "INT32",13
tape_name_tx:
        defb "TXPRN",13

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
tx_table:                       ; 10 B p/ $00CD..$00D6
        defw $3269,$326A,tape_name_tx,MAGIC_TX,WORDS_TX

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
        xor a
        ld ($0358),a            ; GFX_MODE=TEXT
        jp $D467

; --- $C59D (13/13): plain_clear (cauda orfa IRQ, ex-warm2b) ---
        section frag_setcommon
        org $C59D
plain_clear:                    ; HL = primeiro char apos o token
        ld a,(hl)
        or a
        jp z,pn2                ; sem args: limita se himem>CAPCUR
        cp ':'
        jp z,pn2
        jp plain2               ; com args: parse com teto CAPCUR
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

; --- $CFD1 (65): tabela de extensao + BEEP/NOBEEP ---
; Palavras $E0-$E7 no mesmo formato da tabela original $D591
; (1a letra com bit7, terminador $80): o tokenizador reusa o
; matcher original $DA23 e LIST/EDIT reusam a varredura.
        section frag_beep
        org $CFD1
ext_words:
        defb $C3,"IRCLE"        ; $E0 CIRCLE
        defb $C2,"EEP"          ; $E1 BEEP
        defb $CE,"OBEEP"        ; $E2 NOBEEP
        defb $C7,"R6"           ; $E3 GR6
        defb $C3,"OLOR2"        ; $E4 COLOR2
        defb $C8,"GR2"          ; $E5 HGR2
        defb $C3,"LEAR2"        ; $E6 CLEAR2
        defb $D4,"SAVE"         ; $E7 TSAVE
        defb $80
ext_table:                      ; $E0-$E7 (graficos conferidos
        defw $F6AF              ; no build: circle_cmd
        defw beep_cmd
        defw nobeep_cmd
        defw $F62D              ; gr6_cmd
        defw $F670              ; color2_cmd
        defw $F6A3              ; hgr2_cmd
        defw clear2_cmd
        defw tsave_cmd
ts_pi:  jp $DEF6                ; ?PI (TSAVE)

; --- $C4F9 (5): cauda orfa do SAVE ---
        section frag_beepname
        org $C4F9
c2_error:                       ; pilha [texto] descartada pelo $D9C7
        ld e,34                 ; ?FI ERRO; programa preservado
        jp $D856

; --- $F805 (163): cauda dos graficos (tokens) ---
        section frag_extgfx
        org $F805
ext_tok:                        ; gancho em $DA18 (tokenizador)
        ld a,(hl)               ; HL=fonte, DE=saida, C=contagem
        and $DF                 ; maiuscula (letras; resto nao casa)
        cp 'B'
        jr z,ext_try
        cp 'C'
        jr z,ext_try
        cp 'G'
        jr z,ext_try
        cp 'H'
        jr z,ext_try
        cp 'N'
        jr z,ext_try
        cp 'T'
        jr nz,ext_orig
ext_try:
        push de                 ; saida
        push bc                 ; contagem/1o char
        push hl                 ; fonte (guarda de digito)
        ld bc,ext_tok_ret
        push bc                 ; retorno do matcher original
        ld b,$DF                ; token $E0-1
        ld de,ext_words-1
        jp $DA23                ; matcher original (scan $D591)
ext_tok_ret:                    ; S=casou (C=token, DE=ultimo char
        jr z,ext_no             ; da fonte, HL=tabela); Z=nao casou
        ex de,hl                ; HL=ultimo char da fonte
        pop af                  ; descarta fonte (CLEAR25=CLEAR2+5,
                                ; como na ROM B)
        ld a,c                  ; token
        pop bc                  ; C=contagem
        pop de                  ; saida
        jp $DA67                ; guarda token e segue o tokenizador
ext_no: pop hl                  ; fonte
        pop bc
        pop de
ext_orig:
        push de                 ; replica $DA18-$DA1B (gancho
        ld de,$D590             ; sobrescreveu PUSH DE/LD DE)
        jp $DA1C                ; tokenizador original
ext_disp:                       ; gancho em $DD8F: A=token-$80,
        ex de,hl                ; DE = token, pilha [$DD4E]
        cp $68
        jr nc,ext_sn
        sub $60
        jr c,ext_sn
        add a,a
        ld c,a
        ld b,0
        ld hl,ext_table
        add hl,bc
        ld c,(hl)
        inc hl
        ld b,(hl)
        push bc                 ; handler
        ex de,hl                ; HL = token
        jp $DDA0                ; CHRGET: HL/A = char apos token
tsave_cmd:                      ; token $E7: TSAVE "NOME",end,tam
        cp '"'
        jr nz,ext_sn
        inc hl
        ld de,$018D             ; nome p/ o nucleo SAVE
        ld b,13                 ; maximo 12 chars + CR
ts_loop:
        ld a,(hl)
        cp '"'
        jr z,ts_done
        cp 'a'
        jr c,ts_store
        cp 'z'+1
        jr nc,ts_store
        and $DF                 ; maiusculas, como na B
ts_store:
        ld (de),a
        inc de
        inc hl
        djnz ts_loop
ext_sn:  jp $D848                ; ?SN
ts_done:
        ld a,e
        cp $8D
        jr z,ext_sn              ; nome vazio
        ld a,13
        ld (de),a
        inc hl
        call $DC11
        defb ','                ; SYNCHK virgula
        call $DEE7              ; DE = endereco
        push de
        call $DC11
        defb ','
        call $DEE7              ; DE = tamanho
        dec hl
        call $DDA0
        or a
        jp nz,ext_sn            ; ':'/lixo apos tamanho: ?SN
        jp ts_b                 ; continua no frag_draw
str_type:                       ; CALL aqui em $E71F (era LD ($0390),A), A=1
        ld ($0390),a            ; flag string original
        ld ($038C),a            ; TYPE=1: resultado string (CHR$/STR$/
        ret                     ; LEFT$/RIGHT$/MID$/literal/concat)

; --- $D3A1 (9): beep_key (cauda orfa da coordenada) ---
        section frag_beepkey
        org $D3A1
beep_key:
        ld a,($00F4)
        or a
        ret z
        jp $C0FC                ; bip original (preserva AF/BC/HL)

; --- $C46E: mul/div originais enxutos (JR/DJNZ), caudas livres ---
        section frag_mul
        org $C46E
mul8:   push bc                 ; entrada $C02A, mesma interface
        push de
        ld hl,0
        ld b,h
        ld d,8
mul_lp: add hl,hl
        rlca
        jr nc,mul_nx
        add hl,bc
mul_nx: dec d
        jr nz,mul_lp
        pop de
        pop bc
        ret
        defb 0                  ; cauda livre $C482
        section frag_div
        org $C483
div16:  ld a,h                  ; entrada $C02D, mesma interface
        cp c
        ret nc
        push bc
        ld b,8
div_lp: add hl,hl
        ld a,h
        jr c,div_sub
        sub c
        jr c,div_nx
        inc hl
        ld h,a
div_nx: djnz div_lp
        scf
        pop bc
        ret
div_sub:
        sub c
        inc hl
        ld h,a
        jr div_nx
        defb 0,0,0              ; cauda livre $C49C-$C49E

; --- $D3DA: ponto PLOT original enxuto, cauda livre ---
        section frag_plot
        org $D3DA
plot_pt:                        ; A=x, B=y; preserva BC/DE/HL
        push bc
        push de
        push hl
        ld e,a                  ; x
        call $C886              ; banco VRAM
        ld l,b
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl               ; y*32
        set 7,h                 ; $8000+y*32
        ld d,0
        ld a,($0358)
        cp 2
        jr z,plot_rg            ; modo 2 = RG, 1/3 = CG
        ld a,e
        and 3
        ld c,a
        inc c                   ; pos+1 iteracoes
        ld a,e
        rrca
        rrca
        and $3F
        ld e,a                  ; byte x/4
        add hl,de
        ld b,$FC                ; mascara RRC 2*(pos+1)
        ld a,($00F6)            ; cor, padrao RRCA 2*(pos+1)
plot_cg_lp:
        rrc b
        rrc b
        rrca
        rrca
        dec c
        jp nz,plot_cg_lp
plot_cg_done:
        ld c,a                  ; padrao
        ld a,($0354)            ; 1=PLOT, 0=UNPLOT
        or a
        ld a,(hl)
        jr z,plot_cg_wr
        and b
        or c
        jr plot_store
plot_cg_wr:
        and b
        jr plot_store
plot_rg:
        ld a,e
        and 7
        ld b,a
        ld c,$80
        jr z,plot_rg_done
plot_rg_lp:
        srl c
        djnz plot_rg_lp
plot_rg_done:
        ld a,e
        rrca
        rrca
        rrca
        and $1F
        ld e,a                  ; byte x/8
        add hl,de
        ld a,($0354)
        or a
        ld a,(hl)
        jr z,plot_rg_un
        or c
        jr plot_store
plot_rg_un:
        ld a,c
        cpl
        and (hl)
plot_store:
        ld (hl),a
        call $C879              ; banco texto
        pop hl
        pop de
        pop bc
        ret
ts_d:   ld ($00FD),hl           ; fim (cabecalho = tamanho)
        call $C4B7              ; SAVE: nome+cabecalho+dados
        jp ts_e                 ; continua no frag_stubs2

        section frag_coordtail
        org $D386               ; corpo coord original (gancho $D383)
ts_c:   add hl,de               ; fim = endereco+tamanho
        jp c,ts_pi
        ld a,h
        cp $C0
        jp nc,ts_pi             ; fim >= $C000: ?PI
        ld ($00FB),bc           ; inicio p/ o nucleo SAVE
        jp ts_d                 ; continua no frag_plot

; --- $D233: DRAW original enxuto (mesmo algoritmo), cauda livre ---
        section frag_draw
        org $D233
draw_line:                      ; H=x1 L=y1 A=x2 B=y2
        ld c,a                  ; C=x2
        ld a,h
        sub c
        jr z,draw_vert          ; dx=0
        jr nc,draw_absx
        neg
draw_absx:
        ld d,a                  ; D=|dx|
        ld a,l
        sub b
        jr z,draw_horiz         ; dy=0
        jr nc,draw_absy
        neg
draw_absy:
        ld e,a                  ; E=|dy|
        cp d
        jr z,draw_diag          ; |dy|=|dx|
        jr nc,draw_steep        ; |dy|>|dx|: maior em y
        ld a,h                  ; raso: x crescente
        cp c
        jr c,draw_sh_slope
        call draw_swap
draw_sh_slope:
        push hl
        push bc
        ld c,d                  ; denominador |dx|
        ld h,e                  ; numerador |dy|
        call draw_slope         ; DE = passo y (ponto fixo)
        pop bc
        pop hl
        ld a,l
        cp b
        jr c,draw_sh_pos
        call draw_negde
draw_sh_pos:
        ld b,h                  ; B=x, C=x fim, HL=y fixo
        ld h,l
        ld l,$80
draw_sh_lp:
        push bc
        ld a,b
        ld b,h
        call plot_pt
        pop bc
        ld a,b
        cp c
        ret z
        inc b
        add hl,de
        jr draw_sh_lp
draw_vert:
        ld a,l
        cp b
        jr nc,draw_v_lp         ; y1>=y2: B=y2, L=y1
        ld l,b                  ; y1<y2: B=y1, L=y2
        ld b,a
draw_v_lp:
        ld a,h
        call plot_pt
        ld a,b
        cp l
        ret z
        inc b
        jr draw_v_lp
draw_horiz:
        ld a,h
        cp c
        jr c,draw_h_lp
        ld h,c                  ; H=x, C=x fim
        ld c,a
draw_h_lp:
        ld a,h
        call plot_pt            ; B=y
        ld a,h
        cp c
        ret z
        inc h
        jr draw_h_lp
draw_steep:
        ld a,l                  ; y crescente
        cp b
        jr c,draw_st_slope
        call draw_swap
draw_st_slope:
        push hl
        push bc
        ld c,e                  ; denominador |dy|
        ld h,d                  ; numerador |dx|
        call draw_slope         ; DE = passo x
        pop bc
        pop hl
        ld a,h
        cp c
        jr c,draw_st_pos
        call draw_negde
draw_st_pos:
        ld c,b                  ; C=y fim, B=y, HL=x fixo
        ld b,l
        ld l,$80
draw_st_lp:
        ld a,h
        call plot_pt
        ld a,b
        cp c
        ret z
        inc b
        add hl,de
        jr draw_st_lp
draw_diag:
        ld a,h
        cp c
        jr c,draw_dg_go
        call draw_swap
draw_dg_go:
        ld a,l
        cp b                    ; carry = y crescente
        push af
draw_dg_lp:
        ld a,h
        ld b,l
        call plot_pt
        ld a,h
        cp c
        jr z,draw_dg_done
        inc h
        pop af
        push af
        jr c,draw_dg_inc
        dec l
        jr draw_dg_lp
draw_dg_inc:
        inc l
        jr draw_dg_lp
draw_dg_done:
        pop af
        ret
draw_swap:                      ; troca extremos H/L <-> C/B
        ld a,h
        ld h,c
        ld c,a
        ld a,l
        ld l,b
        ld b,a
        ret
draw_slope:                     ; H=num, C=den -> DE passo
        ld l,0
        call div16              ; HL = num*256/den
        ld e,l
        ld d,0
        ret
draw_negde:
        xor a
        sub e
        ld e,a
        sbc a,a
        ld d,a
        ret
ts_b:   pop bc                  ; BC = endereco
        ld a,b
        or a
        jp z,ts_pi              ; endereco < $0100: ?PI
        ld a,d
        or e
        jp z,ts_pi              ; tamanho 0: ?PI
        push hl                 ; texto apos os args
        ld h,b
        ld l,c
        jp ts_c                 ; continua no frag_coordtail

; --- caudas mortas auditadas (ganchos das correcoes) ---
        section frag_tail1
        org $CF3D               ; cauda do WIDTH original (4)
init2_tail:                     ; A=0 (vem do init2)
        ld ($0353),a            ; paleta CSS=0 (hook NOP em $CEAE)
        ret
        section frag_tail2
        org $D4C2               ; porta GR original (6)
ext_list:
        ld de,$DCE0
        jp ext_expand
        section frag_tail3
        org $C468               ; leitura AY original (6)
ext_edit:
        ld de,$D0D3
        jp ext_expand
        section frag_tail4
        org $D48F               ; corpo HOME original (4)
        defb 0,0,0,0
        section frag_tail5
        org $D4D9               ; JP $D4AC do HGR original (3)
        defb 0,0,0
        section frag_tail6
        org $D465               ; cauda do TEXT original (2)
        defb 0,0
        section frag_tail7
        org $C562               ; cabeca IRQ original (2)
        defb 0,0
