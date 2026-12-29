'ImperiumAcadPdf: junta num arquivo só os PDFs de folha que o AutoCAD plota (DWG To PDF), sem programa externo. Categoria Imperium-Cad.'!

Object subclass: #ImperiumAcadPdf
	instanceVariableNames: 'saida posicoes proximo'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!

!ImperiumAcadPdf commentStamp: '' prior: 0!
Junta PDFs de uma folha gerados pelo DWG To PDF num só arquivo, sem programa externo: ImperiumAcadPdf junta: caminhos em: destino. Só lê PDF com tabela xref simples (a do DWG To PDF); outro PDF dá erro em uma linha.!

!ImperiumAcadPdf class methodsFor: 'juntar'!
junta: caminhos em: destino
	^self new junta: caminhos em: destino! !

!ImperiumAcadPdf methodsFor: 'juntar'!
junta: caminhos em: destino
	"objetos 1 (catálogo) e 2 (lista de páginas) são novos; os de cada arquivo são renumerados"
	| paginas xref |
	saida := WriteStream on: (ByteArray new: 1000000). posicoes := Dictionary new. proximo := 3. paginas := OrderedCollection new.
	self poe: '%PDF-1.7' , String lfString.
	caminhos do: [:c | paginas addAll: (self copia: c)].
	self objeto: 1 texto: '<< /Type /Catalog /Pages 2 0 R /PageLayout /SinglePage >>'.
	self objeto: 2 texto: '<< /Type /Pages /Count ' , paginas size printString , ' /Kids [' ,
		(paginas inject: '' into: [:a :p | a , p printString , ' 0 R ']) , '] >>'.
	xref := saida position.
	self poe: 'xref' , String lfString , '0 ' , proximo printString , String lfString , '0000000000 65535 f ' , String lfString.
	1 to: proximo - 1 do: [:n | (posicoes at: n ifAbsent: [nil])
		ifNil: [self poe: '0000000000 00000 f ' , String lfString]
		ifNotNil: [:p | self poe: (p printString padded: #left to: 10 with: $0) , ' 00000 n ' , String lfString]].
	self poe: 'trailer << /Size ' , proximo printString , ' /Root 1 0 R >>' , String lfString , 'startxref' , String lfString , xref printString , String lfString , '%%EOF' , String lfString.
	destino asFileEntry forceWriteStreamDo: [:s | s binary. s nextPutAll: saida contents].
	^paginas size! !

!ImperiumAcadPdf methodsFor: 'juntar'!
poe: texto
	saida nextPutAll: texto asByteArray! !

!ImperiumAcadPdf methodsFor: 'juntar'!
objeto: n texto: t
	posicoes at: n put: saida position.
	self poe: n printString , ' 0 obj' , String lfString , t , String lfString , 'endobj' , String lfString! !

!ImperiumAcadPdf methodsFor: 'juntar'!
copia: caminho
	"copia os objetos vivos do arquivo (menos catálogo, páginas-mãe, índice e metadados); answer os números das páginas"
	| b s ini linhas n desloca pos ordem fim paginas |
	b := caminho asFileEntry readStreamDo: [:z | z binary. z upToEnd].
	s := b asString.
	ini := (s copyFrom: (self ultimo: 'startxref' em: s) + 9 to: s size) withBlanksTrimmed. ini := (ini findTokens: String crlfString) first asNumber.
	linhas := (s copyFrom: ini + 1 to: s size) findTokens: String crlfString.
	linhas first withBlanksTrimmed = 'xref' ifFalse: [self error: 'PDF sem tabela xref simples: ' , caminho].
	n := ((linhas second findTokens: ' ') second) asNumber.
	pos := Dictionary new.
	1 to: n - 1 do: [:k | | l | l := (linhas at: k + 3) findTokens: ' '. l third first = $n ifTrue: [pos at: k put: l first asNumber]].
	desloca := proximo - 1. proximo := proximo + n - 1.
	ordem := (pos associations sort: [:x :y | x value <= y value]) asArray.
	paginas := OrderedCollection new.
	ordem withIndexDo: [:a :i | | corpo corte cab |
		fim := i = ordem size ifTrue: [ini] ifFalse: [(ordem at: i + 1) value].
		corpo := s copyFrom: a value + 1 to: fim.
		corte := corpo indexOfSubCollection: 'stream' startingAt: 1 ifAbsent: [0].
		cab := corte = 0 ifTrue: [corpo] ifFalse: [corpo copyFrom: 1 to: corte - 1].
		cab := cab copyFrom: (cab indexOfSubCollection: 'obj' startingAt: 1) + 3 to: cab size.
		(#('/Type /Catalog' '/Type /Pages' '/Type /Outlines' '/Type/Metadata' '/Producer' '/Dest [' '/First ') anySatisfy: [:x | cab includesSubString: x]) ifFalse: [
			(cab includesSubString: '/Type /Page ') ifTrue: [
				paginas add: a key + desloca.
				cab := self semPai: cab].
			posicoes at: a key + desloca put: saida position.
			self poe: (a key + desloca) printString , ' 0 obj' , (self renumera: cab por: desloca).
			corte = 0 ifFalse: [saida nextPutAll: (b copyFrom: a value + corte to: fim)]]].
	^paginas! !

!ImperiumAcadPdf methodsFor: 'juntar'!
semPai: cab
	"troca /Parent n 0 R por um marcador que a renumeração não toca"
	| i j |
	i := cab indexOfSubCollection: '/Parent ' startingAt: 1.
	j := cab indexOf: $R startingAt: i ifAbsent: [0].
	^(cab copyFrom: 1 to: i - 1) , '/Parent 2  0 R' , (cab copyFrom: j + 1 to: cab size)! !

!ImperiumAcadPdf methodsFor: 'juntar'!
ultimo: t em: s
	| i k |
	k := 0. i := 0.
	[i := s indexOfSubCollection: t startingAt: i + 1 ifAbsent: [0]. i > 0] whileTrue: [k := i].
	^k! !

!ImperiumAcadPdf methodsFor: 'juntar'!
renumera: t por: desloca
	"n 0 R -> (n + desloca) 0 R"
	| o i |
	o := WriteStream on: String new. i := 1.
	[i <= t size] whileTrue: [ | c j |
		c := t at: i.
		(c isDigit and: [i = 1 or: [((t at: i - 1) isLetter or: [(t at: i - 1) isDigit or: ['.-<' includes: (t at: i - 1)]]) not]])
			ifFalse: [o nextPut: c. i := i + 1]
			ifTrue: [
				j := i. [j <= t size and: [(t at: j) isDigit]] whileTrue: [j := j + 1].
				(j + 3 <= t size and: [(t copyFrom: j to: j + 3) = ' 0 R'])
					ifTrue: [o nextPutAll: ((t copyFrom: i to: j - 1) asNumber + desloca) printString]
					ifFalse: [o nextPutAll: (t copyFrom: i to: j - 1)].
				i := j]].
	^o contents! !
