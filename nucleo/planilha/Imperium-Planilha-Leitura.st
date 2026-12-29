'Imperium-Planilha-Leitura: .xlsx lido direto do XML, só leitura (ImperiumPlanilha, ImperiumAba, ImperiumCelula), endereço e texto de célula (ImperiumEndereco). 26/12/2026.'!

Object subclass: #ImperiumPlanilha
	instanceVariableNames: 'zip abas rels textos estilos datas data1904 pessoas'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Planilha'!

Object subclass: #ImperiumAba
	instanceVariableNames: 'planilha nome fileiras mesclas comentarios links ordenadas indiceMesclas'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Planilha'!

Object subclass: #ImperiumCelula
	instanceVariableNames: 'linha coluna valor formula tipo estilo'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Planilha'!

Object subclass: #ImperiumLeitorDeAba
	instanceVariableNames: 'planilha textos b px faixa comDatas bloco mestres fim cauda atrIni atrFim atrTipo atrEstilo linha coluna'
	classVariableNames: 'Potencias'
	poolDictionaries: ''
	category: 'Imperium-Planilha'!

Object subclass: #ImperiumEndereco
	instanceVariableNames: ''
	classVariableNames: 'Brancos'
	poolDictionaries: ''
	category: 'Imperium-Planilha'!

!ImperiumPlanilha commentStamp: 'W06 26/Dec/2026' prior: 0!
Pasta de trabalho .xlsx/.xlsm, só leitura, direto do XML (inclusive a célula escondida por mescla, que o openpyxl perde). ImperiumPlanilha em: 'C:\x\a.xlsx'. abas (nomes), aba: (nome exato, sem acento, trecho único ou número -> ImperiumAba), aba:faixa: ('A1:Q50', 'A:D', '13:200'), aba:cadaLinha: (em fluxo, sem guardar), procura: tabelaDeAbas. Caminho sempre completo.!

!ImperiumAba commentStamp: 'W06 26/Dec/2026' prior: 0!
Uma aba lida. valor: 'C5', formula: 'C5', celula: 'C5', comentario: link: mesclaDe: formatoDe:; as mesmas por linha:coluna: (números). coluna: 'C' (Dictionary linha -> valor), linhas, celulasDaLinha:, valores: 'A1:D10' (Array de linhas), procura: 'texto', somaDa:de:ate:. colunaDoItem acha a coluna do código (1.2.3); item: '4.4.1' dá as linhas do bloco.!

!ImperiumCelula commentStamp: 'W06 26/Dec/2026' prior: 0!
linha coluna endereco; valor (Float, texto, true/false, DateAndTime ou nil), formula ('=...' ou nil; a compartilhada já vem traduzida para a célula), tipo ('s' 'str' 'b' 'e' 'inlineStr' 'd' ou nil), estilo (índice do formato).!

!ImperiumLeitorDeAba commentStamp: 'W06 26/Dec/2026' prior: 0!
Lê o XML de uma aba em janelas de alguns MB e entrega linha por linha. Uso interno da ImperiumPlanilha.!

!ImperiumEndereco commentStamp: 'W06 26/Dec/2026' prior: 0!
Só lado da classe. Endereço: coluna: 'AB' (28), letra: 28 ('AB'), de: 'C5' (linha -> coluna), linha:coluna: ('C5'), faixa: 'A1:D10' ({linha1. coluna1. linha2. coluna2}, nil onde aberta). Texto como o Python escreve: texto: pythonDe: junta: apara:. Código de item: item:.!

!ImperiumEndereco class methodsFor: 'endereco'!
coluna: letras
	"'AB' -> 28"
	| n k |
	n := 0.
	letras do: [:c |
		k := c codePoint bitAnd: 223.
		(k between: 65 and: 90) ifFalse: [^ImperiumErro signal: 'coluna inválida: ' , letras].
		n := n * 26 + k - 64].
	^n! !

!ImperiumEndereco class methodsFor: 'endereco'!
letra: numero
	"28 -> 'AB'"
	| n s |
	n := numero. s := ''.
	[n > 0] whileTrue: [
		s := (String with: (Character codePoint: 65 + (n - 1 \\ 26))) , s.
		n := n - 1 // 26].
	^s! !

!ImperiumEndereco class methodsFor: 'endereco'!
linha: l coluna: c
	^(self letra: c) , l printString! !

!ImperiumEndereco class methodsFor: 'endereco'!
de: endereco
	"'$C$5' -> 5 -> 3 (linha -> coluna)"
	| t i |
	t := (endereco reject: [:c | c = $$]) withBlanksTrimmed.
	i := t findFirst: [:c | c isDigit].
	(i > 1 and: [(t copyFrom: i to: t size) allSatisfy: [:c | c isDigit]]) ifFalse: [^ImperiumErro signal: 'endereço inválido: ' , endereco].
	^(t copyFrom: i to: t size) asNumber -> (self coluna: (t copyFrom: 1 to: i - 1))! !

!ImperiumEndereco class methodsFor: 'endereco'!
faixa: texto
	"'A1:D10' -> #(1 1 10 4); 'C5' -> #(5 3 5 3); 'A:D' -> #(nil 1 nil 4); '13:200' -> #(13 nil 200 nil); nil ou vazio -> nil (tudo)"
	| t i a b |
	(texto isNil or: [texto isEmpty]) ifTrue: [^nil].
	texto isString ifFalse: [^texto].
	t := (texto reject: [:c | c = $$]) withBlanksTrimmed.
	i := t indexOf: $: ifAbsent: [0].
	a := i = 0 ifTrue: [t] ifFalse: [t copyFrom: 1 to: i - 1].
	b := i = 0 ifTrue: [t] ifFalse: [t copyFrom: i + 1 to: t size].
	b isEmpty ifTrue: [b := a].
	a := self ponta: a de: texto. b := self ponta: b de: texto.
	^{a first. a second. b first. b second}! !

!ImperiumEndereco class methodsFor: 'private'!
ponta: t de: texto
	| i letras numeros |
	i := t findFirst: [:c | c isDigit].
	letras := i = 0 ifTrue: [t] ifFalse: [t copyFrom: 1 to: i - 1].
	numeros := i = 0 ifTrue: [''] ifFalse: [t copyFrom: i to: t size].
	(numeros allSatisfy: [:c | c isDigit]) ifFalse: [^ImperiumErro signal: 'faixa inválida: ' , texto].
	^{numeros isEmpty ifTrue: [nil] ifFalse: [numeros asNumber]. letras isEmpty ifTrue: [nil] ifFalse: [self coluna: letras]}! !

!ImperiumEndereco class methodsFor: 'endereco'!
linha: l coluna: c dentroDe: faixa
	faixa isNil ifTrue: [^true].
	((faixa at: 1) notNil and: [l < (faixa at: 1)]) ifTrue: [^false].
	((faixa at: 3) notNil and: [l > (faixa at: 3)]) ifTrue: [^false].
	((faixa at: 2) notNil and: [c < (faixa at: 2)]) ifTrue: [^false].
	^((faixa at: 4) notNil and: [c > (faixa at: 4)]) not! !

!ImperiumEndereco class methodsFor: 'endereco'!
chave: l com: c
	^(l bitShift: 15) + c! !

!ImperiumEndereco class methodsFor: 'texto'!
branco: codigo
	"o que o Python trata como espaço"
	codigo <= 32 ifTrue: [^codigo = 32 or: [(codigo between: 9 and: 13) or: [codigo between: 28 and: 31]]].
	codigo < 133 ifTrue: [^false].
	^codigo = 133 or: [codigo = 160 or: [codigo = 5760 or: [(codigo between: 8192 and: 8202) or: [codigo = 8232 or: [codigo = 8233 or: [codigo = 8239 or: [codigo = 8287 or: [codigo = 12288]]]]]]]]! !

!ImperiumEndereco class methodsFor: 'texto'!
apara: t
	"sem espaços nas pontas"
	| i j |
	i := 1. j := t size.
	[i <= j and: [self branco: (t at: i) codePoint]] whileTrue: [i := i + 1].
	[j >= i and: [self branco: (t at: j) codePoint]] whileTrue: [j := j - 1].
	^(i = 1 and: [j = t size]) ifTrue: [t] ifFalse: [t copyFrom: i to: j]! !

!ImperiumEndereco class methodsFor: 'texto'!
junta: t
	"espaços e quebras repetidos viram um espaço; pontas aparadas"
	| antes mexe |
	antes := true. mexe := false.
	t do: [:c | | k |
		k := c codePoint.
		(k > 32 and: [k < 133])
			ifTrue: [antes := false]
			ifFalse: [
				(self branco: k)
					ifTrue: [(antes or: [k ~= 32]) ifTrue: [mexe := true]. antes := true]
					ifFalse: [antes := false]]].
	(mexe not and: [antes not or: [t isEmpty]]) ifTrue: [^t].
	antes := false. mexe := false.
	^String streamContents: [:ws |
		t do: [:c |
			(self branco: c codePoint)
				ifTrue: [antes := true]
				ifFalse: [
					(antes and: [mexe]) ifTrue: [ws space].
					antes := false. mexe := true.
					ws nextPut: c]]]! !

!ImperiumEndereco class methodsFor: 'texto'!
repr: x
	"Float como o repr do Python: menor texto que volta ao mesmo número"
	| s e dig ponto exp n |
	x isNaN ifTrue: [^'nan'].
	x isInfinite ifTrue: [^x > 0 ifTrue: ['inf'] ifFalse: ['-inf']].
	x = 0.0 ifTrue: [^(x at: 1) = 0 ifTrue: ['0.0'] ifFalse: ['-0.0']].
	x < 0 ifTrue: [^'-' , (self repr: x negated)].
	s := x printString.
	e := s indexOf: $e ifAbsent: [0].
	exp := e = 0 ifTrue: [0] ifFalse: [(s copyFrom: e + 1 to: s size) asNumber].
	dig := e = 0 ifTrue: [s] ifFalse: [s copyFrom: 1 to: e - 1].
	ponto := dig indexOf: $. ifAbsent: [dig size + 1].
	exp := exp + ponto - 1.
	dig := dig reject: [:c | c = $.].
	n := dig findFirst: [:c | c ~= $0].
	dig := dig copyFrom: n to: dig size. exp := exp - (n - 1).
	n := dig findLast: [:c | c ~= $0].
	dig := dig copyFrom: 1 to: n.
	(dig size > 14 and: [dig last codePoint odd]) ifTrue: [dig := self par: dig de: x exp: exp].
	"valor = 0,dig x 10^exp"
	(exp > 16 or: [exp < -3]) ifTrue: [ | k |
		k := exp - 1.
		^dig first asString , (dig size > 1 ifTrue: ['.' , (dig copyFrom: 2 to: dig size)] ifFalse: ['']) ,
			(k < 0 ifTrue: ['e-'] ifFalse: ['e+']) , (ImperiumTexto dois: k abs)].
	exp <= 0 ifTrue: [^'0.' , (String new: exp negated withAll: $0) , dig].
	exp >= dig size ifTrue: [^dig , (String new: exp - dig size withAll: $0) , '.0'].
	^(dig copyFrom: 1 to: exp) , '.' , (dig copyFrom: exp + 1 to: dig size)! !

!ImperiumEndereco class methodsFor: 'private'!
par: dig de: x exp: exp
	"Quando o número está exatamente no meio de dois textos possíveis, o Cuis arredonda para cima e o Python para o par"
	| escala exato n |
	escala := dig size - exp.
	exato := escala >= 0 ifTrue: [x asTrueFraction * (10 raisedTo: escala)] ifFalse: [x asTrueFraction / (10 raisedTo: escala negated)].
	n := dig asNumber.
	^n - exato = (1/2) ifTrue: [(n - 1) printString] ifFalse: [dig]! !

!ImperiumEndereco class methodsFor: 'texto'!
texto: v
	"Valor de célula em texto simples: 5.0 -> '5'; 0.1 -> '0.1'; data -> '26/12/2026'; nil -> ''"
	v isNil ifTrue: [^''].
	v isString ifTrue: [^v].
	v isFloat ifTrue: [^self inteiroOuRepr: v].
	(v isKindOf: DateAndTime) ifTrue: [^(ImperiumBr data: v) copyFrom: 1 to: 10].
	^self pythonDe: v! !

!ImperiumEndereco class methodsFor: 'texto'!
inteiroOuRepr: x
	^(x isInfinite or: [x isNaN or: [x fractionPart ~= 0.0]]) ifTrue: [self repr: x] ifFalse: [x truncated printString]! !

!ImperiumEndereco class methodsFor: 'texto'!
pythonDe: v
	"str() do Python"
	| s |
	v isNil ifTrue: [^'None'].
	v isString ifTrue: [^v].
	v == true ifTrue: [^'True'].
	v == false ifTrue: [^'False'].
	v isFloat ifTrue: [^self repr: v].
	(v isKindOf: DateAndTime) ifFalse: [^v printString].
	s := (self zeros: v yearNumber ate: 4) , '-' , (ImperiumTexto dois: v monthIndex) , '-' , (ImperiumTexto dois: v dayOfMonth) , ' ' ,
		(ImperiumTexto dois: v hour) , ':' , (ImperiumTexto dois: v minute) , ':' , (ImperiumTexto dois: v second).
	^v nanoSecond = 0 ifTrue: [s] ifFalse: [s , '.' , (self zeros: v nanoSecond // 1000 ate: 6)]! !

!ImperiumEndereco class methodsFor: 'texto'!
zeros: n ate: casas
	| s |
	s := n printString.
	^(String new: (casas - s size max: 0) withAll: $0) , s! !

!ImperiumEndereco class methodsFor: 'item'!
codigo: t
	"true se t é código com ponto: 1.28, 9.6.74"
	| antes pontos |
	(t size > 2 and: [t first isDigit and: [t last isDigit]]) ifFalse: [^false].
	antes := false. pontos := 0.
	t do: [:c |
		c = $.
			ifTrue: [antes ifFalse: [^false]. antes := false. pontos := pontos + 1]
			ifFalse: [c isDigit ifFalse: [^false]. antes := true]].
	^pontos > 0! !

!ImperiumEndereco class methodsFor: 'item'!
semPonto: t
	"aparado e sem ponto no fim"
	| s |
	s := self apara: t.
	[s notEmpty and: [s last = $.]] whileTrue: [s := s copyFrom: 1 to: s size - 1].
	^s! !

!ImperiumEndereco class methodsFor: 'item'!
item: v
	"Código de item normalizado ('1.28', '11') ou nil se o valor não é código"
	| s |
	v isNil ifTrue: [^nil].
	v isFloat ifTrue: [^(v > 0 and: [v fractionPart = 0.0 and: [v isInfinite not]]) ifTrue: [v truncated printString] ifFalse: [nil]].
	v isString ifFalse: [^nil].
	s := self semPonto: v.
	(self codigo: s) ifTrue: [^s].
	^(s notEmpty and: [s size <= 3 and: [s allSatisfy: [:c | c isDigit]]]) ifTrue: [s] ifFalse: [nil]! !

!ImperiumCelula methodsFor: 'private'!
setLinha: l coluna: c valor: v formula: f tipo: t estilo: e
	linha := l. coluna := c. valor := v. formula := f. tipo := t. estilo := e! !

!ImperiumCelula methodsFor: 'acesso'!
linha
	^linha! !

!ImperiumCelula methodsFor: 'acesso'!
coluna
	^coluna! !

!ImperiumCelula methodsFor: 'acesso'!
valor
	^valor! !

!ImperiumCelula methodsFor: 'acesso'!
formula
	^formula! !

!ImperiumCelula methodsFor: 'acesso'!
tipo
	^tipo! !

!ImperiumCelula methodsFor: 'acesso'!
estilo
	^estilo! !

!ImperiumCelula methodsFor: 'acesso'!
endereco
	^ImperiumEndereco linha: linha coluna: coluna! !

!ImperiumCelula methodsFor: 'acesso'!
br
	"valor no padrão brasileiro"
	^ImperiumBr de: valor! !

!ImperiumCelula methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: self endereco; nextPutAll: ' = '; nextPutAll: (ImperiumNome curto: self br em: 80).
	formula ifNotNil: [aStream nextPutAll: '   '; nextPutAll: (ImperiumNome curto: formula em: 80)]! !

!ImperiumPlanilha class methodsFor: 'abrir'!
em: umCaminho
	^self new setZip: (ImperiumZip em: umCaminho)! !

!ImperiumPlanilha methodsFor: 'private'!
setZip: umZip
	| wb pr |
	zip := umZip.
	(zip tem: 'xl/workbook.xml') ifFalse: [^ImperiumErro signal: 'não é planilha .xlsx/.xlsm: ' , zip caminho].
	wb := zip xmlDe: 'xl/workbook.xml'.
	pr := wb primeiro: 'workbookPr'.
	data1904 := pr notNil and: [#('1' 'true') includes: (pr em: 'date1904')].
	rels := self relacoesDe: 'xl/workbook.xml'.
	"nome, estado, parte, tipo da relação"
	abas := ((wb primeiro: 'sheets') elementos collect: [:s | | r |
		r := rels at: (s em: 'r:id') ifAbsent: [{nil. ''. nil}].
		{s em: 'name'. (s em: 'state') ifNil: ['visible']. r first. r second}]) asArray! !

!ImperiumPlanilha methodsFor: 'private'!
relacoesDe: parte
	"id -> {alvo. tipo. modo}"
	| i pasta p d |
	i := parte lastIndexOf: $/ ifAbsent: [0].
	pasta := i = 0 ifTrue: [''] ifFalse: [parte copyFrom: 1 to: i - 1].
	p := pasta , '/_rels/' , (parte copyFrom: i + 1 to: parte size) , '.rels'.
	d := OrderedDictionary new.
	(zip tem: p) ifFalse: [^d].
	(zip xmlDe: p) elementos do: [:x | | t |
		t := x em: 'Target'.
		(x em: 'TargetMode') = 'External' ifFalse: [t := self resolve: t em: pasta].
		d at: (x em: 'Id') put: {t. (((x em: 'Type') ifNil: ['?']) findTokens: '/') last. x em: 'TargetMode'}].
	^d! !

!ImperiumPlanilha methodsFor: 'private'!
resolve: alvo em: pasta
	| partes |
	(alvo beginsWith: '/') ifTrue: [^alvo copyFrom: (alvo findFirst: [:c | c ~= $/]) to: alvo size].
	partes := OrderedCollection new.
	(pasta , '/' , alvo findTokens: '/') do: [:q |
		q = '..' ifTrue: [partes notEmpty ifTrue: [partes removeLast]] ifFalse: [q = '.' ifFalse: [partes add: q]]].
	^String streamContents: [:ws | partes do: [:q | ws nextPutAll: q] separatedBy: [ws nextPut: $/]]! !

!ImperiumPlanilha methodsFor: 'private'!
fichaDa: umNome
	^abas detect: [:a | a first = umNome]! !

!ImperiumPlanilha methodsFor: 'acesso'!
caminho
	^zip caminho! !

!ImperiumPlanilha methodsFor: 'acesso'!
zip
	^zip! !

!ImperiumPlanilha methodsFor: 'acesso'!
abas
	"nomes, na ordem da planilha"
	^abas collect: [:a | a first]! !

!ImperiumPlanilha methodsFor: 'acesso'!
fichas
	"{nome. estado. parte. tipo} de cada aba"
	^abas! !

!ImperiumPlanilha methodsFor: 'acesso'!
tamanhoDa: umaAba
	"bytes do XML da aba (nome exato)"
	^zip tamanhoDe: (self fichaDa: umaAba) third! !

!ImperiumPlanilha methodsFor: 'acesso'!
dimensaoDa: umaAba
	"'A1:Q200' como o Excel gravou, ou ''"
	| parte t i j |
	parte := (self fichaDa: umaAba) third.
	(zip tem: parte) ifFalse: [^''].
	t := (zip inicioDe: parte tamanho: 4096) asString.
	i := t indexOfSubCollection: 'dimension ref="' startingAt: 1 ifAbsent: [^''].
	i := i + 15.
	j := t indexOf: $" startingAt: i ifAbsent: [^''].
	^t copyFrom: i to: j - 1! !

!ImperiumPlanilha methodsFor: 'acesso'!
nomeDaAba: pedido
	"Nome exato; número (1 = primeira); sem acento nem caixa; trecho único, ou o nome mais curto que começa pelo trecho"
	| nomes p n iguais |
	nomes := self abas.
	p := pedido isInteger ifTrue: [pedido printString] ifFalse: [pedido].
	(nomes includes: p) ifTrue: [^nomes detect: [:x | x = p]].
	(p notEmpty and: [p size < 5 and: [(p allSatisfy: [:c | c isDigit]) and: [p asNumber between: 1 and: nomes size]]]) ifTrue: [^nomes at: p asNumber].
	n := ImperiumNome norma: p.
	iguais := nomes select: [:x | (ImperiumNome norma: x) = n].
	iguais size = 1 ifTrue: [^iguais first].
	iguais := nomes select: [:x | n isEmpty or: [(ImperiumNome norma: x) includesSubString: n]].
	iguais size = 1 ifTrue: [^iguais first].
	iguais size > 1 ifTrue: [ | menor resto |
		menor := iguais inject: iguais first into: [:a :b | b size < a size ifTrue: [b] ifFalse: [a]].
		resto := iguais reject: [:x | x == menor].
		((ImperiumNome norma: menor) beginsWith: n) & (resto allSatisfy: [:x | x size > menor size]) ifTrue: [^menor].
		^ImperiumErro signal: 'aba ''' , p , ''' ambígua: ' , (self class lista: iguais)].
	^ImperiumErro signal: 'aba ''' , p , ''' não existe. Abas: ' , (self class lista: nomes)! !

!ImperiumPlanilha class methodsFor: 'private'!
lista: textos
	"['a', 'b'] como o Python mostra uma lista"
	^String streamContents: [:ws |
		ws nextPut: $[.
		textos do: [:t | | a |
			a := ((t includes: $') and: [(t includes: $") not]) ifTrue: [$"] ifFalse: [$'].
			ws nextPut: a.
			t do: [:c | (c = $\ or: [c = a]) ifTrue: [ws nextPut: $\]. ws nextPut: c].
			ws nextPut: a]
			separatedBy: [ws nextPutAll: ', '].
		ws nextPut: $]]! !

!ImperiumPlanilha methodsFor: 'partes'!
textos
	"textos compartilhados (sharedStrings), lidos uma vez"
	^textos ifNil: [
		textos := #().
		rels do: [:r | (r second = 'sharedStrings' and: [zip tem: r first]) ifTrue: [textos := ImperiumLeitorDeAba textosDe: (zip bytesDe: r first)]].
		textos]! !

!ImperiumPlanilha methodsFor: 'partes'!
estilos
	"formato numérico (texto do código, ou o número do formato embutido) de cada estilo de célula"
	| alvo st fmts xfs |
	estilos ifNotNil: [^estilos].
	estilos := #(). datas := #().
	alvo := (rels detect: [:r | r second = 'styles'] ifNone: [^estilos]) first.
	(zip tem: alvo) ifFalse: [^estilos].
	st := zip xmlDe: alvo.
	fmts := Dictionary new.
	(st primeiro: 'numFmts') ifNotNil: [:nf |
		nf elementos do: [:x | fmts at: (x em: 'numFmtId') asNumber put: ((x em: 'formatCode') ifNil: [''])]].
	xfs := st primeiro: 'cellXfs'.
	estilos := (xfs ifNil: [#()] ifNotNil: [xfs elementos]) collect: [:x | | id |
		id := ((x em: 'numFmtId') ifNil: ['0']) asNumber.
		fmts at: id ifAbsent: [id]].
	estilos := estilos asArray.
	datas := (xfs ifNil: [#()] ifNotNil: [xfs elementos]) asArray collect: [:x | | id |
		id := ((x em: 'numFmtId') ifNil: ['0']) asNumber.
		(self class dataEmbutida: id) or: [(fmts includesKey: id) and: [self class formatoDeData: (fmts at: id)]]].
	^estilos! !

!ImperiumPlanilha class methodsFor: 'formatos'!
dataEmbutida: id
	^(id between: 14 and: 22) or: [(id between: 27 and: 36) or: [(id between: 45 and: 47) or: [id between: 50 and: 58]]]! !

!ImperiumPlanilha class methodsFor: 'formatos'!
formatoDeData: codigo
	"true se o código do formato é de data ou hora: tem d, y, mmm, h ou ss fora de aspas e colchetes, e nenhum 0 # ?"
	| i n c m t limpo |
	i := 1. n := codigo size.
	limpo := String streamContents: [:ws |
		[i <= n] whileTrue: [
			c := codigo at: i.
			m := c = $" ifTrue: [codigo indexOf: $" startingAt: i + 1 ifAbsent: [0]]
				ifFalse: [c = $[ ifTrue: [codigo indexOf: $] startingAt: i + 1 ifAbsent: [0]]
				ifFalse: [('\_*' includes: c) & (i < n) ifTrue: [i + 1] ifFalse: [0]]].
			m > 0 ifTrue: [i := m] ifFalse: [ws nextPut: c].
			i := i + 1]].
	t := (limpo copyUpTo: $;) asLowercase.
	(t anySatisfy: [:x | '0#?' includes: x]) ifTrue: [^false].
	^(t anySatisfy: [:x | 'dyh' includes: x]) or: [(t includesSubString: 'mmm') or: [t includesSubString: 'ss']]! !

!ImperiumPlanilha methodsFor: 'partes'!
ehData: estilo
	datas ifNil: [self estilos].
	^estilo < datas size and: [datas at: estilo + 1]! !

!ImperiumPlanilha methodsFor: 'partes'!
formatoDoEstilo: n
	"código do formato numérico ('#,##0.00'), ou o número do formato embutido do Excel (0 = Geral)"
	^self estilos at: n + 1 ifAbsent: [0]! !

!ImperiumPlanilha methodsFor: 'partes'!
dataDe: x
	"Número de série do Excel -> DateAndTime (na conta do Python: arredonda ao microssegundo). Fora do calendário, answer o próprio número."
	| dias resto seg micros total base |
	(x isNaN or: [x abs > 3000000.0]) ifTrue: [^x].
	dias := x truncated.
	resto := x fractionPart * 86400.0.
	seg := resto truncated.
	micros := self class arredonda: resto fractionPart * 1.0e6.
	total := (dias * 86400 + seg) * 1000000 + micros.
	base := data1904 ifTrue: [1462] ifFalse: [0].
	"dias desde 30/12/1899"
	dias := total // 86400000000 + base.
	(dias between: -693593 and: 2958465) ifFalse: [^x].
	micros := total \\ 86400000000.
	seg := micros // 1000000.
	^self class dia: dias segundo: seg nano: micros \\ 1000000 * 1000! !

!ImperiumPlanilha class methodsFor: 'private'!
arredonda: x
	"meio para o par"
	| f r |
	f := x floor. r := x - f.
	r > 0.5 ifTrue: [^f + 1].
	r < 0.5 ifTrue: [^f].
	^f even ifTrue: [f] ifFalse: [f + 1]! !

!ImperiumPlanilha class methodsFor: 'private'!
dia: dias segundo: s nano: n
	| z era doe yoe doy mp d m a |
	z := dias - 25569 + 719468.
	era := z // 146097. doe := z - (era * 146097).
	yoe := (doe - (doe // 1460) + (doe // 36524) - (doe // 146096)) // 365.
	doy := doe - (365 * yoe + (yoe // 4) - (yoe // 100)).
	mp := 5 * doy + 2 // 153.
	d := doy - (153 * mp + 2 // 5) + 1.
	m := mp < 10 ifTrue: [mp + 3] ifFalse: [mp - 9].
	a := era * 400 + yoe + (m <= 2 ifTrue: [1] ifFalse: [0]).
	^DateAndTime year: a month: m day: d hour: s // 3600 minute: s \\ 3600 // 60 second: s \\ 60 nanoSecond: n offset: Duration zero! !

!ImperiumPlanilha methodsFor: 'partes'!
pessoas
	"id -> nome de quem escreveu comentário encadeado"
	pessoas ifNil: [
		pessoas := Dictionary new.
		rels do: [:r | (r second = 'person' and: [zip tem: r first]) ifTrue: [
			(zip xmlDe: r first) elementos do: [:p | pessoas at: (p em: 'id') put: ((p em: 'displayName') ifNil: [''])]]]].
	^pessoas! !

!ImperiumPlanilha methodsFor: 'ler'!
aba: pedido
	^self aba: pedido faixa: nil! !

!ImperiumPlanilha methodsFor: 'ler'!
aba: pedido faixa: textoOuFaixa
	"'A1:Q50', 'A:D' ou '13:200'. Com linha final, a leitura das células para ali."
	^self aba: pedido faixa: textoOuFaixa comentarios: true links: true mesclas: true! !

!ImperiumPlanilha methodsFor: 'ler'!
aba: pedido faixa: textoOuFaixa comentarios: c links: l mesclas: m
	"Desligar o que não vai usar economiza tempo"
	| nome parte aba faixa |
	nome := self nomeDaAba: pedido.
	parte := (self fichaDa: nome) third.
	(zip tem: parte) ifFalse: [^ImperiumErro signal: 'a aba ''' , nome , ''' não tem conteúdo no arquivo'].
	faixa := ImperiumEndereco faixa: textoOuFaixa.
	aba := ImperiumAba new setPlanilha: self nome: nome.
	(self leitor: faixa bloco: [:n :celulas | aba poe: celulas linha: n])
		ler: parte mesclas: m links: l em: aba relacoes: (l ifTrue: [self relacoesDe: parte] ifFalse: [nil]).
	c ifTrue: [self comentariosDe: parte faixa: faixa em: aba].
	^aba! !

!ImperiumPlanilha methodsFor: 'ler'!
aba: pedido cadaLinha: umBloco
	"Aba enorme, sem guardar nada: o bloco recebe o número da linha e o Array das células preenchidas"
	self aba: pedido faixa: nil cadaLinha: umBloco! !

!ImperiumPlanilha methodsFor: 'ler'!
aba: pedido faixa: textoOuFaixa cadaLinha: umBloco
	| parte |
	parte := (self fichaDa: (self nomeDaAba: pedido)) third.
	(zip tem: parte) ifFalse: [^self].
	(self leitor: (ImperiumEndereco faixa: textoOuFaixa) bloco: umBloco) ler: parte mesclas: false links: false em: nil relacoes: nil! !

!ImperiumPlanilha methodsFor: 'private'!
leitor: faixa bloco: umBloco
	^ImperiumLeitorDeAba new setPlanilha: self faixa: faixa bloco: umBloco! !

!ImperiumPlanilha methodsFor: 'private'!
comentariosDe: parte faixa: faixa em: aba
	"notas e comentários encadeados; a nota de compatibilidade do encadeado é descartada"
	(self relacoesDe: parte) do: [:r |
		(zip tem: r first) ifTrue: [
			r second = 'comments' ifTrue: [ | x autores |
				x := zip xmlDe: r first.
				autores := (x primeiro: 'authors') elementos collect: [:a | a texto].
				(x primeiro: 'commentList') elementos do: [:cm |
					self comentario: cm faixa: faixa em: aba ficha: {autores at: ((cm em: 'authorId') ifNil: ['0']) asNumber + 1. cm textoDosT. 'nota'. ''}]].
			r second = 'threadedComment' ifTrue: [
				(zip xmlDe: r first) elementos do: [:cm | | id |
					id := cm em: 'personId'.
					self comentario: cm faixa: faixa em: aba ficha: {self pessoas at: id ifAbsent: [id ifNil: ['']].
						(ImperiumXml junta: ((cm todos: 'text') collect: [:t | t texto])).
						(cm em: 'parentId') ifNil: ['encadeado'] ifNotNil: ['resposta'].
						(cm em: 'dT') ifNil: ['']}]]]].
	aba limpaNotasDeCompatibilidade! !

!ImperiumPlanilha methodsFor: 'private'!
comentario: cm faixa: faixa em: aba ficha: ficha
	| e |
	e := ImperiumEndereco de: (cm em: 'ref').
	(ImperiumEndereco linha: e key coluna: e value dentroDe: faixa) ifTrue: [aba comenta: e ficha: ficha]! !

!ImperiumPlanilha methodsFor: 'ler'!
contaComentariosDa: umaAba
	| parte n t |
	parte := (self fichaDa: umaAba) third.
	n := 0.
	(zip tem: parte) ifTrue: [
		(self relacoesDe: parte) do: [:r |
			((#('comments' 'threadedComment') includes: r second) and: [zip tem: r first]) ifTrue: [
				t := zip bytesDe: r first.
				#('<comment ' '<threadedComment ') do: [:marca | | i |
					i := 1.
					[(i := String findSubstring: marca in: t startingAt: i matchTable: String caseSensitiveOrder) > 0] whileTrue: [n := n + 1. i := i + 8]]]]].
	^n! !

!ImperiumPlanilha methodsFor: 'consultar'!
tabelaDeAbas
	"ImperiumTabela: nº, aba, estado, XML, dimensão, comentários"
	| i |
	i := 0.
	^ImperiumTabela colunas: #('nº' 'aba' 'estado' 'XML' 'dimensão' 'comentários') linhas: (abas collect: [:a |
		i := i + 1.
		{i. a first. a second = 'visible' ifTrue: [''] ifFalse: [a second].
			(ImperiumBr de: (ImperiumBr escalado: (zip tamanhoDe: a third) / 1.0e6 casas: 2) / 100.0) , ' MB'.
			self dimensaoDa: a first. self contaComentariosDa: a first}])! !

!ImperiumPlanilha methodsFor: 'consultar'!
procura: termo
	"Em todas as abas, sem diferença de acento nem de caixa: ImperiumLista de 'aba!!C5: texto'"
	^self procura: termo aba: nil! !

!ImperiumPlanilha methodsFor: 'consultar'!
procura: termo aba: nomeOuNil
	| lista |
	lista := OrderedCollection new.
	self procura: termo aba: nomeOuNil do: [:aba :cel :t | lista add: aba , '!!' , cel endereco , ': ' , (ImperiumNome curto: t em: 140)].
	^ImperiumLista de: lista! !

!ImperiumPlanilha methodsFor: 'consultar'!
procura: termo aba: nomeOuNil do: umBloco
	"O bloco recebe a aba, a ImperiumCelula e o texto dela"
	| alvo achados numerico |
	alvo := ImperiumNome dobra: termo.
	"o texto compartilhado se confere uma vez só; número só quando o termo cabe num número"
	achados := IdentityDictionary new.
	numerico := alvo allSatisfy: [:c | '0123456789.+-einfa' includes: c].
	(nomeOuNil ifNil: [self abas] ifNotNil: [{self nomeDaAba: nomeOuNil}]) do: [:n |
		self aba: n cadaLinha: [:l :celulas | celulas do: [:c | | v t |
			((v := c valor) isNil or: [v isFloat and: [numerico not]]) ifFalse: [
				t := v isFloat ifTrue: [ImperiumEndereco inteiroOuRepr: v] ifFalse: [ImperiumEndereco pythonDe: v].
				(v isString ifTrue: [achados at: v ifAbsentPut: [(ImperiumNome dobra: v) includesSubString: alvo]] ifFalse: [(ImperiumNome dobra: t) includesSubString: alvo])
					ifTrue: [umBloco value: n value: c value: t]]]]]! !

!ImperiumPlanilha methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'ImperiumPlanilha '; nextPutAll: (ImperiumCaminho nome: self caminho); nextPutAll: ': '; print: abas size; nextPutAll: ' abas'! !

!ImperiumAba methodsFor: 'private'!
setPlanilha: p nome: n
	planilha := p. nome := n.
	fileiras := OrderedDictionary new.
	mesclas := OrderedCollection new.
	comentarios := OrderedDictionary new.
	links := OrderedDictionary new! !

!ImperiumAba methodsFor: 'private'!
poe: celulas linha: n
	fileiras at: n put: celulas! !

!ImperiumAba methodsFor: 'private'!
comenta: e ficha: ficha
	(comentarios at: (ImperiumEndereco chave: e key com: e value) ifAbsentPut: [OrderedCollection new]) add: ficha! !

!ImperiumAba methodsFor: 'private'!
limpaNotasDeCompatibilidade
	comentarios keysAndValuesDo: [:k :l |
		(l anySatisfy: [:x | x third ~= 'nota']) ifTrue: [ | r |
			r := l reject: [:x | x third = 'nota' and: [x second includesSubString: '[Threaded comment]']].
			r isEmpty ifFalse: [comentarios at: k put: r]]]! !

!ImperiumAba methodsFor: 'acesso'!
nome
	^nome! !

!ImperiumAba methodsFor: 'acesso'!
planilha
	^planilha! !

!ImperiumAba methodsFor: 'acesso'!
mesclas
	"{linha1. coluna1. linha2. coluna2} de cada mescla"
	^mesclas! !

!ImperiumAba methodsFor: 'acesso'!
comentarios
	"chave (ImperiumEndereco chave:com:) -> fichas {autor. texto. tipo. data}"
	^comentarios! !

!ImperiumAba methodsFor: 'acesso'!
links
	^links! !

!ImperiumAba methodsFor: 'acesso'!
total
	"quantas células preenchidas"
	^fileiras inject: 0 into: [:s :f | s + f size]! !

!ImperiumAba methodsFor: 'acesso'!
linhas
	"números das linhas que têm célula, comentário ou link, em ordem"
	| todas |
	^ordenadas ifNil: [
		todas := Set new.
		fileiras keysDo: [:k | todas add: k].
		comentarios keysDo: [:k | todas add: (k bitShift: -15)].
		links keysDo: [:k | todas add: (k bitShift: -15)].
		ordenadas := todas asArray sort]! !

!ImperiumAba methodsFor: 'acesso'!
celulasDaLinha: n
	"Array de ImperiumCelula, da esquerda para a direita; vazio se a linha não tem"
	^fileiras at: n ifAbsent: [#()]! !

!ImperiumAba methodsFor: 'acesso'!
celulasDo: umBloco
	fileiras do: [:f | f do: umBloco]! !

!ImperiumAba methodsFor: 'acesso'!
linha: l coluna: c
	"ImperiumCelula ou nil; c em número ou letra"
	| f i j m k n |
	f := fileiras at: l ifAbsent: [^nil].
	n := c isString ifTrue: [ImperiumEndereco coluna: c] ifFalse: [c].
	i := 1. j := f size.
	[i <= j] whileTrue: [
		m := i + j // 2.
		k := (f at: m) coluna.
		k = n ifTrue: [^f at: m].
		k < n ifTrue: [i := m + 1] ifFalse: [j := m - 1]].
	^nil! !

!ImperiumAba methodsFor: 'acesso'!
celula: endereco
	| e |
	e := ImperiumEndereco de: endereco.
	^self linha: e key coluna: e value! !

!ImperiumAba methodsFor: 'acesso'!
valor: endereco
	^(self celula: endereco) ifNotNil: [:c | c valor]! !

!ImperiumAba methodsFor: 'acesso'!
formula: endereco
	^(self celula: endereco) ifNotNil: [:c | c formula]! !

!ImperiumAba methodsFor: 'acesso'!
valorLinha: l coluna: c
	^(self linha: l coluna: c) ifNotNil: [:x | x valor]! !

!ImperiumAba methodsFor: 'acesso'!
formatoDe: endereco
	"código do formato numérico, ou o número do formato embutido"
	^(self celula: endereco) ifNotNil: [:c | planilha formatoDoEstilo: c estilo]! !

!ImperiumAba methodsFor: 'acesso'!
comentario: endereco
	"texto do comentário (respostas separadas por ---), ou nil"
	| e |
	e := ImperiumEndereco de: endereco.
	^(comentarios at: (ImperiumEndereco chave: e key com: e value) ifAbsent: [nil]) ifNotNil: [:l | self class textoDe: l]! !

!ImperiumAba class methodsFor: 'private'!
textoDe: fichas
	fichas isNil ifTrue: [^''].
	^String streamContents: [:ws |
		fichas do: [:x | ws nextPutAll: (ImperiumEndereco apara: (x second copyReplaceAll: String crlfString with: String lfString))]
			separatedBy: [ws nextPutAll: String lfString , '---' , String lfString]]! !

!ImperiumAba methodsFor: 'acesso'!
comentarioDaChave: k
	^self class textoDe: (comentarios at: k ifAbsent: [nil])! !

!ImperiumAba methodsFor: 'acesso'!
link: endereco
	| e |
	e := ImperiumEndereco de: endereco.
	^links at: (ImperiumEndereco chave: e key com: e value) ifAbsent: [nil]! !

!ImperiumAba methodsFor: 'acesso'!
mesclaLinha: l coluna: c
	"{linha1. coluna1. linha2. coluna2} da mescla que cobre a célula, ou nil; mescla com mais de 5.000 células fica fora"
	indiceMesclas ifNil: [
		indiceMesclas := Dictionary new.
		mesclas do: [:m |
			((m at: 3) - (m at: 1) + 1) * ((m at: 4) - (m at: 2) + 1) <= 5000 ifTrue: [
				(m at: 1) to: (m at: 3) do: [:r | (m at: 2) to: (m at: 4) do: [:k | indiceMesclas at: (ImperiumEndereco chave: r com: k) put: m]]]]].
	^indiceMesclas at: (ImperiumEndereco chave: l com: c) ifAbsent: [nil]! !

!ImperiumAba methodsFor: 'acesso'!
mesclaDe: endereco
	"'A1:C3' ou nil"
	| e |
	e := ImperiumEndereco de: endereco.
	^(self mesclaLinha: e key coluna: e value) ifNotNil: [:m | self class textoDaMescla: m]! !

!ImperiumAba class methodsFor: 'private'!
textoDaMescla: m
	^(ImperiumEndereco linha: (m at: 1) coluna: (m at: 2)) , ':' , (ImperiumEndereco linha: (m at: 3) coluna: (m at: 4))! !

!ImperiumAba methodsFor: 'acesso'!
maximaLinha
	^fileiras isEmpty ifTrue: [0] ifFalse: [fileiras keys inject: 0 into: [:a :b | a max: b]]! !

!ImperiumAba methodsFor: 'acesso'!
maximaColuna
	^fileiras inject: 0 into: [:a :f | f isEmpty ifTrue: [a] ifFalse: [a max: f last coluna]]! !

!ImperiumAba methodsFor: 'consultar'!
coluna: letraOuNumero
	"Dictionary linha -> valor, na ordem das linhas"
	| c d |
	c := letraOuNumero isString ifTrue: [ImperiumEndereco coluna: letraOuNumero] ifFalse: [letraOuNumero].
	d := OrderedDictionary new.
	fileiras keysDo: [:l | (self valorLinha: l coluna: c) ifNotNil: [:v | d at: l put: v]].
	^d! !

!ImperiumAba methodsFor: 'consultar'!
valores: textoDaFaixa
	"Array de linhas (Array de valores, nil onde vazio): a faixa toda, como o Value do Excel"
	| f |
	f := ImperiumEndereco faixa: textoDaFaixa.
	^(((f at: 1) ifNil: [1]) to: ((f at: 3) ifNil: [self maximaLinha])) asArray collect: [:l |
		(((f at: 2) ifNil: [1]) to: ((f at: 4) ifNil: [self maximaColuna])) asArray collect: [:c | self valorLinha: l coluna: c]]! !

!ImperiumAba methodsFor: 'consultar'!
soma: textoDaFaixa
	"soma dos números da faixa, em Float, como o SOMA do Excel"
	| f s |
	f := ImperiumEndereco faixa: textoDaFaixa.
	s := 0.0.
	self celulasDo: [:c | (c valor isFloat and: [ImperiumEndereco linha: c linha coluna: c coluna dentroDe: f]) ifTrue: [s := s + c valor]].
	^s! !

!ImperiumAba methodsFor: 'consultar'!
procura: termo
	"ImperiumLista das ImperiumCelula com o termo no valor, sem diferença de acento nem de caixa"
	| alvo lista |
	alvo := ImperiumNome dobra: termo.
	lista := OrderedCollection new.
	self celulasDo: [:c | (c valor notNil and: [(ImperiumNome dobra: (ImperiumEndereco texto: c valor)) includesSubString: alvo]) ifTrue: [lista add: c]].
	^ImperiumLista de: lista! !

!ImperiumAba methodsFor: 'itens'!
colunaDoItem
	"Número da coluna do código de item, entre as 12 primeiras: a de mais códigos 1.2.3 distintos (mínimo 5), com até 20 %
	 de repetição; nil se não há (coluna de código SINAPI repetido não serve de chave)"
	| cods melhor maior |
	cods := OrderedDictionary new.
	self celulasDo: [:c | | s |
		(c coluna <= 12 and: [c valor isString and: [c valor size > 2]]) ifTrue: [
			s := ImperiumEndereco semPonto: c valor.
			(ImperiumEndereco codigo: s) ifTrue: [(cods at: c coluna ifAbsentPut: [OrderedCollection new]) add: s]]].
	melhor := nil. maior := 0.
	cods keysAndValuesDo: [:c :l | | d |
		d := l asSet size.
		(d >= 5 and: [1 - (d asFloat / l size) <= 0.2 and: [d > maior]]) ifTrue: [melhor := c. maior := d]].
	^melhor! !

!ImperiumAba methodsFor: 'itens'!
colunaDaDescricao: colunaItem
	"a de mais textos com mais de 25 caracteres nas linhas de item"
	| cont melhor maior |
	colunaItem isNil ifTrue: [^nil].
	cont := OrderedDictionary new.
	fileiras keysAndValuesDo: [:l :f |
		(ImperiumEndereco item: (self valorLinha: l coluna: colunaItem)) ifNotNil: [
			f do: [:c | (c coluna ~= colunaItem and: [c valor isString and: [c valor size > 25]]) ifTrue: [
				cont at: c coluna put: (cont at: c coluna ifAbsent: [0]) + 1]]]].
	melhor := nil. maior := 0.
	cont keysAndValuesDo: [:c :n | n > maior ifTrue: [melhor := c. maior := n]].
	^melhor! !

!ImperiumAba methodsFor: 'itens'!
blocos: colunaItem
	"Array de chave -> linhas: um bloco começa a cada célula preenchida na coluna de item. Texto vira 'TXT:...', repetido ganha '#2';
	 o que vem antes do primeiro item fica em '(início)'."
	| lista vistos |
	lista := OrderedCollection with: '(início)' -> OrderedCollection new.
	vistos := Dictionary new.
	self linhas do: [:l | | v t k n |
		v := self valorLinha: l coluna: colunaItem.
		t := v isNil ifTrue: [''] ifFalse: [ImperiumEndereco apara: (ImperiumEndereco pythonDe: v)].
		t isEmpty
			ifTrue: [lista last value add: l]
			ifFalse: [
				k := (ImperiumEndereco item: v) ifNil: [
					t := (ImperiumEndereco junta: t) asUppercase.
					'TXT:' , (t copyFrom: 1 to: (80 min: t size))].
				n := (vistos at: k ifAbsent: [0]) + 1.
				vistos at: k put: n.
				n > 1 ifTrue: [k := k , '#' , n printString].
				lista add: k -> (OrderedCollection with: l)]].
	^(lista reject: [:p | p value isEmpty]) asArray! !

!ImperiumAba methodsFor: 'itens'!
linhasDosItens: codigos coluna: colunaItem
	"Linhas dos blocos desses códigos e dos subitens (11 pega 11.x)"
	| r |
	r := OrderedCollection new.
	(self blocos: colunaItem) do: [:p | | k |
		k := p key copyUpTo: $#.
		(codigos anySatisfy: [:x | k = x or: [k beginsWith: x , '.']]) ifTrue: [r addAll: p value]].
	^r asArray! !

!ImperiumAba methodsFor: 'itens'!
item: codigo
	"Linhas do bloco do item e dos subitens, pela coluna detectada"
	| c |
	c := self colunaDoItem ifNil: [^ImperiumErro signal: 'não achei a coluna de item na aba ' , nome].
	^self linhasDosItens: {codigo} coluna: c! !

!ImperiumAba methodsFor: 'itens'!
cabecalhos: colunaItem
	"coluna -> rótulo, pelos textos das 4 linhas acima do primeiro item; rótulo de mescla vale para as colunas dela (até 8)"
	| r0 topo pos saida |
	saida := OrderedDictionary new.
	colunaItem isNil ifTrue: [^saida].
	r0 := nil.
	fileiras keysDo: [:l | ((r0 isNil or: [l < r0]) and: [(ImperiumEndereco item: (self valorLinha: l coluna: colunaItem)) notNil]) ifTrue: [r0 := l]].
	r0 isNil ifTrue: [^saida].
	topo := r0 - 4 max: 1.
	pos := OrderedDictionary new.
	topo to: r0 - 1 do: [:l | (self celulasDaLinha: l) do: [:c |
		(c valor isString and: [(ImperiumEndereco junta: c valor) notEmpty]) ifTrue: [
			(pos at: c coluna ifAbsentPut: [OrderedCollection new]) add: l -> (ImperiumEndereco junta: c valor)]]].
	mesclas do: [:m | | v |
		((m at: 1) < r0 and: [(m at: 3) >= topo and: [(m at: 4) > (m at: 2) and: [(m at: 4) - (m at: 2) < 8]]]) ifTrue: [
			v := self valorLinha: (m at: 1) coluna: (m at: 2).
			(v isString and: [(ImperiumEndereco junta: v) notEmpty]) ifTrue: [
				(m at: 2) + 1 to: (m at: 4) do: [:c | (pos at: c ifAbsentPut: [OrderedCollection new]) add: (m at: 1) -> (ImperiumEndereco junta: v)]]]].
	pos keysAndValuesDo: [:c :l | | vistos t |
		vistos := OrderedCollection new.
		(l asArray sort: [:a :b | a key < b key or: [a key = b key and: [(ImperiumNome chave: (ImperiumNome chave: a value) antes: (ImperiumNome chave: b value))]]]) do: [:p |
			(vistos includes: p value) ifFalse: [vistos add: p value]].
		t := String streamContents: [:ws | vistos do: [:x | ws nextPutAll: x] separatedBy: [ws nextPutAll: ' / ']].
		saida at: c put: (t copyFrom: 1 to: (80 min: t size))].
	^saida! !

!ImperiumAba methodsFor: 'consultar'!
detalhe: endereco
	"valor, fórmula, comentário, link e mescla da célula, em uma linha"
	| c |
	c := self celula: endereco.
	^String streamContents: [:ws |
		ws nextPutAll: nome; nextPut: $!!; nextPutAll: endereco; nextPutAll: ' = '; nextPutAll: (c ifNil: ['(vazia)'] ifNotNil: [c br]).
		(c notNil and: [c formula notNil]) ifTrue: [ws nextPutAll: '   fórmula '; nextPutAll: c formula].
		(self comentario: endereco) ifNotNil: [:t | ws nextPutAll: '   comentário: '; nextPutAll: (ImperiumNome curto: t em: 120)].
		(self link: endereco) ifNotNil: [:t | ws nextPutAll: '   link: '; nextPutAll: t].
		(self mesclaDe: endereco) ifNotNil: [:t | ws nextPutAll: '   mescla '; nextPutAll: t]]! !

!ImperiumAba methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'ImperiumAba '''; nextPutAll: nome; nextPutAll: ''': '; nextPutAll: (ImperiumTexto milhar: self total); nextPutAll: ' células, ';
		print: mesclas size; nextPutAll: ' mesclas, '; print: comentarios size; nextPutAll: ' com comentário, '; print: links size; nextPutAll: ' links'! !

!ImperiumLeitorDeAba class methodsFor: 'textos compartilhados'!
textosDe: bytes
	"sharedStrings.xml -> Array de textos (texto rico juntado; o fonético fica fora)"
	| lista i n k p x fecha partes dentro j ini |
	lista := OrderedCollection new.
	n := bytes size.
	p := self prefixoDe: bytes.
	i := 1. partes := nil. dentro := false. j := 0.
	[(i := ByteArray indexOfByte: 60 inBytes: bytes startingAt: i) > 0] whileTrue: [
		k := i + 1.
		fecha := (bytes at: k) = 47.
		fecha ifTrue: [k := k + 1].
		k := k + p.
		x := k + 1 <= n ifTrue: [(bytes at: k) * 256 + (bytes at: k + 1)] ifFalse: [0].
		"si = 115 105; t> = 116 62; t(espaço) = 116 32; t/ = 116 47; rP(h) = 114 80"
		x = 29545 ifTrue: [
			fecha
				ifTrue: [lista add: (self une: partes). partes := nil]
				ifFalse: [
					partes := nil. dentro := false.
					j := ByteArray indexOfByte: 62 inBytes: bytes startingAt: k.
					(bytes at: j - 1) = 47 ifTrue: [lista add: '']]].
		(x = 29264 and: [(bytes at: k + 2) = 104 and: [(bytes at: k + 3) = 32 or: [(bytes at: k + 3) = 62]]]) ifTrue: [dentro := fecha not].
		((x = 29758 or: [x = 29728]) and: [fecha not and: [dentro not]]) ifTrue: [
			ini := (ByteArray indexOfByte: 62 inBytes: bytes startingAt: k) + 1.
			(bytes at: ini - 2) = 47 ifFalse: [
				j := ByteArray indexOfByte: 60 inBytes: bytes startingAt: ini.
				(bytes at: j + 1) = 33 ifTrue: [^ImperiumErro signal: 'texto compartilhado com CDATA: não previsto'].
				partes := {partes. ImperiumXml texto: bytes de: ini ate: j - 1}.
				k := j - 1]].
		i := k].
	^lista asArray! !

!ImperiumLeitorDeAba class methodsFor: 'private'!
une: partes
	"partes = nil ou {anterior. texto}"
	partes isNil ifTrue: [^''].
	partes first isNil ifTrue: [^partes second].
	^(self une: partes first) , partes second! !

!ImperiumLeitorDeAba class methodsFor: 'private'!
prefixoDe: bytes
	"tamanho do prefixo do elemento raiz com os dois-pontos ('x:worksheet' -> 2), 0 se não há"
	| i j |
	i := 1.
	[i := ByteArray indexOfByte: 60 inBytes: bytes startingAt: i.
	 i = 0 ifTrue: [^ImperiumXml malformado].
	 (bytes at: i + 1) = 63 or: [(bytes at: i + 1) = 33]] whileTrue: [i := i + 1].
	j := i + 1.
	[(#[32 62 47 9 10 13] includes: (bytes at: j))] whileFalse: [
		(bytes at: j) = 58 ifTrue: [^j - i].
		j := j + 1].
	^0! !

!ImperiumLeitorDeAba methodsFor: 'private'!
setPlanilha: p faixa: f bloco: umBloco
	planilha := p. faixa := f. bloco := umBloco.
	comDatas := true.
	mestres := Dictionary new! !

!ImperiumLeitorDeAba methodsFor: 'ler'!
ler: parte mesclas: m links: l em: aba relacoes: rel
	| estado |
	textos := planilha textos.
	planilha estilos.
	Potencias ifNil: [Potencias := (0 to: 22) asArray collect: [:k | (10 raisedTo: k) asFloat]].
	px := nil. cauda := nil.
	estado := #antes. linha := 0.
	planilha zip janelasDe: parte tamanho: 6000000 do: [:janela :cheio :ultima | | usado i |
		b := janela.
		px ifNil: [px := ImperiumLeitorDeAba prefixoDe: b.].
		usado := 0.
		estado = #antes ifTrue: [
			i := self acha: 'sheetData' fecha: false desde: 1 ate: cheio.
			i > 0 ifTrue: [ | f |
				f := ByteArray indexOfByte: 62 inBytes: b startingAt: i.
				(b at: f - 1) = 47 ifTrue: [estado := #cauda] ifFalse: [estado := #dentro].
				usado := f]].
		estado = #dentro ifTrue: [
			fim := self acha: 'sheetData' fecha: true desde: usado + 1 ate: cheio.
			fim > 0
				ifTrue: [self linhasDe: usado + 1 ate: fim. usado := fim. estado := #cauda]
				ifFalse: [
					fim := self ultimaLinhaAte: cheio desde: usado + 1.
					fim > 0 ifTrue: [
						(self linhasDe: usado + 1 ate: fim) ifFalse: [estado := #pula].
						usado := fim - 1]]].
		estado = #pula ifTrue: [
			fim := self acha: 'sheetData' fecha: true desde: usado + 1 ate: cheio.
			fim > 0 ifTrue: [usado := fim. estado := #cauda] ifFalse: [usado := cheio - 40 max: usado]].
		(ultima and: [m or: [l]]) ifTrue: [self caudaDe: usado + 1 ate: cheio mesclas: m links: l em: aba relacoes: rel].
		usado].
	b := nil! !

!ImperiumLeitorDeAba methodsFor: 'private'!
acha: nome fecha: ehFim desde: i ate: cheio
	"posição do < de <nome ou </nome; 0 se não está na janela"
	| r n |
	n := i.
	[r := String findSubstring: nome in: b startingAt: n matchTable: String caseSensitiveOrder.
	 (r = 0 or: [r > cheio]) ifTrue: [^0].
	 r := r - px.
	 ehFim
		ifTrue: [((b at: r - 1) = 47 and: [(b at: r - 2) = 60]) ifTrue: [^r - 2]]
		ifFalse: [(b at: r - 1) = 60 ifTrue: [^r - 1]].
	 n := r + px + 1.
	 true] whileTrue! !

!ImperiumLeitorDeAba methodsFor: 'private'!
ultimaLinhaAte: cheio desde: inicio
	"posição do último <row da janela: até ali as linhas estão inteiras"
	| i |
	i := cheio - 5 - px.
	[i > inicio] whileTrue: [
		((b at: i) = 60 and: [(b at: i + 1 + px) = 114 and: [(b at: i + 2 + px) = 111 and: [(b at: i + 3 + px) = 119]]]) ifTrue: [^i].
		i := i - 1].
	^0! !

!ImperiumLeitorDeAba methodsFor: 'private'!
linhasDe: inicio ate: limite
	"Percorre <row> e <c> até o limite. Answer false quando passou da última linha da faixa."
	| i k x celulas r2 p |
	r2 := faixa ifNotNil: [faixa at: 3].
	celulas := nil.
	i := inicio.
	[i := ByteArray indexOfByte: 60 inBytes: b startingAt: i.
	 i > 0 and: [i < limite]] whileTrue: [
		k := b at: (p := i + 1 + px).
		x := b at: p + 1.
		(k = 99 "c" and: [x = 32 or: [x = 62 or: [x = 47 or: [x = 10 or: [x = 13]]]]])
			ifTrue: [
				i := self atributos: p + 1.
				(b at: i - 1) = 47 ifFalse: [
					i := self celulaEm: i + 1 guarda: [:c | celulas ifNil: [celulas := OrderedCollection new]. celulas add: c]]]
			ifFalse: [
				(k = 114 and: [x = 111 and: [(b at: p + 2) = 119]])
					ifTrue: [
						celulas ifNotNil: [bloco value: linha value: celulas asArray. celulas := nil].
						i := self atributos: p + 3.
						"o atributo r da linha é um número só"
						(r2 notNil and: [atrIni > 0 and: [(self inteiro: atrIni ate: atrFim) > r2]]) ifTrue: [^false]]
					ifFalse: [i := i + 1]]].
	celulas ifNotNil: [bloco value: linha value: celulas asArray].
	^true! !

!ImperiumLeitorDeAba methodsFor: 'private'!
inteiro: i ate: j
	| n |
	n := 0.
	i to: j do: [:p | n := n * 10 + (b at: p) - 48].
	^n! !

!ImperiumLeitorDeAba methodsFor: 'private'!
atributos: inicio
	"Lê r, s e t (os únicos de uma letra que interessam); answer a posição do >"
	| p k asp ini f nome |
	atrIni := 0. atrFim := 0. atrTipo := nil. atrEstilo := 0.
	p := inicio.
	[k := b at: p.
	 k = 62] whileFalse: [
		(k <= 32 or: [k = 47])
			ifTrue: [p := p + 1]
			ifFalse: [
				nome := k.
				ini := p.
				[(b at: p) = 61] whileFalse: [p := p + 1].
				(p - ini) = 1 ifFalse: [nome := 0].
				p := p + 1.
				[(asp := b at: p) <= 32] whileTrue: [p := p + 1].
				f := ByteArray indexOfByte: asp inBytes: b startingAt: p + 1.
				nome = 114 ifTrue: [atrIni := p + 1. atrFim := f - 1].
				nome = 115 ifTrue: [atrEstilo := self inteiro: p + 1 ate: f - 1].
				nome = 116 ifTrue: [atrTipo := (b copyFrom: p + 1 to: f - 1) asString].
				p := f + 1]].
	^p! !

!ImperiumLeitorDeAba methodsFor: 'private'!
celulaEm: inicio guarda: umBloco
	"Conteúdo de <c ...> até </c>; answer a posição depois do </c>"
	| i k p v tipo estilo l c v1 v2 formula ft si rico val ini j ref temV |
	tipo := atrTipo. estilo := atrEstilo.
	"endereço"
	c := 0. p := atrIni.
	[p <= atrFim and: [(k := b at: p) >= 65]] whileTrue: [c := c * 26 + (k bitAnd: 31). p := p + 1].
	l := self inteiro: p ate: atrFim.
	atrIni = 0 ifTrue: [^ImperiumErro signal: 'célula sem endereço no XML da aba: não previsto'].
	v1 := 0. v2 := -1. temV := false. formula := nil. rico := nil.
	i := inicio.
	[i := ByteArray indexOfByte: 60 inBytes: b startingAt: i.
	 (b at: i + 1) = 47 and: [(b at: i + 2 + px) = 99 and: [(b at: i + 3 + px) = 62 or: [(b at: i + 3 + px) = 32]]]] whileFalse: [
		p := i + 1 + px.
		k := b at: p.
		(b at: i + 1) = 33 ifTrue: [^ImperiumErro signal: 'célula com CDATA ou comentário no XML: não previsto'].
		(b at: i + 1) = 47
			ifTrue: [i := i + 1]
			ifFalse: [
				j := ByteArray indexOfByte: 62 inBytes: b startingAt: p.
				ini := j + 1.
				(k = 118 and: [(b at: p + 1) = 62 or: [(b at: p + 1) = 32 or: [(b at: p + 1) = 47]]]) ifTrue: [
					(b at: j - 1) = 47 ifFalse: [
						v1 := ini. v2 := (ByteArray indexOfByte: 60 inBytes: b startingAt: ini) - 1.
						temV := v2 >= v1.
						j := v2]].
				(k = 102 and: [(b at: p + 1) = 62 or: [(b at: p + 1) = 32 or: [(b at: p + 1) = 47]]]) ifTrue: [
					ft := nil. si := nil.
					(b at: p + 1) = 62 ifFalse: [
						ft := self atributo: 't' de: p + 1 ate: j.
						ft = 'shared' ifTrue: [si := self atributo: 'si' de: p + 1 ate: j]].
					v := nil.
					(b at: j - 1) = 47 ifFalse: [
						p := (ByteArray indexOfByte: 60 inBytes: b startingAt: ini) - 1.
						v := ImperiumXml texto: b de: ini ate: p.
						j := p].
					(v notNil and: [v notEmpty])
						ifTrue: [
							formula := '=' , v.
							si ifNotNil: [mestres at: si put: {l. c. ImperiumFormula de: formula}]]
						ifFalse: [
							si ifNotNil: [
								ref := mestres at: si ifAbsent: [nil].
								ref ifNotNil: [formula := ref third linhas: l - ref first colunas: c - ref second]]]].
				(k = 105 and: [(b at: p + 1) = 115]) ifTrue: [
					(b at: j - 1) = 47 ifTrue: [rico := ''] ifFalse: [
					p := String findSubstring: 'is>' in: b startingAt: ini matchTable: String caseSensitiveOrder.
					[(b at: p - 1 - px) = 47] whileFalse: [p := String findSubstring: 'is>' in: b startingAt: p + 1 matchTable: String caseSensitiveOrder].
					rico := (ImperiumXml ler: '<r>' asByteArray , (b copyFrom: ini to: p - 3 - px) , '</r>' asByteArray) textoDosT.
					j := p + 1]].
				i := j]].
	i := i + 4 + px.
	(ImperiumEndereco linha: l coluna: c dentroDe: faixa) ifFalse: [^i].
	val := self valorTipo: tipo estilo: estilo de: v1 ate: v2 tem: temV rico: rico.
	(val isNil and: [formula isNil]) ifTrue: [^i].
	linha := l.
	umBloco value: (ImperiumCelula new setLinha: l coluna: c valor: val formula: formula tipo: tipo estilo: estilo).
	^i! !

!ImperiumLeitorDeAba methodsFor: 'private'!
atributo: nome de: inicio ate: fimDaTag
	"valor de um atributo pelo nome exato, ou nil"
	| p ini asp f |
	p := inicio.
	[[p < fimDaTag and: [(b at: p) <= 32]] whileTrue: [p := p + 1].
	 p < fimDaTag and: [(b at: p) ~= 47]] whileTrue: [
		ini := p.
		[(b at: p) = 61] whileFalse: [p := p + 1].
		asp := b at: p + 1.
		f := ByteArray indexOfByte: asp inBytes: b startingAt: p + 2.
		((p - ini) = nome size and: [(b copyFrom: ini to: p - 1) asString = nome]) ifTrue: [^ImperiumXml texto: b de: p + 2 ate: f - 1].
		p := f + 1].
	^nil! !

!ImperiumLeitorDeAba methodsFor: 'private'!
valorTipo: tipo estilo: estilo de: i ate: j tem: temV rico: rico
	| x |
	tipo = 'inlineStr' ifTrue: [^rico].
	temV ifFalse: [^nil].
	tipo = 's' ifTrue: [^textos at: (self inteiro: i ate: j) + 1].
	(tipo = 'str' or: [tipo = 'e' or: [tipo = 'd']]) ifTrue: [^ImperiumXml texto: b de: i ate: j].
	tipo = 'b' ifTrue: [^i = j and: [(b at: i) = 49]].
	x := self numeroDe: i ate: j.
	x isFloat ifFalse: [^x].
	^(comDatas and: [estilo > 0 and: [planilha ehData: estilo]]) ifTrue: [planilha dataDe: x] ifFalse: [x]! !

!ImperiumLeitorDeAba methodsFor: 'private'!
numeroDe: i ate: j
	"Texto do XML -> Float com arredondamento correto (o mesmo do Python e do Excel); o que não é número volta como texto"
	| p k m casas neg e negE digitos |
	p := i. m := 0. casas := 0. e := 0. digitos := 0.
	neg := (b at: p) = 45.
	(neg or: [(b at: p) = 43]) ifTrue: [p := p + 1].
	[p <= j and: [(k := (b at: p) - 48) >= 0 and: [k <= 9]]] whileTrue: [m := m * 10 + k. digitos := digitos + 1. p := p + 1].
	(p <= j and: [(b at: p) = 46]) ifTrue: [
		p := p + 1.
		[p <= j and: [(k := (b at: p) - 48) >= 0 and: [k <= 9]]] whileTrue: [m := m * 10 + k. digitos := digitos + 1. casas := casas + 1. p := p + 1]].
	digitos = 0 ifTrue: [^ImperiumXml texto: b de: i ate: j].
	(p <= j and: [((b at: p) bitOr: 32) = 101]) ifTrue: [
		p := p + 1.
		p > j ifTrue: [^ImperiumXml texto: b de: i ate: j].
		negE := (b at: p) = 45.
		(negE or: [(b at: p) = 43]) ifTrue: [p := p + 1].
		p > j ifTrue: [^ImperiumXml texto: b de: i ate: j].
		[p <= j and: [(k := (b at: p) - 48) >= 0 and: [k <= 9]]] whileTrue: [e := e * 10 + k. p := p + 1].
		negE ifTrue: [e := e negated]].
	p <= j ifTrue: [^ImperiumXml texto: b de: i ate: j].
	e := e - casas.
	m = 0 ifTrue: [^neg ifTrue: [-0.0] ifFalse: [0.0]].
	k := m <= 9007199254740992
		ifTrue: [
			e = 0
				ifTrue: [m asFloat]
				ifFalse: [
					(e < 0 and: [e >= -22])
						ifTrue: [m asFloat / (Potencias at: 1 - e)]
						ifFalse: [(e > 0 and: [e <= 22]) ifTrue: [m asFloat * (Potencias at: 1 + e)] ifFalse: [self exato: m vezes10a: e]]]]
		ifFalse: [self exato: m vezes10a: e].
	^neg ifTrue: [k negated] ifFalse: [k]! !

!ImperiumLeitorDeAba methodsFor: 'private'!
exato: m vezes10a: e
	e >= 0 ifTrue: [^e > 400 ifTrue: [Float infinity] ifFalse: [(m * (10 raisedTo: e)) asFloat]].
	^e < -800 ifTrue: [0.0] ifFalse: [(Fraction numerator: m denominator: (10 raisedTo: e negated)) asFloat]! !

!ImperiumLeitorDeAba methodsFor: 'private'!
caudaDe: inicio ate: cheio mesclas: m links: l em: aba relacoes: rel
	"mergeCell e hyperlink vêm depois do sheetData"
	| i j ref p a z |
	m ifTrue: [
		i := inicio.
		[(i := self acha: 'mergeCell ' fecha: false desde: i ate: cheio) > 0] whileTrue: [
			p := i + 10 + px.
			j := ByteArray indexOfByte: 62 inBytes: b startingAt: i.
			ref := self atributo: 'ref' de: p ate: j.
			ref ifNotNil: [
				a := ImperiumEndereco de: (ref copyUpTo: $:).
				z := (ref includes: $:) ifTrue: [ImperiumEndereco de: (ref copyFrom: (ref indexOf: $:) + 1 to: ref size)] ifFalse: [a].
				((ImperiumEndereco linha: a key coluna: a value dentroDe: faixa) or: [ImperiumEndereco linha: z key coluna: z value dentroDe: faixa])
					ifTrue: [aba mesclas add: {a key. a value. z key. z value}]].
			i := j]].
	l ifTrue: [
		i := inicio.
		[(i := self acha: 'hyperlink ' fecha: false desde: i ate: cheio) > 0] whileTrue: [ | ats alvo no |
			ats := ImperiumXml atributosDe: b desde: i + 10 + px.
			j := ats second.
			no := ImperiumXml new setNome: 'h' atributos: ats first.
			ref := no em: 'ref'.
			ref ifNotNil: [
				a := ImperiumEndereco de: (ref copyUpTo: $:).
				(ImperiumEndereco linha: a key coluna: a value dentroDe: faixa) ifTrue: [
					alvo := nil.
					(no em: 'r:id') ifNotNil: [:id | alvo := (rel at: id ifAbsent: [{nil}]) first].
					(no em: 'location') ifNotNil: [:t | t isEmpty ifFalse: [alvo := (alvo ifNil: ['']) , '#' , t]].
					(alvo isNil or: [alvo isEmpty]) ifTrue: [alvo := no em: 'display'].
					aba links at: (ImperiumEndereco chave: a key com: a value) put: alvo]].
			i := j]]! !
