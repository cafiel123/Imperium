"Carrega a família Manutenção (disco, pastas temporárias, registros de conversa e apoio). Requer a nucleo\caixa; se ela não está na imagem, carrega antes.
 Uso: ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\manutencao\carrega.st') asFileEntry"
(Smalltalk includesKey: #ImperiumListagem) ifFalse: [ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\caixa\carrega.st') asFileEntry].
#('Imperium-Manut-Base' 'Imperium-Manut-Conversas' 'Imperium-Manut-Disco') do: [:n |
	| a |
	a := (((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\manutencao\') , n , '.st') asFileEntry.
	a exists ifTrue: [ChangeSet fileIn: a]].
