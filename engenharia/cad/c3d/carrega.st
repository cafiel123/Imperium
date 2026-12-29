"Carrega o lançador do Civil 3D (ImperiumC3d...). Precisa da imagem Imperium (Imperium-Sistema, Imperium-Linguagem, Imperium-PonteProcesso, Imperium-Programas).
 Uso: Compiler evaluate: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\c3d\carrega.st') asFileEntry fileContents."
| faltam |
faltam := #(#ImperiumWin32 #ImperiumCom #ImperiumJson #ImperiumArquivo #ImperiumTabela) reject: [:c | Smalltalk includesKey: c].
faltam isEmpty ifFalse: [self error: 'Imperium-C3d precisa de ' , faltam printString].
"ligação com o programa aberto na área comum do Windows: extensão do módulo com, carregada só se ainda não estiver na imagem"
(ImperiumCom class includesSelector: #ativo:dono:) ifFalse: [
	ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\com\Imperium-Com-Extensao.st') asFileEntry].
"a sessão num comando só usa o ImperiumAcad (folhas, plotagem, vigia de janelas) e a leitura de memória da família ambiente"
(Smalltalk includesKey: #ImperiumAcadVigia) ifFalse: [
	Compiler evaluate: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\com\carrega.st') asFileEntry fileContents].
(Smalltalk includesKey: #ImperiumAmbienteWin) ifFalse: [
	Compiler evaluate: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\ambiente\carrega.st') asFileEntry fileContents].
ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\c3d\Imperium-C3d.st') asFileEntry.
ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\c3d\Imperium-C3d-Sessao.st') asFileEntry.
ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\c3d\Imperium-C3d-Desenho.st') asFileEntry.
#carregado
