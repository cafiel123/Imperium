# PDF: texto, busca, imagem, comparação, montagem, compressão e assinatura (27/12/2026)

Categoria `Imperium-Pdf`, 15 classes. Nasceu da conversão de scripts Python de linha de comando (`pdf_render.py`, `pdf_texto_busca.py`, `pdf_compara.py`, `comprime_pdf.py`, `assina_pdf.py` e os
comandos `pdf-info`, `pdf-texto`, `pdf-render` e `pdf-monta` do `cx.py`); a tabela abaixo diz o que corresponde a quê.

- **Carregar**: `ChangeSet fileIn: 'G:\Meu Drive\Imperium\nucleo\pdf\carrega.st' asFileEntry` (numa chamada; usar na seguinte). Traz a `nucleo\caixa` se
  faltar e assume os comandos `pdf-*` do `ImperiumCaixa cx:`.
- **Testar**: o teste de paridade com os scripts Python (126 conferências, OK 126 / FALHA 0 em 27/12/2026) não vem neste repositório, porque depende daqueles scripts e de PDFs de trabalho.
- **Caminho sempre completo.** Erro é `ImperiumErro` de uma linha. Saída que já existe é recusada; trocar exige `porCima: true` (`--por-cima`).

## Do script antigo para cá

| Antes | Agora |
|---|---|
| `cx.py pdf-info` / `pdf-texto` | `ImperiumPdf info`, `texto:`, `procurar:` |
| `pdf_render.py`, `cx.py pdf-render` | `ImperiumPdfRender` (`umPdf imagens …`) |
| `cx.py pdf-monta` | `ImperiumPdfMontagem` |
| `pdf_texto_busca.py` | `ImperiumPdfBusca` |
| `pdf_compara.py` | `ImperiumPdfComparacao` (pares `ImperiumPdfPar`, folhas `ImperiumPdfFolhaPar`) |
| `comprime_pdf.py` | `ImperiumPdfCompressao` |
| `assina_pdf.py` (rodapé e bloco) | `ImperiumPdfAssinatura` |
| qualquer um, com a linha de sempre | `ImperiumCaixa cx: 'pdf-info …'`, `pdf-texto`, `pdf-render`, `pdf-monta`, `pdf-busca`, `pdf-compara`, `pdf-comprime`, `pdf-assina` (`-h` mostra o uso) |

Folhas, em toda a família: número, `'3-5,8'`, `'10-'`, `'-4'`, `'todas'`, coleção ou nil. Várias operações seguidas: dentro de
`ImperiumPdfMotor durante: [:m | …]` usam um processo só (abrir o motor custa cerca de 0,25 s).

## API, com expressão e resposta reais

`W` = pasta de PDFs de teste; `⏎` = quebra de linha; `…` no fim = cortado aqui.

```
ImperiumPdf em: 'W\base.pdf'
    → ImperiumPdf W\base.pdf
(ImperiumPdf em: 'W\base.pdf') info
    → 'base.pdf: 5 folhas · 0,0 MB · 1ª folha 210×297 mm · título interno: Título de teste – nº 1'
(ImperiumPdf em: 'W\base.pdf') folhas
    → 5
(ImperiumPdf em: 'W\base.pdf') medidas texto: 3
    → '5 linhas x 4 colunas⏎folha	largura mm	altura mm	rotação⏎1	210	297	0⏎2	420	297	0⏎3	297	210	90⏎... mais 2 linhas'
(ImperiumPdf em: 'W\base.pdf') sumario linhas
    → #(#(1 'Início' 1) #(2 'Parte ção' 2) #(1 'Fim' 5))
(ImperiumPdf em: 'W\incremental.pdf') assinaturasDigitais
    → 1
(ImperiumPdf em: 'W\base.pdf') texto: 2
    → 'Folha A3 paisagem QUADRO-01⏎CARIMBO'
(ImperiumPdf em: 'W\base.pdf') procurar: 'eletrica'
    → ImperiumLista de 1 item: fl. 1: …Relatório nº 5: QUADRO-01 e QUADRO-02 SALA DE REUNIÃO   do   projeto	A área 10 m² - it's "aqui" |... (+28 caracteres)
(ImperiumPdf em: 'W\base.pdf') procurar: 'item 3' em: '3-5' contexto: 5
    → ImperiumLista de 6 itens: fl. 4: …ha 3 item 3 códi… | fl. 4: …a 10 item 3 códi… | fl. 4: …a 17 item 3 códi… | fl. 4: …a 24 item 3 códi… | fl. 4: …a 31 item 3 códi… | ... (+1)
(ImperiumPdf em: 'W\nada.pdf') info
    → ERRO: ImperiumErro: o PDF não existe: W\nada.pdf
((ImperiumPdf em: 'W\base.pdf') imagem: 1 em: 'W\png') linha
    → 'W\png\base_p1.png  (pág. 1/5, folha 210×297 mm, rot 0°, 110 dpi)'
((ImperiumPdf em: 'W\base.pdf') imagens folhas: '1-2'; regiao: #carimbo; dpi: 200; em: 'W\png') collect: [:i | i arquivo]
    → ImperiumLista de 2 itens: W\png\base_p1_carimbo.png | W\png\base_p2_carimbo.png
((ImperiumPdf em: 'W\base.pdf') imagens regiao: '100,200,190,280'; unidade: #mm; em: 'W\png') first linha
    → 'W\png\base_p1_reg.png  (pág. 1/5, folha 210×297 mm, rot 0°, 110 dpi, região (283, 567, 539, 794) pt)'
((ImperiumPdf em: 'W\base.pdf') imagens busca: 'QUADRO-02'; margem: 40; dpi: 150; em: 'W\png') first linha
    → 'W\png\base_p1_busca1.png  (pág. 1/5, folha 210×297 mm, rot 0°, 150 dpi, região (175, 25, 304, 124) pt)'
(ImperiumPdfBusca termos: 'QUADRO-01' em: 'W\lote') roda
    → Busca ['QUADRO-01'] em 5 PDF(s): 8 ocorrência(s) em 2 arquivo(s) (1 s); sem texto: 1; não abriram: 1
((ImperiumPdfBusca termos: #('COD\d+') em: 'W\lote') regex; maximoPorArquivo: 2; roda; achados) texto: 3
    → '6 linhas x 6 colunas⏎arquivo	página	páginas	termo	trecho	caminho completo⏎A.pdf	4	5	COD\d+	linha 0 item 0 código «COD100» linha 1 item 1 código COD101 linha 2 item 2 ...	W\lote\A.pdf⏎A.pdf	4	5	COD\d+	linha 0 item 0 código COD100 linha 1 item 1 código «COD101» linha 2 item 2 ...	W\lote\A.pdf⏎A… +147 caracteres
(ImperiumPdfBusca termos: 'aqui' em: 'W\lote') gravar: 'W\achados.csv'
    → '# Busca [''aqui''] em 5 PDF(s): 2 ocorrência(s) em 2 arquivo(s) (1 s)⏎→ W\achados.csv'
((ImperiumPdfComparacao de: 'W\base.pdf' com: 'W\carimbado.pdf') saida: 'W\dif'; yourself) veredito
    → 'MESMO CONTEÚDO + ASSINATURA/CARIMBO ACRESCENTADO'
((ImperiumPdfComparacao de: 'W\base.pdf' com: 'W\texto_novo.pdf') saida: 'W\dif'; diffPdf: false; roda; pares) first folhas
    → {fl. 1: DIFERENTE . fl. 2: IGUAL . fl. 3: IGUAL . fl. 4: DIFERENTE . fl. 5: IGUAL}
((ImperiumPdfComparacao de: 'W\enviados' com: 'W\assinados') saida: 'W\dif'; diffPdf: false; yourself) veredito
    → '2 pares; 1 IDÊNTICOS (bit a bit); 1 DIFERENTES (págs. 1); só em A: 1; só em B: 1'
(ImperiumPdfMontagem em: 'W\junto.pdf') partes: #('W\base.pdf:1-3' 'W\fotos.pdf'); base: 'W\base.pdf' iguais: '1-3'; roda; texto
    → 'junto.pdf: 7 folhas, 2,3 MB⏎folhas 1-3 contra base.pdf: texto igual em todas'
(ImperiumPdfMontagem em: 'W\junto.pdf') partes: #('W\base.pdf'); roda
    → ERRO: ImperiumErro: já existe W\junto.pdf. Use porCima: true (--por-cima) ou outro nome
(ImperiumPdfCompressao de: 'W\fotos.pdf' em: 'W\leve.pdf') dpi: 110; qualidade: 75; roda; texto
    → 'diferença visual por folha (0–255): máx 0.15 na fl. 2, média 0.13⏎2.4 MB → 0.1 MB (97% menor), 110 dpi, JPEG 75, folhas 1-4 comprimidas⏎conferido: 4 folhas; marcadores, rótulos, texto, imagens, fontes e links por folha iguais ao original'
| c | c := (ImperiumPdfCompressao de: 'W\fotos.pdf' em: 'W\leve2.pdf') folhas: '2-3'; roda; yourself. {c ok. c folhasTipo. (c imagensDeConferencia: 'W\ver') size}
    → #(true #(1 2) 4)
(ImperiumPdfAssinatura de: 'W\rodape.pdf' em: 'W\assinado.pdf') imagem: 'W\ass.png'; rodape: '1-8'; texto
    → '(1, (486, 721, 548, 766), ''livre'')⏎(6, (486, 721, 548, 766), ''SOBREPOSTO'')⏎(8, (493, 687, 555, 732), ''livre'')⏎folhas assinadas: 8 | sobrepostas: [6]'
(ImperiumPdfAssinatura de: 'W\rodape.pdf' em: 'W\bloco.pdf') imagem: 'W\ass.png'; bloco: 3; postas
    → #(#(3 3 #(275 432 371 501) true))
ImperiumPdfAssinatura extraiDe: 'W\assinado.pdf' em: 'W\extraida.png'
    → 'assinatura: W\extraida.png 154 x 111 alpha 1'
ImperiumPdfMotor durante: [:m | {(ImperiumPdf em: 'W\base.pdf') folhas. (ImperiumPdf em: 'W\fotos.pdf') folhas}]
    → #(5 4)
ImperiumCaixa cx: 'pdf-info "W\base.pdf"'
    → 'base.pdf: 5 folhas · 0,0 MB · 1ª folha 210×297 mm · título interno: Título de teste – nº 1'
ImperiumCaixa cx: 'pdf-compara -h'
    → ERRO: ImperiumErro: uso: pdf-compara ENVIADO ASSINADO (PDFs ou pastas) [--saida PASTA] [--dpi 50] [--tol-px 0] [--sem-diffpdf] [--json res.json]
```
Outras: `ImperiumPdfRender zoom: maximoMp: maximoOcorrencias: motor: #poppler`; `ImperiumPdfBusca exato contexto: semTexto erros peloPoppler ignorados`;
`ImperiumPdfComparacao dpi: tolerancia: texto tabela paginasDiferentes gravarJson: soEmA soEmB`; `ImperiumPdfCompressao bloco: falhas diferencas piorFolha`;
`ImperiumPdfAssinatura sobrepostas problemas`.

## Compressão e assinatura: o que conferir

- A compressão só dá `ok` com folhas, marcadores, rótulos, texto, imagens, fontes e links iguais em todas as folhas e diferença visual até 4 (0 a 255).
  Texto igual não pega fonte trocada: **olhar também uma folha de cada tipo**, antes e depois, com `imagensDeConferencia: pasta`.
- Acima de 40 folhas (`bloco:`), comprime em blocos e junta no fim, para caber na memória. O intervalo (`folhas:`) já era remontado assim no script antigo.
- PDF com assinatura digital: a saída de montagem, compressão e assinatura leva um `aviso:`, porque nela a assinatura digital deixa de valer. A entrada nunca muda.
- Assinatura de uma pessoa só se põe com autorização dela.

## Esta família e a `engenharia\cad\pdf`

- **Esta é a geral**: qualquer PDF, texto, busca, imagem com seleção de folhas, comparação com veredito (enviado × assinado), gravação.
- **`engenharia\cad\pdf` (`ImperiumPdfConfere…`)**: conferência de prancha pelo poppler: tinta que sumiu em vermelho e que entrou em azul, regiões ligadas e caixas prontas para recorte.
- Não dependem uma da outra. Repetido: só a gravação do PNG (cerca de 20 linhas; lá com paleta, aqui em RGB).

## Diferenças aceitas em relação aos scripts antigos

1. Saída existente é recusada em montagem, compressão, assinatura e relatório da busca (antes: gravava por cima).
2. A gravação passa por um arquivo `.parte`, conferido por SHA-256 no destino.
3. Folha que não existe, região fora da folha e termo vazio dão erro (antes: nada ou falha do Python).
4. Pastas padrão das imagens: `%LOCALAPPDATA%\imperium_trabalho\pdf_render` e `pdf_compara` (antes: `%TEMP%`).
5. O caractere invisível U+FEFF sai dos textos (o Cuis não o lê).
6. A falha da compressão diz a folha; a do script antigo dizia só o assunto.

## Ilhas

- **PyMuPDF (Python)**: `ImperiumPdfMotor`. Não há leitor nem gravador de PDF na imagem, e o texto do poppler sai em ordem e espaços diferentes. O programa vai por `-c` e só lê,
  desenha, junta e grava. A expressão regular da busca também roda nele (o Cuis instalado não traz esse pacote).
- **poppler**: `pdftoppm` no `motor: #poppler`; `pdftotext` na busca, quando o PyMuPDF não abre o arquivo (aparece em `peloPoppler`).
- **diff-pdf**: PDF de diferenças da comparação.


Em Smalltalk: seleção de folhas, regiões, limite de megapixels, busca e recorte de trecho, comparação de linhas (método do difflib), de objetos internos e de pixels,
vereditos, relatórios, conferência da compressão, escolha do lugar da assinatura.

## Memória e limites

- Teto de 1 GB no processo do motor, imposto pelo Windows. PDF de fotos com centenas de folhas e dezenas de MB: compressão da maior parte das folhas com conferência completa em 93 s, pico de
  335 MB no motor. Numa passada só, esse arquivo passou do teto.
- O `/eval` corta em 120 s: PDF de centenas de folhas pede `-t` maior e cópia própria da imagem.
- Montagem e assinatura mantêm o PDF novo em memória até gravar: resultado perto de 1 GB não cabe.
- A comparação guarda em memória os textos e resultados de todas as folhas do par.

## O que o teste não cobre

- PDF com senha; PDF maior que o maior já testado (centenas de folhas, dezenas de MB).
- Assinatura sobre documento real sem assinatura (os usados no teste já eram cópias assinadas).
- O aspecto da compressão só foi olhado num relatório fotográfico de dezenas de folhas, a 110 dpi.

## Medidas (mediana de 5, servidor no ar)

Caracteres do comando / caracteres da resposta / segundos.

| Tarefa | Antigo | Imperium |
|---|---|---|
| procurar um termo num PDF de centenas de folhas | 180 / 37987 / 2,227 | 113 / 599 / 2,092 |
| carimbo da prancha A0 a 120 dpi | 261 / 170 / 1,347 | 197 / 140 / 0,922 |
| enviada x assinada, 17 folhas, sem diff-pdf | 338 / 1606 / 1,596 | 300 / 48 / 1,173 |
| informacao, procura e imagem juntas | 617 / 4443 / 2,171 | 406 / 658 / 1,005 |

Antigo = processo Python por comando, sem o tempo do shell. Imperium = pedido HTTP ao servidor aberto. As respostas não trazem a mesma coisa: a do Imperium é o
resumo (contagem e primeiros itens, ou o veredito); a lista ou o relatório inteiro vêm a pedido, com o tamanho do antigo. O ganho de tempo vem de juntar
passos num processo; no PDF grande, os dois caminhos empatam, porque quem trabalha é o mesmo motor.
