# Imagem de conferência de DWG/DXF (módulo J)

PNG ou PDF de um desenho, sem AutoCAD e sem janela: converte `dwg_imagem.py`. Só lê o desenho. Situação em 27/12/2026: `teste.st` com **OK 83 / FALHA 0**.

Carregar: `ChangeSet fileIn: 'G:\Meu Drive\Imperium\engenharia\cad\imagem\carrega.st' asFileEntry` (numa chamada; usar na seguinte). Carrega o que faltar: `dxf`, a expressão regular do `textos` e `nucleo\caixa`; pede os pacotes `Compression` e `Graphics-Files-Additional` do Cuis. Categoria `Imperium-Cad`, classes `ImperiumDwgImagem…`; nenhuma extensão de classe de outro pacote (`ImperiumDwgImagemFonte` é subclasse de `ImperiumDxfFonte`).

Como faz: o Smalltalk percorre as entidades, resolve cor, camada, bloco e tipo de linha, e **escreve o PDF vetorial direto**. O PNG é esse PDF passado no `pdftoppm`.

## API (respostas reais; `T` = pasta de teste)

```smalltalk
(ImperiumDwgImagem de: 'T\casa_t1.dwg') gravaEm: 'T\imperium\med_i.png'; yourself
"OK T\imperium\med_i.png (Model, 2397 x 1944 px, 102 kB, 537 ms)"
(ImperiumDwgImagem de: 'T\casa_t1.dwg') texto: 'cozinha' tamanho: '6,5'; gravaEm: 'T\imperium\ver_texto.png'; yourself
"OK T\imperium\ver_texto.png (Model, 1389 x 1158 px, 56 kB, 265 ms) janela -1.35,5.90 - 4.65,10.90"
(ImperiumDwgImagem de: 'T\casa_t1.dwg') espaco: 'ARQ-02'; mono; espessuras; gravaEm: 'T\imperium\ver_folha.pdf'; yourself
"OK T\imperium\ver_folha.pdf (ARQ-02, 419.8 x 296.7 mm, 46 kB, 65 ms)"
```
A extensão da saída escolhe PNG ou PDF. Para olhar: Read no PNG.

| Opção (antes de gravar) | Efeito |
|---|---|
| `espaco: 'ARQ-01'` | a prancha inteira, com as viewports; padrão `'Model'` |
| `janela: '0,0,6,5'` ou `#(0 0 6 5)` | zoom na região, na unidade do desenho |
| `texto: 'cozinha'`, `texto: 'cozinha' tamanho: '6,5'` | janela centrada no primeiro texto que casa (expressão regular, sem acento nem caixa); padrão 20 x 15 |
| `camadas: 'HACHURA\|0\.60'`, `ocultar: '0\.[12]0'` | só essas camadas; todas menos essas |
| `mono`, `colorido` | tudo em preto, inclusive os preenchimentos (área cheia cobre o que está atrás dela) |
| `fundoPreto` | papel preto |
| `px: 1600` | largura do PNG (2400) |
| `papel: '297,210'` | página em mm (padrão: 420 de largura, altura na proporção) |
| `espessuras` | espessura de linha do desenho (padrão: linha fina) |
| `substitui` | libera gravar por cima; sem ele, `ImperiumDwgImagem: já existe … (use substitui)` |

`i tamanhoPx` → `#(2397 1944)`, `i tamanhoMm`, `i janela`, `i caminho`, `i desenho` (o `ImperiumDxf` aberto), `i naoDesenhados` → `{'xref TOPO' -> 1 . 'INSERT sem definição' -> 1}` (o que ficou de fora também sai no fim da linha impressa). `ImperiumDwgImagem doDesenho: umImpDxf` parte de um desenho já aberto; várias imagens com o mesmo objeto não releem o arquivo.

Recusas: pasta protegida (`IMPERIUM_PROTEGIDOS`; `RECUSADO: …`), a própria entrada, extensão diferente de `.png` e `.pdf`, prancha ou texto que não existe.

## O que desenha
LINE, polilinhas (largura variável, arco, malha e faces), CIRCLE, ARC, ELLIPSE, SPLINE, RAY e XLINE (20 unidades), POINT (PDMODE), SOLID, TRACE, 3DFACE, HATCH e MPOLYGON (cheia e por padrão, com furo e estilo), TEXT, MTEXT com formatação (fonte, altura, cor, largura, inclinação, sublinhado, fração, parágrafo, máscara), atributos, DIMENSION, LEADER, MULTILEADER, MLINE, WIPEOUT, IMAGE (PNG, JPG, BMP e GIF; sem o arquivo, moldura e nome), OLE (retângulo), blocos em todos os níveis, em matriz e com recorte (XCLIP), viewports giradas e de contorno qualquer, camada congelada por viewport, transparência, ordem de desenho (DRAWORDER) e gráfico proxy (Civil 3D). O PDF sai com as camadas do desenho.

## Teste
`imperium.sh -t 900 -max 0 -bruto -f teste.st`, numa cópia da imagem (54 s com o gabarito pronto). São 14 casos (as duas casas, 10.000 entidades e o `imagem.dxf` do `gera_teste.py`, com todos os tipos), com as mesmas opções nos dois lados:

- **Tamanho**: página em pontos igual nos 17; PNG igual em 6 de 6.
- **Posição**: os dois PDFs pelo mesmo `pdftoppm` a 100 dpi; tinta sem par a até 2 pixels. Casa: **0 pixel** em 9 casos (de 70 mil a 488 mil pixels). DWG reais: até 266 em 121 mil (origem sorteada das hachuras no ezdxf).
- **Conta**: comprimento de traço e área de preenchimento por cor, lidos dos dois PDFs (traço 3.486,62 x 3.486,64 pt; cheio 30.916,4 x 30.916,2; caixa a menos de 0,001 pt; letra SHX a até 0,2 pt).
- **Por imagem**, olhando: Model, prancha, zoom por texto, fundo preto, monocromático com espessura, PDF, desenho sintético, prancha real de 13 viewports.

### Diferenças em relação ao Python

Em 27/12/2026 o `dwg_imagem.py` foi corrigido: cor 7 em papel branco, `--camadas`, `--ocultar` e WIPEOUT saem certos também lá, e o `teste.st` cobra a cor 7. As linhas da tabela sobre esses casos descrevem a versão anterior.

| Caso | Aqui | `dwg_imagem.py` |
|---|---|---|
| Camada de cor 7 e objeto por bloco, em papel branco | preto | **branco: some** (as linhas de cota da casa inteira não aparecem) |
| `--camadas` e `--ocultar` | filtram | **não têm efeito** (o ezdxf recarrega as camadas); no gabarito o filtro entra por um gancho |
| Cota | herda a camada e a cor da própria cota | fica na camada 0 |
| WIPEOUT | apaga com a cor do papel | retângulo preto |
| Tracejado em viewport | tamanho do papel (PSLTSCALE 1) | quase contínuo |
| Linha no PNG | 0,7 pixel; letra SHX reforçada | 0,2 pixel, apagada |
| `\P` depois de palavra que acabou de quebrar | nova linha | junta as duas palavras |
| MTEXT com formatação | outra distância entre linhas; negrito = Arial Bold | Arial Black |
| Arco por três pontos no gráfico proxy | passa pelos três | espelhado |
| `papel:` de proporção diferente da janela | mostra o que cabe na folha | só o que toca a janela |
| Bloco sem definição | segue e avisa | para com erro |
| Bloco em camada congelada | some inteiro | some só o que está na camada 0 |
| Imagem com caminho relativo | procura na pasta do DWG | procura na pasta do cache: não acha |

## Tempo (mediana de 5, DXF já no cache nos dois)
| Tarefa | Imperium | Python |
|---|---|---|
| Model inteiro da casa | 0,581 s | 4,293 s |
| Zoom no ambiente achado pelo texto | 0,510 s | 1,989 s |
| Prancha A2 com as viewports | 0,805 s | 4,799 s |

Em PDF, sem o `pdftoppm`: 0,04 a 0,07 s na casa; prancha real de 13 viewports, 1,7 s.

## Limites e o que ficou de fora
- Não substitui a plotagem com CTB (módulo `plota`): sem CTB, tipo de linha com texto ou símbolo sai contínuo, `%%u` não sublinha.
- Não desenha: MESH, REGION, 3DSOLID e TOLERANCE sem gráfico proxy, conteúdo de xref, MTEXT em colunas (sai numa coluna só), cor de camada própria de cada viewport, viewport que não é vista de cima. Os tipos que faltam aparecem em `naoDesenhados`.
- Escrito e **sem prova contra o gabarito**: ACAD_TABLE, OLE2FRAME, MPOLYGON, recorte invertido, máscara de fundo colorida, proxy com faces ou polilinha com normal; DWG de verdade do Civil 3D (o proxy do teste é sintético; LWPOLYLINE de proxy, comando 33, não é lida).
- Fonte `.ttc` e `.otf` caem na reserva (Arial).
- Hachura com mais de 200 mil traços para no limite e avisa.
- Desenho grande cresce a memória da imagem (até 336 MB no teste inteiro); a cópia deve ser fechada depois de lote.

Ilhas: nenhuma. Programa comandado: `pdftoppm` (poppler), só no PNG; `reg.exe` lê uma vez o nome das fontes quando um MTEXT pede fonte pela família. Python só no teste, como gabarito.

Arquivos: `Imperium-Dwg-Imagem.st` (porta de entrada) · `Imperium-Dwg-Imagem-Traca.st` (percurso, MTEXT, hachura, proxy) · `Imperium-Dwg-Imagem-Pdf.st` (letras e PDF) · `carrega.st` · `teste.st`, `gera_teste.py`
