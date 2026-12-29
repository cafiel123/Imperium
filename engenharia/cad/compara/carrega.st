"Carrega a comparação de DWG (módulo K) e, antes, o leitor do módulo dxf e a expressão regular do módulo textos.
 Uso: ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\compara\carrega.st') asFileEntry"
#('dxf\carrega.st' 'textos\Imperium-Dwg-Textos-Padrao.st' 'compara\Imperium-Dwg-Compara.st') do: [:a |
	ChangeSet fileIn: (((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\') , a) asFileEntry].
