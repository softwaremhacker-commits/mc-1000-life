; MC-1000B (PL48) -- residente CLEAR2 + COLUMN 80 (mono 64x32
; HGR) + COLUMN 32 em GR/GR6 (colorido 32 colunas), blocos de
; fita no TOPO da RAM de 48 KiB da expansao PL48, liberando o
; maximo p/ o BASIC: inteiros INT48 1908 B em $B88C-$BFFF
; (magic 'IA' em $B8E6, 954 palavras, himem $B88B) e texto
; TXPRB 1430 B logo abaixo, $B2F6-$B88B (magic em $B87E, 710
; palavras, himem $B2F5); os dois juntos himem $B2F5. Texto
; embaixo de proposito: CAPCUR fica sempre o menor teto, como
; nos 16 KiB, sem codigo extra. Derivado do residente4
; (MC-1000A coluna-sem-usr, blocos em $326A/$3800): so mudam
; bases/tetos/nomes de bloco (TXPRB/INT48 -- as fitas antigas
; TXPRN/INT32 sao puladas pelo loader, pois o codigo delas tem
; enderecos absolutos da base antiga) e a guarda ram48: sem
; PL48 (himem do boot $3FFF) CLEAR2/COLUMN dao ?FI imediato,
; sem pedir fita e sem tocar programa/variaveis. WIDTH e so
; largura; USR livre; nenhum comando sacrificado.
; Loader generico parametrizado em RAM: $00CD CAPCUR (teto himem
; vigente, $FFFF=nenhum), $00CF DEST, $00D1 NAMEPTR, $00D3 MAGIC,
; $00D5 WORDS, $00D7 ACTMODE (0 int, 1 mono, 2 colorido), $00D8
; TXFLAG (payload TXPRB carregado em $B2F6: 0 nao, 1 sim), $00DB
; MODE (modo de texto ativo, posto pelo payload: 0 nenhum, 1 mono,
; 2 colorido). Tetos = base-1: o heap de strings inclui o byte do
; himem (1a string grava nele). Uma tabela so (tx_table, 10 B sem
; ACTMODE: set_common copia $00CD..$00D6 e preserva o ACTMODE
; pedido); magic/checksum unicos do TXPRB.
; Gatilhos: COLUMN 80 -> tx_go(1) (MODE=1: nada); COLUMN 32 no
; mono -> direto ao colorido GR6; COLUMN 32 em GR/GR6 -> tx_go(2)
; (MODE=2: nada, sair e TEXT ou COLUMN 80); COLUMN 32 em
; TEXT/HGR/HGR2 -> texto normal. tx_go: TXFLAG=1 e payload
; integro -> ativa via $B2FC sem fita e sem CLEAR (variaveis
; preservadas); senao tx_load desativa o modo vigente ($B2F9) e
; carrega da fita (teto $B2F5, CLEAR, loader generico, blocos de
; outro nome pulados, ?FI se invalido, sem fita repete pedindo).
; Contrato do payload: entradas $B2F6 install, $B2F9 deactivate,
; $B2FC activate, $B2FF putchar, $B302 vtab; HOME no modo ativo
; manda CHR$(26) ao putchar; activate poe MODE/DLNG/WIDTH_CUR e
; PRESERVA HL; deactivate poe MODE=0, $000F=0, GFX_MODE=TEXT,
; DLNG=32, WIDTH_CUR=255 e preserva HL. $000F=1 trava
; GR/GR6/HGR/HGR2 com ?TI no modo de texto; PLOT/CIRCLE desenham
; sobre o texto. Paleta $0353: init2 poe 0 e o hook NOP em $CEAE
; impede o cold start de sobrescrever. Warm reset: MODE=0,
; TXFLAG preservado (reativacao sem fita), himem=CAPCUR se houver
; payload/inteiros; boot frio zera TXFLAG/MODE (init2).
;
; Vetores V0..V29 em RAM $0070-$00C9 (JP destino), FLAG $00CA.
; Boot frio: resident_init poe os destinos originais (AB%/AB! ->
; ?SN). CLEAR2: baixa himem p/ $B88B, valida/carrega INT48 da
; fita p/ $B88C, ativa (LDIR da tabela de JP) e retorna de onde
; foi chamado. Payload inteiros: 1908 B, tabela 30 JP + 'IA' em
; $B8E6 + codigo $B8EE, checksum soma16 palavras LE == 0.
IMGLEN_WORDS equ 954    ; 1908/2; build_clear2.py confere com payload.bin

; ===== $FF9F: init de vetores + tabela + tx_load2 (94/97) =====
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
        jp init2                ; FLAG/CAPCUR/TXFLAG/MODE/OVFLIT/TYPE
vec_table:                      ; destinos originais V0..V29
        defw suffix_stub,$E395,$E484,$ED2B,alloc_stub,array_stub
        defw offset_stub,$E7D8,$ED22,primary_stub,$E2D0,oppush_stub
        defw $E2BF,$EE72,$EA95,$EBCD,$EC2B,$EF8A,$E3DA,$E3D9,$E414
        defw neg_stub,$EE96,$EDEF,func_stub,$ED11,$EA8C,$D9C7,$EAFE
        defw $E2C0
tx_load2:                       ; continuacao do tx_load (frag_capb)
        call nz,$B2F9           ; desativa modo vigente, se houver
        call set_common         ; parametros TXPRN (ACTMODE preservado)
        jp tx_load3

; ===== $F8AF: CLEAR2/CLEAR + stub (64/81; tx32_table removida) =====
        section frag_check
        org $F8AF
clear2_check:                   ; JP aqui em $DF1F; HL/A = char apos token
        cp '2'
        jr nz,plain_clear
        dec hl                  ; byte anterior: token (CLEAR2) ou espaco
        ld a,(hl)               ; (CLEAR 2 = string space 2, original)
        inc hl
        cp ' '
        jr z,plain_clear
        inc hl                  ; char seguinte: digito = CLEAR25 original
        ld a,(hl)
        dec hl
        sub '0'
        cp 10
        jr c,plain_clear
do_clear2:                      ; HL no '2', pilha: [retorno $DD4E]
        call ram48              ; sem PL48: ?FI limpo, sem fita
        push hl
        call set_int
        pop hl
        pop bc
        ld ($00CB),bc           ; salva retorno (pagina zero livre;
                                ; $0370 e SAVBC dos operadores!)
        ld bc,clear2_cont
        push bc                 ; continuacao apos a cauda do CLEAR
        call $DDA0              ; CHRGET args; Z = sem args (0 ou ':')
        jp z,c2_noargs
        jp parse_args
plain_clear:                    ; HL = primeiro char apos o token
        ld a,(hl)
        or a
        jr z,plain_noargs
        cp ':'
        jr z,plain_noargs
        jp plain2               ; ativo? parse com teto CAPCUR
plain_noargs:
        jp pn2                  ; ativo e himem> CAPCUR? limita
to_d9b1:
        jp $D9B1
array_stub:                     ; CALL V5 em $E56E (array existente)
        ld a,($038F)
        ret
ram48:                          ; MC-1000B e p/ a PL48 (48 KiB): os
        ld a,($0393)            ; blocos moram no topo ($B2F6+). Sem
        cp $B0                  ; expansao o himem do boot fica em
        jp c,c2_error           ; $3FFF: ?FI imediato, sem pedir
        ret                     ; fita e sem tocar programa/vars
; ===== $FCB5: parse/teto + nome + stub + tx_load5 (75/75) =====
        section frag_parse
        org $FCB5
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
        defb "INT48",13
offset_stub:                    ; JP V6 em $E5FC (indice x4)
        add hl,hl
        add hl,hl
        pop bc
        add hl,bc
        jp $E600
tx_load5:                       ; cauda do tx_load: pilha [cont]
        ld ($00CB),de           ; retorno $DD4E salvo p/ act_ret
        push bc                 ; continuacao clear2_cont
        jp c2_noargs            ; teto $30FF + CLEAR + loader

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
        ld hl,$B88C
        ld de,$0070
        ld bc,90
        ldir                    ; tabela de 30 JP do payload -> vetores
        ld a,1
        ld ($00CA),a            ; FLAG=1
act_ret:
        pop hl                  ; texto apos os args
        ld bc,($00CB)
        push bc                 ; retorno $DD4E salvo
        ret                     ; prompt ou proxima instrucao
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
MAGIC_TX equ $B87E      ; payload TXPRN 1430 B: 'IA' em $37F2
WORDS_TX equ 710        ; prefixo validado 1420/2 (estado 10 B fora)

; --- $C271 (53/53): tx_go + col32 (corpo orfao cas_byte) ---
        section frag_col80
        org $C271
tx_go:                          ; A=1 (mono) ou 2 (colorido); HL=texto,
                                ; pilha [retorno $DD4E] (igual COLUMN)
        ld ($00D7),a            ; ACTMODE = modo pedido
        call ram48              ; sem PL48: ?FI limpo, sem fita
        ld a,($00D8)            ; TXFLAG: payload TXPRN ja carregado?
        or a
        jp z,tx_load            ; nao: carrega da fita (uma vez so)
        push hl
        call set_common         ; parametros do TXPRN
        call validate           ; integro?
        pop hl
        jp nz,tx_load           ; corrompido: recarrega da fita
        jp $B2FC                ; ativa sem fita/sem CLEAR (alternar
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
        jr nc,col32_exit        ; TEXT/HGR/HGR2: sai p/ o texto
        ld a,2
        jr tx_go                ; carrega (1a vez) ou ativa sem fita
col32_exit:                     ; aqui MODE=0 (mono tratado acima,
        xor a                   ; colorido tem GFX impar)
        jp $D50D                ; $000F=0 + HOME_INIT 32 colunas

; --- $C23D (27): set_int/set_copy (corpo orfao cas_cal) ---
        section frag_set
        org $C23D
set_int:
        ld a,($00CE)            ; CAPCUR alto < $38: teto menor vigente
        cp $B9
        jr c,si_copy
        ld hl,$B88B
        ld ($00CD),hl
si_copy:
        ld hl,int_table
set_copy:                       ; tabela 9 B -> $00CF..$00D7
        ld de,$00CF
        ld bc,9
        ldir
        ret

; --- $C13A (26/26): init2 + paleta (corpo orfao cas_pulse) ---
        section frag_init2
        org $C13A
init2:                          ; retorna A=0 p/ $CE98
        xor a
        ld ($00CA),a            ; FLAG inteiros
        ld ($00D8),a            ; TXFLAG
        ld ($00DB),a            ; MODE
        ld ($0353),a            ; paleta CSS=0 (hook NOP em $CEAE)
        ld hl,$FFFF
        ld ($00CD),hl           ; CAPCUR = nenhum teto
        ld hl,$038B
        ld (hl),a               ; OVFLIT
        inc hl
        ld (hl),a               ; TYPE
        ret

; --- $D386 (16/17): tx_table + nome (corpo orfao coord) ---
        section frag_txtab
        org $D386
tx_table:                       ; 10 B p/ $00CD..$00D6 + nome
        defw $B2F5,$B2F6,tape_name_tx,MAGIC_TX,WORDS_TX
tape_name_tx:
        defb "TXPRB",13

; --- $EE7A (9): int_table (corpo orfao fin_exp_sat) ---
        section frag_inttab
        org $EE7A
int_table:
        defw $B88C,tape_name,$B8E6,IMGLEN_WORDS
        defb 0                  ; ACTMODE inteiros

; --- $CCDA (37/37): PUTCHAR/VTAB + col80 (orfao shape_coll) ---
        section frag_stubs1
        org $CCDA
putchar_stub:                   ; JP aqui em $C897; C=caractere
        ld a,($00DB)
        or a
        jp nz,$B2FF             ; putchar_print do payload TXPRN
        push hl
        push de
        push bc
        jp $C89A                ; PUTCHAR original apos o JP
vtab_stub:                      ; JP aqui em $E13A; E=linha
        ld a,($00DB)
        or a
        jp nz,$B302             ; vtab do payload TXPRN
        ld b,e
        call $E127              ; VTAB_CHECK (patch cobre $E13A-$E13C)
        jp $E13E
col80:                          ; JP Z aqui em $D508 (sem placa 80)
        ld a,($00DB)            ; MODE=1 ja mono 64 colunas: nada
        dec a
        ret z
        ld a,1                  ; MODE=0 carrega (1a vez)/ativa;
        jp tx_go                ; MODE=2 colorido: troca sem fita

; --- $C0FF (31/32): HOME/TEXT + cap_set (corpo orfao beep) ---
        section frag_stubs2
        org $C0FF
home_stub:                      ; JP aqui em $D48C
        ret nz
        ld a,($00DB)
        or a
        jr z,home_orig
        ld c,26                 ; HOME no modo ativo = CHR$(26) no
        jp $B2FF                ; putchar do payload (limpa e canto,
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
plain2:                         ; CLEAR com args: teto se algo ativo
        ld a,($00CE)            ; CAPCUR alto $FF = nada ativo
        inc a
        jr nz,plain_act
        jp $DF22                ; CLEAR original
plain_act:
        jp parse_args
tx_load4:                       ; pilha [cont][retorno $DD4E]
        pop bc                  ; cont (clear2_cont)
        pop de                  ; retorno $DD4E
        jp tx_load5
col32_mono:                     ; mono -> colorido GR6 direto:
        call $B2F9              ; deactivate (MODE=0, $000F=0)
        ld a,3
        call $D4AC              ; entra GR6 (GFX=3, porta+paleta,
                                ; limpa VRAM; preserva HL)
        ld a,2
        jp tx_go                ; valida e ativa sem fita; payload
                                ; corrompido recarrega (tx_load)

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
        jp tx_load2             ; (call nz,$B2F9 la; pilha intacta)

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
        jp c,to_d9b1
        jp z,to_d9b1
        jp c2_noargs

; --- $C0CE (11/12): act_tx (corpo orfao impressora) ---
        section frag_acttx
        org $C0CE
act_tx:                         ; ACTMODE 1 (mono) ou 2 (colorido)
        ld a,1
        ld ($00D8),a            ; TXFLAG = TXPRN recem-carregado
        call $B2FC              ; activate do payload (le ACTMODE)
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
        call nz,$B2F9           ; deactivate do payload TXPRN
        jp text_tail
tx_load3:                       ; pilha [texto][cont][retorno]
        pop hl                  ; texto
        jp tx_load4

; --- $C59D (6/13): set_common (cauda orfa IRQ, ex-warm2b) ---
        section frag_setcommon
        org $C59D
set_common:                     ; parametros do TXPRN p/ $00CD..$00D6
        ld hl,tx_table          ; (ACTMODE $00D7 preservado)
        jp set_copy10
