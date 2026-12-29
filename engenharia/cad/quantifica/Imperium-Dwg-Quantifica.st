'Imperium-Dwg-Quantifica: comprimentos e áreas por camada de um DWG ou DXF, com o handle de cada entidade, prontos para memória de cálculo (dwg_quantifica.py em Smalltalk), e a planilha com as fórmulas do resumo. Só leitura do desenho. 27/12/2026.'!

Object subclass: #ImperiumDwgQuantifica
	instanceVariableNames: 'doc so fora tipos espaco janela explode inclinado informado por linhas avisos'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!
ImperiumDwgQuantifica comment: 'ImperiumDwgQuantifica de: ''C:\x\planta.dwg''. Antes de ler: camadas: excluir: (expressão regular), tipos: ''LINE,HATCH'', espaco:, janela:, semBlocos, inclinado, fator:, por: ''camada'' | ''camada_tipo'' | ''bloco''. Depois: resumo (tela), grupos, entidades (ImperiumTabela), daCamada:, avisos, gravaEm: pasta (2 CSV e JSON), planilhaEm: arquivo.xlsx.'!

Object subclass: #ImperiumDwgQuantificaPlanilha
	instanceVariableNames: 'abas'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!
ImperiumDwgQuantificaPlanilha comment: 'Gravador enxuto de .xlsx, sem Excel: aba: nome linhas: lista de listas (nil, texto, número, booleano ou formula:valor:) formato: colunas com #.##0,000. A fórmula leva junto o valor já calculado.'!

!ImperiumDwgQuantifica class methodsFor: 'criacao'!
de: umCaminho
	^self doDesenho: (ImperiumDwg abrir: umCaminho)! !

!ImperiumDwgQuantifica class methodsFor: 'criacao'!
doDesenho: umImpDxf
	"de um desenho já aberto, sem ler de novo"
	^self new setDoc: umImpDxf! !

!ImperiumDwgQuantifica class methodsFor: 'tabelas'!
colunas
	^#('espaco' 'camada' 'tipo' 'handle' 'bloco' 'comprimento_m' 'area_m2' 'fechada' 'vertices' 'x' 'y' 'duplicata_de' 'nota')! !

!ImperiumDwgQuantifica class methodsFor: 'tabelas'!
antes: a de: b
	"ordem pelo código do caractere, como o Python; lista de textos compara posição a posição"
	1 to: (a size min: b size) do: [:i | | x y |
		x := a at: i. y := b at: i.
		x isString
			ifTrue: [x = y ifFalse: [^self antes: x de: y]]
			ifFalse: [x = y ifFalse: [^x codePoint < y codePoint]]].
	^a size <= b size! !

"======================== opções ========================"!

!ImperiumDwgQuantifica methodsFor: 'opcoes'!
setDoc: d
	doc := d. espaco := 'Model'. explode := true. inclinado := false. por := 'camada'! !

!ImperiumDwgQuantifica methodsFor: 'opcoes'!
muda
	linhas := nil. avisos := nil! !

!ImperiumDwgQuantifica methodsFor: 'opcoes'!
camadas: regex
	"só as camadas que casam, sem diferenciar maiúscula nem acento; nil tira o filtro"
	so := self padrao: regex. self muda! !

!ImperiumDwgQuantifica methodsFor: 'opcoes'!
excluir: regex
	fora := self padrao: regex. self muda! !

!ImperiumDwgQuantifica methodsFor: 'opcoes'!
padrao: regex
	"o padrão como veio e sem acento: um casa com o nome da camada, o outro com o nome sem acento"
	^regex ifNotNil: [{ImperiumDwgTextosPadrao de: regex. ImperiumDwgTextosPadrao semAcentoDe: regex}]! !

!ImperiumDwgQuantifica methodsFor: 'opcoes'!
tipos: umTexto
	"'LWPOLYLINE,HATCH' ou lista; nil = todos os mensuráveis"
	tipos := umTexto ifNotNil: [((umTexto isString ifTrue: [umTexto findTokens: ', '] ifFalse: [umTexto]) collect: [:t | t asUppercase]) asArray].
	(tipos ifNil: [#()]) do: [:t | (self mensuraveis includes: t) ifFalse: [
		ImperiumErro signal: 'ImperiumDwgQuantifica: tipo ' , t , ' não é medido. Cabem: ' , (', ' join: self mensuraveis)]].
	self muda! !

!ImperiumDwgQuantifica methodsFor: 'opcoes'!
mensuraveis
	^#('LINE' 'LWPOLYLINE' 'POLYLINE' 'ARC' 'CIRCLE' 'ELLIPSE' 'SPLINE' 'HATCH')! !

!ImperiumDwgQuantifica methodsFor: 'opcoes'!
espaco: umNome
	"'Model' (padrão), o nome da prancha ou '*' (todos)"
	espaco := umNome. self muda! !

!ImperiumDwgQuantifica methodsFor: 'opcoes'!
janela: j
	"só o que tem o centro dentro: 'x1,y1,x2,y2' ou {x1. y1. x2. y2}, na unidade do desenho"
	janela := (j isNil or: [j isString]) ifTrue: [ImperiumDxfGeo janela: j] ifFalse: [
		{((j at: 1) min: (j at: 3)) asFloat. ((j at: 2) min: (j at: 4)) asFloat. ((j at: 1) max: (j at: 3)) asFloat. ((j at: 2) max: (j at: 4)) asFloat}].
	self muda! !

!ImperiumDwgQuantifica methodsFor: 'opcoes'!
semBlocos
	"não entra nos blocos (padrão: entra em todos os níveis; a camada 0 herda a do bloco inserido)"
	explode := false. self muda! !

!ImperiumDwgQuantifica methodsFor: 'opcoes'!
inclinado
	"comprimento em 3D (padrão: em planta, sem o Z)"
	inclinado := true. self muda! !

!ImperiumDwgQuantifica methodsFor: 'opcoes'!
fator: f
	"desenho -> metro, quando a unidade gravada não serve (desenho em cm sem unidade: 0.01)"
	informado := f. self muda! !

!ImperiumDwgQuantifica methodsFor: 'opcoes'!
por: qual
	"agrupamento do resumo: 'camada', 'camada_tipo' ou 'bloco'"
	(#('camada' 'camada_tipo' 'bloco') includes: qual) ifFalse: [ImperiumErro signal: 'ImperiumDwgQuantifica: por: ''camada'', ''camada_tipo'' ou ''bloco'''].
	por := qual! !

"======================== leitura ========================"!

!ImperiumDwgQuantifica methodsFor: 'leitura'!
linhas
	"uma lista por entidade medida, na ordem de colunas; comprimento em m, área em m2, x e y do centro na unidade do desenho"
	linhas ifNil: [self le].
	^linhas! !

!ImperiumDwgQuantifica methodsFor: 'leitura'!
le
	| f dist |
	linhas := OrderedCollection new. avisos := OrderedDictionary new.
	f := self fator first. dist := 0.001 / f.
	(doc espacos: espaco) do: [:par |
		(explode ifTrue: [par value explodidas] ifFalse: [par value]) do: [:e | self le: e em: par key fator: f dist: dist]].
	self marcaRepetidos! !

!ImperiumDwgQuantifica methodsFor: 'leitura'!
le: e em: nomeDoEspaco fator: f dist: dist
	| lay t m c b xy |
	lay := e camadaEfetiva.
	(self aceita: lay) ifFalse: [^self].
	t := e tipo.
	((#('REGION' '3DSOLID' 'BODY' 'SURFACE' 'MESH') includes: t) or: [e proxy]) ifTrue: [^self avisa: t , ' na camada ' , lay , ' não medido'].
	((self mensuraveis includes: t) and: [tipos isNil or: [tipos includes: t]]) ifFalse: [^self].
	m := [self mede: e tipo: t dist: dist] on: Error do: [:x | self avisa: t , ' ' , e handleRaiz , ': erro ' , (x messageText ifNil: [x class name]) asString. ^self].
	b := [e caixa] on: Error do: [:x | x return: nil].
	xy := b isNil ifTrue: [{nil. nil}] ifFalse: [{(b first + b third) / 2.0. (b second + b fourth) / 2.0}].
	(janela notNil and: [xy first isNil or: [(ImperiumDxfGeo ponto: xy dentroDe: janela) not]]) ifTrue: [^self].
	c := m first.
	linhas add: {nomeDoEspaco. lay. t. e handleRaiz. e blocoRaiz. c * f. m second ifNotNil: [:a | a * f * f]. m third. m fourth. xy first. xy second. ''. m fifth}! !

!ImperiumDwgQuantifica methodsFor: 'leitura'!
aceita: umaCamada
	(so notNil and: [(self casa: so com: umaCamada) not]) ifTrue: [^false].
	^fora isNil or: [(self casa: fora com: umaCamada) not]! !

!ImperiumDwgQuantifica methodsFor: 'leitura'!
casa: p com: n
	^(p first casaEm: n) or: [(p second casaEm: (ImperiumDxfTexto semAcento: n))]! !

!ImperiumDwgQuantifica methodsFor: 'leitura'!
avisa: umTexto
	avisos at: umTexto put: (avisos at: umTexto ifAbsent: [0]) + 1! !

!ImperiumDwgQuantifica methodsFor: 'leitura'!
marcaRepetidos
	"mesmo contorno no mesmo lugar (polilinha + hachura) somaria a área duas vezes: a segunda aponta para a primeira"
	| vistos r |
	vistos := Dictionary new.
	r := [:v :n | (ImperiumDxfCsv arredonda: v casas: n) + 0.0].
	linhas do: [:l | | k o |
		((l at: 7) notNil and: [(l at: 7) > 0.0 and: [(l at: 10) notNil]]) ifTrue: [
			k := {r value: (l at: 7) value: 3. r value: (l at: 10) value: 2. r value: (l at: 11) value: 2}.
			o := vistos at: k ifAbsent: [nil].
			o isNil
				ifTrue: [vistos at: k put: l]
				ifFalse: [l at: 12 put: (o at: 4) , ((o at: 2) = (l at: 2) ifTrue: [''] ifFalse: [' (camada ' , (o at: 2) , ')'])]]]! !

"======================== medição ========================"!

!ImperiumDwgQuantifica methodsFor: 'medicao'!
mede: e tipo: t dist: dist
	"{comprimento. área ou nil. fechada?. vértices. nota}, na unidade do desenho"
	| x r ps |
	t = 'LINE' ifTrue: [ps := e pontos. ^{self de: ps first ate: ps second. nil. false. 2. ''}].
	t = 'LWPOLYLINE' ifTrue: [^self polilinha: e].
	t = 'POLYLINE' ifTrue: [^self polilinhaAntiga: e].
	t = 'ARC' ifTrue: [x := e eixos. ^{e raio * (x fifth - x fourth). nil. false. 0. ''}].
	t = 'CIRCLE' ifTrue: [r := e raio. ^{2.0 * Float pi * r. Float pi * r * r. true. 0. ''}].
	t = 'HATCH' ifTrue: [r := self hachura: e dist: dist. ^{0.0. r first. true. r second. 'hachura ' , e padrao , ', ' , r second printString , ' contorno(s)'}].
	"ELLIPSE e SPLINE: comprimento pela curva achatada com flecha de 1 mm"
	ps := (t = 'SPLINE' and: [(e pontoCru: 10) isNil and: [e pontos size > 2]])
		ifTrue: ["só pontos de ajuste: a curva que passa por eles" (ImperiumDxfCaminho interpola: e pontos asArray) achata: dist]
		ifFalse: [e achatada: dist].
	r := self comprimento: ps.
	x := ps size > 2 and: [self coincide: ps first com: ps last tamanho: (ps first first abs max: 1.0)].
	(t = 'ELLIPSE' and: [x]) ifTrue: [ | u v |
		u := e eixos second. v := e eixos third.
		"a área do Python é a no plano da elipse"
		^{r. Float pi * (ImperiumDxfGeo tamanho: u) * (ImperiumDxfGeo tamanho: v). true. 0. ''}].
	^{r. x ifTrue: [(self area: ps) abs] ifFalse: [nil]. x. ps size. ''}! !

!ImperiumDwgQuantifica methodsFor: 'medicao'!
de: a ate: b
	^inclinado
		ifTrue: [ImperiumDxfGeo distancia: a ate: b]
		ifFalse: [((b first - a first) squared + (b second - a second) squared) sqrt]! !

!ImperiumDwgQuantifica methodsFor: 'medicao'!
comprimento: ps
	| s |
	s := 0.0.
	2 to: ps size do: [:i | s := s + (self de: (ps at: i - 1) ate: (ps at: i))].
	^s! !

!ImperiumDwgQuantifica methodsFor: 'medicao'!
coincide: p com: q tamanho: t
	^((p first - q first) squared + (p second - q second) squared) sqrt <= (t * 1.0e-7 max: 1.0e-6)! !

!ImperiumDwgQuantifica methodsFor: 'medicao'!
area: ps
	"com sinal, pela fórmula dos vértices; a origem vai para o primeiro ponto, para não perder algarismo em coordenada UTM"
	| s ant ox oy |
	ps isEmpty ifTrue: [^0.0].
	s := 0.0. ant := ps last. ox := ps first first. oy := ps first second.
	ps do: [:p |
		s := s + ((ant first - ox) * (p second - oy) - ((p first - ox) * (ant second - oy))).
		ant := p].
	^s / 2.0! !

!ImperiumDwgQuantifica methodsFor: 'medicao'!
polilinha: e
	"no plano da polilinha: comprimento com os arcos exatos e área com os segmentos circulares"
	| ps w tam |
	ps := e pontosNoOcs. w := e pontos.
	ps size < 2 ifTrue: [^{0.0. nil. false. ps size. 'polilinha com < 2 vértices'}].
	tam := w first first abs + w first second abs max: 1.0.
	^self plana: ps bulges: e bulgesCrus fechada: e fechada matriz: e base mundo: w tamanho: tam! !

!ImperiumDwgQuantifica methodsFor: 'medicao'!
plana: ps0 bulges: bs fechada: f0 matriz: m mundo: w tamanho: tam
	| ps f nota n comp seg k area |
	ps := ps0. f := f0. nota := ''.
	(f not and: [ps size >= 4 and: [self coincide: w first com: w last tamanho: tam]]) ifTrue: [
		f := true. ps := ps copyFrom: 1 to: ps size - 1. nota := 'fechada por coincidência do 1º e último vértice'].
	n := ps size. comp := 0.0. seg := 0.0.
	"k: área do desenho por área do OCS (bloco com escala)"
	k := ImperiumDxfGeo tamanho: (ImperiumDxfGeo vetorial: m ux com: m uy).
	1 to: (f ifTrue: [n] ifFalse: [n - 1]) do: [:i | | a b c g |
		a := ps at: i. b := ps at: i \\ n + 1. g := bs at: i.
		c := ImperiumDxfGeo tamanho: (m direcao: {b first - a first. b second - a second. 0.0}).
		(g abs < 1.0e-12 or: [c = 0.0])
			ifTrue: [comp := comp + c]
			ifFalse: [ | th r |
				th := 4.0 * g abs arcTan. r := c / (2.0 * (th / 2.0) sin).
				comp := comp + (r * th).
				seg := seg + (r * r / 2.0 * (th - th sin) * g sign)]].
	area := (f and: [n >= 3]) ifTrue: [((self area: ps) * k + seg) abs] ifFalse: [nil].
	^{comp. area. f. n. nota}! !

!ImperiumDwgQuantifica methodsFor: 'medicao'!
polilinhaAntiga: e
	"POLYLINE: 2D como a LWPOLYLINE; 3D ou de curva ajustada, pelos vértices"
	| ps f c |
	e malha ifTrue: [^{0.0. nil. false. 0. 'malha (não medida)'}].
	ps := e pontos. f := e fechada.
	(e polilinha3d not and: [(e filhos anySatisfy: [:v | ((v em: 70 senao: 0) bitAnd: 1) = 1]) not]) ifTrue: [
		ps isEmpty ifTrue: [^{0.0. nil. f. 0. ''}].
		^self plana: e pontosNoOcs bulges: e bulgesCrus fechada: f matriz: e base mundo: ps tamanho: 1.0].
	c := self comprimento: (f ifTrue: [ps , {ps first}] ifFalse: [ps]).
	^{c. (f and: [ps size >= 3]) ifTrue: [(self area: ps) abs] ifFalse: [nil]. f. ps size. f ifTrue: ['polilinha 3D (área projetada em planta)'] ifFalse: ['']}! !

!ImperiumDwgQuantifica methodsFor: 'medicao'!
hachura: e dist: dist
	"{área ou nil. contornos}: soma e subtrai conforme a profundidade do contorno (par soma, ímpar é furo); estilo 1 = até o primeiro furo, 2 = só o de fora"
	| l total est |
	l := (e lacos collect: [:c | c achata: dist]) select: [:p | p size >= 3].
	l isEmpty ifTrue: [^{nil. 0}].
	est := e estiloDaHachura. total := 0.0.
	l keysAndValuesDo: [:i :p | | prof |
		prof := 0.
		l keysAndValuesDo: [:j :o | (j ~= i and: [self ponto: p first dentroDe: o]) ifTrue: [prof := prof + 1]].
		((est = 2 and: [prof > 0]) or: [est = 1 and: [prof > 1]]) ifFalse: [
			total := total + (prof even ifTrue: [(self area: p) abs] ifFalse: [(self area: p) abs negated])]].
	^{total abs. l size}! !

!ImperiumDwgQuantifica methodsFor: 'medicao'!
ponto: q dentroDe: poli
	| x y ant dentro |
	x := q first. y := q second. ant := poli last. dentro := false.
	poli do: [:p |
		((p second > y) ~= (ant second > y) and: [x < ((ant first - p first) * (y - p second) / (ant second - p second) + p first)]) ifTrue: [dentro := dentro not].
		ant := p].
	^dentro! !

"======================== consulta ========================"!

!ImperiumDwgQuantifica methodsFor: 'consulta'!
desenho
	^doc! !

!ImperiumDwgQuantifica methodsFor: 'consulta'!
fator
	"{desenho -> metro. de onde veio}"
	^doc fatorUnidade: informado! !

!ImperiumDwgQuantifica methodsFor: 'consulta'!
entidades
	^ImperiumTabela colunas: self class colunas linhas: self linhas! !

!ImperiumDwgQuantifica methodsFor: 'consulta'!
daCamada: umNome
	"as entidades de uma camada: handle, tipo, bloco, comprimento, área, duplicata"
	| n |
	n := umNome asLowercase.
	^ImperiumTabela colunas: #('handle' 'tipo' 'bloco' 'comprimento_m' 'area_m2' 'duplicata_de')
		linhas: ((self linhas select: [:l | (l at: 2) asLowercase = n]) collect: [:l | {l at: 4. l at: 3. l at: 5. ImperiumDxfCsv arredonda: (l at: 6) casas: 4. (l at: 7) ifNotNil: [:a | ImperiumDxfCsv arredonda: a casas: 4]. l at: 12}])! !

!ImperiumDwgQuantifica methodsFor: 'consulta'!
avisos
	"lista de texto -> vezes"
	self linhas.
	^(avisos keys asArray collect: [:k | k -> (avisos at: k)])! !

!ImperiumDwgQuantifica methodsFor: 'consulta'!
repetidos
	"quantos contornos repetem outro no mesmo lugar"
	^(self linhas select: [:l | (l at: 12) notEmpty]) size! !

!ImperiumDwgQuantifica methodsFor: 'consulta'!
chaves
	^(Dictionary newFrom: {'camada' -> #('camada'). 'camada_tipo' -> #('camada' 'tipo'). 'bloco' -> #('bloco' 'camada')}) at: por! !

!ImperiumDwgQuantifica methodsFor: 'consulta'!
somas
	"chave -> {n. comprimento. área. n com área. área sem repetido na mesma camada. área sem repetido nenhum}, em ordem"
	| d is |
	is := self chaves collect: [:c | self class colunas indexOf: c].
	d := Dictionary new.
	self linhas do: [:l | | s |
		s := d at: (is collect: [:i | l at: i]) ifAbsentPut: [{0. 0.0. 0.0. 0. 0.0. 0.0}].
		s at: 1 put: s first + 1; at: 2 put: s second + (l at: 6).
		(l at: 7) ifNotNil: [:a |
			s at: 3 put: s third + a; at: 4 put: s fourth + 1.
			((l at: 12) isEmpty or: [(l at: 12) includesSubString: '(camada']) ifTrue: [s at: 5 put: s fifth + a].
			(l at: 12) isEmpty ifTrue: [s at: 6 put: (s at: 6) + a]]].
	^(d keys asArray sorted: [:a :b | self class antes: a de: b]) collect: [:k | k -> (d at: k)]! !

!ImperiumDwgQuantifica methodsFor: 'consulta'!
grupos
	"o resumo em tabela, 4 casas"
	| r |
	r := [:v | ImperiumDxfCsv arredonda: v casas: 4].
	^ImperiumTabela colunas: self chaves , #('n_entidades' 'comprimento_m' 'area_m2' 'n_com_area' 'area_m2_sem_duplicata')
		linhas: (self somas collect: [:a | | s | s := a value. a key , {s first. r value: s second. r value: s third. s fourth. r value: s fifth}])! !

!ImperiumDwgQuantifica methodsFor: 'consulta'!
resumo
	"a tela do dwg_quantifica.py"
	| g nk larg br f dir |
	g := self grupos linhas. nk := self chaves size. f := self fator.
	br := [:v | ImperiumDxfCsv campo: v casas: 3].
	dir := [:t :n | t size >= n ifTrue: [t] ifFalse: [(String new: n - t size withAll: $ ) , t]].
	larg := g inject: 10 into: [:m :l | m max: (' / ' join: (l first: nk)) size].
	^String streamContents: [:s |
		s nextPutAll: self arquivo; nextPutAll: ' | fator desenho->m: '; print: f first; nextPutAll: ' ('; nextPutAll: f second; nextPutAll: ') | '; print: self linhas size; nextPutAll: ' entidades medidas'; newLine.
		s nextPutAll: 'grupo'; nextPutAll: (String new: larg - 5 withAll: $ ); nextPutAll: '  '; nextPutAll: (dir value: 'n' value: 5); nextPutAll: '  '; nextPutAll: (dir value: 'comprimento (m)' value: 16);
			nextPutAll: '  '; nextPutAll: (dir value: 'área (m²)' value: 14); nextPutAll: '  '; nextPutAll: (dir value: 'área s/ duplicata' value: 17).
		(g first: (g size min: 60)) do: [:l | | k |
			k := ' / ' join: (l first: nk).
			s newLine; nextPutAll: k; nextPutAll: (String new: larg - k size withAll: $ ); nextPutAll: '  '; nextPutAll: (dir value: (l at: nk + 1) printString value: 5); nextPutAll: '  '; nextPutAll: (dir value: (br value: (l at: nk + 2)) value: 16);
				nextPutAll: '  '; nextPutAll: (dir value: (br value: (l at: nk + 3)) value: 14); nextPutAll: '  '; nextPutAll: (dir value: (br value: (l at: nk + 5)) value: 17)].
		self repetidos > 0 ifTrue: [s newLine; nextPutAll: 'ATENÇÃO: '; print: self repetidos; nextPutAll: ' contorno(s) repetido(s) no mesmo lugar (coluna duplicata_de). Escolha qual entidade é a fonte da área.'].
		g size > 60 ifTrue: [s newLine; nextPutAll: '... +'; print: g size - 60; nextPutAll: ' grupos (ver CSV)'].
		(self avisos first: (self avisos size min: 10)) do: [:a | s newLine; nextPutAll: 'AVISO: '; nextPutAll: a key; nextPutAll: ' ('; print: a value; nextPutAll: 'x)']]! !

!ImperiumDwgQuantifica methodsFor: 'consulta'!
arquivo
	^doc caminho ifNil: ['(sem arquivo)'] ifNotNil: [:c | ImperiumOda nomeDe: c]! !

"======================== saída ========================"!

!ImperiumDwgQuantifica methodsFor: 'saida'!
dicionario
	"tudo, com os nomes de campo do quantifica.json"
	| d reg fil |
	reg := [:t | t linhas collect: [:l | | o |
		o := OrderedDictionary new.
		t colunas with: l do: [:c :v | o at: c put: ((v isFloat and: [v isNaN]) ifTrue: [nil] ifFalse: [v])]. o]].
	fil := OrderedDictionary new.
	fil at: 'camadas' put: (so ifNotNil: [so first fonte]); at: 'excluir' put: (fora ifNotNil: [fora first fonte]); at: 'tipos' put: (tipos ifNotNil: [',' join: tipos]);
		at: 'espaco' put: espaco; at: 'janela' put: janela; at: 'explode_blocos' put: explode; at: '3d' put: inclinado.
	d := OrderedDictionary new.
	d at: 'arquivo' put: doc caminho; at: 'sha256' put: self sha; at: 'fator_m' put: self fator first; at: 'origem_fator' put: self fator second; at: 'filtros' put: fil;
		at: 'resumo' put: (reg value: self grupos); at: 'avisos' put: (self linhas ifNotNil: [avisos]); at: 'entidades' put: (reg value: self entidades).
	^d! !

!ImperiumDwgQuantifica methodsFor: 'saida'!
sha
	^doc caminho ifNotNil: [:c | ImperiumOda sha256: c]! !

!ImperiumDwgQuantifica methodsFor: 'saida'!
gravaEm: umaPasta
	^self gravaEm: umaPasta substituindo: false! !

!ImperiumDwgQuantifica methodsFor: 'saida'!
gravaEm: umaPasta substituindo: sub
	"<nome>_entidades.csv, _resumo.csv e _quantifica.json. umaPasta nil = pasta de trabalho\quantifica. Recusa o acervo e, sem substituindo: true, arquivo que já existe. Devolve os três caminhos"
	| base nomes g |
	base := (ImperiumOda pastaSaida: 'quantifica' saida: umaPasta permitirAcervo: false) , '\' , doc nome.
	nomes := #('_entidades.csv' '_resumo.csv' '_quantifica.json') collect: [:x | base , x].
	nomes do: [:n | self confere: n substituindo: sub].
	ImperiumDxfCsv gravar: nomes first cabecalho: self class colunas linhas: self linhas casas: 4 substituindo: sub permitirAcervo: false.
	g := self grupos.
	ImperiumDxfCsv gravar: nomes second cabecalho: g colunas linhas: g linhas casas: 3 substituindo: sub permitirAcervo: false.
	(ImperiumArquivo em: nomes third) gravar: (ImperiumJson escreverIndentado: self dicionario) substituindo: sub.
	^nomes! !

!ImperiumDwgQuantifica methodsFor: 'saida'!
confere: n substituindo: sub
	ImperiumOda checaSaida: n entradas: (doc caminho isNil ifTrue: [#()] ifFalse: [{doc caminho}]) permitirAcervo: false.
	(sub ~~ true and: [n asFileEntry exists]) ifTrue: [ImperiumErro signal: 'ImperiumDwgQuantifica: já existe ' , n , ' (use substituindo: true)']! !

!ImperiumDwgQuantifica methodsFor: 'saida'!
planilhaEm: arquivo
	^self planilhaEm: arquivo substituindo: false! !

!ImperiumDwgQuantifica methodsFor: 'saida'!
planilhaEm: arquivo substituindo: sub
	"xlsx sem abrir o Excel. ENTIDADES (handle = lastro), RESUMO por CONT.SES e SOMASES sobre ela, FONTE. Devolve o caminho"
	| c p n ks letras |
	c := ImperiumOda absoluto: arquivo.
	(c asLowercase endsWith: '.xlsx') ifFalse: [ImperiumErro signal: 'ImperiumDwgQuantifica: a planilha termina em .xlsx: ' , c].
	self confere: c substituindo: sub.
	n := (self linhas size + 1) printString. ks := self chaves.
	letras := ks collect: [:k | 'ABCDEFGHIJKLM' at: (self class colunas indexOf: k)].
	p := ImperiumDwgQuantificaPlanilha new.
	p aba: 'ENTIDADES' linhas: ({self class colunas} , self linhas) decimais: #(6 7).
	p aba: 'RESUMO' linhas: ({ks , #('n_entidades' 'comprimento_m' 'area_m2' 'area_m2_sem_duplicata')} , (self somas withIndexCollect: [:a :i | | crit soma |
		crit := ',' join: ((1 to: ks size) collect: [:j | | l |
			l := String with: (letras at: j).
			'ENTIDADES!!$' , l , '$2:$' , l , '$' , n , ',' , (String with: ('ABC' at: j)) , (i + 1) printString]).
		soma := [:col | 'SUMIFS(ENTIDADES!!$' , col , '$2:$' , col , '$' , n , ',' , crit].
		a key , {p formula: 'COUNTIFS(' , crit , ')' valor: a value first.
			p formula: (soma value: 'F') , ')' valor: a value second.
			p formula: (soma value: 'G') , ')' valor: a value third.
			p formula: (soma value: 'G') , ',ENTIDADES!!$L$2:$L$' , n , ',"")' valor: (a value at: 6)}])) decimais: ((2 to: 4) collect: [:k | k + ks size]).
	p aba: 'FONTE' linhas: {{'arquivo'. doc caminho}. {'sha256'. self sha}. {'fator_desenho_m'. self fator first}. {'origem_fator'. self fator second}.
		{'camadas'. so isNil ifTrue: [''] ifFalse: [so first fonte]}. {'excluir'. fora isNil ifTrue: [''] ifFalse: [fora first fonte]}. {'espaco'. espaco}.
		{'janela'. janela isNil ifTrue: [''] ifFalse: [',' join: (janela collect: [:v | ImperiumDxfCsv curto: v])]}. {'explode_blocos'. explode}.
		{'comprimento'. inclinado ifTrue: ['inclinado (3D)'] ifFalse: ['em planta']}} decimais: #().
	c asFileEntry parent assureExistence.
	p gravaEm: c.
	^c! !

!ImperiumDwgQuantifica methodsFor: 'printing'!
printOn: aStream
	| t |
	aStream nextPutAll: 'ImperiumDwgQuantifica '; nextPutAll: self arquivo; nextPutAll: ' ('; nextPutAll: espaco; nextPutAll: '): '; print: self linhas size; nextPutAll: ' entidades, '.
	t := self somas inject: #(0.0 0.0 0.0) into: [:a :x | {a first + x value second. a second + x value third. a third + (x value at: 6)}].
	aStream nextPutAll: (ImperiumDxfCsv campo: t first casas: 3); nextPutAll: ' m, '; nextPutAll: (ImperiumDxfCsv campo: t second casas: 3); nextPutAll: ' m²'.
	self repetidos > 0 ifTrue: [aStream nextPutAll: ' ('; nextPutAll: (ImperiumDxfCsv campo: t third casas: 3); nextPutAll: ' sem os '; print: self repetidos; nextPutAll: ' contornos repetidos)'].
	informado isNil & (doc insunits = 0) ifTrue: [aStream nextPutAll: ' | SEM UNIDADE no desenho: adotado 1; informe fator:'].
	self avisos isEmpty ifFalse: [aStream nextPutAll: ' | '; print: self avisos size; nextPutAll: ' avisos: '; nextPutAll: self avisos first key]! !

"======================== xlsx ========================"!

!ImperiumDwgQuantificaPlanilha methodsFor: 'montagem'!
initialize
	abas := OrderedCollection new! !

!ImperiumDwgQuantificaPlanilha methodsFor: 'montagem'!
aba: nome linhas: linhas decimais: colunas
	"a primeira linha é o cabeçalho; colunas: números das colunas com três casas"
	abas add: {nome. linhas. colunas}! !

!ImperiumDwgQuantificaPlanilha methodsFor: 'montagem'!
formula: umTexto valor: v
	"fórmula em inglês, com vírgula, como o arquivo guarda; o Excel mostra em português"
	^umTexto -> v! !

!ImperiumDwgQuantificaPlanilha methodsFor: 'xml'!
escapa: t
	(t anySatisfy: [:c | c = $& or: [c = $< or: [c = $> or: [c = $" or: [c codePoint < 32]]]]]) ifFalse: [^t].
	^String streamContents: [:s | t do: [:c |
		c = $& ifTrue: [s nextPutAll: '&amp;'] ifFalse: [c = $< ifTrue: [s nextPutAll: '&lt;'] ifFalse: [c = $> ifTrue: [s nextPutAll: '&gt;'] ifFalse: [
			c = $" ifTrue: [s nextPutAll: '&quot;'] ifFalse: [s nextPut: (c codePoint < 32 ifTrue: [$ ] ifFalse: [c])]]]]]]! !

!ImperiumDwgQuantificaPlanilha methodsFor: 'xml'!
celula: v ref: ref estilo: e em: s
	| x f |
	(v isNil or: [v isString and: [v isEmpty]]) ifTrue: [e = 0 ifFalse: [s nextPutAll: '<c r="'; nextPutAll: ref; nextPutAll: '" s="'; print: e; nextPutAll: '"/>']. ^self].
	(v isFloat and: [v isNaN]) ifTrue: [^self].
	x := v. f := nil.
	(v isString not and: [v class == Association]) ifTrue: [f := v key. x := v value].
	s nextPutAll: '<c r="'; nextPutAll: ref; nextPutAll: '" s="'; print: e; nextPut: $".
	x isString ifTrue: [^s nextPutAll: ' t="inlineStr"><is><t xml:space="preserve">'; nextPutAll: (self escapa: x); nextPutAll: '</t></is></c>'].
	(x == true or: [x == false]) ifTrue: [^s nextPutAll: ' t="b"><v>'; nextPutAll: (x ifTrue: ['1'] ifFalse: ['0']); nextPutAll: '</v></c>'].
	s nextPut: $>.
	f ifNotNil: [s nextPutAll: '<f>'; nextPutAll: (self escapa: f); nextPutAll: '</f>'].
	s nextPutAll: '<v>'; print: x; nextPutAll: '</v></c>'! !

!ImperiumDwgQuantificaPlanilha methodsFor: 'xml'!
xmlDaAba: a primeira: b
	| larg |
	larg := a second inject: 1 into: [:m :l | m max: l size].
	^String streamContents: [:s |
		s nextPutAll: '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><sheetViews><sheetView workbookViewId="0"';
			nextPutAll: (b ifTrue: [' tabSelected="1"'] ifFalse: ['']); nextPutAll: '><pane ySplit="1" topLeftCell="A2" activePane="bottomLeft" state="frozen"/></sheetView></sheetViews><cols><col min="1" max="'; print: larg; nextPutAll: '" width="18" customWidth="1"/></cols><sheetData>'.
		a second keysAndValuesDo: [:i :l |
			s nextPutAll: '<row r="'; print: i; nextPutAll: '">'.
			l keysAndValuesDo: [:j :v |
				self celula: v ref: (String with: ('ABCDEFGHIJKLMNOPQRSTUVWXYZ' at: j)) , i printString estilo: (i = 1 ifTrue: [1] ifFalse: [(a third includes: j) ifTrue: [2] ifFalse: [0]]) em: s].
			s nextPutAll: '</row>'].
		s nextPutAll: '</sheetData></worksheet>']! !

!ImperiumDwgQuantificaPlanilha methodsFor: 'gravacao'!
gravaEm: caminho
	| z cab ns p abre |
	cab := '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'. ns := 'http://schemas.openxmlformats.org/'.
	z := ZipArchive new.
	p := [:nome :texto | (z addString: (ImperiumTexto bytesDe: texto) as: nome) desiredCompressionMethod: ZipArchive compressionDeflated].
	abre := [:umBloco | String streamContents: [:s | 1 to: abas size do: [:i | umBloco value: i value: s]]].
	p value: '[Content_Types].xml' value: cab , '<Types xmlns="' , ns , 'package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/><Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>'
		, (abre value: [:i :s | s nextPutAll: '<Override PartName="/xl/worksheets/sheet'; print: i; nextPutAll: '.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>']) , '</Types>'.
	p value: '_rels/.rels' value: cab , '<Relationships xmlns="' , ns , 'package/2006/relationships"><Relationship Id="rId1" Type="' , ns , 'officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/></Relationships>'.
	p value: 'xl/workbook.xml' value: cab , '<workbook xmlns="' , ns , 'spreadsheetml/2006/main" xmlns:r="' , ns , 'officeDocument/2006/relationships"><sheets>'
		, (abre value: [:i :s | s nextPutAll: '<sheet name="'; nextPutAll: (self escapa: (abas at: i) first); nextPutAll: '" sheetId="'; print: i; nextPutAll: '" r:id="rId'; print: i; nextPutAll: '"/>']) , '</sheets><calcPr calcId="191029" fullCalcOnLoad="1"/></workbook>'.
	p value: 'xl/_rels/workbook.xml.rels' value: cab , '<Relationships xmlns="' , ns , 'package/2006/relationships">'
		, (abre value: [:i :s | s nextPutAll: '<Relationship Id="rId'; print: i; nextPutAll: '" Type="'; nextPutAll: ns; nextPutAll: 'officeDocument/2006/relationships/worksheet" Target="worksheets/sheet'; print: i; nextPutAll: '.xml"/>'])
		, '<Relationship Id="rId' , (abas size + 1) printString , '" Type="' , ns , 'officeDocument/2006/relationships/styles" Target="styles.xml"/></Relationships>'.
	p value: 'xl/styles.xml' value: cab , '<styleSheet xmlns="' , ns , 'spreadsheetml/2006/main"><numFmts count="1"><numFmt numFmtId="164" formatCode="#,##0.000"/></numFmts><fonts count="2"><font><sz val="11"/><name val="Calibri"/></font><font><b/><sz val="11"/><name val="Calibri"/></font></fonts><fills count="3"><fill><patternFill patternType="none"/></fill><fill><patternFill patternType="gray125"/></fill><fill><patternFill patternType="solid"><fgColor rgb="FFD9D9D9"/><bgColor indexed="64"/></patternFill></fill></fills><borders count="1"><border><left/><right/><top/><bottom/><diagonal/></border></borders><cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs><cellXfs count="3"><xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/><xf numFmtId="0" fontId="1" fillId="2" borderId="0" xfId="0" applyFont="1" applyFill="1"/><xf numFmtId="164" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"/></cellXfs><cellStyles count="1"><cellStyle name="Normal" xfId="0" builtinId="0"/></cellStyles></styleSheet>'.
	abas keysAndValuesDo: [:i :a | p value: 'xl/worksheets/sheet' , i printString , '.xml' value: (self xmlDaAba: a primeira: i = 1)].
	caminho asFileEntry forceWriteStreamDo: [:s | s binary. z writeTo: s]! !
