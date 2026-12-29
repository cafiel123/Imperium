'Imperium-Desenho: desenho em memória (documento, camadas, estilos, espaços, folhas e símbolos) para gravar DXF, DWG e PDF sem AutoCAD aberto. 26/12/2026.'!

Object subclass: #ImperiumDesenho
	instanceVariableNames: 'unidade camadas tipos estilos estilosDeCota cotaPadrao blocos modelo folhas funcoes substitui permiteAcervo ultimoTempo'
	classVariableNames: 'Padroes'
	poolDictionaries: ''
	category: 'Imperium-Cad'!

ImperiumDesenho comment: 'Desenho novo em memória. d := ImperiumDesenho novo: ''m''. d camada: ''PAREDE'' cor: 6 espessura: 0.6. d modelo escala: 50; camada: ''PAREDE''; linha: 0@0 ate: 5@0. d folha: ''ARQ-01'' formato: ''A3''. d dxf: caminho. d dwg: caminho. d pdf: caminho.
Geometria sempre na unidade do desenho; texto, seta e marca sempre em mm da folha (o modelo converte pela escala:).
Ponto = x@y ou #(x y). Retângulo = #(x0 y0 x1 y1). Ângulo em graus. Cor = número ACI ou #(r g b).'!

Object subclass: #ImperiumDesCamada
	instanceVariableNames: 'nome cor espessura tipo plota'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!

Object subclass: #ImperiumDesEstiloDeCota
	instanceVariableNames: 'nome fator texto marca tamanho afastamento passagem folga casas casasDoAngulo fatorDeMedida chamadaFixa estiloDeTexto prefixo sufixo'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!

ImperiumDesEstiloDeCota comment: 'Estilo de cota. Medidas em mm da folha; fator = unidade do desenho por mm. marca: #traco (traço oblíquo grosso), #obliquo (fino), #seta, #ponto. fatorDeMedida: 100 mostra em cm um desenho em m. chamadaFixa: comprimento fixo da linha de chamada, em mm (nil = até o objeto).'!

Object subclass: #ImperiumDesEspaco
	instanceVariableNames: 'desenho nome itens fundo camada escala origem estiloDeTexto estiloDeCota vistaEmCurso'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!

ImperiumDesEspaco comment: 'Onde se desenha: modelo, bloco ou folha. As mensagens de primitiva devolvem a entidade (aceita cor: camada: espessura: tipo: atras); as de composição (quadro, legenda, notas) devolvem o ponto livre logo abaixo.'!

ImperiumDesEspaco subclass: #ImperiumDesFolha
	instanceVariableNames: 'formato retrato largura altura interna carimbos vistas ctb'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!

ImperiumDesFolha comment: 'Folha (layout) em mm, 1:1, DWG To PDF.pc3, ISO full bleed, monochrome.ctb.'!

Object subclass: #ImperiumDesVista
	instanceVariableNames: 'caixa escala fator'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!

ImperiumDesVista comment: 'O que um na:escala:faz: desenhou no modelo: caixa (x0 y0 x1 y1), escala e tamanho na folha. Vai direto para folha vista:centro:titulo:.'!

Object subclass: #ImperiumDesRegiao
	instanceVariableNames: 'passos lacos'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!

ImperiumDesRegiao comment: 'Soma e subtração de retângulos (paredes menos vãos). r := ImperiumDesRegiao new mais: #(0 0 5 0.15); menos: #(1 0 2 0.15). r contornos, r area.'!

"======================== ImperiumDesenho, lado da classe ========================"!

!ImperiumDesenho class methodsFor: 'criacao'!
novo
	^self novo: 'm'! 

novo: unidade
	"unidade do modelo: 'm', 'cm' ou 'mm'. As folhas são sempre em mm"
	^self new inicia: unidade! !

!ImperiumDesenho class methodsFor: 'contas'!
ponto: p
	(p isKindOf: Point) ifTrue: [^p].
	(p isString not and: [p isCollection and: [p size >= 2 and: [p first isNumber]]]) ifTrue: [^p first @ p second].
	^self erro: 'ponto inválido: ' , p printString , ' (use x@y ou #(x y))'!

caixa: r
	"#(x0 y0 x1 y1) em ordem crescente; aceita Rectangle e ImperiumDesVista"
	(r isKindOf: ImperiumDesVista) ifTrue: [^r caixa].
	(r isKindOf: Rectangle) ifTrue: [^{r left. r top. r right. r bottom}].
	(self ehCaixa: r) ifFalse: [^self erro: 'retângulo inválido: ' , r printString , ' (use #(x0 y0 x1 y1))'].
	^{r first min: r third. r second min: r fourth. r first max: r third. r second max: r fourth}!

ehCaixa: r
	^r isString not and: [r isCollection and: [r size = 4 and: [r allSatisfy: [:n | n isNumber]]]]!

cantos: r
	| c |
	c := self caixa: r.
	^{c first @ c second. c third @ c second. c third @ c fourth. c first @ c fourth}!

dir: graus
	| a |
	a := graus \\ 360.
	a = 0 ifTrue: [^1.0 @ 0.0]. a = 90 ifTrue: [^0.0 @ 1.0]. a = 180 ifTrue: [^ -1.0 @ 0.0]. a = 270 ifTrue: [^0.0 @ -1.0].
	a := a * Float pi / 180.
	^a cos @ a sin!

angulo: v
	"graus de 0 a 360 do vetor v"
	(v x = 0 and: [v y = 0]) ifTrue: [^0.0].
	v y = 0 ifTrue: [^v x > 0 ifTrue: [0.0] ifFalse: [180.0]].
	v x = 0 ifTrue: [^v y > 0 ifTrue: [90.0] ifFalse: [270.0]].
	^(v y asFloat arcTan: v x asFloat) * 180 / Float pi \\ 360!

legivel: graus
	"o mesmo eixo, em (-90, 90]: nunca de cabeça para baixo"
	| a |
	a := graus \\ 180.
	^a > 90.0001 ifTrue: [a - 180] ifFalse: [a]!

norma: v
	^((v x * v x) + (v y * v y)) asFloat sqrt!

normal: v
	^v y negated @ v x!

escalar: a por: b
	^(a x * b x) + (a y * b y)!

gira: p por: d
	"p girado pelo vetor unitário d"
	^((p x * d x) - (p y * d y)) @ ((p x * d y) + (p y * d x))!

caixaDe: pontos
	"nil se vazio"
	| x0 y0 x1 y1 |
	pontos isEmpty ifTrue: [^nil].
	x0 := x1 := pontos first x. y0 := y1 := pontos first y.
	pontos do: [:p | x0 := x0 min: p x. x1 := x1 max: p x. y0 := y0 min: p y. y1 := y1 max: p y].
	^{x0. y0. x1. y1}!

une: a com: b
	a ifNil: [^b]. b ifNil: [^a].
	^{a first min: b first. a second min: b second. a third max: b third. a fourth max: b fourth}!

arco: centro raio: r de: a1 ate: a2
	"pontos do arco anti-horário, a cada 7,5 graus no máximo"
	| t n |
	t := a2 - a1 \\ 360. t = 0 ifTrue: [t := 360].
	n := (t / 7.5) ceiling max: 1.
	^(0 to: n) collect: [:i | centro + ((self dir: a1 + (t * i / n)) * r)]!

numero: x casas: n
	"4.675 casas: 2 -> '4,68'; metade arredonda para cima, com folga para o erro do Float"
	| m s neg |
	m := ((x abs * (10 raisedTo: n)) + 1.0e-6) rounded.
	neg := x < 0 and: [m > 0].
	s := m printString.
	[s size <= n] whileTrue: [s := '0' , s].
	n > 0 ifTrue: [s := (s copyFrom: 1 to: s size - n) , ',' , (s copyFrom: s size - n + 1 to: s size)].
	^neg ifTrue: ['-' , s] ifFalse: [s]!

cor: c
	"{aci. rgb}: um dos dois é nil"
	c ifNil: [^{nil. nil}].
	(c isInteger and: [c between: 0 and: 256]) ifTrue: [^{c. nil}].
	(c isCollection and: [c isString not and: [c size = 3 and: [c allSatisfy: [:k | k isInteger and: [k between: 0 and: 255]]]]]) ifTrue: [
		^{nil. (c first * 65536) + (c second * 256) + c third}].
	^self erro: 'cor inválida: ' , c printString , ' (use 1 a 255 ou #(r g b))'!

espessura: mm
	"a espessura do AutoCAD mais próxima, em centésimos de mm; 0.10 vira 0,09"
	| v |
	mm ifNil: [^nil].
	v := mm * 100.
	^#(0 5 9 13 15 18 20 25 30 35 40 50 53 60 70 80 90 100 106 120 140 158 200 211) detectMin: [:e | (e - v) abs]!

erro: texto
	^ImperiumErro signal: 'ImperiumDesenho: ' , texto! !

!ImperiumDesenho class methodsFor: 'hachuras'!
arquivoDePadroes
	^(ImperiumWin32 variavel: 'APPDATA') , '\Autodesk\AutoCAD 2025\R25.0\enu\Support\acadiso.pat'!

padrao: nome
	"linhas do padrão, cada uma #(angulo x y dx dy traço...), em mm; lidas do acadiso.pat. ANSI31, ANSI37 e LINE saem mesmo sem o arquivo"
	Padroes ifNil: [self lePadroes].
	^Padroes at: nome asUppercase ifAbsent: [
		self erro: 'padrão de hachura desconhecido: ' , nome , ' (ex.: ANSI31, ANSI37, AR-CONC, DOTS, NET)']!

padroes
	Padroes ifNil: [self lePadroes].
	^Padroes keys asSortedCollection asArray!

lePadroes
	| atual |
	Padroes := Dictionary new.
	Padroes at: 'ANSI31' put: #(#(45 0 0 0 3.175)); at: 'ANSI37' put: #(#(45 0 0 0 3.175) #(135 0 0 0 3.175)); at: 'LINE' put: #(#(0 0 0 0 3.175)).
	self arquivoDePadroes asFileEntry exists ifFalse: [^self].
	(ImperiumArquivo em: self arquivoDePadroes) texto linesDo: [:l0 | | l |
		l := l0 withBlanksTrimmed.
		(l isEmpty or: [l first = $;]) ifFalse: [
			l first = $*
				ifTrue: [
					atual := OrderedCollection new.
					Padroes at: ((l copyFrom: 2 to: l size) findTokens: ',') first withBlanksTrimmed asUppercase put: atual]
				ifFalse: [atual ifNotNil: [
					atual add: ((l findTokens: ', ') collect: [:t | (t first = $. ifTrue: ['0' , t] ifFalse: [(t beginsWith: '-.') ifTrue: ['-0' , (t copyFrom: 2 to: t size)] ifFalse: [t]]) asNumber])]]]]! !

"======================== ImperiumDesenho ========================"!

!ImperiumDesenho methodsFor: 'inicio'!
inicia: u
	(#('m' 'cm' 'mm') includes: u) ifFalse: [^self class erro: 'unidade ' , u printString , ': use m, cm ou mm'].
	unidade := u.
	camadas := OrderedCollection new. tipos := OrderedCollection new. estilos := OrderedCollection new.
	estilosDeCota := OrderedCollection new. blocos := OrderedCollection new. folhas := OrderedCollection new.
	funcoes := Dictionary new. substitui := false.
	self camada: '0' cor: 7.
	self estiloDeTexto: 'ARIAL' fonte: 'arial.ttf'.
	cotaPadrao := ImperiumDesEstiloDeCota new inicia.
	modelo := ImperiumDesEspaco new inicia: self nome: '*Model_Space'! !

!ImperiumDesenho methodsFor: 'camadas e estilos'!
camada: nome cor: cor
	^self camada: nome cor: cor espessura: nil tipo: nil plota: true!

camada: nome cor: cor espessura: mm
	^self camada: nome cor: cor espessura: mm tipo: nil plota: true!

camada: nome cor: cor espessura: mm tipo: tipo
	^self camada: nome cor: cor espessura: mm tipo: tipo plota: true!

camada: nome cor: cor espessura: mm tipo: tipo plota: sim
	"cria ou refaz a camada"
	| c |
	self confereNome: nome.
	tipo ifNotNil: [self tipoDeLinha: tipo].
	c := self achaCamada: nome.
	c ifNil: [c := camadas add: ImperiumDesCamada new].
	c nome: nome cor: (self class cor: cor) espessura: (self class espessura: mm) tipo: tipo plota: sim.
	^c!

confereNome: nome
	(nome isString and: [nome notEmpty and: [(nome includesSubString: '*') not and: [(nome anySatisfy: [:c | '<>/\":;?|,=`' includes: c]) not]]])
		ifFalse: [self class erro: 'nome inválido: ' , nome printString]!

achaCamada: nome
	| k |
	k := nome asLowercase.
	^camadas detect: [:c | c nome asLowercase = k] ifNone: nil!

exigeCamada: nome
	"o nome como foi criado; camada não criada é erro (evita camada por engano de digitação)"
	^((self achaCamada: nome) ifNil: [self class erro: 'camada não criada: ' , nome printString , '. Há: ' , (String streamContents: [:s |
		camadas do: [:c | s nextPutAll: c nome] separatedBy: [s nextPutAll: ', ']])]) nome!

usa: pares
	"camada fixa por função: {#textos->'0.20mm'. #cotas->'0.20mm'. #hachuras->'HACHURA'. #viewports->'VIEWPORTS'. #quadros->'0.30mm'. #titulos->'0.40mm'. #molduras->'0.60mm'}.
	 Sem ela, a função usa a camada corrente do espaço"
	pares do: [:a |
		(#(#textos #cotas #hachuras #viewports #quadros #titulos #molduras) includes: a key asSymbol) ifFalse: [
			^self class erro: 'função desconhecida: ' , a key printString , ' (textos cotas hachuras viewports quadros titulos molduras)'].
		funcoes at: a key asSymbol put: (self exigeCamada: a value)]!

camadaDe: funcao senao: corrente
	^funcao ifNil: [corrente] ifNotNil: [funcoes at: funcao ifAbsent: [corrente]]!

tipoDeLinha: nome
	"garante o tipo: TRACEJADA, OCULTA, TRACO-PONTO e PONTILHADA já têm desenho (mm na folha); outro nome precisa de tipoDeLinha:tracos:"
	| t |
	(#('continuous' 'bylayer' 'byblock') includes: nome asLowercase) ifTrue: [^nil].
	(tipos detect: [:x | x key asLowercase = nome asLowercase] ifNone: nil) ifNotNil: [:x | ^x].
	t := {'TRACEJADA' -> #(3 -1.5). 'OCULTA' -> #(1.5 -0.75). 'TRACO-PONTO' -> #(8 -1.5 1 -1.5). 'PONTILHADA' -> #(0 -1)} detect: [:x | x key = nome asUppercase] ifNone: nil.
	t ifNil: [^self class erro: 'tipo de linha não criado: ' , nome printString , ' (há TRACEJADA, OCULTA, TRACO-PONTO, PONTILHADA; ou tipoDeLinha:tracos:)'].
	^tipos add: nome -> t value!

tipoDeLinha: nome tracos: mm
	"traço positivo, vão negativo, 0 = ponto; em mm da folha"
	self confereNome: nome.
	tipos removeAllSuchThat: [:x | x key asLowercase = nome asLowercase].
	^tipos add: nome -> mm asArray!

estiloDeTexto: nome fonte: arquivoTtf
	"vira o estilo corrente dos espaços criados depois e do modelo"
	| e |
	self confereNome: nome.
	estilos removeAllSuchThat: [:x | x key asLowercase = nome asLowercase].
	e := estilos add: nome -> arquivoTtf.
	modelo ifNotNil: [modelo estiloDeTexto: nome].
	^e!

fonteDe: nomeDoEstilo
	^ImperiumDxfFonte de: (estilos detect: [:x | x key asLowercase = nomeDoEstilo asLowercase]
		ifNone: [self class erro: 'estilo de texto não criado: ' , nomeDoEstilo printString]) value!

cotaPadrao
	"o molde dos estilos COTAn criados sozinhos; mudar antes da primeira cota: d cotaPadrao casas: 3; marca: #seta"
	^cotaPadrao!

estiloDeCota: nome escala: n
	"estilo do modelo para vistas 1:n, com texto de 2,5 mm na folha; já existente é devolvido"
	^self estiloDeCota: nome fator: n * self base!

estiloDeCota: nome fator: f
	| e |
	(estilosDeCota detect: [:x | x nome asLowercase = nome asLowercase] ifNone: nil) ifNotNil: [:x | ^x].
	self confereNome: nome.
	e := cotaPadrao copy nome: nome fator: f asFloat.
	^estilosDeCota add: e! !

!ImperiumDesenho methodsFor: 'espacos'!
modelo
	^modelo!

bloco: nome faz: umBloco
	"bloco em mm (carimbo, símbolo de folha)"
	^self bloco: nome escala: nil faz: umBloco!

bloco: nome escala: n faz: umBloco
	"bloco na unidade do modelo; texto e símbolos em mm da folha para vistas 1:n"
	| b |
	self confereNome: nome.
	(self achaBloco: nome) ifNotNil: [^self class erro: 'bloco já existe: ' , nome].
	b := ImperiumDesEspaco new inicia: self nome: nome.
	n ifNil: [b fatorFixo] ifNotNil: [b escala: n].
	umBloco value: b.
	^blocos add: b!

achaBloco: nome
	^blocos detect: [:b | b nome asLowercase = nome asLowercase] ifNone: nil!

folha: nome formato: f
	"'A0' a 'A4', paisagem"
	^self folha: nome formato: f retrato: false!

folha: nome formato: f retrato: sim
	self confereNome: nome.
	(folhas anySatisfy: [:x | x nome asLowercase = nome asLowercase]) ifTrue: [^self class erro: 'folha já existe: ' , nome].
	^folhas add: (ImperiumDesFolha new inicia: self nome: nome formato: f retrato: sim)!

folha: nome
	^folhas detect: [:x | x nome = nome] ifNone: [self class erro: 'folha não existe: ' , nome printString]! !

!ImperiumDesenho methodsFor: 'consulta'!
base
	"unidade do desenho por mm"
	^unidade = 'm' ifTrue: [0.001] ifFalse: [unidade = 'cm' ifTrue: [0.1] ifFalse: [1.0]]!

unidade
	^unidade!

camadas
	^camadas!

tipos
	^tipos!

estilos
	^estilos!

estilosDeCota
	^estilosDeCota!

blocos
	^blocos!

folhas
	^folhas!

espacos
	^{modelo} , folhas asArray , blocos asArray!

porTipo
	"entidades do modelo e das folhas: {'LINE' -> 12. ...}, maior primeiro"
	^self contaPor: [:e | e tipoDxf]!

porCamada
	^self contaPor: [:e | e camada]!

contaPor: umBloco
	| b |
	b := Bag new.
	{modelo} , folhas asArray do: [:s | s itens do: [:e | b add: (umBloco value: e)]].
	^(b asSet asArray collect: [:k | k -> (b occurrencesOf: k)]) sort: [:x :y | x value > y value or: [x value = y value and: [x key < y key]]]!

printOn: s
	s nextPutAll: 'ImperiumDesenho (' , unidade , '): modelo ' , modelo itens size printString , ' entidades, ' , folhas size printString , ' folhas, '
		, camadas size printString , ' camadas, ' , blocos size printString , ' blocos'! !

!ImperiumDesenho methodsFor: 'conferencia'!
confere
	"ImperiumTabela com o que costuma dar errado numa prancha: texto sobre texto, texto sobre linha, fora da moldura, viewport cortando desenho, texto de cabeça para baixo. Vazia = nada achado"
	^ImperiumDesConfere new rode: self! !

!ImperiumDesenho methodsFor: 'gravacao'!
substitui
	"permite regravar os arquivos de saída; sem isso, arquivo existente é erro"
	substitui := true!

permiteAcervo
	"libera gravar nas pastas protegidas (IMPERIUM_PROTEGIDOS)"
	permiteAcervo := true!

texto
	"o DXF inteiro (R2018), em texto"
	^ImperiumDesEscritor new escreve: self!

dxf: caminho
	"grava o DXF direto pelo Smalltalk"
	| t |
	self livre: caminho.
	t := Time millisecondsToRun: [(ImperiumArquivo em: caminho) gravar: self texto substituindo: substitui].
	^self feito: caminho em: t!

dwg: caminho
	"DWG R2018 gravado pelo AutoCAD (accoreconsole abre o DXF): leva a marca 'Trusted DWG', cuja falta faz o AutoCAD e o Civil 3D perguntarem
	 'Foreign DWG File' ao abrir. Sem o accoreconsole no computador, sai pelo ODA"
	| t |
	ImperiumAccore executavel asFileEntry exists ifFalse: [^self dwgPeloOda: caminho].
	self livre: caminho.
	t := Time millisecondsToRun: [self emTemporaria: [:p | self levaDwgAutodesk: caminho por: p]].
	^self feito: caminho em: t!

dwgPeloOda: caminho
	"DWG R2018 pelo ODA File Converter, com auditoria: mais rápido, para arquivo de trabalho. O AutoCAD e o Civil 3D perguntam 'Foreign DWG File'
	 ao abrir, e regravar depois não devolve a marca"
	| t |
	self livre: caminho.
	t := Time millisecondsToRun: [self emTemporaria: [:p | self levaDwg: caminho por: p]].
	^self feito: caminho em: t!

pdf: caminhos
	"um caminho ou uma lista. Com * no nome: um PDF por folha (* = nome da folha). Sem *: um PDF único com todas as folhas"
	^self pdf: caminhos folhas: (folhas collect: [:f | f nome])!

pdf: caminhos folhas: nomes
	| lista t |
	nomes isEmpty ifTrue: [^self class erro: 'não há folha para plotar'].
	lista := caminhos isString ifTrue: [{caminhos}] ifFalse: [caminhos asArray].
	lista do: [:c | (c includes: $*) ifTrue: [nomes do: [:n | self livre: (c copyReplaceAll: '*' with: n)]] ifFalse: [self livre: c]].
	t := Time millisecondsToRun: [self emTemporaria: [:p | | dwg pdfs |
		dwg := p , '\desenho.dwg'.
		self levaDwg: dwg por: p.
		pdfs := ImperiumDesPlota dwg: dwg folhas: nomes pasta: p.
		lista do: [:c |
			(c includes: $*)
				ifTrue: [nomes with: pdfs do: [:n :f | self copia: f para: (c copyReplaceAll: '*' with: n)]]
				ifFalse: [self copia: (pdfs size = 1 ifTrue: [pdfs first] ifFalse: [ImperiumDesPlota une: pdfs em: p , '\_todas.pdf']) para: c]]]].
	^self feito: (lista inject: '' into: [:a :c | a isEmpty ifTrue: [c] ifFalse: [a , ', ' , c]]) em: t! !

!ImperiumDesenho methodsFor: 'gravacao interna'!
feito: caminho em: ms
	ultimoTempo := ms.
	^caminho , ' (' , (self class numero: ms / 1000 casas: 2) , ' s)'!

livre: caminho
	(permiteAcervo ~~ true and: [ImperiumOda protegido: caminho]) ifTrue: [
		^self class erro: 'RECUSADO: ' , caminho , ' está numa pasta protegida. Grave em outra pasta, ou use d permiteAcervo']. 
	(substitui not and: [caminho asFileEntry exists]) ifTrue: [
		^self class erro: 'já existe, nada gravado: ' , caminho , ' (para regravar: d substitui)']!

copia: de para: para
	(ImperiumArquivo em: para) existe
		ifTrue: [ImperiumOda leva: de para: para]
		ifFalse: [ImperiumOda pastaDe: para. (ImperiumOda pastaDe: para) asDirectoryEntry assureExistence. ImperiumAccoreWin copia: de para: para]!

levaDwg: caminho por: pasta
	"DXF na pasta temporária, ODA, e o DWG no destino"
	| nome r saida |
	nome := ImperiumOda semExtensao: (ImperiumOda nomeDe: caminho).
	(pasta , '\oda') asDirectoryEntry assureExistence.
	(ImperiumArquivo em: pasta , '\' , nome , '.dxf') gravar: self texto.
	r := ImperiumOda converter: pasta , '\' , nome , '.dxf' para: 'dwg' saida: pasta , '\oda' versao: 'ACAD2018' audit: true substituir: false permitirAcervo: false.
	saida := pasta , '\oda\' , nome , '.dwg'.
	saida asFileEntry exists ifFalse: [^self class erro: 'o ODA não gerou o DWG: ' , (r texto: 3)].
	self copia: saida para: caminho.
	^caminho!

levaDwgAutodesk: caminho por: pasta
	"DXF na pasta temporária, SAVEAS do accoreconsole, e o DWG no destino. Tem de partir do DXF: o DWG que já passou pelo ODA não recebe a marca"
	| de saida r |
	de := pasta , '\desenho.dxf'. saida := pasta , '\autodesk.dwg'.
	(ImperiumArquivo em: de) gravar: self texto.
	r := ImperiumAccore rodaCopia: de linhas: ImperiumAccore cabecalho , {'(command "_.SAVEAS" "2018" ' , (ImperiumLisp caminho: saida) , ')'} , ImperiumAccore rodape tempo: 180 produto: nil.
	(saida asFileEntry exists and: [saida asFileEntry fileSize > 0]) ifFalse: [
		^self class erro: 'o accoreconsole não gravou o DWG: ' , (r motivo ifNil: [ImperiumTexto corta: (r erros inject: '' into: [:a :b | a , b asString , ' ']) em: 300]) , ' (reserva: d dwgPeloOda:)'].
	self copia: saida para: caminho.
	^caminho!

emTemporaria: umBloco
	| p |
	p := (ImperiumWin32 variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_cad\desenho\' , ImperiumWin32 idDoProcessoAtual printString , '_' , Time primHighResClock printString.
	p asDirectoryEntry assureExistence.
	^[umBloco value: p] ensure: [[p asDirectoryEntry recursiveDelete] on: Error do: [:e | e return: nil]]! !

"======================== ImperiumDesCamada ========================"!

!ImperiumDesCamada methodsFor: 'acesso'!
nome: n cor: c espessura: e tipo: t plota: p
	nome := n. cor := c. espessura := e. tipo := t. plota := p!

nome
	^nome!

aci
	^cor first ifNil: [7]!

rgb
	^cor second!

espessura
	^espessura ifNil: [-3]!

tipo
	^tipo ifNil: ['Continuous']!

plota
	^plota!

printOn: s
	s nextPutAll: 'ImperiumDesCamada ' , nome , ' (cor ' , self aci printString , ', ' , (espessura ifNil: ['padrão'] ifNotNil: [(ImperiumDesenho numero: espessura / 100 casas: 2) , ' mm']) , ', ' , self tipo , (plota ifTrue: [''] ifFalse: [', não plota']) , ')'! !

"======================== ImperiumDesEstiloDeCota ========================"!

!ImperiumDesEstiloDeCota methodsFor: 'acesso'!
inicia
	texto := 2.5. marca := #traco. tamanho := 2.0. afastamento := 1.0. passagem := 1.0. folga := 0.5.
	casas := 2. casasDoAngulo := 0. fatorDeMedida := 1.0. prefixo := ''. sufixo := ''!

nome: n fator: f
	nome := n. fator := f!

nome
	^nome! 

fator
	^fator!

texto
	^texto! 

texto: mm
	texto := mm! 

marca
	^marca!

marca: m
	(#(#traco #obliquo #seta #ponto) includes: m) ifFalse: [^ImperiumDesenho erro: 'marca de cota: ' , m printString , ' (traco obliquo seta ponto)'].
	marca := m!

blocoDaMarca
	^(Dictionary newFrom: {#traco -> 'ArchTick'. #obliquo -> 'Oblique'. #seta -> ''. #ponto -> 'DotSmall'}) at: marca!

tamanho
	^tamanho!

tamanho: mm
	tamanho := mm!

invasao
	"mm que o traço oblíquo avança para dentro do vão, do lado em que ele sobe, na altura do número"
	^((marca = #traco or: [marca = #obliquo]) and: [folga < (tamanho / 2)])
		ifTrue: [tamanho / 2 + (marca = #traco ifTrue: [0.1] ifFalse: [0])] ifFalse: [0]!

afastamento
	^afastamento!

afastamento: mm
	"do ponto medido ao começo da linha de chamada"
	afastamento := mm!

passagem
	^passagem!

passagem: mm
	"quanto a linha de chamada passa da linha de cota"
	passagem := mm!

folga
	^folga!

folga: mm
	folga := mm!

casas
	^casas!

casas: n
	casas := n!

casasDoAngulo
	^casasDoAngulo!

casasDoAngulo: n
	casasDoAngulo := n!

fatorDeMedida
	^fatorDeMedida!

fatorDeMedida: f
	fatorDeMedida := f asFloat!

chamadaFixa
	^chamadaFixa!

chamadaFixa: mm
	chamadaFixa := mm!

prefixo
	^prefixo!

sufixo
	^sufixo!

prefixo: a sufixo: b
	prefixo := a. sufixo := b!

estiloDeTexto
	^estiloDeTexto!

estiloDeTexto: n
	estiloDeTexto := n!

printOn: s
	s nextPutAll: 'ImperiumDesEstiloDeCota ' , (nome ifNil: ['(molde)']) , ' (texto ' , texto printString , ' mm, ' , marca , ', ' , casas printString , ' casas)'! !

"======================== ImperiumDesVista ========================"!

!ImperiumDesVista methodsFor: 'acesso'!
caixa: c escala: e fator: f
	caixa := c. escala := e. fator := f!

caixa
	^caixa!

escala
	^escala!

larguraMm
	^caixa third - caixa first / fator!

alturaMm
	^caixa fourth - caixa second / fator!

centro
	^caixa first + caixa third / 2 @ (caixa second + caixa fourth / 2)!

printOn: s
	s nextPutAll: 'ImperiumDesVista 1:' , escala printString , ', ' , (ImperiumDesenho numero: self larguraMm casas: 1) , ' x ' , (ImperiumDesenho numero: self alturaMm casas: 1) , ' mm na folha'! !

"======================== ImperiumDesRegiao ========================"!

!ImperiumDesRegiao methodsFor: 'montagem'!
mais: ret
	"soma um retângulo ou uma lista de retângulos"
	^self passo: ret soma: true!

menos: ret
	^self passo: ret soma: false!

passo: ret soma: sim
	passos ifNil: [passos := OrderedCollection new].
	lacos := nil.
	((ret isKindOf: Rectangle) or: [ImperiumDesenho ehCaixa: ret])
		ifTrue: [passos add: {(ImperiumDesenho caixa: ret) collect: [:n | (n * 1000000) rounded]. sim}]
		ifFalse: [ret do: [:r | self passo: r soma: sim]]!

contornos
	"lista de contornos (listas de pontos): os de fora em sentido anti-horário, os furos em sentido horário"
	^lacos ifNil: [lacos := self monta]!

area
	^self contornos inject: 0 into: [:t :c | t + (self areaDe: c)]!

areaDe: c
	| s |
	s := 0.
	c withIndexDo: [:p :i | | q | q := c at: i \\ c size + 1. s := s + ((p x * q y) - (q x * p y))].
	^s / 2!

monta
	| xs ys nx ny cheio arestas saida usa |
	passos isNil ifTrue: [^#()].
	xs := (passos inject: Set new into: [:s :p | s add: p first first; add: p first third; yourself]) asSortedCollection asArray.
	ys := (passos inject: Set new into: [:s :p | s add: p first second; add: p first fourth; yourself]) asSortedCollection asArray.
	nx := xs size - 1. ny := ys size - 1.
	cheio := Array new: nx * ny withAll: false.
	passos do: [:p | | r |
		r := p first.
		1 to: ny do: [:j | ((ys at: j) >= r second and: [(ys at: j + 1) <= r fourth]) ifTrue: [
			1 to: nx do: [:i | ((xs at: i) >= r first and: [(xs at: i + 1) <= r third]) ifTrue: [cheio at: j - 1 * nx + i put: p second]]]]].
	usa := [:i :j | (i between: 1 and: nx) and: [(j between: 1 and: ny) and: [cheio at: j - 1 * nx + i]]].
	"arestas orientadas com o cheio à esquerda: começo -> fins"
	arestas := Dictionary new.
	1 to: ny do: [:j | 1 to: nx do: [:i | (usa value: i value: j) ifTrue: [
		(usa value: i value: j - 1) ifFalse: [self liga: i @ j a: i + 1 @ j em: arestas].
		(usa value: i + 1 value: j) ifFalse: [self liga: i + 1 @ j a: i + 1 @ (j + 1) em: arestas].
		(usa value: i value: j + 1) ifFalse: [self liga: i + 1 @ (j + 1) a: i @ (j + 1) em: arestas].
		(usa value: i - 1 value: j) ifFalse: [self liga: i @ (j + 1) a: i @ j em: arestas]]]].
	saida := OrderedCollection new.
	[arestas isEmpty] whileFalse: [ | ini p dir volta |
		ini := arestas keys inject: nil into: [:a :b | (a isNil or: [b y < a y or: [b y = a y and: [b x < a x]]]) ifTrue: [b] ifFalse: [a]].
		p := ini. dir := nil. volta := OrderedCollection new.
		[ | fins q d |
			fins := arestas at: p.
			q := (dir isNil or: [fins size = 1]) ifTrue: [fins first] ifFalse: [
				fins detect: [:f | (dir x * (f - p) y) - (dir y * (f - p) x) > 0] ifNone: [fins first]].
			fins remove: q. fins isEmpty ifTrue: [arestas removeKey: p].
			d := q - p.
			d = dir ifFalse: [volta add: p].
			dir := d. p := q.
			p = ini] whileFalse.
		(volta size > 2 and: [ | a b c | a := volta last. b := volta first. c := volta second. ((b - a) x * (c - b) y) - ((b - a) y * (c - b) x) = 0]) ifTrue: [volta removeFirst].
		saida add: (volta asArray collect: [:v | (xs at: v x) / 1000000.0 @ ((ys at: v y) / 1000000.0)])].
	^saida asArray!

liga: a a: b em: arestas
	(arestas at: a ifAbsentPut: [OrderedCollection new]) add: b!

printOn: s
	s nextPutAll: 'ImperiumDesRegiao: ' , self contornos size printString , ' contornos, área ' , (ImperiumDesenho numero: self area casas: 4)! !
