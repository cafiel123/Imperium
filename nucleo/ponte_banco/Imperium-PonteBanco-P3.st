'Imperium-PonteBanco-P3: adaptador opcional para codigo escrito para o driver P3 do Pharo (P3Client) usar a ponte. Carregar DEPOIS de Imperium-PonteBanco.st. Agente B, 25/12/2026.'!

Object subclass: #ImperiumPonteP3Client
	instanceVariableNames: 'url ponte'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-PonteBanco'!

ImperiumPonteP3Client comment: 'Faz-se passar pelo P3Client: url: (ignorada, inclusive a senha que ela traga; vale a configuracao da ponte), connect, isConnected, close, execute:, query:, format:. SET vira nada (a sessao ja nasce somente leitura); START/BEGIN abre fotografia somente leitura; COMMIT/ROLLBACK/END fecha. Sem limite de linhas (como o P3).'!

Object subclass: #ImperiumPonteP3Formato
	instanceVariableNames: 'ponte sql'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-PonteBanco'!

ImperiumPonteP3Formato comment: 'Equivale ao P3FormattedStatement: (cliente format: sql) query: valores.'!

!ImperiumPonteP3Client class methodsFor: 'instancia'!
new
	^ self basicNew! !

!ImperiumPonteP3Client class methodsFor: 'ligacao'!
ligar
	"Registra esta classe como P3Client (so se nao houver um P3 de verdade)."
	| atual |
	atual := Smalltalk at: #P3Client ifAbsent: [nil].
	(atual notNil and: [atual ~~ self]) ifTrue: [^ 'ja existe um P3Client de verdade; nada foi feito'].
	Smalltalk at: #P3Client put: self.
	^ 'P3Client = ImperiumPonteP3Client (ponte FFI)'! !

!ImperiumPonteP3Client class methodsFor: 'ligacao'!
desligar
	(Smalltalk at: #P3Client ifAbsent: [nil]) == self ifTrue: [Smalltalk removeKey: #P3Client].
	^ 'P3Client retirado'! !

!ImperiumPonteP3Client methodsFor: 'protocolo P3'!
url: u
	url := u! !

!ImperiumPonteP3Client methodsFor: 'protocolo P3'!
connect
	ponte := ImperiumPontePg new.
	ponte limitePadrao: nil.
	ponte conectar! !

!ImperiumPonteP3Client methodsFor: 'protocolo P3'!
isConnected
	^ ponte notNil and: [ponte estaConectado]! !

!ImperiumPonteP3Client methodsFor: 'protocolo P3'!
close
	ponte notNil ifTrue: [ponte fecharFotografia; desconectar].
	ponte := nil! !

!ImperiumPonteP3Client methodsFor: 'protocolo P3'!
execute: sql
	| w |
	w := ImperiumPontePg palavras: sql.
	w isEmpty ifTrue: [^ nil].
	w first = 'set' ifTrue: [^ nil].
	(#('start' 'begin') includes: w first) ifTrue: [^ ponte abrirFotografia].
	(#('commit' 'rollback' 'end' 'abort') includes: w first) ifTrue: [^ ponte fecharFotografia].
	^ self query: sql! !

!ImperiumPonteP3Client methodsFor: 'protocolo P3'!
query: sql
	^ ponte query: sql args: #() limite: nil! !

!ImperiumPonteP3Client methodsFor: 'protocolo P3'!
format: sql
	^ ImperiumPonteP3Formato new ponte: ponte sql: sql! !

!ImperiumPonteP3Client methodsFor: 'acesso'!
ponte
	^ ponte! !

!ImperiumPonteP3Client methodsFor: 'impressao'!
printOn: aStream
	aStream nextPutAll: 'ImperiumPonteP3Client sobre '; print: ponte! !

!ImperiumPonteP3Formato methodsFor: 'acesso'!
ponte: p sql: s
	ponte := p. sql := s! !

!ImperiumPonteP3Formato methodsFor: 'protocolo P3'!
query: valores
	^ ponte query: sql args: valores limite: nil! !

!ImperiumPonteP3Formato methodsFor: 'impressao'!
printOn: aStream
	aStream nextPutAll: 'ImperiumPonteP3Formato '; print: sql! !

!ImperiumPgResultado methodsFor: 'protocolo P3'!
hasDescriptions
	^ colunas notEmpty! !

!ImperiumPgResultado methodsFor: 'protocolo P3'!
columnNames
	^ colunas! !

!ImperiumPgResultado methodsFor: 'protocolo P3'!
data
	^ linhas! !
