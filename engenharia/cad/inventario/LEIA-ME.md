# Inventário de DWG/DXF (módulo G)

Raio-X de um desenho sem abrir o AutoCAD: converte `dwg_inventario.py` para Smalltalk. Só lê o desenho. Situação em 26/12/2026: `teste.st` com **OK 277 / FALHA 0**.

Carregar: `ChangeSet fileIn: 'G:\Meu Drive\Imperium\engenharia\cad\inventario\carrega.st' asFileEntry` (numa chamada; usar na seguinte). Carrega antes o módulo `dxf`, de que depende. Uma classe, `ImperiumDwgInventario`, categoria `Imperium-Cad`; nenhuma extensão de classe de outro pacote.

## API (respostas reais da casa do método Imperium, `CASA_ARQ_R00.dwg`, copiada como `casa_t2.dwg`)

```smalltalk
| i | i := ImperiumDwgInventario de: 'C:\x\casa_t2.dwg'.     "ou .dxf"
"ImperiumDwgInventario casa_t2.dwg (R2018, metros): model 599 ent, 4 layouts, 10 camadas (1 vazias), 1 blocos, 0 xrefs, 0 imagens, lixo distante 0, proxies 0"
```
A linha acima já responde a maioria das perguntas. `i resumo` devolve a tela do script Python, linha por linha (camadas, pranchas, avisos).

| Mensagem | Resposta |
|---|---|
| `i resumo` | `casa_t1.dwg  \|  AC1032 (AC1032)  \|  unidade: metros` + model por tipo, extensão real, camadas/blocos/xrefs/imagens, avisos e uma linha por prancha |
| `i camadas` | `Tabela 10 x 10`: camada, cor, true_color, tipo_linha, espessura, plota, ligada, congelada, travada, entidades |
| `i camadasVazias` | `#('Defpoints')` |
| `i blocos texto: 3` | `bloco insercoes entidades xref caminho` / `_ArchTick 278 1 falso` (conta também as inserções dentro de outros blocos) |
| `i xrefs`, `i imagens` | `Tabela 0 x 5`, `#()` (nos dois, o caminho gravado no desenho) |
| `i layouts texto: 1` | `ARQ-01 1 193 1 DWG To PDF.pc3 ISO_full_bleed_A2_(594.00_x_420.00_MM) monochrome.ctb #(594.0 420.0) layout 1:1 #(0.05)` |
| `i entidades texto: 3` | `Model LINE 156` / `Model DIMENSION 139` / `Model LWPOLYLINE 132` / `... mais 24 linhas` |
| `i extensaoReal` | `#(-2.25 -50.83 89.3 21.77)`: menor e maior centro de entidade do model, sem o lixo distante |
| `i quantosLonge`, `i lixo` | `0`, `Tabela 0 x 5` (handle, tipo, camada, x, y; até 50) |
| `i proxies` | `Tabela 0 x 3`: objetos do Civil 3D e afins por espaço e camada |
| `i estilosDeTexto texto: 5`, `i estilosDeCota` | `Standard arial.ttf 0.0` …, `#('ISO-25' 'COTA50' 'COTA200')` |
| `i desenho` | o `ImperiumDxf` já aberto, para seguir consultando sem ler de novo |
| `i dicionario` | tudo num `OrderedDictionary`, com os nomes de campo do `inventario.json` |
| `i gravaEm: 'C:\saida'` | os três caminhos: `<nome>_inventario.json`, `_camadas.csv`, `_blocos.csv` (`nil` = pasta de trabalho). Recusa o acervo e arquivo que já existe; `gravaEm:substituindo: true` regrava |
| `ImperiumDwgInventario doDesenho: umImpDxf` | a partir de um desenho já aberto |

Lixo distante: entidade a mais de 10 vezes a distância típica (95 % das entidades) da mediana do desenho, no mínimo 1.000 unidades.

## Teste

`imperium.sh -t 900 -max 0 -bruto -f teste.st`, numa cópia da imagem com o `carrega.st` rodado. Compara, campo a campo, o `dicionario` com o `inventario.json`, o `resumo` com a tela e os CSV byte a byte, em nove desenhos: as duas casas e dois DWG reais de projeto, opcionais (cópias), os sintéticos do módulo `dxf` (R2018, R2000, R12 e 10.000 entidades) e o `lixo.dxf` do `gera_teste.py` (59 entidades longe, 4 proxies, blocos aninhados). O gabarito roda sozinho quando falta o `.txt` em `<pasta de trabalho>\G\teste\py`. Os desenhos são copiados à mão para `%LOCALAPPDATA%\imperium_trabalho\imperium_cad\G\teste`; faltando algum, o teste acusa.

### Diferenças em relação ao Python (explicadas)
- `estilos_cota`: o ezdxf acrescenta `Standard` quando o arquivo não tem; aqui sai só o que existe.
- R12: o ezdxf inventa um `Layout1`; aqui `layouts` fica vazio (em `entidades_por_espaco` o nome aparece, com as entidades do papel).
- Objeto `AECC_…` ou `AEC_…` solto no DXF: o script Python para com erro (`Invalid DXF attribute "layer"`); aqui entra em `proxies`.
- Caixa de texto em bloco de escala desigual e de MTEXT sem largura é medida de outro jeito (ver `dxf\LEIA-ME.md`): pode mudar o centro da entidade, nunca a contagem. Não apareceu em nenhum dos nove desenhos.
- `gravaEm:` não sobrescreve sem `substituindo: true` (o Python regrava sempre).

## Tempo (mediana de 5, DXF já no cache do ODA nos dois)

| Tarefa | Imperium | Python |
|---|---|---|
| Casa, tela completa | 0,044 s | 1,604 s |
| DWG real de 1,5 MB (7.488 entidades no model) | 0,752 s | 10,396 s |
| DWG real de 0,8 MB, só as pranchas | 0,131 s | 4,978 s |

A extensão e o lixo só são calculados quando pedidos (o `printString` e o `resumo` pedem). A primeira leitura de um DWG soma a conversão pelo ODA (0,4 s na casa).

## O que ficou de fora
- Nada do script. Opção `--json-so`: não há mensagem própria (`dicionario` dá o mesmo sem gravar).
- `recover` do ezdxf para DXF quebrado: passar antes pelo ODA (`ImperiumOda converter: … audit: true`).
- DWG do Civil 3D de verdade não foi testado: os proxies vêm de um DXF sintético.

Ilhas: nenhuma. ODA File Converter só para DWG, pelo módulo `dxf`. Python só no teste, como gabarito.
