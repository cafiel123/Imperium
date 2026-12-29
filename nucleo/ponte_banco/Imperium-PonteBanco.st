'Imperium-PonteBanco: ponte do Cuis 7.8 a QUALQUER PostgreSQL pela libpq (FFI), somente leitura. Agente B, 25/12/2026.'!

"Cuis sem iniciais de autor abre uma janela de pergunta ao criar classe: define antes (o involucro ja faz; aqui fica para uso fora dele)."
(Utilities authorInitialsPerSe isNil or: [Utilities authorInitialsPerSe isEmpty])
	ifTrue: [Utilities setAuthorName: 'Ponte Pg' initials: 'pg']!

Feature require: 'FFI'!

Object subclass: #ImperiumLibPq
	instanceVariableNames: ''
	classVariableNames: 'Pasta'
	poolDictionaries: ''
	category: 'Imperium-PonteBanco'!

ImperiumLibPq comment: 'Chamadas FFI a libpq.dll e a kernel32.dll (lado de classe). A pasta da libpq (configuracao LIBPQ_DIR, variavel de ambiente LIBPQ_DIR ou a versao mais nova em Program Files\PostgreSQL) entra no caminho de DLL (SetDllDirectoryA) antes da primeira chamada, para as DLLs dependentes carregarem.'!

Error subclass: #ImperiumPgErro
	instanceVariableNames: 'sqlstate posicao'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-PonteBanco'!

ImperiumPgErro comment: 'Erro do PostgreSQL ou da conexao. messageText em uma linha: PostgreSQL <sqlstate>: <mensagem> (posicao n).'!

ImperiumPgErro subclass: #ImperiumPgRecusa
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-PonteBanco'!

ImperiumPgRecusa comment: 'Instrucao recusada pela ponte ANTES de ir ao servidor: nao e consulta (so SELECT, WITH, SHOW, EXPLAIN) ou tem mais de uma instrucao.'!

Fraction subclass: #ImperiumDecimal
	instanceVariableNames: 'escala'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-PonteBanco'!

ImperiumDecimal comment: 'numeric do PostgreSQL: fracao exata (reduzida) que se imprime com as casas do banco (1234567.89). Inteiro exato vira Integer. Conta com ele da Fraction comum; ImperiumDecimal de: x escala: n reembrulha.'!

Object subclass: #ImperiumPgResultado
	instanceVariableNames: 'colunas tipos linhas truncado total limite sql milissegundos'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-PonteBanco'!

ImperiumPgResultado comment: 'Resultado de uma consulta: colunas (nomes), tipos (OID), linhas (Array de Arrays, valores ja convertidos), truncado/total quando passou do limite. registros = Array de OrderedDictionary. texto = tabela curta separada por TAB.'!

Object subclass: #ImperiumPontePg
	instanceVariableNames: 'arquivo conexao geracao limitePadrao contarTotal mutex consultas ultimaDuracao usuario host porta banco versaoServidor deslocamento transacaoExterna'
	classVariableNames: 'ArquivoConfiguracao Default Geracao'
	poolDictionaries: ''
	category: 'Imperium-PonteBanco'!

ImperiumPontePg comment: 'Conexao somente leitura a um PostgreSQL pela libpq. query: devolve ImperiumPgResultado (limite padrao 200 linhas). Recusa o que nao for SELECT/WITH/SHOW/EXPLAIN e mais de uma instrucao. Configuracao (servidor, porta, banco, usuario, senha) num arquivo CHAVE=valor fora do fonte (PGHOST, PGPORT, PGDATABASE, PGUSER, PGPASSWORD...), lido na hora de conectar e nunca guardado; sem arquivo, valem as variaveis PG* do ambiente e o pgpass da libpq. Cada consulta: BEGIN READ ONLY, cursor, FETCH limite+1, ROLLBACK.'!


"======================== ImperiumLibPq: FFI ========================"!

!ImperiumLibPq class methodsFor: 'ffi kernel32'!
setDllDirectory: caminho
	<cdecl: long 'SetDllDirectoryA' (char*) module: 'kernel32.dll'>
	^ self externalCallFailed! !

!ImperiumLibPq class methodsFor: 'ffi kernel32'!
getEnv: nome buffer: buf tamanho: n
	<cdecl: ulong 'GetEnvironmentVariableA' (char* char* ulong) module: 'kernel32.dll'>
	^ self externalCallFailed! !

!ImperiumLibPq class methodsFor: 'ffi libpq'!
libVersion
	<cdecl: long 'PQlibVersion' () module: 'libpq.dll'>
	^ self externalCallFailed! !

!ImperiumLibPq class methodsFor: 'ffi libpq'!
connectdb: info
	<cdecl: void* 'PQconnectdb' (char*) module: 'libpq.dll'>
	^ self externalCallFailed! !

!ImperiumLibPq class methodsFor: 'ffi libpq'!
status: c
	<cdecl: long 'PQstatus' (void*) module: 'libpq.dll'>
	^ self externalCallFailed! !

!ImperiumLibPq class methodsFor: 'ffi libpq'!
errorMessage: c
	<cdecl: char* 'PQerrorMessage' (void*) module: 'libpq.dll'>
	^ self externalCallFailed! !

!ImperiumLibPq class methodsFor: 'ffi libpq'!
finish: c
	<cdecl: void 'PQfinish' (void*) module: 'libpq.dll'>
	^ self externalCallFailed! !

!ImperiumLibPq class methodsFor: 'ffi libpq'!
serverVersion: c
	<cdecl: long 'PQserverVersion' (void*) module: 'libpq.dll'>
	^ self externalCallFailed! !

!ImperiumLibPq class methodsFor: 'ffi libpq'!
user: c
	<cdecl: char* 'PQuser' (void*) module: 'libpq.dll'>
	^ self externalCallFailed! !

!ImperiumLibPq class methodsFor: 'ffi libpq'!
host: c
	<cdecl: char* 'PQhost' (void*) module: 'libpq.dll'>
	^ self externalCallFailed! !

!ImperiumLibPq class methodsFor: 'ffi libpq'!
port: c
	<cdecl: char* 'PQport' (void*) module: 'libpq.dll'>
	^ self externalCallFailed! !

!ImperiumLibPq class methodsFor: 'ffi libpq'!
db: c
	<cdecl: char* 'PQdb' (void*) module: 'libpq.dll'>
	^ self externalCallFailed! !

!ImperiumLibPq class methodsFor: 'ffi libpq'!
sendQueryParams: c comando: sql n: n tipos: t valores: v tamanhos: l formatos: f formatoResultado: r
	<cdecl: long 'PQsendQueryParams' (void* char* long void* void* void* void* long) module: 'libpq.dll'>
	^ self externalCallFailed! !

!ImperiumLibPq class methodsFor: 'ffi libpq'!
consumeInput: c
	<cdecl: long 'PQconsumeInput' (void*) module: 'libpq.dll'>
	^ self externalCallFailed! !

!ImperiumLibPq class methodsFor: 'ffi libpq'!
isBusy: c
	<cdecl: long 'PQisBusy' (void*) module: 'libpq.dll'>
	^ self externalCallFailed! !

!ImperiumLibPq class methodsFor: 'ffi libpq'!
getResult: c
	<cdecl: void* 'PQgetResult' (void*) module: 'libpq.dll'>
	^ self externalCallFailed! !

!ImperiumLibPq class methodsFor: 'ffi libpq'!
resultStatus: r
	<cdecl: long 'PQresultStatus' (void*) module: 'libpq.dll'>
	^ self externalCallFailed! !

!ImperiumLibPq class methodsFor: 'ffi libpq'!
resultErrorMessage: r
	<cdecl: char* 'PQresultErrorMessage' (void*) module: 'libpq.dll'>
	^ self externalCallFailed! !

!ImperiumLibPq class methodsFor: 'ffi libpq'!
resultErrorField: r codigo: n
	"Devolve ponteiro (void*): o campo pode ser NULL, e char* NULL derruba a VM."
	<cdecl: void* 'PQresultErrorField' (void* long) module: 'libpq.dll'>
	^ self externalCallFailed! !

!ImperiumLibPq class methodsFor: 'ffi libpq'!
ntuples: r
	<cdecl: long 'PQntuples' (void*) module: 'libpq.dll'>
	^ self externalCallFailed! !

!ImperiumLibPq class methodsFor: 'ffi libpq'!
nfields: r
	<cdecl: long 'PQnfields' (void*) module: 'libpq.dll'>
	^ self externalCallFailed! !

!ImperiumLibPq class methodsFor: 'ffi libpq'!
fname: r coluna: j
	<cdecl: char* 'PQfname' (void* long) module: 'libpq.dll'>
	^ self externalCallFailed! !

!ImperiumLibPq class methodsFor: 'ffi libpq'!
ftype: r coluna: j
	<cdecl: ulong 'PQftype' (void* long) module: 'libpq.dll'>
	^ self externalCallFailed! !

!ImperiumLibPq class methodsFor: 'ffi libpq'!
getvalue: r linha: i coluna: j
	<cdecl: char* 'PQgetvalue' (void* long long) module: 'libpq.dll'>
	^ self externalCallFailed! !

!ImperiumLibPq class methodsFor: 'ffi libpq'!
getisnull: r linha: i coluna: j
	<cdecl: long 'PQgetisnull' (void* long long) module: 'libpq.dll'>
	^ self externalCallFailed! !

!ImperiumLibPq class methodsFor: 'ffi libpq'!
cmdTuples: r
	<cdecl: char* 'PQcmdTuples' (void*) module: 'libpq.dll'>
	^ self externalCallFailed! !

!ImperiumLibPq class methodsFor: 'ffi libpq'!
clear: r
	<cdecl: void 'PQclear' (void*) module: 'libpq.dll'>
	^ self externalCallFailed! !

!ImperiumLibPq class methodsFor: 'pasta'!
pasta
	"Pasta da libpq.dll: a indicada (pasta:), a da variavel de ambiente LIBPQ_DIR ou a versao mais nova em Program Files\PostgreSQL."
	^ Pasta ifNil: [Pasta := (self variavel: 'LIBPQ_DIR') ifNil: [self acharPasta]]! !

!ImperiumLibPq class methodsFor: 'pasta'!
pasta: caminho
	Pasta := caminho! !

!ImperiumLibPq class methodsFor: 'pasta'!
acharPasta
	| raiz |
	raiz := (self variavel: 'ProgramFiles') ifNil: ['C:\Program Files'].
	#('20' '19' '18' '17' '16' '15' '14' '13' '12') do: [:v | | p |
		p := raiz , '\PostgreSQL\' , v , '\bin'.
		(p , '\libpq.dll') asFileEntry exists ifTrue: [^ p]].
	^ nil! !

!ImperiumLibPq class methodsFor: 'pasta'!
preparar
	"Poe a pasta da libpq no caminho de DLL do processo (precisa a cada processo; e barato)."
	| p |
	p := self pasta.
	p isNil ifTrue: [^ ImperiumPgErro new signal: 'libpq.dll nao encontrada; indique LIBPQ_DIR na configuracao ou ImperiumLibPq pasta: ''...\bin'''].
	self setDllDirectory: (self cString: p).
	^ p! !

!ImperiumLibPq class methodsFor: 'apoio'!
cString: umTexto
	"Bytes UTF-8 terminados em zero, para argumento char*."
	^ umTexto asUtf8Bytes , #[0]! !

!ImperiumLibPq class methodsFor: 'apoio'!
nulo: ptr
	^ ptr isNil or: [ptr isNull]! !

!ImperiumLibPq class methodsFor: 'apoio'!
texto: bytesC
	"char* devolvido pela libpq (bytes UTF-8 num String) -> String se ASCII, UnicodeString se nao (String fromUtf8Bytes: descarta o que passa de Latin-1)."
	bytesC isNil ifTrue: [^ ''].
	(String isAscii: bytesC) ifTrue: [^ bytesC].
	^ UnicodeString fromUtf8Bytes: bytesC asByteArray! !

!ImperiumLibPq class methodsFor: 'apoio'!
variavel: nome
	"Variavel de ambiente do processo (GetEnvironmentVariableA); nil se nao existe."
	| buf n |
	buf := ByteArray new: 4096.
	n := self getEnv: (self cString: nome) buffer: buf tamanho: 4096.
	(n = 0 or: [n >= 4096]) ifTrue: [^ nil].
	^ (buf copyFrom: 1 to: n) asString! !

!ImperiumLibPq class methodsFor: 'apoio'!
versao
	"Versao da libpq (ex. 160015)."
	self preparar.
	^ self libVersion! !


"======================== ImperiumPgErro ========================"!

!ImperiumPgErro methodsFor: 'acesso'!
sqlstate
	^ sqlstate ifNil: ['']! !

!ImperiumPgErro methodsFor: 'acesso'!
sqlstate: s
	sqlstate := s! !

!ImperiumPgErro methodsFor: 'acesso'!
posicao
	^ posicao! !

!ImperiumPgErro methodsFor: 'acesso'!
posicao: p
	posicao := p! !

!ImperiumPgErro methodsFor: 'acesso'!
isResumable
	^ false! !


"======================== ImperiumDecimal ========================"!

!ImperiumDecimal class methodsFor: 'criacao'!
numerador: n denominador: d escala: e
	| g a b |
	g := n gcd: d.
	a := n // g.
	b := d // g.
	b < 0 ifTrue: [a := a negated. b := b negated].
	b = 1 ifTrue: [^ a].
	^ (self numerator: a denominator: b) escala: e; yourself! !

!ImperiumDecimal class methodsFor: 'criacao'!
de: umNumero escala: e
	"Reembrulha o resultado de uma conta (Fraction comum) para imprimir com e casas."
	umNumero isInteger ifTrue: [^ umNumero].
	umNumero isFraction ifTrue: [^ self numerador: umNumero numerator denominador: umNumero denominator escala: e].
	^ umNumero! !

!ImperiumDecimal class methodsFor: 'criacao'!
lerTexto: s
	"Texto numeric do PostgreSQL (sem expoente): -123.4500 -> ImperiumDecimal de escala 4; 12 -> Integer."
	| neg t p ip fp n |
	s = 'NaN' ifTrue: [^ Float nan].
	s = 'Infinity' ifTrue: [^ Float infinity].
	s = '-Infinity' ifTrue: [^ Float infinity negated].
	neg := s notEmpty and: [s first = $-].
	t := neg ifTrue: [s copyFrom: 2 to: s size] ifFalse: [s].
	p := t indexOf: $..
	p = 0 ifTrue: [n := t asNumber. ^ neg ifTrue: [n negated] ifFalse: [n]].
	ip := t copyFrom: 1 to: p - 1.
	fp := t copyFrom: p + 1 to: t size.
	n := (ip , fp) asNumber.
	neg ifTrue: [n := n negated].
	^ self numerador: n denominador: (10 raisedTo: fp size) escala: fp size! !

!ImperiumDecimal methodsFor: 'acesso'!
escala
	^ escala! !

!ImperiumDecimal methodsFor: 'acesso'!
escala: e
	escala := e! !

!ImperiumDecimal methodsFor: 'impressao'!
printOn: aStream
	escala isNil ifTrue: [^ super printOn: aStream].
	self printOn: aStream fractionDigits: escala! !

!ImperiumDecimal methodsFor: 'impressao'!
printOn: aStream base: b
	(escala isNil or: [b ~= 10]) ifTrue: [^ super printOn: aStream base: b].
	self printOn: aStream fractionDigits: escala! !

!ImperiumDecimal methodsFor: 'impressao'!
storeOn: aStream
	"Em Array e em texto: 1234567.89 (nao 123456789/100)."
	self printOn: aStream! !

!ImperiumDecimal methodsFor: 'impressao'!
printString
	^ String streamContents: [:s | self printOn: s]! !


"======================== ImperiumPgResultado ========================"!

!ImperiumPgResultado class methodsFor: 'criacao'!
colunas: c tipos: t linhas: l truncado: tr total: n
	^ self basicNew setColunas: c tipos: t linhas: l truncado: tr total: n! !

!ImperiumPgResultado class methodsFor: 'apoio'!
celula: v
	"Texto curto de um valor, para a tabela em texto."
	| s |
	v isNil ifTrue: [^ 'NULL'].
	(v isKindOf: Date) ifTrue: [^ ImperiumPontePg isoData: v].
	(v isKindOf: DateAndTime) ifTrue: [^ ImperiumPontePg isoMomento: v].
	s := v isString ifTrue: [v] ifFalse: [v printString].
	s := s copyReplaceAll: (String with: Character tab) with: ' '.
	s := s copyReplaceAll: (String with: Character cr) with: ' '.
	s := s copyReplaceAll: (String with: Character lf) with: ' '.
	s size > 80 ifTrue: [s := (s copyFrom: 1 to: 77) , '...'].
	^ s! !

!ImperiumPgResultado methodsFor: 'privado'!
setColunas: c tipos: t linhas: l truncado: tr total: n
	colunas := c. tipos := t. linhas := l. truncado := tr. total := n! !

!ImperiumPgResultado methodsFor: 'acesso'!
colunas
	^ colunas! !

!ImperiumPgResultado methodsFor: 'acesso'!
tipos
	"OID do tipo de cada coluna (23 int4, 1700 numeric, 1082 date, 25 text...)."
	^ tipos! !

!ImperiumPgResultado methodsFor: 'acesso'!
linhas
	^ linhas! !

!ImperiumPgResultado methodsFor: 'acesso'!
truncado
	"true quando o banco tinha mais linhas que o limite."
	^ truncado! !

!ImperiumPgResultado methodsFor: 'acesso'!
total
	"Linhas que a consulta daria sem limite (nil se nao foi contado)."
	^ total! !

!ImperiumPgResultado methodsFor: 'acesso'!
limite
	^ limite! !

!ImperiumPgResultado methodsFor: 'acesso'!
limite: n
	limite := n! !

!ImperiumPgResultado methodsFor: 'acesso'!
sql
	^ sql! !

!ImperiumPgResultado methodsFor: 'acesso'!
sql: s
	sql := s! !

!ImperiumPgResultado methodsFor: 'acesso'!
milissegundos
	^ milissegundos! !

!ImperiumPgResultado methodsFor: 'acesso'!
milissegundos: n
	milissegundos := n! !

!ImperiumPgResultado methodsFor: 'acesso'!
size
	^ linhas size! !

!ImperiumPgResultado methodsFor: 'acesso'!
isEmpty
	^ linhas isEmpty! !

!ImperiumPgResultado methodsFor: 'acesso'!
notEmpty
	^ linhas notEmpty! !

!ImperiumPgResultado methodsFor: 'acesso'!
numeroDeColunas
	^ colunas size! !

!ImperiumPgResultado methodsFor: 'acesso'!
indiceDe: nomeOuIndice
	nomeOuIndice isInteger ifTrue: [^ nomeOuIndice].
	^ colunas indexOf: nomeOuIndice ifAbsent: [ImperiumPgErro new signal: 'coluna inexistente: ' , nomeOuIndice printString]! !

!ImperiumPgResultado methodsFor: 'acesso'!
linha: i
	"Array de valores da linha i."
	^ linhas at: i! !

!ImperiumPgResultado methodsFor: 'acesso'!
at: i
	"Registro i (OrderedDictionary coluna -> valor)."
	^ self registro: (linhas at: i)! !

!ImperiumPgResultado methodsFor: 'acesso'!
first
	^ self at: 1! !

!ImperiumPgResultado methodsFor: 'acesso'!
valor
	"Primeiro valor da primeira linha (consulta de um numero so)."
	linhas isEmpty ifTrue: [^ nil].
	^ linhas first first! !

!ImperiumPgResultado methodsFor: 'acesso'!
coluna: nomeOuIndice
	| j |
	j := self indiceDe: nomeOuIndice.
	^ linhas collect: [:l | l at: j]! !

!ImperiumPgResultado methodsFor: 'acesso'!
registros
	^ linhas collect: [:l | self registro: l]! !

!ImperiumPgResultado methodsFor: 'acesso'!
registro: umaLinha
	| d |
	d := OrderedDictionary new.
	colunas with: umaLinha do: [:c :v | d at: c put: v].
	^ d! !

!ImperiumPgResultado methodsFor: 'enumeracao'!
do: umBloco
	"Percorre os registros (OrderedDictionary)."
	linhas do: [:l | umBloco value: (self registro: l)]! !

!ImperiumPgResultado methodsFor: 'enumeracao'!
collect: umBloco
	^ linhas collect: [:l | umBloco value: (self registro: l)]! !

!ImperiumPgResultado methodsFor: 'enumeracao'!
select: umBloco
	^ self registros select: umBloco! !

!ImperiumPgResultado methodsFor: 'enumeracao'!
detect: umBloco ifNone: outro
	^ self registros detect: umBloco ifNone: outro! !

!ImperiumPgResultado methodsFor: 'contas'!
soma: nomeOuIndice
	"Soma exata da coluna (nulos fora); decimais voltam com a maior escala."
	| vs s e |
	vs := (self coluna: nomeOuIndice) reject: [:v | v isNil].
	s := vs inject: 0 into: [:a :b | a + b].
	e := vs inject: 0 into: [:a :b | (b isKindOf: ImperiumDecimal) ifTrue: [a max: b escala] ifFalse: [a]].
	^ ImperiumDecimal de: s escala: e! !

!ImperiumPgResultado methodsFor: 'texto'!
texto
	^ self texto: 20! !

!ImperiumPgResultado methodsFor: 'texto'!
texto: n
	"Cabecalho + ate n linhas separadas por TAB (celula longa cortada em 80)."
	| partes tab nl |
	tab := String with: Character tab.
	nl := String with: Character lf.
	partes := OrderedCollection new.
	colunas do: [:c | partes add: c] separatedBy: [partes add: tab].
	(linhas copyFrom: 1 to: (n min: linhas size)) do: [:l |
		partes add: nl.
		l do: [:v | partes add: (self class celula: v)] separatedBy: [partes add: tab]].
	linhas size > n ifTrue: [partes add: nl; add: '... mais ' , (linhas size - n) printString , ' linhas'].
	truncado ifTrue: [partes add: nl; add: '[limite ' , limite printString , (total isNil ifTrue: [''] ifFalse: ['; a consulta daria ' , total printString]) , ']'].
	^ partes inject: '' into: [:a :b | a , b]! !

!ImperiumPgResultado methodsFor: 'impressao'!
printOn: aStream
	aStream nextPutAll: 'PgResultado '; print: linhas size;
		nextPutAll: (linhas size = 1 ifTrue: [' linha x '] ifFalse: [' linhas x ']);
		print: colunas size;
		nextPutAll: (colunas size = 1 ifTrue: [' coluna'] ifFalse: [' colunas']).
	truncado ifTrue: [
		aStream nextPutAll: ' (limite '; print: limite.
		total notNil ifTrue: [aStream nextPutAll: ' de '; print: total].
		aStream nextPutAll: ')']! !


"======================== ImperiumPontePg: classe ========================"!

!ImperiumPontePg class methodsFor: 'instancia'!
default
	"Conexao de uso geral, com a configuracao da classe."
	^ Default ifNil: [Default := self new]! !

!ImperiumPontePg class methodsFor: 'instancia'!
new
	^ self basicNew iniciar! !

!ImperiumPontePg class methodsFor: 'instancia'!
arquivo: caminho
	"Ponte com o arquivo de configuracao proprio (CHAVE=valor)."
	^ self new arquivo: caminho; yourself! !

!ImperiumPontePg class methodsFor: 'configuracao'!
arquivoConfiguracao
	"Arquivo CHAVE=valor da classe: o indicado (arquivoConfiguracao:) ou o da variavel de ambiente IMPERIUM_PG_ENV; nil = so as variaveis PG* do ambiente."
	^ ArquivoConfiguracao ifNil: [ImperiumLibPq variavel: 'IMPERIUM_PG_ENV']! !

!ImperiumPontePg class methodsFor: 'configuracao'!
arquivoConfiguracao: caminho
	ArquivoConfiguracao := caminho.
	Default notNil ifTrue: [Default desconectar]! !

!ImperiumPontePg class methodsFor: 'analise sql'!
funcaoComEfeito: nome
	"true para funcao que age fora da consulta: sinais a sessoes, travas consultivas, configuracao e log do servidor,
	 arquivos do servidor, objetos grandes, sequencias, replicacao, backup, estatisticas, e as que rodam SQL vindo de texto."
	| exatas prefixos |
	exatas := #('pg_terminate_backend' 'pg_cancel_backend' 'pg_reload_conf' 'pg_rotate_logfile' 'pg_promote' 'pg_switch_wal'
		'pg_start_backup' 'pg_stop_backup' 'pg_log_backend_memory_contexts' 'pg_notify' 'setval' 'nextval' 'set_config'
		'pg_logical_emit_message' 'pg_import_system_collations' 'pg_prewarm' 'gin_clean_pending_list' 'pg_stat_file'
		'pg_sleep' 'pg_sleep_for' 'pg_sleep_until' 'pg_current_logfile' 'pg_file_write' 'pg_file_rename' 'pg_file_unlink'
		'pg_create_restore_point' 'txid_current' 'pg_current_xact_id' 'pg_signal_backend').
	prefixos := #('pg_advisory_' 'pg_try_advisory_' 'pg_stat_reset' 'lo_' 'dblink' 'pg_replication_' 'pg_create_'
		'pg_drop_' 'pg_backup_' 'pg_wal_' 'brin_summarize' 'brin_desummarize' 'pg_read_' 'pg_ls_' 'query_to_xml'
		'cursor_to_xml' 'database_to_xml' 'schema_to_xml' 'table_to_xml' 'pg_copy_' 'pg_logical_slot_' 'pg_sequence_').
	(exatas includes: nome) ifTrue: [^ true].
	^ prefixos anySatisfy: [:p | nome beginsWith: p]! !

!ImperiumPontePg class methodsFor: 'configuracao'!
comandosPermitidos
	^ #('select' 'with' 'show' 'explain')! !

!ImperiumPontePg class methodsFor: 'configuracao'!
chavesDeConexao
	"Chave do arquivo -> palavra da conninfo da libpq."
	^ {'PGHOST' -> 'host'. 'PGHOSTADDR' -> 'hostaddr'. 'PGPORT' -> 'port'. 'PGDATABASE' -> 'dbname'.
		'PGUSER' -> 'user'. 'PGPASSWORD' -> 'password'. 'PGSSLMODE' -> 'sslmode'. 'PGPASSFILE' -> 'passfile'.
		'PGAPPNAME' -> 'application_name'. 'PGCONNECT_TIMEOUT' -> 'connect_timeout'}! !

!ImperiumPontePg class methodsFor: 'sistema'!
initialize
	Geracao := 1.
	Smalltalk addToStartUpList: self! !

!ImperiumPontePg class methodsFor: 'sistema'!
startUp: inicioDeVerdade
	"Imagem reaberta: os ponteiros das conexoes antigas nao valem mais neste processo."
	inicioDeVerdade ifTrue: [Geracao := (Geracao ifNil: [0]) + 1]! !

!ImperiumPontePg class methodsFor: 'sistema'!
geracao
	^ Geracao ifNil: [Geracao := 1]! !

!ImperiumPontePg class methodsFor: 'analise sql'!
segmentos: sql
	"Divide o SQL em #codigo, #literal ('...', E'...', $tag$...$tag$, identificador entre aspas) e #comentario, por copia de trechos (mantem UnicodeString). Recusa literal ou comentario sem fim."
	| segs ini i n c j prof tag fim escapa ehIdent corta antes antes2 |
	segs := OrderedCollection new.
	ehIdent := [:ch | ch notNil and: [ch isLetter or: [ch isDigit or: [ch = $_ or: [ch = $$]]]]].
	corta := [:a :b | a <= b ifTrue: [segs add: {#codigo. sql copyFrom: a to: b}]].
	ini := 1. i := 1. n := sql size.
	[i <= n] whileTrue: [
		c := sql at: i.
		antes := i > 1 ifTrue: [sql at: i - 1] ifFalse: [nil].
		(c = $- and: [i < n and: [(sql at: i + 1) = $-]])
			ifTrue: [
				corta value: ini value: i - 1.
				j := i.
				[j <= n and: [(sql at: j) ~= Character lf and: [(sql at: j) ~= Character cr]]] whileTrue: [j := j + 1].
				segs add: {#comentario. sql copyFrom: i to: j - 1}.
				i := j. ini := j]
			ifFalse: [
		(c = $/ and: [i < n and: [(sql at: i + 1) = $*]])
			ifTrue: [
				corta value: ini value: i - 1.
				prof := 1. j := i + 2.
				[prof > 0] whileTrue: [
					j >= n ifTrue: [^ ImperiumPgRecusa new signal: 'Recusado: comentario /* sem fim'].
					((sql at: j) = $/ and: [(sql at: j + 1) = $*])
						ifTrue: [prof := prof + 1. j := j + 2]
						ifFalse: [((sql at: j) = $* and: [(sql at: j + 1) = $/])
							ifTrue: [prof := prof - 1. j := j + 2]
							ifFalse: [j := j + 1]]].
				segs add: {#comentario. sql copyFrom: i to: j - 1}.
				i := j. ini := j]
			ifFalse: [
		c = $'
			ifTrue: [
				antes2 := (i > 2 and: [ini <= (i - 2)]) ifTrue: [sql at: i - 2] ifFalse: [nil].
				escapa := (antes notNil and: [ini <= (i - 1)]) and: [(antes = $e or: [antes = $E]) and: [(ehIdent value: antes2) not]].
				corta value: ini value: i - 1.
				j := i + 1. fim := false.
				[fim] whileFalse: [
					j > n ifTrue: [^ ImperiumPgRecusa new signal: 'Recusado: texto entre apostrofos sem fim'].
					(escapa and: [(sql at: j) = $\])
						ifTrue: [j := j + 2]
						ifFalse: [(sql at: j) = $'
							ifTrue: [(j < n and: [(sql at: j + 1) = $']) ifTrue: [j := j + 2] ifFalse: [fim := true. j := j + 1]]
							ifFalse: [j := j + 1]]].
				segs add: {#literal. sql copyFrom: i to: j - 1}.
				i := j. ini := j]
			ifFalse: [
		c = $"
			ifTrue: [
				corta value: ini value: i - 1.
				j := i + 1. fim := false.
				[fim] whileFalse: [
					j > n ifTrue: [^ ImperiumPgRecusa new signal: 'Recusado: identificador entre aspas sem fim'].
					(sql at: j) = $"
						ifTrue: [(j < n and: [(sql at: j + 1) = $"]) ifTrue: [j := j + 2] ifFalse: [fim := true. j := j + 1]]
						ifFalse: [j := j + 1]].
				segs add: {#literal. sql copyFrom: i to: j - 1}.
				i := j. ini := j]
			ifFalse: [
		(c = $$ and: [(ehIdent value: ((antes notNil and: [ini <= (i - 1)]) ifTrue: [antes] ifFalse: [nil])) not])
			ifTrue: [
				j := i + 1.
				[j <= n and: [(sql at: j) isLetter or: [(sql at: j) isDigit or: [(sql at: j) = $_]]]] whileTrue: [j := j + 1].
				(j <= n and: [(sql at: j) = $$ and: [j = (i + 1) or: [(sql at: i + 1) isDigit not]]])
					ifTrue: [ | k |
						tag := sql copyFrom: i to: j.
						k := sql indexOfSubCollection: tag startingAt: j + 1.
						k = 0 ifTrue: [^ ImperiumPgRecusa new signal: 'Recusado: texto entre ' , tag , ' sem fim'].
						corta value: ini value: i - 1.
						segs add: {#literal. sql copyFrom: i to: k + tag size - 1}.
						i := k + tag size. ini := i]
					ifFalse: [i := i + 1]]
			ifFalse: [i := i + 1]]]]]].
	corta value: ini value: n.
	^ (segs reject: [:s | s last isEmpty]) asArray! !

!ImperiumPontePg class methodsFor: 'analise sql'!
juntar: pedacos
	"Concatena mantendo UnicodeString (WriteStream on String perde o que passa de Latin-1)."
	^ pedacos inject: '' into: [:a :b | a , b]! !

!ImperiumPontePg class methodsFor: 'analise sql'!
palavras: textoDeCodigo
	"Palavras (minusculas) e parenteses do codigo, em ordem."
	| ps atual |
	ps := OrderedCollection new.
	atual := WriteStream on: String new.
	textoDeCodigo do: [:ch |
		(ch isLetter or: [ch isDigit or: [ch = $_]])
			ifTrue: [atual nextPut: ch asLowercase]
			ifFalse: [
				atual contents notEmpty ifTrue: [ps add: atual contents. atual := WriteStream on: String new].
				(ch = $( or: [ch = $)]) ifTrue: [ps add: (String with: ch)]]].
	atual contents notEmpty ifTrue: [ps add: atual contents].
	^ ps asArray! !

!ImperiumPontePg class methodsFor: 'datas'!
dois: n
	^ n < 10 ifTrue: ['0' , n printString] ifFalse: [n printString]! !

!ImperiumPontePg class methodsFor: 'datas'!
isoData: d
	^ d yearNumber printString , '-' , (self dois: d monthIndex) , '-' , (self dois: d dayOfMonth)! !

!ImperiumPontePg class methodsFor: 'datas'!
isoMomento: t
	| off s |
	off := t offset totalSeconds.
	s := t yearNumber printString , '-' , (self dois: t monthIndex) , '-' , (self dois: t dayOfMonth) , ' ' , (self dois: t hour) , ':' , (self dois: t minute) , ':' , (self dois: t second).
	t nanoSecond = 0 ifFalse: [s := s , '.' , ((t nanoSecond + 1000000000) printString copyFrom: 2 to: 10)].
	^ s , (off < 0 ifTrue: ['-'] ifFalse: ['+']) , (self dois: off abs // 3600) , ':' , (self dois: off abs \\ 3600 // 60)! !

!ImperiumPontePg class methodsFor: 'conversao'!
conversorPara: oid
	"Bloco que converte o texto da libpq no objeto Smalltalk, pelo tipo da coluna."
	(#(20 21 23 26 28) includes: oid) ifTrue: [^ [:s | s asNumber]].
	oid = 16 ifTrue: [^ [:s | s = 't']].
	oid = 1700 ifTrue: [^ [:s | ImperiumDecimal lerTexto: s]].
	(oid = 700 or: [oid = 701]) ifTrue: [^ [:s | self lerReal: s]].
	oid = 1082 ifTrue: [^ [:s | self lerData: s]].
	(oid = 1114 or: [oid = 1184]) ifTrue: [^ [:s | self lerMomento: s]].
	oid = 1083 ifTrue: [^ [:s | self lerHora: s]].
	^ [:s | ImperiumLibPq texto: s]! !

!ImperiumPontePg class methodsFor: 'conversao'!
lerReal: s
	s = 'NaN' ifTrue: [^ Float nan].
	s = 'Infinity' ifTrue: [^ Float infinity].
	s = '-Infinity' ifTrue: [^ Float infinity negated].
	^ (s copyReplaceAll: '+' with: '') asNumber asFloat! !

!ImperiumPontePg class methodsFor: 'conversao'!
lerData: s
	(s size = 10 and: [(s at: 5) = $- and: [(s at: 8) = $-]]) ifFalse: [^ ImperiumLibPq texto: s].
	^ Date
		year: (s copyFrom: 1 to: 4) asNumber
		month: (s copyFrom: 6 to: 7) asNumber
		day: (s copyFrom: 9 to: 10) asNumber! !

!ImperiumPontePg class methodsFor: 'conversao'!
lerHora: s
	| nanos frac |
	(s size >= 8 and: [(s at: 3) = $:]) ifFalse: [^ ImperiumLibPq texto: s].
	nanos := 0.
	(s size > 9 and: [(s at: 9) = $.]) ifTrue: [
		frac := s copyFrom: 10 to: s size.
		nanos := (frac , ('000000000' copyFrom: 1 to: 9 - frac size)) asNumber].
	^ Time
		hour: (s copyFrom: 1 to: 2) asNumber
		minute: (s copyFrom: 4 to: 5) asNumber
		second: (s copyFrom: 7 to: 8) asNumber
		nanoSecond: nanos! !

!ImperiumPontePg class methodsFor: 'conversao'!
lerMomento: s
	"timestamp 'AAAA-MM-DD HH:MM:SS[.ffffff]' (offset local) ou timestamptz com [+-]HH[:MM]."
	| resto nanos off i frac sinal hh mm |
	(s size >= 19 and: [(s at: 5) = $- and: [(s at: 11) = $  and: [(s at: 14) = $:]]]) ifFalse: [^ ImperiumLibPq texto: s].
	resto := s copyFrom: 20 to: s size.
	nanos := 0.
	(resto notEmpty and: [resto first = $.]) ifTrue: [
		i := 2.
		[i <= resto size and: [(resto at: i) isDigit]] whileTrue: [i := i + 1].
		frac := resto copyFrom: 2 to: i - 1.
		nanos := (frac , ('000000000' copyFrom: 1 to: 9 - frac size)) asNumber.
		resto := resto copyFrom: i to: resto size].
	resto isEmpty
		ifTrue: [off := DateAndTime localOffset]
		ifFalse: [
			(resto first = $+ or: [resto first = $-]) ifFalse: [^ ImperiumLibPq texto: s].
			sinal := resto first = $- ifTrue: [-1] ifFalse: [1].
			hh := (resto copyFrom: 2 to: 3) asNumber.
			mm := resto size >= 6 ifTrue: [(resto copyFrom: 5 to: 6) asNumber] ifFalse: [0].
			off := Duration seconds: sinal * ((hh * 3600) + (mm * 60))].
	^ DateAndTime
		year: (s copyFrom: 1 to: 4) asNumber
		month: (s copyFrom: 6 to: 7) asNumber
		day: (s copyFrom: 9 to: 10) asNumber
		hour: (s copyFrom: 12 to: 13) asNumber
		minute: (s copyFrom: 15 to: 16) asNumber
		second: (s copyFrom: 18 to: 19) asNumber
		nanoSecond: nanos
		offset: off! !

!ImperiumPontePg class methodsFor: 'conversao'!
literal: v
	"Valor Smalltalk -> literal SQL para $n (E'...' com escape; nao depende de standard_conforming_strings)."
	| t |
	v isNil ifTrue: [^ 'NULL'].
	v == true ifTrue: [^ 'true'].
	v == false ifTrue: [^ 'false'].
	v isString ifTrue: [
		t := (v asString copyReplaceAll: '\' with: '\\') copyReplaceAll: '''' with: ''''''.
		(t includes: Character null) ifTrue: [^ ImperiumPgRecusa new signal: 'Recusado: parametro com caractere nulo'].
		^ 'E''' , t , ''''].
	"numero entre parenteses: depois de um menos, -5 nao vira -- (comentario) (25/12/2026)"
	v isInteger ifTrue: [^ '(' , v printString , ')'].
	(v isKindOf: ImperiumDecimal) ifTrue: [^ '(' , v printString , ')'].
	v isFraction ifTrue: [^ '(' , v numerator printString , '::numeric/' , v denominator printString , ')'].
	v isFloat ifTrue: [
		v isNaN ifTrue: [^ '''NaN''::float8'].
		v isInfinite ifTrue: [^ v > 0 ifTrue: ['''Infinity''::float8'] ifFalse: ['''-Infinity''::float8']].
		^ '(' , v printString , ')::float8'].
	(v isKindOf: Date) ifTrue: [^ '''' , (self isoData: v) , '''::date'].
	(v isKindOf: DateAndTime) ifTrue: [^ '''' , (self isoMomento: v) , '''::timestamptz'].
	^ ImperiumPgRecusa new signal: 'Recusado: parametro de tipo nao suportado (' , v class name , ')'! !


"======================== ImperiumPontePg: instancia ========================"!

!ImperiumPontePg methodsFor: 'inicializacao'!
iniciar
	limitePadrao := 200.
	contarTotal := true.
	mutex := Semaphore forMutualExclusion.
	consultas := 0.
	deslocamento := 0.
	transacaoExterna := false! !

!ImperiumPontePg methodsFor: 'configuracao'!
arquivo
	"Arquivo de configuracao desta ponte (o proprio ou o da classe)."
	^ arquivo ifNil: [self class arquivoConfiguracao]! !

!ImperiumPontePg methodsFor: 'configuracao'!
arquivo: caminho
	arquivo := caminho.
	self desconectar! !

!ImperiumPontePg methodsFor: 'configuracao'!
limitePadrao
	^ limitePadrao! !

!ImperiumPontePg methodsFor: 'configuracao'!
limitePadrao: n
	"nil = sem limite."
	limitePadrao := n! !

!ImperiumPontePg methodsFor: 'configuracao'!
contarTotal: umBooleano
	"Quando passa do limite, conta o resto (MOVE ALL) para dizer o total. Padrao: true."
	contarTotal := umBooleano! !

!ImperiumPontePg methodsFor: 'acesso'!
consultas
	^ consultas! !

!ImperiumPontePg methodsFor: 'acesso'!
ultimaDuracao
	"Milissegundos da ultima consulta (do envio a conversao)."
	^ ultimaDuracao! !

!ImperiumPontePg methodsFor: 'acesso'!
versaoServidor
	^ versaoServidor! !

!ImperiumPontePg methodsFor: 'acesso'!
usuario
	^ usuario! !

!ImperiumPontePg methodsFor: 'conexao'!
lerConfiguracao
	"Le o arquivo CHAVE=valor na hora (nil = nenhum). Nada daqui fica guardado."
	| f d caminho |
	d := Dictionary new.
	caminho := self arquivo.
	caminho isNil ifTrue: [^ d].
	f := caminho asFileEntry.
	f exists ifFalse: [^ ImperiumPgErro new signal: 'arquivo de configuracao nao encontrado: ' , f pathName].
	f fileContents lines do: [:l | | t p |
		t := l withBlanksTrimmed.
		[t notEmpty and: [t first isLetter not and: [t first ~= $#]]] whileTrue: [t := t copyFrom: 2 to: t size].
		p := t indexOf: $=.
		(t notEmpty and: [t first ~= $# and: [p > 1]]) ifTrue: [
			d at: (t copyFrom: 1 to: p - 1) withBlanksTrimmed put: (t copyFrom: p + 1 to: t size) withBlanksTrimmed]].
	^ d! !

!ImperiumPontePg methodsFor: 'conexao'!
citar: v
	"Valor de conninfo entre apostrofos (barra e apostrofo escapados)."
	^ '''' , ((v asString copyReplaceAll: '\' with: '\\') copyReplaceAll: '''' with: '\''') , ''''! !

!ImperiumPontePg methodsFor: 'conexao'!
conectar
	"Abre a sessao. O que faltar no arquivo a libpq tira das variaveis PG* e do pgpass. Sessao: default_transaction_read_only = on, UTF8, DateStyle ISO."
	| cred info bytes c st opcoes |
	self desconectar.
	cred := self lerConfiguracao.
	(cred at: 'LIBPQ_DIR' ifAbsent: [nil]) ifNotNil: [:p | ImperiumLibPq pasta: p].
	ImperiumLibPq preparar.
	opcoes := '-c default_transaction_read_only=on -c DateStyle=ISO'.
	(cred at: 'PGSTATEMENT_TIMEOUT' ifAbsent: [nil]) ifNotNil: [:t | opcoes := opcoes , ' -c statement_timeout=' , t].
	info := OrderedCollection new.
	self class chavesDeConexao do: [:a |
		(cred at: a key ifAbsent: [nil]) ifNotNil: [:v |
			info add: a value , '=' , (self citar: v) , ' ']].
	(cred includesKey: 'PGAPPNAME') ifFalse: [info add: 'application_name=''cuis_ponte_pg'' '].
	(cred includesKey: 'PGCONNECT_TIMEOUT') ifFalse: [info add: 'connect_timeout=''10'' '].
	info add: 'client_encoding=''UTF8'' options=' , (self citar: opcoes).
	info := self class juntar: info.
	cred keys do: [:k | cred at: k put: nil].
	bytes := ImperiumLibPq cString: info.
	info := nil.
	c := ImperiumLibPq connectdb: bytes.
	bytes atAllPut: 0.
	(ImperiumLibPq nulo: c) ifTrue: [^ ImperiumPgErro new signal: 'libpq: sem memoria para abrir a conexao'].
	st := ImperiumLibPq status: c.
	st = 0 ifFalse: [ | m |
		m := self umaLinha: (ImperiumLibPq texto: (ImperiumLibPq errorMessage: c)).
		ImperiumLibPq finish: c.
		^ ImperiumPgErro new signal: 'Conexao recusada: ' , m].
	conexao := c.
	geracao := self class geracao.
	transacaoExterna := false.
	versaoServidor := ImperiumLibPq serverVersion: c.
	usuario := ImperiumLibPq texto: (ImperiumLibPq user: c).
	host := ImperiumLibPq texto: (ImperiumLibPq host: c).
	porta := ImperiumLibPq texto: (ImperiumLibPq port: c).
	banco := ImperiumLibPq texto: (ImperiumLibPq db: c).
	(self valorDireto: 'show default_transaction_read_only') = 'on' ifFalse: [
		self desconectar.
		^ ImperiumPgErro new signal: 'Sessao nao ficou somente leitura; conexao fechada'].
	^ conexao! !

!ImperiumPontePg methodsFor: 'conexao'!
desconectar
	(conexao notNil and: [geracao = self class geracao]) ifTrue: [
		[ImperiumLibPq finish: conexao] on: Error do: [:e | e return: nil]].
	conexao := nil.
	transacaoExterna := false! !

!ImperiumPontePg methodsFor: 'conexao'!
estaConectado
	conexao isNil ifTrue: [^ false].
	geracao = self class geracao ifFalse: [conexao := nil. ^ false].
	^ (ImperiumLibPq status: conexao) = 0! !

!ImperiumPontePg methodsFor: 'conexao'!
conexaoViva
	self estaConectado ifFalse: [
		transacaoExterna ifTrue: [transacaoExterna := false. self conectar.
			^ ImperiumPgErro new signal: 'Conexao caiu no meio da fotografia; reconectada sem ela'].
		self conectar].
	^ conexao! !

!ImperiumPontePg methodsFor: 'conexao'!
somenteLeitura
	"Pergunta ao servidor; deve ser 'on'."
	^ (self query: 'show default_transaction_read_only') valor! !

!ImperiumPontePg methodsFor: 'transacao'!
comTrava: bloco
	"Roda o bloco com o mutex da ponte. Erro da ponte (ImperiumPgErro e subclasses) e sinalizado de novo DEPOIS de soltar o mutex:
	 assim o tratador de quem chamou pode consultar o banco outra vez (antes travava, porque o tratador rodava dentro do mutex)."
	| r erro |
	r := mutex critical: [[bloco value] on: ImperiumPgErro do: [:e | erro := e. e return: nil]].
	erro ifNotNil: [^ erro signal].
	^ r! !

!ImperiumPontePg methodsFor: 'transacao'!
abrirFotografia
	"Transacao REPEATABLE READ READ ONLY que as consultas seguintes compartilham (mesma fotografia do banco)."
	self comTrava: [
		self conexaoViva.
		transacaoExterna ifFalse: [
			self simples: 'START TRANSACTION ISOLATION LEVEL REPEATABLE READ READ ONLY'.
			transacaoExterna := true]]! !

!ImperiumPontePg methodsFor: 'transacao'!
fecharFotografia
	self comTrava: [
		transacaoExterna ifTrue: [
			transacaoExterna := false.
			[self simples: 'ROLLBACK'] on: ImperiumPgErro do: [:e | self desconectar. e return: nil]]]! !

!ImperiumPontePg methodsFor: 'consulta'!
query: sql
	^ self query: sql args: #() limite: limitePadrao! !

!ImperiumPontePg methodsFor: 'consulta'!
query: sql limite: n
	^ self query: sql args: #() limite: n! !

!ImperiumPontePg methodsFor: 'consulta'!
query: sql args: valores
	^ self query: sql args: valores limite: limitePadrao! !

!ImperiumPontePg methodsFor: 'consulta'!
query: sql args: valores limite: n
	"Uma consulta (SELECT, WITH, SHOW, EXPLAIN); $1, $2... recebem valores (citados pela ponte). n = nil: sem limite."
	| prep |
	prep := self preparar: sql args: valores.
	^ self comTrava: [ | t0 res |
		t0 := Time millisecondClockValue.
		self conexaoViva.
		res := self executar: prep first tipo: prep last limite: n.
		consultas := consultas + 1.
		ultimaDuracao := Time millisecondClockValue - t0.
		res milissegundos: ultimaDuracao; sql: sql; limite: n.
		res]! !

!ImperiumPontePg methodsFor: 'consulta'!
valor: sql
	"Primeiro valor da primeira linha."
	^ (self query: sql limite: 1) valor! !

!ImperiumPontePg methodsFor: 'consulta'!
valor: sql args: valores
	^ (self query: sql args: valores limite: 1) valor! !

!ImperiumPontePg methodsFor: 'analise sql'!
recusar: motivo
	^ ImperiumPgRecusa new signal: 'Recusado (somente leitura): ' , motivo! !

!ImperiumPontePg methodsFor: 'analise sql'!
preparar: sql args: valores
	"Confere (sem ir ao servidor) e devolve {sql final. primeira palavra}. Sinaliza ImperiumPgRecusa."
	| segs final codigo ps primeira k alvo |
	(sql isNil or: [sql isString not]) ifTrue: [^ self recusar: 'a consulta tem de ser texto'].
	(sql includes: Character null) ifTrue: [^ self recusar: 'caractere nulo na consulta'].
	segs := self class segmentos: sql.
	(valores notNil and: [valores notEmpty]) ifTrue: [segs := self substituir: valores asArray em: segs].
	"identificador entre aspas duplas entra na analise como palavra: a funcao escrita entre aspas nao escapa da lista"
	codigo := self class juntar: (segs collect: [:p |
		p first = #codigo
			ifTrue: [p last]
			ifFalse: [(p first = #literal and: [p last notEmpty and: [p last first = $"]])
				ifTrue: [' ' , ((p last copyFrom: 2 to: (p last size - 1 max: 1)) copyReplaceAll: '""' with: '"') , ' ']
				ifFalse: [' ? ']]]).
	codigo := codigo withBlanksTrimmed.
	[codigo notEmpty and: [codigo last = $;]] whileTrue: [codigo := (codigo copyFrom: 1 to: codigo size - 1) withBlanksTrimmed].
	codigo isEmpty ifTrue: [^ self recusar: 'consulta vazia'].
	(codigo includes: $;) ifTrue: [^ self recusar: 'uma instrucao por chamada (achei ; no meio)'].
	ps := self class palavras: codigo.
	primeira := ps detect: [:w | w ~= '(' and: [w ~= ')']] ifNone: [''].
	(self class comandosPermitidos includes: primeira)
		ifFalse: [^ self recusar: 'so SELECT, WITH, SHOW ou EXPLAIN (veio ' , primeira asUppercase , ')'].
	"DML em qualquer ponto do codigo (WITH ... DELETE, EXPLAIN ANALYZE WITH ... INSERT), nao so depois de parentese."
	ps do: [:w | (#('insert' 'update' 'delete' 'merge' 'truncate') includes: w)
		ifTrue: [^ self recusar: w asUppercase , ' dentro da consulta']].
	"Funcao com efeito (sinal a outra sessao, trava, configuracao, arquivo do servidor, SQL dentro de texto)."
	1 to: ps size - 1 do: [:i | | w |
		w := ps at: i.
		((ps at: i + 1) = '(' and: [self class funcaoComEfeito: w])
			ifTrue: [^ self recusar: 'funcao com efeito: ' , w , '()']].
	((#('select' 'with') includes: primeira) and: [ps includes: 'into'])
		ifTrue: [^ self recusar: 'SELECT ... INTO cria tabela'].
	primeira = 'explain' ifTrue: [
		k := (ps indexOf: 'explain') + 1.
		(k <= ps size and: [(ps at: k) = '(']) ifTrue: [
			[k <= ps size and: [(ps at: k) ~= ')']] whileTrue: [k := k + 1].
			k := k + 1].
		[k <= ps size and: [#('analyze' 'analyse' 'verbose') includes: (ps at: k)]] whileTrue: [k := k + 1].
		alvo := k <= ps size ifTrue: [ps at: k] ifFalse: [''].
		(#('select' 'with' 'values' 'table') includes: alvo)
			ifFalse: [^ self recusar: 'EXPLAIN so de consulta (veio ' , alvo asUppercase , ')']].
	final := self class juntar: (segs collect: [:p | p first = #comentario ifTrue: [' '] ifFalse: [p last]]).
	final := final withBlanksTrimmed.
	[final notEmpty and: [final last = $;]] whileTrue: [final := (final copyFrom: 1 to: final size - 1) withBlanksTrimmed].
	^ {final. primeira}! !

!ImperiumPontePg methodsFor: 'analise sql'!
substituir: valores em: segs
	"Troca $n (fora de texto e comentario) pelo literal do valor n."
	| saida |
	saida := OrderedCollection new.
	segs do: [:p |
		p first = #codigo
			ifFalse: [saida add: p]
			ifTrue: [ | t i n ini |
				t := p last. i := 1. n := t size. ini := 1.
				[i <= n] whileTrue: [ | c j antes |
					c := t at: i.
					antes := i > 1 ifTrue: [t at: i - 1] ifFalse: [nil].
					(c = $$ and: [i < n and: [(t at: i + 1) isDigit and: [antes isNil or: [(antes isLetter or: [antes isDigit or: [antes = $_]]) not]]]])
						ifTrue: [ | k |
							j := i + 1.
							[j <= n and: [(t at: j) isDigit]] whileTrue: [j := j + 1].
							k := (t copyFrom: i + 1 to: j - 1) asNumber.
							(k between: 1 and: valores size) ifFalse: [^ self recusar: 'parametro $' , k printString , ' sem valor'].
							ini <= (i - 1) ifTrue: [saida add: {#codigo. t copyFrom: ini to: i - 1}].
							saida add: {#literal. ' ' , (self class literal: (valores at: k)) , ' '}.
							i := j. ini := j]
						ifFalse: [i := i + 1]].
				ini <= n ifTrue: [saida add: {#codigo. t copyFrom: ini to: n}]]].
	^ (saida reject: [:s | s last isEmpty]) asArray! !

!ImperiumPontePg methodsFor: 'privado'!
umaLinha: texto
	"Mensagem em uma linha: quebras e espacos repetidos viram um espaco."
	| ps |
	ps := (((texto asString copyReplaceAll: (String with: Character cr) with: ' ')
		copyReplaceAll: (String with: Character lf) with: ' ')
		copyReplaceAll: (String with: Character tab) with: ' ') substrings.
	^ ps inject: '' into: [:a :b | a isEmpty ifTrue: [b] ifFalse: [a , ' ' , b]]! !

!ImperiumPontePg methodsFor: 'privado'!
falhaDeConexao
	| m |
	m := self umaLinha: (ImperiumLibPq texto: (ImperiumLibPq errorMessage: conexao)).
	self desconectar.
	^ ImperiumPgErro new signal: 'Conexao com o PostgreSQL falhou: ' , m! !

!ImperiumPontePg methodsFor: 'privado'!
comando: sql
	"Envia UMA instrucao (protocolo estendido: o servidor recusa mais de uma) sem prender a VM; devolve o ultimo PGresult (quem chama faz PQclear)."
	| c r ultimo t0 |
	c := conexao.
	(ImperiumLibPq sendQueryParams: c comando: (ImperiumLibPq cString: sql) n: 0 tipos: nil valores: nil tamanhos: nil formatos: nil formatoResultado: 0) = 1
		ifFalse: [^ self falhaDeConexao].
	t0 := Time millisecondClockValue.
	[(ImperiumLibPq consumeInput: c) = 1 ifFalse: [^ self falhaDeConexao].
	 (ImperiumLibPq isBusy: c) = 0] whileFalse: [
		(Time millisecondClockValue - t0) < 20
			ifTrue: [Processor yield]
			ifFalse: [(Delay forMilliseconds: 1) wait]].
	[r := ImperiumLibPq getResult: c. ImperiumLibPq nulo: r] whileFalse: [
		ultimo notNil ifTrue: [ImperiumLibPq clear: ultimo].
		ultimo := r].
	ultimo isNil ifTrue: [^ ImperiumPgErro new signal: 'O servidor nao devolveu resultado'].
	^ ultimo! !

!ImperiumPontePg methodsFor: 'privado'!
verificar: r
	"PGRES_COMMAND_OK (1) ou PGRES_TUPLES_OK (2); senao vira ImperiumPgErro (o resultado e liberado)."
	| st |
	st := ImperiumLibPq resultStatus: r.
	(st = 1 or: [st = 2]) ifTrue: [^ r].
	^ self erroDo: r! !

!ImperiumPontePg methodsFor: 'privado'!
campo: letra de: r
	| p |
	p := ImperiumLibPq resultErrorField: r codigo: letra codePoint.
	(ImperiumLibPq nulo: p) ifTrue: [^ ''].
	^ ImperiumLibPq texto: p fromCStringAsByteArray asString! !

!ImperiumPontePg methodsFor: 'privado'!
erroDo: r
	| estado msg pos e |
	estado := self campo: $C de: r.
	msg := self campo: $M de: r.
	pos := self campo: $P de: r.
	msg isEmpty ifTrue: [msg := ImperiumLibPq texto: (ImperiumLibPq resultErrorMessage: r)].
	ImperiumLibPq clear: r.
	(pos notEmpty and: [deslocamento > 0]) ifTrue: [pos := ((pos asNumber - deslocamento) max: 1) printString].
	e := ImperiumPgErro new.
	e sqlstate: estado; posicao: (pos isEmpty ifTrue: [nil] ifFalse: [pos asNumber]).
	^ e signal: 'PostgreSQL ' , estado , ': ' , (self umaLinha: msg) , (pos isEmpty ifTrue: [''] ifFalse: [' (posicao ' , pos , ')'])! !

!ImperiumPontePg methodsFor: 'privado'!
simples: sql
	ImperiumLibPq clear: (self verificar: (self comando: sql))! !

!ImperiumPontePg methodsFor: 'privado'!
valorDireto: sql
	"Sem transacao nem conferencia: so para o SHOW da abertura."
	| r v |
	r := self verificar: (self comando: sql).
	v := (ImperiumLibPq ntuples: r) > 0
		ifTrue: [ImperiumLibPq texto: (ImperiumLibPq getvalue: r linha: 0 coluna: 0)]
		ifFalse: [nil].
	ImperiumLibPq clear: r.
	^ v! !

!ImperiumPontePg methodsFor: 'privado'!
executar: sql tipo: primeira limite: n
	"Na transacao propria (BEGIN READ ONLY ... ROLLBACK) ou na fotografia aberta."
	transacaoExterna ifTrue: [^ self executarDentro: sql tipo: primeira limite: n].
	self simples: 'BEGIN TRANSACTION READ ONLY'.
	^ [self executarDentro: sql tipo: primeira limite: n]
		ensure: [[conexao notNil ifTrue: [self simples: 'ROLLBACK']] on: Error do: [:e | self desconectar. e return: nil]]! !

!ImperiumPontePg methodsFor: 'privado'!
executarDentro: sql tipo: primeira limite: n
	| r res prefixo sobra |
	(#('select' 'with') includes: primeira) ifFalse: [
		r := self verificar: (self comando: sql).
		^ [self converter: r limite: n] ensure: [ImperiumLibPq clear: r]].
	prefixo := 'DECLARE imperium_ponte NO SCROLL CURSOR FOR '.
	deslocamento := prefixo size.
	[self simples: prefixo , sql] ensure: [deslocamento := 0].
	^ [r := self verificar: (self comando: (n isNil
			ifTrue: ['FETCH ALL FROM imperium_ponte']
			ifFalse: ['FETCH FORWARD ' , (n + 1) printString , ' FROM imperium_ponte'])).
		res := [self converter: r limite: n] ensure: [ImperiumLibPq clear: r].
		(res truncado and: [contarTotal]) ifTrue: [
			r := self verificar: (self comando: 'MOVE FORWARD ALL FROM imperium_ponte').
			sobra := ImperiumLibPq texto: (ImperiumLibPq cmdTuples: r).
			ImperiumLibPq clear: r.
			res setColunas: res colunas tipos: res tipos linhas: res linhas truncado: true total: n + 1 + sobra asNumber].
		res]
		ensure: [transacaoExterna ifTrue: [[self simples: 'CLOSE imperium_ponte'] on: Error do: [:e | e return: nil]]]! !

!ImperiumPontePg methodsFor: 'privado'!
converter: r limite: n
	| nt nf nomes tipos conv usar linhas |
	nt := ImperiumLibPq ntuples: r.
	nf := ImperiumLibPq nfields: r.
	nomes := (0 to: nf - 1) collect: [:j | ImperiumLibPq texto: (ImperiumLibPq fname: r coluna: j)].
	tipos := (0 to: nf - 1) collect: [:j | ImperiumLibPq ftype: r coluna: j].
	conv := tipos collect: [:oid | self class conversorPara: oid].
	usar := n isNil ifTrue: [nt] ifFalse: [nt min: n].
	linhas := (0 to: usar - 1) collect: [:i |
		(1 to: nf) collect: [:j | | v |
			v := ImperiumLibPq getvalue: r linha: i coluna: j - 1.
			(v isEmpty and: [(ImperiumLibPq getisnull: r linha: i coluna: j - 1) = 1])
				ifTrue: [nil]
				ifFalse: [(conv at: j) value: v]]].
	^ ImperiumPgResultado colunas: nomes asArray tipos: tipos asArray linhas: linhas asArray
		truncado: (n notNil and: [nt > n]) total: nt! !

!ImperiumPontePg methodsFor: 'impressao'!
printOn: aStream
	aStream nextPutAll: 'ImperiumPontePg '.
	conexao isNil
		ifTrue: [aStream nextPutAll: '(desconectada)']
		ifFalse: [
			aStream nextPutAll: usuario , '@' , host , ':' , porta , '/' , banco , ' (conectada; '; print: consultas;
				nextPutAll: ' consultas; limite '; print: limitePadrao; nextPutAll: ')']! !

ImperiumPontePg initialize!
