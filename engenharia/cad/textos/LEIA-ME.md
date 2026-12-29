# Textos, atributos e cotas de DWG/DXF (módulo I)

Lista e procura texto em um ou vários desenhos, lê quadro desenhado e acha cota digitada por cima, sem abrir o AutoCAD: converte `dwg_textos.py` para Smalltalk. Só lê o desenho. Situação em 26/12/2026: `teste.st` com **OK 64 / FALHA 0**.

Carregar: `ChangeSet fileIn: 'G:\Meu Drive\Imperium\engenharia\cad\textos\carrega.st' asFileEntry` (numa chamada; usar na seguinte). Carrega antes o módulo `dxf`. Classes `ImperiumDwgTextos` e `ImperiumDwgTextosPadrao`, categoria `Imperium-Cad`; nenhuma extensão de classe de outro pacote.

## API (respostas reais)

```smalltalk
ImperiumDwgTextos em: 'C:\x\casa_t1.dwg'
"ImperiumDwgTextos 533 itens em 1 arquivo(s): TEXT 358, DIMENSION 175"
(ImperiumDwgTextos em: 'C:\x\casa_t1.dwg' busca: '^J[0-9]+$') itens texto: 2
"15 linhas x 13 colunas / casa_t1.dwg Model 0.20mm TEXT 7E 1.61 1.14 0.12 0 J1 / … / ... mais 13 linhas"
(ImperiumDwgTextos em: 'C:\x\*.dwg' busca: 'garagem|varanda|planta') resumo
"casa_t1.dwg   ARQ-01   0.40mm   TEXT   (192.16, 53.00)  PLANTA BAIXA …   20 itens em 2 arquivo(s)"
((ImperiumDwgTextos em: 'C:\x\casa_t1.dwg') espaco: 'ARQ-02'; janela: '400,300,594,410') resumoDoQuadro: 1.5
"QUADRO GERAL DO TERRENO / ITEM | VALOR / Área do terreno | 300,00 m² / Área construída | 99,00 m² … 18 linhas de tabela"
```

`em:` aceita caminho, lista ou curinga (`*` e `?` no nome); `doDesenho: umImpDxf` usa um desenho já aberto.

**Opções** (cada uma devolve o próprio objeto e refaz a leitura):

| Mensagem | Efeito |
|---|---|
| `busca: 'CX ?110\|CAIXA'` | expressão regular, sem diferenciar maiúsculas nem acento; `nil` tira |
| `soCotas` | só cotas |
| `espaco: 'Model'` | ou o nome da prancha; padrão `'*'` = todos |
| `camadas: '^0\.[12]'` | expressão regular no nome da camada |
| `janela: '0,0,12,12'` | ou `{x1. y1. x2. y2}` |
| `comBlocos` | entra um nível nos blocos inseridos, com a posição no desenho |

**Resultado**:

| Mensagem | Resposta |
|---|---|
| `t itens` | `ImperiumTabela`: arquivo, espaco, camada, tipo, handle, bloco, x, y, altura, rotacao, texto, medida, sobrescrita |
| `t size`, `t textos first: 3` | `533`, `#('J1' 'J1' 'J2')` |
| `t sobrescritas texto: 2` | cotas com o texto digitado: `DIMENSION C7 … cota digitada 123.46 verdadeiro` |
| `t quadro: 0.15` | `Tabela 4 x 8`: quadro desenhado, textos de mesmo y numa linha (tolerância na unidade do desenho): `ITEM DESCRIÇÃO UN QTD` / `1.1 Tubo Ø110 PVC m 12,50` |
| `t resumo`, `t resumo: 2`, `t resumoDoQuadro: 0.15` | a tela do script (60 itens; 80 linhas de quadro) |
| `t falhas` | arquivos da lista que não abriram (com um arquivo só, o erro sai na hora) |
| `t gravaEm: pasta`, `t gravaEm:quadro:substituindo:` | `<nome>_textos.csv`, `.json` e `_tabela.csv` (`varios_…`, `…_busca_…` como no Python). Recusa o acervo e arquivo que já existe |

A cascata que termina em opção devolve o objeto; `((ImperiumDwgTextos em: a) soCotas; sobrescritas)` devolve a tabela.

`(ImperiumDwgTextosPadrao de: 'CX ?110|CAIXA') casaEm: 'caixa 12'` → `true`. Aceita `. [ ] [^ ] \d \w \s \b \D \W \S \B ^ $ | ( ) (?: ) (?= ) (?! ) (?i) * + ? {m,n}` e as formas curtas (`*?`). Não tem retrovisor `(?<= )`, grupo nomeado nem `\1`: erro de uma linha. A imagem do Cuis não traz expressão regular, por isso foi escrita aqui; serve a outros módulos (o `compara` usa).

## Teste

`imperium.sh -t 900 -max 0 -bruto -f teste.st`, numa cópia da imagem com o `carrega.st` rodado. São 15 casos (arquivo + opções) comparados item a item, campo a campo, com o `textos.json`, a tela e os CSV do `dwg_textos.py`: as duas casas, dois DWG reais de projeto, opcionais (cópias), os sintéticos do módulo `dxf` e o `quadro.dxf` do `gera_teste.py` (quadro desenhado, chamada com texto, cota de arco, blocos com atributo). A expressão regular é conferida contra o `re` do Python em 1.178 pares padrão × texto. O gabarito roda sozinho quando falta o `.txt` em `<pasta de trabalho>\I\teste\py`.

### Diferenças em relação ao Python (explicadas; saem como `(informativo)`)

| Caso | Aqui | Python |
|---|---|---|
| Texto espelhado (extrusão -Z; atributo de bloco espelhado) | x e ângulo no desenho | x com o sinal trocado, ângulo sem o espelho |
| MTEXT girado pelo vetor de direção | o ângulo real | 0 |
| `\U+2265` no texto | `≥` | às vezes fica o código |
| `\d`, `\s`, `\w` na busca | funcionam | o padrão vai para maiúsculas e `\d` vira `\D` (não acha) |
| Bloco inserido em matriz, com `comBlocos` | os textos de todas as cópias | só da primeira |
| Ordem dos espaços | Model primeiro, depois as abas | a do dicionário do arquivo |

## Tempo (mediana de 5, DXF já no cache do ODA nos dois)

| Tarefa | Imperium | Python |
|---|---|---|
| Buscar em dois DWG | 0,071 s | 1,606 s |
| Quadro desenhado de uma prancha | 0,027 s | 1,302 s |
| Cotas digitadas por cima, DWG real de 1,5 MB | 0,223 s | 4,439 s |

## O que ficou de fora
- Curinga com `[ ]` no nome do arquivo (o Python aceita).
- MULTILEADER: um só exemplo, sintético; chamada com texto em bloco ou com o texto partido não foi provada. LARGE_RADIAL_DIMENSION: escrita, sem prova.
- Cota de arco: sai sem medida (o Python também).
- Padrão com repetição dentro de repetição sobre texto longo pode ficar lento (volta atrás, como no `re`).

Ilhas: nenhuma. Python só no teste, como gabarito.
