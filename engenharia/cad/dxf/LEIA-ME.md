# Leitor de DWG/DXF em Smalltalk e ODA (módulo A)

Substitui `cad_comum.py` (abrir, ODA com cache, guardas das pastas protegidas, CSV pt-BR), `dwg_converte.py` (biblioteca Python de referência) e o **ezdxf na leitura**.
Só leitura: o DWG de origem nunca é alterado. Situação em 26/12/2026: `teste.st` com **OK 388 / FALHA 0**; medidas, diferenças e limites nas seções 6 a 8.

Carregar: `ChangeSet fileIn: 'G:\Meu Drive\Imperium\engenharia\cad\dxf\carrega.st' asFileEntry` (numa chamada; usar na seguinte).
Fonte: `Imperium-Dxf-Base.st` (geometria, texto, fonte, CSV), `Imperium-Oda.st`, `Imperium-Dxf.st`. Categoria `Imperium-Cad`. Nenhuma extensão de classe de outro pacote. Nenhuma ilha: o Python só entra no `gabarito.py` do teste, que não vem neste repositório.

**Uma resposta real para cada mensagem está em `exemplos.txt`** (expressão numa linha, `printString` na seguinte; `d` = a casa do método antigo, `s` = desenho sintético com todos os tipos). O teste roda esse arquivo inteiro e exige a mesma resposta.

## 1. Abrir e consultar

```smalltalk
| d | d := ImperiumDwg abrir: 'C:\x\CASA_ARQ_R00.dwg'.      "ou .dxf"
d                      "ImperiumDxf CASA_ARQ_R00 (R2018, metros): model 615 entidades, 4 layouts, 10 camadas, 176 blocos, 14 ms"
d versao               "'AC1032'"          d versaoNome "'R2018'"    d insunits "6"   d unidade "'metros'"
d cab: 'EXTMAX'        "#(89.644 23.340 …)  qualquer variável do cabeçalho, com ou sem $; cab:senao:; cabecalho = nomes"
d fatorUnidade         "#(1.0 '$INSUNITS 6 = metros')"        d fatorUnidade: 0.01   "informado"
d entidades            "do model: ImperiumDxfLista de 615 entidades: DIMENSION 175, LWPOLYLINE 124, …"
d porTipo              "{'DIMENSION' -> 175 . 'LWPOLYLINE' -> 124 . …}   maior primeiro"
d porCamada            "{'0.20mm' -> 396 . '0.10mm' -> 63 . …}"
d tipo: 'LINE'.  d naCamada: 'HACHURA'.  (d entidades camada: 'HACHURA') tipo: 'HATCH'.  d entidades tipos: #('LINE' 'ARC')
d handle: 'D3'         "DIMENSION D3 [0.20mm] '4,20' (2,250; 3,053)   qualquer espaço, bloco, tabela ou objeto; nil se não há"
d caixa                "#(xmin ymin xmax ymax) calculada do model"
d espacos: '*'         "{'Model' -> lista . 'ARQ-01' -> lista . …}; nil ou 'Model' = só o model; nome = o layout. O Model vem sempre primeiro (no Python a ordem é a do dicionário do arquivo); no R12, 'Layout1' = as do papel"
d espaco: 'ARQ-01'     "a lista de um layout; erro em uma linha se não existir"
```

`ImperiumDxfLista` é uma `OrderedCollection` (`do: select: detect:`; `collect:` devolve `OrderedCollection` comum), com `tipo: tipos: camada: porTipo porCamada contaPor: [:e | …] caixa explodidas`.

## 2. Tabelas, blocos, layouts

| Expressão | Resposta |
|---|---|
| `d camadas`, `d camada: 'x'` | `ImperiumDxfCamada`: `nome cor corVerdadeira ligada congelada travada plota espessura tipoDeLinha` (Defpoints nunca plota) |
| `d blocos` (sem os espaços), `d bloco: 'P1'`, `d todosOsBlocos` | `ImperiumDxfBloco`: `nome entidades base xref caminhoDoXref anonimo ehEspaco` |
| `d xrefs`, `d imagens` | blocos de xref; caminhos dos IMAGEDEF |
| `d layouts` (Model primeiro, na ordem das abas), `d layout: 'ARQ-02'` | `ImperiumDxfLayout`: `nome ordem entidades viewports impressora papel papelMm ctb tipoDeArea escala rotacaoDoPapel escalasDasViewports plot: codigo senao: x` |
| `d estilosDeTexto`, `d estiloDeTexto: 'ARIAL'`, `d estilosDeCota`, `d estiloDeCota: 'COTA50'`, `d tabela: 'LTYPE'`, `d objetosDoTipo: 'DICTIONARY'` | `ImperiumDxfRegistro` |

`d layout: 'ARQ-02'` imprime `ImperiumDxfLayout ARQ-02: 92 entidades, 2 vp | DWG To PDF.pc3 | ISO_full_bleed_A2_(594.00_x_420.00_MM) | ctb monochrome.ctb | layout 1:1`; `escalasDasViewports` → `#(0.05 0.2)` (unidade do desenho por mm do papel).

## 3. Entidade (`ImperiumDxfEntidade`)

**Códigos crus** (valem para todo registro): `e em: 40`, `e em: 62 senao: 256`, `e todos: 10`, `e pontoCru: 10`, `e pontosCrus: 10`, `e pares`,
`e na: 'AcDbLayout' em: 71 senao: 0` (só dentro da subclasse), `e xdata: 'ACAD'`. Texto, Float ou inteiro conforme o código.

**Comuns**: `tipo handle dono camada cor corVerdadeira tipoDeLinha espessura invisivel proxy nome doc`.

**Geometria já no sistema do desenho (WCS)**, inclusive com extrusão e dentro de bloco explodido; ponto = `#(x y z)`, ângulo em graus:

| Entidade | Mensagens |
|---|---|
| todas | `pontos`, `caixa` (`#(xmin ymin xmax ymax)` ou nil), `caminhos` (lista de `ImperiumDxfCaminho`), `achatada: dist` (pontos, curva com flecha < dist) |
| LINE, POINT, SOLID, 3DFACE, LEADER, SPLINE | `pontos` (SOLID já na ordem do contorno; SPLINE = pontos de controle) |
| LWPOLYLINE, POLYLINE | `pontos bulges fechada temArco larguraMaxima vertices polilinha3d malha trechos` |
| CIRCLE, ARC, ELLIPSE | `centro raio anguloInicial anguloFinal eixoMaior razao fechada`; `eixos` = `{centro. u. v. t0. t1}`: ponto(t) = c + u·cos t + v·sen t |
| TEXT, MTEXT, ATTRIB, MULTILEADER | `texto` (limpo, uma linha, igual ao `texto_limpo`), `textoComQuebras`, `textoCru`, `altura rotacao insercao pontoDoTexto alinhamento fonte`; cantos: `cantosDoTexto` / `cantosDoMtext` |
| DIMENSION | `medida textoExibido valorExibido sobrescrita medidaGravada tipoDeCota pontoDoTexto estiloDeCota ajuste: 144 senao: 1.0` (DIMLFAC etc.: xdata da cota, depois o estilo), `desenhoDaCota` |
| HATCH | `lacos` (contornos `ImperiumDxfCaminho` fechados), `padrao solida estiloDaHachura` |
| INSERT | `nome insercao escalaXYZ rotacao matrizDoBloco copias atributos atributo: 'TAG' explode explodeTudo` |
| VIEWPORT | `centro escalaDaVista pontos` |

`ImperiumDxfCaminho`: `achata: dist`, `pontosDeControle`, `fechado`, `temCurva`, `invertido`, `inicio`, `fim`, `passos` (`{fim}` reta, `{c1. c2. fim}` Bezier).

```smalltalk
(d handle: 'D3') textoExibido                      "'4,20'"
((d tipo: 'LINE') first) pontos                    "#(#(3.55 7.47 0.0) #(4.25 7.47 0.0))"
(d tipo: 'HATCH') first lacos first achata: 0.001  "19 pontos"
```

### Explodir bloco
`e explode` = um nível; `e explodeTudo` ou `lista explodidas` = todos (o `percorre()` do quantifica). Cada entidade que sai responde
`camadaEfetiva` (a camada 0 herda a do INSERT), `blocoRaiz` (`'-'` fora de bloco), `handleRaiz` (`'2F3/PORTA/MACANETA'`), `pai`, e toda a geometria já transformada.
INSERT em matriz (MINSERT) é repetido; ATTDEF fica de fora; xref continua INSERT; CIRCLE e ARC sob escala desigual respondem `tipo` = `ELLIPSE` (o gravado é `tipoCru`), e polilinha com arco sai em LINE e ELLIPSE.

## 4. ODA e guardas (`ImperiumOda`)

```smalltalk
ImperiumOda dxfEmCache: 'C:\x\a.dwg'                    "DXF R2018 no cache; chave = caminho real + tamanho + data (100 ns)"
ImperiumOda converter: 'C:\x\a.dxf' para: 'dwg' saida: 'C:\saida'          "ImperiumTabela: arquivo situacao saida bytes ms"
ImperiumOda converter: lista para: nil saida: nil versao: 'ACAD2013' audit: true substituir: false permitirAcervo: false
ImperiumOda converter: 'C:\x\*.dwg' para: 'dxf' saida: 'C:\saida'         "* e ? no nome do arquivo"
ImperiumOda pastaCache: 'C:\x\cache'                    "troca a pasta do cache; nil volta ao padrão"
ImperiumOda protegido: 'C:\exemplo\acervo\x.dwg'      "true com C:\exemplo\acervo em IMPERIUM_PROTEGIDOS (resolve junções)"
ImperiumOda protegidas                                  "as pastas da variável IMPERIUM_PROTEGIDOS (separadas por ;); protegidas: lista fixa; protegidas: nil volta à variável"
ImperiumOda checaSaida: s entradas: {e} permitirAcervo: false     "ImperiumErro 'RECUSADO: …'"
ImperiumOda pastaSaida: 'inventario' saida: nil permitirAcervo: false     "cria e devolve a pasta (padrão %LOCALAPPDATA%\imperium_trabalho\imperium_cad\saida\<nome>)"
ImperiumOda sha256: 'C:\x\a.dwg'
```
Já existe = `PULADO`; nunca sobrescreve sem `substituir: true`, nunca grava sobre a entrada.

## 5. CSV pt-BR e números (`ImperiumDxfCsv`)

```smalltalk
ImperiumDxfCsv gravar: 'C:\x\r.csv' cabecalho: #('camada' 'm') linhas: #(#('A' 1.2345)) casas: 3    "; , UTF-8 com BOM, CRLF"
ImperiumDxfCsv gravar: c cabecalho: h linhas: l casas: 3 substituindo: true permitirAcervo: false     "regravar o próprio relatório"
ImperiumDxfCsv decimal: 1.2345 casas: 3    "'1.234' (arredonda como o Python)"      arredonda:casas: = round()      curto: = :g
```
Texto: `ImperiumDxfTexto semAcento: 'Área'` → `'AREA'`; `umaLinha: simples: mtext:`. Conta com pontos: `ImperiumDxfGeo` (`distancia:ate: soma:com: caixa: uniao:com: centro:`, `janela: '10,2,3,20'` → `#(3.0 2.0 10.0 20.0)`, `ponto:dentroDe:`).

## 6. Teste

Numa cópia da imagem com o `carrega.st` rodado: `imperium.sh -t 900 -max 0 -bruto -f teste.st` (cerca de 3 min; quase tudo é a leitura dos 140 MB de gabarito).
Relatório por verificação em `%LOCALAPPDATA%\imperium_trabalho\imperium_cad\A\teste\resultado_teste.txt`. O `gabarito.py` roda sozinho quando falta o `.jsonl`.

Oito desenhos, cada entidade comparada com o ezdxf 1.4.4: as duas casas (DWG), dois DWG grandes de projeto, opcionais (dezenas de milhares de entidades cada), um sintético com os casos difíceis em R2018, R2000 e R12, e um de 10.000 entidades.
Campos: tipo, camada, handle, cor, tipo de linha, espessura, caixa, contornos achatados, números de cada tipo, textos, cotas, atributos, bloco de origem; e, por desenho, cabeçalho, camadas, blocos, xrefs, imagens, estilos e layouts. Tolerância: 1e-9 relativa.
Mais: guardas, SHA-256, arredondamento, CSV byte a byte, medidas de 9 fontes, ODA nos dois sentidos, recusas e os exemplos.

### Diferenças em relação ao ezdxf
Conhecidas e tratadas no teste. As de caixa ficam **fora do placar** e saem no relatório como `(informativo)`:

| Caso | Aqui | ezdxf |
|---|---|---|
| Caixa de TEXT ou MTEXT dentro de bloco com escala desigual (e do INSERT que o contém) | deforma o texto junto com o bloco | refaz o texto com outra altura e quebra; diferença de até 1,0 unidade num bloco de 7 x 13 no sintético |
| Caixa de MTEXT sem largura (41 = 0) e de cota que o contém | uma linha por parágrafo | quebra a cada palavra |
| Arco de 90° ou 180° de bloco girado | número de Beziers pode ser outro (último bit) | idem; a curva é a mesma, a caixa rápida muda (0,27 em 19.000 no pior caso real) |
| CIRCLE e ELLIPSE inteiras | percurso anti-horário | percurso ao contrário; a curva é a mesma (pontos até 0,028 % do raio, erro da própria Bezier) |
| `\U+XXXX` no texto | sempre vira o caractere | fica sem trocar em parte dos casos |
| Estilo de cota Standard ausente no arquivo; layouts do R12, que não existem | não inventa (só `espacos: '*'` traz `Layout1`) | acrescenta os dois |

## 7. Tempo (mesma máquina, mesmo DXF)

| | Imperium | Python |
|---|---|---|
| Ler casa (676 KB, 1.006 entidades) | 8 a 12 ms | 235 ms (1.101 ms com a subida do processo) |
| Ler DWG grande de projeto (7,4 MB, 16.565 no model) | 85 a 110 ms | 1.892 ms (2.827 ms com o processo) |
| Ler planta real (12,3 MB) | 130 a 170 ms | 2.890 ms |
| Caixa do model: casa / DWG grande | 14 / 119 ms | 283 / 1.727 ms |
| Explodir os blocos do DWG grande (17.714 entidades) | 2 ms | 246 ms |
| DWG da casa sem cache / com cache | 0,4 s / 11 ms | 0,3 a 0,7 s / 235 ms |

A leitura é preguiçosa: número e texto só são convertidos quando pedidos; por isso explodir custa quase nada e a conta vem depois, em cada `caixa` ou `pontos`.

## 8. Limites e o que ficou de fora

- DXF binário: recusa com erro (converter pelo ODA). Sem o `recover` do ezdxf para DXF quebrado: passar pelo ODA com `audit: true`.
- Só leitura: gravar DXF é do módulo `desenho`. Lançar o accoreconsole e copiar o DWG para trabalho são do módulo `accore`.
- `caixa` é a rápida (pontos de controle da curva), como o `bbox(fast=True)`: em arco pode passar do traço.
- **Escrito, mas sem prova contra o ezdxf** (não apareceu nos desenhos de teste): MULTILEADER, LEADER, MLINE, 3DFACE, TRACE, WIPEOUT, malhas de POLYLINE, SPLINE só com pontos de ajuste, hachura com aresta em spline, tabela e objeto do Civil 3D (`proxy`).
- Fonte SHX é medida pela TrueType equivalente (`txt romans simplex isocp monotxt romanc` sem extensão) ou pela Arial Unicode, como o ezdxf nesta máquina: a caixa do texto é aproximada.
- `medidaGravada` pode vir -1 (cota criada fora do AutoCAD); usar `medida`.
- O cache (`_cache_dxf_imp`) é separado do cache do Python e não se limpa sozinho.

## Medidas (mediana de 5)
Ler os textos ou contar por tipo: 0,16 s × 0,71 a 0,88 s do ezdxf (que abre um Python a cada chamada). Converter DWG em DXF: empate (0,47 × 0,46 s), o tempo é do ODA.
