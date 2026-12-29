# Documento: ler, preencher, montar .docx e gerar PDF (família W08)

Categoria `Imperium-Documento`, 9 classes.

- **Ler, preencher e montar = Smalltalk puro**, direto no zip e no XML, sem abrir o Word. **O Word só entra no PDF e na atualização de campos.**
- **Carregar**: `ChangeSet fileIn: 'G:\Meu Drive\Imperium\nucleo\documento\carrega.st' asFileEntry` (numa chamada; usar na seguinte).
  Traz a `nucleo\caixa` se faltar e, da `nucleo\planilha`, só o `Imperium-Planilha-Zip.st` (`ImperiumZip`, `ImperiumZipNovo`, `ImperiumXml`).
- **Testar** (numa cópia da imagem): `imperium.sh -bruto -max 0 -t 300 -f teste.st` (17 casos, sem o Word, sobre um `.docx` mínimo que o próprio
  teste monta); `teste_word.st` à parte (5 casos com o Word), com o `com.lock` na mão e a RAM abaixo do limite.
- **Caminho sempre completo.** Erro é `ImperiumErro` de uma linha.

## Equivalências

| Tarefa | Imperium |
|---|---|
| texto de um `.docx` | `(ImperiumDocx em: arq) texto`, ou `ImperiumCaixa cx: 'doc-texto "C:\exemplo\oficio.docx"'` |
| documento novo sobre um modelo, com margens de papel timbrado | `(ImperiumDocxNovo de: modelo) esvazia; margensTimbre` |
| parágrafo, texto, campo, legenda | `par:` (responde `ImperiumDocPar`), `texto:`, `campo:`, `legenda:` |
| quadro, sombreamento, bordas | `quadro:linhas:` ou `quadro:linhas:larguras:centro:total:corpo:` (colunas desde 1), `sombreia:cor:`, `bordas:` |
| limpar o rodapé, tirar a linha do timbre, numerar no alto | `limpaRodape` (ou `limpaRodapeCom: #('Página' 'Empresa Exemplo Ltda.')`), `semLinhaNoTimbre`, `numeraNoAlto` |
| PDF com saída, campos atualizados, marcadores, por cima | `(ImperiumDocPdf de: arqs) em: pasta; atualizaCampos; marcadores; porCima; roda` |
| PDF sem título e autor | `(ImperiumDocPdf de: arq) semPropriedades; roda` |
| gravar os campos atualizados no próprio `.docx` | `(ImperiumDocPdf de: arq) gravaCampos; semPropriedades; roda` |

## API, com expressão e resposta

`W` = pasta de teste; `⏎` = quebra de linha; `…` = cortado aqui.

### ImperiumDocx: ler
```
ImperiumDocx em: 'W\relatorio.docx'
    → ImperiumDocx relatorio.docx: 5 parágrafos, 2 tabelas, 1 imagens
(ImperiumDocx em: 'W\relatorio.docx') texto
    → '1. OBJETO⏎Relatório do Projeto A, com negrito, …⏎Item | Descrição | Valor (R$)⏎1 | Serviço A | 100,00⏎…
(ImperiumDocx em: 'W\relatorio.docx') tabela: 1
    → Tabela 3 x 3
((ImperiumDocx em: 'W\relatorio.docx') tabela: 1) coluna: 'Valor (R$)'
    → #('100,00' '50,00' '150,00')
(ImperiumDocx em: 'W\relatorio.docx') procurar: 'relatorio'
    → ImperiumLista de 1 item: 2: Relatório do Projeto A, com negrito, …
(ImperiumDocx em: 'W\campos.docx') campos
    → ImperiumLista de 14 itens: controle destinatario = 'Clique aqui para inserir' | controle Assunto = 'velho assunto…' | controle urgente = '☐' | …
(ImperiumDocx em: 'W\campos.docx') tabelaDeCampos texto: 3
    → '14 linhas x 4 colunas⏎tipo	nome	valor	parte⏎controle	destinatario	Clique aqui para inserir	document.xml⏎…
((ImperiumDocx em: 'W\relatorio.docx') propriedades) at: 'autor'
    → 'Empresa Exemplo'
```
`texto` é só o corpo. **`textoCompleto`** traz também controle de conteúdo (sumário), caixa de texto, texto inserido em revisão, cabeçalho e
rodapé. Outras: `paragrafos`, `linhas`, `tabelas`, `imagens`, `nomes`, `parte:`.

### ImperiumDocxNovo: preencher um modelo
```
| d x | d := ImperiumDocxNovo de: 'W\campos.docx'.
x := d preenche: {'numero'->'001/2026'. 'data'->'27/12/2026'. 'prazo'->'15 dias'}.
d troca: 'Urgente' por: 'Prioritário'.
d tabela: 1 repete: 2 com: #(('1' 'Alvenaria' '10,00') ('2' 'Reboco' '20,50')).
d gravarEm: 'W\oficio 018.docx'. x
    → '4 campo(s) preenchido(s); sem valor: destinatario, Assunto, urgente, processo, projeto, bloco, local'
| d | d := ImperiumDocxNovo de: 'W\campos.docx'. d troca: 'Urgente' por: 'Prioritário'
    → 1
(ImperiumDocxNovo de: 'W\campos.docx') gravarEm: 'W\peca.docx'
    → ERRO: ImperiumErro: já existe, nada gravado: W\peca.docx
```
- Campos que `preenche:` reconhece, pelo nome: `{{nome}}` no texto (mesmo partido em vários trechos), controle de conteúdo (marca ou
  título; caixa de seleção com `true`/`false`), campo de formulário, mala direta (vira texto) e indicador. A resposta diz o que ficou sem valor
  e o que não existe no modelo: ler antes de gravar.
- `troca:por:` devolve quantas trocas fez; 0 = o texto não está lá.
- `tabela: n linha: l coluna: c poe:` escreve numa célula (tudo desde 1, a linha 1 é o cabeçalho); `tabela:repete:com:` usa uma linha como modelo.
- `propriedadesDe: 'Empresa Exemplo'` = autor e último a gravar trocados, comentários, assunto, palavras-chave, categoria e situação vazios;
  `propriedade: 'titulo' poe:`.

### ImperiumDocxNovo: montar em papel timbrado
```
| d | d := ImperiumDocxNovo de: 'C:\exemplo\timbre.docx'.
d esvazia; margensTimbre; limpaRodape; numeraNoAlto.
(d par: '**1. OBJETO**') semRecuo; antes: 12.
d legenda: 'Quadro 1'; quadro: #('Item' 'Valor (R$)') linhas: #(('1.9' '10,00') ('Total' '10,00')) larguras: #(60 40) centro: #(2) total: true corpo: 9.
d imagem: 'W\foto.png' larguraMm: 60.
d gravarEm: 'W\peca.docx'
    → 'W\peca.docx'
```
`margensTimbre` = 3 / 2 / 4,5 / 3 cm (esquerda, direita, alto, baixo), cabeçalho a 1,7 e rodapé a 1,2 cm; para outras, `esquerda:direita:alto:baixo:cabecalho:rodape:`.
`ImperiumDocPar`, em cascata: `centro esquerda direita justificado recuo: semRecuo entrelinha: antes: depois: juntoDoProximo tamanho: fonte: negrito
italico cor: estilo: texto: textoCru: campo:`. `quebraDePagina` e `paragrafo` também estão no documento.

### ImperiumDocPdf: PDF pelo Word
```
(ImperiumDocPdf de: 'W\oficio.docx') roda
    → 'PDF gerado: W\oficio.pdf (5 páginas)'
(ImperiumDocPdf de: 'W\sumario.docx') atualizaCampos; marcadores; em: 'W\pdf'; roda
    → 'PDF gerado: W\pdf\sumario.pdf (11 páginas)'
```
- `de:` aceita um caminho, uma lista ou curinga no nome; `para: 'C:\exemplo\nome.pdf'` com um só. Sem `porCima`, o PDF que existe fica e o novo sai `nome (2).pdf`.
- O Word abre uma **cópia em pasta local temporária**: o original não é aberto, travado nem entra nos recentes; o PDF é copiado com SHA-256 conferido.
- `gravaCampos` é o único que altera o `.docx` (por cima, a pedido): autor e último a gravar voltam a ser os que estavam.
- `ImperiumWordProprio com: [:wd | …]` = Word próprio, invisível, que sempre fecha, para o que mais for preciso.
- **A fila (`com.lock`) e a RAM são de quem chama.** A imagem fica presa enquanto o Word trabalha: numa cópia própria, não na compartilhada.

### Linha de comando (`ImperiumCaixa cx:`)
`doc-texto ARQ [--tudo]` · `doc-campos ARQ` · `doc-preenche MODELO SAIDA --campo nome=valor [--troca antigo=novo]` ·
`docx2pdf ARQ... [--saida PASTA] [--pdf ARQ.pdf] [--campos] [--grava-campos] [--marcadores] [--sem-propriedades] [--por-cima]`

## Leitura sem o Word

Texto conferido caractere por caractere contra o python-docx em um conjunto grande de documentos.
Documento de cerca de 1 milhão de caracteres de XML e dezenas de tabelas: 0,14 s; ofício: 0,03 s. O zip e o XML são os da família Planilha, sem mudança.
Gravar um `.docx` de 3,9 MB (18 fotos) leva 0,5 s, porque as fotos são recomprimidas.

## Comportamento

1. `quadro`: as bordas entram na posição que o esquema do Word pede.
2. `semLinhaNoTimbre` não cria cabeçalhos vazios de 1ª página e de página par.
3. PDF: título e autor vêm do `.docx`; `semPropriedades` os deixa de fora.
4. `atualizaCampos` não toca em campo de formulário (o que estava digitado fica).
5. `gravaCampos` preserva autor e último a gravar.
6. Mescla vertical estragada (sem célula de cima) dá o texto da própria célula.

## Armadilhas pagas

- **`ScreenUpdating` falso no Word tira do PDF as bordas do cabeçalho e do rodapé**, com texto e folhas iguais: só a comparação por imagem mostrou. Não se usa.
- `AutomationSecurity = 3` trava a exportação com o suplemento do Acrobat. Não se usa.
- Controle de conteúdo com vínculo de dados volta ao valor antigo quando o Word abre: `preenche:` tira o vínculo.
- No Cuis, `OrderedCollection>>removeIndex:` conta pela posição interna: usar `removeAt:`. Aspas duplas dentro de comentário o encerram.

## Ilhas

- **Word por COM** (`ImperiumPrograma`): paginação, PDF e atualização de campos; não há outro motor equivalente.
- `pdftotext` só serve ao `teste_word.st`.

## O que ficou de fora

- Trocar uma foto que já está no modelo.
- Lista numerada, nota de rodapé, comentário e controle de alterações.

## Limites

- `*` no texto de `par:` é itálico: para asterisco de verdade, `textoCru:`. JPG de celular entra sem girar pelo EXIF.
- `.doc`, `.rtf` e `.odt` só viram PDF; leitura e preenchimento são de `.docx`. Arquivo com senha não abre.
- O teste não cobre: Word aberto ao mesmo tempo por outra pessoa ou programa (a instância é sempre nova, mas não foi ensaiado), documento com
  macro e campo que aponta para outro arquivo.

## Medidas (mediana de 5, servidor no ar)

Caracteres do comando / da resposta / segundos. "Antes" = um processo Python ou PowerShell por comando.

| Tarefa | Antes | Imperium |
|---|---|---|
| texto e tabelas de um ofício | 157 / 15.138 / 0,518 | 101 / 15.137 / 0,031 |
| texto de um documento com dezenas de tabelas | 159 / 41.537 / 0,644 | 103 / 41.536 / 0,137 |
| montar peça timbrada com quadro | 658 / 71 / 0,515 | 486 / 71 / 0,173 |
| PDF de um ofício de 5 folhas pelo Word | 295 / 98 / 6,131 | 184 / 97 / 3,224 |
