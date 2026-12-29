'Imperium-Correio-Outlook: a ponte com o Outlook por COM (ImperiumOutlook). Escrita e conferida por leitura; não ensaiada com o Outlook. 27/12/2026.'!

Object subclass: #ImperiumOutlook
	instanceVariableNames: 'dono app sessao'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Correio'!

!ImperiumOutlook commentStamp: 'W23 27/Dec/2026' prior: 0!
Ponte com o Outlook que já está aberto. Nunca o abre: fechado, dá ImperiumErro (abrir dispara envio e recebimento). Nunca o fecha.
	ImperiumOutlook aberto                                                       true ou false, sem tocar em nada
	ImperiumOutlook com: [:o | o mensagensEm: #('caixa de entrada') desde: data]  só leitura -> ImperiumMensagemRecebida, a mais nova primeiro
	o rascunhos                                                             só leitura
	o salva: recebida anexo: 'a.pdf' em: 'C:\x\a.pdf'                        cópia do anexo em disco; a mensagem não muda
Mudar algo exige a frase exata: envia: msg confirmando: 'ENVIAR'; rascunho: msg confirmando: 'GRAVAR RASCUNHO'. Sem ela, ImperiumErro antes de falar com o Outlook. Nenhum teste as usa.
NÃO CONFERIDO COM O OUTLOOK: só por leitura do código.!

!ImperiumOutlook class methodsFor: 'usar'!
aberto
	^(ImperiumCom pidsDe: 'OUTLOOK.EXE') notEmpty! !

!ImperiumOutlook class methodsFor: 'usar'!
com: umBloco
	"Liga-se ao Outlook aberto pelo tempo do bloco e solta tudo no fim, com erro ou sem"
	| o |
	self aberto ifFalse: [^ImperiumErro signal: 'o Outlook está fechado; ele não é aberto daqui'].
	o := self new liga.
	^[umBloco value: o] ensure: [o solta]! !

!ImperiumOutlook class methodsFor: 'usar'!
exige: frase dada: outra
	outra = frase ifFalse: [^ImperiumErro signal: 'nada foi feito: falta a confirmação ''' , frase , '''']! !

!ImperiumOutlook class methodsFor: 'usar'!
envia: umaMensagem confirmando: frase
	"Porta única do envio: confere a mensagem e a frase antes de procurar o Outlook"
	self exige: 'ENVIAR' dada: frase.
	umaMensagem confere.
	umaMensagem para isNil ifTrue: [^ImperiumErro signal: 'sem destinatário: nada enviado'].
	^self com: [:o | o enviaJaConfirmada: umaMensagem]! !

!ImperiumOutlook class methodsFor: 'usar'!
rascunho: umaMensagem no: existente confirmando: frase
	"existente = rascunho que recebe os anexos novos, ou nil para criar"
	self exige: 'GRAVAR RASCUNHO' dada: frase.
	umaMensagem confere.
	^self com: [:o | o gravaRascunho: umaMensagem no: existente]! !

!ImperiumOutlook methodsFor: 'private'!
liga
	"O Outlook é instância única: a criação devolve a que já está aberta. Não entra na lista de programas que o Imperium fecha."
	ImperiumCom inicia.
	dono := Object new.
	app := ImperiumCom objeto: (ImperiumCom criaInstancia: (ImperiumCom clsidDe: 'Outlook.Application') contexto: 4) dono: dono.
	sessao := app chamar: 'GetNamespace' com: #('MAPI')! !

!ImperiumOutlook methodsFor: 'private'!
solta
	app := sessao := nil.
	ImperiumCom soltaDoDono: dono! !

!ImperiumOutlook methodsFor: 'private'!
pastasDe: umaPasta em: lista nomes: nomes
	| caminho |
	caminho := (umaPasta ler: 'FolderPath') asString asLowercase.
	(nomes anySatisfy: [:n | (caminho endsWith: '\' , n) or: [caminho endsWith: '/' , n]]) ifTrue: [lista add: umaPasta].
	[(umaPasta ler: 'Folders') itens do: [:f | self pastasDe: f em: lista nomes: nomes]] on: ImperiumComErro do: [:e | nil]! !

!ImperiumOutlook methodsFor: 'private'!
recebida: item em: umaPasta
	^ImperiumMensagemRecebida pasta: umaPasta classe: 43 remetente: (item ler: 'SenderEmailAddress') assunto: (item ler: 'Subject')
		quando: (item ler: 'ReceivedTime') anexos: ((item ler: 'Attachments') itens collect: [:a | a ler: 'FileName']) asArray ref: item! !

!ImperiumOutlook methodsFor: 'só leitura'!
mensagensEm: nomesDePastas desde: umaDataOuNil
	"As mensagens das pastas cujo caminho termina num dos nomes (minúsculas), pasta a pasta, a mais nova primeiro, até a data de corte.
	 Sem Restrict com data: o Outlook lê a data na localidade e trocava dia e mês. Não força o Enviar/Receber."
	| pastas lista |
	pastas := OrderedCollection new. lista := OrderedCollection new.
	(sessao ler: 'Folders') itens do: [:f | self pastasDe: f em: pastas nomes: nomesDePastas].
	pastas do: [:p | | itens m quando nome |
		nome := p ler: 'FolderPath'.
		itens := p ler: 'Items'.
		itens chamar: 'Sort' com: {'[ReceivedTime]'. true}.
		m := itens chamar: 'GetFirst'.
		[m notNil] whileTrue: [
			quando := [m ler: 'ReceivedTime'] on: ImperiumComErro do: [:e | nil].
			(quando notNil and: [umaDataOuNil notNil and: [quando < umaDataOuNil]])
				ifTrue: [m := nil]
				ifFalse: [
					(quando notNil and: [(m ler: 'Class') = 43]) ifTrue: [lista add: (self recebida: m em: nome)].
					m := itens chamar: 'GetNext']]].
	^lista asArray! !

!ImperiumOutlook methodsFor: 'só leitura'!
rascunhos
	| p |
	p := sessao chamar: 'GetDefaultFolder' com: #(16).
	^((p ler: 'Items') itens select: [:i | (i ler: 'Class') = 43]) collect: [:i |
		ImperiumMensagemRecebida pasta: 'rascunhos' classe: 43 remetente: '' assunto: (i ler: 'Subject') quando: (i ler: 'LastModificationTime')
			anexos: ((i ler: 'Attachments') itens collect: [:a | a ler: 'FileName']) asArray ref: i]! !

!ImperiumOutlook methodsFor: 'só leitura'!
salva: umaRecebida anexo: nome em: umCaminho
	"Grava a cópia do anexo em arquivo novo; a mensagem fica como está"
	(ImperiumCaminho existe: umCaminho) ifTrue: [^ImperiumErro signal: 'já existe ' , umCaminho].
	(umaRecebida ref ler: 'Attachments') itens do: [:a |
		(a ler: 'FileName') = nome ifTrue: [a chamar: 'SaveAsFile' com: {umCaminho}. ^umCaminho]].
	^ImperiumErro signal: 'a mensagem não tem o anexo ' , nome! !

!ImperiumOutlook methodsFor: 'só leitura'!
naCaixaDeSaida: umAssunto
	"true enquanto a mensagem com esse assunto espera na Caixa de Saída"
	^((sessao chamar: 'GetDefaultFolder' com: #(4)) ler: 'Items') itens anySatisfy: [:i | (i ler: 'Subject') = umAssunto]! !

!ImperiumOutlook methodsFor: 'private'!
preenche: item com: msg
	msg para ifNotNil: [item gravar: 'To' valor: msg para].
	msg assunto ifNotNil: [item gravar: 'Subject' valor: msg assunto].
	msg formato = #html
		ifTrue: [item gravar: 'HTMLBody' valor: msg corpo , (msg ehResposta ifTrue: [item ler: 'HTMLBody'] ifFalse: [''])]
		ifFalse: [item gravar: 'Body' valor: msg corpo].
	msg anexos do: [:a | (item ler: 'Attachments') chamar: 'Add' com: {a}]! !

!ImperiumOutlook methodsFor: 'private'!
divergenciaDe: item com: msg
	"nil, ou o campo que o Outlook não guardou como pedido"
	(ImperiumCorreio apara: (item ler: 'To')) asLowercase = msg para asLowercase ifFalse: [^'destinatário'].
	(item ler: 'Subject') = msg assunto ifFalse: [^'assunto'].
	(msg formato = #texto and: [(self comeco: (item ler: 'Body')) ~= (self comeco: msg corpo)]) ifTrue: [^'corpo'].
	((item ler: 'Attachments') ler: 'Count') = msg anexos size ifFalse: [^'anexos'].
	^nil! !

!ImperiumOutlook methodsFor: 'private'!
comeco: t
	"80 primeiros caracteres com os brancos juntados: o Outlook insere espaço no fim das linhas"
	| s |
	s := ImperiumCorreio junta: (t findTokens: {Character space. Character tab. Character cr. Character lf}) com: ' '.
	^s copyFrom: 1 to: (s size min: 80)! !

!ImperiumOutlook methodsFor: 'private'!
enviaJaConfirmada: msg
	"Só pela porta ImperiumOutlook envia:confirmando:. Confere campo a campo antes do Send."
	| item |
	item := app chamar: 'CreateItem' com: #(0).
	self preenche: item com: msg.
	(self divergenciaDe: item com: msg) ifNotNil: [:d | ^ImperiumErro signal: d , ' divergente: nada enviado'].
	item chamar: 'Send'.
	^'enviada'! !

!ImperiumOutlook methodsFor: 'private'!
gravaRascunho: msg no: existente
	"Só pela porta ImperiumOutlook rascunho:no:confirmando:. Nunca envia."
	| item an |
	existente isNil
		ifTrue: [
			item := msg ehResposta ifTrue: [msg original ref chamar: 'ReplyAll'] ifFalse: [app chamar: 'CreateItem' com: #(0)].
			self preenche: item com: msg]
		ifFalse: [
			item := existente ref.
			an := item ler: 'Attachments'.
			(an ler: 'Count') to: 1 by: -1 do: [:k | an chamar: 'Remove' com: {k}].
			msg anexos do: [:a | an chamar: 'Add' com: {a}]].
	item chamar: 'Save'.
	^'rascunho gravado'! !
