"Carrega os objetos do sistema do Imperium (agente O): ImperiumBash, ImperiumPowerShell, ImperiumArquivo, ImperiumPasta, ImperiumHttp, ImperiumJson.
 Requer FFI, JSON, WebClient e a ponte de processos (nucleo\pontes\Imperium-PonteProcesso.st, carregada aqui se ainda não estiver na imagem).
 Uso: ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\sistema\carrega.st') asFileEntry"
Feature require: 'FFI'.
Feature require: 'JSON'.
Feature require: 'WebClient'.
(Smalltalk includesKey: #ImperiumProcesso) ifFalse: [
	ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\pontes\Imperium-PonteProcesso.st') asFileEntry].
ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\sistema\Imperium-Sistema.st') asFileEntry.
