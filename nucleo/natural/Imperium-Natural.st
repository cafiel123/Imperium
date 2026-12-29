'Imperium-Natural (agente N, 25/12/2026): fala natural no Imperium. Frase -> memoria de frases -> ImperiumFrase (se houver) -> IA de fora (claude -p) -> validador -> executa (leitura) ou pede confirmacao (escrita).'!

Object subclass: #ImperiumCatalogo
	instanceVariableNames: 'entradas avisos assinatura permitidas'
	classVariableNames: 'Atual Extras'
	poolDictionaries: ''
	category: 'Imperium-Natural'!

Object subclass: #ImperiumVeredito
	instanceVariableNames: 'aprovado escrita motivos acoes codigo'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Natural'!

Object subclass: #ImperiumValidador
	instanceVariableNames: 'catalogo motivos acoes escrita receptores recebem naoDeclaradas'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Natural'!

Object subclass: #ImperiumMemoriaDeFrases
	instanceVariableNames: 'arquivo frases aviso'
	classVariableNames: 'Acentos'
	poolDictionaries: ''
	category: 'Imperium-Natural'!

Object subclass: #ImperiumIA
	instanceVariableNames: 'ultimaMedida limite'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Natural'!

ImperiumIA subclass: #ImperiumIAClaudeCLI
	instanceVariableNames: 'modelo executavel pasta esforco semTrafego'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Natural'!

ImperiumIA subclass: #ImperiumIARoteiro
	instanceVariableNames: 'respostas chamadas'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Natural'!

Object subclass: #ImperiumRespostaNatural
	instanceVariableNames: 'tipo valor codigo origem ms id acoes motivo medidas frase corte mostraOrigem'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Natural'!

Object subclass: #ImperiumNatural
	instanceVariableNames: 'memoria ia pendentes contador corte limiteLeitura limiteEscrita tentativas mostraOrigem ultima seletorDaFrase validade anonimiza ultimoPedido'
	classVariableNames: 'Padrao'
	poolDictionaries: ''
	category: 'Imperium-Natural'!

!ImperiumCatalogo commentStamp: 'agN 25/Dec/2026' prior: 0!
Catalogo unico do que a fala natural pode usar: para cada objeto, classe, seletores, uma linha de descricao e a marca leitura ou escrita.
Gera o cartao que vai no pedido a IA (cartao) e responde ao validador (marcaDe:naClasse:, classesPermitidas).
Como um pacote se registra: metodo de classe impCatalogo, devolvendo um Array literal:
	^#('Uma linha do que e.'
		(classe 'em:' leitura 'abre a pasta')
		(instancia 'arquivos' leitura 'lista')
		(instancia 'apaga' escrita 'apaga o arquivo'))
Ou, sem mexer na classe: ImperiumCatalogo registra: #Classe com: aquele Array.
O catalogo se refaz sozinho quando entram classes novas; ImperiumCatalogo recarrega forca.!

!ImperiumValidador commentStamp: 'agN 25/Dec/2026' prior: 0!
Analisa o codigo pela arvore do compilador do Cuis, sem executar. Passam so envios a classes e seletores do catalogo, mais o basico (literais, colecoes, texto, aritmetica).
Devolve um ImperiumVeredito: aprovado, escrita (precisa de confirmacao), motivos da recusa e as acoes de escrita.!

!ImperiumMemoriaDeFrases commentStamp: 'agN 25/Dec/2026' prior: 0!
Memoria de frases aprendidas: frase normalizada (minusculas, sem acento) -> codigo. Caminhos, textos entre aspas e numeros viram parametros (#1, #2): a mesma frase com outra pasta ou outro numero sai da memoria sem IA.
Arquivo JSON pequeno e legivel, UTF-8, gravado por cima com conferencia de tamanho.!

!ImperiumIA commentStamp: 'agN 25/Dec/2026' prior: 0!
Motor de IA trocavel (abstrato). Um motor so implementa compila: frase comCatalogo: cartao -> codigo Smalltalk (String) ou nil, e deixa ultimaMedida (Dictionary: segundos, tokens, erro).
Para trocar: ImperiumNatural ia: MeuMotor new. Motor por chave de API: ainda nao implementado (subclasse de ImperiumIA com o mesmo metodo).!

!ImperiumIAClaudeCLI commentStamp: 'agN 25/Dec/2026' prior: 0!
Motor pelo Claude Code sem tela (claude -p), com a assinatura do usuario, pela ponte de processos (ImperiumProcesso).
Pasta de trabalho neutra e vazia, prompt de sistema curto, nenhuma ferramenta, nenhum servidor MCP, --safe-mode (sem hooks, CLAUDE.md, skills), uma volta, saida JSON com contagem de tokens.!

!ImperiumNatural commentStamp: 'agN 25/Dec/2026' prior: 0!
Entrada unica da fala natural.
	ImperiumNatural diga: 'quantos arquivos pdf ha em ''C:\pasta'''.
	ImperiumNatural respondeTexto: umTexto.      "String pronta para a rota /diga"
	ImperiumNatural confirma: 'c1'.   ImperiumNatural cancela: 'c1'.   ImperiumNatural pendentes.
	ImperiumNatural esquece: 'frase'.   ImperiumNatural frases.   ImperiumNatural ia: (ImperiumIAClaudeCLI modelo: 'sonnet').
Caminho: memoria de frases -> ImperiumFrase impNatural: (se existir) -> IA de fora. Leitura roda; escrita volta pedido de confirmacao; codigo reprovado volta recusa.!

!ImperiumCatalogo class methodsFor: 'acesso'!
atual
	"Catalogo em uso; refeito quando entram classes ou registros novos."
	| a |
	a := self assinaturaAtual.
	(Atual isNil or: [Atual assinatura ~= a]) ifTrue: [Atual := self new construir].
	^Atual! !

!ImperiumCatalogo class methodsFor: 'acesso'!
recarrega
	Atual := nil.
	^self atual! !

!ImperiumCatalogo class methodsFor: 'acesso'!
assinaturaAtual
	| n |
	n := 0.
	Smalltalk allClasses do: [:c | (c class includesSelector: #impCatalogo) ifTrue: [n := n + 1]].
	^{Smalltalk allClasses size. n. Extras ifNil: [0] ifNotNil: [:e | e size]}! !

!ImperiumCatalogo class methodsFor: 'registro'!
registra: nomeDaClasse com: especificacao
	"Registra (ou troca) a especificacao de uma classe sem mexer nela."
	Extras ifNil: [Extras := Dictionary new].
	Extras at: nomeDaClasse asSymbol put: especificacao.
	Atual := nil! !

!ImperiumCatalogo class methodsFor: 'registro'!
desregistra: nomeDaClasse
	Extras ifNotNil: [Extras removeKey: nomeDaClasse asSymbol ifAbsent: [nil]].
	Atual := nil! !

!ImperiumCatalogo class methodsFor: 'especificacoes'!
especificacoesBase
	"Objetos do proprio Cuis liberados a fala natural (so o que interessa a arquivo, pasta e texto)."
	^{
	#String -> #('texto; caminho vai como literal ''C:\pasta'''
		(instancia 'asDirectoryEntry' leitura 'pasta (DirectoryEntry)')
		(instancia 'asFileEntry' leitura 'arquivo (FileEntry)')).
	#DirectoryEntry -> #('pasta'
		(instancia 'files' leitura 'FileEntry da pasta')
		(instancia 'directories' leitura 'subpastas')
		(instancia 'fileNames' leitura '')
		(instancia 'directoryNames' leitura '')
		(instancia 'allFilesDo:' leitura 'recursivo, bloco [:arq|]')
		(instancia 'filesDo:' leitura '')
		(instancia '/' leitura 'pasta / ''nome'' = item')
		(instancia 'name' leitura '')
		(instancia 'pathName' leitura '')
		(instancia 'parent' leitura '')
		(instancia 'exists' leitura '')
		(instancia 'recursiveDelete' escrita 'apaga a pasta')
		(instancia 'assureExistence' escrita 'cria a pasta')).
	#FileEntry -> #('arquivo'
		(instancia 'name' leitura '')
		(instancia 'extension' leitura 'sem ponto')
		(instancia 'nameWithoutExtension' leitura '')
		(instancia 'fileSize' leitura 'bytes')
		(instancia 'modificationTime' leitura '')
		(instancia 'creationTime' leitura '')
		(instancia 'fileContents' leitura 'texto inteiro')
		(instancia 'textContents' leitura '')
		(instancia 'binaryContents' leitura '')
		(instancia 'exists' leitura '')
		(instancia 'isFileEntry' leitura '')
		(instancia 'isDirectoryEntry' leitura '')
		(instancia 'delete' escrita 'apaga')
		(instancia 'fileContents:' escrita 'grava por cima')
		(instancia 'textContents:' escrita '')
		(instancia 'appendContents:' escrita 'acrescenta')
		(instancia 'rename:' escrita '')
		(instancia 'copyTo:' escrita '')
		(instancia 'forceWriteStreamDo:' escrita '')
		(instancia 'writeStreamDo:' escrita '')
		(instancia 'appendStreamDo:' escrita '')
		(instancia 'binaryContents:' escrita ''))
	}! !

!ImperiumCatalogo class methodsFor: 'especificacoes'!
conhecidos
	"Especificacoes de classes de outros agentes, usadas so se a classe estiver na imagem e ainda nao tiver impCatalogo proprio."
	^{
	#ImperiumProcesso -> #('roda programa externo sem janela; devolve ImperiumSaida'
		(classe 'powershell:' escrita 'comando PowerShell')
		(classe 'cmd:' escrita 'comando do cmd')
		(classe 'bash:' escrita 'comando do Git Bash')
		(classe 'python:' escrita 'codigo Python')
		(classe 'python:args:' escrita '')
		(classe 'programa:argumentos:' escrita 'so prepara; depois executa')
		(instancia 'limite:' leitura 'segundos')
		(instancia 'diretorio:' leitura '')
		(instancia 'executa' escrita '')).
	#ImperiumSaida -> #('resultado de um processo'
		(instancia 'saida' leitura 'texto da saida')
		(instancia 'linhas' leitura '')
		(instancia 'primeiras:' leitura 'n linhas')
		(instancia 'ultimas:' leitura '')
		(instancia 'amostra' leitura '')
		(instancia 'ok' leitura '')
		(instancia 'codigo' leitura 'codigo de saida')
		(instancia 'erro' leitura '')
		(instancia 'duracao' leitura '')).
	#ImperiumPontePg -> #('banco PostgreSQL, so leitura'
		(classe 'default' leitura 'conexao padrao')
		(instancia 'query:' leitura 'SELECT -> ImperiumPgResultado')
		(instancia 'query:limite:' leitura '')
		(instancia 'valor:' leitura 'SELECT de um valor')).
	#ImperiumPgResultado -> #('resultado de consulta'
		(instancia 'colunas' leitura '')
		(instancia 'total' leitura '')
		(instancia 'linha:' leitura '')
		(instancia 'coluna:' leitura '')
		(instancia 'soma:' leitura '')
		(instancia 'registros' leitura '')
		(instancia 'texto' leitura 'tabela curta')).
	#Imperium -> #('atalhos de uma mensagem, resposta curta e crua; prefira-os'
		(classe 'ajuda' leitura '')
		(classe 'ajuda:' leitura 'assunto')
		(classe 'lote:' leitura '{[expr]. [expr]} numa chamada, uma linha por resultado')
		(classe 'ler:' leitura 'arquivo')
		(classe 'ler:de:ate:' leitura 'linhas i a j')
		(classe 'lista:' leitura 'pasta')
		(classe 'lista:filtro:' leitura 'filtro ''*.pdf;*.txt''')
		(classe 'conta:filtro:' leitura '')
		(classe 'maiores:em:' leitura 'n maiores')
		(classe 'maiores:em:filtro:' leitura '')
		(classe 'recentes:em:' leitura '')
		(classe 'recentes:em:filtro:' leitura '')
		(classe 'grep:em:' leitura 'texto nos arquivos')
		(classe 'grep:em:arquivos:' leitura '')
		(classe 'json:em:' leitura 'arquivo, caminho ''x.0.y''')
		(classe 'sql:' leitura 'SELECT, banco so leitura')
		(classe 'sql:limite:' leitura '')
		(classe 'valor:' leitura 'SELECT de um valor')
		(classe 'cru:' leitura 'texto sem aspas')
		(classe 'grava:texto:' escrita 'grava arquivo novo')
		(classe 'sh:' escrita 'comando Git Bash')
		(classe 'ps:' escrita 'comando PowerShell')
		(classe 'get:' escrita 'HTTP GET')
		(classe 'get:em:' escrita '')).
	#ImperiumCru -> #('texto que se imprime sem aspas'
		(classe 'de:' leitura '')
		(instancia 'texto' leitura '')).
	#ImperiumCorte -> #('corte de texto e listas'
		(classe 'texto:maximo:' leitura '')
		(classe 'linhas:cabeca:cauda:largura:' leitura 'cabeca e cauda de uma lista')).
	#ImperiumLinguagem -> #('linguagem de texto simples (frase e ficha)'
		(classe 'explicar:' leitura 'o que a frase faria, sem rodar')
		(classe 'rodar:' escrita 'roda frase da linguagem')).
	"famílias de leitura de arquivos (27/12/2026): só o que lê"
	#ImperiumPlanilha -> #('planilha .xlsx, sem Excel'
		(classe 'em:' leitura 'caminho; ((ImperiumPlanilha em: c) aba: ''X'') procura: ''termo''')
		(instancia 'abas' leitura 'nomes')
		(instancia 'tabelaDeAbas' leitura '')
		(instancia 'aba:' leitura 'nome -> ImperiumAba')
		(instancia 'procura:' leitura 'termo, em todas as abas')
		(instancia 'procura:aba:' leitura '')).
	#ImperiumAba -> #('aba de planilha'
		(instancia 'procura:' leitura '')
		(instancia 'valor:' leitura '''M2''')
		(instancia 'valores:' leitura '''A1:B2''')
		(instancia 'soma:' leitura '''C2:C9''')
		(instancia 'formula:' leitura '')).
	#ImperiumPdf -> #('PDF'
		(classe 'em:' leitura 'caminho; (ImperiumPdf em: c) folhas')
		(instancia 'folhas' leitura 'quantas')
		(instancia 'info' leitura '')
		(instancia 'texto:' leitura 'da folha n ou ''3-5''')
		(instancia 'procurar:' leitura 'termo -> folha e trecho'))
	}! !

!ImperiumCatalogo class methodsFor: 'listas'!
proibidos
	"Nunca passam, nem com confirmacao."
	^(#('perform:' 'perform:with:' 'perform:with:with:' 'perform:with:with:with:' 'perform:withArguments:' 'perform:withArguments:inSuperclass:'
		'instVarAt:' 'instVarAt:put:' 'instVarNamed:' 'instVarNamed:put:' 'basicAt:' 'basicAt:put:' 'become:' 'becomeForward:'
		'class' 'evaluate:' 'compile:' 'compile:classified:' 'halt' 'halt:' 'inspect' 'explore' 'browse' 'fileIn' 'fileOut'
		'removeFromSystem' 'newProcess' 'fork' 'forkAt:' 'forkNamed:' 'resume' 'terminate' 'valueWithReceiver:arguments:'
		'withArgs:executeMethod:' 'receiver:withArguments:executeMethod:' 'asClass' 'asSymbol' 'asGlobal' 'someObject' 'nextObject'
		'allInstances' 'allInstancesDo:' 'signalerContext' 'sender' 'home' 'receiver' 'method' 'quit' 'snapshot:andQuit:' 'primitiveFailed')
		collect: [:s | s asSymbol]) asSet! !

!ImperiumCatalogo class methodsFor: 'listas'!
seletoresBasicos
	"Seletores de leitura para qualquer receptor (literais, colecoes, texto, numeros, datas, blocos)."
	^('+ - * / // \\ rem: quo: abs negated max: min: sqrt squared raisedTo: rounded truncated floor ceiling roundTo: truncateTo:
	asInteger asFloat asNumber isZero even odd sign between:and: < > <= >= = ~= == ~~ isNil notNil ifNil: ifNotNil: ifNil:ifNotNil: ifNotNil:ifNil:
	isEmpty notEmpty isEmptyOrNil ifEmpty: ifNotEmpty: ifEmpty:ifNotEmpty: ifNotEmpty:ifEmpty: size first last first: last: allButFirst allButLast
	allButFirst: allButLast: at: at:ifAbsent: includes: includesKey: indexOf: keys values associations do: collect: select: reject: detect: detect:ifNone:
	inject:into: do:separatedBy: with:collect: with:do: withIndexDo: withIndexCollect: doWithIndex: collectWithIndex: keysAndValuesDo: keysDo: valuesDo:
	associationsDo: anySatisfy: allSatisfy: noneSatisfy: count: sum sum: max min average detectMax: detectMin: asArray asOrderedCollection asBag asSet
	asSortedCollection asSortedCollection: sort sort: sorted sorted: reversed reverse copyFrom:to: copyWith: copyWithout: , copyReplaceAll:with:
	occurrencesOf: add: addAll: addFirst: addLast: removeFirst removeLast remove: remove:ifAbsent: yourself value value: value:value: value:value:value:
	value:value:value:value: valueWithArguments: whileTrue: whileFalse: whileTrue whileFalse timesRepeat: to:do: to:by:do: to: to:by: ifTrue: ifFalse:
	ifTrue:ifFalse: ifFalse:ifTrue: and: or: not & | xor: -> key printString displayString asString asUppercase asLowercase capitalized lines substrings
	substrings: findTokens: subStrings: beginsWith: endsWith: includesSubString: withBlanksTrimmed isString isNumber isCollection isCharacter isLetter
	isDigit isSeparator isVowel asCharacter codePoint format: nextPutAll: nextPut: newLine tab space print: contents isInteger isFloat asStringWithCommas
	year month monthIndex day dayOfMonth dayOfWeek dayOfWeekName monthName hour minute second hours minutes seconds milliSeconds days weeks totalSeconds
	asDate asTime addDays: subtractDays: subtractDate: printStringBase: printPaddedWith:to: storeString ln log: exp printStringFractionDigits:
	keysSortedSafely asCommaString isPrime gcd: lcm: factorial messageText description return: return on:do: ensure: ifCurtailed: printStringLimitedTo:
	match: indexOf:ifAbsent: indexOfSubCollection: copyReplacing:with: asUppercase upTo: upToEnd atEnd next skip: readStream' substrings collect: [:s | s asSymbol]) asSet! !

!ImperiumCatalogo class methodsFor: 'listas'!
escritaBasica
	"Seletores basicos que, num arquivo ou pasta, gravam: contam como escrita."
	^#(#at:put: #removeKey: #removeKey:ifAbsent: #<< #binaryAt:put:) asSet! !

!ImperiumCatalogo class methodsFor: 'listas'!
classesBasicas
	"Classes do Cuis que podem receber mensagem de classe, e quais."
	| d |
	d := Dictionary new.
	#(
	(Array 'new new: with: with:with: with:with:with: with:with:with:with: withAll: new:withAll:')
	(OrderedCollection 'new new: with: with:with: with:with:with: withAll:')
	(Dictionary 'new') (Set 'new withAll:') (Bag 'new withAll:')
	(String 'new new: streamContents: new:withAll: with: with:with:')
	(Character 'cr lf tab space value: codePoint:')
	(Date 'today fromString: year:month:day:')
	(Time 'now fromString:')
	(DateAndTime 'now today fromString:')
	(Duration 'seconds: minutes: hours: days: milliSeconds:')
	(Interval 'from:to: from:to:by:')
	(SortedCollection 'new sortBlock:')
	(Float 'pi e infinity')
	(WriteStream 'on:') (ReadStream 'on:'))
		do: [:par | d at: (par at: 1) put: (((par at: 2) substrings collect: [:s | s asSymbol]) asSet)].
	^d! !

!ImperiumCatalogo class methodsFor: 'listas'!
classesComoValor
	"Classes que podem aparecer como valor (argumento de on:do:)."
	^#(#Error #ZeroDivide #MessageNotUnderstood #Exception) asSet! !

!ImperiumCatalogo methodsFor: 'construcao'!
construir
	entradas := OrderedDictionary new.
	avisos := OrderedCollection new.
	self class especificacoesBase do: [:a | self adiciona: a key spec: a value fonte: #base].
	self class conhecidos do: [:a | | c |
		c := Smalltalk at: a key ifAbsent: [nil].
		(c notNil and: [(c class includesSelector: #impCatalogo) not])
			ifTrue: [self adiciona: a key spec: a value fonte: #conhecido]].
	(Smalltalk allClasses select: [:c | c class includesSelector: #impCatalogo]) do: [:c |
		[self adiciona: c name spec: c impCatalogo fonte: #proprio]
			on: Error do: [:e | avisos add: c name , ': ' , e description]].
	Extras ifNotNil: [Extras keysAndValuesDo: [:n :s | self adiciona: n spec: s fonte: #registrado]].
	permitidas := Set new.
	entradas keysAndValuesDo: [:n :e | (e at: #classe) isEmpty ifFalse: [permitidas add: n]].
	permitidas addAll: self class classesBasicas keys.
	assinatura := self class assinaturaAtual! !

!ImperiumCatalogo methodsFor: 'construcao'!
adiciona: nome spec: spec fonte: fonte
	| e |
	e := Dictionary new.
	e at: #descricao put: ((spec notEmpty and: [spec first isString]) ifTrue: [spec first] ifFalse: ['']).
	e at: #classe put: OrderedDictionary new.
	e at: #instancia put: OrderedDictionary new.
	e at: #fonte put: fonte.
	spec do: [:item |
		(item isArray and: [item size >= 3]) ifTrue: [ | lado sel marca |
			lado := (item at: 1) asSymbol.
			sel := (item at: 2) asSymbol.
			marca := (item at: 3) asSymbol.
			((#(#classe #instancia) includes: lado) and: [#(#leitura #escrita) includes: marca])
				ifTrue: [(e at: lado) at: sel put: {marca. item size >= 4 ifTrue: [item at: 4] ifFalse: ['']}]
				ifFalse: [avisos add: nome , ': item invalido ' , item printString]]].
	entradas at: nome asSymbol put: e! !

!ImperiumCatalogo methodsFor: 'consulta'!
assinatura
	^assinatura! !

!ImperiumCatalogo methodsFor: 'consulta'!
entradas
	^entradas! !

!ImperiumCatalogo methodsFor: 'consulta'!
avisos
	^avisos! !

!ImperiumCatalogo methodsFor: 'consulta'!
classesPermitidas
	^permitidas! !

!ImperiumCatalogo methodsFor: 'consulta'!
marcaDe: seletor naClasse: nomeOuNil
	"#leitura, #escrita ou nil (nao permitido). nomeOuNil = nome da classe quando o receptor e a propria classe; nil para qualquer outro receptor."
	| s marca |
	s := seletor asSymbol.
	(self class proibidos includes: s) ifTrue: [^nil].
	nomeOuNil ifNotNil: [
		(entradas at: nomeOuNil asSymbol ifAbsent: [nil]) ifNotNil: [:e |
			((e at: #classe) at: s ifAbsent: [nil]) ifNotNil: [:par | ^par first]].
		((self class classesBasicas at: nomeOuNil asSymbol ifAbsent: [#()]) includes: s) ifTrue: [^#leitura].
		^nil].
	marca := nil.
	entradas do: [:e |
		((e at: #instancia) at: s ifAbsent: [nil]) ifNotNil: [:par |
			par first = #escrita ifTrue: [^#escrita].
			marca := #leitura]].
	marca ifNotNil: [^marca].
	(self class escritaBasica includes: s) ifTrue: [^#escrita].
	(self class seletoresBasicos includes: s) ifTrue: [^#leitura].
	^nil! !

!ImperiumCatalogo methodsFor: 'consulta'!
cartao
	"Texto compacto que vai no pedido a IA. [E] = escrita."
	^String streamContents: [:s |
		entradas keysAndValuesDo: [:nome :e |
			s nextPutAll: nome; nextPutAll: ': '; nextPutAll: (e at: #descricao); newLine.
			#(#classe #instancia) do: [:lado |
				(e at: lado) isEmpty ifFalse: [
					s nextPutAll: (lado = #classe ifTrue: ['  classe:'] ifFalse: ['  inst:']).
					(e at: lado) keysAndValuesDo: [:sel :par |
						s space; nextPutAll: sel.
						(par at: 2) isEmpty ifFalse: [s nextPut: $(; nextPutAll: (par at: 2); nextPut: $)].
						(par at: 1) = #escrita ifTrue: [s nextPutAll: '[E]']].
					s newLine]]].
		s nextPutAll: 'basico: literais, blocos, Array OrderedCollection Dictionary Set, String streamContents:, numeros, Date today, Time now, DateAndTime now, Duration'; newLine]! !

!ImperiumCatalogo methodsFor: 'consulta'!
quadro
	"Uma linha por objeto: nome, fonte, quantos seletores de leitura e de escrita."
	^String streamContents: [:s |
		entradas keysAndValuesDo: [:n :e | | l w |
			l := 0. w := 0.
			#(#classe #instancia) do: [:lado | (e at: lado) do: [:par | (par at: 1) = #escrita ifTrue: [w := w + 1] ifFalse: [l := l + 1]]].
			s nextPutAll: n; nextPutAll: ' ('; nextPutAll: (e at: #fonte); nextPutAll: ') leitura '; print: l; nextPutAll: ' escrita '; print: w; newLine]]! !

!ImperiumCatalogo methodsFor: 'printing'!
printOn: aStream
	| l w |
	l := 0. w := 0.
	entradas do: [:e | #(#classe #instancia) do: [:lado | (e at: lado) do: [:par | (par at: 1) = #escrita ifTrue: [w := w + 1] ifFalse: [l := l + 1]]]].
	aStream nextPutAll: 'ImperiumCatalogo: '; print: entradas size; nextPutAll: ' objetos, '; print: l; nextPutAll: ' seletores de leitura, '; print: w; nextPutAll: ' de escrita'.
	avisos isEmpty ifFalse: [aStream nextPutAll: ', '; print: avisos size; nextPutAll: ' avisos']! !

!ImperiumVeredito methodsFor: 'acesso'!
setAprovado: a escrita: e motivos: m acoes: ac codigo: c
	aprovado := a. escrita := e. motivos := m. acoes := ac. codigo := c! !

!ImperiumVeredito methodsFor: 'acesso'!
aprovado
	^aprovado! !

!ImperiumVeredito methodsFor: 'acesso'!
escrita
	^escrita! !

!ImperiumVeredito methodsFor: 'acesso'!
motivos
	^motivos! !

!ImperiumVeredito methodsFor: 'acesso'!
acoes
	^acoes! !

!ImperiumVeredito methodsFor: 'acesso'!
codigo
	^codigo! !

!ImperiumVeredito methodsFor: 'acesso'!
motivosTexto
	^String streamContents: [:s | motivos do: [:m | s nextPutAll: m] separatedBy: [s nextPutAll: '; ']]! !

!ImperiumVeredito methodsFor: 'acesso'!
acoesTexto
	^String streamContents: [:s | acoes do: [:m | s nextPutAll: m] separatedBy: [s nextPutAll: '; ']]! !

!ImperiumVeredito methodsFor: 'printing'!
printOn: aStream
	aprovado
		ifFalse: [aStream nextPutAll: 'recusado: '; nextPutAll: self motivosTexto]
		ifTrue: [escrita
			ifTrue: [aStream nextPutAll: 'aprovado com escrita (pede confirmacao): '; nextPutAll: self acoesTexto]
			ifFalse: [aStream nextPutAll: 'aprovado (so leitura)']]! !

!ImperiumValidador class methodsFor: 'uso'!
valida: codigo
	^self valida: codigo catalogo: ImperiumCatalogo atual! !

!ImperiumValidador class methodsFor: 'uso'!
valida: codigo catalogo: umCatalogo
	^self new setCatalogo: umCatalogo; valida: codigo! !

!ImperiumValidador class methodsFor: 'uso'!
nosPermitidos
	^#(#MethodNode #BlockNode #MessageNode #CascadeNode #AssignmentNode #ReturnNode #LiteralNode #VariableNode #TempVariableNode
		#LiteralVariableNode #BraceNode #SelectorNode #SpecialSelectorNode #TemporariesDeclarationNode #TemporaryDeclarationNode
		#NewArrayNode #MessageAsTempNode #RemoteTempVectorNode #UndeclaredVariableNode) asSet! !

!ImperiumValidador methodsFor: 'validacao'!
setCatalogo: umCatalogo
	catalogo := umCatalogo! !

!ImperiumValidador methodsFor: 'validacao'!
anota: umMotivo
	(motivos includes: umMotivo) ifFalse: [motivos add: umMotivo]! !

!ImperiumValidador methodsFor: 'validacao'!
valida: codigo
	| texto mn antes und |
	motivos := OrderedCollection new.
	acoes := OrderedCollection new.
	escrita := false.
	naoDeclaradas := OrderedCollection new.
	texto := codigo ifNil: [''] ifNotNil: [codigo asString].
	texto withBlanksTrimmed isEmpty ifTrue: [self anota: 'codigo vazio'. ^self veredito: texto].
	texto size > 4000 ifTrue: [self anota: 'codigo longo demais (' , texto size printString , ' caracteres)'. ^self veredito: texto].
	(self temCraseForaDeTexto: texto) ifTrue: [self anota: 'crase (avaliacao na compilacao) nao e permitida'. ^self veredito: texto].
	und := Smalltalk at: #Undeclared.
	antes := und keys asSet.
	mn := [[[Parser new parse: texto readStream class: UndefinedObject noPattern: true context: nil notifying: nil ifFail: [nil]]
		on: UndeclaredVariableWarning do: [:w | naoDeclaradas add: (w instVarNamed: 'name') asString. w resume: true]]
		on: SyntaxErrorNotification do: [:e | self anota: 'sintaxe: ' , (e messageText ifNil: ['?']) asString. e return: nil]]
		on: Error do: [:e | self anota: 'nao consegui analisar: ' , e description. e return: nil].
	(und keys reject: [:k | antes includes: k]) do: [:k | und removeKey: k ifAbsent: [nil]].
	mn ifNil: [motivos isEmpty ifTrue: [self anota: 'nao consegui analisar o codigo']. ^self veredito: texto].
	naoDeclaradas do: [:n | self anota: 'variavel nao declarada: ' , n].
	receptores := IdentityDictionary new.
	recebem := IdentitySet new.
	mn nodesDo: [:n | (n isMemberOf: CascadeNode) ifTrue: [
		recebem add: n receiver.
		n messages do: [:m | receptores at: m put: n receiver]]].
	mn nodesDo: [:n | (n isKindOf: MessageNode) ifTrue: [(receptores at: n ifAbsent: [n receiver]) ifNotNil: [:r | recebem add: r]]].
	mn nodesDo: [:n | self examina: n].
	^self veredito: texto! !

!ImperiumValidador methodsFor: 'validacao'!
veredito: texto
	^ImperiumVeredito new setAprovado: motivos isEmpty escrita: escrita motivos: motivos asArray acoes: acoes asArray codigo: texto! !

!ImperiumValidador methodsFor: 'validacao'!
temCraseForaDeTexto: t
	"Crase fora de texto, comentario e caractere literal: no Cuis ela avalia codigo na compilacao."
	| i c |
	i := 1.
	[i <= t size] whileTrue: [
		c := t at: i.
		(c = $' or: [c = $"])
			ifTrue: [ | j |
				j := i + 1.
				[j <= t size and: [(t at: j) ~= c]] whileTrue: [j := j + 1].
				i := j]
			ifFalse: [
				c = $$ ifTrue: [i := i + 1] ifFalse: [c = $` ifTrue: [^true]]].
		i := i + 1].
	^false! !

!ImperiumValidador methodsFor: 'validacao'!
examina: n
	(self class nosPermitidos includes: n class name) ifFalse: [^self anota: 'construcao nao permitida: ' , n class name].
	(n isKindOf: LiteralVariableNode) ifTrue: [^self examinaGlobal: n].
	(n isMemberOf: VariableNode) ifTrue: [
		(#('thisContext' 'super') includes: n name asString) ifTrue: [self anota: n name asString , ' nao e permitido'].
		^self].
	(n isKindOf: MessageNode) ifTrue: [^self examinaMensagem: n].
	(n isMemberOf: LiteralNode) ifTrue: [^self examinaLiteral: n key]! !

!ImperiumValidador methodsFor: 'validacao'!
examinaGlobal: n
	| nome |
	nome := n name asString.
	(naoDeclaradas includes: nome) ifTrue: [^self].
	((catalogo classesPermitidas includes: nome asSymbol) or: [ImperiumCatalogo classesComoValor includes: nome asSymbol])
		ifFalse: [^self anota: 'objeto nao permitido: ' , nome].
	((recebem includes: n) or: [ImperiumCatalogo classesComoValor includes: nome asSymbol])
		ifFalse: [self anota: nome , ' so pode aparecer como receptor de mensagem']! !

!ImperiumValidador methodsFor: 'validacao'!
examinaMensagem: n
	| sel rec nomeClasse marca |
	sel := n selector isSymbol ifTrue: [n selector] ifFalse: [n selector key].
	sel ifNil: [^self].
	rec := receptores at: n ifAbsent: [n receiver].
	nomeClasse := (rec isKindOf: LiteralVariableNode) ifTrue: [rec name asSymbol] ifFalse: [nil].
	(nomeClasse notNil and: [naoDeclaradas includes: nomeClasse asString]) ifTrue: [^self].
	(ImperiumCatalogo proibidos includes: sel) ifTrue: [^self anota: 'seletor proibido: ' , sel].
	marca := catalogo marcaDe: sel naClasse: nomeClasse.
	marca ifNil: [^self anota: 'seletor nao permitido: ' , (nomeClasse ifNil: [''] ifNotNil: [:c | c , ' ']) , sel].
	marca = #escrita ifTrue: [
		escrita := true.
		acoes add: (self descreve: n seletor: sel classe: nomeClasse)]! !

!ImperiumValidador methodsFor: 'validacao'!
examinaLiteral: v
	v isSymbol ifTrue: [ | marca |
		marca := catalogo marcaDe: v naClasse: nil.
		marca ifNil: [^self anota: 'simbolo nao permitido: #' , v].
		marca = #escrita ifTrue: [escrita := true. acoes add: 'simbolo #' , v , ' (usado como bloco)'].
		^self].
	(v isArray) ifTrue: [v do: [:x | self examinaLiteral: x]]! !

!ImperiumValidador methodsFor: 'validacao'!
descreve: n seletor: sel classe: nomeClasse
	"Uma linha do que a escrita faria: receptor, seletor, o primeiro texto literal do argumento e o do receptor (ex.: o arquivo)."
	| arg rec alvo corta |
	corta := [:t | t size > 80 ifTrue: [(t copyFrom: 1 to: 80) , '...'] ifFalse: [t]].
	arg := (n arguments ifNil: [#()]) detect: [:a | (a isMemberOf: LiteralNode) and: [a key isString and: [a key isSymbol not]]] ifNone: [nil].
	rec := receptores at: n ifAbsent: [n receiver].
	alvo := nil.
	[rec notNil and: [alvo isNil]] whileTrue: [
		(rec isMemberOf: LiteralNode)
			ifTrue: [(rec key isString and: [rec key isSymbol not]) ifTrue: [alvo := rec key]. rec := nil]
			ifFalse: [rec := (rec isKindOf: MessageNode) ifTrue: [receptores at: rec ifAbsent: [rec receiver]] ifFalse: [nil]]].
	^String streamContents: [:s |
		s nextPutAll: (nomeClasse ifNil: [''] ifNotNil: [:c | c , ' ']); nextPutAll: sel.
		arg ifNotNil: [s space; nextPutAll: (corta value: arg key) printString].
		alvo ifNotNil: [s nextPutAll: ' em '; nextPutAll: (corta value: alvo) printString]]! !

!ImperiumMemoriaDeFrases class methodsFor: 'normalizacao'!
semAcento: c
	Acentos ifNil: [ | de para |
		Acentos := Dictionary new.
		de := 'áàâãäåéèêëíìîïóòôõöúùûüçñýÿ'.
		para := 'aaaaaaeeeeiiiiooooouuuucnyy'.
		1 to: de size do: [:i | Acentos at: (de at: i) put: (para at: i)]].
	^Acentos at: c ifAbsent: [c]! !

!ImperiumMemoriaDeFrases class methodsFor: 'normalizacao'!
normaliza: texto
	"minusculas, sem acento, sem pontuacao (fica # dos parametros), um espaco entre palavras."
	| bruto |
	bruto := String streamContents: [:w |
		texto do: [:c | | x |
			x := self semAcento: c asLowercase.
			(x isLetter or: [x isDigit or: [x = $#]]) ifTrue: [w nextPut: x] ifFalse: [w space]]].
	^String streamContents: [:w | bruto substrings do: [:p | w nextPutAll: p] separatedBy: [w space]]! !

!ImperiumMemoriaDeFrases class methodsFor: 'normalizacao'!
molde: texto
	"{chave. parametros. tipos}: textos entre aspas, caminhos e numeros saem como #1, #2..."
	| params tipos t i emitido abre fecha |
	params := OrderedCollection new.
	tipos := OrderedCollection new.
	t := texto asString.
	abre := '''"“‘«'.
	fecha := '''"”’»'.
	emitido := String streamContents: [:w |
		i := 1.
		[i <= t size] whileTrue: [ | c k |
			c := t at: i.
			k := abre indexOf: c.
			k > 0
				ifTrue: [ | j |
					j := i + 1.
					[j <= t size and: [(t at: j) ~= (fecha at: k)]] whileTrue: [j := j + 1].
					params add: (t copyFrom: i + 1 to: (j - 1 min: t size)).
					tipos add: ((self ehCaminho: params last) ifTrue: [#caminho] ifFalse: [#texto]).
					w nextPutAll: ' #'; print: params size; space.
					i := j + 1]
				ifFalse: [c isSeparator
					ifTrue: [w space. i := i + 1]
					ifFalse: [ | j tok fim cauda |
						j := i.
						[j <= t size and: [(t at: j) isSeparator not]] whileTrue: [j := j + 1].
						"caminho com espaco sem aspas (G:\Meu Drive\x.txt): junta as palavras que ainda sao do caminho"
						(self ehCaminho: (self semPontuacaoFinal: (t copyFrom: i to: j - 1)))
							ifTrue: [j := self fimDoCaminho: t inicio: i fim: j].
						tok := t copyFrom: i to: j - 1.
						fim := (self semPontuacaoFinal: tok) size.
						cauda := tok copyFrom: fim + 1 to: tok size.
						tok := tok copyFrom: 1 to: fim.
						(self ehCaminho: tok)
							ifTrue: [params add: tok. tipos add: #caminho. w nextPutAll: ' #'; print: params size; space]
							ifFalse: [(self ehNumero: tok)
								ifTrue: [params add: tok. tipos add: #numero. w nextPutAll: ' #'; print: params size; space]
								ifFalse: [w nextPutAll: tok]].
						w nextPutAll: cauda.
						i := j]]]].
	^{self normaliza: emitido. params asArray. tipos asArray}! !

!ImperiumMemoriaDeFrases class methodsFor: 'normalizacao'!
ehCaminho: tok
	tok size < 2 ifTrue: [^false].
	(tok includes: $\) ifTrue: [^true].
	((tok at: 2) = $: and: [(tok at: 1) isLetter]) ifTrue: [^true].
	(tok first = $/ and: [tok size > 1]) ifTrue: [^true].
	(tok first = $% and: [tok includes: $\]) ifTrue: [^true].
	^false! !

!ImperiumMemoriaDeFrases class methodsFor: 'normalizacao'!
semPontuacaoFinal: tok
	"Tira a pontuacao do fim (. , ; : !! ? e o parentese que fecha sem ter aberto: C:\x\(BMs) fica inteiro)."
	| fim pedaco |
	fim := tok size.
	[fim > 0 and: ['.,;:!!?)' includes: (tok at: fim)]] whileTrue: [
		(tok at: fim) = $) ifTrue: [
			pedaco := tok copyFrom: 1 to: fim.
			(pedaco occurrencesOf: $() >= (pedaco occurrencesOf: $)) ifTrue: [^pedaco]].
		fim := fim - 1].
	^tok copyFrom: 1 to: fim! !

!ImperiumMemoriaDeFrases class methodsFor: 'normalizacao'!
palavras: t aPartirDe: p maximo: m
	"Ate m palavras de t a partir de p, cada uma {inicio. fim exclusivo}; para na quebra de linha."
	| r k |
	r := OrderedCollection new.
	k := p.
	[r size < m] whileTrue: [ | a |
		[k <= t size and: [(t at: k) isSeparator]] whileTrue: [
			((t at: k) = Character cr or: [(t at: k) = Character lf]) ifTrue: [^r].
			k := k + 1].
		k > t size ifTrue: [^r].
		a := k.
		[k <= t size and: [(t at: k) isSeparator not]] whileTrue: [k := k + 1].
		r add: {a. k}].
	^r! !

!ImperiumMemoriaDeFrases class methodsFor: 'normalizacao'!
comecaCaminhoNovo: w
	"Palavra que abre outro caminho (D:\..., \\servidor, %VAR%, /x): nao continua o anterior."
	w size < 2 ifTrue: [^false].
	((w at: 2) = $: and: [(w at: 1) isLetter]) ifTrue: [^true].
	^'\/%' includes: w first! !

!ImperiumMemoriaDeFrases class methodsFor: 'normalizacao'!
fechaCaminho: w
	"Palavra que termina frase ou enumeracao (virgula, ponto, ? ...): o caminho nao passa dela."
	w isEmpty ifTrue: [^false].
	(',;!!?.' includes: w last) ifTrue: [^true].
	^w last = $: and: [w size > 2]! !

!ImperiumMemoriaDeFrases class methodsFor: 'normalizacao'!
ehLigacao: w
	"Artigo, preposicao ou conjuncao: separa o caminho do resto da frase."
	^#('a' 'o' 'as' 'os' 'ao' 'aos' 'e' 'ou' 'de' 'do' 'da' 'dos' 'das' 'em' 'no' 'na' 'nos' 'nas' 'num' 'numa' 'para' 'pra' 'com' 'como' 'que' 'se' 'por' 'pelo' 'pela' 'sem' 'sobre' 'entre' 'ate' 'mas' 'depois' 'antes' 'entao')
		includes: (self normaliza: w)! !

!ImperiumMemoriaDeFrases class methodsFor: 'normalizacao'!
temExtensao: w
	"nome.ext, com ext de 1 a 5 letras ou digitos e ao menos uma letra (novo.txt sim; 3.5 nao)."
	| k ext |
	k := w lastIndexOf: $..
	(k > 1 and: [k < w size]) ifFalse: [^false].
	ext := w copyFrom: k + 1 to: w size.
	^ext size <= 5 and: [(ext allSatisfy: [:c | c isLetter or: [c isDigit]]) and: [ext anySatisfy: [:c | c isLetter]]]! !

!ImperiumMemoriaDeFrases class methodsFor: 'normalizacao'!
fimDoCaminho: t inicio: i fim: j
	"Caminho com espaco escrito sem aspas. O primeiro pedaco (de i a j - 1) ja e caminho; devolve o indice logo depois
	 do ultimo pedaco que ainda e do mesmo caminho.
	 (a) Continua ate a proxima palavra com a mesma barra que nao abre caminho novo, com ate 3 palavras sem barra no
	     meio e no maximo uma de ligacao (G:\Meu Drive\..., Area de Trabalho\..., Program Files (x86)\..., 2 - PROJETOS\...).
	 (b) No fim, se o ultimo trecho nao tem extensao, junta ate 3 palavras que terminam numa com extensao
	     (...\novo arquivo.txt, ...\relatorio do mes.txt), sem palavra de ligacao no meio (de, do, da, dos, das podem).
	 Para em virgula, ponto, interrogacao, aspas, quebra de linha e caminho novo. Fora disso: escrever entre aspas."
	| fim barra ps achou n ligacoes ultimo trecho |
	fim := j.
	ultimo := t copyFrom: i to: j - 1.
	barra := ((ultimo includes: $/) and: [(ultimo includes: $\) not]) ifTrue: [$/] ifFalse: [$\].
	[(self fechaCaminho: (t copyFrom: i to: fim - 1))
		ifTrue: [false]
		ifFalse: [
			ps := self palavras: t aPartirDe: fim maximo: 4.
			achou := 0. n := 1. ligacoes := 0.
			[achou = 0 and: [n <= ps size]] whileTrue: [ | w |
				w := t copyFrom: (ps at: n) first to: (ps at: n) last - 1.
				((self comecaCaminhoNovo: w) or: ['''"“‘«' includes: w first])
					ifTrue: [n := ps size + 1]
					ifFalse: [((w includes: barra) and: [barra = $\ or: [w anySatisfy: [:c | c isLetter]]])
						ifTrue: [achou := n]
						ifFalse: [
							(self ehLigacao: w) ifTrue: [ligacoes := ligacoes + 1].
							((self fechaCaminho: w) or: [ligacoes > 1 or: [(w includes: $\) or: [w includes: $/]]])
								ifTrue: [n := ps size + 1]
								ifFalse: [n := n + 1]]]].
			achou > 0]]
		whileTrue: [fim := (ps at: achou) last].
	ultimo := t copyFrom: i to: fim - 1.
	(self fechaCaminho: ultimo) ifTrue: [^fim].
	(ultimo includes: barra) ifFalse: [^fim].
	trecho := ultimo copyFrom: (ultimo lastIndexOf: barra) + 1 to: ultimo size.
	(trecho includes: $.) ifTrue: [^fim].
	(self palavras: t aPartirDe: fim maximo: 3) do: [:par | | w ws |
		w := t copyFrom: par first to: par last - 1.
		ws := self semPontuacaoFinal: w.
		((self comecaCaminhoNovo: w) or: [(w includes: $\) or: [(w includes: $/) or: [('''"“‘«' includes: w first) or: [(self ehLigacao: ws) and: [(#('de' 'do' 'da' 'dos' 'das') includes: (self normaliza: ws)) not]]]]])
			ifTrue: [^fim].
		(self temExtensao: ws) ifTrue: [^par last].
		(self fechaCaminho: w) ifTrue: [^fim]].
	^fim! !

!ImperiumMemoriaDeFrases class methodsFor: 'normalizacao'!
ehNumero: tok
	| digitos |
	tok isEmpty ifTrue: [^false].
	tok first isDigit ifFalse: [^false].
	tok last isDigit ifFalse: [^false].
	digitos := 0.
	tok do: [:c | c isDigit ifTrue: [digitos := digitos + 1] ifFalse: [('.,' includes: c) ifFalse: [^false]]].
	^digitos > 0! !

!ImperiumMemoriaDeFrases class methodsFor: 'molde do codigo'!
ocorrencias: p em: c numero: ehNumero
	| r i |
	r := OrderedCollection new.
	p isEmpty ifTrue: [^r].
	i := 1.
	[i := c indexOfSubCollection: p startingAt: i ifAbsent: [0]. i > 0] whileTrue: [ | antes depois ok |
		ok := true.
		ehNumero ifTrue: [
			antes := i > 1 ifTrue: [c at: i - 1] ifFalse: [$ ].
			depois := i + p size <= c size ifTrue: [c at: i + p size] ifFalse: [$ ].
			(antes isDigit or: [antes isLetter or: [antes = $.]]) ifTrue: [ok := false].
			(depois isDigit or: [depois isLetter]) ifTrue: [ok := false].
			(depois = $. and: [i + p size + 1 <= c size and: [(c at: i + p size + 1) isDigit]]) ifTrue: [ok := false]].
		ok ifTrue: [r add: i].
		i := i + 1].
	^r! !

!ImperiumMemoriaDeFrases class methodsFor: 'molde do codigo'!
moldeDoCodigo: codigo parametros: params tipos: tipos
	"Troca cada parametro (que aparece uma vez so no codigo) por {{n}}; nil se algum nao der."
	| c |
	(codigo includesSubString: '{{') ifTrue: [^nil].
	c := codigo.
	params withIndexDo: [:p :i | | pos |
		pos := self ocorrencias: p em: c numero: (tipos at: i) = #numero.
		pos size = 1 ifFalse: [^nil].
		c := (c copyFrom: 1 to: pos first - 1) , '{{' , i printString , '}}' , (c copyFrom: pos first + p size to: c size)].
	^c! !

!ImperiumMemoriaDeFrases class methodsFor: 'molde do codigo'!
dentroDeTexto: c ate: pos
	| n |
	n := 0.
	1 to: pos - 1 do: [:i | (c at: i) = $' ifTrue: [n := n + 1]].
	^n odd! !

!ImperiumMemoriaDeFrases class methodsFor: 'molde do codigo'!
substitui: molde parametros: novos tipos: tipos
	| r |
	r := molde.
	novos withIndexDo: [:p :i | | marca pos valor |
		marca := '{{' , i printString , '}}'.
		pos := r indexOfSubCollection: marca startingAt: 1 ifAbsent: [0].
		pos = 0 ifTrue: [^nil].
		valor := (self dentroDeTexto: r ate: pos)
			ifTrue: [String streamContents: [:s | p do: [:ch | s nextPut: ch. ch = $' ifTrue: [s nextPut: $']]]]
			ifFalse: [(tipos at: i) = #numero
				ifTrue: [p copyReplaceAll: ',' with: '.']
				ifFalse: [^nil]].
		r := (r copyFrom: 1 to: pos - 1) , valor , (r copyFrom: pos + marca size to: r size)].
	(r includesSubString: '{{') ifTrue: [^nil].
	^r! !

!ImperiumMemoriaDeFrases class methodsFor: 'instancia'!
arquivo: caminho
	^self new setArquivo: caminho! !

!ImperiumMemoriaDeFrases class methodsFor: 'instancia'!
arquivoPadrao
	^((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\natural\frases_aprendidas.json')! !

!ImperiumMemoriaDeFrases methodsFor: 'acesso'!
setArquivo: caminho
	arquivo := caminho.
	frases := Dictionary new.
	self carrega! !

!ImperiumMemoriaDeFrases methodsFor: 'acesso'!
arquivo
	^arquivo! !

!ImperiumMemoriaDeFrases methodsFor: 'acesso'!
frases
	^frases! !

!ImperiumMemoriaDeFrases methodsFor: 'acesso'!
size
	^frases size! !

!ImperiumMemoriaDeFrases methodsFor: 'acesso'!
aviso
	^aviso! !

!ImperiumMemoriaDeFrases methodsFor: 'acesso'!
chaveExata: m
	(m at: 2) isEmpty ifTrue: [^m first].
	^String streamContents: [:s | s nextPutAll: m first; nextPutAll: ' = '.
		(m at: 2) do: [:p | s nextPutAll: p] separatedBy: [s nextPutAll: ' | ']]! !

!ImperiumMemoriaDeFrases methodsFor: 'acesso'!
procura: texto
	"{codigo. entrada. chave} ou nil."
	| m e c |
	m := self class molde: texto.
	e := frases at: m first ifAbsent: [nil].
	(e notNil and: [(e at: 'parametrizado' ifAbsent: [false]) == true and: [(e at: 'nparam' ifAbsent: [-1]) = (m at: 2) size]]) ifTrue: [
		c := self class substitui: (e at: 'codigo') parametros: (m at: 2) tipos: (m at: 3).
		c ifNotNil: [e at: 'usos' put: (e at: 'usos' ifAbsent: [0]) + 1. ^{c. e. m first}]].
	e := frases at: (self chaveExata: m) ifAbsent: [nil].
	e ifNotNil: [e at: 'usos' put: (e at: 'usos' ifAbsent: [0]) + 1. ^{e at: 'codigo'. e. self chaveExata: m}].
	^nil! !

!ImperiumMemoriaDeFrases methodsFor: 'acesso'!
aprende: texto codigo: codigo escrita: ehEscrita origem: origem
	| m molde chave e |
	m := self class molde: texto.
	molde := self class moldeDoCodigo: codigo parametros: (m at: 2) tipos: (m at: 3).
	e := Dictionary new.
	molde
		ifNotNil: [chave := m first. e at: 'codigo' put: molde; at: 'parametrizado' put: true; at: 'nparam' put: (m at: 2) size]
		ifNil: [chave := self chaveExata: m. e at: 'codigo' put: codigo; at: 'parametrizado' put: false; at: 'nparam' put: (m at: 2) size].
	e at: 'escrita' put: ehEscrita; at: 'origem' put: origem asString; at: 'exemplo' put: texto asString;
		at: 'criada' put: (Date today yyyymmdd , ' ' , Time now print24); at: 'usos' put: 0.
	frases at: chave put: e.
	self grava.
	^chave! !

!ImperiumMemoriaDeFrases methodsFor: 'acesso'!
esquece: texto
	"Remove a frase (moldada e exata). Devolve quantas saiu."
	| m n |
	m := self class molde: texto.
	n := 0.
	{m first. self chaveExata: m} asSet do: [:k | (frases includesKey: k) ifTrue: [frases removeKey: k. n := n + 1]].
	n > 0 ifTrue: [self grava].
	^n! !

!ImperiumMemoriaDeFrases methodsFor: 'arquivo'!
carrega
	| f d |
	aviso := nil.
	arquivo ifNil: [^self].
	f := arquivo asFileEntry.
	f exists ifFalse: [^self].
	d := [(ImperiumJson ler: f fileContents) dado] on: Error do: [:e | aviso := 'arquivo de frases ilegivel: ' , e description. nil].
	d ifNil: [
		[f copyTo: arquivo , '.ilegivel'] on: Error do: [:e | nil].
		^self].
	((d at: 'frases' ifAbsent: [nil]) ifNil: [#()]) keysAndValuesDo: [:k :v | | e |
		e := Dictionary new.
		v keysAndValuesDo: [:a :b | e at: a put: b].
		frases at: k put: e]! !

!ImperiumMemoriaDeFrases methodsFor: 'arquivo'!
textoJson
	| chaves campos |
	chaves := frases keys asSortedCollection.
	campos := #('codigo' 'parametrizado' 'nparam' 'escrita' 'origem' 'exemplo' 'criada' 'usos').
	^String streamContents: [:s |
		s nextPutAll: '{"versao": 1, "frases": {'; newLine.
		chaves do: [:k | | e |
			e := frases at: k.
			s nextPutAll: ' '; nextPutAll: k asString asJsonString; nextPutAll: ': {'.
			(campos select: [:c | e includesKey: c]) do: [:c |
				s nextPutAll: c asJsonString; nextPutAll: ': '; nextPutAll: (e at: c) asJsonString]
				separatedBy: [s nextPutAll: ', '].
			s nextPut: $}]
			separatedBy: [s nextPut: $,; newLine].
		s newLine; nextPutAll: '}}'; newLine]! !

!ImperiumMemoriaDeFrases methodsFor: 'arquivo'!
grava
	"Grava por cima e confere tamanho > 0 (Drive em streaming)."
	| texto tentativa |
	arquivo ifNil: [^self].
	texto := self textoJson.
	tentativa := 0.
	[tentativa := tentativa + 1.
	 arquivo asFileEntry forceWriteStreamDo: [:s | s nextPutAll: texto].
	 (arquivo asFileEntry fileSize ifNil: [0]) > 0] whileFalse: [
		tentativa >= 2 ifTrue: [^self error: 'frases_aprendidas.json ficou com 0 byte depois de gravar'].
		(Delay forMilliseconds: 500) wait]! !

!ImperiumMemoriaDeFrases methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'ImperiumMemoriaDeFrases: '; print: frases size; nextPutAll: ' frases'.
	aviso ifNotNil: [aStream nextPutAll: ' ('; nextPutAll: aviso; nextPut: $)]! !

!ImperiumIA class methodsFor: 'instrucoes'!
instrucoesCom: cartao
	"Prompt de sistema curto, igual para todo motor."
	^String streamContents: [:s |
		s nextPutAll: 'Voce traduz um pedido em portugues para UMA expressao de Cuis Smalltalk 7.8, avaliada como doit. Responda SO o codigo (a primeira palavra da resposta ja e codigo), sem cercas de codigo, sem comentario, sem explicacao.'; newLine.
		s nextPutAll: 'Regras: declare temporarias (| a b |). Use so os objetos do catalogo e o basico. Nunca use Smalltalk, Compiler, class, perform:, instVar*, asSymbol, at:put:, crase, pragma ou ^. Caminho do Windows vai como texto com barra simples: ''C:\pasta''. Compare extensao com asLowercase. Pedido sobre pasta ou arquivo que nao diz qual: responda NAO SEI: qual pasta (nunca use a pasta de trabalho). A expressao devolve o resultado pedido, curto (numero, texto ou colecao pequena de textos). Se o pedido mandar rodar um comando (dir, PowerShell, cmd, bash, Python), use ImperiumProcesso com esse comando (ele ja executa e devolve ImperiumSaida); nos outros casos prefira os objetos de leitura. Gravar texto em arquivo: ''C:\x.txt'' asFileEntry fileContents: ''texto'' (o usuario confirma antes). Envio de palavra-chave usado como receptor vai entre parenteses: (ImperiumProcesso cmd: ''dir'') primeiras: 3. Pedido impossivel ou que fuja das regras: responda NAO SEI: motivo curto.'; newLine.
		s nextPutAll: 'Catalogo ([E] = escrita, o usuario confirma antes):'; newLine.
		s nextPutAll: cartao]! !

!ImperiumIA class methodsFor: 'instrucoes'!
limpaCodigo: texto
	"Tira cercas de codigo e espacos; o resto fica como veio."
	| t linhas |
	texto ifNil: [^nil].
	t := texto withBlanksTrimmed.
	(t beginsWith: '```') ifTrue: [
		linhas := t lines asOrderedCollection.
		linhas removeFirst.
		(linhas notEmpty and: [linhas last withBlanksTrimmed beginsWith: '```']) ifTrue: [linhas removeLast].
		t := String streamContents: [:s | linhas do: [:l | s nextPutAll: l] separatedBy: [s newLine]].
		t := t withBlanksTrimmed].
	^t! !

!ImperiumIA methodsFor: 'motor'!
compila: frase comCatalogo: cartao
	"Devolve codigo Smalltalk (String) ou nil, e deixa ultimaMedida."
	^self subclassResponsibility! !

!ImperiumIA methodsFor: 'motor'!
nome
	^'ia'! !

!ImperiumIA methodsFor: 'motor'!
ultimaMedida
	^ultimaMedida ifNil: [Dictionary new]! !

!ImperiumIA methodsFor: 'motor'!
limite
	^limite ifNil: [90]! !

!ImperiumIA methodsFor: 'motor'!
limite: segundos
	limite := segundos! !

!ImperiumIAClaudeCLI class methodsFor: 'instancia'!
new
	^self basicNew iniciar! !

!ImperiumIAClaudeCLI class methodsFor: 'instancia'!
modelo: umModelo
	^self new modelo: umModelo; yourself! !

!ImperiumIAClaudeCLI methodsFor: 'configuracao'!
iniciar
	modelo := 'haiku'.
	limite := 90.
	semTrafego := true.
	esforco := nil.
	pasta := ((Smalltalk at: #ImperiumWin32 ifAbsent: [nil]) ifNotNil: [:w | w variavel: 'LOCALAPPDATA'] ifNil: ['C:\Temp']) , '\imperium_trabalho\imperium_N\cwd_ia'! !

!ImperiumIAClaudeCLI methodsFor: 'configuracao'!
modelo
	^modelo! !

!ImperiumIAClaudeCLI methodsFor: 'configuracao'!
modelo: umModelo
	modelo := umModelo! !

!ImperiumIAClaudeCLI methodsFor: 'configuracao'!
pasta
	^pasta! !

!ImperiumIAClaudeCLI methodsFor: 'configuracao'!
pasta: umCaminho
	pasta := umCaminho! !

!ImperiumIAClaudeCLI methodsFor: 'configuracao'!
esforco: nivel
	"nil = padrao do modelo; low, medium, high (opcao --effort)."
	esforco := nivel! !

!ImperiumIAClaudeCLI methodsFor: 'configuracao'!
semTrafego: umBooleano
	"true: CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1 (sem telemetria nem verificacao de versao)."
	semTrafego := umBooleano! !

!ImperiumIAClaudeCLI methodsFor: 'configuracao'!
executavel: umCaminho
	executavel := umCaminho! !

!ImperiumIAClaudeCLI methodsFor: 'configuracao'!
executavelReal
	| perfil |
	executavel ifNotNil: [^executavel].
	(ImperiumProcesso localiza: 'claude') ifNotNil: [:c | ^executavel := c].
	perfil := (ImperiumWin32 variavel: 'USERPROFILE') ifNil: [''].
	^executavel := perfil , '\.local\bin\claude.exe'! !

!ImperiumIAClaudeCLI methodsFor: 'motor'!
nome
	^'claude ' , modelo asString! !

!ImperiumIAClaudeCLI methodsFor: 'motor'!
argumentosCom: sistema
	| a |
	a := OrderedCollection new.
	a addAll: {'-p'. '--output-format'. 'json'. '--model'. modelo. '--system-prompt'. sistema. '--tools'. ''.
		'--strict-mcp-config'. '--no-session-persistence'. '--safe-mode'. '--disable-slash-commands'. '--no-chrome'}.
	esforco ifNotNil: [a add: '--effort'; add: esforco].
	^a asArray! !

!ImperiumIAClaudeCLI methodsFor: 'motor'!
compila: frase comCatalogo: cartao
	| d p r |
	d := pasta asDirectoryEntry.
	d exists ifFalse: [d assureExistence].
	p := (ImperiumProcesso programa: self executavelReal argumentos: (self argumentosCom: (ImperiumIA instrucoesCom: cartao)))
		diretorio: pasta; entrada: frase; limite: self limite; maximoDeBytes: 200000; yourself.
	semTrafego ifTrue: [p ambiente: (Dictionary new at: 'CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC' put: '1'; yourself)].
	r := p executa.
	^self interpreta: r saida codigoDeSaida: r codigo milissegundos: (r duracaoMs ifNil: [0]) falha: (r falha ifNil: [r erro])! !

!ImperiumIAClaudeCLI methodsFor: 'motor'!
interpreta: textoJson codigoDeSaida: cod milissegundos: ms falha: textoFalha
	"Le a saida --output-format json do claude -p: codigo (String) ou nil; deixa ultimaMedida (so tempo e tokens; nada de sessao ou credencial)."
	| json u res |
	ultimaMedida := Dictionary new.
	ultimaMedida at: #modelo put: modelo; at: #segundos put: ms / 1000.0.
	json := [Json readFrom: textoJson readStream] on: Error do: [:e | e return: nil].
	(json isNil or: [(json isKindOf: Dictionary) not]) ifTrue: [ | t |
		t := (textoFalha ifNil: ['']) asString.
		ultimaMedida at: #erro put: 'claude -p sem JSON (codigo ' , cod printString , '): ' , (t copyFrom: 1 to: (t size min: 200)).
		^nil].
	u := json at: 'usage' ifAbsent: [Dictionary new].
	ultimaMedida
		at: #entrada put: (u at: 'input_tokens' ifAbsent: [0]);
		at: #cacheCriado put: (u at: 'cache_creation_input_tokens' ifAbsent: [0]);
		at: #cacheLido put: (u at: 'cache_read_input_tokens' ifAbsent: [0]);
		at: #saida put: (u at: 'output_tokens' ifAbsent: [0]);
		at: #msApi put: (json at: 'duration_api_ms' ifAbsent: [0]);
		at: #custo put: (json at: 'total_cost_usd' ifAbsent: [0]).
	res := json at: 'result' ifAbsent: [nil].
	((json at: 'is_error' ifAbsent: [false]) == true or: [res isNil]) ifTrue: [ | t |
		t := (res ifNil: ['']) asString.
		ultimaMedida at: #erro put: 'claude -p devolveu erro: ' , (t copyFrom: 1 to: (t size min: 200)).
		^nil].
	^ImperiumIA limpaCodigo: res asString! !

!ImperiumIARoteiro class methodsFor: 'instancia'!
new
	^self basicNew setRespostas! !

!ImperiumIARoteiro methodsFor: 'motor'!
setRespostas
	respostas := Dictionary new.
	chamadas := 0.
	limite := 5! !

!ImperiumIARoteiro methodsFor: 'motor'!
quando: frase responda: codigo
	"Roteiro: frase (normalizada) -> codigo. Para correcao: a chave frase , ' +corrige' vale quando o pedido traz a tentativa anterior."
	respostas at: (ImperiumMemoriaDeFrases normaliza: frase) put: codigo! !

!ImperiumIARoteiro methodsFor: 'motor'!
chamadas
	^chamadas! !

!ImperiumIARoteiro methodsFor: 'motor'!
nome
	^'roteiro'! !

!ImperiumIARoteiro methodsFor: 'motor'!
compila: frase comCatalogo: cartao
	"Motor sem IA (testes e uso sem rede): devolve o codigo do roteiro para a primeira linha do pedido."
	| primeira chave |
	chamadas := chamadas + 1.
	primeira := frase lines isEmpty ifTrue: [''] ifFalse: [frase lines first].
	chave := ImperiumMemoriaDeFrases normaliza: primeira.
	ultimaMedida := Dictionary new.
	ultimaMedida at: #modelo put: 'roteiro'; at: #segundos put: 0; at: #entrada put: 0; at: #saida put: 0.
	(frase includesSubString: 'Tentativa anterior') ifTrue: [
		(respostas at: chave , ' corrige' ifAbsent: [nil]) ifNotNil: [:c | ^c]].
	^respostas at: chave ifAbsent: ['NAO SEI: fora do roteiro']! !

!ImperiumRespostaNatural class methodsFor: 'instancia'!
tipo: t
	^self new setTipo: t! !

!ImperiumRespostaNatural class methodsFor: 'instancia'!
ok: v codigo: c origem: o
	^(self tipo: #ok) valor: v; codigo: c; origem: o; yourself! !

!ImperiumRespostaNatural class methodsFor: 'instancia'!
recusa: m codigo: c origem: o
	^(self tipo: #recusa) motivo: m; codigo: c; origem: o; yourself! !

!ImperiumRespostaNatural class methodsFor: 'instancia'!
erro: m codigo: c origem: o
	^(self tipo: #erro) motivo: m; codigo: c; origem: o; yourself! !

!ImperiumRespostaNatural class methodsFor: 'instancia'!
naoSei: m codigo: c origem: o
	^(self tipo: #naoSei) motivo: m; codigo: c; origem: o; yourself! !

!ImperiumRespostaNatural class methodsFor: 'instancia'!
confirmar: umId codigo: c acoes: a origem: o
	^(self tipo: #confirmar) id: umId; codigo: c; acoes: a; origem: o; yourself! !

!ImperiumRespostaNatural methodsFor: 'acesso'!
setTipo: t
	tipo := t. corte := 600. mostraOrigem := true. medidas := OrderedCollection new! !

!ImperiumRespostaNatural methodsFor: 'acesso'!
tipo
	^tipo! !

!ImperiumRespostaNatural methodsFor: 'acesso'!
valor
	^valor! !

!ImperiumRespostaNatural methodsFor: 'acesso'!
valor: v
	valor := v! !

!ImperiumRespostaNatural methodsFor: 'acesso'!
codigo
	^codigo! !

!ImperiumRespostaNatural methodsFor: 'acesso'!
codigo: c
	codigo := c! !

!ImperiumRespostaNatural methodsFor: 'acesso'!
origem
	^origem! !

!ImperiumRespostaNatural methodsFor: 'acesso'!
origem: o
	origem := o! !

!ImperiumRespostaNatural methodsFor: 'acesso'!
motivo
	^motivo! !

!ImperiumRespostaNatural methodsFor: 'acesso'!
motivo: m
	motivo := m! !

!ImperiumRespostaNatural methodsFor: 'acesso'!
id
	^id! !

!ImperiumRespostaNatural methodsFor: 'acesso'!
id: x
	id := x! !

!ImperiumRespostaNatural methodsFor: 'acesso'!
acoes
	^acoes! !

!ImperiumRespostaNatural methodsFor: 'acesso'!
acoes: a
	acoes := a! !

!ImperiumRespostaNatural methodsFor: 'acesso'!
ms
	^ms! !

!ImperiumRespostaNatural methodsFor: 'acesso'!
ms: n
	ms := n! !

!ImperiumRespostaNatural methodsFor: 'acesso'!
medidas
	^medidas! !

!ImperiumRespostaNatural methodsFor: 'acesso'!
medidas: m
	medidas := m! !

!ImperiumRespostaNatural methodsFor: 'acesso'!
frase
	^frase! !

!ImperiumRespostaNatural methodsFor: 'acesso'!
frase: f
	frase := f! !

!ImperiumRespostaNatural methodsFor: 'acesso'!
corte: n
	corte := n! !

!ImperiumRespostaNatural methodsFor: 'acesso'!
mostraOrigem: b
	mostraOrigem := b! !

!ImperiumRespostaNatural methodsFor: 'acesso'!
ok
	^tipo = #ok! !

!ImperiumRespostaNatural methodsFor: 'texto'!
textoDoValor
	| v |
	v := valor.
	v isString ifTrue: [^v].
	(v isKindOf: Fraction) ifTrue: [^v asFloat printString].
	(v class name = #ImperiumSaida) ifTrue: [^v printString , (String with: Character lf) , v amostra].
	(v isKindOf: Collection) ifTrue: [ | n |
		n := 0.
		^String streamContents: [:s |
			v do: [:x |
				n := n + 1.
				n <= 20 ifTrue: [
					n > 1 ifTrue: [s nextPut: Character lf].
					s nextPutAll: (x isString ifTrue: [x] ifFalse: [x printStringLimitedTo: 200])]].
			n > 20 ifTrue: [s nextPut: Character lf; nextPutAll: '... (+'; print: n - 20; nextPutAll: ' itens)'].
			n = 0 ifTrue: [s nextPutAll: '(vazio)']]].
	^v printStringLimitedTo: corte + 50! !

!ImperiumRespostaNatural methodsFor: 'texto'!
rodape
	| s m |
	mostraOrigem ifFalse: [^''].
	s := ' [' , (origem ifNil: ['?']).
	ms ifNotNil: [s := s , ' ' , ms printString , ' ms'].
	medidas isEmpty ifFalse: [ | e o |
		e := 0. o := 0.
		medidas do: [:x | e := e + (x at: #entrada ifAbsent: [0]) + (x at: #cacheCriado ifAbsent: [0]) + (x at: #cacheLido ifAbsent: [0]). o := o + (x at: #saida ifAbsent: [0])].
		m := medidas size > 1 ifTrue: [', ' , medidas size printString , ' chamadas'] ifFalse: [''].
		s := s , ', tokens ' , e printString , '+' , o printString , m].
	^s , ']'! !

!ImperiumRespostaNatural methodsFor: 'texto'!
corta: t
	t size <= corte ifTrue: [^t].
	^(t copyFrom: 1 to: corte) , '... (+' , (t size - corte) printString , ' caracteres)'! !

!ImperiumRespostaNatural methodsFor: 'texto'!
texto
	| lf |
	lf := String with: Character lf.
	tipo = #ok ifTrue: [^(self corta: self textoDoValor) , self rodape].
	tipo = #confirmar ifTrue: [
		^'CONFIRMAR ' , id , ': ' , (String streamContents: [:s | acoes do: [:a | s nextPutAll: a] separatedBy: [s nextPutAll: '; ']]) , self rodape , lf ,
			'codigo: ' , (self corta: codigo) , lf , 'para executar: ImperiumNatural confirma: ''' , id , ''''].
	tipo = #recusa ifTrue: [^'RECUSADO: ' , (self corta: motivo) , (codigo ifNil: [''] ifNotNil: [:c | lf , 'codigo: ' , ((c size > 300) ifTrue: [(c copyFrom: 1 to: 300) , '...'] ifFalse: [c])]) , self rodape].
	tipo = #naoSei ifTrue: [^'NAO SEI: ' , (self corta: motivo) , self rodape].
	^'ERRO: ' , (self corta: motivo asString) , self rodape! !

!ImperiumRespostaNatural methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: self texto! !

!ImperiumNatural class methodsFor: 'instancia'!
padrao
	^Padrao ifNil: [Padrao := self new iniciar]! !

!ImperiumNatural class methodsFor: 'instancia'!
reinicia
	"Esquece o estado em memoria (pendentes, configuracao); o arquivo de frases fica."
	Padrao := nil.
	^self padrao! !

!ImperiumNatural class methodsFor: 'uso'!
diga: umTexto
	^self padrao diga: umTexto! !

!ImperiumNatural class methodsFor: 'uso'!
respondeTexto: umTexto
	"String pronta para o servidor (rota /diga)."
	^[(self padrao diga: umTexto) texto] on: Error do: [:e | 'ERRO: ' , e description]! !

!ImperiumNatural class methodsFor: 'uso'!
confirma: umId
	^self padrao confirma: umId! !

!ImperiumNatural class methodsFor: 'uso'!
cancela: umId
	^self padrao cancela: umId! !

!ImperiumNatural class methodsFor: 'uso'!
pendentes
	^self padrao pendentesTexto! !

!ImperiumNatural class methodsFor: 'uso'!
esquece: umaFrase
	^self padrao esquece: umaFrase! !

!ImperiumNatural class methodsFor: 'uso'!
frases
	^self padrao frasesTexto! !

!ImperiumNatural class methodsFor: 'uso'!
ia
	^self padrao ia! !

!ImperiumNatural class methodsFor: 'uso'!
ia: umMotor
	self padrao ia: umMotor! !

!ImperiumNatural class methodsFor: 'uso'!
corte: n
	self padrao corte: n! !

!ImperiumNatural class methodsFor: 'uso'!
arquivoDeFrases: caminho
	self padrao memoria: (ImperiumMemoriaDeFrases arquivo: caminho)! !

!ImperiumNatural class methodsFor: 'uso'!
ultima
	^self padrao ultima! !

!ImperiumNatural class methodsFor: 'uso'!
ultimaFicha
	"A ultima resposta em linhas: frase, tipo, origem, ms, tokens, codigo (para demonstracao e conferencia)."
	| r lf |
	r := self padrao ultima.
	r ifNil: [^'nenhuma resposta ainda'].
	lf := String with: Character lf.
	^'frase: ' , r frase asString , lf , 'tipo: ' , r tipo , lf , 'origem: ' , r origem asString , lf , 'ms: ' , r ms printString , lf ,
		'chamadas a IA: ' , r medidas size printString ,
		(String streamContents: [:s | r medidas do: [:m |
			s nextPutAll: ' ['; nextPutAll: (m at: #modelo ifAbsent: ['?']) asString;
				nextPutAll: ' '; nextPutAll: ((m at: #segundos ifAbsent: [0]) asFloat printStringFractionDigits: 2); nextPutAll: ' s, entrada ';
				print: (m at: #entrada ifAbsent: [0]); nextPutAll: ' + cache criado '; print: (m at: #cacheCriado ifAbsent: [0]);
				nextPutAll: ' + cache lido '; print: (m at: #cacheLido ifAbsent: [0]); nextPutAll: ', saida '; print: (m at: #saida ifAbsent: [0]); nextPut: $]]]) , lf ,
		(r medidas isEmpty ifTrue: [''] ifFalse: ['enviado a IA: ' , (self padrao ultimoPedido ifNil: ['']) asString , lf]) , 'codigo: ' , (r codigo ifNil: ['(nenhum)'] ifNotNil: [:c | c])! !

!ImperiumNatural class methodsFor: 'uso'!
catalogo
	^ImperiumCatalogo atual! !

!ImperiumNatural class methodsFor: 'uso'!
valida: codigo
	^ImperiumValidador valida: codigo! !

!ImperiumNatural methodsFor: 'configuracao'!
iniciar
	memoria := ImperiumMemoriaDeFrases arquivo: ImperiumMemoriaDeFrases arquivoPadrao.
	ia := ImperiumIAClaudeCLI new.
	pendentes := Dictionary new.
	contador := 0.
	corte := 600.
	limiteLeitura := 30.
	limiteEscrita := 120.
	tentativas := 1.
	mostraOrigem := true.
	seletorDaFrase := #impNatural:.
	validade := 15 * 60 * 1000.
	anonimiza := true! !

!ImperiumNatural methodsFor: 'configuracao'!
memoria
	^memoria! !

!ImperiumNatural methodsFor: 'configuracao'!
memoria: umaMemoria
	memoria := umaMemoria! !

!ImperiumNatural methodsFor: 'configuracao'!
ia
	^ia! !

!ImperiumNatural methodsFor: 'configuracao'!
ia: umMotor
	ia := umMotor! !

!ImperiumNatural methodsFor: 'configuracao'!
corte: n
	corte := n! !

!ImperiumNatural methodsFor: 'configuracao'!
tentativas: n
	"Quantas vezes a IA pode corrigir o proprio codigo (recusado ou com erro). Padrao 1."
	tentativas := n! !

!ImperiumNatural methodsFor: 'configuracao'!
limiteLeitura: segundos
	limiteLeitura := segundos! !

!ImperiumNatural methodsFor: 'configuracao'!
mostraOrigem: b
	mostraOrigem := b! !

!ImperiumNatural methodsFor: 'configuracao'!
seletorDaFrase: umSeletor
	seletorDaFrase := umSeletor! !

!ImperiumNatural methodsFor: 'configuracao'!
ultima
	^ultima! !

!ImperiumNatural methodsFor: 'uso'!
diga: umTexto
	| t0 r |
	t0 := Time millisecondClockValue.
	r := [self responde: umTexto] on: Error do: [:e | e return: (ImperiumRespostaNatural erro: 'erro interno: ' , e description codigo: nil origem: 'imperium')].
	r ms: Time millisecondClockValue - t0; corte: corte; mostraOrigem: mostraOrigem; frase: umTexto.
	ultima := r.
	^r! !

!ImperiumNatural methodsFor: 'uso'!
responde: umTexto
	| t norma achado |
	t := umTexto ifNil: [''] ifNotNil: [umTexto asString withBlanksTrimmed].
	t isEmpty ifTrue: [^ImperiumRespostaNatural recusa: 'texto vazio' codigo: nil origem: 'imperium'].
	norma := (ImperiumMemoriaDeFrases normaliza: t) substrings.
	(norma size = 2 and: [#('confirma' 'confirmo' 'confirmar') includes: norma first]) ifTrue: [^self confirma: (norma at: 2)].
	(norma size = 2 and: [#('cancela' 'cancelo' 'cancelar') includes: norma first]) ifTrue: [^self cancela: (norma at: 2)].
	achado := memoria procura: t.
	achado ifNotNil: [^self executaCodigo: achado first frase: t origem: 'memoria' aprender: false].
	(self tentaFrase: t) ifNotNil: [:r | ^r].
	^self viaIA: t! !

!ImperiumNatural methodsFor: 'uso'!
tentaFrase: t
	"Passo b. Se ImperiumFrase (agente L) tiver impNatural:, usa: nil = nao entendeu; String = codigo Smalltalk (passa pelo validador).
	 Senao, se houver ImperiumLinguagem, tenta compilar o texto como frase ou ficha do L: compilou e so le (banco, pasta, arquivo) -> roda;
	 tem fonte de comando -> pede confirmacao. Nao compilou -> nil (segue para a IA)."
	| c r resp |
	c := Smalltalk at: #ImperiumFrase ifAbsent: [^nil].
	(c respondsTo: seletorDaFrase) ifFalse: [^self tentaLinguagem: t].
	r := [c perform: seletorDaFrase with: t] on: Error do: [:e | e return: nil].
	r ifNil: [^nil].
	r isString ifFalse: [^ImperiumRespostaNatural ok: r codigo: nil origem: 'ImperiumFrase'].
	resp := self executaCodigo: r frase: t origem: 'ImperiumFrase' aprender: false.
	(resp tipo = #recusa or: [resp tipo = #erro]) ifTrue: [^nil].
	^resp! !

!ImperiumNatural methodsFor: 'uso'!
tentaLinguagem: t
	| lang prog valor |
	lang := Smalltalk at: #ImperiumLinguagem ifAbsent: [^nil].
	prog := [lang compilar: t] on: Error do: [:e | e return: nil].
	prog ifNil: [^nil].
	(self temComando: prog) ifTrue: [ | codigo |
		codigo := 'ImperiumLinguagem rodar: ' , t printString.
		^self executaCodigo: codigo frase: t origem: 'linguagem L' aprender: false].
	valor := [prog rodar] on: Error do: [:e | e return: nil].
	valor ifNil: [^nil].
	((valor isString) and: [valor beginsWith: 'ERRO']) ifTrue: [^nil].
	^ImperiumRespostaNatural ok: valor codigo: '(linguagem L) ' , t origem: 'linguagem L'! !

!ImperiumNatural methodsFor: 'uso'!
temComando: prog
	"Procura, no grafo do programa compilado pelo L, uma fonte de comando (rode ...). Limite de 3000 objetos."
	| fila vistos n alvo |
	alvo := Smalltalk at: #ImperiumFonteComando ifAbsent: [^false].
	fila := OrderedCollection with: prog.
	vistos := IdentitySet new.
	n := 0.
	[fila notEmpty and: [n < 3000]] whileTrue: [ | o |
		o := fila removeFirst.
		((vistos includes: o) or: [o isNil or: [o isString or: [o isNumber or: [o isSymbol]]]]) ifFalse: [
			vistos add: o.
			n := n + 1.
			(o isKindOf: alvo) ifTrue: [^true].
			(o isKindOf: Collection)
				ifTrue: [(o isKindOf: Dictionary) ifTrue: [fila addAll: o values] ifFalse: [fila addAll: o asArray]]
				ifFalse: [((o class category ifNil: ['']) beginsWith: 'Imperium-Linguagem') ifTrue: [
					1 to: o class instSize do: [:i | fila add: (o instVarAt: i)]]]]].
	^n >= 3000! !

!ImperiumNatural methodsFor: 'uso'!
viaIA: t
	"Os caminhos da frase vao a IA trocados por genericos (C:\exemplo1, C:\exemplo2.txt...) e voltam trocados de novo aqui:
	 a IA de fora nunca ve o caminho real (nem o nome do usuario que ele carrega)."
	| cartao pedido codigo real tentativa resp medidas lf pares |
	ia ifNil: [^ImperiumRespostaNatural naoSei: 'nenhum motor de IA configurado' codigo: nil origem: 'imperium'].
	lf := String with: Character lf.
	cartao := ImperiumCatalogo atual cartao.
	medidas := OrderedCollection new.
	pares := self paresAnonimos: t.
	pedido := self troca: t pares: pares paraGenerico: true.
	tentativa := 0.
	[ultimoPedido := pedido.
	 codigo := ia compila: pedido comCatalogo: cartao.
	 medidas add: ia ultimaMedida copy.
	 real := codigo ifNotNil: [self troca: codigo pares: pares paraGenerico: false].
	 codigo isNil
		ifTrue: [resp := ImperiumRespostaNatural erro: 'IA falhou: ' , (ia ultimaMedida at: #erro ifAbsent: ['?']) codigo: nil origem: 'IA ' , ia nome]
		ifFalse: [(codigo beginsWith: 'NAO SEI')
			ifTrue: [resp := ImperiumRespostaNatural naoSei: (self textoNaoSei: real) codigo: nil origem: 'IA ' , ia nome]
			ifFalse: [resp := self executaCodigo: real frase: t origem: 'IA ' , ia nome aprender: true]].
	 codigo notNil and: [(resp tipo = #recusa or: [resp tipo = #erro]) and: [tentativa < tentativas]]]
		whileTrue: [
			tentativa := tentativa + 1.
			pedido := (self troca: t pares: pares paraGenerico: true) , lf , lf , 'Tentativa anterior:' , lf , codigo , lf , 'Problema: ' ,
				(self troca: resp motivo asString pares: pares paraGenerico: true) , lf , 'Corrija (ou NAO SEI: motivo).'].
	resp medidas: medidas.
	^resp! !

!ImperiumNatural methodsFor: 'uso'!
textoNaoSei: real
	"'NAO SEI: motivo' -> 'motivo'. Tira so o rotulo e os dois-pontos dele; os do motivo ficam (C:\pasta continua C:\pasta)."
	| r |
	r := (real copyFrom: (8 min: real size + 1) to: real size) withBlanksTrimmed.
	(r notEmpty and: [r first = $:]) ifTrue: [r := (r copyFrom: 2 to: r size) withBlanksTrimmed].
	^r! !

!ImperiumNatural methodsFor: 'anonimizacao'!
paresAnonimos: t
	"real -> generico para cada caminho da frase, do mais longo ao mais curto (um caminho pode conter outro)."
	| m pares n |
	pares := OrderedCollection new.
	anonimiza == false ifTrue: [^pares].
	m := ImperiumMemoriaDeFrases molde: t.
	n := 0.
	((1 to: (m at: 2) size) select: [:i | ((m at: 3) at: i) = #caminho]) do: [:i | | real ultimo ext ts |
		real := (m at: 2) at: i.
		(pares anySatisfy: [:a | a key = real]) ifFalse: [
			n := n + 1.
			ts := real findTokens: '\/'.
			ultimo := ts isEmpty ifTrue: [''] ifFalse: [ts last].
			ext := (ultimo includes: $.) ifTrue: [ultimo copyFrom: (ultimo lastIndexOf: $.) to: ultimo size] ifFalse: [''].
			pares add: real -> ('C:\exemplo' , n printString , ext)]].
	^(pares asSortedCollection: [:a :b | a key size >= b key size]) asOrderedCollection! !

!ImperiumNatural methodsFor: 'anonimizacao'!
troca: texto pares: pares paraGenerico: ida
	"ida: real -> generico (texto que vai a IA). volta: generico -> real (codigo que veio), com as aspas do real dobradas, pois o caminho cai dentro de texto literal."
	| r lista |
	r := texto.
	ida
		ifTrue: [pares do: [:a | r := r copyReplaceAll: a key with: a value]]
		ifFalse: [
			lista := pares asSortedCollection: [:a :b | a value size >= b value size].
			lista do: [:a | | real |
				real := String streamContents: [:s | a key do: [:ch | s nextPut: ch. ch = $' ifTrue: [s nextPut: $']]].
				r := r copyReplaceAll: a value with: real]].
	^r! !

!ImperiumNatural methodsFor: 'anonimizacao'!
anonimiza: umBooleano
	"true (padrao): caminhos da frase vao a IA como C:\exemplo1...; false: vao como estao."
	anonimiza := umBooleano! !

!ImperiumNatural methodsFor: 'anonimizacao'!
ultimoPedido
	"O texto que foi a IA na ultima frase nova (para conferir o que saiu do computador)."
	^ultimoPedido! !

!ImperiumNatural methodsFor: 'uso'!
executaCodigo: codigo frase: t origem: o aprender: aprender
	| v |
	v := ImperiumValidador valida: codigo.
	v aprovado ifFalse: [^ImperiumRespostaNatural recusa: v motivosTexto codigo: codigo origem: o].
	v escrita ifTrue: [^self pedeConfirmacao: codigo frase: t veredito: v origem: o aprender: aprender].
	^self roda: codigo frase: t origem: o aprender: aprender limite: limiteLeitura escrita: false! !

!ImperiumNatural methodsFor: 'uso'!
roda: codigo frase: t origem: o aprender: aprender limite: segundos escrita: ehEscrita
	| valor ok erro |
	ok := true.
	valor := [[[Compiler evaluate: codigo]
		valueWithin: segundos seconds onTimeout: [ok := false. erro := 'tempo esgotado (' , segundos printString , ' s)'. nil]]
			on: Warning do: [:w | w resume: nil]]
			on: Error do: [:e | ok := false. erro := e class name , ': ' , (e messageText ifNil: [e description]) asString. e return: nil].
	ok ifFalse: [^ImperiumRespostaNatural erro: erro codigo: codigo origem: o].
	aprender ifTrue: [[memoria aprende: t codigo: codigo escrita: ehEscrita origem: o] on: Error do: [:e | nil]].
	^ImperiumRespostaNatural ok: valor codigo: codigo origem: o! !

!ImperiumNatural methodsFor: 'confirmacao'!
pedeConfirmacao: codigo frase: t veredito: v origem: o aprender: aprender
	| umId |
	self limpaVencidos.
	contador := contador + 1.
	umId := 'c' , contador printString.
	pendentes at: umId put: (Dictionary new
		at: #codigo put: codigo; at: #frase put: t; at: #origem put: o; at: #aprender put: aprender;
		at: #quando put: Time millisecondClockValue; at: #acoes put: v acoes; yourself).
	^ImperiumRespostaNatural confirmar: umId codigo: codigo acoes: v acoes origem: o! !

!ImperiumNatural methodsFor: 'confirmacao'!
limpaVencidos
	| agora |
	agora := Time millisecondClockValue.
	(pendentes keys select: [:k | agora - ((pendentes at: k) at: #quando) > validade]) do: [:k | pendentes removeKey: k]! !

!ImperiumNatural methodsFor: 'confirmacao'!
confirma: umId
	| p v r t0 |
	t0 := Time millisecondClockValue.
	self limpaVencidos.
	p := pendentes removeKey: umId asString ifAbsent: [nil].
	p ifNil: [^(ImperiumRespostaNatural recusa: 'nada pendente com o id ' , umId asString , ' (vence em 15 min)' codigo: nil origem: 'confirmacao') corte: corte; yourself].
	v := ImperiumValidador valida: (p at: #codigo).
	v aprovado ifFalse: [^ImperiumRespostaNatural recusa: v motivosTexto codigo: (p at: #codigo) origem: 'confirmacao'].
	r := self roda: (p at: #codigo) frase: (p at: #frase) origem: 'confirmado (' , (p at: #origem) , ')' aprender: (p at: #aprender) limite: limiteEscrita escrita: true.
	r ms: Time millisecondClockValue - t0; corte: corte; mostraOrigem: mostraOrigem.
	ultima := r.
	^r! !

!ImperiumNatural methodsFor: 'confirmacao'!
cancela: umId
	| p |
	p := pendentes removeKey: umId asString ifAbsent: [nil].
	p ifNil: [^ImperiumRespostaNatural recusa: 'nada pendente com o id ' , umId asString codigo: nil origem: 'confirmacao'].
	^ImperiumRespostaNatural ok: 'cancelado ' , umId asString codigo: nil origem: 'confirmacao'! !

!ImperiumNatural methodsFor: 'confirmacao'!
pendentes
	^pendentes! !

!ImperiumNatural methodsFor: 'confirmacao'!
pendentesTexto
	self limpaVencidos.
	pendentes isEmpty ifTrue: [^'nada pendente'].
	^String streamContents: [:s |
		pendentes keys asSortedCollection do: [:k | | p |
			p := pendentes at: k.
			s nextPutAll: k; nextPutAll: ': '; nextPutAll: (p at: #frase); nextPutAll: ' -> '.
			(p at: #acoes) do: [:a | s nextPutAll: a] separatedBy: [s nextPutAll: '; ']]
			separatedBy: [s nextPut: Character lf]]! !

!ImperiumNatural methodsFor: 'memoria'!
esquece: umaFrase
	| n |
	n := memoria esquece: umaFrase.
	^n = 0 ifTrue: ['nao estava na memoria'] ifFalse: ['esquecida (' , n printString , ')']! !

!ImperiumNatural methodsFor: 'memoria'!
frasesTexto
	memoria size = 0 ifTrue: [^'nenhuma frase aprendida'].
	^String streamContents: [:s |
		memoria frases keys asSortedCollection do: [:k | | e |
			e := memoria frases at: k.
			s nextPutAll: k.
			(e at: 'escrita' ifAbsent: [false]) == true ifTrue: [s nextPutAll: ' [E]'].
			s nextPutAll: ' -> '; nextPutAll: (e at: 'codigo')]
			separatedBy: [s nextPut: Character lf]]! !

!ImperiumNatural methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'ImperiumNatural: '; print: memoria size; nextPutAll: ' frases aprendidas, '; print: pendentes size; nextPutAll: ' pendentes, motor '; nextPutAll: (ia ifNil: ['nenhum'] ifNotNil: [:m | m nome])! !
