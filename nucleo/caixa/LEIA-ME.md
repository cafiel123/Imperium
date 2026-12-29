# Caixa: arquivos, números, hash e banco (família W01)

Base das outras famílias. Categoria `Imperium-Caixa`, 16 classes: listagem, publicação com SHA-256, número e data no padrão brasileiro, texto,
CSV, hash, caminhos, inventário de pasta, janelas, Excel em instância própria e consulta ao PostgreSQL só leitura.

- **Carregar**: `ChangeSet fileIn: 'G:\Meu Drive\Imperium\nucleo\caixa\carrega.st' asFileEntry` (numa chamada; usar na seguinte).
  Pede na imagem: sistema, ponte_banco, linguagem e programas (já estão na `Imperium`).
- **Testar**: `imperium.sh -bruto -max 0 -t 400 -f teste.st` numa cópia da imagem (33 casos, mais 4 do banco quando a conexão padrão responde);
  `teste_excel.st` à parte (com `com.lock` e RAM abaixo de 58 %).
- **Caminho sempre completo** (`C:\…`): o relativo sairia da pasta do servidor. Erro é `ImperiumErro` de uma linha (banco: `ImperiumPgErro`).
- **Comandos não convertidos**: `ImperiumCaixa cx:` repassa ao `cx.py` externo, procurado em `IMPERIUM_SCRIPTS` (vazia = só o nome).

## Equivalências

| Linha de comando | Imperium |
|---|---|
| `cx.py lista` / `tmp` / `publica` | `ImperiumListagem`, `ImperiumCaminho tmp:`, `ImperiumCaixa publica:em:` |
| `cx.py img-folha` / `abre` | `ImperiumFolhaDeContato`, `ImperiumJanela abre:` |
| `cx.py` com a linha de sempre | `ImperiumCaixa cx: 'lista "C:\exemplo" --rec'` (mesmo texto de saída) |
| número, data, texto sem acento, tabela em Markdown | `ImperiumBr de: de:casas: data: mb:`, `ImperiumNome semAcento: norma: curto: tabelaMd:linhas: dobra:` |
| SHA-256, caminho real, saída livre, executável no PATH | `ImperiumHash arquivo:`, `ImperiumCaminho real: confereSaida:entradas: livre: executavel:` |
| rodar um processo | `ImperiumProcesso` (já existia) |
| inventário e comparação de pasta | `ImperiumInventario`, `ImperiumComparacao` |
| consulta SQL / tabela alinhada / tabelas de um esquema | `ImperiumBanco consulta:com:` / `texto:` / `tabelas:` |
| valores como o banco dá / ficha de arquivo | `ImperiumBanco cru:` / `ImperiumHash ficha:` |
| Excel invisível | `ImperiumExcelProprio com: [:xl \| …]` |

## API, com expressão e resposta

`W` = `%LOCALAPPDATA%\imperium_trabalho\imperium_inc\W01`; `⏎` = quebra de linha; `…` = cortado aqui.

### ImperiumBr: Número e data pt-BR
```
ImperiumBr de: 1234567.891
    → '1.234.567,891'
ImperiumBr de: 2345678.91 casas: 2
    → '2.345.678,91'
ImperiumBr reais: -1234.5
    → '-R$ 1.234,50'
ImperiumBr mb: 1300000
    → '1,2 MB'
ImperiumBr data: (Date year: 2026 month: 12 day: 26)
    → '26/12/2026'
ImperiumBr le: 'R$ 2.345.678,91'
    → 2345678.91
(ImperiumBr le: '0,10') + (ImperiumBr le: '0,20')
    → (3/10)
ImperiumBr le: '12.5'
    → ERRO: ImperiumErro: ImperiumBr: não é número no padrão brasileiro: 12.5
ImperiumBr momento: (ImperiumItem em: 'C:\exemplo\relatorio.pdf') quando
    → '13/12/2026 01:31'
ImperiumBr momentoComSegundos: (ImperiumItem em: 'C:\exemplo\relatorio.pdf') quando
    → '13/12/2026 01:31:08'
ImperiumBr momentoIso: (ImperiumItem em: 'C:\exemplo\relatorio.pdf') quando
    → '2026-12-13 01:31:08.415000'
```

### ImperiumNome: Texto, curinga e ordem
```
ImperiumNome semAcento: 'Relatório nº 5'
    → 'Relatorio no 5'
ImperiumNome minusculas: 'AÇÃO Ж'
    → 'ação ж'
ImperiumNome dobra: 'AÇÃO'
    → 'acao'
ImperiumNome norma: '  Peça  Nº 3 '
    → 'peca no 3'
ImperiumNome contem: 'relatorio' em: 'O RELATÓRIO 42'
    → true
ImperiumNome curto: 'texto comprido demais' em: 12
    → 'texto compr…'
ImperiumNome seguro: 'Projeto A: Bloco A/REV 03'
    → 'Projeto A_ Bloco A_REV 03'
ImperiumNome completa: 'ab' ate: 5
    → 'ab   '
ImperiumNome casa: 'ação.PDF' com: '*.pdf'
    → true
ImperiumNome ordena: #('b' 'A' 'á' 'a') por: [:t | t]
    → #('A' 'a' 'b' 'á')
ImperiumNome tabelaMd: #('item' 'R$') linhas: #(#('1.1' '2,00'))
    → '| item | R$ |⏎|---|---|⏎| 1.1 | 2,00 |'
```

### ImperiumCsv: CSV com `;`
```
ImperiumCsv ler: 'a;b\n1;"x;y"'
    → #(#('a' 'b') #('1' 'x;y'))
(ImperiumCsv lerArquivo: 'W\ex\t.csv') coluna: 'b'
    → #('x;y')
ImperiumCsv escrever: #(#('a' 'b;c') #(1 nil))
    → 'a;"b;c"
ImperiumCsv gravar: #(#('a' 'b') #(1 2)) em: 'W\ex\saida.csv'
    → 'W\ex\saida.csv'
```

### ImperiumHash: Hash
```
ImperiumHash arquivo: 'C:\exemplo\relatorio.pdf'
    → 'e9dc58728987028e863ca271f45626ca8f7db19caf711683be1ed9aeccbdd1de'
ImperiumHash arquivo: 'C:\exemplo\relatorio.pdf' algoritmo: #md5
    → 'e5656a0e556f1d9651ec6294b081f502'
ImperiumHash texto: 'abc'
    → 'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad'
ImperiumHash bytes: 'abc' asByteArray algoritmo: #sha1
    → 'a9993e364706816aba3e25717850c26c9cd0d89d'
ImperiumHash ficha: 'C:\exemplo\relatorio.pdf'
    → 'e9dc58728987028e863ca271f45626ca8f7db19caf711683be1ed9aeccbdd1de 11466 2026-12-13 01:31:08.415000'
ImperiumHash iguais: 'C:\exemplo\relatorio.pdf' e: 'D:\copia\relatorio.pdf'
    → true
```

### ImperiumCaminho: Caminhos
```
ImperiumCaminho absoluto: 'C:/x/../y/'
    → 'C:\y'
ImperiumCaminho real: 'C:\dados\planilha.xlsx'          (C:\dados é junção para D:\dados)
    → 'D:\dados\planilha.xlsx'
ImperiumCaminho mesmo: 'C:\dados\planilha.xlsx' que: 'd:\DADOS\Planilha.xlsx'
    → true
ImperiumCaminho dentro: 'C:\dados\sub\x.txt' de: 'D:\dados'
    → true
ImperiumCaminho confereSaida: 'C:\dados\planilha.xlsx' entradas: #('D:\dados\planilha.xlsx')
    → ERRO: ImperiumErro: a saída não pode ser a própria entrada (C:\dados\planilha.xlsx)
ImperiumCaminho livre: 'C:\exemplo\relatorio.pdf'
    → 'C:\exemplo\relatorio (2).pdf'
ImperiumCaminho nome: 'C:\x\Planilha REV 03.xlsx'
    → 'Planilha REV 03.xlsx'
ImperiumCaminho pastaDe: 'C:\x\Planilha REV 03.xlsx'
    → 'C:\x'
ImperiumCaminho semExtensao: 'C:\x\Planilha REV 03.xlsx'
    → 'C:\x\Planilha REV 03'
ImperiumCaminho extensao: 'C:\x\Planilha REV 03.XLSX'
    → '.xlsx'
ImperiumCaminho junta: 'C:\x' com: 'a.txt'
    → 'C:\x\a.txt'
ImperiumCaminho existe: 'C:\nada'
    → false
ImperiumCaminho ehPasta: 'C:\exemplo'
    → true
ImperiumCaminho garantePasta: 'W\ex\nova\sub'
    → 'W\ex\nova\sub'
ImperiumCaminho tmp: 'imperium_inc'
    → 'C:\Users\<nome>\AppData\Local\imperium_trabalho\imperium_inc'
ImperiumCaminho executavel: 'pdftotext'
    → 'C:\…\poppler-26.09.0\Library\bin\pdftotext.exe'
```

### ImperiumListagem: Listagem de pasta (itens = `ImperiumItem`: `nome caminho relativo ehPasta tamanho data quando desvio linha`)
```
ImperiumListagem em: 'W\ex'
    → ImperiumListagem W\ex
(ImperiumListagem em: 'W\ex') texto
    → '26/12/2026 03:42       <pasta>  fotos\⏎26/12/2026 03:42       <pasta>  nova\⏎26/12/2026 03:42       <pasta>  destino\⏎26/12/2026 03:42       <pasta>  peca\⏎26/12/2026 03:42        0,0 MB  antes.csv⏎26/12/2026 03:42        0,0 MB …
(ImperiumListagem em: 'W\ex') recursiva; filtro: '*.jpg'; recentes: 2; itens
    → ImperiumLista de 2 itens: ImperiumItem fotos\foto 4 ção.jpg (7,3 KB, 26/12/2026 03:42) | ImperiumItem fotos\foto 3 ção.jpg (7,1 KB, 26/12/2026 03:42)
(ImperiumListagem em: 'W\ex') recursiva; minimoMb: 0.01; arquivos
    → ImperiumLista de 0 itens
((ImperiumListagem em: 'W\ex') tabela) texto: 2
    → '8 linhas x 3 colunas⏎nome	tamanho	data⏎fotos		26/12/2026 03:42⏎nova		26/12/2026 03:42⏎... mais 6 linhas'
(ImperiumListagem em: 'W\ex') tamanho
    → 2331
(ImperiumListagem filhosDe: 'W\ex\peca') first
    → ImperiumItem peca.txt (10 B, 26/12/2026 03:42)
```

### ImperiumInventario: Inventário e comparação (`ImperiumComparacao`: `incluidos excluidos alterados movidos soData resumo texto gravar:`)
```
(ImperiumInventario de: 'W\ex\fotos' em: 'W\ex\inv.csv') comHash; excluir: '*.txt'; roda
    → ImperiumInventario 5 arquivos, 0 MB; 5 gravados, 0 já feitos, 0 erros
(ImperiumInventario de: 'W\ex\fotos' em: 'W\ex\inv.csv') comHash; retoma; excluir: '*.txt'; roda; texto
    → '5 arquivos (0 MB) em W\ex\fotos → W\ex\inv.csv⏎nesta rodada: 0 gravados, 5 já estavam no CSV, 0 erros; SHA-256 de 0 MB; 0 s'
ImperiumInventario compara: 'W\ex\antes.csv' com: 'W\ex\depois.csv'
    → ImperiumComparacao incluídos: 1; excluídos: 2; alterados: 1; movidos/renomeados: 1; só a data mudou: 1
(ImperiumInventario compara: 'W\ex\antes.csv' com: 'W\ex\depois.csv') movidos
    → #(#(#('sub\F2.txt' '600000' '30/11/2026 06:53:30' '47dc41d8…') #('Vazia\Movido.txt' '600000' '30/11/2026 06:53:30' '47dc41d8…
(ImperiumInventario compara: 'W\ex\antes.csv' com: 'W\ex\depois.csv') gravar: 'W\ex\dif.md'
    → 'incluídos: 1; excluídos: 2; alterados: 1; movidos/renomeados: 1; só a data mudou: 1 → W\ex\dif.md'
```

### ImperiumBanco: Banco, só leitura (pela conexão padrão da `ImperiumPontePg`)
```
ImperiumBanco consulta: 'select codigo, valor from exemplo.item'
    → PgResultado 40 linhas x 2 colunas
(ImperiumBanco consulta: 'select codigo, valor from exemplo.item where grupo = %s order by codigo limit 2' com: #(10)) registros
    → {an OrderedDictionary('codigo'->1 'valor'->1500.00 ) . an OrderedDictionary('codigo'->2 'valor'->2750.50 )}
ImperiumBanco valor: 'select count(*) from exemplo.item'
    → 40
ImperiumBanco valor: 'select 17 %% %s' com: #(5)
    → 2
ImperiumBanco texto: 'select codigo, valor from exemplo.item order by codigo limit 2'
    → 'codigo | valor⏎-------+-----------⏎1      | 1.500,00  ⏎2      | 2.750,50  ⏎(2 linha(s))'
ImperiumBanco texto: 'select %s::int + 1 as n' com: #(2)
    → 'n⏎-⏎3⏎(1 linha(s))'
ImperiumBanco cru: 'select 12.00 a, true b'
    → '# select 12.00 a, true b⏎a | b⏎12.00 | True⏎⏎'
ImperiumBanco tabelas: 'exemplo'
    → PgResultado 5 linhas x 3 colunas
ImperiumBanco fecha
    → ImperiumBanco
```

### ImperiumCaixa: Porta de entrada e linha de comando
```
ImperiumCaixa ajuda
    → 'ImperiumCaixa cx: ''<comando> ...''. Em Smalltalk: lista, tmp, publica, img-folha, abre. Pelo cx.py: pdf-info, pdf-texto, pdf-render, pdf-monta, xl, xl-pdf, doc-texto'
ImperiumCaixa publica: 'W\ex\peca\peca.txt' em: 'W\ex\destino\'
    → 'publicado: W\ex\destino\peca.txt · 0,0 MB · SHA-256 25f6d8c27e98 conferido'
ImperiumCaixa publica: 'W\ex\peca\peca.txt' em: 'W\ex\destino\'
    → ERRO: ImperiumErro: já existe W\ex\destino\peca.txt. Use porCima: true (--por-cima) ou outro nome; arquivo original leva backup antes
ImperiumCaixa publica: 'W\ex\peca\peca.txt' em: 'W\ex\destino\' porCima: true
    → 'publicado: W\ex\destino\peca.txt · 0,0 MB · SHA-256 25f6d8c27e98 conferido'
ImperiumCaixa cx: 'lista "W\ex\peca"'
    → ERRO: ImperiumErro: a pasta não existe: W\ex\peca
ImperiumCaixa registra: 'eco' bloco: [:args | args first]
    → 'eco'
ImperiumCaixa cx: 'eco oi'
    → 'oi'
ImperiumCaixa registra: 'eco' bloco: nil
    → 'eco'
ImperiumCaixa separa: 'a "b c" d'
    → #('a' 'b c' 'd')
ImperiumCaixa opcoes: #('x.pdf' '--rec' '--cols' '3') aceitas: #(('--rec' liga) ('--cols' inteiro))
    → {#('x.pdf') . a Dictionary('--rec'->true '--cols'->3 )}
```

### ImperiumFolhaDeContato: Folha de contato
```
(ImperiumFolhaDeContato de: 'W\ex\fotos') colunas: 3; lado: 200; legenda: #data; gravarEm: 'W\ex\folha.png'
    → 'W\ex\folha.png: 5 imagens, 3 colunas, 600×452 px'
```

### ImperiumJanela: Janelas
```
ImperiumJanela titulosEm: 'ImperiumOculto'
    → ImperiumLista de 0 itens
(ImperiumJanela contendo: 'program manager')
    → ImperiumLista de 1 item: Program Manager
ImperiumJanela abre: 'C:\nada.pdf'
    → 'NÃO ABRIU: arquivo não existe (C:\nada.pdf)'
```

### ImperiumExcelProprio: Excel em instância própria, invisível, sem macro nem evento, que sempre fecha
```
ImperiumExcelProprio com: [:xl | | ws |
	ws := (xl Workbooks chamar: 'Add') Worksheets: 1.
	(ws Range: 'A1:B1') Value: #(#(2 3)).
	(ws Range: 'C1') gravar: 'Formula' valor: '=A1*B1'.
	(ws Range: 'C1') Value]
    → 6.0
```
O bloco recebe a `ImperiumPrograma`; fecha sem salvar também quando o bloco dá erro. A fila (`com.lock`) e o limite de RAM são de quem chama.

## Para as outras famílias

- PDF, planilha e Word (W05, W06, W08): ao converter um comando do `cx.py`, `ImperiumCaixa registra: 'pdf-info' bloco: [:args | …texto…]` no
  `carrega.st`. A partir daí `cx:` usa o bloco; até lá, chama o `cx.py`. `ImperiumCaixa opcoes:aceitas:` lê os argumentos.
- `ImperiumJanela abre:` busca o título interno do PDF pelo comando `pdf-info` e espera o texto `título interno: …` na primeira linha.
- Dinheiro lido por `ImperiumBr le:` é exato (`ImperiumDecimal`); soma dele vira fração exata: escrever com `ImperiumBr de:casas:` ou `reais:`.
- Ordenar nomes por `ImperiumNome ordena:por:`: o `<` do Cuis não segue a ordem dos códigos.
- `ImperiumHash` e `ImperiumListagem` usam as chamadas do Windows direto: leem arquivo aberto no Excel, caminho acima de 260 caracteres e data em 100 ns.

## Comportamento

1. `ImperiumBr de:casas:` obedece às casas também em inteiro (`12` → `12,00`). Decimal exato arredonda o meio para longe do zero, como o
   Excel; Float arredonda como o Python.
2. `ImperiumBanco texto:` escreve `0,00` (nunca `-0,00`); `cru:` escreve `0.00000000` (não `0E-8`). JSON e vetor saem no texto do PostgreSQL.
3. Banco pelo usuário de leitura da ponte. Tabela sem permissão para ele dá erro.
4. Listagem: pasta que não existe é erro sempre; arquivo além de 260 caracteres aparece; junção que volta para onde já se está é cortada.
5. `publica` só espera 1 s antes de conferir quando o destino não está no disco C:.
6. `abre` confere a janela a cada 0,5 s.

## Ilhas

- **Pillow (Python)**: só o desenho da folha de contato (ler JPG, girar pelo EXIF, reduzir); não há leitor de JPG equivalente na imagem.
- **`cx.py`**: comandos de PDF, planilha e Word que nenhuma família registrou.
- **Windows por FFI**: BCrypt, kernel32, user32 e `NtUserBuildHwndList` (win32u, sem documentação oficial: é o que o `EnumDesktopWindows` usa
  por dentro). Se uma atualização do Windows a mudar, `ImperiumJanela` dá erro e o teste acusa.

## O que o teste não cobre

- `ImperiumJanela abre:` com arquivo de verdade na tela (PDF no Acrobat, planilha): ensaiado só com um programa de teste na área de
  trabalho invisível, para não abrir janela.
- `publica` para disco de rede ou em nuvem.
- Junção e link simbólico em pasta de rede.

## O que ficou de fora

- `pdf-info`, `pdf-texto`, `pdf-render`, `pdf-monta` (W05); `xl`, `xl-pdf` (W06); `doc-texto` (W08): são dessas famílias.
- Gravar no banco: esta família só lê.

## Limites

- Hash e inventário com hash leem o arquivo inteiro: em disco de nuvem, baixam o que está só na nuvem. Uma chamada prende o servidor enquanto lê;
  pasta grande: rodar em cópia própria, com `-t` maior; interrompido, `retoma` continua.
- `ImperiumNome` tira os sinais dos blocos usuais (latino, grego, cirílico); sinais de hebraico e árabe ficam.

## Medidas (mediana de 5, servidor no ar)

Caracteres do comando / caracteres da resposta / segundos.

| Tarefa | Processo Python por comando | Imperium |
|---|---|---|
| 5 .md mais recentes de uma pasta (recursivo) | 141 / 318 / 0,561 | 93 / 319 / 0,070 |
| consulta ao banco, 10 linhas | 160 / 518 / 1,023 | 102 / 519 / 0,022 |
| SHA-256, tamanho e data de arquivo de 8 MB | 142 / 93 / 0,122 | 85 / 94 / 0,016 |
| inventário com hash de uma pasta pequena | 218 / 226 / 0,283 | 167 / 227 / 0,089 |
| os três primeiros juntos | 449 / 929 / 1,097 | 312 / 937 / 0,085 |

Processo Python = sem o tempo do shell. Imperium = pedido HTTP ao servidor já aberto, o caminho do MCP.
`Imperium lote:` corta cada resposta comprida; para vir inteira, `Imperium lote: {…} max: 2000` (foi o usado na linha dos três juntos).
