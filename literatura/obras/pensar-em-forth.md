# Pensar em FORTH

Tradução integral de *Thinking Forth — A Language and Philosophy for
Solving Problems*, de Leo Brodie (1984, edição eletrônica de 2004),
adaptada com notas ao MCS-FORTH do MC-1000.

© 1984, 1994 e 2004 Leo Brodie. Licença Creative Commons
Atribuição-NãoComercial-CompartilhaIgual 2.0 (CC BY-NC-SA 2.0): esta
tradução é obra derivada distribuída sob a mesma licença, sem uso
comercial, com atribuição ao autor original. Notas de adaptação ao
MCS-FORTH aparecem entre colchetes.

Preparado por Marcelo Coelho Silva.

---

# PENSANDO EM FORTH

## Uma linguagem e filosofia para resolver problemas

Leo Brodie

Inclui entrevistas com o inventor do Forth, CHARLES H. MOORE, e outros pensadores do Forth

Com ilustrações do autor

© 1984, 1994 e 2004 por Leo Brodie, versão 2.0-pre1

### Attribution-NonCommercial-ShareAlike 2.0

Você é livre:

- para copiar, distribuir, exibir e executar a obra
- para criar obras derivadas

Nas seguintes condições:

**Atribuição.** Você deve dar crédito ao autor original.

**Não comercial.** Você não pode usar esta obra para fins comerciais.

**Compartilha igual.** Se você alterar, transformar ou construir sobre esta obra, só poderá distribuir a obra resultante sob uma licença idêntica a esta.

- Para qualquer reutilização ou distribuição, você deve deixar claros aos outros os termos de licença desta obra.
- Qualquer uma dessas condições pode ser dispensada se você obtiver permissão do detentor dos direitos autorais.

Seu uso justo (*fair use*) e outros direitos não são afetados de forma alguma pelo acima. Este é um resumo legível por humanos do Código Legal (a licença completa).

Você pode baixar a versão eletrônica em http://thinking-forth.sourceforge.net/

ISBN 0-9764587-0-5

Leo Brodie pensa profissionalmente sobre desenvolvimento de software desde 1980, quando ingressou na Forth, Inc. como redator técnico. Também atuou como consultor, autor, desenvolvedor e gerente de programas para empresas como IBM, NCR, Digalog Corp., Microsoft e Real Networks. É também proprietário da Punch & Brodie Productions, que ocasionalmente fornece personagens de marionetes para vídeos corporativos e reuniões de empresas. É casado e pai de três filhos. Também escreveu *Starting Forth* (Prentice-Hall, 1981).

> É impossível dissociar a linguagem da ciência ou a ciência da linguagem, porque toda ciência natural envolve sempre três coisas: a sequência de fenômenos sobre a qual a ciência se baseia, os conceitos abstratos que trazem esses fenômenos à mente e as palavras nas quais os conceitos são expressos. Para evocar um conceito, é necessária uma palavra; para retratar um fenômeno, é necessário um conceito. Os três espelham uma única e mesma realidade.
>
> — Antoine Lavoisier, 1789

## PREFÁCIO À EDIÇÃO ANS FORTH

O *Thinking Forth* original de 1984 parece um pouco datado hoje. Muita coisa aconteceu com o Forth nos últimos 20 anos, desde que este livro foi publicado pela primeira vez. Uma das mais importantes é o padrão ANS Forth, de 1994. Diferentemente dos padrões Forth anteriores, ele forneceu a abstração necessária para o tamanho da palavra da máquina e para os métodos de compilação. Poucos Forths hoje ainda são de código encadeado indireto (*indirect threaded code*), e menos ainda são sistemas de 16 bits.

O que também mudou foi o estilo de codificação. Os programas Forth raramente são escritos todos em maiúsculas hoje em dia. Como outras linguagens que começaram com palavras-chave em maiúsculas, o resultado são sistemas insensíveis a maiúsculas/minúsculas — pelo menos para o subconjunto ASCII do conjunto de caracteres. [No MCS-FORTH do MC-1000, a tela de texto e o prompt seguem esse mesmo uso interativo.]

As telas (*screens*) não são mais a forma dominante de guardar fontes. Os sistemas de desenvolvimento Forth costumam ser hospedados em um sistema operacional moderno (grande), e a maioria das pessoas guarda seus fontes em arquivos. [No MCS-FORTH, o equivalente prático são os arquivos em pendrive/MSC-DOS e as telas de texto do MC-1000.]

Os sistemas operacionais agora fornecem aos programas serviços que não eram possíveis há 20 anos, e os sistemas Forth modernos precisam ser capazes de usá-los. Paradigmas como a programação orientada a objetos foram adotados pelo Forth.

Todas essas mudanças exigem uma reescrita deste livro. Como Leo Brodie liberou o original sob uma licença Creative Commons, isso agora é possível. Esta edição acrescenta todas as coisas que faltavam no original:

- Modificar os fontes de exemplo para que rodem em sistemas ANS Forth.
- Atualizar o estilo de codificação para a prática atual (minúsculas e coisas assim).
- Acrescentar capítulos sobre Forth e OOP, depuração em Forth e manutenção.
- Entrevistar pensadores do Forth que não tiveram chance há 20 anos.

Bernd Paysan

## PREFÁCIO À EDIÇÃO DE 2004

É uma honra me ver escrevendo um prefácio novamente, vinte anos após a publicação original de *Thinking Forth*. É gratificante saber que os conceitos aqui abordados ainda têm validade depois de tantas ondas de tecnologia terem atingido o auge de popularidade. São simplesmente conceitos de boa programação, descobertos e redescobertos por inúmeros desenvolvedores em atividade ao longo dos anos, e ganharam um toque novo de um gênio chamado Chuck Moore.

Nunca pretendi ser especialista em estudos comparativos de linguagens. Minha carreira recente concentrou-se mais em requisitos e projeto funcional do que em tecnologias de desenvolvimento. Mas, com a honra de escrever outro prefácio para este livro, vem outra oportunidade de expressar minha opinião.

No curso do projeto de aplicações para a Internet, aprendi um pouco de Java e C#. O bastante para reconhecer nelas lampejos da elegância que Chuck defendeu o tempo todo, mas sobrecarregados de bagagem. Examinei alguns dos livros recentes que descrevem padrões de projeto (*design patterns*), supondo que tratariam de projetos de código recorrentes para fenômenos do mundo real. Alguns dos padrões tratam, como o padrão controlador (*controller*), mas muitos outros, como o padrão fábrica (*factory*), tratam de problemas criados pela própria linguagem de programação.

No Prefácio de 1994, pedi desculpas porque minha rejeição da programação orientada a objetos na edição de 1984 foi um pouco exagerada. O que motivou aquele pedido de desculpas foi ter trabalhado por um tempo com um sabor orientado a objetos de Forth desenvolvido por Gary Friedlander para a Digalog Corp. Descobri que os princípios do encapsulamento podiam ser aplicados elegantemente a “objetos” Forth derivados de classes que tinham, cada uma, sua própria implementação de métodos comuns. Os objetos “sabiam” informações sobre si mesmos, o que tornava mais simples o código que os chamava. Mas esses ainda eram apenas construtos Forth, e a sintaxe ainda era Forth. Não era Java escrito em Forth. Não havia necessidade de coleta de lixo etc. Não pedirei desculpas agora pelo meu pedido de desculpas de então, mas saibam que não pretendi me vender em favor das linguagens orientadas a objetos completas.

Algumas pessoas notaram paralelos entre *Thinking Forth* e a Programação Extrema (*Extreme Programming*). Por exemplo, a ênfase no desenvolvimento iterativo, no aprimoramento incremental de código que “funciona” e em não resolver o problema além do necessário, e assim por diante.

Mas, em minha opinião, a Programação Extrema parece omitir uma etapa importante no ciclo de vida do desenvolvimento de software: o projeto do modelo conceitual. Com apenas um ou dois desenvolvedores trabalhando em um projeto, essa fase não precisa ser formalizada, porque bons desenvolvedores a fazem intuitivamente. Mas nos projetos em que tenho trabalhado, envolvendo cinco ou mais desenvolvedores, ela é crucial.

Defino o modelo conceitual como a representação de como o software parece funcionar. O modelo conceitual não é apenas uma reformulação dos requisitos. É o resultado de analisar cuidadosamente os requisitos de alto nível e abordá-los criativamente em um projeto que faça sentido para o usuário. Um exemplo é o construto “cesta de compras” em uma aplicação de comércio. O projeto conceitual forma a base para um segundo nível de requisitos e orienta os casos de uso que descrevem as interações usuário/sistema. Esse segundo nível de requisitos então orienta o projeto técnico e a implementação, ou como o software realmente funciona. O modelo conceitual é projetado colaborativamente pelo gerente de programas, pelos desenvolvedores e pelos donos do negócio.

O que li sobre Programação Extrema parece, em vez disso, supor que os requisitos orientam diretamente a implementação. Em minha carreira, gravitei para a posição de Gerente de Programas, o defensor do modelo conceitual. A maioria dos desenvolvedores de software com quem trabalhei aprecia minha atenção em definir o modelo conceitual antes de me comprometer com um projeto lógico e técnico. Mas a ironia ao comparar *Thinking Forth* com a Programação Extrema é que alguns desenvolvedores da linha XP (e que, é claro, nunca ouviram falar deste livro) nem sequer veem o valor de uma especificação!

Ah, bem.

Que a sabedoria, a diversão e o bem maior brilhem (*shine forth*) em todo o seu trabalho.

Leo Brodie

### Agradecimentos da edição de 2004

Normalmente, é aqui que o autor agradece aos que ajudaram com o livro. Neste caso, é o contrário. Todo este projeto foi concebido, executado e concluído por um grupo inspirado de pessoas, sem incentivo nem assistência significativa minha.

Por essa razão, pedi-lhes que descrevessem suas contribuições com suas próprias palavras:

John R. Hogerhuis:

> Entrei em contato com Leo Brodie para discutir as condições sob as quais ele estaria disposto a permitir a republicação de *Thinking Forth*, em formato eletrônico, sob uma licença de conteúdo aberto. Adquiri um exemplar da edição de 1984, cortei a encadernação e o digitalizei. Depois fiz uma prova de conceito e compus o primeiro capítulo do livro em LyX.
>
> Acabou sendo muito mais trabalho do que eu tinha tempo de fazer sozinho (tenho mais ambição do que bom senso às vezes, como minha esposa atestará), então solicitei ajuda da comunidade Forth em comp.lang.forth. A efusão de apoio, baseada no amor por este livro, foi tão tremenda que descobri — depois de dividir o trabalho e estabelecer as regras básicas (manter a versão de 1984, usar LATEX como linguagem de composição, e os direitos autorais tinham de ser cedidos a Leo Brodie) — que, quanto mais eu saía do caminho e evitava ser um gargalo, mais rápido o trabalho se juntava.
>
> Também fiz OCR de todas as páginas em algum momento usando a ferramenta Transym OCR (outros usaram a mesma ferramenta em seu esforço de transcrição) e fiz a passagem de limpeza/vetorização nas imagens do Capítulo Três.

Bernd Paysan:

> Montei a infraestrutura. Consegui a aprovação do projeto pelo Sourceforge, montei o CVS, listas de discussão e acrescentei desenvolvedores. A aprovação, apesar da licença não comercial, deve-se a Jacob Moorman, que conhecia este livro (“apesar das limitações de uso, recomendo a aprovação; este é um recurso único e excelente sobre Forth”). A aprovação propriamente dita foi processada por David Burley.
>
> Como guru do LATEX, criei a maior parte do arquivo de estilo e limpei a maior parte das submissões para que funcionassem com o arquivo de estilo.
>
> Limpei imagens, restaurando meios-tons e removendo retícula conforme necessário. Traduzi figuras não desenhadas à mão para LATEX.*

Andrew Nicholson:

- extraiu, girou e converteu as imagens digitalizadas do Capítulo Um, Capítulo Dois, Capítulo Sete e Capítulo Oito em PNGs e acrescentou as imagens nos lugares corretos.
- transcreveu o Capítulo Dois do OCR para LATEX
- reconstruiu o índice de 1984
- revisou e limpou o Capítulo Um e o Capítulo Cinco
- limpou o Capítulo Seis, o Capítulo Sete e o Capítulo Oito

\* Nota de John: Acrescentarei que Bernd realmente pegou a bola e correu com ela, empregando o modelo de desenvolvimento de “Software Livre” com efeito impressionante. É claro, uma parte importante da maioria dos projetos de Software Livre é um superdesenvolvedor dedicado que abre caminho e faz uma grande porcentagem do trabalho. Bernd é esse cara.

Nils Holm:

> Transcrição/composição inicial do Capítulo Quatro, do Capítulo Sete e do Capítulo Oito

Anton Ertl:

> LATEXifiquei (compus) e fiz alguma limpeza do Capítulo Três.

Joseph Knapka:

> Transcrição do Capítulo Três

Josef Gabriel:

> Transcrevi o Capítulo Seis. Vejo minha contribuição como ajudar a transmitir o Forth a outras pessoas. Espero que as pessoas leiam “Thinking Forth” e tenham seu código mudado.

Ed Beroset:

> Compôs o epílogo e os apêndices e fez parte da codificação em LATEX.

Albert van der Horst:

> Transcreveu/fez a composição inicial do Capítulo Cinco

Steve Fisher:

> Executou o OCR do Capítulo Sete e do Capítulo Oito

A todos os acima, sou profundamente grato e honrado.

Leo Brodie
Seattle, WA
Novembro de 2004

## PREFÁCIO À EDIÇÃO DE 1994

Sinto-me honrado por o Forth Interest Group estar reimprimindo *Thinking Forth*. É gratificante saber que o livro pode ter valor para apreciadores e usuários do Forth.

Esta edição é uma reprodução da edição original, com apenas pequenas correções tipográficas. Muita coisa aconteceu nos dez anos desde a publicação original do livro, tornando algumas das opiniões obsoletas ou, na melhor hipótese, arcaicas. Uma “edição revisada e atualizada” teria implicado uma reescrita de muitas seções, um esforço maior do que sou capaz de fazer no momento.

De todas as opiniões do livro, aquela que mais lamento ver impressa é minha crítica à programação orientada a objetos. Desde que escrevi este livro, tive o prazer de escrever uma aplicação em uma versão de Forth com suporte a programação orientada a objetos, desenvolvida pela Digalog Corp. de Ventura, Califórnia. Não sou especialista, mas está claro que a metodologia tem muito a oferecer.

Com tudo isso, acredito que muitas das ideias de *Thinking Forth* são tão válidas hoje quanto eram naquela época. Certamente os comentários de Charles Moore continuam sendo uma visão reveladora da filosofia que desencadeou o desenvolvimento do Forth.

Desejo agradecer a Marlin Ouverson por seu excelente trabalho, lutando pacientemente contra formatos de arquivo incompatíveis e erros de OCR, para dar vida a esta reimpressão.

## PREFÁCIO

Programar computadores pode enlouquecer. Outras profissões lhe dão o luxo de ver prova tangível de seus esforços. Um relojoeiro pode ver as engrenagens e rodas; uma costureira pode ver as costuras se juntando a cada ponto. Mas os programadores projetam, constroem e consertam a matéria da imaginação, mecanismos fantasmagóricos que escapam aos sentidos. Nosso trabalho não acontece na RAM, nem em um editor, mas dentro de nossas próprias mentes.

Construir modelos na mente é tanto o desafio quanto a alegria da programação. Como devemos nos preparar para isso? Armar-nos com melhores depuradores, descompiladores e desmontadores? Eles ajudam, mas nossas ferramentas e técnicas mais essenciais são mentais. Precisamos de uma metodologia consistente e prática para pensar sobre problemas de software. É isso que tentei capturar neste livro. *Thinking Forth* destina-se a qualquer pessoa interessada em escrever software para resolver problemas. Concentra-se em projeto e implementação; decidir o que você quer realizar, projetar os componentes do sistema e, finalmente, construir o programa.

O livro enfatiza a importância de escrever programas que não apenas funcionem, mas que também sejam legíveis, lógicos e expressem a melhor solução nos termos mais simples.

Embora a maioria dos princípios aqui descritos possa ser aplicada a qualquer linguagem, apresentei-os no contexto do Forth. Forth é uma linguagem, um sistema operacional, um conjunto de ferramentas e uma filosofia. É um meio ideal para pensar porque corresponde ao modo como nossas mentes funcionam. Pensar em Forth é pensar simples, pensar elegante, pensar flexível. Não é restritivo, não é complicado, não é excessivamente geral. Você não precisa conhecer Forth para se beneficiar deste livro. *Thinking Forth* sintetiza a abordagem Forth com muitos princípios ensinados pela ciência da computação moderna. O casamento da simplicidade do Forth com as disciplinas tradicionais de análise e estilo lhe dará uma maneira nova e melhor de olhar para problemas de software e será útil em todas as áreas de aplicação de computadores.

Se você quiser aprender mais sobre Forth, outro livro meu, *Starting Forth*, cobre os aspectos de linguagem do Forth. Caso contrário, o Apêndice A deste livro apresenta os fundamentos do Forth.

Algumas palavras sobre a organização do livro: Depois de dedicar o primeiro capítulo aos conceitos fundamentais, modelei o livro segundo o ciclo de desenvolvimento de software; da especificação inicial até a implementação. Os apêndices no final incluem uma visão geral do Forth para quem é novo na linguagem, código para vários dos utilitários descritos, respostas a problemas e um resumo das convenções de estilo.

Muitas das ideias deste livro não são científicas. Baseiam-se em experiência subjetiva e observações de nossa própria humanidade. Por essa razão, incluí entrevistas com uma variedade de profissionais de Forth, nem todos concordando completamente uns com os outros, ou comigo. Todas essas opiniões estão sujeitas a mudança sem aviso. O livro também oferece sugestões chamadas “dicas”. Destinam-se a serem tomadas apenas conforme se apliquem à sua situação. O pensamento Forth não aceita regras invioláveis. Para garantir a maior conformidade possível com os sistemas Forth disponíveis, todos os exemplos codificados neste livro são consistentes com o Padrão Forth-83.

Um indivíduo que influenciou muito este livro é o homem que inventou o Forth, Charles Moore. Além de passar vários dias entrevistando-o para este livro, tive o privilégio de vê-lo trabalhando. Ele é um mestre artesão, movendo-se com velocidade e destreza, como se estivesse alterando fisicamente os modelos conceituais dentro da máquina — construindo, mexendo, brincando. Ele realiza isso com um mínimo de ferramentas (resultado de uma batalha contínua contra a complexidade insidiosa) e poucas restrições além das impostas por suas próprias técnicas. Espero que este livro capture um pouco de sua sabedoria. Aproveite!

### Agradecimentos

Muito obrigado a todas as boas pessoas que deram seu tempo e suas ideias a este livro, incluindo: Charles Moore, Dr. Mark Bernstein, Dave Johnson, John Teleska, Dr. Michael Starling, Dr. Peter Kogge, Tom Dowling, Donald Burgess, Cary Campbell, Dr. Raymond Dessy, Michael Ham e Kim Harris. Outro dos entrevistados, Michael LaManna, faleceu enquanto este livro estava em produção. Sentimos muito a falta dele.

## SUMÁRIO

- Prefácio à edição ANS Forth, v
- Prefácio à edição de 2004, vii
- Prefácio à edição de 1994, xi
- Prefácio, xiii
- Sumário, xv

### A filosofia do Forth, 1

- Uma história de poltrona da elegância de software, 2
- A superficialidade da estrutura, 18
- Olhando para trás, e Forth, 19
- Programação por componentes, 20
- Esconder de quem?, 24
- Ocultando a construção das estruturas de dados, 25
- Mas é uma linguagem de alto nível?, 27
- A linguagem do projeto, 31
- A linguagem do desempenho, 32
- Resumo, 34
- Referências, 35

### Análise, 37

- As nove fases do ciclo de programação, 38
- A abordagem iterativa, 39
- O valor do planejamento, 40
- As limitações do planejamento, 42
- A fase de análise, 45
- Definindo as interfaces, 49
- Definindo as regras, 52
- Definindo as estruturas de dados, 59
- Alcançando a simplicidade, 60
- Orçamento e cronograma, 66
- Revisando o modelo conceitual, 68
- Referências, 69

### Projeto preliminar/decomposição, 71

- Decomposição por componente, 72
- Exemplo: um editor minúsculo, 74
- Mantendo uma aplicação baseada em componentes, 78
- Projetando e mantendo uma aplicação tradicional, 80
- O componente de interface, 85
- Decomposição por complexidade sequencial, 88
- Os limites do pensamento em níveis, 90
- Resumo, 95
- Para pensar mais, 95

### Projeto detalhado/resolução de problemas, 99

- Técnicas de resolução de problemas, 100
- Entrevista com um inventor de software, 108
- Projeto detalhado, 110
- Sintaxe do Forth, 110
- Algoritmos e estruturas de dados, 119
- Cálculos vs. estruturas de dados vs. lógica, 120
- Resolvendo um problema: calculando algarismos romanos, 122
- Resumo, 134
- Referências, 134
- Para pensar mais, 134

### Implementação: elementos do estilo Forth, 135

- Organização da listagem, 136
- Leiaute da tela, 146
- Convenções de comentários, 150
- Formato vertical vs. formato horizontal, 159
- Escolhendo nomes: a arte, 163
- Padrões de nomenclatura: a ciência, 167
- Mais dicas para legibilidade, 169
- Resumo, 170
- Referências, 170

### Fatoração, 171

- Técnicas de fatoração, 172
- Critérios de fatoração, 178
- Fatoração em tempo de compilação, 188
- A abordagem iterativa na implementação, 192
- Referências, 195

### Manipulando dados: pilhas e estados, 197

- A pilha elegante, 198
- A pilha de retorno elegante, 206
- O problema das variáveis, 207
- Variáveis locais e globais/inicialização, 209
- Salvando e restaurando um estado, 211
- Pilhas de aplicação, 213
- Compartilhando componentes, 214
- A tabela de estados, 216
- Execução vetorizada, 220
- Usando DOER/MAKE, 221
- DEFER/IS em vez de DOER/MAKE, 227
- Resumo, 227
- Referências, 228

### Minimizando estruturas de controle, 229

- O que há de tão ruim nas estruturas de controle?, 230
- Como eliminar estruturas de controle, 233
- Uma nota sobre truques, 244
- Resumo, 261
- Referências, 261
- Para pensar mais, 262

### O efeito do Forth sobre o pensamento, 263

- Apêndice A Visão geral do Forth (para recém-chegados), 267
- Apêndice B Definindo DOER/MAKE, 271
- Apêndice C Outros utilitários descritos neste livro, 277
- Apêndice D Respostas aos problemas de “Para pensar mais”, 281
- Apêndice E Resumo das convenções de estilo, 285
- Índice, 291

### Lista de exemplos de programas

| Programa | Número da página |
|---|---|
| Apples | 25–27 |
| Phone Rates | 52–59, 121, 246–247 |
| Tiny Editor | 74–85, 121, 247–250 |
| Colors | 116, 177, 187, 257, 260 |
| Roman Numerals | 122–134, 183 |
| Drawing Boxes | 188–190, 192 |
| Automatic Teller | 231–233 |

# UM

# A filosofia do Forth

Forth é uma linguagem e um sistema operacional. Mas não é só isso: é também a encarnação de uma filosofia. A filosofia geralmente não é descrita como algo separado do Forth. Ela não precedeu o Forth, nem é descrita em lugar algum fora das discussões sobre Forth, nem sequer tem um nome que não seja “Forth”.

O que é essa filosofia? Como você pode aplicá-la para resolver seus problemas de software?

Antes de podermos responder a essas perguntas, vamos dar 100 passos para trás e examinar algumas das principais filosofias apresentadas por cientistas da computação ao longo dos anos. Depois de traçar a trajetória desses avanços, compararemos — e contrastaremos — o Forth com esses princípios de programação de ponta.

## Uma história de poltrona da elegância de software

Nos dias pré-históricos da programação, quando os computadores eram dinossauros, o simples fato de algum gênio conseguir fazer um programa rodar corretamente era motivo de grande admiração. À medida que os computadores se tornaram mais civilizados, a admiração diminuiu. A gerência queria mais dos programadores e de seus programas.

À medida que o custo do hardware caía constantemente, o custo do software disparava. Não bastava mais um programa rodar corretamente. Ele também tinha de ser desenvolvido rapidamente e mantido facilmente. Uma nova exigência começou a compartilhar os holofotes com a correção. A qualidade que faltava chamava-se “elegância”.

Nesta seção, esboçaremos uma história das ferramentas e técnicas para escrever programas mais elegantes.

### Memorabilidade

Os primeiros programas de computador pareciam algo assim:

```
00110101
11010011
11011001
```

Os programadores inseriam esses programas ajustando fileiras de chaves — “ligado” se o dígito fosse “1”, “desligado” se o dígito fosse “0”. Esses valores eram as “instruções de máquina” do computador, e cada uma fazia o computador executar alguma operação mundana como “Mova o conteúdo do Registrador B para o Registrador A” ou “Some o conteúdo do Registrador C ao conteúdo do Registrador A”.

Isso se mostrou um pouco tedioso.

Sendo o tédio a madrasta da invenção, alguns programadores espertos perceberam que o próprio computador poderia ser usado para ajudar. Então escreveram um programa que traduzia abreviaturas fáceis de lembrar nos padrões de bits difíceis de lembrar. A nova linguagem parecia algo assim:

```
MOV B,A
ADD C,A
JMC REC1
```

O programa tradutor chamava-se montador (*assembler*), a nova linguagem, linguagem de montagem (*assembly*). Cada instrução “montava” o padrão de bits apropriado para aquela instrução, com uma correspondência de um para um entre instrução de montagem e instrução de máquina. Mas os nomes são mais fáceis de os programadores lembrarem. Por essa razão, as novas instruções foram chamadas de mnemônicos.

### Poder

A programação em linguagem de montagem caracteriza-se por uma correspondência de um para um entre cada comando que o programador digita e cada comando que o processador executa.

Na prática, os programadores viam-se frequentemente repetindo a mesma sequência de instruções de novo e de novo para realizar a mesma coisa em diferentes partes do programa. Como seria bom ter um nome que representasse cada uma dessas sequências comuns.

Essa necessidade foi atendida pelo “macro-montador”, um montador mais complicado que podia reconhecer não apenas instruções normais, mas também nomes especiais (“macros”). Para cada nome, o macro-montador monta as cinco ou dez instruções de máquina representadas pelo nome, exatamente como se o programador as tivesse escrito por extenso.

### Abstração

Um grande avanço foi a invenção da “linguagem de alto nível”. Novamente, era um programa tradutor, mas mais poderoso. As linguagens de alto nível possibilitam aos programadores escrever código como este:

```
X = Y (456/A) - 2
```

que se parece muito com álgebra. Graças às linguagens de alto nível, engenheiros, não apenas estranhos jóqueis de bits, puderam começar a escrever programas. BASIC e FORTRAN são exemplos de linguagens de alto nível. [No MC-1000, o BASIC residente é o ponto de comparação familiar; o MCS-FORTH fica ao lado dele como ambiente interativo próprio.]

Então digitei GOTO 500 — e aqui estou!

As linguagens de alto nível são claramente mais “poderosas” que as linguagens de montagem no sentido de que cada instrução pode compilar dezenas de instruções de máquina. Mas, mais significativamente, as linguagens de alto nível eliminam a correspondência linear entre o código-fonte e as instruções de máquina resultantes.

As instruções reais dependem de cada “declaração” inteira do código-fonte tomada como um todo. Operadores como + e = não têm significado por si sós. São meramente parte de uma simbologia complexa que depende da sintaxe e da localização do operador na declaração.

Essa correspondência não linear, dependente da sintaxe, entre fonte e código-objeto é amplamente considerada um passo inestimável no progresso da metodologia de programação. Mas, como veremos, a abordagem acaba oferecendo mais restrição do que liberdade.

### Gerenciabilidade

A maioria dos programas de computador envolve muito mais do que listas de instruções para percorrer do início ao fim. Também envolvem testar várias condições e depois “desviar” para as partes apropriadas do código dependendo do resultado. Também envolvem “laçar” sobre as mesmas seções de código repetidamente, geralmente testando o momento de sair do laço.

Tanto as linguagens de montagem quanto as de alto nível fornecem capacidades de desvio e de laço. Nas linguagens de montagem, você usa “instruções de salto”; em algumas linguagens de alto nível, você usa comandos “GO TO”. Quando essas capacidades são usadas da maneira mais bruta, os programas tendem a parecer a confusão que você vê na Figura 1.1.

Essa abordagem, ainda amplamente usada em linguagens como FORTRAN e BASIC, sofre por ser difícil de escrever e difícil de mudar se correções forem necessárias. Nessa escola de programação “tigela de espaguete”, é impossível testar uma única parte do código ou descobrir como algo está sendo executado que não deveria estar sendo executado.

As dificuldades com programas espaguete levaram à descoberta dos “fluxogramas”. Eram desenhos a caneta e tinta representando o “fluxo” de execução, usados pelo programador como auxílio para entender o código que estava sendo escrito. Infelizmente, o programador tinha de fazer a tradução do código para o fluxograma e de volta à mão. Muitos programadores acharam os fluxogramas antiquados menos do que úteis.

### Modularidade

Um avanço significativo surgiu com a invenção da “Programação Estruturada”, uma metodologia baseada na observação de que problemas grandes são resolvidos mais facilmente se tratados como coleções de problemas menores [1]. Cada peça chama-se módulo. Os programas consistem em módulos dentro de módulos.

A programação estruturada elimina a codificação espaguete insistindo que o fluxo de controle só pode ser desviado dentro de um módulo. Você não pode saltar do meio de um módulo para o meio de outro módulo.

**Figura 1.1: Código não estruturado usando saltos ou “GOTOs”.**

```
INSTRUCTION
INSTRUCTION
INSTRUCTION
INSTRUCTION
INSTRUCTION
INSTRUCTION
TEST
JUMP
INSTRUCTION
INSTRUCTION
INSTRUCTION
INSTRUCTION
INSTRUCTION
INSTRUCTION
INSTRUCTION
INSTRUCTION
INSTRUCTION
INSTRUCTION
INSTRUCTION
JUMP
INSTRUCTION
INSTRUCTION
INSTRUCTION
INSTRUCTION
INSTRUCTION
INSTRUCTION
TEST
JUMP
TEST
JUMP
```

Por exemplo, a Figura 1.2 mostra um diagrama estruturado de um módulo para “Fazer Café da Manhã”, que consiste em quatro submódulos. Dentro de cada submódulo você encontrará um nível inteiramente novo de complexidade que não precisa ser mostrado neste nível.

Uma decisão de desvio ocorre neste módulo para escolher entre o módulo “cereal frio” e o módulo “ovos”, mas o fluxo de controle permanece dentro do módulo externo.

A programação estruturada tem três premissas:

1. Todo programa é descrito como uma sequência linear de funções autônomas, chamadas módulos. Cada módulo tem exatamente um ponto de entrada e um ponto de saída.
2. Cada módulo consiste em uma ou mais funções, cada uma das quais tem exatamente um ponto de entrada e um ponto de saída e pode ela mesma ser descrita como um módulo.

**Figura 1.2: Projeto para um programa estruturado**

3. Um módulo pode conter:

   (a) operações ou outros módulos
   (b) estruturas de decisão (declarações IF THEN)
   (c) estruturas de laço

A ideia de módulos com “uma entrada, uma saída” é que você pode desconectá-los, mudar suas entranhas e conectá-los de volta, sem estragar as conexões com o resto do programa. Isso significa que você pode testar cada peça por si só. Isso só é possível se você souber exatamente onde está quando começa o módulo e onde está quando o deixa.

Em “Fazer Café da Manhã”, você ou preparará cereal ou fará ovos, não ambos. E sempre limpará. (Alguns programadores que conheço contornam esse último módulo alugando um apartamento novo a cada três meses.)

A programação estruturada foi originalmente concebida como uma abordagem de projeto. Os módulos eram entidades imaginárias que existiam na mente do programador ou projetista, não unidades reais de código-fonte. Quando técnicas de projeto de programação estruturada são aplicadas a linguagens não estruturadas como BASIC, o resultado parece algo como a Figura 1.3.

**Figura 1.3: Programação estruturada com uma linguagem não estruturada**

```
 10     INSTRUCTION               o
                                     Decide – in a hurry?
 20     INSTRUCTION
 30 IF H=TRUE THEN GOTO 80          If yes, go to instr.# 80
 40     INSTRUCTION
                                  )
 50     INSTRUCTION                 Make eggs
 60     INSTRUCTION
 70 GOTO 110                        Go to instr.# 110
 80     INSTRUCTION
                                  )
 90     INSTRUCTION                 Make cereal
100     INSTRUCTION
110     INSTRUCTION
                                  )
120     INSTRUCTION                 Clean up
130     INSTRUCTION
```

### Escrevibilidade

Ainda outro avanço encorajou o uso de programas estruturados: as linguagens de programação estruturada. Essas linguagens incluem estruturas de controle em seus conjuntos de comandos, de modo que você pode escrever programas que têm uma aparência mais modular. Pascal é uma dessas linguagens, inventada por Niklaus Wirth para ensinar os princípios da programação estruturada a seus alunos.

A Figura 1.4 mostra como esse tipo de linguagem permitiria escrever “Fazer Café da Manhã”.

As linguagens de programação estruturada incluem operadores de estrutura de controle como IF e THEN para garantir uma modularidade do fluxo de controle. Como você pode ver, a indentação é importante para a legibilidade, já que todas as instruções dentro de cada módulo ainda são escritas por extenso em vez de serem referidas pelo nome (por exemplo, “MAKE-CEREAL”). O programa acabado pode ocupar dez páginas, com o ELSE na página cinco.

**Figura 1.4: Usando uma linguagem estruturada.**

```
INSTRUCTION              o
                            Decide – in a hurry?
INSTRUCTION
IF HURRIED THEN
     INSTRUCTION
                          )
     INSTRUCTION           Make cereal
     INSTRUCTION
ELSE
     INSTRUCTION
                          )
     INSTRUCTION           Make eggs
     INSTRUCTION
ENDIF
INSTRUCTION              o
                            Clean up
INSTRUCTION
```

### Projetando a partir do topo

Como se projetam esses módulos? Uma metodologia chamada “projeto de cima para baixo” (*top-down design*) proclama que os módulos devem ser projetados em ordem, começando pelo módulo mais geral e abrangente e descendo até os módulos de detalhes minuciosos.

Os defensores do projeto de cima para baixo testemunharam desperdícios vergonhosos de tempo devido à falta de planejamento. Aprenderam pela experiência dolorosa que tentar corrigir programas depois de escritos — uma prática conhecida como “remendar” (*patching*) — é como trancar a porta do celeiro depois que o cavalo fugiu.

Então eles oferecem como contramedida esta regra oficial da programação de cima para baixo:

> Não escreva código algum até ter planejado cada último detalhe.

Como os programas são tão difíceis de mudar depois de escritos, qualquer descuido de projeto na fase preliminar de planejamento deve ser revelado antes que os módulos reais em nível de código sejam escritos, segundo o projeto de cima para baixo. Caso contrário, anos-homem de esforço podem ser desperdiçados escrevendo código que não pode ser usado.

### Sub-rotinas

Temos discutido “módulos” apenas como entidades abstratas. Mas todas as linguagens de programação de alto nível incorporam técnicas que permitem que módulos de projeto sejam codificados como módulos de código — unidades discretas que podem receber nomes e ser “invocadas” por outros pedaços de código. Essas unidades chamam-se sub-rotinas, procedimentos ou funções, dependendo da linguagem de alto nível específica e de como são implementadas.

Suponha que escrevamos “MAKE-CEREAL” como uma sub-rotina. Poderia parecer algo assim:

```
procedure make-cereal
  get clean bowl
  open cereal box
  pour cereal
  open milk
  pour milk
  get spoon
end
```

Também podemos escrever “MAKE-EGGS” e “CLEANUP” como sub-rotinas. Em outro lugar, podemos definir “MAKE-BREAKFAST” como uma rotina simples que invoca, ou chama, essas sub-rotinas:

Remendos de software são feios e ocultam fraquezas estruturais.

```
procedure make-breakfast
  var h: boolean (indicates hurried)
  test for hurried
  if h = true then
     call make-cereal
  else
     call make-eggs
  end
  call cleanup
end
```

A frase “call make-cereal” faz com que a sub-rotina chamada “make-cereal” seja executada. Quando a sub-rotina termina de ser executada, o controle retorna ao programa chamador no ponto seguinte à chamada. As sub-rotinas obedecem às regras da programação estruturada.

Como você pode ver, o efeito da chamada de sub-rotina é como se o código da sub-rotina fosse escrito por extenso dentro do módulo chamador. Mas, diferentemente do código produzido pelo macro-montador, a sub-rotina pode ser compilada em outro lugar da memória e meramente referenciada. Não precisa necessariamente ser compilada dentro do código-objeto do programa principal (Figura 1.5).

Ao longo dos anos, os cientistas da computação tornaram-se mais veementes em favor do uso de muitas sub-rotinas pequenas em vez de programas longos e contínuos. As sub-rotinas podem ser escritas e testadas independentemente. Isso torna mais fácil reutilizar partes de programas escritos anteriormente e mais fácil atribuir diferentes partes de um programa a diferentes programadores. Pedaços menores de código são mais fáceis de pensar e mais fáceis de verificar quanto à correção.

**Figura 1.5: Um programa principal e uma sub-rotina na memória.**

Quando as sub-rotinas são compiladas em partes separadas da memória e referenciadas, você pode invocar a mesma sub-rotina muitas vezes ao longo de um programa sem desperdiçar espaço com código-objeto repetido. Assim, o uso criterioso de sub-rotinas também pode diminuir o tamanho do programa.

Infelizmente, há uma penalidade na velocidade de execução quando você usa uma sub-rotina. Um problema é a sobrecarga de salvar registradores antes de saltar para a sub-rotina e restaurá-los depois. Ainda mais demorado é o código invisível, mas significativo, necessário para passar parâmetros para a sub-rotina e dela de volta.

As sub-rotinas também são exigentes quanto a como você as invoca e, particularmente, como você passa dados para elas e delas de volta. Para testá-las independentemente, você precisa escrever um programa de teste especial a partir do qual chamá-las.

Por essas razões, os cientistas da computação recomendam seu uso com moderação. Na prática, as sub-rotinas costumam ser bastante grandes, entre meia página e uma página inteira de código-fonte de extensão.

### Refinamento sucessivo

Uma abordagem que depende muito de sub-rotinas chama-se “Refinamento Sucessivo” [2]. A ideia é que você começa escrevendo uma versão esquelética de seu programa usando nomes naturais para procedimentos e para estruturas de dados. Depois escreve versões de cada um dos procedimentos nomeados. Você continua esse processo até níveis maiores de detalhe, até que os procedimentos só possam ser escritos na própria linguagem do computador.

A cada passo, o programador deve tomar decisões sobre os algoritmos que estão sendo usados e sobre as estruturas de dados sobre as quais estão sendo usados. As decisões sobre os algoritmos e as estruturas de dados associadas devem ser tomadas em paralelo.

Se uma abordagem não funcionar, o programador é encorajado a retroceder o quanto for necessário e começar de novo.

Note isto sobre o refinamento sucessivo: você não pode realmente executar parte alguma do programa até que seus componentes de nível mais baixo estejam escritos. Tipicamente, isso significa que você não pode testar o programa até depois de tê-lo projetado completamente.

Note também: o refinamento sucessivo força você a elaborar todos os detalhes da estrutura de controle em cada nível antes de prosseguir para o próximo nível inferior.

### Projeto estruturado

Em meados do fim dos anos 70, a indústria da computação tinha tentado todos os conceitos que descrevemos e ainda estava infeliz. O custo de manter software — mantê-lo funcional diante da mudança — respondia por mais da metade do custo total do software, em algumas estimativas até noventa por cento!

Todos concordavam que essas atrocidades geralmente podiam ser rastreadas até uma análise incompleta do programa ou projetos mal pensados. Não que houvesse algo errado com a programação estruturada em si. Quando os projetos chegavam atrasados, incompletos ou incorretos, os projetistas levavam a culpa por não antecipar o imprevisto.

Tobias, acho que você levou o refinamento sucessivo desse módulo longe o bastante.

Os estudiosos naturalmente responderam colocando mais ênfase no projeto. “Da próxima vez, vamos pensar melhor as coisas.”

Por volta dessa época, surgiu uma nova filosofia, descrita em um artigo chamado “Projeto Estruturado” (*Structured Design*) [3]. Um de seus princípios é enunciado neste parágrafo:

> A simplicidade é a principal medida recomendada para avaliar projetos alternativos em relação à redução do tempo de depuração e modificação. A simplicidade pode ser aumentada dividindo o sistema em peças separadas de tal maneira que as peças possam ser consideradas, implementadas, corrigidas e mudadas com consideração ou efeito mínimos sobre as outras peças do sistema.

Ao dividir um problema em módulos simples, esperava-se que os programas fossem mais fáceis de escrever, mais fáceis de mudar e mais fáceis de entender.

Mas o que é um módulo, e com base em que se fazem as divisões? “Projeto Estruturado” delineia três fatores para projetar módulos.

### Força funcional

Um fator é algo chamado “força funcional”, que é uma medida da uniformidade de propósito de todas as declarações dentro de um módulo. Se todas as declarações dentro do módulo, coletivamente, puderem ser pensadas como executando uma única tarefa, elas estão funcionalmente ligadas.

Você geralmente pode dizer se as declarações em um módulo estão funcionalmente ligadas fazendo as seguintes perguntas. Primeiro, você pode descrever seu propósito em uma frase? Se não, o módulo provavelmente não está funcionalmente ligado. Em seguida, faça estas quatro perguntas sobre o módulo:

1. A descrição tem de ser uma frase composta?
2. Ela usa palavras envolvendo tempo, como “primeiro”, “em seguida”, “depois” etc.?
3. Ela usa um objeto geral ou não específico depois do verbo?
4. Ela usa palavras como “inicializar”, que implicam muitas funções diferentes sendo feitas ao mesmo tempo?

Se a resposta a qualquer uma dessas quatro perguntas for “sim”, você está olhando para algum tipo menos coeso de ligação do que a ligação funcional. Formas mais fracas de ligação incluem:

- **Ligação coincidente:** (as declarações simplesmente por acaso aparecem no mesmo módulo)
- **Ligação lógica:** (o módulo tem várias funções relacionadas e requer uma flag ou parâmetro para decidir qual função específica executar)
- **Ligação temporal:** (o módulo contém um grupo de declarações que acontecem ao mesmo tempo, como inicialização, mas não têm outra relação)
- **Ligação comunicacional:** (o módulo contém um grupo de declarações que todas se referem ao mesmo conjunto de dados)
- **Ligação sequencial:** (onde a saída de uma declaração serve como entrada para a próxima declaração)

Nosso módulo “MAKE-CEREAL” exibe ligação funcional, porque pode ser pensado como fazendo uma coisa, embora consista em várias tarefas subordinadas.

### Acoplamento

Um segundo preceito do projeto estruturado diz respeito ao “acoplamento”, uma medida de como os módulos influenciam o comportamento de outros módulos. Acoplamento forte é considerado má forma. O pior caso é quando um módulo realmente modifica código dentro de outro módulo. Até mesmo passar flags de controle a outros módulos com a intenção de controlar sua função é perigoso.

Uma forma aceitável de acoplamento é o “acoplamento de dados”, que envolve passar dados (não informações de controle) de um módulo a outro. Mesmo assim, os sistemas são mais fáceis de construir e manter quando as interfaces de dados entre módulos são tão simples quanto possível.

Quando os dados podem ser acessados por muitos módulos (por exemplo, variáveis globais), há um acoplamento mais forte entre os módulos. Se um programador precisa mudar um módulo, há um perigo maior de que os outros módulos exibam “efeitos colaterais”.

O tipo mais seguro de acoplamento de dados é a passagem de variáveis locais como parâmetros de um módulo a outro. O módulo chamador diz ao módulo subordinado, com efeito: “Quero que você use os dados que coloquei nestas variáveis chamadas X e Y e, quando terminar, espero que você tenha colocado a resposta na variável chamada Z. Ninguém mais usará essas variáveis.”

Como dissemos, as linguagens convencionais que suportam sub-rotinas incluem métodos elaborados de passar argumentos de um módulo a outro.

### Projetando hierarquicamente entrada-processo-saída

Um terceiro preceito do projeto estruturado diz respeito ao processo de projeto. Os projetistas são aconselhados a usar uma abordagem de cima para baixo, mas a prestar menos atenção inicialmente às estruturas de controle. O “projeto de decisões” pode esperar até o projeto detalhado posterior dos módulos. Em vez disso, o projeto inicial deve concentrar-se na hierarquia do programa (quais módulos chamam quais módulos) e na passagem de dados de um módulo a outro.

Para ajudar os projetistas a pensar nessas novas linhas, foi inventada uma representação gráfica, chamada “diagrama de estrutura” (*structure chart*). (Uma forma ligeiramente diferente chama-se “diagrama HIPO”, que significa “entrada-processo-saída hierárquico”.) Os diagramas de estrutura incluem duas partes, um diagrama de hierarquia e um diagrama de entrada-saída.

A Figura 1.6 mostra essas duas partes. O programa principal, chamado DOIT, consiste em três módulos subordinados, que por sua vez invocam os outros módulos mostrados abaixo deles. Como você pode ver, o projeto enfatiza a transformação da entrada em saída.

**Figura 1.6: A forma de um diagrama estruturado, de “Structured Design”, IBM Systems Journal.**

```
                                                     DOIT

                                         5          6 ...                7
                           ...                                                          ...

                                     GETC         TRANSFORM                  PUTD
                                                  TO D
                                 3            4                         8           9



                           GETB              TRANSFORM          TRANSFORM           PUTE
                                             TO C               TO E
                       1             2                                         10             11
                   .                                                                               .
                   .                                                                               .
                   .                                                                               .
                                 TRANSFORM                               TRANSFORM
                                 TO B                                    TO F
                  READ                                                                        WRITE
                                                            IN     OUT
                                                    1               A
                                                    2       A       B
                                                    3               B
                                                    4       B       C
                                                    5               C
                                                    6       C       D
                                                    7       D
                                                    8       D       E
                                                    9       E
                                                   10       E       F
                                                   11       F
```

Os números minúsculos do diagrama de hierarquia referem-se às linhas do diagrama de entrada-saída. No ponto 1 (o módulo READ), a saída é o valor A. No ponto 2 (o módulo TRANSFORM-TO-B), a entrada é A, e a saída é B.

Talvez a maior contribuição dessa abordagem seja reconhecer que as decisões sobre o fluxo de controle não devem dominar o projeto emergente. Como veremos, o fluxo de controle é um aspecto superficial do problema. Pequenas mudanças nos requisitos podem mudar profundamente as estruturas de controle do programa e “enterrar” anos de trabalho. Mas se os programas forem projetados em torno de outras preocupações, como o fluxo de dados, então uma mudança de plano não terá um efeito tão desastroso.

### Ocultação de informação

Em um artigo [4] publicado em 1972, o Dr. David L. Parnas mostrou que os critérios para decompor módulos não deveriam ser passos no processo, mas sim peças de informação que possivelmente poderiam mudar. Os módulos deveriam ser usados para esconder tal informação.

Vamos olhar essa ideia importante de “ocultação de informação”: suponha que você esteja escrevendo um Manual de Procedimentos para sua empresa. Aqui está uma parte:

```
Sales Dept. takes order
sends blue copy to Bookkeeping
orange copy to Shipping
Jay logs the orange copy in the red binder on his desk, and completes packing
slip.
```

Todos concordam que esse procedimento está correto, e seu manual é distribuído a todos na empresa.

Então Jay pede demissão, e Marilyn assume. Os novos formulários em duplicata têm folhas verdes e amarelas, não azuis e laranjas. A pasta vermelha enche e é substituída por uma preta.

Todo o seu manual está obsoleto. Você poderia ter evitado a obsolescência usando o termo “Expedidor” (*Shipping Clerk*) em vez do nome “Jay”, os termos “cópia do Dept. de Contabilidade” e “cópia do Dept. de Expedição” em vez de “azul” e “laranja”, etc.

Esse exemplo ilustra que, para manter a correção diante de um ambiente em mudança, detalhes arbitrários devem ser excluídos dos procedimentos. Os detalhes podem ser registrados em outro lugar, se necessário. Por exemplo, a cada semana, mais ou menos, o departamento de pessoal poderia emitir uma lista de funcionários e seus cargos, de modo que qualquer um que precisasse saber quem era o expedidor pudesse consultá-la nessa fonte única. À medida que o pessoal muda, essa lista mudaria.

Essa técnica é muito importante ao escrever software. Por que um programa precisaria mudar alguma vez, depois de estar rodando? Por qualquer um de um milhão de razões. Você poderia querer rodar um programa antigo em equipamento novo; o programa deve ser mudado apenas o bastante para acomodar o novo hardware. O programa pode não ser rápido o bastante, ou poderoso o bastante, para satisfazer as pessoas que o estão usando. A maioria dos grupos de software se vê escrevendo “famílias” de programas; isto é, muitas versões de programas relacionados em seu campo particular de aplicação, cada uma uma variante de um programa anterior.

Para aplicar o princípio da ocultação de informação ao software, certos detalhes do programa devem ser confinados a um único local, e qualquer peça útil de informação deve ser expressa apenas uma vez. Programas que ignoram essa máxima são culpados de redundância. Embora a redundância de hardware (computadores de reserva etc.) possa tornar um sistema mais seguro, a redundância de informação é perigosa.

Como qualquer programador experiente lhe dirá, um número que concebivelmente poderia mudar em versões futuras do programa deve ser transformado em uma “constante” e referido ao longo de todo o programa pelo nome, não pelo valor. Por exemplo, o número de colunas representando a largura de seus formulários de papel de computador deve ser expresso como uma constante. Até mesmo as linguagens de montagem fornecem “EQU”s e rótulos para associar valores como endereços e padrões de bits a nomes. [No MCS-FORTH, constantes e variáveis cumprem esse papel de nomear valores da tela de texto e do hardware do MC-1000.]

Qualquer bom programador também aplicará o conceito de ocultação de informação ao desenvolvimento de sub-rotinas, garantindo que cada módulo saiba o mínimo possível sobre o interior de outros módulos. Linguagens de programação contemporâneas como C, Modula 2 e Edison aplicam esse conceito à arquitetura de seus procedimentos.

Mas Parnas leva a ideia muito mais longe. Ele sugere que o conceito deve ser estendido a algoritmos e estruturas de dados. Na verdade, esconder informação — não a estrutura de decisão ou a hierarquia de chamadas — deve ser a base primária do projeto!

## A superficialidade da estrutura

Parnas propõe dois critérios para a decomposição:

1. reutilização possível (embora atualmente não planejada), e
2. mudança possível (embora não planejada).

Essa nova visão de um “módulo” é diferente da visão tradicional. Esse “módulo” é uma coleção de rotinas, geralmente muito pequenas, que juntas escondem informação sobre algum aspecto do problema.

Dois outros autores descrevem a mesma ideia de outra maneira, usando o termo “abstração de dados” [5]. O exemplo deles é uma pilha de empurrar-para-baixo (*push-down stack*). O “módulo” da pilha consiste em rotinas para inicializar a pilha, empurrar um valor para a pilha, retirar um valor da pilha e determinar se a pilha está vazia. Esse “módulo de múltiplos procedimentos” esconde do resto da aplicação a informação de como a pilha é construída. Os procedimentos são considerados um único módulo porque são interdependentes. Você não pode mudar o método de empurrar um valor sem também mudar o método de retirar um valor.

A palavra *usa* desempenha um papel importante nesse conceito. Parnas escreve em um artigo posterior [6]:

> Sistemas que alcançaram certa “elegância”... fizeram-no tendo partes do sistema usando outras partes...
>
> Se tal ordenação hierárquica existe, então cada nível oferece um subconjunto testável e utilizável do sistema...
>
> O projeto da hierarquia de “usos” deve ser um dos principais marcos em um esforço de projeto. A divisão do sistema em subprogramas chamáveis independentemente tem de andar em paralelo com as decisões sobre usos, porque elas se influenciam mutuamente.

Um projeto em que os módulos são agrupados segundo o fluxo de controle ou a sequência não permitirá prontamente mudanças de projeto. A estrutura, no sentido de hierarquia de fluxo de controle, é superficial.

Um projeto em que os módulos são agrupados segundo coisas que podem mudar pode acomodar prontamente a mudança.

## Olhando para trás, e Forth

Nesta seção, revisaremos as características fundamentais do Forth e as relacionaremos com o que vimos sobre metodologias tradicionais.

Aqui está um exemplo de código Forth:

```forth
: breakfast
   hurried?      IF   cereal    ELSE   eggs    THEN   clean ;
```

Isso é estruturalmente idêntico ao procedimento MAKE-BREAKFAST da página 8. (Se você é novo no Forth, consulte o Apêndice A para uma explicação.) As palavras HURRIED?, CEREAL, EGGS e CLEAN são (muito provavelmente) também definidas como definições com dois-pontos.

Até certo ponto, o Forth exibe todos os traços que estudamos: valor mnemônico, abstração, poder, operadores estruturados de controle, forte ligação funcional, acoplamento limitado e modularidade. Mas, quanto à modularidade, encontramos o que pode ser o avanço mais significativo do Forth:

> O menor átomo de um programa Forth não é um módulo, uma sub-rotina ou um procedimento, mas uma “palavra”.

Além disso, não há sub-rotinas, programas principais, utilitários ou executivos, cada um dos quais deva ser invocado de maneira diferente. Tudo no Forth é uma palavra.

Antes de explorarmos o significado de um ambiente baseado em palavras, estudemos primeiro duas invenções do Forth que o tornam possível.

### Chamadas implícitas

Primeiro, as chamadas são implícitas. Você não precisa dizer CALL CEREAL, você simplesmente diz CEREAL. No Forth, a definição de CEREAL “sabe” que tipo de palavra ela é e que procedimento usar para invocar a si mesma.

Assim, variáveis e constantes, funções do sistema, utilitários, bem como quaisquer comandos ou estruturas de dados definidos pelo usuário, podem todos ser “chamados” simplesmente pelo nome. [No prompt do MCS-FORTH, digitar o nome da palavra já a executa.]

### Passagem implícita de dados

Segundo, a passagem de dados é implícita. O mecanismo que produz esse efeito é a pilha de dados do Forth. O Forth empurra automaticamente números para a pilha; palavras que requerem números como entrada automaticamente os retiram da pilha; palavras que produzem números como saída automaticamente os empurram para a pilha. As palavras PUSH e POP não existem no Forth de alto nível.

Assim, podemos escrever:

```forth
: doit
    getc     transform-to-d put-d ;
```

confiantes de que GETC obterá “C” e o deixará na pilha. TRANSFORM-TO-D pegará “C” da pilha, o transformará e deixará “D” na pilha. Finalmente, PUT-D pegará “D” da pilha e o escreverá. O Forth elimina o ato de passar dados de nosso código, deixando-nos concentrar nos passos funcionais da transformação dos dados.

Como o Forth usa uma pilha para passar dados, palavras podem aninhar-se dentro de palavras. Qualquer palavra pode colocar números na pilha e retirá-los sem perturbar o fluxo de dados entre palavras em um nível mais alto (desde que, é claro, a palavra não consuma nem deixe valores inesperados). Assim, a pilha suporta a programação estruturada e modular, ao mesmo tempo que fornece um mecanismo simples para passar argumentos locais.

O Forth elimina de nossos programas os detalhes de como as palavras são invocadas e como os dados são passados. O que resta? Apenas as palavras que descrevem nosso problema.

Tendo palavras, podemos explorar plenamente as recomendações de Parnas — decompor problemas segundo coisas que podem mudar e fazer cada “módulo” consistir em muitas funções pequenas, tantas quantas forem necessárias para esconder informação sobre esse módulo. No Forth, podemos escrever tantas palavras quantas precisarmos para fazer isso, por mais simples que cada uma possa ser.

Uma linha de uma aplicação Forth típica poderia dizer:

```forth
20 rotate left turret
```

Poucas outras linguagens o encorajariam a inventar uma sub-rotina chamada LEFT, meramente como um modificador, ou uma sub-rotina chamada TURRET, meramente para nomear parte do hardware.

Como uma palavra Forth é mais fácil de invocar do que uma sub-rotina (simplesmente sendo nomeada, não sendo chamada), um programa Forth provavelmente será decomposto em mais palavras do que um programa convencional seria em sub-rotinas.

## Programação por componentes

Ter um conjunto maior de palavras mais simples torna fácil usar uma técnica que chamaremos de “programação por componentes”. Para explicar, reexaminemos primeiro essas coleções que descrevemos vagamente como “coisas que podem mudar”. Em um sistema típico, praticamente tudo está sujeito a mudança: dispositivos de E/S como terminais e impressoras, interfaces como chips UART, o sistema operacional, qualquer estrutura de dados ou representação de dados, qualquer algoritmo etc. [No MC-1000, os equivalentes são a tela de texto, o teclado, o pendrive e os modos de vídeo.]

A pergunta é: “Como podemos minimizar o impacto de qualquer mudança dessas? Qual é o menor conjunto de outras coisas que devem mudar junto com tal mudança?”

A resposta é: “O menor conjunto de estruturas de dados e algoritmos interagentes que compartilham conhecimento sobre como trabalham coletivamente.” Chamaremos essa unidade de “componente”.

Um componente é um recurso. Pode ser uma peça de hardware como uma UART ou uma pilha de hardware. Ou o componente pode ser um recurso de software como uma fila, um dicionário ou uma pilha de software.

**Figura 1.7: Projeto estruturado vs. projeto por componentes.**

Todos os componentes envolvem objetos de dados e algoritmos. Não importa se o objeto de dados é físico (como um registrador de hardware) ou abstrato (como uma posição na pilha ou um campo em um banco de dados). Não importa se o algoritmo é descrito em código de máquina ou em palavras orientadas ao problema como CEREAL e EGGS.

A Figura 1.7 contrasta os resultados do projeto estruturado com os resultados de projetar por componentes. Em vez de módulos chamados READ-RECORD, EDIT-RECORD e WRITE-RECORD, estamos preocupados com componentes que descrevem a estrutura dos registros, fornecem um conjunto de comandos de editor e fornecem rotinas de leitura/escrita para armazenamento.

O que fizemos? Inserimos um novo estágio no processo de desenvolvimento: decompusemos por componentes em nosso projeto e depois descrevemos a sequência, a hierarquia e a entrada-processo-saída em nossa implementação. Sim, é um passo extra, mas agora temos uma dimensão extra para a decomposição — não apenas fatiar, mas picar em cubos.

**Figura 1.8: Um léxico descreve um componente.**

Suponha que, depois de o programa estar escrito, precisemos mudar a estrutura do registro. No projeto sequencial e hierárquico, essa mudança afetaria todos os três módulos. No projeto por componentes, a mudança ficaria confinada ao componente da estrutura do registro. Nenhum código que usa esse componente precisa saber da mudança.

Além da manutenção, uma vantagem desse esquema é que os programadores de uma equipe podem receber componentes individualmente, com menos interdependência. O princípio da programação por componentes aplica-se à gestão de equipes bem como ao projeto de software. Chamaremos o conjunto de palavras que descreve um componente de “léxico”. (Um significado de léxico é “um conjunto de palavras pertencentes a um campo particular de interesse”.) O léxico é sua interface com o componente a partir do exterior (Figura 1.8).

Neste livro, o termo “léxico” refere-se apenas àquelas palavras de um componente que são usadas pelo nome fora de um componente. Um componente também pode conter definições escritas unicamente para apoiar o léxico visível externamente. Chamaremos as definições de apoio de palavras “internas”.

O léxico fornece os equivalentes lógicos aos objetos de dados e algoritmos na forma de nomes. O léxico vela as estruturas de dados e os algoritmos do componente — o “como funciona”. Ele apresenta ao mundo apenas um “modelo conceitual” do componente descrito em palavras simples — o “o que faz”.

Essas palavras tornam-se então a linguagem para descrever as estruturas de dados e os algoritmos de componentes escritos em um nível mais alto. O “o quê” de um componente torna-se o “como” de um componente mais alto.

Escrita em Forth, uma aplicação inteira consiste em nada além de componentes. A Figura 1.9 mostra como uma aplicação de robótica poderia ser decomposta.

Você poderia até dizer que cada léxico é um compilador de propósito especial, escrito unicamente com o propósito de apoiar código de aplicação de nível mais alto da maneira mais eficiente e confiável.

**Figura 1.9: A aplicação inteira consiste em componentes.**

A propósito, o próprio Forth não suporta componentes. Não precisa. Os componentes são o produto da decomposição do projetista do programa. (O Forth tem “telas” (*screens*), contudo — pequenas unidades de armazenamento em massa para guardar código-fonte. Um componente geralmente pode ser escrito em uma ou duas telas de Forth.) [No MCS-FORTH, o fonte pode ficar em arquivos no pendrive em vez de telas/blocos clássicos.]

É importante entender que um léxico pode ser usado por qualquer um e por todos os componentes em níveis mais altos. Cada componente sucessivo não enterra seus componentes de apoio, como frequentemente acontece com abordagens em camadas para o projeto. Em vez disso, cada léxico é livre para usar todos os comandos abaixo dele. O comando de movimento do robô apoia-se na linguagem raiz, com suas variáveis, constantes, operadores de pilha, operadores matemáticos e assim por diante, tão fortemente quanto qualquer outro componente.

Um resultado importante dessa abordagem é que a aplicação inteira emprega uma única sintaxe, o que a torna fácil de aprender e manter. É por isso que uso o termo “léxico” e não “linguagem”. As linguagens têm sintaxes únicas.

Essa disponibilidade de comandos também torna o processo de teste e depuração muito mais fácil. Como o Forth é interativo, o programador pode digitar e testar os comandos primitivos, como

```forth
right shoulder 20 pivot
```

a partir do “exterior” tão facilmente quanto os mais poderosos como

```forth
lift coffee-pot
```

[No MCS-FORTH, esse teste é feito digitando a frase no prompt e vendo o resultado na tela de texto.]

Ao mesmo tempo, o programador pode (se quiser) selar deliberadamente quaisquer comandos, incluindo o próprio Forth, para que não sejam acessados pelo usuário final, uma vez concluída a aplicação.

Agora a metodologia do Forth fica clara. Programar em Forth consiste em estender a linguagem raiz em direção à aplicação, fornecendo novos comandos que podem ser usados para descrever o problema em questão.

Linguagens de programação projetadas especialmente para aplicações particulares como robótica, controle de estoque, estatística etc. são conhecidas como “linguagens orientadas à aplicação”. O Forth é um ambiente de programação para criar linguagens orientadas à aplicação. (Essa última frase pode ser a descrição mais sucinta do Forth que você encontrará.)

Na verdade, você não deveria escrever nenhuma aplicação séria em Forth; como linguagem, ele simplesmente não é poderoso o bastante. O que você deveria fazer é escrever sua própria linguagem em Forth (léxicos) para modelar sua compreensão do problema, na qual você possa descrever elegantemente sua solução.

## Esconder de quem?

Como as linguagens modernas predominantes dão um significado ligeiramente diferente à frase “ocultação de informação”, devemos esclarecer. De quê, ou de quem, estamos escondendo informação?

As linguagens tradicionais mais novas (como Modula 2) fazem o impossível para garantir que os módulos escondam rotinas internas e estruturas de dados de outros módulos. O objetivo é alcançar a independência dos módulos (um acoplamento mínimo). O medo parece ser que os módulos se esforcem para atacar uns aos outros como anticorpos alienígenas. Ou então, que bandos malignos de módulos saqueadores estejam aí para esmagar as preciosas estruturas de dados da família.

Não é com isso que estamos preocupados. O propósito de esconder informação, como queremos dizer, é simplesmente minimizar os efeitos de uma possível mudança de projeto localizando dentro de cada componente as coisas que poderiam mudar.

Os programadores Forth geralmente preferem manter o programa sob seu próprio controle e não empregar técnicas para esconder fisicamente estruturas de dados. (Não obstante, uma técnica brilhantemente simples para acrescentar módulos do tipo Modula ao Forth foi implementada, em apenas três linhas de código, por Dewey Val Shorre [7].)

## Ocultando a construção das estruturas de dados

Notamos duas invenções do Forth que tornam possível a metodologia que descrevemos — chamadas implícitas e passagem implícita de dados. Uma terceira característica permite que as estruturas de dados dentro de um componente sejam descritas em termos de componentes previamente definidos. Essa característica é o acesso direto à memória.

Suponha que definamos uma variável chamada APPLES, assim:

```forth
Variable apples
```

Podemos armazenar um número nessa variável para indicar quantas maçãs temos atualmente:

```forth
20 apples !
```

Podemos exibir o conteúdo da variável:

```forth
apples ? 20 ok
```

[No prompt do MCS-FORTH, o `ok` é a resposta equivalente após executar a frase.]

Podemos aumentar a contagem em um:

```forth
1 apples +!
```

(O recém-chegado pode estudar a mecânica dessas frases no Apêndice A.)

A palavra APPLES tem apenas uma função: colocar na pilha o endereço
<!-- Tradução de trecho de "Thinking Forth", de Leo Brodie, licença CC BY-NC-SA 2.0. Notas entre colchetes são adaptação ao MCS-FORTH do MC-1000. -->

do local de memória onde é guardada a contagem das maçãs. A contagem pode ser pensada como uma "coisa", enquanto as palavras que definem a contagem, leem a contagem ou incrementam a contagem podem ser consideradas "ações".

O Forth separa convenientemente as "coisas" das "ações" ao permitir que endereços de estruturas de dados sejam passados na pilha e ao fornecer os comandos de "buscar" (*fetch*) e "guardar" (*store*).

Discutimos a importância de projetar em torno das coisas que podem mudar. Suponha que tenhamos escrito muito código usando essa variável APPLES. E agora, na undécima hora, descobrimos que precisamos controlar dois tipos diferentes de maçãs: vermelhas e verdes!

Não precisamos torcer as mãos, mas sim lembrar a função de APPLES: fornecer um endereço. Se precisamos de duas contagens separadas, APPLES pode fornecer dois endereços diferentes, dependendo do tipo de maçã de que estamos falando no momento. Assim, definimos uma versão mais complicada de APPLES da seguinte forma:

```
Variable color ( pointer to current tally)
Variable reds ( tally of red apples)
Variable greens ( tally of green apples)
: red ( set apple-type to RED) reds color ! ;
: green ( set apple-type to GREEN) greens color ! ;
: apples ( -- adr of current apple tally) color @ ;
```

*Figura 1.10: Mudando o ponteiro indireto.*

Aqui redefinimos APPLES. Agora ela busca o conteúdo de uma variável chamada COLOR. COLOR é um ponteiro, seja para a variável REDS, seja para a variável GREENS. Essas duas variáveis são as contagens de verdade.

Se primeiro dissermos RED, podemos usar APPLES para nos referirmos às maçãs vermelhas. Se dissermos GREEN, podemos usá-la para nos referirmos às maçãs verdes (Figura 1.10).

Não precisamos mudar a sintaxe de nenhum código existente que usa APPLES. Ainda podemos dizer

```
20 apples !
```

e

```
1 apples +!
```

Observe novamente o que fizemos. Mudamos a definição de APPLES, de uma variável para uma definição de dois-pontos (*colon definition*), sem afetar o seu uso. O Forth nos permite esconder do código que a usa os detalhes de como APPLES é definida. O que parece ser uma "coisa" (uma variável) para o código original é, na verdade, definido como uma "ação" (uma definição de dois-pontos) dentro do componente.

O Forth incentiva o uso de tipos abstratos de dados ao permitir que estruturas de dados sejam definidas em termos de componentes de nível mais baixo. Só o Forth, que elimina os CALLs dos procedimentos, que permite que endereços e dados sejam passados implicitamente pela pilha e que fornece acesso direto a locais de memória com @ e !, pode oferecer esse nível de ocultamento de informação.

O Forth presta pouca atenção a se algo é uma estrutura de dados ou um algoritmo. Essa indiferença permite a nós, programadores, uma liberdade incrível na criação das classes de palavras de que precisamos para descrever nossas aplicações.

Tendo a pensar em qualquer palavra que devolve um endereço, como APPLES, como um "substantivo", independentemente de como ela seja definida. Uma palavra que realiza uma ação óbvia é um "verbo".

Palavras como RED e GREEN, em nosso exemplo, só podem ser chamadas de "adjetivos", pois modificam a função de APPLES. A frase

```
red apples ?
```

é diferente de

```
green apples ?
```

As palavras do Forth também podem servir como advérbios e preposições. Há pouco valor em tentar determinar qual é a classe gramatical de uma palavra em particular, já que o Forth, de qualquer forma, não se importa. Só precisamos desfrutar da facilidade de descrever uma aplicação em termos naturais.

## Mas é uma linguagem de alto nível?

Em nossa breve visão técnica geral, observamos que as linguagens tradicionais de alto nível romperam com a linguagem assembly ao eliminar não apenas a correspondência um-para-um entre comandos e operações de máquina, mas também a correspondência linear. Claramente o Forth reivindica a primeira diferença; mas, quanto à segunda, a ordem das palavras que você usa numa definição é a ordem em que esses comandos são compilados.

Isso desqualifica o Forth das fileiras das linguagens de alto nível? Antes de responder, vamos explorar as vantagens da abordagem do Forth.

Eis o que Charles Moore, o inventor do Forth, tem a dizer:

> Você define cada palavra para que o computador saiba o que ela significa. A maneira como ele sabe é executando algum código como consequência de ser invocada. O computador realiza uma ação a cada palavra. Ele não guarda a palavra para tê-la em mente mais tarde.
>
> Num sentido filosófico, acho que isso significa que o computador "entende" uma palavra. Ele entende a palavra DUP, talvez mais profundamente do que você, porque nunca há qualquer dúvida em sua mente sobre o que DUP significa.
>
> A conexão entre palavras que têm significado para você e palavras que têm significado para o computador é profunda. O computador se torna o veículo de comunicação entre o ser humano e o conceito.

*Dois pontos de vista.*

Uma vantagem da correspondência entre código-fonte e execução na máquina é a tremenda simplificação do compilador e do interpretador. Essa simplificação melhora o desempenho de várias maneiras, como veremos numa seção posterior.

Do ponto de vista da metodologia de programação, a vantagem da abordagem do Forth é que novas palavras e novas sintaxes podem ser facilmente acrescentadas. Não se pode dizer que o Forth esteja "procurando" palavras — ele encontra palavras e as executa. Se você acrescentar novas palavras, o Forth também as encontrará e executará. Não há diferença entre as palavras existentes e as palavras que você acrescenta.

Além disso, essa "extensibilidade" se aplica a todos os tipos de palavras, não apenas a funções do tipo ação. Por exemplo, o Forth permite acrescentar novas palavras de compilação — como IF e THEN, que fornecem fluxo de controle estruturado. Você pode facilmente acrescentar um comando de caso (*case*) ou um laço com múltiplas saídas, se precisar deles, ou, o que é igualmente importante, retirá-los se não precisar.

Em contraste, qualquer linguagem que dependa da ordem das palavras para entender uma instrução precisa "conhecer" todas as palavras legais e todas as combinações legais. Suas chances de incluir todas as construções que você gostaria são pequenas. A linguagem existe tal como determinada por seu fabricante; você não pode estender o conhecimento dela.

Pesquisadores de laboratório citam a flexibilidade e a extensibilidade entre os benefícios mais importantes do Forth em seu ambiente. Léxicos podem ser desenvolvidos para esconder informações sobre a variedade de equipamentos de teste ligados ao computador. Uma vez feito esse trabalho por um programador mais experiente, os pesquisadores ficam livres para usar sua "caixa de ferramentas de software", de pequenas palavras, para escrever programas simples de experimentação. À medida que surgem novos equipamentos, novos léxicos são acrescentados.

Mark Bernstein descreveu o problema de usar uma biblioteca pronta de procedimentos de finalidade específica no laboratório [8]: "O computador, não o usuário, domina o experimento." Mas com o Forth, ele escreve, "o computador na verdade incentiva os cientistas a modificar, reparar e melhorar o software, a experimentar com seus equipamentos e caracterizá-los. A iniciativa volta a ser prerrogativa do pesquisador."

Para aqueles puristas que acreditam que o Forth não é digno de ser chamado de linguagem de alto nível, o Forth torna as coisas ainda piores. Enquanto a verificação forte de sintaxe e a tipagem de dados estão se tornando um dos principais rumos das linguagens de programação contemporâneas, o Forth quase não faz verificação de sintaxe alguma. Para fornecer o tipo de liberdade e flexibilidade que descrevemos, ele não pode lhe dizer que você pretendia digitar RED APPLES em vez de APPLES RED. Você acabou de inventar sintaxe!

No entanto, o Forth mais do que compensa essa omissão ao deixar você compilar cada definição, uma de cada vez, com retorno da ordem de segundos. Você descobre seu erro bem depressa, quando a definição não funciona. Além disso, você pode acrescentar a verificação de sintaxe apropriada em suas definições, se quiser.

*Duas soluções para o problema da segurança.*

O pincel de um artista não avisa o artista de um erro; o pintor será o juiz disso. A frigideira do chef e o piano do compositor permanecem simples e dóceis. Por que deixar uma linguagem de programação tentar pensar mais do que você?

Então, o Forth é uma linguagem de alto nível? Na questão da verificação de sintaxe, ele é eliminado. Na questão da abstração e do poder, ele parece ser de nível infinito — suportando tudo, desde a manipulação de bits numa porta de saída até aplicações comerciais. [No MCS-FORTH, isso vai da porta $80 de vídeo do MC-1000 até aplicações inteiras residentes na flash.]

Você decide. (O Forth não se importa.)

## A linguagem do projeto

O Forth é uma linguagem de projeto (*design*). Para o estudante de ciência da computação tradicional, essa afirmação é autocontraditória. "Não se projeta com uma linguagem, implementa-se com uma linguagem. O projeto precede a implementação."

Programadores Forth experientes discordam. Em Forth, você pode escrever código abstrato, em nível de projeto, e ainda assim poder testá-lo a qualquer momento, aproveitando a decomposição em léxicos. Um componente pode ser facilmente reescrito, à medida que o desenvolvimento avança, por baixo de quaisquer componentes que o usem. No início, as palavras de um componente podem imprimir números no seu terminal em vez de controlar motores de passo. Podem imprimir seus próprios nomes só para lhe dizer que executaram. Podem não fazer nada. [No MCS-FORTH, o "terminal" é a tela de texto de 32×16 e o teclado do MC-1000.]

Usando essa filosofia, você pode escrever uma versão simples, mas testável, da sua aplicação e depois mudá-la e refiná-la sucessivamente até atingir seu objetivo.

Outro fator que torna possível projetar em código é que o Forth, como algumas das linguagens mais novas, elimina a sequência de desenvolvimento "compilação em lote" (editar-compilar-testar-editar-compilar-testar). Como o retorno é instantâneo, o meio se torna um parceiro no processo criativo. O programador que usa uma linguagem de compilador em lote raramente consegue alcançar o estado mental produtivo que os artistas alcançam quando a corrente criativa flui sem obstáculos.

Por essas razões, os programadores Forth passam menos tempo planejando do que seus correspondentes clássicos, que se sentem virtuosos por planejar. Para eles, não planejar parece imprudente e irresponsável. Os ambientes tradicionais forçam os programadores a planejar porque as linguagens de programação tradicionais não acomodam prontamente a mudança.

Infelizmente, a previsão humana é limitada mesmo nas melhores condições. Planejamento demais se torna contraproducente.

É claro que o Forth não elimina o planejamento. Ele permite a prototipagem. Construir um protótipo é uma maneira mais refinada de planejar, assim como a montagem em placa de ensaio (*breadboarding*) no projeto eletrônico.

Como veremos no próximo capítulo, a experimentação se mostra mais confiável para chegar à verdade do que o palpite do planejamento.

## A linguagem do desempenho

Embora o desempenho não seja o tema principal deste livro, o recém-chegado ao Forth deve ser tranquilizado de que suas vantagens não são puramente filosóficas. No geral, o Forth supera todas as outras linguagens de alto nível em velocidade, capacidade e compactação.

### Velocidade

Embora o Forth seja uma linguagem interpretativa, ele executa código compilado. Portanto, roda cerca de dez vezes mais rápido do que o BASIC interpretativo. [No MC-1000, a comparação é com o BASIC residente da ROM.]

O Forth é otimizado para a execução de palavras por meio de uma técnica conhecida como "código encadeado" (*threaded code*) [9], [10], [11]. A penalidade por modularizar em pedaços muito pequenos de código é relativamente leve. [O MCS-FORTH usa código encadeado indireto, com células de 16 bits.]

Ele não roda tão rápido quanto código assembly, porque o interpretador interno (que interpreta a lista de endereços que compõe cada definição de dois-pontos) pode consumir até 50% do tempo de execução das palavras primitivas, dependendo do processador.

Mas, em grandes aplicações, o Forth chega muito perto da velocidade do assembly. Eis três razões:

Em primeiro lugar, o Forth é simples. O uso que o Forth faz de uma pilha de dados reduz muito o custo de desempenho de passar argumentos de palavra para palavra. Na maioria das linguagens, passar argumentos entre módulos é uma das principais razões pelas quais o uso de sub-rotinas inibe o desempenho.

Em segundo lugar, o Forth permite definir palavras tanto em alto nível quanto em linguagem de máquina. De qualquer forma, nenhuma sequência especial de chamada é necessária. Você pode escrever uma nova definição em alto nível e, tendo verificado que ela está correta, reescrevê-la em assembly sem mudar nenhum do código que a usa. Numa aplicação típica, talvez 20% do código estará rodando 80% do tempo. Só as rotinas mais usadas, críticas em tempo, precisam ser codificadas em linguagem de máquina. O próprio sistema Forth é implementado em grande parte em definições em código de máquina, de modo que você terá poucas palavras de aplicação que precisem ser codificadas em assembly.

Em terceiro lugar, as aplicações em Forth tendem a ser melhor projetadas do que aquelas escritas inteiramente em assembly. Os programadores Forth aproveitam as capacidades de prototipagem da linguagem e experimentam vários algoritmos antes de se decidirem pelo mais adequado às suas necessidades. Como o Forth incentiva a mudança, ele também pode ser chamado de linguagem da otimização.

O Forth não garante aplicações rápidas. Ele dá ao programador um ambiente criativo no qual projetar aplicações rápidas.

### Capacidade

O Forth pode fazer qualquer coisa que qualquer outra linguagem pode fazer — geralmente com mais facilidade.

*Os melhores projetos de cima para baixo de ratos e jovens.*

Na extremidade inferior, quase todos os sistemas Forth incluem assemblers. Eles suportam operadores de estrutura de controle para escrever condicionais e laços usando técnicas de programação estruturada. Geralmente permitem escrever interrupções — você pode até escrever código de interrupção em alto nível, se quiser.

Alguns sistemas Forth são multitarefa, permitindo acrescentar quantas tarefas de primeiro plano ou de segundo plano você quiser.

O Forth pode ser escrito para rodar sobre qualquer sistema operacional, como RT-11, CP/M ou MS-DOS — ou, para quem preferir, o Forth pode ser escrito como um sistema operacional autossuficiente, incluindo seus próprios drivers de terminal e drivers de disco. [O MCS-FORTH segue esse segundo caminho: é residente num banco de 16 KiB da flash da PL48/PEN1000 e assume a máquina toda, sem sistema operacional por baixo.]

Com um compilador cruzado (*cross-compiler*) ou compilador-alvo (*target compiler*) Forth, você pode usar o Forth para recriar novos sistemas Forth, para o mesmo computador ou para computadores diferentes. Como o Forth é escrito em Forth, você tem a oportunidade, de outro modo impensável, de reescrever o sistema operacional de acordo com as necessidades da sua aplicação. Ou pode transportar versões enxutas de aplicações para sistemas embarcados.

### Tamanho

Há duas considerações aqui: o tamanho do sistema Forth raiz e o tamanho das aplicações Forth compiladas.

O núcleo do Forth é muito flexível. Numa aplicação embarcada, a parte do Forth de que você precisa para rodar sua aplicação pode caber em apenas 1K. Num ambiente completo de desenvolvimento, um sistema Forth multitarefa, incluindo interpretador, compilador, assembler, editor, sistema operacional e todos os outros utilitários de suporte, tem em média 16K. Isso deixa bastante espaço para aplicações. (E alguns Forths nos processadores mais novos tratam endereçamento de 32 bits, permitindo programas inimaginavelmente grandes.) [O MCS-FORTH cabe num banco de 16 KiB da flash, com o dicionário do usuário na RAM do MC-1000.]

Da mesma forma, as aplicações compiladas em Forth tendem a ser muito pequenas — geralmente menores do que programas equivalentes em linguagem assembly. A razão, novamente, é o código encadeado. Cada referência a uma palavra previamente definida, por mais poderosa que seja, usa apenas dois bytes.

Um dos territórios novos mais empolgantes para o Forth é a produção de chips Forth, como o microprocessador baseado em Forth Rockwell R65F11 [12]. O chip inclui não apenas recursos de hardware, mas também as porções de tempo de execução da linguagem Forth e do sistema operacional para aplicações dedicadas. Só a arquitetura e a compactação do Forth tornam possíveis os micross baseados em Forth.

## Resumo

O Forth tem sido frequentemente caracterizado como excêntrico, totalmente diferente de qualquer outra linguagem popular em estrutura ou em filosofia. Ao contrário, o Forth incorpora muitos princípios agora ostentados pelas linguagens mais contemporâneas. Projeto estruturado, modularidade e ocultamento de informação estão entre as palavras da moda do dia.

Algumas linguagens mais novas se aproximam ainda mais do espírito do Forth. A linguagem C, por exemplo, deixa o programador definir novas funções seja em C, seja em linguagem assembly, como faz o Forth. E, como no Forth, a maior parte do C é definida em termos de funções.

Mas o Forth estende os conceitos de modularidade e ocultamento de informação mais do que qualquer outra linguagem contemporânea. O Forth esconde até a maneira como as palavras são invocadas e o modo como os argumentos locais são passados.

O código resultante se torna uma interação concentrada de palavras, a expressão mais pura do pensamento abstrato. Como resultado, os programadores Forth tendem a ser mais produtivos e a escrever código mais enxuto, mais eficiente e de manutenção mais fácil.

O Forth pode não ser a linguagem definitiva. Mas acredito que a linguagem definitiva, se tal coisa for possível, se parecerá mais com o Forth do que com qualquer outra linguagem contemporânea.

### Referências

[1] O. J. Dahl, E. W. Dijkstra e C. A. R. Hoare, *Structured Programming*, Londres, Academic Press, 1972.

[2] Niklaus Wirth, "Program Development by Stepwise Refinement", *Communications of ACM*, 14, nº 4 (1971), 221-27.

[3] W. P. Stevens, G. J. Myers e L. L. Constantine, "Structured Design", *IBM Systems Journal*, vol. 13, nº 2, 1974.

[4] David L. Parnas, "On the Criteria To Be Used in Decomposing Systems into Modules", *Communications of the ACM*, dezembro de 1972.

[5] Barbara H. Liskov e Stephen N. Zilles, "Specification Techniques for Data Abstractions", *IEEE Transactions on Software Engineering*, março de 1975.

[6] David L. Parnas, "Designing Software for Ease of Extension and Contraction", *IEEE Transactions on Software Engineering*, março de 1979.

[7] Dewey Val Shorre, "Adding Modules to Forth", *1980 FORML Proceedings*, p. 71.

[8] Mark Bernstein, "Programming in the Laboratory", artigo não publicado, 1983.

[9] James R. Bell, "Threaded Code", *Communications of ACM*, vol. 16, nº 6, 370-72.

[10] Robert B. K. DeWar, "Indirect Threaded Code", *Communications of ACM*, vol. 18, nº 6, 331.

[11] Peter M. Kogge, "An Architectural Trail to Threaded-Code Systems", *Computer*, março de 1982.

[12] Randy Dumse, "The R65F11 Forth Chip", *Forth Dimensions*, vol. 5, nº 2, p. 25.

# Dois — Análise

Quem lhe disser que existe algum número definido de fases no ciclo de desenvolvimento de software é um tolo.

No entanto...

## As nove fases do ciclo de programação

Como vimos, o Forth integra aspectos do projeto com aspectos da implementação e da manutenção. Como resultado, a noção de um "ciclo típico de desenvolvimento" faz tanto sentido quanto um "ruído típico".

Mas qualquer abordagem é melhor do que nenhuma abordagem e, de fato, algumas abordagens funcionaram melhor do que outras. Eis um ciclo de desenvolvimento que representa uma "média" das abordagens mais bem-sucedidas usadas em projetos de software:

**Análise**

1. Descobrir os requisitos e as restrições
2. Construir um modelo conceitual da solução
3. Estimar custo/cronograma/desempenho

**Engenharia**

4. Projeto preliminar
5. Projeto detalhado
6. Implementação

**Uso**

7. Otimização
8. Validação e depuração
9. Manutenção

Neste livro, trataremos dos seis primeiros estágios do ciclo, concentrando-nos em análise, projeto e implementação.

Num projeto em Forth, as fases ocorrem em vários níveis. Olhando um projeto da perspectiva mais ampla, cada um desses passos poderia levar um mês ou mais. Um passo segue o outro, como as estações.

Mas os programadores Forth também aplicam essas mesmas fases à definição de cada palavra. O ciclo então se repete na ordem de minutos.

Desenvolver uma aplicação com essa rápida repetição do ciclo de programação é conhecido como usar a "Abordagem Iterativa".

## A abordagem iterativa

A abordagem iterativa foi explicada eloquentemente por Kim Harris [1]. Ele começa descrevendo o método científico:

> ...um ciclo interminável de descoberta e refinamento. Ele primeiro estuda um sistema natural e reúne observações sobre seu comportamento. Depois, as observações são modeladas para produzir uma teoria sobre o sistema natural. Em seguida, ferramentas de análise são aplicadas ao modelo, o que produz previsões sobre o comportamento do sistema real. Experimentos são concebidos para comparar o comportamento real com o comportamento previsto. O sistema natural é novamente estudado, e o modelo é revisado. O objetivo do método é produzir um modelo que preveja com precisão todo o comportamento observável do sistema natural.

Harris então aplica o método científico ao ciclo de desenvolvimento de software, ilustrado na Figura 2.1:

1. Um problema é analisado para determinar quais funções são exigidas na solução.
2. Tomam-se decisões sobre como alcançar essas funções com os recursos disponíveis.
3. Escreve-se um programa que tenta implementar o projeto.
4. O programa é testado para determinar se as funções foram implementadas corretamente.

*Figura 2.1: A abordagem iterativa ao ciclo de desenvolvimento de software, de "The Forth Philosophy", de Kim Harris, Dr. Dobb's Journal.*

O Sr. Harris acrescenta:

> O desenvolvimento de software em Forth procura primeiro encontrar a solução mais simples para um dado problema. Isso é feito implementando separadamente partes selecionadas do problema e ignorando tantas restrições quanto possível. Depois, uma ou poucas restrições são impostas e o programa é modificado.

Um excelente testemunho do modelo de desenvolvimento/teste de projeto é a evolução. Dos protozoários aos girinos e às pessoas, cada espécie ao longo do caminho consistiu em seres vivos funcionais. O Criador não parece ser um projetista de cima para baixo.

> **Dica 2.1** — Comece simples. Ponha para funcionar. Aprenda o que você está tentando fazer. Acrescente complexidade gradualmente, conforme necessário para atender aos requisitos e às restrições. Não tenha medo de recomeçar do zero.

## O valor do planejamento

Nas nove fases do início deste capítulo, listamos cinco passos antes da "implementação". No entanto, no Capítulo Um vimos que uma indulgência excessiva no planejamento é ao mesmo tempo difícil e inútil.

Claramente, você não pode empreender um projeto de software significativo — independentemente da linguagem — sem algum grau de planejamento. Exatamente que grau é apropriado?

Mais de um programador Forth expressou grande apreço pela abordagem meticulosa de planejamento de Dave Johnson. Johnson é supervisor na Moore Products Co., em Springhouse, Pensilvânia. A firma se especializa em instrumentação industrial e aplicações de controle de processos. Dave usa Forth desde 1978.

Ele descreve sua abordagem:

> Comparado com muitos outros que usam Forth, suponho que adotamos uma abordagem mais formal. Aprendi isso da maneira difícil, porém. Minha falta de disciplina nos primeiros anos voltou para me assombrar.
>
> Usamos duas ferramentas para chegar a novos produtos: uma especificação funcional e uma especificação de projeto. Nosso departamento de Vendas e Aplicações elabora a especificação funcional, por meio do contato com o cliente.
>
> Uma vez que concordamos sobre o que vamos fazer, a especificação funcional é entregue ao nosso departamento. Nesse ponto, trabalhamos num projeto e chegamos à especificação de projeto.
>
> Até aqui, nossa abordagem não difere da programação em qualquer linguagem. Mas com o Forth, projetamos de maneira um tanto diferente. Com o Forth, você não precisa avançar 95% do seu projeto antes de poder começar a codificar, mas sim 60% antes de poder entrar no processo iterativo.
>
> Um projeto típico seria acrescentar um aprimoramento funcional a um dos nossos produtos. Por exemplo, temos um terminal inteligente com unidades de disco e precisamos de certos protocolos para nos comunicarmos com outro dispositivo. O projeto para projetar os protocolos, conceber as telas, fornecer as interfaces do operador etc. pode levar vários meses. A especificação funcional leva um mês; a especificação de projeto leva um mês; a codificação leva três meses; a integração e os testes levam outro mês.
>
> Esse é o ciclo típico. Um projeto levou quase dois anos, mas seis ou sete meses é razoável.
>
> Quando começamos com o Forth, há cinco anos, não era assim. Quando eu recebia uma especificação funcional, simplesmente começava a codificar. Usava uma mistura de cima para baixo e de baixo para cima, geralmente definindo uma estrutura e, conforme precisava, um pouco do nível inferior, e depois voltando com mais estrutura.
>
> A razão dessa abordagem era a tremenda pressão para mostrar algo à gerência. Acabávamos nunca escrevendo o que estávamos fazendo. Três anos depois, voltávamos e tentávamos modificar o código, sem nenhuma documentação. O Forth se tornou uma desvantagem porque nos permitia entrar cedo demais. Era divertido fazer as luzes piscarem e as unidades de disco zumbirem. Mas não passávamos pelo trabalho minucioso de projeto. Como eu disse, nossos "espíritos livres" voltaram para nos assombrar.
>
> Agora, para os novos programadores, temos uma exigência estabelecida: uma especificação de projeto completa que defina em detalhe todas as palavras Forth de alto nível — as tarefas que o seu projeto vai realizar. Nada de ler algumas páginas da especificação funcional, responder àquilo, ler mais algumas, responder àquilo etc.
>
> Nenhum programador vivo gosta de documentar. Ao garantir o projeto com antecedência, conseguimos olhar para trás, vários anos depois, e lembrar o que fizemos.
>
> Devo mencionar que, durante a fase de projeto, há alguma codificação feita para testar certas ideias. Mas esse código pode não fazer parte do produto acabado. A ideia é mapear o seu projeto.

Johnson nos aconselha a completar a especificação de projeto antes de começar a codificar, com exceção dos testes preliminares necessários. A próxima entrevista reforça esse ponto e acrescenta algumas razões adicionais.

John Teleska é consultor independente de software desde 1976, especializado em aplicações sob medida para ambientes de pesquisa acadêmica. Ele gosta de fornecer ferramentas de pesquisa "bem no limite do que a tecnologia é capaz de fazer". Teleska trabalha em Rochester, Nova York:

> Vejo o processo de desenvolvimento de software como tendo duas fases. A primeira é garantir que eu entenda qual é o problema. A segunda é a implementação, incluindo depuração, verificação etc.
>
> Meu objetivo na Fase Um é uma especificação operacional. Começo com uma descrição do problema e, à medida que avanço, ela se torna a especificação operacional. Meu entendimento do problema se metamorfoseia numa solução. Quanto melhor o entendimento, mais completa a solução. Procuro o fechamento; uma sensação de não ter mais perguntas que não estejam respondidas por escrito.
>
> Descobri que, em cada projeto, tenho colocado mais tempo na Fase Um, para grande consternação inicial de muitos dos meus clientes. O fator limitante é o quanto consigo convencer o cliente de que é necessário gastar esse tempo logo no início.
>
> Os clientes geralmente não conhecem as especificações do trabalho que querem feito. E não têm o capital — ou não sentem que o têm — para gastar em boas especificações. Parte do meu trabalho é convencê-los de que acabará custando mais tempo e dinheiro não fazê-lo.
>
> Parte da Fase Um é gasta em estudos de viabilidade. Escrever a especificação desenterra incertezas. Tento ser tão incerto sobre as incertezas quanto possível. Por exemplo, eles podem querer coletar 200.000 amostras por segundo com certa precisão. Primeiro preciso descobrir se isso sequer é possível com o equipamento que eles têm. Nesse caso, tenho de testar sua viabilidade escrevendo um trecho de código.
>
> Outra razão para a especificação é me cobrir. Caso a aplicação funcione conforme a especificação, mas não satisfaça plenamente o cliente, é responsabilidade do cliente. Se o cliente quiser mais, teremos de renegociar. Mas vejo como responsabilidade do projetista fazer o que for necessário para gerar uma especificação operacional que realize o trabalho a contento do cliente.
>
> Acho que há consultores que cedem à pressão do cliente e limitam o tempo que gastam em especificações, por medo de perder o trabalho. Mas, nessas situações, ninguém acaba feliz.

Voltaremos à entrevista de Teleska daqui a pouco.

## As limitações do planejamento

A experiência nos ensinou a mapear para onde vamos antes de começarmos a codificar. Mas o planejamento tem certas limitações. As entrevistas a seguir dão perspectivas diferentes sobre o valor do planejamento.

Apesar da preferência de Teleska por um projeto bem planejado, ele sugere que a escolha entre uma abordagem de cima para baixo e uma de baixo para cima pode depender da situação:

> Em dois projetos recentes, envolvendo muito trabalho de interface técnica, fiz tudo de baixo para cima. Fiquei remexendo um monte de folhas de dados e descrições técnicas de pequenos recantos do sistema operacional com que estava lidando. Senti-me perdido na maior parte do tempo, perguntando-me por que eu tinha aceitado o trabalho. Então, finalmente, alcancei uma espécie de massa crítica e comecei a montar pequenos programas que faziam pequenas coisas acontecerem. Continuei, de baixo para cima, até igualar a aplicação-alvo.
>
> Meu senso de cima para baixo ficou horrorizado com esse procedimento. Mas já me vi passar por esse processo com sucesso vezes demais para descartá-lo por quaisquer razões pedagógicas. E há sempre essa fase difícil que parece que nenhuma quantidade de pensamento linear consegue penetrar. Programar parece muito mais intuitivo do que nós, neste ramo, dizemos uns aos outros que deveria ser.
>
> Acho que, se a aplicação suscita essa sensação de estar perdido, procedo de baixo para cima. Se a aplicação está em território familiar, então provavelmente usarei uma abordagem mais tradicional, conforme o livro.

E eis outra visão:

Na época em que o entrevistei, Michael Starling, da Union Carbide, estava dando os toques finais em duas aplicações envolvendo sistemas de automação de laboratório e automação de controle de processos configuráveis pelo usuário. Para o sistema da planta-piloto, Starling projetou tanto o hardware quanto o software segundo requisitos conhecidos; no sistema de automação de laboratório, ele também definiu os requisitos ele mesmo.

Seus esforços foram extremamente bem-sucedidos. Num projeto, o novo sistema tipicamente custa apenas 20% do sistema equivalente e exige dias, em vez de meses, para instalar e configurar.

Perguntei-lhe que técnicas de gerenciamento de projeto ele empregava.

> Em ambos esses projetos, muito projeto foi necessário. Não segui os métodos tradicionais de análise, porém. Empreguei estes passos:
>
> Primeiro, defini claramente as fronteiras do problema.
>
> Segundo, determinei quais tinham de ser as peças funcionais menores, os subsistemas de software.
>
> Terceiro, fiz cada peça, juntei-as, e o sistema rodou.
>
> Em seguida, perguntei aos usuários: "Isso atende aos seus requisitos?" Às vezes não atendia, e de maneiras que nem os usuários nem os projetistas da especificação poderiam ter antecipado.
>
> Por exemplo, os projetistas não perceberam que a especificação original não produziria telas gráficas agradáveis, orientadas ao ser humano. Depois de trabalhar com os gráficos interativos na primeira versão, os usuários estavam aplicando escalas arbitrárias e chegando a telas esquisitas.
>
> Assim, mesmo depois de projetado o algoritmo básico de plotagem, percebemos que precisávamos de autoescala. Voltamos e analisamos como os seres humanos plotam dados e escrevemos uma função de plotagem de primeiro nível que avalia os dados x e y e quanto caberá no gráfico.
>
> Depois disso, percebemos que nem todos os dados coletados serão de interesse dos experimentadores. Então acrescentamos uma capacidade de zoom.
>
> Essa abordagem iterativa resultou em código mais limpo e código mais bem pensado. Estabelecemos uma linha de base de objetivos e construímos um sistema mínimo segundo os requisitos conhecidos dos usuários. Depois, introduziríamos a experiência do programador para melhorá-lo e determinar o que os usuários esqueceram que precisavam quando geraram as especificações.
>
> Os usuários não inventaram a maioria das novas ideias. Os programadores inventaram, e eles as rebateriam com os usuários. A definição do problema era uma via de mão dupla. Em alguns casos, eles conseguiram coisas que não sabiam que podiam fazer num computador tão pequeno, como aplicar filtros digitais e processamento de sinais aos dados.
>
> Uma das coisas sobre o Forth que torna essa abordagem possível é que as primitivas são facilmente testáveis. Leva alguma experiência com o Forth para aprender a tirar proveito disso. Pessoal de ambientes tradicionais quer escrever dez páginas de código em sua mesa, depois sentar-se para digitá-lo e esperar que funcione.
>
> Para resumir minha abordagem: tento descobrir dos usuários do que eles precisam, mas, ao mesmo tempo, reconhecendo sua incompletude. Depois, mantenho-os envolvidos no projeto durante a implementação, já que eles têm a especialização na aplicação. Quando veem o resultado, sentem-se bem porque sabem que suas ideias foram envolvidas.
>
> A abordagem iterativa coloca o valor mais alto em produzir uma boa solução para o problema real. Ela pode não sempre lhe dar os custos de software mais previsíveis. O caminho para uma solução pode depender das suas prioridades. Lembre-se:
>
> Bom
>
> Rápido
>
> Barato
>
> Escolha quaisquer dois!

Como observa Starling, você não sabe completamente o que está fazendo até tê-lo feito uma vez. Na minha própria experiência, a melhor maneira de escrever uma aplicação é escrevê-la duas vezes. Jogue fora a primeira versão e atribua-a à experiência.

Peter Kogge é da equipe técnica sênior da Divisão de Sistemas Federais da IBM, em Oswego, Nova York:

> Uma das principais vantagens que encontro no Forth é que ele me permite prototipar muito rapidamente uma aplicação sem todos os sinos e apitos, e frequentemente com limitações significativas, mas o bastante para arrancar a "interface humana" por meio de testes práticos.
>
> Quando construo tal protótipo, faço-o com a restrição firme de que não usarei uma única linha de código do protótipo no programa final. Esse "refazer" forçado quase sempre resulta em programas finais muito mais simples e elegantes, mesmo quando esses programas são escritos em algo diferente do Forth.

Nossas conclusões? No ambiente Forth, o planejamento é necessário. Mas deve ser mantido curto. Testar e prototipar são as melhores maneiras de descobrir o que é realmente necessário.

Uma palavra de cautela aos gerentes de projeto: se você estiver supervisionando programadores Forth experientes, não precisará se preocupar com eles passarem tempo demais planejando. Assim, a dica a seguir tem duas versões:

> **Dica 2.2** — Para recém-chegados ao Forth (com formação "tradicional"): mantenha a fase de análise no mínimo. Para viciados em Forth (sem formação "tradicional"): segure a codificação o máximo que você conseguir suportar.

Ou, como observamos no Capítulo Um:

> **Dica 2.3** — Planeje para a mudança (projetando componentes que possam ser mudados).

Ou, simplesmente:

> **Dica 2.4** — Prototipe.

## A fase de análise

No restante deste capítulo, discutiremos a fase de análise. A análise é uma maneira organizada de entender e documentar o que o programa deve fazer.

Com um programa simples que você escreve para si mesmo em menos de uma hora, a fase de análise pode levar cerca de 250 microssegundos. No outro extremo, alguns projetos levarão muitos anos-homem para serem construídos. Num projeto assim, a fase de análise é crítica para o sucesso de todo o projeto.

Indicamos três partes da fase de análise:

1. Descobrir os requisitos e as restrições
2. Construir um modelo conceitual da solução
3. Estimar custo, cronograma e desempenho

Vamos descrever brevemente cada parte:

### Descobrindo os requisitos

O primeiro passo é determinar o que a aplicação deve fazer. O cliente, ou quem quer que queira o sistema, deve fornecer uma "especificação de requisitos". Esse é um documento modesto que lista as capacidades mínimas do produto acabado.

O analista também pode sondar mais, conduzindo entrevistas e enviando questionários aos usuários.

### Descobrindo as restrições

O próximo passo é descobrir quaisquer fatores limitantes. Quão importante é a velocidade? Quanta memória está disponível? Com que rapidez você precisa disso? [No MC-1000: quanta RAM — 16, 32 ou 48/64 KiB — e a aplicação cabe num banco da flash?]

Não importa quão sofisticada nossa tecnologia se torne, os programadores sempre estarão esbarrando em limitações. As capacidades dos sistemas diminuem inexplicavelmente com o tempo. As unidades de disco de dupla densidade que outrora foram a resposta às minhas preces de armazenamento já não dão conta. As unidades de dupla face e dupla densidade que conseguirei em seguida parecerão uma vasta fronteira — por um tempo. Já ouvi sujeitos com discos rígidos de 10 megabytes reclamarem de se sentir apertados.

Sempre que houver escassez de algo — e sempre haverá —, compromissos terão de ser feitos. É melhor usar a fase de análise para antecipar a maioria das limitações e decidir quais compromissos fazer.

Por outro lado, você não deve considerar outros tipos de restrições durante a análise, mas sim impô-los gradualmente durante a implementação, da maneira como se mistura farinha num molho.

O tipo de restrição a considerar durante a análise inclui aquelas que poderiam afetar a abordagem geral. O tipo a adiar inclui aquelas que podem ser tratadas fazendo refinamentos iterativos no projeto de software planejado.

Como ouvimos em nossas entrevistas anteriores, descobrir restrições de hardware frequentemente exige escrever algum código de teste e experimentar as coisas.

Descobrir as restrições do cliente geralmente é questão de perguntar ao cliente, ou de fazer pesquisas escritas. "Com que rapidez você precisa de tal e tal coisa, numa escala de um a dez?", etc.

### Construindo um modelo conceitual da solução

Um modelo conceitual é uma solução imaginária para o problema. É uma visão de como o sistema parece funcionar. É uma resposta a todos os requisitos e restrições.

Se a definição de requisitos for "algo sobre o que ficar de pé para pintar o teto", então uma descrição do modelo conceitual é "um dispositivo que é autossustentado (para que você possa pintar o centro do cômodo), com vários degraus espaçados em intervalos convenientes (para que você possa subir e descer), e tendo uma pequena prateleira perto do topo (para segurar sua lata de tinta)".

*Refinando o modelo conceitual para atender aos requisitos e às restrições.*

Um modelo conceitual não é bem um projeto, porém. Um projeto começa a descrever como o sistema realmente funciona. No projeto, a imagem de uma escada de degraus começaria a emergir.

O Forth borra um pouco a distinção, porque todas as definições são escritas em termos conceituais, usando os léxicos de componentes de nível mais baixo. De fato, mais adiante neste capítulo usaremos "pseudocódigo" Forth para descrever soluções de modelo conceitual.

No entanto, é útil fazer a distinção. Um modelo conceitual é mais flexível do que um projeto. É mais fácil encaixar os requisitos e as restrições no modelo do que num projeto.

> **Dica 2.5** — Esforce-se para construir um modelo conceitual sólido antes de começar o projeto.

A análise consiste em expandir a definição de requisitos num modelo conceitual. A técnica envolve comunicação de mão dupla com o cliente, em tentativas sucessivas de descrever o modelo.

Como todo o ciclo de desenvolvimento, a fase de análise é melhor abordada iterativamente. Cada novo requisito tenderá a sugerir algo em seu modelo mental. Seu trabalho é fazer malabarismo com todos os requisitos e restrições até conseguir tecer um padrão que sirva.

A Figura 2.2 ilustra a abordagem iterativa à fase de análise. O passo final é um dos mais importantes: mostrar o modelo documentado ao cliente. Use quaisquer meios de comunicação necessários — diagramas, tabelas ou desenhos animados — para transmitir seu entendimento ao cliente e obter o retorno necessário. Mesmo que você percorra esse laço cem vezes, vale o esforço.

*Figura 2.2: Uma abordagem iterativa à análise.*

Nas próximas três seções, exploraremos três técnicas para definir e documentar o modelo conceitual:

1. definir as interfaces
2. definir as regras
3. definir as estruturas de dados.

## Definindo as interfaces

> **Dica 2.6** — Primeiro, e mais importante, o modelo conceitual deve descrever as interfaces do sistema.

Teleska:

> A "especificação" basicamente trata do QUÊ. Em sua forma mais gloriosa, ela descreve como o sistema pareceria ao usuário — você poderia chamá-la de manual do usuário. Descubro que escrevo mais notas sobre a interação humana — como ela parecerá por fora — do que sobre a parte que realiza o trabalho. Por exemplo, incluirei uma listagem completa de ações de erro para mostrar o que acontece quando um erro em particular ocorre. Estranhamente, essa é a parte que leva mais tempo para implementar, de qualquer forma.
>
> Atualmente estou trabalhando num temporizador industrial de estado sólido para máquina de lavar. Nesse caso, a interface do usuário não é tão complexa. O que é complexo é a interface com a máquina de lavar, para a qual devo depender do cliente e da documentação que ele pode fornecer.
>
> A interface significativa é seja lá o que for os braços e as pernas do produto. Não faço a distinção entre hardware e software neste estágio inicial. Eles podem ser intercambiados na implementação.
>
> O processo de projetar hardware e o processo de projetar software são análogos. A maneira como projeto hardware é tratá-lo como uma caixa-preta. O painel frontal é entrada e saída. Você pode fazer o mesmo com software.
>
> Uso quaisquer técnicas, diagramas etc., para mostrar ao cliente como as entradas e saídas parecem, usando a descrição dele do que o produto tem de fazer. Mas, em paralelo, em minha própria mente, estou imaginando como isso será implementado. Estou avaliando se consigo fazer isso eficientemente. Então, para mim, não é uma caixa-preta, é uma caixa cinzenta. O projetista precisa ser capaz de ver dentro das caixas-pretas.
>
> Quando projeto um sistema que tem módulos diferentes, tento tornar o acoplamento tão racional e tão pequeno quanto possível. Mas sempre há dar e receber, já que você está comprometendo o ideal.
>
> Para o documento em si, uso DFDs [diagramas de fluxo de dados, que discutiremos mais tarde] e qualquer outro tipo de representação que eu possa mostrar ao meu cliente. Mostro-lhe tantos diagramas quantos posso para esclarecer meu entendimento. Geralmente não os uso quando chega a implementação. A prosa deve ser completa, mesmo sem referência aos diagramas.

> **Dica 2.7** — Decida cedo sobre o tratamento de erros e exceções como parte da definição da interface.

É verdade que, ao codificar para si mesmo, um programador frequentemente pode se concentrar primeiro em fazer o código rodar corretamente sob condições normais, depois se preocupar com o tratamento de erros mais tarde. Ao trabalhar para outra pessoa, porém, o tratamento de erros deve ser elaborado com antecedência. Essa é uma área frequentemente negligenciada pelo programador iniciante.

A razão pela qual é tão importante decidir sobre o tratamento de erros neste estágio é a ampla divergência em como os erros podem ser tratados. Um erro poderia ser:

- ignorado
- feito para definir uma bandeira indicando que um erro ocorreu, enquanto o processamento continua
- feito para interromper a aplicação imediatamente
- projetado para iniciar procedimentos para corrigir o problema e manter o programa rodando.

Há espaço para uma séria lacuna de comunicação se o grau de complexidade exigido no tratamento de erros não for fixado cedo. Obviamente, a escolha tem impacto tremendo no projeto e na implementação da aplicação.

> **Dica 2.8** — Desenvolva o modelo conceitual imaginando os dados viajando pelas partes do modelo e sendo objeto de ação delas.

Uma disciplina chamada análise estruturada [2] oferece algumas técnicas para descrever interfaces de maneiras que seus clientes entenderão facilmente. Uma dessas técnicas é chamada de "diagrama de fluxo de dados" (DFD), que Teleska mencionou.

Um diagrama de fluxo de dados, como o representado na Figura 2.3, enfatiza o que acontece com itens de dados à medida que viajam pelo sistema. Os círculos representam "transformações", funções que agem sobre a informação. As setas representam as entradas e saídas das transformações.

O diagrama representa um momento congelado do sistema em ação. Ele ignora a inicialização, as estruturas de laço e outros detalhes de programação que se relacionam com o tempo.

Três benefícios são reivindicados para o uso de DFDs:

*Figura 2.3: Um diagrama de fluxo de dados.*

Primeiro, eles falam em termos simples e diretos com o cliente. Se seu cliente concordar com o conteúdo do seu diagrama de fluxo de dados, você sabe que entende o problema.

Segundo, eles deixam você pensar em termos dos "quês" lógicos, sem ficar preso nos "comos" procedimentais, o que é consistente com a filosofia de ocultar informação, como discutimos no último capítulo.

Terceiro, eles concentram sua atenção nas interfaces com o sistema e entre módulos.

Os programadores Forth, porém, raramente usam DFDs, exceto para benefício do cliente. O Forth o incentiva a pensar em termos do modelo conceitual, e o uso implícito que o Forth faz de uma pilha de dados torna a passagem de dados entre módulos tão simples que geralmente pode ser tomada como garantida. Isso porque o Forth, usado adequadamente, se aproxima de uma linguagem funcional.

Para qualquer pessoa com alguns dias de familiaridade com o Forth, definições simples transmitem pelo menos tanto significado quanto os diagramas:

```
: request ( quantity part# -- )
   on-hand? IF transfer ELSE reorder THEN ;
: reorder   authorization? IF p.o. THEN ;
: p.o.   bookkeeping copy  receiving copy
   vendor mail-copy ;
```

Isso é pseudocódigo Forth. Nenhum esforço foi feito para determinar quais valores são realmente passados na pilha, porque isso é um detalhe de implementação. O comentário de pilha para REQUEST é usado apenas para indicar os dois itens de dados necessários para iniciar o processo.

(Se eu estivesse projetando essa aplicação, sugeriria que a interface do usuário fosse uma palavra chamada NEED, que tem esta sintaxe:

```
need 50 axles
```

NEED converte a quantidade num valor numérico na pilha, traduz a cadeia AXLES num número de peça, também na pilha, depois chama REQUEST. Tal comando deve ser definido apenas no nível mais externo.)

Johnson, da Moore Products Co., tem algumas palavras sobre pseudocódigo Forth:

> A IBM usa uma PDL (linguagem de projeto de programa) rigorosamente documentada. Usamos uma PDL aqui também, embora a chamemos de FDL, de linguagem de projeto Forth. Provavelmente vale a pena ter todos esses padrões, mas, uma vez que você esteja familiarizado com o Forth, o próprio Forth pode ser uma linguagem de projeto. Você só tem de deixar de fora as chamadas palavras de "ruído": C@, DUP, OVER etc., e mostrar apenas o fluxo básico. A maioria das pessoas do Forth provavelmente faz isso informalmente. Nós o fazemos propositalmente.

Durante uma de nossas entrevistas, perguntei a Moore se ele usava diagramas de qualquer tipo para planejar o modelo conceitual, ou se codificava direto em Forth. Sua resposta:

> O modelo conceitual é o Forth. Ao longo dos anos, aprendi a pensar dessa maneira.

Todos podem aprender a pensar dessa maneira?

> Tenho uma vantagem injusta. Codifiquei meu estilo de programação e outras pessoas o adotaram. Fiquei surpreso que isso tenha acontecido. E sinto-me numa vantagem adorável porque é o meu estilo que os outros estão aprendendo a emular. Eles podem aprender a pensar como eu penso? Imagino que sim. É só questão de prática, e eu tive mais prática.

## Definindo as regras

A maior parte dos seus esforços para definir um problema se concentrará em descrever a interface. Algumas aplicações também exigirão que você defina o conjunto de regras da aplicação.

Toda programação envolve regras. Geralmente essas regras são tão simples que dificilmente importa como você as expressa: "Se alguém apertar o botão, toque a campainha."

Algumas aplicações, porém, envolvem regras tão complicadas que não podem ser expressas em poucas frases em inglês. Algumas técnicas formais podem ser úteis para ajudar você a entender e documentar essas regras mais complicadas.

Eis um exemplo. Nossos requisitos pedem um sistema para calcular as cobranças em chamadas telefônicas de longa distância. Eis a explicação do cliente sobre sua estrutura de tarifas. (Eu inventei isso; não tenho ideia de como a companhia telefônica realmente calcula suas tarifas, exceto que eles cobram demais.)

Todas as cobranças são calculadas por minuto, de acordo com a distância em centenas de milhas, mais uma cobrança fixa. A cobrança fixa para chamadas de discagem direta durante dias de semana entre 8h e 17h é .30 pelo primeiro minuto, e .20 por cada minuto adicional; além disso, cada minuto é cobrado .12 por 100 milhas. A cobrança fixa para chamadas diretas durante dias de semana entre 17h e 23h é .22 pelo primeiro minuto, e .15 por cada minuto adicional; a tarifa de distância por minuto é .10 por 100 milhas. A cobrança fixa para chamadas diretas tarde durante dias de semana entre 23h ou a qualquer hora no sábado, domingos ou feriados é .12 pelo primeiro minuto, e .09 por cada minuto adicional; a tarifa de distância por minuto é .06 por 100 milhas. Se a chamada exigir assistência da telefonista, a cobrança fixa aumenta em .90, independentemente da hora.

Essa descrição está escrita em inglês comum e simples, e é bem um bocado. É difícil de seguir e, como um sótão abarrotado de pertences acumulados, pode até esconder alguns defeitos.

Ao construir um modelo conceitual para esse sistema, devemos descrever a estrutura de tarifas de maneira inequívoca e útil. O primeiro passo para limpar a bagunça envolve fatorar pedaços irrelevantes de informação — isto é, aplicar as regras de redundância limitada. Podemos melhorar muito essa afirmação dividindo-a em duas afirmações. Primeiro há a regra da hora do dia:

Chamadas durante dias de semana entre 8h e 17h são cobradas à tarifa "cheia". Chamadas durante dias de semana entre 17h e 23h são cobradas à tarifa "mais baixa". Chamadas feitas durante dias de semana entre 23h ou a qualquer hora no sábado, domingos ou feriados são cobradas à tarifa "mais baixa de todas".

Depois há a própria estrutura de tarifas, que deve ser descrita em termos de "tarifa do primeiro minuto", "tarifa do minuto adicional", "tarifa de distância" e "tarifa de assistência da telefonista".

> **Dica 2.9** — Fatore a fruta. (Não confunda maçãs com laranjas.)

Essas afirmações em prosa ainda são difíceis de ler, porém. Analistas de sistemas usam várias técnicas para simplificar essas afirmações: inglês estruturado, árvores de decisão e tabelas de decisão. Vamos estudar cada uma dessas técnicas e avaliar sua utilidade no ambiente Forth.

### Inglês estruturado

O inglês estruturado é uma espécie de pseudocódigo estruturado em que nossa afirmação de tarifas leria algo assim:

```
IF full rate
   IF direct-dial
      IF first-minute
         .30 + .12/100miles
      ELSE ( add'l- minute)
         .20 + .12/100miles
      ENDIF
   ELSE ( operator )
      IF first-minute
         1.20 + .12/100miles
      ELSE ( add'l- minute)
         .20 + .12/100miles
      ENDIF
   ENDIF
ELSE ( not-full-rate)
   IF lower-rate
      IF direct-dial
         IF first-minute
            .22 + .10/100miles
         ELSE ( add'l- minute)
            .15 + .10/100miles
         ENDIF
      ELSE ( operator)
         IF first-minute
            1.12 + .10/100miles
         ELSE ( add'l- minute)
            .15 + .10/100miles
         ENDIF
      ENDIF
   ELSE ( lowest-rate)
      IF direct-dial
         IF first-minute
            .12 + .06/100miles
         ELSE ( add'l- minute)
            .09 + .O6/100miles
         ENDIF
      ELSE ( operator)
         IF first-minute
            1.02 + .O6/100miles
         ELSE ( add'l- minute)
            .09 + .06/100miles
         ENDIF
      ENDIF
   ENDIF
ENDIF
```

Isso é simplesmente desajeitado. É difícil de ler, mais difícil de manter e o mais difícil de escrever. E, por tudo isso, é inútil no momento da implementação. Nem quero mais falar disso.

*Figura 2.4: Exemplo de uma árvore de decisão.*

### A árvore de decisão

A Figura 2.4 ilustra as regras de tarifas telefônicas por meio de uma árvore de decisão. A árvore de decisão é o método mais fácil de qualquer um para "seguir para baixo" para determinar o resultado de certas condições. Por essa razão, pode ser a melhor representação para mostrar ao cliente.

Infelizmente, a árvore de decisão é difícil de "seguir para cima", para determinar quais condições produzem certos resultados. Essa dificuldade inibe ver maneiras de simplificar o problema. A árvore obscurece o fato de que minutos adicionais custam o mesmo, quer a telefonista auxilie ou não. Você não consegue ver os fatos por causa da árvore.

### A tabela de decisão

A tabela de decisão, descrita a seguir, fornece a representação gráfica mais utilizável de regras compostas para o programador, e possivelmente também para o cliente. A Figura 2.5 mostra nossas regras de estrutura de tarifas em forma de tabela de decisão.

Na Figura 2.5 há três dimensões: o desconto da tarifa, se uma telefonista intervém, e minuto inicial versus minuto adicional.

Desenhar problemas com mais de duas dimensões fica um pouco complicado. Como você pode ver, essas dimensões adicionais podem ser representadas no papel como subdimensões dentro de uma dimensão externa. Todas as condições da subdimensão aparecem dentro de cada condição da dimensão externa. Em software, qualquer número de dimensões pode ser facilmente tratado, como veremos.

Todas as técnicas que descrevemos forçam você a analisar quais condições se aplicam a quais dimensões. Ao fatorar essas dimensões, duas regras se aplicam:

Primeiro, todos os elementos de cada dimensão devem ser mutuamente exclusivos. Você não coloca "primeiro minuto" na mesma dimensão que "discagem direta", porque eles não são mutuamente exclusivos.

Segundo, todas as possibilidades devem ser contabilizadas dentro de cada dimensão. Se houvesse outra tarifa para chamadas feitas entre 2h e 2h05, a tabela teria de ser ampliada.

Mas nossas tabelas de decisão têm outras vantagens só delas. A tabela de decisão não apenas lê bem para o cliente, mas realmente beneficia o implementador de várias maneiras:

- **Transferibilidade para código real.** Isso é particularmente verdadeiro em Forth, onde tabelas de decisão são fáceis de implementar numa forma muito semelhante ao desenho.
- **Capacidade de rastrear a lógica para cima.** Encontre uma condição e veja quais fatores a produziram.
- **Representação gráfica mais clara.** Tabelas de decisão servem como uma ferramenta melhor para o entendimento, tanto para o implementador quanto para o analista.

Diferentemente das árvores de decisão, essas tabelas de decisão agrupam os resultados de maneira graficamente significativa. A visualização de ideias ajuda no entendimento de problemas, particularmente aqueles complexos demais para serem percebidos de maneira linear.

Por exemplo, a Figura 2.5 mostra claramente que a cobrança por minutos adicionais não depende de a telefonista ter auxiliado ou não. Com esse novo entendimento, podemos desenhar uma tabela simplificada, como mostrado na Figura 2.6.

*Figura 2.5: A tabela de decisão.*

*Figura 2.6: Uma tabela de decisão simplificada.*

É fácil ficar tão enamorado das próprias ferramentas analíticas que se esquece do problema. O analista deve fazer mais do que levar todas as possibilidades de um problema até a enésima potência, como já vi autores de livros sobre análise estruturada recomendarem. Essa abordagem só aumenta a quantidade de detalhe disponível. O solucionador de problemas também deve tentar simplificar o problema.

> **Dica 2.10** — Você não entende um problema até conseguir simplificá-lo.

Se o objetivo da análise não é apenas o entendimento, mas a simplificação, então talvez tenhamos mais trabalho a fazer.

Nossa tabela de decisão revisada (Figura 2.6) mostra que a cobrança por milha depende apenas de a tarifa ser cheia, mais baixa ou a mais baixa de todas. Em outras palavras, ela está sujeita a apenas uma das três dimensões mostradas na tabela. O que acontece se dividirmos essa tabela em duas tabelas, como na Figura 2.7?

Agora estamos obtendo a resposta por meio de uma combinação de consulta a tabela e cálculo. A fórmula para a cobrança por minuto pode ser expressa como uma definição pseudo-Forth:

```
: per-minute-charge ( -- per-minute-charge )
        connect-charge mileage-charge + ;
```

O "+" agora aparece uma vez na definição, não nove vezes na tabela.

Levando o princípio do cálculo um passo adiante, observamos (ou lembramos da afirmação original do problema) que a assistência da telefonista meramente acrescenta uma cobrança única de .90 à cobrança total. Nesse sentido, a cobrança da telefonista não é função de nenhuma das três dimensões. Ela é mais apropriadamente expressa como um "cálculo lógico"; isto é, uma função que combina lógica com aritmética:

*Figura 2.7: A tabela de decisão seccionada.*

```
: ?assistance ( direct-dial-charge -- total-charge )
   operator? IF .90 + THEN ;
```

(Mas lembre-se, essa cobrança se aplica apenas ao primeiro minuto.)

Isso nos deixa com a tabela simplificada mostrada na Figura 2.8, e uma dependência maior de expressar cálculos. Agora estamos chegando a algum lugar.

Vamos voltar à nossa definição de PER-MINUTE-CHARGE:

```
: per-minute-charge ( -- per-minute-charge )
   connect-charge mileage-charge + ;
```

*Figura 2.8: A tabela de decisão sem envolvimento da telefonista representado.*

Vamos ser mais específicos sobre as regras para a cobrança de conexão e para a cobrança de milhagem.

A cobrança de conexão depende de o minuto ser o primeiro ou um minuto adicional. Como há dois tipos de cobranças por minuto, talvez seja mais fácil reescrever PER-MINUTE-CHARGE como duas palavras diferentes.

Vamos supor que construiremos um componente que buscará as tarifas apropriadas na tabela. A palavra 1MINUTE obterá a tarifa para o primeiro minuto; +MINUTES obterá a tarifa para cada minuto adicional. Ambas essas palavras dependerão da hora do dia para determinar se usam as tarifas cheia, mais baixa ou a mais baixa de todas.

Agora podemos definir o par de palavras para substituir PER-MINUTE-CHARGE:

```
: first ( -- charge )
  1minute ?assistance   mileage-charge + ;
: per-additional ( -- charge )
   +minutes mileage-charge + ;
```

Qual é a regra para a cobrança de milhagem? Muito simples. É a tarifa (por cem milhas) vezes o número de milhas (em centenas). Vamos supor que podemos definir a palavra MILEAGE-RATE, que buscará a tarifa de milhagem na tabela:

```
: mileage-charge ( -- charge )
   #miles @ mileage-rate * ;
```

Finalmente, se soubermos o número total de minutos de uma chamada, agora podemos calcular a cobrança total de discagem direta:

```
: total   ( -- total-charge )
   first                                \ first minute rate
   ( #minutes) 1-                       \ additional minutes
      per-additional *                  \ times the rate
   + ;                                  \ added together
```

Expressamos as regras deste problema em particular por meio de uma combinação de tabelas simples e cálculos lógicos.

(Algumas notas finais sobre este exemplo: escrevemos algo muito próximo de uma aplicação Forth rodando. Mas é apenas pseudocódigo. Evitamos manipulações de pilha supondo que os valores estarão de alguma forma na pilha onde os comentários indicam. Também usamos nomes com hífen porque eles podem ser mais legíveis para o cliente. Nomes curtos são preferidos em código real — veja o Capítulo Cinco.)

Desvelaremos o código acabado para este exemplo no Capítulo Oito.

## Definindo as estruturas de dados

Depois de definir as interfaces, e às vezes definir as regras, ocasionalmente você precisará definir certas estruturas de dados também. Não estamos nos referindo aqui à implementação das estruturas de dados, mas sim a uma descrição do modelo conceitual delas.

Se você estiver automatizando um índice de biblioteca, por exemplo, uma porção crucial da sua análise dirá respeito ao desenvolvimento da estrutura lógica de dados. Você terá de decidir que informação será guardada para cada livro: título, autor, assunto etc. Esses "atributos" comporão uma "entidade" (conjunto de registros relacionados) chamada BOOKS. Depois você terá de determinar quais outras estruturas de dados serão exigidas para deixar os usuários pesquisarem os BOOKS eficientemente.

Certas restrições também afetarão o modelo conceitual da estrutura de dados. No exemplo do índice de biblioteca, você precisa saber não apenas de que informação os usuários precisam, mas também quanto tempo eles estão dispostos a esperar para obtê-la.

Por exemplo, os usuários podem solicitar listagens de tópicos por ano de publicação — digamos, tudo sobre lingerie feminina entre 1900 e 1910. Se eles esperam obter essa informação num estalo de cinta-liga, você terá de indexar por anos e por tópicos. Se eles puderem esperar um dia, você pode simplesmente deixar o computador pesquisar por todos os livros da biblioteca.

## Alcançando a simplicidade

> **Dica 2.11** — Mantenha simples.

Enquanto você dá esses passos cruciais iniciais rumo ao entendimento do problema, tenha em mente o velho ditado:

Dadas duas soluções para um problema, a correta é a mais simples.

Isso é especialmente verdadeiro em projeto de software. A solução mais simples frequentemente é mais difícil de descobrir, mas, uma vez encontrada, ela é:

- mais fácil de entender
- mais fácil de implementar
- mais fácil de verificar e depurar
- mais fácil de manter
- mais compacta
- mais eficiente
- mais divertida

Um dos defensores mais convincentes da simplicidade é Moore:

Dadas duas soluções adequadas, a correta é a mais simples.

> Você precisa de uma sensação do tamanho do problema. Quanto código deve levar para implementar a coisa? Um bloco? Três? Acho que essa é uma ferramenta de projeto muito útil. Você quer sentir no estômago se é um problema trivial ou um problema maior, quanto tempo e esforço você deve gastar nele.
>
> Quando terminar, olhe para trás e diga: "Cheguei a uma solução que é razoável?" Se a sua solução enche seis telas, pode parecer que você usou uma marreta para matar um mosquito. Sua imagem mental está desproporcional à significância do problema.
>
> Já vi programas de física nuclear com centenas de milhares de linhas de FORTRAN. Seja lá o que esse código faça, ele não justifica centenas de milhares de linhas de código. Provavelmente seus escritores supergeneralizaram o problema. Eles resolveram um grande problema do qual suas necessidades reais são um subconjunto. Violaram o princípio de que a solução deve corresponder ao problema.

> **Dica 2.12** — A generalidade geralmente envolve complexidade. Não generalize sua solução mais do que será exigido; em vez disso, mantenha-a mudável.

Moore continua:

> Dado um problema, você pode codificar uma solução para ele. Tendo feito isso, e encontrado certas desagradabilidades nele, você pode voltar e mudar o problema, e acabar com uma solução mais simples.
>
> Há uma classe de otimização de dispositivos — minimizar o número de portas num circuito — em que você tira proveito da situação "não importa" (*don't care*). Elas ocorrem seja porque um caso não surgirá na prática, seja porque você realmente não se importa. Mas a especificação frequentemente é escrita por pessoas que não têm apreciação por programação. O projetista pode ter especificado cuidadosamente todos os casos, mas não lhe disse, o programador, quais casos são realmente importantes.
>
> Se você estiver livre para voltar e argumentar com ele e tirar proveito dos "não importas", você pode chegar a uma solução mais simples.
>
> Tome uma aplicação de engenharia, como uma prensa de pó metálico de 75 toneladas, estampando coisas. Eles querem instalar um computador para controlar as válvulas no lugar do controle hidráulico usado anteriormente. Que tipo de especificação você receberá do engenheiro? Muito provavelmente os sensores foram colocados por conveniência do ponto de vista eletromecânico. Agora eles poderiam ser colocados em outro lugar, mas o engenheiro esqueceu. Se você exigir explicações, pode chegar mais perto do mundo real e mais longe do modelo deles do mundo.
>
> Outro exemplo é o algoritmo PID (proporcional, integração e diferenciação) para servos. Você tem um termo que integra, outro que diferencia e um terceiro que suaviza. Você os combina com 30% de integração, 10% de diferenciação, ou o que quer que seja. Mas é só um filtro digital. Costumava ser conveniente nos dias analógicos separar certos termos do filtro digital e dizer: "Este é o integrador e este é o diferenciador. Farei este com um capacitor e aquele com um indutor."
>
> Novamente, os escritores de especificações modelarão a solução analógica, que estava modelando a solução eletromecânica, e eles estão a vários modelos de distância da realidade. Na verdade, você pode substituí-los todos por dois ou três coeficientes num filtro digital, para uma solução muito mais limpa, simples e eficiente.

> **Dica 2.13** — Volte ao que era o problema antes de o cliente tentar resolvê-lo. Explore os "não importas".

Moore continua:

> Às vezes as possibilidades de simplificação não são imediatamente óbvias. Há esse problema de dar zoom numa tela gráfica digitalizada, como sistemas CAD. Você tem uma imagem na tela e quer dar zoom numa porção para ver os detalhes.
>
> Eu costumava implementar de modo que você move o cursor até a posição de interesse, depois aperta um botão, e ele dá zoom até você ter uma janela do tamanho desejado. Era assim que eu sempre tinha feito. Até perceber que aquilo era estúpido. Eu nunca precisei dar zoom com resolução tão fina.
>
> Assim, em vez de mover o cursor um pixel de cada vez, salto o cursor por unidades de, digamos, dez. E, em vez de aumentar o tamanho da caixa, salto o tamanho da caixa. Você não tem escolha de tamanhos. Você dá zoom por um fator de quatro. Os tamanhos intermediários não são interessantes. Você pode fazê-lo quantas vezes quiser.
>
> Ao quantizar as coisas de maneira bastante brutal, você torna mais fácil trabalhar com elas, mais responsivo e mais simples.

> **Dica 2.14** — Para simplificar, quantize.

Moore conclui:

> É preciso arrogância para voltar e dizer: "Você não quis dizer isso de verdade", ou "Você se importaria se eu tirasse esta página e a substituísse por esta expressão?" Eles ficam aborrecidos. Querem que você faça o que lhe disseram para fazer.
>
> LaFarr Stuart adotou essa atitude quando reprojetou o Forth [3]. Ele não gostava do buffer de entrada, então implementou o Forth sem ele, e descobriu que realmente não precisava de um buffer de entrada.
>
> Se você puder melhorar o problema, é uma grande situação em que estar. É muito mais divertido reprojetar o mundo do que implementá-lo.
# Thinking Forth — Leo Brodie

*Uma solução generalizada em excesso.*

Programadores eficazes aprendem a ser diplomáticos e a formular suas abordagens de maneiras não ameaçadoras: “Quais seriam as consequências de substituir isso por aquilo?” etc.

Ainda outra maneira de simplificar um problema é esta:

> **Dica 2.15** — Para simplificar, mantenha o usuário longe de encrenca.

Suponha que você esteja projetando parte de um processador de textos que exibe na tela um diretório de documentos armazenados, um por linha. Você planeja que o usuário possa mover o cursor para junto do nome de qualquer documento e depois digitar um comando de uma letra indicando a ação escolhida: “p” para imprimir, “e” para editar etc.

Inicialmente, parece aceitável deixar o usuário mover o cursor para qualquer lugar da tela. Isso significa que os lugares onde já há texto precisam ser protegidos contra sobrescrita. Isso implica um conceito de “campos protegidos” e um tratamento especial. Uma abordagem mais simples confina o cursor a certos campos, possivelmente usando vídeo reverso para que o usuário veja o tamanho do campo permitido.

Outro exemplo ocorre quando uma aplicação pede ao usuário um valor numérico. Muitas vezes vemos aplicações assim que não conferem a entrada até você pressionar “Return”, momento em que o sistema responde com uma mensagem de erro como “número inválido”. É tão fácil — provavelmente mais fácil — conferir cada tecla à medida que ela é digitada e simplesmente não permitir que caracteres não numéricos apareçam.

> **Dica 2.16** — Para simplificar, aproveite o que está disponível.

Michael LaManna, programador Forth de Long Island, Nova York, comenta:

> Sempre tento projetar a aplicação no processador mais poderoso que consigo ter em mãos. Se puder escolher entre desenvolver num sistema baseado no 68000 e num sistema baseado no 6809, vou para o sistema baseado no 68000. O próprio processador é tão poderoso que cuida de muitos detalhes que, de outro modo, eu talvez tivesse de resolver sozinho. [No MCS-FORTH do MC-1000, o processador é o Z80A; a lição se inverte em parte: convém projetar já pensando nos limites reais da máquina.]
>
> Se mais tarde eu tiver de voltar e reescrever partes da aplicação para um processador mais simples, tudo bem. Pelo menos não terei desperdiçado meu tempo.

Uma palavra de cautela: se você estiver usando um componente existente para simplificar seu protótipo, não deixe o componente afetar seu projeto. Você não quer que o projeto dependa das entranhas do componente.

## Orçamento e cronograma

Outro aspecto importante da fase de análise é calcular o preço. Mais uma vez, esse processo é muito mais difícil do que pareceria. Se você não conhece o problema até resolvê-lo, como poderia saber quanto tempo levará para resolvê-lo?

Planejamento cuidadoso é essencial, porque as coisas sempre levam mais tempo do que você espera. Tenho uma teoria sobre isso, baseada nas leis da probabilidade:

> **Dica 2.17** — O tempo médio para fazer um acréscimo de “duas horas” a uma aplicação é de aproximadamente 12 horas.

Imagine o seguinte cenário: você está no meio da escrita de uma grande aplicação quando, de repente, lhe ocorre acrescentar algum recurso relativamente simples. Você acha que levará cerca de duas horas, então, sem mais planejamento, simplesmente faz.

Considere: são duas horas de tempo de codificação. O tempo de projeto você não conta, porque percebeu a necessidade — e o projeto — num lampejo de brilhantismo enquanto trabalhava na aplicação. Então você estima duas horas.

Mas considere as seguintes possibilidades:

1. Sua implementação tem um defeito. Depois de duas horas, não funciona. Então você gasta mais duas horas recodificando. (Total: 4.)
2. OU, antes de implementá-lo, você percebeu que seu projeto inicial não funcionaria. Você gasta duas horas reprojetando. Essas duas horas contam. Mais outras duas horas codificando. (Total: 4.)
3. OU, você implementa o primeiro projeto antes de perceber que o projeto não funcionaria. Então reprojeta (mais duas horas) e reimplementa (mais duas). (Total: 6.)
4. OU, você implementa o primeiro projeto, codifica, encontra um defeito, reescreve o código, encontra uma falha de projeto, reprojeta, recodifica, encontra um defeito no código novo, recodifica de novo. (Total: 10.)

Você vê como a coisa vira uma bola de neve?

5. Agora você tem de documentar seu novo recurso. Acrescente duas horas ao acima. (Total: 12.)
6. Depois de gastar de 2 a 12 horas instalando e depurando seu novo recurso, você de repente descobre que o elemento Y da sua aplicação explode. Pior ainda: você não tem ideia do porquê. Você gasta duas horas lendo despejos de memória tentando adivinhar a razão. Quando descobre, gasta até 12 horas adicionais reprojetando o elemento Y. (Total: 26.) Depois tem de documentar a mudança de sintaxe que fez no elemento Y. (Total: 27.)

*O saber convencional reverencia a complexidade.*

Isso é um total de mais de três homens-dia. Se todos esses infortúnios o atingissem de uma vez, você chamaria os homens de jaleco branco. Raramente fica tão ruim assim, é claro, mas as probabilidades são decididamente contrárias a qualquer projeto ser tão fácil quanto você acha que será.

Como você pode melhorar suas chances de julgar corretamente as necessidades de tempo? Muitos bons livros foram escritos sobre esse tema, notadamente *The Mythical Man-Month*, de Frederick P. Brooks Jr. [4]. Tenho pouco a acrescentar a esse corpo de conhecimento, exceto algumas observações pessoais.

1. Não chute um total. Divida o problema nas menores partes possíveis e depois estime o tempo de cada parte. A soma das partes é sempre maior do que aquilo que você teria chutado para o total. (O todo parece ser menor do que a soma das partes.)
2. Ao enumerar as partes, separe aquelas que você entende bem o suficiente para arriscar um chute daquelas que não entende. Para a segunda categoria, dê ao cliente uma faixa.
3. Um pouco de psicologia: sempre dê ao seu cliente algumas opções. Clientes gostam de opções. Se você disser: “Isso lhe custará US$ 6.000”, o cliente provavelmente responderá: “Eu realmente gostaria de gastar US$ 4.000.” Isso coloca você na posição de aceitar ou ficar sem o trabalho.

   Mas se você disser: “Você tem uma escolha: por US$ 4.000, faço ele atravessar o arco andando; por US$ 6.000, faço ele pular através do arco. Por US$ 8.000, faço ele dançar através do arco acenando bandeiras, jogando confete e cantando ‘Roll Out the Barrel’.”

   A maioria dos clientes opta por pular através do arco.

> **Dica 2.18** — Tudo leva mais tempo do que você pensa, inclusive pensar.

## Revisando o modelo conceitual

A caixa final da nossa roda analítica iterativa está rotulada “Mostrar o modelo ao cliente”. Com as ferramentas que delineamos neste capítulo, esse trabalho deve ser fácil de fazer.

Ao documentar a especificação de requisitos, lembre-se de que especificações são como bonecos de neve. Podem estar congeladas agora, mas se deslocam, escorregam e derretem quando o calor aperta. Quer você escolha diagramas de fluxo de dados ou pseudocódigo Forth direto, prepare-se para o grande degelo lembrando-se de aplicar os conceitos de redundância limitada.

Mostre o modelo conceitual documentado ao cliente. Quando o cliente finalmente estiver satisfeito, você estará pronto para o próximo grande passo: o projeto!

## Referências

[1] Kim Harris, “The Forth Philosophy”, *Dr. Dobb's Journal*, vol. 6, n.º 9, n.º 59 (set. 81), pp. 6–11.

[2] Victor Weinberg, *Structured Analysis*, Englewood Cliffs, N.J.: Prentice-Hall, Inc., 1980.

[3] LaFarr Stuart, “LaFORTH”, *1980 FORML Proceedings*, p. 78.

[4] Frederick P. Brooks Jr., *The Mythical Man-Month*, Reading, Massachusetts, Addison-Wesley, 1975.

# Três — Projeto preliminar / Decomposição

Supondo que você tenha alguma ideia do que seu programa deve realizar, é hora de começar o projeto. A primeira etapa, o projeto preliminar, concentra-se em encolher seu problema montanhoso em montículos administráveis.

Neste capítulo, discutiremos duas maneiras de decompor sua aplicação Forth.

## Decomposição por componente

Já aconteceu algo assim com você? Você vem planejando há três meses tirar férias de fim de semana nas montanhas. Vem fazendo listas do que levar e sonhando acordado com as encostas.

Enquanto isso, você está decidindo o que vestir no casamento da sua prima no próximo sábado. Eles são do tipo informal, e você não quer se vestir demais. Ainda assim, casamento é casamento. Talvez você deva alugar um smoking mesmo assim.

Com todo esse planejamento, só na quinta-feira você percebe que os dois eventos coincidem. Você tem palavrões para momentos assim.

Como tal lapso mental é possível, em alguém tão inteligente quanto você? Aparentemente, a mente humana realmente faz ligações entre memórias. Ideias novas são de algum modo acrescentadas a caminhos existentes de pensamentos relacionados.

*Figura 3.1: Poças de pensamento ainda não ligadas.*

No infortúnio que acabamos de descrever, nenhuma conexão foi feita entre as duas poças de pensamento ligadas separadamente até quinta-feira. O conflito provavelmente ocorreu quando alguma entrada nova (algo tão trivial quanto ouvir a previsão do tempo de sábado) foi ligada às duas poças de pensamento. Um relâmpago de percepção arqueou entre as poças, seguido inexoravelmente por um pânico trovejante.

Uma ferramenta simples foi inventada para evitar tais desastres. Chama-se calendário. Se você tivesse registrado os dois planos no mesmo calendário, teria visto o outro evento agendado, algo que seu cérebro não fez, apesar de toda a sua intrincada magnificência.

> **Dica 3.1** — Para ver a relação entre duas coisas, coloque-as perto uma da outra. Para lembrar-se da relação, mantenha-as juntas.

Esses truísmos se aplicam ao projeto de software, particularmente à fase de projeto preliminar. Essa fase é tradicionalmente aquela em que o projetista disseca uma grande aplicação em módulos menores, do tamanho de um programador.

No Capítulo Um, descobrimos que aplicações podem ser convenientemente decompostas em componentes.

> **Dica 3.2** — O objetivo do projeto preliminar é determinar quais componentes são necessários para cumprir os requisitos.

Por exemplo, você pode ter uma aplicação em que eventos devem ocorrer segundo algum cronograma predeterminado. Para gerenciar o agendamento, você poderia primeiro projetar algumas palavras para constituir um “léxico de construção de cronogramas”. Com essas palavras, você poderá descrever a ordem dos eventos que devem ocorrer dentro da sua aplicação.

Assim, dentro de um único componente, você não só compartilhará informações, como também resolverá conflitos potenciais. A abordagem errada seria deixar cada módulo funcional “saber” coisas sobre seu cronograma que pudessem entrar em conflito com o cronograma de outro módulo.

Como você pode saber, ao projetar um componente, quais comandos os componentes usuários precisarão? Admite-se: isso é um problema do tipo “o ovo ou a galinha”. Mas programadores Forth lidam com isso do mesmo modo que galinhas e ovos: iterativamente.

Se o componente for bem projetado, a completude não importa. Na verdade, um componente só precisa bastar para o projeto da iteração atual. Nenhum componente deve ser considerado um “livro fechado” até que a aplicação tenha sido concluída — o que, no caso de aplicações mantidas, é nunca.

Como exemplo, imagine que seu produto precise “conversar” com outras máquinas no mundo exterior por meio de um chip universal de E/S que faz parte do seu sistema. Esse chip em particular tem um “registrador de controle” e um “registrador de dados”. Numa aplicação mal projetada, pedaços de código por todo o programa acessariam o chip de comunicação simplesmente invocando a instrução `OUT` para colocar um byte de comando apropriado no registrador de comando. Isso torna toda a aplicação desnecessariamente dependente daquele chip em particular — muito arriscado. [No MCS-FORTH do MC-1000, o equivalente é não espalhar acessos diretos às portas de vídeo, som e expansão; concentre-os num léxico próprio.]

Em vez disso, programadores Forth escreveriam um componente para controlar o chip de E/S. Esses comandos teriam nomes lógicos e uma interface conveniente (geralmente a pilha do Forth) para permitir o uso pelo resto da aplicação.

Para qualquer iteração do projeto do seu produto, você implementaria apenas os comandos necessários até então — não todos os códigos válidos que poderiam ser enviados ao “registrador de controle”. Se mais tarde no ciclo do projeto você perceber que precisa de um comando adicional, digamos, um para mudar a taxa de transmissão (*baud rate*), o novo comando seria acrescentado ao léxico do chip de E/S, não ao código necessário para ajustar a taxa de transmissão. Não há penalidade por fazer essa mudança, exceto os poucos minutos (no máximo) que leva para editar e recompilar.

> **Dica 3.3** — Dentro de cada componente, implemente apenas os comandos necessários para a iteração atual. (Mas não impeça acréscimos futuros.)

O que acontece dentro de um componente é, em grande parte, assunto dele. Não é necessariamente mau estilo definições dentro do componente compartilharem informações redundantes.

Por exemplo, um registro numa certa estrutura de dados tem catorze bytes de comprimento. Uma definição no componente avança um ponteiro 14 bytes para apontar para o próximo registro; outra definição decrementa o ponteiro em 14 bytes.

Enquanto esse número 14 permanecer um “segredo” do componente e não for usado em outro lugar, você não precisa defini-lo como constante. Basta usar o número 14 nas duas definições:

```forth
: +record 14 record# +! ;
: -record -14 record# +! ;
```

Por outro lado, se o valor for necessário fora do componente, ou se for usado várias vezes dentro do componente e houver boa chance de ele mudar, é melhor escondê-lo atrás de um nome:

```forth
14 Constant /record
: +record /record record# +! ;
: -record /record negate record# +! ;
```

(O nome `/RECORD`, por convenção, significa “bytes por registro”.)

## Exemplo: um editor minúsculo

Vamos aplicar a decomposição por componente a um problema real. Seria bom projetar uma grande aplicação aqui mesmo no Capítulo Três, mas, infelizmente, não temos espaço e, além disso, nos desviaríamos tentando entender a aplicação.

Em vez disso, tomaremos um componente de uma grande aplicação que já foi decomposta. Projetaremos esse componente decompondo-o ainda mais, em subcomponentes.

Imagine que precisamos criar um editor minúsculo que permitirá aos usuários mudar o conteúdo de campos de entrada na tela do terminal. Por exemplo, a tela poderia parecer-se com isto:

```text
Name of Member        Justine Time
```

O editor fornecerá três modos para os usuários mudarem o conteúdo do campo de entrada:

**Sobrescrever.** Digitar caracteres comuns sobrescreve quaisquer caracteres que estavam lá antes.

**Apagar.** Pressionar a combinação de teclas “Ctrl D” apaga o caractere sob o cursor e desliza os caracteres restantes para a esquerda.

**Inserir.** Pressionar a combinação de teclas “Ctrl I” coloca o editor no “Modo de Inserção”, em que digitar caracteres comuns em seguida os insere na posição do cursor, deslizando os caracteres restantes para a direita.

Como parte do modelo conceitual, também devemos considerar o tratamento de erros ou exceções; por exemplo: qual é o limite do campo? O que acontece no modo de inserção quando os caracteres transbordam pela direita? etc.

Essa é toda a especificação que temos agora. O resto é conosco.

Vamos tentar determinar de quais componentes precisaremos. Primeiro, o editor reagirá a teclas digitadas no teclado. Portanto, precisaremos de um interpretador de teclas — algum tipo de rotina que aguarda teclas e as combina com uma lista de operações possíveis. O interpretador de teclas é um componente, e seu léxico consistirá de uma única palavra. Como essa palavra permitirá editar um campo, chamemos a palavra de `EDIT`.

As operações invocadas pelo interpretador de teclas comporão um segundo léxico. As definições nesse léxico executarão as várias funções requeridas. Uma palavra poderia chamar-se `DELETE`, outra `INSERT` etc. Como cada um desses comandos será invocado pelo interpretador, cada um deles processará uma única tecla.

Abaixo desses comandos deve ficar um terceiro componente, o conjunto de palavras que implementam a estrutura de dados a ser editada.

Finalmente, precisaremos de um componente para exibir o campo na tela de vídeo. Por simplicidade, planejemos criar uma única palavra, `REDISPLAY`, para reexibir o campo inteiro depois que cada tecla for pressionada.

```forth
: editor    BEGIN    key   revise    redisplay    ... UNTIL ;
```

*Figura 3.2: Decomposição generalizada do problema do Editor Minúsculo.*

Essa abordagem separa revisar o buffer de atualizar a exibição. Por enquanto, concentraremos-nos apenas em revisar o buffer.

Vamos olhar cada componente separadamente e tentar determinar as palavras de que cada um precisará. Podemos começar considerando os eventos que devem ocorrer dentro das três funções de edição mais importantes: sobrescrever, apagar e inserir. Poderíamos desenhar algo como o seguinte no verso de um cardápio velho de pizza (não prestaremos muita atenção ao tratamento de exceções na presente discussão):

**Para sobrescrever:**

Armazenar o novo caractere no byte apontado pelo ponteiro.

```text
F U N K T I O N A L I T Y
        ^
F U N C T I O N A L I T Y
```

Avançar o ponteiro (a menos que esteja no fim do campo).

```text
F U N ^
      C T I O N A L I T Y
        ^
```

**Para apagar:**

Copiar para a esquerda, por uma posição, a cadeia que começa uma posição à direita do ponteiro.

```text
F U N C T I O N S A L I T Y
                    ^
F U N C T I O N A L I T Y Y
                    ^
F U N C T I O N A L I T Y
                    ^
```

Armazenar um “espaço” na última posição da linha.

**Para inserir:**

Copiar para a direita, por uma posição, a cadeia que começa no ponteiro.

```text
F U N T I O N A L I T Y
        ^
F U N T T I O N A L I T Y
        ^
F U N C T I O N A L I T Y
```

Armazenar o novo caractere no byte apontado pelo ponteiro.

```text
F U N ^
      C T I O N A L I T Y
        ^
```

Avançar o ponteiro (a menos que esteja no fim do campo).

Acabamos de desenvolver os algoritmos para o problema em questão.

Nosso próximo passo é examinar esses três procedimentos essenciais, procurando “nomes” úteis — isto é, procedimentos ou elementos que possam:

1. possivelmente ser reutilizados, ou
2. possivelmente mudar.

Descobrimos que os três procedimentos usam algo chamado “ponteiro”. Precisamos de dois procedimentos:

1. para obter o ponteiro (se o próprio ponteiro for relativo, essa função executará algum cálculo);
2. para avançar o ponteiro.

Espere: três procedimentos:

3. para mover o ponteiro para trás,

porque vamos querer “teclas de cursor” para mover o cursor para a frente e para trás sem alterações de edição.

Esses três operadores referir-se-ão todos a um ponteiro físico em algum lugar da memória. Onde ele é guardado e como (relativo ou absoluto) deve ficar escondido dentro desse componente.

Vamos tentar reescrever esses algoritmos em código:

```forth
: key# ( returns value of key last pressed ) ... ;
: position ( returns address of character pointed-to) ;
: forward ( advance pointer, stopping at last position) ;
: backward ( decrement pointer, stopping at first position) ;
: overwrite   key# position c! forward ;
: insert   slide> overwrite ;
: delete   slide< blank-end ;
```

Para copiar o texto para a esquerda e para a direita, tivemos de inventar dois novos nomes pelo caminho, `SLIDE<` e `SLIDE>` (pronunciados “slide-backwards” e “slide-forwards”, respectivamente). Ambos certamente usarão `POSITION`, mas também devem apoiar-se num elemento cuja consideração adiamos: uma maneira de “saber” o comprimento do campo. Podemos enfrentar esse aspecto quando chegarmos a escrever o terceiro componente. Mas veja o que já descobrimos: podemos descrever “Inserir” simplesmente como “`SLIDE> OVERWRITE`”.

Em outras palavras, “Inserir” na verdade usa “Sobrescrever”, embora pareçam existir no mesmo nível (pelo menos para um Programador Estruturado).

Em vez de sondar mais fundo o terceiro componente, vamos expor o que sabemos sobre o primeiro componente, o interpretador de teclas. Primeiro devemos resolver o problema do “modo de inserção”. Acontece que “inserir” não é apenas algo que acontece quando você pressiona certa tecla, como apagar é. Em vez disso, é uma maneira diferente de interpretar algumas das teclas possíveis.

Por exemplo, no modo “sobrescrever”, um caractere comum é armazenado na posição atual do cursor; mas no “modo de inserção”, o restante da linha deve primeiro ser deslocado para a direita. E a tecla de retrocesso (*backspace*) também funciona de maneira diferente quando o editor está no Modo de Inserção.

Como há dois modos, “inserindo” e “não inserindo”, o interpretador de teclas deve associar as teclas a dois conjuntos possíveis de procedimentos nomeados.

Podemos escrever nosso interpretador de teclas como uma tabela de decisão (preocupando-nos com a implementação depois):

| Tecla | Não inserindo | Inserindo |
|---|---|---|
| Ctrl-D | `DELETE` | `INSERT-OFF` |
| Ctrl-I | `INSERT-ON` | `INSERT-OFF` |
| backspace | `BACKWARD` | `INSERT<` |
| seta para a esquerda | `BACKWARD` | `INSERT-OFF` |
| seta para a direita | `FORWARD` | `INSERT-OFF` |
| return | `ESCAPE` | `INSERT-OFF` |
| qualquer imprimível | `OVERWRITE` | `INSERT` |

Colocamos os tipos possíveis de teclas na coluna da esquerda, o que elas fazem normalmente na coluna do meio e o que fazem no “modo de inserção” na coluna da direita.

Para implementar o que acontece quando “backspace” é pressionado enquanto se está no Modo de Inserção, acrescentamos um novo procedimento:

```forth
: insert<      backward    slide< ;
```

(mover o cursor para trás, sobre o último caractere digitado, e depois deslizar tudo à direita para a esquerda, cobrindo o erro).

Essa tabela parece ser a expressão mais lógica do problema no nível atual. Guardaremos a implementação para depois (Capítulo Oito).

Agora demonstraremos o tremendo valor dessa abordagem em termos de facilidade de manutenção. Vamos lançar uma bola curva em nós mesmos — uma grande mudança de planos!

## Mantendo uma aplicação baseada em componentes

Como nosso projeto se sairá diante de mudanças? Imagine o seguinte cenário:

Originalmente, supusemos que poderíamos atualizar a exibição de vídeo simplesmente redigitando o campo toda vez que uma tecla fosse pressionada. Chegamos até a implementar o código em nosso computador pessoal, com seu vídeo mapeado em memória que atualiza uma linha inteira num piscar de um ciclo de varredura. Mas agora nosso cliente quer que a aplicação rode numa rede baseada em telefone, com toda a E/S sendo feita a uma taxa de transmissão não tão rápida. Como alguns dos nossos campos de entrada são quase tão largos quanto a tela de vídeo, talvez 65 caracteres, simplesmente leva tempo demais atualizar a linha inteira a cada tecla. [No MC-1000, a tela é memória de vídeo paginada sobre a RAM; redesenhar só o trecho alterado continua sendo a economia relevante, sobretudo em modos gráficos.]

Temos de mudar a aplicação para atualizar apenas a parte do campo que realmente muda. Em “inserir” e “apagar”, isso significaria o texto à direita do cursor. Em “sobrescrever”, significaria mudar apenas o único caractere que está sendo sobrescrito.

Essa mudança é significativa. A função de atualização de vídeo, que relegamos levianamente ao interpretador de teclas, agora deve depender de quais funções de edição ocorrem. Como descobrimos, os nomes mais importantes necessários para implementar o interpretador de teclas são:

```text
FORWARD
BACKWARD
OVERWRITE
INSERT
DELETE
INSERT<
```

Nenhuma de suas descrições faz qualquer referência ao processo de atualização de vídeo, porque originalmente se supôs que isso aconteceria depois.

Mas as coisas não são tão ruins quanto parecem. Olhando para isso agora, o processo `OVERWRITE` poderia facilmente incluir um comando para digitar o novo caractere onde está o cursor do terminal. E `SLIDE<` e `SLIDE>` poderiam incluir comandos para digitar tudo à direita de `POSITION`, inclusive, e depois recolocar o cursor do terminal em sua posição atual.

Aqui estão nossos nomes de procedimentos revisados. Os comandos recém-acrescentados estão em negrito no original:

```forth
: overwrite key# position c! key# emit forward ;
: retype ( type from urrent position to
    end of field and reset ursor) ;
: insert    slide> retype overwrite ;
: delete    slide< blank-end retype ;
```

Como essas são as únicas três funções que mudam a memória, são as únicas três funções que precisam atualizar a tela. Essa ideia é crítica. Devemos ser capazes de fazer tais afirmações para assegurar a correção do programa. A afirmação é intrínseca à natureza do problema.

Note que o problema adicional da atualização de vídeo acrescenta um “ponteiro” adicional: a posição atual do cursor na tela. Mas a decomposição por componente nos encorajou a ver o processo `OVERWRITE` como mudando tanto o campo de dados quanto a visão de vídeo dele; semelhantemente com `SLIDE<` e `SLIDE>`. Por essa razão, parece natural agora manter apenas um ponteiro real — um relativo — a partir do qual podemos calcular o endereço dos dados na memória ou o número da coluna na tela.

Como a natureza do ponteiro está inteiramente escondida dentro dos três processos `POSITION`, `FORWARD` e `BACKWARD`, podemos acomodar prontamente essa abordagem, mesmo que ela não tenha sido nossa primeira abordagem.

Essa mudança pode ter parecido simples o bastante aqui — até óbvia. Se foi assim, é porque a técnica assegura um projeto flexível. Se tivéssemos usado uma abordagem tradicional — se tivéssemos projetado segundo a estrutura, ou segundo a transformação de dados por meio de processos sequenciais —, nosso projeto quebradiço teria sido despedaçado pela mudança.

Para provar essa afirmação, teremos de começar tudo de novo, do zero.

## Projetando e mantendo uma aplicação tradicional

Vamos fingir que ainda não estudamos o problema do Editor Minúsculo e que estamos de volta a um conjunto mínimo de especificações. Também começaremos com nossa suposição inicial, de que podemos atualizar a exibição redigitando o campo inteiro depois de cada tecla.

Segundo o ditame do projeto de cima para baixo (*top-down*), tomemos a visão de ângulo mais amplo possível e examinemos o problema. A Figura 3.3 retrata o programa em seus termos mais simples. Aqui percebemos que o editor é na verdade um laço que continua obtendo teclas e executando alguma função de edição, até o usuário pressionar a tecla Return.

Dentro do laço, temos três módulos: obter um caractere do teclado, editar os dados e, finalmente, atualizar a exibição para corresponder aos dados.

Claramente, a maior parte do trabalho acontecerá dentro de “Processar uma tecla”.

Aplicando a noção de refinamento sucessivo, a Figura 3.4 mostra o problema do editor redesenhado com “Processar uma tecla” expandido. Descobrimos que são necessárias várias tentativas antes de chegarmos a essa configuração. Projetar esse nível nos força a considerar muitas coisas de uma vez, coisas que tínhamos adiado para depois na tentativa anterior.

*Figura 3.3: A abordagem tradicional: visão do topo.*

*Figura 3.4: Uma estrutura para “Processar uma tecla”.*

Por exemplo, devemos determinar todas as teclas que podem ser pressionadas. Mais significativamente, devemos considerar o problema do “modo de inserção”. Essa percepção nos força a inventar um sinalizador (*flag*) chamado `INSERT-MODE`, que é alternado pela tecla “Ctrl I”. Ele é usado dentro de várias das linhas estruturais para determinar como processar um tipo de tecla.

Um segundo sinalizador, chamado `ESCAPE`, parece fornecer uma bela maneira estruturada de escapar do laço do editor se o usuário pressionar a tecla Return enquanto não estiver no modo de inserção.

Tendo terminado o diagrama, incomodam-nos os múltiplos testes do Modo de Inserção. Poderíamos testar o Modo de Inserção uma vez, no começo? Seguindo essa noção, desenhamos ainda outro gráfico (Figura 3.5).

*Figura 3.5: Outra estrutura para “Processar uma tecla”.*

Como você pode ver, isso acaba sendo ainda mais desajeitado do que a primeira figura. Agora estamos testando cada tecla duas vezes. É interessante, porém, como as duas estruturas são totalmente diferentes, mas funcionalmente equivalentes. É o bastante para fazer alguém se perguntar se a estrutura de controle é terrivelmente relevante para o problema.

Tendo decidido pela primeira estrutura, finalmente chegamos aos módulos mais importantes — aqueles que fazem o trabalho de sobrescrever, inserir e apagar. Dê outra olhada em nossa expansão de “Processar um caractere” na Figura 3.4. Consideremos apenas um dos sete caminhos de execução possíveis, aquele que acontece se um caractere imprimível for pressionado.

Na Figura 3.6(a), vemos o caminho estrutural original para um caractere imprimível.

Uma vez que descubramos os algoritmos para sobrescrever e inserir caracteres, podemos refiná-lo como mostrado na Figura 3.6(b). Mas olhe aquela redundância constrangedora de código (porções circuladas). A maioria dos programadores estruturados competentes reconheceria que essa redundância é desnecessária e mudaria a estrutura como mostrado na Figura 3.6(c). Nada mal até aqui, certo?

*Figura 3.6: A mesma seção, “refinada” e “otimizada”.*

### Mudança de planos

Certo, todo mundo, agora finjam surpresa. Acabam de nos dizer que esta aplicação não rodará numa exibição mapeada em memória. O que essa mudança faz à nossa estrutura de projeto?

Bem, para começar, ela destrói “Atualizar a exibição” como módulo separado. A função de “Atualizar a exibição” agora está espalhada entre as várias linhas estruturais dentro de “Processar uma tecla”. A estrutura de toda a nossa aplicação mudou. É fácil ver como poderíamos ter gasto semanas fazendo projeto de cima para baixo só para descobrir que estávamos latindo para a árvore errada.

O que acontece quando tentamos mudar o programa? Vamos olhar de novo o caminho para qualquer caractere imprimível.

*Figura 3.7: Acrescentando a atualização.*

A Figura 3.7(a) mostra o que acontece ao nosso projeto de primeira passagem quando acrescentamos a atualização. A parte (b) mostra nosso projeto “otimizado” com os módulos de atualização expandidos. Note que agora estamos testando o sinalizador de Inserção duas vezes dentro desta única perna do laço externo.

Mas pior: há um defeito nesse projeto. Você consegue encontrá-lo?

Nos dois casos, sobrescrevendo e inserindo, o ponteiro é incrementado antes da atualização. No caso de sobrescrever, estamos exibindo o novo caractere na posição errada. No caso de inserir, estamos digitando o restante da linha, mas não o novo caractere.

Admite-se: esse é um problema fácil de consertar. Só precisamos mover os módulos de atualização para cima, antes de “Incrementar o ponteiro”. O ponto aqui é: como deixamos isso passar? Preocupando-nos com a estrutura do fluxo de controle, um elemento superficial do projeto de programas.

Em contraste, em nosso projeto por componentes, a solução correta caiu naturalmente porque “usamos” o componente de atualização dentro do componente de edição. Também usamos `OVERWRITE` dentro de `INSERT`.

Decompondo nossa aplicação em componentes que usam uns aos outros, alcançamos não apenas elegância, mas também um caminho mais direto para a correção.

## O componente de interface

Na terminologia da ciência da computação, a interface entre módulos tem dois aspectos. Primeiro, há a maneira como outros módulos invocam o módulo; essa é a interface de controle. Segundo, há a maneira como outros módulos passam e recebem dados para e do módulo; essa é a interface de dados.

Por causa da estrutura de dicionário do Forth, controle não é um problema. Definições são invocadas ao serem nomeadas. Nesta seção, quando usamos o termo “interface”, estamos nos referindo a dados.

Quando se trata de interfaces de dados entre módulos, a sabedoria tradicional diz apenas que “interfaces devem ser projetadas cuidadosamente, com um mínimo de complexidade”. A razão do cuidado, é claro, é que cada módulo deve implementar sua própria extremidade da interface (Figura 3.8).

Isso significa a presença de código redundante. Como vimos, código redundante traz pelo menos dois problemas: código volumoso e má facilidade de manutenção. Uma mudança na interface de um módulo afetará a interface do módulo oposto.

*Figura 3.8: Visão tradicional da interface como uma junção.*

Há mais no bom projeto de interfaces do que isso. Permita-me apresentar um elemento de projeto que chamo de “componente de interface”. O propósito de um componente de interface é implementar, e esconder informações sobre, a interface de dados entre dois ou mais outros componentes (Figura 3.9).

*Figura 3.9: Uso do componente de interface.*

> **Dica 3.4** — Tanto as estruturas de dados quanto os comandos envolvidos na comunicação de dados entre módulos devem ser localizados num componente de interface.

Permita-me dar um exemplo da minha própria experiência recente. Um dos meus passatempos é escrever formatadores/editores de texto. (Escrevi dois deles, inclusive aquele no qual estou escrevendo este livro.)

Em meu projeto mais recente, a porção formatadora contém dois componentes. O primeiro componente lê o documento-fonte e decide onde fazer quebras de linha e de página etc. Mas, em vez de enviar o texto diretamente ao terminal ou à impressora, ele guarda uma linha de cada vez num “buffer de linha”.

Semelhantemente, em vez de enviar comandos de controle da impressora — para negrito, sublinhado etc. — à medida que o texto é formatado, ele adia esses comandos até que o texto seja realmente enviado. Para adiar os comandos de controle, tenho um segundo buffer chamado “buffer de atributos”. Ele corresponde, byte a byte, ao buffer de linha, exceto que cada byte contém um conjunto de sinalizadores que indicam se o caractere correspondente deve ser sublinhado, posto em negrito ou o que quer que seja.

O segundo componente exibe ou imprime o conteúdo do buffer de linha. O componente sabe se está transmitindo para o terminal ou para a impressora e emite o texto segundo os atributos indicados pelo buffer de atributos.

Aqui temos dois componentes bem definidos — o formatador de linhas e o componente de saída —, cada um carregando parte da função do formatador como um todo.

A interface de dados entre esses dois componentes é bastante complexa. A interface consiste de dois buffers, uma variável que indica o número atual de caracteres válidos e, finalmente, um “conhecimento” do que todos aqueles padrões de atributos significam.

Em Forth, defini esses elementos juntos numa única tela. Os buffers são definidos com `CREATE`, a contagem é uma `VARIABLE` comum e os padrões de atributos são definidos como `CONSTANT`s, tais como:

```forth
1 Constant underness ( bit mask for underlining)
2 Constant boldness ( bit mask for boldface)
```

O componente de formatação usa frases como `UNDERNESS SET-FLAG` para ajustar bits no buffer de atributos. O componente de saída usa frases como `UNDERNESS AND` para ler o buffer de atributos.

### Um erro de projeto

Ao projetar um componente de interface, você deve perguntar a si mesmo: “Qual é o conjunto de estruturas e comandos que deve ser compartilhado pelos componentes que se comunicam?” É importante determinar quais elementos pertencem à interface e quais elementos devem permanecer dentro de um único componente.

Ao escrever meu formatador de texto, deixei de responder a essa pergunta por completo e acabei com um defeito. O problema era este:

Permito que diferentes larguras de tipo sejam usadas: condensada, largura dupla etc. Isso significa não apenas enviar sinais diferentes à impressora, mas mudar o número de caracteres permitidos por linha.

Mantenho uma variável, chamada `WALL`, para o formatador. `WALL` indica a margem direita: o ponto além do qual nenhum texto a mais pode ser composto. Mudar para uma largura de tipo diferente significa mudar o valor de `WALL` proporcionalmente. (Na verdade, isso acaba sendo um erro em si. Eu deveria estar usando uma unidade de medida mais fina, cujo número permanece constante para a linha. Mudar larguras de tipo significaria mudar o número de unidades por caractere. Mas, voltando ao erro em questão…)

Infelizmente, eu também estava usando `WALL` dentro do componente de saída para determinar quantos caracteres exibir. Meu raciocínio era que esse valor mudaria dependendo da largura de tipo que eu estivesse usando.

Eu estava certo — 99% do tempo. Mas um dia descobri que, sob certa condição, uma linha de texto condensado estava sendo de algum modo cortada. As últimas duas palavras simplesmente faltavam. A razão acabou sendo que `WALL` estava sendo mudado antes que o componente de saída tivesse chance de usá-lo.

Originalmente, eu não vi nada de errado em deixar o componente de saída usar alegremente também o `WALL` do formatador. Agora percebi que o formatador tinha de deixar uma variável separada para o componente de saída, para indicar quantos caracteres válidos havia nos buffers. Isso deixaria quaisquer comandos de fonte subsequentes livres para mudar `WALL`.

Era importante que os dois buffers, os comandos de atributos e a nova variável fossem os únicos elementos que pudessem ser compartilhados entre os dois módulos. Alcançar dentro de qualquer um dos módulos a partir do outro é sinônimo de encrenca.

A moral dessa história é que devemos distinguir entre estruturas de dados que são validamente usadas apenas dentro de um único componente e aquelas que podem ser compartilhadas por mais de um componente.

Um ponto relacionado:

> **Dica 3.5** — Expresse em unidades objetivas quaisquer dados a serem compartilhados por componentes.

Por exemplo:

- O Módulo A mede a temperatura do forno.
- O Módulo B controla o queimador.
- O Módulo C certifica-se de que a porta está trancada se o forno estiver quente demais.

A informação de interesse global é a temperatura do forno, expressa objetivamente em graus. Embora o Módulo A possa receber um valor que represente a tensão de um sensor de calor, ele deve converter esse valor para graus antes de apresentá-lo ao resto da aplicação.

## Decomposição por complexidade sequencial

Vínhamos discutindo uma maneira de fazer decomposição: segundo componentes. A segunda maneira é segundo a complexidade sequencial.

Uma das regras do Forth é que uma palavra já deve ter sido definida para ser invocada ou referida. Geralmente, a sequência em que as palavras são definidas é paralela à ordem de capacidades crescentes que as palavras devem possuir. Essa sequência leva a uma organização natural da listagem-fonte. Os comandos poderosos são simplesmente acrescentados sobre a aplicação elementar (Figura 3.10a).

Como um livro-texto, o material elementar vem primeiro. Um recém-chegado ao projeto poderia ler as partes elementares do código antes de passar ao material avançado.

Mas, em muitas grandes aplicações, as capacidades extras são melhor implementadas como um aprimoramento de alguma função-raiz privada na parte elementar da aplicação (Figura 3.10b). Ao poder mudar a capacidade da raiz, o usuário pode mudar a capacidade de todos os comandos que usam a raiz.

Voltando ao processador de textos como exemplo, uma rotina bastante primitiva é aquela que começa uma nova página. Ela é usada pela palavra que começa uma nova linha; quando ficamos sem linhas, devemos começar uma nova página. A palavra que começa uma nova linha, por sua vez, é usada pela rotina que formata palavras na linha; quando a próxima palavra não couber na linha atual, invocamos `NEWLINE`. Essa hierarquia de “usos” exige que definamos `NEWPAGE` cedo na aplicação.

O problema? Um dos componentes avançados inclui uma rotina que deve ser invocada por `NEWPAGE`. Especificamente, se uma figura ou tabela aparecer no meio do texto, mas, no momento da formatação, não couber no que resta da página, o formatador adia a figura para a próxima página enquanto continua com o texto. Esse recurso requer de algum modo “entrar dentro de” `NEWPAGE`, de modo que, quando `NEWPAGE` for executado da próxima vez, ele formate a figura adiada no topo da nova página:

```forth
: newpage ... ( terminate page with footer)
   ( start new page with header) ... ?holdover ... ;
```

Como pode `NEWPAGE` invocar `?HOLDOVER`, se `?HOLDOVER` só for definido muito depois?

*Figura 3.10: Duas maneiras de acrescentar capacidades avançadas.*

Embora seja teoricamente possível organizar a listagem de modo que a capacidade avançada seja definida antes da função-raiz, essa abordagem é má notícia por duas razões.

Primeiro, a organização natural (por grau de capacidade) é destruída. Segundo, as rotinas avançadas frequentemente usam código definido em meio às capacidades elementares. Se você mover as rotinas avançadas para a frente da aplicação, também terá de mover quaisquer rotinas que elas usem, ou duplicar o código. Muito bagunçado.

Você pode organizar a listagem por grau de complexidade usando uma técnica chamada “vetorização”. Você pode permitir que a função-raiz invoque (aponte para) qualquer uma de várias rotinas que tenham sido definidas depois da própria função-raiz. Em nosso exemplo, apenas o nome da rotina `?HOLDOVER` precisa ser criado cedo; sua definição pode ser dada depois. [No MCS-FORTH, o equivalente é uma palavra cujo comportamento pode ser redirecionado depois — por exemplo, um vetor guardado numa variável e executado com `EXECUTE`, quando disponível.]

O Capítulo Sete trata do assunto da vetorização em Forth.

## Os limites do pensamento por níveis

A maioria de nós é culpada de enfatizar demais a diferença entre “alto nível” e “baixo nível”. Essa noção é arbitrária. Ela limita nossa capacidade de pensar claramente sobre problemas de software.

O pensamento por “níveis”, no sentido tradicional, distorce nossos esforços de três maneiras:

1. Implica que a ordem de desenvolvimento deve seguir uma estrutura hierárquica.
2. Implica que os níveis devem ser segregados uns dos outros, proibindo os benefícios da reutilização.
3. Fomenta diferenças sintáticas entre níveis (por exemplo, montador [*assembler*] versus linguagens de “alto nível”) e uma crença de que a natureza da programação muda de algum modo à medida que nos afastamos do código de máquina.

Examinemos cada um desses equívocos um a um.

### Por onde começar?

Perguntei a Moore como ele abordaria o desenvolvimento de uma aplicação em particular, um jogo para crianças. À medida que a criança pressiona os dígitos no teclado numérico, de zero a nove, esse mesmo número de caixas grandes apareceria na tela.

Moore:

> Não começo pelo topo e desço trabalhando. Dado exatamente esse problema, eu escreveria uma palavra que desenha uma caixa. Começaria pela base e terminaria com uma palavra chamada `GO`, que monitorava o teclado.

Quanto disso é intuitivo?

Talvez algum grau disso. Sei para onde estou indo, então não preciso começar lá. Mas também é mais divertido desenhar caixas do que programar um teclado. Farei a coisa mais divertida para entrar no problema. Se tiver de limpar todos aqueles detalhes depois, esse é o preço que pago.

*Você está defendendo uma abordagem “divertida para baixo” (*fun-down*)?*

> Dado que você está fazendo isso num espírito livre, sim. Se fôssemos fazer uma demonstração para um cliente em dois dias, eu faria diferente. Começaria pela coisa mais visível, não pela coisa mais divertida. Mas ainda assim não naquela sequência hierárquica, de cima para baixo. Baseio minha abordagem em considerações mais imediatas, como impressionar o cliente, fazer algo funcionar ou mostrar a outras pessoas como vai funcionar, para interessá-las.
>
> Se você define um nível como “aninhamento”, então sim, é uma boa maneira de decompor um problema. Mas nunca achei a noção de “nível” útil. Outro aspecto dos níveis são linguagens, metalinguagens, meta-metalinguagens. Tentar fatiar cabelos quanto a em que nível você está — nível de montador, primeiro nível de integração, último nível de integração — é só tedioso e inútil. Meus níveis se misturam todos, irremediavelmente.

Projetar por componentes torna menos importante por onde você começa. Você poderia começar pelo interpretador de teclas, por exemplo. Seu objetivo é receber teclas e convertê-las em números, passando esses números a uma palavra invocada internamente. Se você substituir a palavra Forth `.` (“ponto”, que imprime um número da pilha), então podemos implementar o interpretador de teclas, testá-lo e depurá-lo sem usar rotinas que tenham qualquer coisa a ver com desenhar quadrados.

Por outro lado, se a aplicação requeresse suporte de hardware (como um pacote gráfico) que não tivéssemos em mãos, poderíamos querer substituir algo disponível, como exibir um asterisco, só para entrar no problema. Pensar em termos de léxicos é como pintar um enorme mural que abrange várias telas. Você trabalha em todas as telas de uma vez, primeiro esboçando os elementos-chave do projeto, depois acrescentando respingos de cor aqui e ali… até que a parede inteira esteja completa.

> **Dica 3.6** — Ao decidir por onde começar a projetar, procure:
>
> - áreas onde a maior criatividade é requerida (as áreas onde a mudança é mais provável);
> - áreas que dão o retorno mais satisfatório (fazem os sucos fluírem);
> - áreas nas quais a abordagem decidida afetará grandemente outras áreas, ou que determinarão se o problema declarado pode sequer ser resolvido;
> - coisas que você deve mostrar ao cliente, para entendimento mútuo;
> - coisas que você pode mostrar aos investidores, se necessário para o aluguel.

### Nenhuma segregação sem representação

A segunda maneira pela qual os níveis podem interferir em soluções ótimas é encorajando a segregação dos níveis. Um construto popular de projeto chamado “objeto” tipifica essa filosofia perigosa.\*

> **Nota de Bernd Paysan**
>
> A programação orientada a objetos dentro do contexto do Forth precisa de melhor cobertura aqui.

Um objeto é uma porção de código que pode ser invocada por um único nome, mas que pode executar mais de uma função. Para selecionar uma função em particular, você tem de invocar o objeto e passar-lhe um parâmetro ou um grupo de parâmetros. Você pode visualizar os parâmetros como representando uma fileira de botões que você pode pressionar para fazer o objeto fazer o que você quer.

O benefício de projetar uma aplicação em termos de objetos é que, como um componente, o objeto esconde informações do resto da aplicação, tornando a revisão mais fácil.

Há vários problemas, porém. Primeiro, o objeto deve conter uma estrutura de decisão complicada para determinar qual função deve executar. Isso aumenta o tamanho do objeto e diminui o desempenho. Um léxico, por outro lado, fornece todas as funções utilizáveis por nome, para você invocar diretamente.

Segundo, o objeto geralmente é projetado para ficar sozinho. Ele não pode tirar proveito de ferramentas fornecidas por componentes de suporte. Como resultado, tende a duplicar dentro de si código que aparecerá em outro lugar da aplicação. Alguns objetos são até obrigados a analisar texto para interpretar seus parâmetros. Cada um pode até usar sua própria sintaxe. Um desperdício vergonhoso de tempo e energia!

Finalmente, como o objeto é construído para reconhecer um conjunto finito de possibilidades, é difícil fazer acréscimos à fileira de botões quando uma nova função é necessária. As ferramentas dentro do objeto não foram projetadas para reutilização.

A ideia de níveis permeia o projeto do IBM Personal Computer. Além do próprio processador (com seu próprio conjunto de instruções de máquina, é claro), há estes níveis de software: [O IBM PC é o exemplo original; no MC-1000, ROM BASIC, sistema em disco ou pendrive e aplicação cumprem papéis análogos, e a mesma segregação pode aparecer.]

- o conjunto de utilitários escritos em montador e gravados na ROM do sistema;
- o sistema operacional de disco, que invoca os utilitários;\*

\* Nota do editor: Mas veja a retratação no Prefácio de 1994, na página xi, e o esclarecimento no Prefácio de 2004, na página vii. Pense em algo como “objetos” COM do Windows ou CORBA. A verdadeira programação orientada a objetos, como se origina em Smalltalk, não esconde informações do programador. Acrescentar um método “mexido” (*scrambled*) ao “objeto mestre dos ovos” não é problema. Smalltalk funciona acrescentando métodos a classes conhecidas; você nem precisa criar subclasses delas. Você pode olhar dentro de um objeto e de seu código-fonte quando quiser. E o despacho de métodos dirigido por tabela pode ser bastante eficiente. — Bernd Paysan

*“Sem mexido?”*

- a linguagem de alto nível de escolha, que invoca o sistema operacional e os utilitários;
- e, finalmente, qualquer aplicação que use a linguagem.

Os utilitários da ROM fornecem as rotinas dependentes de hardware: aquelas que tratam da tela de vídeo, das unidades de disco e do teclado. Você os invoca colocando um código de controle num certo registrador e gerando a interrupção de software apropriada.

Por exemplo, a interrupção de software 10H causa a entrada nas rotinas de vídeo. Há 16 dessas rotinas. Você carrega o registrador AH com o número da rotina de vídeo que quer.

Infelizmente, em todas as 16 rotinas, não há uma que exiba uma cadeia de texto. Para fazer isso, você deve repetir o processo de carregar registradores e gerar uma interrupção de software, que por sua vez deve tomar uma decisão sobre qual rotina você quer e fazer algumas outras coisas de que você não precisa — para cada caractere individual.

Experimente escrever um editor de texto em que a tela inteira possa precisar ser atualizada a cada tecla. Lento como correio! Você não pode melhorar a velocidade porque não pode reutilizar nenhuma das informações dentro das rotinas de vídeo, exceto o que é fornecido do lado de fora. A razão declarada para isso é “isolar” o programador de endereços de dispositivos e outros detalhes do hardware. Afinal, esses poderiam mudar com futuras atualizações.

A única maneira de implementar eficientemente a E/S de vídeo nessa máquina é mover cadeias diretamente para a memória de vídeo. Você pode fazer isso facilmente, porque o manual de referência lhe diz o endereço em que a memória de vídeo começa. Mas isso derrota a intenção dos projetistas do sistema. Seu código pode não sobreviver mais a uma revisão de hardware. [No MC-1000/MCS-FORTH, escrever direto na memória de vídeo é justamente o caminho normal e documentado do hardware; o cuidado é concentrar esse conhecimento num léxico de vídeo, não espalhá-lo.]

Ao supostamente “proteger” o programador de detalhes, a segregação derrotou o propósito de esconder informações. Componentes, em contraste, não são módulos segregados, mas acréscimos cumulativos ao dicionário. Um léxico de vídeo, no mínimo, daria um nome para o endereço da memória de vídeo.

Não é que haja algo de errado com o conceito de uma interface de função por comutação de bits entre componentes, quando ela é necessária. O problema aqui é que esse componente de vídeo foi projetado incompletamente. Por outro lado, se o sistema tivesse sido totalmente integrado — sistema operacional e controladores escritos em Forth —, o componente de vídeo não teria de ser projetado para atender a todas as necessidades. Um programador de aplicações poderia reescrever o controlador ou escrever uma extensão ao controlador usando ferramentas disponíveis do léxico de vídeo.

> **Dica 3.7** — Não enterre suas ferramentas.

### A Torre de Babel

O engano final perpetrado pelo pensamento por níveis é que as linguagens de programação deveriam tornar-se qualitativamente diferentes quanto mais “alto” você sobe. Tendemos a falar de código de alto nível como algo rarefeito e de código de baixo nível como algo sujo e profano.

Até certo grau, essas distinções têm validade, mas isso é apenas o resultado de certas restrições arquitetônicas arbitrárias que todos aceitamos como norma. Acostumamo-nos a montadores com mnemônicos lacônicos e regras sintáticas antinaturais, porque eles são de “baixo nível”.

O conceito de componente rebela-se contra a polaridade alto nível versus baixo nível. Todo código deveria parecer e sentir-se igual. Um componente é simplesmente um conjunto de comandos que, juntos, transformam estruturas de dados e algoritmos em funções úteis. Essas funções podem ser usadas sem conhecimento das estruturas e/ou algoritmos dentro dele.

A distância dessas estruturas do código de máquina real é irrelevante. O código escrito para alternar bits numa porta de saída deveria, em teoria, parecer não mais intimidador do que o código para formatar um relatório.

Até código de máquina deveria ser legível. Um verdadeiro motor baseado em Forth desfrutaria de uma sintaxe e de um dicionário idênticos e contínuos com o dicionário de “alto nível” que conhecemos hoje.

## Resumo

Neste capítulo, vimos duas maneiras pelas quais aplicações podem ser decompostas: em componentes e segundo a complexidade sequencial.

Atenção especial deve ser dada àqueles componentes que servem como interfaces entre outros componentes.

Agora, se você fez o projeto preliminar corretamente, seu problema está deitado a seus pés numa pilha de pedaços administráveis. Cada pedaço representa um problema a resolver. Pegue seu pedaço favorito e vire para o próximo capítulo.

## Para pensar mais

(As respostas aparecem no Apêndice D.)

1. Abaixo estão duas abordagens para definir o interpretador de teclado de um editor. Qual você preferiria? Por quê?

   (a) ( Define editor keys )

   ```forth
   hex
   72 Constant upcursor
   80 Constant downcursor
   77 Constant rightcursor
   75 Constant leftcursor
   82 Constant insertkey
   83 Constant deletekey
   decimal
   ( Keystroke interpreter)
   : editor
      BEGIN more WHILE key     CASE
         upcursor     OF cursor-up              ENDOF
         downcursor   OF cursor-down            ENDOF
         rightcursor OF cursor>                 ENDOF
         leftcursor   OF cursor<                ENDOF
         insertkey    OF inserting              ENDOF
         deletekey    OF delete                 ENDOF
      ENDCASE REPEAT ;
   ```

   (b) ( Keystroke interpreter)

   ```forth
   : editor
      BEGIN more WHILE key    CASE
         72 OF cursor-up    ENDOF
         80 OF cursor-down  ENDOF
         77 OF cursor>      ENDOF
         75 OF cursor<      ENDOF
         82 OF inserting    ENDOF
         83 OF delete       ENDOF
      ENDCASE REPEAT ;
   ```

2. Este problema é um exercício de esconder informações.

   Vamos supor que temos uma região de memória fora do dicionário Forth que queremos alocar para estruturas de dados (por qualquer razão). A região de memória começa no endereço HEX `C000`. Queremos definir uma série de vetores (*arrays*) que residirão nessa memória. [No MC-1000, `C000` é o início da ROM interna; tome o endereço apenas como exemplo do livro e escolha uma região livre real da sua configuração.]

   Poderíamos fazer algo assim:

   ```forth
   hex
   C000 Constant first-array ( 8 bytes)
   C008 Constant second-array ( 6 bytes)
   C00C Constant third array ( 100 bytes)
   ```

   Cada nome de vetor definido acima retornará o endereço inicial do vetor apropriado. Mas note que tivemos de calcular o endereço inicial correto de cada vetor, com base em quantos bytes já tínhamos alocado.

   Vamos tentar automatizar isso, mantendo um “ponteiro de alocação”, chamado `>RAM`, que mostra onde está o próximo byte livre. Primeiro ajustamos o ponteiro para o início do espaço de RAM:

   ```forth
   Variable >ram
   C000 >ram !
   ```

   Agora podemos definir cada vetor assim:

   ```forth
   >ram @ Constant first-array   8 >ram +!
   >ram @ Constant second-array  6 >ram +!
   >ram @ Constant third-array 100 >ram +!
   ```

   Note que, depois de definir cada vetor, incrementamos o ponteiro pelo tamanho do novo vetor para mostrar que alocamos aquela quantidade adicional de RAM.

   Para tornar o acima mais legível, poderíamos acrescentar estas duas definições:

   ```forth
   : there ( -- address of next free byte in RAM)
        >ram @ ;
   : ram-allot ( #bytes to allocate -- ) >ram +! ;
   ```

   Agora podemos reescrever o acima, equivalentemente, como:

   ```forth
   there Constant first-array   8 ram-allot
   there Constant second-array  6 ram-allot
   there Constant third-array 100 ram-allot
   ```

   (Um programador Forth avançado provavelmente combinaria essas operações numa única palavra definidora, mas todo esse assunto não é pertinente ao que estou conduzindo.)

   Finalmente, suponha que temos 20 dessas definições de vetores espalhadas por toda a nossa aplicação.

   Agora, o problema: de algum modo, a arquitetura do nosso sistema muda e decidimos que devemos alocar essa memória de modo que ela termine no endereço HEX `EFFF`. Em outras palavras, devemos começar pelo fim, alocando vetores de trás para a frente. Ainda queremos que cada nome de vetor retorne seu endereço inicial, porém.

   Para fazer isso, agora devemos escrever:

   ```forth
   F000 >ram ! ( EFFF, Last byte, plus one)
   : there ( -- address-of-next-free-byte-in-RAM )
        >ram @ ;
   : ram-allot ( #bytes-to-allocate -- ) negate >ram +! ;
     8 ram-allot there Constant first-array
     6 ram-allot there Constant second-array
   100 ram-allot there Constant third-array
   ```

   Desta vez, `RAM-ALLOT` decrementa o ponteiro. Tudo bem; é fácil acrescentar `NEGATE` à definição de `RAM-ALLOT`. Nossa preocupação presente é que, cada vez que definimos um vetor, devemos fazer `RAM-ALLOT` antes de defini-lo, não depois. Vinte lugares em nosso código precisam ser encontrados e corrigidos.

   As palavras `THERE` e `RAM-ALLOT` são simpáticas e amigáveis, mas não conseguiram esconder como a região é alocada. Se tivessem conseguido, não importaria em que ordem as invocássemos.

   Por fim, nossa pergunta: o que poderíamos ter feito a `THERE` e `RAM-ALLOT` para minimizar o impacto dessa mudança de projeto? (Mais uma vez, a resposta que procuro não tem nada a ver com palavras definidoras.)

# Quatro — Projeto detalhado / Resolução de problemas

> Trivial: consigo ver como fazer isso. Só não sei quanto tempo levará.
>
> Não trivial: não tenho a menor ideia de como fazer isso!
>
> — Filosofia operacional desenvolvida no Laboratory Automation and Instrumentation Design Group, Chemistry Dept., Virginia Polytechnic Institute and State University

Uma vez que você tenha decidido os componentes da sua aplicação, seu próximo passo é projetar esses componentes. Neste capítulo, aplicaremos técnicas de resolução de problemas ao projeto detalhado de uma aplicação Forth. Este é o momento da pura invenção, a parte que muitos de nós achamos mais divertida. Há uma satisfação especial em ir para o tatame com um problema não trivial e sair vencedor.

Em inglês, é difícil separar uma ideia das palavras usadas para expressar a ideia. Ao escrever uma aplicação Forth, é difícil separar a fase de projeto detalhado da implementação, porque tendemos a projetar em Forth. Por essa razão, adiantaremo-nos um pouco neste capítulo, não apenas apresentando um problema, mas também projetando uma solução para ele, até a implementação codificada.

## Técnicas de resolução de problemas

Até neófitos podem resolver problemas de programação sem dedicar nenhum pensamento consciente a técnicas de resolução de problemas. Então, qual é o sentido de estudar técnicas de resolução de problemas? Acelerar o processo. Ao pensar sobre as maneiras pelas quais resolvemos problemas, à parte dos próprios problemas, enriquecemos nosso depósito subconsciente de técnicas.

G. Polya escreveu vários livros sobre resolução de problemas, especialmente do problema matemático. O mais acessível deles é *How to Solve It* [1]. Embora resolver um problema matemático não seja exatamente o mesmo que resolver um problema de software, você encontrará ali algumas sugestões valiosas.

A série de dicas a seguir resume várias técnicas recomendadas pela ciência da resolução de problemas:

> **Dica 4.1** — Determine seu objetivo.

Saiba o que você está tentando realizar. Como vimos no Capítulo Dois, esse passo pode ser detalhado ainda mais:

Determine as interfaces de dados: saiba quais dados serão requeridos para cumprir o objetivo e certifique-se de que esses dados estejam disponíveis (entrada). Saiba quais dados se espera que a função produza (saída). Para uma única definição, isso significa escrever o comentário de efeito na pilha.

Determine as regras; revise todos os fatos que você conhece. No Capítulo Dois, descrevemos as tarifas para calcular o custo de uma ligação telefônica, junto com as regras para aplicar as tarifas.

> **Dica 4.2** — Visualize o problema como um todo.

Na fase de análise, separamos o problema em suas partes, para esclarecer nosso entendimento de cada pedaço. Agora estamos entrando na fase de síntese. Devemos visualizar o problema como um todo.

Tente reter em sua mente o máximo de informações sobre o problema que for possível. Use palavras, frases, figuras e tabelas, ou qualquer tipo de representação gráfica dos dados e/ou regras, para ajudá-lo a ver o máximo de informações num relance. Encha sua mente até estourar com os requisitos do problema que você precisa resolver, do modo como você poderia encher seus pulmões de ar.

Agora segure essa imagem mental, do modo como você poderia segurar a respiração.

Uma de duas coisas acontecerá:

Você pode ver a solução num lampejo de percepção. Ótimo! Expire um suspiro de alívio e prossiga diretamente à implementação. Ou… o problema é complexo demais ou desconhecido demais para ser resolvido tão facilmente. Nesse caso, você terá de voltar sua atenção a analogias e soluções parciais. Ao fazer isso, é importante que você já tenha se concentrado nos requisitos do problema todos de uma vez, gravando esses requisitos em sua retina mental.

> **Dica 4.3** — Desenvolva um plano.

Se a solução não veio num relance, o próximo passo é determinar a abordagem que você tomará para resolvê-lo. Trace um curso de ação e evite a armadilha de tatear sem rumo.

As dicas a seguir sugerem várias abordagens que você pode considerar.

> **Dica 4.4** — Pense num problema análogo.

Esse problema soa familiar? Você já escreveu uma definição como ele antes? Descubra quais partes do problema são familiares e de que maneiras esse problema pode diferir. Tente lembrar como você o resolveu antes, ou como resolveu algo parecido com ele.

> **Dica 4.5** — Trabalhe para a frente.

A maneira normal e óbvia de atacar um problema é começar pelo conhecido e prosseguir para o desconhecido. Ao decidir em qual cavalo apostar, você começaria por seus históricos recentes, sua saúde atual e assim por diante, aplicaria pesos a esses vários fatores e chegaria a um favorito.

> **Dica 4.6** — Trabalhe para trás.

Problemas mais complicados apresentam muitas maneiras possíveis de seguir com os dados que chegam. Como você sabe qual rota o levará mais perto da solução? Você não sabe. Essa classe de problema é melhor resolvida trabalhando para trás (Figura 4.1).

*Figura 4.1: Um problema que é mais fácil de resolver para trás do que para a frente.*

> **Dica 4.7** — Acredite.

A crença é um ingrediente necessário para trabalhar para trás com sucesso. Ilustraremos com um famoso problema matemático. Suponha que temos dois recipientes. Os recipientes não têm marcas de graduação, mas um comporta nove galões e o outro comporta quatro galões. Nossa tarefa é medir exatamente seis galões de água do riacho próximo num dos recipientes (Figura 4.2).

*Figura 4.2: Dois recipientes.*

Tente resolver isso por conta própria antes de ler mais.

Como podemos obter um “seis” de um “nove” e um “quatro”? Podemos começar trabalhando para a frente, transferindo mentalmente água de um recipiente para o outro. Por exemplo, se enchermos o recipiente grande duas vezes a partir do recipiente pequeno, obteremos oito galões. Se enchermos o recipiente de nove galões até a borda e depois esvaziarmos água suficiente para encher o recipiente de quatro galões, teremos exatamente cinco galões no recipiente grande.

Essas ideias são interessantes, mas não nos deram seis galões. E não está claro como elas nos darão seis galões.

Vamos tentar trabalhar para trás. Supomos que medimos seis galões de água e que eles estão no recipiente grande (não caberão no pequeno!). Agora, como os colocamos lá? Qual era o estado dos nossos recipientes um passo antes?

Há apenas duas possibilidades (Figura 4.3):

1. O recipiente de quatro galões estava cheio e acabamos de acrescentá-lo ao recipiente grande. Isso implica que já tínhamos dois galões no recipiente grande. Ou…
2. O recipiente de nove galões estava cheio e acabamos de despejar três galões no recipiente pequeno.

Qual escolha? Vamos fazer um chute. A primeira escolha requer uma medição de dois galões; a segunda requer uma medição de três galões. Em nossa brincadeira inicial, nunca vimos uma unidade como dois. Mas vimos uma diferença de um, e um a partir de quatro é três. Vamos com a versão b.

Agora vem o verdadeiro truque. Devemos fazer-nos acreditar sem dúvida de que chegamos à situação descrita. Acabamos de despejar três galões no recipiente pequeno. Suspendendo toda descrença, concentramo-nos em como fizemos isso.

*Figura 4.3: Alcançando o resultado final.*

Como podemos despejar três galões no recipiente pequeno? Se já tivesse havido um galão no recipiente pequeno! De repente, estamos do outro lado do obstáculo. A pergunta simples agora é: como obtemos um galão no recipiente pequeno? Devemos ter começado com um recipiente de nove galões cheio, despejado quatro galões duas vezes, deixando um galão. Depois transferimos o um galão para o recipiente pequeno.

Nosso passo final deve ser conferir nossa lógica rodando o problema para a frente de novo.

Aqui está outro benefício de trabalhar para trás: se o problema for insolúvel, trabalhar para trás ajuda você a provar rapidamente que ele não tem solução.

> **Dica 4.8** — Reconheça o problema auxiliar.

Antes de termos resolvido um problema, temos apenas uma noção vaga de quais passos — ou até de quantos passos — podem ser requeridos. À medida que nos familiarizamos mais com o problema, começamos a reconhecer que nosso problema inclui um ou mais subproblemas que de algum modo parecem diferentes do esboço principal do procedimento proposto.

*Intenção voltada a um problema complicado.*

No problema que acabamos de resolver, reconhecemos dois subproblemas: encher o recipiente pequeno com um galão e depois encher o recipiente grande com seis galões.

Reconhecer esses problemas menores, às vezes chamados “problemas auxiliares”, é uma técnica importante de resolução de problemas. Ao identificar o subproblema, podemos supor que ele tem uma solução direta. Sem parar para determinar qual poderia ser essa solução, avançamos com nosso problema principal.

(O Forth é idealmente adequado a essa técnica, como veremos.)

> **Dica 4.9** — Afaste-se do problema.

É fácil ficar tão emocionalmente ligado a uma solução em particular que esquecemos de manter a mente aberta.

A literatura de resolução de problemas frequentemente emprega o exemplo dos nove pontos. Ele me deixou perplexo, então o passarei adiante. Temos nove pontos dispostos como mostrado na Figura 4.4. O objetivo é desenhar linhas retas que toquem ou passem por todos os nove pontos, sem levantar a caneta do papel. A restrição é que você deve tocar todos os nove pontos com apenas quatro linhas.

*Figura 4.4: O problema dos nove pontos.*

Você pode ficar sentado um bom tempo e não fazer melhor do que a Figura 4.5, quase certa. Se você se concentrar muito intensamente, pode eventualmente concluir que o problema é um truque — não há solução.

Mas se você se recostar e perguntar a si mesmo:

“Estou me privando de uma abordagem útil por ser estreito de mente? Estou supondo quaisquer restrições não especificadas no problema? Quais restrições poderiam ser?”

então você pode pensar em estender algumas das linhas além do perímetro dos nove pontos.

*Figura 4.5: Não exatamente certo.*

> **Dica 4.10** — Use o pensamento com o cérebro inteiro.

Quando um problema o deixar perplexo e você parecer não estar chegando a lugar nenhum, relaxe, pare de se preocupar com ele, talvez até o esqueça por um tempo.
Pessoas criativas sempre observaram que suas melhores ideias parecem surgir do nada, na cama ou no chuveiro. Muitos livros sobre resolução de problemas sugerem confiar no subconsciente para os problemas realmente difíceis.

As teorias contemporâneas sobre as funções do cérebro exploram as diferenças entre o pensamento racional e consciente (que se baseia na manipulação de símbolos) e o pensamento subconsciente (que correlaciona percepções com informações armazenadas anteriormente, recombinando e religando conhecimentos de maneiras novas e úteis).

Leslie Hart [2] explica a dificuldade de resolver um problema grande por meio da lógica:

> Uma carga enorme é colocada sobre aquela pequena função do cérebro que pode ser trazida para a zona de atenção por um período. A proeza é possível, como o número de circo, mas parece mais sensato... usar todos os recursos do nosso glorioso neocórtex... a capacidade de bilhões de neurônios do cérebro.
>
> ... O aspecto de trabalho consiste em fornecer ao cérebro matéria-prima, como ao observar, ler, coletar dados e revisar o que outros alcançaram. Uma vez lá dentro, os procedimentos [subconscientes] assumem, simultaneamente, automaticamente, fora da zona de atenção.
>
> ... Parece evidente... que uma busca está ocorrendo durante o intervalo, embora não necessariamente de forma contínua, muito como num computador grande. Eu arriscaria o palpite de que a busca se ramifica, começa e para, chega a becos sem saída e recomeça, e por fim monta uma resposta que é avaliada e então salta para a atenção consciente — muitas vezes com um detalhe espantosamente completo.

> **Dica 4.11**
>
> Avalie sua solução. Procure outras soluções.

Você pode ter encontrado uma maneira de esfolar o gato. Pode haver outras maneiras, e algumas delas podem ser melhores.

Não invista esforço demais em sua primeira solução sem pedir a si mesmo uma segunda opinião.

## Entrevista com um inventor de software

Donald A. Burgess, proprietário e presidente da Scientek Instrumentation, Inc.:

> Tenho algumas técnicas que achei úteis ao longo dos anos ao projetar qualquer coisa, para me manter flexível. Minha primeira regra é: “Nada é impossível.” Minha segunda regra é: “Não se esqueça, o objetivo é ganhar dinheiro.”
>
> Primeiro examine o problema, esboçando duas ou três abordagens no papel. Depois experimente a mais atraente, para ver se funciona. Leve-a até o fim. Então volte deliberadamente ao começo e comece de novo.
>
> Começar de novo tem dois valores. Primeiro, dá a você uma abordagem nova. Ou você volta gravitacionalmente ao jeito como começou, ou o jeito como começou gravita em direção ao novo jeito.
>
> Segundo, a nova abordagem pode revelar todo tipo de possibilidades poderosas. Agora você tem um ponto de comparação. Pode olhar para as duas abordagens e comparar as vantagens de ambas. Está em melhor posição para julgar.
>
> Ficar travado vem de tentar com afinco demais seguir uma única abordagem. Lembre-se de dizer: “Quero que este esmagador de kumquat seja diferente. Vamos rejeitar o projeto tradicional por não ser interessante. Vamos experimentar algumas ideias malucas.”
>
> A melhor coisa é começar a desenhar figuras. Eu desenho homenzinhos. Isso impede que pareça “dado” e interfira no meu processo de pensamento. A mente humana trabalha excepcionalmente bem com analogias. Colocar as coisas em contexto impede você de ficar preso dentro dos limites de qualquer linguagem, mesmo Forth.
>
> Quando quero concentrar minha atenção, desenho em pedacinhos de papel. Quando quero pensar em pinceladas largas, para captar o fluxo geral, desenho em folhas de papel bem grandes. Esses são alguns dos truques malucos que uso para não ficar estagnado.
>
> Quando programo em Forth, passo um dia só sonhando, chutando ideias de um lado para outro. Normalmente, antes de começar a digitar, esboço tudo em termos gerais. Nada de código, só conversa. Notas para mim mesmo.
>
> Depois começo pela última linha de código primeiro. Descrevo o que gostaria de fazer, o mais próximo do inglês que consigo. Então uso o editor para deslizar essa definição em direção à parte inferior da tela e começo a codificar as palavras internas. Aí percebo que esse é um jeito péssimo de fazer isso. Talvez eu divida minha palavra principal em duas e transfira uma delas para um bloco anterior, para poder usá-la mais cedo. Executo o hardware, se o tenho; caso contrário, simulo.
>
> Forth exige autodisciplina. Você tem de parar de mexer no teclado à toa. Forth está tão disposto a fazer o que eu lhe digo, que eu lhe direi para fazer todo tipo de coisa ridícula que não tem nada a ver com para onde estou tentando ir. Nesses momentos, tenho de me afastar do teclado.
>
> “Não estou só dormindo. Estou usando meu neocórtex.”
>
> Forth deixa você brincar. Tudo bem, é provável que você tenha algumas ideias. Desde que se impeça de brincar por hábito. Sua cabeça é muito melhor que o computador para inventar coisas.

## Projeto detalhado

Estamos agora no ponto do ciclo de desenvolvimento em que decidimos que precisamos de um componente (ou de uma palavra em particular). O componente consistirá de várias palavras, algumas das quais (as que compõem o léxico) serão usadas por outros componentes, e algumas das quais (as palavras internas) serão usadas apenas dentro deste componente.

Crie tantas palavras quantas forem necessárias para obedecer à seguinte dica:

> **Dica 4.12**
>
> Cada definição deve executar uma tarefa simples e bem definida.

Eis os passos geralmente envolvidos no projeto de um componente:

1. Com base nas funções exigidas, decida os nomes e a sintaxe das definições externas (defina as interfaces).
2. Refine o modelo conceitual descrevendo o(s) algoritmo(s) e a(s) estrutura(s) de dados.
3. Reconheça as definições auxiliares.
4. Determine quais definições auxiliares e técnicas já estão disponíveis.
5. Descreva o algoritmo com pseudocódigo.
6. Implemente-o trabalhando de trás para frente, das definições existentes até as entradas.
7. Implemente quaisquer definições auxiliares que faltem.
8. Se o léxico contiver muitos nomes com fortes elementos em comum, projete e codifique os elementos comuns como definições internas; depois implemente as definições externas.

Discutiremos os dois primeiros passos em profundidade. Depois nos envolveremos num exemplo extenso de projeto de um léxico.

## Sintaxe do Forth

Neste ponto do ciclo de desenvolvimento, você deve decidir como as palavras do seu novo léxico serão usadas em contexto. Ao fazê-lo, tenha em mente como o léxico será usado pelos componentes subsequentes.

> **Dica 4.13**
>
> Ao projetar um componente, o objetivo é criar um léxico que torne seu código posterior legível e fácil de manter.

Cada componente deve ser projetado tendo em mente os componentes que o usam. Você deve projetar a sintaxe do léxico de modo que as palavras façam sentido quando aparecerem em contexto. Ocultar informações inter-relacionadas dentro do componente garantirá a manutenibilidade, como já vimos.

Ao mesmo tempo, observe a própria sintaxe do Forth. Em vez de insistir numa certa sintaxe porque ela parece familiar, você pode se poupar de escrever muito código desnecessário escolhendo uma sintaxe que o Forth consiga suportar sem nenhum esforço especial de sua parte.

Eis algumas regras elementares da sintaxe natural do Forth:

> **Dica 4.14**
>
> Deixe os números precederem os nomes.

Palavras que exigem um argumento numérico naturalmente esperarão encontrar esse número na pilha. Sintaticamente falando, então, o número deve preceder o nome. Por exemplo, a sintaxe da palavra `SPACES`, que emite “n” espaços, é

```forth
20 spaces
```

Às vezes essa regra viola a ordem que nosso ouvido está acostumado a ouvir. Por exemplo, a palavra `+` do Forth espera ser precedida por ambos os argumentos, como em

```forth
3 4 +
```

Essa ordenação, em que os valores precedem os operadores, chama-se “pós-fixa”.

O Forth, em sua magnanimidade, não insistirá na notação pós-fixa. Você poderia redefinir `+` para esperar um número no fluxo de entrada, assim:

```forth
3 + 4
```

definindo-o assim:

```forth
: +     bl word   number drop      + ;
```

(onde `WORD` é o padrão 79/83, retornando um endereço, e `NUMBER` retorna um valor de comprimento duplo, como nas Uncontrolled Reference Words do padrão 83). [No MCS-FORTH do MC-1000, a ideia continua a mesma: palavras que consomem o fluxo de entrada têm uso muito mais restrito dentro de definições.]

Muito bem. Mas você não conseguiria usar essa definição dentro de outras definições com dois-pontos nem passar argumentos a ela, derrotando assim uma das principais vantagens do Forth.

Frequentemente, palavras do tipo “substantivo” passam seus endereços (ou qualquer tipo de ponteiro) como argumento de pilha para palavras do tipo “verbo”. A sintaxe ao estilo Forth de

```forth
"noun" "verb"
```

em geral se mostrará a mais fácil de implementar por causa da pilha.

Em alguns casos, essa ordem de palavras soa pouco natural. Por exemplo, suponha que tenhamos um arquivo chamado `INVENTORY`. Uma coisa que podemos fazer com esse arquivo é `SHOW` [mostrá-lo]; isto é, formatar as informações em colunas bonitas. Se `INVENTORY` passa um ponteiro para `SHOW`, que atua sobre ele, a sintaxe se torna

```forth
inventory show
```

Se sua especificação exige a ordem de palavras do inglês, o Forth oferece maneiras de alcançá-la. Mas a maioria envolve novos níveis de complexidade. Às vezes a melhor coisa a fazer é escolher um nome melhor. Que tal

```forth
inventory report
```

(Fizemos do “ponteiro” um adjetivo e do “ator” um substantivo.)

Se os requisitos insistirem na sintaxe

```forth
show inventory
```

temos várias opções. `SHOW` poderia ajustar um flag e `INVENTORY` agiria de acordo com o flag. Tal abordagem tem certas desvantagens, especialmente a de que `INVENTORY` deve ser “esperto” o bastante para conhecer todas as ações possíveis que poderiam ser tomadas sobre ele. (Trataremos desses problemas nos Capítulos Sete e Oito.)

Ou `SHOW` poderia olhar adiante, para a próxima palavra no fluxo de entrada. Discutiremos essa abordagem numa dica, “Evite expectativas”, mais adiante neste capítulo.

Ou, a abordagem recomendada, `SHOW` poderia ajustar uma “variável de execução” que `INVENTORY` então executaria. (Discutiremos a execução vetorizada no Capítulo Sete.)

> **Dica 4.15**
>
> Deixe o texto seguir os nomes.

Se o interpretador Forth encontrar uma cadeia de texto que não seja nem um número nem uma palavra predefinida, ele abortará com uma mensagem de erro. Por essa razão, uma cadeia indefinida deve ser precedida por uma palavra definida.

Um exemplo é `."` (ponto-aspas), que precede o texto que ela imprimirá mais tarde. Outro exemplo é `CREATE` (bem como todas as palavras definidoras), que precede o nome que, no momento, ainda está indefinido.

A regra também se aplica a palavras definidas às quais você quer se referir, mas não executar do modo usual. Um exemplo é `FORGET`, como em

```forth
forget task
```

Sintaticamente, `FORGET` deve preceder `TASK` para que `TASK` não execute.

> **Dica 4.16**
>
> Deixe as definições consumirem seus argumentos.

Esta regra de sintaxe é mais uma convenção da boa programação em Forth do que uma preferência do Forth.

Suponha que você esteja escrevendo a palavra `LAUNCH`, que exige o número de uma plataforma de lançamento e dispara o foguete apropriado. Você quer que a definição se pareça mais ou menos com isto:

```forth
: launch    ( pad# -- )      load    aim   fire ;
```

Cada uma das três definições internas exigirá o mesmo argumento, o número da plataforma de lançamento. Você precisará de dois `DUP`s em algum lugar. A questão é onde? Se você os colocar dentro de `LOAD` e `AIM`, poderá mantê-los fora de `LAUNCH`, como na definição acima. Se os deixar fora de `LOAD` e `AIM`, terá de definir:

```forth
: launch    ( pad# -- )      dup load      dup aim   fire ;
```

Por convenção, a última versão é preferível, porque `LOAD` e `AIM` ficam mais limpas. Elas fazem o que você espera que façam. Se você tiver de definir `READY`, poderá fazê-lo assim:

```forth
: ready    ( pad# -- )      dup load      aim ;
```

e não

```forth
: ready    ( pad# -- )      load    aim    drop ;
```

> **Dica 4.17**
>
> Use numeração relativa a zero.

Por hábito, nós, humanos, numeramos as coisas começando com um: “primeiro, segundo, terceiro” etc. Os modelos matemáticos, por outro lado, funcionam mais naturalmente quando começam com zero. Como os computadores são processadores numéricos, o software fica mais fácil de escrever quando usamos numeração relativa a zero.

Para ilustrar, suponha que tenhamos uma tabela de registros de oito bytes. O primeiro registro ocupa os primeiros oito bytes da tabela. Para calcular seu endereço inicial, somamos “0” a `TABLE`. Para calcular o endereço inicial do “segundo” registro, somamos “8” a `TABLE`.

É fácil derivar uma fórmula para alcançar esses resultados:

```text
first record starts at:  0×8= 0
second record starts at: 1 × 8 = 8
third record starts at:  2 × 8 = 16
```

Podemos facilmente escrever uma palavra que converte um record# no endereço onde esse registro começa:

*Figura 4.6: Uma tabela de registros de 8 bytes.*

```forth
: record ( record# -- adr )
   8 * table + ;
```

Assim, em termos de computador, faz sentido chamar o “primeiro registro” de registro 0.

Se seus requisitos exigirem que a numeração comece em um, tudo bem. Use numeração relativa a zero em todo o seu projeto e então, apenas nos “léxicos do usuário” (o conjunto de palavras que o usuário final usará), inclua a conversão da numeração relativa a zero para a relativa a um:

```forth
: item    ( n -- adr )       1- record ;
```

> **Dica 4.18**
>
> Deixe os endereços precederem as contagens.

Novamente, isto é uma convenção, não uma exigência do Forth, mas tais convenções são essenciais para um código legível. Você encontrará exemplos dessa regra nas palavras `TYPE`, `ERASE` e `BLANK`.

> **Dica 4.19**
>
> Deixe as origens precederem os destinos.

Outra convenção para legibilidade. Por exemplo, em alguns sistemas, a frase

```forth
22 37 copy
```

copia a Tela 22 para a Tela 37. A sintaxe de `CMOVE` incorpora tanto esta convenção quanto a anterior:

```forth
source destination count          move
```

> **Dica 4.20**
>
> Evite expectativas (no fluxo de entrada).

Em geral, tente evitar criar palavras que pressuponham que haverá outras palavras no fluxo de entrada.

Suponha que seu computador colorido represente azul com o valor 1 e azul-claro com 9. Você quer definir duas palavras: `BLUE` retornará 1; `LIGHT` poderá preceder `BLUE` para produzir 9.

Em Forth, seria possível definir `BLUE` como uma constante, de modo que, quando executada, ela sempre retornasse 1.

```forth
1 Constant blue
```

E então definir `LIGHT` de tal modo que ela procure a próxima palavra no fluxo de entrada, execute-a e faça “or” dela com 8 (a lógica disso ficará evidente quando revisitarmos este exemplo, mais adiante no livro):

```forth
: light ( "color" -- color-value )             \ precedes a color
        ' execute 8 or ;
```

(Para novatos: o apóstrofo na definição de `LIGHT` é uma palavra Forth chamada “tick”. Tick é uma palavra de busca no dicionário; ela recebe um nome e o procura no dicionário, retornando o endereço onde a definição reside. Usado nesta definição, ele encontrará o endereço da palavra que segue `LIGHT` — por exemplo, `BLUE` — e passará esse endereço para a palavra `EXECUTE`, que executará `BLUE`, empurrando um um para a pilha. Tendo “sugado” a operação de `BLUE`, `LIGHT` agora faz “or” de um 8 no 1, produzindo um 9.)

Essa definição funcionará quando invocada no fluxo de entrada, mas um tratamento especial é necessário se quisermos permitir que `LIGHT` seja invocada dentro de uma definição com dois-pontos, como em:

```forth
: editing      light blue border ;
```

Mesmo no fluxo de entrada, o uso de `EXECUTE` aqui causará uma falha se `LIGHT` for acidentalmente seguida por algo que não seja uma palavra definida.

A técnica preferida, se você for forçado a usar essa sintaxe em particular, é fazer `LIGHT` ajustar um flag e fazer `BLUE` determinar se esse flag foi ajustado, como veremos mais adiante.

Haverá momentos em que olhar adiante no fluxo de entrada é desejável, até mesmo necessário. (A solução proposta para `TO` muitas vezes é implementada desse jeito [3].)

Mas, em geral, evite expectativas. Você está se preparando para uma decepção.

> **Dica 4.21**
>
> Deixe os comandos executarem a si mesmos.

Esta regra é um corolário de “Evite expectativas”. É uma das peculiaridades filosóficas do Forth deixar as palavras fazerem seu próprio trabalho. Testemunhe o compilador Forth (a função que compila definições com dois-pontos), caricaturado na Figura 4.7. Ele tem muito poucas regras:

- Examine a próxima palavra no fluxo de entrada e procure-a no dicionário.

*Figura 4.7: O compilador tradicional vs. o compilador Forth.*

- Se for uma palavra comum, compile seu endereço.
- Se for uma palavra “immediate”, execute-a.
- Se não for uma palavra definida, tente convertê-la num número e compile-a como um literal.
- Se não for um número, aborte com uma mensagem de erro.

Nada é mencionado sobre palavras de compilação como `IF`, `ELSE`, `THEN` etc. O compilador de dois-pontos não conhece essas palavras. Ele meramente reconhece certas palavras como “immediate” e as executa, deixando que façam seu próprio trabalho. (Veja *Starting Forth*, Capítulo Onze, “How to Control the Colon Compiler”.)

O compilador nem mesmo “procura” o ponto e vírgula para saber quando parar de compilar. Em vez disso, ele executa o ponto e vírgula, permitindo que ele faça o trabalho de encerrar a definição e desligar o compilador.

Há duas vantagens tremendas nessa abordagem. Primeiro, o compilador é tão simples que pode ser escrito em poucas linhas de código. Segundo, não há limite para o número de palavras de compilação que você pode acrescentar a qualquer momento, simplesmente tornando-as immediate. Assim, até mesmo o compilador de dois-pontos do Forth é extensível!

O interpretador de texto do Forth e o interpretador de endereços do Forth também aderem a essa mesma regra.

A dica seguinte é talvez a mais importante deste capítulo:

> **Dica 4.22**
>
> Não escreva seu próprio interpretador/compilador quando você pode usar o do Forth.

Uma classe de aplicações responde a uma necessidade de uma linguagem de propósito especial — um conjunto autocontido de comandos para fazer uma coisa em particular. Um exemplo é um montador de código de máquina. Aqui você tem um grupo grande de comandos, os mnemônicos, com os quais pode descrever as instruções que quer montar. Aqui, novamente, o Forth faz uma ruptura radical com a filosofia dominante.

Os montadores tradicionais são interpretadores de propósito especial — isto é, são programas complicados que examinam a listagem em linguagem de montagem procurando mnemônicos reconhecidos como `ADD`, `SUB`, `JMP` etc., e montam as instruções de máquina correspondentemente. O montador Forth, contudo, é meramente um léxico de palavras Forth que elas próprias montam instruções de máquina. [No MCS-FORTH do MC-1000, o equivalente é um léxico de palavras mnemônicas do Z80 que montam os bytes na memória.]

Há muitos outros exemplos da linguagem de propósito especial, cada um específico a aplicações individuais. Por exemplo:

1. Se você estiver construindo um jogo do tipo Adventure, gostaria de escrever uma linguagem que lhe permitisse criar e descrever monstros e salas etc. Você poderia criar uma palavra definidora chamada `ROOM` para ser usada assim:

   ```forth
   room dungeon
   ```

   Depois criar um conjunto de palavras para descrever os atributos da sala construindo estruturas de dados não vistas associadas à sala:

   ```forth
   east-of dragon-lair
   west-of bridge
   containing pot-o-gold
   etc.
   ```

   Os comandos dessa linguagem de construção de jogos podem ser simplesmente palavras Forth, com o Forth como interpretador.

2. Se você estiver trabalhando com dispositivos de Lógica de Arranjo Programável (PAL), gostaria de uma forma de notação que lhe permitisse descrever o comportamento dos pinos de saída em termos lógicos, com base nos estados dos pinos de entrada. Um programador de PAL foi escrito com maravilhosa simplicidade em Forth por Michael Stolowitz [4].
3. Se você tiver de criar uma série de menus de usuário para conduzir sua aplicação, talvez queira primeiro desenvolver uma linguagem de compilação de menus. As palavras dessa nova linguagem permitem a um programador de aplicações programar rapidamente os menus necessários — ao mesmo tempo ocultando informações sobre como desenhar bordas, mover o cursor etc.

Todos esses exemplos podem ser codificados em Forth como léxicos, usando o interpretador Forth normal, sem ter de escrever um interpretador ou compilador de propósito especial.

Moore:

> Uma solução simples é aquela que não obscurece o problema com irrelevâncias. É concebível que algo sobre o problema exija um interpretador único. Mas toda vez que você vê um interpretador único, isso implica que há algo particularmente desajeitado sobre o problema. E isso quase nunca é o caso.
>
> Se você escrever seu próprio interpretador, o interpretador será quase certamente a parte mais complexa e elaborada de toda a sua aplicação. Você trocou a resolução de um problema pela escrita de um interpretador.
>
> Acho que os programadores gostam de escrever interpretadores. Eles gostam de fazer essas coisas elaboradas e difíceis. Mas chega um momento em que o mundo terá de parar de programar teclados e converter números para binário, e começar a resolver problemas.

## Algoritmos e estruturas de dados

No Capítulo Dois, aprendemos como descrever os requisitos de um problema em termos de interfaces e regras. Nesta seção, refinaremos o modelo conceitual de cada componente em algoritmos e estruturas de dados claramente definidos.

Um algoritmo é um procedimento, descrito como um número finito de regras, para realizar uma certa tarefa. As regras devem ser inequívocas e ter garantia de terminar após um número finito de aplicações. (A palavra tem o nome do matemático persa do século IX al-Khowarizmi.)

Um algoritmo fica a meio caminho entre as diretivas imprecisas da fala humana, como “Por favor, ordene estas cartas cronologicamente”, e as diretivas precisas da linguagem de computador, como “`BEGIN 2DUP < IF . . .`” etc. O algoritmo para ordenar cartas cronologicamente poderia ser este:

1. Pegue uma carta não ordenada e anote sua data.
2. Encontre a pasta de correspondência daquele mês e ano.
3. Folheie as cartas na pasta, começando pela frente, até encontrar a primeira carta datada depois da sua carta atual.
4. Insira sua carta atual logo à frente da carta datada depois. (Se a pasta estiver vazia, apenas insira a carta.)

Pode haver vários algoritmos possíveis para o mesmo trabalho. O algoritmo dado acima funcionaria bem para pastas contendo dez ou menos cartas, mas, para pastas com cem cartas, você provavelmente recorreria a um algoritmo mais eficiente, como este:

1. (o mesmo)
2. (o mesmo)
3. Se a data cair na primeira metade do mês, abra a pasta a um terço do caminho. Se a carta que você encontrar ali for datada depois da sua carta atual, procure para a frente até encontrar uma carta datada no mesmo dia ou antes da sua carta atual. Insira sua carta nesse ponto. Se a carta que você encontrar for datada antes da sua carta atual, procure para trás...

... Você entendeu a ideia. Este segundo algoritmo é mais complicado que o primeiro. Mas, na execução, ele exigirá menos passos em média (porque você não tem de procurar desde o começo da pasta toda vez) e, portanto, pode ser executado mais rápido.

Uma estrutura de dados é um arranjo de dados ou de locais para dados, organizado especialmente para corresponder ao problema. No último exemplo, o arquivo contendo pastas e as pastas contendo cartas individuais podem ser considerados estruturas de dados.

O novo modelo conceitual inclui os arquivos e as pastas (estruturas de dados) mais os passos para fazer o arquivamento (algoritmos).

## Cálculos vs. estruturas de dados vs. lógica

Já afirmamos antes que a melhor solução para um problema é a mais simples adequada; para qualquer problema, devemos buscar a abordagem mais simples.

Suponha que devamos escrever código para cumprir esta especificação:

```text
if the input argument is 1, the output is 10
if the input argument is 2, the output is 12
if the input argument is 3, the output is 14
```

Há três abordagens que poderíamos adotar:

### Cálculo

```forth
( n)    1-   2*   10 +
```

### Estrutura de dados

```forth
Create table 10 c,        12 c,     14 c,
( n) 1- table + c@
```

### Lógica

```forth
( n)   CASE
          1 OF 10 ENDOF
          2 OF 12 ENDOF
          3 OF 14 ENDOF         ENDCASE
```

Neste problema, o cálculo é o mais simples. Supondo que ele também seja adequado (a velocidade não é crítica), o cálculo é o melhor.

O problema de converter ângulos em senos e cossenos pode ser implementado mais simplesmente (pelo menos em termos de linhas de código e tamanho do objeto) calculando as respostas do que usando uma estrutura de dados. Mas, para muitas aplicações que exigem trigonometria, é mais rápido procurar a resposta numa tabela armazenada na memória. Nesse caso, a solução simples adequada é usar a estrutura de dados.

No Capítulo Dois, apresentamos o problema das tarifas telefônicas. Naquele problema, as tarifas pareciam ser arbitrárias, então projetamos uma estrutura de dados:

| | Full Rate | Lower Rate | Lowest Rate |
| --- | ---: | ---: | ---: |
| First Min. | .30 | .22 | .12 |
| Add’l Mins. | .12 | .10 | .06 |

Usar uma estrutura de dados foi mais simples do que tentar inventar uma fórmula pela qual esses valores pudessem ser calculados. E a fórmula poderia se revelar errada mais tarde. Nesse caso, o código orientado por tabela é mais fácil de manter.

No Capítulo Três, projetamos um interpretador de teclas para nosso Tiny Editor usando uma tabela de decisão:

| Key | Not-Inserting | Inserting |
| --- | --- | --- |
| Ctrl-D | DELETE | INSERT-OFF |
| Ctrl-I | INSERT-ON | INSERT-OFF |
| backspace | BACKWARD | INSERT< |
| etc. | | |

Poderíamos ter alcançado esse mesmo resultado com lógica:

```forth
CASE
   ctrl-d     OF       'inserting @ IF
      insert-off        ELSE delete            THEN     ENDOF
   ctrl-i     OF       'inserting @ IF
      insert-off        ELSE insert-on         THEN     ENDOF
   backspace OF        'inserting @ IF
      insert<           ELSE backward          THEN     ENDOF
ENDCASE
```

mas a lógica é mais confusa. E o uso da lógica para expressar um algoritmo de múltiplas condições como esse fica ainda mais convoluto quando uma tabela não foi usada no projeto original.

O uso da lógica torna-se aconselhável quando o resultado não é calculável, ou quando a decisão não é complicada o bastante para justificar uma tabela de decisão. O Capítulo Oito é dedicado à questão de minimizar o uso da lógica em seus programas.

> **Dica 4.23**
>
> Ao escolher qual abordagem aplicar para resolver um problema, dê preferência na seguinte ordem:
>
> 1. cálculo (exceto quando a velocidade conta)
> 2. estruturas de dados
> 3. lógica

É claro, uma característica agradável das linguagens modulares como o Forth é que a implementação real de um componente — use ele cálculo, estruturas de dados ou lógica — não precisa ser visível para o resto da aplicação.

## Resolvendo um problema: calculando numerais romanos

Nesta seção, tentaremos demonstrar o processo de projetar um léxico. Em vez de meramente apresentar o problema e sua solução, espero que possamos decifrar este problema juntos. (Guardei um registro dos meus processos de pensamento enquanto resolvia este problema originalmente.) Você verá elementos das diretrizes de resolução de problemas dadas anteriormente, mas também os verá sendo aplicados numa ordem aparentemente aleatória — exatamente como seriam na realidade.

Vamos lá: o problema é escrever uma definição que consuma um número na pilha e o exiba como um numeral romano.

Este problema muito provavelmente representa um componente de um sistema maior. Provavelmente acabaremos definindo várias palavras no curso da resolução deste problema, incluindo estruturas de dados. Mas este léxico em particular incluirá apenas um nome, `ROMAN`, e ele receberá seu argumento da pilha. (Outras palavras serão internas ao componente.)

Tendo assim decidido a sintaxe externa, podemos agora prosseguir para conceber os algoritmos e as estruturas de dados.

Seguiremos o método científico — observaremos a realidade, modelaremos uma solução, testá-la-emos contra a realidade, modificaremos a solução, e assim por diante. Começaremos relembrando o que sabemos sobre numerais romanos.

Na verdade, não nos lembramos de nenhuma regra formal sobre numerais romanos. Mas, se você nos der um número, podemos fazer um numeral romano a partir dele. Sabemos como fazê-lo — mas ainda não conseguimos enunciar o procedimento como um algoritmo.

Então, vamos olhar para os dez primeiros numerais romanos:

```text
 I
II
III
 IV
 V
 VI
VII
VIII
 IX
 X
```

Fazemos algumas observações. Primeiro, há a ideia de uma contagem por marcas, em que representamos um número fazendo aquele tanto de marcas (3 = III). Por outro lado, símbolos especiais são usados para representar grupos (5 = V). De fato, parece que não podemos ter mais de três I seguidos antes de usarmos um símbolo maior.

Segundo, há uma simetria em torno de cinco. Há um símbolo para cinco (V) e um símbolo para dez (X). O padrão I, II, III se repete na segunda metade, mas com um V precedente.

Um a menos que cinco escreve-se IV, e um a menos que dez escreve-se IX. Parece que colocar um “I” na frente de um símbolo de valor maior é como dizer “um a menos que...”

Essas são observações vagas e nebulosas. Mas tudo bem. Ainda não temos o quadro inteiro.

Vamos estudar o que acontece acima de dez:

```text
 XI
 XII
XIII
 XIV
 XV
 XVI
XVII
XVIII
 XIX
 XX
```

Este é exatamente o padrão de antes, com um “X” extra na frente. Então há um ciclo repetitivo de dez, também.

Se olharmos para os vintes, eles são os mesmos, com dois “X”; os trintas, com três “X”. De fato, o número de “X” é o mesmo que o número na coluna das dezenas do número decimal original.

Isso parece uma observação importante: podemos decompor nosso número decimal em dígitos decimais e tratar cada dígito separadamente. Por exemplo, 37 pode ser escrito como

```text
XXX (thirty)
```

seguido por

```text
VII (seven)
```

Pode ser prematuro, mas já podemos ver um método pelo qual o Forth nos deixará decompor um número em dígitos decimais — com divisão com resto por dez. Por exemplo, se dissermos

```forth
37 10 /mod
```

obteremos um 7 e um 3 na pilha (o três — sendo o quociente — está no topo.)

Mas essas observações levantam uma questão: e abaixo de dez, onde não há casa das dezenas? Isso é um caso especial? Bem, se considerarmos que cada “X” representa dez, então a ausência de “X” representa zero. Então não é um caso especial. Nosso algoritmo funciona, mesmo para números menores que dez.

Vamos continuar nossas observações, prestando atenção especial aos ciclos de dez. Notamos que quarenta é “XL”. Isso é análogo a 4 ser “IV”, apenas deslocado pelo valor de dez. O “X” antes do “L” diz “dez a menos que cinquenta”. Da mesma forma,

| | | | | |
| --- | --- | --- | --- | --- |
| L | (50) | is analogous to | V | (5) |
| LX | (60) | " | VI | (6) |
| LXX | (70) | " | VII | (7) |
| LXXX | (80) | " | VIII | (8) |
| XC | (90) | " | IX | (9) |
| C | (100) | " | X | (10) |

Aparentemente, os mesmos padrões se aplicam a qualquer dígito decimal — apenas os próprios símbolos mudam. De qualquer forma, está claro agora que estamos lidando com um sistema essencialmente decimal.

Se fôssemos pressionados a fazê-lo, poderíamos até construir um modelo para um sistema que exibisse numerais romanos de 1 a 99, usando uma combinação de algoritmo e estrutura de dados.

### Estrutura de dados

| Ones’ Table | | Tens’ Table | |
| ---: | --- | ---: | --- |
| 0 | | 0 | |
| 1 | I | 1 | X |
| 2 | II | 2 | XX |
| 3 | III | 3 | XXX |
| 4 | IV | 4 | XL |
| 5 | V | 5 | L |
| 6 | VI | 6 | LX |
| 7 | VII | 7 | LXX |
| 8 | VIII | 8 | LXXX |
| 9 | IX | 9 | XC |

### Algoritmo

Divida n por 10. O quociente é o dígito da coluna das dezenas; o resto é o dígito da coluna das unidades. Procure o dígito das dezenas na tabela das dezenas e imprima o padrão de símbolos correspondente. Procure o dígito das unidades na tabela das unidades e imprima esse padrão de símbolos correspondente.

Por exemplo, se o número for 72, o quociente é 7, o resto é 2. O 7 na tabela das dezenas corresponde a “LXX”, então imprima isso. O 2 na coluna das unidades corresponde a “II”, então imprima isso. O resultado:

```text
LXXII
```

Acabamos de construir um modelo que funciona para números de um a 99. Qualquer número maior exigiria também uma tabela das centenas, junto com uma divisão inicial por 100.

O modelo lógico que acabamos de descrever poderia ser satisfatório, desde que faça o trabalho. Mas, de alguma forma, não parece que resolvemos completamente o problema. Evitamos descobrir como produzir o padrão básico armazenando todas as combinações possíveis numa série de tabelas. Antes, neste capítulo, observamos que calcular uma resposta, se for possível, pode ser mais fácil do que usar uma estrutura de dados.

Como esta seção trata de conceber algoritmos, vamos até o fim. Vamos procurar um algoritmo geral para produzir qualquer dígito, usando apenas o conjunto elementar de símbolos. Nossa estrutura de dados deveria conter apenas esta quantidade de informação:

```text
I      V
X      L
C      D
M
```

Ao listar os símbolos, também os organizamos de um jeito que parece certo. Os símbolos na coluna da esquerda são todos múltiplos de dez; os símbolos na coluna da direita são múltiplos de cinco. Além disso, os símbolos em cada linha têm dez vezes o valor dos símbolos diretamente acima deles.

Outra diferença: os símbolos na primeira coluna podem todos ser combinados em múltiplos, como “XXXIII”. Mas você não pode ter múltiplos de nenhum dos símbolos da coluna da direita, como VVV. Essa observação é útil? Quem sabe?

Vamos chamar os símbolos na coluna da esquerda de ONERS e os da coluna da direita de FIVERS. Os ONERS representam os valores 1, 10, 100 e 1.000; isto é, o valor de um em cada casa decimal possível. Os FIVERS representam 5, 50 e 500; isto é, o valor de cinco em cada casa decimal possível.

Usando esses termos, em vez dos próprios símbolos, deveríamos ser capazes de expressar o algoritmo para produzir qualquer dígito. (Fatoramos os símbolos reais para fora do tipo de símbolos.) Por exemplo, podemos enunciar o seguinte algoritmo preliminar:

> Para qualquer dígito, imprima tantos ONERS quantos forem necessários para somar o valor.

Assim, para 300 obtemos “CCC”, para 20 obtemos “XX”, para um obtemos “I”. E para 321 obtemos “CCCXXI”.

Esse algoritmo funciona até o dígito ser 4. Agora teremos de expandir nosso algoritmo para cobrir essa exceção:

> Imprima tantos ONERS quantos forem necessários para somar o valor, mas, se o dígito for 4, imprima um ONER e depois um FIVER. Assim, 40 é “XL”; 4 é “IV”.

Essa nova regra funciona até o dígito ser 5. Como notamos antes, dígitos de cinco ou mais começam com um símbolo FIVER. Então expandimos nossa regra novamente:

> Se o dígito for 5 ou mais, comece com um FIVER e subtraia cinco do valor; caso contrário, não faça nada. Depois imprima tantos ONERS quantos forem necessários para somar o valor. Mas, se o dígito for 4, imprima apenas um ONER e um FIVER.

Essa regra funciona até o dígito ser 9. Nesse caso, devemos imprimir um ONER precedendo um — o quê? Um ONER da próxima casa decimal superior (a próxima linha abaixo). Vamos chamar isso de TENER. Nosso modelo completo, então, é:

> Se o dígito for 5 ou mais, comece com um FIVER e subtraia cinco do valor; caso contrário, não faça nada. Depois, imprima tantos ONERS quantos forem necessários para somar o valor. Mas, se o dígito for 4, imprima apenas um ONER e um FIVER, ou, se for 9, imprima apenas um ONER e um TENER.

Agora temos uma versão em língua inglesa do nosso algoritmo. Mas ainda temos alguns passos a dar antes de podermos executá-lo em nosso computador.

Em particular, temos de ser mais específicos sobre as exceções. Não podemos simplesmente dizer:

> Faça a, b e c. Mas, em tal e tal caso, faça algo diferente.

porque o computador fará a, b e c antes de saber que não deveria.

Em vez disso, temos de verificar se as exceções se aplicam antes de fazermos qualquer outra coisa.

> **Dica 4.24**
>
> Ao conceber um algoritmo, considere as exceções por último. Ao escrever código, trate as exceções primeiro.

Isso nos diz algo sobre a estrutura geral da nossa palavra produtora de dígitos. Ela terá de começar com um teste para as exceções 4/9. Em qualquer um desses casos, ela responderá correspondentemente. Se nenhuma exceção se aplicar, ela seguirá o algoritmo “normal”. Usando pseudocódigo, então:

```forth
: digit     ( n -- ) 4-or-9? IF            special cases
           ELSE     normal case THEN ;
```

Um programador Forth experiente não escreveria realmente esse pseudocódigo, mas formaria mais provavelmente uma imagem mental da estrutura para eliminar os casos especiais. Um programador menos experiente poderia achar útil capturar a estrutura num diagrama, ou em código, como fizemos aqui.

Em Forth, tentamos minimizar nossa dependência da lógica. Mas, neste caso, precisamos do condicional `IF` porque temos uma exceção que precisamos eliminar. Ainda assim, minimizamos a complexidade da estrutura de controle limitando o número de `IF THEN`s nesta definição a um.

Sim, ainda temos de distinguir entre o caso 4 e o caso 9, mas adiamos essa dimensão estrutural para definições de nível mais baixo — o teste para 4-ou-9 e o código do “caso especial”.

O que nossa estrutura realmente diz é que ou a exceção 4 ou a exceção 9 deve proibir a execução do caso normal. Não basta meramente testar cada exceção, como nesta versão:

```forth
: digit     ( n -- )    4-case? IF oner fiver         THEN
                        9-case? IF oner tener         THEN
                        normal case... ;
```

porque o caso normal nunca é excluído. (Não há maneira de colocar um `ELSE` logo antes do caso normal, porque `ELSE` deve aparecer entre `IF` e `THEN`.)

Se insistirmos em tratar a exceção 4 e a exceção 9 separadamente, poderíamos arranjar para cada exceção passar um flag adicional, indicando que a exceção ocorreu. Se qualquer um desses flags for verdadeiro, então podemos excluir o caso normal:

```forth
: digit     ( n -- )    4-case? dup IF oner fiver THEN
                        9-case? dup IF oner tener THEN
                        or 0= IF normal case THEN ;
```

Mas essa abordagem complica desnecessariamente a definição ao acrescentar novas estruturas de controle. Deixaremos como estava.

Agora temos uma ideia geral da estrutura da nossa definição principal.

Afirmamos: “Se o dígito for 5 ou mais, comece com um FIVER e subtraia cinco do valor; caso contrário, não faça nada. Depois, imprima tantos ONERS quantos forem necessários para somar o valor.”

Uma tradução direta dessas regras para Forth se pareceria com isto:

```forth
( n -- )     dup   4 > IF    fiver 5 -     THEN   oners
```

Isso está tecnicamente correto, mas, se estivermos familiarizados com a técnica da divisão com resto, veremos isso como uma situação natural para a divisão com resto por 5. Se dividirmos o número por cinco, o quociente será zero (falso) quando o número for menor que cinco, e um (verdadeiro) quando ele estiver entre 5 e 9. Podemos usá-lo como o flag booleano para dizer se queremos o FIVER inicial:

```forth
( n -- )     5 / IF    fiver    THEN ...
```

O quociente/flag torna-se o argumento de `IF`.

Além disso, o resto da divisão com resto por 5 é sempre um número entre 0 e 4, o que significa que (exceto pela nossa exceção) podemos usar o resto diretamente como argumento de `ONERS`. Revisamos nossa frase para

```forth
( n -- )    5 /mod IF     fiver    THEN    oners
```

Voltando àquela exceção, agora vemos que podemos testar tanto 4 quanto 9 com um único teste — a saber, se o resto for 4. Isso sugere que podemos fazer nosso `5 /MOD` primeiro, depois testar a exceção. Algo assim:

```forth
: digit ( n -- )
     5 /mod over 4 = IF spe ial ase                ELSE
     IF fiver THEN oners THEN ;
```

(Observe que fizemos `OVER` do resto para podermos compará-lo com 4 sem consumi-lo.)

Então acontece que temos, afinal, uma construção `IF THEN` duplamente aninhada. Mas ela parece justificada porque o `IF THEN` está tratando o caso especial. O outro é uma frase tão curta, “`IF FIVER THEN`”, que mal vale a pena transformá-lo numa definição separada. Você poderia, porém. (Mas não o faremos.)

Vamos nos concentrar no código para o caso especial. Para enunciar seu algoritmo: “Se o dígito for quatro, imprima um ONER e um FIVER. Se o dígito for nove, imprima um ONER e um TENER.”

Podemos supor que o dígito será um ou outro, ou então nunca estaríamos executando esta definição. A questão é: como dizemos qual é qual?

Novamente, podemos usar o quociente da divisão por cinco. Se o quociente for zero, o dígito deve ter sido quatro; caso contrário, foi nove. Então jogaremos o mesmo truque e usaremos o quociente como flag booleano. Escreveremos:

```forth
: almost ( quotient -- )
     IF oner tener ELSE           oner fiver     THEN ;
```

Em retrospectiva, notamos que estamos imprimindo um ONER de qualquer maneira. Podemos simplificar a definição para:

```forth
: almost ( quotient -- )
     oner IF tener ELSE            fiver    THEN ;
```

Supusemos que temos um quociente na pilha para usar. Vamos voltar à nossa definição de `DIGIT` e nos certificar de que, de fato, temos:

```forth
: digit ( n -- )
     5 /mod over 4 = IF almost ELSE
     IF fiver THEN oners THEN ;
```

Acontece que temos não apenas um quociente, mas também um resto por baixo. Estamos mantendo ambos na pilha no caso de executarmos a cláusula `ELSE`. A palavra `ALMOST`, contudo, só precisa do quociente. Então, por simetria, devemos fazer `DROP` do resto assim:

```forth
: digit ( n -- )
   5 /mod over 4 = IF almost drop               ELSE
   IF fiver THEN oners THEN ;
```

Aí temos a definição completa e codificada para produzir um único dígito de um numeral romano. Se estivéssemos desesperados para experimentá-la antes de escrever as definições auxiliares necessárias, poderíamos definir muito rapidamente um léxico de palavras para imprimir um grupo de símbolos, digamos, a linha das unidades:

```forth
: oner    ." I" ;
: fiver   ." V" ;
: tener   ." X" ;
: oners ( #-of-oners -- )
     ?dup IF 0 DO oner LOOP            THEN ;
```

antes de carregar nossas definições de `ALMOST` e `DIGIT`.

Mas não estamos tão desesperados assim. Não, estamos ansiosos para avançar para o problema de definir as palavras `ONER`, `FIVER` e `TENER` de modo que seus símbolos dependam de qual dígito decimal estamos formatando.

Vamos voltar à tabela de símbolos que desenhamos antes:

```text
           ONERs    FIVERs
    ones     I        V
    tens     X        L
hundreds     C        D
thousands    M
```

Observamos que também precisamos de um “TENER” — que é o ONER na próxima linha abaixo. É como se a tabela devesse realmente ser escrita:

```text
           ONERs    FIVERs   TENERs
    ones     I        V        X
    tens     X        L        C
hundreds     C        D        M
thousands    M
```

Mas isso parece redundante. Podemos evitá-lo? Talvez, se tentarmos um modelo diferente, talvez uma tabela linear, como esta:

*Figura 4.8: Uma representação mecânica: acessando a estrutura de dados.*

```text
             ones   I
                    V
             tens   X
                    L
         hundreds   C
                    D
        thousands   M
```

Agora podemos imaginar que cada nome de coluna (“ones”, “tens” etc.) aponta para o ONER daquela coluna. A partir daí, também podemos obter o FIVER de cada coluna alcançando um compartimento abaixo do ONER atual, e o TENER alcançando dois compartimentos abaixo.

É como construir um braço com três mãos. Podemos prendê-lo à coluna das unidades, como na Figura 4.8a, ou podemos prendê-lo à coluna das dezenas, como na Figura 4.8b, ou a qualquer potência de dez.

Um programador Forth experiente provavelmente não imaginará braços, mãos ou coisas assim. Mas deve haver uma imagem mental forte — a matéria do pensamento do hemisfério direito — antes de qualquer tentativa de construir o modelo com código.

Iniciantes que estão aprendendo a pensar desse jeito do hemisfério direito podem achar a dica seguinte útil:

> **Dica 4.25**
>
> Se você tiver dificuldade para pensar sobre um modelo conceitual, visualize-o — ou desenhe-o — como um dispositivo mecânico.

Nossa tabela é simplesmente um arranjo de caracteres. Como um caractere exige apenas um byte, vamos fazer cada “compartimento” ter um byte. Chamaremos a tabela de `ROMANS`:

```forth
Create romans       ( ones)     char I    c,      char V   c,
                    ( tens)     char X    c,      char L   c,
                ( hundreds)     char C    c,      char D   c,
               ( thousands)     char M    c,
```

Podemos selecionar um símbolo em particular da tabela aplicando dois deslocamentos diferentes ao mesmo tempo. Uma dimensão representa a casa decimal: unidades, dezenas, centenas etc. Essa dimensão é tornada “atual”, isto é, seu estado permanece o mesmo até o mudarmos.

A outra dimensão representa o tipo de símbolo que queremos — ONER, FIVER, TENER — dentro da coluna decimal atual. Essa dimensão é incidental, isto é, especificaremos qual símbolo queremos a cada vez.

Vamos começar implementando a dimensão “atual”. Precisamos de alguma maneira de apontar para a coluna decimal atual. Vamos criar uma variável chamada `COLUMN#` (pronuncia-se “column-number”) e fazer com que ela contenha um deslocamento para dentro da tabela:

```forth
Variable column# ( current offset)
: ones        0 column# ! ;
: tens        2 column# ! ;
: hundreds    4 column# ! ;
: thousands   6 column# ! ;
```

Agora podemos encontrar nosso caminho até qualquer “posição do braço” somando o conteúdo de `COLUMN#` ao endereço inicial da tabela, dado por `ROMANS`:

```forth
: column    ( -- adr-of-column )         romans    column# @    + ;
```

Vamos ver se conseguimos implementar uma das palavras para exibir um símbolo. Começaremos com `ONER`.

A coisa que queremos fazer em `ONER` é fazer `EMIT` de um caractere.

```forth
: oner                         emit ;
```

Trabalhando de trás para frente, `EMIT` exige o caractere ASCII na pilha. Como o colocamos lá? Com `C@`.

```forth
: oner                     c@ emit ;
```

`C@` exige o endereço do compartimento que contém o símbolo que queremos. Como obtemos esse endereço?

O ONER é a primeira “mão” no braço móvel — a posição para a qual `COLUMN` já está apontando. Então, o endereço que queremos é simplesmente o endereço retornado por `COLUMN`:

```forth
: oner     column          c@ emit ;
```

Agora vamos escrever `FIVER`. Ela calcula o mesmo endereço de compartimento, depois soma um para obter o próximo compartimento, antes de buscar o símbolo e emiti-lo:

```forth
: fiver    column 1+       c@ emit ;
```

E `TENER` é:

```forth
: tener    column 2+       c@ emit ;
```

Essas três definições são redundantes. Como a única diferença entre elas é o deslocamento incidental, podemos fatorar o deslocamento incidental para fora do resto das definições:

```forth
: .symbol    ( offset -- )      column +     c@ emit ;
```

Agora podemos definir:

```forth
: oner      0 .symbol ;
: fiver     1 .symbol ;
: tener     2 .symbol ;
```

Tudo o que resta para fazermos agora é decompor nosso número decimal completo numa série de dígitos decimais. Com base nas observações que já fizemos, isso deveria ser fácil. A Figura 4.9 mostra nossa listagem completa.

Voilà! Do problema, ao modelo conceitual, ao código.

Nota: esta solução não é ótima. O presente volume não trata da fase de otimização.

Mais um pensamento: dependendo de quem usa esta aplicação, talvez queiramos acrescentar verificação de erros. O fato é que o símbolo mais alto que conhecemos é M; o valor mais alto que podemos representar é 3.999, ou MMMCMXCIX.

Poderíamos redefinir `ROMAN` assim:

```forth
: roman ( n -- )
   dup 3999 > abort" too large"             roman ;
```

*Figura 4.9: Numerais romanos, resolvidos.*

```forth
                                      File roman.fs
0    \ Roman numerals                                                          8/18/83
1
2    Create romans  ( ones) char I c,                  char V    c,
3                   ( tens) char X c,                  char L    c,
 4              ( hundreds) char C c,                  char D    c,
 5             ( thousands) char M c,
 6 Variable column#  ( current_offset)
 7 : ones       0 column# ! ;
 8 : tens       2 column# ! ;
 9 : hundreds   4 column# ! ;
10 : thousands  6 column# ! ;
11
12   : column ( -- address-of-column )           romans      column# @      + ;
13
14   \ Roman numerals cont’d                                                   8/18/83
15
16 : .symbol ( offset -- )            column +     c@ emit ;
17 : oner   0 .symbol ;
18 : fiver  1 .symbol ;
19 : tener  2 .symbol ;
20
21 : oners ( #-of-oners -- )
22    ?dup IF 0 DO oner LOOP THEN ;
23 : almost  ( quotient-of-5/ -- )
24    oner IF tener ELSE fiver THEN ;
25 : digit  ( digit -- )
26    5 /mod over 4 = IF almost drop ELSE                      IF   fiver    THEN
27    oners THEN ;
28
29   \ Roman numerals cont’d                                                   8/18/83
30
31   : roman   ( number -- )       1000 /mod     thousands digit
32                                  100 /mod      hundreds digit
33                                   10 /mod          tens digit
34                                                    ones digit        ;
```

Moore:

> Há um sentido definido de correção quando você fez certo. Pode ser esse sentimento que distingue o Forth de outras linguagens, em que você nunca sente que realmente fez bem. Em Forth, é a reação “Aha!”. Você quer sair correndo e contar para alguém.
>
> É claro, ninguém apreciará como você.

## Resumo

Neste capítulo, aprendemos a desenvolver um único componente, começando primeiro por decidir sua sintaxe, depois prosseguindo com a determinação de seu(s) algoritmo(s) e estrutura(s) de dados, e concluindo com uma implementação em Forth.

Com este capítulo, completamos nossa discussão de projeto. O restante do livro discutirá estilo e técnicas de programação.

## Referências

[1] G. Polya, *How To Solve It: A New Aspect of Mathematical Method*, (Princeton, New Jersey, Princeton University Press).

[2] Leslie A. Hart, *How the Brain Works*, © 1975 by Leslie A. Hart, (New York, Basic Books, Inc., 1975).

[3] Evan Rosen, “High Speed, Low Memory Consumption Structures,” 1982 FORML Conference Proceedings, p. 191.

[4] Michael Stolowitz, “A Compiler for Programmable Logic in FORTH,” 1982 FORML Conference Proceedings, p. 257.

## Para pensar mais

Projete os componentes e descreva o(s) algoritmo(s) necessário(s) para simular o embaralhamento de um baralho de cartas. Seu algoritmo produzirá um arranjo de números, 0–51, dispostos em ordem aleatória.

A restrição especial deste problema, é claro, é que nenhuma carta pode aparecer duas vezes no arranjo.

Você pode supor que tem um gerador de números aleatórios chamado `CHOOSE`. Seu argumento de pilha é “n”; ele produz um número aleatório entre zero e n−1, inclusive. (Veja a Handy Hint, Capítulo Dez, *Starting Forth*.)

Você consegue projetar o algoritmo de embaralhamento de cartas de modo que ele evite o fardo demorado de verificar um número indeterminado de compartimentos em cada passagem do laço? Você consegue fazê-lo usando apenas o único arranjo?

# CINCO

# Implementação: elementos do estilo Forth

O Forth mal escrito já foi acusado de parecer “código que passou por um compactador de lixo”. É verdade, o Forth oferece mais liberdade no jeito como escrevemos aplicações. Mas essa liberdade também nos dá a chance de escrever código primorosamente legível e facilmente manutenível, desde que empreguemos conscientemente os elementos do bom estilo Forth.

Neste capítulo, mergulharemos na convenção de codificação Forth, incluindo:

- organização da listagem
- leiaute da tela, espaçamento e indentação
- comentários
- escolha de nomes

Eu gostaria de poder recomendar uma lista de convenções rígidas e rápidas para todos. Infelizmente, tal lista pode ser inapropriada em muitas situações. Este capítulo funde muitas convenções amplamente adotadas com preferências pessoais, comentadas com ideias alternativas e as razões das preferências. Em outras palavras:

```forth
: tip    value judgement ;
```

Eu gostaria especialmente de agradecer a Kim Harris, que propôs muitas das convenções descritas neste capítulo, por seus esforços contínuos para unificar visões divergentes sobre o bom estilo Forth.

## Organização da listagem

Um livro bem organizado tem capítulos claramente definidos, com seções claramente definidas, e um sumário para ajudá-lo a ver a organização num relance. Um livro bem organizado é fácil de ler. Um livro mal organizado torna a compreensão mais difícil e torna quase impossível encontrar informações mais tarde.

> Nota de Bernd Paysan
>
> Este capítulo precisa se concentrar mais em arquivos do que em telas

[No MCS-FORTH do MC-1000, leia “tela” neste capítulo como o bloco ou arquivo-fonte carregável equivalente; a organização hierárquica é a mesma.]

> Ainda não vejo como essas convenções de programação melhoram a legibilidade.

A necessidade de boa organização também se aplica a uma listagem de aplicação. A boa organização tem três aspectos:

1. Decomposição
2. Composição
3. Particionamento em disco

### Decomposição

Como já vimos, a organização de uma listagem deve seguir a decomposição da aplicação em léxicos. Em geral, esses léxicos devem ser sequenciados em ordem de “uso”. Os léxicos que são usados devem preceder os léxicos que os usam.

Numa escala maior, os elementos numa listagem devem ser organizados por grau de complexidade, com as variações mais complexas aparecendo em direção ao fim. É melhor arranjar as coisas de modo que você possa deixar de fora as telas finais (isto é, não carregá-las) e ainda ter uma aplicação autossuficiente e funcionando, trabalhando adequadamente exceto pela falta dos recursos mais avançados.

Discutimos a arte da decomposição extensamente no Capítulo Três.

### Composição

Composição é juntar peças para criar um todo. A boa composição exige tanta arte quanto a boa decomposição.

Uma das convenções atuais do Forth é que o código-fonte reside em “telas”, que são unidades de 1K de armazenamento de massa. (O termo “tela” refere-se a um bloco usado especificamente para código-fonte.) É possível em Forth encadear cada tela de código à próxima, ligando toda a listagem linearmente como um longo pergaminho. Essa não é uma abordagem útil. Em vez disso:

> **Dica 5.1**
>
> Estruture a listagem da sua aplicação como um livro: hierarquicamente.

Uma aplicação pode consistir de:

- Telas: a menor unidade de fonte Forth
- Léxicos: uma a três telas, o suficiente para implementar um componente
- Capítulos: uma série de léxicos relacionados, e
- Telas de carga: análogas a um sumário, uma tela que carrega os capítulos na sequência adequada.

*Figura 5.1: Exemplo de uma tela de carga de aplicação.*

```forth
                               Screen # 1
 0 \ QTF+ Load Screen                                                         07/09/83
 1 : release#    ." 2.01" ;
 2   9 load \ compiler tools, language primitives
 3  12 load \ video primitives
 4  21 load \ editor
 5  39 load \ line display
 6  48 load \ formatter
 7  69 load \ boxes
 8  81 load \ deferring
 9  90 load \ framing
10  96 load \ labels, figures, tables
11 102 load  \ table of contents generator
12
13
14
15
```

### Tela de carga da aplicação

A Figura 5.1 é um exemplo de uma tela de carga de aplicação. Como ela reside na Tela 1, você pode carregar toda esta aplicação digitando

```forth
1 load
```

Os comandos individuais de carga dentro desta tela carregam os capítulos da aplicação. Por exemplo, a Tela 12 é a tela de carga do capítulo das primitivas de vídeo.

Como ferramenta de referência, a tela de carga da aplicação diz a você onde encontrar todos os capítulos. Por exemplo, se você quiser olhar as rotinas que fazem enquadramento, pode ver que a seção começa na Tela 90.

Cada tela de carga de capítulo, por sua vez, carrega todas as telas que compõem o capítulo. Estudaremos alguns formatos para telas de carga de capítulo em breve.

O benefício principal desse esquema hierárquico é que você pode carregar qualquer seção, ou qualquer tela por si só, sem ter de carregar toda a aplicação. A modularidade do código-fonte é uma das razões do tempo rápido de retorno do Forth para editar, carregar e testar (necessário para a abordagem iterativa). Como páginas de um livro, cada tela pode ser acessada individualmente e rapidamente. É uma abordagem de “acesso aleatório” à manutenção do código-fonte.

Você também pode substituir qualquer passagem de código por uma nova versão experimental simplesmente mudando os números das telas na tela de carga. Não precisa mover longas passagens de código-fonte dentro de um arquivo.

Em aplicações pequenas, pode não haver capítulos. A tela de carga da aplicação carregará diretamente todos os léxicos. Em aplicações maiores, contudo, o nível extra de hierarquia pode melhorar a manutenibilidade.

Uma tela deve ser ou uma tela de carga ou uma tela de código, não uma mistura. Evite embutir um comando `LOAD` ou `THRU` no meio de uma tela contendo definições só porque você “precisa de algo” ou porque “ficou sem espaço”.

### Comandos de pulo

Dois comandos facilitam controlar o que é carregado em cada tela e o que é ignorado. Eles são:

```forth
\
\S also called EXIT
```

`\` pronuncia-se “skip-line” [pula-linha]. Ele faz o interpretador Forth ignorar tudo à direita dele na mesma linha. (Como `\` é uma palavra Forth, ela deve ser seguida por um espaço.) Ele não exige um delimitador.

Na Figura 5.1, você vê `\` usado de dois jeitos: para começar a linha de comentário da tela (Linha 0) e para começar comentários em linhas individuais que não têm mais código à direita do comentário.

Durante os testes, `\` também serve para temporariamente “colocar entre parênteses” linhas que já contêm um parêntese direito num nome ou comentário. Por exemplo, esses dois “pula-linha” impedem que a definição de `NUTATE` seja compilada sem causar problemas ao encontrar qualquer um dos parênteses direitos:

```forth
\ : nutate ( x y z )
\   swap rot (nutate) ;
```

`\S` pronuncia-se “skip-screen” [pula-tela]. Ele faz o interpretador Forth parar de interpretar a tela inteiramente, como se não houvesse mais nada na tela além de `\S`.

Em muitos sistemas Forth, essa função é a mesma que `EXIT`, que é a rotina de tempo de execução do ponto e vírgula. Nesses sistemas, o uso de `EXIT` é aceitável. Alguns sistemas Forth, contudo, exigem por razões internas uma rotina diferente para a função “pula-tela”. [No MCS-FORTH do MC-1000, o equivalente prático é encerrar a interpretação do fonte carregado naquele ponto, sem executar o restante.]

Definições para `\` e `\S` podem ser encontradas no Apêndice C.

### Telas de carga de capítulo

A Figura 5.2 ilustra uma tela típica de carga de capítulo. As telas carregadas por esta tela são referenciadas relativamente, não absolutamente como eram na tela de carga da aplicação.

Isso porque a tela de carga de capítulo é a primeira tela do intervalo contíguo de telas do capítulo. Você pode mover um capítulo inteiro para a frente ou para trás dentro da listagem; os ponteiros relativos na tela de carga de capítulo são independentes de posição. Tudo o que você tem de mudar é o único número na tela de carga da aplicação que aponta para o começo do capítulo.

*Figura 5.2: Exemplo de uma tela de carga de capítulo.*

```forth
                                    Screen # 100
0    \ GRAPHICS                      Chapter load                             07/11/83
1
2      1 fh load                 \ dot-drawing primitive
3      2 fh 3 fh thru            \ line-drawing primitives
4      4 fh 7 fh thru            \ scaling, rotation
5      8 fh load                 \ box
6      9 fh 11 fh thru           \ circle
7
8
9
10   corner    \ initialize relative position to low-left corner
11
12
13
14
15
```

> **Dica 5.2**
>
> Use números absolutos de tela na tela de carga da aplicação. Use números relativos de tela nas telas de carga de capítulo ou seção.

Há dois jeitos de implementar a carga relativa. O mais comum é definir:

```forth
: +load    ( offset -- )      blk @ +     load ;
```

e

```forth
: +thru ( lo-offset hi-offset -- )
     1+ swap DO i +load LOOP ;
```

Meu próprio jeito, que submeto como uma fatoração mais útil, exige uma única palavra, `FH` (veja o Apêndice C para sua definição).

A frase

```forth
1 fh load
```

lê-se “1 from here LOAD” [1 daqui LOAD] e é equivalente a `1 +LOAD`.

Da mesma forma,

```forth
2 fh    5 fh thru
```

lê-se “2 from here, 5 from here THRU” [2 daqui, 5 daqui THRU].

Alguns programadores começam cada capítulo com uma palavra fictícia; por exemplo,

```forth
: video-io ;
```

*Figura 5.3: Formato da Moore Products Co. para preâmbulos de capítulo.*

```text
                                     Screen # 101
       0 CHAPTER 5  - ORIGIN/DESTINATION - MULTILOOP BIT ROUTINES
       1
       2 DOCUMENTS - CONSOLE STRUCTURE CONFIGURATION
       3         DESIGN SPECIFICATION
       4         SECTIONS - 3.2.7.5.4.1.2.8
       5                    3.2.7.5.4.1.2.10
       6
       7    ABSTRACT       -   File control types E M T Q and R can all
       8                       originate from a Regional Satellite or a
       9                       Data Survey Satellite. These routines allow
      10                      the operator to determine whether the control
      11                      originated from a Regional Satellite or not.
      12
      13
      14
      15


                                   Screen # 102
       0 CHAPTER NOTES - Whether or not a point originates from
       1                 a Regional Satellite is determined by
       2                 the Regional bit in BITS, as follows:
       3
       4                           1 = Regional Satellite
       5                           2 = Data Survey Satellite
       6
       7                          For the location of the Regional bit
       8                          in BITS, see the Design Specification
       9                          Section - 3.2.7.5.4.1.2.10
      10
      11   HISTORY    -
      12
      13
      14
      15
```

e listam seu nome no comentário na linha onde o capítulo é carregado na tela de carga da aplicação. Isso permite fazer `FORGET` seletivamente de qualquer capítulo e recarregar daquele ponto em diante sem ter de olhar o próprio capítulo.

Dentro de um capítulo, o primeiro grupo de telas normalmente definirá aquelas variáveis, constantes e outras estruturas de dados necessárias globalmente dentro do capítulo. Depois disso virão os léxicos, carregados em ordem de “uso”. As linhas finais da tela de carga de capítulo normalmente invocam quaisquer comandos de inicialização necessários.

Alguns dos Forthwrights mais conscientes de estilo começam cada capítulo com um “preâmbulo” que discute em termos gerais a teoria de operação dos componentes descritos no capítulo. A Figura 5.3 é uma tela de preâmbulo de exemplo que demonstra o formato exigido na Moore Products Co.

Charles Moore (sem relação com a Moore Products Co.) dá menos importância à listagem hierárquica bem organizada do que eu. Moore:

> Eu estruturo aplicações hierarquicamente, mas não necessariamente listagens. Minhas listagens são organizadas de um jeito bastante desleixado, nada hierárquico no sentido de primitivas primeiro.
>
> Eu uso `LOCATE` [também conhecido como `VIEW`; veja a Handy Hint em *Starting Forth*, Capítulo Nove]. Como resultado, a listagem é muito menos cuidadosamente organizada porque tenho `LOCATE` para encontrar as coisas para mim. Nunca olho listagens.

## `-->` vs. `THRU`

Sobre o assunto da carga relativa, um jeito popular de carregar uma série de telas adjacentes é com a palavra `-->` (pronuncia-se “next block” [próximo bloco]). Essa palavra faz o interpretador cessar imediatamente de interpretar a tela atual e começar a interpretar a próxima tela (de número mais alto).

Se seu sistema fornecer `-->`, você deve escolher entre usar o comando `THRU` em sua tela de carga de capítulo para carregar cada série de telas, ou ligar cada série com as setas e fazer `LOAD` apenas da primeira da série. (Você não pode fazer ambos; acabaria carregando a maioria das telas mais de uma vez.)

A coisa agradável das setas é esta: suponha que você mude uma tela no meio de uma série e depois recarregue a tela. O resto da série será automaticamente carregado. Você não precisa saber qual é a última tela.

Essa também é a coisa desagradável das setas: não há maneira de parar o processo de carga uma vez que ele comece. Você pode compilar muitas telas a mais do que precisa para testar esta tela.

Para ficar analítico sobre isso, há três coisas que você pode querer fazer depois de fazer a mudança que acabamos de descrever:

1. carregar apenas a tela, para testar a mudança,
2. carregar toda a seção em que a tela aparece, ou
3. carregar todo o restante da aplicação.

O uso de `THRU` parece lhe dar o maior controle.

Algumas pessoas consideram a seta útil para deixar definições cruzarem fronteiras de tela. De fato, `-->` é o único jeito de compilar uma definição de alto nível (com dois-pontos) que ocupa mais de uma tela, porque `-->` é “immediate”. Mas nunca é bom estilo deixar uma definição com dois-pontos cruzar fronteiras de tela. (Elas nunca deveriam ser tão longas!)

Por outro lado, uma peça extremamente complicada e crítica em tempo de codificação em montador poderia ocupar várias telas sequenciais. Nesse caso, porém, o `LOAD` normal servirá igualmente bem, já que o montador não usa modo de compilação e, portanto, não exige imediatez.

Por fim, a seta desperdiça uma linha extra de cada tela-fonte. Não a recomendamos.

## Uma alternativa às telas: fonte em arquivos nomeados

Alguns praticantes de Forth defendem armazenar código-fonte em arquivos de texto nomeados e de comprimento variável, emulando deliberadamente a abordagem usada por compiladores e editores tradicionais. Essa abordagem pode se tornar cada vez mais comum, mas sua utilidade ainda é controversa. [No MCS-FORTH do MC-1000, arquivos nomeados são o equivalente natural das telas aqui discutidas.]

Claro, é bom não ter de se preocupar em ficar sem espaço numa tela, mas o incômodo de escrever numa área restrita é compensado por reter o controle de pedaços discretos de código. Ao desenvolver uma aplicação, você passa muito mais tempo carregando e recarregando telas do que rearranjando seu conteúdo.

Arquivos de “comprimento infinito” permitem pensamento desleixado e desorganizado e má fatoração. As definições ficam mais longas sem a disciplina imposta pelas fronteiras de bloco de 1K. A tendência se torna escrever um arquivo de 20K, ou pior: uma definição de 20K.

Talvez um compromisso agradável fosse um sistema baseado em arquivos que permitisse carga aninhada e encorajasse o uso de arquivos nomeados muito pequenos. Muito provavelmente, porém, os programadores Forth mais experientes não usariam arquivos nomeados com mais de 5K a 10K. Então, qual é o benefício?

Alguns poderiam responder a essa pergunta retórica: “É mais fácil lembrar nomes do que números.” Se for assim, então predefina aqueles números de bloco como constantes, por exemplo:

```forth
90 Constant framing
```
<!-- Tradução de trecho de "Thinking Forth", de Leo Brodie, sob licença CC BY-NC-SA 2.0. -->

Então, para carregar a seção “framing” (moldura), digite

```forth
framing load
```

Ou, para listar o bloco de carga (*load block*) da seção, digite

```forth
framing list
```

(É uma convenção que os nomes das seções terminem em “ING”.) [No MCS-FORTH do MC-1000, sem telas de disco, o equivalente prático é carregar/listar o arquivo-fonte correspondente no pendrive.]

É claro que, para minimizar o incômodo da abordagem baseada em telas, você precisa de boas ferramentas, incluindo comandos de editor que movam linhas de fonte de uma tela para outra, e palavras que desloquem uma série de telas para a frente ou para trás dentro da listagem.

## Particionamento do disco

O aspecto final da listagem bem organizada envolve padronizar um arranjo para o que vai onde no disco. Esses padrões devem ser definidos por cada empresa, departamento ou programador individual, dependendo da natureza do trabalho.

**Figura 5.4: Exemplo de um esquema de particionamento de disco dentro de um departamento.**

- A tela 0 é a tela de título, mostrando o nome da aplicação, o número da versão atual e o autor principal.
- A tela 1 é o bloco de carga da aplicação.
- A tela 2 é reservada para uma possível continuação da tela 1.
- As telas 4 e 5 contêm as mensagens do sistema.
- As telas 9 a 29 incorporam utilitários gerais necessários nesta aplicação, mas não restritos a ela.
- A tela 30 começa as telas da aplicação.

A Figura 5.4 mostra o esquema de particionamento de um departamento típico.

Em muitas empresas de Forth, considera-se desejável começar seções de código em números de tela divisíveis por três. As grandes divisões de um disco devem ser feitas em limites divisíveis por trinta.

A razão? Por convenção, as telas Forth são impressas três por página, com a tela do topo sempre divisível por três. Essa página é chamada de “tríade” (*triad*); a maioria dos sistemas Forth inclui a palavra `TRIAD` para produzi-la, recebendo como argumento o número de qualquer uma das três telas da tríade. Por exemplo, se você digitar

```forth
77 triad
```

obterá uma página que inclui 75, 76 e 77.

O principal benefício dessa convenção é que, se você alterar uma única tela, pode simplesmente encaixar a nova tríade na sua pasta que contém a listagem atual, substituindo exatamente uma página, sem telas sobrepostas.

Da mesma forma, a palavra `INDEX` lista a primeira linha de cada tela, 60 por página, em limites divisíveis por 60.

> **Dica 5.3** — Comece seções ou léxicos em números de tela divisíveis por três. Comece aplicações ou capítulos em números de tela divisíveis por trinta.

## Eletivas

Os fornecedores de sistemas Forth têm um problema. Se quiserem incluir todos os comandos que o cliente possa esperar — palavras para controlar gráficos, impressoras e outras comodidades —, muitas vezes descobrem que o sistema inchou até ocupar mais da metade da capacidade de memória do computador, deixando menos espaço para programadores sérios compilarem suas aplicações.

A solução é o fornecedor oferecer o esqueleto básico como um núcleo pré-compilado, com os extras fornecidos em forma de fonte. Essa abordagem permite ao programador escolher as rotinas especiais realmente necessárias.

Essas rotinas carregáveis pelo usuário são chamadas de “eletivas” (*electives*). Aritmética de comprimento duplo, suporte a data e hora, comandos `CASE` e a construção `DOER`/`MAKE` (descrita mais adiante) são alguns dos recursos que os sistemas Forth deveriam oferecer como eletivas. [No MCS-FORTH, residente num banco de flash de 16 KiB, essa lógica vale ainda mais: o núcleo fica enxuto e os extras entram como fonte carregado.]

## Leiaute da tela

Nesta seção, discutiremos o leiaute de cada tela de fonte.

> **Dica 5.4** — Reserve a linha 0 como “linha de comentário”.

A linha de comentário serve tanto como cabeçalho da tela quanto como uma linha no `INDEX` do disco. Ela deve descrever a finalidade da tela (não listar as palavras nela definidas).

A linha de comentário contém, no mínimo, o nome da tela. Em aplicações maiores, você também pode incluir tanto o nome do capítulo quanto o nome da tela. Se a tela for uma de uma série de telas que implementam um léxico, você deve incluir também um “número de página”.

O canto superior direito é reservado para o “carimbo” (*stamp*). O carimbo inclui a data da revisão mais recente e, quando a autoria é importante, as iniciais do programador (três caracteres à esquerda da data); por exemplo:

```forth
( Chapter name                Screen Name -- pg #           JPJ 06/10/83)
```

Alguns editores Forth inserem o carimbo para você ao toque de uma tecla.

Uma forma comum de representar datas é

```forth
mm-dd-yy
```

isto é, 6 de fevereiro de 1984 seria expresso como

```forth
02-06-84
```

Uma alternativa cada vez mais popular usa

```forth
ddMmmyy
```

onde “Mmm” é uma abreviatura de três letras do mês. Por exemplo:

```forth
22Oct84
```

Essa forma requer menos caracteres do que

```forth
10-22-84
```

e elimina a possível confusão entre datas e meses.

Se o seu sistema tiver `\` (“skip-line”, pular linha — veja o Apêndice C), você pode escrever a linha de comentário assim:

```forth
\ Chapter name               Screen Name -- pg.#                JPJ 06/10/83
```

Como em todos os comentários, use letras minúsculas ou uma mistura de minúsculas e maiúsculas na linha de comentário.

Uma maneira de fazer o índice de uma aplicação revelar mais sobre a organização das telas é indentar a linha de comentário em três espaços nas telas que continuam um léxico. A Figura 5.5 mostra uma parte de uma lista produzida por `INDEX`, na qual as linhas de comentário das telas de continuação estão indentadas.

> **Dica 5.5** — Comece todas as definições na borda esquerda da tela e defina apenas uma palavra por linha.

Ruim:

```forth
: arriving      ." Hello" ;        : departing         ." Goodbye" ;
```

Bom:

```forth
: arriving      ." Hello" ;
: departing      ." Goodbye" ;
```

Essa regra facilita encontrar uma definição na listagem. (Quando as definições continuam por mais de uma linha, as linhas seguintes devem sempre ser indentadas.)

**Figura 5.5: A saída de `INDEX` mostrando linhas de comentário indentadas.**

```forth
 90 \ Graphics           Chapter load                                  JPJ 06/10/83
 91    \ Dot-drawing primitives                                        JPJ 06/10/83
 92 \ Line-drawing primitives                                          JPJ 06/11/83
 93    \ Line-drawing primitives                                       JPJ 06/10/83
 94    \ Line-drawing primitives                                       JPJ 09/02/83
 95 \ Scaling, rotation                                                JPJ 06/10/83
 96    \ Scaling, rotation                                             JPJ 02/19/84
 97    \ Scaling, rotation                                             JPJ 02/19/84
 98    \ Scaling, rotation                                             JPJ 02/19/84
 99 \ Boxes                                                            JPJ 06/10/83
100 \ Circles                                                          JPJ 06/10/83
101    \ Circles                                                       JPJ 06/10/83
102    \ Circles                                                       JPJ 06/10/83
```

`VARIABLE`s e `CONSTANT`s também devem ser definidas uma por linha. (Veja “Exemplos de bom estilo de comentário” no Apêndice E.) Isso deixa espaço para um comentário explicativo na mesma linha. A exceção é uma grande “família” de palavras (definidas por uma palavra definidora comum) que não precisam de comentários individuais:

```forth
0 Hue black          1 Hue blue           2 Hue green
3 Hue cyan           4 Hue red            5 Hue magenta
```

> **Dica 5.6** — Deixe bastante espaço no fim da tela para acréscimos posteriores.

Na sua primeira passagem, preencha cada tela com no máximo metade de código. A abordagem iterativa exige que você primeiro esboce os componentes da sua aplicação e depois os desenvolva iterativamente, até que todos os requisitos sejam satisfeitos. Normalmente, isso significa acrescentar novos comandos, ou acrescentar o tratamento de casos especiais, às telas existentes. (Nem sempre, porém. Uma nova iteração pode revelar uma simplificação do código. Ou uma nova complexidade pode, na verdade, pertencer a outro componente e dever ser fatorada para fora, para outra tela.)

Deixar bastante espaço desde o início torna os acréscimos posteriores mais agradáveis. Um autor recomenda que, na passagem inicial, a tela contenha cerca de 20–40 por cento de código e 80–60 por cento de espaço em branco [1].

Não pule uma linha entre cada definição. Você pode, no entanto, pular uma linha entre grupos de definições.

> **Dica 5.7** — Todas as telas devem deixar `BASE` ajustada para `DECIMAL`.

Mesmo que você tenha três telas seguidas nas quais o código esteja escrito em `HEX` (três telas de código assembler, por exemplo), cada tela deve ajustar `BASE` para `HEX` no topo e restaurar a base para `DECIMAL` no fim. Essa regra garante que cada tela possa ser carregada separadamente, para fins de teste, sem bagunçar o estado das coisas. Além disso, ao ler a listagem, você sabe que os valores estão em decimal, a menos que a tela diga explicitamente `HEX`.

Algumas empresas levam essa regra ainda mais longe. Em vez de reajustar a base bruscamente para `DECIMAL` no fim, elas a reajustam para o que ela era no início. Esse seguro extra pode ser obtido desta maneira:

```forth
base @       hex    \ save original BASE on stack
0A2 Constant bells
0A4 Constant whistles
... etc. ...
base !              \ restore it
```

Às vezes, um argumento é passado na pilha de tela para tela, como o valor devolvido por `BEGIN` ou `IF` numa definição assembler de várias telas, ou o endereço-base passado de uma palavra definidora para outra — veja “Fatoração em tempo de compilação” no Capítulo Seis. Nesses casos, é melhor salvar o valor de `BASE` na pilha de retorno, assim:

```forth
base @ >r        hex
... etc. ...
r> base !
```

Algumas pessoas adotam como política usar essa abordagem em qualquer tela que altere `BASE`, para não terem de se preocupar com isso.

Moore prefere definir `LOAD` de modo a invocar `DECIMAL` depois do carregamento. Essa abordagem simplifica o conteúdo da tela, porque você não precisa se preocupar em reajustar.

## Espaçamento e indentação

> **Dica 5.8** — Espaçamento e indentação são essenciais para a legibilidade.

Os exemplos deste livro usam convenções amplamente aceitas de estilo de espaçamento e indentação. O espaço em branco, usado adequadamente, confere legibilidade. Não há penalidade por deixar espaço nas telas de fonte, exceto a memória de disco, que é barata.

Para quem gosta das suas convenções em preto e branco, a Tabela 5.1 é uma lista de diretrizes. (Mas lembre-se: o interpretador do Forth não poderia se importar menos com espaçamento ou indentação.)

A última posição de cada linha deve ficar em branco, exceto para:

1. cadeias entre aspas que continuem na linha seguinte, ou
2. o fim de um comentário.

Um comentário que começa com `\` pode continuar até o fim da linha. Além disso, um comentário que começa com `(` pode ter o seu parêntese direito delimitador na última coluna.

Aqui estão alguns erros comuns de espaçamento e indentação:

Ruim (nome não separado do corpo da definição):

```forth
: push heave ho ;
```

Bom:

```forth
: push     heave ho ;
```

Ruim (linhas seguintes não indentadas em três espaços):

```forth
: riddance ( thing-never-to-darken-again -- )
darken never again ;
```

Bom:

```forth
: riddance ( thing-never-to-darken-again -- )
   darken never again ;
```

Ruim (falta de fraseado):

```forth
: gettysburg       4 score 7 years + ago ;
```

Bom:

```forth
: gettysburg       4 score       7 years +        ago ;
```

Frasear é uma arte subjetiva; ainda não vi um conjunto útil de regras formais. Simplesmente busque a legibilidade.

## Convenções de comentários

Comentar adequadamente é essencial. Há cinco tipos de comentários: comentários de efeito na pilha, comentários de estrutura de dados, comentários do fluxo de entrada, comentários de finalidade e comentários narrativos.

Um comentário de efeito na pilha mostra os argumentos que a definição consome da pilha e os argumentos que ela devolve à pilha, se houver.

Um comentário de estrutura de dados indica a posição e o significado dos elementos numa estrutura de dados. Por exemplo, um buffer de texto pode conter uma contagem no primeiro byte e 63 bytes livres para texto.

**Tabela 5.1: Diretrizes de indentação e espaçamento**

- 1 espaço entre os dois-pontos e o nome
- 2 espaços entre o nome e o comentário*
- 2 espaços, ou um retorno de carro, depois do comentário e antes da definição*
- 3 espaços entre o nome e a definição, se nenhum comentário for usado
- 3 espaços de indentação em cada linha seguinte (ou múltiplos de 3 para indentação aninhada)
- 1 espaço entre palavras/números dentro de uma frase
- 2 ou 3 espaços entre frases
- 1 espaço entre a última palavra e o ponto e vírgula
- 1 espaço entre o ponto e vírgula e `IMMEDIATE` (se invocado)

Sem linhas em branco entre definições, exceto para separar grupos distintos de definições.

\* Uma alternativa frequentemente vista pede 1 espaço entre o nome e o comentário e 3 entre o comentário e a definição. Uma técnica mais liberal usa 3 espaços antes e depois do comentário. O que quer que você escolha, seja consistente.

Um comentário do fluxo de entrada indica quais cadeias a palavra espera ver no fluxo de entrada. Por exemplo, a palavra Forth `FORGET` varre o fluxo de entrada em busca do nome de uma entrada do dicionário.

Um comentário de finalidade descreve, no menor número de palavras possível, o que a definição faz. Como a definição funciona não é assunto do comentário de finalidade.

Um comentário narrativo aparece no meio de uma definição para explicar o que está acontecendo, geralmente linha a linha. Os comentários narrativos são usados apenas no “formato vertical”, que descreveremos numa seção posterior.

Os comentários são geralmente digitados em letras minúsculas, para distingui-los do código-fonte. (A maioria das palavras Forth é escrita com letras maiúsculas, mas grafias em minúsculas às vezes são usadas em casos especiais.)

Nas seções seguintes, resumiremos os formatos padronizados para esses tipos de comentários e daremos exemplos de cada tipo.

## Notação de pilha

> **Dica 5.9** — Toda definição de dois-pontos ou de código que consome e/ou devolve quaisquer argumentos na pilha deve incluir um comentário de efeito na pilha.

“Notação de pilha” refere-se às convenções para representar o que está na pilha. As formas de notação de pilha incluem “retratos da pilha” (*stack pictures*), “efeitos na pilha” (*stack effects*) e “comentários de efeito na pilha” (*stack-effect comments*).

### Retrato da pilha

Um retrato da pilha representa itens que se entende estarem na pilha num dado momento. Os itens são listados da esquerda para a direita, com o item mais à esquerda representando o fundo da pilha e o item mais à direita representando o topo.

Por exemplo, o retrato da pilha

```forth
n1 n2
```

indica dois números na pilha, com `n2` no topo (a posição mais acessível).

Essa é a mesma ordem que você usaria para digitar esses valores; isto é, se `n1` for 100 e `n2` for 5000, você digitaria

```forth
100 5000
```

para colocar esses valores corretamente na pilha.

Um retrato da pilha pode incluir abreviaturas, como “n1”, ou palavras escritas por extenso. Normalmente usam-se abreviaturas. Algumas abreviaturas padrão aparecem na Tabela 5.2. Quer se usem abreviaturas ou palavras por extenso, cada item da pilha deve ser separado por um espaço.

Se um item da pilha for descrito com uma frase (como “address-of-latest-link”, endereço do elo mais recente), as palavras da frase devem ser unidas por hífens. Por exemplo, o retrato da pilha:

```forth
address current-count max-count
```

mostra três elementos na pilha.

### Efeito na pilha

Um “efeito na pilha” mostra dois retratos da pilha: um retrato de quaisquer itens que possam ser consumidos por uma definição e outro retrato de quaisquer itens devolvidos pela definição. O retrato do “antes” vem primeiro, seguido de dois hífens, e depois o retrato do “depois”.

Por exemplo, o efeito na pilha do operador de adição do Forth, `+`, é

```forth
n n -- sum
```

onde `+` consome dois números e devolve a soma deles.

Lembre-se de que o efeito na pilha descreve apenas o resultado líquido da operação sobre a pilha. Outros valores que por acaso residam na pilha abaixo dos argumentos de interesse não precisam ser mostrados. Nem valores que possam aparecer ou desaparecer enquanto a operação está executando.

Se a palavra devolver quaisquer argumentos de entrada inalterados, eles devem ser repetidos no retrato de saída; por exemplo:

```forth
3rd 2nd top-input -- 3rd 2nd top-output
```

Inversamente, se a palavra alterar quaisquer argumentos, o comentário de pilha deve usar um descritor diferente:

```forth
n1 -- n2
n -- n'
```

Um efeito na pilha pode aparecer num glossário formatado.

### Comentário de efeito na pilha

Um “comentário de efeito na pilha” é um efeito na pilha que aparece no código-fonte cercado por parênteses. Aqui está o comentário de efeito na pilha da palavra `COUNT`:

```forth
( address-of-counted-string -- address-of-text count)
```

ou:

```forth
( 'counted-string -- 'text count)
```

(A “contagem” está no topo da pilha depois que a palavra executou.)

Se uma definição não tiver efeito sobre a pilha (isto é, nenhum efeito de que o usuário tenha ciência, apesar das piruetas que ocorram dentro da definição), ela não precisa de comentário de efeito na pilha:

```forth
: BAKE      COOKIES OVEN ! ;
```

Por outro lado, você pode querer usar um comentário de pilha vazio — isto é,

```forth
: BAKE      ( -- )    COOKIES OVEN ! ;
```

para enfatizar que a palavra não tem efeito sobre a pilha.

Se uma definição consome argumentos, mas não devolve nenhum, o hífen duplo é opcional. Por exemplo,

```forth
( address count -- )
```

pode ser encurtado para

```forth
( address count)
```

A suposição por trás dessa convenção é esta: há muito mais definições de dois-pontos que consomem argumentos e não devolvem nada do que definições que não consomem nada e devolvem argumentos.

### Padrões de abreviaturas de pilha

As abreviaturas usadas na notação de pilha devem ser consistentes. A Tabela 5.2 lista a maioria das abreviaturas comumente usadas. (Essa tabela reaparece no Apêndice E.)

Os termos “comprimento simples”, “comprimento duplo” etc. referem-se ao tamanho de uma “célula” no sistema Forth em particular. (Se o sistema usa uma célula de 16 bits, “n” representa um número de 16 bits; se o sistema usa uma célula de 32 bits, “n” representa um número de 32 bits.) [No MCS-FORTH, a célula é de 16 bits.]

### Notação de flags

A Tabela 5.2 mostra três maneiras de representar uma flag booleana. Para ilustrar, aqui estão três versões do mesmo comentário de pilha para a palavra `-TEXT`:

```forth
( a1 u a2 -- ?)
( a1 u a2 -- t=no-match)
( a1 u a2 -- f=match)
```

O sinal de igual depois dos símbolos “t” e “f” equipara o resultado da flag ao seu significado. O lado do resultado da segunda versão seria lido como “verdadeiro significa sem correspondência”.

### Notação de possibilidades variáveis

Algumas definições produzem um efeito na pilha diferente sob circunstâncias diferentes.

Se o número de itens na pilha permanecer o mesmo em todas as condições, mas os itens em si mudarem, você pode usar a barra vertical (`|`) para significar “ou”. O comentário de efeito na pilha a seguir descreve uma palavra que devolve o endereço de um arquivo ou, se o arquivo solicitado não for encontrado, zero:

```forth
( -- address|0=undefined-file)
```

**Tabela 5.2: Abreviaturas de comentários de pilha**

| Abreviatura | Significado |
|---|---|
| `n` | número com sinal de comprimento simples |
| `d` | número com sinal de comprimento duplo |
| `u` | número sem sinal de comprimento simples |
| `ud` | número sem sinal de comprimento duplo |
| `t` | comprimento triplo |
| `q` | comprimento quádruplo |
| `c` | valor de caractere de 7 bits |
| `b` | byte de 8 bits |
| `?` | flag booleana; ou: |
| `t=` | verdadeiro |
| `f=` | falso |
| `a` ou `adr` | endereço |
| `acf` | endereço do campo de código |
| `apf` | endereço do campo de parâmetros |
| `'` | (como prefixo) endereço de |
| `sd` | (como par) origem destino |
| `lo hi` | limite inferior limite superior (inclusive) |
| `#` | contagem |
| `o` | deslocamento (*offset*) |
| `i` | índice |
| `m` | máscara |
| `x` | indiferente (notação de estrutura de dados) |

Um “deslocamento” é uma diferença expressa em unidades absolutas, como bytes. Um “índice” é uma diferença expressa em unidades lógicas, como elementos ou registros.

Se o número de itens num retrato da pilha puder variar — seja no retrato do “antes”, seja no do “depois” —, você deve escrever as duas versões do retrato inteiro da pilha, junto com o hífen duplo, separadas pelo símbolo “ou”. Por exemplo:

```forth
-find      ( -- apf len t=found | -- f=not-found )
```

Esse comentário indica que, se a palavra for encontrada, três argumentos são devolvidos (com a flag no topo); caso contrário, apenas uma flag falsa é devolvida.

Note a importância do segundo “--”. A sua omissão indicaria que a definição sempre devolvia três argumentos, sendo o do topo uma flag.

Se você preferir, pode escrever o efeito inteiro na pilha duas vezes, seja na mesma linha, separado por três espaços:

```forth
?dup     \ if zero: ( n -- n)          if non-zero:( n -- n n)
```

ou listado verticalmente:

```forth
-find    \     found:( -- apf len t )
         \ not-found:( -- f )
```

## Comentários de estrutura de dados

Um “comentário de estrutura de dados” representa os elementos numa estrutura de dados. Por exemplo, aqui está a definição de um buffer de inserção chamado `|INSERT`:

```forth
Create |insert      64 allot    \   { 1# | 63text }
```

As “faces” (chaves) começam e terminam o comentário de estrutura; as barras separam os vários elementos da estrutura; os números representam bytes por elemento. No comentário acima, o primeiro byte contém a contagem, e os 63 bytes restantes contêm o texto.

Um “comentário de bits” usa o mesmo formato de um comentário de estrutura de dados para representar o significado dos bits num byte ou célula. Por exemplo, o comentário de bits

```forth
{ 1busy? | 1acknowledge? | 2x | 6input-device |
   6output-device }
```

descreve o formato de um registrador de estado de 16 bits de um canal de comunicação. Os dois primeiros bits são flags, os dois bits seguintes não são usados, e o par final de campos de seis bits indica os dispositivos de entrada e de saída aos quais esse canal está conectado.

Se mais de uma estrutura de dados empregar o mesmo padrão de elementos, escreva o comentário apenas uma vez (possivelmente no preâmbulo) e dê um nome ao padrão, para referência nas telas seguintes. Por exemplo, se o preâmbulo der ao padrão de bits acima o nome “status”, então “status” pode ser usado em comentários de pilha para indicar valores com esse padrão:

```forth
: status?     ( -- status) ... ;
```

Se uma `2VARIABLE` contiver um valor de comprimento duplo, o comentário deve ser um retrato da pilha que indique o conteúdo:

```forth
2Variable price      \ price in cents
```

Se uma `2VARIABLE` contiver dois elementos de dados de comprimento simples, ela recebe um retrato da pilha mostrando o que estaria na pilha depois de um `2@`. Assim:

```forth
2Variable measurements ( height weight )
```

Isso é diferente do comentário que seria usado se `MEASUREMENTS` fosse definida por `CREATE`:

```forth
Create measurements 2 cells allot              \ { 2weight | 2height }
```

(Embora ambas as declarações produzam o mesmo resultado no dicionário, o uso de `2VARIABLE` implica que os valores normalmente serão “2-buscados” e “2-armazenados” juntos — por isso usamos um comentário de pilha. A parte de ordem alta, que aparece no topo da pilha, é listada à direita. O uso de `CREATE` implica que os valores normalmente serão buscados e armazenados separadamente — por isso usamos um comentário de estrutura de dados. O item na posição 0 é listado à esquerda.)

## Comentários do fluxo de entrada

O comentário do fluxo de entrada indica quais palavras e/ou cadeias se presume estarem no fluxo de entrada. A Tabela 5.3 lista as designações usadas para argumentos do fluxo de entrada.

**Tabela 5.3: Designações de comentários do fluxo de entrada**

| Designação | Significado |
|---|---|
| `c` | caractere único, delimitado por branco |
| `name` | sequência de caracteres, delimitada por branco |
| `text` | sequência de caracteres, delimitada por não-branco |

Siga “text” com o delimitador real exigido, entre colchetes angulares; por exemplo: `"text<">"` ou `"text<)>"`.

O comentário do fluxo de entrada aparece dentro do comentário de pilha e não é encapsulado entre o seu próprio par de parênteses, mas simplesmente cercado por aspas de cada lado. Por exemplo, aqui está uma maneira de comentar a definição de `'` (tick, apóstrofo), mostrando o comentário do fluxo de entrada junto com o comentário de pilha:

```forth
: '     ( "name" -- a )
```

A propósito, há três maneiras distintas de receber entrada de cadeia. Para evitar confusão, aqui estão os termos:

**Varrer em busca de** (*scanning-for*) significa olhar adiante no fluxo de entrada, seja em busca de uma palavra ou número, como no caso do tick, seja em busca de um delimitador, como no caso de `."` e `(`.

**Esperar** (*expecting*) significa aguardar. `EXPECT` e `KEY`, e as definições que os invocam, são as que “esperam” entrada.

**Presumir** (*presuming*) indica que, no uso normal, algo se seguirá. A palavra `:` “varre em busca do” nome a ser definido e “presume” que uma definição se seguirá.

O comentário do fluxo de entrada só é apropriado para entrada que está sendo varrida em busca de algo.

## Comentários de finalidade

> **Dica 5.10** — Toda definição deve trazer um comentário de finalidade, a menos que:
>
> 1. a sua finalidade esteja clara a partir do seu nome ou do seu comentário de efeito na pilha, ou
> 2. ela consista de três ou menos palavras.

O comentário de finalidade deve ser mantido no mínimo — nunca mais do que uma linha inteira. Por exemplo:

```forth
: cold    \ restore system to start condition
    ... ;
```

Use o modo imperativo: “set Foreground color” (ajuste a cor de primeiro plano), não “sets Foreground color” (ajusta a cor de primeiro plano).

Por outro lado, a finalidade de uma palavra muitas vezes pode ser descrita em termos do seu comentário de efeito na pilha. Você raramente precisa tanto de um comentário de pilha quanto de um comentário de finalidade. Por exemplo:

```forth
: spaces     ( #)     ... ;
```

ou

```forth
: spaces     ( #spaces-to-type -- )         ... ;
```

Essa definição recebe como argumento de entrada um número que representa a quantidade de espaços a digitar.

```forth
: element     ( element# -- 'element )        cells   table + ;
```

Essa definição converte um índice, que ela consome, num endereço dentro de uma tabela de elementos de 2 bytes, correspondente ao elemento indexado.

```forth
: pad     ( -- 'scratch-pad )       here   80 + ;
```

Essa definição devolve o endereço de uma região de rascunho da memória. [No MCS-FORTH, `PAD` é uma área fixa de rascunho em `$0640`.]

Ocasionalmente, a legibilidade é mais bem servida incluindo ambos os tipos de comentário. Nesse caso, o comentário de finalidade deve aparecer por último. Por exemplo:

```forth
: block     ( n -- a )     \     ensure block n in buffer at a
```

> **Dica 5.11** — Indique o tipo de comentário pela ordem: comentários do fluxo de entrada e de pilha primeiro, comentários de finalidade por último.

Por exemplo:

```forth
: get      ( "name" -- a ) \      get first match
```

Se você preferir usar `(`, então escreva:

```forth
: get      ( "name" -- a )        ( get first match)
```

Se necessário, você pode colocar o comentário de finalidade numa segunda linha:

```forth
: word ( c "name<c>" -- a )
   \ scan for string delimt'd by "c"; leave at a
   ... ;
```

## Comentários para palavras definidoras

A definição de uma palavra definidora envolve dois comportamentos:

- o da palavra definidora enquanto ela define a sua “filha” (comportamento em tempo de compilação), e
- o da própria filha (comportamento em tempo de execução).

Esses dois comportamentos devem ser comentados separadamente.

> **Dica 5.12** — Comente o comportamento em tempo de compilação de uma palavra definidora da maneira usual; comente o seu comportamento em tempo de execução separadamente, depois da palavra `DOES>` (ou `;CODE`).

Por exemplo:

```forth
: Constant ( n ) Create ,
   DOES> ( -- n) @ ;
```

O comentário de efeito na pilha do comportamento em tempo de execução (da filha) representa o efeito líquido na pilha para a palavra filha. Portanto, ele não inclui o endereço devolvido por `DOES>`, embora esse endereço esteja na pilha quando o código em tempo de execução começa.

Ruim (o comentário em tempo de execução inclui o `apf`):

```forth
: array   ( "name" #cells -- )
   Create cells allot
   DOES>   ( i apf -- 'cell ) swap            cells + ;
```

Bom:

```forth
: array   ( "name" #cells -- )
   Create cells allot
    DOES> ( i -- 'cell ) swap          cells + ;
```

As palavras definidas por essa palavra `ARRAY` exibirão o efeito na pilha:

```forth
( i -- 'cell)
```

Se a palavra definidora não especificar o comportamento em tempo de execução, ainda assim existe um comportamento em tempo de execução, e ele pode ser comentado:

```forth
: Variable    ( name ( -- )        Create     1 cells allot ;
   \ DOES>    ( -- adr )
```

## Comentários para palavras compiladoras

Como nas palavras definidoras, a maioria das palavras compiladoras envolve dois comportamentos:

1. o da palavra compiladora enquanto a definição na qual ela aparece é compilada;
2. o da rotina em tempo de execução que executará quando invocarmos a palavra sendo definida.

Novamente, devemos comentar cada comportamento separadamente.

> **Dica 5.13** — Comente o comportamento em tempo de execução de uma palavra compiladora da maneira usual; comente o seu comportamento em tempo de compilação separadamente, começando com o rótulo “Compile:”.

Por exemplo:

```forth
: IF   ( ? -- ) ...
\ Compile:   ( -- address-of-unresolved-branch)
   ... ; immediate
```

No caso das palavras compiladoras, o primeiro comentário descreve o comportamento em tempo de execução, que geralmente é a sintaxe para usar a palavra. O segundo comentário descreve o que a palavra realmente faz ao compilar (o que é de menor importância para o usuário).

Outros exemplos:

```forth
: abort" ( ? -- )
\ Compile:  text"         ( -- )
```

Ocasionalmente, uma palavra compiladora pode exibir um comportamento diferente quando invocada fora de uma definição de dois-pontos. Tais palavras (para ser exigente quanto a isso) requerem três comentários. Por exemplo:

```forth
: ASCII ( -- c)
\ Compile:   c   ( -- )
\ Interpret:   c   ( -- c )
   ... ; immediate
```

O Apêndice E inclui duas telas mostrando bom estilo de comentário.

## Formato vertical versus formato horizontal

A finalidade de comentar é permitir que um leitor do seu código determine facilmente o que está acontecendo. Mas quanto comentário é necessário? Para determinar o nível de comentário apropriado às suas circunstâncias, você deve se fazer duas perguntas:

- Quem lerá o meu código?
- Quão legíveis são as minhas definições?

Há dois estilos básicos de comentário para escolher. O primeiro estilo, muitas vezes chamado de “formato vertical”, inclui uma descrição passo a passo do processo, à maneira de uma listagem em linguagem assembler bem comentada. Esses comentários linha a linha são chamados de “comentários narrativos”.

```forth
\ CRC Checksum                                      07/15/83
: accumulate   ( oldcrc char -- newcrc)
   256 *               \ shift char to hi-order byte
   xor                 \ & xor into previous crc
   8 0 DO              \ Then for eight repetitions,
       dup 0< IF       \ if hi-order bit is "1"
          16386 xor    \ xor it with mask and
          dup +        \ shift it left one place
          1+           \ set lo-order bit to "1"
              ELSE     \ otherwise, i.e. hi-order bit is "0"
          dup +        \ shift it left one place
              THEN
       LOOP ;          \ complete the loop
```

A outra abordagem não intercala comentários narrativos entre frases de código. Isso é chamado de “formato horizontal”.

```forth
: accumulate ( oldcrc char -- newcrc)
   256 * xor 8 0 DO dup 0< IF
      16386 xor dup + 1+ ELSE dup +               THEN    LOOP ;
```

O formato vertical é preferido quando uma grande equipe de programadores está codificando e mantendo a aplicação. Tipicamente, tal equipe incluirá vários programadores juniores responsáveis por pequenas correções. Num ambiente assim, comentar diligentemente pode economizar muito tempo e aborrecimento. Como diz Johnson, da Moore Products Co.: “Ao manter código, você geralmente está interessado em apenas uma pequena seção, e quanto mais informação estiver escrita ali, melhores as suas chances de uma correção rápida.”

Aqui estão várias regras pertinentes exigidas dos programadores Forth da Moore Products Co. (estou parafraseando):

1. Será usado um formato vertical. Os comentários aparecerão à direita do código-fonte, mas podem continuar até engolir totalmente a linha seguinte, se necessário.
2. Deve haver mais caracteres de comentário do que caracteres de fonte. (A empresa incentiva nomes descritivos longos, com mais de dez caracteres, e permite que os nomes sejam contados como caracteres de comentário.)
3. Qualquer estrutura condicional ou palavra da aplicação deve aparecer numa linha separada. “Palavras de ruído” podem ser agrupadas. A indentação é usada para mostrar condicionais aninhados.

Há algumas dificuldades com esse formato, no entanto. Para começar, comentar linha a linha consome tempo, mesmo com um bom editor de telas. A produtividade pode ser sufocada, especialmente quando parar para escrever os comentários quebra a sua linha de raciocínio.

Além disso, você também deve garantir cuidadosamente que os comentários estejam atualizados. Muito frequentemente o código é corrigido, a revisão é testada, a alteração funciona — e o programador se esquece de alterar os comentários. Quanto mais comentários houver, maior a probabilidade de estarem errados. Se estiverem errados, são piores do que inúteis.

Esse problema pode ser aliviado se o supervisor do projeto revisar cuidadosamente o código e garantir a precisão dos comentários.

Finalmente, comentar linha a linha pode permitir uma falsa sensação de segurança. Não suponha que, porque cada linha tem um comentário, a aplicação esteja bem comentada. Comentar linha a linha não aborda os aspectos significativos da operação de uma definição. O que, por exemplo, é o raciocínio por trás do algoritmo de soma de verificação (*checksum*) usado? Quem sabe, a partir dos comentários narrativos?

Para descrever adequadamente, em prosa, as implicações de um dado procedimento, geralmente são necessários muitos parágrafos, não uma única frase. Tais descrições pertencem adequadamente à documentação auxiliar ou ao preâmbulo do capítulo.

Apesar dessas cautelas, muitas empresas consideram o formato vertical necessário. Certamente uma equipe recém-exposta ao Forth deve adotá-lo, assim como qualquer equipe muito grande.

E quanto ao formato horizontal? Talvez seja uma questão de arte versus praticidade, mas sinto-me compelido a defender o formato horizontal como igualmente válido e, em alguns aspectos, superior.

Se o código Forth for realmente bem escrito, não deve haver nada ambíguo nele. Isso significa que:

- os léxicos de apoio têm uma sintaxe bem projetada;
- as entradas e saídas da pilha estão comentadas;
- a finalidade está comentada (se não estiver clara a partir do nome ou do comentário de pilha);
- as definições não são longas demais;
- não há argumentos demais passados a uma única definição pela pilha (veja “A pilha estilosa” no Capítulo Sete).

O Forth simplesmente não é como outras linguagens, nas quais comentar linha a linha é uma das poucas coisas que você pode fazer para tornar os programas mais legíveis.

Código Forth habilmente escrito é como poesia, contendo significado preciso que tanto o programador quanto a máquina podem ler facilmente. O seu objetivo deve ser escrever código que não precise de comentário, mesmo que você escolha comentá-lo. Projete a sua aplicação de modo que o código, e não os comentários, transmita o significado.

Se você conseguir, poderá eliminar a bagunça do comentário excessivo, alcançando uma pureza de expressão sem explicações redundantes.

*[Legenda da ilustração:] Wiggins, orgulhoso da sua técnica de comentário.*

> **Dica 5.14** — A documentação mais precisa e menos cara é o código autodocumentado.

Infelizmente, mesmo os melhores programadores, sob a pressão de um prazo, podem escrever código funcional que não é facilmente legível sem comentários. Se você estiver escrevendo para si mesmo, ou para um pequeno grupo com o qual possa se comunicar verbalmente, o formato horizontal é ideal. Caso contrário, considere o formato vertical.

## Escolher nomes: a arte

> Além de uma inclinação matemática, um domínio excepcionalmente bom da própria língua nativa é o bem mais vital de um programador competente (Prof. Edsger W. Dijkstra [3]).

Falamos sobre a importância de usar nomes para simbolizar ideias e objetos na aplicação. A escolha de nomes acaba sendo uma parte importante do processo de projeto.

Os recém-chegados tendem a negligenciar a importância dos nomes. “Afinal”, pensam eles, “o computador não se importa com os nomes que eu escolho.”

Mas bons nomes são essenciais para a legibilidade. Além disso, o exercício mental de convocar uma descrição de uma só palavra exerce um efeito sinérgico sobre as suas percepções do que a entidade deve ou não deve fazer.

Aqui estão algumas regras para escolher bons nomes:

> **Dica 5.15** — Escolha nomes de acordo com o “o quê”, não com o “como”.

Uma definição deve esconder as complexidades da implementação das outras definições que a invocam. O nome, também, deve esconder os detalhes do procedimento e, em vez disso, descrever a aparência externa ou o efeito líquido.

Por exemplo, a palavra Forth `ALLOT` simplesmente incrementa o ponteiro do dicionário (chamado de `DP` ou `H` na maioria dos sistemas). Mas o nome `ALLOT` é melhor do que `DP+!`, porque o usuário está pensando em reservar espaço, não em incrementar um ponteiro. [No MCS-FORTH, o ponteiro do dicionário é a variável `HERE`.]

O Padrão de 83 adotou o nome `CMOVE>` em vez do nome anterior para a mesma função, `<CMOVE`. A operação torna possível copiar uma região de memória para a frente, para dentro de memória sobreposta. Ela realiza isso começando pelo último byte e trabalhando para trás. No novo nome, o “para a frente” do “o quê” supera o “para trás” do “como”.

> **Dica 5.16** — Encontre a palavra mais expressiva.

> Um agente poderoso é a palavra certa. Sempre que deparamos com uma daquelas palavras intensamente certas num livro ou jornal, o efeito resultante é físico, além de espiritual, e eletricamente imediato (Mark Twain).
>
> A diferença entre a palavra certa e a palavra quase certa é como a diferença entre o relâmpago e o vaga-lume (Mark Twain).
>
> Adeque a ação à palavra, a palavra à ação (Shakespeare, *Hamlet*, Ato III).

Henry Laxen, consultor e autor de Forth, sugere que a ferramenta de desenvolvimento Forth mais importante é um bom dicionário de sinônimos [4].

Às vezes você pensará numa palavra adequada para uma definição, mas ela não parecerá bem certa. Pode ser meses depois que você perceba que ficou aquém do alvo. No exemplo dos numerais romanos no Capítulo Quatro, há uma palavra que trata o caso de exceção: números que são um a menos do que o valor do símbolo seguinte. A minha primeira escolha foi `4-OR-9`. Isso é desajeitado, mas foi muito depois que pensei em `ALMOST` (quase).

A maioria dos sistemas fig-Forth inclui a palavra `VLIST`, que lista os nomes de todas as palavras no vocabulário atual. Depois de muitos anos, alguém percebeu que um nome mais agradável é `WORDS`. Não só `WORDS` soa mais agradável por si só, como também funciona bem com nomes de vocabulários. Por exemplo:

```forth
editor words
```

ou

```forth
assembler words
```

Por outro lado, Moore observa que nomes inadequados podem se tornar uma técnica simples de criptografia. Se você precisar fornecer segurança quando for forçado a distribuir o fonte, pode tornar o seu código muito ilegível escolhendo deliberadamente nomes enganosos. É claro que a manutenção se torna impossível.

> **Dica 5.17** — Escolha nomes que funcionem em frases.

Diante de uma definição que você não sabe como chamar, pense em como a palavra será usada em contexto. Por exemplo:

```forth
shutter open
```

`OPEN` é o nome apropriado para uma palavra que ajusta um bit num endereço de E/S identificado com o nome `SHUTTER`.

```forth
3 button does ignition
```

`DOES` é uma boa escolha para uma palavra que vetora o endereço da função `IGNITION` para uma tabela de funções, de modo que `IGNITION` seja executada quando o Botão 3 for pressionado.

```forth
say hello
```

`SAY` é a escolha perfeita para vetorar `HELLO` para uma variável de execução. (Quando escrevi esse exemplo pela primeira vez para *Starting Forth*, eu a chamei de `VERSION`. Moore revisou o manuscrito e sugeriu `SAY`, que é claramente muito melhor.)

```forth
i'm harry
```

A palavra `I'M` parece mais natural do que `LOGON HARRY`, `LOGIN HARRY` ou `SESSION HARRY`, como frequentemente se vê.

A escolha de `I'M` é outra invenção de Moore, que diz:

> Eu detesto a palavra `LOGON`. Não existe tal palavra em inglês. Eu estava procurando uma palavra que dissesse “I'm...” (Eu sou...). Foi natural. Simplesmente tropecei nela. Embora seja desajeitada com aquele apóstrofo, ela tem aquela sensação de justeza.
>
> Todas essas palavrinhas são a maneira mais agradável de obter a reação “Aha!”. Se você pensar na palavra certa, ela é obviamente a palavra certa.
>
> Se você tiver um amplo vocabulário de recordação, estará em melhor posição para chegar à palavra certa.

Outra das palavras favoritas de Moore é `TH`, que ele usa como palavra de indexação de arranjo. Por exemplo, a frase

```forth
5 th
```

devolve o endereço do “quinto” elemento do arranjo.

> **Dica 5.18** — Escreva os nomes por extenso.

Uma vez vi algum código Forth publicado numa revista em que o autor parecia obstinado em expurgar todas as vogais dos seus nomes, inventando aberrações como `DSPL-BFR` para “display buffer” (buffer de exibição). Outros escritores parecem pensar que três caracteres magicamente dizem tudo, cunhando `LEN` para “length” (comprimento). Tais práticas refletem um pensamento de uma era passada.

As palavras Forth devem ser escritas por extenso. Sinta orgulho de digitar cada letra de `INITIALIZE`, `TERMINAL` ou `BUFFER`. Essas são as palavras que você quer dizer.

O pior problema de abreviar uma palavra é que você esquece exatamente como a abreviou. Era `DSPL` ou `DSPLY`?

Outro problema é que as abreviaturas prejudicam a legibilidade. Qualquer linguagem de programação já é difícil o bastante de ler sem agravar a dificuldade.

Ainda assim, há exceções. Aqui estão algumas:

1. Palavras que você usa com extrema frequência no código. O Forth emprega um punhado de comandos que são usados repetidamente, mas têm pouco ou nenhum significado intrínseco:

   ```forth
   :    ;      @   !   .     ,
   ```

   Mas há tão poucas delas, e elas são usadas tão frequentemente, que se tornam velhas amigas. Eu nunca gostaria de digitar, regularmente,

   ```forth
   DEFINE   END-DEFINITION           FETCH     STORE
        PRINT   COMPILE#
   ```

   (Curiosamente, a maioria desses símbolos não tem contrapartidas em inglês. Usamos a frase “colon definition” (definição de dois-pontos) porque não há outro termo; dizemos “comma a number into the dictionary” (virgular um número para dentro do dicionário) porque não é exatamente compilar, e não há outro termo.)

2. Palavras que um operador de terminal possa usar frequentemente para controlar uma operação. Essas palavras devem ser escritas como letras únicas, como são os comandos do editor de linhas.

3. Palavras nas quais o uso familiar implique que sejam abreviadas. Os mnemônicos do assembler Forth são tipicamente modelados a partir dos mnemônicos sugeridos pelo fabricante, que são abreviaturas (como `JMP` e `MOV`). [No MC-1000, os mnemônicos seriam os do Z80.]

Os seus nomes devem ser pronunciáveis; caso contrário, você pode se arrepender quando tentar discutir o programa com outras pessoas. Se o nome for simbólico, invente uma pronúncia (por exemplo, `>R` é chamado de “to-r”; `R>` é chamado de “r-from”).

> **Dica 5.19** — Favoreça palavras curtas.

Dada a escolha entre uma palavra de três sílabas e uma palavra de uma sílaba que significa a mesma coisa, escolha a mais curta. `BRIGHT` é um nome melhor do que `INTENSE`. `ENABLE` é um nome melhor do que `ACTIVATE`; `GO`, `RUN` ou `ON` podem ser ainda melhores.

Nomes mais curtos são mais fáceis de digitar. Eles economizam espaço na tela de fonte. O mais importante: eles tornam o seu código nítido e limpo.

> **Dica 5.20** — Nomes hifenizados podem ser sinal de má fatoração.

Moore:

> Há estilos de programação divergentes na comunidade Forth. Um usa palavras hifenizadas que expressam em inglês o que a palavra está fazendo. Você encadeia essas grandes palavras longas e obtém algo bastante legível. Mas eu imediatamente suspeito que o programador não pensou nas palavras com cuidado suficiente, que o hífen deveria ser quebrado e as palavras definidas separadamente. Isso nem sempre é possível, nem sempre é vantajoso. Mas eu suspeito que uma palavra hifenizada misture dois conceitos.

Compare as duas estratégias seguintes para dizer a mesma coisa:

```forth
enable-left-motor               left motor on
enable-right-motor              right motor on
disable-left-motor              left motor off
disable-right-motor             right motor off
enable-left-solenoid            left solenoid on
enable-right-solenoid           right solenoid on
disable-left-solenoid           left solenoid off
disable-right-solenoid          right solenoid off
```

A sintaxe à esquerda requer oito entradas no dicionário; a sintaxe à direita requer apenas seis — e algumas das palavras provavelmente serão reutilizadas em outras partes da aplicação. Se você tivesse também um motor e um solenoide do MEIO (*MIDDLE*), precisaria de apenas sete palavras para descrever dezesseis combinações.

> **Dica 5.21** — Não embuta números nos nomes.

Cuidado com uma série de nomes começando ou terminando com números, como `1CHANNEL`, `2CHANNEL`, `3CHANNEL` etc.

Esse embutimento de nomes e números pode ser uma indicação de má fatoração. O crime é semelhante à hifenização, exceto que o que deveria ser fatorado para fora é um número, não uma palavra. Uma fatoração melhor do acima seria

```forth
1 channel
2 channel
3 channel
```

Nesse caso, as três palavras foram reduzidas a uma.

Frequentemente, o embutimento de nomes e números indica nomeação imprecisa. No caso acima, nomes mais descritivos poderiam indicar a finalidade dos canais, como em

```forth
voice , telemetry , guitar
```

Ampliaremos essas ideias no próximo capítulo, sobre “Fatoração”.

## Padrões de nomeação: a ciência

> **Dica 5.22** — Aprenda e adote as convenções de nomeação do Forth.

Na busca por nomes curtos, mas significativos, os programadores Forth adotaram certas convenções de nomeação. O Apêndice E inclui uma lista das convenções mais úteis desenvolvidas ao longo dos anos.

Um exemplo do poder das convenções de nomeação é o uso do “ponto” para significar “imprimir” ou “exibir”. O próprio Forth usa

```forth
.     d.    u.r
```

para exibir vários tipos de números em vários formatos. A convenção se estende também às palavras da aplicação. Se você tiver uma variável chamada `DATE` e quiser uma palavra que exiba a data, use o nome

```forth
.date
```

Uma cautela: o uso excessivo de prefixos e sufixos torna as palavras mais feias e, em última análise, menos legíveis. Não tente descrever tudo o que uma palavra faz apenas pelo seu nome. Afinal, um nome é um símbolo, não uma taquigrafia para código. Qual é mais legível e soa mais natural?:

```forth
Oedipus complex
```

(que não traz nenhum significado intrínseco), ou

```forth
subconscious-attachment-to-parent-of-opposite-sex complex
```

Provavelmente o primeiro, embora ele suponha que você conheça a peça.

> **Dica 5.23** — Use prefixos e sufixos para diferenciar entre palavras semelhantes, em vez de enfiar detalhes de significado no próprio nome.

Por exemplo, a frase

```forth
... done IF close THEN ...
```

é tão legível quanto

```forth
... done? IF close THEN ...
```

e mais limpa também. Ela é, portanto, preferível, a menos que precisemos de uma palavra adicional chamada `DONE` (como uma flag, por exemplo).

Uma dica final sobre nomeação:

> **Dica 5.24** — Comece todos os números hexadecimais com “0” (zero), para evitar possíveis colisões com nomes.

Por exemplo, escreva `0ADD`, não `ADD`.

A propósito, não espere que o seu sistema Forth necessariamente se conforme às convenções acima. As convenções destinam-se a ser usadas em novas aplicações.

O Forth foi criado e refinado ao longo de muitos anos por pessoas que o usavam como um meio para um fim. Naquela época, não era razoável nem possível impor padrões de nomeação a uma ferramenta que ainda estava crescendo e evoluindo.

Se o Forth tivesse sido projetado por um comitê, não o amaríamos tanto.

## Mais dicas para legibilidade

Aqui estão algumas sugestões finais para tornar o seu código mais legível. (As definições aparecem no Apêndice C.)

Uma constante que se paga na maioria das aplicações é `BL` (o valor ASCII para “espaço em branco”).

A palavra `[CHAR]` é usada principalmente dentro de definições de dois-pontos para libertá-lo de ter de conhecer o valor literal de um caractere. Por exemplo, em vez de escrever:

```forth
: (      41 word   drop ;    immediate
```

onde 41 é a representação ASCII do parêntese direito, você pode escrever

```forth
: (      [char] ) word      drop ;   immediate
```

Um par de palavras que pode tornar o trato com booleanos mais legível são `TRUE` e `FALSE`. Com esses acréscimos, você pode escrever frases como

```forth
true 'stamp? !
```

para ajustar uma flag, ou

```forth
false 'stamp? !
```

para limpá-la.

(Uma vez usei `T` e `F`, mas as palavras são necessárias tão raramente que agora sigo a injunção contra abreviaturas.)

Como parte da sua aplicação (não necessariamente parte do seu sistema Forth), você pode levar essa ideia um passo adiante e definir:

```forth
: on     ( a) true swap ! ;
: off     ( a) false swap ! ;
```

Essas palavras permitem que você escreva:

```forth
'stamp? on
```

ou

```forth
'stamp? off
```

Outros nomes para essas definições incluem `SET` e `RESET`, embora `SET` e `RESET` mais comumente usem máscaras de bits para manipular bits individuais.

Uma palavra frequentemente usada é `WITHIN`, que determina se um dado valor está dentro de dois outros valores. A sintaxe é:

```forth
n   lo hi within
```

onde “n” é o valor a ser testado e “lo” e “hi” representam o intervalo. `WITHIN` devolve verdadeiro se “n” for maior ou igual a “lo” e menor do que “hi”. Esse uso do limite superior não inclusivo é paralelo à sintaxe dos laços `DO LOOP`.

Moore recomenda a palavra `UNDER+`. Ela é útil para somar um valor ao número logo abaixo do item do topo da pilha, em vez de ao item do topo da pilha. Ela poderia ser implementada em alto nível como:

```forth
: under+    ( a b c -- a+c b )       rot +   swap ;
```

## Resumo

A manutenibilidade requer legibilidade. Neste capítulo, enumeramos várias maneiras de tornar uma listagem de fonte mais legível. Supusemos uma política de tornar o nosso código o mais autodocumentado possível. As técnicas incluem organização da listagem, espaçamento e indentação, comentário, escolhas de nomes e palavras especiais que realçam a clareza.

Mencionamos apenas brevemente a documentação auxiliar, que inclui toda a documentação além da própria listagem. Não discutiremos mais a documentação auxiliar neste volume, mas ela continua sendo uma parte integral do processo de desenvolvimento de software.

## Referências

[1] Gregory Stevenson, “Documentation Priorities”, *1981 FORML Conference Proceedings*, p. 401.

[2] Joanne Lee, “Quality Assurance in a Forth Environment”, (Apêndice A), *1981 FORML Proceedings*, p. 363.

[3] Edsger W. Dijkstra, *Selected Writings on Computing: A Personal Perspective*, New York, Springer Verlag, Inc., 1982.

[4] Henry Laxen, “Choosing Names”, *Forth Dimensions*, vol. 4, no. 4, Forth Interest Group.

# Seis — Fatoração

Neste capítulo, continuaremos o nosso estudo da fase de implementação, desta vez concentrando-nos na fatoração.

Decomposição e fatoração são lascas do mesmo bloco. Ambas envolvem dividir e organizar. A decomposição ocorre durante o projeto preliminar; a fatoração ocorre durante o projeto detalhado e a implementação.

Como toda definição de dois-pontos reflete decisões de fatoração, uma compreensão da boa técnica de fatoração é talvez a habilidade mais importante para um programador Forth.

O que é fatoração? Fatorar significa organizar o código em fragmentos úteis. Para tornar um fragmento útil, você muitas vezes deve separar as partes reutilizáveis das partes não reutilizáveis. As partes reutilizáveis tornam-se novas definições. As partes não reutilizáveis tornam-se argumentos ou parâmetros das definições.

Fazer essa separação é geralmente chamado de “fatorar para fora” (*factoring out*). A primeira parte deste capítulo discutirá várias técnicas de “fatorar para fora”.

Decidir quanto deve entrar, ou ficar fora, de uma definição é outro aspecto da fatoração. A segunda seção delineará os critérios para uma fatoração útil.

## Técnicas de fatoração

> Se um módulo parecer quase, mas não exatamente, útil a partir de um segundo lugar no sistema, tente identificar e isolar a subfunção útil. O restante do módulo poderia ser incorporado ao seu chamador original (de “Structured Design” [1]).

A “subfunção útil”, é claro, torna-se a definição recém-fatorada. E quanto à parte que “não é exatamente útil”? Isso depende do que ela é.

### Fatorar dados para fora

A coisa mais simples de fatorar para fora são dados, graças à pilha de dados do Forth. Por exemplo, para calcular dois terços de 1.000, escrevemos

```forth
1000 2 3 */
```

Para definir uma palavra que calcule dois terços de qualquer número, fatoramos o argumento para fora da definição:

```forth
: two-thirds       ( n1 -- n2)      2 3 */ ;
```

Quando o dado vem no meio da frase útil, temos de usar manipulação de pilha. Por exemplo, para centrar um trecho de texto de dez caracteres de comprimento numa tela de 80 colunas, escreveríamos:

```forth
80   10 -      2/ spaces
```

Mas o texto nem sempre tem 10 caracteres de comprimento. Para tornar a frase útil para qualquer cadeia, você fatoraria o comprimento para fora, escrevendo:

```forth
: center ( length -- ) 80           swap -     2/ spaces ;
```

[Na tela de texto de 32×16 do MC-1000, o 80 viraria 32.]

A pilha de dados também pode ser usada para passar endereços. Portanto, o que é fatorado para fora pode ser um ponteiro para os dados, em vez dos próprios dados. Os dados podem ser números ou até cadeias, e ainda assim ser fatorados para fora pelo uso da pilha.

Às vezes a diferença parece ser uma função, mas você pode fatorá-la para fora simplesmente como um número na pilha. Por exemplo:

```forth
Segment 1: willy nilly        puddin' pie and
Segment 2: willy nilly        8 *    puddin' pie and
```

Como você pode fatorar para fora a operação “8 *”? Incluindo “*” na fatoração e passando-lhe um um ou um oito:

```forth
: new    ( n -- )      willy nilly      *    puddin' pie and ;

Segment 1: 1 new
Segment 2: 8 new
```

(É claro que, se `WILLY NILLY` alterar a pilha, você precisará acrescentar operadores apropriados de manipulação de pilha.)

Se a operação envolver adição, você pode anulá-la passando um zero.

> **Dica 6.1** — Para simplificar, tente expressar a diferença entre fragmentos semelhantes como uma diferença numérica (valores ou endereços), em vez de como uma diferença procedural.

### Fatorar funções para fora

Por outro lado, a diferença às vezes é uma função. Veja:

```forth
Segment 1:   bletch-a bletch-b  bletch-c
                     bletch-d bletch-e bletch-f
Segment 2:   bletch-a bletch-b perversity
                     bletch-d bletch-e bletch-f
```

Abordagem errada:

```forth
: bletches ( t=do-bletch-c | f=do-perversity -- )
   bletch-a bletch-b if bletch-c     else perversity
      then bletch-d bletch-e bletch-f ;

Segment 1:   true bletches
Segment 2:   false bletches
```

Uma abordagem melhor:

```forth
: bletch-ab    bletch-a bletch-b ;
: bletch-def    bletch-d bletch-e bletch-f ;

Segment 1:   bletch-ab bletch-c bletch-def
Segment 2:   bletch-ab perversity bletch-def
```

> **Dica 6.2** — Não passe flags de controle para baixo.

Por que não? Primeiro, você está pedindo à sua aplicação em execução que tome uma decisão inútil — uma cuja resposta você já conhecia ao programar —, reduzindo assim a eficiência. Segundo, a terminologia não combina com o modelo conceitual. O que são `TRUE BLETCHES` em oposição a `FALSE BLETCHES`?

### Fatorar código para fora de dentro de estruturas de controle

Esteja atento a repetições de qualquer um dos lados de um comando `IF ELSE THEN`. Por exemplo:

```forth
... ( c) dup bl 127 within
       IF emit ELSE
       drop [char] . emit THEN ...
```

Esse fragmento normalmente emite um caractere ASCII, mas, se o caractere for um código de controle, ele emite um ponto. De qualquer maneira, um `EMIT` é executado. Fatore `EMIT` para fora da estrutura condicional, assim:

```forth
... ( c) dup bl 127 within NOT
   IF drop [char] . THEN emit                 ...
```

A situação mais bagunçada ocorre quando a diferença entre duas definições é uma função dentro de uma estrutura que torna impossível fatorar os meios-fragmentos para fora. Nesse caso, use argumentos de pilha, variáveis ou até vetoração. Veremos como a vetoração pode ser usada numa seção do Capítulo Sete chamada “Usando `DOER`/`MAKE`”.

Aqui está um lembrete sobre fatorar código para fora de um `DO LOOP`:

> **Dica 6.3** — Ao fatorar o conteúdo de um `DO LOOP` para fora, para uma nova definição, retrabalhe o código de modo que `I` (o índice) não seja referenciado dentro da nova definição, mas sim passado como argumento de pilha para ela.

### Fatorar as próprias estruturas de controle para fora

Aqui estão duas definições cuja diferença está dentro de uma construção `IF THEN`:

```forth
: active       A B or    C and    IF    tumble juggle jump THEN ;
: lazy         A B or    C and    IF     sit eat sleep     THEN ;
```

A condição e a estrutura de controle permanecem as mesmas; só o evento muda. Como você não pode fatorar o `IF` para uma palavra e o `THEN` para outra, a coisa mais simples é fatorar a condição:

```forth
: conditions? ( -- ?) A B or C and ;
: active    conditions? IF tumble juggle jump THEN ;
: lazy      conditions? IF    sit eat sleep THEN ;
```

Dependendo do número de repetições da mesma condição e estrutura de controle, você pode até querer fatorar ambas para fora. Veja isto:

```forth
: conditionally   A B or C and 0= IF r> drop                  THEN ;
: active   conditionally  tumble juggle jump ;
: lazy   conditionally sit eat sleep ;
```

A palavra `CONDITIONALLY` pode — dependendo da condição — alterar o fluxo de controle de modo que as palavras restantes em cada definição sejam puladas. Essa abordagem também tem certas desvantagens. Discutiremos essa técnica — prós e contras — no Capítulo Oito.

Exemplos mais benignos de fatorar estruturas de controle para fora incluem comandos *case*, que eliminam `IF ELSE THEN`s aninhados, e laços de saída múltipla (a construção `BEGIN WHILE WHILE WHILE ... REPEAT`). Também discutiremos esses tópicos no Capítulo Oito.

### Fatorar nomes para fora

É bom até fatorar nomes para fora, quando os nomes parecem quase, mas não exatamente, os mesmos. Examine o seguinte exemplo terrível de código, que se destina a inicializar três variáveis associadas a cada um de oito canais:

```forth
Variable 0sts        Variable 1sts           Variable 2sts
Variable 3sts        Variable 4sts           Variable 5sts
Variable 6sts        Variable 7sts           Variable 0tnr
Variable 1tnr        Variable 2tnr           Variable 3tnr
Variable 4tnr        Variable 5tnr           Variable 6tnr
Variable 7tnr        Variable 0ups           Variable 1ups
Variable 2ups        Variable 3ups           Variable 4ups
Variable 5ups        Variable 6ups           Variable 7ups

: init-ch0   0 0sts !    1000 0tnr !    -1 0ups ! ;
: init-ch1   0 1sts !    1000 1tnr !    -1 1ups ! ;
: init-ch2   0 2sts !    1000 2tnr !    -1 2ups ! ;
: init-ch3   0 3sts !    1000 3tnr !    -1 3ups ! ;
: init-ch4   0 4sts !    1000 4tnr !    -1 4ups ! ;
: init-ch5   0 5sts !    1000 5tnr !    -1 5ups ! ;
: init-ch6   0 6sts !    1000 6tnr !    -1 6ups ! ;
: init-ch7   0 7sts !    1000 7tnr !    -1 7ups ! ;

: init-all-chs   init-ch0 init-ch1 init-ch2            init-ch3
   init-ch4 init-ch5 init-ch6 init-ch7 ;
```

Primeiro há uma semelhança entre os nomes das variáveis; depois há uma semelhança no código usado em todas as palavras `INIT-CH`.

Aqui está uma versão melhorada. Os nomes de variáveis semelhantes foram fatorados em três estruturas de dados, e a longa recitação de palavras `INIT-CH` foi fatorada num `DO LOOP`:

```forth
: Array ( #cells -- ) Create 2* allot
   DOES> ( i -- 'cell) swap 2* + ;
8 Array status ( channel# -- adr)
8 Array tenor   (       "       )
8 Array upshot (        "       )
: stable   8 0 DO 0 i status ! 1000 i tenor !
   -1 i upshot ! LOOP ;
```

Isso é todo o código de que precisamos.

Mesmo nos casos mais inocentes, uma pequena estrutura de dados pode eliminar nomes extras. Por convenção, o Forth trata texto em “cadeias contadas” (isto é, com a contagem no primeiro byte). Qualquer palavra que devolva o “endereço de uma cadeia” na verdade devolve esse endereço inicial, onde está a contagem. Não só o uso dessa estrutura de dados de dois elementos elimina a necessidade de nomes separados para cadeia e contagem, como também torna mais fácil mover uma cadeia na memória, porque você pode copiar a cadeia e a contagem com um único `CMOVE`.

Quando você começar a encontrar o mesmo desajeitamento aqui e ali, pode combinar as coisas e fazer o desajeitamento desaparecer.

### Fatorar funções para fora, para palavras definidoras

> **Dica 6.4** — Se uma série de definições contiver funções idênticas, com variação apenas nos dados, use uma palavra definidora.

Examine a estrutura deste código (sem se preocupar com a sua finalidade — você verá o mesmo exemplo mais adiante):

```forth
: hue ( color -- color' )
   'light? @ or 0 'light? ! ;
: black   0 hue ;
: blue   1 hue ;
: green   2 hue ;
: cyan   3 hue ;
: red   4 hue ;
: magenta   5 hue ;
: brown   6 hue ;
: gray   7 hue ;
```

A abordagem acima é tecnicamente correta, mas menos eficiente em memória do que a abordagem seguinte, usando palavras definidoras:

```forth
: Hue   ( color -- ) Create ,
   DOES> ( -- color ) @ 'light? @                  or   0 'light? ! ;
0 Hue black         1 Hue blue                         2 Hue green
3 Hue cyan          4 Hue red                          5 Hue magenta
6 Hue brown         7 Hue gray
```

(As palavras definidoras são explicadas em *Starting Forth*, Capítulo Onze.)

Ao usar uma palavra definidora, economizamos memória, porque cada definição de dois-pontos compilada precisa do endereço de `EXIT` para concluir a definição. (Ao definir oito palavras, o uso de uma palavra definidora economiza 14 bytes num Forth de 16 bits.) Além disso, numa definição de dois-pontos, cada referência a um literal numérico requer a compilação de `LIT` (ou literal), mais 2 bytes por definição. (Se 1 e 2 forem constantes predefinidas, isso custa outros 10 bytes — 24 no total.)

Em termos de legibilidade, a palavra definidora torna absolutamente claro que todas as cores que ela define pertencem à mesma família de palavras.

A maior força das palavras definidoras, no entanto, surge quando uma série de definições compartilha o mesmo comportamento em tempo de compilação. Esse tópico é o assunto de uma seção posterior, “Fatoração em tempo de compilação”.

## Critérios de fatoração

Munidos de uma compreensão das técnicas de fatoração, discutamos agora vários dos critérios para fatorar definições Forth. Eles incluem:

1. Limitar o tamanho das definições
2. Limitar a repetição de código
3. Nomeabilidade
4. Ocultação de informação
5. Simplificar a interface de comandos

> **Dica 6.5** — Mantenha as definições curtas.

Perguntamos a Moore: “Quão longa deve ser uma definição Forth?”

> Uma palavra deve ter uma linha de comprimento. Esse é o alvo.
>
> Quando você tem um monte de palavras que são todas úteis por direito próprio — talvez na depuração ou na exploração, mas inevitavelmente há uma razão para a existência delas —, você sente que extraiu a essência do problema e que essas palavras a expressaram.
>
> Palavras curtas dão uma boa sensação.

Um exame informal de uma das aplicações de Moore mostra que ele tem em média sete referências, incluindo tanto palavras quanto números, por definição. Essas são definições notavelmente curtas. (Na verdade, o código dele era dividido cerca de 50–50 entre definições de uma linha e de duas linhas.)

Testes psicológicos mostraram que a mente humana só consegue concentrar a sua atenção consciente em sete coisas, mais ou menos duas, de cada vez [2]. No entanto, o tempo todo, dia e noite, os vastos recursos da mente estão subconscientemente armazenando imensas quantidades de dados, fazendo conexões e associações e resolvendo problemas.

Mesmo que a nossa mente subconsciente conheça cada parte de uma aplicação por dentro e por fora, a nossa mente consciente, de visão estreita, só consegue correlacionar sete elementos dela de cada vez. Além disso, a nossa compreensão vacila. Definições curtas combinam com as nossas capacidades mentais.

Algo que tenta muitos programadores Forth a escrever definições longas demais é o conhecimento de que os cabeçalhos ocupam espaço no dicionário. Quanto mais grosseira a fatoração, menos nomes, e menos memória será desperdiçada.

É verdade que mais memória será usada, mas é difícil dizer que qualquer coisa que ajude você a testar, depurar e interagir com o seu código seja um “desperdício”. Se a sua aplicação for grande, tente usar uma largura padrão de três, com a capacidade de mudar para um nome de comprimento inteiro para evitar uma colisão específica. (“Largura” refere-se a um limite no número de caracteres armazenados no campo de nome de cada cabeçalho do dicionário.)

Se a aplicação ainda for grande demais, mude para um Forth com múltiplos dicionários numa máquina com memória estendida, ou, melhor ainda, um Forth de 32 bits numa máquina com endereçamento de 32 bits.

Um medo relacionado é que a superfatoração diminua o desempenho devido à sobrecarga do interpretador interno do Forth. Novamente, é verdade que há alguma penalidade para cada nível de aninhamento. Mas, ordinariamente, a penalidade por aninhamento extra devido à fatoração adequada não será perceptível. Se as suas temporizações forem tão apertadas assim, a solução real é traduzir algo para assembler. [No MCS-FORTH, isso seria assembly Z80.]

> **Dica 6.6** — Fatore no ponto em que você se sentir inseguro quanto ao seu código (onde a complexidade se aproxima do limite consciente).

Não deixe o seu ego assumir o controle com uma atitude de “Eu consigo vencer isso!”. O código Forth nunca deve parecer desconfortavelmente complexo. Fatore!

Moore:

> Sentir que você pode ter introduzido um bug é uma razão para fatorar. Toda vez que você vir um `DO LOOP` duplamente aninhado, isso é sinal de que algo está errado, porque será difícil depurar. Quase sempre pegue o `DO LOOP` interno e faça dele uma palavra.
>
> E, tendo fatorado uma palavra para fora para teste, não há razão para colocá-la de volta. Você a achou útil em primeiro lugar. Não há garantia de que você não precisará dela de novo.

Aqui está outra faceta do mesmo princípio:

> **Dica 6.7** — Fatore no ponto em que um comentário parecer necessário.

Particularmente se você sentir necessidade de se lembrar do que está na pilha, esse pode ser um bom momento para “fazer uma quebra”.

Suponha que você tenha

```forth
... balance dup xxx xxx xxx xxx xxx xxx xxx xxx xxx
     xxx xxx xxx xxx xxx xxx  ( balance) show ...
```

que começa calculando o saldo e termina exibindo-o. Nesse meio-tempo, várias linhas de código usam o saldo para fins próprios. Como é difícil ver que o saldo ainda está na pilha quando `SHOW` executa, o programador interpôs um retrato da pilha.

Essa solução geralmente é sinal de má fatoração. Melhor escrever:

```forth
: revise ( balance -- ) xxx xxx xxx xxx xxx xxx xxx
   xxx xxx xxx xxx xxx xxx xxx ;
... balance dup revise show ...
```

Nenhum retrato narrativo da pilha é necessário. Além disso, o programador agora tem um subconjunto reutilizável e testável da definição.

> **Dica 6.8** — Limite a repetição de código.

A segunda razão para fatorar, eliminar fragmentos repetidos de código, é ainda mais importante do que reduzir o tamanho das definições.

Moore:

> Quando uma palavra é apenas um pedaço de algo, ela é útil para clareza ou depuração,
# Fatoração (continuação)

mas nem de longe tão boa quanto uma palavra usada várias vezes. Sempre que uma palavra é usada uma única vez, você deve questionar o seu valor.

Muitas vezes, quando um programa ficou grande demais, volto a percorrê-lo procurando frases que me saltem aos olhos como candidatas à fatoração. O computador não pode fazer isso; há variáveis demais.

Ao rever o seu trabalho, você frequentemente encontra frases idênticas ou trechos curtos duplicados várias vezes. Ao escrever um editor, encontrei esta frase repetida várias vezes:

```
frame    cursor @ +
```

Como ela aparecia várias vezes, fatorei-a numa palavra nova chamada `AT`.

Cabe a você reconhecer fragmentos codificados de maneira diferente, mas funcionalmente equivalentes, como:

```
frame    cursor @ 1-      +
```

O `1-` faz essa frase parecer diferente daquela definida como `AT`. Mas, na verdade, ela pode ser escrita:

```
at 1-
```

Por outro lado:

> **Dica 6.9** — Ao fatorar código duplicado, certifique-se de que o código fatorado serve a um único propósito.

Não se agarre cegamente a duplicações que podem não ser úteis. Por exemplo, em vários lugares de uma aplicação eu usava esta frase:

```
blk @ block      >in @ +     c@
```

Transformei-a numa palavra nova e chamei-a de `LETTER`, pois ela devolvia a letra para a qual o interpretador estava apontando. [No MCS-FORTH, o equivalente seria isolar o cálculo do endereço na fonte/buffer em uso, sem presumir os blocos clássicos `BLK`/`BLOCK`.]

Numa revisão posterior, inesperadamente precisei escrever:

```
blk @ block      >in @ +     c!
```

Eu poderia ter usado a `LETTER` existente, não fosse o `C@` no final dela. Em vez de duplicar o grosso da frase na seção nova, escolhi refatorar `LETTER` com uma resolução mais fina, tirando o `C@`. O uso passou a ser `LETTER C@` ou `LETTER C!`. Essa mudança me obrigou a procurar na listagem e trocar todas as ocorrências de `LETTER` por `LETTER C@`. Mas eu deveria ter feito isso desde o início, separando o cálculo do endereço da letra da operação a ser executada sobre esse endereço.

Semelhante à nossa recomendação contra a repetição de código:

> **Dica 6.10** — Procure a repetição de padrões.

Se você se pega voltando no programa para copiar o padrão de palavras usadas anteriormente, então talvez tenha misturado uma ideia geral com uma aplicação específica. A parte do padrão que você está copiando talvez possa ser fatorada como uma definição independente, utilizável em todos os casos semelhantes.

> **Dica 6.11** — Certifique-se de que consegue dar nome ao que você fatora.

Moore:

> Se você tem um conceito ao qual não consegue atribuir um único nome — não um nome com hífen, mas um nome —, ele não é um conceito bem formado. A capacidade de atribuir um nome é uma parte necessária da decomposição. Certamente você ganha mais confiança na ideia.

Compare essa visão com os critérios para decompor um módulo defendidos pelo projeto estruturado no Capítulo Um. Segundo esse método, um módulo deve exibir "ligação funcional", o que pode ser verificado descrevendo sua função numa única frase, não composta. O "átomo" do Forth, um nome, é uma ordem de grandeza mais refinado.

> **Dica 6.12** — Fatore definições para esconder detalhes que podem mudar.

Já vimos o valor de esconder informações em capítulos anteriores, especialmente no que diz respeito ao projeto preliminar. Também é útil lembrar desse critério durante a fase de implementação.

Eis uma definição bem curta que faz pouco além de esconder informação:

```
: >body   ( acf -- apf )        cell+ ;
```

Essa definição permite converter um acf (endereço do campo de código) num apf (endereço do campo de parâmetros) sem depender da estrutura real de uma definição do dicionário. Se você usasse `2+` em vez da palavra `>BODY`, perderia a transportabilidade se um dia convertesse para um sistema Forth em que os cabeçalhos fossem separados dos corpos — ou em que o campo de código tivesse mais de uma célula. (Essa é uma de um conjunto de palavras sugeridas por Kim Harris, hoje parte do padrão ANS Forth [3].) [No MCS-FORTH, a célula tem 16 bits e o corpo segue o CFA; o cabeçalho — link, flags e nome — fica antes dele.]

Eis um grupo de definições que poderia ser usado ao escrever um editor:

```
: frame ( -- a ) scr @ block ;
: cursor ( -- a ) r# ;
: at ( -- a ) frame cursor @ + ;
```

Essas três definições podem formar a base de todos os cálculos de endereços necessários para mover texto de um lado para outro. O uso dessas três definições separa completamente os seus algoritmos de edição de qualquer dependência dos blocos do Forth.

Para que serve isso? Se, durante o desenvolvimento, você decidir criar um buffer de edição para proteger o usuário de cometer erros que destruam um bloco, basta redefinir duas dessas palavras, talvez assim:

```
Create frame 1024 allot
Variable cursor
```

O resto do seu código pode permanecer intacto.

> **Dica 6.13** — Fatore para fora das definições que exibem resultados as funções que elas executam.

Isso é, na verdade, uma questão de decomposição.

Eis um exemplo. A palavra definida abaixo, pronunciada "people-to-paths" [pessoas-para-caminhos], calcula quantos caminhos de comunicação existem entre um dado número de pessoas num grupo. (Isso é bom os gerentes de equipes de programadores saberem — o número de caminhos de comunicação aumenta drasticamente a cada nova pessoa acrescentada à equipe.)

```
: people>paths ( #people -- #paths )             dup 1-    *   2/ ;
```

Essa definição faz apenas o cálculo. Eis a "definição do usuário" que invoca `PEOPLE>PATHS` para executar o cálculo e depois exibe o resultado:

```
: people ( #people -- )
    ." = " people>paths .            ." PATHS " ;
```

Isso produz:

```
2 people = 1 PATHS
3 people = 3 PATHS
5 people = 10 PATHS
10 people = 45 PATHS
```

Mesmo que você ache que vai executar um determinado cálculo uma única vez, para exibi-lo de uma certa maneira, acredite em mim: você está enganado. Você terá de voltar depois e fatorar a parte do cálculo. Talvez precise exibir a informação numa coluna justificada à direita, ou talvez queira registrar os resultados num banco de dados — nunca se sabe. Mas você sempre terá de fatorá-la, então é melhor fazer direito da primeira vez. (As poucas vezes em que você talvez se safasse não valem o trabalho.)

A palavra `.` (ponto) é um exemplo clássico. O ponto é ótimo 99% do tempo, mas ocasionalmente faz demais. Eis o que ele faz, de fato (no Forth-83):

```
: .     ( n )    dup abs 0 <# #s      rot sign    #> type space ;
```

Mas suponha que você queira converter um número na pilha numa cadeia ASCII e guardá-la num buffer para imprimir depois. O ponto converte, mas também imprime. Ou suponha que você queira formatar cartas de baralho na forma `10C` (de "ten of clubs", dez de paus). Você não pode usar o ponto para exibir o 10, porque ele imprime um espaço no final.

Eis uma fatoração melhor, encontrada em alguns sistemas Forth:

```
: (.) ( n -- a #) dup abs 0 <# #s               rot sign    #> ;
: . ( n -- ) (.) type space ;
```

Encontramos outro exemplo de falha em fatorar a função de saída da função de cálculo no nosso próprio exemplo dos algarismos romanos, no Capítulo Quatro. Com a nossa solução, não podemos guardar um algarismo romano num buffer nem mesmo centralizá-lo num campo. (Uma abordagem melhor teria sido usar `HOLD` em vez de `EMIT`.)

Esconder informação também pode ser um motivo para *não* fatorar. Por exemplo, se você fatorar a frase

```
scr @ block
```

na definição

```
: frame    scr @ block ;
```

lembre-se de que está fazendo isso apenas porque talvez queira mudar a localização do quadro de edição. Não substitua cegamente todas as ocorrências da frase pela palavra nova `FRAME`, porque você pode mudar a definição de `FRAME` e certamente haverá momentos em que você realmente quer `SCR @ BLOCK`.

> **Dica 6.14** — Se um fragmento de código repetido provavelmente mudará em alguns casos, mas não em outros, fatore apenas as ocorrências que podem mudar. Se o fragmento provavelmente mudará de mais de uma maneira, fatore-o em mais de uma definição.

Saber quando esconder informação exige intuição e experiência. Tendo feito muitas mudanças de projeto na sua carreira, você aprenderá da maneira difícil quais coisas têm maior probabilidade de mudar no futuro.

Você nunca consegue prever tudo, porém. Seria inútil tentar, como veremos na seção que vem aí, chamada "A abordagem iterativa na implementação".

> **Dica 6.15** — Simplifique a interface de comandos reduzindo o número de comandos.

Pode parecer paradoxal, mas uma boa fatoração muitas vezes pode render menos nomes. No Capítulo Cinco, vimos como seis nomes simples (`LEFT`, `RIGHT`, `MOTOR`, `SOLENOID`, `ON` e `OFF`) podiam fazer o trabalho de oito nomes mal fatorados, com hífen.

Como outro exemplo, encontrei duas definições circulando num departamento no qual o Forth tinha sido introduzido recentemente. O propósito delas era puramente instrutivo: lembrar ao programador qual vocabulário era `CURRENT` e qual era `CONTEXT`:

```
: .context     context @     body>     >name    id.   ;
: .current     current @     body>     >name    id.   ;
```

Se você digitasse

```
.context
```

o sistema responderia

```
.context FORTH
```

(Elas funcionavam — pelo menos no sistema usado lá — recuando até o campo de nome da definição do vocabulário e exibindo-o.) [No MCS-FORTH, o núcleo trabalha com um dicionário encadeado único; não há vocabulários `CURRENT`/`CONTEXT` nesse sentido clássico.]

A repetição óbvia de código me saltou aos olhos como sinal de má fatoração. Teria sido possível consolidar o trecho repetido numa terceira definição:

```
: .vocabulary       ( pointer -- )      @   body>    >name   id. ;
```

encurtando as definições originais para:

```
: .context      context .vocabulary ;
: .current      current .vocabulary ;
```

Mas, nessa abordagem, a única diferença entre as duas definições era o ponteiro a ser exibido. Como parte de uma boa fatoração é fazer menos definições, e não mais, pareceu lógico ter uma única definição e deixar que ela recebesse como argumento ou a palavra `CONTEXT` ou a palavra `CURRENT`.

Aplicando os princípios de uma boa nomeação, sugeri:

```
: is   ( adr -- )      @   body>    >name    id. ;
```

permitindo a sintaxe

```
context is assembler ok
```

ou

```
current is Forth ok
```

A pista inicial foi a repetição de código, mas o resultado final veio da tentativa de simplificar a interface de comandos.

Eis outro exemplo. O IBM PC tem quatro modos só para exibir texto:

- 40 colunas, monocromático
- 40 colunas, colorido
- 80 colunas, monocromático
- 80 colunas, colorido

A palavra `MODE` está disponível no sistema Forth que eu uso. `MODE` recebe um argumento entre 0 e 3 e muda o modo de acordo. É claro que a frase `0 MODE` ou `1 MODE` não me ajuda a lembrar qual modo é qual. [No MC-1000, a tela de texto é de 32×16 e os modos de vídeo são selecionados pela porta `$80`; o exemplo vale pela ideia de interface, não pelos números.]

Como preciso alternar entre esses modos ao fazer apresentações, preciso ter um conjunto conveniente de palavras para efetuar a mudança. Essas palavras também devem ajustar uma variável que contém o número atual de colunas — 40 ou 80.

Eis a maneira mais direta de atender aos requisitos:

```
: 40-b&w        40 #columns !    0 mode ;
: 40-color      40 #columns !    1 mode ;
: 80-b&w        80 #columns !    2 mode ;
: 80-color      80 #columns !    3 mode ;
```

Fatorando para eliminar a repetição, chegamos a esta versão:

```
: col-mode!      ( #columns mode )     mode    #columns ! ;
: 40-b&w        40 0 col-mode! ;
: 40-color      40 1 col-mode! ;
: 80-b&w        80 2 col-mode! ;
: 80-color      80 3 col-mode! ;
```

Mas, ao tentar reduzir o número de comandos, e também ao seguir as recomendações contra nomes com prefixo numérico e com hífen, percebemos que podemos usar o número de colunas como argumento na pilha e calcular o modo:

```
: b&w      ( #cols -- )   dup #columns !    20 /   2-      mode ;
: color    ( #cols -- )   dup #columns !    20 /   2-   1+ mode ;
```

Isso nos dá esta sintaxe:

```
40 b&w
80 b&w
40 color
80 color
```

Reduzimos o número de comandos de quatro para dois.

Mais uma vez, porém, temos algum código duplicado. Se fatorarmos esse código, obtemos:

```
: col-mode! ( #columns chroma? -- )
   swap dup #columns ! 20 / 2- + mode ;
: b&w    ( #columns -- ) 0 col-mode! ;
: color ( #columns -- ) 1 col-mode! ;
```

Agora alcançamos uma sintaxe mais agradável e, ao mesmo tempo, reduzimos muito o tamanho do código objeto. Com apenas dois comandos, como neste exemplo, os benefícios podem ser marginais. Mas, com conjuntos maiores de comandos, os benefícios crescem geometricamente.

Nosso exemplo final é um conjunto de palavras para representar cores num sistema específico. Nomes como `BLUE` e `RED` são mais agradáveis do que números. Uma solução poderia ser definir:

```
 0 Constant black                         1 Constant blue
 2 Constant green                         3 Constant cyan
 4 Constant red                           5 Constant magenta
 6 Constant brown                         7 Constant gray
 8 Constant dark-gray                     9 Constant light-blue
10 Constant light-green                  11 Constant light-cyan
12 Constant light-red                    13 Constant light-magenta
14 Constant yellow                       15 Constant white
```

Essas cores podem ser usadas com palavras como `BACKGROUND`, `FOREGROUND` e `BORDER`:

```
white background       red foreground     blue border
```

Mas essa solução exige 16 nomes, e muitos deles têm hífen. Há uma maneira de simplificar isso?

Percebemos que as cores entre 8 e 15 são todas versões "mais claras" das cores entre 0 e 7. (No hardware, a única diferença entre esses dois conjuntos é o ajuste do "bit de intensidade".) Se fatorarmos a "claridade", podemos chegar a esta solução:

```
Variable ’light? ( intensity bit?)
: Hue ( color) create ,
   DOES> ( -- color ) @ ’LIGHT? @              or    0 ’LIGHT? ! ;
 0 Hue black         1 Hue blue                      2 Hue green
 3 Hue cyan          4 Hue red                       5 Hue magenta
 6 Hue brown         7 Hue gray
: light   8 ’light? ! ;
```

Com essa sintaxe, a palavra

```
blue
```

sozinha devolverá um "1" na pilha, mas a frase

```
light blue
```

devolverá um "9". (O adjetivo `LIGHT` ajusta uma flag que é usada pelos matizes e depois limpa.)

Se necessário para a legibilidade, ainda podemos querer definir:

```
8 Hue dark-gray
14 Hue yellow
```

Mais uma vez, por meio dessa abordagem alcançamos uma sintaxe mais agradável e um código objeto mais curto. [No MC-1000, as cores do modo texto e dos modos gráficos seguem o MC6847 e a porta `$80`; a técnica do adjetivo que ajusta uma flag continua aplicável.]

> **Dica 6.16** — Não fatore por fatorar. Use clichês.

A frase

```
over + swap
```

pode ser vista comumente em certas aplicações. (Ela converte um endereço e uma contagem num endereço final e num endereço inicial adequados para um `DO LOOP`.)

Outra frase vista comumente é

```
1+ swap
```

(Ela rearranja um primeiro número e um último número na ordem último-mais-um e primeiro número, exigida pelo `DO`.)

É um pouco tentador agarrar essas frases e transformá-las em palavras, como (para a primeira frase) `RANGE`.

Moore:

> Essa frase em particular [`OVER + SWAP`] é uma que está bem no limite de ser uma palavra útil. Muitas vezes, porém, se você define algo como palavra, acaba usando-a uma única vez. Se você dá nome a uma frase dessas, tem dificuldade em saber exatamente o que `RANGE` faz. Você não consegue ver a manipulação na sua mente. `OVER + SWAP` tem maior valor mnemônico do que `RANGE`.

Eu chamo essas frases de "clichês". Elas se mantêm juntas como funções significativas. Você não precisa lembrar como a frase funciona, só o que ela faz. E não precisa lembrar um nome a mais.

## Fatoração em tempo de compilação

Na seção anterior, examinamos muitas técnicas para organizar código e dados a fim de reduzir a redundância.

Também podemos aplicar uma redundância limitada durante a compilação, deixando o Forth fazer parte do nosso trabalho sujo.

> **Dica 6.17** — Para a máxima facilidade de manutenção, limite a redundância até mesmo em tempo de compilação.

Suponha que, na nossa aplicação, tenhamos de desenhar nove caixas, como mostra a Figura 6.1.

No nosso projeto, precisamos ter constantes que representem valores como o tamanho de cada caixa, o tamanho do espaço entre as caixas e as coordenadas mais à esquerda e mais acima da primeira caixa.

Naturalmente, podemos definir:

**Figura 6.1: O que devemos exibir**

```
********       ********         ********
********       ********         ********
********       ********         ********
********       ********         ********
********       ********         ********

********       ********         ********
********       ********         ********
********       ********         ********
********       ********         ********
********       ********         ********

********       ********         ********
********       ********         ********
********       ********         ********
********       ********         ********
********       ********         ********
```

```
8 Constant wide
5 Constant high
4 Constant ave
2 Constant street
```

(As ruas correm de leste a oeste; as avenidas, de norte a sul.)

Agora, para definir a margem esquerda, poderíamos calculá-la manualmente. Queremos centralizar todas essas caixas numa tela de 80 colunas de largura. Para centralizar algo, subtraímos sua largura de 80 e dividimos por dois para determinar a margem esquerda. Para descobrir a largura total de todas as caixas, somamos

```
8 + 4 + 8 + 4 + 8 = 32
```

(três larguras e duas avenidas). (80 − 32)/2 = 24.

Então poderíamos, grosseiramente, definir:

```
24 Constant leftmargin
```

e usar a mesma abordagem para `TOPMARGIN`.

Mas e se depois reprojetarmos o padrão, de modo que a largura mudasse, ou talvez o espaço entre as caixas? Teríamos de recalcular a margem esquerda nós mesmos.

No ambiente Forth, podemos usar todo o poder do Forth mesmo quando estamos compilando. Por que não deixar o Forth fazer as contas?

```
wide 3 *    ave 2 * + 80 swap - 2/ Constant leftmargin
high 3 *    street 2 * + 24 swap - 2/ Constant topmargin
```

> **Dica 6.18** — Se o valor de uma constante depende do valor de uma constante anterior, use o Forth para calcular o valor da segunda.

Nenhum desses cálculos é executado quando a aplicação está rodando, de modo que a velocidade em tempo de execução não é afetada.

Eis outro exemplo. A Figura 6.2 mostra o código de uma palavra que desenha formas. A palavra `DRAW` emite uma estrela em cada coordenada x–y listada na tabela chamada `POINTS`. (Nota: a palavra `XY` posiciona o cursor na coordenada (x y) que está na pilha.)

Observe a linha imediatamente seguinte à lista de pontos:

```
here points -     ( /table)     2/   Constant #points
```

A frase "`HERE POINTS -`" calcula o número de coordenadas x–y na tabela: esse valor se torna a constante `#POINTS`, usada como limite no `DO LOOP` de `DRAW`.

Essa construção permite acrescentar ou retirar pontos da tabela sem se preocupar com quantos pontos há. O Forth calcula isso para você.

### Fatoração em tempo de compilação por meio de palavras definidoras

Examinemos uma série de abordagens para o mesmo problema — definir um grupo de endereços relacionados. Eis a primeira tentativa:

```
hex 01a0 Constant base.port.address
base.port.address Constant speaker
base.port.address 2 + Constant flipper-a
base.port.address 4 + Constant flipper-b
base.port.address 6 + Constant win-light
decimal
```

A ideia está certa, mas a implementação é feia. Os únicos elementos que mudam de porta para porta são o deslocamento numérico e o nome da porta que está sendo definida; todo o resto se repete. Essa repetição sugere o uso de uma palavra definidora.

**Figura 6.2: Outro exemplo de limitação da redundância em tempo de compilação.**

```
: p ( x y -- ) c, c, ;
Create points
   10 10 p    10 11 p    10 12 p     10 13 p    10 14 p
   11 10 p    12 10 p    13 10 p     14 10 p
   11 12 p    12 12 p    13 12 p     14 12 p
here points - ( /table) 2/ Constant #points
: @points ( i -- x y) 2* points + dup 1+ c@ swap c@ ;
: draw #points 0 DO i @points xy [char] * emit LOOP ;
```

A abordagem seguinte, mais legível, combina todo o código repetido na parte "does" de uma palavra definidora:

```
: Port ( offset -- ) Create ,
   DOES> ( -- ’port) @ base.port.address + ;
0 Port speaker
2 Port flipper-a
4 Port flipper-b
6 Port win-light
```

Nessa solução, estamos executando o cálculo do deslocamento em tempo de execução, toda vez que invocamos um desses nomes. Seria mais eficiente executar o cálculo em tempo de compilação, assim:

```
: Port ( offset -- ) base.port.address + Constant ;
   \ DOES> ( -- ’port)
0 Port speaker
2 Port flipper-a
4 Port flipper-b
6 Port win-light
```

Aqui criamos uma palavra definidora, `PORT`, que tem um comportamento único em tempo de compilação, a saber: somar o deslocamento a `BASE.PORT.ADDRESS` e definir uma `CONSTANT`.

Podemos até ir um passo além. Suponha que todos os endereços de porta estejam a dois bytes um do outro. Nesse caso, não há razão para termos de especificar esses deslocamentos. A sequência numérica

```
0 2 4 6
```

é, ela própria, redundante.

Na versão seguinte, começamos com o `BASE.PORT.ADDRESS` na pilha. A palavra definidora `PORT` duplica esse endereço, faz uma constante dele e depois soma 2 ao endereço que ainda está na pilha, para a próxima invocação de `PORT`.

```
: Port   ( ’port -- ’next-port)          dup Constant     2 + ;
   \ DOES> ( -- ’port)
base.port.address
  Port speaker
  Port flipper-a
  Port flipper-b
  Port win-light
drop ( port.address)
```

Observe que devemos fornecer o endereço inicial da porta na pilha antes de definir a primeira porta e depois invocar `DROP` quando terminarmos de definir todas as portas, para nos livrarmos do endereço de porta que ainda está na pilha.

Um comentário final. É muito provável que o endereço da porta-base mude e, portanto, ele deve ser definido num único lugar. Isso não significa que ele tenha de ser definido como uma constante. Desde que o endereço da porta-base não seja usado fora deste léxico de nomes de portas, é igualmente bom referir-se a ele pelo número aqui.

```
hex 01A0 ( base port adr)
  Port speaker
  Port flipper-a
  Port flipper-b
  Port win-light
drop
```

## A abordagem iterativa na implementação

Antes, neste livro, discutimos a abordagem iterativa, prestando atenção especial ao seu impacto na fase de projeto. Agora que estamos falando de implementação, vejamos como a abordagem é realmente usada ao escrever código.

> **Dica 6.19** — Trabalhe em apenas um aspecto de um problema de cada vez.

Suponha que nos seja confiada a tarefa de codificar uma palavra para desenhar ou apagar uma caixa numa dada coordenada x–y. (É o mesmo problema que apresentamos na seção chamada "Fatoração em tempo de compilação".)

A princípio, concentramos nossa atenção no problema de desenhar uma caixa — sem nos importarmos em apagá-la. Poderíamos chegar a isto:

```
: layer   wide 0 DO [char] * emit LOOP ;
: box   ( upper-left-x upper-left-y -- )
   high 0 DO 2dup i + xy layer LOOP 2drop ;
```

Tendo testado isso para nos certificar de que funciona corretamente, voltamo-nos agora para o problema de usar o mesmo código para desdesenhar uma caixa. A solução é simples: em vez de fixar no código o `[CHAR] *`, gostaríamos de mudar o caractere emitido de um asterisco para um espaço em branco. Isso exige o acréscimo de uma variável e de algumas palavras legíveis para ajustar o conteúdo da variável. Então:

```
Variable ink
: draw   [char] * ink ! ;
: undraw   bl ink ! ;
: layer   width 0 DO ink @         emit   LOOP ;
```

A definição de `BOX`, junto com o restante da aplicação, permanece a mesma.

Essa abordagem permite a sintaxe

```
( x y ) draw box
```

ou

```
( x y ) undraw box
```

Ao passar de um valor explícito para uma variável que contém um valor, acrescentamos um nível de indireção. Neste caso, acrescentamos a indireção "para trás", acrescentando um novo nível de complexidade à definição de `LAYER` sem alongar substancialmente a definição.

Ao nos concentrarmos numa dimensão do problema de cada vez, podemos resolver cada dimensão com mais eficiência. Se houver um erro no nosso raciocínio, o problema será mais fácil de ver se não estiver obscurecido por ainda outro aspecto não experimentado e não testado do nosso código.

> **Dica 6.20** — Não mude coisas demais de uma só vez.

Enquanto você está editando a sua aplicação — acrescentando um recurso novo ou corrigindo alguma coisa —, muitas vezes é tentador ir e corrigir várias outras coisas ao mesmo tempo. Nosso conselho: não faça isso.

Faça o menor número de mudanças que puder a cada vez que editar e compilar. Certifique-se de testar os resultados de cada revisão antes de prosseguir. Você ficaria espantado com a frequência com que pode fazer três modificações inocentes, só para recompilar e nada funcionar!

Fazer as mudanças uma de cada vez garante que, quando parar de funcionar, você saiba por quê.

> **Dica 6.21** — Não tente antecipar maneiras de fatorar cedo demais.

Algumas pessoas se perguntam por que a maioria dos sistemas Forth não inclui a palavra definidora `ARRAY`. Esta regra é o motivo.

Moore:

> Muitas vezes tenho uma classe de coisas chamada arrays. O array mais simples apenas soma um índice a um endereço e devolve um endereço. Você pode definir um array dizendo
>
> ```
> Create x    100 allot
> ```
>
> e depois dizendo
>
> ```
> x +
> ```
>
> Ou você pode dizer
>
> ```
> : x    x + ;
> ```
>
> Um dos problemas mais frustrantes para mim é saber se vale a pena criar uma palavra definidora para uma estrutura de dados específica. Terei instâncias suficientes para justificá-la?
>
> Raramente sei de antemão se terei mais de um array. Então não defino a palavra `ARRAY`.
>
> Depois que descubro que preciso de dois arrays, a questão é marginal.
>
> Se preciso de três, então fica claro. A menos que sejam diferentes. E as chances são de que serão diferentes. Você pode querer que ele busque o valor para você. Pode querer um array de bytes, ou um array de bits. Pode querer fazer verificação de limites, ou guardar o seu comprimento atual para poder acrescentar coisas ao final.
>
> Eu cerro os dentes e digo: "Devo transformar o array de bytes num array de células, só para encaixar a estrutura de dados na palavra que já tenho disponível?"
>
> Quanto mais complexo o problema, menor a probabilidade de você encontrar uma estrutura de dados universalmente aplicável. O número de casos em que uma estrutura de dados verdadeiramente complexa encontrou uso universal é muito pequeno. Um exemplo de estrutura de dados complexa bem-sucedida é o dicionário do Forth. Estrutura muito firme, grande versatilidade. É usado em toda parte no Forth. Mas isso é raro.
>
> Se você escolhe definir a palavra `ARRAY`, deu um passo de decomposição. Você fatorou o conceito de um array para fora de todas as palavras que depois voltará a inserir. E foi para outro nível de abstração.
>
> Construir níveis de abstração é um processo dinâmico, não algo que se possa prever.

> **Dica 6.22** — Hoje, faça funcionar. Amanhã, otimize.

De novo Moore. No dia desta entrevista, Moore estava concluindo o trabalho no projeto de um computador Forth em nível de placa, usando circuitos integrados disponíveis comercialmente. Como parte do seu conjunto de ferramentas para projetar a placa, ele criou um simulador em Forth para testar a lógica da placa:

> Esta manhã percebi que vinha misturando as descrições dos chips com a colocação dos chips na placa. Isso é perfeitamente conveniente para os meus propósitos no momento, mas, quando eu tiver outra placa em que queira usar os mesmos chips, terei arranjado as coisas muito mal.
>
> Eu deveria ter fatorado isso, com as descrições aqui e os usos ali. Então eu teria uma linguagem de descrição de chips. Certo. Na época, eu não estava interessado nesse nível de otimização.
>
> Mesmo que o pensamento tivesse me ocorrido então, provavelmente eu teria dito: "Tudo bem, farei isso depois", e seguido em frente com o que estava fazendo.
>
> A otimização não era a coisa mais importante para mim na época.
>
> É claro que tento fatorar bem as coisas. Mas, se não parece haver uma boa maneira de fazer algo, digo: "Vamos apenas fazer funcionar."
>
> Minha motivação não é preguiça; é saber que há outras coisas vindo por aí que afetarão essa decisão de maneiras que não posso prever.
>
> Tentar otimizar isso agora é tolice. Até ter o quadro inteiro diante de mim, não posso saber qual é o ótimo.

As observações desta seção não devem contradizer o que foi dito antes sobre esconder informação e sobre antecipar elementos que podem mudar. Um bom programador tenta continuamente equilibrar o custo de embutir a capacidade de mudança contra o custo de mudar as coisas depois, se necessário.

Essas decisões exigem experiência. Mas, como regra geral:

> **Dica 6.23** — Antecipe as coisas-que-podem-mudar organizando a informação, não acrescentando complexidade. Acrescente complexidade apenas conforme o necessário para fazer a iteração atual funcionar.

## Resumo

Neste capítulo, discutimos várias técnicas e critérios para a fatoração. Também examinamos como a abordagem iterativa se aplica à fase de implementação.

## Referências

[1] W.P. Stevens, G.J. Myers e L.L. Constantine, *IBM Systems Journal*, vol. 13, nº 2, 1974, Copyright 1974 by International Business Machines Corporation.

[2] G.A. Miller, "The Magical Number Seven, Plus or Minus Two: Some Limits on our Capacity for Processing Information", *Psychol. Rev.*, vol. 63, pp. 81-97, mar. 1956.

[3] Kim R. Harris, "Definition Field Address Conversion Operators", *Forth-83 Standard*, Forth Standards Team.

# Sete — Manipulando dados: pilhas e estados

O Forth manipula dados de uma de duas maneiras: ou na pilha, ou em estruturas de dados. Quando usar cada abordagem e como gerenciar tanto a pilha quanto as estruturas de dados são os temas deste capítulo.

## A pilha elegante

A maneira mais simples de as palavras do Forth passarem argumentos umas às outras é pela pilha. O processo é "simples" porque todo o trabalho de empilhar e desempilhar valores é implícito.

Moore:

> A pilha de dados usa essa ideia de "informação oculta". Os argumentos passados entre sub-rotinas não são explícitos na sequência de chamada. O mesmo argumento pode ondular por um monte de palavras de maneira bem invisível, até mesmo abaixo do nível de consciência do programador, simplesmente porque não precisa ser referido explicitamente.

Um resultado importante dessa abordagem: os argumentos não têm nome. Eles residem na pilha, não em variáveis nomeadas. Esse efeito é um dos motivos da elegância do Forth. Ao mesmo tempo, é um dos motivos pelos quais código Forth mal escrito pode ser ilegível. Exploremos esse paradoxo.

A invenção da pilha é análoga à dos pronomes em inglês. Considere o trecho:

> Take this gift, wrap it in tissue paper and put it in a box. [Pegue este presente, embrulhe-o em papel de seda e ponha-o numa caixa.]

Observe que a palavra "gift" [presente] é mencionada uma única vez. Daí em diante, o presente é referido como "it" [ele/o].

A informalidade da construção com "it" torna o inglês mais legível (desde que a referência seja inequívoca). Assim também com a pilha: a passagem implícita de argumentos torna o código mais legível. Enfatizamos os processos, não a passagem de argumentos aos processos.

Nossa analogia com os pronomes sugere por que Forth ruim pode ser tão ilegível. A língua falada fica confusa quando coisas demais são referidas por pronomes.

> Take off the wrapping and open the box. Remove the gift and throw it away. [Tire o embrulho e abra a caixa. Retire o presente e jogue-o fora.]

O problema com esse trecho é que estamos usando "it" para nos referir a coisas demais ao mesmo tempo. Há duas soluções para esse erro. A solução mais fácil é fornecer um nome de verdade em vez de "it":

> Remove the wrapping and open the box. Take out the gift and throw the box away. [Retire o embrulho e abra a caixa. Tire o presente e jogue a caixa fora.]

Ou podemos introduzir as palavras "former" [o primeiro] e "latter" [o último]. Mas a melhor solução é reprojetar o trecho:

> Remove the wrapping and open the present. Throw away the box. [Retire o embrulho e abra o presente. Jogue a caixa fora.]

Assim, no Forth, temos observações análogas:

> **Dica 7.1** — Simplifique o código usando a pilha. Mas não empilhe fundo demais dentro de nenhuma definição isolada. Reprojete ou, como último recurso, use uma variável nomeada.

Alguns recém-chegados ao Forth veem a pilha como um ginasta vê uma cama elástica: um lugar divertido para ficar pulando. Mas a pilha é para passar dados, não para acrobacias.

Então, quão fundo é "fundo demais"? Em geral, três elementos na pilha é o máximo que você consegue administrar dentro de uma única definição. (Na aritmética de comprimento duplo, cada "elemento" ocupa duas posições na pilha, mas é tratado logicamente como um único elemento por operadores como `2DUP`, `2OVER` etc.)

No seu léxico comum de operadores de pilha, `ROT` é o único que lhe dá acesso ao terceiro item da pilha. À parte `PICK` e `ROLL` (sobre os quais comentaremos em breve), não há maneira fácil de alcançar qualquer coisa abaixo disso.

Para esticar nossa analogia até o limite, talvez três elementos na pilha correspondam aos três pronomes do inglês "this", "that" e "t'other" [este, esse e aquele outro].

### Reprojetar

Presenciemos um caso em que uma abordagem equivocada leva a um problema de pilha bagunçado. Suponha que estamos tentando escrever a definição de `+THRU` (veja o Capítulo Cinco, seção "Organização da listagem", subseção "Carregamento relativo"). Decidimos que o corpo do nosso laço será

```
...     DO   i load   LOOP ;
```

isto é, poremos `LOAD` num laço e depois arranjaremos para que o índice e o limite correspondam às telas absolutas sendo carregadas. [Aqui, "tela" é a tela/bloco clássico de fonte do Forth; no MCS-FORTH, o equivalente prático é carregar trechos de fonte de arquivo, não blocos numerados.]

Na pilha, inicialmente, temos:

```
lo hi
```

onde "lo" e "hi" são os deslocamentos a partir de `BLK`.

Precisamos permutá-los para o `DO`, assim:

```
hi+1+blk lo+blk
```

Nosso maior problema é somar o valor de `BLK` aos dois deslocamentos.

Já tomamos um rumo errado, mas ainda não sabemos. Então, prossigamos. Tentamos:

```
lo hi
                blk @
lo hi blk
                swap
lo blk hi
                over
lo blk hi blk
                +
lo blk hi+blk
             1+
lo blk hi+blk+1
             rot rot
hi+blk+1 lo blk
             +
hi+blk+1 lo+blk
```

Conseguimos, mas que bagunça!

Se formos glutões por castigo, podemos fazer mais duas tentativas, chegando a:

```
blk @   dup rot + 1+      rot rot +
```

e

```
blk @   rot over +      rot rot + 1+     swap
```

Todas as três sequências fazem a mesma coisa, mas o código parece estar ficando mais borrado, não melhor.

Com experiência, aprendemos a reconhecer a combinação `ROT ROT` como um sinal de perigo: a pilha está cheia demais. Sem precisar elaborar as alternativas, reconhecemos o problema: assim que fazemos duas cópias de "blk", temos quatro elementos na pilha.

Neste ponto, o primeiro recurso costuma ser a pilha de retorno:

```
blk @    dup >r    + 1+    swap r> +
```

(Veja "A pilha de retorno elegante", que vem a seguir.) Aqui duplicamos "blk" com `DUP`, guardando uma cópia na pilha de retorno e somando a outra cópia a "hi".

Reconhecidamente uma melhoria. Mas legível?

Em seguida pensamos: "Talvez precisemos de uma variável nomeada." É claro, já temos uma: `BLK`. Então tentamos:

```
blk @    + 1+   swap blk @ +
```

Agora está mais legível, mas ainda é bem longo, e redundante também. `BLK @ +` aparece duas vezes.

"`BLK @ +`"? Isso soa familiar. Finalmente nossos neurônios se conectam. Voltamos ao fonte do `+LOAD` que acabamos de definir:

```
: +load    ( offset -- )      blk @ +     load ;
```

Essa palavra, `+LOAD`, é que deveria estar fazendo o trabalho. Tudo o que temos de escrever é:

```
: +thru    ( lo hi )      1+ swap    DO   i +load    LOOP ;
```

Não criamos uma versão mais eficiente aqui, porque o trabalho de `BLK @ +` será feito a cada volta do laço. Mas criamos um trecho de código mais limpo, conceitualmente mais simples e mais legível. Neste caso, a ineficiência é imperceptível, porque só ocorre à medida que cada bloco é carregado.

Reprojetar, ou repensar o problema, era o caminho que deveríamos ter tomado assim que as coisas ficaram feias.

### Variáveis locais

Na maioria das vezes, os problemas podem ser arranjados de modo que apenas alguns argumentos sejam necessários na pilha num dado momento. Ocasionalmente, porém, não há nada que se possa fazer.

Eis um exemplo de pior caso. Suponha que você tenha uma palavra chamada `LINE` que desenha uma linha entre dois pontos quaisquer, especificados como coordenadas nesta ordem:

```
( x1 y1 x2 y2 -- )
```

onde x1, y1 representam as coordenadas x, y de uma extremidade, e x2, y2 representam as coordenadas da extremidade oposta.

Agora você tem de escrever uma palavra para desenhar caixas, chamada `[BOX]`, que recebe quatro argumentos nesta ordem:

```
( x1 y1 x2 y2 -- )
```

onde x1 y1 representam as coordenadas x, y do canto superior esquerdo da caixa, e x2 y2 representam as coordenadas do canto inferior direito. Não só você tem quatro elementos na pilha, como cada um deles tem de ser referido mais de uma vez ao desenhar linhas de ponto a ponto.

Embora estejamos usando a pilha para obter os quatro argumentos, o algoritmo para desenhar uma caixa não se presta à natureza da pilha. Se você estiver com pressa, provavelmente será melhor pegar o caminho fácil:

```
: [box] { x1 y1 x2 y2 -- }
  x1 y1 x2 y1 line
  x2 y1 x2 y2 line
  x2 y2 x1 y2 line
  x1 y2 x1 y1 line ;
```

O que fizemos foi criar quatro variáveis nomeadas, uma para cada coordenada. A primeira coisa que `[BOX]` faz é preencher essas variáveis com os argumentos da pilha. Depois as quatro linhas são desenhadas, referenciando as variáveis. Variáveis como essas, usadas apenas dentro de uma definição (ou, em alguns casos, dentro de um léxico), são chamadas de "variáveis locais". [Não presuma a sintaxe `{ ... }` de locais no MCS-FORTH; sem ela, o equivalente é guardar os valores em variáveis próprias da definição ou refatorar a interface.]

Muitas vezes fui culpado de bancar o esperto, tentando fazer o máximo possível na pilha em vez de definir uma variável local. Há três motivos para evitar essa arrogância.

Primeiro, é um aborrecimento codificar assim. Segundo, o resultado é ilegível. Terceiro, todo o seu trabalho se torna inútil quando uma mudança de projeto se faz necessária e a ordem de dois argumentos muda na pilha. Os `DUP`, `OVER` e `ROT` não estavam realmente resolvendo o problema, só fazendo malabarismo para pôr as coisas em posição.

Com esse terceiro motivo em mente, recomendo o seguinte:

> **Dica 7.2** — Especialmente na fase de projeto, mantenha na pilha apenas os argumentos que você está usando imediatamente. Crie variáveis locais para quaisquer outros. (Se necessário, elimine as variáveis durante a fase de otimização.)

Quarto, se a definição for extremamente crítica em tempo, aqueles manipuladores de pilha complicados (por exemplo, `ROT ROT`) podem realmente consumir ciclos de relógio. O acesso direto a variáveis é mais rápido.

Se for realmente crítico em tempo, talvez você precise converter para assembler de qualquer maneira. Nesse caso, todos os seus problemas de pilha voam pela janela, porque todos os seus dados serão referenciados ou em registradores, ou indiretamente por meio de registradores. Felizmente, as definições com os argumentos de pilha mais bagunçados são frequentemente as escritas em código. Nossa primitiva `[BOX]` é um caso em questão. `CMOVE>` é outro.

A abordagem que adotamos com `[BOX]` certamente vence passar meia hora fazendo malabarismo com itens na pilha, mas de modo algum é a melhor solução. O que há de desagradável nela é o custo de criar quatro variáveis nomeadas, cabeçalhos e tudo, unicamente para uso dentro desta única rotina.

(Se você estiver compilando para um alvo uma aplicação que não exigirá cabeçalhos no dicionário, a única perda serão os 8 bytes em RAM para as variáveis. Nos sistemas Forth do futuro, os cabeçalhos talvez sejam separados em outras páginas de memória de qualquer maneira; de novo, a perda será de apenas 8 bytes.) Deixe-me repetir: este exemplo representa uma situação de pior caso e ocorre raramente na maioria das aplicações Forth. Se as palavras forem bem fatoradas, cada palavra é projetada para fazer muito pouco. Palavras que fazem pouco geralmente exigem poucos argumentos.

Neste caso, porém, estamos lidando com dois pontos, cada um representado por duas coordenadas.

Podemos mudar o projeto? Primeiro, `LINE` talvez seja uma primitiva primitiva demais. Ela exige quatro argumentos porque pode desenhar linhas entre dois pontos quaisquer, diagonalmente, se necessário.

Ao desenhar nossa caixa, talvez precisemos apenas de linhas perfeitamente verticais e horizontais. Nesse caso, podemos escrever as palavras mais poderosas, mas menos específicas, `VERTICAL` e `HORIZONTAL` para desenhar essas linhas. Cada uma exige apenas três argumentos: o x e o y da posição inicial e o comprimento. Essa fatoração de função simplifica a definição de `[BOX]`.

Ou podemos descobrir que esta sintaxe parece mais natural para o usuário:

```
10 10 origin! 30 30 box
```

onde `ORIGIN!` ajusta um ponteiro de dois elementos para a "origem", o lugar onde a caixa começará (o canto superior esquerdo). Depois, "30 30 BOX" desenha uma caixa de 30 unidades de altura e 30 unidades de largura, em relação à origem.

Essa abordagem reduz o número de argumentos de pilha de `BOX` como parte do projeto.

Paysan:

> Prefiro gráficos de tartaruga. Este é um gráfico de tartaruga sem direção do cursor, de modo que a direção é explícita (usando a mesma primitiva `LINE`):
>
> ```
> 2variable pos
> : setpos ( x y -- ) pos 2! ;
> : p+ ( x y w h -- x’ y’ ) rot + >r + r> ;
> : moveto ( dx dy -- ) pos 2@ p+ pos 2! ;
> : drawto ( dx dy -- ) pos 2@ 2swap moveto pos 2@ line ;
>
> : right ( dx -- )     0 drawto ;
> : down ( dy -- )      0 swap drawto ;
> : left ( dx -- )      negate right ;
> : up    ( dy -- )     negate down ;
>
> : box ( w h -- ) 2dup down right up left ;
> : [box] ( x y w h -- ) 2swap setpos box ;
> ```
>
> Agora, isso parece muito trabalho para uma única caixa, só para nos livrarmos da definição longa e do malabarismo de pilha. Mas geralmente não termina numa única caixa. E então o pequeno trabalho inicial compensa muito.
>
> Acho que esta é uma boa ilustração de como o código Forth deve parecer. Nenhuma das definições tem mais de 7 palavras. Só uma tem mais de uma palavra de malabarismo de pilha. A variável global agora não é uma "local" disfarçada, mas o estado (posição) da tartaruga.

> **Dica 7.3** — Ao determinar quais argumentos manipular por meio de estruturas de dados, e não pela pilha, escolha os argumentos que são mais permanentes ou que representam um estado atual.

### Sobre PICK e ROLL

Algumas pessoas gostam das palavras `PICK` e `ROLL`. Elas usam essas palavras para acessar elementos de qualquer nível da pilha. Não as recomendamos. Em primeiro lugar, `PICK` e `ROLL` encorajam o programador a pensar na pilha como um array, o que ela não é. Se você tem elementos demais na pilha a ponto de precisar de `PICK` e `ROLL`, esses elementos deveriam estar num array.

Em segundo lugar, elas encorajam o programador a se referir a argumentos que foram deixados na pilha por definições chamadoras de nível mais alto, sem terem sido passados explicitamente como argumentos. Isso torna a definição dependente de outras definições. Isso é não estruturado — e perigoso.

Finalmente, a posição de um elemento na pilha depende do que está acima dele, e o número de coisas acima dele pode mudar constantemente. Por exemplo, se você tem um endereço na quarta posição da pilha, contando de cima, pode escrever

```
4 pick @
```

para buscar o seu conteúdo. Mas você deve escrever

```
( n) 5 pick !
```

porque, com "n" na pilha, o endereço está agora na quinta posição. Código assim é difícil de ler e mais difícil de modificar.

### Faça desenhos da pilha

Quando você tiver uma situação de pilha incômoda para resolver, é melhor trabalhá-la com papel e lápis. Algumas pessoas até fazem formulários, como o da Figura 7.1. Feitos formalmente assim (em vez de no verso da sua conta de telefone), os comentários de pilha servem como uma bela documentação auxiliar.

## Dicas de pilha

> **Dica 7.4** — Certifique-se de que os efeitos na pilha se equilibrem sob todos os fluxos de controle possíveis.

No comentário de pilha de `CMOVE>`, na Figura 7.1, a chave interna representa o conteúdo do `DO LOOP`. A profundidade da pilha ao sair do laço é a mesma que ao entrar nele: um elemento. Dentro das chaves externas, o resultado na pilha da cláusula `IF` é o mesmo que o da cláusula `ELSE`: um elemento sobrando. (O que esse elemento que sobra representa não importa, como simbolizado pelo "x" ao lado de `THEN`.)

**Figura 7.1: Exemplo de um comentário de pilha.** [A figura é uma imagem no original e não veio no texto extraído.]

> **Dica 7.5** — Ao fazer duas coisas com o mesmo número, execute primeiro a função que ficará por baixo.

Por exemplo:

```
: count    ( a -- a+1 # )      dup c@    swap 1+     swap ;
```

(onde você primeiro obtém a contagem) é escrito com mais eficiência assim:

```
: count    ( a -- a+1 # )      dup 1+    swap c@ ;
```

(onde você primeiro calcula o endereço).

> **Dica 7.6** — Onde possível, mantenha o mesmo número de argumentos de retorno em todos os casos possíveis.

Você frequentemente encontrará uma definição que faz algum trabalho e, se algo der errado, devolve um código de erro identificando o problema. Eis uma maneira pela qual a interface de pilha poderia ser projetada:

```
( -- error-code f | -- t )
```

Se a flag for verdadeira, a operação foi bem-sucedida. Se a flag for falsa, ela não foi bem-sucedida e há outro valor na pilha para indicar a natureza do erro.

Você achará a manipulação da pilha mais fácil, porém, se reprojetar a interface para ficar assim:

```
( -- error-code | 0=no-error )
```

Um valor serve tanto como flag quanto (em caso de erro) como código de erro. Observe que se usa lógica invertida; diferente de zero indica um erro. Você pode usar quaisquer valores para os códigos de erro, exceto zero.

## A pilha de retorno elegante

E quanto a esse uso da pilha de retorno para guardar argumentos temporários? É bom estilo ou o quê?

Algumas pessoas se ofendem muito com o seu uso. Mas a pilha de retorno oferece a solução mais simples para certos engarrafamentos de pilha espinhosos. Veja a definição de `CMOVE>` na seção anterior.

Se você decidir usar a pilha de retorno para esse propósito, lembre-se de que está usando um componente do Forth para um propósito diferente daquele pretendido. (Veja a seção chamada "Compartilhando componentes", mais adiante neste capítulo.)

Eis algumas sugestões para evitar que você atire no próprio pé:

> **Dica 7.7**
>
> 1. Mantenha os operadores da pilha de retorno simétricos.
> 2. Mantenha os operadores da pilha de retorno simétricos sob todas as condições de fluxo de controle.
> 3. Ao fatorar definições, cuide para que uma parte não contenha um operador da pilha de retorno e a outra, a sua contraparte.
> 4. Se usados dentro de um `DO LOOP`, os operadores da pilha de retorno devem ser simétricos dentro do laço, e `I` não é mais válido no código delimitado por `>R` e `R>`.

Para cada `>R` deve haver um `R>` na mesma definição. Às vezes os operadores parecerão simétricos, mas, devido à estrutura de controle, não são. Por exemplo:

```
... BEGIN ... >r ... WHILE ... r> ... REPEAT
```

Se essa construção for usada no laço externo da sua aplicação, tudo funcionará bem até você sair (talvez horas depois), quando de repente explodirá. O problema? Na última volta pelo laço, o `R>` que resolveria a questão foi pulado. [No MCS-FORTH, a pilha de retorno é o IX do Z80 e a de dados é o SP; a simetria exigida é a mesma.]

## O problema com as variáveis

Embora manipulemos dados de interesse imediato na pilha, dependemos de muita informação guardada em variáveis, pronta para acesso recorrente. Um trecho de código pode mudar o conteúdo de uma variável sem necessariamente precisar saber qualquer coisa sobre como esses dados serão usados, quem os usará, ou quando e se serão usados. Outro trecho de código pode buscar o conteúdo de uma variável e usá-lo sem saber de onde veio aquele valor.

Para cada palavra que empilha um valor, outra palavra deve consumir esse valor. A pilha nos dá comunicação ponto a ponto, como o correio.

As variáveis, por outro lado, podem ser ajustadas por qualquer comando e acessadas qualquer número de vezes — ou nenhuma — por qualquer comando. As variáveis estão disponíveis para quem quiser olhar — como grafite.

Assim, as variáveis podem ser usadas para refletir o estado atual das coisas.

Usar a atualidade pode simplificar problemas. No exemplo dos algarismos romanos do Capítulo Quatro, usamos a variável `COLUMN#` para representar a casa decimal atual; as palavras `ONER`, `FIVER` e `TENER` dependiam dessa informação para determinar que tipo de símbolo exibir. Não precisávamos especificar as duas descrições toda vez, como em `TENS ONER`, `TENS FIVER` etc.

Por outro lado, a atualidade acrescenta um novo nível de complexidade. Para tornar algo atual, devemos primeiro definir uma variável ou algum tipo de estrutura de dados. Também devemos lembrar de inicializá-la, se houver qualquer chance de uma parte do nosso código se referir a ela antes que outra parte tenha tido a chance de ajustá-la.

Um problema mais sério com as variáveis é que elas não são "reentrantes". Num sistema Forth multitarefa, cada tarefa que exige variáveis locais deve ter suas próprias cópias. As variáveis `USER` do Forth servem a esse propósito. (Veja *Starting Forth*, Capítulo Nove, "Geografia do Forth".)

Mesmo dentro de uma única tarefa, uma definição que se refere a uma variável é mais difícil de testar, verificar e reutilizar numa situação diferente do que uma em que os argumentos são passados pela pilha.

Suponha que estamos implementando um editor processador de textos. Precisamos de uma rotina que calcule o número de caracteres entre a posição atual do cursor e a sequência anterior de retorno de carro/alimentação de linha. Então escrevemos uma palavra que emprega um `DO LOOP` começando na posição atual (`CURSOR @`) e terminando na posição zero, procurando o caractere de alimentação de linha.

Assim que o laço encontra a sequência de caracteres, subtraímos o seu endereço relativo da nossa posição atual do cursor,

```
its-position cursor @          swap -
```

para determinar a distância entre eles.

O efeito da nossa palavra na pilha é:

```
( -- distance-to-previous-cr/lf)
```

Mas, numa codificação posterior, descobrimos que precisamos de uma palavra semelhante para calcular a distância de um caractere arbitrário — não da posição atual do cursor — até o primeiro caractere de alimentação de linha anterior. Acabamos fatorando para fora o "`CURSOR @`" e permitindo que o endereço inicial seja passado como argumento na pilha, resultando em:

```
( starting-position -- distance-to-previous-cr/lf)
```

Ao fatorar para fora a referência à variável, tornamos a definição mais útil.

> **Dica 7.8** — A menos que isso envolva entulhar a pilha a ponto de torná-la ilegível, tente passar argumentos pela pilha em vez de tirá-los de variáveis.

Kogge:

> A maior parte da modularidade do Forth vem de projetar e tratar as palavras do Forth como "funções", no sentido matemático. Na minha experiência, um programador Forth geralmente tenta com bastante empenho evitar definir quaisquer variáveis globais além das mais essenciais (tenho um amigo que tem a placa "Ajude a acabar com as variáveis" acima da sua mesa) e tenta escrever palavras com o que se chama "transparência referencial", isto é, dadas as mesmas entradas na pilha, uma palavra sempre dará as mesmas saídas na pilha, independentemente do contexto mais global em que é executada.
>
> Na verdade, essa propriedade é exatamente o que usamos quando testamos palavras isoladamente. Palavras que não têm essa propriedade são significativamente mais difíceis de testar. Num certo sentido, uma "variável nomeada" cujo valor muda frequentemente é a pior coisa depois do agora "proibido" `GOTO`.

Antes, sugerimos o uso de variáveis locais especialmente durante a fase de projeto, para eliminar o tráfego de pilha. É importante observar que, ao fazer isso, as variáveis eram referidas apenas dentro daquela única definição. No nosso exemplo, `[BOX]` recebe quatro argumentos da pilha e imediatamente os carrega em variáveis locais para seu próprio uso. As quatro variáveis não são referidas fora dessa definição, e a palavra se comporta com segurança como uma função.

Programadores não acostumados a uma linguagem em que os dados podem ser passados implicitamente nem sempre utilizam a pilha tão plenamente quanto deveriam. Michael Ham sugere que o motivo pode ser que os usuários iniciantes do Forth não confiam na pilha [1]. Ele admite que, inicialmente, se sentia mais seguro guardando valores em variáveis do que deixando-os na pilha. "Não dá para saber o que pode acontecer com toda aquela agitação na pilha", ele sentia.

Levou algum tempo para ele apreciar que "se as palavras se mantiverem adequadamente em si mesmas, usando a pilha apenas para sua entrada e saída esperadas e limpando atrás de si, elas podem ser vistas como sistemas selados... Eu podia pôr a contagem na pilha no início do laço, passar pela rotina completa para cada grupo e, no final, a contagem emergiria, de volta ao topo da pilha, sem um fio de cabelo fora do lugar."

### Variáveis locais e globais / inicialização

Como vimos antes, uma variável usada exclusivamente dentro de uma única definição (ou de um único léxico), escondida de outro código, é chamada de variável local. Uma variável usada por mais de um léxico é chamada de variável global. Como vimos num capítulo anterior, um conjunto de variáveis globais que descrevem coletivamente uma interface comum entre vários léxicos é chamado de "léxico de interface".

O Forth não faz distinção entre variáveis locais e globais. Mas os programadores Forth fazem.

Moore:

> Devemos escrever para o leitor. Se algo é referido apenas localmente — uma variável temporária só para acumular uma soma —, devemos defini-la localmente. É mais prático defini-la no bloco em que é usada, onde você pode ver o seu comentário.
>
> Se é usada globalmente, devemos reunir as coisas de acordo com sua função lógica e defini-las juntas numa tela separada. Uma por linha, com um comentário.
>
> A questão é: onde as inicializamos? Alguns dizem na mesma linha, imediatamente depois da sua definição. Mas isso bagunça os comentários, e não há espaço para nenhum comentário decente. E espalha a inicialização por toda a aplicação.

> "Disparado de um canhão num trem em alta velocidade, atravessando entre as pás de um moinho de vento e esperando agarrar um trapézio pendurado num balão de ar quente... Eu te disse, Ace, havia variáveis demais!"

> Tendo a fazer toda a minha inicialização na tela de carga. Depois de carregar todos os meus blocos, inicializo as coisas que têm de ser inicializadas. Ela também pode montar tabelas de consulta de cores ou executar algum código de inicialização.
>
> Se o seu programa se destina a ser compilado para um alvo, então é fácil escrever uma palavra no ponto que abrange toda a inicialização.
>
> Isso pode ficar muito mais elaborado. Já defini variáveis em ROM em que as variáveis estavam todas num array em memória alta, e os valores iniciais estão em ROM, e eu copio os valores iniciais na hora da inicialização. Mas geralmente você só está inicializando algumas variáveis com algo diferente de zero.

### Guardando e restaurando um estado

As variáveis têm a característica de que, quando você muda o seu conteúdo, destrói o valor que estava lá antes. Vejamos alguns dos problemas que isso pode criar e algumas das coisas que podemos fazer a respeito.

`BASE` é uma variável que indica a base numérica atual para toda entrada e saída numérica. As palavras seguintes são comumente encontradas em sistemas Forth:

```
: decimal ( -- )        10 base ! ;
: hex     ( -- )        16 base ! ;
```

[No MCS-FORTH, a base numérica também é estado do sistema; a mesma cautela vale para quem a muda.]

Suponha que escrevemos uma palavra que exibe um "dump" da memória. Normalmente, trabalhamos em modo decimal, mas queremos o dump em hexadecimal. Então escrevemos:

```
: dump    ( a # -- )
   hex     ...   ( code for the dump) ... decimal ;
```

Isso funciona — na maioria das vezes. Mas há uma presunção de que queremos voltar ao modo decimal. E se ele estivesse trabalhando em hexadecimal e quisesse voltar ao hexadecimal? Antes de mudarmos a base para `HEX`, temos de guardar o seu valor atual. Quando terminarmos o dump, nós o restauramos.

Isso significa que temos de guardar o valor salvo temporariamente, enquanto formatamos o dump. A pilha de retorno é um lugar para fazer isso:

```
: dump ( a # -- )
   base @ >r hex          ( code for dump)         r> base ! ;
```

Se as coisas ficarem bagunçadas demais, talvez tenhamos de definir uma variável temporária:

```
Variable old-base
: dump ( a # -- )
   base @ old-base ! hex ( code for dump )
   old-base @ base ! ;
```

Como as coisas ficam complicadas depressa.

Nessa situação, se tanto a versão atual quanto a antiga de uma variável pertencerem apenas à sua aplicação (e não forem parte do seu sistema), e se essa mesma situação aparecer mais de uma vez, aplique uma técnica de fatoração:

```
: bury ( a -- ) dup cell+ 1 cells move ;
: exhume ( a -- ) dup cell+ swap 1 cells move ;
```

Depois, em vez de definir duas variáveis, como `CONDITION` e `OLD-CONDITION`, defina uma variável de comprimento duplo:

```
2Variable condition
```

Use `BURY` e `EXHUME` para guardar e restaurar o valor original:

```
: diddle    condition bury           17 condition !       ( diddle )
   condition exhume ;
```

`BURY` guarda a versão "antiga" da condição em `CONDITION CELL+`.

Você ainda tem de ter cuidado. Voltando ao nosso exemplo do `DUMP`, suponha que você decidiu acrescentar o recurso amigável de deixar o usuário sair do dump a qualquer momento apertando a tecla "escape". Então, dentro do laço, você embute o teste de uma tecla sendo apertada e, se for o caso, executa `QUIT`. Mas o que acontece?

O usuário começa em decimal e depois digita `DUMP`. Ele sai do `DUMP` no meio e se encontra, estranhamente, em hexadecimal.

No caso simples em questão, a melhor solução é não usar `QUIT`, mas sim uma saída controlada do laço (via `LEAVE` etc.) até o fim da definição, onde `BASE` é reajustada.

Em aplicações muito complexas, uma saída controlada muitas vezes é impraticável, mas muitas variáveis devem, de algum modo, ser restauradas a uma condição natural.

Moore responde a esse exemplo:

> Você realmente se amarra num nó. Você está criando problemas para si mesmo. Se eu quero um dump em hexadecimal, digo `HEX DUMP`. Se quero um dump em decimal, digo `DECIMAL DUMP`. Não dou ao `DUMP` o privilégio de mexer no meu ambiente.
>
> Há uma escolha filosófica entre restaurar uma situação quando você termina e estabelecer a situação quando você começa. Por muito tempo, achei que você deveria restaurar a situação quando terminasse. E eu tentava fazer isso consistentemente em toda parte. Mas é difícil definir "toda parte". Então agora tendo a estabelecer o estado antes de começar.
>
> Se eu tenho uma palavra que se importa com onde as coisas estão, é melhor que ela as ajuste. Se outra pessoa as mudar, não precisa se preocupar em reajustá-las. Há mais saídas do que entradas.

Nos casos em que preciso fazer o reajuste antes de terminar, achei útil ter uma única palavra (que chamo de `PRISTINE`) para executar esse reajuste. Invoco `PRISTINE`:

- no ponto normal de saída da aplicação
- no ponto em que o usuário pode sair deliberadamente (logo antes de `QUIT`)
- em qualquer ponto em que um erro fatal pode ocorrer, causando um abort.

Finalmente, quando você encontrar essa situação de ter de guardar/restaurar um valor, certifique-se de que não é apenas um caso de má fatoração. Por exemplo, suponha que escrevemos:

```
: long      ( -- )    18 #holes ! ;
: short     ( -- )     9 #holes ! ;
: game      ( -- )    #holes @ 0 DO       i hole play     LOOP ;
```

O `GAME` atual é ou `LONG` ou `SHORT`.

Depois decidimos que precisamos de uma palavra para jogar qualquer número de buracos. Então invocamos `GAME` cuidando para não destruir o valor atual de `#HOLES`:

```
: holes     ( n -- )    #holes @     swap #holes !     game    #holes ! ;
```

Como precisávamos de `HOLES` depois de termos definido `GAME`, ela parecia ser de maior complexidade; construímos `HOLES` em volta de `GAME`. Mas, na verdade — talvez você já veja —, repensar é o que cabe:

```
: holes ( n -- )       0 DO i hole play       LOOP ;
: game ( -- )          #holes @ holes ;
```

Podemos construir `GAME` em volta de `HOLES` e evitar toda essa bobagem de guardar/restaurar.

### Pilhas da aplicação

Na seção anterior, examinamos algumas maneiras de guardar e restaurar um único valor anterior. Algumas aplicações exigem que vários valores sejam guardados e restaurados. Muitas vezes você pode achar a melhor solução para esse problema definindo a sua própria pilha.

Eis o código de uma pilha do usuário, incluindo uma verificação de erro bem simples (um erro limpa a pilha):

```
Create stack  6 cells allot
              \ { tos-pointer | stack [5 cells] }
here Constant stack>
: init-stack ( -- ) stack stack ! ;     init-stack
: ?bad ( ? -- )
    IF ." stack error " init-stack abort THEN ;
: push ( n -- )
    cell stack +! stack @ dup stack> = ?bad ! ;
: pop ( -- n )
    stack @ @ cell negate stack +! stack @ stack < ?bad ;
```

A palavra `PUSH` tira um valor da sua pilha de dados e o "empilha" nessa pilha nova. `POP` é o oposto, "desempilhando" um valor da pilha nova e pondo-o na pilha de dados do Forth.

Numa aplicação real, você talvez queira mudar os nomes `PUSH` e `POP` para combinar melhor com os seus propósitos conceituais.

## Compartilhando componentes

> **Dica 7.9** — É legítimo usar um componente para um propósito adicional além do pretendido, desde que:
>
> 1. Todos os usos do componente sejam mutuamente exclusivos.
> 2. Cada uso interruptor do componente restaure o componente ao seu estado anterior quando terminar.
>
> Caso contrário, você precisa de um componente adicional ou de um nível adicional de complexidade.

Já vimos um exemplo simples desse princípio com a pilha de retorno. A pilha de retorno é um componente do sistema Forth projetado para guardar endereços de retorno e, assim, servir como indicação de onde você esteve e para onde está indo. Usar a pilha de retorno como guardadora de valores temporários é possível e, em muitos casos, desejável. Os problemas ocorrem quando uma das restrições acima é ignorada.

No meu formatador de texto, a saída pode ficar invisível. Esse recurso tem dois propósitos:

1. olhar adiante para ver se algo caberá; e
2. formatar o sumário (o documento inteiro é formatado e os números de página são calculados sem que nada seja realmente exibido).

Era tentador pensar que, uma vez acrescentada a capacidade de tornar a saída invisível, eu poderia usar esse recurso para servir aos dois propósitos. Infelizmente, os dois propósitos não são mutuamente exclusivos.

Vejamos o que aconteceria se eu tentasse violar essa regra. Imagine que a palavra `DISPLAY` faz a saída e é esperta o bastante para saber se deve ser visível ou invisível. As palavras `VISIBLE` e `INVISIBLE` ajustam o estado, respectivamente.

Meu código para olhar adiante primeiro executará `INVISIBLE`, depois formatará em teste o texto que vem a seguir para determinar o seu comprimento e, finalmente, executará `VISIBLE` para restaurar as coisas ao normal.

Isso funciona bem.

Depois acrescento o recurso do sumário. Primeiro o código executa `INVISIBLE`, depois percorre o documento determinando números de página etc.; depois, finalmente, executa `VISIBLE` para restaurar as coisas ao normal.

A pegadinha? Suponha que estou executando um sumário e chego a um daqueles lugares em que olho adiante. Quando termino de olhar adiante, executo `VISIBLE`. De repente, começo a imprimir o documento quando deveria estar executando o sumário.

A solução? Há várias.

Uma solução vê o problema como sendo que o código de olhar adiante está destruindo a flag visível/invisível, que pode ter sido pré-ajustada pelo sumário. Portanto, o código de olhar adiante deveria ser responsável por guardar e, depois, restaurar a flag.

Outra solução envolve manter duas variáveis separadas — uma para indicar que estamos olhando adiante, a outra para indicar que estamos imprimindo o sumário. A palavra `DISPLAY` exige que ambas as flags sejam falsas para realmente exibir qualquer coisa.

Há duas maneiras de realizar a última abordagem, dependendo de como você quer decompor o problema. Primeiro, poderíamos aninhar uma condição dentro da outra:

```
: [display] ...
    ( the original definition, always does the output) ... ;
Variable ’lookahead? ( t=looking-ahead)
: <display> ( -- ) ’lookahead? @ 0= IF [display] THEN ;
Variable ’toc? ( t=setting-table-of-contents)
: display ( -- ) ’toc? @ 0= IF <display> THEN ;
```

`DISPLAY` verifica que não estamos montando o sumário e invoca `<DISPLAY>`, que por sua vez verifica que não estamos olhando adiante e invoca `[DISPLAY]`.

No ciclo de desenvolvimento, a palavra `[DISPLAY]`, que sempre faz a saída, chamava-se originalmente `DISPLAY`. Depois um novo `DISPLAY` foi definido para incluir a verificação de olhar adiante, e a definição original foi renomeada para `[DISPLAY]`, acrescentando assim um nível de complexidade para trás, sem mudar nenhum do código que usava `DISPLAY`.

Finalmente, quando o recurso do sumário foi acrescentado, um novo `DISPLAY` foi definido para incluir a verificação do sumário, e o `DISPLAY` anterior foi renomeado para `<DISPLAY>`.

Essa é uma abordagem para o uso de duas variáveis. Outra é incluir ambos os testes numa única palavra:

```
: display ( -- )
    ’lookahead? @       ’toc @ or    0= IF [display] THEN ;
```

Mas, neste caso específico, ainda outra abordagem pode simplificar toda a bagunça. Podemos usar uma única variável não como flag, mas como contador.

Definimos:

```
variable ’invisible? ( t=invisible)
: display ( -- ) ’invisible? @ 0= IF [display] THEN ;
: invisible   1 ’invisible? +! ;
: visible    -1 ’invisible? +! ;
```

O código de olhar adiante começa invocando `INVISIBLE`, que incrementa o contador em um. Diferente de zero é "verdadeiro", de modo que `DISPLAY` não fará a saída. Depois de olhar adiante, o código invoca `VISIBLE`, que decrementa o contador de volta a zero ("falso").

O código do sumário também começa com `VISIBLE` e termina com `INVISIBLE`. Se estamos executando o sumário quando chegamos a um olhar adiante, a segunda invocação de `VISIBLE` eleva o contador a dois. [Nota: neste parágrafo, `VISIBLE` e `INVISIBLE` parecem trocados no original, pelo sentido do contador descrito.]

A invocação subsequente de `INVISIBLE` decrementa o contador para um, de modo que ainda estamos invisíveis e permaneceremos invisíveis até o sumário ter sido executado.

Esse uso de um contador pode ser perigoso, porém. Ele exige paridade no uso dos comandos: dois `VISIBLE` resultam em invisível. Isto é, a menos que `VISIBLE` limite o contador:

```
: visible ( -- )        ’invisible? @     1-   0 max    ’invisible? ! ;
```

## A tabela de estados

Uma única variável pode expressar uma única condição: ou uma flag, ou um valor, ou o endereço de uma função.

Uma coleção de condições juntas representa o estado da aplicação ou de um componente específico [2]. Algumas aplicações exigem a capacidade de guardar um estado atual e depois restaurá-lo, ou talvez de ter vários estados alternantes.

> **Dica 7.10** — Quando a aplicação exige manipular um grupo de condições simultaneamente, use uma tabela de estados, não variáveis separadas.

O caso simples exige guardar e restaurar um estado. Suponha que inicialmente
# Tratamento de dados: pilhas e estados

## A tabela de estados

[continuação] temos seis variáveis que representam o estado de um determinado componente, como mostra a Figura 7.2.

Agora suponha que precisemos salvar todas elas, para que um processamento adicional possa ocorrer, e depois restaurar todas elas. Poderíamos definir:

```forth
: @state ( -- top bottom left right inside out )
   top @ bottom @ left @ right @ inside @ out @ ;
: !state ( top bottom left right inside out -- )
   out ! inside ! right ! left ! bottom ! top ! ;
```

**Figura 7.2: Uma coleção de variáveis relacionadas.**

```forth
Variable top
Variable bottom
Variable left
Variable right
Variable inside
Variable out
```

salvando assim todos os valores na pilha até chegar a hora de restaurá-los. Ou poderíamos definir variáveis alternativas para cada uma das variáveis acima, nas quais salvar cada valor separadamente.

Mas uma técnica preferida envolve criar uma tabela, com cada elemento da tabela referido pelo nome. Depois, criar uma segunda tabela do mesmo comprimento. Como você pode ver na Figura 7.3, podemos salvar o estado copiando a tabela, chamada POINTERS, para a segunda tabela, chamada SAVED.

**Figura 7.3: Modelo conceitual para salvar uma tabela de estados.**

Implementamos essa abordagem com o código da Figura 7.4.

Observe, nessa implementação, que os nomes dos ponteiros, TOP, BOTTOM etc., sempre retornam o mesmo endereço. Há apenas um local usado para representar o valor corrente de qualquer estado em qualquer momento.

Observe também que definimos POINTERS (o nome da tabela) com CONSTANT, e não com CREATE, usando um valor fictício zero. Isso porque nos referimos a POINTERS na palavra definidora POSITION, mas só depois de termos definido todos os nomes de campos é que sabemos qual deve ser o tamanho da tabela e podemos de fato reservar espaço para ela com ALLOT.

Assim que criamos os nomes de campos, definimos o tamanho da tabela como uma constante /POINTERS. Por fim, reservamos espaço para a própria tabela, inserindo seu endereço inicial (HERE) na constante POINTERS. (A palavra >BODY converte o endereço retornado pelo apóstrofo no endereço do valor da constante.) Assim, POINTERS retorna o endereço da tabela reservada depois, exatamente como um nome definido por CREATE retorna o endereço de uma tabela reservada diretamente abaixo do cabeçalho do nome.

**Figura 7.4: Implementação de tabela de estados salvável/restaurável.**

```forth
0 Value pointers \ address of state table patched later
: Position   ( o -- o+cell ) Create dup , cell+
   DOES> ( -- a ) @ pointers + ;
0 \ initial offset
Position top
Position bottom
Position left
Position right
Position inside
Position out
Constant /pointers   \ final computed offset

here to pointers /pointers allot \ real table
Create saved /pointers allot \ saving place
: save     ( -- ) pointers saved /pointers cmove ;
: restore ( -- ) saved pointers /pointers cmove ;
```

[No MCS-FORTH do MC-1000, a célula tem 16 bits; portanto, CELL+ avança 2 bytes, e CMOVE copia a tabela byte a byte como no exemplo.]

Embora seja válido corrigir o valor de um CONSTANT em tempo de compilação, como fazemos aqui, há uma restrição de estilo:

> **Dica 7.11**
>
> O valor de um CONSTANT nunca deve ser alterado depois que a aplicação estiver compilada.

O caso dos estados alternantes é um pouco mais complicado. Nessa situação, precisamos alternar entre dois (ou mais) estados, sem nunca destruir as condições de cada estado quando saltamos para o outro estado. A Figura 7.5 mostra o modelo conceitual para esse tipo de tabela de estados.

**Figura 7.5: Modelo conceitual para tabelas de estados alternantes.**

Nesse modelo, os nomes TOP, BOTTOM etc. podem ser feitos para apontar para qualquer uma de duas tabelas, REAL ou PSEUDO. Ao tornar a tabela REAL a corrente, todos os nomes de ponteiros referenciam endereços na tabela REAL; ao tornar a tabela PSEUDO a corrente, eles endereçam a tabela PSEUDO.

**Figura 7.6: Implementação do mecanismo de estados alternantes.**

```forth
Variable 'pointers \ pointer to state table
: pointers ( -- adr-of-current-table )    'pointers @ ;
: Position   ( o -- o+cell ) Create dup , cell+
   DOES> ( -- a ) @ pointers + ;
0 \ initial offset
Position top
Position bottom
Position left
Position right
Position inside
Position out
Constant /pointers \ final computed offset
Create real    /pointers allot \ real state table
Create pseudo /pointers allot \ temporary state table
: working      real 'pointers ! ;      working
: pretending   pseudo 'pointers ! ;
```

O código da Figura 7.6 implementa esse mecanismo de estados alternantes. As palavras WORKING e PRETENDING alteram o ponteiro adequadamente. Por exemplo:

```forth
working
10 top !
top ? 10
pretending
20 top !
top ? 20
working
top ? 10
pretending
top ? 20
```

A principal diferença com essa última abordagem é que os nomes passam por um nível extra de indireção (POINTERS foi alterado de uma constante para uma definição de dois-pontos). Os nomes de campos podem ser feitos para apontar para qualquer uma das duas tabelas de estados. Assim, cada nome tem um pouco mais de trabalho a fazer. Além disso, na abordagem anterior os nomes referem-se a locais fixos; um CMOVE é necessário cada vez que salvamos ou restauramos os valores. Nessa abordagem, só precisamos alterar um único ponteiro para mudar a tabela corrente.

## Execução vetorizada

A execução vetorizada estende as ideias de correnteza e indireção para além dos dados, às funções. Assim como podemos salvar valores e sinalizadores em variáveis, também podemos salvar funções, porque as funções podem ser referidas por endereço.

As técnicas tradicionais para implementar a execução vetorizada são descritas em *Starting Forth*, Capítulo Nove. Nesta seção, discutiremos uma nova sintaxe que inventei e que acho que pode ser usada em muitas circunstâncias de forma mais elegante do que os métodos tradicionais.

A sintaxe chama-se DOER/MAKE. (Se o seu sistema não inclui essas palavras, consulte o Apêndice B para código e detalhes de implementação.) [No MCS-FORTH, DOER/MAKE pode ser acrescentado como extensão da aplicação, nos moldes do apêndice; o mecanismo equivalente mais simples é o par DEFER/IS, tratado adiante.] Ela funciona assim: você define a palavra cujo comportamento será vetorizável com a palavra definidora DOER, como em

```forth
Doer platform
```

Inicialmente, a nova palavra PLATFORM não faz nada. Depois, você pode escrever palavras que mudam o que PLATFORM faz usando a palavra MAKE:

```forth
: leftwing      make platform     ." proponent " ;
: rightwing     make platform     ." opponent " ;
```

Quando você invoca LEFTWING, a frase MAKE PLATFORM muda o que PLATFORM fará. Agora, se você digitar PLATFORM, verá:

```forth
leftwing ok
platform proponent ok
```

RIGHTWING fará PLATFORM exibir “opponent”. Você pode usar PLATFORM dentro de outra definição:

```forth
: slogan   ." Our candidate is a longstanding " platform
   ." of heavy taxation for business. " ;
```

A instrução

```forth
leftwing slogan
```

exibirá uma declaração de campanha, enquanto

```forth
rightwing slogan
```

exibirá outra.

O código de “MAKE” pode ser qualquer código Forth, tanto ou tão longo quanto você quiser; lembre-se apenas de concluí-lo com ponto e vírgula. O ponto e vírgula no fim de LEFTWING serve tanto para LEFTWING quanto para o trecho de código depois de MAKE. Quando MAKE redireciona a execução da palavra DOER, ele também interrompe a execução da palavra em que aparece.

**Figura 7.7: DOER e MAKE.**

```forth
Doer joe ok
```

Cria uma palavra DOER chamada JOE, que não faz nada.

```forth
: test make joe 1 . ; ok
```

Define uma nova palavra chamada TEST.

```forth
test ok
```

MAKE redireciona JOE de modo que ele aponte para o código depois de MAKE JOE, e interrompe a execução do restante de TEST.

```forth
joe 1 ok
```

Executa o código para o qual JOE aponta (1 .).

Quando você invoca LEFTWING, por exemplo, MAKE redireciona PLATFORM e sai. Invocar LEFTWING não faz “proponent” ser impresso. A Figura 7.7 demonstra esse ponto, usando uma ilustração conceitual do dicionário.

Se você quiser continuar a execução, pode usar a palavra ;AND no lugar do ponto e vírgula. ;AND termina o código para o qual a palavra DOER aponta e retoma a execução da definição em que aparece, como você pode ver na Figura 7.8.

Por fim, você pode encadear a “feitura” de palavras DOER em série não usando ;AND. A Figura 7.9 explica isso melhor do que eu conseguiria escrever a respeito.

### Usando DOER/MAKE

Há muitas ocasiões em que a construção DOER/MAKE se mostra benéfica. São elas:

**Figura 7.8: Vários MAKEs em paralelo usando ;AND.**

```forth
Doer sam ok
Doer biff ok
```

Cria duas palavras DOER que não fazem nada.

```forth
: testb make sam 2 . ;and make biff 3 . ; ok
```

Define uma nova palavra chamada TESTB.

```forth
testb ok
```

O primeiro MAKE redireciona SAM de modo que ele aponte para o código depois dele... O ;AND continua a execução de TESTB. O segundo MAKE redireciona BIFF.

```forth
sam 2 ok
biff 3 ok
```

Duas palavras DOER foram redirecionadas ao mesmo tempo pela única palavra TESTB. O código de SAM para em ;AND. O código de BIFF para no ponto e vírgula.

1. Para mudar o estado de uma função (quando o teste externo do estado não é necessário). As palavras LEFTWING e RIGHTWING mudam o estado da palavra PLATFORM.

2. Para fatorar frases internas de definições semelhantes, mas dentro de estruturas de controle como laços.

Considere a definição de uma palavra chamada DUMP, projetada para revelar o conteúdo de uma região especificada da memória.

```forth
: dump ( a # )
   0 DO i 16 mod 0= IF cr dup i +               5 u.r    2 spaces           THEN
   dup i + @ 6 u.r 2 +LOOP drop ;
```

**Figura 7.9: Vários MAKEs em série.**

```forth
: testc make joe 4 . make joe 5 . ; ok
```

Define uma nova palavra chamada TESTC.

```forth
testc ok
```

MAKE redireciona JOE para o código depois de MAKE JOE.

```forth
joe 4 ok
```

Executa o código para o qual JOE aponta (4 . MAKE etc.). Depois da execução de 4 ., o segundo MAKE redireciona JOE para apontar para o cinco. (Não havia ;AND para interrompê-lo.)

```forth
joe 5 ok
```

Digitar JOE uma segunda vez executa o novo código apontado por JOE (5 .). Aqui o ponteiro permanecerá.

O problema surge quando você escreve uma definição chamada CDUMP, projetada para formatar a saída de acordo com bytes, e não células:

```forth
: CDUMP ( a # )
   0 DO i 16 mod 0= IF cr dup i +               5 u.r       2 spaces   THEN
   dup i + C@ 4 u.r LOOP drop ;
```

O código dentro dessas duas definições é idêntico, exceto pelos fragmentos em negrito. Mas a fatoração é difícil porque os fragmentos ocorrem dentro do DO LOOP.

Eis uma solução para esse problema, usando DOER/MAKE. O código que muda foi substituído pela palavra .UNIT, cujo comportamento é vetorizado pelo código em DUMP e CDUMP. (Reconheça que “1 +LOOP” tem o mesmo efeito que “LOOP”.)

```forth
Doer .unit ( a -- increment) \ display byte or cell
: <dump> ( a # -- )
   0 DO i 16 mod 0= IF cr dup i + 5 u.r 2 spaces                  THEN
   dup i + .unit +LOOP drop ;
: dump   ( a # -- )
   make .unit @ 3 cells u.r 1 cells ;and <dump> ;
: cdump ( a # -- )
   make .unit c@ 4        u.r 1 chars ;and <dump> ;
```

[No MCS-FORTH do MC-1000, com célula de 16 bits, 1 CELLS vale 2 e 1 CHARS vale 1; a largura de 16 itens por linha deve ser conferida contra a tela de texto de 32 colunas.]

Observe como DUMP e CDUMP preparam o vetor e depois passam a executar a casca (a palavra <DUMP>).

3. Para mudar o estado de funções relacionadas invocando um único comando. Por exemplo:

```forth
Doer type'
Doer emit'
Doer spaces'
Doer cr'
: visible        make type' type ;and
                 make emit' emit ;and
                 make spaces' spaces ;and
                 make cr' cr ;
: invisible      make type' 2drop ;and
                 make emit' drop ;and
                 make spaces' drop ;and
                 make cr' ;
```

Aqui definimos um conjunto vetorizável de palavras de saída, cada nome tendo uma marca de “linha” no fim. VISIBLE as define para suas funções esperadas. INVISIBLE as torna operações nulas, consumindo os argumentos que normalmente seriam passados a elas. Diga INVISIBLE e quaisquer palavras definidas em termos desses quatro operadores de saída não produzirão nenhuma saída. [No MCS-FORTH, TYPE, EMIT, SPACES e CR são as palavras de saída para a tela de texto do MC-1000.]

4. Para mudar o estado apenas para a próxima ocorrência, e depois mudar o estado (ou reiniciá-lo) novamente.

Suponha que estamos escrevendo um jogo de aventura. Quando o jogador chega pela primeira vez a um determinado cômodo, o jogo exibirá uma descrição detalhada. Se o jogador retornar ao mesmo cômodo mais tarde, o jogo mostrará uma mensagem mais curta.

Escrevemos:

```forth
Doer announce
: long make announce
   cr ." You're in a large hall with a huge throne"
   cr ." covered with a red velvet canopy."
         make announce
   cr ." You're in the throne room." ;
```

A palavra ANNOUNCE exibirá qualquer uma das mensagens. Primeiro dizemos LONG, para inicializar ANNOUNCE com a mensagem longa. Agora podemos testar ANNOUNCE e verificar que ele imprime a mensagem longa. Tendo feito isso, porém, ele continua a “fazer” ANNOUNCE exibir a mensagem curta.

Se testarmos ANNOUNCE uma segunda vez, ele imprime a mensagem curta. E continuará assim para sempre, até dizermos LONG novamente.

Na prática, estamos enfileirando comportamentos. Podemos enfileirar qualquer número de comportamentos, deixando cada um definir o próximo. O exemplo a seguir (embora não seja muito prático) ilustra o ponto.

```forth
Doer where
Variable shirt
Variable pants
Variable dresser
Variable car

: order \ specify search order
   make where shirt   make where pants
   make where dresser   make where car
   make where 0 ;

: hunt ( -- a|0 ) \ find location containing 17
   order 5 0 DO where dup 0= over @ 17 = or IF
      LEAVE ELSE drop THEN LOOP ;
```

Nesse código, criamos uma lista de variáveis e depois definimos uma ORDER na qual elas devem ser pesquisadas. A palavra HUNT procura em cada uma delas, buscando a primeira que contém um 17. HUNT retorna ou o endereço da variável correta, ou um zero se nenhuma tiver o valor.

Ela faz isso simplesmente executando WHERE cinco vezes. Cada vez, WHERE retorna um endereço diferente, como definido em ORDER, e finalmente zero.

Podemos até definir uma palavra DOER que alterna seu próprio comportamento sem fim:

```forth
Doer speech
: alternate
   BEGIN make speech ." Hello "
   make speech ." Goodbye "
   AGAIN ;
```

5. Para implementar uma referência futura. Uma referência futura geralmente é necessária como um “gancho”, isto é, uma palavra invocada em uma definição de baixo nível, mas reservada para uso por um componente definido mais adiante na listagem.

Para implementar uma referência futura, construa o cabeçalho da palavra com DOER, antes de invocar seu nome.

```forth
Doer still-undefined
```

Mais adiante na listagem, use MAKE;

```forth
Make still-undefined all that jazz ;
```

(Lembre-se: MAKE pode ser usado fora de uma definição de dois-pontos.)

6. Recursão, direta ou indireta.

A recursão direta ocorre quando uma palavra invoca a si mesma. Um bom exemplo é a definição recursiva do máximo divisor comum:

```text
MDC de a, b =     a                            SE b = 0
                  MDC de b, a mod b            SE b > 0
```

Isso se traduz muito bem em:

```forth
Doer gcd ( a b -- gcd)
make gcd ?dup IF dup rot rot             mod   gcd    THEN ;
```

A recursão indireta ocorre quando uma palavra invoca uma segunda palavra, enquanto a segunda palavra invoca a primeira. Isso pode ser feito usando a forma:

```forth
Doer B
: A ... B ... ;
make B ... A ... ;
```

7. Depuração. Frequentemente defino:

```forth
Doer snap
```

(abreviação de SNAPSHOT), e depois edito SNAP em minha aplicação em um ponto onde quero ver o que está acontecendo. Por exemplo, com SNAP invocado dentro do laço principal de um interpretador de teclas, posso prepará-lo para me deixar observar o que está acontecendo com uma estrutura de dados enquanto digito teclas. E posso mudar o que SNAP faz sem ter de recompilar o laço.

As situações em que é preferível usar a abordagem do apóstrofo e executar são aquelas em que você precisa de controle sobre o endereço do vetor, como ao vetorizar por meio de um elemento em uma tabela de decisão, ou ao tentar salvar/restaurar o conteúdo do vetor.

### DEFER/IS em vez de DOER/MAKE

Apesar de Leo Brodie ter proposto DOER/MAKE há 20 anos, ele não se tornou amplamente usado. Em vez disso, um par de palavras de execução vetorizada um tanto diferente, DEFER/IS, é popular agora.

Por que isso? Em primeiro lugar, DEFER/IS são triviais de implementar, mesmo se você não souber muito sobre o sistema Forth subjacente. Eles não dependem da pilha de retorno, mas usam tokens de execução (o que sai de ') em vez disso. Veja a definição portátil:

```forth
: Defer Create ['] noop , DOES> @ execute ;
: IS ( xt "name" -- ) state @ IF
    ' >body postpone Literal postpone !
  ELSE
    ' >body !
  THEN ; immediate
```

Ser portátil é apenas um motivo — se DOER/MAKE fosse importante o bastante para implementar, cada Forth teria um. O segundo motivo são os vetores nomeados. Vamos dar uma olhada no exemplo DUMP escrito com DEFER/IS em vez disso:

```forth
Defer .unit ( a -- increment ) \ display byte or cell
: <dump> ( a # -- )
   0 DO i 16 mod 0= IF cr dup i + 5 u.r 2 spaces THEN
   dup i + .unit +LOOP drop ;
: ?+ ( a -- inc ) @ 3 cells u.r 1 cells ;
: c?+ ( a -- inc ) c@ 4 u.r 1 chars ;
: dump   ( a # -- ) ['] ?+ IS .unit <dump> ;
: cdump ( a # -- ) ['] c?+ IS .unit <dump> ;
```

Isso parece mais complicado, com os componentes explícitos — mas lembre-se: você também tem de testar o seu programa. Então, aqui, você pode usar o seu componente simples (?+ ou c?+) isoladamente, sem a lógica mais complicada da aplicação completa. Você pode fazer isso porque eles têm um nome. E palavras que têm um nome podem ser usadas como fatores de outras palavras.

[No MCS-FORTH, essa definição portátil de DEFER/IS é a forma recomendada de obter execução vetorizada, pois depende apenas de CREATE, DOES>, ', >BODY, EXECUTE e POSTPONE.]

## Resumo

Neste capítulo, examinamos os compromissos entre usar a pilha e usar variáveis e outras estruturas de dados. Usar a pilha é preferível para testes e reutilização, mas valores demais manipulados na pilha por uma única definição prejudicam a legibilidade e a facilidade de escrita.

Também exploramos técnicas para salvar e restaurar estruturas de dados e concluímos com um estudo da execução vetorizada usando DOER/MAKE.

## Referências

[1] Michael Ham, “Why Novices Use So Many Variables,” *Forth Dimensions*, vol. 5, nº 4, novembro/dezembro de 1983.

[2] Daniel Slater, “A State Space Approach to Robotics,” *The Journal of Forth Application and Research*, 1, 1 (setembro de 1983), 17.

# Oito — Minimizando estruturas de controle

As estruturas de controle não são tão importantes em Forth quanto são em outras linguagens. Os programadores Forth tendem a escrever aplicações muito complexas em termos de palavras curtas, sem muita ênfase em construções IF THEN.

Há várias técnicas para minimizar estruturas de controle. Elas incluem:

- computar ou calcular
- esconder condicionais por meio de refatoração
- usar saídas estruturadas
- vetorizar
- reprojetar.

Neste capítulo, examinaremos essas técnicas para simplificar e eliminar estruturas de controle do seu código.

## O que há de tão ruim nas estruturas de controle?

Antes de começarmos a desfiar nossa lista de dicas, vamos fazer uma pausa para examinar por que as condicionais devem ser evitadas, para começar.

O uso de estruturas condicionais acrescenta complexidade ao seu código. Quanto mais complexo for o seu código, mais difícil será lê-lo e mantê-lo. Quanto mais peças uma máquina tiver, maiores serão suas chances de quebrar. E mais difícil será para alguém consertá-la.

Moore conta esta história:

> Recentemente voltei a uma empresa para a qual tínhamos feito algum trabalho vários anos antes. Eles me chamaram porque o programa deles agora tem cinco anos e ficou muito complicado. Eles tiveram programadores entrando e remendando as coisas, acrescentando variáveis de estado e condicionais. Cada instrução de que me lembro ser uma coisa simples cinco anos atrás agora ficou muito complicada. “Se isto, senão se isto, senão se isto”... e então a coisa simples.
>
> Lendo aquela instrução agora, é impossível para mim descobrir o que ela está fazendo e por quê. Eu teria de lembrar o que cada variável indicava, por que ela era relevante neste caso, e então o que estava acontecendo como consequência disso — ou não acontecendo.
>
> Começou inocentemente. Eles tinham um caso especial com o qual precisavam se preocupar. Para lidar com esse caso especial, colocaram uma condicional em um lugar. Depois descobriram que também precisavam de uma aqui, e aqui. E então mais algumas.
>
> Cada passo incremental acrescentou apenas um pouco de confusão ao programa. Como eram os programadores, estavam bem por dentro.
>
> O resultado líquido foi desastroso. No fim, eles tinham meia dúzia de sinalizadores. Teste este, reinicie aquele, defina aquele outro, e assim por diante. Como resultado dessa condição, você sabia que tinha outras condições vindo, com as quais precisava ficar atento. Eles criaram o equivalente lógico de código espaguete, apesar da oportunidade de um programa estruturado.
>
> A complexidade foi muito além do que eles jamais haviam pretendido. Mas eles tinham se comprometido a seguir por esse caminho e perderam a solução simples que teria tornado tudo desnecessário — ter duas palavras em vez de uma. Você diz GO ou diz PRETEND.
>
> Na maioria das aplicações, há notavelmente poucas vezes em que você precisa testar a condição. Por exemplo, em um videogame, você não diz realmente “Se ele apertar o Botão A, então faça isto; se ele apertar o Botão B, então faça outra coisa”. Você não passa por esse tipo de lógica.
>
> Se ele aperta o botão, você faz alguma coisa. O que você faz está associado ao botão, não à lógica.
>
> As condicionais não são ruins em si mesmas — são uma construção essencial. Mas um programa com muitas condicionais é desajeitado e ilegível. Tudo o que você pode fazer é questionar cada uma. Cada condicional deve fazer você perguntar: “O que estou fazendo de errado?”
>
> O que você está tentando fazer com a condicional pode ser feito de uma maneira diferente. As consequências de longo prazo da maneira diferente são preferíveis às consequências de longo prazo da condicional.

Antes de introduzirmos algumas técnicas detalhadas, vamos olhar três abordagens ao uso de condicionais em um exemplo particular. A Figura 8.1, a Figura 8.2 e a Figura 8.3 ilustram três versões de um projeto para um caixa eletrônico automático.

O primeiro exemplo vem direto da Escola para Programadores Estruturados. A lógica da aplicação depende do aninhamento correto das instruções IF.

Fácil de ler? Diga-me sob qual condição o cartão do usuário é engolido. Para responder, você tem de contar os ELSEs a partir do fim e combiná-los com o mesmo número de IFs a partir do início, ou usar uma régua.

A segunda versão, Figura 8.2, mostra a melhoria que o uso de muitos procedimentos pequenos e nomeados pode ter sobre a legibilidade. O cartão do usuário é engolido se o proprietário não for válido.

**Figura 8.1: A abordagem estruturada.**

```text
AUTOMATIC-TELLER

IF card is valid DO
    IF card owner is valid DO
       IF request withdrawal DO
          IF authorization code is valid DO
             query for amount
             IF request ≤ current balance DO
                IF withdrawal ≤ available cash DO
                   vend currency
                   debit account
                ELSE
                   message
                   terminate session
             ELSE
                message
                terminate session
          ELSE
             message
             terminate session
       ELSE
          IF authorization code is valid DO
             query for amount
             accept envelope through hatch
             credit account
          ELSE
             message
             terminate session
    ELSE
       eat card
ELSE
    message
END
```

Mas mesmo com essa melhoria, o projeto de cada palavra depende completamente da sequência em que os testes devem ser realizados. O procedimento supostamente de nível “mais alto” é sobrecarregado com a eliminação do pior caso, o tipo de evento mais trivial. E cada teste se torna responsável por invocar o próximo teste.

A terceira versão chega mais perto da promessa do Forth. A palavra de nível mais alto expressa exatamente o que está acontecendo conceitualmente, mostrando apenas o caminho principal. Cada uma das palavras subordinadas tem sua própria saída de erro, sem poluir a leitura da palavra principal. Um teste não precisa invocar o próximo teste.

Além disso, TRANSACT é projetado em torno do fato de que o usuário fará solicitações apertando botões em um teclado. Nenhuma condição é necessária. Um botão iniciará um saque, outro um depósito. Essa abordagem acomoda prontamente mudanças de projeto posteriores, como a adição de um recurso para transferir fundos. (E essa abordagem não se torna, com isso, dependente de hardware.

**Figura 8.2: Aninhando condicionais dentro de procedimentos nomeados.**

```text
AUTOMATIC-TELLER

PROCEDURE READ-CARD
     IF card is readable THEN         CHECK-OWNER
          ELSE eject card END

PROCEDURE CHECK-OWNER
     IF owner is valid THEN       CHECK-CODE
          ELSE eat card END

PROCEDURE CHECK-CODE
     IF code entered matches owner THEN           TRANSACT
          ELSE message, terminate session         END

PROCEDURE TRANSACT
     IF requests withdrawal    THEN    WITHDRAW
          ELSE DEPOSIT END

PROCEDURE WITHDRAW
     Query
     If request ≤ current balance        THEN   DISBURSE     END

PROCEDURE DISBURSE
     IF disbursement ≤ available cash       THEN
           vend currency
           debit account
         ELSE message END

PROCEDURE DEPOSIT
     accept envelope
     credit account
```

Os detalhes da interface com o teclado podem ficar escondidos dentro do léxico do teclado, READ-BUTTON e BUTTON.)

É claro que o Forth permitirá que você tome qualquer uma das três abordagens. Qual você prefere?

## Como eliminar estruturas de controle

Nesta seção, estudaremos numerosas técnicas para simplificar ou evitar condicionais. A maioria delas produzirá código mais legível, mais fácil de manter e mais eficiente. Algumas das técnicas produzem código mais eficiente, mas nem sempre tão legível. Lembre-se, portanto: nem todas as dicas serão aplicáveis em todas as situações.

**Figura 8.3: Refatorando e/ou eliminando condicionais.**

```forth
AUTOMATIC-TELLER

: RUN
        READ-CARD   CHECK-OWNER      CHECK-CODE        TRANSACT    ;

: READ-CARD
     valid code sequence NOT readable             IF     eject card      QUIT
        THEN ;

: CHECK-OWNER
     owner is NOT valid         IF   eat card     QUIT        THEN ;

: CHECK-CODE
     code entered MISmatches owner's code                IF    message   QUIT
        THEN ;

: READ-BUTTON ( -- adr-of-button's-function)
     ( device-dependent primitive) ;

: TRANSACT
     READ-BUTTON      EXECUTE ;

1 BUTTON WITHDRAW

2 BUTTON DEPOSIT

: WITHDRAW
     Query
     request ≤ current balance          IF   DISBURSE          THEN ;

: DISBURSE
     disbursement ≤ available cash           IF
             vend currency
             debit account
           ELSE message THEN ;

: DEPOSIT
     accept envelope
     credit account ;
```

### Usando o dicionário

> **Dica 8.1**
>
> Dê a cada função sua própria definição.

Ao usar o dicionário Forth adequadamente, não estamos realmente eliminando condicionais; estamos apenas fatorando-as para fora do código da nossa aplicação. O dicionário Forth é uma gigantesca instrução *case* de cadeias de caracteres. As funções de correspondência e execução estão escondidas dentro do sistema Forth.

Moore:

> No meu pacote de contabilidade, se você recebe um cheque de alguém, digita o valor, o número do cheque, a palavra FROM e o nome da pessoa:
>
> ```forth
> 200.00 127 FROM ALLIED
> ```
>
> A palavra FROM cuida dessa situação. Se você quer faturar alguém, digita o valor, o número da fatura, a palavra BILL e o nome da pessoa:
>
> ```forth
> 1000.00 280 BILL TECHNITECH
> ```
>
> ... Uma palavra para cada situação. O dicionário está tomando a decisão.

Essa noção permeia o próprio Forth. Para somar um par de números de comprimento simples, usamos o comando +. Para somar um par de números de comprimento duplo, usamos o comando D+. Uma abordagem menos eficiente e mais complexa seria um único comando que de algum modo “sabe” que tipo de números está sendo somado.

O Forth é eficiente porque todas essas palavras — FROM e BILL e + e D+ — podem ser implementadas sem nenhuma necessidade de teste e desvio.

> **Dica 8.2**
>
> Use palavras burras.

Isso não é conselho para roteiristas de TV. É outra instância de usar o dicionário. Uma palavra “burra” é aquela que não depende de estado, mas, em vez disso, tem o mesmo comportamento o tempo todo (“referencialmente transparente”).

Uma palavra burra é inequívoca e, portanto, mais confiável.

Algumas palavras comuns do Forth têm sido fonte de controvérsia recentemente sobre essa questão. Uma dessas palavras é ." , que imprime uma cadeia de caracteres. Em sua forma mais simples, ela só é permitida dentro de uma definição de dois-pontos:

```forth
: TEST     ." THIS IS A STRING " ;
```

Na verdade, essa versão da palavra não imprime uma cadeia de caracteres. Ela compila uma cadeia de caracteres, junto com o endereço de outra definição que faz a impressão em tempo de execução.

Essa é a versão burra da palavra. Se você a usar fora de uma definição de dois-pontos, ela compilará inutilmente a cadeia de caracteres, nada do que um iniciante poderia esperar.

Para resolver esse problema, o modelo FIG acrescentou um teste dentro de ." que determinava se o sistema estava correntemente compilando ou interpretando. No primeiro caso, ." compilaria a cadeia de caracteres e o endereço das primitivas; no segundo caso, ela a exibiria com TYPE.

." tornou-se duas palavras completamente diferentes alojadas juntas em uma definição com uma estrutura IF ELSE THEN. O sinalizador que indica se o Forth está compilando ou interpretando chama-se STATE. Como o ." depende de STATE, diz-se que ele é “dependente de STATE”, literalmente. [No MCS-FORTH, STATE é a variável que distingue compilação de interpretação, como no padrão.]

O comando parecia se comportar da mesma forma dentro e fora de uma definição de dois-pontos. Essa duplicidade se mostrou útil em introduções de uma tarde ao Forth, mas o estudante sério logo aprendeu que há mais do que isso.

Suponha que uma estudante queira escrever uma nova palavra chamada B." (de “bright-dot-quote”) para exibir uma cadeia de caracteres em caracteres brilhantes em sua tela, para ser usada assim:

```forth
." INSERT DISK IN "        B." LEFT "     ." DRIVE "
```

Ela poderia esperar definir B." como

```forth
: B."     BRIGHT     ."   NORMAL ;
```

isto é, mudar o modo de vídeo para brilhante, imprimir a cadeia de caracteres e depois reiniciar o modo para normal.

Ela tenta. Imediatamente a ilusão é destruída; o engano é revelado; a definição não funcionará.

Para resolver o problema dela, a programadora terá de estudar a definição de (.") em seu próprio sistema. Não vou me desviar aqui explicando como (.") funciona — meu ponto é que a esperteza não é tudo o que parece ser.

Aliás, há uma abordagem sintática diferente para o problema da nossa estudante, uma que não requer ter duas palavras separadas, ." e B.", para imprimir cadeias de caracteres. Mude o (.") do sistema para que ele sempre defina o modo como normal depois de exibir, mesmo que ele já seja normal na maior parte do tempo. Com essa sintaxe, a programadora precisa apenas preceder a cadeia de caracteres enfatizada com a simples palavra BRIGHT.

```forth
." INSERT DISK IN "        BRIGHT ." LEFT "       ." DRIVE "
```

O Padrão de 83 agora especifica um ." burro e, para aqueles casos em que uma versão interpretativa é desejada, a nova palavra .( foi acrescentada. Felizmente, nesse novo padrão estamos usando o dicionário para tomar uma decisão tendo duas palavras separadas.

A palavra ' (apóstrofo) tem uma história semelhante. Ela era dependente de STATE no fig-Forth e agora é burra no Padrão de 83. O apóstrofo compartilha com o ponto-aspas a característica de que um programador poderia querer reutilizar qualquer uma dessas palavras em uma definição de nível mais alto e fazê-las se comportar da mesma forma que normalmente se comportam.

> **Dica 8.3**
>
> As palavras não devem depender de STATE se um programador algum dia puder querer invocá-las de dentro de uma definição de nível mais alto e esperar que elas se comportem como se comportam interpretativamente.

ASCII funciona bem como uma palavra dependente de STATE, e MAKE também. (Veja o Apêndice C.)

### Aninhando e combinando condicionais

> **Dica 8.4**
>
> Não teste algo que já foi excluído.

Pegue este exemplo, por favor:

```forth
: PROCESS-KEY
   key dup LEFT-ARROW =            IF CURSOR-LEFT THEN
        dup RIGHT-ARROW =          IF CURSOR-RIGHT THEN
        dup UP-ARROW    =          IF CURSOR-UP    THEN
             DOWN-ARROW =          IF CURSOR-DOWN THEN ;
```

Essa versão é ineficiente porque todos os quatro testes devem ser feitos independentemente do resultado de qualquer um deles. Se a tecla apertada foi a tecla de seta para a esquerda, não há necessidade de verificar se foi alguma outra tecla.

Em vez disso, você pode aninhar as condicionais, assim:

```forth
: PROCESS-KEY
   key dup LEFT-ARROW =            IF CURSOR-LEFT ELSE
        dup RIGHT-ARROW =          IF CURSOR-RIGHT ELSE
        dup UP-ARROW    =          IF CURSOR-UP    ELSE
                                      CURSOR-DOWN
              THEN THEN THEN      drop ;
```

[No MCS-FORTH, KEY lê o teclado do MC-1000; os códigos das setas são os da aplicação.]

> **Dica 8.5**
>
> Combine booleanos de peso semelhante.

Muitas instâncias de estruturas IF THEN duplamente aninhadas podem ser simplificadas combinando os sinalizadores com operadores lógicos antes de tomar a decisão. Eis um teste duplamente aninhado:

```forth
: ?PLAY   SATURDAY? IF WORK FINISHED? IF
     GO PARTY THEN THEN ;
```

O código acima usa IFs aninhados para garantir que é sábado e que as tarefas estão feitas antes de cair na festa. Em vez disso, vamos combinar as condições logicamente e tomar uma única decisão:

```forth
: ?PLAY   SATURDAY?        WORK FINISHED? and       IF
   GO PARTY THEN ;
```

É mais simples e mais legível.

A situação do “ou” lógico, quando implementada com IF THENs, é ainda mais desajeitada:

```forth
: ?RISE    PHONE RINGS? IF UP GET THEN
     ALARM-CLOCK RINGS? IF UP GET THEN ;
```

Isso é escrito de forma muito mais elegante como

```forth
: ?RISE     PHONE RINGS?       ALARM RINGS? or       IF    UP GET THEN ;
```

Uma exceção a essa regra surge quando a penalidade de velocidade por verificar algumas das condições é grande demais.

Poderíamos escrever

```forth
: ?CHOW-MEIN   BEAN-SPROUTS? CHOW-MEIN RECIPE?                   and IF
   CHOW-MEIN PREPARE THEN ;
```

Mas suponha que vai levar muito tempo para vasculhar nosso arquivo de receitas para ver se há alguma coisa sobre chow mein. Obviamente não há sentido em empreender a busca se não tivermos brotos de feijão na geladeira. Seria mais eficiente escrever

```forth
: ?CHOW-MEIN   BEAN-SPROUTS? IF CHOW-MEIN RECIPE? IF
   CHOW-MEIN PREPARE THEN   THEN ;
```

Não nos damos ao trabalho de procurar a receita se não houver brotos.

Outra exceção surge se qualquer termo provavelmente não for verdadeiro. Eliminando tal condição primeiro, você evita ter de tentar as outras condições.

> **Dica 8.6**
>
> Quando múltiplas condições tiverem pesos diferentes (em probabilidade ou tempo de cálculo), aninhe as condicionais com o termo que tem menor probabilidade de ser verdadeiro ou é mais fácil de calcular por fora.

Tentar melhorar o desempenho dessa forma é mais difícil com a construção OR. Por exemplo, na definição

```forth
: ?RISE     PHONE RINGS?       ALARM RINGS? or       IF    UP GET THEN ;
```

estamos testando o telefone e o despertador, mesmo que apenas um deles precise tocar para nos levantarmos. Agora suponha que fosse muito mais difícil determinar que o despertador estava tocando. Poderíamos escrever

```forth
: ?RISE   PHONE RINGS? IF UP GET ELSE
   ALARM-CLOCK RINGS? IF UP GET THEN THEN                  ;
```

Se a primeira condição for verdadeira, não desperdiçamos tempo avaliando a segunda. Temos de nos levantar para atender o telefone de qualquer maneira.

A repetição de UP GET é feia — nada tão legível quanto a solução usando OR — mas em alguns casos desejável.

### Escolhendo estruturas de controle

> **Dica 8.7**
>
> O código mais elegante é aquele que mais de perto corresponde ao problema. Escolha a estrutura de controle que mais de perto corresponde ao problema de fluxo de controle.

#### Instruções *case*

Uma classe particular de problema envolve selecionar um de vários caminhos possíveis de execução de acordo com um argumento numérico. Por exemplo, queremos que a palavra .SUIT receba um número que represente um naipe de cartas de baralho, de 0 a 3, e exiba o nome do naipe. Poderíamos definir essa palavra usando IF ELSE THENs aninhados, assim:

```forth
: .SUIT ( suit -- )
  dup 0= IF ." HEARTS "    ELSE
  dup 1 = IF ." SPADES "   ELSE
  dup 2 = IF ." DIAMONDS " ELSE
              ." CLUBS "
  THEN THEN THEN drop ;
```

Podemos resolver esse problema de forma mais elegante usando uma “instrução *case*”.

Eis a mesma definição, reescrita usando o formato da “instrução *case* de Eaker”, nomeada em homenagem ao Dr. Charles E. Eaker, o cavalheiro que a propôs [1].

```forth
: .SUIT ( suit -- )
  CASE
  0 OF   ." HEARTS "          ENDOF
  1 OF   ." SPADES "          ENDOF
  2 OF   ." DIAMONDS "        ENDOF
  3 OF   ." CLUBS "           ENDOF        ENDCASE ;
```

[No MCS-FORTH, CASE/OF/ENDOF/ENDCASE podem ser acrescentados como palavras de compilação da aplicação, se desejados.]

O valor da instrução *case* está exclusivamente em sua legibilidade e facilidade de escrita. Não há melhoria de eficiência nem em memória de objeto nem em velocidade de execução. Na verdade, a instrução *case* compila muito do mesmo código que as instruções IF THEN aninhadas. Uma instrução *case* é um bom exemplo de fatoração em tempo de compilação.

Todos os sistemas Forth devem incluir tal instrução *case*? Isso é uma questão de controvérsia. O problema é duplo. Primeiro, as instâncias em que uma instrução *case* é realmente necessária são raras — raras o bastante para questionar seu valor. Se houver apenas alguns casos, uma construção IF ELSE THEN aninhada funcionará tão bem, embora talvez não tão legivelmente. Se houver muitos casos, uma tabela de decisão é mais flexível.

Segundo, muitos problemas semelhantes a *case* não são bem apropriados para a estrutura *case*. A instrução *case* de Eaker supõe que você está testando igualdade contra um número na pilha. No caso de .SUIT, temos inteiros contíguos de zero a três. É mais eficiente usar o inteiro para calcular um deslocamento e saltar diretamente para o código certo.

No caso do nosso Tiny Editor, mais adiante neste capítulo, temos não uma, mas duas dimensões de possibilidades. A instrução *case* também não corresponde a esse problema.

Pessoalmente, considero a instrução *case* uma solução elegante para um problema mal orientado: tentar uma expressão algorítmica daquilo que é mais apropriadamente descrito em uma tabela de decisão.

Uma instrução *case* deve fazer parte da aplicação quando útil, mas não fazer parte do sistema.

#### Estruturas de laço

A estrutura de laço certa pode eliminar condicionais extras.

Moore:

> Muitas vezes as condicionais são usadas para sair de laços. Esse uso particular pode ser evitado tendo laços com múltiplos pontos de saída.
>
> Este é um tópico vivo, por causa da construção de múltiplos WHILE que está no polyForth, mas ainda não percolou até o Forth de 83. É uma maneira simples de definir múltiplos WHILEs no mesmo REPEAT.
>
> Também Dean Sanderson [da Forth, Inc.] inventou uma nova construção que introduz dois pontos de saída em um DO LOOP. Dada essa construção, você terá menos testes. Muito frequentemente deixo um valor de verdade na pilha e, se estou deixando um laço cedo, mudo o valor de verdade para me lembrar de que deixei o laço cedo. Então, mais tarde, terei um IF para ver se deixei o laço cedo, e isso é simplesmente desajeitado.
>
> Uma vez que você tomou uma decisão, não deveria ter de tomá-la novamente. Com as construções de laço adequadas, você não precisará se lembrar de onde veio, então mais condicionais desaparecerão.
>
> Isso não é completamente popular porque é um tanto não estruturado. Ou talvez seja elaboradamente estruturado. O valor é que você obtém programas mais simples. E não custa nada.

De fato, este é um tópico vivo. No momento desta escrita, é cedo demais para fazer quaisquer propostas específicas para novas construções de laço. Verifique a documentação do seu sistema para ver o que ele oferece em termos de estruturas de laço exóticas. Ou, dependendo das necessidades da sua aplicação, considere acrescentar suas próprias construções condicionais. Não é tão difícil em Forth.

Nem sequer tenho certeza se esse uso de múltiplas saídas não viola a doutrina da programação estruturada. Em um laço BEGIN WHILE REPEAT com múltiplos WHILEs, todas as saídas levam você a um ponto comum de “continuação”: o REPEAT.

Mas com a construção de Sanderson, você pode sair do laço saltando para além do fim do laço, continuando em um ELSE. Há dois pontos possíveis de “continuação”.

Isso é “menos estruturado”, se nos for permitido dizer isso. E, no entanto, a definição sempre concluirá em seu ponto e vírgula e retornará à palavra que a invocou. Nesse sentido, ela é bem estruturada; o módulo tem um ponto de entrada e um ponto de saída.

Quando você quer executar código especial apenas se não deixou o laço prematuramente, essa abordagem parece a estrutura mais natural a usar. (Veremos um exemplo disso em uma seção posterior, “Usando saídas estruturadas”.)

> **Dica 8.8**
>
> Favoreça contagens em vez de terminadores.

O Forth trata cadeias de caracteres salvando o comprimento da cadeia no primeiro byte. Isso torna mais fácil exibir, mover ou fazer praticamente qualquer coisa com a cadeia. Com o endereço e a contagem na pilha, a definição de TYPE pode ser codificada:

```forth
: type    ( a #)    over + swap DO      i c@ emit     LOOP ;
```

(Embora TYPE realmente devesse ser escrito em código de máquina.)

Essa definição não usa nenhuma condicional explícita. LOOP na verdade esconde a condicional, uma vez que cada laço verifica o índice e retorna a DO se ele ainda não tiver atingido o limite.

Se um delimitador fosse usado, digamos o nulo ASCII (zero), a definição teria de ser escrita:

```forth
: type ( a) BEGIN dup c@           ?dup WHILE     emit   1+
   REPEAT drop ;
```

Um teste extra é necessário em cada passagem do laço. (WHILE é um operador condicional.)

Nota de otimização: o uso de ?DUP nessa solução é caro em termos de tempo porque contém uma decisão extra em si mesmo. Uma definição mais rápida seria:

```forth
: type ( a) BEGIN dup c@           dup WHILE emit 1+
    REPEAT 2drop ;
```

O Padrão de 83 aplicou esse princípio a INTERPRET, que agora aceita uma contagem em vez de procurar um terminador.

O outro lado dessa moeda são certas estruturas de dados em que é mais fácil ligar as estruturas juntas. Cada registro aponta para o próximo (ou anterior) registro. O último (ou primeiro) registro na cadeia pode ser indicado com um zero em seu campo de ligação.

Se você tem um campo de ligação, tem de buscá-lo de qualquer maneira. Você pode muito bem testar zero. Você não precisa manter um contador de quantos registros há.

Se você decrementa um contador para decidir se deve terminar, está criando mais trabalho para si mesmo. (Essa é a técnica usada para implementar o dicionário do Forth como uma lista ligada.)

### Calculando resultados

> **Dica 8.9**
>
> Não decida, calcule.

Muitas vezes as estruturas de controle condicionais são aplicadas erroneamente a situações em que a diferença de resultado decorre de uma diferença de números. Se números estão envolvidos, podemos calculá-los. (No Capítulo Quatro, veja a seção chamada “Cálculos vs. estruturas de dados vs. lógica”.)

> **Dica 8.10**
>
> Use booleanos como valores híbridos.

Este é um corolário fascinante da dica anterior, “Não decida, calcule”. A ideia é que os booleanos, que o computador representa como números, podem ser usados eficientemente para efetuar decisões numéricas. Eis um exemplo, encontrado em muitos sistemas Forth:

```forth
: s>d ( n -- d) \ sign extend s to d
     dup 0< IF -1 ELSE 0 THEN ;
```

(O propósito dessa definição é converter um número de comprimento simples para comprimento duplo. Um número de comprimento duplo é representado como dois valores de 16 bits na pilha, a parte de ordem alta no topo. Converter um inteiro positivo para comprimento duplo significa meramente acrescentar um zero à pilha, para representar sua parte de ordem alta. Mas converter um inteiro negativo para comprimento duplo requer “extensão de sinal”; isto é, a parte de ordem alta deve ser todos uns.)

A definição acima testa se o número de comprimento simples é negativo. Se for, ela empurra um menos um para a pilha; caso contrário, um zero. Mas observe que o resultado é meramente aritmético; não há mudança no processo. Podemos tirar vantagem desse fato usando o próprio booleano:

```forth
: s>d ( n -- d)          \ sign extend s to d
     dup 0< ;
```

Essa versão empurra um zero ou menos um para a pilha sem um momento de (in)decisão.

(Em sistemas pré-1983, a definição seria:

```forth
: s>d ( n -- d) \ sign extend s to d
     dup 0< negate ;
```

Veja o Apêndice C.)

Podemos fazer ainda mais com “valores híbridos”:

> **Dica 8.11**
>
> Para efetuar uma decisão com um resultado numérico, use AND.

No caso de uma decisão que produz zero ou um “n” não zero, a frase tradicional

```forth
( ? ) IF         n    ELSE    0    THEN
```

é equivalente à instrução mais simples

```forth
( ? )       n and
```

Novamente, o segredo é que “verdadeiro” é representado por −1 (todos uns) nos sistemas Forth de 83. Fazer AND de “n” com o sinalizador produzirá “n” (todos os bits intactos) ou “0” (todos os bits limpos).

Para reafirmar com um exemplo:

```forth
( ? )       IF       200   ELSE    0     THEN
```

é o mesmo que

```forth
( ? )       200 and
```

Dê uma olhada neste exemplo:

```forth
n     a b <      IF    45 +       THEN
```

Essa frase ou soma 45 a “n” ou não soma, dependendo dos tamanhos relativos de “a” e “b”. Como “somar 45 ou não” é o mesmo que “somar 45 ou somar 0”, a diferença entre os dois resultados é puramente numérica. Podemos nos livrar de uma decisão e simplesmente computar:

```forth
n     a b <      45 and       +
```

Moore:

> O “45 AND” é mais rápido do que o IF e certamente mais gracioso. É mais simples. Se você formar o hábito de procurar instâncias em que está calculando este valor a partir daquele valor, então geralmente, fazendo aritmética sobre a lógica, você obtém o mesmo resultado de forma mais limpa.
>
> Não sei como você chama isso. Não tem terminologia; é meramente fazer aritmética com valores de verdade. Mas é perfeitamente válido, e algum dia a álgebra booleana e as expressões aritméticas o acomodarão.
>
> Em livros, você frequentemente vê muitas aproximações lineares por partes que falham em expressar as coisas claramente. Por exemplo, a expressão

```text
x = 0 para t < 0
x = 1 para t ≥ 0
```

> Isso seria equivalente a

```forth
t   0<   1 and
```

> como uma única expressão, não uma expressão por partes.

Chamo esses sinalizadores de “valores híbridos” porque são booleanos (valores de verdade) sendo aplicados como dados (valores numéricos). Além disso, não sei como mais chamá-los.

Podemos eliminar cláusulas ELSE numéricas também (onde ambos os resultados são não zero), fatorando a diferença entre os dois resultados. Por exemplo,

```forth
: STEPPERS       'TESTING? @     IF 150 ELSE 151         THEN   load ;
```

pode ser simplificado para

```forth
: STEPPERS        150   'TESTING? @      1 and +       load ;
```

Essa abordagem funciona aqui porque conceitualmente queremos ou carregar a Tela 150 ou, se testando, a próxima tela depois dela. [No MCS-FORTH, leia-se “tela” como a unidade de fonte carregável do sistema; o cálculo do número a carregar é o mesmo.]

#### Uma nota sobre truques

Esse tipo de abordagem é frequentemente rotulado de “truque”. Na indústria de computação em geral, os truques têm má reputação.

Um truque é simplesmente tirar vantagem de certas propriedades de operação. Truques são usados amplamente em aplicações de engenharia. Chaminés eliminam fumaça tirando vantagem do fato de que o calor sobe. Pneus de automóvel fornecem tração tirando vantagem da gravidade.

Unidades Lógicas Aritméticas (ALUs) tiram vantagem do fato de que subtrair um número é o mesmo que somar seu complemento de dois.

Esses truques permitem projetos mais simples e mais eficientes. O que justifica seu uso é que as suposições certamente permanecerão verdadeiras.

O uso de truques se torna perigoso quando um truque depende de algo propenso a mudar, ou quando aquilo de que ele depende não está protegido por ocultação de informação.

Além disso, os truques se tornam difíceis de ler quando as suposições nas quais se baseiam não são compreendidas ou explicadas. No caso de substituir condicionais por AND, uma vez que essa técnica se torne parte do vocabulário de cada programador, o código pode se tornar mais legível. No caso de um truque que é específico de uma aplicação específica, como a ordem em que os dados estão dispostos em uma tabela, a listagem deve documentar claramente a suposição usada pelo truque.

> **Dica 8.12**
>
> Use MIN e MAX para limitar.

Suponha que queremos decrementar o conteúdo da variável VALUE, mas não queremos que o valor fique abaixo de zero:

```forth
-1 Value +!      Value @     -1 = IF   0 Value !      THEN
```

Isso é escrito de forma mais simples:

```forth
Value @     1-   0 max      Value !
```

Nesse caso, a condicional é fatorada dentro da palavra MAX.

### Usando tabelas de decisão

> **Dica 8.13**
>
> Use tabelas de decisão.

Introduzimos essas no Capítulo Dois. Uma tabela de decisão é uma estrutura que contém dados (uma “tabela de dados”) ou endereços de funções (uma “tabela de funções”) dispostos de acordo com qualquer número de dimensões. Cada dimensão representa todos os estados possíveis e mutuamente exclusivos de um aspecto particular do problema. Na interseção dos estados “verdadeiros” de cada dimensão está o elemento desejado: o dado ou a função a ser realizada.

Uma tabela de decisão é claramente uma escolha melhor do que uma estrutura condicional quando o problema tem múltiplas dimensões.

#### Tabela de dados unidimensional

Eis um exemplo de uma tabela de dados simples e unidimensional. Nossa aplicação tem um sinalizador chamado 'FREEWAY?, que é verdadeiro quando estamos nos referindo a rodovias, falso quando estamos nos referindo a ruas da cidade.

Vamos construir a palavra SPEED-LIMIT, que retorna o limite de velocidade dependendo do estado corrente. Usando IF THEN, escreveríamos:

```forth
: SPEED-LIMIT ( -- speed-limit)
     'FREEWAY? @ IF 55 ELSE 25               THEN ;
```

Poderíamos eliminar o IF THEN usando um valor híbrido com AND:

```forth
: SPEED-LIMIT        25     'FREEWAY? @   30 and + ;
```

Mas essa abordagem não corresponde ao nosso modelo conceitual do problema e, portanto, não é muito legível.

Vamos tentar uma tabela de dados. Essa é uma tabela unidimensional, com apenas dois elementos, então não há muito nela:

```forth
Create LIMITS        25 ,    55 ,
```

A palavra SPEED-LIMIT? agora deve aplicar o booleano para deslocar para dentro da tabela de dados:

```forth
: SPEED-LIMIT ( -- speed-limit)
     LIMITS 'FREEWAY? @ 2 and +              @ ;
```

[No MCS-FORTH, com célula de 16 bits, o deslocamento de uma célula é 2, como no exemplo.]

Ganhamos alguma coisa em relação à abordagem IF THEN? Provavelmente não, com um problema tão simples.

O que fizemos, porém, foi fatorar o processo de tomada de decisão para fora dos próprios dados. Isso se torna mais econômico quando temos mais de um conjunto de dados relacionado à mesma decisão. Suponha que também tivéssemos

```forth
Create #LANES       4 ,   10 ,
```

representando o número de faixas em uma rua da cidade e em uma rodovia. Podemos usar código idêntico para computar o número corrente de faixas:

```forth
: #LANES? ( -- #lanes)
     #LANES 'FREEWAY? @          2 and   +   @ ;
```

Aplicando técnicas de fatoração, simplificamos isso para:

```forth
: ROAD ( for-freeway for-city ) Create , ,
     DOES> ( -- data ) 'FREEWAY? @ 2 and +             @ ;
55 25 ROAD SPEED-LIMIT?
10 4 ROAD #LANES?
```

Outro exemplo da tabela de dados unidimensional é a “supercadeia” (*Starting Forth*, Capítulo Dez).

#### Tabela de dados bidimensional

No Capítulo Dois, apresentamos um problema de tarifa telefônica. A Figura 8.4 dá uma solução ao problema, usando uma estrutura de dados bidimensional.

Nesse problema, cada dimensão da tabela de dados consiste em três estados mutuamente exclusivos. Portanto, um simples booleano (verdadeiro/falso) é inadequado. Cada dimensão desse problema é implementada de uma maneira diferente.

A tarifa corrente, que depende da hora do dia, é armazenada como um endereço, representando uma das três subtabelas de estrutura de tarifas. Podemos dizer

```forth
FULL RATE !
```

ou

```forth
LOWER RATE !
```

etc.

**Figura 8.4: Uma solução para o problema da tarifa telefônica.**

```forth
                              Screen # 103
 0 \ Telephone rates                                                      03/30/84
 1 Create FULL      30 , 20 , 12 ,
 2 Create LOWER     22 , 15 , 10 ,
 3 Create LOWEST    12 , 9 , 6 ,
 4 Variable RATE    \ points to FULL, LOWER or LOWEST
 5                  \ depending on time of day
 6 FULL RATE !   \ for instance
 7 : CHARGE    ( o -- ) Create ,
 8    DOES> ( -- rate ) @ RATE @ + @ ;
 9 0 CHARGE 1MINUTE    \ rate for first minute
10 2 CHARGE +MINUTES   \ rate for each additional minute
11 4 CHARGE /MILES     \ rate per each 100 miles
                            Screen # 104
0 \ Telephone rates                                     03/30/84
1 Variable OPERATOR?  \ 90 if operator assisted; else 0
2 Variable #MILES  \ hundreds of miles
3 : ?ASSISTANCE  ( direct-dial charge -- total charge)
4    OPERATOR? @ + ;
5 : MILEAGE  ( -- charge ) #MILES @ /MILES * ;
6 : FIRST  ( -- charge ) 1MINUTE ?ASSISTANCE MILEAGE + ;
7 : ADDITIONAL  ( -- charge) +MINUTES MILEAGE + ;
8 : TOTAL ( #minutes -- total charge)
9    1- ADDITIONAL * FIRST + ;
```

A cobrança corrente, seja primeiro minuto, minuto adicional ou por milha, é expressa como um deslocamento para dentro da tabela (0, 2 ou 4).

Uma nota de otimização: implementamos a tabela bidimensional como um conjunto de três tabelas unidimensionais, cada uma apontada por RATE. Essa abordagem elimina a necessidade de uma multiplicação que, de outra forma, seria necessária para implementar uma estrutura bidimensional. A multiplicação pode ser proibitivamente lenta em certos casos.

#### Tabela de decisão bidimensional

Voltaremos ao nosso exemplo do Tiny Editor no Capítulo Três para ilustrar uma tabela de decisão bidimensional.

Na Figura 8.5, estamos construindo uma tabela de funções a serem realizadas quando várias teclas são apertadas. O efeito é semelhante ao de uma instrução *case*, mas há dois modos, Modo Normal e Modo de Inserção. Cada tecla tem um comportamento diferente dependendo do modo corrente.

A primeira tela implementa a mudança dos modos. Se invocarmos

```forth
NORMAL MODE# !
```

entraremos no Modo Normal.

```forth
INSERTING MODE# !
```

entra no Modo de Inserção.

A próxima tela constrói a tabela de funções, chamada FUNCTIONS. A tabela consiste no valor ASCII de uma tecla seguido pelo endereço da rotina a ser realizada quando em Modo Normal, seguido pelo endereço da rotina a ser realizada quando em Modo de Inserção, quando aquela tecla é apertada. Depois vem a segunda tecla, seguida pelo próximo par de endereços, e assim por diante.

Na terceira tela, a palavra 'FUNCTION recebe um valor de tecla, pesquisa pela tabela FUNCTIONS em busca de uma correspondência e depois retorna o endereço da célula que contém a correspondência. (Predefinimos a variável MATCHED para apontar para a última linha da tabela — as funções que queremos quando qualquer caractere é apertado.)

A palavra ACTION invoca 'FUNCTION e depois soma o conteúdo da variável MODE#. Como MODE# conterá 2 ou 4, somando esse deslocamento agora estamos apontando para dentro da tabela, no endereço da rotina que queremos realizar. Um simples

```forth
@ execute
```

realizará a rotina (ou EXECUTE, se você o tiver). [No MCS-FORTH, EXECUTE executa o token de execução obtido da tabela, como no exemplo.]

No fig-Forth, mude a definição de IS para:

```forth
: IS    [compile] '     CFA , ;
```

Em Forths do Padrão 79, use:

```forth
: IS    [compile] '     , ;
```

Também usamos a não redundância em tempo de compilação na definição logo abaixo da tabela de funções:

```forth
here /KEY -     Constant 'NOMATCH      \   adr of no-match key
```

Estamos fazendo uma constante a partir da última linha na tabela de funções. (No momento em que invocamos HERE, ele está apontando para a próxima célula livre depois que a última entrada da tabela foi preenchida. Seis bytes para trás está a última linha.) Agora temos duas palavras:

```forth
FUNCTIONS     ( adr of beginning of function table )
'NOMATCH      ( adr of "no-match" row; these are the
                routines for any key not in the table)
```

Usamos esses nomes para fornecer os endereços passados a DO:

```forth
'NOMATCH FUNCTION DO
```

para preparar um laço que corre da primeira linha da tabela até a última. Não precisamos saber quantas linhas há na tabela. Poderíamos até excluir uma linha ou acrescentar uma linha à tabela, sem ter de mudar nenhum outro trecho de código, nem mesmo o código que pesquisa pela tabela.

**Figura 8.5: Implementação do Tiny Editor.**

```forth
                              Screen # 30
0 \ Tiny Editor
1 2 Constant NORMAL      \ offset in FUNCTIONS
2 4 Constant INSERTING   \         "
3 6 Constant /KEY        \ bytes in table for each key
4 Variable MODE#         \ current offset into table
5 NORMAL MODE# !
6 : INSERT-OFF   NORMAL     MODE# ! ;
7 : INSERT-ON    INSERTING MODE# ! ;
8
9    Variable ESCAPE?     \ t=time-to-leave-loop
10   : ESCAPE true ESCAPE? ! ;
11
12
13
14
15


                              Screen # 31
0  \ Tiny Editor             function table             07/29/83
 1 : IS   ' , ; \    function   ( -- )    ( for '83 standard)
 2 Create FUNCTIONS
 3 \ keys                  normal mode        insert mode
 4  4 , ( ctrl-D)          IS DELETE          IS INSERT-OFF
 5  9 , ( ctrl-I)          IS INSERT-ON       IS INSERT-OFF
 6  8 , ( backspace)       IS BACKWARD        IS INSERT<
 7 60 ,  ( left arrow)     IS BACKWARD        IS INSERT-OFF
 8 62 ,  ( right arrow)    IS FORWARD         IS INSERT-OFF
 9 27 ,  ( return)         IS ESCAPE          IS INSERT-OFF
10  0 , ( no match)        IS OVERWRITE       IS insert
11 here /KEY -  Constant 'NOMATCH \ adr of no-match key
12
13
14
15


                              Screen # 32
0 \ Tiny Editor cont'd                                07/29/83
1 Variable MATCHED
2 : 'FUNCTION   ( key -- adr-of-match ) 'NOMATCH MATCHED !
3    'NOMATCH FUNCTIONS DO dup i @ = IF
4       i MATCHED ! LEAVE THEN /KEY +LOOP drop
5      MATCHED @ ;
6 : ACTION   ( key -- ) 'FUNCTION MODE# @ + @ execute ;
7 : GO    false ESCAPE? ! BEGIN key ACTION ESCAPE? @ UNTIL ;
8
9
10
11
12
13
14
15
```

Da mesma forma, a constante /KEY esconde informação sobre o número de colunas na tabela.

Aliás, a abordagem a 'FUNCTION adotada na listagem é uma abordagem rápida e suja; ela usa uma variável local para simplificar a manipulação da pilha. Uma solução mais simples que não usa variável local é:

```forth
: 'FUNCTION ( key -- adr of match )
   'NOMATCH swap 'NOMATCH FUNCTIONS DO               dup
      i @ = IF swap drop i swap LEAVE                THEN
   /KEY +LOOP drop ;
```

(Ofereceremos ainda outra solução mais adiante neste capítulo, em “Usando saídas estruturadas”.)

#### Tabelas de decisão para velocidade

Afirmamos que, se você pode calcular um valor em vez de procurá-lo em uma tabela, deve fazê-lo. A exceção é onde os requisitos de velocidade justificam a complexidade extra de uma tabela.

Eis um exemplo que computa potências de dois com precisão de 8 bits:

```forth
Create TWOS
   1 c, 2 c, 4 c, 8 c, 16 c,                32 c,
: 2** ( n -- 2-to-the-n)
   TWOS + c@ ;
```

Em vez de computar a resposta multiplicando dois por si mesmo “n” vezes, as respostas são todas pré-computadas e colocadas em uma tabela. Podemos usar uma simples adição para deslocar para dentro da tabela e obter a resposta.

Em geral, a adição é muito mais rápida do que a multiplicação.

Moore fornece outro exemplo:

> Se você quer computar funções trigonométricas, digamos para uma tela gráfica, não precisa de muita resolução. Uma função trigonométrica de sete bits provavelmente é bastante. Uma consulta a tabela de 128 números é mais rápida do que qualquer outra coisa que você vá ser capaz de fazer. Para cálculos de funções de baixa frequência, as tabelas de decisão são ótimas.
>
> Mas se você tem de interpolar, tem de calcular uma função de qualquer maneira. Provavelmente é melhor calcular uma função um pouco mais complicada e evitar a consulta à tabela.

[No MCS-FORTH do MC-1000, tabelas de bytes com C, e C@ são especialmente econômicas em RAM e rápidas no Z80.]

### Reprojetando

> **Dica 8.14**
>
> Uma mudança na base pode economizar dez decisões no topo.

Em nossa entrevista com Moore no início do capítulo, ele mencionou que muitos testes condicionais poderiam ter sido eliminados de uma aplicação se ela tivesse sido reprojetada de modo que houvesse duas palavras em vez de uma: “Você diz GO ou diz PRETEND”.

É mais fácil realizar um algoritmo simples e consistente mudando o contexto do seu ambiente do que escolher entre vários algoritmos mantendo um ambiente fixo.

Lembre-se, do Capítulo Um, do nosso exemplo da palavra APPLES. Ela foi originalmente definida como uma variável; era referida muitas vezes por toda a aplicação por palavras que incrementavam o número de maçãs (quando remessas chegam), decrementavam o número (quando maçãs são vendidas) e verificavam o número corrente (para controle de inventário).

Quando se tornou necessário lidar com um segundo tipo de maçãs, a abordagem errada teria sido acrescentar essa complexidade a todas as palavras de remessa/vendas/inventário. A abordagem certa foi a que tomamos: acrescentar a complexidade “na base”; isto é, à própria APPLES.

Esse princípio pode ser realizado de muitas maneiras. No Capítulo Sete (em “A tabela de estados”), usamos tabelas de estados para implementar as palavras WORKING e PRETENDING, que mudavam o significado de um grupo de variáveis. Mais adiante naquele capítulo, usamos execução vetorizada para definir VISIBLE e INVISIBLE, para mudar os significados de TYPE', EMIT', SPACES' e CR' e, com isso, mudar facilmente todo o código de formatação que as usa.

> **Dica 8.15**
>
> Não teste algo que não pode possivelmente acontecer.

Muitos programadores contemporâneos são fanáticos por verificação de erros.

Não há necessidade de uma função verificar um argumento passado por outro componente no sistema. O programa chamador deve arcar com a responsabilidade de não exceder os limites do componente chamado.

> **Dica 8.16**
>
> Reexamine o algoritmo.

Moore:

> Muitas condicionais surgem de pensamento confuso sobre o problema. Na teoria de servocontrole, muitas pessoas pensam que o algoritmo do servo deveria ser diferente quando a distância é grande do que quando ela é pequena. Longe, você está no modo de giro rápido; mais perto do alvo, você está no modo de desaceleração; muito perto, você está no modo de busca. Você tem de testar o quão longe está para saber qual algoritmo aplicar.
>
> Desenvolvi um algoritmo de servocontrole não linear que lidará com toda a faixa. Essa abordagem elimina as falhas nos pontos de transição entre um modo e outro. Ela elimina a lógica necessária para decidir qual algoritmo usar. Ela elimina o fato de você ter de determinar empiricamente os pontos de transição. E, é claro, você tem um programa muito mais simples, com um algoritmo em vez de três.
>
> Em vez de tentar se livrar das condicionais, é melhor você questionar a teoria subjacente que levou às condicionais.

> **Dica 8.17**
>
> Evite a necessidade de tratamento especial.

Um exemplo que mencionamos anteriormente no livro: se você mantiver o usuário fora de encrenca, não terá de testar continuamente se o usuário entrou em encrenca.

Moore:

> Outro bom exemplo é escrever montadores. Muito frequentemente, mesmo que um código de operação possa não ter um registrador associado a ele, fingir que ele tem um registrador — digamos, o Registrador 0 — pode simplificar o código. Fazer aritmética introduzindo padrões de bits que não precisam existir simplifica a solução. Apenas substitua zeros e continue fazendo aritmética que você poderia ter evitado testando zero e não fazendo.
>
> É outra instância do “não importa”. Se não importa, então dê-lhe um valor fictício e use-o de qualquer maneira.

Sempre que você encontrar um caso especial, tente encontrar um algoritmo para o qual o caso especial se torne um caso normal.

> **Dica 8.18**
>
> Use propriedades do componente.

Um componente bem projetado — hardware ou software — permitirá que você implemente um léxico correspondente de forma limpa e eficiente. O conjunto de caracteres gráficos da antiga impressora Epson MX-80 (embora agora obsoleta) ilustra bem o ponto. A Figura 8.6 mostra os caracteres gráficos produzidos pelos códigos ASCII 160 a 223.

**Figura 8.6: O conjunto de caracteres gráficos da Epson MX-80.**

Cada caractere gráfico é uma combinação diferente de seis caixinhas, preenchidas ou deixadas em branco. Suponha que, em nossa aplicação, queremos usar esses caracteres para criar um desenho. Para cada caractere, sabemos o que queremos em cada uma das seis
# Thinking Forth — Leo Brodie (trecho traduzido)

posições — temos de produzir o caractere ASCII apropriado para a impressora. Um pouco de observação mostrará que há um padrão muito sensato envolvido. Supondo que tenhamos uma tabela de seis bytes em que cada byte representa um pixel do padrão:

```
PIXELS        0      1
              2      3
              4      5
```

e supondo que cada byte contenha FF em hexadecimal se o pixel estiver “ligado”; zero, se estiver “desligado”, eis quão pouco código é necessário para calcular o caractere:

```
Create PIXELS 6 allot
: PIXEL ( i -- a ) PIXELS + ;
: CHARACTER ( -- graphics character)
   160   6 0 DO i PIXEL c@ i 2** and                 +   LOOP ;
```

(Introduzimos `2**` algumas dicas atrás.)

Nenhuma decisão é necessária na definição de `CHARACTER`. O caractere gráfico é simplesmente calculado.

Nota: para usar o mesmo algoritmo para traduzir um conjunto de seis pixels adjacentes em uma grade grande, podemos simplesmente redefinir `PIXEL`. Isso é um exemplo de acrescentar indireção de trás para a frente, e de boa decomposição.

Infelizmente, os componentes externos nem sempre são bem projetados. Por exemplo, o IBM Personal Computer usa um esquema semelhante para caracteres gráficos em seu vídeo, mas sem nenhuma correspondência discernível entre os valores ASCII e o padrão de pixels. A única maneira de produzir o valor ASCII é casar padrões em uma tabela de consulta. [No MC-1000, o vídeo é gerado pelo MC6847; qualquer correspondência desse tipo deve ser conferida no mapa de caracteres e nos modos do MC6847 usados pelo MCS-FORTH, e não presumida a partir do IBM PC.]

> **Moore:**
>
> O montador do 68000 é outro exemplo pelo qual você pode partir o coração, procurando uma boa maneira de expressar aqueles códigos de operação com o número mínimo de operadores. Todas as evidências sugerem que não há boa solução. As pessoas que projetaram o 68000 não tinham os montadores em mente. E poderiam ter tornado as coisas muito mais fáceis, sem custo algum para elas. [No MCS-FORTH do MC-1000, o processador é o Z80; a observação vale como advertência geral sobre conjuntos de instruções, não como descrição do montador usado aqui.]

Ao usar propriedades de um componente dessa maneira, seu código torna-se dependente dessas propriedades e, portanto, do próprio componente. Isso é desculpável, porém, porque todo o código dependente fica confinado a um único léxico, que pode ser facilmente alterado se necessário.

## Usando saídas estruturadas

**Dica 8.19 — Use a saída estruturada.**

No capítulo sobre fatoração, demonstramos a possibilidade de fatorar uma estrutura de controle usando esta técnica:

```
: CONDITIONALLY   A B or C and IF NOT r> drop                     THEN ;
: ACTIVE   CONDITIONALLY  TUMBLE JUGGLE jump ;
: LAZY   CONDITIONALLY SIT EAT SLEEP ;
```

O Forth nos permite alterar o fluxo de controle manipulando diretamente a pilha de retorno. (Em caso de dúvida, veja *Starting Forth*, Capítulo Nove.) A aplicação indiscreta desse truque pode levar a código não estruturado, com efeitos colaterais desagradáveis. Mas o uso disciplinado da saída estruturada pode, na verdade, simplificar o código e, com isso, melhorar a legibilidade e a manutenibilidade. [No MCS-FORTH, a pilha de retorno é separada da pilha de dados; é essa separação que torna a técnica aplicável, e também é por isso que desequilibrá-la quebra o retorno.]

> **Moore:**
>
> Cada vez mais passei a favorecer `R> DROP` para alterar o fluxo de controle. É semelhante ao efeito de um `ABORT"`, que tem um `IF THEN` embutido. Mas isso é um único `IF THEN` no sistema, não um em cada erro.
>
> Ou eu aborto, ou não aborto. Se não aborto, continuo. Se aborto, não preciso abrir caminho pelo percurso. Curto-circuito tudo. A alternativa é sobrecarregar o restante da aplicação com a verificação de se ocorreu um erro. Isso é um inconveniente.

A “rota de abortar” contorna os caminhos normais do fluxo de controle em condições especiais. O Forth fornece essa capacidade com as palavras `ABORT"` e `QUIT`.

A “saída estruturada” estende o conceito ao permitir o encerramento imediato de uma única palavra, sem sair de toda a aplicação.

Esta técnica não deve ser confundida com o uso de `GOTO`, que é não estruturado ao extremo. Com `GOTO`, você pode ir a qualquer lugar, dentro ou fora do módulo atual. Com esta técnica, você salta efetivamente direto para o ponto final de saída do módulo (o ponto e vírgula) e retoma a execução da palavra chamadora. A palavra `EXIT` encerra a definição em que a palavra aparece. A frase `R> DROP` encerra a definição que chamou a definição em que a frase aparece; assim, tem o mesmo efeito, mas pode ser usada um nível abaixo. Eis alguns exemplos das duas abordagens.

Se você tem uma frase `IF ELSE THEN` em que nenhum código segue o `THEN`, assim:

```
... HUNGRY?      IF   EAT-IT     ELSE    FREEZE-IT     THEN ;
```

você pode eliminar o `ELSE` usando `EXIT`:

```
... HUNGRY?      IF EAT-IT EXIT       THEN    FREEZE-IT ;
```

(Se a condição for verdadeira, comemos e corremos; `EXIT` age como um ponto e vírgula. Se a condição for falsa, saltamos para o `THEN` e `FREEZE-IT`.)

O uso de `EXIT` aqui é mais eficiente, economizando dois bytes e código extra para executar, mas não é tão legível.

Moore comenta o valor — e o perigo — desta técnica:

> Especialmente se seus condicionais estiverem ficando elaborados, é útil saltar para fora no meio, sem ter de casar todos os seus `THEN`s no fim. Em uma aplicação, eu tinha uma palavra assim:
>
> ```
> : TESTING
>    SIMPLE    1CONDITION IF ... EXIT THEN
>              2CONDITION IF ... EXIT THEN
>              3CONDITION IF ... EXIT THEN ;
> ```
>
> `SIMPLE` tratava dos casos simples. `SIMPLE` acabava com `R> DROP`. Essas outras condições eram as mais complexas.
>
> Todos saíam no mesmo ponto, sem ter de casar penosamente todos os `IF`s, `ELSE`s e `THEN`s. O resultado final, se nenhuma das condições casasse, era uma condição de erro.
>
> Era código ruim, difícil de depurar. Mas refletia a natureza do problema. Não havia esquema melhor para tratá-lo. O `EXIT` e o `R> DROP` ao menos mantinham as coisas administráveis.

Os programadores às vezes também usam `EXIT` para sair de um laço `BEGIN` complicado de maneira elegante. Ou podemos usar uma técnica aparentada no laço `DO LOOP` que escrevemos para `'FUNCTION` em nosso Tiny Editor, anteriormente neste capítulo. Nessa palavra, estamos procurando em uma série de posições um casamento. Se encontrarmos um casamento, queremos devolver o endereço onde o encontramos; se não encontrarmos, queremos o endereço da última linha da tabela de funções.

Podemos introduzir a palavra `LEAP` (veja o Apêndice C), que funcionará como `EXIT` (simulará um ponto e vírgula). Agora podemos escrever:

```
: ’FUNCTION ( key -- adr-of-match )
   ’NOMATCH FUNCTIONS DO dup i @ = IF               drop i LEAP
   THEN /KEY +LOOP drop ’NOMATCH ;
```

Se encontrarmos um casamento, damos `LEAP`, não para `+LOOP`, mas direto para fora da definição, deixando `I` (o endereço em que o encontramos) na pilha. Se não encontrarmos um casamento, caímos através do laço e executamos

```
drop    ’NOMATCH
```

o que descarta o número da tecla procurada e depois deixa o endereço da última linha!

Como vimos, pode haver ocasiões em que uma saída prematura é apropriada, até mesmo múltiplos pontos de saída e múltiplos pontos de “continuar”.

Lembre-se, porém, de que esse uso de `EXIT` e `R> DROP` não é consistente com a programação estruturada no sentido mais estrito e exige grande cuidado.

Por exemplo, você pode ter um valor na pilha no início de uma definição que é consumido no fim. Um `EXIT` prematuro deixará o valor indesejado na pilha.

Mexer com a pilha de retorno é como brincar com fogo. Você pode se queimar. Mas como é conveniente ter fogo.

## Empregando bom senso de oportunidade

**Dica 8.20 — Tome a ação quando souber que precisa, não depois.**

Toda vez que você define um sinalizador (*flag*), pergunte-se por que o está definindo. Se a resposta for “Para eu saber fazer tal e tal coisa depois”, então pergunte-se se pode fazer tal e tal coisa agora. Um pouco de reestruturação pode simplificar muito seu projeto.

**Dica 8.21 — Não deixe para o tempo de execução o que você pode compilar hoje.**

Toda vez que puder tomar uma decisão antes de compilar uma aplicação, tome-a.

Suponha que você tivesse duas versões de um arranjo: uma que fizesse verificação de limites para sua proteção durante o desenvolvimento e outra que rodasse mais rápido, embora desprotegida, para a aplicação propriamente dita.

Mantenha as duas versões em telas diferentes. Quando compilar sua aplicação, carregue apenas a versão de que precisa. [Nos sistemas Forth clássicos, “tela” é o bloco de fonte de 1.024 bytes; no MCS-FORTH, o equivalente prático é manter as variantes em fontes separados e carregar/compilar só a escolhida.]

Aliás, se você seguir essa sugestão, pode enlouquecer editando parênteses para dentro e para fora dos seus blocos de carga para mudar qual versão é carregada a cada vez. Em vez disso, escreva definições descartáveis que tomem as decisões por você. Por exemplo (como já antecipado em outro contexto):

```
: STEPPERS       150    ’TESTING? @       1 and +    load ;
```

**Dica 8.22 — Duplique um sinalizador, não o recrie.**

Às vezes você precisa de um sinalizador para indicar se um trecho anterior de código foi invocado ou não. A definição a seguir deixa um sinalizador que indica que `DO-IT` foi feito:

```
: DID-I? ( -- t=I-did)
   SHOULD-I? IF DO-IT              true   ELSE   false   THEN ;
```

Isso pode ser simplificado para:

```
: DID-I? ( -- t=I-did)
        SHOULD-I? dup IF            DO-IT   THEN ;
```

**Dica 8.23 — Não defina um sinalizador, defina o dado.**

Se o único propósito de definir um sinalizador é que depois algum código possa decidir entre um número e outro, é melhor guardar o próprio número.

O exemplo das “cores”, na seção do Capítulo Seis chamada “Critérios de fatoração”, ilustra esse ponto.

O propósito da palavra `LIGHT` é definir um sinalizador que indica se queremos ou não que o bit de intensidade seja ligado. Embora pudéssemos ter escrito

```
: LIGHT      true ’LIGHT? ! ;
```

para definir o sinalizador, e

```
’LIGHT? @ IF      8 or     THEN ...
```

para usar o sinalizador, essa abordagem não é tão simples quanto colocar a própria máscara de bits de intensidade na variável:

```
: LIGHT       8 ’LIGHT? ! ;
```

e depois simplesmente escrever

```
’LIGHT? @      or ...
```

para usá-la.

**Dica 8.24 — Não defina um sinalizador, defina a função. (Vetorize.)**

Esta dica é semelhante à anterior e vive sob a mesma restrição. Se o único propósito de definir um sinalizador é que depois algum código possa decidir entre uma função e outra, é melhor guardar o endereço da própria função.

Por exemplo, o código para transmitir um caractere a uma impressora é diferente do código para jogar um caractere em um vídeo. Uma implementação pobre definiria:

```
Variable DEVICE ( O=video | 1=printer)
: VIDEO   false DEVICE ! ;
: PRINTER   true DEVICE ! ;
: type ( a # -- ) DEVICE @ IF
   ( ...code for printer...) ELSE
   ( ...code for video...) THEN ;
```

Isso é ruim porque você está decidindo qual função executar toda vez que digita uma cadeia de caracteres.

Uma implementação preferível usaria execução vetorizada. Por exemplo:

```
DOER type ( a # -- )
: VIDEO   MAKE type ( ...code for video...) ;
: PRINTER   MAKE type ( ...code for printer...) ;
```

Isso é melhor porque `TYPE` não precisa decidir qual código usar; ele já sabe. [No MCS-FORTH, a saída normal é a tela de texto do MC-1000; uma eventual saída para impressora seria o caso típico para vetorizar a palavra de saída, em vez de testar um sinalizador a cada caractere.]

(Em um sistema multitarefa, as tarefas da impressora e do monitor teriam, cada uma, suas próprias cópias de um vetor de execução para `TYPE`, guardadas em uma variável de usuário.)

O exemplo acima também ilustra a limitação desta dica. Em nossa segunda versão, não temos maneira simples de saber se nosso dispositivo atual é a impressora ou a tela de vídeo. Podemos precisar saber, por exemplo, para decidir se limpamos a tela ou emitimos um avanço de formulário. Então estamos fazendo um uso adicional do estado, e nossa regra já não se aplica.

Um sinalizador, na verdade, permitiria a implementação mais simples de operações adicionais dependentes de estado. No caso de `TYPE`, porém, estamos preocupados com velocidade. Digitamos cadeias com tanta frequência que não podemos nos dar ao luxo de perder tempo fazendo isso. A melhor solução aqui poderia ser definir a função de `TYPE` e também definir um sinalizador:

```
DOER type
: VIDEO   0 DEVICE ! MAKE type
     ( ...code for video...) ;
: PRINTER   1 DEVICE ! MAKE type
     ( ...code for printer...) ;
```

Assim, `TYPE` já sabe qual código executar, mas outras definições se referirão ao sinalizador.

Outra possibilidade é escrever uma palavra que busque o parâmetro da palavra `DOER` `TYPE` (o ponteiro para o código atual) e o compare com o endereço de `PRINTER`. Se for menor que o endereço de `PRINTER`, estamos usando a rotina `VIDEO`; caso contrário, estamos usando a rotina `PRINTER`.

Se mudar o estado envolve mudar um pequeno número de funções, você ainda pode usar `DOER`/`MAKE`. Eis definições de três operadores de movimentação de memória que podem ser desligados juntos.

```
DOER !’ ( vectorable ! )
DOER CMOVE’ ( vectorable CMOVE )
DOER FILL’ ( vectorable FILL )
: STORING  MAKE !’ ! ;AND
           MAKE CMOVE’ cmove ;AND
           MAKE FILL’ fill ;
: -STORING MAKE !’ 2drop ;AND
           MAKE CMOVE’ 2drop drop ;AND
           MAKE FILL’ 2drop drop ;
```

Mas, se um grande número de funções precisa ser vetorizado, uma tabela de estados seria preferível.

Um corolário desta regra introduz o “gancho de saída estruturada”, uma palavra `DOER` vetorizada para executar uma saída estruturada.

```
DOER HESITATE ( the exit hook)
: DISSOLVE   HESITATE FILE-DIVORCE ;
```

(. . . Muito depois na listagem:)

```
: RELENT      MAKE HESITATE      SEND-FLOWERS r> drop ;
```

Por padrão, `HESITATE` não faz nada. Se invocarmos `DISSOLVE`, acabaremos no tribunal. Mas, se `RELENT` vier antes de `DISSOLVE`, enviaremos flores e depois saltaremos direto para o ponto e vírgula, cancelando aquela ordem judicial antes que nosso cônjuge descubra.

Essa abordagem é especialmente apropriada quando o cancelamento deve ser executado por uma função definida muito depois na listagem (decomposição por complexidade sequencial). A complexidade adicional do código anterior limita-se unicamente a definir o gancho e invocá-lo no ponto certo.

## Simplificando

Guardei esta dica para o fim porque ela exemplifica as recompensas de optar pela simplicidade. Enquanto outras dicas dizem respeito à manutenibilidade, ao desempenho, à compactação etc., esta dica relaciona-se ao tipo de satisfação que Thoreau buscou em Walden Pond.

**Dica 8.25 — Tente evitar por completo guardar sinalizadores na memória.**

Um sinalizador na pilha é bem diferente de um sinalizador na memória. Sinalizadores na pilha podem ser simplesmente determinados (lendo o hardware, calculando ou o que for), empilhados e depois consumidos pela estrutura de controle. Uma vida curta, sem complicações.

Mas guarde um sinalizador na memória e veja o que acontece. Além de ter o próprio sinalizador, você agora tem a complexidade de um local para o sinalizador. O local deve ser:

- criado
- inicializado (mesmo antes que qualquer coisa realmente mude)
- reinicializado (caso contrário, passar um sinalizador a um comando deixa o sinalizador nesse estado atual).

Como sinalizadores na memória são variáveis, eles não são reentrantes.

Um exemplo de caso em que poderíamos reconsiderar a necessidade de um sinalizador é um que já vimos várias vezes. Em nosso exemplo das “cores”, fizemos a suposição de que a melhor sintaxe seria:

```
LIGHT BLUE
```

isto é, o adjetivo `LIGHT` precedendo a cor. Muito bem. Mas lembra-se do código para implementar essa versão? Compare-o com a simplicidade desta abordagem:

```
0 Constant BLACK    1 Constant BLUE              2 Constant GREEN
3 Constant CYAN     4 Constant RED               5 Constant MAGENTA
6 Constant BROWN    7 Constant GRAY
: LIGHT   ( color -- color ) 8 or ;
```

Nesta versão, invertemos a sintaxe, de modo que agora dizemos

```
BLUE LIGHT
```

Estabelecemos a cor e depois modificamos a cor.

Eliminamos a necessidade de uma variável, de código para buscar da variável e de mais código para reinicializar a variável quando terminamos. E o código é tão simples que é impossível não entendê-lo.

Quando escrevi esses comandos pela primeira vez, adotei a abordagem à maneira do inglês. “`BLUE LIGHT`” soava invertido, nada aceitável. Isso foi antes das minhas conversas com Chuck Moore.

A filosofia de Moore é persuasiva:

> Eu distinguiria entre ler bem em inglês e ler bem. Em outras línguas, como o espanhol, os adjetivos seguem os substantivos. Devemos ser independentes de detalhes como a língua em que estamos pensando.
>
> Depende da sua intenção: simplicidade ou emulação do inglês. O inglês não é uma língua tão soberba que devamos segui-la servilmente.

Se eu estivesse vendendo minhas palavras de “cores” em um pacote para artistas gráficos, eu me daria ao trabalho de criar o sinalizador. Mas, escrevendo essas palavras para meu próprio uso, se tivesse de fazê-lo de novo, eu favoreceria a influência à maneira de Moore e usaria “`BLUE LIGHT`”. [Em português, a ordem adjetivo–substantivo do exemplo nem sequer soa invertida; no MCS-FORTH, a lição prática é a mesma: passar a cor na pilha e modificá-la, sem variável de estado.]

## Resumo

O uso da lógica e dos condicionais como elemento estrutural significativo na programação leva a código excessivamente complicado, difícil de manter e ineficiente. Neste capítulo, discutimos várias maneiras de minimizar, otimizar ou eliminar estruturas condicionais desnecessárias.

Como nota final, a pouca importância que o Forth dá aos condicionais não é compartilhada pela maioria das linguagens contemporâneas. Na verdade, os japoneses estão baseando seu projeto de computador de quinta geração em uma linguagem chamada PROLOG — de *PROgramming in LOGic* — na qual se programa inteiramente em lógica. Será interessante ver as linhas de batalha se formando enquanto ponderamos a questão:

**Ser `IF` ou não ser `IF`**

Neste livro, cobrimos os seis primeiros passos do ciclo de desenvolvimento de software, explorando tanto as questões filosóficas de projetar software quanto as considerações práticas de implementar software robusto, eficiente e legível.

Não discutimos otimização, validação, depuração, documentação, gerenciamento de projeto, ferramentas de desenvolvimento em Forth, definições em montador, usos e abusos de recursão, desenvolvimento de aplicações multiprogramadas nem compilação para alvo (*target compilation*).

Mas isso é outra história.

## Referências

[1] Charles Eaker, “Just in Case”, *Forth Dimensions* II/3, p. 37.

## Para pensar mais

Defina a palavra `DIRECTION`, que devolve 1, −1 ou 0, conforme o argumento de entrada seja positivo não nulo, negativo ou zero, respectivamente.


# EPÍLOGO

## O efeito do Forth sobre o pensamento

> O Forth é como o Tao: é um Caminho, e se realiza quando seguido. Sua fragilidade é sua força; sua simplicidade é sua direção (Michael Ham, participação vencedora no concurso da Mountain View Press para descrever o Forth em vinte e cinco palavras ou menos).

Para ajudar a extrair algo da filosofia do Forth, conduzi uma enquete entre vários usuários de Forth, na qual perguntei: “Como o Forth afetou seu pensamento? Você se pegou aplicando princípios ‘à maneira do Forth’ em outras áreas?”

Eis algumas das respostas:

**Mark Bernstein** é presidente da Eastgate Systems Inc., em Cambridge, Massachusetts, e tem doutorado pelo departamento de química de Harvard.

> Conheci o Forth pela primeira vez enquanto trabalhava em química a laser. Eu tentava construir um controlador bastante complicado para um novo espectrômetro a laser. Os planos originais pediam uma grande caixa verde cheia de eletrônica, A Interface. Ninguém havia construído esse tipo específico de instrumento antes — era por isso que estávamos fazendo aquilo — e a lista de coisas que queríamos que o computador tratasse mudava a cada poucas semanas.
>
> Depois de alguns meses, eu tinha centenas de páginas de rotinas em linguagem de montagem, três grandes placas de circuito cheias de circuitos integrados e um barramento de sistema de mais de 70 pinos. Dia após dia, tudo ficava mais frágil e mais difícil de consertar. A fiação nas placas se desgastava, os conectores se soltavam, o código do montador ficava cada vez mais emaranhado.
>
> O Forth foi uma solução óbvia para o problema de software, pois fornecia um ambiente decente no qual construir e manter um programa complexo e em rápida mudança. Mas a essência da boa programação em Forth é a arte de fatorar procedimentos em palavras úteis e autônomas. A ideia da palavra do Forth teve implicações inesperadas para o projeto de hardware de laboratório.
>
> Em vez de construir uma Interface grande, monolítica e para todos os fins, peguei-me construindo pilhas de caixinhas simples que funcionavam muito como palavras do Forth: tinham um conjunto fixo de entradas padrão e saídas padrão, executavam apenas uma função, eram projetadas para se ligar umas às outras sem muito esforço e eram simples o bastante para que você pudesse dizer o que uma caixa fazia só olhando seu rótulo.
>
> . . . A ideia de “escala humana” é, penso eu, o conceito seminal de hoje no projeto de software. Isso não é especificamente um desenvolvimento do Forth; a grande alegria do UNIX, em sua juventude ao menos, era que você podia lê-lo (pois era escrito em C), entendê-lo (pois era pequeno) e modificá-lo (pois era simples). O Forth compartilha essas virtudes, embora seja projetado para enfrentar um tipo diferente de problema.
>
> Como o Forth é pequeno, e como o Forth dá a seus usuários controle sobre suas máquinas, o Forth permite que humanos controlem suas aplicações. É simplesmente tolo esperar que cientistas se sentem diante de um computador de laboratório brincando de “vinte perguntas” com software empacotado. O Forth, usado adequadamente, permite que um cientista instrua o computador, em vez de deixar o computador instruir o cientista.
>
> No mesmo sentido em que, no beisebol, espera-se que um rebatedor sinta o taco como uma extensão de si mesmo, o Forth é em escala humana e ajuda a convencê-lo de que as realizações do computador, e seus fracassos, também são seus.

**Raymond E. Dessy** é professor de química no Virginia Polytechnic Institute and State University, Blacksburg, Virgínia.

> Ao tentar entender a natureza e a estrutura da linguagem C, peguei-me recorrendo ao conhecimento que tinha da organização e da abordagem do Forth. Isso me permitiu entender seções convolutas, ou de alto coeficiente de névoa, que descreviam o C.
>
> Descobri que a abordagem do Forth é uma plataforma ideal sobre a qual construir um entendimento e um arcabouço educacional para outras linguagens e conceitos de sistemas operacionais.

**Jerry Boutelle** é proprietário da Nautilus Systems, em Santa Cruz, Califórnia, que comercializa o compilador cruzado Nautilus.

> O Forth mudou meu pensamento de muitas maneiras. Desde que aprendi Forth, programei em outras linguagens, incluindo montador, BASIC e FORTRAN. Descobri que usava o mesmo tipo de decomposição que fazemos em Forth, no sentido de criar palavras e agrupá-las. Por exemplo, ao tratar cadeias de caracteres, eu definiria sub-rotinas análogas a `CMOVE`, `-TRAILING`, `FILL` etc.
>
> Mais fundamentalmente, o Forth reafirmou minha fé na simplicidade. A maioria das pessoas sai atacando problemas com ferramentas complicadas. Mas ferramentas mais simples estão disponíveis e são mais úteis.
>
> Tento simplificar todos os aspectos da minha vida. Há uma citação de que gosto, do *Tao Te Ching*, do filósofo chinês Lao Tzu: “Para alcançar o conhecimento, acrescente coisas todos os dias; para obter sabedoria, remova coisas todos os dias.”

# APÊNDICE A

## Visão geral do Forth (para recém-chegados)

### O dicionário

O Forth é expresso em palavras (e números) e é separado por espaços:

```
HAND OPEN    ARM LOWER     HAND CLOSE     ARM RAISE
```

Tais comandos podem ser digitados diretamente do teclado, ou editados em armazenamento de massa e depois “`LOAD`”ados (carregados).

Todas as palavras, sejam incluídas com o sistema ou definidas pelo usuário, existem no “dicionário”, uma lista encadeada. Uma “palavra definidora” é usada para acrescentar novos nomes ao dicionário. Uma palavra definidora é `:` (pronuncia-se “dois-pontos”), usada para definir uma nova palavra em termos de palavras previamente definidas. Eis como alguém poderia definir uma nova palavra chamada `LIFT`:

```
: LIFT     HAND OPEN      ARM LOWER   HAND CLOSE     ARM RAISE ;
```

O `;` encerra a definição. A nova palavra `LIFT` pode agora ser usada em lugar da longa sequência de palavras que compõem sua definição.

As palavras do Forth podem ser aninhadas assim indefinidamente. Escrever uma aplicação em Forth consiste em construir definições cada vez mais poderosas, como esta, em termos de definições anteriores. [É exatamente o modelo do MCS-FORTH: um dicionário encadeado de palavras, em que cada definição nova se constrói sobre as anteriores.]

Outra palavra definidora é `CODE`, usada em lugar dos dois-pontos para definir um comando em termos de instruções de máquina para o processador nativo. Palavras definidas com `CODE` são indistinguíveis, para o usuário, de palavras definidas com dois-pontos. Definições `CODE` são necessárias apenas para as partes mais críticas em tempo de uma aplicação, se tanto. [No MCS-FORTH do MC-1000, o equivalente seria uma primitiva em assembly Z80; o núcleo já é escrito assim, e o código do usuário normalmente fica em definições de dois-pontos.]

### Estruturas de dados

Ainda outra palavra definidora é `CONSTANT`, usada assim:

```
17 Constant SEVENTEEN
```

A nova palavra `SEVENTEEN` pode agora ser usada em lugar do número propriamente dito, 17.

A palavra definidora `VARIABLE` cria um local para dados temporários. `VARIABLE` é usada assim:

```
Variable BANANAS
```

Isso reserva um local identificado pelo nome `BANANAS`.

Buscar o conteúdo desse local é trabalho da palavra `@` (pronuncia-se “fetch”, buscar). Por exemplo,

```
BANANAS @
```

busca o conteúdo da variável `BANANAS`. Sua contrapartida é `!` (pronuncia-se “store”, armazenar), que armazena um valor no local, como em:

```
100 BANANAS !
```

O Forth também fornece uma palavra para incrementar o valor atual pelo valor dado; por exemplo, a frase

```
2 BANANAS +!
```

incrementa a contagem em dois, tornando-a 102.

O Forth fornece muitos outros operadores de estruturas de dados, mas, mais importante, fornece as ferramentas necessárias para o programador criar qualquer tipo de estrutura de dados necessária à aplicação.

### A pilha

No Forth, variáveis e arranjos são usados para guardar valores que podem ser exigidos por muitas outras rotinas e/ou em momentos imprevisíveis. Não são usados para a passagem local de dados entre as definições. Para isso, o Forth emprega um mecanismo muito mais simples: a pilha de dados.

Quando você digita um número, ele vai para a pilha. Quando você invoca uma palavra que tem entrada numérica, ela a tomará da pilha. Assim, a frase

```
17 spaces
```

exibirá dezessete espaços no dispositivo de saída atual. “17” empilha o valor binário 17; a palavra `SPACES` o consome.

Uma constante também empilha seu valor; assim, a frase:

```
SEVENTEEN spaces
```

tem o mesmo efeito.

A pilha opera na base “último a entrar, primeiro a sair” (LIFO). Isso significa que os dados podem ser passados entre palavras de maneira ordenada e modular, consistente com o aninhamento das definições de dois-pontos.

Por exemplo, uma definição chamada `GRID` poderia invocar a frase `17 SPACES`. Essa atividade temporária na pilha será transparente para qualquer outra definição que invoque `GRID`, porque o valor colocado na pilha é removido antes que a definição de `GRID` termine. A definição chamadora pode ter colocado alguns números seus na pilha antes de chamar `GRID`. Eles permanecerão na pilha, ilesos, até que `GRID` tenha sido executado e a definição chamadora continue.

### Estruturas de controle

O Forth fornece todas as estruturas de controle necessárias para a programação estruturada, sem `GOTO`.

A sintaxe da construção `IF THEN` é a seguinte:

```
... ( flag ) IF      KNOCK       THEN    OPEN ...
```

O “sinalizador” é um valor na pilha, consumido por `IF`. Um valor não nulo indica verdadeiro; zero indica falso. Um sinalizador verdadeiro faz com que o código após `IF` (neste caso, a palavra `KNOCK`) seja executado. A palavra `THEN` marca o fim da frase condicional; a execução recomeça com a palavra `OPEN`. Um sinalizador falso faz com que o código entre `IF` e `THEN` não seja executado. Em qualquer caso, `OPEN` será executado.

A palavra `ELSE` permite que uma frase alternativa seja executada no caso falso. Na frase:

```
( flag ) IF KNOCK         ELSE    RING   THEN   OPEN ...
```

a palavra `KNOCK` será executada se o sinalizador for verdadeiro; caso contrário, a palavra `RING` será executada. De qualquer maneira, a execução continuará a partir de `OPEN`.

O Forth também fornece laços indexados na forma

```
( limit) ( index) DO ... LOOP
```

e laços indefinidos nas formas:

```
... BEGIN     ...   ( flag) UNTIL
```

e

```
... BEGIN     ...   ( flag) WHILE ... REPEAT ;
```

### Para a história completa

Para uma introdução completa ao conjunto de comandos do Forth, leia *Starting Forth*, publicado pela Prentice-Hall.


# APÊNDICE B

## Definindo DOER/MAKE

Se seu sistema ainda não tem `DOER` e `MAKE` definidos, este apêndice destina-se a ajudá-lo a instalá-los e, se necessário, a entender como funcionam. Como, por sua natureza, esta construção é dependente do sistema, incluí várias implementações diferentes no fim deste apêndice, na esperança de que uma delas funcione para você. Se não, e se esta seção não lhe der informação suficiente para fazê-las funcionar, você provavelmente tem um sistema incomum. Por favor, não me peça ajuda; peça a seu fornecedor de Forth. [No MCS-FORTH, `DOER`/`MAKE` não fazem parte do núcleo descrito aqui; as implementações abaixo são o caminho para acrescentá-los como código do usuário, conferindo antes o modelo de pilha de retorno e de `>BODY` do sistema.]

Eis como funciona. `DOER` é uma palavra definidora que cria uma entrada com uma célula em seu campo de parâmetros. Essa célula contém o endereço do vetor e é inicializada para apontar para uma palavra sem operação chamada `NOTHING`.

Os filhos de `DOER` executarão aquele código `DOES>` de `DOER`, que faz apenas duas coisas: busca o endereço do vetor e o coloca na pilha de retorno. Só isso. A execução do Forth continua então com esse endereço na pilha de retorno, o que fará com que a função vetorizada seja executada. É como dizer (no padrão de 83)

```
’ nothing >body >r <return>
```

o que executa `NOTHING`. (Este truque só funciona com definições de dois-pontos.)

Eis uma ilustração da entrada do dicionário criada quando inserimos

```
DOER JOE
JOE           pfa of NOTHING
header        parameter field
```

Agora suponha que definamos:

```
: test     make joe    cr ;
```

isto é, definimos uma palavra que pode vetorizar `JOE` para fazer um retorno de carro.

Eis um retrato da definição compilada de `TEST`:

```
                    adr of       adr of       adr of   adr of
          TEST     (MAKE)    0    JOE          CR      EXIT
          header           MARKER
```

Vejamos o código de `MAKE`. Como estamos usando `MAKE` dentro de uma definição de dois-pontos, `STATE` será verdadeiro e executaremos a frase:

```
postpone (make)      here marker !      0 ,
```

Podemos ver como `MAKE` compilou o endereço da rotina de tempo de execução, `(MAKE)`, seguido de um zero. (Explicaremos para que serve o zero, e por que guardamos seu endereço na variável `MARKER`, depois.)

Agora vejamos o que `(MAKE)` faz quando executamos nossa nova definição `TEST`:

| Código | Explicação |
|---|---|
| `r>` | Obtém um endereço da pilha de retorno. Esse endereço aponta para a célula logo após `(MAKE)`, onde está o zero. |
| `dup cell+` | Obtém o endereço da segunda célula após `(MAKE)`, onde está o endereço de `JOE`. |
| `dup cell+` | Obtém o endereço da terceira célula após `(MAKE)`, onde começa o código que queremos executar. A pilha agora tem: `( ’marker, ’joe, ’code –– )` |
| `swap @ >body` | Busca o conteúdo do endereço que aponta para `JOE` (isto é, obtém o endereço de `JOE`) e calcula o pfa de `JOE`, onde vai o endereço do vetor. |
| `!` | Armazena o endereço onde o novo código começa (`CR` etc.) no endereço do vetor de `JOE`. Agora `JOE` aponta para dentro da definição de `TEST`. Quando digitamos `JOE`, faremos um retorno de carro. |
| `@ ?dup IF >r THEN` | Busca o conteúdo da célula que contém zero. Como a célula de fato contém zero, a instrução `IF THEN` não é executada. |

Essa é a ideia básica. Mas e aquela célula contendo zero? Ela é para uso de `;AND`. Suponha que mudássemos `TEST` para:

```
: test     make joe    cr ;and space ;
```

Isto é, quando invocamos `TEST`, vetorizaremos `JOE` para fazer um `CR`, e faremos um `SPACE` agora mesmo. Eis como ficará essa nova versão de `TEST`:

```
            adr of       adr of      adr of     adr of   adr of   adr of
 TEST      (MAKE) adr     JOE         CR        EXIT     SPACE    EXIT
 header            MARKER
```

Eis a definição de `;AND`:

```
: ;and      postpone    EXIT    here marker @ ! ;       immediate
```

Podemos ver que `;AND` compilou um `EXIT`, exatamente como o ponto e vírgula faria.

Em seguida, recorde que `MAKE` guardou o endereço daquela célula em uma variável chamada `MARKER`. Agora `;AND` armazena `HERE` (a posição da segunda cadeia de código, que começa com `SPACE`) na célula que antes continha zero. Agora `(MAKE)` tem um ponteiro para o lugar onde retomar a execução. A frase

```
IF >r THEN
```

deixará na pilha de retorno o endereço do código que começa com `SPACE`. Assim, a execução saltará o código entre `MAKE` e `;AND` e continuará com o restante da definição até o ponto e vírgula.

A palavra `UNDO` faz *tick* do nome de uma palavra `DOER` e armazena nela o endereço de `NOTHING`.

Uma nota final: em alguns sistemas, você pode encontrar um problema. Se usar `MAKE` fora de uma definição de dois-pontos para criar uma referência para a frente, pode não conseguir encontrar a palavra definida mais recentemente. Por exemplo, se você tiver:

```
: refrain      do-dah do-dah ;
make song     chorus refrain ;
```

seu sistema pode pensar que `refrain` não foi definida. O problema deve-se à colocação de `SMUDGE`. Como solução, tente reorganizar a ordem das definições ou, se necessário, coloque o código `MAKE` dentro de uma definição que você depois executa:

```
: setup      make song      chorus   refrain ;     setup
```

No Laboratory Microsystems PC/FORTH 2.0, o `UNSMUDGE` na linha 9 trata do problema. Esse problema não surge com o modelo Laxen/Perry/Harris. [São sistemas Forth de PC da época; no MCS-FORTH, o ponto correspondente a conferir é se a palavra recém-definida já está visível no dicionário quando `MAKE` a procura.]

A tela final é um exemplo de uso de `DOER`/`MAKE`. Depois de carregar o bloco, insira

```
recital
```

depois insira

```
why?
```

seguido de retorno, quantas vezes quiser (você obterá uma razão diferente a cada vez).

### Tela n.º 21

```
0  ( DOER/MAKE   Shadow screen                      LPB 12/05/83 )
 1 NOTHING   A no-opp
 2 DOER      Defines a word whose behavior is vectorable.
 3 marker    Saves adr for optional continuation pointer.
 4 (MAKE)    Stuffs the address of further code into the
 5           parameter field of a doer word.
 6 MAKE      Used interpretively: MAKE doer-name forth-code ;
 7           or inside a definition:
 8              : def   MAKE doer-name forth-code ;
 9           Vectors the doer-name word to the forth-code.
10 ;AND      Allows continuation of the "making" definition
11 UNDO      Usage: UNDO doer-name ; makes it safe to execute
12
13
14
15
```

### Tela n.º 22

```
0  \ DOER/MAKE   ANS Forth with real return-stack   BP 22/04/06
 1 : nothing ;
 2 : Doer   Create [’] nothing >body , DOES> @ >r ;
 3 Variable marker
 4 : (make)  r> dup cell+ dup cell+ swap @ >body !
 5    @ ?dup IF >r THEN ;
 6 : make   state @ IF ( compiling)
 7    postpone (make) here marker ! 0 , ’ ,
 8    ELSE here ’ >body !
 9    ] THEN ;    immediate
10 : ;and   postpone EXIT here marker @ ! ;    immediate
11 : undo   [’] nothing >body ’ >body ! ;
12
13   \ The code in this screen is in the public domain.
14
15
```

### Tela n.º 23

```
0  \ DOER/MAKE NC ANS Forth with real return-stack BP 22/04/06
 1 : nothing ;
 2 : Doer   Create [’] nothing , DOES> @ >r ;
 3 Variable marker
 4 : (make)  r> dup cell+ dup cell+ swap @ >body !
 5    @ ?dup IF >r THEN ;
 6 : make   state @ IF ( compiling)
 7    postpone (make) here marker ! 0 , ’ ,
 8    ELSE here ’ >body !
 9    ] THEN ;    immediate
10 : ;and   postpone EXIT here marker @ ! ;    immediate
11 : undo   [’] nothing ’ >body ! ;
12
13   \ The code in this screen is in the public domain.
14
15
```

### Tela n.º 24

```
      0 \ toddler: Example of DOER/MAKE                     12/01/83 )
      1 Doer answer
      2 : recital
      3   cr ." Your daddy is standing on the table. Ask him ’WHY?’ "
      4   make answer ." To change the light bulb."
      5   BEGIN
      6   make answer ." Because it’s burned out."
      7   make answer ." Because it was old."
      8   make answer ." Because we put it in there a long time ago."
      9   make answer ." Because it was dark!"
     10   make answer ." Because it was night time!!"
     11   make answer ." Stop saying WHY?"
     12   make answer ." Because it’s driving me crazy."
     13   make answer ." Just let me change this light bulb!"
     14   AGAIN ;
     15 : why?   cr answer quit ;
```


# APÊNDICE C

## Outros utilitários descritos neste livro

Este apêndice está aqui para ajudá-lo a definir algumas das palavras referidas neste livro que podem não existir em seu sistema. As definições são dadas no padrão Forth-83. [No MCS-FORTH, confira antes se a palavra já existe no núcleo; estas definições servem como código do usuário quando ela não existir, ajustando o que depender de blocos/telas.]

### Do Capítulo Quatro

Uma definição de `ASCII` que funcionará no padrão de 83 é:

```
: ASCII ( -- c) \ Compile: c ( -- )
\ Interpret:   c   ( -- c)
     bl word 1+ c@ state @
     IF [compile] Literal THEN ; immediate
```

### Do Capítulo Cinco

A palavra `\` pode ser definida como:

```
: \    ( skip rest of line)
       >in @ 64 / 1+ 64 *       >in ! ; immediate
```

Se você decidir não usar `EXIT` para encerrar uma tela, pode definir `\S` como:

```
: \S     1024 >in ! ;
```

A palavra `FH` pode ser definida simplesmente como:

```
: FH   \   ( offset -- offset-block)           "from here"
    blk @ + ;
```

Essa fatoração permite usar `FH` de muitas maneiras, por exemplo:

```
: TEST      [ 1 FH ] Literal load ;
```

ou

```
: see     [ 2 FH ] Literal list ;
```

Uma versão um pouco mais complicada de `FH` também permite editar ou carregar uma tela com uma frase como “`14 FH LIST`”, relativa à tela que você acabou de listar (`SCR`):

```
: FH     \   ( offset -- offset-block) "from here"
         blk @ ?dup 0= IF scr @ THEN + ;
```

`BL` é uma constante simples:

```
32 Constant bl
```

`TRUE` e `FALSE` podem ser definidos como:

```
0 Constant false
-1 Constant true
```

(As palavras de controle do Forth, como `IF` e `UNTIL`, interpretam zero como “falso” e qualquer valor não nulo como “verdadeiro”. Antes do Forth de 83, a convenção era indicar “verdadeiro” com o valor 1. A partir do Forth de 83, porém, “verdadeiro” é indicado com FFFF em hexadecimal, que é o número com sinal −1 (todos os bits ligados). [No MCS-FORTH, a célula é de 16 bits, de modo que −1 corresponde a todos os bits ligados, como aqui.])

`WITHIN` pode ser definido em alto nível assim:

```
: within ( n lo hi+1 -- ?)
     >r 1- over < swap r>            < and ;
```

ou

```
: within ( n lo hi+1 -- ?)
   over - >r - r> u< ;
```

### Do Capítulo Oito

A implementação de `LEAP` dependerá de como seu sistema implementa os laços `DO LOOP`. Se `DO` mantiver dois itens na pilha de retorno (o índice e o limite), `LEAP` deve descartar ambos, mais um item da pilha de retorno, para sair:

```
: LEAP      r> r> 2drop     r> drop ;
```

Se `DO` mantiver três itens na pilha de retorno, ele deve ser definido:

```
: LEAP      r> r> 2drop     r> r> 2drop ;
```

[No MCS-FORTH, a forma correta depende de quantos itens o `DO` dele guarda na pilha de retorno; confira isso antes de usar `LEAP`.]

# APÊNDICE D

## Respostas aos problemas “Para pensar mais”

### Capítulo Três

1. A resposta depende de você acreditar ou não que outros componentes precisarão “conhecer o código numérico associado a cada tecla”. Normalmente, não seria esse o caso. A forma mais simples e compacta é, portanto, preferível. Além disso, na primeira versão, acrescentar uma nova tecla exigiria uma mudança em dois lugares.
2. O problema com as palavras `RAM-ALLOT` e `THERE` é que elas são dependentes do tempo: devemos executá-las em uma ordem específica. Nossa solução, então, será conceber uma interface para o ponteiro de alocação de RAM que não dependa da ordem; a maneira de fazer isso é ter uma única palavra que faça ambas as funções de forma transparente.

A sintaxe de nossa palavra será

```
: RAM-ALLOT       ( #bytes-to-allot -- starting-adr)
    ... ;
```

Essa sintaxe permanecerá a mesma quer a definamos para alocar crescendo para cima:

```
: RAM-ALLOT ( #bytes-to-allot -- starting-adr)
    >RAM @ dup rot + >RAM ! ;
```

ou para alocar crescendo para baixo:

```
: RAM-ALLOT ( #bytes-to-allot -- starting-adr)
    >RAM @ swap - dup >RAM ! ;
```

### Capítulo Quatro

Nossa solução é a seguinte:

```
\ CARDS Shuffle                                       6-20-83
52 Constant #CARDS
Create DECK #CARDS allot           \ one card per byte
: CARD ( i -- adr) DECK + ;
: INIT-DECK #CARDS 0 DO i i CARD c! LOOP ;
INIT-DECK
: ’CSWAP ( a1 a2 -- ) \ swap bytes at a1 and a2
   2dup c@ swap c@ rot c! swap c! ;
: SHUFFLE   \ shuffle deck of cards
   #CARDS 0 DO i CARD #CARDS CHOOSE CARD ’CSWAP
   LOOP ;
```

### Capítulo Oito

```
: DIRECTION   ( n|-n|0 -- 1|-1|0)   dup   IF   0< 1 or   THEN ;
```


# APÊNDICE E

## Resumo das convenções de estilo

O conteúdo deste Apêndice está em domínio público. Encorajamos a publicação sem restrições, desde que você credite a fonte.

### Diretrizes de espaçamento e indentação

- 1 espaço entre os dois-pontos e o nome
- 2 espaços entre o nome e o comentário∗
- 2 espaços, ou um retorno de carro, depois do comentário e antes da definição∗
- 3 espaços entre o nome e a definição, se nenhum comentário for usado
- 3 espaços de indentação em cada linha subsequente (ou múltiplos de 3 para indentação aninhada)
- 1 espaço entre palavras/números dentro de uma frase
- 2 ou 3 espaços entre frases
- 1 espaço entre a última palavra e o ponto e vírgula
- 1 espaço entre o ponto e vírgula e `IMMEDIATE` (se invocado)

Nenhuma linha em branco entre definições, exceto para separar grupos distintos de definições.

### Abreviações de comentários de pilha

| Abreviação | Significado |
|---|---|
| `n` | número com sinal de comprimento simples |
| `d` | número com sinal de comprimento duplo |
| `u` | número sem sinal de comprimento simples |
| `ud` | número sem sinal de comprimento duplo |
| `t` | comprimento triplo |
| `q` | comprimento quádruplo |
| `c` | valor de caractere de 7 bits |
| `b` | byte de 8 bits |
| `?` | sinalizador booleano; ou: |
| `t=` | verdadeiro |
| `f=` | falso |
| `a` ou `adr` | endereço |
| `acf` | endereço do campo de código |
| `apf` | endereço do campo de parâmetros |
| `‘` | (como prefixo) endereço de |
| `sd` | (como par) fonte, destino |
| `lo hi` | limite inferior, limite superior (inclusivo) |
| `#` | contagem |
| `o` | deslocamento |
| `i` | índice |
| `m` | máscara |
| `x` | indiferente (notação de estrutura de dados) |

∗ Uma alternativa frequentemente vista pede 1 espaço entre o nome e o comentário e 3 entre o comentário e a definição. Uma técnica mais liberal usa 3 espaços antes e depois do comentário. O que quer que você escolha, seja consistente.

Um “deslocamento” é uma diferença expressa em unidades absolutas, como bytes. Um “índice” é uma diferença expressa em unidades lógicas, como elementos ou registros.

### Designações de comentários de fluxo de entrada

| Designação | Significado |
|---|---|
| `c` | caractere único, delimitado por espaço |
| `name` | sequência de caracteres, delimitada por espaço |
| `text` | sequência de caracteres, delimitada por não-espaço |

Siga `text` com o delimitador real exigido; por exemplo, `text”` ou `text)`.

### Exemplos de bom estilo de comentário

Eis duas telas de exemplo para ilustrar o bom estilo de comentário.

#### Tela n.º 126

```
0 \ Formatter             Data Structures -- p.2                   06/06/83
1  6 Constant TMARGIN \ line# where body of text begins
2 55 Constant BMARGIN \ line# where body of text ends
3
4 Create header 82 allot
5 \ { 1left-ent | 1right-cnt | 80header }
6 Create FOOTER 82 allot
7 \  { 1left-cnt | 1right-ent | 80footer }
8
9  Variable ACROSS   \ formatter’s current horizontal position
10 Variable DOWNWARD \ formatter’s current vertical position
11 Variable LEFT     \ current primary left margin
12 Variable WALL     \ current primary right margin
13 Variable WALL-WAS \ WALL when curr. line started being formt’d
14
```

#### Tela n.º 127

```
       0 \ Formatter          positioning -- p.1          06/06/83
       1 : skip  ( n) ACROSS +! ;
       2 : NEWLEFT  \ reset left margin
       3    LEFT @ PERMANENT @ + TEMPORARY @ + ACROSS ! ;
       4 : \LINE  \ begin new line
       5    DOOR CR’ 1 DOWNWARD +! NEWLEFT WALL @ WALL-WAS ! ;
       6 : AT-TOP?  ( -- t=at-top) TMARGIN DOWNWARD @ = ;
       7 : >TMARGIN  \ move from crease to TMARGIN
       8    0 DOWNWARD ! BEGIN \LINE AT-TOP? UNTIL ;
       9
```

### Convenções de nomenclatura

| Significado | Forma | Exemplo |
|---|---|---|
| **Aritmética** | | |
| inteiro 1 | `1name` | `1+` |
| inteiro 2 | `2name` | `2*` |
| toma parâmetros de entrada relativos | `+name` | `+DRAW` |
| toma parâmetros de entrada escalados | `*name` | `*DRAW` |
| **Compilação** | | |
| início de código de “alto nível” | `name:` | `CASE:` |
| fim de código de “alto nível” | `;name` | `;CODE` |
| coloca algo no dicionário | `name,` | `C,` |
| executa em tempo de compilação | `[name]` | `[COMPILE]` |
| ligeiramente diferente | `name’` (linha) | `CR’` |
| forma interna ou primitiva | `(name)` ou `<name>` | `(TYPE)` ou `<TYPE>` |
| parte de tempo de execução de palavra compiladora: sistemas sem dobramento (*folding*) | minúsculas | `if` |
| sistemas com dobramento | `(NAME)` | `(IF)` |
| palavra definidora | `:name` | `:COLOR` |
| número do bloco onde a sobreposição começa | `namING` | `DISKING` |
| **Estruturas de dados** | | |
| tabela ou arranjo | `names` | `EMPLOYEES` |
| número total de elementos | `#name` | `#EMPLOYEES` |
| número do elemento atual (variável) | `name#` | `EMPLOYEE#` |
| define o elemento atual | `( n) name` | `13 EMPLOYEE` |
| avança para o próximo elemento | `+name` | `+EMPLOYEE` |
| tamanho do deslocamento até o item a partir do início da estrutura | `name+` | `DATE +` |
| tamanho de (bytes por) | `/name` | `/EMPLOYEE` (abreviação de `BYTES/name`) |
| ponteiro de índice | `>name` | `>IN` |
| converte endereço da estrutura em endereço do item | `>name` | `>BODY` |
| índice de arquivo | `(name)` | `(PEOPLE)` |
| ponteiro de arquivo | `–name` | `–JOB` |
| inicializa estrutura | `0name` | `0RECORD` |
| **Direção, conversão** | | |
| para trás | `name<` | `SLIDE<` |
| para a frente | `name>` | `CMOVE>` |
| de | `<name` | `<TAPE` |
| para | `>name` | `>TAPE` |
| converte para | `name>name` | `FEET>METERS` |
| para baixo | `\name` | `\LINE` |
| para cima | `/name` | `/LINE` |
| abrir | `{name` | `{FILE` |
| fechar | `}name` | `}FILE` |
| **Lógica, controle** | | |
| devolve valor booleano | `name?` | `SHORT?` |
| devolve booleano invertido | `-name?` | `-SHORT?` |
| endereço do booleano | `’name?` | `’SHORT?` |
| opera condicionalmente | `?name` | `?DUP` (talvez `DUP`) |
| habilitar | `+name` | `+CLOCK` |
| ou, ausência de símbolo | `name` | `BLINKING` |
| desabilitar | `-name` | `-CLOCK`, `-BLINKING` |
| **Memória** | | |
| guardar valor de | `@name` | `@CURSOR` |
| restaurar valor de | `!name` | `!CURSOR` |
| armazenar em | `name!` | `SECONDS!` |
| buscar de | `name@` | `INDEX@` |
| nome do buffer | `:name` | `:INSERT` |
| endereço de nome | `’name` | `’S` |
| endereço do ponteiro para nome | `’name` | `’TYPE` |
| trocar, especialmente bytes | `>name<` | `>MOVE<` |
| **Tipos numéricos** | | |
| comprimento em byte | `Cname` | `C@` |
| tamanho de 2 células, codificação inteira em complemento de 2 | `Dname` | `D+` |
| operador misto de 16 e 32 bits | `Mname` | `M*` |
| tamanho de 3 células | `Tname` | `T*` |
| tamanho de 4 células | `Qname` | `Q*` |
| codificação sem sinal | `Uname` | `U.` |
| **Saída, impressão** | | |
| imprimir item | `.name` | `.S` |
| imprimir numérico (o nome denota o tipo) | `name.` | `D.` , `U.` |
| imprimir justificado à direita | `name.R` | `U.R` |
| **Quantidade** | | |
| “por” | `/name` | `/SIDE` |
| **Sequenciamento** | | |
| início | `<name` | `<#` |
| fim | `name>` | `#>` |
| **Texto** | | |
| cadeia segue delimitada por `”` | `name”` | `ABORT” text”` |
| operador de texto ou cadeia | `“name` | `“COMPARE` (semelhante ao prefixo `$` no BASIC) |
| arranjo de supercadeias | `“name”` | `“COLORS”` |

### Como pronunciar os símbolos

| Símbolo | Pronúncia |
|---|---|
| `!` | store (armazenar) |
| `@` | fetch (buscar) |
| `#` | sharp (sustenido) (ou “number”, número, como em `#RECORDS`) |
| `$` | dollar (dólar) |
| `%` | percent (por cento) |
| `ˆ` | caret (circunflexo) |
| `&` | ampersand (e comercial) |
| `*` | star (estrela) |
| `(` | left paren; paren (parêntese esquerdo) |
| `)` | right paren; paren (parêntese direito) |
| `–` | dash; not (traço; não) |
| `+` | plus (mais) |
| `=` | equals (igual) |
| `{}` | braces (chaves) (tradicionalmente chamadas “curly brackets”) |
| `[]` | square brackets (colchetes) |
| `“` | quote (aspas) |
| `’` | como prefixo: tick; como sufixo: prime (linha) |
| `˜` | tilde (til) |
| `\|` | bar (barra) |
| `\` | backslash (barra invertida). (também “under”, “down” e “skip”) |
| `/` | slash (barra). (também “up”) |
| `<` | less-than (menor que), left dart (dardo esquerdo) |
| `>` | greater-than (maior que), right dart (dardo direito) |
| `?` | question (interrogação) (alguns preferem “query”) |
| `,` | comma (vírgula) |
| `.` | dot (ponto) |


# ÍNDICE

## A

- Abreviações, 165–166
- Abstração, 3–5
- Regra de sintaxe endereço-antes-da-contagem, 115
- Algoritmos, 12, 20, 21, 119–120, 122, 125–127, 134, 251–252
- Problemas análogos, 102
- Análise, 38, 45–49
  - orçamento, 66–68
  - modelo conceitual, 46–53, 59–60, 68
  - restrições, 46
  - definição de estrutura de dados, 59–60
  - tabela de decisão, 55–59
  - árvore de decisão, 55
  - definida, 45
  - definição de interface, 49–52
  - requisitos, 46
  - definição de regras, 52–59
  - cronograma, 66–68
  - simplicidade, 60–65
  - inglês estruturado, 53–54
- `AND`, 243–244
- Arranjos, 193–194
- ASCII, 236, 278
- Montadores, 3, 34, 118
- Linguagem de montagem, 3, 5
- Problemas auxiliares, 104, 106

## B

- `BASE`, 148–149, 211–212
- BASIC, 3, 5, 7
- Eliminação da sequência de desenvolvimento por compilação em lote, 31
- Bernstein, Mark, 29, 264–265
- Espaço em branco (`BL`), 169, 279
- Booleanos, como valores híbridos, 242
- Boutelle, Jerry, 265
- Desvio, 5
- Brooks, Fredrick P., Jr., 68
- Orçamento, 66–68
- Agrupamento de nomes e números, 167
- Burgess, Donald A., 108–110

## C

- Cálculos, 120–122, 242–244
- Chamadas implícitas, 19
- Capacidade, 32
- Instruções *case*, 175, 239–240
- Telas de carga de capítulo, 140–144
- Capítulos, 138
- Clichês, 188
- `CODE`, 268
- Código:
  - fatorar de dentro das estruturas de controle, 174–175
  - repetição de, 180–181
- Ligação coincidente, 14
- Comandos, redução do número de, 184–187
- Convenções de comentário, 150–159
- Linha de comentário, 146–147
- Estilo de comentário, 287–288
- Ligação comunicacional, 14
- Fatoração em tempo de compilação, 188–192
- Compiladores, 34, 116–119
- Palavras compiladoras, comentários para, 158–159
- Programação por componentes, 20–23
- Componentes:
  - decomposição por, 72–88
  - compartilhamento, 214–216
- Composição, 138
- Modelo conceitual, 46–59, 68, 131
  - definição de estrutura de dados, 59–60
  - definido, 46
  - definição de interface, 49–52
  - definição de regras, 52–59
- Condicionais, aninhamento e combinação de, 237–238
- `CONSTANT`, 268
- Restrições, 46
- Sinalizadores de controle, 174
- Fluxo de controle, 5
- Minimização de estruturas de controle, 230–261
  - calcular resultados, 242–244
  - instruções *case*, 239–240
  - tabelas de decisão, 245–251
  - dicionário, 234–236
  - estruturas de laço, 240–242
  - aninhamento e combinação de condicionais, 237–238
  - razões para, 230–231
  - reprojetar, 251–254
  - simplificação, 260–261
  - saídas estruturadas, 254–256
  - oportunidade (*timing*), 256–260
  - truques, 244
- Estruturas de controle:
  - escolha, 239
  - definidas, 270
  - fatoração, 174–175
  - fatorar código de dentro, 174–175
  - minimização, veja Minimização de estruturas de controle
- Cadeias contadas, 176–177
- Contagens versus terminadores, 241–242
- Acoplamento, 15
- Compiladores cruzados, 34
- Restrições do cliente, 46

## D

- Abstração de dados, 18
- Acoplamento de dados, 15
- Tratamento de dados, veja Pilhas de dados, Estruturas de dados
- Passagem de dados implícita, 19, 25
- Pilhas de dados, 19, 32
  - conceito de, 198–199
  - versus estruturas de dados, 201–204
  - definidas, 269
  - profundidade de, 199–201
  - desenhos, 204–206
  - variáveis locais e, 201–204
  - `PICK` e `ROLL`, 204
  - retorno, 206–207, 214
  - guardar e restaurar estados, 211–213
- Estruturas de dados: veja também Variáveis
  - versus cálculo versus lógica, 120–122
  - versus pilhas de dados, 201–204
  - definidas, 120
  - definição, 59–60
  - ocultar construção de, 25–27
  - operadores, 268, 269
- Dados, fatoração de, 172–173
- Diagramas de fluxo de dados, 49–51
- Comentário de estrutura de dados, 150, 155
- Datas, representação de, 146–147
- `DECIMAL`, 148–149
- Tabela de decisão, 55–59, 245–251
- Árvore de decisão, 55
- Decomposição, 138
  - por componente, 72–88
  - por complexidade sequencial, 88–90
- Palavras definidoras:
  - comentários para, 158
  - fatoração em tempo de compilação por meio de, 190
  - comprimento, 178–180
  - procedimento, 268
- Regra de sintaxe definições-consomem-argumentos, 114
- Projeto, veja Projeto detalhado, Projeto preliminar
- Dessy, Raymond E., 265
- Projeto detalhado, 100–134
  - algoritmos, 119–120
  - cálculos, 120–122
  - estruturas de dados, 120–122
  - demonstração de, 122–134
  - sintaxe do Forth, 110–119
  - lógica, 120–122
  - técnicas de resolução de problemas, 100–108
  - passos em, 110
- Ciclo de desenvolvimento, veja Ciclo de programação
- Cortar em cubos (*dicing*), 21
- Dicionário:
  - minimização de estruturas de controle com, 234–236
  - definido, 268–269
- Particionamento de disco, 144–145
- `DO LOOP`, 188, 190, 240
- `DOER/MAKE`, 220–227, 272–276
- Palavras burras, 235–236

## E

- Eletivas, 145–146
- `ELSE`, 270
- `EMIT`, 174–175
- Criptografia, 164
- Engenharia, veja Projeto detalhado; Projeto preliminar
- Tratamento de erros, 50
- Código de erro, 206
- `EXIT`, 140, 255, 274
- Regra de sintaxe expectativas-no-fluxo-de-entrada, 115–116
- Esperar (*expecting*), 156
- Palavras expressivas, 163

## F

- Fatoração, 172–195
  - em tempo de compilação, 188–192
  - critérios, 178–188
  - definida, 172
  - abordagem iterativa, 192–195
  - técnicas, 172–177
- `FALSE`, 169, 279
- `FH`, 278–279
- Sistema baseado em arquivos, 144
- Sinalizadores, 155, 174, 270
- Fluxogramas, 5
- Forth, 19–35
  - vantagens do, 29, 32
  - capacidade do, 32
  - programação por componentes, 20–23
  - tratamento de dados, veja Pilhas de dados, Estruturas de dados
  - como linguagem de projeto, 31
  - efeito sobre o pensamento, 264–265
  - questão da linguagem de alto nível, 27–31
  - chamadas implícitas, 19
  - passagem implícita de dados, 19–20
  - ocultação de informação, 16–18, 24, 182–184
  - léxico, 22–23
  - visão geral do, 268–270
  - desempenho do, 32–34
  - ciclo de programação, veja Ciclo de programação
  - tamanho do, 34
  - velocidade do, 32
  - estilo, veja Implementação
  - sintaxe, 110–119
- FORTRAN, 3, 5
- Força funcional, 14–15
- Funções:
  - fatoração de, 174, 177
  - execução vetorizada, 220–221
- Abordagem “*fun-down*”, 91


## G

- Variáveis globais, 209–211
- Comandos `GO TO`, 5, 6

## H

- Ham, Michael, 209, 264
- Restrições de hardware, 46
- Harris, Kim, 39, 136
- Hart, Leslie, 107
- Projeto hierárquico entrada-processo-saída, 15–16
- Linguagens de alto nível:
  - desenvolvimento de, 3, 5
  - Forth como, 27–31
- *How to Solve It* (Polya), 100
- Valores híbridos, 243–244
- Nomes com hífen, 166–167

## I

- Implementação, 136–170
  - escolha de nomes, 163–168
  - convenções de comentário, 150–159
  - fatoração, veja Fatoração
  - organização da listagem, 136–146
  - disposição da tela, 146–150
  - formato vertical versus formato horizontal, 159–163
- Chamadas implícitas, 19
- Passagem implícita de dados, 19–20
- Indentação, 149–150, 286
- `INDEX`, 145
- Ocultação de informação, 16–18, 24, 85, 182–184
- Projeto entrada-processo-saída, hierárquico, 15–16
- Componente de interface, 85–88
- Definição de interface, 49–52, 101
- Léxico de interface, 209
- `INTERPRET`, 241
- Interpretadores, 118–119
- Abordagem iterativa, 39–40, 192–195

## J

- Johnson, Dave, 40–41, 52, 160
- Instruções de salto, 5, 6

## K

- Kogge, Peter, 44–45, 208–209

## L

- LaManna, Michael, 65
- Laxen, Henry, 164
- `LEAP`, 279
- Pensamento em “níveis”, limites do, 90–95
- Léxicos, 22–23, 110–119, 138
- Comentário linha a linha, 161
- Organização da listagem, 136–144
- `LIT`, 177
- Telas de carga, 138–144
  - de aplicação, 139–140
  - de capítulo, 140–144
- Variáveis locais, 201–204, 209–211
- Lógica, 120–122
- Ligação lógica, 14
- Laços, 5, 240–242, 270

## M

- Macro-montador, 3
- `MAKE`, 236
- Gerenciabilidade, 5
- `MAX`, 244
- `MIN`, 244
- Mnemônicos, 3
- Modularidade, veja Programação estruturada
- Moore Products Company, 142
- Moore, Charles, 27, 52, 60–63, 90–91, 119, 133, 143, 149, 164–166, 170, 178–181, 188, 193–195, 198, 209–212, 230–231, 235, 240, 243–244, 250–252, 254–255, 261
- Laços de múltiplas saídas, 175
- Módulo multiprocedimento, 18
- *Mythical Man-Month, The*, Brooks, 68

## N

- Nomeabilidade, 181–182
- Arquivos nomeados, armazenamento de código-fonte em, 144
- Nomes:
  - escolha, 163–167
  - fatoração de, 176–177
- Convenções de nomenclatura, 167–168, 288–290
- Comentários narrativos, 151, 160–161
- Aninhamento de condicionais, 237–238
- Bloco seguinte, 143
- Regra de sintaxe números-precedem-nomes, 111

## O

- Objeto, 92
- `OFF`, 169
- `ON`, 169
- Tabela de dados unidimensional, 245–246

## P

- Parnas, David, 16, 18, 20
- Pascal, 8
- Repetição de padrão, 181
- Desempenho, 32–34
- Frases, 164–165
- `PICK`, 204
- Planejamento:
  - limitações do, 42–45
  - valor do, 40–42
- Polya, G., 100
- Notação pós-fixa, 111–113
- Prefixos, 168
- Projeto preliminar, 72–95
  - decomposição por componente, 72–88
  - decomposição por complexidade sequencial, 88–90
- Pressupor (*presuming*), 156
- Técnicas de resolução de problemas, veja também Projeto detalhado, 100–108
- Lógica de arranjo programável (PAL), 119
- Ciclo de programação:
  - análise, veja Análise
  - projeto detalhado, veja Projeto detalhado
  - implementação, veja Implementação
  - abordagem iterativa, 39–40
  - limitações do planejamento, 42–45
  - fases, 38–39
  - projeto preliminar/decomposição, veja Projeto preliminar
  - valor do planejamento, 40–42
- Prototipação, 31
- Pseudocódigo, 51–52
- Comentário de propósito, 151, 156–157

## Q

- Quantização, 63

## R

- Reprojetar para minimizar estruturas de controle, 251–254
- Carga relativa, 140–144
- Requisitos, 46
- Pilha de retorno, 206–207, 211
- Microprocessador baseado em Forth Rockwell R65F11, 34
- `ROLL`, 204
- Problema de cálculo de numerais romanos, 122–134
- Definição de regras, 52–59, 101

## S

- Sanderson, Dean, 240, 241
- Procurar por (*scanning-for*), 156
- Cronograma, 66–68
- Telas, 23
  - disposição, 146–150
  - de carga, veja Telas de carga
  - numeração, 145
- Ligação sequencial, 15
- Complexidade sequencial, decomposição por, 88–90
- Compartilhamento de componentes, 214–216
- Simplicidade, 60–65, 260–261
- Comandos de salto (*skip*), 140, 278
- Ciclo de desenvolvimento de software, veja Ciclo de programação
- Elegância do software, história da, 2–18
  - abstração, 3–5
  - gerenciabilidade, 5
  - mnemônicos, 2–3
  - poder, 3
  - programação estruturada, veja Programação estruturada
- Regra de sintaxe fonte-precede-destino, 115
- Espaçamento, 149–150, 286
- Programas “espaguete”, 5
- Velocidade, 32
- Nomes por extenso, 165–166
- Padrões de abreviação de pilha, 153, 286–287
- Efeito na pilha, 152
- Notação de pilha, 151
- Retrato da pilha, 151–152
- Comentário de efeito na pilha, 150, 152–154
- Pilhas, veja Pilhas de dados
- Carimbo (*stamp*), 146–147
- Starling, Michael, 43–44
- `STATE`, 236
- Tabela de estados, 216–219
- Stolowitz, Michael, 119
- Entrada de cadeia, recebimento de, 156
- Estrutura, superficialidade da, 18
- Diagrama de estrutura, 15–16
- Análise estruturada, 50–51
- Inglês estruturado, 53–54
- Saídas estruturadas, 254–256
- Programação estruturada (modularidade), 5–22
  - características da, 5–9
  - versus programação por componentes, 21–22
  - acoplamento, 15
  - força funcional, 14–15
  - projeto hierárquico entrada-processo-saída, 15–16
  - ocultação de informação, 16–18
  - nova visão da, 18
  - premissas da, 6
  - sub-rotinas, 9–12
  - refinamento sucessivo, 12
  - projeto *top-down*, 9
  - escrevibilidade, 8–9
- Stuart, LaFarr, 63
- Sub-rotinas, 9–12
- Refinamento sucessivo, 12
- Sufixos, 168
- Símbolos, pronúncia dos, 290
- Sintaxe do Forth, 110–119

## T

- Compiladores para alvo, 34
- Teleska, John, 41–43, 49–50
- Terminadores versus contagens, 241–242
- Regra de sintaxe texto-segue-nomes, 113
- Tesauro, 164
- `THRU`, 143
- Projeto *top-down*, 9
- Truques, 244
- `TRUE`, 169, 279
- Tabela de dados bidimensional, 246–247
- Tabela de decisão bidimensional, 247–250

## V

- Possibilidades de variável, notação de, 153–154
- Variáveis:
  - globais, 209–211
  - locais, 201–204, 209–211
  - problema com, 207–209
  - guardar e restaurar estados, 211–213
  - tabela de estados, 216–219
- `VARIABLE`, 268
- Execução vetorizada, 220–221
- Execução vetorizada, 90
- Formato vertical versus formato horizontal, 159–163

## W

- Pensamento de cérebro inteiro, 107
- Wirth, Niklaus, 8
- `WITHIN`, 169, 279
- Palavras:
  - escolha de nomes, 163–168
  - definidoras, veja Palavras definidoras
  - ordenação, 113
- Trabalhar de trás para a frente, 103–104
- Trabalhar de frente para trás, 103
- Escrevibilidade, 8–9

## Z

- Numeração relativa a zero, 114–115
