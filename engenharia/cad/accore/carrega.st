"Carrega o módulo accore (ImperiumAccoreWin, ImperiumLisp, ImperiumAccore). Requer a imagem do Imperium (FFI, Imperium-PonteProcesso, Imperium-Sistema, Imperium-Linguagem).
 Uso: ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\accore\carrega.st') asFileEntry"
Feature require: 'FFI'.
#('Imperium-Cad-AccoreWin' 'Imperium-Cad-Lisp' 'Imperium-Cad-Accore') do: [:n |
	ChangeSet fileIn: (((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\accore\') , n , '.st') asFileEntry].
