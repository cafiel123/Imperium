"Imperium-Cad, módulo geo: georreferência (Helmert 2D) e terreno (TIN de Delaunay, perfil, corte e aterro contra plano).
 Conversão de georref.py e terreno_offline.py (biblioteca Python de referência). Tudo em Smalltalk; ver LEIA-ME.md."!

Object subclass: #ImperiumTinUtil
	instanceVariableNames: ''
	classVariableNames: 'Protegidas'
	poolDictionaries: ''
	category: 'Imperium-Cad'!

Object subclass: #ImperiumGeorref
	instanceVariableNames: 'pares escalaFixa giro escala tx ty cosseno seno residuos'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!

Object subclass: #ImperiumTinDelaunay
	instanceVariableNames: 'xs ys n fantasma vertices vizinhos marca porInicio tamanho ultimo inteirosX inteirosY repetidos exatos'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!

Object subclass: #ImperiumTin
	instanceVariableNames: 'fonte ox oy xs ys zs malha arestaMaxima validos bases ultimo perfil volume linhasIgnoradas milissegundos pontosOriginais'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!

Object subclass: #ImperiumTinPerfil
	instanceVariableNames: 'pontos extensao'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!

Object subclass: #ImperiumTinVolume
	instanceVariableNames: 'plano malha empolamento areaPoligono areaAmostrada areaSemCota corte aterro'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!

ImperiumTinUtil comment: 'Apoio do módulo geo: leitura e escrita de número igual à do Python (arredondamento exato), listas de pontos em texto, guarda do acervo e gravação sem sobrescrever.'!
ImperiumGeorref comment: 'Helmert 2D por mínimos quadrados: p'' = escala * R(giro) * p + t. Escala 1 por padrão; escalaLivre calcula; escala: fixa outra. Só matemática e o texto da chamada (cav-georref ...); quem aplica no DWG é o módulo plota.'!
ImperiumTinDelaunay comment: 'Triangulação de Delaunay incremental (Bowyer-Watson com vértice fantasma no lugar do infinito). Sinais por ponto flutuante com limite de erro; na dúvida, conta exata em inteiros. Triângulo = 3 posições seguidas em vertices, chamado pela base (0, 3, 6...); vizinhos: base do triângulo do outro lado do lado oposto ao vértice.'!
ImperiumTin comment: 'Superfície por triângulos a partir de pontos x y z (CSV ou coleção), com origem local. Responde cota, perfil ao longo de polilinha e corte/aterro contra plano num polígono. O printString traz tudo numa linha.'!
ImperiumTinPerfil comment: 'Perfil do terreno: Array de {estaca. x. y. cota}, cota nil fora da superfície. csv, svg e tabela.'!
ImperiumTinVolume comment: 'Corte e aterro contra um plano, por malha regular de células dentro do polígono (centro da célula).'!


"======================== ImperiumTinUtil ========================"!

!ImperiumTinUtil class methodsFor: 'numeros'!
erro: umTexto
	^ImperiumErro signal: umTexto! !

!ImperiumTinUtil class methodsFor: 'numeros'!
numero: umTexto
	"Float igual ao float() do Python (arredondamento correto), ou nil se o texto não for número. Aceita vírgula ou ponto decimal."
	| t i fim c negativo mantissa casas digitos expo expoNegativo expoDigitos v |
	umTexto isNumber ifTrue: [^umTexto asFloat].
	t := umTexto withBlanksTrimmed.
	fim := t size. i := 1.
	fim = 0 ifTrue: [^nil].
	negativo := (t at: 1) = $-.
	(negativo or: [(t at: 1) = $+]) ifTrue: [i := 2].
	mantissa := 0. casas := nil. digitos := 0.
	[i <= fim and: [c := t at: i. c isDigit or: [casas isNil and: [c = $. or: [c = $,]]]]] whileTrue: [
		c isDigit
			ifTrue: [mantissa := mantissa * 10 + c digitValue. digitos := digitos + 1. casas ifNotNil: [casas := casas + 1]]
			ifFalse: [casas := 0].
		i := i + 1].
	digitos = 0 ifTrue: [^nil].
	expo := 0.
	i <= fim ifTrue: [
		(c = $e or: [c = $E]) ifFalse: [^nil].
		i := i + 1.
		expoNegativo := i <= fim and: [(t at: i) = $-].
		(i <= fim and: [expoNegativo or: [(t at: i) = $+]]) ifTrue: [i := i + 1].
		expoDigitos := 0.
		[i <= fim and: [(t at: i) isDigit]] whileTrue: [expo := expo * 10 + (t at: i) digitValue. expoDigitos := expoDigitos + 1. i := i + 1].
		(expoDigitos = 0 or: [i <= fim or: [expo > 400]]) ifTrue: [^nil].
		expoNegativo ifTrue: [expo := expo negated]].
	casas ifNotNil: [expo := expo - casas].
	v := (mantissa < 9007199254740992 and: [expo abs <= 22])
		ifTrue: [expo < 0
			ifTrue: [mantissa asFloat / (10 raisedToInteger: expo negated) asFloat]
			ifFalse: [mantissa asFloat * (10 raisedToInteger: expo) asFloat]]
		ifFalse: [(expo < 0
			ifTrue: [mantissa / (10 raisedToInteger: expo negated)]
			ifFalse: [mantissa * (10 raisedToInteger: expo)]) asFloat].
	^negativo ifTrue: [v negated] ifFalse: [v]! !

!ImperiumTinUtil class methodsFor: 'numeros'!
arredonda: umNumero casas: casas
	"inteiro = valor exato * 10^casas, arredondado para o mais próximo (empate para o par), como o Python"
	| f q r |
	f := (umNumero isFloat ifTrue: [umNumero asTrueFraction] ifFalse: [umNumero]) abs * (10 raisedToInteger: casas).
	q := f truncated.
	r := f - q * 2.
	(r > 1 or: [r = 1 and: [q odd]]) ifTrue: [q := q + 1].
	^umNumero < 0 ifTrue: [q negated] ifFalse: [q]! !

!ImperiumTinUtil class methodsFor: 'numeros'!
fixo: umNumero casas: casas
	"texto com ponto decimal, igual ao '%.nf' do Python (inclusive -0.000)"
	| q t negativo |
	umNumero ifNil: [^''].
	(umNumero isFloat and: [umNumero isNaN or: [umNumero isInfinite]]) ifTrue: [^umNumero printString].
	q := (self arredonda: umNumero casas: casas) abs.
	negativo := umNumero isFloat ifTrue: [umNumero signBit = 1] ifFalse: [umNumero < 0].
	t := q printString.
	[t size <= casas] whileTrue: [t := '0' , t].
	casas > 0 ifTrue: [t := (t copyFrom: 1 to: t size - casas) , '.' , (t copyFrom: t size - casas + 1 to: t size)].
	^negativo ifTrue: ['-' , t] ifFalse: [t]! !

!ImperiumTinUtil class methodsFor: 'numeros'!
csv: umNumero casas: casas
	"decimal com vírgula, sem milhar"
	^(self fixo: umNumero casas: casas) copyReplaceAll: '.' with: ','! !

!ImperiumTinUtil class methodsFor: 'numeros'!
br: umNumero casas: casas
	"número para ler: milhar com ponto, decimal com vírgula"
	| t p inteiro resto saida |
	umNumero ifNil: [^'sem cota'].
	t := self csv: umNumero casas: casas.
	p := t indexOf: $,.
	inteiro := p = 0 ifTrue: [t] ifFalse: [t copyFrom: 1 to: p - 1].
	resto := p = 0 ifTrue: [''] ifFalse: [t copyFrom: p to: t size].
	(inteiro first = $-) ifTrue: [^'-' , (self br: umNumero negated casas: casas)].
	saida := ''.
	[inteiro size > 3] whileTrue: [
		saida := '.' , (inteiro copyFrom: inteiro size - 2 to: inteiro size) , saida.
		inteiro := inteiro copyFrom: 1 to: inteiro size - 3].
	^inteiro , saida , resto! !

!ImperiumTinUtil class methodsFor: 'pontos'!
par: p
	"{x. y} em Float, de um Point ou de uma coleção"
	^(p isKindOf: Point)
		ifTrue: [{p x asFloat. p y asFloat}]
		ifFalse: [{(p at: 1) asFloat. (p at: 2) asFloat}]! !

!ImperiumTinUtil class methodsFor: 'pontos'!
pontosDe: algo
	"Array de {x. y}: aceita 'x,y;x,y' (ponto decimal, como no Python) ou coleção de Point / {x. y}"
	algo isString ifFalse: [^algo asArray collect: [:p | self par: p]].
	^((algo findTokens: ';') reject: [:p | p withBlanksTrimmed isEmpty]) asArray collect: [:p | self coordenadas: p]! !

!ImperiumTinUtil class methodsFor: 'pontos'!
coordenadas: umTexto
	| partes x y |
	partes := umTexto findTokens: ','.
	partes size < 2 ifTrue: [self erro: 'ponto sem x,y: ' , umTexto].
	x := self numero: (partes at: 1). y := self numero: (partes at: 2).
	(x isNil or: [y isNil]) ifTrue: [self erro: 'ponto com número inválido: ' , umTexto].
	^{x. y}! !

!ImperiumTinUtil class methodsFor: 'gravacao'!
caminhoReal: umCaminho
	"caminho completo em minúsculas, sem . e .., terminado em \"
	| t partes |
	t := umCaminho asString copyReplaceAll: '/' with: '\'.
	(t beginsWith: '\\?\') ifTrue: [t := t copyFrom: 5 to: t size].
	(t size >= 3 and: [(t at: 1) isLetter and: [(t at: 2) = $: and: [(t at: 3) = $\]]])
		ifFalse: [self erro: 'caminho tem de ser completo (letra:\...): ' , umCaminho].
	partes := OrderedCollection new.
	(t findTokens: '\') do: [:p | | q |
		q := p.
		[q size > 1 and: [q ~= '..' and: [q last = $. or: [q last = $ ]]]] whileTrue: [q := q copyFrom: 1 to: q size - 1].
		q = '..'
			ifTrue: [partes size > 1 ifTrue: [partes removeLast]]
			ifFalse: [q = '.' ifFalse: [partes add: q asLowercase]]].
	t := ''.
	partes do: [:p | t := t , p , '\'].
	^t! !

!ImperiumTinUtil class methodsFor: 'gravacao'!
protegidas
	"Pastas onde nada se grava sem permissão expressa: a lista fixada por protegidas: ou, sem ela, a variável de ambiente IMPERIUM_PROTEGIDOS (caminhos separados por ;). Vazia = nenhuma."
	| w v |
	Protegidas ifNotNil: [^Protegidas].
	w := Smalltalk at: #ImperiumWin32 ifAbsent: [^#()].
	v := w variavel: 'IMPERIUM_PROTEGIDOS'.
	v isNil ifTrue: [^#()].
	^((v findTokens: ';') collect: [:p | p withBlanksTrimmed copyReplaceAll: '/' with: '\']) asArray reject: [:p | p isEmpty]! !

!ImperiumTinUtil class methodsFor: 'gravacao'!
protegidas: umaLista
	"Fixa a lista de pastas protegidas no lugar da variável IMPERIUM_PROTEGIDOS (nil = volta à variável). Serve aos testes."
	Protegidas := umaLista! !

!ImperiumTinUtil class methodsFor: 'gravacao'!
protegido: umCaminho
	"true se está numa pasta protegida. Nome curto (~1) numa unidade que tem pasta protegida também é recusado, porque pode apontar para ela."
	| r ps |
	r := self caminhoReal: umCaminho.
	ps := self protegidas collect: [:p | self caminhoReal: p].
	(ps anySatisfy: [:p | r beginsWith: p]) ifTrue: [^true].
	^(r includesSubString: '~') and: [ps anySatisfy: [:p | (p copyFrom: 1 to: 3) = (r copyFrom: 1 to: 3)]]! !

!ImperiumTinUtil class methodsFor: 'gravacao'!
checaSaidas: caminhos permitirAcervo: permitir
	"confere tudo antes de gravar qualquer arquivo"
	caminhos do: [:c |
		(permitir ~~ true and: [self protegido: c]) ifTrue: [
			self erro: 'RECUSADO: ' , c , ' está numa pasta protegida; grave na pasta de trabalho'].
		(ImperiumArquivo em: c) existe ifTrue: [self erro: 'já existe, nada gravado: ' , c]]! !

!ImperiumTinUtil class methodsFor: 'gravacao'!
grava: umTexto em: umCaminho bom: comBom
	"arquivo novo em UTF-8 (com BOM para o Excel, se pedido); quem chama já conferiu a saída"
	| bytes e |
	bytes := ImperiumTexto bytesDe: umTexto.
	comBom ifTrue: [bytes := #[239 187 191] , bytes].
	e := umCaminho asFileEntry.
	e parent assureExistence.
	e binaryContents: bytes.
	umCaminho asFileEntry fileSize = bytes size ifFalse: [self erro: 'gravação incompleta: ' , umCaminho].
	^umCaminho! !

!ImperiumTinUtil class methodsFor: 'gravacao'!
csvCabecalho: colunas linhas: linhas casas: casas
	"texto CSV pt-BR: ; e vírgula decimal, fim de linha CRLF"
	| crlf |
	crlf := String with: Character cr with: Character lf.
	^String streamContents: [:s |
		colunas do: [:c | s nextPutAll: c] separatedBy: [s nextPut: $;].
		s nextPutAll: crlf.
		linhas do: [:l |
			l do: [:v | s nextPutAll: (self csv: v casas: casas)] separatedBy: [s nextPut: $;].
			s nextPutAll: crlf]]! !


"======================== ImperiumGeorref ========================"!

!ImperiumGeorref class methodsFor: 'criacao'!
pares: umaColecao
	"pares desenho -> destino: Associations (0@0 -> (10@5)) ou {{x. y}. {e. n}}. Escala 1."
	^self new setPares: (umaColecao asArray collect: [:p |
		(p isKindOf: Association)
			ifTrue: [{ImperiumTinUtil par: p key. ImperiumTinUtil par: p value}]
			ifFalse: [{ImperiumTinUtil par: (p at: 1). ImperiumTinUtil par: (p at: 2)}]])! !

!ImperiumGeorref class methodsFor: 'criacao'!
texto: umTexto
	"'x,y=E,N; x,y=E,N' (os mesmos pares do --par do Python, separados por ;)"
	^self new setPares: (((umTexto findTokens: ';') reject: [:p | p withBlanksTrimmed isEmpty]) asArray collect: [:p | | lados |
		lados := p findTokens: '='.
		lados size = 2 ifFalse: [ImperiumTinUtil erro: 'par tem de ser x,y=E,N: ' , p].
		{ImperiumTinUtil coordenadas: (lados at: 1). ImperiumTinUtil coordenadas: (lados at: 2)}])! !

!ImperiumGeorref methodsFor: 'initialization'!
setPares: umArray
	umArray size < 2 ifTrue: [ImperiumTinUtil erro: 'são precisos 2 pares no mínimo'].
	pares := umArray.
	escalaFixa := 1.0! !

!ImperiumGeorref methodsFor: 'opcoes'!
escala: umNumero
	"escala fixa (0.01 = desenho em cm para metro)"
	umNumero > 0 ifFalse: [ImperiumTinUtil erro: 'a escala tem de ser maior que zero'].
	escalaFixa := umNumero asFloat. giro := nil! !

!ImperiumGeorref methodsFor: 'opcoes'!
escalaLivre
	escalaFixa := nil. giro := nil! !

!ImperiumGeorref methodsFor: 'private'!
hipotenusa: a com: b
	^(a * a + (b * b)) sqrt! !

!ImperiumGeorref methodsFor: 'private'!
calcula
	| n cx cy ex ey a b q radianos |
	giro ifNotNil: [^self].
	n := pares size.
	cx := cy := ex := ey := 0.0.
	pares do: [:p |
		cx := cx + (p first at: 1). cy := cy + (p first at: 2).
		ex := ex + (p last at: 1). ey := ey + (p last at: 2)].
	cx := cx / n. cy := cy / n. ex := ex / n. ey := ey / n.
	a := b := q := 0.0.
	pares do: [:p | | x y u v |
		x := (p first at: 1) - cx. y := (p first at: 2) - cy.
		u := (p last at: 1) - ex. v := (p last at: 2) - ey.
		a := a + (x * u + (y * v)).
		b := b + (x * v - (y * u)).
		q := q + (x * x + (y * y))].
	(q = 0.0 or: [a = 0.0 and: [b = 0.0]]) ifTrue: [ImperiumTinUtil erro: 'pontos coincidentes: não há giro a calcular'].
	radianos := b arcTan: a.
	escala := escalaFixa ifNil: [(self hipotenusa: a com: b) / q].
	cosseno := escala * radianos cos. seno := escala * radianos sin.
	tx := ex - (cosseno * cx - (seno * cy)).
	ty := ey - (seno * cx + (cosseno * cy)).
	giro := radianos * (180.0 / Float pi).
	residuos := pares collect: [:p | | t |
		t := self aplicaX: (p first at: 1) y: (p first at: 2).
		self hipotenusa: (t at: 1) - (p last at: 1) com: (t at: 2) - (p last at: 2)]! !

!ImperiumGeorref methodsFor: 'private'!
aplicaX: x y: y
	^{cosseno * x - (seno * y) + tx. seno * x + (cosseno * y) + ty}! !

!ImperiumGeorref methodsFor: 'acesso'!
giro
	"em graus"
	self calcula. ^giro! !

!ImperiumGeorref methodsFor: 'acesso'!
escala
	self calcula. ^escala! !

!ImperiumGeorref methodsFor: 'acesso'!
tx
	self calcula. ^tx! !

!ImperiumGeorref methodsFor: 'acesso'!
ty
	self calcula. ^ty! !

!ImperiumGeorref methodsFor: 'acesso'!
residuos
	"em metros (unidade do destino), na ordem dos pares"
	self calcula. ^residuos! !

!ImperiumGeorref methodsFor: 'acesso'!
residuoMaximo
	^self residuos inject: 0.0 into: [:m :r | m max: r]! !

!ImperiumGeorref methodsFor: 'acesso'!
aceitavel
	"false com 3 ou mais pares e resíduo acima de 5 cm: conferir os pares antes de aplicar"
	^(pares size >= 3 and: [self residuoMaximo > 0.05]) not! !

!ImperiumGeorref methodsFor: 'uso'!
aplica: umPonto
	"Point -> Point; {x. y} -> {x. y}"
	| p r |
	self calcula.
	p := ImperiumTinUtil par: umPonto.
	r := self aplicaX: (p at: 1) y: (p at: 2).
	^(umPonto isKindOf: Point) ifTrue: [(r at: 1) @ (r at: 2)] ifFalse: [r]! !

!ImperiumGeorref methodsFor: 'uso'!
aplicaTodos: pontos
	^(pontos isString ifTrue: [ImperiumTinUtil pontosDe: pontos] ifFalse: [pontos]) collect: [:p | self aplica: p]! !

!ImperiumGeorref methodsFor: 'texto'!
lisp
	"a chamada da cav_base.lsp, igual à do georref.py"
	self calcula.
	^'(cav-georref ' , (ImperiumTinUtil fixo: giro casas: 10) , ' ' , (ImperiumTinUtil fixo: escala casas: 12) , ' ' ,
		(ImperiumTinUtil fixo: tx casas: 6) , ' ' , (ImperiumTinUtil fixo: ty casas: 6) , ')'! !

!ImperiumGeorref methodsFor: 'texto'!
relatorio
	"o mesmo texto que o georref.py imprime"
	| f |
	self calcula.
	f := [:v :c | ImperiumTinUtil fixo: v casas: c].
	^String streamContents: [:s |
		s nextPutAll: 'giro '; nextPutAll: (f value: giro value: 6); nextPutAll: '°  escala '; nextPutAll: (f value: escala value: 8);
			nextPutAll: '  translação ('; nextPutAll: (f value: tx value: 4); nextPutAll: ', '; nextPutAll: (f value: ty value: 4); nextPutAll: ')'; lf.
		pares with: residuos do: [:p :r |
			s nextPutAll: '  ('; nextPutAll: (f value: (p first at: 1) value: 3); nextPutAll: ', '; nextPutAll: (f value: (p first at: 2) value: 3);
				nextPutAll: ') -> ('; nextPutAll: (f value: (p last at: 1) value: 3); nextPutAll: ', '; nextPutAll: (f value: (p last at: 2) value: 3);
				nextPutAll: ')  resíduo '; nextPutAll: (f value: r * 100 value: 1); nextPutAll: ' cm'; lf].
		self aceitavel ifFalse: [s nextPutAll: 'ATENÇÃO: resíduo > 5 cm. Conferir os pares antes de aplicar.'; lf].
		s nextPutAll: 'LISP: '; nextPutAll: self lisp]! !

!ImperiumGeorref methodsFor: 'texto'!
tabela
	self calcula.
	^ImperiumTabela colunas: #('x' 'y' 'E' 'N' 'residuo_m') linhas: (pares with: residuos collect: [:p :r | p first , p last , {r}])! !

!ImperiumGeorref methodsFor: 'texto'!
gravaLisp: umCaminho
	"grava a chamada num .lsp novo (nunca por cima, nunca no acervo)"
	ImperiumTinUtil checaSaidas: {umCaminho} permitirAcervo: false.
	^ImperiumTinUtil grava: self lisp , (String with: Character cr with: Character lf) em: umCaminho bom: false! !

!ImperiumGeorref methodsFor: 'printing'!
printOn: aStream
	[self calcula] on: Error do: [:x | ^aStream nextPutAll: 'ImperiumGeorref (' , x messageText , ')'].
	aStream nextPutAll: 'ImperiumGeorref giro '; nextPutAll: (ImperiumTinUtil br: giro casas: 6);
		nextPutAll: '°, escala '; nextPutAll: (ImperiumTinUtil br: escala casas: 8);
		nextPutAll: ', translação ('; nextPutAll: (ImperiumTinUtil br: tx casas: 4); nextPutAll: '; '; nextPutAll: (ImperiumTinUtil br: ty casas: 4);
		nextPutAll: '), '; print: pares size; nextPutAll: ' pares, resíduo máximo '; nextPutAll: (ImperiumTinUtil br: self residuoMaximo * 100 casas: 1); nextPutAll: ' cm'.
	self aceitavel ifFalse: [aStream nextPutAll: ' [ATENÇÃO: acima de 5 cm, conferir os pares]']! !


"======================== ImperiumTinDelaunay ========================"!

!ImperiumTinDelaunay class methodsFor: 'criacao'!
xs: umArrayX ys: umArrayY
	^self new setXs: umArrayX ys: umArrayY; triangula! !

!ImperiumTinDelaunay methodsFor: 'initialization'!
setXs: ax ys: ay
	| vagas |
	xs := ax. ys := ay. n := ax size.
	fantasma := n + 1.
	vagas := 6 * n + 30.
	vertices := Array new: vagas withAll: 0.
	vizinhos := Array new: vagas withAll: 0.
	marca := Array new: vagas withAll: 0.
	porInicio := Array new: n + 1 withAll: 0.
	tamanho := 0. ultimo := 0. exatos := 0.
	repetidos := OrderedCollection new! !

!ImperiumTinDelaunay methodsFor: 'ordem'!
ordemDeHilbert
	"índices na ordem da curva de Hilbert (grade 65536 x 65536): cada ponto novo cai perto do anterior"
	| x0 y0 x1 y1 lado chaves |
	x0 := x1 := xs at: 1. y0 := y1 := ys at: 1.
	2 to: n do: [:i | | x y |
		x := xs at: i. y := ys at: i.
		x < x0 ifTrue: [x0 := x]. x > x1 ifTrue: [x1 := x].
		y < y0 ifTrue: [y0 := y]. y > y1 ifTrue: [y1 := y]].
	lado := (x1 - x0) max: y1 - y0.
	lado > 0 ifFalse: [^(1 to: n) asArray].
	chaves := Array new: n.
	1 to: n do: [:i | | hx hy d s rx ry t |
		hx := ((xs at: i) - x0 / lado * 65535.0) truncated.
		hy := ((ys at: i) - y0 / lado * 65535.0) truncated.
		d := 0. s := 32768.
		[s > 0] whileTrue: [
			rx := (hx bitAnd: s) > 0 ifTrue: [1] ifFalse: [0].
			ry := (hy bitAnd: s) > 0 ifTrue: [1] ifFalse: [0].
			d := d + (s * s * ((3 * rx) bitXor: ry)).
			ry = 0 ifTrue: [
				rx = 1 ifTrue: [hx := 65535 - hx. hy := 65535 - hy].
				t := hx. hx := hy. hy := t].
			s := s // 2].
		chaves at: i put: d * 16777216 + i].
	chaves sort: [:a :b | a < b].
	^chaves collect: [:k | k bitAnd: 16777215]! !

!ImperiumTinDelaunay methodsFor: 'predicados'!
inteiros
	"coordenadas como inteiros exatos (todas vezes a mesma potência de 2), feitas só quando a primeira conta exata aparece"
	| potencia passa |
	potencia := 0.
	passa := [:v | v = 0.0 ifFalse: [potencia := potencia max: 52 - v exponent]].
	xs do: passa. ys do: passa.
	potencia := 1 bitShift: potencia.
	inteirosX := xs collect: [:v | v asTrueFraction * potencia].
	inteirosY := ys collect: [:v | v asTrueFraction * potencia]! !

!ImperiumTinDelaunay methodsFor: 'predicados'!
orienta: a com: b ponto: p
	"> 0 se p está à esquerda de a -> b; o sinal é exato"
	| cx cy e d det soma ax ay |
	cx := xs at: p. cy := ys at: p.
	e := ((xs at: a) - cx) * ((ys at: b) - cy).
	d := ((ys at: a) - cy) * ((xs at: b) - cx).
	det := e - d.
	soma := e abs + d abs.
	det abs > (3.3306690738754716e-16 * soma) ifTrue: [^det].
	exatos := exatos + 1.
	inteirosX ifNil: [self inteiros].
	cx := inteirosX at: p. cy := inteirosY at: p.
	ax := inteirosX at: a. ay := inteirosY at: a.
	^((ax - cx) * ((inteirosY at: b) - cy) - ((ay - cy) * ((inteirosX at: b) - cx))) sign! !

!ImperiumTinDelaunay methodsFor: 'predicados'!
circulo: a com: b com: c ponto: p
	"> 0 se p está dentro do círculo por a, b, c (anti-horário); o sinal é exato"
	| px py adx ady bdx bdy cdx cdy bc cb ca ac ab ba al bl cl det limite |
	px := xs at: p. py := ys at: p.
	adx := (xs at: a) - px. ady := (ys at: a) - py.
	bdx := (xs at: b) - px. bdy := (ys at: b) - py.
	cdx := (xs at: c) - px. cdy := (ys at: c) - py.
	bc := bdx * cdy. cb := cdx * bdy. al := adx * adx + (ady * ady).
	ca := cdx * ady. ac := adx * cdy. bl := bdx * bdx + (bdy * bdy).
	ab := adx * bdy. ba := bdx * ady. cl := cdx * cdx + (cdy * cdy).
	det := (bc - cb) * al + ((ca - ac) * bl) + ((ab - ba) * cl).
	limite := (bc abs + cb abs) * al + ((ca abs + ac abs) * bl) + ((ab abs + ba abs) * cl).
	det abs > (1.1102230246251577e-15 * limite) ifTrue: [^det].
	exatos := exatos + 1.
	inteirosX ifNil: [self inteiros].
	px := inteirosX at: p. py := inteirosY at: p.
	adx := (inteirosX at: a) - px. ady := (inteirosY at: a) - py.
	bdx := (inteirosX at: b) - px. bdy := (inteirosY at: b) - py.
	cdx := (inteirosX at: c) - px. cdy := (inteirosY at: c) - py.
	^((bdx * cdy - (cdx * bdy)) * (adx * adx + (ady * ady))
		+ ((cdx * ady - (adx * cdy)) * (bdx * bdx + (bdy * bdy)))
		+ ((adx * bdy - (bdx * ady)) * (cdx * cdx + (cdy * cdy)))) sign! !

!ImperiumTinDelaunay methodsFor: 'predicados'!
conflita: base ponto: p
	"o ponto p derruba este triângulo? No fantasma: p do lado de fora do contorno, ou em cima do lado"
	| a b c u v o |
	a := vertices at: base + 1. b := vertices at: base + 2. c := vertices at: base + 3.
	c = fantasma ifTrue: [u := a. v := b] ifFalse: [
		a = fantasma ifTrue: [u := b. v := c] ifFalse: [
			b = fantasma ifTrue: [u := c. v := a]]].
	u ifNil: [^(self circulo: a com: b com: c ponto: p) > 0].
	o := self orienta: u com: v ponto: p.
	o = 0 ifFalse: [^o > 0].
	^self ponto: p entre: u e: v! !

!ImperiumTinDelaunay methodsFor: 'predicados'!
ponto: p entre: u e: v
	"p na reta u-v: está no segmento aberto?"
	| x a b |
	x := xs at: p. a := xs at: u. b := xs at: v.
	a = b ifTrue: [x := ys at: p. a := ys at: u. b := ys at: v].
	^(a < x and: [x < b]) or: [b < x and: [x < a]]! !

!ImperiumTinDelaunay methodsFor: 'triangulacao'!
triangula
	| ordem a b c resto o |
	n < 3 ifTrue: [ImperiumTinUtil erro: 'só ' , n printString , ' pontos: são precisos 3'].
	n > 16777215 ifTrue: [ImperiumTinUtil erro: 'pontos demais'].
	ordem := self ordemDeHilbert.
	resto := OrderedCollection new.
	a := ordem at: 1.
	2 to: n do: [:i | | p |
		p := ordem at: i.
		c
			ifNotNil: [resto add: p]
			ifNil: [
				b
					ifNil: [((xs at: p) = (xs at: a) and: [(ys at: p) = (ys at: a)]) ifTrue: [resto add: p] ifFalse: [b := p]]
					ifNotNil: [
						o := self orienta: a com: b ponto: p.
						o = 0 ifTrue: [resto add: p] ifFalse: [c := p]]]].
	c ifNil: [ImperiumTinUtil erro: 'pontos todos na mesma reta: não há superfície'].
	o < 0 ifTrue: [o := a. a := b. b := o].
	self triangulo: 0 com: a com: b com: c vizinho: 6 vizinho: 9 vizinho: 3.
	self triangulo: 3 com: b com: a com: fantasma vizinho: 9 vizinho: 6 vizinho: 0.
	self triangulo: 6 com: c com: b com: fantasma vizinho: 3 vizinho: 9 vizinho: 0.
	self triangulo: 9 com: a com: c com: fantasma vizinho: 6 vizinho: 3 vizinho: 0.
	tamanho := 12.
	resto do: [:p | self insere: p]! !

!ImperiumTinDelaunay methodsFor: 'triangulacao'!
triangulo: base com: a com: b com: c vizinho: na vizinho: nb vizinho: nc
	vertices at: base + 1 put: a; at: base + 2 put: b; at: base + 3 put: c.
	vizinhos at: base + 1 put: na; at: base + 2 put: nb; at: base + 3 put: nc! !

!ImperiumTinDelaunay methodsFor: 'triangulacao'!
localiza: p
	"base do triângulo que contém p, ou do fantasma cujo lado p enxerga de fora"
	| base a b c |
	base := ultimo.
	c := (1 to: 3) detect: [:k | (vertices at: base + k) = fantasma] ifNone: [nil].
	c ifNotNil: [base := vizinhos at: base + c].
	[true] whileTrue: [
		a := vertices at: base + 1. b := vertices at: base + 2. c := vertices at: base + 3.
		a = fantasma | (b = fantasma) | (c = fantasma) ifTrue: [^base].
		(self orienta: a com: b ponto: p) < 0
			ifTrue: [base := vizinhos at: base + 3]
			ifFalse: [(self orienta: b com: c ponto: p) < 0
				ifTrue: [base := vizinhos at: base + 1]
				ifFalse: [(self orienta: c com: a ponto: p) < 0
					ifTrue: [base := vizinhos at: base + 2]
					ifFalse: [^base]]]]! !

!ImperiumTinDelaunay methodsFor: 'triangulacao'!
insere: p
	| inicio cavidade borda i base x y novas |
	inicio := self localiza: p.
	x := xs at: p. y := ys at: p.
	1 to: 3 do: [:k | | v |
		v := vertices at: inicio + k.
		(v ~= fantasma and: [(xs at: v) = x and: [(ys at: v) = y]]) ifTrue: [repetidos add: p. ^self]].
	"cavidade: todos os triângulos derrubados por p; borda: a, b, vizinho de fora"
	cavidade := OrderedCollection with: inicio.
	marca at: inicio + 1 put: p.
	borda := OrderedCollection new.
	i := 1.
	[i <= cavidade size] whileTrue: [
		base := cavidade at: i.
		1 to: 3 do: [:k | | viz |
			viz := vizinhos at: base + k.
			(marca at: viz + 1) = p ifFalse: [
				(self conflita: viz ponto: p)
					ifTrue: [marca at: viz + 1 put: p. cavidade add: viz]
					ifFalse: [borda
						add: (vertices at: base + (k \\ 3) + 1);
						add: (vertices at: base + (k + 1 \\ 3) + 1);
						add: viz]]].
		i := i + 1].
	novas := borda size // 3.
	1 to: novas do: [:j | | a b viz k |
		a := borda at: 3 * j - 2. b := borda at: 3 * j - 1. viz := borda at: 3 * j.
		base := j <= cavidade size ifTrue: [cavidade at: j] ifFalse: [tamanho := tamanho + 3. tamanho - 3].
		"o vizinho de fora aponta para o novo: é o lado oposto ao vértice que não é a nem b"
		k := (vertices at: viz + 1) = b ifTrue: [3] ifFalse: [(vertices at: viz + 2) = b ifTrue: [1] ifFalse: [2]].
		borda at: 3 * j put: base.
		self triangulo: base com: a com: b com: p vizinho: 0 vizinho: 0 vizinho: viz.
		vizinhos at: viz + k put: base.
		marca at: base + 1 put: 0.
		porInicio at: a put: base].
	1 to: novas do: [:j | | seguinte |
		base := borda at: 3 * j.
		seguinte := porInicio at: (borda at: 3 * j - 1).
		vizinhos at: base + 1 put: seguinte.
		vizinhos at: seguinte + 2 put: base].
	ultimo := base! !

!ImperiumTinDelaunay methodsFor: 'acesso'!
bases
	"bases dos triângulos de verdade (sem os fantasmas)"
	| r |
	r := OrderedCollection new.
	0 to: tamanho - 3 by: 3 do: [:base | (self ehFantasma: base) ifFalse: [r add: base]].
	^r asArray! !

!ImperiumTinDelaunay methodsFor: 'acesso'!
ehFantasma: base
	^(vertices at: base + 1) = fantasma or: [(vertices at: base + 2) = fantasma or: [(vertices at: base + 3) = fantasma]]! !

!ImperiumTinDelaunay methodsFor: 'acesso'!
vertices
	^vertices! !

!ImperiumTinDelaunay methodsFor: 'acesso'!
vizinhos
	^vizinhos! !

!ImperiumTinDelaunay methodsFor: 'acesso'!
fantasma
	^fantasma! !

!ImperiumTinDelaunay methodsFor: 'acesso'!
tamanho
	^tamanho! !

!ImperiumTinDelaunay methodsFor: 'acesso'!
repetidos
	"índices dos pontos na mesma posição de outro (ficam fora; vale o primeiro inserido)"
	^repetidos! !

!ImperiumTinDelaunay methodsFor: 'acesso'!
exatos
	"quantas contas precisaram de inteiros exatos"
	^exatos! !

!ImperiumTinDelaunay methodsFor: 'conferencia'!
problemas
	"confere a estrutura e a condição de Delaunay em cada lado (sinal exato); 0 = correta"
	| p |
	p := 0.
	self bases do: [:base |
		(self orienta: (vertices at: base + 1) com: (vertices at: base + 2) ponto: (vertices at: base + 3)) > 0 ifFalse: [p := p + 1].
		1 to: 3 do: [:k | | viz j |
			viz := vizinhos at: base + k.
			j := (1 to: 3) detect: [:m | (vizinhos at: viz + m) = base] ifNone: [nil].
			j ifNil: [p := p + 1] ifNotNil: [
				((self ehFantasma: viz) not and: [(self circulo: (vertices at: base + 1) com: (vertices at: base + 2) com: (vertices at: base + 3)
					ponto: (vertices at: viz + j)) > 0]) ifTrue: [p := p + 1]]]].
	^p! !

!ImperiumTinDelaunay methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'ImperiumTinDelaunay '; print: n; nextPutAll: ' pontos, '; print: self bases size; nextPutAll: ' triângulos'! !


"======================== ImperiumTin ========================"!

!ImperiumTin class methodsFor: 'criacao'!
deCsv: umCaminho
	"x;y;z por linha (; tab ou espaço; decimal , ou .). Linha que não tem 3 números (cabeçalho) é ignorada e contada."
	| pontos ignoradas arquivo separadores |
	arquivo := ImperiumArquivo em: umCaminho.
	arquivo existe ifFalse: [ImperiumTinUtil erro: 'arquivo não existe: ' , umCaminho].
	separadores := String with: $; with: Character tab with: $ .
	pontos := OrderedCollection new. ignoradas := 0.
	arquivo linhas do: [:l | | c x y z |
		c := l withBlanksTrimmed findTokens: separadores.
		c size >= 3 ifTrue: [
			x := ImperiumTinUtil numero: (c at: 1). y := ImperiumTinUtil numero: (c at: 2). z := ImperiumTinUtil numero: (c at: 3)].
		(x isNil or: [y isNil or: [z isNil]])
			ifTrue: [c isEmpty ifFalse: [ignoradas := ignoradas + 1]]
			ifFalse: [pontos add: {x. y. z}]].
	^self new setPontos: pontos asArray fonte: umCaminho ignoradas: ignoradas! !

!ImperiumTin class methodsFor: 'criacao'!
pontos: umaColecao
	"coleção de {x. y. z}"
	^self new setPontos: (umaColecao asArray collect: [:p | {(p at: 1) asFloat. (p at: 2) asFloat. (p at: 3) asFloat}]) fonte: 'coleção' ignoradas: 0! !

!ImperiumTin class methodsFor: 'criacao'!
limpa: umaColecao ignoraZ0: ignora
	"a limpeza que o Python faz nos pontos tirados do DWG: descarta Z = 0 (se pedido) e o repetido na mesma posição (3 casas; fica o 1º)"
	| vistos r |
	vistos := Set new. r := OrderedCollection new.
	umaColecao do: [:p |
		(ignora and: [(p at: 3) abs <= 1.0e-9]) ifFalse: [ | k |
			k := {ImperiumTinUtil arredonda: (p at: 1) casas: 3. ImperiumTinUtil arredonda: (p at: 2) casas: 3}.
			(vistos includes: k) ifFalse: [vistos add: k. r add: p]]].
	^r asArray! !

!ImperiumTin methodsFor: 'initialization'!
setPontos: pontos fonte: umTexto ignoradas: quantas
	| n inicio |
	n := pontos size.
	n < 3 ifTrue: [ImperiumTinUtil erro: 'só ' , n printString , ' pontos: confira o arquivo (x;y;z por linha)'].
	inicio := Time localMillisecondClock.
	fonte := umTexto. linhasIgnoradas := quantas.
	ox := oy := 0.0.
	pontos do: [:p | ox := ox + (p at: 1). oy := oy + (p at: 2)].
	ox := ox / n. oy := oy / n.
	xs := pontos collect: [:p | (p at: 1) - ox].
	ys := pontos collect: [:p | (p at: 2) - oy].
	zs := pontos collect: [:p | p at: 3].
	(xs , ys , zs) do: [:v | (v isNaN or: [v isInfinite]) ifTrue: [ImperiumTinUtil erro: 'ponto com coordenada inválida']].
	pontosOriginais := pontos.
	malha := ImperiumTinDelaunay xs: xs ys: ys.
	bases := malha bases. ultimo := bases first.
	milissegundos := Time localMillisecondClock - inicio! !

!ImperiumTin methodsFor: 'opcoes'!
arestaMax: metros
	"triângulo com lado maior que isso fica fora (borda do levantamento); nil = sem limite. Vale para o que for calculado depois."
	| v |
	arestaMaxima := metros. perfil := nil. volume := nil. validos := nil.
	bases := malha bases.
	metros ifNil: [^self].
	validos := Array new: malha tamanho withAll: false.
	v := malha vertices.
	bases := bases select: [:b |
		validos at: b + 1 put: ((1 to: 3) allSatisfy: [:k | | i j dx dy |
			i := v at: b + k. j := v at: b + (k \\ 3) + 1.
			dx := (xs at: i) - (xs at: j). dy := (ys at: i) - (ys at: j).
			(dx * dx + (dy * dy)) sqrt <= metros])]! !

!ImperiumTin methodsFor: 'private'!
baseX: x y: y
	"base do triângulo com o ponto local (x, y), ou nil fora da superfície. Só atravessa um lado quando o sinal é certo
	 (acima do erro da conta), então a caminhada termina; na borda vale a mesma tolerância do scipy."
	| base vert viz a b c g ax ay bx by cx cy l r passou |
	vert := malha vertices. viz := malha vizinhos. g := malha fantasma.
	base := ultimo.
	[a := vert at: base + 1. b := vert at: base + 2. c := vert at: base + 3.
	a = g or: [b = g or: [c = g]]] whileFalse: [
		ax := (xs at: a) - x. ay := (ys at: a) - y.
		bx := (xs at: b) - x. by := (ys at: b) - y.
		cx := (xs at: c) - x. cy := (ys at: c) - y.
		passou := base.
		l := ax * by. r := ay * bx.
		l - r < (-3.3306690738754716e-16 * (l abs + r abs)) ifTrue: [base := viz at: base + 3] ifFalse: [
			l := bx * cy. r := by * cx.
			l - r < (-3.3306690738754716e-16 * (l abs + r abs)) ifTrue: [base := viz at: base + 1] ifFalse: [
				l := cx * ay. r := cy * ax.
				l - r < (-3.3306690738754716e-16 * (l abs + r abs)) ifTrue: [base := viz at: base + 2] ifFalse: [
					ultimo := base.
					^(validos isNil or: [validos at: base + 1]) ifTrue: [base] ifFalse: [nil]]]]].
	ultimo := passou.
	((self pesosDe: passou x: x y: y) allSatisfy: [:p | p >= -2.220446049250313e-14]) ifFalse: [^nil].
	^(validos isNil or: [validos at: passou + 1]) ifTrue: [passou] ifFalse: [nil]! !

!ImperiumTin methodsFor: 'private'!
pesosDe: base x: x y: y
	"pesos dos três vértices do triângulo no ponto local"
	| v a b c ux uy wx wy px py d p q |
	v := malha vertices.
	a := v at: base + 1. b := v at: base + 2. c := v at: base + 3.
	ux := (xs at: b) - (xs at: a). uy := (ys at: b) - (ys at: a).
	wx := (xs at: c) - (xs at: a). wy := (ys at: c) - (ys at: a).
	px := x - (xs at: a). py := y - (ys at: a).
	d := ux * wy - (uy * wx).
	p := px * wy - (py * wx) / d. q := ux * py - (uy * px) / d.
	^{1.0 - p - q. p. q}! !

!ImperiumTin methodsFor: 'private'!
cotaLocalX: x y: y
	| base v a b c ux uy wx wy px py d za |
	base := (self baseX: x y: y) ifNil: [^nil].
	v := malha vertices.
	a := v at: base + 1. b := v at: base + 2. c := v at: base + 3.
	ux := (xs at: b) - (xs at: a). uy := (ys at: b) - (ys at: a).
	wx := (xs at: c) - (xs at: a). wy := (ys at: c) - (ys at: a).
	px := x - (xs at: a). py := y - (ys at: a).
	d := ux * wy - (uy * wx).
	za := zs at: a.
	^za + (px * wy - (py * wx) / d * ((zs at: b) - za)) + (ux * py - (uy * px) / d * ((zs at: c) - za))! !

!ImperiumTin methodsFor: 'uso'!
cotaX: x y: y
	"cota interpolada no triângulo; nil fora da superfície"
	^self cotaLocalX: x - ox y: y - oy! !

!ImperiumTin methodsFor: 'uso'!
cotaEm: umPonto
	| p |
	p := ImperiumTinUtil par: umPonto.
	^self cotaX: (p at: 1) y: (p at: 2)! !

!ImperiumTin methodsFor: 'uso'!
perfil: linha
	^self perfil: linha passo: 1.0! !

!ImperiumTin methodsFor: 'uso'!
perfil: linha passo: passo
	"perfil ao longo de 'x,y;x,y;...' ou de uma coleção de pontos; cada trecho é dividido em partes iguais (>= passo)"
	| vs acumulado saida |
	vs := ImperiumTinUtil pontosDe: linha.
	vs size < 2 ifTrue: [ImperiumTinUtil erro: 'perfil pede 2 pontos no mínimo'].
	passo > 0 ifFalse: [ImperiumTinUtil erro: 'o passo tem de ser maior que zero'].
	acumulado := 0.0. saida := OrderedCollection new.
	1 to: vs size - 1 do: [:t | | x1 y1 dx dy comprimento partes |
		x1 := (vs at: t) at: 1. y1 := (vs at: t) at: 2.
		dx := ((vs at: t + 1) at: 1) - x1. dy := ((vs at: t + 1) at: 2) - y1.
		comprimento := (dx * dx + (dy * dy)) sqrt.
		partes := (comprimento / passo) truncated max: 1.
		0 to: partes - 1 do: [:i | saida add: (self estaca: acumulado + (comprimento * i / partes) x: x1 + (dx * i / partes) y: y1 + (dy * i / partes))].
		acumulado := acumulado + comprimento].
	saida add: (self estaca: acumulado x: (vs last at: 1) y: (vs last at: 2)).
	^perfil := ImperiumTinPerfil new setPontos: saida asArray extensao: acumulado! !

!ImperiumTin methodsFor: 'private'!
estaca: e x: x y: y
	^{e. x. y. self cotaX: x y: y}! !

!ImperiumTin methodsFor: 'uso'!
volumePlano: cota poligono: poligono
	^self volumePlano: cota poligono: poligono malha: 0.25 empolamento: nil! !

!ImperiumTin methodsFor: 'uso'!
volumePlano: cota poligono: poligono malha: lado empolamento: fator
	"corte (terreno acima do plano) e aterro (abaixo) nas células de lado x lado com centro dentro do polígono"
	| v n x0 y0 x1 y1 px py colunas linhas iniX passoX iniY passoY corte aterro sem dentro area z0 |
	v := ImperiumTinUtil pontosDe: poligono.
	n := v size.
	n < 3 ifTrue: [ImperiumTinUtil erro: 'polígono pede 3 pontos no mínimo'].
	lado > 0 ifFalse: [ImperiumTinUtil erro: 'a malha tem de ser maior que zero'].
	px := v collect: [:p | p at: 1]. py := v collect: [:p | p at: 2].
	x0 := px inject: px first into: [:m :p | m min: p]. x1 := px inject: px first into: [:m :p | m max: p].
	y0 := py inject: py first into: [:m :p | m min: p]. y1 := py inject: py first into: [:m :p | m max: p].
	"os centros são os do numpy.arange, para a amostra ser a mesma"
	iniX := x0 + (lado / 2). passoX := iniX + lado - iniX. colunas := ((x1 - iniX) / lado) ceiling.
	iniY := y0 + (lado / 2). passoY := iniY + lado - iniY. linhas := ((y1 - iniY) / lado) ceiling.
	z0 := cota asFloat. corte := aterro := 0.0. sem := dentro := 0. area := 0.0.
	1 to: n do: [:i | | j |
		j := i \\ n + 1.
		area := area + (((px at: i) - x0) * ((py at: j) - y0) - (((px at: j) - x0) * ((py at: i) - y0)))].
	0 to: linhas - 1 do: [:l | | y lados anterior |
		y := l * passoY + iniY.
		"lados do polígono que cruzam esta linha; a regra de dentro/fora é a do matplotlib"
		lados := OrderedCollection new.
		1 to: n do: [:i | | j sobe |
			j := i \\ n + 1.
			sobe := (py at: j) >= y.
			((py at: i) >= y) == sobe ifFalse: [
				lados add: {((py at: j) - y) * ((px at: i) - (px at: j)). px at: j. (py at: i) - (py at: j). sobe}]].
		anterior := lados asArray.
		anterior isEmpty ifFalse: [
			0 to: colunas - 1 do: [:k | | x esta z |
				x := k * passoX + iniX. esta := false.
				anterior do: [:w | (w at: 1) >= ((w at: 2) - x * (w at: 3)) == (w at: 4) ifTrue: [esta := esta not]].
				esta ifTrue: [
					dentro := dentro + 1.
					z := self cotaLocalX: x - ox y: y - oy.
					z
						ifNil: [sem := sem + 1]
						ifNotNil: [
							z := z - z0.
							z > 0.0 ifTrue: [corte := corte + z] ifFalse: [aterro := aterro - z]]]]]].
	^volume := ImperiumTinVolume new
		setPlano: z0 malha: lado empolamento: fator
		area: area abs / 2 amostrada: dentro * (lado * lado) semCota: sem * (lado * lado)
		corte: corte * (lado * lado) aterro: aterro * (lado * lado)! !

!ImperiumTin methodsFor: 'acesso'!
pontos
	"Array de {x. y. z} como entraram"
	^pontosOriginais! !

!ImperiumTin methodsFor: 'acesso'!
triangulos
	"Array de {i. j. k}: índices dos pontos (a partir de 1), anti-horário"
	| v |
	v := malha vertices.
	^bases collect: [:b | {v at: b + 1. v at: b + 2. v at: b + 3}]! !

!ImperiumTin methodsFor: 'acesso'!
quantosTriangulos
	^bases size! !

!ImperiumTin methodsFor: 'acesso'!
area2d
	| v s |
	v := malha vertices. s := 0.0.
	bases do: [:q | | a b c |
		a := v at: q + 1. b := v at: q + 2. c := v at: q + 3.
		s := s + (((xs at: b) - (xs at: a)) * ((ys at: c) - (ys at: a)) - (((ys at: b) - (ys at: a)) * ((xs at: c) - (xs at: a)))) abs].
	^s * 0.5! !

!ImperiumTin methodsFor: 'acesso'!
cotaMinima
	^zs inject: zs first into: [:m :z | m min: z]! !

!ImperiumTin methodsFor: 'acesso'!
cotaMaxima
	^zs inject: zs first into: [:m :z | m max: z]! !

!ImperiumTin methodsFor: 'acesso'!
malha
	"a triangulação (ImperiumTinDelaunay)"
	^malha! !

!ImperiumTin methodsFor: 'acesso'!
perfil
	^perfil! !

!ImperiumTin methodsFor: 'acesso'!
volume
	^volume! !

!ImperiumTin methodsFor: 'acesso'!
linhasIgnoradas
	^linhasIgnoradas! !

!ImperiumTin methodsFor: 'acesso'!
milissegundos
	"tempo da triangulação"
	^milissegundos! !

!ImperiumTin methodsFor: 'gravacao'!
csv
	^ImperiumTinUtil csvCabecalho: #('x' 'y' 'z') linhas: pontosOriginais casas: 3! !

!ImperiumTin methodsFor: 'gravacao'!
dados
	"o conteúdo do terreno.json"
	| d |
	d := OrderedDictionary new.
	d at: 'fonte' put: fonte; at: 'n_pontos' put: zs size; at: 'n_triangulos' put: bases size; at: 'area_2d' put: self area2d.
	perfil ifNotNil: [d at: 'perfil' put: perfil dados].
	volume ifNotNil: [d at: 'volume' put: volume dados].
	^d! !

!ImperiumTin methodsFor: 'gravacao'!
gravaEm: umaPasta
	^self gravaEm: umaPasta permitirAcervo: false! !

!ImperiumTin methodsFor: 'gravacao'!
gravaEm: umaPasta permitirAcervo: permitir
	"pontos.csv, perfil.csv e perfil.svg (se houve perfil) e terreno.json, sempre arquivos novos; devolve os caminhos"
	| base partes |
	base := (umaPasta last = $\ or: [umaPasta last = $/]) ifTrue: [umaPasta] ifFalse: [umaPasta , '\'].
	partes := OrderedCollection new.
	partes add: {base , 'pontos.csv'. [self csv]. true}.
	perfil ifNotNil: [
		partes add: {base , 'perfil.csv'. [perfil csv]. true}.
		partes add: {base , 'perfil.svg'. [perfil svgPlano: (volume ifNotNil: [volume plano])]. false}].
	partes add: {base , 'terreno.json'. [ImperiumJson escrever: self dados]. false}.
	ImperiumTinUtil checaSaidas: (partes collect: [:p | p at: 1]) permitirAcervo: permitir.
	^partes asArray collect: [:p | ImperiumTinUtil grava: (p at: 2) value em: (p at: 1) bom: (p at: 3)]! !

!ImperiumTin methodsFor: 'printing'!
printOn: aStream
	zs ifNil: [^super printOn: aStream].
	aStream nextPutAll: 'ImperiumTin '; nextPutAll: (ImperiumTinUtil br: zs size casas: 0); nextPutAll: ' pontos, ';
		nextPutAll: (ImperiumTinUtil br: bases size casas: 0); nextPutAll: ' triângulos, cota ';
		nextPutAll: (ImperiumTinUtil br: self cotaMinima casas: 3); nextPutAll: ' a '; nextPutAll: (ImperiumTinUtil br: self cotaMaxima casas: 3);
		nextPutAll: ', área '; nextPutAll: (ImperiumTinUtil br: self area2d casas: 2); nextPutAll: ' m²'.
	malha repetidos size > 0 ifTrue: [aStream nextPutAll: ', '; print: malha repetidos size; nextPutAll: ' repetidos fora'].
	linhasIgnoradas > 1 ifTrue: [aStream nextPutAll: ', '; print: linhasIgnoradas; nextPutAll: ' linhas ignoradas'].
	perfil ifNotNil: [aStream nextPutAll: ' | '; print: perfil].
	volume ifNotNil: [aStream nextPutAll: ' | '; print: volume]! !


"======================== ImperiumTinPerfil ========================"!

!ImperiumTinPerfil methodsFor: 'initialization'!
setPontos: umArray extensao: metros
	pontos := umArray. extensao := metros! !

!ImperiumTinPerfil methodsFor: 'acesso'!
pontos
	"Array de {estaca. x. y. cota ou nil}"
	^pontos! !

!ImperiumTinPerfil methodsFor: 'acesso'!
extensao
	^extensao! !

!ImperiumTinPerfil methodsFor: 'acesso'!
cotas
	^(pontos collect: [:p | p at: 4]) select: [:z | z notNil]! !

!ImperiumTinPerfil methodsFor: 'acesso'!
cotaMinima
	| c |
	c := self cotas.
	^c isEmpty ifTrue: [nil] ifFalse: [c inject: c first into: [:m :z | m min: z]]! !

!ImperiumTinPerfil methodsFor: 'acesso'!
cotaMaxima
	| c |
	c := self cotas.
	^c isEmpty ifTrue: [nil] ifFalse: [c inject: c first into: [:m :z | m max: z]]! !

!ImperiumTinPerfil methodsFor: 'acesso'!
semCota
	^pontos size - self cotas size! !

!ImperiumTinPerfil methodsFor: 'acesso'!
dados
	^OrderedDictionary new
		at: 'comprimento' put: extensao; at: 'cota_min' put: self cotaMinima; at: 'cota_max' put: self cotaMaxima;
		at: 'pontos_sem_cota' put: self semCota; yourself! !

!ImperiumTinPerfil methodsFor: 'acesso'!
tabela
	^ImperiumTabela colunas: #('estaca_m' 'x' 'y' 'cota') linhas: pontos! !

!ImperiumTinPerfil methodsFor: 'gravacao'!
csv
	^ImperiumTinUtil csvCabecalho: #('estaca_m' 'x' 'y' 'cota') linhas: pontos casas: 3! !

!ImperiumTinPerfil methodsFor: 'private'!
passoDe: amplitude partes: partes
	"passo redondo (1, 2, 2,5 ou 5 vezes potência de 10) para no máximo tantas partes, como fração exata"
	| p |
	p := 1/1000.
	[true] whileTrue: [
		{1. 2. 5/2. 5} do: [:m | amplitude / (p * m) <= partes ifTrue: [^p * m]].
		p := p * 10]! !

!ImperiumTinPerfil methodsFor: 'private'!
rotulo: umNumero
	"até 3 casas, sem zero à direita, com vírgula"
	| t |
	t := ImperiumTinUtil br: umNumero casas: 3.
	[t last = $0] whileTrue: [t := t copyFrom: 1 to: t size - 1].
	^t last = $, ifTrue: [t copyFrom: 1 to: t size - 1] ifFalse: [t]! !

!ImperiumTinPerfil methodsFor: 'gravacao'!
svg
	^self svgPlano: nil! !

!ImperiumTinPerfil methodsFor: 'gravacao'!
svgPlano: plano
	"gráfico do perfil em SVG (1320 x 440), rótulos em pt-BR; plano = cota da linha tracejada, ou nil"
	| z0 z1 folga e1 fx fy px passo salto trechos trecho n1 |
	z0 := self cotaMinima ifNil: [ImperiumTinUtil erro: 'perfil todo fora da superfície: não há gráfico'].
	z1 := self cotaMaxima.
	plano ifNotNil: [z0 := z0 min: plano. z1 := z1 max: plano].
	folga := (z1 - z0) * 0.08 max: 0.05. z0 := z0 - folga. z1 := z1 + folga.
	e1 := extensao > 0 ifTrue: [extensao] ifFalse: [1.0].
	fx := [:e | 80 + (e / e1 * 1220)]. fy := [:z | 380 - ((z - z0) / (z1 - z0) * 350)].
	px := [:v | ImperiumTinUtil fixo: v asFloat casas: 1].
	^String streamContents: [:s | | texto |
		texto := [:x :y :ancora :tamanho :t |
			s nextPutAll: '<text x="'; nextPutAll: (px value: x); nextPutAll: '" y="'; nextPutAll: (px value: y); nextPutAll: '" text-anchor="'; nextPutAll: ancora;
				nextPutAll: '" font-size="'; print: tamanho; nextPutAll: '">'; nextPutAll: t; nextPutAll: '</text>'; lf].
		s nextPutAll: '<svg xmlns="http://www.w3.org/2000/svg" width="1320" height="440" viewBox="0 0 1320 440" font-family="Arial, sans-serif" fill="#222">'; lf;
			nextPutAll: '<rect width="1320" height="440" fill="#fff"/>'; lf.
		passo := self passoDe: e1 partes: 14.
		0 to: (e1 / passo) floor do: [:i | | x |
			x := fx value: i * passo.
			s nextPutAll: '<path d="M'; nextPutAll: (px value: x); nextPutAll: ' 30V380" stroke="#ddd"/>'; lf.
			texto valueWithArguments: {x. 396. 'middle'. 11. self rotulo: i * passo}].
		passo := self passoDe: z1 - z0 partes: 8.
		(z0 / passo) ceiling to: (z1 / passo) floor do: [:i | | y |
			y := fy value: i * passo.
			s nextPutAll: '<path d="M80 '; nextPutAll: (px value: y); nextPutAll: 'H1300" stroke="#ddd"/>'; lf.
			texto valueWithArguments: {74. y + 4. 'end'. 11. self rotulo: i * passo}].
		s nextPutAll: '<rect x="80" y="30" width="1220" height="350" fill="none" stroke="#444"/>'; lf.
		plano ifNotNil: [
			s nextPutAll: '<path d="M80 '; nextPutAll: (px value: (fy value: plano)); nextPutAll: 'H1300" stroke="#1f5fbf" stroke-dasharray="7 4"/>'; lf].
		trechos := OrderedCollection new. trecho := OrderedCollection new.
		pontos do: [:p | (p at: 4) ifNil: [trechos add: trecho. trecho := OrderedCollection new] ifNotNil: [trecho add: p]].
		trechos add: trecho.
		trechos do: [:t | t size > 1 ifTrue: [
			s nextPutAll: '<polyline fill="none" stroke="#5a3e1b" stroke-width="2" points="'.
			t do: [:p | s nextPutAll: (px value: (fx value: (p at: 1))); nextPut: $,; nextPutAll: (px value: (fy value: (p at: 4)))] separatedBy: [s space].
			s nextPutAll: '"/>'; lf]].
		salto := pontos size // 15 max: 1.
		1 to: pontos size by: salto do: [:i | | p |
			p := pontos at: i.
			(p at: 4) ifNotNil: [:z | | x |
				"halo branco no rótulo; nas pontas, ele fica para dentro do quadro"
				x := fx value: (p at: 1).
				s nextPutAll: '<g paint-order="stroke" stroke="#fff" stroke-width="3">'.
				texto valueWithArguments: {x < 100 ifTrue: [x + 4] ifFalse: [x > 1280 ifTrue: [x - 4] ifFalse: [x]]. (fy value: z) - 8.
					x < 100 ifTrue: ['start'] ifFalse: [x > 1280 ifTrue: ['end'] ifFalse: ['middle']]. 10. ImperiumTinUtil br: z casas: 2}.
				s nextPutAll: '</g>'; lf]].
		texto valueWithArguments: {690. 420. 'middle'. 13. 'estaca (m)'}.
		s nextPutAll: '<text transform="translate(22 205) rotate(-90)" text-anchor="middle" font-size="13">cota (m)</text>'; lf.
		s nextPutAll: '<path d="M80 16H110" stroke="#5a3e1b" stroke-width="2"/>'; lf.
		texto valueWithArguments: {116. 20. 'start'. 11. 'terreno (TIN dos pontos)'}.
		plano ifNotNil: [
			n1 := 280.
			s nextPutAll: '<path d="M'; print: n1; nextPutAll: ' 16H'; print: n1 + 30; nextPutAll: '" stroke="#1f5fbf" stroke-dasharray="7 4"/>'; lf.
			texto valueWithArguments: {n1 + 36. 20. 'start'. 11. 'plano ' , (ImperiumTinUtil br: plano casas: 2)}].
		s nextPutAll: '</svg>'; lf]! !

!ImperiumTinPerfil methodsFor: 'printing'!
printOn: aStream
	pontos ifNil: [^super printOn: aStream].
	aStream nextPutAll: 'perfil '; nextPutAll: (ImperiumTinUtil br: extensao casas: 2); nextPutAll: ' m, '; print: pontos size; nextPutAll: ' estacas, cota ';
		nextPutAll: (ImperiumTinUtil br: self cotaMinima casas: 3); nextPutAll: ' a '; nextPutAll: (ImperiumTinUtil br: self cotaMaxima casas: 3).
	self semCota > 0 ifTrue: [aStream nextPutAll: ', '; print: self semCota; nextPutAll: ' fora da TIN']! !


"======================== ImperiumTinVolume ========================"!

!ImperiumTinVolume methodsFor: 'initialization'!
setPlano: z malha: lado empolamento: fator area: a amostrada: b semCota: c corte: d aterro: e
	plano := z. malha := lado. empolamento := fator. areaPoligono := a. areaAmostrada := b. areaSemCota := c. corte := d. aterro := e! !

!ImperiumTinVolume methodsFor: 'acesso'!
plano
	^plano! !

!ImperiumTinVolume methodsFor: 'acesso'!
corte
	^corte! !

!ImperiumTinVolume methodsFor: 'acesso'!
aterro
	^aterro! !

!ImperiumTinVolume methodsFor: 'acesso'!
corteEmpolado
	^empolamento ifNotNil: [corte * empolamento]! !

!ImperiumTinVolume methodsFor: 'acesso'!
areaPoligono
	^areaPoligono! !

!ImperiumTinVolume methodsFor: 'acesso'!
areaAmostrada
	^areaAmostrada! !

!ImperiumTinVolume methodsFor: 'acesso'!
areaSemCota
	^areaSemCota! !

!ImperiumTinVolume methodsFor: 'acesso'!
completo
	"false quando mais de 1 % do polígono está fora da superfície (volume subestimado)"
	^areaSemCota <= (0.01 * areaPoligono)! !

!ImperiumTinVolume methodsFor: 'acesso'!
dados
	^OrderedDictionary new
		at: 'plano' put: plano; at: 'malha' put: malha; at: 'area_poligono' put: areaPoligono; at: 'area_amostrada' put: areaAmostrada;
		at: 'area_sem_cota' put: areaSemCota; at: 'corte_m3' put: corte; at: 'aterro_m3' put: aterro; at: 'corte_empolado_m3' put: self corteEmpolado; yourself! !

!ImperiumTinVolume methodsFor: 'printing'!
printOn: aStream
	| f |
	plano ifNil: [^super printOn: aStream].
	f := [:v | ImperiumTinUtil br: v casas: 2].
	aStream nextPutAll: 'plano '; nextPutAll: (ImperiumTinUtil br: plano casas: 3); nextPutAll: ': corte '; nextPutAll: (f value: corte);
		nextPutAll: ' m³, aterro '; nextPutAll: (f value: aterro); nextPutAll: ' m³, área '; nextPutAll: (f value: areaPoligono); nextPutAll: ' m²'.
	empolamento ifNotNil: [aStream nextPutAll: ', corte empolado '; nextPutAll: (f value: self corteEmpolado); nextPutAll: ' m³'].
	areaSemCota > 0 ifTrue: [aStream nextPutAll: ', sem cota '; nextPutAll: (f value: areaSemCota); nextPutAll: ' m²'].
	self completo ifFalse: [aStream nextPutAll: ' [ATENÇÃO: polígono sai da TIN, volume subestimado]']! !
