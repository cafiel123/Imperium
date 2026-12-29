'Imperium-PonteProcesso: executa um programa externo a partir do Cuis no Windows, sem janela, e devolve o resultado como objeto (ImperiumSaida). Kernel32 pelo FFI: CreateProcessW + pipes anonimos + Job Object (mata a arvore no tempo esgotado e no fim) + espera em passos curtos cedendo o processador. Requer: Feature require: ''FFI''. 25/12/2026.'!

Object subclass: #ImperiumWin32
	instanceVariableNames: ''
	classVariableNames: 'Extras'
	poolDictionaries: ''
	category: 'Imperium-PonteProcesso'!

Object subclass: #ImperiumProcesso
	instanceVariableNames: 'programa argumentos argumentosCrus diretorio ambiente entrada limite maximo rotulo hProc hThread hJob outR errR inW pid jobOk'
	classVariableNames: 'Trava Localizados Executaveis'
	poolDictionaries: ''
	category: 'Imperium-PonteProcesso'!

Object subclass: #ImperiumColetor
	instanceVariableNames: 'cabeca maximo total cauda'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-PonteProcesso'!

Object subclass: #ImperiumSaida
	instanceVariableNames: 'rotulo codigo bytesSaida bytesErro duracaoMs tempoEsgotado pid linhaDeComando falha limite totalSaida totalErro fimSaida fimErro'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-PonteProcesso'!

!ImperiumWin32 commentStamp: 'agE 25/Dec/2026' prior: 0!
Chamadas ao kernel32.dll pelo FFI (lado da classe) e conversoes de texto (UTF-8, UTF-16LE, base64). Todas as chamadas usadas aqui retornam na hora: nenhuma bloqueia a VM.!

!ImperiumProcesso commentStamp: 'agE 25/Dec/2026' prior: 0!
Execucao de um programa externo, sem janela e sem shell (salvo os atalhos cmd:/powershell:/bash:, que chamam o proprio interpretador).
	(ImperiumProcesso programa: 'python' argumentos: #('-c' 'print(1)')) executa.
	ImperiumProcesso python: 'print(1)' args: #().
	(ImperiumProcesso preparaPython: 'import sys; print(sys.stdin.read())' args: #()) entrada: 'oi'; limite: 5; executa.
	ImperiumProcesso powershell: 'Get-Date'.   ImperiumProcesso bash: 'ls | head -3'.   ImperiumProcesso cmd: 'dir /b'.
Opcoes: diretorio: 'C:\...'  ambiente: (Dictionary new at: 'VAR' put: 'valor'; yourself)  entrada: 'texto'  limite: segundos (padrao 60).
No tempo esgotado a arvore inteira do processo e encerrada (Job Object) e a saida ate ali volta marcada. Ao terminar, o que o processo deixou vivo no Job tambem e encerrado (sem orfaos).!

!ImperiumSaida commentStamp: 'agE 25/Dec/2026' prior: 0!
Resultado de ImperiumProcesso>>executa. printOn: de uma linha. Detalhe a pedido: saida, erro, linhas, linhasDeErro, primeiras: n, ultimas: n, codigo, duracao, pid, linhaDeComando, ok, tempoEsgotado.!

!ImperiumWin32 class methodsFor: 'kernel32'!
criaPipe: r escrita: w atributos: sa tamanho: n
	<apicall: int32 'CreatePipe' (byte* byte* byte* uint32) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumWin32 class methodsFor: 'kernel32'!
marcaHandle: h mascara: m valor: v
	<apicall: int32 'SetHandleInformation' (int64 uint32 uint32) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumWin32 class methodsFor: 'kernel32'!
criaProcesso: app linha: cmd atrProc: pa atrThread: ta herda: inh flags: f ambiente: env diretorio: dir inicio: si info: pi
	<apicall: int32 'CreateProcessW' (byte* byte* byte* byte* int32 uint32 byte* byte* byte* byte*) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumWin32 class methodsFor: 'kernel32'!
criaJob: sa nome: n
	<apicall: int64 'CreateJobObjectW' (byte* byte*) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumWin32 class methodsFor: 'kernel32'!
configuraJob: j classe: c info: b tamanho: n
	<apicall: int32 'SetInformationJobObject' (int64 int32 byte* uint32) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumWin32 class methodsFor: 'kernel32'!
consultaJob: j classe: c info: b tamanho: n retorno: r
	<apicall: int32 'QueryInformationJobObject' (int64 int32 byte* uint32 byte*) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumWin32 class methodsFor: 'kernel32'!
poeNoJob: j processo: p
	<apicall: int32 'AssignProcessToJobObject' (int64 int64) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumWin32 class methodsFor: 'kernel32'!
retoma: t
	<apicall: uint32 'ResumeThread' (int64) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumWin32 class methodsFor: 'kernel32'!
terminaJob: j codigo: c
	<apicall: int32 'TerminateJobObject' (int64 uint32) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumWin32 class methodsFor: 'kernel32'!
terminaProcesso: p codigo: c
	<apicall: int32 'TerminateProcess' (int64 uint32) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumWin32 class methodsFor: 'kernel32'!
espera: h ms: t
	<apicall: uint32 'WaitForSingleObject' (int64 uint32) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumWin32 class methodsFor: 'kernel32'!
codigoDeSaida: h em: b
	<apicall: int32 'GetExitCodeProcess' (int64 byte*) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumWin32 class methodsFor: 'kernel32'!
espia: h buffer: b tamanho: n lidos: l disponivel: d restante: r
	<apicall: int32 'PeekNamedPipe' (int64 byte* uint32 byte* byte* byte*) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumWin32 class methodsFor: 'kernel32'!
le: h buffer: b tamanho: n lidos: l sobreposto: o
	<apicall: int32 'ReadFile' (int64 byte* uint32 byte* byte*) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumWin32 class methodsFor: 'kernel32'!
escreve: h buffer: b tamanho: n escritos: e sobreposto: o
	<apicall: int32 'WriteFile' (int64 byte* uint32 byte* byte*) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumWin32 class methodsFor: 'kernel32'!
fecha: h
	<apicall: int32 'CloseHandle' (int64) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumWin32 class methodsFor: 'kernel32'!
ultimoErro
	<apicall: uint32 'GetLastError' () module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumWin32 class methodsFor: 'kernel32'!
processoAtual
	<apicall: int64 'GetCurrentProcess' () module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumWin32 class methodsFor: 'kernel32'!
idDoProcessoAtual
	<apicall: uint32 'GetCurrentProcessId' () module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumWin32 class methodsFor: 'kernel32'!
contaHandles: p em: b
	<apicall: int32 'GetProcessHandleCount' (int64 byte*) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumWin32 class methodsFor: 'kernel32'!
blocoDeAmbiente
	<apicall: uint64 'GetEnvironmentStringsW' () module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumWin32 class methodsFor: 'kernel32'!
liberaAmbiente: p
	<apicall: int32 'FreeEnvironmentStringsW' (uint64) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumWin32 class methodsFor: 'kernel32'!
tamanhoW: p
	<apicall: int32 'lstrlenW' (uint64) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumWin32 class methodsFor: 'kernel32'!
copia: destino de: origem bytes: n
	<apicall: void 'RtlMoveMemory' (byte* uint64 uint64) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumWin32 class methodsFor: 'kernel32'!
abreProcesso: acesso herda: h pid: p
	<apicall: int64 'OpenProcess' (uint32 int32 uint32) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumWin32 class methodsFor: 'consultas'!
handlesAbertos
	"Quantos handles a propria VM tem abertos agora (para conferir vazamento)."
	| b |
	b := ByteArray new: 4.
	(self contaHandles: self processoAtual em: b) = 0 ifTrue: [^nil].
	^b uint32At: 1! !

!ImperiumWin32 class methodsFor: 'consultas'!
vivo: umPid
	"true se o processo de id umPid ainda roda."
	| h r |
	h := self abreProcesso: 16r101000 herda: 0 pid: umPid.
	h = 0 ifTrue: [^false].
	r := self espera: h ms: 0.
	self fecha: h.
	^r = 258! !

!ImperiumWin32 class methodsFor: 'consultas'!
ambienteAtual
	"Variaveis de ambiente da VM, como OrderedCollection de Associations (nome -> valor), na ordem do Windows."
	| p tam n bytes lista texto i |
	p := self blocoDeAmbiente.
	p = 0 ifTrue: [^OrderedCollection new].
	tam := 0.
	[(n := self tamanhoW: p + tam) > 0] whileTrue: [tam := tam + (n + 1 * 2)].
	bytes := ByteArray new: (tam max: 2).
	tam > 0 ifTrue: [self copia: bytes de: p bytes: tam].
	self liberaAmbiente: p.
	lista := OrderedCollection new.
	(self textoDeUtf16: (bytes copyFrom: 1 to: tam)) do: [:par |
		i := par indexOf: $= startingAt: 2.
		(par notEmpty and: [i > 0]) ifTrue: [
			lista add: (par copyFrom: 1 to: i - 1) -> (par copyFrom: i + 1 to: par size)]].
	^lista! !

!ImperiumWin32 class methodsFor: 'consultas'!
variavel: nome
	"Valor da variavel de ambiente da VM, ou nil (nome sem diferenca de caixa)."
	| chave |
	chave := nome asUppercase.
	self ambienteAtual do: [:a | a key asUppercase = chave ifTrue: [^a value]].
	^nil! !

!ImperiumWin32 class methodsFor: 'extras'!
extras: umaChave
	"Itens que uma extensao local acrescentou a uma lista do nucleo (sinonimos, prefixos, regras...), na ordem em que entraram; vazio se nenhuma.
	 Chaves usadas pelo nucleo: #ajudaSinonimos #helperPortas #helperSinonimos #naturalConhecidos #ramCopiasDeAgente #agilidadeTemas
	 #conversasPrefixosDeAgente #otimizaFerramentas #otimizaPythonAntesDoSql #otimizaPythonDepoisDoHttp (formato de cada uma no metodo que a le)."
	^((Extras ifNil: [Dictionary new]) at: umaChave ifAbsent: [#()]) asArray! !

!ImperiumWin32 class methodsFor: 'extras'!
acrescenta: itens extras: umaChave
	"Acrescenta os itens (uma colecao) a lista umaChave, sem repetir o que ja esta; devolve a lista. Uso: o carregador de uma extensao local."
	| l |
	Extras ifNil: [Extras := Dictionary new].
	l := Extras at: umaChave ifAbsentPut: [OrderedCollection new].
	itens do: [:x | (l includes: x) ifFalse: [l add: x]].
	^l asArray! !

!ImperiumWin32 class methodsFor: 'extras'!
esqueceExtras: umaChave
	"Tira a lista umaChave (nil = todas)."
	Extras ifNil: [^nil].
	umaChave isNil ifTrue: [Extras := nil] ifFalse: [Extras removeKey: umaChave ifAbsent: [nil]]! !

!ImperiumWin32 class methodsFor: 'consultas'!
arquivoDosScripts: nome
	"Caminho de um script ou pasta externa (cx.py, fila.py, mapas...) nas pastas da variavel IMPERIUM_SCRIPTS (uma ou mais, separadas por ;):
	 a primeira pasta onde nome existe; se nao existe em nenhuma, a primeira pasta com o nome; nil sem a variavel."
	| v ps |
	v := self variavel: 'IMPERIUM_SCRIPTS'.
	v isNil ifTrue: [^nil].
	ps := ((v findTokens: ';') collect: [:p | | q |
		q := p withBlanksTrimmed copyReplaceAll: '/' with: '\'.
		[q size > 1 and: [q last = $\]] whileTrue: [q := q copyFrom: 1 to: q size - 1].
		q]) reject: [:p | p isEmpty].
	ps isEmpty ifTrue: [^nil].
	ps do: [:p | | c |
		c := p , '\' , nome.
		([c asFileEntry exists] on: Error do: [:e | e return: false]) ifTrue: [^c].
		([c asDirectoryEntry exists] on: Error do: [:e | e return: false]) ifTrue: [^c]].
	^ps first , '\' , nome! !

!ImperiumWin32 class methodsFor: 'texto'!
codigosDe: umTexto
	"Code points do texto (String Latin-1 ou UnicodeString)."
	| ws |
	ws := WriteStream on: (Array new: umTexto size).
	umTexto do: [:c | ws nextPut: c codePoint].
	^ws contents! !

!ImperiumWin32 class methodsFor: 'texto'!
utf16De: umTexto
	"UTF-16LE terminado em zero duplo, pronto para as funcoes ...W."
	| ws poe |
	ws := WriteStream on: (ByteArray new: umTexto size * 2 + 2).
	poe := [:u | ws nextPut: (u bitAnd: 255); nextPut: (u bitShift: -8)].
	(self codigosDe: umTexto) do: [:cp |
		cp < 16r10000
			ifTrue: [poe value: cp]
			ifFalse: [
				poe value: 16rD800 + ((cp - 16r10000) bitShift: -10).
				poe value: 16rDC00 + ((cp - 16r10000) bitAnd: 16r3FF)]].
	ws nextPut: 0; nextPut: 0.
	^ws contents! !

!ImperiumWin32 class methodsFor: 'texto'!
utf16SemZero: umTexto
	| b |
	b := self utf16De: umTexto.
	^b copyFrom: 1 to: b size - 2! !

!ImperiumWin32 class methodsFor: 'texto'!
utf8DeCodigos: codigos
	| ws |
	ws := WriteStream on: (ByteArray new: codigos size).
	codigos do: [:cp |
		cp < 16r80
			ifTrue: [ws nextPut: cp]
			ifFalse: [cp < 16r800
				ifTrue: [ws nextPut: 16rC0 + (cp bitShift: -6); nextPut: 16r80 + (cp bitAnd: 63)]
				ifFalse: [cp < 16r10000
					ifTrue: [ws nextPut: 16rE0 + (cp bitShift: -12); nextPut: 16r80 + ((cp bitShift: -6) bitAnd: 63); nextPut: 16r80 + (cp bitAnd: 63)]
					ifFalse: [ws nextPut: 16rF0 + (cp bitShift: -18); nextPut: 16r80 + ((cp bitShift: -12) bitAnd: 63); nextPut: 16r80 + ((cp bitShift: -6) bitAnd: 63); nextPut: 16r80 + (cp bitAnd: 63)]]]].
	^ws contents! !

!ImperiumWin32 class methodsFor: 'texto'!
utf8De: umTexto
	^self utf8DeCodigos: (self codigosDe: umTexto)! !

!ImperiumWin32 class methodsFor: 'texto'!
textoDeUtf16: bytes
	"Lista de textos de um bloco UTF-16LE com separador zero (ex.: bloco de ambiente)."
	| lista atual i u u2 |
	lista := OrderedCollection new.
	atual := OrderedCollection new.
	i := 1.
	[i < bytes size] whileTrue: [
		u := (bytes at: i) + ((bytes at: i + 1) bitShift: 8).
		i := i + 2.
		(u >= 16rD800 and: [u < 16rDC00 and: [i < bytes size]])
			ifTrue: [
				u2 := (bytes at: i) + ((bytes at: i + 1) bitShift: 8).
				i := i + 2.
				u := 16r10000 + ((u - 16rD800) bitShift: 10) + (u2 - 16rDC00)].
		u = 0
			ifTrue: [lista add: (self textoDeUtf8: (self utf8DeCodigos: atual)). atual := OrderedCollection new]
			ifFalse: [atual add: u]].
	atual isEmpty ifFalse: [lista add: (self textoDeUtf8: (self utf8DeCodigos: atual))].
	^lista! !

!ImperiumWin32 class methodsFor: 'texto'!
utf8Valido: bytes
	"true se os bytes (ByteArray) formam UTF-8 valido. Os trechos ASCII sao pulados pela primitiva (mesma logica do ImperiumTexto)."
	| i n b tam conjunto |
	conjunto := ByteArray new: 256.
	129 to: 256 do: [:k | conjunto at: k put: 1].
	tam := bytes size.
	i := 1.
	[i <= tam and: [(i := ByteArray findFirstInBytes: bytes inSet: conjunto startingAt: i) > 0]] whileTrue: [
		b := bytes at: i.
		b < 16rC2 ifTrue: [^false].
		n := b < 16rE0 ifTrue: [1] ifFalse: [b < 16rF0 ifTrue: [2] ifFalse: [b < 16rF5 ifTrue: [3] ifFalse: [^false]]].
		i + n > tam ifTrue: [^false].
		1 to: n do: [:k | ((bytes at: i + k) bitAnd: 16rC0) = 16r80 ifFalse: [^false]].
		i := i + n + 1].
	^true! !

!ImperiumWin32 class methodsFor: 'texto'!
textoDeUtf8: bytes
	"Texto a partir de bytes UTF-8; se nao forem UTF-8 validos, le como Latin-1 (nunca falha)."
	| b |
	bytes isEmpty ifTrue: [^''].
	b := bytes asByteArray.
	(String isAscii: b) ifTrue: [^b asString].
	(self utf8Valido: b) ifFalse: [^b asString].
	^CharacterSequence fromUtf8Bytes: b! !

!ImperiumWin32 class methodsFor: 'bcrypt'!
geraAleatorio: algoritmo em: bytes tamanho: n flags: f
	<apicall: int32 'BCryptGenRandom' (int64 byte* uint32 uint32) module: 'bcrypt.dll'>
	^self externalCallFailed! !

!ImperiumWin32 class methodsFor: 'bcrypt'!
bytesAleatorios: n
	"n bytes do gerador criptografico do Windows (BCryptGenRandom, gerador preferido do sistema = flags 2). O Random do Cuis nao serve para segredo."
	| b r |
	b := ByteArray new: n.
	r := self geraAleatorio: 0 em: b tamanho: n flags: 2.
	r = 0 ifFalse: [^self error: 'BCryptGenRandom falhou: ', r printString].
	^b! !

!ImperiumWin32 class methodsFor: 'texto'!
base64: bytes
	"Base64 numa linha so (sem quebras), para -EncodedCommand."
	| tabela ws n b1 b2 b3 i |
	tabela := 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'.
	ws := WriteStream on: (String new: bytes size * 4 // 3 + 4).
	i := 1.
	[i <= bytes size] whileTrue: [
		n := (bytes size - i + 1) min: 3.
		b1 := bytes at: i.
		b2 := n > 1 ifTrue: [bytes at: i + 1] ifFalse: [0].
		b3 := n > 2 ifTrue: [bytes at: i + 2] ifFalse: [0].
		ws nextPut: (tabela at: (b1 bitShift: -2) + 1).
		ws nextPut: (tabela at: (((b1 bitAnd: 3) bitShift: 4) bitOr: (b2 bitShift: -4)) + 1).
		ws nextPut: (n > 1 ifTrue: [tabela at: (((b2 bitAnd: 15) bitShift: 2) bitOr: (b3 bitShift: -6)) + 1] ifFalse: [$=]).
		ws nextPut: (n > 2 ifTrue: [tabela at: (b3 bitAnd: 63) + 1] ifFalse: [$=]).
		i := i + 3].
	^ws contents! !

!ImperiumWin32 class methodsFor: 'texto'!
semCR: bytes
	"Tira o CR de cada CRLF."
	| ws |
	(bytes includes: 13) ifFalse: [^bytes].
	ws := WriteStream on: (ByteArray new: bytes size).
	1 to: bytes size do: [:i |
		((bytes at: i) = 13 and: [i < bytes size and: [(bytes at: i + 1) = 10]]) ifFalse: [ws nextPut: (bytes at: i)]].
	^ws contents! !

!ImperiumWin32 class methodsFor: 'texto'!
argumentoDoWindows: umTexto
	"Cita um argumento pelas regras do CommandLineToArgvW / CRT (barras antes de aspas dobradas, aspas viram barra + aspas)."
	| ws barras precisa |
	umTexto isEmpty ifTrue: [^'""'].
	precisa := (umTexto detect: [:c | c = $  or: [c = Character tab or: [c = $" or: [c = Character lf or: [c = Character cr]]]]] ifNone: [nil]) notNil.
	precisa ifFalse: [^umTexto].
	ws := WriteStream on: (String new: umTexto size + 8).
	ws nextPut: $".
	barras := 0.
	umTexto do: [:c |
		c = $\
			ifTrue: [barras := barras + 1]
			ifFalse: [
				c = $"
					ifTrue: [ws nextPutAll: (String new: barras * 2 + 1 withAll: $\); nextPut: $"]
					ifFalse: [ws nextPutAll: (String new: barras withAll: $\); nextPut: c].
				barras := 0]].
	ws nextPutAll: (String new: barras * 2 withAll: $\).
	ws nextPut: $".
	^ws contents! !

!ImperiumProcesso class methodsFor: 'instance creation'!
programa: umPrograma argumentos: umaLista
	^self new setPrograma: umPrograma argumentos: umaLista! !

!ImperiumProcesso class methodsFor: 'instance creation'!
programa: umPrograma
	^self programa: umPrograma argumentos: #()! !

!ImperiumProcesso class methodsFor: 'instance creation'!
programa: umPrograma linhaCrua: umTexto
	"Os argumentos vao como estao, sem citacao (para cmd /s /c)."
	^(self programa: umPrograma argumentos: #()) argumentosCrus: umTexto; yourself! !

!ImperiumProcesso class methodsFor: 'atalhos'!
preparaPython: codigoOuCaminho args: umaLista
	"python -I -X utf8: se o texto for caminho de .py existente, roda o arquivo; senao, -c codigo."
	| lista arquivo |
	arquivo := (codigoOuCaminho asLowercase endsWith: '.py')
		and: [(codigoOuCaminho includes: Character lf) not and: [[codigoOuCaminho asFileEntry exists] on: Error do: [:e | e return: false]]].
	lista := OrderedCollection withAll: #('-I' '-X' 'utf8').
	arquivo ifFalse: [lista add: '-c'].
	lista add: codigoOuCaminho.
	lista addAll: umaLista.
	^(self programa: (self executavel: #python) argumentos: lista asArray) rotulo: 'python'; yourself! !

!ImperiumProcesso class methodsFor: 'atalhos'!
python: codigoOuCaminho args: umaLista
	^(self preparaPython: codigoOuCaminho args: umaLista) executa! !

!ImperiumProcesso class methodsFor: 'atalhos'!
python: codigoOuCaminho
	^self python: codigoOuCaminho args: #()! !

!ImperiumProcesso class methodsFor: 'atalhos'!
preparaPowershell: umComando
	"Windows PowerShell 5.1, -NoProfile -NonInteractive; o comando vai por -EncodedCommand (sem problema de aspas) e a saida sai em UTF-8."
	| prefixo exe |
	prefixo := '$ProgressPreference=''SilentlyContinue'';[Console]::OutputEncoding=[Text.UTF8Encoding]::new($false);$OutputEncoding=[Console]::OutputEncoding;'.
	exe := self executavel: #powershell.
	^(self programa: exe argumentos: {'-NoProfile'. '-NonInteractive'. '-ExecutionPolicy'. 'Bypass'. '-OutputFormat'. 'Text'. '-EncodedCommand'.
		ImperiumWin32 base64: (ImperiumWin32 utf16SemZero: prefixo , umComando)})
		rotulo: 'powershell'; yourself! !

!ImperiumProcesso class methodsFor: 'atalhos'!
powershell: umComando
	^(self preparaPowershell: umComando) executa! !

!ImperiumProcesso class methodsFor: 'atalhos'!
preparaCmd: umComando
	"cmd.exe com a saida em UTF-8. O cmd so le a pagina de codigo ao iniciar: um cmd de fora faz chcp 65001 e chama um cmd de dentro,
	 que recebe o comando pela variavel IMPERIUM_CMD_ com expansao atrasada (o cmd de fora nao interpreta nada do comando: & | > aspas e % ficam para o de dentro)."
	| exe |
	exe := self executavel: #cmd.
	^(self programa: exe linhaCrua: '/d /v:on /s /c "chcp 65001 >nul & ' , (ImperiumWin32 argumentoDoWindows: exe) , ' /d /s /c "!!IMPERIUM_CMD_!!""')
		rotulo: 'cmd';
		ambiente: (Dictionary new at: 'IMPERIUM_CMD_' put: umComando; yourself);
		yourself! !

!ImperiumProcesso class methodsFor: 'atalhos'!
cmd: umComando
	^(self preparaCmd: umComando) executa! !

!ImperiumProcesso class methodsFor: 'atalhos'!
preparaBash: umComando
	"Git Bash (bash.exe do Git for Windows, nunca o do WSL), bash -c."
	| exe |
	exe := self executavel: #bash.
	exe ifNil: [self error: 'bash.exe do Git nao encontrado'].
	^(self programa: exe argumentos: {'-c'. umComando}) rotulo: 'bash'; yourself! !

!ImperiumProcesso class methodsFor: 'atalhos'!
bash: umComando
	^(self preparaBash: umComando) executa! !

!ImperiumProcesso class methodsFor: 'configuracao'!
executavel: umNome
	"Executavel de uma linguagem (#python #powershell #bash #cmd): o configurado ou o padrao."
	Executaveis ifNotNil: [(Executaveis at: umNome asSymbol ifAbsent: [nil]) ifNotNil: [:c | ^c]].
	^self executavelPadrao: umNome asSymbol! !

!ImperiumProcesso class methodsFor: 'configuracao'!
executavel: umNome caminho: umCaminho
	"Troca o executavel de uma linguagem (ex.: #powershell -> 'pwsh', #python -> caminho completo); nil volta ao padrao."
	Executaveis ifNil: [Executaveis := Dictionary new].
	umCaminho
		ifNil: [Executaveis removeKey: umNome asSymbol ifAbsent: [nil]]
		ifNotNil: [Executaveis at: umNome asSymbol put: umCaminho]! !

!ImperiumProcesso class methodsFor: 'configuracao'!
executaveis
	"Quadro atual: linguagem -> executavel."
	^#(python powershell bash cmd) inject: Dictionary new into: [:d :s | d at: s put: (self executavel: s); yourself]! !

!ImperiumProcesso class methodsFor: 'configuracao'!
executavelPadrao: umSimbolo
	"python pelo PATH; Windows PowerShell 5.1; cmd pelo ComSpec; bash = Git Bash achado pelo git do PATH ou pelas pastas padrao."
	umSimbolo = #python ifTrue: [^'python'].
	umSimbolo = #powershell ifTrue: [^((ImperiumWin32 variavel: 'SystemRoot') ifNil: ['C:\Windows']) , '\System32\WindowsPowerShell\v1.0\powershell.exe'].
	umSimbolo = #cmd ifTrue: [^(ImperiumWin32 variavel: 'ComSpec') ifNil: ['C:\Windows\System32\cmd.exe']].
	umSimbolo = #bash ifTrue: [^self caminhoDoBash].
	^umSimbolo asString! !

!ImperiumColetor class methodsFor: 'instance creation'!
maximo: n
	^self new setMaximo: n! !

!ImperiumColetor methodsFor: 'acesso'!
setMaximo: n
	maximo := n. total := 0. cauda := ByteArray new.
	cabeca := WriteStream on: (ByteArray new: (n min: 4096))! !

!ImperiumColetor methodsFor: 'acesso'!
poe: bytes
	"Guarda ate maximo bytes; do que passar, so conta e mantem os ultimos 64 KB."
	| livre |
	total := total + bytes size.
	livre := maximo - cabeca position.
	livre >= bytes size ifTrue: [cabeca nextPutAll: bytes. ^self].
	livre > 0 ifTrue: [cabeca nextPutAll: (bytes copyFrom: 1 to: livre)].
	cauda := cauda , (bytes copyFrom: (livre max: 0) + 1 to: bytes size).
	cauda size > 65536 ifTrue: [cauda := cauda copyFrom: cauda size - 65535 to: cauda size]! !

!ImperiumColetor methodsFor: 'acesso'!
cabeca
	^cabeca contents! !

!ImperiumColetor methodsFor: 'acesso'!
cauda
	^cauda! !

!ImperiumColetor methodsFor: 'acesso'!
total
	^total! !

!ImperiumSaida methodsFor: 'initialization'!
setTotais: ts erro: te fimSaida: fs fimErro: fe
	totalSaida := ts. totalErro := te. fimSaida := fs. fimErro := fe! !

!ImperiumSaida methodsFor: 'acesso'!
truncada
	"true se a saida ou o erro passaram do maximo guardado"
	^(totalSaida ifNil: [0]) > bytesSaida size or: [(totalErro ifNil: [0]) > bytesErro size]! !

!ImperiumSaida methodsFor: 'acesso'!
totalDeBytes
	"bytes que o programa escreveu na saida padrao (guardados ou nao)"
	^totalSaida ifNil: [bytesSaida size]! !

!ImperiumSaida methodsFor: 'acesso'!
totalDeBytesDeErro
	^totalErro ifNil: [bytesErro size]! !

!ImperiumSaida methodsFor: 'texto'!
amostra
	"as 10 primeiras linhas e, se houver mais, quantas ficaram de fora"
	| ls |
	ls := self linhas.
	ls size <= 10 ifTrue: [^self junta: ls].
	^(self primeiras: 10) , (String with: Character lf) , '... (+' , (ls size - 10) printString , ' linhas' , (self truncada ifTrue: [', saida truncada'] ifFalse: ['']) , ')'! !

!ImperiumProcesso class methodsFor: 'localizar'!
caminhoDoBash
	| candidatos git |
	candidatos := OrderedCollection new.
	git := self localiza: 'git'.
	git ifNotNil: [ | pasta |
		pasta := git copyFrom: 1 to: (git lastIndexOf: $\) - 1.
		pasta := pasta copyFrom: 1 to: (pasta lastIndexOf: $\) - 1.
		candidatos add: pasta , '\bin\bash.exe'].
	#('ProgramW6432' 'ProgramFiles' 'ProgramFiles(x86)') do: [:v |
		(ImperiumWin32 variavel: v) ifNotNil: [:p | candidatos add: p , '\Git\bin\bash.exe']].
	(ImperiumWin32 variavel: 'LOCALAPPDATA') ifNotNil: [:p | candidatos add: p , '\Programs\Git\bin\bash.exe'].
	^candidatos detect: [:c | c asFileEntry exists] ifNone: [nil]! !

!ImperiumProcesso class methodsFor: 'localizar'!
localiza: umNome
	"Caminho completo de um programa pelo PATH (.exe/.com), ou nil. Nome com barra volta como esta."
	| caminho |
	((umNome includes: $\) or: [umNome includes: $/]) ifTrue: [^umNome].
	Localizados ifNil: [Localizados := Dictionary new].
	^Localizados at: umNome asLowercase ifAbsent: [
		caminho := self procuraNoPath: umNome.
		caminho ifNotNil: [Localizados at: umNome asLowercase put: caminho].
		caminho]! !

!ImperiumProcesso class methodsFor: 'localizar'!
procuraNoPath: umNome
	| pastas extensoes |
	pastas := ((ImperiumWin32 variavel: 'PATH') ifNil: ['']) findTokens: ';'.
	extensoes := (umNome includes: $.) ifTrue: [#('')] ifFalse: [#('.exe' '.com')].
	pastas do: [:p | | base |
		base := p withBlanksTrimmed.
		(base notEmpty and: [base first ~= $"]) ifTrue: [
			(base last = $\) ifTrue: [base := base copyFrom: 1 to: base size - 1].
			extensoes do: [:e | | c |
				c := base , '\' , umNome , e.
				([c asFileEntry exists] on: Error do: [:x | x return: false]) ifTrue: [^c]]]].
	^nil! !

!ImperiumProcesso class methodsFor: 'localizar'!
limpaCache
	Localizados := nil! !

!ImperiumProcesso class methodsFor: 'consultas'!
vivo: umPid
	^ImperiumWin32 vivo: umPid! !

!ImperiumProcesso class methodsFor: 'consultas'!
handlesAbertos
	^ImperiumWin32 handlesAbertos! !

!ImperiumProcesso class methodsFor: 'private'!
trava
	^Trava ifNil: [Trava := Semaphore forMutualExclusion]! !

!ImperiumProcesso methodsFor: 'initialization'!
setPrograma: umPrograma argumentos: umaLista
	programa := umPrograma.
	argumentos := umaLista asArray.
	limite := 60.
	maximo := 1048576.
	jobOk := false! !

!ImperiumProcesso methodsFor: 'acesso'!
argumentosCrus: umTexto
	argumentosCrus := umTexto! !

!ImperiumProcesso methodsFor: 'acesso'!
diretorio: umCaminho
	diretorio := umCaminho! !

!ImperiumProcesso methodsFor: 'acesso'!
ambiente: umDicionario
	"Variaveis extras (somadas as da VM e as ja dadas; mesmo nome substitui)."
	ambiente ifNil: [ambiente := Dictionary new].
	umDicionario keysAndValuesDo: [:k :v | ambiente at: k put: v]! !

!ImperiumProcesso methodsFor: 'acesso'!
entrada: umTexto
	entrada := umTexto! !

!ImperiumProcesso methodsFor: 'acesso'!
limite: segundos
	limite := segundos! !

!ImperiumProcesso methodsFor: 'acesso'!
pid
	"id do processo filho (depois de iniciado)"
	^pid! !

!ImperiumProcesso methodsFor: 'acesso'!
maximoDeBytes: n
	"quanto guardar de cada saida (padrao 1 MB); o resto e lido e contado, e os ultimos 64 KB ficam para ultimas:"
	maximo := n! !

!ImperiumProcesso methodsFor: 'acesso'!
rotulo: umTexto
	rotulo := umTexto! !

!ImperiumProcesso methodsFor: 'acesso'!
rotulo
	| n |
	rotulo ifNotNil: [^rotulo].
	n := programa copyFrom: (programa lastIndexOf: $\) + 1 to: programa size.
	(n asLowercase endsWith: '.exe') ifTrue: [n := n copyFrom: 1 to: n size - 4].
	^n! !

!ImperiumProcesso methodsFor: 'acesso'!
linhaDeComando
	| ws exe |
	exe := (self class localiza: programa) ifNil: [programa].
	ws := WriteStream on: String new.
	ws nextPutAll: (ImperiumWin32 argumentoDoWindows: exe).
	argumentosCrus
		ifNotNil: [ws space; nextPutAll: argumentosCrus]
		ifNil: [argumentos do: [:a | ws space; nextPutAll: (ImperiumWin32 argumentoDoWindows: a asString)]].
	^ws contents! !

!ImperiumProcesso methodsFor: 'executar'!
recusaDeLote
	"Arquivo .bat/.cmd: o Windows o roda pelo cmd.exe, que rele a linha de comando com as regras dele (BatBadBut):
	 um argumento com & | < > ^ % !! ( ) aspas ou quebra de linha poderia virar outro comando. Recusa antes de criar o processo.
	 Para comando de cmd de verdade, use ImperiumProcesso cmd: (o texto vai inteiro, sem reinterpretacao). Answer nil ou o motivo."
	| exe perigosos |
	argumentosCrus notNil ifTrue: [^nil].
	exe := ((self class localiza: programa) ifNil: [programa]) asLowercase.
	((exe endsWith: '.bat') or: [exe endsWith: '.cmd']) ifFalse: [^nil].
	perigosos := '&|<>^%!!()"' , (String with: Character cr with: Character lf).
	argumentos do: [:a |
		(a asString anySatisfy: [:c | perigosos includes: c]) ifTrue: [
			^'argumento recusado para ' , (exe copyFrom: (exe lastIndexOf: $\) + 1 to: exe size) ,
				': .bat/.cmd roda pelo cmd.exe e o argumento tem caractere especial do cmd (& | < > ^ % !! ( ) aspas ou quebra de linha); use ImperiumProcesso cmd:']].
	^nil! !

!ImperiumProcesso methodsFor: 'printing'!
printOn: aStream
	| t |
	t := self linhaDeComando.
	t size > 90 ifTrue: [t := (t copyFrom: 1 to: 87) , '...'].
	aStream nextPutAll: 'ImperiumProcesso '; nextPutAll: t! !

!ImperiumProcesso methodsFor: 'private'!
blocoDeAmbiente
	"nil = herda o ambiente da VM; senao, bloco UTF-16 com as da VM mais as extras."
	| lista ws |
	(ambiente isNil or: [ambiente isEmpty]) ifTrue: [^nil].
	lista := ImperiumWin32 ambienteAtual.
	ambiente keysAndValuesDo: [:k :v | | chave |
		chave := k asString asUppercase.
		lista removeAll: (lista select: [:a | a key asUppercase = chave]).
		lista add: k asString -> v asString].
	lista := lista asSortedCollection: [:a :b | a key asUppercase <= b key asUppercase].
	ws := WriteStream on: (ByteArray new: 4096).
	lista do: [:a | ws nextPutAll: (ImperiumWin32 utf16SemZero: a key , '=' , a value); nextPut: 0; nextPut: 0].
	ws nextPut: 0; nextPut: 0.
	^ws contents! !

!ImperiumProcesso methodsFor: 'private'!
fecha: umHandle
	(umHandle notNil and: [umHandle ~= 0 and: [umHandle ~= -1]]) ifTrue: [ImperiumWin32 fecha: umHandle]! !

!ImperiumProcesso methodsFor: 'private'!
fechaTudo
	self fecha: inW. inW := nil.
	self fecha: outR. outR := nil.
	self fecha: errR. errR := nil.
	self fecha: hThread. hThread := nil.
	self fecha: hProc. hProc := nil.
	"fechar o Job encerra o que o processo deixou vivo (KILL_ON_JOB_CLOSE)"
	self fecha: hJob. hJob := nil! !

!ImperiumProcesso methodsFor: 'private'!
lePipe: h buffer: buf em: ws
	"#quebrado (o outro lado fechou e nao ha mais nada), #vazio ou #leu. Nunca bloqueia: so le o que ja esta no pipe."
	| disp lidos n |
	h ifNil: [^#quebrado].
	disp := ByteArray new: 4.
	(ImperiumWin32 espia: h buffer: nil tamanho: 0 lidos: nil disponivel: disp restante: nil) = 0 ifTrue: [^#quebrado].
	n := disp uint32At: 1.
	n = 0 ifTrue: [^#vazio].
	lidos := ByteArray new: 4.
	(ImperiumWin32 le: h buffer: buf tamanho: (n min: buf size) lidos: lidos sobreposto: nil) = 0 ifTrue: [^#quebrado].
	n := lidos uint32At: 1.
	ws poe: (buf copyFrom: 1 to: n).
	^#leu! !

!ImperiumProcesso methodsFor: 'private'!
criaPipe: tamanho
	"Pipe anonimo nao herdavel: answer {leitura. escrita}."
	| r w |
	r := ByteArray new: 8. w := ByteArray new: 8.
	(ImperiumWin32 criaPipe: r escrita: w atributos: nil tamanho: tamanho) = 0
		ifTrue: [self error: 'CreatePipe falhou: erro ' , ImperiumWin32 ultimoErro printString].
	^{r int64At: 1. w int64At: 1}! !

!ImperiumProcesso methodsFor: 'private'!
mensagemDoErro: n
	n = 2 ifTrue: [^'programa nao encontrado'].
	n = 3 ifTrue: [^'caminho nao encontrado (diretorio?)'].
	n = 5 ifTrue: [^'acesso negado'].
	n = 267 ifTrue: [^'diretorio de trabalho invalido'].
	n = 193 ifTrue: [^'nao e um executavel valido'].
	^'erro ' , n printString! !

!ImperiumProcesso methodsFor: 'executar'!
inicia
	"Cria o processo suspenso, com os pipes, dentro do Job, e o retoma. Answer nil ou o texto da falha."
	| pOut pErr pIn bytesEntrada si pi ok erro flags info |
	(self recusaDeLote) ifNotNil: [:motivo | ^motivo].
	bytesEntrada := entrada ifNil: [#[]] ifNotNil: [ImperiumWin32 utf8De: entrada].
	self class trava critical: [
		pOut := self criaPipe: 65536.
		pErr := self criaPipe: 65536.
		pIn := self criaPipe: (bytesEntrada size + 4096 max: 65536).
		outR := pOut first. errR := pErr first. inW := pIn second.
		"so as pontas do filho viram herdaveis, e so durante o CreateProcess (dentro da trava)"
		ImperiumWin32 marcaHandle: pOut second mascara: 1 valor: 1.
		ImperiumWin32 marcaHandle: pErr second mascara: 1 valor: 1.
		ImperiumWin32 marcaHandle: pIn first mascara: 1 valor: 1.
		si := ByteArray new: 104.
		si uint32At: 1 put: 104.
		si uint32At: 61 put: 16r101.	"STARTF_USESTDHANDLES | STARTF_USESHOWWINDOW"
		si uint16At: 65 put: 0.	"SW_HIDE"
		si int64At: 81 put: pIn first.
		si int64At: 89 put: pOut second.
		si int64At: 97 put: pErr second.
		pi := ByteArray new: 24.
		"CREATE_NO_WINDOW | CREATE_UNICODE_ENVIRONMENT | CREATE_SUSPENDED"
		flags := 16r08000000 + 16r400 + 16r4.
		ok := ImperiumWin32 criaProcesso: nil linha: (ImperiumWin32 utf16De: self linhaDeComando)
			atrProc: nil atrThread: nil herda: 1 flags: flags
			ambiente: self blocoDeAmbiente
			diretorio: (diretorio ifNotNil: [ImperiumWin32 utf16De: diretorio])
			inicio: si info: pi.
		erro := ok = 0 ifTrue: [ImperiumWin32 ultimoErro].
		ImperiumWin32 fecha: pOut second.
		ImperiumWin32 fecha: pErr second.
		ImperiumWin32 fecha: pIn first].
	ok = 0 ifTrue: [^'nao iniciou: ' , (self mensagemDoErro: erro)].
	hProc := pi int64At: 1.
	hThread := pi int64At: 9.
	pid := pi uint32At: 17.
	"Job: mata a arvore no tempo esgotado e no fim; sem janela de erro do Windows"
	hJob := ImperiumWin32 criaJob: nil nome: nil.
	hJob = 0 ifTrue: [hJob := nil] ifFalse: [
		info := ByteArray new: 144.
		info uint32At: 17 put: 16r2000 + 16r400.	"KILL_ON_JOB_CLOSE | DIE_ON_UNHANDLED_EXCEPTION"
		ImperiumWin32 configuraJob: hJob classe: 9 info: info tamanho: 144.
		jobOk := (ImperiumWin32 poeNoJob: hJob processo: hProc) ~= 0].
	ImperiumWin32 retoma: hThread.
	self fecha: hThread. hThread := nil.
	bytesEntrada isEmpty ifFalse: [ | escritos pos n |
		escritos := ByteArray new: 4.
		pos := 1.
		[pos <= bytesEntrada size] whileTrue: [
			n := (bytesEntrada size - pos + 1) min: 32768.
			(ImperiumWin32 escreve: inW buffer: (bytesEntrada copyFrom: pos to: pos + n - 1) tamanho: n escritos: escritos sobreposto: nil) = 0
				ifTrue: [pos := bytesEntrada size + 1]
				ifFalse: [pos := pos + (escritos uint32At: 1)]]].
	self fecha: inW. inW := nil.
	^nil! !

!ImperiumProcesso methodsFor: 'executar'!
processosAtivosNoJob
	| b |
	(hJob isNil or: [jobOk not]) ifTrue: [^0].
	b := ByteArray new: 48.
	(ImperiumWin32 consultaJob: hJob classe: 1 info: b tamanho: 48 retorno: nil) = 0 ifTrue: [^0].
	^b uint32At: 41! !

!ImperiumProcesso methodsFor: 'executar'!
encerraArvore
	"Mata o processo e todos os descendentes (Job) e espera, em passos curtos e no maximo 3 s, ate estarem mortos de fato."
	| ate |
	(hJob notNil and: [jobOk])
		ifTrue: [ImperiumWin32 terminaJob: hJob codigo: 1]
		ifFalse: [ImperiumWin32 terminaProcesso: hProc codigo: 1].
	ate := Time millisecondClockValue + 3000.
	[((ImperiumWin32 espera: hProc ms: 0) = 0 and: [self processosAtivosNoJob = 0])
		or: [Time millisecondClockValue > ate]]
		whileFalse: [(Delay forMilliseconds: 5) wait]! !

!ImperiumProcesso methodsFor: 'executar'!
executa
	"Roda e answer um ImperiumSaida. Espera em passos curtos (Delay), cedendo o processador: a imagem continua respondendo."
	| saida t0 falha out err buf terminou esgotado estOut estErr pausa codigo b fimEm |
	saida := ImperiumSaida new.
	t0 := Time millisecondClockValue.
	out := ImperiumColetor maximo: maximo.
	err := ImperiumColetor maximo: maximo.
	esgotado := false.
	codigo := nil.
	[falha := self inicia.
	falha ifNil: [
		buf := ByteArray new: 65536.
		terminou := false. estOut := estErr := #vazio. pausa := 1. fimEm := nil.
		[estOut := self lePipe: outR buffer: buf em: out.
		 estErr := self lePipe: errR buffer: buf em: err.
		 (estOut = #quebrado and: [outR notNil]) ifTrue: [self fecha: outR. outR := nil].
		 (estErr = #quebrado and: [errR notNil]) ifTrue: [self fecha: errR. errR := nil].
		 terminou ifFalse: [terminou := (ImperiumWin32 espera: hProc ms: 0) = 0].
		 (terminou and: [outR isNil and: [errR isNil]])
			or: [
				"terminou mas um neto segura o pipe: se o Job ja esta vazio, acabou"
				(terminou and: [estOut ~= #leu and: [estErr ~= #leu and: [self processosAtivosNoJob = 0]]])
				or: [fimEm notNil and: [Time millisecondClockValue > fimEm]]]]
			whileFalse: [
				(esgotado not and: [Time millisecondClockValue - t0 > (limite * 1000)]) ifTrue: [
					esgotado := true.
					self encerraArvore.
					"depois de matar: mais 2 s no maximo para recolher o que ficou no pipe"
					fimEm := Time millisecondClockValue + 2000].
				(estOut = #leu or: [estErr = #leu])
					ifTrue: [pausa := 1. Processor yield]
					ifFalse: [
						(Delay forMilliseconds: pausa) wait.
						pausa := pausa * 2 min: 10]].
		b := ByteArray new: 4.
		(ImperiumWin32 espera: hProc ms: 0) = 0 ifFalse: [self encerraArvore].
		(ImperiumWin32 codigoDeSaida: hProc em: b) ~= 0 ifTrue: [codigo := b uint32At: 1]]]
		ensure: [self fechaTudo].
	saida setTotais: out total erro: err total fimSaida: out cauda fimErro: err cauda.
	^saida
		setRotulo: self rotulo
		codigo: codigo
		saida: out cabeca
		erro: err cabeca
		duracaoMs: Time millisecondClockValue - t0
		tempoEsgotado: esgotado
		pid: pid
		linhaDeComando: self linhaDeComando
		falha: falha
		limite: limite! !

!ImperiumSaida methodsFor: 'initialization'!
setRotulo: r codigo: c saida: bs erro: be duracaoMs: d tempoEsgotado: t pid: p linhaDeComando: l falha: f limite: s
	rotulo := r. codigo := c. bytesSaida := bs. bytesErro := be. duracaoMs := d.
	tempoEsgotado := t. pid := p. linhaDeComando := l. falha := f. limite := s! !

!ImperiumSaida methodsFor: 'acesso'!
codigo
	^codigo! !

!ImperiumSaida methodsFor: 'acesso'!
pid
	^pid! !

!ImperiumSaida methodsFor: 'acesso'!
linhaDeComando
	^linhaDeComando! !

!ImperiumSaida methodsFor: 'acesso'!
falha
	"nil, ou o motivo de o programa nem ter iniciado"
	^falha! !

!ImperiumSaida methodsFor: 'acesso'!
duracaoMs
	^duracaoMs! !

!ImperiumSaida methodsFor: 'acesso'!
duracao
	"segundos"
	^duracaoMs / 1000.0! !

!ImperiumSaida methodsFor: 'acesso'!
tempoEsgotado
	^tempoEsgotado! !

!ImperiumSaida methodsFor: 'acesso'!
bytesSaida
	"bytes crus da saida padrao"
	^bytesSaida! !

!ImperiumSaida methodsFor: 'acesso'!
bytesErro
	^bytesErro! !

!ImperiumSaida methodsFor: 'acesso'!
ok
	^falha isNil and: [tempoEsgotado not and: [codigo = 0]]! !

!ImperiumSaida methodsFor: 'texto'!
saida
	"saida padrao em texto (UTF-8; CRLF vira LF)"
	^ImperiumWin32 textoDeUtf8: (ImperiumWin32 semCR: bytesSaida)! !

!ImperiumSaida methodsFor: 'texto'!
erro
	^ImperiumWin32 textoDeUtf8: (ImperiumWin32 semCR: bytesErro)! !

!ImperiumSaida methodsFor: 'texto'!
linhasDe: bytes
	| b lista ini |
	b := ImperiumWin32 semCR: bytes.
	lista := OrderedCollection new.
	ini := 1.
	1 to: b size do: [:i | (b at: i) = 10 ifTrue: [lista add: (ImperiumWin32 textoDeUtf8: (b copyFrom: ini to: i - 1)). ini := i + 1]].
	ini <= b size ifTrue: [lista add: (ImperiumWin32 textoDeUtf8: (b copyFrom: ini to: b size))].
	^lista asArray! !

!ImperiumSaida methodsFor: 'texto'!
linhas
	^self linhasDe: bytesSaida! !

!ImperiumSaida methodsFor: 'texto'!
linhasDeErro
	^self linhasDe: bytesErro! !

!ImperiumSaida methodsFor: 'texto'!
junta: umaLista
	| ws |
	ws := WriteStream on: String new.
	umaLista do: [:l | ws nextPutAll: l] separatedBy: [ws nextPut: Character lf].
	^ws contents! !

!ImperiumSaida methodsFor: 'texto'!
primeiras: n
	"as n primeiras linhas da saida, num texto"
	| ls |
	ls := self linhas.
	^self junta: (ls copyFrom: 1 to: (n min: ls size))! !

!ImperiumSaida methodsFor: 'texto'!
ultimas: n
	"as n ultimas linhas; se a saida foi truncada, vem dos ultimos 64 KB que o programa escreveu"
	| ls |
	ls := self linhas.
	(fimSaida notNil and: [fimSaida notEmpty]) ifTrue: [
		ls := self linhasDe: fimSaida.
		ls := ls copyFrom: 2 to: ls size].
	^self junta: (ls copyFrom: (ls size - n + 1 max: 1) to: ls size)! !

!ImperiumSaida methodsFor: 'texto'!
contaLinhas: bytes
	| n |
	bytes isEmpty ifTrue: [^0].
	n := bytes occurrencesOf: 10.
	bytes last = 10 ifFalse: [n := n + 1].
	^n! !

!ImperiumSaida methodsFor: 'printing'!
segundosComVirgula
	| cs c |
	cs := duracaoMs + 5 // 10.
	c := (cs \\ 100) printString.
	c size < 2 ifTrue: [c := '0' , c].
	^(cs // 100) printString , ',' , c! !

!ImperiumSaida methodsFor: 'printing'!
printOn: aStream
	| n ne |
	aStream nextPutAll: rotulo; space.
	falha ifNotNil: [aStream nextPutAll: 'FALHOU: '; nextPutAll: falha. ^self].
	tempoEsgotado
		ifTrue: [aStream nextPutAll: 'TEMPO ESGOTADO ('; print: limite; nextPutAll: ' s)']
		ifFalse: [aStream nextPutAll: (codigo = 0 ifTrue: ['ok'] ifFalse: ['erro']); space; print: codigo].
	aStream nextPutAll: ' em '; nextPutAll: self segundosComVirgula; nextPutAll: ' s, '.
	n := self contaLinhas: bytesSaida.
	aStream print: n; nextPutAll: (n = 1 ifTrue: [' linha'] ifFalse: [' linhas']).
	self totalDeBytes > bytesSaida size ifTrue: [
		aStream nextPutAll: ' (truncada: guardou '; print: bytesSaida size; nextPutAll: ' de '; print: self totalDeBytes; nextPutAll: ' bytes)'].
	ne := self contaLinhas: bytesErro.
	ne > 0 ifTrue: [aStream nextPutAll: ', erro: '; print: ne; nextPutAll: (ne = 1 ifTrue: [' linha'] ifFalse: [' linhas'])].
	self totalDeBytesDeErro > bytesErro size ifTrue: [
		aStream nextPutAll: ' (erro truncado: guardou '; print: bytesErro size; nextPutAll: ' de '; print: self totalDeBytesDeErro; nextPutAll: ' bytes)']! !
