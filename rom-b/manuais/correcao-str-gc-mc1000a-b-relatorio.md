# Correção da trava do `STR$` nas ROMs MC-1000A e MC-1000B

Preparado por Marcelo Coelho Silva

## Reprodução nas imagens anteriores

Após `CLEAR2`, nas duas variantes, o programa abaixo travava na coleta de lixo quando o espaço de strings enchia:

```basic
FOR I%=1 TO 200:A$=STR$(I%):NEXT:PRINT "FIM";A$
```

Na ROM A anterior, o PC permanecia na varredura de variáveis simples do coletor, em torno de `$E796–$E7A7`, com `FRETOP=$37FF`, mesmo com orçamento ampliado de execução no emulador. Na ROM B anterior ocorria a mesma trava, com `FRETOP=$BEFF`. O controle equivalente com variável de ponto flutuante concluía.

Também foi confirmado um segundo sintoma nas imagens anteriores: variáveis simples de string podiam ser ignoradas pelo coletor e ter seus dados sobrescritos durante a compactação. Por exemplo, `EE$="HELLO"` podia deixar de conter `HELLO` após um laço longo com `STR$`, embora `LEN(EE$)` continuasse igual a 5.

## Causa raiz

O gancho `gc_simple`, chamado em `$E7A4`, recebia `HL` apontando para o valor da variável e `A` contendo o primeiro byte codificado do nome. A implementação anterior, porém:

1. testava o bit 7 do byte baixo do **valor**, e não o tipo codificado no nome;
2. destruía as flags das quais o tratador original de descritores em `$E7D8` depende;
3. ao tentar pular uma variável inteira, avançava 5 bytes a partir do valor, em vez de 4, desalinhando a varredura de variáveis de 6 bytes.

Assim, um inteiro de 16 bits cujo byte baixo fosse maior ou igual a 128 — por exemplo, `I%` ao cruzar 128 ou `CC%=200` — fazia a varredura perder o alinhamento e não alcançar exatamente `ARYTAB`, produzindo o laço infinito. Variáveis simples de string com comprimento menor que 128 eram puladas sem registrar o descritor, permitindo a corrupção observada. Variáveis inteiras de 32 bits também podiam cair indevidamente no caminho de descritor de string.

## Correção

A nova rotina `gc_simple`, idêntica na lógica das ROMs A e B:

- usa o sinal de `A` para distinguir ponto flutuante/inteiro de 16 bits de string/inteiro de 32 bits;
- examina o bit 7 do segundo byte codificado do nome para reconhecer inteiro de 32 bits;
- pula exatamente os 4 bytes do valor quando não há descritor de string;
- preserva o sinal negativo ao entrar no tratador original `$E7D8` para variáveis simples de string.

Na ROM B, a entrada no tratador original é feita descartando o frame do gate entre bancos, para que a manipulação de pilha de `$E7D8` opere sobre a pilha original do coletor. Sem isso, o frame do gate corrompia o retorno.

Durante a validação foi encontrado e corrigido também um defeito preexistente específico da ROM B: após `CLEAR2`, qualquer acesso a elemento de array podia ir para `PC=$0000`. A rotina `offset_scale` desempilhava a base do array, mas recebia o frame do gate no topo da pilha e retornava no banco errado. A correção descarta esse frame, replica o comportamento de `$E600` (`DE` = endereço do elemento e `HL=($03B1)`) e retorna ao chamador no banco 0 por `gate_tail`.

Nenhum token ou comando original foi alterado.

## Imagens corrigidas e CRC32

### ROM A

- `mc1000a-coluna-sem-usr.zip` — CRC32 `72fcbf19`
  - `mc1000.ic12` — CRC32 `bb14d12a`
  - `mc1000.ic17` — CRC32 `023fd4a7` (inalterado)
- Fita de inteiros regenerada:
  - `inteiros-mc1000a.cas` — CRC32 `ff7f098a`
  - `inteiros-mc1000a.wav` — CRC32 `2444c195`
  - `inteiros-mc1000a-normal.wav` — CRC32 `90086210`

O payload de inteiros da ROM A passou de 1.908 para 1.916 bytes, ainda cabendo em `$3800–$3F7C`, com 132 bytes de folga até `$4000`. Na ROM residente, apenas a palavra de comprimento da imagem mudou; a folga residente permanece de 42 bytes fragmentados.

### ROM B / PL48

- `pl48-27c512.bin` — CRC32 `94933eb8`
  - banco 0 — CRC32 `97786c9e`
  - banco 1 — CRC32 `e7e61683`
  - banco 2 — CRC32 `2f507cc3`
  - banco 3 — CRC32 `75e76e8a`

O código de inteiros no banco 3 passou a ocupar 2.407 bytes. Restam 13.880 bytes livres no banco 3 e 36.457 bytes livres somando os bancos 1–3.

## Validação em emulador

O teste dedicado de coleta de lixo e compatibilidade passou **16/16**, incluindo, nas ROMs A e B:

- `FOR I%=1 TO 1000:A$=STR$(I%):NEXT` concluindo com `FIM 1000`;
- preservação simultânea de `CC%=200`, `DD!=70000` e `EE$="HELLO"` após 500 iterações com `STR$`;
- preservação de elementos de arrays `A%`, `B!` e `C$` após 500 iterações com `STR$`;
- laço de 500 iterações com variável de ponto flutuante concluindo normalmente.

Suítes de regressão:

- ROM A: payload 47/47; CLEAR2 128/128; coluna sem USR 122/122; beep 45/45; DEBUG 26/26; tokens 108/108; funções de string 59/59.
- ROM B: principal 93/93; complementar 31/31; beep 55/55; programa com CLEAR2 10/10; expressões 63/63; INP/WAIT 64/64; PR#5 47/47; regressão 30/30; funções de string 49/49; tokens 131/131 — total 573/573.

## Compatibilidade de `PEEK`

Nas ROMs A e B corrigidas:

- no boot, `PEEK(244)=1`;
- após `NOBEEP`, `PEEK(244)=0`;
- `CHR$(7)` emite o sino nos dois estados e não altera `PEEK(244)`;
- após `BEEP`, `PEEK(244)=1`.

Na ROM original, o boot apresentou `PEEK(244)=0` e `PEEK(240..243)=[0,0,0,0]`. Na ROM A, `PEEK(240..243)` também permaneceu `[0,0,0,0]` no boot. A ROM original não possui `BEEP`/`NOBEEP`; portanto, a conferência nela limita-se aos valores iniciais observados.

## Limites da validação

A validação foi feita somente no ambiente de emulação Z80 dos projetos. Na ROM A, a fita foi simulada no nível do núcleo do emulador. Não houve teste em hardware real nem afirmação de teste no MAME4droid. As imagens corrigidas ainda não foram publicadas no GitHub; publicação e eventual atualização de pacotes que incorporam as ROMs dependem de aprovação expressa.
