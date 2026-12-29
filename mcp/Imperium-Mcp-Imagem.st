'Imperium-Mcp-Imagem.st (agente H, 25/12/2026): SÓ para a imagem do MCP (monta_mcp.st), fora da imagem Imperium.
 Com o global ImperiumImagemMcp = true (só na imagem do MCP), dois métodos do Cuis 7.8 mudam:
 1. SystemDictionary>>openSourcesAndChanges (cópia do original com uma mudança):
 o .changes é aberto SÓ PARA LEITURA (entry readStream) em vez de appendStream. Motivo: o .changes aceita um escritor só; a segunda VM
 da mesma imagem não consegue abri-lo para escrita, o Cuis o deixa nil e a partida trava em checkIfAlreadyRunningOrStoppedNoExit
 (currentChangesName nil). Com leitura só, várias conversas abrem a mesma imagem ao mesmo tempo e as fontes seguem legíveis.
 2. ProcessorScheduler class>>idleProcess: sem nada para rodar, a VM dorme até 20 ms por vez (o original: 1 ms, mil despertares por
    segundo); o próximo Delay a acorda antes (Cog). Medido: CPU parada da VM do MCP caiu (ver LEIA-ME).
 Sem o global (ou false), os dois métodos fazem exatamente o que os originais fazem.'!

!SystemDictionary methodsFor: '*Imperium-Mcp'!
openSourcesAndChanges
	"Open the changes and sources files and install them in SourceFiles. Inform the user of problems.
	Note: SourcesName and imageName are full paths; changesName is a  
	local name."
	| sources changes entry msg lastQuitLogPosition snapshotChunk entryPathName |

	"Do not open source files if internalized (i.e. notNil)"
	sources := SourceFiles at: 1.
	sources ifNil: [
		entry := self defaultSourcesName asFullFileEntry.
		entry exists ifFalse: [
			entry := self alternativeSourcesName asFullFileEntry ].
		entry exists ifTrue: [
			sources := [ entry readStream ] on: FileDoesNotExistException do: [ nil ]]].
	(sources isNil and: [ Preferences at: #warnIfNoSourcesFile ])
		ifTrue: [
				msg := 'Cuis cannot locate the sources file named ' , entry pathName, '.', String newLineString,
					'Please check that the file is properly named and is in the same directory as this image.'.
			self logStartupError: msg.
		].

	"Do not open source files if internalized (i.e. notNil)"
	changes := SourceFiles at: 2.
	changes ifNil: [
		entry := self defaultChangesName asFullFileEntry.
		entryPathName := entry pathName.
		"Read the last snapshot chunk. Validate that the .changes file is appropriate for this image."
		entry exists
			ifTrue: [
				lastQuitLogPosition := self lastQuitLogPosition.
				lastQuitLogPosition > 0 ifTrue: [
					entry readStreamDo: [ :changesFile |
						changesFile position: lastQuitLogPosition.
						snapshotChunk := changesFile nextChunk ].
					((snapshotChunk beginsWith: self tagHeader) and: [
						snapshotChunk includesSubString: 'priorSource: ']) ifFalse: [
							(Preferences at: #warnIfNoChangesFile) ifTrue: [
								self logStartupError:
									'Incorrect changes file: ', entryPathName, String newLineString,
									'Missing code will be decompiled', String newLineString,
									'New source code will not be saved' ].
							entry := nil ]]]
			ifFalse: [
				(Preferences at: #warnIfNoChangesFile) ifTrue: [
					self logStartupError:
						'Could not find changes file: ', entryPathName, String newLineString,
						'Missing code will be decompiled', String newLineString,
						'New source code will not be saved' ].
				entry := nil ].
		"Imperium (agente H): na imagem do MCP o .changes é só lido, para várias VMs da mesma imagem ao mesmo tempo."
		(entry notNil and: [(self at: #ImperiumImagemMcp ifAbsent: [false]) == true]) ifTrue: [
			changes := [ entry readStream ] on: Error do: [ :e | nil ].
			entry := nil ].
		entry ifNotNil: [
			changes := [ entry appendStream ]
				on: FileWriteError
				do: [
					self logStartupError:
						'Could not write to changes file: ', entryPathName, String newLineString,
						'Changes file will not be used.', String newLineString,
						'Missing code will be decompiled', String newLineString,
						'New source code will not be saved'.
					nil ]]].
	ChangesInitialFileSize := changes ifNotNil: [ changes position ].

	SourceFiles := {sources. changes}.! !

!ProcessorScheduler class methodsFor: '*Imperium-Mcp'!
idleProcess
	"A default background process which is invisible.
	 Imperium (agente H): na imagem do MCP (global ImperiumImagemMcp = true) dorme até 20 ms por vez em vez de 1 ms."

	[true] whileTrue:
		[self relinquishProcessorForMicroseconds: ((Smalltalk at: #ImperiumImagemMcp ifAbsent: [false]) == true ifTrue: [20000] ifFalse: [1000])]! !
