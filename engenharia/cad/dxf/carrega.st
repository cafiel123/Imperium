"Carrega o leitor de DXF/DWG e o ODA (módulo A) na imagem: ImperiumOda, ImperiumDwg, ImperiumDxf e auxiliares.
 Requer as classes do Imperium (ImperiumProcesso, ImperiumWin32, ImperiumArquivo, ImperiumErro, ImperiumTabela).
 Uso: ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\dxf\carrega.st') asFileEntry"
#('Imperium-Dxf-Base.st' 'Imperium-Oda.st' 'Imperium-Dxf.st') do: [:a |
	ChangeSet fileIn: (((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\dxf\') , a) asFileEntry].
