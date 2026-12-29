"Involucro do Cuis sem janela: roda um script, grava o que der errado num arquivo e SEMPRE sai.
 Motivo: a opcao -s do Cuis engole qualquer erro (on: UnhandledError do: [:ex | ex return]) e deixa a imagem aberta, parada.
 Uso: Squeak.exe -headless <imagem> -s executa_com_log.st <alvo.st> <log.txt> [argumentos do alvo...]
 O alvo le os argumentos dele por 'Smalltalk startUpScriptArguments', como se tivesse sido chamado direto.
 Alvo que precisa deixar a imagem aberta (servidor) devolve o simbolo #ficaAberto como ultimo valor."
| args alvo log anota resultado roda |
args := Smalltalk startUpScriptArguments.
alvo := (args at: 1) asFileEntry.
log := (args at: 2) asFileEntry.
Smalltalk instVarNamed: 'startUpScriptArguments' put: (args copyFrom: 3 to: args size).
anota := [:texto | log appendStreamDo: [:s | s nextPutAll: texto; newLine]].
log forceWriteStreamDo: [:s | s nextPutAll: 'INICIO ' , alvo pathName; newLine].
"Sem isto o Cuis abre a janela 'Please type your initials' na primeira classe ou metodo compilado e fica parado (25/12/2026)."
[Utilities classPool at: #AuthorInitials put: 'imperium'. Utilities classPool at: #AuthorName put: 'Imperium']
	on: Error do: [:ex | anota value: 'AVISO: nao defini o autor: ' , ex description].
alvo exists ifFalse: [
	anota value: 'ERRO: nao achei o script ' , alvo pathName.
	Smalltalk quitPrimitive: 3].
"Compila e roda sem o Compiler evaluate: (que deixa erro de sintaxe de um fileIn aninhado sumir calado, 25/12/2026):
 o erro de sintaxe do proprio script e o de qualquer fileIn dentro dele chegam ao tratador abaixo e saem com codigo 1."
roda := [:codigo | | compilador no metodo |
	compilador := Compiler new.
	no := compilador compileNoPattern: codigo in: UndefinedObject context: nil notifying: nil
		ifFail: [anota value: 'ERRO DE SINTAXE: o script nao compilou (nada rodou)'. Smalltalk quitPrimitive: 1].
	metodo := no generate.
	metodo methodNode: no.
	compilador evaluateMethod: metodo to: nil logged: false profiled: false].
resultado := [[[roda value: alvo fileContents]
	on: UndeclaredVariableWarning do: [:w |
		anota value: 'NAO DECLARADA no script: ' , (w instVarNamed: 'name') printString.
		w resume: true]]
	on: Warning do: [:w |
		anota value: 'AVISO: ' , w description.
		w resume: nil]]
	on: Error , Halt , SyntaxErrorNotification do: [:ex |
		(ex isKindOf: SyntaxErrorNotification)
			ifTrue: [
				[ | cod pos |
				 anota value: 'ERRO DE SINTAXE: ' , ex errorMessage printString , ' na posicao ' , ex location printString ,
					(ex errorClass ifNil: [''] ifNotNil: [:c | ' (em ' , c name , ')']).
				 cod := (ex errorCode ifNil: [alvo fileContents]) asString.
				 pos := (ex location ifNil: [1]) max: 1.
				 anota value: 'TRECHO: ' , (cod copyFrom: ((pos - 200) max: 1) to: ((pos + 80) min: cod size))]
					on: Error do: [:e | anota value: 'ERRO DE SINTAXE (sem detalhe)']]
			ifFalse: [
				anota value: 'ERRO: ' , ex description.
				anota value: ex signalerContext shortStack].
		Smalltalk quitPrimitive: 1].
"Sem isto, um script que nem compila (parentese sobrando, por exemplo) dava nil calado e 'FIM sem erro' (corrigido em 25/12/2026)."
(resultado isNil and: [(alvo fileContents withBlanksTrimmed) notEmpty]) ifTrue: [
	[Compiler new compileNoPattern: alvo fileContents in: UndefinedObject context: nil notifying: nil ifFail: [
		anota value: 'ERRO DE SINTAXE: o script nao compilou (nada rodou)'.
		Smalltalk quitPrimitive: 1]]
		on: SyntaxErrorNotification do: [:ex |
			anota value: 'ERRO DE SINTAXE: ' , ex errorMessage printString , ' na posicao ' , ex location printString.
			Smalltalk quitPrimitive: 1]].
resultado == #ficaAberto
	ifTrue: [anota value: 'ABERTO (o script pediu para a imagem ficar no ar)']
	ifFalse: [
		anota value: 'FIM sem erro (o script nao saiu sozinho; saindo sem salvar)'.
		Smalltalk quitPrimitive: 0]
