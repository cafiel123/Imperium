'Imperium-Manut-Disco: mapa de ocupação de pasta ou disco e pastas temporárias paradas. Só lê: nada se apaga nem move; o que altera o disco volta como comando escrito. 27/12/2026.'!

Object subclass: #ImperiumMapaDisco
	instanceVariableNames: 'raiz niveis segue unidade guarda totais maiores negadas puladas bytes arquivos ms'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Manutencao'!

Object subclass: #ImperiumTempParada
	instanceVariableNames: 'base horas manter agora saem ficam'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Manutencao'!

!ImperiumMapaDisco commentStamp: 'W30 27/Dec/2026' prior: 0!
Ocupação por pasta e maiores arquivos (mapa_disco_c.py e mapa_tamanhos.py). (ImperiumMapaDisco em: 'C:\') texto = disco, 5 níveis, sem entrar em junção. (ImperiumMapaDisco em: pasta) deAcervo; texto = 3 níveis, entra em junção. maiorPasta, maiores: n, tabela: nivel, gravar: csv. Só lê nome, tamanho e data: não baixa nada da nuvem.!

!ImperiumTempParada commentStamp: 'W30 27/Dec/2026' prior: 0!
O que sairia da Temp do usuário (limpa_temp.py em ensaio): ImperiumTempParada new horas: 24; manter: #('trecho'); texto. Nunca apaga: comando devolve a linha que o usuário roda para apagar.!

!ImperiumMapaDisco class methodsFor: 'criar'!
em: umaPasta
	^self new setRaiz: umaPasta! !

!ImperiumMapaDisco methodsFor: 'initialization'!
setRaiz: p
	raiz := p. niveis := 5. segue := false. unidade := 1073741824. guarda := 400! !

!ImperiumMapaDisco methodsFor: 'opcoes'!
deAcervo
	"como o mapa_tamanhos.py: 3 níveis, entra em junção, 300 maiores"
	niveis := 3. segue := true. guarda := 300. totais := nil! !

!ImperiumMapaDisco methodsFor: 'opcoes'!
unidade: bytesPorUnidade
	"padrão 1 GB; menor, para pasta pequena (o texto continua dizendo GB)"
	unidade := bytesPorUnidade! !

!ImperiumMapaDisco methodsFor: 'opcoes'!
guarda: n
	"quantos maiores arquivos ficam na lista"
	guarda := n. totais := nil! !

!ImperiumMapaDisco methodsFor: 'executar'!
varre
	| t |
	totais := OrderedDictionary new. maiores := OrderedCollection new. negadas := OrderedCollection new. puladas := 0. bytes := 0. arquivos := 0.
	ms := Time localMillisecondClock.
	t := self pasta: raiz relativo: '' nivel: 0.
	bytes := t first. arquivos := t second.
	self poda.
	ms := Time localMillisecondClock - ms! !

!ImperiumMapaDisco methodsFor: 'private'!
pasta: caminho relativo: rel nivel: n
	"{bytes. arquivos. data mais nova} da pasta com as subpastas"
	| filhos b k q |
	b := 0. k := 0. q := 0.
	filhos := ImperiumListagem filhosDe: caminho relativo: rel.
	filhos ifNil: [negadas add: caminho. ^{0. 0. 0}].
	filhos do: [:i |
		i ehPasta
			ifTrue: [
				(self entra: i de: caminho)
					ifTrue: [ | t |
						t := self pasta: i caminho relativo: i relativo , '\' nivel: n + 1.
						b := b + t first. k := k + t second. q := q max: t third]]
			ifFalse: [
				b := b + i tamanho. k := k + 1. q := q max: i quando.
				(n = 0 and: [segue not]) ifTrue: [totais at: i nome put: {i tamanho. 1. i quando}].
				maiores add: {i tamanho. i caminho. i quando}.
				maiores size > 20000 ifTrue: [self poda]]].
	(n between: 1 and: niveis) ifTrue: [k > 0 ifTrue: [totais at: (rel copyFrom: 1 to: rel size - 1) put: {b. k. q}]].
	^{b. k. q}! !

!ImperiumMapaDisco methodsFor: 'private'!
entra: umItem de: caminho
	umItem desvio isNil ifTrue: [^true].
	(segue and: [umItem desvio == #juncao]) ifFalse: [puladas := puladas + 1. ^false].
	^(ImperiumCaminho dentro: caminho de: (ImperiumCaminho real: umItem caminho)) not! !

!ImperiumMapaDisco methodsFor: 'private'!
poda
	"fica só com os maiores"
	maiores := self ordena: maiores asArray.
	maiores := (maiores copyFrom: 1 to: (guarda min: maiores size)) asOrderedCollection! !

!ImperiumMapaDisco methodsFor: 'private'!
ordena: lista
	"do maior para o menor; empate, pelo caminho, de trás para a frente (tupla ao contrário no Python)"
	^lista sort: [:a :b | a first > b first or: [a first = b first and: [ImperiumNome chave: (ImperiumNome chave: b second) antes: (ImperiumNome chave: a second)]]]! !

!ImperiumMapaDisco methodsFor: 'private'!
feito
	totais ifNil: [self varre]! !

!ImperiumMapaDisco methodsFor: 'private'!
nivelDe: rel
	^(rel occurrencesOf: $\) + 1! !

!ImperiumMapaDisco methodsFor: 'private'!
dia: quando
	^(ImperiumBr momento: quando) copyFrom: 1 to: 10! !

!ImperiumMapaDisco methodsFor: 'resultado'!
bytes
	self feito.
	^bytes! !

!ImperiumMapaDisco methodsFor: 'resultado'!
nivel: n
	"{bytes. pasta. arquivos. data} das pastas do nível, da maior para a menor"
	self feito.
	^self ordena: ((totais associations select: [:a | (self nivelDe: a key) = n]) collect: [:a | {a value first. a key. a value second. a value third}]) asArray! !

!ImperiumMapaDisco methodsFor: 'resultado'!
tabela: n
	"ImperiumTabela pasta, tamanho, arquivos, última alteração"
	^ImperiumTabela colunas: #('pasta' 'tamanho' 'arquivos' 'última alteração') linhas: ((self nivel: n) collect: [:x | {x second. ImperiumTexto tamanhoLegivel: x first. x third. self dia: x fourth}])! !

!ImperiumMapaDisco methodsFor: 'resultado'!
maiores: n
	"ImperiumTabela tamanho, data, caminho dos n maiores arquivos"
	self feito.
	^ImperiumTabela colunas: #('tamanho' 'data' 'caminho') linhas: ((maiores asArray copyFrom: 1 to: (n min: maiores size)) collect: [:x | {ImperiumTexto tamanhoLegivel: x first. self dia: x third. x second}])! !

!ImperiumMapaDisco methodsFor: 'resultado'!
negadas
	self feito.
	^ImperiumLista de: negadas! !

!ImperiumMapaDisco methodsFor: 'resultado'!
texto
	"o relatório do script antigo, sem a linha do tempo"
	| r |
	self feito.
	r := OrderedCollection new.
	r add: (segue ifTrue: ['TOTAL '] ifFalse: ['TOTAL CONTADO ']) , (self gb: self somaDoTopo casas: 1) , ' GB'.
	1 to: (segue ifTrue: [2] ifFalse: [niveis]) do: [:n | | lim xs |
		lim := (segue or: [n <= 3]) ifTrue: [1] ifFalse: [3].
		r add: ''; add: '== nível ' , n printString , ' (>= ' , lim printString , ' GB) =='.
		xs := (self nivel: n) select: [:x | x first >= (lim * unidade)].
		(segue ifTrue: [xs] ifFalse: [xs copyFrom: 1 to: (40 min: xs size)]) do: [:x |
			r add: (ImperiumFormato direita: (self gb: x first casas: 1) ate: 8) , ' GB ' , (ImperiumFormato direita: x third ate: (segue ifTrue: [7] ifFalse: [8])) , ' arq  ' ,
				(segue ifTrue: [(self dia: x fourth) , '  '] ifFalse: ['']) , x second]].
	segue ifFalse: [
		r add: ''; add: '== 40 maiores arquivos =='.
		(maiores asArray copyFrom: 1 to: (40 min: maiores size)) do: [:x | r add: (ImperiumFormato direita: (self gb: x first casas: 2) ate: 8) , ' GB  ' , (self dia: x third) , '  ' , x second].
		r add: ''; add: '== pastas negadas (amostra) =='.
		r addAll: (negadas asArray copyFrom: 1 to: (30 min: negadas size))].
	^ImperiumTexto junta: r! !

!ImperiumMapaDisco methodsFor: 'private'!
somaDoTopo
	^(self nivel: 1) inject: 0 into: [:a :x | a + x first]! !

!ImperiumMapaDisco methodsFor: 'private'!
gb: b casas: n
	^ImperiumFormato de: b asFloat / unidade casas: n! !

!ImperiumMapaDisco methodsFor: 'gravar'!
gravar: csv
	"<csv> (pastas) e <csv sem extensão>_maiores_arquivos.csv; regrava"
	self feito.
	ImperiumTranscricao gravaCsv: {#('pasta' 'nivel' 'bytes' 'arquivos') , (segue ifTrue: [#('ultima_modificacao')] ifFalse: [#()])} ,
		((ImperiumNome ordena: totais associations por: [:a | a key]) collect: [:a |
			{a key. self nivelDe: a key. a value first. a value second} , (segue ifTrue: [{self dia: a value third}] ifFalse: [#()])]) separador: $; bom: true em: csv.
	ImperiumTranscricao gravaCsv: {#('bytes' 'caminho' 'ultima_modificacao')} , (maiores asArray collect: [:x | {x first. x second. self dia: x third}])
		separador: $; bom: true em: (csv copyReplaceAll: '.csv' with: '_maiores_arquivos.csv').
	^csv! !

!ImperiumMapaDisco methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'ImperiumMapaDisco '; nextPutAll: raiz.
	totais ifNotNil: [aStream nextPutAll: ': '; nextPutAll: (ImperiumTexto tamanhoLegivel: bytes); nextPutAll: ', '; nextPutAll: (ImperiumTexto milhar: arquivos);
		nextPutAll: ' arquivos, '; print: negadas size; nextPutAll: ' pastas negadas, '; print: puladas; nextPutAll: ' desvios pulados, '; nextPutAll: (ImperiumTexto duracao: ms)]! !

!ImperiumTempParada class methodsFor: 'criar'!
new
	^super new setPadroes! !

!ImperiumTempParada methodsFor: 'initialization'!
setPadroes
	base := (ImperiumWin32 variavel: 'LOCALAPPDATA') , '\Temp'. horas := 24. manter := #()! !

!ImperiumTempParada methodsFor: 'opcoes'!
base: pastaTemp
	base := pastaTemp. saem := nil! !

!ImperiumTempParada methodsFor: 'opcoes'!
horas: n
	"sessão sem arquivo alterado há n horas entra na lista"
	horas := n. saem := nil! !

!ImperiumTempParada methodsFor: 'opcoes'!
manter: trechos
	manter := trechos. saem := nil! !

!ImperiumTempParada methodsFor: 'executar'!
levanta
	| gt |
	agora := ImperiumTranscricao agora.
	saem := OrderedCollection new. ficam := OrderedCollection new.
	(self pastasDe: base , '\claude') do: [:d |
		(d nome = 's' or: [d nome size = 16 and: [d nome allSatisfy: [:c | '0123456789abcdef' includes: c]]])
			ifTrue: [(self pastasDe: d caminho) do: [:e | self avalia: e caminho horas: horas rotulo: 'sessão do Claude parada']]
			ifFalse: [ficam add: {d caminho. 'cache de skill, não apaga (' , (self gb: (self resumo: d caminho) first) , ' GB)'}]].
	(self pastasDe: base) do: [:d |
		gt := d nome asLowercase.
		(gt beginsWith: 'gt_teste_') ifTrue: [ | imagens |
			imagens := OrderedCollection new.
			ImperiumListagem percorre: d caminho ordenada: false fora: #() do: [:i | (i nome endsWith: '.image') ifTrue: [imagens add: i caminho]].
			(imagens anySatisfy: [:i | self aberto: i])
				ifTrue: [ficam add: {d caminho. 'imagem do GT aberta'}]
				ifFalse: [self avalia: d caminho horas: 1 rotulo: 'cópia de teste do GT']].
		gt = 'gt_backup_imagem' ifTrue: [ficam add: {d caminho. 'backup da imagem do GT, não apaga'}]].
	saem := saem asArray sort: [:a :b | a first > b first or: [a first = b first and: [ImperiumNome chave: (ImperiumNome chave: b second) antes: (ImperiumNome chave: a second)]]]! !

!ImperiumTempParada methodsFor: 'private'!
pastasDe: p
	^((ImperiumListagem filhosDe: p) ifNil: [#()]) select: [:i | i ehPasta and: [i desvio ~~ #link]]! !

!ImperiumTempParada methodsFor: 'private'!
resumo: p
	"{bytes. data mais nova em microssegundos, 0 se vazia}"
	| b m |
	b := 0. m := 0.
	ImperiumListagem percorre: p ordenada: false fora: #() do: [:i | b := b + i tamanho. m := m max: (ImperiumTranscricao microsDoItem: i)].
	^{b. m}! !

!ImperiumTempParada methodsFor: 'private'!
aberto: arquivo
	"true se outro programa segura o arquivo: pede leitura exclusiva e fecha em seguida (o script antigo renomeava)"
	| h |
	h := ImperiumCaixaWin abre: (ImperiumCaixaWin w: (ImperiumCaminho longo: arquivo)) acesso: 16r80000000 partilha: 0 seguranca: nil criacao: 3 flags: 128 modelo: 0.
	h = -1 ifTrue: [^true].
	ImperiumWin32 fecha: h.
	^false! !

!ImperiumTempParada methodsFor: 'private'!
avalia: p horas: limite rotulo: rotulo
	| r idade |
	(manter anySatisfy: [:k | p includesSubString: k]) ifTrue: [^ficam add: {p. 'mantida (--manter)'}].
	r := self resumo: p.
	idade := r second = 0 ifTrue: [1.0e9] ifFalse: [((agora - r second) / 3600000000) asFloat].
	idade >= limite
		ifTrue: [saem add: {r first. p. idade. rotulo}]
		ifFalse: [ficam add: {p. 'em uso há ' , (ImperiumFormato de: idade casas: 1) , ' h (' , (self gb: r first) , ' GB)'}]! !

!ImperiumTempParada methodsFor: 'private'!
gb: b
	^ImperiumFormato de: b asFloat / 1073741824 casas: 2! !

!ImperiumTempParada methodsFor: 'resultado'!
saem
	"{bytes. pasta. horas parada. motivo}, da maior para a menor"
	saem ifNil: [self levanta].
	^saem! !

!ImperiumTempParada methodsFor: 'resultado'!
texto
	| r |
	r := OrderedCollection with: '== ENSAIO: ' , self saem size printString , ' pastas, ' , (self gb: (saem inject: 0 into: [:a :x | a + x first])) , ' GB =='.
	saem do: [:x | r add: (ImperiumFormato direita: (self gb: x first) ate: 7) , ' GB  parada há ' , (ImperiumFormato direita: (ImperiumFormato de: x third / 24 casas: 1) ate: 5) , ' dias  ' ,
		(ImperiumFormato esquerda: x fourth ate: 26) , ' ' , x second].
	r add: ''; add: '== ficam =='.
	ficam do: [:x | r add: '  ' , (ImperiumFormato esquerda: x second ate: 40) , ' ' , x first].
	^ImperiumTexto junta: r! !

!ImperiumTempParada methodsFor: 'comando'!
comando
	"a linha que apaga o que está na lista, pelo limpa_temp.py externo (em IMPERIUM_SCRIPTS); não é executada aqui"
	^'python -I "' , self class limpaTemp , '" --executar --horas ' , horas printString ,
		(String streamContents: [:ws | manter do: [:k | ws nextPutAll: ' --manter "'; nextPutAll: k; nextPut: $"]])! !

!ImperiumTempParada class methodsFor: 'comando'!
limpaTemp
	"<IMPERIUM_SCRIPTS>\limpa_temp.py; sem a variável, só o nome"
	| d |
	d := ImperiumWin32 variavel: 'IMPERIUM_SCRIPTS'.
	(d isNil or: [d withBlanksTrimmed isEmpty]) ifTrue: [^'limpa_temp.py'].
	^ImperiumCaminho junta: d withBlanksTrimmed com: 'limpa_temp.py'! !

!ImperiumTempParada methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'ImperiumTempParada'.
	saem ifNotNil: [aStream space; print: saem size; nextPutAll: ' pastas paradas, '; nextPutAll: (self gb: (saem inject: 0 into: [:a :x | a + x first])); nextPutAll: ' GB']! !
