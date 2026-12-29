'Imperium-Ambiente-Agendador: leitura do Agendador do Windows (ImperiumAgendador, ImperiumTarefa) e planos de mudança que só gravam com ordem explícita (ImperiumPlanoDeTarefas). Converte dias_uteis_agendador.ps1, oculta_janelas_agendador.ps1 e pausa_agentes_um_dia.ps1. 27/12/2026.'!

Object subclass: #ImperiumXmlTarefa
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Ambiente'!

Object subclass: #ImperiumTarefa
	instanceVariableNames: 'caminho estado ativa proxima ultima resultado xml'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Ambiente'!

Object subclass: #ImperiumAgendador
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Ambiente'!

Object subclass: #ImperiumMudancaDeTarefa
	instanceVariableNames: 'tarefa linhas xmlNovo comando'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Ambiente'!

Object subclass: #ImperiumPlanoDeTarefas
	instanceVariableNames: 'titulo mudancas valendo executor'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Ambiente'!

!ImperiumXmlTarefa commentStamp: 'W20 27/Dec/2026' prior: 0!
Só lado da classe: recorta elementos do XML que o Agendador exporta, sem remontar o documento (o que não muda fica byte a byte como estava).!

!ImperiumTarefa commentStamp: 'W20 27/Dec/2026' prior: 0!
Uma tarefa do Agendador, lida (nunca gravada por aqui).
	nome caminho estado ativa proxima ultima resultado xml comandos gatilhos problemas
	ImperiumTarefa xml: textoXml     lê um XML exportado, sem passar pelo Agendador!

!ImperiumAgendador commentStamp: 'W20 27/Dec/2026' prior: 0!
Agendador do Windows, SÓ LEITURA, e planos de mudança.
	ImperiumAgendador agentes.                    as tarefas que chamam o claude
	ImperiumAgendador tarefa: 'Minha tarefa'.
	ImperiumAgendador confere.                    fim de semana, janela
	ImperiumAgendador diasUteis / semJanela / pausar / reativar   -> ImperiumPlanoDeTarefas (ensaio)
	ImperiumAgendador exporta: pasta.             XML de cada tarefa, para backup!

!ImperiumMudancaDeTarefa commentStamp: 'W20 27/Dec/2026' prior: 0!
Um item do plano: a tarefa, o texto do que muda e o XML novo ou o comando.!

!ImperiumPlanoDeTarefas commentStamp: 'W20 27/Dec/2026' prior: 0!
Mudanças no Agendador ainda não feitas.
	texto       o que mudaria          comandos: pasta     os comandos do PowerShell
	gravaEm: pasta      <tarefa>.antes.xml, <tarefa>.depois.xml e aplica.ps1; o Agendador não é tocado
	aplicaCom: pasta    em ensaio só descreve; depois de "valendo", grava os arquivos e roda os comandos!

!ImperiumXmlTarefa class methodsFor: 'recortar'!
faixaDe: tag em: x desde: inicio
	"{início. fim. início do conteúdo. fim do conteúdo} do primeiro elemento com este nome a partir de inicio; nil se não houver"
	| i j abre fecha nivel k p |
	abre := '<' , tag.
	fecha := '</' , tag , '>'.
	i := inicio.
	[i := x indexOfSubCollection: abre startingAt: i ifAbsent: [^nil].
	 ' />' includes: (x at: i + abre size ifAbsent: [$ ])] whileFalse: [i := i + 1].
	j := x indexOf: $> startingAt: i ifAbsent: [^nil].
	(x at: j - 1) = $/ ifTrue: [^{i. j. j + 1. j}].
	nivel := 1.
	p := j + 1.
	[nivel > 0] whileTrue: [
		k := x indexOfSubCollection: fecha startingAt: p ifAbsent: [^nil].
		nivel := nivel - 1.
		[p := x indexOfSubCollection: abre startingAt: p ifAbsent: [0].
		 p > 0 and: [p < k]] whileTrue: [
			((' />' includes: (x at: p + abre size)) and: [(x at: (x indexOf: $> startingAt: p) - 1) ~= $/]) ifTrue: [nivel := nivel + 1].
			p := p + 1].
		p := k + fecha size].
	^{i. k + fecha size - 1. j + 1. k - 1}! !

!ImperiumXmlTarefa class methodsFor: 'recortar'!
faixaDe: tag em: x
	^self faixaDe: tag em: x desde: 1! !

!ImperiumXmlTarefa class methodsFor: 'recortar'!
conteudo: tag em: x
	"texto cru dentro do primeiro elemento; nil se não houver"
	^(self faixaDe: tag em: x) ifNotNil: [:f | x copyFrom: f third to: f last]! !

!ImperiumXmlTarefa class methodsFor: 'recortar'!
valor: tag em: x
	"como conteudo:em:, com &amp; e companhia desfeitos"
	^(self conteudo: tag em: x) ifNotNil: [:t | self solta: t]! !

!ImperiumXmlTarefa class methodsFor: 'recortar'!
filhos: x
	"os elementos de primeiro nível de um trecho, crus"
	| lista i f |
	lista := OrderedCollection new.
	i := 1.
	[(i := x indexOf: $< startingAt: i ifAbsent: [0]) > 0] whileTrue: [
		f := self faixaDe: (self nomeEm: x desde: i) em: x desde: i.
		f ifNil: [^ImperiumErro signal: 'ImperiumXmlTarefa: elemento sem fim no XML da tarefa'].
		lista add: (x copyFrom: i to: f second).
		i := f second + 1].
	^lista! !

!ImperiumXmlTarefa class methodsFor: 'recortar'!
nomeEm: x desde: i
	| j |
	j := i + 1.
	[' />
	' includes: (x at: j)] whileFalse: [j := j + 1].
	^x copyFrom: i + 1 to: j - 1! !

!ImperiumXmlTarefa class methodsFor: 'recortar'!
troca: tag em: x por: novo
	"x com o primeiro elemento inteiro trocado pelo texto novo"
	| f |
	f := self faixaDe: tag em: x.
	^(x copyFrom: 1 to: f first - 1) , novo , (x copyFrom: f second + 1 to: x size)! !

!ImperiumXmlTarefa class methodsFor: 'recortar'!
trocaConteudo: tag em: x por: novo
	| f |
	f := self faixaDe: tag em: x.
	^(x copyFrom: 1 to: f third - 1) , novo , (x copyFrom: f last + 1 to: x size)! !

!ImperiumXmlTarefa class methodsFor: 'recortar'!
solta: t
	| r |
	(t includes: $&) ifFalse: [^t].
	r := t.
	#(('&lt;' '<') ('&gt;' '>') ('&quot;' '"') ('&apos;' '''') ('&amp;' '&')) do: [:p | r := r copyReplaceAll: p first with: p last].
	^r! !

!ImperiumXmlTarefa class methodsFor: 'tempo'!
minutosDe: duracao
	"PT10M, PT1H30M, P1D -> minutos"
	| n total dia |
	total := 0. n := 0. dia := true.
	duracao do: [:c |
		c isDigit ifTrue: [n := n * 10 + c digitValue] ifFalse: [
			c = $T ifTrue: [dia := false].
			c = $D ifTrue: [total := total + (n * 1440)].
			c = $H ifTrue: [total := total + (n * 60)].
			c = $M ifTrue: [dia ifTrue: [^ImperiumErro signal: 'duração em meses não é tratada: ' , duracao]. total := total + n].
			c = $S ifTrue: [total := total + (n / 60)].
			n := 0]].
	^total! !

!ImperiumXmlTarefa class methodsFor: 'tempo'!
horaDe: inicio
	"'HH:mm' local de um StartBoundary; com Z ou outro fuso, converte para a hora daqui; '' se vazio"
	| corpo fuso minutos |
	inicio isNil ifTrue: [^''].
	corpo := inicio copyFrom: 12 to: 16.
	fuso := inicio copyFrom: 20 to: inicio size.
	(fuso includes: $.) ifTrue: [fuso := fuso select: [:c | c ~= $.]].
	fuso isEmpty ifTrue: [^corpo].
	minutos := (corpo copyFrom: 1 to: 2) asNumber * 60 + (corpo copyFrom: 4 to: 5) asNumber.
	minutos := minutos - (self fusoEmMinutos: fuso) + self fusoLocal.
	minutos := minutos \\ 1440.
	^(ImperiumTexto dois: minutos // 60) , ':' , (ImperiumTexto dois: minutos \\ 60)! !

!ImperiumXmlTarefa class methodsFor: 'tempo'!
fusoLocal
	"minutos em relação ao UTC (-180 aqui)"
	^DateAndTime localOffset totalSeconds // 60! !

!ImperiumXmlTarefa class methodsFor: 'tempo'!
fusoEmMinutos: t
	"'Z', '-03:00', '1234567-03:00' (fração antes)"
	| i s |
	(t endsWith: 'Z') ifTrue: [^0].
	i := t findFirst: [:c | c = $+ or: [c = $-]].
	i = 0 ifTrue: [^self fusoLocal].
	s := (t copyFrom: i + 1 to: i + 2) asNumber * 60 + (t copyFrom: i + 4 to: i + 5) asNumber.
	^(t at: i) = $- ifTrue: [s negated] ifFalse: [s]! !

!ImperiumTarefa class methodsFor: 'criar'!
xml: umTexto
	"de um XML exportado; o nome sai do URI"
	^self new setXml: umTexto! !

!ImperiumTarefa class methodsFor: 'criar'!
arquivo: umCaminho
	"de um .xml exportado (UTF-16 ou UTF-8)"
	^self xml: (ImperiumArquivo em: umCaminho) texto! !

!ImperiumTarefa class methodsFor: 'criar'!
de: com
	"do objeto IRegisteredTask"
	^self new setCom: com! !

!ImperiumTarefa methodsFor: 'private'!
setXml: umTexto
	xml := umTexto.
	caminho := (ImperiumXmlTarefa valor: 'URI' em: xml) ifNil: ['\?'].
	ativa := (ImperiumXmlTarefa valor: 'Enabled' em: ((ImperiumXmlTarefa conteudo: 'Settings' em: xml) ifNil: [''])) ~= 'false'.
	estado := ativa ifTrue: [3] ifFalse: [1]! !

!ImperiumTarefa methodsFor: 'private'!
setCom: com
	caminho := com ler: 'Path'.
	estado := com ler: 'State'.
	ativa := com ler: 'Enabled'.
	proxima := self data: (com ler: 'NextRunTime').
	ultima := self data: (com ler: 'LastRunTime').
	resultado := com ler: 'LastTaskResult'.
	xml := com ler: 'Xml'! !

!ImperiumTarefa methodsFor: 'private'!
data: d
	"o Agendador usa 1899 e 1999 para nunca"
	^(d isNil or: [d yearNumber < 2000]) ifTrue: [nil] ifFalse: [d]! !

!ImperiumTarefa methodsFor: 'acesso'!
caminho
	^caminho! !

!ImperiumTarefa methodsFor: 'acesso'!
nome
	^caminho copyFrom: (caminho findLast: [:c | c = $\]) + 1 to: caminho size! !

!ImperiumTarefa methodsFor: 'acesso'!
pasta
	"com a barra no fim, como o TaskPath do PowerShell"
	^caminho copyFrom: 1 to: (caminho findLast: [:c | c = $\])! !

!ImperiumTarefa methodsFor: 'acesso'!
xml
	^xml! !

!ImperiumTarefa methodsFor: 'acesso'!
ativa
	^ativa! !

!ImperiumTarefa methodsFor: 'acesso'!
rodando
	^estado = 4! !

!ImperiumTarefa methodsFor: 'acesso'!
estado
	^#('desconhecido' 'desabilitada' 'na fila' 'pronta' 'rodando') at: estado + 1 ifAbsent: ['?']! !

!ImperiumTarefa methodsFor: 'acesso'!
proxima
	"próxima execução (DateAndTime); nil se não houver ou se a tarefa estiver desabilitada"
	^ativa ifTrue: [proxima] ifFalse: [nil]! !

!ImperiumTarefa methodsFor: 'acesso'!
ultima
	^ultima! !

!ImperiumTarefa methodsFor: 'acesso'!
resultado
	^resultado! !

!ImperiumTarefa methodsFor: 'acoes'!
acoes
	"{comando. argumentos. pasta} de cada ação; ação que não é programa traz comando e argumentos vazios"
	^(ImperiumXmlTarefa filhos: ((ImperiumXmlTarefa conteudo: 'Actions' em: xml) ifNil: [''])) collect: [:a |
		{(ImperiumXmlTarefa valor: 'Command' em: a) ifNil: ['']. (ImperiumXmlTarefa valor: 'Arguments' em: a) ifNil: ['']. ImperiumXmlTarefa valor: 'WorkingDirectory' em: a}]! !

!ImperiumTarefa methodsFor: 'acoes'!
ehDeAgente
	"a ação cita o claude (mesmo critério do dias_uteis_agendador.ps1)"
	^self acoes anySatisfy: [:a | (a first , ' ' , a second) asLowercase includesSubString: 'claude']! !

!ImperiumTarefa methodsFor: 'acoes'!
abreJanela
	"programa de console sem o conhost --headless: o Windows Terminal mostraria uma janela"
	^self acoes anySatisfy: [:a | | c |
		c := (ImperiumCaminho nome: a first) asLowercase.
		(#('powershell' 'powershell.exe' 'pwsh.exe' 'cmd' 'cmd.exe' 'python' 'python.exe' 'conhost.exe' 'wt.exe') includes: c)
			and: [((c = 'conhost.exe') and: [a second asLowercase includesSubString: '--headless']) not]]! !

!ImperiumTarefa methodsFor: 'gatilhos'!
gatilhos
	"os gatilhos crus (XML)"
	^ImperiumXmlTarefa filhos: ((ImperiumXmlTarefa conteudo: 'Triggers' em: xml) ifNil: [''])! !

!ImperiumTarefa methodsFor: 'gatilhos'!
resumoDosGatilhos
	^String streamContents: [:ws |
		self gatilhos do: [:g | ws nextPutAll: (self resumoDe: g)] separatedBy: [ws nextPutAll: '; ']]! !

!ImperiumTarefa methodsFor: 'gatilhos'!
resumoDe: g
	| hora rep dias |
	hora := self horaDe: g.
	rep := self repeticaoDe: g.
	^(ImperiumXmlTarefa conteudo: 'ScheduleByDay' em: g)
		ifNotNil: ['diário ' , hora]
		ifNil: [
			dias := self diasDe: g.
			dias
				ifNotNil: [ | n |
					n := (ImperiumXmlTarefa valor: 'WeeksInterval' em: g) ifNil: ['1'].
					(self diasCurtos: dias) , ' ' , hora , (n = '1' ifTrue: [''] ifFalse: [' a cada ' , n , ' semanas']) , (rep ifNil: [''] ifNotNil: [:r | ' a cada ' , r , ' min'])]
				ifNil: [
					(g beginsWith: '<TimeTrigger')
						ifTrue: [rep ifNil: ['uma vez ' , hora] ifNotNil: [:r | 'a cada ' , r , ' min, sem dia']]
						ifFalse: [ | n |
							n := ImperiumXmlTarefa nomeEm: g desde: 1.
							n = 'LogonTrigger' ifTrue: ['no logon'] ifFalse: [n]]]]! !

!ImperiumTarefa methodsFor: 'gatilhos'!
horaDe: g
	^ImperiumXmlTarefa horaDe: (ImperiumXmlTarefa valor: 'StartBoundary' em: g)! !

!ImperiumTarefa methodsFor: 'gatilhos'!
repeticaoDe: g
	"minutos, em texto; nil sem repetição"
	| r i m |
	r := ImperiumXmlTarefa conteudo: 'Repetition' em: g.
	r ifNil: [^nil].
	i := ImperiumXmlTarefa valor: 'Interval' em: r.
	i ifNil: [^nil].
	m := ImperiumXmlTarefa minutosDe: i.
	^m isInteger ifTrue: [m printString] ifFalse: [m asFloat printString]! !

!ImperiumTarefa methodsFor: 'gatilhos'!
diasDe: g
	"nomes em inglês, de domingo a sábado; nil se o gatilho não é semanal"
	| s d |
	s := ImperiumXmlTarefa conteudo: 'ScheduleByWeek' em: g.
	s ifNil: [^nil].
	d := (ImperiumXmlTarefa conteudo: 'DaysOfWeek' em: s) ifNil: [''].
	^ImperiumAgendador dias select: [:n | d includesSubString: '<' , n]! !

!ImperiumTarefa methodsFor: 'gatilhos'!
diasCurtos: dias
	dias asArray = ImperiumAgendador diasUteisEmIngles ifTrue: [^'seg-sex'].
	dias size = 7 ifTrue: [^'todo dia'].
	^String streamContents: [:ws |
		dias do: [:d | ws nextPutAll: (#('dom' 'seg' 'ter' 'qua' 'qui' 'sex' 'sab') at: (ImperiumAgendador dias indexOf: d))] separatedBy: [ws nextPut: $,]]! !

!ImperiumTarefa methodsFor: 'gatilhos'!
rodaNoFimDeSemana
	"tem gatilho por calendário ou repetição que dispara sábado ou domingo"
	^self gatilhos anySatisfy: [:g | | d |
		d := self diasDe: g.
		d
			ifNotNil: [(d includes: 'Sunday') or: [d includes: 'Saturday']]
			ifNil: [(ImperiumXmlTarefa conteudo: 'ScheduleByDay' em: g) notNil
				or: [(g beginsWith: '<TimeTrigger') and: [(self repeticaoDe: g) notNil]]]]! !

!ImperiumTarefa methodsFor: 'consultar'!
problemas
	"o que foge das regras das rotinas: fim de semana, janela"
	| p |
	p := OrderedCollection new.
	self rodaNoFimDeSemana ifTrue: [p add: 'roda no fim de semana'].
	self abreJanela ifTrue: [p add: 'abre janela'].
	^p asArray! !

!ImperiumTarefa methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: self nome; nextPutAll: ' ('; nextPutAll: self estado; nextPutAll: ', '; nextPutAll: self resumoDosGatilhos.
	self proxima ifNotNil: [:d | aStream nextPutAll: ', próxima '; nextPutAll: (ImperiumTexto data: d)].
	aStream nextPut: $)! !

!ImperiumAgendador class methodsFor: 'consultar'!
tarefas
	"ImperiumLista de todas as tarefas (menos as da pasta \Microsoft, que são do Windows)"
	| lista |
	lista := ImperiumLista new.
	self comPastas: [:p | (((p ler: 'Path') = '\Microsoft') or: [(p ler: 'Path') beginsWith: '\Microsoft\']) not] do: [:t | lista add: (ImperiumTarefa de: t)].
	^lista! !

!ImperiumAgendador class methodsFor: 'consultar'!
agentes
	"as tarefas cuja ação cita o claude"
	^self tarefas select: [:t | t ehDeAgente]! !

!ImperiumAgendador class methodsFor: 'consultar'!
tarefa: umNome
	"pelo nome ou pelo caminho (\pasta\nome); ImperiumErro se não houver"
	| caminho i |
	caminho := (umNome beginsWith: '\') ifTrue: [umNome] ifFalse: ['\' , umNome].
	i := caminho findLast: [:c | c = $\].
	^self comServico: [:s |
		[ImperiumTarefa de: ((s chamar: 'GetFolder' com: {i = 1 ifTrue: ['\'] ifFalse: [caminho copyFrom: 1 to: i - 1]}) chamar: 'GetTask' com: {caminho copyFrom: i + 1 to: caminho size})]
			on: ImperiumComErro do: [:e | ImperiumErro signal: 'ImperiumAgendador: não achei a tarefa ' , caminho]]! !

!ImperiumAgendador class methodsFor: 'consultar'!
existe: umNome
	^[self tarefa: umNome. true] on: ImperiumErro do: [:e | e return: false]! !

!ImperiumAgendador class methodsFor: 'consultar'!
quadro
	"tabela das tarefas de agente: nome, estado, gatilhos, próxima e última execução, problemas"
	^self quadroDe: self agentes! !

!ImperiumAgendador class methodsFor: 'consultar'!
quadroDe: lista
	^ImperiumTabela colunas: #('tarefa' 'estado' 'gatilhos' 'proxima' 'ultima' 'problemas') linhas: (lista asArray collect: [:t |
		{t nome. t estado. t resumoDosGatilhos.
		 t proxima ifNil: [''] ifNotNil: [:d | ImperiumTexto data: d].
		 t ultima ifNil: [''] ifNotNil: [:d | ImperiumTexto data: d].
		 self junta: t problemas com: ', '}])! !

!ImperiumAgendador class methodsFor: 'consultar'!
confere
	"uma linha se tudo segue as regras; senão, uma linha por tarefa fora delas"
	| lista ruins |
	lista := self agentes.
	ruins := lista select: [:t | t problemas notEmpty].
	ruins isEmpty ifTrue: [^'OK: ' , lista size printString , ' tarefas de agente, nenhuma no fim de semana, nenhuma com janela'].
	^self junta: (ruins collect: [:t | t nome , ': ' , (self junta: t problemas com: ', ')]) com: (String with: Character lf)! !

!ImperiumAgendador class methodsFor: 'consultar'!
exporta: umaPasta
	"grava o XML de cada tarefa de agente (UTF-16, como o Export-ScheduledTask); não sobrescreve. Answer quantas."
	^self exporta: self agentes em: umaPasta! !

!ImperiumAgendador class methodsFor: 'consultar'!
exporta: lista em: umaPasta
	ImperiumCaminho garantePasta: umaPasta.
	lista do: [:t | self gravaXml: t xml em: (ImperiumCaminho junta: umaPasta com: (self nomeDeArquivo: t nome) , '.xml')].
	^lista size! !

!ImperiumAgendador class methodsFor: 'planejar'!
diasUteis
	"gatilho diário ou de repetição, e semanal com sábado ou domingo, viram segunda a sexta"
	^self diasUteisDe: self agentes! !

!ImperiumAgendador class methodsFor: 'planejar'!
diasUteisDe: lista
	^ImperiumPlanoDeTarefas titulo: 'gatilhos só de segunda a sexta' mudancas: (lista asArray collect: [:t | self mudancaDeDias: t])! !

!ImperiumAgendador class methodsFor: 'planejar'!
semJanela
	"powershell que chama roda_*.ps1 passa a rodar pelo conhost --headless"
	^self semJanelaDe: self tarefas! !

!ImperiumAgendador class methodsFor: 'planejar'!
semJanelaDe: lista
	^ImperiumPlanoDeTarefas titulo: 'ação sem janela' mudancas: ((lista asArray collect: [:t | self mudancaDeJanela: t]) reject: [:m | m isNil])! !

!ImperiumAgendador class methodsFor: 'planejar'!
pausar
	"desabilita as tarefas de agente que estão ativas e marca a volta para amanhã, 00h05"
	^self pausar: self nomesDosAgentes ate: self amanhaCedo! !

!ImperiumAgendador class methodsFor: 'planejar'!
amanhaCedo
	^(DateAndTime now + (Duration days: 1)) dayMonthYearDo: [:d :m :a |
		DateAndTime year: a month: m day: d hour: 0 minute: 5 second: 0]! !

!ImperiumAgendador class methodsFor: 'planejar'!
nomesDosAgentes
	"os nomes das tarefas de agente (as que citam o claude), na ordem do Agendador"
	^(self agentes collect: [:t | t nome]) asArray! !

!ImperiumAgendador class methodsFor: 'planejar'!
pausar: nomes ate: umaData
	"A volta reabilita só o que estava ativo agora: tarefa mantida desligada continua desligada."
	| m ativas todas |
	todas := self tarefas.
	m := OrderedCollection new.
	ativas := OrderedCollection new.
	nomes do: [:n | | t |
		t := todas detect: [:x | x nome = n] ifNone: [nil].
		t
			ifNil: [m add: (ImperiumMudancaDeTarefa tarefa: nil linhas: {'nao encontrada: ' , n})]
			ifNotNil: [
				t ativa
					ifFalse: [m add: (ImperiumMudancaDeTarefa tarefa: t linhas: {'já desabilitada (continua assim depois da volta): ' , n})]
					ifTrue: [
						ativas add: n.
						m add: ((ImperiumMudancaDeTarefa tarefa: t linhas: ((t rodando ifTrue: [{'interrompe: ' , n}] ifFalse: [#()]) , {'desabilita: ' , n}))
							comando: (t rodando ifTrue: ['Stop-ScheduledTask -TaskName ' , (self cita: n) , '; '] ifFalse: ['']) , 'Disable-ScheduledTask -TaskName ' , (self cita: n) , ' | Out-Null')]]].
	ativas isEmpty ifFalse: [
		m add: ((ImperiumMudancaDeTarefa tarefa: nil linhas: {'volta marcada para ' , (ImperiumTexto data: umaData) , ': ' , (self junta: ativas com: ', ')})
			comando: (self comandoDaVolta: ativas em: umaData))].
	^ImperiumPlanoDeTarefas titulo: 'pausa das tarefas de agente' mudancas: m! !

!ImperiumAgendador class methodsFor: 'planejar'!
reativar
	"todas as tarefas de agente que estão desligadas; para voltar só algumas, reativar: nomes"
	^self reativar: self nomesDosAgentes! !

!ImperiumAgendador class methodsFor: 'planejar'!
reativar: nomes
	| todas m |
	todas := self tarefas.
	m := OrderedCollection new.
	nomes do: [:n | | t |
		t := todas detect: [:x | x nome = n] ifNone: [nil].
		(t notNil and: [t ativa not]) ifTrue: [
			m add: ((ImperiumMudancaDeTarefa tarefa: t linhas: {'reabilita: ' , n}) comando: 'Enable-ScheduledTask -TaskName ' , (self cita: n) , ' | Out-Null')]].
	(todas anySatisfy: [:t | t nome = self nomeDaVolta]) ifTrue: [
		m add: ((ImperiumMudancaDeTarefa tarefa: nil linhas: {'apaga a tarefa ' , self nomeDaVolta}) comando: 'Unregister-ScheduledTask -TaskName ' , (self cita: self nomeDaVolta) , ' -Confirm:$false')].
	^ImperiumPlanoDeTarefas titulo: 'volta das tarefas de agente' mudancas: m! !

!ImperiumAgendador class methodsFor: 'validar'!
valida: umXml
	"O próprio Windows lê o XML numa definição em memória (nada é registrado). Answer true ou o motivo."
	^self comServico: [:s |
		[(s chamar: 'NewTask' com: {0}) gravar: 'XmlText' valor: umXml. true] on: ImperiumComErro do: [:e | e return: e messageText]]! !

!ImperiumAgendador class methodsFor: 'validar'!
normaliza: umXml
	"o XML como o Windows o reescreve, sem registrar"
	^self comServico: [:s | | d |
		d := s chamar: 'NewTask' com: {0}.
		d gravar: 'XmlText' valor: umXml.
		d ler: 'XmlText']! !

!ImperiumAgendador class methodsFor: 'dias'!
dias
	^#('Sunday' 'Monday' 'Tuesday' 'Wednesday' 'Thursday' 'Friday' 'Saturday')! !

!ImperiumAgendador class methodsFor: 'dias'!
diasUteisEmIngles
	^#('Monday' 'Tuesday' 'Wednesday' 'Thursday' 'Friday')! !

!ImperiumAgendador class methodsFor: 'private'!
mudancaDeDias: t
	"gatilho por gatilho; o que não muda fica com o texto original"
	| linhas novos mudou xml |
	linhas := OrderedCollection new.
	mudou := false.
	novos := t gatilhos collect: [:g | | hora dias uteis rep n novo |
		hora := t horaDe: g.
		dias := t diasDe: g.
		novo := g.
		dias
			ifNotNil: [
				((dias includes: 'Sunday') or: [dias includes: 'Saturday'])
					ifTrue: [
						uteis := dias reject: [:d | d = 'Sunday' or: [d = 'Saturday']].
						uteis isEmpty
							ifTrue: [linhas add: '  ' , t nome , ': semanal ' , hora , ' só no fim de semana: mantido, decidir à mão']
							ifFalse: [
								novo := ImperiumXmlTarefa trocaConteudo: 'DaysOfWeek' em: g por: (self tagsDosDias: uteis).
								(ImperiumXmlTarefa valor: 'WeeksInterval' em: g) = '1' ifTrue: [novo := self comecaHoje: novo].
								mudou := true.
								linhas add: '  ' , t nome , ': semanal ' , hora , ' com sabado/domingo -> ' , (self junta: uteis com: ',') , ' ' , hora]]
					ifFalse: [linhas add: '  ' , t nome , ': semanal ' , hora , ' ja so em dia util (' , (self junta: dias com: ',') , ')']]
			ifNil: [
				(ImperiumXmlTarefa faixaDe: 'ScheduleByDay' em: g)
					ifNotNil: [
						novo := self comecaHoje: (ImperiumXmlTarefa troca: 'ScheduleByDay' em: g por: self semanaUtil).
						mudou := true.
						linhas add: '  ' , t nome , ': diario ' , hora , ' -> seg-sex ' , hora]
					ifNil: [
						(g beginsWith: '<TimeTrigger')
							ifTrue: [
								rep := t repeticaoDe: g.
								rep
									ifNil: [linhas add: '  ' , t nome , ': gatilho unico ' , hora , ' mantido']
									ifNotNil: [
										novo := self repeticaoNaSemana: g.
										mudou := true.
										linhas add: '  ' , t nome , ': repeticao a cada ' , rep , ' min sem fim -> seg-sex, a cada ' , rep , ' min o dia inteiro']]
							ifFalse: [
								n := ImperiumXmlTarefa nomeEm: g desde: 1.
								linhas add: '  ' , t nome , ': gatilho ' , (n = 'CalendarTrigger' ifTrue: ['MSFT_TaskTrigger'] ifFalse: ['MSFT_Task' , n]) , ' mantido']]].
		novo].
	mudou ifTrue: [xml := ImperiumXmlTarefa trocaConteudo: 'Triggers' em: t xml por: (self junta: novos com: '')].
	^(ImperiumMudancaDeTarefa tarefa: t linhas: linhas) xmlNovo: xml! !

!ImperiumAgendador class methodsFor: 'private'!
semanaUtil
	^'<ScheduleByWeek><WeeksInterval>1</WeeksInterval><DaysOfWeek>' , (self tagsDosDias: self diasUteisEmIngles) , '</DaysOfWeek></ScheduleByWeek>'! !

!ImperiumAgendador class methodsFor: 'private'!
tagsDosDias: lista
	^self junta: (lista collect: [:d | '<' , d , ' />']) com: ''! !

!ImperiumAgendador class methodsFor: 'private'!
hojeAs: hora
	"StartBoundary de hoje nesta hora, com o fuso local"
	| m |
	m := ImperiumXmlTarefa fusoLocal.
	^(DateAndTime now printString copyFrom: 1 to: 10) , 'T' , hora , ':00' , (m < 0 ifTrue: ['-'] ifFalse: ['+'])
		, (ImperiumTexto dois: m abs // 60) , ':' , (ImperiumTexto dois: m abs \\ 60)! !

!ImperiumAgendador class methodsFor: 'private'!
comecaHoje: g
	^ImperiumXmlTarefa trocaConteudo: 'StartBoundary' em: g por: (self hojeAs: (ImperiumXmlTarefa horaDe: (ImperiumXmlTarefa valor: 'StartBoundary' em: g)))! !

!ImperiumAgendador class methodsFor: 'private'!
repeticaoNaSemana: g
	"TimeTrigger com repetição -> CalendarTrigger de segunda a sexta a partir de 00h00, repetindo por um dia"
	| corpo intervalo |
	intervalo := ImperiumXmlTarefa valor: 'Interval' em: (ImperiumXmlTarefa conteudo: 'Repetition' em: g).
	corpo := ImperiumXmlTarefa conteudo: 'TimeTrigger' em: g.
	corpo := ImperiumXmlTarefa trocaConteudo: 'StartBoundary' em: corpo por: (self hojeAs: '00:00').
	corpo := ImperiumXmlTarefa troca: 'Repetition' em: corpo por: '<Repetition><Interval>' , intervalo , '</Interval><Duration>P1D</Duration><StopAtDurationEnd>true</StopAtDurationEnd></Repetition>'.
	^'<CalendarTrigger>' , corpo , self semanaUtil , '</CalendarTrigger>'! !

!ImperiumAgendador class methodsFor: 'private'!
mudancaDeJanela: t
	"nil quando a tarefa não é o caso"
	| acoes a xml f velho args |
	acoes := t acoes.
	acoes size = 1 ifFalse: [^nil].
	a := acoes first.
	((#('powershell' 'powershell.exe') includes: a first asLowercase) and: [self citaRoda: a second]) ifFalse: [^nil].
	f := ImperiumXmlTarefa faixaDe: 'Exec' em: t xml desde: (ImperiumXmlTarefa faixaDe: 'Actions' em: t xml) first.
	velho := t xml copyFrom: f first to: f second.
	args := ImperiumXmlTarefa conteudo: 'Arguments' em: velho.
	xml := ImperiumXmlTarefa trocaConteudo: 'Command' em: velho por: self conhost.
	xml := ImperiumXmlTarefa trocaConteudo: 'Arguments' em: xml por: '--headless powershell.exe ' , args.
	^(ImperiumMudancaDeTarefa tarefa: t linhas: {t nome , ': ' , self conhost , ' --headless powershell.exe ' , a second})
		xmlNovo: (t xml copyFrom: 1 to: f first - 1) , xml , (t xml copyFrom: f second + 1 to: t xml size)! !

!ImperiumAgendador class methodsFor: 'private'!
conhost
	^'C:\Windows\System32\conhost.exe'! !

!ImperiumAgendador class methodsFor: 'private'!
citaRoda: args
	"roda_<letras, números ou _>.ps1"
	| l i j |
	l := args asLowercase.
	i := 1.
	[(i := l indexOfSubCollection: 'roda_' startingAt: i ifAbsent: [0]) > 0] whileTrue: [
		j := i + 5.
		[j <= l size and: ['abcdefghijklmnopqrstuvwxyz_0123456789' includes: (l at: j)]] whileTrue: [j := j + 1].
		(j > (i + 5) and: [j + 3 <= l size and: [(l copyFrom: j to: j + 3) = '.ps1']]) ifTrue: [^true].
		i := i + 5].
	^false! !

!ImperiumAgendador class methodsFor: 'private'!
nomeDaVolta
	^'Reativa agentes (pausa de um dia)'! !

!ImperiumAgendador class methodsFor: 'private'!
comandoDaVolta: nomes em: umaData
	"registra a tarefa única que reabilita as que estavam ativas e se apaga; sem janela"
	| dentro |
	dentro := (self junta: (nomes collect: [:n | 'Enable-ScheduledTask -TaskName ' , (self cita: n) , ' | Out-Null']) com: '; ')
		, '; Unregister-ScheduledTask -TaskName ' , (self cita: self nomeDaVolta) , ' -Confirm:$false'.
	^'Register-ScheduledTask -TaskName ' , (self cita: self nomeDaVolta)
		, ' -Action (New-ScheduledTaskAction -Execute ' , (self cita: self conhost) , ' -Argument ' , (self cita: '--headless powershell.exe -NoProfile -ExecutionPolicy Bypass -EncodedCommand ' , (ImperiumWin32 base64: (ImperiumWin32 utf16SemZero: dentro)))
		, ') -Trigger (New-ScheduledTaskTrigger -Once -At ([datetime]' , (self cita: (umaData printString copyFrom: 1 to: 19))
		, ')) -Settings (New-ScheduledTaskSettingsSet -StartWhenAvailable -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries) -Force | Out-Null'! !

!ImperiumAgendador class methodsFor: 'private'!
cita: t
	"texto entre aspas simples do PowerShell"
	^'''' , (t copyReplaceAll: '''' with: '''''') , ''''! !

!ImperiumAgendador class methodsFor: 'private'!
junta: lista com: separador
	^String streamContents: [:ws | lista do: [:x | ws nextPutAll: x] separatedBy: [ws nextPutAll: separador]]! !

!ImperiumAgendador class methodsFor: 'private'!
nomeDeArquivo: nome
	^nome collect: [:c | ('\/:*?"<>|' includes: c) ifTrue: [$_] ifFalse: [c]]! !

!ImperiumAgendador class methodsFor: 'private'!
gravaXml: umTexto em: umCaminho
	"UTF-16 com BOM, como o cabeçalho do XML declara; não sobrescreve"
	| bytes |
	(ImperiumCaminho existe: umCaminho) ifTrue: [^ImperiumErro signal: 'já existe ' , umCaminho].
	bytes := #[16rFF 16rFE] , (ImperiumWin32 utf16SemZero: umTexto).
	umCaminho asFileEntry forceWriteStreamDo: [:s | s binary. s nextPutAll: bytes].
	^umCaminho! !

!ImperiumAgendador class methodsFor: 'private'!
comServico: umBloco
	"Schedule.Service dentro do próprio processo; os ponteiros são soltos no fim"
	| dono s |
	dono := Object new.
	^[s := ImperiumCom objeto: (ImperiumCom criaInstancia: (ImperiumCom clsidDe: 'Schedule.Service') contexto: 1) dono: dono.
	  s chamar: 'Connect'.
	  umBloco value: s]
		ensure: [ImperiumCom soltaDoDono: dono]! !

!ImperiumAgendador class methodsFor: 'private'!
comPastas: filtro do: umBloco
	"cada tarefa (inclusive oculta) de cada pasta que passa pelo filtro"
	self comServico: [:s | | fila |
		fila := OrderedCollection with: (s chamar: 'GetFolder' com: {'\'}).
		[fila isEmpty] whileFalse: [ | p |
			p := fila removeFirst.
			(p chamar: 'GetTasks' com: {1}) do: umBloco.
			(p chamar: 'GetFolders' com: {0}) do: [:f | (filtro value: f) ifTrue: [fila add: f]]]]! !

!ImperiumMudancaDeTarefa class methodsFor: 'criar'!
tarefa: t linhas: lista
	^self new setTarefa: t linhas: lista! !

!ImperiumMudancaDeTarefa methodsFor: 'private'!
setTarefa: t linhas: lista
	tarefa := t. linhas := lista asArray! !

!ImperiumMudancaDeTarefa methodsFor: 'acesso'!
tarefa
	^tarefa! !

!ImperiumMudancaDeTarefa methodsFor: 'acesso'!
linhas
	^linhas! !

!ImperiumMudancaDeTarefa methodsFor: 'acesso'!
xmlNovo
	^xmlNovo! !

!ImperiumMudancaDeTarefa methodsFor: 'acesso'!
xmlNovo: x
	xmlNovo := x! !

!ImperiumMudancaDeTarefa methodsFor: 'acesso'!
comando: c
	comando := c! !

!ImperiumMudancaDeTarefa methodsFor: 'acesso'!
muda
	^xmlNovo notNil or: [comando notNil]! !

!ImperiumMudancaDeTarefa methodsFor: 'acesso'!
arquivo: qual em: pasta
	^ImperiumCaminho junta: pasta com: (ImperiumAgendador nomeDeArquivo: tarefa nome) , '.' , qual , '.xml'! !

!ImperiumMudancaDeTarefa methodsFor: 'acesso'!
comandoEm: pasta
	"o comando do PowerShell; para XML novo, registra de novo a partir do .depois.xml"
	comando ifNotNil: [^comando].
	^'Register-ScheduledTask -TaskPath ' , (ImperiumAgendador cita: tarefa pasta) , ' -TaskName ' , (ImperiumAgendador cita: tarefa nome)
		, ' -Xml (Get-Content -LiteralPath ' , (ImperiumAgendador cita: (self arquivo: 'depois' em: pasta)) , ' -Raw) -Force | Out-Null'! !

!ImperiumMudancaDeTarefa methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: (ImperiumAgendador junta: linhas com: ' | ')! !

!ImperiumPlanoDeTarefas class methodsFor: 'criar'!
titulo: t mudancas: lista
	^self new setTitulo: t mudancas: lista! !

!ImperiumPlanoDeTarefas methodsFor: 'private'!
setTitulo: t mudancas: lista
	titulo := t. mudancas := lista asArray. valendo := false.
	executor := [:cmd | | r |
		r := (ImperiumProcesso preparaPowershell: '$ErrorActionPreference=''Stop''; ' , cmd) limite: 60; executa.
		r ok ifFalse: [ImperiumErro signal: 'o Agendador recusou: ' , (ImperiumNome curto: r erro em: 200)]]! !

!ImperiumPlanoDeTarefas methodsFor: 'consultar'!
mudancas
	"só as que mudam alguma coisa"
	^ImperiumLista de: (mudancas select: [:m | m muda])! !

!ImperiumPlanoDeTarefas methodsFor: 'consultar'!
todas
	^mudancas! !

!ImperiumPlanoDeTarefas methodsFor: 'consultar'!
linhas
	^mudancas inject: #() into: [:l :m | l , m linhas]! !

!ImperiumPlanoDeTarefas methodsFor: 'consultar'!
texto
	^self linhas isEmpty ifTrue: ['nada a mudar'] ifFalse: [ImperiumAgendador junta: self linhas com: (String with: Character lf)]! !

!ImperiumPlanoDeTarefas methodsFor: 'consultar'!
comandos: umaPasta
	^self mudancas asArray collect: [:m | m comandoEm: umaPasta]! !

!ImperiumPlanoDeTarefas methodsFor: 'consultar'!
valida
	"true se o Windows aceita todos os XML novos (lidos em memória); senão, o primeiro motivo"
	self mudancas do: [:m | m xmlNovo ifNotNil: [:x | | v |
		v := ImperiumAgendador valida: x.
		v == true ifFalse: [^m tarefa nome , ': ' , v]]].
	^true! !

!ImperiumPlanoDeTarefas methodsFor: 'gravar'!
gravaEm: umaPasta
	"antes, depois e os comandos num .ps1, para conferir ou rodar à mão. O Agendador não é tocado."
	ImperiumCaminho garantePasta: umaPasta.
	self mudancas do: [:m |
		m tarefa ifNotNil: [ImperiumAgendador gravaXml: m tarefa xml em: (m arquivo: 'antes' em: umaPasta)].
		m xmlNovo ifNotNil: [:x | ImperiumAgendador gravaXml: x em: (m arquivo: 'depois' em: umaPasta)]].
	self gravaComandosEm: umaPasta.
	^self mudancas size printString , ' mudanças em ' , umaPasta , ' (o Agendador não foi tocado)'! !

!ImperiumPlanoDeTarefas methodsFor: 'gravar'!
gravaComandosEm: umaPasta
	"UTF-8 com BOM: o PowerShell 5.1 leria os acentos errado sem ele"
	| arq |
	arq := ImperiumCaminho junta: umaPasta com: 'aplica.ps1'.
	(ImperiumCaminho existe: arq) ifTrue: [^ImperiumErro signal: 'já existe ' , arq].
	arq asFileEntry forceWriteStreamDo: [:s | s binary. s nextPutAll: #[16rEF 16rBB 16rBF] , (ImperiumWin32 utf8De: (ImperiumAgendador junta: (self comandos: umaPasta) com: (String with: Character cr with: Character lf)))].
	^arq! !

!ImperiumPlanoDeTarefas methodsFor: 'gravar'!
valendo
	"liberação explícita: o próximo aplicaCom: altera o Agendador"
	valendo := true! !

!ImperiumPlanoDeTarefas methodsFor: 'gravar'!
executor: umBloco
	"para ensaio: quem recebe cada comando no lugar do PowerShell"
	executor := umBloco! !

!ImperiumPlanoDeTarefas methodsFor: 'gravar'!
aplicaCom: umaPasta
	"Sem valendo, só descreve. Com valendo: confere que nenhuma tarefa mudou desde a leitura, valida, grava antes e depois na pasta e roda os comandos."
	| v |
	valendo ifFalse: [^'ENSAIO, o Agendador não foi tocado (falta valendo): ' , self mudancas size printString , ' mudanças'].
	self mudancas isEmpty ifTrue: [^'nada a mudar'].
	(v := self valida) == true ifFalse: [^ImperiumErro signal: 'o Windows não aceita o XML novo de ' , v].
	self mudancas do: [:m | m xmlNovo ifNotNil: [
		(ImperiumAgendador tarefa: m tarefa caminho) xml = m tarefa xml ifFalse: [^ImperiumErro signal: m tarefa nome , ' mudou no Agendador depois da leitura; refazer o plano']]].
	self gravaEm: umaPasta.
	(self comandos: umaPasta) do: [:c | executor value: c].
	^self mudancas size printString , ' mudanças aplicadas; o XML anterior está em ' , umaPasta! !

!ImperiumPlanoDeTarefas methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'ImperiumPlanoDeTarefas ('; nextPutAll: titulo; nextPutAll: '): '; print: self mudancas size; nextPutAll: ' mudanças, ';
		nextPutAll: (valendo ifTrue: ['VALENDO'] ifFalse: ['ensaio'])! !
