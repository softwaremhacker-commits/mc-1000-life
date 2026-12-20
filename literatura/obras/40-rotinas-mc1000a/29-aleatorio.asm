; Número pseudoaleatório de 16 bits
; Preparado por Marcelo Coelho Silva
;
; Objetivo: Gerar o próximo valor de um registrador de deslocamento com realimentação (LFSR de Galois); cada chamada avança um passo.
; Interface: Entrada e saída: semente/valor em 12032. Semente zero é trocada por $ACE1, porque zero travaria a sequência.
; Destroi: AF, HL
; Caixa postal em $2F00 (12032); chamada com CALL 12288 a partir do BASIC.

        ORG $3000
LD HL,($2F00)
        LD A,H
        OR L
        JR NZ,AVANCA
        LD HL,$ACE1     ; semente de reserva
AVANCA: SRL H           ; desloca; bit que sai vai ao carry
        RR L
        JR NC,GRAVA     ; bit 0: sem realimentacao
        LD A,H
        XOR $B4         ; polinomio $B400
        LD H,A
GRAVA:  LD ($2F00),HL
        RET
