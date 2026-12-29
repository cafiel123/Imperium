"Carrega o inventário de DWG (módulo G) e, antes, o leitor do módulo dxf.
 Uso: ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\inventario\carrega.st') asFileEntry"
#('dxf\carrega.st' 'inventario\Imperium-Dwg-Inventario.st') do: [:a |
	ChangeSet fileIn: (((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\') , a) asFileEntry].
