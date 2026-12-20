# Literatura — BASIC e Assembler Z80 da linha ZX81 no Brasil

Bibliografia de referência dos livros brasileiros de BASIC Sinclair e de
Assembler/linguagem de máquina Z80 mais difundidos na época dos clones
nacionais do ZX81 (TK82C, TK83, TK85, CP 200 e compatíveis), organizada para
apoiar conversões para o CCE MC-1000 com a ROM A (MC-1000A).

Preparado por Marcelo Coelho Silva

## O que há nesta pasta

- `catalogo.md` — os 16 títulos, com autor/editora/ano quando conhecidos,
  onde cada obra está catalogada em acervos de preservação e o estado da
  conversão para o MC-1000.
- `guia-conversao-rom-a.md` — guia original de conversão: como adaptar
  listagens BASIC Sinclair e rotinas Z80 dos livros para a estrutura do
  MC-1000 com ROM A, sem payload de fita.
- `basic/` e `assembler-z80/` — fichas por área, com a ordem sugerida de
  conversão livro a livro.
- `conversoes-mc1000/` — destino das conversões (listagens `.bas` e fitas
  WAV/CAS) à medida que forem feitas e aprovadas.

## Sobre os PDFs dos livros

Os livros são obras brasileiras dos anos 1980 ainda protegidas por direitos
autorais. Por isso esta pasta **não redistribui os PDFs integrais** das
obras: ela registra a bibliografia, aponta os acervos de preservação onde
cada título está catalogado (Spectrum Computing/ZXDB, Sinclair Library,
World of Spectrum, Datassette, archive.org) e guarda o material original
de conversão. Cópias de estudo obtidas nesses acervos ficam fora do
repositório público.

Se um título vier a ser liberado pelos detentores de direitos, ou se for
fornecida uma digitalização própria com autorização de publicação, o PDF
normalizado entra como anexo de Release, com a fonte registrada no
catálogo — sem alterar o conteúdo da obra além da conversão de formato.

## Regras das conversões para o MC-1000 (ROM A)

- Usar `GR6`, `COLOR2`, `HGR2`, `CIRCLE X,Y,R` e `BEEP`/`NOBEEP` onde
  melhorarem o programa original.
- **Sem payload:** nada de `CLEAR2` (logo, nada de inteiros `AB%`/`AB!`)
  nem de `COLUMN 80`/`COLUMN 32`. Cada programa roda só com a ROM A e a
  própria fita.
- BASIC listável, com fita WAV/CAS; adaptações declaradas por programa.
- Rotinas assembler Z80 adaptadas e comentadas para o MC-1000 onde fizer
  sentido, sem copiar listagens extensas das obras.
