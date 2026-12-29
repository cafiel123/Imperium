# Planilha: leitura fiel, comparação e gravação de .xlsx (27/12/2026)

Lê `.xlsx`/`.xlsm` direto do XML, em Smalltalk puro, sem Excel e sem Python; compara revisões pelo código do item; grava `.xlsx` novo. Categoria
`Imperium-Planilha`, 18 classes. Nasceu da conversão de scripts Python de linha de comando (`xlfiel.py`, `xl_dump.py`, `xl_diff.py`, `xl_comentarios.py`
e os comandos `xl` e `xl-pdf` do `cx.py`); a tabela abaixo diz o que corresponde a quê.

- **Carregar**: `ChangeSet fileIn: 'G:\Meu Drive\Imperium\nucleo\planilha\carrega.st' asFileEntry` (numa chamada; usar na seguinte). Carrega a
  `nucleo\caixa` se faltar e assume `xl`, `xl-pdf`, `xl-dump`, `xl-diff` e `xl-comentarios` no `ImperiumCaixa cx:`.
- **Testar**: o teste de paridade com os scripts Python (OK 63 / FALHA 0, e 7 / 0 no que passa pelo Excel, em 27/12/2026) não vem neste repositório,
  porque depende daqueles scripts e de planilhas de trabalho. A leitura sem Excel também é conferida pela fonte `planilha` da linguagem (`nucleo\programas`).
- **Caminho sempre completo.** Só leitura: nada grava na planilha lida nem sobre arquivo que existe. Planilha que não pode mudar: ler por cópia.

## O ensaio que decidiu o desenho: o Cuis lê o .xlsx direto?

Sim. O `FastInflateStream` do pacote Compression usa a primitiva da VM: 5,3 MB abertos em 20 ms e 63,6 MB em 155 ms. Só o índice do zip e a parte
pedida saem do disco. Medido na mesma máquina, sobre cópias de duas planilhas grandes (19,6 MB com muitas abas e 20,9 MB):

| Aba | Células | Imperium | openpyxl em fluxo | xlfiel.py |
|---|---|---|---|---|
| aba grande (XML de 5,3 MB) | 30.339 | 0,33 s (com os textos compartilhados) | 4,01 s | 3,01 s |
| tabela de preços de referência (XML de 63,6 MB) | 1.398.008 | 1,8 s em fluxo; 2,2 s guardando tudo | 16,3 s | 26,5 s |

Memória da imagem: 86 MB de base; 86 MB depois da tabela grande em fluxo; 214 MB com ela inteira guardada, e volta a 86 ao soltar. Pico do processo: 191 MB
nesse ensaio e 253 MB no teste completo. Por isso a leitura é toda em Smalltalk, sem ilha.

## Do script antigo para cá

| Antes | Agora |
|---|---|
| `xlfiel.Pasta(arq)`, `.ler(aba, iv)`, `.nomes_abas()`, `.resolve_aba()` | `ImperiumPlanilha em:`, `aba:` / `aba:faixa:`, `abas`, `nomeDaAba:` |
| `Aba.valor(r, c)`, `.formula`, `.mescla_de`, `.comentarios`, `.links` | `valor: 'C5'` / `valorLinha:coluna:`, `formula:`, `mesclaDe:`, `comentario:`, `link:` |
| `detecta_col_item`, `detecta_col_desc`, `blocos`, `cabecalhos`, `chave_item` | `colunaDoItem`, `colunaDaDescricao:`, `blocos:`, `cabecalhos:`, `ImperiumEndereco item:` |
| `casar`, `MapaLinhas`, `casa_nomes`, `mapeia_formula`, `normaliza_formula` | `ImperiumCasamento`, `mapa:`, `ImperiumCasamento nomes:com:`, `ImperiumFormula mapeia:aba:mapas:`, `normaliza:` |
| `xl_diff.py` | `ImperiumRevisoes de:para:` (`texto`, `resumo`, `edicoes`, `gravarMd:`, `gravarXlsx:`) |
| `xl_dump.py` / `xl_comentarios.py` | `ImperiumCaixa cx: 'xl-dump …'` / `ImperiumComentarios`, `cx: 'xl-comentarios …'` |
| `cx.py xl` / `xl-pdf` | `ImperiumCaixa cx: 'xl …'` / `ImperiumPlanilha pdfDaAba:faixa:em:`, `cx: 'xl-pdf …'` |
| openpyxl `Workbook()` para relatório | `ImperiumPlanilhaNova` |

Os comandos `cx:` aceitam as mesmas opções e devolvem o mesmo texto dos scripts.

## API

`C:\exemplo\planilha.xlsx` = uma planilha qualquer (abas `Resumo` e `Orçamento`); `S\` = pasta de saída; `⏎` = quebra de linha. As respostas abaixo mostram
o formato. Para várias perguntas à mesma aba, guardar a `ImperiumAba` numa variável: cada `aba:` relê o arquivo.

### ImperiumPlanilha: abrir, achar aba, procurar
```
ImperiumPlanilha em: 'C:\exemplo\planilha.xlsx'
    → ImperiumPlanilha planilha.xlsx: 2 abas
(ImperiumPlanilha em: 'C:\exemplo\planilha.xlsx') nomeDaAba: 'orc'
    → 'Orçamento'                          (pelo começo, sem caixa nem acento; ambíguo = erro com a lista)
(ImperiumPlanilha em: 'C:\exemplo\planilha.xlsx') dimensaoDa: 'Orçamento'
    → 'A1:Q200'
(ImperiumPlanilha em: 'C:\exemplo\planilha.xlsx') tabelaDeAbas texto: 5
    → '2 linhas x 6 colunas⏎nº	aba	estado	XML	dimensão	comentários⏎1	Resumo		0,01 MB	A1:D14	0⏎2	Orçamento		0,20 MB	A1:Q200	3'
(ImperiumPlanilha em: 'C:\exemplo\planilha.xlsx') procura: 'concreto' aba: 'Orçamento'
    → ImperiumLista de n itens: Orçamento!B12: CONCRETO FCK 25 MPA ... | ...
| n | n := 0. (ImperiumPlanilha em: 'C:\exemplo\planilha.xlsx') aba: 'Orçamento' cadaLinha: [:l :celulas | n := n + celulas size]. n
    → número de células, lidas em fluxo (aba enorme sem guardar tudo)
ImperiumPlanilha em: 'C:\exemplo\nada.xlsx'
    → ERRO: ImperiumErro: o arquivo não existe: C:\exemplo\nada.xlsx
```

### ImperiumAba: valores, fórmulas, itens
```
(ImperiumPlanilha em: 'C:\exemplo\planilha.xlsx') aba: 'Orçamento'
    → ImperiumAba 'Orçamento': n células, n mesclas, n com comentário, n links
((ImperiumPlanilha em: 'C:\exemplo\planilha.xlsx') aba: 'Orçamento') valor: 'M2'      → o valor (Float, texto, booleano, data ou nil)
((ImperiumPlanilha em: 'C:\exemplo\planilha.xlsx') aba: 'Orçamento') formula: 'M2'    → '=M1/F9'
((ImperiumPlanilha em: 'C:\exemplo\planilha.xlsx') aba: 'Orçamento') detalhe: 'M2'    → 'Orçamento!M2 = 0,905852   fórmula =M1/F9   mescla M2:O2'
((ImperiumPlanilha em: 'C:\exemplo\planilha.xlsx') aba: 'Orçamento') mesclaDe: 'N2'   → 'M2:O2'
((ImperiumPlanilha em: 'C:\exemplo\planilha.xlsx') aba: 1) formatoDe: 'F12'           → 10 (formato embutido 0,00%)
((ImperiumPlanilha em: 'C:\exemplo\planilha.xlsx') aba: 'Orçamento' faixa: 'A1:Q200') valores: 'A1:B2'   → #(#('A1' 'B1') #('A2' 'B2'))
((ImperiumPlanilha em: 'C:\exemplo\planilha.xlsx') aba: 'Orçamento') colunaDoItem    → 1
| a | a := (ImperiumPlanilha em: 'C:\exemplo\planilha.xlsx') aba: 'Orçamento'. (a item: '4.4') collect: [:l | {l. a valorLinha: l coluna: 'A'}]
    → #(#(98 '1.1') #(99 '1.1.1') #(100 '1.1.2') ...)    (o item e os subitens, pela coluna do item)
((ImperiumPlanilha em: 'C:\exemplo\planilha.xlsx') aba: 'Orçamento' faixa: '1:20') cabecalhos: 1
    → OrderedDictionary coluna -> 'GRUPO / SUBGRUPO / COLUNA' (cabeçalhos mesclados juntados com ' / ')
((ImperiumPlanilha em: 'C:\exemplo\planilha.xlsx') aba: 'Orçamento') comentarios size  → quantos comentários
((ImperiumPlanilha em: 'C:\exemplo\planilha.xlsx') aba: 'Resumo') soma: 'D2:D13'      → a soma como o Excel faz (Float)
```

### ImperiumRevisoes: comparar revisões
```
| r | r := ImperiumRevisoes de: 'C:\exemplo\REV02.xlsx' para: 'C:\exemplo\REV03.xlsx'. r abas: #('Orçamento' 'Resumo'); diferencas. r
    → ImperiumRevisoes REV02.xlsx → REV03.xlsx: 2 abas comparadas, 2 com diferença | aba 'Orçamento': edições 27; recalculados 187; totais 44; 861 linhas casadas | ...
((ImperiumRevisoes de: 'C:\exemplo\REV02.xlsx' para: 'C:\exemplo\REV03.xlsx') abas: 'Orçamento'; edicoes) primeiras: 2
    → ImperiumLista de 2 itens: Orçamento!P52 [2.7] valor digitado: A  →  | Orçamento!Q52 [2.7] valor digitado:  → B
((ImperiumRevisoes de: 'C:\exemplo\REV02.xlsx' para: 'C:\exemplo\REV03.xlsx') totais)
    → ImperiumLista de n itens: Resumo!C14 total: 78 → 71 | Resumo!D14 total: 1.234.567,89 → 1.200.000,00
((ImperiumRevisoes de: 'C:\exemplo\REV02.xlsx' para: 'C:\exemplo\REV03.xlsx') resumo) texto: 5
    → tabela por aba: casamento, linhas casadas, incluídos, excluídos, renumerados, edições, recalculados, totais, comentários, links
((ImperiumRevisoes de: 'C:\exemplo\REV02.xlsx' para: 'C:\exemplo\REV03.xlsx') casamento: 'Orçamento')
    → ImperiumCasamento 496 linhas casadas, 747 só antes, 88 só depois, 0 itens renumerados
((ImperiumRevisoes de: 'C:\exemplo\REV02.xlsx' para: 'C:\exemplo\REV03.xlsx') casamento: 'Orçamento') linhaNova: 40
    → 52    (nil = linha excluída)
(ImperiumRevisoes de: 'C:\exemplo\REV02.xlsx' para: 'C:\exemplo\REV03.xlsx') gravarXlsx: 'S\dif.xlsx'
    → 'S\dif.xlsx'
```

### ImperiumPlanilhaNova: gravar .xlsx sem Excel
```
| p | p := ImperiumPlanilhaNova new. (p aba: 'Resumo') cabecalho: #('Item' 'R$'); linha: {'4.4'. 1234567.89}; linha: {'soma'. ImperiumFormula de: '=SUM(B2:B2)'}; larguras: #(10 18); formato: '#,##0.00' colunas: #(2); sinal: 2. p gravarEm: 'S\novo.xlsx'
    → 'S\novo.xlsx'
((ImperiumPlanilha em: 'S\novo.xlsx') aba: 1) detalhe: 'B2'
    → 'Resumo!B2 = 1.234.567,89'
```

### ImperiumFormula, ImperiumEndereco, ImperiumZip e ImperiumXml
```
ImperiumFormula traduz: '=SUM(A1:B$3)*Plan1!$C4' de: 'D1' para: 'E5'
    → '=SUM(B5:C$3)*Plan1!$C8'
ImperiumFormula mapeia: '=A10+Plan1!B3' aba: 'Orçamento' mapas: [:aba | aba = 'Orçamento' ifTrue: [[:l | l + 5]] ifFalse: [nil]]
    → '=A15+Plan1!B3'
{ImperiumEndereco coluna: 'AB'. ImperiumEndereco letra: 28. ImperiumEndereco de: '$C$5'. ImperiumEndereco faixa: 'A1:D10'. ImperiumEndereco item: ' 1.1.1. '}
    → {28 . 'AB' . 5 -> 3 . #(1 1 10 4) . '1.1.1'}
ImperiumEndereco repr: 0.1 + 0.2
    → '0.30000000000000004'
ImperiumZip em: 'C:\exemplo\planilha.xlsx'
    → ImperiumZip planilha.xlsx (n partes)
((ImperiumZip em: 'C:\exemplo\planilha.xlsx') xmlDe: 'xl/workbook.xml') primeiro: 'sheets'
    → <sheets> 0 atributos, 2 filhos
(ImperiumAlinhamento semelhanca: 'chapisco traço 1:3' com: 'chapisco traço 1:4')
    → 0.9444444444444444
```

### Comentários e linha de comando
```
(ImperiumComentarios lista: 'C:\exemplo\planilha.xlsx' abas: #('Orçamento')) texto: 2
    → 'n linhas x 7 colunas⏎aba	célula	item	autor	tipo	data	texto⏎Orçamento	G50	5.3.8	Autor	nota		Autor: ...'
| c | c := ImperiumComentarios de: 'C:\exemplo\REV02.xlsx' para: 'C:\exemplo\REV03.xlsx'. c porItem; abas: #('Orçamento'); plano. c
    → ImperiumComentarios REV02.xlsx → REV03.xlsx: INSERIR: n; SEM DESTINO (linha excluída): n
ImperiumCaixa cx: 'xl "C:\exemplo\planilha.xlsx" --aba "Orçamento" --celulas M2,I9'
    → 'Orçamento!M2 = 0,905852   fórmula =M1/F9⏎Orçamento!I9 = ...   fórmula =I855'
ImperiumCaixa cx: 'xl-dump "C:\exemplo\planilha.xlsx" --aba "Orçamento" --intervalo M1:M2'
    → tabela Markdown: célula | valor | fórmula | comentário | link | mescla
```

Mais: `linha:coluna:` (a `ImperiumCelula`: `valor formula tipo estilo endereco br`), `celulasDaLinha:`, `celulasDo:`, `coluna: 'C'` (linha → valor), `linhas`, `mesclas`,
`aba:faixa:comentarios:links:mesclas:` (desligar o que não usa), `ImperiumRevisoes colunaDoItem: tolerancia: limiteMb: maximo: rotulos:`, `diferencas` (por aba:
`edicoes recalculados totais incluidos excluidos renumerados descricoes comentarios links`), `(ImperiumComentarios de:para:) gravarEm:` (cópia do destino, pelo Excel, relida).

Tipos do valor: número é sempre `Float` (o mesmo do arquivo, bit a bit); texto; `true`/`false`; `DateAndTime` quando o formato é de data; `nil`. `formatoDe:` dá o
código do formato, ou o número do formato embutido do Excel (0 = Geral, 10 = `0,00%`).

## Para as outras famílias

- Dinheiro: somar `Float` como o Excel (`soma:`) e mostrar com `ImperiumBr de:casas:`. Não arredondar antes de comparar.
- Aba enorme: `aba:cadaLinha:` ou `aba:faixa:` com linha final; `aba:` guarda tudo (cerca de 95 bytes por célula).
- Levar algo de uma revisão à outra: `(ImperiumRevisoes de: a para: b) casamento: aba` e `linhaNova: n` (nil = linha excluída).
- Outro pacote do Office (.docx): `ImperiumZip` e `ImperiumXml`.
- PDF e cópia de comentários abrem o Excel: `com.lock` e RAM são de quem chama.

## Conferido no teste de paridade (27/12/2026)

- Célula por célula, por SHA-256, contra o `xlfiel.py`: 168 abas de planilhas reais de trabalho e 6 abas de caso difícil (prefixo no XML,
  texto rico, fonético, data 1904, fórmula compartilhada, 8 mil números aleatórios): 2,8 milhões de células, nenhuma diferença.
- Textos de `xl-dump` (18 pedidos, dois em CSV), `xl-comentarios` (7), `xl` (10) e `xl-diff` (6, um deles com 13,7 mil linhas de relatório): idênticos.
- Relatório `.xlsx` da comparação: valor, formato, largura, filtro e condicional iguais ao antigo, pelo openpyxl; abre no Excel.
- Fórmula arrastada, fórmula renumerada, alinhamento e escrita de número contra openpyxl, `xlfiel` e `difflib`.

## Diferenças aceitas em relação aos scripts antigos

1. **Fórmula compartilhada com nome ou `#REF!` depois do nome da aba** (`Plan1!meu_nome`): o openpyxl perdia o `Plan1!`; aqui fica.
2. **Relatório `.xlsx`**: o openpyxl grava número com 16 algarismos; aqui vão os 17 que voltam ao mesmo número.
3. **`xl --celulas`**: célula escondida por mescla mostra o valor que está no arquivo (o openpyxl dizia `None`), e o link traz também o local dentro da planilha.
4. **`xl --procura`**: `5.0` gravado com ponto aparece como `5`; hora solta aparece como data e hora; célula fora da dimensão declarada também é achada.
5. `--saida`, `--md` e `--xlsx` recusam arquivo que já existe (o antigo gravava por cima).
6. Na comparação, os tempos por aba que o antigo escrevia no erro padrão não saem.

## Ilhas

- **Excel por COM**: só `xl-pdf` (imprimir a aba) e a gravação da cópia de comentários (editar planilha existente sem perder mescla, desenho e formato).
- O nº de folhas do `xl-pdf` vem do comando `pdf-info` (família PDF ou, na falta, `cx.py`).

## O que não foi testado

- `.xls` antigo e planilha com senha (dão erro de uma linha), zip64, célula com CDATA e célula sem endereço (param com aviso, não leem errado).
- Comparação de todas as abas de uma planilha grande de uma vez (`xl-diff` sem `--aba`): testada só nas pequenas.
- Comentário encadeado substituído na cópia; planilha com desenho ou macro na cópia de comentários.

## Limites

- Uma chamada prende o servidor enquanto lê: procurar nas muitas abas de uma planilha grande leva 8 s; comparação grande vai em cópia própria da imagem, com `-t` maior.
- Cor, borda e fonte da célula não são lidas (só o formato numérico).

## Medidas (mediana de 5, servidor no ar)

Caracteres do comando / caracteres da resposta / segundos, numa planilha de muitas abas.

| Tarefa | Antigo: comando / resposta / s | Imperium: comando / resposta / s |
|---|---|---|
| linhas de um item (4.4), em grade | 192 / 7344 / 3,731 | 136 / 7342 / 0,651 |
| procurar um texto nas muitas abas | 186 / 2561 / 39,742 | 127 / 2560 / 7,992 |
| comparar duas revisões (duas abas) | 280 / 15137 / 16,105 | 231 / 15135 / 4,411 |
| valor, formula e mescla de M1:M12 | 192 / 520 / 2,065 | 136 / 518 / 0,355 |
| item 1.1 e M1:M12, juntos | 387 / 7864 / 5,284 | 300 / 7867 / 0,931 |

Antigo = processo Python por comando, sem o tempo do shell, com outros programas no ar; Imperium = pedido HTTP ao servidor já aberto. Não foram intercalados.
