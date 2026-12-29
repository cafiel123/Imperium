'Servidor de avaliacao do Cuis sem janela (Imperium), 25/12/2026.
 HTTP so em 127.0.0.1, sobre os sockets do Network-Kernel. Rotas: GET /ping (sem token), POST /eval, POST /diga, POST /salvar, POST /sair.
 Token no cabecalho X-Token, lido do arquivo de token configurado (nunca vai para log nem resposta).
 Cabecalhos opcionais do /eval: X-Timeout (s, padrao 120), X-Max (caracteres, padrao 2000, 0 = sem corte),
 X-Bruto: 1 (asString em vez de printString), X-Formato: doit | chunks (padrao: detecta),
 X-Pilha: 1 (erro com ate 5 quadros da pilha; sem ele, o erro vem em uma linha).
 Uso: ImperiumServidor iniciarNaPorta: 47300 ocioso: 20 token: <arquivo do token> log: <arquivo de log>.
 Sem token: e log:, os dois ficam ao lado da imagem (imperium_token.txt, imperium_servidor.log).'!

Feature require: 'Network-Kernel'!

Error subclass: #ImperiumErroDeInteracao
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Servidor'!

Object subclass: #ImperiumServidor
	instanceVariableNames: ''
	classVariableNames: 'ArquivoDeLog ArquivoDeToken Ativo EmCurso Escuta Ocioso Porta ProcessoEscuta ProcessoVigia Processos Salvo Trava UltimaRequisicao'
	poolDictionaries: ''
	category: 'Imperium-Servidor'!

ImperiumErroDeInteracao comment: 'Erro levantado quando um código rodado pelo servidor pede interação (menu, confirmação, pedido de texto): sem tela, a pergunta vira erro em vez de travar a imagem.'!

ImperiumServidor comment: 'Servidor HTTP local (127.0.0.1) do Imperium, sob demanda: a IA manda Smalltalk e recebe resposta curta. Rotas: GET /ping; POST /eval (código, cortado em X-Max, erro em uma linha), /diga (texto livre para o ImperiumNatural), /salvar, /sair; todas menos /ping exigem o cabeçalho X-Token. Sai sozinho depois de Ocioso minutos parado, sem salvar. Uso: ImperiumServidor iniciarNaPorta: 47300 ocioso: 20 token: arquivo log: arquivo. Abrir e fechar de fora: servidor\abre_imperium.ps1 e fecha_imperium.ps1; cliente: imperium.sh / imperium.ps1.'!

!ImperiumServidor class methodsFor: 'configuracao'!
arquivoToken
	^ArquivoDeToken ifNil: [self pastaDaImagem, '/imperium_token.txt']! !

!ImperiumServidor class methodsFor: 'configuracao'!
arquivoLog
	^ArquivoDeLog ifNil: [self pastaDaImagem, '/imperium_servidor.log']! !

!ImperiumServidor class methodsFor: 'configuracao'!
pastaDaImagem
	^Smalltalk imageName asFileEntry parent pathName! !

!ImperiumServidor class methodsFor: 'configuracao'!
maximoPadrao
	^2000! !

!ImperiumServidor class methodsFor: 'configuracao'!
limitePadrao
	^120! !

!ImperiumServidor class methodsFor: 'configuracao'!
porta
	^Porta! !

!ImperiumServidor class methodsFor: 'configuracao'!
ativo
	^Ativo == true! !

!ImperiumServidor class methodsFor: 'apoio'!
crlf
	^String with: Character cr with: Character lf! !

!ImperiumServidor class methodsFor: 'apoio'!
nl
	^String with: Character lf! !

!ImperiumServidor class methodsFor: 'apoio'!
reticencias
	"U+2026 em UTF-8"
	^UnicodeString fromUtf8Bytes: #[226 128 166]! !

!ImperiumServidor class methodsFor: 'apoio'!
agora
	^Time millisecondClockValue! !

!ImperiumServidor class methodsFor: 'apoio'!
anotar: texto
	"Log curto de eventos do servidor. Nunca recebe o token."
	[self arquivoLog asFileEntry appendStreamDo: [:s |
		s nextPutAll: DateAndTime now printString; nextPutAll: ' '; nextPutAll: texto asString; newLine]]
		on: Error do: [:e | nil]! !

!ImperiumServidor class methodsFor: 'apoio'!
numero: texto padrao: valor
	| n |
	texto isNil ifTrue: [^valor].
	n := [texto withBlanksTrimmed asNumber] on: Error do: [:e | nil].
	(n isNil or: [n isNumber not or: [n < 0]]) ifTrue: [^valor].
	^n! !

!ImperiumServidor class methodsFor: 'apoio'!
travado: bloco
	Trava isNil ifTrue: [Trava := Semaphore forMutualExclusion].
	^Trava critical: bloco! !

!ImperiumServidor class methodsFor: 'apoio'!
rodar: bloco nome: nome prioridade: prioridade
	"Processo registrado: parar e a partida da imagem salva o terminam."
	| p |
	p := [[bloco value] ensure: [
			self travado: [Processos ifNotNil: [:c | c remove: Processor activeProcess ifAbsent: [nil]]]]] newProcess.
	p priority: prioridade; name: nome.
	self travado: [Processos isNil ifTrue: [Processos := IdentitySet new]. Processos add: p].
	p resume.
	^p! !

!ImperiumServidor class methodsFor: 'token'!
token
	| f |
	f := self arquivoToken asFileEntry.
	f exists ifFalse: [self gerarToken].
	^f fileContents withBlanksTrimmed! !

!ImperiumServidor class methodsFor: 'token'!
gerarToken
	"So quando o arquivo nao existe (o abre_imperium.ps1 normalmente ja o criou com gerador criptografico).
	 O Random do Cuis nao e gerador criptografico: os bytes vem do gerador do Windows (ImperiumWin32 bytesAleatorios:). Sem ele, erro: token fraco nao se grava."
	| w bytes digitos t |
	w := Smalltalk at: #ImperiumWin32 ifAbsent: [nil].
	(w notNil and: [w class includesSelector: #bytesAleatorios:]) ifFalse: [
		^self error: 'sem gerador seguro para o token (falta ImperiumWin32 bytesAleatorios:); abra o servidor pelo abre_imperium.ps1, que cria o arquivo'].
	bytes := w bytesAleatorios: 24.
	digitos := '0123456789abcdef'.
	t := String new: 48.
	1 to: bytes size do: [:i | | b |
		b := bytes at: i.
		t at: i * 2 - 1 put: (digitos at: b // 16 + 1).
		t at: i * 2 put: (digitos at: b \\ 16 + 1)].
	self arquivoToken asFileEntry forceWriteStreamDo: [:s | s nextPutAll: t]! !

!ImperiumServidor class methodsFor: 'token'!
tokenValido: recebido
	| esperado |
	esperado := [self token] on: Error do: [:e | ^false].
	^esperado notEmpty and: [recebido asString = esperado]! !

!ImperiumServidor class methodsFor: 'ciclo de vida'!
iniciarNaPorta: umaPorta ocioso: minutos
	^self iniciarNaPorta: umaPorta ocioso: minutos token: nil log: nil! !

!ImperiumServidor class methodsFor: 'ciclo de vida'!
iniciarNaPorta: umaPorta ocioso: minutos token: arquivoDoToken log: arquivoDoLog
	"arquivoDoToken / arquivoDoLog: caminhos; nil = ao lado da imagem."
	| s |
	self parar.
	ArquivoDeToken := arquivoDoToken.
	ArquivoDeLog := arquivoDoLog.
	Utilities authorInitialsPerSe isEmptyOrNil ifTrue: [Utilities setAuthorName: 'Imperium Servidor' initials: 'imperium'].
	self token.
	self instalarBloqueios.
	Smalltalk addToStartUpList: self.
	Porta := umaPorta.
	Ocioso := minutos.
	EmCurso := 0.
	Socket initializeNetwork.
	s := Socket newTCP.
	"No Windows o SO_REUSEADDR vem ligado e deixa dois programas escutarem na mesma porta sem erro (so o primeiro recebe; o segundo fica mudo). Desligado, a segunda escuta falha."
	Smalltalk platformName = 'Win32' ifTrue: [s setOption: 'SO_REUSEADDR' value: 0].
	s listenOn: umaPorta backlogSize: 32 interface: #[127 0 0 1].
	"A escuta que falha nao sinaliza erro: o soquete fica sem handle. Conferir se ficou mesmo escutando."
	(s isValid and: [s isWaitingForConnection]) ifFalse: [
		[s destroy] on: Error do: [:e | nil].
		^self error: 'nao consegui escutar na porta ', umaPorta printString, ' (ja ha outro programa escutando nela?)'].
	Escuta := s.
	UltimaRequisicao := self agora.
	Ativo := true.
	ProcessoEscuta := self rodar: [self laco] nome: 'Imperium escuta' prioridade: Processor userInterruptPriority.
	ProcessoVigia := self rodar: [self vigiar] nome: 'Imperium vigia' prioridade: Processor userInterruptPriority.
	self anotar: 'no ar em 127.0.0.1:', umaPorta printString, ' (ocioso ', minutos printString, ' min; imagem ', Smalltalk imageName, ')'! !

!ImperiumServidor class methodsFor: 'ciclo de vida'!
parar
	| eu lista |
	eu := Processor activeProcess.
	Ativo := false.
	"A lista se copia dentro da trava e os processos se terminam FORA dela: o ensure de cada um tambem pega a trava."
	lista := self travado: [ | l |
		l := Processos ifNil: [#()] ifNotNil: [:c | c asArray].
		Processos := IdentitySet new.
		l].
	"Termina ao fundo: um ensure: que nao acaba nao prende quem chamou o parar."
	lista do: [:p | (p ~~ eu and: [p isTerminated not]) ifTrue: [self encerrarAoFundo: p]].
	Escuta ifNotNil: [:s | [s destroy] on: Error do: [:e | nil]].
	Escuta := nil.
	ProcessoEscuta := nil.
	ProcessoVigia := nil! !

!ImperiumServidor class methodsFor: 'ciclo de vida'!
startUp: resuming
	"resuming = imagem salva aberta de novo: o socket antigo e invalido; derruba tudo (o script de partida religa).
	 Senao foi um /salvar nesta mesma sessao: avisa quem espera."
	[resuming
		ifTrue: [self parar]
		ifFalse: [Salvo ifNotNil: [:s | s signal]]] on: Error do: [:e | nil]! !

!ImperiumServidor class methodsFor: 'ciclo de vida'!
sairSemSalvar: motivo
	self anotar: 'saindo sem salvar: ', motivo.
	Smalltalk quitPrimitive! !

!ImperiumServidor class methodsFor: 'ciclo de vida'!
vigiar
	"Sai sozinho depois de Ocioso minutos sem requisicao autenticada (0 = nunca)."
	[Ativo == true] whileTrue: [
		(Delay forSeconds: 5) wait.
		(Ativo == true and: [Ocioso > 0 and: [EmCurso = 0
			and: [(self agora - UltimaRequisicao) > (Ocioso * 60000)]]])
				ifTrue: [self sairSemSalvar: 'ocioso por ', Ocioso printString, ' min']]! !

!ImperiumServidor class methodsFor: 'ciclo de vida'!
salvar
	| s expirou |
	s := Semaphore new.
	Salvo := s.
	self anotar: 'salvando a imagem'.
	[Smalltalk snapshot: true andQuit: false embedded: false clearAllClassState: false]
		forkAt: Processor userSchedulingPriority.
	expirou := s waitTimeoutMSecs: 180000.
	Salvo := nil.
	expirou ifTrue: [^{500. 'ERRO: o salvamento nao confirmou em 180 s'}].
	self anotar: 'imagem salva'.
	^{200. 'salvo: ', Smalltalk imageName}! !

!ImperiumServidor class methodsFor: 'http'!
laco
	[Ativo == true] whileTrue: [ | c |
		c := [Escuta waitForAcceptFor: 5]
			on: Error do: [:e |
				self anotar: 'escuta: ', e messageText asString.
				(Delay forSeconds: 1) wait.
				nil].
		(Escuta isNil or: [Escuta isValid not]) ifTrue: [
			Ativo := false.
			^self anotar: 'socket de escuta invalido; laco encerrado'].
		c ifNotNil: [
			self rodar: [self atender: c] nome: 'Imperium atende' prioridade: Processor userInterruptPriority]]! !

!ImperiumServidor class methodsFor: 'http'!
atender: sock
	| resp |
	self travado: [EmCurso := EmCurso + 1].
	[[resp := self responder: (self lerDe: sock).
	  self enviar: resp em: sock]
		on: Error do: [:e | self anotar: 'atender: ', e class name, ' ', e messageText asString]]
		ensure: [
			"Se o fechamento ordenado falhar, destruir o soquete assim mesmo (destroy nao faz nada em soquete ja destruido)."
			[sock closeAndDestroy: 2] on: Error do: [:e | [sock destroy] on: Error do: [:e2 | nil]].
			self travado: [EmCurso := EmCurso - 1]].
	(resp notNil and: [resp size >= 3 and: [(resp at: 3) == #sair]])
		ifTrue: [self sairSemSalvar: 'pedido por /sair']! !

!ImperiumServidor class methodsFor: 'http'!
lerDe: sock
	"Devolve um Dictionary: #metodo #caminho #cabecalhos (nomes em minusculas) #corpo (ByteArray) e, quando a requisicao
	 e recusada antes do corpo, #recusa = {status. texto}. O corpo so e lido (e a memoria reservada) DEPOIS de conferir
	 o token: um Content-Length gigante sem token nao custa nada (25/12/2026)."
	| buf acc n fim txt linhas primeira cab tam corpo limite resto metodo caminho recusa |
	buf := ByteArray new: 65536.
	acc := WriteStream on: (ByteArray new: 4096).
	limite := self agora + 30000.
	fim := 0.
	[fim = 0] whileTrue: [
		self agora > limite ifTrue: [^self error: 'cabecalho HTTP nao chegou em 30 s'].
		acc position > 65536 ifTrue: [^self error: 'cabecalho HTTP passou de 64 KB'].
		n := sock receiveDataTimeout: 5 into: buf.
		n > 0
			ifTrue: [acc nextPutAll: (buf copyFrom: 1 to: n)]
			ifFalse: [sock isConnected ifFalse: [^self error: 'conexao fechada antes do cabecalho']].
		txt := acc contents asString.
		fim := txt indexOfSubCollection: self crlf, self crlf startingAt: 1].
	linhas := (txt copyFrom: 1 to: fim - 1) lines.
	primeira := linhas first findTokens: ' '.
	metodo := primeira at: 1 ifAbsent: [''].
	caminho := (primeira at: 2 ifAbsent: ['']) copyUpTo: $?.
	cab := Dictionary new.
	linhas allButFirst do: [:l | | i |
		i := l indexOf: $:.
		i > 0 ifTrue: [cab at: (l copyFrom: 1 to: i - 1) withBlanksTrimmed asLowercase
			put: (l copyFrom: i + 1 to: l size) withBlanksTrimmed]].
	recusa := self recusaAntesDoCorpo: metodo caminho: caminho cabecalhos: cab.
	recusa ifNotNil: [ | lidos fimDreno |
		"le o pouco que ja chegou (ate 64 KB, 200 ms): fechar com dado nao lido faz o Windows mandar RST e a resposta se perde"
		lidos := 0. fimDreno := self agora + 200.
		[lidos < 65536 and: [self agora < fimDreno and: [[sock dataAvailable] on: Error do: [:e | false]]]]
			whileTrue: [lidos := lidos + (sock receiveDataTimeout: 1 into: buf)].
		^Dictionary new at: #metodo put: metodo; at: #caminho put: caminho; at: #cabecalhos put: cab;
			at: #corpo put: ByteArray new; at: #recusa put: recusa; yourself].
	tam := self numero: (cab at: 'content-length' ifAbsent: [nil]) padrao: 0.
	tam > 67108864 ifTrue: [^self error: 'corpo grande demais'].
	((cab at: 'expect' ifAbsent: ['']) asLowercase = '100-continue')
		ifTrue: [sock sendData: 'HTTP/1.1 100 Continue', self crlf, self crlf].
	resto := acc contents.
	corpo := WriteStream on: (ByteArray new: ((tam min: 1048576) max: 16)).
	resto size >= (fim + 4) ifTrue: [corpo nextPutAll: (resto copyFrom: fim + 4 to: resto size)].
	limite := self agora + 60000.
	[corpo position < tam] whileTrue: [
		self agora > limite ifTrue: [^self error: 'corpo HTTP incompleto em 60 s'].
		n := sock receiveDataTimeout: 5 into: buf.
		n > 0
			ifTrue: [corpo nextPutAll: (buf copyFrom: 1 to: n)]
			ifFalse: [sock isConnected ifFalse: [^self error: 'conexao fechada no meio do corpo']]].
	corpo := corpo contents.
	corpo size > tam ifTrue: [corpo := corpo copyFrom: 1 to: tam].
	^Dictionary new
		at: #metodo put: metodo;
		at: #caminho put: caminho;
		at: #cabecalhos put: cab;
		at: #corpo put: corpo;
		yourself! !

!ImperiumServidor class methodsFor: 'http'!
recusaAntesDoCorpo: metodo caminho: caminho cabecalhos: cab
	"nil = pode ler o corpo. Recusa: pedido de navegador (Origin), token ausente ou errado, POST sem Content-Length."
	(cab includesKey: 'origin') ifTrue: [^{403. 'recusado: pedido com Origin (navegador); o servidor so atende clientes locais sem Origin'}].
	(metodo = 'GET' and: [caminho = '/ping']) ifTrue: [^nil].
	(self tokenValido: (cab at: 'x-token' ifAbsent: [''])) ifFalse: [^{403. 'recusado: token ausente ou invalido'}].
	(metodo = 'POST' and: [(cab includesKey: 'content-length') not]) ifTrue: [
		^{411. ((cab includesKey: 'transfer-encoding')
			ifTrue: ['recusado: corpo em partes (Transfer-Encoding) nao e aceito; mande com Content-Length']
			ifFalse: ['recusado: POST sem Content-Length'])}].
	^nil! !

!ImperiumServidor class methodsFor: 'http'!
responder: req
	| m c h |
	m := req at: #metodo.
	c := req at: #caminho.
	h := req at: #cabecalhos.
	(req includesKey: #recusa) ifTrue: [^req at: #recusa].
	(m = 'GET' and: [c = '/ping']) ifTrue: [^{200. 'ok'}].
	(self tokenValido: (h at: 'x-token' ifAbsent: [''])) ifFalse: [^{403. 'recusado: token ausente ou invalido'}].
	UltimaRequisicao := self agora.
	m = 'POST' ifFalse: [^{405. 'use POST'}].
	c = '/eval' ifTrue: [^self avaliarRequisicao: req].
	c = '/diga' ifTrue: [^self digaRequisicao: req].
	c = '/salvar' ifTrue: [^self salvar].
	c = '/sair' ifTrue: [^{200. 'saindo sem salvar'. #sair}].
	^{404. 'rota desconhecida: ', c}! !

!ImperiumServidor class methodsFor: 'http'!
razao: status
	^status caseOf: {
		[200] -> ['OK']. [400] -> ['Bad Request']. [403] -> ['Forbidden']. [404] -> ['Not Found'].
		[405] -> ['Method Not Allowed']. [411] -> ['Length Required']. [500] -> ['Internal Server Error']. [504] -> ['Gateway Timeout']}
		otherwise: ['Status']! !

!ImperiumServidor class methodsFor: 'http'!
enviar: resp em: sock
	| corpo cab |
	corpo := (resp at: 2) asString asUtf8Bytes.
	cab := 'HTTP/1.1 ', (resp at: 1) printString, ' ', (self razao: (resp at: 1)), self crlf,
		'Content-Type: text/plain; charset=utf-8', self crlf,
		'Content-Length: ', corpo size printString, self crlf,
		'Connection: close', self crlf, self crlf.
	sock sendData: cab asByteArray, corpo! !

!ImperiumServidor class methodsFor: 'avaliacao'!
avaliarRequisicao: req
	| h codigo limite maximo bruto formato resp |
	h := req at: #cabecalhos.
	codigo := CharacterSequence fromUtf8Bytes: (req at: #corpo).
	codigo := codigo withLineEndings: self nl.
	limite := self numero: (h at: 'x-timeout' ifAbsent: [nil]) padrao: self limitePadrao.
	limite = 0 ifTrue: [limite := self limitePadrao].
	maximo := self numero: (h at: 'x-max' ifAbsent: [nil]) padrao: self maximoPadrao.
	bruto := (h at: 'x-bruto' ifAbsent: ['0']) = '1'.
	formato := (h at: 'x-formato' ifAbsent: [self formatoDe: codigo]) asLowercase.
	resp := self avaliar: codigo formato: formato limite: limite maximo: maximo bruto: bruto.
	"Erro em uma linha, sem pilha, a nao ser com X-Pilha: 1."
	((h at: 'x-pilha' ifAbsent: ['0']) = '1' or: [(resp at: 1) = 200])
		ifFalse: [resp at: 2 put: (self emUmaLinha: (resp at: 2))].
	^resp! !

!ImperiumServidor class methodsFor: 'avaliacao'!
digaRequisicao: req
	"POST /diga: corpo = texto livre em UTF-8, entregue a ImperiumNatural respondeTexto:. Sem o pacote natural, uma linha clara."
	| h texto limite maximo natural |
	natural := Smalltalk at: #ImperiumNatural ifAbsent: [nil].
	natural isNil ifTrue: [^{200. 'linguagem natural não carregada nesta imagem (falta o pacote nucleo\natural\carrega.st); use /eval'}].
	h := req at: #cabecalhos.
	texto := (CharacterSequence fromUtf8Bytes: (req at: #corpo)) withLineEndings: self nl.
	limite := self numero: (h at: 'x-timeout' ifAbsent: [nil]) padrao: self limitePadrao.
	limite = 0 ifTrue: [limite := self limitePadrao].
	maximo := self numero: (h at: 'x-max' ifAbsent: [nil]) padrao: self maximoPadrao.
	^self comLimite: limite fazer: [
		[{200. self truncar: (natural respondeTexto: texto) asString maximo: maximo}]
			on: Error, Warning, Halt do: [:e | e return: {500. self emUmaLinha: (self textoErro: e)}]]! !

!ImperiumServidor class methodsFor: 'avaliacao'!
emUmaLinha: texto
	"Erro de sintaxe: junta a mensagem e o trecho numa linha. Os outros: so a primeira linha (sem a pilha)."
	| t |
	t := texto asString.
	(t beginsWith: 'ERRO DE SINTAXE')
		ifTrue: [t := (t lines collect: [:l | l withBlanksTrimmed]) inject: '' into: [:a :l | a isEmpty ifTrue: [l] ifFalse: [a, ' ', l]]]
		ifFalse: [t := t lines isEmpty ifTrue: [t] ifFalse: [t lines first]].
	^t! !

!ImperiumServidor class methodsFor: 'avaliacao'!
formatoDe: codigo
	"chunks quando o corpo tem cara de arquivo .st: alguma linha termina em exclamacao."
	(codigo lines anySatisfy: [:l | l withBlanksTrimmed endsWith: '!!']) ifTrue: [^'chunks'].
	^'doit'! !

!ImperiumServidor class methodsFor: 'avaliacao'!
avaliar: codigo formato: formato limite: segundos maximo: maximo bruto: bruto
	"Cada chamada roda num processo proprio, abaixo do servidor; ao estourar o tempo, o processo e terminado."
	^self comLimite: segundos fazer: [self executar: codigo formato: formato maximo: maximo bruto: bruto]! !

!ImperiumServidor class methodsFor: 'avaliacao'!
comLimite: segundos fazer: bloco
	"Roda o bloco (que devolve {status. texto}) num processo proprio, abaixo do servidor.
	 Tempo esgotado: o processo e suspenso na hora e terminado AO FUNDO (o ensure: dele roda num processo de prioridade
	 baixa, com prazo de 30 s); a resposta 504 sai no prazo mesmo com laco ou espera dentro de ensure:.
	 No fim (com ou sem tempo esgotado), os processos que a chamada deixou vivos descem para a prioridade de fundo,
	 para um laco deixado por forkAt: nao travar as chamadas seguintes (25/12/2026)."
	| sem resposta proc fim antes |
	antes := self processosVivos.
	sem := Semaphore new.
	proc := self
		rodar: [resposta := bloco value. sem signal]
		nome: 'Imperium avaliacao'
		prioridade: Processor userSchedulingPriority.
	fim := self agora + (segundos * 1000) rounded.
	[resposta isNil and: [proc isTerminated not and: [self agora < fim]]]
		whileTrue: [sem waitTimeoutMSecs: ((fim - self agora) min: 500 max: 1)].
	UltimaRequisicao := self agora.
	(resposta isNil and: [proc isTerminated not]) ifTrue: [self encerrarAoFundo: proc].
	self rebaixarNovos: antes alem: proc.
	resposta ifNotNil: [^resposta].
	proc isTerminated ifFalse: [
		^{504. 'TEMPO ESGOTADO: a avaliacao passou de ', segundos printString, ' s; o processo da chamada foi suspenso e esta sendo terminado ao fundo (o servidor segue no ar).'}].
	^{500. 'ERRO: o processo da avaliacao terminou sem resposta'}! !

!ImperiumServidor class methodsFor: 'avaliacao'!
processosVivos
	^(Process allInstances reject: [:p | p isTerminated]) asIdentitySet! !

!ImperiumServidor class methodsFor: 'avaliacao'!
rebaixarNovos: antes alem: proc
	"Processo criado durante a chamada e ainda vivo, com prioridade de usuario ou acima: desce para a de fundo."
	| nossos |
	nossos := self travado: [Processos ifNil: [IdentitySet new] ifNotNil: [:c | c copy]].
	Process allInstances do: [:p |
		(p isTerminated not and: [p ~~ proc and: [(antes includes: p) not and: [(nossos includes: p) not
			and: [p priority >= Processor userSchedulingPriority]]]])
				ifTrue: [
					[p priority: Processor userBackgroundPriority] on: Error do: [:e | nil].
					self anotar: 'processo deixado por uma avaliacao desceu para o fundo: ', ([p name] on: Error do: [:e | '?']) asString]]! !

!ImperiumServidor class methodsFor: 'avaliacao'!
encerrarAoFundo: proc
	"Suspende na hora e termina num processo de prioridade baixa (o ensure: do processo roda la). Se o encerramento
	 passar de 30 s (laco dentro de ensure:), os dois ficam suspensos e abandonados: o servidor nunca espera por eles."
	| t |
	proc isTerminated ifTrue: [^self].
	[proc suspend] on: Error do: [:e | nil].
	[proc priority: Processor userBackgroundPriority] on: Error do: [:e | nil].
	t := self rodar: [[proc terminate] on: Error do: [:e | nil]]
		nome: 'Imperium encerra'
		prioridade: Processor userBackgroundPriority.
	self rodar: [
			(Delay forSeconds: 30) wait.
			t isTerminated ifFalse: [
				[t suspend] on: Error do: [:e | nil].
				[proc suspend] on: Error do: [:e | nil].
				self travado: [Processos ifNotNil: [:c | c remove: t ifAbsent: [nil]. c remove: proc ifAbsent: [nil]]].
				self anotar: 'abandonado: o ensure: de uma avaliacao passou de 30 s ao ser terminado']]
		nome: 'Imperium vigia do encerramento'
		prioridade: Processor userInterruptPriority! !

!ImperiumServidor class methodsFor: 'avaliacao'!
executar: codigo formato: formato maximo: maximo bruto: bruto
	"Roda no processo da chamada. Nada abre janela: erro, aviso, Halt, sintaxe, variavel nao declarada
	 e pedidos de interacao (ImperiumErroDeInteracao) viram texto."
	| fase valor texto |
	fase := #compilando.
	^[[[[
		valor := formato = 'chunks'
			ifTrue: [fase := #executando. self arquivar: codigo]
			ifFalse: [self compilarEExecutar: codigo aoExecutar: [fase := #executando]].
		texto := bruto ifTrue: [valor asString] ifFalse: [valor printString].
		{200. self truncar: texto maximo: maximo}]
			on: UndeclaredVariableReference, UndeclaredVariable do: [:e |
				fase = #compilando
					ifTrue: [e return: {400. self textoNaoDeclarada: e}]
					ifFalse: [e pass]]]
			on: UndeclaredVariableWarning do: [:e |
				fase = #compilando
					ifTrue: [e return: {400. self textoNaoDeclarada: e}]
					ifFalse: [e resume: true]]]
			on: SyntaxErrorNotification do: [:e | e return: {400. self textoSintaxe: e codigo: codigo}]]
			on: Error, Warning, Halt do: [:e | e return: {500. self truncar: (self textoErro: e) maximo: (maximo max: 2000)}]! !

!ImperiumServidor class methodsFor: 'avaliacao'!
compilarEExecutar: codigo aoExecutar: bloco
	| compilador no metodo |
	compilador := Compiler new.
	no := compilador compileNoPattern: codigo in: UndefinedObject context: nil notifying: nil
		ifFail: [^self error: 'falha de compilacao'].
	metodo := no generate.
	metodo methodNode: no.
	bloco value.
	^compilador evaluateMethod: metodo to: nil logged: false profiled: false! !

!ImperiumServidor class methodsFor: 'avaliacao'!
arquivar: codigo
	"Corpo em formato de chunks (como um .st): fileIn sem barra de progresso."
	| antes depois |
	antes := Undeclared keys asSet.
	codigo readStream fileInInformingTo: [:posicao | nil].
	depois := Undeclared keys reject: [:k | antes includes: k].
	^depois isEmpty
		ifTrue: ['fileIn ok']
		ifFalse: ['fileIn ok; nao declaradas: ', (depois asArray collect: [:k | k asString]) printString]! !

!ImperiumServidor class methodsFor: 'avaliacao'!
truncar: texto maximo: maximo
	(maximo <= 0 or: [texto size <= maximo]) ifTrue: [^texto].
	^(texto copyFrom: 1 to: maximo), self reticencias, ' +', (texto size - maximo) printString, ' caracteres'! !

!ImperiumServidor class methodsFor: 'avaliacao'!
nomeNaoDeclarada: e
	(e respondsTo: #varName) ifTrue: [^e varName asString].
	^[(e instVarNamed: 'name') asString] on: Error do: [:x | '?']! !

!ImperiumServidor class methodsFor: 'avaliacao'!
textoNaoDeclarada: e
	^'ERRO: variavel nao declarada: ', (self nomeNaoDeclarada: e),
		' (declare entre | | ou, para classe criada na mesma chamada, use Smalltalk at: #Nome)', (self sugestaoParaNome: (self nomeNaoDeclarada: e))! !

!ImperiumServidor class methodsFor: 'avaliacao'!
sugestaoParaErro: e
	"Mensagem inexistente em objeto do Imperium: até 3 parecidas, para acrescentar no fim da linha do erro; '' nos outros casos. Nunca falha.
	 Procura na própria classe; depois no outro lado dela (instância ou classe); por último, nas outras classes Imperium."
	| classe outra sel limite nomes |
	^[((e isKindOf: MessageNotUnderstood) and: [
		classe := e receiver class.
		classe theNonMetaClass name beginsWith: 'Imperium'])
			ifTrue: [
				sel := e message selector asString.
				limite := sel size // 3 max: 1.
				nomes := self parecidosCom: sel em: (self mensagensDe: classe) limite: limite.
				nomes isEmpty ifTrue: [
					outra := classe isMeta ifTrue: [classe soleInstance] ifFalse: [classe class].
					nomes := (self parecidosCom: sel em: (self mensagensDe: outra) limite: limite) collect: [:n | outra name, '>>', n]].
				nomes isEmpty ifTrue: [nomes := self parecidosNasOutrasClasses: sel limite: limite].
				self textoDosParecidos: nomes]
			ifFalse: ['']]
		on: Error do: [:x | '']! !

!ImperiumServidor class methodsFor: 'avaliacao'!
parecidosNasOutrasClasses: sel limite: limite
	"Até 3 'Classe>>mensagem' das classes Imperium, só com as mesmas quatro primeiras letras (menos que isso traz ruído)."
	| comeco onde |
	sel size < 5 ifTrue: [^#()].
	comeco := sel copyFrom: 1 to: 4.
	onde := Dictionary new.
	(Smalltalk classNames select: [:n | n beginsWith: 'Imperium']) asArray sort do: [:n | | c |
		c := Smalltalk at: n.
		{c. c class} do: [:k | k selectorsDo: [:s |
			((s beginsWith: comeco) and: [s asString ~= sel and: [(onde includesKey: s asString) not
				and: [((k organization categoryOfElement: s) asString beginsWith: 'priv') not]]])
					ifTrue: [onde at: s asString put: k name]]]].
	^(self parecidosCom: sel em: onde keys limite: limite) collect: [:s | (onde at: s), '>>', s]! !

!ImperiumServidor class methodsFor: 'avaliacao'!
sugestaoParaNome: nome
	"Nome com inicial maiúscula não declarado: até 3 classes do Imperium parecidas (com ou sem o prefixo Imperium); '' nos outros casos. Nunca falha."
	| curto |
	^[(nome size >= 3 and: [nome first isUppercase])
		ifTrue: [
			curto := (nome beginsWith: 'Imperium') ifTrue: [nome copyFrom: 'Imperium' size + 1 to: nome size] ifFalse: [nome].
			self textoDosParecidos: (self
				parecidosCom: 'Imperium', curto
				em: (Smalltalk classNames select: [:n | n size > 'Imperium' size and: [n beginsWith: 'Imperium']])
				limite: (curto size // 3 max: 1))]
		ifFalse: ['']]
		on: Error do: [:x | '']! !

!ImperiumServidor class methodsFor: 'avaliacao'!
mensagensDe: umaClasse
	"Seletores que a classe entende, com os herdados até antes de Object (ou de Class, do lado da classe), sem as categorias privadas."
	| achados c |
	achados := Set new.
	c := umaClasse.
	[c isNil or: [c == Class or: [#(Object ProtoObject) includes: c theNonMetaClass name]]] whileFalse: [
		c selectorsDo: [:s |
			(((c organization categoryOfElement: s) ifNil: ['']) asString asLowercase beginsWith: 'priv')
				ifFalse: [achados add: s asString]].
		c := c superclass].
	^achados! !

!ImperiumServidor class methodsFor: 'avaliacao'!
parecidosCom: nome em: candidatos limite: limite
	"Até 3 candidatos, do mais parecido ao menos: distância de edição até o limite; depois, os que começam pelo nome (ou o contrário)."
	| alvo notas |
	alvo := nome asLowercase.
	notas := OrderedCollection new.
	candidatos do: [:x | | t d dif |
		t := x asString asLowercase.
		dif := (alvo size - t size) abs.
		d := dif <= limite ifTrue: [self distanciaDe: alvo ate: t] ifFalse: [limite + 1].
		(d > limite and: [(alvo size min: t size) >= 3 and: [(t beginsWith: alvo) or: [alvo beginsWith: t]]])
			ifTrue: [d := limite + dif. notas add: {d. x asString}]
			ifFalse: [d <= limite ifTrue: [notas add: {d. x asString}]]].
	notas := notas asArray sort: [:a :b | a first < b first or: [a first = b first and: [a second <= b second]]].
	^(notas copyFrom: 1 to: (notas size min: 3)) collect: [:n | n second]! !

!ImperiumServidor class methodsFor: 'avaliacao'!
distanciaDe: a ate: b
	"Quantas letras trocar, pôr ou tirar para ir de a até b."
	| antes agora |
	antes := (0 to: b size) asArray.
	1 to: a size do: [:i |
		agora := Array new: b size + 1.
		agora at: 1 put: i.
		1 to: b size do: [:j |
			agora at: j + 1 put: (((antes at: j + 1) + 1 min: (agora at: j) + 1)
				min: (antes at: j) + ((a at: i) = (b at: j) ifTrue: [0] ifFalse: [1]))].
		antes := agora].
	^antes last! !

!ImperiumServidor class methodsFor: 'avaliacao'!
textoDosParecidos: nomes
	"' (parecidos: a, b)' em até 120 caracteres; '' sem nome nenhum"
	| t |
	nomes isEmpty ifTrue: [^''].
	t := ' (parecidos: ', (nomes inject: '' into: [:a :n | a isEmpty ifTrue: [n] ifFalse: [a, ', ', n]]), ')'.
	^t size <= 120 ifTrue: [t] ifFalse: [self textoDosParecidos: nomes allButLast]! !

!ImperiumServidor class methodsFor: 'avaliacao'!
textoSintaxe: e codigo: codigo
	| pos ini fim |
	pos := [e location] on: Error do: [:x | 0].
	ini := (pos - 40) max: 1.
	fim := (pos + 20) min: codigo size.
	^'ERRO DE SINTAXE: ', ([e errorMessage] on: Error do: [:x | e messageText]) asString,
		' (posicao ', pos printString, ')', self nl,
		'  ', (ini <= fim ifTrue: [(codigo copyFrom: ini to: (pos - 1 max: ini - 1)), ' <<aqui>> ', (codigo copyFrom: (pos max: 1) to: fim)] ifFalse: [''])! !

!ImperiumServidor class methodsFor: 'avaliacao'!
descricao: e
	| t |
	t := [e messageText] on: Error do: [:x | nil].
	(t isNil or: [t isEmpty]) ifTrue: [t := [e description] on: Error do: [:x | '?']].
	^t asString! !

!ImperiumServidor class methodsFor: 'avaliacao'!
textoErro: e
	"Primeira linha = descricao; depois ate 5 quadros da pilha, parando no DoIt."
	| t ctx |
	t := 'ERRO: ', e class name, ': ', (self descricao: e), (self sugestaoParaErro: e).
	ctx := [e signalerContext] on: Error do: [:x | nil].
	1 to: 5 do: [:i |
		ctx ifNotNil: [
			t := t, self nl, '  ', ([ctx printString] on: Error do: [:x | '?']).
			ctx := ((ctx method notNil and: [ctx method selector = #DoIt]) or: [ctx receiver == self and: [ctx method selector ~= #recusarInteracao:]])
				ifTrue: [nil]
				ifFalse: [ctx sender]]].
	^t! !

!ImperiumServidor class methodsFor: 'bloqueios'!
recusarInteracao: texto
	"Chamado no inicio dos metodos que abririam menu, confirmacao ou pedido de texto."
	Ativo == true ifFalse: [^self].
	^ImperiumErroDeInteracao new signal: 'pedido de interacao bloqueado no servidor (menu, confirmacao ou texto): ',
		(texto ifNil: ['sem titulo']) asString! !

!ImperiumServidor class methodsFor: 'bloqueios'!
bloqueios
	^{
		{PopUpMenu. #startUpWithCaption:at:allowKeyboard:. 'captionOrNil'}.
		{MenuMorph. #invokeModal:. '''menu'''}.
		{MVCMenuMorph. #invokeAt:allowKeyboard:. '''menu'''}.
		{StringRequestMorph class. #request:initialAnswer:orCancel:. 'queryString'}.
		{StringRequestMorph class. #request:initialAnswer:verifying:. 'queryString'}}! !

!ImperiumServidor class methodsFor: 'bloqueios'!
instalarBloqueios
	| ok |
	ok := 0.
	self bloqueios do: [:b |
		[self bloquear: (b at: 1) seletor: (b at: 2) argumento: (b at: 3). ok := ok + 1]
			on: Error do: [:e | self anotar: 'bloqueio nao instalado em ', (b at: 1) name, '>>', (b at: 2), ': ', (self descricao: e)]].
	self anotar: 'bloqueios de interacao: ', ok printString, ' de ', self bloqueios size printString! !

!ImperiumServidor class methodsFor: 'bloqueios'!
bloquear: classe seletor: seletor argumento: expressao
	"Insere 'ImperiumServidor recusarInteracao: <expressao>.' logo depois do padrao do metodo (uma vez so)."
	| fonte i novo |
	(classe includesSelector: seletor) ifFalse: [^self].
	fonte := (classe sourceCodeAt: seletor) asString.
	(fonte includesSubString: 'ImperiumServidor recusarInteracao:') ifTrue: [^self].
	i := fonte findFirst: [:c | c = Character lf or: [c = Character cr]].
	i = 0 ifTrue: [^self].
	i := self posicaoDoCorpo: fonte depoisDe: i + 1.
	novo := (fonte copyFrom: 1 to: i - 1), self nl, (String with: Character tab), 'ImperiumServidor recusarInteracao: ', expressao, '.',
		self nl, (String with: Character tab), (fonte copyFrom: i to: fonte size).
	classe compile: novo classified: (classe organization categoryOfElement: seletor).
	((classe sourceCodeAt: seletor) asString includesSubString: 'ImperiumServidor recusarInteracao:')
		ifFalse: [^self error: 'o metodo nao ficou com o bloqueio']! !

!ImperiumServidor class methodsFor: 'bloqueios'!
posicaoDoCorpo: fonte depoisDe: inicio
	"Primeira posicao depois de comentarios, pragmas e temporarias que seguem o padrao do metodo."
	| p temps |
	p := inicio.
	temps := false.
	[p <= fonte size] whileTrue: [ | c |
		c := fonte at: p.
		c isSeparator
			ifTrue: [p := p + 1]
			ifFalse: [
				c = $"
					ifTrue: [
						p := p + 1.
						[p <= fonte size and: [(fonte at: p) ~= $" or: [p < fonte size and: [(fonte at: p + 1) = $"]]]]
							whileTrue: [p := (fonte at: p) = $" ifTrue: [p + 2] ifFalse: [p + 1]].
						p := p + 1]
					ifFalse: [
						c = $<
							ifTrue: [p := (fonte indexOf: $> startingAt: p ifAbsent: [fonte size]) + 1]
							ifFalse: [
								(c = $| and: [temps not])
									ifTrue: [temps := true. p := (fonte indexOf: $| startingAt: p + 1 ifAbsent: [fonte size]) + 1]
									ifFalse: [^p]]]]].
	^p! !
