# Linguagem de texto simples do Imperium (25/12/2026)

`Imperium-Linguagem.st` compila texto em português para objetos e blocos do Smalltalk, em duas formas que fazem a mesma coisa:
**frase** (uma por linha, cláusulas separadas por vírgula) e **ficha** (linhas `chave: valor`). As duas viram o mesmo
`ImperiumRoteiro` de `ImperiumConsulta`s; o banco recebe SELECT com `$1, $2...` (valores citados pela ponte, só leitura) e as outras
ilhas (pasta, arquivo, comando) recebem blocos `[:linha | ...]`. Para decidir entre as duas formas, ver `COMPARACAO.md`.

## Usar

    ImperiumLinguagem rodar: texto.      "compila e roda; devolve texto curto (ou 'ERRO linha n: ...')"
    ImperiumLinguagem explicar: texto.   "o SQL, o comando ou os passos, SEM executar"
    ImperiumLinguagem compilar: texto.   "ImperiumRoteiro; descobre sozinho se é frase ou ficha (ImperiumFrase / ImperiumFicha para forçar)"
    (ImperiumLinguagem compilar: t) executar.   "última ImperiumTabela (colunas, linhas, coluna:, registros, texto: n)"
    ImperiumLinguagem ponte: umaPonte.   "troca a ImperiumPontePg (padrão: ImperiumPontePg default, configurada pela ponte do banco)"

Carregar: `carrega.st` (FFI, as duas pontes se faltarem, a linguagem). Testar:
`roda_cuis.ps1 -Script G:\Meu Drive\Imperium\nucleo\linguagem\teste.st -Imagem agente_L -Recriar` → `OK 69 / FALHA 0`,
resultado em `%LOCALAPPDATA%\imperium_trabalho\imperium_L\teste_resultado.txt`. Exemplos com a conta: `exemplos.st` (depois do teste).

## Gramática

**Frase** = fonte, depois cláusulas separadas por vírgula, em qualquer ordem (rodam sempre na ordem filtro → conta → ordem → limite → colunas).

- Fontes: `do banco, tabela esq.tabela` · `da pasta "..."` · `do arquivo "..."` (`.csv`/`.tsv`: a 1ª linha dá as colunas; senão `numero`, `linha`) · `rode "programa args" [em "pasta"]` · `rode no powershell|python|cmd|bash "..." [em "pasta"]` · `de <nome>` · `mostre <nome>`.
- Cláusulas: `onde <cond> e <cond>` · `linhas contendo "x"` / `linhas sem "x"` · `arquivos *.st [com subpastas]` · `conte [por a e b]` · `some c [por ...]` · `média de c [por ...]` · `ordenado por c [decrescente]` · `os N maiores|menores [por c]` · `os primeiros N` · `colunas a b c` · `guarde como <nome>` · `mostre [N]`.
- Condição: `c = 40` (`<> > < >= <=`), valores número, `"texto"`, `aaaa-mm-dd`, `verdadeiro`, `falso`, `nulo`; `c contém | não contém | começa com | termina com "x"` (sem acento nem caixa); `c [não] está em <nome>[.coluna]` ou `c [não] está em (outra frase)` (cruza ilhas; banco dentro de banco vira um SQL só).

**Ficha** = linhas `chave: valor`; linha em branco ou `ficha: <nome>` começa outra; `#` é comentário. Chaves: `ficha`, `fonte`
(`banco esq.tabela`, `pasta "..."`, `arquivo "..."`, `comando "..." [em "..."]`, `powershell|python|cmd|bash "..."`, `<nome de outra ficha>`),
`arquivos`, `onde` (mesma condição da frase), `contendo`, `contar: sim`, `somar`, `média`, `agrupar`, `ordem: c [decrescente]`, `limite`,
`maiores|menores: N [por c]`, `colunas: a, b`, `mostrar: sim|não|N`, `guardar`. O nome da ficha é o nome guardado.

Mostra: o que tem `mostre`/`mostrar: sim` e o último (se não disser `mostrar: não`); resposta = cabeçalho + até 10 linhas (TAB).
Erro: `linha 2: não entendi 'ordene' (você quis dizer 'ordenado por <coluna>'?); aqui cabem: onde, some <coluna>, conte, ...`;
coluna errada do banco traz a lista das colunas da tabela.

**Nome de coluna (28/12/2026)**. Fora do banco (planilha, CSV, pasta, comando, resultado guardado), o nome casa nesta ordem: exato; sem caixa, acento
nem símbolo (`Item` = `item`, `medido` = `% medido`, `valor_total` = `Valor Total`); a única coluna cujo nome começa por essas palavras
(`valor` = `valor (r$)`; ambíguo ou só meia palavra não casa). Nome com espaço ou símbolo, tal como está no cabeçalho, vai entre colchetes:
`onde [Valor (R$)] > 100`, `colunas item [% medido]`; `R$`, `%medido` e `nº` também servem sem colchete. A resposta usa o nome do cabeçalho.
**No banco o nome vai ao SQL como está**: só letras, dígitos e `_`, casamento exato (colchete ou símbolo = `no banco, nome de coluna é só letras, dígitos e _`).

## Cadastrar fonte nova (sem mexer no analisador)

Uma fonte é uma palavra que entra depois de `do|da|de|dos|das` na frase (`da planilha "C:\x.xlsx"`) e depois de `fonte:` na ficha
(`fonte: planilha "C:\x.xlsx"`). `pasta` e `arquivo` já entram assim. Dois jeitos, no `carrega.st` do pacote dono da fonte
(depois de carregar a linguagem):

    "1. por bloco: recebe o texto entre aspas e devolve as linhas"
    ImperiumLinguagem registraFonte: 'pagina' bloco: [:endereco | ImperiumNavegador textoDe: endereco]
        colunas: #('numero' 'linha') explica: 'texto da página, uma linha por registro'.
    "2. por classe: subclasse de ImperiumFonte com fonteDe: (lado de classe), lerEm:consulta:, explicar e, se souber, colunasConhecidasEm:"
    ImperiumLinguagem registraFonte: 'planilha' classe: ImperiumFontePlanilha.
    ImperiumLinguagem esqueceFonte: 'pagina'.

- O bloco (ou `lerEm:consulta:`) pode devolver: `ImperiumTabela`; qualquer objeto com `colunas` e `linhas` (`ImperiumPgResultado`); coleção de
  dicionários; matriz (Array de linhas, 1ª linha = nomes das colunas, como o `Range Value` do Excel); coleção de textos (`numero`, `linha`);
  texto (uma linha por registro). Erro dentro da fonte sai numa linha: `passo 2 de 2 (linha 2): 'quebra': a fonte falhou: ZeroDivide...`.
- `colunas:` (opcional) deixa a compilação conferir os nomes antes de rodar; sem ele, a conferência fica para a execução.
- O cadastro recusa palavra da gramática (`banco`, `comando`, `python`, chaves da ficha…) e `guarde como` recusa nome igual a uma fonte.
- **Planilha do Excel**: a fonte `planilha` é cadastrada pelo `nucleo\programas\carrega.st` (`da planilha "C:\x.xlsx|Aba"`). Desde 28/12/2026 o
  `.xlsx`/`.xlsm` é lido direto do arquivo, sem Excel; o Excel só entra para `.xls` e fórmula sem valor guardado (`nucleo\programas\LEIA-ME.md`).
  Navegador (`nucleo\navegador\`): mesmo caminho do jeito 1 acima.

## Roteiro de vários passos

Várias frases (uma por linha) ou várias fichas numa chamada só viram um `ImperiumRoteiro`: o resultado guardado (`guarde como`, nome da ficha)
alimenta os passos seguintes (`de b42`, `está em b42.item`). A resposta é uma só: a do último passo (e dos que dizem `mostre`).
`resumo` dá uma linha por passo (nome, linhas, ms). Erro diz o passo, a linha e o porquê, em uma linha: `passo 2 de 3 (linha 2): '...': esse
arquivo não existe`; na compilação, `passo 3 (linha 3): não entendi 'ordene' ...` (o total ainda não se sabe). Resultado do banco que é
guardado ou usado como conjunto vem inteiro (até 10.000 linhas); o que é só mostrado vem com 200 e o cabeçalho diz `(de N)`.

## O que foi medido e o que não foi testado

- 69 verificações (22 delas de erro: 31 a 46, 59, 60, 62, 64, 66 e 67). Na medição de 25/12/2026 (15 exemplos do mesmo formato dos de baixo, sobre um banco de trabalho), texto + resposta somaram **87 %** dos caracteres do que a IA escreveria e leria
  hoje com SQL e PowerShell bem feitos (sem contar envelope de ferramenta). Ganha em CSV (55–57 %), pasta (79–80 %), cruzamento
  banco × arquivo (78–87 %) e encadeamento (60 %); perde na consulta simples ao banco (108–119 %), no git log (125–126 %) e no
  cruzamento pasta × arquivo (118–133 %), que o PowerShell já resolve numa linha. O ganho maior é outro: uma chamada
  em vez de duas no cruzamento, o `explicar` para conferir antes, e a lista que cruza não precisa ser colada no SQL (o custo
  "sem Imperium" do F6/F8 cresce com o tamanho da lista; o do Imperium, não).
- Também testados: `rode no cmd` e `rode no bash`; CSV com aspas, vírgula e aspas duplas dentro do campo; número com vírgula decimal
  (`1.234,56`; com vírgula, o ponto só vale como milhar; sem vírgula, o ponto é decimal, como no banco); pasta com 20.050 arquivos (lê os 20.000
  primeiros e o cabeçalho avisa `[aviso: a pasta tem 20050 arquivos; ...]`; 183 ms); padrão de nome com `?` (um caractere) e `*`.
- Não testado: campo de CSV que quebra linha dentro das aspas (não é suportado), consulta longa no banco (vale o `statement_timeout` da ponte).
- Forma 3 (texto livre → frase ou ficha): nota de desenho em `COMPARACAO.md`; nada chama modelo de IA de dentro do Imperium.

## Exemplos

`exemplos.st` roda os 15 exemplos abaixo e grava `exemplos_resultado.md` (resposta de cada um e a conta de caracteres contra o SQL ou o
PowerShell equivalente). O banco dos exemplos é o catálogo que todo PostgreSQL tem (`pg_catalog.pg_type`; os tipos de oid abaixo de 30
são sempre os mesmos 14), e os arquivos de apoio são os que o `teste.st` cria em `%LOCALAPPDATA%\imperium_trabalho\imperium_L\`
(`notas.csv`, `itens_conferir.txt`, `esperados.txt`).

### F1 - banco: conta por tamanho do tipo

    do banco, tabela pg_catalog.pg_type, onde oid < 30, conte por typlen, ordenado por typlen

Resposta:

    linha 1: 7 linhas x 2 colunas
    typlen	contagem
    -1	3
    1	2
    2	1
    4	5
    6	1
    8	1
    64	1

### F2 - banco: os 3 maiores por oid

    do banco, tabela pg_catalog.pg_type, onde oid < 30, colunas oid typname typlen, os 3 maiores por oid

Resposta:

    linha 1: 3 linhas x 3 colunas
    oid	typname	typlen
    29	cid	4
    28	xid	4
    27	tid	6

### F3 - pasta: os 5 maiores .st, com subpastas

    da pasta "G:\Meu Drive\Imperium", arquivos *.st com subpastas, os 5 maiores, colunas nome tamanho

Resposta: `linha 1: 5 linhas x 2 colunas (de N)` e as 5 linhas com nome e tamanho; o `(de N)` diz quantos arquivos havia.

### F4 - comando: git log filtrado

    rode "git log --oneline -30" em "G:\Meu Drive\Imperium", linhas contendo "corrige", os primeiros 3

Resposta: colunas `numero` (linha da saída do git) e `linha` (o texto), só as 3 primeiras que contêm "corrige".

### F5 - arquivo csv: soma por filial das notas acima de 100

    do arquivo "%LOCALAPPDATA%\imperium_trabalho\imperium_L\notas.csv", onde valor > 100, some valor por filial

Resposta:

    linha 1: 2 linhas x 2 colunas
    filial	soma
    01	493000.75
    02	1013480.75

### F6 - cruza banco x arquivo: nomes da lista que não são tipos do banco

    do arquivo "%LOCALAPPDATA%\imperium_trabalho\imperium_L\itens_conferir.txt", onde linha não está em (do banco, tabela pg_catalog.pg_type, onde oid < 30, colunas typname)

Resposta:

    linha 1: 2 linhas x 2 colunas
    numero	linha
    4	nao_tipo
    6	xyz

### F7 - cruza pasta x arquivo: arquivos esperados que faltam na pasta

    do arquivo "%LOCALAPPDATA%\imperium_trabalho\imperium_L\esperados.txt", onde linha não está em (da pasta "G:\Meu Drive\Imperium\nucleo\pontes", colunas nome)

Resposta:

    linha 1: 2 linhas x 2 colunas
    numero	linha
    4	Imperium-PonteJson.st
    5	exemplos.st

### F8 - encadeado: guarda os tipos e confere a lista contra eles

    do banco, tabela pg_catalog.pg_type, onde oid < 30, colunas typname typlen, guarde como tipos
    do arquivo "%LOCALAPPDATA%\imperium_trabalho\imperium_L\itens_conferir.txt", onde linha está em tipos.typname

Resposta:

    linha 2: 4 linhas x 2 colunas
    numero	linha
    1	bool
    2	int4
    3	text
    5	int8

### K1 a K7 - as mesmas perguntas em ficha

    fonte: banco pg_catalog.pg_type
    onde: oid < 30 e typlen > 0
    somar: typlen
    agrupar: typbyval

    fonte: banco pg_catalog.pg_type
    onde: oid < 30 e typlen > 0
    média: typlen
    agrupar: typcategory
    maiores: 2

    fonte: pasta "G:\Meu Drive\Imperium"
    arquivos: *.st com subpastas
    maiores: 5
    colunas: nome, tamanho

    fonte: comando "git log --oneline -30" em "G:\Meu Drive\Imperium"
    contendo: "corrige"
    limite: 3

    fonte: arquivo "%LOCALAPPDATA%\imperium_trabalho\imperium_L\notas.csv"
    agrupar: fornecedor
    somar: valor
    maiores: 2

    ficha: tipos
    fonte: banco pg_catalog.pg_type
    onde: oid < 30
    colunas: typname

    ficha: fora
    fonte: arquivo "%LOCALAPPDATA%\imperium_trabalho\imperium_L\itens_conferir.txt"
    onde: linha não está em tipos.typname

    ficha: nomes
    fonte: pasta "G:\Meu Drive\Imperium\nucleo\pontes"
    colunas: nome

    fonte: arquivo "%LOCALAPPDATA%\imperium_trabalho\imperium_L\esperados.txt"
    onde: linha não está em nomes.nome

O K5 responde `Beta Aços 1000980.75` e `Alfa Cimentos 493000.75` (`(de 4)` no cabeçalho); o K6 dá o mesmo que o F6.

#### explicar (sem executar)

`ImperiumLinguagem explicar:` mostra os passos e o SQL com os parâmetros, sem ir ao banco. Para o F6:

    linha 1:
      1. arquivo "...\itens_conferir.txt" (uma linha por registro: numero, linha)
      2. filtro: linha não está em (banco: select typname from pg_catalog.pg_type where oid < $1)
