; Inteiros exatos AB% (int16) / AB! (int32) incorporados
; na ROM B, banco 3 XIP ($C000), sempre disponiveis via
; CLEAR2: nada carrega de fita/SD, sem magic/checksum.
; TYPE $038C: 0 float, 1 string, 2 int16, 3 int32.
; FAC $03BF: float MBF ou int32 cru quando TYPE>=2.
gate_b0 equ $FF9F
        org $C000
payload_code:
fac_push_local:                 ; replica de $ED04 (pilha de operandos)
        ex de,hl
        ld hl,($03BF)
        ex (sp),hl
        push hl
        ld hl,($03C1)
        ex (sp),hl
        push hl
        ex de,hl
        ret           ; $3862

FAC     equ $03BF
TYPE    equ $038C
TMP32   equ $0362
ACC64   equ $0366
SIGNB   equ $036E
OPID    equ $036F
SAVBC   equ $0370
SAVHL   equ $0372
MUL64   equ $0376
OVFLIT  equ $038B

; ===== sec_a (trampolins2.asm:17-461, 728 bytes) =====
chunk_sec_a_start:
; ---------- sufixo em $E4A9: B,C nome; A char; HL texto ----------
parse_suffix:
        cp '$'
        jr z,ps_str
        cp '%'
        jr z,ps_i16
        cp '!'
        jr z,ps_i32
        xor a
        ld (TYPE),a
        jp cb_E4B7
ps_str: ld a,1
        ld (TYPE),a
        ld ($0390),a
        ld a,c
        or $80
        ld c,a
        jr ps_adv
ps_i16: ld a,2
        ld (TYPE),a
        ld a,c
        xor $40
        ld c,a
        jr ps_adv
ps_i32: ld a,3
        ld (TYPE),a
        ld a,b
        or $80
        ld b,a
        ld a,c
        or $80
        ld c,a
ps_adv: push bc
        call cb_DDA0
        pop bc
        jp cb_E4B7

; BC nome -> A tipo 0/1/2/3 (preserva BC,DE,HL)
decode_name:
        bit 7,b
        jr nz,dn_b80
        bit 7,c
        jr nz,dn_str
        ld a,c
        or a
        jr z,dn_float
        cp $30
        jr c,dn_i16chk
        cp $3A
        jr c,dn_float
        cp $41
        jr c,dn_i16chk
        cp $5B
        jr c,dn_float
dn_i16chk2:
        ld a,2
        ret
dn_float:
        xor a
        ret
dn_i16chk:
        ld a,2
        ret
dn_str: ld a,1
        ret
dn_b80: bit 7,c
        jr z,dn_float   ; DEF FN
        ld a,3
        ret

; ---------- helpers ----------
copy4:  ld bc,4
        ldir
        ret
zero_b: xor a           ; HL destino, B bytes
zb1:    ld (hl),a
        inc hl
        djnz zb1
        ret
neg_hl: or a            ; nega 4 bytes em HL
        ld b,4
nh1:    ld a,0
        sbc a,(hl)
        ld (hl),a
        inc hl
        djnz nh1
        ret
shl_b:  push bc
        push hl
        or a
sl1:    rl (hl)
        inc hl
        djnz sl1
        pop hl
        pop bc
        ret
shr_b:  push bc
        push hl
        or a
sr1:    rr (hl)
        dec hl
        djnz sr1
        pop hl
        pop bc
        ret
add_b:  or a            ; (DE)+=(HL), B bytes
ab1:    ld a,(de)
        adc a,(hl)
        ld (de),a
        inc hl
        inc de
        djnz ab1
        ret
fac_tmp:
        ld hl,FAC
        ld de,TMP32
        jr copy4
tmp_fac:
        ld hl,TMP32
        ld de,FAC
        jr copy4

; ---------- leitura de variavel em $E392 ----------
var_load:
        call cb_E484
var_create:
        push hl
        ex de,hl
        ld (FAC),hl
        ld a,(TYPE)
        cp 2
        jr nc,vl_int
        ld a,($0390)
        or a
        call z,cb_ED11
        pop hl
        ret
vl_int: call var_load_int
        pop hl
        ret

; ---------- int exato -> float (se TYPE>=2) ----------
int2float_if:
        ld a,(TYPE)
        cp 2
        ret c
        push bc
        push de
        push hl
        xor a
        ld (TYPE),a
        call fac_tmp
        ld a,(TMP32+3)
        ld (SIGNB),a
        or a
        jp p,i2f_abs
        ld hl,TMP32
        call neg_hl
i2f_abs:
        ld hl,TMP32
        ld a,(hl)
        inc hl
        or (hl)
        inc hl
        or (hl)
        inc hl
        or (hl)
        jr nz,i2f_nz
        ld hl,FAC
        ld b,4
        call zero_b
        jr i2f_done
i2f_nz: ld b,31
i2f_norm:
        bit 7,(hl)
        jr nz,i2f_pack
        push bc
        ld hl,TMP32
        ld b,4
        call shl_b
        pop bc
        ld hl,TMP32+3
        dec b
        jr i2f_norm
i2f_pack:
        ld a,b
        add a,$81
        ld (FAC+3),a
        ld a,(TMP32+3)
        and $7F
        ld b,a
        ld a,(SIGNB)
        and $80
        or b
        ld (FAC+2),a
        ld a,(TMP32+2)
        ld (FAC+1),a
        ld a,(TMP32+1)
        ld (FAC),a
i2f_done:
        pop hl
        pop de
        pop bc
        ret

; ---------- FAC -> TMP32 truncando; overflow ?SE ----------
fac_float_tmp:
        push bc
        push de
        push hl
        jr ft_float
fac_to_tmp:
        push bc
        push de
        push hl
        ld a,(TYPE)
        cp 2
        jr c,ft_float
        call fac_tmp
        jp ft_done
ft_float:
        ld a,(FAC+3)
        or a
        jr z,ft_zero
        sub $81
        jr c,ft_zero
        cp 32
        jr c,ft_ok
        cp 32
        jr nz,ft_over
ft_ok:  ld b,a
        ld a,(FAC+2)
        ld (SIGNB),a
        and $7F
        or $80
        ld (TMP32+3),a
        ld a,(FAC+1)
        ld (TMP32+2),a
        ld a,(FAC)
        ld (TMP32+1),a
        xor a
        ld (TMP32),a
        ld a,31
        sub b
        jr z,ft_sign
        ld b,a
ft_shift:
        push bc
        ld hl,TMP32+3
        ld b,4
        call shr_b
        pop bc
        djnz ft_shift
ft_sign:
        ld a,(SIGNB)
        or a
        jp p,ft_check
        ld hl,TMP32
        call neg_hl
ft_check:
        ld a,(OVFLIT)
        or a
        jp nz,ft_over
        ld a,(FAC+3)
        cp $A0
        jp nz,ft_done
        ld a,(SIGNB)
        or a
        jp p,ft_over
        ld a,(TMP32+3)
        cp $80
        jr nz,ft_over
        ld a,(TMP32+2)
        or a
        jr nz,ft_over
        ld a,(TMP32+1)
        or a
        jr nz,ft_over
        ld a,(TMP32)
        or a
        jr nz,ft_over
        jr ft_done
ft_zero:
        ld hl,TMP32
        ld b,4
        call zero_b
ft_done:
        pop hl
        pop de
        pop bc
        ret
ft_over:
        ld e,10
        jp cb_D856

; TMP32 -> (HL) conforme A tipo; int16 valida antes de gravar
store_tmp:
        cp 3
        jr z,st_32
        ld a,(TMP32+2)
        ld b,a
        ld a,(TMP32+3)
        cp b
        jr nz,ft_over
        ld a,(TMP32+1)
        add a,a
        sbc a,a
        cp b
        jr nz,ft_over
        ld a,(TMP32)
        ld (hl),a
        inc hl
        ld a,(TMP32+1)
        ld (hl),a
        ret
st_32:  ex de,hl
        ld hl,TMP32
        jp copy4

; ---------- LET em $DFD7 ----------
let_tramp:
let_body:
        call cb_E484
        ld a,(hl)               ; SYNCHK '=' local
        cp $C6
        jp nz,cb_D848             ; ?SN
        call cb_DDA0
        push de
        ld a,(TYPE)
        push af
        call cb_E2D0
        pop af
        ex (sp),hl
        ld ($03AF),hl
        cp 2
        jr nc,let_int
        cp 1
        jr z,let_str
        ld a,($0390)
        or a
        jr nz,let_tm
        push hl
        call int2float_if
        call cb_ED2B
        pop de
        pop hl
        ret
let_str:
        ld a,($0390)
        or a
        jr z,let_tm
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
        defb $F3,$F5,$AF,$32,$3B,$00,$D3,$0A,$F1,$FB,$C3,$F2,$DF
let_tm: ld e,24
        jp cb_D856
let_int:
        ld b,a
        ld a,($0390)
        or a
        jr nz,let_tm
        ld a,b
        push af
        push hl
        call fac_to_tmp
        pop hl
        pop af
        call store_tmp
        pop hl
        ret

; ---------- INPUT/READ em $E215 ----------
store_input:
        ld a,(TYPE)
        cp 2
        jr c,si_float
        push af
        push hl
        call fac_to_tmp
        pop hl
        pop af
        jp store_tmp
si_float:
        call int2float_if
        jp cb_ED2B

; ---------- arrays ----------
alloc_size:             ; em $E584, BC nome
        call decode_type
        ld de,4
        cp 2
        ret nz
        ld de,2
        ret
array_found:            ; em $E56E, BC nome
        call decode_type
        ld a,($038F)
        or a
        ret
decode_type:
        call decode_name
        ld (TYPE),a
        ret
offset_scale:           ; em $E5FC, HL indice, pilha base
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
        jp cb_E600

; ---------- GC ----------
gc_simple:              ; em $E7A4, HL=B
        bit 7,(hl)
        jp z,cb_E7D8
        ld de,5
        add hl,de
        ret
gc_array:               ; em $E7B4
        call cb_ED22
        bit 7,e
        ret z
        bit 7,d
        ret z
        ld e,0
        ret

primary_clear:          ; em $E344
        xor a
        ld ($0390),a
        ld (TYPE),a
        ld (OVFLIT),a
        jp cb_E348
eval_numeric:           ; em $E2BC
        call cb_E2D0
        jp check_numeric
defn_param:             ; em $E652
        call cb_E484
        ld a,(TYPE)
        cp 2
        ret c
        ld e,2
        jp cb_D856

chunk_sec_a_end:

; ===== sec_0 (trampolins2.asm:465-895, 830 bytes) =====
chunk_sec_0_start:
op_push:                ; em $E32D
        inc sp
        inc sp
        inc sp
        inc sp
        inc sp
        inc sp                  ; descarta frame do gate
        push bc
        ld bc,$E2DF
        push bc
        ld b,e
        ld c,d
        call fac_push_local
        ld a,(TYPE)
        push af
        ld e,b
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
        ld hl,($03A8)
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
op_tramp_template:              ; di/push af/xor/ld CURBANK/out/pop af/ei/jp cb_E2D3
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
        defw $00A9
op_add: ld a,0
        jr op_common
op_sub: ld a,1
        jr op_common
op_mul: ld a,2
        jr op_common
op_div: ld a,3
        jr op_common
op_pow: ld a,4
        jr op_common
op_and: ld a,5
        jr op_common
op_or:  ld a,6
        jr op_common
op_rel: ld a,7
op_common:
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
        ld a,(OPID)
        ld (SAVBC),bc
        ld (SAVHL),hl
        pop af
        ld ($038A),a
        ld b,a
        ld a,($0390)
        or a
        jr nz,oc_float
        ld a,b
        cp 2
        jr c,oc_float
        ld a,(TYPE)
        cp 2
        jr c,oc_float
        ld a,(OPID)
        cp 2
        jr c,op_exact
        cp 7
        jr z,op_exact
oc_float:
        call int2float_if
        ld hl,FAC
        ld de,ACC64
        call copy4
        pop de
        pop hl
        ld (FAC),hl
        ld (FAC+2),de
        ld a,($038A)
        ld (TYPE),a
        call int2float_if
        call fac_push_local
        ld hl,ACC64
        ld de,FAC
        call copy4
        xor a
        ld (TYPE),a
        ld bc,(SAVBC)
        ld hl,(SAVHL)
        ld a,(OPID)
        add a,a
        ld e,a
        ld d,0
        ld hl,op_orig
        add hl,de
        ld a,(hl)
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
        defb $F3,$F5,$AF,$32,$3B,$00,$D3,$0A,$F1,$FB,$C3,$00,$00
op_orig:
        defw $EE72,$EA95,$EBCD,$EC2B,$EF8A,$E3DA,$E3D9,$E414
op_exact:
        pop de
        pop hl
        ld (TMP32),hl
        ld (TMP32+2),de
        ld a,(OPID)
        or a
        jr z,oe_add
        cp 1
        jr z,oe_sub
        call cmp32
        inc a
        ld b,a
        ld a,2
        jr z,oe_bit
oe_bit_loop:
        add a,a
        djnz oe_bit_loop
oe_bit: ld hl,(SAVBC)
        and l
        ld hl,(SAVHL)
        ld bc,(SAVBC)
        ld de,0
        jr z,oe_false
        ld de,$8081
oe_false:
        ld hl,FAC
        ld b,4
        call zero_b
        ld a,d
        ld (FAC+2),a
        ld a,e
        ld (FAC+3),a
        xor a
        ld (TYPE),a
        ld hl,(SAVHL)
        ret
oe_add: ld a,(FAC+3)
        ld (SIGNB),a
        ld hl,TMP32
        ld de,FAC
        ld b,4
        call add_b
        ld a,(SIGNB)
        ld b,a
        ld a,(TMP32+3)
        xor b
        jp m,oe_done
        ld a,(FAC+3)
        xor b
        jp m,op_over
        jr oe_done
oe_sub: ld a,(TMP32+3)
        ld (SIGNB),a
        ld hl,FAC
        ld de,TMP32
        or a
        ld b,4
sb1:    ld a,(de)
        sbc a,(hl)
        ld (de),a
        inc hl
        inc de
        djnz sb1
        ld a,(SIGNB)
        ld b,a
        ld a,(FAC+3)
        xor b
        jp p,oe_subcopy
        ld a,(TMP32+3)
        xor b
        jp m,op_over
oe_subcopy:
        call tmp_fac
        jr oe_done
oe_done:
        ld a,3
        ld (TYPE),a
        ld bc,(SAVBC)
        ld hl,(SAVHL)
        ret
op_over:
        ld e,10
        jp cb_D856
cmp32:  ld a,(FAC+3)
        ld b,a
        ld a,(TMP32+3)
        xor b
        jp m,cmp_sign
        ld hl,TMP32+3
        ld de,FAC+3
        ld b,4
cmp_loop:
        ld a,(de)
        cp (hl)
        jr nz,cmp_ne
        dec hl
        dec de
        djnz cmp_loop
        xor a
        ret
cmp_ne: jr c,cmp_lt
        ld a,1
        ret
cmp_sign:
        ld a,b
        or a
        jp m,cmp_lt
        ld a,1
        ret
cmp_lt: ld a,-1
        ret
; ---------- menos unario em $E381 ----------
neg_tramp:
        ld d,$7D
        call cb_E2D3
        ld hl,($03B1)
        push hl
        ld a,(TYPE)
        cp 2
        jr c,neg_float
        ld a,(FAC+3)
        cp $80
        jr nz,neg_do
        ld a,(FAC+2)
        ld b,a
        ld a,(FAC+1)
        or b
        ld b,a
        ld a,(FAC)
        or b
        jp z,op_over
neg_do: ld hl,FAC
        call neg_hl
        pop hl
        ret
neg_float:
        call cb_ECFC
        call cb_E2BF
        pop hl
        ret

; ---------- PRINT/STR$ em $EE96 ----------
print_tramp:
        ld hl,$03C4
        ld a,(TYPE)
        cp 2
        jp c,cb_EE99
        push bc
        push de
        push hl
        call fac_tmp
        pop hl
        ld a,' '
        ld (SIGNB),a
        ld a,(TMP32+3)
        or a
        jp p,pt_abs
        ld a,'-'
        ld (SIGNB),a
        push hl
        ld hl,TMP32
        call neg_hl
        pop hl
pt_abs: ld a,(SIGNB)
        ld (hl),a
        inc hl
        ld (SAVHL),hl
        ld b,0
pt_div: push bc
        call div10_tmp
        pop bc
        add a,'0'
        push af
        inc b
        ld a,(TMP32)
        ld c,a
        ld a,(TMP32+1)
        or c
        ld c,a
        ld a,(TMP32+2)
        or c
        ld c,a
        ld a,(TMP32+3)
        or c
        jr nz,pt_div
        ld hl,(SAVHL)
pt_rev: pop af
        ld (hl),a
        inc hl
        djnz pt_rev
        xor a
        ld (hl),a
        ld hl,$03C4
        pop de
        pop bc
        ret
div10_tmp:
        ld de,0
        ld b,32
d10_loop:
        push bc
        ld hl,TMP32
        ld b,4
        call shl_b
        pop bc
        rl e
        rl d
        ld a,e
        sub 10
        jr c,d10_no
        ld e,a
        ld a,(TMP32)
        inc a
        ld (TMP32),a
d10_no: djnz d10_loop
        ld a,e
        ret

; ---------- parser de numero em $EDEF ----------
parse_num:
        xor a
        ld (OVFLIT),a
        push hl
        ld hl,TMP32
        ld b,4
        call zero_b
        pop hl
        push hl
        xor a
        ld (SIGNB),a
pn_sp:  ld a,(hl)
        cp ' '
        jr nz,pn_sg
        inc hl
        jr pn_sp
pn_sg:  cp '-'
        jr nz,pn_pl
        ld a,$80
        ld (SIGNB),a
        inc hl
        jr pn_dg
pn_pl:  cp '+'
        jr nz,pn_dg
        inc hl
pn_dg:  ld a,(hl)
        sub '0'
        jp c,pn_fb
        cp 10
        jp nc,pn_fb
pn_lp:  ld (SAVHL),hl
        ld a,(hl)
        sub '0'
        jr c,pn_end
        cp 10
        jr nc,pn_end
        push af
        push hl
        call mul10_tmp
        pop hl
        pop de
        jr c,pn_fb_ovf
        ld a,(TMP32)
        add a,d
        ld (TMP32),a
        ld hl,TMP32+1
        jr nc,pn_nx
pn_cy:  inc (hl)
        jr nz,pn_nx
        inc hl
        jr pn_cy
pn_nx:  ld hl,(SAVHL)
        inc hl
        jr pn_lp
pn_end: ld a,(hl)
        cp '.'
        jp z,pn_fb
        cp 'E'
        jp z,pn_fb
        ld a,(TMP32+3)
        or a
        jp p,pn_ok
        cp $80
        jr nz,pn_fb_ovf
        ld a,(TMP32+2)
        ld b,a
        ld a,(TMP32+1)
        or b
        ld b,a
        ld a,(TMP32)
        or b
        jr nz,pn_fb_ovf
        ld a,(SIGNB)
        or a
        jp z,pn_fb
pn_ok:  ld a,(SIGNB)
        or a
        jr z,pn_pos
        push hl
        ld hl,TMP32
        call neg_hl
        pop hl
pn_pos: push hl
        call tmp_fac
        pop hl
pn_skip:
        ld a,(hl)
        cp ' '
        jr nz,pn_ret
        inc hl
        jr pn_skip
pn_ret: ld a,3
        ld (TYPE),a
        xor a
        ld ($0390),a
        pop de
        ret
pn_fb_ovf:
        ld a,1
        ld (OVFLIT),a
pn_fb:  pop hl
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
pn_tramp_template:              ; di/push af/xor/ld CURBANK/out/pop af/ei/jp cb_EDF2
        defb $F3,$F5,$AF,$32,$3B,$00,$D3,$0A,$F1,$FB,$C3,$F2,$ED
mul10_tmp:
        ld hl,TMP32
        ld de,ACC64
        call copy4
        call shl_tmp
        ret c
        call shl_tmp
        ret c
        ld hl,ACC64
        ld de,TMP32
        ld b,4
        call add_b
        ret c
shl_tmp:
        ld hl,TMP32
        ld b,4
        jp shl_b
chunk_sec_0_end:

; ===== sec_1 (trampolins2.asm:900-926, 53 bytes) =====
chunk_sec_1_start:
func_tramp:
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
                                ; com a pilha original do despacho
check_string:
        ld a,(TYPE)
        cp 2
        jp c,cb_E2C0
        ld e,24
        jp cb_D856
chunk_sec_1_end:

; ===== sec_2 (trampolins2.asm:931-982, 82 bytes) =====
chunk_sec_2_start:
next_load:              ; em $E287, DE variavel, HL copia quadro
        push hl
        dec de
        dec de
        ld a,(de)
        ld c,a
        inc de
        ld a,(de)
        ld b,a
        inc de
        call decode_type
        cp 2
        jr c,nl_float
        ex de,hl
        call var_load_int
        call int2float_if
        pop hl
        push hl
        call cb_EA8C
        pop hl
        inc hl
        inc hl
        inc hl
        inc hl
        ret
nl_float:
        pop hl
        jp cb_ED11
var_load_int:           ; HL valor, TYPE 2/3 -> FAC exato
        ld a,(TYPE)
        cp 3
        jp z,vli32
        ld a,(hl)
        ld (FAC),a
        inc hl
        ld a,(hl)
        ld (FAC+1),a
        add a,a
        sbc a,a
        ld (FAC+2),a
        ld (FAC+3),a
        ret
next_store:             ; em $E290, HL variavel, FAC float soma
        ld a,(TYPE)
        cp 2
        jp c,cb_ED2B
        push af
        push hl
        call fac_float_tmp
        pop hl
        pop af
        jp store_tmp
chunk_sec_2_end:

; ===== sec_8 (trampolins2.asm:987-988, 6 bytes) =====
chunk_sec_8_start:
vli32:  ld de,FAC
        jp copy4
chunk_sec_8_end:

; ===== sec_6 (trampolins2.asm:1043-1051, 19 bytes) =====
chunk_sec_6_start:
check_numeric:
        call int2float_if
        jp cb_E2BF
error_tramp:
        xor a
        ld (TYPE),a
        ld (OVFLIT),a
        call cb_D9C7
        jp cb_D859
chunk_sec_6_end:

; ===== sec_7 (trampolins2.asm:1054-1065, 24 bytes) =====
chunk_sec_7_start:
e51d_tramp:
        ld a,(TYPE)
        cp 2
        jr c,e51_fl
        ld hl,FAC
        ld b,4
        call zero_b
        pop hl
        ret
e51_fl: xor a
        ld (FAC+3),a
        jp cb_E520
chunk_sec_7_end:

; ===== sec_5p (trampolins2.asm:1112-1125, 21 bytes) =====
chunk_sec_5p_start:
fn_store:
        call int2float_if
        jp cb_ED2B
next_add:
        push hl
        dec hl
        ld b,(hl)
        dec hl
        ld c,(hl)
        call decode_type
        pop hl
        cp 2
        jp c,cb_EA8C
        ret
chunk_sec_5p_end:

; ---------- wrappers do contrato de 30 vetores ----------
; V2: LET (cc_let JP, topo da pilha = $DFDA) x DEF FN ($E652 CALL,
; retorno $E655). No LET o retorno $DFDA e descartado: let_body ja faz
; o SYNCHK '=' e retorna ao despachante $DD4E abaixo dele.
; DE/A sao destruidos por $E484 de qualquer forma.
let_dispatch:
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
        jp let_body
; V3: INPUT/READ (ret $E218) x DEF FN arg (ret $E68F) x NEXT (ret $E293).
; DE e destruido por $ED2B/store_tmp de qualquer forma.
store_dispatch:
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
        exx
        cp $18
        jp z,store_input
        cp $8F
        jp z,fn_store
        jp next_store
; Ganchos que viraram CALL vetor mas cuja rotina continua por JP:
; descarta o retorno sem tocar em registradores (INC SP x2).
eval_entry:
        inc sp
        inc sp
        inc sp
        inc sp
        inc sp
        inc sp
        exx
        pop de
        push bc
        push bc
        push bc
        push de
        ld de,@RET_CALLER@
        push de
        exx
        jp eval_numeric
func_entry:
        inc sp
        inc sp
        inc sp
        inc sp
        inc sp
        inc sp                  ; descarta frame do gate
        inc sp
        inc sp                  ; descarta retorno $E3D3
        jp func_tramp
error_entry:
        inc sp
        inc sp
        inc sp
        inc sp
        inc sp
        inc sp
        jp error_tramp
e51d_entry:
        inc sp
        inc sp
        inc sp
        inc sp
        inc sp
        inc sp
        exx
        pop de
        push bc
        push bc
        push bc
        push de
        ld de,@RET_CALLER@
        push de
        exx
        jp e51d_tramp
payload_end:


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
        defw @STUB_INT0@
        defw @STUB_INT1@
        defw @STUB_INT2@
        defw @STUB_INT3@
        defw @STUB_INT4@
        defw @STUB_INT5@
        defw @STUB_INT6@
        defw @STUB_INT7@
        defw @STUB_INT8@
        defw @STUB_INT9@
        defw @STUB_INT10@
        defw @STUB_INT11@
        defw @STUB_INT12@
        defw @STUB_INT13@
        defw @STUB_INT14@
        defw @STUB_INT15@
        defw @STUB_INT16@
        defw @STUB_INT17@
        defw @STUB_INT18@
        defw @STUB_INT19@
        defw @STUB_INT20@
        defw @STUB_INT21@
        defw @STUB_INT22@
        defw @STUB_INT23@
        defw @STUB_INT24@
        defw @STUB_INT25@
        defw @STUB_INT26@
        defw @STUB_INT27@
        defw @STUB_INT28@
        defw @STUB_INT29@

; ===== stubs de callback p/ a ROM principal (banco 0) =====
cb_D848:
        call gate_b0
        defw $D848
        ret
cb_D856:
        call gate_b0
        defw $D856
        ret
cb_D859:
        call gate_b0
        defw $D859
        ret
cb_D9C7:
        call gate_b0
        defw $D9C7
        ret
cb_DDA0:
        call gate_b0
        defw $DDA0
        ret
cb_E2BF:
        call gate_b0
        defw $E2BF
        ret
cb_E2C0:
        call gate_b0
        defw $E2C0
        ret
cb_E2D0:
        call gate_b0
        defw $E2D0
        ret
cb_E2D3:
        call gate_b0
        defw $E2D3
        ret
cb_E348:
        call gate_b0
        defw $E348
        ret
cb_E484:
        call gate_b0
        defw $E484
        ret
cb_E4B7:
        call gate_b0
        defw $E4B7
        ret
cb_E520:
        call gate_b0
        defw $E520
        ret
cb_E600:
        call gate_b0
        defw $E600
        ret
cb_E7D8:
        call gate_b0
        defw $E7D8
        ret
cb_EA8C:
        call gate_b0
        defw $EA8C
        ret
cb_ECFC:
        call gate_b0
        defw $ECFC
        ret
cb_ED11:
        call gate_b0
        defw $ED11
        ret
cb_ED22:
        call gate_b0
        defw $ED22
        ret
cb_ED2B:
        call gate_b0
        defw $ED2B
        ret
cb_EDF2:
        call gate_b0
        defw $EDF2
        ret
cb_EE99:
        call gate_b0
        defw $EE99
        ret
