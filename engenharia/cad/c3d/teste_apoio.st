'Apoio do teste.st: aplicação e documento fingidos (nada de COM). O teste remove a classe no fim.'!

Object subclass: #ImperiumC3dTesteFingido
	instanceVariableNames: 'titulo nome enviados aoEnviar'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad-Teste'!

!ImperiumC3dTesteFingido methodsFor: 'fingir'!
titulo: t nome: n aoEnviar: bloco
	titulo := t. nome := n. aoEnviar := bloco. enviados := OrderedCollection new! !

!ImperiumC3dTesteFingido methodsFor: 'fingir'!
enviados
	^enviados! !

!ImperiumC3dTesteFingido methodsFor: 'fingir'!
ler: membro
	membro = 'Caption' ifTrue: [^titulo].
	membro = 'Name' ifTrue: [^nome].
	membro = 'ActiveDocument' ifTrue: [^self].
	^self error: 'membro inesperado: ' , membro! !

!ImperiumC3dTesteFingido methodsFor: 'fingir'!
chamar: membro com: args
	enviados add: args first.
	aoEnviar value: args first! !

!ImperiumC3dTesteFingido methodsFor: 'fingir'!
soltar
	^self! !

Object subclass: #ImperiumC3dTesteCivil
	instanceVariableNames: 'documentos variaveis feitos aoEnviar vivo'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad-Teste'!

ImperiumC3dSessao subclass: #ImperiumC3dTesteSessao
	instanceVariableNames: 'civil'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad-Teste'!

!ImperiumC3dTesteCivil commentStamp: '' prior: 0!
Programa, documento e processo fingidos da ImperiumC3dSessao, num objeto só: guarda a ordem do que foi pedido.!

!ImperiumC3dTesteCivil methodsFor: 'fingir'!
initialize
	super initialize.
	documentos := OrderedCollection with: 'Drawing1.dwg'.
	variaveis := Dictionary new.
	feitos := OrderedCollection new.
	vivo := true! !

!ImperiumC3dTesteCivil methodsFor: 'fingir'!
aoEnviar: umBloco
	aoEnviar := umBloco! !

!ImperiumC3dTesteCivil methodsFor: 'fingir'!
feitos
	^feitos! !

!ImperiumC3dTesteCivil methodsFor: 'fingir'!
variaveis
	^variaveis! !

!ImperiumC3dTesteCivil methodsFor: 'fingir'!
vivo
	^vivo! !

!ImperiumC3dTesteCivil methodsFor: 'fingir'!
pid
	^0! !

!ImperiumC3dTesteCivil methodsFor: 'fingir'!
fechaTudo
	^self! !

!ImperiumC3dTesteCivil methodsFor: 'fingir'!
encerraArvore
	vivo := false. feitos add: 'encerrado à força'! !

!ImperiumC3dTesteCivil methodsFor: 'fingir'!
soltar
	^self! !

!ImperiumC3dTesteCivil methodsFor: 'fingir'!
item: i
	^self! !

!ImperiumC3dTesteCivil methodsFor: 'fingir'!
ler: membro
	membro = 'Caption' ifTrue: [^'Autodesk Civil 3D 2025 - [' , documentos last , ']'].
	membro = 'Name' ifTrue: [^documentos last].
	membro = 'Count' ifTrue: [^documentos size].
	membro = 'IsQuiescent' ifTrue: [^true].
	(#('ActiveDocument' 'Documents') includes: membro) ifTrue: [^self].
	^self error: 'membro inesperado: ' , membro! !

!ImperiumC3dTesteCivil methodsFor: 'fingir'!
chamar: membro
	^self chamar: membro com: #()! !

!ImperiumC3dTesteCivil methodsFor: 'fingir'!
chamar: membro com: args
	membro = 'GetAcadState' ifTrue: [^self].
	membro = 'GetVariable' ifTrue: [^variaveis at: args first ifAbsent: [7]].
	membro = 'SetVariable' ifTrue: [^variaveis at: args first put: args second].
	membro = 'SendCommand' ifTrue: [^aoEnviar value: args first].
	membro = 'Open' ifTrue: [documentos add: (ImperiumPrograma nomeDoArquivo: args first)].
	membro = 'Close' ifTrue: [documentos removeLast].
	membro = 'Quit' ifTrue: [vivo := false].
	feitos add: membro! !

!ImperiumC3dTesteSessao class methodsFor: 'lugares'!
chave
	^'HKCU\Software\imperium_trabalho_teste_c3d_sessao'! !

!ImperiumC3dTesteSessao class methodsFor: 'lugares'!
trava
	^ImperiumC3d pastaDeSaida , '\teste_com.lock'! !

!ImperiumC3dTesteSessao class methodsFor: 'lugares'!
pendencia
	^ImperiumC3d pastaDeSaida , '\teste_pendencia.txt'! !

!ImperiumC3dTesteSessao methodsFor: 'fingir'!
civil: c
	civil := c! !

!ImperiumC3dTesteSessao methodsFor: 'fingir'!
lanca
	proc := civil! !

!ImperiumC3dTesteSessao methodsFor: 'fingir'!
liga
	aplicacao := civil! !

!ImperiumC3dTesteSessao methodsFor: 'fingir'!
ram
	^40.0! !

!ImperiumC3dTesteSessao methodsFor: 'fingir'!
vivo
	^proc notNil and: [civil vivo]! !

!ImperiumC3dTesteSessao methodsFor: 'fingir'!
pastaDaSessao
	^pasta! !
