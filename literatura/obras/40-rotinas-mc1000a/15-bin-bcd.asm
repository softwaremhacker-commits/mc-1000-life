; Binário → BCD
; Preparado por Marcelo Coelho Silva
;
; Objetivo: Converter um valor de 0 a 99 em BCD, contando quantas dezenas cabem nele.
; Interface: Entrada: valor em 12032. Saída: byte BCD em 12033. Valor acima de 99 produz resultado sem sentido, sem aviso.
; Destroi: AF, B
; Caixa postal em $2F00 (12032); chamada com CALL 12288 a partir do BASIC.

        ORG $3000
LD A,($2F00)
        LD B,0          ; contador de dezenas
LACO:   CP 10
        JR C,FIM        ; sobrou menos de dez: e a unidade
        SUB 10
        INC B
        JR LACO
FIM:    SLA B           ; dezena sobe para a metade alta
        SLA B
        SLA B
        SLA B
        OR B            ; junta com a unidade
        LD ($2F01),A
        RET
