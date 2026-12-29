# desenho: escrita de DXF, DWG e PDF em Smalltalk (módulo M, 26/12/2026)

Desenha em memória e grava: **DXF** R2018 em texto, direto pelo Smalltalk; **DWG** e **PDF** das folhas pelo accoreconsole (módulo `accore`); DWG de trabalho também pelo ODA (módulo `dxf`). Sem Python, sem AutoCAD aberto, sem janela.

Carregar (numa chamada; usar na seguinte): `ChangeSet fileIn: 'G:\Meu Drive\Imperium\engenharia\cad\desenho\carrega.st' asFileEntry`. Traz junto `dxf` e `accore` se faltarem. Categoria `Imperium-Cad`, classes `ImperiumDesenho` e `ImperiumDes…`; nenhuma classe de outro pacote é estendida.

**Expressão e resposta real de cada mensagem: `exemplos.txt`** (84, conferidas pelo teste). Desenho com todos os tipos: `exemplo_completo.st`.

## 1. As cinco regras
1. **Geometria na unidade do desenho; texto, seta e símbolo sempre em mm da folha.** No modelo, a conversão vem da escala da vista (`na:escala:faz:` ou `escala:`). Altura 2,5 é 2,5 mm no papel em qualquer escala.
2. Ponto = `x@y` ou `#(x y)`; retângulo = `#(x0 y0 x1 y1)`; ângulo em graus, anti-horário; cor = ACI ou `#(r g b)`. Listas lidas de JSON entram sem converter. Negativo depois de `@` pede espaço: `2@ -1`.
3. Camada tem de ser criada antes; nome errado é erro com a lista das que existem.
4. Primitiva devolve a **entidade**, que aceita `cor: camada: espessura: (mm) tipo: (de linha) atras naFrente`. Quadro, legenda e notas devolvem o **ponto livre logo abaixo**.
5. Antes de plotar: `d confere` (tabela vazia = nada achado).

## 2. De ponta a ponta em 15 linhas (`exemplo.st`)
```smalltalk
| d r planta f p k |
k := (ImperiumWin32 variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_cad\M\exemplo'.
d := ImperiumDesenho novo: 'm'. d substitui; camada: 'PAREDE' cor: 6 espessura: 0.6; camada: 'FINA' cor: 1 espessura: 0.1; camada: 'TEXTO' cor: 2 espessura: 0.2; camada: 'COR' cor: 8.
d usa: {#textos->'TEXTO'. #cotas->'TEXTO'. #titulos->'TEXTO'. #quadros->'TEXTO'. #hachuras->'COR'. #molduras->'PAREDE'}.
r := ImperiumDesRegiao new mais: #(#(0 0 5 0.15) #(0 3.85 5 4) #(0 0 0.15 4) #(4.85 0 5 4)); menos: #(#(1 0 1.9 0.15) #(2 3.85 3.5 4)).
planta := d modelo na: 0@0 escala: 50 faz: [:m |
	m preenche: r cor: #(232 140 100) contorno: 'PAREDE'; camada: 'FINA'; porta: 1@0.15 fechada: 1.9@0.15 aberta: 1@1.05; retangulo: #(2 3.85 3.5 4).
	m textos: #('SALA' 'A = 17,39 m²' '±0,00') em: 2.5@2 alturas: #(3.5 2.5 2.5).
	m cotasX: #(0 0.15 1 1.9 4.85 5) y: 0 linha: -0.6; cotasX: #(0 5) y: 0 linha: -0.95; cotasY: #(0 0.15 3.85 4) x: 0 linha: -0.6].
f := d folha: 'ARQ-01' formato: 'A3'. f moldura; vista: planta centro: 130@170 titulo: 'PLANTA BAIXA'.
p := f quadro: 'QUADRO DE ÁREAS' colunas: #(60 26) cabecalho: #('AMBIENTE' 'ÁREA (m²)') linhas: #(#('SALA' 17.39)) em: 300@280.
p := f legenda: 'LEGENDA' itens: {'Alvenaria'->#(232 140 100)} em: p.
f notas: 'NOTAS' itens: #('Medidas em metros; as cotas prevalecem sobre a escala.') em: p largura: 100.
f carimbo: {'OBRA'->'EDIFICAÇÃO DE EXEMPLO'. 'TITULO'->'PLANTA BAIXA'. 'DATA'->'26/12/2026'. 'REVISAO'->'R00'}.
{d confere. d dxf: k , '.dxf'. d dwg: k , '.dwg'. d pdf: k , '.pdf'}
```

## 3. Documento (`d`)
| Mensagem | O que faz |
|---|---|
| `ImperiumDesenho novo: 'm'` | `'m'`, `'cm'` ou `'mm'` no modelo; folha sempre em mm |
| `camada: n cor: c` + `espessura: mm` + `tipo: t` + `plota: sim` | `TRACEJADA` (3/1,5), `OCULTA` (1,5/0,75), `TRACO-PONTO`, `PONTILHADA` já têm desenho, em mm da folha; outro: `tipoDeLinha: n tracos: #(6 -1 0 -1)` |
| `usa: {#textos->'…'. #cotas #hachuras #viewports #quadros #titulos #molduras}` | camada fixa por função; sem ela vale a camada corrente |
| `estiloDeTexto: n fonte: 'arial.ttf'` | já existe `ARIAL`; o último criado é o corrente |
| `cotaPadrao casas: 2; marca: #traco; texto: 2.5` | molde dos estilos `COTA50`, `COTA200`… criados sozinhos pela escala. Mudar antes da primeira cota. Também `tamanho: afastamento: passagem: folga: casasDoAngulo: fatorDeMedida: chamadaFixa: prefixo:sufixo:`. Marcas: `#traco #obliquo #seta #ponto` |
| `estiloDeCota: n escala: 50` | estilo à parte; escolher com `m estiloDeCota: n` (nil volta ao automático) |
| `bloco: n faz: [:b \| …]`, `bloco: n escala: 50 faz:` | bloco em mm (carimbo, símbolo de folha) ou na unidade do modelo |
| `modelo`, `folha: n formato: 'A2'`, `folha:formato:retrato:` | A0 a A4 |
| `confere`, `porTipo`, `porCamada` | conferência e contagem |
| `dxf: c`, `dwg: c`, `pdf: c`, `pdf: {…}` | no PDF, `*` no nome = um por folha (`'C:\x\CASA_*_R00.pdf'`); sem `*` = único com todas; a lista faz os dois numa plotagem só. `pdf:folhas:` escolhe as folhas |
| `dwgPeloOda: c` | DWG pelo ODA (0,3 s em vez de 1,1 s), só para arquivo de trabalho: ver a seção 9 |
| `substitui` | libera regravar. Pasta protegida (IMPERIUM_PROTEGIDOS) é recusada, salvo `permiteAcervo` |

## 4. Espaço (`m` = modelo, bloco ou folha)
- **Vista**: `v := d modelo na: 40@0 escala: 200 faz: [:m | …]` desloca a origem, liga a escala e devolve a `ImperiumDesVista` (caixa e tamanho na folha), que vai direto para `f vista:centro:titulo:`. `camada: n`, `camada: n faz: […]`, `mm: 2.5` (mm da folha na unidade do desenho), `caixa`.
- **Primitivas**: `linha:ate:`, `linhas:`, `polilinha:`, `poligono:`, `polilinha:bulges:fechada:` (+ `largura:`), `retangulo:`, `circulo:raio:`, `arco:raio:de:ate:`, `arco:de:ate:` (o menor), `elipse:raioX:raioY:` (+ `gira:`), `elipse:eixo:razao:de:ate:`, `solido:`, `pontoEm:`.
- **Texto**: `texto:em:altura:alinha:` (`#esquerda #centro #direita` na linha de base; `#meio #meioEsquerda #meioDireita`; `#topo…`), entidade aceita `gira: cabeEm: estilo:`; `textos:em:alturas:` (nome, área e nível centrados); `mtexto:em:altura:largura:`.
- **Hachura**: `hachura: forma cor: c`, `hachura: forma padrao: 'ANSI31' escala: 1 angulo: 0` (qualquer padrão do `acadiso.pat`), `preenche: forma cor: c contorno: camada`, `contorna:camada:`. Forma = pontos, retângulo, lista de contornos (o de fora e os furos), `ImperiumDesRegiao`, polilinha fechada ou círculo. Vai para trás das linhas.
- **Região** (paredes menos vãos): `ImperiumDesRegiao new mais: rets; menos: rets` → `contornos area`. Vale a ordem das operações; só retângulos sem giro.
- **Cotas**: `cotasX: xs y: y linha: yl` e `cotasY: ys x: x linha: xl` (cadeias), `cotaH:ate:y:`, `cotaV:ate:x:`, `cota:ate:linha:` (alinhada), `cota:ate:linha:angulo:`, `cotaAngular:de:ate:raio:`, `cotaRaio:raio:angulo:`, `cotaDiametro:raio:angulo:`. Entidade aceita `texto: '3 x <>'` e `textoEm: p`.
- **Símbolos**: `porta:fechada:aberta:`, `nivel:em:` (+ `para: #esquerda`), `nivelEmPlanta:em:`, `corte:de:ate:seta:`, `seta:ate:`, `chamada:de:a:`, `norte:raio:`, `titulo:escala:em:`.
- **Blocos**: `inserir:em:` e `inserir:em:atributos:`; entidade aceita `escala: escalaX:y: gira:`. Dentro do bloco: `(b atributo: 'TAG' em: p altura: 3) alinha: #meio; cabeEm: 40`.

## 5. Folha (`f`)
`moldura` (25 mm à esquerda; 10 mm em A0 e A1, 7 mm nos outros), `interna`, `vista:centro:titulo:` (viewport do tamanho da vista, título e escala embaixo; `titulo: nil` = sem), `viewport:centro:escala:` (aceita `congela: camadas`), `quadro:colunas:cabecalho:linhas:em:`, `legenda:itens:em:`, `notas:itens:em:largura:`, `carimbo:`, `ctb:`.
- Viewport travada, na escala exata, em `VIEWPORTS` (criada sem plotar) ou na camada do `usa:`.
- `carimbo:` = 178 x 50 mm no canto inferior direito, campos `OBRA LOCAL DISCIPLINA TITULO ESCALA DATA REVISAO FOLHA NUMERO`; ESCALA, FOLHA e NUMERO saem sozinhos. Outro carimbo: `bloco:faz:` com atributos.
- Configuração gravada no layout: DWG To PDF.pc3, ISO full bleed, 1:1 em mm, área = layout, `monochrome.ctb` (ACI sai preto; `#(r g b)` sai na própria cor).

## 6. Como a cota chega ao PDF
**O Smalltalk grava o bloco da cota** (`*D1`…: linha, chamadas, marcas e número) e a entidade DIMENSION que o usa. Não depende de o AutoCAD regenerar, então o DXF puro já mostra a cota. Conferido: mandando o AutoCAD regenerar tudo pelo estilo, as cotas da planta 1:50 saem no mesmo lugar e com o mesmo número.
O traço oblíquo sobe 1 mm para dentro do vão, na altura do número: só cabe o número que fica a 0,4 mm dele (e a 0,5 mm da outra ponta). Se cabe justo, sai um pouco do meio, e a posição vai gravada na cota.
Número que não cabe entre as chamadas vai para fora da ponta livre da cadeia ou para depois das chamadas, embaixo do próprio vão (um pouco para o lado, se preciso), no primeiro lugar sem texto nem linha; ao lado, embaixo do vizinho, só em último caso. Cadeia com vários vãos de 0,15 seguidos sobre outra cadeia pode deixar um número cruzando uma chamada: o `confere` aponta e `textoEm:` resolve.
Raio, diâmetro e ângulo saem com seta cheia (troca gravada na própria cota), mesmo com `#traco` no estilo.

## 7. `confere`
Acha texto sobre texto, texto sobre linha (contando o traço das marcas de cota e o pé de ç g j p q y), texto de cabeça para baixo, item fora da moldura (ou da folha), viewport cortando desenho e viewport vazia. Não olha hachura, nem a distância entre duas viewports: o traço de uma sobre a outra só se vê no PDF.

## 8. Teste e tempo
`imperium.sh -bruto -max 0 -t 600 -f teste.st`, numa cópia própria da imagem, cerca de 15 s: **OK 47 / FALHA 0**. Cobre: contas; os defeitos relatados em 27/12/2026 (número encostado na marca, sublinhado na cedilha, rótulo do carimbo, marca do DWG); 20 recusas; ezdxf (`readfile` + `audit`: 0 erro, 0 conserto) com contagem por tipo e por camada, medidas, camadas, papel, escalas, cores, textos e atributos iguais aos pedidos; releitura do DWG pelo módulo `dxf`; AUDIT do AutoCAD com 0 erro no DXF puro e no DWG; PDF (páginas, medidas, acentos e números como texto); os cinco formatos nos dois sentidos; e os `exemplos.txt`. O PDF foi também conferido por imagem.

| | Tempo |
|---|---|
| Gravar 1.000 entidades em DXF (100 cotas, 200 textos, 100 hachuras) | 0,09 a 0,10 s (criar em memória: 0,01 s) |
| `exemplo.st`: DXF / DWG pelo ODA / PDF | 0,02 / 0,36 / 2,5 s |
| `exemplo_completo.st`, 2 folhas: DXF / DWG / DWG pelo ODA / PDF (único + por folha) | 0,04 / 0,8 / 0,3 / 2,6 a 3,1 s |

`pdf:` refaz o DWG por dentro: não precisa de `dwg:` antes. O tempo é quase todo do accoreconsole subindo.

## 9. Decisões e limites
- **Janela "Open - Foreign DWG File"** (27/12/2026): o AutoCAD e o Civil 3D perguntam quando o DWG não traz a marca "Trusted DWG", que só programa da Autodesk grava. Não há cabeçalho do DXF nem versão do ODA que a dê, e o DWG que já passou pelo ODA continua sem ela mesmo regravado pelo accoreconsole. Por isso `dwg:` abre o **DXF** no accoreconsole e grava dali: a marca está no arquivo (o teste procura). Provado no Civil 3D em 27/12/2026: um DWG do `dwg:`, passado na linha de comando do programa, abriu sem a janela. Outro caminho, sem regravar: abrir pelo COM (`Documents.Open`), que não pergunta.
- Título: sublinhado 2,4 mm abaixo da linha de base (a cedilha desce 1,5 mm). Rótulos do carimbo com 2,5 mm.
- Espessura: o AutoCAD só aceita valores fixos; vale o mais próximo (0,10 vira 0,09 mm).
- Tipo de linha em mm da folha (PSLTSCALE 1): certo nas viewports; na aba Model o traço aparece grande.
- **A0 deitado**: o DWG To PDF.pc3 não tem esse papel; sai no A0 em pé com giro de 90 graus, e o PDF abre deitado.
- MTEXT grava as quebras de linha; `{ } \ ^` saem como letra (sem formatação interna).
- As medidas de texto usam a TrueType do estilo; fonte SHX fica aproximada.
- `pdfinfo` acusa "Syntax Error" nos metadados de todo PDF do DWG To PDF.pc3, também nos do método em Python; as páginas abrem normalmente.
- De fora: SPLINE, imagem, xref, tabela nativa (`quadro:` desenha linhas e textos), MULTILEADER, viewport não retangular, cota ordenada, hachura associativa, soma de polígonos inclinados. PURGE do AutoCAD, só pelo módulo `accore`.
- `ImperiumDesPlota` (`dwg:folhas:pasta:` e `une:em:`) é a única classe que plota: o módulo `plota` pode trocá-la mantendo as duas mensagens.
- **Ilhas**: nenhuma em Python (`gabarito.py` é só do teste). Programas comandados: ODA File Converter, accoreconsole e `pdfunite` do poppler (PDF único com mais de uma folha).

## Arquivos
`Imperium-Desenho.st` (documento, estilos, região) · `Imperium-Desenho-Entidades.st` · `Imperium-Desenho-Espaco.st` (primitivas, cotas, símbolos, folha, conferência) · `Imperium-Desenho-Escritor.st` (DXF e plotagem) · `carrega.st` · `teste.st` · `exemplo.st` · `exemplo_completo.st` · `exemplos.txt`

## Medidas (mediana de 5)
Planta simples em DXF: 0,15 s × 0,40 s com o ezdxf; em DWG pelo ODA: 0,44 s × 0,87 s (esse caminho é o `dwgPeloOda:`; o `dwg:` leva 1,1 s). O lado Python é um script ezdxf equivalente.
