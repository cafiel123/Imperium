# Servidor de avaliação do Imperium (Cuis 7.8)

Servidor HTTP dentro da imagem `Imperium`, sem janela, só em 127.0.0.1:47300. A IA manda Smalltalk (ou texto livre, pela `/diga`) e recebe resposta curta. Sobe sob demanda e sai sozinho depois de 20 min parado, sem salvar.

**Cópia local**: o cliente roda mais rápido do disco local do que de uma pasta sincronizada na nuvem. `..\montagem\copia_local.ps1` copia `servidor\` e `montagem\` para `%LOCALAPPDATA%\Programs\Imperium\` e confere o SHA-256 (a `monta_imagem.ps1` chama no fim). Use `%LOCALAPPDATA%\Programs\Imperium\servidor\imperium.sh`; o da pasta de origem fica de reserva. A fonte é a pasta de origem: **mudou algo aqui, rode o `copia_local.ps1`**; a cópia não se edita à mão. O token não é copiado.

**RAM alta**: a conferência fica no `abre_imperium.ps1`, por onde passam `imperium.sh`, `imperium.ps1` e a ferramenta MCP. Antes de abrir a imagem, uma leitura; com folga (menos de 65 %, 7 pontos abaixo do limite), abre na hora. Senão, uma leitura por segundo e a mediana das últimas 5 (decide assim que 3 concordam: cerca de 2 s). Acima de 72 % (`-RamMax`, `CUIS_EVAL_RAM_MAX`), espera baixar por até 60 s (`-EsperaRam`, `CUIS_EVAL_RAM_ESPERA`) e só então recusa: saída 3 do `abre_imperium.ps1`, 2 dos clientes, e uma linha `ERRO: RAM em …`. Com o servidor no ar, nada muda. No MCP, a recusa vale como falha de subida, guardada por 10 min; nesse tempo, abrir pelo `imperium.sh` resolve.

## Arquivos
- `Imperium-Servidor.st`: `ImperiumServidor` e `ImperiumErroDeInteracao` (categoria `Imperium-Servidor`; sockets do Network-Kernel, sem WebClient). Já vem na imagem `Imperium` (montada pelo `..\montagem\monta_imagem.ps1`).
- `inicia_servidor.st`: partida (carrega o `.st` se a classe faltar, liga o servidor, deixa a imagem no ar).
- `abre_imperium.ps1`: abre a imagem numa área de trabalho invisível (`..\montagem\oculto.ps1`), espera o `/ping`, grava pid e porta em `%LOCALAPPDATA%\imperium_trabalho\cuis_servidores\<imagem>.txt`. Olha primeiro o pid gravado; a porta é vista pela tabela TCP do sistema (o .NET leva ~2 s para desistir de porta fechada). Nunca abre a mesma imagem duas vezes (trava por imagem). Parâmetros: `-Imagem` (Imperium), `-Porta` (47300), `-Ocioso` (20 min; 0 = nunca), `-Recarregar`, `-Token`, `-PastaLog`, `-PastaEstado`, `-PgEnv`, `-RamMax`, `-EsperaRam`.
- `fecha_imperium.ps1 [-Imagem X] [-Salvar]`: `/salvar` (opcional) e `/sair`; se não responder, encerra pelo pid gravado.
- `imperium.sh` e `imperium.ps1`: clientes; sobem o servidor sozinhos quando não há servidor na porta.
- `teste_servidor.sh`: testes numa cópia (`Imperium_teste`, porta 47301; `TESTE_IMAGEM`, `TESTE_PORTA` e `TESTE_PASTA` trocam); nunca toca na `Imperium`.

## Uso (imperium.sh)
```
imperium.sh '3 + 4'                 imperium.sh -f arquivo.st          echo '3+4' | imperium.sh -
imperium.sh -diga 'texto livre'     imperium.sh -ping   -salvar   -sair
opções antes do código: -max N (padrão 2000; 0 = sem corte)  -pilha  -bruto  -t N (s, padrão 120)
```
Com `CUIS_EVAL_TOKEN_FILE`, o `imperium.sh` passa o mesmo arquivo ao `abre_imperium.ps1` (`-Token`): servidor e cliente usam o mesmo token. Saída: 0 = ok; 1 = a avaliação deu erro (linha `ERRO…`); 2 = não subiu; 3 = rede. `imperium.ps1` tem o mesmo: `-f`, `-Rota eval|diga|salvar|sair|ping`, `-Max`, `-Pilha`, `-Bruto`. Variáveis: `CUIS_EVAL_PORT`, `CUIS_EVAL_TIMEOUT`, `CUIS_EVAL_MAX`, `CUIS_EVAL_IMAGE`, `CUIS_EVAL_OCIOSO`, `CUIS_EVAL_TOKEN_FILE`, `CUIS_EVAL_RAM_MAX`, `CUIS_EVAL_RAM_ESPERA`. O token fica em `%LOCALAPPDATA%\imperium_trabalho\imperium_token.txt`; o `imperium.sh` o passa ao curl por arquivo de cabeçalho (`imperium_token.hdr`, ao lado), nunca pela linha de comando. No bash, código com aspas simples do Smalltalk vai entre aspas duplas: `imperium.sh "ImperiumProcesso python: 'print(1)'"`.

## Protocolo
- `GET /ping` → `ok` (sem token; não conta como atividade).
- `POST /eval`, `/diga`, `/salvar`, `/sair` com `X-Token`. Sem token válido: 403, nada roda.
- `/eval`: cabeçalhos `X-Timeout`, `X-Max`, `X-Bruto: 1` (`asString`), `X-Formato: doit|chunks` (padrão: chunks se alguma linha termina em `!`), `X-Pilha: 1`.
- Erro **em uma linha**: `ERRO: Classe: descrição`; sintaxe: `ERRO DE SINTAXE: msg (posição n) trecho <<aqui>> trecho`; variável não declarada: erro. Mensagem que um objeto `Imperium…` não entende e classe não declarada trazem no fim da linha até 3 nomes parecidos, em até 120 caracteres: ` (parecidos: em:, …)`. Com `X-Pilha: 1`, mais até 5 quadros. Menu, confirmação e pedido de texto: `ImperiumErroDeInteracao`.
- `/diga`: corpo = texto livre (UTF-8) para `ImperiumNatural respondeTexto:`; mesmo limite de tempo, corte e erro em uma linha. Sem a classe na imagem: `linguagem natural não carregada nesta imagem…` (200, sem erro).
- Tempo esgotado: o processo da chamada é **suspenso na hora e terminado ao fundo** (o `ensure:` dele roda num processo de prioridade baixa, com prazo de 30 s; depois disso fica abandonado): a 504 sai no prazo mesmo com laço ou espera dentro de `ensure:`. O servidor segue.
- Processo deixado por uma chamada (`fork`, `forkAt:`) com prioridade de usuário ou acima desce para a de fundo quando a chamada acaba: um laço deixado não trava as chamadas seguintes (custo: ~2,6 ms por varredura, a chamada passou de 1,6 para ~5 ms no servidor).
- Recusa antes de ler o corpo (sem reservar memória): `Origin` presente (pedido de navegador) = 403; token ausente ou errado = 403; POST sem `Content-Length` ou com `Transfer-Encoding: chunked` = 411. Cabeçalho acima de 64 KB = conexão fechada.
- `/salvar` grava e segue no ar (o snapshot roda num processo à parte). Num script `-s` comum, `snapshot: true andQuit: false` termina o processo do script e a imagem fica aberta sem sair: por isso parece "travar"; no script, use `andQuit: true`.
- **Limite conhecido**: chamada FFI (COM do `nucleo\programas\`, libpq) é síncrona e para a VM inteira, inclusive o `/ping`, até voltar. O servidor não consegue interromper uma chamada externa; o tempo esgotado só age quando ela volta. Para trabalho COM longo, use uma segunda imagem em outra porta (`abre_imperium.ps1 -Imagem X -Porta P`).
- Banco: o `abre_imperium.ps1` define `IMPERIUM_PG_ENV` (padrão `%LOCALAPPDATA%\imperium_trabalho\pg_leitura.env`, parâmetro `-PgEnv`); a ponte lê o arquivo na hora de conectar e a senha não sai em log, erro nem `printString`. Com o arquivo no lugar, `ImperiumPontePg default valor: 'select 1'` funciona sem mais nada.
- Variáveis `IMPERIUM_*`: a que não está no processo é lida da variável de usuário do Windows antes de abrir a imagem (a gravada por `setx` vale sem reiniciar quem chama); a do processo vence.
- Aviso "`.changes` is not clean" (cópia aberta depois de uma saída sem salvar): desligado pela preferência `warnAndOfferLastUserChanges` (na montagem e no `inicia_servidor.st`).
- Ociosidade: sai depois de `Ocioso` minutos sem requisição autenticada, **sem salvar**. Só o `/salvar` grava. Na partida de imagem salva, o `startUp:` derruba o servidor antigo e o `inicia_servidor.st` religa.
- **Porta exclusiva**: no Windows, a opção `SO_REUSEADDR` vem ligada e deixa dois programas escutarem na mesma porta sem erro; só o primeiro recebe, o segundo fica mudo. O `iniciarNaPorta:ocioso:token:log:` desliga a opção antes de escutar e confere se ficou mesmo escutando. Porta ocupada vira erro: `nao consegui escutar na porta N (ja ha outro programa escutando nela?)`. É a segunda barreira: o `abre_imperium.ps1` já olha a porta e a trava por imagem antes de abrir.

## Testes
`[TESTE_ORIGEM=<imagem>] [TESTE_SAIDA=<arquivo>] bash teste_servidor.sh` (≈ 3 min, com a ociosidade de 1 min; `--sem-ocioso` pula; origem padrão `Imperium`). Placar de referência: **53 ok / 0 falha**. Cobre: RAM alta (não abre, uma linha), sobe sob demanda, ping, 403 sem token e com token errado, erro/sintaxe/não declarada em uma linha, `-pilha`, interação bloqueada, tempo esgotado e servidor no ar depois, corte (padrão, `-max 0`, `-max 10`), acento ida e volta, `-f` em chunks, ponte de processos por dentro do `/eval` (bash, PowerShell, cmd), ponte do banco por dentro (só leitura; precisa do arquivo de conexão), `/diga` sem e com `ImperiumNatural`, corpo de 100 KB e de 1 MB, 5 simultâneas, `imperium.ps1`, salvar → sair → reabrir (o dado salvo volta), duas subidas juntas (um Squeak só) e ociosidade de 1 min (o vigia confere a cada 5 s). Resultado em `%LOCALAPPDATA%\imperium_trabalho\imperium_S\teste_servidor.txt`.

## Medido (Windows 11, 16 GB; imagem com núcleo + sistema + linguagem + ajuda)
| Medida | Valor |
|---|---|
| Memória do Squeak no ar | 65 MB em uso (working set), 113 MB privada, ocioso; 69,5 / 120 MB depois do teste de ponta a ponta |
| Subida: servidor parado → resposta, pelo `imperium.sh` | 1,26 a 1,37 s (imagem no cache do disco); 1,7 s na primeira depois de copiar a imagem |
| Dentro da imagem: compilar e rodar `3+4` | 0,027 ms |
| No servidor (curl, até o primeiro byte da resposta) | 1,6 ms |
| curl direto, por chamada (inclui abrir o curl.exe) | 65 ms |
| `imperium.sh`, por chamada | 203 ms |
| `imperium.ps1`, por chamada (inclui abrir o PowerShell) | 400 ms |
| Corpo de 100 KB / 1 MB, ida e volta pelo `imperium.sh` | 184 / 203 ms |
| 5 chamadas de 2 s ao mesmo tempo | 2,3 s no total |
| `ImperiumProcesso python:` por dentro do servidor | 52 a 115 ms |
| Conexão nova ao banco + `select 1` | 87 ms (consulta com conexão aberta: 0,3 ms, ver `..\nucleo\ponte_banco`) |
