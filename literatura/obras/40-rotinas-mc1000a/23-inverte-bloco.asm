; Inverter um bloco no lugar
; Preparado por Marcelo Coelho Silva
;
; Objetivo: Espelhar um bloco trocando as pontas em direção ao centro — texto ao contrário, sprite virado, ordem de bytes trocada.
; Interface: Entrada: endereço em 12032, comprimento em 12034. O bloco é invertido no próprio lugar.
; Destroi: AF, BC, DE, HL
; Caixa postal em $2F00 (12032); chamada com CALL 12288 a partir do BASIC.

        ORG $3000
LD HL,($2F00)   ; ponta esquerda
        LD BC,($2F02)   ; comprimento
        LD A,B
        OR C
        RET Z
        DEC BC          ; comprimento - 1
        LD D,H
        LD E,L
        EX DE,HL        ; HL = inicio, DE = inicio
        ADD HL,BC       ; HL = ultima posicao
        EX DE,HL        ; DE = ultima, HL = inicio
LACO:   PUSH HL         ; compara HL com DE
        OR A
        SBC HL,DE
        POP HL
        RET NC          ; HL >= DE: as pontas se cruzaram
        LD A,(HL)       ; troca os bytes das pontas
        LD C,A
        LD A,(DE)
        LD (HL),A
        LD A,C
        LD (DE),A
        INC HL
        DEC DE
        JR LACO
