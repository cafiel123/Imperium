'Imperium-Caixa-Banco: consulta ao PostgreSQL no jeito do pg.py e do consulta_ro.py, sobre a ImperiumPontePg (só leitura). 26/12/2026.'!

ImperiumPontePg subclass: #ImperiumPontePgCrua
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Caixa'!

Object subclass: #ImperiumBanco
	instanceVariableNames: ''
	classVariableNames: 'Crua'
	poolDictionaries: ''
	category: 'Imperium-Caixa'!

!ImperiumPontePgCrua commentStamp: 'W01 26/Dec/2026' prior: 0!
ImperiumPontePg que devolve cada valor no texto do PostgreSQL, sem converter: serve para mostrar numeric com as casas do banco (12.00 não vira 12). Usada por ImperiumBanco texto: e cru:.!

!ImperiumBanco commentStamp: 'W01 26/Dec/2026' prior: 0!
Banco PostgreSQL só leitura, pela conexão padrão da ImperiumPontePg (lado da classe). consulta: consulta:com: valor: valor:com: devolvem objetos (ImperiumPgResultado, sem limite de linhas); texto: texto:com: a tabela alinhada do pg.py (número com 2 casas); cru: a saída do consulta_ro.py; tabelas tabelas:. Parâmetro: %s (como no psycopg) ou $1.!

!ImperiumPontePgCrua class methodsFor: 'conversao'!
conversorPara: oid
	^[:s | ImperiumLibPq texto: s]! !

!ImperiumBanco class methodsFor: 'consultar'!
consulta: sql
	"ImperiumPgResultado com todas as linhas"
	^ImperiumPontePg default query: sql args: #() limite: nil! !

!ImperiumBanco class methodsFor: 'consultar'!
consulta: sql com: valores
	"valores no lugar de cada %s (ou $1, $2...)"
	^ImperiumPontePg default query: (self numera: sql) args: valores limite: nil! !

!ImperiumBanco class methodsFor: 'consultar'!
valor: sql
	^ImperiumPontePg default valor: sql! !

!ImperiumBanco class methodsFor: 'consultar'!
valor: sql com: valores
	^ImperiumPontePg default valor: (self numera: sql) args: valores! !

!ImperiumBanco class methodsFor: 'consultar'!
tabelas
	"tabelas e visões de todos os esquemas"
	^self tabelas: nil! !

!ImperiumBanco class methodsFor: 'consultar'!
tabelas: esquema
	^self consulta: (self sqlTabelas: esquema) com: (esquema isNil ifTrue: [#()] ifFalse: [{esquema}])! !

!ImperiumBanco class methodsFor: 'private'!
sqlTabelas: esquema
	^'select table_schema, table_name, table_type from information_schema.tables where table_schema not in (''pg_catalog'',''information_schema'')' ,
		(esquema isNil ifTrue: [''] ifFalse: [' and table_schema = %s']) , ' order by 1, 2'! !

!ImperiumBanco class methodsFor: 'private'!
numera: sql
	"%s -> $1, $2...; %% -> % (só fora de texto entre apóstrofos e de comentário)"
	| n |
	(sql includes: $%) ifFalse: [^sql].
	(sql includesSubString: '%s') ifFalse: [^sql].
	n := 0.
	^ImperiumPontePg juntar: ((ImperiumPontePg segmentos: sql) collect: [:p |
		p first = #codigo ifFalse: [p last copyReplaceAll: '%%' with: '%'] ifTrue: [
			String streamContents: [:ws | | rs c |
				rs := ReadStream on: p last.
				[rs atEnd] whileFalse: [
					c := rs next.
					(c = $% and: [rs peek = $s])
						ifTrue: [rs next. n := n + 1. ws nextPut: $$; nextPutAll: n printString]
						ifFalse: [
							ws nextPut: c.
							(c = $% and: [rs peek = $%]) ifTrue: [rs next]]]]]])! !

!ImperiumBanco class methodsFor: 'private'!
crua
	^Crua ifNil: [Crua := ImperiumPontePgCrua new]! !

!ImperiumBanco class methodsFor: 'conexao'!
fecha
	"Fecha as conexões; a próxima consulta reabre"
	ImperiumPontePg default desconectar.
	Crua ifNotNil: [Crua desconectar. Crua := nil]! !

!ImperiumBanco class methodsFor: 'mostrar'!
texto: sql
	^self texto: sql com: #()! !

!ImperiumBanco class methodsFor: 'mostrar'!
texto: sql com: valores
	"Tabela alinhada, coluna até 60 caracteres, número com fração em 2 casas no padrão brasileiro (a do pg.py)"
	| r linhas largura |
	r := self crua query: (valores isEmpty ifTrue: [sql] ifFalse: [self numera: sql]) args: valores limite: nil.
	linhas := r linhas collect: [:l | (1 to: l size) asArray collect: [:j | self mostra: (l at: j) tipo: (r tipos at: j)]].
	largura := (1 to: r colunas size) asArray collect: [:j |
		(linhas inject: (r colunas at: j) size into: [:m :l | m max: (l at: j) size]) min: 60].
	^String streamContents: [:ws | | poe |
		poe := [:cels | (1 to: cels size) do: [:j | | t |
			t := cels at: j.
			ws nextPutAll: (ImperiumNome completa: t ate: (largura at: j))] separatedBy: [ws nextPutAll: ' | ']].
		poe value: r colunas.
		ws nextPut: Character lf.
		largura do: [:n | ws nextPutAll: (String new: n withAll: $-)] separatedBy: [ws nextPutAll: '-+-'].
		linhas do: [:l | ws nextPut: Character lf. poe value: (l collect: [:t | t size > 60 ifTrue: [t copyFrom: 1 to: 60] ifFalse: [t]])].
		ws nextPut: Character lf; nextPut: $(; print: linhas size; nextPutAll: ' linha(s))']! !

!ImperiumBanco class methodsFor: 'mostrar'!
cru: umaOuMaisConsultas
	"Como o consulta_ro.py: '# sql', colunas e linhas separadas por ' | ', valores como o banco dá"
	^String streamContents: [:ws |
		(umaOuMaisConsultas isString ifTrue: [{umaOuMaisConsultas}] ifFalse: [umaOuMaisConsultas]) do: [:sql | | r |
			r := self crua query: sql args: #() limite: nil.
			ws nextPutAll: '# '; nextPutAll: sql; nextPut: Character lf.
			r colunas do: [:c | ws nextPutAll: c] separatedBy: [ws nextPutAll: ' | '].
			ws nextPut: Character lf.
			r linhas do: [:l |
				(1 to: l size) do: [:j | ws nextPutAll: (self python: (l at: j) tipo: (r tipos at: j))] separatedBy: [ws nextPutAll: ' | '].
				ws nextPut: Character lf].
			ws nextPut: Character lf]]! !

!ImperiumBanco class methodsFor: 'private'!
mostra: t tipo: oid
	t isNil ifTrue: [^''].
	(#(1700 700 701) includes: oid) ifFalse: [^self python: t tipo: oid].
	(t includesSubString: 'Inf') ifTrue: [^(t beginsWith: '-') ifTrue: ['-inf'] ifFalse: ['inf']].
	t = 'NaN' ifTrue: [^'nan'].
	^ImperiumBr de: (oid = 1700 ifTrue: [(ImperiumDecimal lerTexto: t) asFloat] ifFalse: [ImperiumPontePg lerReal: t]) casas: 2! !

!ImperiumBanco class methodsFor: 'private'!
python: t tipo: oid
	"O texto do PostgreSQL como o str() do Python mostraria: True/False, 12.0, data e hora com 6 casas e fuso hh:mm"
	| i fim |
	t isNil ifTrue: [^''].
	oid = 16 ifTrue: [^t = 't' ifTrue: ['True'] ifFalse: ['False']].
	(oid = 700 or: [oid = 701]) ifTrue: [
		t = 'NaN' ifTrue: [^'nan'].
		(t includesSubString: 'Infinity') ifTrue: [^t copyReplaceAll: 'Infinity' with: 'inf'].
		^(t includes: $.) | (t includes: $e) ifTrue: [t] ifFalse: [t , '.0']].
	(#(1083 1114 1184) includes: oid) ifFalse: [^t].
	fim := ''.
	i := oid = 1184 ifTrue: [t findLast: [:c | c = $+ or: [c = $-]]] ifFalse: [0].
	i > 11 ifTrue: [
		fim := t copyFrom: i to: t size.
		fim size = 3 ifTrue: [fim := fim , ':00']].
	i := i > 11 ifTrue: [i - 1] ifFalse: [t size].
	^(self seisCasas: (t copyFrom: 1 to: i)) , fim! !

!ImperiumBanco class methodsFor: 'private'!
seisCasas: t
	| p |
	p := t indexOf: $. ifAbsent: [^t].
	^t , (String new: (6 - (t size - p) max: 0) withAll: $0)! !
