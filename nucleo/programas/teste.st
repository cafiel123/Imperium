"Teste dos programas do Windows em Smalltalk puro (sem Python no caminho do COM). Uma linha por teste e, no fim, OK n / FALHA m.
 Resultado em %LOCALAPPDATA%\imperium_trabalho\imperium_C\resultado_teste.txt (sobrescrito a cada rodada).
 Abre e fecha instâncias próprias e novas de Excel e Word (e PowerPoint, se ninguém estiver com ele aberto), invisíveis, sem salvar nada.
 Project e AutoCAD: só o ProgID (CLSIDFromProgID), sem abrir. Revit: nunca é aberto.
 Rodar: roda_cuis.ps1 -Script nucleo\programas\teste.st -Imagem agente_C -Recriar -Limite 400"
| W Com Pg Rv Py ErroCom ErroPy arq anota ok falha checa mede t0 t r x m lido xl wb ws rng k1 wd doc pp pres sl tr
  exes antes depois fonte faltam vivos n meuPid memoria mem0 mem1 grande py lote ms100 c |
Compiler evaluate: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\programas\carrega.st') asFileEntry fileContents.
W := Smalltalk at: #ImperiumWin32. Com := Smalltalk at: #ImperiumCom. Pg := Smalltalk at: #ImperiumPrograma.
Rv := Smalltalk at: #ImperiumRevit. Py := Smalltalk at: #ImperiumPython.
ErroCom := Smalltalk at: #ImperiumComErro. ErroPy := Smalltalk at: #ImperiumPyErro.
arq := ((W variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_C') asDirectoryEntry // 'resultado_teste.txt'.
arq forceWriteStreamDo: [:s | s nextPutAll: 'teste dos programas (Smalltalk puro) ' , DateAndTime now printString; newLine].
anota := [:texto | arq appendStreamDo: [:s | s nextPutAll: texto asString; newLine]].
ok := 0. falha := 0.
checa := [:nome :bloco | | v |
	v := [bloco value] on: Error do: [:e | 'ERRO ' , e class name , ': ' , e messageText asString].
	v == true
		ifTrue: [ok := ok + 1. anota value: 'ok     ' , nome]
		ifFalse: [falha := falha + 1. anota value: 'FALHOU ' , nome , ' -> ' , v printString]].
mede := [:bloco | | t1 | t1 := Time millisecondClockValue. bloco value. Time millisecondClockValue - t1].
meuPid := W idDoProcessoAtual.
memoria := [(((Smalltalk at: #ImperiumProcesso) powershell: '$p = Get-Process -Id ' , meuPid printString , '; [string][math]::Round($p.WorkingSet64/1MB,1) + '' MB de conjunto de trabalho, '' + [string][math]::Round($p.PrivateMemorySize64/1MB,1) + '' MB privada''') saida) withBlanksTrimmed].
exes := #('EXCEL.EXE' 'WINWORD.EXE' 'POWERPNT.EXE').
antes := exes collect: [:e | Com pidsDe: e].
anota value: 'PIDS ANTES ' , (exes with: antes collect: [:e :p | e , ' ' , p printString]) printString.
mem0 := memoria value.
anota value: 'MEDIDA memória da VM antes do COM: ' , mem0.

[
"0. carga conferida: cada método do fonte existe na classe (o carregador do Cuis engole erro de compilação)"
checa value: 'todos os métodos do fonte foram compilados' value: [
	fonte := ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\programas\Imperium-Programas.st') asFileEntry fileContents lines.
	faltam := OrderedCollection new.
	n := 0.
	fonte withIndexDo: [:l :i | | p nome classe prox sel |
		p := (l beginsWith: '!') ifTrue: [l indexOfSubCollection: ' methodsFor:' startingAt: 1 ifAbsent: [0]] ifFalse: [0].
		p > 0 ifTrue: [
			nome := (l copyFrom: 2 to: p - 1) substrings.
			classe := Smalltalk at: nome first asSymbol ifAbsent: [nil].
			(classe notNil and: [nome size > 1]) ifTrue: [classe := classe class].
			prox := (fonte at: i + 1) withBlanksTrimmed.
			sel := (prox includes: $:)
				ifTrue: [((prox substrings) select: [:w | w last = $:]) inject: '' into: [:a :w | a , w]]
				ifFalse: [prox substrings first].
			n := n + 1.
			(classe isNil or: [(classe includesSelector: sel asSymbol) not]) ifTrue: [faltam add: nome first , '>>' , sel]]].
	anota value: 'MEDIDA métodos conferidos: ' , n printString , ', faltando: ' , faltam asArray printString.
	faltam isEmpty and: [n > 150]].
checa value: 'classes do pacote na categoria Imperium-Programas' value: [
	(#(#ImperiumCom #ImperiumComCelula #ImperiumComObjeto #ImperiumComTabela #ImperiumComArranjo #ImperiumComErro #ImperiumPrograma #ImperiumConexaoLinhas #ImperiumRevit #ImperiumRevitErro #ImperiumPython #ImperiumPyErro)
		allSatisfy: [:k | (Smalltalk at: k ifAbsent: [nil]) notNil and: [(Smalltalk at: k) category = 'Imperium-Programas']])].
checa value: 'ImperiumCom nas listas de partida e de desligamento' value: [
	(SystemDictionary classPool at: #StartUpList ifAbsent: [#()]) includes: #ImperiumCom].

"1. COM: iniciar e registro (Project e AutoCAD só pelo ProgID, sem abrir)"
checa value: 'COM inicia (CoInitializeEx)' value: [Com inicia and: [(Com estado at: 'iniciado') = true]].
#('Excel.Application' 'Word.Application' 'PowerPoint.Application' 'MSProject.Application' 'AutoCAD.Application' 'Revit.Application') do: [:p | | info |
	info := Pg registrado: p.
	anota value: 'REGISTRO ' , p , ': ' , ((info at: 'registrado')
		ifTrue: [(info at: 'clsid') , ' ' , (info at: 'executavel' ifAbsent: ['?']) , ((info at: 'executavel_existe' ifAbsent: [false]) ifTrue: [''] ifFalse: [' (executável não existe)'])]
		ifFalse: ['não registrado'])].
checa value: 'Project e AutoCAD registrados (CLSIDFromProgID), sem abrir' value: [
	((Pg registrado: 'MSProject.Application') at: 'registrado') and: [((Pg registrado: 'AutoCAD.Application') at: 'registrado')]].
checa value: 'ProgID inexistente e Revit.Application respondem não registrado' value: [
	((Pg registrado: 'Nao.Existe.Application') at: 'registrado') not and: [((Pg registrado: 'Revit.Application') at: 'registrado') not]].
checa value: 'abrir ProgID inexistente dá erro em português' value: [
	x := [Pg abrir: 'Nao.Existe.Application'. 'sem erro'] on: ErroCom do: [:e | e messageText].
	anota value: 'ERRO ' , x.
	x includesSubString: 'não está registrado'].

"2. Excel: instância nova, 100 células numa chamada, fórmula, texto, erros, fecha sem salvar, confere o pid"
checa value: 'Excel abre instância própria e nova' value: [
	t := mede value: [xl := Pg abrir: 'Excel.Application'].
	anota value: 'MEDIDA Excel abrir: ' , t printString , ' ms (CoCreateInstance ' , xl abertoEmMs printString , ' ms, pid ' , xl pid printString , ')'.
	(W vivo: xl pid) and: [((antes at: 1) includes: xl pid) not]].
checa value: 'Excel invisível' value: [(xl ler: 'Visible') = false].
t := mede value: [x := xl ler: 'Version'].
anota value: 'MEDIDA Excel leitura simples (Version = ' , x printString , '): ' , t printString , ' ms'.
checa value: 'Excel grava e lê 100 células numa chamada (SAFEARRAY 2D)' value: [
	wb := xl Workbooks Add.
	ws := wb Worksheets: 1.
	rng := ws Range: 'A1:J10'.
	m := (1 to: 10) collect: [:i | (1 to: 10) collect: [:j | i - 1 * 10 + j]].
	t := mede value: [rng Value: m].
	anota value: 'MEDIDA Excel grava 100 células numa chamada: ' , t printString , ' ms'.
	t := mede value: [lido := rng Value].
	anota value: 'MEDIDA Excel lê 100 células numa chamada: ' , t printString , ' ms'.
	((lido at: 10) at: 10) = 100 and: [lido size = 10 and: [(lido at: 1) size = 10]]].
checa value: 'orientação linha x coluna (J1 = 10, A10 = 91)' value: [
	(ws Range: 'J1') Value = 10 and: [(ws Range: 'A10') Value = 91]].
checa value: 'fórmula em inglês (=SUM) dá 5050' value: [
	k1 := ws Range: 'K1'.
	k1 Formula: '=SUM(A1:J10)'.
	k1 Value = 5050].
checa value: 'texto com acento, booleano, vazio e fração ida e volta' value: [
	(ws Range: 'L1:L4') Value: #(#('ação € ü') #(true) #(nil) #(2.5)).
	x := (ws Range: 'L1:L4') Value.
	(x collect: [:linha | linha first]) = #('ação € ü' true nil 2.5)].
checa value: 'erro de célula vira o texto do Excel (#DIV/0!)' value: [
	(ws Range: 'M1') Formula: '=1/0'.
	(ws Range: 'M1') Value = '#DIV/0!'].
checa value: 'chamada pequena repetida' value: [
	ms100 := mede value: [1 to: 100 do: [:i | k1 Value]].
	anota value: 'MEDIDA 100 leituras de K1 Value (1 Invoke cada): ' , ms100 printString , ' ms (' , (ms100 / 100.0 roundTo: 0.01) printString , ' ms por chamada)'.
	t := mede value: [1 to: 100 do: [:i | (ws Range: 'A1') Value]].
	anota value: 'MEDIDA 100 x (ws Range: ''A1'') Value (2 Invoke + GetIDsOfNames): ' , t printString , ' ms'.
	ms100 < 2000].
checa value: '10.000 células (100 x 100) numa chamada' value: [
	grande := (1 to: 100) collect: [:i | (1 to: 100) collect: [:j | i * 1000 + j]].
	rng := ws Range: 'A20:CV119'.
	t := mede value: [rng Value: grande].
	r := mede value: [lido := rng Value].
	anota value: 'MEDIDA 10.000 células: grava ' , t printString , ' ms, lê ' , r printString , ' ms; SAFEARRAY de ' , (10000 * 24) printString , ' bytes; resposta impressa (printString) de ' , lido printString size printString , ' caracteres: ' , lido printString.
	lido = (grande collect: [:linha | linha collect: [:v | v asFloat]])].
checa value: 'resposta grande é curta por padrão (tabela: dimensões + começo) e o dado completo segue acessível' value: [
	lido printString size < 200 and: [lido contagem = 10000 and: [((lido at: 100) at: 100) = 100100]]].
checa value: 'data do COM ida e volta (DateAndTime numa célula)' value: [ | dt |
	dt := DateAndTime year: 2026 month: 12 day: 25 hour: 14 minute: 30 second: 15.
	(ws Range: 'N1') Value: dt.
	x := (ws Range: 'N1') Value.
	anota value: 'LIDO data: ' , x printString , ' (classe ' , x class name , ')'.
	(x isKindOf: DateAndTime) and: [x yearNumber = 2026 and: [x monthIndex = 12 and: [x dayOfMonth = 25 and: [x hour = 14 and: [x minute = 30 and: [x second = 15]]]]]]].
checa value: 'data escrita pelo Excel (=DATE) lida como DateAndTime' value: [
	(ws Range: 'N2') Formula: '=DATE(1999,2,28)+0.5'.
	(ws Range: 'N2') NumberFormat: 'dd/mm/yyyy hh:mm'.
	x := (ws Range: 'N2') Value.
	anota value: 'LIDO =DATE: ' , x printString.
	(x isKindOf: DateAndTime) and: [x yearNumber = 1999 and: [x monthIndex = 2 and: [x dayOfMonth = 28 and: [x hour = 12]]]]].
checa value: 'texto com acento e emoji ida e volta' value: [ | e |
	e := 'Ação ç ã é 😀 fim'.
	(ws Range: 'N3') Value: e.
	x := (ws Range: 'N3') Value.
	anota value: 'LIDO emoji: ' , x printString , ' (' , x size printString , ' caracteres)'.
	x = e].
checa value: 'erro do COM em português, numa linha, com HRESULT' value: [
	x := [(ws Range: 'XYZ!!') Value. 'sem erro'] on: ErroCom do: [:e | e messageText].
	anota value: 'ERRO ' , x.
	(x includesSubString: '0x800A03EC') and: [(x includes: Character lf) not]].
checa value: 'membro inexistente: erro claro' value: [
	x := [wb NaoExiste. 'sem erro'] on: ErroCom do: [:e | e messageText].
	anota value: 'ERRO ' , x.
	x includesSubString: '''NaoExiste'' não existe'].
checa value: 'Release uma vez só (soltar duas vezes não cai; depois recusa)' value: [
	n := Com objetosVivos.
	x := ws Range: 'A1'.
	x soltar. x soltar.
	r := [x Value. 'sem erro'] on: ErroCom do: [:e | e messageText].
	Com objetosVivos = n and: [r includesSubString: 'já foi solto']].
checa value: 'procurador coletado solta a referência (finalização)' value: [
	n := Com objetosVivos.
	1 to: 60 do: [:i | ws Range: 'A1'].
	vivos := Com objetosVivos.
	Smalltalk garbageCollect. (Delay forMilliseconds: 300) wait. Smalltalk garbageCollect. (Delay forMilliseconds: 300) wait.
	anota value: 'MEDIDA objetos COM vivos: antes ' , n printString , ', com 60 a mais ' , vivos printString , ', depois da coleta ' , Com objetosVivos printString.
	vivos >= (n + 60) and: [Com objetosVivos <= (n + 2)]].
checa value: 'printString curto' value: [ws printString size < 80 and: [ws printString beginsWith: 'com _Worksheet']].
checa value: 'Excel fecha sem salvar, sai sem forçar e o pid some' value: [
	wb Close: false.
	r := xl fechar.
	anota value: 'MEDIDA Excel fechar: ' , (r at: 'ms') printString , ' ms, saiu ' , (r at: 'saiu') printString , ', forçado ' , (r at: 'forcado') printString , ', problemas ' , (r at: 'problemas') printString.
	(r at: 'saiu') and: [(r at: 'forcado') not and: [(W vivo: xl pid) not]]].
checa value: 'programa fechado e procurador antigo recusam mensagem' value: [
	([xl Workbooks. false] on: ErroCom do: [:e | e messageText includesSubString: 'já foi fechado'])
		and: [[ws Name. false] on: ErroCom do: [:e | e messageText includesSubString: 'já foi solto']]].
anota value: 'MEDIDA memória da VM depois do Excel: ' , memoria value.

"3. Word"
checa value: 'Word de ponta a ponta' value: [
	t := mede value: [wd := Pg abrir: 'Word.Application'].
	anota value: 'MEDIDA Word abrir: ' , t printString , ' ms (pid ' , wd pid printString , ')'.
	t := mede value: [x := wd ler: 'Version'].
	anota value: 'MEDIDA Word leitura simples (Version = ' , x printString , '): ' , t printString , ' ms'.
	doc := wd Documents Add.
	doc Content Text: 'Parágrafo de teste do Imperium.'.
	lido := doc Content Text.
	anota value: 'LIDO Word: ' , lido printString.
	doc Close: 0.
	r := wd fechar.
	anota value: 'MEDIDA Word fechar: ' , (r at: 'ms') printString , ' ms, forçado ' , (r at: 'forcado') printString.
	(lido beginsWith: 'Parágrafo de teste do Imperium.') and: [(r at: 'saiu') and: [(W vivo: wd pid) not]]].

"4. PowerPoint (instância única: com o do usuário aberto, só a recusa é testada)"
(Com pidsDe: 'POWERPNT.EXE') notEmpty
	ifTrue: [
		anota value: 'PULADO PowerPoint de ponta a ponta: POWERPNT.EXE já estava aberto (instância única); testada só a recusa'.
		checa value: 'PowerPoint aberto pelo usuário: abrir recusa sem tocar nele' value: [
			x := [Pg abrir: 'PowerPoint.Application'. 'sem erro'] on: ErroCom do: [:e | e messageText].
			anota value: 'ERRO ' , x.
			x includesSubString: 'instância única']]
	ifFalse: [
		checa value: 'PowerPoint de ponta a ponta (apresentação sem janela)' value: [
			t := mede value: [pp := Pg abrir: 'PowerPoint.Application'].
			anota value: 'MEDIDA PowerPoint abrir: ' , t printString , ' ms (pid ' , pp pid printString , ')'.
			pres := pp Presentations chamar: 'Add' com: #() nomeados: (Dictionary new at: 'WithWindow' put: 0; yourself).
			sl := pres Slides Add: 1 with: 1.
			tr := (sl Shapes Item: 1) TextFrame TextRange.
			tr Text: 'Slide de teste do Imperium'.
			lido := tr Text.
			anota value: 'LIDO PowerPoint: ' , lido printString.
			t := mede value: [x := pp ler: 'Version'].
			anota value: 'MEDIDA PowerPoint leitura simples (Version = ' , x printString , '): ' , t printString , ' ms'.
			"recusa do PowerPoint já aberto: com esta instância viva, abrir outro tem de recusar sem tocar nela"
			x := [Pg abrir: 'PowerPoint.Application'. 'sem erro'] on: ErroCom do: [:e | e messageText].
			anota value: 'ERRO (recusa com PowerPoint aberto) ' , x.
			(x includesSubString: 'instância única') ifFalse: [lido := 'recusa falhou: ' , x].
			r := pp fechar.
			anota value: 'MEDIDA PowerPoint fechar: ' , (r at: 'ms') printString , ' ms, forçado ' , (r at: 'forcado') printString , ', fechados ' , (r at: 'fechados') printString.
			lido = 'Slide de teste do Imperium' and: [(r at: 'saiu') and: [(W vivo: pp pid) not]]]].

checa value: 'nenhum objeto COM nem programa ficou aberto' value: [
	(Com estado at: 'objetos') = 0 and: [(Com estado at: 'programas') = 0]].

"5. desligamento (antes de salvar a imagem): shutDown: fecha o que estiver aberto"
checa value: 'shutDown: (o que o Cuis chama antes de salvar) fecha o Excel aberto e solta tudo' value: [
	xl := Pg abrir: 'Excel.Application'.
	(xl Workbooks Add Worksheets: 1) Name.
	Com shutDown: false.
	(W vivo: xl pid) not and: [(Com estado at: 'objetos') = 0 and: [(Com estado at: 'iniciado') = false]]].

"6. partida da imagem: registro zerado sem Release (ponteiro falso: se fosse chamado, a VM cairia)"
checa value: 'partida da imagem zera o registro sem chamar Release' value: [
	n := Com geracao.
	c := Com registra: 16r12345678 dono: nil.
	Com startUp: true.
	c ponteiro isNil and: [Com objetosVivos = 0 and: [Com geracao = (n + 1)]]].

"7. Revit pelo RevitBridge (nunca abre o Revit)"
(Rv responde)
	ifTrue: [
		checa value: 'RevitBridge responde ao estado (só leitura)' value: [(Rv estado) includesKey: 'doc'].
		anota value: 'REVIT bridge no ar na porta ' , Rv padrao porta printString]
	ifFalse: [
		checa value: 'RevitBridge fora do ar devolve erro claro em português' value: [
			x := [Rv estado. 'sem erro'] on: (Smalltalk at: #ImperiumRevitErro) do: [:e | e messageText].
			anota value: 'REVIT ' , x.
			x beginsWith: 'RevitBridge fora do ar']].

"8. Python como ilha externa, pela ponte de processos, sem arquivo .py"
Py fechar.
py := Py padrao.
t0 := Time millisecondClockValue.
checa value: 'Python avalia 1+2 (processo novo pela ponte)' value: [(Py avaliar: '1+2') = 3].
anota value: 'MEDIDA Python, 1 pedido (processo novo): ' , (Time millisecondClockValue - t0) printString , ' ms'.
checa value: 'Python sem arquivo .py (código por -c, pedido pela entrada padrão)' value: [
	x := py ultimaSaida linhaDeComando.
	(x includesSubString: ' -c ') and: [(x asLowercase includesSubString: '.py"') not and: [(x asLowercase includesSubString: '.py ') not]]].
checa value: 'Python: texto com acento ida e volta' value: [(Py avaliar: '''ação € ü''.upper()') = 'AÇÃO € Ü'].
checa value: 'Python executar devolve a última expressão' value: [(Py executar: 'x = 10
y = x * 2
y + 1') = 21].
checa value: 'Python: estado não passa de um pedido ao outro (processo novo)' value: [
	x := [Py avaliar: 'x'. 'sem erro'] on: ErroPy do: [:e | e messageText].
	x beginsWith: 'NameError'].
checa value: 'Python: dicionário e lista viram objetos do Smalltalk' value: [
	r := Py avaliar: '{"a": [1, 2.5, None, True], "b": "c"}'.
	((r at: 'a') = #(1 2.5 nil true)) and: [(r at: 'b') = 'c']].
checa value: 'Python: número pequeno e grande voltam como Float' value: [
	((Py avaliar: '1e-5') = 1.0e-5) and: [(Py avaliar: '1e20') isFloat]].
checa value: 'Python: erro volta em uma linha' value: [
	x := [Py avaliar: '1/0'. 'sem erro'] on: ErroPy do: [:e | e messageText].
	(x beginsWith: 'ZeroDivisionError') and: [(x includes: Character lf) not]].
checa value: 'Python: avaliar com nomes do Smalltalk' value: [
	(py avaliar: 'a * b' com: (Dictionary new at: 'a' put: 6; at: 'b' put: 7; yourself)) = 42].
checa value: 'Python: lote de 100 num processo só, com estado dentro do lote' value: [
	t := mede value: [lote := py emLote: [:p | p executar: 'k = 2'. 1 to: 100 do: [:i | p avaliar: i printString , ' * k']]].
	anota value: 'MEDIDA Python, lote de 100 pedidos (1 processo): ' , t printString , ' ms'.
	lote size = 101 and: [lote last = 200]].
t := mede value: [1 to: 5 do: [:i | Py avaliar: i printString]].
anota value: 'MEDIDA Python, 5 pedidos avulsos: ' , t printString , ' ms (' , (t // 5) printString , ' ms cada)'.
checa value: 'Python: script com acento (nome e texto)' value: [(Py executar: 'café = "açúcar ã"
café.upper()') = 'AÇÚCAR Ã'].
checa value: 'Python: erro com rastro curto (função e linha)' value: [
	x := [Py executar: 'def f(a):
    return a / 0
f(1)'. 'sem erro'] on: ErroPy do: [:e | e messageText].
	anota value: 'ERRO Python ' , x.
	(x beginsWith: 'ZeroDivisionError') and: [x includesSubString: 'rastro: topo:3 > f:2']].
checa value: 'Python: saída grande cortada (print de 300.000 caracteres)' value: [
	x := Py executar: 'for i in range(3000):
    print("x" * 99)
len("ok")'.
	anota value: 'MEDIDA Python, impressão: ' , py impressaoTotal printString , ' caracteres, guardados ' , py impressao size printString.
	x = 2 and: [py impressaoTotal = 300000 and: [py impressao size = 4000]]].
checa value: 'Python: tempo esgotado encerra e avisa em português' value: [
	py limite: 2.
	t := mede value: [x := [Py executar: 'while True: pass'. 'sem erro'] on: ErroPy do: [:e | e messageText]].
	py limite: 60.
	anota value: 'ERRO Python ' , x , ' (em ' , t printString , ' ms)'.
	(x includesSubString: 'passou do limite de 2 s') and: [t < 10000]].
checa value: 'Python: o objeto do repr volta como texto' value: [
	x := Py avaliar: 'object()'.
	x isString and: [x beginsWith: '<object object']].
] ensure: [
	Com fechaTudo.
	depois := exes collect: [:e | Com pidsDe: e].
	anota value: 'PIDS DEPOIS ' , (exes with: depois collect: [:e :p | e , ' ' , p printString]) printString.
	checa value: 'nada sobrou: pids de EXCEL, WINWORD e POWERPNT iguais aos de antes' value: [
		(depois with: antes collect: [:d :a | (d reject: [:p | a includes: p]) isEmpty]) allSatisfy: [:b | b]].
	mem1 := memoria value.
	anota value: 'MEDIDA memória da VM no fim: ' , mem1 , ' (antes do COM: ' , mem0 , ')'.
	anota value: 'OK ' , ok printString , ' / FALHA ' , falha printString].
