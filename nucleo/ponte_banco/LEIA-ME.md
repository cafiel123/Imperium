# Ponte PostgreSQL do Imperium (25/12/2026)

O Cuis 7.8 enxerga qualquer PostgreSQL como objeto, **só leitura**, pela `libpq.dll` via FFI. Já vem na imagem `Imperium` (categoria `Imperium-PonteBanco`); o adaptador P3 é opcional e **não** entra nela.

## Arquivos

| Arquivo | O que é |
|---|---|
| `Imperium-PonteBanco.st` | A ponte (fileIn): `ImperiumLibPq` (FFI), `ImperiumPontePg`, `ImperiumPgResultado`, `ImperiumDecimal`, `ImperiumPgErro` / `ImperiumPgRecusa` |
| `Imperium-PonteBanco-P3.st` | Opcional: `ImperiumPonteP3Client` se passa por `P3Client` (protocolo do driver P3 do Pharo), para código escrito para o P3 rodar sem mudança |
| `teste_ponte.st` / `teste_ponte.log` | Teste em imagem limpa (38 conferências; o `.log` é gerado na rodada) |

## Por que FFI

A libpq via FFI (`Feature require: 'FFI'`, `SqueakFFIPrims.dll` já vem na VM) funcionou de primeira no Cuis sem janela:
autenticação scram-sha-256, TLS e UTF-8 ficam com a própria libpq. O protocolo v3 por socket exigiria reimplementar o SCRAM;
o psql em subprocesso custa um processo por consulta. Medido: **0,3 ms por consulta pequena**; 844 linhas x 23 colunas em 25 ms (banco local).
As DLLs dependentes (libssl, libcrypto, libintl...) carregam porque a pasta da libpq entra por `SetDllDirectoryA` antes da primeira chamada.

## Configuração (nada fixo no código)

Arquivo `CHAVE=valor` fora do fonte, lido **na hora de conectar** e descartado (a senha não fica em variável, log nem `printOn:`):
`PGHOST`, `PGPORT`, `PGDATABASE`, `PGUSER`, `PGPASSWORD` (também `PGSSLMODE`, `PGPASSFILE`, `PGAPPNAME`, `PGCONNECT_TIMEOUT`,
`PGSTATEMENT_TIMEOUT`, `LIBPQ_DIR`). Qual arquivo, em ordem: `ImperiumPontePg arquivo: 'c:\...'` (por ponte),
`ImperiumPontePg arquivoConfiguracao: '...'` (da classe), variável de ambiente `IMPERIUM_PG_ENV`. Sem arquivo, valem as variáveis
`PG*` do ambiente e o pgpass, como em qualquer cliente libpq. A libpq: `LIBPQ_DIR` ou a versão mais nova em `%ProgramFiles%\PostgreSQL\NN\bin`.

## Uso

```smalltalk
p := ImperiumPontePg new arquivo: 'C:\...\banco.env'; yourself.   "ou ImperiumPontePg default"
r := p query: 'select * from esquema.tabela'.        "PgResultado 200 linhas x 4 colunas (limite 200 de 1000)"
r colunas. r size. r total. r texto.                  "nomes; linhas; total sem limite; tabela TAB com 20 linhas"
r first. r linha: 2. r coluna: 'valor'. r soma: 'valor'. r registros.
p query: 'select ... where id = $1 and d > $2' args: {42. Date today}.
p query: '...' limite: 5.   p query: '...' limite: nil.    "nil = sem limite"
p valor: 'select count(*) from t'.
p abrirFotografia. ... p fecharFotografia.            "várias consultas na mesma fotografia REPEATABLE READ READ ONLY"
```

Valores: inteiro, `ImperiumDecimal` (fração exata que se imprime `1234567.89`; `12.00` vira `12`), `Float`, `Date`, `DateAndTime`
(com o fuso do banco; timestamp sem fuso recebe o fuso local), `Time`, `true/false`, `nil`, texto UTF-8 (`String` se ASCII,
`UnicodeString` se não). Demais tipos (json, uuid, arrays, bytea) chegam como texto.

## Travas de leitura

1. Antes do servidor: só `SELECT`, `WITH`, `SHOW`, `EXPLAIN` (de consulta); um `;` no meio recusa; `( INSERT/UPDATE/DELETE/MERGE`,
   `SELECT ... INTO` e `EXPLAIN ANALYZE DELETE` recusam; comentários e textos são lidos à parte (não escondem nem quebram a análise). `ImperiumPgRecusa`.
2. Protocolo estendido (`PQsendQueryParams`): o servidor também recusa mais de uma instrução.
3. Sessão com `default_transaction_read_only = on` (conferida ao conectar) e cada consulta em `BEGIN READ ONLY` ... `ROLLBACK`
   (até um `set_config` dentro de SELECT é desfeito). 4. Recomenda-se conectar com um papel que só tenha SELECT (no teste, `IMPERIUM_PG_USUARIO` confere qual é).

Desde 25/12/2026 o erro sai **depois** de soltar o mutex da ponte: o tratador (`on: ImperiumPgErro do:`) pode consultar o banco de novo (antes travava; testado: 91 ms × trava no limite de 40 s).
Trava 1, reforçada em 25/12/2026: INSERT/UPDATE/DELETE/MERGE/TRUNCATE em **qualquer** ponto do código (inclusive `WITH … DELETE` e `EXPLAIN ANALYZE WITH … INSERT`); funções com efeito recusadas (`pg_terminate_backend`, `pg_cancel_backend`, `pg_advisory_*`, `pg_reload_conf`, `set_config`, `setval`/`nextval`, `lo_*`, `pg_read_*`/`pg_ls_*`, `query_to_xml` e parentes, replicação, backup, `pg_sleep`…; também escritas entre aspas ou com esquema); parâmetro numérico vai entre parênteses e todo parâmetro entre espaços (`10 -$1` com -5 dá 15, nunca `--`).
Erro do banco: `ImperiumPgErro`, mensagem em uma linha (`PostgreSQL 42703: não existe a coluna "x" (posicao 8)`), `sqlstate`, `posicao`.
A espera pela resposta não prende a VM (`PQconsumeInput`/`PQisBusy`, cede o processador). Imagem salva e reaberta: a conexão antiga
é esquecida (`startUp:`) e reabre sozinha.

## Ligação com código escrito para o P3

Carregar `Imperium-PonteBanco.st`, depois `Imperium-PonteBanco-P3.st`, e `ImperiumPonteP3Client ligar` (registra `P3Client` se não houver um de verdade).
Código que usa `P3Client` (`url:`, `connect`, `query:`, `format:` … `query:`, fotografia por `START TRANSACTION`) passa a usar a ponte sem mudança.
A url que esse código passar (mesmo com senha) é **ignorada**: vale a configuração da ponte. Testado o roteiro `connect` / `format:` … `query:`;
código vindo do Pharo pode usar seletores que o Cuis não tem (`trimBoth`, `NetworkError`).

## Testar

```
powershell -NoProfile -ExecutionPolicy Bypass -File "G:\Meu Drive\Imperium\montagem\roda_cuis.ps1" -Script "G:\Meu Drive\Imperium\nucleo\ponte_banco\teste_ponte.st" -Imagem agente_X -Recriar [arquivo.env] [saida.log]
```
Sem argumentos usa a configuração da variável `IMPERIUM_PG_ENV` (ou, sem ela, as variáveis `PG*` e o pgpass) e grava em `%LOCALAPPDATA%\imperium_trabalho\imperium_S\teste_ponte.log`. Qualquer banco serve: as consultas usam só valores literais, `generate_series` e o catálogo do PostgreSQL. Com `IMPERIUM_PG_USUARIO` definida, o teste confere que a sessão é desse usuário. Resultado esperado: **38 OK / 0 falha**. Por dentro do servidor (`/eval` com `select 1+1`): testada no `servidor\teste_servidor.sh`.
