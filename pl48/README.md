# PL48 — placa de expansão do CCE MC-1000

Estado vigente: **PL48 rev C** (cenário moderado, 140×105 mm, duas camadas,
UART DIP-40 em soquete, cristal de 11,0592 MHz, flash SST39SF040, SRAM
62256 DIP, módulo CH376S em header e mini-DIN6 genérico), com 48 KiB de
RAM, ROM MC-1000B paginada, cartão microSD, RS-232, Centronics e teclado
PS/2. Custo estimado de 1/5/10 conjuntos: R$ 675 / 977 / 1.665, sem o
conector de 50 vias.

## Pacote de fabricação rev C

O pacote completo de fabricação da rev C — gerbers, projeto KiCad,
esquemático, BOM, pick-and-place, relatórios e a imagem da ROM B do
cristal de 11,0592 MHz (`pl48-rom-b.bin`, CRC32 `5ca334b2`) — está no
arquivo `pl48-moderada-fabricacao.zip` (CRC32 `c5463d5f`) da
[release v0.07 do MC 1000 Life](https://github.com/softwaremhacker-commits/mc-1000-life/releases/tag/v0.07),
download direto:
<https://github.com/softwaremhacker-commits/mc-1000-life/releases/download/v0.07/pl48-moderada-fabricacao.zip>

Esta árvore traz os arquivos rev C: `gerbers/`, o projeto KiCad e o esquemático na raiz de `pl48/`,
e as ferramentas em `tools/`. O pacote completo também está na Release v0.07. Antes de fabricar,
fazer as conferências mecânicas do relatório de redesenho (conector de
50 vias, mini-DIN6, DB25/DB9 e variante/pinagem do módulo CH376S).

## Documentos nesta pasta

- `manuais/pl48-moderada-relatorio-redesenho.md` — relatório do redesenho
  rev C, com custos e conferências antes de fabricar.
- `manuais/manual-montagem.md` — manual de montagem da placa.
- `manuais/pl48-expansao-mc1000.md` — documento da expansão (revisão
  anterior).

Preparado por Marcelo Coelho Silva
