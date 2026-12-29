'Imperium-Manut-Conversas: leitura em fluxo dos registros das conversas (.jsonl), mensagens digitadas por período e agilidade por semana. Nunca carrega um registro inteiro: uma linha por vez, linha acima do limite é pulada e contada. 27/12/2026.'!

Object subclass: #ImperiumTranscricao
	instanceVariableNames: ''
	classVariableNames: 'Maximo Padroes'
	poolDictionaries: ''
	category: 'Imperium-Manutencao'!

Object subclass: #ImperiumMensagensDigitadas
	instanceVariableNames: 'pastas inicio fim fora id0 meio mensagens doMeio vistos puladas arquivos'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Manutencao'!

Object subclass: #ImperiumAgilidade
	instanceVariableNames: 'raiz cortes rotulos fora semanas temaMin turnos primGrav skills agentes scripts sessoes auto autoMin puladas arquivos temas'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Manutencao'!

!ImperiumTranscricao commentStamp: 'W30 27/Dec/2026' prior: 0!
Leitor dos registros das conversas (lado da classe). linhasDe: caminho do: bloco (uma linha por vez, em bytes; devolve {linhas. puladas}); maximoDaLinha: (padrão 2 MB: o que passa é pulado sem guardar); pastasPadrao; texto da mensagem, teste de mensagem digitada, hora em microssegundos (UTC).!

!ImperiumMensagensDigitadas commentStamp: 'W30 27/Dec/2026' prior: 0!
Mensagens digitadas num período (extrai_humanas_periodo.py): ((ImperiumMensagensDigitadas inicio: '2026-12-13T03:00') ate: '2026-12-20T02:59') comMeio; roda. Resposta só com contagens; o texto sai para arquivo só com gravarEm: pasta (humanas_depois.txt e .tsv).!

!ImperiumAgilidade commentStamp: 'W30 27/Dec/2026' prior: 0!
Agilidade por semana (agilidade_semanas.py): (ImperiumAgilidade cortes: #('2026-12-06' '2026-12-13' '2026-12-20')) roda; texto. Cada evento conta na semana da própria hora (-03). gravarEm: pasta grava semanas.txt, scripts.csv e turnos.csv.!

!ImperiumTranscricao class methodsFor: 'limite'!
maximoDaLinha
	^Maximo ifNil: [2097152]! !

!ImperiumTranscricao class methodsFor: 'limite'!
maximoDaLinha: bytes
	"nil = padrão (2 MB)"
	Maximo := bytes! !

!ImperiumTranscricao class methodsFor: 'pastas'!
raizPadrao
	^(ImperiumWin32 variavel: 'USERPROFILE') , '\.claude\projects'! !

!ImperiumTranscricao class methodsFor: 'pastas'!
pastasPadrao
	"as pastas de projeto das conversas: as da variável de ambiente IMPERIUM_CONVERSAS (separadas por ;, nome de subpasta de raizPadrao ou caminho completo; só as que existem); sem ela, todas as subpastas de raizPadrao (vazia se a raiz não existe)"
	| v |
	v := ImperiumWin32 variavel: 'IMPERIUM_CONVERSAS'.
	(v notNil and: [v withBlanksTrimmed notEmpty]) ifTrue: [
		^((v findTokens: ';') collect: [:n | | x |
			x := n withBlanksTrimmed copyReplaceAll: '/' with: '\'.
			(x size > 1 and: [(x at: 2) = $:]) ifTrue: [x] ifFalse: [self raizPadrao , '\' , x]]) asArray
				select: [:p | p notEmpty and: [ImperiumCaminho ehPasta: p]]].
	(ImperiumCaminho ehPasta: self raizPadrao) ifFalse: [^#()].
	^(((ImperiumListagem filhosDe: self raizPadrao) ifNil: [#()]) select: [:i | i ehPasta]) collect: [:i | i caminho]! !

!ImperiumTranscricao class methodsFor: 'pastas'!
registrosEm: pasta
	"os .jsonl da pasta (sem as subpastas), como ImperiumItem"
	^((ImperiumListagem filhosDe: pasta) ifNil: [#()]) select: [:i | i ehPasta not and: [i nome asLowercase endsWith: '.jsonl']]! !

!ImperiumTranscricao class methodsFor: 'ler'!
linhasDe: caminho do: umBloco
	"umBloco recebe os bytes de cada linha, sem a quebra. Memória: um pedaço de 1 MB mais a linha da vez"
	| maximo resto tamanho pulando linhas puladas |
	maximo := self maximoDaLinha.
	resto := OrderedCollection new. tamanho := 0. pulando := false. linhas := 0. puladas := 0.
	ImperiumCaixaWin blocosDe: caminho do: [:buf :n | | ini q junta |
		ini := 1.
		[ini <= n] whileTrue: [
			q := ByteArray indexOfByte: 10 inBytes: buf startingAt: ini.
			(q = 0 or: [q > n]) ifTrue: [q := 0].
			junta := (q = 0 ifTrue: [n] ifFalse: [q - 1]) - ini + 1.
			(pulando not and: [tamanho + junta > maximo]) ifTrue: [pulando := true. resto := OrderedCollection new].
			pulando ifFalse: [resto add: (buf copyFrom: ini to: ini + junta - 1). tamanho := tamanho + junta].
			q = 0
				ifTrue: [ini := n + 1]
				ifFalse: [
					linhas := linhas + 1.
					pulando ifTrue: [puladas := puladas + 1] ifFalse: [self entrega: resto tamanho: tamanho a: umBloco].
					resto := OrderedCollection new. tamanho := 0. pulando := false.
					ini := q + 1]]].
	(pulando or: [tamanho > 0]) ifTrue: [
		linhas := linhas + 1.
		pulando ifTrue: [puladas := puladas + 1] ifFalse: [self entrega: resto tamanho: tamanho a: umBloco]].
	^{linhas. puladas}! !

!ImperiumTranscricao class methodsFor: 'private'!
entrega: pedacos tamanho: tamanho a: umBloco
	| b p |
	tamanho = 0 ifTrue: [^self].
	pedacos size = 1
		ifTrue: [b := pedacos first]
		ifFalse: [
			b := ByteArray new: tamanho. p := 1.
			pedacos do: [:x | b replaceFrom: p to: p + x size - 1 with: x startingAt: 1. p := p + x size]].
	umBloco value: b! !

!ImperiumTranscricao class methodsFor: 'ler'!
json: bytes
	"o objeto da linha, ou nil se ela não é JSON inteiro"
	^[ImperiumLeitorJson ler: bytes] on: Error do: [:e | e return: nil]! !

!ImperiumTranscricao class methodsFor: 'ler'!
linha: bytes tem: trechos
	"true se algum dos trechos (só ASCII) aparece nos bytes"
	| s |
	s := bytes asString.
	^trechos anySatisfy: [:t | (s findString: t startingAt: 1) > 0]! !

!ImperiumTranscricao class methodsFor: 'mensagem'!
de: d em: chave
	"valor da chave, ou nil (inclusive se d não é objeto)"
	^(d isKindOf: Dictionary) ifTrue: [d at: chave ifAbsent: [nil]] ifFalse: [nil]! !

!ImperiumTranscricao class methodsFor: 'mensagem'!
verdade: x
	"como o Python: nil, false, 0 e vazio valem falso"
	x isNil ifTrue: [^false].
	x == false ifTrue: [^false].
	x == true ifTrue: [^true].
	x isNumber ifTrue: [^x ~= 0].
	^x size > 0! !

!ImperiumTranscricao class methodsFor: 'mensagem'!
textoCru: c
	"texto do conteúdo: o próprio, ou os blocos de texto juntos por quebra"
	c isNil ifTrue: [^''].
	c isString ifTrue: [^c].
	(c isKindOf: Dictionary) ifTrue: [^''].
	^ImperiumTexto junta: ((c select: [:x | (self de: x em: 'type') = 'text']) collect: [:x | (self de: x em: 'text') ifNil: ['']])! !

!ImperiumTranscricao class methodsFor: 'mensagem'!
texto: c
	"sem os lembretes do sistema e sem as marcas de texto colado, aparado"
	| t |
	t := self semLembretes: (self textoCru: c).
	((t findString: 'pasted_content' startingAt: 1) > 0) ifTrue: [t := (self padrao: '</?pasted_content[^>]*>' opcoes: '') troca: t por: ' '].
	^self apara: t! !

!ImperiumTranscricao class methodsFor: 'mensagem'!
semLembretes: umTexto
	| t i f |
	t := umTexto. i := 1.
	[(i := t findString: '<system-reminder>' startingAt: i) > 0 and: [(f := t findString: '</system-reminder>' startingAt: i) > 0]]
		whileTrue: [t := (t copyFrom: 1 to: i - 1) , (t copyFrom: f + 18 to: t size)].
	^t! !

!ImperiumTranscricao class methodsFor: 'mensagem'!
apara: t
	"strip do Python"
	| i f p |
	i := 1. f := t size. p := self padrao: ' ' opcoes: ''.
	[i <= f and: [p branco: (t at: i)]] whileTrue: [i := i + 1].
	[f >= i and: [p branco: (t at: f)]] whileTrue: [f := f - 1].
	^(i = 1 and: [f = t size]) ifTrue: [t] ifFalse: [t copyFrom: i to: f]! !

!ImperiumTranscricao class methodsFor: 'mensagem'!
padrao: p opcoes: o
	"guarda os padrões já compilados"
	Padroes ifNil: [Padroes := Dictionary new].
	^Padroes at: o , '/' , p ifAbsentPut: [ImperiumPadrao de: p opcoes: o]! !

!ImperiumTranscricao class methodsFor: 'mensagem'!
ehDoMeio: d
	"mensagem mandada com o assistente trabalhando (attachment queued_command)"
	| a |
	a := self de: d em: 'attachment'.
	^(self de: a em: 'type') = 'queued_command' and: [(self de: a em: 'commandMode') = 'prompt'
		and: [(self de: (self de: a em: 'origin') em: 'kind') = 'human']]! !

!ImperiumTranscricao class methodsFor: 'mensagem'!
ehDeSistema: t
	^(t beginsWith: '<') and: [#('command-' 'task-notification' 'bash-' 'local-command' 'system-reminder') anySatisfy: [:p | (ImperiumFormato corta: (t copyFrom: 2 to: t size) em: p size) = p]]! !

!ImperiumTranscricao class methodsFor: 'hora'!
micros: ts
	"'2026-12-20T01:02:03.456Z' -> microssegundos desde 1970 em UTC; nil se não é hora. Data só vale meia-noite"
	| a m d s f fuso i |
	(ts isString and: [ts size >= 10]) ifFalse: [^nil].
	^[a := (ts copyFrom: 1 to: 4) asNumber. m := (ts copyFrom: 6 to: 7) asNumber. d := (ts copyFrom: 9 to: 10) asNumber.
	 s := 0. f := 0. fuso := 0.
	 ts size > 10 ifTrue: [
		s := (ts copyFrom: 12 to: 13) asNumber * 3600 + ((ts copyFrom: 15 to: 16) asNumber * 60).
		i := 17.
		(ts size >= 19 and: [(ts at: 17) = $:]) ifTrue: [s := s + (ts copyFrom: 18 to: 19) asNumber. i := 20].
		(ts size >= i and: [(ts at: i) = $.]) ifTrue: [ | j |
			j := i + 1.
			[j <= ts size and: [(ts at: j) isDigit]] whileTrue: [j := j + 1].
			f := ((ts copyFrom: i + 1 to: j - 1) , '000000' copyFrom: 1 to: 6) asNumber.
			i := j].
		(ts size >= (i + 5) and: ['+-' includes: (ts at: i)]) ifTrue: [
			fuso := (ts copyFrom: i + 1 to: i + 2) asNumber * 3600 + ((ts copyFrom: i + 4 to: i + 5) asNumber * 60).
			(ts at: i) = $- ifTrue: [fuso := fuso negated]]].
	 ((self dias: a mes: m dia: d) * 86400 + s - fuso) * 1000000 + f] on: Error do: [:e | e return: nil]! !

!ImperiumTranscricao class methodsFor: 'hora'!
dias: a mes: m dia: d
	"dias desde 01/01/1970"
	| y era yoe doy |
	y := m <= 2 ifTrue: [a - 1] ifFalse: [a].
	era := y // 400. yoe := y - (era * 400).
	doy := 153 * (m > 2 ifTrue: [m - 3] ifFalse: [m + 9]) + 2 // 5 + d - 1.
	^era * 146097 + (yoe * 365 + (yoe // 4) - (yoe // 100) + doy) - 719468! !

!ImperiumTranscricao class methodsFor: 'hora'!
diaMes: micros
	"'20/12' da hora UTC dada"
	| z era doe yoe doy mp |
	z := micros // 86400000000 + 719468. era := z // 146097. doe := z - (era * 146097).
	yoe := doe - (doe // 1460) + (doe // 36524) - (doe // 146096) // 365.
	doy := doe - (365 * yoe + (yoe // 4) - (yoe // 100)).
	mp := 5 * doy + 2 // 153.
	^(ImperiumFormato zeros: doy - (153 * mp + 2 // 5) + 1 ate: 2) , '/' , (ImperiumFormato zeros: (mp < 10 ifTrue: [mp + 3] ifFalse: [mp - 9]) ate: 2)! !

!ImperiumTranscricao class methodsFor: 'hora'!
agora
	^(DateAndTime now - DateAndTime unixEpoch) totalSeconds truncated * 1000000! !

!ImperiumTranscricao class methodsFor: 'hora'!
microsDoItem: umItem
	^umItem quando - 116444736000000000 // 10! !

!ImperiumTranscricao class methodsFor: 'gravar'!
grava: texto em: caminho
	"UTF-8, quebra CRLF como o Python no Windows; regrava por cima. Só os métodos gravar… chamam"
	| t |
	t := texto copyReplaceAll: (String with: Character lf) with: (String with: Character cr with: Character lf).
	(ImperiumArquivo em: caminho) gravar: t substituindo: true.
	^caminho! !

!ImperiumTranscricao class methodsFor: 'gravar'!
gravaCsv: linhas separador: c bom: bom em: caminho
	| b |
	b := ImperiumTexto bytesDe: (ImperiumCsv escrever: linhas separador: c).
	(ImperiumArquivo em: caminho) gravar: (bom ifTrue: [#[239 187 191] , b] ifFalse: [b]) substituindo: true.
	^caminho! !

!ImperiumMensagensDigitadas class methodsFor: 'criar'!
inicio: ts
	"hora UTC 'aaaa-mm-ddThh:mm'"
	^self new setInicio: ts! !

!ImperiumMensagensDigitadas methodsFor: 'initialization'!
setInicio: ts
	inicio := ts. fim := '9999'. fora := #(). id0 := 3001. meio := false. pastas := nil! !

!ImperiumMensagensDigitadas methodsFor: 'opcoes'!
ate: ts
	fim := ts! !

!ImperiumMensagensDigitadas methodsFor: 'opcoes'!
fora: sessoes
	"começo (8 letras) das sessões que não contam"
	fora := sessoes! !

!ImperiumMensagensDigitadas methodsFor: 'opcoes'!
id0: n
	id0 := n! !

!ImperiumMensagensDigitadas methodsFor: 'opcoes'!
comMeio
	"conta também as mandadas no meio do turno"
	meio := true! !

!ImperiumMensagensDigitadas methodsFor: 'opcoes'!
pastas: lista
	pastas := lista! !

!ImperiumMensagensDigitadas methodsFor: 'executar'!
roda
	mensagens := OrderedDictionary new. doMeio := OrderedDictionary new. vistos := Set new. puladas := 0. arquivos := 0.
	(pastas ifNil: [ImperiumTranscricao pastasPadrao]) do: [:p |
		(ImperiumTranscricao registrosEm: p) do: [:i | | sid |
			sid := ImperiumFormato corta: i nome em: 8.
			((fora includes: sid) or: [self antigo: i]) ifFalse: [
				arquivos := arquivos + 1.
				puladas := puladas + (ImperiumTranscricao linhasDe: i caminho do: [:b | self linha: b sessao: sid]) second]]].
	doMeio keysAndValuesDo: [:sid :ms | | ja lista |
		lista := mensagens at: sid ifAbsent: [OrderedCollection new].
		ja := (lista collect: [:m | ImperiumFormato corta: m third em: 80]) asSet.
		ms do: [:m | | t |
			t := self emLinha: m third.
			(ja includes: (ImperiumFormato corta: t em: 80)) ifFalse: [
				lista add: {m first. m second. '[MEIO] ' , t}.
				ja add: (ImperiumFormato corta: t em: 80)]].
		lista isEmpty ifFalse: [mensagens at: sid put: lista]].
	mensagens keys do: [:sid |
		mensagens at: sid put: (ImperiumNome ordena: ((mensagens at: sid) collect: [:m | {m first. m second. self semSenha: m third}])
			por: [:m | m first , (String with: (Character codePoint: 1)) , m second , (String with: (Character codePoint: 1)) , m third])].
	vistos := nil. doMeio := nil! !

!ImperiumMensagensDigitadas methodsFor: 'private'!
antigo: umItem
	"sem alteração desde o início do período: não tem o que ler"
	| t |
	t := (DateAndTime unixEpoch + (Duration seconds: (ImperiumTranscricao microsDoItem: umItem) // 1000000)) printString copyFrom: 1 to: 16.
	^(self hora: t entre: inicio e: '9999') not! !

!ImperiumMensagensDigitadas methodsFor: 'private'!
hora: t entre: a e: b
	^(ImperiumNome chave: a antes: t) and: [ImperiumNome chave: t antes: b]! !

!ImperiumMensagensDigitadas methodsFor: 'private'!
emLinha: t
	^(t copyReplaceAll: (String with: Character cr) with: ' ') copyReplaceAll: (String with: Character lf) with: ' ⏎ '! !

!ImperiumMensagensDigitadas methodsFor: 'private'!
semSenha: t
	"credencial digitada nunca vai para a base"
	^(ImperiumTranscricao padrao: '(senha|password|pwd)(\s*[:=]\s*|\s+(?:é|eh)\s+)\S+' opcoes: 'i') troca: t por: '\1\2***'! !

!ImperiumMensagensDigitadas methodsFor: 'private'!
linha: b sessao: sid
	| d ts t org fonte chave |
	(meio and: [ImperiumTranscricao linha: b tem: #('"queued_command"')]) ifTrue: [^self linhaDoMeio: b sessao: sid].
	(ImperiumTranscricao linha: b tem: #('"type":"user"' '"type": "user"')) ifFalse: [^self].
	(ImperiumTranscricao linha: b tem: #(',"toolUseResult":')) ifTrue: [^self].
	d := ImperiumTranscricao json: b.
	(ImperiumTranscricao de: d em: 'type') = 'user' ifFalse: [^self].
	(#('isMeta' 'isSidechain' 'isCompactSummary') anySatisfy: [:k | ImperiumTranscricao verdade: (d at: k ifAbsent: [nil])]) ifTrue: [^self].
	((d includesKey: 'toolUseResult') or: [(d at: 'entrypoint' ifAbsent: [nil]) = 'sdk-cli']) ifTrue: [^self].
	ts := (d at: 'timestamp' ifAbsent: ['']) ifNil: [''].
	(self hora: (ImperiumFormato corta: ts em: 16) entre: inicio e: fim) ifFalse: [^self].
	t := ImperiumTranscricao texto: (ImperiumTranscricao de: (d at: 'message' ifAbsent: [nil]) em: 'content').
	t size < 2 ifTrue: [^self].
	org := ImperiumTranscricao de: (d at: 'origin' ifAbsent: [nil]) em: 'kind'.
	(t beginsWith: '[Request interrupted by user')
		ifTrue: [fonte := 'INT'. t := '[INT]' , t]
		ifFalse: [
			org = 'human'
				ifTrue: [fonte := d at: 'promptSource' ifAbsent: [nil]. (ImperiumTranscricao verdade: fonte) ifFalse: [fonte := 'typed']]
				ifFalse: [
					(ImperiumTranscricao verdade: org) ifTrue: [^self].
					((ImperiumTranscricao ehDeSistema: t) or: [self class ehDeAgente: t]) ifTrue: [^self].
					((d at: 'promptSource' ifAbsent: [nil]) = 'system' or: [ImperiumTranscricao verdade: (d at: 'rowSource' ifAbsent: [nil])]) ifTrue: [^self].
					fonte := 'sem-origem']].
	chave := (ImperiumFormato corta: ts em: 19) , '|' , (ImperiumFormato corta: t em: 80).
	org := (d at: 'uuid' ifAbsent: [nil]) ifNil: [ts , '|' , (ImperiumFormato corta: t em: 80)].
	((vistos includes: org) or: [vistos includes: chave]) ifTrue: [^self].
	vistos add: org; add: chave.
	(mensagens at: sid ifAbsentPut: [OrderedCollection new]) add: {ts. fonte. self emLinha: t}! !

!ImperiumMensagensDigitadas class methodsFor: 'regras'!
ehDeAgente: t
	"texto que parece pedido de rotina, não de pessoa"
	^#('Você é ' 'Voce e ' 'Rotina autom' 'Rodada autom' 'Passada diária'
		'Enxugue o texto abaixo' 'Rode no PowerShell exatamente' 'SONDAGEM TÉCNICA' 'This session is being continued'
		'Another Claude session' 'Base directory for this skill' '[Cross-session') , (ImperiumWin32 extras: #conversasPrefixosDeAgente)
		anySatisfy: [:p | (ImperiumFormato corta: t em: p size) = p]! !

!ImperiumMensagensDigitadas methodsFor: 'private'!
linhaDoMeio: b sessao: sid
	| d ts t |
	d := ImperiumTranscricao json: b.
	(ImperiumTranscricao ehDoMeio: d) ifFalse: [^self].
	((ImperiumTranscricao verdade: (d at: 'isSidechain' ifAbsent: [nil])) or: [(d at: 'entrypoint' ifAbsent: [nil]) = 'sdk-cli']) ifTrue: [^self].
	ts := (d at: 'timestamp' ifAbsent: ['']) ifNil: [''].
	(self hora: (ImperiumFormato corta: ts em: 16) entre: inicio e: fim) ifFalse: [^self].
	t := ImperiumTranscricao texto: (ImperiumTranscricao de: (d at: 'attachment') em: 'prompt').
	t size >= 2 ifTrue: [(doMeio at: sid ifAbsentPut: [OrderedCollection new]) add: {ts. 'meio'. t}]! !

!ImperiumMensagensDigitadas methodsFor: 'resultado'!
ordenadas
	"{sessão. mensagens} na ordem da primeira mensagem"
	mensagens ifNil: [self roda].
	^ImperiumNome ordena: (mensagens associations collect: [:a | {a key. a value}]) por: [:p | p second first first]! !

!ImperiumMensagensDigitadas methodsFor: 'resultado'!
porFonte
	"ImperiumContagem: INT, typed, queued, meio…"
	| c |
	c := ImperiumContagem new. c soma: 'INT' em: 0.
	self ordenadas do: [:p | p second do: [:m | c soma: m second]].
	^c! !

!ImperiumMensagensDigitadas methodsFor: 'resultado'!
quantas
	^self ordenadas inject: 0 into: [:a :p | a + p second size]! !

!ImperiumMensagensDigitadas methodsFor: 'resultado'!
puladas
	"linhas acima do limite, não lidas"
	^puladas! !

!ImperiumMensagensDigitadas methodsFor: 'resultado'!
resumo
	"a linha que o script antigo mostrava"
	| c |
	c := self porFonte.
	^'sessoes ' , mensagens size printString , ' linhas ' , self quantas printString , ' {' ,
		(String streamContents: [:ws | c chaves do: [:k | ws nextPut: $'; nextPutAll: k; nextPutAll: ''': '; print: (c em: k)] separatedBy: [ws nextPutAll: ', ']]) , '}'! !

!ImperiumMensagensDigitadas methodsFor: 'gravar'!
gravarEm: umaPasta
	"humanas_depois.txt e humanas_depois.tsv (trazem o texto digitado: só em pasta de trabalho)"
	| n linhas lf |
	ImperiumCaminho garantePasta: umaPasta.
	n := id0. lf := Character lf.
	linhas := OrderedCollection with: #('id' 'sess' 'ts' 'fonte' 'text').
	ImperiumTranscricao grava: (String streamContents: [:ws |
		self ordenadas do: [:p |
			ws nextPut: lf; nextPutAll: '## '; nextPutAll: p first; space; nextPutAll: (ImperiumFormato corta: p second first first em: 10); nextPut: lf.
			p second do: [:m |
				ws print: n; space; nextPutAll: (m first copyFrom: 6 to: 16); space; nextPutAll: (ImperiumFormato corta: m third em: 300); nextPut: lf.
				linhas add: {n. p first. ImperiumFormato corta: m first em: 19. m second. ImperiumFormato corta: m third em: 1500}.
				n := n + 1]]]) em: umaPasta , '\humanas_depois.txt'.
	ImperiumTranscricao gravaCsv: linhas separador: Character tab bom: false em: umaPasta , '\humanas_depois.tsv'.
	^self resumo! !

!ImperiumMensagensDigitadas methodsFor: 'printing'!
printOn: aStream
	mensagens ifNil: [^aStream nextPutAll: 'ImperiumMensagensDigitadas desde '; nextPutAll: inicio].
	aStream nextPutAll: 'ImperiumMensagensDigitadas '; print: self quantas; nextPutAll: ' em '; print: mensagens size; nextPutAll: ' sessões ('; print: arquivos;
		nextPutAll: ' registros, '; print: puladas; nextPutAll: ' linhas puladas)'! !

!ImperiumAgilidade class methodsFor: 'criar'!
cortes: datas
	"datas 'aaaa-mm-dd' (hora local -03): n datas dão n - 1 semanas"
	^self new setCortes: datas! !

!ImperiumAgilidade class methodsFor: 'regras'!
temas
	"o primeiro que casar, no título e nas quatro primeiras mensagens. Uma extensão local troca a lista inteira por ImperiumWin32 extras: #agilidadeTemas (nome -> regex)."
	(ImperiumWin32 extras: #agilidadeTemas) ifNotEmpty: [:l | ^l].
	^{'Smalltalk / Imperium' -> 'glamorous|\bgt\b|smalltalk|pharo|cuis|imperium'.
	'BIM / Revit' -> 'revit|\brvt\b|\bbim\b|eletroduto|unifilar|vdi'.
	'CAD / desenho' -> '\bdwg\b|\bdxf\b|autocad|\bcad\b|civil ?3d|croqui|planta baixa|\bcorte\b|desenh'.
	'Planilha / cálculo' -> 'planilha|excel|xlsx|f[óo]rmula|mem[óo]ria de c[áa]lculo|or[çc]amento|custo'.
	'Documento / PDF' -> '\bword\b|docx|\bpdf\b|relat[óo]rio|of[íi]cio|memorial'.
	'Cronograma' -> 'cronograma|ms ?project|\bmpp\b|planejamento'.
	'Ambiente (skills, hooks, disco, PC)' -> 'skill|hook|agente|commit|backup|config|\bpc\b|disco|chrome'}! !

!ImperiumAgilidade methodsFor: 'initialization'!
setCortes: datas
	cortes := datas asArray collect: [:d | (ImperiumTranscricao micros: d) + 10800000000].
	rotulos := (1 to: cortes size - 1) asArray collect: [:i |
		(ImperiumTranscricao diaMes: (cortes at: i) - 10800000000) , '–' , (ImperiumTranscricao diaMes: (cortes at: i + 1) - 10800000000 - 86400000000)].
	fora := #(). temas := self class temas! !

!ImperiumAgilidade methodsFor: 'opcoes'!
raiz: umaPasta
	"pasta com as pastas de projeto; padrão ImperiumTranscricao raizPadrao"
	raiz := umaPasta! !

!ImperiumAgilidade methodsFor: 'opcoes'!
fora: lista
	fora := lista! !

!ImperiumAgilidade methodsFor: 'opcoes'!
temas: lista
	"associações nome -> expressão regular, no lugar das da casa"
	temas := lista! !

!ImperiumAgilidade methodsFor: 'executar'!
roda
	| nova |
	nova := [:b | rotulos collect: [:r | b value]].
	semanas := nova value: [ImperiumContagem new]. temaMin := nova value: [ImperiumContagem new]. turnos := nova value: [OrderedCollection new].
	primGrav := nova value: [OrderedCollection new]. skills := nova value: [ImperiumContagem new]. agentes := nova value: [ImperiumContagem new].
	sessoes := nova value: [Set new]. auto := nova value: [Set new]. autoMin := nova value: [0.0].
	scripts := OrderedCollection new. puladas := 0. arquivos := 0.
	((ImperiumListagem filhosDe: (raiz ifNil: [raiz := ImperiumTranscricao raizPadrao])) ifNil: [#()]) do: [:p |
		p ehPasta ifTrue: [
			(ImperiumTranscricao registrosEm: p caminho) do: [:i | | sid |
				sid := ImperiumFormato corta: i nome em: 8.
				((fora includes: sid) or: [(ImperiumTranscricao microsDoItem: i) < cortes first]) ifFalse: [
					arquivos := arquivos + 1. self registro: i caminho sessao: sid]]]]! !

!ImperiumAgilidade methodsFor: 'private'!
semana: micros
	micros isNil ifTrue: [^nil].
	1 to: cortes size - 1 do: [:i | (micros >= (cortes at: i) and: [micros < (cortes at: i + 1)]) ifTrue: [^i]].
	^nil! !

!ImperiumAgilidade methodsFor: 'private'!
minutosDe: a a: b
	"lacuna acima de 10 minutos vale 10"
	^(((b - a) / 1000000) asFloat min: 600) / 60! !

!ImperiumAgilidade methodsFor: 'private'!
humano: d
	"texto digitado, #interrompida ou nil"
	| c org t |
	(d at: 'type') = 'user' ifFalse: [^nil].
	(#('isMeta' 'isSidechain' 'isCompactSummary') anySatisfy: [:k | ImperiumTranscricao verdade: (d at: k ifAbsent: [nil])]) ifTrue: [^nil].
	(d includesKey: 'toolUseResult') ifTrue: [^nil].
	org := ImperiumTranscricao de: (d at: 'origin' ifAbsent: [nil]) em: 'kind'.
	((ImperiumTranscricao verdade: org) and: [org ~= 'human']) ifTrue: [^nil].
	c := ImperiumTranscricao de: (d at: 'message' ifAbsent: [nil]) em: 'content'.
	(c isNil or: [c isKindOf: Dictionary]) ifTrue: [^nil].
	(c isString not and: [c anySatisfy: [:x | (ImperiumTranscricao de: x em: 'type') = 'tool_result']]) ifTrue: [^nil].
	t := ImperiumTranscricao apara: (ImperiumTranscricao semLembretes: (ImperiumTranscricao textoCru: c)).
	t size < 2 ifTrue: [^nil].
	((t beginsWith: '<') and: [(ImperiumTranscricao padrao: 'command-|task-notification|bash-|local-command|system-reminder' opcoes: '') casaEm: (ImperiumFormato corta: t em: 150)]) ifTrue: [^nil].
	(t beginsWith: '[Request interrupted') ifTrue: [^#interrompida].
	((ImperiumTranscricao verdade: org) not and: [#('Você é ' 'Rotina autom' 'Rodada autom' 'This session is being continued' 'Base directory for this skill')
		anySatisfy: [:p | (ImperiumFormato corta: t em: p size) = p]]) ifTrue: [^nil].
	^t! !

!ImperiumAgilidade methodsFor: 'private'!
ficha: d
	"o que interessa de um evento: {hora em texto. micros. é do usuário. resumo de compactação. digitado. resultados. ferramentas}; o resto não fica na memória"
	| ts usuario c resultados ferramentas h |
	ts := (d at: 'timestamp' ifAbsent: ['']) ifNil: [''].
	usuario := (d at: 'type') = 'user'.
	c := ImperiumTranscricao de: (d at: 'message' ifAbsent: [nil]) em: 'content'.
	(c isNil or: [c isString or: [c isKindOf: Dictionary]]) ifTrue: [c := #()].
	h := self humano: d.
	usuario
		ifTrue: [
			resultados := h isNil ifTrue: [(c select: [:x | (ImperiumTranscricao de: x em: 'type') = 'tool_result']) collect: [:x | | cc |
				cc := ImperiumTranscricao de: x em: 'content'.
				{ImperiumTranscricao verdade: (ImperiumTranscricao de: x em: 'is_error').
				(self partes: cc) anySatisfy: [:t | (t findString: 'Traceback (most recent call last)' startingAt: 1) > 0]}]]]
		ifFalse: [
			ferramentas := (c select: [:x | (ImperiumTranscricao de: x em: 'type') = 'tool_use']) collect: [:x | self ferramenta: x]].
	^{ts. ImperiumTranscricao micros: ts. usuario. ImperiumTranscricao verdade: (d at: 'isCompactSummary' ifAbsent: [nil]). h. resultados. ferramentas}! !

!ImperiumAgilidade methodsFor: 'private'!
partes: c
	c isNil ifTrue: [^#()].
	c isString ifTrue: [^{c}].
	^(c select: [:y | y isKindOf: Dictionary]) collect: [:y | (y at: 'text' ifAbsent: [nil]) ifNil: ['']]! !

!ImperiumAgilidade methodsFor: 'private'!
ferramenta: x
	"{nome. detalhe}: listagem (true ou false) no comando de console, caminho no Write, tipo no Agent, nome na Skill"
	| nome e v |
	nome := (x at: 'name' ifAbsent: ['']) ifNil: [''].
	e := x at: 'input' ifAbsent: [nil].
	(nome = 'Bash' or: [nome = 'PowerShell']) ifTrue: [
		v := (ImperiumTranscricao de: e em: 'command') ifNil: [''].
		^{nome. (ImperiumTranscricao padrao: 'Get-ChildItem|\bls\b|\bdir\b|\bfind\b|\btree\b' opcoes: '') casaEm: v}].
	nome = 'Write' ifTrue: [^{nome. (ImperiumTranscricao de: e em: 'file_path') ifNil: ['']}].
	nome = 'Agent' ifTrue: [^{nome. (ImperiumTranscricao de: e em: 'subagent_type') ifNil: ['general-purpose']}].
	nome = 'Skill' ifTrue: [^{nome. (ImperiumTranscricao de: e em: 'skill') ifNil: ['']}].
	^{nome. nil}! !

!ImperiumAgilidade methodsFor: 'private'!
registro: caminho sessao: sid
	| ev titulo ent tema humanas |
	ev := OrderedCollection new. titulo := ''. ent := nil.
	puladas := puladas + (ImperiumTranscricao linhasDe: caminho do: [:b |
		(ImperiumTranscricao linha: b tem: #('"user"' '"assistant"' '"ai-title"')) ifTrue: [ | d tipo |
			d := ImperiumTranscricao json: b. tipo := ImperiumTranscricao de: d em: 'type'.
			tipo = 'ai-title' ifTrue: [ | t | t := d at: 'aiTitle' ifAbsent: ['']. (ImperiumTranscricao verdade: t) ifTrue: [titulo := t]].
			((tipo = 'user' or: [tipo = 'assistant']) and: [(ImperiumTranscricao verdade: (d at: 'isSidechain' ifAbsent: [nil])) not]) ifTrue: [
				(ent isNil and: [ImperiumTranscricao verdade: (d at: 'entrypoint' ifAbsent: [nil])]) ifTrue: [ent := d at: 'entrypoint'].
				ev add: (self ficha: d)]]]) second.
	ev isEmpty ifTrue: [^self].
	ev := ImperiumNome ordena: ev por: [:f | f first].
	humanas := ev select: [:f | f fifth isString and: [f fifth isSymbol not]].
	(ent = 'sdk-cli' or: [humanas isEmpty]) ifTrue: [
		^self pares: ev do: [:i :m | (auto at: i) add: sid. autoMin at: i put: (autoMin at: i) + m]].
	tema := ImperiumNome minusculas: titulo , ' ' , (String streamContents: [:ws |
		(humanas copyFrom: 1 to: (4 min: humanas size)) do: [:f | ws nextPutAll: f fifth] separatedBy: [ws space]]).
	tema := (temas detect: [:t | (ImperiumTranscricao padrao: t value opcoes: '') casaEm: tema] ifNone: ['Outros' -> nil]) key.
	self pares: ev do: [:i :m |
		(semanas at: i) soma: #min em: m. (temaMin at: i) soma: tema em: m. (sessoes at: i) add: sid].
	self turnosDe: ev sessao: sid! !

!ImperiumAgilidade methodsFor: 'private'!
pares: ev do: umBloco
	1 to: ev size - 1 do: [:k | | a b i |
		a := (ev at: k) second. b := (ev at: k + 1) second. i := self semana: a.
		(i notNil and: [b notNil]) ifTrue: [umBloco value: i value: (self minutosDe: a a: b)]]! !

!ImperiumAgilidade methodsFor: 'private'!
turnosDe: ev sessao: sid
	"turno = {fim. semana. mensagem. ferramentas. minutos ativos}"
	| turno primeira gravou fecha anda |
	turno := nil. primeira := OrderedDictionary new. gravou := Dictionary new.
	fecha := [(turno notNil and: [turno first notNil and: [turno second notNil]]) ifTrue: [
		(turnos at: turno second) add: {turno fifth. sid. ImperiumFormato corta: turno third em: 120. turno fourth}]].
	anda := [:t | (turno notNil and: [t notNil]) ifTrue: [
		turno first ifNotNil: [:ini | turno at: 5 put: turno fifth + (self minutosDe: ini a: t)]. turno at: 1 put: t]].
	ev do: [:f | | t i s h |
		t := f second. i := self semana: t. s := i ifNotNil: [semanas at: i]. h := f fifth.
		f third
			ifTrue: [
				(f fourth and: [s notNil]) ifTrue: [s soma: #compactacoes].
				h == #interrompida
					ifTrue: [s ifNotNil: [s soma: #interrupcoes]]
					ifFalse: [
						h notNil
							ifTrue: [
								fecha value.
								turno := {t. i. h copyReplaceAll: (String with: Character lf) with: ' '. 0. 0.0}.
								s ifNotNil: [
									s soma: #msgs.
									((ImperiumTranscricao padrao: '\b(abr[ae]|abre|abrir|mostr[ae])\b.{0,40}\b(pdf|xls|xlsx|planilha|arquivo|dwg|mpp|docx|pasta)\b' opcoes: 'i') casaEm: h) ifTrue: [s soma: #abrir].
									((ImperiumTranscricao padrao: '\s*(continue|continua|retome|prossiga|siga|segue)\b' opcoes: 'i') comecaEm: h) ifTrue: [s soma: #continue].
									primeira at: i ifAbsentPut: [t]]]
							ifFalse: [
								s ifNotNil: [f sixth do: [:r |
									r first ifTrue: [s soma: #erros].
									r second ifTrue: [s soma: #tracebacks]]].
								anda value: t]]]
			ifFalse: [
				anda value: t.
				s ifNotNil: [(f at: 7) do: [:x |
					turno ifNotNil: [turno at: 4 put: turno fourth + 1].
					(self conta: x em: s semana: i sessao: sid) ifTrue: [gravou at: i ifAbsentPut: [t]]]]]].
	fecha value.
	primeira keysAndValuesDo: [:i :t0 | | g |
		g := gravou at: i ifAbsent: [nil].
		(g notNil and: [g >= t0]) ifTrue: [(primGrav at: i) add: ((g - t0) / 1000000) asFloat / 60]]! !

!ImperiumAgilidade methodsFor: 'private'!
conta: x em: s semana: i sessao: sid
	"soma uma chamada de ferramenta; true se foi gravação"
	| nome |
	nome := x first.
	s soma: #ferramentas.
	nome = 'Glob' ifTrue: [s soma: #listagens. ^false].
	(nome = 'Bash' or: [nome = 'PowerShell']) ifTrue: [x second ifTrue: [s soma: #listagens]. ^false].
	(#('Edit' 'Write' 'NotebookEdit') includes: nome) ifTrue: [
		(nome = 'Write' and: [(ImperiumTranscricao padrao: '\.(py|ps1|sh|st|js|cs)$' opcoes: 'i') casaEm: x second]) ifTrue: [
			s soma: #scripts.
			scripts add: {rotulos at: i. sid. self nomeDe: x second. x second}].
		^true].
	nome = 'Agent' ifTrue: [s soma: #subagentes. (agentes at: i) soma: x second].
	nome = 'Skill' ifTrue: [(skills at: i) soma: x second].
	(nome beginsWith: 'mcp__claude-in-chrome') ifTrue: [s soma: #chrome].
	^false! !

!ImperiumAgilidade methodsFor: 'private'!
nomeDe: caminho
	| k |
	k := caminho findLast: [:c | c = $/ or: [c = $\]].
	^caminho copyFrom: k + 1 to: caminho size! !

!ImperiumAgilidade methodsFor: 'resultado'!
em: indicador
	"valores por semana: #msgs #min #ferramentas #listagens #scripts #erros #tracebacks #subagentes #chrome #interrupcoes #compactacoes #continue #abrir"
	semanas ifNil: [self roda].
	^semanas collect: [:s | s em: indicador]! !

!ImperiumAgilidade methodsFor: 'resultado'!
puladas
	^puladas! !

!ImperiumAgilidade methodsFor: 'private'!
mediana: lista
	| x n |
	x := lista asArray copy sort. n := x size.
	n = 0 ifTrue: [^0].
	^n odd ifTrue: [x at: n // 2 + 1] ifFalse: [(x at: n // 2) + (x at: n // 2 + 1) / 2]! !

!ImperiumAgilidade methodsFor: 'private'!
soma: lista
	^lista inject: 0 into: [:a :b | a + b]! !

!ImperiumAgilidade methodsFor: 'resultado'!
indicadores
	"{nome. valores por semana. casas. sufixo}, na ordem do quadro"
	| w tl hora por |
	semanas ifNil: [self roda].
	w := [:k | semanas collect: [:s | s em: k]].
	hora := semanas collect: [:s | (s em: #min) / 60].
	por := [:k | (1 to: semanas size) asArray collect: [:i | ((semanas at: i) em: k) / ((hora at: i) max: 1.0e-9)]].
	tl := turnos collect: [:t | t collect: [:x | x first]].
	^{{'sessões interativas'. sessoes collect: [:s | s size]. 0. ''}.
	{'horas ativas (lacuna > 10 min corta)'. hora. 1. ''}.
	{'mensagens digitadas'. w value: #msgs. 0. ''}.
	{'minutos ativos por mensagem'. semanas collect: [:s | (s em: #msgs) = 0 ifTrue: [0] ifFalse: [(s em: #min) / (s em: #msgs)]]. 1. ''}.
	{'turnos'. tl collect: [:t | t size]. 0. ''}.
	{'mediana do turno (min ativos)'. tl collect: [:t | self mediana: t]. 1. ''}.
	{'% do tempo de turno em turnos > 1 h'. tl collect: [:t | 100 * (self soma: (t select: [:m | m > 60])) / ((self soma: t) max: 1)]. 0. ' %'}.
	{'turnos > 1 h'. tl collect: [:t | (t select: [:m | m > 60]) size]. 0. ''}.
	{'compactações de contexto'. w value: #compactacoes. 0. ''}.
	{'''continue/retome'' digitados'. w value: #continue. 0. ''}.
	{'interrupções'. w value: #interrupcoes. 0. ''}.
	{'pedidos ''abra/mostre o arquivo'''. w value: #abrir. 0. ''}.
	{'chamadas de ferramenta'. w value: #ferramentas. 0. ''}.
	{'ferramentas por hora ativa'. por value: #ferramentas. 0. ''}.
	{'listagens de pasta'. w value: #listagens. 0. ''}.
	{'listagens por hora ativa'. por value: #listagens. 1. ''}.
	{'scripts novos gravados (.py .ps1 .sh .st…)'. w value: #scripts. 0. ''}.
	{'scripts novos por hora ativa'. por value: #scripts. 1. ''}.
	{'erros de ferramenta'. w value: #erros. 0. ''}.
	{'erros por 100 ferramentas'. semanas collect: [:s | 100 * (s em: #erros) / ((s em: #ferramentas) max: 1)]. 1. ''}.
	{'tracebacks de Python'. w value: #tracebacks. 0. ''}.
	{'mediana até a 1ª gravação (min)'. primGrav collect: [:p | self mediana: p]. 1. ''}.
	{'subagentes lançados'. w value: #subagentes. 0. ''}.
	{'chamadas do Chrome'. w value: #chrome. 0. ''}.
	{'rodadas de agente automático (sessões)'. auto collect: [:s | s size]. 0. ''}.
	{'horas de agente automático'. autoMin collect: [:m | m / 60]. 1. ''}}! !

!ImperiumAgilidade methodsFor: 'resultado'!
tabela
	"ImperiumTabela indicador x semana (sem texto de mensagem)"
	^ImperiumTabela colunas: #('indicador') , rotulos linhas: (self indicadores collect: [:i | {i first} , (i second collect: [:v | (ImperiumFormato de: v casas: i third) , i fourth])])! !

!ImperiumAgilidade methodsFor: 'resultado'!
texto
	"o quadro do semanas.txt. Os turnos mais longos trazem o começo da mensagem: usar tabela para mostrar sem texto"
	| lf linha cab chaves porMais |
	semanas ifNil: [self roda].
	lf := Character lf.
	^String streamContents: [:ws |
		linha := [:nome :valores :casas :suf |
			ws nextPutAll: (ImperiumFormato esquerda: nome ate: 44).
			valores do: [:v | ws nextPutAll: (ImperiumFormato direita: (ImperiumFormato de: v casas: casas) , suf ate: 14)].
			ws nextPut: lf].
		ws nextPutAll: 'Agilidade por semana (sessões interativas, linha principal; mesma régua em todas as semanas)'; nextPut: lf; nextPut: lf.
		cab := (ImperiumFormato esquerda: 'indicador' ate: 44) , (String streamContents: [:c | rotulos do: [:r | c nextPutAll: (ImperiumFormato direita: r ate: 14)]]).
		ws nextPutAll: cab; nextPut: lf; nextPutAll: (String new: cab size withAll: $-); nextPut: lf.
		self indicadores do: [:i | linha valueWithArguments: i].
		ws nextPut: lf; nextPutAll: 'Tempo ativo por tema (% das horas da semana)'; nextPut: lf.
		chaves := ImperiumContagem new.
		temaMin do: [:c | c chaves do: [:k | chaves soma: k em: (c em: k)]].
		porMais := chaves maisComuns.
		porMais do: [:a | linha value: (ImperiumFormato corta: a key em: 44)
			value: ((1 to: semanas size) asArray collect: [:i | 100 * ((temaMin at: i) em: a key) / (((semanas at: i) em: #min) max: 1.0e-9)]) value: 0 value: ' %'].
		#(1 2) do: [:q | | tit fonte lim |
			tit := #('Skills mais carregadas' 'Subagentes por tipo') at: q. fonte := {skills. agentes} at: q. lim := #(12 8) at: q.
			ws nextPut: lf; nextPutAll: tit; nextPut: lf.
			1 to: rotulos size do: [:i | ws nextPutAll: '  '; nextPutAll: (rotulos at: i); nextPutAll: ': ';
				nextPutAll: ((fonte at: i) texto: ((fonte at: i) maisComuns: lim) por: ' · '); nextPut: lf]].
		ws nextPut: lf; nextPutAll: 'Turnos mais longos da última semana'; nextPut: lf.
		self maisLongos do: [:x |
			ws nextPutAll: '  '; nextPutAll: (ImperiumFormato direita: (ImperiumFormato de: x first casas: 0) ate: 6); nextPutAll: ' min · ';
				nextPutAll: (ImperiumFormato direita: x fourth ate: 4); nextPutAll: ' ferramentas · '; nextPutAll: x second; nextPutAll: ' · ';
				nextPutAll: (ImperiumFormato corta: x third em: 100); nextPut: lf]]! !

!ImperiumAgilidade methodsFor: 'private'!
maisLongos
	| k r |
	k := 0.
	r := (turnos last asArray collect: [:x | k := k + 1. {k. x}]) sort: [:a :b |
		a second first > b second first or: [a second first = b second first and: [a first <= b first]]].
	^(r copyFrom: 1 to: (12 min: r size)) collect: [:x | x second]! !

!ImperiumAgilidade methodsFor: 'gravar'!
gravarEm: umaPasta
	"semanas.txt, scripts.csv e turnos.csv (trazem o começo das mensagens: só em pasta de trabalho)"
	| linhas |
	ImperiumCaminho garantePasta: umaPasta.
	ImperiumTranscricao grava: self texto em: umaPasta , '\semanas.txt'.
	ImperiumTranscricao gravaCsv: {#('semana' 'sessao' 'nome' 'caminho')} , scripts separador: $; bom: true em: umaPasta , '\scripts.csv'.
	linhas := OrderedCollection with: #('semana' 'min' 'sessao' 'ferramentas' 'mensagem').
	1 to: rotulos size do: [:i | (turnos at: i) do: [:t | linhas add: {rotulos at: i. ImperiumFormato de: t first casas: 1. t second. t fourth. t third}]].
	ImperiumTranscricao gravaCsv: linhas separador: $; bom: true em: umaPasta , '\turnos.csv'.
	^self printString , ' → ' , umaPasta! !

!ImperiumAgilidade methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'ImperiumAgilidade '; nextPutAll: (String streamContents: [:ws | rotulos do: [:r | ws nextPutAll: r] separatedBy: [ws nextPutAll: ' | ']]).
	semanas ifNotNil: [
		aStream nextPutAll: ': '; print: arquivos; nextPutAll: ' registros, '; print: puladas; nextPutAll: ' linhas puladas; mensagens '.
		(self em: #msgs) do: [:m | aStream print: m] separatedBy: [aStream nextPutAll: ' | ']]! !
