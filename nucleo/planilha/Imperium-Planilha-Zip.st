'Imperium-Planilha-Zip: zip (ImperiumZip, ImperiumZipNovo) e XML (ImperiumXml) em Smalltalk puro, base do .xlsx e de qualquer pacote do Office. Requer o pacote Compression e a família Caixa. 26/12/2026.'!

Object subclass: #ImperiumZip
	instanceVariableNames: 'caminho partes'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Planilha'!

Object subclass: #ImperiumZipNovo
	instanceVariableNames: 'arquivo'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Planilha'!

Object subclass: #ImperiumXml
	instanceVariableNames: 'nome atributos filhos'
	classVariableNames: 'Fins'
	poolDictionaries: ''
	category: 'Imperium-Planilha'!

!ImperiumZip commentStamp: 'W06 26/Dec/2026' prior: 0!
Pacote zip (.xlsx, .docx, .zip) aberto só para leitura: ImperiumZip em: 'C:\x\a.xlsx'. nomes, tem:, tamanhoDe:, bytesDe:, textoDe:, xmlDe:, janelasDe:tamanho:do: (parte grande em pedaços). Lê só o índice do arquivo e o pedaço da parte pedida, e confere o CRC-32 de cada parte.!

!ImperiumZipNovo commentStamp: 'W06 26/Dec/2026' prior: 0!
Zip novo: (ImperiumZipNovo new) add: 'a/b.xml' texto: '...'; gravarEm: 'C:\x\n.zip'. Nunca grava sobre arquivo que existe.!

!ImperiumXml commentStamp: 'W06 26/Dec/2026' prior: 0!
Elemento de XML: ImperiumXml ler: bytesOuTexto -> a raiz. nome (sem prefixo), em: 'atributo' (nome sem prefixo ou completo, 'r:id'), filhos (elementos e textos, na ordem), elementos, elementos: 'c', primeiro: 'v', todos: 't' (em qualquer nível), texto. Para parte pequena; aba de planilha é lida pela ImperiumLeitorDeAba, em fluxo.!

!ImperiumZip class methodsFor: 'abrir'!
em: umCaminho
	^self new setCaminho: umCaminho! !

!ImperiumZip methodsFor: 'private'!
setCaminho: umCaminho
	"Lê o índice (diretório central), no fim do arquivo"
	| tam cauda i n ini p nome dir ne nx nc |
	caminho := ImperiumCaminho absoluto: umCaminho.
	(ImperiumCaminho existe: caminho) ifFalse: [^ImperiumErro signal: 'o arquivo não existe: ' , caminho].
	tam := (ImperiumItem em: caminho) tamanho.
	cauda := self trecho: (tam - 66000 max: 0) tamanho: (tam min: 66000).
	i := cauda size - 21.
	[i > 0 and: [((cauda at: i) = 80 and: [(cauda at: i + 1) = 75 and: [(cauda at: i + 2) = 5 and: [(cauda at: i + 3) = 6]]]) not]] whileTrue: [i := i - 1].
	i < 1 ifTrue: [^ImperiumErro signal: 'não é zip nem .xlsx (ou está protegido por senha, ou é .xls): ' , caminho].
	n := cauda uint16At: i + 10.
	ini := cauda uint32At: i + 16.
	(n = 16rFFFF or: [ini = 16rFFFFFFFF]) ifTrue: [^ImperiumErro signal: 'zip64 (mais de 65 mil partes ou 4 GB) não é lido: ' , caminho].
	dir := self trecho: ini tamanho: (cauda uint32At: i + 12).
	partes := OrderedDictionary new.
	p := 1.
	n timesRepeat: [
		(dir uint32At: p) = 16r02014B50 ifFalse: [^ImperiumErro signal: 'índice do zip estragado: ' , caminho].
		ne := dir uint16At: p + 28. nx := dir uint16At: p + 30. nc := dir uint16At: p + 32.
		nome := ImperiumTexto deBytes: (dir copyFrom: p + 46 to: p + 45 + ne).
		"posição, tamanho no zip, tamanho real, método, crc"
		partes at: nome put: {dir uint32At: p + 42. dir uint32At: p + 20. dir uint32At: p + 24. dir uint16At: p + 10. dir uint32At: p + 16}.
		p := p + 46 + ne + nx + nc]! !

!ImperiumZip methodsFor: 'private'!
trecho: posicao tamanho: n
	"n bytes do arquivo a partir da posição (0 = começo)"
	| h buf lidos sobre |
	n = 0 ifTrue: [^ByteArray new].
	h := ImperiumCaixaWin abreLeitura: caminho.
	[buf := ByteArray new: n.
	 lidos := ByteArray new: 4.
	 sobre := ByteArray new: 32.
	 sobre uint32At: 17 put: (posicao bitAnd: 16rFFFFFFFF); uint32At: 21 put: (posicao bitShift: -32).
	 ((ImperiumWin32 le: h buffer: buf tamanho: n lidos: lidos sobreposto: sobre) ~= 0 and: [(lidos uint32At: 1) = n])
		ifFalse: [^ImperiumErro signal: 'a leitura falhou no meio de ' , caminho]]
			ensure: [ImperiumWin32 fecha: h].
	^buf! !

!ImperiumZip methodsFor: 'private'!
ficha: nome
	^partes at: nome ifAbsent: [ImperiumErro signal: 'o pacote não tem a parte ' , nome]! !

!ImperiumZip methodsFor: 'private'!
compactadoDe: ficha
	| cab |
	cab := self trecho: ficha first tamanho: 30.
	(cab uint32At: 1) = 16r04034B50 ifFalse: [^ImperiumErro signal: 'o arquivo mudou depois de aberto ou está estragado: ' , caminho].
	^self trecho: ficha first + 30 + (cab uint16At: 27) + (cab uint16At: 29) tamanho: ficha second! !

!ImperiumZip methodsFor: 'acesso'!
caminho
	^caminho! !

!ImperiumZip methodsFor: 'acesso'!
nomes
	^partes keys asArray! !

!ImperiumZip methodsFor: 'acesso'!
tem: nome
	^nome notNil and: [partes includesKey: nome]! !

!ImperiumZip methodsFor: 'acesso'!
tamanhoDe: nome
	"bytes depois de aberto; 0 se a parte não existe"
	^(self tem: nome) ifTrue: [(partes at: nome) third] ifFalse: [0]! !

!ImperiumZip methodsFor: 'ler'!
bytesDe: nome
	"A parte inteira, com o CRC conferido"
	| f saida pos |
	f := self ficha: nome.
	saida := ByteArray new: f third.
	pos := 1.
	self pedacosDe: nome do: [:b :k | saida replaceFrom: pos to: pos + k - 1 with: b startingAt: 1. pos := pos + k].
	^saida! !

!ImperiumZip methodsFor: 'ler'!
textoDe: nome
	^ImperiumTexto deBytes: (self bytesDe: nome)! !

!ImperiumZip methodsFor: 'ler'!
xmlDe: nome
	^ImperiumXml ler: (self bytesDe: nome)! !

!ImperiumZip methodsFor: 'ler'!
inicioDe: nome tamanho: n
	"os n primeiros bytes da parte (ou menos)"
	self pedacosDe: nome do: [:b :k | ^b copyFrom: 1 to: (n min: k)].
	^ByteArray new! !

!ImperiumZip methodsFor: 'ler'!
pedacosDe: nome do: umBloco
	"O bloco recebe um buffer (reaproveitado) e quantos bytes valem; no fim confere tamanho e CRC"
	| f fonte s buf k crc total |
	f := self ficha: nome.
	fonte := self compactadoDe: f.
	crc := 16rFFFFFFFF. total := 0.
	f fourth = 0
		ifTrue: [
			crc := ZipWriteStream updateCrc: crc from: 1 to: fonte size in: fonte.
			total := fonte size.
			umBloco value: fonte value: total]
		ifFalse: [
			f fourth = 8 ifFalse: [^ImperiumErro signal: 'compressão que não é a comum do zip (método ' , f fourth printString , ') em ' , nome].
			s := FastInflateStream on: fonte.
			buf := ByteArray new: 65536.
			[s atEnd] whileFalse: [
				k := (s nextInto: buf) size.
				crc := ZipWriteStream updateCrc: crc from: 1 to: k in: buf.
				total := total + k.
				umBloco value: buf value: k]].
	(total = f third and: [(crc bitXor: 16rFFFFFFFF) = f fifth]) ifFalse: [^ImperiumErro signal: 'parte estragada (CRC não confere): ' , nome , ' em ' , caminho]! !

!ImperiumZip methodsFor: 'ler'!
janelasDe: nome tamanho: maximo do: umBloco
	"Parte grande sem abrir inteira na memória: o bloco recebe (janela, fim, éAÚltima) e devolve quantos bytes já usou;
	 o resto volta no começo da janela seguinte. Se não usar nada, a janela cresce."
	| tam janela cheio usado falta |
	tam := self tamanhoDe: nome.
	tam <= maximo ifTrue: [umBloco value: (self bytesDe: nome) value: tam value: true. ^self].
	janela := ByteArray new: maximo + 65536.
	cheio := 0. falta := tam.
	self pedacosDe: nome do: [:b :k |
		cheio + k > janela size ifTrue: [ | maior |
			maior := ByteArray new: janela size * 2.
			maior replaceFrom: 1 to: cheio with: janela startingAt: 1.
			janela := maior].
		janela replaceFrom: cheio + 1 to: cheio + k with: b startingAt: 1.
		cheio := cheio + k. falta := falta - k.
		(cheio >= maximo or: [falta = 0]) ifTrue: [
			usado := umBloco value: janela value: cheio value: falta = 0.
			(usado > 0 and: [falta > 0]) ifTrue: [
				janela replaceFrom: 1 to: cheio - usado with: janela startingAt: usado + 1.
				cheio := cheio - usado]]]! !

!ImperiumZip methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'ImperiumZip '; nextPutAll: (ImperiumCaminho nome: caminho); nextPutAll: ' ('; print: partes size; nextPutAll: ' partes)'! !

!ImperiumZipNovo methodsFor: 'montar'!
add: nome bytes: bytes
	arquivo ifNil: [arquivo := ZipArchive new].
	(arquivo addString: bytes as: nome) desiredCompressionMethod: ZipArchive compressionDeflated! !

!ImperiumZipNovo methodsFor: 'montar'!
add: nome texto: umTexto
	self add: nome bytes: (ImperiumTexto bytesDe: umTexto)! !

!ImperiumZipNovo methodsFor: 'gravar'!
bytes
	| ws |
	arquivo ifNil: [^ImperiumErro signal: 'zip sem nenhuma parte'].
	ws := ReadWriteStream on: (ByteArray new: 65536).
	arquivo writeTo: ws.
	^ws contents! !

!ImperiumZipNovo methodsFor: 'gravar'!
gravarEm: umCaminho
	(ImperiumArquivo em: umCaminho) gravar: self bytes.
	^umCaminho! !

!ImperiumXml class methodsFor: 'ler'!
ler: bytesOuTexto
	"Answer o elemento raiz. Erro em uma linha se o XML estiver malformado."
	| b n p pilha raiz i j k nome no fim atrs |
	b := ImperiumTexto paraUtf8: (ImperiumTexto bytesDe: bytesOuTexto).
	n := b size. p := 1.
	pilha := OrderedCollection new.
	[p <= n and: [(i := ByteArray indexOfByte: 60 inBytes: b startingAt: p) > 0]] whileTrue: [
		(i > p and: [pilha notEmpty]) ifTrue: [pilha last addTexto: (self texto: b de: p ate: i - 1)].
		i = n ifTrue: [^self malformado].
		k := b at: i + 1.
		k = 63 "<?" ifTrue: [p := (self acha: '?>' em: b de: i) + 2]
		ifFalse: [k = 33 "<!!"
			ifTrue: [
				(self acha: '<!![CDATA[' em: b aqui: i)
					ifTrue: [
						j := self acha: ']]>' em: b de: i.
						pilha notEmpty ifTrue: [pilha last addTexto: (self quebras: (self cru: b de: i + 9 ate: j - 1))].
						p := j + 3]
					ifFalse: [
						(self acha: '<!!--' em: b aqui: i)
							ifTrue: [p := (self acha: '-->' em: b de: i + 4) + 3]
							ifFalse: [p := (self acha: '>' em: b de: i) + 1]]]
			ifFalse: [k = 47 "</"
				ifTrue: [
					fim := ByteArray indexOfByte: 62 inBytes: b startingAt: i.
					(fim = 0 or: [pilha isEmpty]) ifTrue: [^self malformado].
					pilha removeLast.
					p := fim + 1]
				ifFalse: [
					j := i + 1.
					[j <= n and: [(#[9 10 13 32 47 62] includes: (b at: j)) not]] whileTrue: [j := j + 1].
					nome := self cru: b de: i + 1 ate: j - 1.
					atrs := self atributosDe: b desde: j.
					j := atrs second.
					no := self new setNome: nome atributos: atrs first.
					pilha isEmpty ifTrue: [raiz ifNil: [raiz := no]] ifFalse: [pilha last add: no].
					(b at: j) = 47 ifTrue: [j := j + 1] ifFalse: [pilha addLast: no].
					p := j + 1]]]].
	(raiz isNil or: [pilha notEmpty]) ifTrue: [^self malformado].
	^raiz! !

!ImperiumXml class methodsFor: 'private'!
malformado
	^ImperiumErro signal: 'XML malformado'! !

!ImperiumXml class methodsFor: 'private'!
acha: marca em: b de: i
	| r |
	r := String findSubstring: marca in: b startingAt: i matchTable: String caseSensitiveOrder.
	^r = 0 ifTrue: [self malformado] ifFalse: [r]! !

!ImperiumXml class methodsFor: 'private'!
acha: marca em: b aqui: i
	i + marca size - 1 <= b size ifFalse: [^false].
	1 to: marca size do: [:k | (b at: i + k - 1) = (marca at: k) codePoint ifFalse: [^false]].
	^true! !

!ImperiumXml class methodsFor: 'private'!
atributosDe: b desde: inicio
	"Array de {nome. valor. nome. valor...} e a posição do > ou do / que fecha"
	| j n lista ini asp fim nome |
	j := inicio. n := b size.
	lista := nil.
	[[j <= n and: [(b at: j) <= 32]] whileTrue: [j := j + 1].
	 j > n ifTrue: [^self malformado].
	 (b at: j) = 62 or: [(b at: j) = 47]] whileFalse: [
		ini := j.
		[j <= n and: [(b at: j) ~= 61]] whileTrue: [j := j + 1].
		j >= n ifTrue: [^self malformado].
		nome := (self cru: b de: ini ate: j - 1) withBlanksTrimmed.
		j := j + 1.
		[(b at: j) <= 32] whileTrue: [j := j + 1].
		asp := b at: j.
		fim := ByteArray indexOfByte: asp inBytes: b startingAt: j + 1.
		((asp = 34 or: [asp = 39]) and: [fim > 0]) ifFalse: [^self malformado].
		lista ifNil: [lista := OrderedCollection new].
		lista add: nome; add: (self valor: b de: j + 1 ate: fim - 1).
		j := fim + 1].
	^{lista ifNil: [#()] ifNotNil: [lista asArray]. j}! !

!ImperiumXml class methodsFor: 'texto'!
cru: b de: i ate: j
	"Texto dos bytes UTF-8, sem traduzir nada"
	| t |
	j < i ifTrue: [^''].
	t := b copyFrom: i to: j.
	^(String isAscii: t) ifTrue: [t asString] ifFalse: [UnicodeString fromUtf8Bytes: t]! !

!ImperiumXml class methodsFor: 'texto'!
quebras: t
	"Regra do XML: CRLF e CR sozinho viram LF"
	(t includes: Character cr) ifFalse: [^t].
	^(t copyReplaceAll: String crlfString with: String lfString) copyReplaceAll: String crString with: String lfString! !

!ImperiumXml class methodsFor: 'texto'!
texto: b de: i ate: j
	"Conteúdo de elemento: quebras normalizadas e entidades traduzidas"
	| t |
	t := self cru: b de: i ate: j.
	t isEmpty ifTrue: [^t].
	^self entidades: (self quebras: t)! !

!ImperiumXml class methodsFor: 'texto'!
valor: b de: i ate: j
	"Valor de atributo: quebra e tabulação viram espaço"
	| t |
	t := self quebras: (self cru: b de: i ate: j).
	((t includes: Character lf) or: [t includes: Character tab]) ifTrue: [
		t := t collect: [:c | (c = Character lf or: [c = Character tab]) ifTrue: [Character space] ifFalse: [c]]].
	^self entidades: t! !

!ImperiumXml class methodsFor: 'texto'!
entidades: t
	| i fim e n p |
	(t includes: $&) ifFalse: [^t].
	n := t size. p := 1.
	^String streamContents: [:ws |
		[(i := t indexOf: $& startingAt: p ifAbsent: [0]) > 0] whileTrue: [
			ws nextPutAll: (t copyFrom: p to: i - 1).
			fim := t indexOf: $; startingAt: i ifAbsent: [^self malformado].
			e := t copyFrom: i + 1 to: fim - 1.
			ws nextPutAll: (self entidade: e).
			p := fim + 1].
		ws nextPutAll: (t copyFrom: p to: n)]! !

!ImperiumXml class methodsFor: 'private'!
entidade: e
	| c |
	e = 'amp' ifTrue: [^'&'].
	e = 'lt' ifTrue: [^'<'].
	e = 'gt' ifTrue: [^'>'].
	e = 'quot' ifTrue: [^'"'].
	e = 'apos' ifTrue: [^''''].
	(e size > 1 and: [e first = $#]) ifFalse: [^self malformado].
	c := (e second = $x or: [e second = $X])
		ifTrue: [Integer readFrom: (e copyFrom: 3 to: e size) asUppercase readStream base: 16]
		ifFalse: [Integer readFrom: (e copyFrom: 2 to: e size) readStream base: 10].
	^UnicodeString fromUtf8Bytes: (ImperiumTexto utf8DeCodigo: c)! !

!ImperiumXml class methodsFor: 'escrever'!
protege: umTexto
	"Texto pronto para entrar num XML (elemento ou atributo entre aspas); tira os caracteres que o XML não aceita"
	| t |
	t := umTexto asString.
	(t anySatisfy: [:c | c codePoint < 32 and: [c ~= Character tab and: [c ~= Character lf and: [c ~= Character cr]]]])
		ifTrue: [t := t select: [:c | c codePoint >= 32 or: [c = Character tab or: [c = Character lf or: [c = Character cr]]]]].
	(t includes: $&) ifTrue: [t := t copyReplaceAll: '&' with: '&amp;'].
	(t includes: $<) ifTrue: [t := t copyReplaceAll: '<' with: '&lt;'].
	(t includes: $>) ifTrue: [t := t copyReplaceAll: '>' with: '&gt;'].
	(t includes: $") ifTrue: [t := t copyReplaceAll: '"' with: '&quot;'].
	(t includes: Character cr) ifTrue: [t := t copyReplaceAll: String crString with: '&#13;'].
	^t! !

!ImperiumXml methodsFor: 'private'!
setNome: n atributos: a
	nome := n. atributos := a. filhos := #()! !

!ImperiumXml methodsFor: 'private'!
add: umNo
	filhos size = 0 ifTrue: [filhos := OrderedCollection new].
	filhos add: umNo! !

!ImperiumXml methodsFor: 'private'!
addTexto: t
	self add: t! !

!ImperiumXml methodsFor: 'acesso'!
nome
	"sem o prefixo"
	^(nome includes: $:) ifTrue: [nome copyFrom: (nome indexOf: $:) + 1 to: nome size] ifFalse: [nome]! !

!ImperiumXml methodsFor: 'acesso'!
nomeCompleto
	^nome! !

!ImperiumXml methodsFor: 'acesso'!
em: atributo
	"valor ou nil. 'r:id' acha pelo nome completo ou, com outro prefixo, pelo fim ':id'; 'id' só sem prefixo"
	| fim |
	1 to: atributos size by: 2 do: [:i | (atributos at: i) = atributo ifTrue: [^atributos at: i + 1]].
	(atributo includes: $:) ifTrue: [
		fim := atributo copyFrom: (atributo indexOf: $:) to: atributo size.
		1 to: atributos size by: 2 do: [:i | ((atributos at: i) endsWith: fim) ifTrue: [^atributos at: i + 1]]].
	^nil! !

!ImperiumXml methodsFor: 'acesso'!
filhos
	^filhos! !

!ImperiumXml methodsFor: 'acesso'!
elementos
	^filhos reject: [:f | f isString]! !

!ImperiumXml methodsFor: 'acesso'!
elementos: umNome
	^filhos select: [:f | f isString not and: [f nome = umNome]]! !

!ImperiumXml methodsFor: 'acesso'!
primeiro: umNome
	"o primeiro filho com esse nome, ou nil"
	^filhos detect: [:f | f isString not and: [f nome = umNome]] ifNone: [nil]! !

!ImperiumXml methodsFor: 'acesso'!
todos: umNome
	"os elementos com esse nome em qualquer nível abaixo, na ordem do documento"
	| lista |
	lista := OrderedCollection new.
	self poeTodos: umNome em: lista.
	^lista! !

!ImperiumXml methodsFor: 'private'!
poeTodos: umNome em: lista
	filhos do: [:f | f isString ifFalse: [
		f nome = umNome ifTrue: [lista add: f].
		f poeTodos: umNome em: lista]]! !

!ImperiumXml methodsFor: 'acesso'!
texto
	"o texto direto do elemento (sem o dos filhos)"
	^self class junta: (filhos select: [:f | f isString])! !

!ImperiumXml methodsFor: 'acesso'!
textoTodo
	"o texto do elemento e dos filhos, na ordem"
	^self class junta: (filhos collect: [:f | f isString ifTrue: [f] ifFalse: [f textoTodo]])! !

!ImperiumXml methodsFor: 'acesso'!
textoDosT
	"o texto de todos os <t> abaixo (texto rico do Excel)"
	^self class junta: ((self todos: 't') collect: [:t | t texto])! !

!ImperiumXml class methodsFor: 'texto'!
junta: partes
	partes size = 0 ifTrue: [^''].
	partes size = 1 ifTrue: [^partes first].
	^String streamContents: [:ws | partes do: [:p | ws nextPutAll: p]]! !

!ImperiumXml methodsFor: 'printing'!
printOn: aStream
	aStream nextPut: $<; nextPutAll: nome; nextPutAll: '> '; print: atributos size // 2; nextPutAll: ' atributos, '; print: filhos size; nextPutAll: ' filhos'! !
