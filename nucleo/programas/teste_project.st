"Teste do MS Project de verdade (instância própria, invisível). Projeto novo, 5 tarefas término-início, recálculo, datas e caminho crítico,
 grava um .mpp NOVO em %LOCALAPPDATA%\imperium_trabalho\imperium_C\, fecha, reabre (só leitura) e confere, fecha sem salvar.
 Project já aberto pelo usuário: pula (o Project reaproveita a instância aberta) e anota.
 Placar em resultado_project.txt.   Rodar: roda_cuis.ps1 -Script nucleo\programas\teste_project.st -Imagem agente_C -Recriar -Limite 300"
| W Com Pg arq anota ok falha checa mede t prj p tasks tk r x caminho antes depois pasta nome fim5 |
Compiler evaluate: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\programas\carrega.st') asFileEntry fileContents.
W := Smalltalk at: #ImperiumWin32. Com := Smalltalk at: #ImperiumCom. Pg := Smalltalk at: #ImperiumPrograma.
pasta := (W variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_C'.
arq := pasta asDirectoryEntry // 'resultado_project.txt'.
arq forceWriteStreamDo: [:s | s nextPutAll: 'teste do MS Project ' , DateAndTime now printString; newLine].
anota := [:texto | arq appendStreamDo: [:s | s nextPutAll: texto asString; newLine]].
ok := 0. falha := 0.
checa := [:n :bloco | | v |
	v := [bloco value] on: Error do: [:e | 'ERRO ' , e class name , ': ' , e messageText asString].
	v == true
		ifTrue: [ok := ok + 1. anota value: 'ok     ' , n]
		ifFalse: [falha := falha + 1. anota value: 'FALHOU ' , n , ' -> ' , v printString]].
mede := [:bloco | | t1 | t1 := Time millisecondClockValue. bloco value. Time millisecondClockValue - t1].
antes := Com pidsDe: 'WINPROJ.EXE'.
anota value: 'PIDS ANTES WINPROJ.EXE ' , antes printString.
nome := 'teste_imperium_' , (DateAndTime now printString select: [:c | c isDigit]) , '.mpp'.
caminho := pasta , '\' , nome.
antes notEmpty ifTrue: [
	anota value: 'PULADO: o MS Project já estava aberto (pid ' , antes first printString , '); ele reaproveita a instância aberta, então não foi usado nem fechado'.
	checa value: 'Project aberto pelo usuário: abrir recusa sem tocar nele' value: [
		x := [Pg abrir: 'MSProject.Application'. 'sem erro'] on: (Smalltalk at: #ImperiumComErro) do: [:e | e messageText].
		x includesSubString: 'instância única']]
ifFalse: [[
checa value: 'Project abre instância própria e nova, invisível' value: [
	t := mede value: [prj := Pg abrir: 'MSProject.Application'].
	anota value: 'MEDIDA Project subir: ' , t printString , ' ms (pid ' , prj pid printString , ')'.
	(W vivo: prj pid) and: [(antes includes: prj pid) not and: [(prj ler: 'Visible') = false]]].
t := mede value: [x := prj ler: 'Version'].
anota value: 'MEDIDA Project leitura simples (Version = ' , x printString , '): ' , t printString , ' ms'.
checa value: 'projeto novo com 5 tarefas término-início e início em 04/01/2027' value: [
	prj FileNew.
	p := prj ActiveProject.
	p ProjectStart: (DateAndTime year: 2027 month: 1 day: 4 hour: 8 minute: 0 second: 0).
	tasks := p Tasks.
	1 to: 5 do: [:i |
		tk := tasks Add: 'Tarefa ' , i printString , ' ação'.
		tk Duration: i * 480.
		i > 1 ifTrue: [tk Predecessors: (i - 1) printString]].
	prj CalculateProject.
	anota value: 'LIDO tarefas: ' , tasks Count printString , ', tarefa 5 = ' , (tasks item: 5) Name printString , ', predecessoras ' , (tasks item: 5) Predecessors printString.
	tasks Count = 5 and: [(tasks item: 5) Name = 'Tarefa 5 ação']].
checa value: 'recálculo: datas lidas (DateAndTime) e término em 22/01/2027' value: [
	fim5 := (tasks item: 5) Finish.
	anota value: 'LIDO início do projeto ' , p ProjectStart printString , ', início T1 ' , (tasks item: 1) Start printString , ', término T5 ' , fim5 printString , ', término do projeto ' , p ProjectFinish printString.
	(fim5 isKindOf: DateAndTime) and: [fim5 yearNumber = 2027 and: [fim5 monthIndex = 1 and: [fim5 dayOfMonth = 22]]]].
checa value: 'caminho crítico: as 5 tarefas da cadeia são críticas' value: [
	x := (1 to: 5) collect: [:i | (tasks item: i) Critical].
	anota value: 'LIDO crítico: ' , x printString.
	x allSatisfy: [:c | c == true]].
checa value: 'grava o .mpp de teste (arquivo novo na pasta do agente)' value: [
	caminho asFileEntry exists ifTrue: [self error: 'o arquivo de teste já existia'].
	t := mede value: [prj chamar: 'FileSaveAs' com: #() nomeados: (Dictionary new at: 'Name' put: caminho; yourself)].
	anota value: 'MEDIDA Project gravar .mpp: ' , t printString , ' ms; ' , caminho asFileEntry fileSize printString , ' bytes'.
	caminho asFileEntry exists].
checa value: 'fecha, reabre só leitura e confere tarefas, nome com acento e término' value: [
	prj chamar: 'FileClose' com: #(0).
	t := mede value: [prj chamar: 'FileOpenEx' com: #() nomeados: (Dictionary new at: 'Name' put: caminho; at: 'ReadOnly' put: true; yourself)].
	anota value: 'MEDIDA Project reabrir: ' , t printString , ' ms'.
	p := prj ActiveProject.
	tasks := p Tasks.
	tasks Count = 5 and: [(tasks item: 5) Name = 'Tarefa 5 ação' and: [(tasks item: 5) Finish = fim5]]].
checa value: 'Project fecha sem salvar e o pid some' value: [
	r := prj fechar.
	anota value: 'MEDIDA Project fechar: ' , (r at: 'ms') printString , ' ms, saiu ' , (r at: 'saiu') printString , ', forçado ' , (r at: 'forcado') printString , ', problemas ' , (r at: 'problemas') printString.
	(r at: 'saiu') and: [(W vivo: prj pid) not]].
] ensure: [Com fechaTudo]].
depois := Com pidsDe: 'WINPROJ.EXE'.
anota value: 'PIDS DEPOIS WINPROJ.EXE ' , depois printString.
checa value: 'nada sobrou: nenhum WINPROJ novo' value: [(depois reject: [:q | antes includes: q]) isEmpty].
anota value: 'OK ' , ok printString , ' / FALHA ' , falha printString.
