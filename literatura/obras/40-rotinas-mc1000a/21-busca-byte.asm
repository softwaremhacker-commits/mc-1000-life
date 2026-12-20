; Buscar um byte num bloco
; Preparado por Marcelo Coelho Silva
;
; Objetivo: Procurar a primeira ocorrência de um byte e devolver sua posição, contada de zero.
; Interface: Entrada: endereço em 12032, comprimento em 12034, byte procurado em 12036. Saída: posição em 12037 e achou em 12039 (1 = achou, 0 = não achou).
; Destroi: AF, BC, DE, HL
; Caixa postal em $2F00 (12032); chamada com CALL 12288 a partir do BASIC.

        ORG $3000
LD HL,($2F00)
        LD BC,($2F02)   ; comprimento
        LD A,($2F04)    ; byte procurado
        LD DE,0         ; posicao corrente
LACO:   PUSH AF
        LD A,B
        OR C
        JR Z,NAOACHOU
        POP AF
        CP (HL)
        JR Z,ACHOU
        INC HL
        INC DE
        DEC BC
        JR LACO
ACHOU:  LD ($2F05),DE
        LD A,1
        LD ($2F07),A
        RET
NAOACHOU: POP AF
        LD HL,$FFFF
        LD ($2F05),HL
        XOR A
        LD ($2F07),A
        RET
