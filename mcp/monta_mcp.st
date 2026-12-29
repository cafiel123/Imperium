"Prepara a imagem do MCP (agente H, 25/12/2026); chamado pelo monta_mcp.ps1 numa cópia da imagem Imperium. Grava e sai.
 1. Imperium-Mcp-Imagem.st + ImperiumImagemMcp = true: o .changes só é lido; várias conversas abrem a mesma imagem ao mesmo tempo
    (com o .changes aberto para escrita por uma VM, a segunda VM da mesma imagem trava na partida).
 2. Sem avisos de .changes nem oferta de mudanças perdidas (seriam janelas de pergunta, invisíveis, que param a partida).
 3. ImperiumTelaInvisivel no Display: com -headless nada é pintado e a VM nunca mostra a janela.
 4. Modo remoto (padrão do ImperiumMcp): repassa ao servidor da porta 47300, que é o único que grava."
| faltam |
(Smalltalk includesKey: #ImperiumMcpStdio) ifFalse: [ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\mcp\carrega.st') asFileEntry].
ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\mcp\Imperium-Mcp-Imagem.st') asFileEntry.
faltam := #(#ImperiumMcp #ImperiumMcpStdio #ImperiumMcpWin32 #ImperiumTelaInvisivel #ImperiumMcpErroJsonRpc #ImperiumAjuda #ImperiumWin32 #ImperiumProcesso #ImperiumHttp #ImperiumJson #ImperiumServidor)
	reject: [:c | Smalltalk includesKey: c].
faltam isEmpty ifFalse: [^self error: 'faltam classes na imagem do MCP: ', faltam printString].
((SystemDictionary sourceCodeAt: #openSourcesAndChanges) asString includesSubString: 'ImperiumImagemMcp')
	ifFalse: [^self error: 'o openSourcesAndChanges do MCP não compilou'].
((ProcessorScheduler class sourceCodeAt: #idleProcess) asString includesSubString: 'ImperiumImagemMcp')
	ifFalse: [^self error: 'o idleProcess do MCP não compilou'].
Smalltalk at: #ImperiumImagemMcp put: true.
Preferences at: #warnIfNoChangesFile put: false.
Preferences at: #warnAndOfferLastUserChanges put: false.
Preferences at: #checkLostChangesOnStartUp put: false.
(Smalltalk at: #ImperiumMcp) limparAjustes.
(Smalltalk at: #ImperiumTelaInvisivel) instalar.
Smalltalk snapshot: true andQuit: true embedded: false clearAllClassState: false.
