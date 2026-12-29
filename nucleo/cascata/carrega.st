"Carrega a família Cascata e, se faltarem, as bases nucleo\caixa e nucleo\fila (ImperiumEstado). Requer a imagem do Imperium.
 Uso: ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\cascata\carrega.st') asFileEntry"
Feature require: 'Compression'.
(Smalltalk includesKey: #ImperiumEstado) ifFalse: [ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\fila\carrega.st') asFileEntry].
#('Imperium-Cascata-Apoio' 'Imperium-Cascata') do: [:n |
	ChangeSet fileIn: (((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\cascata\') , n , '.st') asFileEntry].
