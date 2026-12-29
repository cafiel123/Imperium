"Carrega a família PDF (texto, busca, imagem, comparação, montagem, compressão, assinatura) e assume os comandos pdf-* do ImperiumCaixa cx:.
 Requer a imagem do Imperium e a família nucleo\caixa (carregada aqui se faltar).
 Uso: ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\pdf\carrega.st') asFileEntry"
Feature require: 'FFI'.
Feature require: 'Compression'.
(Smalltalk includesKey: #ImperiumProcesso) ifFalse: [Error signal: 'nucleo\pdf: falta a imagem do Imperium (ImperiumProcesso)'].
(Smalltalk includesKey: #ImperiumCaixa) ifFalse: [
	ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\caixa\carrega.st') asFileEntry].
#('Imperium-Pdf-Motor' 'Imperium-Pdf' 'Imperium-Pdf-Compara' 'Imperium-Pdf-Grava') do: [:n |
	ChangeSet fileIn: (((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\pdf\') , n , '.st') asFileEntry].
(Smalltalk at: #ImperiumPdfCx) registra.
