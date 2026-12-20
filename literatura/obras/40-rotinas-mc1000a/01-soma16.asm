; Soma de 16 bits
; Preparado por Marcelo Coelho Silva
;
; Objetivo: Somar dois valores sem sinal de 16 bits e guardar o resultado, com o vai-um separado para quem quiser encadear somas maiores.
; Interface: Entrada: palavra em 12032 e palavra em 12034. Saída: soma (módulo 65536) em 12036 e vai-um (0 ou 1) em 12038.
; Destroi: AF, DE, HL
; Caixa postal em $2F00 (12032); chamada com CALL 12288 a partir do BASIC.

        ORG $3000
LD HL,($2F00)   ; primeiro valor
        LD DE,($2F02)   ; segundo valor
        ADD HL,DE       ; soma; carry = vai-um
        LD ($2F04),HL   ; guarda a soma
        LD A,0
        JR NC,FIM       ; sem vai-um, A fica 0
        INC A           ; com vai-um, A vira 1
FIM:    LD ($2F06),A    ; guarda o vai-um
        RET
