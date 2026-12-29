'Imperium-Dwg-Textos-Padrao: expressão regular para as buscas dos módulos de CAD (a imagem do Cuis não traz nenhuma). 26/12/2026.'!

Object subclass: #ImperiumDwgTextosPadrao
	instanceVariableNames: 'fonte pos texto n casador'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!
ImperiumDwgTextosPadrao comment: 'ImperiumDwgTextosPadrao de: ''CX ?110|CAIXA''. casaEm: texto = true se algum trecho casa, sem diferenciar maiúsculas (como re.search com re.I). Aceita . [ ] [^ ] \d \w \s \b (e as maiúsculas) ^ $ | ( ) (?: ) (?= ) (?!! ) * + ? {m,n} e as versões curtas com ?. Não tem retrovisor nem \1.'!

!ImperiumDwgTextosPadrao class methodsFor: 'criacao'!
de: umTexto
	^self new compila: umTexto! !

!ImperiumDwgTextosPadrao class methodsFor: 'criacao'!
semAcentoDe: umTexto
	"o padrão sem acento, para procurar em texto que passou por ImperiumDxfTexto semAcento:. Os códigos \d \s \w ficam como estão"
	^self de: (umTexto collect: [:c | c codePoint < 128 ifTrue: [c] ifFalse: [(ImperiumDxfTexto semAcento: (String new , (UnicodeString with: c))) first]])! !

!ImperiumDwgTextosPadrao methodsFor: 'uso'!
casaEm: umTexto
	texto := umTexto. n := texto size.
	1 to: n + 1 do: [:i | (casador value: i value: [:j | true]) ifTrue: [^true]].
	^false! !

!ImperiumDwgTextosPadrao methodsFor: 'uso'!
fonte
	^fonte! !

"Cada pedaço do padrão vira um bloco [:i :segue | ...]: true se casa a partir de i e o que vem depois (segue) também casa."!

!ImperiumDwgTextosPadrao methodsFor: 'compilacao'!
compila: umTexto
	fonte := umTexto. pos := 1.
	casador := self alternativas.
	pos <= fonte size ifTrue: [self erro: 'parêntese ) sem par']! !

!ImperiumDwgTextosPadrao methodsFor: 'compilacao'!
erro: motivo
	^ImperiumErro signal: 'ImperiumDwgTextosPadrao: ' , motivo , ' na posição ' , pos printString , ' de ''' , fonte , ''''! !

!ImperiumDwgTextosPadrao methodsFor: 'compilacao'!
ve: c
	"true e anda se o próximo caractere do padrão é c"
	(pos <= fonte size and: [(fonte at: pos) = c]) ifFalse: [^false].
	pos := pos + 1.
	^true! !

!ImperiumDwgTextosPadrao methodsFor: 'compilacao'!
alternativas
	| a b |
	a := self sequencia.
	[self ve: $|] whileTrue: [ | x y |
		x := a. b := self sequencia. y := b.
		a := [:i :k | (x value: i value: k) or: [y value: i value: k]]].
	^a! !

!ImperiumDwgTextosPadrao methodsFor: 'compilacao'!
sequencia
	| r |
	r := OrderedCollection new.
	[pos <= fonte size and: [((fonte at: pos) = $| or: [(fonte at: pos) = $)]) not]] whileTrue: [r add: self repetido].
	r isEmpty ifTrue: [^[:i :k | k value: i]].
	^(r copyFrom: 1 to: r size - 1) reverse inject: r last into: [:depois :antes | [:i :k | antes value: i value: [:j | depois value: j value: k]]]! !

!ImperiumDwgTextosPadrao methodsFor: 'compilacao'!
repetido
	| a min max curto rep |
	a := self atomo.
	[pos <= fonte size and: ['*+?{' includes: (fonte at: pos)]] whileTrue: [ | c x f |
		c := fonte at: pos. min := 0. max := SmallInteger maxVal.
		c = ${
			ifTrue: [
				f := fonte indexOf: $} startingAt: pos ifAbsent: [0].
				x := f = 0 ifTrue: [''] ifFalse: [fonte copyFrom: pos + 1 to: f - 1].
				(x notEmpty and: [(x allSatisfy: [:d | d isDigit or: [d = $,]]) and: [(x occurrencesOf: $,) <= 1 and: [x ~= ',']]])
					ifFalse: [^self erro: 'repetição { } inválida'].
				(x includes: $,)
					ifTrue: [ | v |
						v := x indexOf: $,.
						v > 1 ifTrue: [min := (x copyFrom: 1 to: v - 1) asNumber].
						v < x size ifTrue: [max := (x copyFrom: v + 1 to: x size) asNumber]]
					ifFalse: [min := x asNumber. max := min].
				pos := f + 1]
			ifFalse: [
				c = $+ ifTrue: [min := 1]. c = $? ifTrue: [max := 1].
				pos := pos + 1].
		curto := self ve: $?.
		a := self repete: a min: min max: max curto: curto].
	^a! !

!ImperiumDwgTextosPadrao methodsFor: 'compilacao'!
repete: a min: min max: max curto: curto
	| rep |
	rep := nil.
	rep := [:i :k :c | | mais |
		mais := [c < max and: [a value: i value: [:j | (j > i or: [c < min]) and: [rep value: j value: k value: c + 1]]]].
		curto
			ifTrue: [(c >= min and: [k value: i]) or: mais]
			ifFalse: [mais value or: [c >= min and: [k value: i]]]].
	^[:i :k | rep value: i value: k value: 0]! !

!ImperiumDwgTextosPadrao methodsFor: 'compilacao'!
atomo
	| c |
	c := fonte at: pos. pos := pos + 1.
	c = $( ifTrue: [^self grupo].
	c = $[ ifTrue: [^self um: self classe].
	c = $. ifTrue: [^self um: [:x | x codePoint ~= 10]].
	c = $^ ifTrue: [^[:i :k | i = 1 and: [k value: i]]].
	c = $$ ifTrue: [^[:i :k | (i > n or: [i = n and: [(texto at: n) codePoint = 10]]) and: [k value: i]]].
	c = $\ ifTrue: [
		pos > fonte size ifTrue: [^self erro: 'barra invertida no fim'].
		c := fonte at: pos.
		('bB' includes: c) ifTrue: [ | quer |
			pos := pos + 1. quer := c = $b.
			^[:i :k | (((i > 1 and: [self letra: (texto at: i - 1)]) ~= (i <= n and: [self letra: (texto at: i)])) = quer) and: [k value: i]]].
		^self um: self escape].
	('*+?' includes: c) ifTrue: [pos := pos - 1. ^self erro: 'nada para repetir antes de ' , (String with: c)].
	^self um: (self igualA: c)! !

!ImperiumDwgTextosPadrao methodsFor: 'compilacao'!
grupo
	| a |
	(self ve: $?) ifFalse: [a := self alternativas. ^(self ve: $)) ifTrue: [a] ifFalse: [self erro: 'falta fechar parêntese']].
	(self ve: $:) ifTrue: [a := self alternativas. ^(self ve: $)) ifTrue: [a] ifFalse: [self erro: 'falta fechar parêntese']].
	(pos + 1 <= fonte size and: [(fonte copyFrom: pos to: pos + 1) = 'i)']) ifTrue: [pos := pos + 2. ^[:i :k | k value: i]].
	('=!!' includes: (fonte at: pos ifAbsent: [$x])) ifTrue: [ | quer |
		quer := (fonte at: pos) = $=. pos := pos + 1.
		a := self alternativas.
		(self ve: $)) ifFalse: [^self erro: 'falta fechar parêntese'].
		^[:i :k | (a value: i value: [:j | true]) = quer and: [k value: i]]].
	^self erro: 'grupo (? não suportado'! !

!ImperiumDwgTextosPadrao methodsFor: 'compilacao'!
escape
	"depois da barra: bloco de um caractere"
	| c |
	c := fonte at: pos. pos := pos + 1.
	c = $d ifTrue: [^[:x | x isDigit]].
	c = $D ifTrue: [^[:x | x isDigit not]].
	c = $w ifTrue: [^[:x | self letra: x]].
	c = $W ifTrue: [^[:x | (self letra: x) not]].
	c = $s ifTrue: [^[:x | ImperiumDxfTexto branco: x]].
	c = $S ifTrue: [^[:x | (ImperiumDxfTexto branco: x) not]].
	c = $n ifTrue: [^self igualA: Character lf].
	c = $t ifTrue: [^self igualA: Character tab].
	c isDigit | (c codePoint < 128 and: [c isLetter]) ifTrue: [pos := pos - 1. ^self erro: 'código \' , (String with: c) , ' não suportado'].
	^self igualA: c! !

!ImperiumDwgTextosPadrao methodsFor: 'compilacao'!
classe
	"depois de [ : bloco de um caractere"
	| nega partes primeiro |
	nega := self ve: $^. partes := OrderedCollection new. primeiro := true.
	[pos <= fonte size and: [primeiro or: [(fonte at: pos) ~= $]]]] whileTrue: [ | a b |
		primeiro := false.
		a := fonte at: pos. pos := pos + 1.
		(a = $\ and: [pos <= fonte size and: [(fonte at: pos) isLetter]])
			ifTrue: [partes add: self escape]
			ifFalse: [
				a = $\ ifTrue: [a := fonte at: pos. pos := pos + 1].
				(pos < fonte size and: [(fonte at: pos) = $- and: [(fonte at: pos + 1) ~= $]]])
					ifTrue: [
						b := fonte at: pos + 1. pos := pos + 2.
						b = $\ ifTrue: [b := fonte at: pos. pos := pos + 1].
						b codePoint < a codePoint ifTrue: [^self erro: 'intervalo ao contrário'].
						partes add: (self de: a codePoint ate: b codePoint)]
					ifFalse: [partes add: (self igualA: a)]]].
	(self ve: $]) ifFalse: [^self erro: 'falta fechar ]'].
	^[:x | (partes anySatisfy: [:p | p value: x]) ~= nega]! !

!ImperiumDwgTextosPadrao methodsFor: 'compilacao'!
de: a ate: b
	^[:x | {x. x asLowercase. x asUppercase} anySatisfy: [:y | y codePoint between: a and: b]]! !

!ImperiumDwgTextosPadrao methodsFor: 'compilacao'!
um: teste
	^[:i :k | i <= n and: [(teste value: (texto at: i)) and: [k value: i + 1]]]! !

!ImperiumDwgTextosPadrao methodsFor: 'compilacao'!
igualA: c
	| m |
	m := c asLowercase.
	^[:x | x = c or: [x asLowercase = m]]! !

!ImperiumDwgTextosPadrao methodsFor: 'compilacao'!
letra: x
	^x isAlphaNumeric or: [x = $_]! !

!ImperiumDwgTextosPadrao methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'ImperiumDwgTextosPadrao '; print: fonte! !
