"Carrega o módulo desenho (escrita de DXF, DWG e PDF) na imagem, com os módulos dxf e accore de que ele depende, se ainda não estiverem.
 Uso: ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\desenho\carrega.st') asFileEntry"
(Smalltalk includesKey: #ImperiumDxfFonte) ifFalse: [ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\dxf\carrega.st') asFileEntry].
(Smalltalk includesKey: #ImperiumLisp) ifFalse: [ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\accore\carrega.st') asFileEntry].
#('Imperium-Desenho' 'Imperium-Desenho-Entidades' 'Imperium-Desenho-Espaco' 'Imperium-Desenho-Escritor') do: [:n |
	ChangeSet fileIn: (((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\desenho\') , n , '.st') asFileEntry].
