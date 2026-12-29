# plota: PDF de pranchas, georreferência aplicada e terreno a partir do DWG (módulo L)

Converte `acc_plota.py`, o `--aplica` do `georref.py` e a leitura de DWG do `terreno_offline.py` (biblioteca Python de referência, fora deste repositório). Não abre janela nem visualizador; o DWG de origem nunca é aberto pelo AutoCAD (vai uma cópia, com SHA-256 conferido).

Carregar numa chamada, usar na seguinte: `ChangeSet fileIn: 'G:\Meu Drive\Imperium\engenharia\cad\plota\carrega.st' asFileEntry`. Traz `dxf`, `accore`, `pdf` e `geo` se faltarem. Categoria `Imperium-Cad`; nenhuma classe de outro pacote é estendida.

| Arquivo | O que é |
|---|---|
| `Imperium-Acc-Plota.st` | `ImperiumAccPlota`, `ImperiumAccPlotaItem`, `ImperiumAccPlotaRelato`, `ImperiumAccPlotaPapel` |
| `Imperium-Acc-Plota-Terreno.st` | `ImperiumAccPlotaGeorref`, `ImperiumAccPlotaTerreno`, `ImperiumAccPlotaPadrao` |
| `teste.st` | teste contra o Python de referência (com um `gabarito.py`, que não vem neste repositório) |

## 1. Plotar

```smalltalk
(ImperiumAccPlota em: 'C:\x\casa.dwg') todas; saida: 'C:\x\pdf'; roda.
"ImperiumAccPlota 4/4 folhas (A2 deitado 594 x 420 mm), 2,6 s, original_intacto sim, em C:\x\pdf"
((ImperiumAccPlota em: 'C:\x\casa.dwg') layouts: 'ARQ-01'; saida: 'C:\x\pdf'; roda) primeiro.
"OK ARQ-01: A2 deitado 594 x 420 mm, 1:1, monochrome.ctb, 122 kB"
((ImperiumAccPlota em: 'C:\x\papeis.dwg') layouts: #('A3-DEITADO' 'A3-EM-PE'); papel: 'A0'; roda) itens.
"{OK A3-DEITADO: A0 deitado 1189 x 841 mm, ajustar, monochrome.ctb, 84 kB . OK A3-EM-PE: A0 em pé 841 x 1189 mm, ajustar, monochrome.ctb, 84 kB}"
(ImperiumAccPlota em: 'C:\x\casa.dwg') model: '0,0,10,8'; papel: 'A4'; roda.
"ImperiumAccPlota 1/1 folhas (A4 deitado 297 x 210 mm), 1,8 s, original_intacto sim, em C:\…\imperium_trabalho\imperium_cad\plota"
```
Um PDF por folha, `<dwg> - <layout>.pdf`. **Sem opção nenhuma, vale o que está gravado no layout**: papel, lado, CTB e área.

| Mensagem | O que faz |
|---|---|
| `todas`, `layouts: 'A,B'` ou coleção, `model: 'x1,y1,x2,y2'` | o que plotar (layouts e Model podem ir juntos); layout vazio fica de fora e sai em `vazios` |
| `papel: 'A3'` | A0 a A5, B0 a B5, 2A0, 4A0 ou o nome exato (`ImperiumAccPlota papeis` lista os que esta máquina aceita). Papel diferente do gravado = extents ajustado à folha |
| `deitado`, `retrato` | troca o lado; sem isto, o do layout (Model: deitado) |
| `ctb: 'x.ctb'` | nome ou caminho; procura na pasta do DWG e em Plot Styles. Não achou = FALHA daquela folha, sem trocar a pena em silêncio |
| `area: 'extents'`, `janela: 'x1,y1,x2,y2'` (mm da folha), `escala: '1:1'` ou `'ajustar'` | força a área e a escala |
| `naEscala: 50` | Model em 1:50 pela unidade do desenho; avisa se não couber |
| `mono`, `png: 100`, `unico: 'nome.pdf'` | tudo na cor 7; imagem `<pdf>-1.png`; as folhas também num PDF só |
| `saida:`, `substituir`, `tempo:` (900 s), `guardaLog`, `permitirAcervo` | `permitirAcervo` libera gravar numa pasta protegida (`IMPERIUM_PROTEGIDOS`) |

`roda` → `ImperiumAccPlotaRelato`: `ok itens primeiro pdfs vazios unico perdidas erros faltas tabela originalIntacto segundos arquivoLog`. Item: `nome pdf ok motivo avisos papel deitado folhaMm area escala ctb bytes imagem`. A medida da folha é lida do PDF pronto; se não for a pedida, a folha vira FALHA.

Juntar PDFs: `ImperiumAccPlota une: {a. b} em: 'C:\x\tudo.pdf'`.

## 2. A0 deitado (e os outros tamanhos)

Lista perguntada ao próprio AutoCAD: no `DWG To PDF.pc3`, **A0, 2A0 e 4A0 só existem em pé**. De A1 a A5 e B0 a B5 há os dois lados. Resultado de cada caminho, conferido com 10 layouts (A0 a A4, deitado e em pé):

| Caso | `acc_plota.py` | aqui |
|---|---|---|
| A0 deitado gravado no layout como papel em pé + giro de 90° | certo, 1189 x 841 | certo, igual |
| `papel: 'A0'` sobre outro layout | **FALHA**: pede "A0 (1189 x 841)", que não existe; a recusa derruba o resto do script e as folhas seguintes | certo nos dois lados |
| A1 a A4 deitado | certo | certo, imagem igual |
| layout em pé (A0 a A4), sem opção | **folha deitada com o alto cortado** (o padrão é sempre `_L`; precisa de `--retrato`) | certo, em pé |

A regra que vale: o lado visto no PDF é o da resposta Landscape ou Portrait; o nome do papel só precisa ter as medidas. Quando os dois divergem, o PDF sai com `/Rotate 270` e os leitores o mostram direito. Programa que ignore o `/Rotate` verá a folha em pé.

## 3. Ligar ao módulo `desenho`

`ImperiumAccPlota ligaAoDesenho` faz o `d pdf:` do `desenho` plotar por aqui: recompila na imagem as duas mensagens do `ImperiumDesPlota` (`dwg:folhas:pasta:` e `une:em:`), sem tocar nos arquivos dele. Recarregar o `desenho` desfaz. O PDF sai igual dos dois jeitos; aqui se ganha a conferência da medida e o motivo da falha, ao custo de uma leitura do DWG (cerca de 0,4 s). O A0 deitado do `desenho` já estava certo.

## 4. Georreferência no DWG

```smalltalk
(ImperiumAccPlotaGeorref em: 'C:\x\*.dwg') georref: '0,0=495410.25,8411600.5; 10,0=495418.910254,8411605.5'; saida: 'C:\x\geo'; roda.
"ImperiumAccore gravação 1/1 ok, 1,1 s, 1 mensagens, 0 erros, original_intacto sim, FILEDIA 1/1"
```
Aceita também um `ImperiumGeorref`; atalho `ImperiumAccPlotaGeorref aplica: g em: arquivos`. Cópia nova `<nome> - GEORREF.dwg`; `sufixo: tempo: substituir permitirAcervo`. Resíduo acima de 5 cm com 3 pares ou mais é **recusado** (`resíduo de 18,6 cm, acima de 5 cm: confira os pares`); `mesmoComResiduo` libera. Só o Model anda: reenquadrar as viewports depois.

## 5. Terreno a partir do desenho

```smalltalk
| t | t := (ImperiumAccPlotaTerreno em: 'C:\x\terreno.dwg') camadas: 'pto-topo|^pontos'; ignoraZ0; yourself.
t perfilHandle: '30B' passo: 1; volumePlano: 12 poligonoHandle: '30C'. t
"ImperiumAccPlotaTerreno terreno.dwg (POINT 208, INSERT 200): ImperiumTin 364 pontos, 711 triângulos, cota 8,065 a 99,000, área 5.771,51 m² |
 perfil 139,04 m, 140 estacas, cota 9,337 a 14,451, 31 fora da TIN | plano 12,000: corte 1.866,02 m³, aterro 1.408,53 m³, área 1.952,50 m²"
t gravaEm: 'C:\x\saida'        "pontos.csv, perfil.csv, perfil.svg, terreno.json"
t tin cotaX: 495450 y: 8411630 "o ImperiumTin do módulo geo, com tudo o que ele faz"
```
Pontos do Model: POINT, INSERT, polilinha 3D, LWPOLYLINE com elevação e as pontas de LINE. `arestaMax: 30`, `pontos`, `linhaDe: handle`, `volumePlano:poligonoHandle:malha:empolamento:`. As opções vêm antes do cálculo: mudar uma delas refaz a superfície e apaga perfil e volume.
`camadas:` é expressão regular sem diferença de maiúscula (`ImperiumAccPlotaPadrao`): `. [ ] ( ) | * + ? ^ $ \d \w \s`. Recusa `{n}`, `(?…)` e `\b`.

## 6. Teste e tempo

`imperium.sh -bruto -max 0 -t 900 -f teste.st`, numa cópia com o `carrega.st` do `plota` e o do `desenho`: **OK 138 / FALHA 0** (do zero em cópia nova, cerca de 4 min; espera a RAM antes de cada AutoCAD, pelo `ImperiumRam`). Esse placar incluía dois desenhos reais de projeto, que saíram do teste publicado.

- PDF contra o do `acc_plota.py`: nº de páginas, medida da folha e texto iguais, e 0 região diferente na imagem a 60 dpi, em 19 folhas (casa, papéis, Model, mono, extents, janela, `acad.ctb`, papel inválido). Um PDF de cada tipo foi olhado por imagem.
- Georref: as 615 entidades da casa iguais às do Python e à conta direta. Terreno: `pontos.csv` e `perfil.csv` byte a byte, triângulos e volumes iguais em dois casos sintéticos. Padrões de camada: 450 casos contra o `re`.

| Tarefa (mediana de 5) | Imperium | Python |
|---|---|---|
| 4 pranchas A2 | 2,78 s | 3,18 s |
| janela do Model em A4 | 1,96 s | 2,50 s |
| georreferência aplicada | 1,31 s | 1,65 s |
| terreno do DWG, com perfil e volume | 0,21 s | 1,76 s (grava CSV, PNG e JSON) |

O tempo é quase todo do accoreconsole. DXF já em cache nos dois caminhos.

## 7. Diferenças do Python (todas no teste)

Em 27/12/2026 o `acc_plota.py` e o `cav_base.lsp` foram corrigidos: área "janela" gravada, layout em pé, A0, xref relativo e camada travada saem certos também no Python, e o `teste.st` cobra isso. As linhas abaixo sobre esses casos descrevem a versão anterior.

- **Prancha gravada com área "janela" e escala ajustada**: o Python plota a área layout em 1:1 e **corta a folha**. Numa prancha real de estrutura, perdia o carimbo e o quadro de aço. Aqui sai pela configuração gravada, folha inteira, praticamente igual ao PDF emitido (854 pixels diferentes a 60 dpi, contra 513.588). Com `papel:`, `ctb:`, lado ou `escala:` trocados, vale a janela gravada ajustada à folha.
- Layout em pé e A0: seção 2.
- **Xref e imagem de caminho relativo** vão junto com a cópia (o Python os perde). O que não for achado sai em `perdidas`; no PDF o AutoCAD escreve o caminho do xref no lugar.
- **Camada travada**: o `georref.py --aplica` deixa para trás, sem avisar, o que está nela. Aqui são soltas antes e devolvidas depois, com as congeladas.
- Model com UCS ou vista girada sai com o norte para cima.
- Desenho em modo `.stb` usa `monochrome.stb`.
- PDF existente é recusado (o Python apaga); `substituir` troca só depois de o novo ficar pronto.
- Papel recusado não derruba as outras folhas: as que faltaram são plotadas uma a uma. Os papéis são conferidos antes.
- LWPOLYLINE com extrusão: coordenada do desenho (o Python usa a do plano da entidade).

## 8. Limites e o que ficou de fora

- Um DWG por vez no `ImperiumAccPlota`, uma janela do Model por vez.
- Layout de área "layout" gravado em escala diferente de 1:1: plota 1:1 e avisa (use `escala:`).
- Folha gravada de cabeça para baixo (giro 180° ou 270°) sai na posição normal, salvo na configuração gravada.
- Xref dentro de xref não é levado se o caminho for relativo.
- Não testado: objeto do Civil 3D (o console roda sem `/product C3D`), `permitirAcervo` liberado, folhas B e maiores que A0, repetição folha a folha depois de uma recusa no meio do lote.
- PDF em ISO full bleed: traço na borda da folha pode perder metade da espessura em "ajustar", como no Python.

**Ilhas**: nenhuma em Python (só o teste). Programas comandados: accoreconsole, ODA File Converter, `pdfinfo`, `pdftoppm` e `pdfunite`. LISP: `cav_base.lsp` (só no `mono` e no georref) e quatro linhas geradas para soltar camadas.
