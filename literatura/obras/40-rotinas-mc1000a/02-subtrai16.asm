; Subtração de 16 bits
; Preparado por Marcelo Coelho Silva
;
; Objetivo: Subtrair um valor de 16 bits de outro, sinalizando empréstimo quando o resultado "passa do zero".
; Interface: Entrada: minuendo em 12032, subtraendo em 12034. Saída: diferença módulo 65536 em 12036 e empréstimo (0 ou 1) em 12038.
; Destroi: AF, DE, HL
; Caixa postal em $2F00 (12032); chamada com CALL 12288 a partir do BASIC.

        ORG $3000
LD HL,($2F00)   ; minuendo
        LD DE,($2F02)   ; subtraendo
        OR A            ; limpa o carry antes do SBC
        SBC HL,DE       ; HL = HL - DE; carry = emprestimo
        LD ($2F04),HL
        LD A,0
        JR NC,FIM
        INC A
FIM:    LD ($2F06),A
        RET
