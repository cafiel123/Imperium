'Imperium-Ambiente-Win: chamadas do Windows da família Ambiente (memória, lista de processos, linha de comando, janela em detalhe). Requer FFI, Imperium-PonteProcesso, Imperium-Sistema, Imperium-Programas e nucleo\caixa. 27/12/2026.'!

Object subclass: #ImperiumAmbienteWin
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Ambiente'!

Object subclass: #ImperiumProcessoVivo
	instanceVariableNames: 'pid pai nome criado conjunto privado linha linhaLida cpu'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Ambiente'!

!ImperiumAmbienteWin commentStamp: 'W20 27/Dec/2026' prior: 0!
Só lado da classe: chamadas ao Windows usadas por ImperiumRam, ImperiumProcessoVivo e ImperiumJanelaAberta. Quem usa a família não precisa desta classe.!

!ImperiumProcessoVivo commentStamp: 'W20 27/Dec/2026' prior: 0!
Um processo no ar, na fotografia tirada por ImperiumProcessoVivo agora (todos, numa chamada só do Windows).
	pid pai nome criadoEm mb privadoMb cpuSegundos linhaDeComando (nil quando o Windows não deixa ler)
	ImperiumProcessoVivo comNome: 'chrome.exe'.   ImperiumProcessoVivo comPid: 1234.
Encerrar é por encerraArvoreValendo, que confere pid e hora de criação antes. suspendeValendo pausa sem perder o trabalho; retoma solta.!

!ImperiumAmbienteWin class methodsFor: 'win32'!
memoria: b
	<apicall: int32 'GlobalMemoryStatusEx' (byte*) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumAmbienteWin class methodsFor: 'win32'!
informaSistema: classe em: endereco tamanho: n usado: u
	<apicall: uint32 'NtQuerySystemInformation' (int32 int64 uint32 byte*) module: 'ntdll.dll'>
	^self externalCallFailed! !

!ImperiumAmbienteWin class methodsFor: 'win32'!
informaProcesso: h classe: c em: endereco tamanho: n usado: u
	<apicall: uint32 'NtQueryInformationProcess' (int64 int32 int64 uint32 byte*) module: 'ntdll.dll'>
	^self externalCallFailed! !

!ImperiumAmbienteWin class methodsFor: 'win32'!
minimizada: h
	<apicall: int32 'IsIconic' (int64) module: 'user32.dll'>
	^self externalCallFailed! !

!ImperiumAmbienteWin class methodsFor: 'win32'!
threadDaJanela: h pid: b
	<apicall: uint32 'GetWindowThreadProcessId' (int64 byte*) module: 'user32.dll'>
	^self externalCallFailed! !

!ImperiumAmbienteWin class methodsFor: 'win32'!
tempos: h criado: c saiu: s nucleo: k usuario: u
	<apicall: int32 'GetProcessTimes' (int64 byte* byte* byte* byte*) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumAmbienteWin class methodsFor: 'win32'!
temposDoSistema: ocioso nucleo: k usuario: u
	"kernel inclui o tempo ocioso; somados todos os núcleos"
	<apicall: int32 'GetSystemTimes' (byte* byte* byte*) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumAmbienteWin class methodsFor: 'win32'!
suspende: h
	<apicall: int32 'NtSuspendProcess' (int64) module: 'ntdll.dll'>
	^self externalCallFailed! !

!ImperiumAmbienteWin class methodsFor: 'win32'!
retoma: h
	<apicall: int32 'NtResumeProcess' (int64) module: 'ntdll.dll'>
	^self externalCallFailed! !

!ImperiumAmbienteWin class methodsFor: 'apoio'!
cpuAgora
	"{tempo ocioso. tempo total} desde que o Windows ligou, em 100 ns, somados todos os núcleos"
	| i k u |
	i := ByteArray new: 8. k := ByteArray new: 8. u := ByteArray new: 8.
	(self temposDoSistema: i nucleo: k usuario: u) = 0 ifTrue: [^ImperiumErro signal: 'ImperiumAmbienteWin: o Windows não informou o uso da CPU'].
	^{i int64At: 1. (k int64At: 1) + (u int64At: 1)}! !

!ImperiumAmbienteWin class methodsFor: 'apoio'!
com: n bytes: umBloco
	"umBloco recebe o endereço de n bytes de memória fora da imagem (não muda de lugar); liberada no fim"
	| a |
	a := ExternalAddress allocate: n.
	^[umBloco value: a asInteger] ensure: [a free]! !

!ImperiumAmbienteWin class methodsFor: 'apoio'!
bytesEm: endereco tamanho: n
	| b |
	b := ByteArray new: n.
	n > 0 ifTrue: [ImperiumWin32 copia: b de: endereco bytes: n].
	^b! !

!ImperiumAmbienteWin class methodsFor: 'apoio'!
dataDe: filetime
	"DateAndTime local de um FILETIME (100 ns desde 1601, UTC)"
	^(DateAndTime unixEpoch + (Duration nanoSeconds: (filetime - 116444736000000000) * 100)) utcOffset: DateAndTime localOffset! !

!ImperiumAmbienteWin class methodsFor: 'apoio'!
agoraEmTexto
	"dd/mm/aaaa hh:mm:ss"
	| d |
	d := DateAndTime now.
	^(ImperiumTexto data: d) , ':' , (d printString copyFrom: 18 to: 19)! !

!ImperiumAmbienteWin class methodsFor: 'apoio'!
linhaDoPid: umPid
	"Linha de comando do processo; nil se o Windows não deixar (processo do sistema, de outro usuário, já encerrado)"
	| h r u |
	h := ImperiumWin32 abreProcesso: 16r1000 herda: 0 pid: umPid.
	h = 0 ifTrue: [^nil].
	u := ByteArray new: 4.
	^[self com: 66000 bytes: [:e | | cab |
		r := self informaProcesso: h classe: 60 em: e tamanho: 66000 usado: u.
		r = 0 ifTrue: [
			cab := self bytesEm: e tamanho: 16.
			ImperiumCaixaWin texto: (self bytesEm: (cab int64At: 9) tamanho: (cab uint16At: 1)) desde: 1 caracteres: (cab uint16At: 1) // 2]
			ifFalse: [nil]]]
		ensure: [ImperiumWin32 fecha: h]! !

!ImperiumProcessoVivo class methodsFor: 'consultar'!
agora
	"ImperiumLista com todos os processos, na ordem do Windows"
	| n u r lista |
	n := 1048576.
	u := ByteArray new: 4.
	lista := nil.
	[lista isNil] whileTrue: [
		ImperiumAmbienteWin com: n bytes: [:e |
			r := ImperiumAmbienteWin informaSistema: 5 em: e tamanho: n usado: u.
			r = 0 ifTrue: [lista := self le: (ImperiumAmbienteWin bytesEm: e tamanho: (u uint32At: 1)) base: e]].
		lista ifNil: [
			(r = 16rC0000004 and: [n < 64000000]) ifFalse: [^ImperiumErro signal: 'ImperiumProcessoVivo: o Windows não listou os processos (' , (r printStringBase: 16) , ')'].
			n := n * 2]].
	^lista! !

!ImperiumProcessoVivo class methodsFor: 'consultar'!
comNome: umNome
	"'chrome.exe' ou 'chrome', sem diferença de caixa"
	| alvo |
	alvo := umNome asLowercase.
	(alvo endsWith: '.exe') ifFalse: [alvo := alvo , '.exe'].
	^self agora select: [:p | p nome asLowercase = alvo]! !

!ImperiumProcessoVivo class methodsFor: 'consultar'!
comPid: umPid
	"nil se não estiver no ar"
	^self agora detect: [:p | p pid = umPid] ifNone: [nil]! !

!ImperiumProcessoVivo class methodsFor: 'consultar'!
nome: n pid: p criado: c privadoMb: mb linha: l
	"processo de mentira, para ensaiar regra sem tocar em processo de verdade"
	^self new setNome: n pid: p criado: c privado: mb * 1048576 linha: l! !

!ImperiumProcessoVivo class methodsFor: 'consultar'!
nome: n pid: p criado: c privadoMb: mb linha: l cpu: segundos
	"idem, com o tempo de CPU já gasto"
	^(self nome: n pid: p criado: c privadoMb: mb linha: l) setCpu: segundos! !

!ImperiumProcessoVivo class methodsFor: 'private'!
le: b base: base
	"SYSTEM_PROCESS_INFORMATION de 64 bits: um registro atrás do outro"
	| lista i salto |
	lista := ImperiumLista new.
	i := 0.
	[salto := b uint32At: i + 1.
	 lista add: (self new setDe: b desde: i base: base).
	 salto > 0] whileTrue: [i := i + salto].
	^lista! !

!ImperiumProcessoVivo methodsFor: 'private'!
setDe: b desde: i base: base
	| tam |
	criado := b int64At: i + 33.
	tam := b uint16At: i + 57.
	nome := tam = 0 ifTrue: ['Idle'] ifFalse: [ImperiumCaixaWin texto: b desde: (b int64At: i + 65) - base + 1 caracteres: tam // 2].
	pid := b int64At: i + 81.
	pai := b int64At: i + 89.
	conjunto := b int64At: i + 145.
	privado := b int64At: i + 201.
	cpu := (b int64At: i + 41) + (b int64At: i + 49).
	linhaLida := false! !

!ImperiumProcessoVivo methodsFor: 'private'!
setNome: n pid: p criado: c privado: b linha: l
	nome := n. pid := p. pai := 0. criado := c. privado := b. conjunto := b. linha := l. linhaLida := true. cpu := 0! !

!ImperiumProcessoVivo methodsFor: 'private'!
setCpu: segundos
	cpu := segundos * 10000000! !

!ImperiumProcessoVivo methodsFor: 'acesso'!
pid
	^pid! !

!ImperiumProcessoVivo methodsFor: 'acesso'!
pai
	^pai! !

!ImperiumProcessoVivo methodsFor: 'acesso'!
nome
	^nome! !

!ImperiumProcessoVivo methodsFor: 'acesso'!
nomeCurto
	"como o Get-Process escreve: sem .exe"
	nome = 'MemCompression' ifTrue: [^'Memory Compression'].
	^(nome asLowercase endsWith: '.exe') ifTrue: [nome copyFrom: 1 to: nome size - 4] ifFalse: [nome]! !

!ImperiumProcessoVivo methodsFor: 'acesso'!
criado
	"FILETIME (inteiro): identifica o processo junto com o pid"
	^criado! !

!ImperiumProcessoVivo methodsFor: 'acesso'!
criadoEm
	^ImperiumAmbienteWin dataDe: criado! !

!ImperiumProcessoVivo methodsFor: 'acesso'!
bytes
	"memória física em uso (WorkingSet)"
	^conjunto! !

!ImperiumProcessoVivo methodsFor: 'acesso'!
bytesPrivados
	"memória reservada (PrivatePageCount), a medida do corte do vigia"
	^privado! !

!ImperiumProcessoVivo methodsFor: 'acesso'!
mb
	^(conjunto / 1048576) rounded! !

!ImperiumProcessoVivo methodsFor: 'acesso'!
privadoMb
	^(privado / 1048576) rounded! !

!ImperiumProcessoVivo methodsFor: 'acesso'!
cpuSegundos
	"tempo de CPU gasto desde que nasceu, somados os núcleos (TotalProcessorTime)"
	^cpu / 10000000! !

!ImperiumProcessoVivo methodsFor: 'acesso'!
linhaDeComando
	linhaLida ifFalse: [linha := ImperiumAmbienteWin linhaDoPid: pid. linhaLida := true].
	^linha! !

!ImperiumProcessoVivo methodsFor: 'acesso'!
linhaTem: umTexto
	"a linha de comando contém o texto, sem diferença de caixa"
	^self linhaDeComando notNil and: [self linhaDeComando asLowercase includesSubString: umTexto asLowercase]! !

!ImperiumProcessoVivo methodsFor: 'acesso'!
noAr
	"ainda é o mesmo processo (pid e hora de criação), e não outro que herdou o pid"
	| h b ok saiu |
	h := ImperiumWin32 abreProcesso: 16r101000 herda: 0 pid: pid.
	h = 0 ifTrue: [h := ImperiumWin32 abreProcesso: 16r1000 herda: 0 pid: pid].
	h = 0 ifTrue: [^(self class comPid: pid) ifNil: [false] ifNotNil: [:p | p criado = criado]].
	b := ByteArray new: 8.
	saiu := ByteArray new: 8.
	^[ok := ImperiumAmbienteWin tempos: h criado: b saiu: saiu nucleo: (ByteArray new: 8) usuario: (ByteArray new: 8).
	  ok ~= 0 and: [(b int64At: 1) = criado and: [(ImperiumWin32 espera: h ms: 0) ~= 0]]]
		ensure: [ImperiumWin32 fecha: h]! !

!ImperiumProcessoVivo methodsFor: 'encerrar'!
arvore
	"este processo e os descendentes ainda no ar; filho só vale se nasceu depois do pai (pid reaproveitado não engana)"
	| todos fila achados |
	todos := self class agora.
	achados := OrderedCollection with: self.
	fila := OrderedCollection with: self.
	[fila isEmpty] whileFalse: [ | p |
		p := fila removeFirst.
		todos do: [:f |
			(f pai = p pid and: [f criado >= p criado and: [(achados anySatisfy: [:a | a pid = f pid]) not]])
				ifTrue: [achados add: f. fila add: f]]].
	^ImperiumLista de: achados! !

!ImperiumProcessoVivo methodsFor: 'encerrar'!
encerraArvoreValendo
	"Encerra este processo e os filhos (como taskkill /T /F), conferindo antes que ainda são os mesmos. Espera até 5 s; ImperiumErro se continuar no ar.
	 Nunca encerra a própria imagem."
	| lista fim |
	lista := self arvore.
	(lista anySatisfy: [:p | p pid = ImperiumWin32 idDoProcessoAtual]) ifTrue: [^ImperiumErro signal: 'ImperiumProcessoVivo: a árvore do pid ' , pid printString , ' inclui a própria imagem; nada foi encerrado'].
	pid <= 4 ifTrue: [^ImperiumErro signal: 'ImperiumProcessoVivo: processo do sistema; nada foi encerrado'].
	lista do: [:p | p noAr ifTrue: [ | h |
		h := ImperiumWin32 abreProcesso: 1 herda: 0 pid: p pid.
		h = 0 ifFalse: [[ImperiumWin32 terminaProcesso: h codigo: 1] ensure: [ImperiumWin32 fecha: h]]]].
	fim := Time millisecondClockValue + 5000.
	[self noAr and: [Time millisecondClockValue < fim]] whileTrue: [(Delay forMilliseconds: 50) wait].
	self noAr ifTrue: [^ImperiumErro signal: 'continua no ar'].
	^lista size! !

!ImperiumProcessoVivo methodsFor: 'pausar'!
suspendeValendo
	"Pausa o processo sem perder o trabalho dele. Quem pausa tem de retomar. Nunca a própria imagem nem processo do sistema."
	(pid = ImperiumWin32 idDoProcessoAtual or: [pid <= 4]) ifTrue: [^ImperiumErro signal: 'ImperiumProcessoVivo: não se pausa a própria imagem nem processo do sistema'].
	self noAr ifFalse: [^ImperiumErro signal: 'ImperiumProcessoVivo: o pid ' , pid printString , ' já não é este processo; nada foi pausado'].
	^self comAcessoDePausa: [:h | ImperiumAmbienteWin suspende: h]! !

!ImperiumProcessoVivo methodsFor: 'pausar'!
retoma
	"Solta o processo pausado; em processo que não está pausado, não tem efeito"
	^self comAcessoDePausa: [:h | ImperiumAmbienteWin retoma: h]! !

!ImperiumProcessoVivo methodsFor: 'private'!
comAcessoDePausa: umBloco
	| h r |
	h := ImperiumWin32 abreProcesso: 16r800 herda: 0 pid: pid.
	h = 0 ifTrue: [^ImperiumErro signal: 'o Windows não deixou pausar ou retomar o pid ' , pid printString].
	r := [umBloco value: h] ensure: [ImperiumWin32 fecha: h].
	r < 0 ifTrue: [^ImperiumErro signal: 'pausa ou retomada recusada pelo Windows no pid ' , pid printString].
	^true! !

!ImperiumProcessoVivo methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: nome; nextPutAll: ' pid '; print: pid; nextPutAll: ' ('; nextPutAll: (ImperiumBr de: self mb); nextPutAll: ' MB)'! !
