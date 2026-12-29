"Carrega a linguagem de texto simples do Imperium (frase e ficha) e as duas pontes de que ela precisa.
 Ordem: FFI, ponte de processos, ponte do banco, Imperium-Linguagem. Pontes já carregadas não são recarregadas.
 Uso: roda_cuis.ps1 -Script G:\Meu Drive\Imperium\nucleo\linguagem\carrega.st -Imagem <imagem>   (ou fileIn deste arquivo)."
| raiz |
raiz := (Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']).
Feature require: 'FFI'.
(Smalltalk includesKey: #ImperiumProcesso) ifFalse: [
	ChangeSet fileIn: (raiz , '\nucleo\pontes\Imperium-PonteProcesso.st') asFileEntry].
(Smalltalk includesKey: #ImperiumPontePg) ifFalse: [
	ChangeSet fileIn: (raiz , '\nucleo\ponte_banco\Imperium-PonteBanco.st') asFileEntry].
ChangeSet fileIn: (raiz , '\nucleo\linguagem\Imperium-Linguagem.st') asFileEntry.
