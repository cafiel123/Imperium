'Imperium-Planilha-Formula: fórmula do Excel arrastada para outra célula (compartilhada) e com as linhas renumeradas (comparação de revisões). 26/12/2026.'!

Object subclass: #ImperiumFormula
	instanceVariableNames: 'texto pecas'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Planilha'!

!ImperiumFormula commentStamp: 'W06 26/Dec/2026' prior: 0!
Fórmula cortada em pedaços: as referências relativas viram número e o resto fica como texto. ImperiumFormula traduz: '=A1+B$2' de: 'C1' para: 'D5' arrasta a fórmula; (ImperiumFormula de: '=A1') linhas: 4 colunas: 1 é a mesma conta para muitas células. Lado da classe: mapeia:aba:mapas: troca o número das linhas citadas, normaliza: tira espaço e caixa para comparar.!

!ImperiumFormula class methodsFor: 'arrastar'!
de: umaFormula
	^self new setTexto: umaFormula! !

!ImperiumFormula class methodsFor: 'arrastar'!
traduz: umaFormula de: origem para: destino
	"'=A1+B$2' de 'C1' para 'D5' -> '=B5+C$2'"
	| a b |
	a := ImperiumEndereco de: origem. b := ImperiumEndereco de: destino.
	^(self de: umaFormula) linhas: b key - a key colunas: b value - a value! !

!ImperiumFormula methodsFor: 'private'!
setTexto: umaFormula
	texto := umaFormula.
	pecas := [self corta] on: ImperiumErro do: [:e | e return: nil]! !

!ImperiumFormula methodsFor: 'arrastar'!
linhas: dl colunas: dc
	"Se alguma referência sair da planilha, ou a fórmula não puder ser cortada, answer a original"
	pecas isNil ifTrue: [^texto].
	^String streamContents: [:ws |
		pecas do: [:p |
			p isString
				ifTrue: [ws nextPutAll: p]
				ifFalse: [ | n |
					p first
						ifTrue: [
							n := p second + dc.
							(n < 1 or: [n > 18278]) ifTrue: [^texto].
							ws nextPutAll: (ImperiumEndereco letra: n)]
						ifFalse: [
							n := p second + dl.
							n < 1 ifTrue: [^texto].
							ws nextPutAll: n printString]]]]! !

!ImperiumFormula methodsFor: 'private'!
falha
	^ImperiumErro signal: 'fórmula que não sei cortar: ' , texto! !

!ImperiumFormula methodsFor: 'private'!
corta
	"As regras de corte são as do Tokenizer do openpyxl"
	| lista i n c atual abertos j guarda |
	lista := OrderedCollection new.
	abertos := OrderedCollection new.
	n := texto size.
	atual := ''.
	guarda := [atual isEmpty ifFalse: [self referencia: atual em: lista. atual := '']].
	(n = 0 or: [texto first ~= $=]) ifTrue: [^{texto}].
	lista add: '='.
	i := 2.
	[i <= n] whileTrue: [
		c := texto at: i.
		((c = $+ or: [c = $-]) and: [self cientifico: atual])
			ifTrue: [atual := atual , c asString. i := i + 1]
			ifFalse: [
				(',;}) +-*/^&=><%' includes: c) | (c = Character lf) ifTrue: [guarda value].
				(c = $" or: [c = $'])
					ifTrue: [
						(atual isEmpty or: [atual last = $:]) ifFalse: [^self falha].
						j := i + 1.
						[j := texto indexOf: c startingAt: j ifAbsent: [^self falha].
						 j < n and: [(texto at: j + 1) = c]] whileTrue: [j := j + 2].
						c = $" ifTrue: [lista add: (texto copyFrom: i to: j)] ifFalse: [atual := atual , (texto copyFrom: i to: j)].
						i := j + 1]
				ifFalse: [c = $[
					ifTrue: [ | nivel |
						nivel := 0. j := i.
						[(texto at: j) = $[ ifTrue: [nivel := nivel + 1].
						 (texto at: j) = $] ifTrue: [nivel := nivel - 1].
						 nivel > 0] whileTrue: [j := j + 1. j > n ifTrue: [^self falha]].
						atual := atual , (texto copyFrom: i to: j).
						i := j + 1]
				ifFalse: [c = $#
					ifTrue: [ | erro |
						(atual isEmpty or: [atual last = $!!]) ifFalse: [^self falha].
						erro := #('#NULL!!' '#DIV/0!!' '#VALUE!!' '#REF!!' '#NAME?' '#NUM!!' '#N/A' '#GETTING_DATA')
							detect: [:e | (texto copyFrom: i to: (i + e size - 1 min: n)) = e] ifNone: [^self falha].
						lista add: atual , erro.
						atual := ''.
						i := i + erro size]
				ifFalse: [(c = Character space or: [c = Character lf])
					ifTrue: [
						lista add: c asString.
						[i <= n and: [(texto at: i) = Character space or: [(texto at: i) = Character lf]]] whileTrue: [i := i + 1]]
				ifFalse: [(c = $( or: [c = ${])
					ifTrue: [
						(c = ${ and: [atual notEmpty]) ifTrue: [^self falha].
						lista add: atual , c asString. atual := ''.
						abertos addLast: c.
						i := i + 1]
				ifFalse: [(c = $) or: [c = $}])
					ifTrue: [
						(abertos notEmpty and: [abertos removeLast = (c = $) ifTrue: [$(] ifFalse: [${])]) ifFalse: [^self falha].
						lista add: c asString.
						i := i + 1]
				ifFalse: [
					(';,+-*/^&=><%' includes: c) ifTrue: [lista add: c asString] ifFalse: [atual := atual , c asString].
					i := i + 1]]]]]]]].
	guarda value.
	^self compacta: lista! !

!ImperiumFormula methodsFor: 'private'!
compacta: lista
	"junta os textos vizinhos"
	| saida ws |
	saida := OrderedCollection new.
	ws := nil.
	lista do: [:p |
		p isString
			ifTrue: [ws ifNil: [ws := WriteStream on: String new]. ws nextPutAll: p]
			ifFalse: [ws ifNotNil: [saida add: ws contents. ws := nil]. saida add: p]].
	ws ifNotNil: [saida add: ws contents].
	^saida asArray! !

!ImperiumFormula methodsFor: 'private'!
cientifico: t
	"1E, 1.5e: o sinal que vem depois faz parte do número"
	| n |
	n := t size.
	(n >= 2 and: [(t last = $E or: [t last = $e]) and: [t first isDigit and: [t first ~= $0]]]) ifFalse: [^false].
	n = 2 ifTrue: [^true].
	^n > 3 and: [(t at: 2) = $. and: [(t copyFrom: 3 to: n - 1) allSatisfy: [:c | c isDigit]]]! !

!ImperiumFormula methodsFor: 'private'!
referencia: t em: lista
	"Parte A1, $A$1, A:C, 1:5, Plan!!A1:B2; o que não é referência entra como texto"
	| i resto partes linhas colunas |
	i := t lastIndexOf: $!! startingAt: t size ifAbsent: [0].
	i > 0 ifTrue: [lista add: (t copyFrom: 1 to: i)].
	resto := i = 0 ifTrue: [t] ifFalse: [t copyFrom: i + 1 to: t size].
	(resto includes: $:) ifFalse: [^self celula: resto em: lista].
	partes := self partes: resto.
	partes size = 2 ifTrue: [
		linhas := partes collect: [:p | self soLinha: p].
		(linhas includes: nil) ifFalse: [lista add: linhas first; add: ':'; add: linhas second. ^self].
		colunas := partes collect: [:p | self soColuna: p].
		(colunas includes: nil) ifFalse: [lista add: colunas first; add: ':'; add: colunas second. ^self]].
	partes do: [:p | self referencia: p em: lista] separatedBy: [lista add: ':']! !

!ImperiumFormula methodsFor: 'private'!
partes: t
	| r ini i |
	r := OrderedCollection new. ini := 1.
	[(i := t indexOf: $: startingAt: ini ifAbsent: [0]) > 0] whileTrue: [r add: (t copyFrom: ini to: i - 1). ini := i + 1].
	r add: (t copyFrom: ini to: t size).
	^r asArray! !

!ImperiumFormula methodsFor: 'private'!
soLinha: p
	"'$5' -> '$5' (fixa); '5' -> {false. 5}; outra coisa -> nil"
	| d |
	d := (p beginsWith: '$') ifTrue: [p copyFrom: 2 to: p size] ifFalse: [p].
	((d size between: 1 and: 7) and: [d first ~= $0 and: [d allSatisfy: [:c | c isDigit]]]) ifFalse: [^nil].
	^d size = p size ifTrue: [{false. d asNumber}] ifFalse: [p]! !

!ImperiumFormula methodsFor: 'private'!
soColuna: p
	| d |
	d := (p beginsWith: '$') ifTrue: [p copyFrom: 2 to: p size] ifFalse: [p].
	((d size between: 1 and: 3) and: [d allSatisfy: [:c | c codePoint < 128 and: [c isLetter]]]) ifFalse: [^nil].
	^d size = p size ifTrue: [{true. ImperiumEndereco coluna: d}] ifFalse: [p]! !

!ImperiumFormula methodsFor: 'private'!
celula: t em: lista
	| i c l |
	i := t findFirst: [:x | x isDigit].
	i > 1 ifTrue: [
		(t at: i - 1) = $$ ifTrue: [i := i - 1].
		i > 1 ifTrue: [
			c := self soColuna: (t copyFrom: 1 to: i - 1).
			c ifNotNil: [l := self soLinha: (t copyFrom: i to: t size)]]].
	(c notNil and: [l notNil]) ifTrue: [lista add: c; add: l] ifFalse: [lista add: t]! !

!ImperiumFormula methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'ImperiumFormula '; nextPutAll: texto! !

!ImperiumFormula class methodsFor: 'comparar'!
normaliza: umaFormula
	"sem espaços e em maiúsculas"
	| t |
	umaFormula isNil ifTrue: [^''].
	t := umaFormula.
	(t anySatisfy: [:c | ImperiumEndereco branco: c codePoint]) ifTrue: [t := t reject: [:c | ImperiumEndereco branco: c codePoint]].
	^t asUppercase! !

!ImperiumFormula class methodsFor: 'comparar'!
mapeia: umaFormula aba: abaAtual mapas: umBloco
	"Troca o número da linha de cada referência. O bloco recebe o nome da aba citada e answer um bloco linha -> linha, ou nil (não mexe).
	 Texto entre aspas não é tocado; na ponta final de uma faixa (Plan!!A1:B2) vale a aba da ponta inicial."
	| n i ws ultimaAba fimTexto p anterior aspa |
	(umaFormula isNil or: [umaFormula isEmpty]) ifTrue: [^umaFormula].
	n := umaFormula size.
	ultimaAba := nil.
	ws := WriteStream on: String new.
	i := 1.
	anterior := nil.
	[i <= n] whileTrue: [ | c |
		c := umaFormula at: i.
		(c = $" and: [(aspa := self fimDasAspas: umaFormula desde: i) > 0])
			ifTrue: [
				ws nextPutAll: (umaFormula copyFrom: i to: aspa).
				i := aspa + 1.
				"depois de um texto recomeça a busca, como se fosse outra fórmula"
				anterior := nil]
			ifFalse: [
				p := ((c = $' or: [c = $$ or: [c = $_ or: [c isLetter or: [c codePoint > 127]]]]) and: [anterior isNil or: [(self palavra: anterior) not and: [anterior ~= $.]]])
					ifTrue: [self referenciaEm: umaFormula desde: i] ifFalse: [nil].
				p isNil
					ifTrue: [ws nextPut: c. anterior := c. i := i + 1]
					ifFalse: [ | nome mapa |
						"p = {nome da aba ou nil. início da coluna. início da linha. fim}"
						nome := p first.
						(nome isNil and: [anterior = $: and: [ultimaAba notNil]]) ifTrue: [nome := ultimaAba] ifFalse: [ultimaAba := nome].
						mapa := umBloco value: (nome ifNil: [abaAtual]).
						fimTexto := p fourth.
						mapa isNil
							ifTrue: [ws nextPutAll: (umaFormula copyFrom: i to: fimTexto)]
							ifFalse: [ | l |
								l := p third.
								(umaFormula at: l) = $$ ifTrue: [l := l + 1].
								ws nextPutAll: (umaFormula copyFrom: i to: l - 1); nextPutAll: (mapa value: (umaFormula copyFrom: l to: fimTexto) asNumber) printString].
						anterior := umaFormula at: fimTexto.
						i := fimTexto + 1]]].
	^ws contents! !

!ImperiumFormula class methodsFor: 'private'!
fimDasAspas: t desde: i
	| j |
	j := i + 1.
	[j := t indexOf: $" startingAt: j ifAbsent: [^0].
	 j < t size and: [(t at: j + 1) = $"]] whileTrue: [j := j + 2].
	^j! !

!ImperiumFormula class methodsFor: 'private'!
palavra: c
	^c isLetter or: [c isDigit or: [c = $_ or: [c codePoint > 169 and: [c codePoint ~= 215 and: [c codePoint ~= 247]]]]]! !

!ImperiumFormula class methodsFor: 'private'!
referenciaEm: t desde: i
	"{aba ou nil. início da coluna. início da linha. fim} da referência que começa em i, ou nil"
	| n j r nome |
	n := t size.
	(t at: i) = $'
		ifTrue: [
			j := i + 1.
			[j := t indexOf: $' startingAt: j ifAbsent: [^nil].
			 j < n and: [(t at: j + 1) = $']] whileTrue: [j := j + 2].
			(j > (i + 1) and: [j < n and: [(t at: j + 1) = $!!]]) ifFalse: [^nil].
			r := (self celulaEm: t desde: j + 2) ifNil: [^nil].
			"o strip das aspas nas pontas é o do script antigo"
			nome := (t copyFrom: i + 1 to: j - 1) copyReplaceAll: '''''' with: ''''.
			^{nome} , r].
	((t at: i) = $$ or: [(t at: i) isDigit]) ifFalse: [
		j := i.
		[j <= n and: [(self palavra: (t at: j)) or: [(t at: j) = $.]]] whileTrue: [j := j + 1].
		(j <= n and: [(t at: j) = $!!]) ifTrue: [
			r := self celulaEm: t desde: j + 1.
			r ifNotNil: [^{t copyFrom: i to: j - 1} , r]]].
	^(self celulaEm: t desde: i) ifNotNil: [:x | {nil} , x]! !

!ImperiumFormula class methodsFor: 'private'!
celulaEm: t desde: i
	"{início da coluna. início da linha. fim} de $AB$12 em i, sem letra, algarismo, ( ou !! depois; ou nil"
	| n j k l c |
	n := t size. j := i.
	(j <= n and: [(t at: j) = $$]) ifTrue: [j := j + 1].
	k := j.
	[k <= n and: [(c := (t at: k) codePoint) >= 65 and: [c <= 90]]] whileTrue: [k := k + 1].
	(k - j between: 1 and: 3) ifFalse: [^nil].
	l := k.
	(k <= n and: [(t at: k) = $$]) ifTrue: [k := k + 1].
	j := k.
	[k <= n and: [(t at: k) isDigit]] whileTrue: [k := k + 1].
	k = j ifTrue: [^nil].
	(k <= n and: [(self palavra: (t at: k)) or: [(t at: k) = $( or: [(t at: k) = $!!]]]) ifTrue: [^nil].
	^{i. l. k - 1}! !
