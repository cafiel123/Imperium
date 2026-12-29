'Imperium-Otimiza.st (agente B, 25/12/2026): otimizações medidas. ImperiumCru (texto sem aspas nem aspas dobradas), ImperiumCorte (corte de cabeça e cauda), Imperium (atalhos de uma mensagem para as tarefas mais frequentes da linha de base, lote de expressões com resposta única e ajuda curta por assunto).'!

Object subclass: #ImperiumCru
	instanceVariableNames: 'texto'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Otimiza'!

!ImperiumCru commentStamp: 'imperium 12/25/2026' prior: 0!
Texto que se imprime como é: sem as aspas do printString e sem dobrar as aspas de dentro. É o que os atalhos do Imperium devolvem, para a resposta do /eval sair limpa.!

!ImperiumCru class methodsFor: 'criação'!
de: umTexto
	^self new setTexto: umTexto asString! !

!ImperiumCru methodsFor: 'acesso'!
setTexto: t
	texto := t! !

!ImperiumCru methodsFor: 'acesso'!
texto
	^texto! !

!ImperiumCru methodsFor: 'acesso'!
size
	^texto size! !

!ImperiumCru methodsFor: 'acesso'!
lines
	^texto lines! !

!ImperiumCru methodsFor: 'acesso'!
asString
	^texto! !

!ImperiumCru methodsFor: 'acesso'!
= outro
	^(outro isKindOf: ImperiumCru) and: [outro texto = texto]! !

!ImperiumCru methodsFor: 'acesso'!
hash
	^texto hash! !

!ImperiumCru methodsFor: 'printing'!
printOn: s
	s nextPutAll: texto! !

!ImperiumCru methodsFor: 'printing'!
comoJson
	^texto! !

Object subclass: #ImperiumCorte
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Otimiza'!

!ImperiumCorte commentStamp: 'imperium 12/25/2026' prior: 0!
Corte inteligente: guarda a cabeça e a cauda de uma lista de linhas e diz quantas ficaram no meio; corta cada linha comprida. Serve a tabelas, saídas de comando e listas.!

!ImperiumCorte class methodsFor: 'corte'!
linhas: umaColecao cabeca: h cauda: t largura: w
	"texto com as h primeiras e as t últimas linhas (cada uma com até w caracteres) e a contagem do que ficou no meio"
	| ls ws n |
	ls := umaColecao asArray.
	n := ls size.
	ws := WriteStream on: String new.
	n <= (h + t + 1)
		ifTrue: [ls do: [:l | ws nextPutAll: (self linha: l largura: w)] separatedBy: [ws nextPut: Character lf]]
		ifFalse: [
			(ls copyFrom: 1 to: h) do: [:l | ws nextPutAll: (self linha: l largura: w); nextPut: Character lf].
			ws nextPutAll: '… (+'; nextPutAll: (ImperiumTexto milhar: n - h - t); nextPutAll: ' linhas) …'.
			(ls copyFrom: n - t + 1 to: n) do: [:l | ws nextPut: Character lf; nextPutAll: (self linha: l largura: w)]].
	^ws contents! !

!ImperiumCorte class methodsFor: 'corte'!
linha: l largura: w
	| s |
	s := l asString.
	s size <= w ifTrue: [^s].
	^(s copyFrom: 1 to: w - 1) , '…'! !

!ImperiumCorte class methodsFor: 'corte'!
texto: umTexto maximo: m
	"corta um texto em m caracteres guardando cabeça (2/3) e cauda (1/3)"
	| s c |
	s := umTexto asString.
	s size <= m ifTrue: [^s].
	c := m * 2 // 3.
	^(s copyFrom: 1 to: c) , '
… (+' , (ImperiumTexto milhar: s size - m) , ' caracteres) …
' , (s copyFrom: s size - (m - c) + 1 to: s size)! !

!ImperiumCorte class methodsFor: 'corte'!
celula: v
	"valor de banco em texto curto"
	v isNil ifTrue: [^''].
	(v isKindOf: Float) ifTrue: [^(v roundTo: 0.0001) printString].
	(v isString) ifTrue: [^self linha: (v copyReplaceAll: (String with: Character lf) with: ' ') largura: 40].
	^self linha: v printString largura: 40! !

Object subclass: #Imperium
	instanceVariableNames: ''
	classVariableNames: 'MaximoDoLote'
	poolDictionaries: ''
	category: 'Imperium-Otimiza'!

!Imperium commentStamp: 'imperium 12/25/2026' prior: 0!
Atalhos de uma mensagem (resposta curta e crua) para as tarefas mais frequentes da IA: ler trecho, achar texto, listar, contar, maiores, recentes, gravar, comando, SQL, JSON, HTTP; lote de expressões numa chamada; ajuda curta. Imperium ajuda mostra tudo em poucas linhas.!

!Imperium class methodsFor: 'ajuda'!
ajuda
	^ImperiumCru de: 'Imperium (atalhos, resposta crua). Imperium ajuda: ''arquivo''|''pasta''|''sql''|''sh''|''json''|''lote''.
ler: a [de: i ate: j] · grep: t em: p [arquivos: ''*.st''] [linhas: true] · lista: p [filtro: f] · conta: p filtro: f
maiores: n em: p [filtro: f] · recentes: n em: p · grava: a texto: t · sh: c · ps: c · sql: s [limite: n] · valor: s
json: a em: ''x.0.y'' · get: url [em: ''x''] · lote: {[...]. [...]} · cru: x'! !

!Imperium class methodsFor: 'ajuda'!
ajuda: assunto
	| a |
	a := assunto asString asLowercase.
	(a beginsWith: 'arq') ifTrue: [^ImperiumCru de: 'Imperium ler: a (40 primeiras + total) | ler: a de: i ate: j (''i: linha'') | grava: a texto: t (nunca por cima) | json: a em: ''x.0.y''. Objeto: ImperiumArquivo em: a (existe tamanho data linhas primeiras: ultimas: procurar: gravar:substituindo:).'].
	(a beginsWith: 'pas') ifTrue: [^ImperiumCru de: 'Imperium lista: p filtro: ''*.st;*.md'' (relativos, com subpastas) | conta: p filtro: f | maiores: n em: p filtro: f | recentes: n em: p | grep: t em: p arquivos: f [linhas: true]. Objeto: ImperiumPasta em: p (arquivos todosOsArquivos: resumoArvore procurar:em:).'].
	(a beginsWith: 'sql') | (a beginsWith: 'ban') ifTrue: [^ImperiumCru de: 'Imperium sql: ''select ...'' (só leitura; até 40 linhas inteira, senão cabeça 15 + cauda 3; célula até 40) | sql: s limite: n | valor: s. Objeto: ImperiumPontePg default (query: query:args: valor:). Tabelas: Imperium sql: ''select table_schema, count(*) from information_schema.tables group by 1''.'].
	(a beginsWith: 'sh') | (a beginsWith: 'pro') | (a beginsWith: 'ps') ifTrue: [^ImperiumCru de: 'Imperium sh: ''cmd'' (Git Bash) | ps: ''cmd'' (PowerShell): saída com cabeça 20 + cauda 10 linhas; código e erro só se falhar. Objeto: ImperiumBash/ImperiumPowerShell rodar: (ImperiumResultado: saida erro codigo linhas resumo).'].
	(a beginsWith: 'jso') | (a beginsWith: 'htt') ifTrue: [^ImperiumCru de: 'Imperium json: a em: ''x.0.y'' | get: url | get: url em: ''itens''. Objetos: ImperiumJson ler: t / deArquivo: a (em: resumo chaves valores:), ImperiumHttp get: / post:json:.'].
	(a beginsWith: 'lot') ifTrue: [^ImperiumCru de: 'Imperium lote: {[expr1]. [expr2]. ...}: uma chamada, uma linha numerada por expressão (até 400 caracteres cada; erro de uma não derruba as outras). Imperium lote: blocos max: n.'].
	^self ajuda! !

!Imperium class methodsFor: 'texto'!
cru: x
	^ImperiumCru de: ((x isString) ifTrue: [x] ifFalse: [x printString])! !

!Imperium class methodsFor: 'lote'!
maximoDoLote
	^MaximoDoLote ifNil: [400]! !

!Imperium class methodsFor: 'lote'!
lote: blocos
	^self lote: blocos max: self maximoDoLote! !

!Imperium class methodsFor: 'lote'!
lote: blocos max: m
	"cada bloco roda isolado; uma linha por resultado, numerada; erro vira 'ERRO: ...' só naquela linha"
	| ws |
	ws := WriteStream on: String new.
	blocos withIndexDo: [:b :i | | r |
		r := [| v | v := b value. (v isString) ifTrue: [v] ifFalse: [v printString]]
			on: Error do: [:e | e return: 'ERRO: ' , e class name , ': ' , (e messageText ifNil: [e description]) asString].
		i > 1 ifTrue: [ws nextPut: Character lf].
		ws print: i; nextPutAll: ') '; nextPutAll: (ImperiumCorte texto: r maximo: m)].
	^ImperiumCru de: ws contents! !

!Imperium class methodsFor: 'arquivos'!
ler: arq
	| a ls n |
	a := ImperiumArquivo em: arq.
	n := a contaLinhas.
	ls := (a primeiras: 40) lines.
	^ImperiumCru de: (self numeradas: ls desde: 1) , (n > 40 ifTrue: ['
… (' , (ImperiumTexto milhar: n) , ' linhas; Imperium ler: a de: 41 ate: …)'] ifFalse: [''])! !

!Imperium class methodsFor: 'arquivos'!
ler: arq de: i ate: j
	^ImperiumCru de: (self numeradas: ((ImperiumArquivo em: arq) linhasDe: i ate: j) lines desde: i)! !

!Imperium class methodsFor: 'arquivos'!
numeradas: ls desde: i
	| ws |
	ws := WriteStream on: String new.
	ls withIndexDo: [:l :k | k > 1 ifTrue: [ws nextPut: Character lf]. ws print: i + k - 1; nextPutAll: ': '; nextPutAll: (ImperiumCorte linha: l largura: 300)].
	^ws contents! !

!Imperium class methodsFor: 'arquivos'!
grava: arq texto: t
	| a |
	a := ImperiumArquivo em: arq.
	a gravar: t.
	^ImperiumCru de: 'gravado ' , a nome , ' (' , (ImperiumTexto milhar: a tamanho) , ' bytes)'! !

!Imperium class methodsFor: 'arquivos'!
json: arq em: caminho
	| v |
	v := (ImperiumJson deArquivo: arq) em: caminho.
	^self cru: ((v isKindOf: ImperiumJson) ifTrue: [v resumo] ifFalse: [v])! !

!Imperium class methodsFor: 'pastas'!
arquivosDe: pasta filtro: f
	^(ImperiumPasta em: pasta) todosOsArquivos: f! !

!Imperium class methodsFor: 'pastas'!
relativo: umImpArquivo a: pasta
	| c p |
	c := umImpArquivo entrada pathName.
	p := pasta asDirectoryEntry pathName.
	^(c beginsWith: p) ifTrue: [c copyFrom: p size + 1 to: c size] ifFalse: [c]! !

!Imperium class methodsFor: 'pastas'!
semBarra: s
	^(s notEmpty and: [s first = $\ or: [s first = $/]]) ifTrue: [s copyFrom: 2 to: s size] ifFalse: [s]! !

!Imperium class methodsFor: 'pastas'!
conta: pasta filtro: f
	^(self arquivosDe: pasta filtro: f) size! !

!Imperium class methodsFor: 'pastas'!
lista: pasta
	^self lista: pasta filtro: '*'! !

!Imperium class methodsFor: 'pastas'!
lista: pasta filtro: f
	| l nomes |
	l := self arquivosDe: pasta filtro: f.
	nomes := l collect: [:a | self semBarra: (self relativo: a a: pasta)].
	^ImperiumCru de: (ImperiumTexto milhar: l size) , ' arquivos, ' , (ImperiumTexto tamanhoLegivel: (l inject: 0 into: [:s :a | s + a tamanho])) , '
' , (ImperiumCorte linhas: nomes asArray sort cabeca: 100 cauda: 0 largura: 160)! !

!Imperium class methodsFor: 'pastas'!
maiores: n em: pasta
	^self maiores: n em: pasta filtro: '*'! !

!Imperium class methodsFor: 'pastas'!
maiores: n em: pasta filtro: f
	^ImperiumCru de: (((self arquivosDe: pasta filtro: f) maiores: n) asArray
		inject: '' into: [:t :a | (t isEmpty ifTrue: [''] ifFalse: [t , '
']) , (ImperiumTexto tamanhoLegivel: a tamanho) , ' ' , (self semBarra: (self relativo: a a: pasta))])! !

!Imperium class methodsFor: 'pastas'!
recentes: n em: pasta
	^self recentes: n em: pasta filtro: '*'! !

!Imperium class methodsFor: 'pastas'!
recentes: n em: pasta filtro: f
	^ImperiumCru de: (((self arquivosDe: pasta filtro: f) recentes: n) asArray
		inject: '' into: [:t :a | (t isEmpty ifTrue: [''] ifFalse: [t , '
']) , (ImperiumTexto data: a data) , ' ' , (self semBarra: (self relativo: a a: pasta))])! !

!Imperium class methodsFor: 'pastas'!
grep: texto em: pasta
	^self grep: texto em: pasta arquivos: '*' linhas: false! !

!Imperium class methodsFor: 'pastas'!
grep: texto em: pasta arquivos: f
	^self grep: texto em: pasta arquivos: f linhas: false! !

!Imperium class methodsFor: 'pastas'!
grep: texto em: pasta arquivos: f linhas: comTexto
	"por arquivo: 'caminho relativo: 12, 40, 77' (sem o texto da linha) ou, com linhas: true, 'caminho:12: linha' (até 20 linhas, cada uma até 120)"
	| porArq total ws arqs |
	porArq := OrderedDictionary new.
	total := 0.
	arqs := self arquivosDe: pasta filtro: f.
	arqs do: [:a | | achados |
		achados := [a procurar: texto] on: Error do: [:e | e return: #()].
		achados isEmpty ifFalse: [
			total := total + achados size.
			porArq at: (self semBarra: (self relativo: a a: pasta)) put: achados]].
	ws := WriteStream on: String new.
	ws nextPutAll: (ImperiumTexto milhar: total); nextPutAll: ' linhas em '; print: porArq size; nextPutAll: ' arquivos'.
	comTexto
		ifTrue: [| ls |
			ls := OrderedCollection new.
			porArq keysAndValuesDo: [:k :v | v do: [:l | ls add: k , ':' , l]].
			ws nextPut: Character lf; nextPutAll: (ImperiumCorte linhas: ls cabeca: 20 cauda: 0 largura: 120)]
		ifFalse: [| ls |
			ls := OrderedCollection new.
			porArq keysAndValuesDo: [:k :v | ls add: k , ': ' , ((v collect: [:l | l copyUpTo: $:]) asArray inject: '' into: [:t :x | t isEmpty ifTrue: [x] ifFalse: [t , ', ' , x]])].
			ws nextPut: Character lf; nextPutAll: (ImperiumCorte linhas: ls cabeca: 40 cauda: 0 largura: 200)].
	^ImperiumCru de: ws contents! !

!Imperium class methodsFor: 'processo'!
sh: cmd
	^self saidaDe: (ImperiumBash rodar: cmd)! !

!Imperium class methodsFor: 'processo'!
ps: cmd
	^self saidaDe: (ImperiumPowerShell rodar: cmd)! !

!Imperium class methodsFor: 'processo'!
saidaDe: r
	"saída com cabeça 20 e cauda 10 linhas; código e erro só quando falha"
	| ws |
	ws := WriteStream on: String new.
	ws nextPutAll: (ImperiumCorte linhas: (self semVaziasNoFim: r saida lines) cabeca: 20 cauda: 10 largura: 300).
	r ok ifFalse: [
		ws nextPutAll: '
[código '; print: r codigo; nextPutAll: (r tempoEsgotado ifTrue: [', tempo esgotado'] ifFalse: ['']); nextPutAll: '] '.
		ws nextPutAll: (ImperiumCorte linhas: r erro lines cabeca: 5 cauda: 5 largura: 300)].
	^ImperiumCru de: ws contents! !

!Imperium class methodsFor: 'banco'!
sql: texto
	^self sql: texto limite: 200! !

!Imperium class methodsFor: 'banco'!
sql: texto limite: n
	"tabela crua: cabeçalho + linhas por TAB; até 40 linhas inteira, acima disso cabeça 15 e cauda 3; célula até 40 caracteres; total no fim quando cortou"
	| r ls tab |
	r := ImperiumPontePg default query: texto limite: n.
	tab := String with: Character tab.
	ls := OrderedCollection new.
	ls add: (r colunas inject: '' into: [:t :c | t isEmpty ifTrue: [c asString] ifFalse: [t , tab , c asString]]).
	r linhas do: [:l | ls add: ((l inject: nil into: [:t :v | t isNil ifTrue: [ImperiumCorte celula: v] ifFalse: [t , tab , (ImperiumCorte celula: v)]]) ifNil: [''])].
	^ImperiumCru de: (ls size <= 41 ifTrue: [ImperiumCorte linhas: ls cabeca: 41 cauda: 0 largura: 400] ifFalse: [ImperiumCorte linhas: ls cabeca: 16 cauda: 3 largura: 400]) ,
		(r truncado ifTrue: ['
[limite ' , n printString , (r total ifNil: [''] ifNotNil: [:t | ' de ' , t printString]) , ']'] ifFalse: [''])! !

!Imperium class methodsFor: 'banco'!
valor: texto
	^self cru: (ImperiumPontePg default valor: texto)! !

!Imperium class methodsFor: 'http'!
get: url
	| r |
	r := ImperiumHttp get: url.
	^ImperiumCru de: (r ok ifTrue: [ImperiumCorte texto: r texto maximo: 1500] ifFalse: [r printString])! !

!Imperium class methodsFor: 'http'!
get: url em: caminho
	| v |
	v := (ImperiumHttp get: url) json em: caminho.
	^self cru: ((v isKindOf: ImperiumJson) ifTrue: [v texto] ifFalse: [v])! !

!Imperium class methodsFor: 'processo'!
semVaziasNoFim: linhas
	"tira as linhas vazias do fim (a quebra final da saída não conta como linha)"
	| ls |
	ls := linhas asOrderedCollection.
	[ls notEmpty and: [ls last isEmpty]] whileTrue: [ls removeLast].
	^ls! !
