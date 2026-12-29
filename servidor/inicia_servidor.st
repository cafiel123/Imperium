"Script de partida do servidor (chamado pelo abre_imperium.ps1 atraves do executa_com_log.st).
 Argumentos: <porta> <ocioso em minutos> <caminho do Imperium-Servidor.st> <recarregar 0|1> <arquivo do token> <arquivo de log>.
 Carrega o Imperium-Servidor.st se a classe nao existe na imagem (ou se recarregar = 1), liga o servidor e deixa a imagem no ar."
| args porta ocioso fonte recarregar token log |
args := Smalltalk startUpScriptArguments.
porta := (args at: 1) asNumber.
ocioso := (args at: 2) asNumber.
fonte := (args at: 3) asFileEntry.
recarregar := (args at: 4 ifAbsent: ['0']) = '1'.
token := args at: 5 ifAbsent: [nil].
log := args at: 6 ifAbsent: [nil].
Utilities authorInitialsPerSe isEmptyOrNil ifTrue: [Utilities setAuthorName: 'Imperium Servidor' initials: 'imperium'].
Feature require: 'Network-Kernel'.
"Copia de imagem aberta depois de uma saida sem salvar: sem isto o Cuis avisa que o .changes 'is not clean' (aviso de tela)."
[Preferences at: #warnAndOfferLastUserChanges put: false] on: Error do: [:e | nil].
"Banco: a ponte acha a configuracao sozinha (variavel IMPERIUM_PG_ENV, que o abre_imperium.ps1 define); a senha fica so no arquivo."
(Smalltalk at: #ImperiumPontePg ifAbsent: [nil]) ifNotNil: [:pg | | env |
	env := [(Smalltalk at: #ImperiumLibPq) variavel: 'IMPERIUM_PG_ENV'] on: Error do: [:e | nil].
	(env notNil and: [env notEmpty and: [env asFileEntry exists]]) ifTrue: [pg arquivoConfiguracao: env]].
(recarregar or: [(Smalltalk includesKey: #ImperiumServidor) not])
	ifTrue: [fonte readStreamDo: [:s | s fileInInformingTo: [:posicao | nil]]].
(Smalltalk at: #ImperiumServidor) iniciarNaPorta: porta ocioso: ocioso token: token log: log.
#ficaAberto
