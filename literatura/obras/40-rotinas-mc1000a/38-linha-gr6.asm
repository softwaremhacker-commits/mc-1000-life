; Linha horizontal no modo GR6
; Preparado por Marcelo Coelho Silva
;
; Objetivo: Traçar uma linha horizontal no GR6 repetindo o ponto da rotina anterior de x inicial até x final, trocando as pontas se vierem invertidas.
; Interface: Entrada: x inicial em 12032, x final em 12033, y em 12034, cor em 12035. Pressupõe GR6 ativado. Trabalho em 12042.
; Destroi: AF, BC, DE, HL
; Caixa postal em $2F00 (12032); chamada com CALL 12288 a partir do BASIC.

        ORG $3000
LD A,($2F00)    ; x inicial
        LD C,A
        LD A,($2F01)    ; x final
        CP C
        JR NC,ORDEM     ; final >= inicial: ordem certa
        LD ($2F00),A    ; troca as pontas
        LD A,C
        LD ($2F01),A
ORDEM:  LD A,($2F00)
        LD ($2F0A),A    ; x corrente = inicial
        LD A,($2F02)
        LD ($2F0B),A    ; y de trabalho
        LD A,($2F03)
        AND 3
        LD ($2F0C),A    ; cor de trabalho
LACO:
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

        LD A,($2F0A)
        LD C,A
        LD A,($2F01)
        CP C
        RET Z           ; x corrente chegou ao final
        LD A,C
        INC A
        LD ($2F0A),A
        JR LACO
