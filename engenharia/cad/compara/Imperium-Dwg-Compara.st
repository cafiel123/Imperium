'Imperium-Dwg-Compara: antes x depois entre duas revisões de DWG ou DXF (dwg_compara.py em Smalltalk). Só leitura; usa o leitor do módulo dxf. 26/12/2026.'!

Object subclass: #ImperiumDwgCompara
	instanceVariableNames: 'docA docB espaco camadas casas ladoA ladoB difs grupos redesenhadas duplicatas totais'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!
ImperiumDwgCompara comment: 'ImperiumDwgCompara antes: a depois: b (caminhos ou ImperiumDxf). Opções, cada uma devolve o próprio objeto: espaco: camadas: tol:. Depois: igual mudou entrou saiu redesenhadas duplicatasNovas, diferencas e porCamadaTipo (ImperiumTabela), par: handle, resumo, gravaEm: pasta.'!

!ImperiumDwgCompara class methodsFor: 'criacao'!
antes: a depois: b
	"caminho de DWG ou DXF, ou desenho já aberto"
	| abre |
	abre := [:x | x isString ifTrue: [ImperiumDwg abrir: x] ifFalse: [x]].
	^self new setAntes: (abre value: a) depois: (abre value: b)! !

!ImperiumDwgCompara class methodsFor: 'apoio'!
texto: a antes: b
	"ordem pelo código dos caracteres, como no Python (a do Cuis muda sublinhado, caixa e acento)"
	1 to: (a size min: b size) do: [:i | | x y |
		x := (a at: i) codePoint. y := (b at: i) codePoint.
		x = y ifFalse: [^x < y]].
	^a size < b size! !

!ImperiumDwgCompara methodsFor: 'criacao'!
setAntes: a depois: b
	docA := a. docB := b. espaco := '*'. casas := 3! !

"---------------- opções"!

!ImperiumDwgCompara methodsFor: 'opcoes'!
espaco: umNome
	"'Model', o nome do layout ou '*' (padrão: todos)"
	difs := nil. espaco := umNome! !

!ImperiumDwgCompara methodsFor: 'opcoes'!
camadas: umPadrao
	"expressão regular no nome da camada, sem diferenciar maiúsculas; nil tira"
	difs := nil. camadas := umPadrao ifNotNil: [ImperiumDwgTextosPadrao de: umPadrao]! !

!ImperiumDwgCompara methodsFor: 'opcoes'!
tol: umNumero
	"arredondamento das coordenadas, na potência de 10 mais próxima (padrão 0.001 = 3 casas)"
	umNumero > 0 ifFalse: [ImperiumErro signal: 'ImperiumDwgCompara: a tolerância tem de ser maior que zero'].
	difs := nil. casas := (ImperiumDxfCsv arredonda: umNumero asFloat log casas: 0) truncated negated max: 0! !

"---------------- assinatura"!

!ImperiumDwgCompara methodsFor: 'assinatura'!
poe: v em: s
	"o número arredondado, como inteiro na unidade da última casa (empate como no round do Python); -0 e 0 são iguais"
	| y f i |
	y := v asFloat abs * (10 raisedTo: casas). i := y truncated. f := y - i.
	(f - 0.5) abs < 1.0e-5
		ifTrue: [i := ImperiumDxfCsv inteiroPar: v asFloat abs asTrueFraction * (10 raisedTo: casas)]
		ifFalse: [f > 0.5 ifTrue: [i := i + 1]].
	(v < 0 and: [i > 0]) ifTrue: [s nextPut: $-].
	s print: i; space! !

!ImperiumDwgCompara methodsFor: 'assinatura'!
poePonto: p em: s
	p ifNil: [^s nextPutAll: 'nil '].
	p do: [:v | self poe: v em: s]! !

!ImperiumDwgCompara methodsFor: 'assinatura'!
geometria: e
	"texto estável com a geometria arredondada e o texto da entidade"
	| t g |
	t := e tipoCru.
	^String streamContents: [:s |
		g := false.
		t = 'LINE' ifTrue: [g := true. self poePonto: (e pontoCru: 10) em: s; poePonto: (e pontoCru: 11) em: s].
		t = 'LWPOLYLINE' ifTrue: [g := true.
			(e pontosCrus: 10) with: e bulgesCrus do: [:p :b | self poe: p first em: s; poe: p second em: s; poe: b em: s]. s print: e fechada].
		t = 'POLYLINE' ifTrue: [g := true. e filhos do: [:v | self poePonto: (v pontoCru: 10) em: s]. s print: e fechada].
		(t = 'CIRCLE' or: [t = 'ARC']) ifTrue: [g := true.
			self poePonto: (e pontoCru: 10) em: s; poe: (e em: 40 senao: 0.0) em: s.
			t = 'ARC' ifTrue: [self poe: (e em: 50 senao: 0.0) em: s; poe: (e em: 51 senao: 360.0) em: s]].
		(#('TEXT' 'MTEXT' 'ATTRIB') includes: t) ifTrue: [g := true. self poePonto: (e pontoCru: 10) em: s; poe: (e em: 40 senao: 0.0) em: s. s nextPutAll: e texto].
		t = 'INSERT' ifTrue: [g := true.
			"bloco anônimo renumerado pelo PURGE não é mudança"
			s nextPutAll: ((e nome beginsWith: '*') ifTrue: ['*ANONIMO'] ifFalse: [e nome]); space.
			self poePonto: e insercaoCrua em: s; poe: (e em: 41 senao: 1.0) em: s; poe: (e em: 42 senao: 1.0) em: s; poe: (e em: 50 senao: 0.0) em: s.
			((e filhos collect: [:a | (a em: 2 senao: '') , '=' , a textoCru]) asArray sorted: [:a :b | a <= b]) do: [:a | s nextPutAll: a; nextPut: $|]].
		(t includesSubString: 'DIMENSION') ifTrue: [g := true.
			#(10 13 14) do: [:c | self poePonto: ((e pontoCru: c) ifNil: [#(0.0 0.0 0.0)]) em: s]. s nextPutAll: (e em: 1 senao: '')].
		t = 'HATCH' ifTrue: [g := true. s nextPutAll: e padrao; space. self poeHachura: e em: s].
		t = 'POINT' ifTrue: [g := true. self poePonto: (e pontoCru: 10) em: s].
		g ifFalse: [ | z |
			"os demais: caixa, altura Z dos pontos e o texto, se houver"
			self poePonto: e caixa em: s.
			z := e pontos collect: [:p | p third].
			z isEmpty ifFalse: [self poe: (z inject: z first into: [:m :x | m min: x]) em: s; poe: (z inject: z first into: [:m :x | m max: x]) em: s].
			s nextPutAll: e texto]]! !

!ImperiumDwgCompara methodsFor: 'assinatura'!
poeHachura: e em: s
	"vértices dos contornos em ordem de coordenada (até 200 por contorno): a mesma hachura com o laço começando em outro ponto é igual"
	| vs |
	vs := OrderedCollection new.
	e lacos do: [:c | | ps |
		ps := c achata: 10.0 / (10 raisedTo: casas).
		(ps first: (ps size min: 200)) do: [:p | vs add: (String streamContents: [:x | self poe: p first em: x; poe: p second em: x])]].
	(vs asArray sorted: [:a :b | a <= b]) do: [:v | s nextPutAll: v]! !

!ImperiumDwgCompara methodsFor: 'assinatura'!
assina: e
	"{tipo. camada. cor. geometria}"
	^{e tipoCru. e camada. e cor. self geometria: e}! !

!ImperiumDwgCompara methodsFor: 'assinatura'!
chave: a
	^String streamContents: [:s | s nextPutAll: a first; tab; nextPutAll: a second; tab; print: a third; tab; nextPutAll: a fourth]! !

"---------------- comparação"!

!ImperiumDwgCompara methodsFor: 'comparacao'!
colhe: doc
	"espaço e handle -> {entidade. assinatura. espaço}; sem handle (R12 antigo), a posição no espaço"
	| r |
	r := OrderedDictionary new.
	(doc espacos: espaco) do: [:par |
		par value withIndexDo: [:e :i |
			(camadas isNil or: [camadas casaEm: e camada]) ifTrue: [
				r at: par key , (String with: Character tab) , (e handle ifNil: ['#' , i printString]) put: {e. self assina: e. par key}]]].
	^r! !

!ImperiumDwgCompara methodsFor: 'comparacao'!
junta: situacao de: x o: oQue
	| c a |
	a := x second.
	c := x first caixa.
	c := c isNil ifTrue: [#('' '')] ifFalse: [(ImperiumDxfGeo centro: c) collect: [:v | ImperiumDxfCsv arredonda: v casas: 3]].
	difs add: {situacao. x third. x first handle. a second. a first. c first. c second. oQue}! !

!ImperiumDwgCompara methodsFor: 'comparacao'!
soma: situacao em: a
	| k g |
	k := a second , (String with: Character tab) , a first.
	g := grupos at: k ifAbsentPut: [{a second. a first. 0. 0. 0. 0}].
	k := 2 + (#('igual' 'mudou' 'entrou' 'saiu') indexOf: situacao).
	g at: k put: (g at: k) + 1.
	totais at: situacao put: (totais at: situacao) + 1! !

!ImperiumDwgCompara methodsFor: 'comparacao'!
compara
	| cA cB iguais |
	difs := OrderedCollection new. grupos := Dictionary new. totais := OrderedDictionary new.
	#('igual' 'mudou' 'entrou' 'saiu') do: [:x | totais at: x put: 0].
	ladoA := self colhe: docA. ladoB := self colhe: docB.
	ladoB keysAndValuesDo: [:k :b |
		(ladoA at: k ifAbsent: [nil])
			ifNil: [self junta: 'entrou' de: b o: ''; soma: 'entrou' em: b second]
			ifNotNil: [:a |
				a second = b second
					ifTrue: [self soma: 'igual' em: b second]
					ifFalse: [self junta: 'mudou' de: b o: (self diferencaDe: a second para: b second); soma: 'mudou' em: b second]]].
	ladoA keysAndValuesDo: [:k :a | (ladoB includesKey: k) ifFalse: [self junta: 'saiu' de: a o: ''; soma: 'saiu' em: a second]].
	"o que saiu e entrou igual (apagado e redesenhado) e as cópias novas no mesmo lugar"
	cA := self contaChaves: ladoA. cB := self contaChaves: ladoB.
	iguais := 0. duplicatas := 0.
	cB keysAndValuesDo: [:k :b | | na |
		na := (cA at: k ifAbsent: [nil]) ifNil: [0] ifNotNil: [:x | x first].
		iguais := iguais + (na min: b first).
		(b first > 1 and: [b first > na]) ifTrue: [
			duplicatas := duplicatas + 1.
			difs add: {'duplicata nova'. ''. ''. b second second. b second first. ''. ''. na printString , ' -> ' , b first printString , ' cópias iguais'}]].
	redesenhadas := iguais - (totais at: 'igual') max: 0.
	difs := difs asArray sorted: [:a :b | self linha: a antes: b]! !

!ImperiumDwgCompara methodsFor: 'comparacao'!
contaChaves: lado
	"assinatura -> {quantidade. assinatura em partes}"
	| r |
	r := Dictionary new.
	lado do: [:x | | c |
		c := r at: (self chave: x second) ifAbsentPut: [{0. x second}].
		c at: 1 put: c first + 1].
	^r! !

!ImperiumDwgCompara methodsFor: 'comparacao'!
linha: a antes: b
	"situação, camada, tipo, espaço, handle"
	#(1 4 5 2) do: [:i | (a at: i) = (b at: i) ifFalse: [^self class texto: (a at: i) antes: (b at: i)]].
	^(a third ifNil: ['']) <= (b third ifNil: [''])! !

!ImperiumDwgCompara methodsFor: 'comparacao'!
diferencaDe: a para: b
	| r |
	r := OrderedCollection new.
	a second = b second ifFalse: [r add: 'camada ' , a second , ' -> ' , b second].
	a third = b third ifFalse: [r add: 'cor ' , a third printString , ' -> ' , b third printString].
	a fourth = b fourth ifFalse: [r add: 'geometria/texto'].
	^'; ' join: r! !

"---------------- resultado"!

!ImperiumDwgCompara methodsFor: 'resultado'!
garante
	difs ifNil: [self compara]! !

!ImperiumDwgCompara methodsFor: 'resultado'!
igual
	self garante. ^totais at: 'igual'! !

!ImperiumDwgCompara methodsFor: 'resultado'!
mudou
	self garante. ^totais at: 'mudou'! !

!ImperiumDwgCompara methodsFor: 'resultado'!
entrou
	self garante. ^totais at: 'entrou'! !

!ImperiumDwgCompara methodsFor: 'resultado'!
saiu
	self garante. ^totais at: 'saiu'! !

!ImperiumDwgCompara methodsFor: 'resultado'!
redesenhadas
	"apagadas e desenhadas de novo iguais, com outro handle"
	self garante. ^redesenhadas! !

!ImperiumDwgCompara methodsFor: 'resultado'!
duplicatasNovas
	"grupos de entidades iguais no mesmo lugar que não havia antes"
	self garante. ^duplicatas! !

!ImperiumDwgCompara methodsFor: 'resultado'!
semDiferenca
	"true se nada mudou, entrou, saiu nem duplicou"
	^self mudou + self entrou + self saiu + self duplicatasNovas = 0! !

!ImperiumDwgCompara methodsFor: 'resultado'!
diferencas
	self garante.
	^ImperiumTabela colunas: #('situacao' 'espaco' 'handle' 'camada' 'tipo' 'x' 'y' 'o_que_mudou') linhas: difs! !

!ImperiumDwgCompara methodsFor: 'resultado'!
diferencas: situacao
	"'mudou', 'entrou', 'saiu' ou 'duplicata nova'"
	| t |
	t := self diferencas.
	^ImperiumTabela colunas: t colunas linhas: (t linhas select: [:l | l first = situacao])! !

!ImperiumDwgCompara methodsFor: 'resultado'!
porCamadaTipo
	self garante.
	^ImperiumTabela colunas: #('camada' 'tipo' 'igual' 'mudou' 'entrou' 'saiu')
		linhas: (grupos values asArray sorted: [:a :b | (self class texto: a first antes: b first) or: [a first = b first and: [(self class texto: b second antes: a second) not]]])! !

!ImperiumDwgCompara methodsFor: 'resultado'!
par: umHandle
	"{a entidade antes. a entidade depois}; nil no lado em que não existe"
	| h |
	h := umHandle asUppercase.
	self garante.
	^{ladoA. ladoB} collect: [:l | (l values detect: [:x | x first handle = h] ifNone: [nil]) ifNotNil: [:x | x first]]! !

"---------------- saída"!

!ImperiumDwgCompara methodsFor: 'saida'!
resumo
	"a tela do dwg_compara.py: totais e até 40 grupos de camada e tipo com diferença"
	| ls pe pd |
	self garante.
	pe := [:t :n | t size >= n ifTrue: [t] ifFalse: [t , (String new: n - t size withAll: Character space)]].
	pd := [:v :n | v printString padded: #left to: n with: Character space].
	ls := self porCamadaTipo linhas select: [:g | (g at: 4) + (g at: 5) + (g at: 6) > 0].
	^String streamContents: [:s |
		s nextPutAll: 'ANTES '; print: ladoA size; nextPutAll: ' | DEPOIS '; print: ladoB size; nextPutAll: ' entidades  ->  '; nextPutAll: self placar.
		(ls first: (ls size min: 40)) do: [:g |
			s newLine; nextPutAll: '  '; nextPutAll: (pe value: (g first first: (g first size min: 30)) value: 30); space; nextPutAll: (pe value: g second value: 12);
				nextPutAll: ' igual '; nextPutAll: (pd value: g third value: 5); nextPutAll: '  mudou '; nextPutAll: (pd value: g fourth value: 4);
				nextPutAll: '  entrou '; nextPutAll: (pd value: g fifth value: 4); nextPutAll: '  saiu '; nextPutAll: (pd value: (g at: 6) value: 4)].
		ls size > 40 ifTrue: [s newLine; nextPutAll: '  ... +'; print: ls size - 40; nextPutAll: ' grupos com diferença (ver CSV)']]! !

!ImperiumDwgCompara methodsFor: 'saida'!
placar
	self garante.
	^String streamContents: [:s |
		totais keysAndValuesDo: [:k :v | s nextPutAll: k; space; print: v; nextPutAll: ' | '].
		s nextPutAll: 'duplicatas novas '; print: duplicatas]! !

!ImperiumDwgCompara methodsFor: 'saida'!
dicionario
	"com os nomes de campo do compara.json do Python"
	| d t |
	t := self porCamadaTipo.
	d := OrderedDictionary new.
	d at: 'antes' put: docA caminho; at: 'depois' put: docB caminho; at: 'total' put: totais; at: 'redesenhadas_iguais' put: redesenhadas; at: 'duplicatas_novas' put: duplicatas;
		at: 'por_camada_tipo' put: (t linhas collect: [:l | | g |
			g := OrderedDictionary new. t colunas with: l do: [:c :v | g at: c put: v]. g]).
	^d! !

!ImperiumDwgCompara methodsFor: 'saida'!
gravaEm: umaPasta
	^self gravaEm: umaPasta substituindo: false! !

!ImperiumDwgCompara methodsFor: 'saida'!
gravaEm: umaPasta substituindo: sub
	"<antes>__X__<depois>.csv e .json. umaPasta nil = pasta de trabalho\compara. Recusa o acervo e, sem substituindo: true, arquivo que já existe. Devolve os caminhos"
	| base nomes curto |
	curto := [:n | n first: (n size min: 40)].
	base := (ImperiumOda pastaSaida: 'compara' saida: umaPasta permitirAcervo: false) , '\' , (curto value: docA nome) , '__X__' , (curto value: docB nome).
	nomes := {base , '.csv'. base , '.json'}.
	nomes do: [:n |
		ImperiumOda checaSaida: n entradas: ({docA caminho. docB caminho} reject: [:c | c isNil]) permitirAcervo: false.
		(sub ~~ true and: [n asFileEntry exists]) ifTrue: [ImperiumErro signal: 'ImperiumDwgCompara: já existe ' , n , ' (use substituindo: true)']].
	ImperiumDxfCsv gravar: nomes first cabecalho: self diferencas colunas linhas: self diferencas linhas casas: 3 substituindo: sub permitirAcervo: false.
	(ImperiumArquivo em: nomes second) gravar: (ImperiumJson escreverIndentado: self dicionario) substituindo: sub.
	^nomes! !

!ImperiumDwgCompara methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'ImperiumDwgCompara '; nextPutAll: docA nome; nextPutAll: ' x '; nextPutAll: docB nome; nextPutAll: ': '; nextPutAll: self placar;
		nextPutAll: ' | redesenhadas '; print: redesenhadas! !
