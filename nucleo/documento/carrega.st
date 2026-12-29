"Carrega a família Documento (lê .docx, preenche modelo, monta peça em papel timbrado, PDF pelo Word) e assume o doc-texto e o docx2pdf do ImperiumCaixa cx:.
 Requer a imagem do Imperium e a família nucleo\caixa (carregada aqui se faltar); da nucleo\planilha usa só a leitura de zip e de XML.
 Uso: ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\documento\carrega.st') asFileEntry"
Feature require: 'Compression'.
(Smalltalk includesKey: #ImperiumPrograma) ifFalse: [Error signal: 'nucleo\documento: falta a imagem do Imperium (ImperiumPrograma)'].
(Smalltalk includesKey: #ImperiumCaixa) ifFalse: [ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\caixa\carrega.st') asFileEntry].
(Smalltalk includesKey: #ImperiumXml) ifFalse: [ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\planilha\Imperium-Planilha-Zip.st') asFileEntry].
#('Imperium-Documento-Xml' 'Imperium-Documento-Leitura' 'Imperium-Documento-Modelo' 'Imperium-Documento-Pdf') do: [:n |
	ChangeSet fileIn: (((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\documento\') , n , '.st') asFileEntry].
(Smalltalk at: #ImperiumDocCx) registra.
