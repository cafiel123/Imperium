"Carrega a família Caixa (arquivo, número pt-BR, hash, banco). Requer a imagem do Imperium: Imperium-PonteProcesso, Imperium-Sistema, Imperium-PonteBanco, Imperium-Linguagem (ImperiumTabela) e Imperium-Programas (ImperiumCom, ImperiumPrograma).
 Uso: ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\caixa\carrega.st') asFileEntry"
Feature require: 'FFI'.
#(#ImperiumProcesso #ImperiumArquivo #ImperiumPontePg #ImperiumTabela #ImperiumCom) do: [:c |
	(Smalltalk includesKey: c) ifFalse: [Error signal: 'nucleo\caixa: falta ' , c , ' na imagem (carregar antes sistema, ponte_banco, linguagem e programas)']].
#('Imperium-Caixa-Win' 'Imperium-Caixa-Texto' 'Imperium-Caixa-Arquivo' 'Imperium-Caixa-Banco' 'Imperium-Caixa') do: [:n |
	ChangeSet fileIn: (((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\caixa\') , n , '.st') asFileEntry].
