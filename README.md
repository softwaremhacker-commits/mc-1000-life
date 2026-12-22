# MC 1000 Life

Projetos de Marcelo Coelho Silva para o CCE MC-1000, reunidos em um único repositório.

## Projetos

- **rom-a/** — MC-1000A: ROM interna corrigida e ampliada (16 KB, fita), com gráficos, `CIRCLE`, `BEEP`/`NOBEEP`, `INKEY$`, inteiros exatos via `CLEAR2` e modos de texto via `COLUMN`, sem sacrificar comandos originais. Imagem vigente `MC1000_ROM_A.zip`, CRC32 `789a3f30`, na [release v0.07](https://github.com/softwaremhacker-commits/mc-1000-life/releases/tag/v0.07).

- **rom-b/** — MC-1000B: ROM paginada da PL48 (chip de 64 KiB, 4 bancos), totalmente compatível com software da ROM A, com SD, RS-232, Centronics e teclado PS/2. Imagens vigentes `pl48-27c512.bin` (CRC32 `0a95fdd2`, cristal UART de 1,8432 MHz) e `pl48-rom-b.bin` (CRC32 `5ca334b2`, placa rev C, 11,0592 MHz), na release v0.07.

- **pl48/** — Placa de expansão PL48 rev C (140 × 105 mm, 2 camadas, componentes soldáveis à mão): 48 KB de RAM, ROM B, microSD via CH376S, RS-232 DB9, Centronics DB25 e PS/2. O pacote de fabricação rev C está na [release v0.07](https://github.com/softwaremhacker-commits/mc-1000-life/releases/tag/v0.07); ver `pl48/README.md`.

- **tub1000/** — TUB1000: conversor de teclado USB para a porta PS/2 da PL48, com placa RP2040 em formato Pico e firmware aberto ps2x2pico (No0ne, MIT), sem mudar a ROM B. Manual de montagem, diagrama de ligação e programa de teste na pasta; PDF na [release v0.06](https://github.com/softwaremhacker-commits/mc-1000-life/releases/tag/v0.06).

- **emu1000/** — EMU1000 0.01: simulador do MC-1000 para Windows 32 bits, em velocidade real, com fita em WAV, joystick, som pelo Windows e as expansões IP1000, EM1000 e PL48 com liga/desliga próprio.

- **zx-uno-mc1000/** — ZX-Uno MC 1000: core FPGA para o ZX-Uno (Spartan-6 LX9) rodar o MC-1000, com ROM A embutida, vídeo MC6847, AY-3-8910, teclado PS/2, joystick DB9 e fita pela entrada EAR.

- **literatura/** — Coleção de obras novas e originais para o MC-1000 com a ROM A: manuais e curso de BASIC, dicionário de comandos, coletâneas de jogos e programas, aplicações, desenhos e cursos de Assembly/linguagem de máquina Z80, com fontes editáveis e PDFs em Release.

Cada pasta traz fontes, imagens vigentes, manuais e anexos do respectivo projeto.

Preparado por Marcelo Coelho Silva
