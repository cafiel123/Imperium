"Placar dos testes independentes do agente T: conta as linhas 'ok ' e 'FALHA' do arquivo de resultado e grava no fim
 a linha das falhas esperadas e, por último, 'OK n / FALHA m'. Argumento: arquivo de resultado."
| arq linhas ok falha esperada |
arq := (Smalltalk startUpScriptArguments at: 1) asFileEntry.
linhas := arq exists ifTrue: [arq fileContents lines] ifFalse: [#()].
ok := (linhas select: [:l | l beginsWith: 'ok ']) size.
falha := (linhas select: [:l | l beginsWith: 'FALHA']) size.
esperada := (linhas select: [:l | l beginsWith: 'FALHA esperada']) size.
arq appendStreamDo: [:s |
	s nextPutAll: 'falhas esperadas (defeito confirmado, marcado até a correção): ' , esperada printString ,
		'; falhas não previstas: ' , (falha - esperada) printString , '; gravado em ' , DateAndTime now printString; newLine.
	s nextPutAll: 'OK ' , ok printString , ' / FALHA ' , falha printString; newLine]
