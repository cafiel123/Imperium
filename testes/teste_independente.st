"Testes independentes e adversários do Imperium (agente T), 25/12/2026. Tentam QUEBRAR o que os outros agentes dizem estar estável:
 servidor, ponte de processos, ponte do banco (só leitura), objetos do sistema e a injeção de texto na linguagem.
 Não corrige nada: um teste que revela defeito fica no arquivo, marcado 'FALHA esperada', até a correção.
 Rodar tudo pelo roda_T.ps1 (abre o servidor de teste, roda as fases e grava o placar). Argumentos (fase a fase):
   <fase 1|2|3> <pid do servidor de teste> <porta> <arquivo do token> <arquivo de resultado> [<imagem dos testes isolados>]
 (a porta seguinte, porta+1, serve aos testes de HTTP para porta fechada e tempo esgotado)
 Este arquivo monta os auxiliares (cliente HTTP cru em Smalltalk, teste com limite de tempo) num dicionário global #ImperiumTV
 e avalia as seções de secoes\ na ordem:
 Fase 1: s1a e s1b (servidor), s2 (processos), s3 (banco), s4 (sistema), s5 (linguagem), s6 (saída por ociosidade; servidor -Ocioso 1).
 Fase 2: f2 (servidor novo: ensure: e os testes que podem travar a VM, numa imagem à parte).
 Fase 3: f3 (servidor novo: avaliação que deixa um processo em laço).
 Uma linha por teste no arquivo de resultado: 'ok nome: detalhe', 'FALHA nome: motivo' ou 'FALHA esperada nome: motivo'.
 O token é lido do arquivo e nunca aparece no resultado."
| args fase srvPid porta arqTok arqRes base lf crlf tab anota corta guarda teste confere igual tok req pedir ev toque st corpo
  ps achar abertaFecha marca V pasta secoes |
args := Smalltalk startUpScriptArguments.
fase := (args at: 1) asNumber.
srvPid := (args at: 2) asNumber.
porta := (args at: 3) asNumber.
arqTok := args at: 4.
arqRes := (args at: 5) asFileEntry.
base := (ImperiumWin32 variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_T'.
pasta := ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\testes\secoes').
lf := String with: Character lf. crlf := String with: Character cr with: Character lf. tab := String with: Character tab.
Processor activeProcess priority: 40.
fase = 1 ifTrue: [arqRes forceWriteStreamDo: [:s | s nextPutAll: 'teste independente do agente T, ' , DateAndTime now printString; newLine]].
anota := [:x | arqRes appendStreamDo: [:s | s nextPutAll: x asString; newLine]].
anota value: '--- fase ' , fase printString , ' (servidor de teste: pid ' , srvPid printString , ', porta ' , porta printString , ') ' , Time now printString.
corta := [:x | | u |
	u := ((x asString copyReplaceAll: crlf with: ' | ') copyReplaceAll: lf with: ' | ') copyReplaceAll: (String with: Character cr) with: ' | '.
	u size > 500 ifTrue: [(u copyFrom: 1 to: 500) , '...'] ifFalse: [u]].
"Roda o bloco num processo de prioridade 30, com limite de tempo: um bloco que trava vira FALHA em vez de travar o teste."
guarda := [:seg :bloco | | sm rr pp |
	sm := Semaphore new.
	pp := [rr := [bloco value] on: Error , Warning do: [:e | e return: 'FALHOU: erro Smalltalk ' , e class name , ': ' , ([e messageText] on: Error do: [:x | '?']) asString].
		sm signal] newProcess.
	pp priority: 30; name: 'T guarda'.
	pp resume.
	(sm waitTimeoutMSecs: seg * 1000) ifTrue: [
		[pp terminate] on: Error do: [:e | nil].
		rr := 'FALHOU: travou (passou de ' , seg printString , ' s)'].
	rr].
teste := [:nome :esperada :seg :bloco | | rr falhou |
	rr := guarda value: seg value: bloco.
	falhou := rr isString and: [rr beginsWith: 'FALHOU'].
	falhou
		ifTrue: [
			anota value: 'FALHA ' , (esperada ifTrue: ['esperada '] ifFalse: ['']) , nome , ': ' , (corta value: (rr copyFrom: 9 to: rr size))]
		ifFalse: [
			anota value: 'ok ' , nome , ': ' , (corta value: rr) , (esperada ifTrue: [' (o defeito previsto não apareceu)'] ifFalse: [''])]].
confere := [:cond :det | cond ifTrue: [det] ifFalse: ['FALHOU: ' , det]].
igual := [:a :b | a asString asUtf8Bytes = b asString asUtf8Bytes].
ps := [:cmd | (ImperiumProcesso powershell: cmd) saida withBlanksTrimmed].
achar := [:texto :pedaco | (texto asString indexOfSubCollection: pedaco asString startingAt: 1) > 0].

"---------- cliente HTTP cru, em Smalltalk (sockets do Network-Kernel) ----------"
tok := arqTok asFileEntry exists ifTrue: [arqTok asFileEntry fileContents withBlanksTrimmed] ifFalse: [''].
req := [:metodo :caminho :cabs :conteudo | | c ws |
	c := conteudo isNil ifTrue: [ByteArray new] ifFalse: [(conteudo isKindOf: ByteArray) ifTrue: [conteudo] ifFalse: [conteudo asString asUtf8Bytes]].
	ws := WriteStream on: (ByteArray new: c size + 400).
	ws nextPutAll: (metodo , ' ' , caminho , ' HTTP/1.1' , crlf , 'Host: 127.0.0.1' , crlf) asUtf8Bytes.
	cabs do: [:h | ws nextPutAll: (h , crlf) asUtf8Bytes].
	conteudo notNil ifTrue: [ws nextPutAll: ('Content-Length: ' , c size printString , crlf) asUtf8Bytes].
	ws nextPutAll: crlf asUtf8Bytes; nextPutAll: c.
	ws contents].
"Manda os bytes e lê a resposta até o servidor fechar ou o tempo acabar. Devolve um Dictionary: #status #corpo #bytes #cab #erro #ms."
pedir := [:bytes :seg | | s buf acc n fim rr b k cab cb t0 |
	rr := Dictionary new.
	t0 := Time millisecondClockValue.
	s := Socket newTCP.
	[[s connectTo: #[127 0 0 1] port: porta waitForConnectionFor: 5.
	  bytes isEmpty ifFalse: [s sendData: bytes].
	  buf := ByteArray new: 65536.
	  acc := WriteStream on: (ByteArray new: 4096).
	  fim := Time millisecondClockValue + (seg * 1000).
	  [(s isConnected or: [s dataAvailable]) and: [Time millisecondClockValue < fim]] whileTrue: [
		n := s receiveDataTimeout: 1 into: buf.
		n > 0 ifTrue: [acc nextPutAll: (buf copyFrom: 1 to: n)]].
	  rr at: #bruto put: acc contents]
		on: Error do: [:e | rr at: #erro put: e class name asString. rr at: #bruto put: ByteArray new]]
		ensure: [[s destroy] on: Error do: [:e | nil]].
	rr at: #ms put: Time millisecondClockValue - t0.
	b := rr at: #bruto.
	k := b indexOfSubCollection: #[13 10 13 10] startingAt: 1.
	k > 0 ifTrue: [
		cab := (b copyFrom: 1 to: k - 1) asString.
		cb := b copyFrom: k + 4 to: b size.
		rr at: #cab put: cab; at: #bytes put: cb;
			at: #status put: ([((cab lines first findTokens: ' ') at: 2) asNumber] on: Error do: [:e | e return: nil]);
			at: #corpo put: ((ImperiumWin32 utf8Valido: cb) ifTrue: [CharacterSequence fromUtf8Bytes: cb] ifFalse: [cb asString])].
	rr].
st := [:rr | rr at: #status ifAbsent: [nil]].
corpo := [:rr | rr at: #corpo ifAbsent: ['']].
ev := [:codigo :extras :seg | pedir value: (req value: 'POST' value: '/eval' value: ({'X-Token: ' , tok} , extras) value: codigo) value: seg].
toque := [ev value: '1' value: #() value: 10].
abertaFecha := [:rr | 'status ' , (st value: rr) printString , ' em ' , (rr at: #ms) printString , ' ms: ' , (corta value: (corpo value: rr)) ,
	((rr includesKey: #erro) ifTrue: [' (' , (rr at: #erro) , ')'] ifFalse: [''])].
marca := 'Smalltalk at: #ImperiumT_Rodou put: true. 1'.


V := Dictionary new.
Smalltalk at: #ImperiumTV put: V.
V at: #anota put: anota; at: #corta put: corta; at: #guarda put: guarda; at: #teste put: teste; at: #confere put: confere;
	at: #igual put: igual; at: #ps put: ps; at: #achar put: achar; at: #req put: req; at: #pedir put: pedir; at: #st put: st;
	at: #corpo put: corpo; at: #ev put: ev; at: #toque put: toque; at: #abertaFecha put: abertaFecha; at: #marca put: marca;
	at: #tok put: tok; at: #porta put: porta; at: #srvPid put: srvPid; at: #base put: base; at: #lf put: lf; at: #crlf put: crlf; at: #tab put: tab;
	at: #porta2 put: porta + 1; at: #imagemIso put: (args at: 6 ifAbsent: ['agente_T_iso']).
secoes := fase = 1
	ifTrue: [#('s1a_servidor.st' 's1b_servidor.st' 's2_processo.st' 's3_banco.st' 's4_sistema.st' 's5_linguagem.st' 's6_ocioso.st')]
	ifFalse: [fase = 2 ifTrue: [#('f2.st')] ifFalse: [fase = 3 ifTrue: [#('f3.st')] ifFalse: [#()]]].
secoes do: [:nome | | e |
	e := (pasta , '\' , nome) asFileEntry.
	anota value: '- seção ' , nome , ' ' , Time now printString.
	[[Compiler evaluate: e fileContents]
		on: UndeclaredVariableWarning do: [:w | anota value: 'FALHA seção ' , nome , ': variável não declarada ' , (w instVarNamed: 'name') printString. w resume: true]]
		on: Error , SyntaxErrorNotification do: [:x |
			anota value: 'FALHA seção ' , nome , ': a seção parou com ' , x class name , ': ' , (corta value: ([x messageText] on: Error do: [:y | '?']))]].
Smalltalk removeKey: #ImperiumTV ifAbsent: [nil].
anota value: '--- fim da fase ' , fase printString , ' ' , Time now printString.
nil
