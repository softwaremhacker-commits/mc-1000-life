# Manifesto — PL48 / ROM B: INP/OUT -1/-2 e WAIT com tempo (2026-12-17)

`INP(-1)`/`OUT -1,v` = RS-232, `INP(-2)`/`OUT -2,v` = PS/2,
`WAIT porta,mascara[,xor[,tempo]]` com resultado em
`PEEK(62)` (0 = condição, 1 = timeout). Porta positiva com
o comportamento original (ganchos RAM `$033E`/`$0306`).
Semântica completa no relatório da entrega; manual não
editado nesta frente.

## Arquivos

| Arquivo | Bytes | CRC32 | SHA-256 |
|---|---:|---|---|
| `pl48-27c512.bin` (EEPROM 27C512, 4 bancos) | 65.536 | `9efe730c` | `fc18bcdc8c81d4dc67e8a42d874cfee23526e3cde5c6a3a4a41ccce3dcd25049` |
| `mc1000b-inc.bin` (banco 0) | 16.384 | `34acf5f9` | `895b130ca37ced89e2cd6ab3202a8506d0cdaaa985ba9b179eb6e88594f740c5` |
| `mc1000b-inc.zip` (`mc1000.ic12` + `mc1000.ic17`, metades do banco 0) | 13.429 | — | — |

Substitui a imagem anterior `pl48-27c512.bin` CRC32
`f854b6fe`. Bancos: 0 `34acf5f9`, 1 `da2d92b9`,
2 `a0f6236b` (inalterado), 3 `85253b76` (inalterado).
Mudanças: ganchos gate em `$E959`/`$E965`/`$E96B` (banco 0,
resto das áreas livre `$FF`: 6 + 22 B), handler na E/S do
banco 1 (+652 B: 2.322 → 2.974 B, `$C000-$CB9D`) e boot
frio zerando `PEEK(62)`/63 no bootstrap (+3 B: 591 → 594).

## Ocupação

Residente banco 0: 779/820 B (inalterado); bloco comum
`$FF9F-$FFFF` 95/97 B, idêntico nos 4 bancos. Livres para
rotinas novas: banco 1 11.500 B, banco 2 11.311 B,
banco 3 13.932 B — total 36.743 B (antes 37.398 B).

## Testes (emulador, ROM real)

- Novo `test_inpwait_inc.py`: 64/64 — regressão porta
  positiva, serial/PS2 enviar/receber, sem dado = -1,
  `?PI` em -3, WAIT com/sem tempo nos dois desfechos,
  `PEEK(62)`, tempos medidos em T-states (~1,015 s p/ 1 s),
  CLEAR2, editor PS/2, warm/DEBUG.
- `test_inc.py` 93/93, `test_inc2.py` 31/31,
  `test_expr_inc.py` 63/63, `test_regressao_inc.py` 30/30,
  `test_beep_inc.py` 55/55, `test_tokens_inc.py` 131/131,
  `test_clear2prog_inc.py` 10/10, `pl48-io/test_io.py` 57/57.

Fontes alteradas: `pl48-io/io_inc.asm` (handler),
`bootstrap_inc.asm` (boot frio zera 62/63), `build_inc.py`
(ganchos), `test_inc2.py` (offsets livres), novo
`test_inpwait_inc.py` — em `~/workspace/projects/`.
