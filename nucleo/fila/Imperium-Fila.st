'Imperium-Fila: fila de trabalho longo com estado em disco (ImperiumFila, ImperiumFilaItem), no mesmo arquivo do fila.py. Requer Imperium-Fila-Estado. 27/12/2026.'!

Object subclass: #ImperiumFila
	instanceVariableNames: 'pasta estado'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Fila'!

Object subclass: #ImperiumFilaItem
	instanceVariableNames: 'fila id saidas conferido falta nota'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Fila'!

!ImperiumFila commentStamp: 'W24 27/Dec/2026' prior: 0!
Fila de trabalho longo com estado em disco, no mesmo FILA_ESTADO.json do fila.py (os dois convivem na mesma fila). (ImperiumFila em: 'C:\pasta') resumo, status, proximo, assume, prompt:, item:, pergunta:texto:adotado:, decide:resposta:, adiciona:, relatorio. Marcar: ((fila item: 'A') saida: 'C:\x.txt'; conferido: 'abri e li'; falta: 'nada') marca: 'feito'. ImperiumFila cria:titulo:itens:, ImperiumFila procura:. ImperiumFila cmd: 'status "C:\pasta"' aceita a linha do fila.py e devolve o mesmo texto. Toda gravação segura a trava e relê o arquivo antes.!

!ImperiumFilaItem commentStamp: 'W24 27/Dec/2026' prior: 0!
Um item da fila: titulo status descricao saidas notas; prompt; e o que vai ser marcado: saida: conferido: falta: nota: e, por fim, marca: 'feito' (ou feito, falhou: 'motivo'). Nada é gravado antes do marca:.!

!ImperiumFila class methodsFor: 'constantes'!
situacoes
	^#('pendente' 'em_andamento' 'feito' 'conferido' 'falhou' 'pulado' 'bloqueado')! !

!ImperiumFila class methodsFor: 'constantes'!
fechadas
	^#('feito' 'conferido' 'pulado')! !

!ImperiumFila class methodsFor: 'constantes'!
script
	"O caminho que o FILA_ESTADO.md e o prompt mandam rodar: o fila.py, que serve com o Imperium no ar ou não.
	 Pasta pela variável de ambiente IMPERIUM_SCRIPTS (a primeira das suas pastas que o tem); vazia = só o nome (fila.py no PATH ou na pasta corrente)."
	^(ImperiumWin32 arquivoDosScripts: 'fila.py') ifNil: ['fila.py']! !

!ImperiumFila class methodsFor: 'constantes'!
regrasPadrao
	^#('Faça só o item recebido; não abra outro trabalho.'
		'Dúvida pequena não para a fila: registre a pergunta com ''fila.py pergunta'', adote o padrão mais conservador e siga.'
		'Padrão conservador = não apagar, não sobrescrever (cópia nova ou backup antes), não enviar nada para fora, não aprovar nem assinar, não tocar em peça assinada ou congelada, manter o que o documento oficial diz, menor escopo.'
		'Grave em disco a cada etapa: o item tem de sobreviver a uma queda ou a um resumo da conversa.'
		'Só afirme o que verificou no resultado (o arquivo existe e abre; desenho conferido por imagem).'
		'Mesmo erro duas vezes: pare o item, marque ''falhou'' com o motivo e devolva; não insista.')! !

!ImperiumFila class methodsFor: 'criar'!
em: umaPasta
	^self new setPasta: (ImperiumEstado completo: umaPasta)! !

!ImperiumFila class methodsFor: 'criar'!
cria: umaPasta titulo: t itens: linhas
	"linhas: 'ID|título|descrição', 'ID|título' ou só 'título'"
	^self cria: umaPasta titulo: t itens: linhas contexto: nil regras: #() decisoes: #()! !

!ImperiumFila class methodsFor: 'criar'!
cria: umaPasta titulo: t itens: linhas contexto: c regras: rs decisoes: ds
	"Answer o texto do fila.py criar; recusa pasta que já tem fila"
	^(self em: umaPasta) criaTitulo: t itens: linhas contexto: c regras: rs decisoes: ds! !

!ImperiumFila class methodsFor: 'criar'!
itemNovo: umaLinha numero: n
	| partes i resto d |
	partes := OrderedCollection new.
	resto := umaLinha.
	[partes size < 2 and: [(i := resto indexOf: $| ifAbsent: [0]) > 0]] whileTrue: [
		partes add: (ImperiumEstado apara: (resto copyFrom: 1 to: i - 1)).
		resto := resto copyFrom: i + 1 to: resto size].
	partes add: (ImperiumEstado apara: resto).
	partes size = 1 ifTrue: [partes addFirst: (ImperiumTexto dois: n)].
	partes size = 2 ifTrue: [partes add: ''].
	d := OrderedDictionary new.
	d at: 'id' put: partes first; at: 'titulo' put: (partes at: 2); at: 'descricao' put: (partes at: 3); at: 'status' put: 'pendente';
		at: 'tentativas' put: 0; at: 'inicio' put: nil; at: 'fim' put: nil; at: 'saidas' put: #(); at: 'conferido' put: ''; at: 'falta' put: '';
		at: 'notas' put: #().
	^d! !

!ImperiumFila class methodsFor: 'criar'!
linhasDe: umArquivo
	"Linhas de um arquivo de itens, sem as vazias e as que começam por #"
	^(ImperiumArquivo em: (ImperiumEstado completo: umArquivo)) linhas reject: [:l | | s | s := ImperiumEstado apara: l. s isEmpty or: [s first = $#]]! !

!ImperiumFila class methodsFor: 'procurar'!
procura
	^self procura: self raizPadrao! !

!ImperiumFila class methodsFor: 'procurar'!
raizPadrao
	"Onde procurar filas quando não se diz a raiz: a variável de ambiente IMPERIUM_FILAS; sem ela, %LOCALAPPDATA%\imperium_trabalho"
	| v |
	v := ImperiumWin32 variavel: 'IMPERIUM_FILAS'.
	(v notNil and: [(ImperiumEstado apara: v) notEmpty]) ifTrue: [^(ImperiumEstado apara: v) copyReplaceAll: '/' with: '\'].
	^(ImperiumWin32 variavel: 'LOCALAPPDATA') , '\imperium_trabalho'! !

!ImperiumFila class methodsFor: 'procurar'!
procura: raiz
	^self procura: raiz profundidade: 4! !

!ImperiumFila class methodsFor: 'procurar'!
procura: umaRaiz profundidade: niveis
	"Texto do fila.py procurar: as filas abaixo da raiz, da mais recente à mais antiga"
	| raiz achados |
	raiz := ImperiumEstado completo: umaRaiz.
	achados := self achadas: raiz profundidade: niveis.
	achados isEmpty ifTrue: [^'nenhuma fila em ' , raiz , ' (até ' , niveis printString , ' níveis)'].
	^ImperiumTexto junta: (achados collect: [:a | self linhaDe: a])! !

!ImperiumFila class methodsFor: 'private'!
linhaDe: achado
	| c abertos |
	c := achado at: 4.
	abertos := c anySatisfy: [:p | p value > 0 and: [p key = 'pendente' or: [p key = 'em_andamento']]].
	^(abertos ifTrue: ['ABERTA '] ifFalse: ['fechada']) , ' ' , (achado first = 0 ifTrue: ['?'] ifFalse: [ImperiumBr momento: achado first]) , '  ' ,
		(achado at: 3) , '  [' , (self textoDe: c) , ']' , (String with: Character lf) , '        ' , (achado at: 2)! !

!ImperiumFila class methodsFor: 'private'!
achadas: raiz profundidade: niveis
	"{data. pasta. título. contagem}, por data decrescente"
	| lista pilha |
	lista := OrderedCollection new.
	pilha := OrderedCollection with: {raiz. 0}.
	[pilha isEmpty] whileFalse: [ | par filhos arq |
		par := pilha removeLast.
		filhos := (ImperiumListagem filhosDe: par first) ifNil: [#()].
		arq := filhos detect: [:i | i ehPasta not and: [i nome = 'FILA_ESTADO.json']] ifNone: [nil].
		arq ifNotNil: [lista add: (self achada: arq em: par first)].
		par second < niveis ifTrue: [
			filhos do: [:i | (i ehPasta and: [i desvio ~~ #link and: [(self pula: i nome) not]]) ifTrue: [pilha add: {ImperiumCaminho junta: par first com: i nome. par second + 1}]]]].
	^(ImperiumNome ordena: lista por: [:a | a second]) reverse sort: [:a :b | a first >= b first]! !

!ImperiumFila class methodsFor: 'private'!
pula: nome
	^(nome beginsWith: '.') or: [(nome beginsWith: '_quarentena') or: [(nome beginsWith: '__pycache__') or: [nome asUppercase = 'SUPERADO']]]! !

!ImperiumFila class methodsFor: 'private'!
achada: umItem em: umaPasta
	| e |
	^[e := ImperiumEstado le: (ImperiumCaminho junta: umaPasta com: 'FILA_ESTADO.json').
	  {umItem quando. umaPasta. e at: 'titulo'. self contagemDe: e}]
		on: Error do: [:x | x return: {0. umaPasta. '(ilegível: ' , x description , ')'. #()}]! !

!ImperiumFila class methodsFor: 'private'!
contagemDe: e
	"Array de situação -> quantos, na ordem de sempre"
	| c |
	c := self situacoes collect: [:s | s -> 0].
	(e at: 'itens') do: [:it | | a |
		a := c detect: [:p | p key = (it at: 'status')] ifNone: [^ImperiumErro signal: 'situação desconhecida na fila: ' , (it at: 'status') asString].
		a value: a value + 1].
	^c! !

!ImperiumFila class methodsFor: 'private'!
textoDe: contagem
	^ImperiumEstado junta: ((contagem select: [:p | p value > 0]) collect: [:p | p key , ' ' , p value printString]) com: ', '! !

!ImperiumFila class methodsFor: 'linha de comando'!
cmd: linhaOuArgumentos
	"A linha do fila.py ('marcar ""C:\x"" A --status feito') ou o Array dos argumentos -> o texto que o fila.py imprimiria. Erro é ImperiumErro com a mesma mensagem"
	| args c r p |
	args := linhaOuArgumentos isString ifTrue: [ImperiumCaixa separa: linhaOuArgumentos] ifFalse: [linhaOuArgumentos asArray].
	args isEmpty ifTrue: [^self ajuda].
	c := args first.
	r := ImperiumCaixa opcoes: args allButFirst aceitas: ((self usos detect: [:u | u first = c] ifNone: [^ImperiumErro signal: 'comando desconhecido: ' , c , '. ' , self ajuda]) at: 3).
	p := r first.
	r := r second.
	self confere: p opcoes: r uso: (self usos detect: [:u | u first = c]).
	c = 'procurar' ifTrue: [^self procura: (p isEmpty ifTrue: [self raizPadrao] ifFalse: [p first]) profundidade: (r at: '--profundidade' ifAbsent: [4])].
	^(self em: p first) cmd: c posicionais: p opcoes: r! !

!ImperiumFila class methodsFor: 'linha de comando'!
usos
	"comando, quantos posicionais (mínimo e máximo), opções aceitas, obrigatórias"
	^#(
		('criar' (1 1) (('--titulo' texto) ('--contexto' texto) ('--regra' lista) ('--decisao' lista) ('--item' lista) ('--itens-de' texto)) ('--titulo'))
		('status' (1 1) () ())
		('resumo' (1 1) () ())
		('proximo' (1 1) (('--assumir' liga)) ())
		('prompt' (2 2) () ())
		('marcar' (2 2) (('--status' texto) ('--saida' lista) ('--conferido' texto) ('--falta' texto) ('--nota' texto)) ('--status'))
		('pergunta' (2 2) (('--texto' texto) ('--adotado' texto)) ('--texto' '--adotado'))
		('decidir' (2 2) (('--resposta' texto)) ('--resposta'))
		('adicionar' (1 1) (('--item' lista) ('--itens-de' texto)) ())
		('relatorio' (1 1) () ())
		('procurar' (0 1) (('--profundidade' inteiro)) ()))! !

!ImperiumFila class methodsFor: 'linha de comando'!
confere: p opcoes: d uso: u
	(p size between: u second first and: u second second) ifFalse: [
		^ImperiumErro signal: u first , ': esperava ' , u second second printString , ' argumento(s) antes das opções, veio ' , p size printString].
	(u at: 4) do: [:o | (d includesKey: o) ifFalse: [^ImperiumErro signal: u first , ': falta ' , o]]! !

!ImperiumFila class methodsFor: 'linha de comando'!
ajuda
	^'ImperiumFila cmd: ''<comando> "<pasta>" ...''; comandos: ' , (ImperiumEstado junta: (self usos collect: [:u | u first]) com: ', ')! !

!ImperiumFila methodsFor: 'initialization'!
setPasta: umCaminho
	pasta := umCaminho! !

!ImperiumFila methodsFor: 'acesso'!
pasta
	^pasta! !

!ImperiumFila methodsFor: 'acesso'!
arquivo
	^ImperiumCaminho junta: pasta com: 'FILA_ESTADO.json'! !

!ImperiumFila methodsFor: 'acesso'!
estado
	"O estado lido do disco agora (OrderedDictionary)"
	| p |
	p := self arquivo.
	((ImperiumCaminho existe: p) and: [(ImperiumCaminho ehPasta: p) not]) ifFalse: [
		^ImperiumErro signal: 'não há fila em ' , pasta , ' (falta FILA_ESTADO.json). Crie com ''fila.py criar''.'].
	^estado := ImperiumEstado le: p! !

!ImperiumFila methodsFor: 'acesso'!
item: umId
	"ImperiumFilaItem; o arquivo é relido a cada pedido"
	self itemNoEstado: umId de: self estado.
	^ImperiumFilaItem new setFila: self id: umId asString! !

!ImperiumFila methodsFor: 'acesso'!
itens
	^ImperiumLista de: ((self estado at: 'itens') collect: [:i | ImperiumFilaItem new setFila: self id: (i at: 'id')])! !

!ImperiumFila methodsFor: 'acesso'!
itens: umaSituacao
	"itens com a situação dada: 'pendente', 'em_andamento', 'feito'..."
	^ImperiumLista de: ((self com: umaSituacao em: self estado) collect: [:i | ImperiumFilaItem new setFila: self id: (i at: 'id')])! !

!ImperiumFila methodsFor: 'private'!
itemNoEstado: umId de: e
	^(e at: 'itens') detect: [:i | (i at: 'id') = umId asString] ifNone: [
		ImperiumErro signal: 'item ''' , umId asString , ''' não existe na fila. Itens: ' , (ImperiumEstado junta: ((e at: 'itens') collect: [:i | i at: 'id']) com: ', ')]! !

!ImperiumFila methodsFor: 'private'!
com: umaSituacao em: e
	^(e at: 'itens') select: [:i | (i at: 'status') = umaSituacao]! !

!ImperiumFila methodsFor: 'private'!
t: x
	"valor num texto (nil sai como o Python escreve)"
	^x isNil ifTrue: ['None'] ifFalse: [x asString]! !

!ImperiumFila methodsFor: 'private'!
campo: k de: d
	^d at: k ifAbsent: [nil]! !

!ImperiumFila methodsFor: 'private'!
tem: k em: d
	^ImperiumEstado cheio: (d at: k ifAbsent: [nil])! !

!ImperiumFila methodsFor: 'private'!
faltaDe: it
	"true se o campo falta diz alguma coisa"
	^(#('' 'nada' '-') includes: (ImperiumNome minusculas: (ImperiumEstado apara: (it at: 'falta')))) not! !

!ImperiumFila methodsFor: 'private'!
perguntasAbertas: e
	^(e at: 'perguntas' ifAbsent: [#()]) reject: [:p | self tem: 'resposta' em: p]! !

!ImperiumFila methodsFor: 'private'!
donoDe: p
	^(self tem: 'item' em: p) ifTrue: [p at: 'item'] ifFalse: ['fila']! !

!ImperiumFila methodsFor: 'private'!
anota: umTexto em: e
	e at: 'historico' put: (e at: 'historico' ifAbsent: [#()]) , {ImperiumEstado agora , ' ' , umTexto}! !

!ImperiumFila methodsFor: 'private'!
confereSaidas: it
	"Atualiza existe e bytes de cada saída declarada; answer os caminhos que faltam no disco"
	| faltam |
	faltam := OrderedCollection new.
	(it at: 'saidas') do: [:s | | c i |
		c := s at: 'caminho'.
		i := [ImperiumItem em: c] on: ImperiumErro do: [:x | x return: nil].
		s at: 'existe' put: i notNil.
		s at: 'bytes' put: ((i isNil or: [i ehPasta]) ifTrue: [nil] ifFalse: [i tamanho]).
		i isNil ifTrue: [faltam add: c]].
	^faltam! !

!ImperiumFila methodsFor: 'private'!
trava: umBloco
	"Roda com a trava da pasta; o bloco recebe o estado relido"
	^ImperiumEstado comTrava: (ImperiumCaminho junta: pasta com: 'FILA_ESTADO.lock') do: [umBloco value: self estado]! !

!ImperiumFila methodsFor: 'private'!
grava: e
	e at: 'atualizado_em' put: ImperiumEstado agora.
	ImperiumEstado grava: e em: self arquivo.
	ImperiumEstado gravaTexto: (self markdown: e) em: (ImperiumCaminho junta: pasta com: 'FILA_ESTADO.md').
	estado := e! !

!ImperiumFila methodsFor: 'mostrar'!
markdown
	"O texto do FILA_ESTADO.md"
	^self markdown: self estado! !

!ImperiumFila methodsFor: 'private'!
markdown: e
	| l hs |
	l := OrderedCollection new.
	l add: '# Fila: ' , (e at: 'titulo'); add: '';
		add: 'Criada em ' , (e at: 'criada_em') , ' · atualizada em ' , (self t: (e at: 'atualizado_em' ifAbsent: [''])) , ' · pasta `' , (e at: 'pasta') , '`'; add: '';
		add: '**Retomar (conversa nova ou depois de resumo):** `python -I "' , self class script , '" status "' , (e at: 'pasta') , '"` e continuar do próximo passo, sem refazer o que está feito.';
		add: ''.
	(self tem: 'contexto' em: e) ifTrue: [l add: '## Contexto'; add: ''; add: (e at: 'contexto'); add: ''].
	(self tem: 'decisoes' em: e) ifTrue: [
		l add: '## Decisões do usuário (não perguntar de novo)'; add: ''; addAll: ((e at: 'decisoes') collect: [:d | '- ' , d]); add: ''].
	(self tem: 'regras' em: e) ifTrue: [
		l add: '## Regras desta fila'; add: ''; addAll: ((e at: 'regras') collect: [:d | '- ' , d]); add: ''].
	l add: '## Itens'; add: ''; add: 'Resumo: ' , (self class textoDe: (self class contagemDe: e)); add: '';
		add: '| Item | Status | Título | Saídas | Conferido | Falta |'; add: '|---|---|---|---|---|---|'.
	(e at: 'itens') do: [:it | | sai |
		sai := ImperiumEstado junta: ((it at: 'saidas') collect: [:s |
			((ImperiumEstado cheio: (s at: 'existe' ifAbsent: [true])) ifTrue: [''] ifFalse: ['FALTA NO DISCO: ']) , '`' , (s at: 'caminho') , '`']) com: '<br>'.
		l add: '| ' , (it at: 'id') , ' | ' , (it at: 'status') , ' | ' , (it at: 'titulo') , ' | ' , sai , ' | ' , (self t: (it at: 'conferido')) , ' | ' , (self t: (it at: 'falta')) , ' |'].
	(self tem: 'perguntas' em: e) ifTrue: [
		l add: ''; add: '## Perguntas ao usuário (padrão conservador adotado até a resposta)'; add: ''.
		(e at: 'perguntas') do: [:p |
			l add: (self t: (p at: 'n')) , '. [' , (self donoDe: p) , '] ' , (p at: 'texto') , ' → adotado: ' , (p at: 'adotado') , ' (' ,
				((self tem: 'resposta' em: p) ifTrue: ['RESPONDIDA: ' , (p at: 'resposta')] ifFalse: ['ABERTA']) , ')']].
	hs := e at: 'historico' ifAbsent: [#()].
	l add: ''; add: '## Histórico (últimos 30)'; add: ''; addAll: ((hs last: (30 min: hs size)) collect: [:h | '- ' , h]); add: ''.
	^ImperiumTexto junta: l! !

!ImperiumFila methodsFor: 'mostrar'!
resumo
	"Poucas linhas: contagem, em andamento, próximo, o que falhou e as perguntas abertas"
	| e l its |
	e := self estado.
	l := OrderedCollection with: (e at: 'titulo') , ': ' , (self class textoDe: (self class contagemDe: e)).
	(its := self com: 'em_andamento' em: e) isEmpty ifFalse: [
		l add: 'em andamento: ' , (ImperiumEstado junta: (its collect: [:i | (i at: 'id') , ' (' , (self t: (i at: 'inicio')) , ')']) com: ', ')].
	(its := self com: 'pendente' em: e) isEmpty ifFalse: [l add: 'próximo: ' , (its first at: 'id') , ' - ' , (its first at: 'titulo')].
	(self com: 'falhou' em: e) , (self com: 'bloqueado' em: e) do: [:i |
		l add: (i at: 'id') , ' ' , (i at: 'status') , ': ' , (ImperiumNome curto: (self motivoDe: i) em: 160)].
	(its := self perguntasAbertas: e) isEmpty ifFalse: [
		l add: 'perguntas abertas: ' , (ImperiumEstado junta: (its collect: [:p | (self t: (p at: 'n')) , ' [' , (self donoDe: p) , ']']) com: ', ')].
	^ImperiumTexto junta: l! !

!ImperiumFila methodsFor: 'private'!
motivoDe: i
	(i at: 'notas') isEmpty ifFalse: [^(i at: 'notas') last].
	^(self tem: 'falta' em: i) ifTrue: [i at: 'falta'] ifFalse: ['sem motivo anotado']! !

!ImperiumFila methodsFor: 'mostrar'!
status
	"Texto do fila.py status: item a item, perguntas e próximo passo"
	| e l ab andam pend |
	e := self estado.
	l := OrderedCollection new.
	l add: 'FILA: ' , (e at: 'titulo') , '  (' , (e at: 'pasta') , ')';
		add: 'criada ' , (e at: 'criada_em') , ' · atualizada ' , (self t: (e at: 'atualizado_em' ifAbsent: ['']));
		add: 'resumo: ' , (self class textoDe: (self class contagemDe: e)).
	(self tem: 'contexto' em: e) ifTrue: [l add: 'contexto: ' , (e at: 'contexto')].
	(self tem: 'decisoes' em: e) ifTrue: [l add: 'decisões do usuário: ' , (ImperiumEstado junta: (e at: 'decisoes') com: ' | ')].
	l add: ''.
	(e at: 'itens') do: [:it | self statusDe: it em: l].
	ab := self perguntasAbertas: e.
	ab isEmpty ifFalse: [
		l add: ''; add: 'perguntas abertas (' , ab size printString , '):'.
		ab do: [:p | l add: '  ' , (self t: (p at: 'n')) , '. [' , (self donoDe: p) , '] ' , (p at: 'texto') , ' → adotado: ' , (p at: 'adotado')]].
	l add: ''; add: 'PRÓXIMO PASSO:'.
	andam := self com: 'em_andamento' em: e.
	pend := self com: 'pendente' em: e.
	andam do: [:i |
		l add: '  - item ' , (i at: 'id') , ' estava em andamento (início ' , (self t: (i at: 'inicio')) , ', tentativa ' , (self t: (i at: 'tentativas')) ,
			'): confira no disco o que ele já gravou e continue dali; não refaça do zero.'].
	pend isEmpty ifFalse: [
		l add: '  - próximo pendente: ' , (pend first at: 'id') , ' - ' , (pend first at: 'titulo') , '  (fila.py proximo --assumir; fila.py prompt)'].
	(andam isEmpty and: [pend isEmpty]) ifTrue: [l add: '  - nada pendente: rode ''fila.py relatorio'' e entregue o relato de manhã.'].
	^ImperiumTexto junta: l! !

!ImperiumFila methodsFor: 'private'!
statusDe: it em: l
	| faltam temFalta s recuo |
	recuo := '           '.
	s := it at: 'status'.
	faltam := self confereSaidas: it.
	l add: '  ' , (ImperiumNome completa: (it at: 'id') ate: 8) , ' ' , (ImperiumNome completa: s ate: 13) , ' ' , (it at: 'titulo') ,
		(faltam isEmpty ifTrue: [''] ifFalse: ['  [saída ausente: ' , faltam size printString , ']']).
	temFalta := self faltaDe: it.
	((#('em_andamento' 'falhou' 'bloqueado') includes: s) or: [(self class fechadas includes: s) and: [temFalta or: [faltam notEmpty]]]) ifFalse: [^self].
	(it at: 'saidas') do: [:x |
		l add: recuo , 'saída: ' , (x at: 'caminho') , ' (' , ((x at: 'existe') ifTrue: ['existe'] ifFalse: ['NÃO EXISTE']) , ')'].
	temFalta ifTrue: [l add: recuo , 'falta: ' , (it at: 'falta')].
	(it at: 'notas') isEmpty ifFalse: [l add: recuo , 'última nota: ' , (it at: 'notas') last]! !

!ImperiumFila methodsFor: 'mostrar'!
prompt: umId
	"O texto a passar a quem vai fazer o item"
	| e it l dec feitos q p |
	e := self estado.
	it := self itemNoEstado: umId de: e.
	dec := (e at: 'decisoes' ifAbsent: [#()]) , (((e at: 'perguntas' ifAbsent: [#()]) select: [:x | self tem: 'resposta' em: x])
		collect: [:x | (x at: 'texto') , ' = ' , (x at: 'resposta')]).
	feitos := ((e at: 'itens') select: [:i | self class fechadas includes: (i at: 'status')]) collect: [:i | (i at: 'id') , ' (' , (i at: 'status') , ')'].
	q := '"' , self class script , '"'.
	p := '"' , (e at: 'pasta') , '"'.
	l := OrderedCollection new.
	l add: 'Você está rodando o item ' , (it at: 'id') , ' da fila "' , (e at: 'titulo') , '" (estado em ' , (e at: 'pasta') , '\FILA_ESTADO.json). Faça SÓ este item.'; add: '';
		add: 'ITEM ' , (it at: 'id') , ': ' , (it at: 'titulo') , ((self tem: 'descricao' em: it) ifTrue: [' - ' , (it at: 'descricao')] ifFalse: ['']).
	((it at: 'tentativas') > 1 or: [(self tem: 'saidas' em: it) or: [self tem: 'notas' em: it]]) ifTrue: [
		l add: 'Este item já foi tentado ' , (self t: (it at: 'tentativas')) , ' vez(es). Antes de começar, confira no disco o que já existe:';
			addAll: ((it at: 'saidas') collect: [:s | '  - ' , (s at: 'caminho')]);
			addAll: (((it at: 'notas') last: (3 min: (it at: 'notas') size)) collect: [:n | '  - nota: ' , n]);
			add: '  Continue do ponto em que parou; não refaça o que está gravado e conferido.'].
	(self tem: 'contexto' em: e) ifTrue: [l add: ''; add: 'CONTEXTO DA FILA: ' , (e at: 'contexto')].
	dec isEmpty ifFalse: [l add: ''; add: 'DECISÕES DO USUÁRIO (não pergunte de novo):'; addAll: (dec collect: [:d | '  - ' , d])].
	feitos isEmpty ifFalse: [l add: ''; add: 'Itens já fechados (modelo, se servir): ' , (ImperiumEstado junta: feitos com: ', ')].
	l add: ''; add: 'REGRAS:'; addAll: (self class regrasPadrao , (e at: 'regras' ifAbsent: [#()]) collect: [:r | '  - ' , r]).
	l add: ''; add: 'PONTO DE CONTROLE (obrigatório antes de responder):';
		add: '  python -I ' , q , ' marcar ' , p , ' ' , (it at: 'id') , ' --status feito --saida "<caminho completo>" --conferido "<o que conferiu e como>" --falta "<o que ficou faltando ou vazio>"';
		add: '  (use --status falhou e --nota "<motivo>" se não conseguiu; repita --saida para cada arquivo gravado)';
		add: '  Dúvida pequena: python -I ' , q , ' pergunta ' , p , ' ' , (it at: 'id') , ' --texto "<pergunta ao usuário>" --adotado "<padrão conservador escolhido>"';
		add: ''; add: 'RESPOSTA FINAL em até 6 linhas, neste formato:';
		add: '  STATUS: feito | falhou'; add: '  SAÍDAS: <caminhos completos>'; add: '  CONFERIDO: <o que foi conferido>';
		add: '  FALTA: <o que falta, ou ''nada''>'; add: '  PERGUNTAS: <as anotadas, ou ''nenhuma''>'.
	^ImperiumTexto junta: l! !

!ImperiumFila methodsFor: 'mudar'!
criaTitulo: t itens: linhas contexto: c regras: rs decisoes: ds
	| itens ids e n |
	ImperiumCaminho garantePasta: pasta.
	(ImperiumCaminho existe: self arquivo) ifTrue: [
		^ImperiumErro signal: 'já existe fila em ' , pasta , '. Use ''status'' para retomar ou ''adicionar'' para incluir itens.'].
	linhas isEmpty ifTrue: [^ImperiumErro signal: 'informe ao menos um --item ou --itens-de.'].
	n := 0.
	itens := linhas asArray collect: [:l | n := n + 1. self class itemNovo: l numero: n].
	ids := itens collect: [:i | i at: 'id'].
	1 to: ids size do: [:k | ((ids copyFrom: 1 to: k - 1) anySatisfy: [:x | x = (ids at: k)]) ifTrue: [
		^ImperiumErro signal: 'ids repetidos: ' , (ImperiumEstado listaPython: ids)]].
	e := OrderedDictionary new.
	e at: 'titulo' put: t; at: 'pasta' put: pasta; at: 'criada_em' put: ImperiumEstado agora; at: 'contexto' put: (c ifNil: ['']); at: 'regras' put: rs asArray;
		at: 'decisoes' put: ds asArray; at: 'itens' put: itens; at: 'perguntas' put: #(); at: 'historico' put: #().
	self anota: 'fila criada com ' , itens size printString , ' itens' em: e.
	ImperiumEstado comTrava: (ImperiumCaminho junta: pasta com: 'FILA_ESTADO.lock') do: [
		(ImperiumCaminho existe: self arquivo) ifTrue: [^ImperiumErro signal: 'já existe fila em ' , pasta , '. Use ''status'' para retomar ou ''adicionar'' para incluir itens.'].
		self grava: e].
	^ImperiumTexto junta: {'Fila criada: ' , pasta , '\FILA_ESTADO.json (' , itens size printString , ' itens: ' , (ImperiumEstado junta: ids com: ', ') , ')'.
		'Leitura humana: ' , pasta , '\FILA_ESTADO.md'}! !

!ImperiumFila methodsFor: 'mudar'!
proximo
	"O próximo item pendente, sem mudar nada: 'ID|título|descrição'"
	^self proximoAssumindo: false! !

!ImperiumFila methodsFor: 'mudar'!
assume
	"Marca o próximo pendente como em andamento; answer 'ID|título|descrição'"
	^self proximoAssumindo: true! !

!ImperiumFila methodsFor: 'private'!
proximoAssumindo: sim
	^self trava: [:e | | pend it l |
		pend := self com: 'pendente' em: e.
		pend isEmpty
			ifTrue: [ | andam |
				andam := (self com: 'em_andamento' em: e) collect: [:i | i at: 'id'].
				'NENHUM PENDENTE' , (andam isEmpty ifTrue: [' - rode ''relatorio'''] ifFalse: [' (em andamento: ' , (ImperiumEstado junta: andam com: ', ') , ')'])]
			ifFalse: [
				it := pend first.
				sim ifTrue: [
					it at: 'status' put: 'em_andamento'; at: 'inicio' put: ImperiumEstado agora; at: 'tentativas' put: (it at: 'tentativas') + 1.
					self anota: (it at: 'id') , ' assumido (tentativa ' , (it at: 'tentativas') printString , ')' em: e.
					self grava: e].
				l := (it at: 'id') , '|' , (it at: 'titulo') , '|' , (it at: 'descricao').
				(it at: 'tentativas') >= 3 ifTrue: [
					l := l , (String with: Character lf) , 'ATENÇÃO: ' , (it at: 'tentativas') printString , 'ª tentativa do item ' , (it at: 'id') , '; se falhar de novo, marque ''falhou'' e siga.'].
				l]]! !

!ImperiumFila methodsFor: 'mudar'!
marca: umId status: s
	^self marca: umId status: s saidas: #() conferido: nil falta: nil nota: nil! !

!ImperiumFila methodsFor: 'mudar'!
marca: umId status: s saidas: saidas conferido: c falta: f nota: n
	"nil = deixar como está. Answer o texto do fila.py marcar, com os avisos"
	| l |
	(self class situacoes includes: s) ifFalse: [
		^ImperiumErro signal: 'status ''' , s , ''' inválido. Use: ' , (ImperiumEstado junta: self class situacoes com: ', ')].
	l := OrderedCollection new.
	self trava: [:e | | it antes faltam |
		it := self itemNoEstado: umId de: e.
		(s = 'conferido' and: [(ImperiumEstado cheio: c) not and: [(self tem: 'conferido' em: it) not]]) ifTrue: [
			^ImperiumErro signal: '''conferido'' exige --conferido com o que foi conferido e como.'].
		antes := it at: 'status'.
		it at: 'status' put: s.
		(s = 'em_andamento' and: [(self tem: 'inicio' em: it) not]) ifTrue: [it at: 'inicio' put: ImperiumEstado agora].
		(self class fechadas , #('falhou' 'bloqueado') includes: s) ifTrue: [it at: 'fim' put: ImperiumEstado agora].
		self junta: saidas a: it.
		(ImperiumEstado cheio: c) ifTrue: [it at: 'conferido' put: c].
		f ifNotNil: [it at: 'falta' put: f].
		(ImperiumEstado cheio: n) ifTrue: [it at: 'notas' put: (it at: 'notas') , {ImperiumEstado agora , ' ' , n}].
		faltam := self confereSaidas: it.
		self anota: (it at: 'id') , ': ' , antes , ' -> ' , s ,
			((it at: 'saidas') isEmpty ifTrue: [''] ifFalse: [' (' , (it at: 'saidas') size printString , ' saída(s))']) em: e.
		self grava: e.
		l add: (it at: 'id') , ': ' , antes , ' -> ' , s.
		((#('feito' 'conferido') includes: s) and: [(it at: 'saidas') isEmpty]) ifTrue: [
			l add: 'AVISO: item fechado sem nenhuma saída declarada (--saida). Se gravou arquivo, declare o caminho.'].
		faltam do: [:x | l add: 'AVISO: saída declarada não existe no disco: ' , x].
		l add: 'fila: ' , (self class textoDe: (self class contagemDe: e))].
	^ImperiumTexto junta: l! !

!ImperiumFila methodsFor: 'private'!
junta: saidas a: it
	"Acrescenta as saídas novas; as que o item já tinha não se repetem"
	| conhecidas novas |
	conhecidas := (it at: 'saidas') collect: [:s | s at: 'caminho'].
	novas := saidas asArray collect: [:s | ImperiumEstado completo: s].
	novas := novas reject: [:s | conhecidas anySatisfy: [:k | k = s]].
	it at: 'saidas' put: (it at: 'saidas') , (novas collect: [:s | OrderedDictionary new at: 'caminho' put: s; yourself])! !

!ImperiumFila methodsFor: 'mudar'!
pergunta: umId texto: t adotado: a
	"Dúvida pequena: anota e segue com o padrão adotado. umId nil, '' ou '-' = da fila toda"
	| n |
	self trava: [:e | | iid p |
		iid := (umId isNil or: [umId = '-' or: [umId = '']]) ifTrue: [nil] ifFalse: [(self itemNoEstado: umId de: e) at: 'id'].
		n := (e at: 'perguntas' ifAbsent: [#()]) size + 1.
		p := OrderedDictionary new.
		p at: 'n' put: n; at: 'item' put: iid; at: 'texto' put: t; at: 'adotado' put: a; at: 'em' put: ImperiumEstado agora; at: 'resposta' put: nil.
		e at: 'perguntas' put: (e at: 'perguntas' ifAbsent: [#()]) , {p}.
		self anota: 'pergunta ' , n printString , ' anotada (' , (iid ifNil: ['fila']) , '); adotado: ' , a em: e.
		self grava: e].
	^'pergunta ' , n printString , ' anotada; segue com: ' , a! !

!ImperiumFila methodsFor: 'mudar'!
decide: n resposta: r
	"A resposta do usuário a uma pergunta anotada"
	| p l |
	self trava: [:e |
		p := (e at: 'perguntas' ifAbsent: [#()]) detect: [:x | (x at: 'n') = n] ifNone: [^ImperiumErro signal: 'pergunta ' , n printString , ' não existe.'].
		p at: 'resposta' put: r.
		self anota: 'pergunta ' , n printString , ' respondida pelo usuário: ' , r em: e.
		self grava: e].
	l := 'pergunta ' , n printString , ' respondida. Adotado era: ' , (p at: 'adotado') , '. Resposta: ' , r , '.'.
	(self tem: 'item' em: p) ifTrue: [
		l := l , (String with: Character lf) , 'Se a resposta difere do adotado, reabra o item ' , (p at: 'item') , ': fila.py marcar <pasta> ' , (p at: 'item') ,
			' --status pendente --nota "refazer: ' , r , '"'].
	^l! !

!ImperiumFila methodsFor: 'mudar'!
adiciona: linhas
	"linhas: 'ID|título|descrição'"
	| novos |
	novos := OrderedCollection new.
	self trava: [:e |
		linhas do: [:l | | it |
			it := self class itemNovo: l numero: (e at: 'itens') size + 1.
			((e at: 'itens') anySatisfy: [:i | (i at: 'id') = (it at: 'id')]) ifTrue: [^ImperiumErro signal: 'id repetido: ' , (it at: 'id')].
			e at: 'itens' put: (e at: 'itens') , {it}.
			novos add: (it at: 'id')].
		self anota: 'itens acrescentados: ' , (ImperiumEstado junta: novos com: ', ') em: e.
		self grava: e].
	^'acrescentados: ' , (ImperiumEstado junta: novos com: ', ')! !

!ImperiumFila methodsFor: 'relatorio'!
relatorio
	"Grava o RELATO_MANHA.md e answer o texto: Feito / Conferido / Você precisa resolver / O que conferir primeiro"
	| e t arq |
	e := self trava: [:x | (x at: 'itens') do: [:i | self confereSaidas: i]. self grava: x. x].
	t := self relatoDe: e.
	arq := ImperiumCaminho junta: pasta com: 'RELATO_MANHA.md'.
	ImperiumEstado gravaTexto: t em: arq.
	^t , (String with: Character lf) , '(gravado em ' , arq , ')'! !

!ImperiumFila methodsFor: 'private'!
relatoDe: e
	| its feitos conf l n ordem |
	its := e at: 'itens'.
	feitos := its select: [:i | #('feito' 'conferido') includes: (i at: 'status')].
	conf := self com: 'conferido' em: e.
	l := OrderedCollection new.
	l add: '# Relato da fila: ' , (e at: 'titulo'); add: ''; add: ImperiumEstado agora , ' · pasta `' , (e at: 'pasta') , '`'; add: '';
		add: '## Feito (' , feitos size printString , ' de ' , its size printString , ' itens; conferidos: ' , conf size printString , ')'; add: ''.
	feitos do: [:i | | sai |
		sai := ImperiumEstado junta: ((i at: 'saidas') collect: [:s | '`' , (s at: 'caminho') , '`' , ((s at: 'existe') ifTrue: [''] ifFalse: [' (NÃO EXISTE no disco)'])]) com: '; '.
		l add: '- **' , (i at: 'id') , '** ' , (i at: 'titulo') , ': ' , (sai isEmpty ifTrue: ['(sem arquivo declarado)'] ifFalse: [sai])].
	feitos isEmpty ifTrue: [l add: '- nenhum item fechado'].
	l add: ''; add: '## Conferido'; add: ''.
	n := l size.
	feitos do: [:i | (self tem: 'conferido' em: i) ifTrue: [l add: '- **' , (i at: 'id') , '**: ' , (i at: 'conferido')]].
	l size = n ifTrue: [l add: '- nada conferido ainda'].
	l add: ''; add: '## Você precisa resolver'; add: ''.
	n := l size.
	l addAll: (self aResolver: e).
	l size = n ifTrue: [l add: '- nada'].
	l add: ''; add: '## O que conferir primeiro'; add: ''.
	ordem := OrderedCollection new.
	(self ordemDeConferencia: e) do: [:o | (ordem anySatisfy: [:x | x = o]) ifFalse: [ordem add: o]].
	ordem withIndexDo: [:o :k | l add: k printString , '. ' , o].
	l add: ''.
	^ImperiumTexto junta: l! !

!ImperiumFila methodsFor: 'private'!
ruins: e
	^(e at: 'itens') select: [:i | #('falhou' 'bloqueado') includes: (i at: 'status')]! !

!ImperiumFila methodsFor: 'private'!
comFalta: e
	"itens fechados que declararam algo faltando"
	^(e at: 'itens') select: [:i | (#('feito' 'conferido') includes: (i at: 'status')) and: [self faltaDe: i]]! !

!ImperiumFila methodsFor: 'private'!
ausentes: e
	"{item. caminho} de cada saída declarada que não está no disco"
	| l |
	l := OrderedCollection new.
	(e at: 'itens') do: [:i | (i at: 'saidas') do: [:s | (s at: 'existe') ifFalse: [l add: {i. s at: 'caminho'}]]].
	^l! !

!ImperiumFila methodsFor: 'private'!
aResolver: e
	| l |
	l := OrderedCollection new.
	(self perguntasAbertas: e) do: [:p |
		l add: '- Pergunta ' , (self t: (p at: 'n')) , ' [' , (self donoDe: p) , ']: ' , (p at: 'texto') , ' (segui com: ' , (p at: 'adotado') , ')'].
	(self ruins: e) do: [:i | l add: '- **' , (i at: 'id') , '** ' , (i at: 'status') , ': ' , (self motivoDe: i)].
	(self comFalta: e) do: [:i | l add: '- **' , (i at: 'id') , '** ficou faltando: ' , (i at: 'falta')].
	((e at: 'itens') select: [:i | #('pendente' 'em_andamento') includes: (i at: 'status')]) do: [:i |
		l add: '- **' , (i at: 'id') , '** não foi feito (' , (i at: 'status') , '): ' , (i at: 'titulo')].
	(self ausentes: e) do: [:a | l add: '- **' , (a first at: 'id') , '** declarou uma saída que não existe no disco: `' , a second , '`'].
	^l! !

!ImperiumFila methodsFor: 'private'!
ordemDeConferencia: e
	"O que mais pode estar errado primeiro"
	| l conf |
	l := OrderedCollection new.
	(self ruins: e) do: [:i | l add: (i at: 'id') , ' (' , (i at: 'status') , '): ver o motivo e decidir se refaz'].
	(self perguntasAbertas: e) do: [:p |
		(self tem: 'item' em: p) ifTrue: [l add: (p at: 'item') , ': confirmar a decisão adotada por padrão na pergunta ' , (self t: (p at: 'n'))]].
	(self ausentes: e) do: [:a | l add: (a first at: 'id') , ': saída ausente no disco (' , (ImperiumCaminho nome: a second) , ')'].
	(self com: 'feito' em: e) do: [:i | | existentes |
		existentes := (i at: 'saidas') select: [:s | s at: 'existe'].
		((i at: 'saidas') notEmpty and: [existentes isEmpty]) ifFalse: [
			l add: (i at: 'id') , ': feito e NÃO conferido - abrir ' , (existentes isEmpty ifTrue: ['(sem arquivo declarado)'] ifFalse: [existentes first at: 'caminho'])]].
	(self comFalta: e) do: [:i | l add: (i at: 'id') , ': completar o que faltou'].
	conf := self com: 'conferido' em: e.
	conf isEmpty ifFalse: [
		l add: 'amostra dos conferidos: ' , (conf first at: 'id') , (conf size > 1 ifTrue: [' e ' , (conf last at: 'id')] ifFalse: [''])].
	^l! !

!ImperiumFila methodsFor: 'linha de comando'!
cmd: c posicionais: p opcoes: d
	c = 'status' ifTrue: [^self status].
	c = 'resumo' ifTrue: [^self resumo].
	c = 'proximo' ifTrue: [^self proximoAssumindo: (d includesKey: '--assumir')].
	c = 'prompt' ifTrue: [^self prompt: p second].
	c = 'relatorio' ifTrue: [^self relatorio].
	c = 'adicionar' ifTrue: [^self adiciona: (self linhasDasOpcoes: d)].
	c = 'marcar' ifTrue: [
		^self marca: p second status: (d at: '--status') saidas: (d at: '--saida' ifAbsent: [#()]) conferido: (d at: '--conferido' ifAbsent: [nil])
			falta: (d at: '--falta' ifAbsent: [nil]) nota: (d at: '--nota' ifAbsent: [nil])].
	c = 'pergunta' ifTrue: [^self pergunta: p second texto: (d at: '--texto') adotado: (d at: '--adotado')].
	c = 'decidir' ifTrue: [
		(p second notEmpty and: [p second allSatisfy: [:x | '0123456789' includes: x]]) ifFalse: [^ImperiumErro signal: 'decidir: o número da pergunta não é inteiro: ' , p second].
		^self decide: p second asNumber resposta: (d at: '--resposta')].
	c = 'criar' ifTrue: [
		^self criaTitulo: (d at: '--titulo') itens: (self linhasDasOpcoes: d) contexto: (d at: '--contexto' ifAbsent: [nil])
			regras: (d at: '--regra' ifAbsent: [#()]) decisoes: (d at: '--decisao' ifAbsent: [#()])].
	^ImperiumErro signal: 'comando desconhecido: ' , c! !

!ImperiumFila methodsFor: 'private'!
linhasDasOpcoes: d
	| l |
	l := (d at: '--item' ifAbsent: [#()]) asArray.
	(ImperiumEstado cheio: (d at: '--itens-de' ifAbsent: [nil])) ifTrue: [l := l , (self class linhasDe: (d at: '--itens-de'))].
	^l! !

!ImperiumFila methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'ImperiumFila '; nextPutAll: pasta.
	(ImperiumCaminho existe: self arquivo) ifFalse: [aStream nextPutAll: ' (sem fila)'. ^self].
	aStream nextPutAll: ' ('; nextPutAll: (self class textoDe: (self class contagemDe: self estado)); nextPut: $)! !

!ImperiumFilaItem methodsFor: 'initialization'!
setFila: f id: i
	fila := f. id := i. saidas := OrderedCollection new! !

!ImperiumFilaItem methodsFor: 'acesso'!
id
	^id! !

!ImperiumFilaItem methodsFor: 'acesso'!
dado
	"O registro do item, lido do disco agora"
	^fila itemNoEstado: id de: fila estado! !

!ImperiumFilaItem methodsFor: 'acesso'!
titulo
	^self dado at: 'titulo'! !

!ImperiumFilaItem methodsFor: 'acesso'!
descricao
	^self dado at: 'descricao'! !

!ImperiumFilaItem methodsFor: 'acesso'!
status
	^self dado at: 'status'! !

!ImperiumFilaItem methodsFor: 'acesso'!
saidas
	"caminhos declarados"
	^(self dado at: 'saidas') collect: [:s | s at: 'caminho']! !

!ImperiumFilaItem methodsFor: 'acesso'!
notas
	^self dado at: 'notas'! !

!ImperiumFilaItem methodsFor: 'acesso'!
prompt
	^fila prompt: id! !

!ImperiumFilaItem methodsFor: 'marcar'!
saida: umCaminho
	saidas add: umCaminho! !

!ImperiumFilaItem methodsFor: 'marcar'!
conferido: umTexto
	conferido := umTexto! !

!ImperiumFilaItem methodsFor: 'marcar'!
falta: umTexto
	falta := umTexto! !

!ImperiumFilaItem methodsFor: 'marcar'!
nota: umTexto
	nota := umTexto! !

!ImperiumFilaItem methodsFor: 'marcar'!
marca: umaSituacao
	"Grava tudo o que foi dito e a situação nova"
	^fila marca: id status: umaSituacao saidas: saidas conferido: conferido falta: falta nota: nota! !

!ImperiumFilaItem methodsFor: 'marcar'!
feito
	^self marca: 'feito'! !

!ImperiumFilaItem methodsFor: 'marcar'!
falhou: motivo
	nota := motivo.
	^self marca: 'falhou'! !

!ImperiumFilaItem methodsFor: 'printing'!
printOn: aStream
	| d |
	d := self dado.
	aStream nextPutAll: 'ImperiumFilaItem '; nextPutAll: id; space; nextPutAll: (d at: 'status'); nextPutAll: ' - '; nextPutAll: (d at: 'titulo')! !
