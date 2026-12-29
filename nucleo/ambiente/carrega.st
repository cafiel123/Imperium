"Carrega a família Ambiente (RAM, processos, janelas, Agendador, fila de scripts). Requer a imagem do Imperium; carrega a nucleo\caixa se faltar.
 Uso: ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\ambiente\carrega.st') asFileEntry"
Feature require: 'FFI'.
(Smalltalk includesKey: #ImperiumJanela) ifFalse: [ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\caixa\carrega.st') asFileEntry].
#('Imperium-Ambiente-Win' 'Imperium-Ambiente-Ram' 'Imperium-Ambiente-Agendador' 'Imperium-Ambiente') do: [:n |
	(((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\ambiente\') , n , '.st') asFileEntry exists ifTrue: [
		ChangeSet fileIn: (((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\ambiente\') , n , '.st') asFileEntry]].
