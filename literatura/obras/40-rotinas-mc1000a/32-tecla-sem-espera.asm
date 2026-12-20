; Tecla sem esperar
; Preparado por Marcelo Coelho Silva
;
; Objetivo: Perguntar se há tecla apertada agora, sem parar o programa — a base de qualquer jogo que lê o teclado em laço.
; Interface: Saída: 12032 diferente de zero se há tecla estável; código da tecla em 12033.
; Destroi: AF (e o que a rotina da ROM destruir)
; Caixa postal em $2F00 (12032); chamada com CALL 12288 a partir do BASIC.

        ORG $3000
CALL $C009      ; KEY?: nao bloqueia
        LD ($2F00),A    ; diferente de zero = ha tecla
        LD A,($011B)    ; KEY0: codigo da ultima tecla
        LD ($2F01),A
        RET
