; Busca binária em bytes ordenados
; Preparado por Marcelo Coelho Silva
;
; Objetivo: Procurar num bloco já ordenado cortando o intervalo pela metade a cada passo: 8 comparações bastam para 255 bytes.
; Interface: Entrada: endereço em 12032, comprimento em 12034 (1 a 255), byte procurado em 12036. Saída: posição em 12037 e achou em 12038. Trabalho em 12039.
; Destroi: AF, BC, DE, HL
; Caixa postal em $2F00 (12032); chamada com CALL 12288 a partir do BASIC.

        ORG $3000
XOR A
        LD ($2F07),A    ; limite baixo = 0
        LD A,($2F02)
        DEC A
        LD ($2F08),A    ; limite alto = comprimento - 1
LACO:   LD A,($2F07)
        LD B,A
        LD A,($2F08)
        CP B
        JR C,NAOACHOU   ; alto < baixo: nao esta la
        SUB B           ; meio = baixo + (alto - baixo) / 2
        SRL A           ; (sem estourar o byte na soma)
        ADD A,B
        LD ($2F09),A    ; guarda o meio
        LD HL,($2F00)
        LD E,A
        LD D,0
        ADD HL,DE       ; aponta para o elemento do meio
        LD A,($2F04)    ; byte procurado
        CP (HL)
        JR Z,ACHOU
        JR C,ESQUERDA   ; procurado menor: alto = meio - 1
        LD A,($2F09)    ; procurado maior: baixo = meio + 1
        INC A
        LD ($2F07),A
        JR LACO
ESQUERDA: LD A,($2F09)
        OR A
        JR Z,NAOACHOU   ; meio 0 e procurado menor: acabou
        DEC A
        LD ($2F08),A
        JR LACO
ACHOU:  LD A,($2F09)
        LD ($2F05),A
        LD A,1
        LD ($2F06),A
        RET
NAOACHOU: XOR A
        LD ($2F06),A
        RET
