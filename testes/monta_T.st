"Monta a imagem agente_T (testador independente) a partir da base limpa: carrega SÓ os fontes do escopo dos testes
 (ponte de processos, ponte do banco, servidor, sistema, linguagem) e salva.
 Uso: roda_cuis.ps1 -Script <esta pasta>\monta_T.st -Imagem agente_T -Recriar -Limite 300
 Grava o andamento em %LOCALAPPDATA%\imperium_trabalho\imperium_T\monta_T.txt."
| raiz rel anota |
raiz := (Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']).
rel := (Smalltalk startUpScriptArguments at: 1 ifAbsent: ['monta_T.txt']).
rel asFileEntry forceWriteStreamDo: [:s | s nextPutAll: 'montagem agente_T ' , DateAndTime now printString; newLine].
anota := [:x | rel asFileEntry appendStreamDo: [:s | s nextPutAll: x asString; newLine]].
#('FFI' 'Network-Kernel' 'JSON' 'WebClient') do: [:f | Feature require: f. anota value: 'ok pacote ' , f].
#('nucleo\pontes\Imperium-PonteProcesso.st' 'nucleo\ponte_banco\Imperium-PonteBanco.st' 'servidor\Imperium-Servidor.st') do: [:r |
	(raiz , '\' , r) asFileEntry readStreamDo: [:s | s fileInInformingTo: [:p | nil]].
	anota value: 'ok ' , r].
ChangeSet fileIn: (raiz , '\nucleo\sistema\carrega.st') asFileEntry.
anota value: 'ok nucleo\sistema\carrega.st'.
ChangeSet fileIn: (raiz , '\nucleo\linguagem\carrega.st') asFileEntry.
anota value: 'ok nucleo\linguagem\carrega.st'.
#(#ImperiumProcesso #ImperiumSaida #ImperiumWin32 #ImperiumPontePg #ImperiumPgErro #ImperiumPgRecusa #ImperiumServidor #ImperiumArquivo #ImperiumPasta #ImperiumHttp #ImperiumJson #ImperiumErro #ImperiumBash #ImperiumPowerShell #ImperiumLinguagem)
	do: [:c | anota value: c , ' ' , ((Smalltalk includesKey: c) ifTrue: ['presente'] ifFalse: ['AUSENTE'])].
anota value: 'Undeclared: ' , Undeclared keys asArray printString.
anota value: 'salvando'.
Smalltalk snapshot: true andQuit: true embedded: false clearAllClassState: false
