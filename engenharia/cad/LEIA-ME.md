# cad: desenho técnico (DWG, DXF e PDF) em Smalltalk

Família que converte para Smalltalk uma biblioteca Python de CAD (`cad_comum.py`, `dwg_*.py`, `acc_*.py`): ler, conferir, comparar, desenhar e plotar DWG,
quase sempre sem abrir o AutoCAD. Parte de **Engenharia Civil**. A biblioteca Python não vem neste repositório; os testes a usam como gabarito (ver "Testes").

> **Já na imagem `Imperium`**: os 13 módulos estão no `montagem\pacotes.txt`. Carregar à mão só numa imagem que não os tenha.

## Módulos

| Pasta | O que faz | Depende de | Placar do teste |
|---|---|---|---|
| `dxf` | lê DWG e DXF (DWG pelo ODA) sem ezdxf | ODA File Converter | OK 388 / FALHA 0 |
| `accore` | roda LISP no accoreconsole, sem janela, sobre cópia | AutoCAD 2025, `cav_base.lsp` | OK 44 / FALHA 0 |
| `pdf` | confere PDF de prancha: imagem, recorte, antes × depois | poppler, diff-pdf | OK 35 / FALHA 0 |
| `geo` | georreferência, superfície, perfil, corte e aterro | nada da família | OK 271 / FALHA 0 |
| `com` | AutoCAD aberto ou instância própria, por COM | AutoCAD 2025 | OK 50 / FALHA 0 |
| `c3d` | API do Civil 3D já aberto, pelo Dynamo; e o Civil 3D num comando só (`civil3d.sh`: abre, roda, plota e fecha) | `com`, `nucleo\ambiente`, Civil 3D | OK 28 / FALHA 0 sem o programa; com ele, ver o `LEIA-ME.md` do módulo |
| `inventario` | raio-X do desenho: camadas, blocos, pranchas, avisos | `dxf` | OK 277 / FALHA 0 |
| `textos` | lista e procura texto, lê quadro, acha cota digitada | `dxf` | OK 64 / FALHA 0 |
| `compara` | o que mudou entre duas revisões | `dxf` e o padrão de busca de `textos` | OK 51 / FALHA 0 |
| `plota` | PDF das pranchas, aplica georreferência, terreno do DWG | `dxf`, `accore`, `pdf`, `geo` | OK 138 / FALHA 0 |
| `desenho` | desenha do zero e grava DXF, DWG e PDF | `dxf`, `accore` | OK 41 / FALHA 0 |
| `imagem` | imagem PNG ou PDF de conferência do desenho | `dxf`, padrão de busca de `textos`, `nucleo\caixa` | em andamento, sem placar |
| `quantifica` | comprimentos, áreas e contagens por camada, com planilha | `dxf` e `accore` | em andamento, sem placar |

Todos pedem a imagem do Imperium (processos, sistema, linguagem; `com` e `c3d` também programas). Não confundir `engenharia\cad\pdf` (conferência visual de prancha) com `nucleo\pdf` (PDF em geral).

## Carregar
Uma chamada para carregar, a seguinte para usar. `<raiz>` = pasta do Imperium:
```smalltalk
ChangeSet fileIn: '<raiz>\engenharia\cad\plota\carrega.st' asFileEntry
Compiler evaluate: '<raiz>\engenharia\cad\com\carrega.st' asFileEntry fileContents      "com e c3d se carregam assim"
```
O `carrega.st` traz o que falta. **Ordem para carregar tudo**, pelas dependências acima: `dxf`, `accore`, `pdf`, `geo`, `textos`, `inventario`, `compara`, `desenho`, `plota`, `com`, `c3d`, e no fim `imagem` e `quantifica`. A ordem completa numa imagem só ainda não foi ensaiada.

## Uma linha de cada
Tiradas do `LEIA-ME.md` do próprio módulo, onde está a API inteira.

| Módulo | Expressão |
|---|---|
| `dxf` | `ImperiumDwg abrir: 'C:\x\CASA_ARQ_R00.dwg'` |
| `accore` | `ImperiumAccore contaCamadas: 'C:\p\*.dwg'` |
| `pdf` | `(ImperiumPdfConfere em: 'C:\t\antigo\CASA_ARQ_R00.pdf') pagina: 1 dpi: 100 em: 'C:\t\p1.png'` |
| `geo` | `ImperiumGeorref texto: '0,0=10,5; 10,0=19.99390827,5.348994967'` |
| `com` | `ImperiumAcad estado` |
| `c3d` | `ImperiumC3d estado` |
| `inventario` | `ImperiumDwgInventario de: 'C:\x\casa_t2.dwg'` |
| `textos` | `(ImperiumDwgTextos em: 'C:\x\*.dwg' busca: 'garagem\|varanda\|planta') resumo` |
| `compara` | `ImperiumDwgCompara antes: 'C:\x\casa_t1.dwg' depois: 'C:\x\casa_t1_ed.dxf'` |
| `plota` | `(ImperiumAccPlota em: 'C:\x\casa.dwg') todas; saida: 'C:\x\pdf'; roda` |
| `desenho` | `d := ImperiumDesenho novo: 'm'` (desenho completo em 15 linhas: `engenharia\cad\desenho\exemplo.st`) |
| `imagem`, `quantifica` | sem `LEIA-ME.md` ainda |

## Qual usar
- **Só ler ou conferir**: `inventario`, `textos`, `compara`, `dxf`. Não abrem o AutoCAD.
- **Desenhar projeto novo**: `desenho`, depois `plota`.
- **Alterar DWG que existe**: `accore`, que grava cópia nova.
- **Desenho aberto na tela**: `com`. Trava o servidor enquanto roda: usar em cópia própria da imagem.

## Regras
Nada se grava numa pasta protegida sem opção explícita; o original nunca é alterado; arquivo existente não é sobrescrito. AutoCAD que já estava aberto não se toca, salvo leitura pelo `com`. Programa por COM entra na fila `com.lock` e respeita o teto de memória (`ImperiumRam`, da família `nucleo\ambiente`).

## Configuração (variáveis de ambiente)
| Variável | Para quê | Vazia |
|---|---|---|
| `IMPERIUM_PROTEGIDOS` | pastas onde a família não grava sem `permitirAcervo` (ou `permiteAcervo`, `permitindoAcervo:`), separadas por `;`. Ex.: `D:\Projetos\Entregues;P:\` | nenhuma pasta protegida |
| `IMPERIUM_CAD_PY` | pasta da biblioteca Python de referência (`cad_comum.py`, `dwg_*.py`, `acc_*.py`, `c3d_roda.py`, `pdf_confere.py`), usada só como gabarito nos testes | os casos com gabarito Python falham |

Cada classe que guarda a gravação (`ImperiumOda`, `ImperiumAccoreWin`, `ImperiumAcad`, `ImperiumPdfConfereGuarda`, `ImperiumTinUtil`) lê a variável por conta própria,
para cada módulo se carregar sozinho; `protegidas:` (na `ImperiumAccoreWin`, `pastasProtegidas:`) fixa outra lista, e `nil` volta à variável. Os testes fixam
`C:\exemplo\acervo` e `X:\` e devolvem `nil` no fim.

## Testes
Cada módulo tem `teste.st` (rodar numa cópia da imagem, como diz o `LEIA-ME.md` do módulo). Vários comparam com a biblioteca Python de referência
(`IMPERIUM_CAD_PY`) e com um `gabarito.py` por módulo, e usam dois desenhos de casa (`engenharia\casa_autocad\...\CASA_ARQ_R00.dwg`); nenhum dos três vem neste
repositório. Os placares acima foram medidos com eles.

## Para a integração
- `engenharia\cad\com\Imperium-Com-Extensao.st` estende o `ImperiumCom`; outra extensão do mesmo `ImperiumCom` não deve ser carregada junto.
- `ImperiumAccPlota ligaAoDesenho` faz o `desenho` plotar pelo `plota`; recarregar o `desenho` desfaz.
- Os `carrega.st` têm o caminho da raiz escrito por extenso.
