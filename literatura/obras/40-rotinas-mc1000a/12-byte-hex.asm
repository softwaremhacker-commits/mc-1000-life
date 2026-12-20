; Byte → dois caracteres hexadecimais
; Preparado por Marcelo Coelho Silva
;
; Objetivo: Transformar um byte em dois caracteres 0-9/A-F, um para cada metade (nibble).
; Interface: Entrada: byte em 12032. Saída: dois caracteres em 12033 e 12034.
; Destroi: AF, B, C
; Caixa postal em $2F00 (12032); chamada com CALL 12288 a partir do BASIC.

        ORG $3000
LD A,($2F00)
        LD C,A          ; guarda o byte
        SRL A           ; metade alta desce
        SRL A
        SRL A
        SRL A
        LD B,A
        ADD A,'0'       ; supoe digito
        CP '9'+1
        JR C,GRAVA1
        ADD A,7         ; passou de 9: vira letra
GRAVA1: LD ($2F01),A
        LD A,C
        AND $0F         ; metade baixa
        ADD A,'0'
        CP '9'+1
        JR C,GRAVA2
        ADD A,7
GRAVA2: LD ($2F02),A
        RET
