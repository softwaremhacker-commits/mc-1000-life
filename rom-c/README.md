# ROM C — MC-1000C (PEN1000)

A ROM C mora na flash SST39SF040 de 512 KiB (32 bancos) da
PEN1000, a placa externa de pendrive do MC-1000, e assume o lugar
da ROM interna ao ligar — não há chip para trocar dentro do
micro. Tudo fica residente na flash (inteiros, gráficos/texto,
instruções expandidas e comandos de arquivo); o pendrive guarda
só os arquivos.

Imagem vigente na
[release v0.08](https://github.com/softwaremhacker-commits/mc-1000-life/releases/tag/v0.08):
`MC1000_ROM_C.bin`, 524.288 B, CRC32 `6b6236da`.

As ROMs A, B e C têm as mesmas instruções BASIC (mesmos tokens,
sintaxe e semântica), com limitações só em função do hardware, e
os endereços e valores em RAM lidos por `PEEK` são iguais nas
ROMs A, B, C e na original. Os comandos novos `CIRCLE`, `HGR2`,
`COLOR2`, `INPUT$` e `PUT$` sinalizam `?FUNCAO INVALIDA` até a
escrita gráfica ser habilitada pelo `COLUMN` ou pelo `GR6`
(estado em `GFXACT`, lido por `PEEK(257)`).

Manual: `manuais/MANUAL-ROM-C-PEN1000.md` (também como asset da
release v0.08).

Preparado por Marcelo Coelho Silva.
