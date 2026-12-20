; Raiz quadrada inteira de 16 bits
; Preparado por Marcelo Coelho Silva
;
; Objetivo: Raiz quadrada por aproximações em potências de quatro: testa bits do resultado do mais alto para o mais baixo, sem multiplicar.
; Interface: Entrada: valor em 12032. Saída: raiz inteira (piso) em 12034. Trabalho em 12036.
; Destroi: AF, DE, HL
; Caixa postal em $2F00 (12032); chamada com CALL 12288 a partir do BASIC.

        ORG $3000
LD HL,($2F00)
        LD ($2F04),HL   ; copia do valor (vai diminuindo)
        LD HL,0
        LD ($2F06),HL   ; resultado parcial
        LD HL,$4000
        LD ($2F08),HL   ; bit de teste: 16384, 4096, ...
LACO:   LD HL,($2F08)
        LD A,H
        OR L
        JR Z,FIM        ; bit zerou: acabou
        LD HL,($2F06)
        LD DE,($2F08)
        ADD HL,DE       ; candidato = resultado + bit
        LD ($2F0A),HL
        LD HL,($2F04)
        LD DE,($2F0A)
        OR A
        SBC HL,DE       ; valor - candidato
        JR C,MENOR      ; nao coube
        LD ($2F04),HL   ; coube: valor diminui
        LD HL,($2F06)   ; resultado = resultado/2 + bit
        SRL H
        RR L
        LD DE,($2F08)
        ADD HL,DE
        LD ($2F06),HL
        JR DESCE
MENOR:  LD HL,($2F06)   ; resultado = resultado/2
        SRL H
        RR L
        LD ($2F06),HL
DESCE:  LD HL,($2F08)   ; bit = bit/4
        SRL H
        RR L
        SRL H
        RR L
        LD ($2F08),HL
        JR LACO
FIM:    LD HL,($2F06)
        LD ($2F02),HL   ; raiz em 12034
        RET
