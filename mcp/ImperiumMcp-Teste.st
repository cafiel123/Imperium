'ImperiumMcp-Teste.st (agente H, 25/12/2026): apoio do teste_mcp.st. Cliente MCP de teste em Smalltalk: lança a VM com canos na
 entrada e saída padrão (ImperiumMcpFilho), fala JSON-RPC linha a linha (ImperiumMcpCliente) e confere a carga de um .st (ImperiumMcpTeste).
 Fora da imagem final (não está no carrega.st).'!

Object subclass: #ImperiumMcpFilho
	instanceVariableNames: 'hProc pid inW outR errR pendente erros'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Mcp-Teste'!

Object subclass: #ImperiumMcpCliente
	instanceVariableNames: 'filho n linhas naoJson guardadas'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Mcp-Teste'!

Object subclass: #ImperiumMcpTeste
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Mcp-Teste'!

!ImperiumMcpFilho class methodsFor: 'criacao'!
linha: umaLinhaDeComando
	^self new inicia: umaLinhaDeComando! !

!ImperiumMcpFilho methodsFor: 'acesso'!
pid
	^pid! !

!ImperiumMcpFilho methodsFor: 'acesso'!
hProc
	^hProc! !

!ImperiumMcpFilho methodsFor: 'acesso'!
vivo
	^hProc notNil and: [(ImperiumWin32 espera: hProc ms: 0) = 258]! !

!ImperiumMcpFilho methodsFor: 'acesso'!
codigoDeSaida
	| b |
	b := ByteArray new: 4.
	ImperiumWin32 codigoDeSaida: hProc em: b.
	^b uint32At: 1! !

!ImperiumMcpFilho methodsFor: 'private'!
cano
	| r w |
	r := ByteArray new: 8. w := ByteArray new: 8.
	(ImperiumWin32 criaPipe: r escrita: w atributos: nil tamanho: 65536) = 0 ifTrue: [self error: 'CreatePipe falhou'].
	^{r int64At: 1. w int64At: 1}! !

!ImperiumMcpFilho methodsFor: 'executar'!
inicia: linhaDeComando
	"Como o Claude Code lança um servidor MCP: canos na entrada, saída e erro; sem pedir janela escondida (sem STARTF_USESHOWWINDOW).
	 CREATE_NO_WINDOW faz o papel do console do Claude Code (que o filho herdaria): nenhuma janela de console nova."
	| pIn pOut pErr si pi ok |
	pendente := ByteArray new.
	erros := WriteStream on: ByteArray new.
	pIn := self cano. pOut := self cano. pErr := self cano.
	inW := pIn second. outR := pOut first. errR := pErr first.
	ImperiumWin32 marcaHandle: pIn first mascara: 1 valor: 1.
	ImperiumWin32 marcaHandle: pOut second mascara: 1 valor: 1.
	ImperiumWin32 marcaHandle: pErr second mascara: 1 valor: 1.
	si := ByteArray new: 104.
	si uint32At: 1 put: 104.
	si uint32At: 61 put: 16r100.
	si int64At: 81 put: pIn first.
	si int64At: 89 put: pOut second.
	si int64At: 97 put: pErr second.
	pi := ByteArray new: 24.
	ok := ImperiumWin32 criaProcesso: nil linha: (ImperiumWin32 utf16De: linhaDeComando)
		atrProc: nil atrThread: nil herda: 1 flags: 16r08000000 ambiente: nil diretorio: nil inicio: si info: pi.
	ImperiumWin32 fecha: pIn first. ImperiumWin32 fecha: pOut second. ImperiumWin32 fecha: pErr second.
	ok = 0 ifTrue: [^self error: 'CreateProcess falhou: ', ImperiumWin32 ultimoErro printString].
	hProc := pi int64At: 1.
	ImperiumWin32 fecha: (pi int64At: 9).
	pid := pi uint32At: 17! !

!ImperiumMcpFilho methodsFor: 'executar'!
envia: texto
	| bytes escritos |
	inW isNil ifTrue: [^false].
	bytes := (texto, (String with: Character lf)) asUtf8Bytes.
	escritos := ByteArray new: 4.
	^(ImperiumWin32 escreve: inW buffer: bytes tamanho: bytes size escritos: escritos sobreposto: nil) ~= 0! !

!ImperiumMcpFilho methodsFor: 'executar'!
puxa: h em: ws
	| disp n buf lidos |
	h isNil ifTrue: [^#fim].
	disp := ByteArray new: 4.
	(ImperiumWin32 espia: h buffer: nil tamanho: 0 lidos: nil disponivel: disp restante: nil) = 0 ifTrue: [^#fim].
	n := disp uint32At: 1.
	n = 0 ifTrue: [^#vazio].
	buf := ByteArray new: (n min: 4194304).
	lidos := ByteArray new: 4.
	(ImperiumWin32 le: h buffer: buf tamanho: buf size lidos: lidos sobreposto: nil) = 0 ifTrue: [^#fim].
	ws nextPutAll: (buf copyFrom: 1 to: (lidos uint32At: 1)).
	^#leu! !

!ImperiumMcpFilho methodsFor: 'executar'!
leLinha: ms
	"Próxima linha da saída (texto, sem o fim de linha), ou nil se não chegou em ms."
	| fim i ws est linha |
	fim := Time millisecondClockValue + ms.
	[i := pendente indexOf: 10.
	 i > 0 ifTrue: [
		linha := pendente copyFrom: 1 to: i - 1.
		pendente := pendente copyFrom: i + 1 to: pendente size.
		(linha notEmpty and: [linha last = 13]) ifTrue: [linha := linha allButLast].
		^CharacterSequence fromUtf8Bytes: linha].
	 ws := WriteStream on: ByteArray new.
	 est := self puxa: outR em: ws.
	 self puxa: errR em: erros.
	 pendente := pendente, ws contents.
	 est = #fim ifTrue: [^nil].
	 Time millisecondClockValue < fim] whileTrue: [
		est = #vazio ifTrue: [(Delay forMilliseconds: 1) wait]].
	^nil! !

!ImperiumMcpFilho methodsFor: 'executar'!
erros
	self puxa: errR em: erros.
	^CharacterSequence fromUtf8Bytes: erros contents! !

!ImperiumMcpFilho methodsFor: 'executar'!
fechaEntrada
	inW ifNotNil: [ImperiumWin32 fecha: inW. inW := nil]! !

!ImperiumMcpFilho methodsFor: 'executar'!
espera: ms
	| fim |
	fim := Time millisecondClockValue + ms.
	[self vivo and: [Time millisecondClockValue < fim]] whileTrue: [(Delay forMilliseconds: 10) wait].
	^self vivo not! !

!ImperiumMcpFilho methodsFor: 'executar'!
encerra
	"Fecha a entrada, espera 3 s e, se preciso, termina pelo handle (só o processo que este objeto criou)."
	self fechaEntrada.
	(self espera: 3000) ifFalse: [ImperiumWin32 terminaProcesso: hProc codigo: 9. self espera: 3000].
	outR ifNotNil: [ImperiumWin32 fecha: outR. outR := nil].
	errR ifNotNil: [ImperiumWin32 fecha: errR. errR := nil]! !

!ImperiumMcpCliente class methodsFor: 'criacao'!
linha: umaLinhaDeComando
	^self new setFilho: (ImperiumMcpFilho linha: umaLinhaDeComando)! !

!ImperiumMcpCliente methodsFor: 'acesso'!
setFilho: f
	filho := f. n := 0. linhas := OrderedCollection new. naoJson := 0. guardadas := OrderedCollection new! !

!ImperiumMcpCliente methodsFor: 'acesso'!
filho
	^filho! !

!ImperiumMcpCliente methodsFor: 'acesso'!
linhas
	"Toda linha que o servidor escreveu (para conferir que nada vaza)."
	^linhas! !

!ImperiumMcpCliente methodsFor: 'acesso'!
naoJson
	^naoJson! !

!ImperiumMcpCliente methodsFor: 'protocolo'!
envia: objeto
	^filho envia: (objeto isString ifTrue: [objeto] ifFalse: [ImperiumJson escrever: objeto])! !

!ImperiumMcpCliente methodsFor: 'protocolo'!
proximoId
	^n := n + 1! !

!ImperiumMcpCliente methodsFor: 'protocolo'!
espera: id ms: ms
	"Mensagem com esse id (Dictionary), ou nil. As outras que chegarem ficam guardadas."
	| fim l m |
	guardadas do: [:g | (g at: 'id' ifAbsent: [nil]) = id ifTrue: [guardadas remove: g. ^g]].
	fim := Time millisecondClockValue + ms.
	[Time millisecondClockValue < fim] whileTrue: [
		l := filho leLinha: (fim - Time millisecondClockValue max: 1).
		l isNil ifTrue: [^nil].
		linhas add: l.
		m := [(ImperiumJson ler: l) dado] on: Error do: [:e | naoJson := naoJson + 1. nil].
		(m isKindOf: Dictionary) ifTrue: [
			(m at: 'id' ifAbsent: [nil]) = id ifTrue: [^m].
			guardadas add: m]].
	^nil! !

!ImperiumMcpCliente methodsFor: 'protocolo'!
pede: metodo params: params
	^self pede: metodo params: params ms: 60000! !

!ImperiumMcpCliente methodsFor: 'protocolo'!
pede: metodo params: params ms: ms
	| id |
	id := self proximoId.
	self envia: (OrderedDictionary new at: 'jsonrpc' put: '2.0'; at: 'id' put: id; at: 'method' put: metodo;
		at: 'params' put: (params ifNil: [Dictionary new]); yourself).
	^self espera: id ms: ms! !

!ImperiumMcpCliente methodsFor: 'protocolo'!
avisa: metodo
	self envia: (OrderedDictionary new at: 'jsonrpc' put: '2.0'; at: 'method' put: metodo; yourself)! !

!ImperiumMcpCliente methodsFor: 'protocolo'!
inicia
	| r |
	r := self pede: 'initialize' params: (OrderedDictionary new
		at: 'protocolVersion' put: '2025-06-18'; at: 'capabilities' put: Dictionary new;
		at: 'clientInfo' put: (OrderedDictionary new at: 'name' put: 'teste-imperium'; at: 'version' put: '1'; yourself); yourself).
	self avisa: 'notifications/initialized'.
	^r! !

!ImperiumMcpCliente methodsFor: 'protocolo'!
textoDe: resposta
	| res |
	resposta isNil ifTrue: [^'SEM RESPOSTA'].
	(resposta includesKey: 'error') ifTrue: [^'ERRO JSON-RPC: ', (ImperiumJson escrever: (resposta at: 'error'))].
	res := resposta at: 'result'.
	^(res at: 'content') inject: '' into: [:t :c | t, (c at: 'text' ifAbsent: [''])]! !

!ImperiumMcpCliente methodsFor: 'protocolo'!
chama: ferramenta args: d
	"{texto. milissegundos}"
	| t0 r |
	t0 := Time millisecondClockValue.
	r := self pede: 'tools/call' params: (OrderedDictionary new at: 'name' put: ferramenta; at: 'arguments' put: d; yourself) ms: 180000.
	^{self textoDe: r. Time millisecondClockValue - t0}! !

!ImperiumMcpCliente methodsFor: 'protocolo'!
imperium: codigo
	^self chama: 'imperium' args: (OrderedDictionary new at: 'codigo' put: codigo; yourself)! !

!ImperiumMcpCliente methodsFor: 'protocolo'!
imperium: codigo max: m
	^self chama: 'imperium' args: (OrderedDictionary new at: 'codigo' put: codigo; at: 'max' put: m; yourself)! !

!ImperiumMcpCliente methodsFor: 'protocolo'!
ajuda: assunto
	^self chama: 'imperium_ajuda' args: (OrderedDictionary new at: 'assunto' put: assunto; yourself)! !

!ImperiumMcpCliente methodsFor: 'protocolo'!
encerra
	filho encerra! !

!ImperiumMcpTeste class methodsFor: 'carga'!
confere: caminho
	"Classe por classe e método por método do .st (chunks) contra a imagem: {métodos achados. faltas. classes}."
	| chunks ok falta classes i |
	ok := 0. falta := OrderedCollection new. classes := OrderedCollection new.
	chunks := OrderedCollection new.
	caminho asFileEntry readStreamDo: [:s | [s atEnd] whileFalse: [chunks add: s nextChunk]].
	i := 1.
	[i <= chunks size] whileTrue: [ | t partes nome lado j |
		t := (chunks at: i) withBlanksTrimmed.
		(t includesSubString: ' subclass: #') ifTrue: [
			nome := ((t copyAfter: $#) copyUpTo: Character lf) withBlanksTrimmed.
			classes add: nome.
			(Smalltalk includesKey: nome asSymbol) ifFalse: [falta add: 'classe ', nome]].
		(t includesSubString: ' methodsFor: ''') ifTrue: [
			partes := ((t beginsWith: '!!') ifTrue: [t copyFrom: 2 to: t size] ifFalse: [t]) substrings.
			nome := partes first.
			lado := (partes at: 2) = 'class'.
			j := i + 1.
			[j <= chunks size and: [(chunks at: j) withBlanksTrimmed notEmpty]] whileTrue: [ | sel cls |
				sel := [Parser new parseSelector: (chunks at: j)] on: Error do: [:e | nil].
				cls := Smalltalk at: nome asSymbol ifAbsent: [nil].
				(cls notNil and: [lado]) ifTrue: [cls := cls class].
				(cls notNil and: [sel notNil and: [cls includesSelector: sel]])
					ifTrue: [ok := ok + 1]
					ifFalse: [falta add: nome, (lado ifTrue: [' class'] ifFalse: ['']), '>>', sel printString].
				j := j + 1].
			i := j].
		i := i + 1].
	^{ok. falta asArray. classes asArray}! !

!ImperiumMcpTeste class methodsFor: 'janelas'!
vigiaJanelas: umPid por: ms
	"Processo que olha as janelas do pid a cada 5 ms durante ms; devolve um holder: {visíveis vistas. olhadas. janelas criadas}."
	| holder |
	holder := Array new: 3 withAll: 0.
	[ | fim |
		fim := Time millisecondClockValue + ms.
		[Time millisecondClockValue < fim] whileTrue: [ | js |
			js := ImperiumMcpWin32 janelasDoProcesso: umPid.
			holder at: 2 put: (holder at: 2) + 1.
			holder at: 3 put: ((holder at: 3) max: js size).
			(js anySatisfy: [:j | j second]) ifTrue: [holder at: 1 put: (holder at: 1) + 1].
			(Delay forMilliseconds: 5) wait]] forkAt: Processor userSchedulingPriority + 1.
	^holder! !
