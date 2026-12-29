'Imperium-Acc-Plota-Terreno: aplicação da georreferência em DWG e terreno (TIN, perfil, corte e aterro) a partir do desenho; é a parte do georref.py e do terreno_offline.py que lê ou grava DWG. Requer os módulos dxf, accore e geo da pasta cad. 26/12/2026.'!

Object subclass: #ImperiumAccPlotaPadrao
	instanceVariableNames: 'fonte pos raiz texto'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!

Object subclass: #ImperiumAccPlotaGeorref
	instanceVariableNames: 'arquivos georref sufixo saida substituir permitirAcervo mesmoComResiduo tempo'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!

Object subclass: #ImperiumAccPlotaTerreno
	instanceVariableNames: 'arquivo desenho camadas ignoraZ0 arestaMax tin contagem'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!

!ImperiumAccPlotaPadrao commentStamp: '26/Dec/2026' prior: 0!
Expressão regular simples para nome de camada, sem diferença de maiúscula e procurando em qualquer posição, como o re.search com re.I do Python.
	(ImperiumAccPlotaPadrao de: 'PTO-TOPO|^PONTOS$') acha: 'T-HM-PTO-TOPO'   true
Aceita literais, . [abc] [^a-z] ( ) | * + ? ^ $ \d \D \w \W \s \S e \ antes de sinal. Recusa {n,m}, (?...), \b e referência a grupo.!

!ImperiumAccPlotaGeorref commentStamp: '26/Dec/2026' prior: 0!
Aplica um ImperiumGeorref ao Model inteiro de um ou vários DWG, em cópia nova.
	ImperiumAccPlotaGeorref aplica: (ImperiumGeorref texto: '0,0=10,5; 10,0=20,5') em: 'C:\p\a.dwg'.
	(ImperiumAccPlotaGeorref em: 'C:\p\*.dwg') georref: g; saida: 'C:\p\saida'; roda.
Resposta: ImperiumAccoreRelato.!

!ImperiumAccPlotaTerreno commentStamp: '26/Dec/2026' prior: 0!
Superfície com os pontos do desenho: POINT, INSERT, polilinha 3D, LWPOLYLINE com elevação e LINE do Model.
	(ImperiumAccPlotaTerreno em: 'C:\p\cadastro.dwg') camadas: 'PTO-TOPO'; ignoraZ0; tin.
	t perfilHandle: '2F3' passo: 1.   t volumePlano: 13 poligonoHandle: '2F4' malha: 0.25 empolamento: 1.25.!


"======================== ImperiumAccPlotaPadrao ========================"!

!ImperiumAccPlotaPadrao class methodsFor: 'criacao'!
de: umTexto
	^self new setFonte: umTexto! !

!ImperiumAccPlotaPadrao methodsFor: 'initialization'!
setFonte: t
	fonte := t. pos := 1.
	raiz := self alternativas.
	pos <= fonte size ifTrue: [self erro]! !

!ImperiumAccPlotaPadrao methodsFor: 'leitura'!
erro
	^ImperiumErro signal: 'padrão de camada não entendido na posição ' , pos printString , ': ' , fonte! !

!ImperiumAccPlotaPadrao methodsFor: 'leitura'!
proximo
	^pos <= fonte size ifTrue: [fonte at: pos]! !

!ImperiumAccPlotaPadrao methodsFor: 'leitura'!
alternativas
	"nó = bloco [:posicao :continua | true se casou]"
	| ramos |
	ramos := OrderedCollection with: self sequencia.
	[self proximo = $|] whileTrue: [pos := pos + 1. ramos add: self sequencia].
	ramos size = 1 ifTrue: [^ramos first].
	^[:i :k | ramos anySatisfy: [:r | r value: i value: k]]! !

!ImperiumAccPlotaPadrao methodsFor: 'leitura'!
sequencia
	| nos |
	nos := OrderedCollection new.
	[self proximo isNil or: [self proximo = $| or: [self proximo = $)]]] whileFalse: [nos add: self repeticao].
	^nos reversed inject: [:i :k | k value: i] into: [:resto :no | [:i :k | no value: i value: [:j | resto value: j value: k]]]! !

!ImperiumAccPlotaPadrao methodsFor: 'leitura'!
repeticao
	| no c mais |
	no := self atomo.
	c := self proximo.
	(c = $* or: [c = $+ or: [c = $?]]) ifFalse: [c = ${ ifTrue: [self erro]. ^no].
	pos := pos + 1.
	self proximo = $? ifTrue: [pos := pos + 1]. "preguiçoso: o resultado do acha é o mesmo"
	('*+?' includes: (self proximo ifNil: [$ ])) ifTrue: [self erro].
	c = $? ifTrue: [^[:i :k | (no value: i value: k) or: [k value: i]]].
	c = $* ifTrue: [^self varios: no].
	mais := self varios: no.
	^[:i :k | no value: i value: [:j | mais value: j value: k]]! !

!ImperiumAccPlotaPadrao methodsFor: 'leitura'!
varios: no
	| laco |
	laco := nil.
	laco := [:i :k | (no value: i value: [:j | j > i and: [laco value: j value: k]]) or: [k value: i]].
	^laco! !

!ImperiumAccPlotaPadrao methodsFor: 'leitura'!
atomo
	| c no |
	c := self proximo. pos := pos + 1.
	c = $( ifTrue: [
		self proximo = $? ifTrue: [self erro].
		no := self alternativas.
		self proximo = $) ifFalse: [self erro].
		pos := pos + 1. ^no].
	c = $^ ifTrue: [^[:i :k | i = 1 and: [k value: i]]].
	c = $$ ifTrue: [^[:i :k | i > texto size and: [k value: i]]].
	c = $. ifTrue: [^self um: [:x | true]].
	c = $[ ifTrue: [^self um: self classe].
	c = $\ ifTrue: [^self um: self escape].
	('*+?{' includes: c) ifTrue: [pos := pos - 1. self erro].
	^self um: (self igual: c)! !

!ImperiumAccPlotaPadrao methodsFor: 'leitura'!
igual: c
	| m |
	m := c asLowercase.
	^[:x | x asLowercase = m]! !

!ImperiumAccPlotaPadrao methodsFor: 'leitura'!
um: teste
	^[:i :k | i <= texto size and: [(teste value: (texto at: i)) and: [k value: i + 1]]]! !

!ImperiumAccPlotaPadrao methodsFor: 'leitura'!
escape
	| c base |
	c := self proximo ifNil: [^self erro]. pos := pos + 1.
	base := c asLowercase = $d ifTrue: [[:x | x isDigit]] ifFalse: [
		c asLowercase = $w ifTrue: [[:x | x isLetter or: [x isDigit or: [x = $_]]]] ifFalse: [
			c asLowercase = $s ifTrue: [[:x | x isSeparator]]]].
	base ifNil: [(c isLetter or: [c isDigit]) ifTrue: [pos := pos - 1. ^self erro]. ^self igual: c].
	^c isUppercase ifTrue: [[:x | (base value: x) not]] ifFalse: [base]! !

!ImperiumAccPlotaPadrao methodsFor: 'leitura'!
classe
	| nega testes primeiro |
	nega := self proximo = $^.
	nega ifTrue: [pos := pos + 1].
	testes := OrderedCollection new. primeiro := true.
	[primeiro or: [self proximo ~= $]]] whileTrue: [ | c |
		c := self proximo ifNil: [^self erro]. pos := pos + 1. primeiro := false.
		c = $\
			ifTrue: [testes add: self escape]
			ifFalse: [
				(self proximo = $- and: [pos < fonte size and: [(fonte at: pos + 1) ~= $]]])
					ifTrue: [testes add: (self de: c ate: (fonte at: pos + 1)). pos := pos + 2]
					ifFalse: [testes add: (self igual: c)]]].
	pos := pos + 1.
	^nega ifTrue: [[:x | testes noneSatisfy: [:t | t value: x]]] ifFalse: [[:x | testes anySatisfy: [:t | t value: x]]]! !

!ImperiumAccPlotaPadrao methodsFor: 'leitura'!
de: c ate: f
	| a b |
	a := c codePoint. b := f codePoint.
	^[:x | {x. x asLowercase. x asUppercase} anySatisfy: [:y | y codePoint between: a and: b]]! !

!ImperiumAccPlotaPadrao methodsFor: 'uso'!
acha: umNome
	texto := umNome.
	1 to: texto size + 1 do: [:i | (raiz value: i value: [:j | true]) ifTrue: [^true]].
	^false! !

!ImperiumAccPlotaPadrao methodsFor: 'printing'!
printOn: s
	s nextPutAll: 'ImperiumAccPlotaPadrao '; print: fonte! !


"======================== ImperiumAccPlotaGeorref ========================"!

!ImperiumAccPlotaGeorref class methodsFor: 'criacao'!
em: arquivosOuCuringa
	^self new setArquivos: arquivosOuCuringa! !

!ImperiumAccPlotaGeorref class methodsFor: 'criacao'!
aplica: umGeorref em: arquivosOuCuringa
	"Cópia nova '<nome> - GEORREF.dwg' na pasta padrão do accore"
	^(self em: arquivosOuCuringa) georref: umGeorref; roda! !

!ImperiumAccPlotaGeorref methodsFor: 'initialization'!
setArquivos: a
	arquivos := a. sufixo := ' - GEORREF'. substituir := false. permitirAcervo := false. mesmoComResiduo := false. tempo := 600! !

!ImperiumAccPlotaGeorref methodsFor: 'opcoes'!
georref: g
	"ImperiumGeorref, ou o texto dos pares"
	georref := g isString ifTrue: [ImperiumGeorref texto: g] ifFalse: [g]! !

!ImperiumAccPlotaGeorref methodsFor: 'opcoes'!
sufixo: t
	sufixo := t! !

!ImperiumAccPlotaGeorref methodsFor: 'opcoes'!
saida: umaPasta
	saida := umaPasta! !

!ImperiumAccPlotaGeorref methodsFor: 'opcoes'!
tempo: s
	tempo := s! !

!ImperiumAccPlotaGeorref methodsFor: 'opcoes'!
substituir
	substituir := true! !

!ImperiumAccPlotaGeorref methodsFor: 'opcoes'!
permitirAcervo
	"libera gravar numa pasta protegida (IMPERIUM_PROTEGIDOS)"
	permitirAcervo := true! !

!ImperiumAccPlotaGeorref methodsFor: 'opcoes'!
mesmoComResiduo
	"aplica ainda que o resíduo passe de 5 cm"
	mesmoComResiduo := true! !

!ImperiumAccPlotaGeorref methodsFor: 'executar'!
soltaCamadas
	"Camada travada ou congelada ficaria para trás no ROTATE e no MOVE: solta todas antes e devolve depois"
	^#('(setq impp-l nil impp-d (tblnext "LAYER" T))'
	'(while impp-d (if (/= 0 (logand 5 (cdr (assoc 70 impp-d)))) (setq impp-l (cons (cons (cdr (assoc 2 impp-d)) (cdr (assoc 70 impp-d))) impp-l))) (setq impp-d (tblnext "LAYER")))'
	'(defun impp-marca (n f / d) (setq d (entget (tblobjname "LAYER" n))) (entmod (subst (cons 70 f) (assoc 70 d) d)))'
	'(foreach p impp-l (impp-marca (car p) (- (cdr p) (logand 5 (cdr p)))))')! !

!ImperiumAccPlotaGeorref methodsFor: 'executar'!
roda
	| a |
	georref ifNil: [^ImperiumErro signal: 'ImperiumAccPlotaGeorref: informe georref:'].
	(georref aceitavel or: [mesmoComResiduo]) ifFalse: [
		^ImperiumErro signal: 'ImperiumAccPlotaGeorref: resíduo de ' , (ImperiumTinUtil br: georref residuoMaximo * 100 casas: 1) , ' cm, acima de 5 cm: confira os pares (ou use mesmoComResiduo)'].
	a := (ImperiumAccore em: arquivos) sufixo: sufixo; tempo: tempo; yourself.
	saida ifNotNil: [a saida: saida].
	substituir ifTrue: [a substituir].
	permitirAcervo ifTrue: [a permitirAcervo].
	self soltaCamadas do: [:l | a expr: l].
	a expr: georref lisp.
	a expr: '(foreach p impp-l (impp-marca (car p) (cdr p)))'.
	^a roda! !


"======================== ImperiumAccPlotaTerreno ========================"!

!ImperiumAccPlotaTerreno class methodsFor: 'criacao'!
em: dwgOuDxf
	^self new setArquivo: dwgOuDxf! !

!ImperiumAccPlotaTerreno methodsFor: 'initialization'!
setArquivo: a
	arquivo := a. ignoraZ0 := false. desenho := ImperiumDwg abrir: a! !

!ImperiumAccPlotaTerreno methodsFor: 'opcoes'!
camadas: padrao
	"expressão regular simples (ver ImperiumAccPlotaPadrao); nil = todas"
	camadas := padrao ifNotNil: [ImperiumAccPlotaPadrao de: padrao]. tin := nil! !

!ImperiumAccPlotaTerreno methodsFor: 'opcoes'!
ignoraZ0
	"descarta ponto com Z = 0 (sem cota)"
	ignoraZ0 := true. tin := nil! !

!ImperiumAccPlotaTerreno methodsFor: 'opcoes'!
arestaMax: metros
	"descarta triângulo com lado maior que isto (nil = sem limite)"
	arestaMax := metros. tin := nil! !

!ImperiumAccPlotaTerreno methodsFor: 'pontos'!
desenho
	^desenho! !

!ImperiumAccPlotaTerreno methodsFor: 'pontos'!
pontosDe: e
	"{x. y. z} que a entidade dá ao terreno"
	| t |
	t := e tipo.
	t = 'INSERT' ifTrue: [^{e insercao}].
	(t = 'POINT' or: [t = 'LINE']) ifTrue: [^e pontos].
	(t = 'POLYLINE' and: [e polilinha3d]) ifTrue: [^e pontos].
	(t = 'LWPOLYLINE' and: [(e em: 38 senao: 0.0) ~= 0.0]) ifTrue: [^e pontos].
	^#()! !

!ImperiumAccPlotaTerreno methodsFor: 'pontos'!
pontos
	"os do desenho, já sem os repetidos na mesma posição"
	| r |
	r := OrderedCollection new. contagem := Bag new.
	desenho entidades do: [:e |
		(camadas isNil or: [camadas acha: e camada]) ifTrue: [ | p |
			p := self pontosDe: e.
			p isEmpty ifFalse: [contagem add: e tipo withOccurrences: p size. r addAll: p]]].
	^ImperiumTin limpa: r ignoraZ0: ignoraZ0! !

!ImperiumAccPlotaTerreno methodsFor: 'pontos'!
linhaDe: umHandle
	"vértices {x. y} de LWPOLYLINE, POLYLINE ou LINE"
	| e |
	e := desenho handle: umHandle asUppercase.
	e ifNil: [^ImperiumErro signal: 'ImperiumAccPlotaTerreno: handle ' , umHandle , ' não existe no desenho'].
	(#('LWPOLYLINE' 'POLYLINE' 'LINE') includes: e tipo) ifFalse: [^ImperiumErro signal: 'ImperiumAccPlotaTerreno: handle ' , umHandle , ' é ' , e tipo , ', esperado polilinha ou linha'].
	^(e pontos collect: [:p | {p at: 1. p at: 2}]) asArray! !

!ImperiumAccPlotaTerreno methodsFor: 'terreno'!
tin
	"ImperiumTin do módulo geo (cotaX:y:, perfil:passo:, volumePlano:..., gravaEm:)"
	| p |
	tin ifNotNil: [^tin].
	p := self pontos.
	p size < 3 ifTrue: [^ImperiumErro signal: 'ImperiumAccPlotaTerreno: só ' , p size printString , ' pontos: confira camadas: e ignoraZ0'].
	tin := ImperiumTin new setPontos: p fonte: arquivo ignoradas: 0.
	arestaMax ifNotNil: [tin arestaMax: arestaMax].
	^tin! !

!ImperiumAccPlotaTerreno methodsFor: 'terreno'!
perfilHandle: h
	^self perfilHandle: h passo: 1! !

!ImperiumAccPlotaTerreno methodsFor: 'terreno'!
perfilHandle: h passo: p
	"ImperiumTinPerfil pela polilinha do desenho"
	^self tin perfil: (self linhaDe: h) passo: p! !

!ImperiumAccPlotaTerreno methodsFor: 'terreno'!
volumePlano: cota poligonoHandle: h
	^self volumePlano: cota poligonoHandle: h malha: 0.25 empolamento: nil! !

!ImperiumAccPlotaTerreno methodsFor: 'terreno'!
volumePlano: cota poligonoHandle: h malha: lado empolamento: fator
	"ImperiumTinVolume pelo polígono do desenho"
	^self tin volumePlano: cota poligono: (self linhaDe: h) malha: lado empolamento: fator! !

!ImperiumAccPlotaTerreno methodsFor: 'terreno'!
gravaEm: umaPasta
	"pontos.csv, perfil.csv, perfil.svg e terreno.json"
	^self tin gravaEm: umaPasta! !

!ImperiumAccPlotaTerreno methodsFor: 'printing'!
printOn: s
	arquivo ifNil: [^super printOn: s].
	s nextPutAll: 'ImperiumAccPlotaTerreno '; nextPutAll: (arquivo copyFrom: (arquivo lastIndexOf: $\) + 1 to: arquivo size).
	tin ifNil: [^s nextPutAll: ' (tin ainda não calculada)'].
	s nextPutAll: ' ('.
	(contagem asSet asArray sort: [:a :b | (contagem occurrencesOf: a) >= (contagem occurrencesOf: b)])
		do: [:t | s nextPutAll: t; space; print: (contagem occurrencesOf: t)] separatedBy: [s nextPutAll: ', '].
	s nextPutAll: '): '; print: tin! !
