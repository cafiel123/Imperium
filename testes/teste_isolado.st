"Testes do agente T que podem travar a VM inteira (chamada FFI bloqueante na escrita do stdin): rodam numa imagem à parte
 (agente_T_iso), chamada pelo teste_independente.st (fase 2) através do roda_cuis.ps1 com limite de tempo.
 Argumento: arquivo de resultado. Antes de cada teste grava 'inicio <nome>'; se a imagem travar, a última linha mostra onde."
| args res anota big r conta |
args := Smalltalk startUpScriptArguments.
res := (args at: 1) asFileEntry.
res forceWriteStreamDo: [:s | s nextPutAll: 'isolado ' , DateAndTime now printString; newLine].
anota := [:x | res appendStreamDo: [:s | s nextPutAll: x asString; newLine]].
conta := [:texto | (texto select: [:c | c isDigit]) ifEmpty: [-1] ifNotEmpty: [:d | d asNumber]].

anota value: 'inicio processo: entrada (stdin) de 1 MB para cat'.
big := String new: 1048576 withAll: $e.
r := (ImperiumProcesso preparaBash: 'cat') entrada: big; limite: 30; executa.
anota value: ((r totalDeBytes = 1048576 and: [r tempoEsgotado not]) ifTrue: ['ok '] ifFalse: ['FALHA ']) ,
	'processo: entrada (stdin) de 1 MB para cat: ' , r printString.

anota value: 'inicio processo: entrada (stdin) de 10 MB para wc -c'.
big := String new: 10485760 withAll: $e.
r := (ImperiumProcesso preparaBash: 'wc -c') entrada: big; limite: 30; executa.
anota value: (((conta value: r saida) = 10485760) ifTrue: ['ok '] ifFalse: ['FALHA ']) ,
	'processo: entrada (stdin) de 10 MB para wc -c: ' , r printString , ', wc disse ' , r saida withBlanksTrimmed.

anota value: 'inicio processo: entrada (stdin) de 10 MB para quem não lê (sleep 1)'.
r := (ImperiumProcesso preparaBash: 'sleep 1') entrada: big; limite: 30; executa.
anota value: ((r tempoEsgotado not and: [r duracaoMs < 15000]) ifTrue: ['ok '] ifFalse: ['FALHA ']) ,
	'processo: entrada (stdin) de 10 MB para quem não lê (sleep 1): ' , r printString.

anota value: 'inicio processo: entrada (stdin) de 10 MB para cat (stdin e stdout cheios ao mesmo tempo)'.
r := (ImperiumProcesso preparaBash: 'cat') entrada: big; limite: 30; executa.
anota value: ((r totalDeBytes = 10485760 and: [r tempoEsgotado not]) ifTrue: ['ok '] ifFalse: ['FALHA ']) ,
	'processo: entrada (stdin) de 10 MB para cat (stdin e stdout cheios ao mesmo tempo): ' , r printString.
anota value: 'fim'
