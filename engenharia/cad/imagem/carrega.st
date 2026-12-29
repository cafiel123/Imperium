"Carrega a imagem de conferência de DWG (módulo J) e, antes, o que falta dela: o leitor (dxf), a expressão regular (textos) e a família caixa (caminhos e programas).
 Uso: ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\imagem\carrega.st') asFileEntry"
Feature require: 'Compression'.
Feature require: 'Graphics-Files-Additional'.
(Smalltalk includesKey: #ImperiumDxf) ifFalse: [ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\dxf\carrega.st') asFileEntry].
(Smalltalk includesKey: #ImperiumDwgTextosPadrao) ifFalse: [ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\textos\Imperium-Dwg-Textos-Padrao.st') asFileEntry].
(Smalltalk includesKey: #ImperiumCaminho) ifFalse: [ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\caixa\carrega.st') asFileEntry].
#('Imperium-Dwg-Imagem-Pdf' 'Imperium-Dwg-Imagem-Traca' 'Imperium-Dwg-Imagem') do: [:n |
	ChangeSet fileIn: (((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\imagem\') , n , '.st') asFileEntry].
(Smalltalk at: #ImperiumDwgImagemFonte) esquece.
