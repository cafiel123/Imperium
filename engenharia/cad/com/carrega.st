"Carrega a biblioteca de AutoCAD por COM (ImperiumAcad...) na imagem. Depende de ImperiumCom, ImperiumPrograma, ImperiumProcesso, ImperiumArquivo e ImperiumTabela (já na Imperium).
 Uso: Compiler evaluate: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\com\carrega.st') asFileEntry fileContents."
| raiz |
raiz := ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\com\').
#(#ImperiumCom #ImperiumPrograma #ImperiumProcesso #ImperiumArquivo #ImperiumTabela) do: [:c |
	(Smalltalk includesKey: c) ifFalse: [self error: 'falta na imagem: ' , c]].
#('Imperium-Com-Extensao.st' 'Imperium-Acad-Pdf.st' 'Imperium-Acad.st') do: [:a | ChangeSet fileIn: (raiz , a) asFileEntry].
#carregado
