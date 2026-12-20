; BCD → binário
; Preparado por Marcelo Coelho Silva
;
; Objetivo: Converter um byte em BCD (dois dígitos decimais empacotados, como 0x59 para 59) em binário comum.
; Interface: Entrada: byte BCD em 12032. Saída: valor binário em 12033.
; Destroi: AF, B, C
; Caixa postal em $2F00 (12032); chamada com CALL 12288 a partir do BASIC.

        ORG $3000
LD A,($2F00)
        LD C,A
        AND $0F         ; unidade
        LD B,A
        LD A,C
        SRL A           ; dezena desce
        SRL A
        SRL A
        SRL A
        LD C,A
        SLA A           ; dezena x2
        SLA A           ; x4
        ADD A,C         ; x5
        SLA A           ; x10
        ADD A,B         ; + unidade
        LD ($2F01),A
        RET
