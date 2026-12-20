; Soma de 32 bits
; Preparado por Marcelo Coelho Silva
;
; Objetivo: Somar dois inteiros de 32 bits byte a byte, propagando o vai-um com ADC — o padrão para qualquer largura maior.
; Interface: Entrada: 4 bytes em 12032 e 4 bytes em 12036 (byte menos significativo primeiro). Saída: 4 bytes em 12040 (o primeiro operando é sobrescrito durante a conta).
; Destroi: AF, B, DE, HL
; Caixa postal em $2F00 (12032); chamada com CALL 12288 a partir do BASIC.

        ORG $3000
LD HL,$2F00     ; aponta para o primeiro numero
        LD DE,$2F04     ; aponta para o segundo
        LD B,4          ; quatro bytes
        OR A            ; carry inicial = 0
LACO:   LD A,(DE)       ; byte do segundo
        ADC A,(HL)      ; soma com o vai-um anterior
        LD (HL),A       ; resultado sobre o primeiro numero
        INC HL
        INC DE
        DJNZ LACO       ; DJNZ nao mexe no carry
        LD HL,$2F08     ; destino final da soma
        LD DE,$2F00     ; onde ela ficou
        LD B,4
COPIA:  LD A,(DE)
        LD (HL),A
        INC HL
        INC DE
        DJNZ COPIA
        RET
