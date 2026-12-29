# Testes independentes do Imperium

Testes adversários, escritos por quem não escreveu o código: tentam **quebrar** o servidor, a ponte de processos, a ponte do banco (só leitura), os objetos do sistema e a injeção de texto na linguagem. Nada aqui corrige nada: o teste que revela defeito fica no arquivo e sai como `FALHA esperada` até a correção. Fora do escopo: `nucleo\natural\`, `nucleo\programas\`, `mcp\`.

O banco usado é qualquer PostgreSQL com usuário só de leitura: arquivo de conexão em `IMPERIUM_PG_ENV` ou `%LOCALAPPDATA%\imperium_trabalho\pg_leitura.env`.

## Rodar (um comando)

    powershell -NoProfile -ExecutionPolicy Bypass -File "G:\Meu Drive\Imperium\testes\roda_T.ps1" [-Remontar]

≈ 10 min. O placar que vale é o arquivo `%LOCALAPPDATA%\imperium_trabalho\imperium_T\resultado_teste.txt` (uma linha por teste; a última é `OK n / FALHA m`; a penúltima separa as falhas esperadas das não previstas). Não vale o "FIM sem erro" do lançador.

## Arquivos

| Arquivo | O que é |
|---|---|
| `roda_T.ps1` | orquestra: monta a imagem `agente_T` se faltar (`-Remontar` força), prepara o apoio, e para cada fase abre um servidor de teste **novo** (imagem `agente_T_srv`, porta 47390, token próprio em arquivo), roda a fase e encerra esse servidor pelo pid; no fim grava o placar e apaga os arquivos de teste |
| `monta_T.st` | monta `agente_T` da base limpa só com os fontes do escopo (pontes, banco, servidor, sistema, linguagem) |
| `prepara_T.ps1` | compila `ecoargs.exe` (C#: devolve cada argumento em base64, a linha de comando crua, se há janela de console, e cria um neto `ping` para o teste de árvore) e copia a imagem para `agente_T_srv` e `agente_T_iso` |
| `teste_independente.st` | auxiliares (cliente HTTP cru em Smalltalk sobre `Socket`, teste com limite de tempo num processo à parte) e o despacho das seções |
| `secoes\s1a…s6`, `f2`, `f3` | os testes, por assunto; fase 1 = tudo que não derruba o servidor e, por último, a saída por ociosidade (servidor com `-Ocioso 1`); fase 2 = laço dentro de `ensure:` e stdin grande; fase 3 = processo em laço deixado por uma avaliação |
| `teste_isolado.st` | testes que podem travar a VM inteira (escrita bloqueante no stdin), rodados numa imagem à parte (`agente_T_iso`) com limite |
| `placar.st` | conta as linhas e grava a última |

Sem Python. O servidor é testado de fora da imagem dele (outra imagem, por socket), inclusive com HTTP malformado. O banco só recebe comandos que seriam inofensivos se passassem (tabela `imperium_t_nao_existe`, `generate_series`, catálogo); nenhuma função com efeito é chamada (a trava 1 é conferida pelo `preparar:args:`, que não vai ao servidor). O token nunca aparece no resultado nem em linha de comando.

## Primeira rodada

**OK 133 / FALHA 24**: as 24 falhas eram todas `FALHA esperada`, ou seja, defeitos confirmados; não houve falha imprevista. Depois das correções, o placar de referência é **OK 158 / FALHA 0**. O que segurou: o token em todas as rotas (ausente, errado, vazio, com espaço, prefixo, pela query string, em outro cabeçalho), a escuta só em 127.0.0.1, os erros em uma linha, o tempo esgotado simples, os corpos de 1 e 10 MB, o corte sem partir UTF-8, 10 simultâneas em 1,5 s, a saída por ociosidade (64,7 s), os argumentos com qualquer caractere para um .exe, as saídas de 10 MB (no stdout e no stderr) e o stdin de 10 MB, a morte do filho e do neto, nenhuma janela, 200 execuções sem perda nem vazamento de handle, e as travas do banco contra DDL, DML, `;`, comentário, `SELECT INTO`, `COPY`, `DO`, `SET` e `set_config`.

Defeitos achados nessa rodada (todos corrigidos depois; a reprodução fica nas linhas `FALHA esperada` do resultado, se voltarem):
- **servidor**: um laço dentro de `ensure:` congela o servidor; um processo em laço deixado por `forkAt:` faz todas as avaliações seguintes darem 504; uma espera dentro de `ensure:` passa por cima do X-Timeout; o servidor reserva o Content-Length (até 64 MB) antes de conferir o token; um POST sem Content-Length ou com chunked devolve `nil`; o servidor aceita o cabeçalho `Origin`.
- **processos**: um argumento com `&` para um `.bat` executa um comando injetado (BatBadBut); o `printOn:` diz "guardou 0 de 0 bytes" quando só o erro-padrão foi cortado.
- **banco**: `WITH … DELETE/UPDATE` e `EXPLAIN ANALYZE WITH … DML` passam pela trava 1 (quem barra é o servidor); um parâmetro negativo depois de `-` vira comentário `--` e pode transformar texto de um literal em código; a trava 1 não filtra funções com efeito (`pg_terminate_backend` pode ser executada pelo usuário de leitura).
- **sistema**: o `E` maiúsculo do expoente é ignorado no JSON (o `1E+20` do `ConvertTo-Json` é lido como 1); o JSON aceita texto malformado e lixo depois do valor; um arquivo UTF-16 é lido como lixo; um arquivo travado dá "não existe" (na leitura) e `FileWriteError` cru (na gravação).
- **linguagem**: um valor longo entre aspas custa tempo quadrático (100 KB = 1,6 s; 1 MB > 60 s).
