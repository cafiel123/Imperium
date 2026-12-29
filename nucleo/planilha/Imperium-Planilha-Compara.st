'Imperium-Planilha-Compara: diferenças entre duas revisões de uma planilha, casando as linhas pelo código do item (ImperiumRevisoes). 27/12/2026.'!

Object subclass: #ImperiumAlinhamento
	instanceVariableNames: 'a b ta tb posicoes'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Planilha'!

Object subclass: #ImperiumCasamento
	instanceVariableNames: 'antes depois colA colB pares soA soB chaveA chaveB blocosSoA blocosSoB renumerados rotulos descricoes mapa chaves'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Planilha'!

Object subclass: #ImperiumMudanca
	instanceVariableNames: 'aba item descricao celulaA celulaB coluna cabecalho antes depois diferenca formulaA formulaB tipo'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Planilha'!

Object subclass: #ImperiumDiferencaDeAba
	instanceVariableNames: 'aba abaA coluna pares edicoes recalculados totais comentarios links incluidos excluidos rotulos renumerados descricoes'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Planilha'!

Object subclass: #ImperiumRevisoes
	instanceVariableNames: 'antes depois nomes soA soB pedidas coluna tolerancia limiteMb maximo rotuloA rotuloB renomes casamentos lidas mapas diferencas puladas segundos'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Planilha'!

!ImperiumAlinhamento commentStamp: 'W06 27/Dec/2026' prior: 0!
Alinha duas sequências (textos ou Arrays de elementos comparáveis) como o difflib.SequenceMatcher do Python sem autojunk: (ImperiumAlinhamento de: x com: y) operacoes = Array de {#igual #troca #sai #entra. i1. i2. j1. j2} (posições a partir de 0, fim fora), semelhanca (0 a 1).!

!ImperiumCasamento commentStamp: 'W06 27/Dec/2026' prior: 0!
Casa as linhas de duas revisões da mesma aba: ImperiumCasamento de: abaAntes com: abaDepois colunaA: 1 colunaB: 1. pares (linha antes -> linha depois), soA soB, blocosSoA blocosSoB, renumerados, linhaNova: n (nil se foi excluída), mapa: n (com o deslocamento, para fórmula).!

!ImperiumMudanca commentStamp: 'W06 27/Dec/2026' prior: 0!
Uma diferença: aba item descricao celulaA celulaB coluna cabecalho tipo antes depois diferenca formulaA formulaB.!

!ImperiumDiferencaDeAba commentStamp: 'W06 27/Dec/2026' prior: 0!
Diferenças de uma aba, separadas: edicoes (alguém mudou fórmula ou valor), recalculados, totais, incluidos, excluidos, renumerados, descricoes, rotulos, comentarios, links. contagem = números na ordem do resumo.!

!ImperiumRevisoes commentStamp: 'W06 27/Dec/2026' prior: 0!
(ImperiumRevisoes de: 'C:\exemplo\REV02.xlsx' para: 'C:\exemplo\REV03.xlsx') abas: #('Orçamento'); rotulos: 'REV02,REV03'; texto. Separa o que foi EDITADO do que só foi RECALCULADO, com as linhas casadas pelo código do item e as fórmulas já renumeradas. resumo (ImperiumTabela), diferencas, edicoes, totais, incluidos, excluidos, texto (Markdown), gravarMd: gravarXlsx:. Opções antes de pedir: abas: colunaDoItem: tolerancia: limiteMb: (sem abas:, pula XML maior; 20) maximo: (linhas por seção no texto; 300).!

!ImperiumAlinhamento class methodsFor: 'criar'!
de: x com: y
	^self new setA: x b: y! !

!ImperiumAlinhamento class methodsFor: 'criar'!
semelhanca: x com: y
	"0 a 1; 0 se um dos dois for vazio"
	(x isEmpty or: [y isEmpty]) ifTrue: [^0.0].
	x = y ifTrue: [^1.0].
	^(self de: x com: y) semelhanca! !

!ImperiumAlinhamento methodsFor: 'private'!
setA: x b: y
	"troca cada elemento por um número: comparar fica barato"
	| ids lista |
	ta := x size. tb := y size.
	ids := Dictionary new.
	lista := OrderedCollection new.
	b := Array new: tb.
	1 to: tb do: [:j | | e k |
		e := y at: j.
		k := ids at: e ifAbsent: [lista add: OrderedCollection new. ids at: e put: lista size. lista size].
		b at: j put: k.
		(lista at: k) add: j - 1].
	a := Array new: ta.
	1 to: ta do: [:i | a at: i put: (ids at: (x at: i) ifAbsent: [0])].
	posicoes := (lista collect: [:l | l asArray]) asArray! !

!ImperiumAlinhamento methodsFor: 'private'!
maiorDe: alo ate: ahi e: blo ate: bhi
	"{i. j. tamanho} do maior trecho comum; no empate, o primeiro"
	| bi bj bt antes agora limpa troca |
	bi := alo. bj := blo. bt := 0.
	antes := Array new: tb + 1 withAll: 0.
	agora := Array new: tb + 1 withAll: 0.
	limpa := #().
	alo to: ahi - 1 do: [:i | | lista id n j |
		id := a at: i + 1.
		lista := id = 0 ifTrue: [#()] ifFalse: [posicoes at: id].
		n := lista size.
		1 to: n do: [:q |
			j := lista at: q.
			(j >= blo and: [j < bhi]) ifTrue: [ | k |
				k := (antes at: j + 1) + 1.
				agora at: j + 2 put: k.
				k > bt ifTrue: [bi := i - k + 1. bj := j - k + 1. bt := k]]].
		1 to: limpa size do: [:q | antes at: (limpa at: q) + 2 put: 0].
		limpa := lista.
		troca := antes. antes := agora. agora := troca].
	^{bi. bj. bt}! !

!ImperiumAlinhamento methodsFor: 'private'!
trechos
	"trechos iguais em ordem, os vizinhos juntados, com {ta. tb. 0} no fim"
	| fila achados saida i1 j1 k1 |
	fila := OrderedCollection with: {0. ta. 0. tb}.
	achados := OrderedCollection new.
	[fila isEmpty] whileFalse: [ | f m |
		f := fila removeLast.
		m := self maiorDe: f first ate: f second e: f third ate: f fourth.
		m third > 0 ifTrue: [
			achados add: m.
			(f first < m first and: [f third < m second]) ifTrue: [fila addLast: {f first. m first. f third. m second}].
			(m first + m third < f second and: [m second + m third < f fourth]) ifTrue: [fila addLast: {m first + m third. f second. m second + m third. f fourth}]]].
	saida := OrderedCollection new.
	i1 := 0. j1 := 0. k1 := 0.
	(achados asArray sort: [:p :q | p first <= q first]) do: [:m |
		(i1 + k1 = m first and: [j1 + k1 = m second])
			ifTrue: [k1 := k1 + m third]
			ifFalse: [
				k1 > 0 ifTrue: [saida add: {i1. j1. k1}].
				i1 := m first. j1 := m second. k1 := m third]].
	k1 > 0 ifTrue: [saida add: {i1. j1. k1}].
	saida add: {ta. tb. 0}.
	^saida! !

!ImperiumAlinhamento methodsFor: 'consultar'!
operacoes
	| i j saida |
	i := 0. j := 0.
	saida := OrderedCollection new.
	self trechos do: [:m |
		(i < m first and: [j < m second]) ifTrue: [saida add: {#troca. i. m first. j. m second}]
			ifFalse: [i < m first ifTrue: [saida add: {#sai. i. m first. j. m second}]
				ifFalse: [j < m second ifTrue: [saida add: {#entra. i. m first. j. m second}]]].
		i := m first + m third. j := m second + m third.
		m third > 0 ifTrue: [saida add: {#igual. m first. i. m second. j}]].
	^saida! !

!ImperiumAlinhamento methodsFor: 'consultar'!
semelhanca
	ta + tb = 0 ifTrue: [^1.0].
	^2.0 * (self trechos inject: 0 into: [:s :m | s + m third]) / (ta + tb)! !

!ImperiumAlinhamento methodsFor: 'consultar'!
semelhancaMaxima
	"limite superior barato da semelhanca"
	| sobra n |
	ta + tb = 0 ifTrue: [^1.0].
	sobra := posicoes collect: [:l | l size].
	n := 0.
	a do: [:id | (id > 0 and: [(sobra at: id) > 0]) ifTrue: [sobra at: id put: (sobra at: id) - 1. n := n + 1]].
	^2.0 * n / (ta + tb)! !

!ImperiumCasamento class methodsFor: 'criar'!
de: abaAntes com: abaDepois colunaA: ca colunaB: cb
	"colunas do código do item (número); sem uma delas, alinha a aba inteira pelo conteúdo das linhas"
	^self new setAntes: abaAntes depois: abaDepois colA: ca colB: cb! !

!ImperiumCasamento class methodsFor: 'criar'!
nomes: na com: nb
	"Casa os nomes das abas: igual; sem acento nem caixa; parecido (0,8 ou mais). Answer {Dictionary antes -> depois. só antes. só depois}"
	| m resto |
	m := OrderedDictionary new.
	resto := nb asOrderedCollection.
	na do: [:x | (resto includes: x) ifTrue: [m at: x put: x. resto remove: x]].
	na do: [:x | (m includesKey: x) ifFalse: [
		(resto detect: [:y | (ImperiumNome norma: y) = (ImperiumNome norma: x)] ifNone: [nil]) ifNotNil: [:y | m at: x put: y. resto remove: y]]].
	na do: [:x | ((m includesKey: x) or: [resto isEmpty]) ifFalse: [ | melhor nota |
		melhor := nil. nota := -1.
		resto do: [:y | | q | q := ImperiumAlinhamento semelhanca: (ImperiumNome norma: x) com: (ImperiumNome norma: y). q > nota ifTrue: [melhor := y. nota := q]].
		nota >= 0.8 ifTrue: [m at: x put: melhor. resto remove: melhor]]].
	^{m. (na reject: [:x | m includesKey: x]) asArray. resto asArray}! !

!ImperiumCasamento methodsFor: 'private'!
setAntes: x depois: y colA: ca colB: cb
	antes := x. depois := y. colA := ca. colB := cb.
	pares := OrderedCollection new. soA := OrderedCollection new. soB := OrderedCollection new.
	chaveA := Dictionary new. chaveB := Dictionary new.
	blocosSoA := OrderedCollection new. blocosSoB := OrderedCollection new.
	renumerados := OrderedCollection new. rotulos := OrderedCollection new. descricoes := OrderedCollection new.
	(ca notNil and: [cb notNil])
		ifTrue: [self casaBlocos]
		ifFalse: [self alinha: antes linhas com: depois linhas].
	pares := pares asArray sort: [:p :q | p key < q key or: [p key = q key and: [p value <= q value]]].
	soA := soA asArray sort. soB := soB asArray sort.
	mapa := Dictionary new.
	pares do: [:p | mapa at: p key put: p value].
	chaves := mapa keys asArray sort.
	"as abas não ficam presas aqui"
	antes := nil. depois := nil! !

!ImperiumCasamento methodsFor: 'private'!
assinatura: linha de: aba
	"Texto que identifica a linha: coluna e valor de cada célula, número com 4 casas, espaços repetidos juntados"
	^String streamContents: [:ws |
		(aba celulasDaLinha: linha) do: [:c | | v |
			v := c valor.
			ws nextPutAll: c coluna printString.
			v isNil ifTrue: [ws nextPut: $n].
			v isString ifTrue: [ws nextPut: $t; nextPutAll: (ImperiumEndereco junta: v)].
			v isFloat ifTrue: [ws nextPut: $f; nextPutAll: (self quatroCasas: v)].
			(v isKindOf: Boolean) ifTrue: [ws nextPutAll: (v ifTrue: ['f10000'] ifFalse: ['f0'])].
			(v isKindOf: DateAndTime) ifTrue: [ws nextPut: $d; nextPutAll: (ImperiumEndereco pythonDe: v)].
			ws nextPut: (Character codePoint: 1)]]! !

!ImperiumCasamento methodsFor: 'private'!
quatroCasas: x
	| y f |
	(x isNaN or: [x isInfinite]) ifTrue: [^x printString].
	x fractionPart = 0.0 ifTrue: [^(x truncated * 10000) printString].
	x abs < 1.0e9 ifTrue: [
		y := x * 10000.0.
		f := y fractionPart abs.
		(f - 0.5) abs > 0.001 ifTrue: [^y rounded printString]].
	y := ImperiumBr escalado: x casas: 4.
	^(x < 0 ifTrue: [y negated] ifFalse: [y]) printString! !

!ImperiumCasamento methodsFor: 'private'!
alinha: la com: lb
	"la e lb: linhas; casa pelo conteúdo"
	| sa sb |
	(la isEmpty or: [lb isEmpty]) ifTrue: [soA addAll: la. soB addAll: lb. ^self].
	sa := (la collect: [:l | self assinatura: l de: antes]) asArray.
	sb := (lb collect: [:l | self assinatura: l de: depois]) asArray.
	sa = sb ifTrue: [1 to: la size do: [:k | pares add: (la at: k) -> (lb at: k)]. ^self].
	(ImperiumAlinhamento de: sa com: sb) operacoes do: [:o | | i1 i2 j1 j2 n |
		i1 := o at: 2. i2 := o at: 3. j1 := o at: 4. j2 := o at: 5.
		n := i2 - i1 min: j2 - j1.
		1 to: n do: [:k | pares add: (la at: i1 + k) -> (lb at: j1 + k)].
		i1 + n + 1 to: i2 do: [:k | soA add: (la at: k)].
		j1 + n + 1 to: j2 do: [:k | soB add: (lb at: k)]]! !

!ImperiumCasamento methodsFor: 'private'!
identidade: bloco de: aba item: ci descricao: cd
	"O bloco pelo conteúdo: a descrição, ou os textos da linha; totalizador, o texto com os números trocados por #"
	| k v t |
	k := bloco key.
	k = '(início)' ifTrue: [^k].
	(k beginsWith: 'TXT:') ifTrue: [^self semNumeros: (ImperiumNome norma: ((k copyFrom: 5 to: k size) copyUpTo: $#))].
	cd ifNotNil: [
		v := aba valorLinha: bloco value first coluna: cd.
		v isString ifTrue: [^ImperiumNome norma: v]].
	t := (aba celulasDaLinha: bloco value first) select: [:c | c coluna ~= ci and: [c valor isString]].
	t := String streamContents: [:ws | t do: [:c | ws nextPutAll: (ImperiumNome norma: c valor)] separatedBy: [ws nextPut: $|]].
	^t isEmpty ifTrue: [k] ifFalse: [t]! !

!ImperiumCasamento methodsFor: 'private'!
semNumeros: t
	| dentro |
	dentro := false.
	^String streamContents: [:ws |
		t do: [:c |
			(c isDigit or: [c = $. or: [c = $,]])
				ifTrue: [dentro ifFalse: [ws nextPut: $#]. dentro := true]
				ifFalse: [ws nextPut: c. dentro := false]]]! !

!ImperiumCasamento methodsFor: 'private'!
casaBlocos
	"Blocos alinhados pelo conteúdo, na ordem: item incluído no meio do grupo, que renumera os seguintes, não vira cascata de alterações.
	 Onde o conteúdo não casa: mesmo código e descrição parecida; descrição muito parecida; mesmo código; por fim, descrição igual fora do lugar."
	| ba bb da db sa sb par livresA livresB |
	ba := antes blocos: colA. bb := depois blocos: colB.
	da := antes colunaDaDescricao: colA. db := depois colunaDaDescricao: colB.
	ba do: [:p | p value do: [:l | chaveA at: l put: p key]].
	bb do: [:p | p value do: [:l | chaveB at: l put: p key]].
	sa := ba collect: [:p | self identidade: p de: antes item: colA descricao: da].
	sb := bb collect: [:p | self identidade: p de: depois item: colB descricao: db].
	par := Dictionary new.
	livresA := OrderedCollection new. livresB := OrderedCollection new.
	(ImperiumAlinhamento de: sa com: sb) operacoes do: [:o | | ia ib |
		o first = #igual
			ifTrue: [1 to: (o at: 3) - (o at: 2) do: [:k | par at: (o at: 2) + k put: (o at: 4) + k]]
			ifFalse: [
				ia := ((o at: 2) + 1 to: (o at: 3)) asOrderedCollection.
				ib := ((o at: 4) + 1 to: (o at: 5)) asOrderedCollection.
				#(1 2 3) do: [:criterio | self criterio: criterio blocosA: ba b: bb textosA: sa b: sb livresA: ia b: ib em: par].
				livresA addAll: ia. livresB addAll: ib]].
	livresA copy do: [:i | | c |
		c := livresB select: [:j | (sb at: j) = (sa at: i) and: [(sa at: i) ~= (ba at: i) key]].
		c size = 1 ifTrue: [par at: i put: c first. livresA remove: i. livresB remove: c first]].
	par keys asArray sort do: [:i | | j ka kb la lb |
		j := par at: i.
		ka := (ba at: i) key. kb := (bb at: j) key.
		la := (ba at: i) value. lb := (bb at: j) value.
		ka = '(início)'
			ifTrue: [self alinha: la com: lb]
			ifFalse: [
				ka ~= kb
					ifTrue: [
						((ka beginsWith: 'TXT:') or: [kb beginsWith: 'TXT:'])
							ifTrue: [rotulos add: {ka copyReplaceAll: 'TXT:' with: ''. kb copyReplaceAll: 'TXT:' with: ''}]
							ifFalse: [renumerados add: {ka copyUpTo: $#. kb copyUpTo: $#. la first. lb first}]]
					ifFalse: [
						((sa at: i) ~= (sb at: j) and: [(ka beginsWith: 'TXT:') not]) ifTrue: [descricoes add: {ka copyUpTo: $#. la first. lb first}]].
				pares add: la first -> lb first.
				self alinha: la allButFirst com: lb allButFirst]].
	livresA asArray sort do: [:i | blocosSoA add: (ba at: i) key. soA addAll: (ba at: i) value].
	livresB asArray sort do: [:j | blocosSoB add: (bb at: j) key. soB addAll: (bb at: j) value]! !

!ImperiumCasamento methodsFor: 'private'!
criterio: qual blocosA: ba b: bb textosA: sa b: sb livresA: ia b: ib em: par
	| limite |
	limite := #(0.5 0.75 0.0) at: qual.
	ia copy do: [:i | | melhor nota q x y m |
		melhor := nil. nota := -1.
		x := sa at: i.
		ib do: [:j |
			(qual = 2 or: [(bb at: j) key = (ba at: i) key]) ifTrue: [
				q := nil.
				qual = 3
					ifTrue: [q := 0.0]
					ifFalse: [
						y := sb at: j.
						"limites baratos antes da conta cheia"
						(2.0 * (x size min: y size) / (x size + y size max: 1)) >= limite ifTrue: [
							m := ImperiumAlinhamento de: x com: y.
							m semelhancaMaxima >= limite ifTrue: [
								q := m semelhanca.
								q < limite ifTrue: [q := nil]]]].
				(q notNil and: [q > nota]) ifTrue: [melhor := j. nota := q]]].
		melhor ifNotNil: [par at: i put: melhor. ia remove: i. ib remove: melhor]]! !

!ImperiumCasamento methodsFor: 'acesso'!
pares
	^pares! !

!ImperiumCasamento methodsFor: 'acesso'!
soA
	"linhas só na revisão de antes"
	^soA! !

!ImperiumCasamento methodsFor: 'acesso'!
soB
	^soB! !

!ImperiumCasamento methodsFor: 'acesso'!
blocosSoA
	^blocosSoA! !

!ImperiumCasamento methodsFor: 'acesso'!
blocosSoB
	^blocosSoB! !

!ImperiumCasamento methodsFor: 'acesso'!
chaveA: linha
	^chaveA at: linha ifAbsent: [nil]! !

!ImperiumCasamento methodsFor: 'acesso'!
chaveB: linha
	^chaveB at: linha ifAbsent: [nil]! !

!ImperiumCasamento methodsFor: 'acesso'!
colA
	^colA! !

!ImperiumCasamento methodsFor: 'acesso'!
colB
	^colB! !

!ImperiumCasamento methodsFor: 'acesso'!
renumerados
	"{código antes. código depois. linha antes. linha depois}"
	^renumerados! !

!ImperiumCasamento methodsFor: 'acesso'!
rotulos
	^rotulos! !

!ImperiumCasamento methodsFor: 'acesso'!
descricoes
	^descricoes! !

!ImperiumCasamento methodsFor: 'consultar'!
linhaNova: n
	"linha correspondente na revisão de depois, ou nil"
	^mapa at: n ifAbsent: [nil]! !

!ImperiumCasamento methodsFor: 'consultar'!
mapa: n
	"como linhaNova:, mas a linha sem par segue o deslocamento da linha casada anterior"
	| i j m |
	(mapa at: n ifAbsent: [nil]) ifNotNil: [:x | ^x].
	i := 1. j := chaves size.
	[i <= j] whileTrue: [m := i + j // 2. (chaves at: m) <= n ifTrue: [i := m + 1] ifFalse: [j := m - 1]].
	j = 0 ifTrue: [^n].
	m := chaves at: j.
	^(mapa at: m) + n - m! !

!ImperiumCasamento methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'ImperiumCasamento '; print: pares size; nextPutAll: ' linhas casadas, '; print: soA size; nextPutAll: ' só antes, ';
		print: soB size; nextPutAll: ' só depois, '; print: renumerados size; nextPutAll: ' itens renumerados'! !

!ImperiumMudanca class methodsFor: 'criar'!
aba: a item: i descricao: d celulaA: x celulaB: y tipo: t antes: v depois: w
	^self new setAba: a item: i descricao: d celulaA: x celulaB: y tipo: t antes: v depois: w! !

!ImperiumMudanca methodsFor: 'private'!
setAba: a item: i descricao: d celulaA: x celulaB: y tipo: t antes: v depois: w
	aba := a. item := i. descricao := d. celulaA := x. celulaB := y. tipo := t. antes := v. depois := w.
	coluna := ''. cabecalho := ''. formulaA := ''. formulaB := ''! !

!ImperiumMudanca methodsFor: 'private'!
coluna: c cabecalho: h diferenca: d formulaA: x formulaB: y
	coluna := c. cabecalho := h. diferenca := d. formulaA := x. formulaB := y! !

!ImperiumMudanca methodsFor: 'private'!
comTipo: t
	^self copy setTipo: t! !

!ImperiumMudanca methodsFor: 'private'!
setTipo: t
	tipo := t! !

!ImperiumMudanca methodsFor: 'acesso'!
aba
	^aba! !

!ImperiumMudanca methodsFor: 'acesso'!
item
	^item! !

!ImperiumMudanca methodsFor: 'acesso'!
descricao
	^descricao! !

!ImperiumMudanca methodsFor: 'acesso'!
celulaA
	^celulaA! !

!ImperiumMudanca methodsFor: 'acesso'!
celulaB
	^celulaB! !

!ImperiumMudanca methodsFor: 'acesso'!
coluna
	^coluna! !

!ImperiumMudanca methodsFor: 'acesso'!
cabecalho
	^cabecalho! !

!ImperiumMudanca methodsFor: 'acesso'!
tipo
	^tipo! !

!ImperiumMudanca methodsFor: 'acesso'!
antes
	^antes! !

!ImperiumMudanca methodsFor: 'acesso'!
depois
	^depois! !

!ImperiumMudanca methodsFor: 'acesso'!
diferenca
	^diferenca! !

!ImperiumMudanca methodsFor: 'acesso'!
formulaA
	^formulaA! !

!ImperiumMudanca methodsFor: 'acesso'!
formulaB
	^formulaB! !

!ImperiumMudanca methodsFor: 'acesso'!
onde
	^celulaA , '→' , celulaB! !

!ImperiumMudanca methodsFor: 'acesso'!
nomeDaColuna
	^cabecalho isEmpty ifTrue: [coluna] ifFalse: [cabecalho]! !

!ImperiumMudanca methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: aba; nextPut: $!!; nextPutAll: (celulaB isEmpty ifTrue: [celulaA] ifFalse: [celulaB]).
	item isEmpty ifFalse: [aStream nextPutAll: ' ['; nextPutAll: item; nextPut: $]].
	aStream space; nextPutAll: tipo; nextPutAll: ': '; nextPutAll: (ImperiumNome curto: (ImperiumBr de: antes) em: 40); nextPutAll: ' → '; nextPutAll: (ImperiumNome curto: (ImperiumBr de: depois) em: 40)! !

!ImperiumDiferencaDeAba methodsFor: 'private'!
setAba: b antes: a coluna: c pares: n
	aba := b. abaA := a. coluna := c. pares := n.
	edicoes := OrderedCollection new. recalculados := OrderedCollection new. totais := OrderedCollection new.
	comentarios := OrderedCollection new. links := OrderedCollection new.
	incluidos := OrderedCollection new. excluidos := OrderedCollection new.
	rotulos := #(). renumerados := #(). descricoes := #()! !

!ImperiumDiferencaDeAba methodsFor: 'private'!
rotulos: r renumerados: n descricoes: d
	rotulos := r. renumerados := n. descricoes := d! !

!ImperiumDiferencaDeAba methodsFor: 'acesso'!
aba
	^aba! !

!ImperiumDiferencaDeAba methodsFor: 'acesso'!
abaA
	^abaA! !

!ImperiumDiferencaDeAba methodsFor: 'acesso'!
coluna
	"letra da coluna do item, ou nil"
	^coluna! !

!ImperiumDiferencaDeAba methodsFor: 'acesso'!
pares
	^pares! !

!ImperiumDiferencaDeAba methodsFor: 'acesso'!
edicoes
	^edicoes! !

!ImperiumDiferencaDeAba methodsFor: 'acesso'!
recalculados
	^recalculados! !

!ImperiumDiferencaDeAba methodsFor: 'acesso'!
totais
	^totais! !

!ImperiumDiferencaDeAba methodsFor: 'acesso'!
comentarios
	^comentarios! !

!ImperiumDiferencaDeAba methodsFor: 'acesso'!
links
	^links! !

!ImperiumDiferencaDeAba methodsFor: 'acesso'!
incluidos
	^incluidos! !

!ImperiumDiferencaDeAba methodsFor: 'acesso'!
excluidos
	^excluidos! !

!ImperiumDiferencaDeAba methodsFor: 'acesso'!
rotulos
	^rotulos! !

!ImperiumDiferencaDeAba methodsFor: 'acesso'!
renumerados
	"{código antes. código depois. célula antes. célula depois. descrição}"
	^renumerados! !

!ImperiumDiferencaDeAba methodsFor: 'acesso'!
descricoes
	"{item. célula antes. célula depois. texto antes. texto depois}"
	^descricoes! !

!ImperiumDiferencaDeAba methodsFor: 'acesso'!
contagem
	"incluídos excluídos renumerados edições recalculados totais comentários links"
	^{incluidos size. excluidos size. renumerados size. edicoes size. recalculados size. totais size. comentarios size. links size}! !

!ImperiumDiferencaDeAba methodsFor: 'acesso'!
mudou
	^descricoes notEmpty or: [self contagem anySatisfy: [:n | n > 0]]! !

!ImperiumDiferencaDeAba methodsFor: 'texto'!
tabela: colunas de: lista maximo: maximo linha: umBloco titulo: titulo em: ws
	| n |
	lista isEmpty ifTrue: [^self].
	n := lista size min: maximo.
	ws nextPut: Character lf; nextPut: Character lf; nextPutAll: '### '; nextPutAll: titulo; nextPutAll: ': '; print: lista size; nextPut: Character lf; nextPut: Character lf;
		nextPutAll: (ImperiumNome tabelaMd: colunas linhas: ((1 to: n) asArray collect: [:i | umBloco value: (lista at: i)])).
	lista size > maximo ifTrue: [ws nextPut: Character lf; nextPutAll: '… mais '; print: lista size - maximo; nextPutAll: ' (ver --xlsx)']! !

!ImperiumDiferencaDeAba methodsFor: 'texto'!
texto: maximo
	"Markdown da aba, com até maximo linhas por seção"
	| c t |
	c := [:x :n | ImperiumNome curto: x em: n].
	t := [:x | ImperiumBr de: x].
	^String streamContents: [:ws |
		ws nextPut: Character lf; nextPutAll: '## Aba '''; nextPutAll: aba; nextPut: $'.
		abaA = aba ifFalse: [ws nextPutAll: ' (antes '''; nextPutAll: abaA; nextPutAll: ''')'].
		ws nextPutAll: ' — casamento por '; nextPutAll: (coluna ifNil: ['alinhamento de linhas'] ifNotNil: ['item, coluna ' , coluna]).
		self tabela: #('item/rótulo' 'célula A→B' 'coluna' 'antes' 'depois' 'diferença') de: totais maximo: maximo linha: [:x |
			{c value: (x item isEmpty ifTrue: [x descricao] ifFalse: [x item]) value: 50. x onde. c value: x nomeDaColuna value: 40. t value: x antes. t value: x depois. t value: x diferenca}]
			titulo: 'Totais (antes → depois)' em: ws.
		{{incluidos. 'Incluídos'}. {excluidos. 'Excluídos'}} do: [:g |
			self tabela: #('tipo' 'item' 'descrição' 'onde' 'conteúdo') de: g first maximo: maximo linha: [:x |
				{x tipo. x item. c value: x descricao value: 70. x celulaA , x celulaB. c value: (x antes , x depois) value: 160}] titulo: g second em: ws].
		self tabela: #('antes' 'depois' 'célula A→B' 'descrição') de: renumerados maximo: maximo linha: [:x | {x first. x second. x third , '→' , x fourth. x last}]
			titulo: 'Itens renumerados (mesmo serviço, código novo)' em: ws.
		self tabela: #('item' 'célula A→B' 'antes' 'depois') de: descricoes maximo: maximo linha: [:x |
			{x first. x second , '→' , x third. c value: x fourth value: 90. c value: x last value: 90}] titulo: 'Descrição alterada (mesmo item)' em: ws.
		rotulos isEmpty ifFalse: [
			ws nextPut: Character lf; nextPut: Character lf; nextPutAll: '### Rótulos de totalizador que mudaram de texto'; nextPut: Character lf.
			rotulos do: [:x | ws nextPut: Character lf; nextPutAll: '- '; nextPutAll: (c value: x first value: 90); nextPutAll: ' → '; nextPutAll: (c value: x second value: 90)]].
		self tabela: #('item' 'descrição' 'célula A→B' 'coluna' 'tipo' 'antes' 'depois' 'fórmula antes' 'fórmula depois') de: edicoes maximo: maximo linha: [:x |
			{x item. c value: x descricao value: 45. x onde. c value: x nomeDaColuna value: 30. x tipo. c value: (t value: x antes) value: 70. c value: (t value: x depois) value: 70.
				c value: x formulaA value: 70. c value: x formulaB value: 70}] titulo: 'Edições (fórmula ou valor digitado mudou)' em: ws.
		self tabela: #('item' 'célula A→B' 'coluna' 'antes' 'depois' 'diferença') de: recalculados maximo: maximo linha: [:x |
			{x item. x onde. c value: x nomeDaColuna value: 30. c value: (t value: x antes) value: 60. c value: (t value: x depois) value: 60. t value: x diferenca}]
			titulo: 'Recalculados (mesma fórmula, valor novo)' em: ws.
		self tabela: #('item' 'célula A→B' 'tipo' 'antes' 'depois') de: comentarios maximo: maximo linha: [:x |
			{x item. x onde. x tipo. c value: x antes value: 120. c value: x depois value: 120}] titulo: 'Comentários' em: ws.
		self tabela: #('item' 'célula A→B' 'antes' 'depois') de: links maximo: maximo linha: [:x |
			{x item. x onde. c value: x antes value: 90. c value: x depois value: 90}] titulo: 'Links' em: ws]! !

!ImperiumDiferencaDeAba methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'aba '''; nextPutAll: aba; nextPutAll: ''': '.
	#('incluídos' 'excluídos' 'renumerados' 'edições' 'recalculados' 'totais' 'comentários' 'links') with: self contagem do: [:n :k |
		k > 0 ifTrue: [aStream nextPutAll: n; space; print: k; nextPutAll: '; ']].
	aStream print: pares; nextPutAll: ' linhas casadas'! !

!ImperiumRevisoes class methodsFor: 'criar'!
de: caminhoAntes para: caminhoDepois
	^self new setAntes: (ImperiumPlanilha em: caminhoAntes) depois: (ImperiumPlanilha em: caminhoDepois)! !

!ImperiumRevisoes methodsFor: 'private'!
setAntes: x depois: y
	| r |
	antes := x. depois := y.
	r := ImperiumCasamento nomes: x abas com: y abas.
	nomes := r first. soA := r second. soB := r third.
	renomes := nomes associations reject: [:p | p key = p value].
	tolerancia := 1.0e-6. limiteMb := 20. maximo := 300. rotuloA := 'A'. rotuloB := 'B'! !

!ImperiumRevisoes methodsFor: 'opcoes'!
abas: umaListaDePedidos
	pedidas := umaListaDePedidos isString ifTrue: [{umaListaDePedidos}] ifFalse: [umaListaDePedidos].
	diferencas := nil! !

!ImperiumRevisoes methodsFor: 'opcoes'!
colunaDoItem: letra
	coluna := letra ifNotNil: [ImperiumEndereco coluna: letra].
	diferencas := nil! !

!ImperiumRevisoes methodsFor: 'opcoes'!
tolerancia: x
	tolerancia := x. diferencas := nil! !

!ImperiumRevisoes methodsFor: 'opcoes'!
limiteMb: x
	limiteMb := x. diferencas := nil! !

!ImperiumRevisoes methodsFor: 'opcoes'!
maximo: n
	maximo := n! !

!ImperiumRevisoes methodsFor: 'opcoes'!
rotulos: texto
	"'REV02,REV03'"
	| p |
	p := texto findTokens: ','.
	rotuloA := p first. rotuloB := p size > 1 ifTrue: [p second] ifFalse: ['B']! !

!ImperiumRevisoes methodsFor: 'private'!
cabe: nomeA
	^(antes tamanhoDa: nomeA) <= (limiteMb * 1000000) and: [(depois tamanhoDa: (nomes at: nomeA)) <= (limiteMb * 1000000)]! !

!ImperiumRevisoes methodsFor: 'private'!
abasDe: nomeA
	"{aba antes. aba depois}, relidas se já saíram da memória (guarda as últimas, até 700 mil células)"
	| r soma |
	(lidas detect: [:p | p key = nomeA] ifNone: [nil]) ifNotNil: [:p | ^p value].
	r := {antes aba: nomeA. depois aba: (nomes at: nomeA)}.
	lidas addFirst: nomeA -> r.
	soma := 0.
	lidas := lidas select: [:p | soma := soma + p value first total + p value second total. p key = nomeA or: [soma < 700000]].
	^r! !

!ImperiumRevisoes methodsFor: 'private'!
casamentoDe: nomeA
	^casamentos at: nomeA ifAbsent: [ | ab ca cb |
		ab := self abasDe: nomeA.
		ca := coluna ifNil: [ab first colunaDoItem].
		cb := coluna ifNil: [ab second colunaDoItem].
		(ca isNil or: [cb isNil]) ifTrue: [ca := cb := ca ifNil: [cb]].
		casamentos at: nomeA put: (ImperiumCasamento de: ab first com: ab second colunaA: ca colunaB: cb)]! !

!ImperiumRevisoes methodsFor: 'private'!
mapaDe: citada
	"Bloco linha antes -> linha depois da aba citada numa fórmula; nil se não dá para casar"
	^mapas at: citada ifAbsent: [ | alvo c |
		alvo := (nomes includesKey: citada) ifTrue: [citada] ifFalse: [nomes keys detect: [:n | (ImperiumNome minusculas: n) = (ImperiumNome minusculas: citada)] ifNone: [nil]].
		mapas at: citada put: ((alvo isNil or: [(casamentos includesKey: alvo) not and: [(self cabe: alvo) not]])
			ifTrue: [nil]
			ifFalse: [c := self casamentoDe: alvo. [:n | c mapa: n]])]! !

!ImperiumRevisoes methodsFor: 'private'!
formula: f igualA: g na: nomeA
	| m |
	(f isNil or: [g isNil]) ifTrue: [^f isNil and: [g isNil]].
	m := ImperiumFormula mapeia: f aba: nomeA mapas: [:n | self mapaDe: n].
	renomes do: [:p | {'''' , p key , '''!!'. p key , '!!'} do: [:q |
		(m includesSubString: q) ifTrue: [m := m copyReplaceAll: q with: '''' , p value , '''!!']]].
	^m = g or: [(ImperiumFormula normaliza: m) = (ImperiumFormula normaliza: g)]! !

!ImperiumRevisoes methodsFor: 'private'!
valor: v igualA: w
	| x y |
	(v isFloat and: [w isFloat]) ifTrue: [
		v = w ifTrue: [^true].
		^(v - w) abs <= (tolerancia max: 1.0e-9 * (v abs max: w abs))].
	(v isString and: [w isString]) ifTrue: [^v = w or: [(ImperiumEndereco junta: v) = (ImperiumEndereco junta: w)]].
	v isNil ifTrue: [^w isNil or: [w isString and: [(ImperiumEndereco apara: w) isEmpty]]].
	w isNil ifTrue: [^v isString and: [(ImperiumEndereco apara: v) isEmpty]].
	x := v == true ifTrue: [1.0] ifFalse: [v == false ifTrue: [0.0] ifFalse: [v]].
	y := w == true ifTrue: [1.0] ifFalse: [w == false ifTrue: [0.0] ifFalse: [w]].
	^x class = y class and: [x = y]! !

!ImperiumRevisoes methodsFor: 'consultar'!
diferencas
	"uma ImperiumDiferencaDeAba por aba comparada"
	^diferencas ifNil: [ | alvo t |
		t := Time millisecondClockValue.
		casamentos := Dictionary new. mapas := Dictionary new. lidas := OrderedCollection new. puladas := #().
		pedidas
			ifNil: [
				alvo := antes abas select: [:n | (nomes includesKey: n) and: [self cabe: n]].
				puladas := antes abas select: [:n | (nomes includesKey: n) and: [(alvo includes: n) not]]]
			ifNotNil: [
				alvo := pedidas collect: [:p | | n |
					n := antes nomeDaAba: p.
					(nomes includesKey: n) ifFalse: [^ImperiumErro signal: 'a aba ''' , n , ''' não tem correspondente em ' , (ImperiumCaminho nome: depois caminho)].
					n]].
		diferencas := alvo asArray collect: [:n | self comparaAba: n].
		casamentos := nil. mapas := nil. lidas := nil.
		segundos := Time millisecondClockValue - t / 1000.0.
		diferencas]! !

!ImperiumRevisoes methodsFor: 'consultar'!
casamento: aba
	"ImperiumCasamento das linhas de uma aba (para levar comentário, medição etc. de uma revisão à outra)"
	casamentos := Dictionary new. lidas := OrderedCollection new.
	^[self casamentoDe: (antes nomeDaAba: aba)] ensure: [casamentos := nil. lidas := nil]! !

!ImperiumRevisoes methodsFor: 'consultar'!
comQueMudou
	^self diferencas select: [:d | d mudou]! !

!ImperiumRevisoes methodsFor: 'consultar'!
edicoes
	"ImperiumLista de todas as edições (fórmula ou valor digitado), de todas as abas"
	^self junta: [:d | d edicoes]! !

!ImperiumRevisoes methodsFor: 'consultar'!
totais
	^self junta: [:d | d totais]! !

!ImperiumRevisoes methodsFor: 'consultar'!
recalculados
	^self junta: [:d | d recalculados]! !

!ImperiumRevisoes methodsFor: 'consultar'!
incluidos
	^self junta: [:d | d incluidos]! !

!ImperiumRevisoes methodsFor: 'consultar'!
excluidos
	^self junta: [:d | d excluidos]! !

!ImperiumRevisoes methodsFor: 'consultar'!
comentarios
	^self junta: [:d | d comentarios]! !

!ImperiumRevisoes methodsFor: 'private'!
junta: umBloco
	| l |
	l := OrderedCollection new.
	self diferencas do: [:d | l addAll: (umBloco value: d)].
	^ImperiumLista de: l! !

!ImperiumRevisoes methodsFor: 'consultar'!
resumo
	"ImperiumTabela com uma linha por aba comparada"
	^ImperiumTabela colunas: #('aba' 'casamento' 'linhas casadas' 'incluídos' 'excluídos' 'renumerados' 'edições' 'recalculados' 'totais' 'comentários' 'links')
		linhas: (self diferencas collect: [:d | {d aba. d coluna ifNil: ['linhas'] ifNotNil: ['item (' , d coluna , ')']. d pares} , d contagem])! !

!ImperiumRevisoes methodsFor: 'private'!
total: texto
	| t |
	t := (ImperiumNome norma: texto) asUppercase.
	^#('TOTAL' 'VALOR' 'SOMA' 'ORCAMENTO' 'GERAL') anySatisfy: [:p | t includesSubString: p]! !

!ImperiumRevisoes methodsFor: 'private'!
comecaTotal: texto
	| t |
	t := (ImperiumNome norma: texto) asUppercase.
	^#('TOTAL' 'VALOR' 'SOMA' 'SUBTOTAL' 'ORCAMENTO' 'GERAL') anySatisfy: [:p | t beginsWith: p]! !

!ImperiumRevisoes methodsFor: 'private'!
linhaDeTotal: rB chave: chave casamento: cs aba: b
	"totalizador, grupo (número sem ponto) ou linha com rótulo de total"
	| k celulas |
	k := chave copyUpTo: $#.
	((k beginsWith: 'TXT:') and: [self total: (k copyFrom: 5 to: k size)]) ifTrue: [^true].
	(k notEmpty and: [((k endsWith: '.0') ifTrue: [k copyFrom: 1 to: k size - 2] ifFalse: [k]) allSatisfy: [:c | c isDigit]]) ifTrue: [^true].
	(k = '(início)' or: [cs colA isNil or: [cs colB isNil]]) ifFalse: [^false].
	celulas := b celulasDaLinha: rB.
	(k = '(início)' and: [celulas anySatisfy: [:c | c valor isFloat]]) ifTrue: [^true].
	^celulas anySatisfy: [:c | c valor isString and: [self comecaTotal: c valor]]! !

!ImperiumRevisoes methodsFor: 'private'!
descricoes: aba coluna: ci descricao: cd
	| d |
	d := Dictionary new.
	ci ifNotNil: [(aba blocos: ci) do: [:p | | v |
		v := cd ifNotNil: [aba valorLinha: p value first coluna: cd].
		d at: p key put: (v isString ifTrue: [v] ifFalse: [''])]].
	^d! !

!ImperiumRevisoes methodsFor: 'private'!
conteudo: linha de: aba menos: colunas
	"resumo da linha: até 12 células 'C=valor'"
	| r |
	r := (aba celulasDaLinha: linha) reject: [:c | (colunas includes: c coluna) or: [c valor isNil or: [c valor = '']]].
	r size > 12 ifTrue: [r := r copyFrom: 1 to: 12].
	^String streamContents: [:ws |
		r do: [:c | ws nextPutAll: (ImperiumEndereco letra: c coluna); nextPut: $=; nextPutAll: (ImperiumNome curto: c br em: 40)] separatedBy: [ws nextPutAll: ' | ']]! !

!ImperiumRevisoes methodsFor: 'private'!
colunasDe: umDicionario
	"chave de célula -> x, virado em linha -> colunas em ordem"
	| d |
	d := Dictionary new.
	umDicionario keysDo: [:k | (d at: (k bitShift: -15) ifAbsentPut: [Set new]) add: (k bitAnd: 32767)].
	^d! !

!ImperiumRevisoes methodsFor: 'private'!
comparaAba: nomeA
	| ab a b cs nomeB dA dB cab descA descB novos r letra itemDe renum colsA colsB lksA lksB texto codigosNovos |
	ab := self abasDe: nomeA. a := ab first. b := ab second.
	cs := self casamentoDe: nomeA.
	nomeB := nomes at: nomeA.
	dA := a colunaDaDescricao: cs colA. dB := b colunaDaDescricao: cs colB.
	cab := b cabecalhos: cs colB.
	cab isEmpty ifTrue: [cab := a cabecalhos: cs colA].
	descA := self descricoes: a coluna: cs colA descricao: dA.
	descB := self descricoes: b coluna: cs colB descricao: dB.
	codigosNovos := Dictionary new.
	cs renumerados do: [:x | codigosNovos at: x first put: x second].
	renum := (cs renumerados collect: [:x | x third -> x fourth]) asSet.
	letra := cs colB ifNotNil: [ImperiumEndereco letra: cs colB].
	r := ImperiumDiferencaDeAba new setAba: nomeB antes: nomeA coluna: letra pares: cs pares size.
	"{item. descrição} da linha"
	itemDe := [:lA :lB | | k k0 d |
		k := lB ifNotNil: [cs chaveB: lB].
		k notNil
			ifTrue: [d := descB at: k ifAbsent: ['']. k0 := k copyUpTo: $#]
			ifFalse: [
				k := lA ifNotNil: [cs chaveA: lA].
				k notNil ifTrue: [
					d := descA at: k ifAbsent: ['']. k0 := k copyUpTo: $#.
					(codigosNovos at: k0 ifAbsent: [nil]) ifNotNil: [:n | k0 := k0 , ' (agora ' , n , ')']]].
		k isNil ifTrue: [#('' '')] ifFalse: [{(k0 beginsWith: 'TXT:') ifTrue: [k0 copyFrom: 5 to: k0 size] ifFalse: [k0]. d}]].
	colsA := self colunasDe: a comentarios. colsB := self colunasDe: b comentarios.
	lksA := self colunasDe: a links. lksB := self colunasDe: b links.
	cs pares do: [:p | | lA lB it tot fA fB i j |
		lA := p key. lB := p value.
		it := nil. tot := nil.
		fA := a celulasDaLinha: lA. fB := b celulasDaLinha: lB.
		i := 1. j := 1.
		[i <= fA size or: [j <= fB size]] whileTrue: [ | x y c vA vB gA gB mudouValor mudouFormula reg dif |
			x := i <= fA size ifTrue: [fA at: i] ifFalse: [nil].
			y := j <= fB size ifTrue: [fB at: j] ifFalse: [nil].
			(x notNil and: [y notNil and: [x coluna ~= y coluna]]) ifTrue: [x coluna < y coluna ifTrue: [y := nil] ifFalse: [x := nil]].
			x ifNotNil: [c := x coluna. i := i + 1. vA := x valor. gA := x formula].
			y ifNotNil: [c := y coluna. j := j + 1. vB := y valor. gB := y formula].
			(c = cs colB and: [renum includes: p]) ifFalse: [
				mudouValor := (self valor: vA igualA: vB) not.
				mudouFormula := (gA notNil or: [gB notNil]) and: [(self formula: gA igualA: gB na: nomeA) not].
				(mudouValor or: [mudouFormula]) ifTrue: [
					it ifNil: [
						it := itemDe value: lA value: lB.
						tot := self linhaDeTotal: lB chave: ((cs chaveB: lB) ifNil: [(cs chaveA: lA) ifNil: ['']]) casamento: cs aba: b].
					dif := (mudouValor and: [(vA isNil or: [vA isFloat]) and: [vB isNil or: [vB isFloat]]]) ifTrue: [(vB ifNil: [0.0]) - (vA ifNil: [0.0])] ifFalse: [nil].
					reg := ImperiumMudanca aba: nomeB item: it first descricao: it second celulaA: (ImperiumEndereco linha: lA coluna: c) celulaB: (ImperiumEndereco linha: lB coluna: c) tipo: '' antes: vA depois: vB.
					reg coluna: (ImperiumEndereco letra: c) cabecalho: (cab at: c ifAbsent: ['']) diferenca: dif formulaA: (gA ifNil: ['']) formulaB: (gB ifNil: ['']).
					(mudouFormula or: [gA isNil and: [gB isNil]])
						ifTrue: [
							reg setTipo: (mudouFormula
								ifFalse: ['valor digitado']
								ifTrue: [gB isNil ifTrue: ['fórmula → valor digitado'] ifFalse: [gA isNil ifTrue: ['valor digitado → fórmula'] ifFalse: ['fórmula']]]).
							r edicoes add: reg]
						ifFalse: [
							(tot and: [(self contaComoNumero: vA) and: [self contaComoNumero: vB]])
								ifTrue: [reg setTipo: 'total'. r totais add: reg]
								ifFalse: [reg setTipo: 'recalculado'. r recalculados add: reg]].
					(mudouFormula and: [tot and: [vA isFloat or: [vB isFloat]]]) ifTrue: [r totais add: (reg comTipo: 'total (fórmula mudou)')]]]].
		(((colsA at: lA ifAbsent: [#()]) asSet addAll: (colsB at: lB ifAbsent: [#()]); yourself) asArray sort) do: [:c | | tA tB |
			tA := a comentarioDaChave: (ImperiumEndereco chave: lA com: c). tB := b comentarioDaChave: (ImperiumEndereco chave: lB com: c).
			(ImperiumEndereco junta: tA) = (ImperiumEndereco junta: tB) ifFalse: [
				r comentarios add: (ImperiumMudanca aba: nomeB item: (itemDe value: lA value: lB) first descricao: '' celulaA: (ImperiumEndereco linha: lA coluna: c) celulaB: (ImperiumEndereco linha: lB coluna: c)
					tipo: (tA isEmpty ifTrue: ['incluído'] ifFalse: [tB isEmpty ifTrue: ['excluído'] ifFalse: ['alterado']]) antes: tA depois: tB)]].
		(((lksA at: lA ifAbsent: [#()]) asSet addAll: (lksB at: lB ifAbsent: [#()]); yourself) asArray sort) do: [:c | | tA tB |
			tA := (a links at: (ImperiumEndereco chave: lA com: c) ifAbsent: [nil]) ifNil: ['']. tB := (b links at: (ImperiumEndereco chave: lB com: c) ifAbsent: [nil]) ifNil: [''].
			tA = tB ifFalse: [
				r links add: (ImperiumMudanca aba: nomeB item: (itemDe value: lA value: lB) first descricao: '' celulaA: (ImperiumEndereco linha: lA coluna: c) celulaB: (ImperiumEndereco linha: lB coluna: c)
					tipo: 'link' antes: tA depois: tB)]]].
	"linhas que entraram e que saíram: item novo aparece uma vez, pelo cabeçalho do bloco"
	texto := [:aba :l :c | ImperiumNome curto: (c ifNil: [''] ifNotNil: [ImperiumBr de: (aba valorLinha: l coluna: c)]) em: 80].
	novos := cs blocosSoB asSet.
	self linhas: cs soB aba: b coluna: cs colB blocosNovos: novos chave: [:l | cs chaveB: l] do: [:l :itemNovo | | it |
		it := itemDe value: nil value: l.
		r incluidos add: (ImperiumMudanca aba: nomeB item: it first descricao: (itemNovo ifTrue: [it second] ifFalse: [texto value: b value: l value: dB]) celulaA: '' celulaB: 'linha ' , l printString
			tipo: (itemNovo ifTrue: ['item incluído'] ifFalse: ['linha incluída']) antes: '' depois: (self conteudo: l de: b menos: {cs colB. dB}))].
	self linhas: cs soA aba: a coluna: cs colA blocosNovos: cs blocosSoA asSet chave: [:l | cs chaveA: l] do: [:l :itemVelho | | it |
		it := itemDe value: l value: nil.
		r excluidos add: (ImperiumMudanca aba: nomeB item: it first descricao: (itemVelho ifTrue: [it second] ifFalse: [texto value: a value: l value: dA]) celulaA: 'linha ' , l printString , ' (antes)' celulaB: ''
			tipo: (itemVelho ifTrue: ['item excluído'] ifFalse: ['linha excluída']) antes: (self conteudo: l de: a menos: {cs colA. dA}) depois: '')].
	r rotulos: cs rotulos asArray
		renumerados: (cs renumerados asArray collect: [:x | {x first. x second. ImperiumEndereco linha: x third coluna: cs colA. ImperiumEndereco linha: x fourth coluna: cs colB.
			ImperiumNome curto: (dB ifNil: [''] ifNotNil: [ImperiumBr de: (b valorLinha: x fourth coluna: dB)]) em: 70}])
		descricoes: (cs descricoes asArray collect: [:x | {x first.
			dA ifNil: [x second printString] ifNotNil: [ImperiumEndereco linha: x second coluna: dA]. dB ifNil: [x third printString] ifNotNil: [ImperiumEndereco linha: x third coluna: dB].
			dA ifNil: [''] ifNotNil: [ImperiumBr de: (a valorLinha: x second coluna: dA)]. dB ifNil: [''] ifNotNil: [ImperiumBr de: (b valorLinha: x third coluna: dB)]}]).
	^r! !

!ImperiumRevisoes methodsFor: 'private'!
contaComoNumero: v
	"vazio, zero e texto vazio contam como número"
	^v isNil or: [v isFloat or: [v == false or: [v = '']]]! !

!ImperiumRevisoes methodsFor: 'private'!
linhas: lista aba: aba coluna: c blocosNovos: novos chave: chaveDe do: umBloco
	| cabecas |
	cabecas := c ifNil: [Set new] ifNotNil: [((aba blocos: c) collect: [:p | p value first]) asSet].
	lista do: [:l | | novo |
		novo := novos includes: ((chaveDe value: l) ifNil: ['']).
		(novo and: [(cabecas includes: l) not]) ifFalse: [umBloco value: l value: novo]]! !

!ImperiumRevisoes methodsFor: 'texto'!
ficha: p
	"'gravado por X em dd/mm/aaaa hh:mm UTC'"
	| x por em |
	^[
		x := p zip xmlDe: 'docProps/core.xml'.
		por := (x primeiro: 'lastModifiedBy') ifNil: ['?'] ifNotNil: [:n | n texto].
		em := (x primeiro: 'modified') ifNil: ['?'] ifNotNil: [:n | | t |
			t := n texto.
			(t copyFrom: 9 to: 10) , '/' , (t copyFrom: 6 to: 7) , '/' , (t copyFrom: 1 to: 4) , ' ' , (t copyFrom: 12 to: 16) , ' UTC'].
		'gravado por ' , por , ' em ' , em] on: Error do: [:e | e return: '']! !

!ImperiumRevisoes methodsFor: 'texto'!
cabecalho
	"o começo do relatório: arquivos, abas e a tabela de resumo"
	| mudou r |
	mudou := self comQueMudou.
	^String streamContents: [:ws |
		ws nextPutAll: '# Diferenças '; nextPutAll: rotuloA; nextPutAll: ' → '; nextPutAll: rotuloB; nextPut: Character lf.
		{{rotuloA. antes}. {rotuloB. depois}} do: [:q |
			ws nextPutAll: '- '; nextPutAll: q first; nextPutAll: ': `'; nextPutAll: (ImperiumCaminho nome: q second caminho); nextPutAll: '` ('; nextPutAll: (self ficha: q second); nextPut: $); nextPut: Character lf].
		ws nextPutAll: '- abas comparadas: '; print: diferencas size; nextPutAll: '; com diferença: '; print: mudou size; nextPutAll: '; idênticas: '; print: diferencas size - mudou size; nextPut: Character lf.
		soA isEmpty ifFalse: [ws nextPutAll: '- abas só em '; nextPutAll: rotuloA; nextPutAll: ': '; nextPutAll: (ImperiumPlanilha lista: soA); nextPut: Character lf].
		soB isEmpty ifFalse: [ws nextPutAll: '- abas só em '; nextPutAll: rotuloB; nextPutAll: ': '; nextPutAll: (ImperiumPlanilha lista: soB); nextPut: Character lf].
		renomes isEmpty ifFalse: [
			ws nextPutAll: '- abas renomeadas: '.
			renomes do: [:p | ws nextPut: $'; nextPutAll: p key; nextPutAll: ''' → '''; nextPutAll: p value; nextPut: $'] separatedBy: [ws nextPutAll: '; '].
			ws nextPut: Character lf].
		puladas isEmpty ifFalse: [
			ws nextPutAll: '- não comparadas (XML > '; nextPutAll: (ImperiumBr de: limiteMb); nextPutAll: ' MB; use --aba): '; nextPutAll: (ImperiumPlanilha lista: puladas); nextPut: Character lf].
		ws nextPut: Character lf.
		r := self resumo.
		ws nextPutAll: (ImperiumNome tabelaMd: r colunas linhas: ((r linhas select: [:l | (l copyFrom: 4 to: l size) anySatisfy: [:n | n > 0]])
			ifEmpty: [{#('(nenhuma diferença)' '' '' '' '' '' '' '' '' '' '')}]))]! !

!ImperiumRevisoes methodsFor: 'texto'!
texto
	"relatório completo em Markdown"
	^String streamContents: [:ws |
		ws nextPutAll: self cabecalho.
		self comQueMudou do: [:d | ws nextPut: Character lf; nextPutAll: (d texto: maximo)].
		ws nextPut: Character lf; nextPut: Character lf; nextPut: $_; print: segundos rounded; nextPutAll: ' s_']! !

!ImperiumRevisoes methodsFor: 'texto'!
gravarMd: umCaminho
	ImperiumCaminho confereSaida: umCaminho entradas: {antes caminho. depois caminho}.
	(ImperiumArquivo em: umCaminho) gravar: self texto.
	^umCaminho! !

!ImperiumRevisoes methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'ImperiumRevisoes '; nextPutAll: (ImperiumCaminho nome: antes caminho); nextPutAll: ' → '; nextPutAll: (ImperiumCaminho nome: depois caminho).
	diferencas ifNotNil: [
		aStream nextPutAll: ': '; print: diferencas size; nextPutAll: ' abas comparadas, '; print: self comQueMudou size; nextPutAll: ' com diferença'.
		self comQueMudou do: [:d | aStream nextPutAll: ' | '; print: d]]! !
