# ROM T — MC-1000T (Turbo)

A ROM T é uma ROM A otimizada de 16 KiB (`$C000–$FFFF`), sem
payload e com somente algumas instruções novas em relação à
original de fábrica. O banner exibido é `MC-1000T` + versão; o
endereço da string não é garantido nesta ROM (`PEEK(54601)` não
serve como detecção da variante), embora nesta imagem ele ainda
esteja em `$D542`. A tabela jumper ampliada da ROM A é mantida:
33 vetores originais em `$C000–$C060` mais os 6 novos da A em
sequência em `$C063–$C072`, com as convenções da A.

Imagem vigente na
[release v0.08](https://github.com/softwaremhacker-commits/mc-1000-life/releases/tag/v0.08):
`MC1000_ROM_T.bin`, 16.384 B, CRC32 `b909b304`
(`MC1000_ROM_T.zip`, 13.642 B, CRC32 `98bfd181`).

Os comandos novos `CIRCLE`, `COLOR2` e `HGR2` dão `?FC` até o
`GR6` residente habilitar a escrita gráfica — na T não há
`COLUMN`, e o `GR6` é o único ativador (estado em `GFXACT`,
lido por `PEEK(257)`). Em `FAST`, a varredura de teclado no laço
de comandos é rareada 1 em 8.

Documentos nesta pasta:

- `manuais/manual-basic-mc1000t.md` — manual do BASIC da ROM T
  (também como asset da release v0.08).
- `CONTRATO.md` — contrato de comportamento vigente da ROM T.

Preparado por Marcelo Coelho Silva.
