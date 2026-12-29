"Carrega o assunto do MCP numa imagem (25/12/2026): ajuda por reflexão (ImperiumAjuda, agente M) e o servidor MCP em Smalltalk
 (ImperiumMcp, ImperiumMcpStdio, ImperiumMcpWin32, ImperiumTelaInvisivel, ImperiumMcpErroJsonRpc; agente H).
 Requer FFI, Network-Kernel, pontes, servidor e sistema já carregados (ordem do pacotes.txt).
 Instala a ImperiumTelaInvisivel no Display: com -headless a imagem salva nunca pinta e a VM nunca mostra a janela.
 Uso: ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\mcp\carrega.st') asFileEntry   (ou roda_cuis.ps1 -Script carrega.st)."
ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\mcp\Imperium-Ajuda.st') asFileEntry.
(Smalltalk at: #ImperiumAjuda) carregaCartoes: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\mcp\cartoes').
ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\mcp\Imperium-Mcp.st') asFileEntry.
(Smalltalk at: #ImperiumTelaInvisivel) instalar.
