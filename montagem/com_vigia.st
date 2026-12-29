"Roda um script com vigia: se passar do tempo, grava a pilha do processo do script e sai com 98.
 Serve para achar onde um script trava no Cuis sem janela (menu ou depurador invisivel, laco).
 Uso (pelo roda_cuis.ps1): -Script com_vigia.st <alvo.st> <segundos> <arquivo_da_pilha> [argumentos do alvo...]"
| args alvo proc log anota |
args := Smalltalk startUpScriptArguments.
alvo := (args at: 1) asFileEntry.
log := (args at: 3) asFileEntry.
log forceWriteStreamDo: [:s | s nextPutAll: 'VIGIA armado: ' , (args at: 2) , ' s'; newLine].
anota := [:t | log appendStreamDo: [:s | s nextPutAll: t; newLine]].
proc := Processor activeProcess.
[ | ctx n |
	(Delay forSeconds: (args at: 2) asNumber) wait.
	anota value: 'TEMPO ESGOTADO. Processo do script: ' , proc printString.
	ctx := proc suspendedContext. n := 0.
	[ctx notNil and: [n < 45]] whileTrue: [anota value: '  ' , ctx printString. ctx := ctx sender. n := n + 1].
	anota value: 'Outros processos:'.
	Process allInstances do: [:p | (p ~~ proc and: [p suspendedContext notNil]) ifTrue: [
		anota value: ' - ' , p printString , ' em ' , p suspendedContext printString]].
	Smalltalk quitPrimitive: 98] forkAt: Processor userInterruptPriority.
Smalltalk instVarNamed: 'startUpScriptArguments' put: (args copyFrom: 4 to: args size).
Compiler evaluate: alvo fileContents
