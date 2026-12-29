"Confere, classe por classe, se a imagem tem o que os fontes declaram (o monta_imagem.ps1 roda na imagem montada, sem salvar).
 Uso: roda_cuis.ps1 -Script confere_imagem.st -Imagem <imagem> <raiz> <pacotes.txt> <resultado.txt>
 Lê os fontes do núcleo e os .st citados em cada carrega.st da lista (e da lista extra da variável IMPERIUM_PACOTES_EXTRA, como a montagem), tira de cada um as classes (subclass: #Nome)
 e os seletores dos métodos (formato de chunks) e grava uma linha por classe: 'ok Classe (n métodos, categoria)' ou
 'FALTA Classe (arquivo): ...' (classe ausente, métodos que não compilaram: o carregador que engole erro deixa o método de fora,
 ou superclasse diferente da declarada: classe carregada antes da mãe nasce abaixo de ProtoObject sem erro; conferência de 26/12/2026)
 e 'CONFLITO Classe: arquivo A × arquivo B' (mesma classe em dois pacotes, ou mesmo método sem ser extensão '*').
 Desde 27/12/2026 acusa também o que não consegue ler, em vez de calar:
 'FALTA PACOTE linha' (carrega.st da lista que não existe) e 'FALTA FONTE nome' (.st citado num carrega.st e não achado, carrega.st de que
 nenhum fonte foi achado, ou classe Imperium-* da imagem que nenhum fonte lido declara). Entende o carrega.st que monta o nome
 (pasta , n , '.st') e segue o carrega.st (ou carrega_2a.st) citado dentro de outro. 'AVISO' é só informação (Imperium-*.st da pasta que ninguém carrega).
 Smalltalk puro, 25/12/2026 (substitui o confere_imagem.py)."
| args raiz pacotes saida anota arquivos vistos classes literais fontesDe carregasVistos faltas simples arqsVistos chunks seletorDe analisa nomes definidas declaradas metodos conflitos |
args := Smalltalk startUpScriptArguments.
raiz := args at: 1.
pacotes := (args at: 2) asFileEntry.
saida := (args at: 3) asFileEntry.
saida forceWriteStreamDo: [:s | s nextPutAll: 'CONFERENCIA ' , DateAndTime now printString; newLine].
anota := [:t | saida appendStreamDo: [:s | s nextPutAll: t; newLine]].

faltas := 0.
"Textos entre apóstrofos de um fonte ('' = apóstrofo literal), menos os nomes de pacote do Cuis (Feature require: 'X')."
literais := [:texto | | lista i n ws ini |
	lista := OrderedCollection new. i := 1. n := texto size.
	[i <= n] whileTrue: [
		(texto at: i) = $'
			ifTrue: [
				ini := i.
				ws := WriteStream on: String new. i := i + 1.
				[i <= n and: [(texto at: i) ~= $' or: [i < n and: [(texto at: i + 1) = $']]]] whileTrue: [
					(texto at: i) = $' ifTrue: [i := i + 1].
					ws nextPut: (texto at: i). i := i + 1].
				((texto copyFrom: (ini - 12 max: 1) to: ini - 1) withBlanksTrimmed endsWith: 'require:') ifFalse: [lista add: ws contents].
				i := i + 1]
			ifFalse: [
				(texto at: i) = $"
					ifTrue: [i := (texto indexOf: $" startingAt: i + 1 ifAbsent: [n]) + 1]
					ifFalse: [i := i + 1]]].
	lista].
"Nome simples de arquivo ou parte dele: letras, algarismos, - _ e barra."
simples := [:s | s notEmpty and: [s allSatisfy: [:c | c isAlphaNumeric or: ['-_\' includes: c]]]].
"Os .st que um carrega.st carrega (fora ele mesmo e os de teste). Junta cada nome às pastas possíveis: a raiz, a pasta do carrega.st,
 a de cima e os prefixos escritos nele (texto que termina em barra ou em traço, com a raiz antes quando é relativo)."
carregasVistos := Set new.
fontesDe := [:carrega | | achados pasta lits prefixos monta finais novos |
	achados := OrderedCollection new.
	(carregasVistos includes: carrega pathName asLowercase) ifFalse: [
		carregasVistos add: carrega pathName asLowercase.
		pasta := carrega parent pathName.
		lits := (literais value: carrega fileContents) collect: [:l | l copyReplaceAll: '/' with: '\'].
		monta := lits includes: '.st'.
		finais := lits select: [:l | (l asLowercase endsWith: 'carrega.st') and: [l first = $\]].
		prefixos := OrderedCollection withAll: {raiz , '\'. pasta , '\'. carrega parent parent pathName , '\'}.
		lits do: [:l | (l notEmpty and: [(l last = $\ or: [l last = $-]) and: [l size > 1]]) ifTrue: [
			(l at: 2) = $: ifTrue: [prefixos addFirst: l] ifFalse: [prefixos addFirst: raiz , '\' , l]]].
		novos := OrderedCollection new.
		lits do: [:lit | | s baixo cands e carregavel |
			s := lit. baixo := s asLowercase.
			[s notEmpty and: [s first = $\]] whileTrue: [s := s allButFirst].
			carregavel := (baixo endsWith: '.st') and: [baixo ~= '.st' and: [baixo ~= '\carrega.st']].
			(carregavel or: [(monta or: [finais notEmpty]) and: [(simples value: s) and: [s last ~= $\ and: [s last ~= $-]]]]) ifTrue: [
				cands := OrderedCollection new.
				(s size > 1 and: [(s at: 2) = $:])
					ifTrue: [cands add: s]
					ifFalse: [
						carregavel
							ifTrue: [prefixos do: [:p | cands add: p , s]]
							ifFalse: [
								monta ifTrue: [prefixos do: [:p | cands add: p , s , '.st']].
								finais do: [:f | prefixos do: [:p | cands add: p , s , f]]]].
				e := (cands collect: [:c | c asFileEntry]) detect: [:x | x exists] ifNone: [nil].
				e
					ifNil: [
						"sem extensão, só se acusa o que tem cara de fonte: Imperium-..., ou qualquer nome quando o prefixo já traz o começo dele (termina em traço)"
						(carregavel or: [((s beginsWith: 'Imperium-') or: [s beginsWith: 'carrega']) or: [monta and: [lits anySatisfy: [:l | l notEmpty and: [l last = $- and: [l includesSubString: 'Imperium-']]]]]]) ifTrue: [
							faltas := faltas + 1.
							anota value: 'FALTA FONTE ' , lit , ' (citado em ' , carrega pathName , ')']]
					ifNotNil: [
						(e name asLowercase beginsWith: 'teste') ifFalse: [
							(e name asLowercase beginsWith: 'carrega')
								ifTrue: [e pathName asLowercase = carrega pathName asLowercase ifFalse: [novos add: e]]
								ifFalse: [achados add: e]]]]].
		(achados isEmpty and: [novos isEmpty]) ifTrue: [
			faltas := faltas + 1.
			anota value: 'FALTA FONTE nenhum fonte achado em ' , carrega pathName].
		novos do: [:c | achados addAll: (fontesDe value: c)]].
	achados].
"Divide no ! simples; !! é um ! literal."
chunks := [:texto | | partes ws i n |
	partes := OrderedCollection new. ws := WriteStream on: String new. i := 1. n := texto size.
	[i <= n] whileTrue: [ | c |
		c := texto at: i.
		c = $!
			ifTrue: [
				(i < n and: [(texto at: i + 1) = $!])
					ifTrue: [ws nextPut: $!. i := i + 1]
					ifFalse: [partes add: ws contents. ws := WriteStream on: String new]]
			ifFalse: [ws nextPut: c].
		i := i + 1].
	partes add: ws contents.
	partes].
seletorDe := [:fonte | | linha toks sel binarios |
	linha := (fonte withBlanksTrimmed lines ifEmpty: [#('')]) first withBlanksTrimmed.
	toks := linha substrings.
	binarios := '-+*/\<>=~@%|&?,'.
	toks isEmpty
		ifTrue: [nil]
		ifFalse: [
			(toks first last = $: and: [toks first first isLetter])
				ifTrue: [
					sel := WriteStream on: String new.
					1 to: toks size by: 2 do: [:k | ((toks at: k) last = $:) ifTrue: [sel nextPutAll: (toks at: k)]].
					sel contents]
				ifFalse: [
					(binarios includes: linha first)
						ifTrue: [ | fim |
							fim := linha findFirst: [:c | (binarios includes: c) not].
							fim = 0 ifTrue: [fim := linha size + 1].
							linha copyFrom: 1 to: (fim - 1 max: 1)]
						ifFalse: [ | fim |
							fim := linha findFirst: [:c | c isAlphaNumeric not and: [c ~= $_]].
							fim = 0 ifTrue: [fim := linha size + 1].
							fim > 1 ifTrue: [linha copyFrom: 1 to: fim - 1] ifFalse: [nil]]]]].
classes := Dictionary new.
definidas := Dictionary new.	"classe -> arquivos que a definem (subclass: #X)"
declaradas := Dictionary new.	"classe -> superclasse que o fonte declara (Mae subclass: #X)"
metodos := Dictionary new.	"'Classe lado seletor' -> {arquivo. categoria do método}..."
analisa := [:arq | | texto partes i registro |
	texto := arq fileContents.
	registro := [:nome | classes at: nome ifAbsentPut: [{arq name. Set new. Set new}]].
	i := 1.
	[(i := texto indexOfSubCollection: 'ubclass: #' startingAt: i) > 0] whileTrue: [ | j k f |
		j := i + 10.
		[j <= texto size and: [(texto at: j) isAlphaNumeric or: [(texto at: j) = $_]]] whileTrue: [j := j + 1].
		registro value: (texto copyFrom: i + 10 to: j - 1).
		(definidas at: (texto copyFrom: i + 10 to: j - 1) ifAbsentPut: [OrderedCollection new]) add: arq name.
		"superclasse declarada = o nome logo antes de 'subclass: #' (se não for um nome simples, não confere)"
		k := i - 1.
		[k >= 1 and: [(texto at: k) isAlphaNumeric]] whileTrue: [k := k - 1].
		[k >= 1 and: [(texto at: k) isSeparator]] whileTrue: [k := k - 1].
		f := k.
		[k >= 1 and: [(texto at: k) isAlphaNumeric or: [(texto at: k) = $_]]] whileTrue: [k := k - 1].
		(f > k and: [(texto at: k + 1) isLetter]) ifTrue: [
			declaradas at: (texto copyFrom: i + 10 to: j - 1) ifAbsentPut: [texto copyFrom: k + 1 to: f]].
		i := j].
	partes := chunks value: texto.
	i := 1.
	[i <= partes size] whileTrue: [ | p toks |
		p := (partes at: i) withBlanksTrimmed.
		toks := p substrings.
		(i > 1 and: [(partes at: i - 1) withBlanksTrimmed isEmpty and: [toks size >= 2 and: [
				(toks at: 2) = 'methodsFor:' or: [toks size >= 3 and: [(toks at: 2) = 'class' and: [(toks at: 3) = 'methodsFor:']]]]]])
			ifTrue: [ | r lado cat q |
				r := registro value: toks first.
				lado := (toks at: 2) = 'class' ifTrue: [3] ifFalse: [2].
				q := p indexOf: $'.
				cat := q > 0 ifTrue: [(p copyFrom: q + 1 to: p size) copyUpTo: $'] ifFalse: [''].
				i := i + 1.
				[i <= partes size and: [(partes at: i) withBlanksTrimmed notEmpty]] whileTrue: [
					(seletorDe value: (partes at: i)) ifNotNil: [:s |
						(r at: lado) add: s.
						(metodos at: toks first , (lado = 3 ifTrue: [' class>>'] ifFalse: ['>>']) , s ifAbsentPut: [OrderedCollection new])
							add: {arq name. cat}].
					i := i + 1]].
		i := i + 1]].

arquivos := OrderedCollection new.
#('nucleo\pontes\Imperium-PonteProcesso.st' 'nucleo\ponte_banco\Imperium-PonteBanco.st' 'servidor\Imperium-Servidor.st') do: [:n | arquivos add: (raiz , '\' , n) asFileEntry].
pacotes exists
	ifTrue: [
	(pacotes fileContents lines collect: [:l | l withBlanksTrimmed]) do: [:l | | c |
		(l notEmpty and: [l first ~= $#]) ifTrue: [
			c := ((l size > 1 and: [(l at: 2) = $:]) ifTrue: [l] ifFalse: [raiz , '\' , l]) asFileEntry.
			c exists
				ifTrue: [arquivos addAll: (fontesDe value: c)]
				ifFalse: [faltas := faltas + 1. anota value: 'FALTA PACOTE ' , l]]]]
	ifFalse: [faltas := faltas + 1. anota value: 'FALTA PACOTE lista ' , pacotes pathName].
"Lista extra da variável IMPERIUM_PACOTES_EXTRA (a mesma que a montagem carrega depois do pacotes.txt), conferida do mesmo jeito."
((((Smalltalk at: #ImperiumWin32) variavel: 'IMPERIUM_PACOTES_EXTRA') ifNil: ['']) findTokens: ';') do: [:x | | n e |
	n := x withBlanksTrimmed.
	n isEmpty ifFalse: [
		e := ((n size > 1 and: [(n at: 2) = $:]) ifTrue: [n] ifFalse: [raiz , '\' , n]) asFileEntry.
		e exists
			ifTrue: [
				(e fileContents lines collect: [:l | l withBlanksTrimmed]) do: [:l | | c |
					(l notEmpty and: [l first ~= $#]) ifTrue: [
						c := ((l size > 1 and: [(l at: 2) = $:]) ifTrue: [l] ifFalse: [raiz , '\' , l]) asFileEntry.
						c exists
							ifTrue: [arquivos addAll: (fontesDe value: c)]
							ifFalse: [faltas := faltas + 1. anota value: 'FALTA PACOTE ' , l]]]]
			ifFalse: [faltas := faltas + 1. anota value: 'FALTA PACOTE lista extra ' , n]]].
vistos := Set new.
arquivos do: [:a | (vistos includes: a pathName asLowercase) ifFalse: [vistos add: a pathName asLowercase. analisa value: a]].

"Conflitos entre pacotes: a mesma classe definida em dois arquivos, ou o mesmo método em dois arquivos
 sem ser extensão declarada (categoria '*...'). Permitido só: um original e uma extensão '*'."
conflitos := 0.
(definidas keys asSortedCollection) do: [:n | | fs |
	fs := (definidas at: n) asSet asSortedCollection.
	fs size > 1 ifTrue: [conflitos := conflitos + 1. anota value: 'CONFLITO ' , n , ': ' , (fs inject: '' into: [:a :f | a isEmpty ifTrue: [f] ifFalse: [a , ' × ' , f]])]].
(metodos keys asSortedCollection) do: [:k | | ocs fs estrelas |
	ocs := metodos at: k.
	fs := (ocs collect: [:o | o first]) asSet.
	estrelas := (ocs select: [:o | (o at: 2) beginsWith: '*']) size.
	(fs size > 1 and: [(fs size = 2 and: [estrelas = 1]) not]) ifTrue: [
		conflitos := conflitos + 1.
		anota value: 'CONFLITO ' , k , ': ' , (fs asSortedCollection inject: '' into: [:a :f | a isEmpty ifTrue: [f] ifFalse: [a , ' × ' , f]])]].
nomes := classes keys asSortedCollection.
nomes do: [:nome | | d c faltam mae real |
	d := classes at: nome.
	c := Smalltalk at: nome asSymbol ifAbsent: [nil].
	c isNil
		ifTrue: [faltas := faltas + 1. anota value: 'FALTA ' , nome , ' (classe ausente; ' , (d at: 1) , ')']
		ifFalse: [
			faltam := ((d at: 2) reject: [:s | c includesSelector: s asSymbol]) asSortedCollection asOrderedCollection.
			faltam addAll: (((d at: 3) reject: [:s | c class includesSelector: s asSymbol]) asSortedCollection collect: [:s | 'class>>' , s]).
			"O fileIn de uma classe cuja superclasse ainda não existe não dá erro: a classe nasce abaixo de ProtoObject."
			mae := declaradas at: nome ifAbsent: [nil].
			real := c superclass ifNil: ['nil'] ifNotNil: [:s | s name asString].
			(mae notNil and: [mae ~= real]) ifTrue: [
				faltam addFirst: 'superclasse ' , real , ' na imagem; o fonte declara ' , mae].
			faltam isEmpty
				ifTrue: [anota value: 'ok ' , nome , ' (' , ((d at: 2) size + (d at: 3) size) printString , ' métodos, ' , c category asString , ')']
				ifFalse: [faltas := faltas + 1. anota value: 'FALTA ' , nome , ' (' , (d at: 1) , '): ' , faltam asArray printString]]].
"Rede de segurança: classe do Imperium que está na imagem e nenhum fonte lido declara = a leitura dos carrega.st deixou arquivo de fora."
((Smalltalk allClasses select: [:c | c category notNil and: [(c category beginsWith: 'Imperium-') and: [(definidas includesKey: c name asString) not]]])
	asSortedCollection: [:a :b | a name <= b name]) do: [:c |
		faltas := faltas + 1.
		anota value: 'FALTA FONTE da classe ' , c name , ' (na imagem, categoria ' , c category , '; nenhum fonte lido a declara)'].
"Imperium-*.st na pasta de um fonte lido e que ninguém carrega: só aviso."
arqsVistos := (arquivos collect: [:a | a parent pathName asLowercase]) asSet asSortedCollection.
arqsVistos do: [:p | (p asDirectoryEntry fileNames asSortedCollection) do: [:n |
	((n asLowercase beginsWith: 'imperium-') and: [(n asLowercase endsWith: '.st') and: [(vistos includes: p , '\' , n asLowercase) not]]) ifTrue: [
		anota value: 'AVISO não carregado por nenhum carrega.st da lista: ' , p , '\' , n]]].
anota value: 'FIM: ' , nomes size printString , ' classes em ' , vistos size printString , ' arquivos; ' , conflitos printString , ' conflitos; ' , faltas printString , ' faltas'.
Smalltalk quitPrimitive: 0
