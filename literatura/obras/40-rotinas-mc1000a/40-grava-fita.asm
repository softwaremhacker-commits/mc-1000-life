; Gravar um bloco em fita
; Preparado por Marcelo Coelho Silva
;
; Objetivo: Gravar um bloco de memória em fita cassete pelo vetor CAS_SAVE da ROM, no formato que o TLOAD lê de volta.
; Interface: Entrada: início em 12032, fim (exclusivo) em 12034, nome de até 14 caracteres no buffer 12544. Saída: resultado em 12036 (1 = gravou) e erro em 12037 (1 = bloco recusado sem gravar). Prepare o gravador antes de chamar.
; Destroi: AF, BC, DE, HL (e o que a rotina da ROM destruir)
; Caixa postal em $2F00 (12032); chamada com CALL 12288 a partir do BASIC.

        ORG $3000
LD HL,$3100     ; nome no buffer do usuario
        LD DE,$018D     ; area de nome da ROM
        LD BC,14
        LDIR            ; copia o nome
        LD HL,($2F00)   ; inicio do bloco
        LD ($00FB),HL
        LD HL,($2F02)   ; fim exclusivo
        LD ($00FD),HL
        CALL $C012      ; CAS_SAVE: grava nome, cabecalho e dados
        LD ($2F04),A    ; 1 = gravou, 0 = recusado
        LD A,0
        JR NC,FIM
        INC A
FIM:    LD ($2F05),A    ; erro
        RET
