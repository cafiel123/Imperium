"Rascunho (29/12/2026): carrega os pacotes externos numa imagem de teste e roda os testes deles.
 Argumento 1: arquivo do relato. Não salva a imagem."
| args relato anota antes novas carregar t0 testes |
args := Smalltalk startUpScriptArguments.
relato := (args at: 1) asFileEntry.
relato forceWriteStreamDo: [:s | s nextPutAll: 'TESTE de pacotes externos em ' , DateAndTime now printString; newLine].
anota := [:x | relato appendStreamDo: [:s | s nextPutAll: x asString; newLine]].
Utilities setAuthorName: 'Imperium' initials: 'imperium'.
antes := SystemOrganization categories asSet copy.
carregar := [:nome |
	t0 := Time millisecondClockValue.
	[[Feature require: nome.
	  anota value: 'CARREGOU ' , nome , ' em ' , (Time millisecondClockValue - t0) printString , ' ms']
		on: Warning do: [:w | w resume: nil]]
		on: Error do: [:e | anota value: 'FALHOU ' , nome , ': ' , ([e messageText] on: Error do: [:x | '?']) asString]].
#('Network-Kernel' 'WebClient' 'Identities-UUID' 'Locales' 'Aconcagua' 'Chalten' 'LinearAlgebra' 'NumericalMethods' 'ProbabilityDistributions' 'Math3D'
  'ExtraRefactorings' 'Mail-MailAttachment' 'Mail-ImapClient' 'Mail-SmtpClient') do: carregar.
anota value: 'Undeclared: ' , Undeclared keys asArray printString.
"testes (só nesta imagem de rascunho)"
#('Tests-Locales' 'BaseImageTests' 'ExtraRefactoringsTests' 'Tests-MailAttachment' 'Tests-ImapClient') do: carregar.
novas := SystemOrganization categories reject: [:c | antes includes: c].
anota value: 'categorias novas: ' , novas size printString.
testes := OrderedCollection new.
novas do: [:cat |
	(SystemOrganization listAtCategoryNamed: cat) do: [:n | | c |
		c := Smalltalk at: n ifAbsent: [nil].
		(c notNil and: [c isBehavior and: [(c inheritsFrom: TestCase) and: [c isAbstract not]]])
			ifTrue: [testes add: c]]].
"BaseImageTests só entrou porque o ExtraRefactoringsTests pede; os testes dele não são deste teste"
testes := testes reject: [:c | (c category beginsWith: 'BaseImageTests')].
anota value: 'classes de teste: ' , testes size printString.
testes do: [:c | | r |
	t0 := Time millisecondClockValue.
	r := [c buildSuite run] on: Error do: [:e | anota value: 'ERRO SUITE ' , c name , ': ' , e messageText asString. nil].
	r isNil
		ifTrue: [anota value: 'TESTE ' , c category , ' ' , c name , ' ERRO AO RODAR A SUITE']
		ifFalse: [anota value: 'TESTE ' , c category , ' ' , c name , ' passou ' , r passedCount printString ,
			' falhou ' , r failureCount printString , ' erro ' , r errorCount printString ,
			' (' , (Time millisecondClockValue - t0) printString , ' ms)',
			((r failures , r errors) isEmpty ifTrue: [''] ifFalse: [' :: ' , ((r failures , r errors) asArray first: (5 min: (r failures , r errors) size)) printString])]].
anota value: 'FIM'.
