'Imperium-Dxf-Base: geometria (pontos, matriz, caminho em Bezier), texto do DXF, fonte TrueType e CSV pt-BR do leitor de DXF do Imperium. 26/12/2026.'!

Object subclass: #ImperiumDxfGeo
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!
ImperiumDxfGeo comment: 'Contas com pontos {x. y. z} (Array de 3 Float), lado da classe.'!

Object subclass: #ImperiumDxfMatriz
	instanceVariableNames: 'ux uy uz o'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!
ImperiumDxfMatriz comment: 'Transformação afim 3D: ux uy uz são as imagens dos eixos, o é a imagem da origem. ponto: p, direcao: v, vezes: outra (aplica a outra antes).'!

Object subclass: #ImperiumDxfCaminho
	instanceVariableNames: 'inicio passos'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!
ImperiumDxfCaminho comment: 'Contorno de retas e curvas de Bezier cúbicas. passos: {fim} = reta; {c1. c2. fim} = curva. achata: dist devolve os pontos; pontosDeControle dá a caixa rápida. Mesma construção do ezdxf (path).'!

Object subclass: #ImperiumDxfTexto
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!
ImperiumDxfTexto comment: 'Limpeza dos textos do DXF (lado da classe): simples: (TEXT, ATTRIB), mtext:, limpo:, unicode:, semAcento:.'!

Object subclass: #ImperiumDxfFonte
	instanceVariableNames: 'nome bytes tabelas larguras cmap avancos unidades base altura descida'
	classVariableNames: 'Abertas'
	poolDictionaries: ''
	category: 'Imperium-Cad'!
ImperiumDxfFonte comment: 'Medidas de uma fonte TrueType lidas do arquivo (cmap, hmtx, glyf): largura do texto e altura de maiúscula, para a caixa de TEXT e MTEXT. Fonte SHX ou ausente: ARIALUNI.TTF ou arial.ttf, como o ezdxf nesta máquina.'!

Object subclass: #ImperiumDxfCsv
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!
ImperiumDxfCsv comment: 'CSV para o Excel pt-BR (lado da classe): separador ;, decimal com vírgula, UTF-8 com BOM, fim de linha CRLF. ImperiumDxfCsv gravar: caminho cabecalho: #(...) linhas: colecao casas: 3.'!

"======================== ImperiumDxfGeo ========================"!

!ImperiumDxfGeo class methodsFor: 'pontos'!
soma: a com: b
	^{(a at: 1) + (b at: 1). (a at: 2) + (b at: 2). (a at: 3) + (b at: 3)}! !

!ImperiumDxfGeo class methodsFor: 'pontos'!
de: a menos: b
	^{(a at: 1) - (b at: 1). (a at: 2) - (b at: 2). (a at: 3) - (b at: 3)}! !

!ImperiumDxfGeo class methodsFor: 'pontos'!
vetor: a vezes: k
	^{(a at: 1) * k. (a at: 2) * k. (a at: 3) * k}! !

!ImperiumDxfGeo class methodsFor: 'pontos'!
escalar: a com: b
	^((a at: 1) * (b at: 1)) + ((a at: 2) * (b at: 2)) + ((a at: 3) * (b at: 3))! !

!ImperiumDxfGeo class methodsFor: 'pontos'!
vetorial: a com: b
	^{((a at: 2) * (b at: 3)) - ((a at: 3) * (b at: 2)).
	((a at: 3) * (b at: 1)) - ((a at: 1) * (b at: 3)).
	((a at: 1) * (b at: 2)) - ((a at: 2) * (b at: 1))}! !

!ImperiumDxfGeo class methodsFor: 'pontos'!
tamanho: a
	^(self escalar: a com: a) sqrt! !

!ImperiumDxfGeo class methodsFor: 'pontos'!
unitario: a
	| t |
	t := self tamanho: a.
	t = 0.0 ifTrue: [^a].
	^self vetor: a vezes: 1.0 / t! !

!ImperiumDxfGeo class methodsFor: 'pontos'!
distancia: a ate: b
	^self tamanho: (self de: a menos: b)! !

!ImperiumDxfGeo class methodsFor: 'pontos'!
proximo: a de: b
	"igualdade com a tolerância do ezdxf: relativa 1e-9, absoluta 1e-12, coordenada a coordenada"
	1 to: 3 do: [:i | (self numero: (a at: i) perto: (b at: i)) ifFalse: [^false]].
	^true! !

!ImperiumDxfGeo class methodsFor: 'pontos'!
numero: x perto: y
	^(x - y) abs <= ((x abs max: y abs) * 1.0e-9 max: 1.0e-12)! !

!ImperiumDxfGeo class methodsFor: 'angulos'!
angulo: v
	"ângulo no plano XY, em radianos, de -pi a pi"
	((v at: 1) = 0.0 and: [(v at: 2) = 0.0]) ifTrue: [^0.0].
	^(v at: 2) asFloat arcTan: (v at: 1) asFloat! !

!ImperiumDxfGeo class methodsFor: 'angulos'!
radianos: graus
	^graus * (Float pi / 180.0)! !

!ImperiumDxfGeo class methodsFor: 'angulos'!
graus: radianos
	^radianos * (180.0 / Float pi)! !

!ImperiumDxfGeo class methodsFor: 'caixa'!
caixa: pontos
	"{xmin. ymin. xmax. ymax} ou nil"
	| x0 y0 x1 y1 |
	pontos isEmpty ifTrue: [^nil].
	x0 := x1 := pontos first at: 1.
	y0 := y1 := pontos first at: 2.
	pontos do: [:p | | x y |
		x := p at: 1. y := p at: 2.
		x < x0 ifTrue: [x0 := x]. x > x1 ifTrue: [x1 := x].
		y < y0 ifTrue: [y0 := y]. y > y1 ifTrue: [y1 := y]].
	^{x0. y0. x1. y1}! !

!ImperiumDxfGeo class methodsFor: 'caixa'!
uniao: a com: b
	a isNil ifTrue: [^b].
	b isNil ifTrue: [^a].
	^{a first min: b first. a second min: b second. a third max: b third. a fourth max: b fourth}! !

!ImperiumDxfGeo class methodsFor: 'caixa'!
centro: c
	^{(c first + c third) / 2.0. (c second + c fourth) / 2.0}! !

!ImperiumDxfGeo class methodsFor: 'caixa'!
janela: umTexto
	"'x1,y1,x2,y2' (vírgula, ponto e vírgula ou espaço; decimal com ponto) -> {xmin. ymin. xmax. ymax}; nil ou vazio -> nil"
	| v |
	(umTexto isNil or: [umTexto isEmpty]) ifTrue: [^nil].
	v := (umTexto findTokens: ',; ' , (String with: Character tab)) collect: [:t |
		[t asNumber asFloat] on: Error do: [:e | ImperiumErro signal: 'ImperiumDxfGeo janela: ''' , t , ''' não é número']].
	v size = 4 ifFalse: [ImperiumErro signal: 'ImperiumDxfGeo janela: espera x1,y1,x2,y2'].
	^{v first min: v third. v second min: v fourth. v first max: v third. v second max: v fourth}! !

!ImperiumDxfGeo class methodsFor: 'caixa'!
ponto: p dentroDe: umaJanela
	"true na borda e com janela nil"
	^umaJanela isNil or: [((p at: 1) between: umaJanela first and: umaJanela third) and: [(p at: 2) between: umaJanela second and: umaJanela fourth]]! !

"======================== ImperiumDxfMatriz ========================"!

!ImperiumDxfMatriz class methodsFor: 'criacao'!
x: a y: b z: c origem: d
	^self new setX: a y: b z: c origem: d! !

!ImperiumDxfMatriz class methodsFor: 'criacao'!
identidade
	^self x: {1.0. 0.0. 0.0} y: {0.0. 1.0. 0.0} z: {0.0. 0.0. 1.0} origem: {0.0. 0.0. 0.0}! !

!ImperiumDxfMatriz class methodsFor: 'criacao'!
translacao: v
	^self x: {1.0. 0.0. 0.0} y: {0.0. 1.0. 0.0} z: {0.0. 0.0. 1.0} origem: v! !

!ImperiumDxfMatriz class methodsFor: 'criacao'!
extrusao: n
	"OCS -> WCS pelo algoritmo do eixo arbitrário do DXF"
	| z x |
	z := ImperiumDxfGeo unitario: n.
	x := ((z at: 1) abs < (1.0 / 64.0) and: [(z at: 2) abs < (1.0 / 64.0)])
		ifTrue: [ImperiumDxfGeo vetorial: {0.0. 1.0. 0.0} com: z]
		ifFalse: [ImperiumDxfGeo vetorial: {0.0. 0.0. 1.0} com: z].
	x := ImperiumDxfGeo unitario: x.
	^self x: x y: (ImperiumDxfGeo unitario: (ImperiumDxfGeo vetorial: z com: x)) z: z origem: {0.0. 0.0. 0.0}! !

!ImperiumDxfMatriz methodsFor: 'acesso'!
setX: a y: b z: c origem: d
	ux := a. uy := b. uz := c. o := d! !

!ImperiumDxfMatriz methodsFor: 'acesso'!
ux
	^ux! !

!ImperiumDxfMatriz methodsFor: 'acesso'!
uy
	^uy! !

!ImperiumDxfMatriz methodsFor: 'acesso'!
uz
	^uz! !

!ImperiumDxfMatriz methodsFor: 'acesso'!
origem
	^o! !

!ImperiumDxfMatriz methodsFor: 'contas'!
ponto: p
	| x y z |
	x := p at: 1. y := p at: 2. z := p at: 3.
	^{((ux at: 1) * x) + ((uy at: 1) * y) + ((uz at: 1) * z) + (o at: 1).
	((ux at: 2) * x) + ((uy at: 2) * y) + ((uz at: 2) * z) + (o at: 2).
	((ux at: 3) * x) + ((uy at: 3) * y) + ((uz at: 3) * z) + (o at: 3)}! !

!ImperiumDxfMatriz methodsFor: 'contas'!
direcao: p
	| x y z |
	x := p at: 1. y := p at: 2. z := p at: 3.
	^{((ux at: 1) * x) + ((uy at: 1) * y) + ((uz at: 1) * z).
	((ux at: 2) * x) + ((uy at: 2) * y) + ((uz at: 2) * z).
	((ux at: 3) * x) + ((uy at: 3) * y) + ((uz at: 3) * z)}! !

!ImperiumDxfMatriz methodsFor: 'contas'!
vezes: outra
	"a composta que aplica a outra primeiro e depois esta"
	^self class x: (self direcao: outra ux) y: (self direcao: outra uy) z: (self direcao: outra uz) origem: (self ponto: outra origem)! !

!ImperiumDxfMatriz methodsFor: 'consultas'!
uniforme
	"true se um círculo do plano XY continua círculo"
	| a b |
	a := ImperiumDxfGeo tamanho: ux. b := ImperiumDxfGeo tamanho: uy.
	^(a - b) abs <= ((a max: b) * 1.0e-6) and: [(ImperiumDxfGeo escalar: ux com: uy) abs <= (a * b * 1.0e-6)]! !

!ImperiumDxfMatriz methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'ImperiumDxfMatriz x: '; print: ux; nextPutAll: ' y: '; print: uy; nextPutAll: ' origem: '; print: o! !

"======================== ImperiumDxfCaminho ========================"!

!ImperiumDxfCaminho class methodsFor: 'criacao'!
em: umPonto
	^self new setInicio: umPonto! !

!ImperiumDxfCaminho class methodsFor: 'criacao'!
pontos: lista fechado: fechado
	| c |
	lista isEmpty ifTrue: [^self new].
	c := self em: lista first.
	2 to: lista size do: [:i | (ImperiumDxfGeo proximo: c fim de: (lista at: i)) ifFalse: [c reta: (lista at: i)]].
	fechado ifTrue: [c fecha].
	^c! !

!ImperiumDxfCaminho class methodsFor: 'criacao'!
elipse: c u: u v: v de: s ate: e
	"arco c + u cos t + v sen t, t de s a e (radianos, e > s), em curvas de até 90 graus"
	| delta n passo k ang p0 p1 cam pt |
	delta := e - s.
	delta abs < 1.0e-9 ifTrue: [^self new].
	n := (delta / Float pi * 2.0) ceiling max: 1.
	passo := delta / n.
	k := 4.0 / 3.0 * (passo / 4.0) tan.
	pt := [:x :y | {(c at: 1) + ((u at: 1) * x) + ((v at: 1) * y).
		(c at: 2) + ((u at: 2) * x) + ((v at: 2) * y).
		(c at: 3) + ((u at: 3) * x) + ((v at: 3) * y)}].
	ang := s.
	p1 := {ang cos. ang sin}.
	cam := self em: (pt value: p1 first value: p1 second).
	n timesRepeat: [
		p0 := p1.
		ang := ang + passo.
		p1 := {ang cos. ang sin}.
		cam curva: (pt value: p0 first - (p0 second * k) value: p0 second + (p0 first * k))
			com: (pt value: p1 first + (p1 second * k) value: p1 second - (p1 first * k))
			ate: (pt value: p1 first value: p1 second)].
	^cam! !

!ImperiumDxfCaminho class methodsFor: 'criacao'!
polilinha: pontos bulges: bulges fechada: fechada
	"pontos no OCS com z = elevação; bulge i é o do trecho i -> i+1"
	| cam ant b |
	pontos isEmpty ifTrue: [^self new].
	cam := self em: pontos first.
	ant := bulges first.
	2 to: pontos size do: [:i |
		cam trecho: ant ate: (pontos at: i).
		ant := bulges at: i].
	(fechada and: [(self exato: cam inicio igual: cam fim) not]) ifTrue: [
		b := ant.
		cam trecho: b ate: cam inicio].
	^cam! !

!ImperiumDxfCaminho class methodsFor: 'criacao'!
exato: a igual: b
	"igualdade só relativa (1e-9), como o ezdxf faz ao fechar polilinha"
	1 to: 3 do: [:i | | x y |
		x := a at: i. y := b at: i.
		(x - y) abs <= ((x abs max: y abs) * 1.0e-9) ifFalse: [^false]].
	^true! !

!ImperiumDxfCaminho class methodsFor: 'criacao'!
arcoDe: p1 ate: p2 bulge: b
	"{centro. raio. ângulo inicial. ângulo final} em radianos, anti-horário; ângulos de 0 a 2pi, final > inicial"
	| dx dy r a c a1 a2 tau |
	dx := (p2 at: 1) - (p1 at: 1). dy := (p2 at: 2) - (p1 at: 2).
	r := ((dx * dx) + (dy * dy)) sqrt * (1.0 + (b * b)) / 4.0 / b.
	a := (dy arcTan: dx) + (Float pi / 2.0) - (b arcTan * 2.0).
	c := {(p1 at: 1) + (r * a cos). (p1 at: 2) + (r * a sin). p1 at: 3}.
	a1 := ((p1 at: 2) - (c at: 2)) arcTan: (p1 at: 1) - (c at: 1).
	a2 := ((p2 at: 2) - (c at: 2)) arcTan: (p2 at: 1) - (c at: 1).
	b < 0 ifTrue: [ | t | t := a1. a1 := a2. a2 := t].
	tau := Float pi * 2.0.
	a1 := a1 \\ tau. a2 := a2 \\ tau.
	a1 > a2 ifTrue: [a2 := a2 + tau].
	^{c. r abs. a1. a2}! !

!ImperiumDxfCaminho class methodsFor: 'spline'!
spline: grau nos: nos pontos: ctrl pesos: pesos
	"B-spline em curvas de Bezier: exata quando é cúbica, sem peso e presa nas pontas; aproximada (nível 4 do ezdxf) nos outros casos"
	| ordem presa ks |
	ordem := grau + 1.
	ks := nos.
	ks isEmpty ifTrue: [
		ks := (1 to: ctrl size + ordem) collect: [:i | ((i - ordem max: 0) min: ctrl size - ordem + 1) asFloat / (ctrl size - ordem + 1)]].
	ks size = (ctrl size + ordem) ifFalse: [^self new].
	(ks first = 0.0) ifFalse: [ | a z | a := ks first. z := ks last - a. ks := ks collect: [:k | (k - a) / z]].
	presa := (1 to: ordem) allSatisfy: [:i | (ks at: i) = ks first and: [(ks at: ks size + 1 - i) = ks last]].
	^(grau = 3 and: [pesos isEmpty and: [presa]])
		ifTrue: [self cubica: ctrl nos: ks]
		ifFalse: [self aproxima: ctrl nos: ks grau: grau pesos: pesos]! !

!ImperiumDxfCaminho class methodsFor: 'spline'!
cubica: ctrl nos: ks
	"The NURBS Book, algoritmo A5.6, grau 3"
	| p m a b bez prox alfas mult i cam fim k0 |
	k0 := [:j | ks at: j + 1].
	p := 3.
	m := ctrl size + p.
	a := p. b := p + 1.
	alfas := Array new: 8 withAll: 0.0.
	bez := (1 to: 4) collect: [:j | ctrl at: j].
	cam := self em: ctrl first.
	[b < m] whileTrue: [
		prox := Array new: 4 withAll: {0.0. 0.0. 0.0}.
		i := b.
		[b < m and: [ImperiumDxfGeo numero: (k0 value: b + 1) perto: (k0 value: b)]] whileTrue: [b := b + 1].
		mult := b - i + 1.
		mult < p ifTrue: [ | numer r |
			numer := (k0 value: b) - (k0 value: a).
			p to: mult + 1 by: -1 do: [:j | alfas at: j - mult put: numer / ((k0 value: a + j) - (k0 value: a))].
			r := p - mult.
			1 to: r do: [:j | | salva s |
				salva := r - j. s := mult + j.
				p to: s by: -1 do: [:k | | al |
					al := alfas at: k - s + 1.
					bez at: k + 1 put: (ImperiumDxfGeo soma: (ImperiumDxfGeo vetor: (bez at: k + 1) vezes: al) com: (ImperiumDxfGeo vetor: (bez at: k) vezes: 1.0 - al))].
				b < m ifTrue: [prox at: salva + 1 put: (bez at: p + 1)]]].
		fim := bez.
		cam curva: (fim at: 2) com: (fim at: 3) ate: (fim at: 4).
		b < m ifTrue: [
			(p - mult max: 0) to: p do: [:q | prox at: q + 1 put: (ctrl at: b - p + q + 1)].
			a := b. b := b + 1.
			bez := prox]].
	^cam! !

!ImperiumDxfCaminho class methodsFor: 'spline'!
ponto: t nos: ks grau: p pontos: ctrl pesos: pesos
	"algoritmo de De Boor, com pesos"
	| k d n |
	n := ctrl size.
	k := p + 1.
	[k < n and: [t >= (ks at: k + 1)]] whileTrue: [k := k + 1].
	d := (0 to: p) collect: [:j | | w q |
		q := ctrl at: k - p + j.
		w := pesos isEmpty ifTrue: [1.0] ifFalse: [pesos at: k - p + j].
		{(q at: 1) * w. (q at: 2) * w. (q at: 3) * w. w}].
	1 to: p do: [:r |
		p to: r by: -1 do: [:j | | a den i |
			i := j + k - p.
			den := (ks at: i + 1 + p - r) - (ks at: i).
			a := den = 0.0 ifTrue: [0.0] ifFalse: [(t - (ks at: i)) / den].
			d at: j + 1 put: ((1 to: 4) collect: [:c | ((d at: j) at: c) * (1.0 - a) + (((d at: j + 1) at: c) * a)])]].
	d := d at: p + 1.
	^{d first / d fourth. d second / d fourth. d third / d fourth}! !

!ImperiumDxfCaminho class methodsFor: 'spline'!
aproxima: ctrl nos: ks grau: p pesos: pesos
	"parâmetros pela distância entre os pontos de controle, 3 subdivisões, e interpolação de Bezier"
	| ts soma total pts |
	total := 0.0.
	2 to: ctrl size do: [:i | total := total + (ImperiumDxfGeo distancia: (ctrl at: i) ate: (ctrl at: i - 1))].
	total = 0.0 ifTrue: [^self new].
	ts := OrderedCollection with: 0.0. soma := 0.0.
	2 to: ctrl size do: [:i |
		soma := soma + (ImperiumDxfGeo distancia: (ctrl at: i) ate: (ctrl at: i - 1)).
		ts add: soma / total].
	ts at: ts size put: 1.0.
	3 timesRepeat: [ | novo |
		novo := OrderedCollection new.
		1 to: ts size - 1 do: [:i | novo add: (ts at: i); add: (ts at: i) + (ts at: i + 1) / 2.0].
		novo add: ts last. ts := novo].
	pts := ts collect: [:t | self ponto: t * ks last nos: ks grau: p pontos: ctrl pesos: pesos].
	^self interpola: pts asArray! !

!ImperiumDxfCaminho class methodsFor: 'spline'!
interpola: pts
	"curva de Bezier que passa pelos pontos (sistema tridiagonal)"
	| n a b c d g cp1 cp2 cam |
	pts size < 3 ifTrue: [^self pontos: pts fechado: false].
	g := ImperiumDxfGeo.
	n := pts size - 1.
	b := Array new: n withAll: 4.0. a := Array new: n withAll: 1.0. c := Array new: n withAll: 1.0.
	b at: 1 put: 2.0. b at: n put: 7.0. a at: n put: 2.0.
	d := (1 to: n) collect: [:i |
		i = 1
			ifTrue: [g soma: pts first com: (g vetor: pts second vezes: 2.0)]
			ifFalse: [i = n
				ifTrue: [g soma: (g vetor: (pts at: n) vezes: 8.0) com: (pts at: n + 1)]
				ifFalse: [g vetor: (g soma: (g vetor: (pts at: i) vezes: 2.0) com: (pts at: i + 1)) vezes: 2.0]]].
	2 to: n do: [:i | | w |
		w := (a at: i) / (b at: i - 1).
		b at: i put: (b at: i) - (w * (c at: i - 1)).
		d at: i put: (g de: (d at: i) menos: (g vetor: (d at: i - 1) vezes: w))].
	cp1 := Array new: n.
	cp1 at: n put: (g vetor: (d at: n) vezes: 1.0 / (b at: n)).
	n - 1 to: 1 by: -1 do: [:i | cp1 at: i put: (g vetor: (g de: (d at: i) menos: (g vetor: (cp1 at: i + 1) vezes: (c at: i))) vezes: 1.0 / (b at: i))].
	cp2 := (1 to: n) collect: [:i | i < n
		ifTrue: [g de: (g vetor: (pts at: i + 1) vezes: 2.0) menos: (cp1 at: i + 1)]
		ifFalse: [g vetor: (g soma: (cp1 at: n) com: (pts at: n + 1)) vezes: 0.5]].
	cam := self em: pts first.
	1 to: n do: [:i | cam curva: (cp1 at: i) com: (cp2 at: i) ate: (pts at: i + 1)].
	^cam! !

!ImperiumDxfCaminho methodsFor: 'montagem'!
setInicio: p
	inicio := p. passos := OrderedCollection new! !

!ImperiumDxfCaminho methodsFor: 'montagem'!
reta: p
	passos add: {p}! !

!ImperiumDxfCaminho methodsFor: 'montagem'!
curva: c1 com: c2 ate: p
	passos add: {c1. c2. p}! !

!ImperiumDxfCaminho methodsFor: 'montagem'!
trecho: bulge ate: p
	| q arco u v cam |
	q := self fim.
	bulge abs < 1.0e-6 ifTrue: [^self reta: p].
	(self class exato: q igual: p) ifTrue: [^self].
	arco := self class arcoDe: q ate: p bulge: bulge.
	u := {arco second. 0.0. 0.0}. v := {0.0. arco second. 0.0}.
	cam := self class elipse: arco first u: u v: v de: arco third ate: arco fourth.
	bulge < 0 ifTrue: [cam := cam invertido].
	passos addAll: cam passos! !

!ImperiumDxfCaminho methodsFor: 'montagem'!
fecha
	passos isNil ifTrue: [^self].
	self fechado ifFalse: [self reta: inicio]! !

!ImperiumDxfCaminho methodsFor: 'montagem'!
anexa: outro
	"liga o outro no fim deste (com uma reta se houver vão)"
	(ImperiumDxfGeo proximo: self fim de: outro inicio) ifFalse: [self reta: outro inicio].
	passos addAll: outro passos! !

!ImperiumDxfCaminho methodsFor: 'acesso'!
inicio
	^inicio! !

!ImperiumDxfCaminho methodsFor: 'acesso'!
passos
	^passos ifNil: [#()]! !

!ImperiumDxfCaminho methodsFor: 'acesso'!
fim
	^passos isEmpty ifTrue: [inicio] ifFalse: [passos last last]! !

!ImperiumDxfCaminho methodsFor: 'acesso'!
vazio
	^passos isNil or: [passos isEmpty]! !

!ImperiumDxfCaminho methodsFor: 'acesso'!
fechado
	^ImperiumDxfGeo proximo: inicio de: self fim! !

!ImperiumDxfCaminho methodsFor: 'acesso'!
temCurva
	^self passos anySatisfy: [:p | p size = 3]! !

!ImperiumDxfCaminho methodsFor: 'contas'!
invertido
	| novo ant |
	self vazio ifTrue: [^self].
	novo := self class em: self fim.
	passos size to: 1 by: -1 do: [:i | | p |
		p := passos at: i.
		ant := i = 1 ifTrue: [inicio] ifFalse: [(passos at: i - 1) last].
		p size = 1 ifTrue: [novo reta: ant] ifFalse: [novo curva: p second com: p first ate: ant]].
	^novo! !

!ImperiumDxfCaminho methodsFor: 'contas'!
transformadoPor: m
	| novo |
	(m isNil or: [inicio isNil]) ifTrue: [^self].
	novo := self class em: (m ponto: inicio).
	passos do: [:p | novo passos add: (p collect: [:q | m ponto: q])].
	^novo! !

!ImperiumDxfCaminho methodsFor: 'contas'!
pontosDeControle
	| r |
	self vazio ifTrue: [^#()].
	r := OrderedCollection with: inicio.
	passos do: [:p | r addAll: p].
	^r! !

!ImperiumDxfCaminho methodsFor: 'contas'!
achata: dist
	"pontos {x. y. z}; toda curva com no mínimo 4 trechos e flecha menor que dist"
	| r ant |
	self vazio ifTrue: [^#()].
	r := OrderedCollection with: inicio.
	ant := inicio.
	passos do: [:p |
		p size = 1 ifTrue: [r add: p first] ifFalse: [self curva: ant passo: p dist: dist em: r].
		ant := p last].
	^r asArray! !

!ImperiumDxfCaminho methodsFor: 'contas'!
curva: p0 passo: p dist: dist em: r
	| t0 t1 ini fim pilha ponto q1 q2 q3 segue |
	q1 := ImperiumDxfGeo de: (p at: 1) menos: p0. q2 := ImperiumDxfGeo de: (p at: 2) menos: p0. q3 := ImperiumDxfGeo de: (p at: 3) menos: p0.
	ponto := [:t | | s b c d |
		s := 1.0 - t. b := 3.0 * s * s * t. c := 3.0 * s * (t * t). d := t * t * t.
		{(q1 at: 1) * b + ((q2 at: 1) * c) + ((q3 at: 1) * d) + (p0 at: 1).
		(q1 at: 2) * b + ((q2 at: 2) * c) + ((q3 at: 2) * d) + (p0 at: 2).
		(q1 at: 3) * b + ((q2 at: 3) * c) + ((q3 at: 3) * d) + (p0 at: 3)}].
	t0 := 0.0. ini := p0. pilha := OrderedCollection new.
	[t0 < 1.0] whileTrue: [
		t1 := t0 + 0.25.
		fim := t1 >= 0.999999999 ifTrue: [t1 := 1.0. p at: 3] ifFalse: [ponto value: t1].
		segue := true.
		[segue] whileTrue: [ | tm m meio |
			tm := t0 + t1 * 0.5.
			m := ponto value: tm.
			meio := ImperiumDxfGeo vetor: (ImperiumDxfGeo soma: ini com: fim) vezes: 0.5.
			(ImperiumDxfGeo distancia: meio ate: m) < dist
				ifTrue: [
					r add: fim.
					t0 := t1. ini := fim.
					pilha isEmpty ifTrue: [segue := false] ifFalse: [ | topo | topo := pilha removeLast. t1 := topo first. fim := topo second]]
				ifFalse: [
					pilha addLast: {t1. fim}.
					t1 := tm. fim := m]]]! !

!ImperiumDxfCaminho methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'ImperiumDxfCaminho '; print: self passos size; nextPutAll: ' trechos'.
	(self vazio not and: [self fechado]) ifTrue: [aStream nextPutAll: ', fechado']! !

"======================== ImperiumDxfTexto ========================"!

!ImperiumDxfTexto class methodsFor: 'decodificacao'!
unicode: umTexto
	"troca \U+XXXX pelo caractere"
	| i s n ini cp |
	(i := umTexto findString: '\U+' startingAt: 1) = 0 ifTrue: [^umTexto].
	s := WriteStream on: String new. n := umTexto size. ini := 1.
	[i > 0] whileTrue: [
		cp := i + 6 <= n ifTrue: [self hexa: umTexto de: i + 3 ate: i + 6] ifFalse: [nil].
		cp isNil
			ifTrue: [s nextPutAll: (umTexto copyFrom: ini to: i + 2). ini := i + 3]
			ifFalse: [s nextPutAll: (umTexto copyFrom: ini to: i - 1); nextPut: (Character codePoint: cp). ini := i + 7].
		i := ini > n ifTrue: [0] ifFalse: [umTexto findString: '\U+' startingAt: ini]].
	ini <= n ifTrue: [s nextPutAll: (umTexto copyFrom: ini to: n)].
	^s contents! !

!ImperiumDxfTexto class methodsFor: 'decodificacao'!
hexa: t de: a ate: b
	| v |
	v := 0.
	a to: b do: [:i | | d |
		d := '0123456789ABCDEF' indexOf: (t at: i) asUppercase.
		d = 0 ifTrue: [^nil].
		v := v * 16 + d - 1].
	^v! !

!ImperiumDxfTexto class methodsFor: 'decodificacao'!
circunflexo: t
	"^J -> quebra, ^I -> tabulação, '^ ' -> ^"
	| s i |
	(t includes: $^) ifFalse: [^t].
	s := WriteStream on: String new. i := 1.
	[i <= t size] whileTrue: [
		((t at: i) = $^ and: [i < t size])
			ifTrue: [s nextPut: (Character codePoint: ((t at: i + 1) codePoint - 64) \\ 126). i := i + 2]
			ifFalse: [s nextPut: (t at: i). i := i + 1]].
	^s contents! !

!ImperiumDxfTexto class methodsFor: 'limpeza'!
especial: umCaractere
	"letra depois de %% -> símbolo, ou nil"
	| c |
	c := umCaractere asLowercase.
	c = $c ifTrue: [^Character codePoint: 216].
	c = $d ifTrue: [^Character codePoint: 176].
	c = $p ifTrue: [^Character codePoint: 177].
	^nil! !

!ImperiumDxfTexto class methodsFor: 'limpeza'!
simples: umTexto
	"conteúdo de TEXT, ATTRIB e ATTDEF sem os códigos %%"
	| t s i n e |
	((umTexto includes: $%) or: [umTexto includes: $^]) ifFalse: [^umTexto].
	t := (self circunflexo: umTexto) reject: [:c | c codePoint = 10 or: [c codePoint = 13]].
	[t notEmpty and: [t last = $^]] whileTrue: [t := t copyFrom: 1 to: t size - 1].
	s := WriteStream on: String new. i := 1. n := t size.
	[i <= n] whileTrue: [
		((t at: i) = $% and: [i + 2 <= n and: [(t at: i + 1) = $%]])
			ifTrue: [
				(e := self especial: (t at: i + 2))
					ifNotNil: [s nextPut: e. i := i + 3]
					ifNil: [('kouKOU' includes: (t at: i + 2)) ifTrue: [i := i + 3] ifFalse: [s nextPut: $%. i := i + 1]]]
			ifFalse: [s nextPut: (t at: i). i := i + 1]].
	^s contents! !

!ImperiumDxfTexto class methodsFor: 'limpeza'!
mtext: umTexto
	"conteúdo de MTEXT sem os códigos; \P vira quebra de linha"
	| t s i n c fim |
	t := self circunflexo: umTexto.
	((t includes: $\) or: [(t includes: ${) or: [(t includes: $}) or: [t includes: $%]]]) ifFalse: [^t].
	s := WriteStream on: String new. i := 1. n := t size.
	[i <= n] whileTrue: [
		c := t at: i. i := i + 1.
		c = $\
			ifTrue: [
				i > n ifFalse: [
					c := t at: i. i := i + 1.
					('\{}' includes: c)
						ifTrue: [s nextPut: c]
						ifFalse: [('PNLlOoKkX' includes: c)
							ifTrue: [
								c = $P ifTrue: [s nextPut: Character lf].
								c = $N ifTrue: [s nextPut: $ ]]
							ifFalse: [
								fim := c = $; ifTrue: [i - 1] ifFalse: [t indexOf: $; startingAt: i ifAbsent: [0]].
								fim = 0
									ifTrue: [
										c = $S ifTrue: [s nextPutAll: (t copyFrom: i to: n)].
										s nextPut: $\; nextPut: c]
									ifFalse: [
										c = $S ifTrue: [s nextPutAll: (t copyFrom: i to: fim - 1)].
										i := fim + 1]]]]]
			ifFalse: [
				(c = ${ or: [c = $}]) ifFalse: [
					(c = $% and: [i <= n and: [(t at: i) = $%]])
						ifTrue: [
							i := i + 1.
							i <= n ifTrue: [
								c := t at: i. i := i + 1.
								(self especial: c) ifNotNil: [:e | s nextPut: e] ifNil: [s nextPutAll: '%%'; nextPut: c]]]
						ifFalse: [s nextPut: c]]]].
	^s contents! !

!ImperiumDxfTexto class methodsFor: 'limpeza'!
branco: c
	| p |
	p := c codePoint.
	p > 160 ifFalse: [^p = 32 or: [(p between: 9 and: 13) or: [(p between: 28 and: 31) or: [p = 133 or: [p = 160]]]]].
	^(p between: 8192 and: 8202) or: [#(5760 8232 8233 8239 8287 12288) includes: p]! !

!ImperiumDxfTexto class methodsFor: 'limpeza'!
umaLinha: umTexto
	"brancos seguidos viram um espaço, sem espaço nas pontas"
	| s pendente |
	s := WriteStream on: String new. pendente := false.
	umTexto do: [:c |
		(self branco: c)
			ifTrue: [pendente := s position > 0]
			ifFalse: [pendente ifTrue: [s space. pendente := false]. s nextPut: c]].
	^s contents! !

!ImperiumDxfTexto class methodsFor: 'limpeza'!
limpo: umTexto
	"o texto_limpo do cad_comum.py depois da retirada dos códigos: %%c %%d %%p e brancos"
	| t |
	t := umTexto.
	(t includes: $%) ifTrue: [
		t := (((((t copyReplaceAll: '%%c' with: 'Ø') copyReplaceAll: '%%C' with: 'Ø') copyReplaceAll: '%%d' with: '°')
			copyReplaceAll: '%%D' with: '°') copyReplaceAll: '%%p' with: '±') copyReplaceAll: '%%P' with: '±'].
	^self umaLinha: t! !

!ImperiumDxfTexto class methodsFor: 'limpeza'!
semAcento: umTexto
	"maiúsculas sem acento (busca que não diferencia caixa nem acento)"
	| de para |
	de := 'ÀÁÂÃÄÅÇÈÉÊËÌÍÎÏÑÒÓÔÕÖÙÚÛÜÝàáâãäåçèéêëìíîïñòóôõöùúûüýÿ'.
	para := 'AAAAAACEEEEIIIINOOOOOUUUUYaaaaaaceeeeiiiinooooouuuuyy'.
	^(umTexto collect: [:c | | i | c codePoint < 128 ifTrue: [c] ifFalse: [i := de indexOf: c. i = 0 ifTrue: [c] ifFalse: [para at: i]]]) asUppercase! !

"======================== ImperiumDxfFonte ========================"!

!ImperiumDxfFonte class methodsFor: 'acesso'!
de: umNome
	"fonte pelo nome do arquivo gravado no estilo de texto; nil se nem a reserva existir"
	| chave |
	Abertas isNil ifTrue: [Abertas := Dictionary new].
	chave := umNome asLowercase.
	^Abertas at: chave ifAbsent: [ | f cam |
		cam := self arquivoDe: chave.
		f := cam ifNotNil: [self new abre: cam].
		Abertas at: chave put: f.
		f]! !

!ImperiumDxfFonte class methodsFor: 'acesso'!
arquivoDe: umNome
	| pastas curto |
	pastas := {(ImperiumWin32 variavel: 'WINDIR') , '\Fonts\'. (ImperiumWin32 variavel: 'LOCALAPPDATA') , '\Microsoft\Windows\Fonts\'}.
	curto := (umNome findTokens: '\/') ifEmpty: [''] ifNotEmpty: [:p | p last].
	"nome sem extensão (TXT, ROMANS…): a versão TrueType que o AutoCAD instala, a mesma escolha do ezdxf"
	curto := (Dictionary newFrom: {'txt' -> 'txt_IV25.ttf'. 'romans' -> 'romans_IV25.ttf'. 'simplex' -> 'simplex_.ttf'. 'isocp' -> 'isocp2_IV25.ttf'. 'monotxt' -> 'monotxt_.ttf'. 'romanc' -> 'romanc__.ttf'})
		at: curto ifAbsent: [curto].
	{curto. 'arialuni.ttf'. 'arial.ttf'} do: [:n |
		(n endsWith: '.ttf') ifTrue: [
			pastas do: [:p | (p , n) asFileEntry exists ifTrue: [^p , n]]]].
	^nil! !

!ImperiumDxfFonte class methodsFor: 'acesso'!
esquece
	Abertas := nil! !

!ImperiumDxfFonte methodsFor: 'leitura'!
abre: caminho
	| n p |
	nome := caminho.
	bytes := caminho asFileEntry binaryContents asByteArray.
	tabelas := Dictionary new.
	n := self u16: 4.
	0 to: n - 1 do: [:i |
		p := 12 + (i * 16).
		tabelas at: (bytes copyFrom: p + 1 to: p + 4) asString put: (self u32: p + 8)].
	unidades := self u16: (tabelas at: 'head') + 18.
	avancos := self u16: (tabelas at: 'hhea') + 34.
	cmap := self achaCmap.
	larguras := Dictionary new.
	base := (self limites: $x) first.
	altura := (self limites: $A) second - base.
	descida := base - (self limites: $p) first.
	larguras := Dictionary new! !

!ImperiumDxfFonte methodsFor: 'leitura'!
u16: p
	^((bytes at: p + 1) bitShift: 8) + (bytes at: p + 2)! !

!ImperiumDxfFonte methodsFor: 'leitura'!
i16: p
	| v |
	v := self u16: p.
	^v > 32767 ifTrue: [v - 65536] ifFalse: [v]! !

!ImperiumDxfFonte methodsFor: 'leitura'!
u32: p
	^((self u16: p) bitShift: 16) + (self u16: p + 2)! !

!ImperiumDxfFonte methodsFor: 'leitura'!
achaCmap
	"tabela Unicode de formato 4"
	| c n |
	c := tabelas at: 'cmap'.
	n := self u16: c + 2.
	0 to: n - 1 do: [:i | | e s |
		e := c + 4 + (i * 8).
		s := c + (self u32: e + 4).
		((self u16: s) = 4 and: [(self u16: e) = 3 or: [(self u16: e) = 0]]) ifTrue: [^s]].
	^nil! !

!ImperiumDxfFonte methodsFor: 'leitura'!
glifo: cp
	| segs fim |
	(cmap isNil or: [cp > 65535]) ifTrue: [^0].
	segs := (self u16: cmap + 6) // 2.
	0 to: segs - 1 do: [:i |
		fim := self u16: cmap + 14 + (i * 2).
		fim >= cp ifTrue: [ | ini delta desl pos g |
			ini := self u16: cmap + 16 + (segs * 2) + (i * 2).
			ini > cp ifTrue: [^0].
			delta := self u16: cmap + 16 + (segs * 4) + (i * 2).
			pos := cmap + 16 + (segs * 6) + (i * 2).
			desl := self u16: pos.
			desl = 0 ifTrue: [^cp + delta \\ 65536].
			g := self u16: pos + desl + (cp - ini * 2).
			^g = 0 ifTrue: [0] ifFalse: [g + delta \\ 65536]]].
	^0! !

!ImperiumDxfFonte methodsFor: 'leitura'!
limites: umCaractere
	"{ymin. ymax} do glifo, do cabeçalho em glyf"
	| g loca p |
	g := self glifo: umCaractere codePoint.
	loca := tabelas at: 'loca'.
	p := (self i16: (tabelas at: 'head') + 50) = 0
		ifTrue: [(self u16: loca + (g * 2)) * 2]
		ifFalse: [self u32: loca + (g * 4)].
	p := (tabelas at: 'glyf') + p.
	^{self i16: p + 4. self i16: p + 8}! !

!ImperiumDxfFonte methodsFor: 'medidas'!
avanco: umCaractere
	^larguras at: umCaractere ifAbsent: [ | g l |
		g := self glifo: umCaractere codePoint.
		l := self u16: (tabelas at: 'hmtx') + ((g min: avancos - 1) * 4).
		larguras at: umCaractere put: l.
		l]! !

!ImperiumDxfFonte methodsFor: 'medidas'!
largura: umTexto altura: h
	"largura do texto com altura de maiúscula h"
	| s |
	(umTexto allSatisfy: [:c | ImperiumDxfTexto branco: c]) ifTrue: [^0.0].
	s := 0.
	umTexto do: [:c | s := s + (self avanco: c)].
	^s * (1.0 / altura * h)! !

!ImperiumDxfFonte methodsFor: 'medidas'!
base: h
	^base * (1.0 / altura * h)! !

!ImperiumDxfFonte methodsFor: 'medidas'!
descida: h
	^descida * (1.0 / altura * h)! !

!ImperiumDxfFonte methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'ImperiumDxfFonte '; nextPutAll: nome asString! !

"======================== ImperiumDxfCsv ========================"!

!ImperiumDxfCsv class methodsFor: 'numeros'!
decimal: v casas: n
	"número com n casas e ponto, arredondado pelo valor exato do Float (empate para o par), como o Python"
	| q sinal t |
	v isNaN ifTrue: [^'nan'].
	v isInfinite ifTrue: [^v > 0 ifTrue: ['inf'] ifFalse: ['-inf']].
	sinal := v < 0 or: [v isFloat and: [v = 0.0 and: [(v at: 1) ~= 0]]].
	q := self inteiroPar: v abs asTrueFraction * (10 raisedTo: n).
	t := q printString.
	[t size <= n] whileTrue: [t := '0' , t].
	n > 0 ifTrue: [t := (t copyFrom: 1 to: t size - n) , '.' , (t copyFrom: t size - n + 1 to: t size)].
	^sinal ifTrue: ['-' , t] ifFalse: [t]! !

!ImperiumDxfCsv class methodsFor: 'numeros'!
inteiroPar: umRacional
	"inteiro mais próximo; no empate, o par (umRacional >= 0)"
	| i r |
	i := umRacional truncated. r := umRacional - i.
	r > (1/2) ifTrue: [^i + 1].
	r < (1/2) ifTrue: [^i].
	^i even ifTrue: [i] ifFalse: [i + 1]! !

!ImperiumDxfCsv class methodsFor: 'numeros'!
arredonda: v casas: n
	"Float arredondado como o round(v, n) do Python"
	| q |
	v isInteger ifTrue: [^v].
	q := (self inteiroPar: v abs asTrueFraction * (10 raisedTo: n)) / (10 raisedTo: n).
	^v < 0 ifTrue: [q asFloat negated] ifFalse: [q asFloat]! !

!ImperiumDxfCsv class methodsFor: 'numeros'!
curto: v
	"até 6 algarismos significativos, sem zeros à direita (o :g do Python, sem expoente)"
	| casas t |
	(v = 0 or: [v isInteger]) ifTrue: [^v truncated printString].
	casas := (5 - v abs log floor) max: 0.
	t := self decimal: v asFloat casas: casas.
	(t includes: $.) ifTrue: [
		[t last = $0] whileTrue: [t := t copyFrom: 1 to: t size - 1].
		t last = $. ifTrue: [t := t copyFrom: 1 to: t size - 1]].
	^t! !

!ImperiumDxfCsv class methodsFor: 'gravacao'!
campo: v casas: n
	"nil -> vazio; Float -> n casas com vírgula; inteiro e texto como estão; true e false como no Python"
	| t |
	v isNil ifTrue: [^''].
	v == true ifTrue: [^'True'].
	v == false ifTrue: [^'False'].
	v isInteger ifTrue: [^v printString].
	v isNumber ifTrue: [^(self decimal: v asFloat casas: n) copyReplaceAll: '.' with: ','].
	t := v asString.
	(t anySatisfy: [:c | c = $; or: [c = $" or: [c codePoint = 10 or: [c codePoint = 13]]]]) ifFalse: [^t].
	^'"' , (t copyReplaceAll: '"' with: '""') , '"'! !

!ImperiumDxfCsv class methodsFor: 'gravacao'!
texto: cabecalho linhas: linhas casas: n
	| s poe |
	s := WriteStream on: String new.
	poe := [:l |
		(l size = 1 and: [(self campo: l first casas: n) isEmpty])
			ifTrue: [s nextPutAll: '""']
			ifFalse: [l do: [:v | s nextPutAll: (self campo: v casas: n)] separatedBy: [s nextPut: $;]].
		s nextPut: (Character codePoint: 13); nextPut: (Character codePoint: 10)].
	poe value: cabecalho.
	linhas do: poe.
	^s contents! !

!ImperiumDxfCsv class methodsFor: 'gravacao'!
gravar: caminho cabecalho: cab linhas: linhas casas: n
	"grava arquivo novo; recusa acervo e arquivo existente"
	^self gravar: caminho cabecalho: cab linhas: linhas casas: n substituindo: false permitirAcervo: false! !

!ImperiumDxfCsv class methodsFor: 'gravacao'!
gravar: caminho cabecalho: cab linhas: linhas
	^self gravar: caminho cabecalho: cab linhas: linhas casas: 3! !

!ImperiumDxfCsv class methodsFor: 'gravacao'!
gravar: caminho cabecalho: cab linhas: linhas casas: n substituindo: sub permitirAcervo: acervo
	"substituindo: true regrava um CSV gerado antes (nunca um arquivo de entrada)"
	| t |
	ImperiumOda checaSaida: caminho entradas: #() permitirAcervo: acervo.
	t := self texto: cab linhas: linhas casas: n.
	(ImperiumArquivo em: caminho) gravar: (UnicodeString with: (Character codePoint: 16rFEFF)) , t substituindo: sub.
	^ImperiumArquivo em: caminho! !
