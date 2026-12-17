; MC-1000B incorporada (PL48, 27C512 4 bancos): residente banco 0.
; CLEAR2/COLUMN/driver SD executam de ROM paginada (bancos 2/3),
; sem carga de fita/SD, sem magic/checksum, sem controle de
; carregado. Estado em RAM de sistema, himem sempre no topo $BFFF:
; a ROM B so existe na PL48, RAM de 48 KiB sempre presente. Gate generico no bloco comum $FF9F-$FFFF (identico
; nos 4 bancos): stub = CALL gate_bN / DW alvo / RET (6 B);
; pilha de bancos na pilha do Z80 (banco anterior empilhado).
; CURBANK $003B. ACTMODE $006B, MODE $006E, FLAG $00CA.

; ===== bloco comum $FF9F-$FFFF (identico nos 4 bancos) =====
        section frag_init
        org $FF9F
gate_b0:
        di
        exx
        ld b,0
        jr gate_in
gate_b1:
        di
        exx
        ld b,1
        jr gate_in
gate_b2:
        di
        exx
        ld b,2
gate_in:
        ex af,af'
        pop hl                  ; dados inline: DW alvo
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        push hl                 ; retorno do stub
        ld a,($003B)            ; banco anterior
        push af
        ld a,b                  ; banco destino
        ld ($003B),a
        out ($0A),a
        ld bc,gate_ret
        push bc
        push de
        exx
        ex af,af'
        ret                     ; salta ao handler
gate_ret:
        di
        ex af,af'
        exx
        pop af                  ; banco anterior
gate_ret2:
        ld ($003B),a
        out ($0A),a
        exx
        ex af,af'
        ei
        ret
gate_tail:                      ; pilha: [alvo][gate_ret][banco][ret]
        di
        ex af,af'
        exx
        pop bc                  ; alvo (banco 0)
        pop de                  ; descarta gate_ret+banco+stub
        pop de
        pop de
        push bc                 ; alvo
        xor a
        jr gate_ret2            ; banco 0, RET ao alvo (DE preservado)

stub_int2:
        call gate_b3
        defw $C7CB
        ret
stub_int19:
        call gate_b3
        defw $C385
        ret
irq_gate:                       ; vetor $0038: IRQ sempre no banco 0
        push af
        ld a,($003B)            ; CURBANK (banco interrompido)
        push af
        xor a
        out ($0A),a
        call $C55F              ; IRQ original (musica/JOBM)
        pop af
        out ($0A),a             ; volta ao banco interrompido
        pop af
        ei
        reti
; ===== $F8AF: CLEAR2 (token $E6) + ativacao inteiros =====
; CLEAR puro vai direto ao corpo original $DF22 (gancho em
; $DF1F); o CLEAR2 chega aqui pelo despacho de tokens novos
; (banco 1), com HL no token $E6 e pilha [retorno $DD4E]: o
; CHRGET abaixo avanca do token p/ os argumentos, como antes
; avancava do '2'.
        section frag_check
        org $F8AF
do_clear2:                      ; HL no token $E6, pilha: [retorno $DD4E]
        pop bc
        ld ($00CB),bc           ; retorno do despachante
        ld bc,clear2_cont
        push bc
        call $DDA0              ; CHRGET args
        jp z,c2_noargs
        jp parse_args
clear2_cont:                    ; apos o CLEAR: ativa inteiros da ROM;
        push hl                 ; HL = texto (':' ou fim da linha),
        call gate_b3            ; empilhado p/ o act_ret desempilhar:
        defw $C855     ; sem isso ele pegava o sentinela 0
        nop                     ; da pilha resetada e o programa
        jp act_ret              ; encerrava no prompt (HL=0); NOP
                                ; mantem os stubs seguintes no lugar
stub_init:
        call gate_b1
        defw $F636
        ret
stub_save:
        call gate_b1
        defw $F1BD
        ret

stub_list:
        call gate_b1
        defw $F20C
        ret
char_tela:                      ; A=0: chamador faz tela
        ret
char_prn:                       ; PR#0/PR#1/PR#2: Centronics PL48
        or a
        ret z                   ; PR#0: A=0, tela
        xor a                   ; func 0 = imprime C (mailbox)
        ld ($02D1),a
        jp stub_io              ; A=1 pronto; A=2 chamador faz tela
tok_list_stub:                  ; JP aqui em $DCC9; A=token, HL=proximo
        cp $E0
        jr c,tok_list_old
        cp $E8
        jr nc,tok_list_old
        call gate_b1            ; token novo: expande sem os
        defw $D0A0       ; espacos ao redor (banco 1);
        jp $DCAB                ; gate retorna aqui: laco do LIST
tok_list_old:                   ; token original: espacos como sempre
        push af
        ld a,' '
        jp $DCCC

; ===== $FCB5: parse dos args do CLEAR2 (sem teto) =====
        section frag_parse
        org $FCB5
parse_args:                     ; HL = 1o char dos args
        call $DEE7              ; DE = espaco de strings
        dec hl
        call $DDA0
        push hl
        ld hl,($0392)           ; himem padrao = atual
        jr z,apply_clear
        pop hl
        call $DC11
        defb ','
        push de
        call $DEE7              ; DE = himem do usuario
        dec hl
        call $DDA0
        jp nz,$D848             ; lixo: ?SN
        ex (sp),hl
        ex de,hl
        jr apply_clear
c2_noargs:
        push hl
        ld de,($0345)
        ld hl,($0392)
        push hl
        or a
        sbc hl,de
        ex de,hl
        pop hl
apply_clear:
        jp $DF41                ; valida, limpa vars, RET continuacao
stub_int0:
        call gate_b3
        defw $C00D
        ret
gate_b3:
        di
        exx
        ld b,3
        jp gate_in
offset_stub:                    ; JP V6 em $E5FC
        add hl,hl
        add hl,hl
        pop bc
        add hl,bc
        jp $E600
; ===== $CC2C: stubs inteiros V5-V17 =====
        section frag_cont
        org $CC2C
stub_int4:
        call gate_b3
        defw $C2A4
        ret
stub_int3:
        call gate_b3
        defw $C7F1
        ret
stub_int7:
        call gate_b3
        defw $C2D0
        ret
stub_int8:
        call gate_b3
        defw $C2DA
        ret
stub_int9:
        call gate_b3
        defw $C2E6
        ret
stub_int10:
        call gate_b3
        defw $C80F
        ret
stub_int11:
        call gate_b3
        defw $C307
        ret
stub_int12:
        call gate_b3
        defw $C78B
        ret
stub_int13:
        call gate_b3
        defw $C36D
        ret
stub_int14:
        call gate_b3
        defw $C371
        ret
stub_int15:
        call gate_b3
        defw $C375
        ret
stub_int16:
        call gate_b3
        defw $C379
        ret
stub_int17:
        call gate_b3
        defw $C37D
        ret

; ===== $CC7C: func_stub =====
        section frag_func
        org $CC7C
func_stub:
        ld bc,$D561
        ret
; ===== $CC81: stubs inteiros V18-V26 =====
        section frag_val
        org $CC81
stub_int20:
        call gate_b3
        defw $C389
        ret
stub_int21:
        call gate_b3
        defw $C527
        ret
stub_int22:
        call gate_b3
        defw $C55E
        ret
stub_int23:
        call gate_b3
        defw $C5E4
        ret
stub_int24:
        call gate_b3
        defw $C823
        ret
stub_int25:
        call gate_b3
        defw $C733
        ret
stub_int26:
        call gate_b3
        defw $C7BC
        ret
stub_int27:
        call gate_b3
        defw $C838
        ret

stub_int18:
        call gate_b3
        defw $C381
        ret
; ===== $CF41: retorno/erro + stubs originais =====
        section frag_act
        org $CF41
act_ret:
        pop hl                  ; texto apos os args
        ld bc,($00CB)
        push bc
        ret
suffix_stub:                    ; JP V0 em $E4A9 (inteiros inativos)
        sub '$'
        jr nz,suf_go
        inc a
        ld ($0390),a
        rrca
        add a,c
        ld c,a
        call $DDA0
suf_go:
        jp $E4B7
oppush_stub:
        push bc
        ld bc,$E2DF
        push bc
        jp $E332
neg_stub:
        ld d,$7D
        call $E2D3
        jp $E386
stub_int5:
        call gate_b3
        defw $C2B1
        ret
stub_io:                        ; E/S PL48 banco 1 (mailbox $02D0)
        call gate_b1
        defw $C000
        ret
; ===== $DB30: warm (himem = topo) =====
        section frag_warm
        org $DB30
warm_cap:
        jp wc_store
varload_stub:
        call $E484
        jp $0073
; ===== $EA18 =====
        section frag_wcstore
        org $EA18
wc_store:
        ld ($0392),hl
        ret
; ===== $C271: tx_go/col32 =====
        section frag_col80
        org $C271
tx_go:                          ; A=1 mono, 2 colorido; HL=texto
        ld ($006B),a            ; ACTMODE
        jr stub_tx_activate     ; ativa da ROM, variaveis preservadas
col32:
        ld a,($006E)            ; MODE
        dec a
        jp z,col32_mono
        dec a
        ret z                   ; ja colorido: nada
        ld a,($0358)
        rra
        jr nc,col32_exit
        ld a,2
        jr tx_go
col32_exit:
        jp $D50D
; gate_tail_x mora no bootstrap do banco 1 (gate_tail_x1):
; sem copia do banco 0 nos bancos de extensao.
stub_int29:
        call gate_b3
        defw $C726
        ret
char_fast:                      ; CHAR_OUT sem passar pelo banco 1:
        ld a,($0128)            ; PRDEST; C=caractere
        cp 3
        jp c,char_prn           ; PR#0/PR#1/PR#2 no banco 0
        ld a,($006D)            ; SDSTATE
        and $10                 ; so PRINT/LIST vai p/ o arquivo
        jp z,char_tela          ; OK/erro/prompt continuam na tela
        call stub_drv_char      ; 1 gate direto p/ o driver (banco 2)
        ret                     ; A=$10: pronto, sem tela

; ===== $C23D: stubs texto =====
        section frag_set
        org $C23D
stub_tx_install:
        call gate_b2
        defw $CE90
        ret
stub_tx_deactivate:
        call gate_b2
        defw $D10E
        ret
stub_tx_activate:
        call gate_b2
        defw $D0C4
        ret
stub_tx_putchar:
        call gate_b2
        defw $D154
        ret

; ===== $C13A: init2 =====
        section frag_init2
        org $C13A
init2:                          ; retorna A=0
        xor a
        ld ($00CA),a            ; FLAG inteiros
        ld ($006E),a            ; MODE texto
        ld ($0353),a            ; paleta CSS=0
        ld hl,$038B
        ld (hl),a               ; OVFLIT
        inc hl
        ld (hl),a               ; TYPE
        ret
stub_load:
        call gate_b1
        defw $F1D4
        ret
; ===== $D386: stubs SD =====
        section frag_txtab
        org $D386
stub_tload:
        call gate_b1
        defw $F22A
        ret
stub_pr:
        call gate_b1
        defw $F23B
        ret

alloc_stub:
        ld de,4
        ret
; ===== $EE7A: stub SD =====
        section frag_inttab
        org $EE7A
stub_char:
        jp char_fast
stub_drv_char:
        call gate_b2
        defw $C334
        ret

; ===== $CCDA: PUTCHAR/VTAB/col80 =====
        section frag_stubs1
        org $CCDA
putchar_stub:
        ld a,($006E)
        or a
        jp nz,stub_tx_putchar
        push hl
        push de
        push bc
        jp $C89A
vtab_stub:
        ld a,($006E)
        or a
        jp nz,stub_tx_vtab
        ld b,e
        call $E127
        jp $E13E
col80:
        ld a,($006E)
        dec a
        ret z                   ; ja mono: nada
        ld a,1
        jp tx_go
; ===== $C0FF: HOME/TEXT =====
        section frag_stubs2
        org $C0FF
home_stub:
        ret nz
        ld a,($006E)
        or a
        jr z,home_orig
        ld c,26
        jp stub_tx_putchar
home_orig:
        push hl
        call $C7CE
        pop hl
        ret
stub_debug_exit:
        call gate_b1
        defw $F70D
        ret
stub_int6:
        call gate_b3
        defw $C2C0
        ret
; ===== $CAE2: col32_mono + stubs SD =====
        section frag_stubs3
        org $CAE2
col32_mono:
        call stub_tx_deactivate
        ld a,3
        call $D4AC              ; GR6
        ld a,2
        jp tx_go
array_stub:
        ld a,($038F)
        ret
stub_main:
        call gate_b1
        defw $F4E3
        ret
stub_print:
        call gate_b1
        defw $F262
        ret

; ===== $CCBD: warm2 + stub SD =====
        section frag_warm2
        org $CCBD
warm2:
        xor a
        ld ($006E),a            ; MODE=0
        dec a                   ; A=255
        ld ($0342),a            ; WIDTH_CUR padrao
        jp wc_store             ; himem = topo (HL do warm_exit)
stub_input:
        call gate_b1
        defw $F274
        ret

stub_int28:
        call gate_b3
        defw $C841
        ret
; ===== $C19B: stubs SD =====
        section frag_cap
        org $C19B
stub_exit:
        call gate_b1
        defw $F2C4
        ret
list_print_ram:                 ; HL=palavra em RAM terminada em 0
        ld a,(hl)               ; (LIST de token novo: um gate
        inc hl                  ; por palavra, nao por caractere)
        or a
        ret z
        call $DC1C
        jr list_print_ram
; LET nao atravessa mais o gate: BEEP/TSAVE/CIRCLE viraram
; tokens ($E0/$E1/$E2/$E7) e a atribuicao volta a ser so
; banco 0 (let_bypass em tokext0.asm, gancho em $DFD7).

; ===== $C1B8: stubs SD =====
        section frag_capb
        org $C1B8
stub_err:
        call gate_b1
        defw $F2DC
        ret
stub_warm:
        call gate_b1
        defw $F4FE
        ret

; ===== $E4AC: stub SD =====
        section frag_pn
        org $E4AC
stub_debug:
        call gate_b1
        defw $F6DF
        ret

; ===== $D52B: stub SD + print/list entry =====
        section frag_pnb
        org $D52B
stub_int1:
        call gate_b3
        defw $C0C5
        ret
stub_lineinput:
        call gate_b1
        defw $F72D
        ret

; ===== $C0CE: stubs texto cursor =====
        section frag_acttx
        org $C0CE
stub_tx_blink:
        call gate_b2
        defw $D2A0
        ret
stub_tx_show:
        call gate_b2
        defw $D239
        ret

; ===== $E701: primary_stub =====
        section frag_prim
        org $E701
primary_stub:
        xor a
        ld ($0390),a
        jp $E348
; ===== $C2A6: text_stub =====
        section frag_text
        org $C2A6
text_stub:
        ret nz
        ld a,($006E)
        or a
        call nz,stub_tx_deactivate
        xor a
        ld ($0358),a            ; GFX_MODE=TEXT
        jp $D467
; ===== $C59D: stubs texto =====
        section frag_setcommon
        org $C59D
stub_tx_hide:
        call gate_b2
        defw $D26F
        ret
stub_tx_vtab:
        call gate_b2
        defw $D138
        ret

