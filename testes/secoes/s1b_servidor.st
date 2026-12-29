"Seção do teste independente do agente T: servidor: HTTP malformado, simultâneas, escuta e início da contagem de ociosidade. Avaliada pelo teste_independente.st (não roda sozinha)."
| V anota corta guarda teste confere igual ps achar req pedir st corpo ev toque abertaFecha marca tok porta srvPid base lf crlf tab r s0 s1 t res procs sockets latencias m0 m1 respostas sem dt ipLan malformados |
V := Smalltalk at: #ImperiumTV.
anota := V at: #anota. corta := V at: #corta. guarda := V at: #guarda. teste := V at: #teste. confere := V at: #confere.
igual := V at: #igual. ps := V at: #ps. achar := V at: #achar. req := V at: #req. pedir := V at: #pedir. st := V at: #st.
corpo := V at: #corpo. ev := V at: #ev. toque := V at: #toque. abertaFecha := V at: #abertaFecha. marca := V at: #marca.
tok := V at: #tok. porta := V at: #porta. srvPid := V at: #srvPid. base := V at: #base. lf := V at: #lf. crlf := V at: #crlf. tab := V at: #tab.
"---------- servidor: HTTP malformado ----------"
toque value.
"conexão aberta sem mandar nada: em segundo plano, mede quando o servidor desiste"
procs := Dictionary new.
[| s tt |
	s := Socket newTCP.
	tt := Time millisecondClockValue.
	[s connectTo: #[127 0 0 1] port: porta waitForConnectionFor: 5.
	 [s isConnected and: [(Time millisecondClockValue - tt) < 60000]] whileTrue: [s receiveDataTimeout: 1 into: (ByteArray new: 100)].
	 procs at: #ocioso put: Time millisecondClockValue - tt]
		on: Error do: [:e | procs at: #ocioso put: e class name].
	[s destroy] on: Error do: [:e | nil]] forkAt: 31.
teste value: 'servidor: POST sem Content-Length (corpo 3+4) não pode virar resposta ''nil'' calada' value: false value: 20 value: [
	r := pedir value: ('POST /eval HTTP/1.1' , crlf , 'X-Token: ' , tok , crlf , crlf , '3+4') asUtf8Bytes value: 6.
	confere value: ((corpo value: r) = '7' or: [#(400 411) includes: (st value: r)]) value: (abertaFecha value: r)].
teste value: 'servidor: Transfer-Encoding chunked (como o curl manda pela entrada) não pode virar ''nil'' calado' value: false value: 20 value: [
	r := pedir value: ('POST /eval HTTP/1.1' , crlf , 'X-Token: ' , tok , crlf , 'Transfer-Encoding: chunked' , crlf , crlf , '3' , crlf , '3+4' , crlf , '0' , crlf , crlf) asUtf8Bytes value: 6.
	confere value: ((corpo value: r) = '7' or: [#(400 411 501) includes: (st value: r)]) value: (abertaFecha value: r)].
teste value: 'servidor: Content-Length menor que o corpo: usa só o declarado' value: false value: 20 value: [
	r := pedir value: ('POST /eval HTTP/1.1' , crlf , 'X-Token: ' , tok , crlf , 'Content-Length: 3' , crlf , crlf , '3+4 + 100') asUtf8Bytes value: 6.
	confere value: (corpo value: r) = '7' value: (abertaFecha value: r)].
teste value: 'servidor: Content-Length maior que o corpo: não executa pedaço, e o servidor atende outros enquanto espera' value: false value: 30 value: [
	r := nil.
	[r := pedir value: ('POST /eval HTTP/1.1' , crlf , 'X-Token: ' , tok , crlf , 'Content-Length: 100' , crlf , crlf , 'Smalltalk at: #ImperiumT_Parcial put: 1') asUtf8Bytes value: 4] forkAt: 31.
	(Delay forMilliseconds: 1500) wait.
	s0 := pedir value: (req value: 'GET' value: '/ping' value: #() value: nil) value: 5.
	(Delay forMilliseconds: 3500) wait.
	s1 := ev value: 'Smalltalk includesKey: #ImperiumT_Parcial' value: #() value: 5.
	confere value: (r notNil and: [(st value: r) isNil and: [(corpo value: s0) = 'ok' and: [(corpo value: s1) = 'false']]])
		value: 'pedido incompleto: ' , (r ifNil: ['sem retorno'] ifNotNil: [:x | abertaFecha value: x]) , ' / ping no meio: ' , (corpo value: s0) , ' / rodou o pedaço? ' , (corpo value: s1)].
malformados := {
	{'linha de requisição truncada e conexão fechada'. 'POS' asByteArray}.
	{'lixo com fim de cabeçalho'. ('GARBAGE' , crlf , crlf) asByteArray}.
	{'só o fim de cabeçalho'. (crlf , crlf) asByteArray}.
	{'bytes binários 0 a 255'. ((0 to: 255) collect: [:k | k]) asByteArray , #[13 10 13 10]}.
	{'cabeçalho sem dois-pontos e caminho enorme'. ('POST /' , (String new: 100000 withAll: $a) , ' HTTP/1.1' , crlf , 'sem dois pontos' , crlf , crlf) asByteArray}.
	{'Content-Length acima de 64 MB'. ('POST /eval HTTP/1.1' , crlf , 'Content-Length: 104857600' , crlf , crlf , 'x') asByteArray}.
	{'Content-Length não numérico e negativo'. ('POST /eval HTTP/1.1' , crlf , 'Content-Length: -5' , crlf , 'Content-Length: abc' , crlf , crlf) asByteArray}}.
malformados do: [:caso |
	teste value: 'servidor: HTTP malformado (' , caso first , ') não derruba' value: false value: 25 value: [
		r := pedir value: caso last value: 4.
		s0 := pedir value: (req value: 'GET' value: '/ping' value: #() value: nil) value: 5.
		confere value: (corpo value: s0) = 'ok' value: 'resposta: ' , (abertaFecha value: r) , ' / ping depois: ' , (corpo value: s0)]].
teste value: 'servidor: cabeçalho sem fim de 8 MB (sem token) não trava o servidor (ping < 1,5 s durante o envio)' value: false value: 90 value: [
	sockets := Socket newTCP.
	sockets connectTo: #[127 0 0 1] port: porta waitForConnectionFor: 5.
	[[sockets sendData: ('POST /eval HTTP/1.1' , crlf , 'X-Lixo: ' , (String new: 8388608 withAll: $A)) asByteArray] on: Error do: [:e | nil]] forkAt: 31.
	(Delay forMilliseconds: 500) wait.
	latencias := (1 to: 4) collect: [:k | | rr |
		rr := pedir value: (req value: 'GET' value: '/ping' value: #() value: nil) value: 20.
		(Delay forMilliseconds: 700) wait.
		(corpo value: rr) = 'ok' ifTrue: [rr at: #ms] ifFalse: [99999]].
	m0 := ps value: '(Get-Process -Id ' , srvPid printString , ').PrivateMemorySize64'.
	[sockets destroy] on: Error do: [:e | nil].
	confere value: (latencias allSatisfy: [:x | x < 1500])
		value: 'latência do ping (ms) durante o envio: ' , latencias printString , '; memória privada do servidor: ' , ((m0 asNumber ifNil: [0]) // 1048576) printString , ' MB'].
teste value: 'servidor: Content-Length de 60 MB sem token em 5 conexões não reserva 300 MB antes de conferir o token' value: false value: 60 value: [
	(Delay forSeconds: 2) wait.
	m0 := (ps value: '(Get-Process -Id ' , srvPid printString , ').PrivateMemorySize64') asNumber.
	sockets := (1 to: 5) collect: [:k | | s |
		s := Socket newTCP.
		s connectTo: #[127 0 0 1] port: porta waitForConnectionFor: 5.
		s sendData: ('POST /eval HTTP/1.1' , crlf , 'Content-Length: 60000000' , crlf , crlf) asByteArray.
		s].
	(Delay forSeconds: 2) wait.
	m1 := (ps value: '(Get-Process -Id ' , srvPid printString , ').PrivateMemorySize64') asNumber.
	sockets do: [:s | [s destroy] on: Error do: [:e | nil]].
	(Delay forSeconds: 1) wait.
	s0 := pedir value: (req value: 'GET' value: '/ping' value: #() value: nil) value: 5.
	confere value: (m1 - m0) < (150 * 1048576)
		value: 'memória privada do servidor: ' , (m0 // 1048576) printString , ' MB antes, ' , (m1 // 1048576) printString , ' MB com as 5 conexões (sem token, sem corpo); ping depois: ' , (corpo value: s0)].
teste value: 'servidor: conexão aberta sem mandar nada é fechada pelo servidor (até 40 s) e não o prende' value: false value: 70 value: [
	s0 := pedir value: (req value: 'GET' value: '/ping' value: #() value: nil) value: 5.
	[(procs includesKey: #ocioso)] whileFalse: [(Delay forMilliseconds: 500) wait].
	confere value: ((procs at: #ocioso) isNumber and: [(procs at: #ocioso) < 40000 and: [(corpo value: s0) = 'ok']])
		value: 'o servidor fechou a conexão parada depois de ' , (procs at: #ocioso) printString , ' ms; ping no meio: ' , (corpo value: s0)].

"---------- servidor: simultâneas e escuta ----------"
toque value.
teste value: 'servidor: 10 requisições simultâneas de 1,5 s cada' value: false value: 60 value: [
	respostas := Array new: 10.
	sem := Semaphore new.
	s0 := Time millisecondClockValue.
	1 to: 10 do: [:k | [respostas at: k put: (ev value: '(Delay forMilliseconds: 1500) wait. ' , k printString value: #() value: 30). sem signal] forkAt: 31].
	10 timesRepeat: [sem waitTimeoutMSecs: 40000].
	dt := Time millisecondClockValue - s0.
	confere value: (((1 to: 10) allSatisfy: [:k | (respostas at: k) notNil and: [(corpo value: (respostas at: k)) = k printString]]) and: [dt < 6000])
		value: 'as 10 em ' , dt printString , ' ms; corpos: ' , ((1 to: 10) collect: [:k | (respostas at: k) ifNil: ['-'] ifNotNil: [:x | corpo value: x]]) printString].
teste value: 'servidor: escuta só em 127.0.0.1 (tabela TCP do Windows)' value: false value: 30 value: [
	t := ps value: '(Get-NetTCPConnection -LocalPort ' , porta printString , ' -State Listen -ErrorAction SilentlyContinue | ForEach-Object { $_.LocalAddress }) -join '',''' .
	confere value: t = '127.0.0.1' value: 'endereços em escuta na porta: ' , t].
teste value: 'servidor: recusa conexão pelo IP da rede local' value: false value: 30 value: [
	ipLan := ps value: '(Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue | Where-Object { $_.IPAddress -notlike ''127.*'' -and $_.IPAddress -notlike ''169.254.*'' } | Select-Object -First 1).IPAddress'.
	ipLan isEmpty
		ifTrue: ['sem IP de rede local para tentar']
		ifFalse: [ | s ok |
			s := Socket newTCP.
			ok := [s connectTo: ((ipLan findTokens: '.') collect: [:x | x asNumber]) asByteArray port: porta waitForConnectionFor: 3. true]
				on: Error do: [:e | e return: false].
			[s destroy] on: Error do: [:e | nil].
			confere value: ok not value: 'conexão por ' , ipLan , ': ' , (ok ifTrue: ['ACEITA'] ifFalse: ['recusada'])]].

"Última requisição autenticada: a partir daqui o servidor (Ocioso 1) tem de sair sozinho, sem salvar."
toque value.
V at: #t0Ocioso put: Time millisecondClockValue.
V removeKey: #mortoEm ifAbsent: [nil].
V at: #vigia put: ([[srvPid > 0 and: [ImperiumWin32 vivo: srvPid]] whileTrue: [(Delay forMilliseconds: 500) wait].
	V at: #mortoEm put: Time millisecondClockValue] forkAt: 35).

