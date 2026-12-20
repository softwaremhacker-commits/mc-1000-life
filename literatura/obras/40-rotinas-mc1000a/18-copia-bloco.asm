; Copiar bloco de memória
; Preparado por Marcelo Coelho Silva
;
; Objetivo: Copiar um bloco de um endereço para outro com LDIR, a instrução de bloco do Z80.
; Interface: Entrada: origem em 12032, destino em 12034, comprimento em 12036. Comprimento zero não copia nada. Com sobreposição e destino acima da origem, o resultado sai borrado — copie de trás para frente nesse caso.
; Destroi: AF, BC, DE, HL
; Caixa postal em $2F00 (12032); chamada com CALL 12288 a partir do BASIC.

        ORG $3000
LD HL,($2F00)   ; origem
        LD DE,($2F02)   ; destino
        LD BC,($2F04)   ; comprimento
        LD A,B
        OR C
        RET Z           ; zero: LDIR copiaria 65536 bytes!
        LDIR
        RET
