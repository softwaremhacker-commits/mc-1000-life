; Divisão 16 ÷ 16 bits
; Preparado por Marcelo Coelho Silva
;
; Objetivo: Dividir sem sinal pelo método restaurador: desloca o resto, tenta subtrair o divisor e anota o bit do quociente.
; Interface: Entrada: dividendo em 12032, divisor em 12034. Saída: quociente em 12036, resto em 12038, erro em 12040 (1 = divisor zero). Trabalho em 12042.
; Destroi: AF, BC, DE, HL
; Caixa postal em $2F00 (12032); chamada com CALL 12288 a partir do BASIC.

        ORG $3000
LD DE,($2F02)   ; divisor
        LD A,D
        OR E
        JR NZ,OK
        LD HL,($2F00)   ; divisor zero: resto = dividendo
        LD ($2F06),HL
        LD HL,$FFFF     ; quociente = $FFFF
        LD ($2F04),HL
        LD A,1
        LD ($2F08),A    ; sinaliza o erro
        RET
OK:     XOR A
        LD ($2F08),A    ; sem erro
        LD HL,0
        LD ($2F0A),HL   ; resto parcial = 0
        LD HL,($2F00)   ; dividendo
        LD BC,0         ; quociente
        LD A,16
        LD ($2F0C),A
LACO:   SLA C           ; abre espaco para o proximo bit
        RL B
        SLA L           ; bit do dividendo...
        RL H
        LD A,($2F0A)    ; ...entra no resto parcial
        RLA
        LD ($2F0A),A
        LD A,($2F0B)
        RLA
        LD ($2F0B),A
        PUSH HL         ; guarda o dividendo deslocado
        LD HL,($2F0A)
        OR A
        SBC HL,DE       ; resto - divisor
        JR C,NAOSUB     ; nao coube: bit do quociente fica 0
        LD ($2F0A),HL   ; coube: guarda o novo resto
        INC C           ; bit do quociente = 1
NAOSUB: POP HL
        LD A,($2F0C)
        DEC A
        LD ($2F0C),A
        JR NZ,LACO
        LD ($2F04),BC   ; quociente
        LD HL,($2F0A)
        LD ($2F06),HL   ; resto
        RET
