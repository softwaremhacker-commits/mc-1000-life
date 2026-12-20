; Multiplicação 8 × 8 → 16 bits
; Preparado por Marcelo Coelho Silva
;
; Objetivo: Multiplicar dois bytes pelo método desloca-e-soma: 8 voltas, somando o multiplicando quando o bit do multiplicador é 1.
; Interface: Entrada: byte em 12032 e byte em 12033. Saída: produto de 16 bits em 12034.
; Destroi: AF, BC, DE, HL
; Caixa postal em $2F00 (12032); chamada com CALL 12288 a partir do BASIC.

        ORG $3000
LD A,(12032)    ; multiplicador (endereco decimal tambem vale)
        LD C,A
        LD A,(12033)    ; multiplicando
        LD E,A
        LD D,0          ; DE = multiplicando estendido
        LD HL,0         ; produto parcial
        LD B,8          ; oito bits
LACO:   SRL C           ; bit do multiplicador cai no carry
        JR NC,PULA      ; bit 0: nao soma
        ADD HL,DE
PULA:   SLA E           ; multiplicando dobra a cada volta
        RL D
        DJNZ LACO
        LD ($2F02),HL   ; produto em 12034
        RET
