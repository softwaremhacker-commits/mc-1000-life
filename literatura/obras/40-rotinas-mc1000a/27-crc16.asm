; CRC-16 de um bloco
; Preparado por Marcelo Coelho Silva
;
; Objetivo: Calcular o CRC-16/CCITT (polinômio $1021, início $FFFF) de um bloco — detecção de erro bem mais forte que a soma simples.
; Interface: Entrada: endereço em 12032, comprimento em 12034. Saída: CRC em 12036.
; Destroi: AF, BC, DE, HL
; Caixa postal em $2F00 (12032); chamada com CALL 12288 a partir do BASIC.

        ORG $3000
LD HL,($2F00)
        LD BC,($2F02)
        LD DE,$FFFF     ; CRC inicial
LACO:   LD A,B
        OR C
        JR Z,FIM
        LD A,(HL)
        XOR D           ; byte entra na metade alta
        LD D,A
        PUSH BC
        PUSH HL
        LD B,8          ; oito deslocamentos por byte
BIT:    SLA E
        RL D            ; carry = bit que saiu
        JR NC,SEM      ; bit 0: sem polinomio
        LD A,D
        XOR $10         ; polinomio $1021
        LD D,A
        LD A,E
        XOR $21
        LD E,A
SEM:    DJNZ BIT
        POP HL
        POP BC
        INC HL
        DEC BC
        JR LACO
FIM:    LD ($2F04),DE
        RET
