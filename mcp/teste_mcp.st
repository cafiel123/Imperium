"Teste de ponta a ponta do MCP imperium em Smalltalk, pelo protocolo MCP de verdade (JSON-RPC por stdio), sem Python (agente H, 25/12/2026).
 Uso: roda_cuis.ps1 -Script teste_mcp.st -Imagem agente_H [-Limite 500] [<pasta de trabalho>]
 A imagem que roda o teste precisa do carrega.st (ImperiumMcp) e é a origem das cópias: <imagem>_mcp (o MCP lançado como o Claude Code
 o lança: Squeak.exe -headless <imagem> -s mcp_stdio.st) e <imagem>_srv (servidor HTTP de teste, porta 47380, para o modo remoto e a rota /mcp).
 Grava OK/FALHA por item e, na última linha, 'OK n / FALHA m' em <pasta>\resultado_teste.txt. Nunca escreve o token: só confere que não vaza."
| args pasta saida anota ok falha confere vm imgs mcpSt filho C T W tok tokArq r t dt frio quentes cli cli2 fw jan jan2 linha linhasTodas
  mem tamTools tamInstr porta abre fecha ps http resp ini res id1 id2 t0 extras cancelado ordem nomeImg fonteMcp copia |
args := Smalltalk startUpScriptArguments.
pasta := args isEmpty ifTrue: [(ImperiumWin32 variavel: 'LOCALAPPDATA'), '\imperium_trabalho\imperium_H'] ifFalse: [args first].
saida := (pasta, '\resultado_teste.txt') asFileEntry.
saida forceWriteStreamDo: [:s | s nextPutAll: 'teste_mcp.st ', Date today printString, ' ', Time now printString; newLine].
anota := [:x | saida appendStreamDo: [:s | s nextPutAll: x asString; newLine]].
ok := 0. falha := 0.
confere := [:nome :cond :detalhe | | mostra |
	mostra := detalhe asString copyReplaceAll: (String with: Character lf) with: ' / '.
	mostra size > 140 ifTrue: [mostra := (mostra copyFrom: 1 to: 140), '...'].
	cond == true
		ifTrue: [ok := ok + 1. anota value: 'OK    ', nome, ': ', mostra]
		ifFalse: [falha := falha + 1. anota value: 'FALHA ', nome, ': ', mostra]].
ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\mcp\ImperiumMcp-Teste.st') asFileEntry.
C := Smalltalk at: #ImperiumMcpCliente.
T := Smalltalk at: #ImperiumMcpTeste.
W := Smalltalk at: #ImperiumMcpWin32.
vm := (ImperiumWin32 variavel: 'LOCALAPPDATA'), '\Programs\Cuis\CuisVM.app\Contents\Windows-x86_64\Squeak.exe'.
imgs := (ImperiumWin32 variavel: 'LOCALAPPDATA'), '\Programs\Cuis\CuisImage\'.
mcpSt := ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\mcp\mcp_stdio.st').
tokArq := pasta, '\token.txt'.
porta := 47380.
abre := ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\servidor\abre_imperium.ps1').
fecha := ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\servidor\fecha_imperium.ps1').
ps := [:arquivo :lista | (ImperiumProcesso programa: 'powershell.exe' argumentos: {'-NoProfile'. '-ExecutionPolicy'. 'Bypass'. '-File'. arquivo}, lista) limite: 180; executa].
filho := [:extra | C linha: '"', vm, '" -headless "', imgs, nomeImg, '_mcp.image" -s "', mcpSt, '"', extra].

"1. carga: o carregador do Cuis engole erro de compilação; confere classe por classe e método por método"
#('Imperium-Mcp.st' 'Imperium-Ajuda.st') do: [:f | | c |
	c := T confere: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\mcp\'), f.
	confere value: 'carga de ', f value: ((c at: 2) isEmpty and: [(c at: 1) > 10])
		value: (c at: 1) printString, ' métodos; classes ', (c at: 3) printString, '; faltas ', (c at: 2) printString].
confere value: 'Display é a ImperiumTelaInvisivel' value: Display class name = #ImperiumTelaInvisivel value: Display class name.

"núcleo sem transporte"
r := (Smalltalk at: #ImperiumMcp) responda: '{"jsonrpc":"2.0","id":7,"method":"ping"}'.
confere value: 'núcleo: ping' value: r = '{"jsonrpc":"2.0","id":7,"result":{}}' value: r.
r := (Smalltalk at: #ImperiumMcp) responda: '{"jsonrpc":"2.0","method":"notifications/initialized"}'.
confere value: 'núcleo: notificação não tem resposta' value: r isNil value: r printString.

"imagens de trabalho: cópias desta"
nomeImg := Smalltalk imageName asFileEntry name copyReplaceAll: '.image' with: ''.
copia := [:para | ImperiumProcesso powershell: 'foreach ($e in ''image'',''changes'') { Copy-Item -LiteralPath ("' , imgs , nomeImg , '." + $e) -Destination ("' , imgs , para , '." + $e) -Force }'].
copia value: nomeImg, '_mcp'.
copia value: nomeImg, '_srv'.

"2. modo local (padrão): o MCP é a própria imagem"
t0 := Time millisecondClockValue.
cli := filho value: ' modo=local tempo=8'.
jan := T vigiaJanelas: cli filho pid por: 6000.
ini := cli inicia.
res := cli pede: 'tools/list' params: nil.
linha := cli linhas isEmpty ifTrue: [0] ifFalse: [cli linhas last size].
r := cli imperium: '3 + 4'.
frio := Time millisecondClockValue - t0.
confere value: 'initialize' value: (ini notNil and: [((ini at: 'result') at: 'protocolVersion') = '2025-06-18'
	and: [(((ini at: 'result') at: 'serverInfo') at: 'name') = 'imperium']]) value: (ini ifNil: ['sem resposta'] ifNotNil: [:x | ImperiumJson escrever: (x at: 'result')]).
tamTools := (ImperiumJson escrever: ((res at: 'result') at: 'tools')) size.
tamInstr := ((ini at: 'result') at: 'instructions') size.
confere value: 'tools/list' value: ((((res at: 'result') at: 'tools') collect: [:x | x at: 'name']) asArray = #('imperium' 'imperium_ajuda') and: [tamTools + tamInstr <= 750])
	value: tamTools printString, ' caracteres + ', tamInstr printString, ' de instructions = ', (tamTools + tamInstr) printString, ' (linha do tools/list ', linha printString, ')'.
confere value: 'a frio: lançar a VM → 7' value: (r first = '7') value: r first, ' em ', frio printString, ' ms (lançar + initialize + tools/list + imperium)'.
quentes := (1 to: 5) collect: [:i | (cli imperium: '3 + 4') second].
confere value: 'chamadas seguintes (5)' value: (cli imperium: '3 + 4') first = '7'
	value: 'média ', ((quentes inject: 0 into: [:a :b | a + b]) // 5) printString, ' ms, máx ', (quentes inject: 0 into: [:a :b | a max: b]) printString, ' ms'.
(Delay forMilliseconds: 300) wait.
[(jan at: 2) < 50] whileTrue: [(Delay forMilliseconds: 100) wait].
confere value: 'nenhuma janela visível (do lançamento até 6 s)' value: ((jan at: 1) = 0 and: [(jan at: 2) > 50])
	value: (jan at: 2) printString, ' olhadas, visível em ', (jan at: 1) printString, '; janelas do processo: ', (jan at: 3) printString.
r := cli imperium: '''ação é ótima, coração'' , '' — ok'' , ''ç'' size printString'.
confere value: 'código com acento' value: r first = '''ação é ótima, coração — ok1''' value: r first.
r := cli imperium: '3 + '.
confere value: 'erro de sintaxe em uma linha' value: ((r first beginsWith: 'ERRO DE SINTAXE') and: [(r first includes: Character lf) not]) value: r first.
r := cli imperium: '1 / 0'.
confere value: 'erro de execução em uma linha' value: ((r first beginsWith: 'ERRO: ZeroDivide') and: [(r first includes: Character lf) not]) value: r first.
r := cli imperium: 'xyzNaoExiste + 1'.
confere value: 'variável não declarada' value: ((r first beginsWith: 'ERRO: variavel nao declarada') and: [(r first includes: Character lf) not]) value: r first.
r := cli imperium: '(1 to: 5000) asArray' max: 200.
confere value: 'resposta longa cortada (max 200)' value: (r first size < 240 and: [r first includesSubString: 'caracteres']) value: r first size printString, ': ', (r first last: 30).
r := cli imperium: '(1 to: 5000) asArray'.
confere value: 'corte padrão (2000)' value: (r first size between: 2000 and: 2039) value: r first size printString, ' caracteres'.
r := cli imperium: '[true] whileTrue: [3 + 4]'.
confere value: 'laço sem fim (limite 8 s)' value: ((r first beginsWith: 'TEMPO ESGOTADO') and: [r second between: 8000 and: 12999]) value: r first, ' [', r second printString, ' ms]'.
r := cli imperium: '1 + 1'.
confere value: 'segue no ar depois do laço' value: r first = '2' value: r first.
cli imperium: 'Smalltalk at: #ImperiumTesteH put: 41. 0'.
r := cli imperium: '(Smalltalk at: #ImperiumTesteH) + 1'.
confere value: 'duas chamadas mantendo estado' value: r first = '42' value: r first.
r := cli chama: 'imperium_ajuda' args: Dictionary new.
confere value: 'imperium_ajuda()' value: ((r first includesSubString: 'ImperiumServidor') and: [(r first includesSubString: 'ImperiumAjuda') and: [r first includesSubString: 'ImperiumMcp']]) value: r first size printString, ' caracteres: ', r first.
r := cli ajuda: 'ImperiumServidor'.
confere value: 'imperium_ajuda(''ImperiumServidor'')' value: (r first includesSubString: 'iniciarNaPorta:ocioso:') value: r first size printString, ' caracteres'.
r := cli ajuda: 'ImperiumServidor class>>porta'.
confere value: 'imperium_ajuda(''Classe class>>seletor'')' value: (r first includesSubString: '^Porta') value: r first.
r := cli ajuda: 'token'.
confere value: 'imperium_ajuda(''token'') = busca' value: (r first includesSubString: 'ImperiumServidor class>>token') value: r first.
r := cli ajuda: 'estado'.
confere value: 'imperium_ajuda(''estado'')' value: ((r first beginsWith: 'no ar') and: [r first includesSubString: 'MB']) value: r first.

"protocolo: erros JSON-RPC e notificações"
r := cli pede: 'metodo/inexistente' params: nil.
confere value: 'método inexistente = -32601' value: ((r at: 'error' ifAbsent: [Dictionary new]) at: 'code' ifAbsent: [nil]) = -32601 value: (ImperiumJson escrever: r).
cli envia: '{isto não é json'.
r := cli espera: nil ms: 5000.
confere value: 'JSON inválido = -32700 com id null' value: (r notNil and: [((r at: 'error') at: 'code') = -32700]) value: (r ifNil: ['sem resposta'] ifNotNil: [:x | ImperiumJson escrever: x]).
r := cli chama: 'naoExiste' args: Dictionary new.
confere value: 'ferramenta inexistente = -32602' value: (r first includesSubString: '-32602') value: r first.
cli avisa: 'notifications/initialized'.
r := cli pede: 'ping' params: nil.
confere value: 'notificação sem resposta; ping depois' value: (r notNil and: [(r at: 'result') isEmpty]) value: (ImperiumJson escrever: r).

"chamadas simultâneas: a curta não espera a longa"
id1 := cli proximoId.
cli envia: (OrderedDictionary new at: 'jsonrpc' put: '2.0'; at: 'id' put: id1; at: 'method' put: 'tools/call';
	at: 'params' put: (OrderedDictionary new at: 'name' put: 'imperium'; at: 'arguments' put: (OrderedDictionary new at: 'codigo' put: '(Delay forSeconds: 2) wait. #longa'; yourself); yourself); yourself).
t0 := Time millisecondClockValue.
r := cli imperium: '#curta'.
dt := Time millisecondClockValue - t0.
res := cli espera: id1 ms: 10000.
confere value: 'chamadas simultâneas' value: (r first = '#curta' and: [dt < 1500 and: [(cli textoDe: res) = '#longa']])
	value: 'curta em ', dt printString, ' ms com a longa (2 s) em curso; longa: ', (cli textoDe: res).

"notifications/cancelled: termina a avaliação e não responde"
id2 := cli proximoId.
cli envia: (OrderedDictionary new at: 'jsonrpc' put: '2.0'; at: 'id' put: id2; at: 'method' put: 'tools/call';
	at: 'params' put: (OrderedDictionary new at: 'name' put: 'imperium'; at: 'arguments' put: (OrderedDictionary new at: 'codigo' put: '[true] whileTrue: [3 + 4]'; yourself); yourself); yourself).
(Delay forMilliseconds: 300) wait.
cli envia: (OrderedDictionary new at: 'jsonrpc' put: '2.0'; at: 'method' put: 'notifications/cancelled';
	at: 'params' put: (OrderedDictionary new at: 'requestId' put: id2; at: 'reason' put: 'teste'; yourself); yourself).
t0 := Time millisecondClockValue.
r := cli imperium: '5 + 5'.
dt := Time millisecondClockValue - t0.
cancelado := cli espera: id2 ms: 1500.
confere value: 'notifications/cancelled' value: (r first = '10' and: [dt < 1000 and: [cancelado isNil]])
	value: 'depois de cancelar, 5 + 5 = ', r first, ' em ', dt printString, ' ms; resposta do cancelado: ', cancelado printString.

"saída padrão só com JSON (nada de eco do Cuis) e o fim pela entrada fechada"
mem := W memoriaMbDe: cli filho hProc.
confere value: 'local: saída só com linhas JSON' value: cli naoJson = 0 value: cli linhas size printString, ' linhas; fora do JSON: ', cli naoJson printString.
linhasTodas := cli linhas copy.
cli filho fechaEntrada.
t0 := Time millisecondClockValue.
r := cli filho espera: 5000.
confere value: 'local: entrada fechada, o processo sai sozinho' value: (r and: [cli filho codigoDeSaida = 0]) value: 'saiu em ', (Time millisecondClockValue - t0) printString, ' ms, código ', (r ifTrue: [cli filho codigoDeSaida printString] ifFalse: ['vivo']).
cli encerra.
anota value: 'MEDIDAS local: a frio ', frio printString, ' ms; seguintes média ', ((quentes inject: 0 into: [:a :b | a + b]) // 5) printString,
	' ms; memória do processo (working set, privada) ', mem printString, ' MB; tools/list ', tamTools printString, ' + instructions ', tamInstr printString.

"3. modo remoto (padrão), como fica registrado: imagem do MCP sem escrita no .changes (monta_mcp.ps1), repassando ao servidor
    HTTP de teste (porta 47380, imagem <imagem>_srv), que ela sobe se está fechado. Várias conversas = várias VMs da mesma imagem."
r := ps value: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\mcp\monta_mcp.ps1') value: {'-Origem'. nomeImg. '-Destino'. nomeImg, '_fw'}.
confere value: 'monta_mcp.ps1 (imagem do MCP)' value: (r codigo = 0 and: [r saida includesSubString: 'pronto']) value: (r saida lines detect: [:l | l includesSubString: 'pronto'] ifNone: [r saida]).
fw := [:extra | C linha: '"', vm, '" -headless "', imgs, nomeImg, '_fw.image" -s "', mcpSt, '" porta=47380 imagem=', nomeImg, '_srv token=', tokArq, ' tempo=8 ocioso=20', extra].
ps value: fecha value: {'-Imagem'. nomeImg, '_srv'. '-Token'. tokArq}.
t0 := Time millisecondClockValue.
cli := fw value: ''.
jan := T vigiaJanelas: cli filho pid por: 6000.
ini := cli inicia.
confere value: 'remoto: initialize' value: (ini notNil and: [(((ini at: 'result') at: 'serverInfo') at: 'name') = 'imperium'])
	value: 'em ', (Time millisecondClockValue - t0) printString, ' ms desde o lançamento'.
r := cli ajuda: 'estado'.
confere value: 'remoto: estado com o servidor parado (não sobe)' value: (r first beginsWith: 'fora do ar') value: r first.
r := cli imperium: '3 + 4'.
confere value: 'remoto: servidor parado, sobe sozinho (a frio)' value: r first = '7' value: r first, ' em ', r second printString, ' ms'.
frio := r second.
quentes := (1 to: 5) collect: [:i | (cli imperium: '3 + 4') second].
confere value: 'remoto: chamadas seguintes (5)' value: (cli imperium: '3 + 4') first = '7'
	value: 'média ', ((quentes inject: 0 into: [:a :b | a + b]) // 5) printString, ' ms, máx ', (quentes inject: 0 into: [:a :b | a max: b]) printString, ' ms'.
[(jan at: 2) < 50] whileTrue: [(Delay forMilliseconds: 100) wait].
confere value: 'remoto: nenhuma janela visível do MCP' value: ((jan at: 1) = 0 and: [(jan at: 2) > 50])
	value: (jan at: 2) printString, ' olhadas, visível em ', (jan at: 1) printString.
r := cli imperium: '''ação é ótima'' , '' — ok'''.
confere value: 'remoto: acento ida e volta' value: r first = '''ação é ótima — ok''' value: r first.
r := cli imperium: '1 / 0'.
confere value: 'remoto: erro em uma linha' value: ((r first beginsWith: 'ERRO: ZeroDivide') and: [(r first includes: Character lf) not]) value: r first.
r := cli imperium: '3 + '.
confere value: 'remoto: erro de sintaxe em uma linha' value: ((r first beginsWith: 'ERRO DE SINTAXE') and: [(r first includes: Character lf) not]) value: r first.
r := cli imperium: '(1 to: 5000) asArray' max: 200.
confere value: 'remoto: corte (max 200)' value: (r first size < 240 and: [r first includesSubString: 'caracteres']) value: r first size printString.
r := cli imperium: '[true] whileTrue: [3 + 4]'.
confere value: 'remoto: laço sem fim (8 s)' value: ((r first beginsWith: 'TEMPO ESGOTADO') and: [r second between: 8000 and: 12999]) value: r first, ' [', r second printString, ' ms]'.
r := cli imperium: '1 + 1'.
confere value: 'remoto: segue no ar depois do laço' value: r first = '2' value: r first.
r := cli chama: 'imperium_ajuda' args: Dictionary new.
confere value: 'remoto: imperium_ajuda() cabe no corte' value: ((r first includesSubString: 'ImperiumServidor') and: [(r first includesSubString: 'ImperiumMcp') and: [r first size < 3000]])
	value: r first size printString, ' caracteres: ', r first.
r := cli ajuda: 'ImperiumServidor class>>porta'.
confere value: 'remoto: imperium_ajuda(fonte, vinda do servidor)' value: (r first includesSubString: '^Porta') value: r first.
r := cli ajuda: 'api revit'.
confere value: 'remoto: imperium_ajuda(''api revit'') cabe no corte e diz a página seguinte' value: ((r first includesSubString: 'nivel: nome cota: metros') and: [(r first includesSubString: 'seguinte: ''api revit 2''') and: [r first size < 3000]]) value: r first size printString, ' caracteres: ', r first.
r := cli ajuda: 'api revit csharp 2'.
confere value: 'remoto: imperium_ajuda(''api revit csharp 2'')' value: ((r first includesSubString: 'página 2 de ') and: [r first size < 3000]) value: r first size printString, ' caracteres: ', r first.
r := cli ajuda: 'estado'.
confere value: 'remoto: estado no ar' value: ((r first beginsWith: 'no ar') and: [r first includesSubString: 'MB']) value: r first.

"chamadas simultâneas e cancelamento no modo remoto"
id1 := cli proximoId.
cli envia: (OrderedDictionary new at: 'jsonrpc' put: '2.0'; at: 'id' put: id1; at: 'method' put: 'tools/call';
	at: 'params' put: (OrderedDictionary new at: 'name' put: 'imperium'; at: 'arguments' put: (OrderedDictionary new at: 'codigo' put: '(Delay forSeconds: 2) wait. #longa'; yourself); yourself); yourself).
t0 := Time millisecondClockValue.
r := cli imperium: '#curta'.
dt := Time millisecondClockValue - t0.
res := cli espera: id1 ms: 10000.
confere value: 'remoto: chamadas simultâneas' value: (r first = '#curta' and: [dt < 1500 and: [(cli textoDe: res) = '#longa']])
	value: 'curta em ', dt printString, ' ms com a longa (2 s) em curso'.
id2 := cli proximoId.
cli envia: (OrderedDictionary new at: 'jsonrpc' put: '2.0'; at: 'id' put: id2; at: 'method' put: 'tools/call';
	at: 'params' put: (OrderedDictionary new at: 'name' put: 'imperium'; at: 'arguments' put: (OrderedDictionary new at: 'codigo' put: '(Delay forSeconds: 3) wait. #tarde'; yourself); yourself); yourself).
(Delay forMilliseconds: 300) wait.
cli envia: (OrderedDictionary new at: 'jsonrpc' put: '2.0'; at: 'method' put: 'notifications/cancelled';
	at: 'params' put: (OrderedDictionary new at: 'requestId' put: id2; yourself); yourself).
cancelado := cli espera: id2 ms: 5000.
confere value: 'remoto: pedido cancelado não recebe resposta' value: cancelado isNil value: cancelado printString.

"duas conversas ao mesmo tempo = duas VMs da mesma imagem do MCP, cada uma compilando no servidor"
t0 := Time millisecondClockValue.
cli2 := fw value: ''.
jan2 := T vigiaJanelas: cli2 filho pid por: 3000.
ini := cli2 inicia.
confere value: 'remoto: segunda VM da mesma imagem sobe' value: ini notNil value: 'initialize em ', (Time millisecondClockValue - t0) printString, ' ms'.
r := ImperiumProcesso powershell: '(Get-Process -Id ', cli filho pid printString, ',', cli2 filho pid printString, ' | ForEach-Object { $_.MainWindowHandle.ToInt64() }) -join '',''' .
confere value: 'remoto: duas VMs da mesma imagem no ar, MainWindowHandle = 0 nas duas' value: (cli filho vivo and: [cli2 filho vivo and: [r saida withBlanksTrimmed = '0,0']]) value: 'MainWindowHandle: ', r saida withBlanksTrimmed.
[(jan2 at: 2) < 20] whileTrue: [(Delay forMilliseconds: 100) wait].
confere value: 'remoto: segunda VM sem janela visível' value: ((jan2 at: 1) = 0 and: [(jan2 at: 2) >= 20]) value: (jan2 at: 2) printString, ' olhadas, visível em ', (jan2 at: 1) printString.
r := cli2 imperium: 'Object subclass: #ImperiumMcpTesteDois instanceVariableNames: '''' classVariableNames: '''' poolDictionaries: '''' category: ''Imperium-Mcp-Teste''. (Smalltalk at: #ImperiumMcpTesteDois) class compile: ''quem ^2'' classified: ''t''. (Smalltalk at: #ImperiumMcpTesteDois) quem'.
t := cli imperium: 'Object subclass: #ImperiumMcpTesteUm instanceVariableNames: '''' classVariableNames: '''' poolDictionaries: '''' category: ''Imperium-Mcp-Teste''. (Smalltalk at: #ImperiumMcpTesteUm) class compile: ''quem ^1'' classified: ''t''. (Smalltalk at: #ImperiumMcpTesteUm) quem'.
confere value: 'remoto: duas conversas compilando no mesmo servidor' value: (r first = '2' and: [t first = '1']) value: 'segunda: ', r first, '; primeira: ', t first.
r := cli imperium: '((Smalltalk at: #ImperiumMcpTesteDois) class sourceCodeAt: #quem) asString'.
confere value: 'remoto: estado compartilhado entre conversas (fonte volta)' value: (r first includesSubString: 'quem ^2') value: r first.
mem := W memoriaMbDe: cli filho hProc.
confere value: 'remoto: saída só com linhas JSON' value: (cli naoJson = 0 and: [cli2 naoJson = 0]) value: (cli linhas size + cli2 linhas size) printString, ' linhas'.
linhasTodas := linhasTodas, cli linhas, cli2 linhas.
extras := cli filho erros, cli2 filho erros.
cli2 filho fechaEntrada.
cli filho fechaEntrada.
t0 := Time millisecondClockValue.
r := (cli filho espera: 5000) and: [cli2 filho espera: 5000].
confere value: 'remoto: entrada fechada, as duas VMs saem' value: (r and: [cli filho codigoDeSaida = 0 and: [cli2 filho codigoDeSaida = 0]]) value: 'em ', (Time millisecondClockValue - t0) printString, ' ms'.
cli encerra. cli2 encerra.
anota value: 'MEDIDAS remoto: lançar a VM do MCP → initialize ', (ini ifNil: ['?'] ifNotNil: ['ok']), '; a frio (subir o servidor) ', frio printString, ' ms; seguintes média ', ((quentes inject: 0 into: [:a :b | a + b]) // 5) printString, ' ms; memória da VM do MCP (working set, privada) ', mem printString, ' MB'.

"falha de subida guardada: raiz inexistente = o abre_imperium.ps1 não existe; com esperaFalha=4 a falha vale 4 s"
cli := C linha: '"', vm, '" -headless "', imgs, nomeImg, '_fw.image" -s "', mcpSt, '" porta=47389 imagem=', nomeImg, '_nada raiz=C:\nao_existe_imperium token=', tokArq, ' esperaFalha=4'.
cli inicia.
r := cli imperium: '1'.
t := cli imperium: '2'.
confere value: 'remoto: falha de subida em uma linha' value: ((r first beginsWith: 'ERRO ao subir') and: [(r first includes: Character lf) not]) value: r first, ' [', r second printString, ' ms]'.
confere value: 'remoto: falha guardada, não tenta subir na hora' value: ((t first includesSubString: 'falha guardada') and: [t second < 300]) value: t first, ' [', t second printString, ' ms]'.
(Delay forSeconds: 5) wait.
r := cli imperium: '3'.
confere value: 'remoto: passado o prazo, tenta subir de novo' value: ((r first beginsWith: 'ERRO ao subir') and: [(r first includesSubString: 'guardada') not]) value: r first, ' [', r second printString, ' ms]'.
linhasTodas := linhasTodas, cli linhas.
cli encerra.

"4. rota HTTP POST /mcp (transporte B), com as linhas propostas ao servidor carregadas só no servidor de teste"
tok := tokArq asFileEntry fileContents withBlanksTrimmed.
http := [:metodo :corpo :comToken :origem | | h |
	h := ImperiumHttp new.
	h limite: 30.
	comToken ifTrue: [h cabecalho: 'X-Token' valor: tok].
	origem ifNotNil: [h cabecalho: 'Origin' valor: origem].
	metodo = 'GET'
		ifTrue: [h get: 'http://127.0.0.1:47380/mcp']
		ifFalse: [h post: 'http://127.0.0.1:47380/mcp' corpo: corpo tipo: 'application/json']].
resp := ImperiumHttp new limite: 30; cabecalho: 'X-Token' valor: tok; cabecalho: 'X-Formato' valor: 'chunks';
	post: 'http://127.0.0.1:47380/eval' texto: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\mcp\ImperiumMcp-RotaHttp-teste.st') asFileEntry fileContents.
confere value: 'http: rota /mcp carregada no servidor de teste' value: resp codigo = 200 value: resp codigo printString, ' ', resp texto.
resp := http value: 'POST' value: '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-06-18","capabilities":{},"clientInfo":{"name":"t","version":"1"}}}' value: true value: nil.
confere value: 'http: initialize' value: (resp codigo = 200 and: [((resp cabecalho: 'content-type') ifNil: ['']) beginsWith: 'application/json'] and: [resp texto includesSubString: '"protocolVersion":"2025-06-18"'])
	value: resp codigo printString, ' ', (resp cabecalho: 'content-type') printString.
resp := http value: 'POST' value: '{"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"imperium","arguments":{"codigo":"3 + 4"}}}' value: true value: nil.
confere value: 'http: tools/call 3 + 4' value: (resp codigo = 200 and: [resp texto includesSubString: '"text":"7"']) value: resp codigo printString, ' ', resp texto.
resp := http value: 'POST' value: '{"jsonrpc":"2.0","id":5,"method":"ping"}' value: true value: 'http://127.0.0.1:47380'.
confere value: 'http: com Origin, mesmo local, = 403 (o servidor recusa antes do corpo)' value: resp codigo = 403 value: resp codigo printString, ' ', resp texto.
resp := http value: 'POST' value: '{"jsonrpc":"2.0","method":"notifications/initialized"}' value: true value: nil.
confere value: 'http: notificação = 202 sem corpo' value: (resp codigo = 202 and: [resp tamanho = 0]) value: resp codigo printString.
resp := http value: 'POST' value: '{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"imperium","arguments":{"codigo":"3 + 4"}}}' value: false value: nil.
confere value: 'http: sem token = 403, nada roda' value: resp codigo = 403 value: resp codigo printString, ' ', resp texto.
resp := http value: 'POST' value: '{"jsonrpc":"2.0","id":4,"method":"tools/call","params":{"name":"imperium","arguments":{"codigo":"3 + 4"}}}' value: true value: 'http://pagina.qualquer.example'.
confere value: 'http: origem de navegador estranha = 403' value: resp codigo = 403 value: resp codigo printString, ' ', resp texto.
resp := http value: 'GET' value: nil value: true value: nil.
confere value: 'http: GET /mcp = 405 (sem SSE)' value: resp codigo = 405 value: resp codigo printString.
ps value: fecha value: {'-Imagem'. nomeImg, '_srv'. '-Token'. tokArq}.

"5. o token não aparece em nenhuma linha do MCP nem no erro padrão"
confere value: 'token não aparece em resposta nem no stderr' value: (tok size >= 32 and: [(linhasTodas anySatisfy: [:l | l includesSubString: tok]) not and: [(extras includesSubString: tok) not]])
	value: 'conferido sem escrever o token (', linhasTodas size printString, ' linhas)'.
tok := nil.
anota value: 'OK ', ok printString, ' / FALHA ', falha printString.
