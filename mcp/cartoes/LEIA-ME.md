# Formato do cartão de família (`imperium_ajuda('<família>')`)

O cartão é uma página de receitas prontas. Quem lê copia a expressão, troca o argumento e usa, sem abrir o `LEIA-ME.md` nem o fonte.

**Como chega à IA** (`mcp\Imperium-Mcp.st`): a `ImperiumMcp` só repassa `ImperiumAjuda texto: '…'` ao servidor; quem responde é a imagem **`Imperium`**. Os cartões entram nela na montagem e a consulta não lê o disco. A `ImperiumMcp` não precisa ser remontada. Até a `Imperium` ser remontada, o cartão só aparece numa cópia da imagem.

## Onde fica
- Um arquivo por família: `G:\Meu Drive\Imperium\mcp\cartoes\<nome>.txt`, UTF-8 sem BOM.
- `<nome>` = nome da pasta da família (`planilha`, `ponte_banco`). A família `cad` tem um cartão só para os 13 módulos.
- A lista das famílias é o `_familias.txt`, na mesma pasta (nome, categorias, pasta, apelidos, frase até 45 caracteres). Família nova = uma linha nova.
- Família sem cartão continua respondendo com a lista das classes. Não crie arquivo vazio.
- Cartões que não fazem parte do repositório (extensão local): pasta própria indicada pela variável `IMPERIUM_CARTOES_EXTRA` (várias separadas por `;`),
  com `_familias.txt` próprio (opcional; linha de família de mesmo nome troca a desta pasta) e `<família>.txt` (cartão de mesmo nome troca o desta pasta).

## Gabarito
```
<nome>: para que serve, em uma frase.
Entrada: ImperiumClasse (o que é); ImperiumOutra (o que é).

1. O que a receita faz
> expressão completa, com argumento de exemplo
= resposta esperada, em uma linha
# contem: pedaço da resposta que o teste procura
2. …
> …
= …
# programa: Excel

Cuidado: o que faz errar (opcional).
Antigo: o que continua no método antigo, e qual.
Mais: engenharia\<nome>\LEIA-ME.md
```

| Linha | Regra |
|---|---|
| 1ª | começa por `<nome>: ` |
| `Entrada: ` | obrigatória, uma só; toda classe `Imperium…` citada tem de existir na imagem |
| `> ` | a expressão; pode ocupar várias linhas, cada uma com `> `. O que está aí é o que roda |
| `= ` | obrigatória, uma linha por receita; pode ser encurtada com `…`, mas vem de uma resposta real |
| `Antigo: ` | obrigatória, uma só. Copie o que o `LEIA-ME.md` diz que ficou de fora; nada ficou de fora = diga isso |
| `Mais: ` | obrigatória, uma só; caminho a partir da raiz do Imperium, tem de existir |
| outras (`Opções:`, `Cuidado:`, `Juntar:`) | livres |
| começa por `#` | só para o teste; quem consulta não vê |

**Limites**: até **2.500 caracteres** visíveis (as linhas `#` não contam); de **3 a 6 receitas**.

### Linhas do teste (logo depois do `= ` da receita)
- `# contem: texto`: a resposta (`printString`, até 6.000 caracteres) tem de trazer esse texto. Pode repetir. Obrigatória em receita que roda. Escolha o que não muda com o tempo (um valor de arquivo fechado), não uma contagem que cresce.
- `# programa: AutoCAD`: depende de programa pesado (AutoCAD, Civil 3D, Revit, Excel, Word, Project, Outlook, navegador). Não roda; o teste só confere que compila e que as mensagens existem. Copie do `LEIA-ME.md`, onde já foi ensaiada.
- `# arquivo: planilha.xlsx = C:\exemplo\planilha.xlsx`: copia o original para a pasta de teste antes de rodar. É assim que se usa arquivo de verdade: sempre por cópia. Original que não existe = a receita não roda e conta como `DEPENDE` (os exemplos de `C:\exemplo\` não vêm no repositório: ponha os seus lá para rodar).
- `# limite: 200`: segundos da receita (padrão 110).
- `# nota: …`: recado para quem mantém.

**Caminhos**: na receita escreva `C:\x\…`. No teste, `C:\x\` vira `%LOCALAPPDATA%\imperium_trabalho\imperium_cartoes\<nome>\`. Escreva sempre com a barra no fim da pasta (`C:\x\a.pdf`, nunca só `C:\x`: o teste não troca). O que a receita grava vai para `C:\x\saida\…` (a pasta existe e é esvaziada a cada rodada).

## Exemplo preenchido
O `ponte_banco.txt` da pasta é um modelo completo (5 receitas, banco que todo PostgreSQL tem). Um trecho:
```
ponte_banco: consulta a um PostgreSQL como objeto, só leitura, conexão já configurada (arquivo de IMPERIUM_PG_ENV).
Entrada: ImperiumPontePg (use ImperiumPontePg default); a consulta devolve ImperiumPgResultado.

1. Um valor só, com parâmetro
> ImperiumPontePg default valor: 'select count(*) from pg_catalog.pg_type where oid < $1' args: {30}
= 14
# contem: 14

Antigo: gravar e carregar o banco ficam de fora (as cargas têm rotina própria).
Mais: nucleo\ponte_banco\LEIA-ME.md
```

## Como testar
Numa **cópia sua da imagem** (nunca a `Imperium` nem a porta 47300; o teste recusa), pelo Bash:
```bash
export CUIS_EVAL_PORT=<sua porta> CUIS_EVAL_IMAGE=<sua cópia> CUIS_EVAL_TOKEN_FILE="<seu token>"
bash "G:/Meu Drive/Imperium/mcp/testa_cartoes.sh" pdf            # um ou mais nomes; sem nome = todos
```
Lê os arquivos do disco: gravou, testou, sem recarregar nada. Resposta: uma linha por falha, uma por cartão e o placar `OK n / FALHA n / DEPENDE DE PROGRAMA n` (programa pesado ou arquivo de exemplo que falta). O cartão está pronto com **FALHA 0**. Para ver como a IA vai recebê-lo, depois do teste: `bash "G:/Meu Drive/Imperium/servidor/imperium.sh" -bruto -max 0 "ImperiumAjuda texto: 'pdf'"`.

## Conteúdo
- Receitas = as tarefas mais pedidas da família, com argumentos de verdade; junte passos numa chamada só quando couber (é onde o Imperium ganha).
- Não prometa o que o `LEIA-ME.md` diz que ficou de fora ou que não foi provado.
- Regras medidas: Civil 3D em projeto inteiro pelo método anterior; Revit com estrutura, instalações, terreno ou vários pavimentos pelo anterior; editar e gravar arquivo grande pelas ferramentas comuns.
- Receita que envia, aprova, apaga ou grava no banco ou em pasta de arquivos de verdade não entra. Nome de pessoa, dado pessoal, senha e token também não.
- Português, frases curtas, sem marca de IA e sem emoji.
- Receita que falha por defeito da família: tire do cartão e corrija a família à parte.
