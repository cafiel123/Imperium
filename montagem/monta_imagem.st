"Monta a imagem Imperium a partir da imagem base limpa (chamado pelo monta_imagem.ps1, através do executa_com_log.st).
 Argumentos: <raiz do Imperium> <arquivo do relato> <pacotes.txt> <limite por carregador, em s>.
 1. Feature require: FFI e Network-Kernel.
 2. Núcleo (falha aqui derruba a montagem): ponte de processos, ponte do banco e servidor.
 3. Carregadores extras do pacotes.txt (um caminho de carrega.st por linha; relativo à raiz; # = comentário).
    Depois deles, os da lista extra da variável de ambiente IMPERIUM_PACOTES_EXTRA (um ou mais arquivos no mesmo formato,
    separados por ;, caminho relativo à raiz ou absoluto): uma extensão local que não faz parte do repositório.
    Cada um roda num processo próprio, com limite de tempo; erro, tempo esgotado ou arquivo ausente
    vão para o relato e a montagem segue. Menu, confirmação e pedido de texto viram erro (bloqueios do servidor).
 4. Salva a imagem e sai (a última instrução é o snapshot)."
| args raiz relato anota pacotes limite linhas ok falhas ausentes servidor formatoDe roda inicio extras linhasDe |
args := Smalltalk startUpScriptArguments.
raiz := args at: 1.
Smalltalk at: #ImperiumRaiz put: raiz.
relato := (args at: 2) asFileEntry.
pacotes := (args at: 3 ifAbsent: [raiz , '\montagem\pacotes.txt']) asFileEntry.
limite := (args at: 4 ifAbsent: ['300']) asNumber.
inicio := Time millisecondClockValue.
relato forceWriteStreamDo: [:s | s nextPutAll: 'MONTAGEM da imagem Imperium em ' , DateAndTime now printString; newLine].
anota := [:x | relato appendStreamDo: [:s | s nextPutAll: x asString; newLine]].
Utilities setAuthorName: 'Imperium' initials: 'imperium'.

#('FFI' 'Network-Kernel') do: [:f | Feature require: f. anota value: 'ok pacote do sistema ' , f].
"Sem o aviso de tela '.changes is not clean' ao abrir a imagem depois de uma saida sem salvar (o servidor sempre sai assim)."
Preferences at: #warnAndOfferLastUserChanges put: false.

#('nucleo\pontes\Imperium-PonteProcesso.st' 'nucleo\ponte_banco\Imperium-PonteBanco.st' 'servidor\Imperium-Servidor.st') do: [:rel | | e |
	e := (raiz , '\' , rel) asFileEntry.
	e exists ifFalse: [^self error: 'núcleo ausente: ' , e pathName].
	e readStreamDo: [:s | s fileInInformingTo: [:p | nil]].
	anota value: 'ok núcleo ' , rel].
servidor := Smalltalk at: #ImperiumServidor.
#(#ImperiumProcesso #ImperiumSaida #ImperiumWin32 #ImperiumPontePg #ImperiumLibPq #ImperiumPgResultado #ImperiumServidor #ImperiumErroDeInteracao) do: [:c |
	(Smalltalk includesKey: c) ifFalse: [^self error: 'classe do núcleo não carregou: ' , c]].
anota value: 'ok classes do núcleo; Undeclared: ' , Undeclared keys asArray printString.

"Bloqueios de interação ligados só durante os carregadores extras."
servidor classPool at: #ArquivoDeLog put: relato pathName.
servidor instalarBloqueios.
servidor classPool at: #Ativo put: true.

"chunks (formato .st) quando alguma linha termina em '!'; senão é um script (doit), como no roda_cuis.ps1."
formatoDe := [:texto |
	(texto lines anySatisfy: [:l | l withBlanksTrimmed endsWith: '!'])
		ifTrue: [#chunks] ifFalse: [#doit]].
roda := [:arq | | res sem proc t0 antes depois texto categorias trocadas |
	texto := arq fileContents.
	antes := Undeclared keys asSet.
	categorias := Dictionary new.
	Smalltalk allClassesDo: [:c | (c category notNil and: [c category beginsWith: 'Imperium-']) ifTrue: [categorias at: c name put: c category]].
	sem := Semaphore new.
	t0 := Time millisecondClockValue.
	proc := [
		res := [[[(formatoDe value: texto) = #chunks
				ifTrue: [arq readStreamDo: [:s | s fileInInformingTo: [:p | nil]]]
				ifFalse: [
					Smalltalk instVarNamed: 'startUpScriptArguments' put: #().
					Compiler evaluate: texto].
			'ok']
				on: UndeclaredVariableWarning do: [:w | w resume: true]]
				on: Warning do: [:w | w resume: nil]]
				on: Error , Halt do: [:e | | m |
					m := [e messageText] on: Error do: [:x | nil].
					(m isNil or: [m isEmpty]) ifTrue: [m := e description].
					e return: 'ERRO ' , e class name , ': ' , m asString].
		sem signal] newProcess.
	proc priority: Processor userSchedulingPriority; name: 'Imperium montagem'.
	proc resume.
	(sem waitTimeoutMSecs: limite * 1000) ifTrue: [
		[proc terminate] on: Error do: [:e | nil].
		res := 'TEMPO ESGOTADO (' , limite printString , ' s)'].
	depois := Undeclared keys reject: [:k | antes includes: k].
	depois isEmpty ifFalse: [res := res , '; não declaradas: ' , (depois asArray collect: [:k | k asString]) printString].
	"Classe de outro pacote redefinida (mesmo nome, outra categoria): conflito de nomes entre agentes."
	trocadas := categorias keys select: [:n | | c | c := Smalltalk at: n ifAbsent: [nil].
		c notNil and: [c category ~= (categorias at: n)]].
	trocadas isEmpty ifFalse: [res := 'CONFLITO: redefine ' , (trocadas asArray collect: [:n | n , ' de ' , (categorias at: n)]) printString , '; ' , res].
	res , ' em ' , (Time millisecondClockValue - t0) printString , ' ms'].

ok := 0. falhas := 0. ausentes := 0.
linhasDe := [:lista | (lista fileContents lines collect: [:l | l withBlanksTrimmed]) reject: [:l | l isEmpty or: [l first = $#]]].
linhas := pacotes exists
	ifTrue: [linhasDe value: pacotes]
	ifFalse: [anota value: 'sem lista de carregadores (' , pacotes pathName , ')'. #()].
"Lista extra (IMPERIUM_PACOTES_EXTRA): carregada depois do pacotes.txt, com o mesmo tratamento; lista ausente conta como ausente."
extras := ((Smalltalk at: #ImperiumWin32) variavel: 'IMPERIUM_PACOTES_EXTRA') ifNil: [''].
(extras findTokens: ';') do: [:x | | n e |
	n := x withBlanksTrimmed.
	n isEmpty ifFalse: [
		e := ((n size > 1 and: [(n at: 2) = $:]) ifTrue: [n] ifFalse: [raiz , '\' , n]) asFileEntry.
		e exists
			ifTrue: [anota value: 'lista extra ' , e pathName. linhas := linhas asArray , (linhasDe value: e) asArray]
			ifFalse: [ausentes := ausentes + 1. anota value: 'AUSENTE lista extra ' , n]]].
linhas do: [:linha | | arq r |
	arq := ((linha size > 1 and: [(linha at: 2) = $:]) ifTrue: [linha] ifFalse: [raiz , '\' , linha]) asFileEntry.
	arq exists
		ifFalse: [ausentes := ausentes + 1. anota value: 'AUSENTE ' , linha]
		ifTrue: [
			r := [roda value: arq] on: Error do: [:e | e return: 'ERRO ' , e messageText asString].
			(r beginsWith: 'ok')
				ifTrue: [ok := ok + 1. anota value: 'ok carregador ' , linha , ': ' , r]
				ifFalse: [falhas := falhas + 1. anota value: 'FALHOU carregador ' , linha , ': ' , r]]].

servidor classPool at: #Ativo put: false.
servidor classPool at: #ArquivoDeLog put: nil.
Smalltalk instVarNamed: 'startUpScriptArguments' put: #().
anota value: 'carregadores: ' , ok printString , ' ok, ' , falhas printString , ' com falha, ' , ausentes printString , ' ausentes'.
anota value: 'classes nas categorias Imperium-*: ' , (Smalltalk allClasses select: [:c | c category notNil and: [c category beginsWith: 'Imperium-']]) size printString.
anota value: 'SALVANDO depois de ' , (Time millisecondClockValue - inicio) printString , ' ms'.
Smalltalk snapshot: true andQuit: true embedded: false clearAllClassState: false
