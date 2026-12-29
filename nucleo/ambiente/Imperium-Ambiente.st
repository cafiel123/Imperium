'Imperium-Ambiente: janela aberta em detalhe (ImperiumJanelaAberta), Chrome dos agentes com pasta de dados própria (ImperiumChromeDosAgentes) e fila de scripts (ImperiumFilaSequencial). 27/12/2026.'!

Object subclass: #ImperiumJanelaAberta
	instanceVariableNames: 'hwnd pid titulo minimizada areaAtual processo'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Ambiente'!

Object subclass: #ImperiumChromeDosAgentes
	instanceVariableNames: 'programa pasta perfil area minimizado valendo'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Ambiente'!

Object subclass: #ImperiumFilaSequencial
	instanceVariableNames: 'scripts trava log argumentos limite esperaDaTrava valendo'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Ambiente'!

!ImperiumJanelaAberta commentStamp: 'W20 27/Dec/2026' prior: 0!
Janela visível com título: processo, área de trabalho virtual e se está minimizada. Só lê; não move nem fecha.
	ImperiumJanelaAberta confere: 'Planilha REV 03'.     uma linha de texto
	ImperiumJanelaAberta contendo: 'Planilha REV 03'.    os objetos: titulo pid processo minimizada naAreaAtual!

!ImperiumChromeDosAgentes commentStamp: 'W20 27/Dec/2026' prior: 0!
O Chrome de uma pasta de dados própria para automação, separado do Chrome de uso diário (pasta: IMPERIUM_CHROME_DADOS, padrão %LOCALAPPDATA%\Google\Chrome\User Data Imperium; perfil: IMPERIUM_CHROME_PERFIL, padrão Default).
	ImperiumChromeDosAgentes aberto.     true ou false
	ImperiumChromeDosAgentes estado.     uma linha
	ImperiumChromeDosAgentes new comando.
	ImperiumChromeDosAgentes new minimizado; valendo; abre.     sem valendo, só diz o que abriria!

!ImperiumFilaSequencial commentStamp: 'W20 27/Dec/2026' prior: 0!
Scripts do PowerShell um depois do outro, à espera de uma trava.
	(ImperiumFilaSequencial scripts: {...}) texto         o plano
	(ImperiumFilaSequencial scripts: {...}) comando       a linha que roda a fila fora do servidor, sem janela
	... valendo; roda                                  roda aqui (só para script curto)!

!ImperiumJanelaAberta class methodsFor: 'consultar'!
todas
	^self em: 'Default'! !

!ImperiumJanelaAberta class methodsFor: 'consultar'!
contendo: umTexto
	"pelo título, sem diferença de caixa nem de acento"
	^self todas select: [:j | ImperiumNome contem: umTexto em: j titulo]! !

!ImperiumJanelaAberta class methodsFor: 'consultar'!
confere: umTexto
	"uma linha por janela, ou NENHUMA janela visível"
	^self confere: umTexto em: 'Default'! !

!ImperiumJanelaAberta class methodsFor: 'consultar'!
confere: umTexto em: area
	| l |
	l := (self em: area) select: [:j | ImperiumNome contem: umTexto em: j titulo].
	l isEmpty ifTrue: [^'NENHUMA janela visível com ''' , umTexto , ''' no título'].
	^ImperiumAgendador junta: (l collect: [:j | j texto]) com: (String with: Character lf)! !

!ImperiumJanelaAberta class methodsFor: 'consultar'!
em: area
	"ImperiumLista das janelas visíveis com título, da frente para trás. area: 'Default' (a área de trabalho visível) ou 'ImperiumOculto' (testes)"
	| h n lista usado r todas nomes |
	h := ImperiumCaixaWin abreArea: (ImperiumCaixaWin w: area) flags: 0 herda: 0 acesso: 16r41.
	h = 0 ifTrue: [^ImperiumErro signal: 'ImperiumJanelaAberta: não abri a área de trabalho ' , area].
	todas := ImperiumLista new.
	[n := 1024.
	 usado := ByteArray new: 4.
	 [lista := ByteArray new: n * 8.
	  r := ImperiumCaixaWin listaJanelas: h proxima: 0 filhas: 0 semImersivas: 1 linha: 0 maximo: n em: lista usado: usado.
	  r = 16rC0000023 and: [n < 65536]] whileTrue: [n := n * 4].
	 r = 0 ifFalse: [^ImperiumErro signal: 'ImperiumJanelaAberta: o Windows não listou as janelas (' , (r printStringBase: 16) , ')'].
	 1 to: ((usado uint32At: 1) min: n) do: [:i | | j |
		j := lista int64At: i * 8 - 7.
		(j > 1 and: [(ImperiumCaixaWin visivel: j) ~= 0]) ifTrue: [
			(self new setHwnd: j) ifNotNil: [:x | todas add: x]]]]
		ensure: [ImperiumCaixaWin fechaArea: h].
	nomes := Dictionary new.
	todas isEmpty ifFalse: [ImperiumProcessoVivo agora do: [:p | nomes at: p pid put: p nomeCurto]].
	todas do: [:x | x processo: (nomes at: x pid ifAbsent: [''])].
	self marcaAreaAtual: todas.
	^todas! !

!ImperiumJanelaAberta class methodsFor: 'private'!
marcaAreaAtual: lista
	"IVirtualDesktopManager::IsWindowOnCurrentVirtualDesktop; na falha fica false, como no script"
	| ptr saida b |
	lista isEmpty ifTrue: [^self].
	ImperiumCom inicia.
	saida := ByteArray new: 8.
	(ImperiumCom cria: (ImperiumCom guid: '{AA509086-5CA9-4C25-8F95-589D3C07B48A}') externo: 0 contexto: 1
		iid: (ImperiumCom guid: '{A5CD92FF-29BE-454C-8D04-D82879FB3F1B}') em: saida) < 0 ifTrue: [^self].
	ptr := saida uint64At: 1.
	b := ByteArray new: 4.
	[lista do: [:j |
		b int32At: 1 put: 0.
		(ImperiumCom chama: ptr indice: 3 sinal: 'ippb' com: {j hwnd. b}) = 0 ifTrue: [j areaAtual: (b int32At: 1) ~= 0]]]
		ensure: [ImperiumCom chama: ptr indice: 2 sinal: 'up' com: #()]! !

!ImperiumJanelaAberta methodsFor: 'private'!
setHwnd: h
	"nil se não tem título"
	| buf k |
	buf := ByteArray new: 1024.
	k := ImperiumCaixaWin titulo: h em: buf tamanho: 512.
	k > 0 ifFalse: [^nil].
	hwnd := h.
	titulo := ImperiumCaixaWin texto: buf desde: 1 caracteres: k.
	ImperiumAmbienteWin threadDaJanela: h pid: buf.
	pid := buf uint32At: 1.
	minimizada := (ImperiumAmbienteWin minimizada: h) ~= 0.
	areaAtual := false! !

!ImperiumJanelaAberta methodsFor: 'private'!
processo: umNome
	processo := umNome! !

!ImperiumJanelaAberta methodsFor: 'private'!
areaAtual: umBooleano
	areaAtual := umBooleano! !

!ImperiumJanelaAberta methodsFor: 'acesso'!
hwnd
	^hwnd! !

!ImperiumJanelaAberta methodsFor: 'acesso'!
pid
	^pid! !

!ImperiumJanelaAberta methodsFor: 'acesso'!
titulo
	^titulo! !

!ImperiumJanelaAberta methodsFor: 'acesso'!
processo
	^processo! !

!ImperiumJanelaAberta methodsFor: 'acesso'!
minimizada
	^minimizada! !

!ImperiumJanelaAberta methodsFor: 'acesso'!
naAreaAtual
	"na área de trabalho virtual que está na tela"
	^areaAtual! !

!ImperiumJanelaAberta methodsFor: 'acesso'!
texto
	| sn |
	sn := [:b | b ifTrue: ['sim'] ifFalse: ['não']].
	^processo , ' | na área atual: ' , (sn value: areaAtual) , ' | minimizada: ' , (sn value: minimizada) , ' | ' , titulo! !

!ImperiumJanelaAberta methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: self texto! !

!ImperiumChromeDosAgentes class methodsFor: 'criar'!
new
	^self basicNew initialize; yourself! !

!ImperiumChromeDosAgentes class methodsFor: 'consultar'!
aberto
	^self new processo notNil! !

!ImperiumChromeDosAgentes class methodsFor: 'consultar'!
estado
	^self new estado! !

!ImperiumChromeDosAgentes methodsFor: 'ajustar'!
initialize
	| v |
	programa := 'C:\Program Files\Google\Chrome\Application\chrome.exe'.
	v := ImperiumWin32 variavel: 'IMPERIUM_CHROME_DADOS'.
	pasta := (v isNil or: [v withBlanksTrimmed isEmpty])
		ifTrue: [(ImperiumWin32 variavel: 'LOCALAPPDATA') , '\Google\Chrome\User Data Imperium']
		ifFalse: [v withBlanksTrimmed].
	v := ImperiumWin32 variavel: 'IMPERIUM_CHROME_PERFIL'.
	perfil := (v isNil or: [v withBlanksTrimmed isEmpty]) ifTrue: ['Default'] ifFalse: [v withBlanksTrimmed].
	area := 'Default'. minimizado := false. valendo := false! !

!ImperiumChromeDosAgentes methodsFor: 'ajustar'!
minimizado
	minimizado := true! !

!ImperiumChromeDosAgentes methodsFor: 'ajustar'!
valendo
	valendo := true! !

!ImperiumChromeDosAgentes methodsFor: 'ajustar'!
programa: exe pasta: umaPasta area: umaArea
	"para ensaio com outro programa, na área invisível"
	programa := exe. pasta := umaPasta. area := umaArea! !

!ImperiumChromeDosAgentes methodsFor: 'consultar'!
opcoes
	^{'--user-data-dir="' , pasta , '"'. '--profile-directory="' , perfil , '"'. '--disable-features=CalculateNativeWinOcclusion'.
		'--disable-backgrounding-occluded-windows'. '--disable-renderer-backgrounding'}! !

!ImperiumChromeDosAgentes methodsFor: 'consultar'!
comando
	^'"' , programa , '" ' , self argumentos! !

!ImperiumChromeDosAgentes methodsFor: 'consultar'!
argumentos
	^ImperiumAgendador junta: self opcoes com: ' '! !

!ImperiumChromeDosAgentes methodsFor: 'consultar'!
processo
	"o processo principal (sem --type=) da pasta dos agentes; nil se fechado"
	^(ImperiumProcessoVivo comNome: (ImperiumCaminho nome: programa)) detect: [:p |
		(p linhaTem: (ImperiumCaminho nome: pasta)) and: [(p linhaTem: '--type=') not]] ifNone: [nil]! !

!ImperiumChromeDosAgentes methodsFor: 'consultar'!
estado
	| p |
	p := self processo.
	p ifNil: [^'Chrome dos agentes fechado.'].
	^(p linhaTem: 'CalculateNativeWinOcclusion')
		ifTrue: ['Chrome dos agentes ja aberto com as opcoes.']
		ifFalse: ['Chrome dos agentes aberto SEM as opcoes. Feche e abra de novo.']! !

!ImperiumChromeDosAgentes methodsFor: 'consultar'!
agentesRodando
	"rodada de agente ou claude --chrome no ar: não é hora de reiniciar"
	^ImperiumProcessoVivo agora select: [:p | p linhaDeComando notNil and: [ | l i |
		l := p linhaDeComando asLowercase.
		(self citaRoda: l) or: [(i := l indexOfSubCollection: 'claude.exe' startingAt: 1 ifAbsent: [0]) > 0
			and: [(l indexOfSubCollection: '--chrome' startingAt: i + 10 ifAbsent: [0]) > 0]]]]! !

!ImperiumChromeDosAgentes methodsFor: 'private'!
citaRoda: l
	"roda_<letras ou _>.ps1; como no script, sem números"
	| i j |
	i := 1.
	[(i := l indexOfSubCollection: 'roda_' startingAt: i ifAbsent: [0]) > 0] whileTrue: [
		j := i + 5.
		[j <= l size and: ['abcdefghijklmnopqrstuvwxyz_' includes: (l at: j)]] whileTrue: [j := j + 1].
		(j > (i + 5) and: [j + 3 <= l size and: [(l copyFrom: j to: j + 3) = '.ps1']]) ifTrue: [^true].
		i := i + 5].
	^false! !

!ImperiumChromeDosAgentes methodsFor: 'abrir'!
abre
	"Abre se estiver fechado. Sem valendo, só diz o que faria. Reiniciar fica de fora: fechar e abrir de novo."
	self processo ifNotNil: [^self estado].
	valendo ifFalse: [^'ENSAIO, nada aberto (falta valendo): ' , self comando].
	(ImperiumCaminho existe: programa) ifFalse: [^ImperiumErro signal: 'não existe ' , programa].
	self lanca.
	^'Chrome dos agentes aberto com: ' , self argumentos! !

!ImperiumChromeDosAgentes methodsFor: 'private'!
lanca
	"CreateProcess na área de trabalho indicada, normal ou minimizado sem tomar o foco. Answer o pid."
	| nome si pi ok |
	nome := ImperiumCom bstrDe: 'WinSta0\' , area.
	[si := ByteArray new: 104.
	 si uint32At: 1 put: 104; int64At: 17 put: nome; uint32At: 61 put: 1; uint16At: 65 put: (minimizado ifTrue: [7] ifFalse: [1]).
	 pi := ByteArray new: 24.
	 ok := ImperiumWin32 criaProcesso: nil linha: (ImperiumWin32 utf16De: self comando) atrProc: nil atrThread: nil herda: 0 flags: 0
		ambiente: nil diretorio: nil inicio: si info: pi.
	 ok = 0 ifTrue: [^ImperiumErro signal: 'não abri (erro ' , ImperiumWin32 ultimoErro printString , ' do Windows): ' , self comando]]
		ensure: [ImperiumCom soltaBstr: nome].
	ImperiumWin32 fecha: (pi int64At: 1); fecha: (pi int64At: 9).
	^pi uint32At: 17! !

!ImperiumFilaSequencial class methodsFor: 'criar'!
new
	^self basicNew initialize; yourself! !

!ImperiumFilaSequencial class methodsFor: 'criar'!
scripts: lista
	^self new scripts: lista; yourself! !

!ImperiumFilaSequencial class methodsFor: 'consultar'!
filaPs1
	"o fila_sequencial.ps1 externo: <IMPERIUM_SCRIPTS>\fila_sequencial.ps1; sem a variável, só o nome"
	| d |
	d := ImperiumWin32 variavel: 'IMPERIUM_SCRIPTS'.
	(d isNil or: [d withBlanksTrimmed isEmpty]) ifTrue: [^'fila_sequencial.ps1'].
	^ImperiumCaminho junta: d withBlanksTrimmed com: 'fila_sequencial.ps1'! !

!ImperiumFilaSequencial methodsFor: 'ajustar'!
initialize
	scripts := #().
	trava := nil.
	argumentos := #('-Forcar').
	limite := 60. esperaDaTrava := 60. valendo := false! !

!ImperiumFilaSequencial methodsFor: 'ajustar'!
scripts: lista
	scripts := lista! !

!ImperiumFilaSequencial methodsFor: 'ajustar'!
trava: umCaminho
	"arquivo cuja existência segura o começo da fila; nil = nenhum"
	trava := umCaminho! !

!ImperiumFilaSequencial methodsFor: 'ajustar'!
argumentos: lista
	argumentos := lista! !

!ImperiumFilaSequencial methodsFor: 'ajustar'!
limite: porScript trava: naTrava
	"segundos para cada script e para a espera da trava"
	limite := porScript. esperaDaTrava := naTrava! !

!ImperiumFilaSequencial methodsFor: 'ajustar'!
log: umCaminho
	log := umCaminho! !

!ImperiumFilaSequencial methodsFor: 'ajustar'!
valendo
	valendo := true! !

!ImperiumFilaSequencial methodsFor: 'consultar'!
texto
	"o plano, com o que falta no disco"
	| ls |
	ls := OrderedCollection new.
	(trava notNil and: [ImperiumCaminho existe: trava]) ifTrue: [ls add: 'espera a trava: ' , trava].
	scripts withIndexDo: [:s :i | ls add: i printString , ') ' , s , ((ImperiumCaminho existe: s) ifTrue: [''] ifFalse: [' [NÃO EXISTE]'])].
	^ImperiumAgendador junta: ls com: (String with: Character lf)! !

!ImperiumFilaSequencial methodsFor: 'consultar'!
comando
	"linha que roda a fila pelo fila_sequencial.ps1 (em IMPERIUM_SCRIPTS), sem janela e fora do servidor: é o caminho para rodada de agente, que dura minutos ou horas"
	^ImperiumAgendador conhost , ' --headless powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "& ''' , self class filaPs1 , ''' -Scripts '
		, (ImperiumAgendador junta: (scripts asArray collect: [:s | ImperiumAgendador cita: s]) com: ',') , '"'! !

!ImperiumFilaSequencial methodsFor: 'rodar'!
roda
	"Um depois do outro, seguindo mesmo que um falhe. Answer as linhas do log. Sem valendo, só o plano."
	| ls diz fim |
	valendo ifFalse: [^'ENSAIO, nada rodado (falta valendo):' , (String with: Character lf) , self texto].
	ls := ImperiumLista new.
	diz := [:t | | l |
		l := (ImperiumAmbienteWin agoraEmTexto) , ' ' , t.
		ls add: l.
		log ifNotNil: [(ImperiumArquivo em: log) acrescentarLinha: l]].
	fim := Time millisecondClockValue + (esperaDaTrava * 1000).
	[trava notNil and: [ImperiumCaminho existe: trava]] whileTrue: [
		Time millisecondClockValue > fim ifTrue: [^ImperiumErro signal: 'a trava não saiu em ' , esperaDaTrava printString , ' s: ' , trava].
		(Delay forMilliseconds: 500) wait].
	diz value: 'trava livre'.
	scripts do: [:s | | r |
		diz value: 'inicio ' , s.
		r := (ImperiumProcesso programa: (ImperiumProcesso executavel: #powershell)
			argumentos: {'-NoProfile'. '-ExecutionPolicy'. 'Bypass'. '-File'. s} , argumentos) limite: limite; executa.
		diz value: 'fim ' , s , (r tempoEsgotado ifTrue: [' (tempo esgotado: ' , limite printString , ' s)'] ifFalse: [' (codigo ' , r codigo printString , ')'])].
	diz value: '=== fila concluida ==='.
	^ls! !
