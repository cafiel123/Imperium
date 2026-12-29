"Carrega a família Planilha (leitura fiel de .xlsx, comparação de revisões, gravação de .xlsx novo). Requer a família Caixa (nucleo\caixa), que é carregada se faltar.
 Uso: ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\planilha\carrega.st') asFileEntry"
Feature require: 'Compression'.
(Smalltalk includesKey: #ImperiumCaixa) ifFalse: [ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\caixa\carrega.st') asFileEntry].
#('Imperium-Planilha-Zip' 'Imperium-Planilha-Formula' 'Imperium-Planilha-Leitura' 'Imperium-Planilha-Compara' 'Imperium-Planilha-Grava' 'Imperium-Planilha-Comandos') do: [:n |
	ChangeSet fileIn: (((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\planilha\') , n , '.st') asFileEntry].
(Smalltalk at: #ImperiumPlanilhaCx) registra.
