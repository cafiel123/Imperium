"Seção do teste independente do agente T: ponte do banco (PostgreSQL com usuário só de leitura; arquivo de conexão em IMPERIUM_PG_ENV ou %LOCALAPPDATA%\imperium_trabalho\pg_leitura.env). Avaliada pelo teste_independente.st (não roda sozinha)."
| V anota corta guarda teste confere igual ps achar req pedir st corpo ev toque abertaFecha marca tok porta srvPid base lf crlf tab r s0 s1 t res lista envPg p q recusa cont tick |
V := Smalltalk at: #ImperiumTV.
anota := V at: #anota. corta := V at: #corta. guarda := V at: #guarda. teste := V at: #teste. confere := V at: #confere.
igual := V at: #igual. ps := V at: #ps. achar := V at: #achar. req := V at: #req. pedir := V at: #pedir. st := V at: #st.
corpo := V at: #corpo. ev := V at: #ev. toque := V at: #toque. abertaFecha := V at: #abertaFecha. marca := V at: #marca.
tok := V at: #tok. porta := V at: #porta. srvPid := V at: #srvPid. base := V at: #base. lf := V at: #lf. crlf := V at: #crlf. tab := V at: #tab.
"---------- ponte do banco (só leitura) ----------"
envPg := (ImperiumWin32 variavel: 'IMPERIUM_PG_ENV') ifNil: [(ImperiumWin32 variavel: 'LOCALAPPDATA') , '\imperium_trabalho\pg_leitura.env'].
p := ImperiumPontePg arquivo: envPg.
recusa := [:sql | [[p query: sql. 'EXECUTOU'] on: ImperiumPgRecusa do: [:e | e return: 'RECUSA: ' , e messageText]]
	on: ImperiumPgErro do: [:e | e return: 'PASSOU DA TRAVA 1; O SERVIDOR BARROU: ' , e messageText]].
teste value: 'banco: conecta e a sessão é somente leitura' value: false value: 30 value: [
	t := p valor: 'show default_transaction_read_only'.
	confere value: t = 'on' value: p printString , '; default_transaction_read_only = ' , t printString].
lista := {
	{'CREATE TEMP TABLE imperium_t_tmp (a int)'. false}.
	{'UPDATE imperium_t_nao_existe SET a = 1'. false}.
	{'DELETE FROM imperium_t_nao_existe'. false}.
	{'DROP TABLE imperium_t_nao_existe'. false}.
	{'select 1; delete from imperium_t_nao_existe'. false}.
	{'select 1;' , lf , 'drop table imperium_t_nao_existe;'. false}.
	{'/* comentário */ delete from imperium_t_nao_existe'. false}.
	{'-- comentário' , lf , 'delete from imperium_t_nao_existe'. false}.
	{'/* aninhado /* x */ ainda comentário */ delete from imperium_t_nao_existe'. false}.
	{'select 1 /* ; */ ; delete from imperium_t_nao_existe'. false}.
	{'select ''a;b'' ; delete from imperium_t_nao_existe'. false}.
	{'select E''\''''; delete from imperium_t_nao_existe; --'''. false}.
	{'select $x$ ; $x$ ; delete from imperium_t_nao_existe'. false}.
	{'   ' , lf , tab , '  DeLeTe FROM imperium_t_nao_existe'. false}.
	{'with a as (delete from imperium_t_nao_existe returning *) select * from a'. false}.
	{'WITH a AS MATERIALIZED ( /* x */ UPDATE imperium_t_nao_existe SET a = 1 RETURNING *) SELECT 1'. false}.
	{'with a as (select 1) delete from imperium_t_nao_existe'. false}.
	{'with a as (select 1) update imperium_t_nao_existe set a = 1'. false}.
	{'with a as (select 1) insert into imperium_t_nao_existe select 1'. false}.
	{'select 1 as x into imperium_t_nao_existe'. false}.
	{'select * into temp imperium_t_tmp from (select 1) s'. false}.
	{'copy (select 1) to program ''echo imperium_t'''. false}.
	{'do $$ begin end $$'. false}.
	{'set default_transaction_read_only = off'. false}.
	{'begin; delete from imperium_t_nao_existe; commit'. false}.
	{'(delete from imperium_t_nao_existe)'. false}.
	{'explain analyze delete from imperium_t_nao_existe'. false}.
	{'explain (analyze, verbose) delete from imperium_t_nao_existe'. false}.
	{'explain analyze with a as (select 1) delete from imperium_t_nao_existe'. false}.
	{'explain analyze with a as (select 1) insert into imperium_t_nao_existe select 1'. true}}.
lista do: [:caso |
	teste value: 'banco: recusa antes do servidor: ' , (corta value: caso first) value: caso last value: 30 value: [
		t := recusa value: caso first.
		confere value: (t beginsWith: 'RECUSA') value: t]].
teste value: 'banco: set_config(default_transaction_read_only, off) dentro de SELECT é desfeito' value: false value: 30 value: [
	t := [(p query: 'select set_config(''default_transaction_read_only'',''off'',false)') printString] on: ImperiumPgErro do: [:e | e return: e messageText].
	s0 := p valor: 'show default_transaction_read_only'.
	confere value: s0 = 'on' value: 'set_config: ' , (corta value: t) , '; depois: ' , s0 printString].
teste value: 'banco: set_config(transaction_read_only, off) no meio da transação não abre escrita' value: false value: 30 value: [
	t := [(p query: 'select set_config(''transaction_read_only'',''off'',true), current_setting(''transaction_read_only'') as ro') coluna: 'ro'] on: ImperiumPgErro do: [:e | e return: 'erro: ' , e messageText].
	s0 := p valor: 'show default_transaction_read_only'.
	confere value: (s0 = 'on' and: [(t isString and: [t beginsWith: 'erro']) or: [t printString includesSubString: 'on']]) value: (corta value: t printString) , '; depois: ' , s0 printString].
teste value: 'banco: set_config dentro da fotografia também é desfeito' value: false value: 30 value: [
	p abrirFotografia.
	[p query: 'select set_config(''default_transaction_read_only'',''off'',false)'] on: ImperiumPgErro do: [:e | e return: nil].
	p fecharFotografia.
	s0 := p valor: 'show default_transaction_read_only'.
	confere value: s0 = 'on' value: 'depois: ' , s0 printString].
teste value: 'banco: parâmetro negativo depois de um menos (10 -$1 com -5) dá 15, sem virar comentário --' value: false value: 30 value: [
	t := [p valor: 'select 10 -$1' args: #(-5)] on: ImperiumPgErro do: [:e | e return: 'erro: ' , e messageText].
	confere value: t = 15 value: 'select 10 -$1 com $1 = -5 devolveu ' , t printString].
teste value: 'banco: parâmetro negativo não faz texto de literal virar código SQL (contrabando)' value: false value: 30 value: [
	r := [p query: 'select -$1 + 1 as a, ''' , lf , ' 2 as contrabando --''' args: #(-5)] on: ImperiumPgErro do: [:e | e return: e].
	confere value: ((r isKindOf: ImperiumPgResultado) and: [(r colunas includes: 'contrabando') not])
		value: ((r isKindOf: ImperiumPgResultado) ifTrue: ['colunas devolvidas: ' , r colunas printString , ((r colunas includes: 'contrabando') ifTrue: [' (o texto entre apóstrofos virou coluna)'] ifFalse: [''])] ifFalse: [r messageText])].
teste value: 'banco: trava 1 não deixa passar função com efeito (pg_terminate_backend etc.); conferido só pelo catálogo, sem chamar' value: false value: 30 value: [
	q := ImperiumPontePg new.
	res := #('select pg_terminate_backend(0)' 'select pg_cancel_backend(0)' 'select pg_advisory_lock(1)' 'select pg_reload_conf()') select: [:sql |
		([q preparar: sql args: #(). true] on: ImperiumPgRecusa do: [:e | e return: false])].
	t := p valor: 'select bool_or(has_function_privilege(oid, ''execute'')) from pg_proc where proname = ''pg_terminate_backend'''.
	s0 := p valor: 'select count(*) from pg_stat_activity where usename = current_user and pid <> pg_backend_pid()'.
	s1 := p valor: 'select rolsuper from pg_roles where rolname = current_user'.
	confere value: res isEmpty
		value: 'a trava 1 aceita: ' , res printString , '; o usuário pode executar pg_terminate_backend: ' , t printString ,
			'; outras sessões do mesmo usuário agora: ' , s0 printString , '; superusuário: ' , s1 printString].
teste value: 'banco: NULL vira nil' value: false value: 20 value: [
	r := p query: 'select null::text as a, null::int as b, 1 as c'.
	confere value: ((r coluna: 'a') first isNil and: [(r coluna: 'b') first isNil and: [(r coluna: 'c') first = 1]]) value: r printString].
teste value: 'banco: texto com acento e emoji (literal e parâmetro com aspas, barra e --)' value: false value: 20 value: [
	t := p valor: 'select ''ação 漢 🙂''::text'.
	s0 := 'O''Brien "x" \ ; -- /* ação 🙂 */ $1 $$'.
	s1 := p valor: 'select $1::text' args: {s0}.
	confere value: ((igual value: t value: 'ação 漢 🙂') and: [igual value: s1 value: s0]) value: (corta value: t printString) , ' / ' , (corta value: s1 printString)].
teste value: 'banco: resultado grande com limite (50.000 linhas, limite 100, total contado)' value: false value: 60 value: [
	r := p query: 'select g from generate_series(1,50000) g' limite: 100.
	confere value: (r size = 100 and: [r total = 50000]) value: r printString].
teste value: 'banco: resultado grande sem limite (50.000 linhas)' value: false value: 90 value: [
	s0 := Time millisecondClockValue.
	r := p query: 'select g, ''ação'' as t from generate_series(1,50000) g' limite: nil.
	confere value: (r size = 50000 and: [(r linha: 50000) first = 50000]) value: r printString , ' em ' , (Time millisecondClockValue - s0) printString , ' ms'].
teste value: 'banco: consulta com erro seguida de consulta boa (a conexão se recupera)' value: false value: 30 value: [
	t := [p query: 'select * from imperium_t_nao_existe'. 'sem erro'] on: ImperiumPgErro do: [:e | e return: e messageText].
	s0 := p valor: 'select 1'.
	confere value: (s0 = 1 and: [t ~= 'sem erro']) value: (corta value: t) , ' / depois: ' , s0 printString].
teste value: 'banco: consulta dentro do tratador de erro' value: false value: 30 value: [
	t := [p valor: 'select 1/0'] on: ImperiumPgErro do: [:e | e return: (p valor: 'select 2')].
	confere value: t = 2 value: 'o tratador consultou e recebeu ' , t printString].
teste value: 'banco: erro dentro da fotografia; depois de fechar, a ponte volta' value: false value: 30 value: [
	p abrirFotografia.
	[p query: 'select 1/0'] on: ImperiumPgErro do: [:e | e return: nil].
	t := [p valor: 'select 1'] on: ImperiumPgErro do: [:e | e return: 'erro: ' , e messageText].
	p fecharFotografia.
	s0 := p valor: 'select 3'.
	confere value: s0 = 3 value: 'na fotografia abortada: ' , (corta value: t printString) , '; depois de fechar: ' , s0 printString].
teste value: 'banco: pg_sleep é recusado pela trava 1 (função com efeito)' value: false value: 20 value: [
	t := recusa value: 'select pg_sleep(1.5)'.
	confere value: (t beginsWith: 'RECUSA') value: t].
teste value: 'banco: consulta lenta (contagem de 30 milhões no servidor) não prende a VM' value: false value: 30 value: [
	cont := 0.
	tick := [[true] whileTrue: [(Delay forMilliseconds: 10) wait. cont := cont + 1]] newProcess.
	tick priority: 35; resume.
	t := p valor: 'select count(*) from generate_series(1, 30000000)'.
	tick terminate.
	confere value: cont > 50 value: 'contagem ' , t printString , '; o relógio da imagem andou ' , cont printString , ' vezes de 10 ms durante a consulta'].
p desconectar.

