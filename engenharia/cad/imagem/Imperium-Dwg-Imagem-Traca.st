'Imperium-Dwg-Imagem-Traca: percorre as entidades de um DXF e devolve o que se desenha (traço, preenchimento, letra), com cor, camada e tipo de linha resolvidos; MTEXT com formatação, hachura por padrão e gráfico proxy. 26/12/2026.'!

Object subclass: #ImperiumDwgImagemRecorte
	instanceVariableNames: 'contornos'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!
ImperiumDwgImagemRecorte comment: 'Contornos (listas de pontos) que limitam um grupo: moldura de viewport, recorte de bloco (XCLIP). Regra par/ímpar.'!

Object subclass: #ImperiumDwgImagemTraca
	instanceVariableNames: 'doc tracos camadas frente fundo mono tiposDeLinha escalaGeral modoDoPonto tamanhoDoPonto fora janela filtros doModel recortes caixaDosProxies'
	classVariableNames: 'Paleta Metodos'
	poolDictionaries: ''
	category: 'Imperium-Cad'!
ImperiumDwgImagemTraca comment: 'tracosDe: espaco (nome) -> lista de ImperiumDwgImagemTraco na ordem de desenho. fora = tipos que não foram desenhados e quantos.'!

Object subclass: #ImperiumDwgImagemMtexto
	instanceVariableNames: 'traca pena texto altura largura anexo espaco origem ux uy fator inclinacao fonte simples itens linhas estado mascara'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!
ImperiumDwgImagemMtexto comment: 'Diagrama um MTEXT: quebra na largura, alinhamento, altura, cor, fonte, largura e inclinação por trecho, sublinhado, fração, recuo de parágrafo e máscara de fundo.'!

Object subclass: #ImperiumDwgImagemProxy
	instanceVariableNames: 'traca doc b pos mae cor corVerdadeira camada espessura cheio matrizes'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!
ImperiumDwgImagemProxy comment: 'Gráfico proxy (códigos 160/92 e 310): o desenho que o programa de origem deixou gravado para objetos do Civil 3D e de outros aplicativos.'!

!ImperiumDwgImagemRecorte class methodsFor: 'criacao'!
contornos: l
	^self new setContornos: l! !

!ImperiumDwgImagemRecorte methodsFor: 'acesso'!
setContornos: l
	contornos := l! !

!ImperiumDwgImagemRecorte methodsFor: 'acesso'!
contornos
	^contornos! !

!ImperiumDwgImagemRecorte methodsFor: 'acesso'!
caixa
	^ImperiumDxfGeo caixa: contornos first! !

"======================== preparo ========================"!

!ImperiumDwgImagemTraca class methodsFor: 'tabelas'!
paleta
	"RGB das 256 cores do AutoCAD (ACI)"
	^Paleta ifNil: [Paleta := #(0 16711680 16776960 65280 65535 255 16711935 16777215 8421504 12632256 16711680 16744319 10813440 10834514 8323072 8339263 4980736 4990502 2490368 2495251 16727808 16752511 10823936 10839890 8331008 8343359 4985600 4992806 2492672 2496275 16744192 16760703 10834432 10845266 8339200 8347455 4990464 4995366 2495232 2497555 16760576 16768895 10845184 10850642 8347392 8351551 4995328 4997670 2497536 2498835 16776960 16777087 10855680 10855762 8355584 8355647 5000192 5000230 2500096 2500115 12582656 14679935 8168704 9545042 6258432 7307071 3755008 4344870 1844736 2172435 8388352 12582783 5416192 8168786 4161280 6258495 2509824 3755046 1254912 1844755 4194048 10485631 2729216 6792530 2064128 5209919 1264640 3099686 599552 1517075 65280 8388479 42240 5416274 32512 4161343 19456 2509862 9728 1254931 65343 8388511 42281 5416295 32543 4161359 19475 2509871 9737 1267735 65407 8388543 42322 5416316 32575 4161375 19494 2509881 9747 1267740 65471 8388575 42364 5416337 32607 4161391 19513 2509890 9756 1267800 65535 8388607 42405 5416357 32639 4161407 19532 2509900 9766 1267800 49151 8380415 31909 5411237 24447 4157311 14668 2507390 7206 1267800 32767 8372223 21157 5405861 16255 4153215 9804 2505086 4902 1252440 16383 8364031 10661 5400485 8063 4149119 4940 2502526 2342 1251160 255 8355839 165 5395109 127 4145023 76 2500222 38 1250136 4129023 10452991 2687141 6771365 2031743 5193599 1245260 3090046 589862 1512280 8323327 12550143 5374117 8147621 4128895 6242175 2490444 3745406 1245222 1839960 12517631 14647295 8126629 9523877 6226047 7290751 3735628 4335180 1835046 5772120 16711935 16744447 10813605 10834597 8323199 8339327 4980812 4990540 2490406 5772120 16711871 16744415 10813564 10834577 8323167 8339311 4980793 4990530 2490396 5772120 16711807 16744383 10813522 10834556 8323135 8339295 4980774 4990521 2490387 5772060 16711743 16744351 10813481 10834535 8323103 8339279 4980755 4990511 2490377 5772055 0 6645093 6710886 10066329 13421772 16777215)]! !

!ImperiumDwgImagemTraca class methodsFor: 'tabelas'!
metodos
	^Metodos ifNil: [
		Metodos := Dictionary new.
		#(#('POINT' ponto:pena:) #('HATCH' hachura:pena:) #('MPOLYGON' poligonoMultiplo:pena:) #('WIPEOUT' mascara:pena:) #('MTEXT' mtexto:pena:)
			#('IMAGE' imagem:pena:) #('OLE2FRAME' ole:pena:) #('XLINE' semFim:pena:) #('RAY' semFim:pena:) #('TEXT' textoDe:pena:) #('ATTRIB' textoDe:pena:) #('ATTDEF' textoDe:pena:)
			#('LINE' curva:pena:) #('CIRCLE' curva:pena:) #('ARC' curva:pena:) #('ELLIPSE' curva:pena:) #('SPLINE' curva:pena:) #('LWPOLYLINE' polilinha:pena:) #('POLYLINE' polilinha:pena:)
			#('SOLID' solido:pena:) #('TRACE' solido:pena:) #('3DFACE' face:pena:) #('LEADER' chamada:pena:) #('MULTILEADER' chamadaMultipla:pena:) #('MLEADER' chamadaMultipla:pena:)
			#('MLINE' linhaMultipla:pena:) #('ACAD_TABLE' tabela:pena:))
				do: [:p | Metodos at: p first put: p second].
		Metodos]! !

!ImperiumDwgImagemTraca class methodsFor: 'criacao'!
doc: d
	^self new setDoc: d! !

!ImperiumDwgImagemTraca methodsFor: 'preparo'!
setDoc: d
	doc := d. mono := false. fora := Dictionary new. filtros := {nil. nil}.
	self fundo: 16rFFFFFF! !

!ImperiumDwgImagemTraca methodsFor: 'preparo'!
fundo: rgb
	fundo := rgb. frente := rgb = 0 ifTrue: [16rFFFFFF] ifFalse: [0]! !

!ImperiumDwgImagemTraca methodsFor: 'preparo'!
corDoFundo
	^fundo! !

!ImperiumDwgImagemTraca methodsFor: 'preparo'!
mono: b
	mono := b! !

!ImperiumDwgImagemTraca methodsFor: 'preparo'!
janela: j
	janela := j! !

!ImperiumDwgImagemTraca methodsFor: 'preparo'!
janela
	^janela! !

!ImperiumDwgImagemTraca methodsFor: 'preparo'!
so: padrao menos: outro
	"filtros de camada (ImperiumDwgTextosPadrao ou nil)"
	filtros := {padrao. outro}! !

!ImperiumDwgImagemTraca methodsFor: 'preparo'!
prepara
	camadas := Dictionary new.
	tiposDeLinha := Dictionary new.
	escalaGeral := doc cab: 'LTSCALE' senao: 1.0.
	modoDoPonto := doc cab: 'PDMODE' senao: 0. tamanhoDoPonto := doc cab: 'PDSIZE' senao: 1.0.
	tamanhoDoPonto <= 0 ifTrue: [tamanhoDoPonto := 1.0].
	(doc tabela: 'LTYPE') do: [:t | tiposDeLinha at: (t em: 2 senao: '') asLowercase put: (self padraoDe: t)].
	doc camadas do: [:c | | p x |
		p := ImperiumDwgImagemPena cor: (self contraste: (c corVerdadeira ifNil: [self corAci: c cor])) camada: c nome.
		p espessura: (c espessura < 0 ifTrue: [0.25] ifFalse: [c espessura / 100.0]); padrao: (tiposDeLinha at: c tipoDeLinha asLowercase ifAbsent: [#()]).
		x := (c xdata: 'AcCmTransparency') detect: [:a | a key = 1071] ifNone: [nil].
		(x notNil and: [x value ~= 0]) ifTrue: [p alfa: (x value bitAnd: 255) / 255.0].
		p congelada: c congelada.
		p visivel: (c ligada and: [c congelada not and: [
			(filtros first isNil or: [filtros first casaEm: c nome]) and: [filtros second isNil or: [(filtros second casaEm: c nome) not]]]]).
		camadas at: c nome asLowercase put: p]! !

!ImperiumDwgImagemTraca methodsFor: 'preparo'!
padraoDe: t
	"traço, vão, traço… (tamanhos positivos); vazio = contínua. Tipo com texto ou símbolo sai contínuo, como no ezdxf"
	| l total soma r |
	(t em: 340) ifNotNil: [^#()].
	total := t em: 40 senao: 0.0.
	l := OrderedCollection new.
	(t todos: 49) do: [:v | (l notEmpty and: [l last sign = v sign]) ifTrue: [l at: l size put: l last + v] ifFalse: [l add: v]].
	(l size < 2 or: [total <= 0.0]) ifTrue: [^#()].
	soma := l inject: 0.0 into: [:a :v | a + v abs].
	total > soma ifTrue: [l add: soma - total].
	l first < 0 ifTrue: [r := l removeFirst. l last < 0 ifTrue: [l at: l size put: l last + r] ifFalse: [l add: r]].
	l size odd ifTrue: [l size = 1 ifTrue: [^#()]. l removeLast].
	^(l collect: [:v | v abs]) asArray! !

!ImperiumDwgImagemTraca methodsFor: 'preparo'!
corAci: n
	^(n = 7 or: [(n between: 1 and: 255) not]) ifTrue: [frente] ifFalse: [self class paleta at: n + 1]! !

!ImperiumDwgImagemTraca methodsFor: 'preparo'!
contraste: rgb
	"branco no papel branco vira preto; mono: tudo na cor de contraste"
	mono ifTrue: [^frente].
	^(rgb = fundo and: [fundo = 16rFFFFFF]) ifTrue: [frente] ifFalse: [rgb]! !

!ImperiumDwgImagemTraca methodsFor: 'preparo'!
penaDe: e pai: p
	"aparência da entidade; p = pena do bloco ou da cota que a contém, ou nil"
	| n lay r aci v |
	n := e camada.
	(p notNil and: [n = '0']) ifTrue: [n := p camada].
	lay := camadas at: n asLowercase ifAbsent: [ImperiumDwgImagemPena cor: frente camada: n].
	r := lay copy camada: n.
	(p notNil and: [e camada = '0']) ifTrue: [r visivel: p visivel].
	aci := e cor.
	r cor: ((e corVerdadeira) ifNotNil: [:t | self contraste: t]
		ifNil: [aci = 256 ifTrue: [lay cor] ifFalse: [aci = 0
			ifTrue: [p isNil ifTrue: [frente] ifFalse: [p cor]] ifFalse: [self contraste: (self corAci: aci)]]]).
	v := e em: 440.
	(v notNil and: [v ~= 0]) ifTrue: [r alfa: (v = 16r1000000 ifTrue: [p isNil ifTrue: [1.0] ifFalse: [p alfa]] ifFalse: [(v bitAnd: 255) / 255.0])].
	v := e espessura.
	v = -2 ifTrue: [r espessura: (p isNil ifTrue: [0.25] ifFalse: [p espessura])].
	v = -3 ifTrue: [r espessura: 0.25].
	v >= 0 ifTrue: [r espessura: v / 100.0].
	v := e tipoDeLinha asLowercase.
	v = 'byblock' ifTrue: [r padrao: (p isNil ifTrue: [#()] ifFalse: [p padrao])]
		ifFalse: [v = 'bylayer' ifFalse: [r padrao: (tiposDeLinha at: v ifAbsent: [#()])]].
	r padrao isEmpty ifFalse: [r escala: (e em: 48 senao: 1.0) * escalaGeral].
	e invisivel ifTrue: [r visivel: false].
	^r! !

"======================== percurso ========================"!

!ImperiumDwgImagemTraca methodsFor: 'percurso'!
tracosDe: umEspaco
	"Model ou nome do layout; no layout, as viewports vêm no fim, com o model dentro"
	| lista vps |
	(#('Model' 'model' '') includes: umEspaco) ifTrue: [^self doModel].
	lista := self ordena: (doc espaco: umEspaco) layout: umEspaco.
	vps := self viewportsDe: lista.
	vps isEmpty ifFalse: [self doModel].
	^self colhe: [
		lista do: [:e | self desenha: e pai: nil].
		vps do: [:v | self viewport: v]]! !

!ImperiumDwgImagemTraca methodsFor: 'percurso'!
doModel
	^doModel ifNil: [doModel := self colhe: [(self ordena: doc entidades layout: 'Model') do: [:e | self desenha: e pai: nil]]]! !

!ImperiumDwgImagemTraca methodsFor: 'percurso'!
colhe: umBloco
	| antes r |
	camadas isNil ifTrue: [self prepara].
	antes := tracos. tracos := OrderedCollection new.
	umBloco value.
	r := tracos. tracos := antes.
	^r! !

!ImperiumDwgImagemTraca methodsFor: 'percurso'!
ordena: lista layout: umNome
	"ordem de desenho gravada (DRAWORDER, objeto SORTENTSTABLE); sem ela, a do arquivo"
	| lay dono t mapa ultimo chave |
	lay := doc layout: umNome. lay isNil ifTrue: [^lista].
	dono := lay na: 'AcDbLayout' em: 330 senao: ''.
	t := (doc objetosDoTipo: 'SORTENTSTABLE') detect: [:o | (o na: 'AcDbSortentsTable' em: 330 senao: '-') = dono] ifNone: [nil].
	t isNil ifTrue: [^lista].
	mapa := Dictionary new.
	t pares do: [:a |
		a key = 331 ifTrue: [ultimo := a value].
		(a key = 5 and: [ultimo notNil]) ifTrue: [mapa at: ultimo put: a value. ultimo := nil]].
	mapa isEmpty ifTrue: [^lista].
	chave := [:e | | h | h := e handle ifNil: ['0']. h := mapa at: h ifAbsent: [h]. ImperiumDxfTexto hexa: h de: 1 ate: h size].
	^(((lista collect: [:e | (chave value: e) -> e]) asArray) sorted: [:a :b | a key <= b key]) collect: [:a | a value]! !

!ImperiumDwgImagemTraca methodsFor: 'percurso'!
naoDesenhou: umTipo
	fora at: umTipo put: (fora at: umTipo ifAbsent: [0]) + 1! !

!ImperiumDwgImagemTraca methodsFor: 'percurso'!
fora
	"lista de tipo -> quantidade do que não se desenhou (camada desligada não conta)"
	^fora associations asSortedCollection: [:a :b | a value >= b value]! !

!ImperiumDwgImagemTraca methodsFor: 'percurso'!
desenha: e pai: p
	| t pena m |
	t := e tipoCru.
	t = 'VIEWPORT' ifTrue: [^self].
	pena := self penaDe: e pai: p.
	t = 'INSERT' ifTrue: [^self protege: t em: [self insere: e pena: pena]].
	pena visivel ifFalse: [^self].
	(t includesSubString: 'DIMENSION') ifTrue: [^self protege: t em: [self cota: e pena: pena]].
	m := self class metodos at: t ifAbsent: [nil].
	self protege: t em: [
		m isNil ifTrue: [self proxy: e pena: pena] ifFalse: [self perform: m with: e with: pena]]! !

!ImperiumDwgImagemTraca methodsFor: 'percurso'!
protege: t em: umBloco
	"um objeto estragado não derruba a imagem: sai na lista dos não desenhados"
	umBloco on: Error do: [:x | self naoDesenhou: t , ' (erro: ' , (x messageText ifNil: [x class name]) asString , ')'. x return]! !

!ImperiumDwgImagemTraca methodsFor: 'percurso'!
insere: e pena: pena
	| b clipe antes meus |
	e invisivel ifTrue: [^self].
	pena congelada ifTrue: [^self].
	b := doc bloco: e nome.
	b isNil ifTrue: [^self naoDesenhou: 'INSERT sem definição'].
	b xref ifTrue: [self naoDesenhou: 'xref ' , b nome].
	clipe := self recorteDe: e.
	antes := tracos.
	clipe ifNotNil: [tracos := OrderedCollection new].
	e explode do: [:x | self desenha: x pai: pena].
	clipe ifNotNil: [
		meus := tracos. tracos := antes.
		self poe: #grupo pena: pena dados: {meus. #(1.0 0.0 0.0 1.0 0.0 0.0). clipe. #(). 1.0}.
		((doc cab: 'XCLIPFRAME' senao: 2) > 0 and: [pena visivel]) ifTrue: [self linhas: {ImperiumDxfCaminho pontos: clipe contornos last fechado: true} pena: pena]].
	e atributos do: [:a | ((a em: 70 senao: 0) bitAnd: 1) = 0 ifTrue: [self desenha: a pai: pena]]! !

!ImperiumDwgImagemTraca methodsFor: 'percurso'!
recortes
	"handle do INSERT -> SPATIAL_FILTER ligado (XCLIP)"
	recortes ifNil: [
		recortes := Dictionary new.
		(doc objetosDoTipo: 'SPATIAL_FILTER') do: [:f | | d |
			(f em: 71 senao: 0) = 1 ifTrue: [
				d := f. 3 timesRepeat: [d := (d isNil or: [d dono isNil]) ifTrue: [nil] ifFalse: [(d class inheritsFrom: ImperiumDxfRegistro) | (d class == ImperiumDxfRegistro) ifTrue: [doc handle: d dono] ifFalse: [nil]]].
				d ifNotNil: [recortes at: d handle put: f]]]].
	^recortes! !

!ImperiumDwgImagemTraca methodsFor: 'percurso'!
recorteDe: e
	| f v m ps k inv |
	self recortes isEmpty ifTrue: [^nil].
	f := self recortes at: e handle ifAbsent: [^nil].
	v := f todos: 40. v size < 24 ifTrue: [^nil].
	v := v copyFrom: v size - 23 to: v size - 12.
	m := e matrizDoBloco.
	ps := [:l | | q |
		q := l collect: [:p | {((v at: 1) * p first) + ((v at: 2) * p second) + (v at: 4). ((v at: 5) * p first) + ((v at: 6) * p second) + (v at: 8). 0.0}].
		q size = 2 ifTrue: [k := ImperiumDxfGeo caixa: q. q := {{k first. k second. 0.0}. {k third. k second. 0.0}. {k third. k fourth. 0.0}. {k first. k fourth. 0.0}}].
		q collect: [:p | m ponto: p]].
	inv := self invertidoDe: f.
	^ImperiumDwgImagemRecorte contornos: (inv isNil ifTrue: [{ps value: (f pontosCrus: 10)}] ifFalse: [
		k := e caixa.
		{{{k first. k second}. {k third. k second}. {k third. k fourth}. {k first. k fourth}}. ps value: inv}])! !

!ImperiumDwgImagemTraca methodsFor: 'percurso'!
invertidoDe: f
	"pontos do recorte ao contrário (XRECORD ACAD_INVERTEDCLIP_ROUNDTRIP do filtro), ou nil"
	(doc objetosDoTipo: 'XRECORD') do: [:x | | dentro r d |
		d := x dono. 2 timesRepeat: [d := d ifNotNil: [d = f handle ifTrue: [d] ifFalse: [(doc handle: d) ifNotNil: [:o | o dono]]]].
		d = f handle ifTrue: [
			dentro := false. r := OrderedCollection new.
			x pares do: [:a |
				a key = 102 ifTrue: [dentro := a value = '{ACAD_INVERTEDCLIP_ROUNDTRIP'].
				dentro ifTrue: [a key = 10 ifTrue: [r add: {a value. 0.0. 0.0}]. a key = 20 ifTrue: [r last at: 2 put: a value]]].
			r isEmpty ifFalse: [^r]]].
	^nil! !

!ImperiumDwgImagemTraca methodsFor: 'percurso'!
cota: e pena: pena
	"o desenho gravado na cota; o que está na camada 0 ou com cor por bloco segue a cota"
	| l |
	l := e desenhoDaCota.
	l isEmpty ifTrue: [^self naoDesenhou: 'DIMENSION sem desenho gravado'].
	l do: [:x | self desenha: x pai: pena]! !

!ImperiumDwgImagemTraca methodsFor: 'percurso'!
tabela: e pena: pena
	"ACAD_TABLE: o bloco *T com o desenho da tabela"
	| b m o d |
	b := doc bloco: e nome. b isNil ifTrue: [^self naoDesenhou: 'ACAD_TABLE'].
	o := e pontoCru: 10. d := (e pontoCru: 11) ifNil: [{1.0. 0.0. 0.0}].
	m := ImperiumDxfMatriz x: d y: {d second negated. d first. 0.0} z: {0.0. 0.0. 1.0} origem: o.
	e matriz ifNotNil: [:k | m := k vezes: m].
	b entidades do: [:x | self desenha: (x sob: m pai: nil) pai: pena]! !

"---------------- viewports"!

!ImperiumDwgImagemTraca methodsFor: 'viewports'!
viewportsDe: lista
	"ligadas e vistas de cima, sem a da própria folha (a primeira, de situação 1)"
	| r |
	r := (lista select: [:e | e tipo = 'VIEWPORT' and: [e invisivel not and: [(e em: 68 senao: ((e em: 69 senao: 1) > 1 ifTrue: [2] ifFalse: [0])) > 0]]]) asArray.
	r := r sorted: [:a :b | (a em: 68 senao: 1) <= (b em: 68 senao: 1)].
	(r notEmpty and: [(r first em: 68 senao: 1) = 1]) ifTrue: [r := r copyFrom: 2 to: r size].
	^r select: [:e | | d | d := e pontoCru: 16.
		(d isNil or: [(ImperiumDxfGeo unitario: d) third > 0.999999999]) ifTrue: [true] ifFalse: [self naoDesenhou: 'VIEWPORT que não é vista de cima'. false]]! !

!ImperiumDwgImagemTraca methodsFor: 'viewports'!
viewport: v
	| k ang c a s alvo cong borda pena o |
	(v em: 45 senao: 0.0) abs < 1.0e-12 ifTrue: [^self].
	k := (v em: 41 senao: 0.0) / (v em: 45).
	ang := ImperiumDxfGeo radianos: (v em: 51 senao: 0.0).
	c := v pontoCru: 10. o := (v pontoCru: 12) ifNil: [{0.0. 0.0. 0.0}]. alvo := (v pontoCru: 17) ifNil: [{0.0. 0.0. 0.0}].
	a := ang cos * k. s := ang sin * k.
	borda := v pontos.
	((v em: 340) notNil and: [((v em: 90 senao: 0) bitAnd: 65536) ~= 0]) ifTrue: [
		(doc handle: (v em: 340)) ifNotNil: [:x | x caminhos isEmpty ifFalse: [borda := x caminhos first achata: 0.1]]].
	cong := Set new.
	(v todos: 331) , (v todos: 341) do: [:h | (doc handle: h) ifNotNil: [:x | cong add: x nome asLowercase]].
	pena := ImperiumDwgImagemPena cor: frente camada: v camada.
	self poe: #grupo pena: pena dados: {self doModel.
		{a. s. s negated. a. c first - (o first * k) - (alvo first * a) + (alvo second * s). c second - (o second * k) - (alvo first * s) - (alvo second * a)}.
		ImperiumDwgImagemRecorte contornos: {borda}. cong. 1.0}! !

"======================== traços ========================"!

!ImperiumDwgImagemTraca methodsFor: 'tracos'!
poe: tipo pena: p dados: d
	tracos addLast: (ImperiumDwgImagemTraco tipo: tipo pena: p dados: d)! !

!ImperiumDwgImagemTraca methodsFor: 'tracos'!
linhas: caminhos pena: p
	| l |
	l := caminhos reject: [:c | c vazio].
	l isEmpty ifFalse: [self poe: #linha pena: p dados: l]! !

!ImperiumDwgImagemTraca methodsFor: 'tracos'!
cheio: caminhos pena: p
	| l |
	l := caminhos reject: [:c | c passos size < 2 and: [c temCurva not]].
	l isEmpty ifFalse: [self poe: #cheio pena: p dados: l]! !

!ImperiumDwgImagemTraca methodsFor: 'tracos'!
poligono: pontos pena: p
	pontos size > 2 ifTrue: [self cheio: {ImperiumDxfCaminho pontos: pontos fechado: true} pena: p]! !

!ImperiumDwgImagemTraca methodsFor: 'tracos'!
riscos: pontos pena: p
	"pontos dois a dois, sempre contínuos"
	pontos isEmpty ifFalse: [self poe: #riscos pena: p continua dados: pontos]! !

!ImperiumDwgImagemTraca methodsFor: 'tracos'!
letras: t fonte: f em: o x: x y: y pena: p
	"x e y: vetores de uma unidade da fonte na linha de base e para cima"
	| av bs r |
	av := 0. bs := f linhaDeBase. r := OrderedCollection new.
	t do: [:c | | g |
		g := f letra: c.
		(f contorno: g first) ifNotNil: [
			r add: {g first. x first. x second. y first. y second. o first + (x first * av) - (y first * bs). o second + (x second * av) - (y second * bs)}].
		av := av + g second].
	r isEmpty ifFalse: [self poe: #letras pena: p dados: {f. r}]! !

"---------------- entidades"!

!ImperiumDwgImagemTraca methodsFor: 'entidades'!
curva: e pena: p
	"SPLINE só com pontos de ajuste: curva que passa por eles"
	(e tipoCru = 'SPLINE' and: [(e pontoCru: 10) isNil and: [e pontos size > 2]]) ifTrue: [^self linhas: {ImperiumDxfCaminho interpola: e pontos asArray} pena: p].
	self linhas: e caminhos pena: p! !

!ImperiumDwgImagemTraca methodsFor: 'entidades'!
semFim: e pena: p
	"XLINE e RAY: 20 unidades, como o ezdxf"
	| a d k |
	a := e wcs: (e pontoCru: 10). d := e pontoCru: 11.
	d := (e wcs: (ImperiumDxfGeo soma: (e pontoCru: 10) com: d)). d := ImperiumDxfGeo unitario: (ImperiumDxfGeo de: d menos: a).
	k := ImperiumDxfGeo vetor: d vezes: 10.0.
	self linhas: {e tipoCru = 'XLINE'
		ifTrue: [ImperiumDxfCaminho pontos: {ImperiumDxfGeo de: a menos: k. ImperiumDxfGeo soma: a com: k} fechado: false]
		ifFalse: [ImperiumDxfCaminho pontos: {a. ImperiumDxfGeo soma: a com: (ImperiumDxfGeo vetor: k vezes: 2.0)} fechado: false]} pena: p! !

!ImperiumDwgImagemTraca methodsFor: 'entidades'!
ponto: e pena: p
	| c r modo l q |
	p camada asLowercase = 'defpoints' ifTrue: [^self].
	c := e pontos first. r := tamanhoDoPonto / 2.0. modo := modoDoPonto bitAnd: 7. l := OrderedCollection new.
	q := [:dx :dy | {c first + dx. c second + dy. 0.0}].
	modo = 0 ifTrue: [l add: c; add: c].
	modo = 2 ifTrue: [l add: (q value: r * -2 value: 0); add: (q value: r * 2 value: 0); add: (q value: 0 value: r * -2); add: (q value: 0 value: r * 2)].
	modo = 3 ifTrue: [l add: (q value: r * -2 value: r * -2); add: (q value: r * 2 value: r * 2); add: (q value: r * -2 value: r * 2); add: (q value: r * 2 value: r * -2)].
	modo = 4 ifTrue: [l add: c; add: (q value: 0 value: r)].
	(modoDoPonto bitAnd: 64) = 64 ifTrue: [ | k |
		k := {q value: r negated value: r negated. q value: r value: r negated. q value: r value: r. q value: r negated value: r}.
		1 to: 4 do: [:i | l add: (k at: i); add: (k at: i \\ 4 + 1)]].
	self riscos: l pena: p.
	(modoDoPonto bitAnd: 32) = 32 ifTrue: [
		self linhas: {ImperiumDxfCaminho elipse: c u: {r. 0.0. 0.0} v: {0.0. r. 0.0} de: 0.0 ate: Float pi * 2.0} pena: p]! !

!ImperiumDwgImagemTraca methodsFor: 'entidades'!
solido: e pena: p
	self poligono: e pontos pena: p! !

!ImperiumDwgImagemTraca methodsFor: 'entidades'!
mascara: e pena: p
	self poligono: e pontos pena: (p copy cor: fundo; fundo: true; alfa: 1.0)! !

!ImperiumDwgImagemTraca methodsFor: 'entidades'!
face: e pena: p
	"3DFACE: só as arestas visíveis (bits do código 70)"
	| q m l |
	q := #(10 11 12 13) collect: [:c | e wcs: ((e pontoCru: c) ifNil: [e pontoCru: 12])].
	m := e em: 70 senao: 0. l := OrderedCollection new.
	1 to: 4 do: [:i | (m bitAnd: (1 bitShift: i - 1)) = 0 ifTrue: [l add: (q at: i); add: (q at: i \\ 4 + 1)]].
	self riscos: l pena: p! !

!ImperiumDwgImagemTraca methodsFor: 'entidades'!
ole: e pena: p
	| a b |
	a := e pontoCru: 10. b := e pontoCru: 11.
	self poligono: {a. {b first. a second. 0.0}. b. {a first. b second. 0.0}} pena: (p comCor: (mono ifTrue: [frente] ifFalse: [16r89ADBA]))! !

!ImperiumDwgImagemTraca methodsFor: 'entidades'!
polilinha: e pena: p
	| w |
	e malha ifTrue: [^self malha: e pena: p].
	w := e tipoCru = 'LWPOLYLINE'
		ifTrue: [e larguraMaxima]
		ifFalse: [e polilinha3d ifTrue: [0.0] ifFalse: [e vertices inject: ((e em: 40 senao: 0.0) max: (e em: 41 senao: 0.0)) into: [:a :v | (a max: (v em: 40 senao: 0.0)) max: (v em: 41 senao: 0.0)]]].
	w > 0.0 ifTrue: [^self faixa: e pena: p].
	self linhas: e caminhos pena: p! !

!ImperiumDwgImagemTraca methodsFor: 'entidades'!
malha: e pena: p
	"POLYLINE de faces ou de malha: as arestas"
	| vs l m n q |
	l := OrderedCollection new.
	((e em: 70 senao: 0) bitAnd: 64) = 64
		ifTrue: [
			vs := OrderedCollection new.
			e filhos do: [:v | | f |
				f := v em: 70 senao: 0.
				((f bitAnd: 64) = 64 or: [(f bitAnd: 128) = 0])
					ifTrue: [vs add: (e wcs: (v pontoCru: 10))]
					ifFalse: [
						q := (#(71 72 73 74) collect: [:c | v em: c senao: 0]) reject: [:i | i = 0].
						1 to: q size do: [:i | (q at: i) > 0 ifTrue: [l add: (vs at: (q at: i)); add: (vs at: (q at: i \\ q size + 1) abs)]]]]]
		ifFalse: [
			vs := (e filhos collect: [:v | e wcs: (v pontoCru: 10)]) asArray. m := e em: 71 senao: 0. n := e em: 72 senao: 0.
			1 to: m do: [:i | 1 to: n do: [:j |
				j < n ifTrue: [l add: (vs at: i - 1 * n + j); add: (vs at: i - 1 * n + j + 1)].
				i < m ifTrue: [l add: (vs at: i - 1 * n + j); add: (vs at: i * n + j)]]]].
	self riscos: l pena: p! !

!ImperiumDwgImagemTraca methodsFor: 'entidades'!
largurasDe: e
	"{início. fim} de cada trecho, na ordem dos vértices"
	| w0 r |
	e tipoCru = 'POLYLINE' ifTrue: [
		w0 := {e em: 40 senao: 0.0. e em: 41 senao: 0.0}.
		^(e vertices collect: [:v | {v em: 40 senao: w0 first. v em: 41 senao: w0 second}]) asArray].
	w0 := e em: 43 senao: 0.0.
	r := OrderedCollection new.
	e pares do: [:a |
		a key = 10 ifTrue: [r add: {w0. w0} copy].
		(r notEmpty and: [a key = 40]) ifTrue: [r last at: 1 put: a value].
		(r notEmpty and: [a key = 41]) ifTrue: [r last at: 2 put: a value]].
	^r asArray! !

!ImperiumDwgImagemTraca methodsFor: 'entidades'!
faixa: e pena: p
	"polilinha com largura: um quadrilátero por trecho reto, com meia-esquadria na emenda; arco em pedaços"
	| ps bs ws m est n fechada seg |
	ps := e pontosNoOcs. bs := e bulgesCrus. ws := self largurasDe: e. m := e base. fechada := e fechada.
	ps isEmpty ifTrue: [^self].
	est := OrderedCollection new.
	n := fechada ifTrue: [ps size] ifFalse: [ps size - 1].
	1 to: n do: [:i | | a b k w |
		a := ps at: i. b := ps at: i \\ ps size + 1. k := bs at: i. w := ws at: i.
		(ImperiumDxfGeo distancia: a ate: b) > 1.0e-9 ifTrue: [
			k abs < 1.0e-6
				ifTrue: [est add: {a. b. w first. w second}]
				ifFalse: [ | l t |
					l := ((ImperiumDxfCaminho em: a) trecho: k ate: b; yourself).
					l := l achata: (ImperiumDxfGeo distancia: a ate: b) / 500.0.
					t := l size - 1.
					1 to: t do: [:j | est add: {l at: j. l at: j + 1. w first + (w second - w first * (j - 1) / t). w first + (w second - w first * j / t)}]]]].
	est isEmpty ifTrue: [^self].
	seg := est collect: [:t | | d q |
		d := ImperiumDxfGeo unitario: (ImperiumDxfGeo de: t second menos: t first). q := {d second negated. d first. 0.0}.
		{ImperiumDxfGeo soma: t first com: (ImperiumDxfGeo vetor: q vezes: t third / 2.0). ImperiumDxfGeo soma: t second com: (ImperiumDxfGeo vetor: q vezes: t fourth / 2.0).
			ImperiumDxfGeo de: t first menos: (ImperiumDxfGeo vetor: q vezes: t third / 2.0). ImperiumDxfGeo de: t second menos: (ImperiumDxfGeo vetor: q vezes: t fourth / 2.0)}].
	1 to: est size do: [:i | | j a b c d |
		j := i < est size ifTrue: [i + 1] ifFalse: [fechada ifTrue: [1] ifFalse: [0]].
		(j > 0 and: [j ~= i]) ifTrue: [
			a := seg at: i. b := seg at: j.
			c := self cruza: a first com: a second e: b first com: b second.
			d := self cruza: a third com: a fourth e: b third com: b fourth.
			c ifNotNil: [a at: 2 put: c. b at: 1 put: c].
			d ifNotNil: [a at: 4 put: d. b at: 3 put: d]]].
	self poe: #uniao pena: p dados: (seg collect: [:q | ImperiumDxfCaminho pontos: ({q first. q third. q fourth. q second} collect: [:x | m ponto: x]) fechado: true])! !

!ImperiumDwgImagemTraca methodsFor: 'entidades'!
cruza: a com: b e: c com: d
	"encontro das retas ab e cd; nil se quase paralelas (1,8 grau) ou sem comprimento"
	| ux uy vx vy den t lu lv |
	ux := b first - a first. uy := b second - a second. vx := d first - c first. vy := d second - c second.
	lu := (ux * ux + (uy * uy)) sqrt. lv := (vx * vx + (vy * vy)) sqrt.
	den := (ux * vy) - (uy * vx).
	(lu = 0.0 or: [lv = 0.0 or: [den abs / (lu * lv) < 0.031415]]) ifTrue: [^nil].
	t := ((c first - a first) * vy - ((c second - a second) * vx)) / den.
	^{a first + (ux * t). a second + (uy * t). a third}! !

!ImperiumDwgImagemTraca methodsFor: 'entidades'!
imagem: e pena: p
	"moldura e, com o arquivo no lugar, a foto; sem ele, o nome escrito dentro"
	| q o u v t def cam f h w |
	q := e pontosDaImagem.
	def := (e em: 340) ifNotNil: [:x | doc handle: x].
	cam := def isNil ifTrue: [''] ifFalse: [def em: 1 senao: ''].
	o := e pontoCru: 10. u := e pontoCru: 11. v := e pontoCru: 12. t := e pontoCru: 13.
	o := e wcs: o.
	e matriz ifNotNil: [:m | u := m direcao: u. v := m direcao: v].
	u := ImperiumDxfGeo vetor: u vezes: t first. v := ImperiumDxfGeo vetor: v vezes: t second.
	((e em: 70 senao: 1) bitAnd: 1) = 1 ifTrue: [
		f := ImperiumDwgImagemFoto abre: cam perto: doc caminho.
		f isNil
			ifTrue: [
				cam isEmpty ifTrue: [cam := '<sem nome>'].
				f := ImperiumDwgImagemFonte de: 'arial.ttf'.
				w := 0.75 / (f avancoDe: cam). h := (ImperiumDxfGeo tamanho: u) / (ImperiumDxfGeo tamanho: v).
				self letras: cam fonte: f em: (ImperiumDxfGeo soma: o com: (ImperiumDxfGeo soma: (ImperiumDxfGeo vetor: u vezes: 0.125) com: (ImperiumDxfGeo vetor: v vezes: 0.5 - (w * h * f maiuscula / 2.0))))
					x: (ImperiumDxfGeo vetor: u vezes: w) y: (ImperiumDxfGeo vetor: v vezes: w * h) pena: p]
			ifFalse: [
				self poe: #grupo pena: p dados: {{ImperiumDwgImagemTraco tipo: #foto pena: p dados: {f. {u first. u second. v first. v second. o first. o second}}}.
					#(1.0 0.0 0.0 1.0 0.0 0.0). (e em: 280 senao: 0) = 1 ifTrue: [ImperiumDwgImagemRecorte contornos: {q}] ifFalse: [nil]. #(). 1.0}]].
	self linhas: {ImperiumDxfCaminho pontos: q fechado: true} pena: p continua! !

!ImperiumDwgImagemTraca methodsFor: 'entidades'!
chamada: e pena: p
	"LEADER: a linha e a seta cheia"
	| ps |
	ps := e pontos. ps size < 2 ifTrue: [^self].
	self linhas: {ImperiumDxfCaminho pontos: ps fechado: false} pena: p.
	(e em: 71 senao: 1) = 1 ifTrue: [self seta: ps first de: ps second tamanho: (e ajuste: 41 senao: 0.18) * ((e ajuste: 40 senao: 1.0) max: 1.0e-9) pena: p]! !

!ImperiumDwgImagemTraca methodsFor: 'entidades'!
seta: a de: b tamanho: t pena: p
	| d q c |
	(ImperiumDxfGeo distancia: a ate: b) <= (t * 2.0) ifTrue: [^self].
	d := ImperiumDxfGeo unitario: (ImperiumDxfGeo de: b menos: a). q := {d second negated. d first. 0.0}.
	c := ImperiumDxfGeo soma: a com: (ImperiumDxfGeo vetor: d vezes: t).
	self poligono: {a. ImperiumDxfGeo soma: c com: (ImperiumDxfGeo vetor: q vezes: t / 6.0). ImperiumDxfGeo de: c menos: (ImperiumDxfGeo vetor: q vezes: t / 6.0)} pena: p! !

!ImperiumDwgImagemTraca methodsFor: 'entidades'!
linhaMultipla: e pena: p
	"MLINE: uma linha por elemento, pelos vértices (11), a meia-esquadria (13) e os afastamentos (41)"
	| els v mi k espera |
	els := OrderedCollection new. k := 0. espera := false.
	e pares do: [:a |
		a key = 11 ifTrue: [v := {a value. 0.0. 0.0}. k := 0].
		(a key = 21 and: [v notNil]) ifTrue: [v at: 2 put: a value].
		a key = 13 ifTrue: [mi := {a value. 0.0. 0.0}].
		(a key = 23 and: [mi notNil]) ifTrue: [mi at: 2 put: a value].
		(a key = 74 and: [v notNil]) ifTrue: [k := k + 1. espera := a value > 0].
		(a key = 41 and: [espera]) ifTrue: [
			espera := false.
			[els size < k] whileTrue: [els add: OrderedCollection new].
			(els at: k) add: (e wcs: (ImperiumDxfGeo soma: v com: (ImperiumDxfGeo vetor: mi vezes: a value)))]].
	self linhas: (els collect: [:l | ImperiumDxfCaminho pontos: l fechado: ((e em: 71 senao: 0) bitAnd: 2) = 2]) pena: p! !

!ImperiumDwgImagemTraca methodsFor: 'entidades'!
chamadaMultipla: e pena: p
	"MULTILEADER: linhas, patamar, seta e texto"
	| nivel linhas l fimDaLinha dog comp txt h pos dir larg an cor seta f tem pl |
	pl := (e todos: 91) isEmpty ifTrue: [p] ifFalse: [p comCor: (self corCrua: (e todos: 91) last pena: p)].
	nivel := OrderedCollection new. linhas := OrderedCollection new. tem := false. an := 1. larg := 0.0. seta := 0.0. dir := {1.0. 0.0. 0.0}.
	e pares do: [:a | | c v aqui |
		c := a key. v := a value.
		aqui := nivel isEmpty ifTrue: [''] ifFalse: [nivel last].
		(c between: 300 and: 309) & (v isString)
			ifTrue: [
				(v endsWith: '{') & (#('CONTEXT_DATA{' 'LEADER{' 'LEADER_LINE{') includes: v)
					ifTrue: [nivel add: v. v = 'LEADER_LINE{' ifTrue: [l := OrderedCollection new. linhas add: l]]
					ifFalse: [v = '}' & (c > 300)
						ifTrue: [nivel isEmpty ifFalse: [nivel removeLast = 'LEADER{' ifTrue: [
							fimDaLinha ifNotNil: [ | j |
								j := (dog notNil and: [comp notNil]) ifTrue: [ImperiumDxfGeo soma: fimDaLinha com: (ImperiumDxfGeo vetor: dog vezes: comp)] ifFalse: [nil].
								linhas do: [:x | x add: fimDaLinha. j ifNotNil: [x add: j]. x size > 1 ifTrue: [
									self linhas: {ImperiumDxfCaminho pontos: (x collect: [:q | e wcs: q]) fechado: false} pena: pl.
									self seta: (e wcs: x first) de: (e wcs: x second) tamanho: seta pena: pl]]].
							linhas := OrderedCollection new. fimDaLinha := nil. dog := nil. comp := nil]]]
						ifFalse: [(aqui = 'CONTEXT_DATA{' and: [c = 304]) ifTrue: [txt := v]]]]
			ifFalse: [
				aqui = 'LEADER_LINE{' ifTrue: [c = 10 ifTrue: [l add: {v. 0.0. 0.0}]. c = 20 ifTrue: [l last at: 2 put: v]].
				aqui = 'LEADER{' ifTrue: [
					c = 10 ifTrue: [fimDaLinha := {v. 0.0. 0.0}]. c = 20 ifTrue: [fimDaLinha at: 2 put: v].
					c = 11 ifTrue: [dog := {v. 0.0. 0.0}]. c = 21 ifTrue: [dog at: 2 put: v]. c = 40 ifTrue: [comp := v]].
				aqui = 'CONTEXT_DATA{' ifTrue: [
					c = 41 ifTrue: [h := v]. c = 140 ifTrue: [seta := v]. c = 290 & tem not ifTrue: [tem := v = 1].
					txt ifNotNil: [
						c = 12 ifTrue: [pos := {v. 0.0. 0.0}]. c = 22 ifTrue: [pos at: 2 put: v].
						c = 13 ifTrue: [dir := {v. 0.0. 0.0}]. c = 23 ifTrue: [dir at: 2 put: v].
						c = 43 ifTrue: [larg := v]. c = 171 ifTrue: [an := v]. c = 90 & cor isNil ifTrue: [cor := v].
						c = 340 ifTrue: [f := doc handle: v]]]]].
	(txt isNil or: [pos isNil or: [h isNil]]) ifTrue: [^self].
	(ImperiumDwgImagemMtexto traca: self pena: (cor isNil ifTrue: [p] ifFalse: [p comCor: (self corCrua: cor pena: p)]))
		texto: txt altura: h * (ImperiumDxfGeo tamanho: (e matriz ifNil: [#(1.0 0.0 0.0)] ifNotNil: [:m | m direcao: #(1.0 0.0 0.0)])) largura: larg anexo: an;
		origem: (e wcs: pos) x: (ImperiumDxfGeo unitario: (e matriz ifNil: [dir] ifNotNil: [:m | m direcao: dir]));
		fonte: (self fonteDoEstilo: f);
		desenha! !

!ImperiumDwgImagemTraca methodsFor: 'entidades'!
corCrua: v pena: p
	"cor empacotada dos objetos novos: C0 pela camada, C1 pelo bloco, C2 RGB, C3 índice"
	| k |
	k := ((v < 0 ifTrue: [v + 16r100000000] ifFalse: [v]) bitShift: -24) bitAnd: 255.
	k = 16rC2 ifTrue: [^self contraste: (v bitAnd: 16rFFFFFF)].
	k = 16rC3 ifTrue: [^self contraste: (self corAci: (v bitAnd: 255))].
	^p cor! !

"---------------- textos"!

!ImperiumDwgImagemTraca methodsFor: 'textos'!
estilo: e
	^doc estiloDeTexto: (e em: 7 senao: 'Standard')! !

!ImperiumDwgImagemTraca methodsFor: 'textos'!
fonteDoEstilo: s
	"ImperiumDwgImagemFonte; sem arquivo no estilo, a família gravada nos dados estendidos"
	| n x |
	s isNil ifTrue: [^ImperiumDwgImagemFonte de: 'txt'].
	n := s em: 3 senao: ''.
	n isEmpty ifFalse: [^ImperiumDwgImagemFonte de: n].
	x := s xdata: 'ACAD'.
	n := (x detect: [:a | a key = 1000] ifNone: [nil -> '']) value.
	x := (x detect: [:a | a key = 1071] ifNone: [nil -> 0]) value.
	^n isEmpty ifTrue: [ImperiumDwgImagemFonte de: ''] ifFalse: [ImperiumDwgImagemFonte familia: n negrito: (x bitAnd: 16r2000000) ~= 0 italico: (x bitAnd: 16r1000000) ~= 0]! !

!ImperiumDwgImagemTraca methodsFor: 'textos'!
textoDe: e pena: p
	"posição pelos quatro cantos que o leitor calcula (alinhamento, largura, inclinação, espelho e bloco já aplicados)"
	| c t f g larg x y d |
	c := e cantosDoTexto. c isEmpty ifTrue: [^self].
	t := ImperiumDxfTexto simples: (e tipoCru = 'ATTDEF' ifTrue: [e em: 2 senao: ''] ifFalse: [e textoCru]).
	(t allSatisfy: [:k | ImperiumDxfTexto branco: k]) ifTrue: [^self].
	t := t collect: [:k | k codePoint < 32 ifTrue: [$?] ifFalse: [k]].
	f := e fonte. g := self fonteDoEstilo: (self estilo: e).
	larg := f largura: t altura: 1.0.
	(larg <= 0.0 or: [(e em: 40 senao: 0.0) <= 0.0]) ifTrue: [^self].
	x := ImperiumDxfGeo vetor: (ImperiumDxfGeo de: c second menos: c first) vezes: 1.0 / larg / g maiuscula.
	d := f descida: 1.0.
	y := ImperiumDxfGeo vetor: (ImperiumDxfGeo de: c fourth menos: c first) vezes: 1.0 / (1.0 + d).
	"a letra x de fonte SHX desce um pouco da linha de base (meia espessura do traço); os cantos somam essa folga conforme o alinhamento"
	d := d - ((f base: 1.0) * (#(2 0 0 1) at: e alinhamento second + 1 ifAbsent: [0])).
	self letras: t fonte: g em: (ImperiumDxfGeo soma: c first com: (ImperiumDxfGeo vetor: y vezes: d)) x: x y: (ImperiumDxfGeo vetor: y vezes: 1.0 / g maiuscula) pena: p! !

!ImperiumDwgImagemTraca methodsFor: 'textos'!
mtexto: e pena: p
	| s m uy d k ux |
	s := self estilo: e.
	d := (e pontoCru: 11) ifNil: [ | r | r := ImperiumDxfGeo radianos: (e em: 50 senao: 0.0). {r cos. r sin. 0.0}].
	ux := ImperiumDxfGeo unitario: d.
	uy := ImperiumDxfGeo vetorial: e extrusao com: ux.
	e matriz ifNotNil: [:q | ux := q direcao: ux. uy := q direcao: uy].
	m := ImperiumDwgImagemMtexto traca: self pena: p.
	m texto: e textoCru altura: (e em: 40 senao: 1.0) largura: (e em: 41 senao: 0.0) anexo: (e em: 71 senao: 1);
		origem: e insercao x: ux y: uy; fonte: (self fonteDoEstilo: s); espaco: (e em: 44 senao: 1.0).
	s ifNotNil: [m fator: (s em: 41 senao: 1.0) inclinacao: (s em: 50 senao: 0.0)].
	k := e em: 90 senao: 0.
	((k bitAnd: 16) = 16 or: [(k bitAnd: 3) ~= 0]) ifTrue: [
		m mascara: {(k bitAnd: 3) = 0 ifTrue: [nil] ifFalse: [((k bitAnd: 3) = 1 and: [mono not])
				ifTrue: [(e em: 421) ifNil: [self corAci: (e em: 63 senao: 7)]] ifFalse: [fundo]].
			(e em: 45 senao: 1.5) - 1.0. (k bitAnd: 16) = 16}].
	m desenha! !

!ImperiumDwgImagemTraca methodsFor: 'textos'!
corDeTexto: aci pena: p
	aci = 256 ifTrue: [^(camadas at: p camada asLowercase ifAbsent: [p]) cor].
	aci = 0 ifTrue: [^p cor].
	^self contraste: (self corAci: aci)! !

"---------------- hachura"!

!ImperiumDwgImagemTraca methodsFor: 'hachura'!
hachura: e pena: p
	| l j |
	j := janela.
	(j notNil and: [e solida not]) ifTrue: [ | c |
		c := e caixa. (c notNil and: [c first > j third or: [c third < j first or: [c second > j fourth or: [c fourth < j second]]]]) ifTrue: [^self]].
	l := self contornosDe: e.
	(e solida not and: [(e em: 78 senao: 0) > 0 and: [self padraoDa: e contornos: l pena: p]]) ifTrue: [^self].
	e solida ifFalse: [(e em: 78 senao: 0) = 0 ifTrue: [^self]].
	self cheio: (l collect: [:c | c transformadoPor: e baseOuNil]) pena: p! !

!ImperiumDwgImagemTraca methodsFor: 'hachura'!
poligonoMultiplo: e pena: p
	self hachura: e pena: (((e em: 63) isNil or: [e solida not]) ifTrue: [p] ifFalse: [p comCor: (self corDeTexto: (e em: 63) pena: p)]).
	self linhas: ((self contornosDe: e) collect: [:c | c transformadoPor: e baseOuNil]) pena: p! !

!ImperiumDwgImagemTraca methodsFor: 'hachura'!
contornosDe: e
	"caminhos fechados no OCS: externos, depois os seguintes, conforme o estilo da hachura; sem as caixas de texto"
	| cs k fim z grupos marca est |
	cs := doc codigos. grupos := {OrderedCollection new. OrderedCollection new. OrderedCollection new}.
	k := e par: 91. k isNil ifTrue: [^#()].
	z := (e pontoCru: 10) ifNil: [0.0] ifNotNil: [:q | q third].
	k := k + 1.
	[k <= cs size and: [(cs at: k) = 92]] whileTrue: [
		marca := doc inteiro: k. fim := k + 1.
		[fim <= cs size and: [(cs at: fim) ~= 92 and: [(cs at: fim) ~= 75 and: [(cs at: fim) < 1000 and: [(cs at: fim) ~= 0]]]]] whileTrue: [fim := fim + 1].
		(marca bitAnd: 8) = 0 ifTrue: [
			((marca bitAnd: 2) = 2 ifTrue: [e lacoDePolilinha: k + 1 ate: fim - 1 z: z] ifFalse: [e lacosDeArestas: k + 1 ate: fim - 1 z: z]) do: [:c |
				c vazio ifFalse: [
					c fecha.
					(grupos at: ((marca bitAnd: 1) = 1 ifTrue: [1] ifFalse: [(marca bitAnd: 16) = 16 ifTrue: [2] ifFalse: [3]])) add: c]]].
		k := fim].
	est := e estiloDaHachura.
	^grupos first , (est = 2 ifTrue: [#()] ifFalse: [grupos second]) , (est = 0 ifTrue: [grupos third] ifFalse: [#()])! !

!ImperiumDwgImagemTraca methodsFor: 'hachura'!
familiasDe: e
	"{ângulo. x. y. dx. dy. traços} de cada família de linhas do padrão"
	| r atual cs k n |
	cs := doc codigos. r := OrderedCollection new.
	k := (e par: 78) + 1. n := e em: 78.
	[r size < n or: [k <= cs size and: [(cs at: k) = 43 or: [(cs at: k) = 44 or: [(cs at: k) = 45 or: [(cs at: k) = 46 or: [(cs at: k) = 79 or: [(cs at: k) = 49]]]]]]]] whileTrue: [ | c |
		(k > cs size or: [(c := cs at: k) = 0]) ifTrue: [^r].
		c = 53 ifTrue: [atual := {doc real: k. 0.0. 0.0. 0.0. 0.0. OrderedCollection new}. r add: atual].
		atual ifNotNil: [
			(c between: 43 and: 46) ifTrue: [atual at: c - 41 put: (doc real: k)].
			c = 49 ifTrue: [atual last add: (doc real: k)]].
		k := k + 1].
	^r! !

!ImperiumDwgImagemTraca methodsFor: 'hachura'!
padraoDa: e contornos: l pena: p
	"linhas da hachura; false se o padrão é fechado demais (aí sai cheia)"
	| fams media jx jy polis saida m quantas |
	fams := self familiasDe: e. fams isEmpty ifTrue: [^true].
	media := (fams inject: 0.0 into: [:t :f | t + ((f fourth squared + f fifth squared) sqrt)]) / fams size.
	"desvio mínimo da origem, para a linha não passar no canto do contorno"
	jx := media * 0.00061. jy := media * 0.00043.
	m := e baseOuNil. saida := OrderedCollection new. quantas := 0.
	polis := l collect: [:c | c achata: media / 200.0].
	fams do: [:f | | a dx dy nx ny passo o0 u0 ouN ouU linhas tam |
		a := ImperiumDxfGeo radianos: f first. dx := a cos. dy := a sin. nx := dy negated. ny := dx.
		passo := (f fourth * nx) + (f fifth * ny).
		passo abs < 1.0e-4 ifTrue: [^false].
		o0 := f second + jx. u0 := f third + jy.
		ouN := (o0 * nx) + (u0 * ny). ouU := (o0 * dx) + (u0 * dy).
		linhas := Dictionary new.
		polis do: [:q | | ant da |
			q size > 2 ifTrue: [
				ant := q last. da := ((ant first * nx) + (ant second * ny) - ouN) / passo.
				q do: [:pt | | db u1 u2 |
					db := ((pt first * nx) + (pt second * ny) - ouN) / passo.
					da = db ifFalse: [
						u1 := (ant first * dx) + (ant second * dy). u2 := (pt first * dx) + (pt second * dy).
						(da min: db) ceiling to: (da max: db) ceiling - 1 do: [:k |
							(linhas at: k ifAbsentPut: [OrderedCollection new]) add: u1 + ((k - da) / (db - da) * (u2 - u1))]].
					ant := pt. da := db]]].
		quantas := quantas + linhas size.
		tam := f last inject: 0.0 into: [:t :x | t + x abs].
		linhas keysAndValuesDo: [:k :us | | ord nn bx by |
			ord := us asArray sort. nn := ouN + (k * passo). bx := nx * nn. by := ny * nn.
			1 to: ord size - 1 by: 2 do: [:i |
				saida size > 400000 ifTrue: [self naoDesenhou: 'HATCH muito densa (parte)'. self riscos: saida pena: p. ^true].
				self tracosDe: f last total: tam de: (ord at: i) ate: (ord at: i + 1) origem: ouU + (k * ((f fourth * dx) + (f fifth * dy))) faz: [:x1 :x2 | | q1 q2 |
					q1 := {bx + (dx * x1). by + (dy * x1). 0.0}. q2 := {bx + (dx * x2). by + (dy * x2). 0.0}.
					m ifNotNil: [q1 := m ponto: q1. q2 := m ponto: q2].
					saida addLast: q1; addLast: q2]]]].
	self riscos: saida pena: p.
	^true! !

!ImperiumDwgImagemTraca methodsFor: 'hachura'!
tracosDe: padrao total: tam de: a ate: b origem: o faz: umBloco
	"pedaços cheios do padrão (positivo = traço, negativo = vão, zero = ponto) entre a e b"
	| x |
	b - a < 1.0e-12 ifTrue: [^self].
	tam < 1.0e-9 ifTrue: [^umBloco value: a value: b].
	(b - a) / tam > 20000 ifTrue: [^umBloco value: a value: b].
	x := ((a - o) / tam) floor * tam + o.
	[x < b] whileTrue: [
		padrao do: [:d | | f |
			f := x + d abs.
			(d >= 0.0 and: [f >= a and: [x <= b]]) ifTrue: [umBloco value: (x max: a) value: (f min: b)].
			x := f]]! !

"======================== MTEXT ========================"!

!ImperiumDwgImagemMtexto class methodsFor: 'criacao'!
traca: t pena: p
	^self new setTraca: t pena: p! !

!ImperiumDwgImagemMtexto methodsFor: 'preparo'!
setTraca: t pena: p
	traca := t. pena := p continua. espaco := 1.0. fator := 1.0. inclinacao := 0.0! !

!ImperiumDwgImagemMtexto methodsFor: 'preparo'!
texto: t altura: h largura: w anexo: a
	texto := t. altura := h. largura := w. anexo := (a between: 1 and: 9) ifTrue: [a] ifFalse: [1]! !

!ImperiumDwgImagemMtexto methodsFor: 'preparo'!
origem: o x: x
	self origem: o x: x y: {x second negated. x first. 0.0}! !

!ImperiumDwgImagemMtexto methodsFor: 'preparo'!
origem: o x: x y: y
	origem := o. ux := x. uy := y! !

!ImperiumDwgImagemMtexto methodsFor: 'preparo'!
fonte: f
	fonte := f! !

!ImperiumDwgImagemMtexto methodsFor: 'preparo'!
espaco: e
	espaco := e! !

!ImperiumDwgImagemMtexto methodsFor: 'preparo'!
fator: f inclinacao: i
	fator := f = 0 ifTrue: [1.0] ifFalse: [f]. inclinacao := i! !

!ImperiumDwgImagemMtexto methodsFor: 'preparo'!
mascara: m
	"{cor ou nil. folga em alturas de texto. com moldura?}"
	mascara := m! !

!ImperiumDwgImagemMtexto methodsFor: 'leitura'!
separa
	"itens: {tipo. texto. estado. largura. dado}; estado: {fonte. altura. cor. fator. inclinação. sublinhado. sobrelinha. riscado}"
	| t i n pilha par s poe |
	t := ImperiumDxfTexto circunflexo: texto.
	t := t collect: [:c | (c codePoint < 32 and: [c codePoint ~= 9 and: [c codePoint ~= 10]]) ifTrue: [Character codePoint: 9647] ifFalse: [c]].
	simples := (((t copyReplaceAll: '\P' with: '') copyReplaceAll: '\~' with: '') includes: $\) not and: [fator = 1.0 and: [inclinacao = 0.0]].
	itens := OrderedCollection new. pilha := OrderedCollection new.
	estado := {fonte. altura. pena cor. fator. inclinacao. false. false. false}.
	par := {0.0. 0.0. 0.0. nil}.
	s := WriteStream on: String new.
	poe := [s position > 0 ifTrue: [self pedacos: s contents. s := WriteStream on: String new]].
	i := 1. n := t size.
	[i <= n] whileTrue: [ | c d |
		c := t at: i. i := i + 1.
		c = $\ & (i <= n)
			ifTrue: [
				d := t at: i. i := i + 1.
				('\{}' includes: d) ifTrue: [s nextPut: d] ifFalse: [
				d = $~ ifTrue: [s nextPut: (Character codePoint: 160)] ifFalse: [
				poe value.
				('PN' includes: d) ifTrue: [itens add: {#quebra. ''. estado copy. 0.0. par copy}] ifFalse: [
				('LlOoKk' includes: d) ifTrue: [estado := estado copy. estado at: (#(6 6 7 7 8 8) at: ('LlOoKk' indexOf: d)) put: d isUppercase] ifFalse: [ | f v |
					f := t indexOf: $; startingAt: i ifAbsent: [0].
					f = 0 ifTrue: [s nextPut: $\; nextPut: d] ifFalse: [
						v := t copyFrom: i to: f - 1. i := f + 1.
						d = $S ifTrue: [self fracao: v] ifFalse: [
						d = $p ifTrue: [par := self paragrafo: v de: par] ifFalse: [estado := self comando: d valor: v]]]]]]]]
			ifFalse: [
				c = ${ ifTrue: [poe value. pilha addLast: estado] ifFalse: [
				c = $} ifTrue: [poe value. pilha isEmpty ifFalse: [estado := pilha removeLast]] ifFalse: [
				(c = $% and: [i < n and: [(t at: i) = $% and: [(ImperiumDxfTexto especial: (t at: i + 1)) notNil]]])
					ifTrue: [s nextPut: (ImperiumDxfTexto especial: (t at: i + 1)). i := i + 2]
					ifFalse: [c codePoint = 10 ifTrue: [poe value. itens add: {#quebra. ''. estado copy. 0.0. par copy}] ifFalse: [s nextPut: c]]]]]].
	poe value.
	itens add: {#fim. ''. estado copy. 0.0. par copy}! !

!ImperiumDwgImagemMtexto methodsFor: 'leitura'!
comando: d valor: v
	"\f fonte, \H altura (com x = vezes), \C e \c cor, \W largura, \Q inclinação; os outros são pulados"
	| e x p |
	e := estado copy.
	d asLowercase = $f ifTrue: [
		p := v findTokens: '|'. p isEmpty ifTrue: [^e].
		e at: 1 put: ((p first includes: $.)
			ifTrue: [ImperiumDwgImagemFonte de: p first]
			ifFalse: [ImperiumDwgImagemFonte familia: p first negrito: (p includes: 'b1') italico: (p includes: 'i1')]). ^e].
	x := [(v copyWithout: $x) asNumber] on: Error do: [:er | er return: nil].
	x isNil ifTrue: [^e].
	d = $H ifTrue: [e at: 2 put: ((v includes: $x) ifTrue: [(e at: 2) * x] ifFalse: [x])].
	d = $C ifTrue: [e at: 3 put: (traca corDeTexto: x pena: pena)].
	d = $c ifTrue: [e at: 3 put: (traca contraste: ((x bitAnd: 255) bitShift: 16) + (x bitAnd: 16rFF00) + ((x bitShift: -16) bitAnd: 255))].
	d = $W ifTrue: [e at: 4 put: ((v includes: $x) ifTrue: [(e at: 4) * x] ifFalse: [x])].
	d = $Q ifTrue: [e at: 5 put: x].
	^e! !

!ImperiumDwgImagemMtexto methodsFor: 'leitura'!
paragrafo: v de: antes
	"\pxi-3,l3,r0,qc,t…: recuo da 1ª linha, esquerda, direita (em alturas de texto) e alinhamento"
	| r |
	r := antes copy.
	(v findTokens: ',') do: [:t0 | | t x |
		t := t0 reject: [:c | c = $x].
		t isEmpty ifFalse: [
			t first = $q ifTrue: [r at: 4 put: (t size > 1 ifTrue: [t second] ifFalse: [nil])].
			('ilr' includes: t first) ifTrue: [
				x := [(t copyFrom: 2 to: t size) asNumber] on: Error do: [:er | er return: 0].
				r at: ('ilr' indexOf: t first) put: (x ifNil: [0]) * altura]]].
	^r! !

!ImperiumDwgImagemMtexto methodsFor: 'leitura'!
mede: t
	^((estado at: 1) larguraDe: t altura: (estado at: 2)) * (estado at: 4)! !

!ImperiumDwgImagemMtexto methodsFor: 'leitura'!
pedacos: t
	"palavras e espaços; tabulação à parte"
	| i j n |
	i := 1. n := t size.
	[i <= n] whileTrue: [ | esp |
		(t at: i) codePoint = 9
			ifTrue: [itens add: {#tab. ''. estado. 0.0. nil}. i := i + 1]
			ifFalse: [
				esp := (t at: i) = $ . j := i.
				[j < n and: [(t at: j + 1) codePoint ~= 9 and: [((t at: j + 1) = $ ) = esp]]] whileTrue: [j := j + 1].
				itens add: {esp ifTrue: [#espaco] ifFalse: [#palavra]. t copyFrom: i to: j. estado. self mede: (t copyFrom: i to: j). nil}.
				i := j + 1]]! !

!ImperiumDwgImagemMtexto methodsFor: 'leitura'!
fracao: v
	| k a b |
	k := v findFirst: [:c | '/#^' includes: c].
	k = 0 ifTrue: [^self pedacos: v].
	a := ImperiumDxfTexto umaLinha: (v copyFrom: 1 to: k - 1). b := ImperiumDxfTexto umaLinha: (v copyFrom: k + 1 to: v size).
	itens add: {#fracao. a. estado. (self mede: a) max: (self mede: b). {b. v at: k}}! !

!ImperiumDwgImagemMtexto methodsFor: 'diagrama'!
quebra
	"linhas: {itens. largura. parágrafo. última do parágrafo?. recuo}"
	| atual w livre primeira fecha i par limite |
	linhas := OrderedCollection new. atual := OrderedCollection new. w := 0.0. primeira := true. i := 1.
	par := (itens detect: [:x | x fifth isArray and: [x first ~~ #fracao]]) fifth.
	fecha := [:ultima |
		[atual notEmpty and: [atual last first == #espaco]] whileTrue: [w := w - atual removeLast fourth].
		linhas add: {atual. w. par. ultima. primeira ifTrue: [par first + par second] ifFalse: [par second]}.
		atual := OrderedCollection new. w := 0.0. primeira := ultima].
	limite := largura.
	[i <= itens size] whileTrue: [ | x j lw |
		x := itens at: i.
		x first == #quebra | (x first == #fim)
			ifTrue: [
				par := x fifth.
				(x first == #quebra or: [atual notEmpty]) ifTrue: [fecha value: true].
				i := i + 1.
				i <= itens size ifTrue: [par := (itens detect: [:y | (itens indexOf: y) >= i and: [y first == #quebra | (y first == #fim)]] ifNone: [x]) fifth]]
			ifFalse: [
				x first == #tab ifTrue: [x := x copy. x at: 4 put: ((w / (altura * 4.0)) floor + 1 * (altura * 4.0)) - w].
				(x first == #palavra or: [x first == #fracao])
					ifFalse: [((atual isEmpty and: [linhas notEmpty and: [linhas last fourth not]]) and: [x first == #espaco]) ifFalse: [atual add: x. w := w + x fourth]. i := i + 1]
					ifTrue: [
						j := i. lw := 0.0.
						[j <= itens size and: [((itens at: j) first == #palavra) | ((itens at: j) first == #fracao)]] whileTrue: [lw := lw + (itens at: j) fourth. j := j + 1].
						livre := limite - par second - par third - (primeira ifTrue: [par first] ifFalse: [0.0]).
						(limite > 0.0 and: [w > 0.0 and: [w + lw > livre]]) ifTrue: [fecha value: false].
						i to: j - 1 do: [:q | atual add: (itens at: q)]. w := w + lw. i := j]]].
	[linhas notEmpty and: [linhas last first isEmpty]] whileTrue: [linhas removeLast]! !

!ImperiumDwgImagemMtexto methodsFor: 'diagrama'!
desenha
	| ys cap y larg ax ay col lin uf |
	self separa. self quebra.
	linhas isEmpty ifTrue: [^self].
	(linhas allSatisfy: [:l | l first allSatisfy: [:x | x first == #espaco]]) ifTrue: [^self].
	y := 0.0.
	ys := linhas collect: [:l |
		cap := l first isEmpty ifTrue: [altura] ifFalse: [l first inject: 0.0 into: [:m :x | m max: (x third at: 2)]].
		y := y - (y = 0.0 ifTrue: [cap] ifFalse: [cap * 5.0 / 3.0 * espaco])].
	larg := largura > 0.0 ifTrue: [largura] ifFalse: [linhas inject: 0.0 into: [:m :l | m max: l second + l fifth]].
	col := anexo - 1 \\ 3. lin := anexo - 1 // 3.
	uf := altura / fonte maiuscula.
	ax := larg * col / 2.0.
	ay := lin = 0 ifTrue: [0.0] ifFalse: [
		lin = 1 ifTrue: [simples ifTrue: [(ys first + (fonte minuscula * uf) + ys last) / 2.0] ifFalse: [ys last / 2.0]]
			ifFalse: [simples ifTrue: [ys last - (fonte abaixoDaLinha * uf)] ifFalse: [ys last]]].
	self pintaMascara: larg topo: ay negated baixo: ys last - ay x: ax negated.
	linhas with: ys do: [:l :b | self linha: l y: b - ay x: ax negated largura: larg coluna: col]! !

!ImperiumDwgImagemMtexto methodsFor: 'diagrama'!
ponto: x y: y
	^{origem first + (ux first * x) + (uy first * y). origem second + (ux second * x) + (uy second * y). 0.0}! !

!ImperiumDwgImagemMtexto methodsFor: 'diagrama'!
pintaMascara: larg topo: t baixo: b x: x
	| f q |
	mascara isNil ifTrue: [^self].
	f := mascara second * altura.
	q := {self ponto: x - f y: b - f. self ponto: x + larg + f y: b - f. self ponto: x + larg + f y: t + f. self ponto: x - f y: t + f}.
	mascara first ifNotNil: [:c | traca poligono: q pena: (pena copy cor: c; fundo: c = traca corDoFundo; alfa: 1.0)].
	mascara third ifTrue: [traca linhas: {ImperiumDxfCaminho pontos: q fechado: true} pena: pena]! !

!ImperiumDwgImagemMtexto methodsFor: 'diagrama'!
linha: l y: y x: x0 largura: larg coluna: col
	| al x sobra vaos folga |
	al := l third fourth.
	(al isNil or: [al = $*]) ifTrue: [al := 'lcr' at: col + 1].
	sobra := larg - l second - l fifth - l third third.
	vaos := (l first select: [:i | i first == #espaco]) size.
	folga := ((al = $d or: [al = $j and: [l fourth not]]) and: [vaos > 0 and: [sobra > 0]]) ifTrue: [sobra / vaos] ifFalse: [0.0].
	x := x0 + l fifth + (al = $c ifTrue: [sobra / 2.0] ifFalse: [al = $r ifTrue: [sobra] ifFalse: [0.0]]).
	l first do: [:i |
		i first == #palavra ifTrue: [self letras: i second estado: i third x: x y: y].
		i first == #fracao ifTrue: [self poeFracao: i x: x y: y].
		(i third at: 6) | (i third at: 7) | (i third at: 8) ifTrue: [self barras: i x: x y: y].
		x := x + i fourth + (i first == #espaco ifTrue: [folga] ifFalse: [0.0])]! !

!ImperiumDwgImagemMtexto methodsFor: 'diagrama'!
letras: t estado: e x: x y: y
	| f k kx tg |
	f := e at: 1. k := (e at: 2) asFloat / f maiuscula. kx := k * (e at: 4). tg := (ImperiumDxfGeo radianos: (e at: 5)) tan * k.
	traca letras: t fonte: f em: (self ponto: x y: y)
		x: {ux first * kx. ux second * kx. 0.0}
		y: {(uy first * k) + (ux first * tg). (uy second * k) + (ux second * tg). 0.0}
		pena: ((e at: 3) = pena cor ifTrue: [pena] ifFalse: [pena comCor: (e at: 3)])! !

!ImperiumDwgImagemMtexto methodsFor: 'diagrama'!
poeFracao: i x: x y: y
	| e h w1 w2 m b |
	e := i third. h := e at: 2. b := i fifth first. estado := e.
	w1 := self mede: i second. w2 := self mede: b. m := y + (h / 2.0).
	self letras: i second estado: e x: x + (i fourth - w1 / 2.0) y: m + (h * 0.25).
	self letras: b estado: e x: x + (i fourth - w2 / 2.0) y: m - (h * 1.25).
	i fifth second = $^ ifFalse: [traca riscos: {self ponto: x y: m. self ponto: x + i fourth y: m} pena: (pena comCor: (e at: 3))]! !

!ImperiumDwgImagemMtexto methodsFor: 'diagrama'!
barras: i x: x y: y
	| e h |
	e := i third. h := e at: 2.
	#(6 7 8) with: #(-0.2 1.2 0.5) do: [:k :d |
		(e at: k) ifTrue: [traca riscos: {self ponto: x y: y + (h * d). self ponto: x + i fourth y: y + (h * d)} pena: (pena comCor: (e at: 3))]]! !

"======================== gráfico proxy ========================"!

!ImperiumDwgImagemTraca methodsFor: 'proxy'!
proxy: e pena: p
	"objeto sem desenho próprio: o gráfico que veio gravado com ele"
	| b |
	b := self graficoDe: e.
	b isNil ifTrue: [^self naoDesenhou: e tipoCru].
	(self colhe: [(ImperiumDwgImagemProxy bytes: b traca: self doc: doc pena: p matriz: e matriz) desenha]) do: [:t |
		caixaDosProxies := ImperiumDxfGeo uniao: caixaDosProxies com: t caixa.
		tracos addLast: t]! !

!ImperiumDwgImagemTraca methodsFor: 'proxy'!
caixaDosProxies
	"a caixa do leitor (ImperiumDxf caixa) não mede objeto com gráfico proxy"
	^caixaDosProxies! !

!ImperiumDwgImagemTraca methodsFor: 'proxy'!
graficoDe: e
	"bytes do primeiro bloco 310, com o tamanho do 160 ou do 92; nil se não há"
	| tam r cheio |
	tam := nil. cheio := false. r := WriteStream on: ByteArray new.
	e pares do: [:a |
		(tam isNil and: [(a key = 160 or: [a key = 92]) and: [a value isInteger]]) ifTrue: [tam := a value].
		(a key = 310 and: [tam notNil and: [cheio not]]) ifTrue: [
			1 to: a value size - 1 by: 2 do: [:i | r nextPut: (ImperiumDxfTexto hexa: a value de: i ate: i + 1)].
			cheio := r position >= tam]].
	^r position > 8 ifTrue: [r contents] ifFalse: [nil]! !

!ImperiumDwgImagemProxy class methodsFor: 'criacao'!
bytes: b traca: t doc: d pena: p matriz: m
	^self new setBytes: b traca: t doc: d pena: p matriz: m! !

!ImperiumDwgImagemProxy methodsFor: 'preparo'!
setBytes: x traca: t doc: d pena: p matriz: m
	b := x. traca := t. doc := d. mae := p. cor := 256. camada := nil. espessura := nil. cheio := false.
	matrizes := OrderedCollection new.
	m ifNotNil: [matrizes add: m]! !

!ImperiumDwgImagemProxy methodsFor: 'leitura'!
u32
	| v |
	v := (b at: pos) + ((b at: pos + 1) bitShift: 8) + ((b at: pos + 2) bitShift: 16) + ((b at: pos + 3) bitShift: 24).
	pos := pos + 4.
	^v! !

!ImperiumDwgImagemProxy methodsFor: 'leitura'!
real
	| v |
	v := 0.
	7 to: 0 by: -1 do: [:i | v := (v bitShift: 8) + (b at: pos + i)].
	pos := pos + 8.
	^Float fromIEEE64Bit: v! !

!ImperiumDwgImagemProxy methodsFor: 'leitura'!
vertice
	^{self real. self real. self real}! !

!ImperiumDwgImagemProxy methodsFor: 'leitura'!
vertices: n
	^(1 to: n) collect: [:i | self vertice]! !

!ImperiumDwgImagemProxy methodsFor: 'leitura'!
frase: larga
	"texto até o zero, alinhado em 4 bytes; larga = UTF-16"
	| ini s |
	ini := pos.
	larga ifTrue: [
		s := WriteStream on: String new.
		[ | c | c := (b at: pos) + ((b at: pos + 1) bitShift: 8). pos := pos + 2. c = 0 ifFalse: [s nextPut: (Character codePoint: c)]. c = 0] whileFalse.
		self alinha.
		^s contents].
	[(b at: pos) = 0] whileFalse: [pos := pos + 1].
	pos := pos + 1.
	s := b copyFrom: ini to: pos - 2. self alinha.
	^(String isAscii: s) ifTrue: [s asString] ifFalse: [doc versao >= 'AC1021' ifTrue: [ImperiumWin32 textoDeUtf8: s] ifFalse: [doc ansi: s]]! !

!ImperiumDwgImagemProxy methodsFor: 'leitura'!
alinha
	"cada comando começa em múltiplo de 4 (o cabeçalho tem 8 bytes)"
	[(pos - 1) \\ 4 = 0] whileFalse: [pos := pos + 1]! !

!ImperiumDwgImagemProxy methodsFor: 'desenho'!
pena
	| p k |
	k := camada isNil ifTrue: [mae] ifFalse: [traca camadaDe: camada senao: mae].
	p := k copy padrao: mae padrao.
	corVerdadeira ifNotNil: [p cor: (traca contraste: corVerdadeira)] ifNil: [cor = 256 ifFalse: [p cor: (traca corDeTexto: cor pena: mae)]].
	espessura ifNotNil: [p espessura: espessura].
	^p! !

!ImperiumDwgImagemProxy methodsFor: 'desenho'!
leva: p
	^matrizes isEmpty ifTrue: [p] ifFalse: [matrizes last ponto: p]! !

!ImperiumDwgImagemProxy methodsFor: 'desenho'!
desenha
	| fim |
	pos := 9.
	[pos + 7 <= b size] whileTrue: [ | tam tipo |
		fim := pos. tam := self u32. tipo := self u32.
		tam < 8 ifTrue: [^self].
		fim := fim + tam.
		[self comando: tipo ate: fim] on: Error do: [:x | traca naoDesenhou: 'proxy, comando ' , tipo printString. x return].
		pos := fim]! !

!ImperiumDwgImagemProxy methodsFor: 'desenho'!
comando: t ate: fim
	| ps v n |
	t = 14 ifTrue: [v := self u32. corVerdadeira := nil. cor := v > 256 ifTrue: [256] ifFalse: [v]. ^self].
	t = 22 ifTrue: [ | k |
		v := self u32. k := v bitShift: -24. corVerdadeira := nil. cor := 256.
		k = 16rC2 ifTrue: [corVerdadeira := v bitAnd: 16rFFFFFF]. k = 16rC3 ifTrue: [cor := v bitAnd: 255]. k = 16rC1 ifTrue: [cor := 0]. ^self].
	t = 16 ifTrue: [v := self u32. camada := (doc camadas at: v + 1 ifAbsent: [nil]) ifNotNil: [:c | c nome]. ^self].
	t = 23 ifTrue: [v := self u32. espessura := v > 211 ifTrue: [nil] ifFalse: [v / 100.0]. ^self].
	t = 20 ifTrue: [cheio := self u32 ~= 0. ^self].
	(t = 29 or: [t = 30]) ifTrue: [ | m |
		v := (1 to: 16) collect: [:i | self real].
		m := ImperiumDxfMatriz x: {v at: 1. v at: 5. v at: 9} y: {v at: 2. v at: 6. v at: 10} z: {v at: 3. v at: 7. v at: 11} origem: {v at: 4. v at: 8. v at: 12}.
		matrizes add: (matrizes isEmpty ifTrue: [m] ifFalse: [matrizes last vezes: m]). ^self].
	t = 31 ifTrue: [matrizes isEmpty ifFalse: [matrizes removeLast]. ^self].
	t = 2 ifTrue: [ | c r z | c := self vertice. r := self real. z := self vertice. ^self arco: c raio: r normal: z de: nil vao: Float pi * 2.0].
	t = 4 ifTrue: [ | c r z x | c := self vertice. r := self real. z := self vertice. x := self vertice. ^self arco: c raio: r normal: z de: x vao: self real].
	(t = 3 or: [t = 5]) ifTrue: [ps := self vertices: 3. ^self tresPontos: ps arco: t = 5].
	(#(6 7 32) includes: t) ifTrue: [
		n := self u32. ps := (self vertices: n) collect: [:q | self leva: q].
		(t = 7 and: [cheio]) ifTrue: [traca poligono: ps pena: self pena] ifFalse: [
			ps size = 1 ifTrue: [ps := {ps first. ps first}].
			traca linhas: {ImperiumDxfCaminho pontos: ps fechado: t = 7} pena: self pena].
		cheio := false. ^self].
	t = 9 ifTrue: [ | l k |
		ps := (self vertices: self u32) collect: [:q | self leva: q]. n := self u32. k := 0. l := OrderedCollection new.
		[k < n] whileTrue: [ | q |
			v := self u32. v > 16r7FFFFFFF ifTrue: [v := 16r100000000 - v]. k := k + 1 + v.
			q := (1 to: v) collect: [:i | ps at: self u32 + 1].
			1 to: v do: [:i | l add: (q at: i); add: (q at: i \\ v + 1)]].
		^traca riscos: l pena: self pena].
	(#(10 11 36 38) includes: t) ifTrue: [^self texto: t].
	t = 44 ifTrue: [ | c z a1 a2 s e g m |
		c := self vertice. z := self vertice. a1 := self real. a2 := self real. s := self real. e := self real. g := self real.
		m := ImperiumDxfMatriz extrusao: z.
		^traca linhas: {(ImperiumDxfCaminho elipse: c u: (m direcao: {g cos * a1. g sin * a1. 0.0}) v: (m direcao: {g sin negated * a2. g cos * a2. 0.0}) de: s ate: (e > s ifTrue: [e] ifFalse: [e + (Float pi * 2.0)])) transformadoPor: (matrizes isEmpty ifTrue: [nil] ifFalse: [matrizes last])} pena: self pena].
	(#(1 18 19 24 25 26 27 28 34 35) includes: t) ifFalse: [traca naoDesenhou: 'proxy, comando ' , t printString]! !

!ImperiumDwgImagemProxy methodsFor: 'desenho'!
arco: c raio: r normal: z de: x vao: a
	| u v |
	u := x isNil ifTrue: [(ImperiumDxfMatriz extrusao: z) ux] ifFalse: [ImperiumDxfGeo unitario: x].
	v := ImperiumDxfGeo vetorial: (ImperiumDxfGeo unitario: z) com: u.
	traca linhas: {(ImperiumDxfCaminho elipse: c u: (ImperiumDxfGeo vetor: u vezes: r) v: (ImperiumDxfGeo vetor: v vezes: r) de: 0.0 ate: a) transformadoPor: (matrizes isEmpty ifTrue: [nil] ifFalse: [matrizes last])} pena: self pena! !

!ImperiumDwgImagemProxy methodsFor: 'desenho'!
tresPontos: p arco: soArco
	"círculo ou arco pelos três pontos (em planta)"
	| a b2 c d ox oy r s e m tau |
	a := p first. b2 := p second. c := p third. tau := Float pi * 2.0.
	d := 2.0 * ((a first * (b2 second - c second)) + (b2 first * (c second - a second)) + (c first * (a second - b2 second))).
	d abs < 1.0e-12 ifTrue: [^traca linhas: {ImperiumDxfCaminho pontos: (p collect: [:q | self leva: q]) fechado: false} pena: self pena].
	ox := ((a first squared + a second squared) * (b2 second - c second) + ((b2 first squared + b2 second squared) * (c second - a second)) + ((c first squared + c second squared) * (a second - b2 second))) / d.
	oy := ((a first squared + a second squared) * (c first - b2 first) + ((b2 first squared + b2 second squared) * (a first - c first)) + ((c first squared + c second squared) * (b2 first - a first))) / d.
	r := ((a first - ox) squared + (a second - oy) squared) sqrt.
	soArco ifFalse: [^self arco: {ox. oy. a third} raio: r normal: {0.0. 0.0. 1.0} de: nil vao: tau].
	s := (a second - oy) arcTan: a first - ox. m := ((b2 second - oy) arcTan: b2 first - ox) - s \\ tau. e := ((c second - oy) arcTan: c first - ox) - s \\ tau.
	m > e ifTrue: [e := e - tau].
	e < 0 ifTrue: [s := s + e. e := e negated].
	self arco: {ox. oy. a third} raio: r normal: {0.0. 0.0. 1.0} de: {s cos. s sin. 0.0} vao: e! !

!ImperiumDwgImagemProxy methodsFor: 'desenho'!
texto: t
	| o d z h w ob txt f u v k arq |
	o := self vertice. z := self vertice. d := self vertice.
	(t = 10 or: [t = 36])
		ifTrue: [h := self real. w := self real. ob := self real. txt := self frase: t = 36. f := ImperiumDwgImagemFonte de: 'txt']
		ifFalse: [
			txt := self frase: t = 38. pos := pos + 8.
			h := self real. w := self real. ob := self real. self real. pos := pos + 20.
			t = 38
				ifTrue: [ | ne it fam |
					ne := self u32 ~= 0. it := self u32 ~= 0. pos := pos + 8. fam := self frase: true. arq := self frase: true.
					f := (fam isEmpty not and: [arq isEmpty]) ifTrue: [ImperiumDwgImagemFonte familia: fam negrito: ne italico: it] ifFalse: [ImperiumDwgImagemFonte de: arq]]
				ifFalse: [f := ImperiumDwgImagemFonte de: (self frase: false)]].
	txt := ImperiumDxfTexto simples: txt.
	(txt allSatisfy: [:c | ImperiumDxfTexto branco: c]) ifTrue: [^self].
	d := ImperiumDxfGeo unitario: d. v := ImperiumDxfGeo vetorial: (ImperiumDxfGeo unitario: z) com: d.
	k := h / f maiuscula. u := ImperiumDxfGeo vetor: d vezes: k * w. v := ImperiumDxfGeo soma: (ImperiumDxfGeo vetor: v vezes: k) com: (ImperiumDxfGeo vetor: d vezes: ob tan * k).
	matrizes isEmpty ifFalse: [u := matrizes last direcao: u. v := matrizes last direcao: v].
	traca letras: txt fonte: f em: (self leva: o) x: u y: v pena: self pena! !

!ImperiumDwgImagemTraca methodsFor: 'proxy'!
camadaDe: n senao: p
	^camadas at: n asLowercase ifAbsent: [p]! !
