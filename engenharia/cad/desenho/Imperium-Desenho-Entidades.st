'Imperium-Desenho-Entidades: entidades do desenho em memória; cada uma sabe a sua caixa, os seus textos e segmentos (conferência) e se escreve no DXF. 26/12/2026.'!

Object subclass: #ImperiumDesEntidade
	instanceVariableNames: 'espaco camada tipoDxf pontos corpo laco cor espessura tipoDeLinha ehFundo'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!

ImperiumDesEntidade comment: 'Entidade simples (LINE, CIRCLE, ARC, ELLIPSE, SOLID, POINT). Aceita, em cascata: cor: (ACI ou #(r g b)), camada:, espessura: (mm), tipo: (tipo de linha), atras, naFrente.'!

ImperiumDesEntidade subclass: #ImperiumDesPolilinha
	instanceVariableNames: 'bulges fechada largura'
	classVariableNames: '' poolDictionaries: '' category: 'Imperium-Cad'!

ImperiumDesEntidade subclass: #ImperiumDesTexto
	instanceVariableNames: 'texto ponto altura rotacao alinhamento aperto estilo limite'
	classVariableNames: '' poolDictionaries: '' category: 'Imperium-Cad'!

ImperiumDesTexto comment: 'TEXT. alinha: #esquerda #centro #direita (linha de base), #meio #meioEsquerda #meioDireita, #topo #topoEsquerda #topoDireita; gira: graus; cabeEm: mm da folha (aperta a largura das letras até caber); estilo: nome.'!

ImperiumDesTexto subclass: #ImperiumDesAtributo
	instanceVariableNames: 'tag'
	classVariableNames: '' poolDictionaries: '' category: 'Imperium-Cad'!

ImperiumDesEntidade subclass: #ImperiumDesMtexto
	instanceVariableNames: 'texto ponto altura largura estilo quebradas'
	classVariableNames: '' poolDictionaries: '' category: 'Imperium-Cad'!

ImperiumDesEntidade subclass: #ImperiumDesHachura
	instanceVariableNames: 'lacos padrao'
	classVariableNames: '' poolDictionaries: '' category: 'Imperium-Cad'!

ImperiumDesEntidade subclass: #ImperiumDesInsercao
	instanceVariableNames: 'bloco ponto ex ey rotacao valores'
	classVariableNames: '' poolDictionaries: '' category: 'Imperium-Cad'!

ImperiumDesEntidade subclass: #ImperiumDesChamada
	instanceVariableNames: 'estilo'
	classVariableNames: '' poolDictionaries: '' category: 'Imperium-Cad'!

ImperiumDesEntidade subclass: #ImperiumDesViewport
	instanceVariableNames: 'caixa centro escala fator congeladas'
	classVariableNames: '' poolDictionaries: '' category: 'Imperium-Cad'!

ImperiumDesEntidade subclass: #ImperiumDesCota
	instanceVariableNames: 'tipo estilo a b r angulo texto d1 d2 medida textoEm textoGiro raio a1 a2 movido foraDaLinha pontaLivre'
	classVariableNames: '' poolDictionaries: '' category: 'Imperium-Cad'!

ImperiumDesCota comment: 'DIMENSION com o bloco da cota desenhado pelo Smalltalk (linha, chamadas, marcas e número). Aceita texto: (''<>'' = a medida), textoEm: ponto, casas pelo estilo.'!

"======================== ImperiumDesEntidade ========================"!

!ImperiumDesEntidade class methodsFor: 'criacao'!
reta: p ate: q
	^self new tipo: 'LINE' pontos: {p. q} corpo: [:w | w marca: 'AcDbLine'; ponto: 10 v: p; ponto: 11 v: q]! !

!ImperiumDesEntidade methodsFor: 'estado'!
tipo: t pontos: p corpo: umBloco
	tipoDxf := t. pontos := p. corpo := umBloco!

espaco: e camada: c
	espaco := e. camada := c!

espaco
	^espaco!

camada
	^camada!

camada: n
	camada := espaco desenho exigeCamada: n!

cor: c
	cor := c ifNotNil: [ImperiumDesenho cor: c]!

espessura: mm
	espessura := ImperiumDesenho espessura: mm!

tipo: nomeDoTipoDeLinha
	| t |
	t := espaco desenho tipoDeLinha: nomeDoTipoDeLinha.
	tipoDeLinha := t ifNil: [nomeDoTipoDeLinha] ifNotNil: [t key]!

atras
	"para trás de tudo o que está no espaço, com as hachuras"
	ehFundo := true.
	espaco troca: self paraFundo: true!

naFrente
	ehFundo := false.
	espaco troca: self paraFundo: false!

ehFundo
	^ehFundo ifNil: [false]!

tipoDxf
	^tipoDxf!

pontos
	^pontos!

laco: l
	laco := l!

laco
	"{pontos. bulges} se for contorno fechado; senão nil"
	^laco!

caixa
	^ImperiumDesenho caixaDe: pontos!

textos
	^#()!

segmentos
	^(1 to: pontos size - 1) collect: [:i | {pontos at: i. pontos at: i + 1}]!

printOn: s
	| c |
	s nextPutAll: self tipoDxf , ' [' , camada , ']'.
	c := [self caixa] on: Error do: [:e | e return: nil].
	c ifNotNil: [s nextPutAll: ' ' , (String streamContents: [:w | c do: [:n | w nextPutAll: (ImperiumDesenho numero: n casas: 3)] separatedBy: [w nextPutAll: '; ']])]! !

!ImperiumDesEntidade methodsFor: 'escrita'!
escreveEm: w dono: h
	w inicia: self tipoDxf dono: h.
	self comumEm: w.
	self corpoEm: w!

comumEm: w
	w marca: 'AcDbEntity'.
	espaco ehPapel ifTrue: [w c: 67 v: 1].
	w c: 8 v: camada.
	tipoDeLinha ifNotNil: [w c: 6 v: tipoDeLinha].
	cor ifNotNil: [
		cor first ifNotNil: [:c | w c: 62 v: c].
		cor second ifNotNil: [:c | w c: 420 v: c]].
	espessura ifNotNil: [w c: 370 v: espessura]!

corpoEm: w
	corpo value: w!

cotas
	^#()! !

"======================== ImperiumDesPolilinha ========================"!

!ImperiumDesPolilinha methodsFor: 'estado'!
pontos: p bulges: b fechada: f
	pontos := p. bulges := b. fechada := f!

tipoDxf
	^'LWPOLYLINE'!

largura: w
	"largura constante, na unidade do desenho"
	largura := w!

laco
	^fechada ifTrue: [{pontos. bulges}] ifFalse: [nil]!

caixa
	^ImperiumDesenho caixaDe: self achatada!

achatada
	^ImperiumDesPolilinha achata: pontos bulges: bulges fechada: fechada!

segmentos
	| p |
	p := self achatada.
	^(1 to: p size - 1) collect: [:i | {p at: i. p at: i + 1}]!

corpoEm: w
	w marca: 'AcDbPolyline'; c: 90 v: pontos size; c: 70 v: (fechada ifTrue: [1] ifFalse: [0]).
	largura ifNotNil: [w c: 43 v: largura].
	pontos withIndexDo: [:p :i |
		w c: 10 v: p x; c: 20 v: p y.
		bulges ifNotNil: [w c: 42 v: (bulges at: i)]]! !

!ImperiumDesPolilinha class methodsFor: 'contas'!
achata: pontos bulges: bulges fechada: fechada
	"pontos do traçado, com os arcos em trechos de até 7,5 graus"
	| s n |
	bulges ifNil: [^fechada ifTrue: [pontos , {pontos first}] ifFalse: [pontos]].
	s := OrderedCollection with: pontos first. n := pontos size.
	1 to: (fechada ifTrue: [n] ifFalse: [n - 1]) do: [:i | | p q k |
		p := pontos at: i. q := pontos at: i \\ n + 1. k := bulges at: i.
		k = 0 ifFalse: [ | c r arco |
			c := p + q / 2 + ((ImperiumDesenho normal: q - p) * ((1 - (k * k)) / (4 * k))).
			r := ImperiumDesenho norma: p - c.
			arco := k > 0
				ifTrue: [ImperiumDesenho arco: c raio: r de: (ImperiumDesenho angulo: p - c) ate: (ImperiumDesenho angulo: q - c)]
				ifFalse: [(ImperiumDesenho arco: c raio: r de: (ImperiumDesenho angulo: q - c) ate: (ImperiumDesenho angulo: p - c)) reversed].
			2 to: arco size - 1 do: [:j | s add: (arco at: j)]].
		s add: q].
	^s asArray! !

"======================== ImperiumDesTexto ========================"!

!ImperiumDesTexto methodsFor: 'estado'!
texto: t ponto: p altura: h estilo: e
	texto := t. ponto := p. altura := h. estilo := e. rotacao := 0. alinhamento := #esquerda. aperto := 1!

tipoDxf
	^'TEXT'!

texto
	^texto!

texto: t
	texto := t.
	limite ifNotNil: [self aperta]!

estilo: e
	espaco desenho fonteDe: e.
	estilo := e!

gira: graus
	rotacao := graus!

alinha: como
	(#(#esquerda #centro #direita #meio #meioEsquerda #meioDireita #topo #topoEsquerda #topoDireita) includes: como) ifFalse: [
		^ImperiumDesenho erro: 'alinhamento: ' , como printString , ' (esquerda centro direita meio meioEsquerda meioDireita topo topoEsquerda topoDireita)'].
	alinhamento := como!

cabeEm: mm
	"aperta a largura das letras para caber em mm da folha"
	limite := espaco mm: mm.
	self aperta!

aperta
	| w |
	w := (espaco desenho fonteDe: estilo) largura: texto altura: altura.
	aperto := w > limite ifTrue: [limite / w] ifFalse: [1]!

largura
	^((espaco desenho fonteDe: estilo) largura: texto altura: altura) * aperto!

codigos
	"{72. 73}"
	^{((alinhamento = #centro or: [alinhamento = #meio or: [alinhamento = #topo]]) ifTrue: [1] ifFalse: [((alinhamento endsWith: 'ireita')) ifTrue: [2] ifFalse: [0]]).
		((alinhamento beginsWith: 'meio') ifTrue: [2] ifFalse: [(alinhamento beginsWith: 'topo') ifTrue: [3] ifFalse: [0]])}!

insercao
	"canto esquerdo da linha de base (o AutoCAD não recalcula ao ler DWG do ODA)"
	| k u v |
	k := self codigos. u := ImperiumDesenho dir: rotacao. v := ImperiumDesenho normal: u.
	^ponto - (u * (self largura * (k first / 2))) - (v * (altura * (#(0 0 0.5 1) at: k second + 1)))!

quadroDoTexto
	| u v w |
	u := ImperiumDesenho dir: rotacao. v := ImperiumDesenho normal: u. w := self largura / 2.
	^{self insercao + (u * w) + (v * (altura / 2)). w. altura / 2. u. texto}!

textos
	^texto isEmpty ifTrue: [#()] ifFalse: [{self quadroDoTexto}]!

segmentos
	^#()!

caixa
	^ImperiumDesenho caixaDe: (ImperiumDesConfere new cantosDo: self quadroDoTexto)!

corpoEm: w
	self textoEm: w.
	w marca: 'AcDbText'; c: 73 v: self codigos second!

textoEm: w
	| k |
	k := self codigos.
	w marca: 'AcDbText'; ponto: 10 v: self insercao; c: 40 v: altura; c: 1 v: (w linha: texto); c: 50 v: rotacao; c: 41 v: aperto; c: 7 v: estilo; c: 72 v: k first.
	k = #(0 0) ifFalse: [w ponto: 11 v: ponto]! !

!ImperiumDesTexto methodsFor: 'copia'!
transformado: umaInsercao
	"a cópia já no lugar da inserção (texto sem espelho)"
	| n |
	n := self copy.
	n ponto: (umaInsercao leva: ponto) altura: altura * umaInsercao escalaY rotacao: rotacao + umaInsercao rotacao limite: (limite ifNotNil: [limite * umaInsercao escalaX]).
	^n!

ponto: p altura: h rotacao: g limite: l
	ponto := p. altura := h. rotacao := g. limite := l! !

"======================== ImperiumDesAtributo ========================"!

!ImperiumDesAtributo methodsFor: 'estado'!
tag: t texto: x ponto: p altura: h estilo: e
	tag := t asUppercase.
	(tag includes: $ ) ifTrue: [^ImperiumDesenho erro: 'nome de atributo com espaço: ' , t].
	self texto: x ponto: p altura: h estilo: e!

tag
	^tag!

tipoDxf
	^'ATTDEF'!

textos
	"dentro do bloco não aparece; aparece o da inserção"
	^#()!

caixa
	^{ponto x. ponto y. ponto x. ponto y}!

quadroVisivel
	^self quadroDoTexto!

corpoEm: w
	self textoEm: w.
	w marca: 'AcDbAttributeDefinition'; c: 280 v: 0; c: 3 v: tag; c: 2 v: tag; c: 70 v: 0; c: 74 v: self codigos second; c: 280 v: 1!

escreveValorEm: w dono: h camada: c
	w inicia: 'ATTRIB' dono: h.
	self comumEm: w.
	self textoEm: w.
	w marca: 'AcDbAttribute'; c: 280 v: 0; c: 2 v: tag; c: 70 v: 0; c: 74 v: self codigos second; c: 280 v: 1!

comoValorEm: e
	"a cópia passa a pertencer ao espaço da inserção; a camada segue a do atributo"
	espaco := e! !

"======================== ImperiumDesMtexto ========================"!

!ImperiumDesMtexto methodsFor: 'estado'!
texto: t ponto: p altura: h largura: w estilo: e
	texto := t. ponto := p. altura := h. largura := w. estilo := e!

tipoDxf
	^'MTEXT'!

linhas
	"as linhas como ficam depois da quebra"
	| fonte s |
	quebradas ifNotNil: [^quebradas].
	fonte := espaco desenho fonteDe: estilo. s := OrderedCollection new.
	texto linesDo: [:par | | atual |
		atual := ''.
		(par findTokens: ' ') do: [:pal | | t |
			t := atual isEmpty ifTrue: [pal] ifFalse: [atual , ' ' , pal].
			(atual isEmpty or: [(fonte largura: t altura: altura) <= (largura * 0.98)]) ifTrue: [atual := t] ifFalse: [s add: atual. atual := pal]].
		s add: atual].
	^quebradas := s asArray!

alturaTotal
	"entrelinha do AutoCAD: 5/3 da altura"
	^self linhas size - 1 * altura * 5 / 3 + altura!

caixa
	^{ponto x. ponto y - self alturaTotal. ponto x + largura. ponto y}!

textos
	| fonte |
	fonte := espaco desenho fonteDe: estilo.
	^(1 to: self linhas size) collect: [:i | | w |
		w := (fonte largura: (self linhas at: i) altura: altura) / 2.
		{ponto + (w @ (altura / -2 - (i - 1 * altura * 5 / 3))). w. altura / 2. 1.0 @ 0.0. self linhas at: i}]!

segmentos
	^#()!

corpoEm: w
	"as quebras vão gravadas: a contagem de linhas não depende da fonte do programa que abrir"
	w marca: 'AcDbMText'; ponto: 10 v: ponto; c: 40 v: altura; c: 41 v: largura * 1.1; c: 71 v: 1; c: 72 v: 5.
	w paragrafo: (String streamContents: [:s | self linhas do: [:l | s nextPutAll: (w mtexto: l)] separatedBy: [s nextPutAll: '\P']]).
	w c: 7 v: estilo; c: 11 v: 1.0; c: 21 v: 0.0; c: 31 v: 0.0; c: 73 v: 1; c: 44 v: 1.0! !

"======================== ImperiumDesHachura ========================"!

!ImperiumDesHachura methodsFor: 'estado'!
lacos: l padrao: p
	lacos := l. padrao := p. ehFundo := true.
	pontos := lacos first first!

tipoDxf
	^'HATCH'!

caixa
	^lacos inject: nil into: [:c :l | ImperiumDesenho une: c com: (ImperiumDesenho caixaDe: (ImperiumDesPolilinha achata: l first bulges: l second fechada: true))]!

segmentos
	^#()!

corpoEm: w
	w marca: 'AcDbHatch'; ponto: 10 v: 0 @ 0; c: 210 v: 0.0; c: 220 v: 0.0; c: 230 v: 1.0;
		c: 2 v: (padrao ifNil: ['SOLID'] ifNotNil: [padrao first]); c: 70 v: (padrao ifNil: [1] ifNotNil: [0]); c: 71 v: 0; c: 91 v: lacos size.
	lacos withIndexDo: [:l :i |
		w c: 92 v: (i = 1 ifTrue: [3] ifFalse: [2]); c: 72 v: (l second ifNil: [0] ifNotNil: [1]); c: 73 v: 1; c: 93 v: l first size.
		l first withIndexDo: [:p :k |
			w c: 10 v: p x; c: 20 v: p y.
			l second ifNotNil: [:b | w c: 42 v: (b at: k)]].
		w c: 97 v: 0].
	w c: 75 v: 0; c: 76 v: 1.
	padrao ifNotNil: [ | k g d |
		k := padrao third. g := padrao fourth. d := ImperiumDesenho dir: g.
		w c: 52 v: g; c: 41 v: k; c: 77 v: 0; c: 78 v: padrao second size.
		padrao second do: [:l | | base passo |
			base := (ImperiumDesenho gira: l second @ l third por: d) * k.
			passo := (ImperiumDesenho gira: l fourth @ l fifth por: (ImperiumDesenho dir: l first + g)) * k.
			w c: 53 v: l first + g; c: 43 v: base x; c: 44 v: base y; c: 45 v: passo x; c: 46 v: passo y; c: 79 v: l size - 5.
			6 to: l size do: [:i | w c: 49 v: (l at: i) * k]]].
	w c: 98 v: 1; c: 10 v: 0.0; c: 20 v: 0.0! !

"======================== ImperiumDesInsercao ========================"!

!ImperiumDesInsercao methodsFor: 'estado'!
bloco: b ponto: p
	bloco := b. ponto := p. ex := ey := 1. rotacao := 0. valores := Dictionary new!

tipoDxf
	^'INSERT'!

bloco
	^bloco!

escala: k
	ex := ey := k!

escalaX: kx y: ky
	"negativo espelha"
	ex := kx. ey := ky!

escalaX
	^ex abs!

escalaY
	^ey abs!

gira: graus
	rotacao := graus!

rotacao
	^rotacao!

atributos: pares
	| tags |
	tags := (self definicoes collect: [:a | a tag]) asSet.
	(pares isKindOf: Dictionary)
		ifTrue: [pares keysAndValuesDo: [:k :v | self poe: k valor: v tags: tags]]
		ifFalse: [pares do: [:a | self poe: a key valor: a value tags: tags]]!

poe: k valor: v tags: tags
	(tags includes: k asUppercase) ifFalse: [^ImperiumDesenho erro: 'o bloco ' , bloco nome , ' não tem o atributo ' , k printString , ' (há: ' , (String streamContents: [:s | tags asSortedCollection do: [:t | s nextPutAll: t] separatedBy: [s space]]) , ')'].
	valores at: k asUppercase put: v!

definicoes
	^bloco itens select: [:e | e isKindOf: ImperiumDesAtributo]!

atributos
	"os textos dos atributos, já no lugar"
	^self definicoes asArray collect: [:a | | n v |
		n := a transformado: self.
		n comoValorEm: espaco.
		v := valores at: a tag ifAbsent: [a texto].
		n texto: (v isString ifTrue: [v] ifFalse: [v isNumber ifTrue: [v printString] ifFalse: [v value]]).
		n]!

leva: p
	^ponto + (ImperiumDesenho gira: p x * ex @ (p y * ey) por: (ImperiumDesenho dir: rotacao))!

caixa
	| c |
	c := bloco caixa.
	c := c ifNil: [{ponto x. ponto y. ponto x. ponto y}] ifNotNil: [ImperiumDesenho caixaDe: ((ImperiumDesenho cantos: c) collect: [:p | self leva: p])].
	^self atributos inject: c into: [:t :a | a texto isEmpty ifTrue: [t] ifFalse: [ImperiumDesenho une: t com: (ImperiumDesenho caixaDe: (ImperiumDesConfere new cantosDo: a quadroVisivel))]]!

textos
	| d |
	d := ImperiumDesenho dir: rotacao.
	^(bloco itens asArray inject: #() into: [:l :e | l , (e textos collect: [:q |
			{self leva: q first. q second * ex abs. q third * ey abs. ImperiumDesenho gira: q fourth por: d. q fifth}])])
		, ((self atributos reject: [:a | a texto isEmpty]) collect: [:a | a quadroVisivel])!

segmentos
	^bloco itens asArray inject: #() into: [:l :e | e ehFundo ifTrue: [l] ifFalse: [l , (e segmentos collect: [:g | {self leva: g first. self leva: g second}])]]!

corpoEm: w
	w marca: 'AcDbBlockReference'.
	self definicoes isEmpty ifFalse: [w c: 66 v: 1].
	w c: 2 v: bloco nome; ponto: 10 v: ponto; c: 41 v: ex; c: 42 v: ey; c: 43 v: 1.0; c: 50 v: rotacao!

escreveEm: w dono: h
	| meu |
	super escreveEm: w dono: h.
	meu := w ultimo.
	self definicoes isEmpty ifFalse: [
		self atributos do: [:a | a escreveValorEm: w dono: meu camada: camada].
		w inicia: 'SEQEND' dono: meu. self comumEm: w]! !

"======================== ImperiumDesChamada ========================"!

!ImperiumDesChamada methodsFor: 'estado'!
pontos: p estilo: e
	pontos := p. estilo := e!

tipoDxf
	^'LEADER'!

corpoEm: w
	w marca: 'AcDbLeader'; c: 3 v: estilo nome; c: 71 v: 1; c: 72 v: 0; c: 73 v: 3; c: 74 v: 0; c: 75 v: 0; c: 40 v: 0.0; c: 41 v: 0.0; c: 76 v: pontos size.
	pontos do: [:p | w ponto: 10 v: p].
	w c: 210 v: 0.0; c: 220 v: 0.0; c: 230 v: 1.0; c: 211 v: 1.0; c: 221 v: 0.0; c: 231 v: 0.0! !

"======================== ImperiumDesViewport ========================"!

!ImperiumDesViewport methodsFor: 'estado'!
caixa: r centro: c escala: n fator: f
	caixa := r. centro := c. escala := n. fator := f. congeladas := OrderedCollection new!

tipoDxf
	^'VIEWPORT'!

caixa
	^caixa!

escala
	^escala!

congela: nomeOuLista
	"camadas que não aparecem nesta viewport"
	(nomeOuLista isString ifTrue: [{nomeOuLista}] ifFalse: [nomeOuLista]) do: [:n | congeladas add: (espaco desenho exigeCamada: n)]!

janelaNoModelo
	| w h |
	w := caixa third - caixa first * fator / 2. h := caixa fourth - caixa second * fator / 2.
	^{centro x - w. centro y - h. centro x + w. centro y + h}!

segmentos
	^#()!

corpoEm: w
	w viewportCentro: caixa first + caixa third / 2 @ (caixa second + caixa fourth / 2)
		largura: caixa third - caixa first altura: caixa fourth - caixa second
		id: (espaco vistas indexOf: self) + 1 vista: centro alturaDaVista: caixa fourth - caixa second * fator congeladas: congeladas marcas: 49152! !

"======================== ImperiumDesCota ========================"!

!ImperiumDesCota methodsFor: 'montagem'!
tipo: t estilo: e
	tipo := t. estilo := e. movido := false. texto := ''!

tipoDxf
	^'DIMENSION'!

de: p ate: q por: s angulo: g
	| u n |
	a := p. b := q. r := s. angulo := ImperiumDesenho legivel: g.
	u := ImperiumDesenho dir: angulo. n := ImperiumDesenho normal: u.
	d1 := a + (n * (ImperiumDesenho escalar: r - a por: n)).
	d2 := b + (n * (ImperiumDesenho escalar: r - b por: n)).
	medida := (ImperiumDesenho escalar: b - a por: u) abs.
	medida < 1.0e-9 ifTrue: [^ImperiumDesenho erro: 'cota de comprimento zero em ' , a printString].
	foraDaLinha := estilo marca = #seta and: [medida < (estilo tamanho * 2.4 * estilo fator)]!

vertice: v de: p ate: q raio: k
	r := v. a := p. b := q. raio := k.
	a1 := ImperiumDesenho angulo: a - r. a2 := ImperiumDesenho angulo: b - r.
	medida := a2 - a1 \\ 360.
	medida = 0 ifTrue: [^ImperiumDesenho erro: 'cota angular de 0 grau'].
	self arruma!

centro: c raio: k angulo: g
	r := c. raio := k. angulo := g \\ 360.
	b := r + ((ImperiumDesenho dir: g) * k). a := r - ((ImperiumDesenho dir: g) * k).
	medida := tipo = #raio ifTrue: [k] ifFalse: [2 * k].
	self arruma!

texto: t
	"troca o número; '<>' no meio vale a medida ('3 x <>')"
	texto := t.
	movido ifFalse: [self arruma]!

textoEm: p
	"põe o centro do número em p"
	textoEm := espaco ponto: p. movido := true!

estilo
	^estilo!

medida
	^medida!

textoExibido
	| m |
	m := tipo = #angular
		ifTrue: [(ImperiumDesenho numero: medida casas: estilo casasDoAngulo) , '°']
		ifFalse: [estilo prefixo , (tipo = #raio ifTrue: ['R '] ifFalse: [tipo = #diametro ifTrue: ['Ø '] ifFalse: ['']]) , (ImperiumDesenho numero: medida * estilo fatorDeMedida casas: estilo casas) , estilo sufixo].
	^texto isEmpty ifTrue: [m] ifFalse: [texto copyReplaceAll: '<>' with: m]!

nomeDoTexto
	^estilo estiloDeTexto ifNil: [espaco estiloDeTexto]!

larguraDoTexto
	^(espaco desenho fonteDe: self nomeDoTexto) largura: self textoExibido altura: estilo texto * estilo fator!

folgaAntes
	"mm livres pedidos entre o número e a marca do começo da linha (a que sobe para dentro do vão)"
	^estilo invasao + 0.4 max: 0.5!

folgaDepois
	^0.5!

cabe
	"o número cabe entre as duas marcas sem encostar"
	^self larguraDoTexto + (self folgaAntes + self folgaDepois * estilo fator) <= medida!

desvio
	"quanto o número sai do meio, no sentido da leitura, para não encostar na marca do começo; 0 = no meio"
	^(self folgaAntes * estilo fator) - (medida - self larguraDoTexto / 2) max: 0!

lado
	"1 se a linha de cota está do lado de cima (do texto) em relação ao objeto; -1 se embaixo"
	| n |
	n := ImperiumDesenho normal: (ImperiumDesenho dir: angulo).
	^(ImperiumDesenho escalar: d1 + d2 - a - b por: n) >= -1.0e-9 ifTrue: [1] ifFalse: [-1]!

arruma
	"acha o lugar do número. Linear: em cima da linha, no meio; se não cabe, para o lado de fora das chamadas, no primeiro lugar sem texto"
	| f h meio u n base |
	f := estilo fator. h := estilo texto * f.
	tipo = #angular ifTrue: [ | m |
		m := a1 + (medida / 2).
		textoGiro := ImperiumDesenho legivel: m - 90.
		^textoEm := r + ((ImperiumDesenho dir: m) * (raio + (estilo folga * f) + (h / 2)))].
	(tipo = #raio or: [tipo = #diametro]) ifTrue: [ | w cabe |
		u := ImperiumDesenho dir: angulo. textoGiro := ImperiumDesenho legivel: angulo.
		n := ImperiumDesenho normal: (ImperiumDesenho dir: textoGiro).
		w := self larguraDoTexto.
		cabe := w + (estilo tamanho + 1 * f) < medida.
		foraDaLinha := cabe not.
		meio := cabe
			ifTrue: [tipo = #raio ifTrue: [r + (u * (raio - (estilo tamanho * f) / 2))] ifFalse: [r]]
			ifFalse: [r + (u * (raio + (estilo tamanho + 1.5 * f) + (w / 2)))].
		^textoEm := meio + (n * (estilo folga * f + (h / 2)))].
	textoGiro := angulo.
	u := ImperiumDesenho dir: angulo. n := ImperiumDesenho normal: u.
	meio := d1 + d2 / 2.
	base := n * (estilo folga * f + (h / 2)).
	self cabe ifTrue: [^textoEm := meio + base + (u * self desvio)].
	self procuraLugar!

procuraLugar
	"número que não cabe entre as chamadas. Ordem: ao lado, na mesma altura, para fora da ponta livre da cadeia; embaixo (ou em cima), depois das chamadas;
	 o mesmo um pouco para o lado e um nível adiante; por fim, ao lado. Vale o primeiro sem texto nem linha; se não houver, o primeiro sem texto"
	| f h u n lado meio lat base niveis lugares outros linhas livres |
	f := estilo fator. h := estilo texto * f.
	u := ImperiumDesenho dir: angulo. n := ImperiumDesenho normal: u. lado := self lado.
	(ImperiumDesenho escalar: d2 - d1 por: u) < 0 ifTrue: [u := u negated].
	meio := d1 + d2 / 2.
	lat := u * (medida + self larguraDoTexto / 2 + (1.8 * f)).
	niveis := (0 to: 2) collect: [:i | n * lado * (estilo passagem + 0.5 * f + (h / 2) + (i * (h + (0.6 * f))))].
	lugares := OrderedCollection new.
	pontaLivre ifNil: [pontaLivre := 0].
	base := n * (estilo folga * f + (h / 2)).
	pontaLivre = 2 ifTrue: [lugares add: meio + lat + base; add: meio - lat + base].
	pontaLivre abs = 1 ifTrue: [lugares add: meio + (lat * pontaLivre) + base].
	"embaixo do próprio vão, com o centro do número ainda dentro dele; só depois ao lado, onde pareceria a medida do vizinho"
	(niveis first: 2) do: [:k | #(0 0.25 -0.25 0.5 -0.5) do: [:g | lugares add: meio + (u * (medida * g)) + k]].
	niveis do: [:k | lugares add: meio + k; add: meio + lat + k; add: meio - lat + k].
	outros := self textosVizinhos. linhas := self linhasVizinhas.
	livres := lugares select: [:p | self livre: p entre: outros].
	^textoEm := livres detect: [:p | self semLinha: p entre: linhas] ifNone: [livres isEmpty ifTrue: [lugares first] ifFalse: [livres first]]!

pontaLivre: n
	"-1 = começo da cadeia, 1 = fim, 2 = cota sozinha, 0 = no meio"
	pontaLivre := n!

reacomoda
	"depois da vista pronta: procura de novo, já com todas as linhas"
	((tipo = #linear or: [tipo = #alinhada]) and: [movido not and: [self cabe not]]) ifTrue: [self procuraLugar]!

alcance
	^40 * estilo fator + self larguraDoTexto!

textosVizinhos
	"quadros dos textos já colocados no espaço, perto daqui"
	| c alcance |
	alcance := self alcance. c := d1 + d2 / 2.
	^espaco itens asArray inject: OrderedCollection new into: [:l :e |
		(e ~~ self and: [e temTextoColocado]) ifTrue: [
			e textos do: [:q | ((q first x - c x) abs < (alcance + q second) and: [(q first y - c y) abs < (alcance + q second)]) ifTrue: [l add: q]]].
		l]!

linhasVizinhas
	| c alcance |
	alcance := self alcance. c := d1 + d2 / 2.
	^espaco itens asArray inject: OrderedCollection new into: [:l :e |
		e ehFundo ifFalse: [e segmentos do: [:g | | p q |
			p := g first. q := g second.
			((p x max: q x) > (c x - alcance) and: [(p x min: q x) < (c x + alcance) and: [(p y max: q y) > (c y - alcance) and: [(p y min: q y) < (c y + alcance)]]]) ifTrue: [l add: g]]].
		l]!

quadroEm: p
	^{p. self larguraDoTexto / 2 + (0.3 * estilo fator). estilo texto * estilo fator / 2. ImperiumDesenho dir: angulo}!

livre: p entre: outros
	| k q |
	k := ImperiumDesConfere new. q := self quadroEm: p.
	^outros noneSatisfy: [:o | k quadro: q bate: o]!

semLinha: p entre: linhas
	| k q |
	k := ImperiumDesConfere new. q := self quadroEm: p.
	^linhas noneSatisfy: [:g | k segmento: g corta: q]!

temTextoColocado
	^textoEm notNil! !

!ImperiumDesEntidade methodsFor: 'consulta'!
temTextoColocado
	"participa da busca de lugar para o número das cotas"
	^false!

temDescendente
	"a conferência desce o quadro do texto até o pé do ç e do g"
	^true! !

!ImperiumDesCota methodsFor: 'consulta'!
temDescendente
	^false! !

!ImperiumDesTexto methodsFor: 'consulta'!
temTextoColocado
	^texto notEmpty! !

!ImperiumDesCota methodsFor: 'geometria'!
textos
	^textoEm ifNil: [#()] ifNotNil: [{{textoEm. self larguraDoTexto / 2. estilo texto * estilo fator / 2. ImperiumDesenho dir: textoGiro. self textoExibido}}]!

caixa
	| p |
	p := OrderedCollection new.
	self tracos do: [:g | p addAll: g].
	self textos do: [:q | p addAll: (ImperiumDesConfere new cantosDo: q)].
	^ImperiumDesenho caixaDe: p!

segmentos
	"linhas da cota e, nas marcas oblíquas, os traços: o número de outra cota não pode encostar neles"
	^(self tracos inject: #() into: [:l :g | l , ((1 to: g size - 1) collect: [:i | {g at: i. g at: i + 1}])]) , self tracosDasMarcas!

tracosDasMarcas
	| m |
	((tipo = #linear or: [tipo = #alinhada]) and: [estilo marca = #traco or: [estilo marca = #obliquo]]) ifFalse: [^#()].
	m := (ImperiumDesenho dir: angulo + 45) * (estilo tamanho * estilo fator * 2 sqrt / 2).
	^{{d1 - m. d1 + m}. {d2 - m. d2 + m}}!

chamadaDe: p ate: d
	"linha de chamada do ponto medido à linha de cota; nil se não há distância"
	| f v k ini |
	f := estilo fator. v := d - p. k := ImperiumDesenho norma: v.
	k <= (estilo afastamento * f) ifTrue: [^nil].
	v := v / k.
	ini := p + (v * (estilo afastamento * f)).
	estilo chamadaFixa ifNotNil: [:c | k > (c * f) ifTrue: [ini := d - (v * (c * f))]].
	^{ini. d + (v * (estilo passagem * f))}!

tracos
	"linhas da cota, como listas de pontos"
	| f s u |
	f := estilo fator. s := OrderedCollection new.
	(tipo = #linear or: [tipo = #alinhada]) ifTrue: [
		(self chamadaDe: a ate: d1) ifNotNil: [:c | s add: c].
		(self chamadaDe: b ate: d2) ifNotNil: [:c | s add: c].
		foraDaLinha ifTrue: [
			u := (d2 - d1) / (ImperiumDesenho norma: d2 - d1) * (estilo tamanho * 2 * f).
			s add: {d1 - u. d1}; add: {d2. d2 + u}].
		s add: {d1. d2}].
	tipo = #angular ifTrue: [
		{a. b} do: [:p | | d |
			d := r + ((ImperiumDesenho dir: (ImperiumDesenho angulo: p - r)) * raio).
			raio > (ImperiumDesenho norma: p - r) ifTrue: [(self chamadaDe: p ate: d) ifNotNil: [:c | s add: c]]].
		s add: (ImperiumDesenho arco: r raio: raio de: a1 ate: a2)].
	(tipo = #raio or: [tipo = #diametro]) ifTrue: [
		u := ImperiumDesenho dir: angulo.
		s add: {tipo = #raio ifTrue: [r] ifFalse: [a]. foraDaLinha ifTrue: [b + (u * (estilo tamanho + 1.5 * f + self larguraDoTexto))] ifFalse: [b]}].
	^s! !

!ImperiumDesCota methodsFor: 'escrita'!
setaCheia
	"raio, diâmetro e ângulo saem sempre com seta"
	^estilo marca = #seta or: [(tipo = #linear or: [tipo = #alinhada]) not]!

desenhoEm: w dono: h
	"entidades do bloco da cota, em camada 0 e por bloco: herdam a camada da cota"
	self tracos do: [:g |
		(tipo = #angular and: [g size > 2])
			ifTrue: [w inicia: 'ARC' dono: h; comumDeBloco; marca: 'AcDbCircle'; ponto: 10 v: r; c: 40 v: raio; marca: 'AcDbArc'; c: 50 v: a1; c: 51 v: a2]
			ifFalse: [w inicia: 'LINE' dono: h; comumDeBloco; marca: 'AcDbLine'; ponto: 10 v: g first; ponto: 11 v: g second]].
	self marcasEm: w dono: h.
	w inicia: 'MTEXT' dono: h; comumDeBloco; marca: 'AcDbMText'; ponto: 10 v: textoEm; c: 40 v: estilo texto * estilo fator; c: 41 v: 0.0; c: 71 v: 5; c: 72 v: 5;
		c: 1 v: (w mtexto: self textoExibido); c: 7 v: self nomeDoTexto; c: 50 v: textoGiro \\ 360.
	self pontosDeDefinicao do: [:p | w inicia: 'POINT' dono: h; marca: 'AcDbEntity'; c: 8 v: 'Defpoints'; c: 62 v: 0; marca: 'AcDbPoint'; ponto: 10 v: p]!

noLugarPadrao
	"false = o AutoCAD mantém o número onde está ao regenerar"
	^movido not and: [tipo = #angular or: [(tipo = #linear or: [tipo = #alinhada]) and: [self cabe and: [self desvio = 0]]]]!

pontosDeDefinicao
	tipo = #angular ifTrue: [^{a. b. r}].
	tipo = #raio ifTrue: [^{r. b}].
	tipo = #diametro ifTrue: [^{a. b}].
	^{a. b. d2}!

marcasEm: w dono: h
	"{ponto. direção para onde a seta aponta}"
	| lugares t |
	t := estilo tamanho * estilo fator.
	tipo = #angular ifTrue: [ | corda |
		corda := t / raio * 90 / Float pi min: medida / 2.
		lugares := {{r + ((ImperiumDesenho dir: a1) * raio). ImperiumDesenho dir: a1 - 90 + corda}. {r + ((ImperiumDesenho dir: a2) * raio). ImperiumDesenho dir: a2 + 90 - corda}}].
	tipo = #raio ifTrue: [lugares := {{b. ImperiumDesenho dir: (foraDaLinha ifTrue: [angulo + 180] ifFalse: [angulo])}}].
	tipo = #diametro ifTrue: [lugares := {{a. ImperiumDesenho dir: angulo + 180}. {b. ImperiumDesenho dir: angulo}}].
	lugares ifNil: [ | u |
		u := (d2 - d1) / (ImperiumDesenho norma: d2 - d1).
		foraDaLinha ifTrue: [u := u negated].
		lugares := {{d1. u negated}. {d2. u}}].
	lugares do: [:l | | p u n |
		p := l first. u := l second. n := ImperiumDesenho normal: u.
		self setaCheia
			ifTrue: [ | q |
				q := {p - (u * t) + (n * (t / 6)). p - (u * t) - (n * (t / 6))}.
				w inicia: 'SOLID' dono: h; comumDeBloco; marca: 'AcDbTrace'; ponto: 10 v: q first; ponto: 11 v: q second; ponto: 12 v: p; ponto: 13 v: p]
			ifFalse: [
				w inicia: 'INSERT' dono: h; comumDeBloco; marca: 'AcDbBlockReference'; c: 2 v: '_' , estilo blocoDaMarca; ponto: 10 v: p; c: 41 v: t; c: 42 v: t; c: 43 v: t; c: 50 v: angulo \\ 360]]!

corpoEm: w
	| cod |
	cod := (Dictionary newFrom: {#linear -> 0. #alinhada -> 1. #diametro -> 3. #raio -> 4. #angular -> 5}) at: tipo.
	w marca: 'AcDbDimension'; c: 280 v: 0; c: 2 v: (w blocoDaCota: self);
		ponto: 10 v: (tipo = #raio ifTrue: [r] ifFalse: [tipo = #diametro ifTrue: [a] ifFalse: [tipo = #angular
			ifTrue: [r + ((ImperiumDesenho dir: a1 + (medida / 2)) * raio)] ifFalse: [d2]]]);
		ponto: 11 v: textoEm; c: 70 v: cod + 32 + (self noLugarPadrao ifTrue: [0] ifFalse: [128]); c: 71 v: 5; c: 42 v: (tipo = #angular ifTrue: [medida * Float pi / 180] ifFalse: [medida]).
	texto isEmpty ifFalse: [w c: 1 v: (w linha: texto)].
	w c: 3 v: estilo nome.
	(tipo = #linear or: [tipo = #alinhada]) ifTrue: [
		w marca: 'AcDbAlignedDimension'; ponto: 13 v: a; ponto: 14 v: b.
		tipo = #linear ifTrue: [w c: 50 v: angulo \\ 360; marca: 'AcDbRotatedDimension']].
	tipo = #angular ifTrue: [w marca: 'AcDb3PointAngularDimension'; ponto: 13 v: a; ponto: 14 v: b; ponto: 15 v: r].
	tipo = #raio ifTrue: [w marca: 'AcDbRadialDimension'; ponto: 15 v: b; c: 40 v: 0.0].
	tipo = #diametro ifTrue: [w marca: 'AcDbDiametricDimension'; ponto: 15 v: b; c: 40 v: 0.0].
	(self setaCheia and: [estilo marca ~= #seta]) ifTrue: [
		"marca trocada só nesta cota: DIMBLK = seta cheia"
		w c: 1001 v: 'ACAD'; c: 1000 v: 'DSTYLE'; c: 1002 v: '{'; c: 1070 v: 342; c: 1005 v: '0'; c: 1002 v: '}']! !
