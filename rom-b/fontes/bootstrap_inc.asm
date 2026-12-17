; Bootstrap SD incorporado (banco 1): ganchos de comando, gate
; p/ o driver no banco 2, init/warm/DEBUG. Sem instalacao:
; driver, texto e inteiros moram em ROM paginada.

SDFLAG   equ $006C
SDSTATE  equ $006D              ; bits0-1 modo arq1, bits2-3 modo arq2,
                                ; bit4 PRINT/LIST no destino do PR# ativo
                                ; (arquivo PR#3/PR#4 ou serial PR#5)
SER_PUSHF equ $01FB             ; pushback do INPUT serial (PR#5)
SDRES    equ $00F0              ; PEEK 240: resultado/quantidade
SDERR    equ $00F1              ; PEEK 241: codigo de erro SD
SDCOUNT  equ $00F2              ; PEEK 242: bytes lidos (baixo)
SDCOUNTH equ $00F3              ; PEEK 243: bytes lidos (alto)
PRDEST   equ $0128
NAMEBUF  equ $01A5              ; nome 8.3 normalizado (driver)
EXPRKIND equ $00EF              ; 0 arquivo, 1 /diretorio, 2 ..
gate_b0 equ $FF9F
gate_tail equ @GATE_TAIL@
gate_b2 equ @GATE_B2@
irq_gate equ @IRQ_GATE@
CURBANK equ $003B

        org $F1BD
; ===== ganchos de comando (HL=texto, A=1o char apos o token) =====
; SAVE/LOAD: nome entre aspas sozinho = SD literal (como antes);
; expressao string (variavel, concatenacao, funcao) = SD com o
; nome avaliado; nome nu legado = fita. B=funcao expressao no
; driver (13-16), C=funcao literal (0-3). Classificacao e
; avaliacao na area grafica (classify_name/star_classify).
save_hook:                      ; JP aqui em $E9AA
        cp '*'
        jr z,save_star
        ld bc,$0D00             ; expr 13, literal 0
        jp classify_name
save_legacy:
        ld bc,$E9B4
        push bc
        jp gate_tail                ; SAVE de fita intacto
save_star:
        ld bc,$0F02             ; expr 15, literal 2
        jp star_classify
load_hook:                      ; JP aqui em $EA1D
        cp '*'
        jr z,load_star
        ld bc,$0E01             ; expr 14, literal 1
        jp classify_name
load_star:
        ld bc,$1003             ; expr 16, literal 3
        jp star_classify
seq_or_prog:                    ; B=0 SAVE/1 LOAD literal, HL na aspa
        push hl                 ; diretorio (/NOME, ..) sem PR# tambem
        inc hl
        ld a,(hl)
        pop hl
        cp '/'
        jr z,seq_force
        cp '.'
        jr z,seq_force
        ld a,(PRDEST)
        cp 3
        jp c,sd_dispatch
seq_force:
        ld a,b
        add a,6
        ld b,a
        jp sd_dispatch
load_legacy:
        ld bc,$EA25
        push bc
        jp gate_tail                ; LOAD de fita intacto
sd_dispatch:                    ; B=funcao, HL=texto
        call gate_b2
        defw @DRV_DISPATCH@
        ret
list_hook:                      ; JP aqui em $DC4F
        cp '"'
        jr nz,list_numeric
        ld b,4                  ; LIST string: diretorio do SD
        jp sd_dispatch
list_numeric:
        ld a,(PRDEST)
        cp 3
        jr c,list_legacy
        ld b,12                 ; LIST numerico p/ o arquivo
        jr check_write
list_legacy:
        call cb_DEFB            ; GET_LINENO banco 0 (avalia expressao:
                                ; vetor inteiro voltaria ao banco 0)
        ld bc,$DC52             ; corpo CMD_LIST no banco 0
        push bc
        jp gate_tail
tload_hook:                     ; JP aqui em $D519
        jr z,tload_legacy
        cp '"'
        ret nz                  ; argumento invalido, como antes
        ld b,5                  ; TLOAD "NOME": SD com/sem PR#3
        jp sd_dispatch
tload_legacy:
        ld bc,$C154             ; gate_ret volta ao banco 0 (jogo)
        push bc
        jp gate_tail                ; TLOAD de fita
pr_hook:                        ; JP aqui em $D49C
        dec hl
        call cb_DDA0            ; CHRGET banco 0 (sem copia do banco 0
                                ; neste banco: toda ida ao interpretador
                                ; atravessa o gate)
        call cb_E999            ; GET_BYTE banco 0 -> A=destino, HL=delim.
                                ; (direto no banco 1, o retorno do vetor
                                ; inteiro caia no banco 0: PR#3 apos
                                ; CLEAR2 imprimia #/> em loop)
        cp 6
        jr c,pr_ok
        ld bc,$DEF6             ; acima de 5: ?PI no banco 0
        push bc
        jp gate_tail
pr_ok:
        ld (PRDEST),a           ; PR#0/1/2/5 nao fecham arquivos
        cp 5
        ret nz
        push af                 ; PR#5: serial RS-232. Limpa o
        xor a                   ; separador pendente e inicializa
        ld (SER_PUSHF),a        ; a UART em 9600 8N1 na primeira
        ld a,21                 ; ativacao (mailbox func 21 no
        ld ($02D1),a            ; banco 1, mesmo banco daqui),
        call $C000              ; preservando baud ja configurado
        pop af                  ; io_entry preserva BC/DE/HL
        ret
print_hook:                     ; despacho PRINT aponta p/ ca
        ld a,(PRDEST)
        cp 3
        jr c,print_legacy
        ld b,11
        jr check_write
print_legacy:
        ld bc,$E06D             ; PRINT original no banco 0
        push bc
        jp gate_tail
input_hook:                     ; despacho INPUT aponta p/ ca
        ld a,(PRDEST)
        cp 3
        jr c,input_legacy
        ld b,9                  ; driver: sem arquivo = 0/"" codigo 3
        jp sd_dispatch
input_legacy:
        ld bc,$E18A             ; INPUT original no banco 0
        push bc
        jp gate_tail
check_write:                    ; B=funcao; slot ativo tem de ser escrita
        ld a,(PRDEST)
        cp 5
        jp z,sd_dispatch        ; PR#5: PRINT/LIST vao p/ a serial
        cp 4
        ld a,(SDSTATE)
        jr z,check_w2
        and 3                   ; modo arquivo 1
        jr check_wcmp
check_w2:
        rrca
        rrca
        and 3                   ; modo arquivo 2
check_wcmp:
        dec a
        jp z,sd_dispatch        ; modo 1 = escrita
        ld a,3                  ; sem arquivo adequado: nao para
sd_err:                         ; A=codigo, HL=texto; BASIC continua
        ld (SDERR),a
        xor a
        ld (SDRES),a
        ld b,0                  ; avanca ate ':' ou fim (aspas cientes)
sd_scan:
        ld a,(hl)
        or a
        ret z
        cp '"'
        jr z,sd_quote
        bit 0,b
        jr nz,sd_next
        cp ':'
        ret z
sd_next:
        inc hl
        jr sd_scan
sd_quote:
        ld a,b
        xor 1
        ld b,a
        jr sd_next
exit_hook:                      ; despacho EXIT aponta p/ ca
        ld a,(PRDEST)
        cp 3
        jr nc,exit_sd
        jp warm_hook            ; sem PR#3/PR#4: EXIT = warm reset
exit_sd:
        ld a,(hl)
        or a
        jr z,exit_close
        cp ':'
        jp nz,err_sn
exit_close:
        ld b,10                 ; fecha so o arquivo do PR# ativo
        jp sd_dispatch
err_hook:                       ; CALL aqui em $D856 (ERROR_HANDLER)
        push af
        call clear_print_bit    ; erro vai p/ a tela, nao p/ o arquivo
        pop af
        ; VEC_27 ($00C1) aponta p/ endereco do banco 0 (original ou
        ; stub_int27 residente): sem copia neste banco, a troca
        ; executa em RAM ($00D2), preservando AF/BC/DE/HL e a pilha
        ; (frame do gate incluso, como no JP direto anterior).
        di
        ex af,af'
        exx
        ld hl,err_tramp_template
        ld de,$00D2
        ld bc,13
        ldir
        ld hl,($00C2)           ; destino do VEC_27
        ld ($00DD),hl           ; operando do JP no trampolim
        exx
        ex af,af'
        jp $00D2
err_tramp_template:             ; di/push af/xor/CURBANK/out/pop/ei/jp
        defb $F3,$F5,$AF,$32,$3B,$00,$D3,$0A,$F1,$FB,$C3,$00,$00
clear_print_bit:
        ld a,(SDSTATE)
        and $EF
        ld (SDSTATE),a
        ret
; ===== classificacao SAVE/LOAD: literal, expressao ou fita =====
; Entrada: A=1o caractere, HL=texto, B=funcao expressao (13-16),
; C=funcao literal (0-3). Aspas sozinhas (fecham e vem ':'/fim)
; seguem o caminho literal de sempre (?SN se nome invalido);
; expressao string avalia em expr_go (area grafica); nome nu
; legado (identificador sem $/%/!/operador) continua fita.
classify_name:
        cp '"'
        jr z,cn_quote
        call expr_start         ; carry=expressao
        jr c,cn_expr
        ld a,c
        or a
        jp z,save_legacy
        jp load_legacy
cn_expr:
        ld de,0                 ; driver recebe HL=fim da linha
        jp expr_go
cn_quote:                       ; literal sozinho ou concatenacao?
        push hl
        push bc
        inc hl
cn_q_lp:
        ld a,(hl)
        or a
        jr z,cn_q_literal       ; sem fechar: literal (?SN no driver)
        cp '"'
        jr z,cn_q_closed
        inc hl
        jr cn_q_lp
cn_q_closed:
        inc hl
        call let_skip_sp
        or a
        jr z,cn_q_literal
        cp ':'
        jr z,cn_q_literal
        pop bc
        pop hl
        jr cn_expr              ; "A"+"B", "A"=... etc.: expressao
cn_q_literal:
        pop bc
        pop hl
        ld b,c
        jp seq_or_prog
; SAVE*/LOAD*: virgula + literal sozinho = SD literal; virgula +
; expressao = SD avaliado; sem virgula ou nome nu = fita legada
; (SAVE* AB grava a matriz na fita com o nome da matriz).
star_classify:                  ; HL='*'
        push hl
        push bc
        inc hl
sc_lp:
        ld a,(hl)
        or a
        jp z,sc_legacy
        cp ':'
        jp z,sc_legacy
        cp ','
        jr z,sc_comma
        inc hl
        jr sc_lp
sc_comma:
        inc hl
        call let_skip_sp        ; HL=nome, A=1o caractere
        cp '"'
        jr z,sc_quote
        call expr_start
        jr c,sc_expr
        jp sc_legacy
sc_quote:
        push hl
        inc hl
sc_q_lp:
        ld a,(hl)
        or a
        jr z,sc_q_literal
        cp '"'
        jr z,sc_q_closed
        inc hl
        jr sc_q_lp
sc_q_closed:
        inc hl
        call let_skip_sp
        or a
        jr z,sc_q_literal
        cp ':'
        jr z,sc_q_literal
        pop hl
        jr sc_expr
sc_q_literal:
        pop hl
        pop bc
        pop hl
        ld b,c
        jp sd_dispatch          ; literal 2/3, HL='*'
sc_expr:                        ; HL=nome, pilha [bc]['*']
        ld e,l
        ld d,h
        pop bc
        pop hl                  ; HL='*', B=funcao
        push bc
        push de                 ; salva funcao/expressao
        ; A retokenizacao da expressao escreve em $0200 e pode
        ; sobrescrever a linha direta (onde esta o texto da
        ; matriz): copia o nome canonico da matriz (2 caracteres
        ; significativos + sufixo) p/ FILNAM como " AB," e o
        ; driver faz FIND_VAR nesse buffer.
        ld de,$018D             ; FILNAM (fita, livre no SD)
        ld a,' '
        ld (de),a
        inc de
        inc hl                  ; apos '*'
        call let_skip_sp        ; HL=matriz, A=1o caractere
        cp ','
        jr z,sc_buf_comma       ; sem matriz: FIND_VAR da ?SN
        call upcase
        ld (de),a
        inc de
        inc hl
        ld a,(hl)
        call is_alnum
        jr nc,sc_buf_suffix
        call upcase
        ld (de),a
        inc de
sc_buf_skip:                    ; pula o resto do identificador
        inc hl
        ld a,(hl)
        call is_alnum
        jr c,sc_buf_skip
sc_buf_suffix:
        ld a,(hl)
        cp '$'
        jr z,sc_buf_suf
        cp '%'
        jr z,sc_buf_suf
        cp '!'
        jr z,sc_buf_suf
        cp '('
        jr nz,sc_buf_comma
sc_buf_suf:
        ld (de),a
        inc de
sc_buf_comma:
        ld a,','
        ld (de),a
        inc de
        xor a
        ld (de),a
        pop hl                  ; expressao
        pop bc                  ; funcao
        ld de,$018C             ; texto p/ o driver: " AB,"
        jp expr_go
sc_legacy:
        pop bc
        pop hl
        ld a,b
        cp 15
        jr nz,sc_load_legacy
        ld b,1
        inc hl
        ld bc,$DE8A
        push bc
        jp gate_tail            ; SAVE_STAR legado
sc_load_legacy:
        ld b,$FF
        inc hl
        ld bc,$DE88
        push bc
        jp gate_tail            ; LOAD_STAR legado
; expr_start: A=1o caractere cru, HL=texto; carry=expressao,
; sem carry=nome nu legado. Preserva HL/BC. Texto apos SAVE/LOAD
; e cru (sem tokens): operadores e '+' '-' etc. em ASCII, funcao
; string aparece como identificador com $ (CHR$, MID$...).
expr_start:
        cp '0'
        jr c,es_notdigit
        cp '9'+1
        jr c,es_yes             ; numero: expressao (?TI)
es_notdigit:
        cp '.'
        jr z,es_yes
        cp '('
        jr z,es_yes
        cp '+'
        jr z,es_yes
        cp '-'
        jr z,es_yes
        call is_letter
        ret nc                  ; outro sinal: legado, como antes
        call kw_check           ; NOT/FN + espaco: expressao
        ret c
        push hl
        push bc
es_scan:                        ; pula o identificador [A-Za-z0-9]
        inc hl
        ld a,(hl)
        call is_alnum
        jr c,es_scan
        cp '$'
        jr z,es_yes_pop         ; variavel/funcao string
        cp '%'
        jr z,es_yes_pop         ; inteiro: expressao (?TI)
        cp '!'
        jr z,es_yes_pop
        cp '('
        jr z,es_yes_pop         ; elemento de matriz/funcao
        cp ' '
        jr nz,es_op
es_sp:                          ; espacos antes do operador
        inc hl
        ld a,(hl)
        cp ' '
        jr z,es_sp
es_op:
        call is_operator        ; AB+"X", AB="X" etc.
        jr c,es_yes_pop
        pop bc
        pop hl
        or a                    ; nome nu: fita legada
        ret
es_yes_pop:
        pop bc
        pop hl
es_yes:
        scf
        ret
is_letter:                      ; A=caractere; carry=letra
        cp 'A'
        jr c,il_lower
        cp 'Z'+1
        jr c,il_yes
il_lower:
        cp 'a'
        jr c,il_no
        cp 'z'+1
        jr nc,il_no
il_yes:
        scf
        ret
il_no:
        or a
        ret
is_alnum:                       ; carry=letra ou digito
        cp '0'
        jr c,is_letter
        cp '9'+1
        jr nc,is_letter
        scf
        ret
is_operator:                    ; carry=+ - * / ^ < = >
        cp '+'
        jr z,io_yes
        cp '-'
        jr z,io_yes
        cp '*'
        jr z,io_yes
        cp '/'
        jr z,io_yes
        cp '^'
        jr z,io_yes
        cp '<'
        jr z,io_yes
        cp '='
        jr z,io_yes
        cp '>'
        jr z,io_yes
        or a
        ret
io_yes:
        scf
        ret
; kw_check: NOT/FN seguido de espaco e operando e expressao
; (NOT sozinho/FN sozinho seguem nome nu de fita; NOTA$, FN$
; sao variaveis). HL=texto; carry=expressao. Preserva HL/BC.
kw_check:
        push hl
        push bc
        ld a,(hl)
        call upcase
        cp 'N'
        jr z,kw_not
        cp 'F'
        jr z,kw_fn
        jr kw_no
kw_not:
        inc hl
        ld a,(hl)
        call upcase
        cp 'O'
        jr nz,kw_no
        inc hl
        ld a,(hl)
        call upcase
        cp 'T'
        jr nz,kw_no
        inc hl
        jr kw_after
kw_fn:
        inc hl
        ld a,(hl)
        call upcase
        cp 'N'
        jr nz,kw_no
        inc hl
kw_after:
        ld a,(hl)
        cp ' '
        jr nz,kw_no
kw_sp:
        inc hl
        ld a,(hl)
        cp ' '
        jr z,kw_sp
        or a
        jr z,kw_no
        cp ':'
        jr z,kw_no
        pop bc
        pop hl
        scf
        ret
kw_no:
        pop bc
        pop hl
        or a
        ret
upcase:                         ; A=caractere -> maiuscula
        cp 'a'
        ret c
        cp 'z'+1
        ret nc
        sub 32
        ret
; ===== saida de caractere / PR# / warm / set_common / payload =====
close_both:
        call gate_b2
        defw @DRV_PR_CLOSE@
        ret
main_pr:                        ; CALL aqui em $D898 (MAIN_LOOP)
        ld hl,irq_gate
        ld ($0039),hl           ; IRQ paginada (warm pode ter restaurado)
        call clear_print_bit
        ld a,(PRDEST)
        cp 3
        jr nc,main_ret          ; PR#3/PR#4/PR#5 persistem apos o prompt
        xor a
        call cb_D493            ; PR#1/PR#2 voltam p/ a tela, como antes
main_ret:                       ; volta ao banco 0 em $D89B sempre
        ld bc,$D89B
        push bc
        jp gate_tail
warm_hook:                      ; JP aqui em $FD29 (warm_exit)
        ld a,(SDSTATE)
        or a
        call nz,close_both      ; antes de trocar a pilha: gate/IRQ
                                ; com SP=$0200 corrompia o retorno
        di
        ld sp,$0200
        xor a
        ld (SDSTATE),a
        ld (PRDEST),a           ; warm volta p/ a tela
        ld (SER_PUSHF),a        ; sem separador serial pendente
        ld bc,$FD2D             ; warm_exit+4 no banco 0
        push bc
        jp gate_tail
; callbacks p/ a ROM principal: retorno volta ao banco 1
cb_DEFB:
        call gate_b0
        defw $DEFB
        ret
cb_E999:
        call gate_b0
        defw $E999
        ret
cb_DDA0:
        call gate_b0
        defw $DDA0
        ret
cb_C0CB:
        call gate_b0
        defw $C0CB
        ret
cb_D493:
        call gate_b0
        defw $D493
        ret
cb_CEBA:
        call gate_b0
        defw $CEBA
        ret
; ===== extensao banco 1: init, DEBUG, expressao =====
; LET nao passa mais por aqui: CIRCLE/BEEP/NOBEEP/TSAVE sao
; tokens ($E0/$E1/$E2/$E7, secao tokext em $D000) e a
; atribuicao roda so no banco 0.
        section boot2
        org $F626               ; area grafica do banco 1 (grafico roda no banco 0);
                                ; preserva trampolins de correcao $F563-$F625
err_sn:
        ld e,2                  ; ?SN
        ld bc,$D856
        push bc
        jp gate_tail
let_skip_sp:
        ld a,(hl)
        cp ' '
        ret nz
        inc hl
        jr let_skip_sp
; boot frio: vetores dos inteiros + estado SD zerado
init_handler:
        call cb_CEBA
        di                      ; gate faz EI; init segue em DI            ; silencia AY banco 0, retorna A=0
        ld hl,0
        ld ($006C),hl           ; SDFLAG/SDSTATE
        ld ($00F0),hl           ; SDRES/SDERR
        ld ($00F2),hl           ; SDCOUNT/SDCOUNTH
        ld (CURBANK),a          ; A=0: banco principal
        ld ($02D0),a            ; mailbox E/S: magic limpo
        inc a                   ; A=1
        ld ($00F4),a            ; BEEP ON no boot frio (warm preserva)
        dec a                   ; A=0 de volta
        dec a                   ; A=$FF: mailbox nasce em GETKEY,
        ld ($02D1),a            ; sem depender da RAM ao ligar
        xor a                   ; A=0 de volta
        ld ($003C),hl           ; cur_file/seq_slot zerados
        ld ($003E),hl           ; PEEK(62) WAIT + scratch 63
        ld hl,irq_gate
        ld ($0039),hl           ; vetor IRQ -> gate comum
        ld hl,$0040             ; estado SD/texto em RAM de sistema
        ld de,$0041
        ld bc,$002F
        ld (hl),a
        ldir                    ; $0040-$006F (file2/file_size/in_tmp)
        ld (SER_PUSHF),a        ; pushback serial limpo (so a flag:
                                ; $01FA-$01FC fora do ldir abaixo)
        ld hl,$019B
        ld de,$019C
        ld bc,$005F
        ld (hl),a
        ldir                    ; $019B-$01FA (texto/nome/cwd/file1)
        ld hl,$00CD
        ld de,$00CE
        ld bc,$0022
        ld (hl),a
        ldir                    ; $00CD-$00EF (contexto/vars SD)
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
        ld bc,$C13A             ; init2 residente no banco 0; o RET
        push bc                 ; dele volta ao chamador do boot frio
        jp gate_tail
vec_table:                      ; destinos originais V0..V29
        defw @VEC0@,@VEC1@,@VEC2@,@VEC3@,@VEC4@,@VEC5@
        defw @VEC6@,@VEC7@,@VEC8@,@VEC9@,@VEC10@,@VEC11@
        defw @VEC12@,@VEC13@,@VEC14@,@VEC15@,@VEC16@,@VEC17@,@VEC18@,@VEC19@,@VEC20@
        defw @VEC21@,@VEC22@,@VEC23@,@VEC24@,@VEC25@,@VEC26@,@VEC27@,@VEC28@
        defw @VEC29@
; DEBUG: fecha os dois arquivos, salva $0060-$00F6 em $0240
; (vetores/estado sob a imagem e a pilha do monitor, que nasce
; em $00C0), desativa o COLUMN se ativo e entra no monitor
; (banco 0). Q (remendo em $F31D) cai em debug_exit_hook:
; restaura a area e reativa o COLUMN.
debug_hook:
        ld a,(SDSTATE)
        or a
        call nz,close_both
        xor a
        ld (SDSTATE),a
        ld (PRDEST),a
        ld (SER_PUSHF),a
        ld hl,$0060
        ld de,$0240
        ld bc,$0097
        ldir
        ld a,($006E)            ; MODE: COLUMN ativo?
        or a
        jr z,debug_go
        call gate_b2
        defw @TX_DEACTIVATE@
debug_go:
        ld bc,$F1F4             ; CMD_DEBUG no banco 0
        push bc
        jp gate_tail
debug_exit_hook:
        ld sp,$0200             ; pilha fora da area restaurada
        ld hl,$0240
        ld de,$0060
        ld bc,$0097
        ldir
        ld a,($006E)            ; MODE restaurado: reativa COLUMN
        or a
        jr z,debug_out
        call gate_b2
        defw @TX_ACTIVATE@
debug_out:
        ld bc,$F21C             ; saida original do monitor
        push bc
        jp gate_tail
; LINE_INPUT_LOOP: garante banco 0 (LOAD SD cai aqui do banco 1)
lineinput_hook:
        ld bc,$D8A7             ; continuacao no banco 0
        push bc
        ld hl,$FFFF             ; CUR_LINE (instrucao substituida)
        jp gate_tail
; ===== SAVE/LOAD com expressao string: avaliacao e nome =====
; Apos SAVE/LOAD o tokenizador copia o resto da linha cru (sem
; tokens), por isso a expressao e retokenizada p/ $0200 (como
; TSAVE) e avaliada pelo FRMEVL do banco 0 via gate. Nome
; avaliado invalido/vazio/longo: erro SD sem parar o BASIC
; (PEEK(240)=0; codigo 6, diretorio/caminho 8 em PEEK(241));
; tipo errado: ?TI do proprio BASIC, sem operar; lixo apos a
; expressao (inclusive ':'): ?SN, sem operar. SAVE/LOAD
; encerram a linha, como sempre foi.
EXPR_DISP equ $00E4             ; texto p/ o driver (reuso in_text)
EXPR_FUNC equ $00E6             ; funcao 13-16 (reuso in_want)
EXPR_ERR  equ $00E7             ; codigo do nome invalido
EXPR_END  equ $00E8             ; fim da linha (reuso pn_dot/hdr)
VN_DOT    equ $00CD             ; ponto ja visto no nome
expr_go:                        ; B=funcao, HL=expressao,
                                ; DE=texto p/ driver (0=fim da linha)
        ld (EXPR_DISP),de
        ld a,b
        ld (EXPR_FUNC),a
        push hl
eg_end:                         ; fim da linha original
        ld a,(hl)
        or a
        jr z,eg_end_done
        inc hl
        jr eg_end
eg_end_done:
        ld (EXPR_END),hl
        pop hl
        call cb_D9EE            ; TOKENIZE: resto cru -> $0200
        ld hl,$0200
        call cb_E2D0            ; FRMEVL: avalia a expressao
        call let_skip_sp
        or a
        jp nz,err_sn            ; lixo/':' apos a expressao: ?SN
        call cb_E2C0            ; ?TI se o resultado nao e string
        ld hl,($03BF)           ; descritor: comprimento, -, ponteiro
        ld a,(hl)
        inc hl
        inc hl
        ld e,(hl)
        inc hl
        ld d,(hl)
        ex de,hl                ; HL=dados, A=comprimento
        call validate_name      ; NAMEBUF/EXPRKIND ou A=codigo
        ld (EXPR_ERR),a
        call cb_E86F            ; libera descritor temporario
                                ; (concatenacao/funcao; variavel nao)
        ld a,(EXPR_ERR)
        or a
        jr nz,eg_bad
        ld a,(EXPR_FUNC)
        ld b,a
        ld hl,(EXPR_DISP)
        ld a,h
        or l
        jr nz,eg_disp
        ld hl,(EXPR_END)
eg_disp:
        jp sd_dispatch          ; driver: NAMEBUF pronto
eg_bad:                         ; nome invalido: nao para o BASIC
        ld hl,(EXPR_END)
        jp sd_err               ; A=codigo, PEEK(240)=0
; validate_name: HL=dados, A=comprimento. Valido: NAMEBUF com o
; nome 8.3 normalizado (sem a barra), EXPRKIND 0 arquivo /
; 1 /diretorio / 2 .., A=0 sem carry. Invalido: A=codigo SD
; (6 arquivo, 8 diretorio/caminho) com carry. Mesmas regras do
; parse_name do driver (minusculas sobem, _ - $ valem).
validate_name:
        or a
        jp z,vn_bad6            ; vazio
        ld b,a                  ; B=restante
        ld a,(hl)
        cp '/'
        jr z,vn_dir
        cp '.'
        jr z,vn_dot
        xor a
        ld (EXPRKIND),a
        ld a,6
        jr vn_comp
vn_dir:
        ld a,1
        ld (EXPRKIND),a
        inc hl
        dec b
        jp z,vn_bad8            ; "/" sozinho
        ld a,8
        jr vn_comp
vn_dot:                         ; ".." so no LOAD sem matriz
        ld a,b
        cp 2
        jr nz,vn_dot_bad
        inc hl
        ld a,(hl)
        cp '.'
        jp nz,vn_bad6           ; ".X": nome de arquivo invalido
        ld a,2
        ld (EXPRKIND),a
        ld a,(EXPR_FUNC)
        cp 14
        jp nz,vn_bad8           ; SAVE ".." / matriz: codigo 8
        xor a
        ret
vn_dot_bad:                     ; "." / "...": codigo 8
        ld a,b
        dec a
        jr z,vn_bad8
        inc hl
        ld a,(hl)
        cp '.'
        jr z,vn_bad8
        jr vn_bad6
vn_comp:                        ; A=codigo se o componente falhar
        ld (EXPR_ERR),a
        xor a
        ld (VN_DOT),a
        ld c,0                  ; C=caracteres da parte atual
        ld de,NAMEBUF
vn_lp:
        ld a,b
        or a
        jr z,vn_done
        ld a,(hl)
        cp '.'
        jr z,vn_dotch
        cp '/'
        jr z,vn_bad8            ; caminho com mais de um nivel
        call upcase
        call vn_alnum           ; carry=invalido
        jr c,vn_bad
        push af
        ld a,(VN_DOT)           ; limite 8 nome / 3 extensao
        or a
        ld a,8
        jr z,vn_lim
        ld a,3
vn_lim:
        cp c
        jr z,vn_bad_pop         ; longo demais
        inc c
        pop af
        ld (de),a
        inc de
        inc hl
        dec b
        jr vn_lp
vn_dotch:
        ld a,(VN_DOT)
        or a
        jr nz,vn_bad            ; segundo ponto
        ld a,c
        or a
        jr z,vn_bad             ; nome vazio antes do ponto
        ld a,1
        ld (VN_DOT),a
        ld c,0
        ld a,'.'
        ld (de),a
        inc de
        inc hl
        dec b
        jr vn_lp
vn_done:
        ld a,c
        or a
        jr z,vn_bad             ; nome/extensao vazios
        xor a
        ld (de),a
        ld a,(EXPRKIND)
        or a
        ret z                   ; arquivo: A=0, sem carry
        ld a,(EXPR_FUNC)        ; /diretorio nao serve p/ matriz
        cp 15
        jr nc,vn_bad8
        xor a
        ret
vn_bad_pop:
        pop af
vn_bad:
        ld a,(EXPR_ERR)
        scf
        ret
vn_bad6:
        ld a,6
        scf
        ret
vn_bad8:
        ld a,8
        scf
        ret
vn_alnum:                       ; A=maiuscula; carry=invalido
        cp '0'
        jr c,vn_sym
        cp '9'+1
        jr c,vn_ok
        cp 'A'
        jr c,vn_sym
        cp 'Z'+1
        jr nc,vn_sym
vn_ok:
        or a
        ret
vn_sym:
        cp '_'
        jr z,vn_ok
        cp '-'
        jr z,vn_ok
        cp '$'
        jr z,vn_ok
        scf
        ret
cb_D9EE:                        ; TOKENIZE banco 0 -> $0200
        call gate_b0
        defw $D9EE
        ret
cb_E2D0:                        ; FRMEVL banco 0
        call gate_b0
        defw $E2D0
        ret
cb_E2C0:                        ; exige string (?TI) banco 0
        call gate_b0
        defw $E2C0
        ret
cb_E86F:                        ; libera temporario string banco 0
        call gate_b0
        defw $E86F
        ret
ext_end:
; ===== tokens novos $E0-$E7 (banco 1, area livre $D000) =====
; $E0 CIRCLE, $E1 BEEP, $E2 NOBEEP, $E3 GR6, $E4 COLOR2,
; $E5 HGR2, $E6 CLEAR2, $E7 TSAVE. Tabela original de 96
; palavras ($80-$DF) intocada: programas com tokens originais
; tokenizam byte a byte igual. O casamento novo roda antes da
; tabela original (gancho em $DA18, tokext0.asm), logo vence
; COLOR/CLEAR/GR/HGR/SAVE nos prefixos COLOR2/CLEAR2/GR6/
; HGR2/TSAVE; nenhuma palavra nova e prefixo de outra, entao
; a ordem da tabela e a dos tokens. Variaveis com esses nomes
; (CIRCLE, BEEP, NOBEEP, GR6, COLOR2, HGR2, CLEAR2, TSAVE e
; formas com sufixo $/%/!/() viram reservadas.
; Sintaxe: CIRCLE X,Y,R (sem parenteses, mesmos limites e
; modos de antes); BEEP liga / NOBEEP desliga o bip de tecla
; (flag $00F4, PEEK(244) 1=ligado; CHR$(7) independente;
; BEEP ON/OFF/BEEPON/BEEPOFF sairam); GR6, COLOR2=n, HGR2 e
; CLEAR2 como antes, agora token unico; TSAVE como antes no
; SD: TSAVE "NOME",endereco,tamanho (nome literal entre
; aspas, expressoes de endereco/tamanho, ultimo comando da
; linha).
        section tokext
        org $D000
tok_match:                      ; HL=fonte, DE=destino, B=1o char, C=contagem
        push de                 ; destino
        push bc                 ; B=char, C=contagem
        ld a,(hl)
        call upcase
        cp 'C'                  ; so tenta palavras da 1a letra:
        ld de,ext_table         ; CIRCLE/COLOR2/CLEAR2
        ld b,3
        jr z,tok_word
        cp 'B'
        ld de,ext_beep
        ld b,1
        jr z,tok_word
        cp 'N'
        ld de,ext_nobeep
        ld b,1
        jr z,tok_word
        cp 'G'
        ld de,ext_gr6
        ld b,1
        jr z,tok_word
        cp 'H'
        ld de,ext_hgr2
        ld b,1
        jr z,tok_word
        cp 'T'
        ld de,ext_tsave
        ld b,1
        jr z,tok_word
        jr tok_none             ; outra letra: tabela original
tok_word:                       ; DE=palavra, B=quantas tentar
        push hl                 ; inicio da fonte
tok_cmp:
        ld a,(de)
        and $7F
        ld c,a
        ld a,(hl)
        call upcase             ; maiuscula, como o tokenizador
        cp c
        jr nz,tok_miss
        inc de
        inc hl
        ld a,(de)
        cp $E0
        jr c,tok_cmp            ; ainda e letra/digito da palavra
        ex (sp),hl              ; A=token; HL=inicio, pilha=[fim]
        pop hl                  ; HL=apos a palavra
        pop bc                  ; C=contagem
        pop de                  ; DE=destino
        ld (de),a               ; grava o token novo
        inc de
        inc c
        cp $E7                  ; Z=TSAVE (resto da linha cru)
        scf                     ; carry=casou (Z preservado)
        ret
tok_miss:
        pop hl                  ; restaura a fonte
tok_skip:                       ; pula ate o token da palavra
        ld a,(de)
        cp $E0
        jr nc,tok_skip_done
        inc de
        jr tok_skip
tok_skip_done:
        inc de                  ; proxima palavra
        dec b
        jr z,tok_none
        jr tok_word
tok_none:
        pop bc
        pop de
        or a                    ; carry=0: tabela original decide
        ret
ext_table:                      ; 1a letra com bit 7, token no fim;
                                ; agrupada por 1a letra p/ o matcher
        defb $C3
        defm "IRCLE"
        defb $E0  ; CIRCLE
        defb $C3
        defm "OLOR2"
        defb $E4  ; COLOR2
        defb $C3
        defm "LEAR2"
        defb $E6  ; CLEAR2
ext_beep:
        defb $C2
        defm "EEP"
        defb $E1  ; BEEP
ext_nobeep:
        defb $CE
        defm "OBEEP"
        defb $E2  ; NOBEEP
ext_gr6:
        defb $C7
        defm "R6"
        defb $E3  ; GR6
ext_hgr2:
        defb $C8
        defm "GR2"
        defb $E5  ; HGR2
ext_tsave:
        defb $D4
        defm "SAVE"
        defb $E7  ; TSAVE
        defb 0
list_ext:                       ; A=token $E0-$E7, HL=programa
        push hl
        push bc
        push de
        ld c,a                  ; token procurado
        ld de,ext_table
list_word:
        push de                 ; inicio da palavra
list_scan:
        ld a,(de)
        cp $E0
        jr nc,list_found_check
        inc de
        jr list_scan
list_found_check:
        cp c
        jr z,list_copy_start
        pop de                  ; descarta inicio
        inc de                  ; proxima palavra
        jr list_word
list_copy_start:
        pop de                  ; DE=inicio da palavra
        ld hl,NAMEBUF           ; copia p/ RAM (buffer de nome do
list_copy:                      ; SD, livre durante o LIST) e
        ld a,(de)               ; imprime com um gate so
        and $7F
        ld (hl),a
        inc hl
        inc de
        ld a,(de)
        cp $E0
        jr c,list_copy
        xor a
        ld (hl),a
        ld hl,NAMEBUF
        call gate_b0
        defw @LIST_PRINT_RAM@
        pop de
        pop bc
        pop hl
        ret
tok_dispatch:                   ; B=$60-$67, HL=token, pilha=[$DD4E]
        ld a,b
        sub $60
        jr z,tok_circle
        dec a
        jr z,tok_beep
        dec a
        jr z,tok_nobeep
        dec a
        jr z,tok_gr6
        dec a
        jr z,tok_color2
        dec a
        jr z,tok_hgr2
        dec a
        jr z,tok_clear2
tok_tsave:                      ; TSAVE "NOME",endereco,tamanho
        call tok_skip_sp        ; HL=argumento, A=1o char
        cp '"'
        jp nz,err_sn            ; nome so literal, como antes
        ld b,8                  ; TSAVE no driver (banco 2)
        jp sd_dispatch
tok_circle:                     ; CIRCLE X,Y,R (HL no token: o
        ld bc,$F6FE             ; corpo grafico faz CHRGET)
        push bc
        jp gate_tail
tok_beep:                       ; BEEP: liga o bip de tecla
        call tok_skip_sp
        call tok_term
        ld a,1
        ld ($00F4),a            ; PEEK(244)=1
        ret
tok_nobeep:                     ; NOBEEP: desliga o bip de tecla
        call tok_skip_sp
        call tok_term
        xor a
        ld ($00F4),a            ; PEEK(244)=0
        ret
tok_gr6:                        ; GR6: modo grafico 3
        call tok_skip_sp
        call tok_term
        ld a,3
        ld bc,$D4AC             ; GR comum no banco 0
        push bc
        jp gate_tail
tok_hgr2:                       ; HGR2: HGR preto/verde
        call tok_skip_sp
        call tok_term
        xor a
        ld ($0353),a            ; paleta 0 (verde)
        ld a,2
        ld bc,$D4AC
        push bc
        jp gate_tail
tok_color2:                     ; COLOR2=n: paleta 1 + cor n
        call tok_skip_sp        ; HL no '=' (ou lixo: ?SN la)
        ld a,1
        ld bc,$F68E             ; COLOR comum no banco 0
        push bc
        jp gate_tail
tok_clear2:                     ; CLEAR2 [n[,himem]] (HL no token)
        ld bc,@DO_CLEAR2@
        push bc
        jp gate_tail
tok_skip_sp:                    ; HL=token -> HL/A=1o nao-espaco
        inc hl
        ld a,(hl)
        cp ' '
        jr z,tok_skip_sp
        ret
tok_term:                       ; A/HL=argumento: ':' ou fim, senao ?SN
        cp ':'
        ret z
        or a
        ret z
        pop bc                  ; descarta o retorno ao handler
        jp err_sn               ; pilha volta a ser a do gate
tokext_end:
