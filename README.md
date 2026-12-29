# Imperium

Imperium é um software em **Cuis Smalltalk 7.8**, sem tela, que liga os programas e as linguagens do computador como objetos: arquivos e pastas,
processos (bash, PowerShell, cmd, Python), HTTP e JSON, banco PostgreSQL só de leitura, Excel, Word, PowerPoint, Project e AutoCAD por COM, Revit
pelo RevitBridge e páginas HTML. Uma IA (por MCP ou por linha de comando) manda um trecho curto de Smalltalk, ou uma frase em português, e recebe
uma resposta curta; vários passos cabem numa chamada só, o que economiza tempo e tokens.

O Imperium roda como um **servidor local sob demanda** em 127.0.0.1:47300 (imagem `Imperium`, protegido por token): sobe quando é chamado e sai
sozinho depois de 20 min parado, sem salvar. Não abre janela nenhuma.

## Requisitos
- **Windows 10 ou 11** (os lançadores são PowerShell e Git Bash; as pontes usam a API do Windows e COM).
- **Cuis Smalltalk 7.8**, baixado de <https://github.com/Cuis-Smalltalk/Cuis-Smalltalk-Dev>, na pasta `%LOCALAPPDATA%\Programs\Cuis\`
  (a VM em `CuisVM.app\Contents\Windows-x86_64\Squeak.exe` e a imagem base intocada `CuisImage\Cuis7.8.image`, com `.changes` e `.sources`).
- **Git for Windows** (Git Bash e `curl`), para os clientes `imperium.sh` e os testes em bash.
- Opcionais, conforme a família usada: PostgreSQL com a `libpq.dll` (pasta em `LIBPQ_DIR` ou a mais nova em `Program Files\PostgreSQL`),
  Microsoft Office, Project, AutoCAD/Civil 3D, Revit 2025 com o add-in RevitBridge, Microsoft Edge (páginas com JavaScript) e Python 3.

## Onde fica
Os scripts procuram a pasta do Imperium em `G:\Meu Drive\Imperium` (o local de origem). Em outro lugar: a montagem e os clientes se acham pela
própria pasta, o MCP aceita `IMPERIUM_RAIZ` (ou `raiz=` no registro) e os testes trazem o caminho no cabeçalho, para trocar.

## Montar a imagem
```
powershell -NoProfile -ExecutionPolicy Bypass -File "G:\Meu Drive\Imperium\montagem\monta_imagem.ps1"
```
Parte da imagem base limpa (`Cuis7.8.image`), carrega FFI, Network-Kernel, a ponte de processos, a ponte do banco, o servidor e as famílias
listadas em `montagem\pacotes.txt`, confere classe por classe e só então troca a `Imperium.image` (a anterior fica como `Imperium_anterior.image`).
Relato em `%LOCALAPPDATA%\imperium_trabalho\cuis_logs\Imperium__montagem.txt`. Saídas: 0 = montada; 1 = falhou; 4 = imagem aberta (feche com
`servidor\fecha_imperium.ps1`); 5 = conflito entre pacotes (mesma classe ou método em dois arquivos); 6 = a conferência classe por classe não
chegou ao fim ou acusou falta. Em 1, 5 e 6 a imagem final não é tocada. Com a variável `IMPERIUM_PACOTES_EXTRA`, a lista extra entra depois do
`pacotes.txt`, com o mesmo tratamento. No fim, a montagem refaz a cópia local do cliente
(`montagem\copia_local.ps1` → `%LOCALAPPDATA%\Programs\Imperium\`).

## Usar pela linha de comando
```
servidor/imperium.sh '3 + 4'                 # sobe o servidor se preciso e responde 7
servidor/imperium.sh "ImperiumProcesso python: 'print(1)'"
servidor/imperium.sh -diga 'texto livre'     # linguagem natural, se o pacote natural estiver na imagem
servidor/imperium.sh -sair                   # ou servidor/fecha_imperium.ps1 [-Salvar]
```
Opções, variáveis e protocolo em `servidor\LEIA-ME.md`.

## Ligar o MCP
O MCP `imperium` dá à IA duas ferramentas: `imperium(codigo, max)` avalia; `imperium_ajuda(assunto)` traz o cartão de receitas de cada família,
as mensagens de uma classe, o fonte de um método ou uma busca. Depois de montar a `Imperium`, monte a imagem do MCP e registre no cliente
(exemplo para o Claude Code; troque `%LOCALAPPDATA%` pelo caminho por extenso):
```
powershell -NoProfile -ExecutionPolicy Bypass -File "G:\Meu Drive\Imperium\mcp\monta_mcp.ps1"
claude mcp add-json -s user imperium '{"type":"stdio","command":"%LOCALAPPDATA%\\Programs\\Cuis\\CuisVM.app\\Contents\\Windows-x86_64\\Squeak.exe","args":["-headless","%LOCALAPPDATA%\\Programs\\Cuis\\CuisImage\\ImperiumMcp.image","-s","G:\\Meu Drive\\Imperium\\mcp\\mcp_stdio.st"]}'
```
Detalhes em `mcp\LEIA-ME.md`.

## Pastas
| Caminho | O quê |
|---|---|
| `montagem\` | `monta_imagem.ps1` / `.st`, `pacotes.txt` e `confere_imagem.st` montam e conferem a `Imperium`; `roda_cuis.ps1`, `oculto.ps1`, `executa_com_log.st` e `com_vigia.st` rodam uma imagem sem janela; `copia_local.ps1` refaz a cópia do cliente no disco local |
| `servidor\` | porta de entrada: `ImperiumServidor` (HTTP, token, /eval /diga /salvar /sair), clientes `imperium.sh` e `imperium.ps1`, abrir e fechar, testes |
| `mcp\` | porta de entrada da IA: servidor MCP `imperium`, `ImperiumAjuda` e os cartões de receitas (`mcp\cartoes\`) |
| `nucleo\` | parte geral: `pontes` (processos), `ponte_banco` (PostgreSQL só leitura), `sistema` (arquivos, bash, PowerShell, HTTP, JSON), `programas` (Office, Project, AutoCAD e Revit por objeto), `linguagem` (frases e fichas), `natural` (texto livre), `navegador`, `otimiza` (atalhos e lote), `helper` (guia dos objetos) e as famílias `caixa`, `pdf`, `planilha`, `documento`, `correio`, `fila`, `cascata`, `ambiente` e `manutencao`; `pacotes_externos` carrega pacotes opcionais da comunidade do Cuis |
| `engenharia\` | desenho técnico (`cad`: DWG, DXF, PDF de prancha, AutoCAD pelo accoreconsole e por COM, Civil 3D) e projeto de arquitetura simples no Revit (`revit`) |
| `testes\` | baterias independentes (`roda_T.ps1`) e `roda_tudo.sh`, que roda todas as baterias numa cópia da imagem |

Cada família tem o seu `LEIA-ME.md` e um `carrega.st`; quase todas têm também a sua bateria (`teste.st` ou `teste_*.st`). As famílias `pdf` e `planilha` ainda estão sem bateria nesta versão.

## Fora da pasta
- Cuis e imagens: `%LOCALAPPDATA%\Programs\Cuis\CuisImage\` (`Cuis7.8.image` base intocada; `Imperium.image` final; `ImperiumMcp.image` do MCP).
- Cópia local do cliente: `%LOCALAPPDATA%\Programs\Imperium\` (`servidor\` e `montagem\`), gerada pelo `montagem\copia_local.ps1`, nunca editada à mão.
- Trabalho: `%LOCALAPPDATA%\imperium_trabalho\`: token (`imperium_token.txt`, criado na primeira subida; nunca em log nem em linha de comando),
  estado do servidor (`cuis_servidores\`), logs (`cuis_logs\`) e pastas dos testes.

## Configuração (variáveis de ambiente, todas opcionais)
O `servidor\abre_imperium.ps1` lê a variável de usuário do Windows de cada `IMPERIUM_*` que não esteja no processo (a gravada por `setx`
vale sem reiniciar quem chama o servidor); a do processo vence.
| Variável | Para quê |
|---|---|
| `CUIS_EVAL_PORT`, `CUIS_EVAL_IMAGE`, `CUIS_EVAL_TOKEN_FILE`, `CUIS_EVAL_TIMEOUT`, `CUIS_EVAL_MAX`, `CUIS_EVAL_OCIOSO`, `CUIS_EVAL_RAM_MAX`, `CUIS_EVAL_RAM_ESPERA` | clientes `imperium.sh` / `imperium.ps1` (porta, imagem, token, limites, memória) |
| `IMPERIUM_PORTA`, `IMPERIUM_IMAGEM`, `IMPERIUM_TOKEN`, `IMPERIUM_TEMPO`, `IMPERIUM_OCIOSO`, `IMPERIUM_MODO`, `IMPERIUM_RAIZ` | servidor MCP |
| `IMPERIUM_PG_ENV` | arquivo `CHAVE=valor` da conexão PostgreSQL (`PGHOST`, `PGPORT`, `PGDATABASE`, `PGUSER`, `PGPASSWORD`); padrão `%LOCALAPPDATA%\imperium_trabalho\pg_leitura.env` |
| `IMPERIUM_EMAIL` | destinatário padrão das mensagens montadas pela família `correio` (vazia = sem padrão) |
| `IMPERIUM_PROTEGIDOS` | pastas que o Imperium nunca grava, separadas por `;` |
| `IMPERIUM_PG_USUARIO` | usuário de leitura esperado pelos testes do banco |
| `IMPERIUM_SCRIPTS` | pasta (ou pastas, separadas por `;`) de scripts externos opcionais (`cx.py`, `pg.py`, `fila.py`, `fila_sequencial.ps1`, `limpa_temp.py`, `mapas\` da cascata, `revit_bridge\`): vale a primeira pasta que tem o arquivo |
| `IMPERIUM_CASCATA_EXCLUIR` | pastas que a fonte de um mapa da cascata pula quando o mapa não diz `excluir` (separadas por `;`; padrão `SUPERADO`) |
| `IMPERIUM_CASCATA_ESTADO` | pasta do estado e das rodadas da cascata (padrão `%LOCALAPPDATA%\imperium_trabalho\cascata`) |
| `IMPERIUM_REVITBRIDGE` | pasta do RevitBridge (sem ela, `<IMPERIUM_SCRIPTS>\revit_bridge`; as duas vazias = sem ponte) |
| `IMPERIUM_CAD_PY` | pasta da biblioteca Python de referência usada só pelos testes de `engenharia\cad` |
| `IMPERIUM_CHROME_DADOS`, `IMPERIUM_CHROME_PERFIL` | pasta de dados e perfil do Chrome de automação (padrão `%LOCALAPPDATA%\Google\Chrome\User Data Imperium` e `Default`) |
| `IMPERIUM_FILAS` | onde `ImperiumFila procura` sem pasta procura as filas (padrão `%LOCALAPPDATA%\imperium_trabalho`) |
| `IMPERIUM_CAD_TRABALHO` | pasta de trabalho padrão das saídas da família `cad` (padrão `%LOCALAPPDATA%\imperium_trabalho\imperium_cad\saida`) |
| `IMPERIUM_CONVERSAS` | pastas de conversa lidas pela família `manutencao` (separadas por `;`, nome de subpasta de `%USERPROFILE%\.claude\projects` ou caminho completo; padrão: todas) |
| `IMPERIUM_PACOTES_EXTRA` | lista extra de carregadores (mesmo formato do `montagem\pacotes.txt`; um ou mais arquivos separados por `;`), montada e conferida depois do `pacotes.txt`: uma extensão local que não está no repositório |
| `IMPERIUM_CARTOES_EXTRA` | pasta (ou pastas, separadas por `;`) de cartões extras do `imperium_ajuda`: `_familias.txt` próprio, opcional, e `<família>.txt`; família ou cartão de mesmo nome troca o do repositório |
| `LIBPQ_DIR` | pasta da `libpq.dll` |

Listas que uma extensão local completa sem mudar método: `ImperiumWin32 acrescenta: itens extras: #chave` (chaves e formato no comentário de
`ImperiumWin32 class>>extras:`: sinônimos da ajuda e do Helper, portas do Helper, prefixos de cópia de agente e de mensagem de agente, temas da
agilidade, famílias da linha de base do otimiza); a fala natural usa `ImperiumCatalogo registra:com:`.

## Testes
- `servidor\teste_servidor.sh`: servidor e clientes, numa cópia (`Imperium_teste`, porta 47301).
- `testes\roda_T.ps1`: testes adversários do servidor, da ponte de processos, da ponte do banco, dos objetos do sistema e da linguagem.
- `mcp\teste_mcp.st`, `mcp\teste.st` e `mcp\testa_cartoes.sh`: o MCP, a ajuda e os cartões.
- `testes\roda_tudo.sh`: todas as baterias, uma por uma, numa cópia da imagem; placar em `%LOCALAPPDATA%\imperium_trabalho\imperium_todos\placar.tsv`.

Os testes que dependem de banco precisam de um PostgreSQL com usuário de leitura; os de Office, AutoCAD, Revit e navegador precisam do programa.

## Limites conhecidos
- Chamada externa síncrona (COM, libpq) para a VM inteira até voltar: trabalho COM longo vai numa segunda imagem, em outra porta
  (`servidor\abre_imperium.ps1 -Imagem X -Porta P`).
- Civil 3D e Revit com estrutura, instalações, terreno ou vários pavimentos: a biblioteca cobre só parte do trabalho (ver os `LEIA-ME.md` de `engenharia`).

## Opções futuras (nada disto está instalado)
| Biblioteca | Para que serviria |
|---|---|
| RSR-Cuis | falar com uma segunda imagem, que faria o trabalho COM longo sem travar o servidor (exige o SqueakCompatibility 1.45; os dois entram juntos) |
| Cuis-Announcements | avisos de evento entre objetos; o RSR-Cuis precisa dela |

Se o RSR-Cuis entrar: o servidor rebaixa a prioridade de todo processo criado dentro de uma avaliação; os da conexão RSR teriam de ser
registrados como processos do servidor.

## Licença
MIT (arquivo `LICENSE`).
