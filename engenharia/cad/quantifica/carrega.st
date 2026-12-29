"Carrega o quantificador de DWG (módulo H) e, antes, o que falta dele: o leitor (dxf) e a expressão regular (textos).
 Uso: ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\quantifica\carrega.st') asFileEntry"
Feature require: 'Compression'.
(Smalltalk includesKey: #ImperiumDxf) ifFalse: [ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\dxf\carrega.st') asFileEntry].
(Smalltalk includesKey: #ImperiumDwgTextosPadrao) ifFalse: [ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\textos\Imperium-Dwg-Textos-Padrao.st') asFileEntry].
ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\quantifica\Imperium-Dwg-Quantifica.st') asFileEntry.
