'Imperium-Revit-Mentira: RevitBridge de mentira para o teste.st (não entra na imagem). Fala o protocolo do Live.cs (uma linha JSON por conexão), guarda os pedidos e imita o REPL: biblioteca ausente, velha ou carregada, ensaio, erros. 27/12/2026.'!

Object subclass: #ImperiumRevitMentira
	instanceVariableNames: 'porta escuta processo pedidos hash avisos resultados'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Revit-Teste'!

!ImperiumRevitMentira class methodsFor: 'criacao'!
em: n
	^self new sobe: n! !

!ImperiumRevitMentira methodsFor: 'vida'!
sobe: n
	Socket initializeNetwork.
	porta := n. self zera.
	escuta := Socket newTCP.
	escuta listenOn: n backlogSize: 16 interface: #[127 0 0 1].
	processo := [self laco] forkAt: Processor userSchedulingPriority + 1! !

!ImperiumRevitMentira methodsFor: 'vida'!
fecha
	processo ifNotNil: [processo terminate]. processo := nil.
	escuta ifNotNil: [escuta destroy]. escuta := nil! !

!ImperiumRevitMentira methodsFor: 'vida'!
zera
	"Revit recém-aberto: sem biblioteca, complemento v_det10"
	pedidos := OrderedCollection new. hash := nil. avisos := true. resultados := Dictionary new! !

!ImperiumRevitMentira methodsFor: 'vida'!
laco
	[| s | s := escuta waitForAcceptFor: 2.
	s ifNotNil: [[self atende: s] on: Error do: [:e | nil]. s closeAndDestroy: 1]] repeat! !

!ImperiumRevitMentira methodsFor: 'vida'!
atende: s
	| buf t n lf bytes |
	lf := Character lf. buf := String new: 65536. t := WriteStream on: String new.
	[n := s receiveDataTimeout: 5 into: buf.
	n > 0 ifTrue: [t nextPutAll: (buf copyFrom: 1 to: n)].
	n > 0 and: [(buf at: n) ~= lf]] whileTrue.
	t := t contents.
	(t includes: lf) ifFalse: [^self].
	bytes := self responde: (Json readFrom: (ImperiumWin32 textoDeUtf8: t asByteArray) readStream).
	s sendData: (ImperiumPython json: bytes) , (String with: lf)! !

!ImperiumRevitMentira methodsFor: 'acesso'!
pedidos
	^pedidos! !

!ImperiumRevitMentira methodsFor: 'acesso'!
quando: trecho devolve: umDicionario
	"resposta gravada para o exec cujo código contém trecho"
	resultados at: trecho put: umDicionario! !

!ImperiumRevitMentira methodsFor: 'respostas'!
ok: pares
	| d |
	d := Dictionary new at: 'ok' put: true; yourself.
	pares pairsDo: [:k :v | d at: k put: v].
	^d! !

!ImperiumRevitMentira methodsFor: 'respostas'!
falha: texto diag: lista
	| d |
	d := Dictionary new at: 'ok' put: false; at: 'error' put: texto; at: 'ms' put: 3; yourself.
	lista ifNil: [d at: 'rolled_back' put: true; at: 'out' put: ''; at: 'trace' put: 'at Submission#3'] ifNotNil: [d at: 'diagnostics' put: lista].
	^d! !

!ImperiumRevitMentira methodsFor: 'respostas'!
responde: p
	| cmd |
	cmd := p at: 'cmd'.
	cmd = 'ping' ifTrue: [^self ok: #('pong' true)].
	pedidos add: p.
	cmd = 'exec' ifTrue: [^self exec: p].
	cmd = 'state' ifTrue: [ | d |
		d := self ok: {'doc'. 'Casa ção'. 'path'. 'C:\x\Casa ção.rvt'. 'modified'. false. 'pending_changes'. 0. 'view'. (Dictionary new at: 'id' put: 5; at: 'name' put: 'Térreo'; at: 'type' put: 'FloorPlan'; yourself). 'selection'. #(). 'keys'. 7. 'open_docs'. #('Casa ção')}.
		avisos ifTrue: [d at: 'doc_warnings' put: 2].
		^d].
	cmd = 'changes' ifTrue: [ | e c |
		e := [:cat | Dictionary new at: 'id' put: 9; at: 'cat' put: cat; at: 'name' put: 'n'; yourself].
		c := Dictionary new at: 't' put: '10:00:01'; at: 'doc' put: 'Casa'; at: 'tx' put: 'Mover'; at: 'op' put: 'TransactionCommitted'; at: 'added' put: #(1 2); at: 'modified' put: #(3); at: 'deleted' put: #(); at: 'elements' put: {e value: 'Paredes'. e value: 'Paredes'. e value: 'Portas'}; yourself.
		^self ok: {'changes'. {c}}].
	cmd = 'docs' ifTrue: [^self ok: {'docs'. {Dictionary new at: 'title' put: 'Casa'; at: 'path' put: 'C:\x'; at: 'active' put: true; yourself}}].
	cmd = 'levels' ifTrue: [^self ok: {'levels'. {Dictionary new at: 'name' put: 'Térreo'; at: 'elev_cm' put: 0; yourself}}].
	(#('open' 'new' 'save' 'reset') includes: cmd) ifTrue: [^self ok: {'title'. 'Casa'. 'path'. (p at: 'path' ifAbsent: ['C:\x\Casa.rvt'])}].
	^self falha: 'comando desconhecido: ' , cmd diag: nil! !

!ImperiumRevitMentira methodsFor: 'respostas'!
exec: p
	| c i h dry |
	c := p at: 'code'. dry := (p at: 'dry' ifAbsent: [false]) == true.
	(p at: 'fresh' ifAbsent: [false]) == true ifTrue: [hash := nil].
	i := c indexOfSubCollection: '_libHash = "' startingAt: (c size - 40 max: 1).
	(i > 0 and: [c size > 1000]) ifTrue: [hash := c copyFrom: i + 12 to: i + 23. ^self ok: {'result'. hash. 'out'. ''. 'ms'. 900. 'vars'. #('_libHash')}].
	c = '_libHash' ifTrue: [^hash ifNil: [self falha: 'compilação' diag: #('(1,1): error CS0103: The name ''_libHash'' does not exist')] ifNotNil: [self ok: {'result'. hash. 'ms'. 1}]].
	c = 'VELHA' ifTrue: [hash := 'aaaaaaaaaaaa'. ^self ok: {'ms'. 1}].
	c = 'SEMAVISOS' ifTrue: [avisos := false. ^self ok: {'ms'. 1}].
	(c beginsWith: '__L("') ifTrue: [
		h := c copyFrom: 6 to: 17.
		hash ifNil: [^self falha: 'compilação' diag: #('(1,1): error CS0103: The name ''__L'' does not exist in the current context')].
		h = hash ifFalse: [^(c includesSubString: 'FUNCAO_NOVA')
			ifTrue: [self falha: 'compilação' diag: #('(1,20): error CS0103: The name ''FUNCAO_NOVA'' does not exist')]
			ifFalse: [self falha: 'Exception: LIB_STALE' diag: nil]]].
	resultados keysAndValuesDo: [:k :v | (c includesSubString: k) ifTrue: [^v]].
	(c includesSubString: 'ERRO_NULL') ifTrue: [^self falha: 'NullReferenceException: Object reference not set' diag: nil].
	(c includesSubString: 'ERRO_CS0103') ifTrue: [^self falha: 'compilação' diag: #('(1,20): error CS0103: The name ''x'' does not exist')].
	^self ok: {'result'. 'feito ção'. 'out'. ''. 'tx'. (dry ifTrue: ['ensaio (desfeito)'] ifFalse: ['Committed']). 'dry'. (dry ifTrue: [true]). 'diff'. (Dictionary new at: 'added' put: 3; at: 'modified' put: 1; at: 'deleted' put: 0; at: 'cats' put: (Dictionary new at: 'Paredes' put: '+3 ~1'; yourself); at: 'added_ids' put: #(11 12); yourself). 'warnings'. nil. 'ms'. 42. 'vars'. #('_x' 'w')}! !
