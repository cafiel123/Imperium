'Imperium-Caixa-Texto: número e data no padrão brasileiro (ImperiumBr), nomes sem acento, corte e curinga (ImperiumNome) e CSV (ImperiumCsv). 26/12/2026.'!

Object subclass: #ImperiumBr
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Caixa'!

Object subclass: #ImperiumNome
	instanceVariableNames: ''
	classVariableNames: 'Identidade'
	poolDictionaries: ''
	category: 'Imperium-Caixa'!

Object subclass: #ImperiumCsv
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Caixa'!

!ImperiumBr commentStamp: 'W01 26/Dec/2026' prior: 0!
Número e data no padrão brasileiro (lado da classe). Escreve: de: de:casas: reais: mb: data: momento:. Lê: le: ('1.234,56' vira número exato). Float arredonda como o Python (valor binário exato, meio para o par); ImperiumDecimal e fração, meio para longe do zero, como o Excel e o PostgreSQL.!

!ImperiumNome commentStamp: 'W01 26/Dec/2026' prior: 0!
Texto para comparar e mostrar (lado da classe): semAcento: minusculas: dobra: norma: contem: curto: curto:em: seguro: casa:com: (curinga de nome de arquivo) ordena:por: (ordem de código, como o sorted do Python) tabelaMd:linhas:.!

!ImperiumCsv commentStamp: 'W01 26/Dec/2026' prior: 0!
CSV com separador ';' (lado da classe): ler: textoOuBytes, lerArquivo: (ImperiumTabela, 1ª linha = colunas), escrever: linhas (texto, CRLF, aspas só quando precisa), gravar:em: (UTF-8 com BOM: abre direto no Excel).!

!ImperiumBr class methodsFor: 'escrever'!
de: x
	"Inteiro sem casas; número com fração, de 2 a 6 casas; data; nil vira vazio"
	^self de: x casas: nil! !

!ImperiumBr class methodsFor: 'escrever'!
de: x casas: n
	"n = nil: a regra do de:. Com n dado, sempre n casas (também para inteiro: 12 com 2 casas = '12,00')"
	| casas milionesimos |
	x isNil ifTrue: [^''].
	x == true ifTrue: [^'VERDADEIRO'].
	x == false ifTrue: [^'FALSO'].
	((x isKindOf: Date) or: [x isKindOf: DateAndTime]) ifTrue: [^self data: x].
	x isNumber ifFalse: [^x asString].
	(x isFloat and: [x isNaN or: [x isInfinite]]) ifTrue: [^x isNaN ifTrue: ['nan'] ifFalse: [x > 0 ifTrue: ['inf'] ifFalse: ['-inf']]].
	n isNil ifFalse: [^self fixo: x casas: n].
	x isInteger ifTrue: [^ImperiumTexto milhar: x].
	(x isFloat and: [x abs < 1.0e15 and: [x fractionPart = 0.0]]) ifTrue: [^ImperiumTexto milhar: x truncated].
	milionesimos := (self escalado: x casas: 6) \\ 1000000.
	casas := 6.
	[casas > 2 and: [milionesimos \\ 10 = 0]] whileTrue: [milionesimos := milionesimos // 10. casas := casas - 1].
	^self fixo: x casas: casas! !

!ImperiumBr class methodsFor: 'private'!
escalado: x casas: n
	"valor absoluto de x vezes 10^n, arredondado para inteiro"
	| f q resto dobro |
	f := (x isFloat ifTrue: [x asTrueFraction] ifFalse: [x]) abs.
	f isInteger ifTrue: [^f * (10 raisedTo: n)].
	q := f numerator * (10 raisedTo: n) // f denominator.
	resto := f numerator * (10 raisedTo: n) - (q * f denominator).
	dobro := resto * 2.
	(dobro > f denominator or: [dobro = f denominator and: [x isFloat not or: [q odd]]]) ifTrue: [q := q + 1].
	^q! !

!ImperiumBr class methodsFor: 'private'!
fixo: x casas: n
	| q base s |
	q := self escalado: x casas: n.
	base := 10 raisedTo: n.
	s := ImperiumTexto milhar: q // base.
	n > 0 ifTrue: [s := s , ',' , ((q \\ base + base) printString copyFrom: 2 to: n + 1)].
	^(x < 0 and: [q > 0]) ifTrue: ['-' , s] ifFalse: [s]! !

!ImperiumBr class methodsFor: 'escrever'!
reais: x
	"'R$ 1.234,56'; negativo '-R$ 1.234,56'"
	| s |
	x isNil ifTrue: [^''].
	s := self de: x casas: 2.
	^(s beginsWith: '-') ifTrue: ['-R$ ' , (s copyFrom: 2 to: s size)] ifFalse: ['R$ ' , s]! !

!ImperiumBr class methodsFor: 'escrever'!
mb: bytes
	"'1,2 MB'"
	^(self de: (bytes / 1048576) asFloat casas: 1) , ' MB'! !

!ImperiumBr class methodsFor: 'escrever'!
data: d
	"'26/12/2026'; com hora diferente de zero, '26/12/2026 03:15'"
	| s |
	d isNil ifTrue: [^''].
	s := (ImperiumTexto dois: d dayOfMonth) , '/' , (ImperiumTexto dois: d monthIndex) , '/' , d yearNumber printString.
	((d isKindOf: DateAndTime) and: [d hour > 0 or: [d minute > 0 or: [d second > 0]]])
		ifTrue: [s := s , ' ' , (ImperiumTexto dois: d hour) , ':' , (ImperiumTexto dois: d minute)].
	^s! !

!ImperiumBr class methodsFor: 'private'!
camposDe: ft
	"Data do Windows (100 ns desde 1601, UTC) -> #(ano mês dia hora minuto segundo microssegundo) na hora local"
	| us s z era doe yoe doy mp d m a |
	us := ft + 5 // 10.
	s := us // 1000000 - 11644473600 + DateAndTime localOffset totalSeconds.
	z := s // 86400 + 719468.
	s := s \\ 86400.
	era := z // 146097.
	doe := z - (era * 146097).
	yoe := (doe - (doe // 1460) + (doe // 36524) - (doe // 146096)) // 365.
	doy := doe - (365 * yoe + (yoe // 4) - (yoe // 100)).
	mp := 5 * doy + 2 // 153.
	d := doy - (153 * mp + 2 // 5) + 1.
	m := mp < 10 ifTrue: [mp + 3] ifFalse: [mp - 9].
	a := era * 400 + yoe + (m <= 2 ifTrue: [1] ifFalse: [0]).
	^{a. m. d. s // 3600. s \\ 3600 // 60. s \\ 60. us \\ 1000000}! !

!ImperiumBr class methodsFor: 'escrever'!
momento: ft
	"Data de arquivo do Windows (ImperiumItem>>quando) -> '26/12/2026 03:15'"
	| c |
	c := self camposDe: ft.
	^(ImperiumTexto dois: (c at: 3)) , '/' , (ImperiumTexto dois: (c at: 2)) , '/' , (c at: 1) printString , ' ' , (ImperiumTexto dois: (c at: 4)) , ':' , (ImperiumTexto dois: (c at: 5))! !

!ImperiumBr class methodsFor: 'escrever'!
momentoComSegundos: ft
	^(self momento: ft) , ':' , (ImperiumTexto dois: ((self camposDe: ft) at: 6))! !

!ImperiumBr class methodsFor: 'escrever'!
momentoIso: ft
	"'2026-12-26 03:15:07.123456', como o str(datetime) do Python"
	| c s |
	c := self camposDe: ft.
	s := (c at: 1) printString , '-' , (ImperiumTexto dois: (c at: 2)) , '-' , (ImperiumTexto dois: (c at: 3)) , ' ' ,
		(ImperiumTexto dois: (c at: 4)) , ':' , (ImperiumTexto dois: (c at: 5)) , ':' , (ImperiumTexto dois: (c at: 6)).
	^(c at: 7) = 0 ifTrue: [s] ifFalse: [s , '.' , (((c at: 7) + 1000000) printString copyFrom: 2 to: 7)]! !

!ImperiumBr class methodsFor: 'ler'!
le: umTexto
	"'1.234,56', 'R$ 1.234,56', '-1.234', '(1.234,56)' -> número exato (Integer ou ImperiumDecimal); vazio -> nil.
	 '12.5' é recusado: ponto só vale como milhar (grupos de 3 algarismos)."
	| t neg v inteiro fracao grupos ruim |
	umTexto isNil ifTrue: [^nil].
	umTexto isNumber ifTrue: [^umTexto].
	ruim := [^ImperiumErro signal: 'ImperiumBr: não é número no padrão brasileiro: ' , (ImperiumNome curto: umTexto asString em: 40)].
	t := umTexto asString reject: [:c | c isSeparator or: [c codePoint = 160]].
	t isEmpty ifTrue: [^nil].
	neg := false.
	(t size > 2 and: [t first = $( and: [t last = $)]]) ifTrue: [neg := true. t := t copyFrom: 2 to: t size - 1].
	(t beginsWith: '-') ifTrue: [neg := neg not. t := t copyFrom: 2 to: t size].
	(t beginsWith: 'R$') ifTrue: [t := t copyFrom: 3 to: t size].
	(t beginsWith: '-') ifTrue: [neg := neg not. t := t copyFrom: 2 to: t size].
	t isEmpty ifTrue: ruim.
	v := t indexOf: $, ifAbsent: [0].
	inteiro := v = 0 ifTrue: [t] ifFalse: [t copyFrom: 1 to: v - 1].
	fracao := v = 0 ifTrue: [''] ifFalse: [t copyFrom: v + 1 to: t size].
	((inteiro , fracao) allSatisfy: [:c | (c codePoint between: 48 and: 57) or: [c = $.]]) ifFalse: ruim.
	((fracao includes: $.) or: [v > 0 and: [fracao isEmpty]]) ifTrue: ruim.
	(inteiro includes: $.) ifTrue: [
		grupos := inteiro findTokens: '.'.
		((inteiro occurrencesOf: $.) = (grupos size - 1) and: [(grupos first size between: 1 and: 3) and: [grupos allButFirst allSatisfy: [:g | g size = 3]]]) ifFalse: ruim.
		inteiro := inteiro reject: [:c | c = $.]].
	(inteiro isEmpty and: [fracao isEmpty]) ifTrue: ruim.
	v := ('0' , inteiro , fracao) asNumber.
	neg ifTrue: [v := v negated].
	^ImperiumDecimal numerador: v denominador: (10 raisedTo: fracao size) escala: fracao size! !

!ImperiumNome class methodsFor: 'comparar'!
semAcento: umTexto
	"Decomposição de compatibilidade (NFKD) sem os sinais: 'Relatório nº 5' -> 'Relatorio no 5'"
	^self semSinais: umTexto asString forma: 6! !

!ImperiumNome class methodsFor: 'comparar'!
dobra: umTexto
	"Para procurar: sem acento (NFD) e em minúsculas; 'º' fica como está"
	umTexto isNil ifTrue: [^''].
	^self minusculas: (self semSinais: umTexto asString forma: 2)! !

!ImperiumNome class methodsFor: 'comparar'!
minusculas: umTexto
	"Também para grego, cirílico etc. (o asLowercase do Cuis só conhece as letras latinas)"
	| t w buf n |
	t := umTexto asString.
	(t anySatisfy: [:c | c codePoint > 255]) ifFalse: [^t asLowercase].
	w := ImperiumCaixaWin w: t.
	n := w size // 2 - 1.
	buf := ByteArray new: n * 2.
	(ImperiumCaixaWin mapeia: #[0 0] flags: 16r100 de: w tamanho: n em: buf tamanho: n versao: nil reservado: nil ordem: 0) = n ifFalse: [^t asLowercase].
	^ImperiumTexto deBytes: (ImperiumTexto utf16: buf desde: 1 grande: false)! !

!ImperiumNome class methodsFor: 'comparar'!
norma: umTexto
	"Para comparar nomes: sem acento, minúsculas, º/ª/° viram letra, espaços repetidos viram um"
	| t |
	t := umTexto asString.
	{'º' -> 'o'. 'ª' -> 'a'. '°' -> 'o'. 'ß' -> 'ss'} do: [:p | (t includesSubString: p key) ifTrue: [t := t copyReplaceAll: p key with: p value]].
	t := self minusculas: (self semAcento: t).
	^String streamContents: [:ws |
		(t findTokens: {Character space. Character tab. Character lf. Character cr. Character newPage})
			do: [:p | ws nextPutAll: p] separatedBy: [ws space]]! !

!ImperiumNome class methodsFor: 'comparar'!
contem: umTexto em: outro
	"true se umTexto aparece em outro, sem diferença de acento nem de caixa"
	^(self dobra: outro) includesSubString: (self dobra: umTexto)! !

!ImperiumNome class methodsFor: 'private'!
semSinais: t forma: forma
	"Normaliza pelo Windows e tira os sinais combinantes (blocos 0300, 1AB0, 1DC0, 20D0 e FE20)"
	| origem n buf m r ws u |
	t isEmpty ifTrue: [^t].
	(String isAscii: (ImperiumTexto bytesDe: t)) ifTrue: [^t].
	origem := ImperiumCaixaWin w: t.
	n := origem size // 2 - 1.
	m := n * 2 + 64.
	[buf := ByteArray new: m * 2.
	 r := ImperiumCaixaWin normaliza: forma de: origem tamanho: n em: buf tamanho: m.
	 r <= 0 and: [m < (n * 20 + 64)]] whileTrue: [m := m * 3].
	r <= 0 ifTrue: [^t].
	ws := WriteStream on: (ByteArray new: r * 2).
	1 to: r * 2 by: 2 do: [:i |
		u := buf uint16At: i.
		(u < 16r300 or: [((u between: 16r300 and: 16r36F) or: [(u between: 16r1AB0 and: 16r1AFF) or: [(u between: 16r1DC0 and: 16r1DFF)
			or: [(u between: 16r20D0 and: 16r20FF) or: [u between: 16rFE20 and: 16rFE2F]]]]) not])
			ifTrue: [ws nextPut: (buf at: i); nextPut: (buf at: i + 1)]].
	^ImperiumTexto deBytes: (ImperiumTexto utf16: ws contents desde: 1 grande: false)! !

!ImperiumNome class methodsFor: 'mostrar'!
curto: x
	^self curto: x em: 120! !

!ImperiumNome class methodsFor: 'mostrar'!
curto: x em: n
	"Uma linha de até n caracteres; quebra vira ' ⏎ ' e o corte termina em '…'"
	| t |
	x isNil ifTrue: [^''].
	t := self emUmaLinha: x asString.
	^t size <= n ifTrue: [t] ifFalse: [(t copyFrom: 1 to: n - 1) , '…']! !

!ImperiumNome class methodsFor: 'private'!
emUmaLinha: t
	| r |
	r := t.
	(r includes: Character cr) ifTrue: [r := r reject: [:c | c = Character cr]].
	(r includes: Character lf) ifTrue: [r := r copyReplaceAll: (String with: Character lf) with: ' ⏎ '].
	^r! !

!ImperiumNome class methodsFor: 'mostrar'!
seguro: umTexto
	"Nome que o Windows aceita: \ / : * ? "" < > | viram _"
	^umTexto asString collect: [:c | ('\/:*?"<>|' includes: c) ifTrue: [$_] ifFalse: [c]]! !

!ImperiumNome class methodsFor: 'mostrar'!
completa: x ate: n
	"espaços à direita até n caracteres"
	^x size >= n ifTrue: [x] ifFalse: [x , (String new: n - x size withAll: Character space)]! !

!ImperiumNome class methodsFor: 'mostrar'!
tabelaMd: colunas linhas: linhas
	"Tabela em Markdown, com | e quebras protegidas"
	| esc |
	esc := [:v | self emUmaLinha: ((v isNil ifTrue: [''] ifFalse: [v isString ifTrue: [v] ifFalse: [v printString]]) copyReplaceAll: '|' with: '\|')].
	^String streamContents: [:ws |
		ws nextPutAll: '| '.
		colunas do: [:c | ws nextPutAll: (esc value: c)] separatedBy: [ws nextPutAll: ' | '].
		ws nextPutAll: ' |'; nextPut: Character lf; nextPut: $|.
		colunas do: [:c | ws nextPutAll: '---'] separatedBy: [ws nextPut: $|].
		ws nextPut: $|.
		linhas do: [:l |
			ws nextPut: Character lf; nextPutAll: '| '.
			l do: [:c | ws nextPutAll: (esc value: c)] separatedBy: [ws nextPutAll: ' | '].
			ws nextPutAll: ' |']]! !

!ImperiumNome class methodsFor: 'ordenar'!
chave: umTexto
	"Bytes UTF-8 num String: comparados byte a byte dão a ordem dos códigos (a do sorted do Python); o < do Cuis usa outra ordem"
	^(ImperiumTexto bytesDe: umTexto) asString! !

!ImperiumNome class methodsFor: 'ordenar'!
chave: a antes: b
	"a <= b, entre duas chaves"
	Identidade ifNil: [Identidade := ByteArray new: 256. 1 to: 256 do: [:i | Identidade at: i put: i - 1]].
	^(String compare: a with: b collated: Identidade) <= 2! !

!ImperiumNome class methodsFor: 'ordenar'!
ordena: umaColecao por: umBloco
	"Array em ordem de código do texto que o bloco dá; estável"
	| pares |
	pares := umaColecao asArray collect: [:x | (self chave: (umBloco value: x)) -> x].
	pares sort: [:p :q | self chave: p key antes: q key].
	^pares collect: [:p | p value]! !

!ImperiumNome class methodsFor: 'curinga'!
casa: umNome com: padrao
	"Curinga de nome de arquivo como o fnmatch do Python no Windows: * ? [abc] [a-z] [!!abc], sem diferença de caixa"
	| p n |
	p := self minusculas: padrao.
	n := self minusculas: umNome.
	p = '*' ifTrue: [^true].
	(p size > 1 and: [p first = $* and: [(p copyFrom: 2 to: p size) allSatisfy: [:c | ('*?[/' includes: c) not]]])
		ifTrue: [^n endsWith: (p copyFrom: 2 to: p size)].
	^self codigos: (self barras: (ImperiumWin32 codigosDe: n)) casam: (self pecas: (self barras: (ImperiumWin32 codigosDe: p)))! !

!ImperiumNome class methodsFor: 'private'!
barras: codigos
	^codigos asArray collect: [:c | c = 47 ifTrue: [92] ifFalse: [c]]! !

!ImperiumNome class methodsFor: 'private'!
pecas: p
	"Padrão -> lista de #varios, #um, inteiro (literal) ou {negado. faixas}"
	| lista i j nega faixas |
	lista := OrderedCollection new.
	i := 1.
	[i <= p size] whileTrue: [ | c |
		c := p at: i.
		c = 42 ifTrue: [(lista notEmpty and: [lista last == #varios]) ifFalse: [lista add: #varios]].
		c = 63 ifTrue: [lista add: #um].
		c = 91 ifTrue: [
			j := i + 1.
			(j <= p size and: [(p at: j) = 33]) ifTrue: [j := j + 1].
			(j <= p size and: [(p at: j) = 93]) ifTrue: [j := j + 1].
			[j <= p size and: [(p at: j) ~= 93]] whileTrue: [j := j + 1].
			j > p size
				ifTrue: [lista add: 91]
				ifFalse: [ | k |
					k := i + 1.
					nega := (p at: k) = 33.
					nega ifTrue: [k := k + 1].
					faixas := OrderedCollection new.
					[k < j] whileTrue: [
						(k + 2 < j and: [(p at: k + 1) = 45])
							ifTrue: [faixas add: {p at: k. p at: k + 2}. k := k + 3]
							ifFalse: [faixas add: {p at: k. p at: k}. k := k + 1]].
					lista add: {nega. faixas}.
					i := j]].
		(#(42 63 91) includes: c) ifFalse: [lista add: c].
		i := i + 1].
	^lista asArray! !

!ImperiumNome class methodsFor: 'private'!
codigos: n casam: pecas
	| i j volta marca |
	i := 1. j := 1. volta := 0. marca := 0.
	[i <= n size] whileTrue: [ | peca |
		peca := j <= pecas size ifTrue: [pecas at: j] ifFalse: [nil].
		peca == #varios
			ifTrue: [volta := j. marca := i. j := j + 1]
			ifFalse: [
				(peca notNil and: [self codigo: (n at: i) casa: peca])
					ifTrue: [i := i + 1. j := j + 1]
					ifFalse: [
						volta = 0 ifTrue: [^false].
						marca := marca + 1. i := marca. j := volta + 1]]].
	[j <= pecas size and: [(pecas at: j) == #varios]] whileTrue: [j := j + 1].
	^j > pecas size! !

!ImperiumNome class methodsFor: 'private'!
codigo: c casa: peca
	peca isInteger ifTrue: [^c = peca].
	peca == #um ifTrue: [^true].
	^(peca second anySatisfy: [:f | c between: f first and: f second]) ~= peca first! !

!ImperiumCsv class methodsFor: 'ler'!
ler: textoOuBytes
	^self ler: textoOuBytes separador: $;! !

!ImperiumCsv class methodsFor: 'ler'!
ler: textoOuBytes separador: umCaractere
	"Array de linhas (Array de textos). Campo entre aspas guarda separador, quebra e aspas dobradas; linha vazia não conta."
	| b tam especiais pos linhas linha campo ws i sep |
	b := ImperiumTexto paraUtf8: (ImperiumTexto bytesDe: textoOuBytes).
	tam := b size.
	sep := umCaractere codePoint.
	especiais := ByteArray new: 256.
	especiais at: sep + 1 put: 1; at: 11 put: 1; at: 14 put: 1.
	linhas := OrderedCollection new.
	linha := OrderedCollection new.
	pos := 1.
	[pos <= tam] whileTrue: [
		(b at: pos) = 34
			ifTrue: [
				ws := WriteStream on: (ByteArray new: 64).
				pos := pos + 1.
				[i := ByteArray indexOfByte: 34 inBytes: b startingAt: pos.
				 i = 0 ifTrue: [i := tam + 1].
				 ws nextPutAll: (b copyFrom: pos to: i - 1).
				 pos := i + 1.
				 pos <= tam and: [(b at: pos) = 34]] whileTrue: [ws nextPut: 34. pos := pos + 1].
				i := pos > tam ifTrue: [0] ifFalse: [ByteArray findFirstInBytes: b inSet: especiais startingAt: pos].
				i = 0 ifTrue: [i := tam + 1].
				ws nextPutAll: (b copyFrom: pos to: i - 1).
				campo := ws contents]
			ifFalse: [
				i := ByteArray findFirstInBytes: b inSet: especiais startingAt: pos.
				i = 0 ifTrue: [i := tam + 1].
				campo := b copyFrom: pos to: i - 1].
		linha add: (ImperiumTexto deBytes: campo).
		(i <= tam and: [(b at: i) = sep])
			ifTrue: [pos := i + 1. pos > tam ifTrue: [linha add: '']]
			ifFalse: [
				pos := i + 1.
				(i < tam and: [(b at: i) = 13 and: [(b at: i + 1) = 10]]) ifTrue: [pos := i + 2].
				(linha size = 1 and: [linha first isEmpty]) ifFalse: [linhas add: linha asArray].
				linha := OrderedCollection new]].
	linha isEmpty ifFalse: [linhas add: linha asArray].
	^linhas asArray! !

!ImperiumCsv class methodsFor: 'ler'!
lerArquivo: umCaminho
	"ImperiumTabela: a 1ª linha dá as colunas; linha curta é completada com vazio"
	| ls n |
	ls := self ler: (ImperiumArquivo em: umCaminho) bytes.
	ls isEmpty ifTrue: [^ImperiumTabela colunas: #() linhas: #()].
	n := ls first size.
	^ImperiumTabela colunas: ls first linhas: (ls allButFirst collect: [:l |
		l size = n ifTrue: [l] ifFalse: [(1 to: n) asArray collect: [:i | i <= l size ifTrue: [l at: i] ifFalse: ['']]]])! !

!ImperiumCsv class methodsFor: 'escrever'!
escrever: linhas
	^self escrever: linhas separador: $;! !

!ImperiumCsv class methodsFor: 'escrever'!
escrever: linhas separador: umCaractere
	"Texto com uma linha por item, terminada em CRLF; nil vira vazio, data e número vão pelo asString"
	^String streamContents: [:ws |
		linhas do: [:l |
			l do: [:v | ws nextPutAll: (self campo: v separador: umCaractere)] separatedBy: [ws nextPut: umCaractere].
			ws nextPut: Character cr; nextPut: Character lf]]! !

!ImperiumCsv class methodsFor: 'private'!
campo: v separador: umCaractere
	| t |
	t := v isNil ifTrue: [''] ifFalse: [v isString ifTrue: [v] ifFalse: [v printString]].
	(t anySatisfy: [:c | c = umCaractere or: [c = $" or: [c = Character cr or: [c = Character lf]]]]) ifFalse: [^t].
	^'"' , (t copyReplaceAll: '"' with: '""') , '"'! !

!ImperiumCsv class methodsFor: 'escrever'!
gravar: linhas em: umCaminho
	"UTF-8 com BOM; nunca grava sobre arquivo existente"
	(ImperiumArquivo em: umCaminho) gravar: #[239 187 191] , (ImperiumTexto bytesDe: (self escrever: linhas)).
	^umCaminho! !
