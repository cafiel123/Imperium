'Imperium-Desenho-Espaco: o que se desenha (primitivas, cotas, hachuras, símbolos, quadros) e as folhas. 26/12/2026.'!

"======================== ImperiumDesEspaco ========================"!

!ImperiumDesEspaco methodsFor: 'estado'!
inicia: d nome: n
	desenho := d. nome := n. itens := OrderedCollection new. camada := '0'. origem := 0 @ 0.
	estiloDeTexto := d estilos last key!

nome
	^nome!

desenho
	^desenho!

camada
	^camada!

camada: n
	"camada corrente; tem de existir"
	camada := desenho exigeCamada: n!

escala
	^escala!

escala: n
	"vistas 1:n. É ela que converte os mm da folha (texto, seta, marca) para a unidade do modelo"
	(n isNumber and: [n > 0]) ifFalse: [^ImperiumDesenho erro: 'escala inválida: ' , n printString , ' (1:50 -> 50)'].
	escala := n!

fatorFixo
	escala := 1 / desenho base!

fator
	"unidade do desenho por mm da folha"
	escala ifNil: [^ImperiumDesenho erro: 'diga a escala da vista antes de texto, cota ou símbolo: m escala: 50'].
	^escala * desenho base!

mm: n
	"n mm da folha na unidade do desenho"
	^n * self fator!

estiloDeTexto
	^estiloDeTexto!

estiloDeTexto: n
	desenho fonteDe: n.
	estiloDeTexto := n!

estiloDeCota
	"o escolhido ou, sem escolha, o COTAn da escala corrente, criado na hora"
	| n |
	estiloDeCota ifNotNil: [^estiloDeCota].
	n := (escala isInteger or: [escala = escala rounded]) ifTrue: [escala rounded printString] ifFalse: [ImperiumDesenho numero: escala casas: 2].
	self ehPapel ifTrue: [^desenho estiloDeCota: 'COTA-FOLHA' fator: 1].
	^desenho estiloDeCota: 'COTA' , n fator: self fator!

estiloDeCota: nomeOuNil
	"nil volta ao automático"
	estiloDeCota := nomeOuNil ifNotNil: [desenho estilosDeCota detect: [:x | x nome asLowercase = nomeOuNil asLowercase]
		ifNone: [^ImperiumDesenho erro: 'estilo de cota não criado: ' , nomeOuNil printString]]!

ehPapel
	^false!

ehModelo
	^nome = '*Model_Space'!

itens
	"as do fundo (hachuras) primeiro"
	^fundo isNil ifTrue: [itens] ifFalse: [fundo , itens]!

fundo
	^fundo ifNil: [fundo := OrderedCollection new]!

caixa
	"#(x0 y0 x1 y1) do que foi desenhado; nil se vazio"
	^self caixaDe: self itens!

caixaDe: lista
	^lista inject: nil into: [:a :e | ImperiumDesenho une: a com: e caixa]!

na: p faz: umBloco
	"desloca a origem para p enquanto desenha; responde a ImperiumDesVista do que saiu"
	^self na: p escala: escala faz: umBloco!

na: p escala: n faz: umBloco
	| o e v |
	o := origem. e := escala. v := vistaEmCurso.
	vistaEmCurso := OrderedCollection new.
	^[ | c |
		n ifNotNil: [self escala: n].
		origem := o + (ImperiumDesenho ponto: p).
		umBloco value: self.
		self acomodaCotas: vistaEmCurso.
		c := self caixaDe: vistaEmCurso.
		c ifNil: [ImperiumDesenho erro: 'a vista não desenhou nada'].
		v ifNotNil: [v addAll: vistaEmCurso].
		ImperiumDesVista new caixa: c escala: escala fator: self fator] ensure: [origem := o. escala := e. vistaEmCurso := v]!

acomodaCotas
	"procura de novo o lugar dos números que não cabem entre as chamadas; o na:escala:faz: já faz isso no fim"
	self acomodaCotas: itens!

acomodaCotas: lista
	lista do: [:e | (e isKindOf: ImperiumDesCota) ifTrue: [e reacomoda]]!

camada: n faz: umBloco
	"camada só durante o bloco"
	| c |
	c := camada.
	self camada: n.
	^[umBloco value: self] ensure: [camada := c]!

ponto: p
	^(ImperiumDesenho ponto: p) + origem!

pontos: lista
	^lista asArray collect: [:p | (ImperiumDesenho ponto: p) + origem]!

poe: e funcao: f
	e espaco: self camada: (desenho camadaDe: f senao: camada).
	itens add: e.
	vistaEmCurso ifNotNil: [vistaEmCurso add: e].
	^e!

poeNoFundo: e funcao: f
	e espaco: self camada: (desenho camadaDe: f senao: camada).
	self fundo add: e.
	vistaEmCurso ifNotNil: [vistaEmCurso add: e].
	^e!

troca: e paraFundo: sim
	itens remove: e ifAbsent: [self fundo remove: e ifAbsent: []].
	sim ifTrue: [self fundo add: e] ifFalse: [itens add: e]!

retira: e
	itens remove: e ifAbsent: [self fundo remove: e ifAbsent: []].
	vistaEmCurso ifNotNil: [vistaEmCurso remove: e ifAbsent: []]!

printOn: s
	s nextPutAll: self class name , ' ' , nome , ': ' , self itens size printString , ' entidades, camada ' , camada , (escala ifNil: [''] ifNotNil: [', 1:' , escala printString])! !

!ImperiumDesEspaco methodsFor: 'primitivas'!
linha: p ate: q
	| a b |
	a := self ponto: p. b := self ponto: q.
	^self poe: (ImperiumDesEntidade new tipo: 'LINE' pontos: {a. b} corpo: [:w | w marca: 'AcDbLine'; ponto: 10 v: a; ponto: 11 v: b]) funcao: nil!

linhas: pares
	"várias linhas soltas: {{p. q}. {p. q}}; aceita também #(x0 y0 x1 y1)"
	^pares asArray collect: [:l | (ImperiumDesenho ehCaixa: l)
		ifTrue: [self linha: l first @ l second ate: l third @ l fourth]
		ifFalse: [self linha: l first ate: l second]]!

polilinha: pontos
	^self polilinha: pontos bulges: nil fechada: false!

poligono: pontos
	"polilinha fechada"
	^self polilinha: pontos bulges: nil fechada: true!

polilinha: pontos bulges: b fechada: sim
	"bulge = tg(ângulo/4) do trecho que começa no vértice; positivo = anti-horário"
	pontos size < 2 ifTrue: [^ImperiumDesenho erro: 'polilinha com menos de 2 pontos'].
	(b notNil and: [b size ~= pontos size]) ifTrue: [^ImperiumDesenho erro: 'bulges: um por vértice'].
	^self poe: (ImperiumDesPolilinha new pontos: (self pontos: pontos) bulges: b fechada: sim) funcao: nil!

retangulo: r
	"r = #(x0 y0 x1 y1)"
	^self poligono: (ImperiumDesenho cantos: r)!

retangulo: p ate: q
	| a b |
	a := ImperiumDesenho ponto: p. b := ImperiumDesenho ponto: q.
	^self retangulo: {a x. a y. b x. b y}!

circulo: centro raio: r
	| c |
	c := self ponto: centro.
	r > 0 ifFalse: [^ImperiumDesenho erro: 'raio inválido: ' , r printString].
	^(self poe: (ImperiumDesEntidade new tipo: 'CIRCLE' pontos: (ImperiumDesenho arco: c raio: r de: 0 ate: 360) corpo: [:w |
		w marca: 'AcDbCircle'; ponto: 10 v: c; c: 40 v: r]) funcao: nil)
		laco: {{c - (r @ 0). c + (r @ 0)}. #(1 1)}!

arco: centro raio: r de: a1 ate: a2
	"graus, anti-horário"
	| c |
	c := self ponto: centro.
	r > 0 ifFalse: [^ImperiumDesenho erro: 'raio inválido: ' , r printString].
	^self poe: (ImperiumDesEntidade new tipo: 'ARC' pontos: (ImperiumDesenho arco: c raio: r de: a1 ate: a2) corpo: [:w |
		w marca: 'AcDbCircle'; ponto: 10 v: c; c: 40 v: r; marca: 'AcDbArc'; c: 50 v: a1 \\ 360; c: 51 v: a2 \\ 360]) funcao: nil!

arco: centro de: p ate: q
	"o arco menor entre os dois pontos, com o raio de p"
	| c a b |
	c := ImperiumDesenho ponto: centro.
	a := ImperiumDesenho angulo: (ImperiumDesenho ponto: p) - c. b := ImperiumDesenho angulo: (ImperiumDesenho ponto: q) - c.
	b - a \\ 360 > 180 ifTrue: [ | t | t := a. a := b. b := t].
	^self arco: c raio: (ImperiumDesenho norma: (ImperiumDesenho ponto: p) - c) de: a ate: b!

elipse: centro raioX: rx raioY: ry
	^self elipse: centro raioX: rx raioY: ry gira: 0!

elipse: centro raioX: rx raioY: ry gira: ang
	^rx >= ry
		ifTrue: [self elipse: centro eixo: (ImperiumDesenho dir: ang) * rx razao: ry / rx de: 0 ate: 360]
		ifFalse: [self elipse: centro eixo: (ImperiumDesenho dir: ang + 90) * ry razao: rx / ry de: 0 ate: 360]!

elipse: centro eixo: maior razao: k de: a1 ate: a2
	"maior = vetor do semieixo maior; a1 e a2 = parâmetros em graus"
	| c u v t pts |
	c := self ponto: centro. u := ImperiumDesenho ponto: maior. v := (ImperiumDesenho normal: u) * k.
	t := a2 - a1 \\ 360. t = 0 ifTrue: [t := 360].
	pts := (0 to: 72) collect: [:i | | d | d := ImperiumDesenho dir: a1 + (t * i / 72). c + (u * d x) + (v * d y)].
	^(self poe: (ImperiumDesEntidade new tipo: 'ELLIPSE' pontos: pts corpo: [:w |
		w marca: 'AcDbEllipse'; ponto: 10 v: c; ponto: 11 v: u; c: 210 v: 0.0; c: 220 v: 0.0; c: 230 v: 1.0; c: 40 v: k.
		w c: 41 v: (a1 \\ 360) * Float pi / 180; c: 42 v: (a1 \\ 360) + t * Float pi / 180]) funcao: nil)
		laco: (t = 360 ifTrue: [{pts allButLast. nil}] ifFalse: [nil])!

solido: pontos
	"triângulo ou quadrilátero cheio (SOLID), pontos em volta"
	| p |
	p := self pontos: pontos.
	(p size between: 3 and: 4) ifFalse: [^ImperiumDesenho erro: 'solido: 3 ou 4 pontos; para mais, hachura:cor:'].
	^self poe: (ImperiumDesEntidade new tipo: 'SOLID' pontos: p , {p first} corpo: [:w |
		w marca: 'AcDbTrace'; ponto: 10 v: p first; ponto: 11 v: p second; ponto: 12 v: p last; ponto: 13 v: p third]) funcao: nil!

pontoEm: p
	| a |
	a := self ponto: p.
	^self poe: (ImperiumDesEntidade new tipo: 'POINT' pontos: {a} corpo: [:w | w marca: 'AcDbPoint'; ponto: 10 v: a]) funcao: nil!

inserir: nomeDoBloco em: p
	"entidade aceita escala: gira: atributos:"
	| b |
	b := (desenho achaBloco: nomeDoBloco) ifNil: [^ImperiumDesenho erro: 'bloco não criado: ' , nomeDoBloco printString].
	b == self ifTrue: [^ImperiumDesenho erro: 'o bloco não pode conter a si mesmo: ' , nomeDoBloco].
	^self poe: (ImperiumDesInsercao new bloco: b ponto: (self ponto: p)) funcao: nil!

inserir: nomeDoBloco em: p atributos: pares
	"{'TITULO' -> 'PLANTA BAIXA'}; atributo não informado sai com o valor padrão"
	| e |
	e := self inserir: nomeDoBloco em: p.
	[e atributos: pares] ifCurtailed: [self retira: e].
	^e! !

!ImperiumDesEspaco methodsFor: 'texto'!
texto: t em: p
	^self texto: t em: p altura: 2.5!

texto: t em: p altura: mm
	"altura em mm da folha. A entidade aceita alinha: gira: cabeEm: estilo:"
	(t includes: Character lf) ifTrue: [^ImperiumDesenho erro: 'texto com quebra de linha: use textos:em:alturas: ou mtexto:em:largura:'].
	^self poe: (ImperiumDesTexto new texto: t ponto: (self ponto: p) altura: (self mm: mm) estilo: estiloDeTexto) funcao: #textos!

texto: t em: p altura: mm alinha: como
	^(self texto: t em: p altura: mm) alinha: como!

textos: linhas em: p alturas: mm
	"linhas centradas em p, uma sobre a outra (nome, área, nível). mm = um número ou um por linha"
	| hs total y f |
	f := self fator.
	hs := mm isNumber ifTrue: [linhas collect: [:l | mm]] ifFalse: [mm].
	total := hs sum + ((linhas size - 1) * 1.6).
	y := (ImperiumDesenho ponto: p) y + (total / 2 * f).
	^(1 to: linhas size) collect: [:i | | h e |
		h := hs at: i.
		y := y - (h * f).
		e := self texto: (linhas at: i) em: (ImperiumDesenho ponto: p) x @ y altura: h alinha: #centro.
		y := y - (1.6 * f).
		e]!

mtexto: t em: p largura: mm
	^self mtexto: t em: p altura: 2.5 largura: mm!

mtexto: t em: p altura: h largura: mm
	"parágrafo com quebra automática na largura (mm da folha); p = canto superior esquerdo; aceita quebras de linha"
	^self poe: (ImperiumDesMtexto new texto: t ponto: (self ponto: p) altura: (self mm: h) largura: (self mm: mm) estilo: estiloDeTexto) funcao: #textos!

atributo: tag em: p altura: mm
	^self atributo: tag em: p altura: mm valor: ''!

atributo: tag em: p altura: mm valor: padrao
	"só em bloco; o valor vem no inserir:em:atributos:. Aceita alinha: cabeEm: gira:"
	(self ehPapel or: [self ehModelo]) ifTrue: [^ImperiumDesenho erro: 'atributo só dentro de bloco'].
	^self poe: (ImperiumDesAtributo new tag: tag texto: padrao ponto: (self ponto: p) altura: (self mm: mm) estilo: estiloDeTexto) funcao: #textos!

chamada: linhas de: ponta a: joelho
	"seta em ponta, dobra em joelho e o texto (ou lista de linhas) ao lado, para fora"
	| a b s f lista n fim |
	f := self fator. a := self ponto: ponta. b := self ponto: joelho.
	s := b x >= a x ifTrue: [1] ifFalse: [-1].
	fim := b + (3 * f * s @ 0).
	self poe: (ImperiumDesChamada new pontos: {a. b. fim} estilo: self estiloDeCota) funcao: #textos.
	lista := linhas isString ifTrue: [{linhas}] ifFalse: [linhas]. n := lista size.
	^(1 to: n) collect: [:i |
		self texto: (lista at: i) em: fim - origem + (f * s @ (n + 1 / 2 - i * 4.1 * f)) altura: 2.5 alinha: (s > 0 ifTrue: [#meioEsquerda] ifFalse: [#meioDireita])]! !

!ImperiumDesEspaco methodsFor: 'hachura'!
lacosDe: forma
	"forma: lista de pontos, #(x0 y0 x1 y1), lista de contornos (o de fora e os furos), ImperiumDesRegiao, polilinha ou círculo já desenhado. Responde {{pontos. bulges}...}"
	(forma isKindOf: ImperiumDesEntidade) ifTrue: [
		^{forma laco ifNil: [^ImperiumDesenho erro: 'contorno aberto não aceita hachura: ' , forma printString]}].
	(forma isKindOf: ImperiumDesRegiao) ifTrue: [^forma contornos collect: [:c | {self pontos: c. nil}]].
	((forma isKindOf: Rectangle) or: [ImperiumDesenho ehCaixa: forma]) ifTrue: [^{{self pontos: (ImperiumDesenho cantos: forma). nil}}].
	forma isEmpty ifTrue: [^ImperiumDesenho erro: 'hachura sem contorno'].
	((forma first isKindOf: Point) or: [forma first isCollection and: [forma first size = 2 and: [forma first first isNumber]]]) ifTrue: [
		forma size < 3 ifTrue: [^ImperiumDesenho erro: 'contorno com menos de 3 pontos'].
		^{{self pontos: forma. nil}}].
	^forma asArray inject: #() into: [:a :f | a , (self lacosDe: f)]!

hachura: forma cor: c
	"preenchimento sólido; vai para trás das linhas. Aceita naFrente"
	^(self poeNoFundo: (ImperiumDesHachura new lacos: (self lacosDe: forma) padrao: nil) funcao: #hachuras) cor: c!

hachura: forma
	"sólida, na cor da camada"
	^self hachura: forma cor: nil!

hachura: forma padrao: nomeDoPadrao
	^self hachura: forma padrao: nomeDoPadrao escala: 1 angulo: 0!

hachura: forma padrao: nomeDoPadrao escala: k angulo: g
	"padrão do acadiso.pat; escala 1 = desenho do arquivo em mm da folha (ANSI31: linhas a 3,175 mm)"
	^self poeNoFundo: (ImperiumDesHachura new lacos: (self lacosDe: forma) padrao: {nomeDoPadrao asUppercase. ImperiumDesenho padrao: nomeDoPadrao. k * self fator. g}) funcao: #hachuras!

preenche: forma cor: c contorno: nomeDaCamada
	"hachura sólida + contorno em polilinha fechada na camada dada (parede, laje, telhado em corte). Responde os contornos"
	self hachura: forma cor: c.
	^self contorna: forma camada: nomeDaCamada!

contorna: forma camada: nomeDaCamada
	^self camada: nomeDaCamada faz: [:m | (self lacosDe: forma) collect: [:l |
		self poe: (ImperiumDesPolilinha new pontos: l first bulges: l second fechada: true) funcao: nil]]! !

!ImperiumDesEspaco methodsFor: 'cotas'!
cota: p ate: q linha: r
	"alinhada aos dois pontos, com a linha de cota passando por r"
	| a b |
	a := self ponto: p. b := self ponto: q.
	a = b ifTrue: [^ImperiumDesenho erro: 'cota com os dois pontos iguais'].
	^self novaCota: #alinhada de: a ate: b por: (self ponto: r) angulo: (ImperiumDesenho angulo: b - a)!

cota: p ate: q linha: r angulo: g
	"linear girada: mede a projeção na direção g"
	^self novaCota: #linear de: (self ponto: p) ate: (self ponto: q) por: (self ponto: r) angulo: g!

cotaH: p ate: q y: y
	"horizontal, linha de cota em y"
	^self cota: p ate: q linha: (ImperiumDesenho ponto: p) x @ y angulo: 0!

cotaV: p ate: q x: x
	^self cota: p ate: q linha: x @ (ImperiumDesenho ponto: p) y angulo: 90!

novaCota: tipo de: a ate: b por: r angulo: g
	| c |
	c := self poe: (ImperiumDesCota new tipo: tipo estilo: self estiloDeCota) funcao: #cotas.
	[c de: a ate: b por: r angulo: g; pontaLivre: 2; arruma] ifCurtailed: [self retira: c].
	^c!

cotasX: xs y: y linha: yLinha
	"cadeia horizontal: pontos medidos em (x, y), linha de cota em yLinha. Texto que não cabe sai para fora da linha, sem bater nos vizinhos"
	^self cadeia: (xs collect: [:x | x @ y]) linha: xs first @ yLinha angulo: 0!

cotasY: ys x: x linha: xLinha
	^self cadeia: (ys collect: [:y | x @ y]) linha: xLinha @ ys first angulo: 90!

cadeia: pontos linha: r angulo: g
	| cs pr |
	pontos size < 2 ifTrue: [^ImperiumDesenho erro: 'cadeia com menos de 2 pontos'].
	pr := self ponto: r.
	2 to: pontos size do: [:i | (pontos at: i) = (pontos at: i - 1) ifTrue: [^ImperiumDesenho erro: 'cadeia com ponto repetido: ' , (pontos at: i) printString]].
	cs := (1 to: pontos size - 1) collect: [:i |
		(self poe: (ImperiumDesCota new tipo: #linear estilo: self estiloDeCota) funcao: #cotas)
			de: (self ponto: (pontos at: i)) ate: (self ponto: (pontos at: i + 1)) por: pr angulo: g; pontaLivre: (pontos size = 2 ifTrue: [2] ifFalse: [i = 1 ifTrue: [-1] ifFalse: [i = (pontos size - 1) ifTrue: [1] ifFalse: [0]]])].
	"primeiro as que cabem; as estreitas se ajeitam depois"
	(cs select: [:c | c cabe]) do: [:c | c arruma].
	(cs reject: [:c | c cabe]) do: [:c | c arruma].
	^cs!

cotaAngular: vertice de: p ate: q raio: r
	"ângulo anti-horário de p a q; r na unidade do desenho"
	^(self poe: (ImperiumDesCota new tipo: #angular estilo: self estiloDeCota) funcao: #cotas)
		vertice: (self ponto: vertice) de: (self ponto: p) ate: (self ponto: q) raio: r!

cotaRaio: centro raio: r angulo: g
	"R 1,50 na direção g"
	^(self poe: (ImperiumDesCota new tipo: #raio estilo: self estiloDeCota) funcao: #cotas) centro: (self ponto: centro) raio: r angulo: g!

cotaDiametro: centro raio: r angulo: g
	^(self poe: (ImperiumDesCota new tipo: #diametro estilo: self estiloDeCota) funcao: #cotas) centro: (self ponto: centro) raio: r angulo: g! !

!ImperiumDesEspaco methodsFor: 'simbolos'!
seta: p ate: q
	"linha com ponta cheia em q"
	| a b |
	a := ImperiumDesenho ponto: p. b := ImperiumDesenho ponto: q.
	^{self linha: a ate: b. self pontaEm: b dir: b - a tamanho: 2.5}!

pontaEm: p dir: v tamanho: mm
	"triângulo cheio com o bico em p"
	| u n t b |
	u := v / (ImperiumDesenho norma: v). n := ImperiumDesenho normal: u. t := self mm: mm. b := (ImperiumDesenho ponto: p) - (u * t).
	^self solido: {ImperiumDesenho ponto: p. b + (n * (t * 0.3)). b - (n * (t * 0.3))}!

nivel: z em: p
	"nível em corte ou fachada: triângulo com o bico em p, linha e o valor (+2,80; -0,15; ±0,00)"
	^self nivel: z em: p para: #direita!

nivel: z em: p para: lado
	"lado: #direita ou #esquerda, para onde vão a linha e o texto"
	| f a s |
	f := self fator. a := ImperiumDesenho ponto: p. s := lado = #esquerda ifTrue: [-1] ifFalse: [1].
	self solido: {a. a + (-1.3 * f @ (2.2 * f)). a + (1.3 * f @ (2.2 * f))}.
	self linha: a + (-1.3 * f * s @ (2.2 * f)) ate: a + (12 * f * s @ (2.2 * f)).
	^self texto: (self textoDeNivel: z) em: a + (2 * f * s @ (2.9 * f)) altura: 2.5 alinha: (s > 0 ifTrue: [#esquerda] ifFalse: [#direita])!

nivelEmPlanta: z em: p
	"círculo com cruz e quadrantes cheios, valor ao lado"
	| f a r |
	f := self fator. a := ImperiumDesenho ponto: p. r := 1.8 * f.
	self circulo: a raio: r.
	self linha: a - (r @ 0) ate: a + (r @ 0). self linha: a - (0 @ r) ate: a + (0 @ r).
	#(0 180) do: [:g | self solido: {a. a + ((ImperiumDesenho dir: g) * r). a + ((ImperiumDesenho dir: g + 45) * r). a + ((ImperiumDesenho dir: g + 90) * r)}].
	^self texto: (self textoDeNivel: z) em: a + (r + (1 * f) @ 0) altura: 2.5 alinha: #meioEsquerda!

textoDeNivel: z
	| t |
	t := ImperiumDesenho numero: z casas: 2.
	^t = '0,00' ifTrue: ['±0,00'] ifFalse: [z > 0 ifTrue: ['+' , t] ifFalse: [t]]!

corte: letra de: p ate: q seta: direcao
	"trecho da linha de corte de p a q, com a seta (vetor, ex.: 0@1) e a letra na ponta p. Um por extremo do corte"
	| a u f |
	f := self fator. a := ImperiumDesenho ponto: p.
	u := ImperiumDesenho ponto: direcao. u := u / (ImperiumDesenho norma: u).
	self linha: a ate: q.
	self linha: a ate: a + (u * (5 * f)).
	self pontaEm: a + (u * (8 * f)) dir: u tamanho: 3.5.
	^self texto: letra em: a - (u * (3.5 * f)) altura: 3.5 alinha: #meio!

porta: dobradica fechada: f aberta: a
	"folha aberta e arco de giro, pelos três pontos da planta"
	^{self linha: dobradica ate: a. self arco: dobradica de: f ate: a}!

norte: p raio: mm
	"norte para cima; para girar, faça num bloco e insira com gira:"
	| c r |
	c := ImperiumDesenho ponto: p. r := self mm: mm.
	self circulo: c raio: r.
	self solido: {c + (0 @ r). c + (-0.35 * r @ (-0.6 * r)). c + (0 @ (-0.3 * r))}.
	self poligono: {c + (0 @ r). c + (0.35 * r @ (-0.6 * r)). c + (0 @ (-0.3 * r))}.
	^self texto: 'N' em: c + (0 @ (r + (self mm: 1.2))) altura: 3.5 alinha: #centro!

titulo: t escala: n em: p
	"título de vista centrado em p (5 mm, sublinhado) e ESCALA 1:n embaixo (3,5 mm); n nil = sem escala.
	 O sublinhado fica 2,4 mm abaixo da linha de base: a cedilha e as letras g j p q y descem 1,5 mm"
	| f c e w |
	f := self fator. c := ImperiumDesenho ponto: p.
	e := self poe: (ImperiumDesTexto new texto: t ponto: (self ponto: c - (0 @ (5 * f))) altura: 5 * f estilo: estiloDeTexto) funcao: #titulos.
	e alinha: #centro.
	w := e largura / 2 + f.
	self poe: (ImperiumDesEntidade reta: (self ponto: c + (w negated @ (-7.4 * f))) ate: (self ponto: c + (w @ (-7.4 * f)))) funcao: #titulos.
	n ifNotNil: [self texto: 'ESCALA 1:' , n printString em: c - (0 @ (12.4 * f)) altura: 3.5 alinha: #centro].
	^e! !

!ImperiumDesEspaco methodsFor: 'quadros'!
quadro: titulo colunas: mms cabecalho: nomes linhas: linhas em: p
	"tabela com o canto superior esquerdo em p; larguras em mm. Texto longo aperta e depois quebra em linhas; coluna de até 30 mm sai centrada.
	 nomes nil = sem cabeçalho; titulo nil = sem título. Responde o ponto livre 5 mm abaixo"
	| f o y larg |
	f := self fator. o := ImperiumDesenho ponto: p. y := o y. larg := mms sum.
	titulo ifNotNil: [y := self tituloDeQuadro: titulo em: o].
	nomes ifNotNil: [y := self linhaDeQuadro: nomes colunas: mms x: o x y: y centro: true].
	linhas do: [:l |
		l size = mms size ifFalse: [^ImperiumDesenho erro: 'quadro: linha com ' , l size printString , ' células para ' , mms size printString , ' colunas: ' , l printString].
		y := self linhaDeQuadro: l colunas: mms x: o x y: y centro: false].
	^o x @ (y - (5 * f))!

tituloDeQuadro: t em: p
	"3,5 mm; responde o y onde começa o quadro"
	| f |
	f := self fator.
	(self poe: (ImperiumDesTexto new texto: t ponto: (self ponto: p x @ (p y - (3.5 * f))) altura: 3.5 * f estilo: estiloDeTexto) funcao: #titulos).
	^p y - (5.5 * f)!

linhaDeQuadro: celulas colunas: mms x: x0 y: y centro: sempre
	| f x alt partes |
	f := self fator.
	partes := (1 to: mms size) collect: [:i | self quebra: ((celulas at: i) ifNil: [''] ifNotNil: [:t | t isString ifTrue: [t] ifFalse: [t isInteger ifTrue: [t printString] ifFalse: [ImperiumDesenho numero: t casas: 2]]]) em: (mms at: i) - 2].
	alt := (partes inject: 1 into: [:m :c | m max: c size]) - 1 * 3.8 + 6.
	x := x0.
	1 to: mms size do: [:i | | w ls centro ty |
		w := (mms at: i) * f.
		self poe: (ImperiumDesPolilinha new pontos: (self pontos: {x @ y. x + w @ y. x + w @ (y - (alt * f)). x @ (y - (alt * f))}) bulges: nil fechada: true) funcao: #quadros.
		ls := partes at: i. centro := sempre or: [(mms at: i) <= 30].
		ty := y - (alt / 2 * f) + (ls size - 1 / 2 * 3.8 * f).
		ls do: [:t |
			t isEmpty ifFalse: [
				(self texto: t em: (centro ifTrue: [x + (w / 2)] ifFalse: [x + f]) @ ty altura: 2.5 alinha: (centro ifTrue: [#meio] ifFalse: [#meioEsquerda])) cabeEm: (mms at: i) - 1.6].
			ty := ty - (3.8 * f)].
		x := x + w].
	^y - (alt * f)!

quebra: t em: mm
	"linhas de 2,5 mm que cabem em mm; até 15% a mais fica numa linha só, apertada depois pelo cabeEm:"
	| fonte linhas atual |
	fonte := desenho fonteDe: estiloDeTexto.
	(t isEmpty or: [(fonte largura: t altura: 2.5) <= (mm * 1.15)]) ifTrue: [^{t}].
	linhas := OrderedCollection new. atual := ''.
	(t findTokens: ' ') do: [:pal | | tenta |
		tenta := atual isEmpty ifTrue: [pal] ifFalse: [atual , ' ' , pal].
		(atual isEmpty or: [(fonte largura: tenta altura: 2.5) <= mm]) ifTrue: [atual := tenta] ifFalse: [linhas add: atual. atual := pal]].
	linhas add: atual.
	^linhas asArray!

legenda: titulo itens: pares em: p
	"amostra de cor e nome: {'Alvenaria' -> #(232 140 100)}; valor em texto = padrão de hachura. Responde o ponto livre abaixo"
	| f o y |
	f := self fator. o := ImperiumDesenho ponto: p.
	y := self tituloDeQuadro: titulo em: o.
	pares do: [:a | | r |
		r := {o x. y - (5 * f). o x + (12 * f). y}.
		a value isString ifTrue: [self hachura: r padrao: a value] ifFalse: [self hachura: r cor: a value].
		self poe: (ImperiumDesPolilinha new pontos: (self pontos: (ImperiumDesenho cantos: r)) bulges: nil fechada: true) funcao: #quadros.
		self texto: a key em: o x + (15 * f) @ (y - (2.5 * f)) altura: 2.5 alinha: #meioEsquerda.
		y := y - (7 * f)].
	^o x @ (y - (3 * f))!

notas: titulo itens: textos em: p largura: mm
	"notas numeradas, com quebra na largura (mm). Responde o ponto livre abaixo"
	| o y m |
	o := ImperiumDesenho ponto: p.
	y := self tituloDeQuadro: titulo em: o.
	m := self mtexto: (String streamContents: [:s |
		textos withIndexDo: [:t :i | i > 1 ifTrue: [s newLine]. s nextPutAll: i printString , '. ' , t]]) em: o x @ y largura: mm.
	^o x @ (y - m alturaTotal - (self mm: 5))! !

"======================== ImperiumDesFolha ========================"!

!ImperiumDesFolha methodsFor: 'inicio'!
inicia: d nome: n formato: f retrato: sim
	| t |
	self inicia: d nome: n.
	formato := f asUppercase. retrato := sim. ctb := 'monochrome.ctb'. vistas := OrderedCollection new.
	t := (Dictionary newFrom: {'A0' -> #(1189 841). 'A1' -> #(841 594). 'A2' -> #(594 420). 'A3' -> #(420 297). 'A4' -> #(297 210)})
		at: formato ifAbsent: [^ImperiumDesenho erro: 'formato ' , f printString , ': use A0, A1, A2, A3 ou A4'].
	largura := sim ifTrue: [t second] ifFalse: [t first]. altura := sim ifTrue: [t first] ifFalse: [t second].
	escala := 1!

fator
	^1!

escala: n
	^ImperiumDesenho erro: 'a folha é sempre 1:1 em mm'!

ehPapel
	^true!

formato
	^formato!

largura
	^largura!

altura
	^altura!

ctb
	^ctb!

ctb: nomeDaTabela
	"padrão monochrome.ctb: cor ACI sai preta, cor #(r g b) sai na própria cor"
	ctb := nomeDaTabela!

papel
	"nome canônico no DWG To PDF.pc3"
	| m |
	m := self papelMm.
	^'ISO_full_bleed_' , formato , '_(' , m first printString , '.00_x_' , m second printString , '.00_MM)'!

girado
	"o DWG To PDF só tem A0 em pé: a folha deitada usa o papel girado 90 graus"
	^formato = 'A0' and: [retrato not]!

papelMm
	^self girado ifTrue: [{altura. largura}] ifFalse: [{largura. altura}]!

vistas
	^vistas!

interna
	"#(x0 y0 x1 y1) da moldura: 25 mm à esquerda; 10 mm (A0 e A1) ou 7 mm nos outros lados"
	| m |
	interna ifNotNil: [^interna].
	m := (#('A0' 'A1') includes: formato) ifTrue: [10] ifFalse: [7].
	^{25. m. largura - m. altura - m}!

temMoldura
	^interna notNil! !

!ImperiumDesFolha methodsFor: 'montagem'!
moldura
	"quadro da folha; responde a caixa interna"
	interna := self interna.
	self poe: (ImperiumDesPolilinha new pontos: (ImperiumDesenho cantos: interna) bulges: nil fechada: true) funcao: #molduras.
	^interna!

viewport: r centro: c escala: n
	"r = #(x0 y0 x1 y1) na folha, em mm; c = ponto do modelo no meio dela. Travada, na escala exata, em camada que não plota. Aceita congela:"
	| cam v |
	cam := desenho camadaDe: #viewports senao: nil.
	cam ifNil: [
		(desenho achaCamada: 'VIEWPORTS') ifNil: [desenho camada: 'VIEWPORTS' cor: 7 espessura: nil tipo: nil plota: false].
		cam := 'VIEWPORTS'].
	v := self poe: (ImperiumDesViewport new caixa: (ImperiumDesenho caixa: r) centro: (ImperiumDesenho ponto: c) escala: n fator: n * desenho base) funcao: nil.
	v camada: cam.
	^vistas add: v!

vista: vista centro: p titulo: t
	"viewport do tamanho da ImperiumDesVista (com 1,5 mm de folga), centrada em p, com título e escala embaixo; t nil = sem título. Responde a viewport"
	| c w h |
	c := ImperiumDesenho ponto: p.
	w := vista larguraMm / 2 + 1.5. h := vista alturaMm / 2 + 1.5.
	t ifNotNil: [self titulo: t escala: vista escala em: c x @ (c y - h - 2)].
	^self viewport: {c x - w. c y - h. c x + w. c y + h} centro: vista centro escala: vista escala!

carimbo: pares
	"carimbo padrão 178 x 50 mm no canto inferior direito da moldura. Campos: OBRA LOCAL DISCIPLINA TITULO ESCALA DATA REVISAO FOLHA NUMERO.
	 Não informados: ESCALA sai das viewports, FOLHA é o nome da folha, NUMERO é 01/04. Os três são resolvidos na gravação. Texto longo aperta para caber"
	| v n total dois |
	dois := [:x | (x < 10 ifTrue: ['0'] ifFalse: ['']) , x printString].
	(desenho achaBloco: 'CARIMBO') ifNil: [self blocoDoCarimbo].
	carimbos := pares asArray.
	v := Dictionary newFrom: pares.
	v at: 'ESCALA' ifAbsentPut: [[self escalas]].
	v at: 'FOLHA' ifAbsentPut: [nome].
	n := desenho folhas indexOf: self.
	v at: 'NUMERO' ifAbsentPut: [[total := desenho folhas size. (dois value: n) , '/' , (dois value: total)]].
	^(self inserir: 'CARIMBO' em: self interna third @ self interna second atributos: v) camada: (desenho camadaDe: #quadros senao: camada)!

escalas
	| es |
	es := OrderedCollection new.
	vistas do: [:v | (es includes: v escala) ifFalse: [es add: v escala]].
	es isEmpty ifTrue: [^'SEM ESCALA'].
	^String streamContents: [:s | es do: [:e | s nextPutAll: '1:' , e printString] separatedBy: [s nextPutAll: ' e ']]!

blocoDoCarimbo
	"origem no canto inferior direito"
	| cam |
	cam := desenho camadaDe: #quadros senao: camada.
	desenho bloco: 'CARIMBO' faz: [:b | | cel |
		b camada: cam.
		b retangulo: #(-178 0 0 50).
		b linhas: #(#(-178 38 0 38) #(-178 26 0 26) #(-178 12 0 12) #(-70 26 -70 38) #(-40 0 -40 26) #(-133 0 -133 12) #(-98 0 -98 12)).
		cel := [:rot :tag :x :y :w :h :alt |
			b texto: rot em: x + 1.5 @ (y + h - 3.6) altura: 2.5.
			(b atributo: tag em: x + (w / 2) @ (y + (h - 3.6 / 2)) altura: alt) alinha: #meio; cabeEm: w - 4].
		#(#('OBRA' 'OBRA' -178 38 178 12 4) #('LOCAL' 'LOCAL' -178 26 108 12 3) #('DISCIPLINA' 'DISCIPLINA' -70 26 70 12 3)
			#('TÍTULO' 'TITULO' -178 12 138 14 4.5) #('FOLHA' 'FOLHA' -40 12 40 14 6)
			#('ESCALA' 'ESCALA' -178 0 45 12 3) #('DATA' 'DATA' -133 0 35 12 3) #('REVISÃO' 'REVISAO' -98 0 58 12 3) #('PRANCHA' 'NUMERO' -40 0 40 12 4)) do: [:a |
				cel valueWithArguments: a]]! !

"======================== ImperiumDesConfere ========================"!

Object subclass: #ImperiumDesConfere
	instanceVariableNames: 'achados onde'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!

ImperiumDesConfere comment: 'Conferência geométrica do desenho antes de plotar: ImperiumDesenho confere. Quadro de texto = {centro. meia largura. meia altura. direção. texto}.'!

!ImperiumDesConfere methodsFor: 'conferencia'!
rode: d
	achados := OrderedCollection new.
	{d modelo} , d folhas asArray do: [:s | onde := s ehModelo ifTrue: ['Modelo'] ifFalse: [s nome]. self textosDe: s].
	d folhas do: [:f | onde := f nome. self limitesDe: f. self vistasDe: f no: d modelo].
	^ImperiumTabela colunas: #('problema' 'onde' 'o que' 'x' 'y') linhas: achados asArray!

acha: problema em: p texto: t
	achados add: {problema. onde. t. ImperiumDesenho numero: p x casas: 3. ImperiumDesenho numero: p y casas: 3}!

textosDe: s
	| qs segs |
	qs := OrderedCollection new. segs := OrderedCollection new.
	s itens do: [:e | e textos do: [:q | qs add: {q. self caixaDo: q. e}]. e ehFundo ifFalse: [e segmentos do: [:g | segs add: g]]].
	qs := qs asArray. segs := segs asArray.
	1 to: qs size do: [:i | | a ca |
		a := (qs at: i) first. ca := (qs at: i) second.
		(a fourth x < -0.001) ifTrue: [self acha: 'texto de cabeça para baixo' em: a first texto: a fifth].
		i + 1 to: qs size do: [:j | | cb |
			cb := (qs at: j) second.
			(ca first < cb third and: [cb first < ca third and: [ca second < cb fourth and: [cb second < ca fourth]]]) ifTrue: [
				(self quadro: a bate: (qs at: j) first) ifTrue: [self acha: 'texto sobre texto' em: a first texto: a fifth , ' | ' , (qs at: j) first fifth]]].
		(qs at: i) third temDescendente ifTrue: [a := self comDescendente: a. ca := self caixaDo: a].
		segs detect: [:g | | p q |
			p := g first. q := g second.
			((p x max: q x) > ca first and: [(p x min: q x) < ca third and: [(p y max: q y) > ca second and: [(p y min: q y) < ca fourth]]])
				and: [self segmento: g corta: a]] ifFound: [:g | self acha: 'texto sobre linha' em: a first texto: a fifth] ifNone: []]!

cantosDo: q
	| u v |
	u := q fourth * q second. v := (ImperiumDesenho normal: q fourth) * q third.
	^{q first - u - v. q first + u - v. q first + u + v. q first - u + v}!

comDescendente: q
	"o quadro do texto vai da linha de base ao topo das maiúsculas; com ç g j p q y, desce mais 0,29 da altura"
	| d |
	(q fifth anySatisfy: [:c | 'çÇgjpqy' includes: c]) ifFalse: [^q].
	d := q third * 0.29.
	^{q first - ((ImperiumDesenho normal: q fourth) * d). q second. q third + d. q fourth. q fifth}!

caixaDo: q
	^ImperiumDesenho caixaDe: (self cantosDo: q)!

quadro: a bate: b
	"eixos separadores dos dois retângulos"
	{a. b} do: [:r | {r fourth. ImperiumDesenho normal: r fourth} do: [:e | | pa pb |
		pa := (self cantosDo: a) collect: [:p | ImperiumDesenho escalar: p por: e].
		pb := (self cantosDo: b) collect: [:p | ImperiumDesenho escalar: p por: e].
		(pa max <= pb min or: [pb max <= pa min]) ifTrue: [^false]]].
	^true!

segmento: g corta: q
	"recorte de Liang-Barsky no sistema do texto"
	| n p d t0 t1 |
	n := ImperiumDesenho normal: q fourth.
	p := (ImperiumDesenho escalar: g first - q first por: q fourth) @ (ImperiumDesenho escalar: g first - q first por: n).
	d := (ImperiumDesenho escalar: g second - g first por: q fourth) @ (ImperiumDesenho escalar: g second - g first por: n).
	t0 := 0.0. t1 := 1.0.
	{{d x negated. p x + q second}. {d x. q second - p x}. {d y negated. p y + q third}. {d y. q third - p y}} do: [:k | | r |
		k first abs < 1.0e-12
			ifTrue: [k second <= 0 ifTrue: [^false]]
			ifFalse: [
				r := k second / k first.
				k first < 0 ifTrue: [t0 := t0 max: r] ifFalse: [t1 := t1 min: r].
				t0 >= t1 ifTrue: [^false]]].
	^true!

limitesDe: f
	| c |
	c := f temMoldura ifTrue: [f interna] ifFalse: [{0. 0. f largura. f altura}].
	f itens do: [:e | | k |
		k := e caixa.
		(k first < (c first - 0.01) or: [k second < (c second - 0.01) or: [k third > (c third + 0.01) or: [k fourth > (c fourth + 0.01)]]]) ifTrue: [
			self acha: (f temMoldura ifTrue: ['fora da moldura'] ifFalse: ['fora da folha']) em: k first @ k second texto: e printString]]!

vistasDe: f no: modelo
	| lista |
	lista := modelo itens collect: [:e | e -> e caixa].
	f vistas do: [:v | | j n |
		j := v janelaNoModelo. n := 0.
		lista do: [:a | | k dentro fora |
			k := a value.
			fora := k third <= j first or: [k first >= j third or: [k fourth <= j second or: [k second >= j fourth]]].
			dentro := k first >= (j first - 1.0e-6) and: [k second >= (j second - 1.0e-6) and: [k third <= (j third + 1.0e-6) and: [k fourth <= (j fourth + 1.0e-6)]]].
			fora ifFalse: [
				n := n + 1.
				dentro ifFalse: [self acha: 'viewport corta' em: k first @ k second texto: a key printString]]].
		n = 0 ifTrue: [self acha: 'viewport vazia' em: v caixa first @ v caixa second texto: '1:' , v escala printString]]! !
