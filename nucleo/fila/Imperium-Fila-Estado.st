'Imperium-Fila-Estado: arquivo de estado em disco (ImperiumEstado: JSON e texto com os mesmos bytes do Python no Windows, troca de uma vez com .bak, trava por arquivo, relógio). Usado pela fila e pela cascata. Requer nucleo\caixa. 27/12/2026.'!

Object subclass: #ImperiumEstadoWin
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Fila'!

Object subclass: #ImperiumEstado
	instanceVariableNames: ''
	classVariableNames: 'Relogio'
	poolDictionaries: ''
	category: 'Imperium-Fila'!

!ImperiumEstadoWin commentStamp: 'W24 27/Dec/2026' prior: 0!
Só lado da classe: chamadas ao Windows usadas por ImperiumEstado (copiar com a data, trocar de uma vez, apagar a trava, hora).!

!ImperiumEstado commentStamp: 'W24 27/Dec/2026' prior: 0!
Estado em disco (lado da classe). grava:em: escreve o JSON num .tmp, guarda o anterior em .bak e troca de uma vez; gravaTexto:em: escreve texto; le: lê o JSON; comTrava:do: segura um arquivo de trava enquanto o bloco roda. O JSON e o texto saem com os mesmos bytes que o json.dump(ensure_ascii=False, indent=1) e o open(..., 'w') do Python gravam no Windows (UTF-8, CRLF): scripts antigos e Imperium podem usar o mesmo arquivo. relogio: fixa a hora (teste); nil volta ao normal.!

!ImperiumEstadoWin class methodsFor: 'kernel32'!
copiaArquivo: origem para: destino falhaSeExiste: f
	<apicall: int32 'CopyFileW' (byte* byte* int32) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumEstadoWin class methodsFor: 'kernel32'!
moveArquivo: origem para: destino flags: f
	<apicall: int32 'MoveFileExW' (byte* byte* uint32) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumEstadoWin class methodsFor: 'kernel32'!
apagaArquivo: nome
	<apicall: int32 'DeleteFileW' (byte*) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumEstadoWin class methodsFor: 'kernel32'!
horaEm: buf
	<apicall: void 'GetSystemTimeAsFileTime' (byte*) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumEstado class methodsFor: 'relogio'!
agora
	"'27/12/2026 01:15'"
	^Relogio ifNil: [ImperiumTexto data: DateAndTime now]! !

!ImperiumEstado class methodsFor: 'relogio'!
relogio: umTexto
	"Fixa a hora que vai para os arquivos (para teste); nil = hora do computador"
	Relogio := umTexto! !

!ImperiumEstado class methodsFor: 'relogio'!
relogioFixado
	^Relogio notNil! !

!ImperiumEstado class methodsFor: 'relogio'!
momento
	"agora, em unidades de 100 ns desde 1601 (UTC), a mesma medida do ImperiumItem>>quando"
	| b |
	b := ByteArray new: 8.
	ImperiumEstadoWin horaEm: b.
	^((b uint32At: 5) bitShift: 32) + (b uint32At: 1)! !

!ImperiumEstado class methodsFor: 'json'!
le: umCaminho
	"objeto -> OrderedDictionary, lista -> Array"
	^(ImperiumJson deArquivo: umCaminho) dado! !

!ImperiumEstado class methodsFor: 'json'!
bytesDe: umObjeto
	"JSON em UTF-8, recuo de 1 espaço, linhas em CRLF"
	| ws |
	ws := WriteStream on: (ByteArray new: 4096).
	self escreve: umObjeto em: ws nivel: 0.
	^ws contents! !

!ImperiumEstado class methodsFor: 'private'!
escreve: x em: ws nivel: n
	x isNil ifTrue: [^ws nextPutAll: 'null' asByteArray].
	x == true ifTrue: [^ws nextPutAll: 'true' asByteArray].
	x == false ifTrue: [^ws nextPutAll: 'false' asByteArray].
	x isString ifTrue: [^self escreveTexto: x em: ws].
	x isNumber ifTrue: [^ws nextPutAll: x printString asByteArray].
	(x isKindOf: Dictionary) ifTrue: [^self escreveObjeto: x em: ws nivel: n].
	(x isKindOf: Collection) ifTrue: [^self escreveLista: x em: ws nivel: n].
	^ImperiumErro signal: 'ImperiumEstado: não sei gravar ' , x class name , ' em JSON'! !

!ImperiumEstado class methodsFor: 'private'!
escreveObjeto: d em: ws nivel: n
	| primeiro |
	d isEmpty ifTrue: [^ws nextPutAll: '{}' asByteArray].
	ws nextPut: 123.
	primeiro := true.
	d keysAndValuesDo: [:k :v |
		primeiro ifFalse: [ws nextPut: 44].
		primeiro := false.
		self quebra: ws nivel: n + 1.
		self escreveTexto: k asString em: ws.
		ws nextPut: 58; nextPut: 32.
		self escreve: v em: ws nivel: n + 1].
	self quebra: ws nivel: n.
	ws nextPut: 125! !

!ImperiumEstado class methodsFor: 'private'!
escreveLista: c em: ws nivel: n
	| primeiro |
	c isEmpty ifTrue: [^ws nextPutAll: '[]' asByteArray].
	ws nextPut: 91.
	primeiro := true.
	c do: [:v |
		primeiro ifFalse: [ws nextPut: 44].
		primeiro := false.
		self quebra: ws nivel: n + 1.
		self escreve: v em: ws nivel: n + 1].
	self quebra: ws nivel: n.
	ws nextPut: 93! !

!ImperiumEstado class methodsFor: 'private'!
quebra: ws nivel: n
	ws nextPut: 13; nextPut: 10.
	n timesRepeat: [ws nextPut: 32]! !

!ImperiumEstado class methodsFor: 'private'!
escreveTexto: s em: ws
	"Os trechos sem escape vão de uma vez (primitiva)"
	| b i pos c |
	b := ImperiumTexto bytesDe: s.
	ws nextPut: 34.
	pos := 1.
	[pos <= b size and: [(i := ByteArray findFirstInBytes: b inSet: ImperiumLeitorJson especiais startingAt: pos) > 0]] whileTrue: [
		i > pos ifTrue: [ws nextPutAll: (b copyFrom: pos to: i - 1)].
		c := b at: i.
		ws nextPutAll: (self escapeDe: c) asByteArray.
		pos := i + 1].
	pos <= b size ifTrue: [ws nextPutAll: (b copyFrom: pos to: b size)].
	ws nextPut: 34! !

!ImperiumEstado class methodsFor: 'private'!
escapeDe: c
	c = 34 ifTrue: [^'\"'].
	c = 92 ifTrue: [^'\\'].
	c = 10 ifTrue: [^'\n'].
	c = 13 ifTrue: [^'\r'].
	c = 9 ifTrue: [^'\t'].
	c = 8 ifTrue: [^'\b'].
	c = 12 ifTrue: [^'\f'].
	^'\u00' , (String with: ('0123456789abcdef' at: c // 16 + 1) with: ('0123456789abcdef' at: c \\ 16 + 1))! !

!ImperiumEstado class methodsFor: 'gravar'!
grava: umObjeto em: umCaminho
	"JSON: escreve ao lado (.tmp), guarda o anterior em .bak e troca de uma vez"
	| tmp |
	tmp := umCaminho , '.tmp'.
	self poe: (self bytesDe: umObjeto) em: tmp.
	(ImperiumCaminho existe: umCaminho) ifTrue: [self copia: umCaminho para: umCaminho , '.bak'].
	self tenta: 'trocar ' , umCaminho com: [
		ImperiumEstadoWin moveArquivo: (self w: tmp) para: (self w: umCaminho) flags: 1]! !

!ImperiumEstado class methodsFor: 'gravar'!
gravaTexto: umTexto em: umCaminho
	"Texto em UTF-8 com CRLF, por cima do que houver"
	self poe: (self comCRLF: umTexto) em: umCaminho! !

!ImperiumEstado class methodsFor: 'gravar'!
copia: origem para: destino
	"Por cima do que houver, com a data do original"
	self tenta: 'copiar ' , origem , ' para ' , destino com: [
		ImperiumEstadoWin copiaArquivo: (self w: origem) para: (self w: destino) falhaSeExiste: 0]! !

!ImperiumEstado class methodsFor: 'private'!
comCRLF: umTexto
	| b ws i pos |
	b := ImperiumTexto bytesDe: umTexto.
	ws := WriteStream on: (ByteArray new: b size + 256).
	pos := 1.
	[pos <= b size and: [(i := ByteArray indexOfByte: 10 inBytes: b startingAt: pos) > 0]] whileTrue: [
		i > pos ifTrue: [ws nextPutAll: (b copyFrom: pos to: i - 1)].
		ws nextPut: 13; nextPut: 10.
		pos := i + 1].
	pos <= b size ifTrue: [ws nextPutAll: (b copyFrom: pos to: b size)].
	^ws contents! !

!ImperiumEstado class methodsFor: 'private'!
w: umCaminho
	^ImperiumCaixaWin w: (ImperiumCaminho longo: umCaminho)! !

!ImperiumEstado class methodsFor: 'private'!
tenta: acao com: umBloco
	"O bloco devolve 0 quando o Windows recusa. Arquivo ocupado por um instante (outro programa lendo, Drive sincronizando) é tentado de novo por até 3 s"
	| erro |
	1 to: 15 do: [:k |
		umBloco value ~= 0 ifTrue: [^self].
		erro := ImperiumWin32 ultimoErro.
		(#(5 32 33) includes: erro) ifFalse: [^ImperiumErro signal: 'não consegui ' , acao , ' (erro ' , erro printString , ' do Windows)'].
		(Delay forMilliseconds: 200) wait].
	^ImperiumErro signal: 'não consegui ' , acao , ': arquivo ocupado por outro programa (erro ' , erro printString , ' do Windows)'! !

!ImperiumEstado class methodsFor: 'private'!
poe: bytes em: umCaminho
	"Zera e escreve no próprio arquivo (sem apagar antes: armadilha do Google Drive)"
	| h |
	self tenta: 'gravar ' , umCaminho com: [
		h := ImperiumCaixaWin abre: (self w: umCaminho) acesso: 16r40000000 partilha: 3 seguranca: nil criacao: 2 flags: 128 modelo: 0.
		h = -1 ifTrue: [0] ifFalse: [1]].
	self escreve: bytes no: h de: umCaminho! !

!ImperiumEstado class methodsFor: 'private'!
escreve: bytes no: h de: umCaminho
	| escritos |
	escritos := ByteArray new: 4.
	[(bytes isEmpty or: [
		(ImperiumWin32 escreve: h buffer: bytes tamanho: bytes size escritos: escritos sobreposto: nil) ~= 0 and: [(escritos uint32At: 1) = bytes size]])
			ifFalse: [ImperiumErro signal: 'a gravação falhou no meio de ' , umCaminho]]
		ensure: [ImperiumWin32 fecha: h]! !

!ImperiumEstado class methodsFor: 'trava'!
comTrava: umCaminho do: umBloco
	"Só um por vez, entre programas: cria o arquivo de trava (só se não existir), roda o bloco e apaga. Espera até 60 s; trava com mais de 120 s é de processo que caiu e é retirada"
	| h erro velha |
	1 to: 120 do: [:k |
		h := ImperiumCaixaWin abre: (self w: umCaminho) acesso: 16r40000000 partilha: 3 seguranca: nil criacao: 1 flags: 128 modelo: 0.
		h = -1
			ifFalse: [
				^[self escreve: (ImperiumTexto bytesDe: ImperiumWin32 idDoProcessoAtual printString , ' ' , self agora) no: h de: umCaminho.
				  umBloco value] ensure: [self apaga: umCaminho]]
			ifTrue: [
				erro := ImperiumWin32 ultimoErro.
				(#(5 32 80 183) includes: erro) ifFalse: [
					^ImperiumErro signal: 'não consegui criar a trava ' , umCaminho , ' (erro ' , erro printString , ' do Windows)'].
				velha := [self momento - (ImperiumItem em: umCaminho) quando > 1200000000] on: ImperiumErro do: [:e | e return: false].
				velha
					ifTrue: [ImperiumEstadoWin apagaArquivo: (self w: umCaminho)]
					ifFalse: [(Delay forMilliseconds: 500) wait]]].
	^ImperiumErro signal: 'estado da fila travado (' , umCaminho , '); outro processo está gravando há mais de 60 s.'! !

!ImperiumEstado class methodsFor: 'private'!
apaga: umCaminho
	"Só a trava. Se estiver ocupada, tenta de novo por 1 s; se ficar, vence sozinha em 120 s"
	1 to: 10 do: [:k |
		(ImperiumEstadoWin apagaArquivo: (self w: umCaminho)) ~= 0 ifTrue: [^self].
		(ImperiumCaminho existe: umCaminho) ifFalse: [^self].
		(Delay forMilliseconds: 100) wait]! !

!ImperiumEstado class methodsFor: 'texto'!
completo: umCaminho
	"O caminho absoluto; relativo é recusado (sairia da pasta do servidor, não da de quem chama)"
	| c |
	c := umCaminho asString.
	((c beginsWith: '\\') or: [(c beginsWith: '//') or: [c size >= 3 and: [(c at: 2) = $: and: ['\/' includes: (c at: 3)]]]])
		ifFalse: [^ImperiumErro signal: 'o caminho tem de ser completo (C:\...): ' , c].
	^ImperiumCaminho absoluto: c! !

!ImperiumEstado class methodsFor: 'texto'!
cheio: x
	"false para nil, false, 0 e texto ou lista vazia"
	(x isNil or: [x == false or: [x = 0]]) ifTrue: [^false].
	^((x isString or: [x isKindOf: Collection]) and: [x isEmpty]) not! !

!ImperiumEstado class methodsFor: 'texto'!
junta: lista com: separador
	^String streamContents: [:ws |
		lista do: [:x | ws nextPutAll: x asString] separatedBy: [ws nextPutAll: separador]]! !

!ImperiumEstado class methodsFor: 'texto'!
apara: umTexto
	"Sem espaços nas pontas, com os mesmos caracteres do strip do Python (inclui o espaço que não quebra)"
	| a b branco |
	branco := [:c | | n | n := c codePoint.
		(n between: 9 and: 13) or: [(n between: 28 and: 32) or: [n = 133 or: [n = 160 or: [n = 5760 or: [(n between: 8192 and: 8202)
			or: [n = 8232 or: [n = 8233 or: [n = 8239 or: [n = 8287 or: [n = 12288]]]]]]]]]]].
	a := 1. b := umTexto size.
	[a <= b and: [branco value: (umTexto at: a)]] whileTrue: [a := a + 1].
	[b >= a and: [branco value: (umTexto at: b)]] whileTrue: [b := b - 1].
	^umTexto copyFrom: a to: b! !

!ImperiumEstado class methodsFor: 'texto'!
aspas: umTexto
	"Texto entre aspas simples como o Python mostra numa lista"
	| q |
	q := ((umTexto includes: $') and: [(umTexto includes: $") not]) ifTrue: [$"] ifFalse: [$'].
	^String streamContents: [:ws |
		ws nextPut: q.
		umTexto do: [:c | | n |
			n := c codePoint.
			c = $\ ifTrue: [ws nextPutAll: '\\'] ifFalse: [
			c = q ifTrue: [ws nextPut: $\; nextPut: c] ifFalse: [
			n = 10 ifTrue: [ws nextPutAll: '\n'] ifFalse: [
			n = 13 ifTrue: [ws nextPutAll: '\r'] ifFalse: [
			n = 9 ifTrue: [ws nextPutAll: '\t'] ifFalse: [
			(n < 32 or: [n between: 127 and: 160])
				ifTrue: [ws nextPutAll: '\x'; nextPut: ('0123456789abcdef' at: n // 16 + 1); nextPut: ('0123456789abcdef' at: n \\ 16 + 1)]
				ifFalse: [ws nextPut: c]]]]]]].
		ws nextPut: q]! !

!ImperiumEstado class methodsFor: 'texto'!
listaPython: textos
	"['A', 'B']"
	^'[' , (self junta: (textos collect: [:t | self aspas: t]) com: ', ') , ']'! !
