# Frase ou ficha? (25/12/2026)

As duas formas já funcionam e fazem exatamente a mesma coisa por dentro (o teste confere que a frase e a ficha dão o mesmo SQL).
A diferença é só no jeito de escrever. Abaixo, os mesmos 3 casos escritos das duas formas, com a resposta esperada.

## Caso 1: quantos tipos há de cada tamanho (banco)

| Frase | Ficha |
|---|---|
| `do banco, tabela pg_catalog.pg_type, onde oid < 30, conte por typlen, ordenado por typlen` | `fonte: banco pg_catalog.pg_type`<br>`onde: oid < 30`<br>`contar: sim`<br>`agrupar: typlen`<br>`ordem: typlen` |

Resposta (igual nas duas):

    linha 1: 7 linhas x 2 colunas
    typlen	contagem
    -1	3
    1	2
    2	1
    4	5
    6	1
    8	1
    64	1

## Caso 2: os 5 maiores arquivos .st de uma pasta, olhando as subpastas

| Frase | Ficha |
|---|---|
| `da pasta "G:\Meu Drive\Imperium", arquivos *.st com subpastas, os 5 maiores, colunas nome tamanho` | `fonte: pasta "G:\Meu Drive\Imperium"`<br>`arquivos: *.st com subpastas`<br>`maiores: 5`<br>`colunas: nome, tamanho` |

Resposta: as 5 linhas com nome e tamanho, e "(de 33)" dizendo quantos arquivos havia.

## Caso 3: quais nomes da minha lista NÃO são tipos do banco (cruza arquivo com banco)

| Frase | Ficha |
|---|---|
| `do arquivo "...\itens_conferir.txt", onde linha não está em (do banco, tabela pg_catalog.pg_type, onde oid < 30, colunas typname)` | `ficha: tipos`<br>`fonte: banco pg_catalog.pg_type`<br>`onde: oid < 30`<br>`colunas: typname`<br><br>`ficha: fora`<br>`fonte: arquivo "...\itens_conferir.txt"`<br>`onde: linha não está em tipos.typname` |

Resposta (igual nas duas): `nao_tipo` e `xyz`.

## O que cada uma faz melhor

- **Frase**: curta, cabe numa linha, lê-se como se fala. Boa para pergunta rápida e para a IA mandar de uma vez. Na medição de 25/12/2026, com três casos deste formato, texto + resposta deram 170, 266 e 266 caracteres
  na frase contra 172, 268 e 294 na ficha: empate nos simples, frase menor no cruzamento.
  Cruzar duas ilhas cabe na mesma linha, com a outra pergunta entre parênteses.
- **Ficha**: cada coisa na sua linha, com nome. Mais fácil de ler depois, de mudar um pedaço (trocar só o `limite:`) e de guardar como modelo.
  O erro aponta a linha exata da chave errada (ex.: `ordenar:` → "você quis dizer 'ordem'?"). Encadear vários passos com nome fica natural.

## Onde cada uma quebra

- **Frase**: pergunta grande vira linha comprida e difícil de ler; parênteses dentro de parênteses cansam; a vírgula separa as partes, então
  lista de colunas vai com espaço (`colunas a b c`), não com vírgula.
- **Ficha**: para pergunta pequena é mais comprida (4 linhas onde a frase usa 1); uma chave só por ficha (duas contas pedem duas fichas);
  cruzar exige dar nome à outra ficha.
- **As duas**: só fazem o que a gramática prevê (ler, filtrar, contar, somar, média, ordenar, cortar, cruzar). Nada grava, apaga ou envia.
  O que sair disso continua sendo trabalho para Smalltalk direto.

## Terceira forma (texto livre) — só nota de desenho

O dono escreve do jeito que quiser ("quais nomes da minha lista não são tipos do banco?") e a **IA de fora** (a que conversa com ele)
traduz para frase ou ficha, chama `explicar` para mostrar o que vai rodar e só depois roda. Nada disso entra no Imperium: ele continua
sem chamar modelo de IA; recebe sempre frase ou ficha, que são conferíveis. O erro em português com "aqui cabem: ..." serve para a própria
IA corrigir a tradução sozinha numa segunda tentativa.

## Recomendação (3 linhas)

1. Adotar a **frase** como forma principal: é a mais curta para a IA e a mais natural para ler.
2. Manter a **ficha** para o que se guarda e se repete (modelos, rotinas de vários passos com nome): o motor é o mesmo, não custa nada.
3. Usar a terceira forma só na conversa: o dono fala solto, a IA escreve a frase, mostra o `explicar` e roda.
