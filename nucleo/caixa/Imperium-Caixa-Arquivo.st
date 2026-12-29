'Imperium-Caixa-Arquivo: hash de arquivo (ImperiumHash), caminhos (ImperiumCaminho), listagem de pasta (ImperiumListagem, ImperiumItem) e inventário com comparação (ImperiumInventario, ImperiumComparacao). 26/12/2026.'!

Object subclass: #ImperiumHash
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Caixa'!

Object subclass: #ImperiumCaminho
	instanceVariableNames: ''
	classVariableNames: 'Executaveis'
	poolDictionaries: ''
	category: 'Imperium-Caixa'!

Object subclass: #ImperiumItem
	instanceVariableNames: 'caminho relativo ehPasta desvio tamanho quando'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Caixa'!

Object subclass: #ImperiumListagem
	instanceVariableNames: 'pasta recursiva filtro recentes minimoMb itens'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Caixa'!

Object subclass: #ImperiumInventario
	instanceVariableNames: 'pasta saida comHash retoma excluidos permiteDentro registros gravados pulados erros bytesHash duracaoMs'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Caixa'!

Object subclass: #ImperiumComparacao
	instanceVariableNames: 'antes depois a b incluidos excluidos alterados movidos soData'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Caixa'!

!ImperiumHash commentStamp: 'W01 26/Dec/2026' prior: 0!
Hash em hexadecimal minúsculo (lado da classe), pelo BCrypt do Windows, lendo o arquivo em pedaços de 1 MB: arquivo: (SHA-256), arquivo:algoritmo: (#sha256 #sha1 #md5), texto: bytes:, ficha: (hash, tamanho e data), iguais:e:. Arquivo do Drive que está só na nuvem é baixado ao ler.!

!ImperiumCaminho commentStamp: 'W01 26/Dec/2026' prior: 0!
Caminhos do Windows (lado da classe): absoluto: real: (resolve junção: C:\dados vira o destino real dela) mesmo:que: confereSaida:entradas: livre: nome: pastaDe: semExtensao: extensao: junta:com: existe: ehPasta: garantePasta: executavel: tmp:.!

!ImperiumItem commentStamp: 'W01 26/Dec/2026' prior: 0!
Um arquivo ou pasta de uma ImperiumListagem: nome caminho relativo ehPasta tamanho data quando (data do Windows em 100 ns, UTC). Aceita ImperiumLista maiores: recentes: soma:.!

!ImperiumListagem commentStamp: 'W01 26/Dec/2026' prior: 0!
Conteúdo de uma pasta por uma varredura só do Windows (nome, tamanho e data numa chamada; não abre nem baixa arquivo; data em 100 ns). (ImperiumListagem em: 'C:\x') recursiva; filtro: '*.pdf'; recentes: 5; minimoMb: 1; itens | texto | tabela | tamanho.!

!ImperiumInventario commentStamp: 'W01 26/Dec/2026' prior: 0!
Inventário de pasta em CSV (caminho relativo, tamanho, data, SHA-256), retomável. (ImperiumInventario de: pasta em: csv) comHash; retoma; excluir: '*.tmp'; roda. Comparar dois: ImperiumInventario compara: antes com: depois (ImperiumComparacao).!

!ImperiumComparacao commentStamp: 'W01 26/Dec/2026' prior: 0!
Diferença entre dois inventários em CSV: incluidos excluidos alterados movidos soData resumo texto (Markdown) gravar:. Movido = mesmo SHA-256 (sem hash, mesmo nome e tamanho) em outro caminho.!

!ImperiumHash class methodsFor: 'calcular'!
arquivo: umCaminho
	^self arquivo: umCaminho algoritmo: #sha256! !

!ImperiumHash class methodsFor: 'calcular'!
arquivo: umCaminho algoritmo: qual
	^self algoritmo: qual alimenta: [:soma | ImperiumCaixaWin blocosDe: umCaminho do: soma]! !

!ImperiumHash class methodsFor: 'calcular'!
texto: umTexto
	"SHA-256 dos bytes UTF-8"
	^self bytes: (ImperiumTexto bytesDe: umTexto) algoritmo: #sha256! !

!ImperiumHash class methodsFor: 'calcular'!
bytes: b algoritmo: qual
	^self algoritmo: qual alimenta: [:soma | soma value: b value: b size]! !

!ImperiumHash class methodsFor: 'calcular'!
iguais: a e: b
	"true se os dois arquivos têm o mesmo conteúdo (tamanho primeiro, depois SHA-256)"
	^(ImperiumItem em: a) tamanho = (ImperiumItem em: b) tamanho and: [(self arquivo: a) = (self arquivo: b)]! !

!ImperiumHash class methodsFor: 'calcular'!
ficha: umCaminho
	"'hash tamanho data', como o sha_arquivo.py"
	| i |
	i := ImperiumItem em: umCaminho.
	^(self arquivo: umCaminho) , ' ' , i tamanho printString , ' ' , (ImperiumBr momentoIso: i quando)! !

!ImperiumHash class methodsFor: 'private'!
algoritmo: qual alimenta: umBloco
	| par hb h saida |
	par := (Dictionary new at: #sha256 put: #(16r41 32); at: #sha1 put: #(16r31 20); at: #md5 put: #(16r21 16); yourself)
		at: qual asSymbol ifAbsent: [^ImperiumErro signal: 'ImperiumHash: algoritmo desconhecido (' , qual asString , '); use sha256, sha1 ou md5'].
	hb := ByteArray new: 8.
	(ImperiumCaixaWin criaHash: par first em: hb objeto: nil tamanho: 0 segredo: nil tamanho: 0 flags: 0) = 0
		ifFalse: [^ImperiumErro signal: 'ImperiumHash: o Windows não abriu o cálculo'].
	h := hb int64At: 1.
	saida := ByteArray new: par second.
	[umBloco value: [:b :n | n > 0 ifTrue: [
		(ImperiumCaixaWin somaHash: h dados: b tamanho: n flags: 0) = 0 ifFalse: [ImperiumErro signal: 'ImperiumHash: falha no cálculo']]].
	 (ImperiumCaixaWin terminaHash: h em: saida tamanho: saida size flags: 0) = 0 ifFalse: [ImperiumErro signal: 'ImperiumHash: falha no fim do cálculo']]
		ensure: [ImperiumCaixaWin destroiHash: h].
	^String streamContents: [:ws |
		saida do: [:b | ws nextPut: ('0123456789abcdef' at: b // 16 + 1); nextPut: ('0123456789abcdef' at: b \\ 16 + 1)]]! !

!ImperiumCaminho class methodsFor: 'resolver'!
absoluto: umCaminho
	"Completo, com barras do Windows, sem . nem .. e sem barra no fim (menos na raiz)"
	| buf n t |
	buf := ByteArray new: 65536.
	n := ImperiumCaixaWin completo: (ImperiumCaixaWin w: umCaminho) tamanho: 32767 em: buf parte: nil.
	t := n = 0 ifTrue: [umCaminho asString] ifFalse: [ImperiumCaixaWin texto: buf desde: 1 caracteres: n].
	[t size > 3 and: [t last = $\]] whileTrue: [t := t copyFrom: 1 to: t size - 1].
	^t! !

!ImperiumCaminho class methodsFor: 'resolver'!
longo: umCaminho
	"Prefixo \\?\ quando o caminho passa do limite antigo de 260 caracteres"
	umCaminho size < 240 ifTrue: [^umCaminho].
	^self prefixado: umCaminho! !

!ImperiumCaminho class methodsFor: 'private'!
prefixado: umCaminho
	| t |
	(umCaminho beginsWith: '\\?\') ifTrue: [^umCaminho].
	t := self absoluto: umCaminho.
	^(t beginsWith: '\\') ifTrue: ['\\?\UNC\' , (t copyFrom: 3 to: t size)] ifFalse: ['\\?\' , t]! !

!ImperiumCaminho class methodsFor: 'resolver'!
real: umCaminho
	"Resolve junções e links; do que não existe, resolve a parte que existe e acrescenta o resto"
	| c resto i r |
	c := self absoluto: umCaminho.
	resto := ''.
	[(r := self nomeFinal: c) isNil] whileTrue: [
		i := c lastIndexOf: $\.
		(i = 0 or: [c size <= 3]) ifTrue: [^c , (resto copyFrom: 1 to: resto size)].
		resto := (c copyFrom: i to: c size) , resto.
		c := c copyFrom: 1 to: i - 1.
		c size = 2 ifTrue: [c := c , '\'. resto := resto copyFrom: 2 to: resto size]].
	(r last = $\ and: [resto notEmpty and: [resto first = $\]]) ifTrue: [r := r copyFrom: 1 to: r size - 1].
	^r , resto! !

!ImperiumCaminho class methodsFor: 'private'!
nomeFinal: umCaminho
	| h buf n t |
	h := ImperiumCaixaWin abre: (ImperiumCaixaWin w: (self longo: umCaminho)) acesso: 0 partilha: 7 seguranca: nil criacao: 3 flags: 16r02000000 modelo: 0.
	h = -1 ifTrue: [^nil].
	buf := ByteArray new: 65536.
	[n := ImperiumCaixaWin nomeFinal: h em: buf tamanho: 32767 flags: 0] ensure: [ImperiumWin32 fecha: h].
	(n = 0 or: [n > 32767]) ifTrue: [^nil].
	t := ImperiumCaixaWin texto: buf desde: 1 caracteres: n.
	(t beginsWith: '\\?\UNC\') ifTrue: [^'\\' , (t copyFrom: 9 to: t size)].
	(t beginsWith: '\\?\') ifTrue: [^t copyFrom: 5 to: t size].
	^t! !

!ImperiumCaminho class methodsFor: 'resolver'!
mesmo: a que: b
	"true se os dois caminhos são o mesmo arquivo, também através de junção"
	^(ImperiumNome minusculas: (self real: a)) = (ImperiumNome minusculas: (self real: b))! !

!ImperiumCaminho class methodsFor: 'guardas'!
confereSaida: saida entradas: lista
	"ImperiumErro se a saída for uma das entradas (nil na lista é ignorado)"
	lista do: [:e | (e notNil and: [self mesmo: saida que: e]) ifTrue: [
		^ImperiumErro signal: 'a saída não pode ser a própria entrada (' , saida , ')']].
	^saida! !

!ImperiumCaminho class methodsFor: 'guardas'!
livre: umCaminho
	"O próprio caminho se não existir; senão 'nome (2).ext', 'nome (3).ext'..."
	| base ext i c |
	(self existe: umCaminho) ifFalse: [^umCaminho].
	base := self semExtensao: umCaminho.
	ext := umCaminho copyFrom: base size + 1 to: umCaminho size.
	i := 2.
	[self existe: (c := base , ' (' , i printString , ')' , ext)] whileTrue: [i := i + 1].
	^c! !

!ImperiumCaminho class methodsFor: 'guardas'!
dentro: umCaminho de: umaPasta
	"true se o caminho fica dentro da pasta (ou é ela), com as junções resolvidas"
	| c p |
	c := ImperiumNome minusculas: (self real: umCaminho).
	p := ImperiumNome minusculas: (self real: umaPasta).
	p last = $\ ifFalse: [c = p ifTrue: [^true]. p := p , '\'].
	^c beginsWith: p! !

!ImperiumCaminho class methodsFor: 'partes'!
nome: umCaminho
	| i |
	i := umCaminho findLast: [:c | c = $\ or: [c = $/]].
	^umCaminho copyFrom: i + 1 to: umCaminho size! !

!ImperiumCaminho class methodsFor: 'partes'!
pastaDe: umCaminho
	| i |
	i := umCaminho findLast: [:c | c = $\ or: [c = $/]].
	i = 0 ifTrue: [^''].
	(i = 3 and: [(umCaminho at: 2) = $:]) ifTrue: [^umCaminho copyFrom: 1 to: 3].
	^umCaminho copyFrom: 1 to: i - 1! !

!ImperiumCaminho class methodsFor: 'partes'!
semExtensao: umCaminho
	"'C:\x\a.b.pdf' -> 'C:\x\a.b'; nome que começa por ponto não tem extensão"
	| n p |
	n := self nome: umCaminho.
	p := n findLast: [:c | c = $.].
	(p = 0 or: [(n copyFrom: 1 to: p - 1) allSatisfy: [:c | c = $.]]) ifTrue: [^umCaminho].
	^umCaminho copyFrom: 1 to: umCaminho size - n size + p - 1! !

!ImperiumCaminho class methodsFor: 'partes'!
extensao: umCaminho
	"com o ponto, em minúsculas: '.pdf'; '' se não tiver"
	^(umCaminho copyFrom: (self semExtensao: umCaminho) size + 1 to: umCaminho size) asLowercase! !

!ImperiumCaminho class methodsFor: 'partes'!
junta: umaPasta com: umNome
	(umaPasta isEmpty or: ['\/:' includes: umaPasta last]) ifTrue: [^umaPasta , umNome].
	^umaPasta , '\' , umNome! !

!ImperiumCaminho class methodsFor: 'consultar'!
existe: umCaminho
	^(ImperiumWin32Arquivo atributosDe: (self longo: umCaminho)) notNil! !

!ImperiumCaminho class methodsFor: 'consultar'!
ehPasta: umCaminho
	| a |
	a := ImperiumWin32Arquivo atributosDe: (self longo: umCaminho).
	^a notNil and: [((a uint32At: 1) bitAnd: 16) ~= 0]! !

!ImperiumCaminho class methodsFor: 'criar'!
garantePasta: umCaminho
	"Cria a pasta e as de cima, se faltarem"
	(self ehPasta: umCaminho) ifFalse: [
		umCaminho asDirectoryEntry assureExistence.
		(self ehPasta: umCaminho) ifFalse: [^ImperiumErro signal: 'não consegui criar a pasta ' , umCaminho]].
	^umCaminho! !

!ImperiumCaminho class methodsFor: 'criar'!
tmp: frente
	"Pasta local de intermediários, fora de disco em nuvem: %LOCALAPPDATA%\imperium_trabalho\<frente> (criada se faltar)"
	^self garantePasta: (ImperiumWin32 variavel: 'LOCALAPPDATA') , '\imperium_trabalho\' , (ImperiumNome seguro: frente)! !

!ImperiumCaminho class methodsFor: 'consultar'!
executavel: umNome
	"Caminho do programa (poppler, diff-pdf...) nos atalhos e pacotes do winget; depois no PATH. nil se não achar"
	| c |
	Executaveis ifNil: [Executaveis := Dictionary new].
	c := Executaveis at: umNome ifAbsent: [nil].
	(c notNil and: [self existe: c]) ifTrue: [^c].
	c := self procuraExecutavel: umNome.
	Executaveis at: umNome put: c.
	^c! !

!ImperiumCaminho class methodsFor: 'private'!
procuraExecutavel: umNome
	| raiz c alvo pastas achado |
	alvo := umNome , '.exe'.
	raiz := (ImperiumWin32 variavel: 'LOCALAPPDATA') , '\Microsoft\WinGet\'.
	c := raiz , 'Links\' , alvo.
	(self existe: c) ifTrue: [^c].
	pastas := ((ImperiumListagem filhosDe: raiz , 'Packages') ifNil: [#()]) select: [:i | i ehPasta].
	#('*Poppler*' '*diff-pdf*' '*') do: [:pac |
		pastas do: [:p |
			(ImperiumNome casa: p nome com: pac) ifTrue: [
				achado := (ImperiumListagem em: p caminho) recursiva; filtro: alvo; itens.
				achado isEmpty ifFalse: [^achado first caminho]]]].
	^ImperiumProcesso localiza: umNome! !

!ImperiumItem class methodsFor: 'criar'!
em: umCaminho
	"Lê só os atributos; ImperiumErro se não existir"
	| a |
	a := ImperiumWin32Arquivo atributosDe: (ImperiumCaminho longo: umCaminho).
	a isNil ifTrue: [^ImperiumErro signal: 'não existe: ' , umCaminho].
	^self new setCaminho: umCaminho relativo: (ImperiumCaminho nome: umCaminho) atributos: (a uint32At: 1) desvio: nil
		tamanho: ((a uint32At: 29) bitShift: 32) + (a uint32At: 33) quando: ((a uint32At: 25) bitShift: 32) + (a uint32At: 21)! !

!ImperiumItem methodsFor: 'initialization'!
setCaminho: c relativo: r atributos: a desvio: d tamanho: t quando: q
	caminho := c. relativo := r. ehPasta := (a bitAnd: 16) ~= 0. desvio := d. tamanho := t. quando := q! !

!ImperiumItem methodsFor: 'acesso'!
caminho
	^caminho! !

!ImperiumItem methodsFor: 'acesso'!
relativo
	"caminho a partir da pasta listada"
	^relativo! !

!ImperiumItem methodsFor: 'acesso'!
nome
	^ImperiumCaminho nome: relativo! !

!ImperiumItem methodsFor: 'acesso'!
ehPasta
	^ehPasta! !

!ImperiumItem methodsFor: 'acesso'!
desvio
	"nil, #juncao ou #link. A varredura recursiva entra na junção (como o Python) e não no link simbólico"
	^desvio! !

!ImperiumItem methodsFor: 'acesso'!
tamanho
	^tamanho! !

!ImperiumItem methodsFor: 'acesso'!
quando
	"última alteração, em unidades de 100 ns desde 1601 (UTC); ImperiumBr momento: escreve"
	^quando! !

!ImperiumItem methodsFor: 'acesso'!
data
	^(DateAndTime unixEpoch + (Duration nanoSeconds: quando - 116444736000000000 * 100)) utcOffset: DateAndTime localOffset! !

!ImperiumItem methodsFor: 'printing'!
linha
	"'26/12/2026 03:15        1,2 MB  sub\nome.pdf'"
	| t |
	t := ehPasta ifTrue: ['<pasta>'] ifFalse: [ImperiumBr mb: tamanho].
	^(ImperiumBr momento: quando) , '  ' , (String new: (12 - t size max: 0) withAll: Character space) , t , '  ' , relativo , (ehPasta ifTrue: ['\'] ifFalse: [''])! !

!ImperiumItem methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'ImperiumItem '; nextPutAll: relativo; nextPutAll: ' ('.
	aStream nextPutAll: (ehPasta ifTrue: ['pasta'] ifFalse: [ImperiumTexto tamanhoLegivel: tamanho]); nextPutAll: ', '; nextPutAll: (ImperiumBr momento: quando); nextPut: $)! !

!ImperiumItem methodsFor: 'json'!
comoJson
	^OrderedDictionary new at: 'nome' put: relativo; at: 'pasta' put: ehPasta; at: 'tamanho' put: tamanho; at: 'data' put: (ImperiumBr momentoIso: quando); yourself! !

!ImperiumListagem class methodsFor: 'criar'!
em: umaPasta
	^self new setPasta: umaPasta asString! !

!ImperiumListagem class methodsFor: 'varredura'!
filhosDe: umaPasta
	"ImperiumItem de cada arquivo e pasta, na ordem do Windows; nil se a pasta não abrir"
	^self filhosDe: umaPasta relativo: ''! !

!ImperiumListagem class methodsFor: 'varredura'!
filhosDe: umaPasta relativo: prefixo
	| buf h lista n nome marca atr base |
	base := (umaPasta last = $\ or: [umaPasta last = $/]) ifTrue: [umaPasta] ifFalse: [umaPasta , '\'].
	buf := ByteArray new: 592.
	h := ImperiumCaixaWin achaPrimeiro: (ImperiumCaixaWin w: (base size > 230 ifTrue: [(ImperiumCaminho prefixado: umaPasta) , '\*'] ifFalse: [base , '*']))
		nivel: 1 em: buf busca: 0 filtro: nil flags: 2.
	h = -1 ifTrue: [^nil].
	lista := OrderedCollection new.
	[[n := 0.
	  [(buf uint16At: n * 2 + 45) = 0] whileFalse: [n := n + 1].
	  nome := ImperiumCaixaWin texto: buf desde: 45 caracteres: n.
	  (nome = '.' or: [nome = '..']) ifFalse: [
		atr := buf uint32At: 1.
		marca := buf uint32At: 37.
		marca := (atr bitAnd: 16r400) = 0 ifTrue: [nil] ifFalse: [
			marca = 16rA0000003 ifTrue: [#juncao] ifFalse: [marca = 16rA000000C ifTrue: [#link] ifFalse: [nil]]].
		lista add: ((marca isNil ifFalse: [self alvoDe: base , nome relativo: prefixo , nome desvio: marca]) ifNil: [
			ImperiumItem new setCaminho: base , nome relativo: prefixo , nome atributos: atr desvio: marca
				tamanho: ((buf uint32At: 29) bitShift: 32) + (buf uint32At: 33)
				quando: ((buf uint32At: 25) bitShift: 32) + (buf uint32At: 21)])].
	  (ImperiumCaixaWin achaProximo: h em: buf) ~= 0] whileTrue]
		ensure: [ImperiumCaixaWin fechaBusca: h].
	^lista! !

!ImperiumListagem class methodsFor: 'private'!
alvoDe: umCaminho relativo: rel desvio: tipo
	"Item de junção ou link com o tamanho e a data do alvo; nil se o alvo não existe"
	| a |
	a := ImperiumWin32Arquivo atributosDe: (ImperiumCaminho longo: (ImperiumCaminho real: umCaminho)).
	a isNil ifTrue: [^nil].
	^ImperiumItem new setCaminho: umCaminho relativo: rel atributos: (a uint32At: 1) desvio: tipo
		tamanho: ((a uint32At: 29) bitShift: 32) + (a uint32At: 33) quando: ((a uint32At: 25) bitShift: 32) + (a uint32At: 21)! !

!ImperiumListagem class methodsFor: 'varredura'!
percorre: umaPasta ordenada: sim fora: pastasFora do: umBloco
	"Arquivos de todas as subpastas, de cima para baixo: primeiro os da pasta, depois cada subpasta. ordenada: true = ordem de código.
	 Entra em junção (como o os.walk do Python), menos na que volta para onde já se está; não entra em link simbólico nem nas
	 pastas de nome em pastasFora. Pasta que não abre é pulada."
	| pilha |
	pilha := OrderedCollection with: {umaPasta. ''. {ImperiumNome minusculas: (ImperiumCaminho real: umaPasta)}}.
	[pilha isEmpty] whileFalse: [ | p filhos subs |
		p := pilha removeLast.
		filhos := (self filhosDe: p first relativo: p second) ifNil: [#()].
		subs := filhos select: [:i | i ehPasta and: [i desvio ~~ #link and: [(pastasFora includes: i nome) not]]].
		filhos := filhos reject: [:i | i ehPasta].
		sim ifTrue: [
			subs := ImperiumNome ordena: subs por: [:i | i nome].
			filhos := ImperiumNome ordena: filhos por: [:i | i nome]].
		filhos do: umBloco.
		subs reverseDo: [:i |
			i desvio isNil
				ifTrue: [pilha add: {i caminho. i relativo , '\'. p third}]
				ifFalse: [ | alvo |
					alvo := ImperiumNome minusculas: (ImperiumCaminho real: i caminho).
					((p third includes: alvo) or: [ImperiumCaminho dentro: p first de: alvo])
						ifFalse: [pilha add: {i caminho. i relativo , '\'. p third , {alvo}}]]]]! !

!ImperiumListagem methodsFor: 'initialization'!
setPasta: umaPasta
	pasta := umaPasta. recursiva := false. minimoMb := 0! !

!ImperiumListagem methodsFor: 'opcoes'!
recursiva
	"arquivos de todas as subpastas (sem __pycache__ e .git)"
	recursiva := true. itens := nil! !

!ImperiumListagem methodsFor: 'opcoes'!
filtro: umPadrao
	"'*.pdf' (curinga do ImperiumNome); nil = tudo"
	filtro := umPadrao. itens := nil! !

!ImperiumListagem methodsFor: 'opcoes'!
recentes: n
	"só os n mais recentes, do mais novo ao mais velho"
	recentes := n. itens := nil! !

!ImperiumListagem methodsFor: 'opcoes'!
minimoMb: x
	"arquivos a partir de x MB (pastas ficam)"
	minimoMb := x. itens := nil! !

!ImperiumListagem methodsFor: 'acesso'!
pasta
	^pasta! !

!ImperiumListagem methodsFor: 'acesso'!
itens
	"ImperiumLista de ImperiumItem: pastas primeiro, por nome; com recentes:, por data"
	^itens ifNil: [itens := self levanta]! !

!ImperiumListagem methodsFor: 'acesso'!
arquivos
	^self itens reject: [:i | i ehPasta]! !

!ImperiumListagem methodsFor: 'acesso'!
tamanho
	"soma dos arquivos, em bytes"
	^self itens inject: 0 into: [:s :i | i ehPasta ifTrue: [s] ifFalse: [s + i tamanho]]! !

!ImperiumListagem methodsFor: 'private'!
levanta
	| lista minimo |
	(ImperiumCaminho ehPasta: pasta) ifFalse: [^ImperiumErro signal: 'a pasta não existe: ' , pasta].
	recursiva
		ifTrue: [
			lista := OrderedCollection new.
			self class percorre: pasta ordenada: false fora: #('__pycache__' '.git') do: [:i | lista add: i]]
		ifFalse: [lista := (self class filhosDe: pasta) ifNil: [^ImperiumErro signal: 'a pasta não abriu: ' , pasta]].
	(filtro notNil and: [filtro notEmpty]) ifTrue: [lista := lista select: [:i | ImperiumNome casa: i nome com: filtro]].
	minimo := minimoMb * 1048576.
	minimo > 0 ifTrue: [lista := lista select: [:i | i ehPasta or: [i tamanho >= minimo]]].
	(recentes notNil and: [recentes > 0])
		ifTrue: [
			lista := lista asArray sort: [:p :q | p quando >= q quando].
			lista := lista copyFrom: 1 to: (recentes min: lista size)]
		ifFalse: [
			lista := (ImperiumNome ordena: (lista select: [:i | i ehPasta]) por: [:i | ImperiumNome minusculas: i relativo]) ,
				(ImperiumNome ordena: (lista reject: [:i | i ehPasta]) por: [:i | ImperiumNome minusculas: i relativo])].
	^ImperiumLista de: lista! !

!ImperiumListagem methodsFor: 'mostrar'!
rodape
	^self itens size printString , ' item(ns) · ' , (ImperiumBr mb: self tamanho)! !

!ImperiumListagem methodsFor: 'mostrar'!
texto
	"uma linha por item (data, tamanho, nome) e o total, como o cx.py lista"
	^String streamContents: [:ws |
		self itens do: [:i | ws nextPutAll: i linha; nextPut: Character lf].
		ws nextPutAll: self rodape]! !

!ImperiumListagem methodsFor: 'mostrar'!
tabela
	"ImperiumTabela nome, tamanho (bytes; nil em pasta), data"
	^ImperiumTabela colunas: #('nome' 'tamanho' 'data')
		linhas: (self itens asArray collect: [:i | {i relativo. i ehPasta ifTrue: [nil] ifFalse: [i tamanho]. ImperiumBr momento: i quando}])! !

!ImperiumListagem methodsFor: 'mostrar'!
printOn: aStream
	aStream nextPutAll: 'ImperiumListagem '; nextPutAll: pasta.
	itens ifNotNil: [aStream nextPutAll: ': '; nextPutAll: self rodape]! !

!ImperiumInventario class methodsFor: 'criar'!
de: umaPasta em: umCsv
	^self new setPasta: umaPasta saida: umCsv! !

!ImperiumInventario class methodsFor: 'criar'!
compara: umCsv com: outroCsv
	^ImperiumComparacao new setAntes: umCsv depois: outroCsv! !

!ImperiumInventario class methodsFor: 'ler'!
colunas
	^#('caminho' 'tamanho' 'modificado' 'sha256')! !

!ImperiumInventario class methodsFor: 'ler'!
lerCsv: umCaminho
	"OrderedDictionary caminho -> {caminho. tamanho. modificado. sha256}; o último registro de cada caminho vale"
	| d t idx |
	t := ImperiumCsv lerArquivo: umCaminho.
	idx := self colunas collect: [:c | t colunas indexOf: c].
	(idx first: 3) do: [:i | i = 0 ifTrue: [^ImperiumErro signal: 'não é um inventário (faltam as colunas caminho;tamanho;modificado): ' , umCaminho]].
	d := OrderedDictionary new.
	t linhas do: [:l | d at: (l at: idx first) put: (idx collect: [:i | i = 0 ifTrue: [''] ifFalse: [l at: i]])].
	^d! !

!ImperiumInventario methodsFor: 'initialization'!
setPasta: p saida: s
	pasta := ImperiumCaminho absoluto: p. saida := s. comHash := false. retoma := false. permiteDentro := false.
	excluidos := OrderedCollection withAll: #('~$*' 'desktop.ini' 'Thumbs.db' '.~lock*')! !

!ImperiumInventario methodsFor: 'opcoes'!
comHash
	"SHA-256 de cada arquivo (lê o arquivo inteiro: baixa o que está só na nuvem)"
	comHash := true! !

!ImperiumInventario methodsFor: 'opcoes'!
retoma
	"continua o CSV que já existe: só processa o que falta ou mudou"
	retoma := true! !

!ImperiumInventario methodsFor: 'opcoes'!
excluir: umPadrao
	excluidos add: umPadrao! !

!ImperiumInventario methodsFor: 'opcoes'!
permiteSaidaDentro
	permiteDentro := true! !

!ImperiumInventario methodsFor: 'executar'!
roda
	"Grava a cada 50 arquivos; no fim regrava o CSV em ordem e sem repetição"
	| feitos ws alvo t0 pendentes novo |
	(ImperiumCaminho ehPasta: pasta) ifFalse: [^ImperiumErro signal: 'a pasta não existe: ' , pasta].
	(permiteDentro not and: [ImperiumCaminho dentro: saida de: pasta]) ifTrue: [
		^ImperiumErro signal: 'o CSV ficaria dentro da pasta inventariada (use outra pasta ou permiteSaidaDentro)'].
	novo := (ImperiumCaminho existe: saida) not.
	(novo or: [retoma]) ifFalse: [^ImperiumErro signal: saida , ' já existe; use retoma para continuar ou outro nome'].
	t0 := Time millisecondClockValue.
	feitos := novo ifTrue: [OrderedDictionary new] ifFalse: [self class lerCsv: saida].
	alvo := ImperiumArquivo em: saida.
	novo ifTrue: [alvo gravar: #[239 187 191] , (ImperiumCsv escrever: {self class colunas}) asByteArray].
	registros := feitos.
	gravados := 0. pulados := 0. erros := 0. bytesHash := 0. pendentes := 0.
	ws := OrderedCollection new.
	ImperiumListagem percorre: pasta ordenada: true fora: #() do: [:i | | reg ant |
		(excluidos anySatisfy: [:p | ImperiumNome casa: i nome com: p]) ifFalse: [
			reg := {i relativo. i tamanho printString. ImperiumBr momentoComSegundos: i quando. ''}.
			ant := feitos at: i relativo ifAbsent: [nil].
			(ant notNil and: [(ant at: 2) = (reg at: 2) and: [(ant at: 3) = (reg at: 3) and: [comHash not or: [(ant at: 4) notEmpty]]]])
				ifTrue: [pulados := pulados + 1]
				ifFalse: [
					comHash ifTrue: [reg at: 4 put: (self hashDe: i)].
					registros at: i relativo put: reg.
					ws add: reg.
					gravados := gravados + 1.
					ws size >= 50 ifTrue: [alvo acrescentar: (ImperiumCsv escrever: ws). ws := OrderedCollection new]]]].
	ws isEmpty ifFalse: [alvo acrescentar: (ImperiumCsv escrever: ws)].
	alvo gravar: #[239 187 191] , (ImperiumTexto bytesDe: (ImperiumCsv escrever: {self class colunas} , (self registrosEmOrdem))) substituindo: true.
	duracaoMs := Time millisecondClockValue - t0! !

!ImperiumInventario methodsFor: 'private'!
hashDe: umItem
	^[ | h | h := ImperiumHash arquivo: umItem caminho. bytesHash := bytesHash + umItem tamanho. h]
		on: ImperiumErro do: [:e | erros := erros + 1. e return: 'ERRO: ' , e messageText]! !

!ImperiumInventario methodsFor: 'acesso'!
registrosEmOrdem
	"Array de {caminho. tamanho. modificado. sha256} (textos), por caminho"
	^ImperiumNome ordena: registros values por: [:r | r first]! !

!ImperiumInventario methodsFor: 'acesso'!
tabela
	^ImperiumTabela colunas: self class colunas linhas: self registrosEmOrdem! !

!ImperiumInventario methodsFor: 'acesso'!
tamanho
	^registros values inject: 0 into: [:s :r | s + (r at: 2) asNumber]! !

!ImperiumInventario methodsFor: 'private'!
milhoes: n
	"bytes -> MB de 1.000.000, com uma casa arredondada (a conta do inventario.py)"
	| x |
	x := (n / 1000000) asFloat.
	^ImperiumBr de: ((ImperiumBr escalado: x casas: 1) / 10) asFloat! !

!ImperiumInventario methodsFor: 'mostrar'!
texto
	registros ifNil: [^'inventário ainda não rodado'].
	^registros size printString , ' arquivos (' , (self milhoes: self tamanho) , ' MB) em ' , pasta , ' → ' , saida , (String with: Character lf) ,
		'nesta rodada: ' , gravados printString , ' gravados, ' , pulados printString , ' já estavam no CSV, ' , erros printString , ' erros; ' ,
		(comHash ifTrue: ['SHA-256 de ' , (self milhoes: bytesHash) , ' MB; '] ifFalse: ['']) , (duracaoMs / 1000) rounded printString , ' s'! !

!ImperiumInventario methodsFor: 'mostrar'!
printOn: aStream
	aStream nextPutAll: 'ImperiumInventario '.
	registros isNil ifTrue: [aStream nextPutAll: pasta; nextPutAll: ' (não rodado)'. ^self].
	aStream nextPutAll: (ImperiumTexto conta: registros size de: 'arquivo'); nextPutAll: ', '; nextPutAll: (self milhoes: self tamanho);
		nextPutAll: ' MB; '; print: gravados; nextPutAll: ' gravados, '; print: pulados; nextPutAll: ' já feitos, '; print: erros; nextPutAll: ' erros'! !

!ImperiumComparacao methodsFor: 'initialization'!
setAntes: umCsv depois: outroCsv
	antes := umCsv. depois := outroCsv.
	a := ImperiumInventario lerCsv: umCsv.
	b := ImperiumInventario lerCsv: outroCsv.
	self calcula! !

!ImperiumComparacao methodsFor: 'private'!
chave: reg
	(reg at: 4) isEmpty ifFalse: [^reg at: 4].
	^(ImperiumCaminho nome: (reg at: 1)) asLowercase , '|' , (reg at: 2)! !

!ImperiumComparacao methodsFor: 'private'!
calcula
	| soA soB indice |
	soA := a values reject: [:r | b includesKey: r first].
	soB := b values reject: [:r | a includesKey: r first].
	alterados := OrderedCollection new. soData := OrderedCollection new.
	a values do: [:r | (b at: r first ifAbsent: [nil]) ifNotNil: [:q |
		((r at: 2) ~= (q at: 2) or: [(r at: 4) notEmpty and: [(q at: 4) notEmpty and: [(r at: 4) ~= (q at: 4)]]])
			ifTrue: [alterados add: {r. q}]
			ifFalse: [(r at: 3) = (q at: 3) ifFalse: [soData add: {r. q}]]]].
	indice := Dictionary new.
	soB do: [:r | (indice at: (self chave: r) ifAbsentPut: [OrderedCollection new]) add: r].
	movidos := OrderedCollection new.
	excluidos := soA reject: [:r | | fila |
		fila := indice at: (self chave: r) ifAbsent: [#()].
		fila isEmpty ifTrue: [false] ifFalse: [movidos add: {r. fila removeFirst}. true]].
	incluidos := soB select: [:r | (indice at: (self chave: r)) includes: r].
	incluidos := ImperiumNome ordena: incluidos por: [:r | r first].
	excluidos := ImperiumNome ordena: excluidos por: [:r | r first].
	alterados := ImperiumNome ordena: alterados por: [:p | p first first]! !

!ImperiumComparacao methodsFor: 'acesso'!
incluidos
	"Array de {caminho. tamanho. modificado. sha256}"
	^incluidos! !

!ImperiumComparacao methodsFor: 'acesso'!
excluidos
	^excluidos! !

!ImperiumComparacao methodsFor: 'acesso'!
alterados
	"Array de {registro antes. registro depois}"
	^alterados! !

!ImperiumComparacao methodsFor: 'acesso'!
movidos
	^movidos asArray! !

!ImperiumComparacao methodsFor: 'acesso'!
soData
	^soData asArray! !

!ImperiumComparacao methodsFor: 'mostrar'!
resumo
	"'incluídos: 1; excluídos: 0; ...'"
	^'incluídos: ' , incluidos size printString , '; excluídos: ' , excluidos size printString , '; alterados: ' , alterados size printString ,
		'; movidos/renomeados: ' , movidos size printString , '; só a data mudou: ' , soData size printString! !

!ImperiumComparacao methodsFor: 'private'!
bytes: reg
	^ImperiumTexto milhar: (reg at: 2) asNumber! !

!ImperiumComparacao methodsFor: 'mostrar'!
texto
	"Relatório em Markdown, igual ao do inventario.py"
	| lf simples |
	lf := String with: Character lf.
	simples := [:regs | ImperiumNome tabelaMd: #('caminho' 'tamanho' 'modificado') linhas: (regs collect: [:r | {r at: 1. self bytes: r. r at: 3}])].
	^String streamContents: [:ws |
		ws nextPutAll: '# Inventários: ' , antes , ' → ' , depois , lf ,
			'- antes: ' , a size printString , ' arquivos; depois: ' , b size printString , lf , '- ' , self resumo.
		incluidos isEmpty ifFalse: [ws nextPutAll: lf , lf , '## Incluídos' , lf , lf , (simples value: incluidos)].
		excluidos isEmpty ifFalse: [ws nextPutAll: lf , lf , '## Excluídos' , lf , lf , (simples value: excluidos)].
		alterados isEmpty ifFalse: [ws nextPutAll: lf , lf , '## Alterados' , lf , lf ,
			(ImperiumNome tabelaMd: #('caminho' 'tamanho antes' 'tamanho depois' 'modificado antes' 'modificado depois')
				linhas: (alterados collect: [:p | {p first first. self bytes: p first. self bytes: p last. p first at: 3. p last at: 3}]))].
		movidos isEmpty ifFalse: [ws nextPutAll: lf , lf , '## Movidos ou renomeados (mesmo conteúdo)' , lf , lf ,
			(ImperiumNome tabelaMd: #('antes' 'depois') linhas: (movidos collect: [:p | {p first first. p last first}]))]]! !

!ImperiumComparacao methodsFor: 'mostrar'!
gravar: umCaminho
	"Grava o relatório (nunca sobre arquivo existente) e devolve o resumo"
	(ImperiumArquivo em: umCaminho) gravar: self texto.
	^self resumo , ' → ' , umCaminho! !

!ImperiumComparacao methodsFor: 'mostrar'!
printOn: aStream
	aStream nextPutAll: 'ImperiumComparacao '; nextPutAll: self resumo! !
