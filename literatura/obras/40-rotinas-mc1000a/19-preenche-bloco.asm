; Preencher bloco com um byte
; Preparado por Marcelo Coelho Silva
;
; Objetivo: Encher uma faixa de memória com o mesmo byte — limpar área de trabalho, apagar buffer, preparar tela.
; Interface: Entrada: endereço em 12032, comprimento em 12034, byte em 12036.
; Destroi: AF, BC, HL
; Caixa postal em $2F00 (12032); chamada com CALL 12288 a partir do BASIC.

        ORG $3000
LD HL,($2F00)   ; inicio
        LD BC,($2F02)   ; comprimento
        LD A,B
        OR C
        RET Z           ; comprimento zero: nada a fazer
        LD A,($2F04)    ; byte de preenchimento
LACO:   LD (HL),A
        INC HL
        DEC BC
        PUSH AF         ; guarda o byte: o teste usa A
        LD A,B
        OR C
        JR Z,FIM
        POP AF
        JR LACO
FIM:    POP AF
        RET
