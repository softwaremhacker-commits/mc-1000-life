; Driver CH376 (SD/FAT) incorporado na ROM B, banco 2 XIP
; ($C000), sempre disponivel: nada carrega de fita nem de
; arquivo do cartao, sem magic/checksum, sem controle de
; carregado. Estado/buffers em RAM de sistema (file1 $01D5,
; file2 $0040, IOBUF $0280), himem sempre no topo.
; PR#3/PR#4 = dois arquivos SD simultaneos (PR#0 tela,
; PR#1 impressora, PR#2 tela+impressora, PR#5 serial
; RS-232): SAVE "NOME" abre saida (PRINT/LIST gravam),
; LOAD "NOME" abre leitura (INPUT le), EXIT fecha o
; respectivo. Sem PR#3/PR#4/PR#5, SAVE/LOAD "NOME"
; gravam/carregam o programa. Com PR#5, PRINT/LIST vao
; p/ a serial e INPUT le dela (mesmo parser de campos);
; SAVE/LOAD "NOME" nao operam (codigo 3, BASIC continua)
; e EXIT so volta ao PR#0, sem fechar arquivo.
; Portas CH376: $08 dados, $09 comando/status, polling.

IOBUF_SZ equ 16                 ; buffer de escrita por slot                 ; flush da escrita a cada 96 B

; contexto salvo pelo bootstrap (pagina zero livre $00DC-$00EC)
; IOBUF/NAMEBUF/cwd_path no estado do driver (fim do arquivo)

; sistema BASIC
PRDEST   equ $0128
JOBM     equ $0130
MODE_FLAG equ $0106
KEY0     equ $011B
SCREEN_END_LO equ $015E
WIDTH_CUR equ $0342
STRING_FLAG equ $0390
STACK_TOP equ $0345
TXTTAB   equ $0349
GFX_MODE equ $0358
MEMSIZ   equ $0392
FRETOP   equ $03A6
TEXT_PTR equ $03AF
VARTAB   equ $03B7
STREND   equ $03BB
CAS_START equ $00FB
CAS_END  equ $00FD

disp_text equ $00CE
disp_sp equ $00D0
SDFLAG equ $006C
SDSTATE equ $006D
SDRES equ $00F0
SDERR equ $00F1
SDCOUNT equ $00F2
SDCOUNTH equ $00F3
gate_b0 equ $FF9F
gate_b1 equ $FFA5
gate_tail equ $FFD5
IOFUNC equ $02D1
IOARG equ $02D2
IOVAL equ $02D5
SER_PUSHF equ $01FB
SER_PUSHC equ $01FC
        org $C000
; entradas: drv_dispatch, drv_char, drv_pr_close
drv_dispatch:
        ld (disp_text),hl
        ld hl,0
        add hl,sp
        ld (disp_sp),hl
        ld hl,(disp_text)
        ld a,1
        ld (SDRES),a            ; sucesso padrao; LIST conta, erro zera
        xor a
        ld (SDERR),a
        ld a,b
        add a,a
        ld e,a
        ld d,0
        push hl
        ld hl,disp_table
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        pop hl                  ; HL=texto
        push de                 ; handler
        ret
disp_table:
        defw cmd_save, cmd_load, cmd_savestar, cmd_loadstar
        defw cmd_listdir, cmd_tload, cmd_seq_save, cmd_seq_load
        defw cmd_tsave, cmd_input, cmd_exit, cmd_print
        defw cmd_listfile
        defw cmd_expr_save, cmd_expr_load
        defw cmd_savestar_expr, cmd_loadstar_expr

; ===== erros =====
err_code:                       ; A=codigo SDERR
        ld (SDERR),a
err_fi:                         ; erro SD: NAO para o BASIC
        ld a,(SDERR)
        or a
        jr nz,err_fi_set
        ld a,7                  ; generico leitura/escrita/timeout
        ld (SDERR),a
err_fi_set:
        xor a
        ld (SDRES),a
        ld a,(SDSTATE)
        and $EF                 ; limpa bit PRINT/LIST
        ld (SDSTATE),a
        ld hl,(disp_text)       ; avanca ate ':' ou fim (aspas cientes)
        ld b,0
err_scan:
        ld a,(hl)
        or a
        jr z,err_ret
        cp '"'
        jr z,err_quote
        bit 0,b
        jr nz,err_next
        cp ':'
        jr z,err_ret
err_next:
        inc hl
        jr err_scan
err_quote:
        ld a,b
        xor 1
        ld b,a
        jr err_next
err_ret:
        ld sp,(disp_sp)
        ld a,1
        or a                    ; NZ+NC (payload: erro, sem fallback)
        ret
err_sn:                         ; ?SN (arquivo continua aberto)
        ld e,2
        jr err_go
err_pi:
        ld e,8
err_go:
        jp cb_D856

; ===== primitivas CH376 ($08 dados, $09 comando/status) =====
ch_data_in:                     ; A=byte; carry=timeout (busy bit4)
        push bc
        ld bc,0
ch_di_lp:
        in a,($09)
        and $10
        jr z,ch_di_ok
        dec bc
        ld a,b
        or c
        jr nz,ch_di_lp
        pop bc
        scf
        ret
ch_di_ok:
        pop bc
        in a,($08)
        or a
        ret
ch_wait_status:                 ; espera INT# (bit7=0), A=status
        push bc
        push de
        ld d,4                  ; ~4x65536 voltas de polling
ch_ws_out:
        ld bc,0
ch_ws_lp:
        in a,($09)
        bit 7,a
        jr z,ch_ws_got
        dec bc
        ld a,b
        or c
        jr nz,ch_ws_lp
        dec d
        jr nz,ch_ws_out
        pop de
        pop bc
        scf
        ret
ch_ws_got:
        pop de
        pop bc
        ld a,$22                ; CMD_GET_STATUS
        out ($09),a
        jp ch_data_in
ch_cmd_status:                  ; A=comando -> A=status, carry=timeout
        out ($09),a
        jp ch_wait_status
ch_discard:                     ; descarta bloco RD_USB_DATA0
        ld a,$27
        out ($09),a
        call ch_data_in
        ret c
        or a
        ret z
        ld b,a
ch_disc_lp:
        call ch_data_in
        ret c
        djnz ch_disc_lp
        or a
        ret
ch_init:                        ; presenca + modo SD + mount (5 tent.)
        ld a,$06                ; CMD_CHECK_EXIST
        ld c,$57
        ld b,$A8
        call ch_cmd_expect
        ret c
        ld a,$15                ; CMD_SET_USB_MODE
        ld c,3                  ; host SD
        ld b,$51
        call ch_cmd_expect
        ret c
        ld b,5
ch_mount_lp:
        ld a,$31                ; CMD_DISK_MOUNT
        call ch_cmd_status
        jr c,ch_init_err
        cp $14
        jp z,ch_discard         ; identificacao (36 B)
        djnz ch_mount_lp
ch_init_err:
        scf
        ret
ch_cmd_expect:                  ; A=comando C=dado B=resposta esperada
        out ($09),a
        ld a,c
        out ($08),a
        call ch_data_in
        ret c
        cp b
        ret z
        scf
        ret
ch_set_name:                    ; HL=ASCIIZ
        ld a,$2F                ; CMD_SET_FILE_NAME
        out ($09),a
ch_sn_lp:
        ld a,(hl)
        out ($08),a
        inc hl
        or a
        jr nz,ch_sn_lp
        ret
ch_open:                        ; HL=nome -> A=status, carry=timeout
        ld a,$32                ; CMD_FILE_OPEN
        jr ch_oc
ch_create:                      ; HL=nome -> A=status (apaga se existe)
        ld a,$34                ; CMD_FILE_CREATE
ch_oc:
        push af
        call ch_set_name
        pop af
        jp ch_cmd_status
ch_close:                       ; A=1 atualiza tamanho, 0 nao
        push af
        ld a,$36                ; CMD_FILE_CLOSE
        out ($09),a
        pop af
        out ($08),a
        jp ch_wait_status
ch_get_size:                    ; HL=tamanho (carry se >64KiB/timeout)
        ld a,$0C                ; CMD_GET_FILE_SIZE
        out ($09),a
        ld a,$68
        out ($08),a
        ld hl,file_size
        ld b,4
ch_gs_lp:
        call ch_data_in
        ret c
        ld (hl),a
        inc hl
        djnz ch_gs_lp
        ld hl,(file_size+2)
        ld a,h
        or l
        jr nz,ch_gs_big
        ld hl,(file_size)
        or a
        ret
ch_gs_big:
        scf
        ret
; transferencia exata: DE=destino/origem, BC=bytes, carry=erro/EOF
ch_read:
        xor a
        jr ch_xfer
ch_write:
        ld a,1
ch_xfer:                        ; A=0 leitura, 1 escrita
        ld (xfer_dir),a
        ld a,b
        or c
        ret z
        ld a,(xfer_dir)
        add a,a
        add a,$3A               ; BYTE_READ $3A / BYTE_WRITE $3C
        out ($09),a
        ld a,c
        out ($08),a
        ld a,b
        out ($08),a
ch_x_wait:
        call ch_wait_status
        ret c
        cp $1D                  ; bloco de leitura
        jr z,ch_x_block
        cp $1E                  ; bloco de escrita
        jr z,ch_x_block
        cp $14
        jr nz,ch_x_err
        ld a,b
        or c
        ret z
ch_x_err:
        scf
        ret
ch_x_block:
        ld a,(xfer_dir)
        ld l,a
        add a,a
        add a,l
        add a,a
        add a,$27               ; RD_USB_DATA0 $27 / WR_REQ_DATA $2D
        out ($09),a
        call ch_data_in         ; comprimento do bloco
        ret c
        or a
        jr z,ch_x_go
        ld l,a
ch_x_byte:
        ld a,(xfer_dir)
        or a
        jr nz,ch_x_wr
        call ch_data_in
        ret c
        ld (de),a
        jr ch_x_next
ch_x_wr:
        ld a,(de)
        out ($08),a
ch_x_next:
        inc de
        dec bc
        dec l
        jr nz,ch_x_byte
ch_x_go:
        ld a,(xfer_dir)
        add a,a
        add a,$3B               ; BYTE_RD_GO $3B / BYTE_WR_GO $3D
        out ($09),a
        jr ch_x_wait
; ===== arquivos sequenciais PR#3 (arq 1) e PR#4 (arq 2) =====
; CH376 mantem um arquivo aberto por vez: o driver guarda estado
; por arquivo (modo, buffer, pushback, offset32, nome) e, na
; troca, grava/fecha o atual e reabre o outro com seek
; (CMD_BYTE_LOCATE) no offset guardado. Transparente p/ o BASIC:
; um arquivo lendo e outro gravando ao mesmo tempo (copia).
F_MODE   equ 0                  ; 0 nenhum, 1 escrita, 2 leitura
F_COUNT  equ 1                  ; bytes no buffer de escrita
F_PUSHF  equ 2
F_PUSHC  equ 3
F_EOF    equ 4
F_OFF    equ 5                  ; offset32 (4 B)
F_NAME   equ 9                  ; nome 8.3 (13 B)
F_BUF    equ 22                 ; buffer de escrita (16 B)
FILE_SZ  equ 38

slot_ix:                        ; A=1/2 -> IX=arquivo; preserva BC/HL
        ld ix,file1
        dec a
        ret z
        ld ix,file2
        ret
active_slot:                    ; A=slot do PR# ativo (3->1, 4->2)
        ld a,(PRDEST)
        sub 2
        ret
sdstate_update:                 ; SDSTATE = modos + bit4 PRINT
        push bc
        ld a,(file1+F_MODE)
        ld b,a
        ld a,(file2+F_MODE)
        add a,a
        add a,a
        or b
        ld b,a
        ld a,(SDSTATE)
        and $10
        or b
        ld (SDSTATE),a
        pop bc
        ret
set_count_bc:                   ; SDCOUNT = BC (bytes lidos)
        ld a,c
        ld (SDCOUNT),a
        ld a,b
        ld (SDCOUNTH),a
        ret
offset_add_bc:                  ; IX offset32 += BC
        push hl
        push de
        ld e,(ix+F_OFF)
        ld d,(ix+F_OFF+1)
        ex de,hl
        add hl,bc
        ex de,hl
        ld (ix+F_OFF),e
        ld (ix+F_OFF+1),d
        jr nc,off_done
        inc (ix+F_OFF+2)
        jr nz,off_done
        inc (ix+F_OFF+3)
off_done:
        pop de
        pop hl
        ret
seq_flush:                      ; IX=arquivo atual no CH376
        ld a,(ix+F_MODE)
        dec a
        ret nz                  ; so escrita
        ld a,(ix+F_COUNT)
        or a
        ret z
        ld c,a
        ld b,0
        push bc
        push ix
        pop hl
        ld de,F_BUF
        add hl,de
        ex de,hl                ; DE=buffer
        call ch_write
        pop bc
        ret c
        call offset_add_bc
        xor a
        ld (ix+F_COUNT),a
        ret
seq_close_current:              ; fecha o arquivo aberto no CH376
        ld a,(cur_file)
        or a
        ret z
        call slot_ix
        call seq_flush
        jr c,scc_err
        ld a,(ix+F_MODE)
        dec a
        ld a,0
        jr nz,scc_close
        inc a                   ; escrita: atualiza tamanho
scc_close:
        call ch_close
        jr c,scc_err
        cp $14
        jr nz,scc_err
        xor a
        ld (cur_file),a
        ret
scc_err:
        xor a
        ld (cur_file),a
        scf
        ret
ch_seek_ix:                     ; BYTE_LOCATE no offset do IX
        ld a,(ix+F_OFF)
        or (ix+F_OFF+1)
        or (ix+F_OFF+2)
        or (ix+F_OFF+3)
        ret z
        ld a,$39
        out ($09),a
        ld a,(ix+F_OFF)
        out ($08),a
        ld a,(ix+F_OFF+1)
        out ($08),a
        ld a,(ix+F_OFF+2)
        out ($08),a
        ld a,(ix+F_OFF+3)
        out ($08),a
        call ch_wait_status
        ret c
        push af
        call ch_discard         ; LBA/EOF: descarta
        pop af
        cp $14
        ret z
        scf
        ret
seq_switch:                     ; A=slot -> IX, CH376 nele; carry=erro
        ld (seq_slot),a
        ld a,(cur_file)
        ld b,a
        ld a,(seq_slot)
        cp b
        jr nz,ss_go
        call slot_ix
        or a
        ret
ss_go:
        call seq_close_current
        ret c
        ld a,(seq_slot)
        call slot_ix
        ld a,(ix+F_MODE)
        or a
        ret z                   ; slot vazio: nada aberto no CH376
        call ch_init
        ret c
        call nav_cwd
        ret c
        push ix
        pop hl
        ld de,F_NAME
        add hl,de
        call ch_open
        ret c
        cp $14
        jr nz,ss_err
        ld a,(seq_slot)
        call slot_ix
        call ch_seek_ix
        ret c
        ld a,(seq_slot)
        ld (cur_file),a
        call slot_ix
        or a
        ret
ss_err:
        scf
        ret
seq_clear_slot:                 ; IX: zera modo/buffer/push/eof
        xor a
        ld (ix+F_MODE),a
        ld (ix+F_COUNT),a
        ld (ix+F_PUSHF),a
        ld (ix+F_EOF),a
        jp sdstate_update
seq_close_slot:                 ; A=slot; carry=erro ao fechar
        ld (seq_slot),a
        call slot_ix
        ld a,(ix+F_MODE)
        or a
        ret z
        ld a,(cur_file)
        ld b,a
        ld a,(seq_slot)
        cp b
        jr nz,scs_clear         ; nao e o atual: ja fechado na troca
        call seq_close_current
        push af
        ld a,(seq_slot)
        call slot_ix
        call seq_clear_slot
        pop af
        ret
scs_clear:
        ld a,(seq_slot)
        call slot_ix
        call seq_clear_slot
        or a
        ret
seq_close:                      ; fecha os dois; carry=erro
        ld a,1
        call seq_close_slot
        push af
        ld a,2
        call seq_close_slot
        pop bc                  ; B=flags do primeiro
        ret c
        ld a,b
        rla                     ; carry do primeiro
        ret
; entrada p/ warm/DEBUG: fecha os dois sem erro fatal
drv_pr_close:
        push hl
        push bc
        push de
        call seq_close
        pop de
        pop bc
        pop hl
        ret
; saida de caractere p/ arquivo (PRINT/LIST PR#3/PR#4): C=char.
; cmd_print/cmd_listfile ja trocaram o CH376 p/ o slot ativo.
; PR#5: serial byte a byte (mailbox func 5, timeout ~1 s/byte:
; byte descartado, PEEK(240)=0/PEEK(241)=7, BASIC continua).
drv_char:
        ld a,(PRDEST)
        cp 5
        jr z,drv_char_serial
        push af
        push bc
        push de
        push hl
        call active_slot
        call slot_ix
        ld a,(ix+F_COUNT)
        ld e,a
        ld d,0
        push ix
        pop hl
        push bc                 ; C=caractere
        ld bc,F_BUF
        add hl,bc
        add hl,de
        pop bc
        ld (hl),c
        inc a
        ld (ix+F_COUNT),a
        cp IOBUF_SZ
        jr z,drv_char_flush
        ld a,c
        cp 10                   ; flush por linha (LF)
        jr nz,drv_char_done
drv_char_flush:
        call seq_flush
        jr c,drv_char_err
drv_char_done:
        pop hl
        pop de
        pop bc
        pop af
        ret
drv_char_err:
        call active_slot
        call seq_close_slot
        jp err_fi               ; codigo 7, BASIC continua
drv_char_serial:                ; C=char, A de entrada preservado
        push af
        push bc
        push de
        push hl
        ld a,c
        ld (IOARG),a
        ld a,5                  ; mailbox func 5: uart put
        ld (IOFUNC),a
        call gate_b1
        defw $C000              ; io_entry banco 1 (preserva BC/DE/HL)
        or a
        jr z,drv_char_ser_done  ; A=res: 0 saiu, 1 timeout
        ld a,7
        ld (SDERR),a            ; timeout de envio: codigo 7
        xor a
        ld (SDRES),a
drv_char_ser_done:
        pop hl
        pop de
        pop bc
        pop af
        ret

; ===== parse de nome entre aspas -> NAMEBUF "NOME.EXT",0 =====
; HL na aspa inicial (parse_name) ou no nome (parse_name_at, p/
; "/NOME" de diretorio); sai HL apos a aspa final e espacos.
; Sem barra: relativo ao diretorio atual. Invalido: ?SN.
parse_name:
        inc hl
parse_name_at:
        ld de,NAMEBUF
        ld bc,0                 ; B=chars nome, C=chars extensao
        xor a
        ld (pn_dot),a
pn_lp:
        ld a,(hl)
        cp '"'
        jr z,pn_done
        or a
        jp z,err_sn
        cp ':'
        jp z,err_sn
        cp 'a'
        jr c,pn_upper
        cp 'z'+1
        jr nc,pn_upper
        sub 32
pn_upper:
        cp '.'
        jr z,pn_dot_ch
        call pn_alnum
        jp c,err_sn
        push af
        ld a,(pn_dot)
        or a
        jr nz,pn_ext_ch
        ld a,b
        cp 8
        jp nc,err_sn
        inc b
        jr pn_store
pn_ext_ch:
        ld a,c
        cp 3
        jp nc,err_sn
        inc c
pn_store:
        pop af
pn_store2:
        ld (de),a
        inc de
        inc hl
        jr pn_lp
pn_dot_ch:
        ld a,(pn_dot)
        or a
        jp nz,err_sn
        ld a,b
        or a
        jp z,err_sn
        ld a,1
        ld (pn_dot),a
        ld a,'.'
        jr pn_store2
pn_done:
        ld a,b
        or a
        jp z,err_sn
        ld a,(pn_dot)
        or a
        jr z,pn_term
        ld a,c
        or a
        jp z,err_sn
pn_term:
        xor a
        ld (de),a
        inc hl                  ; pula aspa final
        jp skip_sp
pn_alnum:                       ; A=char; carry=invalido
        cp '0'
        jr c,pn_sym
        cp '9'+1
        jr c,pn_valid
        cp 'A'
        jr c,pn_sym
        cp 'Z'+1
        jr nc,pn_sym
pn_valid:
        or a
        ret
pn_sym:
        cp '_'
        jr z,pn_valid
        cp '-'
        jr z,pn_valid
        cp '$'
        jr z,pn_valid
        scf
        ret
check_term:                     ; HL tem de estar em ':' ou 0
        ld a,(hl)
        or a
        ret z
        cp ':'
        ret z
        jp err_sn
parse_name_term:
        call parse_name
        jr check_term
skip_sp:                        ; HL pula espacos, A=char
        ld a,(hl)
        cp ' '
        ret nz
        inc hl
        jr skip_sp
; helpers de operacao SD (erro -> ?FI)
sd_close_init:                  ; outra operacao SD fecha o sequencial
        call seq_close
        jp c,err_fi
        call ch_init
        jr c,err_no_card
        call nav_cwd
        jr c,err_dir
        ret
err_no_card:
        ld a,1                  ; sem cartao/chip
        jp err_code
err_dir:
        ld a,8                  ; diretorio invalido
        jp err_code
err_notfound:
        ld a,2                  ; nao encontrado
        jp err_code
; mount (raiz) + entra nivel a nivel no diretorio atual (cwd_path
; "/A/B", 0=raiz). Falha: cwd volta p/ a raiz e carry.
ch_init_nav:
        call ch_init
        ret c
nav_cwd:
        ld hl,cwd_path
        ld a,(hl)
        or a
        ret z
nav_lp:
        inc hl                  ; pula '/'
        ld de,IOBUF             ; componente -> IOBUF (NAMEBUF livre)
nav_copy:
        ld a,(hl)
        cp '/'
        jr z,nav_comp
        or a
        jr z,nav_comp
        ld (de),a
        inc de
        inc hl
        jr nav_copy
nav_comp:
        push hl
        xor a
        ld (de),a
        ld hl,IOBUF
        call ch_open            ; FILE_OPEN em diretorio: $41
        pop hl
        jr c,nav_err
        cp $41
        jr nz,nav_err
        ld a,(hl)
        or a
        ret z
        jr nav_lp
nav_err:
        xor a
        ld (cwd_path),a
        scf
        ret
sd_create:                      ; suspende, init, cria/trunca NAMEBUF
        call sd_close_init
        ld hl,NAMEBUF
        call ch_create
        jr sd_chk
sd_open:                        ; suspende, init, abre NAMEBUF
        call sd_close_init
        ld hl,NAMEBUF
        call ch_open
sd_chk:
        jp c,err_fi
        cp $14
        ret z
        cp $42
        jr z,err_notfound
        jp err_fi
write_block:                    ; hdr_start/end + DE dados BC bytes;
        push de                 ; fecha ao fim
        push bc
        ld de,hdr_start
        ld bc,4
        call ch_write
        jp c,err_fi
        pop bc
        pop de
        call ch_write
        jp c,err_fi
        ld a,1
        call ch_close
        jp c,err_fi
        cp $14
        jp nz,err_fi
        ret
read_hdr:                       ; tamanho+cabecalho, BC=len=load_len
        call ch_get_size
        jp c,err_fi
        ld de,hdr_start
        ld bc,4
        call ch_read
        jp c,err_fi
        call hdr_len
        jr c,err_invalid
        ld (load_len),bc
        ld hl,(file_size)       ; tamanho == len+4?
        ld de,4
        or a
        sbc hl,de
        or a
        sbc hl,bc
        jr nz,err_invalid
        ld bc,(load_len)
        ret
err_invalid:
        ld a,6                  ; arquivo invalido/tamanho
        jp err_code

; ===== SAVE/LOAD de programa (sem PR#3) =====
; Nome de expressao chega avaliado/validado pelo bootstrap em
; NAMEBUF + EXPRKIND (0 arquivo, 1 /diretorio, 2 ..); os corpos
; *_body/*_parsed sao compartilhados com o caminho literal.
EXPRKIND equ $00EF
cmd_expr_save:                  ; SAVE expressao, HL=fim da linha
        ld a,1
        jr cmd_expr
cmd_expr_load:                  ; LOAD expressao
        ld a,2
cmd_expr:
        ld (seq_newmode),a
        ld a,(EXPRKIND)
        or a
        jr nz,seq_expr_dir      ; /diretorio ou ..: sem PR# tambem
        ld a,(PRDEST)
        cp 3
        jr nc,seq_expr_file     ; PR#3/PR#4: arquivo sequencial
        ld a,(seq_newmode)
        dec a
        jr z,cmd_save_body      ; programa no diretorio atual
        jr cmd_load_body
seq_expr_dir:
        ld a,(EXPRKIND)
        dec a
        jp z,seq_dir_parsed
        jp seq_dotdot_parsed
seq_expr_file:
        call active_slot
        ld (seq_slot),a
        jp seq_open_file
cmd_save:
        call parse_name_term
cmd_save_body:                  ; NAMEBUF pronto, HL=retorno
        push hl
        call sd_create
        ld hl,(TXTTAB)
        ld (hdr_start),hl
        ex de,hl
        ld hl,(VARTAB)
        ld (hdr_end),hl
        or a
        sbc hl,de
        ld b,h
        ld c,l
        call write_block        ; DE=TXTTAB, BC=len
        pop hl
        ret
cmd_load:
        call parse_name_term
cmd_load_body:                  ; NAMEBUF pronto, HL=retorno
        push hl
        call sd_open            ; abre ANTES de apagar o programa
        call read_hdr           ; BC=len, valida tamanho/cabecalho
        ld hl,(TXTTAB)          ; destino+len <= MEMSIZ-256?
        add hl,bc
        ld de,256
        add hl,de
        jp c,err_fi
        ex de,hl
        ld hl,(MEMSIZ)
        or a
        sbc hl,de
        jp c,err_fi
        ld de,(TXTTAB)
        ld bc,(load_len)
        call ch_read
        jp c,err_fi
        ld bc,(load_len)
        call set_count_bc
        xor a
        call ch_close
        ld hl,(TXTTAB)
        ld bc,(load_len)
        add hl,bc
        ld (VARTAB),hl
        pop hl                  ; texto (descartado, como no LOAD fita)
        call cb_E0C7              ; PRINT_CRLF
        ld hl,$D7EA             ; "OK"
        call cb_E734              ; PRINT_STR_ROM
        jp cb_D967                ; RENUMBER_LINKS (limpa vars, relinka)
hdr_len:                        ; BC=hdr_end-hdr_start, carry se <=0
        ld hl,(hdr_end)
        ld de,(hdr_start)
        or a
        sbc hl,de
        jr c,hdr_len_err
        ld a,h
        or l
        jr z,hdr_len_err
        ld b,h
        ld c,l
        or a
        ret
hdr_len_err:
        scf
        ret
; ===== TLOAD "JOGO.BIN" =====
cmd_tload:
        call parse_name_term
        call seq_close          ; jogo assume a maquina: fecha o arquivo
        call sd_open
        call read_hdr           ; BC=len
        ld hl,(hdr_start)
        ld de,$0100
        or a
        sbc hl,de
        jp nz,err_fi            ; cabecalho tem de ser de bloco $0100
        ld hl,$BF00             ; bloco $0100 nao invade a ROM
        or a
        sbc hl,bc
        jp c,err_fi
        di                      ; bloco em $0100 sobrescreve a
                                ; RAM de sistema (JOBM incluso):
                                ; IRQ no meio saltaria p/ lixo.
                                ; EI volta antes do jp (hl) final
        ld de,$0100
        call ch_read
        jp c,err_fi
        ld bc,(load_len)
        call set_count_bc
        xor a
        call ch_close
        ld a,1                  ; modo de jogo, como cas_tload_go
        out ($80),a
        ld ($00F5),a
        ld a,$C9
        ld (JOBM),a
        xor a
        ld (SCREEN_END_LO),a
        ld (MODE_FLAG),a
        ld (KEY0),a
        ld hl,tload_tramp_template
        ld de,$00D2             ; trampolim RAM: di/xor/CURBANK/
        ld bc,11                ; out/EI/JP $0200 (banco 0 p/ o
        ldir                    ; jogo e p/ um eventual JP $D88D)
        ld sp,$0200
        jp $00D2
tload_tramp_template:
        defb $F3,$AF,$32,$3B,$00,$D3,$0A,$FB,$C3,$00,$02

; ===== SAVE*/LOAD* matriz "ARQ.BIN" / expressao =====
; HL em '*'; sintaxe SAVE* AB,"ARQ.BIN" / SAVE* AB,A$ (nome ja
; avaliado em NAMEBUF pelo bootstrap, star_expr=1)
star_expr equ $00CD             ; reuso VN_DOT do bootstrap
cmd_savestar:
        xor a
        ld (star_expr),a
        ld a,1
        jr star_common
cmd_loadstar:
        xor a
        ld (star_expr),a
        ld a,$FF
        jr star_common
cmd_savestar_expr:
        ld a,1
        ld (star_expr),a
        jr star_common
cmd_loadstar_expr:
        ld a,1
        ld (star_expr),a
        ld a,$FF
star_common:
        ld (star_flag),a
        inc hl
        call cb_DDA0              ; CHRGET (como SAVE_STAR legado)
        ld a,(star_flag)
        ld (TEXT_PTR),a
        ld a,1
        ld ($03AC),a            ; modo matriz p/ FIND_VAR
        call cb_E484              ; FIND_VAR
        push hl                 ; texto apos a matriz
        ld ($03AC),a
        ld h,b                  ; calculo legado de dados da matriz
        ld l,c
        dec bc
        dec bc
        dec bc
        dec bc
        ex de,hl
        add hl,de
        ex de,hl
        ld c,(hl)
        ld b,0
        add hl,bc
        add hl,bc
        inc hl
        call cb_E2BF              ; CHECK_NUMERIC (?TI se string)
        ld (CAS_START),hl
        ex de,hl
        ld (CAS_END),hl
        pop hl                  ; texto: , "nome" ou , expressao
        call skip_sp
        cp ','
        jp nz,err_sn
        ld a,(star_expr)
        or a
        jr nz,star_expr_end     ; NAMEBUF pronto: HL=fim da linha
        inc hl
        call skip_sp
        cp '"'
        jp nz,err_sn
        call parse_name_term
        push hl
        jr star_body
star_expr_end:
star_end_lp:
        ld a,(hl)
        or a
        jr z,star_end_done
        inc hl
        jr star_end_lp
star_end_done:
        push hl
star_body:
        ld a,(star_flag)
        or a
        jp p,star_save
        call sd_open            ; LOAD*: valida antes de sobrescrever
        call read_hdr           ; BC=len do arquivo
        ld hl,(CAS_END)
        ld de,(CAS_START)
        or a
        sbc hl,de               ; len da matriz
        or a
        sbc hl,bc               ; == len do arquivo?
        jp nz,err_fi
        ld de,(CAS_START)
        ld bc,(load_len)
        call ch_read
        jp c,err_fi
        ld bc,(load_len)
        call set_count_bc
        xor a
        call ch_close
        jp c,err_fi
        cp $14
        jp nz,err_fi
        pop hl
        ret
star_save:
        call sd_create
        ld hl,(CAS_START)
        ld (hdr_start),hl
        ex de,hl
        ld hl,(CAS_END)
        ld (hdr_end),hl
        or a
        sbc hl,de
        ld b,h
        ld c,l
        call write_block
        pop hl
        ret

; ===== LIST "" / LIST "*" / LIST "*.BAS" / LIST "ABC*" =====
cmd_listdir:
        xor a
        ld (SDRES),a            ; SDRES = quantidade listada
        call parse_pattern
        call check_term
        call sd_close_init    ; listagem vai p/ a tela (1 arquivo)
        ld hl,NAMEBUF           ; mascara "/..." com '*' no fim
        call ch_set_name
        ld a,$32                ; FILE_OPEN inicia enumeracao
        call ch_cmd_status
        jp c,err_fi
list_lp:
        cp $42                  ; fim da enumeracao
        jr z,list_done
        cp $1D
        jp nz,err_fi
        ld a,$27
        out ($09),a
        call ch_data_in
        jp c,err_fi
        ld l,a                  ; comprimento do registro (32)
        ld de,IOBUF
list_rd:
        call ch_data_in
        jp c,err_fi
        ld (de),a
        inc de
        dec l
        jr nz,list_rd
        call list_entry
        call cb_DDC9              ; KEY_CHECK_EXEC (^C/^S por linha)
        ld a,$33                ; CMD_FILE_ENUM_GO
        call ch_cmd_status
        jp c,err_fi
        jr list_lp
list_done:
        ld a,(SDRES)
        ld c,a
        ld b,0
        call set_count_bc
        jp cb_D88D                ; MAIN_LOOP (como LIST numerico)
list_entry:                     ; registro FAT em IOBUF
        ld a,(IOBUF)
        cp '.'                  ; "." e ".." nao listam
        ret z
        ld a,(IOBUF+11)
        cp $0F                  ; entrada LFN
        ret z
        and $08                 ; volume
        ret nz
list_print:
        ld a,(SDRES)
        inc a
        ld (SDRES),a
        ld hl,IOBUF
        ld b,8
        call print_trim
        ld a,(IOBUF+8)
        cp ' '
        jr z,list_size
        ld a,'.'
        call cb_DC1C              ; CHAR_OUT
        ld hl,IOBUF+8
        ld b,3
        call print_trim
list_size:
        ld a,' '
        call cb_DC1C
        ld a,(IOBUF+11)
        and $10
        jr z,list_fsize
        ld hl,dir_str
        ld b,5
        call print_trim
        jr list_crlf
list_fsize:
        ld hl,(IOBUF+28)
        call cb_EE8B              ; PRINT_HL_DEC
list_crlf:
        jp cb_E0C7                ; PRINT_CRLF
print_trim:                     ; HL=texto, B=max; para no espaco/0
        ld a,(hl)
        cp ' '
        ret z
        or a
        ret z
        push hl
        push bc
        call cb_DC1C
        pop bc
        pop hl
        inc hl
        djnz print_trim
        ret
dir_str:
        defb "<DIR>",0
; LIST "" ou LIST "*": diretorio atual (outro padrao: ?SN)
parse_pattern:
        inc hl                  ; pula aspa inicial
        ld a,(hl)
        cp '"'
        jr z,pp_done
        cp '*'
        jp nz,err_sn
        inc hl
        ld a,(hl)
        cp '"'
        jp nz,err_sn
pp_done:
        inc hl
        call skip_sp
        push hl
        ld a,'*'
        ld (NAMEBUF),a
        xor a
        ld (NAMEBUF+1),a
        pop hl
        ret

; ===== PR#3/PR#4: SAVE/LOAD sequencial, PRINT/LIST, INPUT, EXIT =====
; SAVE "NOME" cria/trunca e deixa aberto p/ PRINT/LIST numerico
; no slot do PR# ativo (3=arquivo 1, 4=arquivo 2); LOAD "NOME"
; abre de leitura p/ INPUT. Abrir no slot fecha o anterior do
; mesmo slot; o outro slot continua aberto (reaberto com seek
; na proxima troca). EXIT fecha so o slot ativo.
cmd_seq_save:
        ld a,1
        jr seq_open
cmd_seq_load:
        ld a,2
seq_open:                       ; A=1 escrita, 2 leitura; HL na aspa
        ld (seq_newmode),a
        call active_slot
        ld (seq_slot),a
        inc hl
        ld a,(hl)
        cp '.'
        jr z,seq_dotdot
        cp '/'
        jp z,seq_dir
        dec hl
        call parse_name_term
seq_open_file:                  ; NAMEBUF pronto, seq_slot/newmode
        call pr5_no_save        ; PR#5: SAVE/LOAD nao operam
        push hl
        ld a,(seq_slot)
        call seq_close_slot     ; fecha o anterior do mesmo slot
        jp c,err_fi
        call seq_close_current  ; CH376 livre p/ o novo
        jp c,err_fi
        call ch_init
        jp c,err_no_card
        call nav_cwd
        jp c,err_dir
        ld a,(seq_newmode)
        dec a
        ld hl,NAMEBUF
        jr nz,seq_op_rd
        call ch_create          ; cria/trunca se existe
        jr seq_op_chk
seq_op_rd:
        call ch_open
seq_op_chk:
        jp c,err_fi
        cp $14
        jr z,seq_op_ok
        cp $42
        jp z,err_notfound
        jp err_fi
seq_op_ok:
        ld a,(seq_slot)
        ld (cur_file),a
        call slot_ix
        xor a
        ld b,FILE_SZ
        push ix
        pop hl
seq_op_zero:
        ld (hl),a
        inc hl
        djnz seq_op_zero
        ld a,(seq_newmode)
        ld (ix+F_MODE),a
        push ix
        pop de
        ld hl,F_NAME
        add hl,de
        ex de,hl
        ld hl,NAMEBUF
        ld bc,13
        ldir
        call sdstate_update
        pop hl
        ret
; LOAD "..": sobe ao pai (fecha os dois). Na raiz: codigo 8.
; SAVE "..": ?SN. Um nivel por vez; "/A/B" e ?SN (parse do nome).
seq_dotdot:
        ld a,(seq_newmode)
        dec a
        jp z,err_sn             ; SAVE ".."
        inc hl
        ld a,(hl)
        cp '.'
        jp nz,err_sn
        inc hl
        ld a,(hl)
        cp '"'
        jp nz,err_sn
        inc hl
        call skip_sp
        call check_term
seq_dotdot_parsed:              ; ".." avaliado, HL=retorno
        call pr5_no_save
        push hl
        ld a,(cwd_path)
        or a
        jp z,err_dir            ; ja na raiz
        call seq_close
        jp c,err_fi
        ld hl,cwd_path          ; trunca no ultimo '/'
seq_dd_end:
        ld a,(hl)
        or a
        jr z,seq_dd_back
        inc hl
        jr seq_dd_end
seq_dd_back:
        dec hl
        ld a,(hl)
        cp '/'
        jr nz,seq_dd_back
        ld (hl),0
        pop hl
        ret
; LOAD "/NOME": entra no subdiretorio NOME do atual (fecha os
; dois; inexistente ou arquivo: codigo, cwd inalterado).
; SAVE "/NOME": cria subdiretorio NOME no atual, sem entrar;
; se ja existir (arquivo ou diretorio): codigo 5.
seq_dir:
        inc hl                  ; pula '/'
        call parse_name_at      ; componente 8.3 -> NAMEBUF
        call check_term
seq_dir_parsed:                 ; NAMEBUF pronto, HL=retorno
        call pr5_no_save
        push hl
        call seq_close          ; trocar/criar diretorio fecha os dois
        jp c,err_fi
        call ch_init
        jp c,err_no_card
        call nav_cwd
        jp c,err_dir
        ld hl,NAMEBUF
        call ch_open
        jp c,err_fi
        ld b,a                  ; status
        ld a,(seq_newmode)
        dec a
        jr nz,seq_dir_load
        ld a,b
        cp $42
        jr nz,err_exists        ; SAVE: ja existe
        ld hl,NAMEBUF
        call ch_set_name
        ld a,$40                ; CMD_DIR_CREATE
        call ch_cmd_status
        jp c,err_fi
        cp $41
        jr z,seq_dir_created
        cp $14
        jp nz,err_fi
seq_dir_created:
        xor a
        call ch_close
        pop hl
        ret
err_exists:
        ld a,5                  ; ja existe
        jp err_code
seq_dir_load:
        ld a,b
        cp $42
        jp z,err_notfound
        cp $41
        jp nz,err_dir           ; nao e diretorio
        ld hl,cwd_path          ; cwd += "/" + NAMEBUF (max 34)
        ld b,0
seq_dl_end:
        ld a,(hl)
        or a
        jr z,seq_dl_app
        inc hl
        inc b
        jr seq_dl_end
seq_dl_app:
        ld a,b
        cp 22
        jp nc,err_dir           ; caminho longo demais: cwd inalterado
        ld (hl),'/'
        inc hl
        ld de,NAMEBUF
seq_dl_copy:
        ld a,(de)
        ld (hl),a
        or a
        jr z,seq_dl_done
        inc hl
        inc de
        jr seq_dl_copy
seq_dl_done:
        pop hl
        ret
pr5_no_save:                    ; PR#5: codigo 3, sem tocar SD/
        ld a,(PRDEST)           ; arquivos/programa; BASIC continua
        cp 5
        ret nz
        ld a,3
        jp err_code
cmd_exit:                       ; fecha so o arquivo do PR# ativo
        ld a,(PRDEST)
        cp 5
        jr nz,exit_file
        xor a                   ; PR#5: EXIT so volta p/ a tela,
        ld (PRDEST),a           ; sem fechar arquivo nenhum
        ld (SER_PUSHF),a
        ret                     ; SDRES=1/SDERR=0 do dispatch
exit_file:
        call active_slot
        ld (seq_slot),a
        call slot_ix
        ld a,(ix+F_MODE)
        or a
        jr nz,exit_have
        xor a                   ; sem arquivo: codigo 3, nao para
        ld (SDRES),a
        ld (PRDEST),a           ; EXIT volta p/ a tela
        ld a,3
        ld (SDERR),a
        ret
exit_have:
        push hl
        ld a,(seq_slot)
        call seq_close_slot
        pop hl
        push af
        xor a
        ld (PRDEST),a           ; EXIT volta p/ a tela (PR#0)
        pop af
        ret nc
        xor a
        ld (SDRES),a
        ld a,7
        ld (SDERR),a
        ret
cmd_print:                      ; PRINT PR#3/PR#4 arquivo, PR#5 serial
        ld a,(PRDEST)
        cp 5
        jr z,cmd_print_go       ; serial: sem slot nem CH376
        push hl
        call active_slot
        call seq_switch         ; CH376 no slot ativo
        pop hl
        jp c,err_fi
cmd_print_go:
        call set_print_bit
        ld a,(hl)
        or a                    ; Z se fim (PRINT sozinho = CRLF)
        call cb_E06D              ; CMD_PRINT (formatacao da tela)
        push hl
        call clear_print_bit
        pop hl
        ret
cmd_listfile:                   ; LIST numerico PR#3/PR#4/PR#5
        ld a,(PRDEST)
        cp 5
        jr z,cmd_list_go        ; serial: sem slot nem CH376
        push hl
        call active_slot
        call seq_switch
        pop hl
        jp c,err_fi
cmd_list_go:
        call set_print_bit
        call cb_DEFB              ; GET_LINENO via callback banco 0
        ld bc,$DC52             ; corpo CMD_LIST banco 0 (termina no
        push bc                 ; MAIN_LOOP, que limpa o bit PRINT)
        jp gate_tail            ; $FFD5 comum: banco 0, RET p/ DC52
set_print_bit:
        ld a,(SDSTATE)
        or $10
        ld (SDSTATE),a
        ret
clear_print_bit:
        ld a,(SDSTATE)
        and $EF
        ld (SDSTATE),a
        ret

; ===== TSAVE "NOME",endereco,tamanho =====
; Reconhecido por nome no despacho LET ('T'+token SAVE, sem token
; novo). Apos o SAVE o tokenizer copia o resto da linha cru, por
; isso as expressoes sao retokenizadas p/ $0200 antes de avaliar.
; Grava cabecalho inicio/fim + dados (compativel com TLOAD se o
; endereco for $0100). Ultimo comando da linha (como SAVE/LOAD).
cmd_tsave:                      ; HL na aspa
        call parse_name
        call skip_sp
        cp ','
        jp nz,err_sn
        push hl                 ; inicio dos argumentos crus
ts_scan:                        ; ':' ou fim; guarda o fim original
        ld a,(hl)
        or a
        jr z,ts_scan_done
        cp ':'
        jp z,err_sn             ; TSAVE encerra a linha
        inc hl
        jr ts_scan
ts_scan_done:
        ld (in_text),hl          ; retorno: 0 original (proxima linha)
        pop hl
        call cb_D9EE              ; TOKENIZE -> $0200
        ld hl,$0200
        call ts_arg             ; endereco (expressao)
        ld (hdr_start),de
        call ts_arg             ; tamanho (expressao)
        ld (load_len),de
        ld a,(hl)
        or a
        jp nz,err_sn            ; lixo apos o tamanho
        ld hl,(load_len)
        ld a,h
        or l
        jp z,err_pi             ; tamanho 0: ?PI
        ld de,(hdr_start)
        add hl,de               ; fim = endereco+tamanho
        jp c,err_pi
        ld (hdr_end),hl
        ld de,$C000
        or a
        sbc hl,de
        jp nc,err_pi            ; fim alem da RAM ($C000): ?PI
        call sd_create
        ld de,(hdr_start)
        ld bc,(load_len)
        call write_block
        ld hl,(in_text)
        ret
ts_arg:
        ld a,(hl)               ; SYNCHK ',' local
        cp ','
        jp nz,cb_D848             ; ?SN
        call cb_DDA0
        jp cb_DEE7                ; GET_INT_DE

; ===== INPUT com PR#3/PR#4/PR#5: campos do arquivo/serial =====
; Separadores virgula/CR/LF (linhas vazias ignoradas, campo vazio
; entre virgulas = 0/""); string entre aspas pode conter virgula.
; Prompt "texto"; vai p/ a tela, sem '?' (na serial nao ha eco
; nem prompt). Fim de arquivo ou campo invalido/longo (>79):
; variavel 0/"" e codigo 4, BASIC continua. Direto tambem
; funciona (o INPUT de teclado e so em programa, ?DI). Na
; serial (PR#5, seq_slot=3) cada byte espera ate 10 s
; (mailbox func 7): timeout vale como fim de arquivo.
cmd_input:                      ; HL apos o token INPUT
        ld a,(PRDEST)
        cp 5
        jr nz,in_file_setup
        ld a,3                  ; seq_slot=3 marca fonte serial
        ld (seq_slot),a
        jr in_have_file
in_file_setup:
        push hl
        call active_slot
        ld (seq_slot),a
        call slot_ix
        ld a,(ix+F_MODE)
        cp 2
        jr nz,in_no_file
        ld a,(seq_slot)
        call seq_switch         ; CH376 no slot ativo
        jr c,in_switch_err
        pop hl
        jr in_have_file
in_switch_err:
        pop hl
        jp err_fi
in_no_file:
        pop hl
        ld a,3                  ; sem arquivo de leitura: 0/"" codigo 3
        ld (SDERR),a
        xor a
        ld (SDRES),a
        ld (SDCOUNT),a
        ld (SDCOUNTH),a
in_have_file:
        ld a,(hl)
        cp '"'
        jr nz,in_vars
        inc hl                  ; prompt p/ a tela
in_prompt:
        ld a,(hl)
        or a
        jp z,err_sn
        cp '"'
        jr z,in_prompt_done
        push hl
        call cb_DC1C              ; CHAR_OUT (tela: bit2=0)
        pop hl
        inc hl
        jr in_prompt
in_prompt_done:
        inc hl
        call skip_sp
        cp ';'
        jp nz,err_sn
        inc hl
in_vars:
        call skip_sp
in_var:
        xor a
        call cb_E484              ; FIND_VAR: DE=valor, HL=texto
        ld (in_varaddr),de
        ld (in_text),hl
        ld a,(STRING_FLAG)
        ld (in_isstr),a
        or a
        jr z,in_field_go        ; numerico: campo comum
        call in_qty_check       ; INPUT A$,n: quantidade apos virgula?
        jp c,in_qty_go
in_field_go:
        call in_field           ; campo -> IOBUF, carry=EOF/erro
        jr nc,in_field_ok
        xor a                   ; EOF/erro: variavel = 0/"" e continua
        ld (SDRES),a
        ld (IOBUF),a
        ld (in_len),a
        ld a,(SDERR)
        or a
        jr nz,in_field_ok       ; mantem codigo 3 (sem arquivo)
        ld a,4
        ld (SDERR),a
in_field_ok:
        ld a,(in_isstr)
        or a
        jr nz,in_assign_str
        ; numerico: mesmo parser/atribuicao do INPUT de teclado
        ld a,(in_len)
        or a
        jr nz,in_num_parse
        ld hl,$03BF             ; campo vazio = 0 (FAC zerado)
        ld b,4
in_num_zero:
        ld (hl),0
        inc hl
        djnz in_num_zero
        jr in_num_store
in_num_parse:
        ld a,(IOBUF)            ; primeiro char tem de ser numerico
        cp '-'
        jr z,in_num_go
        cp '+'
        jr z,in_num_go
        cp '.'
        jr z,in_num_go
        cp '0'
        jr c,in_num_bad
        cp '9'+1
        jr nc,in_num_bad
in_num_go:
        ld hl,IOBUF-1
        call cb_DDA0              ; CHRGET
        call cb_00B5              ; V23: parse numerico -> FAC
in_num_tail:                    ; so espacos apos o numero
        ld a,(hl)
        or a
        jr z,in_num_store
        cp ' '
        jr nz,in_num_bad        ; lixo no campo: 0 + codigo 4
        inc hl
        jr in_num_tail
in_num_bad:
        xor a
        ld (SDRES),a
        ld a,4
        ld (SDERR),a
        jr in_num_zero
in_num_store:
        ld a,($038C)            ; TYPE: 3/4 = inteiro AB%/AB!
        cp 3
        jr c,in_num_v3
        ld hl,$03BF             ; FAC ja inteiro: copia 4 bytes
        ld de,(in_varaddr)
        ld bc,4
        ldir
        jp in_next
in_num_v3:
        ld hl,(in_varaddr)
        call cb_0079              ; V3: FAC -> variavel float
        jp in_next
in_assign_str:
        ld hl,IOBUF             ; copia p/ buffer BASIC ($0200): o
        ld de,$0280             ; atribuidor so copia p/ o heap se o
        ld a,(in_len)           ; descritor apontar abaixo do TXTTAB
        ld c,a
        ld b,0
        inc bc
        ldir
        ld a,(in_len)           ; descritor manual: comprimento exato
        ld de,$0280             ; (binario com zero nao trunca)
        call cb_E6E9              ; STR_DESC_B: descritor em $03A2
        ld de,$03A2
        ld hl,($0394)
        ld ($03BF),hl           ; FAC = descritor temporario
        ld a,1
        ld ($0390),a            ; STRING_FLAG
        call cb_ED2E
        call cb_DC0B              ; CMP_HL_DE
        ld ($0394),hl
        ld ix,(in_text)         ; salvos: template cobre $00DF-$00EA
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
in_assign_go:
        push ix                 ; texto (L_DFF2 devolve em HL)
        push iy
        pop hl                  ; in_varaddr salvo em IY
        di                      ; trampolim RAM $00D2 -> $DFF2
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
        defb $F3,$F5,$AF,$32,$3B,$00,$D3,$0A,$F1,$FB,$C3,$F2,$DF
in_next_qty:                    ; volta da atribuicao de string
        pop hl                  ; in_text salvo na pilha
        ld (in_text),hl
in_next:
        ld hl,(in_text)
        call skip_sp
        cp ','
        jr nz,in_next_end
        inc hl
        jp in_vars
in_next_end:
        or a
        ret z
        cp ':'
        ret z
        jp err_sn
; INPUT A$,n: apos a variavel string, virgula + numero/expressao
; le n bytes crus p/ A$. INPUT A$,B continua duas variaveis:
; nome sozinho apos a virgula e a proxima variavel; expressao
; com variavel usa parenteses ou operador (INPUT A$,(N*2)).
; in_qty_check: carry=quantidade (HL apos a virgula).
in_qty_check:
        ld hl,(in_text)
        call skip_sp
        cp ','
        jr nz,in_qc_no
        inc hl
        call skip_sp
        cp '0'
        jr c,in_qc_expr
        cp '9'+1
        jr c,in_qc_yes          ; digito: quantidade
in_qc_expr:
        cp '('
        jr z,in_qc_yes
        cp $BF                  ; token '-'
        jr z,in_qc_yes
        cp $BE                  ; token '+'
        jr z,in_qc_yes
        cp '.'
        jr z,in_qc_yes
        ; letra: nome sozinho = proxima variavel; senao expressao
        cp 'A'
        jr c,in_qc_no
        cp 'Z'+1
        jr nc,in_qc_no
in_qc_name:
        inc hl
        ld a,(hl)
        cp 'A'
        jr c,in_qc_suf
        cp 'Z'+1
        jr c,in_qc_name
        cp '0'
        jr c,in_qc_suf
        cp '9'+1
        jr c,in_qc_name
in_qc_suf:
        cp '$'
        jr z,in_qc_suf2
        cp '%'
        jr z,in_qc_suf2
        cp '!'
        jr nz,in_qc_after
in_qc_suf2:
        inc hl
in_qc_after:
        call skip_sp
        or a
        jr z,in_qc_no           ; fim: era a proxima variavel
        cp ':'
        jr z,in_qc_no
        cp ','
        jr z,in_qc_no
        ; operador apos o nome: expressao de quantidade
        ld hl,(in_text)
        call skip_sp
        inc hl                  ; pula a virgula
        call skip_sp
in_qc_yes:
        ld (in_text),hl         ; HL na expressao
        scf
        ret
in_qc_no:
        or a
        ret
in_qty_go:                      ; HL na expressao da quantidade
        ld a,(hl)
        cp $BF                  ; token '-'
        jr z,in_qty_neg
        cp $BE                  ; token '+'
        jr nz,in_qty_eval
        inc hl
in_qty_eval:
        call cb_E2BC              ; EVAL_NUMERIC (expressao)
        call cb_DEF0              ; FAC->DE com sinal (negativo=erro 6)
        jr in_qty_have
in_qty_neg:
        inc hl
        call cb_E2BC
        call cb_DEF0
        ld a,d                  ; DE = -DE
        cpl
        ld d,a
        ld a,e
        cpl
        ld e,a
        inc de
in_qty_have:
        ld (in_text),hl
        ld (in_want),de
        ld a,d
        or a
        jp m,in_qty_bad         ; negativo: codigo 6, A$=""
        ld hl,255
        or a
        sbc hl,de
        jr nc,in_qty_n          ; DE <= 255
        ld de,255               ; teto da string; resto fica no arq.
in_qty_n:
        ld a,e
        ld (in_len),a           ; pedido (<=255)
        ld hl,IOBUF
        ld b,0                  ; lidos
in_qty_lp:
        ld a,(in_len)
        cp b
        jr z,in_qty_done
        push bc
        push hl
        call in_readch
        pop hl
        pop bc
        jr c,in_qty_eof
        ld (hl),a
        inc hl
        inc b
        jr in_qty_lp
in_qty_eof:
        ld a,4                  ; EOF: string com o que veio
        ld (SDERR),a
        ld a,b
        or a
        jr nz,in_qty_done
        xor a                   ; nada lido: SDRES=0
        ld (SDRES),a
in_qty_done:
        ld a,b
        ld (in_len),a
        ld c,a
        ld b,0
        call set_count_bc       ; PEEK(242/243) = bytes lidos
        jp in_assign_str
in_qty_bad:
        xor a
        ld (SDRES),a
        ld (SDCOUNT),a
        ld (SDCOUNTH),a
        ld (in_len),a
        ld a,6
        ld (SDERR),a
        jp in_assign_str
; le um campo p/ IOBUF (NUL no fim, in_len); carry=EOF/erro
; HL=destino, B=comprimento (in_readch preserva HL/BC)
in_field:
        ld hl,IOBUF
        ld b,0
in_f_skip:                      ; ignora CR/LF/espaco/tab iniciais
        call in_readch
        ret c                   ; EOF antes do campo: ?FI
        cp 13
        jr z,in_f_skip
        cp 10
        jr z,in_f_skip
        cp ' '
        jr z,in_f_skip
        cp 9
        jr z,in_f_skip
        cp ','
        jr z,in_f_done          ; campo vazio
        cp '"'
        jr z,in_f_quoted
        jr in_f_store1
in_f_plain:
        call in_readch
        jr c,in_f_done          ; EOF termina o campo
        cp ','
        jr z,in_f_done
        cp 13
        jr z,in_f_push
        cp 10
        jr z,in_f_push
in_f_store1:
        call in_f_store
        jr c,in_f_err           ; campo longo demais: ?FI
        jr in_f_plain
in_f_push:                      ; CR/LF fica p/ o proximo campo pular
        push af
        ld a,(seq_slot)
        cp 3
        jr nz,in_f_push_file
        pop af                  ; serial: pushback proprio, sem
        ld (SER_PUSHC),a        ; tocar o dos arquivos PR#3/PR#4
        ld a,1
        ld (SER_PUSHF),a
        jr in_f_done
in_f_push_file:
        ld a,(seq_slot)
        call slot_ix
        pop af
        ld (ix+F_PUSHC),a
        ld a,1
        ld (ix+F_PUSHF),a
        jr in_f_done
in_f_quoted:
        call in_readch
        ret c                   ; EOF sem fechar aspas: ?FI
        cp '"'
        jr z,in_f_afterq
        call in_f_store
        jr c,in_f_err
        jr in_f_quoted
in_f_store:                     ; A=char, HL/B destino; carry=cheio
        ld c,a
        ld a,b
        cp 79
        jr z,in_f_full
        ld a,c
        ld (hl),a
        inc hl
        inc b
        or a
        ret
in_f_full:
        scf
        ret
in_f_afterq:                    ; apos a aspa: separador ou EOF
        call in_readch
        jr c,in_f_done
        cp ','
        jr z,in_f_done
        cp 13
        jr z,in_f_push
        cp 10
        jr z,in_f_push
        cp ' '
        jr z,in_f_afterq
        cp 9
        jr z,in_f_afterq
in_f_err:
        scf                     ; lixo apos a aspa/campo longo: ?FI
        ret
in_f_done:
        ld (hl),0
        ld a,b
        ld (in_len),a
        ld c,a
        push bc
        ld b,0
        call set_count_bc       ; bytes do campo lido
        pop bc
        or a
        ret
in_readch:                      ; A=char da fonte; carry=EOF/erro
        push bc
        push hl
        ld a,(seq_slot)
        cp 3
        jr z,in_rc_serial       ; PR#5: fonte serial
        ld a,(seq_slot)
        call slot_ix
        ld a,(ix+F_MODE)
        cp 2
        jr nz,in_rc_eof         ; sem arquivo de leitura
        ld a,(ix+F_PUSHF)
        or a
        jr z,in_rc_file
        xor a
        ld (ix+F_PUSHF),a
        ld a,(ix+F_PUSHC)
        jr in_rc_ok
in_rc_file:
        ld a,(ix+F_EOF)
        or a
        jr nz,in_rc_eof
        ld de,in_tmp
        ld bc,1
        call ch_read
        jr c,in_rc_seteof
        ld a,(seq_slot)
        call slot_ix
        ld bc,1
        call offset_add_bc
        ld a,(in_tmp)
in_rc_ok:
        pop hl
        pop bc
        or a
        ret
in_rc_seteof:
        ld a,(seq_slot)
        call slot_ix
        ld a,1
        ld (ix+F_EOF),a
in_rc_eof:
        pop hl
        pop bc
        scf
        ret
in_rc_serial:                   ; byte da serial (pushback ou UART)
        ld a,(SER_PUSHF)
        or a
        jr z,in_rc_uart
        xor a
        ld (SER_PUSHF),a
        ld a,(SER_PUSHC)
        jr in_rc_ok
in_rc_uart:
        ld a,100                ; espera ate 10 s por byte
        ld (IOARG),a
        ld a,7                  ; mailbox func 7: uart get espera
        ld (IOFUNC),a
        call gate_b1
        defw $C000              ; io_entry banco 1 (preserva BC/DE/HL)
        cp 2
        jr nc,in_rc_byte        ; res 2: erro de linha, byte vale
        or a
        jr z,in_rc_byte         ; res 0: byte limpo
        jr in_rc_eof            ; res 1: timeout = fim de arquivo
in_rc_byte:
        ld a,(IOVAL)
        jr in_rc_ok


; ===== estado em RAM de sistema (sem baixar o himem) =====
; file2 $0040-$0065, file_size $0066, in_tmp $006A (pagina zero livre)
; NAMEBUF $01A5, cwd_path $01B2, file1 $01D5 (area livre $019B-$01FC)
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
file1      equ $01D5
file2      equ $0040
drv_end:

; ===== stubs de callback p/ a ROM principal (banco 0) =====
cb_0079:
        call gate_b0
        defw $0079
        ret
cb_00B5:
        call gate_b0
        defw $00B5
        ret
cb_D848:
        call gate_b0
        defw $D848
        ret
cb_D856:
        call gate_b0
        defw $D856
        ret
cb_D88D:
        call gate_b0
        defw $D88D
        ret
cb_D967:
        call gate_b0
        defw $D967
        ret
cb_D9EE:
        call gate_b0
        defw $D9EE
        ret
cb_DC0B:
        call gate_b0
        defw $DC0B
        ret
cb_DC1C:
        call gate_b0
        defw $DC1C
        ret
cb_DDA0:
        call gate_b0
        defw $DDA0
        ret
cb_DDC9:
        call gate_b0
        defw $DDC9
        ret
cb_DEE7:
        call gate_b0
        defw $DEE7
        ret
cb_DEF0:
        call gate_b0
        defw $DEF0
        ret
cb_DEFB:
        call gate_b0
        defw $DEFB
        ret
cb_E06D:
        call gate_b0
        defw $E06D
        ret
cb_E0C7:
        call gate_b0
        defw $E0C7
        ret
cb_E2BC:
        call gate_b0
        defw $E2BC
        ret
cb_E2BF:
        call gate_b0
        defw $E2BF
        ret
cb_E484:
        call gate_b0
        defw $E484
        ret
cb_E6E9:
        call gate_b0
        defw $E6E9
        ret
cb_E734:
        call gate_b0
        defw $E734
        ret
cb_ED2E:
        call gate_b0
        defw $ED2E
        ret
cb_EE8B:
        call gate_b0
        defw $EE8B
        ret
