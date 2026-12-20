; Comparar dois textos
; Preparado por Marcelo Coelho Silva
;
; Objetivo: Comparar dois textos terminados em zero, caractere a caractere, devolvendo -1, 0 ou 1 como nas ordenações clássicas.
; Interface: Entrada: endereços em 12032 e 12034. Saída: byte em 12036 — 255 se o primeiro é menor, 0 se iguais, 1 se o primeiro é maior.
; Destroi: AF, C, DE, HL
; Caixa postal em $2F00 (12032); chamada com CALL 12288 a partir do BASIC.

        ORG $3000
LD HL,($2F00)   ; primeiro texto
        LD DE,($2F02)   ; segundo texto
LACO:   LD A,(HL)
        LD C,A
        LD A,(DE)
        CP C            ; compara segundo com primeiro
        JR NZ,DIFERE
        OR A
        JR Z,IGUAL      ; os dois zeros ao mesmo tempo
        INC HL
        INC DE
        JR LACO
DIFERE: JR C,MAIOR      ; segundo < primeiro: primeiro e maior
        LD A,255        ; primeiro e menor: -1
        JR GRAVA
MAIOR:  LD A,1
        JR GRAVA
IGUAL:  XOR A
GRAVA:  LD ($2F04),A
        RET
