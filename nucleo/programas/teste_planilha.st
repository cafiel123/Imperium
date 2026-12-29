"Teste da fonte 'planilha' da linguagem de texto simples (ImperiumLinguagem). Roda numa imagem que já tem a linguagem (cópia da final):
 recarrega o pacote programas (cadastra a fonte), cria uma .xlsx NOVA em %LOCALAPPDATA%\imperium_trabalho\imperium_C\ com um Excel próprio,
 consulta pela frase e pela ficha, confere que o arquivo não mudou (aberto só leitura) e que não sobrou Excel.
 Placar em resultado_planilha.txt.   Rodar: roda_cuis.ps1 -Script nucleo\programas\teste_planilha.st -Imagem final_c -Limite 300"
| W Com Pg L arq anota ok falha checa mede t r x xl wb ws caminho pasta antes depois aba tam0 data0 |
Compiler evaluate: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\programas\carrega.st') asFileEntry fileContents.
W := Smalltalk at: #ImperiumWin32. Com := Smalltalk at: #ImperiumCom. Pg := Smalltalk at: #ImperiumPrograma.
L := Smalltalk at: #ImperiumLinguagem ifAbsent: [nil].
pasta := (W variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_C'.
arq := pasta asDirectoryEntry // 'resultado_planilha.txt'.
arq forceWriteStreamDo: [:s | s nextPutAll: 'teste da fonte planilha ' , DateAndTime now printString; newLine].
anota := [:texto | arq appendStreamDo: [:s | s nextPutAll: texto asString; newLine]].
ok := 0. falha := 0.
checa := [:n :bloco | | v |
	v := [bloco value] on: Error do: [:e | 'ERRO ' , e class name , ': ' , e messageText asString].
	v == true
		ifTrue: [ok := ok + 1. anota value: 'ok     ' , n]
		ifFalse: [falha := falha + 1. anota value: 'FALHOU ' , n , ' -> ' , v printString]].
mede := [:bloco | | t1 | t1 := Time millisecondClockValue. bloco value. Time millisecondClockValue - t1].
antes := Com pidsDe: 'EXCEL.EXE'.
anota value: 'PIDS ANTES EXCEL.EXE ' , antes printString.
caminho := pasta , '\teste_imperium_' , (DateAndTime now printString select: [:c | c isDigit]) , '.xlsx'.
[
checa value: 'a linguagem está na imagem e a fonte planilha foi cadastrada pelo carrega.st' value: [
	L notNil and: [L fontes includesKey: 'planilha']].
antes notEmpty
	ifTrue: [anota value: 'PULADO: já havia Excel aberto (' , antes printString , '); o teste não abre outro ao lado (conservador)']
	ifFalse: [
checa value: 'cria a .xlsx de teste (arquivo novo) com um Excel próprio' value: [
	caminho asFileEntry exists ifTrue: [self error: 'o arquivo de teste já existia'].
	xl := Pg abrir: 'Excel.Application'.
	wb := xl Workbooks Add.
	ws := wb Worksheets: 1.
	aba := ws Name.
	(ws Range: 'A1:C6') Value: #(#('item' 'valor' 'local') #('aço' 12 'Bloco A') #('concreto' 40 'Bloco B') #('areia' 7 'Bloco A') #('brita' 25 'Bloco C') #('cimento' 18 'Bloco A')).
	wb SaveAs: caminho.
	wb Close: false.
	r := xl fechar.
	tam0 := caminho asFileEntry fileSize.
	data0 := caminho asFileEntry modificationTime.
	anota value: 'LIDO planilha criada: aba ' , aba printString , ', ' , tam0 printString , ' bytes'.
	caminho asFileEntry exists and: [r at: 'saiu']].
checa value: 'frase: da planilha, onde valor > 10, ordenado por valor decrescente' value: [ | i1 i2 i3 i4 |
	t := mede value: [r := L rodar: 'da planilha "' , caminho , '", onde valor > 10, ordenado por valor decrescente'].
	anota value: 'MEDIDA consulta pela frase (sobe o Excel, lê e fecha): ' , t printString , ' ms; resposta de ' , r size printString , ' caracteres'.
	anota value: 'RESPOSTA ' , (r copyReplaceAll: (String with: Character lf) with: ' / ').
	i1 := r indexOfSubCollection: 'concreto' startingAt: 1 ifAbsent: [0].
	i2 := r indexOfSubCollection: 'brita' startingAt: 1 ifAbsent: [0].
	i3 := r indexOfSubCollection: 'cimento' startingAt: 1 ifAbsent: [0].
	i4 := r indexOfSubCollection: 'aço' startingAt: 1 ifAbsent: [0].
	(i1 > 0 and: [i1 < i2 and: [i2 < i3 and: [i3 < i4]]]) and: [(r includesSubString: 'areia') not]].
checa value: 'frase: soma por condição de texto (Bloco A = 37)' value: [
	r := L rodar: 'da planilha "' , caminho , '", onde local = "Bloco A", some valor'.
	anota value: 'RESPOSTA ' , (r copyReplaceAll: (String with: Character lf) with: ' / ').
	r includesSubString: '37'].
checa value: 'ficha: fonte planilha com aba nomeada, onde e contar' value: [
	r := L rodar: 'fonte: planilha "' , caminho , '|' , aba , '"
onde: valor >= 18
contar: sim'.
	anota value: 'RESPOSTA ' , (r copyReplaceAll: (String with: Character lf) with: ' / ').
	r includesSubString: '3'].
checa value: 'explicar não abre o Excel e descreve a fonte' value: [
	x := Com pidsDe: 'EXCEL.EXE'.
	r := L explicar: 'da planilha "' , caminho , '", onde valor > 10'.
	anota value: 'EXPLICA ' , (r copyReplaceAll: (String with: Character lf) with: ' / ').
	(r asLowercase includesSubString: 'planilha') and: [(Com pidsDe: 'EXCEL.EXE') = x]].
checa value: 'planilha que não existe: erro em português, numa linha' value: [
	r := L rodar: 'da planilha "' , pasta , '\nao_existe.xlsx", onde valor > 1'.
	anota value: 'RESPOSTA ' , r.
	(r includesSubString: 'não existe') and: [(r includes: Character lf) not]].
checa value: 'a .xlsx não mudou (aberta só leitura) e nenhum Excel ficou aberto' value: [
	caminho asFileEntry fileSize = tam0 and: [caminho asFileEntry modificationTime = data0 and: [(Com pidsDe: 'EXCEL.EXE') isEmpty]]]]
] ensure: [Com fechaTudo].
depois := Com pidsDe: 'EXCEL.EXE'.
anota value: 'PIDS DEPOIS EXCEL.EXE ' , depois printString.
checa value: 'nada sobrou: nenhum EXCEL novo' value: [(depois reject: [:q | antes includes: q]) isEmpty].
anota value: 'OK ' , ok printString , ' / FALHA ' , falha printString.
