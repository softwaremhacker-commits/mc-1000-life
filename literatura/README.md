# Literatura — obras para o MC-1000 com a ROM A

Coleção de obras novas e originais em português brasileiro, escritas para
o CCE MC-1000 com a ROM A (MC-1000A): manuais de BASIC, dicionário de
comandos, coletâneas de programas e jogos, aplicações, desenhos e
cursos de Assembly/linguagem de máquina Z80.

Preparado por Marcelo Coelho Silva

## Como a coleção é organizada

- `obras/` — fonte editável de cada obra (Markdown), com as listagens
  também em arquivos próprios (`.bas`, `.asm`) quando a obra é uma
  coletânea.
- `catalogo.md` — os 16 títulos da coleção e o estado de cada um.
- Os PDFs de cada obra pronta são distribuídos como anexos de Release
  do repositório; a fonte em `obras/` é a versão editável.

## Regras das listagens

- Tudo roda só com a ROM A e a própria fita: nada de payload — sem
  `CLEAR2`, sem `COLUMN 80`/`COLUMN 32` e sem variáveis `AB%`/`AB!`.
- Os recursos da ROM A entram onde melhoram o programa: `GR6`,
  `COLOR2`, `HGR2`, `CIRCLE X,Y,R` e `BEEP`/`NOBEEP`, declarados em
  cada listagem que os usa.
- BASIC sempre listável; rotinas Z80 comentadas, com a interface de
  registradores declarada.
