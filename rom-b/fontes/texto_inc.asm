; Texto COLUMN 80/32 incorporado na ROM B, banco 2 XIP
; (apos o driver SD), sempre disponivel: nada carrega de
; fita/SD, sem magic/checksum. Estado $019B-$01A4,
; ACTMODE $006B, MODE $006E. USR livre.
MODE    equ $006e               ; flag RAM: 0 nenhum 1 mono 2 colorido
ACTMODE equ $006b               ; 1 mono, 2 colorido; bit7 = auto
                                ; (PRINT/HOME/VTAB em grafico sem
                                ; COLUMN: grade sem limpar/travar)
gate_b0 equ $FF9F
        org @TX_BASE@
        jp install
        jp deactivate
        jp activate
        jp putchar_print
        jp vtab
        jp gr_chk

; --- instalador ------------------------------------------------------
; So JOBM/cursor/estado. Nao toca no vetor do primario ($008B) nem
; no vetor USR ($0303): nao ha gancho de USR de impressao.
install:
        di
        ld hl,MODE
        ld a,(hl)
        or a
        call nz,cursor_hide     ; nao deixa residuo do cursor XOR
        ld (hl),0               ; install nao e modo ativo
        ld a,$c3
        ld ($0130),a            ; JOBM = JP blink (com guarda)
        ld hl,@STUB_BLINK@
        ld ($0131),hl
        ld hl,@STUB_SHOW@
        ld ($00f7),hl
        ld hl,@STUB_HIDE@
        ld ($00f9),hl
        ld hl,col               ; zera col..curdelta (7 bytes; ncols/
        ld b,7                  ; nlines vem do set_geom, blinkcnt=24)
        xor a
inst_zero:
        ld (hl),a
        inc hl
        djnz inst_zero
        ld a,24
        ld (blinkcnt),a
        ld hl,$8000             ; cursor de texto no canto: evita o
        ld ($015b),hl           ; scroll do PUTCHAR deslocar o grafico
        ld ($0159),hl
        xor a
        ld ($015d),a
        ei
        ret

home:                           ; col/row adjacentes no estado
        ld hl,0
        ld (col),hl
        ret

vram_show:                      ; CPU ve a VRAM (bit0 da porta $80 = 0)
        ld a,($00f5)
        and $fe
        jr vram_out
vram_hide:                      ; banco de volta (bit0=1, convencao do
        ld a,($00f5)            ; VRAM_HIDE da ROM; sombra/modo/CSS
        or 1                    ; intactos; no mono a sombra ja tem
vram_out:                       ; bit0=1: $9F HGR / $9D HGR2)
        out ($80),a
        ret

; --- desenho de um caractere imprimivel (VRAM visivel) ---------------
pc_print:
        push af
        call set_drawinv        ; drawinv = $ff se INVERSE, senao $00
        ld a,(col)
        ld hl,ncols
        cp (hl)
        call nc,newline         ; quebra pendente
        pop af
        call draw_glyph
        ld hl,col
        inc (hl)
        ret
pc_clear:
        call clear_scr
        jp home
newline:
        xor a
        ld (col),a
row_down:                       ; desce uma linha, rolando no fim
        ld hl,row
        inc (hl)
        ld a,(hl)
        ld hl,nlines
        cp (hl)
        ret c                   ; row < linhas: fica
        call scroll
        ld a,(nlines)
        dec a
        ld (row),a
        ret
canto:                          ; Z = cursor no canto (col=0,row=0)
        ld a,(col)
        or a
        ret nz
        ld a,(row)
        or a
        ret
left_erase:                     ; recua e apaga (drawinv ja posto;
        call left_core          ; chamador garante fora do canto)
        ld a,' '
        jp draw_glyph
left_core:                      ; recua uma celula (fora do canto)
        ld a,(col)
        or a
        jr z,lc_prev
        dec a
        ld (col),a
        ret
lc_prev:
        ld a,(row)
        dec a
        ld (row),a
        ld a,(ncols)
        dec a
        ld (col),a
        ret

; Maquina ESC do PRINT: A=estado (1,2,3), C=caractere (bit7 ja
; mascarado). Retorna com carry se cancelou e C deve ser
; reprocessado como caractere PRINT comum; sem carry se consumiu.
esc_char:
        cp 2
        jr z,pc_esc_row
        cp 3
        jr z,pc_esc_col
        ld a,c                  ; estado 1: espera '='
        cp '='
        jr z,pc_esc_eq
        xor a                   ; nao e '=': cancela e reprocessa
        ld (esc),a
        scf
        ret
pc_esc_eq:
        ld a,2
        ld (esc),a
        or a                    ; carry=0: consumido
        ret
pc_esc_row:
        ld a,c
        ld (escrow),a
        ld a,3
        ld (esc),a
        or a
        ret
pc_esc_col:                     ; C=coluna; escrow = linha
        ld b,c
        xor a
        ld (esc),a
        ld a,(escrow)
        or b
        jp z,home               ; ESC = 0 0: canto, igual ao PRINT
        ld a,(nlines)
        ld hl,escrow
        cp (hl)
        jr c,esc_done           ; linha >= linhas: ignora tudo
        jr z,esc_done
        ld a,(ncols)
        cp 64
        jr z,pc_esc_mono
        ld a,b                  ; colorido: crua 0-31 ou forma +32
        cp 32
        jr c,pc_esc_pos
        sub 32
        cp 32
        jr nc,esc_done          ; fora de 32-63: ignora tudo
        jr pc_esc_pos
pc_esc_mono:                    ; mono: crua 0-63 ou forma +96
        ld a,b
        cp 64
        jr c,pc_esc_pos
        sub 96
        cp 64
        jr nc,esc_done          ; fora de 96-159: ignora tudo
pc_esc_pos:
        ld (col),a
        ld a,(escrow)
        ld (row),a
esc_done:
        or a                    ; carry=0: parametro consumido
        ret
; --- limpar / rolar ---------------------------------------------------
; Fundo: normal $00; invertido mono $ff, colorido rep(COLOR).
; clear_scr enche a VRAM do modo (GR 2048 B incl. faixa inferior;
; GR6/HGR 6144 B). scroll move so a area de texto (GR 1920 B,
; demais 6144 B) e limpa a ultima linha de texto com o fundo; a
; faixa inferior do GR nao e tocada.
scroll:
        ld hl,$8000+192
        ld de,$8000
        ld a,($0358)
        cp 1
        ld bc,1920-192
        jr z,sc_move
        ld bc,6144-192
sc_move:
        ldir                    ; DE = inicio da ultima linha de texto
        ex de,hl
        ld bc,191
        jr fill_run
clear_scr:
        ld hl,$8000
        ld a,($0358)
        cp 1
        ld bc,2047
        jr z,fill_run
        ld bc,6143
fill_run:                       ; HL=destino, BC=bytes-1: enche de fundo
        push bc                 ; (bg_byte/color_rep destroi B)
        call bg_byte
        pop bc
        ld (hl),a
        ld d,h
        ld e,l
        inc de
        ldir
        ret
bg_byte:                        ; A = fundo; destroi B
        ld a,($0352)            ; INVERSE_FLAG (fonte unica)
        or a
        ret z                   ; normal: fundo $00
        ld a,($0358)
        rra                     ; carry = GR/GR6 (colorido)
        jr c,color_rep          ; invertido colorido: fundo = COLOR
        ld a,$ff                ; invertido mono: fundo cheio
        ret
color_rep:                      ; A = COLOR ($00f6) replicado 2bpp
        ld a,($00f6)            ; (COLOR*$55); destroi B
        and 3
        ld b,a
        add a,a
        add a,a
        or b                    ; cc
        ld b,a
        add a,a
        add a,a
        add a,a
        add a,a
        or b                    ; cccc
        ret
set_drawinv:                    ; drawinv = $ff se INVERSE, senao $00
        ld a,($0352)
        and 1                   ; flag e 0/1 (INVERSE/NORMAL/CHR14-15)
        neg                     ; 0 -> $00, 1 -> $ff
        ld (drawinv),a
        ret

; --- desenha glifo A (32..126) na celula (col,row) -------------------
; Fonte par/impar unica: indice par (codigo-32) nos bits 0-3 do
; byte da fonte, impar nos bits 4-7, 6 bytes por par. O nibble do
; glifo e extraido uma vez por linha e expandido conforme o modo:
;   mono (1bpp): nibble posicionado no meio-byte da coluna e
;     escrito por XOR isolado: o alvo vira o glifo novo
;     (sobrescreve qualquer desenho) e o vizinho nao muda;
;   colorido (2bpp): cada bit vira 2 bits (abcd -> aabbccdd, por
;     calculo, sem tabela), byte = (mascara xor drawinv) and
;     rep(COLOR): bit ligado = frente, desligado = fundo.
; Registros do laco: B=linhas, C=coluna (mono, bit0) ou
; drawinv (colorido), D=invertido posicionado (mono) ou rep(COLOR)
; (colorido), E=paridade do indice | 2 se colorido, IX=fonte,
; IY=VRAM da celula.
cell_addr:                      ; HL=$8000+row*192+offset, C=coluna
        ld hl,$8000             ; (limitada a ncols-1; offset = col/2
        ld de,192               ; no mono, col no colorido)
        ld a,(row)
        or a
        jr z,ca_offset
ca_row:
        add hl,de
        dec a
        jr nz,ca_row
ca_offset:
        ld a,(ncols)
        dec a
        ld e,a                  ; E = ultima coluna
        ld a,(col)
        cp e
        jr c,ca_col
        ld a,e                  ; quebra pendente: ultima coluna
ca_col:
        ld c,a
        ld e,a
        ld a,($0358)
        cp 2
        ld a,e
        jr nz,ca_add            ; colorido: offset = coluna
        srl a                   ; mono: offset = coluna/2
ca_add:
        add a,l                 ; sem carry: L multiplo de 64, off<=63
        ld l,a
        ret
draw_glyph:
        sub 32
        ld b,a                  ; B = indice (paridade = bit0)
        srl a                   ; par = indice/2
        ld l,a
        ld h,0
        add hl,hl               ; 2*par
        ld e,l
        ld d,h
        add hl,hl               ; 4*par
        add hl,de               ; 6*par
        ld de,font
        add hl,de
        push hl
        pop ix                  ; IX = 6 linhas do par na fonte
        call cell_addr          ; HL = VRAM da celula, C = coluna
        push hl
        pop iy
        ld a,b
        and 1
        ld e,a                  ; E = paridade do indice
        ld a,($0358)
        rra
        jr c,dg_color           ; GR/GR6: colorido
        ld a,(drawinv)          ; mono: C = coluna (bit0 = paridade)
        and $0f
        bit 0,c
        jr nz,dg_invpos         ; coluna impar: invertido no nibble baixo
        rlca
        rlca
        rlca
        rlca                    ; coluna par: invertido no nibble alto
dg_invpos:
        ld d,a                  ; D = invertido ja posicionado
        jr dg_start
dg_color:
        set 1,e                 ; E bit1 = colorido
        call color_rep          ; A = rep(COLOR); destroi B
        ld d,a
        ld a,(drawinv)
        ld c,a                  ; C = $00 normal / $ff invertido
dg_start:
        ld b,6                  ; 6 linhas do glifo
dg_loop:
        ld a,(ix+0)             ; byte do par na fonte
        bit 0,e
        jr z,dg_low
        rrca
        rrca
        rrca
        rrca                    ; indice impar: nibble alto p/ baixo
dg_low:
        and $0f                 ; A = 0000abcd (o nibble do glifo)
        bit 1,e
        jr nz,dg_expand         ; colorido: expande p/ 2bpp
        bit 0,c                ; mono: posiciona o nibble na coluna
        jr nz,dg_mono           ; coluna impar: nibble baixo, ja esta
        rlca
        rlca
        rlca
        rlca                    ; coluna par: nibble alto
dg_mono:
        xor (iy+0)              ; alvo: antigo xor novo; vizinho: lixo
        xor d                   ; aplica invertido no nibble alvo
        bit 0,c
        jr nz,dg_isolow
        and $f0                 ; isola nibble alto, zera o baixo
        jr dg_apply
dg_isolow:
        and $0f                 ; isola nibble baixo, zera o alto
dg_apply:
        xor (iy+0)              ; alvo vira o glifo; vizinho intacto
        jr dg_store
dg_expand:                      ; abcd -> aabbccdd por calculo
        ld l,a
        add a,a
        add a,a
        or l
        and $33
        ld l,a
        add a,a
        or l
        and $55
        ld l,a
        add a,a
        or l                    ; A = mascara 2bpp
        xor c                   ; invertido troca frente/fundo
        and d                   ; so o indice COLOR sobrevive
dg_store:
        ld (iy+0),a
        push de
        ld de,32
        add iy,de               ; proxima linha de pixels
        pop de
        inc ix                  ; proxima linha do par na fonte
        djnz dg_loop
        ret

; =====================================================================
; Modos ativos: PRINT/INPUT/editor na grade mono ou colorida
; =====================================================================
; activate: ACTMODE=2 colorido (GR/GR6 ja ativo, preserva grafico/
; porta/paleta), senao mono (entra em HGR). Preserva HL.
activate:
        push hl
        call install
        ld a,(ACTMODE)
        and $7f                 ; bit7 = auto (sem limpar/travar)
        cp 2
        jr z,act_color
        ld a,1
        ld (MODE),a
        ld a,(ACTMODE)
        or a
        jp m,act_mono64         ; auto: preserva GFX/porta (HGR2)
        ld a,2
        ld ($0358),a            ; GFX_MODE = HGR
        ld a,$9f
        ld ($00f5),a            ; sombra porta $80 = HGR preto/branco
        out ($80),a
act_mono64:
        ld a,64                 ; DLNG/WIDTH da grade mono
        jr act_common
act_color:                      ; A = ACTMODE = 2
        ld (MODE),a
        ld hl,$00f6             ; COLOR=0: frente=fundo=0, texto
        ld a,(hl)               ; invisivel; poe 1 (paleta intacta)
        or a
        jr nz,act_c32
        inc (hl)
act_c32:
        ld a,32                 ; DLNG/WIDTH da grade colorida
act_common:
        ld ($0342),a            ; WIDTH_CUR (quebra do PRINT)
        ld l,a
        ld h,0
        ld ($0113),hl           ; DLNG (editor salta a grade)
        ld a,(ACTMODE)
        rla                     ; carry = auto
        sbc a,a                 ; auto $ff, explicito $00
        inc a                   ; auto $000F=0, explicito trava ?TI
        ld ($000f),a
        xor a                   ; INVERSE_FLAG preservado: se o
        ld ($038e),a            ; INVERSE estava ligado, entra invertido
        ld ($015d),a            ; LCNT = 0 (auto: auto_act repoe)
        call set_geom
        ld a,(ACTMODE)
        or a
        call p,clear_home       ; explicito limpa; auto preserva
        pop hl                  ; o desenho (JOBM: install ja pos)
        ret

; deactivate: volta ao texto 32 colunas (TEXT e COLUMN 32 fora de
; GR/GR6 chamam via ROM; HOME_INIT da ROM completa a volta). Nao
; apaga a VRAM e nao toca no primario nem no vetor USR: USR do
; usuario e inteiros do CLEAR2 seguem vivos. HL preservado.
deactivate:
        push hl
        call cursor_hide
        xor a
        ld (MODE),a
        ld ($000f),a
        ld ($0358),a            ; GFX_MODE = TEXT
        ld hl,32
        ld ($0113),hl           ; DLNG = 32
        ld a,255
        ld ($0342),a            ; WIDTH_CUR padrao (sem quebra)
        pop hl                  ; JOBM/cursor ficam: as guardas
        ret                     ; delegam p/ a ROM em TEXT

clear_home:                     ; esconde cursor, limpa, canto
        call cursor_hide
        call vram_show
        call clear_scr
        call vram_hide
        jp home

; auto_act: MODE=0 em grafico (PRINT/HOME/VTAB sem COLUMN):
; ativa a grade do modo vigente sem limpar o desenho e poe o
; cursor na linha/coluna do cursor de texto herdado (tetos da
; grade). Preserva HL/DE/BC/AF.
auto_act:
        push hl
        push de
        push bc
        push af
        ld hl,($015b)           ; cursor de texto herdado
        push hl
        ld a,($015d)            ; LCNT = coluna herdada
        push af
        ld a,($0358)            ; GR/GR6 impar: colorido 2;
        and 1                   ; HGR/HGR2 par: mono 1
        inc a
        or $80                  ; bit7 = auto
        ld (ACTMODE),a
        call activate
        pop af                  ; coluna com teto da grade
        ld hl,ncols
        cp (hl)
        jr c,aa_col
        ld a,(hl)
        dec a
aa_col: ld (col),a
        ld ($015d),a            ; LCNT/PRINT_COL acompanham
        ld ($038e),a
        pop hl                  ; linha = (cursor-$8000)/32
        ld a,h
        sub $80
        add a,a
        add a,a
        add a,a                 ; paginas x 8 linhas
        ld b,a
        ld a,l
        and $e0
        rrca
        rrca
        rrca
        rrca
        rrca                    ; L/32
        or b
        ld hl,nlines            ; teto da grade (GR: 10)
        cp (hl)
        jr c,aa_row
        ld a,(hl)
        dec a
aa_row: ld (row),a
        pop af
        pop bc
        pop de
        pop hl
        ret

; gr_chk: comando grafico (A=modo, HL=texto). Modo auto:
; desativa e entra limpo (a proxima saida reativa na grade
; nova). COLUMN explicito: nao mexe, o $D4AC da ?TI como
; antes. Sem modo/auto: cursor da ROM apontado p/ um RET do
; banco 0 (@STUB_RET@), sem byte fantasma sobre o desenho.
; Sai p/ $D4AC.
gr_chk:
        push af                 ; modo grafico
        ld a,(MODE)
        or a
        jr z,gr_ptrs            ; sem modo: so os ponteiros
        ld a,(ACTMODE)
        or a
        jp p,gr_tail            ; COLUMN explicito: ?TI no $D4AC
        call deactivate         ; auto: sai da grade, preserva HL
gr_ptrs:
        push hl
        ld hl,@STUB_RET@
        ld ($00f7),hl           ; show/hide do cursor = RET banco 0
        ld ($00f9),hl
        pop hl
gr_tail:
        pop af
        ld bc,$d4ac             ; GR comum via gate_tail
        push bc
        jp $ffd5

; vtab: PRINT VTAB(E), E=linha 0..linhas-1; fora, $DEF6 (?PI).
; Entrada com HL=texto, pilha [retorno PRINT]; sai p/ $E120.
; MODE=0 em grafico: ativa a grade antes (auto_act); em TEXT,
; delega p/ o VTAB original (0..15, sem fantasma de cursor).
vtab:
        ld a,(MODE)
        or a
        jr nz,vtab_body
        ld a,($0358)
        or a
        jr z,vtab_orig          ; TEXT: VTAB original
        call auto_act           ; grafico: grade sem limpar
vtab_body:
        ld a,(nlines)
        dec a                   ; ultima linha valida
        cp e
        jr nc,vtab_ok
        ld bc,$def6             ; ?PI via gate_tail
        push bc
        jp $ffd5
vtab_ok:
        call cursor_hide        ; preserva HL
        ld a,e
        ld (row),a
        ld bc,$e120             ; continuacao PRINT via gate_tail
        push bc
        jp $ffd5
vtab_orig:                      ; TEXT sem modo: VTAB da ROM
        ld b,e
        call cb_E127              ; VTAB_CHECK (0..15)
        jp cb_E13E

; sync_col: PRINT_COL/LCNT acompanham a coluna da grade
sync_col:
        ld a,(col)
        ld ($038e),a
        ld ($015d),a
        ret

; putchar_print: PUTCHAR da ROM no modo ativo. C=caractere (bit7 =
; invertido, posto pelo FAC_INV), preserva HL/DE/BC/AF.
; Controles com a semantica do PUTCHAR original: 7 bip, 8 esquerda
; sem apagar, 10 desce, 11 sobe, 12 direita, 13 inicio da linha,
; 26 limpa, 30 canto, 127 apaga a esquerda, ESC '=' linha coluna
; posiciona. Os demais controles sao ignorados (sem glifo; terminal).
putchar_print:
        ld a,(MODE)
        or a
        jr nz,pp_body
        ld a,($0358)
        or a
        jr z,pp_orig            ; TEXT sem modo: PUTCHAR da ROM
        call auto_act           ; grafico: grade sem limpar
pp_body:
        push hl
        push de
        push bc
        push af
        call cursor_hide
        call vram_show
        ld a,(esc)
        or a
        jr nz,pp_esc            ; parametro de ESC (bit7 mascarado)
pp_dispatch:
        ld a,c
        cp 27
        jr z,pp_esc_start
        cp 32
        jr nc,pp_printable
        cp 7
        jr z,pp_bel
        cp 8
        jr z,pp_left
        cp 10
        jr z,pp_down
        cp 11
        jr z,pp_up
        cp 12
        jp z,pp_right
        cp 13
        jp z,pp_cr
        cp 14
        jp z,pp_invon
        cp 15
        jp z,pp_invoff
        cp 26
        jp z,pp_clear
        cp 30
        jp z,pp_home
        jr pp_done              ; demais controles: ignora
pp_done:
        call vram_hide
        call sync_col
        pop af
        pop bc
        pop de
        pop hl
        ret
pp_orig:                        ; TEXT sem modo: PUTCHAR original
        push hl
        push de
        push bc
        jp cb_C89A
pp_esc:
        ld a,c
        and $7f                 ; FAC_INV pode ter posto bit7 no '='
        ld c,a
        ld a,(esc)
        call esc_char           ; carry = cancelou: reprocessa C
        jr c,pp_dispatch
        jr pp_done
pp_esc_start:
        ld a,1
        ld (esc),a
        jr pp_done
pp_printable:                   ; bit7 = INVERSE (FAC_INV, fonte $0352)
        ld a,c
        and $7f
        cp 127
        jr z,pp_del             ; DEL (normal ou invertido) apaga
        cp 32
        jr nc,pp_print_call
        ld a,'?'                ; $80-$9F sem glifo
pp_print_call:
        call pc_print           ; mesmo desenho/quebra do terminal
        jr pp_done
pp_bel:
        call cb_C060              ; BEEP (preserva regs)
        jr pp_done
pp_left:
        call canto
        jr z,pp_bel             ; canto: bip, igual a ROM
        call left_core
        jr pp_done
pp_del:                         ; apaga a esquerda e recua
        call canto
        jr z,pp_done            ; canto: nada (ROM idem)
        call set_drawinv
        call left_erase
        jr pp_done
pp_down:
        call row_down
        jr pp_done
pp_up:
        ld a,(row)
        or a
        jr z,pp_bel
        dec a
        ld (row),a
        jr pp_done
pp_right:
        ld a,(col)
        inc a
        ld hl,ncols
        cp (hl)
        jr c,pp_right_go        ; col+1 < ncols: avanca
        ld a,(nlines)
        dec a                   ; ultima linha
        ld hl,row
        cp (hl)
        jr z,pp_bel             ; ultima celula: bip e fica
        call newline
        jr pp_done
pp_right_go:
        ld hl,col
        inc (hl)
        jp pp_done
pp_cr:
        xor a
        ld (col),a
        jp pp_done
pp_clear:
        call pc_clear           ; limpa e canto (como o FF do terminal)
        jp pp_done
pp_home:
        call home
        jp pp_done
pp_invon:                       ; CHR14: INVERSE do sistema ($0352)
        ld a,1
        jr pp_invstore
pp_invoff:                      ; CHR15: NORMAL do sistema
        xor a
pp_invstore:
        ld ($0352),a
        jp pp_done

; --- cursor piscante -------------------------------------------------
; Mostrar = XOR da celula com o delta do modo (mono: $f0/$0f pela
; paridade da coluna limitada; colorido: rep(COLOR), pois frente^
; fundo = COLOR, um dos dois e sempre 0). O delta do show fica em
; curdelta e o hide usa o guardado: trocar COLOR/INVERSE/modo com
; o cursor visivel nao corrompe a celula.
cursor_show:
        call mode_guard
        jr nc,cs_act
        jp z,cb_CB1D              ; TEXT: delega p/ a ROM
        ret                     ; grafico sem modo: suprime
cs_act:
        ld a,(curvis)
        or a
        ret nz
        ld a,1
        ld (curvis),a
        ld a,($0358)
        rra
        jr c,cs_color
        ld a,(col)              ; mono: delta pela paridade da coluna
        cp 64                   ; limitada (quebra pendente = col 63)
        jr c,cs_par
        ld a,63
cs_par:
        and 1
        ld a,$f0
        jr z,cs_store
        ld a,$0f
        jr cs_store
cs_color:
        push bc                 ; color_rep destroi B; vetor preserva
        call color_rep
        pop bc
cs_store:
        ld (curdelta),a
        jr cursor_toggle
cursor_hide:
        call mode_guard
        jr nc,ch_act
        jp z,cb_CB2D
        ret
ch_act:
        ld a,(curvis)
        or a
        ret z
        xor a
        ld (curvis),a
cursor_toggle:
        push hl
        push de
        push bc
        push af
        call vram_show
        call cell_addr
        ld a,(curdelta)
        ld e,a
        ld bc,$0620             ; B=6 linhas, C=32 (passo da VRAM)
ct_loop:
        ld a,(hl)
        xor e
        ld (hl),a
        add hl,bc
        djnz ct_loop
        call vram_hide
        pop af
        pop bc
        pop de
        pop hl
        ret
blink:                          ; JOBM: chamado a cada varredura
        call mode_guard
        jr nc,blink_act
        jp z,cb_C0E9              ; TEXT: piscar original da ROM
        ret                     ; grafico sem modo ativo: nada
blink_act:
        push hl
        push af
        ld hl,blinkcnt
        dec (hl)
        jr nz,blink_ret
        ld (hl),24
        ld a,(curvis)
        or a
        jr z,blink_show
        call cursor_hide
        jr blink_ret
blink_show:
        call cursor_show
blink_ret:
        pop af
        pop hl
        ret

; mode_guard: sem carry = modo ativo; com carry = sem modo
; (Z se TEXT: o chamador delega p/ a ROM; NZ se grafico sem
; modo: suprime). So A/flags mudam.
mode_guard:
        ld a,(MODE)
        or a
        ret nz                  ; carry=0 (or a limpa)
        ld a,($0358)
        or a
        scf
        ret

; set_geom: ncols/nlines a partir do GFX_MODE (2 mono 64x32;
; 1 GR 32x10; 3 GR6 32x32; 0 TEXT 32x32, sem uso). Destroi A;
; preserva HL.
set_geom:
        push hl
        ld a,($0358)
        cp 2
        ld hl,$2040             ; mono: ncols=64, nlines=32
        jr z,sg_store
        cp 1
        ld hl,$0a20             ; GR: ncols=32, nlines=10
        jr z,sg_store
        ld hl,$2020             ; GR6/TEXT: ncols=32, nlines=32
sg_store:
        ld (ncols),hl           ; ncols/nlines adjacentes no estado
        pop hl
        ret

; --- fonte 4x6 par/impar: 48 pares x 6 linhas = 288 bytes ------------
font:
        defb $40,$40,$40,$40,$00,$40,$5a,$fa,$50,$f0,$50,$00,$c7,$da,$26
        defb $42,$be,$34,$44,$4a,$04,$0a,$0b,$06,$42,$24,$24,$24,$24,$42
        defb $0a,$44,$ef,$44,$4a,$00,$00,$00,$e0,$00,$04,$08,$10,$20,$20
        defb $40,$44,$80,$44,$ca,$4a,$4a,$e4,$00,$cc,$22,$44,$28,$ce,$00
        defb $ea,$8a,$ce,$22,$c2,$00,$e6,$28,$4c,$4a,$44,$00,$44,$aa,$64
        defb $2a,$c4,$00,$00,$44,$00,$00,$44,$80,$02,$e4,$08,$e4,$02,$00
        defb $c4,$22,$41,$02,$44,$00,$46,$aa,$eb,$a8,$a7,$00,$6c,$8a,$8c
        defb $8a,$6c,$00,$ec,$8a,$ca,$8a,$ec,$00,$6e,$88,$ac,$a8,$68,$00
        defb $ea,$4a,$4e,$4a,$ea,$00,$a2,$a2,$c2,$aa,$a4,$00,$98,$b8,$d8
        defb $98,$9e,$00,$49,$ad,$ab,$a9,$49,$00,$4c,$aa,$ac,$a8,$68,$20
        defb $6c,$8a,$4c,$2a,$ca,$00,$ae,$a4,$a4,$a4,$44,$00,$9a,$9a,$9a
        defb $ba,$d4,$00,$aa,$aa,$44,$4a,$4a,$00,$6e,$42,$44,$48,$4e,$60
        defb $68,$24,$24,$22,$22,$61,$04,$0a,$00,$00,$00,$e0,$04,$62,$90
        defb $70,$20,$00,$08,$68,$8c,$8a,$6c,$00,$02,$62,$e6,$8a,$66,$00
        defb $06,$64,$ae,$64,$24,$c0,$48,$08,$4c,$4a,$4a,$00,$82,$80,$a2
        defb $c2,$a2,$0c,$04,$d4,$a4,$a4,$a6,$00,$00,$4c,$aa,$aa,$4a,$00
        defb $00,$6c,$aa,$6c,$28,$28,$00,$6a,$8c,$48,$c8,$00,$04,$a4,$ae
        defb $a4,$66,$00,$00,$9a,$9a,$ba,$d4,$00,$00,$aa,$a4,$64,$2a,$c0
        defb $20,$4e,$c2,$44,$4e,$20,$44,$24,$34,$24,$24,$44,$00,$00,$06
        defb $0c,$00,$00

; ===== B_EXT faixa texto $30-$34 (extensao so da ROM B) =====
; Despachante no banco 1, stub $C14E no banco 0. Mesma
; semantica dos comandos COLUMN 80/COLUMN 32/TEXT do BASIC
; (residente col80/col32/text_stub), sem parar o BASIC:
; A=status (0 ok, 3 sem modo COLUMN ativo, 6 argumento
; invalido). Destroi AF/BC/DE/HL salvo saidas; IX/IY e
; sombra preservados. Estado compartilhado: MODE $006E,
; ACTMODE, grade/cursor do estado $019B-$01A4.
tx_bext:                        ; A=$30-$34
        cp $30
        jr z,tx_bx_col80
        cp $31
        jr z,tx_bx_col32
        cp $32
        jr z,tx_bx_off
        cp $33
        jr z,tx_bx_curget
        cp $34
        jr z,tx_bx_curset
        ld a,6
        ret
; $30 COLUMN 80 (mono 64x32): ja mono = nada.
tx_bx_col80:
        ld a,(MODE)
        dec a
        jr z,tx_bx_ok           ; ja mono
        ld a,1
        ld (ACTMODE),a
        call activate
        jr tx_bx_ok
; $31 COLUMN 32 (colorido 32 colunas): ja colorido = nada;
; do mono desativa, entra GR6 e ativa colorido; fora de
; modo, em GR/GR6 ativa colorido e em TEXT/HGR segue o
; caminho original do COLUMN 32 ($D50D: trava/destrava
; graficos + HOME, sem ativar grade).
tx_bx_col32:
        ld a,(MODE)
        dec a
        jr z,tx_bx_c32mono
        dec a
        jr z,tx_bx_ok           ; ja colorido
        ld a,($0358)            ; GFX_MODE
        rra
        jr nc,tx_bx_c32orig     ; TEXT/HGR: A=GFX>>1 p/ o $D50D
        ld a,2                  ; GR/GR6: colorido
        ld (ACTMODE),a
        call activate
        jr tx_bx_ok
tx_bx_c32orig:
        call cb_D50D              ; callback banco 0 (A preservado)
        jr tx_bx_ok
tx_bx_c32mono:
        call deactivate
        ld hl,@STUB_RET@         ; GR6 sem fantasma de cursor
        ld ($00f7),hl            ; (gr_chk e tail p/ o BASIC;
        ld ($00f9),hl            ; aqui precisa voltar)
        ld hl,MODE               ; texto vazio (MODE=0)
        ld a,3
        call cb_D4AC               ; GR6 comum, com retorno
        ld a,2
        ld (ACTMODE),a
        call activate
        jr tx_bx_ok
; $32 desligar: volta ao TEXT (deactivate: MODE=0,
; GFX_MODE=TEXT, DLNG=32, WIDTH_CUR=255), sem limpar a
; VRAM nem fazer HOME (o comando TEXT do BASIC completa).
; Ja desligado = nada, sucesso.
tx_bx_off:
        ld a,(MODE)
        or a
        jr z,tx_bx_ok
        call deactivate
tx_bx_ok:
        xor a
        ret
; $33 cursor ler: B=linha, C=coluna, D=linhas, E=colunas
; da grade ativa. Sem COLUMN ativo: A=3.
tx_bx_curget:
        ld a,(MODE)
        or a
        jr z,tx_bx_nomode
        ld a,(row)
        ld b,a
        ld a,(col)
        ld c,a
        ld a,(nlines)
        ld d,a
        ld a,(ncols)
        ld e,a
        xor a
        ret
; $34 cursor posicionar: B=linha, C=coluna (0-based, dentro
; da grade; fora: A=6 sem mover). Esconde o cursor antes e
; mostra depois na celula nova; PRINT_COL/LCNT acompanham.
tx_bx_curset:
        ld a,(MODE)
        or a
        jr z,tx_bx_nomode
        ld a,(nlines)
        dec a
        cp b
        jr c,tx_bx_bad          ; linha >= linhas
        ld a,(ncols)
        dec a
        cp c
        jr c,tx_bx_bad          ; coluna >= colunas
        push bc
        call cursor_hide
        pop bc
        ld a,b
        ld (row),a
        ld a,c
        ld (col),a
        call sync_col
        call cursor_show
        xor a
        ret
tx_bx_nomode:
        ld a,3
        ret
tx_bx_bad:
        ld a,6
        ret

; estado em RAM de sistema $019B-$01A4 (sem baixar o himem)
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
end_routine:

; ===== stubs de callback p/ a ROM principal (banco 0) =====
cb_C060:
        call gate_b0
        defw $C060
        ret
cb_C0E9:
        call gate_b0
        defw $C0E9
        ret
cb_C89A:
        call gate_b0
        defw $C89A
        ret
cb_CB1D:
        call gate_b0
        defw $CB1D
        ret
cb_CB2D:
        call gate_b0
        defw $CB2D
        ret
cb_D4AC:
        call gate_b0
        defw $D4AC
        ret
cb_D50D:
        call gate_b0
        defw $D50D
        ret
cb_E127:
        call gate_b0
        defw $E127
        ret
cb_E13E:
        call gate_b0
        defw $E13E
        ret
