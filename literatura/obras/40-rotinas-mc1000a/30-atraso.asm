; Atraso aproximado em milissegundos
; Preparado por Marcelo Coelho Silva
;
; Objetivo: Esperar um número aproximado de milissegundos contando ciclos: o laço interno foi dimensionado para o relógio de 3,58 MHz da máquina.
; Interface: Entrada: milissegundos em 12032 (0 a 65535). A precisão é aproximada; interrupções de música alongam um pouco a espera.
; Destroi: AF, BC, DE
; Caixa postal em $2F00 (12032); chamada com CALL 12288 a partir do BASIC.

        ORG $3000
LD BC,($2F00)   ; quantos milissegundos
LACO:   LD A,B
        OR C
        RET Z
        LD DE,138       ; voltas internas por milissegundo
DENTRO: DEC DE
        LD A,D
        OR E
        JR NZ,DENTRO
        DEC BC
        JR LACO
