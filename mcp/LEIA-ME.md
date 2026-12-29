# Servidor MCP `imperium`

A ferramenta por onde a IA fala com o Imperium: um servidor MCP (Model Context Protocol) por entrada e saída padrão, escrito em Smalltalk,
sem Python. O cliente MCP (por exemplo, o Claude Code) lança a própria VM do Cuis com a imagem `ImperiumMcp`, que repassa o Smalltalk ao
servidor de avaliação da imagem `Imperium` (`servidor\Imperium-Servidor.st`, HTTP em 127.0.0.1:47300) e devolve a resposta já cortada.

## Ferramentas
- `imperium(codigo, max=2000)`: avalia e devolve o `printString` cortado (`max` 0 = sem corte). Sem servidor no ar, sobe a imagem pelo
  `servidor\abre_imperium.ps1` (sem janela) e repete. Erro volta em uma linha (`ERRO: Classe: descrição (em quadro)`,
  `ERRO DE SINTAXE: … | trecho <<aqui>>`, `TEMPO ESGOTADO: …`). Estado entre chamadas: `Smalltalk at: #X put: …` (cada chamada compila um DoIt próprio).
- `imperium_ajuda(assunto="")`: vazio = uma frase por família; `'planilha'` = **cartão** da família (receitas prontas, até 2.500 caracteres);
  `'classes planilha'` = classes dela; `'Classe'` = comentário e mensagens públicas por categoria (sem `private`); `'Classe>>seletor'` ou
  `'Classe class>>seletor'` = fonte; `'estado'` = no ar ou não, pid, RAM do processo, há quanto tempo, heap e regra de ociosidade (não sobe o
  servidor); outra palavra = busca em classes e seletores.
  - **Cartões**: fonte em `cartoes\_familias.txt` (lista, apelidos, frase) e `cartoes\<nome>.txt`; formato em `cartoes\LEIA-ME.md`. O `carrega.st`
    os guarda na imagem e a consulta não lê o disco. Cartão mudado vale na próxima montagem, ou com
    `ImperiumAjuda carregaCartoes: 'G:\Meu Drive\Imperium\mcp\cartoes'` numa cópia da imagem. Teste: `testa_cartoes.sh [nomes]`, numa cópia.
  - **Referência das funções**: `'api cad'` = mensagens públicas da família, com os nomes dos argumentos e a primeira linha do comentário, as
    citadas no cartão primeiro; `'api cad cota'` = só as que casam com a palavra; `'api ImperiumDesenho'` = de uma classe; `'api revit csharp'`
    (também com palavra) = bibliotecas em C#. Número no fim = página, de até 2.950 caracteres (o MCP corta em 3.000).
    A do Smalltalk sai da imagem; a do C# sai de `cartoes\api\api_<família>_<biblioteca>.txt`, gerados pelo `gera_api_csharp.st`
    (rodar antes de remontar sempre que um `.csx` mudar; o RevitBridge entra se a variável `IMPERIUM_SCRIPTS` apontar para a pasta que tem `revit_bridge`).
  - **Busca**: separa as palavras, ignora acento e caixa, olha nome e comentário de classe e de mensagem, casa por pedaço inteiro de nome e usa os
    sinônimos do método `sinonimos`; até 1.200 caracteres. O índice é posto na imagem pelo `carrega_indice.st`, última linha do
    `montagem\pacotes.txt`; depois só relê a classe que mudou.

Não há uma terceira ferramenta de estado: custaria cerca de 200 caracteres a mais em toda conversa (nome, descrição e esquema) para algo que se
pede raramente; como assunto do `imperium_ajuda` custa 34 caracteres da descrição.

## Arquivos
| Arquivo | O quê |
|---|---|
| `Imperium-Mcp.st` | `ImperiumMcp` (núcleo: `ImperiumMcp responda: textoJson` → texto JSON ou nil), `ImperiumMcpStdio` (transporte stdio), `ImperiumMcpWin32` (FFI: GetStdHandle, memória, janelas, processo sem Job), `ImperiumTelaInvisivel` (Display que não pinta com `-headless`), `ImperiumMcpErroJsonRpc`. Categoria `Imperium-Mcp`. |
| `Imperium-Ajuda.st` | `ImperiumAjuda`: a ajuda tirada da imagem por reflexão, mais os cartões. O MCP a carrega sozinho se ela faltar. |
| `carrega.st`, `carrega_indice.st` | põem as classes, os cartões e o índice da busca na imagem `Imperium` (pelo `montagem\pacotes.txt`). |
| `mcp_stdio.st` | partida que o cliente MCP chama (`-s`). Argumentos opcionais `chave=valor` (modo, porta, imagem, token, tempo, ocioso, raiz) vencem as variáveis `IMPERIUM_*`. |
| `Imperium-Mcp-Imagem.st`, `monta_mcp.st`, `monta_mcp.ps1` | montam a imagem do MCP (`ImperiumMcp`) a partir da `Imperium`. |
| `teste_mcp.st`, `ImperiumMcp-Teste.st`, `ImperiumMcp-RotaHttp-teste.st` | teste de ponta a ponta, o cliente MCP de teste e a rota `/mcp` só para o servidor de teste. |
| `teste.st` | teste unitário da `ImperiumAjuda`. |
| `teste_cartoes.st`, `testa_cartoes.sh` | conferência dos cartões e das receitas. |
| `gera_api_csharp.st` | gera `cartoes\api\*.txt` a partir dos `.csx`. |
| `cartoes\` | um cartão por família e a lista das famílias. |

## Como funciona
- O cliente MCP lança `Squeak.exe -headless ImperiumMcp.image -s mcp_stdio.st`. A imagem lê a entrada sem bloquear a VM (PeekNamedPipe + ReadFile
  pelo FFI; `StdIOReadStream` não lê cano no Windows), atende cada pedido num processo próprio (chamadas simultâneas e `notifications/cancelled`
  funcionam) e sai quando a entrada fecha.
- **Sem janela**: o `-headless` sozinho não esconde a janela do Squeak; a VM só a mostra quando a imagem pinta, e a `ImperiumTelaInvisivel`
  (subclasse da `DisplayScreen`, posta no `Display` por troca de classe) não pinta quando a VM subiu com `-headless`.
- **Modo remoto (padrão)**: a VM do MCP só repassa ao servidor HTTP da 47300 (imagem `Imperium`, estado compartilhado entre conversas, sai
  sozinho com 20 min parado) e o sobe pelo `servidor\abre_imperium.ps1` quando está fechado. O token sai do arquivo e só vai no cabeçalho `X-Token`.
- **Modo local** (`modo=local`): a própria VM avalia, com as regras do `ImperiumServidor` (limite, corte, erro em uma linha, interação
  bloqueada). Só uma conversa por imagem com `.changes` gravável.
- **Imagem `ImperiumMcp` separada**: o `.changes` do Cuis aceita um escritor só; com ele aberto por uma VM, a segunda VM da mesma imagem trava na
  partida. A `ImperiumMcp` abre o `.changes` só para leitura (`Imperium-Mcp-Imagem.st`, global `ImperiumImagemMcp`) e várias conversas sobem juntas.
- **Falha de subida guardada**: se subir o servidor falhou, por 10 min (`IMPERIUM_ESPERA_FALHA`, em segundos, ou `esperaFalha=` no
  `mcp_stdio.st`) cada chamada devolve na hora a mesma falha, sem abrir PowerShell. Se o servidor for aberto por outro meio nesse tempo, a chamada o acha.

## Configuração (variáveis de ambiente)
`IMPERIUM_PORTA` (47300), `IMPERIUM_IMAGEM` (`Imperium`), `IMPERIUM_TOKEN` (arquivo; padrão
`%LOCALAPPDATA%\imperium_trabalho\imperium_token.txt`, o mesmo do `abre_imperium.ps1`), `IMPERIUM_TEMPO` (s por avaliação, 120),
`IMPERIUM_OCIOSO` (min até a imagem sair sozinha quando o MCP a abre, 20), `IMPERIUM_MODO` (`remoto` ou `local`), `IMPERIUM_RAIZ` (pasta do
Imperium, padrão `G:\Meu Drive\Imperium`), `IMPERIUM_ESPERA_FALHA`. O token é lido do arquivo a cada chamada e só vai no cabeçalho `X-Token`;
nunca aparece em resposta, erro ou log.

## Montar e registrar
Depois de cada montagem da `Imperium` (`montagem\monta_imagem.ps1`):
```
powershell -NoProfile -ExecutionPolicy Bypass -File "G:\Meu Drive\Imperium\mcp\monta_mcp.ps1"
```
Registro no Claude Code (troque `%LOCALAPPDATA%` pelo caminho por extenso da sua máquina, com as barras dobradas no JSON):
```
claude mcp add-json -s user imperium '{"type":"stdio","command":"%LOCALAPPDATA%\\Programs\\Cuis\\CuisVM.app\\Contents\\Windows-x86_64\\Squeak.exe","args":["-headless","%LOCALAPPDATA%\\Programs\\Cuis\\CuisImage\\ImperiumMcp.image","-s","G:\\Meu Drive\\Imperium\\mcp\\mcp_stdio.st"]}'
```
Nenhum token na configuração (a VM do MCP lê o arquivo do token). Nunca aponte o registro para a `Imperium.image`: com o servidor da 47300
aberto, a VM do MCP travaria na partida (e vice-versa). Conferir com `claude mcp list`; remover com `claude mcp remove -s user imperium`.
Com a pasta do Imperium em outro lugar, passe `raiz=<pasta>` depois do `mcp_stdio.st` nos `args`.

## Testar
```
powershell -NoProfile -ExecutionPolicy Bypass -File "G:\Meu Drive\Imperium\montagem\roda_cuis.ps1" -Script "G:\Meu Drive\Imperium\mcp\teste_mcp.st" -Imagem agente_H -Limite 450
powershell -NoProfile -ExecutionPolicy Bypass -File "G:\Meu Drive\Imperium\montagem\roda_cuis.ps1" -Script "G:\Meu Drive\Imperium\mcp\teste.st" -Imagem agente_M
```
A `agente_H` é uma cópia da `Imperium` (o teste deriva dela `<imagem>_mcp`, `<imagem>_srv` na porta 47380 e `<imagem>_fw`, montada pelo
`monta_mcp.ps1`). Placar do `teste_mcp.st` em `%LOCALAPPDATA%\imperium_trabalho\imperium_H\resultado_teste.txt` (referência: **OK 68 / FALHA 0**).
Cobre: carga conferida método a método, núcleo sem transporte, erros JSON-RPC (-32700, -32601, -32602), notificação sem resposta, chamadas
simultâneas, cancelamento, nenhuma janela, saída só com JSON, saída da VM com a entrada fechada, duas VMs da mesma imagem no mesmo servidor, a
rota HTTP `/mcp` e o token fora de toda resposta e do erro padrão.

## Medido (Windows 11)
| Medida | Valor |
|---|---|
| `tools/list` (custo fixo por conversa) | 598 caracteres (JSON compacto) + 97 de `instructions` = 695 |
| Lançar a VM → resposta do `initialize` | 0,24 a 0,36 s |
| Primeira chamada a frio, modo remoto (servidor fechado → `7`) | 1,4 a 1,6 s |
| Chamadas seguintes, modo remoto / local | 18 a 23 ms / 3 a 4 ms |
| Memória da VM do MCP (working set / privada) | 65 / 110 MB por conversa |
| CPU parada da VM do MCP | 1,4 % de um núcleo |

## O que fica fora do Smalltalk
- `servidor\abre_imperium.ps1` (PowerShell): só na subida a frio do modo remoto (trava por imagem, token, arquivo de estado).
- `monta_mcp.ps1` (PowerShell): cópia de arquivos e chamada do `roda_cuis.ps1`; só na montagem.
- Nada de PowerShell nem Python no caminho de cada chamada.

## Rota HTTP (testada, não usada)
`ImperiumMcp respondaHttp: req` atende `POST /mcp` (JSON simples, sem SSE), confere `Origin` (só `http://127.0.0.1[:porta]` e
`http://localhost[:porta]`) e se apoia no `X-Token` do `ImperiumServidor`. Não é o transporte padrão porque o cliente só passaria o token sem
expô-lo por um comando de shell auxiliar ou por variável de ambiente, e "sob demanda" não tem dono: com a imagem fechada a conexão falha na
partida da conversa. Para usar, acrescente ao `servidor\Imperium-Servidor.st` as linhas marcadas `[MCP]` em `ImperiumMcp-RotaHttp-teste.st`.

## Classes e extensões
- Na imagem Imperium (`carrega.st`): `ImperiumMcp`, `ImperiumMcpStdio`, `ImperiumMcpWin32`, `ImperiumTelaInvisivel`, `ImperiumMcpErroJsonRpc`
  (+ `ImperiumAjuda`). Nenhum método acrescentado a classe de outro pacote. Efeitos: o `Display` passa a ser `ImperiumTelaInvisivel`; no modo
  local, `ImperiumMcp prepararLocal` chama `ImperiumServidor instalarBloqueios` e põe `Ativo` = true.
- Só na `ImperiumMcp` (`Imperium-Mcp-Imagem.st`): `SystemDictionary>>openSourcesAndChanges` e `ProcessorScheduler class>>idleProcess` trocados
  (com o global `ImperiumImagemMcp` = false fazem o mesmo que os originais).
- Só no teste: `ImperiumMcpFilho`, `ImperiumMcpCliente`, `ImperiumMcpTeste` (categoria `Imperium-Mcp-Teste`, fora da ajuda) e
  `ImperiumServidor class>>responder:` / `enviar:em:` no servidor de teste, sem salvar.

## Não testado
- Disco frio depois de reiniciar o PC; mais de duas conversas ao mesmo tempo; conversa aberta por horas.

## Ideia não implementada: trava `IMPERIUM_SO_LEITURA`
No servidor (`/eval` e `/mcp`), antes de compilar: analisar a árvore do código e aceitar só literais, temporárias, blocos e envios de uma lista
branca de seletores de consulta (aritmética, coleção, texto e os de leitura dos objetos do Imperium); recusar sempre `Smalltalk`, `Compiler`,
`perform:` e família, `instVarAt:put:`, `become:`, `ImperiumProcesso`, `ImperiumPrograma`, `ImperiumCom`, `ImperiumRevit`, `ImperiumNavegador` e
qualquer escrita em arquivo, com a resposta `RECUSADO (só leitura): seletor #x`.
