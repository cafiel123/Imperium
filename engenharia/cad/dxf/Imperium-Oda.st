'Imperium-Oda: DWG <-> DXF pelo ODA File Converter, sem janela, com cache, e as guardas do acervo (cad_comum.py e dwg_converte.py em Smalltalk). 26/12/2026.'!

Object subclass: #ImperiumOda
	instanceVariableNames: ''
	classVariableNames: 'PastaCache Protegidas'
	poolDictionaries: ''
	category: 'Imperium-Cad'!
ImperiumOda comment: 'Lado da classe. dxfEmCache: dwg; converter: arquivos para: ''dwg'' saida: pasta; protegido:, checaSaida:entradas:permitirAcervo:, sha256:. O original nunca é aberto para escrita e nada se grava no acervo sem permitirAcervo: true.'!

!ImperiumOda class methodsFor: 'kernel32'!
abre: nome acesso: a partilha: p seguranca: s modo: m marcas: f modelo: t
	<apicall: int64 'CreateFileW' (byte* uint32 uint32 int64 uint32 uint32 int64) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumOda class methodsFor: 'kernel32'!
nomeFinal: h em: b tamanho: n marcas: f
	<apicall: uint32 'GetFinalPathNameByHandleW' (int64 byte* uint32 uint32) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumOda class methodsFor: 'kernel32'!
nomeCompleto: nome tamanho: n em: b parte: p
	<apicall: uint32 'GetFullPathNameW' (byte* uint32 byte* int64) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumOda class methodsFor: 'kernel32'!
moveArquivo: a para: b marcas: f
	<apicall: int32 'MoveFileExW' (byte* byte* uint32) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumOda class methodsFor: 'kernel32'!
hash: alg segredo: s tam: ns entrada: e tam: ne saida: r tam: nr
	<apicall: int32 'BCryptHash' (int64 int64 uint32 byte* uint32 byte* uint32) module: 'bcrypt.dll'>
	^self externalCallFailed! !

!ImperiumOda class methodsFor: 'caminhos'!
programa
	^(ImperiumWin32 variavel: 'LOCALAPPDATA') , '\Programs\ODA\ODAFileConverter.exe'! !

!ImperiumOda class methodsFor: 'caminhos'!
pastaTrabalho
	"pasta de trabalho padrão das saídas (CSV, JSON, conversões): a variável de ambiente IMPERIUM_CAD_TRABALHO; sem ela, %LOCALAPPDATA%\imperium_trabalho\imperium_cad\saida"
	| v |
	v := ImperiumWin32 variavel: 'IMPERIUM_CAD_TRABALHO'.
	(v notNil and: [v withBlanksTrimmed notEmpty]) ifTrue: [^v withBlanksTrimmed copyReplaceAll: '/' with: '\'].
	^(ImperiumWin32 variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_cad\saida'! !

!ImperiumOda class methodsFor: 'caminhos'!
pastaCache
	^PastaCache ifNil: [self pastaTrabalho , '\_cache_dxf_imp']! !

!ImperiumOda class methodsFor: 'caminhos'!
pastaCache: umaPasta
	"nil volta ao padrão"
	PastaCache := umaPasta! !

!ImperiumOda class methodsFor: 'caminhos'!
absoluto: umCaminho
	"caminho completo do Windows, com barra invertida e sem . nem .."
	| b n |
	umCaminho isEmpty ifTrue: [ImperiumErro signal: 'ImperiumOda: caminho vazio'].
	b := ByteArray new: 65536.
	n := self nomeCompleto: (ImperiumWin32 utf16De: (umCaminho copyReplaceAll: '/' with: '\')) tamanho: 32767 em: b parte: 0.
	n = 0 ifTrue: [^umCaminho].
	^(ImperiumWin32 textoDeUtf16: (b copyFrom: 1 to: n + 1 * 2)) first! !

!ImperiumOda class methodsFor: 'caminhos'!
real: umCaminho
	"caminho em minúsculas com junções e links resolvidos (o que ainda não existe: resolve a parte que existe)"
	| c resto h b n r i |
	c := self absoluto: umCaminho. resto := ''.
	[(c size > 3 and: [c last = $\])] whileTrue: [c := c copyFrom: 1 to: c size - 1].
	[
		h := self abre: (ImperiumWin32 utf16De: c) acesso: 0 partilha: 7 seguranca: 0 modo: 3 marcas: 16r02000000 modelo: 0.
		h = -1 and: [c size > 3]] whileTrue: [
			i := c size. [i > 1 and: [(c at: i) ~= $\]] whileTrue: [i := i - 1].
			i <= 1 ifTrue: [^(c , resto) asLowercase].
			resto := (c copyFrom: i to: c size) , resto.
			c := c copyFrom: 1 to: i - 1.
			c size = 2 ifTrue: [c := c , '\'. resto := resto copyFrom: 2 to: resto size]].
	h = -1 ifTrue: [^(c , resto) asLowercase].
	b := ByteArray new: 65536.
	n := self nomeFinal: h em: b tamanho: 32767 marcas: 0.
	ImperiumWin32 fecha: h.
	r := n = 0 ifTrue: [c] ifFalse: [(ImperiumWin32 textoDeUtf16: (b copyFrom: 1 to: n + 1 * 2)) first].
	(r beginsWith: '\\?\UNC\') ifTrue: [r := '\\' , (r copyFrom: 9 to: r size)].
	(r beginsWith: '\\?\') ifTrue: [r := r copyFrom: 5 to: r size].
	^(r , resto) asLowercase! !

!ImperiumOda class methodsFor: 'guardas'!
protegidas
	"pastas onde a biblioteca nunca grava sem permissão expressa: a lista fixada por protegidas: ou, sem ela, a variável de ambiente IMPERIUM_PROTEGIDOS (caminhos separados por ;). Vazia = nenhuma."
	| v |
	Protegidas ifNotNil: [^Protegidas].
	v := ImperiumWin32 variavel: 'IMPERIUM_PROTEGIDOS'.
	v isNil ifTrue: [^#()].
	^((v findTokens: ';') collect: [:p | p withBlanksTrimmed copyReplaceAll: '/' with: '\']) asArray reject: [:p | p isEmpty]! !

!ImperiumOda class methodsFor: 'guardas'!
protegidas: umaLista
	"fixa a lista de pastas protegidas no lugar da variável IMPERIUM_PROTEGIDOS (nil = volta à variável); serve aos testes"
	Protegidas := umaLista! !

!ImperiumOda class methodsFor: 'guardas'!
protegido: umCaminho
	"true se o caminho cai no acervo, mesmo por junção"
	| cs |
	cs := {(self absoluto: umCaminho) asLowercase. self real: umCaminho}.
	self protegidas do: [:p | | d |
		d := p asLowercase. d last = $\ ifTrue: [d := d copyFrom: 1 to: d size - 1].
		cs do: [:c | (c = d or: [c beginsWith: d , '\']) ifTrue: [^true]]].
	^false! !

!ImperiumOda class methodsFor: 'guardas'!
checaSaida: saida entradas: entradas permitirAcervo: permitir
	"recusa gravar sobre uma entrada e, sem permitir, dentro do acervo"
	| r |
	r := self real: saida.
	entradas do: [:e | (self real: e) = r ifTrue: [
		ImperiumErro signal: 'RECUSADO: a saída é o próprio arquivo de entrada (' , saida , '). Grave numa cópia nova.']].
	(permitir ~~ true and: [self protegido: saida]) ifTrue: [
		ImperiumErro signal: 'RECUSADO: ' , saida , ' está numa pasta protegida. Grave na pasta de trabalho (padrão ' , self pastaTrabalho , ') ou use permitirAcervo: true.']! !

!ImperiumOda class methodsFor: 'guardas'!
pastaSaida: nome saida: umaPasta permitirAcervo: permitir
	"pasta de saída (nil = pasta de trabalho\nome), criada depois de conferir o acervo; devolve o caminho"
	| d |
	d := umaPasta isNil ifTrue: [self pastaTrabalho , '\' , nome] ifFalse: [self absoluto: umaPasta].
	self checaSaida: d entradas: #() permitirAcervo: permitir.
	d asDirectoryEntry assureExistence.
	^d! !

!ImperiumOda class methodsFor: 'hash'!
hash: bytes algoritmo: alg bytes: n
	| r |
	r := ByteArray new: n.
	(self hash: alg segredo: 0 tam: 0 entrada: bytes tam: bytes size saida: r tam: n) = 0 ifFalse: [
		ImperiumErro signal: 'ImperiumOda: BCryptHash falhou'].
	^r hex asLowercase! !

!ImperiumOda class methodsFor: 'hash'!
sha256: umCaminho
	"SHA-256 do arquivo em hexadecimal minúsculo"
	| b |
	b := umCaminho asFileEntry binaryContents asByteArray.
	b isEmpty ifTrue: [^'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855'].
	^self hash: b algoritmo: 16r41 bytes: 32! !

!ImperiumOda class methodsFor: 'nomes'!
nomeDe: umCaminho
	| i |
	i := umCaminho size. [i > 0 and: [('\/' includes: (umCaminho at: i)) not]] whileTrue: [i := i - 1].
	^umCaminho copyFrom: i + 1 to: umCaminho size! !

!ImperiumOda class methodsFor: 'nomes'!
pastaDe: umCaminho
	^umCaminho copyFrom: 1 to: umCaminho size - (self nomeDe: umCaminho) size - 1! !

!ImperiumOda class methodsFor: 'nomes'!
semExtensao: umNome
	| i |
	i := umNome size. [i > 0 and: [(umNome at: i) ~= $.]] whileTrue: [i := i - 1].
	^i > 1 ifTrue: [umNome copyFrom: 1 to: i - 1] ifFalse: [umNome]! !

!ImperiumOda class methodsFor: 'conversao'!
converte: origem naPasta: pastaOut para: formato versao: versao audit: audit limite: segundos
	"roda o ODA sobre um arquivo; devolve o caminho gerado. Uso interno: pastaOut é uma pasta vazia"
	| src out r exe pasta |
	exe := self programa.
	exe asFileEntry exists ifFalse: [ImperiumErro signal: 'ImperiumOda: ODA File Converter não encontrado em ' , exe].
	src := self absoluto: origem.
	pasta := self pastaDe: src. pasta size = 2 ifTrue: [pasta := pasta , '\.'].
	r := (ImperiumProcesso programa: exe argumentos: {pasta. pastaOut. versao. formato asUppercase. '0'. audit == true ifTrue: ['1'] ifFalse: ['0']. self nomeDe: src})
		limite: segundos; executa.
	out := pastaOut , '\' , (self semExtensao: (self nomeDe: src)) , '.' , formato asLowercase.
	(out asFileEntry exists and: [out asFileEntry fileSize > 0]) ifFalse: [
		ImperiumErro signal: 'ImperiumOda: o ODA não gerou ' , (self nomeDe: out) , (r tempoEsgotado
			ifTrue: [' (tempo esgotado em ' , segundos printString , ' s)']
			ifFalse: [' (arquivo corrompido, versão não suportada ou caminho inválido)'])].
	^out! !

!ImperiumOda class methodsFor: 'conversao'!
emPastaTemporaria: umBloco dentroDe: pasta
	| tmp |
	tmp := pasta , '\oda_' , ImperiumWin32 idDoProcessoAtual printString , '_' , Time primHighResClock printString.
	tmp asDirectoryEntry assureExistence.
	^[umBloco value: tmp] ensure: [
		[tmp asDirectoryEntry files do: [:f | f delete]. tmp asDirectoryEntry delete] on: Error do: [:e | e return: nil]]! !

!ImperiumOda class methodsFor: 'conversao'!
leva: origem para: destino
	"move o arquivo gerado. Destino que já existe é regravado no lugar (no Drive em streaming, apagar e recriar deixa 0 byte)"
	| s b |
	destino asFileEntry exists ifFalse: [
		(self moveArquivo: (ImperiumWin32 utf16De: origem) para: (ImperiumWin32 utf16De: destino) marcas: 2) = 0 ifTrue: [
			destino asFileEntry exists ifFalse: [ImperiumErro signal: 'ImperiumOda: não consegui gravar ' , destino , ' (erro ' , ImperiumWin32 ultimoErro printString , ')']].
		^destino].
	b := origem asFileEntry binaryContents asByteArray.
	s := destino asFileEntry fileAccessor privateWriteableFile: destino asFileEntry.
	[s binary. s truncate: 0. s nextPutAll: b] ensure: [s close].
	destino asFileEntry fileSize = b size ifFalse: [ImperiumErro signal: 'ImperiumOda: gravação incompleta em ' , destino].
	^destino! !

!ImperiumOda class methodsFor: 'conversao'!
chaveDe: umCaminho
	"identidade do arquivo: caminho real, tamanho e data (100 ns)"
	| info t d |
	info := ImperiumWin32Arquivo atributosDe: umCaminho.
	info isNil ifTrue: [ImperiumErro signal: 'ImperiumOda: arquivo não encontrado: ' , umCaminho].
	t := ((info uint32At: 29) bitShift: 32) + (info uint32At: 33).
	d := ((info uint32At: 25) bitShift: 32) + (info uint32At: 21).
	^(self hash: (ImperiumWin32 utf8De: (self real: umCaminho) , '|' , t printString , '|' , d printString) algoritmo: 16r31 bytes: 20) first: 16! !

!ImperiumOda class methodsFor: 'conversao'!
dxfEmCache: dwg
	"DXF (R2018) do DWG, do cache enquanto caminho, tamanho e data não mudarem"
	| destino pasta |
	pasta := self pastaCache.
	destino := pasta , '\' , (self chaveDe: (self absoluto: dwg)) , '.dxf'.
	destino asFileEntry exists ifTrue: [^destino].
	pasta asDirectoryEntry assureExistence.
	self emPastaTemporaria: [:tmp | | g |
		g := self converte: dwg naPasta: tmp para: 'DXF' versao: 'ACAD2018' audit: false limite: 600.
		destino asFileEntry exists ifFalse: [self leva: g para: destino]] dentroDe: pasta.
	destino asFileEntry exists ifFalse: [ImperiumErro signal: 'ImperiumOda: o DXF não chegou ao cache: ' , destino].
	^destino! !

!ImperiumOda class methodsFor: 'conversao'!
expande: lista
	"troca nome com * ou ? pelos arquivos que casam, em ordem de nome (só no nome, não na pasta)"
	| r |
	r := OrderedCollection new.
	lista do: [:c | | n p |
		n := self nomeDe: c.
		((n includes: $*) or: [n includes: $?])
			ifFalse: [r add: c]
			ifTrue: [
				p := self pastaDe: (self absoluto: c).
				(((p asDirectoryEntry fileNames select: [:x | (n asLowercase copyReplaceAll: '?' with: '#') match: x asLowercase])
					asSortedCollection: [:a :b | a asLowercase <= b asLowercase])) do: [:x | r add: p , '\' , x]]].
	^r! !

!ImperiumOda class methodsFor: 'conversao'!
converter: arquivos para: formato saida: pasta
	^self converter: arquivos para: formato saida: pasta versao: 'ACAD2018' audit: false substituir: false permitirAcervo: false! !

!ImperiumOda class methodsFor: 'conversao'!
converter: arquivos para: formato saida: pasta versao: versao audit: audit substituir: substituir permitirAcervo: permitir
	"arquivos: um caminho ou uma lista, com * e ? no nome. formato: 'dxf', 'dwg' ou nil (o contrário da entrada). pasta nil = pasta de trabalho\converte.
	 Devolve ImperiumTabela arquivo, situacao, saida, bytes, ms. O que já existe é pulado, salvo substituir: true"
	| out linhas |
	(#('ACAD9' 'ACAD10' 'ACAD12' 'ACAD13' 'ACAD14' 'ACAD2000' 'ACAD2004' 'ACAD2007' 'ACAD2010' 'ACAD2013' 'ACAD2018') includes: versao) ifFalse: [
		ImperiumErro signal: 'ImperiumOda: versão desconhecida: ' , versao].
	out := self pastaSaida: 'converte' saida: pasta permitirAcervo: permitir.
	linhas := (self expande: (arquivos isString ifTrue: [{arquivos}] ifFalse: [arquivos])) collect: [:arq | | src para dst t0 nome |
		src := self absoluto: arq. nome := self nomeDe: src.
		para := formato ifNil: [(src asLowercase endsWith: '.dwg') ifTrue: ['dxf'] ifFalse: ['dwg']].
		dst := out , '\' , (self semExtensao: nome) , '.' , para asLowercase.
		t0 := Time millisecondClockValue.
		[
			src asFileEntry exists ifFalse: [ImperiumErro signal: 'arquivo não encontrado'].
			self checaSaida: dst entradas: {src} permitirAcervo: permitir.
			(dst asFileEntry exists and: [substituir ~~ true])
				ifTrue: [{nome. 'PULADO (já existe)'. dst. dst asFileEntry fileSize. 0}]
				ifFalse: [
					self emPastaTemporaria: [:tmp | | g |
						g := self converte: src naPasta: tmp para: para versao: versao audit: audit limite: 600.
						self leva: g para: dst] dentroDe: self pastaTrabalho.
					{nome. 'OK'. dst. dst asFileEntry fileSize. Time millisecondClockValue - t0}]]
			on: Error do: [:e | e return: {nome. 'FALHA: ' , (e messageText ifNil: [e class name asString]). ''. 0. Time millisecondClockValue - t0}]].
	^ImperiumTabela colunas: #('arquivo' 'situacao' 'saida' 'bytes' 'ms') linhas: linhas asArray! !
