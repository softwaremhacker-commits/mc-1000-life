# MC 1000 Life

Projetos de Marcelo Coelho Silva para o CCE MC-1000, reunidos em um único repositório.

## Projetos

- **rom-a/** — MC-1000A: ROM interna corrigida e ampliada (16 KB, fita), com gráficos, `CIRCLE`, `BEEP`/`NOBEEP`, inteiros exatos via `CLEAR2` e modos de texto via `COLUMN`, sem sacrificar comandos originais.
- **rom-b/** — MC-1000B: ROM paginada da PL48 (chip de 64 KiB, 4 bancos), totalmente compatível com software da ROM A, com SD, RS-232, Centronics e teclado PS/2.
- **pl48/** — Placa de expansão PL48 compacta (140 × 105 mm, 2 camadas, SMD soldável à mão): 48 KB de RAM, ROM B em soquete, microSD via CH376S, RS-232 DB9, Centronics DB25 e PS/2.
- **emu1000/** — EMU1000 0.01: simulador do MC-1000 para Windows 32 bits, em velocidade real, com fita em WAV, joystick, som pelo Windows e as expansões IP1000, EM1000 e PL48 com liga/desliga próprio.
- **zx-uno-mc1000/** — ZX-Uno MC 1000: core FPGA para o ZX-Uno (Spartan-6 LX9) rodar o MC-1000, com ROM A embutida, vídeo MC6847, AY-3-8910, teclado PS/2, joystick DB9 e fita pela entrada EAR.
- **literatura/** — Coleção de obras novas e originais para o MC-1000 com a ROM A: manuais e curso de BASIC, dicionário de comandos, coletâneas de jogos e programas, aplicações, desenhos e cursos de Assembly/linguagem de máquina Z80, com fontes editáveis e PDFs em Release.

Cada pasta traz fontes, imagens vigentes, manuais e anexos do respectivo projeto.
