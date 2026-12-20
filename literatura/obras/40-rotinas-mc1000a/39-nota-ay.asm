; Nota direta no AY-3-8910
; Preparado por Marcelo Coelho Silva
;
; Objetivo: Programar um canal do chip de som AY-3-8910 pelas portas $20/$60: período do tom, volume e abertura do mixer, sem passar pelo SOUND do BASIC.
; Interface: Entrada: período em 12032 (palavra; menor = mais agudo), volume em 12034 (0 a 15), canal em 12035 (0, 1 ou 2). A nota soa até outra rotina mudar o canal; volume 0 silencia.
; Destroi: AF, B, C. Desliga e religa as interrupções durante a sequência.
; Caixa postal em $2F00 (12032); chamada com CALL 12288 a partir do BASIC.

        ORG $3000
DI              ; sequencia atomica: a IRQ nao entra no meio
        LD A,($2F03)    ; canal 0-2
        ADD A,A         ; registrador do periodo fino
        LD C,A
        OUT ($20),A     ; seleciona o registrador
        LD A,($2F00)    ; periodo, byte baixo
        OUT ($60),A     ; grava
        INC C
        LD A,C
        OUT ($20),A     ; periodo grosso
        LD A,($2F01)
        AND $0F
        OUT ($60),A
        LD A,($2F03)
        ADD A,8         ; registrador de volume do canal
        OUT ($20),A
        LD A,($2F02)
        AND $0F
        OUT ($60),A
        LD A,($2F03)    ; abre o tom no mixer (registrador 7)
        LD B,A
        LD A,1
        INC B
DESCE:  DEC B
        JR Z,MASCARA
        SLA A
        JR DESCE
MASCARA: CPL            ; bit do canal zerado = tom ligado
        LD C,A
        LD A,($0150)    ; sombra do registrador 7
        AND C
        LD ($0150),A
        LD C,A
        LD A,7
        OUT ($20),A
        LD A,C
        OUT ($60),A
        EI
        RET
