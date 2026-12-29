"Teste do AutoCAD de verdade (instância própria). Desenho novo, camada, linha, polilinha fechada, texto com acento, leitura de
 comprimento, área e contagem por camada, grava um .dwg NOVO em %LOCALAPPDATA%\imperium_trabalho\imperium_C\, reabre e confere, fecha sem salvar.
 AutoCAD já aberto: pula (ele pode se anexar à instância aberta) e anota. Pontos vão como SAFEARRAY de double (ImperiumCom duplos:).
 Placar em resultado_autocad.txt.   Rodar: roda_cuis.ps1 -Script nucleo\programas\teste_autocad.st -Imagem agente_C -Recriar -Limite 500"
| W Com Pg arq anota ok falha checa mede t acad doc ms ln pl tx r x caminho antes depois pasta nome porCamada doc2 |
Compiler evaluate: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\programas\carrega.st') asFileEntry fileContents.
W := Smalltalk at: #ImperiumWin32. Com := Smalltalk at: #ImperiumCom. Pg := Smalltalk at: #ImperiumPrograma.
pasta := (W variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_C'.
arq := pasta asDirectoryEntry // 'resultado_autocad.txt'.
arq forceWriteStreamDo: [:s | s nextPutAll: 'teste do AutoCAD ' , DateAndTime now printString; newLine].
anota := [:texto | arq appendStreamDo: [:s | s nextPutAll: texto asString; newLine]].
ok := 0. falha := 0.
checa := [:n :bloco | | v |
	v := [bloco value] on: Error do: [:e | 'ERRO ' , e class name , ': ' , e messageText asString].
	v == true
		ifTrue: [ok := ok + 1. anota value: 'ok     ' , n]
		ifFalse: [falha := falha + 1. anota value: 'FALHOU ' , n , ' -> ' , v printString]].
mede := [:bloco | | t1 | t1 := Time millisecondClockValue. bloco value. Time millisecondClockValue - t1].
porCamada := [:espaco | | d |
	d := Dictionary new.
	espaco itens do: [:e | | k | k := e Layer. d at: k put: (d at: k ifAbsent: [0]) + 1. e soltar].
	d].
antes := Com pidsDe: 'acad.exe'.
anota value: 'PIDS ANTES acad.exe ' , antes printString.
nome := 'teste_imperium_' , (DateAndTime now printString select: [:c | c isDigit]) , '.dwg'.
caminho := pasta , '\' , nome.
antes notEmpty ifTrue: [
	anota value: 'PULADO: o AutoCAD já estava aberto (pid ' , antes first printString , '); ele pode se anexar à instância aberta, então não foi usado nem fechado'.
	checa value: 'AutoCAD aberto pelo usuário: abrir recusa sem tocar nele' value: [
		x := [Pg abrir: 'AutoCAD.Application'. 'sem erro'] on: (Smalltalk at: #ImperiumComErro) do: [:e | e messageText].
		x includesSubString: 'instância única']]
ifFalse: [[
checa value: 'AutoCAD abre instância própria e nova' value: [
	t := mede value: [acad := Pg abrir: 'AutoCAD.Application'].
	anota value: 'MEDIDA AutoCAD subir: ' , t printString , ' ms (pid ' , acad pid printString , ')'.
	(W vivo: acad pid) and: [(antes includes: acad pid) not]].
t := mede value: [x := acad ler: 'Version'].
anota value: 'MEDIDA AutoCAD leitura simples (Version = ' , x printString , '): ' , t printString , ' ms; visível ' , ([acad ler: 'Visible'] on: Error do: [:e | '?']) printString.
checa value: 'desenho novo, camada, linha, polilinha fechada e texto com acento' value: [
	doc := acad Documents Add.
	ms := doc ModelSpace.
	doc Layers Add: 'IMPERIUM_TESTE'.
	ln := ms AddLine: (Com duplos: #(0 0 0)) with: (Com duplos: #(300 400 0)).
	ln Layer: 'IMPERIUM_TESTE'.
	pl := ms AddLightWeightPolyline: (Com duplos: #(0 0 100 0 100 50 0 50)).
	pl Closed: true.
	pl Layer: 'IMPERIUM_TESTE'.
	tx := ms AddText: 'Ação de teste é ç ã' with: (Com duplos: #(10 10 0)) with: 2.5.
	anota value: 'LIDO entidades: ' , ms Count printString , ' (' , ln ObjectName , ', ' , pl ObjectName , ', ' , tx ObjectName , ')'.
	ms Count = 3].
checa value: 'leitura: comprimento da linha 500, polilinha área 5000 e perímetro 300, texto' value: [
	anota value: 'LIDO linha ' , ln Length printString , ', área ' , pl Area printString , ', perímetro ' , pl Length printString , ', texto ' , tx TextString printString , ', pontos da polilinha ' , pl Coordinates printString.
	(ln Length - 500) abs < 1.0e-6 and: [(pl Area - 5000) abs < 1.0e-6 and: [(pl Length - 300) abs < 1.0e-6 and: [tx TextString = 'Ação de teste é ç ã']]]].
checa value: 'contagem por camada (2 em IMPERIUM_TESTE, 1 na 0)' value: [
	x := porCamada value: ms.
	anota value: 'LIDO por camada: ' , x printString.
	(x at: 'IMPERIUM_TESTE' ifAbsent: [0]) = 2 and: [(x at: '0' ifAbsent: [0]) = 1]].
checa value: 'grava o .dwg de teste (arquivo novo na pasta do agente)' value: [
	caminho asFileEntry exists ifTrue: [self error: 'o arquivo de teste já existia'].
	t := mede value: [doc SaveAs: caminho].
	anota value: 'MEDIDA AutoCAD gravar .dwg: ' , t printString , ' ms; ' , caminho asFileEntry fileSize printString , ' bytes'.
	caminho asFileEntry exists].
checa value: 'fecha, reabre e confere entidades, camada e texto' value: [
	ln soltar. pl soltar. tx soltar. ms soltar.
	doc Close: false.
	t := mede value: [doc2 := acad Documents Open: caminho].
	anota value: 'MEDIDA AutoCAD reabrir: ' , t printString , ' ms'.
	ms := doc2 ModelSpace.
	x := porCamada value: ms.
	r := (ms itens collect: [:e | e ObjectName]) asArray.
	anota value: 'LIDO reaberto: ' , ms Count printString , ' entidades ' , r printString , ', por camada ' , x printString.
	ms Count = 3 and: [(x at: 'IMPERIUM_TESTE' ifAbsent: [0]) = 2 and: [r includes: 'AcDbText']]].
checa value: 'AutoCAD fecha sem salvar e o pid some' value: [
	ms soltar.
	doc2 Close: false.
	r := acad fechar.
	anota value: 'MEDIDA AutoCAD fechar: ' , (r at: 'ms') printString , ' ms, saiu ' , (r at: 'saiu') printString , ', forçado ' , (r at: 'forcado') printString , ', fechados ' , (r at: 'fechados') printString , ', problemas ' , (r at: 'problemas') printString.
	(r at: 'saiu') and: [(W vivo: acad pid) not]].
] ensure: [Com fechaTudo]].
depois := Com pidsDe: 'acad.exe'.
anota value: 'PIDS DEPOIS acad.exe ' , depois printString.
checa value: 'nada sobrou: nenhum acad.exe novo' value: [(depois reject: [:q | antes includes: q]) isEmpty].
anota value: 'OK ' , ok printString , ' / FALHA ' , falha printString.
