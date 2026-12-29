"Partida do MCP imperium por entrada e saída padrão (agente H, 25/12/2026). Quem lança é o Claude Code:
   Squeak.exe -headless <Imperium.image> -s <este arquivo> [chave=valor ...]
 chave=valor (opcional) vence as variáveis IMPERIUM_*: modo=local|remoto, porta=, imagem=, token=, tempo=, ocioso=, raiz=.
 Carrega o Imperium-Mcp.st se a classe faltar na imagem, liga o transporte e devolve a vez à imagem (nada é pintado: ImperiumTelaInvisivel).
 Erro aqui sai da VM com código 1 e uma linha no log (o -s do Cuis engoliria o erro e deixaria a imagem parada)."
| log anota pasta |
log := ((Smalltalk at: #ImperiumWin32 ifAbsent: [nil]) ifNotNil: [:w | (w variavel: 'LOCALAPPDATA'), '\imperium_trabalho\cuis_logs\mcp_stdio.log']) ifNil: ['mcp_stdio.log'].
anota := [:t | [log asFileEntry appendStreamDo: [:s | s nextPutAll: DateAndTime now printString; space; nextPutAll: t asString; newLine]] on: Error do: [:e | nil]].
[
	Utilities authorInitialsPerSe isEmptyOrNil ifTrue: [Utilities setAuthorName: 'Imperium MCP' initials: 'imperium'].
	pasta := ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\mcp').
	Smalltalk startUpScriptArguments do: [:a | | i |
		i := a indexOf: $=.
		i > 1 ifTrue: [
			(a copyFrom: 1 to: i - 1) = 'raiz' ifTrue: [pasta := (a copyFrom: i + 1 to: a size), '\mcp'].
			[(Smalltalk at: #ImperiumMcp) ajustar: (a copyFrom: 1 to: i - 1) valor: (a copyFrom: i + 1 to: a size)]
				on: Error do: [:e | nil]]].
	(Smalltalk includesKey: #ImperiumMcpStdio) ifFalse: [
		(pasta, '\Imperium-Mcp.st') asFileEntry readStreamDo: [:s | s fileInInformingTo: [:p | nil]].
		Smalltalk startUpScriptArguments do: [:a | | i |
			i := a indexOf: $=.
			i > 1 ifTrue: [(Smalltalk at: #ImperiumMcp) ajustar: (a copyFrom: 1 to: i - 1) valor: (a copyFrom: i + 1 to: a size)]]].
	(Smalltalk at: #ImperiumTelaInvisivel) instalar.
	(Smalltalk at: #ImperiumMcpStdio) iniciar.
	"O -s roda dentro do processo da interface (Morphic). Parado aqui para sempre, o mundo não gira: sem CPU gasta à toa (sem tela não há o que desenhar).
	 O MCP corre em processos próprios; a VM sai quando a entrada padrão fecha."
	Semaphore new wait
] on: Error do: [:e |
	anota value: 'ERRO na partida do MCP: ', e class name, ': ', e messageText asString.
	Smalltalk quitPrimitive: 1].
