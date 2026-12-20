; Esperar uma tecla
; Preparado por Marcelo Coelho Silva
;
; Objetivo: Parar até o usuário apertar e soltar uma tecla, usando o vetor KEY da tabela de saltos da ROM.
; Interface: Saída: código da tecla em 12032.
; Destroi: AF (e o que a rotina da ROM destruir)
; Caixa postal em $2F00 (12032); chamada com CALL 12288 a partir do BASIC.

        ORG $3000
CALL $C006      ; KEY: espera apertar e soltar
        LD ($2F00),A    ; codigo da tecla
        RET
