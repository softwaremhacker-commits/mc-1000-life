; Cifra XOR com chave móvel
; Preparado por Marcelo Coelho Silva
;
; Objetivo: Embaralhar um bloco com XOR de uma chave que avança a cada byte; chamar de novo com a mesma chave inicial desembaralha.
; Interface: Entrada: endereço em 12032, comprimento em 12034, chave inicial em 12036. O bloco é alterado no lugar.
; Destroi: AF, BC, D, HL
; Caixa postal em $2F00 (12032); chamada com CALL 12288 a partir do BASIC.

        ORG $3000
LD HL,($2F00)
        LD BC,($2F02)
        LD A,($2F04)
        LD D,A          ; chave corrente
LACO:   LD A,B
        OR C
        RET Z
        LD A,(HL)
        XOR D
        LD (HL),A
        INC D           ; chave avanca a cada byte
        INC HL
        DEC BC
        JR LACO
