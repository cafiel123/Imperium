"Carrega o módulo plota (ImperiumAccPlota, ImperiumAccPlotaGeorref, ImperiumAccPlotaTerreno). Traz junto os módulos dxf, accore, pdf e geo que faltarem.
 Uso: ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\plota\carrega.st') asFileEntry"
#(#(ImperiumDwg 'dxf') #(ImperiumAccore 'accore') #(ImperiumPdfConfere 'pdf') #(ImperiumTin 'geo')) do: [:p |
	(Smalltalk includesKey: p first) ifFalse: [
		ChangeSet fileIn: (((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\') , p second , '\carrega.st') asFileEntry]].
#('Imperium-Acc-Plota' 'Imperium-Acc-Plota-Terreno') do: [:n |
	ChangeSet fileIn: (((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\plota\') , n , '.st') asFileEntry].
