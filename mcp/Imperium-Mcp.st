'Imperium-Mcp.st (agente H, 25/12/2026): o servidor MCP imperium escrito em Smalltalk, sem Python.
 ImperiumMcp = núcleo do protocolo (JSON-RPC 2.0 do MCP), independente de transporte: ImperiumMcp responda: textoJson.
 ImperiumMcpStdio = transporte por entrada e saída padrão: o Claude Code lança a VM com esta imagem e fala por canos.
 ImperiumMcpWin32 = chamadas Win32 extras pelo FFI (canos da entrada e saída padrão, memória do processo).
 ImperiumTelaInvisivel = a tela do Cuis que nunca pinta quando a VM sobe com -headless: a janela do Squeak não aparece.
 Requer na imagem: FFI, Network-Kernel, ponte de processos (ImperiumWin32, ImperiumProcesso), servidor (ImperiumServidor) e sistema (ImperiumJson, ImperiumHttp).'!

Error subclass: #ImperiumMcpErroJsonRpc
	instanceVariableNames: 'codigo'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Mcp'!

ImperiumMcpErroJsonRpc comment: 'Erro do protocolo JSON-RPC (código -326xx) levantado no atendimento; ImperiumMcp o transforma na resposta de erro.'!

!ImperiumMcpErroJsonRpc class methodsFor: 'sinal'!
codigo: n mensagem: texto
	^self new setCodigo: n; signal: texto! !

!ImperiumMcpErroJsonRpc methodsFor: 'acesso'!
setCodigo: n
	codigo := n! !

!ImperiumMcpErroJsonRpc methodsFor: 'acesso'!
codigo
	^codigo! !

Object subclass: #ImperiumMcp
	instanceVariableNames: ''
	classVariableNames: 'Ajustes Config FalhaSubida Inicio Pendentes Transporte TravaPendentes'
	poolDictionaries: ''
	category: 'Imperium-Mcp'!

Object subclass: #ImperiumMcpStdio
	instanceVariableNames: ''
	classVariableNames: 'Cancelados EmCurso Entrada Log Saida TravaIds TravaSaida'
	poolDictionaries: ''
	category: 'Imperium-Mcp'!

Object subclass: #ImperiumMcpWin32
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Mcp'!

DisplayScreen subclass: #ImperiumTelaInvisivel
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Mcp'!

ImperiumMcp comment: 'Servidor MCP imperium em Smalltalk: núcleo do protocolo (initialize, ping, tools/list, tools/call, erros JSON-RPC), independente de transporte. ImperiumMcp responda: textoJson devolve o texto JSON da resposta, ou nil para notificação. Duas ferramentas: imperium(codigo, max=2000) e imperium_ajuda(assunto=""). Modo remoto (padrão): repassa ao servidor HTTP da porta 47300 (ImperiumServidor, imagem Imperium) e o sobe se estiver fechado; falha de subida fica guardada por 10 min (IMPERIUM_ESPERA_FALHA, em s): nesse tempo não tenta subir de novo a cada chamada. A imagem do MCP (ImperiumMcp, .changes só lido) pode ter várias VMs no ar, uma por conversa. Modo local: avalia nesta mesma imagem, com o limite de tempo, o corte e o erro em uma linha do ImperiumServidor (uma conversa só por imagem: o .changes não se divide). Configuração: variáveis IMPERIUM_MODO, IMPERIUM_PORTA, IMPERIUM_IMAGEM, IMPERIUM_TOKEN, IMPERIUM_TEMPO, IMPERIUM_OCIOSO, IMPERIUM_RAIZ, IMPERIUM_ESPERA_FALHA, ou ImperiumMcp ajustar: chave valor: v. Transporte HTTP (rota POST /mcp do ImperiumServidor): ImperiumMcp respondaHttp: req.'!

ImperiumMcpStdio comment: 'Transporte do MCP por entrada e saída padrão (uma mensagem JSON por linha). Lê o cano da entrada sem bloquear a VM (PeekNamedPipe + ReadFile pelo FFI), atende cada pedido num processo próprio (chamadas simultâneas e notifications/cancelled funcionam) e escreve na saída com trava. Entrada fechada = sai da imagem sem salvar. Partida: mcp_stdio.st (ImperiumMcpStdio iniciar).'!

ImperiumMcpWin32 comment: 'Chamadas Win32 extras do MCP pelo FFI: GetStdHandle, memória do processo (K32GetProcessMemoryInfo) e janelas de primeiro nível (FindWindowExW, IsWindowVisible), usadas para conferir que nada aparece na tela.'!

ImperiumTelaInvisivel comment: 'A tela (Display) do Imperium: quando a VM sobe com -headless, não pinta nada e por isso a VM nunca mostra a janela do Squeak. Sem -headless, pinta como a DisplayScreen. ImperiumTelaInvisivel instalar troca a classe do Display em uso (primitiveChangeClassTo:); desinstalar volta.'!

!ImperiumMcp class methodsFor: 'protocolo'!
responda: textoJson
	"Texto de uma mensagem JSON-RPC -> texto JSON da resposta, ou nil quando não há resposta (notificação)."
	| msg |
	msg := [(ImperiumJson ler: textoJson) dado] on: Error do: [:e |
		^self textoDe: (self erro: -32700 mensagem: 'JSON inválido' id: nil)].
	^(self respondaObjeto: msg) ifNotNil: [:r | self textoDe: r]! !

!ImperiumMcp class methodsFor: 'protocolo'!
respondaObjeto: msg
	"Mensagem já lida (Dictionary) -> Dictionary da resposta, ou nil."
	| metodo id temId params |
	(msg isKindOf: Dictionary) ifFalse: [^self erro: -32600 mensagem: 'pedido inválido: esperado um objeto JSON' id: nil].
	temId := msg includesKey: 'id'.
	id := msg at: 'id' ifAbsent: [nil].
	metodo := msg at: 'method' ifAbsent: [nil].
	metodo isString ifFalse: [
		^temId ifTrue: [(msg includesKey: 'result') | (msg includesKey: 'error')
			ifTrue: [nil]	"resposta do cliente a um pedido nosso: nada a responder"
			ifFalse: [self erro: -32600 mensagem: 'pedido inválido: falta method' id: id]] ifFalse: [nil]].
	params := msg at: 'params' ifAbsent: [nil].
	(params isNil or: [params isKindOf: Dictionary]) ifFalse: [
		^temId ifTrue: [self erro: -32602 mensagem: 'params deve ser um objeto' id: id] ifFalse: [nil]].
	params ifNil: [params := Dictionary new].
	temId ifFalse: [^nil].	"notificação (initialized, cancelled...): não se responde"
	^[self resultado: (self atender: metodo params: params id: id) id: id]
		on: ImperiumMcpErroJsonRpc do: [:e | e return: (self erro: e codigo mensagem: e messageText id: id)]! !

!ImperiumMcp class methodsFor: 'protocolo'!
atender: metodo params: params id: id
	metodo = 'initialize' ifTrue: [^self inicializar: params].
	metodo = 'ping' ifTrue: [^Dictionary new].
	metodo = 'tools/list' ifTrue: [^OrderedDictionary new at: 'tools' put: self ferramentas; yourself].
	metodo = 'tools/call' ifTrue: [^self chamar: params id: id].
	^ImperiumMcpErroJsonRpc codigo: -32601 mensagem: 'método não existe: ', metodo! !

!ImperiumMcp class methodsFor: 'protocolo'!
inicializar: params
	| pedida versao |
	pedida := params at: 'protocolVersion' ifAbsent: [nil].
	versao := (self versoes includes: pedida) ifTrue: [pedida] ifFalse: [self versoes last].
	^OrderedDictionary new
		at: 'protocolVersion' put: versao;
		at: 'capabilities' put: (OrderedDictionary new at: 'tools' put: (OrderedDictionary new at: 'listChanged' put: false; yourself); yourself);
		at: 'serverInfo' put: (OrderedDictionary new at: 'name' put: 'imperium'; at: 'version' put: '2.0'; yourself);
		at: 'instructions' put: self instrucoes;
		yourself! !

!ImperiumMcp class methodsFor: 'protocolo'!
versoes
	"Versões do protocolo MCP que este servidor fala (só ferramentas): a pedida pelo cliente, se está aqui; senão a última."
	^#('2024-11-05' '2025-03-26' '2025-06-18' '2025-11-25')! !

!ImperiumMcp class methodsFor: 'protocolo'!
resultado: r id: id
	^OrderedDictionary new at: 'jsonrpc' put: '2.0'; at: 'id' put: id; at: 'result' put: r; yourself! !

!ImperiumMcp class methodsFor: 'protocolo'!
erro: codigo mensagem: texto id: id
	^OrderedDictionary new
		at: 'jsonrpc' put: '2.0';
		at: 'id' put: id;
		at: 'error' put: (OrderedDictionary new at: 'code' put: codigo; at: 'message' put: texto; yourself);
		yourself! !

!ImperiumMcp class methodsFor: 'protocolo'!
textoDe: objeto
	^ImperiumJson escrever: objeto! !

!ImperiumMcp class methodsFor: 'ferramentas'!
instrucoes
	^'Imperium: objetos (Cuis Smalltalk) para programas, banco e sistema do PC. Comece por imperium_ajuda().'! !

!ImperiumMcp class methodsFor: 'ferramentas'!
ferramentas
	"Descrições curtas: o tools/list é custo fixo em toda conversa."
	^{
		OrderedDictionary new
			at: 'name' put: 'imperium';
			at: 'description' put: 'Avalia Smalltalk (Cuis) no Imperium; devolve o printString cortado em max caracteres (0 = sem corte). Guardar entre chamadas: Smalltalk at: #X put: ', self reticencias;
			at: 'inputSchema' put: (OrderedDictionary new
				at: 'type' put: 'object';
				at: 'properties' put: (OrderedDictionary new
					at: 'codigo' put: (OrderedDictionary new at: 'type' put: 'string'; yourself);
					at: 'max' put: (OrderedDictionary new at: 'type' put: 'integer'; at: 'default' put: 2000; yourself);
					yourself);
				at: 'required' put: #('codigo');
				yourself);
			yourself.
		OrderedDictionary new
			at: 'name' put: 'imperium_ajuda';
			at: 'description' put: 'Ajuda tirada da imagem: vazio = objetos Imperium', self reticencias, '; ''Classe'' = mensagens; ''Classe>>seletor'' = fonte; ''estado'' = processo, memória, tempo; outra palavra = busca.';
			at: 'inputSchema' put: (OrderedDictionary new
				at: 'type' put: 'object';
				at: 'properties' put: (OrderedDictionary new
					at: 'assunto' put: (OrderedDictionary new at: 'type' put: 'string'; at: 'default' put: ''; yourself);
					yourself);
				yourself);
			yourself}! !

!ImperiumMcp class methodsFor: 'ferramentas'!
chamar: params id: id
	| nome args texto |
	nome := params at: 'name' ifAbsent: [nil].
	args := params at: 'arguments' ifAbsent: [nil].
	args isNil ifTrue: [args := Dictionary new].
	(args isKindOf: Dictionary) ifFalse: [^ImperiumMcpErroJsonRpc codigo: -32602 mensagem: 'arguments deve ser um objeto'].
	nome = 'imperium' ifTrue: [
		(args at: 'codigo' ifAbsent: [nil]) isString ifFalse: [^self conteudo: 'ERRO: falta o argumento codigo (texto)' erro: true].
		texto := self imperium: (args at: 'codigo') max: (self inteiro: (args at: 'max' ifAbsent: [nil]) padrao: 2000) id: id.
		^self conteudo: texto erro: false].
	nome = 'imperium_ajuda' ifTrue: [
		texto := self ajuda: ((args at: 'assunto' ifAbsent: ['']) ifNil: ['']) asString id: id.
		^self conteudo: texto erro: false].
	^ImperiumMcpErroJsonRpc codigo: -32602 mensagem: 'ferramenta não existe: ', nome printString! !

!ImperiumMcp class methodsFor: 'ferramentas'!
conteudo: texto erro: umBooleano
	^OrderedDictionary new
		at: 'content' put: {OrderedDictionary new at: 'type' put: 'text'; at: 'text' put: texto asString; yourself};
		at: 'isError' put: umBooleano;
		yourself! !

!ImperiumMcp class methodsFor: 'ferramentas'!
inteiro: x padrao: n
	| v |
	x isNil ifTrue: [^n].
	v := x isNumber ifTrue: [x] ifFalse: [[x asString withBlanksTrimmed asNumber] on: Error do: [:e | nil]].
	(v isNil or: [v isNumber not or: [v < 0]]) ifTrue: [^n].
	^v truncated! !

!ImperiumMcp class methodsFor: 'execucao'!
imperium: codigo max: maximo id: id
	"Texto da resposta da ferramenta imperium (já cortado, erro em uma linha)."
	self modo = 'remoto' ifTrue: [^self remotoAvaliar: codigo max: maximo bruto: false formato: nil subir: true].
	^self localAvaliar: codigo max: maximo bruto: false formato: nil id: id! !

!ImperiumMcp class methodsFor: 'execucao'!
ajuda: assunto id: id
	| a cod r |
	assunto withBlanksTrimmed asLowercase = 'estado' ifTrue: [^self estado].
	self modo = 'remoto' ifFalse: [
		(Smalltalk includesKey: #ImperiumAjuda) ifFalse: [
			r := self localAvaliar: self fonteDaAjuda max: 300 bruto: false formato: 'chunks' id: id.
			(Smalltalk includesKey: #ImperiumAjuda) ifFalse: [^'ERRO ao carregar a ajuda: ', r]].
		^self localAvaliar: '(Smalltalk at: #ImperiumAjuda) texto: ', assunto printString max: 3000 bruto: true formato: 'doit' id: id].
	a := assunto printString.
	cod := '(Smalltalk at: #ImperiumAjuda ifAbsent: [nil]) ifNil: [''__sem_ajuda__''] ifNotNil: [:a | a texto: ', a, ']'.
	r := self remotoAvaliar: cod max: 3000 bruto: true formato: 'doit' subir: true.
	r = '__sem_ajuda__' ifTrue: [
		r := self remotoAvaliar: self fonteDaAjuda max: 300 bruto: false formato: 'chunks' subir: true.
		(r beginsWith: 'fileIn ok') ifFalse: [^'ERRO ao carregar a ajuda: ', r].
		r := self remotoAvaliar: cod max: 3000 bruto: true formato: 'doit' subir: true].
	^r! !

!ImperiumMcp class methodsFor: 'execucao'!
fonteDaAjuda
	^(self raiz, '\mcp\Imperium-Ajuda.st') asFileEntry fileContents! !

!ImperiumMcp class methodsFor: 'execucao'!
localAvaliar: codigo max: maximo bruto: bruto formato: formato id: id
	"Avalia nesta imagem pelas regras do ImperiumServidor (limite de tempo, corte, erro em uma linha, interação bloqueada)."
	| srv cod fmt resp |
	srv := Smalltalk at: #ImperiumServidor.
	self prepararLocal.
	cod := codigo asString withLineEndings: (String with: Character lf).
	fmt := formato ifNil: [srv formatoDe: cod].
	resp := self comLimite: self tempo chave: id fazer: [
		srv executar: cod formato: fmt maximo: maximo bruto: bruto].
	(resp at: 1) = 200 ifFalse: [^srv emUmaLinha: (resp at: 2)].
	^resp at: 2! !

!ImperiumMcp class methodsFor: 'execucao'!
comLimite: segundos chave: id fazer: bloco
	"Roda o bloco ({status. texto}) num processo próprio; estourou o tempo ou veio notifications/cancelled: o processo é terminado."
	| sem resposta proc fim |
	sem := Semaphore new.
	proc := [resposta := bloco value. sem signal] newProcess.
	proc priority: Processor userSchedulingPriority; name: 'ImperiumMcp avaliação'.
	id ifNotNil: [self pendente: id processo: proc].
	proc resume.
	fim := Time millisecondClockValue + (segundos * 1000) rounded.
	[[resposta isNil and: [proc isTerminated not and: [Time millisecondClockValue < fim]]]
		whileTrue: [sem waitTimeoutMSecs: ((fim - Time millisecondClockValue) min: 500 max: 1)]]
		ensure: [id ifNotNil: [self pendente: id processo: nil]].
	resposta ifNotNil: [^resposta].
	proc isTerminated ifFalse: [
		[proc terminate] on: Error do: [:e | nil].
		^{504. 'TEMPO ESGOTADO: a avaliacao passou de ', segundos printString, ' s; o processo da chamada foi terminado (o MCP segue no ar).'}].
	^{500. 'ERRO: a avaliação foi cancelada ou terminou sem resposta'}! !

!ImperiumMcp class methodsFor: 'execucao'!
prepararLocal
	"Pedido de menu, confirmação ou texto vira erro (ImperiumErroDeInteracao), como no servidor; autor definido (sem a janela de iniciais)."
	| srv |
	srv := Smalltalk at: #ImperiumServidor.
	Utilities authorInitialsPerSe isEmptyOrNil ifTrue: [Utilities setAuthorName: 'Imperium MCP' initials: 'imperium'].
	(srv classPool at: #Ativo ifAbsent: [nil]) == true ifTrue: [^self].
	srv instalarBloqueios.
	srv classPool at: #Ativo put: true! !

!ImperiumMcp class methodsFor: 'execucao'!
pendente: id processo: proc
	TravaPendentes isNil ifTrue: [TravaPendentes := Semaphore forMutualExclusion].
	TravaPendentes critical: [
		Pendentes isNil ifTrue: [Pendentes := Dictionary new].
		proc isNil ifTrue: [Pendentes removeKey: id ifAbsent: [nil]] ifFalse: [Pendentes at: id put: proc]]! !

!ImperiumMcp class methodsFor: 'execucao'!
cancelar: id
	"notifications/cancelled: termina a avaliação do pedido id, se ainda corre."
	| p |
	TravaPendentes isNil ifTrue: [^false].
	p := TravaPendentes critical: [Pendentes ifNotNil: [:d | d at: id ifAbsent: [nil]]].
	p isNil ifTrue: [^false].
	[p terminate] on: Error do: [:e | nil].
	^true! !

!ImperiumMcp class methodsFor: 'execucao'!
estado
	"Uma linha: modo, processo, memória, há quanto tempo e o lado da imagem (ImperiumAjuda estado)."
	| partes mem seg aj |
	self modo = 'remoto' ifTrue: [^self remotoEstado].
	partes := OrderedCollection new.
	partes add: 'no ar: ', (Transporte ifNil: ['esta imagem']), ' (', Smalltalk imageName asFileEntry name, ')'.
	partes add: 'pid ', ImperiumWin32 idDoProcessoAtual printString.
	mem := ImperiumMcpWin32 memoriaMbDe: ImperiumWin32 processoAtual.
	mem ifNotNil: [partes add: (mem at: 1) printString, ' MB de RAM'].
	Inicio ifNotNil: [
		seg := (Time millisecondClockValue - Inicio) // 1000.
		partes add: 'há ', (seg // 3600) printString, ' h ', (seg \\ 3600 // 60) printString, ' min'].
	aj := Smalltalk at: #ImperiumAjuda ifAbsent: [nil].
	aj ifNotNil: [partes add: ([aj estado] on: Error do: [:e | 'ajuda: ', e messageText asString])].
	^partes inject: '' into: [:t :p | t isEmpty ifTrue: [p] ifFalse: [t, '; ', p]]! !

!ImperiumMcp class methodsFor: 'execucao'!
reticencias
	^UnicodeString fromUtf8Bytes: #[226 128 166]! !

!ImperiumMcp class methodsFor: 'configuracao'!
configurar
	"Lê as variáveis IMPERIUM_* do ambiente (uma vez); ajustes feitos por ajustar:valor: vencem."
	| c |
	c := Dictionary new.
	#(#('modo' 'IMPERIUM_MODO' 'remoto') #('porta' 'IMPERIUM_PORTA' '47300') #('imagem' 'IMPERIUM_IMAGEM' 'Imperium')
	  #('token' 'IMPERIUM_TOKEN' nil) #('tempo' 'IMPERIUM_TEMPO' '120') #('ocioso' 'IMPERIUM_OCIOSO' '20')
	  #('raiz' 'IMPERIUM_RAIZ' 'G:\Meu Drive\Imperium') #('esperaFalha' 'IMPERIUM_ESPERA_FALHA' '600')) do: [:t | | v |
		v := [ImperiumWin32 variavel: (t at: 2)] on: Error do: [:e | nil].
		(v isNil or: [v isEmpty]) ifTrue: [v := t at: 3].
		v ifNotNil: [c at: (t at: 1) put: v]].
	(c includesKey: 'token') ifFalse: [
		c at: 'token' put: ((ImperiumWin32 variavel: 'LOCALAPPDATA') ifNil: ['']), '\imperium_trabalho\imperium_token.txt'].
	Ajustes ifNotNil: [:a | a keysAndValuesDo: [:k :v | c at: k put: v]].
	Config := c.
	^c! !

!ImperiumMcp class methodsFor: 'configuracao'!
ajustar: chave valor: v
	"Ajuste que vence o ambiente (ex.: ImperiumMcp ajustar: 'modo' valor: 'remoto')."
	Ajustes isNil ifTrue: [Ajustes := Dictionary new].
	Ajustes at: chave asString put: v asString.
	Config := nil! !

!ImperiumMcp class methodsFor: 'configuracao'!
limparAjustes
	Ajustes := nil.
	Config := nil! !

!ImperiumMcp class methodsFor: 'configuracao'!
cfg: chave
	^(Config ifNil: [self configurar]) at: chave ifAbsent: [nil]! !

!ImperiumMcp class methodsFor: 'configuracao'!
modo
	^(self cfg: 'modo') asString asLowercase! !

!ImperiumMcp class methodsFor: 'configuracao'!
tempo
	^self inteiro: (self cfg: 'tempo') padrao: 120! !

!ImperiumMcp class methodsFor: 'configuracao'!
porta
	^self inteiro: (self cfg: 'porta') padrao: 47300! !

!ImperiumMcp class methodsFor: 'configuracao'!
raiz
	^self cfg: 'raiz'! !

!ImperiumMcp class methodsFor: 'configuracao'!
marcarInicio: nomeDoTransporte
	Inicio := Time millisecondClockValue.
	Transporte := nomeDoTransporte! !

!ImperiumMcp class methodsFor: 'remoto'!
remotoAvaliar: codigo max: maximo bruto: bruto formato: formato subir: subir
	"Repassa ao servidor HTTP da imagem (ImperiumServidor, /eval); sem servidor no ar, sobe pelo abre_imperium.ps1 e repete."
	| r erro |
	r := self remotoNoArProvavel ifTrue: [self remotoPost: codigo max: maximo bruto: bruto formato: formato] ifFalse: [nil].
	(r isNil and: [subir]) ifTrue: [
		erro := self remotoSubirGuardado.
		erro ifNotNil: [^erro].
		r := self remotoPost: codigo max: maximo bruto: bruto formato: formato].
	r isNil ifTrue: [^'ERRO: o Imperium não está no ar na porta ', self porta printString].
	(r at: 1) = 200 ifTrue: [^r at: 2].
	(r at: 1) = 403 ifTrue: [^'ERRO: token recusado (o servidor da porta subiu com outro arquivo de token)'].
	^self umaLinha: (r at: 2)! !

!ImperiumMcp class methodsFor: 'remoto'!
remotoPost: codigo max: maximo bruto: bruto formato: formato
	"{status. texto}, ou nil se não há servidor na porta ou não há arquivo de token. O token só vai no cabeçalho."
	| http resp tok |
	tok := [(self cfg: 'token') asFileEntry fileContents withBlanksTrimmed] on: Error do: [:e | ^nil].
	http := ImperiumHttp new.
	http limite: self tempo + 30.
	http cabecalho: 'X-Token' valor: tok.
	tok := nil.
	http cabecalho: 'X-Timeout' valor: self tempo printString.
	http cabecalho: 'X-Max' valor: maximo printString.
	bruto ifTrue: [http cabecalho: 'X-Bruto' valor: '1'].
	formato ifNotNil: [http cabecalho: 'X-Formato' valor: formato].
	resp := http post: 'http://127.0.0.1:', self porta printString, '/eval' texto: codigo.
	resp codigo isNil ifTrue: [
		resp tempoEsgotado ifTrue: [^{0. 'ERRO: o Imperium não respondeu em ', (self tempo + 30) printString, ' s'}].
		^nil].
	^{resp codigo. resp texto}! !

!ImperiumMcp class methodsFor: 'remoto'!
remotoEstadoGravado
	"pid, porta e início gravados pelo abre_imperium.ps1 (cuis_servidores\<imagem>.txt)."
	| d f |
	d := Dictionary new.
	f := (((ImperiumWin32 variavel: 'LOCALAPPDATA') ifNil: ['']), '\imperium_trabalho\cuis_servidores\', (self cfg: 'imagem'), '.txt') asFileEntry.
	f exists ifFalse: [^d].
	[f fileContents lines do: [:l | | i |
		i := l indexOf: $=.
		i > 0 ifTrue: [d at: (l copyFrom: 1 to: i - 1) withBlanksTrimmed put: (l copyFrom: i + 1 to: l size) withBlanksTrimmed]]]
		on: Error do: [:e | nil].
	^d! !

!ImperiumMcp class methodsFor: 'remoto'!
remotoNoArProvavel
	"Sem tocar na porta (no Windows, conexão recusada em 127.0.0.1 só volta depois de ~2 s): pid gravado vivo e mesma porta."
	| e |
	e := self remotoEstadoGravado.
	^(e at: 'pid' ifAbsent: [nil]) notNil
		and: [(e at: 'porta' ifAbsent: ['']) = self porta printString
		and: [ImperiumWin32 vivo: (e at: 'pid') asNumber]]! !

!ImperiumMcp class methodsFor: 'remoto'!
remotoSubirGuardado
	"Sobe o servidor, mas guarda a falha por esperaFalha segundos (600): nesse tempo devolve a mesma falha na hora, sem abrir
	 PowerShell de novo a cada chamada. Se outro meio subir o servidor nesse tempo, o POST de remotoAvaliar já o acha (não passa aqui)."
	| espera passou erro |
	espera := (self inteiro: (self cfg: 'esperaFalha') padrao: 600) * 1000.
	FalhaSubida ifNotNil: [:f |
		passou := Time millisecondClockValue - (f at: 1).
		(passou between: 0 and: espera - 1) ifTrue: [
			^(f at: 2), ' (falha guardada; nova tentativa de subir em ', ((espera - passou) // 1000 + 1) printString, ' s)']].
	erro := self remotoSubir.
	FalhaSubida := erro ifNotNil: [{Time millisecondClockValue. erro}].
	^erro! !

!ImperiumMcp class methodsFor: 'remoto'!
esquecerFalha
	FalhaSubida := nil! !

!ImperiumMcp class methodsFor: 'remoto'!
remotoSubir
	"Abre a imagem sem janela pelo servidor\abre_imperium.ps1 (trava por imagem lá dentro). nil = subiu; senão o erro em uma linha.
	 Sem a ImperiumProcesso de propósito: o Job Object dela encerra os descendentes no fim e levaria junto o servidor recém-aberto."
	| r |
	(self raiz, '\servidor\abre_imperium.ps1') asFileEntry exists ifFalse: [
		^'ERRO ao subir o Imperium: não achei ', self raiz, '\servidor\abre_imperium.ps1 (pasta indisponível ou IMPERIUM_RAIZ errada)'].
	r := [ImperiumMcpWin32 executarSolto: 'powershell.exe -NoProfile -ExecutionPolicy Bypass -File "', self raiz, '\servidor\abre_imperium.ps1"',
			' -Imagem "', (self cfg: 'imagem'), '" -Porta ', self porta printString, ' -Ocioso ', (self cfg: 'ocioso') asString,
			' -Token "', (self cfg: 'token'), '"' limite: 180]
		on: Error do: [:e | ^'ERRO ao subir o Imperium: ', e messageText asString].
	(r at: 1) = 0 ifFalse: [^'ERRO ao subir o Imperium: ', (self umaLinha: (r at: 2))].
	^nil! !

!ImperiumMcp class methodsFor: 'remoto'!
remotoEstado
	| e partes r |
	self remotoNoArProvavel ifFalse: [
		^'fora do ar (imagem ', (self cfg: 'imagem'), ', porta ', self porta printString, '); sobe sozinho na próxima imperium'].
	e := self remotoEstadoGravado.
	r := self remotoAvaliar: '(Smalltalk at: #ImperiumMcp ifAbsent: [nil]) ifNil: [''?''] ifNotNil: [:m | m estadoDoServidor]'
		max: 400 bruto: true formato: 'doit' subir: false.
	partes := 'no ar: ', (self cfg: 'imagem'), ', porta ', self porta printString, '; pid ', (e at: 'pid' ifAbsent: ['?']).
	^partes, '; ', r! !

!ImperiumMcp class methodsFor: 'remoto'!
estadoDoServidor
	"Lado do servidor HTTP, para o modo remoto: memória e o estado da ajuda."
	| mem aj |
	mem := ImperiumMcpWin32 memoriaMbDe: ImperiumWin32 processoAtual.
	aj := Smalltalk at: #ImperiumAjuda ifAbsent: [nil].
	^(mem ifNil: ['?'] ifNotNil: [:m | (m at: 1) printString]), ' MB de RAM',
		(aj ifNil: [''] ifNotNil: [:a | '; ', ([a estado] on: Error do: [:x | '?'])])! !

!ImperiumMcp class methodsFor: 'remoto'!
umaLinha: texto
	"Primeira linha não vazia (erro de sintaxe: com o trecho da segunda), até 400 caracteres."
	| linhas t |
	linhas := (texto asString lines collect: [:l | l withBlanksTrimmed]) reject: [:l | l isEmpty].
	linhas isEmpty ifTrue: [^'ERRO: resposta vazia'].
	t := linhas first.
	((t beginsWith: 'ERRO DE SINTAXE') and: [linhas size > 1]) ifTrue: [t := t, ' | ', (linhas at: 2)].
	^t size <= 400 ifTrue: [t] ifFalse: [(t copyFrom: 1 to: 400), self reticencias]! !

!ImperiumMcp class methodsFor: 'http'!
respondaHttp: req
	"Rota POST /mcp do ImperiumServidor (transporte HTTP do MCP, resposta JSON simples, sem SSE).
	 req = Dictionary do ImperiumServidor lerDe: (#metodo #caminho #cabecalhos #corpo).
	 Devolve {status. texto. nil. tipo}. O token (X-Token) o ImperiumServidor já conferiu antes da rota; aqui se confere a origem."
	| h metodo origem resp |
	h := req at: #cabecalhos.
	metodo := req at: #metodo.
	origem := h at: 'origin' ifAbsent: [nil].
	(origem notNil and: [(self origemLocal: origem) not])
		ifTrue: [^{403. 'origem recusada'. nil. 'text/plain; charset=utf-8'}].
	metodo = 'POST' ifFalse: [^{405. 'use POST (sem SSE)'. nil. 'text/plain; charset=utf-8'}].
	Transporte ifNil: [self marcarInicio: 'servidor HTTP (POST /mcp)'].
	self modo = 'remoto' ifTrue: [self ajustar: 'modo' valor: 'local'].	"dentro do servidor, nunca repassar a si mesmo"
	resp := self responda: (CharacterSequence fromUtf8Bytes: (req at: #corpo)).
	resp isNil ifTrue: [^{202. ''. nil. 'application/json'}].
	^{200. resp. nil. 'application/json'}! !

!ImperiumMcp class methodsFor: 'http'!
origemLocal: origem
	"Só páginas servidas pelo próprio computador: http://127.0.0.1[:porta] ou http://localhost[:porta]."
	| o |
	o := origem asString asLowercase.
	^#('http://127.0.0.1' 'http://localhost') anySatisfy: [:base |
		o = base or: [(o beginsWith: base, ':') and: [(o copyFrom: base size + 2 to: o size) allSatisfy: [:c | c isDigit]]]]! !

!ImperiumMcpStdio class methodsFor: 'partida'!
iniciar
	"Liga o MCP na entrada e saída padrão deste processo e volta (a leitura corre num processo próprio)."
	Log := (((ImperiumWin32 variavel: 'LOCALAPPDATA') ifNil: ['']), '\imperium_trabalho\cuis_logs\mcp_stdio.log') asFileEntry.
	Entrada := ImperiumMcpWin32 stdHandle: -10.
	Saida := ImperiumMcpWin32 stdHandle: -11.
	TravaSaida := Semaphore forMutualExclusion.
	ImperiumMcp configurar.
	ImperiumMcp marcarInicio: 'MCP por stdio, modo ', ImperiumMcp modo.
	ImperiumMcp modo = 'remoto' ifFalse: [ImperiumMcp prepararLocal].
	self anotar: 'inicio pid ', ImperiumWin32 idDoProcessoAtual printString, ' modo ', ImperiumMcp modo, ' imagem ', Smalltalk imageName asFileEntry name.
	[self laco] forkAt: Processor userInterruptPriority named: 'ImperiumMcp stdio'! !

!ImperiumMcpStdio class methodsFor: 'partida'!
anotar: texto
	"Log curto de eventos (nunca o código avaliado nem o token)."
	Log ifNil: [^self].
	[Log appendStreamDo: [:s | s nextPutAll: DateAndTime now printString; space; nextPutAll: texto asString; newLine]]
		on: Error do: [:e | nil]! !

!ImperiumMcpStdio class methodsFor: 'partida'!
sair: motivo codigo: n
	self anotar: 'saindo: ', motivo.
	Smalltalk quitPrimitive: n! !

!ImperiumMcpStdio class methodsFor: 'canos'!
laco
	"Lê a entrada sem bloquear a VM: espia o cano (PeekNamedPipe) e só lê o que já chegou. Pausa curta quando ativo, maior quando parado."
	| acc ultimo disp n buf lidos i linha pausa |
	acc := ByteArray new.
	ultimo := Time millisecondClockValue.
	disp := ByteArray new: 4.
	lidos := ByteArray new: 4.
	[[true] whileTrue: [
		(ImperiumWin32 espia: Entrada buffer: nil tamanho: 0 lidos: nil disponivel: disp restante: nil) = 0
			ifTrue: [self sair: 'entrada fechada (erro ', ImperiumWin32 ultimoErro printString, ')' codigo: 0].
		n := disp uint32At: 1.
		n = 0
			ifTrue: [
				pausa := (Time millisecondClockValue - ultimo) < 1000 ifTrue: [2] ifFalse: [
					(Time millisecondClockValue - ultimo) < 10000 ifTrue: [15] ifFalse: [50]].
				(Delay forMilliseconds: pausa) wait]
			ifFalse: [
				buf := ByteArray new: (n min: 4194304).
				(ImperiumWin32 le: Entrada buffer: buf tamanho: buf size lidos: lidos sobreposto: nil) = 0
					ifTrue: [self sair: 'leitura falhou (erro ', ImperiumWin32 ultimoErro printString, ')' codigo: 0].
				acc := acc, (buf copyFrom: 1 to: (lidos uint32At: 1)).
				ultimo := Time millisecondClockValue.
				[(i := acc indexOf: 10) > 0] whileTrue: [
					linha := acc copyFrom: 1 to: i - 1.
					acc := acc copyFrom: i + 1 to: acc size.
					(linha notEmpty and: [linha last = 13]) ifTrue: [linha := linha allButLast].
					linha isEmpty ifFalse: [self receber: (CharacterSequence fromUtf8Bytes: linha)]]]]]
		on: Error do: [:e | self sair: 'erro no laço de leitura: ', e class name, ' ', e messageText asString codigo: 1]! !

!ImperiumMcpStdio class methodsFor: 'canos'!
receber: texto
	"Cancelamento na hora; o resto num processo próprio (uma chamada longa não segura as outras).
	 Pedido cancelado (notifications/cancelled) não recebe resposta, como pede o protocolo."
	| msg id |
	msg := [(ImperiumJson ler: texto) dado] on: Error do: [:e | nil].
	id := (msg isKindOf: Dictionary) ifTrue: [msg at: 'id' ifAbsent: [nil]].
	((msg isKindOf: Dictionary) and: [(msg at: 'method' ifAbsent: [nil]) = 'notifications/cancelled'])
		ifTrue: [^self cancelar: ((msg at: 'params' ifAbsent: [Dictionary new]) at: 'requestId' ifAbsent: [nil])].
	id ifNotNil: [self ids: [:emCurso :cancelados | emCurso add: id]].
	[ | r cancelado |
		r := [ImperiumMcp responda: texto]
			on: Error do: [:e | e return: (ImperiumMcp textoDe: (ImperiumMcp erro: -32603
				mensagem: 'erro interno: ', e class name, ': ', e messageText asString id: id))].
		cancelado := id notNil and: [(self ids: [:emCurso :cancelados |
			emCurso remove: id ifAbsent: [nil].
			cancelados remove: id ifAbsent: [nil]]) notNil].	"nil = não foi cancelado"
		(r notNil and: [cancelado not]) ifTrue: [self escrever: r]]
		forkAt: Processor userSchedulingPriority + 1 named: 'ImperiumMcp pedido'! !

!ImperiumMcpStdio class methodsFor: 'canos'!
ids: bloco
	"Pedidos em curso e cancelados, sob trava."
	TravaIds isNil ifTrue: [TravaIds := Semaphore forMutualExclusion].
	^TravaIds critical: [
		EmCurso isNil ifTrue: [EmCurso := Set new. Cancelados := Set new].
		bloco value: EmCurso value: Cancelados]! !

!ImperiumMcpStdio class methodsFor: 'canos'!
cancelar: id
	"Marca o pedido em curso como cancelado (a resposta não sai) e termina a avaliação local, se houver."
	id isNil ifTrue: [^false].
	(self ids: [:emCurso :cancelados | (emCurso includes: id) ifTrue: [cancelados add: id. true] ifFalse: [false]])
		ifFalse: [^false].
	ImperiumMcp cancelar: id.
	^true! !

!ImperiumMcpStdio class methodsFor: 'canos'!
escrever: texto
	"Uma mensagem por linha, inteira, com trava (pedidos simultâneos não se misturam)."
	| bytes pos escritos n |
	bytes := (texto, (String with: Character lf)) asUtf8Bytes.
	escritos := ByteArray new: 4.
	TravaSaida critical: [
		pos := 1.
		[pos <= bytes size] whileTrue: [
			n := (bytes size - pos + 1) min: 65536.
			(ImperiumWin32 escreve: Saida buffer: (bytes copyFrom: pos to: pos + n - 1) tamanho: n escritos: escritos sobreposto: nil) = 0
				ifTrue: [self sair: 'saída fechada (erro ', ImperiumWin32 ultimoErro printString, ')' codigo: 0].
			pos := pos + (escritos uint32At: 1)]]! !

!ImperiumMcpWin32 class methodsFor: 'ffi'!
stdHandle: n
	<apicall: int64 'GetStdHandle' (int32) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumMcpWin32 class methodsFor: 'ffi'!
memoriaDe: hProc info: b tamanho: n
	<apicall: int32 'K32GetProcessMemoryInfo' (int64 byte* uint32) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumMcpWin32 class methodsFor: 'ffi'!
janelaFilha: pai depois: anterior classe: c titulo: t
	<apicall: int64 'FindWindowExW' (int64 int64 byte* byte*) module: 'user32.dll'>
	^self externalCallFailed! !

!ImperiumMcpWin32 class methodsFor: 'ffi'!
donoDaJanela: h em: b
	<apicall: uint32 'GetWindowThreadProcessId' (int64 byte*) module: 'user32.dll'>
	^self externalCallFailed! !

!ImperiumMcpWin32 class methodsFor: 'ffi'!
janelaVisivel: h
	<apicall: int32 'IsWindowVisible' (int64) module: 'user32.dll'>
	^self externalCallFailed! !

!ImperiumMcpWin32 class methodsFor: 'ffi'!
classeDaJanela: h buffer: b tamanho: n
	<apicall: int32 'GetClassNameW' (int64 byte* int32) module: 'user32.dll'>
	^self externalCallFailed! !

!ImperiumMcpWin32 class methodsFor: 'consultas'!
memoriaMbDe: hProc
	"{working set. memória privada} em MB, ou nil."
	| b |
	b := ByteArray new: 80.
	b uint32At: 1 put: 80.
	(self memoriaDe: hProc info: b tamanho: 80) = 0 ifTrue: [^nil].
	^{(b uint64At: 17) // 1048576. (b uint64At: 73) // 1048576}! !

!ImperiumMcpWin32 class methodsFor: 'consultas'!
janelasDoProcesso: umPid
	"Array de {hwnd. visível. classe} das janelas de primeiro nível (da área de trabalho desta thread) que pertencem ao pid."
	| h r b nome |
	r := OrderedCollection new.
	h := 0.
	b := ByteArray new: 4.
	[(h := self janelaFilha: 0 depois: h classe: nil titulo: nil) ~= 0] whileTrue: [
		self donoDaJanela: h em: b.
		(b uint32At: 1) = umPid ifTrue: [
			nome := ByteArray new: 512.
			self classeDaJanela: h buffer: nome tamanho: 255.
			r add: {h. (self janelaVisivel: h) ~= 0. self textoAteZero: nome}]].
	^r asArray! !

!ImperiumMcpWin32 class methodsFor: 'consultas'!
textoAteZero: bytesUtf16
	| fim |
	fim := (1 to: bytesUtf16 size - 1 by: 2) detect: [:i | (bytesUtf16 at: i) = 0 and: [(bytesUtf16 at: i + 1) = 0]] ifNone: [bytesUtf16 size + 1].
	^ImperiumWin32 textoDeUtf16: (bytesUtf16 copyFrom: 1 to: fim - 1)! !

!ImperiumMcpWin32 class methodsFor: 'processos'!
executarSolto: linhaDeComando limite: segundos
	"Roda um programa sem janela e espera o fim: {código de saída. saída + erro em texto}. Sem Job Object e, se o Job de quem
	 nos lançou deixar, fora dele (CREATE_BREAKAWAY_FROM_JOB): o que o programa abrir (o servidor) continua vivo depois.
	 Estourou o limite: termina só o processo criado aqui e devolve {-1. ...}."
	| pIn pOut si pi ok h fim buf disp lidos acc codigo b |
	pIn := self cano. pOut := self cano.
	ImperiumWin32 marcaHandle: pIn first mascara: 1 valor: 1.
	ImperiumWin32 marcaHandle: pOut second mascara: 1 valor: 1.
	si := ByteArray new: 104.
	si uint32At: 1 put: 104.
	si uint32At: 61 put: 16r101.	"STARTF_USESTDHANDLES | STARTF_USESHOWWINDOW"
	si uint16At: 65 put: 0.	"SW_HIDE"
	si int64At: 81 put: pIn first.
	si int64At: 89 put: pOut second.
	si int64At: 97 put: pOut second.
	pi := ByteArray new: 24.
	ok := ImperiumWin32 criaProcesso: nil linha: (ImperiumWin32 utf16De: linhaDeComando) atrProc: nil atrThread: nil herda: 1
		flags: 16r08000000 + 16r01000000 ambiente: nil diretorio: nil inicio: si info: pi.
	ok = 0 ifTrue: [
		ok := ImperiumWin32 criaProcesso: nil linha: (ImperiumWin32 utf16De: linhaDeComando) atrProc: nil atrThread: nil herda: 1
			flags: 16r08000000 ambiente: nil diretorio: nil inicio: si info: pi].
	ImperiumWin32 fecha: pIn first. ImperiumWin32 fecha: pIn second. ImperiumWin32 fecha: pOut second.
	ok = 0 ifTrue: [ImperiumWin32 fecha: pOut first. ^self error: 'não iniciou (erro ', ImperiumWin32 ultimoErro printString, ')'].
	h := pi int64At: 1.
	ImperiumWin32 fecha: (pi int64At: 9).
	acc := WriteStream on: ByteArray new.
	disp := ByteArray new: 4. lidos := ByteArray new: 4.
	fim := Time millisecondClockValue + (segundos * 1000).
	[ | saiu |
		saiu := (ImperiumWin32 espera: h ms: 0) = 0.
		[(ImperiumWin32 espia: pOut first buffer: nil tamanho: 0 lidos: nil disponivel: disp restante: nil) ~= 0
			and: [(disp uint32At: 1) > 0]] whileTrue: [
				buf := ByteArray new: (disp uint32At: 1).
				ImperiumWin32 le: pOut first buffer: buf tamanho: buf size lidos: lidos sobreposto: nil.
				acc nextPutAll: (buf copyFrom: 1 to: (lidos uint32At: 1))].
		saiu or: [Time millisecondClockValue > fim]] whileFalse: [(Delay forMilliseconds: 20) wait].
	ImperiumWin32 fecha: pOut first.
	(ImperiumWin32 espera: h ms: 0) = 0
		ifTrue: [b := ByteArray new: 4. ImperiumWin32 codigoDeSaida: h em: b. codigo := b uint32At: 1]
		ifFalse: [ImperiumWin32 terminaProcesso: h codigo: 1. codigo := -1].
	ImperiumWin32 fecha: h.
	^{codigo. ImperiumWin32 textoDeUtf8: acc contents}! !

!ImperiumMcpWin32 class methodsFor: 'processos'!
cano
	"Cano anônimo não herdável: {leitura. escrita}."
	| r w |
	r := ByteArray new: 8. w := ByteArray new: 8.
	(ImperiumWin32 criaPipe: r escrita: w atributos: nil tamanho: 65536) = 0 ifTrue: [^self error: 'CreatePipe falhou'].
	^{r int64At: 1. w int64At: 1}! !

!ImperiumTelaInvisivel class methodsFor: 'instalar'!
instalar
	"Troca a classe do Display em uso (mesmo objeto, as referências seguem valendo)."
	Display class == self ifTrue: [^self].
	Display class == DisplayScreen ifFalse: [^self error: 'o Display não é uma DisplayScreen: ', Display class name].
	Display primitiveChangeClassTo: self basicNew! !

!ImperiumTelaInvisivel class methodsFor: 'instalar'!
desinstalar
	Display class == self ifTrue: [Display primitiveChangeClassTo: DisplayScreen basicNew]! !

!ImperiumTelaInvisivel class methodsFor: 'instalar'!
semTela
	"A VM subiu com -headless?"
	Smalltalk vmOptionsDo: [:o :i | o = '-headless' ifTrue: [^true]].
	^false! !

!ImperiumTelaInvisivel methodsFor: 'private'!
primShowRectLeft: l right: r top: t bottom: b
	"Com -headless não pinta: a VM só mostra a janela quando a imagem pinta (conferido em 25/12/2026)."
	self class semTela ifTrue: [^self].
	^super primShowRectLeft: l right: r top: t bottom: b! !

!ImperiumTelaInvisivel methodsFor: 'other'!
forceDisplayUpdate
	self class semTela ifTrue: [^self].
	^super forceDisplayUpdate! !

