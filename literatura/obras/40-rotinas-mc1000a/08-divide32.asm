; Divisão 32 ÷ 16 bits
; Preparado por Marcelo Coelho Silva
;
; Objetivo: A mesma ideia da rotina 7 com dividendo de 32 bits e resto parcial de 24 bits, para o caso em que o divisor passa de 32767.
; Interface: Entrada: dividendo de 4 bytes em 12032, divisor em 12036. Saída: quociente de 4 bytes em 12038, resto em 12042, erro em 12044. Trabalho em 12046.
; Destroi: AF, BC, DE, HL
; Caixa postal em $2F00 (12032); chamada com CALL 12288 a partir do BASIC.

        ORG $3000
LD HL,($2F04)   ; divisor
        LD A,H
        OR L
        JR NZ,OK
        LD A,1
        LD ($2F0C),A    ; erro: divisor zero
        RET
OK:     XOR A
        LD ($2F0C),A
        LD ($2F0E),A    ; resto parcial de 3 bytes = 0
        LD ($2F0F),A
        LD ($2F10),A
        LD HL,0
        LD ($2F06),HL   ; quociente = 0
        LD ($2F08),HL
        LD A,32
        LD ($2F11),A    ; 32 voltas
LACO:   LD HL,$2F06     ; quociente desloca para a esquerda
        SLA (HL)
        INC HL
        RL (HL)
        INC HL
        RL (HL)
        INC HL
        RL (HL)
        LD HL,$2F00     ; dividendo desloca; bit sai pelo carry
        SLA (HL)
        INC HL
        RL (HL)
        INC HL
        RL (HL)
        INC HL
        RL (HL)
        LD A,($2F0E)    ; bit entra no resto parcial
        RLA
        LD ($2F0E),A
        LD A,($2F0F)
        RLA
        LD ($2F0F),A
        LD A,($2F10)
        RLA
        LD ($2F10),A
        LD HL,$2F04     ; tenta resto - divisor (24 bits)
        LD A,($2F0E)
        SUB (HL)
        LD D,A
        INC HL
        LD A,($2F0F)
        SBC A,(HL)
        LD E,A
        LD A,($2F10)
        SBC A,0
        JR C,NAOSUB     ; nao coube
        LD ($2F10),A    ; coube: grava o novo resto
        LD A,D
        LD ($2F0E),A
        LD A,E
        LD ($2F0F),A
        LD A,($2F06)    ; bit do quociente = 1
        INC A
        LD ($2F06),A
NAOSUB: LD A,($2F11)
        DEC A
        LD ($2F11),A
        JR NZ,LACO
        LD HL,($2F0E)
        LD ($2F0A),HL   ; resto final
        RET
