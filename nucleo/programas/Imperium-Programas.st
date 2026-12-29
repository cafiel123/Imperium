'Imperium-Programas: programas do Windows pelo COM em Smalltalk puro (FFI direto em ole32/oleaut32; IDispatch chamado pela tabela virtual), cliente fino do RevitBridge e Python como programa externo pela ponte de processos. Nenhum arquivo .py. Requer FFI, Network-Kernel, JSON e Imperium-PonteProcesso (ImperiumWin32, ImperiumProcesso). Substitui a ilha_python. 25/12/2026.'!

Object subclass: #ImperiumCom
	instanceVariableNames: ''
	classVariableNames: 'Aplicativos Celulas Chamadas Desligando Funcoes Geracao IidDispatch IidNulo Iniciado Inicializei Membros Tipos Trava'
	poolDictionaries: ''
	category: 'Imperium-Programas'!

Object subclass: #ImperiumComCelula
	instanceVariableNames: 'ponteiro dono geracao'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Programas'!

ProtoObject subclass: #ImperiumComObjeto
	instanceVariableNames: 'celula dono ids fixos tipo membros'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Programas'!

Array variableSubclass: #ImperiumComTabela
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Programas'!

Object subclass: #ImperiumComArranjo
	instanceVariableNames: 'elementos tipo'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Programas'!

Error subclass: #ImperiumComErro
	instanceVariableNames: 'hresult'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Programas'!

Object subclass: #ImperiumPrograma
	instanceVariableNames: 'aplicacao pid progid abertoEmMs fechamento processo executavel'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Programas'!

Object subclass: #ImperiumConexaoLinhas
	instanceVariableNames: 'socket buffer bloco classeDeErro'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Programas'!

Object subclass: #ImperiumRevit
	instanceVariableNames: 'porta limite'
	classVariableNames: 'Padrao'
	poolDictionaries: ''
	category: 'Imperium-Programas'!

Error subclass: #ImperiumRevitErro
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Programas'!

Object subclass: #ImperiumPython
	instanceVariableNames: 'pedidos lote ultimaSaida limite impressao impressaoTotal'
	classVariableNames: 'Padrao'
	poolDictionaries: ''
	category: 'Imperium-Programas'!

Error subclass: #ImperiumPyErro
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Programas'!

!ImperiumCom commentStamp: 'agC 25/Dec/2026' prior: 0!
COM do Windows pelo FFI, sem Python: ole32 (CoInitializeEx, CLSIDFromProgID, CoCreateInstance), oleaut32 (BSTR, VARIANT, SAFEARRAY) e IDispatch pela tabela virtual (GetIDsOfNames, Invoke, Release), com a função chamada pelo endereço (ExternalFunction).
Todo ponteiro vivo fica numa ImperiumComCelula registrada aqui: Release uma vez só (explícito, pela coleta ou no fechaTudo). Na partida da imagem o registro é zerado sem Release (ponteiro salvo é lixo); antes de salvar (shutDown:) tudo é fechado.
	ImperiumCom estado.   ImperiumCom fechaTudo.   ImperiumCom pidsDe: 'EXCEL.EXE'.!

!ImperiumComCelula commentStamp: 'agC 25/Dec/2026' prior: 0!
Guarda um ponteiro de interface COM e o programa (ImperiumPrograma) de onde ele veio. soltar chama Release uma vez só; depois o ponteiro é nil. É também o executor da finalização do procurador.!

!ImperiumComObjeto commentStamp: 'agC 25/Dec/2026' prior: 0!
Procurador de um objeto COM (IDispatch). Mensagem desconhecida vira chamada (doesNotUnderstand:):
	app Workbooks                  -> propriedade ou método sem argumento
	ws Range: 'A1:J10'             -> 1 argumento: tenta gravar a propriedade; se o membro não aceita gravação, chama com o argumento
	rng Value: matriz              -> grava (matriz = Array de Arrays vira SAFEARRAY 2D numa chamada só)
	sl Shapes Add: 1 with: 2       -> 2 ou mais argumentos: método ou propriedade com parâmetros
Explícitos: ler:, gravar:valor:, chamar:, chamar:com:, chamar:com:nomeados:, item:, item:put:, valor, itens, soltar, impTipo.!

!ImperiumComErro commentStamp: 'agC 25/Dec/2026' prior: 0!
Erro do COM numa linha, em português, com o HRESULT (0x...) e o membro chamado.!

!ImperiumPrograma commentStamp: 'agC 25/Dec/2026' prior: 0!
Programa do Windows aberto pelo COM numa instância própria e nova (CoCreateInstance, CLSCTX_LOCAL_SERVER), invisível. As mensagens desconhecidas vão para a aplicação.
	xl := ImperiumPrograma abrir: 'Excel.Application'.   (xl Workbooks Add) ...   xl fechar.
	ImperiumPrograma registrado: 'MSProject.Application'   (só lê o registro, não abre)
fechar fecha sem salvar o que estiver aberto, chama Quit, solta as referências e confere pelo pid que o processo saiu (encerra só esse pid, se não sair em 15 s).
Nunca se liga a instância aberta: PowerPoint (instância única) já aberto = recusa; instância que não se prova nova = recusa.!

!ImperiumConexaoLinhas commentStamp: 'agC 25/Dec/2026' prior: 0!
Conexão TCP com 127.0.0.1 que troca uma linha de texto por pedido e por resposta (protocolo do RevitBridge). A espera cede o processador.!

!ImperiumRevit commentStamp: 'agC 25/Dec/2026' prior: 0!
Cliente fino do RevitBridge (complemento que roda C# dentro do Revit aberto; TCP em 127.0.0.1, portas 47101 a 47106, uma linha JSON por pedido). Não abre o Revit.
	ImperiumRevit responde.    ImperiumRevit estado.    ImperiumRevit consultar: 'doc.Title'.
	ImperiumRevit ensaiar: 'código C#'  (roda, devolve o diff e desfaz)    ImperiumRevit executar: 'código C#'  (transação "Imperium").!

!ImperiumRevitErro commentStamp: 'agC 25/Dec/2026' prior: 0!
Erro do RevitBridge ou da conversa com ele (bridge fora do ar, compilação, transação desfeita).!

!ImperiumPython commentStamp: 'agC 25/Dec/2026' prior: 0!
Python como programa externo (ilha), pela ponte de processos: cada pedido (ou cada lote) é um python -I -X utf8 novo, sem janela; o código vai pela entrada padrão e o valor volta em JSON. Sem arquivo .py e sem estado entre pedidos (dentro de um emLote: o estado vale para o lote todo).
	ImperiumPython avaliar: '2 ** 10'.        ImperiumPython executar: 'x = 10
x * 2'.                                   ImperiumPython padrao emLote: [:py | 1 to: 100 do: [:i | py avaliar: i printString]].!

!ImperiumPyErro commentStamp: 'agC 25/Dec/2026' prior: 0!
Erro vindo do Python (uma linha: tipo e mensagem) ou da conversa com ele.!

!Object methodsFor: '*Imperium-Programas'!
isImpComObjeto
	^false! !

!ImperiumCom class methodsFor: 'inicialização'!
inicializaClasse
	"Chamado na carga do pacote. Registra a classe nas listas de partida e de desligamento."
	self zeraRegistro.
	Smalltalk addToStartUpList: self.
	Smalltalk addToShutDownList: self! !

!ImperiumCom class methodsFor: 'inicialização'!
zeraRegistro
	"Esquece todos os ponteiros sem chamar Release (na partida, ponteiro salvo na imagem é lixo e chamá-lo derruba a VM)."
	Celulas ifNotNil: [Celulas do: [:c | c esquecer]].
	Aplicativos ifNotNil: [Aplicativos do: [:a | a esquecer]].
	Geracao := (Geracao ifNil: [0]) + 1.
	Celulas := IdentitySet new.
	Aplicativos := OrderedCollection new.
	Funcoes := Dictionary new.
	Tipos := Dictionary new.
	Membros := Dictionary new.
	Chamadas := 0.
	Iniciado := false.
	Inicializei := false.
	Trava := Mutex new! !

!ImperiumCom class methodsFor: 'inicialização'!
startUp: partida
	partida ifTrue: [self zeraRegistro]! !

!ImperiumCom class methodsFor: 'inicialização'!
shutDown: saindo
	"Antes de salvar ou sair: fecha os programas abertos por aqui e solta todo ponteiro (nunca se salva imagem com ponteiro COM vivo).
	 Nesta hora o relógio do Cuis já parou (Delay wait derruba a VM): as esperas viram Sleep do Windows (ver pausa:)."
	Desligando := true.
	[[self fechaTudo] on: Error do: [:e | nil]] ensure: [Desligando := false]! !

!ImperiumCom class methodsFor: 'inicialização'!
pausa: ms
	"Espera ms milissegundos cedendo o processador (Delay); no desligamento da imagem, Sleep do Windows (bloqueia a VM, que já está parando)."
	Desligando == true
		ifTrue: [self dorme: ms]
		ifFalse: [(Delay forMilliseconds: ms) wait]! !

!ImperiumCom class methodsFor: 'win32'!
dorme: ms
	<apicall: void 'Sleep' (uint32) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumCom class methodsFor: 'inicialização'!
inicia
	"CoInitializeEx (apartamento de thread única, como o pywin32). Já iniciado em outro modo pela VM: segue sem iniciar de novo."
	| hr |
	Iniciado == true ifTrue: [^true].
	Smalltalk wordSize = 8 ifFalse: [^ImperiumComErro sinaliza: 'o COM do Imperium só funciona na VM de 64 bits' hresult: 0].
	hr := self coInicia: 0 modo: 2.
	(hr = 0 or: [hr = 1])
		ifTrue: [Inicializei := true]
		ifFalse: [
			(hr bitAnd: 16rFFFFFFFF) = 16r80010106 ifFalse: [^self erro: hr em: 'CoInitializeEx'].
			Inicializei := false].
	IidDispatch := self guid: '{00020400-0000-0000-C000-000000000046}'.
	IidNulo := ByteArray new: 16.
	Iniciado := true.
	^true! !

!ImperiumCom class methodsFor: 'inicialização'!
fechaTudo
	"Fecha sem salvar os programas abertos por aqui, solta todo ponteiro e encerra o COM desta thread. Answer quantos programas foram fechados."
	| n |
	n := 0.
	Aplicativos ifNotNil: [Aplicativos copy do: [:a | [a fechar. n := n + 1] on: Error do: [:e | nil]]].
	self soltaTodas.
	(Iniciado == true and: [Inicializei == true]) ifTrue: [self coFinaliza].
	Iniciado := false.
	Inicializei := false.
	^n! !

!ImperiumCom class methodsFor: 'consultas'!
estado
	"iniciado, objetos (ponteiros vivos), programas, chamadas (Invoke feitos), geracao."
	^Dictionary new
		at: 'iniciado' put: Iniciado == true;
		at: 'objetos' put: (Celulas ifNil: [0] ifNotNil: [:c | c size]);
		at: 'programas' put: (Aplicativos ifNil: [0] ifNotNil: [:a | a size]);
		at: 'chamadas' put: Chamadas;
		at: 'geracao' put: Geracao;
		yourself! !

!ImperiumCom class methodsFor: 'consultas'!
objetosVivos
	^Celulas size! !

!ImperiumCom class methodsFor: 'consultas'!
aplicativos
	^Aplicativos copy! !

!ImperiumCom class methodsFor: 'consultas'!
geracao
	^Geracao! !

!ImperiumCom class methodsFor: 'consultas'!
ausente
	"Argumento opcional omitido (VT_ERROR DISP_E_PARAMNOTFOUND)."
	^#impAusente! !

!ImperiumCom class methodsFor: 'consultas'!
pidsDe: nomeDoExe
	"Pids dos processos cujo executável se chama nomeDoExe (sem diferença de caixa). Só lê; nada é aberto nem encerrado."
	| buf usado n lista alvo nomeB tam h |
	buf := ByteArray new: 4 * 8192.
	usado := ByteArray new: 4.
	(self enumeraProcessos: buf tamanho: buf size usado: usado) = 0 ifTrue: [^#()].
	n := (usado uint32At: 1) // 4.
	alvo := nomeDoExe asLowercase.
	lista := OrderedCollection new.
	nomeB := ByteArray new: 2048.
	tam := ByteArray new: 4.
	1 to: n do: [:i | | p |
		p := buf uint32At: (i - 1) * 4 + 1.
		p = 0 ifFalse: [
			h := ImperiumWin32 abreProcesso: 16r1000 herda: 0 pid: p.
			h = 0 ifFalse: [
				tam uint32At: 1 put: 1024.
				(self nomeDoProcesso: h flags: 0 em: nomeB tamanho: tam) = 0 ifFalse: [
					(ImperiumPrograma nomeDoArquivo: (self textoDeUtf16: (nomeB copyFrom: 1 to: (tam uint32At: 1) * 2))) asLowercase = alvo
						ifTrue: [lista add: p]].
				ImperiumWin32 fecha: h]]].
	^lista asArray! !

!ImperiumCom class methodsFor: 'ole32'!
coInicia: reservado modo: m
	<apicall: int32 'CoInitializeEx' (int64 uint32) module: 'ole32.dll'>
	^self externalCallFailed! !

!ImperiumCom class methodsFor: 'ole32'!
coFinaliza
	<apicall: void 'CoUninitialize' () module: 'ole32.dll'>
	^self externalCallFailed! !

!ImperiumCom class methodsFor: 'ole32'!
clsidDoProgid: textoUtf16 em: guid
	<apicall: int32 'CLSIDFromProgID' (byte* byte*) module: 'ole32.dll'>
	^self externalCallFailed! !

!ImperiumCom class methodsFor: 'ole32'!
guidDoTexto: textoUtf16 em: guid
	<apicall: int32 'CLSIDFromString' (byte* byte*) module: 'ole32.dll'>
	^self externalCallFailed! !

!ImperiumCom class methodsFor: 'ole32'!
textoDoGuid: guid em: buf tamanho: n
	<apicall: int32 'StringFromGUID2' (byte* byte* int32) module: 'ole32.dll'>
	^self externalCallFailed! !

!ImperiumCom class methodsFor: 'ole32'!
cria: clsid externo: outer contexto: ctx iid: iid em: saida
	<apicall: int32 'CoCreateInstance' (byte* int64 uint32 byte* byte*) module: 'ole32.dll'>
	^self externalCallFailed! !

!ImperiumCom class methodsFor: 'oleaut32'!
alocaBstr: bytes tamanho: n
	<apicall: int64 'SysAllocStringLen' (byte* uint32) module: 'oleaut32.dll'>
	^self externalCallFailed! !

!ImperiumCom class methodsFor: 'oleaut32'!
soltaBstr: p
	<apicall: void 'SysFreeString' (int64) module: 'oleaut32.dll'>
	^self externalCallFailed! !

!ImperiumCom class methodsFor: 'oleaut32'!
tamanhoBstr: p
	<apicall: uint32 'SysStringLen' (int64) module: 'oleaut32.dll'>
	^self externalCallFailed! !

!ImperiumCom class methodsFor: 'oleaut32'!
limpaVariante: p
	<apicall: int32 'VariantClear' (int64) module: 'oleaut32.dll'>
	^self externalCallFailed! !

!ImperiumCom class methodsFor: 'oleaut32'!
limpaVarianteB: bytes
	<apicall: int32 'VariantClear' (byte*) module: 'oleaut32.dll'>
	^self externalCallFailed! !

!ImperiumCom class methodsFor: 'oleaut32'!
muda: destino de: origem flags: f tipo: vt
	<apicall: int32 'VariantChangeType' (byte* byte* uint16 uint16) module: 'oleaut32.dll'>
	^self externalCallFailed! !

!ImperiumCom class methodsFor: 'oleaut32'!
criaArranjo: vt dimensoes: n limites: bounds
	<apicall: int64 'SafeArrayCreate' (uint16 uint32 byte*) module: 'oleaut32.dll'>
	^self externalCallFailed! !

!ImperiumCom class methodsFor: 'oleaut32'!
destroiArranjo: p
	<apicall: int32 'SafeArrayDestroy' (int64) module: 'oleaut32.dll'>
	^self externalCallFailed! !

!ImperiumCom class methodsFor: 'oleaut32'!
acessaArranjo: p em: saida
	<apicall: int32 'SafeArrayAccessData' (int64 byte*) module: 'oleaut32.dll'>
	^self externalCallFailed! !

!ImperiumCom class methodsFor: 'oleaut32'!
liberaArranjo: p
	<apicall: int32 'SafeArrayUnaccessData' (int64) module: 'oleaut32.dll'>
	^self externalCallFailed! !

!ImperiumCom class methodsFor: 'oleaut32'!
dimensoesDe: p
	<apicall: uint32 'SafeArrayGetDim' (int64) module: 'oleaut32.dll'>
	^self externalCallFailed! !

!ImperiumCom class methodsFor: 'oleaut32'!
limiteInferior: p dimensao: d em: saida
	<apicall: int32 'SafeArrayGetLBound' (int64 uint32 byte*) module: 'oleaut32.dll'>
	^self externalCallFailed! !

!ImperiumCom class methodsFor: 'oleaut32'!
limiteSuperior: p dimensao: d em: saida
	<apicall: int32 'SafeArrayGetUBound' (int64 uint32 byte*) module: 'oleaut32.dll'>
	^self externalCallFailed! !

!ImperiumCom class methodsFor: 'win32'!
copia: bytes desde: endereco tamanho: n
	"Memória de fora (endereco) para um ByteArray."
	<apicall: void 'RtlMoveMemory' (byte* int64 uint64) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumCom class methodsFor: 'win32'!
copiaPara: endereco de: bytes tamanho: n
	"ByteArray para a memória de fora (endereco)."
	<apicall: void 'RtlMoveMemory' (int64 byte* uint64) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumCom class methodsFor: 'win32'!
processoDaJanela: hwnd em: saida
	<apicall: uint32 'GetWindowThreadProcessId' (int64 byte*) module: 'user32.dll'>
	^self externalCallFailed! !

!ImperiumCom class methodsFor: 'win32'!
leRegistro: chave sub: subchave valor: v flags: f tipo: t dados: d tamanho: s
	<apicall: int32 'RegGetValueW' (int64 byte* int64 uint32 int64 byte* byte*) module: 'advapi32.dll'>
	^self externalCallFailed! !

!ImperiumCom class methodsFor: 'win32'!
enumeraProcessos: buf tamanho: n usado: saida
	<apicall: int32 'K32EnumProcesses' (byte* uint32 byte*) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumCom class methodsFor: 'win32'!
nomeDoProcesso: h flags: f em: buf tamanho: tam
	<apicall: int32 'QueryFullProcessImageNameW' (int64 uint32 byte* byte*) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumCom class methodsFor: 'memória e texto'!
lePonteiro: endereco
	| b |
	b := ByteArray new: 8.
	self copia: b desde: endereco tamanho: 8.
	^b uint64At: 1! !

!ImperiumCom class methodsFor: 'memória e texto'!
textoDeUtf16: b
	"Texto a partir de bytes UTF-16LE (pares substitutos incluídos)."
	| cods i u u2 |
	cods := WriteStream on: (Array new: b size // 2).
	i := 1.
	[i < b size] whileTrue: [
		u := b uint16At: i.
		i := i + 2.
		(u >= 16rD800 and: [u < 16rDC00 and: [i < b size]]) ifTrue: [
			u2 := b uint16At: i.
			(u2 >= 16rDC00 and: [u2 < 16rE000]) ifTrue: [
				i := i + 2.
				u := 16r10000 + ((u - 16rD800) bitShift: 10) + (u2 - 16rDC00)]].
		cods nextPut: u].
	^ImperiumWin32 textoDeUtf8: (ImperiumWin32 utf8DeCodigos: cods contents)! !

!ImperiumCom class methodsFor: 'memória e texto'!
textoDeBstr: p
	| n b |
	(p isNil or: [p = 0]) ifTrue: [^''].
	n := self tamanhoBstr: p.
	n = 0 ifTrue: [^''].
	b := ByteArray new: n * 2.
	self copia: b desde: p tamanho: n * 2.
	^self textoDeUtf16: b! !

!ImperiumCom class methodsFor: 'memória e texto'!
bstrDe: umTexto
	| b p |
	b := ImperiumWin32 utf16De: umTexto asString.
	p := self alocaBstr: b tamanho: b size - 2 // 2.
	p = 0 ifTrue: [^ImperiumComErro sinaliza: 'sem memória para o texto (SysAllocStringLen)' hresult: 0].
	^p! !

!ImperiumCom class methodsFor: 'memória e texto'!
guid: texto
	| g hr |
	g := ByteArray new: 16.
	hr := self guidDoTexto: (ImperiumWin32 utf16De: texto) em: g.
	hr < 0 ifTrue: [^self erro: hr em: 'CLSIDFromString ' , texto].
	^g! !

!ImperiumCom class methodsFor: 'memória e texto'!
clsidDe: progid
	"CLSID (16 bytes) do ProgID, ou nil se não estiver registrado. Só lê o registro."
	| g hr |
	g := ByteArray new: 16.
	hr := self clsidDoProgid: (ImperiumWin32 utf16De: progid) em: g.
	hr < 0 ifTrue: [^nil].
	^g! !

!ImperiumCom class methodsFor: 'memória e texto'!
textoDoGuid: g
	| buf n |
	buf := ByteArray new: 96.
	n := self textoDoGuid: g em: buf tamanho: 48.
	n <= 1 ifTrue: [^''].
	^self textoDeUtf16: (buf copyFrom: 1 to: (n - 1) * 2)! !

!ImperiumCom class methodsFor: 'memória e texto'!
leRegistroClasses: subchave
	"Valor padrão de HKEY_CLASSES_ROOT\subchave (texto), ou nil."
	| dados tam r |
	dados := ByteArray new: 4096.
	tam := ByteArray new: 4.
	tam uint32At: 1 put: dados size.
	r := self leRegistro: -2147483648 sub: (ImperiumWin32 utf16De: subchave) valor: 0 flags: 16r1000FFFF tipo: 0 dados: dados tamanho: tam.
	r = 0 ifFalse: [^nil].
	^self textoDeUtf16: (dados copyFrom: 1 to: (((tam uint32At: 1) - 2) max: 0))! !

!ImperiumCom class methodsFor: 'memória e texto'!
hex: n
	^'0x' , ((n bitAnd: 16rFFFFFFFF) printStringBase: 16 length: 8 padded: true)! !

!ImperiumCom class methodsFor: 'memória e texto'!
umaLinha: texto
	"Tira quebras de linha e espaços repetidos; corta em 400 caracteres."
	| t |
	t := (texto asString collect: [:c | (c = Character cr or: [c = Character lf or: [c = Character tab]]) ifTrue: [$ ] ifFalse: [c]]) withBlanksTrimmed.
	[(t indexOfSubCollection: '  ' startingAt: 1 ifAbsent: [0]) > 0] whileTrue: [t := t copyReplaceAll: '  ' with: ' '].
	^t size > 400 ifTrue: [(t copyFrom: 1 to: 400) , '…'] ifFalse: [t]! !

!ImperiumCom class methodsFor: 'chamadas'!
tiposDe: sinal
	"Sinal: 1º caractere = retorno, depois os argumentos. i int32, u uint32, w uint16, p int64 (ponteiro como número), b byte* (ByteArray), v void."
	^Tipos at: sinal ifAbsent: [
		Tipos at: sinal put: (sinal asArray collect: [:c |
			c = $i ifTrue: [ExternalType int32] ifFalse: [
			c = $u ifTrue: [ExternalType uint32] ifFalse: [
			c = $w ifTrue: [ExternalType uint16] ifFalse: [
			c = $p ifTrue: [ExternalType int64] ifFalse: [
			c = $b ifTrue: [ExternalType uint8 asPointerType] ifFalse: [
			c = $v ifTrue: [ExternalType void] ifFalse: [
			self error: 'tipo desconhecido no sinal: ' , (String with: c)]]]]]]])]! !

!ImperiumCom class methodsFor: 'chamadas'!
funcao: endereco sinal: sinal
	"ExternalFunction que chama o endereco (guardada por endereço e sinal)."
	| chave |
	chave := sinal , ':' , endereco printString.
	^Funcoes at: chave ifAbsent: [ | fn |
		fn := ExternalFunction new.
		fn setHandle: (ExternalAddress fromInteger: endereco).
		fn instVarNamed: 'flags' put: ExternalFunction callTypeAPI.
		fn instVarNamed: 'argTypes' put: (self tiposDe: sinal).
		Funcoes at: chave put: fn]! !

!ImperiumCom class methodsFor: 'chamadas'!
chama: ponteiro indice: i sinal: sinal com: args
	"Chama o método i da tabela virtual da interface ponteiro. Confere ponteiro nulo antes (chamar nulo derruba a VM)."
	| vt f |
	(ponteiro isNil or: [ponteiro = 0]) ifTrue: [^ImperiumComErro sinaliza: 'ponteiro COM nulo: a chamada não foi feita' hresult: 0].
	Iniciado == true ifFalse: [^ImperiumComErro sinaliza: 'o COM não está iniciado (ImperiumCom inicia): a chamada não foi feita' hresult: 0].
	vt := self lePonteiro: ponteiro.
	vt = 0 ifTrue: [^ImperiumComErro sinaliza: 'tabela virtual nula: a chamada não foi feita' hresult: 0].
	f := self lePonteiro: vt + (i * 8).
	f = 0 ifTrue: [^ImperiumComErro sinaliza: 'função nula na tabela virtual: a chamada não foi feita' hresult: 0].
	^(self funcao: f sinal: sinal) invokeWithArguments: (Array with: ponteiro) , args! !

!ImperiumCom class methodsFor: 'chamadas'!
chamaEndereco: f sinal: sinal com: args
	(f isNil or: [f = 0]) ifTrue: [^ImperiumComErro sinaliza: 'endereço de função nulo' hresult: 0].
	^(self funcao: f sinal: sinal) invokeWithArguments: args! !

!ImperiumCom class methodsFor: 'chamadas'!
ocupado: hr
	"O programa recusou a chamada por estar ocupado (vale tentar de novo)."
	| c |
	c := hr bitAnd: 16rFFFFFFFF.
	^c = 16r80010001 or: [c = 16r8001010A]! !

!ImperiumCom class methodsFor: 'chamadas'!
comEspera: umBloco
	"Repete a chamada enquanto o programa diz que está ocupado (até ~60 s: o AutoCAD recusa chamadas enquanto sobe). Answer o HRESULT."
	| hr n |
	n := 0.
	[hr := umBloco value.
	 (self ocupado: hr) and: [(n := n + 1) < 300]] whileTrue: [self pausa: 200].
	^hr! !

!ImperiumCom class methodsFor: 'referências'!
registra: ponteiro dono: d
	| c |
	c := ImperiumComCelula ponteiro: ponteiro dono: d geracao: Geracao.
	Trava critical: [Celulas add: c].
	^c! !

!ImperiumCom class methodsFor: 'referências'!
objeto: ponteiro dono: d
	"Procurador para um ponteiro IDispatch cuja referência passa a ser nossa."
	| c o |
	c := self registra: ponteiro dono: d.
	o := ImperiumComObjeto celula: c dono: d.
	FinalizationRegistry default add: o executor: c.
	^o! !

!ImperiumCom class methodsFor: 'referências'!
solta: celula
	"Release uma vez só: o ponteiro é zerado antes da chamada; geração antiga (imagem reaberta) nunca é chamada."
	Trava critical: [ | p |
		p := celula ponteiro.
		celula zera.
		Celulas remove: celula ifAbsent: [nil].
		(p notNil and: [celula geracao = Geracao and: [Iniciado == true]]) ifTrue: [
			[self chama: p indice: 2 sinal: 'up' com: #()] on: Error do: [:e | nil]]]! !

!ImperiumCom class methodsFor: 'referências'!
soltaTodas
	Trava critical: [Celulas copy do: [:c | self solta: c]]! !

!ImperiumCom class methodsFor: 'referências'!
soltaDoDono: d
	Trava critical: [(Celulas select: [:c | c dono == d]) do: [:c | self solta: c]]! !

!ImperiumCom class methodsFor: 'referências'!
anota: umPrograma
	Trava critical: [Aplicativos add: umPrograma]! !

!ImperiumCom class methodsFor: 'referências'!
esquece: umPrograma
	Trava critical: [Aplicativos remove: umPrograma ifAbsent: [nil]]! !

!ImperiumCom class methodsFor: 'referências'!
criaInstancia: clsid contexto: ctx
	"CoCreateInstance pedindo IDispatch. Answer o ponteiro (nunca GetActiveObject)."
	| saida hr |
	self inicia.
	saida := ByteArray new: 8.
	hr := self cria: clsid externo: 0 contexto: ctx iid: IidDispatch em: saida.
	hr < 0 ifTrue: [^self erro: hr em: 'CoCreateInstance'].
	^saida uint64At: 1! !

!ImperiumCom class methodsFor: 'idispatch'!
idsDe: ponteiro nomes: lista
	"GetIDsOfNames: DISPIDs do membro (1º nome) e dos argumentos nomeados."
	| bstrs ponteiros ids hr |
	bstrs := OrderedCollection new.
	[lista do: [:n | bstrs add: (self bstrDe: n)].
	 ponteiros := ByteArray new: lista size * 8.
	 bstrs withIndexDo: [:b :i | ponteiros uint64At: (i - 1) * 8 + 1 put: b].
	 ids := ByteArray new: lista size * 4.
	 hr := self comEspera: [self chama: ponteiro indice: 5 sinal: 'ipbbuub' com: {IidNulo. ponteiros. lista size. 0. ids}]]
		ensure: [bstrs do: [:b | self soltaBstr: b]].
	hr < 0 ifTrue: [
		(hr bitAnd: 16rFFFFFFFF) = 16r80020006 ifTrue: [ | faltam |
			faltam := (1 to: lista size) select: [:i | (ids int32At: (i - 1) * 4 + 1) = -1].
			^ImperiumComErro sinaliza: '''' , (faltam isEmpty ifTrue: [lista first] ifFalse: [lista at: faltam first]) asString ,
				''' não existe neste objeto (' , (self hex: hr) , ')' hresult: hr].
		^self erro: hr em: 'GetIDsOfNames ' , lista first asString].
	^(1 to: lista size) collect: [:i | ids int32At: (i - 1) * 4 + 1]! !

!ImperiumCom class methodsFor: 'idispatch'!
invoca: ponteiro id: dispid flags: f posicionais: pos nomeados: nom dono: d nome: nome
	"IDispatch::Invoke. nom = Array de Associations dispid -> valor. Os argumentos vão invertidos (rgvarg), os nomeados primeiro.
	 Toda variante de argumento é limpa (VariantClear) e o bloco de memória é liberado no fim, aconteça o que acontecer."
	| total k bytes bloco base dp res exc arg hr |
	total := pos size + nom size.
	k := nom size.
	bytes := ByteArray new: ((total * 24) max: 8).
	bloco := ExternalAddress allocate: (total * 24) + (k * 4) + 8.
	base := bloco asInteger.
	^[[nom withIndexDo: [:a :i | self poe: a value em: bytes posicao: (i - 1) * 24].
	   pos withIndexDo: [:v :i | self poe: v em: bytes posicao: (total - i) * 24]]
		ensure: [self copiaPara: base de: bytes tamanho: bytes size].
	  k > 0 ifTrue: [ | idsB |
		idsB := ByteArray new: k * 4.
		nom withIndexDo: [:a :i | idsB int32At: (i - 1) * 4 + 1 put: a key].
		self copiaPara: base + (total * 24) de: idsB tamanho: idsB size].
	  dp := ByteArray new: 24.
	  total > 0 ifTrue: [dp uint64At: 1 put: base].
	  k > 0 ifTrue: [dp uint64At: 9 put: base + (total * 24)].
	  dp uint32At: 17 put: total.
	  dp uint32At: 21 put: k.
	  hr := self comEspera: [
		res := ByteArray new: 24.
		exc := ByteArray new: 64.
		arg := ByteArray new: 4.
		Chamadas := Chamadas + 1.
		self chama: ponteiro indice: 6 sinal: 'ipibuwbbbb' com: {dispid. IidNulo. 0. f. dp. res. exc. arg}].
	  hr < 0
		ifTrue: [self erroDoInvoke: hr excecao: exc argumento: (arg uint32At: 1) nome: nome]
		ifFalse: [[self valorDaVariante: res posicao: 0 dono: d] ensure: [self limpaVarianteB: res]]]
		ensure: [
			0 to: total - 1 do: [:i | self limpaVariante: base + (i * 24)].
			bloco free]! !

!ImperiumCom class methodsFor: 'idispatch'!
itensDe: ponteiro dono: d
	"Itens pelo enumerador da coleção: Invoke de DISPID_NEWENUM (-4), QueryInterface IEnumVARIANT e Next de 64 em 64. Answer Array; ImperiumComErro se não houver enumerador."
	| dp res exc arg hr punk saida enum lista buf pegos |
	dp := ByteArray new: 24. res := ByteArray new: 24. exc := ByteArray new: 64. arg := ByteArray new: 4.
	hr := self comEspera: [self chama: ponteiro indice: 6 sinal: 'ipibuwbbbb' com: {-4. IidNulo. 0. 3. dp. res. exc. arg}].
	hr < 0 ifTrue: [^self erroDoInvoke: hr excecao: exc argumento: 0 nome: '_NewEnum'].
	[((res uint16At: 1) = 13 or: [(res uint16At: 1) = 9]) ifFalse: [^ImperiumComErro sinaliza: 'a coleção não deu enumerador' hresult: 0].
	 punk := res uint64At: 9.
	 punk = 0 ifTrue: [^ImperiumComErro sinaliza: 'enumerador nulo' hresult: 0].
	 saida := ByteArray new: 8.
	 hr := self chama: punk indice: 0 sinal: 'ipbb' com: {self guid: '{00020404-0000-0000-C000-000000000046}'. saida}.
	 hr < 0 ifTrue: [^self erro: hr em: 'QueryInterface IEnumVARIANT'].
	 enum := saida uint64At: 1]
		ensure: [self limpaVarianteB: res].
	lista := OrderedCollection new.
	[[buf := ByteArray new: 64 * 24.
	  pegos := ByteArray new: 4.
	  hr := self comEspera: [self chama: enum indice: 3 sinal: 'ipubb' com: {64. buf. pegos}].
	  hr < 0 ifTrue: [^self erro: hr em: 'IEnumVARIANT Next'].
	  0 to: (pegos uint32At: 1) - 1 do: [:i |
		[lista add: (self valorDaVariante: buf posicao: i * 24 dono: d)]
			ensure: [self limpaVarianteB: (buf copyFrom: i * 24 + 1 to: i * 24 + 24)]].
	  hr = 0] whileTrue]
		ensure: [self chama: enum indice: 2 sinal: 'up' com: #()].
	^lista asArray! !

!ImperiumCom class methodsFor: 'idispatch'!
erroDoInvoke: hr excecao: exc argumento: n nome: nome
	| c src desc ajuda codigo texto p |
	c := hr bitAnd: 16rFFFFFFFF.
	codigo := hr.
	c = 16r80020009 ifTrue: [
		p := exc uint64At: 49.
		p = 0 ifFalse: [[self chamaEndereco: p sinal: 'ib' com: {exc}] on: Error do: [:e | nil]].
		src := self textoDeBstr: (exc uint64At: 9).
		desc := self textoDeBstr: (exc uint64At: 17).
		#(9 17 25) do: [:o | (exc uint64At: o) = 0 ifFalse: [self soltaBstr: (exc uint64At: o)]].
		(exc int32At: 57) = 0
			ifFalse: [codigo := exc int32At: 57]
			ifTrue: [(exc uint16At: 1) = 0 ifFalse: [codigo := exc uint16At: 1]].
		texto := desc isEmpty ifTrue: [self descricaoDe: codigo] ifFalse: [desc].
		src isEmpty ifFalse: [texto := src , ': ' , texto]].
	texto ifNil: [texto := self descricaoDe: c].
	(c = 16r80020005 or: [c = 16r80020004]) ifTrue: [texto := texto , ' (argumento ' , n printString , ' contado do fim)'].
	^ImperiumComErro sinaliza: (self umaLinha: texto , ' (' , (self hex: codigo) , ') em ' , nome asString) hresult: codigo! !

!ImperiumCom class methodsFor: 'idispatch'!
descricaoDe: hr
	| c |
	c := hr bitAnd: 16rFFFFFFFF.
	^({16r80020003 -> 'membro não encontrado ou não aceita esta forma de chamada'.
		16r80020006 -> 'nome desconhecido'.
		16r8002000E -> 'número de argumentos errado'.
		16r80020005 -> 'tipo de argumento incompatível'.
		16r8002000F -> 'argumento obrigatório faltando'.
		16r80020004 -> 'argumento não encontrado'.
		16r80020007 -> 'o membro não aceita argumentos nomeados'.
		16r80020008 -> 'tipo de variante não suportado'.
		16r8002000A -> 'valor fora do intervalo'.
		16r80070057 -> 'argumento inválido'.
		16r80004005 -> 'falha não especificada'.
		16r80004001 -> 'não implementado'.
		16r80004002 -> 'interface não suportada'.
		16r8000FFFF -> 'falha catastrófica'.
		16r800401F3 -> 'ProgID inválido (programa não registrado)'.
		16r80040154 -> 'classe não registrada'.
		16r80080005 -> 'o programa não conseguiu iniciar o servidor COM'.
		16r80010001 -> 'o programa recusou a chamada (ocupado)'.
		16r8001010A -> 'o programa está ocupado'.
		16r80010108 -> 'o objeto foi desconectado do programa (fechado?)'.
		16r800706BA -> 'o servidor RPC não está disponível (o programa fechou?)'.
		16r800706BE -> 'a chamada remota falhou'.
		16r800A03EC -> 'o Excel recusou a operação'.
		16r800A01A8 -> 'objeto necessário'.
		16r800A01B6 -> 'o objeto não tem esta propriedade ou método'} asDictionary)
			at: c ifAbsent: ['erro COM']! !

!ImperiumCom class methodsFor: 'idispatch'!
erro: hr em: oque
	^ImperiumComErro sinaliza: (self descricaoDe: hr) , ' (' , (self hex: hr) , ') em ' , oque hresult: hr! !

!ImperiumCom class methodsFor: 'idispatch'!
faltaDePut: hr
	"HRESULTs que querem dizer: este membro não se grava assim (então é método ou propriedade com parâmetro)."
	^#(16r80020003 16r8002000E 16r8002000F 16r80020004 16r80020007 16r800A01B6 16r800A01C2) includes: ((hr ifNil: [0]) bitAnd: 16rFFFFFFFF)! !

!ImperiumCom class methodsFor: 'idispatch'!
invocacoesDe: ponteiro
	"Pelo ITypeInfo do objeto: Dictionary DISPID -> bits de INVOKEKIND (1 método, 2 ler, 4 gravar, 8 gravar referência).
	 Guardado por GUID do tipo (uma leitura por tipo na sessão). nil se o objeto não informa o tipo."
	| saida hr ti |
	saida := ByteArray new: 8.
	hr := self chama: ponteiro indice: 4 sinal: 'ipuub' com: {0. 0. saida}.
	(hr < 0 or: [(ti := saida uint64At: 1) = 0]) ifTrue: [^nil].
	^[ | ta b chave |
	  saida := ByteArray new: 8.
	  hr := self chama: ti indice: 3 sinal: 'ipb' com: {saida}.
	  (hr < 0 or: [(ta := saida uint64At: 1) = 0])
		ifTrue: [nil]
		ifFalse: [
			b := self bytesEm: ta tamanho: 64.
			self chama: ti indice: 19 sinal: 'vpp' com: {ta}.
			chave := b copyFrom: 1 to: 16.
			Membros at: chave ifAbsent: [ | tabela |
				tabela := Dictionary new.
				0 to: (b uint16At: 49) - 1 do: [:i | | fd f |
					saida := ByteArray new: 8.
					((self chama: ti indice: 5 sinal: 'ipub' com: {i. saida}) >= 0 and: [(fd := saida uint64At: 1) ~= 0]) ifTrue: [
						f := self bytesEm: fd tamanho: 32.
						self chama: ti indice: 20 sinal: 'vpp' com: {fd}.
						tabela at: (f int32At: 1) put: ((tabela at: (f int32At: 1) ifAbsent: [0]) bitOr: (f int32At: 29))]].
				Membros at: chave put: tabela]]]
		ensure: [self chama: ti indice: 2 sinal: 'up' com: #()]! !

!ImperiumCom class methodsFor: 'idispatch'!
nomeDoTipo: ponteiro
	"Nome do tipo pelo ITypeInfo (ex.: _Workbook); 'IDispatch' se o objeto não informa."
	| saida hr ti nomeB p |
	saida := ByteArray new: 8.
	hr := self chama: ponteiro indice: 4 sinal: 'ipuub' com: {0. 0. saida}.
	(hr < 0 or: [(ti := saida uint64At: 1) = 0]) ifTrue: [^'IDispatch'].
	^[nomeB := ByteArray new: 8.
	  hr := self chama: ti indice: 12 sinal: 'ipibppp' com: {-1. nomeB. 0. 0. 0}.
	  hr < 0
		ifTrue: ['IDispatch']
		ifFalse: [ | t |
			p := nomeB uint64At: 1.
			t := self textoDeBstr: p.
			p = 0 ifFalse: [self soltaBstr: p].
			t isEmpty ifTrue: ['IDispatch'] ifFalse: [t]]]
		ensure: [self chama: ti indice: 2 sinal: 'up' com: #()]! !

!ImperiumCom class methodsFor: 'variantes'!
ehLinha: x
	x isImpComObjeto ifTrue: [^false].
	^(x isKindOf: SequenceableCollection) and: [x isString not and: [x isSymbol not]]! !

!ImperiumCom class methodsFor: 'variantes'!
poe: v em: b posicao: o
	"Escreve a VARIANT (24 bytes na VM de 64 bits) de v em b, a partir do byte o (base 0). Texto vira BSTR, coleção vira SAFEARRAY."
	| d |
	d := o + 9.
	v isImpComObjeto ifTrue: [ | p |
		p := v impPonteiro.
		self chama: p indice: 1 sinal: 'up' com: #().
		b uint16At: o + 1 put: 9.
		^b uint64At: d put: p].
	v == #impAusente ifTrue: [b uint16At: o + 1 put: 10. ^b int32At: d put: -2147352572].
	v isNil ifTrue: [^b uint16At: o + 1 put: 0].
	v == true ifTrue: [b uint16At: o + 1 put: 11. ^b int16At: d put: -1].
	v == false ifTrue: [b uint16At: o + 1 put: 11. ^b int16At: d put: 0].
	(v isKindOf: ImperiumPrograma) ifTrue: [^self poe: v aplicacao em: b posicao: o].
	v isInteger ifTrue: [
		(v between: -2147483648 and: 2147483647) ifTrue: [b uint16At: o + 1 put: 3. ^b int32At: d put: v].
		v abs < (2 raisedTo: 53) ifTrue: [b uint16At: o + 1 put: 5. ^b doubleAt: d put: v asFloat].
		^ImperiumComErro sinaliza: 'número inteiro grande demais para o COM: ' , v printString hresult: 0].
	v isNumber ifTrue: [b uint16At: o + 1 put: 5. ^b doubleAt: d put: v asFloat].
	(v isKindOf: DateAndTime) ifTrue: [b uint16At: o + 1 put: 7. ^b doubleAt: d put: (self diasDe: v)].
	(v isKindOf: Date) ifTrue: [b uint16At: o + 1 put: 7. ^b doubleAt: d put: (self diasDe: v start)].
	(v isKindOf: ImperiumComArranjo) ifTrue: [b uint64At: d put: (self arranjoTipado: v). ^b uint16At: o + 1 put: 16r2000 + v tipo].
	(v isString or: [v isSymbol]) ifTrue: [b uint64At: d put: (self bstrDe: v). ^b uint16At: o + 1 put: 8].
	v isCharacter ifTrue: [b uint64At: d put: (self bstrDe: (String with: v)). ^b uint16At: o + 1 put: 8].
	(v isKindOf: SequenceableCollection) ifTrue: [b uint64At: d put: (self arranjoDe: v). ^b uint16At: o + 1 put: 16r200C].
	^ImperiumComErro sinaliza: 'não sei passar ao COM um ' , v class name hresult: 0! !

!ImperiumCom class methodsFor: 'variantes'!
arranjoDe: colecao
	"SAFEARRAY de VARIANT: Array de Arrays do mesmo tamanho = 2 dimensões (linha, coluna); senão 1 dimensão. Base 0."
	| linhas dois nl nc limites psa b saida hr dados ok |
	linhas := colecao asArray.
	dois := linhas notEmpty.
	linhas do: [:x | (dois and: [(self ehLinha: x) and: [x size = linhas first size]]) ifFalse: [dois := false]].
	(dois and: [linhas first isEmpty]) ifTrue: [dois := false].
	nl := linhas size.
	nc := dois ifTrue: [linhas first size] ifFalse: [1].
	limites := ByteArray new: 16.
	limites uint32At: 1 put: nl.
	limites int32At: 5 put: 0.
	limites uint32At: 9 put: nc.
	limites int32At: 13 put: 0.
	psa := self criaArranjo: 12 dimensoes: (dois ifTrue: [2] ifFalse: [1]) limites: limites.
	psa = 0 ifTrue: [^ImperiumComErro sinaliza: 'não consegui criar o SAFEARRAY (' , nl printString , ' x ' , nc printString , ')' hresult: 0].
	nl = 0 ifTrue: [^psa].
	saida := ByteArray new: 8.
	hr := self acessaArranjo: psa em: saida.
	hr < 0 ifTrue: [self destroiArranjo: psa. ^self erro: hr em: 'SafeArrayAccessData'].
	dados := saida uint64At: 1.
	b := ByteArray new: nl * nc * 24.
	ok := false.
	[dois
		ifTrue: [linhas withIndexDo: [:linha :r | linha asArray withIndexDo: [:v :c | self poe: v em: b posicao: ((r - 1) + ((c - 1) * nl)) * 24]]]
		ifFalse: [linhas withIndexDo: [:v :r | self poe: v em: b posicao: (r - 1) * 24]].
	 ok := true]
		ensure: [
			self copiaPara: dados de: b tamanho: b size.
			self liberaArranjo: psa.
			ok ifFalse: [self destroiArranjo: psa]].
	^psa! !

!ImperiumCom class methodsFor: 'variantes'!
valorDaVariante: b posicao: o dono: d
	"Valor do Smalltalk a partir da VARIANT em b (byte o, base 0). Quem chama limpa a variante depois (objetos recebem AddRef)."
	| vt |
	vt := b uint16At: o + 1.
	(vt bitAnd: 16r2000) = 0 ifFalse: [
		^(vt bitAnd: 16r4000) = 0
			ifTrue: [self valorDoArranjo: (b uint64At: o + 9) tipo: (vt bitAnd: 16rFFF) dono: d]
			ifFalse: [self valorDoArranjo: (self lePonteiro: (b uint64At: o + 9)) tipo: (vt bitAnd: 16rFFF) dono: d]].
	(vt bitAnd: 16r4000) = 0 ifFalse: [^self valorPorReferencia: (b uint64At: o + 9) tipo: (vt bitAnd: 16rFFF) dono: d].
	(#(0 1 2 3 4 5 6 7 8 9 10 11 13 16 17 18 19 20 21 22 23) includes: vt) ifFalse: [^self convertido: (b copyFrom: o + 1 to: o + 24) dono: d].
	^self valorDoTipo: vt em: b posicao: o + 8 dono: d! !

!ImperiumCom class methodsFor: 'variantes'!
valorPorReferencia: p tipo: vt dono: d
	| b |
	p = 0 ifTrue: [^nil].
	vt = 12 ifTrue: [b := ByteArray new: 24. self copia: b desde: p tamanho: 24. ^self valorDaVariante: b posicao: 0 dono: d].
	b := ByteArray new: 8.
	self copia: b desde: p tamanho: 8.
	^self valorDoTipo: vt em: b posicao: 0 dono: d! !

!ImperiumCom class methodsFor: 'variantes'!
convertido: v24 dono: d
	"Tipo sem tradução direta (DECIMAL e outros): converte para número e, se não der, para texto."
	| destino |
	#(5 8) do: [:alvo |
		destino := ByteArray new: 24.
		(self muda: destino de: v24 flags: 0 tipo: alvo) >= 0 ifTrue: [
			^[self valorDaVariante: destino posicao: 0 dono: d] ensure: [self limpaVarianteB: destino]]].
	^'<tipo COM ' , (v24 uint16At: 1) printString , '>'! !

!ImperiumCom class methodsFor: 'variantes'!
valorDoTipo: vt em: b posicao: o dono: d
	"Valor de um dado COM do tipo vt que começa no byte o (base 0) de b."
	| p x |
	(vt = 0 or: [vt = 1]) ifTrue: [^nil].
	vt = 2 ifTrue: [^b int16At: o + 1].
	(vt = 3 or: [vt = 22]) ifTrue: [^b int32At: o + 1].
	vt = 4 ifTrue: [^b floatAt: o + 1].
	vt = 5 ifTrue: [^b doubleAt: o + 1].
	vt = 6 ifTrue: [^((b int64At: o + 1) / 10000) asFloat].
	vt = 7 ifTrue: [x := b doubleAt: o + 1. ^self dataDe: x].
	vt = 8 ifTrue: [^self textoDeBstr: (b uint64At: o + 1)].
	vt = 9 ifTrue: [
		p := b uint64At: o + 1.
		p = 0 ifTrue: [^nil].
		self chama: p indice: 1 sinal: 'up' com: #().
		^self objeto: p dono: d].
	vt = 10 ifTrue: [^self valorDeErro: (b int32At: o + 1)].
	vt = 11 ifTrue: [^(b int16At: o + 1) ~= 0].
	vt = 12 ifTrue: [^self valorDaVariante: b posicao: o dono: d].
	vt = 13 ifTrue: [ | saida |
		p := b uint64At: o + 1.
		p = 0 ifTrue: [^nil].
		saida := ByteArray new: 8.
		(self chama: p indice: 0 sinal: 'ipbb' com: {IidDispatch. saida}) < 0 ifTrue: [^'<objeto COM sem IDispatch>'].
		^self objeto: (saida uint64At: 1) dono: d].
	vt = 16 ifTrue: [x := b at: o + 1. ^x > 127 ifTrue: [x - 256] ifFalse: [x]].
	vt = 17 ifTrue: [^b at: o + 1].
	vt = 18 ifTrue: [^b uint16At: o + 1].
	(vt = 19 or: [vt = 23]) ifTrue: [^b uint32At: o + 1].
	vt = 20 ifTrue: [^b int64At: o + 1].
	vt = 21 ifTrue: [^b uint64At: o + 1].
	^'<tipo COM ' , vt printString , '>'! !

!ImperiumCom class methodsFor: 'variantes'!
valorDoArranjo: psa tipo: vt dono: d
	"SAFEARRAY para Array (1 dimensão) ou Array de linhas (2 dimensões, como o Range.Value do Excel). Mais de 2: Array achatado."
	| dims cb n tam saida dados b le conta inf res |
	psa = 0 ifTrue: [^#()].
	dims := self dimensoesDe: psa.
	dims = 0 ifTrue: [^#()].
	cb := (self bytesEm: psa tamanho: 8) uint32At: 5.
	saida := ByteArray new: 4.
	conta := (1 to: dims) collect: [:k | | lb ub |
		self limiteInferior: psa dimensao: k em: saida. lb := saida int32At: 1.
		self limiteSuperior: psa dimensao: k em: saida. ub := saida int32At: 1.
		(ub - lb + 1) max: 0].
	n := conta inject: 1 into: [:a :x | a * x].
	n = 0 ifTrue: [^dims = 2 ifTrue: [(1 to: conta first) collect: [:i | #()]] ifFalse: [#()]].
	tam := n * cb.
	saida := ByteArray new: 8.
	(self acessaArranjo: psa em: saida) < 0 ifTrue: [^ImperiumComErro sinaliza: 'não consegui ler o SAFEARRAY' hresult: 0].
	dados := saida uint64At: 1.
	b := ByteArray new: tam.
	[self copia: b desde: dados tamanho: tam] ensure: [self liberaArranjo: psa].
	le := [:i | vt = 12
		ifTrue: [self valorDaVariante: b posicao: i * cb dono: d]
		ifFalse: [self valorDoTipo: vt em: b posicao: i * cb dono: d]].
	dims = 2 ifTrue: [
		inf := conta first.
		res := ImperiumComTabela withAll: ((1 to: inf) collect: [:r | (1 to: (conta at: 2)) collect: [:c | le value: (r - 1) + ((c - 1) * inf)]]).
		^res].
	^ImperiumComTabela withAll: ((0 to: n - 1) collect: [:i | le value: i])! !

!ImperiumCom class methodsFor: 'variantes'!
bytesEm: endereco tamanho: n
	| b |
	b := ByteArray new: n.
	self copia: b desde: endereco tamanho: n.
	^b! !

!ImperiumCom class methodsFor: 'variantes'!
valorDeErro: scode
	"VT_ERROR: erro de célula do Excel vira o texto dele (#DIV/0!!); argumento ausente vira nil."
	| c |
	c := scode bitAnd: 16rFFFFFFFF.
	c = 16r80020004 ifTrue: [^nil].
	(c bitAnd: 16rFFFF0000) = 16r800A0000 ifTrue: [
		^({2000 -> '#NULL!!'. 2007 -> '#DIV/0!!'. 2015 -> '#VALUE!!'. 2023 -> '#REF!!'. 2029 -> '#NAME?'. 2036 -> '#NUM!!'. 2042 -> '#N/A'} asDictionary)
			at: (c bitAnd: 16rFFFF) ifAbsent: ['#ERRO ' , (c bitAnd: 16rFFFF) printString]].
	^'#ERRO ' , (self hex: c)! !

!ImperiumCom class methodsFor: 'variantes'!
diasDe: umDateAndTime
	"Data do COM (dias desde 30/12/1899, hora local) a partir dos campos locais da data (sem fuso)."
	| y m d a y2 m2 jdn |
	umDateAndTime dayMonthYearDo: [:dd :mm :yy | d := dd. m := mm. y := yy].
	a := 14 - m // 12.
	y2 := y + 4800 - a.
	m2 := m + (12 * a) - 3.
	jdn := d + ((153 * m2) + 2 // 5) + (365 * y2) + (y2 // 4) - (y2 // 100) + (y2 // 400) - 32045.
	^(jdn - 2415019) + ((umDateAndTime hour * 3600) + (umDateAndTime minute * 60) + umDateAndTime second / 86400.0)! !

!ImperiumCom class methodsFor: 'variantes'!
dataDe: dias
	"Data do COM (dias desde 30/12/1899) para DateAndTime local, pelos campos (sem fuso); se não der, devolve o número."
	^[ | jdn s a b c d e m y dia hh mm ss |
	  jdn := dias floor + 2415019.
	  s := ((dias - dias floor) * 86400) rounded.
	  s >= 86400 ifTrue: [jdn := jdn + 1. s := s - 86400].
	  a := jdn + 32044.
	  b := (4 * a) + 3 // 146097.
	  c := a - (146097 * b // 4).
	  d := (4 * c) + 3 // 1461.
	  e := c - (1461 * d // 4).
	  m := (5 * e) + 2 // 153.
	  dia := e - ((153 * m) + 2 // 5) + 1.
	  y := (100 * b) + d - 4800 + (m // 10).
	  m := m + 3 - (12 * (m // 10)).
	  hh := s // 3600. mm := s \\ 3600 // 60. ss := s \\ 60.
	  DateAndTime year: y month: m day: dia hour: hh minute: mm second: ss]
		on: Error do: [:x | dias]! !

!ImperiumCom class methodsFor: 'variantes'!
duplos: umaColecao
	"Arranjo de números reais (SAFEARRAY de VT_R8), como o AutoCAD pede para pontos: ImperiumCom duplos: #(0 0 0)."
	^ImperiumComArranjo elementos: umaColecao tipo: 5! !

!ImperiumCom class methodsFor: 'variantes'!
arranjo: umaColecao tipo: vt
	"Arranjo tipado de 1 dimensão: vt 5 (R8), 3 (I4), 2 (I2), 8 (texto), 11 (booleano), 12 (variante)."
	^ImperiumComArranjo elementos: umaColecao tipo: vt! !

!ImperiumCom class methodsFor: 'variantes'!
arranjoTipado: umArranjo
	"SAFEARRAY de 1 dimensão com elementos do tipo pedido (base 0)."
	| els vt cb limites psa saida hr dados b ok |
	els := umArranjo elementos asArray.
	vt := umArranjo tipo.
	vt = 12 ifTrue: [^self arranjoDe: els].
	cb := ({5 -> 8. 3 -> 4. 2 -> 2. 8 -> 8. 11 -> 2} asDictionary) at: vt ifAbsent: [^ImperiumComErro sinaliza: 'tipo de arranjo não suportado: ' , vt printString hresult: 0].
	limites := ByteArray new: 8.
	limites uint32At: 1 put: els size.
	limites int32At: 5 put: 0.
	psa := self criaArranjo: vt dimensoes: 1 limites: limites.
	psa = 0 ifTrue: [^ImperiumComErro sinaliza: 'não consegui criar o SAFEARRAY tipado' hresult: 0].
	els isEmpty ifTrue: [^psa].
	saida := ByteArray new: 8.
	hr := self acessaArranjo: psa em: saida.
	hr < 0 ifTrue: [self destroiArranjo: psa. ^self erro: hr em: 'SafeArrayAccessData'].
	dados := saida uint64At: 1.
	b := ByteArray new: els size * cb.
	ok := false.
	[els withIndexDo: [:x :i | | o |
		o := (i - 1) * cb + 1.
		vt = 5 ifTrue: [b doubleAt: o put: x asFloat].
		vt = 3 ifTrue: [b int32At: o put: x asInteger].
		vt = 2 ifTrue: [b int16At: o put: x asInteger].
		vt = 11 ifTrue: [b int16At: o put: (x == true ifTrue: [-1] ifFalse: [0])].
		vt = 8 ifTrue: [b uint64At: o put: (self bstrDe: x asString)]].
	 ok := true]
		ensure: [
			self copiaPara: dados de: b tamanho: b size.
			self liberaArranjo: psa.
			ok ifFalse: [self destroiArranjo: psa]].
	^psa! !

!ImperiumComArranjo class methodsFor: 'instance creation'!
elementos: umaColecao tipo: vt
	^self new setElementos: umaColecao tipo: vt! !

!ImperiumComArranjo methodsFor: 'acesso'!
setElementos: umaColecao tipo: vt
	elementos := umaColecao. tipo := vt! !

!ImperiumComArranjo methodsFor: 'acesso'!
elementos
	^elementos! !

!ImperiumComArranjo methodsFor: 'acesso'!
tipo
	^tipo! !

!ImperiumComArranjo methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'arranjo COM de '; print: elementos size; nextPutAll: ' (vt '; print: tipo; nextPut: $)! !

!ImperiumComTabela commentStamp: 'agC 25/Dec/2026' prior: 0!
Array que veio do COM (SAFEARRAY; Range.Value do Excel = Array de linhas). Funciona como Array (at:, size, collect:, = com Array), mas o printString é curto: dimensões, contagem e começo. O dado completo: at:, linhas, asArray.!

!ImperiumComTabela methodsFor: 'imperium'!
species
	^Array! !

!ImperiumComTabela methodsFor: 'imperium'!
linhas
	^self asArray! !

!ImperiumComTabela methodsFor: 'imperium'!
colunas
	"Número de colunas (2 dimensões) ou nil."
	^(self notEmpty and: [self first isArray]) ifTrue: [self first size] ifFalse: [nil]! !

!ImperiumComTabela methodsFor: 'imperium'!
contagem
	"Quantos valores ao todo."
	^self colunas ifNil: [self size] ifNotNil: [:c | c * self size]! !

!ImperiumComTabela methodsFor: 'imperium'!
printOn: aStream
	"Curto: até 12 valores sai inteiro; acima disso, dimensões, contagem e os primeiros valores."
	| c amostra |
	c := self colunas.
	self contagem <= 12 ifTrue: [^self asArray printOn: aStream].
	amostra := c isNil ifTrue: [self first: 6] ifFalse: [self first first: (c min: 6)].
	aStream nextPutAll: 'tabela '.
	c isNil
		ifTrue: [aStream print: self size; nextPutAll: ' valores: ']
		ifFalse: [aStream print: self size; nextPutAll: ' x '; print: c; nextPutAll: ' ('; print: self contagem; nextPutAll: ' valores), 1ª linha: '].
	aStream nextPutAll: ((amostra collect: [:x | x printString]) inject: '' into: [:a :x | a isEmpty ifTrue: [x] ifFalse: [a , ' ' , x]]).
	aStream nextPutAll: ' …'! !

!ImperiumComTabela methodsFor: 'imperium'!
printString
	| s |
	s := WriteStream on: (String new: 80).
	self printOn: s.
	^s contents! !

!ImperiumComCelula class methodsFor: 'instance creation'!
ponteiro: p dono: d geracao: g
	^self new setPonteiro: p dono: d geracao: g! !

!ImperiumComCelula methodsFor: 'acesso'!
setPonteiro: p dono: d geracao: g
	ponteiro := p. dono := d. geracao := g! !

!ImperiumComCelula methodsFor: 'acesso'!
ponteiro
	^ponteiro! !

!ImperiumComCelula methodsFor: 'acesso'!
dono
	^dono! !

!ImperiumComCelula methodsFor: 'acesso'!
geracao
	^geracao! !

!ImperiumComCelula methodsFor: 'acesso'!
zera
	ponteiro := nil! !

!ImperiumComCelula methodsFor: 'acesso'!
esquecer
	"Partida da imagem: o ponteiro é lixo; esquece sem Release."
	ponteiro := nil.
	dono := nil! !

!ImperiumComCelula methodsFor: 'acesso'!
soltar
	ImperiumCom solta: self! !

!ImperiumComCelula methodsFor: 'acesso'!
finalize
	"Procurador coletado: Release (uma vez só)."
	ponteiro ifNotNil: [[ImperiumCom solta: self] on: Error do: [:e | nil]]! !

!ImperiumComCelula methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'célula COM '.
	ponteiro ifNil: [aStream nextPutAll: '(solta)'] ifNotNil: [aStream nextPutAll: (ImperiumCom hex: ponteiro)]! !

!ImperiumComObjeto class methodsFor: 'instance creation'!
celula: c dono: d
	^self basicNew impCelula: c dono: d! !

!ImperiumComObjeto methodsFor: 'imperium'!
impCelula: c dono: d
	celula := c. dono := d! !

!ImperiumComObjeto methodsFor: 'imperium'!
impCelula
	^celula! !

!ImperiumComObjeto methodsFor: 'imperium'!
impDono
	^dono! !

!ImperiumComObjeto methodsFor: 'imperium'!
impPonteiro
	| p |
	p := celula ponteiro.
	p ifNil: [^ImperiumComErro sinaliza: 'objeto COM já foi solto (ou o programa foi fechado): ' , (tipo ifNil: ['IDispatch']) hresult: 0].
	^p! !

!ImperiumComObjeto methodsFor: 'imperium'!
impSolto
	^celula ponteiro isNil! !

!ImperiumComObjeto methodsFor: 'imperium'!
impId: nome
	ids ifNil: [ids := Dictionary new].
	^ids at: nome ifAbsent: [ids at: nome put: (ImperiumCom idsDe: self impPonteiro nomes: {nome}) first]! !

!ImperiumComObjeto methodsFor: 'imperium'!
impTipo
	"Nome do tipo COM (ex.: _Workbook, Range)."
	tipo ifNil: [tipo := [ImperiumCom nomeDoTipo: self impPonteiro] on: Error do: [:e | 'IDispatch']].
	^tipo! !

!ImperiumComObjeto methodsFor: 'imperium'!
isImpComObjeto
	^true! !

!ImperiumComObjeto methodsFor: 'imperium'!
impInvoca: nome flags: f args: args
	^ImperiumCom invoca: self impPonteiro id: (self impId: nome) flags: f posicionais: args nomeados: #() dono: dono nome: nome! !

!ImperiumComObjeto methodsFor: 'imperium'!
impPoeOuChama: nome com: v
	"1 argumento: o ITypeInfo diz se o membro se grava (propriedade: grava) ou não (método ou propriedade com parâmetro: chama com o argumento).
	 Objeto sem informação de tipo: tenta gravar e, se o membro não se grava assim, chama (e lembra disso para este objeto).
	 O Excel responde 0x800A03EC tanto para 'não se grava' quanto para valor recusado: aí tenta a chamada e, se ela também falhar, conta os dois erros."
	| erro erro2 r ambiguo id bits |
	id := self impId: nome.
	membros ifNil: [membros := ([ImperiumCom invocacoesDe: self impPonteiro] on: Error do: [:e | nil]) ifNil: [#semTipo]].
	bits := membros == #semTipo ifTrue: [nil] ifFalse: [membros at: id ifAbsent: [nil]].
	bits ifNotNil: [
		(bits bitAnd: 12) = 0 ifTrue: [^self impInvoca: nome flags: 3 args: {v}].
		ImperiumCom invoca: self impPonteiro id: id flags: ((bits bitAnd: 4) = 0 ifTrue: [8] ifFalse: [4])
			posicionais: #() nomeados: {-3 -> v} dono: dono nome: nome.
		^self].
	(fixos notNil and: [fixos includes: nome]) ifTrue: [^self impInvoca: nome flags: 3 args: {v}].
	erro := nil.
	[ImperiumCom invoca: self impPonteiro id: (self impId: nome) flags: 4 posicionais: #() nomeados: {-3 -> v} dono: dono nome: nome]
		on: ImperiumComErro do: [:e | erro := e].
	erro isNil ifTrue: [^self].
	ambiguo := ((erro hresult ifNil: [0]) bitAnd: 16rFFFFFFFF) = 16r800A03EC.
	((ImperiumCom faltaDePut: erro hresult) or: [ambiguo]) ifFalse: [^ImperiumComErro sinaliza: erro messageText hresult: erro hresult].
	erro2 := nil.
	r := [self impInvoca: nome flags: 3 args: {v}] on: ImperiumComErro do: [:e | erro2 := e. nil].
	erro2 isNil ifTrue: [
		fixos ifNil: [fixos := Set new].
		fixos add: nome.
		^r].
	ambiguo ifFalse: [^ImperiumComErro sinaliza: erro2 messageText hresult: erro2 hresult].
	^ImperiumComErro sinaliza: erro2 messageText , '; gravar ' , nome , ' também falhou: ' , erro messageText hresult: erro2 hresult! !

!ImperiumComObjeto methodsFor: 'imperium'!
doesNotUnderstand: aMessage
	"Mensagem desconhecida vira chamada COM: unária = propriedade ou método; 1 argumento = grava, ou chama se não se grava; 2 ou mais = chama."
	| sel nome args |
	sel := aMessage selector.
	(sel numArgs = 0 and: [(sel beginsWith: 'is') and: [Object canUnderstand: sel]]) ifTrue: [^false].
	sel first isLetter ifFalse: [^ImperiumComErro sinaliza: 'objeto COM não tem o operador ' , sel hresult: 0].
	args := aMessage arguments.
	nome := sel numArgs = 0 ifTrue: [sel asString] ifFalse: [(sel copyUpTo: $:) asString].
	args size = 1 ifTrue: [^self impPoeOuChama: nome com: args first].
	^self impInvoca: nome flags: 3 args: args! !

!ImperiumComObjeto methodsFor: 'com'!
ler: nome
	^self impInvoca: nome flags: 2 args: #()! !

!ImperiumComObjeto methodsFor: 'com'!
ler: nome com: args
	^self impInvoca: nome flags: 2 args: args! !

!ImperiumComObjeto methodsFor: 'com'!
gravar: nome valor: v
	ImperiumCom invoca: self impPonteiro id: (self impId: nome) flags: 4 posicionais: #() nomeados: {-3 -> v} dono: dono nome: nome.
	^v! !

!ImperiumComObjeto methodsFor: 'com'!
chamar: nome
	^self impInvoca: nome flags: 3 args: #()! !

!ImperiumComObjeto methodsFor: 'com'!
chamar: nome com: args
	^self impInvoca: nome flags: 3 args: args asArray! !

!ImperiumComObjeto methodsFor: 'com'!
chamar: nome com: args nomeados: kw
	"kw: Dictionary nome do argumento -> valor."
	| nomes dispids nom |
	nomes := OrderedCollection with: nome.
	kw keysDo: [:k | nomes add: k asString].
	dispids := ImperiumCom idsDe: self impPonteiro nomes: nomes asArray.
	nom := (2 to: nomes size) collect: [:i | (dispids at: i) -> (kw at: (nomes at: i) ifAbsent: [kw at: (nomes at: i) asSymbol])].
	^ImperiumCom invoca: self impPonteiro id: dispids first flags: 3 posicionais: args asArray nomeados: nom asArray dono: dono nome: nome! !

!ImperiumComObjeto methodsFor: 'com'!
item: k
	^self impInvoca: 'Item' flags: 3 args: {k}! !

!ImperiumComObjeto methodsFor: 'com'!
item: k put: v
	ImperiumCom invoca: self impPonteiro id: (self impId: 'Item') flags: 4 posicionais: {k} nomeados: {-3 -> v} dono: dono nome: 'Item'.
	^v! !

!ImperiumComObjeto methodsFor: 'com'!
valor
	"Propriedade padrão (DISPID 0)."
	^ImperiumCom invoca: self impPonteiro id: 0 flags: 3 posicionais: #() nomeados: #() dono: dono nome: '(valor padrão)'! !

!ImperiumComObjeto methodsFor: 'com'!
itens
	"Itens de uma coleção COM, pelo enumerador (_NewEnum / IEnumVARIANT): serve para coleção que começa em 1 (Office) e em 0 (AutoCAD).
	 Sem enumerador: Item 1 a Count. Answer uma ImperiumComTabela (printString curto)."
	^ImperiumComTabela withAll: (([ImperiumCom itensDe: self impPonteiro dono: dono] on: ImperiumComErro do: [:e | nil])
		ifNil: [(1 to: (self ler: 'Count')) collect: [:i | self item: i]])! !

!ImperiumComObjeto methodsFor: 'com'!
do: umBloco
	"Percorre os itens da coleção COM (pelo enumerador)."
	self itens do: umBloco! !

!ImperiumComObjeto methodsFor: 'com'!
soltar
	"Release já (uma vez só); depois disto o procurador recusa mensagens."
	celula soltar! !

!ImperiumComObjeto methodsFor: 'smalltalk'!
class
	<primitive: 111>
	^ImperiumComObjeto! !

!ImperiumComObjeto methodsFor: 'smalltalk'!
= outro
	^self == outro! !

!ImperiumComObjeto methodsFor: 'smalltalk'!
hash
	^self identityHash! !

!ImperiumComObjeto methodsFor: 'smalltalk'!
yourself
	^self! !

!ImperiumComObjeto methodsFor: 'smalltalk'!
isLiteral
	^false! !

!ImperiumComObjeto methodsFor: 'smalltalk'!
printOn: aStream
	aStream nextPutAll: 'com '.
	celula ponteiro isNil
		ifTrue: [aStream nextPutAll: (tipo ifNil: ['IDispatch']); nextPutAll: ' (solto)']
		ifFalse: [aStream nextPutAll: self impTipo; space; nextPutAll: (ImperiumCom hex: celula ponteiro)].
	dono ifNotNil: [aStream nextPutAll: ' de '; nextPutAll: dono progid asString]! !

!ImperiumComObjeto methodsFor: 'smalltalk'!
printString
	| s |
	s := WriteStream on: (String new: 64).
	self printOn: s.
	^s contents! !

!ImperiumComObjeto methodsFor: 'smalltalk'!
printStringLimitedTo: n
	| t |
	t := self printString.
	^t size > n ifTrue: [t copyFrom: 1 to: n] ifFalse: [t]! !

!ImperiumComObjeto methodsFor: 'smalltalk'!
displayString
	^self printString! !

!ImperiumComObjeto methodsFor: 'smalltalk'!
asString
	^self printString! !

!ImperiumComErro class methodsFor: 'sinal'!
sinaliza: texto hresult: hr
	^self new hresult: hr; signal: texto! !

!ImperiumComErro methodsFor: 'acesso'!
hresult
	^hresult! !

!ImperiumComErro methodsFor: 'acesso'!
hresult: n
	hresult := n! !

!ImperiumPrograma class methodsFor: 'abrir'!
abrir: progid
	"Instância própria e nova (CoCreateInstance, servidor local), invisível. Ex.: ImperiumPrograma abrir: 'Excel.Application'."
	| info exe antes prog t0 ptr app pid novos ms h |
	ImperiumCom inicia.
	info := self registrado: progid.
	(info at: 'registrado') ifFalse: [^ImperiumComErro sinaliza: progid , ' não está registrado no Windows' hresult: 0].
	(info at: 'servidor' ifAbsent: ['']) = 'LocalServer32' ifFalse: [
		^ImperiumComErro sinaliza: progid , ' não é um programa em processo próprio (LocalServer32); o Imperium não o abre' hresult: 0].
	exe := self nomeDoArquivo: (info at: 'executavel').
	antes := ImperiumCom pidsDe: exe.
	((self instanciaUnica: progid) and: [antes notEmpty]) ifTrue: [
		^ImperiumComErro sinaliza: progid , ' já está aberto (pid ' , antes first printString ,
			'); ele reaproveita a instância aberta (instância única ou anexável) e o Imperium não se liga a instância aberta: nada foi tocado' hresult: 0].
	prog := self new.
	t0 := Time millisecondClockValue.
	ptr := ImperiumCom criaInstancia: (ImperiumCom clsidDe: progid) contexto: 4.
	app := ImperiumCom objeto: ptr dono: prog.
	ms := Time millisecondClockValue - t0.
	pid := self pidDaJanela: app.
	novos := (ImperiumCom pidsDe: exe) reject: [:p | antes includes: p].
	(pid isNil and: [novos size = 1]) ifTrue: [pid := novos first].
	(pid isNil or: [antes includes: pid]) ifTrue: [
		ImperiumCom soltaDoDono: prog.
		^ImperiumComErro sinaliza: 'não consegui confirmar que a instância de ' , progid , ' é nova (pids novos: ' , novos printString , '); nada foi fechado' hresult: 0].
	h := ImperiumWin32 abreProcesso: 16r101001 herda: 0 pid: pid.
	prog setAplicacao: app pid: pid progid: progid ms: ms processo: (h = 0 ifTrue: [nil] ifFalse: [h]) executavel: exe.
	ImperiumCom anota: prog.
	prog configura.
	^prog! !

!ImperiumPrograma class methodsFor: 'abrir'!
registrado: progid
	"Só lê o registro do Windows (CLSIDFromProgID e a chave do servidor; não abre nada): registrado, clsid, servidor, executavel, executavel_existe."
	| d g texto linha exe |
	d := Dictionary new.
	d at: 'progid' put: progid; at: 'registrado' put: false.
	g := ImperiumCom clsidDe: progid.
	g ifNil: [^d].
	texto := ImperiumCom textoDoGuid: g.
	d at: 'registrado' put: true; at: 'clsid' put: texto.
	#('LocalServer32' 'InprocServer32') do: [:chave |
		linha := ImperiumCom leRegistroClasses: 'CLSID\' , texto , '\' , chave.
		(linha notNil and: [linha notEmpty]) ifTrue: [
			exe := self executavelDe: linha.
			d at: 'servidor' put: chave; at: 'executavel' put: exe;
				at: 'executavel_existe' put: ([exe asFileEntry exists] on: Error do: [:e | false]).
			^d]].
	^d! !

!ImperiumPrograma class methodsFor: 'planilha'!
lerPlanilha: alvo
	"Fonte 'planilha' da linguagem: alvo = 'C:\x.xlsx' ou 'C:\x.xlsx|Aba'. Answer a matriz (Array de linhas; 1ª linha = nomes das colunas).
	 .xlsx e .xlsm: lê direto do arquivo, sem Excel e sem gravar nada (ImperiumPlanilha, ~0,2 s; desde 28/12/2026).
	 Excel próprio e invisível, só leitura e fechado sem salvar, só quando a leitura direta não serve: .xls, família planilha fora da imagem,
	 arquivo que ela não lê ou fórmula sem valor guardado (planilha gravada sem passar pelo Excel)."
	| i caminho aba m |
	i := alvo indexOf: $|.
	caminho := (i = 0 ifTrue: [alvo] ifFalse: [alvo copyFrom: 1 to: i - 1]) withBlanksTrimmed.
	aba := i = 0 ifTrue: [nil] ifFalse: [(alvo copyFrom: i + 1 to: alvo size) withBlanksTrimmed].
	caminho asFileEntry exists ifFalse: [^ImperiumComErro sinaliza: 'essa planilha não existe: ' , caminho hresult: 0].
	m := self lerPlanilhaDireto: caminho aba: aba.
	m notNil ifTrue: [^m].
	^self lerPlanilhaPeloExcel: caminho aba: aba! !

!ImperiumPrograma class methodsFor: 'planilha'!
lerPlanilhaDireto: caminho aba: aba
	"A área usada da aba (a primeira, se aba = nil), lida do XML sem Excel; nil = não serve, vai pelo Excel."
	| cls nome p a dim semValor l1 l2 c1 c2 |
	cls := Smalltalk at: #ImperiumPlanilha ifAbsent: [^nil].
	nome := caminho asLowercase.
	((nome endsWith: '.xlsx') or: [nome endsWith: '.xlsm']) ifFalse: [^nil].
	^[p := cls em: caminho.
	  a := p aba: (aba ifNil: [1]).
	  semValor := false. l2 := 0. c2 := 0.
	  a linhas do: [:l | (a celulasDaLinha: l) do: [:c |
		(c formula notNil and: [c valor isNil]) ifTrue: [semValor := true].
		c valor notNil ifTrue: [
			l1 := l1 isNil ifTrue: [l] ifFalse: [l1 min: l]. l2 := l2 max: l.
			c1 := c1 isNil ifTrue: [c coluna] ifFalse: [c1 min: c coluna]. c2 := c2 max: c coluna]]].
	  semValor
		ifTrue: [nil]
		ifFalse: [
			dim := p dimensaoDa: a nome.
			(dim isEmpty and: [l1 notNil]) ifTrue: [
				dim := (ImperiumEndereco letra: c1) , l1 printString , ':' , (ImperiumEndereco letra: c2) , l2 printString].
			dim isEmpty
				ifTrue: [#()]
				ifFalse: [Array withAll: ((a valores: dim) collect: [:linha | Array withAll: linha])]]]
		on: Error do: [:e | e return: nil]! !

!ImperiumPrograma class methodsFor: 'planilha'!
lerPlanilhaPeloExcel: caminho aba: aba
	"Excel próprio e invisível, pasta aberta SÓ LEITURA, área usada numa chamada, fechada sem salvar e instância encerrada."
	| xl wb ws rg v v2 |
	xl := self abrir: 'Excel.Application'.
	^[wb := xl Workbooks chamar: 'Open' com: #() nomeados: (Dictionary new
			at: 'Filename' put: caminho; at: 'ReadOnly' put: true; at: 'UpdateLinks' put: 0; yourself).
	  ws := aba isNil ifTrue: [wb Worksheets: 1] ifFalse: [wb Worksheets: aba].
	  "Value traz data como data, mas célula com formato de moeda vem como Currency do COM (4 casas: 2780,3050147 -> 2780,305);
	   Value2 traz o número inteiro. Número sai do Value2; data, texto e vazio, do Value (28/12/2026)."
	  rg := ws UsedRange.
	  v := rg Value.
	  v2 := rg Value2.
	  wb Close: false.
	  (v isKindOf: Array)
		ifTrue: [Array withAll: ((1 to: v size) collect: [:i | | l l2 |
			l := v at: i. l2 := v2 at: i.
			(l isKindOf: Array)
				ifTrue: [Array withAll: ((1 to: l size) collect: [:j | self celula: (l at: j) ou: (l2 at: j)])]
				ifFalse: [{self celula: l ou: l2}]])]
		ifFalse: [{{self celula: v ou: v2}}]]
		ensure: [xl fechar]! !

!ImperiumPrograma class methodsFor: 'planilha'!
celula: valor ou: valor2
	"Valor de uma célula lida pelo Excel: o número do Value2 quando o Value também é número (moeda sem o corte em 4 casas), senão o Value."
	^ ((valor isKindOf: Number) and: [valor2 isKindOf: Number]) ifTrue: [valor2] ifFalse: [valor]! !

!ImperiumPrograma class methodsFor: 'planilha'!
registraFontePlanilha
	"Cadastra a fonte 'planilha' na linguagem de texto simples, se ela estiver na imagem (o carrega.st chama isto):
	 da planilha ""C:\x.xlsx"", onde valor > 10      /      fonte: planilha ""C:\x.xlsx|Planilha1"""
	| L |
	L := Smalltalk at: #ImperiumLinguagem ifAbsent: [^nil].
	^L registraFonte: 'planilha'
		bloco: [:alvo | ImperiumPrograma lerPlanilha: alvo]
		colunas: nil
		explica: 'planilha do Excel (.xlsx/.xlsm lida direto do arquivo, sem Excel; .xls ou fórmula sem valor guardado: Excel próprio, só leitura, fechado sem salvar; 1ª linha = nomes das colunas; "arquivo|aba" escolhe a aba)'! !

!ImperiumPrograma class methodsFor: 'auxiliares'!
instanciaUnica: progid
	"Programas que reaproveitam a instância aberta (PowerPoint, Project) ou podem se anexar a ela (AutoCAD): já abertos = recusa, antes de qualquer chamada COM."
	^#('powerpoint.' 'msproject.' 'autocad.') anySatisfy: [:p | progid asLowercase beginsWith: p]! !

!ImperiumPrograma class methodsFor: 'auxiliares'!
nomeDoArquivo: caminho
	| i |
	i := caminho asString findLast: [:c | c = $\ or: [c = $/]].
	^caminho asString copyFrom: i + 1 to: caminho size! !

!ImperiumPrograma class methodsFor: 'auxiliares'!
executavelDe: linha
	"Caminho do executável na linha do LocalServer32 (com ou sem aspas, com ou sem argumentos)."
	| t i |
	t := linha withBlanksTrimmed.
	(t beginsWith: '"') ifTrue: [
		i := t indexOf: $" startingAt: 2 ifAbsent: [t size + 1].
		^t copyFrom: 2 to: i - 1].
	i := t asLowercase indexOfSubCollection: '.exe' startingAt: 1 ifAbsent: [0].
	i > 0 ifTrue: [^t copyFrom: 1 to: i + 3].
	^t copyUpTo: $ ! !

!ImperiumPrograma class methodsFor: 'auxiliares'!
pidDaJanela: app
	"Pid pela janela principal (Hwnd do Excel, HWND do PowerPoint); nil se o programa não informa."
	| hw saida p |
	hw := [app ler: 'Hwnd'] on: Error do: [:e | nil].
	(hw isInteger and: [hw ~= 0]) ifFalse: [^nil].
	saida := ByteArray new: 4.
	ImperiumCom processoDaJanela: hw em: saida.
	p := saida uint32At: 1.
	^p = 0 ifTrue: [nil] ifFalse: [p]! !

!ImperiumPrograma methodsFor: 'initialization'!
setAplicacao: a pid: p progid: g ms: ms processo: h executavel: e
	aplicacao := a. pid := p. progid := g. abertoEmMs := ms. processo := h. executavel := e! !

!ImperiumPrograma methodsFor: 'initialization'!
configura
	"Invisível e sem caixas de alerta. O PowerPoint recusa Visible = False: não se força (a apresentação nasce com WithWindow = 0)."
	(progid asLowercase beginsWith: 'powerpoint.')
		ifTrue: [[aplicacao gravar: 'DisplayAlerts' valor: 1] on: Error do: [:e | nil]]
		ifFalse: [
			[aplicacao gravar: 'Visible' valor: false] on: Error do: [:e | nil].
			[aplicacao gravar: 'DisplayAlerts' valor: false] on: Error do: [:e | nil]]! !

!ImperiumPrograma methodsFor: 'initialization'!
esquecer
	"Partida da imagem: a instância e o handle não existem mais."
	aplicacao := nil.
	processo := nil! !

!ImperiumPrograma methodsFor: 'acesso'!
aplicacao
	^aplicacao! !

!ImperiumPrograma methodsFor: 'acesso'!
pid
	^pid! !

!ImperiumPrograma methodsFor: 'acesso'!
progid
	^progid! !

!ImperiumPrograma methodsFor: 'acesso'!
executavel
	^executavel! !

!ImperiumPrograma methodsFor: 'acesso'!
compartilhada
	"Sempre false: instância que não se prova nova é recusada (nunca se usa a do usuário)."
	^false! !

!ImperiumPrograma methodsFor: 'acesso'!
abertoEmMs
	^abertoEmMs! !

!ImperiumPrograma methodsFor: 'acesso'!
fechamento
	^fechamento! !

!ImperiumPrograma methodsFor: 'acesso'!
vivo
	^pid notNil and: [ImperiumWin32 vivo: pid]! !

!ImperiumPrograma methodsFor: 'acesso'!
aberto
	^aplicacao notNil! !

!ImperiumPrograma methodsFor: 'fechar'!
fechar
	"Fecha sem salvar, Quit, solta as referências e confere pelo pid. Answer o relato: pid saiu forcado compartilhada fechados ms problemas vivoDepois."
	| t0 fechados problemas saiu forcado fim |
	aplicacao ifNil: [^fechamento].
	t0 := Time millisecondClockValue.
	fechados := 0.
	problemas := OrderedCollection new.
	{{'Workbooks'. false}. {'Documents'. 0}. {'Presentations'. nil}} do: [:par | | col todos |
		col := [aplicacao ler: par first] on: Error do: [:e | nil].
		col ifNotNil: [
			"pelo enumerador: vale para coleção que começa em 1 (Office) e em 0 (AutoCAD)"
			todos := [col itens] on: Error do: [:e | problemas add: par first , ': ' , e messageText asString. #()].
			todos reverseDo: [:it |
				[par last isNil ifTrue: [it chamar: 'Close'] ifFalse: [it chamar: 'Close' com: {par last}].
				 fechados := fechados + 1]
					on: Error do: [:e | problemas add: par first , ': ' , e messageText asString].
				[it soltar] on: Error do: [:e | nil]].
			col soltar]].
	(progid asLowercase beginsWith: 'msproject.') ifTrue: [
		[aplicacao chamar: 'FileCloseAll' com: #(0)] on: Error do: [:e | problemas add: 'FileCloseAll: ' , e messageText asString]].
	[aplicacao chamar: 'Quit'] on: Error do: [:e |
		[aplicacao chamar: 'Quit' com: #(0)] on: Error do: [:e2 | problemas add: 'Quit: ' , e messageText asString]].
	ImperiumCom soltaDoDono: self.
	aplicacao := nil.
	fim := Time millisecondClockValue + 15000.
	[processo notNil and: [(ImperiumWin32 espera: processo ms: 0) = 258 and: [Time millisecondClockValue < fim]]]
		whileTrue: [ImperiumCom pausa: 50].
	saiu := processo isNil or: [(ImperiumWin32 espera: processo ms: 0) ~= 258].
	forcado := false.
	saiu ifFalse: [
		"Só o processo que este objeto abriu, pelo handle tomado na abertura."
		ImperiumWin32 terminaProcesso: processo codigo: 1.
		forcado := true.
		fim := Time millisecondClockValue + 5000.
		[(ImperiumWin32 espera: processo ms: 0) = 258 and: [Time millisecondClockValue < fim]] whileTrue: [ImperiumCom pausa: 50].
		saiu := (ImperiumWin32 espera: processo ms: 0) ~= 258].
	processo ifNotNil: [ImperiumWin32 fecha: processo. processo := nil].
	ImperiumCom esquece: self.
	fechamento := Dictionary new
		at: 'pid' put: pid; at: 'saiu' put: saiu; at: 'forcado' put: forcado; at: 'compartilhada' put: false;
		at: 'fechados' put: fechados; at: 'ms' put: Time millisecondClockValue - t0;
		at: 'problemas' put: problemas asArray; at: 'vivoDepois' put: (ImperiumWin32 vivo: pid);
		yourself.
	^fechamento! !

!ImperiumPrograma methodsFor: 'mensagens'!
doesNotUnderstand: aMessage
	aplicacao ifNil: [^ImperiumComErro sinaliza: progid asString , ' já foi fechado' hresult: 0].
	^aplicacao doesNotUnderstand: aMessage! !

!ImperiumPrograma methodsFor: 'mensagens'!
ler: nome
	^self aplicacaoAberta ler: nome! !

!ImperiumPrograma methodsFor: 'mensagens'!
gravar: nome valor: v
	^self aplicacaoAberta gravar: nome valor: v! !

!ImperiumPrograma methodsFor: 'mensagens'!
chamar: nome
	^self aplicacaoAberta chamar: nome! !

!ImperiumPrograma methodsFor: 'mensagens'!
chamar: nome com: args
	^self aplicacaoAberta chamar: nome com: args! !

!ImperiumPrograma methodsFor: 'mensagens'!
chamar: nome com: args nomeados: kw
	^self aplicacaoAberta chamar: nome com: args nomeados: kw! !

!ImperiumPrograma methodsFor: 'mensagens'!
aplicacaoAberta
	aplicacao ifNil: [^ImperiumComErro sinaliza: progid asString , ' já foi fechado' hresult: 0].
	^aplicacao! !

!ImperiumPrograma methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: progid asString; nextPutAll: ' pid '; print: pid.
	aplicacao ifNil: [aStream nextPutAll: ' (fechado)']! !

!ImperiumConexaoLinhas class methodsFor: 'instance creation'!
porta: n
	^self porta: n erro: ImperiumRevitErro! !

!ImperiumConexaoLinhas class methodsFor: 'instance creation'!
porta: n erro: umaClasse
	^self new classeDeErro: umaClasse; conecta: n; yourself! !

!ImperiumConexaoLinhas methodsFor: 'conexão'!
classeDeErro: umaClasse
	classeDeErro := umaClasse! !

!ImperiumConexaoLinhas methodsFor: 'conexão'!
conecta: n
	Socket initializeNetwork.
	buffer := ''.
	bloco := String new: 65536.
	socket := Socket newTCP.
	[socket connectTo: #[127 0 0 1] port: n waitForConnectionFor: 3]
		on: Error do: [:e | self fecha. ^classeDeErro signal: 'nada respondeu em 127.0.0.1:' , n printString]! !

!ImperiumConexaoLinhas methodsFor: 'conexão'!
conectado
	^[socket notNil and: [socket isConnected]] on: Error do: [:e | false]! !

!ImperiumConexaoLinhas methodsFor: 'conexão'!
fecha
	"Se o fechamento ordenado falhar, destruir o soquete assim mesmo (destroy nao faz nada em soquete ja destruido)."
	socket ifNotNil: [[socket closeAndDestroy: 1] on: Error do: [:e | [socket destroy] on: Error do: [:e2 | nil]]].
	socket := nil! !

!ImperiumConexaoLinhas methodsFor: 'conexão'!
envia: umaLinha
	"umaLinha é ASCII (o JSON sai com \uXXXX); a quebra de linha é posta aqui."
	[socket sendData: umaLinha , (String with: Character lf)]
		on: Error do: [:e | self fecha. ^classeDeErro signal: 'a conexão caiu ao enviar: ' , e messageText asString]! !

!ImperiumConexaoLinhas methodsFor: 'conexão'!
recebeLinha: segundos
	"Lê até a quebra de linha, esperando no máximo segundos."
	| partes n fim pos |
	partes := WriteStream on: (String new: 256).
	fim := Time millisecondClockValue + (segundos * 1000).
	[pos := buffer indexOf: Character lf.
	pos > 0 ifTrue: [
		partes nextPutAll: (buffer copyFrom: 1 to: pos - 1).
		buffer := buffer copyFrom: pos + 1 to: buffer size.
		^partes contents].
	partes nextPutAll: buffer.
	buffer := ''.
	Time millisecondClockValue > fim ifTrue: [
		self fecha.
		^classeDeErro signal: 'tempo esgotado: sem resposta em ' , segundos printString , ' s'].
	self conectado ifFalse: [
		self fecha.
		^classeDeErro signal: 'a conexão caiu antes da resposta'].
	n := [socket receiveDataTimeout: 1 into: bloco] on: Error do: [:e | 0].
	n > 0 ifTrue: [buffer := bloco copyFrom: 1 to: n]] repeat! !

!ImperiumRevit class methodsFor: 'acesso'!
portas
	^47101 to: 47106! !

!ImperiumRevit class methodsFor: 'acesso'!
padrao
	Padrao ifNil: [Padrao := self new descobre].
	^Padrao! !

!ImperiumRevit class methodsFor: 'acesso'!
porta: n
	"Fixa a porta (outra instância do Revit)."
	Padrao := self new porta: n! !

!ImperiumRevit class methodsFor: 'acesso'!
esquecer
	Padrao := nil! !

!ImperiumRevit class methodsFor: 'atalhos'!
responde
	"true se algum RevitBridge responde ao ping agora; nunca dá erro e nunca abre o Revit."
	Padrao := nil.
	^[self padrao. true] on: ImperiumRevitErro do: [:e | false]! !

!ImperiumRevit class methodsFor: 'atalhos'!
estado
	^self padrao estado! !

!ImperiumRevit class methodsFor: 'atalhos'!
consultar: codigo
	^self padrao consultar: codigo! !

!ImperiumRevit class methodsFor: 'atalhos'!
executar: codigo
	^self padrao executar: codigo! !

!ImperiumRevit class methodsFor: 'atalhos'!
ensaiar: codigo
	^self padrao ensaiar: codigo! !

!ImperiumRevit methodsFor: 'acesso'!
porta
	^porta! !

!ImperiumRevit methodsFor: 'acesso'!
porta: n
	porta := n! !

!ImperiumRevit methodsFor: 'acesso'!
limite: segundos
	limite := segundos! !

!ImperiumRevit methodsFor: 'acesso'!
limite
	^limite ifNil: [600]! !

!ImperiumRevit methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'RevitBridge em 127.0.0.1:'; print: porta! !

!ImperiumRevit methodsFor: 'conexão'!
foraDoAr
	^ImperiumRevitErro signal: 'RevitBridge fora do ar: nenhuma porta de 47101 a 47106 respondeu ao ping (o Revit está fechado ou o complemento não carregou). O Imperium não abre o Revit: abra-o pela receita do LEIA-ME e tente de novo.'! !

!ImperiumRevit methodsFor: 'conexão'!
descobre
	"Só pinga porta que está escutando: porta local fechada leva ~2 s para recusar no Windows (eram 12 s com o Revit fechado). Sem netstat, a varredura antiga."
	| vivas |
	vivas := self class portasEscutando.
	vivas ifNil: [vivas := self class portas].
	vivas do: [:p | (self pingEm: p) ifTrue: [porta := p. ^self]].
	^self foraDoAr! !

!ImperiumRevit class methodsFor: 'acesso'!
portasEscutando
	"As portas de 'portas' que têm alguém escutando agora (netstat, ~40 ms); #() sem Revit aberto; nil se não deu para saber.
	 Escutando = endereço remoto 0.0.0.0:0, o que não depende do idioma do Windows."
	| r vivas |
	(ImperiumCom pidsDe: 'REVIT.EXE') isEmpty ifTrue: [^#()].
	r := [(ImperiumProcesso programa: 'netstat.exe' argumentos: #('-an' '-p' 'TCP')) executa] on: Error do: [:e | ^nil].
	r ok ifFalse: [^nil].
	vivas := Set new.
	r saida lines do: [:l | | t |
		t := l substrings.
		(t size >= 3 and: [(t at: 3) = '0.0.0.0:0']) ifTrue: [
			self portas do: [:p | ((t at: 2) = ('127.0.0.1:' , p printString) or: [(t at: 2) = ('0.0.0.0:' , p printString)]) ifTrue: [vivas add: p]]]].
	^self portas select: [:p | vivas includes: p]! !

!ImperiumRevit methodsFor: 'conexão'!
pingEm: p
	| c r |
	c := [ImperiumConexaoLinhas porta: p erro: ImperiumRevitErro] on: Error do: [:e | nil].
	c ifNil: [^false].
	^[[c envia: '{"cmd":"ping","timeout":5}'.
		r := c recebeLinha: 5.
		(r includesSubString: '"ok"') and: [r includesSubString: 'true']]
			on: Error do: [:e | false]] ensure: [c fecha]! !

!ImperiumRevit methodsFor: 'conexão'!
comando: cmd pares: umArray
	"Um pedido ao bridge; answer o Dictionary da resposta ou ImperiumRevitErro."
	| d c linha r |
	d := Dictionary new.
	d at: 'cmd' put: cmd; at: 'timeout' put: self limite.
	1 to: umArray size by: 2 do: [:i | d at: (umArray at: i) put: (umArray at: i + 1)].
	c := [ImperiumConexaoLinhas porta: porta erro: ImperiumRevitErro] on: Error do: [:e | nil].
	c ifNil: [
		self descobre.
		c := [ImperiumConexaoLinhas porta: porta erro: ImperiumRevitErro] on: Error do: [:e | self foraDoAr]].
	[c envia: (ImperiumPython json: d).
	linha := c recebeLinha: self limite + 30] ensure: [c fecha].
	r := (ImperiumJson ler: (ImperiumWin32 textoDeUtf8: linha asByteArray)) dado.
	(r at: 'ok' ifAbsent: [false]) == true ifFalse: [ | msg diag |
		msg := (r at: 'error' ifAbsent: ['erro sem descrição']) asString.
		diag := r at: 'diagnostics' ifAbsent: [nil].
		(diag notNil and: [diag notEmpty]) ifTrue: [msg := msg , ' | ' , diag first asString].
		(r at: 'rolled_back' ifAbsent: [false]) == true ifTrue: [msg := msg , ' (transação desfeita)'].
		^ImperiumRevitErro signal: 'Revit: ' , msg].
	^r! !

!ImperiumRevit methodsFor: 'comandos'!
responde
	^porta notNil and: [self pingEm: porta]! !

!ImperiumRevit methodsFor: 'comandos'!
versao
	"Versão e build do Revit e o documento ativo, numa linha (o ping do bridge é respondido pela thread do servidor e não traz a versão)."
	^(self consultar: 'app.VersionNumber + " " + app.VersionBuild + (doc == null ? "" : " | doc " + doc.Title)') asString! !

!ImperiumRevit methodsFor: 'comandos'!
novoProjeto: caminhoRvt modelo: caminhoRte
	"Projeto novo a partir de um template (.rte), gravado em caminhoRvt (arquivo novo) e ativado. Nunca use caminho de arquivo que já existe."
	caminhoRvt asFileEntry exists ifTrue: [^ImperiumRevitErro signal: 'recusado: ' , caminhoRvt , ' já existe (o Imperium não grava sobre arquivo existente)'].
	^self comando: 'new' pares: {'template'. caminhoRte. 'path'. caminhoRvt}! !

!ImperiumRevit methodsFor: 'comandos'!
sair
	"Fecha o Revit sem salvar (o complemento responde 'não' ao 'salvar?'). Só para a instância que você mesmo abriu."
	^self comando: 'quit' pares: #()! !

!ImperiumRevit methodsFor: 'comandos'!
estado
	"Documento ativo, vista, seleção do usuário, chaves e avisos (só leitura)."
	^self comando: 'state' pares: #()! !

!ImperiumRevit methodsFor: 'comandos'!
consultar: codigo
	"C# sem transação (só leitura). Answer o resultado da última expressão."
	^(self comando: 'exec' pares: {'code'. codigo. 'tx'. false}) at: 'result' ifAbsent: [nil]! !

!ImperiumRevit methodsFor: 'comandos'!
executar: codigo
	^self executar: codigo transacao: 'Imperium'! !

!ImperiumRevit methodsFor: 'comandos'!
executar: codigo transacao: nome
	"C# numa transação nomeada (o usuário desfaz com Ctrl+Z). Answer a resposta inteira (result, diff, warnings, ms)."
	^self comando: 'exec' pares: {'code'. codigo. 'tx'. nome}! !

!ImperiumRevit methodsFor: 'comandos'!
ensaiar: codigo
	"Roda, devolve o diff e desfaz tudo (--dry). Recusa se o complemento for anterior à v_det10, que gravaria de verdade."
	((self estado) includesKey: 'doc_warnings') ifFalse: [
		^ImperiumRevitErro signal: 'ensaio recusado: o complemento carregado neste Revit é anterior à v_det10 e gravaria de verdade'].
	^self comando: 'exec' pares: {'code'. codigo. 'dry'. true}! !

!ImperiumPython class methodsFor: 'acesso'!
padrao
	^Padrao ifNil: [Padrao := self new]! !

!ImperiumPython class methodsFor: 'acesso'!
fechar
	"Nada a fechar: cada pedido é um processo que já terminou. Mantido para a mesma interface."
	Padrao := nil! !

!ImperiumPython class methodsFor: 'atalhos'!
avaliar: umaExpressao
	^self padrao avaliar: umaExpressao! !

!ImperiumPython class methodsFor: 'atalhos'!
executar: umBloco
	^self padrao executar: umBloco! !

!ImperiumPython class methodsFor: 'atalhos'!
estado
	^self padrao estado! !

!ImperiumPython class methodsFor: 'interprete'!
interprete
	"Programa Python que roda os pedidos lidos da entrada padrão (JSON) e escreve o resultado em JSON depois de uma marca. Vai por -c: o Imperium não tem arquivo .py.
	 O print do usuário vai para um buffer (volta cortado em 4000 caracteres, com o total): a saída real só leva a marca e o JSON."
	^'import sys, json, ast, math, io, traceback
def _rastro(e):
    fs = [f for f in traceback.extract_tb(e.__traceback__) if f.filename == "<imperium>"]
    ps = ["%s:%d" % ("topo" if f.name == "<module>" else f.name, f.lineno) for f in fs][-3:]
    if not ps and isinstance(e, SyntaxError) and e.filename == "<imperium>" and e.lineno:
        ps = ["linha %d" % e.lineno]
    return (" [rastro: " + " > ".join(ps) + "]") if ps else ""
def _conv(o, n=0):
    if n > 60:
        return {"$repr": "(aninhado demais)", "tipo": "?"}
    if isinstance(o, float):
        if math.isnan(o) or math.isinf(o):
            return {"$float": "nan" if math.isnan(o) else ("inf" if o > 0 else "-inf")}
        return {"$float": repr(o)}
    if o is None or isinstance(o, (bool, int, str)):
        return o
    if isinstance(o, (list, tuple, set, frozenset, range)):
        return [_conv(x, n + 1) for x in o]
    if isinstance(o, dict) and all(isinstance(k, str) for k in o):
        return {k: _conv(v, n + 1) for k, v in o.items()}
    return {"$repr": repr(o)[:400], "tipo": type(o).__name__}
def _roda():
    p = json.loads(sys.stdin.buffer.read().decode("utf-8"))
    real = sys.stdout
    buf = io.StringIO()
    sys.stdout = buf
    g = {"__name__": "__imperium__"}
    res = []
    for q in p["pedidos"]:
        g.update(q.get("nomes") or {})
        try:
            if q["modo"] == "avaliar":
                v = eval(compile(q["codigo"], "<imperium>", "eval"), g)
            else:
                t = ast.parse(q["codigo"], "<imperium>", "exec")
                fim = None
                if t.body and isinstance(t.body[-1], ast.Expr):
                    fim = ast.Expression(t.body.pop().value)
                exec(compile(t, "<imperium>", "exec"), g)
                v = eval(compile(fim, "<imperium>", "eval"), g) if fim is not None else None
            res.append({"ok": True, "v": _conv(v)})
        except BaseException as e:
            m = " ".join(str(e).split())
            res.append({"ok": False, "erro": (type(e).__name__ + (": " + m if m else ""))[:300] + _rastro(e)})
    sys.stdout = real
    s = buf.getvalue()
    real.write("\n@@IMPERIUM@@" + json.dumps({"r": res, "s": s[:4000], "n": len(s)}, ensure_ascii=True) + "\n")
    real.flush()
_roda()
'! !

!ImperiumPython class methodsFor: 'json'!
json: x
	| s |
	s := WriteStream on: (String new: 128).
	self json: x em: s.
	^s contents! !

!ImperiumPython class methodsFor: 'json'!
json: x em: s
	"JSON só com ASCII (o resto vai em \uXXXX)."
	| primeiro |
	x isNil ifTrue: [^s nextPutAll: 'null'].
	x == true ifTrue: [^s nextPutAll: 'true'].
	x == false ifTrue: [^s nextPutAll: 'false'].
	x isInteger ifTrue: [^s print: x].
	x isNumber ifTrue: [^self jsonFloat: x asFloat em: s].
	(x isString or: [x isSymbol]) ifTrue: [^self jsonTexto: x em: s].
	x isCharacter ifTrue: [^self jsonTexto: (String with: x) em: s].
	(x isKindOf: Dictionary) ifTrue: [
		s nextPut: ${.
		primeiro := true.
		x keysAndValuesDo: [:k :v |
			primeiro ifFalse: [s nextPut: $,].
			primeiro := false.
			self jsonTexto: k asString em: s.
			s nextPut: $:.
			self json: v em: s].
		^s nextPut: $}].
	(x isKindOf: Association) ifTrue: [^self json: (Dictionary new add: x; yourself) em: s].
	(x isKindOf: Collection) ifTrue: [
		s nextPut: $[.
		primeiro := true.
		x do: [:v |
			primeiro ifFalse: [s nextPut: $,].
			primeiro := false.
			self json: v em: s].
		^s nextPut: $]].
	ImperiumPyErro signal: 'não sei mandar ao Python um ' , x class name! !

!ImperiumPython class methodsFor: 'json'!
jsonFloat: f em: s
	f isNaN ifTrue: [^s nextPutAll: 'NaN'].
	f isInfinite ifTrue: [^s nextPutAll: (f > 0 ifTrue: ['Infinity'] ifFalse: ['-Infinity'])].
	s print: f! !

!ImperiumPython class methodsFor: 'json'!
jsonTexto: t em: s
	s nextPut: $".
	t do: [:c | | cp |
		cp := c codePoint.
		cp = 34
			ifTrue: [s nextPutAll: '\"']
			ifFalse: [cp = 92
				ifTrue: [s nextPutAll: '\\']
				ifFalse: [(cp < 32 or: [cp > 126])
					ifTrue: [cp > 16rFFFF
						ifTrue: [
							self u4: 16rD800 + ((cp - 16r10000) bitShift: -10) em: s.
							self u4: 16rDC00 + ((cp - 16r10000) bitAnd: 16r3FF) em: s]
						ifFalse: [self u4: cp em: s]]
					ifFalse: [s nextPut: c]]]].
	s nextPut: $"! !

!ImperiumPython class methodsFor: 'json'!
u4: cp em: s
	| hex |
	hex := '0123456789abcdef'.
	s nextPutAll: '\u'.
	#(12 8 4 0) do: [:d | s nextPut: (hex at: ((cp bitShift: d negated) bitAnd: 15) + 1)]! !

!ImperiumPython methodsFor: 'initialization'!
initialize
	pedidos := 0.
	limite := 60! !

!ImperiumPython methodsFor: 'acesso'!
pedidos
	^pedidos! !

!ImperiumPython methodsFor: 'acesso'!
limite: segundos
	"Tempo máximo de cada processo Python (padrão 60 s; estourou, a árvore é encerrada pela ponte)."
	limite := segundos! !

!ImperiumPython methodsFor: 'acesso'!
ultimaSaida
	"ImperiumSaida do último processo (saída padrão com os print, erro, duração)."
	^ultimaSaida! !

!ImperiumPython methodsFor: 'acesso'!
pid
	^ultimaSaida ifNotNil: [:s | s pid]! !

!ImperiumPython methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'ilha Python (processo novo por pedido), '; print: pedidos; nextPutAll: ' pedidos'! !

!ImperiumPython methodsFor: 'python'!
avaliar: umaExpressao
	^self pedir: (Dictionary new at: 'modo' put: 'avaliar'; at: 'codigo' put: umaExpressao; yourself)! !

!ImperiumPython methodsFor: 'python'!
avaliar: umaExpressao com: nomes
	"nomes: Dictionary nome -> valor simples (número, texto, lista, dicionário), postos no espaço de nomes antes."
	^self pedir: (Dictionary new at: 'modo' put: 'avaliar'; at: 'codigo' put: umaExpressao; at: 'nomes' put: nomes; yourself)! !

!ImperiumPython methodsFor: 'python'!
executar: umBloco
	"Executa código Python; se a última instrução for uma expressão, answer o valor dela. O estado não passa para o próximo pedido (só dentro de emLote:)."
	^self pedir: (Dictionary new at: 'modo' put: 'executar'; at: 'codigo' put: umBloco; yourself)! !

!ImperiumPython methodsFor: 'python'!
executar: umBloco com: nomes
	^self pedir: (Dictionary new at: 'modo' put: 'executar'; at: 'codigo' put: umBloco; at: 'nomes' put: nomes; yourself)! !

!ImperiumPython methodsFor: 'python'!
emLote: umBloco
	"Os pedidos feitos dentro do bloco (umBloco value: self) vão num processo só, com o mesmo espaço de nomes; answer o Array dos resultados (erro vira ImperiumPyErro no lugar, sem interromper)."
	| feitos |
	lote := OrderedCollection new.
	[umBloco value: self] ensure: [feitos := lote. lote := nil].
	feitos isEmpty ifTrue: [^#()].
	^(self roda: feitos) collect: [:r |
		(r at: 'ok')
			ifTrue: [self decodifica: (r at: 'v' ifAbsent: [nil])]
			ifFalse: [ImperiumPyErro new messageText: (r at: 'erro'); yourself]]! !

!ImperiumPython methodsFor: 'python'!
estado
	"pedidos, executavel, persistente (false), ultimo_ms."
	^Dictionary new
		at: 'pedidos' put: pedidos;
		at: 'executavel' put: (ImperiumProcesso executavel: #python);
		at: 'persistente' put: false;
		at: 'ultimo_ms' put: (ultimaSaida ifNotNil: [:s | s duracaoMs]);
		yourself! !

!ImperiumPython methodsFor: 'privado'!
pedir: d
	| r |
	lote ifNotNil: [lote add: d. ^nil].
	r := (self roda: {d}) first.
	(r at: 'ok') ifFalse: [^ImperiumPyErro signal: (r at: 'erro')].
	^self decodifica: (r at: 'v' ifAbsent: [nil])! !

!ImperiumPython methodsFor: 'privado'!
roda: pedidosLista
	"Um processo python -I -X utf8 -c <interprete>, com os pedidos pela entrada padrão. Answer o Array das respostas.
	 O print do usuário fica em impressao (cortado em 4000 caracteres; impressaoTotal = tamanho real)."
	| entrada s texto i r |
	entrada := self class json: (Dictionary new at: 'pedidos' put: pedidosLista asArray; yourself).
	s := (ImperiumProcesso preparaPython: self class interprete args: #()) entrada: entrada; limite: limite; maximoDeBytes: 67108864; executa.
	ultimaSaida := s.
	pedidos := pedidos + 1.
	s tempoEsgotado ifTrue: [
		^ImperiumPyErro signal: 'o Python passou do limite de ' , limite printString , ' s e foi encerrado (o processo e os filhos)'].
	texto := s saida ifNil: [''].
	i := texto indexOfSubCollection: '@@IMPERIUM@@' startingAt: 1 ifAbsent: [0].
	i = 0 ifTrue: [
		^ImperiumPyErro signal: 'o Python não devolveu resposta (' , s printString , '): ' ,
			(ImperiumCom umaLinha: ((s erro ifNil: ['']) asString))].
	r := [(ImperiumJson ler: (texto copyFrom: i + 12 to: texto size)) dado]
		on: Error do: [:e | ^ImperiumPyErro signal: 'resposta do Python ilegível: ' , e messageText asString].
	impressao := r at: 's' ifAbsent: [''].
	impressaoTotal := r at: 'n' ifAbsent: [0].
	^r at: 'r'! !

!ImperiumPython methodsFor: 'acesso'!
impressao
	"O que o último pedido escreveu com print (cortado em 4000 caracteres)."
	^impressao! !

!ImperiumPython methodsFor: 'acesso'!
impressaoTotal
	"Tamanho real, em caracteres, do que o último pedido escreveu com print."
	^impressaoTotal! !

!ImperiumPython methodsFor: 'privado'!
decodifica: v
	(v isKindOf: Array) ifTrue: [^v collect: [:x | self decodifica: x]].
	(v isKindOf: OrderedCollection) ifTrue: [^(v collect: [:x | self decodifica: x]) asArray].
	(v isKindOf: Dictionary) ifTrue: [ | d |
		(v includesKey: '$float') ifTrue: [^self floatDe: (v at: '$float')].
		(v includesKey: '$repr') ifTrue: [^v at: '$repr'].
		d := Dictionary new.
		v keysAndValuesDo: [:k :x | d at: k put: (self decodifica: x)].
		^d].
	(v isKindOf: Fraction) ifTrue: [^v asFloat].
	^v! !

!ImperiumPython methodsFor: 'privado'!
floatDe: t
	t = 'nan' ifTrue: [^Float nan].
	t = 'inf' ifTrue: [^Float infinity].
	t = '-inf' ifTrue: [^Float negativeInfinity].
	^(t copyReplaceAll: 'e+' with: 'e') asNumber asFloat! !

ImperiumCom inicializaClasse!
