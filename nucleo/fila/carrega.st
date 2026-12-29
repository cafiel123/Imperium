"Carrega a família Fila (fila de trabalho com estado em disco) e, se faltar, a base nucleo\caixa. Requer a imagem do Imperium.
 Uso: ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\fila\carrega.st') asFileEntry"
(Smalltalk includesKey: #ImperiumCaminho) ifFalse: [ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\caixa\carrega.st') asFileEntry].
#('Imperium-Fila-Estado' 'Imperium-Fila') do: [:n |
	ChangeSet fileIn: (((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\fila\') , n , '.st') asFileEntry].
