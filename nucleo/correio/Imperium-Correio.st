'Imperium-Correio: a mensagem de correio como dado (ImperiumMensagemDeCorreio), a mensagem recebida (ImperiumMensagemRecebida) e as mensagens prontas (ImperiumCorreio). Nada aqui fala com o Outlook. 27/12/2026.'!

Object subclass: #ImperiumMensagemDeCorreio
	instanceVariableNames: 'para assunto corpo formato anexos original'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Correio'!

Object subclass: #ImperiumMensagemRecebida
	instanceVariableNames: 'pasta classe remetente assunto quando anexos ref'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Correio'!

Object subclass: #ImperiumCorreio
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Correio'!

!ImperiumMensagemDeCorreio commentStamp: 'W23 27/Dec/2026' prior: 0!
Mensagem de correio montada como dado: para, assunto, corpo, formato (#texto ou #html), anexos e, se for resposta, a original (ImperiumMensagemRecebida). Montar não envia nem cria rascunho.
	(ImperiumMensagemDeCorreio para: 'a@b.c' assunto: 'x' corpo: 'y') anexar: 'C:\x\a.pdf'; confere
confere dá ImperiumErro se faltar corpo ou anexo, ou se os anexos passarem de 20 MB. O printString não mostra endereço, assunto nem texto. Quem envia, e só com a frase de confirmação, é o ImperiumOutlook.!

!ImperiumMensagemRecebida commentStamp: 'W23 27/Dec/2026' prior: 0!
O que interessa de uma mensagem que já está no correio: pasta (caminho), classe (43 = mensagem), remetente, assunto, quando (DateAndTime), anexos (nomes). ref é o objeto COM, quando veio do Outlook; nil nos testes.!

!ImperiumCorreio commentStamp: 'W23 27/Dec/2026' prior: 0!
Mensagens prontas, sempre montadas e devolvidas como ImperiumMensagemDeCorreio (lado da classe):
	relato: 'assunto' arquivo: 'C:\exemplo\relato.txt'                relato em texto, conferido
	relato: 'assunto' arquivo: 'C:\exemplo\relato.txt' anexos: #(...)  com anexos
	relato: 'assunto' texto: 'corpo' anexos: #()                     corpo já em texto
O destinatário padrão (usuario) vem da variável de ambiente IMPERIUM_EMAIL; vazia = sem destinatário.!

!ImperiumMensagemDeCorreio class methodsFor: 'criar'!
para: p assunto: a corpo: c
	"em texto simples"
	^self new setPara: p assunto: a corpo: c formato: #texto! !

!ImperiumMensagemDeCorreio class methodsFor: 'criar'!
para: p assunto: a html: h
	^self new setPara: p assunto: a corpo: h formato: #html! !

!ImperiumMensagemDeCorreio class methodsFor: 'criar'!
limite
	"20 MB somados"
	^20 * 1024 * 1024! !

!ImperiumMensagemDeCorreio methodsFor: 'private'!
setPara: p assunto: a corpo: c formato: f
	para := p. assunto := a. corpo := c. formato := f. anexos := OrderedCollection new! !

!ImperiumMensagemDeCorreio methodsFor: 'montar'!
anexar: umCaminho
	anexos add: (ImperiumCaminho absoluto: umCaminho)! !

!ImperiumMensagemDeCorreio methodsFor: 'montar'!
anexarTodos: caminhos
	(caminhos ifNil: [#()]) do: [:c | self anexar: c]! !

!ImperiumMensagemDeCorreio methodsFor: 'montar'!
emRespostaA: umaRecebida
	original := umaRecebida! !

!ImperiumMensagemDeCorreio methodsFor: 'ver'!
para
	"nil = sem destinatário (rascunho a preencher) ou os da mensagem original"
	^para! !

!ImperiumMensagemDeCorreio methodsFor: 'ver'!
assunto
	^assunto! !

!ImperiumMensagemDeCorreio methodsFor: 'ver'!
corpo
	^corpo! !

!ImperiumMensagemDeCorreio methodsFor: 'ver'!
formato
	^formato! !

!ImperiumMensagemDeCorreio methodsFor: 'ver'!
anexos
	^anexos asArray! !

!ImperiumMensagemDeCorreio methodsFor: 'ver'!
nomesDosAnexos
	^self anexos collect: [:c | ImperiumCaminho nome: c]! !

!ImperiumMensagemDeCorreio methodsFor: 'ver'!
original
	^original! !

!ImperiumMensagemDeCorreio methodsFor: 'ver'!
ehResposta
	^original notNil! !

!ImperiumMensagemDeCorreio methodsFor: 'ver'!
tamanhoDosAnexos
	"em bytes"
	^anexos inject: 0 into: [:s :c | s + (ImperiumArquivo em: c) tamanho]! !

!ImperiumMensagemDeCorreio methodsFor: 'ver'!
comoDicionario
	"para gravar ou comparar em JSON"
	^OrderedDictionary new at: 'para' put: (para ifNil: ['']); at: 'assunto' put: (assunto ifNil: ['']); at: 'formato' put: formato asString;
		at: 'corpo' put: corpo; at: 'anexos' put: self anexos; at: 'resposta' put: self ehResposta; yourself! !

!ImperiumMensagemDeCorreio methodsFor: 'ver'!
printOn: aStream
	aStream nextPutAll: 'ImperiumMensagemDeCorreio '; nextPutAll: formato;
		nextPutAll: (self ehResposta ifTrue: [', resposta a todos'] ifFalse: [para isNil ifTrue: [', sem destinatário'] ifFalse: [', 1 destinatário']]);
		nextPutAll: ', assunto de '; print: (assunto ifNil: ['']) size; nextPutAll: ', corpo de '; nextPutAll: (ImperiumTexto milhar: corpo size);
		nextPutAll: ' caracteres, '; print: anexos size; nextPutAll: (anexos size = 1 ifTrue: [' anexo'] ifFalse: [' anexos'])! !

!ImperiumMensagemDeCorreio methodsFor: 'conferir'!
confere
	"Answer self, ou ImperiumErro no primeiro problema, nesta ordem: corpo, anexos que faltam, tamanho"
	| faltam total |
	(corpo isNil or: [(ImperiumCorreio apara: corpo) isEmpty]) ifTrue: [^ImperiumErro signal: 'corpo vazio: nada enviado'].
	faltam := anexos select: [:c | (ImperiumCaminho existe: c) not or: [ImperiumCaminho ehPasta: c]].
	faltam notEmpty ifTrue: [^ImperiumErro signal: 'anexo não encontrado, nada enviado: ' , (ImperiumCorreio junta: faltam com: '; ')].
	total := self tamanhoDosAnexos.
	total > self class limite ifTrue: [^ImperiumErro signal: 'anexos somam ' , (ImperiumBr mb: total) , ' (mais de 20 MB): nada enviado'].
	^self! !

!ImperiumMensagemDeCorreio methodsFor: 'conferir'!
marcaEnvioEm: umaPasta
	"O email_enviado.ok da pasta da rodada. Só depois de um envio de verdade: quem chama é o ImperiumOutlook."
	| agora |
	(ImperiumCaminho ehPasta: umaPasta) ifFalse: [^nil].
	agora := DateAndTime now.
	(ImperiumArquivo em: (ImperiumCaminho junta: umaPasta com: 'email_enviado.ok'))
		gravar: (self linhaDoMarcador: agora) substituindo: true! !

!ImperiumMensagemDeCorreio methodsFor: 'conferir'!
linhaDoMarcador: quando
	^(ImperiumCorreio momento: quando) , ' | ' , assunto , (String with: Character lf)! !

!ImperiumMensagemRecebida class methodsFor: 'criar'!
pasta: p remetente: r assunto: a quando: q anexos: nomes
	^self new setPasta: p classe: 43 remetente: r assunto: a quando: q anexos: nomes ref: nil! !

!ImperiumMensagemRecebida class methodsFor: 'criar'!
pasta: p classe: c remetente: r assunto: a quando: q anexos: nomes ref: umObjetoCom
	^self new setPasta: p classe: c remetente: r assunto: a quando: q anexos: nomes ref: umObjetoCom! !

!ImperiumMensagemRecebida methodsFor: 'private'!
setPasta: p classe: c remetente: r assunto: a quando: q anexos: nomes ref: o
	pasta := p. classe := c. remetente := r. assunto := a. quando := q. anexos := nomes. ref := o! !

!ImperiumMensagemRecebida methodsFor: 'ver'!
pasta
	^pasta! !

!ImperiumMensagemRecebida methodsFor: 'ver'!
classe
	^classe! !

!ImperiumMensagemRecebida methodsFor: 'ver'!
ehMensagem
	^classe = 43! !

!ImperiumMensagemRecebida methodsFor: 'ver'!
remetente
	^remetente ifNil: ['']! !

!ImperiumMensagemRecebida methodsFor: 'ver'!
assunto
	^assunto ifNil: ['']! !

!ImperiumMensagemRecebida methodsFor: 'ver'!
quando
	^quando! !

!ImperiumMensagemRecebida methodsFor: 'ver'!
quandoTexto
	"'30/10/2026 08:08'"
	^ImperiumCorreio momento: quando! !

!ImperiumMensagemRecebida methodsFor: 'ver'!
anexos
	^anexos ifNil: [#()]! !

!ImperiumMensagemRecebida methodsFor: 'ver'!
ref
	^ref! !

!ImperiumMensagemRecebida methodsFor: 'ver'!
printOn: aStream
	aStream nextPutAll: 'ImperiumMensagemRecebida ', self quandoTexto; nextPutAll: ', '; print: self anexos size; nextPutAll: ' anexos'! !

!ImperiumCorreio class methodsFor: 'texto'!
apara: t
	"sem brancos e quebras nas pontas"
	| i j b |
	b := [:c | c isSeparator or: [c codePoint = 160]].
	i := 1. j := t size.
	[i <= j and: [b value: (t at: i)]] whileTrue: [i := i + 1].
	[j >= i and: [b value: (t at: j)]] whileTrue: [j := j - 1].
	^t copyFrom: i to: j! !

!ImperiumCorreio class methodsFor: 'texto'!
momento: d
	"'30/10/2026 08:08', também à meia-noite"
	^(ImperiumTexto dois: d dayOfMonth) , '/' , (ImperiumTexto dois: d monthIndex) , '/' , d yearNumber printString , ' ' , (ImperiumTexto dois: d hour) , ':' , (ImperiumTexto dois: d minute)! !

!ImperiumCorreio class methodsFor: 'texto'!
junta: textos com: separador
	^String streamContents: [:ws | textos do: [:t | ws nextPutAll: t] separatedBy: [ws nextPutAll: separador]]! !

!ImperiumCorreio class methodsFor: 'texto'!
html: x
	"Como o HtmlEncode do .NET: & < > aspas, e em número os sinais de 160 a 255; nil vira vazio"
	| t cp |
	x isNil ifTrue: [^''].
	t := x asString.
	^String streamContents: [:ws |
		t do: [:c |
			cp := c codePoint.
			cp = 38 ifTrue: [ws nextPutAll: '&amp;'] ifFalse: [
			cp = 60 ifTrue: [ws nextPutAll: '&lt;'] ifFalse: [
			cp = 62 ifTrue: [ws nextPutAll: '&gt;'] ifFalse: [
			cp = 34 ifTrue: [ws nextPutAll: '&quot;'] ifFalse: [
			(cp = 39 or: [cp between: 160 and: 255])
				ifTrue: [ws nextPutAll: '&#'; print: cp; nextPut: $;]
				ifFalse: [ws nextPut: c]]]]]]]! !

!ImperiumCorreio class methodsFor: 'texto'!
corpoDoArquivo: umCaminho
	"Texto UTF-8, com ou sem BOM; CRLF vira LF; sem brancos nas pontas"
	| t lf cr |
	(ImperiumCaminho existe: umCaminho) ifFalse: [^ImperiumErro signal: 'arquivo do corpo não encontrado: ' , umCaminho].
	lf := String with: Character lf. cr := String with: Character cr.
	t := (ImperiumArquivo em: umCaminho) texto.
	(t includes: Character cr) ifTrue: [t := (t copyReplaceAll: cr , lf with: lf) copyReplaceAll: cr with: lf].
	^self apara: t! !

!ImperiumCorreio class methodsFor: 'texto'!
valor: chave em: umDicionario
	"nil, vazio e ausente viram nil"
	| v |
	v := umDicionario at: chave ifAbsent: [nil].
	^(v isNil or: [v isString and: [v isEmpty]]) ifTrue: [nil] ifFalse: [v]! !

!ImperiumCorreio class methodsFor: 'endereço'!
usuario
	"Destinatário padrão dos relatos: a variável de ambiente IMPERIUM_EMAIL; nil quando vazia ou ausente"
	| e |
	e := ImperiumWin32 variavel: 'IMPERIUM_EMAIL'.
	^(e isNil or: [(self apara: e) isEmpty]) ifTrue: [nil] ifFalse: [self apara: e]! !

!ImperiumCorreio class methodsFor: 'relato'!
relato: umAssunto arquivo: umCaminho
	^self relato: umAssunto arquivo: umCaminho anexos: #()! !

!ImperiumCorreio class methodsFor: 'relato'!
relato: umAssunto arquivo: umCaminho anexos: caminhos
	"Relato em texto ao destinatário padrão, conferido; assunto até 200 caracteres"
	^self relato: umAssunto texto: (self corpoDoArquivo: umCaminho) anexos: caminhos! !

!ImperiumCorreio class methodsFor: 'relato'!
relato: umAssunto texto: umTexto anexos: caminhos
	^(ImperiumMensagemDeCorreio para: self usuario assunto: (umAssunto copyFrom: 1 to: (umAssunto size min: 200)) corpo: (self apara: umTexto))
		anexarTodos: caminhos; confere! !
