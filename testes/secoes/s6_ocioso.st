"Seção do teste independente do agente T: saída do servidor por ociosidade (aberto com -Ocioso 1). Avaliada pelo teste_independente.st."
| V teste confere t0 |
V := Smalltalk at: #ImperiumTV.
teste := V at: #teste. confere := V at: #confere.
t0 := V at: #t0Ocioso ifAbsent: [nil].
teste value: 'servidor: sai sozinho depois de 1 min sem requisição autenticada' value: false value: 150 value: [ | morto |
	t0 isNil ifTrue: ['FALHOU: a seção do servidor não marcou a última requisição'] ifFalse: [
	[(V at: #mortoEm ifAbsent: [nil]) isNil and: [(Time millisecondClockValue - t0) < 120000]] whileTrue: [(Delay forMilliseconds: 500) wait].
	morto := V at: #mortoEm ifAbsent: [nil].
	confere value: (morto notNil and: [(morto - t0) between: 55000 and: 80000])
		value: (morto isNil ifTrue: ['ainda vivo depois de 120 s'] ifFalse: ['saiu ' , ((morto - t0) / 1000.0) printString , ' s depois da última requisição autenticada'])]].
(V at: #vigia ifAbsent: [nil]) ifNotNil: [:p | p terminate].
