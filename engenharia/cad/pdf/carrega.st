"Carrega o módulo C (pdf) da biblioteca de CAD: ImperiumPdfConfere e auxiliares. Requer, já na imagem Imperium, ImperiumProcesso, ImperiumWin32, ImperiumWin32Arquivo, ImperiumErro, ImperiumLista e ImperiumTabela.
 Uso: ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\pdf\carrega.st') asFileEntry"
Feature require: 'FFI'.
Feature require: 'Compression'.
(Smalltalk includesKey: #ImperiumProcesso) ifFalse: [
	ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\pontes\Imperium-PonteProcesso.st') asFileEntry].
(Smalltalk includesKey: #ImperiumWin32Arquivo) ifFalse: [
	ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\sistema\carrega.st') asFileEntry].
(Smalltalk includesKey: #ImperiumTabela) ifFalse: [
	ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\linguagem\carrega.st') asFileEntry].
ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\pdf\Imperium-Cad-Pdf.st') asFileEntry.
