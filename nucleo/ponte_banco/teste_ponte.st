"Teste da ponte PostgreSQL (Imperium-PonteBanco.st) em imagem limpa.
 Uso: roda_cuis.ps1 -Script teste_ponte.st -Imagem agente_X -Recriar [arquivo_de_configuracao] [arquivo_de_saida] [fonte_da_ponte.st]
 Sem argumentos: configuracao = variavel IMPERIUM_PG_ENV (ou, sem ela, as variaveis PG* e o pgpass); qualquer banco serve,
 de preferencia com um usuario que so tenha SELECT (se IMPERIUM_PG_USUARIO estiver definida, o teste confere que a sessao e desse usuario).
 As consultas usam so valores literais, generate_series e o catalogo do PostgreSQL: nao dependem de tabela nenhuma.
 saida = %LOCALAPPDATA%\imperium_trabalho\imperium_S\teste_ponte.log. Nao grava nada no banco."
| args pasta saida anota ok falhas t P ponte r e n ms antes |
args := Smalltalk startUpScriptArguments.
pasta := ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\ponte_banco').
(args size >= 3 ifTrue: [args at: 3] ifFalse: [pasta , '\Imperium-PonteBanco.st']) asFileEntry readStreamDo: [:s | s fileIn].
P := Smalltalk at: #ImperiumPontePg.
saida := (args size >= 2 ifTrue: [args at: 2] ifFalse: [((Smalltalk at: #ImperiumLibPq) variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_S\teste_ponte.log']) asFileEntry.
saida forceWriteStreamDo: [:s | s nextPutAll: 'TESTE DA PONTE PG - ' , Date today printString , ' ' , Time now printString; newLine].
anota := [:x | saida appendStreamDo: [:s | s nextPutAll: x asString; newLine]].
ok := 0. falhas := 0.
t := [:nome :bloco | | v |
	v := [bloco value] on: Error do: [:ex | ex return: 'ERRO ' , ex class name , ': ' , ex messageText asString].
	(v == true or: [(v isString and: [v beginsWith: 'OK'])])
		ifTrue: [ok := ok + 1. anota value: 'OK     ' , nome , (v isString ifTrue: [' | ' , v] ifFalse: [''])]
		ifFalse: [falhas := falhas + 1. anota value: 'FALHA  ' , nome , ' | ' , v printString]].
"Sem argumento, a classe cai na variavel IMPERIUM_PG_ENV (nil = so as variaveis PG* do ambiente)."
P arquivoConfiguracao: (args size >= 1 ifTrue: [args at: 1] ifFalse: [nil]).
ponte := P new.

t value: 'carga das classes' value: [
	(#(#ImperiumLibPq #ImperiumPgErro #ImperiumPgRecusa #ImperiumDecimal #ImperiumPgResultado #ImperiumPontePg) allSatisfy: [:c | Smalltalk includesKey: c])
		ifTrue: ['OK libpq ' , (Smalltalk at: #ImperiumLibPq) versao printString , ' em ' , (Smalltalk at: #ImperiumLibPq) pasta] ifFalse: [false]].
t value: 'conexao e printOn sem senha' value: [ | u |
	ponte conectar.
	r := ponte printString.
	u := (Smalltalk at: #ImperiumLibPq) variavel: 'IMPERIUM_PG_USUARIO'.
	((r includesSubString: 'password') not and: [(r includesSubString: 'PGPASSWORD') not and: [u isNil or: [ponte usuario = u]]])
		ifTrue: ['OK ' , r , ' servidor ' , ponte versaoServidor printString] ifFalse: [r]].
t value: 'sessao somente leitura (default_transaction_read_only)' value: [
	r := ponte somenteLeitura. r = 'on' ifTrue: ['OK on'] ifFalse: [r]].
t value: 'esquemas do catalogo (pg_catalog e information_schema = 2)' value: [
	n := ponte valor: 'select count(*) from pg_namespace where nspname in (''pg_catalog'', ''information_schema'')'.
	n = 2 ifTrue: ['OK ' , n printString] ifFalse: [n]].
t value: 'tabelas do pg_catalog (mais de 50, num esquema so)' value: [
	r := ponte query: 'select count(*) as tabelas, count(distinct n.nspname) as esquemas from pg_class c join pg_namespace n on n.oid = c.relnamespace where c.relkind = ''r'' and n.nspname = ''pg_catalog'''.
	((r first at: 'tabelas') > 50 and: [(r first at: 'esquemas') = 1]) ifTrue: ['OK ' , r printString , ' -> ' , (r linha: 1) printString] ifFalse: [r texto]].
t value: 'texto acentuado montado no servidor (string_agg)' value: [
	r := ponte valor: 'select string_agg(x, '' '' order by o) from (values (1, ''Elaboração''), (2, ''de''), (3, ''Diagnóstico''), (4, ''de''), (5, ''Área'')) v(o, x)'.
	(r beginsWith: 'Elaboração de Diagnóstico de Área') ifTrue: ['OK ' , r , ' (' , r class name , ')'] ifFalse: [r]].
t value: 'texto acentuado de ida e volta' value: [
	r := ponte valor: 'select ''Ação, coração, ü, ½, € e — travessão''::text'.
	r = 'Ação, coração, ü, ½, € e — travessão' ifTrue: ['OK ' , r] ifFalse: [r]].
t value: 'data (2026-11-30)' value: [
	r := ponte valor: 'select date ''2026-11-30'''.
	((r isKindOf: Date) and: [r yearNumber = 2026 and: [r monthIndex = 11 and: [r dayOfMonth = 30]]]) ifTrue: ['OK ' , r class name , ' ' , r printString] ifFalse: [{r class name. r yearNumber. r monthIndex. r dayOfMonth} printString]].
t value: 'data e hora com fuso e sem fuso' value: [
	r := ponte query: 'select timestamptz ''2026-12-14 15:47:12.5-03'' as tz, timestamp ''2026-12-14 15:47:12'' as ts, time ''08:30:05'' as h'.
	e := r linha: 1.
	(((e at: 1) isKindOf: DateAndTime) and: [(e at: 1) hour = 15 and: [(e at: 1) offset totalSeconds = -10800 and: [(e at: 1) nanoSecond = 500000000
		and: [((e at: 2) isKindOf: DateAndTime) and: [(e at: 2) minute = 47 and: [((e at: 3) isKindOf: Time) and: [(e at: 3) second = 5]]]]]]])
		ifTrue: ['OK ' , (P isoMomento: (e at: 1)) , ' | ' , (P isoMomento: (e at: 2)) , ' | ' , (e at: 3) printString] ifFalse: [e printString]].
t value: 'numerico decimal (1234567.89)' value: [
	r := ponte valor: 'select 1234567.89::numeric(14,2)'.
	((r isKindOf: (Smalltalk at: #ImperiumDecimal)) and: [r printString = '1234567.89' and: [r = (123456789 / 100)]])
		ifTrue: ['OK ' , r printString , ' (exato: ' , r numerator printString , '/' , r denominator printString , ')'] ifFalse: [r printString]].
t value: 'numerico: soma exata e percentual de 8 casas' value: [
	r := ponte query: 'select 0.12345678::numeric(10,8) as p, 0.1::numeric as a, 0.2::numeric as b, 12.00::numeric as c'.
	e := r linha: 1.
	((e at: 1) printString = '0.12345678' and:[((e at: 2) + (e at: 3)) = (3/10) and: [(e at: 4) = 12 and: [(e at: 4) isInteger]]])
		ifTrue: ['OK ' , (e at: 1) printString , ' | 0.1+0.2 = 3/10 exato | 12.00 -> Integer'] ifFalse: [e printString]].
t value: 'nulo (null::text e null::int)' value: [
	r := ponte query: 'select null::text as obs, null::int as i, '''' as vazio'.
	e := r linha: 1.
	((e at: 1) isNil and: [(e at: 2) isNil and: [(e at: 3) = '']]) ifTrue: ['OK nil, nil e texto vazio distinto de nulo'] ifFalse: [e printString]].
t value: 'booleano, inteiro grande, real' value: [
	e := (ponte query: 'select true, false, 9007199254740993::bigint, 1.5::float8, ''NaN''::float8') linha: 1.
	((e at: 1) == true and: [(e at: 2) == false and: [(e at: 3) = 9007199254740993 and: [(e at: 4) = 1.5 and: [(e at: 5) isNaN]]]])
		ifTrue: ['OK ' , e printString] ifFalse: [e printString]].
t value: 'parametros $1 $2 $3 (texto com apostrofo e barra, inteiro, data)' value: [
	e := (ponte query: 'select $1::text as a, $2::int + 1 as b, $3::date as c, $1 = ''x'' as d' args: {'O''Brien \ ção ''; delete from tabela; --'. 41. Date year: 2026 month: 11 day: 30}) linha: 1.
	((e at: 1) = 'O''Brien \ ção ''; delete from tabela; --' and: [(e at: 2) = 42 and: [(e at: 3) = (Date year: 2026 month: 11 day: 30) and: [(e at: 4) == false]]])
		ifTrue: ['OK ' , e printString] ifFalse: [e printString]].
antes := ponte consultas.
t value: 'UPDATE recusado sem ir ao servidor' value: [
	r := [ponte query: 'UPDATE imperium_s_nao_existe SET obs = ''x'' WHERE id = 1'. 'NAO RECUSOU'] on: (Smalltalk at: #ImperiumPgRecusa) do: [:ex | ex return: 'OK ' , ex messageText].
	(r beginsWith: 'OK') & (ponte consultas = antes) ifTrue: [r] ifFalse: [r]].
t value: 'SELECT ...; DELETE ... recusado' value: [
	[ponte query: 'select 1; delete from imperium_s_nao_existe'. 'NAO RECUSOU'] on: (Smalltalk at: #ImperiumPgRecusa) do: [:ex | ex return: 'OK ' , ex messageText]].
t value: 'outras recusas (CTE com DELETE, SELECT INTO, EXPLAIN ANALYZE DELETE, comentario escondendo DELETE, SET)' value: [ | lista recusou |
	lista := #('with x as (delete from imperium_s_nao_existe returning *) select * from x'
		'select * into tmp_ponte from pg_class'
		'explain analyze delete from imperium_s_nao_existe'
		'/* select */ delete from imperium_s_nao_existe'
		'set default_transaction_read_only = off'
		'select 1 /* sem fim').
	recusou := lista select: [:q | [ponte query: q. false] on: (Smalltalk at: #ImperiumPgRecusa) do: [:ex | ex return: true]].
	recusou size = lista size ifTrue: ['OK ' , lista size printString , ' de ' , lista size printString] ifFalse: [(lista copyWithoutAll: recusou) printString]].
t value: 'nada foi ao servidor nas recusas' value: [ponte consultas = antes ifTrue: ['OK ' , antes printString , ' consultas antes e depois'] ifFalse: [ponte consultas printString]].
t value: 'aceita comentario, ; final e ; dentro de texto' value: [
	r := ponte valor: '-- conta
select '';''::text as p;  '.
	r = ';' ifTrue: ['OK'] ifFalse: [r]].
t value: 'erro de SQL: mensagem curta em uma linha' value: [
	r := [ponte query: 'select coluna_que_nao_existe from pg_class'. 'NAO DEU ERRO']
		on: (Smalltalk at: #ImperiumPgErro) do: [:ex | ex return: ex].
	(r isString not and: [r sqlstate = '42703' and: [(r messageText includes: Character lf) not and: [r messageText size < 160]]])
		ifTrue: ['OK ' , r messageText] ifFalse: [r printString]].
t value: 'segue funcionando depois do erro' value: [(ponte valor: 'select 7') = 7].
t value: 'mais de uma instrucao barrada tambem no servidor (protocolo estendido)' value: [
	r := [ponte conexaoViva. ponte simples: 'select 1; select 2'. 'NAO DEU ERRO'] on: Error do: [:ex | ex return: ex messageText].
	ponte desconectar.
	(r includesSubString: '42601') ifTrue: ['OK ' , r] ifFalse: [r]].
t value: 'tentativa de gravar dentro de SELECT (set_config): recusada pela trava 1 e a sessao continua so leitura' value: [
	r := [ponte query: 'select set_config(''default_transaction_read_only'', ''off'', false)'. 'passou: ' , ponte somenteLeitura]
		on: (Smalltalk at: #ImperiumPgErro) do: [:ex | ex return: ex messageText].
	((r beginsWith: 'Recusado') and: [ponte somenteLeitura = 'on'])
		ifTrue: ['OK ' , r , '; sessao on'] ifFalse: [r]].
t value: 'limite padrao 200 + total + printOn de uma linha' value: [
	r := ponte query: 'select g as n, g * 2 as dobro from generate_series(1, 1000) g'.
	(r size = 200 and: [r truncado and: [r total = 1000 and: [r printString = 'PgResultado 200 linhas x 2 colunas (limite 200 de 1000)']]])
		ifTrue: ['OK ' , r printString] ifFalse: [r printString]].
t value: 'limite por chamada (5) e sem limite (nil)' value: [
	r := ponte query: 'select generate_series(1, 1000)' limite: 5.
	e := ponte query: 'select generate_series(1, 1000)' limite: nil.
	(r size = 5 and: [e size = 1000 and: [e truncado not and: [(r coluna: 1) = #(1 2 3 4 5)]]])
		ifTrue: ['OK ' , r printString , ' | ' , e printString] ifFalse: [r printString , e printString]].
t value: 'SHOW e EXPLAIN' value: [
	r := ponte query: 'show server_version'.
	e := ponte query: 'explain select * from pg_class'.
	(r size = 1 and: [e size >= 1]) ifTrue: ['OK ' , r valor , ' | ' , e printString] ifFalse: [false]].
t value: 'registros, coluna:, soma: e texto' value: [
	r := ponte query: 'select g as num, g * 10 as valor from generate_series(40, 42) g order by g'.
	anota value: (r texto: 5).
	((r coluna: 'num') = #(40 41 42) and: [(r first at: 'num') = 40]) ifTrue: ['OK soma = ' , (r soma: 'valor') printString] ifFalse: [r texto]].
t value: 'tempo medio de 20 consultas pequenas' value: [
	ms := Time millisecondsToRun: [1 to: 20 do: [:i | ponte valor: 'select $1::int + 1' args: {i}]].
	'OK ' , (ms / 20.0 roundTo: 0.01) printString , ' ms por consulta (' , ms printString , ' ms as 20)'].
t value: 'linhas grandes: 844 linhas x 3 colunas sem limite' value: [
	ms := Time millisecondsToRun: [r := ponte query: 'select g, md5(g::text) as h, g * 1.5 as v from generate_series(1, 844) g' limite: nil].
	r size = 844 ifTrue: ['OK ' , r printString , ' em ' , ms printString , ' ms'] ifFalse: [r printString]].
t value: 'fotografia (REPEATABLE READ READ ONLY) compartilhada' value: [
	ponte abrirFotografia.
	r := ponte valor: 'select txid_current_if_assigned() is null and current_setting(''transaction_isolation'') = ''repeatable read'''.
	e := ponte valor: 'select count(*) from pg_class'.
	ponte fecharFotografia.
	(r == true and: [e > 0]) ifTrue: ['OK isolamento repeatable read; pg_class ' , e printString] ifFalse: [r printString]].
t value: 'configuracao inexistente: erro claro' value: [
	r := [(P arquivo: 'C:\nao\existe.env') conectar. 'NAO DEU ERRO'] on: (Smalltalk at: #ImperiumPgErro) do: [:ex | ex return: 'OK ' , ex messageText].
	r].
t value: 'adaptador P3 (Imperium-PonteBanco-P3.st): o roteiro do ImperiumBanco>>conectar e query:args:' value: [ | cls c res d |
	(pasta , '\Imperium-PonteBanco-P3.st') asFileEntry readStreamDo: [:s | s fileIn].
	(Smalltalk at: #ImperiumPonteP3Client) ligar.
	cls := Smalltalk at: #P3Client.
	c := cls new.
	c url: 'psql://usuario:senha@localhost:5432/qualquer'.
	c connect.
	c execute: 'SET default_transaction_read_only = on'.
	c execute: 'SET statement_timeout = ''120s'''.
	res := (c format: 'select $1::int as num, $2::numeric as valor') query: #(42 '1234567.89').
	d := c query: 'select generate_series(1, 300)'.
	c execute: 'START TRANSACTION ISOLATION LEVEL REPEATABLE READ READ ONLY'.
	e := (c query: 'show transaction_isolation') data first first.
	c execute: 'COMMIT'.
	n := c isConnected.
	c close.
	(Smalltalk at: #ImperiumPonteP3Client) desligar.
	(res hasDescriptions and: [res columnNames = #('num' 'valor') and: [(res data first at: 2) printString = '1234567.89'
		and: [d data size = 300 and: [e = 'repeatable read' and: [n and: [c isConnected not]]]]]])
		ifTrue: ['OK url ignorada; ' , res data first printString , '; 300 linhas sem limite; fotografia ' , e] ifFalse: [{res data. d data size. e. n} printString]].
"Defeitos achados pelo agente T (25/12/2026): cada um falhava antes da correção."
t value: 'T5: parametro negativo depois de um menos (10 -$1 com -5) da 15, sem virar comentario' value: [
	r := ponte valor: 'select 10 -$1' args: {-5}.
	r = 15 ifTrue: ['OK 15'] ifFalse: [r printString]].
t value: 'T5: parametro negativo nao faz o resto da linha sumir (contrabando)' value: [
	r := ponte query: 'select 1 -$1 as a, ''z'' as b' args: {-2}.
	(r colunas asArray = #('a' 'b') and: [(r first at: 'a') = 3]) ifTrue: ['OK ' , r colunas printString] ifFalse: [r colunas printString]].
t value: 'T6: funcoes com efeito recusadas antes do servidor (so preparar:, nada e executado)' value: [ | lista passou |
	lista := #('select pg_terminate_backend(0)' 'select pg_cancel_backend(0)' 'select pg_advisory_lock(1)' 'select pg_reload_conf()'
		'select pg_catalog.pg_terminate_backend(0)' 'select "pg_terminate_backend"(0)' 'select pg_try_advisory_xact_lock(1)'
		'select query_to_xml(''select 1'', true, true, '''')' 'select lo_unlink(1)' 'select setval(''s'', 1)' 'select * from pg_ls_dir(''.'')').
	passou := lista reject: [:q | [ponte preparar: q args: #(). false] on: (Smalltalk at: #ImperiumPgRecusa) do: [:ex | ex return: true]].
	passou isEmpty ifTrue: ['OK ' , lista size printString , ' recusadas'] ifFalse: ['passaram: ' , passou printString]].
t value: 'T6: consulta comum com nome parecido continua aceita (coluna pg_lsn, funcao lower)' value: [
	r := ponte valor: 'select lower(''A'') || count(*)::text from pg_namespace where nspname = ''pg_terminate_backend'''.
	r = 'a0' ifTrue: ['OK ' , r] ifFalse: [r printString]].
t value: 'T8: WITH ... DELETE/UPDATE e EXPLAIN ANALYZE WITH ... DML recusados antes do servidor' value: [ | lista passou |
	lista := #('with a as (select 1) delete from imperium_s_nao_existe' 'with a as (select 1) update imperium_s_nao_existe set a = 1'
		'explain analyze with a as (select 1) delete from imperium_s_nao_existe'
		'explain analyze with a as (select 1) insert into imperium_s_nao_existe select 1').
	passou := lista reject: [:q | [ponte preparar: q args: #(). false] on: (Smalltalk at: #ImperiumPgRecusa) do: [:ex | ex return: true]].
	passou isEmpty ifTrue: ['OK ' , lista size printString , ' recusadas'] ifFalse: ['passaram: ' , passou printString]].
t value: 'tratador de ImperiumPgErro consulta o banco de novo sem travar (mutex solto antes do erro)' value: [ | t0 |
	t0 := Time millisecondClockValue.
	r := [ponte valor: 'select coluna_que_nao_existe_s'] on: (Smalltalk at: #ImperiumPgErro) do: [:ex | ex return: (ponte valor: 'select 42')].
	(r = 42 and: [Time millisecondClockValue - t0 < 10000]) ifTrue: ['OK 42 em ' , (Time millisecondClockValue - t0) printString , ' ms'] ifFalse: [r printString]].
ponte desconectar.
anota value: ''.
anota value: 'RESUMO: ' , ok printString , ' OK / ' , falhas printString , ' falha(s)'.
