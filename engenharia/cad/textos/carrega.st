"Carrega os textos de DWG (módulo I) e, antes, o leitor do módulo dxf.
 Uso: ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\textos\carrega.st') asFileEntry"
#('dxf\carrega.st' 'textos\Imperium-Dwg-Textos-Padrao.st' 'textos\Imperium-Dwg-Textos.st') do: [:a |
	ChangeSet fileIn: (((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\') , a) asFileEntry].
