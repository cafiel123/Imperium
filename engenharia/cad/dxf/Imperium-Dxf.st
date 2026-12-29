'Imperium-Dxf: leitor de DXF (e DWG, pelo ODA) em Smalltalk, no lugar do ezdxf: cabeçalho, camadas, blocos, layouts, entidades e geometria pronta. Só leitura. 26/12/2026.'!

Object subclass: #ImperiumDwg
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!
ImperiumDwg comment: 'Porta de entrada: ImperiumDwg abrir: ''C:\x\planta.dwg'' (ou .dxf) devolve um ImperiumDxf. DWG passa pelo ODA, com cache.'!

Object subclass: #ImperiumDxf
	instanceVariableNames: 'caminho fonte bytes codigos inicios fins n unicode nomes zeros secoes cabecalho tabelas blocos entidades papel layouts objetos porHandle dicEstilosCota dicEstilosTexto milissegundos'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!
ImperiumDxf comment: 'Desenho lido de um DXF. Guarda os bytes e, por par (código, valor), o código e a posição do valor; número e texto só são convertidos quando pedidos. ImperiumDwg abrir: caminho.'!

OrderedCollection subclass: #ImperiumDxfLista
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!
ImperiumDxfLista comment: 'Lista de entidades com filtros (tipo: tipos: camada:) e contagens (porTipo porCamada). Imprime uma linha.'!

Object subclass: #ImperiumDxfRegistro
	instanceVariableNames: 'doc de ate'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!
ImperiumDxfRegistro comment: 'Um registro do DXF (entidade, linha de tabela, objeto): faixa de pares código-valor. em: codigo, em:senao:, todos:, ponto:, pontos:, pares, na:em:senao: (dentro de uma subclasse), xdata:.'!

ImperiumDxfRegistro subclass: #ImperiumDxfCamada
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!

ImperiumDxfRegistro subclass: #ImperiumDxfBloco
	instanceVariableNames: 'entidades'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!

ImperiumDxfRegistro subclass: #ImperiumDxfLayout
	instanceVariableNames: 'entidades'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!

ImperiumDxfRegistro subclass: #ImperiumDxfEntidade
	instanceVariableNames: 'tipo filhos matriz pai geo espaco'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!
ImperiumDxfEntidade comment: 'Entidade do desenho. Geometria já no sistema do desenho (WCS), inclusive a de bloco explodido: pontos, bulges, centro, raio, anguloInicial, anguloFinal, eixos, insercao, altura, rotacao, caminho, lacos, achatada:, caixa, texto, medida, textoExibido, explode, explodeTudo. O valor cru do DXF sai por em: codigo e pontoCru: codigo.'!

"======================== ImperiumDwg ========================"!

!ImperiumDwg class methodsFor: 'abertura'!
abrir: umCaminho
	"DWG ou DXF -> ImperiumDxf. Só leitura: o arquivo de origem nunca é alterado."
	| c t0 fonte d |
	c := ImperiumOda absoluto: umCaminho.
	c asFileEntry exists ifFalse: [ImperiumErro signal: 'ImperiumDwg: arquivo não encontrado: ' , c].
	t0 := Time millisecondClockValue.
	fonte := (c asLowercase endsWith: '.dwg') ifTrue: [ImperiumOda dxfEmCache: c] ifFalse: [c].
	d := ImperiumDxf ler: fonte.
	^d setCaminho: c fonte: fonte ms: Time millisecondClockValue - t0! !

"======================== ImperiumDxf: leitura ========================"!

!ImperiumDxf class methodsFor: 'abertura'!
ler: umCaminho
	"lê um DXF de texto direto, sem passar pelo ODA"
	^self new leBytes: umCaminho asFileEntry binaryContents asByteArray; setCaminho: umCaminho fonte: umCaminho ms: nil! !

!ImperiumDxf class methodsFor: 'abertura'!
deBytes: umByteArray
	^self new leBytes: umByteArray! !

!ImperiumDxf methodsFor: 'leitura'!
setCaminho: c fonte: f ms: m
	caminho := c. fonte := f. milissegundos := m! !

!ImperiumDxf methodsFor: 'leitura'!
leBytes: umByteArray
	bytes := umByteArray.
	nomes := Dictionary new.
	(bytes size > 21 and: [(bytes copyFrom: 1 to: 18) asString = 'AutoCAD Binary DXF']) ifTrue: [
		ImperiumErro signal: 'ImperiumDxf: DXF binário não é lido; converta para DXF de texto (ImperiumOda)'].
	self separaPares.
	n = 0 ifTrue: [ImperiumErro signal: 'ImperiumDxf: não é um DXF (nenhum par código-valor)'].
	self separaSecoes.
	secoes isEmpty ifTrue: [ImperiumErro signal: 'ImperiumDxf: não é um DXF (nenhuma seção)'].
	self leCabecalho.
	self leTabelas.
	self leBlocos.
	self leEntidades.
	self leObjetos! !

!ImperiumDxf methodsFor: 'leitura'!
separaPares
	"uma passada nos bytes: código e faixa do valor de cada par. Sem criar texto nem número por linha."
	| b i tam c lf fim cap cs is fs k z neg |
	b := bytes. tam := b size.
	(tam > 0 and: [(b at: tam) ~= 10]) ifTrue: [b := b , #[10]. bytes := b. tam := tam + 1].
	cap := tam // 14 + 16.
	cs := Array new: cap. is := Array new: cap. fs := Array new: cap.
	z := OrderedCollection new.
	i := (tam > 3 and: [(b at: 1) = 16rEF and: [(b at: 2) = 16rBB]]) ifTrue: [4] ifFalse: [1].
	k := 0.
	[i < tam] whileTrue: [
		"linha do código"
		c := 0. neg := false.
		[(lf := b at: i) ~= 10] whileTrue: [
			lf > 47 ifTrue: [lf < 58 ifTrue: [c := c * 10 + lf - 48] ifFalse: [self errado: i]] ifFalse: [lf = 45 ifTrue: [neg := true]].
			i := i + 1].
		i := i + 1.
		"linha do valor"
		fim := i.
		[fim <= tam and: [(b at: fim) ~= 10]] whileTrue: [fim := fim + 1].
		fim > tam ifFalse: [
			(neg or: [c = 999]) ifFalse: [
				k := k + 1.
				k > cap ifTrue: [
					cs := cs , (Array new: cap). is := is , (Array new: cap). fs := fs , (Array new: cap). cap := cap * 2].
				c = 0 ifTrue: [z addLast: k].
				cs at: k put: c.
				is at: k put: i.
				fs at: k put: ((fim > i and: [(b at: fim - 1) = 13]) ifTrue: [fim - 2] ifFalse: [fim - 1])]].
		i := fim + 1].
	codigos := cs. inicios := is. fins := fs. n := k. zeros := z! !

!ImperiumDxf methodsFor: 'leitura'!
errado: posicao
	ImperiumErro signal: 'ImperiumDxf: não é um DXF de texto (código inválido no byte ' , posicao printString , ')'! !

!ImperiumDxf methodsFor: 'leitura'!
separaSecoes
	"secoes: nome -> {índice em zeros do primeiro registro. índice em zeros do ENDSEC}"
	| i nome ini t |
	secoes := Dictionary new.
	i := 1.
	[i <= zeros size] whileTrue: [
		t := zeros at: i.
		((self valorE: t igual: 'SECTION') and: [t < n]) ifTrue: [
			nome := self cru: t + 1.
			ini := i + 1.
			i := ini.
			[i <= zeros size and: [(self valorE: (zeros at: i) igual: 'ENDSEC') not]] whileTrue: [i := i + 1].
			(secoes includesKey: nome) ifFalse: [secoes at: nome put: {ini. i. t + 2}]].
		i := i + 1]! !

!ImperiumDxf methodsFor: 'leitura'!
valorE: k igual: umTexto
	| i |
	i := inicios at: k.
	((fins at: k) - i + 1) = umTexto size ifFalse: [^false].
	1 to: umTexto size do: [:j | (bytes at: i + j - 1) = (umTexto at: j) codePoint ifFalse: [^false]].
	^true! !

!ImperiumDxf methodsFor: 'leitura'!
fimDoRegistro: iz
	"último par do registro que começa no zero de índice iz"
	^iz < zeros size ifTrue: [(zeros at: iz + 1) - 1] ifFalse: [n]! !

!ImperiumDxf methodsFor: 'leitura'!
leCabecalho
	"nome da variável -> {primeiro par. último par}"
	| s k fim nome ini |
	cabecalho := Dictionary new.
	unicode := true.
	s := secoes at: 'HEADER' ifAbsent: [unicode := false. ^self].
	k := s third.
	fim := s second <= zeros size ifTrue: [(zeros at: s second) - 1] ifFalse: [n].
	nome := nil.
	[k <= fim] whileTrue: [
		(codigos at: k) = 9 ifTrue: [
			nome ifNotNil: [cabecalho at: nome put: {ini. k - 1}].
			nome := self cru: k. ini := k + 1].
		k := k + 1].
	nome ifNotNil: [cabecalho at: nome put: {ini. fim}].
	unicode := self versao >= 'AC1021'! !

!ImperiumDxf methodsFor: 'leitura'!
leTabelas
	| s i t nome atual reg |
	tabelas := Dictionary new.
	s := secoes at: 'TABLES' ifAbsent: [^self].
	i := s first.
	[i < s second] whileTrue: [
		t := self cru: (zeros at: i).
		t = 'TABLE'
			ifTrue: [
				nome := (self registro: i) em: 2.
				atual := tabelas at: nome ifAbsentPut: [OrderedCollection new]]
			ifFalse: [t = 'ENDTAB' ifFalse: [
				reg := (t = 'LAYER' ifTrue: [ImperiumDxfCamada] ifFalse: [ImperiumDxfRegistro]) new setDoc: self de: (zeros at: i) ate: (self fimDoRegistro: i).
				atual ifNotNil: [atual add: reg]]].
		i := i + 1]! !

!ImperiumDxf methodsFor: 'leitura'!
registro: iz
	^ImperiumDxfRegistro new setDoc: self de: (zeros at: iz) ate: (self fimDoRegistro: iz)! !

!ImperiumDxf methodsFor: 'leitura'!
leEntidadesDe: i0 ate: i1 em: bloco
	"entidades dos registros i0 a i1 - 1 dos zeros, com VERTEX e ATTRIB dentro da dona"
	| i t e lista pai ts |
	lista := ImperiumDxfLista new.
	i := i0. pai := nil. ts := nomes.
	[i < i1] whileTrue: [
		t := self cru: (zeros at: i).
		t := ts at: t ifAbsentPut: [t].
		e := ImperiumDxfEntidade new setDoc: self de: (zeros at: i) ate: (self fimDoRegistro: i) tipo: t.
		(pai notNil and: [t = 'VERTEX' or: [t = 'ATTRIB']])
			ifTrue: [pai juntaFilho: e]
			ifFalse: [t = 'SEQEND'
				ifTrue: [pai := nil]
				ifFalse: [
					lista addLast: e.
					pai := (t = 'POLYLINE' or: [t = 'INSERT' and: [(e em: 66 senao: 0) = 1]]) ifTrue: [e] ifFalse: [nil]]].
		i := i + 1].
	^lista! !

!ImperiumDxf methodsFor: 'leitura'!
leBlocos
	| s i t ini b |
	blocos := OrderedDictionary new.
	s := secoes at: 'BLOCKS' ifAbsent: [^self].
	i := s first.
	[i < s second] whileTrue: [
		t := zeros at: i.
		(self valorE: t igual: 'BLOCK')
			ifTrue: [
				b := ImperiumDxfBloco new setDoc: self de: t ate: (self fimDoRegistro: i).
				ini := i + 1. i := ini.
				[i < s second and: [(self valorE: (zeros at: i) igual: 'ENDBLK') not]] whileTrue: [i := i + 1].
				b setEntidades: (self leEntidadesDe: ini ate: i em: b).
				blocos at: (self chave: b nome) put: b].
		i := i + 1]! !

!ImperiumDxf methodsFor: 'leitura'!
leEntidades
	| s todas |
	entidades := ImperiumDxfLista new. papel := ImperiumDxfLista new.
	s := secoes at: 'ENTITIES' ifAbsent: [^self].
	todas := self leEntidadesDe: s first ate: s second em: nil.
	todas do: [:e | (e em: 67 senao: 0) = 1 ifTrue: [papel addLast: e] ifFalse: [entidades addLast: e]]! !

!ImperiumDxf methodsFor: 'leitura'!
leObjetos
	| s i t |
	objetos := OrderedCollection new.
	s := secoes at: 'OBJECTS' ifAbsent: [^self].
	i := s first.
	[i < s second] whileTrue: [
		t := zeros at: i.
		objetos addLast: ((self valorE: t igual: 'LAYOUT')
			ifTrue: [ImperiumDxfLayout new setDoc: self de: t ate: (self fimDoRegistro: i)]
			ifFalse: [self registro: i]).
		i := i + 1]! !

"======================== ImperiumDxf: pares ========================"!

!ImperiumDxf methodsFor: 'pares'!
codigo: k
	^codigos at: k! !

!ImperiumDxf methodsFor: 'pares'!
codigos
	^codigos! !

!ImperiumDxf methodsFor: 'pares'!
cru: k
	"texto do valor, sem trocar \U+"
	| b |
	b := bytes copyFrom: (inicios at: k) to: (fins at: k).
	(String isAscii: b) ifTrue: [^b asString].
	(unicode == true) ifTrue: [^ImperiumWin32 textoDeUtf8: b].
	^self ansi: b! !

!ImperiumDxf methodsFor: 'pares'!
ansi: b
	"Windows-1252 (o Latin-1 do Cuis mais os símbolos de 128 a 159)"
	| s alto |
	alto := #(8364 129 8218 402 8222 8230 8224 8225 710 8240 352 8249 338 141 381 143 144 8216 8217 8220 8221 8226 8211 8212 732 8482 353 8250 339 157 382 376).
	s := WriteStream on: String new.
	b do: [:x | s nextPut: (Character codePoint: ((x between: 128 and: 159) ifTrue: [alto at: x - 127] ifFalse: [x]))].
	^s contents! !

!ImperiumDxf methodsFor: 'pares'!
texto: k
	^ImperiumDxfTexto unicode: (self cru: k)! !

!ImperiumDxf methodsFor: 'pares'!
real: k
	"Float do valor do par k, com o arredondamento correto (o mesmo do Python)"
	| i fim b m casas ponto neg x |
	i := inicios at: k. fim := fins at: k.
	[i <= fim and: [(b := bytes at: i) = 32 or: [b = 9]]] whileTrue: [i := i + 1].
	neg := false.
	(i <= fim and: [b = 45 or: [b = 43]]) ifTrue: [neg := b = 45. i := i + 1].
	m := 0. casas := 0. ponto := false.
	[i <= fim] whileTrue: [
		b := bytes at: i.
		(b >= 48 and: [b <= 57])
			ifTrue: [m := m * 10 + b - 48. ponto ifTrue: [casas := casas + 1]]
			ifFalse: [b = 46
				ifTrue: [ponto := true]
				ifFalse: [(b = 101 or: [b = 69])
					ifTrue: [casas := casas - (self inteiroDe: i + 1 ate: fim). i := fim]
					ifFalse: [b = 32 ifFalse: [^0.0]]]].
		i := i + 1].
	x := (m < 9007199254740992 and: [casas between: 0 and: 22])
		ifTrue: [m asFloat / (self class potencia: casas)]
		ifFalse: [m = 0 ifTrue: [0.0] ifFalse: [casas >= 0 ifTrue: [(m / (10 raisedTo: casas)) asFloat] ifFalse: [(m * (10 raisedTo: casas negated)) asFloat]]].
	^neg ifTrue: [x negated] ifFalse: [x]! !

!ImperiumDxf class methodsFor: 'numeros'!
potencia: k
	^#(1.0 1.0e1 1.0e2 1.0e3 1.0e4 1.0e5 1.0e6 1.0e7 1.0e8 1.0e9 1.0e10 1.0e11 1.0e12 1.0e13 1.0e14 1.0e15 1.0e16 1.0e17 1.0e18 1.0e19 1.0e20 1.0e21 1.0e22) at: k + 1! !

!ImperiumDxf methodsFor: 'pares'!
inteiroDe: i0 ate: fim
	| i b neg v |
	i := i0. neg := false. v := 0.
	[i <= fim] whileTrue: [
		b := bytes at: i.
		(b >= 48 and: [b <= 57]) ifTrue: [v := v * 10 + b - 48] ifFalse: [
			b = 45 ifTrue: [neg := true] ifFalse: [b = 46 ifTrue: [i := fim]]].
		i := i + 1].
	^neg ifTrue: [v negated] ifFalse: [v]! !

!ImperiumDxf methodsFor: 'pares'!
inteiro: k
	^self inteiroDe: (inicios at: k) ate: (fins at: k)! !

!ImperiumDxf methodsFor: 'pares'!
valor: k
	"valor do par k no tipo que o código manda: texto, Float ou inteiro"
	| c |
	c := codigos at: k.
	c < 10 ifTrue: [^self texto: k].
	c < 60 ifTrue: [^self real: k].
	c < 100 ifTrue: [^self inteiro: k].
	c < 110 ifTrue: [^self texto: k].
	c < 160 ifTrue: [^self real: k].
	c < 180 ifTrue: [^self inteiro: k].
	(c between: 210 and: 239) ifTrue: [^self real: k].
	(c between: 270 and: 299) ifTrue: [^self inteiro: k].
	((c between: 370 and: 389) or: [(c between: 400 and: 409) or: [(c between: 420 and: 429) or: [c between: 440 and: 459]]]) ifTrue: [^self inteiro: k].
	(c between: 460 and: 469) ifTrue: [^self real: k].
	(c between: 1010 and: 1059) ifTrue: [^self real: k].
	(c between: 1060 and: 1071) ifTrue: [^self inteiro: k].
	^self texto: k! !

!ImperiumDxf methodsFor: 'pares'!
ponto: k
	"{x. y. z} a partir do par k (código do x; y e z com +10 e +20)"
	| c y z |
	c := codigos at: k. y := 0.0. z := 0.0.
	(k < n and: [(codigos at: k + 1) = (c + 10)]) ifTrue: [
		y := self real: k + 1.
		(k + 1 < n and: [(codigos at: k + 2) = (c + 20)]) ifTrue: [z := self real: k + 2]].
	^{self real: k. y. z}! !

"======================== ImperiumDxf: acesso ========================"!

!ImperiumDxf methodsFor: 'acesso'!
caminho
	^caminho! !

!ImperiumDxf methodsFor: 'acesso'!
fonte
	"o DXF lido (o do cache, quando a origem é DWG)"
	^fonte! !

!ImperiumDxf methodsFor: 'acesso'!
nome
	"nome do arquivo sem pasta nem extensão"
	| p i |
	p := ((caminho ifNil: ['']) findTokens: '\/') ifEmpty: [''] ifNotEmpty: [:l | l last].
	i := p size. [i > 0 and: [(p at: i) ~= $.]] whileTrue: [i := i - 1].
	^i > 1 ifTrue: [p copyFrom: 1 to: i - 1] ifFalse: [p]! !

!ImperiumDxf methodsFor: 'acesso'!
milissegundos
	^milissegundos! !

!ImperiumDxf methodsFor: 'acesso'!
versao
	"$ACADVER, ex.: 'AC1032'"
	^self cab: 'ACADVER' senao: 'AC1009'! !

!ImperiumDxf methodsFor: 'acesso'!
versaoNome
	^(Dictionary newFrom: {'AC1009' -> 'R12'. 'AC1012' -> 'R13'. 'AC1014' -> 'R14'. 'AC1015' -> 'R2000'. 'AC1018' -> 'R2004'. 'AC1021' -> 'R2007'. 'AC1024' -> 'R2010'. 'AC1027' -> 'R2013'. 'AC1032' -> 'R2018'})
		at: self versao ifAbsent: [self versao]! !

!ImperiumDxf methodsFor: 'cabecalho'!
cab: umNome
	^self cab: umNome senao: nil! !

!ImperiumDxf methodsFor: 'cabecalho'!
cab: umNome senao: padrao
	"variável do cabeçalho, com ou sem $: número, texto ou ponto {x. y. z}"
	| f c |
	f := cabecalho at: ((umNome beginsWith: '$') ifTrue: [umNome] ifFalse: ['$' , umNome]) ifAbsent: [^padrao].
	f first > f second ifTrue: [^padrao].
	c := codigos at: f first.
	^(c between: 10 and: 18) ifTrue: [self ponto: f first] ifFalse: [self valor: f first]! !

!ImperiumDxf methodsFor: 'cabecalho'!
cabecalho
	"nomes das variáveis"
	^cabecalho keys asSortedCollection asArray! !

!ImperiumDxf methodsFor: 'cabecalho'!
insunits
	^self cab: 'INSUNITS' senao: 0! !

!ImperiumDxf methodsFor: 'cabecalho'!
unidade
	^(Dictionary newFrom: {0 -> 'sem unidade'. 1 -> 'polegadas'. 2 -> 'pés'. 4 -> 'milímetros'. 5 -> 'centímetros'. 6 -> 'metros'. 7 -> 'quilômetros'})
		at: self insunits ifAbsent: ['outra']! !

!ImperiumDxf methodsFor: 'cabecalho'!
fatorUnidade
	"{fator desenho -> metro. origem}, como o fator_unidade do cad_comum.py"
	^self fatorUnidade: nil! !

!ImperiumDxf methodsFor: 'cabecalho'!
fatorUnidade: informado
	| u f |
	informado ifNotNil: [^{informado asFloat. 'informado (' , informado printString , ')'}].
	u := self insunits.
	f := (Dictionary newFrom: {1 -> 0.0254. 2 -> 0.3048. 4 -> 0.001. 5 -> 0.01. 6 -> 1.0. 7 -> 1000.0}) at: u ifAbsent: [nil].
	f ifNotNil: [^{f. '$INSUNITS ' , u printString , ' = ' , self unidade}].
	^{1.0. '$INSUNITS ' , u printString , ' = ' , self unidade , ': ADOTADO 1 (informe o fator 0.01 se o desenho estiver em cm)'}! !

!ImperiumDxf methodsFor: 'tabelas'!
chave: umNome
	^umNome asLowercase! !

!ImperiumDxf methodsFor: 'tabelas'!
tabela: umNome
	"registros de uma tabela: LAYER STYLE DIMSTYLE LTYPE BLOCK_RECORD VIEW UCS APPID VPORT"
	^tabelas at: umNome ifAbsent: [#()]! !

!ImperiumDxf methodsFor: 'tabelas'!
camadas
	^self tabela: 'LAYER'! !

!ImperiumDxf methodsFor: 'tabelas'!
camada: umNome
	"ImperiumDxfCamada ou nil, sem diferenciar maiúsculas"
	| c |
	c := self chave: umNome.
	^self camadas detect: [:x | (self chave: x nome) = c] ifNone: [nil]! !

!ImperiumDxf methodsFor: 'tabelas'!
estilosDeTexto
	^self tabela: 'STYLE'! !

!ImperiumDxf methodsFor: 'tabelas'!
estiloDeTexto: umNome
	dicEstilosTexto ifNil: [
		dicEstilosTexto := Dictionary new.
		self estilosDeTexto do: [:e | dicEstilosTexto at: (self chave: (e em: 2 senao: '')) ifAbsentPut: [e]]].
	^dicEstilosTexto at: (self chave: umNome) ifAbsent: [nil]! !

!ImperiumDxf methodsFor: 'tabelas'!
estilosDeCota
	^self tabela: 'DIMSTYLE'! !

!ImperiumDxf methodsFor: 'tabelas'!
estiloDeCota: umNome
	dicEstilosCota ifNil: [
		dicEstilosCota := Dictionary new.
		self estilosDeCota do: [:e | dicEstilosCota at: (self chave: (e em: 2 senao: '')) ifAbsentPut: [e]]].
	^dicEstilosCota at: (self chave: umNome) ifAbsent: [nil]! !

!ImperiumDxf methodsFor: 'blocos'!
blocos
	"definições de bloco, sem os espaços *Model_Space e *Paper_Space"
	^blocos values reject: [:b | b ehEspaco]! !

!ImperiumDxf methodsFor: 'blocos'!
todosOsBlocos
	^blocos values! !

!ImperiumDxf methodsFor: 'blocos'!
bloco: umNome
	^blocos at: (self chave: umNome) ifAbsent: [nil]! !

!ImperiumDxf methodsFor: 'blocos'!
xrefs
	^self blocos select: [:b | b xref]! !

!ImperiumDxf methodsFor: 'blocos'!
imagens
	"caminhos das imagens anexadas (IMAGEDEF)"
	^(self objetosDoTipo: 'IMAGEDEF') collect: [:o | o em: 1 senao: '']! !

!ImperiumDxf methodsFor: 'objetos'!
objetos
	^objetos! !

!ImperiumDxf methodsFor: 'objetos'!
objetosDoTipo: umTipo
	^objetos select: [:o | o tipo = umTipo]! !

!ImperiumDxf methodsFor: 'espacos'!
entidades
	"entidades do model"
	^entidades! !

!ImperiumDxf methodsFor: 'espacos'!
model
	^entidades! !

!ImperiumDxf methodsFor: 'espacos'!
layouts
	"todos os layouts na ordem das abas, o Model primeiro"
	| nomesBloco |
	layouts ifNotNil: [^layouts].
	nomesBloco := Dictionary new.
	(self tabela: 'BLOCK_RECORD') do: [:r | nomesBloco at: r handle put: (r em: 2)].
	layouts := objetos select: [:o | o class == ImperiumDxfLayout].
	layouts := (layouts asSortedCollection: [:a :b | a ordem <= b ordem]) asArray.
	layouts do: [:l | | nb b |
		nb := nomesBloco at: (l na: 'AcDbLayout' em: 330 senao: '') ifAbsent: [''].
		l setEntidades: (l nome = 'Model'
			ifTrue: [entidades]
			ifFalse: [
				b := self bloco: nb.
				(b isNil or: [b entidades isEmpty and: [(self chave: nb) = '*paper_space']]) ifTrue: [papel] ifFalse: [b entidades]])].
	^layouts! !

!ImperiumDxf methodsFor: 'espacos'!
layout: umNome
	^self layouts detect: [:l | l nome = umNome] ifNone: [nil]! !

!ImperiumDxf methodsFor: 'espacos'!
espaco: umNome
	"entidades do 'Model' ou do layout"
	(#('' 'Model' 'model') includes: umNome) ifTrue: [^entidades].
	^(self layout: umNome)
		ifNil: [ImperiumErro signal: 'ImperiumDxf: layout ''' , umNome , ''' não existe. Há: ' , (String streamContents: [:s | self layouts do: [:l | s nextPutAll: l nome] separatedBy: [s nextPutAll: ', ']])]
		ifNotNil: [:l | l entidades]! !

!ImperiumDxf methodsFor: 'espacos'!
espacos: qual
	"lista de nome -> entidades. nil, '' ou 'Model' = model; '*' = model e todos os layouts (no DXF sem layout, como o R12, 'Layout1' = as do papel); senão o layout"
	(qual isNil or: [#('' 'Model' 'model') includes: qual]) ifTrue: [^{'Model' -> entidades}].
	qual = '*' ifTrue: [
		^self layouts isEmpty
			ifTrue: [{'Model' -> entidades. 'Layout1' -> papel}]
			ifFalse: [self layouts collect: [:l | l nome -> l entidades]]].
	^{qual -> (self espaco: qual)}! !

!ImperiumDxf methodsFor: 'consultas'!
tipo: umTipo
	"entidades do model de um tipo"
	^entidades tipo: umTipo! !

!ImperiumDxf methodsFor: 'consultas'!
naCamada: umNome
	^entidades camada: umNome! !

!ImperiumDxf methodsFor: 'consultas'!
porTipo
	^entidades porTipo! !

!ImperiumDxf methodsFor: 'consultas'!
porCamada
	^entidades porCamada! !

!ImperiumDxf methodsFor: 'consultas'!
handle: umHandle
	"entidade (de qualquer espaço ou bloco), objeto ou registro de tabela pelo handle; nil se não existir"
	porHandle ifNil: [ | poe |
		porHandle := Dictionary new.
		poe := [:e | e handle ifNotNil: [:h | porHandle at: h put: e]].
		tabelas do: [:t | t do: poe].
		objetos do: poe.
		{entidades. papel} , (blocos values collect: [:b | b entidades]) do: [:l | l do: [:e | poe value: e. e filhos do: poe]]].
	^porHandle at: umHandle asUppercase ifAbsent: [nil]! !

!ImperiumDxf methodsFor: 'consultas'!
caixa
	"{xmin. ymin. xmax. ymax} do que está no model (calculada, não a do cabeçalho)"
	^entidades caixa! !

!ImperiumDxf methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'ImperiumDxf '; nextPutAll: self nome; nextPutAll: ' ('; nextPutAll: self versaoNome; nextPutAll: ', '; nextPutAll: self unidade;
		nextPutAll: '): model '; print: entidades size; nextPutAll: ' entidades, '; print: (self layouts reject: [:l | l nome = 'Model']) size;
		nextPutAll: ' layouts, '; print: self camadas size; nextPutAll: ' camadas, '; print: self blocos size; nextPutAll: ' blocos'.
	milissegundos ifNotNil: [aStream nextPutAll: ', '; print: milissegundos; nextPutAll: ' ms']! !

"======================== ImperiumDxfLista ========================"!

!ImperiumDxfLista methodsFor: 'filtros'!
tipo: umTipo
	^self select: [:e | e tipo = umTipo]! !

!ImperiumDxfLista methodsFor: 'filtros'!
tipos: umaLista
	^self select: [:e | umaLista includes: e tipo]! !

!ImperiumDxfLista methodsFor: 'filtros'!
camada: umNome
	| c |
	c := umNome asLowercase.
	^self select: [:e | e camada asLowercase = c]! !

!ImperiumDxfLista methodsFor: 'filtros'!
collect: umBloco
	"o resultado já não é de entidades: OrderedCollection comum"
	^(OrderedCollection new addAll: self; yourself) collect: umBloco! !

!ImperiumDxfLista methodsFor: 'filtros'!
explodidas
	"as entidades com os INSERT explodidos em todos os níveis (atributos fora, xref fica como INSERT)"
	| r |
	r := ImperiumDxfLista new.
	self do: [:e | e explodeTudoEm: r nivel: 0].
	^r! !

!ImperiumDxfLista methodsFor: 'contagem'!
contaPor: umBloco
	"lista de nome -> quantidade, da maior para a menor; no empate, na ordem do nome"
	| d |
	d := Dictionary new.
	self do: [:e | | k | k := umBloco value: e. d at: k put: (d at: k ifAbsent: [0]) + 1].
	^(d associations asSortedCollection: [:a :b | a value > b value or: [a value = b value and: [a key <= b key]]]) asArray! !

!ImperiumDxfLista methodsFor: 'contagem'!
porTipo
	^self contaPor: [:e | e tipo]! !

!ImperiumDxfLista methodsFor: 'contagem'!
porCamada
	^self contaPor: [:e | e camada]! !

!ImperiumDxfLista methodsFor: 'contagem'!
caixa
	^self inject: nil into: [:c :e | ImperiumDxfGeo uniao: c com: e caixa]! !

!ImperiumDxfLista methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'ImperiumDxfLista de '; print: self size; nextPutAll: ' entidades'.
	self isEmpty ifTrue: [^self].
	aStream nextPutAll: ': '.
	self porTipo do: [:a | aStream nextPutAll: a key; space; print: a value] separatedBy: [aStream nextPutAll: ', ']! !

"======================== ImperiumDxfRegistro ========================"!

!ImperiumDxfRegistro methodsFor: 'criacao'!
setDoc: d de: a ate: b
	doc := d. de := a. ate := b! !

!ImperiumDxfRegistro methodsFor: 'acesso'!
doc
	^doc! !

!ImperiumDxfRegistro methodsFor: 'acesso'!
tipo
	^doc cru: de! !

!ImperiumDxfRegistro methodsFor: 'acesso'!
nome
	^self em: 2 senao: ''! !

!ImperiumDxfRegistro methodsFor: 'acesso'!
handle
	^self em: 5 senao: [self em: 105]! !

!ImperiumDxfRegistro methodsFor: 'acesso'!
dono
	"handle do dono (330)"
	^self em: 330! !

!ImperiumDxfRegistro methodsFor: 'pares'!
par: umCodigo
	"índice do primeiro par com o código, ou nil. Pula os grupos {ACAD_REACTORS e afins e para no objeto embutido (101) e nos dados estendidos (1001), salvo se o código pedido for dos estendidos"
	| cs k c |
	cs := doc codigos. k := de + 1.
	umCodigo >= 1000 ifTrue: [
		[k <= ate] whileTrue: [(cs at: k) = umCodigo ifTrue: [^k]. k := k + 1].
		^nil].
	[k <= ate] whileTrue: [
		c := cs at: k.
		c = umCodigo ifTrue: [^k].
		c >= 101 ifTrue: [
			c = 102 ifTrue: [k := self fimDoGrupo: k].
			(c = 101 or: [c >= 1000]) ifTrue: [^nil]].
		k := k + 1].
	^nil! !

!ImperiumDxfRegistro methodsFor: 'pares'!
fimDoGrupo: k
	"k aponta para 102 '{...'; devolve o par do '}' que fecha"
	| cs j |
	((doc cru: k) beginsWith: '{') ifFalse: [^k].
	cs := doc codigos. j := k + 1.
	[j <= ate] whileTrue: [
		((cs at: j) = 102 and: [(doc cru: j) = '}']) ifTrue: [^j].
		j := j + 1].
	^ate! !

!ImperiumDxfRegistro methodsFor: 'pares'!
paresDe: umCodigo
	"índices de todos os pares com o código (mesmos limites de par:)"
	| cs k c r |
	cs := doc codigos. k := de + 1. r := OrderedCollection new.
	[k <= ate] whileTrue: [
		c := cs at: k.
		c = umCodigo ifTrue: [r addLast: k].
		(c >= 101 and: [umCodigo < 1000]) ifTrue: [
			c = 102 ifTrue: [k := self fimDoGrupo: k].
			(c = 101 or: [c >= 1000]) ifTrue: [^r]].
		k := k + 1].
	^r! !

!ImperiumDxfRegistro methodsFor: 'pares'!
em: umCodigo
	^self em: umCodigo senao: nil! !

!ImperiumDxfRegistro methodsFor: 'pares'!
em: umCodigo senao: padrao
	"primeiro valor do código: texto, Float ou inteiro"
	^(self par: umCodigo) ifNil: [padrao value] ifNotNil: [:k | doc valor: k]! !

!ImperiumDxfRegistro methodsFor: 'pares'!
todos: umCodigo
	"todos os valores do código, na ordem"
	^((self paresDe: umCodigo) collect: [:k | doc valor: k]) asArray! !

!ImperiumDxfRegistro methodsFor: 'pares'!
pontoCru: umCodigo
	"{x. y. z} como está no DXF, ou nil"
	^(self par: umCodigo) ifNotNil: [:k | doc ponto: k]! !

!ImperiumDxfRegistro methodsFor: 'pares'!
pontosCrus: umCodigo
	^((self paresDe: umCodigo) collect: [:k | doc ponto: k]) asArray! !

!ImperiumDxfRegistro methodsFor: 'pares'!
pares
	"todos os pares código -> valor"
	^(de to: ate) collect: [:k | (doc codigo: k) -> (doc valor: k)]! !

!ImperiumDxfRegistro methodsFor: 'pares'!
subclasse: umNome
	"faixa {primeiro. último} dos pares da subclasse (100), ou nil"
	| cs k ini |
	cs := doc codigos. k := de + 1.
	[k <= ate and: [((cs at: k) = 100 and: [doc valorE: k igual: umNome]) not]] whileTrue: [k := k + 1].
	k > ate ifTrue: [^nil].
	ini := k + 1. k := ini.
	[k <= ate and: [(cs at: k) ~= 100 and: [(cs at: k) < 1000]]] whileTrue: [k := k + 1].
	^{ini. k - 1}! !

!ImperiumDxfRegistro methodsFor: 'pares'!
na: umaSubclasse em: umCodigo senao: padrao
	"valor do código só dentro da subclasse, ex.: na: 'AcDbLayout' em: 71 senao: 0"
	| f cs |
	f := self subclasse: umaSubclasse.
	f isNil ifTrue: [^padrao].
	cs := doc codigos.
	f first to: f second do: [:k | (cs at: k) = umCodigo ifTrue: [^doc valor: k]].
	^padrao! !

!ImperiumDxfRegistro methodsFor: 'pares'!
xdata: umAplicativo
	"pares código -> valor dos dados estendidos do aplicativo (1001), sem o próprio 1001"
	| cs k r dentro |
	cs := doc codigos. r := OrderedCollection new. dentro := false. k := de + 1.
	[k <= ate and: [(cs at: k) < 1000]] whileTrue: [k := k + 1].
	[k <= ate] whileTrue: [
		(cs at: k) = 1001
			ifTrue: [dentro := doc valorE: k igual: umAplicativo]
			ifFalse: [dentro ifTrue: [r addLast: (cs at: k) -> (doc valor: k)]].
		k := k + 1].
	^r asArray! !

!ImperiumDxfRegistro methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: self class name; space; nextPutAll: self tipo; space; nextPutAll: (self handle ifNil: ['-']); space; nextPutAll: self nome! !

"======================== ImperiumDxfCamada ========================"!

!ImperiumDxfCamada methodsFor: 'acesso'!
cor
	"índice de cor (ACI), sempre positivo"
	^(self em: 62 senao: 7) abs! !

!ImperiumDxfCamada methodsFor: 'acesso'!
corVerdadeira
	^self em: 420! !

!ImperiumDxfCamada methodsFor: 'acesso'!
ligada
	^(self em: 62 senao: 7) >= 0! !

!ImperiumDxfCamada methodsFor: 'acesso'!
congelada
	^((self em: 70 senao: 0) bitAnd: 1) = 1! !

!ImperiumDxfCamada methodsFor: 'acesso'!
travada
	^((self em: 70 senao: 0) bitAnd: 4) = 4! !

!ImperiumDxfCamada methodsFor: 'acesso'!
plota
	"a camada Defpoints nunca plota"
	^(self em: 290 senao: 1) ~= 0 and: [self nome asLowercase ~= 'defpoints']! !

!ImperiumDxfCamada methodsFor: 'acesso'!
espessura
	"centésimos de mm; -3 = padrão"
	^self em: 370 senao: -3! !

!ImperiumDxfCamada methodsFor: 'acesso'!
tipoDeLinha
	^self em: 6 senao: 'Continuous'! !

!ImperiumDxfCamada methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'ImperiumDxfCamada '; nextPutAll: self nome; nextPutAll: ' (cor '; print: self cor; nextPutAll: ', '; nextPutAll: self tipoDeLinha.
	self ligada ifFalse: [aStream nextPutAll: ', desligada'].
	self congelada ifTrue: [aStream nextPutAll: ', congelada'].
	self travada ifTrue: [aStream nextPutAll: ', travada'].
	self plota ifFalse: [aStream nextPutAll: ', não plota'].
	aStream nextPut: $)! !

"======================== ImperiumDxfBloco ========================"!

!ImperiumDxfBloco methodsFor: 'acesso'!
setEntidades: l
	entidades := l! !

!ImperiumDxfBloco methodsFor: 'acesso'!
entidades
	^entidades! !

!ImperiumDxfBloco methodsFor: 'acesso'!
base
	^(self pontoCru: 10) ifNil: [{0.0. 0.0. 0.0}]! !

!ImperiumDxfBloco methodsFor: 'acesso'!
xref
	^((self em: 70 senao: 0) bitAnd: 4) = 4! !

!ImperiumDxfBloco methodsFor: 'acesso'!
caminhoDoXref
	^self em: 1 senao: ''! !

!ImperiumDxfBloco methodsFor: 'acesso'!
anonimo
	^self nome beginsWith: '*'! !

!ImperiumDxfBloco methodsFor: 'acesso'!
ehEspaco
	| m |
	m := self nome asLowercase.
	"$MODEL_SPACE e $PAPER_SPACE no DXF R12"
	^#('*model_space' '*paper_space' '$model_space' '$paper_space') anySatisfy: [:x | m beginsWith: x]! !

!ImperiumDxfBloco methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'ImperiumDxfBloco '; nextPutAll: self nome; nextPutAll: ': '; print: entidades size; nextPutAll: ' entidades'.
	self xref ifTrue: [aStream nextPutAll: ', xref '; nextPutAll: self caminhoDoXref]! !

"======================== ImperiumDxfLayout ========================"!

!ImperiumDxfLayout methodsFor: 'acesso'!
setEntidades: l
	entidades := l! !

!ImperiumDxfLayout methodsFor: 'acesso'!
entidades
	^entidades! !

!ImperiumDxfLayout methodsFor: 'acesso'!
nome
	^self na: 'AcDbLayout' em: 1 senao: ''! !

!ImperiumDxfLayout methodsFor: 'acesso'!
ordem
	^self na: 'AcDbLayout' em: 71 senao: 0! !

!ImperiumDxfLayout methodsFor: 'acesso'!
plot: umCodigo senao: padrao
	"valor cru da configuração de plotagem (AcDbPlotSettings)"
	^self na: 'AcDbPlotSettings' em: umCodigo senao: padrao! !

!ImperiumDxfLayout methodsFor: 'plotagem'!
impressora
	^self plot: 2 senao: ''! !

!ImperiumDxfLayout methodsFor: 'plotagem'!
papel
	^self plot: 4 senao: ''! !

!ImperiumDxfLayout methodsFor: 'plotagem'!
ctb
	^self plot: 7 senao: ''! !

!ImperiumDxfLayout methodsFor: 'plotagem'!
papelMm
	"{largura. altura} em mm"
	^{self plot: 44 senao: 0.0. self plot: 45 senao: 0.0}! !

!ImperiumDxfLayout methodsFor: 'plotagem'!
rotacaoDoPapel
	"em graus"
	^(self plot: 73 senao: 0) * 90! !

!ImperiumDxfLayout methodsFor: 'plotagem'!
tipoDeArea
	^#('display' 'extents' 'limits' 'view' 'window' 'layout') at: (self plot: 74 senao: 5) + 1 ifAbsent: [nil]! !

!ImperiumDxfLayout methodsFor: 'plotagem'!
escala
	"'1:50' gravada na configuração (numerador:denominador)"
	^(ImperiumDxfCsv curto: (self plot: 142 senao: 1.0)) , ':' , (ImperiumDxfCsv curto: (ImperiumDxfCsv arredonda: (self plot: 143 senao: 1.0) casas: 4))! !

!ImperiumDxfLayout methodsFor: 'plotagem'!
viewports
	"as viewports do papel, sem a de número 1 (a própria folha)"
	^entidades select: [:e | e tipo = 'VIEWPORT' and: [(e em: 69 senao: 2) ~= 1]]! !

!ImperiumDxfLayout methodsFor: 'plotagem'!
escalasDasViewports
	"unidades do desenho por unidade do papel, sem repetir, em ordem"
	^(self viewports collect: [:v | v escalaDaVista]) asSet asSortedCollection asArray! !

!ImperiumDxfLayout methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'ImperiumDxfLayout '; nextPutAll: self nome; nextPutAll: ': '; print: entidades size; nextPutAll: ' entidades'.
	self nome = 'Model' ifTrue: [^self].
	aStream nextPutAll: ', '; print: self viewports size; nextPutAll: ' vp | '; nextPutAll: self impressora; nextPutAll: ' | '; nextPutAll: self papel;
		nextPutAll: ' | ctb '; nextPutAll: (self ctb ifEmpty: ['-']); nextPutAll: ' | '; nextPutAll: self tipoDeArea asString; space; nextPutAll: self escala! !

"======================== ImperiumDxfEntidade ========================"!

!ImperiumDxfEntidade methodsFor: 'criacao'!
setDoc: d de: a ate: b tipo: t
	doc := d. de := a. ate := b. tipo := t! !

!ImperiumDxfEntidade methodsFor: 'criacao'!
juntaFilho: e
	filhos ifNil: [filhos := ImperiumDxfLista new].
	filhos addLast: e! !

!ImperiumDxfEntidade methodsFor: 'criacao'!
sob: umaMatriz pai: umInsert
	"cópia vista de dentro de um bloco inserido"
	^self shallowCopy setMatriz: (matriz isNil ifTrue: [umaMatriz] ifFalse: [umaMatriz isNil ifTrue: [matriz] ifFalse: [umaMatriz vezes: matriz]]) pai: umInsert! !

!ImperiumDxfEntidade methodsFor: 'criacao'!
setMatriz: m pai: p
	matriz := m. p ifNotNil: [pai := p]! !

!ImperiumDxfEntidade methodsFor: 'criacao'!
setTipo: t geo: g
	"trecho solto de uma polilinha (LINE ou ELLIPSE), com a geometria já no WCS"
	tipo := t. geo := g. matriz := nil! !

!ImperiumDxfEntidade methodsFor: 'acesso'!
tipo
	"tipo DXF; CIRCLE e ARC de bloco com escala desigual viram ELLIPSE"
	(matriz notNil and: [tipo = 'CIRCLE' or: [tipo = 'ARC']]) ifTrue: [^self base uniforme ifTrue: [tipo] ifFalse: ['ELLIPSE']].
	^tipo! !

!ImperiumDxfEntidade methodsFor: 'acesso'!
tipoCru
	^tipo! !

!ImperiumDxfEntidade methodsFor: 'acesso'!
nome
	"nome do bloco em INSERT; nome do padrão em HATCH"
	^self em: 2 senao: ''! !

!ImperiumDxfEntidade methodsFor: 'acesso'!
camada
	^self em: 8 senao: '0'! !

!ImperiumDxfEntidade methodsFor: 'acesso'!
cor
	"ACI; 256 = pela camada, 0 = pelo bloco"
	^self em: 62 senao: 256! !

!ImperiumDxfEntidade methodsFor: 'acesso'!
corVerdadeira
	^self em: 420! !

!ImperiumDxfEntidade methodsFor: 'acesso'!
tipoDeLinha
	^self em: 6 senao: 'BYLAYER'! !

!ImperiumDxfEntidade methodsFor: 'acesso'!
espessura
	^self em: 370 senao: -1! !

!ImperiumDxfEntidade methodsFor: 'acesso'!
invisivel
	^(self em: 60 senao: 0) = 1! !

!ImperiumDxfEntidade methodsFor: 'acesso'!
filhos
	"VERTEX da POLYLINE ou ATTRIB do INSERT"
	^filhos ifNil: [#()]! !

!ImperiumDxfEntidade methodsFor: 'acesso'!
proxy
	"objeto do Civil 3D ou de outro aplicativo"
	^(tipo beginsWith: 'ACAD_PROXY') or: [(tipo beginsWith: 'AECC') or: [tipo beginsWith: 'AEC_']]! !

!ImperiumDxfEntidade methodsFor: 'bloco explodido'!
pai
	"o INSERT de onde veio, ou nil"
	^pai! !

!ImperiumDxfEntidade methodsFor: 'bloco explodido'!
camadaEfetiva
	"a camada 0 de dentro do bloco herda a do INSERT"
	| c |
	c := self camada.
	^(pai notNil and: [c = '0']) ifTrue: [pai camadaEfetiva] ifFalse: [c]! !

!ImperiumDxfEntidade methodsFor: 'bloco explodido'!
blocoRaiz
	"nome do bloco inserido no espaço, ou '-'"
	^pai isNil ifTrue: ['-'] ifFalse: [pai pai isNil ifTrue: [pai nome] ifFalse: [pai blocoRaiz]]! !

!ImperiumDxfEntidade methodsFor: 'bloco explodido'!
handleRaiz
	"handle próprio; de bloco explodido, 'handle do INSERT/BLOCO/BLOCO interno'"
	^pai isNil ifTrue: [self handle ifNil: ['?']] ifFalse: [pai handleRaiz , '/' , pai nome]! !

"---------------- transformação"!

!ImperiumDxfEntidade methodsFor: 'transformacao'!
matriz
	^matriz! !

!ImperiumDxfEntidade methodsFor: 'transformacao'!
extrusao
	^(self pontoCru: 210) ifNil: [{0.0. 0.0. 1.0}]! !

!ImperiumDxfEntidade methodsFor: 'transformacao'!
ocs
	"matriz OCS -> WCS da entidade, ou nil se a extrusão for o eixo Z"
	| x |
	x := self pontoCru: 210.
	(x isNil or: [x first = 0.0 and: [x second = 0.0 and: [x third > 0.0]]]) ifTrue: [^nil].
	^ImperiumDxfMatriz extrusao: x! !

!ImperiumDxfEntidade methodsFor: 'transformacao'!
base
	"OCS da entidade -> WCS do desenho (com o bloco, se houver); nunca nil"
	^self baseOuNil ifNil: [ImperiumDxfMatriz identidade]! !

!ImperiumDxfEntidade methodsFor: 'transformacao'!
baseOuNil
	| x |
	x := self ocs.
	x isNil ifTrue: [^matriz].
	^matriz isNil ifTrue: [x] ifFalse: [matriz vezes: x]! !

!ImperiumDxfEntidade methodsFor: 'transformacao'!
wcs: p
	"ponto que o DXF já guarda no WCS, levado para fora do bloco"
	^(p isNil or: [matriz isNil]) ifTrue: [p] ifFalse: [matriz ponto: p]! !

!ImperiumDxfEntidade methodsFor: 'transformacao'!
deOcs: p
	| b |
	p isNil ifTrue: [^nil].
	b := self baseOuNil.
	^b isNil ifTrue: [p] ifFalse: [b ponto: p]! !

!ImperiumDxfEntidade methodsFor: 'transformacao'!
matrizDoBloco
	"INSERT: coordenada do bloco -> WCS do desenho"
	^self matrizDoBlocoLinha: 0 coluna: 0! !

!ImperiumDxfEntidade methodsFor: 'transformacao'!
matrizDoBlocoLinha: lin coluna: col
	| ang c s sx sy sz m b g pb |
	g := ImperiumDxfGeo.
	ang := g radianos: (self em: 50 senao: 0.0).
	c := ang cos. s := ang sin.
	sx := self em: 41 senao: 1.0. sy := self em: 42 senao: 1.0. sz := self em: 43 senao: 1.0.
	b := ImperiumDxfMatriz x: {c * sx. s * sx. 0.0} y: {s negated * sy. c * sy. 0.0} z: {0.0. 0.0. sz} origem: {0.0. 0.0. 0.0}.
	pb := (doc bloco: self nome) ifNil: [{0.0. 0.0. 0.0}] ifNotNil: [:k | k base].
	pb := g de: (self insercaoCrua) menos: (b direcao: pb).
	(lin > 0 or: [col > 0]) ifTrue: [ | dx dy |
		dx := (self em: 44 senao: 0.0) * col. dy := (self em: 45 senao: 0.0) * lin.
		pb := g soma: pb com: {(dx * c) - (dy * s). (dx * s) + (dy * c). 0.0}].
	m := ImperiumDxfMatriz x: b ux y: b uy z: b uz origem: pb.
	^self baseOuNil ifNil: [m] ifNotNil: [:x | x vezes: m]! !

!ImperiumDxfEntidade methodsFor: 'transformacao'!
copias
	"número de inserções do INSERT em matriz (colunas x linhas)"
	^((self em: 70 senao: 1) max: 1) * ((self em: 71 senao: 1) max: 1)! !

!ImperiumDxfEntidade methodsFor: 'transformacao'!
explode
	"conteúdo do INSERT, um nível, já na posição do desenho. Sem ATTDEF; os atributos saem por atributos. DIMENSION: o desenho da cota."
	| r b m cols lins poe |
	r := ImperiumDxfLista new.
	(tipo includesSubString: 'DIMENSION') ifTrue: [^self desenhoDaCota].
	tipo = 'INSERT' ifFalse: [r add: self. ^r].
	b := doc bloco: self nome.
	b isNil ifTrue: [^r].
	poe := [:mm | b entidades do: [:e | e tipoCru = 'ATTDEF' ifFalse: [self poe: (e sob: mm pai: self) em: r]]].
	cols := (self em: 70 senao: 1) max: 1. lins := (self em: 71 senao: 1) max: 1.
	(cols * lins) = 1 ifTrue: [poe value: self matrizDoBloco. ^r].
	0 to: lins - 1 do: [:l | 0 to: cols - 1 do: [:c |
		m := self matrizDoBlocoLinha: l coluna: c.
		poe value: m]].
	^r! !

!ImperiumDxfEntidade methodsFor: 'transformacao'!
poe: e em: r
	"polilinha com arco sob escala desigual sai em LINE e ELLIPSE"
	((e tipoCru = 'LWPOLYLINE' or: [e tipoCru = 'POLYLINE']) and: [e temArco and: [e base uniforme not]])
		ifTrue: [r addAll: e trechos]
		ifFalse: [r addLast: e]! !

!ImperiumDxfEntidade methodsFor: 'transformacao'!
explodeTudo
	"INSERT explodido em todos os níveis (xref fica como INSERT)"
	| r |
	r := ImperiumDxfLista new.
	self explodeTudoEm: r nivel: 0.
	^r! !

!ImperiumDxfEntidade methodsFor: 'transformacao'!
explodeTudoEm: r nivel: k
	| b |
	tipo = 'INSERT' ifFalse: [r addLast: self. ^self].
	b := doc bloco: self nome.
	(k > 8 or: [b isNil or: [b xref]]) ifTrue: [r addLast: self. ^self].
	self explode do: [:e | e explodeTudoEm: r nivel: k + 1]! !

!ImperiumDxfEntidade methodsFor: 'transformacao'!
trechos
	"LWPOLYLINE ou POLYLINE em LINE e ELLIPSE soltas, no WCS"
	| r ps bs m |
	r := ImperiumDxfLista new.
	ps := self pontosNoOcs. bs := self bulgesCrus. m := self base.
	1 to: (self fechada ifTrue: [ps size] ifFalse: [ps size - 1]) do: [:i | | a b k arco |
		a := ps at: i. b := ps at: i \\ ps size + 1. k := bs at: i.
		(k abs < 1.0e-6 or: [ImperiumDxfCaminho exato: a igual: b])
			ifTrue: [r add: (self shallowCopy setTipo: 'LINE' geo: {m ponto: a. m ponto: b}; yourself)]
			ifFalse: [
				arco := ImperiumDxfCaminho arcoDe: a ate: b bulge: k.
				r add: (self shallowCopy setTipo: 'ELLIPSE' geo: (self principais: {m ponto: arco first.
					m direcao: {arco second. 0.0. 0.0}. m direcao: {0.0. arco second. 0.0}. arco third. arco fourth}); yourself)]].
	^r! !

"---------------- curvas"!

!ImperiumDxfEntidade methodsFor: 'curvas'!
principais: a
	"{centro. u. v. t inicial. t final} -> o mesmo arco com u no eixo maior e v no menor, perpendiculares"
	| u v dot t0 g ta |
	g := ImperiumDxfGeo.
	u := a second. v := a third.
	dot := g escalar: u com: v.
	ta := (g escalar: u com: u) - (g escalar: v com: v).
	(dot abs <= ((g tamanho: u) * (g tamanho: v) * 1.0e-6) and: [ta >= 0.0]) ifTrue: [^a].
	t0 := (2.0 * dot arcTan: ta) * 0.5.
	^{a first.
		g soma: (g vetor: u vezes: t0 cos) com: (g vetor: v vezes: t0 sin).
		g soma: (g vetor: u vezes: t0 sin negated) com: (g vetor: v vezes: t0 cos).
		a fourth - t0. a fifth - t0}! !

!ImperiumDxfEntidade methodsFor: 'curvas'!
eixos
	"CIRCLE, ARC e ELLIPSE: {centro. eixo u. eixo v. t inicial. t final}: ponto(t) = centro + u cos t + v sen t, t em radianos crescente"
	| tau s e m r k |
	geo ifNotNil: [^geo size = 5 ifTrue: [geo] ifFalse: [nil]].
	tau := Float pi * 2.0.
	(tipo = 'CIRCLE' or: [tipo = 'ARC']) ifTrue: [
		r := (self em: 40 senao: 0.0) abs.
		s := 0.0. e := tau.
		tipo = 'ARC' ifTrue: [
			s := (ImperiumDxfGeo radianos: (self em: 50 senao: 0.0)) \\ tau.
			e := s + (self vaoDe: (ImperiumDxfGeo radianos: (self em: 50 senao: 0.0)) ate: (ImperiumDxfGeo radianos: (self em: 51 senao: 360.0)))].
		m := self baseOuNil.
		m isNil ifTrue: [^{self pontoCru: 10. {r. 0.0. 0.0}. {0.0. r. 0.0}. s. e}].
		r := {m ponto: (self pontoCru: 10). m direcao: {r. 0.0. 0.0}. m direcao: {0.0. r. 0.0}. s. e}.
		m uniforme ifFalse: [^self principais: r].
		tipo = 'ARC' ifTrue: [^r].
		"círculo girado é o mesmo círculo: eixos na direção do OCS, para a caixa sair justa"
		m := ImperiumDxfMatriz extrusao: (ImperiumDxfGeo vetorial: r second com: r third).
		k := ImperiumDxfGeo tamanho: r second.
		^{r first. ImperiumDxfGeo vetor: m ux vezes: k. ImperiumDxfGeo vetor: m uy vezes: k. s. e}].
	tipo = 'ELLIPSE' ifTrue: [ | u v g |
		g := ImperiumDxfGeo.
		u := self pontoCru: 11.
		v := g vetor: (g unitario: (g vetorial: self extrusao com: u)) vezes: (g tamanho: u) * (self em: 40 senao: 1.0).
		s := (self em: 41 senao: 0.0) \\ tau.
		e := s + (self vaoDe: (self em: 41 senao: 0.0) ate: (self em: 42 senao: tau)).
		r := {self wcs: (self pontoCru: 10). u. v. s. e}.
		matriz isNil ifTrue: [^r].
		^self principais: {r first. matriz direcao: u. matriz direcao: v. s. e}].
	^nil! !

!ImperiumDxfEntidade methodsFor: 'curvas'!
vaoDe: a ate: b
	"abertura anti-horária de a até b em radianos, de 0 a 2pi, com o mesmo arredondamento do ezdxf (decide se 90 graus viram uma ou duas Beziers)"
	| s e tau g |
	g := ImperiumDxfGeo. tau := Float pi * 2.0.
	(g numero: a perto: b) ifTrue: [^0.0].
	s := a \\ tau.
	(g numero: s perto: b \\ tau) ifTrue: [^tau].
	e := (g numero: b perto: tau) ifTrue: [b] ifFalse: [b \\ tau].
	e < s ifTrue: [e := e + tau].
	^e - s! !

!ImperiumDxfEntidade methodsFor: 'curvas'!
vao: graus de: volta
	"abertura do arco em radianos, de 0 (exclusive) a 2pi"
	| v |
	(graus abs - volta) abs < 1.0e-9 ifTrue: [^Float pi * 2.0].
	v := graus \\ volta.
	v abs < 1.0e-9 ifTrue: [^graus abs < 1.0e-9 ifTrue: [0.0] ifFalse: [Float pi * 2.0]].
	^ImperiumDxfGeo radianos: v! !

!ImperiumDxfEntidade methodsFor: 'curvas'!
centro
	"centro de CIRCLE, ARC, ELLIPSE e VIEWPORT"
	tipo = 'VIEWPORT' ifTrue: [^self wcs: (self pontoCru: 10)].
	^self eixos ifNotNil: [:x | x first]! !

!ImperiumDxfEntidade methodsFor: 'curvas'!
raio
	"de CIRCLE e ARC; em ELLIPSE, o semieixo maior"
	^self eixos ifNotNil: [:x | ImperiumDxfGeo tamanho: x second]! !

!ImperiumDxfEntidade methodsFor: 'curvas'!
eixoMaior
	^self eixos ifNotNil: [:x | x second]! !

!ImperiumDxfEntidade methodsFor: 'curvas'!
razao
	"eixo menor / eixo maior"
	^self eixos ifNotNil: [:x | (ImperiumDxfGeo tamanho: x third) / (ImperiumDxfGeo tamanho: x second)]! !

!ImperiumDxfEntidade methodsFor: 'curvas'!
espelhado
	"true se o arco anda no sentido horário visto de cima"
	| x |
	x := self eixos.
	^(ImperiumDxfGeo vetorial: x second com: x third) third < 0.0! !

!ImperiumDxfEntidade methodsFor: 'curvas'!
anguloEm: t
	| x g a |
	x := self eixos. g := ImperiumDxfGeo.
	a := g graus: (g angulo: (g soma: (g vetor: x second vezes: t cos) com: (g vetor: x third vezes: t sin))).
	^a < 0.0 ifTrue: [a + 360.0] ifFalse: [a]! !

!ImperiumDxfEntidade methodsFor: 'curvas'!
anguloInicial
	"ARC: graus, no plano do desenho, sempre anti-horário do inicial ao final (o cru é em: 50)"
	| x |
	x := self eixos. x isNil ifTrue: [^nil].
	tipo = 'ARC' & matriz isNil & self ocs isNil ifTrue: [^self em: 50 senao: 0.0].
	^self anguloEm: (self espelhado ifTrue: [x fifth] ifFalse: [x fourth])! !

!ImperiumDxfEntidade methodsFor: 'curvas'!
anguloFinal
	| x |
	x := self eixos. x isNil ifTrue: [^nil].
	tipo = 'ARC' & matriz isNil & self ocs isNil ifTrue: [^self em: 51 senao: 360.0].
	^self anguloEm: (self espelhado ifTrue: [x fourth] ifFalse: [x fifth])! !

"---------------- pontos"!

!ImperiumDxfEntidade methodsFor: 'pontos'!
fechada
	"polilinha com a marca de fechada; CIRCLE; ELLIPSE inteira; SPLINE fechada"
	tipo = 'CIRCLE' ifTrue: [^true].
	(tipo = 'LWPOLYLINE' or: [tipo = 'POLYLINE' or: [tipo = 'SPLINE']]) ifTrue: [^((self em: 70 senao: 0) bitAnd: 1) = 1].
	tipo = 'ELLIPSE' ifTrue: [ | x | x := self eixos. ^(x fifth - x fourth - (Float pi * 2.0)) abs < 1.0e-9].
	^#('HATCH' 'SOLID' 'TRACE' '3DFACE') includes: tipo! !

!ImperiumDxfEntidade methodsFor: 'pontos'!
polilinha3d
	^tipo = 'POLYLINE' and: [((self em: 70 senao: 0) bitAnd: 8) = 8]! !

!ImperiumDxfEntidade methodsFor: 'pontos'!
malha
	"POLYLINE que é malha de polígonos ou de faces"
	^tipo = 'POLYLINE' and: [((self em: 70 senao: 0) bitAnd: 80) ~= 0]! !

!ImperiumDxfEntidade methodsFor: 'pontos'!
vertices
	"VERTEX da POLYLINE, sem os pontos de controle de curva ajustada"
	^self filhos reject: [:v | ((v em: 70 senao: 0) bitAnd: 16) = 16]! !

!ImperiumDxfEntidade methodsFor: 'pontos'!
pontosNoOcs
	"vértices da polilinha com z = elevação, sem transformar"
	| z |
	tipo = 'LWPOLYLINE' ifTrue: [
		z := self em: 38 senao: 0.0.
		^(self pontosCrus: 10) collect: [:p | {p first. p second. z}]].
	self polilinha3d ifTrue: [^(self vertices collect: [:v | v pontoCru: 10]) asArray].
	z := (self pontoCru: 10) ifNil: [0.0] ifNotNil: [:p | p third].
	^(self vertices collect: [:v | | p | p := v pontoCru: 10. {p first. p second. z}]) asArray! !

!ImperiumDxfEntidade methodsFor: 'pontos'!
bulgesCrus
	"um por vértice, como estão no DXF"
	| r cs k |
	tipo = 'POLYLINE' ifTrue: [^(self vertices collect: [:v | v em: 42 senao: 0.0]) asArray].
	tipo = 'LWPOLYLINE' ifFalse: [^#()].
	r := OrderedCollection new. cs := doc codigos.
	k := de + 1.
	[k <= ate and: [(cs at: k) < 1000]] whileTrue: [
		(cs at: k) = 10 ifTrue: [r addLast: 0.0].
		((cs at: k) = 42 and: [r notEmpty]) ifTrue: [r at: r size put: (doc real: k)].
		k := k + 1].
	^r asArray! !

!ImperiumDxfEntidade methodsFor: 'pontos'!
bulges
	"um por vértice (0.0 = trecho reto), para usar com pontos: em polilinha espelhada o sinal já vem trocado"
	| r m |
	r := self bulgesCrus.
	m := self baseOuNil.
	(m isNil or: [(ImperiumDxfGeo vetorial: m ux com: m uy) third >= 0.0]) ifTrue: [^r].
	^r collect: [:b | b negated]! !

!ImperiumDxfEntidade methodsFor: 'pontos'!
temArco
	^self bulgesCrus anySatisfy: [:b | b abs >= 1.0e-6]! !

!ImperiumDxfEntidade methodsFor: 'pontos'!
larguraMaxima
	"maior largura de traço da LWPOLYLINE (43, 40, 41)"
	| r |
	r := self em: 43 senao: 0.0.
	r = 0.0 ifTrue: [(self todos: 40) , (self todos: 41) do: [:x | r := r max: x]].
	^r! !

!ImperiumDxfEntidade methodsFor: 'pontos'!
pontos
	"pontos que definem a entidade, no WCS: LINE 2; polilinha os vértices; POINT 1; SOLID, TRACE e 3DFACE em volta do contorno; SPLINE os de controle; LEADER; textos, INSERT: o de inserção"
	| m ps |
	geo ifNotNil: [^geo size = 2 ifTrue: [geo] ifFalse: [{}]].
	tipo = 'LINE' ifTrue: [^{self wcs: (self pontoCru: 10). self wcs: (self pontoCru: 11)}].
	tipo = 'LWPOLYLINE' | (tipo = 'POLYLINE') ifTrue: [
		m := self polilinha3d ifTrue: [matriz] ifFalse: [self baseOuNil].
		ps := self pontosNoOcs.
		^m isNil ifTrue: [ps] ifFalse: [ps collect: [:p | m ponto: p]]].
	tipo = 'POINT' ifTrue: [^{self wcs: (self pontoCru: 10)}].
	(tipo = 'SOLID' or: [tipo = 'TRACE' or: [tipo = '3DFACE']]) ifTrue: [
		ps := (#(10 11 12 13) collect: [:c | self pontoCru: c]) select: [:p | p notNil].
		(ps size = 4 and: [(ps at: 4) = (ps at: 3)]) ifTrue: [ps := ps first: 3].
		tipo = '3DFACE' ifTrue: [^ps collect: [:p | self wcs: p]].
		ps size = 4 ifTrue: [ps := {ps first. ps second. ps fourth. ps third}].
		^ps collect: [:p | self deOcs: p]].
	tipo = 'SPLINE' ifTrue: [
		ps := self pontosCrus: 10.
		ps isEmpty ifTrue: [ps := self pontosCrus: 11].
		^ps collect: [:p | self wcs: p]].
	tipo = 'LEADER' ifTrue: [^(self pontosCrus: 10) collect: [:p | self wcs: p]].
	tipo = 'MLINE' ifTrue: [^(self pontosCrus: 11) collect: [:p | self wcs: p]].
	tipo = 'VIEWPORT' ifTrue: [ | c w h |
		c := self pontoCru: 10. w := (self em: 40 senao: 0.0) / 2.0. h := (self em: 41 senao: 0.0) / 2.0.
		^{{c first - w. c second - h. 0.0}. {c first + w. c second - h. 0.0}. {c first + w. c second + h. 0.0}. {c first - w. c second + h. 0.0}}].
	(tipo = 'IMAGE' or: [tipo = 'WIPEOUT']) ifTrue: [^self pontosDaImagem].
	^self insercao ifNil: [{}] ifNotNil: [:p | {p}]! !

!ImperiumDxfEntidade methodsFor: 'pontos'!
pontosDaImagem
	| g o u v t q |
	g := ImperiumDxfGeo.
	o := self pontoCru: 10. u := self pontoCru: 11. v := self pontoCru: 12. t := self pontoCru: 13.
	q := self pontosCrus: 14.
	q size < 2 ifTrue: [q := {{-0.5. -0.5. 0.0}. {t first - 0.5. t second - 0.5. 0.0}}].
	q size = 2 ifTrue: [ | a b | a := q first. b := q second. q := {a. {b first. a second. 0.0}. b. {a first. b second. 0.0}}].
	^q collect: [:p | self wcs: (g soma: o com: (g soma: (g vetor: u vezes: p first + 0.5) com: (g vetor: v vezes: t second - p second - 0.5)))]! !

!ImperiumDxfEntidade methodsFor: 'pontos'!
insercao
	"ponto de inserção (código 10) de TEXT, MTEXT, ATTRIB, INSERT, no WCS; o cru é pontoCru: 10"
	(tipo = 'MTEXT' or: [tipo = 'IMAGE']) ifTrue: [^self wcs: (self pontoCru: 10)].
	tipo = 'MULTILEADER' ifTrue: [^self wcs: (self pontoCru: 12)].
	(#('TEXT' 'ATTRIB' 'ATTDEF' 'INSERT' 'SHAPE' 'TOLERANCE' 'ACAD_TABLE') includes: tipo) ifTrue: [^self deOcs: (self pontoCru: 10)].
	^nil! !

!ImperiumDxfEntidade methodsFor: 'pontos'!
insercaoCrua
	^(self pontoCru: 10) ifNil: [{0.0. 0.0. 0.0}]! !

!ImperiumDxfEntidade methodsFor: 'pontos'!
pontoDoTexto
	"onde o texto está ancorado: em TEXT alinhado é o código 11; em cota, o meio do texto"
	(tipo includesSubString: 'DIMENSION') ifTrue: [^(self deOcs: (self pontoCru: 11)) ifNil: [self wcs: (self pontoCru: 10)]].
	(#('TEXT' 'ATTRIB' 'ATTDEF') includes: tipo) ifTrue: [
		^(self alinhamento = #(0 0) or: [(self pontoCru: 11) isNil]) ifTrue: [self insercao] ifFalse: [self deOcs: (self pontoCru: 11)]].
	^self insercao! !

!ImperiumDxfEntidade methodsFor: 'pontos'!
escalaXYZ
	"INSERT: escalas gravadas {x. y. z}"
	^{self em: 41 senao: 1.0. self em: 42 senao: 1.0. self em: 43 senao: 1.0}! !

!ImperiumDxfEntidade methodsFor: 'pontos'!
rotacao
	"graus, no plano do desenho: TEXT, MTEXT, ATTRIB, INSERT; em cota, a rotação do texto (53)"
	| r m g d |
	g := ImperiumDxfGeo.
	(tipo includesSubString: 'DIMENSION') ifTrue: [^self em: 53 senao: 0.0].
	tipo = 'MTEXT' ifTrue: [
		d := self pontoCru: 11.
		(d isNil and: [matriz isNil]) ifTrue: [^self em: 50 senao: 0.0].
		d := self direcaoDoMtext.
		^g graus: (g angulo: d)].
	r := self em: 50 senao: 0.0.
	m := self baseOuNil.
	m isNil ifTrue: [^r].
	r := g radianos: r.
	^g graus: (g angulo: (m direcao: {r cos. r sin. 0.0}))! !

!ImperiumDxfEntidade methodsFor: 'pontos'!
altura
	"altura do texto no desenho, medida na perpendicular da linha de base (bloco com escala desigual inclina a letra)"
	| h m r g dr dO tr tO |
	(#('TEXT' 'MTEXT' 'ATTRIB' 'ATTDEF') includes: tipo) ifFalse: [^nil].
	h := self em: 40 senao: 0.0.
	m := tipo = 'MTEXT' ifTrue: [matriz] ifFalse: [self baseOuNil].
	m isNil ifTrue: [^h].
	g := ImperiumDxfGeo.
	r := g radianos: (self em: 50 senao: 0.0) + 90.0.
	h := h * (g tamanho: (m direcao: {r cos. r sin. 0.0})).
	(tipo = 'MTEXT' or: [m uniforme]) ifTrue: [^h].
	dr := m direcao: {r sin. r cos negated. 0.0}.
	r := r - (g radianos: (self em: 51 senao: 0.0)).
	dO := m direcao: {r cos. r sin. 0.0}.
	tr := g tamanho: dr. tO := g tamanho: dO.
	^h * (g tamanho: (g vetorial: dr com: dO)) / (tr * tO)! !

!ImperiumDxfEntidade methodsFor: 'pontos'!
alinhamento
	"TEXT: {horizontal. vertical} (72 e 73; em ATTRIB 72 e 74)"
	^{self em: 72 senao: 0. self em: (tipo = 'TEXT' ifTrue: [73] ifFalse: [74]) senao: 0}! !

!ImperiumDxfEntidade methodsFor: 'pontos'!
escalaDaVista
	"VIEWPORT: unidades do desenho por unidade do papel (altura da vista / altura da viewport), 4 casas"
	^ImperiumDxfCsv arredonda: (self em: 45 senao: 0.0) / ((self em: 41 senao: 1.0) max: 1.0e-9) casas: 4! !

"---------------- caminhos, hachura e caixa"!

!ImperiumDxfEntidade methodsFor: 'caminhos'!
caminhos
	"contornos (ImperiumDxfCaminho) da entidade no WCS; HATCH pode ter vários. Vazio para texto, ponto e INSERT"
	tipo = 'HATCH' | (tipo = 'MPOLYGON') ifTrue: [^self lacos].
	^self caminho ifNil: [{}] ifNotNil: [:c | c vazio ifTrue: [{}] ifFalse: [{c}]]! !

!ImperiumDxfEntidade methodsFor: 'caminhos'!
caminho
	| x |
	(x := self eixos) ifNotNil: [
		(ImperiumDxfGeo tamanho: x second) <= 1.0e-12 ifTrue: [^ImperiumDxfCaminho new].
		^ImperiumDxfCaminho elipse: x first u: x second v: x third de: x fourth ate: x fifth].
	geo ifNotNil: [^ImperiumDxfCaminho pontos: geo fechado: false].
	tipo = 'LINE' ifTrue: [^(ImperiumDxfCaminho em: self pontos first) reta: self pontos second; yourself].
	(tipo = 'LWPOLYLINE' or: [tipo = 'POLYLINE']) ifTrue: [
		self malha ifTrue: [^nil].
		self polilinha3d ifTrue: [^ImperiumDxfCaminho pontos: self pontos fechado: self fechada].
		^(ImperiumDxfCaminho polilinha: self pontosNoOcs bulges: self bulgesCrus fechada: self fechada) transformadoPor: self baseOuNil].
	tipo = 'SPLINE' ifTrue: [ | c |
		c := self pontosCrus: 10.
		c isEmpty ifTrue: [^ImperiumDxfCaminho pontos: self pontos fechado: false].
		^(ImperiumDxfCaminho spline: (self em: 71 senao: 3) nos: (self todos: 40) pontos: c pesos: (self todos: 41)) transformadoPor: matriz].
	(#('SOLID' 'TRACE' '3DFACE' 'VIEWPORT' 'IMAGE' 'WIPEOUT') includes: tipo) ifTrue: [^ImperiumDxfCaminho pontos: self pontos fechado: true].
	(#('LEADER' 'MLINE') includes: tipo) ifTrue: [^ImperiumDxfCaminho pontos: self pontos fechado: false].
	^nil! !

!ImperiumDxfEntidade methodsFor: 'caminhos'!
achatada: dist
	"pontos do primeiro contorno, curva com flecha menor que dist (na unidade do desenho)"
	^self caminhos isEmpty ifTrue: [#()] ifFalse: [self caminhos first achata: dist]! !

!ImperiumDxfEntidade methodsFor: 'hachura'!
padrao
	^self em: 2 senao: ''! !

!ImperiumDxfEntidade methodsFor: 'hachura'!
solida
	^(self em: 70 senao: 0) = 1! !

!ImperiumDxfEntidade methodsFor: 'hachura'!
estiloDaHachura
	"0 normal, 1 só o externo e o primeiro nível, 2 ignora furos"
	^self em: 75 senao: 0! !

!ImperiumDxfEntidade methodsFor: 'hachura'!
lacos
	"contornos da HATCH, fechados, no WCS"
	| cs k fim r z m |
	cs := doc codigos. r := OrderedCollection new.
	k := self par: 91.
	k isNil ifTrue: [^r].
	m := self baseOuNil.
	z := (self pontoCru: 10) ifNil: [0.0] ifNotNil: [:p | p third].
	k := k + 1.
	[k <= ate and: [(cs at: k) = 92]] whileTrue: [ | marca |
		marca := doc inteiro: k.
		fim := k + 1.
		[fim <= ate and: [(cs at: fim) ~= 92 and: [(cs at: fim) ~= 75 and: [(cs at: fim) < 1000]]]] whileTrue: [fim := fim + 1].
		((marca bitAnd: 2) = 2
			ifTrue: [self lacoDePolilinha: k + 1 ate: fim - 1 z: z]
			ifFalse: [self lacosDeArestas: k + 1 ate: fim - 1 z: z])
				do: [:c | c vazio ifFalse: [r add: (c transformadoPor: m)]].
		k := fim].
	^r! !

!ImperiumDxfEntidade methodsFor: 'hachura'!
lacoDePolilinha: a ate: b z: z
	| cs ps bs fechado |
	cs := doc codigos. ps := OrderedCollection new. bs := OrderedCollection new. fechado := false.
	a to: b do: [:k | | c |
		c := cs at: k.
		c = 73 ifTrue: [fechado := (doc inteiro: k) ~= 0].
		c = 10 ifTrue: [ps add: {doc real: k. doc real: k + 1. z}. bs add: 0.0].
		c = 42 ifTrue: [bs at: bs size put: (doc real: k)]].
	^{ImperiumDxfCaminho polilinha: ps bulges: bs fechada: fechado}! !

!ImperiumDxfEntidade methodsFor: 'hachura'!
lacosDeArestas: a ate: b z: z
	"junta as arestas na ordem do arquivo, como o ezdxf"
	| cs k fim r laco |
	cs := doc codigos. r := OrderedCollection new. laco := nil.
	k := a.
	[k <= b and: [(cs at: k) ~= 72]] whileTrue: [k := k + 1].
	[k <= b and: [(cs at: k) = 72]] whileTrue: [ | seg |
		fim := k + 1.
		[fim <= b and: [(cs at: fim) ~= 72 and: [(cs at: fim) ~= 330]]] whileTrue: [fim := fim + 1].
		seg := self aresta: (doc inteiro: k) de: k + 1 ate: fim - 1 z: z.
		(seg isNil or: [seg vazio]) ifFalse: [
			laco isNil ifTrue: [laco := seg] ifFalse: [
				(ImperiumDxfGeo proximo: laco fim de: seg inicio) ifTrue: [laco anexa: seg] ifFalse: [
				(ImperiumDxfGeo proximo: laco fim de: seg fim) ifTrue: [laco anexa: seg invertido] ifFalse: [
				(ImperiumDxfGeo proximo: laco inicio de: seg fim) ifTrue: [seg anexa: laco. laco := seg] ifFalse: [
				(ImperiumDxfGeo proximo: laco inicio de: seg inicio) ifTrue: [laco := laco invertido. laco anexa: seg] ifFalse: [
				laco fechado ifTrue: [r add: laco. laco := seg] ifFalse: [laco anexa: seg]]]]]]].
		k := fim].
	laco ifNotNil: [laco fecha. r add: laco].
	^r! !

!ImperiumDxfEntidade methodsFor: 'hachura'!
aresta: qual de: a ate: b z: z
	"1 reta, 2 arco, 3 arco de elipse, 4 spline"
	| cs v pt horario s e u r |
	cs := doc codigos.
	v := [:c | | x | x := nil. a to: b do: [:k | (x isNil and: [(cs at: k) = c]) ifTrue: [x := doc valor: k]]. x].
	pt := [:c | {v value: c. v value: c + 10. z}].
	qual = 1 ifTrue: [^(ImperiumDxfCaminho em: (pt value: 10)) reta: (pt value: 11); yourself].
	(qual = 2 or: [qual = 3]) ifTrue: [
		s := v value: 50. e := v value: 51.
		horario := (v value: 73) = 0.
		horario ifTrue: [ | t | t := s. s := 360.0 - e. e := 360.0 - t].
		r := v value: 40.
		qual = 2
			ifTrue: [
				r abs <= 1.0e-12 ifTrue: [^nil].
				u := {r. 0.0. 0.0}. r := {0.0. r. 0.0}]
			ifFalse: [ | p |
				u := {v value: 11. v value: 21. 0.0}.
				p := [:g | | rad | rad := ImperiumDxfGeo radianos: g. ImperiumDxfGeo graus: ((rad sin / r) arcTan: rad cos)].
				(self vao: e - s de: 360.0) >= (Float pi * 2.0 - 1.0e-9)
					ifTrue: [e := (p value: s) + 360.0. s := p value: s]
					ifFalse: [s := p value: s. e := p value: e].
				r := {u second negated * r. u first * r. 0.0}].
		s := (ImperiumDxfGeo radianos: s) -> (self vao: e - s de: 360.0).
		s value = 0.0 ifTrue: [^nil].
		s key: s key \\ (Float pi * 2.0) value: s value.
		^ImperiumDxfCaminho elipse: (pt value: 10) u: u v: r de: s key ate: s key + s value].
	qual = 4 ifTrue: [ | nos ctrl pesos aj |
		nos := OrderedCollection new. ctrl := OrderedCollection new. pesos := OrderedCollection new. aj := OrderedCollection new.
		a to: b do: [:k | | c |
			c := cs at: k.
			c = 40 ifTrue: [nos add: (doc real: k)].
			c = 42 ifTrue: [pesos add: (doc real: k)].
			c = 10 ifTrue: [ctrl add: {doc real: k. doc real: k + 1. z}].
			c = 11 ifTrue: [aj add: {doc real: k. doc real: k + 1. z}]].
		ctrl isEmpty ifTrue: [^ImperiumDxfCaminho pontos: aj fechado: false].
		^ImperiumDxfCaminho spline: (v value: 94) nos: nos asArray pontos: ctrl asArray pesos: pesos asArray].
	^nil! !

!ImperiumDxfEntidade methodsFor: 'caixa'!
caixa
	"{xmin. ymin. xmax. ymax} no WCS, ou nil. Curva pelos pontos de controle da Bezier (igual ao bbox fast do ezdxf); INSERT e cota pelo conteúdo; texto pela fonte"
	| r |
	tipo = 'INSERT' ifTrue: [
		r := nil.
		(self copias = 1) ifTrue: [self atributos do: [:a | r := ImperiumDxfGeo uniao: r com: a caixa]].
		self explode do: [:e | r := ImperiumDxfGeo uniao: r com: e caixa].
		^r].
	(tipo includesSubString: 'DIMENSION') ifTrue: [
		^self desenhoDaCota inject: nil into: [:c :e | ImperiumDxfGeo uniao: c com: e caixa]].
	(#('TEXT' 'ATTRIB' 'ATTDEF') includes: tipo) ifTrue: [^self caixaDoTexto].
	tipo = 'MTEXT' ifTrue: [^self caixaDoMtext].
	tipo = 'POINT' ifTrue: [^ImperiumDxfGeo caixa: self pontos].
	(tipo = 'VIEWPORT' and: [(self em: 68 senao: 1) = 0]) ifTrue: [^nil].
	(tipo = 'LWPOLYLINE' and: [self larguraMaxima > 0.0]) ifTrue: [^self caixaComLargura].
	r := OrderedCollection new.
	self caminhos do: [:c | r addAll: c pontosDeControle].
	^ImperiumDxfGeo caixa: r! !

!ImperiumDxfEntidade methodsFor: 'caixa'!
caixaComLargura
	"trecho reto: os quatro cantos; trecho em arco: os pontos de controle mais meia largura"
	| ps bs m r w fechada |
	ps := self pontosNoOcs. bs := self bulgesCrus. m := self base. r := OrderedCollection new.
	w := self larguraMaxima / 2.0. fechada := self fechada.
	1 to: (fechada ifTrue: [ps size] ifFalse: [ps size - 1]) do: [:i | | a b dx dy t |
		a := ps at: i. b := ps at: i \\ ps size + 1.
		dx := b first - a first. dy := b second - a second.
		t := ((dx * dx) + (dy * dy)) sqrt.
		t > 0.0 ifTrue: [
			(bs at: i) abs < 1.0e-6
				ifTrue: [
					dx := dx / t * w. dy := dy / t * w.
					{a. b} do: [:p |
						r add: {p first - dy. p second + dx. p third}; add: {p first + dy. p second - dx. p third}]]
				ifFalse: [
					((ImperiumDxfCaminho em: a) trecho: (bs at: i) ate: b; yourself) pontosDeControle do: [:p |
						r add: {p first - w. p second - w. p third}; add: {p first + w. p second + w. p third}]]]].
	^ImperiumDxfGeo caixa: (r collect: [:p | m ponto: p])! !

!ImperiumDxfEntidade methodsFor: 'caixa'!
fonte
	"ImperiumDxfFonte do estilo de texto"
	| e |
	e := doc estiloDeTexto: (self em: 7 senao: 'Standard').
	^ImperiumDxfFonte de: (e isNil ifTrue: ['txt'] ifFalse: [e em: 3 senao: ''])! !

!ImperiumDxfEntidade methodsFor: 'caixa'!
cantosDoTexto
	"os quatro cantos do TEXT no WCS (base esquerda, base direita, topo direito, topo esquerdo); vazio sem texto"
	| t f h larg al hx vy p1 p2 ang fit desc bs topo sx sy ys xs esp obl g inf |
	g := ImperiumDxfGeo.
	t := ImperiumDxfTexto simples: (tipo = 'ATTDEF' ifTrue: [self em: 2 senao: ''] ifFalse: [self textoCru]).
	t isEmpty ifTrue: [^{}].
	f := self fonte. f isNil ifTrue: [^{}].
	h := self em: 40 senao: 0.0.
	larg := (f largura: t altura: h) * (self em: 41 senao: 1.0).
	bs := f base: h. desc := f descida: h.
	al := self alinhamento.
	p1 := self insercaoCrua. p2 := self pontoCru: 11.
	fit := (al first = 3 or: [al first = 5]) and: [p2 notNil].
	(fit not and: [al ~= #(0 0) and: [p2 notNil]]) ifTrue: [p1 := p2].
	ang := g radianos: (self em: 50 senao: 0.0).
	(fit and: [(g proximo: p1 de: p2) not]) ifTrue: [ | d |
		d := g distancia: p1 ate: p2.
		sx := larg > 1.0e-9 ifTrue: [d / larg] ifFalse: [1.0].
		larg := larg * sx.
		al first = 3 ifTrue: [h := h * sx. bs := bs * sx. desc := desc * sx].
		ang := g angulo: (g de: p2 menos: p1).
		p1 := g vetor: (g soma: p1 com: p2) vezes: 0.5].
	hx := al first. vy := al second.
	(hx = 3 or: [hx = 5]) ifTrue: [hx := 1. vy := 0].
	hx = 4 ifTrue: [hx := 1. vy := 4].
	topo := bs + h. inf := bs - desc.
	xs := hx = 1 ifTrue: [larg / -2.0] ifFalse: [hx = 2 ifTrue: [larg negated] ifFalse: [0.0]].
	ys := vy = 0 ifTrue: [bs] ifFalse: [vy = 2 ifTrue: [topo negated + (h / 2.0)] ifFalse: [
		vy = 4 ifTrue: [topo negated + (h + desc / 2.0)] ifFalse: [vy = 3 ifTrue: [topo negated] ifFalse: [inf negated]]]].
	esp := self em: 71 senao: 0.
	sx := (esp bitAnd: 2) = 2 ifTrue: [-1.0] ifFalse: [1.0].
	sy := (esp bitAnd: 4) = 4 ifTrue: [-1.0] ifFalse: [1.0].
	obl := (g radianos: (self em: 51 senao: 0.0)) tan.
	^{{0.0. inf}. {larg. inf}. {larg. topo}. {0.0. topo}} collect: [:q | | x y |
		x := (q first + (q second * obl) + xs) * sx. y := (q second + ys) * sy.
		self deOcs: {(x * ang cos) - (y * ang sin) + p1 first. (x * ang sin) + (y * ang cos) + p1 second. p1 third}]! !

!ImperiumDxfEntidade methodsFor: 'caixa'!
caixaDoTexto
	^ImperiumDxfGeo caixa: self cantosDoTexto! !

!ImperiumDxfEntidade methodsFor: 'caixa'!
direcaoDoMtext
	| d r |
	d := self pontoCru: 11.
	d isNil ifTrue: [r := ImperiumDxfGeo radianos: (self em: 50 senao: 0.0). d := {r cos. r sin. 0.0}].
	^matriz isNil ifTrue: [d] ifFalse: [matriz direcao: d]! !

!ImperiumDxfEntidade methodsFor: 'caixa'!
cantosDoMtext
	| f h w linhas larg alt at sx sy ux uy g o k |
	g := ImperiumDxfGeo.
	f := self fonte. f isNil ifTrue: [^{}].
	h := self em: 40 senao: 1.0. w := self em: 41 senao: 0.0.
	linhas := self quebra: self textoComQuebras largura: w fonte: f altura: h.
	linhas isEmpty ifTrue: [^{}].
	w = 0.0 ifTrue: [ | maior |
		maior := linhas first. linhas do: [:l | l size > maior size ifTrue: [maior := l]].
		w := f largura: maior altura: h].
	k := h + (f descida: h).
	alt := k * linhas size + ((h * (self em: 44 senao: 1.0) * 1.67 - k) * (linhas size - 1)).
	larg := self em: 42 senao: w. alt := self em: 43 senao: alt.
	at := (self em: 71 senao: 1) - 1.
	sx := #(0.0 -0.5 -1.0) at: at \\ 3 + 1. sy := #(0.0 0.5 1.0) at: at // 3 + 1.
	ux := self direcaoDoMtext.
	uy := g vetorial: self extrusao com: (g unitario: ((self pontoCru: 11) ifNil: [ | r | r := g radianos: (self em: 50 senao: 0.0). {r cos. r sin. 0.0}])).
	matriz ifNotNil: [uy := matriz direcao: uy].
	matriz isNil ifTrue: [ux := g unitario: ux].
	o := self insercao.
	^{{0.0. 0.0}. {larg. 0.0}. {larg. alt negated}. {0.0. alt negated}} collect: [:q |
		g soma: o com: (g soma: (g vetor: ux vezes: q first + (sx * larg)) com: (g vetor: uy vezes: q second + (sy * alt)))]! !

!ImperiumDxfEntidade methodsFor: 'caixa'!
caixaDoMtext
	^ImperiumDxfGeo caixa: self cantosDoMtext! !

!ImperiumDxfEntidade methodsFor: 'caixa'!
quebra: t largura: w fonte: f altura: h
	"linhas do MTEXT: nas quebras \P e onde a palavra passa da largura da caixa"
	| r |
	r := OrderedCollection new.
	(ImperiumDxfTexto umaLinha: t) isEmpty ifTrue: [^r].
	t lines do: [:lin | | atual |
		atual := ''.
		(lin findTokens: ' ') do: [:p | | tenta |
			tenta := atual isEmpty ifTrue: [p] ifFalse: [atual , ' ' , p].
			(w > 0.0 and: [atual notEmpty and: [(f largura: tenta altura: h) > w]])
				ifTrue: [r add: atual. atual := p]
				ifFalse: [atual := tenta]].
		r add: atual].
	[r notEmpty and: [r last isEmpty]] whileTrue: [r removeLast].
	^r! !

"---------------- textos e cotas"!

!ImperiumDxfEntidade methodsFor: 'textos'!
textoCru
	"como está no DXF, com os códigos (MTEXT: os pedaços 3 e 1 juntos; cota: a sobreposição)"
	| s |
	tipo = 'MTEXT' ifTrue: [
		s := WriteStream on: String new.
		(self paresDe: 3) do: [:k | s nextPutAll: (doc cru: k)].
		(self par: 1) ifNotNil: [:k | s nextPutAll: (doc cru: k)].
		^ImperiumDxfTexto unicode: s contents].
	tipo = 'MULTILEADER' ifTrue: [
		(self paresDe: 304) do: [:k | | t | t := doc texto: k. (t endsWith: '{') ifFalse: [^t]].
		^''].
	^self em: 1 senao: ''! !

!ImperiumDxfEntidade methodsFor: 'textos'!
textoComQuebras
	"sem os códigos de formatação, com as quebras de linha do MTEXT"
	tipo = 'MTEXT' ifTrue: [^ImperiumDxfTexto mtext: self textoCru].
	(#('TEXT' 'ATTRIB' 'ATTDEF') includes: tipo) ifTrue: [^ImperiumDxfTexto simples: self textoCru].
	tipo = 'MULTILEADER' ifTrue: [^ImperiumDxfTexto mtext: self textoCru].
	(tipo includesSubString: 'DIMENSION') ifTrue: [^self textoExibido].
	^''! !

!ImperiumDxfEntidade methodsFor: 'textos'!
texto
	"o texto limpo numa linha só (o texto_limpo do cad_comum.py); em cota, o texto exibido"
	(tipo includesSubString: 'DIMENSION') ifTrue: [^self textoExibido].
	^ImperiumDxfTexto limpo: self textoComQuebras! !

!ImperiumDxfEntidade methodsFor: 'textos'!
atributos
	"ATTRIB do INSERT, no WCS"
	tipo = 'INSERT' ifFalse: [^#()].
	^self filhos collect: [:a | a sob: matriz pai: nil]! !

!ImperiumDxfEntidade methodsFor: 'textos'!
atributo: umaEtiqueta
	"texto do atributo, ou nil"
	^(self filhos detect: [:a | (a em: 2 senao: '') = umaEtiqueta] ifNone: [nil]) ifNotNil: [:a | a texto]! !

!ImperiumDxfEntidade methodsFor: 'cotas'!
tipoDeCota
	"0 linear, 1 alinhada, 2 angular, 3 diâmetro, 4 raio, 5 angular por 3 pontos, 6 ordenada, 8 arco"
	^(self em: 70 senao: 0) bitAnd: 15! !

!ImperiumDxfEntidade methodsFor: 'cotas'!
blocoDaCota
	^doc bloco: (self em: 2 senao: '')! !

!ImperiumDxfEntidade methodsFor: 'cotas'!
desenhoDaCota
	"entidades do bloco *D da cota, no WCS"
	| b m r p |
	r := ImperiumDxfLista new.
	b := self blocoDaCota.
	b isNil ifTrue: [^r].
	m := self baseOuNil.
	p := self pontoCru: 12.
	(p notNil and: [p ~= {0.0. 0.0. 0.0}]) ifTrue: [m := m isNil ifTrue: [ImperiumDxfMatriz translacao: p] ifFalse: [m vezes: (ImperiumDxfMatriz translacao: p)]].
	b entidades do: [:e | self poe: (e sob: m pai: nil) em: r].
	^r! !

!ImperiumDxfEntidade methodsFor: 'cotas'!
estiloDeCota
	^doc estiloDeCota: (self em: 3 senao: 'Standard')! !

!ImperiumDxfEntidade methodsFor: 'cotas'!
ajuste: umCodigo senao: padrao
	"variável de cota: a sobreposição da própria cota (xdata ACAD DSTYLE) ou a do estilo. 144 DIMLFAC, 271 DIMDEC, 45 DIMRND, 278 DIMDSEP, 3 DIMPOST, 140 DIMTXT, 40 DIMSCALE"
	| x i |
	x := self xdata: 'ACAD'.
	i := 1.
	[i <= x size and: [((x at: i) key = 1000 and: [(x at: i) value = 'DSTYLE']) not]] whileTrue: [i := i + 1].
	i := i + 2.
	[i < x size and: [(x at: i) key = 1070]] whileTrue: [
		(x at: i) value = umCodigo ifTrue: [^(x at: i + 1) value].
		i := i + 2].
	^self estiloDeCota ifNil: [padrao] ifNotNil: [:e | e em: umCodigo senao: padrao]! !

!ImperiumDxfEntidade methodsFor: 'cotas'!
medidaGravada
	"a medida que o AutoCAD gravou (42), ou nil"
	^self em: 42! !

!ImperiumDxfEntidade methodsFor: 'cotas'!
medida
	"medida calculada pelos pontos, na unidade do desenho (graus nas angulares); nil se não der"
	| t g p a |
	g := ImperiumDxfGeo. t := self tipoDeCota.
	p := [:c | self wcs: ((self pontoCru: c) ifNil: [{0.0. 0.0. 0.0}])].
	t = 0 ifTrue: [ | d r |
		r := g radianos: (self em: 50 senao: 0.0).
		d := self base direcao: {r cos. r sin. 0.0}.
		d := g unitario: d.
		^((g escalar: d com: (p value: 14)) - (g escalar: d com: (p value: 13))) abs].
	t = 1 ifTrue: [^g distancia: (p value: 13) ate: (p value: 14)].
	(t = 3 or: [t = 4]) ifTrue: [^g distancia: (p value: 10) ate: (p value: 15)].
	a := [:v1 :v2 | | x | x := (g graus: (g angulo: v2)) - (g graus: (g angulo: v1)). x < 0.0 ifTrue: [x + 360.0] ifFalse: [x]].
	t = 2 ifTrue: [^a value: (g de: (p value: 14) menos: (p value: 13)) value: (g de: (p value: 10) menos: (p value: 15))].
	t = 5 ifTrue: [^a value: (g de: (p value: 13) menos: (p value: 15)) value: (g de: (p value: 14) menos: (p value: 15))].
	t = 6 ifTrue: [^g distancia: (p value: 10) ate: (p value: 13)].
	^nil! !

!ImperiumDxfEntidade methodsFor: 'cotas'!
valorExibido
	"medida x DIMLFAC, com DIMRND, DIMDEC, separador e DIMPOST do estilo"
	| m v rnd sep pos t dec |
	m := self medida. m isNil ifTrue: [^''].
	v := m * ((self ajuste: 144 senao: 1.0) ifNil: [1.0]).
	(self ajuste: 144 senao: 1.0) = 0.0 ifTrue: [v := m].
	rnd := self ajuste: 45 senao: 0.0.
	rnd = 0.0 ifFalse: [v := (ImperiumDxfCsv arredonda: v / rnd casas: 0) * rnd].
	dec := self ajuste: 271 senao: 2.
	sep := self ajuste: 278 senao: 46.
	t := ImperiumDxfCsv decimal: v asFloat casas: dec.
	t := t copyReplaceAll: '.' with: (String with: (Character codePoint: sep)).
	pos := self ajuste: 3 senao: ''.
	pos isEmpty ifTrue: [^t].
	^(pos includesSubString: '<>') ifTrue: [pos copyReplaceAll: '<>' with: t] ifFalse: [t , pos]! !

!ImperiumDxfEntidade methodsFor: 'cotas'!
textoExibido
	"o que a cota mostra: a medida formatada ou o texto sobreposto (com <> trocado pela medida)"
	| t |
	t := self em: 1 senao: ''.
	(t isEmpty or: [t = '<>']) ifTrue: [^self valorExibido].
	(t includesSubString: '<>') ifTrue: [^t copyReplaceAll: '<>' with: self valorExibido].
	^t! !

!ImperiumDxfEntidade methodsFor: 'cotas'!
sobrescrita
	"true se o texto da cota foi digitado e não traz a medida"
	| t |
	t := self em: 1 senao: ''.
	^(t isEmpty or: [t includesSubString: '<>']) not! !

!ImperiumDxfEntidade methodsFor: 'printing'!
printOn: aStream
	| t p |
	aStream nextPutAll: self tipo; space; nextPutAll: (self handle ifNil: ['-']); nextPutAll: ' ['; nextPutAll: self camada; nextPut: $].
	t := self texto.
	tipo = 'INSERT' ifTrue: [t := self nome].
	t isEmpty ifFalse: [aStream nextPutAll: ' '''; nextPutAll: (t size > 60 ifTrue: [(t copyFrom: 1 to: 60) , '…'] ifFalse: [t]); nextPut: $'].
	p := self eixos ifNil: [self pontoDoTexto] ifNotNil: [:x | x first].
	p ifNil: [ | ps | ps := self pontos. ps isEmpty ifFalse: [p := ps first. ps size > 2 ifTrue: [aStream space; print: ps size; nextPutAll: ' pontos']]].
	p ifNotNil: [aStream nextPutAll: ' ('; nextPutAll: (ImperiumDxfCsv campo: p first casas: 3); nextPutAll: '; '; nextPutAll: (ImperiumDxfCsv campo: p second casas: 3); nextPut: $)]! !
