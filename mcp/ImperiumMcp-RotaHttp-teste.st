'ImperiumMcp-RotaHttp-teste.st (agente H, 25/12/2026): SÓ PARA TESTE, carregado pelo teste_mcp.st no servidor de teste (imagem agente_H_srv, sem salvar).
 Mostra as linhas que o dono do servidor\Imperium-Servidor.st acrescentaria para a rota POST /mcp: os dois métodos abaixo são cópia dos dele
 com as linhas marcadas "[MCP]" (cópia de 25/12/2026, 04h50, já com a recusa antes do corpo: Origin, token, 411). Não entra na imagem final.'!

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
	c = '/mcp' ifTrue: [^(Smalltalk at: #ImperiumMcp ifAbsent: [nil]) ifNil: [{404. 'MCP nao carregado nesta imagem'}] ifNotNil: [:mcp | mcp respondaHttp: req]].	"[MCP]"
	m = 'POST' ifFalse: [^{405. 'use POST'}].
	c = '/eval' ifTrue: [^self avaliarRequisicao: req].
	c = '/diga' ifTrue: [^self digaRequisicao: req].
	c = '/salvar' ifTrue: [^self salvar].
	c = '/sair' ifTrue: [^{200. 'saindo sem salvar'. #sair}].
	^{404. 'rota desconhecida: ', c}! !

!ImperiumServidor class methodsFor: 'http'!
enviar: resp em: sock
	| corpo cab tipo |
	corpo := (resp at: 2) asString asUtf8Bytes.
	tipo := (resp size >= 4 and: [(resp at: 4) notNil]) ifTrue: [resp at: 4] ifFalse: ['text/plain; charset=utf-8'].	"[MCP]"
	cab := 'HTTP/1.1 ', (resp at: 1) printString, ' ', (self razao: (resp at: 1)), self crlf,
		'Content-Type: ', tipo, self crlf,	"[MCP]"
		'Content-Length: ', corpo size printString, self crlf,
		'Connection: close', self crlf, self crlf.
	sock sendData: cab asByteArray, corpo! !
