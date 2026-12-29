"Teste do Revit de verdade pelo RevitBridge (ImperiumRevit). O Imperium não abre o Revit: quem roda o teste sobe uma instância própria antes
 (abre_instancia_opcional.ps1 -Porta 47105, do RevitBridge) e passa a porta e o pid dela como argumentos.
 Projeto NOVO pelo template, gravado em %LOCALAPPDATA%\imperium_trabalho\imperium_C\; nível e parede criados e lidos de volta; ensaio que desfaz; sai sem salvar.
 Placar em resultado_revit.txt.   Rodar: roda_cuis.ps1 -Script nucleo\programas\teste_revit.st -Imagem agente_C -Recriar -Limite 400 47105 <pid do Revit>"
| W Rv ErroRv arq anota ok falha checa mede t r x args porta pid pasta caminho modelo niveis paredes fim |
"Na imagem final o pacote já está carregado: testa o código que está nela (só carrega numa imagem limpa)."
(Smalltalk includesKey: #ImperiumCom) ifFalse: [Compiler evaluate: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\programas\carrega.st') asFileEntry fileContents].
W := Smalltalk at: #ImperiumWin32. Rv := Smalltalk at: #ImperiumRevit. ErroRv := Smalltalk at: #ImperiumRevitErro.
args := Smalltalk startUpScriptArguments.
porta := (args at: 1 ifAbsent: ['47105']) asNumber.
pid := (args at: 2 ifAbsent: ['0']) asNumber.
pasta := (W variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_C'.
arq := pasta asDirectoryEntry // 'resultado_revit.txt'.
arq forceWriteStreamDo: [:s | s nextPutAll: 'teste do Revit ' , DateAndTime now printString , ' porta ' , porta printString , ' pid ' , pid printString; newLine].
anota := [:texto | arq appendStreamDo: [:s | s nextPutAll: texto asString; newLine]].
ok := 0. falha := 0.
checa := [:n :bloco | | v |
	v := [bloco value] on: Error do: [:e | 'ERRO ' , e class name , ': ' , e messageText asString].
	v == true
		ifTrue: [ok := ok + 1. anota value: 'ok     ' , n]
		ifFalse: [falha := falha + 1. anota value: 'FALHOU ' , n , ' -> ' , v printString]].
mede := [:bloco | | t1 | t1 := Time millisecondClockValue. bloco value. Time millisecondClockValue - t1].
caminho := pasta , '\teste_imperium_' , (DateAndTime now printString select: [:c | c isDigit]) , '.rvt'.
modelo := 'C:\ProgramData\Autodesk\RVT 2025\Templates\Default_M_PTB.rte'.
niveis := 'new FilteredElementCollector(doc).OfClass(typeof(Level)).GetElementCount()'.
paredes := 'new FilteredElementCollector(doc).OfClass(typeof(Wall)).Cast<Wall>().Sum(w => Cm(((LocationCurve)w.Location).Curve.Length))'.
checa value: 'a instância testada é a que o teste abriu (pid vivo)' value: [pid > 0 and: [W vivo: pid]].
Rv porta: porta.
checa value: 'RevitBridge responde ao ping' value: [
	t := mede value: [x := Rv padrao responde].
	anota value: 'MEDIDA Revit ping: ' , t printString , ' ms'.
	x].
checa value: 'versão do Revit (leitura simples)' value: [
	t := mede value: [x := Rv padrao versao].
	anota value: 'MEDIDA Revit leitura simples (versão = ' , x , '): ' , t printString , ' ms'.
	x beginsWith: '2025'].
checa value: 'estado (só leitura) responde em uma resposta curta' value: [
	x := Rv estado.
	anota value: 'LIDO estado: chaves ' , x keys asSortedCollection asArray printString.
	x isKindOf: Dictionary].
checa value: 'projeto novo pelo template (arquivo novo na pasta do agente)' value: [
	t := mede value: [x := Rv padrao novoProjeto: caminho modelo: modelo].
	anota value: 'MEDIDA Revit projeto novo: ' , t printString , ' ms -> ' , (x at: 'title' ifAbsent: ['?']) printString.
	caminho asFileEntry exists and: [(Rv padrao versao) includesSubString: 'teste_imperium_']].
checa value: 'consulta C# sem transação (níveis do template)' value: [
	x := Rv consultar: niveis.
	anota value: 'LIDO níveis no template: ' , x printString.
	x isInteger and: [x > 0]].
checa value: 'cria um nível e uma parede de 5 m e lê de volta' value: [ | n0 |
	n0 := Rv consultar: niveis.
	t := mede value: [r := Rv executar: 'Level.Create(doc, Ft(300)).Name'].
	anota value: 'MEDIDA Revit criar nível: ' , t printString , ' ms -> ' , (r at: 'result' ifAbsent: [nil]) printString.
	r := Rv executar: 'Wall.Create(doc, Line.CreateBound(P(0,0), P(500,0)), new FilteredElementCollector(doc).OfClass(typeof(Level)).FirstElementId(), false).Id.Value'.
	x := Rv consultar: paredes.
	anota value: 'LIDO níveis ' , n0 printString , ' -> ' , (Rv consultar: niveis) printString , ', paredes (cm) ' , x printString.
	(Rv consultar: niveis) = (n0 + 1) and: [(x - 500) abs < 0.01]].
checa value: 'ensaio (dry) cria e desfaz: o modelo não muda' value: [ | n1 |
	n1 := Rv consultar: niveis.
	r := [Rv ensaiar: 'Level.Create(doc, Ft(600)).Name'] on: ErroRv do: [:e | e messageText].
	anota value: 'LIDO ensaio: ' , (r isString ifTrue: [r] ifFalse: [(r at: 'result' ifAbsent: [nil]) printString]).
	(Rv consultar: niveis) = n1].
checa value: 'erro do C# volta em português e numa linha' value: [
	x := [Rv consultar: 'isto nao compila'. 'sem erro'] on: ErroRv do: [:e | e messageText].
	anota value: 'ERRO Revit ' , (x copyFrom: 1 to: (x size min: 200)).
	(x beginsWith: 'Revit:') and: [(x includes: Character lf) not]].
checa value: 'Revit sai sem salvar (quit) e o pid some' value: [
	t := mede value: [
		Rv padrao sair.
		fim := Time millisecondClockValue + 120000.
		[(W vivo: pid) and: [Time millisecondClockValue < fim]] whileTrue: [(Delay forMilliseconds: 250) wait]].
	anota value: 'MEDIDA Revit fechar: ' , t printString , ' ms, vivo depois ' , (W vivo: pid) printString.
	(W vivo: pid) not].
checa value: 'depois de sair, o ImperiumRevit dá o erro claro em português' value: [
	x := [Rv estado. 'sem erro'] on: ErroRv do: [:e | e messageText].
	x beginsWith: 'RevitBridge fora do ar'].
anota value: 'OK ' , ok printString , ' / FALHA ' , falha printString.
