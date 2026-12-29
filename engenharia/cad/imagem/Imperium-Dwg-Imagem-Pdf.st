'Imperium-Dwg-Imagem-Pdf: contorno das letras de fonte TrueType e escritor de PDF vetorial (traço, preenchimento, letra, recorte, foto) da imagem de conferência de DWG. 26/12/2026.'!

ImperiumDxfFonte subclass: #ImperiumDwgImagemFonte
	instanceVariableNames: 'letras contornos numero'
	classVariableNames: 'Arquivos Familias'
	poolDictionaries: ''
	category: 'Imperium-Cad'!
ImperiumDwgImagemFonte comment: 'Fonte TrueType com o contorno de cada letra (tabela glyf) já em operadores de PDF, na unidade da fonte. de: arquivo do estilo de texto; familia:negrito:italico: pelo nome da família (registro do Windows). A base medida é a do ImperiumDxfFonte.'!

Object subclass: #ImperiumDwgImagemPena
	instanceVariableNames: 'cor alfa espessura padrao escala camada visivel congelada fundo'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!
ImperiumDwgImagemPena comment: 'Aparência já resolvida (camada, bloco e objeto): cor RGB em inteiro, alfa 0 a 1, espessura em mm, padrão traço-vão na unidade do desenho, camada. fundo = true quando a cor é a do papel (máscara).'!

Object subclass: #ImperiumDwgImagemTraco
	instanceVariableNames: 'tipo pena dados caixa'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!
ImperiumDwgImagemTraco comment: 'Um item desenhado, em coordenadas do espaço. tipo: #linha (caminhos), #riscos (pontos dois a dois), #cheio (caminhos preenchidos, par/ímpar), #uniao (peças lado a lado, sem emenda visível), #letras {fonte. lista de {glifo. a. b. c. d. e. f}}, #foto {imagem. matriz}, #grupo {tracos. matriz. recorte. camadas congeladas}.'!

Object subclass: #ImperiumDwgImagemPdf
	instanceVariableNames: 'larguraPt alturaPt s objetos formas fotos alfas camadas corLinha corCheia esp padrao alfa camadaAtual espessuraReal fina unidade limite'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!
ImperiumDwgImagemPdf comment: 'Escreve uma página de PDF a partir de ImperiumDwgImagemTraco e de uma matriz {a. b. c. d. e. f} (x'' = ax + cy + e; y'' = bx + dy + f, em pontos). tracos: lista matriz: m recorte: r; bytes.'!

"======================== fonte ========================"!

!ImperiumDwgImagemFonte class methodsFor: 'acesso'!
de: umNome
	| cam |
	Arquivos isNil ifTrue: [Arquivos := Dictionary new].
	^Arquivos at: umNome asLowercase ifAbsent: [
		cam := self arquivoDe: umNome asLowercase.
		Arquivos at: umNome asLowercase put: (cam ifNotNil: [
			Arquivos at: cam asLowercase ifAbsent: [ | f |
				f := self new abre: cam; numero: Arquivos size + 1.
				Arquivos at: cam asLowercase put: f]])]! !

!ImperiumDwgImagemFonte class methodsFor: 'acesso'!
arquivoDe: umNome
	"fonte SHX: a TrueType fina que o AutoCAD instala com o mesmo desenho; as outras, como no ImperiumDxfFonte"
	| n |
	n := (umNome findTokens: '\/') ifEmpty: [''] ifNotEmpty: [:p | p last asLowercase].
	(n endsWith: '.shx') ifTrue: [n := n copyFrom: 1 to: n size - 4].
	n := (Dictionary newFrom: {'txt' -> 'txt_____.ttf'. 'romans' -> 'romans__.ttf'. 'simplex' -> 'simplex_.ttf'. 'complex' -> 'complex_.ttf'. 'italic' -> 'italicc_.ttf'. 'scripts' -> 'scripts_.ttf'. 'scriptc' -> 'scriptc_.ttf'. 'gothicg' -> 'gothicg_.ttf'. 'symap' -> 'symap___.ttf'. 'symath' -> 'symath__.ttf'. 'symeteo' -> 'symeteo_.ttf'. 'amgdt' -> 'amgdt___.ttf'})
		at: n ifAbsent: [^super arquivoDe: umNome].
	^super arquivoDe: n! !

!ImperiumDwgImagemFonte class methodsFor: 'acesso'!
familia: nome negrito: b italico: i
	"pelo registro do Windows ('Arial Bold Italic (TrueType)'); sem o corte pedido, a normal; sem a família, a reserva"
	| base t |
	Familias isNil ifTrue: [self leFamilias].
	base := nome asLowercase.
	{base , (b ifTrue: [' bold'] ifFalse: ['']) , (i ifTrue: [' italic'] ifFalse: ['']). base , (b ifTrue: [' bold'] ifFalse: ['']). base} do: [:n |
		(t := Familias at: n ifAbsent: [nil]) ifNotNil: [^self de: t]].
	^self de: ((base includes: $.) ifTrue: [base] ifFalse: ['arial.ttf'])! !

!ImperiumDwgImagemFonte class methodsFor: 'acesso'!
leFamilias
	| r |
	Familias := Dictionary new.
	r := (ImperiumProcesso programa: 'reg.exe' argumentos: #('query' 'HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts')) limite: 20; executa.
	r saida lines do: [:l | | i j |
		i := l findString: ' (TrueType)'. j := l findString: 'REG_SZ'.
		(i > 0 and: [j > i]) ifTrue: [
			Familias at: (ImperiumDxfTexto umaLinha: (l copyFrom: 1 to: i - 1)) asLowercase put: (ImperiumDxfTexto umaLinha: (l copyFrom: j + 6 to: l size))]]! !

!ImperiumDwgImagemFonte class methodsFor: 'acesso'!
esquece
	Arquivos := nil. Familias := nil! !

!ImperiumDwgImagemFonte methodsFor: 'medidas'!
numero: n
	numero := n! !

!ImperiumDwgImagemFonte methodsFor: 'medidas'!
numero
	^numero! !

!ImperiumDwgImagemFonte methodsFor: 'medidas'!
deTraco
	"TrueType que imita fonte SHX: letra tão fina que some em imagem"
	^nome includesSubString: '__.'! !

!ImperiumDwgImagemFonte methodsFor: 'medidas'!
letra: c
	"{glifo. avanço}"
	letras isNil ifTrue: [letras := Dictionary new].
	^letras at: c ifAbsent: [ | g |
		g := self glifo: c codePoint.
		letras at: c put: {g. self u16: (tabelas at: 'hmtx') + ((g min: avancos - 1) * 4)}]! !

!ImperiumDwgImagemFonte methodsFor: 'medidas'!
avancoDe: umTexto
	"na unidade da fonte"
	^umTexto inject: 0 into: [:t :c | t + (self letra: c) second]! !

!ImperiumDwgImagemFonte methodsFor: 'medidas'!
maiuscula
	^altura! !

!ImperiumDwgImagemFonte methodsFor: 'medidas'!
linhaDeBase
	^base! !

!ImperiumDwgImagemFonte methodsFor: 'medidas'!
abaixoDaLinha
	^descida! !

!ImperiumDwgImagemFonte methodsFor: 'medidas'!
minuscula
	"altura do x"
	^(self limites: $x) second - base! !

!ImperiumDwgImagemFonte methodsFor: 'medidas'!
larguraDe: umTexto altura: h
	^(self avancoDe: umTexto) * h asFloat / altura! !

!ImperiumDwgImagemFonte methodsFor: 'contorno'!
posicaoDe: g
	"{início. fim} do glifo na tabela glyf"
	| loca p q |
	loca := tabelas at: 'loca'.
	(self i16: (tabelas at: 'head') + 50) = 0
		ifTrue: [p := (self u16: loca + (g * 2)) * 2. q := (self u16: loca + (g * 2) + 2) * 2]
		ifFalse: [p := self u32: loca + (g * 4). q := self u32: loca + (g * 4) + 4].
	^{(tabelas at: 'glyf') + p. (tabelas at: 'glyf') + q}! !

!ImperiumDwgImagemFonte methodsFor: 'contorno'!
contorno: g
	"{operadores do PDF. {xmin. ymin. xmax. ymax}} do glifo; nil sem desenho (espaço)"
	contornos isNil ifTrue: [contornos := Dictionary new].
	^contornos at: g ifAbsent: [ | st p cx |
		p := self posicaoDe: g.
		cx := p first = p second ifFalse: [
			st := WriteStream on: String new.
			(self partesDe: g nivel: 0) do: [:c | self escreve: c em: st].
			st nextPutAll: 'f'.
			{st contents. {self i16: p first + 2. self i16: p first + 4. self i16: p first + 6. self i16: p first + 8}}].
		contornos at: g put: cx]! !

!ImperiumDwgImagemFonte methodsFor: 'contorno'!
partesDe: g nivel: k
	"lista de contornos; cada um, lista de {x. y. sobre a curva?}"
	| p n q r |
	p := self posicaoDe: g.
	(p first = p second or: [k > 5]) ifTrue: [^#()].
	p := p first.
	n := self i16: p.
	n >= 0 ifTrue: [^self simples: p + 10 quantos: n].
	r := OrderedCollection new. q := p + 10. n := 32.
	[(n bitAnd: 32) = 32] whileTrue: [ | sub dx dy a b c d |
		n := self u16: q. sub := self u16: q + 2. q := q + 4.
		(n bitAnd: 1) = 1
			ifTrue: [dx := self i16: q. dy := self i16: q + 2. q := q + 4]
			ifFalse: [dx := self i8: q. dy := self i8: q + 1. q := q + 2].
		(n bitAnd: 2) = 0 ifTrue: [dx := dy := 0].
		a := d := 1.0. b := c := 0.0.
		(n bitAnd: 8) = 8 ifTrue: [a := d := self f2: q. q := q + 2].
		(n bitAnd: 64) = 64 ifTrue: [a := self f2: q. d := self f2: q + 2. q := q + 4].
		(n bitAnd: 128) = 128 ifTrue: [a := self f2: q. b := self f2: q + 2. c := self f2: q + 4. d := self f2: q + 6. q := q + 8].
		(self partesDe: sub nivel: k + 1) do: [:cont |
			r add: (cont collect: [:pt | {(pt first * a) + (pt second * c) + dx. (pt first * b) + (pt second * d) + dy. pt third}])]].
	^r! !

!ImperiumDwgImagemFonte methodsFor: 'contorno'!
i8: p
	| v |
	v := bytes at: p + 1.
	^v > 127 ifTrue: [v - 256] ifFalse: [v]! !

!ImperiumDwgImagemFonte methodsFor: 'contorno'!
f2: p
	^(self i16: p) / 16384.0! !

!ImperiumDwgImagemFonte methodsFor: 'contorno'!
simples: p0 quantos: n
	| fins total q marcas xs ys v ini |
	n = 0 ifTrue: [^#()].
	fins := (0 to: n - 1) collect: [:i | self u16: p0 + (i * 2)].
	total := fins last + 1.
	q := p0 + (n * 2). q := q + 2 + (self u16: q).
	marcas := Array new: total. v := 1.
	[v <= total] whileTrue: [ | m vezes |
		m := bytes at: q + 1. q := q + 1. vezes := 1.
		(m bitAnd: 8) = 8 ifTrue: [vezes := (bytes at: q + 1) + 1. q := q + 1].
		vezes timesRepeat: [marcas at: v put: m. v := v + 1]].
	xs := Array new: total. ys := Array new: total.
	{{xs. 2. 16}. {ys. 4. 32}} do: [:eixo | | x |
		x := 0.
		1 to: total do: [:i | | m |
			m := marcas at: i.
			(m bitAnd: eixo second) ~= 0
				ifTrue: [x := (m bitAnd: eixo third) ~= 0 ifTrue: [x + (bytes at: q + 1)] ifFalse: [x - (bytes at: q + 1)]. q := q + 1]
				ifFalse: [(m bitAnd: eixo third) = 0 ifTrue: [x := x + (self i16: q). q := q + 2]].
			eixo first at: i put: x]].
	ini := 1.
	^fins collect: [:f | | c |
		c := (ini to: f + 1) collect: [:i | {xs at: i. ys at: i. ((marcas at: i) bitAnd: 1) = 1}].
		ini := f + 2. c]! !

!ImperiumDwgImagemFonte methodsFor: 'contorno'!
escreve: cont em: st
	"curva de segundo grau do TrueType em Bezier cúbica do PDF"
	| n ini k atual meio num |
	n := cont size. n < 2 ifTrue: [^self].
	num := [:v | ImperiumDwgImagemPdf numero: v em: st].
	meio := [:a :b | {(a first + b first) / 2.0. (a second + b second) / 2.0. true}].
	k := (1 to: n) detect: [:i | (cont at: i) third] ifNone: [0].
	ini := k = 0 ifTrue: [meio value: cont last value: cont first] ifFalse: [cont at: k].
	atual := ini.
	num value: ini first. num value: ini second. st nextPutAll: 'm '.
	1 to: n + (k = 0 ifTrue: [1] ifFalse: [0]) do: [:j | | p q |
		p := j > n ifTrue: [ini] ifFalse: [cont at: k + j - 1 \\ n + 1].
		p third
			ifTrue: [(j > n or: [atual third]) ifTrue: [
				j > n ifFalse: [num value: p first. num value: p second. st nextPutAll: 'l ']]. atual := p]
			ifFalse: [
				q := j >= n ifTrue: [ini] ifFalse: [cont at: k + j \\ n + 1].
				q third ifFalse: [q := meio value: p value: q].
				num value: atual first + (2.0 * p first) / 3.0. num value: atual second + (2.0 * p second) / 3.0.
				num value: q first + (2.0 * p first) / 3.0. num value: q second + (2.0 * p second) / 3.0.
				num value: q first. num value: q second. st nextPutAll: 'c '.
				atual := q]].
	st nextPutAll: 'h '! !

"======================== pena e traço ========================"!

!ImperiumDwgImagemPena class methodsFor: 'criacao'!
cor: c camada: n
	^self new cor: c; camada: n! !

!ImperiumDwgImagemPena methodsFor: 'acesso'!
initialize
	cor := 0. alfa := 1.0. espessura := 0.25. padrao := #(). escala := 1.0. camada := '0'. visivel := true. congelada := false. fundo := false! !

!ImperiumDwgImagemPena methodsFor: 'acesso'!
cor
	^cor! !

!ImperiumDwgImagemPena methodsFor: 'acesso'!
cor: c
	cor := c! !

!ImperiumDwgImagemPena methodsFor: 'acesso'!
alfa
	^alfa! !

!ImperiumDwgImagemPena methodsFor: 'acesso'!
alfa: a
	alfa := a! !

!ImperiumDwgImagemPena methodsFor: 'acesso'!
espessura
	^espessura! !

!ImperiumDwgImagemPena methodsFor: 'acesso'!
espessura: e
	espessura := e! !

!ImperiumDwgImagemPena methodsFor: 'acesso'!
padrao
	^padrao! !

!ImperiumDwgImagemPena methodsFor: 'acesso'!
padrao: p
	padrao := p! !

!ImperiumDwgImagemPena methodsFor: 'acesso'!
escala
	^escala! !

!ImperiumDwgImagemPena methodsFor: 'acesso'!
escala: e
	escala := e! !

!ImperiumDwgImagemPena methodsFor: 'acesso'!
camada
	^camada! !

!ImperiumDwgImagemPena methodsFor: 'acesso'!
camada: n
	camada := n! !

!ImperiumDwgImagemPena methodsFor: 'acesso'!
visivel
	^visivel! !

!ImperiumDwgImagemPena methodsFor: 'acesso'!
visivel: b
	visivel := b! !

!ImperiumDwgImagemPena methodsFor: 'acesso'!
congelada
	^congelada! !

!ImperiumDwgImagemPena methodsFor: 'acesso'!
congelada: b
	congelada := b! !

!ImperiumDwgImagemPena methodsFor: 'acesso'!
fundo
	^fundo! !

!ImperiumDwgImagemPena methodsFor: 'acesso'!
fundo: b
	fundo := b! !

!ImperiumDwgImagemPena methodsFor: 'acesso'!
comCor: c
	^self copy cor: c! !

!ImperiumDwgImagemPena methodsFor: 'acesso'!
continua
	^padrao isEmpty ifTrue: [self] ifFalse: [self copy padrao: #()]! !

!ImperiumDwgImagemPena methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'ImperiumDwgImagemPena '; nextPutAll: camada; nextPutAll: ' cor '; print: cor! !

!ImperiumDwgImagemTraco class methodsFor: 'criacao'!
tipo: t pena: p dados: d
	^self new setTipo: t pena: p dados: d! !

!ImperiumDwgImagemTraco class methodsFor: 'criacao'!
aplica: m x: x y: y
	^{(m first * x) + (m third * y) + m fifth. (m second * x) + (m fourth * y) + (m at: 6)}! !

!ImperiumDwgImagemTraco class methodsFor: 'criacao'!
matriz: m vezes: n
	"aplica n antes e m depois"
	^{(m first * n first) + (m third * n second). (m second * n first) + (m fourth * n second).
	(m first * n third) + (m third * n fourth). (m second * n third) + (m fourth * n fourth).
	(m first * n fifth) + (m third * (n at: 6)) + m fifth. (m second * n fifth) + (m fourth * (n at: 6)) + (m at: 6)}! !

!ImperiumDwgImagemTraco class methodsFor: 'criacao'!
caixa: c por: m
	"caixa da caixa transformada"
	c isNil ifTrue: [^nil].
	^ImperiumDxfGeo caixa: {self aplica: m x: c first y: c second. self aplica: m x: c third y: c second.
		self aplica: m x: c third y: c fourth. self aplica: m x: c first y: c fourth}! !

!ImperiumDwgImagemTraco methodsFor: 'acesso'!
setTipo: t pena: p dados: d
	tipo := t. pena := p. dados := d! !

!ImperiumDwgImagemTraco methodsFor: 'acesso'!
tipo
	^tipo! !

!ImperiumDwgImagemTraco methodsFor: 'acesso'!
pena
	^pena! !

!ImperiumDwgImagemTraco methodsFor: 'acesso'!
dados
	^dados! !

!ImperiumDwgImagemTraco methodsFor: 'acesso'!
caixa
	"{xmin. ymin. xmax. ymax} pelos pontos de controle; nil se nada aparece"
	caixa ifNil: [caixa := self calculaCaixa ifNil: [#()]].
	^caixa isEmpty ifTrue: [nil] ifFalse: [caixa]! !

!ImperiumDwgImagemTraco methodsFor: 'acesso'!
calculaCaixa
	| r |
	tipo == #riscos ifTrue: [^ImperiumDxfGeo caixa: dados].
	(tipo == #linha or: [tipo == #cheio or: [tipo == #uniao]]) ifTrue: [
		dados size = 1 ifTrue: [^ImperiumDxfGeo caixa: dados first pontosDeControle].
		r := nil.
		dados do: [:c | r := ImperiumDxfGeo uniao: r com: (ImperiumDxfGeo caixa: c pontosDeControle)].
		^r].
	tipo == #letras ifTrue: [
		r := nil.
		dados second do: [:g | r := ImperiumDxfGeo uniao: r com: (self class caixa: (dados first contorno: g first) second por: (g copyFrom: 2 to: 7))].
		^r].
	tipo == #foto ifTrue: [^self class caixa: #(0 0 1 1) por: dados second].
	tipo == #grupo ifTrue: [ | m k |
		m := dados second. r := nil. k := dados third ifNotNil: [:x | x caixa].
		dados first do: [:t | | c |
			(t pena fundo or: [dados fourth includes: t pena camada asLowercase]) ifFalse: [
				c := self class caixa: t caixa por: m.
				(c isNil or: [k isNil or: [c first >= k first and: [c second >= k second and: [c third <= k third and: [c fourth <= k fourth]]]]]) ifFalse: [
					c := (c first > k third or: [c third < k first or: [c second > k fourth or: [c fourth < k second]]]) ifTrue: [nil] ifFalse: [t caixaPor: m em: k]].
				r := ImperiumDxfGeo uniao: r com: c]].
		^r].
	^nil! !

!ImperiumDwgImagemTraco methodsFor: 'acesso'!
caixaPor: m em: k
	"caixa do que sobra dentro do retângulo k, depois de aplicar a matriz m"
	| r passa ultimo |
	r := nil.
	passa := [:a :b | (self class segmento: a ate: b em: k) ifNotNil: [:q | r := ImperiumDxfGeo uniao: r com: (ImperiumDxfGeo caixa: q)]].
	tipo == #riscos ifTrue: [
		1 to: dados size by: 2 do: [:i | | a b | a := dados at: i. b := dados at: i + 1.
			passa value: (self class aplica: m x: a first y: a second) value: (self class aplica: m x: b first y: b second)]. ^r].
	(tipo == #linha or: [tipo == #cheio or: [tipo == #uniao]]) ifTrue: [
		dados do: [:c | | ps |
			ps := (c achata: (ImperiumDxfGeo distancia: {self caixa first. self caixa second. 0.0} ate: {self caixa third. self caixa fourth. 0.0}) / 2000.0) collect: [:p | self class aplica: m x: p first y: p second].
			2 to: ps size do: [:i | passa value: (ps at: i - 1) value: (ps at: i)].
			(tipo ~~ #linha and: [ps size > 2]) ifTrue: [
				"o canto do retângulo que fica dentro do preenchimento também conta"
				passa value: ps last value: ps first.
				{{k first. k second}. {k third. k second}. {k third. k fourth}. {k first. k fourth}} do: [:q | | dentro |
					dentro := false. ultimo := ps last.
					ps do: [:p |
						((p second > q second) ~= (ultimo second > q second) and: [q first < ((ultimo first - p first) * (q second - p second) / (ultimo second - p second) + p first)]) ifTrue: [dentro := dentro not].
						ultimo := p].
					dentro ifTrue: [r := ImperiumDxfGeo uniao: r com: {q first. q second. q first. q second}]]]].
		^r].
	r := self class caixa: self caixa por: m.
	r := {r first max: k first. r second max: k second. r third min: k third. r fourth min: k fourth}.
	^(r first > r third or: [r second > r fourth]) ifTrue: [nil] ifFalse: [r]! !

!ImperiumDwgImagemTraco class methodsFor: 'criacao'!
segmento: a ate: b em: k
	"pedaço do segmento dentro do retângulo, ou nil (Liang-Barsky)"
	| t0 t1 dx dy |
	t0 := 0.0. t1 := 1.0. dx := b first - a first. dy := b second - a second.
	{{dx negated. a first - k first}. {dx. k third - a first}. {dy negated. a second - k second}. {dy. k fourth - a second}} do: [:q | | t |
		q first = 0.0
			ifTrue: [q second < 0.0 ifTrue: [^nil]]
			ifFalse: [
				t := q second / q first.
				q first < 0.0 ifTrue: [t0 := t0 max: t] ifFalse: [t1 := t1 min: t].
				t0 > t1 ifTrue: [^nil]]].
	^{{a first + (dx * t0). a second + (dy * t0)}. {a first + (dx * t1). a second + (dy * t1)}}! !

!ImperiumDwgImagemTraco methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'ImperiumDwgImagemTraco '; nextPutAll: tipo; nextPutAll: ' ['; nextPutAll: pena camada; nextPut: $]! !

"======================== PDF ========================"!

!ImperiumDwgImagemPdf class methodsFor: 'numeros'!
numero: v em: st
	"milésimo, sem zeros à direita, seguido de um espaço"
	| k i f |
	k := (v * 1000.0) rounded.
	k < 0 ifTrue: [st nextPut: $-. k := k negated].
	i := k // 1000. f := k - (i * 1000).
	i < 10 ifTrue: [st nextPut: ('0123456789' at: i + 1)] ifFalse: [self inteiro: i em: st].
	f = 0 ifFalse: [ | c d |
		st nextPut: $..
		c := f // 100. d := f - (c * 100). st nextPut: ('0123456789' at: c + 1).
		d = 0 ifFalse: [
			c := d // 10. d := d - (c * 10). st nextPut: ('0123456789' at: c + 1).
			d = 0 ifFalse: [st nextPut: ('0123456789' at: d + 1)]]].
	st nextPut: $ ! !

!ImperiumDwgImagemPdf class methodsFor: 'numeros'!
inteiro: i em: st
	i > 9 ifTrue: [self inteiro: i // 10 em: st].
	st nextPut: ('0123456789' at: i \\ 10 + 1)! !

!ImperiumDwgImagemPdf class methodsFor: 'numeros'!
fino: v em: st
	"nove casas, para os coeficientes das letras"
	| k t |
	k := (v * 1.0e9) rounded.
	k < 0 ifTrue: [st nextPut: $-. k := k negated].
	st nextPutAll: (k // 1000000000) printString.
	(k \\ 1000000000) = 0 ifFalse: [
		t := (k \\ 1000000000 + 1000000000) printString.
		st nextPut: $.; nextPutAll: (t copyFrom: 2 to: t size)].
	st nextPut: $ ! !

!ImperiumDwgImagemPdf class methodsFor: 'criacao'!
largura: w altura: h
	"em pontos"

	^self new setLargura: w altura: h! !

!ImperiumDwgImagemPdf methodsFor: 'criacao'!
setLargura: w altura: h
	larguraPt := w. alturaPt := h.
	s := WriteStream on: (String new: 200000).
	objetos := OrderedCollection new. formas := OrderedDictionary new. fotos := OrderedCollection new.
	alfas := OrderedDictionary new. camadas := OrderedDictionary new.
	espessuraReal := false. fina := 0.1. unidade := 1.0. limite := {0. 0. w. h}.
	s nextPutAll: '1 J 1 j '; newLine! !

!ImperiumDwgImagemPdf methodsFor: 'criacao'!
espessuraReal: b
	espessuraReal := b! !

!ImperiumDwgImagemPdf methodsFor: 'criacao'!
fina: e
	"espessura da linha fina, em pontos"
	fina := e! !

!ImperiumDwgImagemPdf methodsFor: 'criacao'!
fundo: rgb
	self corCheia: rgb.
	s nextPutAll: '0 0 '; print: larguraPt; space; print: alturaPt; nextPutAll: ' re f'; newLine! !

!ImperiumDwgImagemPdf methodsFor: 'estado'!
rgb: c
	{(c bitShift: -16) bitAnd: 255. (c bitShift: -8) bitAnd: 255. c bitAnd: 255} do: [:v | self class numero: v / 255.0 em: s]! !

!ImperiumDwgImagemPdf methodsFor: 'estado'!
corCheia: c
	corCheia = c ifTrue: [^self].
	corCheia := c. self rgb: c. s nextPutAll: 'rg '! !

!ImperiumDwgImagemPdf methodsFor: 'estado'!
transparencia: a
	| n |
	alfa = a ifTrue: [^self].
	(alfa isNil and: [a = 1.0]) ifTrue: [^self].
	alfa := a.
	n := alfas at: a ifAbsentPut: [alfas size + 1].
	s nextPutAll: '/A'; print: n; nextPutAll: ' gs '! !

!ImperiumDwgImagemPdf methodsFor: 'estado'!
linha: p
	"cor, espessura e tracejado da pena"
	| e d |
	self transparencia: p alfa.
	corLinha = p cor ifFalse: [corLinha := p cor. self rgb: corLinha. s nextPutAll: 'RG '].
	e := espessuraReal ifTrue: [((p espessura max: 0.05) * 72 / 25.4) max: fina] ifFalse: [fina].
	esp = e ifFalse: [esp := e. self class numero: e em: s. s nextPutAll: 'w '].
	d := p padrao isEmpty ifTrue: [#()] ifFalse: [p padrao collect: [:x | (x * p escala max: 0.1) * unidade]].
	padrao = d ifFalse: [
		padrao := d. s nextPut: $[. d do: [:x | self class numero: x em: s]. s nextPutAll: '] 0 d ']! !

!ImperiumDwgImagemPdf methodsFor: 'estado'!
camada: n
	camadaAtual = n ifTrue: [^self].
	self fechaCamada.
	camadaAtual := n.
	s nextPutAll: '/OC /C'; print: (camadas at: n ifAbsentPut: [camadas size + 1]); nextPutAll: ' BDC '! !

!ImperiumDwgImagemPdf methodsFor: 'estado'!
fechaCamada
	camadaAtual ifNotNil: [s nextPutAll: 'EMC '; newLine. camadaAtual := nil]! !

!ImperiumDwgImagemPdf methodsFor: 'estado'!
esqueceEstado
	corLinha := corCheia := esp := padrao := nil. alfa := alfa isNil ifTrue: [nil] ifFalse: [0]! !

!ImperiumDwgImagemPdf methodsFor: 'desenho'!
recorta: pontos matriz: m faz: umBloco
	"pontos: lista de contornos (lista de pontos), par/ímpar"
	self fechaCamada.
	s nextPutAll: 'q '.
	pontos do: [:l |
		l keysAndValuesDo: [:i :p | self x: p first y: p second matriz: m. s nextPutAll: (i = 1 ifTrue: ['m '] ifFalse: ['l '])].
		s nextPutAll: 'h '].
	s nextPutAll: 'W* n '; newLine.
	umBloco value.
	self fechaCamada.
	s nextPutAll: 'Q '; newLine.
	self esqueceEstado! !

!ImperiumDwgImagemPdf methodsFor: 'desenho'!
x: x y: y matriz: m
	self class numero: (m first * x) + (m third * y) + m fifth em: s.
	self class numero: (m second * x) + (m fourth * y) + (m at: 6) em: s! !

!ImperiumDwgImagemPdf methodsFor: 'desenho'!
caminho: c matriz: m
	| q |
	q := c inicio.
	self x: q first y: q second matriz: m. s nextPutAll: 'm '.
	c passos do: [:p |
		1 to: p size do: [:i | q := p at: i. self x: q first y: q second matriz: m].
		s nextPutAll: (p size = 1 ifTrue: ['l '] ifFalse: ['c '])]! !

!ImperiumDwgImagemPdf methodsFor: 'desenho'!
tracos: lista matriz: m congeladas: cong escalaDoTraco: k
	"k: unidade de tracejado em pontos"
	| lim |
	lim := limite. unidade := k.
	lista do: [:t | | c |
		(cong notNil and: [cong includes: t pena camada asLowercase]) ifFalse: [
			c := ImperiumDwgImagemTraco caixa: t caixa por: m.
			(c notNil and: [c first <= lim third and: [c third >= lim first and: [c second <= lim fourth and: [c fourth >= lim second]]]]) ifTrue: [
				self traco: t matriz: m]]]! !

!ImperiumDwgImagemPdf methodsFor: 'desenho'!
limite: umaCaixa
	limite := umaCaixa! !

!ImperiumDwgImagemPdf methodsFor: 'desenho'!
traco: t matriz: m
	| p d |
	p := t pena. d := t dados.
	t tipo == #grupo ifTrue: [^self grupo: d matriz: m].
	self camada: p camada.
	t tipo == #linha ifTrue: [
		self linha: p.
		d do: [:c | self caminho: c matriz: m. (c passos size > 1 and: [c fechado]) ifTrue: [s nextPutAll: 'h ']].
		s nextPutAll: 'S'; newLine. ^self].
	t tipo == #riscos ifTrue: [
		self linha: p.
		1 to: d size by: 2 do: [:i | | a b |
			a := d at: i. b := d at: i + 1.
			self x: a first y: a second matriz: m. s nextPutAll: 'm '. self x: b first y: b second matriz: m. s nextPutAll: 'l '].
		s nextPutAll: 'S'; newLine. ^self].
	self transparencia: p alfa.
	(t tipo == #cheio or: [t tipo == #uniao]) ifTrue: [
		self corCheia: p cor.
		d do: [:c | self caminho: c matriz: m. s nextPutAll: 'h '].
		s nextPutAll: (t tipo == #cheio ifTrue: ['f*'] ifFalse: ['f']); newLine. ^self].
	t tipo == #letras ifTrue: [self corCheia: p cor. ^self letras: d matriz: m].
	t tipo == #foto ifTrue: [^self foto: d matriz: m]! !

!ImperiumDwgImagemPdf methodsFor: 'desenho'!
grupo: d matriz: m
	"d: {tracos. matriz. recorte. congeladas. fator do tracejado}"
	| antes n lim uni |
	n := ImperiumDwgImagemTraco matriz: m vezes: d second.
	lim := limite. uni := unidade.
	antes := [self tracos: d first matriz: n congeladas: d fourth escalaDoTraco: uni * d fifth].
	d third isNil
		ifTrue: [antes value]
		ifFalse: [ | k |
			k := ImperiumDwgImagemTraco caixa: d third caixa por: m.
			limite := {k first max: lim first. k second max: lim second. k third min: lim third. k fourth min: lim fourth}.
			self recorta: d third contornos matriz: m faz: antes].
	limite := lim. unidade := uni! !

!ImperiumDwgImagemPdf methodsFor: 'desenho'!
letras: d matriz: m
	| f reforca |
	f := d first. reforca := fina > 0.1 and: [f deTraco].
	(reforca and: [corLinha ~= corCheia]) ifTrue: [corLinha := corCheia. self rgb: corLinha. s nextPutAll: 'RG '].
	d second do: [:g | | n nome |
		n := ImperiumDwgImagemTraco matriz: m vezes: (g copyFrom: 2 to: 7).
		nome := formas at: {f numero. g first} ifAbsentPut: [{formas size + 1. f contorno: g first. reforca}].
		s nextPutAll: 'q '.
		1 to: 4 do: [:i | self class fino: (n at: i) em: s].
		self class numero: n fifth em: s. self class numero: (n at: 6) em: s.
		s nextPutAll: 'cm /L'; print: nome first; nextPutAll: ' Do Q '].
	s newLine! !

!ImperiumDwgImagemPdf methodsFor: 'desenho'!
foto: d matriz: m
	| n i |
	i := fotos indexOf: d first.
	i = 0 ifTrue: [fotos add: d first. i := fotos size].
	n := ImperiumDwgImagemTraco matriz: m vezes: d second.
	s nextPutAll: 'q '.
	1 to: 6 do: [:k | self class numero: (n at: k) em: s].
	s nextPutAll: 'cm /F'; print: i; nextPutAll: ' Do Q'; newLine! !

!ImperiumDwgImagemPdf methodsFor: 'arquivo'!
utf16: umTexto
	^String streamContents: [:o |
		o nextPutAll: '<FEFF'.
		umTexto do: [:c | o nextPutAll: ((c codePoint min: 65535) printStringBase: 16 length: 4 padded: true)].
		o nextPut: $>]! !

!ImperiumDwgImagemPdf methodsFor: 'arquivo'!
fluxo: dados dicionario: texto comprime: c
	"objeto com fluxo de bytes"
	| b z |
	b := dados asByteArray.
	(c and: [b size > 200]) ifTrue: [
		z := ZLibWriteStream on: (ByteArray new: b size // 3 + 1000).
		z nextPutAll: b; close.
		b := z encodedStream contents asByteArray].
	^{('<< ' , texto , (c & (z notNil) ifTrue: [' /Filter /FlateDecode'] ifFalse: ['']) , ' /Length ' , b size printString , ' >>' , String newLineString , 'stream' , String newLineString) asByteArray. b. (String newLineString , 'endstream') asByteArray}! !

!ImperiumDwgImagemPdf methodsFor: 'arquivo'!
bytes: comprime
	"o PDF pronto. Objetos: 1 catálogo, 2 páginas, 3 página, 4 conteúdo, 5 em diante camadas, letras e fotos"
	| objs n nc nl nf out posicoes xref w |
	self fechaCamada.
	objs := OrderedCollection new.
	nc := 5. nl := nc + camadas size. nf := nl + formas size.
	n := [:prefixo :quantos :primeiro | String streamContents: [:o |
		1 to: quantos do: [:i | o nextPut: $/; nextPutAll: prefixo; print: i; space; print: primeiro + i - 1; nextPutAll: ' 0 R ']]].
	w := String streamContents: [:o | nc to: nl - 1 do: [:i | o print: i; nextPutAll: ' 0 R ']].
	objs add: '<< /Type /Catalog /Pages 2 0 R' , (camadas isEmpty ifTrue: [''] ifFalse: [' /OCProperties << /OCGs [ ' , w , '] /D << /Order [ ' , w , '] /ON [ ' , w , '] >> >>']) , ' >>'.
	objs add: '<< /Type /Pages /Kids [3 0 R] /Count 1 >>'.
	objs add: '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 ' , larguraPt printString , ' ' , alturaPt printString , '] /Contents 4 0 R /Resources << /ProcSet [/PDF /ImageC]'
		, ' /Properties << ' , (n value: 'C' value: camadas size value: nc) , '>> /XObject << ' , (n value: 'L' value: formas size value: nl) , (n value: 'F' value: fotos size value: nf) , '>> /ExtGState << '
		, (String streamContents: [:o | alfas keysAndValuesDo: [:a :i | o nextPutAll: '/A'; print: i; nextPutAll: ' << /ca '. self class numero: a em: o. o nextPutAll: '/CA '. self class numero: a em: o. o nextPutAll: '>> ']]) , '>> >> >>'.
	objs add: (self fluxo: s contents dicionario: '' comprime: comprime).
	camadas keysDo: [:k | objs add: '<< /Type /OCG /Name ' , (self utf16: k) , ' >>'].
	formas do: [:f | | c |
		c := f second second.
		objs add: (self fluxo: (f third ifTrue: ['0 w ' , f second first allButLast , 'B'] ifFalse: [f second first]) dicionario: '/Type /XObject /Subtype /Form /BBox [' , (c first - 10) printString , ' ' , (c second - 10) printString , ' ' , (c third + 10) printString , ' ' , (c fourth + 10) printString , ']' comprime: comprime)].
	fotos do: [:f | objs add: (self fluxo: f second dicionario: f first comprime: f third)].
	out := WriteStream on: (ByteArray new: s position + 20000).
	posicoes := OrderedCollection new.
	out nextPutAll: ('%PDF-1.5' , String newLineString) asByteArray; nextPutAll: #[37 226 227 207 211 10].
	objs keysAndValuesDo: [:i :o |
		posicoes add: out position.
		out nextPutAll: (i printString , ' 0 obj' , String newLineString) asByteArray.
		o isString ifTrue: [out nextPutAll: o asByteArray] ifFalse: [o do: [:b | out nextPutAll: b]].
		out nextPutAll: (String newLineString , 'endobj' , String newLineString) asByteArray].
	xref := out position.
	out nextPutAll: ('xref' , String newLineString , '0 ' , (objs size + 1) printString , String newLineString , '0000000000 65535 f ' , String newLineString) asByteArray.
	posicoes do: [:p | out nextPutAll: ((p printString padded: #left to: 10 with: $0) , ' 00000 n ' , String newLineString) asByteArray].
	out nextPutAll: ('trailer << /Size ' , (objs size + 1) printString , ' /Root 1 0 R >>' , String newLineString , 'startxref' , String newLineString , xref printString , String newLineString , '%%EOF' , String newLineString) asByteArray.
	^out contents! !
