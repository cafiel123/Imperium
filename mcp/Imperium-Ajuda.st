'Imperium-Ajuda.st: ajuda do Imperium tirada da própria imagem, por reflexão.
 Serve à ferramenta imperium_ajuda do servidor MCP imperium (que carrega este arquivo sozinho se a classe faltar).
 Uso: ImperiumAjuda texto: ''''  |  ImperiumAjuda texto: ''ImperiumServidor''  |  ImperiumAjuda texto: ''ImperiumServidor class>>porta''  |  ImperiumAjuda texto: ''token''.
 Cartão por família (ImperiumAjuda texto: ''planilha''; fontes em mcp\cartoes, guardados na imagem) e busca por palavras, com índice na imagem.
 Referência das funções (ImperiumAjuda texto: ''api cad''; ''api cad cota 2''; ''api ImperiumDesenho''; ''api revit csharp'').'!

Object subclass: #ImperiumAjuda
	instanceVariableNames: ''
	classVariableNames: 'ApiCsharp Cartoes Familias Indice Vocabulario'
	poolDictionaries: ''
	category: 'Imperium-Mcp'!

!ImperiumAjuda commentStamp: 'imperium 12/25/2026' prior: 0!
Ajuda curta dos objetos do Imperium, sempre tirada da imagem (categorias Imperium-* e Imperium-*): lista de classes, mensagens de uma classe, fonte de um método e busca por palavra. O comentário e os seletores de cada classe são a documentação. O texto escrito à mão é só o dos cartões: uma página de receitas por família, em mcp\cartoes\<família>.txt, com a lista das famílias em _familias.txt (mais as pastas extras da variável IMPERIUM_CARTOES_EXTRA, para cartões que não são do repositório); carregaCartoes: guarda tudo na imagem e a consulta não lê o Drive. A busca separa as palavras da pergunta, ignora acento e caixa, olha nomes e comentários de classe e de método e usa sinônimos (sinonimos). O índice fica na imagem e só relê a classe que mudou. A referência ('api <família>', 'api <Classe>') traz as mensagens públicas com os nomes dos argumentos e a primeira linha do comentário, em páginas; a das bibliotecas em C# ('api revit csharp') sai dos arquivos mcp\cartoes\api\api_<família>_<biblioteca>.txt, escritos pelo mcp\gera_api_csharp.st e guardados na imagem junto com os cartões.!

!ImperiumAjuda class methodsFor: 'consulta'!
texto: assunto
	"Ponto de entrada. Vazio = resumo; 'planilha' = cartão da família; 'classes planilha' = classes dela; 'Classe' = mensagens;
	 'Classe>>seletor' ou 'Classe class>>seletor' = fonte; 'api planilha' ou 'api Classe' = funções com argumentos; outras palavras = busca."
	| a |
	a := assunto asString withBlanksTrimmed.
	a isEmpty ifTrue: [^self resumo].
	(a includesSubString: '>>') ifTrue: [^self metodo: a].
	((self normal: a), ' ' beginsWith: 'api ') ifTrue: [^self api: a].
	(self cartao: a) ifNotNil: [:x | ^x, (String with: Character lf), (self linhaDaApi: (self familiaChamada: a) first)].
	(self classeChamada: a) ifNotNil: [:c | ^self classe: c].
	(self familia: a) ifNotNil: [:x | ^x].
	^self busca: a! !

!ImperiumAjuda class methodsFor: 'consulta'!
resumo
	"As famílias, uma por linha, com a frase de _familias.txt; categoria que não está na lista entra no fim, com a quantidade. Cabe no corte de 3000 caracteres."
	| cs linhas porCategoria sobra |
	cs := self classes reject: [:c | c category asString endsWith: '-Teste'].
	linhas := OrderedCollection new.
	linhas add: cs size printString, ' objetos do Imperium. imperium_ajuda(''pdf'') = cartão da família (receitas prontas); ''classes pdf'' = classes dela; ''api pdf'' = funções dela, com argumentos; ''Classe'' = mensagens; ''Classe>>seletor'' = fonte; ''estado''; outras palavras = busca.'.
	porCategoria := Dictionary new.
	cs do: [:c | (porCategoria at: (self semPrefixo: c category) ifAbsentPut: [OrderedCollection new]) add: c name].
	self familias do: [:f |
		(f at: 2) do: [:cat | porCategoria removeKey: cat ifAbsent: [nil]].
		linhas add: (f at: 1), ': ', (f at: 5)].
	sobra := porCategoria keys asArray sort collect: [:cat | cat, ' ', (porCategoria at: cat) size printString].
	sobra isEmpty ifFalse: [
		linhas add: 'Outras: ', (sobra inject: '' into: [:t :f | t isEmpty ifTrue: [f] ifFalse: [t, ', ', f]]), '.'].
	^self juntar: linhas! !

!ImperiumAjuda class methodsFor: 'consulta'!
familia: nome
	"Classes de uma família ('classes pdf', 'Pdf' ou 'Imperium-Pdf', sem caixa nem acento), cada uma com a frase dela; nil se não há a família"
	| alvo cs linhas cats |
	alvo := self normal: nome.
	(alvo beginsWith: 'classes ') ifTrue: [alvo := (alvo copyFrom: 9 to: alvo size) withBlanksTrimmed].
	cats := (self familiaChamada: alvo) ifNil: [{self semPrefixo: alvo}] ifNotNil: [:f | f at: 2].
	cs := self classes select: [:c | cats includes: (self semPrefixo: c category)].
	cs isEmpty ifTrue: [^nil].
	linhas := OrderedCollection with: cs first category asString, ': ', cs size printString, ' classes'.
	cs size > 25
		ifTrue: [linhas add: (cs inject: '' into: [:t :c | t isEmpty ifTrue: [c name asString] ifFalse: [t, ', ', c name]])]	"família grande: só os nomes, para caber no corte"
		ifFalse: [cs do: [:c | linhas add: c name, ' - ', (self linha: (self frase: c) max: 90)]].
	^self juntar: linhas! !

!ImperiumAjuda class methodsFor: 'consulta'!
cartao: nome
	"Cartão da família, pelo nome da pasta ou pela categoria das classes; nil se não há cartão (a consulta segue para a lista de classes)"
	| f |
	f := self familiaChamada: nome.
	f isNil ifTrue: [^nil].
	^(self cartoes at: (f at: 1) ifAbsent: [nil]) ifNotNil: [:t | self visivel: t]! !

!ImperiumAjuda class methodsFor: 'consulta'!
classe: c
	| linhas |
	linhas := OrderedCollection new.
	linhas add: c name, ' (', c category asString, ', subclasse de ', (c superclass ifNil: ['nil'] ifNotNil: [:s | s name]), ')',
		((self familiaDaClasse: c) ifNil: [''] ifNotNil: [:f |
			(self cartoes includesKey: (f at: 1)) ifTrue: ['; receitas: imperium_ajuda(''', (f at: 1), ''')'] ifFalse: ['']]), '; argumentos: imperium_ajuda(''api ', c name, ''')'.
	linhas add: (self resumido: ((self comentario: c) ifEmpty: ['(sem comentário)']) max: 500).
	(self mensagensDe: c class) ifNotEmpty: [:l | linhas add: 'lado da classe:'. linhas addAll: l].
	(self mensagensDe: c) ifNotEmpty: [:l | linhas add: 'instância:'. linhas addAll: l].
	^self juntar: linhas! !

!ImperiumAjuda class methodsFor: 'consulta'!
metodo: texto
	"'Classe>>seletor' ou 'Classe class>>seletor': fonte do método."
	| partes nomeClasse sel c |
	partes := texto findBetweenSubStrs: #('>>').
	partes size = 2 ifFalse: [^'use Classe>>seletor'].
	nomeClasse := partes first withBlanksTrimmed.
	sel := partes last withBlanksTrimmed asSymbol.
	(nomeClasse endsWith: ' class')
		ifTrue: [c := (self classeChamada: (nomeClasse copyFrom: 1 to: nomeClasse size - 6)) ifNotNil: [:k | k class]]
		ifFalse: [c := self classeChamada: nomeClasse].
	c isNil ifTrue: [^'classe não encontrada: ', nomeClasse].
	(c includesSelector: sel) ifFalse: [
		(c canUnderstand: sel)
			ifTrue: [^'herdado: ', ((c lookupSelector: sel) methodClass name), '>>', sel]
			ifFalse: [^c name, ' não entende #', sel]].
	^(c sourceCodeAt: sel) asString! !

!ImperiumAjuda class methodsFor: 'referência'!
api: pergunta
	"Referência das funções. 'api cad' = as da família, as citadas no cartão primeiro; 'api cad cota' = só as que casam com as palavras;
	 'api ImperiumDesenho' = as de uma classe; 'api revit csharp' = as das bibliotecas em C#. Número no fim = página."
	| ps pagina f c cs |
	ps := ((self normal: pergunta) findBetweenSubStrs: ' ') asOrderedCollection.
	ps removeFirst.
	pagina := 1.
	(ps size > 1 and: [ps last allSatisfy: [:ch | ch isDigit]]) ifTrue: [pagina := ps removeLast asNumber].
	ps isEmpty ifTrue: [^'imperium_ajuda(''api cad'') = funções da família, com argumentos; ''api cad cota'' = só as que casam com a palavra; ''api ImperiumDesenho'' = de uma classe; ''api revit csharp'' = biblioteca em C#; número no fim = página. Famílias: imperium_ajuda().'].
	cs := ps includes: 'csharp'.
	cs ifTrue: [ps remove: 'csharp'. ps isEmpty ifTrue: [ps add: 'revit']].
	f := self familiaChamada: ps first.
	f ifNil: [
		c := (self classeChamada: ps first) ifNil: [self classeChamada: 'imperium', ps first].	"'api c3d' = ImperiumC3d"
		(c notNil and: [(self classes includes: c) and: [cs not]]) ifTrue: [^self apiDaClasse: c pagina: pagina].
		f := self familias detect: [:x | ((x at: 4) findBetweenSubStrs: ' ') includes: ps first] ifNone: [nil]].	"apelido: 'api autocad' = cad"
	f ifNil: [^'não há família nem classe "', ps first, '"; imperium_ajuda() lista as famílias.'].
	ps removeFirst.
	cs ifTrue: [^self apiCsharp: f palavras: ps asArray pagina: pagina].
	ps isEmpty ifFalse: [^self apiDaFamilia: f palavras: ps asArray pagina: pagina].
	^self apiDaFamilia: f pagina: pagina! !

!ImperiumAjuda class methodsFor: 'referência'!
linhaDaApi: nome
	"A linha fixa no fim de cada cartão servido"
	^'Mais funções: imperium_ajuda(''api ', nome, ''')', ((self apiCsharp includesKey: nome) ifTrue: ['; em C#: imperium_ajuda(''api ', nome, ' csharp'')'] ifFalse: [''])! !

!ImperiumAjuda class methodsFor: 'referência'!
apiDaFamilia: f pagina: n
	"Primeiro as mensagens citadas nas receitas do cartão, depois o resto, classe por classe (as do cartão antes)"
	| cs citadas itens texto total |
	cs := self classes select: [:c | (f at: 2) includes: (self semPrefixo: c category)].
	texto := self cartoes at: (f at: 1) ifAbsent: [''].
	citadas := self citadasEm: texto.
	cs := self classesDe: cs naOrdemDe: texto.
	itens := OrderedCollection new. total := 0.
	#(true false) do: [:doCartao |
		cs do: [:c | | daqui usada |
			usada := citadas anySatisfy: [:r | r includes: c name asString].
			(doCartao and: [usada not]) ifFalse: [
				{c class. c} do: [:k | | sels |
					sels := (self seletoresPublicos: k) select: [:s | (usada and: [self seletor: s citadoEm: citadas]) = doCartao].
					total := total + sels size.
					daqui := self apiDe: k seletores: sels max: 140.
					daqui do: [:l | itens add: {(doCartao ifTrue: ['no cartão, '] ifFalse: ['']), k name. l}]]]]].
	^self pagina: n de: itens titulo: 'api ', (f at: 1), ': ', cs size printString, ' classes, ', total printString, ' mensagens públicas'
		comando: 'api ', (f at: 1)
		dica: 'filtrar: ''api ', (f at: 1), ' <palavra>''; uma classe: ''api ', (cs isEmpty ifTrue: ['Classe'] ifFalse: [cs first name]), ''''! !

!ImperiumAjuda class methodsFor: 'referência'!
apiDaFamilia: f palavras: palavras pagina: n
	"As mensagens públicas da família que casam com mais palavras (nome, comentário ou nome da classe), as melhores classes primeiro"
	| achadas maior ficam grupos ordem itens uteis |
	self atualizaIndice.
	uteis := self palavrasDaPergunta: (palavras inject: '' into: [:a :b | a, ' ', b]).
	achadas := (self procura: (uteis collect: [:p | self casam: p])) at: 2.
	achadas := achadas select: [:x |
		((f at: 2) includes: (self semPrefixo: (x at: 3) category)) and: [self publico: (x at: 5) em: (x at: 4)]].
	achadas isEmpty ifTrue: [^'nada com essas palavras em ', (f at: 1), '; imperium_ajuda(''api ', (f at: 1), ''') lista tudo.'].
	maior := achadas first first.
	ficam := achadas select: [:x | x first = maior].
	(ficam size < 8 and: [maior > 1]) ifTrue: [ficam := ficam, (achadas select: [:x | x first = (maior - 1)])].
	grupos := Dictionary new. ordem := OrderedCollection new.
	ficam do: [:x | (grupos at: (x at: 4) ifAbsentPut: [ordem add: (x at: 4). OrderedCollection new]) add: (x at: 5)].
	itens := OrderedCollection new.
	ordem do: [:k | (self apiDe: k seletores: (grupos at: k) max: 240) do: [:l | itens add: {k name. l}]].
	^self pagina: n de: itens titulo: 'api ', (f at: 1), ': ', ficam size printString, ' mensagens com', (palavras inject: '' into: [:a :b | a, ' ', b])
		comando: 'api ', (f at: 1), (palavras inject: '' into: [:a :b | a, ' ', b]) dica: ''! !

!ImperiumAjuda class methodsFor: 'referência'!
apiDaClasse: c pagina: n
	| itens total citadas f mae |
	f := self familiaDaClasse: c.
	citadas := self citadasEm: (f ifNil: [''] ifNotNil: [self cartoes at: (f at: 1) ifAbsent: ['']]).
	itens := OrderedCollection new. total := 0.
	{c class. c} do: [:k | | sels |
		sels := self seletoresPublicos: k.
		sels := (sels select: [:s | self seletor: s citadoEm: citadas]), (sels reject: [:s | self seletor: s citadoEm: citadas]).
		total := total + sels size.
		(self apiDe: k seletores: sels max: 240) do: [:l | itens add: {k name. l}]].
	mae := c superclass.
	^self pagina: n de: itens titulo: 'api ', c name, ' (', (self frase: c), '): ', total printString, ' mensagens públicas'
		comando: 'api ', c name
		dica: ((mae notNil and: [mae name asString beginsWith: 'Imperium']) ifTrue: ['herda de ', mae name, ' (''api ', mae name, ''')'] ifFalse: [''])! !

!ImperiumAjuda class methodsFor: 'referência'!
apiDe: k seletores: seletores max: n
	"Linhas: 'nivel: nome cota: metros — comentário', uma por mensagem, comentário cortado em n caracteres; as sem comentário vêm depois, várias por linha"
	| com sem linha |
	com := OrderedCollection new. sem := OrderedCollection new. linha := ''.
	seletores do: [:s | | par |
		par := self assinatura: s em: k.
		par second isEmpty
			ifFalse: [com add: par first, ' — ', (self linha: par second max: n)]
			ifTrue: [
				(linha notEmpty and: [linha size + par first size > 300]) ifTrue: [sem add: linha. linha := ''].
				linha := linha isEmpty ifTrue: [par first] ifFalse: [linha, ' · ', par first]]].
	linha isEmpty ifFalse: [sem add: linha].
	^com, sem! !

!ImperiumAjuda class methodsFor: 'referência'!
assinatura: seletor em: k
	"{cabeçalho com os nomes dos argumentos. primeira linha do comentário que abre o método, ou ''}"
	| fonte n resto i fim |
	fonte := (k sourceCodeAt: seletor) asString.
	n := k parserClass methodHeaderLengthFrom: fonte.
	resto := (fonte copyFrom: n + 1 to: fonte size) withBlanksTrimmed.
	(resto notEmpty and: [resto first = $|]) ifTrue: [	"temporárias antes do comentário"
		i := resto indexOf: $| startingAt: 2 ifAbsent: [0].
		i > 0 ifTrue: [resto := (resto copyFrom: i + 1 to: resto size) withBlanksTrimmed]].
	(resto notEmpty and: [resto first = $"]) ifFalse: [^{self linha: (fonte copyFrom: 1 to: n) max: 300. ''}].
	fim := 2.
	[fim <= resto size and: [(resto at: fim) ~= $" or: [fim < resto size and: [(resto at: fim + 1) = $"]]]] whileTrue: [
		fim := fim + ((resto at: fim) = $" ifTrue: [2] ifFalse: [1])].
	resto := ((resto copyFrom: 2 to: fim - 1) copyReplaceAll: '""' with: '"') withBlanksTrimmed.
	^{self linha: (fonte copyFrom: 1 to: n) max: 300. resto isEmpty ifTrue: [''] ifFalse: [self linha: resto lines first max: 1000]}! !

!ImperiumAjuda class methodsFor: 'referência'!
seletoresPublicos: k
	"Na ordem das categorias, sem as privadas"
	| r |
	r := OrderedCollection new.
	k organization categories do: [:cat |
		(self publica: cat) ifTrue: [r addAll: (k organization listAtCategoryNamed: cat) asArray sort]].
	^r asArray! !

!ImperiumAjuda class methodsFor: 'referência'!
publico: seletor em: k
	^self publica: ((k organization categoryOfElement: seletor) ifNil: [''])! !

!ImperiumAjuda class methodsFor: 'referência'!
citadasEm: cartao
	"Palavras de cada receita do cartão (linhas seguidas que começam por >): 'ImperiumDesenho', 'camada:', 'confere'"
	| r nova |
	r := OrderedCollection new. nova := true.
	cartao lines do: [:l |
		(l beginsWith: '> ')
			ifTrue: [
				nova ifTrue: [r add: Set new. nova := false].
				r last addAll: (l findBetweenSubStrs: ' ()[]{};,.#''|^')]
			ifFalse: [nova := true]].
	^r! !

!ImperiumAjuda class methodsFor: 'referência'!
seletor: s citadoEm: receitas
	"Todas as partes do seletor aparecem na mesma receita"
	^s first isAlphaNumeric and: [receitas anySatisfy: [:palavras | s keywords allSatisfy: [:p | palavras includes: p asString]]]! !

!ImperiumAjuda class methodsFor: 'referência'!
classesDe: cs naOrdemDe: texto
	"As citadas no cartão primeiro, na ordem em que aparecem; as outras em ordem de nome"
	| nomes ordem |
	nomes := (texto findBetweenSubStrs: ' ()[]{};,.:#''|^', (String with: Character lf)) asOrderedCollection.
	ordem := [:c | | i | i := nomes indexOf: c name asString. i = 0 ifTrue: [nomes size + 1] ifFalse: [i]].
	^cs asArray sort: [:a :b | | x y | x := ordem value: a. y := ordem value: b. x = y ifTrue: [a name <= b name] ifFalse: [x < y]]! !

!ImperiumAjuda class methodsFor: 'referência'!
pagina: n de: itens titulo: titulo comando: comando dica: dica
	"itens: {cabeçalho. linha}; o cabeçalho sai quando muda e no começo da página. O MCP corta a resposta em 3000 caracteres: a página fica abaixo de 2950."
	| paginas atual tam cabeca limite t |
	limite := 2900 - titulo size - dica size - comando size - 60.
	paginas := OrderedCollection new. atual := OrderedCollection new. tam := 0. cabeca := nil.
	itens do: [:i | | custo |
		custo := i second size + 1 + (i first = cabeca ifTrue: [0] ifFalse: [i first size + 4]).
		(atual notEmpty and: [tam + custo > limite]) ifTrue: [
			paginas add: atual. atual := OrderedCollection new. tam := 0. cabeca := nil.
			custo := i second size + i first size + 5].
		i first = cabeca ifFalse: [atual add: '== ', i first. cabeca := i first].
		atual add: i second.
		tam := tam + custo].
	(atual notEmpty or: [paginas isEmpty]) ifTrue: [paginas add: atual].
	(n between: 1 and: paginas size) ifFalse: [^titulo, '; só há ', paginas size printString, ' página(s).'].
	t := titulo.
	paginas size > 1 ifTrue: [t := t, '; página ', n printString, ' de ', paginas size printString].
	n < paginas size ifTrue: [t := t, '; seguinte: ''', comando, ' ', (n + 1) printString, ''''].
	dica isEmpty ifFalse: [t := t, '; ', dica].
	^self juntar: {t}, (paginas at: n)! !

!ImperiumAjuda class methodsFor: 'referência em C#'!
apiCsharp
	"família -> linhas dos arquivos dela ('# biblioteca x', '== seção', 'assinatura — comentário')"
	ApiCsharp ifNil: [self carregaCartoes].
	^ApiCsharp ifNil: [Dictionary new]! !

!ImperiumAjuda class methodsFor: 'referência em C#'!
carregaApiCsharp: pasta
	"Lê os api_<família>_<biblioteca>.txt; sem a pasta, fica sem referência em C#. A biblioteca da própria família vem antes das da ponte (nº na 1ª linha)."
	| d nomes |
	d := Dictionary new.
	pasta asDirectoryEntry exists ifTrue: [
		nomes := pasta asDirectoryEntry fileNames select: [:n | (n beginsWith: 'api_') and: [n endsWith: '.txt']].
		self familias do: [:f | | textos |
			textos := (nomes select: [:n | n beginsWith: 'api_', (f at: 1), '_']) asArray collect: [:n | self linhasDe: (pasta, '\', n) asFileEntry].
			textos isEmpty ifFalse: [
				d at: (f at: 1) put: ((textos sort: [:a :b | a first <= b first]) inject: #() into: [:a :b | a, b])]]].
	ApiCsharp := d.
	^d size! !

!ImperiumAjuda class methodsFor: 'referência em C#'!
apiCsharp: f palavras: palavras pagina: n
	"Funções das bibliotecas em C# da família; com palavras, só as que casam com mais delas"
	| itens biblioteca secao total linhas pontos maior sufixo uteis |
	linhas := self apiCsharp at: (f at: 1) ifAbsent: [^'a família ', (f at: 1), ' não tem biblioteca em C#; use imperium_ajuda(''api ', (f at: 1), ''').'].
	itens := OrderedCollection new. secao := ''.
	linhas do: [:l |
		(l beginsWith: '# ')
			ifTrue: [biblioteca := (l findBetweenSubStrs: ' ') at: 4. secao := '']
			ifFalse: [(l beginsWith: '== ')
				ifTrue: [secao := ': ', (l copyFrom: 4 to: l size)]
				ifFalse: [l isEmpty ifFalse: [itens add: {biblioteca, secao. self linha: l max: 420}]]]].
	palavras isEmpty ifFalse: [
		uteis := self palavrasDaPergunta: (palavras inject: '' into: [:a :b | a, ' ', b]).
		pontos := itens collect: [:i | | tem |
			tem := self palavras: i first, ' ', i second.
			(uteis select: [:p | | alvos |
				alvos := {p}, (self sinonimos at: p ifAbsent: [#()]).
				tem anySatisfy: [:x | alvos anySatisfy: [:a | self palavra: x casa: a]]]) size].
		maior := pontos inject: 0 into: [:a :b | a max: b].
		maior = 0 ifTrue: [^'nada com essas palavras no C# de ', (f at: 1), '; imperium_ajuda(''api ', (f at: 1), ' csharp'') lista tudo.'].
		itens := (1 to: itens size) asArray select: [:i | (pontos at: i) = maior] thenCollect: [:i | itens at: i]].
	total := itens size.
	sufixo := palavras inject: '' into: [:a :b | a, ' ', b].
	^self pagina: n de: itens titulo: 'api ', (f at: 1), ' csharp', sufixo, ': ', total printString, ' funções'
		comando: 'api ', (f at: 1), ' csharp', sufixo
		dica: (palavras isEmpty ifTrue: ['filtrar: ''api ', (f at: 1), ' csharp <palavra>'''] ifFalse: [''])! !

!ImperiumAjuda class methodsFor: 'busca'!
busca: pergunta
	"Famílias, classes e mensagens que respondem à pergunta: fica o que casa com mais palavras dela, classe antes de mensagem, em até 1200 caracteres."
	| palavras termos achadas linhas nClasses nMensagens maior familias tam resto poe |
	palavras := self palavrasDaPergunta: pergunta.
	self atualizaIndice.
	termos := palavras collect: [:p | self casam: p].
	achadas := self procura: termos.	"{classes. mensagens}: {casadas. pontos. classe [. lado. seletor]}"
	familias := self familiasPara: palavras.
	maior := 0.
	achadas do: [:lista | lista do: [:x | maior := maior max: x first]].
	familias do: [:x | maior := maior max: x first].
	maior = 0 ifTrue: [^self buscaPorTrecho: pergunta].
	familias := familias select: [:x | x first = maior].
	nClasses := (achadas at: 1) select: [:x | x first = maior].
	nMensagens := (achadas at: 2) select: [:x | x first = maior].
	nClasses size + nMensagens size < 3 ifTrue: [	"pouco com todas as palavras: completa com o que casa com menos"
		nClasses := nClasses, ((achadas at: 1) select: [:x | x first = (maior - 1)]).
		nMensagens := nMensagens, ((achadas at: 2) select: [:x | x first = (maior - 1)])].
	(familias isEmpty and: [nClasses notEmpty]) ifTrue: [
		(self familiaDaClasse: (nClasses first at: 3)) ifNotNil: [:f | familias := {{maior. 0. f}}]].
	linhas := OrderedCollection new.
	tam := 0.
	poe := [:texto | tam + texto size + 1 <= 1160 and: [linhas add: texto. tam := tam + texto size + 1. true]].
	(familias copyFrom: 1 to: (familias size min: 3)) do: [:x | | f |
		f := x at: 3.
		poe value: 'imperium_ajuda(''', (f at: 1), ''') = ', (f at: 5)].
	resto := nClasses size.
	(nClasses copyFrom: 1 to: (nClasses size min: 6)) withIndexDo: [:x :i | | c t e |
		c := x at: 3.
		t := c name, ' - ', (self frase: c).
		i <= 2 ifTrue: [
			e := self exemplo: c.
			(e isEmpty or: [e size > 240]) ifFalse: [
				t := e = (self frasesDe: (self comentario: c)) first	"o exemplo já é a primeira frase: vai inteira, uma vez só"
					ifTrue: [c name, ' - ', e]
					ifFalse: [t, ' | ', e]]].
		(poe value: t) ifTrue: [resto := resto - 1]].
	resto := resto + (self poeMensagens: nMensagens por: poe).
	resto > 0 ifTrue: [linhas add: '… +', resto printString, ' (mais palavras afinam a busca)'].
	^self juntar: linhas! !

!ImperiumAjuda class methodsFor: 'busca'!
poeMensagens: achadas por: poe
	"Mensagens agrupadas por classe, numa linha cada ('ImperiumPlanilha>>abas fichas'), enquanto couberem; devolve quantas ficaram de fora"
	| grupos ordem fora |
	grupos := Dictionary new. ordem := OrderedCollection new.
	achadas do: [:x | | k |
		k := (x at: 4) name asString.
		(grupos at: k ifAbsentPut: [ordem add: k. OrderedCollection new]) add: (x at: 5) asString].
	fora := 0.
	ordem withIndexDo: [:k :i | | sels usa t |
		sels := grupos at: k.
		usa := sels copyFrom: 1 to: (sels size min: 6).
		t := k, '>>', (usa inject: '' into: [:a :b | a isEmpty ifTrue: [b] ifFalse: [a, ' ', b]]).
		(i <= 15 and: [poe value: t])
			ifTrue: [fora := fora + sels size - usa size]
			ifFalse: [fora := fora + sels size]].
	^fora! !

!ImperiumAjuda class methodsFor: 'busca'!
buscaPorTrecho: pergunta
	"Nenhuma palavra casou: pedaço de nome, como na busca antiga"
	| p achados |
	p := self normal: pergunta.
	achados := OrderedCollection new.
	p size > 2 ifTrue: [
		self classes do: [:c |
			((self normal: c name) includesSubString: p) ifTrue: [achados add: c name, ' - ', (self frase: c)].
			{c class. c} do: [:k |
				k selectors asArray sort do: [:s |
					(s asString asLowercase includesSubString: p) ifTrue: [achados add: k name, '>>', s]]]]].
	achados isEmpty ifTrue: [^'nada com "', pergunta, '" nos objetos do Imperium; imperium_ajuda() lista as famílias.'].
	achados size > 15 ifTrue: [^self juntar: (achados copyFrom: 1 to: 15), {'… +', (achados size - 15) printString, ' (refine a palavra)'}].
	^self juntar: achados! !

!ImperiumAjuda class methodsFor: 'busca'!
procura: termos
	"termos: um Dictionary (palavra do índice -> força 1 a 10) por palavra da pergunta. Devolve {classes. mensagens}, cada lista em ordem de pontos.
	 Mensagem soma as palavras que casam com o nome da classe dela ('planilha abas' acha ImperiumPlanilha>>abas)."
	| classes mensagens |
	classes := OrderedCollection new. mensagens := OrderedCollection new.
	self indice keysAndValuesDo: [:c :ficha | | dic daClasse doNome porMetodo |
		dic := ficha at: 2.
		daClasse := Array new: termos size withAll: 0.
		doNome := Array new: termos size withAll: 0.
		porMetodo := Dictionary new.
		termos withIndexDo: [:t :i |
			t keysAndValuesDo: [:palavra :forca |
				(dic at: palavra ifAbsent: [#()]) do: [:cod | | m comNome |
					m := cod // 2. comNome := cod \\ 2 = 1.
					m = 0
						ifTrue: [
							daClasse at: i put: ((daClasse at: i) max: forca * (comNome ifTrue: [10] ifFalse: [4])).
							comNome ifTrue: [doNome at: i put: ((doNome at: i) max: forca * 5)]]
						ifFalse: [ | v |
							v := porMetodo at: m ifAbsentPut: [Array new: termos size withAll: 0].
							v at: i put: ((v at: i) max: forca * (comNome ifTrue: [6] ifFalse: [2]))]]]].
		(daClasse anySatisfy: [:x | x > 0]) ifTrue: [
			classes add: {(daClasse select: [:x | x > 0]) size. daClasse sum. c}].
		porMetodo keysAndValuesDo: [:m :v | | par soma |
			par := (ficha at: 3) at: m.	"{lado. seletor. pública}"
			soma := (1 to: v size) collect: [:i | (v at: i) max: (doNome at: i)].
			mensagens add: {(soma select: [:x | x > 0]) size.
				(par at: 3) ifTrue: [soma sum] ifFalse: [soma sum // 3]. c. par at: 1. par at: 2}]].
	^{classes asArray sort: [:a :b | self ponho: a antesDe: b]. mensagens asArray sort: [:a :b | self ponho: a antesDe: b]}! !

!ImperiumAjuda class methodsFor: 'busca'!
ponho: a antesDe: b
	"Mais palavras casadas, mais pontos, nome mais curto, ordem de nome"
	| na nb |
	a first = b first ifFalse: [^a first > b first].
	(a at: 2) = (b at: 2) ifFalse: [^(a at: 2) > (b at: 2)].
	na := a last isSymbol ifTrue: [a last asString] ifFalse: [a last name asString].
	nb := b last isSymbol ifTrue: [b last asString] ifFalse: [b last name asString].
	na size = nb size ifFalse: [^na size < nb size].
	^na <= nb! !

!ImperiumAjuda class methodsFor: 'busca'!
familiasPara: palavras
	"{casadas. pontos. família} das famílias cujo nome, apelido ou frase casa com as palavras"
	| r |
	r := OrderedCollection new.
	self familias withIndexDo: [:f :ordem | | nomes frase pontos |
		nomes := (self palavras: (f at: 1)), (self palavras: (f at: 4)).
		(f at: 2) do: [:cat | nomes := nomes, (self palavras: cat)].
		frase := self palavras: (f at: 5).
		pontos := palavras collect: [:p | | alvos |
			alvos := {p}, (self sinonimos at: p ifAbsent: [#()]).
			(nomes anySatisfy: [:n | self palavra: n casa: p]) ifTrue: [10] ifFalse: [
			(nomes anySatisfy: [:n | alvos anySatisfy: [:a | self palavra: n casa: a]]) ifTrue: [7] ifFalse: [
			(frase anySatisfy: [:n | alvos anySatisfy: [:a | self palavra: n casa: a]]) ifTrue: [4] ifFalse: [0]]]].
		pontos sum > 0 ifTrue: [r add: {(pontos select: [:x | x > 0]) size. pontos sum. f. ordem}]].
	^r asArray sort: [:a :b | a first = b first
		ifFalse: [a first > b first]
		ifTrue: [(a at: 2) = (b at: 2) ifTrue: [(a at: 4) <= (b at: 4)] ifFalse: [(a at: 2) > (b at: 2)]]]! !

!ImperiumAjuda class methodsFor: 'busca'!
palavrasDaPergunta: pergunta
	"Palavras sem acento, sem caixa e sem as de ligação; se só há palavras de ligação, elas mesmas"
	| todas uteis |
	todas := (self palavras: pergunta) asOrderedCollection.
	uteis := todas reject: [:p | #('a' 'o' 'as' 'os' 'e' 'de' 'da' 'do' 'das' 'dos' 'em' 'no' 'na' 'nos' 'nas' 'um' 'uma' 'uns' 'umas' 'para' 'por' 'com' 'sem' 'que' 'como' 'qual' 'quais' 'ao' 'aos' 'ou' 'se' 'imperium' 'duas' 'dois') includes: p].
	uteis isEmpty ifTrue: [uteis := todas].
	^uteis asSet asArray sort: [:a :b | (todas indexOf: a) <= (todas indexOf: b)]! !

!ImperiumAjuda class methodsFor: 'busca'!
casam: palavra
	"Palavras do índice que casam com a da pergunta -> força: 10 a própria, 8 a mesma raiz, 6 o sinônimo"
	| r outros |
	r := Dictionary new.
	outros := self sinonimos at: palavra ifAbsent: [#()].
	self vocabulario keysDo: [:v |
		v = palavra
			ifTrue: [r at: v put: 10]
			ifFalse: [(self palavra: v casa: palavra)
				ifTrue: [r at: v put: 8]
				ifFalse: [(outros anySatisfy: [:o | self palavra: v casa: o]) ifTrue: [r at: v put: 6]]]].
	^r! !

!ImperiumAjuda class methodsFor: 'busca'!
palavra: a casa: b
	"Iguais, singular e plural, ou mesma raiz: 5 letras iguais no começo e no máximo 2 de diferença no fim ('comparar' e 'compara'). 'pdf' só casa com 'pdf'."
	| menor n |
	a = b ifTrue: [^true].
	(a isEmpty or: [b isEmpty or: [a first ~= b first]]) ifTrue: [^false].
	menor := a size min: b size.
	(menor >= 3 and: [(a size - b size) abs = 1 and: [(a size > b size ifTrue: [a] ifFalse: [b]) last = $s]]) ifTrue: [
		(a copyFrom: 1 to: menor) = (b copyFrom: 1 to: menor) ifTrue: [^true]].
	menor < 5 ifTrue: [^false].
	n := 0.
	[n < menor and: [(a at: n + 1) = (b at: n + 1)]] whileTrue: [n := n + 1].
	^n >= 5 and: [n >= ((a size max: b size) - 2)]! !

!ImperiumAjuda class methodsFor: 'busca'!
sinonimos
	"Palavra que se digita -> palavras que o Imperium usa. Só para o que a busca não acha sozinha."
	| d |
	d := Dictionary new.
	#(#('comparar' 'compara' 'diferencas' 'revisoes') #('diff' 'compara' 'diferencas') #('plotar' 'plota') #('imprimir' 'plota')
	  #('prancha' 'folha') #('word' 'docx') #('docx' 'word') #('excel' 'xlsx' 'planilha') #('xlsx' 'planilha')
	  #('email' 'correio' 'outlook') #('outlook' 'correio') #('foto' 'imagem') #('fotos' 'imagem') #('camadas' 'layer') #('layer' 'camadas') #('autocad' 'acad' 'dwg')
	  #('pendentes' 'pendencias' 'faltas') #('mpp' 'project') #('project' 'mpp')
	  #('banco' 'postgres' 'sql') #('sql' 'banco') #('postgres' 'banco') #('conferir' 'confere') #('procurar' 'busca' 'procura')
	  #('buscar' 'busca' 'procura') #('achar' 'acha' 'busca') #('disco' 'espaco') #('regex' 'padrao') #('assinar' 'assinatura') #('juntar' 'montagem') #('comprimir' 'compressao'))
		do: [:l | d at: l first put: (l copyFrom: 2 to: l size)].
	"extras de uma extensão local (ImperiumWin32 extras: #ajudaSinonimos): #('palavra' 'sinônimo'...); somam aos que já há"
	((Smalltalk at: #ImperiumWin32 ifAbsent: [nil]) ifNil: [#()] ifNotNil: [:w | w extras: #ajudaSinonimos]) do: [:l | | ja |
		ja := d at: l first ifAbsent: [#()].
		d at: l first put: ja , ((l copyFrom: 2 to: l size) reject: [:x | ja includes: x])].
	^d! !

!ImperiumAjuda class methodsFor: 'índice'!
indice
	^Indice ifNil: [Indice := IdentityDictionary new]! !

!ImperiumAjuda class methodsFor: 'índice'!
vocabulario
	^Vocabulario ifNil: [Vocabulario := Dictionary new]! !

!ImperiumAjuda class methodsFor: 'índice'!
atualizaIndice
	"Relê só as classes que mudaram desde a última vez (soma das posições do fonte dos métodos). A primeira vez lê todos os comentários
	 (uns 6 s): por isso a montagem da imagem já o deixa pronto (mcp\carrega_indice.st)."
	| atuais dic lidas |
	atuais := self classes.
	dic := self indice.
	lidas := 0.
	dic size > atuais size ifTrue: [
		(dic keys reject: [:c | atuais includes: c]) do: [:c | dic removeKey: c ifAbsent: [nil]]].
	atuais do: [:c | | marca |
		marca := self marca: c.
		((dic at: c ifAbsent: [nil]) ifNil: [true] ifNotNil: [:f | (f at: 1) ~= marca]) ifTrue: [
			dic at: c put: (self fichaDe: c marca: marca).
			lidas := lidas + 1]].
	^lidas! !

!ImperiumAjuda class methodsFor: 'índice'!
esqueceIndice
	Indice := nil. Vocabulario := nil! !

!ImperiumAjuda class methodsFor: 'índice'!
marca: c
	| n |
	n := 0.
	{c. c class} do: [:k | k methodDict valuesDo: [:m | n := n + m sourcePointer]].
	^n! !

!ImperiumAjuda class methodsFor: 'índice'!
fichaDe: c marca: marca
	"{marca. palavra -> códigos. mensagens}. Código = 2 * nº da mensagem (0 = a classe) + 1 se a palavra está no nome, + 0 se só no comentário."
	| dic mensagens anota n |
	dic := Dictionary new. mensagens := OrderedCollection new.
	anota := [:texto :cod | (self palavras: texto) do: [:p | | q lista |
		q := self vocabulario at: p ifAbsentPut: [p].	"um texto só por palavra, para a imagem não crescer"
		lista := dic at: q ifAbsent: [#()].
		((lista includes: cod) or: [cod even and: [lista includes: cod + 1]]) ifFalse: [dic at: q put: (lista copyWith: cod)]]].
	anota value: c name asString value: 1.
	anota value: (self comentario: c) value: 0.
	n := 0.
	{c class. c} do: [:k | k selectors asArray sort do: [:s |
		n := n + 1.
		mensagens add: {k. s. self publica: ((k organization categoryOfElement: s) ifNil: [''])}.
		anota value: s asString value: 2 * n + 1.
		anota value: ([(k firstCommentAt: s) ifNil: ['']] on: Error do: [:e | e return: '']) value: 2 * n]].
	^{marca. dic. mensagens asArray}! !

!ImperiumAjuda class methodsFor: 'índice'!
palavras: texto
	"Pedaços de um nome ou texto, sem acento nem caixa: 'ImperiumComparaPlanilha' -> compara planilha; 'corDoFundo' -> cor do fundo; 'lerPDFDe:' -> ler pdf de. O prefixo Imperium sai."
	| t r ini n fecha |
	t := self semAcento: texto asString.
	r := OrderedCollection new. n := t size. ini := 0.
	fecha := [:fim | ini > 0 ifTrue: [ | p |
		p := (t copyFrom: ini to: fim) asLowercase.
		p = 'imperium' ifFalse: [r add: p].
		ini := 0]].
	1 to: n do: [:i | | ch |
		ch := t at: i.
		ch isAlphaNumeric
			ifFalse: [fecha value: i - 1]
			ifTrue: [
				(ini > 0 and: [ch isUppercase and: [
					(t at: i - 1) isUppercase not or: [i < n and: [(t at: i + 1) isLowercase]]]]) ifTrue: [fecha value: i - 1].
				ini = 0 ifTrue: [ini := i]]].
	fecha value: n.
	^r asArray! !

!ImperiumAjuda class methodsFor: 'cartões'!
familias
	"Linhas de _familias.txt: {nome. categorias sem 'imperium-', em minúsculas. pasta. apelidos. frase}"
	Familias ifNil: [self carregaCartoes].
	^Familias ifNil: [#()]! !

!ImperiumAjuda class methodsFor: 'cartões'!
cartoes
	"nome da família -> texto do arquivo dela"
	Cartoes ifNil: [self carregaCartoes].
	^Cartoes ifNil: [Dictionary new]! !

!ImperiumAjuda class methodsFor: 'cartões'!
carregaCartoes
	"Só quando a imagem não os tem (a montagem já os põe). Drive fechado: segue sem cartão, sem erro."
	^[self carregaCartoes: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\mcp\cartoes')] on: Error do: [:e |
		Familias := #(). Cartoes := Dictionary new. ApiCsharp := Dictionary new.
		e return: 0]! !

!ImperiumAjuda class methodsFor: 'cartões'!
carregaCartoes: pasta
	"Lê _familias.txt e o <nome>.txt de cada família e guarda na imagem; devolve quantos cartões há. Repetir depois de mudar um arquivo.
	 Depois da pasta, as pastas extras da variável IMPERIUM_CARTOES_EXTRA (cartoesExtras): cada uma com o seu _familias.txt (opcional)
	 e os cartões; família de mesmo nome troca a linha e cartão de mesmo nome troca o cartão."
	| fams cs |
	fams := OrderedCollection new. cs := Dictionary new.
	self leCartoes: pasta familias: fams cartoes: cs extra: false.
	self cartoesExtras do: [:p | self leCartoes: p familias: fams cartoes: cs extra: true].
	Familias := fams asArray. Cartoes := cs.
	self carregaApiCsharp: pasta, '\api'.
	^cs size! !

!ImperiumAjuda class methodsFor: 'cartões'!
cartoesExtras
	"Pastas de cartões extras, da variável de ambiente IMPERIUM_CARTOES_EXTRA (uma ou mais, separadas por ;); só as que existem"
	| v |
	v := (Smalltalk at: #ImperiumWin32 ifAbsent: [nil]) ifNotNil: [:w | w variavel: 'IMPERIUM_CARTOES_EXTRA'].
	v isNil ifTrue: [^#()].
	^((v findTokens: ';') collect: [:p | | q |
		q := p withBlanksTrimmed copyReplaceAll: '/' with: '\'.
		(q size > 1 and: [q last = $\]) ifTrue: [q := q copyFrom: 1 to: q size - 1].
		q]) asArray select: [:p | p notEmpty and: [p asDirectoryEntry exists]]! !

!ImperiumAjuda class methodsFor: 'cartões'!
leCartoes: pasta familias: fams cartoes: cs extra: ehExtra
	"Junta em fams e cs as famílias e os cartões de uma pasta (o de mesmo nome troca o anterior). Na pasta principal o _familias.txt é obrigatório; na extra, opcional."
	| lista |
	lista := (pasta, '\_familias.txt') asFileEntry.
	(ehExtra and: [lista exists not]) ifFalse: [
		(self linhasDe: lista) do: [:l | | p f i |
			(l isEmpty or: [l first = $#]) ifFalse: [
				p := (l findBetweenSubStrs: '|') asArray collect: [:x | x withBlanksTrimmed].
				p size = 5 ifFalse: [self error: '_familias.txt: a linha tem de ter 5 campos: ', l].
				f := {p at: 1. ((p at: 2) findBetweenSubStrs: ', ') asArray collect: [:x | self semPrefixo: x]. p at: 3. p at: 4. p at: 5}.
				i := fams findFirst: [:g | (g at: 1) = (f at: 1)].
				i = 0 ifTrue: [fams add: f] ifFalse: [fams at: i put: f]]]].
	fams do: [:f | | e |
		e := (pasta, '\', (f at: 1), '.txt') asFileEntry.
		e exists ifTrue: [cs at: (f at: 1) put: (self juntar: (self linhasDe: e))]]! !

!ImperiumAjuda class methodsFor: 'cartões'!
linhasDe: arquivo
	"Linhas do arquivo UTF-8, com ou sem CR e BOM"
	| t |
	t := arquivo fileContents asString.
	(t notEmpty and: [t first codePoint = 16rFEFF]) ifTrue: [t := t copyFrom: 2 to: t size].
	^t lines asArray collect: [:l | l copyWithout: Character cr]! !

!ImperiumAjuda class methodsFor: 'cartões'!
visivel: texto
	"O cartão sem as linhas de teste (começam por #) e sem linha em branco no fim"
	| ls |
	ls := (texto lines reject: [:l | l notEmpty and: [l first = $#]]) asOrderedCollection.
	[ls notEmpty and: [ls last withBlanksTrimmed isEmpty]] whileTrue: [ls removeLast].
	^self juntar: ls! !

!ImperiumAjuda class methodsFor: 'cartões'!
familiaChamada: nome
	"Pelo nome da pasta ('manutencao', 'Manutenção') ou pela categoria ('Manutencao', 'Imperium-Manutencao'); nil se não há"
	| n |
	n := self semPrefixo: nome.
	^self familias detect: [:f | (f at: 1) = n or: [(f at: 2) includes: n]] ifNone: [nil]! !

!ImperiumAjuda class methodsFor: 'cartões'!
familiaDaClasse: c
	| cat |
	cat := self semPrefixo: c category.
	^self familias detect: [:f | (f at: 2) includes: cat] ifNone: [nil]! !

!ImperiumAjuda class methodsFor: 'cartões'!
semPrefixo: categoria
	| n |
	n := self normal: categoria.
	^(n beginsWith: 'imperium-') ifTrue: [n copyFrom: 10 to: n size] ifFalse: [n]! !

!ImperiumAjuda class methodsFor: 'consulta'!
estado
	"Lado da imagem do estado: classes do Imperium, memória do heap e regra de ociosidade do servidor."
	| srv oc |
	srv := Smalltalk at: #ImperiumServidor ifAbsent: [nil].
	oc := srv ifNil: [nil] ifNotNil: [:s | s classPool at: #Ocioso ifAbsent: [nil]].
	^self classes size printString, ' classes Imperium; heap ',
		((Smalltalk vmParameterAt: 3) // 1048576) printString, ' MB; ',
		((srv notNil and: [srv ativo and: [srv porta notNil and: [oc isNumber]]])
			ifTrue: ['sai sozinho após ', oc printString, ' min parado']
			ifFalse: ['sai junto com quem a abriu'])! !

!ImperiumAjuda class methodsFor: 'reflexão'!
classes
	"Classes nas categorias Imperium-* e Imperium-*, em ordem de nome."
	| r |
	r := OrderedCollection new.
	Smalltalk organization categories do: [:cat |
		((cat beginsWith: 'Imperium') or: [cat beginsWith: 'Imperium-']) ifTrue: [
			(Smalltalk organization listAtCategoryNamed: cat) do: [:n |
				(Smalltalk at: n ifAbsent: [nil]) ifNotNil: [:c | c isBehavior ifTrue: [r add: c]]]]].
	^r asArray sort: [:a :b | a name <= b name]! !

!ImperiumAjuda class methodsFor: 'reflexão'!
classeChamada: nome
	| c |
	c := Smalltalk at: nome asSymbol ifAbsent: [nil].
	(c notNil and: [c isBehavior]) ifTrue: [^c].
	"sem caixa, só entre as do Imperium"
	^self classes detect: [:k | k name asString asLowercase = nome asLowercase] ifNone: [nil]! !

!ImperiumAjuda class methodsFor: 'reflexão'!
mensagensDe: k
	"Uma linha por categoria pública: '  [categoria] sel1 sel2 ...'. Fica fora a categoria private/privado/interno."
	| linhas |
	linhas := OrderedCollection new.
	k organization categories do: [:cat | | sels |
		(self publica: cat) ifTrue: [
			sels := (k organization listAtCategoryNamed: cat) asArray sort.
			sels isEmpty ifFalse: [
				linhas add: (self linha: '  [', cat asString, '] ',
					(sels inject: '' into: [:t :s | t isEmpty ifTrue: [s asString] ifFalse: [t, ' ', s]]) max: 300)]]].
	^linhas! !

!ImperiumAjuda class methodsFor: 'reflexão'!
publica: categoria
	| c |
	c := categoria asString asLowercase.
	^((c beginsWith: 'private') or: [(c beginsWith: 'privad') or: [c beginsWith: 'interno']]) not! !

!ImperiumAjuda class methodsFor: 'texto'!
frase: c
	"Primeira frase do comentário da classe, numa linha."
	| fs |
	fs := self frasesDe: (self comentario: c).
	fs isEmpty ifTrue: [^'(sem comentário)'].
	^self linha: fs first max: 110! !

!ImperiumAjuda class methodsFor: 'texto'!
semAcento: texto
	"Troca as letras acentuadas do português; o resto fica como está"
	| com sem |
	com := 'áàâãäéèêëíìîïóòôõöúùûüçñÁÀÂÃÄÉÈÊËÍÌÎÏÓÒÔÕÖÚÙÛÜÇÑ'.
	(texto anySatisfy: [:ch | ch codePoint > 127]) ifFalse: [^texto].
	sem := 'aaaaaeeeeiiiiooooouuuucnAAAAAEEEEIIIIOOOOOUUUUCN'.
	^texto collect: [:ch | | i |
		(ch codePoint > 127 and: [(i := com indexOf: ch) > 0]) ifTrue: [sem at: i] ifFalse: [ch]]! !

!ImperiumAjuda class methodsFor: 'texto'!
normal: texto
	"Uma linha, sem acento, em minúsculas"
	^(self semAcento: texto asString) asLowercase withBlanksTrimmed! !

!ImperiumAjuda class methodsFor: 'texto'!
frasesDe: texto
	"Frases de um comentário. O ponto dentro de apóstrofos, parênteses, chaves ou colchetes não encerra frase (é código)."
	| t r ini n aspas nivel |
	t := self linha: texto max: 100000.
	r := OrderedCollection new. ini := 1. n := t size. aspas := false. nivel := 0.
	1 to: n do: [:i | | ch |
		ch := t at: i.
		ch = $' ifTrue: [aspas := aspas not].
		aspas ifFalse: [
			('([{' includes: ch) ifTrue: [nivel := nivel + 1].
			(')]}' includes: ch) ifTrue: [nivel := nivel - 1 max: 0].
			(ch = $. and: [nivel = 0 and: [i = n or: [(t at: i + 1) = $ ]]]) ifTrue: [
				r add: (t copyFrom: ini to: i). ini := i + 2]]].
	ini <= n ifTrue: [r add: (t copyFrom: ini to: n)].
	^r asArray! !

!ImperiumAjuda class methodsFor: 'texto'!
ehExemplo: frase
	"Tem mensagem a um objeto do Imperium com argumento: 'ImperiumX em: ...', '(ImperiumX new) ...'"
	| i |
	i := frase indexOfSubCollection: 'Imperium' startingAt: 1.
	^i > 0 and: [(frase indexOfSubCollection: ': ' startingAt: i) > 0 and: [(frase includes: $') or: [frase includes: $(]]]! !

!ImperiumAjuda class methodsFor: 'texto'!
exemplo: c
	"A primeira frase do comentário que traz exemplo de uso, inteira; '' se não há"
	^(self frasesDe: (self comentario: c)) detect: [:f | self ehExemplo: f] ifNone: ['']! !

!ImperiumAjuda class methodsFor: 'texto'!
resumido: texto max: n
	"Comentário em frases inteiras, até n caracteres; o primeiro exemplo entra sempre, sem corte"
	| t frases r tam cortou exemplo |
	t := self linha: texto max: 100000.
	t size <= (n + 200) ifTrue: [^t].
	frases := self frasesDe: t.
	r := OrderedCollection new. tam := 0. cortou := false.
	frases do: [:f |
		(cortou not and: [r isEmpty or: [tam + f size < n]])
			ifTrue: [r add: f. tam := tam + f size + 1]
			ifFalse: [cortou := true]].
	exemplo := frases detect: [:f | self ehExemplo: f] ifNone: [nil].
	(exemplo notNil and: [(r includes: exemplo) not]) ifTrue: [r add: '…'; add: exemplo].
	^(r inject: '' into: [:a :b | a isEmpty ifTrue: [b] ifFalse: [a, ' ', b]]), (cortou ifTrue: [' …'] ifFalse: [''])! !

!ImperiumAjuda class methodsFor: 'texto'!
comentario: c
	"Comentário da classe; o texto padrão do Cuis ('Main comment stating...') conta como vazio."
	| t |
	t := (c comment ifNil: ['']) asString withBlanksTrimmed.
	(t beginsWith: 'Main comment stating') ifTrue: [^''].
	^t! !

!ImperiumAjuda class methodsFor: 'texto'!
linha: texto max: n
	"Texto numa linha só (quebras e tabulações viram espaço), cortado em n caracteres."
	| t |
	t := texto asString collect: [:ch | (ch = Character cr or: [ch = Character lf or: [ch = Character tab]]) ifTrue: [$ ] ifFalse: [ch]].
	[t includesSubString: '  '] whileTrue: [t := t copyReplaceAll: '  ' with: ' '].
	t := t withBlanksTrimmed.
	t size > n ifTrue: [t := (t copyFrom: 1 to: n), '…'].
	^t! !

!ImperiumAjuda class methodsFor: 'texto'!
juntar: linhas
	^linhas inject: '' into: [:t :l | t isEmpty ifTrue: [l asString] ifFalse: [t, (String with: Character lf), l asString]]! !
