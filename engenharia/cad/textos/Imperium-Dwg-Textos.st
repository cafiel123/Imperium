'Imperium-Dwg-Textos: textos, atributos e cotas de um ou vários DWG/DXF, com busca, e leitura de quadro desenhado (dwg_textos.py em Smalltalk). Só leitura; usa o leitor do módulo dxf. 26/12/2026.'!

Object subclass: #ImperiumDwgTextos
	instanceVariableNames: 'arquivos desenho busca soCotas espaco camadas janela comBlocos itens falhas'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!
ImperiumDwgTextos comment: 'ImperiumDwgTextos em: ''C:\x\*.dwg'' (caminho, lista ou curinga). Opções, cada uma devolve o próprio objeto: busca: soCotas espaco: camadas: janela: comBlocos. Depois: itens (ImperiumTabela), textos, sobrescritas, quadro: tolerancia, resumo, gravaEm: pasta.'!

!ImperiumDwgTextos class methodsFor: 'criacao'!
em: arquivos
	"um caminho ou uma lista, com * e ? no nome"
	^self new setArquivos: (ImperiumOda expande: (arquivos isString ifTrue: [{arquivos}] ifFalse: [arquivos])) desenho: nil! !

!ImperiumDwgTextos class methodsFor: 'criacao'!
em: arquivos busca: umPadrao
	^(self em: arquivos) busca: umPadrao! !

!ImperiumDwgTextos class methodsFor: 'criacao'!
doDesenho: umImpDxf
	"de um desenho já aberto, sem ler de novo"
	^self new setArquivos: {umImpDxf caminho ifNil: ['(sem arquivo)']} desenho: umImpDxf! !

!ImperiumDwgTextos class methodsFor: 'apoio'!
tipos
	^#('TEXT' 'MTEXT' 'ATTRIB' 'MULTILEADER' 'DIMENSION' 'ARC_DIMENSION' 'LARGE_RADIAL_DIMENSION')! !

!ImperiumDwgTextos class methodsFor: 'apoio'!
colunas
	^#('arquivo' 'espaco' 'camada' 'tipo' 'handle' 'bloco' 'x' 'y' 'altura' 'rotacao' 'texto' 'medida' 'sobrescrita')! !

!ImperiumDwgTextos class methodsFor: 'apoio'!
numero: v algarismos: n
	"o :.ng do Python: n algarismos significativos, sem zeros à direita, com expoente se passar de n casas"
	| x e m t s |
	v = 0 ifTrue: [^'0'].
	x := v abs asTrueFraction. e := v abs asFloat log floor.
	m := ImperiumDxfCsv inteiroPar: x * (10 raisedTo: n - 1 - e).
	m < (10 raisedTo: n - 1) ifTrue: [e := e - 1. m := ImperiumDxfCsv inteiroPar: x * (10 raisedTo: n - 1 - e)].
	m >= (10 raisedTo: n) ifTrue: [e := e + 1. m := ImperiumDxfCsv inteiroPar: x * (10 raisedTo: n - 1 - e)].
	t := m printString.
	(e < -4 or: [e >= n])
		ifTrue: [
			[t size > 1 and: [t last = $0]] whileTrue: [t := t copyFrom: 1 to: t size - 1].
			s := e abs printString. s size < 2 ifTrue: [s := '0' , s].
			t := (t copyFrom: 1 to: 1) , (t size > 1 ifTrue: ['.' , (t copyFrom: 2 to: t size)] ifFalse: ['']) , 'e' , (e < 0 ifTrue: ['-'] ifFalse: ['+']) , s]
		ifFalse: [
			e < 0 ifTrue: [e negated timesRepeat: [t := '0' , t]. e := 0].
			e + 1 < t size ifTrue: [
				t := (t copyFrom: 1 to: e + 1) , '.' , (t copyFrom: e + 2 to: t size).
				[t last = $0] whileTrue: [t := t copyFrom: 1 to: t size - 1].
				t last = $. ifTrue: [t := t copyFrom: 1 to: t size - 1]]].
	^v < 0 ifTrue: ['-' , t] ifFalse: [t]! !

!ImperiumDwgTextos methodsFor: 'criacao'!
setArquivos: lista desenho: d
	arquivos := lista. desenho := d. soCotas := false. comBlocos := false. espaco := '*'! !

"---------------- opções"!

!ImperiumDwgTextos methodsFor: 'opcoes'!
busca: umPadrao
	"só o texto que casa com a expressão regular, sem diferenciar maiúsculas nem acentos; nil tira"
	itens := nil.
	busca := umPadrao ifNotNil: [ImperiumDwgTextosPadrao semAcentoDe: umPadrao]! !

!ImperiumDwgTextos methodsFor: 'opcoes'!
soCotas
	itens := nil. soCotas := true! !

!ImperiumDwgTextos methodsFor: 'opcoes'!
espaco: umNome
	"'Model', o nome do layout ou '*' (padrão: todos)"
	itens := nil. espaco := umNome! !

!ImperiumDwgTextos methodsFor: 'opcoes'!
camadas: umPadrao
	"expressão regular no nome da camada, sem diferenciar maiúsculas"
	itens := nil.
	camadas := umPadrao ifNotNil: [ImperiumDwgTextosPadrao de: umPadrao]! !

!ImperiumDwgTextos methodsFor: 'opcoes'!
janela: umaJanela
	"'x1,y1,x2,y2' ou {x1. y1. x2. y2}"
	itens := nil.
	janela := (umaJanela isNil or: [umaJanela isString])
		ifTrue: [ImperiumDxfGeo janela: umaJanela]
		ifFalse: [{umaJanela first min: umaJanela third. umaJanela second min: umaJanela fourth. umaJanela first max: umaJanela third. umaJanela second max: umaJanela fourth}]! !

!ImperiumDwgTextos methodsFor: 'opcoes'!
comBlocos
	"entra um nível nos blocos inseridos, com a posição no desenho"
	itens := nil. comBlocos := true! !

"---------------- leitura"!

!ImperiumDwgTextos methodsFor: 'leitura'!
le
	"arquivo que não abre vai para falhas e a leitura segue; sendo um só, o erro sai na hora"
	itens := OrderedCollection new. falhas := OrderedCollection new.
	arquivos do: [:a |
		[self leDesenho: (desenho ifNil: [ImperiumDwg abrir: a]) nome: (ImperiumOda nomeDe: a)]
			on: ImperiumErro do: [:e |
				arquivos size = 1 ifTrue: [itens := nil. e pass].
				falhas add: {ImperiumOda nomeDe: a. e messageText}]].
	itens := itens asArray! !

!ImperiumDwgTextos methodsFor: 'leitura'!
leDesenho: d nome: nome
	(d espacos: espaco) do: [:par |
		par value do: [:e | | t |
			t := e tipo.
			(self class tipos includes: t) ifTrue: [self junta: e tipo: t de: nome espaco: par key bloco: ''].
			t = 'INSERT' ifTrue: [
				soCotas ifFalse: [e atributos do: [:a | self junta: a tipo: 'ATTRIB' de: nome espaco: par key bloco: e nome]].
				comBlocos ifTrue: [e explode do: [:v |
					(self class tipos includes: v tipo) ifTrue: [self junta: v tipo: v tipo de: nome espaco: par key bloco: e nome]]]]]]! !

!ImperiumDwgTextos methodsFor: 'leitura'!
junta: e tipo: t de: nome espaco: esp bloco: bloco
	| cota lay p txt giro |
	cota := t includesSubString: 'DIMENSION'.
	(soCotas and: [cota not]) ifTrue: [^self].
	lay := e camada.
	(camadas notNil and: [(camadas casaEm: lay) not]) ifTrue: [^self].
	p := (cota ifTrue: [e pontoDoTexto] ifFalse: [e insercao]) ifNil: [{0.0. 0.0. 0.0}].
	(ImperiumDxfGeo ponto: p dentroDe: janela) ifFalse: [^self].
	txt := e texto.
	(busca notNil and: [(busca casaEm: (ImperiumDxfTexto semAcento: txt)) not]) ifTrue: [^self].
	giro := t = 'MULTILEADER' ifTrue: [0] ifFalse: [e rotacao].
	"sem ângulo gravado sai o inteiro 0, como no Python"
	(giro = 0 and: [(e em: (cota ifTrue: [53] ifFalse: [50])) isNil]) ifTrue: [giro := 0].
	itens add: {nome. esp. lay. t. (e pai notNil ifTrue: [nil] ifFalse: [e handle]). bloco.
		ImperiumDxfCsv arredonda: p first casas: 4. ImperiumDxfCsv arredonda: p second casas: 4.
		cota ifTrue: [nil] ifFalse: [e altura].
		ImperiumDxfCsv arredonda: giro casas: 2. txt.
		cota ifTrue: [e medida] ifFalse: [nil]. cota ifTrue: [e sobrescrita] ifFalse: ['']}! !

"---------------- resultado"!

!ImperiumDwgTextos methodsFor: 'resultado'!
linhas
	itens ifNil: [self le].
	^itens! !

!ImperiumDwgTextos methodsFor: 'resultado'!
itens
	"um por texto, atributo ou cota: arquivo, espaço, camada, tipo, handle, bloco, x, y, altura, rotação, texto, medida, sobrescrita"
	^ImperiumTabela colunas: self class colunas linhas: self linhas! !

!ImperiumDwgTextos methodsFor: 'resultado'!
size
	^self linhas size! !

!ImperiumDwgTextos methodsFor: 'resultado'!
textos
	^self linhas collect: [:l | l at: 11]! !

!ImperiumDwgTextos methodsFor: 'resultado'!
sobrescritas
	"cotas com o texto digitado por cima da medida"
	^ImperiumTabela colunas: self class colunas linhas: (self linhas select: [:l | l last == true])! !

!ImperiumDwgTextos methodsFor: 'resultado'!
arquivos
	^arquivos asArray! !

!ImperiumDwgTextos methodsFor: 'resultado'!
falhas
	"arquivos que não abriram: nome e motivo"
	self linhas.
	^ImperiumTabela colunas: #('arquivo' 'motivo') linhas: falhas! !

!ImperiumDwgTextos methodsFor: 'resultado'!
quadroCru: tolerancia
	"linhas de tamanho variável: arquivo, espaço, y, textos da esquerda para a direita"
	| grupos |
	grupos := OrderedCollection new.
	(self linhas sorted: [:a :b |
		a first < b first or: [a first = b first and: [a second < b second or: [a second = b second and: [
			(a at: 8) > (b at: 8) or: [(a at: 8) = (b at: 8) and: [(a at: 7) <= (b at: 7)]]]]]]]) do: [:l | | g |
				g := grupos isEmpty ifTrue: [nil] ifFalse: [grupos last].
				(g notNil and: [g first = l first and: [g second = l second and: [(g third - (l at: 8)) abs <= tolerancia]]])
					ifTrue: [g fourth add: l]
					ifFalse: [grupos add: {l first. l second. l at: 8. OrderedCollection with: l}]].
	^(grupos collect: [:g |
		{g first. g second. ImperiumDxfCsv arredonda: g third casas: 3} , ((g fourth asArray sorted: [:a :b | (a at: 7) <= (b at: 7)]) collect: [:l | l at: 11])]) asArray! !

!ImperiumDwgTextos methodsFor: 'resultado'!
colunasDoQuadro: cru
	^#('arquivo' 'espaco' 'y') , ((1 to: (cru inject: 3 into: [:m :l | m max: l size]) - 3) collect: [:i | 'col' , i printString])! !

!ImperiumDwgTextos methodsFor: 'resultado'!
quadro: tolerancia
	"quadro ou tabela desenhada: textos de mesmo y (com a tolerância, na unidade do desenho) numa linha. Combine com janela:"
	| cru cols |
	cru := self quadroCru: tolerancia. cols := self colunasDoQuadro: cru.
	^ImperiumTabela colunas: cols linhas: (cru collect: [:l | l , (Array new: cols size - l size withAll: '')])! !

"---------------- saída"!

!ImperiumDwgTextos methodsFor: 'saida'!
coluna: umTexto de: n
	"n caracteres: corta ou completa com espaço"
	^umTexto size >= n ifTrue: [umTexto copyFrom: 1 to: n] ifFalse: [umTexto , (String new: n - umTexto size withAll: Character space)]! !

!ImperiumDwgTextos methodsFor: 'saida'!
rodape
	| k |
	k := self sobrescritas size.
	^String streamContents: [:s |
		s print: self size; nextPutAll: ' itens em '; print: arquivos size; nextPutAll: ' arquivo(s)'.
		k > 0 ifTrue: [s nextPutAll: ' | '; print: k; nextPutAll: ' cota(s) com texto sobrescrito'].
		falhas isEmpty ifFalse: [s nextPutAll: ' | '; print: falhas size; nextPutAll: ' arquivo(s) não abriram']]! !

!ImperiumDwgTextos methodsFor: 'saida'!
resumo
	"a tela do dwg_textos.py: até 60 itens, um por linha, e o total"
	^self resumo: 60! !

!ImperiumDwgTextos methodsFor: 'saida'!
resumo: maximo
	^String streamContents: [:s |
		(self linhas first: (self size min: maximo)) do: [:l |
			s nextPutAll: (self coluna: l first de: 35); space; nextPutAll: (self coluna: l second de: 14); space; nextPutAll: (self coluna: l third de: 18); space;
				nextPutAll: (self coluna: l fourth de: 6); nextPutAll: ' ('; nextPutAll: (ImperiumDxfCsv decimal: (l at: 7) casas: 2); nextPutAll: ', '; nextPutAll: (ImperiumDxfCsv decimal: (l at: 8) casas: 2);
				nextPutAll: ')  '; nextPutAll: ((l at: 11) size > 70 ifTrue: [(l at: 11) first: 70] ifFalse: [l at: 11]).
			(l at: 12) ifNotNil: [:m |
				s nextPutAll: '  [medida '; nextPutAll: (self class numero: m algarismos: 4). l last == true ifTrue: [s nextPutAll: ' SOBRESCRITA']. s nextPut: $]].
			s newLine].
		self size > maximo ifTrue: [s nextPutAll: '... +'; print: self size - maximo; nextPutAll: ' (ver CSV)'; newLine].
		s nextPutAll: self rodape]! !

!ImperiumDwgTextos methodsFor: 'saida'!
resumoDoQuadro: tolerancia
	"a tela do dwg_textos.py com --linhas: até 80 linhas, células separadas por |"
	| cru |
	cru := self quadroCru: tolerancia.
	^String streamContents: [:s |
		(cru first: (cru size min: 80)) do: [:l | (l copyFrom: 4 to: l size) do: [:c | s nextPutAll: c] separatedBy: [s nextPutAll: ' | ']. s newLine].
		s print: cru size; nextPutAll: ' linhas de tabela']! !

!ImperiumDwgTextos methodsFor: 'saida'!
gravaEm: umaPasta
	^self gravaEm: umaPasta quadro: nil substituindo: false! !

!ImperiumDwgTextos methodsFor: 'saida'!
gravaEm: umaPasta quadro: tolerancia substituindo: sub
	"<nome>_textos.csv e .json (varios_… com mais de um arquivo; …_busca_… com busca) e, com tolerancia, <nome>_tabela.csv.
	 umaPasta nil = pasta de trabalho\textos. Recusa o acervo e, sem substituindo: true, arquivo que já existe. Devolve os caminhos"
	| base nomes cru |
	base := (ImperiumOda pastaSaida: 'textos' saida: umaPasta permitirAcervo: false) , '\'
		, (arquivos size = 1 ifTrue: [ImperiumOda semExtensao: (ImperiumOda nomeDe: arquivos first)] ifFalse: ['varios'])
		, (busca isNil ifTrue: [''] ifFalse: ['_busca']).
	nomes := {base , '_textos.csv'. base , '_textos.json'} , (tolerancia isNil ifTrue: [#()] ifFalse: [{base , '_tabela.csv'}]).
	nomes do: [:n |
		ImperiumOda checaSaida: n entradas: #() permitirAcervo: false.
		(sub ~~ true and: [n asFileEntry exists]) ifTrue: [ImperiumErro signal: 'ImperiumDwgTextos: já existe ' , n , ' (use substituindo: true)']].
	ImperiumDxfCsv gravar: nomes first cabecalho: self class colunas linhas: self linhas casas: 4 substituindo: sub permitirAcervo: false.
	(ImperiumArquivo em: nomes second) gravar: (ImperiumJson escreverIndentado: self registros) substituindo: sub.
	tolerancia ifNotNil: [
		cru := self quadroCru: tolerancia.
		ImperiumDxfCsv gravar: nomes third cabecalho: (self colunasDoQuadro: cru) linhas: cru casas: 3 substituindo: sub permitirAcervo: false].
	^nomes! !

!ImperiumDwgTextos methodsFor: 'saida'!
registros
	"um dicionário por item, com os nomes de campo do textos.json do Python"
	^self linhas collect: [:l | | d |
		d := OrderedDictionary new.
		self class colunas with: l do: [:c :v | d at: c put: v].
		d]! !

!ImperiumDwgTextos methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'ImperiumDwgTextos '; nextPutAll: self rodape.
	self linhas isEmpty ifTrue: [^self].
	aStream nextPutAll: ': '.
	((ImperiumDxfLista new addAll: self linhas; yourself) contaPor: [:l | l fourth]) do: [:a | aStream nextPutAll: a key; space; print: a value] separatedBy: [aStream nextPutAll: ', ']! !
