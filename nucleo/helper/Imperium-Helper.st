'Imperium-Helper: o Imperium Helper, personagem da imagem que orienta a sessão até o objeto de que ela precisa. Só orienta: não roda, não abre programa, não grava. 28/12/2026.'!

Object subclass: #ImperiumHelper
	instanceVariableNames: ''
	classVariableNames: 'Cartoes Contagem Indice Portas'
	poolDictionaries: ''
	category: 'Imperium-Helper'!

ImperiumHelper comment: 'O Imperium Helper: o guia da imagem. É um personagem que só orienta: recebe em português o que a sessão precisa e responde quais objetos servem, o que cada um é, para que serve e por qual mensagem se chega nele. Não roda o pedido, não abre programa e não grava nada. Comece por: ImperiumHelper oi. Pedido: ImperiumHelper preciso: ''ler planilha xlsx''. Ficha de um objeto: ImperiumHelper oQueE: #ImperiumPlanilha (ou ImperiumPlanilha quemSou). Famílias: ImperiumHelper familias; uma família: ImperiumHelper familia: ''planilha''.'!


"======================== falar com a sessão ========================"!

!ImperiumHelper class methodsFor: 'orientar'!
oi
	"Quem sou e os pedidos que entendo."
	^ self cru: (self juntar: #(
		'Sou o Imperium Helper: oriento a sessão até o objeto de que ela precisa. Só oriento; quem roda é a sessão.'
		'  ImperiumHelper preciso: ''o que você precisa, em português''   -> os objetos que servem e como chegar neles'
		'  ImperiumHelper oQueE: #ImperiumPlanilha   (ou ImperiumPlanilha quemSou)  -> o que o objeto é, para que serve, como se usa'
		'  ImperiumHelper familias   /   ImperiumHelper familia: ''planilha''  -> o mapa da imagem por assunto'
		'  qualquer objeto: <Classe> quemSou  ou  <objeto> quemSou'))! !

!ImperiumHelper class methodsFor: 'orientar'!
preciso: umTexto
	"Os até 5 objetos que servem ao pedido, cada um com o que é e por onde se chega."
	^ self preciso: umTexto ate: 5! !

!ImperiumHelper class methodsFor: 'orientar'!
preciso: umTexto ate: n
	| termos r linhas k |
	termos := self termosDe: umTexto.
	termos isEmpty ifTrue: [
		^ self cru: 'Diga em poucas palavras o que precisa, por exemplo: ImperiumHelper preciso: ''ler planilha xlsx''. O mapa: ImperiumHelper familias.'].
	r := self ranking: termos.
	r isEmpty ifTrue: [
		^ self cru: 'Não achei objeto para "' , umTexto withBlanksTrimmed , '". Tente outras palavras (o programa, o tipo de arquivo, o assunto) ou veja o mapa: ImperiumHelper familias.'].
	k := n min: r size.
	linhas := OrderedCollection new.
	linhas add: 'Para "' , umTexto withBlanksTrimmed , '":'.
	(r first: k) withIndexDo: [:par :i | | c |
		c := par first.
		linhas add: i printString , '. ' , c name , ' (' , (self familiaDe: c) , '): ' , (self frase: c).
		linhas add: '   chegar: ' , (self comoChegar: c)].
	linhas add: 'Mais: ImperiumHelper oQueE: #' , r first first name , (self cartaoDe: r first first).
	^ self cru: (self juntar: linhas)! !

!ImperiumHelper class methodsFor: 'orientar'!
oQueE: alvo
	"Ficha de um objeto: o que é e para que serve (o comentário da classe), como chegar e as mensagens. Aceita a classe, o nome ou um objeto."
	| c linhas cs ms |
	c := self classeDe: alvo.
	c isNil ifTrue: [
		^ self cru: 'Não há objeto chamado ' , alvo asString , ' na imagem. ' , (self parecidosCom: alvo asString)].
	linhas := OrderedCollection new.
	linhas add: c name , ' (família ' , (self familiaDe: c) , ', subclasse de ' , (c superclass ifNil: ['nada'] ifNotNil: [:s | s name]) , ')'.
	linhas add: 'O que é e para que serve: ' , (self corta: (self comentarioDe: c) em: 700).
	linhas add: 'Como chegar: ' , (self comoChegar: c).
	cs := self mensagensPublicas: c class.
	cs notEmpty ifTrue: [linhas add: 'Mensagens da classe: ' , (self lista: cs ate: 10)].
	ms := self mensagensPublicas: c.
	ms notEmpty ifTrue: [linhas add: 'Mensagens do objeto: ' , (self lista: ms ate: 12)].
	linhas add: 'Fonte de um método: imperium_ajuda(''' , c name , '>>seletor'')' , (self cartaoDe: c).
	^ self cru: (self juntar: linhas)! !

!ImperiumHelper class methodsFor: 'orientar'!
familias
	"O mapa da imagem: cada família (categoria), quantos objetos tem e a porta de entrada."
	| grupos linhas |
	grupos := self grupos.
	linhas := OrderedCollection new.
	linhas add: grupos size printString , ' famílias, ' , self classes size printString , ' objetos. Uma família: ImperiumHelper familia: ''nome''.'.
	(grupos keys asSortedCollection: [:a :b | a <= b]) do: [:cat | | cs porta |
		cs := grupos at: cat.
		porta := self portaDe: cs.
		linhas add: (self curtoDaFamilia: cat) , ' (' , cs size printString , '): ' , porta name , ' - ' , (self corta: (self frase: porta) em: 90)].
	^ self cru: (self juntar: linhas)! !

!ImperiumHelper class methodsFor: 'orientar'!
familia: umNome
	"Os objetos de uma família, um por linha, com o que cada um é."
	| alvo grupos achadas linhas |
	alvo := self norma: umNome.
	grupos := self grupos.
	achadas := grupos keys select: [:cat | (self norma: (self curtoDaFamilia: cat)) = alvo].
	achadas isEmpty ifTrue: [achadas := grupos keys select: [:cat | (self norma: cat) includesSubString: alvo]].
	achadas isEmpty ifTrue: [^ self cru: 'Não há família "' , umNome , '". O mapa: ImperiumHelper familias.'].
	linhas := OrderedCollection new.
	(achadas asSortedCollection: [:a :b | a <= b]) do: [:cat | | cs |
		cs := (grupos at: cat) asSortedCollection: [:a :b | a name <= b name].
		linhas add: (self curtoDaFamilia: cat) , ' (' , cs size printString , ' objetos)' , (self cartaoDaFamilia: cat) , ':'.
		cs do: [:c | linhas add: '  ' , c name , ' - ' , (self corta: (self frase: c) em: 110)]].
	^ self cru: (self juntar: linhas)! !


"======================== busca ========================"!

!ImperiumHelper class methodsFor: 'busca'!
ranking: termos
	"Pedido de leitura (ler, consultar, achar...) afasta as classes que gravam (nova, gerador, escritor...); pedido de gravação as aproxima. Pares {classe. pontos}, do mais ao menos útil. Termo do pedido vale o dobro do sinônimo; classe citada num cartão de receitas (porta de entrada) ganha 12."
	| res ts le grava |
	res := OrderedCollection new.
	ts := termos collect: [:p | p first].
	le := ts anySatisfy: [:t | #('ler' 'leitura' 'consultar' 'consulta' 'ver' 'olhar' 'listar' 'achar' 'procurar' 'buscar') includes: t].
	grava := ts anySatisfy: [:t | #('gravar' 'grava' 'escrever' 'criar' 'cria' 'gerar' 'nova' 'novo' 'montar' 'salvar') includes: t].
	self indice do: [:e | | s escreve |
		s := self pontos: termos em: e.
		s > 0 ifTrue: [
			(self portas includes: e first name asString) ifTrue: [s := s + 12].
			s := s + (15 * (ts count: [:t | (self portaDoAssunto at: t ifAbsent: [nil]) = e first name asString])).
			escreve := (e at: 2) anySatisfy: [:w | #('nova' 'novo' 'gravacao' 'gerador' 'escritor' 'montagem' 'grava') includes: w].
			(le and: [grava not and: [escreve]]) ifTrue: [s := s - 20].
			(grava and: [le not and: [escreve]]) ifTrue: [s := s + 10].
			res add: {e first. s max: 1}]].
	^ (res asSortedCollection: [:a :b | a last > b last or: [a last = b last and: [a first name size <= b first name size]]]) asArray! !

!ImperiumHelper class methodsFor: 'busca'!
pontos: termos em: e
	"termos = pares {termo. peso}. Nome da classe pesa 6, família 4, primeira frase (o que ele é) 3, nome de mensagem 2, comentário 1 por ocorrência (até 3); cada termo achado soma mais 3."
	| total |
	total := 0.
	termos do: [:par | | t peso p |
		t := par first. peso := par last.
		p := 0.
		(self algumaDe: (e at: 2) comeca: t) ifTrue: [p := p + 6].
		(self algumaDe: (e at: 3) comeca: t) ifTrue: [p := p + 4].
		(self algumaDe: (e at: 5) comeca: t) ifTrue: [p := p + 2].
		(self algumaDe: (e at: 6) comeca: t) ifTrue: [p := p + 3].
		p := p + ((self quantasDe: (e at: 4) comecam: t) min: 3).
		p > 0 ifTrue: [p := p + 3].
		total := total + (p * peso)].
	^ total! !

!ImperiumHelper class methodsFor: 'busca'!
algumaDe: palavras comeca: t
	^ palavras anySatisfy: [:w | w beginsWith: t]! !

!ImperiumHelper class methodsFor: 'busca'!
quantasDe: palavras comecam: t
	^ palavras inject: 0 into: [:n :w | (w beginsWith: t) ifTrue: [n + 1] ifFalse: [n]]! !

!ImperiumHelper class methodsFor: 'busca'!
termosDe: umTexto
	"Palavras do pedido sem acento, sem palavra vazia e no singular, com peso 2; os sinônimos entram com peso 1."
	| base r |
	base := OrderedCollection new.
	(self palavrasDe: umTexto) do: [:w | | t |
		t := self singular: w.
		((self vazias includes: t) or: [t size < 3]) ifFalse: [(base includes: t) ifFalse: [base add: t]]].
	r := OrderedCollection new.
	base do: [:t | r add: {t. 2}].
	base do: [:t | (self sinonimos at: t ifAbsent: [#()]) do: [:s |
		((base includes: s) or: [(r anySatisfy: [:p | p first = s]) or: [s size < 3]]) ifFalse: [r add: {s. 1}]]].
	^ r asArray! !

!ImperiumHelper class methodsFor: 'busca'!
portaDoAssunto
	"A porta principal de cada assunto, como um recepcionista sabe: termo do pedido -> classe por onde se começa (+15 por termo)."
	| d |
	d := Dictionary new.
	#(	#('excel' 'ImperiumPlanilha') #('xlsx' 'ImperiumPlanilha') #('xlsm' 'ImperiumPlanilha') #('planilha' 'ImperiumPlanilha')
		#('banco' 'ImperiumPontePg') #('postgres' 'ImperiumPontePg') #('postgresql' 'ImperiumPontePg') #('sql' 'ImperiumPontePg')
		#('pasta' 'ImperiumPasta') #('diretorio' 'ImperiumPasta') #('listar' 'ImperiumPasta') #('arquivo' 'ImperiumArquivo')
		#('powershell' 'ImperiumPowerShell') #('bash' 'ImperiumBash') #('comando' 'ImperiumProcesso') #('python' 'ImperiumPython')
		#('pdf' 'ImperiumPdf') #('word' 'ImperiumDocx') #('docx' 'ImperiumDocx') #('dwg' 'ImperiumDwg') #('dxf' 'ImperiumDwg') #('autocad' 'ImperiumDwg')
		#('revit' 'ImperiumRevit') #('project' 'ImperiumPrograma') #('cronograma' 'ImperiumPrograma')
		#('pagina' 'ImperiumHtml') #('site' 'ImperiumHtml') #('html' 'ImperiumHtml') #('javascript' 'ImperiumNavegador') #('navegador' 'ImperiumNavegador')
		#('http' 'ImperiumHttp') #('url' 'ImperiumHttp') #('json' 'ImperiumJson')
		#('juntar' 'Imperium') #('lote' 'Imperium') #('chamada' 'Imperium') #('atalho' 'Imperium')
		#('frase' 'ImperiumLinguagem') #('linguagem' 'ImperiumLinguagem') #('falar' 'ImperiumNatural') #('portugues' 'ImperiumNatural') #('natural' 'ImperiumNatural')
		#('programa' 'ImperiumPrograma') #('office' 'ImperiumPrograma') #('windows' 'ImperiumPrograma')
		#('ajuda' 'ImperiumAjuda') #('revisao' 'ImperiumRevisoes'))
		do: [:par | (Smalltalk includesKey: par last asSymbol) ifTrue: [d at: par first put: par last]].
	"extras de uma extensão local (ImperiumWin32 extras: #helperPortas): #('termo' 'Classe'); trocam a porta do termo"
	(ImperiumWin32 extras: #helperPortas) do: [:par | (Smalltalk includesKey: par last asSymbol) ifTrue: [d at: par first put: par last]].
	^ d! !

!ImperiumHelper class methodsFor: 'busca'!
singular: w
	"revisoes -> revisao, planilhas -> planilha, arquivos -> arquivo (só o bastante para casar pelo começo)."
	(w size > 4 and: [w endsWith: 'oes']) ifTrue: [^ (w copyFrom: 1 to: w size - 3) , 'ao'].
	(w size > 4 and: [w endsWith: 'aes']) ifTrue: [^ (w copyFrom: 1 to: w size - 3) , 'ao'].
	(w size > 4 and: [w endsWith: 's']) ifTrue: [^ w copyFrom: 1 to: w size - 1].
	^ w! !

!ImperiumHelper class methodsFor: 'busca'!
vazias
	^ #('a' 'o' 'as' 'os' 'um' 'uma' 'uns' 'umas' 'de' 'da' 'do' 'das' 'dos' 'em' 'no' 'na' 'nos' 'nas' 'para' 'pra' 'por' 'pelo' 'pela'
		'com' 'sem' 'e' 'ou' 'que' 'eu' 'me' 'meu' 'minha' 'quero' 'preciso' 'precisa' 'queria' 'gostaria' 'fazer' 'faz' 'como' 'qual' 'quais'
		'onde' 'algum' 'alguma' 'isso' 'isto' 'esse' 'essa' 'este' 'esta' 'sobre' 'ao' 'aos' 'ser' 'estar' 'tem' 'ter' 'objeto' 'imperium'
		'coisa' 'algo' 'usar' 'uso' 'num' 'numa' 'dois' 'duas' 'varia' 'vario' 'outro' 'outra' 'consigo' 'posso' 'pode' 'jeito' 'forma' 'mais' 'muito' 'todo' 'toda' 'todos' 'todas' 'cada' 'se' 'nao' 'sim' 'the' 'of' 'to')! !

!ImperiumHelper class methodsFor: 'busca'!
sinonimos
	"Palavra do pedido -> palavras com que a imagem fala do mesmo assunto."
	| d |
	d := Dictionary new.
	#(	#('excel' #('planilha' 'xlsx' 'aba'))  #('xlsx' #('planilha' 'aba'))  #('xls' #('planilha' 'excel'))  #('planilha' #('xlsx' 'aba'))
		#('celula' #('planilha' 'aba'))  #('word' #('documento' 'docx'))  #('docx' #('documento' 'word'))  #('documento' #('docx'))
		#('powerpoint' #('pptx' 'apresentacao'))  #('ppt' #('powerpoint' 'pptx'))  #('slide' #('powerpoint' 'pptx'))
		#('banco' #('pg' 'sql' 'ponte'))  #('sql' #('pg' 'banco'))  #('postgres' #('pg' 'banco'))  #('postgresql' #('pg' 'banco'))  #('tabela' #('banco' 'linguagem'))
		#('dwg' #('cad' 'autocad'))  #('autocad' #('cad' 'dwg'))  #('desenho' #('cad' 'dwg'))  #('civil' #('c3d' 'superficie'))
		#('revit' #('revit' 'bim'))  #('bim' #('revit'))  #('project' #('msproject' 'cronograma'))  #('cronograma' #('project' 'msproject'))
		#('site' #('html' 'navegador' 'pagina'))  #('pagina' #('html' 'navegador'))  #('web' #('http' 'html'))  #('url' #('http'))  #('internet' #('http'))
		#('navegador' #('html' 'edge'))  #('comando' #('processo' 'bash' 'powershell' 'shell'))  #('shell' #('bash' 'powershell' 'processo'))
		#('terminal' #('bash' 'powershell'))  #('script' #('processo' 'python'))  #('arquivo' #('pasta'))  #('pasta' #('arquivo'))  #('diretorio' #('pasta'))
		#('procurar' #('procura' 'busca' 'acha'))  #('buscar' #('busca' 'procura' 'acha'))  #('achar' #('acha' 'busca'))  #('ler' #('leitura'))
		#('gravar' #('grava' 'escrever'))  #('comparar' #('compara' 'diferenca' 'revisao'))  #('conferir' #('confere' 'conferencia'))
		#('frase' #('linguagem' 'natural'))  #('portugues' #('linguagem' 'natural'))  #('foto' #('imagem' 'foto'))  #('pdf' #('pdf'))
		#('json' #('json'))  #('csv' #('arquivo' 'linguagem'))  #('velocidade' #('otimiza' 'lote'))  #('rapido' #('otimiza' 'lote'))  #('juntar' #('lote'))
		#('grande' #('maiores' 'tamanho'))  #('pequeno' #('menores' 'tamanho'))  #('recente' #('recentes' 'data'))
		#('chamada' #('lote'))  #('varias' #('lote'))  #('passos' #('lote' 'roteiro'))
		#('falar' #('natural' 'diga' 'linguagem'))  #('conversar' #('natural' 'diga'))  #('texto' #('texto'))
		#('ajuda' #('ajuda' 'helper'))) do: [:par | d at: par first put: par last].
	"extras de uma extensão local (ImperiumWin32 extras: #helperSinonimos): #('termo' #('palavra'...)); somam aos que já há"
	(ImperiumWin32 extras: #helperSinonimos) do: [:par | | ja |
		ja := d at: par first ifAbsent: [#()].
		d at: par first put: ja , (par last reject: [:x | ja includes: x])].
	^ d! !


"======================== índice ========================"!

!ImperiumHelper class methodsFor: 'indice'!
classes
	"Os objetos do Imperium: classes Imperium... das famílias Imperium-... (fora as classes do próprio Cuis, como ImplicitLiteralFinder), sem o próprio Helper."
	^ ((Smalltalk allClasses select: [:c | (c name beginsWith: 'Imperium') and: [c ~~ self and: [(c category ifNil: ['']) asString beginsWith: 'Imperium']]])
		asSortedCollection: [:a :b | a name <= b name]) asArray! !

!ImperiumHelper class methodsFor: 'indice'!
indice
	"Uma ficha por classe: {classe. palavras do nome. da família. do comentário. das mensagens. da primeira frase}, no singular. Refeito quando a imagem ganha ou perde classe."
	| cs |
	cs := self classes.
	(Indice notNil and: [Contagem = cs size]) ifTrue: [^ Indice].
	Indice := cs collect: [:c | {c.
		self singulares: (self separaNome: c name).
		self singulares: (self separaNome: (self curtoDaFamilia: c category asString)).
		self singulares: (self comentarioDe: c).
		self singulares: (self separaNome: (self juntar: ((c class selectors asArray , c selectors asArray) collect: [:s | s asString]) com: ' ')).
		self singulares: (self frase: c)}].
	Contagem := cs size.
	^ Indice! !

!ImperiumHelper class methodsFor: 'indice'!
esquece
	"Refaz o índice e a lista de cartões na próxima pergunta."
	Indice := nil. Contagem := nil. Cartoes := nil. Portas := nil! !

!ImperiumHelper class methodsFor: 'indice'!
grupos
	| d |
	d := Dictionary new.
	self classes do: [:c | (d at: (c category ifNil: ['sem família']) asString ifAbsentPut: [OrderedCollection new]) add: c].
	^ d! !


"======================== como chegar ========================"!

!ImperiumHelper class methodsFor: 'chegar'!
comoChegar: c
	"Exemplo de uso tirado do comentário (o trecho que começa pelo nome da classe); senão as mensagens de criação da classe; senão 'Classe new' e as do objeto."
	| ex cs |
	ex := self exemploDe: c.
	ex notNil ifTrue: [^ ex].
	cs := self mensagensPublicas: c class.
	cs notEmpty ifTrue: [^ self lista: (cs collect: [:s | c name , ' ' , s]) ate: 3].
	cs := self mensagensPublicas: c.
	cs isEmpty ifTrue: [^ c name , ' new'].
	^ c name , ' new, depois ' , (self lista: cs ate: 4)! !

!ImperiumHelper class methodsFor: 'chegar'!
exemploDe: c
	"Primeiro trecho do comentário que começa pelo nome da classe seguido de mensagem (ImperiumPasta em: ..., ImperiumExcelProprio com: [...])."
	| t nome i fim trecho |
	t := self comentarioDe: c.
	nome := c name asString.
	i := 1.
	[i := t findString: nome , ' ' startingAt: i. i > 0] whileTrue: [
		(i + nome size + 1 <= t size and: [(t at: i + nome size + 1) isLetter and: [(t at: i + nome size + 1) isLowercase]]) ifTrue: [
			(i > 1 and: [(t at: i - 1) = $(]) ifTrue: [i := i - 1].
			fim := self fimDoExemplo: t de: i.
			trecho := (t copyFrom: i to: fim) withBlanksTrimmed.
			^ self corta: trecho em: 160].
		i := i + nome size].
	^ nil! !

!ImperiumHelper class methodsFor: 'chegar'!
fimDoExemplo: t de: i
	"O exemplo vai até o ponto final fora de colchete, parêntese e aspas, ou até o fim da linha."
	| nivel aspas j c |
	nivel := 0. aspas := false. j := i.
	[j <= t size] whileTrue: [
		c := t at: j.
		c = $' ifTrue: [aspas := aspas not].
		aspas ifFalse: [
			('([' includes: c) ifTrue: [nivel := nivel + 1].
			(')]' includes: c) ifTrue: [nivel := nivel - 1. nivel < 0 ifTrue: [^ j - 1]].
			((c = $. or: [c = $;]) and: [nivel = 0 and: [j = t size or: [(t at: j + 1) isSeparator]]]) ifTrue: [^ j - 1].
			(c = Character cr or: [c = Character lf]) ifTrue: [^ j - 1]].
		j := j + 1].
	^ t size! !

!ImperiumHelper class methodsFor: 'chegar'!
mensagensPublicas: umComportamento
	"Seletores fora dos protocolos internos (private, auxiliares, teste, initialize-release...), em ordem."
	| org r |
	org := umComportamento organization.
	r := umComportamento selectors asArray select: [:s | | cat |
		cat := ([org categoryOfElement: s] on: Error do: [:e | e return: nil]) ifNil: [''].
		cat := self norma: cat asString.
		((#('privat' 'auxili' 'interno' 'teste' 'initializ' 'class initializ' 'apoio') anySatisfy: [:p | cat beginsWith: p]) or: [
			#(#initialize #printOn: #new) includes: s]) not].
	^ (r collect: [:s | s asString]) asSortedCollection asArray! !


"======================== textos ========================"!

!ImperiumHelper class methodsFor: 'textos'!
comentarioDe: c
	"O comentário da classe; o comentário-modelo do Cuis (Main comment stating...) conta como sem descrição."
	| t |
	t := (c comment ifNil: ['']) asString withBlanksTrimmed.
	(t beginsWith: 'Main comment stating') ifTrue: [^ ''].
	^ t! !

!ImperiumHelper class methodsFor: 'textos'!
semDescricao
	"Objetos Imperium... que não dizem o que são (sem comentário ou só com o comentário-modelo do Cuis). Tem que ser vazio."
	^ (self classes select: [:c | (self comentarioDe: c) size < 20]) collect: [:c | c name]! !

!ImperiumHelper class methodsFor: 'textos'!
frase: c
	"Primeira frase do comentário (até o primeiro ponto seguido de espaço), em até 180 caracteres."
	| t i |
	t := self comentarioDe: c.
	t isEmpty ifTrue: [^ '(sem descrição)'].
	i := t findString: '. '.
	i > 0 ifTrue: [t := t copyFrom: 1 to: i].
	^ self corta: (t copyReplaceAll: String lfString with: ' ') em: 180! !

!ImperiumHelper class methodsFor: 'textos'!
familiaDe: c
	^ self curtoDaFamilia: (c category ifNil: ['sem família']) asString! !

!ImperiumHelper class methodsFor: 'textos'!
curtoDaFamilia: umaCategoria
	"'Imperium-Planilha' -> 'planilha'."
	| t |
	t := umaCategoria asString.
	(t beginsWith: 'Imperium-') ifTrue: [t := t copyFrom: 10 to: t size].
	^ t asLowercase! !

!ImperiumHelper class methodsFor: 'textos'!
portaDe: classes
	"A porta da família: a porta do assunto (portaDoAssunto; a que atende mais termos); senão a citada nos cartões de receitas; senão a de nome mais curto com mensagem de criação."
	| com nomes |
	nomes := self portaDoAssunto values asBag.
	com := classes select: [:c | nomes includes: c name asString].
	com notEmpty ifTrue: [^ com inject: com first into: [:m :c | (nomes occurrencesOf: c name asString) > (nomes occurrencesOf: m name asString) ifTrue: [c] ifFalse: [m]]].
	com isEmpty ifTrue: [com := classes select: [:c | self portas includes: c name asString]].
	com isEmpty ifTrue: [com := classes select: [:c | (self mensagensPublicas: c class) notEmpty]].
	com isEmpty ifTrue: [com := classes].
	^ com inject: com first into: [:m :c | c name size < m name size ifTrue: [c] ifFalse: [m]]! !

!ImperiumHelper class methodsFor: 'textos'!
cartaoDe: c
	^ self cartaoDaFamilia: (c category ifNil: ['']) asString! !

!ImperiumHelper class methodsFor: 'textos'!
cartaoDaFamilia: umaCategoria
	"' · receitas: imperium_ajuda(''planilha'')' quando a família tem cartão em mcp\cartoes."
	| nome |
	nome := self norma: (self curtoDaFamilia: umaCategoria).
	(self cartoes includes: nome) ifFalse: [^ ''].
	^ ' · receitas: imperium_ajuda(''' , nome , ''')'! !

!ImperiumHelper class methodsFor: 'textos'!
cartoes
	"Nomes dos cartões de receitas (mcp\cartoes\*.txt), lidos uma vez."
	Cartoes isNil ifTrue: [
		Cartoes := [((self raiz , '\mcp\cartoes') asDirectoryEntry files
			select: [:f | f name asLowercase endsWith: '.txt'])
			collect: [:f | self norma: (f name copyFrom: 1 to: f name size - 4)]]
				on: Error do: [:e | e return: #()]].
	^ Cartoes! !

!ImperiumHelper class methodsFor: 'textos'!
portas
	"Nomes de classe citados nos cartões de receitas (mcp\cartoes\*.txt): são as portas de entrada de cada família."
	Portas isNil ifTrue: [
		Portas := Set new.
		[((self raiz , '\mcp\cartoes') asDirectoryEntry files select: [:f | f name asLowercase endsWith: '.txt']) do: [:f | | ws |
			ws := WriteStream on: String new.
			f fileContents do: [:c | (c isLetter or: [c isDigit]) ifTrue: [ws nextPut: c] ifFalse: [ws nextPut: $ ]].
			(ws contents subStrings: ' ') do: [:w | (w beginsWith: 'Imperium') ifTrue: [Portas add: w]]]]
				on: Error do: [:e | e return: nil]].
	^ Portas! !

!ImperiumHelper class methodsFor: 'textos'!
raiz
	^ (Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium'])! !

!ImperiumHelper class methodsFor: 'textos'!
parecidosCom: umNome
	| alvo r |
	alvo := self norma: umNome.
	r := self classes select: [:c | (self norma: c name) includesSubString: alvo].
	r isEmpty ifTrue: [^ 'Procure pelo assunto: ImperiumHelper preciso: ''...''.'].
	^ 'Parecidos: ' , (self lista: (r collect: [:c | c name asString]) ate: 6) , '.'! !

!ImperiumHelper class methodsFor: 'textos'!
classeDe: alvo
	alvo isNil ifTrue: [^ nil].
	alvo isString ifTrue: [^ Smalltalk at: alvo withBlanksTrimmed asSymbol ifAbsent: [nil]].
	alvo isBehavior ifTrue: [^ alvo theNonMetaClass].
	^ alvo class! !


"======================== texto miúdo ========================"!

!ImperiumHelper class methodsFor: 'miudo'!
cru: umTexto
	"Texto que se imprime como é (sem aspas), se a família otimiza estiver na imagem."
	^ (Smalltalk at: #ImperiumCru ifAbsent: [^ umTexto]) de: umTexto! !

!ImperiumHelper class methodsFor: 'miudo'!
juntar: linhas
	^ self juntar: linhas com: String lfString! !

!ImperiumHelper class methodsFor: 'miudo'!
juntar: partes com: sep
	| ws |
	ws := WriteStream on: String new.
	partes withIndexDo: [:p :i | i > 1 ifTrue: [ws nextPutAll: sep]. ws nextPutAll: p asString].
	^ ws contents! !

!ImperiumHelper class methodsFor: 'miudo'!
lista: itens ate: n
	| k |
	k := n min: itens size.
	^ (self juntar: (itens first: k) com: ', ') , (itens size > k ifTrue: [' … +' , (itens size - k) printString] ifFalse: [''])! !

!ImperiumHelper class methodsFor: 'miudo'!
corta: t em: n
	t size <= n ifTrue: [^ t].
	^ (t copyFrom: 1 to: n - 1) , '…'! !

!ImperiumHelper class methodsFor: 'miudo'!
norma: s
	"Minúsculas e sem acento."
	| de para t |
	de := 'áàâãäéèêëíìîïóòôõöúùûüç'.
	para := 'aaaaaeeeeiiiiooooouuuuc'.
	t := s asString asLowercase.
	^ t collect: [:c | | i | i := de indexOf: c. i = 0 ifTrue: [c] ifFalse: [para at: i]]! !

!ImperiumHelper class methodsFor: 'miudo'!
palavrasDe: umTexto
	"Palavras sem acento, só letras e dígitos."
	| t ws |
	t := self norma: umTexto.
	ws := WriteStream on: String new.
	t do: [:c | (c isLetter or: [c isDigit]) ifTrue: [ws nextPut: c] ifFalse: [ws nextPut: $ ]].
	^ (ws contents subStrings: ' ') asArray! !

!ImperiumHelper class methodsFor: 'miudo'!
singulares: umTexto
	"As palavras do texto, no singular (revisoes -> revisao), sem repetição."
	^ ((self palavrasDe: umTexto) collect: [:w | self singular: w]) asSet asArray! !

!ImperiumHelper class methodsFor: 'miudo'!
separaNome: s
	"ImperiumExcelProprio -> 'Imperium Excel Proprio'; lerPlanilha:aba: -> 'ler Planilha aba'."
	| ws ant |
	ws := WriteStream on: String new.
	ant := nil.
	s asString do: [:c |
		(c isUppercase and: [ant notNil and: [ant isLowercase]]) ifTrue: [ws nextPut: $ ].
		(c = $:) ifTrue: [ws nextPut: $ ] ifFalse: [ws nextPut: c].
		ant := c].
	^ ws contents! !


"======================== cada objeto diz quem é ========================"!

!Object class methodsFor: '*Imperium-Helper'!
quemSou
	"O que esta classe é, para que serve e como se chega nela (ficha do Imperium Helper)."
	^ ImperiumHelper oQueE: self! !

!Object methodsFor: '*Imperium-Helper'!
quemSou
	"O que este objeto é e para que serve: a ficha da classe dele, pelo Imperium Helper."
	^ ImperiumHelper oQueE: self class! !
