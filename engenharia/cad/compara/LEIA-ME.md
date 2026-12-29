# Antes × depois entre duas revisões de DWG/DXF (módulo K)

Prova que uma edição tocou só o pedido e que nada sumiu nem duplicou: converte `dwg_compara.py` para Smalltalk. Só lê os desenhos. Situação em 26/12/2026: `teste.st` com **OK 51 / FALHA 0**.

Carregar: `ChangeSet fileIn: 'G:\Meu Drive\Imperium\engenharia\cad\compara\carrega.st' asFileEntry` (numa chamada; usar na seguinte). Carrega antes o módulo `dxf` e a expressão regular do módulo `textos` (`Imperium-Dwg-Textos-Padrao.st`). Uma classe, `ImperiumDwgCompara`, categoria `Imperium-Cad`; nenhuma extensão de classe de outro pacote.

## API (respostas reais: a casa e uma cópia editada de propósito)

```smalltalk
| c | c := ImperiumDwgCompara antes: 'C:\x\casa_t1.dwg' depois: 'C:\x\casa_t1_ed.dxf'.     "caminhos ou ImperiumDxf já abertos"
"ImperiumDwgCompara casa_t1 x casa_t1_ed: igual 965 | mudou 26 | entrou 14 | saiu 15 | duplicatas novas 7 | redesenhadas 7"
```

| Mensagem | Resposta |
|---|---|
| `c igual`, `mudou`, `entrou`, `saiu`, `duplicatasNovas`, `redesenhadas` | `965`, `26`, `14`, `15`, `7`, `7` |
| `c semDiferenca` | `false` (`true` = nada mudou, entrou, saiu nem duplicou) |
| `(c diferencas: 'mudou') texto: 3` | `mudou Model AD 0.10mm ARC 4.15 2.1 geometria/texto` / `mudou Model B1 0.10mm ARC 5.0 3.05 cor 256 -> 3` / … / `... mais 23 linhas`; também `'entrou'`, `'saiu'`, `'duplicata nova'` |
| `c diferencas` | `Tabela 62 x 8`: situacao, espaco, handle, camada, tipo, x, y, o_que_mudou |
| `c par: '65'` | `{LINE 65 [0.10mm] (3,550; 7,470) . LINE 65 [0.10mm] (4,050; 7,470)}`: a entidade antes e depois (`nil` onde não existe) |
| `c porCamadaTipo texto: 2` | `0.10mm ARC 2 2 2 2` (igual, mudou, entrou, saiu) |
| `c resumo` | a tela do script: totais e até 40 grupos de camada e tipo com diferença |
| `c gravaEm: 'C:\saida'` | `<antes>__X__<depois>.csv` e `.json` (`nil` = pasta de trabalho). Recusa o acervo e arquivo que já existe; `gravaEm:substituindo: true` regrava |

**Opções** (cada uma devolve o próprio objeto e refaz a comparação): `espaco: 'Model'` (ou a prancha; padrão `'*'` = todos), `camadas: '^0\.[12]'` (expressão regular), `tol: 0.1` (arredondamento das coordenadas; padrão 0.001).

Como compara: por handle (mesma linhagem de arquivo: cópia editada) e por assinatura (tipo, camada, cor, geometria arredondada e texto), que acha o que foi apagado e redesenhado igual e a cópia nova no mesmo lugar. Desenhos de linhagens diferentes têm handles diferentes: ali quase tudo "entra" e "sai", e o que vale é `redesenhadas`.

## Teste

`imperium.sh -t 900 -max 0 -bruto -f teste.st`, numa cópia da imagem com o `carrega.st` rodado. Sete casos (par + opções) contra o `dwg_compara.py`: totais, grupos, tela e cada linha do CSV (handle, posição, o que mudou). São as duas casas entre si, três revisões editadas pelo `gera_teste.py` (casa, DWG real de contenção com 16.635 entidades e sintético) e desenhos contra eles mesmos. As três revisões editadas são conferidas também contra a lista do que o script mexeu, sem o Python no meio. O gabarito roda sozinho quando falta o `.txt` em `<pasta de trabalho>\K\teste\py`.

### Diferenças em relação ao Python (explicadas)
- `-0` e `0` são iguais aqui; no Python a troca de sinal do zero conta como mudança. Não apareceu nos nove casos.
- Tipos sem regra própria (SPLINE, ELLIPSE, SOLID, chamada…): além da caixa, entram a altura Z dos pontos e o texto. É mais rigoroso; não mudou nenhum total nos casos.
- Centro (x, y) de MTEXT sem largura e de INSERT de escala desigual com texto dentro: sai de outra caixa (ver `dxf\LEIA-ME.md`). Duas linhas no sintético, com a mesma situação.
- As linhas do CSV saem em ordem fixa (situação, camada, tipo, espaço, handle); no Python o desempate varia.
- `por_camada_tipo` do json traz sempre os quatro totais, mesmo zero.

## Limites (os mesmos do Python)
- Deslocamento abaixo da tolerância ainda aparece quando a coordenada está na borda do arredondamento (2 casos em 16.635 no teste, nas duas ferramentas).
- Viewport e hachura podem acusar mudança só pela representação; a prancha ativa troca o nome do bloco de layout. Bloco anônimo (`*U95` → `*U93` depois do PURGE) é tratado como igual.
- Largura de polilinha, tipo de linha e espessura não entram na comparação. Conteúdo de definição de bloco também não: bloco redefinido com o mesmo nome aparece como igual.
- Proxy do Civil 3D e outro objeto sem caixa: só o handle, a camada e a cor são comparados.

## Tempo (mediana de 5, DXF já no cache do ODA nos dois)

| Tarefa | Imperium | Python |
|---|---|---|
| Casa × casa editada, tela completa | 0,062 s | 1,519 s |
| DWG real de 0,8 MB × editado, só o placar | 1,121 s | 4,881 s |
| Uma prancha, tolerância 1 | 0,049 s | 1,333 s |

## O que ficou de fora
Nada do script. Não provado: par gravado pelo accoreconsole ou pelo Civil 3D (as revisões do teste foram gravadas pelo ezdxf), bloco anônimo renumerado e chamada (MULTILEADER).

Ilhas: nenhuma. Python só no teste, como gabarito.
