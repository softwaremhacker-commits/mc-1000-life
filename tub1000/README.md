# TUB1000 — conversor de teclado USB para PS/2 do MC-1000

O **TUB1000** é um conversor que liga um **teclado USB** comum à porta
**PS/2 da placa de expansão PL48** do CCE MC-1000. Para a ROM B, o
conversor se apresenta como um teclado PS/2 comum (scancodes do conjunto
2, decodificação ABNT2), de modo que o editor de linha, o `INPUT`, o
`LIST` e a edição de programas funcionam pelo teclado USB, junto com o
teclado nativo do micro — **sem nenhuma alteração na ROM B nem na PL48**.

Estado vigente: **primeira versão, só teclado USB**. O mouse fica fora
desta versão: a PL48 tem uma única porta PS/2 e a ROM B lê teclado nessa
porta.

## Como funciona

Uma placa **RP2040 em formato Pico** roda o firmware aberto
[ps2x2pico](https://github.com/No0ne/ps2x2pico) (de No0ne, licença MIT),
que atua como host USB para o teclado e como teclado PS/2 para a PL48.
Entre a placa e o mini-DIN6 vai um conversor de nível bidirecional
(3,3 V ↔ 5 V) nos sinais DATA e CLK. A alimentação de todo o conjunto
vem dos +5 V da porta PS/2 da PL48 (polyfuse de 500 mA).

O TUB1000 depende da PL48: o MC-1000 de fábrica não tem porta PS/2.

## O que comprar

| Item | Especificação | Preço típico no Brasil (dez/2026) |
|---|---|---|
| Placa RP2040 **formato Pico** | Raspberry Pi Pico original (micro-USB) ou clone formato Pico USB-C, ex. YD-RP2040. Não RP2040-Zero, não Pico 2/RP2350 — o firmware pronto é para RP2040 em formato Pico; Pico W é desnecessária | clone R$ 26–35; original ~R$ 65 |
| Conversor de nível bidirecional | Módulo de 4 canais tipo SparkFun (BSS138/2N7002); usam-se 2 canais | R$ 8–15 |
| Adaptador OTG | Micro-USB macho → USB-A fêmea (Pico original) ou USB-C macho → USB-A fêmea (clone USB-C), OTG de verdade | R$ 10–20 |
| Cabo/plugue mini-DIN6 macho | Cabo de extensão PS/2 cortado ou plugue mini-DIN6 para soldar | R$ 10–25 |
| Fios jumper | Para ligar placa, conversor e cabo | — |
| (Opcional) Hub USB com fonte | Só para teclado de alto consumo (RGB) | — |

Total estimado: **R$ 55–95** com a placa clone, sem o teclado.

## Ligação resumida

```
Pico GPIO11 ── LV1   HV1 ── PS/2 pino 1 (DATA)
Pico GPIO12 ── LV2   HV2 ── PS/2 pino 5 (CLK)
Pico GPIO13 ── LV    HV  ── PS/2 pino 4 (+5 V) e VBUS do Pico
Pico GND    ── GND   GND ── PS/2 pino 3 (GND)
```

O teclado USB entra no adaptador OTG ligado à placa. GPIO14/GPIO15
(canais do mouse no firmware) ficam desligados, e os pinos 2 e 6 do
mini-DIN ficam livres.

**Nunca** alimente o conversor ao mesmo tempo pelo USB de um PC e pelos
+5 V da PS/2 da PL48: grave o firmware com a placa desligada da PL48.

## Documentos nesta pasta

- `manuais/manual-montagem.md` — manual completo de montagem, ligação,
  firmware, uso, teste em BASIC, pontos de atenção e defeitos.
- `diagrama-ligacao.svg` — diagrama de ligação.
- `teste-teclado.bas` — programa de teste em BASIC para a ROM B.

O manual em PDF e os anexos desta versão estão na
[release v0.06 do MC 1000 Life](https://github.com/softwaremhacker-commits/mc-1000-life/releases/tag/v0.06).
O firmware `ps2x2pico.uf2` é baixado das
[releases oficiais do ps2x2pico](https://github.com/No0ne/ps2x2pico/releases).

## Crédito do firmware

O firmware ps2x2pico é obra de No0ne, distribuído sob a licença MIT:
<https://github.com/No0ne/ps2x2pico>. O TUB1000 apenas o utiliza, sem
redistribuí-lo.

Preparado por Marcelo Coelho Silva.
