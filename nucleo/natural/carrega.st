"Carrega a fala natural do Imperium (Imperium-Natural.st) e o que ela precisa: FFI, JSON, a ponte de processos e o ImperiumJson (nucleo\sistema).
 Ordem: FFI, JSON, ponte de processos (se faltar), Imperium-Natural. Ponte já carregada não é recarregada.
 Uso: roda_cuis.ps1 -Script G:\Meu Drive\Imperium\nucleo\natural\carrega.st -Imagem <imagem>   (ou Compiler evaluate: deste arquivo)."
| raiz |
raiz := (Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']).
Feature require: 'FFI'.
Feature require: 'JSON'.
(Smalltalk includesKey: #ImperiumProcesso) ifFalse: [
	ChangeSet fileIn: (raiz , '\nucleo\pontes\Imperium-PonteProcesso.st') asFileEntry].
(Smalltalk includesKey: #ImperiumJson) ifFalse: [
	ChangeSet fileIn: (raiz , '\nucleo\sistema\carrega.st') asFileEntry].
ChangeSet fileIn: (raiz , '\nucleo\natural\Imperium-Natural.st') asFileEntry.
