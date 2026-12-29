'Imperium-Cad-AccoreWin: chamadas do Windows usadas pelo ImperiumAccore (SHA-256, copia, caminho real, registro do FILEDIA) e as guardas do acervo. Requer: FFI, Imperium-Sistema. 26/12/2026.'!

Object subclass: #ImperiumAccoreWin
	instanceVariableNames: ''
	classVariableNames: 'Protegidas'
	poolDictionaries: ''
	category: 'Imperium-Cad'!

!ImperiumAccoreWin commentStamp: 'agB 26/Dec/2026' prior: 0!
Só lado da classe. sha256: arquivo; copia: de para: (nunca sobre arquivo existente); move:para:; real: (caminho completo, junção resolvida, minúsculas); protegido: (pasta protegida); confereSaida:entradas:permitir:; filedia, restauraFiledia. Tudo com as APIs do Windows pelo FFI, sem Python e sem PowerShell.!

!ImperiumAccoreWin class methodsFor: 'api'!
apiCompleto: nome tamanho: n em: buf parte: p
	<apicall: uint32 'GetFullPathNameW' (byte* uint32 byte* byte*) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumAccoreWin class methodsFor: 'api'!
apiAbre: nome acesso: a partilha: s seguranca: x criacao: c flags: f modelo: m
	<apicall: int64 'CreateFileW' (byte* uint32 uint32 byte* uint32 uint32 int64) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumAccoreWin class methodsFor: 'api'!
apiNomeFinal: h em: buf tamanho: n flags: f
	<apicall: uint32 'GetFinalPathNameByHandleW' (int64 byte* uint32 uint32) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumAccoreWin class methodsFor: 'api'!
apiFecha: h
	<apicall: int32 'CloseHandle' (int64) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumAccoreWin class methodsFor: 'api'!
apiCopia: de para: para falhaSeExiste: f
	<apicall: int32 'CopyFileW' (byte* byte* int32) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumAccoreWin class methodsFor: 'api'!
apiMove: de para: para flags: f
	<apicall: int32 'MoveFileExW' (byte* byte* uint32) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumAccoreWin class methodsFor: 'api'!
apiAtributos: nome valor: v
	<apicall: int32 'SetFileAttributesW' (byte* uint32) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumAccoreWin class methodsFor: 'api'!
apiErro
	<apicall: uint32 'GetLastError' (void) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumAccoreWin class methodsFor: 'api'!
apiCriaHash: alg em: h objeto: o tamanho: n segredo: s tamanho: m flags: f
	<apicall: int32 'BCryptCreateHash' (int64 byte* byte* uint32 byte* uint32 uint32) module: 'bcrypt.dll'>
	^self externalCallFailed! !

!ImperiumAccoreWin class methodsFor: 'api'!
apiSoma: h dados: b tamanho: n flags: f
	<apicall: int32 'BCryptHashData' (int64 byte* uint32 uint32) module: 'bcrypt.dll'>
	^self externalCallFailed! !

!ImperiumAccoreWin class methodsFor: 'api'!
apiTermina: h em: b tamanho: n flags: f
	<apicall: int32 'BCryptFinishHash' (int64 byte* uint32 uint32) module: 'bcrypt.dll'>
	^self externalCallFailed! !

!ImperiumAccoreWin class methodsFor: 'api'!
apiDestroi: h
	<apicall: int32 'BCryptDestroyHash' (int64) module: 'bcrypt.dll'>
	^self externalCallFailed! !

!ImperiumAccoreWin class methodsFor: 'api'!
apiLeRegistro: raiz chave: k nome: n flags: f tipo: t dados: d tamanho: s
	<apicall: int32 'RegGetValueW' (int64 byte* byte* uint32 byte* byte* byte*) module: 'advapi32.dll'>
	^self externalCallFailed! !

!ImperiumAccoreWin class methodsFor: 'api'!
apiGravaRegistro: raiz chave: k nome: n tipo: t dados: d tamanho: s
	<apicall: int32 'RegSetKeyValueW' (int64 byte* byte* uint32 byte* uint32) module: 'advapi32.dll'>
	^self externalCallFailed! !

!ImperiumAccoreWin class methodsFor: 'arquivos'!
w: umTexto
	^ImperiumWin32 utf16De: umTexto asString! !

!ImperiumAccoreWin class methodsFor: 'arquivos'!
textoDe: buf caracteres: n
	n = 0 ifTrue: [^''].
	^ImperiumTexto deBytes: (ImperiumTexto paraUtf8: #[255 254] , (buf copyFrom: 1 to: n * 2))! !

!ImperiumAccoreWin class methodsFor: 'arquivos'!
sha256: umCaminho
	"SHA-256 em hexadecimal minúsculo, em blocos de 1 MB"
	| hb h r saida |
	hb := ByteArray new: 8.
	r := self apiCriaHash: 16r41 em: hb objeto: nil tamanho: 0 segredo: nil tamanho: 0 flags: 0.
	r = 0 ifFalse: [^ImperiumErro signal: 'ImperiumAccore: BCryptCreateHash falhou (' , r printString , ')'].
	h := hb int64At: 1.
	saida := ByteArray new: 32.
	[[umCaminho asFileEntry readStreamDo: [:s | | b |
		s binary.
		[(b := s next: 1048576) isNil or: [b isEmpty]] whileFalse: [
			b := b asByteArray.
			(self apiSoma: h dados: b tamanho: b size flags: 0) = 0 ifFalse: [ImperiumErro signal: 'ImperiumAccore: BCryptHashData falhou']]]]
		on: Error do: [:e |
			(e isKindOf: ImperiumErro) ifTrue: [e pass].
			ImperiumErro signal: 'ImperiumAccore: não consegui ler ' , umCaminho].
	(self apiTermina: h em: saida tamanho: 32 flags: 0) = 0 ifFalse: [ImperiumErro signal: 'ImperiumAccore: BCryptFinishHash falhou']]
		ensure: [self apiDestroi: h].
	^String streamContents: [:ws |
		saida do: [:b | ws nextPut: ('0123456789abcdef' at: (b bitShift: -4) + 1); nextPut: ('0123456789abcdef' at: (b bitAnd: 15) + 1)]]! !

!ImperiumAccoreWin class methodsFor: 'arquivos'!
copia: de para: para
	"Cópia nova, com a data do original e sem o atributo somente leitura; destino existente é erro"
	(self apiCopia: (self w: de) para: (self w: para) falhaSeExiste: 1) = 0 ifTrue: [
		^ImperiumErro signal: 'ImperiumAccore: não copiei ' , de , ' para ' , para , ' (erro ' , self apiErro printString , ')'].
	self apiAtributos: (self w: para) valor: 128.
	^para! !

!ImperiumAccoreWin class methodsFor: 'arquivos'!
move: de para: para substituindo: sim
	"Move entre pastas ou discos (COPY_ALLOWED + WRITE_THROUGH); só troca o destino existente com sim = true"
	(self apiMove: (self w: de) para: (self w: para) flags: 2 + 8 + (sim == true ifTrue: [1] ifFalse: [0])) = 0 ifTrue: [
		^ImperiumErro signal: 'ImperiumAccore: não gravei ' , para , ' (erro ' , self apiErro printString , ')'].
	^para! !

!ImperiumAccoreWin class methodsFor: 'caminhos'!
completo: umCaminho
	"Caminho absoluto, com barras do Windows e sem . nem .."
	| buf n |
	buf := ByteArray new: 65536.
	n := self apiCompleto: (self w: umCaminho) tamanho: 32767 em: buf parte: nil.
	n = 0 ifTrue: [^umCaminho asString].
	^self textoDe: buf caracteres: n! !

!ImperiumAccoreWin class methodsFor: 'caminhos'!
nomeFinal: umCaminho
	"Caminho com junções e links resolvidos, ou nil se não existir"
	| h buf n t |
	h := self apiAbre: (self w: umCaminho) acesso: 0 partilha: 7 seguranca: nil criacao: 3 flags: 16r02000000 modelo: 0.
	h = -1 ifTrue: [^nil].
	buf := ByteArray new: 65536.
	[n := self apiNomeFinal: h em: buf tamanho: 32767 flags: 0] ensure: [self apiFecha: h].
	(n = 0 or: [n > 32767]) ifTrue: [^nil].
	t := self textoDe: buf caracteres: n.
	(t beginsWith: '\\?\UNC\') ifTrue: [^'\\' , (t copyFrom: 9 to: t size)].
	(t beginsWith: '\\?\') ifTrue: [^t copyFrom: 5 to: t size].
	^t! !

!ImperiumAccoreWin class methodsFor: 'caminhos'!
resolvido: umCaminho
	"Como o realpath: resolve a parte que existe e acrescenta o resto"
	| c resto i r |
	c := self completo: umCaminho.
	(c size > 3 and: [c last = $\]) ifTrue: [c := c copyFrom: 1 to: c size - 1].
	resto := ''.
	[(r := self nomeFinal: c) isNil] whileTrue: [
		i := c lastIndexOf: $\.
		(i <= 3) ifTrue: [^c , resto].
		resto := (c copyFrom: i to: c size) , resto.
		c := c copyFrom: 1 to: i - 1.
		c size = 2 ifTrue: [^c , resto]].
	(r last = $\ and: [resto notEmpty]) ifTrue: [r := r copyFrom: 1 to: r size - 1].
	^r , resto! !

!ImperiumAccoreWin class methodsFor: 'caminhos'!
real: umCaminho
	"Forma de comparação: resolvido e em minúsculas"
	^(self resolvido: umCaminho) asLowercase! !

!ImperiumAccoreWin class methodsFor: 'guardas'!
pastasProtegidas
	"Onde a biblioteca nunca grava sem permissão expressa: a lista fixada por pastasProtegidas: ou, sem ela, a variável de ambiente IMPERIUM_PROTEGIDOS (caminhos separados por ;). Vazia = nenhuma."
	| v |
	Protegidas ifNotNil: [^Protegidas].
	v := ImperiumWin32 variavel: 'IMPERIUM_PROTEGIDOS'.
	v isNil ifTrue: [^#()].
	^((v findTokens: ';') collect: [:p | p withBlanksTrimmed copyReplaceAll: '/' with: '\']) asArray reject: [:p | p isEmpty]! !

!ImperiumAccoreWin class methodsFor: 'guardas'!
pastasProtegidas: umaLista
	"Fixa a lista de pastas protegidas no lugar da variável IMPERIUM_PROTEGIDOS (nil = volta à variável). Serve aos testes."
	Protegidas := umaLista! !

!ImperiumAccoreWin class methodsFor: 'guardas'!
protegido: umCaminho
	"Compara a forma resolvida e também a literal (vale com o Drive fechado)"
	| formas |
	formas := {self real: umCaminho. (self completo: umCaminho) asLowercase}.
	self pastasProtegidas do: [:p |
		{self real: p. p asLowercase} do: [:q | | base |
			base := q last = $\ ifTrue: [q] ifFalse: [q , '\'].
			formas do: [:f | ((f , '\') beginsWith: base) ifTrue: [^true]]]].
	^false! !

!ImperiumAccoreWin class methodsFor: 'guardas'!
confereSaida: saida entradas: lista permitir: permitido
	| r |
	r := self real: saida.
	lista do: [:e | (self real: e) = r ifTrue: [
		^ImperiumErro signal: 'RECUSADO: a saída é o próprio arquivo de entrada (' , saida , '). Grave numa cópia nova.']].
	(permitido ~~ true and: [self protegido: saida]) ifTrue: [
		^ImperiumErro signal: 'RECUSADO: ' , saida , ' está numa pasta protegida. Grave na pasta de trabalho ou use permitirAcervo.']! !

!ImperiumAccoreWin class methodsFor: 'filedia'!
chavesFiledia
	"AutoCAD / accoreconsole (8101) e Civil 3D (8100)"
	^#('Software\Autodesk\AutoCAD\R25.0\ACAD-8101:409\FixedProfile\General Configuration'
		'Software\Autodesk\AutoCAD\R25.0\ACAD-8100:409\FixedProfile\General Configuration')! !

!ImperiumAccoreWin class methodsFor: 'filedia'!
lFiledia: chave
	| d t |
	d := ByteArray new: 4.
	t := ByteArray new: 4.
	t uint32At: 1 put: 4.
	(self apiLeRegistro: -2147483647 chave: (self w: chave) nome: (self w: 'FileDialog') flags: 16r10 tipo: nil dados: d tamanho: t) = 0 ifFalse: [^nil].
	^d uint32At: 1! !

!ImperiumAccoreWin class methodsFor: 'filedia'!
filedia
	"Array com o FileDialog do AutoCAD e do Civil 3D (nil = perfil inexistente)"
	^self chavesFiledia collect: [:k | self lFiledia: k]! !

!ImperiumAccoreWin class methodsFor: 'filedia'!
gravaFiledia: valor
	"Só nos perfis que já existem. Answer os perfis alterados."
	| mudou d |
	mudou := OrderedCollection new.
	d := ByteArray new: 4.
	d uint32At: 1 put: valor.
	self chavesFiledia do: [:k | | v |
		v := self lFiledia: k.
		(v notNil and: [v ~= valor]) ifTrue: [
			(self apiGravaRegistro: -2147483647 chave: (self w: k) nome: (self w: 'FileDialog') tipo: 4 dados: d tamanho: 4) = 0
				ifTrue: [mudou add: (k findTokens: '\') fifth]]].
	^mudou asArray! !

!ImperiumAccoreWin class methodsFor: 'filedia'!
restauraFiledia
	"O accoreconsole deixa FileDialog = 0 e o usuário perde a janela de abrir e salvar: devolve 1"
	^self gravaFiledia: 1! !
