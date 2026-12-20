; Comprimento de texto terminado em zero
; Preparado por Marcelo Coelho Silva
;
; Objetivo: Contar os caracteres de um texto até o byte zero que o termina — a convenção usada em várias rotinas deste conjunto.
; Interface: Entrada: endereço em 12032. Saída: comprimento em 12034.
; Destroi: AF, BC, HL
; Caixa postal em $2F00 (12032); chamada com CALL 12288 a partir do BASIC.

        ORG $3000
LD HL,($2F00)
        LD BC,0         ; contador
LACO:   LD A,(HL)
        OR A
        JR Z,FIM        ; achou o zero
        INC HL
        INC BC
        JR LACO
FIM:    LD ($2F02),BC
        RET
