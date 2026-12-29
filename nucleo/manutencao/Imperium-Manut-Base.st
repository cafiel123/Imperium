'Imperium-Manut-Base: apoio da família Manutenção: expressão regular (ImperiumPadrao), contagem na ordem do Counter do Python (ImperiumContagem), número formatado com ponto (ImperiumFormato) e o sorteio do Python (ImperiumSorteioPython). 27/12/2026.'!

Object subclass: #ImperiumPadrao
	instanceVariableNames: 'fonte pos texto n casador grupos totalGrupos semCaixa pontoTudo multilinha'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Manutencao'!

Object subclass: #ImperiumContagem
	instanceVariableNames: 'valores'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Manutencao'!

Object subclass: #ImperiumFormato
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Manutencao'!

Object subclass: #ImperiumSorteioPython
	instanceVariableNames: 'mt indice'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Manutencao'!

!ImperiumPadrao commentStamp: 'W30 27/Dec/2026' prior: 0!
Expressão regular no molde do re do Python. ImperiumPadrao de: 'BM ?(\d+)' [opcoes: 'i']  (i = sem caixa, s = ponto pega quebra, m = ^ e $ por linha).
casaEm: (re.search, true ou false), comecaEm: (re.match), acha:desde: (grupos com posição, ou nil), grupo: n, todosEm: (textos), quantosEm:, troca:por: (texto com \1 \2, ou bloco).
Aceita . [ ] [^ ] \d \w \s \b (e maiúsculas) ^ $ | ( ) (?: ) (?= ) (?!! ) * + ? {m,n} e versões curtas. Não tem retrovisor (?<= ) nem \1 dentro do padrão.!

!ImperiumContagem commentStamp: 'W30 27/Dec/2026' prior: 0!
Contador na ordem do Counter do Python: soma: chave [em: quanto], em: chave (0 se não há), maisComuns [: n] (associações chave -> valor; empate na ordem de chegada), total, chaves.!

!ImperiumFormato commentStamp: 'W30 27/Dec/2026' prior: 0!
Número e coluna como o format do Python (lado da classe): de:casas: (ponto decimal, meio para o par sobre o valor binário), comSinal:casas:, direita:ate:, esquerda:ate:, zeros:ate:.!

!ImperiumSorteioPython commentStamp: 'W30 27/Dec/2026' prior: 0!
O random do Python (Mersenne Twister), número por número: semente: inteiro ou texto; sorteia (0 a 1), embaralha: umaColecao (Array novo), escolhe: k de: umaColecao (com reposição). Serve para repetir uma rodada antiga com a mesma semente.!

!ImperiumPadrao class methodsFor: 'criar'!
de: umTexto
	^self new compila: umTexto opcoes: ''! !

!ImperiumPadrao class methodsFor: 'criar'!
de: umTexto opcoes: letras
	^self new compila: umTexto opcoes: letras! !

!ImperiumPadrao methodsFor: 'uso'!
casaEm: umTexto
	^(self acha: umTexto desde: 1) notNil! !

!ImperiumPadrao methodsFor: 'uso'!
comecaEm: umTexto
	"casa a partir da 1ª letra (re.match)"
	texto := umTexto. n := texto size.
	grupos := Array new: totalGrupos + 1.
	^self tenta: 1! !

!ImperiumPadrao methodsFor: 'uso'!
acha: umTexto desde: inicio
	"Array de {início. fim} (fim incluído): o 1º é o trecho todo, depois os grupos; nil se não casa"
	texto := umTexto. n := texto size.
	inicio to: n + 1 do: [:i |
		grupos := Array new: totalGrupos + 1.
		(self tenta: i) ifTrue: [^grupos]].
	^nil! !

!ImperiumPadrao methodsFor: 'uso'!
grupo: k
	"texto do grupo k do último achado (0 = tudo); vazio se o grupo não participou"
	| g |
	g := grupos at: k + 1.
	^g isNil ifTrue: [''] ifFalse: [texto copyFrom: g first to: g last]! !

!ImperiumPadrao methodsFor: 'uso'!
em: umTexto do: umBloco
	"cada achado, sem sobrepor; dentro do bloco, grupo: responde; o bloco recebe {início. fim}"
	| i g |
	i := 1.
	[i <= (umTexto size + 1) and: [(g := (self acha: umTexto desde: i)) notNil]] whileTrue: [
		g := g first.
		umBloco value: g.
		i := g last < g first ifTrue: [g first + 1] ifFalse: [g last + 1]]! !

!ImperiumPadrao methodsFor: 'uso'!
todosEm: umTexto
	"o grupo 1 de cada achado, ou o trecho todo se não há grupo (re.findall)"
	| r |
	r := OrderedCollection new.
	self em: umTexto do: [:g | r add: (self grupo: (totalGrupos min: 1))].
	^r asArray! !

!ImperiumPadrao methodsFor: 'uso'!
quantosEm: umTexto
	| c |
	c := 0.
	self em: umTexto do: [:g | c := c + 1].
	^c! !

!ImperiumPadrao methodsFor: 'uso'!
troca: umTexto por: novo
	"novo: texto com \1 a \9, ou bloco sem argumento (usa grupo:)"
	| pedacos ultimo |
	pedacos := OrderedCollection new. ultimo := 1.
	self em: umTexto do: [:g |
		pedacos add: (umTexto copyFrom: ultimo to: g first - 1); add: (novo isString ifTrue: [self preenche: novo] ifFalse: [novo value]).
		ultimo := g last + 1].
	pedacos isEmpty ifTrue: [^umTexto].
	pedacos add: (umTexto copyFrom: ultimo to: umTexto size).
	^String streamContents: [:ws | pedacos do: [:p | ws nextPutAll: p]]! !

!ImperiumPadrao methodsFor: 'private'!
preenche: novo
	| i |
	^String streamContents: [:ws |
		i := 1.
		[i <= novo size] whileTrue: [
			((novo at: i) = $\ and: [i < novo size and: [(novo at: i + 1) isDigit]])
				ifTrue: [ws nextPutAll: (self grupo: (novo at: i + 1) digitValue). i := i + 2]
				ifFalse: [ws nextPut: (novo at: i). i := i + 1]]]! !

!ImperiumPadrao methodsFor: 'private'!
tenta: i
	^casador value: i value: [:j | grupos at: 1 put: {i. j - 1}. true]! !

"Pedaço do padrão = bloco [:i :segue | …] (true se casa a partir de i e o resto também) ou, para um caractere só, bloco [:x | …]."!

!ImperiumPadrao methodsFor: 'compilacao'!
compila: umTexto opcoes: letras
	fonte := umTexto. pos := 1. totalGrupos := 0.
	semCaixa := letras includes: $i. pontoTudo := letras includes: $s. multilinha := letras includes: $m.
	casador := self inteiro: self alternativas.
	pos <= fonte size ifTrue: [self erro: 'parêntese ) sem par']! !

!ImperiumPadrao methodsFor: 'compilacao'!
erro: motivo
	^ImperiumErro signal: 'ImperiumPadrao: ' , motivo , ' na posição ' , pos printString , ' de ''' , fonte , ''''! !

!ImperiumPadrao methodsFor: 'compilacao'!
ve: c
	(pos <= fonte size and: [(fonte at: pos) = c]) ifFalse: [^false].
	pos := pos + 1.
	^true! !

!ImperiumPadrao methodsFor: 'compilacao'!
inteiro: b
	b numArgs = 2 ifTrue: [^b].
	^[:i :k | i <= n and: [(b value: (texto at: i)) and: [k value: i + 1]]]! !

!ImperiumPadrao methodsFor: 'compilacao'!
alternativas
	| lista |
	lista := OrderedCollection with: self sequencia.
	[self ve: $|] whileTrue: [lista add: self sequencia].
	lista size = 1 ifTrue: [^lista first].
	lista := lista asArray.
	^[:i :k | lista anySatisfy: [:b | b value: i value: k]]! !

!ImperiumPadrao methodsFor: 'compilacao'!
sequencia
	| r |
	r := OrderedCollection new.
	[pos <= fonte size and: [(fonte at: pos) ~= $| and: [(fonte at: pos) ~= $)]]] whileTrue: [r add: (self inteiro: self repetido)].
	r isEmpty ifTrue: [^[:i :k | k value: i]].
	^(r copyFrom: 1 to: r size - 1) reverse inject: r last into: [:depois :antes | [:i :k | antes value: i value: [:j | depois value: j value: k]]]! !

!ImperiumPadrao methodsFor: 'compilacao'!
repetido
	| a |
	a := self atomo.
	[pos <= fonte size and: ['*+?{' includes: (fonte at: pos)]] whileTrue: [ | c min max |
		c := fonte at: pos. min := 0. max := SmallInteger maxVal.
		c = ${
			ifTrue: [ | f x v |
				f := fonte indexOf: $} startingAt: pos.
				x := f = 0 ifTrue: [''] ifFalse: [fonte copyFrom: pos + 1 to: f - 1].
				(x notEmpty and: [(x allSatisfy: [:d | d isDigit or: [d = $,]]) and: [(x occurrencesOf: $,) <= 1 and: [x ~= ',']]])
					ifFalse: [^self erro: 'repetição { } inválida'].
				v := x indexOf: $,.
				v = 0
					ifTrue: [min := x asNumber. max := min]
					ifFalse: [
						v > 1 ifTrue: [min := (x copyFrom: 1 to: v - 1) asNumber].
						v < x size ifTrue: [max := (x copyFrom: v + 1 to: x size) asNumber]].
				pos := f + 1]
			ifFalse: [
				c = $+ ifTrue: [min := 1]. c = $? ifTrue: [max := 1].
				pos := pos + 1].
		a := a numArgs = 1
			ifTrue: [self repeteUm: a min: min max: max curto: (self ve: $?)]
			ifFalse: [self repete: a min: min max: max curto: (self ve: $?)]].
	^a! !

!ImperiumPadrao methodsFor: 'compilacao'!
repeteUm: teste min: min max: max curto: curto
	"um caractere repetido: laço, sem recursão"
	^[:i :k | | j fim achou |
		achou := false.
		curto
			ifTrue: [
				j := i. fim := false.
				[achou or: [fim]] whileFalse: [
					(j - i >= min and: [k value: j])
						ifTrue: [achou := true]
						ifFalse: [
							(j - i < max and: [j <= n and: [teste value: (texto at: j)]]) ifTrue: [j := j + 1] ifFalse: [fim := true]]]]
			ifFalse: [
				j := i.
				[j - i < max and: [j <= n and: [teste value: (texto at: j)]]] whileTrue: [j := j + 1].
				[achou or: [j - i < min]] whileFalse: [
					(k value: j) ifTrue: [achou := true] ifFalse: [j := j - 1]]].
		achou]! !

!ImperiumPadrao methodsFor: 'compilacao'!
repete: a min: min max: max curto: curto
	| rep |
	rep := nil.
	rep := [:i :k :c | | mais |
		mais := [c < max and: [a value: i value: [:j | (j > i or: [c < min]) and: [rep value: j value: k value: c + 1]]]].
		curto
			ifTrue: [(c >= min and: [k value: i]) or: mais]
			ifFalse: [mais value or: [c >= min and: [k value: i]]]].
	^[:i :k | rep value: i value: k value: 0]! !

!ImperiumPadrao methodsFor: 'compilacao'!
atomo
	| c |
	c := fonte at: pos. pos := pos + 1.
	c = $( ifTrue: [^self grupo].
	c = $[ ifTrue: [^self classe].
	c = $. ifTrue: [^pontoTudo ifTrue: [[:x | true]] ifFalse: [[:x | x codePoint ~= 10]]].
	c = $^ ifTrue: [^[:i :k | (i = 1 or: [multilinha and: [(texto at: i - 1) codePoint = 10]]) and: [k value: i]]].
	c = $$ ifTrue: [^[:i :k |
		(i > n or: [(texto at: i) codePoint = 10 and: [i = n or: [multilinha]]]) and: [k value: i]]].
	c = $\ ifTrue: [
		pos > fonte size ifTrue: [^self erro: 'barra invertida no fim'].
		c := fonte at: pos.
		('bB' includes: c) ifTrue: [ | quer |
			pos := pos + 1. quer := c = $b.
			^[:i :k | (((i > 1 and: [self letra: (texto at: i - 1)]) ~= (i <= n and: [self letra: (texto at: i)])) = quer) and: [k value: i]]].
		^self escape].
	('*+?' includes: c) ifTrue: [pos := pos - 1. ^self erro: 'nada para repetir antes de ' , (String with: c)].
	^self igualA: c! !

!ImperiumPadrao methodsFor: 'compilacao'!
grupo
	| a meu |
	(self ve: $?)
		ifFalse: [
			totalGrupos := totalGrupos + 1. meu := totalGrupos + 1.
			a := self inteiro: self fechado.
			^[:i :k | a value: i value: [:j | | velho |
				velho := grupos at: meu.
				grupos at: meu put: {i. j - 1}.
				(k value: j) or: [grupos at: meu put: velho. false]]]].
	(self ve: $:) ifTrue: [^self fechado].
	(pos + 1 <= fonte size and: [(fonte copyFrom: pos to: pos + 1) = 'i)']) ifTrue: [pos := pos + 2. semCaixa := true. ^[:i :k | k value: i]].
	('=!!' includes: (fonte at: pos ifAbsent: [$x])) ifTrue: [ | quer |
		quer := (fonte at: pos) = $=. pos := pos + 1.
		a := self inteiro: self fechado.
		^[:i :k | (a value: i value: [:j | true]) = quer and: [k value: i]]].
	^self erro: 'grupo (? não suportado'! !

!ImperiumPadrao methodsFor: 'compilacao'!
fechado
	| a |
	a := self alternativas.
	(self ve: $)) ifFalse: [^self erro: 'falta fechar parêntese'].
	^a! !

!ImperiumPadrao methodsFor: 'compilacao'!
escape
	| c |
	c := fonte at: pos. pos := pos + 1.
	c = $d ifTrue: [^[:x | x isDigit]].
	c = $D ifTrue: [^[:x | x isDigit not]].
	c = $w ifTrue: [^[:x | self letra: x]].
	c = $W ifTrue: [^[:x | (self letra: x) not]].
	c = $s ifTrue: [^[:x | self branco: x]].
	c = $S ifTrue: [^[:x | (self branco: x) not]].
	c = $n ifTrue: [^self igualA: Character lf].
	c = $r ifTrue: [^self igualA: Character cr].
	c = $t ifTrue: [^self igualA: Character tab].
	(c isDigit or: [c codePoint < 128 and: [c isLetter]]) ifTrue: [pos := pos - 1. ^self erro: 'código \' , (String with: c) , ' não suportado'].
	^self igualA: c! !

!ImperiumPadrao methodsFor: 'compilacao'!
classe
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
	partes := partes asArray.
	^[:x | (partes anySatisfy: [:p | p value: x]) ~= nega]! !

!ImperiumPadrao methodsFor: 'compilacao'!
de: a ate: b
	semCaixa ifFalse: [^[:x | x codePoint between: a and: b]].
	^[:x | (x codePoint between: a and: b) or: [(x asLowercase codePoint between: a and: b) or: [x asUppercase codePoint between: a and: b]]]! !

!ImperiumPadrao methodsFor: 'compilacao'!
igualA: c
	| m |
	semCaixa ifFalse: [^[:x | x = c]].
	m := c asLowercase.
	^[:x | x = c or: [x asLowercase = m]]! !

!ImperiumPadrao methodsFor: 'compilacao'!
letra: x
	| c |
	c := x codePoint.
	c < 128 ifTrue: [^(c between: 97 and: 122) or: [(c between: 65 and: 90) or: [(c between: 48 and: 57) or: [c = 95]]]].
	^x isLetter or: [x isDigit or: [#(170 178 179 181 185 186 188 189 190) includes: c]]! !

!ImperiumPadrao methodsFor: 'compilacao'!
branco: x
	| c |
	c := x codePoint.
	^c = 32 or: [(c between: 9 and: 13) or: [(c between: 28 and: 31) or: [c = 133 or: [c = 160 or: [(c between: 8192 and: 8202) or: [#(5760 8232 8233 8239 8287 12288) includes: c]]]]]]! !

!ImperiumPadrao methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'ImperiumPadrao '; print: fonte! !

!ImperiumContagem class methodsFor: 'criar'!
new
	^super new setVazia! !

!ImperiumContagem class methodsFor: 'criar'!
de: umaColecao
	| r |
	r := self new.
	umaColecao do: [:x | r soma: x].
	^r! !

!ImperiumContagem methodsFor: 'initialization'!
setVazia
	valores := OrderedDictionary new! !

!ImperiumContagem methodsFor: 'uso'!
soma: chave
	^self soma: chave em: 1! !

!ImperiumContagem methodsFor: 'uso'!
soma: chave em: quanto
	^valores at: chave put: (valores at: chave ifAbsent: [0]) + quanto! !

!ImperiumContagem methodsFor: 'uso'!
em: chave
	^valores at: chave ifAbsent: [0]! !

!ImperiumContagem methodsFor: 'uso'!
chaves
	^valores keys asArray! !

!ImperiumContagem methodsFor: 'uso'!
total
	^valores values inject: 0 into: [:a :b | a + b]! !

!ImperiumContagem methodsFor: 'uso'!
maisComuns
	| r k |
	k := 0.
	r := OrderedCollection new.
	valores keysAndValuesDo: [:c :v | k := k + 1. r add: {k. c -> v}].
	^(r asArray sort: [:a :b | a second value > b second value or: [a second value = b second value and: [a first <= b first]]]) collect: [:x | x second]! !

!ImperiumContagem methodsFor: 'uso'!
maisComuns: q
	| r |
	r := self maisComuns.
	^r copyFrom: 1 to: (q min: r size)! !

!ImperiumContagem methodsFor: 'uso'!
textoPor: separador
	"'a 3 · b 1'"
	^self texto: self maisComuns por: separador! !

!ImperiumContagem methodsFor: 'uso'!
texto: pares por: separador
	^String streamContents: [:ws |
		pares do: [:p | ws nextPutAll: p key asString; space; nextPutAll: p value asString] separatedBy: [ws nextPutAll: separador]]! !

!ImperiumContagem methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'ImperiumContagem '; nextPutAll: (self texto: (self maisComuns: 10) por: ', ')! !

!ImperiumFormato class methodsFor: 'numero'!
de: x casas: n
	"como '{:.nf}'"
	| q base s |
	q := ImperiumBr escalado: x casas: n.
	base := 10 raisedTo: n.
	s := (q // base) printString.
	n > 0 ifTrue: [s := s , '.' , ((q \\ base + base) printString copyFrom: 2 to: n + 1)].
	^x < 0 ifTrue: ['-' , s] ifFalse: [s]! !

!ImperiumFormato class methodsFor: 'numero'!
comSinal: x casas: n
	^x < 0 ifTrue: [self de: x casas: n] ifFalse: ['+' , (self de: x casas: n)]! !

!ImperiumFormato class methodsFor: 'numero'!
arredonda: x casas: n
	"como o round do Python: devolve Float"
	^((ImperiumBr escalado: x casas: n) / (10 raisedTo: n)) asFloat * (x < 0 ifTrue: [-1] ifFalse: [1])! !

!ImperiumFormato class methodsFor: 'coluna'!
direita: x ate: n
	| s |
	s := x asString.
	^s size >= n ifTrue: [s] ifFalse: [(String new: n - s size withAll: Character space) , s]! !

!ImperiumFormato class methodsFor: 'coluna'!
esquerda: x ate: n
	^ImperiumNome completa: x asString ate: n! !

!ImperiumFormato class methodsFor: 'coluna'!
zeros: k ate: n
	| s |
	s := k printString.
	^s size >= n ifTrue: [s] ifFalse: [(String new: n - s size withAll: $0) , s]! !

!ImperiumFormato class methodsFor: 'coluna'!
corta: t em: n
	^t size <= n ifTrue: [t] ifFalse: [t copyFrom: 1 to: n]! !

!ImperiumSorteioPython class methodsFor: 'criar'!
semente: x
	"inteiro, ou texto (o Python junta ao texto o SHA-512 dele)"
	| b |
	x isInteger ifTrue: [^self new inicia: x abs].
	b := ImperiumTexto bytesDe: x.
	b := b , (self sha512: b).
	^self new inicia: (b inject: 0 into: [:a :d | (a bitShift: 8) + d])! !

!ImperiumSorteioPython class methodsFor: 'private'!
sha512: b
	"64 bytes, pelo BCrypt do Windows (a ImperiumHash vai até o SHA-256)"
	| hb h saida |
	hb := ByteArray new: 8. saida := ByteArray new: 64.
	(ImperiumCaixaWin criaHash: 16r61 em: hb objeto: nil tamanho: 0 segredo: nil tamanho: 0 flags: 0) = 0 ifFalse: [^ImperiumErro signal: 'ImperiumSorteioPython: o Windows não abriu o SHA-512'].
	h := hb int64At: 1.
	[ImperiumCaixaWin somaHash: h dados: b tamanho: b size flags: 0.
	 ImperiumCaixaWin terminaHash: h em: saida tamanho: 64 flags: 0] ensure: [ImperiumCaixaWin destroiHash: h].
	^saida! !

!ImperiumSorteioPython methodsFor: 'private'!
inicia: inteiro
	| chave x i j |
	chave := OrderedCollection new. x := inteiro.
	[chave add: (x bitAnd: 16rFFFFFFFF). x := x bitShift: -32. x > 0] whileTrue.
	mt := Array new: 624.
	mt at: 1 put: 19650218.
	2 to: 624 do: [:k | | v |
		v := mt at: k - 1.
		mt at: k put: (1812433253 * (v bitXor: (v bitShift: -30)) + k - 1 bitAnd: 16rFFFFFFFF)].
	i := 1. j := 0.
	(624 max: chave size) timesRepeat: [ | v |
		v := mt at: i.
		mt at: i + 1 put: ((((mt at: i + 1) bitXor: (v bitXor: (v bitShift: -30)) * 1664525) + (chave at: j + 1) + j) bitAnd: 16rFFFFFFFF).
		i := i + 1. j := j + 1.
		i >= 624 ifTrue: [mt at: 1 put: (mt at: 624). i := 1].
		j >= chave size ifTrue: [j := 0]].
	623 timesRepeat: [ | v |
		v := mt at: i.
		mt at: i + 1 put: (((mt at: i + 1) bitXor: (v bitXor: (v bitShift: -30)) * 1566083941) - i bitAnd: 16rFFFFFFFF).
		i := i + 1.
		i >= 624 ifTrue: [mt at: 1 put: (mt at: 624). i := 1]].
	mt at: 1 put: 16r80000000.
	indice := 625! !

!ImperiumSorteioPython methodsFor: 'private'!
renova
	1 to: 624 do: [:k | | y v |
		y := ((mt at: k) bitAnd: 16r80000000) bitOr: ((mt at: k \\ 624 + 1) bitAnd: 16r7FFFFFFF).
		v := (mt at: (k + 396) \\ 624 + 1) bitXor: (y bitShift: -1).
		(y bitAnd: 1) = 1 ifTrue: [v := v bitXor: 16r9908B0DF].
		mt at: k put: v].
	indice := 1! !

!ImperiumSorteioPython methodsFor: 'sortear'!
bits32
	| y |
	indice > 624 ifTrue: [self renova].
	y := mt at: indice. indice := indice + 1.
	y := y bitXor: (y bitShift: -11).
	y := y bitXor: ((y bitShift: 7) bitAnd: 16r9D2C5680).
	y := y bitXor: ((y bitShift: 15) bitAnd: 16rEFC60000).
	^y bitXor: (y bitShift: -18)! !

!ImperiumSorteioPython methodsFor: 'sortear'!
sorteia
	| a b |
	a := self bits32 bitShift: -5. b := self bits32 bitShift: -6.
	^(a * 67108864 + b) asFloat * (1.0 / 9007199254740992.0)! !

!ImperiumSorteioPython methodsFor: 'sortear'!
abaixoDe: k
	| bits r |
	bits := k highBit.
	[r := self bits32 bitShift: bits - 32. r >= k] whileTrue.
	^r! !

!ImperiumSorteioPython methodsFor: 'sortear'!
embaralha: umaColecao
	| a |
	a := umaColecao asArray copy.
	a size to: 2 by: -1 do: [:i | a swap: i with: (self abaixoDe: i) + 1].
	^a! !

!ImperiumSorteioPython methodsFor: 'sortear'!
escolhe: k de: umaColecao
	| m |
	m := umaColecao size asFloat.
	^(1 to: k) asArray collect: [:i | umaColecao at: (self sorteia * m) truncated + 1]! !
