; Ordenar bytes (bolha)
; Preparado por Marcelo Coelho Silva
;
; Objetivo: Ordenar um bloco de bytes em ordem crescente pelo método da bolha: passagens repetidas trocando vizinhos fora de ordem.
; Interface: Entrada: endereço em 12032, comprimento em 12034 (até 255). O bloco sai ordenado no lugar. Trabalho em 12036.
; Destroi: AF, BC, D, HL
; Caixa postal em $2F00 (12032); chamada com CALL 12288 a partir do BASIC.

        ORG $3000
LD A,($2F02)    ; comprimento (byte baixo)
        CP 2
        RET C           ; 0 ou 1 elemento: ja esta ordenado
        DEC A
        LD ($2F04),A    ; numero de passagens
PASSADA: LD HL,($2F00)  ; volta ao inicio
        LD A,($2F02)
        DEC A
        LD B,A          ; comparacoes nesta passagem
LACO:   LD A,(HL)
        INC HL
        CP (HL)         ; anterior contra atual
        JR C,OK         ; anterior menor: ordem certa
        JR Z,OK         ; iguais: ordem certa
        LD C,A          ; troca os vizinhos
        LD A,(HL)
        DEC HL
        LD (HL),A
        INC HL
        LD (HL),C
OK:     DJNZ LACO
        LD A,($2F04)
        DEC A
        LD ($2F04),A
        JR NZ,PASSADA
        RET
