# Correção: funções de string após o CLEAR2 — ROM A e ROM B (17/12/2026)

## Defeito
Após o `CLEAR2` (inteiros `AB%`/`AB!` ativos), funções que devolvem
string quebravam: na ROM B, `PRINT STR$(42)` imprimia e não voltava
ao prompt (idem `CHR$`, `LEFT$`, `MID$`, `RIGHT$`); na ROM A,
`CHR$(66)` devolvia o byte 0.

## Causa raiz
- **ROM B:** o `func_entry` do banco 3 inseria um frame do gate sobre
  a pilha original do despacho de funções; `STR$`/`CHR$` fazem
  `POP BC` e `LEFT$`/`RIGHT$`/`MID$` fazem `EX (SP),HL`, pegando o
  retorno do gate, e o finalizador `$E714` retornava para endereço
  errado (PC=`$0000`).
- **Ambas:** a exceção de conversão int→float do `func_tramp`
  (índices 12/13 e ≥16) deixava o FAC inteiro cru para `CHR$`/`SIN`/
  `TAN`; e o `TYPE` não virava 1 na saída de função de string,
  quebrando concatenação, `LEN(STR$(...))` e relacionais.

## Correção
- ROM B: `func_entry` descarta o frame do gate e o retorno `$E3D3`;
  `func_tramp` reescrito (promove `SIN`/`TAN`/`CHR$`, `STR$` exato,
  `TYPE=1` via `str_type_tramp` em `$F6C1`, banco 0).
- ROM A: payload INT32 com `func_tramp` corrigido (mesmo tamanho,
  1908 B) e `str_type` de 7 B em `$F8A0` chamado do finalizador de
  string; residente 1.444/1.486 B, folga 42 B. Fitas de inteiros
  regeneradas (checksum novo).

## Imagens vigentes (CRC32)
- ROM A `mc1000a-coluna-sem-usr.zip` (nome atual do arquivo: `MC1000_ROM_A.zip`): `65ca141c` (ic17 `023fd4a7`,
  ic12 `0d6c331b`); fita inteiros `.cas` `0dbbdb4c`, `.wav`
  `e2b6b399`, `-normal.wav` `a236279b`.
- ROM B `pl48-27c512.bin`: `c29d2f5c`; bancos `9a283fc4`,
  `c883bdfb`, `0035d7bb`, `a5324db2`; 36.476 B livres nos bancos
  1–3; `FRE(0)` com `CLEAR2` = 47.370.
- EMU1000 0.01 `emu1000-0.01.zip`: `57306f44`, com as ROMs e fitas
  novas no pacote.

## Testes
- ROM A: nova `test_string_funcs.py` 59/59; suítes 122+45+26+108+
  47+128+147 verdes.
- ROM B: nova `test_strfunc_inc.py` 49/49; total 573/573 nas dez
  suítes.
- EMU1000 (Linux, imagens novas): 34/34.

## Achado fora do escopo (decisão pendente)
Laço longo com `STR$` em `FOR I%` trava na coleta de lixo quando o
espaço de strings enche, igual nas duas ROMs (defeito pré-existente
do payload de inteiros); não corrigido para não divergir A/B sem
decisão.
