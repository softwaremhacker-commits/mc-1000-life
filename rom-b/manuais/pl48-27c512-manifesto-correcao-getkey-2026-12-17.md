# Manifesto — correção da ROM B (GETKEY/mailbox, AY, cassete) — 2026-12-17

Imagem vigente: `pl48-27c512.bin`, 65.536 bytes, CRC32 `5799d0c8`
(anterior: `6e01dfb9`). Por banco: `6e925058`, `6acd2508`,
`a27b4f48`, `85253b76`. Livres nos bancos 1–3: 36.509 bytes.
Banco 0 avulso: `mc1000b-inc.zip` / `mc1000b-inc.bin` atualizados
pelo mesmo build. ROM A inalterada.

## O que mudou

1. **GETKEY/mailbox (defeito principal).** `$C31B` agora salta para
   um trampolim em `$E971` que grava `IOFUNC=$FF` (`$02D1`) antes
   do stub da mailbox. Antes, após uma função de E/S com o editor
   PS/2 desligado, a próxima tecla repetia a função anterior
   (`PR#1` imprimia em loop; `PR#5`/`INP`/`OUT` travavam o
   editor). A semântica documentada da mailbox não muda: quem
   chama pela USR continua escrevendo a função em 721.
2. **Boot frio.** O `init_handler` (banco 1) inicializa
   `IOFUNC=$FF` explicitamente; a ROM B não depende mais de a RAM
   ligar com `$FF`. Validado com RAM zerada e com RAM em `$A5`.
3. **Seleção do AY / varredura.** A escrita da linha de varredura
   no registrador 14 do AY virou atômica (trampolim em `$E979`,
   `DI`…`EI`, como o `$C465` original fazia na varredura). A IRQ
   de música continua terminando com a seleção em 7 — a seleção
   não é legível no hardware, portanto não há como restaurá-la;
   as sequências AY da ROM que importam (varredura, leitura do
   registrador 15, bip, cassete sob `DI`) estão protegidas.
   Sequências AY de programa do usuário continuam precisando de
   `DI`, como no original. A ROM A mantém a varredura sem essa
   atomicidade; o EMU1000 preserva a seleção através da IRQ por
   ela e por sequências do usuário.
4. **Calibração de cassete.** Janela do pulso curto alargada de
   16–33 para 16–39 contagens (calibração em `$C258` e
   sincronismo do byte em `$FC80`). A contagem nominal do pulso
   curto do próprio `SAVE` é 32–35, ou seja, a janela anterior
   rejeitava parte dos pulsos legítimos. Formato de fita, limiar
   calibrado pela fita e janela do pulso longo inalterados.
   Fitas da ROM A carregam na B; a ROM A mantém a janela antiga,
   e o ajuste de velocidade do player do EMU1000 continua
   existindo por ela.

## Testes

- Suítes da ROM B verdes: 93/93, 31/31, 131/131, 63/63, 55/55,
  64/64 (INP/OUT/WAIT), 47/47 (PR#5), 10/10, 30/30.
- EMU1000 sem o contorno do GETKEY no simulador: suíte 34/34 e
  regressão nova 8/8 (`tests/test_rom_b_fix.c`): boot com RAM
  `00` e `A5`, editor após `PR#1` e após `INP`/`OUT` −1/−2,
  digitação longa com IRQ de música e `SAVE`/`LOAD` de fita na
  velocidade nominal com `tape_speed=1` (sem ajuste do player).
- Reprodução prévia sem nenhum contorno do simulador confirmou os
  defeitos na imagem anterior (editor travado após E/S e fita
  nominal rejeitada).

## Arquivos atualizados

- `your_files/pl48-27c512.bin`, `mc1000b-inc.bin`, `mc1000b-inc.zip`
- `your_files/manual-basic-mc1000b-incorporada.md/.pdf` (CRCs e
  bytes livres; 90 páginas)
- `your_files/emu1000-0.01.zip` (408.424 bytes): ROM B nova em
  `rom-b/`, `emu1000.exe` recompilado sem o contorno do GETKEY
  (PE32 i386, 327.637 bytes, CRC32 `fba8831f`), manual de
  utilização atualizado (MD+PDF) e `LEIAME.md` com manifesto.
- Fontes: `projects/pl48-incorporada/build_inc.py`,
  `bootstrap_inc.asm`, `test_inc2.py`;
  `projects/emu1000/src/machine.c`,
  `projects/emu1000/tests/test_rom_b_fix.c`.

Ressalva: validação em emulador/simulador; hardware real da PL48
confirma na bancada. O link direto novo do zip depende de
aprovação do upload (a tentativa expirou sem aprovação).
