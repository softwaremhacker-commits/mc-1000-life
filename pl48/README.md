# PL48 — placa de expansão do CCE MC-1000

Estado vigente: **PL48 placa única** de 100×80 mm em 4 camadas,
com componentes nas duas faces, flash SST39SF040 de 512 KiB
(32 bancos) com a ROM MC-1000B, pendrive via CH376S (só
pendrive, sem cartão SD) e modos de 48/64 KiB de RAM por jumper.
A ROM B vigente é a imagem de 512 KiB `pl48-rom-b-512k.bin`
(524.288 B, CRC32 `b64a04d1`), na
[release v0.07 do MC 1000 Life](https://github.com/softwaremhacker-commits/mc-1000-life/releases/tag/v0.07),
junto do manual de montagem em PDF (`pl48-manual-montagem.pdf`).

O modelo antigo com cartão SD e a ROM B revisão C foram abolidos;
o pacote de fabricação rev C não faz parte da release v0.07 nem
representa o estado vigente. Os arquivos rev C que ainda estão
nesta árvore (`gerbers/`, projeto KiCad, esquemático e
ferramentas em `tools/`) são o registro daquele desenho antigo —
não são o pacote de fabricação da placa vigente. Antes de
fabricar a placa vigente, fazer as conferências mecânicas no
exemplar (lingueta, interna da caixa e amostra do conector de
50 vias).

## Documentos nesta pasta

- `manuais/manual-montagem.md` — manual de montagem da placa
  vigente.
- `manuais/pl48-expansao-mc1000.md` — documento da expansão
  (revisão anterior).
- `manuais/pl48-moderada-relatorio-redesenho.md` — relatório do
  redesenho rev C abolido (histórico).

Os manuais do BASIC e de referência da ROM B ficam em
`../rom-b/manuais/`.

Preparado por Marcelo Coelho Silva.
