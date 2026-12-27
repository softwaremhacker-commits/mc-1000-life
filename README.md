# MC 1000 Life

Projetos de Marcelo Coelho Silva para o CCE MC-1000, reunidos em um único repositório.

## ROMs — release v0.07

As imagens vigentes das ROMs A, B, C e T, as fitas de payload da
ROM A e os manuais em PDF estão na
[release v0.07](https://github.com/softwaremhacker-commits/mc-1000-life/releases/tag/v0.07)
(rodada de 27/12/2026):

- **ROM A** — `MC1000_ROM_A.zip`, 13.771 B, CRC32 `83f54f8e`
  (binário de 16 KiB: `mc1000a-coluna-sem-usr-16k.bin`, CRC32
  `c4ae2b2b`).
- **ROM B** — `pl48-rom-b-512k.bin`, 524.288 B, CRC32 `b64a04d1`
  (flash de 512 KiB da PL48).
- **ROM C** — `mc1000c-512k.bin`, 524.288 B, CRC32 `5373d16b`
  (flash de 512 KiB da PEN1000).
- **ROM T** — `mc1000t-16k.bin`, 16.384 B, CRC32 `b909b304`
  (`MC1000_ROM_T.zip`, CRC32 `eaecddfb`).

As ROMs A, B e C têm as mesmas instruções BASIC (mesmos tokens,
sintaxe e semântica), com limitações só em função do hardware; a
ROM B é totalmente compatível com o software da A, e os endereços
e valores em RAM lidos por `PEEK` são iguais nas ROMs A, B, C e na
original. A ROM T é uma ROM A otimizada, sem payload e com
somente algumas instruções novas.

## Projetos

- **rom-a/** — MC-1000A: ROM interna corrigida e ampliada (16 KiB, fita), com gráficos, `CIRCLE`, `BEEP`/`NOBEEP`, `INKEY$`, inteiros exatos via `CLEAR2` e modos de texto via `COLUMN`, sem sacrificar comandos originais. Manuais em `rom-a/manuais/`; imagem vigente na release v0.07 (acima).

- **rom-b/** — MC-1000B: ROM da PL48 na flash de 512 KiB (32 bancos), totalmente compatível com software da ROM A, com pendrive e tudo residente nas páginas da flash. Manuais em `rom-b/manuais/`; imagem vigente na release v0.07 (acima).

- **rom-c/** — MC-1000C: ROM da PEN1000, residente na flash de 512 KiB da placa externa de pendrive, que assume o lugar da ROM interna ao ligar. Manual em `rom-c/manuais/MANUAL-ROM-C-PEN1000.md`; imagem vigente na release v0.07 (acima).

- **rom-t/** — MC-1000T (Turbo): ROM A otimizada de 16 KiB, sem payload. Manual em `rom-t/manuais/manual-basic-mc1000t.md` e contrato em `rom-t/CONTRATO.md`; imagem vigente na release v0.07 (acima).

- **roms/** — referência comum das ROMs: rotinas fixas e variáveis do sistema em `roms/rotinas-e-variaveis-rom-mc1000.md`.

- **pl48/** — Placa de expansão PL48 vigente: placa única de 100×80 mm em 4 camadas, com flash de 512 KiB, pendrive e modos de 48/64 KiB de RAM. Ver `pl48/README.md`.

- **tub1000/** — TUB1000: conversor de teclado USB para a porta PS/2 da PL48, com placa RP2040 em formato Pico e firmware aberto ps2x2pico (No0ne, MIT), sem mudar a ROM B. Manual de montagem, diagrama de ligação e programa de teste na pasta; PDF na [release v0.06](https://github.com/softwaremhacker-commits/mc-1000-life/releases/tag/v0.06).

- **emu1000/** — EMU1000 0.01: simulador do MC-1000 para Windows 32 bits, em velocidade real, com fita em WAV, joystick, som pelo Windows e as expansões IP1000, EM1000 e PL48 com liga/desliga próprio.

- **zx-uno-mc1000/** — ZX-Uno MC 1000: core FPGA para o ZX-Uno (Spartan-6 LX9) rodar o MC-1000, com ROM A embutida, vídeo MC6847, AY-3-8910, teclado PS/2, joystick DB9 e fita pela entrada EAR.

- **literatura/** — Coleção de obras novas e originais para o MC-1000 com a ROM A: manuais e curso de BASIC, dicionário de comandos, coletâneas de jogos e programas, aplicações, desenhos e cursos de Assembly/linguagem de máquina Z80, com fontes editáveis e PDFs em Release.

Cada pasta traz fontes, manuais e anexos do respectivo projeto; as imagens vigentes das ROMs ficam na release v0.07.

Preparado por Marcelo Coelho Silva.
