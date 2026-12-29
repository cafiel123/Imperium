# accore: accoreconsole sem janela e gerador de LISP

Converte `cad_comum.py` (parte do accoreconsole) e `acc_lote.py` para Smalltalk e gera as chamadas de `cav_base.lsp` (nesta pasta), que continua em LISP e só é carregada. Outro arquivo de base: `ImperiumLisp caminhoBase: '<caminho>'` (`nil` volta ao padrão).

Carregar: `ChangeSet fileIn: 'G:\Meu Drive\Imperium\engenharia\cad\accore\carrega.st' asFileEntry` (numa chamada; usar na seguinte). Precisa da imagem do Imperium (FFI, `Imperium-PonteProcesso`, `Imperium-Sistema`, `Imperium-Linguagem`). Categoria `Imperium-Cad`; nenhuma classe de outro pacote é estendida.

## API

```smalltalk
ImperiumAccore contaCamadas: 'C:\p\*.dwg'.
"ImperiumAccore consulta 2/2 ok, 3,3 s, 20 mensagens, 0 erros, original_intacto sim, FILEDIA 1/1"
| l | l := ImperiumLisp new camada: 'EIXO Ø' cor: 1; pl: 'EIXO Ø' pontos: {0@0. 5@0. 5@3} fechada: true;
	texto: 'EIXO Ø' em: 1@1 altura: 0.2 texto: 'Área ≥ 15 m²'; cota: 'EIXO Ø' de: 0@0 ate: 5@0 linha: 2@ -1; yourself.
(ImperiumAccore em: 'C:\p\casa_antigo.dwg') lisp: l; sufixo: ' - R01'; saida: 'C:\p\saida'; roda.
"ImperiumAccore gravação 1/1 ok, 2,5 s, 0 mensagens, 0 erros, original_intacto sim, FILEDIA 1/1"
((ImperiumAccore em: 'C:\p\a.dwg') consulta; lisp: (ImperiumLisp new var: 'INSUNITS'); roda) primeiro variaveis.   "'INSUNITS'->'6'"
```
Atenção: cascata que termina em mensagem comum devolve o próprio objeto; `yourself` no fim é só garantia.

**ImperiumAccore** (`em:` aceita caminho, curinga ou lista)
- conteúdo, na ordem dada: `lisp:` (ImperiumLisp ou caminho de `.lsp`), `expr:` (LISP em texto), `scr:` (caminho); `semBase` não carrega a `cav_base.lsp`;
- opções: `consulta` (não salva), `saida:` (padrão `%LOCALAPPDATA%\imperium_trabalho\imperium_cad\accore\lote`), `sufixo:` (padrão ` - CAV`), `formato:` (`2018` a `2000` ou `DXF`), `c3d` ou `produto:`, `tempo:` (600 s por arquivo), `substituir`, `guardaLog`, `permitirAcervo` (libera gravar numa pasta protegida);
- `roda` → `ImperiumAccoreRelato`: `ok itens primeiro mensagens erros tabela camadas originalIntacto filedia gravaJson:` (`camadas` e `tabela` são `ImperiumTabela`);
- `ImperiumAccoreItem` (um por arquivo): `ok pulado motivo arquivo saida mensagens erros camadas variaveis log arquivoLog segundos originalIntacto rodada`.

**Baixo nível (fase 2, plotagem)**
```smalltalk
| pasta copia r | pasta := ImperiumAccore novaPasta.
copia := ImperiumAccoreWin copia: original para: pasta , '\entrada.dwg'.
r := ImperiumAccore rodaCopia: copia linhas: ImperiumAccore cabecalho , #('(command "_.ZOOM" "_E")') , ImperiumAccore rodape tempo: 300 produto: nil.
ImperiumAccore apagaPasta: pasta.
```
`r` é `ImperiumAccoreRodada`: `terminou motivo codigo segundos tempoEsgotado mensagens erros log linhasDoLog pid`. A pasta corrente do console é a da cópia (as `.ctb` vão ali). Inclua `ImperiumLisp base` depois do cabeçalho se for usar funções `cav-`. Arquivo pronto sai dali com `ImperiumAccoreWin move:para:substituindo:`.

**ImperiumLisp** (uma mensagem por função; ponto = `x@y` ou `#(x y z)`)

| Mensagem | Função |
|---|---|
| `camada:cor:`, `camada:cor:tipo:espessura:`, `corrente:`, `moveCamada:para:` | cav-camada, cav-corrente, cav-move-camada |
| `pl:pontos:fechada:`, `linha:de:ate:`, `circulo:centro:raio:` | cav-pl, cav-linha, cav-circulo |
| `texto:em:altura:texto:` (+ `rotacao:estilo:`), `mtexto:em:altura:largura:texto:` | cav-texto, cav-mtexto |
| `cota:de:ate:linha:` (+ `estilo:`) | cav-cota |
| `bloco:camada:em:escala:rotacao:`, `hachura:padrao:escala:pontos:` | cav-bloco, cav-hachura |
| `trocaTexto:por:`, `apaga:`, `moveHandles:dx:dy:` (por handle) | cav-troca-texto, cav-apaga, cav-move-h |
| `georref:escala:tx:ty:`, `xrefSobrepor:em:escala:`, `insereDwg:em:` | cav-georref, cav-xref-sobrepor, cav-insere-dwg |
| `limpa`, `mono`, `contaCamadas`, `var:`, `msg:` | cav-limpa, cav-mono, cav-conta-camadas, cav-var, cav-msg |
| `model`, `layout:`, `cru:` (LISP à mão), `fonte`, `fonteCompleta`, `gravaEm:` (`.lsp` único: base + chamadas) | apoio |

Valores soltos: `ImperiumLisp texto:`, `real:`, `caminho:`, `ponto:`, `tiraComentarios:`, `base`.

**ImperiumAccoreWin** (Windows pelo FFI): `sha256:`, `copia:para:`, `move:para:substituindo:`, `real:`, `protegido:`, `confereSaida:entradas:permitir:`, `filedia`, `restauraFiledia`; `pastasProtegidas` (variável `IMPERIUM_PROTEGIDOS`, caminhos separados por `;`) e `pastasProtegidas:` (lista fixa; `nil` volta à variável).

## Diferenças em relação ao Python
- O desenho começa com `TILEMODE 1` (Model), qualquer que seja a aba salva; para a folha, `layout: 'ARQ-01'` antes.
- `substituir` troca a saída só depois de a nova ficar pronta (o Python apaga antes de rodar).
- Handle inexistente em `apaga:` vira `ERRO handle …`; `moveHandles:` e `moveCamada:` informam a quantidade. Mensagem que começa com `ERRO` aparece na linha do relato, mas não torna o arquivo FALHA.
- `=nil` no fim de uma linha `VAR` é mantido (o Python corta).
- Log em arquivo (`<saida>\_logs`) só dos que falham, ou de todos com `guardaLog`. O JSON só sai por `gravaJson:`.
- Texto com mais de 200 caracteres é partido em `strcat`; parêntese ou aspas sem par em `cru:` e `expr:` é recusado antes de rodar.
- Contagens do AUDIT com zero erro não entram em `erros`.

## Teste
`teste.st` numa cópia própria da imagem (`imperium.sh -bruto -max 0 -t 900 -f teste.st`): **OK 44 / FALHA 0** (do zero em cópia nova da imagem, cerca de 1 min). O gabarito é um `gabarito.py` (chama `cad_comum.py` e lê com ezdxf) e o `acc_lote.py`, da biblioteca Python de referência (`IMPERIUM_CAD_PY`), que não vêm neste repositório. As pastas protegidas do teste são `C:\exemplo\acervo` e `X:\`, fixadas por `ImperiumAccoreWin pastasProtegidas:`. A cópia gravada pelo Smalltalk e a gravada pelo `acc_lote.py` com o mesmo LISP saem iguais, entidade por entidade; o `.lsp` único do `gravaEm:` dá a mesma cópia.

Conferido fora do `teste.st`: formatos 2013, 2007, 2004 e 2000 (assinatura do DWG gravado) e o limite do `MTEXT` longo. Não testado: `permitirAcervo` liberado, `caminhoBase:` com outro arquivo e lista com mais de 2 desenhos.

## Tempo (consulta nos dois CASA_ARQ_R00.dwg)
| Medida | Smalltalk | `acc_lote.py` |
|---|---|---|
| mediana de 8 rodadas alternadas | 2,9 s | 3,2 s |
| menor e maior | 2,7 a 3,2 s | 2,9 a 7,5 s |
| dentro do teste | 3,6 s | 4,2 s |

O tempo é quase todo do accoreconsole: na prática, empate. Gravar uma cópia leva de 2 a 4 s. Com o PC sem memória livre, uma rodada chegou a passar de 15 s nos dois.

## Limites e o que ficou de fora
- Um arquivo por vez, como no Python.
- `MTEXT` já existente com mais de 250 caracteres: a `cav-troca-texto` troca só o último trecho (limite da base).
- Erro de LISP no meio não interrompe o script: o arquivo é salvo e o erro aparece na contagem; conferir `erros`.
- Script que sai antes da hora ou deixa pergunta aberta (por exemplo `_.QUIT` no meio) prende o console até o `tempo:`; use limite curto em LISP não testado. Avaliação cortada pelo limite do `/eval` também encerra o console, apaga a pasta de trabalho e devolve o FILEDIA.
- Entradas de mesmo nome em pastas diferentes geram a mesma saída: a segunda é pulada (com `substituir`, troca a primeira). Rode com `sufixo:` ou `saida:` diferentes.
- Plotagem (`acc_plota.py`) é do módulo L; ODA e leitura de DXF, do módulo A.
- `C3D` foi testado só em DWG comum, sem objeto do Civil 3D.

## Ilhas
`accoreconsole.exe` (programa comandado) e `cav_base.lsp` (roda dentro do AutoCAD). Python: só no teste, como gabarito.

## Medidas (mediana de 5)
Contagem por camada de 2 DWG: 2,00 s × 2,11 s; cópia com camada, polilinha e texto: 1,23 s × 1,13 s. Empate: o tempo é do accoreconsole.
