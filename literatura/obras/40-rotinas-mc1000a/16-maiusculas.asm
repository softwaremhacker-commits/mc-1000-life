; Texto em maiúsculas
; Preparado por Marcelo Coelho Silva
;
; Objetivo: Converter letras minúsculas de um bloco em maiúsculas, no próprio lugar; os demais bytes ficam como estão.
; Interface: Entrada: endereço em 12032, comprimento em 12034. O bloco é alterado no lugar.
; Destroi: AF, BC, HL
; Caixa postal em $2F00 (12032); chamada com CALL 12288 a partir do BASIC.

        ORG $3000
LD HL,($2F00)   ; inicio do bloco
        LD BC,($2F02)   ; comprimento
LACO:   LD A,B
        OR C
        RET Z           ; comprimento zero: nada a fazer
        LD A,(HL)
        CP 'a'
        JR C,PROXIMO    ; antes de 'a': nao e minuscula
        CP 'z'+1
        JR NC,PROXIMO   ; depois de 'z': tambem nao
        SUB 32          ; minuscula vira maiuscula
        LD (HL),A
PROXIMO: INC HL
        DEC BC
        JR LACO
