'Imperium-Caixa-Win: chamadas do Windows da família Caixa (hash pelo BCrypt, varredura de pasta, caminho real, cópia por cima, janelas). Requer FFI, Imperium-PonteProcesso e Imperium-Sistema. 26/12/2026.'!

Object subclass: #ImperiumCaixaWin
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Caixa'!

!ImperiumCaixaWin commentStamp: 'W01 26/Dec/2026' prior: 0!
Só lado da classe: chamadas ao Windows usadas por ImperiumHash, ImperiumCaminho, ImperiumListagem, ImperiumNome e ImperiumJanela. Quem usa a família não precisa desta classe.!

!ImperiumCaixaWin class methodsFor: 'bcrypt'!
criaHash: alg em: h objeto: o tamanho: n segredo: s tamanho: m flags: f
	<apicall: int32 'BCryptCreateHash' (int64 byte* byte* uint32 byte* uint32 uint32) module: 'bcrypt.dll'>
	^self externalCallFailed! !

!ImperiumCaixaWin class methodsFor: 'bcrypt'!
somaHash: h dados: b tamanho: n flags: f
	<apicall: int32 'BCryptHashData' (int64 byte* uint32 uint32) module: 'bcrypt.dll'>
	^self externalCallFailed! !

!ImperiumCaixaWin class methodsFor: 'bcrypt'!
terminaHash: h em: b tamanho: n flags: f
	<apicall: int32 'BCryptFinishHash' (int64 byte* uint32 uint32) module: 'bcrypt.dll'>
	^self externalCallFailed! !

!ImperiumCaixaWin class methodsFor: 'bcrypt'!
destroiHash: h
	<apicall: int32 'BCryptDestroyHash' (int64) module: 'bcrypt.dll'>
	^self externalCallFailed! !

!ImperiumCaixaWin class methodsFor: 'kernel32'!
achaPrimeiro: nome nivel: n em: buf busca: b filtro: f flags: g
	<apicall: int64 'FindFirstFileExW' (byte* int32 byte* int32 byte* uint32) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumCaixaWin class methodsFor: 'kernel32'!
achaProximo: h em: buf
	<apicall: int32 'FindNextFileW' (int64 byte*) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumCaixaWin class methodsFor: 'kernel32'!
fechaBusca: h
	<apicall: int32 'FindClose' (int64) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumCaixaWin class methodsFor: 'kernel32'!
completo: nome tamanho: n em: buf parte: p
	<apicall: uint32 'GetFullPathNameW' (byte* uint32 byte* byte*) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumCaixaWin class methodsFor: 'kernel32'!
abre: nome acesso: a partilha: s seguranca: x criacao: c flags: f modelo: m
	<apicall: int64 'CreateFileW' (byte* uint32 uint32 byte* uint32 uint32 int64) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumCaixaWin class methodsFor: 'kernel32'!
nomeFinal: h em: buf tamanho: n flags: f
	<apicall: uint32 'GetFinalPathNameByHandleW' (int64 byte* uint32 uint32) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumCaixaWin class methodsFor: 'kernel32'!
normaliza: forma de: origem tamanho: n em: destino tamanho: m
	<apicall: int32 'NormalizeString' (int32 byte* int32 byte* int32) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumCaixaWin class methodsFor: 'kernel32'!
mapeia: local flags: f de: origem tamanho: n em: destino tamanho: m versao: v reservado: r ordem: o
	<apicall: int32 'LCMapStringEx' (byte* uint32 byte* int32 byte* int32 byte* byte* int64) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumCaixaWin class methodsFor: 'user32'!
abreArea: nome flags: f herda: h acesso: a
	<apicall: int64 'OpenDesktopW' (byte* uint32 int32 uint32) module: 'user32.dll'>
	^self externalCallFailed! !

!ImperiumCaixaWin class methodsFor: 'user32'!
fechaArea: h
	<apicall: int32 'CloseDesktop' (int64) module: 'user32.dll'>
	^self externalCallFailed! !

!ImperiumCaixaWin class methodsFor: 'user32'!
listaJanelas: area proxima: p filhas: c semImersivas: r linha: t maximo: n em: lista usado: u
	"A função que o EnumDesktopWindows usa por dentro; devolve a lista de uma vez, sem função de retorno. 0 = certo."
	<apicall: uint32 'NtUserBuildHwndList' (int64 int64 int32 int32 uint32 uint32 byte* byte*) module: 'win32u.dll'>
	^self externalCallFailed! !

!ImperiumCaixaWin class methodsFor: 'user32'!
visivel: h
	<apicall: int32 'IsWindowVisible' (int64) module: 'user32.dll'>
	^self externalCallFailed! !

!ImperiumCaixaWin class methodsFor: 'user32'!
titulo: h em: buf tamanho: n
	<apicall: int32 'InternalGetWindowText' (int64 byte* int32) module: 'user32.dll'>
	^self externalCallFailed! !

!ImperiumCaixaWin class methodsFor: 'apoio'!
w: umTexto
	"UTF-16 terminado em zero"
	^ImperiumWin32 utf16De: umTexto asString! !

!ImperiumCaixaWin class methodsFor: 'apoio'!
texto: buf desde: i caracteres: n
	"n unidades UTF-16 a partir do byte i de buf; o caso comum (só ASCII) não passa pela conversão"
	| s u |
	n = 0 ifTrue: [^''].
	s := String new: n.
	1 to: n do: [:k |
		u := buf uint16At: i + (k * 2) - 2.
		u > 127 ifTrue: [^ImperiumTexto deBytes: (ImperiumTexto utf16: (buf copyFrom: i to: i + (n * 2) - 1) desde: 1 grande: false)].
		s basicAt: k put: u].
	^s! !

!ImperiumCaixaWin class methodsFor: 'arquivos'!
abreLeitura: umCaminho
	"Handle de leitura com toda a partilha (vale para arquivo aberto no Excel); ImperiumErro se não der"
	| h |
	h := self abre: (self w: (ImperiumCaminho longo: umCaminho)) acesso: 16r80000000 partilha: 7 seguranca: nil criacao: 3 flags: 16r08000000 modelo: 0.
	h = -1 ifTrue: [^ImperiumErro signal: 'não consegui ler ' , umCaminho , ' (erro ' , ImperiumWin32 ultimoErro printString , ' do Windows)'].
	^h! !

!ImperiumCaixaWin class methodsFor: 'arquivos'!
blocosDe: umCaminho do: umBloco
	"Lê o arquivo em pedaços de 1 MB; o bloco recebe o buffer (reaproveitado) e quantos bytes valem"
	| h buf lidos n |
	h := self abreLeitura: umCaminho.
	[buf := ByteArray new: 1048576.
	 lidos := ByteArray new: 4.
	 [(ImperiumWin32 le: h buffer: buf tamanho: 1048576 lidos: lidos sobreposto: nil) = 0
		ifTrue: [ImperiumErro signal: 'a leitura falhou no meio de ' , umCaminho , ' (erro ' , ImperiumWin32 ultimoErro printString , ' do Windows)'].
	  (n := lidos uint32At: 1) > 0] whileTrue: [umBloco value: buf value: n]]
		ensure: [ImperiumWin32 fecha: h]! !

!ImperiumCaixaWin class methodsFor: 'arquivos'!
copia: origem para: destino
	"Grava por cima, no próprio arquivo (zera e escreve, sem apagar nem mover antes: armadilha do Google Drive). Não copia a data."
	| h escritos |
	h := self abre: (self w: (ImperiumCaminho longo: destino)) acesso: 16r40000000 partilha: 3 seguranca: nil criacao: 2 flags: 128 modelo: 0.
	h = -1 ifTrue: [^ImperiumErro signal: 'não consegui gravar ' , destino , ' (erro ' , ImperiumWin32 ultimoErro printString , ' do Windows)'].
	escritos := ByteArray new: 4.
	[self blocosDe: origem do: [:b :n |
		((ImperiumWin32 escreve: h buffer: b tamanho: n escritos: escritos sobreposto: nil) = 0 or: [(escritos uint32At: 1) ~= n])
			ifTrue: [ImperiumErro signal: 'a gravação falhou no meio de ' , destino]]]
		ensure: [ImperiumWin32 fecha: h]! !
