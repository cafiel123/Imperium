'Imperium-Ambiente-Ram: controle de RAM e de CPU (ImperiumRam: status, topo, espera, retoma) e uma passada do vigia (ImperiumVigiaDeRam). Converte ram_guarda.ps1. Requer Imperium-Ambiente-Win. 27/12/2026.'!

Object subclass: #ImperiumRam
	instanceVariableNames: 'total livre'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Ambiente'!

Object subclass: #ImperiumVigiaDeRam
	instanceVariableNames: 'alerta corte intervalo desde leitor relogio processos soPids valendo tetoPrivado arquivoDeLog acima emAlerta ultimoAviso ultimoSemAlvo cpuMax leitorDeCpu historico cpuAcima cpuSemAlvo temposDeCpu suspenso retomaEm arquivoDeSuspensos'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Ambiente'!

!ImperiumRam commentStamp: 'W20 27/Dec/2026' prior: 0!
Uso da memória e da CPU do PC, pelas regras do ram_guarda.ps1 (teto de 80 % para as duas). ImperiumRam status (uma linha), ImperiumRam topo, ImperiumRam espera: 62.
	ImperiumRam agora pct.   ImperiumRam agora folga.   ImperiumRam cpu.   ImperiumRam cabe: 62
O piso.txt da pasta do ram_guarda sobe o limite pedido de 60 % ou mais; pedido abaixo de 60 (programa pesado) fica como está.!

!ImperiumVigiaDeRam commentStamp: 'W20 27/Dec/2026' prior: 0!
As regras do vigia de RAM e de CPU, uma passada por vez. Padrão = ensaio: diz o que encerraria ou pausaria e não toca em nada.
RAM: alerta em 76 %, corte em 79 % (2 leituras). CPU: média de 6 leituras em 80 % ou mais por 2 voltas pausa por 20 s o processo de trabalho que mais usa CPU.
	ImperiumVigiaDeRam new alvos.          os processos de trabalho de agente no ar
	ImperiumVigiaDeRam new passo.          uma leitura; answer as linhas que o vigia escreveria
	ImperiumVigiaDeRam new valendo; ...    encerra e pausa de verdade; soPids: restringe aos pids dados
	quem chama passo com valendo termina com solta (o roda: já faz): retoma o que ficou pausado
O vigia residente continua sendo o ram_guarda.ps1: ele não pode depender deste servidor.!

!ImperiumRam class methodsFor: 'consultar'!
agora
	| b |
	b := ByteArray new: 64.
	b uint32At: 1 put: 64.
	(ImperiumAmbienteWin memoria: b) = 0 ifTrue: [^ImperiumErro signal: 'ImperiumRam: o Windows não informou a memória'].
	^self total: (b int64At: 9) livre: (b int64At: 17)! !

!ImperiumRam class methodsFor: 'consultar'!
total: t livre: l
	"em bytes"
	^self new setTotal: t livre: l! !

!ImperiumRam class methodsFor: 'consultar'!
status
	"a linha do ram_guarda.ps1 status; leva 0,5 s, o tempo de medir a CPU"
	^self agora texto , ' | CPU ' , (self inteiro: self cpu) , ' % (maximo ' , self cpuMax printString , ' %)'! !

!ImperiumRam class methodsFor: 'consultar'!
teto
	"% de RAM que a máquina não pode passar (padrão 80)"
	^80! !

!ImperiumRam class methodsFor: 'consultar'!
cpuMax
	^80! !

!ImperiumRam class methodsFor: 'consultar'!
cpu
	^self cpu: 500! !

!ImperiumRam class methodsFor: 'consultar'!
cpu: ms
	"% de uso da CPU, todos os núcleos, medida durante ms milissegundos"
	| a b total |
	a := ImperiumAmbienteWin cpuAgora.
	(Delay forMilliseconds: ms) wait.
	b := ImperiumAmbienteWin cpuAgora.
	total := b second - a second.
	^total <= 0 ifTrue: [0] ifFalse: [(100 * (total - (b first - a first)) / total max: 0) asFloat]! !

!ImperiumRam class methodsFor: 'private'!
inteiro: x
	"como o {0:N0} do PowerShell 5.1: meio para longe do zero"
	^ImperiumBr de: (x + (1/2)) floor! !

!ImperiumRam class methodsFor: 'consultar'!
pasta
	"a do ram_guarda.ps1: log.txt, piso.txt e suspensos.txt"
	^(ImperiumWin32 variavel: 'LOCALAPPDATA') , '\imperium_trabalho\ram_guarda'! !

!ImperiumRam class methodsFor: 'consultar'!
piso
	^self pisoDe: self pasta , '\piso.txt'! !

!ImperiumRam class methodsFor: 'consultar'!
pisoDe: umCaminho
	"{limite. minutos} do piso.txt; nil no que faltar"
	| t |
	(ImperiumCaminho existe: umCaminho) ifFalse: [^{nil. nil}].
	t := (ImperiumArquivo em: umCaminho) texto substrings.
	^{t isEmpty ifFalse: [t first asNumber]. t size > 1 ifTrue: [t second asNumber]}! !

!ImperiumRam class methodsFor: 'consultar'!
limite: pedido piso: umPiso
	"o piso só sobe limite de programa leve (60 % ou mais); abaixo disso é porta de programa pesado e fica como foi pedido"
	^(umPiso first notNil and: [pedido >= 60]) ifTrue: [pedido max: umPiso first] ifFalse: [pedido]! !

!ImperiumRam class methodsFor: 'consultar'!
cabe: limite
	"true se pode abrir programa: RAM abaixo do limite (com o piso) e CPU abaixo do máximo"
	^self agora pct < (self limite: limite piso: self piso) and: [self cpu < self cpuMax]! !

!ImperiumRam class methodsFor: 'consultar'!
topo
	^self topo: 12! !

!ImperiumRam class methodsFor: 'consultar'!
topo: n
	"ImperiumTabela: os n programas que mais ocupam memória, somando os processos de mesmo nome"
	| grupos linhas |
	grupos := Dictionary new.
	ImperiumProcessoVivo agora do: [:p | | g |
		g := grupos at: p nomeCurto asLowercase ifAbsentPut: [{p nomeCurto. 0. 0}].
		g at: 2 put: (g at: 2) + 1.
		g at: 3 put: (g at: 3) + p bytes].
	linhas := grupos values asArray sort: [:a :b | (a at: 3) > (b at: 3)].
	^(ImperiumTabela colunas: #('Nome' 'Qtd' 'MB') linhas: ((linhas copyFrom: 1 to: (n min: linhas size)) collect: [:l | {l first. l second. (l third / 1048576) rounded}]))
		rotulo: self status; yourself! !

!ImperiumRam class methodsFor: 'esperar'!
espera: limite
	"até 90 s, para caber numa chamada do servidor (limite padrão de 120 s)"
	^self espera: limite segundos: 90! !

!ImperiumRam class methodsFor: 'esperar'!
espera: limite minutos: m
	"como o ram_guarda.ps1 espera -Limite -Minutos, com os minutos do piso se forem mais; acima de 1 minuto, chamar o servidor com -t maior"
	| p |
	p := self piso.
	^self espera: limite segundos: (p second ifNil: [m] ifNotNil: [:x | m max: x]) * 60! !

!ImperiumRam class methodsFor: 'esperar'!
espera: limite segundos: s
	"Volta quando a RAM ficar abaixo do limite e a CPU abaixo do máximo ('LIVRE: ...') ou quando o prazo acabar ('NAO BAIXOU ...')"
	^self espera: (self limite: limite piso: self piso) segundos: s leitor: [self agora] cpu: [self cpu] pausa: 4000! !

!ImperiumRam class methodsFor: 'esperar'!
espera: limite segundos: s leitor: umBloco cpu: outroBloco pausa: ms
	| fim r c |
	fim := Time millisecondClockValue + (s * 1000).
	[r := umBloco value. c := outroBloco value.
	 (r pct < limite and: [c < self cpuMax]) ifTrue: [^'LIVRE: ' , r texto , ' | CPU ' , (self inteiro: c) , ' %'].
	 Time millisecondClockValue >= fim ifTrue: [
		^'NAO BAIXOU em ' , (s \\ 60 = 0 ifTrue: [(s // 60) printString , ' min'] ifFalse: [s printString , ' s']) , ': ' , r texto , ' | CPU ' , (self inteiro: c) , ' %'].
	 (Delay forMilliseconds: (ms min: (fim - Time millisecondClockValue max: 1))) wait] repeat! !

!ImperiumRam class methodsFor: 'pausas'!
arquivoDePausas
	"onde o ImperiumVigiaDeRam anota o que pausou; separado do suspensos.txt do vigia residente, que apaga o dele"
	^self pasta , '\suspensos_imperium.txt'! !

!ImperiumRam class methodsFor: 'pausas'!
retoma
	"Como o ram_guarda.ps1 retoma: solta o que ficou pausado se um vigia (o residente ou o daqui) caiu no meio. Answer os pids soltos"
	^self retomaDe: {self pasta , '\suspensos.txt'. self arquivoDePausas}! !

!ImperiumRam class methodsFor: 'pausas'!
retomaDe: arquivos
	| soltos |
	soltos := OrderedCollection new.
	arquivos do: [:a | (ImperiumCaminho existe: a) ifTrue: [
		(ImperiumArquivo em: a) linhas do: [:l | | n p |
			n := l withBlanksTrimmed.
			(n notEmpty and: [n allSatisfy: [:c | c isDigit]]) ifTrue: [
				p := ImperiumProcessoVivo comPid: n asNumber.
				p ifNotNil: [[p retoma. soltos add: p pid] on: Error do: [:e | e return: nil]]]].
		a asFileEntry delete]].
	^soltos asArray! !

!ImperiumRam methodsFor: 'private'!
setTotal: t livre: l
	total := t. livre := l! !

!ImperiumRam methodsFor: 'acesso'!
total
	"GB"
	^total / 1073741824! !

!ImperiumRam methodsFor: 'acesso'!
livre
	^livre / 1073741824! !

!ImperiumRam methodsFor: 'acesso'!
usada
	^(total - livre) / 1073741824! !

!ImperiumRam methodsFor: 'acesso'!
pct
	^(total - livre) * 100 / total! !

!ImperiumRam methodsFor: 'acesso'!
folga
	"GB até o teto (ImperiumRam teto)"
	^(total * self class teto / 100 - (total - livre)) / 1073741824! !

!ImperiumRam methodsFor: 'printing'!
texto
	| um |
	um := [:x | ImperiumBr de: x asFloat casas: 1].
	^'RAM ' , (um value: self pct) , ' % (' , (um value: self usada) , ' de ' , (um value: self total) , ' GB) | teto ' , self class teto printString , ' % | folga ate o teto ' , (um value: self folga) , ' GB'! !

!ImperiumRam methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: self texto! !

!ImperiumVigiaDeRam class methodsFor: 'criar'!
new
	^self basicNew initialize; yourself! !

!ImperiumVigiaDeRam methodsFor: 'ajustar'!
initialize
	alerta := 76. corte := 79. intervalo := 5. cpuMax := ImperiumRam cpuMax.
	historico := OrderedCollection new. cpuAcima := 0. temposDeCpu := Dictionary new.
	leitorDeCpu := [ImperiumRam cpu].
	arquivoDeSuspensos := ImperiumRam arquivoDePausas.
	desde := 0. acima := 0. emAlerta := false. valendo := false.
	tetoPrivado := 3 * 1073741824.
	leitor := [ImperiumRam agora].
	relogio := [Time millisecondClockValue / 1000].
	processos := [ImperiumProcessoVivo agora]! !

!ImperiumVigiaDeRam methodsFor: 'ajustar'!
alerta: a corte: c
	alerta := a. corte := c! !

!ImperiumVigiaDeRam methodsFor: 'ajustar'!
intervalo: segundos
	intervalo := segundos! !

!ImperiumVigiaDeRam methodsFor: 'ajustar'!
desdeAgora
	"só alcança processo nascido daqui em diante, como o vigia residente"
	desde := ((DateAndTime now - DateAndTime unixEpoch) totalNanoSeconds // 100) + 116444736000000000! !

!ImperiumVigiaDeRam methodsFor: 'ajustar'!
desde: filetime
	"só alcança processo nascido depois desta hora (FILETIME); padrão: qualquer um"
	desde := filetime! !

!ImperiumVigiaDeRam methodsFor: 'ajustar'!
soPids: umaLista
	"trava: nada fora destes pids é alvo"
	soPids := umaLista! !

!ImperiumVigiaDeRam methodsFor: 'ajustar'!
tetoPrivadoMb: n
	"limite de memória reservada por processo (padrão 3.072 MB)"
	tetoPrivado := n * 1048576! !

!ImperiumVigiaDeRam methodsFor: 'ajustar'!
log: umCaminho
	"grava cada linha também neste arquivo, com data e hora"
	arquivoDeLog := umCaminho! !

!ImperiumVigiaDeRam methodsFor: 'ajustar'!
leitor: umBloco relogio: outroBloco processos: maisUm
	"para ensaio: de onde saem a leitura (ImperiumRam), a hora (segundos) e a lista de processos"
	leitor := umBloco. relogio := outroBloco. processos := maisUm! !

!ImperiumVigiaDeRam methodsFor: 'ajustar'!
cpuMax: n
	cpuMax := n! !

!ImperiumVigiaDeRam methodsFor: 'ajustar'!
leitorDeCpu: umBloco
	"para ensaio: de onde sai a leitura da CPU, em %"
	leitorDeCpu := umBloco! !

!ImperiumVigiaDeRam methodsFor: 'ajustar'!
suspensosEm: umCaminho
	"onde anotar o pid pausado, para o ImperiumRam retoma achar se este servidor cair no meio"
	arquivoDeSuspensos := umCaminho! !

!ImperiumVigiaDeRam methodsFor: 'ajustar'!
valendo
	"passa a encerrar e a pausar processo de verdade"
	valendo := true! !

!ImperiumVigiaDeRam methodsFor: 'regras'!
ehAlvo: p
	"processo de trabalho de agente, pelas mesmas regras do ram_guarda.ps1"
	| n |
	p criado > desde ifFalse: [^false].
	(soPids notNil and: [(soPids includes: p pid) not]) ifTrue: [^false].
	n := p nome asLowercase.
	(#('accoreconsole.exe' 'odafileconverter.exe' 'pdftoppm.exe' 'pdftocairo.exe' 'diff-pdf.exe') includes: n) ifTrue: [^true].
	n = 'acad.exe' ifTrue: [^(p linhaTem: '/automation') or: [p linhaTem: '-embedding']].
	n = 'msedge.exe' ifTrue: [^p linhaTem: '--headless'].
	(#('python.exe' 'pythonw.exe') includes: n) ifTrue: [^((p linhaTem: 'mcp_') or: [p linhaTem: 'playwright']) not].
	n = 'squeak.exe' ifTrue: [^p linhaDeComando notNil and: [self copiaDeAgente: p linhaDeComando]].
	^false! !

!ImperiumVigiaDeRam methodsFor: 'regras'!
copiaDeAgente: linha
	"imagem do Cuis com prefixo de agente: \<prefixo>...image, sem outra barra no meio"
	| l |
	l := linha asLowercase.
	^(#('cad_' 'inc_' 'agente_' 'teste_' 'imperium_valida' 'imperium_notas') , (ImperiumWin32 extras: #ramCopiasDeAgente)) anySatisfy: [:x | | i achou |
		i := 1. achou := false.
		[achou not and: [(i := l indexOfSubCollection: '\' , x startingAt: i ifAbsent: [0]) > 0]] whileTrue: [ | f b |
			i := i + 1.
			b := l indexOf: $\ startingAt: i ifAbsent: [l size + 1].
			f := l indexOfSubCollection: '.image' startingAt: i + x size ifAbsent: [0].
			achou := f > 0 and: [f < b]].
		achou]! !

!ImperiumVigiaDeRam methodsFor: 'consultar'!
alvos
	"do maior para o menor, pela memória reservada"
	^(processos value select: [:p | self ehAlvo: p]) decrescentePor: #bytesPrivados! !

!ImperiumVigiaDeRam methodsFor: 'rodar'!
passo
	"Uma leitura. Answer as linhas que o vigia escreveria (vazio = nada a dizer)."
	| r ditas agora nomeados |
	r := leitor value.
	agora := relogio value.
	nomeados := self alvos.
	ditas := OrderedCollection new.
	self passoDeCpu: nomeados as: agora em: ditas.
	self passoDeRam: r alvos: nomeados as: agora em: ditas.
	ditas do: [:l | self anota: l].
	^ImperiumLista de: ditas! !

!ImperiumVigiaDeRam methodsFor: 'rodar'!
roda: segundos
	"Passadas de intervalo em intervalo por tanto tempo; para vigília longa fica o ram_guarda.ps1. Answer as linhas."
	| fim todas |
	fim := Time millisecondClockValue + (segundos * 1000).
	todas := ImperiumLista new.
	[[todas addAll: self passo. Time millisecondClockValue + (intervalo * 1000) < fim]
		whileTrue: [(Delay forMilliseconds: (intervalo * 1000) rounded) wait]] ensure: [self solta].
	^todas! !

!ImperiumVigiaDeRam methodsFor: 'rodar'!
solta
	"Retoma já o que este vigia deixou pausado. Answer o pid, ou nil se não havia"
	| p |
	p := suspenso ifNil: [^nil].
	suspenso := nil.
	valendo ifTrue: [
		[p retoma] on: Error do: [:e | e return: nil].
		(ImperiumCaminho existe: arquivoDeSuspensos) ifTrue: [arquivoDeSuspensos asFileEntry delete]].
	^p pid! !

!ImperiumVigiaDeRam methodsFor: 'private'!
passoDeCpu: nomeados as: agora em: ditas
	"mesma ordem do ram_guarda.ps1: mede, retoma quem cumpriu 20 s, e só então decide pausar"
	| media maior delta |
	historico add: leitorDeCpu value.
	[historico size > 6] whileTrue: [historico removeFirst].
	media := (historico inject: 0 into: [:a :b | a + b]) / historico size.
	maior := nil. delta := 0.
	nomeados do: [:p | | d |
		temposDeCpu at: p pid ifPresent: [:t |
			d := p cpuSegundos - t.
			(d > delta and: [suspenso isNil or: [suspenso pid ~= p pid]]) ifTrue: [delta := d. maior := p]].
		temposDeCpu at: p pid put: p cpuSegundos].
	(suspenso notNil and: [agora >= retomaEm]) ifTrue: [ | pid |
		pid := self solta.
		ditas add: (valendo ifTrue: [''] ifFalse: ['ENSAIO, nada pausado: ']) , 'RETOMADO: pid ' , pid printString , ' (CPU media agora ' , (ImperiumRam inteiro: media) , ' %)'].
	cpuAcima := (historico size >= 4 and: [media >= cpuMax]) ifTrue: [cpuAcima + 1] ifFalse: [0].
	(cpuAcima >= 2 and: [suspenso isNil]) ifTrue: [
		maior
			ifNotNil: [ditas add: (self pausa: maior ate: agora + 20 dizendo:
				'PAUSA CPU: media ' , (ImperiumRam inteiro: media) , ' %: suspenso por 20 s ' , maior nome , ' pid ' , maior pid printString)]
			ifNil: [(cpuSemAlvo isNil or: [agora - cpuSemAlvo >= 600]) ifTrue: [
				ditas add: 'CPU ALTA: media ' , (ImperiumRam inteiro: media) , ' %: nenhum processo de trabalho dos agentes usando CPU (o consumo e de outros programas)'.
				cpuSemAlvo := agora]].
		cpuAcima := 0]! !

!ImperiumVigiaDeRam methodsFor: 'private'!
passoDeRam: r alvos: nomeados as: agora em: ditas
	acima := r pct >= corte ifTrue: [acima + 1] ifFalse: [0].
	r pct >= alerta
		ifTrue: [
			(emAlerta not or: [ultimoAviso isNil or: [agora - ultimoAviso >= 120]]) ifTrue: [
				ditas add: 'ALERTA: ' , r texto. ultimoAviso := agora].
			emAlerta := true]
		ifFalse: [
			(emAlerta and: [r pct < (alerta - 3)]) ifTrue: [ditas add: 'NORMAL: ' , r texto. emAlerta := false]].
	(nomeados select: [:p | p bytesPrivados > tetoPrivado]) do: [:p |
		ditas add: (self encerra: p dizendo: 'CORTE POR PROCESSO: ' , p nome , ' pid ' , p pid printString , ' com ' , (ImperiumBr de: p privadoMb) , ' MB reservados')].
	acima >= 2 ifTrue: [ | alvo pct |
		pct := (ImperiumBr de: r pct asFloat casas: 1) , ' %'.
		nomeados isEmpty
			ifTrue: [(ultimoSemAlvo isNil or: [agora - ultimoSemAlvo >= 600]) ifTrue: [
				ditas add: 'ACIMA DO CORTE: ' , pct , ': nenhum processo de trabalho dos agentes no ar (o consumo e de outros programas)'.
				ultimoSemAlvo := agora]]
			ifFalse: [
				alvo := nomeados first.
				ditas add: (self encerra: alvo dizendo: 'CORTE: ' , pct , ': encerrado ' , alvo nome , ' pid ' , alvo pid printString , ' (' , (ImperiumBr de: alvo privadoMb) , ' MB reservados)')].
		acima := 0]! !

!ImperiumVigiaDeRam methodsFor: 'private'!
pausa: p ate: hora dizendo: umaLinha
	"o pid vai para o arquivo antes da pausa: se este servidor cair, o ImperiumRam retoma acha"
	valendo ifFalse: [suspenso := p. retomaEm := hora. ^'ENSAIO, nada pausado: ' , umaLinha].
	^[(ImperiumArquivo em: arquivoDeSuspensos) acrescentarLinha: p pid printString.
	  p suspendeValendo. suspenso := p. retomaEm := hora. umaLinha]
		on: Error do: [:e | e return: umaLinha , ' [falhou: ' , e messageText asString , ']']! !

!ImperiumVigiaDeRam methodsFor: 'private'!
encerra: p dizendo: umaLinha
	valendo ifFalse: [^'ENSAIO, nada encerrado: ' , umaLinha].
	^[p encerraArvoreValendo. umaLinha] on: Error do: [:e | e return: umaLinha , ' [falhou: ' , e messageText asString , ']']! !

!ImperiumVigiaDeRam methodsFor: 'private'!
anota: umaLinha
	arquivoDeLog ifNil: [^self].
	(ImperiumArquivo em: arquivoDeLog) acrescentarLinha: (ImperiumAmbienteWin agoraEmTexto) , ' ' , umaLinha! !

!ImperiumVigiaDeRam methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'ImperiumVigiaDeRam alerta '; print: alerta; nextPutAll: ' %, corte '; print: corte; nextPutAll: ' %, CPU '; print: cpuMax; nextPutAll: ' %, ';
		nextPutAll: (valendo ifTrue: ['VALENDO'] ifFalse: ['ensaio'])! !
