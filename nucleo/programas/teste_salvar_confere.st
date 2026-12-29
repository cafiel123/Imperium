"Ciclo real de salvar com programa aberto (2 de 2): confere a imagem reaberta. Ver teste_salvar.st."
| arq Com p e ok falha checa |
Com := Smalltalk at: #ImperiumCom.
arq := (((Smalltalk at: #ImperiumWin32) variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_C') asDirectoryEntry // 'resultado_salvar.txt'.
ok := 0. falha := 0.
checa := [:nome :bloco | | v |
	v := [bloco value] on: Error do: [:x | 'ERRO ' , x messageText asString].
	arq appendStreamDo: [:s | s nextPutAll: (v == true ifTrue: [ok := ok + 1. 'ok     '] ifFalse: [falha := falha + 1. 'FALHOU ']) , nome , (v == true ifTrue: [''] ifFalse: [' -> ' , v printString]); newLine]].
p := Smalltalk at: #ImperiumTestePidSalvo ifAbsent: [nil].
e := Com estado.
arq appendStreamDo: [:s | s nextPutAll: 'reaberta: ' , e printString; newLine].
checa value: 'a imagem foi salva com o pacote (marca presente)' value: [p notNil].
checa value: 'o Excel aberto foi fechado antes de salvar (pid não existe)' value: [((Smalltalk at: #ImperiumWin32) vivo: p) not].
checa value: 'registro de ponteiros zerado na partida (0 objetos, 0 programas, geração nova)' value: [
	(e at: 'objetos') = 0 and: [(e at: 'programas') = 0 and: [(e at: 'geracao') > 1 and: [(e at: 'iniciado') = false]]]].
checa value: 'o COM volta a funcionar na imagem reaberta' value: [Com inicia and: [((Smalltalk at: #ImperiumPrograma) registrado: 'Excel.Application') at: 'registrado']].
Com fechaTudo.
checa value: 'nenhum Excel a mais que antes' value: [(Com pidsDe: 'EXCEL.EXE') size <= (Smalltalk at: #ImperiumTesteExcelsAntes)].
arq appendStreamDo: [:s | s nextPutAll: 'OK ' , ok printString , ' / FALHA ' , falha printString; newLine].
