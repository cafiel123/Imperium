'Imperium-Revit-Especificacao: projeto do Revit montado por uma especificação em JSON (ESPECIFICACAO_PROJETO.md) e a conferência automática da prancha. Requer Imperium-Revit-Projeto. 28/12/2026.'!

Object subclass: #ImperiumRevitEspecificacao
	instanceVariableNames: 'd p paredes aberturas ambientes vistas tabelas folhas erros respostas tempos blocoModelo blocoPrancha'
	classVariableNames: 'Chaves'
	poolDictionaries: ''
	category: 'Imperium-Revit'!

!ImperiumRevitEspecificacao commentStamp: '28/Dec/2026' prior: 0!
Edificação térrea simples descrita em JSON (campos, padrões e exemplo em ESPECIFICACAO_PROJETO.md) e montada do zero ao PDF numa chamada.
	(ImperiumRevitEspecificacao de: 'C:\x\CASA.json') monta.       arquivo ou o próprio texto JSON; recusa .rvt que já existe (refaz = por cima)
	e valida.                                                 só confere o texto, sem Revit
	e modelo: [:p | …]; prancha: [:p | …]; monta.             código por cima, no meio da montagem (p = ImperiumRevitProjeto)
	(ImperiumRevitEspecificacao de: …) atualiza.                   JSON mudado: altera, no modelo aberto, só o que mudou
	e entrega.                                                depois de acertar algo à mão: refaz a folha, confere, salva e exporta!

!ImperiumRevitEspecificacao class methodsFor: 'criacao'!
de: fonte
	"Caminho de um .json, o próprio texto JSON (começa por chave) ou um dicionário."
	| t |
	(fonte isKindOf: Dictionary) ifTrue: [^self new dado: fonte].
	t := fonte withBlanksTrimmed.
	(t beginsWith: '{') ifFalse: [t := (ImperiumArquivo em: fonte) texto].
	^self new dado: (ImperiumJson ler: t) dado! !

!ImperiumRevitEspecificacao class methodsFor: 'criacao'!
campos
	"Campos aceitos em cada parte; o que não estiver aqui é acusado por valida."
	^#(
		('raiz' 'arquivo' 'obra' 'cliente' 'autor' 'data' 'revisao' 'numero' 'endereco' 'escala' 'niveis' 'paredes' 'portas' 'janelas' 'piso' 'laje' 'calcada' 'platibanda' 'pisos' 'ambientes' 'vistas' 'textos' 'tabelas' 'folhas' 'pasta' 'csv')
		('paredes' 'nome' 'contorno' 'de' 'ate' 'esp' 'altura' 'tipo')
		('portas' 'marca' 'parede' 'em' 'medida' 'abre' 'dobradica' 'tipo')
		('janelas' 'marca' 'parede' 'em' 'medida' 'peitoril' 'tipo')
		('piso' 'esp') ('laje' 'esp' 'beiral') ('calcada' 'largura' 'esp' 'desloca') ('platibanda' 'altura' 'esp' 'tipo')
		('pisos' 'nome' 'contorno' 'furo' 'esp' 'nivel' 'desloca')
		('ambientes' 'nome' 'em' 'numero' 'area')
		('vistas' 'planta' 'corte' 'fachada' 'perspectiva' 'nome' 'escala' 'cotas' 'etiquetas' 'preenche' 'y' 'x' 'olha' 'de' 'ate' 'azimute' 'elevacao')
		('textos' 'na' 'em' 'diz' 'altura')
		('tabelas' 'tabela' 'categoria' 'campos' 'ordem' 'totais')
		('folhas' 'numero' 'nome' 'titulo' 'formato' 'vistas' 'poe' 'escala' 'pdf'))! !

!ImperiumRevitEspecificacao class methodsFor: 'criacao'!
tipos
	"Tipo dos campos de forma única, por parte: n número, t texto, tn texto ou número, p ponto [x, y], l lista de textos, l1 a mesma com pelo menos um, d {nome: [x, y]}.
	Valor de outro tipo é acusado por valida, como o campo desconhecido, e o item fica de fora da leitura. Campo que aceita mais de uma forma
	(em, abre, cotas, preenche, contorno…) é conferido por quem o lê."
	^#(
		('raiz' ('arquivo' t) ('obra' t) ('cliente' t) ('autor' t) ('data' t) ('revisao' t) ('numero' t) ('endereco' t) ('pasta' t) ('csv' t) ('escala' n))
		('paredes' ('nome' t) ('tipo' t) ('esp' n) ('altura' n))
		('portas' ('marca' t) ('parede' t) ('tipo' t))
		('janelas' ('marca' t) ('parede' t) ('tipo' t) ('peitoril' n))
		('piso' ('esp' n)) ('laje' ('esp' n) ('beiral' n)) ('calcada' ('largura' n) ('esp' n) ('desloca' n)) ('platibanda' ('tipo' t) ('altura' n) ('esp' n))
		('pisos' ('nome' t) ('nivel' t) ('esp' n) ('desloca' n))
		('ambientes' ('nome' t) ('numero' tn) ('area' n))
		('vistas' ('planta' t) ('corte' t) ('fachada' t) ('perspectiva' t) ('nome' t) ('olha' t) ('escala' n) ('x' n) ('y' n) ('azimute' n) ('elevacao' n) ('de' p) ('ate' p))
		('textos' ('na' t) ('diz' t) ('altura' n))
		('tabelas' ('tabela' t) ('categoria' t) ('campos' l1) ('ordem' l) ('totais' l))
		('folhas' ('numero' t) ('nome' t) ('titulo' t) ('formato' t) ('pdf' t) ('vistas' l) ('poe' d)))! !

!ImperiumRevitEspecificacao methodsFor: 'acesso'!
dado: umDicionario
	d := umDicionario! !

!ImperiumRevitEspecificacao methodsFor: 'acesso'!
dado
	^d! !

!ImperiumRevitEspecificacao methodsFor: 'acesso'!
projeto
	"o ImperiumRevitProjeto da montagem, para acertar o resto com as mensagens de sempre"
	^p! !

!ImperiumRevitEspecificacao methodsFor: 'acesso'!
projeto: umProjeto
	p := umProjeto! !

!ImperiumRevitEspecificacao methodsFor: 'acesso'!
modelo: umBloco
	"[:p | …] com mensagens de modelo, aplicadas junto com as paredes e antes das vistas"
	blocoModelo := umBloco! !

!ImperiumRevitEspecificacao methodsFor: 'acesso'!
prancha: umBloco
	"[:p | …] com cotas, textos e o que mais for das vistas, aplicado antes de a folha se dispor"
	blocoPrancha := umBloco! !

!ImperiumRevitEspecificacao methodsFor: 'acesso'!
paredes
	^paredes! !

!ImperiumRevitEspecificacao methodsFor: 'acesso'!
aberturas
	^aberturas! !

!ImperiumRevitEspecificacao methodsFor: 'leitura'!
raiz: campo
	^d at: campo ifAbsent: [nil]! !

!ImperiumRevitEspecificacao methodsFor: 'leitura'!
raiz: campo padrao: valor
	^(d at: campo ifAbsent: [nil]) ifNil: [valor]! !

!ImperiumRevitEspecificacao methodsFor: 'leitura'!
em: item campo: campo padrao: valor
	^(item at: campo ifAbsent: [nil]) ifNil: [valor]! !

!ImperiumRevitEspecificacao methodsFor: 'leitura'!
erro: texto
	erros add: texto! !

!ImperiumRevitEspecificacao methodsFor: 'leitura'!
lista: campo
	^(self raiz: campo) ifNil: [#()] ifNotNil: [:l | (l isString or: [(l isKindOf: Dictionary) or: [(l respondsTo: #do:) not]]) ifTrue: [self erro: campo , ': tem de ser uma lista'. #()] ifFalse: [l]]! !

!ImperiumRevitEspecificacao methodsFor: 'leitura'!
confere: item parte: parte
	"campo desconhecido é erro: quase sempre é nome digitado errado. Campo de forma única com valor de outro tipo (tabela em tipos) também é,
	e aí o item fica de fora da leitura: nada com tipo errado chega à montagem"
	| aceitos certo |
	(item isKindOf: Dictionary) ifFalse: [self erro: parte , ': item fora do formato: tem de ser um objeto {…}'. ^false].
	aceitos := (self class campos detect: [:l | l first = parte]) allButFirst.
	item keys do: [:k | (aceitos includes: k) ifFalse: [self erro: parte , ': campo desconhecido "' , k , '" (há: ' , (aceitos inject: '' into: [:a :b | a isEmpty ifTrue: [b] ifFalse: [a , ' ' , b]]) , ')']].
	certo := true.
	((self class tipos detect: [:l | l first = parte] ifNone: [#('')]) allButFirst) do: [:ct | | v |
		v := item at: ct first ifAbsent: [nil].
		(v isNil or: [self valor: v eDoTipo: ct last]) ifFalse: [certo := false. self erro: parte , ': "' , ct first , '" tem de ser ' , (self nomeDoTipo: ct last)]].
	^certo! !

!ImperiumRevitEspecificacao methodsFor: 'leitura'!
valor: x eDoTipo: tipo
	tipo == #n ifTrue: [^x isNumber].
	tipo == #t ifTrue: [^x isString].
	tipo == #tn ifTrue: [^x isString or: [x isNumber]].
	tipo == #p ifTrue: [^(self par: x) notNil].
	tipo == #d ifTrue: [^(x isKindOf: Dictionary) and: [x values allSatisfy: [:v | (self par: v) notNil]]].
	^(x isKindOf: SequenceableCollection) and: [x isString not and: [(x allSatisfy: [:e | e isString]) and: [tipo ~~ #l1 or: [x notEmpty]]]]! !

!ImperiumRevitEspecificacao methodsFor: 'leitura'!
nomeDoTipo: tipo
	tipo == #n ifTrue: [^'um número'].
	tipo == #t ifTrue: [^'um texto'].
	tipo == #tn ifTrue: [^'um texto ou um número'].
	tipo == #p ifTrue: [^'um ponto [x, y]'].
	tipo == #d ifTrue: [^'{"NOME DA VISTA": [x, y]}'].
	tipo == #l1 ifTrue: [^'uma lista de textos, com pelo menos um'].
	^'uma lista de textos'! !

!ImperiumRevitEspecificacao methodsFor: 'leitura'!
par: x
	"[a, b] vira a@b; nil se não for um par de números"
	^((x isKindOf: SequenceableCollection) and: [x isString not and: [x size = 2 and: [x allSatisfy: [:n | n isNumber]]]]) ifTrue: [x first @ x last] ifFalse: [nil]! !

!ImperiumRevitEspecificacao methodsFor: 'leitura'!
contorno: x para: quem
	"[comprimento, largura] = retângulo com o canto em 0,0; ou lista de pontos [x, y]"
	| q ps |
	q := self par: x.
	q ifNotNil: [^{0@0. q x@0. q x@q y. 0@q y}].
	ps := (x isNil or: [x isString or: [(x respondsTo: #collect:) not]]) ifTrue: [#()] ifFalse: [(x collect: [:e | self par: e]) asArray].
	(ps size < 3 or: [ps includes: nil]) ifTrue: [self erro: quem , ': contorno tem de ser [comprimento, largura] ou três pontos [x, y] ou mais'. ^nil].
	^ps! !

!ImperiumRevitEspecificacao methodsFor: 'leitura'!
contornoBase
	"o primeiro contorno de paredes: piso, laje, calçada e platibanda seguem esse"
	| i |
	i := (self lista: 'paredes') detect: [:w | (w isKindOf: Dictionary) and: [(w at: 'contorno' ifAbsent: [nil]) notNil]] ifNone: [^nil].
	^self contorno: (i at: 'contorno') para: 'paredes'! !

!ImperiumRevitEspecificacao methodsFor: 'leitura'!
parte: campo padrao: umPar
	"piso, laje…: ausente = o padrão; false = não tem; true = tem, com os valores padrão. Answer o dicionário ou nil"
	| x |
	x := d at: campo ifAbsent: [umPar].
	x == false ifTrue: [^nil]. x ifNil: [^nil].
	x == true ifTrue: [^Dictionary new].
	(self confere: x parte: campo) ifFalse: [^nil].
	^x! !

!ImperiumRevitEspecificacao methodsFor: 'leitura'!
niveis
	| ns |
	ns := self lista: 'niveis'.
	ns isEmpty ifTrue: [^{'Térreo' -> 0. 'Cobertura' -> 2.8}].
	(ns size < 2 or: [ns anySatisfy: [:n | n isString or: [(n respondsTo: #first) not or: [n size ~= 2 or: [n first isString not or: [n last isNumber not]]]]]]) ifTrue: [self erro: 'niveis: lista de [nome, cota], a base primeiro e o topo em segundo'. ^{'Térreo' -> 0. 'Cobertura' -> 2.8}].
	^(ns collect: [:n | n first -> n last]) asArray! !

!ImperiumRevitEspecificacao methodsFor: 'leitura'!
obra
	^self raiz: 'obra' padrao: 'PROJETO'! !

!ImperiumRevitEspecificacao methodsFor: 'leitura'!
revisao
	^self raiz: 'revisao' padrao: 'R00'! !

!ImperiumRevitEspecificacao methodsFor: 'leitura'!
arquivo
	^self raiz: 'arquivo' padrao: ''! !

!ImperiumRevitEspecificacao methodsFor: 'leitura'!
pasta
	| a n |
	a := self arquivo. n := (a findTokens: '\/') last size.
	^self raiz: 'pasta' padrao: (a copyFrom: 1 to: a size - n - 1)! !

!ImperiumRevitEspecificacao methodsFor: 'geometria'!
leParedes
	"paredes = {chave. a. b. esp. normal de fora (nil nas internas). altura. tipo}, a e b no eixo"
	| soltas |
	paredes := OrderedCollection new. soltas := OrderedCollection new.
	(self lista: 'paredes') withIndexDo: [:w :n | | nome esp c a b |
		(self confere: w parte: 'paredes') ifTrue: [
			c := w at: 'contorno' ifAbsent: [nil].
			nome := self em: w campo: 'nome' padrao: (c ifNil: ['int' , n printString] ifNotNil: ['ext']).
			esp := self em: w campo: 'esp' padrao: (c ifNil: [0.1] ifNotNil: [0.15]).
			c
				ifNotNil: [ | pts eixo g |
					pts := self contorno: c para: 'parede ' , nome.
					pts ifNotNil: [
						eixo := ImperiumRevitProjeto desloca: pts por: esp / 2. g := ImperiumRevitProjeto horario: pts.
						1 to: pts size do: [:i | | u v nor |
							u := eixo at: i. v := eixo at: i \\ pts size + 1. nor := ImperiumRevitProjeto normal: u ate: v.
							g ifFalse: [nor := nor negated].
							paredes add: {nome , '/' , i printString. g ifTrue: [u] ifFalse: [v]. g ifTrue: [v] ifFalse: [u]. esp. nor. w at: 'altura' ifAbsent: [nil]. w at: 'tipo' ifAbsent: [nil]}]]]
				ifNil: [
					a := self par: (w at: 'de' ifAbsent: [nil]). b := self par: (w at: 'ate' ifAbsent: [nil]).
					(a isNil or: [b isNil or: [a = b]])
						ifTrue: [self erro: 'parede ' , nome , ': diga contorno, ou de e ate com dois pontos diferentes']
						ifFalse: [soltas add: {nome. a. b. esp. nil. w at: 'altura' ifAbsent: [nil]. w at: 'tipo' ifAbsent: [nil]}]]]].
	soltas do: [:w | | a b |
		a := self eixo: (w at: 2) desde: (w at: 3) entre: paredes , (soltas copyWithout: w).
		b := self eixo: (w at: 3) desde: (w at: 2) entre: paredes , (soltas copyWithout: w).
		w at: 2 put: a. w at: 3 put: b].
	paredes addAll: soltas.
	paredes isEmpty ifTrue: [self erro: 'paredes: diga pelo menos o contorno externo'].
	(paredes collect: [:w | w first]) asBag asSet size < paredes size ifTrue: [self erro: 'paredes: nome repetido']! !

!ImperiumRevitEspecificacao methodsFor: 'geometria'!
eixo: e desde: f entre: outras
	"A ponta e de uma parede que vem de f: se cai dentro (ou na face) de outra parede, vai ao eixo dela"
	| melhor dm |
	melhor := e. dm := nil.
	outras do: [:w | | q k |
		q := self cruza: f com: e e: (w at: 2) com: (w at: 3).
		q ifNotNil: [
			k := q dist: e.
			(k <= ((w at: 4) + 0.001) and: [(self distancia: q aoSegmento: w) <= ((w at: 4) + 0.001) and: [dm isNil or: [k < dm]]]) ifTrue: [dm := k. melhor := q]]].
	^melhor! !

!ImperiumRevitEspecificacao methodsFor: 'geometria'!
cruza: a com: b e: c com: e
	"ponto comum das duas retas; nil se paralelas"
	| r s k t |
	r := b - a. s := e - c. k := (r x * s y) - (r y * s x).
	k abs < 1.0e-6 ifTrue: [^nil].
	t := ((c x - a x) * s y - ((c y - a y) * s x)) / k.
	^a + (r * t)! !

!ImperiumRevitEspecificacao methodsFor: 'geometria'!
distancia: q aoSegmento: w
	^q dist: (self pe: q em: w)! !

!ImperiumRevitEspecificacao methodsFor: 'geometria'!
pe: q em: w
	"ponto do eixo da parede w mais próximo de q"
	| a u c t |
	a := w at: 2. u := (w at: 3) - a. c := a dist: (w at: 3).
	t := ((q - a) dotProduct: u) / (c * c).
	^a + (u * ((t max: 0) min: 1))! !

!ImperiumRevitEspecificacao methodsFor: 'geometria'!
parede: nome em: q para: quem largura: l
	"A parede pela chave, por lado (ext/sul) ou, sem nome, a que passa pelo ponto q"
	| w k lado cand |
	nome ifNil: [
		q ifNil: [self erro: quem , ': diga a parede, ou em com um ponto [x, y]'. ^nil].
		cand := (paredes asArray collect: [:x | (self distancia: q aoSegmento: x) -> x]) sort: [:x :y | x key < y key].
		cand isEmpty ifTrue: [^nil].
		w := (cand select: [:x | x key <= (cand first key + 0.03)]) detect: [:x | self cabe: l em: x value no: q] ifNone: [cand first].
		w key > 0.3 ifTrue: [self erro: quem , ': o ponto ' , (self mostra: q) , ' não está em parede nenhuma (a mais próxima, ' , w value first , ', fica a ' , (ImperiumCs num: w key casas: 2) , ' m)'. ^nil].
		^w value].
	w := paredes detect: [:x | x first = nome] ifNone: [nil]. w ifNotNil: [^w].
	k := nome findString: '/'.
	lado := k = 0 ifTrue: [nil] ifFalse: [self rumo: (nome copyFrom: k + 1 to: nome size)].
	lado ifNotNil: [
		cand := paredes select: [:x | (x first beginsWith: (nome copyFrom: 1 to: k)) and: [(x at: 5) notNil and: [((x at: 5) dotProduct: lado) > 0.99]]].
		cand isEmpty ifFalse: [^cand asArray detectMax: [:x | (x at: 2) dotProduct: lado]]].
	self erro: quem , ': parede desconhecida "' , nome asString , '" (há: ' , (paredes inject: '' into: [:a :b | a isEmpty ifTrue: [b first] ifFalse: [a , ' ' , b first]]) , ')'.
	^nil! !

!ImperiumRevitEspecificacao methodsFor: 'geometria'!
cabe: l em: w no: q
	"o vão de largura l centrado em q cabe no comprimento da parede"
	| c |
	c := self pe: q em: w.
	^(c dist: (w at: 2)) >= (l / 2) and: [(c dist: (w at: 3)) >= (l / 2)]! !

!ImperiumRevitEspecificacao methodsFor: 'geometria'!
rumo: nome
	^(Dictionary new at: 'norte' put: 0@1; at: 'sul' put: 0@ -1; at: 'leste' put: 1@0; at: 'oeste' put: -1@0; yourself) at: nome asString ifAbsent: [nil]! !

!ImperiumRevitEspecificacao methodsFor: 'geometria'!
mostra: q
	^(ImperiumCs num: q x casas: 2) , ';' , (ImperiumCs num: q y casas: 2)! !

!ImperiumRevitEspecificacao methodsFor: 'geometria'!
limites
	"canto inferior esquerdo e superior direito do contorno"
	| c |
	c := self contornoBase ifNil: [^{0@0. 1@1}].
	^{(c inject: c first into: [:a :b | a min: b]). (c inject: c first into: [:a :b | a max: b])}! !

!ImperiumRevitEspecificacao methodsFor: 'leitura'!
leAmbientes
	"{nome. ponto. numero. area pedida. chave}"
	| vistos |
	ambientes := OrderedCollection new. vistos := Bag new.
	(self lista: 'ambientes') withIndexDo: [:a :i | | nome q num area dito |
		dito := false.	"campo com tipo errado, já acusado: a forma do item está certa"
		num := (i < 10 ifTrue: ['0'] ifFalse: ['']) , i printString.
		((a isKindOf: SequenceableCollection) and: [a isString not and: [a size = 3]])
			ifTrue: [nome := a first. q := self par: a allButFirst]
			ifFalse: [(self confere: a parte: 'ambientes') ifTrue: [nome := a at: 'nome' ifAbsent: [nil]. q := self par: (a at: 'em' ifAbsent: [nil]). num := self em: a campo: 'numero' padrao: num. area := a at: 'area' ifAbsent: [nil]] ifFalse: [dito := a isKindOf: Dictionary]].
		dito ifFalse: [(nome isNil or: [nome isString not or: [q isNil]])
			ifTrue: [self erro: 'ambientes: item ' , i printString , ' tem de ser [nome, x, y] ou {nome, em}']
			ifFalse: [vistos add: nome. ambientes add: {nome. q. num asString. area. (vistos occurrencesOf: nome) = 1 ifTrue: [nome] ifFalse: [nome , '#' , (vistos occurrencesOf: nome) printString]}]]]! !

!ImperiumRevitEspecificacao methodsFor: 'leitura'!
leAberturas
	"{categoria. chave. marca. parede. ponto. medida. peitoril. abre. dobradica. tipo}"
	| vistos medidas |
	aberturas := OrderedCollection new. vistos := Bag new. medidas := Dictionary new.
	#('portas' 'janelas') do: [:parte | (self lista: parte) do: [:a |
		(self confere: a parte: parte) ifTrue: [ | marca m pts quem |
			marca := (self em: a campo: 'marca' padrao: '?') asString. quem := (parte allButLast: 1) , ' ' , marca.
			marca = '?' ifTrue: [self erro: parte , ': falta a marca'].
			m := self par: (a at: 'medida' ifAbsent: [nil]).
			m ifNil: [self erro: quem , ': falta a medida [largura, altura]'] ifNotNil: [
				(medidas at: parte , marca ifAbsentPut: [m]) = m ifFalse: [self erro: quem , ': a mesma marca com duas medidas'].
				pts := a at: 'em' ifAbsent: [nil].
				pts := (pts isNumber or: [(self par: pts) notNil]) ifTrue: [{pts}] ifFalse: [((pts isKindOf: SequenceableCollection) and: [pts isString not and: [pts notEmpty]]) ifTrue: [pts] ifFalse: [self erro: quem , ': falta em'. #()]].
				pts do: [:e | | q w k h |
					q := self par: e.
					w := self parede: (a at: 'parede' ifAbsent: [nil]) em: q para: quem largura: m x.
					w ifNotNil: [
						q ifNil: [e isNumber ifTrue: [q := ((w at: 2) x - (w at: 3) x) abs > ((w at: 2) y - (w at: 3) y) abs ifTrue: [e @ (w at: 2) y] ifFalse: [(w at: 2) x @ e]] ifFalse: [self erro: quem , ': em tem de ser [x, y], um número ou uma lista de pontos'. q := w at: 2]].
						(self distancia: q aoSegmento: w) > 0.3 ifTrue: [self erro: quem , ': o ponto ' , (self mostra: q) , ' não está na parede ' , w first]
							ifFalse: [(self cabe: m x em: w no: q) ifFalse: [self erro: quem , ': o vão não cabe na parede ' , w first , ' em ' , (self mostra: q)]].
						vistos add: parte , marca. k := vistos occurrencesOf: parte , marca.
						h := parte = 'janelas' ifTrue: [self em: a campo: 'peitoril' padrao: 1.1] ifFalse: [0].
						aberturas add: {parte. k = 1 ifTrue: [marca] ifFalse: [marca , '-' , k printString]. marca. w. self pe: q em: w. m. h.
							parte = 'portas' ifTrue: [self lado: (a at: 'abre' ifAbsent: [nil]) fora: w no: (self pe: q em: w) para: quem].
							parte = 'portas' ifTrue: [self dobradica: (a at: 'dobradica' ifAbsent: [nil]) de: w no: (self pe: q em: w) largura: m x para: quem].
							a at: 'tipo' ifAbsent: [nil]}]]]]]].
	aberturas withIndexDo: [:a :i | aberturas from: i + 1 to: aberturas size do: [:b |
		((a at: 4) == (b at: 4) and: [((a at: 5) dist: (b at: 5)) < ((a at: 6) x + (b at: 6) x / 2)]) ifTrue: [self erro: (a at: 2) , ' e ' , (b at: 2) , ' se sobrepõem na parede ' , (a at: 4) first]]]! !

!ImperiumRevitEspecificacao methodsFor: 'leitura'!
lado: x fora: w no: q para: quem
	"o ponto de abre, conferido: tem de ficar de um dos lados da parede, e não ao longo dela"
	| r |
	r := self lado: x de: w no: q para: quem.
	r ifNil: [^nil].
	((r - q dotProduct: (ImperiumRevitProjeto normal: (w at: 2) ate: (w at: 3))) abs < 0.05) ifTrue: [self erro: quem , ': abre "' , (x isString ifTrue: [x printString] ifFalse: [self mostra: (self par: x)]) , '" fica ao longo da parede ' , w first , '; diga um dos lados dela'. ^nil].
	^r! !

!ImperiumRevitEspecificacao methodsFor: 'leitura'!
lado: x de: w no: q para: quem
	"Para onde a folha gira: ponto, rumo, nome de ambiente, dentro ou fora. Sem nada, na parede do contorno é para dentro; na interna, como o Revit puser."
	| r a |
	x ifNil: [^(w at: 5) ifNil: [nil] ifNotNil: [:n | q - n]].
	r := self par: x. r ifNotNil: [^r].
	r := self rumo: x. r ifNotNil: [^q + r].
	(#('dentro' 'fora') includes: x) ifTrue: [
		(w at: 5) ifNil: [self erro: quem , ': dentro e fora só valem na parede do contorno'. ^nil].
		^x = 'dentro' ifTrue: [q - (w at: 5)] ifFalse: [q + (w at: 5)]].
	a := ambientes detect: [:z | z first = x] ifNone: [nil].
	a ifNotNil: [^a second].
	self erro: quem , ': abre tem de ser ponto, norte, sul, leste, oeste, dentro, fora ou o nome de um ambiente' , (x isString ifTrue: [', e não "' , x , '"'] ifFalse: ['']).
	^nil! !

!ImperiumRevitEspecificacao methodsFor: 'leitura'!
dobradica: x de: w no: q largura: l para: quem
	"Ponto do lado da dobradiça. Sem nada: do lado da parede mais próxima, se ela fica a menos de 1 m do vão, para a folha encostar nela."
	| r u ts t |
	x ifNotNil: [
		r := self par: x. r ifNotNil: [^r].
		r := self rumo: x. r ifNotNil: [^q + r].
		self erro: quem , ': dobradica tem de ser ponto, norte, sul, leste ou oeste'. ^nil].
	u := (w at: 3) - (w at: 2). u := u / ((w at: 2) dist: (w at: 3)).
	ts := OrderedCollection with: ((w at: 2) - q dotProduct: u) with: ((w at: 3) - q dotProduct: u).
	paredes do: [:o | o == w ifFalse: [{o at: 2. o at: 3} do: [:e | (self distancia: e aoSegmento: w) < 0.02 ifTrue: [ts add: (e - q dotProduct: u)]]]].
	t := ts detectMin: [:z | z abs].
	^t abs - (l / 2) < 1 ifTrue: [q + (u * t sign)] ifFalse: [nil]! !

!ImperiumRevitEspecificacao methodsFor: 'leitura'!
leVistas
	"{tipo. nome. escala. item}"
	| lista esc |
	esc := self raiz: 'escala' padrao: 50.
	lista := self lista: 'vistas'.
	lista isEmpty ifTrue: [lista := {'planta' -> 'PLANTA BAIXA'. 'corte' -> 'CORTE AA'. 'fachada' -> 'sul'. 'perspectiva' -> 'PERSPECTIVA'} collect: [:a | Dictionary new at: a key put: a value; yourself]].
	vistas := OrderedCollection new.
	lista do: [:v | (self confere: v parte: 'vistas') ifTrue: [ | t n |
		t := #('planta' 'corte' 'fachada' 'perspectiva') select: [:k | v keys includes: k].
		t size = 1 ifFalse: [self erro: 'vistas: cada item tem um só entre planta, corte, fachada e perspectiva'] ifTrue: [
			t := t first. n := v at: t.
			t = 'fachada' ifTrue: [
				(self rumo: n) ifNil: [self erro: 'fachada: o lado é sul, norte, leste ou oeste, e não "' , n asString , '"'].
				n := self em: v campo: 'nome' padrao: 'FACHADA ' , n asString asUppercase].
			(vistas anySatisfy: [:x | x second = n]) ifTrue: [self erro: 'vista repetida: ' , n asString].
			(v at: 'cotas' ifAbsent: [nil]) ifNotNil: [:c | (c == true or: [c == false]) ifFalse: [
				(t = 'planta' and: [((c isKindOf: SequenceableCollection) and: [c isString not and: [c allSatisfy: [:x | x isString and: [(self rumo: x) notNil]]]]) not]) ifTrue: [self erro: 'vista ' , n , ': cotas tem de ser true, false ou os lados de fora, como ["sul", "oeste"]'].
				(t = 'corte' and: [(self par: c) isNil]) ifTrue: [self erro: 'vista ' , n , ': cotas tem de ser true, false ou o ponto [x, y]']]].
			vistas add: {t. n. self em: v campo: 'escala' padrao: esc. v}]]].
	(self lista: 'textos') do: [:t | (self confere: t parte: 'textos') ifTrue: [
		((vistas anySatisfy: [:x | x second = (t at: 'na' ifAbsent: [nil])]) and: [(self par: (t at: 'em' ifAbsent: [nil])) notNil and: [(t at: 'diz' ifAbsent: [nil]) isString]]) ifFalse: [self erro: 'textos: cada item tem na (nome de uma vista), em [x, y] e diz']]]! !

!ImperiumRevitEspecificacao methodsFor: 'leitura'!
leTabelas
	"{nome. bloco que enfileira}"
	| lista tem |
	tabelas := OrderedCollection new.
	tem := {'ambientes' -> ambientes. 'portas' -> (aberturas select: [:a | a first = 'portas']). 'janelas' -> (aberturas select: [:a | a first = 'janelas'])}.
	lista := (d includesKey: 'tabelas') ifTrue: [self lista: 'tabelas'] ifFalse: [(tem select: [:a | a value notEmpty]) collect: [:a | a key]].
	lista do: [:t |
		t isString
			ifTrue: [
				t caseOf: {
					['ambientes'] -> [tabelas add: 'AMBIENTES' -> [:q | q tabelaAmbientes: 'AMBIENTES']].
					['portas'] -> [tabelas add: 'PORTAS' -> [:q | q tabelaPortasPorTipo: 'PORTAS']].
					['janelas'] -> [tabelas add: 'JANELAS' -> [:q | q tabelaJanelasPorTipo: 'JANELAS']].
					['paredes'] -> [tabelas add: 'PAREDES' -> [:q | q tabela: 'PAREDES' categoria: 'Walls' campos: #('Tipo|Type' 'Comprimento|Length' 'Área|Area') ordem: #('Tipo|Type') totais: #('Comprimento|Length' 'Área|Area')]].
					['pisos'] -> [tabelas add: 'PISOS E LAJES' -> [:q | q tabela: 'PISOS E LAJES' categoria: 'Floors' campos: #('Tipo|Type' 'Área|Area') ordem: #('Tipo|Type') totais: #('Área|Area')]]}
				otherwise: [self erro: 'tabelas: "' , t , '" não existe pronta (há: ambientes portas janelas paredes pisos)']]
			ifFalse: [(self confere: t parte: 'tabelas') ifTrue: [
				((t includesKey: 'tabela') and: [(t includesKey: 'categoria') and: [t includesKey: 'campos']])
					ifFalse: [self erro: 'tabelas: diga tabela (nome), categoria (Walls, Floors…) e campos']
					ifTrue: [tabelas add: (t at: 'tabela') -> [:q | q tabela: (t at: 'tabela') categoria: (t at: 'categoria') campos: (t at: 'campos') ordem: (t at: 'ordem' ifAbsent: [nil]) totais: (t at: 'totais' ifAbsent: [nil])]]]]]! !

!ImperiumRevitEspecificacao methodsFor: 'leitura'!
leFolhas
	"{numero. nome. titulo. formato. vistas. poe. escala. pdf}"
	| lista nomes |
	nomes := (vistas collect: [:v | v second]) , (tabelas collect: [:t | t key]).
	lista := self lista: 'folhas'.
	lista isEmpty ifTrue: [lista := {Dictionary new}].
	folhas := OrderedCollection new.
	lista withIndexDo: [:f :i | (self confere: f parte: 'folhas') ifTrue: [ | num vs esc es fmt |
		num := (self em: f campo: 'numero' padrao: 'ARQ-' , (i < 10 ifTrue: ['0'] ifFalse: ['']) , i printString) asString.
		vs := (self em: f campo: 'vistas' padrao: nomes) collect: [:n | | u | u := n asUppercase. u = 'PISOS' ifTrue: ['PISOS E LAJES'] ifFalse: [(nomes includes: n) ifTrue: [n] ifFalse: [u]]].
		vs do: [:n | (nomes includes: n) ifFalse: [self erro: 'folha ' , num , ': vista ou tabela desconhecida "' , n , '"']].
		fmt := f at: 'formato' ifAbsent: [nil].
		(fmt isNil or: [#('A0' 'A1' 'A2' 'A3' 'A4') includes: fmt]) ifFalse: [self erro: 'folha ' , num , ': formato de A0 a A4'].
		es := ((vistas select: [:v | (vs includes: v second) and: [v first ~= 'perspectiva']]) collect: [:v | v third]) asSet.
		esc := self em: f campo: 'escala' padrao: (es size = 1 ifTrue: ['1:' , es anyOne printString] ifFalse: ['INDICADA']).
		folhas add: {num. self em: f campo: 'nome' padrao: self obra. self em: f campo: 'titulo' padrao: (self tituloDe: vs). fmt. vs asArray. self em: f campo: 'poe' padrao: Dictionary new. esc.
			self em: f campo: 'pdf' padrao: (self obra copyReplaceAll: ' ' with: '_') , '_' , num , '_' , self revisao , '.pdf'}]].
	(folhas collect: [:f | f first]) asSet size < folhas size ifTrue: [self erro: 'folhas: número repetido'].
	vistas do: [:v | (folhas inject: 0 into: [:a :f | a + (f fifth occurrencesOf: v second)]) > 1 ifTrue: [self erro: 'a vista ' , v second , ' está em mais de uma folha']]! !

!ImperiumRevitEspecificacao methodsFor: 'leitura'!
tituloDe: nomes
	"PLANTA, CORTE E FACHADA: o que há na folha"
	| ps |
	ps := OrderedCollection new.
	#('planta' 'corte' 'fachada' 'perspectiva') with: #('PLANTA' 'CORTE' 'FACHADA' 'PERSPECTIVA') do: [:t :r | | n |
		n := vistas count: [:v | v first = t and: [nomes includes: v second]].
		n > 0 ifTrue: [ps add: (n = 1 ifTrue: [r] ifFalse: [r , 'S'])]].
	(ps isEmpty or: [(tabelas anySatisfy: [:t | nomes includes: t key]) and: [ps size < 4]]) ifTrue: [ps add: 'QUADROS'].
	^String streamContents: [:s | ps withIndexDo: [:x :i | i > 1 ifTrue: [s nextPutAll: (i = ps size ifTrue: [' E '] ifFalse: [', '])]. s nextPutAll: x]]! !

!ImperiumRevitEspecificacao methodsFor: 'leitura'!
le
	"Lê a especificação inteira e junta os erros, sem o Revit"
	erros := OrderedCollection new.
	self confere: d parte: 'raiz'.
	self niveis. self leParedes. self leAmbientes. self leAberturas. self leVistas. self leTabelas. self leFolhas.
	(self lista: 'pisos') do: [:f | (self confere: f parte: 'pisos') ifTrue: [(f includesKey: 'nome') ifFalse: [self erro: 'pisos: falta o nome']. self contorno: (f at: 'contorno' ifAbsent: [nil]) para: 'pisos'.
		(f at: 'furo' ifAbsent: [nil]) ifNotNil: [:furo | self contorno: furo para: 'pisos (furo)']]].
	self parte: 'piso' padrao: true; parte: 'laje' padrao: true; parte: 'calcada' padrao: false; parte: 'platibanda' padrao: false.
	^erros! !

!ImperiumRevitEspecificacao methodsFor: 'leitura'!
valida
	"Lista dos erros da especificação; vazia = pode montar. Não usa o Revit."
	| r |
	r := [self le] on: Error do: [:e | erros ifNil: [erros := OrderedCollection new]. erros isEmpty ifTrue: [self erro: 'formato: ' , e description]. e return: erros].
	(self arquivo isString and: [self arquivo asLowercase endsWith: '.rvt']) ifFalse: [self erro: 'arquivo: diga o caminho do .rvt'].
	^r asArray! !

!ImperiumRevitEspecificacao methodsFor: 'leitura'!
exigeValida
	| e |
	e := self valida.
	e isEmpty ifFalse: [ImperiumRevitErro signal: 'especificação com ' , e size printString , ' erro(s): ' , (e inject: '' into: [:a :b | a isEmpty ifTrue: [b] ifFalse: [a , ' | ' , b]])]! !

!ImperiumRevitEspecificacao methodsFor: 'montagem'!
fase: nome faz: bloco
	| t r |
	t := Time millisecondClockValue.
	r := [bloco value] on: ImperiumRevitErro do: [:e | ImperiumRevitErro signal: 'montagem parou em ' , nome , ': ' , e messageText].
	tempos add: nome -> (Time millisecondClockValue - t).
	(r isKindOf: ImperiumRevitResposta) ifTrue: [respostas add: r].
	^r! !

!ImperiumRevitEspecificacao methodsFor: 'montagem'!
enfileiraModelo
	| ns c x base topo todas |
	ns := self niveis. base := ns first key. topo := ns second key. c := self contornoBase.
	p dados: (#('obra' 'cliente' 'autor' 'data' 'numero' 'endereco') inject: #() into: [:a :k | (self raiz: k) ifNil: [a] ifNotNil: [:v | a , {k. v asString}]]).
	ns do: [:n | p nivel: n key cota: n value]. p apagaNiveisSobrando.
	paredes do: [:w | p parede: w first de: (w at: 2) ate: (w at: 3) esp: (w at: 4) altura: (w at: 6) tipo: (w at: 7)].
	aberturas do: [:a |
		a first = 'portas'
			ifTrue: [p porta: a second marcaDeTipo: a third em: a fourth first ponto: a fifth medida: a sixth abre: (a at: 8) dobradica: (a at: 9) tipo: (a at: 10)]
			ifFalse: [p janela: a second marcaDeTipo: a third em: a fourth first ponto: a fifth medida: a sixth peitoril: (a at: 7) tipo: (a at: 10)]].
	c ifNotNil: [
		(self parte: 'piso' padrao: true) ifNotNil: [:q | p piso: 'piso' contorno: c esp: (self em: q campo: 'esp' padrao: 0.1)].
		(self parte: 'laje' padrao: true) ifNotNil: [:q |
			p laje: 'laje' contorno: c esp: (self em: q campo: 'esp' padrao: 0.1) beiral: (self em: q campo: 'beiral' padrao: 0).
			todas := ((paredes select: [:w | (w at: 6) isNil]) collect: [:w | w first]) asArray.
			p linha: 'une laje' codigo: 'foreach (var _w in ' , (ImperiumCs textos: todas) , ') UneParedes("laje", _w)'].
		(self parte: 'calcada' padrao: false) ifNotNil: [:q | p calcada: 'calcada' contorno: c largura: (self em: q campo: 'largura' padrao: 0.6) esp: (self em: q campo: 'esp' padrao: 0.08) desloca: (self em: q campo: 'desloca' padrao: -0.05)].
		(self parte: 'platibanda' padrao: false) ifNotNil: [:q | self platibanda: q contorno: c base: base topo: topo]].
	(self lista: 'pisos') do: [:f | | furo n |
		n := self em: f campo: 'nivel' padrao: base. furo := f at: 'furo' ifAbsent: [nil].
		x := self contorno: (f at: 'contorno') para: 'pisos'.
		furo
			ifNil: [p piso: (f at: 'nome') contorno: x esp: (self em: f campo: 'esp' padrao: 0.1) nivel: n desloca: (self em: f campo: 'desloca' padrao: 0) estrutural: false]
			ifNotNil: [p piso: (f at: 'nome') contorno: x furo: (self contorno: furo para: 'pisos') esp: (self em: f campo: 'esp' padrao: 0.1) nivel: n desloca: (self em: f campo: 'desloca' padrao: 0)]].
	ambientes do: [:a | p linha: 'ambiente ' , a fifth codigo: 'UpAmbiente(' , (ImperiumCs texto: 'ambiente/' , a fifth) , ', ' , (ImperiumCs cmPonto: a second) , ', ' , (ImperiumCs texto: a first) , ', Lv(' , (ImperiumCs texto: base) , '), ' , (ImperiumCs texto: a third) , ')']! !

!ImperiumRevitEspecificacao methodsFor: 'montagem'!
platibanda: q contorno: c base: base topo: topo
	"paredes baixas em cima da laje, na beira dela"
	| laje fora esp eixo g n |
	laje := self parte: 'laje' padrao: true.
	fora := ImperiumRevitProjeto desloca: c por: (laje ifNil: [0] ifNotNil: [self em: laje campo: 'beiral' padrao: 0]) negated.
	esp := self em: q campo: 'esp' padrao: 0.15. eixo := ImperiumRevitProjeto desloca: fora por: esp / 2. g := ImperiumRevitProjeto horario: c. n := c size.
	p pavimento: topo ate: nil.
	1 to: n do: [:i | | a b |
		a := eixo at: i. b := eixo at: i \\ n + 1.
		p parede: 'platibanda/' , i printString de: (g ifTrue: [a] ifFalse: [b]) ate: (g ifTrue: [b] ifFalse: [a]) esp: esp altura: (self em: q campo: 'altura' padrao: 0.6) tipo: (q at: 'tipo' ifAbsent: [nil])].
	p pavimento: base ate: topo! !

!ImperiumRevitEspecificacao methodsFor: 'montagem'!
enfileiraVistas
	vistas do: [:v | self enfileiraVista: v].
	vistas do: [:v | self anota: v].
	(self lista: 'textos') withIndexDo: [:t :i | p texto: 't' , i printString na: (t at: 'na') em: (self par: (t at: 'em')) diz: (t at: 'diz') altura: (self em: t campo: 'altura' padrao: 2.5)]! !

!ImperiumRevitEspecificacao methodsFor: 'montagem'!
enfileiraVista: v
	| t nome esc item hachura ab |
	t := v first. nome := v second. esc := v third. item := v fourth.
	t = 'planta' ifTrue: [p planta: nome escala: esc].
	t = 'corte' ifTrue: [ab := self linhaDoCorte: item. p corte: nome de: ab first ate: ab last escala: esc].
	t = 'fachada' ifTrue: [p fachada: (item at: 'fachada') asSymbol nome: nome escala: esc].
	t = 'perspectiva' ifTrue: [p perspectiva: nome escala: esc azimute: (self em: item campo: 'azimute' padrao: 300) elevacao: (self em: item campo: 'elevacao' padrao: 30)].
	hachura := self em: item campo: 'preenche' padrao: true.
	((t = 'planta' or: [t = 'corte']) and: [hachura ~= false]) ifTrue: [hachura isString ifTrue: [p preencheCorte: nome cinza: 120 padrao: hachura] ifFalse: [p preencheCorte: nome]]! !

!ImperiumRevitEspecificacao methodsFor: 'montagem'!
linhaDoCorte: item
	"y = corte ao longo de x; x = corte ao longo de y; de e ate = linha livre. olha = para que lado"
	| a b lim olha t k |
	a := self par: (item at: 'de' ifAbsent: [nil]). b := self par: (item at: 'ate' ifAbsent: [nil]).
	(a notNil and: [b notNil]) ifTrue: [^{a. b}].
	lim := self limites. olha := item at: 'olha' ifAbsent: [nil].
	(item at: 'x' ifAbsent: [nil]) ifNotNil: [:x | a := x @ lim first y. b := x @ lim last y. ^olha = 'leste' ifTrue: [{b. a}] ifFalse: [{a. b}]].
	(item at: 'y' ifAbsent: [nil]) ifNotNil: [:y | a := lim first x @ y. b := lim last x @ y. ^olha = 'sul' ifTrue: [{b. a}] ifFalse: [{a. b}]].
	"sem linha: ao longo do lado maior, onde não cruza etiqueta nem número de cota"
	t := lim last - lim first.
	t x >= t y ifTrue: [k := self folgaPara: #y de: lim first y ate: lim last y. ^{lim first x @ k. lim last x @ k}].
	k := self folgaPara: #x de: lim first x ate: lim last x.
	^{k @ lim first y. k @ lim last y}! !

!ImperiumRevitEspecificacao methodsFor: 'montagem'!
folgaPara: eixo de: a ate: b
	"Posição do corte entre 52 e 85 % da profundidade, a mais longe dos números das cotas (meio dos vãos, dos trechos entre eles e do total) e das etiquetas de ambiente"
	| obst melhor nota |
	obst := OrderedCollection with: a + b / 2.
	paredes do: [:w | | bordas |
		(((w at: 2) perform: eixo) - ((w at: 3) perform: eixo)) abs > 0.01 ifTrue: [
			bordas := OrderedCollection with: a with: b.
			aberturas do: [:o | o fourth == w ifTrue: [ | c l | c := o fifth perform: eixo. l := o sixth x / 2. bordas add: c - l; add: c + l]].
			bordas size > 2 ifTrue: [bordas := bordas asArray sort. 1 to: bordas size - 1 do: [:i | obst add: (bordas at: i) + (bordas at: i + 1) / 2]]]].
	melhor := a + (b - a * 0.7). nota := -1.
	(0.52 to: 0.85 by: 0.01) do: [:f | | k n |
		k := a + (b - a * f).
		n := (obst inject: 9 into: [:m :o | m min: (k - o) abs]) min: 0.4.
		ambientes do: [:r | n := n min: (k - (r second perform: eixo)) abs - 0.6].
		n > (nota + 0.001) ifTrue: [nota := n. melhor := k]].
	^(melhor * 100) rounded / 100.0! !

!ImperiumRevitEspecificacao methodsFor: 'montagem'!
anota: v
	| t nome item c |
	t := v first. nome := v second. item := v fourth. c := self em: item campo: 'cotas' padrao: true.
	t = 'planta' ifTrue: [
		(self em: item campo: 'etiquetas' padrao: true) == false ifFalse: [p etiquetasDeTipo: nome].
		c == true ifTrue: [p cotas: nome].
		(c isKindOf: SequenceableCollection) ifTrue: [p cotasExternas: nome lados: c; cotasInternas: nome]].
	(t = 'corte' and: [c ~= false and: [ambientes notEmpty and: [(self parte: 'laje' padrao: true) notNil]]]) ifTrue: [
		(self par: c) ifNotNil: [:q | p cotasCorte: nome em: q] ifNil: [p cotasCorte: nome]]! !

!ImperiumRevitEspecificacao methodsFor: 'montagem'!
enfileiraFolhas
	tabelas do: [:t | t value value: p].
	folhas do: [:f |
		p prancha: f first nome: f second formato: f fourth vistas: f fifth.
		f sixth keysAndValuesDo: [:n :q | p poeDesenho: n em: (self par: q)].
		p linha: 'carimbo ' , f first codigo: 'Carimbo(' , (ImperiumCs texto: 'carimbo/' , f first) , ', (ViewSheet)K(' , (ImperiumCs texto: 'folha/' , f first) , '), '
			, ({self obra. f third. f first. self revisao. f seventh. self raiz: 'data' padrao: self hoje. self raiz: 'autor'} inject: '' into: [:a :b | a , (ImperiumCs texto: b) , ', '])
			, 'FormatoDe((ViewSheet)K(' , (ImperiumCs texto: 'folha/' , f first) , ')))']! !

!ImperiumRevitEspecificacao methodsFor: 'montagem'!
hoje
	| h dois |
	h := Date today. dois := [:n | (n < 10 ifTrue: ['0'] ifFalse: ['']) , n printString].
	^(dois value: h dayOfMonth) , '/' , (dois value: h monthIndex) , '/' , h yearNumber printString! !

!ImperiumRevitEspecificacao methodsFor: 'montagem'!
chaves
	"chaves do que esta especificação põe no modelo"
	| c |
	c := OrderedCollection new.
	paredes do: [:w | c add: w first].
	aberturas do: [:a | c add: (a first = 'portas' ifTrue: ['porta/'] ifFalse: ['janela/']) , a second].
	ambientes do: [:a | c add: 'ambiente/' , a fifth].
	#('piso' 'laje' 'calcada' 'platibanda') with: #(true true false false) do: [:k :v | (self parte: k padrao: v) ifNotNil: [
		k = 'platibanda' ifTrue: [1 to: self contornoBase size do: [:i | c add: k , '/' , i printString]] ifFalse: [c add: k]]].
	(self lista: 'pisos') do: [:f | c add: (f at: 'nome')].
	vistas do: [:v | c add: 'vista/' , v second]. tabelas do: [:t | c add: 'vista/' , t key]. folhas do: [:f | c add: 'folha/' , f first].
	(self lista: 'textos') withIndexDo: [:t :i | c add: 'texto/' , (t at: 'na') , '/t' , i printString].
	^c asArray! !

!ImperiumRevitEspecificacao methodsFor: 'montagem'!
monta
	"Do zero: arquivo novo, modelo, vistas, folhas, conferência, .rvt, PDF e CSV. Recusa .rvt que já existe. Answer o resumo."
	^self montaPorCima: false! !

!ImperiumRevitEspecificacao methodsFor: 'montagem'!
refaz
	"monta, trocando o .rvt que já existir"
	^self montaPorCima: true! !

!ImperiumRevitEspecificacao methodsFor: 'montagem'!
montaPorCima: umBooleano
	self exigeValida.
	respostas := OrderedCollection new. tempos := OrderedCollection new.
	self pasta asDirectoryEntry assureExistence.
	self fase: 'novo' faz: [p := ImperiumRevitProjeto novo: self arquivo modelo: ImperiumRevitProjeto modeloPadrao porCima: umBooleano].
	^self aplicaTudo! !

!ImperiumRevitEspecificacao methodsFor: 'montagem'!
atualiza
	"No modelo já montado: aplica de novo a especificação. Só muda o que é diferente; o que saiu dela é apagado, se a montagem foi feita nesta sessão do Imperium. Answer o resumo."
	| antes sai |
	self exigeValida.
	respostas := OrderedCollection new. tempos := OrderedCollection new.
	self fase: 'abre' faz: [p := ImperiumRevitProjeto abre: self arquivo].
	antes := (Chaves ifNil: [Chaves := Dictionary new]) at: self arquivo ifAbsent: [#()].
	sai := antes difference: self chaves.
	sai isEmpty ifFalse: [p linha: 'o que saiu da especificação' codigo: 'ApagaChaves(' , (ImperiumCs textos: sai) , ')'].
	^self aplicaTudo! !

!ImperiumRevitEspecificacao methodsFor: 'montagem'!
aplicaTudo
	self enfileiraModelo.
	blocoModelo ifNotNil: [blocoModelo value: p].
	self fase: 'modelo' faz: [p aplica: 'modelo'].
	self enfileiraVistas.
	blocoPrancha ifNotNil: [blocoPrancha value: p].
	self fase: 'vistas' faz: [p aplica: 'vistas'].
	(Chaves ifNil: [Chaves := Dictionary new]) at: self arquivo put: self chaves.
	^self fecha! !

!ImperiumRevitEspecificacao methodsFor: 'montagem'!
fecha
	| conf areas pdfs resumo |
	self enfileiraFolhas.
	self fase: 'folhas' faz: [p aplica: 'folhas'].
	self fase: 'conferência' faz: [conf := p confere. areas := p areas].
	self fase: 'exportação' faz: [
		p salva.
		pdfs := (folhas collect: [:f | p pdf: {f first} em: self pasta , '\' , (f at: 8) porCima: true]) asArray.
		p quantidadesEm: self pasta , '\' , (self raiz: 'csv' padrao: 'QUANTIDADES.csv').
		resumo := p revit consultar: 'new object[] { Conta(BuiltInCategory.OST_Walls), Conta(BuiltInCategory.OST_Doors), Conta(BuiltInCategory.OST_Windows), Conta(BuiltInCategory.OST_Floors), doc.GetWarnings().Count }'].
	^self resumo: resumo areas: areas conferencia: conf pdfs: pdfs! !

!ImperiumRevitEspecificacao methodsFor: 'montagem'!
entrega
	"Depois de acertar algo com as mensagens normais: aplica o que estiver na fila, dispõe as folhas, confere, salva e exporta de novo."
	p ifNil: [self exigeValida. p := ImperiumRevitProjeto atual].
	respostas := OrderedCollection new. tempos := OrderedCollection new.
	p emDia.
	^self fecha! !

!ImperiumRevitEspecificacao methodsFor: 'montagem'!
foraDaArea: areas
	"ambientes com área diferente da pedida (campo area), em mais de 0,05 m²"
	| o |
	o := OrderedCollection new.
	ambientes do: [:a | (a at: 4) ifNotNil: [:q | | l |
		l := areas detect: [:x | x third = a third] ifNone: [nil].
		(l notNil and: [(l second - q) abs > 0.05]) ifTrue: [o add: 'modelo | ambiente ' , a first , ' com ' , (self br: l second) , ' m²; a especificação diz ' , (self br: q)]]].
	^o! !

!ImperiumRevitEspecificacao methodsFor: 'montagem'!
br: n
	^(ImperiumCs num: n casas: 2) copyReplaceAll: '.' with: ','! !

!ImperiumRevitEspecificacao methodsFor: 'montagem'!
resumo: n areas: areas conferencia: conf pdfs: pdfs
	| lf notas itens |
	lf := String with: Character lf.
	itens := conf asArray , (self foraDaArea: areas).
	notas := OrderedCollection new.
	respostas do: [:r | (r resultado isKindOf: Dictionary) ifTrue: [notas addAll: (r resultado at: 'notas' ifAbsent: [#()])]].
	^ImperiumCru de: (String streamContents: [:s |
		s nextPutAll: self arquivo; nextPutAll: ' em '; nextPutAll: (self br: (tempos inject: 0 into: [:a :b | a + b value]) / 1000); nextPutAll: ' s ('.
		tempos withIndexDo: [:t :i | i > 1 ifTrue: [s nextPutAll: ' · ']. s nextPutAll: t key; space; nextPutAll: (self br: t value / 1000)]. s nextPutAll: ')'; nextPutAll: lf.
		s nextPutAll: 'modelo: '; print: (n at: 1); nextPutAll: ' paredes, '; print: (n at: 2); nextPutAll: ' portas, '; print: (n at: 3); nextPutAll: ' janelas, '; print: (n at: 4); nextPutAll: ' pisos e lajes; avisos do Revit: '; print: (n at: 5); nextPutAll: lf.
		s nextPutAll: 'áreas: '. areas withIndexDo: [:a :i | i > 1 ifTrue: [s nextPutAll: '; ']. s nextPutAll: a first; space; nextPutAll: (self br: a second); nextPutAll: ' m²']. s nextPutAll: lf.
		pdfs do: [:f | s nextPutAll: 'folha: '; nextPutAll: f; nextPutAll: lf].
		notas isEmpty ifFalse: [s nextPutAll: 'notas: '. notas asOrderedCollection withIndexDo: [:x :i | i > 1 ifTrue: [s nextPutAll: ' | ']. s nextPutAll: x asString]. s nextPutAll: lf].
		itens isEmpty ifTrue: [s nextPutAll: 'conferência: nada a acertar'] ifFalse: [
			s nextPutAll: 'conferência: '; print: itens size; nextPutAll: ' a acertar'. itens do: [:x | s nextPutAll: lf; nextPutAll: '  '; nextPutAll: x]]])! !

!ImperiumRevitProjeto class methodsFor: 'criacao'!
monta: especificacao
	"Projeto inteiro por especificação (JSON: caminho ou texto); depois, ImperiumRevitProjeto atual aceita as mensagens de sempre. Answer o resumo com a conferência."
	^(ImperiumRevitEspecificacao de: especificacao) monta! !

!ImperiumRevitProjeto methodsFor: 'ler'!
confere
	"Conferência automática de todas as folhas: uma linha por defeito ('ARQ-01 | PLANTA | etiqueta P1 x linha de cota (2,1 x 0,8 mm) em 3,5; 0,2'); vazia = nada a acertar"
	^self confere: #()! !

!ImperiumRevitProjeto methodsFor: 'ler'!
confere: folhas
	"Só as folhas dadas (números); vazia = todas"
	self emDia.
	^(self revit consultar: 'ConferePrancha(' , (ImperiumCs textos: folhas) , ')') asArray! !

!ImperiumRevitProjeto methodsFor: 'ler'!
areas
	"#(nome m2 numero) de cada ambiente"
	self emDia.
	^((self revit consultar: 'AreasAmbientes()') collect: [:l | l asArray]) asArray! !

!ImperiumRevitProjeto methodsFor: 'anotacao'!
cotasCorte: corte
	"Pé-direito e cotas de nível no lugar do corte em que não caem sobre porta, janela nem parede"
	self linha: 'cotas corte ' , corte codigo: 'CotaCorteAuto(' , (ImperiumCs texto: 'cota/' , corte) , ', (ViewSection)' , (self vistaCs: corte) , ')'! !

!ImperiumRevitProjeto methodsFor: 'folha'!
prancha: numero nome: nome vistas: vistas
	"Folha que se dispõe sozinha: o menor formato (A3 a A0) em que cabem as vistas e tabelas dadas pelo nome, cada uma pelo tamanho do desenho, título embaixo"
	self prancha: numero nome: nome formato: nil vistas: vistas! !

!ImperiumRevitProjeto methodsFor: 'folha'!
prancha: numero nome: nome formato: f vistas: vistas
	folha := numero.
	self linha: 'folha ' , numero codigo: 'UpPrancha(' , (ImperiumCs texto: 'folha/' , numero) , ', ' , (ImperiumCs texto: numero) , ', ' , (ImperiumCs texto: nome) , ', ' , (ImperiumCs texto: f) , ', ' , (ImperiumCs textos: vistas) , ')'! !

!ImperiumRevitProjeto methodsFor: 'folha'!
poeDesenho: vista em: p
	"p = centro do DESENHO em mm (poe:em: usa o centro do recorte); tabela: canto superior esquerdo. Leva o título para baixo do desenho"
	self linha: 'poe ' , vista codigo: '{ var _v = ' , (self vistaCs: vista) , '; if (_v is ViewSchedule) Poe(' , (self folhaCs: self folhaAtual) , ', _v, ' , (ImperiumCs de: p x) , ', ' , (ImperiumCs de: p y) , '); else PoeDesenho(' , (self folhaCs: self folhaAtual) , ', _v, ' , (ImperiumCs de: p x) , ', ' , (ImperiumCs de: p y) , '); }'! !
