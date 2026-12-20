; Multiplicação 16 × 16 → 32 bits
; Preparado por Marcelo Coelho Silva
;
; Objetivo: Multiplicar dois valores de 16 bits com acumulador de 32 bits na própria caixa postal, sem registrador índice.
; Interface: Entrada: palavras em 12032 e 12034. Saída: produto de 32 bits em 12036. Áreas de trabalho: 12044 a 12048.
; Destroi: AF, BC, HL
; Caixa postal em $2F00 (12032); chamada com CALL 12288 a partir do BASIC.

        ORG $3000
LD HL,($2F00)   ; multiplicando
        LD ($2F08),HL   ; copia para a area de trabalho
        LD HL,0
        LD ($2F0A),HL   ; metade alta do multiplicando = 0
        LD ($2F04),HL   ; acumulador zerado
        LD ($2F06),HL
        LD BC,($2F02)   ; multiplicador
        LD A,16
        LD ($2F0C),A    ; contador de voltas
LACO:   SRL B           ; proximo bit do multiplicador
        RR C
        JR NC,DESLOCA   ; bit 0: so desloca
        LD A,($2F04)    ; soma 32 bits: acumulador += trabalho
        LD HL,$2F08
        ADD A,(HL)
        LD ($2F04),A
        LD A,($2F05)
        INC HL
        ADC A,(HL)
        LD ($2F05),A
        LD A,($2F06)
        INC HL
        ADC A,(HL)
        LD ($2F06),A
        LD A,($2F07)
        INC HL
        ADC A,(HL)
        LD ($2F07),A
DESLOCA: LD HL,$2F08    ; trabalho dobra (desloca 32 bits)
        SLA (HL)
        INC HL
        RL (HL)
        INC HL
        RL (HL)
        INC HL
        RL (HL)
        LD A,($2F0C)
        DEC A
        LD ($2F0C),A
        JR NZ,LACO
        RET
