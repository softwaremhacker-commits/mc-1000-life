; Tokens novos $E0-$E7: ganchos e stubs do banco 0.
; As areas sao codigo que saiu com a sintaxe nova: a
; verificacao textual do CIRCLE ($F6D1-$F6FD) e os desvios
; por digito de GR6/HGR2/COLOR2 ($F626/$F6B6/$F682). O
; casamento, a expansao no LIST e o despacho moram no banco
; 1 (secao tokext do bootstrap, $D000); aqui ficam so os
; trampolins. Tabela original ($D591) e despacho original
; ($D6EB) intocados.
gate_b1 equ $FFA5               ; bloco comum $FF9F-$FFFF

; ===== $F6D1: tokenizador + despacho (ex-circle_check) =====
        section tokz
        org $F6D1
tokz_stub:                      ; JP aqui em $DA18; HL=fonte,
                                ; DE=destino, B=1o char, C=contagem
        ld a,(hl)
        and $5F                 ; letra (maiuscula/minuscula)?
        cp 'A'
        jr c,tokz_old           ; operador/simbolo: tabela original
        call gate_b1            ; casamento $E0-$E7 (banco 1);
        defw @TOK_MATCH@        ; gate retorna na instrucao abaixo
        jr nc,tokz_old          ; sem casamento: tabela original
        jp z,$DA83              ; TSAVE: resto da linha cru
        jp $DA6B                ; token gravado: segue o laco
tokz_old:
        push de
        ld de,$D590             ; tabela original - 1
        jp $DA1C
disp_stub:                      ; JP aqui em $DD8D; A=token-$80,
                                ; HL=token, pilha=[$DD4E]
        cp $36
        jp c,$DD92              ; comando original: tabela $D6EB
        cp $68
        jp nc,$D848             ; acima de $E7: ?SN, como antes
        ld b,a                  ; $60-$67 p/ o despacho do banco 1
        call gate_b1
        defw @TOK_DISPATCH@
        ret                     ; volta ao $DD4E (pilha do despacho)
tokz_end:

; ===== $F626: GR puro + LET sem gate (ex-desvio GR6) =====
        section grpatch
        org $F626
gr_handler:                     ; JP aqui em $D4A9; A/HL=argumento
        cp ':'
        jr z,gr_go
        or a
        ret nz                  ; lixo: $DD4E da ?SN
gr_go:
        ld a,1                  ; GR: modo 1
        jp $D4AC
let_bypass:                     ; JP aqui em $DFD7 (CMD_LET);
                                ; HL/A=variavel, pilha=[$DD4E]
        ld bc,$DFDA             ; retorno como no CMD_LET original
        push bc                 ; (o let_dispatch dos inteiros
        jp $0076                ; reconhece o $DFDA na pilha)
grpatch_end:

; ===== $F682: COLOR puro + terminador do CIRCLE =====
        section colorpatch
        org $F682
circle_term:                    ; CALL aqui em $F775; HL=apos o R
        ld a,(hl)
        or a
        ret z                   ; fim da linha
        cp ':'
        ret z                   ; proximo comando
        jp $D848                ; lixo (inclusive ')'): ?SN
color_handler:                  ; JP aqui em $D528; A/HL=argumento
        xor a                   ; COLOR: paleta 0
        defb $18,$00            ; JR $F68E: grava paleta, le '=expr'
colorpatch_end:

; ===== $F6B6: HGR puro (ex-desvio HGR2) =====
        section hgrpatch
        org $F6B6
hgr_handler:                    ; JP aqui em $D4D6; A/HL=argumento
        cp ':'
        jr z,hgr_go
        or a
        ret nz                  ; lixo: $DD4E da ?SN
hgr_go:
        ld a,1                  ; HGR: paleta 1 (preto/branco)
        jp $F6C9                ; grava paleta, modo 2, GR comum
str_type_tramp:                 ; $F6C1: retorno de funcao de
        ex af,af'               ; string com inteiros ativos
        ld a,1                  ; (CLEAR2): TYPE=1 (string) sem
        ld ($038C),a            ; tocar AF/BC/DE/HL principais;
        ex af,af'               ; inserido na pilha pelo
        ret                     ; func_tramp (banco 3)
hgrpatch_end:
