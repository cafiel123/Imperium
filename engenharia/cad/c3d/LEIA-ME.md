# Civil 3D aberto pelo Dynamo (`ImperiumC3d…`), módulo F, 26/12/2026

Conversão do `c3d_roda.py` da biblioteca Python de referência: pega um script Python com a API .NET do Civil 3D, monta o `.dyn`
do Dynamo, dispara `AeccRunDynamoScript` no Civil 3D **que já está aberto**, espera o `@@FIM` e lê o log. Quem abre o programa é só a
`ImperiumC3dSessao` (27/12/2026), em instância própria: ver "Tudo num comando só".

> **Provado num Civil 3D 2025 de verdade em 26/12/2026** (`teste_civil3d.st`, 15 verificações, FALHA 0): os quatro scripts rodaram num
> desenho novo do modelo métrico e deram os números da conta exata, iguais aos do `c3d_roda.py`. Não provado: desenho real de projeto,
> superfície a partir de curvas (`handles`) e estilo, e o Civil 3D aberto à mão na tela. Gravar sempre numa cópia do desenho.

## Tudo num comando só (27/12/2026)

```bash
bash "/g/Meu Drive/Imperium/engenharia/cad/c3d/civil3d.sh" roteiro.st        # modelo de roteiro: exemplo.st
```
Espera a RAM, abre uma cópia da imagem (o servidor oficial não fica preso), roda o roteiro, fecha tudo e só então responde. O roteiro é uma expressão:
```smalltalk
ImperiumC3d abrindo: 'C:\x\base.dwg' salvando: 'C:\x\saida\plato.dwg' fazendo: [:s |
	s lote: {'superficie_pontos' -> {'nome'->'TN'. 'csv'->'C:/x/tn.csv'}. 'volume' -> {'base'->'TN'. 'comparacao'->'PROJETO'}}.
	s plota: 'TER-01' em: 'C:\x\saida\plato.pdf']
"Civil 3D ok em 66,6 s (abrir 32,1, lote 20,5, …, plotar 0,8, gravar 0,6, fechar 7,8); fechado; nenhuma janela
 @@SUP …   @@VOLUME …   C:\x\saida\plato.dwg   C:\x\saida\plato.pdf"
"no erro: ERRO no Civil 3D: lote: ERRO superfície não encontrada: … | nada gravado | …"
```

| Mensagem | O que faz |
|---|---|
| `ImperiumC3d abrindo:salvando:fazendo:`, `…limite: s fazendo:` | trabalha numa cópia da origem; limite total de 270 s |
| `ImperiumC3d novo: dwg fazendo:` | desenho novo, do modelo métrico do Civil 3D |
| `s lote: {script -> argumentos. …}` | vários scripts (do catálogo ou `C:\x\meu.py`) **numa execução só do Dynamo**; cada um com a sua transação; para no primeiro erro |
| `s superficiePontos:`, `volume:`, `perfil:`, `info`, `script:com:`, `arquivo:com:` | um script por vez; respondem o `ImperiumC3dResultado` |
| `s plota:em:`, `s plotaTudoEm:` | PDF da folha pelo próprio Civil 3D, sem visualizador |
| `s desenho` | o `ImperiumAcadDesenho` do arquivo (camadas, `lisp:`, `var:`, `model`): módulo `com` |
| resposta: `ok motivo valor marcas marcas: 'VOLUME' etapas arquivos janelas` | |

- **Nenhuma janela pede clique**: o programa sobe sem desenho; `DWGCHECK`, `PROXYNOTICE`, `CMDDIA`, `ATTDIA`, `EXPERT`, `RECOVERYMODE`, `BACKGROUNDPLOT` e `ISAVEBAK`
  são guardadas, caladas e devolvidas; o DWG é aberto pelo COM. A janela "Open - Foreign DWG File" vinha do desenho passado na linha de comando.
  De reserva, o vigia cancela a janela parada há 3 s e a resposta diz qual foi; no tempo limite, ou com a RAM da máquina acima de 79 % em duas leituras, encerra o programa pelo pid.
- **Recusa antes de abrir**: AutoCAD ou Civil 3D já aberto, fila `com.lock` ocupada, RAM acima de 57 % por 60 s, saída que já existe ou numa pasta protegida (`IMPERIUM_PROTEGIDOS`, pela `ImperiumAcad`).
- **No erro**: fecha, devolve tudo e apaga só o que a sessão criou. O perfil do Civil 3D e o `CurVer` voltam valor por valor; se o PC cair no meio, a próxima sessão devolve.
- Chamar pelo servidor oficial funciona, mas o prende enquanto o Civil 3D trabalha, e a ferramenta MCP corta em 120 s: usar o `civil3d.sh`.

## Terraplenagem desenhada, sem código próprio (28/12/2026)

Projeto inteiro num roteiro só: **`exemplo_terraplenagem.st`** (trocar os dados do alto do arquivo). Cada nome abaixo serve no `s lote: {'nome' -> {...}}` (mais rápido) e
como mensagem da sessão. Ponto = `20@15`; lista = `{20@15. 60@15}` ou `'20,15;60,15'`; texto e folga sempre em mm da folha, pela `escala` da vista. Desenho em metros.

| Script / mensagem | O que faz | Argumentos (obrigatório em negrito) |
|---|---|---|
| `estilo` / `s estilo:` | curvas mestras e intermediárias; triângulos, borda e pontos ligados ou não; superfície sem exibição | **superficie** (várias, com vírgula), intermediaria 0.5, mestra 2.5 (sempre 5 vezes), cor_mestra '120,70,20', cor_intermediaria, espessura_mestra, camada_mestra, camada_intermediaria, curvas, triangulos, borda, pontos, oculta, camada, nome |
| `rotulos` / `s rotulos:` | cota sobre as curvas mestras: rótulo do Civil 3D ligado à superfície, no trecho mais reto e livre de linha e texto | **superficie**, mestra 2.5, escala 250, altura 2.5, casas 2, distancia 70 (mm), evita, camada, cor, modo ('texto' = solto) |
| `contorno` / `s contorno:` | platô ou lote: contorno, hachura, cota de cada lado, vértices, nome e área no lugar mais livre | **pontos**, **handle** ou **superficie** (um só); nome ('\\P' quebra linha), escala, camada, cor, hachura, escala_hachura, cor_hachura, cotas (fora, dentro, nao), afastamento 7, vertices 'V', area, em, curvas (superfície cujas mestras o texto evita), mestra |
| `perfil_desenho` / `s perfilDesenho:` | perfil longitudinal em linhas: grade de cotas, terreno, projeto, corte e aterro, faixas de estaca e cotas | **eixo** (2 pontos ou mais), **superficie**, projeto, em, passo 5, escala 500, exagero 10, cota_min, cota_max, intervalo 1, prefixo 'E', nome_terreno, nome_projeto, faixa_projeto, cor_… |
| `ordem` / `s ordem:` | o que fica por baixo e por cima; superfícies logo acima do fundo | fundo, topo (camadas, com vírgula), superficies |
| `preenche` / `s preenche:` | troca `@NOME@` nos textos do Model, das folhas e dos carimbos. No lote, CORTE, ATERRO, SALDO e AREA saem do volume e do contorno | NOME -> texto |
| `cotas` / `s cotas:` | cota da superfície em pontos, sem desenhar | **superficie**, **pontos** |

| Fora do Civil 3D | |
|---|---|
| `ImperiumC3d csv: pontos em: arq` | pontos `{x. y. z}` ou `{x@y. z}` no CSV que o `superficie_pontos` lê; responde o caminho |
| `ImperiumC3d vistaDoPerfil: args na: f centro: p` | viewport da folha (`ImperiumDesenho`) do tamanho do perfil que ainda vai ser desenhado; os mesmos argumentos do `perfil_desenho`, com `cota_min` e `cota_max`; responde a caixa na folha |
| `s csv: 'ESTACA' cabecalho: 'estaca;x;y;z' em: arq` | marcas em CSV: `ESTACA` (nome x y terreno projeto), `QUADRO` (nome valor), `LADO`, `VERTICE`, `PONTO` |

- **O travamento de `System.Enum.GetValues`**: parou o Civil 3D em duas sessões, em códigos diferentes (madrugada e noite de 27/12/2026). Nos dois logs a última linha
  é a anterior ao laço `for t in System.Enum.GetValues(clr.GetClrType(SurfaceDisplayStyleType))`, e essa linha é o que os dois códigos têm em comum; a referência em Python já registrava queda com `Enum.GetNames`
  em enum do Civil. Os 12 valores do enum são válidos (lidos nos metadados da `AeccDbMgd.dll`), então o problema é percorrer o enum por reflexão, não um componente. Não foi repetido em ensaio isolado.
  Os scripts daqui usam os nomes escritos, e o `teste.st` recusa `Enum.Get…`
- **Mestra = 5 vezes a intermediária**; outra razão é recusada. Com 0,25 e 1,00 o Civil 3D respondeu "1,00" na propriedade e desenhou as mestras a cada 1,25 (28/12/2026):
  a causa não foi isolada. A tentar na próxima abertura: gravar a intermediária primeiro e a mestra por último, conferindo pela cota das curvas do `ExtractMajorContours`.
- As marcas da sessão se acumulam: dois projetos na mesma sessão saem juntos no `s csv:`. Um projeto por sessão.
- PROJETO por pontos é a envoltória deles: contorno **côncavo** sai maior que o desenhado (a área do `contorno` é a do polígono, a do volume não). Dividir em partes convexas.
- O `confere` do `ImperiumDesenho` acusa "viewport vazia" na vista do perfil: ela só é preenchida no Civil 3D.
- Rótulos do Civil 3D seguem o `CANNOSCALE`: o script cria a escala `1:n (m)` e a põe também nas vistas das folhas que têm essa escala.
- Curva mestra sem lugar (curta demais, só no canto, ou correndo pela borda da superfície, onde a caixa do rótulo não cabe inteira no terreno) é dita na linha `@@ROTULOS`.

## Uso com o Civil 3D já aberto

Carregar: `Compiler evaluate: 'G:\Meu Drive\Imperium\engenharia\cad\c3d\carrega.st' asFileEntry fileContents` (precisa de Imperium-Sistema,
Imperium-Linguagem, Imperium-PonteProcesso e Imperium-Programas, já na imagem `Imperium`; carrega também `..\com\Imperium-Com-Extensao.st`, se faltar).

```smalltalk
ImperiumC3d estado.      "Civil 3D não está aberto: nenhum acad.exe em execução (este módulo não abre o programa; …)"
                    "aberto: Autodesk Civil 3D 2025 - [X.dwg] | documento ativo: X.dwg"
ImperiumC3d info.        "fechado: a mesma linha; aberto: info ok em 6 s, 5 marcas; log C:\…\log_….txt"
ImperiumC3d catalogo texto: 9.                                             "script, grava, obrigatorios, opcionais, faz"
ImperiumC3d volume: {'base' -> 'TN'. 'comparacao' -> 'PROJETO'} doc: 'X.dwg'.
      "@@VOLUME VOL TN x PROJETO | corte 5625.000 m3 | aterro 625.000 m3 | líquido -5000.000 m3"
ImperiumC3d superficiePontos: {'nome' -> 'TN 2026-11'. 'csv' -> 'C:/dados/pontos.csv'} doc: 'X.dwg'.
      "@@SUP TN 2026-11 | 66 pontos do CSV + 0 das curvas | pontos na TIN 66 | cota 100.000 a 104.000"
ImperiumC3d perfil: {'handle' -> '1A2B'. 'superficie' -> 'TN'. 'pv' -> '496000,8411800'} doc: 'X.dwg'.
      "@@ALI EIXO CAV | comprimento 80.000 | perfil cota 100.400 a 103.600, e uma linha @@COTA por passo"
((ImperiumC3d script: 'volume') argumento: 'base' valor: 'TN') monta.      "ERRO: ImperiumC3dErro: volume: falta o argumento comparacao"
(ImperiumC3d script: 'info') monta.                                        "só grava o .dyn e responde o caminho; sem Civil 3D"
(ImperiumC3d arquivo: 'C:\x\meu.py') doc: 'X.dwg'; tempo: 60; roda.        "script seu, que define principal(tr)"
```

`roda` sempre responde um `ImperiumC3dResultado`, também na recusa: `ok motivo terminou marcas marcas: 'SUP' tabela erros texto log dyn segundos`;
`rele` lê o log de novo quando o script passa do tempo de espera.

| Classe | Papel |
|---|---|
| `ImperiumC3d` | entrada e catálogo (`fichas`, `catalogo`, `script:`, `arquivo:`, `pasta:`) |
| `ImperiumC3dTarefa` | argumentos, código (`codigoComLog:`), `monta`, `roda` |
| `ImperiumC3dGrafo` | o `.dyn` (JSON do Dynamo, nó CPython3) |
| `ImperiumC3dInstancia` | liga-se ao Civil 3D aberto (`GetActiveObject`), confere o título, envia comando, devolve FILEDIA |
| `ImperiumC3dResultado`, `ImperiumC3dErro` | leitura do log; recusa em uma linha |
| `Imperium-C3d-Desenho.st` | mensagens de terraplenagem em `ImperiumC3d` e `ImperiumC3dSessao`; os scripts são `estilo.py`, `rotulos.py`, `contorno.py`, `perfil_desenho.py`, `ordem.py`, `preenche.py`, `cotas.py`, mais o `comum.py`, que entra sozinho nos que têm a linha `# usa comum.py` |
| `ImperiumC3dSessao`, `ImperiumC3dLote` | o comando único; vários scripts numa execução do Dynamo (`Imperium-C3d-Sessao.st`) |
| `ImperiumC3dAcad`, `ImperiumC3dInstanciaDaSessao` | ligações da sessão com o módulo `com` e com as tarefas |

Nenhuma extensão própria em classe de outro pacote. A ligação com o programa aberto usa `ImperiumCom ativo:dono:`, do módulo `com`: o servidor do
Imperium vive numa área de trabalho invisível e, sozinho, não veria o Civil 3D aberto à mão na área comum. Montar a imagem com o
`com` e o `c3d` usa a mesma extensão, uma vez só.

## Teste

Três baterias, numa cópia própria da imagem:

| Arquivo | Abre | Placar |
|---|---|---|
| `teste.st` (`-t 200`) | nada | **OK 37 / FALHA 0** (28/12/2026; 5 da sessão e 9 da terraplenagem, com o programa fingido) |
| `teste_word.st` (`-t 110`) | um Word próprio e invisível | **OK 5 / FALHA 0** (26/12/2026) |
| `teste_civil3d.st` (pelo `roda_civil3d.sh`) | um Civil 3D próprio e invisível | **OK 16 / FALHA 2** (28/12/2026, 2h33, de 18; as 2 estão corrigidas no teste ou no script, **sem nova rodada**; ver abaixo). Em 27/12: OK 17 / FALHA 0 |

- **Montagem** (`teste.st`): o `main()` original do `c3d_roda.py` (biblioteca de referência, `IMPERIUM_CAD_PY`) roda com um Civil 3D fingido (`teste_gabarito.py`, que não vem neste repositório) e o `.dyn` dele é comparado
  campo a campo, com a ordem das chaves, ao do Smalltalk, para os quatro scripts (argumentos com aspas, acento, `≥`, barra e emoji).
  Só mudam os GUIDs e o nome do log. Prelúdio, poslúdio e comandos do `SendCommand` iguais. Também as recusas, o tempo esgotado e o FILEDIA.
- **As 2 falhas de 28/12/2026**: (a) a verificação nova de terraplenagem usava curvas de 0,5 e 1 m, razão que o Civil 3D não desenha certo (acima), e a passagem de aterro para corte
  caía num vértice, e o `perfil_desenho` juntava as duas áreas (corrigido, com teste no programa fingido); (b) o registro devolvido tinha os mesmos valores em outra ordem (uma linha, `WSCURRENT`): o teste agora compara sem a ordem.
- **Terraplenagem** (`teste.st`): os scripts rodam num Civil 3D fingido em Python (`teste_desenho.py`, com scipy), num plano inclinado de conta exata.
- **Ligação** (`teste_word.st`): acha um programa aberto na área invisível da imagem e outro aberto na área comum do Windows.
- **Civil 3D de verdade** (`teste_civil3d.st`): TN inclinado (cota 100 a 104) e PROJETO plano (101) em 100 x 50 m, 66 pontos cada.
  Volume 5.625 m³ de corte e 625 m³ de aterro; perfil de 80 m com cotas 100,4 a 103,6: exatamente a conta à mão. `info`, `superficie_pontos`,
  `volume` e `perfil` dão as mesmas linhas pelo `c3d_roda.py`. Precisa do módulo `com` carregado e da RAM livre: o Civil 3D vai de
  38 % para 58 a 61 % da máquina (até 3,5 GB) em 13 execuções. Fechado, a RAM volta.
- **Provado com o Civil 3D aberto em 27/12/2026**: os quatro scripts, o lote, a sessão inteira (abrir, rodar, plotar, gravar, fechar), as variáveis e o
  registro devolvidos valor por valor. **Não provado**: desenho real de projeto (proxy, xref), superfície por curvas (`handles`), `novo:fazendo:` com esse
  nome, rótulo do Civil 3D em desenho que já tinha superfície e outra razão de curvas. O erro de roteiro e o corte por RAM (79 %) aconteceram com o programa de verdade em 28/12/2026: fechou, devolveu os ajustes e não deixou arquivo.
- **Para rodar** (cerca de 2,5 min, abre e fecha sozinho, espera a RAM e a CPU): `bash "/g/Meu Drive/Imperium/engenharia/cad/c3d/roda_civil3d.sh"`.
- Se o PC cair no meio de uma sessão, `%LOCALAPPDATA%\imperium_trabalho\imperium_cad\c3d\ajustes_a_devolver.txt` diz o que devolver, e a próxima sessão devolve sozinha.

## Tempo

| Tarefa (mediana de 5) | Python | Smalltalk |
|---|---|---|
| pedido com o Civil 3D fechado (recusa) | 2,92 s | 0,09 s |

Medido em 27/12/2026 com outros trabalhos na máquina. Os dois caminhos com o Civil 3D aberto ainda não foram cronometrados lado a lado; na bateria
de 26/12, pelo Smalltalk: `superficie_pontos` 6 s, `volume` 5 s, `perfil` 6 s (o tempo é do Dynamo).

Platô de terraplenagem completo (1.271 pontos, folha A2), 27/12/2026, uma rodada de cada, sem a espera da RAM:

| Caminho | Tempo | Chamadas ao Imperium |
|---|---|---|
| sete chamadas em sequência | 91 s | 7 |
| `civil3d.sh` | cerca de 71 s; a sessão, 67 s | 1 |

O Dynamo é quase todo o tempo dos scripts: na primeira execução foram 20,5 s, dos quais 0,3 s dos quatro scripts; nas seguintes, 4 a 5 s cada. Por isso o `lote:`.

## Diferenças em relação ao Python

- Espera padrão de 100 s (era 300 s), porque uma chamada ao Imperium tem limite de 120 s. Para mais: `tempo: 300` com `imperium.sh -t 330`.
- `.dyn` e log em `%LOCALAPPDATA%\imperium_trabalho\imperium_cad\c3d`; outra pasta (`pasta:`) só dentro de `%LOCALAPPDATA%`, sem opção para outra pasta.
- **`perfil.py` corrigido**: o original para em `TypeError: unindexable object`, porque a coleção de estilos do Civil 3D não aceita `[0]` no
  PythonNet. A cópia daqui pega o primeiro estilo pelo laço (`primeiro(...)`); é a única diferença. O original da biblioteca de referência segue com o defeito.
- Argumento que falta, ou desconhecido, num script do catálogo é recusado antes de disparar (o Python só descobria lá dentro).
- Sem `acad.exe` no ar, responde sem usar o COM.

## Limites

- A 1ª execução numa sessão do Civil 3D leva 16 a 19 s (o Dynamo sobe); as seguintes, 5 a 8 s.
- Cada execução deixa cerca de 100 MB a mais ocupados no Civil 3D: em trabalho longo, fechar e reabrir.
- `exagero` consta no cabeçalho do `perfil.py`, mas o código não o usa: o exagero vertical se confere por imagem.
- Com mais de um AutoCAD aberto, o Windows entrega o primeiro registrado; se for o AutoCAD puro, a resposta diz o título dele.
- O COM é síncrono: se o Civil 3D prender o `SendCommand`, a imagem para junto. Usar uma cópia própria em outra porta.
- Se o Civil 3D cair no meio, o log mostra até onde foi, e FILEDIA volta a 1 pelo registro.

## Ilhas

`info.py`, `perfil.py`, `superficie_pontos.py` e `volume.py` rodam **dentro** do Civil 3D (é a linguagem do nó do Dynamo). Nenhum
Python é chamado de fora pelo módulo; `teste_gabarito.py` é só do teste.
