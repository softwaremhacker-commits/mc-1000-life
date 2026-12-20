; Imprimir texto terminado em zero
; Preparado por Marcelo Coelho Silva
;
; Objetivo: Imprimir um texto caractere a caractere pelo vetor PUTCHAR da ROM, que cuida de cursor, rolagem e códigos de controle.
; Interface: Entrada: endereço do texto em 12032. O texto termina com byte zero.
; Destroi: AF, C, HL (PUTCHAR preserva os registradores)
; Caixa postal em $2F00 (12032); chamada com CALL 12288 a partir do BASIC.

        ORG $3000
LD HL,($2F00)
LACO:   LD A,(HL)
        OR A
        RET Z           ; zero: fim do texto
        LD C,A          ; PUTCHAR recebe o caractere em C
        PUSH HL
        CALL $C00C      ; PUTCHAR
        POP HL
        INC HL
        JR LACO
