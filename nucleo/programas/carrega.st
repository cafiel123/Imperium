"Carrega os programas do Windows em Smalltalk puro (ImperiumCom, ImperiumPrograma, ImperiumRevit, ImperiumPython). Substitui a ilha_python (as duas não se carregam juntas).
 Depende da ponte de processos (ImperiumWin32, ImperiumProcesso, agente S), carregada antes se ainda não estiver na imagem.
 Depende também do ImperiumJson (nucleo\sistema), carregado antes se faltar.
 Uso: Compiler evaluate: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\programas\carrega.st') asFileEntry fileContents."
| raiz |
raiz := ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\').
Feature require: 'FFI'.
Feature require: 'Network-Kernel'.
Feature require: 'JSON'.
(Smalltalk includesKey: #ImperiumWin32) ifFalse: [
	ChangeSet fileIn: (raiz , 'nucleo\pontes\Imperium-PonteProcesso.st') asFileEntry].
(Smalltalk includesKey: #ImperiumJson) ifFalse: [
	ChangeSet fileIn: (raiz , 'nucleo\sistema\carrega.st') asFileEntry].
ChangeSet fileIn: (raiz , 'nucleo\programas\Imperium-Programas.st') asFileEntry.
"Fonte 'planilha' na linguagem de texto simples (só se a linguagem já estiver na imagem: no pacotes.txt ela vem antes)."
(Smalltalk at: #ImperiumPrograma) registraFontePlanilha.
#carregado
