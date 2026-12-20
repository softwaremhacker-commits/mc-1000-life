; Ponto colorido no modo GR6
; Preparado por Marcelo Coelho Silva
;
; Objetivo: Acender um pixel do modo gráfico GR6 (128×192, 4 cores) escrevendo direto na VRAM: 2 bits por pixel, 32 bytes por linha.
; Interface: Entrada: x em 12032 (0 a 127), y em 12033 (0 a 191), cor em 12034 (0 a 3). Pressupõe GR6 já ativado pelo BASIC. Trabalho em 12042.
; Destroi: AF, BC, DE, HL
; Caixa postal em $2F00 (12032); chamada com CALL 12288 a partir do BASIC.

        ORG $3000
LD A,($2F00)
        LD ($2F0A),A    ; x de trabalho
        LD A,($2F01)
        LD ($2F0B),A    ; y de trabalho
        LD A,($2F02)
        AND 3
        LD ($2F0C),A    ; cor de trabalho

        LD A,($2F0A)    ; x corrente
        SRL A
        SRL A           ; x/4: quatro pixels por byte
        LD E,A
        LD D,0
        LD A,($2F0B)    ; y
        LD H,0
        LD L,A
        ADD HL,HL
        ADD HL,HL
        ADD HL,HL
        ADD HL,HL
        ADD HL,HL       ; y x32
        ADD HL,DE
        LD DE,$8000
        ADD HL,DE       ; endereco do byte do pixel
        LD A,($2F0A)
        AND 3           ; posicao dentro do byte
        LD B,A
        LD A,($2F0C)    ; cor 0-3 sobe para os bits 7-6
        SLA A
        SLA A
        SLA A
        SLA A
        SLA A
        SLA A
        LD C,A
        LD A,$C0
        LD D,A          ; mascara comeca nos bits 7-6
        LD A,B
        OR A
        JR Z,PRONTO
DESCE:  SRL D           ; mascara e cor descem dois bits
        SRL D
        SRL C
        SRL C
        DJNZ DESCE
PRONTO: LD A,D
        CPL             ; complemento da mascara
        LD E,A
        LD A,(HL)
        AND E           ; apaga os dois bits do pixel
        OR C            ; entra a cor nova
        LD (HL),A

        RET
