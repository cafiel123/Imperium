'Imperium-Cascata: cascata de revisão (ImperiumCascata, ImperiumCascataPlano): mapa fonte -> derivado -> gerador -> conferência, no mesmo mapa e no mesmo estado.json do cascata.py. Requer Imperium-Cascata-Apoio. 27/12/2026.'!

Object subclass: #ImperiumCascata
	instanceVariableNames: 'mapa trocas estadoEm so todos relatorioEm saidaEm rodada permiteAcervo vars est ctx prot recursos copiadas feitos resultados plano simulando'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cascata'!

Object subclass: #ImperiumCascataPlano
	instanceVariableNames: 'cascata fontes ordem regerar motivo status derivados aVerificar'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cascata'!

!ImperiumCascata commentStamp: 'W25 27/Dec/2026' prior: 0!
Cascata de revisão: o mapa (JSON) diz de que fontes depende cada documento, quem o gera e como se confere. (ImperiumCascata mapa: 'exemplo') var: 'REV' valor: '03'; plano. Também valida, simula, executa, registraBase, resumo. Opções: estado: so: todos relatorio: saidaEm: rodada: permiteAcervo. ImperiumCascata mapas; ImperiumCascata cmd: 'plano --mapa exemplo' aceita a linha do cascata.py e devolve o mesmo texto. As fontes só são lidas; cada saída é cópia nova ' - À VERIFICAR'; caminho protegido do mapa nunca é gravado; passo de agente só roda com permiteAcervo.!

!ImperiumCascataPlano commentStamp: 'W25 27/Dec/2026' prior: 0!
O que mudou e o que regerar, em ordem: fontes (id -> dados) ordem regerar motivo: situacaoDe: texto resumo. Feito pela ImperiumCascata; não grava nada.!

!ImperiumCascata class methodsFor: 'constantes'!
excluirPadrao
	"Pastas que a fonte do mapa pula quando o mapa não diz 'excluir': as da variável de ambiente IMPERIUM_CASCATA_EXCLUIR (separadas por ;); sem ela, só SUPERADO"
	| v |
	v := ImperiumWin32 variavel: 'IMPERIUM_CASCATA_EXCLUIR'.
	(v isNil or: [(ImperiumEstado apara: v) isEmpty]) ifTrue: [^#('SUPERADO')].
	^((v findTokens: ';') collect: [:x | ImperiumEstado apara: x]) asArray reject: [:x | x isEmpty]! !

!ImperiumCascata class methodsFor: 'constantes'!
pastaDosMapas
	"Onde ficam os mapas por nome: a pasta mapas na primeira pasta de IMPERIUM_SCRIPTS que a tem; sem a variável, %LOCALAPPDATA%\imperium_trabalho\cascata\mapas"
	^(ImperiumWin32 arquivoDosScripts: 'mapas') ifNil: [self pastaDoEstado , '\mapas']! !

!ImperiumCascata class methodsFor: 'constantes'!
pastaDoEstado
	"IMPERIUM_CASCATA_ESTADO; sem ela, %LOCALAPPDATA%\imperium_trabalho\cascata"
	^(ImperiumWin32 variavel: 'IMPERIUM_CASCATA_ESTADO') ifNil: [(ImperiumWin32 variavel: 'LOCALAPPDATA') , '\imperium_trabalho\cascata']! !

!ImperiumCascata class methodsFor: 'constantes'!
sufixo
	^' - À VERIFICAR'! !

!ImperiumCascata class methodsFor: 'criar'!
mapa: umNome
	"Nome de um mapa da pasta dos mapas ('exemplo') ou caminho completo de um .json"
	^self new setMapa: umNome! !

!ImperiumCascata class methodsFor: 'criar'!
arquivoDoMapa: umNome
	| p |
	p := (umNome includes: $\) | (umNome includes: $/)
		ifTrue: [ImperiumEstado completo: umNome]
		ifFalse: [self pastaDosMapas , '\' , umNome , ((umNome endsWith: '.json') ifTrue: [''] ifFalse: ['.json'])].
	((ImperiumCaminho existe: p) and: [(ImperiumCaminho ehPasta: p) not]) ifFalse: [
		^ImperiumErro signal: 'mapa não encontrado: ' , umNome , ' (mapas em ' , self pastaDosMapas , ')'].
	^p! !

!ImperiumCascata class methodsFor: 'mostrar'!
mapas
	"Texto do cascata.py mapas: nome, título e caminho de cada um"
	| cs |
	cs := ImperiumNome ordena: (ImperiumCuringa caminhos: self pastaDosMapas , '\*.json') por: [:c | c].
	^ImperiumTexto junta: (cs collect: [:c | | m |
		m := ImperiumEstado le: c.
		(ImperiumNome completa: (m at: 'nome') ate: 22) , ' ' , (m at: 'titulo' ifAbsent: ['']) , (String with: Character lf) , (String new: 23 withAll: Character space) , c])! !

!ImperiumCascata class methodsFor: 'linha de comando'!
cmd: linhaOuArgumentos
	"A linha do cascata.py ('plano --mapa exemplo --var REV=03') ou o Array dos argumentos -> o texto que ele imprimiria. Erro é ImperiumErro com a mesma mensagem"
	| args c r d x |
	args := linhaOuArgumentos isString ifTrue: [ImperiumCaixa separa: linhaOuArgumentos] ifFalse: [linhaOuArgumentos asArray].
	args isEmpty ifTrue: [^self ajuda].
	c := args first.
	(#('mapas' 'validar' 'plano' 'executar' 'registrar-base' 'resumo') includes: c) ifFalse: [^ImperiumErro signal: 'comando desconhecido: ' , c , '. ' , self ajuda].
	r := ImperiumCaixa opcoes: args allButFirst aceitas: (self opcoesDe: c).
	r first isEmpty ifFalse: [^ImperiumErro signal: c , ': argumento sobrando: ' , r first first].
	c = 'mapas' ifTrue: [^self mapas].
	d := r second.
	(d includesKey: '--mapa') ifFalse: [^ImperiumErro signal: c , ': falta --mapa'].
	x := self mapa: (d at: '--mapa').
	(d at: '--var' ifAbsent: [#()]) do: [:v | x var: v].
	#(('--estado' estado:) ('--so' so:) ('--relatorio' relatorio:) ('--saida-em' saidaEm:) ('--rodada' rodada:)) do: [:p |
		(ImperiumEstado cheio: (d at: p first ifAbsent: [nil])) ifTrue: [x perform: p second with: (d at: p first)]].
	(d includesKey: '--todos') ifTrue: [x todos].
	(d includesKey: '--permitir-acervo') ifTrue: [x permiteAcervo].
	c = 'validar' ifTrue: [^x valida].
	c = 'plano' ifTrue: [^x plano].
	c = 'resumo' ifTrue: [^x resumo].
	c = 'registrar-base' ifTrue: [^x registraBase].
	^(d includesKey: '--simular') ifTrue: [x simula] ifFalse: [x executa]! !

!ImperiumCascata class methodsFor: 'linha de comando'!
opcoesDe: c
	| l |
	c = 'mapas' ifTrue: [^#()].
	l := #(('--mapa' texto) ('--var' lista)).
	c = 'validar' ifTrue: [^l].
	l := l , #(('--estado' texto) ('--so' texto)).
	c = 'registrar-base' ifTrue: [^l].
	l := l , #(('--todos' liga) ('--relatorio' texto)).
	c = 'executar' ifFalse: [^l].
	^l , #(('--saida-em' texto) ('--rodada' texto) ('--simular' liga) ('--permitir-acervo' liga))! !

!ImperiumCascata class methodsFor: 'linha de comando'!
ajuda
	^'ImperiumCascata cmd: ''<comando> --mapa <nome|C:\...\mapa.json> [--var NOME=valor]...''; comandos: mapas, validar, plano, resumo, executar, registrar-base'! !

!ImperiumCascata methodsFor: 'initialization'!
setMapa: umNome
	| p |
	p := self class arquivoDoMapa: umNome.
	mapa := ImperiumEstado le: p.
	mapa at: '_arquivo' put: p.
	trocas := OrderedCollection new.
	todos := false. permiteAcervo := false! !

!ImperiumCascata methodsFor: 'opcoes'!
var: nomeIgualValor
	"'REV=03'"
	| i |
	i := nomeIgualValor indexOf: $= ifAbsent: [^ImperiumErro signal: '--var sem ''='': ' , nomeIgualValor].
	self var: (nomeIgualValor copyFrom: 1 to: i - 1) valor: (nomeIgualValor copyFrom: i + 1 to: nomeIgualValor size)! !

!ImperiumCascata methodsFor: 'opcoes'!
var: nome valor: valor
	trocas add: (ImperiumEstado apara: nome) -> valor asString.
	vars := nil! !

!ImperiumCascata methodsFor: 'opcoes'!
estado: umCaminho
	"outro estado.json (o padrão é %LOCALAPPDATA%\imperium_trabalho\cascata\<mapa>\estado.json)"
	estadoEm := ImperiumEstado completo: umCaminho! !

!ImperiumCascata methodsFor: 'opcoes'!
so: ids
	"só estes derivados: 'a,b' ou #('a' 'b')"
	| l i resto |
	ids isString ifFalse: [so := ids asArray. ^self].
	l := OrderedCollection new.
	resto := ids.
	[(i := resto indexOf: $, ifAbsent: [0]) > 0] whileTrue: [l add: (resto copyFrom: 1 to: i - 1). resto := resto copyFrom: i + 1 to: resto size].
	l add: resto.
	so := l asArray! !

!ImperiumCascata methodsFor: 'opcoes'!
todos
	"regerar tudo, mesmo o que está em dia"
	todos := true! !

!ImperiumCascata methodsFor: 'opcoes'!
relatorio: umCaminho
	"grava também o texto do plano ou da simulação neste arquivo"
	relatorioEm := ImperiumEstado completo: umCaminho! !

!ImperiumCascata methodsFor: 'opcoes'!
saidaEm: umaPasta
	"grava as saídas nesta pasta, e não na do mapa"
	saidaEm := ImperiumEstado completo: umaPasta! !

!ImperiumCascata methodsFor: 'opcoes'!
rodada: umaPasta
	"pasta das cópias, dos logs e do relatório (o padrão é <estado>\<mapa>\<data e hora>)"
	rodada := ImperiumEstado completo: umaPasta! !

!ImperiumCascata methodsFor: 'opcoes'!
permiteAcervo
	"Libera passo de agente, que grava no acervo ou no banco: só com autorização explícita"
	permiteAcervo := true! !

!ImperiumCascata methodsFor: 'acesso'!
nome
	^mapa at: 'nome'! !

!ImperiumCascata methodsFor: 'acesso'!
dado
	"o mapa lido"
	^mapa! !

!ImperiumCascata methodsFor: 'acesso'!
derivados
	^mapa at: 'derivados' ifAbsent: [#()]! !

!ImperiumCascata methodsFor: 'acesso'!
fontes
	^mapa at: 'fontes' ifAbsent: [#()]! !

!ImperiumCascata methodsFor: 'acesso'!
resultados
	"da última execução ou simulação: Array de dicionários (id, saida, passos, conferencia, manual, resultado)"
	^resultados! !

!ImperiumCascata methodsFor: 'acesso'!
caminhoDoEstado
	^estadoEm ifNil: [self class pastaDoEstado , '\' , self nome , '\estado.json']! !

!ImperiumCascata methodsFor: 'variaveis'!
variaveis
	"nome -> valor, com {OUTRAS} variáveis já trocadas"
	| hoje mudou |
	vars ifNotNil: [^vars].
	vars := OrderedDictionary new.
	hoje := Date today.
	vars at: 'HOJE' put: (self junta: hoje com: '-'); at: 'HOJE_BR' put: (self junta: hoje com: '/');
		at: 'HOJE_ISO' put: hoje yearNumber printString , '-' , (ImperiumTexto dois: hoje monthIndex) , '-' , (ImperiumTexto dois: hoje dayOfMonth).
	(mapa at: 'variaveis' ifAbsent: [OrderedDictionary new]) keysAndValuesDo: [:k :v |
		(k beginsWith: '_') ifFalse: [vars at: k put: (self t: v)]].
	trocas do: [:p | vars at: p key put: p value].
	mudou := true.
	1 to: 12 do: [:volta |
		mudou ifTrue: [
			mudou := false.
			vars keys do: [:k | | n |
				n := self troca: (vars at: k) maiusculas: true por: [:x :original | vars at: x ifAbsent: [original]].
				n = (vars at: k) ifFalse: [vars at: k put: n. mudou := true]]]].
	^vars! !

!ImperiumCascata methodsFor: 'private'!
junta: umaData com: sinal
	^(ImperiumTexto dois: umaData dayOfMonth) , sinal , (ImperiumTexto dois: umaData monthIndex) , sinal , umaData yearNumber printString! !

!ImperiumCascata methodsFor: 'private'!
t: x
	"valor do mapa como texto, escrito como o Python escreve"
	x isNil ifTrue: [^'None'].
	x == true ifTrue: [^'True'].
	x == false ifTrue: [^'False'].
	^x asString! !

!ImperiumCascata methodsFor: 'private'!
troca: s maiusculas: sim por: umBloco
	"Troca {NOME} (ou {nome}); o que não tem essa forma fica como está. O bloco recebe o nome e o trecho original"
	| ws pos i j |
	(s includes: ${) ifFalse: [^s].
	ws := WriteStream on: String new.
	pos := 1.
	[pos <= s size and: [(i := s indexOf: ${ startingAt: pos ifAbsent: [0]) > 0]] whileTrue: [
		ws nextPutAll: (s copyFrom: pos to: i - 1).
		j := i + 1.
		[j <= s size and: [self letra: (s at: j) maiuscula: sim primeira: j = (i + 1)]] whileTrue: [j := j + 1].
		(j > (i + 1) and: [j <= s size and: [(s at: j) = $}]])
			ifTrue: [ws nextPutAll: (umBloco value: (s copyFrom: i + 1 to: j - 1) value: (s copyFrom: i to: j)). pos := j + 1]
			ifFalse: [ws nextPut: ${. pos := i + 1]].
	pos <= s size ifTrue: [ws nextPutAll: (s copyFrom: pos to: s size)].
	^ws contents! !

!ImperiumCascata methodsFor: 'private'!
letra: c maiuscula: sim primeira: inicio
	| n |
	n := c codePoint.
	(sim ifTrue: [n between: 65 and: 90] ifFalse: [n between: 97 and: 122]) ifTrue: [^true].
	^inicio not and: [n = 95 or: [n between: 48 and: 57]]! !

!ImperiumCascata methodsFor: 'variaveis'!
sv: s
	"Troca {VARIAVEL}; sem valor é erro. nil fica nil"
	| faltam v |
	s isNil ifTrue: [^nil].
	v := self variaveis.
	faltam := Set new.
	self troca: s maiusculas: true por: [:x :original | (v includesKey: x) ifFalse: [faltam add: x]. ''].
	faltam isEmpty ifFalse: [
		^ImperiumErro signal: 'variável sem valor: ' , (ImperiumEstado junta: (ImperiumNome ordena: faltam por: [:x | x]) com: ', ') , ' em ''' , s , ''' (use --var NOME=valor)'].
	^self troca: s maiusculas: true por: [:x :original | v at: x]! !

!ImperiumCascata methodsFor: 'private'!
srt: s com: c
	"Troca {placeholder} de execução: {saida}, {rodada}, {<fonte>}, {<fonte>_copia}, {<derivado>}"
	^self troca: s maiusculas: false por: [:x :original |
		c at: x ifAbsent: [ImperiumErro signal: 'placeholder sem valor: {' , x , '} em ''' , s , '''']]! !

!ImperiumCascata methodsFor: 'mapa'!
situacaoDe: d
	"A situação do gerador; com passos de situações diferentes, a pior"
	| g sits |
	g := d at: 'gerador' ifAbsent: [OrderedDictionary new].
	(ImperiumEstado cheio: (g at: 'situacao' ifAbsent: [nil])) ifTrue: [^g at: 'situacao'].
	sits := (g at: 'passos' ifAbsent: [#()]) collect: [:p | p at: 'situacao' ifAbsent: ['pronto']].
	^#('a_generalizar' 'manual' 'skill' 'agente' 'pronto') detect: [:s | sits includes: s] ifNone: ['a_generalizar']! !

!ImperiumCascata methodsFor: 'mapa'!
ordem
	"ids dos derivados na ordem em que têm de ser regerados"
	| ids dep feito |
	ids := self derivados collect: [:d | d at: 'id'].
	dep := Dictionary new.
	self derivados do: [:d | dep at: (d at: 'id') put: ((d at: 'depende_de' ifAbsent: [#()]) select: [:x | ids includes: x])].
	feito := OrderedCollection new.
	[feito size < ids size] whileTrue: [ | prontos |
		prontos := ids select: [:i | (feito includes: i) not and: [(dep at: i) allSatisfy: [:x | feito includes: x]]].
		prontos isEmpty ifTrue: [
			^ImperiumErro signal: 'ciclo nas dependências: ' , (ImperiumEstado junta: (ids reject: [:i | feito includes: i]) com: ', ')].
		feito addAll: prontos].
	^feito asArray! !

!ImperiumCascata methodsFor: 'mapa'!
achaFonte: f
	"{caminho ou nil. nota ou nil}. Com curinga: a maior revisão pela chave_regex ou, sem ela, o mais recente"
	| padrao excl cands rx chaves |
	padrao := self sv: (f at: 'caminho').
	(ImperiumCuringa tem: padrao) ifFalse: [
		^((ImperiumCaminho existe: padrao) and: [(ImperiumCaminho ehPasta: padrao) not]) ifTrue: [{padrao. nil}] ifFalse: [{nil. 'não existe: ' , padrao}]].
	excl := (f at: 'excluir' ifAbsent: [self class excluirPadrao]) collect: [:e | ImperiumNome minusculas: e].
	cands := (ImperiumCuringa caminhos: padrao) select: [:c | | pasta |
		pasta := ImperiumNome minusculas: (ImperiumCaminho pastaDe: c).
		(ImperiumCaminho ehPasta: c) not and: [((ImperiumCaminho nome: c) beginsWith: '~$') not and: [excl noneSatisfy: [:e | pasta includesSubString: e]]]].
	cands isEmpty ifTrue: [^{nil. 'nenhum arquivo casa com ' , padrao}].
	rx := (ImperiumEstado cheio: (f at: 'chave_regex' ifAbsent: [nil])) ifTrue: [ImperiumCascataRegex com: (f at: 'chave_regex')] ifFalse: [nil].
	chaves := cands collect: [:c | {self chaveDe: c com: rx. (ImperiumItem em: c) quando. c}].
	chaves sort: [:a :b | self chave: a antes: b].
	^{chaves last third. cands size > 1 ifTrue: ['escolhido entre ' , cands size printString] ifFalse: [nil]}! !

!ImperiumCascata methodsFor: 'private'!
chaveDe: umCaminho com: rx
	| g |
	rx isNil ifTrue: [^#()].
	g := rx grupos: (ImperiumCaminho nome: umCaminho).
	g isNil ifTrue: [^#(-1)].
	^g collect: [:x |
		(x notNil and: [x notEmpty and: [x allSatisfy: [:c | c isDigit]]]) ifFalse: [ImperiumErro signal: 'chave_regex: o grupo não é número em ' , (ImperiumCaminho nome: umCaminho)].
		x asNumber]! !

!ImperiumCascata methodsFor: 'private'!
chave: a antes: b
	"a <= b: grupo a grupo, depois a data"
	| x y |
	x := a first. y := b first.
	1 to: (x size min: y size) do: [:i | (x at: i) = (y at: i) ifFalse: [^(x at: i) < (y at: i)]].
	x size = y size ifFalse: [^x size < y size].
	^a second <= b second! !

!ImperiumCascata methodsFor: 'estado'!
leEstado
	| p |
	p := self caminhoDoEstado.
	^est := ((ImperiumCaminho existe: p) and: [(ImperiumCaminho ehPasta: p) not])
		ifTrue: [ImperiumEstado le: p]
		ifFalse: [OrderedDictionary new at: 'fontes' put: OrderedDictionary new; at: 'derivados' put: OrderedDictionary new; yourself]! !

!ImperiumCascata methodsFor: 'estado'!
gravaEstado
	ImperiumCaminho garantePasta: (ImperiumCaminho pastaDe: self caminhoDoEstado).
	est at: 'atualizado_em' put: ImperiumEstado agora.
	ImperiumEstado grava: est em: self caminhoDoEstado! !

!ImperiumCascata methodsFor: 'private'!
registraFontes
	plano fontes valuesDo: [:f |
		(f at: 'caminho') ifNotNil: [:c |
			(est at: 'fontes') at: (f at: 'id') put: (OrderedDictionary new
				at: 'caminho' put: c; at: 'sha256' put: (f at: 'sha256'); at: 'visto_em' put: ImperiumEstado agora; yourself)]].
	est at: 'mapa' put: self nome! !

!ImperiumCascata methodsFor: 'private'!
baseDe: d
	"A SHA de cada dependência agora: é o que diz, depois, se algo mudou"
	| b |
	b := OrderedDictionary new.
	(d at: 'depende_de' ifAbsent: [#()]) do: [:x |
		b at: x put: ((plano fontes includesKey: x)
			ifTrue: [(plano fontes at: x) at: 'sha256']
			ifFalse: [((est at: 'derivados') at: x ifAbsent: [OrderedDictionary new]) at: 'sha256' ifAbsent: [nil]])].
	^b! !

!ImperiumCascata methodsFor: 'plano'!
calcula
	"ImperiumCascataPlano com o que há no disco agora"
	^self calculaSo: so todos: todos! !

!ImperiumCascata methodsFor: 'private'!
calculaSo: filtro todos: sim
	self leEstado.
	^plano := ImperiumCascataPlano new setCascata: self estado: est so: filtro todos: sim! !

!ImperiumCascata methodsFor: 'plano'!
plano
	"Texto do cascata.py plano. Só lê"
	| t |
	t := self calcula texto: 'PLANO'.
	relatorioEm ifNotNil: [ImperiumEstado gravaTexto: t em: relatorioEm].
	^t! !

!ImperiumCascata methodsFor: 'plano'!
resumo
	"O plano em poucas linhas: fontes que não estão em dia, o que regerar em ordem e o que está travado"
	^self calcula resumo! !

!ImperiumCascata methodsFor: 'estado'!
registraBase
	"Marca os derivados como em dia com as fontes de agora, sem rodar nada (adoção do mapa). Answer o texto do cascata.py registrar-base"
	| l n |
	self calculaSo: nil todos: true.
	l := OrderedCollection new.
	n := 0.
	plano ordem do: [:i | | d |
		d := plano derivados at: i.
		((ImperiumEstado cheio: (d at: 'congelado' ifAbsent: [nil])) or: [so notNil and: [(so includes: i) not]]) ifFalse: [
			((d at: 'depende_de' ifAbsent: [#()]) anySatisfy: [:x | (plano fontes includesKey: x) and: [((plano fontes at: x) at: 'status') = 'AUSENTE']])
				ifTrue: [l add: '  ' , i , ': fonte ausente - não registrado']
				ifFalse: [l add: (self registra: i derivado: d). n := n + 1]]].
	self registraFontes.
	self gravaEstado.
	l add: n printString , ' derivado(s) marcados como em dia; estado: ' , self caminhoDoEstado.
	^ImperiumTexto junta: l! !

!ImperiumCascata methodsFor: 'private'!
registra: i derivado: d
	| saida existe |
	saida := (ImperiumEstado cheio: (d at: 'saida' ifAbsent: [nil])) ifTrue: [self sv: (d at: 'saida')] ifFalse: [nil].
	existe := saida notNil and: [ImperiumCaminho existe: saida].
	(est at: 'derivados') at: i put: (OrderedDictionary new
		at: 'saida_gerada' put: nil;
		at: 'sha256' put: ((existe and: [(ImperiumCaminho ehPasta: saida) not]) ifTrue: [ImperiumHash arquivo: saida] ifFalse: [ImperiumHash texto: 'base ' , i]);
		at: 'gerado_em' put: 'base ' , ImperiumEstado agora;
		at: 'base' put: (self baseDe: d);
		at: 'saida_existe' put: existe; yourself).
	^'  ' , i , ': em dia' , ((saida isNil or: [existe]) ifTrue: [''] ifFalse: [' (saída canônica não encontrada: ' , saida , ')'])! !

!ImperiumCascata methodsFor: 'saidas'!
verificar: saida
	"O nome ' - À VERIFICAR' que a saída terá; pasta fica como está"
	| base ext |
	base := ImperiumCaminho semExtensao: saida.
	ext := saida copyFrom: base size + 1 to: saida size.
	ext isEmpty ifTrue: [^saida].
	^ImperiumCaminho junta: (saidaEm ifNil: [ImperiumCaminho pastaDe: saida]) com: (ImperiumCaminho nome: base) , self class sufixo , ext! !

!ImperiumCascata methodsFor: 'private'!
livre: saida
	"verificar:, com (2), (3)... se já existir: nunca grava por cima"
	| alvo |
	alvo := self verificar: saida.
	^(ImperiumCaminho semExtensao: saida) size = saida size ifTrue: [alvo] ifFalse: [ImperiumCaminho livre: alvo]! !

!ImperiumCascata methodsFor: 'private'!
carregaProtegidos
	prot := OrderedCollection new.
	recursos := OrderedDictionary new.
	(mapa at: 'protegidos' ifAbsent: [#()]) do: [:p | | m |
		m := p at: 'motivo' ifAbsent: ['protegido'].
		(ImperiumEstado cheio: (p at: 'caminho' ifAbsent: [nil])) ifTrue: [prot add: (self sv: (p at: 'caminho')) -> m].
		(ImperiumEstado cheio: (p at: 'recurso' ifAbsent: [nil])) ifTrue: [recursos at: (p at: 'recurso') put: m]]! !

!ImperiumCascata methodsFor: 'private'!
protegido: umCaminho
	"nil, ou o motivo. Também através de junção (C:\dados = D:\dados, se C:\dados for junção para lá)"
	prot do: [:p | (ImperiumCaminho dentro: umCaminho de: p key) ifTrue: [^p value]].
	^nil! !

!ImperiumCascata methodsFor: 'executar'!
simula
	"O que a execução faria, com cada comando já resolvido. Não cria nem grava nada (só o relatorio:, se pedido)"
	^self rodaSimulando: true! !

!ImperiumCascata methodsFor: 'executar'!
executa
	"Roda os geradores prontos, em ordem, sobre cópia das fontes; confere e relata. Answer o texto do cascata.py executar"
	^self rodaSimulando: false! !

!ImperiumCascata methodsFor: 'private'!
rodaSimulando: sim
	| l rel t0 |
	simulando := sim.
	self calcula.
	self carregaProtegidos.
	(saidaEm notNil and: [(self protegido: saidaEm , '\x') notNil]) ifTrue: [
		^ImperiumErro signal: '--saida-em dentro de caminho protegido: ' , (self protegido: saidaEm , '\x')].
	l := OrderedCollection with: (plano texto: (sim ifTrue: ['SIMULAÇÃO'] ifFalse: ['EXECUÇÃO'])) with: ''.
	self preparaContexto.
	resultados := OrderedCollection new. feitos := OrderedCollection new. copiadas := OrderedCollection new.
	t0 := Time millisecondClockValue.
	plano regerar do: [:i | resultados add: (self trata: (plano derivados at: i))].
	sim ifFalse: [self registraFontes. self gravaEstado].
	rel := self relatorioEm: (ImperiumEstado relogioFixado ifTrue: [0] ifFalse: [Time millisecondClockValue - t0 / 1000]).
	l add: rel.
	sim
		ifTrue: [relatorioEm ifNotNil: [
			ImperiumEstado gravaTexto: rel em: relatorioEm.
			l add: ''; add: '(relatório da simulação: ' , relatorioEm , ')']]
		ifFalse: [ | p |
			p := ImperiumCaminho junta: self pastaDaRodada com: 'RELATORIO_CASCATA.md'.
			ImperiumEstado gravaTexto: rel em: p.
			ImperiumEstado poe: (ImperiumEstado bytesDe: (OrderedDictionary new
				at: 'mapa' put: self nome; at: 'rodada' put: self pastaDaRodada; at: 'resultados' put: resultados asArray; yourself))
				em: (ImperiumCaminho junta: self pastaDaRodada com: 'resultado.json').
			l add: ''; add: '(relatório: ' , p , ')'].
	^ImperiumTexto junta: l! !

!ImperiumCascata methodsFor: 'private'!
pastaDaRodada
	^ctx at: 'rodada'! !

!ImperiumCascata methodsFor: 'private'!
preparaContexto
	| pasta agora |
	agora := DateAndTime now.
	pasta := rodada ifNil: [
		self class pastaDoEstado , '\' , self nome , '\' , agora yearNumber printString , '-' , (ImperiumTexto dois: agora monthIndex) , '-' , (ImperiumTexto dois: agora dayOfMonth) ,
			'_' , (ImperiumTexto dois: agora hour) , 'h' , (ImperiumTexto dois: agora minute)].
	simulando ifFalse: [ImperiumCaminho garantePasta: pasta , '\copias'].
	ctx := Dictionary new.
	ctx at: 'rodada' put: pasta.
	plano fontes valuesDo: [:f |
		(f at: 'caminho') ifNotNil: [:c |
			ctx at: (f at: 'id') put: c; at: (f at: 'id') , '_copia' put: pasta , '\copias\' , (ImperiumCaminho nome: c)]].
	self derivados do: [:d | (ImperiumEstado cheio: (d at: 'saida' ifAbsent: [nil])) ifTrue: [ctx at: (d at: 'id') put: (self sv: (d at: 'saida'))]]! !

!ImperiumCascata methodsFor: 'private'!
trata: d
	"Um derivado: guarda, roda os passos que pode, confere. Answer o registro do resultado"
	| i r ruins saida motivo passos n c inicio certo |
	i := d at: 'id'.
	r := OrderedDictionary new.
	r at: 'id' put: i; at: 'nome' put: (d at: 'nome' ifAbsent: [i]); at: 'situacao' put: (self situacaoDe: d); at: 'passos' put: #();
		at: 'conferencia' put: #(); at: 'saida' put: nil.
	ruins := (d at: 'depende_de' ifAbsent: [#()]) select: [:x | (plano regerar includes: x) and: [(feitos includes: x) not]].
	ruins isEmpty ifFalse: [^r at: 'resultado' put: 'AGUARDA ' , (ImperiumEstado junta: ruins com: ', ') , ' (não regerado nesta rodada)'; yourself].
	(recursos includesKey: (d at: 'recurso' ifAbsent: [nil])) ifTrue: [
		^r at: 'resultado' put: 'PROTEGIDO: ' , (recursos at: (d at: 'recurso')); yourself].
	saida := nil.
	(ImperiumEstado cheio: (d at: 'saida' ifAbsent: [nil])) ifTrue: [
		saida := self sv: (d at: 'saida').
		saida := simulando ifTrue: [self verificar: saida] ifFalse: [self livre: (ImperiumEstado completo: saida)]].
	(saida notNil and: [(ImperiumCaminho extensao: saida) notEmpty and: [(motivo := self protegido: saida) notNil]]) ifTrue: [
		^r at: 'resultado' put: 'PROTEGIDO: ' , motivo , ' (use --saida-em para gravar em outra pasta)'; yourself].
	r at: 'saida' put: saida.
	c := self contextoPara: saida.
	passos := (d at: 'gerador' ifAbsent: [OrderedDictionary new]) at: 'passos' ifAbsent: [#()].
	n := self quantosRodam: passos de: d.
	inicio := ImperiumEstado momento.
	(saida notNil and: [n > 0 and: [simulando not]]) ifTrue: [
		ImperiumCaminho garantePasta: ((ImperiumCaminho extensao: saida) isEmpty ifTrue: [saida] ifFalse: [ImperiumCaminho pastaDe: saida])].
	certo := self rodaPassos: (passos copyFrom: 1 to: n) de: d em: r com: c.
	r at: 'manual' put: (self manuais: passos depoisDe: n certo: certo de: d).
	simulando ifTrue: [^self conclui: r simulados: n de: i].
	certo ifFalse: [^r at: 'resultado' put: 'FALHOU (ver o log do passo)'; yourself].
	n = 0 ifTrue: [^r at: 'resultado' put: 'PASSO MANUAL'; yourself].
	(r at: 'manual') isEmpty ifFalse: [
		^r at: 'resultado' put: 'PARCIAL: ' , n printString , ' passo(s) rodado(s); continuar à mão'; yourself].
	^self confere: d em: r com: c desde: inicio! !

!ImperiumCascata methodsFor: 'private'!
contextoPara: saida
	"O contexto da rodada mais {saida} {saida_dir} {saida_pdf} e a saída nova do que já foi regerado"
	| c |
	c := ctx copy.
	c at: 'saida' put: (saida ifNil: ['']);
		at: 'saida_dir' put: (saida isNil ifTrue: [self pastaDaRodada] ifFalse: [ImperiumCaminho pastaDe: saida]);
		at: 'saida_pdf' put: (saida isNil ifTrue: [''] ifFalse: [(ImperiumCaminho semExtensao: saida) , '.pdf']).
	resultados do: [:r | ((feitos includes: (r at: 'id')) and: [(r at: 'saida') notNil]) ifTrue: [c at: (r at: 'id') put: (r at: 'saida')]].
	^c! !

!ImperiumCascata methodsFor: 'private'!
situacaoDoPasso: p de: d
	^p at: 'situacao' ifAbsent: [(d at: 'gerador') at: 'situacao' ifAbsent: ['pronto']]! !

!ImperiumCascata methodsFor: 'private'!
quantosRodam: passos de: d
	"Em sequência, até o primeiro passo que não pode rodar sozinho. Passo de agente grava no acervo: só com permiteAcervo"
	| n |
	n := 0.
	passos do: [:p | | sit toca |
		sit := self situacaoDoPasso: p de: d.
		toca := ImperiumEstado cheio: (p at: 'toca_acervo' ifAbsent: [sit = 'agente']).
		((#('pronto' 'agente') includes: sit) and: [(ImperiumEstado cheio: (p at: 'comando' ifAbsent: [nil])) and: [toca not or: [permiteAcervo]]]) ifFalse: [^n].
		n := n + 1].
	^n! !

!ImperiumCascata methodsFor: 'private'!
rodaPassos: passos de: d em: r com: c
	"true se todos deram certo"
	passos withIndexDo: [:p :k | | cmd reg |
		self copiaFontesDe: d.
		cmd := (p at: 'comando') collect: [:x | self srt: (self sv: x) com: c].
		reg := OrderedDictionary new.
		reg at: 'passo' put: k; at: 'descricao' put: (p at: 'descricao' ifAbsent: ['']); at: 'comando' put: cmd.
		r at: 'passos' put: (r at: 'passos') , {reg}.
		simulando
			ifTrue: [reg at: 'descricao' put: (self sv: (reg at: 'descricao')); at: 'resultado' put: 'simulado']
			ifFalse: [(self roda: cmd passo: p numero: k de: (d at: 'id') em: reg) ifFalse: [^false]]].
	^true! !

!ImperiumCascata methodsFor: 'private'!
copiaFontesDe: d
	"Cada fonte é copiada uma vez por rodada; os geradores trabalham na cópia"
	simulando ifTrue: [^self].
	(d at: 'depende_de' ifAbsent: [#()]) do: [:x |
		((plano fontes includesKey: x) and: [(copiadas includes: x) not and: [((plano fontes at: x) at: 'caminho') notNil]]) ifTrue: [
			ImperiumEstado copia: ((plano fontes at: x) at: 'caminho') para: (ctx at: x , '_copia').
			copiadas add: x]]! !

!ImperiumCascata methodsFor: 'private'!
processo: cmd limite: s
	^(ImperiumProcesso programa: cmd first argumentos: cmd allButFirst) ambiente: (Dictionary new at: 'PYTHONIOENCODING' put: 'utf-8'; yourself);
		limite: s; maximoDeBytes: 16777216; executa! !

!ImperiumCascata methodsFor: 'private'!
roda: cmd passo: p numero: k de: i em: reg
	| z log s |
	s := p at: 'timeout' ifAbsent: [3600].
	z := self processo: cmd limite: s.
	z falha ifNotNil: [reg at: 'erro' put: z falha. ^false].
	z tempoEsgotado ifTrue: [reg at: 'erro' put: 'passou do limite de ' , s printString , ' s e foi encerrado'. ^false].
	log := self pastaDaRodada , '\' , i , '_passo' , k printString , '.log'.
	ImperiumEstado gravaTexto: '$ ' , (ImperiumEstado listaPython: cmd) , (String with: Character lf with: Character lf) , z saida , (String with: Character lf) ,
		'--- stderr ---' , (String with: Character lf) , z erro em: log.
	reg at: 'codigo' put: z codigo; at: 'log' put: log.
	^z codigo = 0! !

!ImperiumCascata methodsFor: 'private'!
listaDe: x
	"referencia do mapa: nada, um caminho ou uma lista"
	(ImperiumEstado cheio: x) ifFalse: [^#()].
	^x isString ifTrue: [{x}] ifFalse: [x]! !

!ImperiumCascata methodsFor: 'private'!
manuais: passos depoisDe: n certo: certo de: d
	| g k |
	passos isEmpty ifTrue: [
		g := d at: 'gerador' ifAbsent: [OrderedDictionary new].
		^{self manual: 1 descricao: (g at: 'descricao' ifAbsent: [d at: 'nome' ifAbsent: [d at: 'id']]) situacao: (self situacaoDe: d) dados: g}].
	certo ifFalse: [^#()].
	k := n.
	^(passos copyFrom: n + 1 to: passos size) collect: [:p |
		k := k + 1.
		self manual: k descricao: (self sv: (p at: 'descricao' ifAbsent: [''])) situacao: (p at: 'situacao' ifAbsent: [self situacaoDe: d]) dados: p]! !

!ImperiumCascata methodsFor: 'private'!
manual: k descricao: t situacao: s dados: p
	^OrderedDictionary new
		at: 'passo' put: k; at: 'descricao' put: t; at: 'situacao' put: s;
		at: 'referencia' put: ((self listaDe: (p at: 'referencia' ifAbsent: [nil])) collect: [:x | self sv: x]);
		at: 'como_generalizar' put: (p at: 'como_generalizar' ifAbsent: ['']); yourself! !

!ImperiumCascata methodsFor: 'private'!
conclui: r simulados: n de: i
	| t m |
	m := r at: 'manual'.
	t := n > 0
		ifTrue: ['SIMULADO: rodaria ' , n printString , ' passo(s)' , (m isEmpty ifTrue: [''] ifFalse: ['; depois ' , m size printString , ' passo(s) à mão'])]
		ifFalse: ['PASSO MANUAL'].
	((m anySatisfy: [:x | (x at: 'situacao') = 'agente']) and: [permiteAcervo not]) ifTrue: [
		t := t , ' (passo de agente grava no acervo: só com --permitir-acervo, com autorização explícita)'].
	(n > 0 and: [m isEmpty]) ifTrue: [feitos add: i].
	^r at: 'resultado' put: t; yourself! !

!ImperiumCascata methodsFor: 'conferir'!
confere: d em: r com: c desde: inicio
	"Roda as conferências do mapa; só o que passa em todas vira base nova no estado"
	| certo saida i |
	i := d at: 'id'.
	r at: 'conferencia' put: ((d at: 'conferencia' ifAbsent: [#()]) collect: [:k | | x |
		x := self conferencia: k com: c desde: inicio.
		OrderedDictionary new at: 'tipo' put: (k at: 'tipo'); at: 'ok' put: x first; at: 'msg' put: x second; yourself]).
	certo := (r at: 'conferencia') allSatisfy: [:x | x at: 'ok'].
	r at: 'resultado' put: (certo ifTrue: ['REGERADO E CONFERIDO'] ifFalse: ['REGERADO, CONFERÊNCIA FALHOU']).
	certo ifFalse: [^r].
	feitos add: i.
	saida := r at: 'saida'.
	(est at: 'derivados') at: i put: (OrderedDictionary new
		at: 'saida_gerada' put: saida;
		at: 'sha256' put: ((saida notNil and: [(ImperiumCaminho existe: saida) and: [(ImperiumCaminho ehPasta: saida) not]])
			ifTrue: [ImperiumHash arquivo: saida] ifFalse: [ImperiumHash texto: ImperiumEstado agora , i]);
		at: 'gerado_em' put: ImperiumEstado agora; at: 'base' put: (self baseDe: d); yourself).
	^r! !

!ImperiumCascata methodsFor: 'conferir'!
conferencia: k com: c desde: inicio
	"{passou. mensagem}"
	| t alvo |
	t := k at: 'tipo'.
	alvo := self srt: (self sv: (k at: 'caminho' ifAbsent: ['{saida}'])) com: c.
	^[t = 'existe' ifTrue: [self confereExiste: alvo] ifFalse: [
	  t = 'abre' ifTrue: [self confereAbre: alvo] ifFalse: [
	  t = 'paginas_pdf' ifTrue: [self conferePaginas: alvo regra: k] ifFalse: [
	  t = 'sem_termos' ifTrue: [self confereTermos: alvo termos: (k at: 'termos')] ifFalse: [
	  t = 'comando' ifTrue: [self confereComando: ((k at: 'comando') collect: [:x | self srt: (self sv: x) com: c]) limite: (k at: 'timeout' ifAbsent: [900])] ifFalse: [
	  t = 'novo_glob' ifTrue: [self confereNovo: (self sv: (k at: 'padrao')) desde: inicio] ifFalse: [
	  {false. 'tipo de conferência desconhecido: ' , t}]]]]]]]
		on: Error do: [:e | e return: {false. t , ': erro ' , (e messageText ifNil: [e description])}]! !

!ImperiumCascata methodsFor: 'conferir'!
confereExiste: alvo
	| i |
	i := (ImperiumCaminho existe: alvo) ifTrue: [ImperiumItem em: alvo] ifFalse: [nil].
	^(i notNil and: [i ehPasta not and: [i tamanho > 0]]) ifTrue: [{true. 'existe: ' , alvo}] ifFalse: [{false. 'não existe ou vazio: ' , alvo}]! !

!ImperiumCascata methodsFor: 'conferir'!
confereAbre: alvo
	^(ImperiumCascataConteudo abre: alvo)
		ifTrue: [{true. 'abre (' , (ImperiumCaminho extensao: alvo) , '): ' , (ImperiumCaminho nome: alvo)}]
		ifFalse: [{false. 'não abre: ' , alvo}]! !

!ImperiumCascata methodsFor: 'conferir'!
conferePaginas: alvo regra: k
	| n regras |
	n := ImperiumCascataConteudo paginas: alvo.
	regras := OrderedCollection new.
	k keysAndValuesDo: [:x :v | (#('min' 'max' 'igual') includes: x) ifTrue: [regras add: x , ' ' , (self t: v)]].
	^{n >= (k at: 'min' ifAbsent: [0]) and: [n <= (k at: 'max' ifAbsent: [1000000]) and: [n = (k at: 'igual' ifAbsent: [n])]].
		n printString , ' páginas (esperado ' , (ImperiumEstado junta: regras com: ', ') , ')'}! !

!ImperiumCascata methodsFor: 'conferir'!
confereTermos: alvo termos: termos
	| achados |
	achados := ImperiumCascataConteudo termos: termos em: alvo.
	^achados isEmpty ifTrue: [{true. 'sem termos proibidos'}] ifFalse: [{false. 'termos proibidos: ' , (ImperiumEstado junta: achados com: ', ')}]! !

!ImperiumCascata methodsFor: 'conferir'!
confereComando: cmd limite: s
	| z t |
	z := self processo: cmd limite: s.
	z falha ifNotNil: [^{false. 'comando: erro ' , z falha}].
	z tempoEsgotado ifTrue: [^{false. 'comando: erro passou do limite de ' , s printString , ' s e foi encerrado'}].
	t := ImperiumEstado apara: z saida , z erro.
	^{z codigo = 0. 'comando código ' , z codigo printString , ': ' , (t last: (300 min: t size))}! !

!ImperiumCascata methodsFor: 'conferir'!
confereNovo: padrao desde: inicio
	"arquivo novo de agente: gravado depois do começo do derivado"
	| novos maior |
	novos := ((ImperiumCuringa caminhos: padrao) collect: [:c | ImperiumItem em: c]) select: [:i | i quando >= inicio].
	novos isEmpty ifTrue: [^{false. 'nada novo em ' , padrao}].
	maior := novos first.
	novos do: [:i | i quando > maior quando ifTrue: [maior := i]].
	^{true. 'novo: ' , maior caminho}! !

!ImperiumCascata methodsFor: 'relatorio'!
relatorioEm: segundos
	| l resolver |
	l := OrderedCollection new.
	l add: '# Cascata ' , self nome , ' - ' , (simulando ifTrue: ['simulação'] ifFalse: ['execução']) , ' - ' , ImperiumEstado agora; add: '';
		add: 'Rodada: `' , self pastaDaRodada , '`' , (simulando ifTrue: [' (não criada: simulação)'] ifFalse: ['']) , ' · estado: `' , self caminhoDoEstado , '` · ' ,
			segundos rounded printString , ' s'; add: ''.
	resultados do: [:r | self relata: r em: l].
	self congeladosEm: l.
	resolver := resultados reject: [:r | (r at: 'manual' ifAbsent: [#()]) isEmpty and: [
		((r at: 'resultado') beginsWith: 'REGERADO E CONFERIDO') or: [(r at: 'resultado') beginsWith: 'SIMULADO: rodaria']]].
	l add: '## Você precisa resolver'; add: ''.
	resolver isEmpty ifTrue: [l add: '- nada'] ifFalse: [l addAll: (resolver collect: [:r | '- ' , (r at: 'id') , ': ' , (r at: 'resultado')])].
	simulando ifFalse: [ | bons |
		bons := resultados select: [:r | (r at: 'resultado') = 'REGERADO E CONFERIDO'].
		bons isEmpty ifFalse: [
			l add: ''; add: 'Validar = abrir cada saída "À VERIFICAR", conferir e tirar o sufixo (o original não foi tocado):'.
			bons do: [:r | (r at: 'saida') ifNotNil: [:s | l add: '- `' , s , '`']]]].
	^ImperiumTexto junta: l! !

!ImperiumCascata methodsFor: 'relatorio'!
congeladosEm: l
	| ids |
	ids := plano ordem select: [:i | (plano situacaoDe: i) = 'CONGELADO'].
	ids isEmpty ifTrue: [^self].
	l add: '## Congelados (não regerados; relatar divergência)'; add: '';
		addAll: (ids collect: [:i | '- ' , i , ': ' , ((plano derivados at: i) at: 'nota' ifAbsent: [''])]); add: ''! !

!ImperiumCascata methodsFor: 'relatorio'!
relata: r em: l
	l add: '## ' , (r at: 'id') , ' - ' , (r at: 'nome'); add: '- resultado: **' , (r at: 'resultado') , '**'.
	(r at: 'saida') ifNotNil: [:s | l add: '- saída: `' , s , '`'].
	(r at: 'passos') do: [:p |
		l add: '- passo ' , (p at: 'passo') printString , ((p at: 'descricao') isEmpty ifTrue: [''] ifFalse: [' (' , (p at: 'descricao') , ')']) , ': ' ,
			(simulando
				ifTrue: [ImperiumEstado junta: ((p at: 'comando') collect: [:x | (x includes: Character space) ifTrue: ['"' , x , '"'] ifFalse: [x]]) com: ' ']
				ifFalse: ['código ' , (self t: (p at: 'codigo' ifAbsent: [p at: 'erro' ifAbsent: [nil]]))])].
	(r at: 'manual' ifAbsent: [#()]) do: [:m | | refs |
		refs := ImperiumEstado junta: ((m at: 'referencia') collect: [:x | '`' , x , '`']) com: '; '.
		l add: '- à mão, passo ' , (m at: 'passo') printString , ' [' , (m at: 'situacao') , '] ' , (m at: 'descricao') , ': referência ' ,
			(refs isEmpty ifTrue: ['-'] ifFalse: [refs]) , ((m at: 'como_generalizar') isEmpty ifTrue: [''] ifFalse: ['. A generalizar: ' , (m at: 'como_generalizar')])].
	(r at: 'conferencia') do: [:c |
		l add: '- conferência ' , (c at: 'tipo') , ': ' , ((c at: 'ok') ifTrue: ['OK'] ifFalse: ['FALHOU']) , ' - ' , (c at: 'msg')].
	l add: ''! !

!ImperiumCascata methodsFor: 'validar'!
valida
	"Texto do cascata.py validar: ids, dependências, ciclos, variáveis e arquivos citados. A última linha é VÁLIDO ou N ERRO(S)"
	| erros avisos ids ordem sits l |
	erros := OrderedCollection new. avisos := OrderedCollection new.
	ids := (self fontes collect: [:f | f at: 'id']) , (self derivados collect: [:d | d at: 'id']).
	#('nome' 'fontes' 'derivados') do: [:k | (mapa includesKey: k) ifFalse: [erros add: 'mapa sem ''' , k , '''']].
	ids asSet size = ids size ifFalse: [erros add: 'ids repetidos entre fontes e derivados'].
	self fontes do: [:f | | a | a := self achaFonte: f. a first ifNil: [avisos add: 'fonte ' , (f at: 'id') , ': ' , a second]].
	self derivados do: [:d | self valida: d ids: ids erros: erros avisos: avisos].
	ordem := [self ordem] on: ImperiumErro do: [:e | erros add: 'ERRO: ' , e messageText. e return: #()].
	sits := OrderedDictionary new.
	self derivados do: [:d | | s |
		s := (ImperiumEstado cheio: (d at: 'congelado' ifAbsent: [nil])) ifTrue: ['congelado'] ifFalse: [self situacaoDe: d].
		sits at: s put: (sits at: s ifAbsent: [#()]) , {d at: 'id'}].
	l := OrderedCollection new.
	l add: 'MAPA ' , (mapa at: 'nome' ifAbsent: ['(sem nome)']) , ': ' , self fontes size printString , ' fontes, ' , self derivados size printString , ' derivados';
		add: 'ordem: ' , (ImperiumEstado junta: ordem com: ' -> ').
	sits keysAndValuesDo: [:s :x | l add: '  ' , s , ': ' , (ImperiumEstado junta: x com: ', ')].
	avisos do: [:x | l add: '  [AVISO] ' , x].
	erros do: [:x | l add: '  [ERRO] ' , x].
	l add: (erros isEmpty ifTrue: ['VÁLIDO'] ifFalse: [erros size printString , ' ERRO(S)']).
	^ImperiumTexto junta: l! !

!ImperiumCascata methodsFor: 'private'!
valida: d ids: ids erros: erros avisos: avisos
	| i g s |
	i := d at: 'id'.
	(d at: 'depende_de' ifAbsent: [#()]) do: [:x | (ids includes: x) ifFalse: [erros add: i , ': depende de ''' , x , ''', que não existe']].
	s := self situacaoDe: d.
	(#('pronto' 'a_generalizar' 'agente' 'skill' 'manual') includes: s) ifFalse: [erros add: i , ': situação ''' , s , ''' inválida'].
	g := d at: 'gerador' ifAbsent: [OrderedDictionary new].
	g isEmpty ifTrue: [erros add: i , ': sem gerador'].
	(g at: 'passos' ifAbsent: [#()]) withIndexDo: [:p :k | self validaPasso: p de: d rotulo: i , ' passo ' , k printString erros: erros avisos: avisos].
	(self listaDe: (g at: 'referencia' ifAbsent: [nil])) do: [:t |
		(ImperiumCaminho existe: (self sv: t)) ifFalse: [avisos add: i , ': referência não encontrada: ' , (self sv: t)]].
	(d at: 'conferencia' ifAbsent: [#()]) do: [:c | | t |
		t := c at: 'tipo' ifAbsent: [nil].
		(#('existe' 'abre' 'paginas_pdf' 'sem_termos' 'comando' 'novo_glob') includes: t) ifFalse: [
			erros add: i , ': conferência ''' , (self t: t) , ''' desconhecida (use existe, abre, paginas_pdf, sem_termos, comando, novo_glob)']].
	self sv: (d at: 'saida' ifAbsent: [nil])! !

!ImperiumCascata methodsFor: 'private'!
validaPasso: p de: d rotulo: r erros: erros avisos: avisos
	| s |
	s := self situacaoDoPasso: p de: d.
	((#('pronto' 'agente') includes: s) and: [(ImperiumEstado cheio: (p at: 'comando' ifAbsent: [nil])) not]) ifTrue: [erros add: r , ': ''' , s , ''' sem comando'].
	(p at: 'comando' ifAbsent: [#()]) do: [:t |
		((self ehScript: t) and: [(self sv: t) includesSubString: ':\']) ifTrue: [ | tem c |
			tem := false.
			self troca: t maiusculas: false por: [:x :o | tem := true. o].
			c := self sv: t.
			(tem or: [(ImperiumCaminho existe: c) and: [(ImperiumCaminho ehPasta: c) not]]) ifFalse: [erros add: r , ': arquivo do comando não existe: ' , c]]].
	(self listaDe: (p at: 'referencia' ifAbsent: [nil])) do: [:t |
		(ImperiumCaminho existe: (self sv: t)) ifFalse: [avisos add: r , ': referência não encontrada: ' , (self sv: t)]]! !

!ImperiumCascata methodsFor: 'private'!
ehScript: t
	| m |
	m := t asLowercase.
	^#('.py' '.ps1' '.json' '.csx') anySatisfy: [:e | m endsWith: e]! !

!ImperiumCascata methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'ImperiumCascata '; nextPutAll: (mapa at: 'nome' ifAbsent: ['(sem nome)']); nextPutAll: ' ('; print: self fontes size;
		nextPutAll: ' fontes, '; print: self derivados size; nextPutAll: ' derivados)'! !

!ImperiumCascataPlano methodsFor: 'initialization'!
setCascata: c estado: est so: so todos: todos
	cascata := c.
	fontes := OrderedDictionary new. derivados := OrderedDictionary new.
	motivo := Dictionary new. status := OrderedDictionary new. regerar := OrderedCollection new.
	c fontes do: [:f | fontes at: (f at: 'id') put: (self situaFonte: f anterior: ((est at: 'fontes') at: (f at: 'id') ifAbsent: [nil]))].
	c derivados do: [:d | derivados at: (d at: 'id') put: d].
	ordem := c ordem.
	ordem do: [:i | status at: i put: (self situa: i estado: est so: so todos: todos)].
	aVerificar := OrderedCollection new.
	(est at: 'derivados') keysAndValuesDo: [:i :r | | g |
		g := r at: 'saida_gerada' ifAbsent: [nil].
		((ImperiumEstado cheio: g) and: [((ImperiumCaminho nome: g) includesSubString: ImperiumCascata sufixo) and: [ImperiumCaminho existe: g]]) ifTrue: [aVerificar add: {i. g}]]! !

!ImperiumCascataPlano methodsFor: 'private'!
situaFonte: f anterior: reg
	| a h s |
	a := cascata achaFonte: f.
	a first isNil
		ifTrue: [s := 'AUSENTE'. h := nil]
		ifFalse: [
			h := ImperiumHash arquivo: a first.
			s := (ImperiumEstado cheio: reg) not ifTrue: ['NOVA'] ifFalse: [
				((reg at: 'sha256' ifAbsent: [nil]) ~= h or: [(self norma: (reg at: 'caminho' ifAbsent: [''])) ~= (self norma: a first)])
					ifTrue: ['MUDOU'] ifFalse: ['EM DIA']]].
	^OrderedDictionary new
		at: 'id' put: (f at: 'id'); at: 'nome' put: (f at: 'nome' ifAbsent: [f at: 'id']); at: 'caminho' put: a first; at: 'sha256' put: h; at: 'status' put: s;
		at: 'nota' put: a second; at: 'congelado' put: (ImperiumEstado cheio: (f at: 'congelado' ifAbsent: [nil])); at: 'anterior' put: reg; yourself! !

!ImperiumCascataPlano methodsFor: 'private'!
norma: umCaminho
	^(ImperiumNome minusculas: umCaminho) copyReplaceAll: '/' with: '\'! !

!ImperiumCascataPlano methodsFor: 'private'!
situa: i estado: est so: so todos: todos
	| d reg m |
	d := derivados at: i.
	reg := (est at: 'derivados') at: i ifAbsent: [nil].
	(ImperiumEstado cheio: reg) ifFalse: [reg := nil].
	(ImperiumEstado cheio: (d at: 'congelado' ifAbsent: [nil])) ifTrue: [^'CONGELADO'].
	(so notNil and: [(so includes: i) not]) ifTrue: [^'FORA DO FILTRO'].
	m := OrderedCollection new.
	(d at: 'depende_de' ifAbsent: [#()]) do: [:x | (self motivoPor: x registro: reg estado: est) ifNotNil: [:t | m add: t]].
	(m anySatisfy: [:t | t includesSubString: 'ausente']) ifTrue: [motivo at: i put: m asArray. ^'BLOQUEADO'].
	(m notEmpty or: [todos or: [reg isNil]]) ifFalse: [^'EM DIA'].
	regerar add: i.
	motivo at: i put: (m isEmpty ifTrue: [{todos ifTrue: ['--todos'] ifFalse: ['sem registro']}] ifFalse: [m asArray]).
	^'REGERAR'! !

!ImperiumCascataPlano methodsFor: 'private'!
motivoPor: x registro: reg estado: est
	"nil, ou por que a dependência x obriga a regerar"
	| base |
	base := reg isNil ifTrue: [nil] ifFalse: [(reg at: 'base' ifAbsent: [OrderedDictionary new]) at: x ifAbsent: [nil]].
	(fontes includesKey: x) ifTrue: [
		((fontes at: x) at: 'status') = 'AUSENTE' ifTrue: [^'fonte ' , x , ' ausente'].
		(reg isNil or: [base ~= ((fontes at: x) at: 'sha256')]) ifTrue: [^'fonte ' , x , (reg isNil ifTrue: [' sem registro'] ifFalse: [' mudou'])].
		^nil].
	(derivados includesKey: x) ifFalse: [^nil].
	(regerar includes: x) ifTrue: [^'depende de ' , x , ', que será regerado'].
	(ImperiumEstado cheio: ((derivados at: x) at: 'congelado' ifAbsent: [nil])) ifTrue: [^nil].
	(reg isNil or: [base ~= (((est at: 'derivados') at: x ifAbsent: [OrderedDictionary new]) at: 'sha256' ifAbsent: [nil])]) ifTrue: [^x , ' foi regerado depois'].
	^nil! !

!ImperiumCascataPlano methodsFor: 'acesso'!
fontes
	"id -> dados (caminho sha256 status nota)"
	^fontes! !

!ImperiumCascataPlano methodsFor: 'acesso'!
derivados
	^derivados! !

!ImperiumCascataPlano methodsFor: 'acesso'!
ordem
	^ordem! !

!ImperiumCascataPlano methodsFor: 'acesso'!
regerar
	"ids a regerar, em ordem"
	^regerar! !

!ImperiumCascataPlano methodsFor: 'acesso'!
motivo: umId
	^motivo at: umId ifAbsent: [#()]! !

!ImperiumCascataPlano methodsFor: 'acesso'!
situacaoDe: umId
	"REGERAR, EM DIA, BLOQUEADO, CONGELADO ou FORA DO FILTRO"
	^status at: umId! !

!ImperiumCascataPlano methodsFor: 'acesso'!
aVerificar
	"{id. caminho} do que foi gerado e ainda tem o sufixo"
	^aVerificar! !

!ImperiumCascataPlano methodsFor: 'mostrar'!
texto: titulo
	| l mapa |
	mapa := cascata dado.
	l := OrderedCollection new.
	l add: 'CASCATA ' , cascata nome , ' - ' , titulo , ' - ' , ImperiumEstado agora; add: 'mapa: ' , (mapa at: '_arquivo').
	(ImperiumEstado cheio: (mapa at: 'aviso' ifAbsent: [nil])) ifTrue: [l add: 'AVISO DO MAPA: ' , (mapa at: 'aviso')].
	l add: ''; add: 'Fontes:'.
	fontes valuesDo: [:f | self mostraFonte: f em: l].
	l add: ''; add: 'Derivados a regerar, em ordem (' , regerar size printString , '):'.
	regerar asArray withIndexDo: [:i :n | | d k |
		d := derivados at: i.
		k := n printString.
		l add: '  ' , (k size < 2 ifTrue: [' '] ifFalse: ['']) , k , '. ' , (ImperiumNome completa: i ate: 22) , ' [' , (cascata situacaoDe: d) , ']  ' , (d at: 'nome' ifAbsent: ['']);
			add: '      motivo: ' , (ImperiumEstado junta: (self motivo: i) com: '; ').
		(ImperiumEstado cheio: (d at: 'saida' ifAbsent: [nil])) ifTrue: [l add: '      saída: ' , (cascata previstaSemPasta: (cascata sv: (d at: 'saida')))]].
	regerar isEmpty ifTrue: [l add: '  nada a regerar'].
	self mostraDemaisEm: l.
	aVerificar isEmpty ifFalse: [
		l add: ''; add: 'Gerados e ainda À VERIFICAR (validar = tirar o sufixo):'; addAll: (aVerificar collect: [:p | '  ' , p first , ': ' , p second])].
	^ImperiumTexto junta: l! !

!ImperiumCascata methodsFor: 'saidas'!
previstaSemPasta: saida
	"O nome previsto na pasta do mapa, mesmo com saidaEm: (é o que o plano mostra)"
	| guarda |
	guarda := saidaEm.
	saidaEm := nil.
	^[self verificar: saida] ensure: [saidaEm := guarda]! !

!ImperiumCascataPlano methodsFor: 'private'!
mostraFonte: f em: l
	| ant |
	ant := (f at: 'anterior') isNil ifTrue: [nil] ifFalse: [(f at: 'anterior') at: 'sha256' ifAbsent: [nil]].
	l add: '  ' , (ImperiumNome completa: (f at: 'id') ate: 16) , ' ' , (ImperiumNome completa: (f at: 'status') ate: 8) ,
		((f at: 'congelado') ifTrue: [' [CONGELADA: só leitura]'] ifFalse: ['']) ,
		(((f at: 'status') = 'MUDOU' and: [ImperiumEstado cheio: ant])
			ifTrue: [' (sha ' , (ant copyFrom: 1 to: (10 min: ant size)) , '… -> ' , ((f at: 'sha256') copyFrom: 1 to: 10) , '…)'] ifFalse: ['']);
		add: (String new: 19 withAll: Character space) , ((f at: 'caminho') ifNil: ['-']) ,
			((f at: 'nota') isNil ifTrue: [''] ifFalse: ['  (' , (f at: 'nota') , ')'])! !

!ImperiumCascataPlano methodsFor: 'private'!
mostraDemaisEm: l
	| outros |
	outros := ordem reject: [:i | (status at: i) = 'REGERAR'].
	outros isEmpty ifTrue: [^self].
	l add: ''; add: 'Demais:'.
	outros do: [:i | | s |
		s := status at: i.
		l add: '  ' , (ImperiumNome completa: i ate: 22) , ' ' , s ,
			(s = 'CONGELADO' ifTrue: [' - ' , ((derivados at: i) at: 'nota' ifAbsent: ['congelado: só relatar divergência'])] ifFalse: ['']) ,
			(s = 'BLOQUEADO' ifTrue: [' - ' , (ImperiumEstado junta: (self motivo: i) com: '; ')] ifFalse: [''])]! !

!ImperiumCascataPlano methodsFor: 'mostrar'!
resumo
	| l por |
	por := [:s | ordem select: [:i | (status at: i) = s]].
	l := OrderedCollection new.
	l add: cascata nome , ': ' , (ImperiumEstado junta: (fontes values collect: [:f | (f at: 'id') , ' ' , (f at: 'status')]) com: ', ').
	l add: (regerar isEmpty ifTrue: ['nada a regerar'] ifFalse: [
		'regerar (' , regerar size printString , '): ' , (ImperiumEstado junta: (regerar collect: [:i | i , ' [' , (cascata situacaoDe: (derivados at: i)) , ']']) com: ', ')]).
	#('EM DIA' 'CONGELADO' 'BLOQUEADO' 'FORA DO FILTRO') do: [:s | | x |
		x := por value: s.
		x isEmpty ifFalse: [l add: s asLowercase , ': ' , (ImperiumEstado junta: x com: ', ')]].
	aVerificar isEmpty ifFalse: [l add: 'à verificar: ' , (ImperiumEstado junta: (aVerificar collect: [:p | ImperiumCaminho nome: p second]) com: '; ')].
	^ImperiumTexto junta: l! !

!ImperiumCascataPlano methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'ImperiumCascataPlano '; nextPutAll: cascata nome; nextPutAll: ': '; print: regerar size; nextPutAll: ' a regerar de '; print: ordem size! !
