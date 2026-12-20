; Negação de 32 bits (complemento de dois)
; Preparado por Marcelo Coelho Silva
;
; Objetivo: Trocar o sinal de um inteiro de 32 bits em complemento de dois: inverter todos os bits e somar 1.
; Interface: Entrada e saída: 4 bytes em 12032, negados no próprio lugar.
; Destroi: AF, B, HL
; Caixa postal em $2F00 (12032); chamada com CALL 12288 a partir do BASIC.

        ORG $3000
LD HL,$2F00
        LD B,4
        OR A            ; carry = 0 para o primeiro ADC
        SCF             ; carry = 1: e o "+1" da negacao
LACO:   LD A,(HL)
        CPL             ; inverte o byte
        ADC A,0         ; soma o carry (1 na primeira volta)
        LD (HL),A
        INC HL
        DJNZ LACO
        RET
