"Carrega a família Revit (cliente ao vivo e projeto). Requer a imagem do Imperium com Imperium-Programas (ImperiumRevit); traz a nucleo\caixa se faltar.
 Uso: ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\revit\carrega.st') asFileEntry"
(Smalltalk includesKey: #ImperiumRevit) ifFalse: [Error signal: 'engenharia\revit: falta ImperiumRevit na imagem (carregar antes programas)'].
(Smalltalk includesKey: #ImperiumHash) ifFalse: [ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\caixa\carrega.st') asFileEntry].
#('Imperium-Revit-Vivo' 'Imperium-Revit-Projeto' 'Imperium-Revit-Especificacao') do: [:n |
	ChangeSet fileIn: (((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\revit\') , n , '.st') asFileEntry].
