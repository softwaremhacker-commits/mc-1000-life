; Checksum de um bloco
; Preparado por Marcelo Coelho Silva
;
; Objetivo: Somar todos os bytes de um bloco de duas maneiras: módulo 256 e em 16 bits — o suficiente para perceber troca de fita ou byte trocado.
; Interface: Entrada: endereço em 12032, comprimento em 12034. Saída: soma módulo 256 em 12036 e soma de 16 bits em 12037.
; Destroi: AF, BC, DE, HL
; Caixa postal em $2F00 (12032); chamada com CALL 12288 a partir do BASIC.

        ORG $3000
LD HL,($2F00)
        LD BC,($2F02)
        LD DE,0         ; soma de 16 bits
        XOR A
        LD ($2F04),A    ; soma modulo 256 comeca em 0
LACO:   LD A,B
        OR C
        JR Z,FIM
        LD A,($2F04)
        ADD A,(HL)
        LD ($2F04),A
        LD A,E          ; soma larga, com vai-um para D
        ADD A,(HL)
        LD E,A
        JR NC,PROXIMO
        INC D
PROXIMO: INC HL
        DEC BC
        JR LACO
FIM:    LD ($2F05),DE
        RET
