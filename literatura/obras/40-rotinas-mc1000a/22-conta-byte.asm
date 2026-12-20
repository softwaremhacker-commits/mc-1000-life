; Contar ocorrências de um byte
; Preparado por Marcelo Coelho Silva
;
; Objetivo: Contar quantas vezes um byte aparece num bloco — espaços num texto, zeros num mapa, inimigos numa fase.
; Interface: Entrada: endereço em 12032, comprimento em 12034, byte em 12036. Saída: contagem em 12037.
; Destroi: AF, BC, DE, HL
; Caixa postal em $2F00 (12032); chamada com CALL 12288 a partir do BASIC.

        ORG $3000
LD HL,($2F00)
        LD BC,($2F02)
        LD A,($2F04)    ; byte contado
        LD DE,0         ; contador
LACO:   PUSH AF
        LD A,B
        OR C
        JR Z,FIM
        POP AF
        CP (HL)
        JR NZ,PROXIMO
        INC DE
PROXIMO: INC HL
        DEC BC
        JR LACO
FIM:    POP AF
        LD ($2F05),DE
        RET
