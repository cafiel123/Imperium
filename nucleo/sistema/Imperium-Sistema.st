'Imperium-Sistema: objetos do sistema para a IA (bash, PowerShell, arquivos, pastas, HTTP, JSON) com respostas curtas e já estruturadas. Requer FFI, JSON, WebClient e a ponte de processos (nucleo\pontes\Imperium-PonteProcesso.st). Agente O, 25/12/2026.'!

Error subclass: #ImperiumErro
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Sistema'!

Object subclass: #ImperiumTexto
	instanceVariableNames: ''
	classVariableNames: 'NaoAscii'
	poolDictionaries: ''
	category: 'Imperium-Sistema'!

OrderedCollection subclass: #ImperiumLista
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Sistema'!

Object subclass: #ImperiumResultado
	instanceVariableNames: 'bruto comando tipo cacheLinhas'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Sistema'!

Object subclass: #ImperiumShell
	instanceVariableNames: 'limite maximo diretorio entrada ambiente'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Sistema'!

ImperiumShell subclass: #ImperiumBash
	instanceVariableNames: ''
	classVariableNames: 'Caminho'
	poolDictionaries: ''
	category: 'Imperium-Sistema'!

ImperiumShell subclass: #ImperiumPowerShell
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Sistema'!

Object subclass: #ImperiumArquivo
	instanceVariableNames: 'caminho entradaGuardada'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Sistema'!

Object subclass: #ImperiumWin32Arquivo
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Sistema'!

Object subclass: #ImperiumPasta
	instanceVariableNames: 'caminho'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Sistema'!

Object subclass: #ImperiumHttp
	instanceVariableNames: 'limite maximo cabecalhos'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Sistema'!

Object subclass: #ImperiumResposta
	instanceVariableNames: 'metodo url codigo cabecalhos bytes duracaoMs erro tempoEsgotado truncada limite textoGuardado'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Sistema'!

Object subclass: #ImperiumLeitorJson
	instanceVariableNames: 'bytes tam pos nivel'
	classVariableNames: 'Especiais'
	poolDictionaries: ''
	category: 'Imperium-Sistema'!

Object subclass: #ImperiumJson
	instanceVariableNames: 'dado'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Sistema'!

!ImperiumErro commentStamp: 'agO 25/Dec/2026' prior: 0!
Erro dos objetos do sistema, com mensagem em português (arquivo que já existe, chave de JSON que não existe etc.).!

!ImperiumTexto commentStamp: 'agO 25/Dec/2026' prior: 0!
Utilitários de texto (lado da classe): UTF-8 rápido (os trechos ASCII são pulados por primitiva), linhas a partir de bytes, cortes e números no padrão brasileiro.!

!ImperiumLista commentStamp: 'agO 25/Dec/2026' prior: 0!
Lista com printOn: curto (contagem + 10 primeiros itens, com corte). Ordenação e filtros que devolvem ImperiumLista: ordenadosPor: decrescentePor: maiores: menores: recentes: primeiras: ultimas: contendo: soma: nomes texto resumo.!

!ImperiumResultado commentStamp: 'agO 25/Dec/2026' prior: 0!
Resultado de ImperiumBash/ImperiumPowerShell rodar:. saida erro codigo ok linhas primeiras: ultimas: contendo: resumo duracaoMs tempoEsgotado truncada json bruto.!

!ImperiumShell commentStamp: 'agO 25/Dec/2026' prior: 0!
Base de ImperiumBash e ImperiumPowerShell. Padrões: limite de 30 s e 256 KB guardados de cada saída. (ImperiumBash new limite: 5; diretorio: 'C:\x'; rodar: 'ls')!

!ImperiumArquivo commentStamp: 'agO 25/Dec/2026' prior: 0!
Um arquivo pelo caminho. Leitura: existe tamanho data texto linhas contaLinhas linhasDe:ate: primeiras: ultimas: procurar: json. Gravação só por mensagem explícita: gravar: (nunca sobre arquivo existente), gravar:substituindo: true, acrescentar:. Não apaga.!

!ImperiumPasta commentStamp: 'agO 25/Dec/2026' prior: 0!
Uma pasta pelo caminho. arquivos arquivos: '*.st;*.md' pastas todosOsArquivos: contar contar: resumoArvore procurar:em: arquivo: pasta:.!

!ImperiumHttp commentStamp: 'agO 25/Dec/2026' prior: 0!
HTTP e HTTPS pelo WebClient do Cuis (SqueakSSL), com limite total de tempo. ImperiumHttp get: url. ImperiumHttp post: url texto: t. ImperiumHttp post: url json: objeto. (ImperiumHttp new limite: 5; cabecalho: 'Accept' valor: 'application/json'; get: url)!

!ImperiumResposta commentStamp: 'agO 25/Dec/2026' prior: 0!
Resposta HTTP: codigo cabecalhos cabecalho: texto json linhas contendo: primeiras: resumo ok tempoEsgotado truncada duracaoMs.!

!ImperiumLeitorJson commentStamp: 'agO 25/Dec/2026' prior: 0!
Leitor de JSON estrito (RFC 8259), sobre os bytes UTF-8: recusa com ImperiumErro de uma linha o texto vazio, o malformado e o que sobra depois do valor; E maiúsculo no expoente; \u com par substituto (emoji); até 1.000 níveis. Substituiu, em 25/12/2026, o leitor do pacote JSON, que aceitava entrada inválida e ignorava o E maiúsculo.!

!ImperiumJson commentStamp: 'agO 25/Dec/2026' prior: 0!
JSON como objeto: ImperiumJson ler: texto. em: 'a.b.0.c' (índice a partir de 0; negativo conta do fim). resumo chaves tamanho itens valores: texto textoIndentado. ImperiumJson escrever: objeto.!

!ImperiumTexto class methodsFor: 'utf8'!
conjuntoNaoAscii
	NaoAscii ifNil: [
		NaoAscii := ByteArray new: 256.
		129 to: 256 do: [:k | NaoAscii at: k put: 1]].
	^NaoAscii! !

!ImperiumTexto class methodsFor: 'utf8'!
utf8Valido: bytes
	"true se os bytes formam UTF-8 válido. Os trechos ASCII são pulados pela primitiva."
	| i n b tam conjunto |
	conjunto := self conjuntoNaoAscii.
	tam := bytes size.
	i := 1.
	[i <= tam and: [(i := ByteArray findFirstInBytes: bytes inSet: conjunto startingAt: i) > 0]] whileTrue: [
		b := bytes at: i.
		b < 16rC2 ifTrue: [^false].
		n := b < 16rE0 ifTrue: [1] ifFalse: [b < 16rF0 ifTrue: [2] ifFalse: [b < 16rF5 ifTrue: [3] ifFalse: [^false]]].
		i + n > tam ifTrue: [^false].
		1 to: n do: [:k | ((bytes at: i + k) bitAnd: 16rC0) = 16r80 ifFalse: [^false]].
		i := i + n + 1].
	^true! !

!ImperiumTexto class methodsFor: 'utf8'!
deBytes: bytes
	"Texto a partir de bytes UTF-8 (UnicodeString quando preciso); bytes que não são UTF-8 válido são lidos como Latin-1. Nunca falha."
	| b |
	bytes isEmpty ifTrue: [^String new].
	(String isAscii: bytes) ifTrue: [^bytes asString].
	b := self paraUtf8: bytes.
	(String isAscii: b) ifTrue: [^b asString].
	(self utf8Valido: b) ifFalse: [^b asString].
	^UnicodeString fromUtf8Bytes: b! !

!ImperiumTexto class methodsFor: 'utf8'!
paraUtf8: bytes
	"Bytes de arquivo -> bytes UTF-8 sem BOM: tira o BOM do UTF-8 e converte o UTF-16 com BOM (FF FE = little-endian, o que o PowerShell 5.1 grava com >; FE FF = big-endian)."
	bytes size >= 2 ifTrue: [
		((bytes at: 1) = 16rFF and: [(bytes at: 2) = 16rFE]) ifTrue: [^self utf16: bytes desde: 3 grande: false].
		((bytes at: 1) = 16rFE and: [(bytes at: 2) = 16rFF]) ifTrue: [^self utf16: bytes desde: 3 grande: true]].
	^self semBOM: bytes! !

!ImperiumTexto class methodsFor: 'utf8'!
utf16: bytes desde: inicio grande: bigEndian
	"UTF-16 -> bytes UTF-8; par substituto vira um code point só; substituto solto e byte ímpar sobrando viram U+FFFD"
	| ws i n u u2 par |
	ws := WriteStream on: (ByteArray new: bytes size).
	n := bytes size.
	par := [:k | bigEndian ifTrue: [((bytes at: k) bitShift: 8) + (bytes at: k + 1)] ifFalse: [(bytes at: k) + ((bytes at: k + 1) bitShift: 8)]].
	i := inicio.
	[i + 1 <= n] whileTrue: [
		u := par value: i.
		i := i + 2.
		(u between: 16rD800 and: 16rDBFF)
			ifTrue: [
				(i + 1 <= n and: [(u2 := par value: i) between: 16rDC00 and: 16rDFFF])
					ifTrue: [u := 16r10000 + ((u - 16rD800) bitShift: 10) + (u2 - 16rDC00). i := i + 2]
					ifFalse: [u := 16rFFFD]]
			ifFalse: [(u between: 16rDC00 and: 16rDFFF) ifTrue: [u := 16rFFFD]].
		u < 128 ifTrue: [ws nextPut: u] ifFalse: [ws nextPutAll: (self utf8DeCodigo: u)]].
	i <= n ifTrue: [ws nextPutAll: (self utf8DeCodigo: 16rFFFD)].
	^ws contents! !

!ImperiumTexto class methodsFor: 'utf8'!
utf8DeCodigo: cp
	"bytes UTF-8 de um code point"
	cp < 16r80 ifTrue: [^ByteArray with: cp].
	cp < 16r800 ifTrue: [^ByteArray with: 16rC0 + (cp bitShift: -6) with: 16r80 + (cp bitAnd: 63)].
	cp < 16r10000 ifTrue: [^ByteArray with: 16rE0 + (cp bitShift: -12) with: 16r80 + ((cp bitShift: -6) bitAnd: 63) with: 16r80 + (cp bitAnd: 63)].
	^ByteArray with: 16rF0 + (cp bitShift: -18) with: 16r80 + ((cp bitShift: -12) bitAnd: 63) with: 16r80 + ((cp bitShift: -6) bitAnd: 63) with: 16r80 + (cp bitAnd: 63)! !

!ImperiumTexto class methodsFor: 'utf8'!
bytesDe: umTexto
	"Bytes UTF-8 de um texto (String Latin-1, UnicodeString, Symbol, Text); ByteArray volta como está."
	umTexto isNil ifTrue: [^ByteArray new].
	(umTexto isKindOf: ByteArray) ifTrue: [^umTexto].
	^umTexto asString asUtf8Bytes! !

!ImperiumTexto class methodsFor: 'utf8'!
semBOM: bytes
	(bytes size >= 3 and: [(bytes at: 1) = 16rEF and: [(bytes at: 2) = 16rBB and: [(bytes at: 3) = 16rBF]]])
		ifTrue: [^bytes copyFrom: 4 to: bytes size].
	^bytes! !

!ImperiumTexto class methodsFor: 'linhas'!
linhasDeBytes: bytes
	"Array de textos, uma linha por elemento (LF ou CRLF); a quebra final não gera linha vazia."
	| lista ini fim f tam |
	lista := OrderedCollection new.
	tam := bytes size.
	ini := 1.
	[ini <= tam] whileTrue: [
		fim := ByteArray indexOfByte: 10 inBytes: bytes startingAt: ini.
		fim = 0 ifTrue: [fim := tam + 1].
		f := fim - 1.
		(f >= ini and: [(bytes at: f) = 13]) ifTrue: [f := f - 1].
		lista add: (self deBytes: (bytes copyFrom: ini to: f)).
		ini := fim + 1].
	^lista asArray! !

!ImperiumTexto class methodsFor: 'linhas'!
contaLinhas: bytes
	| n i tam |
	tam := bytes size.
	tam = 0 ifTrue: [^0].
	n := 0.
	i := 1.
	[(i := ByteArray indexOfByte: 10 inBytes: bytes startingAt: i) > 0] whileTrue: [
		n := n + 1.
		i := i + 1.
		i > tam ifTrue: [^n]].
	^n + 1! !

!ImperiumTexto class methodsFor: 'linhas'!
junta: umaLista
	| ws |
	ws := WriteStream on: String new.
	umaLista do: [:l | ws nextPutAll: l asString] separatedBy: [ws nextPut: Character lf].
	^ws contents! !

!ImperiumTexto class methodsFor: 'linhas'!
linhasDeTexto: umTexto
	^self linhasDeBytes: (self bytesDe: umTexto)! !

!ImperiumTexto class methodsFor: 'cortes'!
corta: umTexto em: n
	"O texto até n caracteres; o que passa vira a contagem do que ficou de fora."
	| t |
	t := umTexto asString.
	t size <= n ifTrue: [^t].
	^(t copyFrom: 1 to: n) , '... (+' , (t size - n) printString , ' caracteres)'! !

!ImperiumTexto class methodsFor: 'cortes'!
descricaoDe: x
	x isString ifTrue: [^x].
	^x printString! !

!ImperiumTexto class methodsFor: 'cortes'!
valorDe: x por: seletorOuBloco
	seletorOuBloco isSymbol ifTrue: [^x perform: seletorOuBloco].
	^seletorOuBloco value: x! !

!ImperiumTexto class methodsFor: 'numeros'!
milhar: n
	"Inteiro com ponto de milhar: 1.234.567"
	| s ws k |
	s := n abs printString.
	ws := WriteStream on: String new.
	n < 0 ifTrue: [ws nextPut: $-].
	1 to: s size do: [:i |
		ws nextPut: (s at: i).
		k := s size - i.
		(k > 0 and: [k \\ 3 = 0]) ifTrue: [ws nextPut: $.]].
	^ws contents! !

!ImperiumTexto class methodsFor: 'numeros'!
umDecimal: x
	| q |
	q := (x * 10) rounded.
	^(self milhar: q // 10) , ',' , (q \\ 10) printString! !

!ImperiumTexto class methodsFor: 'numeros'!
tamanhoLegivel: n
	n isNil ifTrue: [^'?'].
	n < 1024 ifTrue: [^n printString , ' B'].
	n < 1048576 ifTrue: [^(self umDecimal: n / 1024) , ' KB'].
	n < 1073741824 ifTrue: [^(self umDecimal: n / 1048576) , ' MB'].
	^(self umDecimal: n / 1073741824) , ' GB'! !

!ImperiumTexto class methodsFor: 'numeros'!
duracao: ms
	ms isNil ifTrue: [^'?'].
	ms < 1000 ifTrue: [^ms printString , ' ms'].
	^(self umDecimal: ms / 1000) , ' s'! !

!ImperiumTexto class methodsFor: 'numeros'!
conta: n de: singular
	"'1 arquivo', '2 arquivos', '1.234 linhas'"
	^self conta: n de: singular plural: singular , 's'! !

!ImperiumTexto class methodsFor: 'numeros'!
conta: n de: singular plural: plural
	^(self milhar: n) , ' ' , (n = 1 ifTrue: [singular] ifFalse: [plural])! !

!ImperiumTexto class methodsFor: 'numeros'!
dois: n
	^n < 10 ifTrue: ['0' , n printString] ifFalse: [n printString]! !

!ImperiumTexto class methodsFor: 'numeros'!
data: dt
	"dd/mm/aaaa hh:mm"
	dt isNil ifTrue: [^'?'].
	^(self dois: dt dayOfMonth) , '/' , (self dois: dt monthIndex) , '/' , dt yearNumber printString , ' ' , (self dois: dt hour) , ':' , (self dois: dt minute)! !

!ImperiumLista class methodsFor: 'criacao'!
de: umaColecao
	^self new addAll: umaColecao; yourself! !

!ImperiumLista methodsFor: 'printing'!
printOn: aStream
	| ws |
	ws := WriteStream on: String new.
	ws nextPutAll: 'ImperiumLista de '; nextPutAll: (ImperiumTexto conta: self size de: 'item' plural: 'itens').
	self isEmpty ifFalse: [
		ws nextPutAll: ': '.
		1 to: (self size min: 5) do: [:i |
			i > 1 ifTrue: [ws nextPutAll: ' | '].
			ws nextPutAll: (ImperiumTexto corta: (ImperiumTexto descricaoDe: (self at: i)) em: 100)].
		self size > 5 ifTrue: [ws nextPutAll: ' | ... (+'; print: self size - 5; nextPut: $)]].
	aStream nextPutAll: (ImperiumTexto corta: ws contents em: 700)! !

!ImperiumLista methodsFor: 'filtros'!
primeiras: n
	^self class de: (self asArray copyFrom: 1 to: (n min: self size))! !

!ImperiumLista methodsFor: 'filtros'!
ultimas: n
	^self class de: (self asArray copyFrom: (self size - n + 1 max: 1) to: self size)! !

!ImperiumLista methodsFor: 'filtros'!
ordenadosPor: seletorOuBloco
	"crescente pelo valor de cada item (#tamanho, #nome, #data, ou bloco)"
	| a |
	a := self asArray collect: [:x | (ImperiumTexto valorDe: x por: seletorOuBloco) -> x].
	a sort: [:p :q | p key <= q key].
	^self class de: (a collect: [:p | p value])! !

!ImperiumLista methodsFor: 'filtros'!
decrescentePor: seletorOuBloco
	| a |
	a := self asArray collect: [:x | (ImperiumTexto valorDe: x por: seletorOuBloco) -> x].
	a sort: [:p :q | p key >= q key].
	^self class de: (a collect: [:p | p value])! !

!ImperiumLista methodsFor: 'filtros'!
maiores: n
	"os n maiores por #tamanho"
	^(self decrescentePor: #tamanho) primeiras: n! !

!ImperiumLista methodsFor: 'filtros'!
menores: n
	^(self ordenadosPor: #tamanho) primeiras: n! !

!ImperiumLista methodsFor: 'filtros'!
recentes: n
	"os n mais recentes por #data"
	^(self decrescentePor: #data) primeiras: n! !

!ImperiumLista methodsFor: 'filtros'!
contendo: umTexto
	"itens cuja descrição contém o texto (sem diferença de caixa)"
	^self select: [:x | (ImperiumTexto descricaoDe: x) includesSubstring: umTexto asString caseSensitive: false]! !

!ImperiumLista methodsFor: 'filtros'!
soma: seletorOuBloco
	^self inject: 0 into: [:acc :x | acc + (ImperiumTexto valorDe: x por: seletorOuBloco)]! !

!ImperiumLista methodsFor: 'filtros'!
nomes
	^self collect: [:x | x nome]! !

!ImperiumLista methodsFor: 'texto'!
texto
	"um item por linha (cada um cortado em 300 caracteres; o todo em 20.000)"
	^ImperiumTexto corta: (ImperiumTexto junta: (self asArray collect: [:x | ImperiumTexto corta: (ImperiumTexto descricaoDe: x) em: 300])) em: 20000! !

!ImperiumLista methodsFor: 'texto'!
resumo
	| ws |
	self size <= 8 ifTrue: [^(ImperiumTexto conta: self size de: 'item' plural: 'itens') , (self isEmpty ifTrue: [''] ifFalse: [':' , (String with: Character lf) , self texto])].
	ws := WriteStream on: String new.
	ws print: self size; nextPutAll: ' itens; primeiros 5:'.
	1 to: 5 do: [:i | ws nextPut: Character lf; nextPutAll: (ImperiumTexto corta: (ImperiumTexto descricaoDe: (self at: i)) em: 160)].
	ws nextPut: Character lf; nextPutAll: 'últimos 2:'.
	self size - 1 to: self size do: [:i | ws nextPut: Character lf; nextPutAll: (ImperiumTexto corta: (ImperiumTexto descricaoDe: (self at: i)) em: 160)].
	^ws contents! !

!ImperiumLista methodsFor: 'json'!
comoJson
	^self asArray! !

!ImperiumResultado class methodsFor: 'criacao'!
de: umaSaida comando: umComando tipo: umTipo
	^self new setBruto: umaSaida comando: umComando tipo: umTipo! !

!ImperiumResultado methodsFor: 'initialization'!
setBruto: umaSaida comando: umComando tipo: umTipo
	bruto := umaSaida. comando := umComando. tipo := umTipo! !

!ImperiumResultado methodsFor: 'acesso'!
bruto
	"o ImperiumSaida da ponte de processos"
	^bruto! !

!ImperiumResultado methodsFor: 'acesso'!
comando
	^comando! !

!ImperiumResultado methodsFor: 'acesso'!
saida
	^bruto saida! !

!ImperiumResultado methodsFor: 'acesso'!
erro
	^bruto erro! !

!ImperiumResultado methodsFor: 'acesso'!
codigo
	^bruto codigo! !

!ImperiumResultado methodsFor: 'acesso'!
ok
	^bruto ok! !

!ImperiumResultado methodsFor: 'acesso'!
duracaoMs
	^bruto duracaoMs! !

!ImperiumResultado methodsFor: 'acesso'!
tempoEsgotado
	^bruto tempoEsgotado! !

!ImperiumResultado methodsFor: 'acesso'!
truncada
	^bruto truncada! !

!ImperiumResultado methodsFor: 'acesso'!
totalDeBytes
	^bruto totalDeBytes! !

!ImperiumResultado methodsFor: 'texto'!
linhas
	^cacheLinhas ifNil: [cacheLinhas := ImperiumTexto linhasDeBytes: bruto bytesSaida]! !

!ImperiumResultado methodsFor: 'texto'!
primeiras: n
	| ls |
	ls := self linhas.
	^ImperiumTexto junta: (ls copyFrom: 1 to: (n min: ls size))! !

!ImperiumResultado methodsFor: 'texto'!
ultimas: n
	"as n últimas linhas; com saída cortada, vêm do fim do que o programa escreveu"
	^bruto ultimas: n! !

!ImperiumResultado methodsFor: 'texto'!
contendo: umTexto
	"linhas da saída que contêm o texto (sem diferença de caixa), como 'n: linha'"
	| ls achados |
	ls := self linhas.
	achados := ImperiumLista new.
	1 to: ls size do: [:i |
		((ls at: i) includesSubstring: umTexto asString caseSensitive: false)
			ifTrue: [achados add: i printString , ': ' , (ImperiumTexto corta: (ls at: i) em: 200)]].
	^achados! !

!ImperiumResultado methodsFor: 'texto'!
json
	^ImperiumJson ler: self saida! !

!ImperiumResultado methodsFor: 'texto'!
resumo
	"contagem de linhas + começo + fim, com corte; e o começo do erro, se houver"
	| ls ws le |
	ls := self linhas.
	ws := WriteStream on: String new.
	ws nextPutAll: bruto printString.
	ls size <= 8
		ifTrue: [ls do: [:l | ws nextPut: Character lf; nextPutAll: (ImperiumTexto corta: l em: 160)]]
		ifFalse: [
			ws nextPut: Character lf; nextPutAll: 'primeiras 5:'.
			1 to: 5 do: [:i | ws nextPut: Character lf; nextPutAll: (ImperiumTexto corta: (ls at: i) em: 160)].
			ws nextPut: Character lf; nextPutAll: 'últimas 3:'.
			((self ultimas: 3) findTokens: (String with: Character lf)) do: [:l | ws nextPut: Character lf; nextPutAll: (ImperiumTexto corta: l em: 160)]].
	le := bruto linhasDeErro.
	le isEmpty ifFalse: [
		ws nextPut: Character lf; nextPutAll: 'erro ('; print: le size; nextPutAll: ' linhas):'.
		(le copyFrom: 1 to: (le size min: 3)) do: [:l | ws nextPut: Character lf; nextPutAll: (ImperiumTexto corta: l em: 160)]].
	^ImperiumTexto corta: ws contents em: 1000! !

!ImperiumResultado methodsFor: 'printing'!
printOn: aStream
	| ls le |
	aStream nextPutAll: 'ImperiumResultado '; print: bruto.
	ls := self linhas.
	ls isEmpty ifFalse: [
		aStream nextPutAll: ': '; nextPutAll: (ImperiumTexto corta: ls first em: 80).
		ls size > 1 ifTrue: [aStream nextPutAll: ' ...']].
	(self ok not and: [(le := bruto linhasDeErro) notEmpty]) ifTrue: [
		aStream nextPutAll: ' | erro: '; nextPutAll: (ImperiumTexto corta: le first em: 100)]! !

!ImperiumResultado methodsFor: 'json'!
comoJson
	^OrderedDictionary new
		at: 'tipo' put: tipo; at: 'codigo' put: self codigo; at: 'ok' put: self ok;
		at: 'tempoEsgotado' put: self tempoEsgotado; at: 'duracaoMs' put: self duracaoMs;
		at: 'linhas' put: self linhas size; at: 'resumo' put: self resumo; yourself! !

!ImperiumShell class methodsFor: 'criacao'!
new
	^super new iniciaPadroes! !

!ImperiumShell class methodsFor: 'atalhos'!
rodar: umComando
	^self new rodar: umComando! !

!ImperiumShell class methodsFor: 'atalhos'!
rodar: umComando limite: segundos
	^self new limite: segundos; rodar: umComando! !

!ImperiumShell methodsFor: 'initialization'!
iniciaPadroes
	limite := 30.
	maximo := 262144! !

!ImperiumShell methodsFor: 'opcoes'!
limite: segundos
	limite := segundos! !

!ImperiumShell methodsFor: 'opcoes'!
maximoDeBytes: n
	"quanto guardar de cada saída (padrão 256 KB); o resto só entra na contagem"
	maximo := n! !

!ImperiumShell methodsFor: 'opcoes'!
diretorio: umCaminho
	diretorio := umCaminho! !

!ImperiumShell methodsFor: 'opcoes'!
entrada: umTexto
	entrada := umTexto! !

!ImperiumShell methodsFor: 'opcoes'!
ambiente: umDicionario
	ambiente := umDicionario! !

!ImperiumShell methodsFor: 'executar'!
rodar: umComando
	| p |
	p := self preparar: umComando.
	p limite: limite; maximoDeBytes: maximo.
	diretorio ifNotNil: [p diretorio: diretorio].
	entrada ifNotNil: [p entrada: entrada].
	ambiente ifNotNil: [p ambiente: ambiente].
	^ImperiumResultado de: p executa comando: umComando tipo: self tipo! !

!ImperiumShell methodsFor: 'executar'!
preparar: umComando
	^self subclassResponsibility! !

!ImperiumShell methodsFor: 'executar'!
tipo
	^self subclassResponsibility! !

!ImperiumBash class methodsFor: 'localizar'!
caminho
	"bash.exe do Git for Windows sem depender do PATH: pastas padrão do Git primeiro, depois o que a ponte acha pelo git do PATH. O bash do WSL nunca entra."
	| candidatos |
	(Caminho notNil and: [Caminho asFileEntry exists]) ifTrue: [^Caminho].
	candidatos := OrderedCollection new.
	#('ProgramW6432' 'ProgramFiles' 'ProgramFiles(x86)' 'LOCALAPPDATA') do: [:v |
		(ImperiumWin32 variavel: v) ifNotNil: [:p |
			candidatos add: p , '\Git\bin\bash.exe'; add: p , '\Programs\Git\bin\bash.exe']].
	candidatos add: 'C:\Program Files\Git\bin\bash.exe'.
	Caminho := candidatos detect: [:c | c asFileEntry exists] ifNone: [ImperiumProcesso caminhoDoBash].
	(Caminho isNil or: [(Caminho includesSubstring: 'system32' caseSensitive: false)])
		ifTrue: [Caminho := nil. ImperiumErro signal: 'ImperiumBash: bash.exe do Git for Windows não encontrado'].
	^Caminho! !

!ImperiumBash class methodsFor: 'localizar'!
caminho: umCaminho
	"troca o bash.exe (nil volta a procurar)"
	Caminho := umCaminho! !

!ImperiumBash methodsFor: 'executar'!
preparar: umComando
	^(ImperiumProcesso programa: self class caminho argumentos: {'-c'. umComando}) rotulo: 'bash'; yourself! !

!ImperiumBash methodsFor: 'executar'!
tipo
	^'bash'! !

!ImperiumPowerShell methodsFor: 'executar'!
preparar: umComando
	"Windows PowerShell 5.1, sem perfil, comando por -EncodedCommand e saída em UTF-8 (ponte de processos)"
	^ImperiumProcesso preparaPowershell: umComando! !

!ImperiumPowerShell methodsFor: 'executar'!
tipo
	^'powershell'! !

!ImperiumArquivo class methodsFor: 'criacao'!
em: umCaminho
	^self new setCaminho: umCaminho asString entrada: nil! !

!ImperiumArquivo class methodsFor: 'criacao'!
entrada: umFileEntry
	^self new setCaminho: umFileEntry pathName entrada: umFileEntry! !

!ImperiumArquivo class methodsFor: 'limites'!
maximoDeLeitura
	"maior arquivo lido inteiro (64 MB); primeiras: e ultimas: leem só o pedaço"
	^67108864! !

!ImperiumArquivo methodsFor: 'initialization'!
setCaminho: umCaminho entrada: umFileEntry
	caminho := umCaminho. entradaGuardada := umFileEntry! !

!ImperiumArquivo methodsFor: 'acesso'!
caminho
	^caminho! !

!ImperiumArquivo methodsFor: 'acesso'!
entrada
	^entradaGuardada ifNil: [caminho asFileEntry]! !

!ImperiumArquivo methodsFor: 'acesso'!
atualiza
	entradaGuardada := nil! !

!ImperiumArquivo methodsFor: 'acesso'!
existe
	"true também para arquivo aberto com exclusividade por outro processo (o Windows o lista na pasta, mas não deixa abrir)"
	^[(caminho asFileEntry exists and: [caminho asDirectoryEntry exists not]) or: [self listadoNaPasta]] on: Error do: [:x | x return: false]! !

!ImperiumArquivo methodsFor: 'acesso'!
listadoNaPasta
	| e nome |
	e := caminho asFileEntry.
	nome := e name asLowercase.
	^[((self filhosDaPasta: e parent) detect: [:c | c isFileEntry and: [c name asLowercase = nome]] ifNone: [nil]) notNil]
		on: Error do: [:x | x return: false]! !

!ImperiumArquivo methodsFor: 'acesso'!
filhosDaPasta: umDirectoryEntry
	^[umDirectoryEntry children] on: Error do: [:x | x return: #()]! !

!ImperiumArquivo methodsFor: 'acesso'!
emUso
	"true se o arquivo aparece na pasta mas o Windows não entrega os atributos: aberto com exclusividade por outro processo (ou sem permissão)"
	^([caminho asFileEntry exists] on: Error do: [:x | x return: false]) not and: [self listadoNaPasta]! !

!ImperiumArquivo methodsFor: 'private'!
falhaEmUso: acao
	^ImperiumErro signal: 'ImperiumArquivo: em uso por outro processo (ou sem permissão), não consegui ' , acao , ': ' , caminho! !

!ImperiumArquivo methodsFor: 'private'!
acessando: acao com: umBloco
	"Roda o bloco; erro de arquivo do Cuis (FileWriteError, FileDoesNotExistException...) vira ImperiumErro de uma linha."
	^umBloco on: Error do: [:e |
		(e isKindOf: ImperiumErro)
			ifTrue: [e pass]
			ifFalse: [
				self emUso ifTrue: [self falhaEmUso: acao].
				ImperiumErro signal: 'ImperiumArquivo: não consegui ' , acao , ' (' , (ImperiumTexto corta: e description em: 120) , '): ' , caminho]]! !

!ImperiumArquivo methodsFor: 'private'!
ehUtf16
	"true se o arquivo começa pelo BOM do UTF-16 (FF FE ou FE FF)"
	| ini |
	ini := self acessando: 'ler' com: [caminho asFileEntry readStreamDo: [:s | s binary. (s next: 2) asByteArray]].
	^ini size = 2 and: [((ini at: 1) = 16rFF and: [(ini at: 2) = 16rFE]) or: [(ini at: 1) = 16rFE and: [(ini at: 2) = 16rFF]]]! !

!ImperiumArquivo methodsFor: 'acesso'!
nome
	^self entrada name! !

!ImperiumArquivo methodsFor: 'acesso'!
extensao
	| n i |
	n := self nome.
	i := n lastIndexOf: $..
	i = 0 ifTrue: [^''].
	^(n copyFrom: i + 1 to: n size) asLowercase! !

!ImperiumArquivo methodsFor: 'acesso'!
tamanho
	"bytes"
	^self entrada fileSize! !

!ImperiumArquivo methodsFor: 'acesso'!
data
	"Data e hora da última alteração (DateAndTime, hora local), com a resolução do NTFS (100 ns) pelo GetFileAttributesExW.
	 O Cuis sozinho (FileEntry modificationTime) só dá segundos inteiros; ele fica de reserva se a chamada falhar."
	^self dataPrecisa ifNil: [self entrada modificationTime]! !

!ImperiumArquivo methodsFor: 'acesso'!
dataPrecisa
	"nil se o Windows não der os atributos"
	| info ft |
	info := [ImperiumWin32Arquivo atributosDe: caminho] on: Error do: [:e | e return: nil].
	info isNil ifTrue: [^nil].
	ft := ((info uint32At: 25) bitShift: 32) + (info uint32At: 21).
	ft = 0 ifTrue: [^nil].
	^(DateAndTime unixEpoch + (Duration nanoSeconds: (ft - 116444736000000000) * 100)) utcOffset: DateAndTime localOffset! !

!ImperiumArquivo methodsFor: 'acesso'!
pasta
	^ImperiumPasta em: self entrada parent pathName! !

!ImperiumArquivo methodsFor: 'leitura'!
confereLeitura
	| t |
	self existe ifFalse: [ImperiumErro signal: 'ImperiumArquivo: não existe: ' , caminho].
	self emUso ifTrue: [self falhaEmUso: 'ler'].
	t := self acessando: 'ler' com: [self tamanho].
	t > self class maximoDeLeitura ifTrue: [
		ImperiumErro signal: 'ImperiumArquivo: ' , (ImperiumTexto tamanhoLegivel: t) , ' passa do limite de leitura inteira; use primeiras: ou ultimas:']! !

!ImperiumArquivo methodsFor: 'leitura'!
bytes
	"os bytes crus do arquivo"
	self confereLeitura.
	^self acessando: 'ler' com: [caminho asFileEntry binaryContents asByteArray]! !

!ImperiumArquivo methodsFor: 'leitura'!
bytesUtf8
	"os bytes do arquivo em UTF-8, sem BOM (UTF-16 com BOM é convertido)"
	^ImperiumTexto paraUtf8: self bytes! !

!ImperiumArquivo methodsFor: 'leitura'!
texto
	"o arquivo inteiro como texto (UTF-8 ou UTF-16 com BOM, sem o BOM; se não for UTF-8, Latin-1)"
	^ImperiumTexto deBytes: self bytesUtf8! !

!ImperiumArquivo methodsFor: 'leitura'!
linhas
	^ImperiumTexto linhasDeBytes: self bytesUtf8! !

!ImperiumArquivo methodsFor: 'leitura'!
contaLinhas
	^ImperiumTexto contaLinhas: self bytesUtf8! !

!ImperiumArquivo methodsFor: 'leitura'!
linhasDe: inicio ate: fim
	"as linhas de inicio a fim (contadas a partir de 1), num texto"
	| ls a b |
	ls := self linhas.
	a := inicio max: 1.
	b := fim min: ls size.
	a > b ifTrue: [^String new].
	^ImperiumTexto junta: (ls copyFrom: a to: b)! !

!ImperiumArquivo methodsFor: 'leitura'!
primeiras: n
	"as n primeiras linhas; lê só o começo do arquivo"
	| lidos ls |
	self existe ifFalse: [ImperiumErro signal: 'ImperiumArquivo: não existe: ' , caminho].
	self emUso ifTrue: [self falhaEmUso: 'ler'].
	self ehUtf16 ifTrue: [ls := self linhas. ^ImperiumTexto junta: (ls copyFrom: 1 to: (n min: ls size))].
	lidos := self acessando: 'ler' com: [caminho asFileEntry readStreamDo: [:s | | ws bloco quebras |
		s binary.
		ws := WriteStream on: (ByteArray new: 65536).
		quebras := 0.
		[quebras < n and: [s atEnd not]] whileTrue: [
			bloco := (s next: 65536) asByteArray.
			ws nextPutAll: bloco.
			quebras := quebras + (bloco occurrencesOf: 10)].
		ws contents]].
	ls := ImperiumTexto linhasDeBytes: (ImperiumTexto semBOM: lidos).
	^ImperiumTexto junta: (ls copyFrom: 1 to: (n min: ls size))! !

!ImperiumArquivo methodsFor: 'leitura'!
bytesDoFim: k
	| tam |
	tam := self tamanho.
	^self acessando: 'ler' com: [caminho asFileEntry readStreamDo: [:s |
		s binary.
		s position: tam - k.
		(s next: k) asByteArray]]! !

!ImperiumArquivo methodsFor: 'leitura'!
ultimas: n
	"as n últimas linhas; lê só o fim do arquivo (aumenta o pedaço até ter as n linhas)"
	| tam k lidos ls inteiro |
	self existe ifFalse: [ImperiumErro signal: 'ImperiumArquivo: não existe: ' , caminho].
	self emUso ifTrue: [self falhaEmUso: 'ler'].
	self ehUtf16 ifTrue: [ls := self linhas. ^ImperiumTexto junta: (ls copyFrom: (ls size - n + 1 max: 1) to: ls size)].
	tam := self tamanho.
	k := 65536.
	[inteiro := k >= tam.
	 lidos := self bytesDoFim: (k min: tam).
	 inteiro or: [(lidos occurrencesOf: 10) > n]] whileFalse: [k := k * 4].
	inteiro
		ifTrue: [ls := ImperiumTexto linhasDeBytes: (ImperiumTexto semBOM: lidos)]
		ifFalse: [ls := ImperiumTexto linhasDeBytes: lidos. ls := ls copyFrom: 2 to: ls size].
	^ImperiumTexto junta: (ls copyFrom: (ls size - n + 1 max: 1) to: ls size)! !

!ImperiumArquivo methodsFor: 'leitura'!
procurar: umTexto
	"linhas que contêm o texto (com diferença de caixa), como 'n: linha'; até 200"
	^self procurar: umTexto caixa: true maximo: 200! !

!ImperiumArquivo methodsFor: 'leitura'!
procurar: umTexto caixa: sensivel
	^self procurar: umTexto caixa: sensivel maximo: 200! !

!ImperiumArquivo methodsFor: 'leitura'!
procurar: umTexto caixa: sensivel maximo: m
	"Busca por byte (primitiva) nos bytes UTF-8; o número da linha sai da contagem das quebras. Sem caixa vale para letras ASCII."
	| b corpo padrao achados pos numero ini contado q fim |
	b := self bytesUtf8.
	corpo := b asString.
	padrao := (ImperiumTexto bytesDe: umTexto) asString.
	achados := ImperiumLista new.
	padrao isEmpty ifTrue: [^achados].
	numero := 1. ini := 1. contado := 0. pos := 1.
	[achados size < m and: [pos <= corpo size and: [(pos := corpo findString: padrao startingAt: pos caseSensitive: sensivel) > 0]]] whileTrue: [
		[contado + 1 <= b size and: [(q := ByteArray indexOfByte: 10 inBytes: b startingAt: contado + 1) > 0 and: [q < pos]]]
			whileTrue: [numero := numero + 1. ini := q + 1. contado := q].
		contado := contado max: pos - 1.
		fim := ByteArray indexOfByte: 10 inBytes: b startingAt: pos.
		fim = 0 ifTrue: [fim := b size + 1].
		q := fim - 1.
		(q >= ini and: [(b at: q) = 13]) ifTrue: [q := q - 1].
		achados add: numero printString , ': ' , (ImperiumTexto corta: (ImperiumTexto deBytes: (b copyFrom: ini to: q)) em: 200).
		numero := numero + 1. ini := fim + 1. contado := fim. pos := fim + 1].
	^achados! !

!ImperiumArquivo methodsFor: 'leitura'!
ocorrencias: umTexto
	"quantas vezes o texto aparece (com diferença de caixa)"
	| corpo padrao pos n |
	corpo := self bytesUtf8 asString.
	padrao := (ImperiumTexto bytesDe: umTexto) asString.
	padrao isEmpty ifTrue: [^0].
	n := 0. pos := 1.
	[pos <= corpo size and: [(pos := corpo findString: padrao startingAt: pos) > 0]] whileTrue: [n := n + 1. pos := pos + padrao size].
	^n! !

!ImperiumArquivo methodsFor: 'leitura'!
json
	^ImperiumJson ler: self texto! !

!ImperiumArquivo methodsFor: 'gravacao'!
gravar: umTexto
	"cria o arquivo (UTF-8 sem BOM); se já existir, não grava e dá ImperiumErro"
	^self gravar: umTexto substituindo: false! !

!ImperiumArquivo methodsFor: 'gravacao'!
gravar: umTexto substituindo: substituir
	| e bytes |
	(substituir ~~ true and: [self existe]) ifTrue: [
		ImperiumErro signal: 'ImperiumArquivo: já existe, nada gravado: ' , caminho , ' (para trocar o conteúdo: gravar: texto substituindo: true)'].
	self emUso ifTrue: [self falhaEmUso: 'gravar'].
	"Por cima, regrava no próprio arquivo (zera e escreve), sem apagar e criar de novo: no Google Drive em streaming,
	 apagar e recriar com o mesmo nome pode deixar o arquivo com 0 byte. No fim, confere o tamanho gravado."
	bytes := ImperiumTexto bytesDe: umTexto.
	e := caminho asFileEntry.
	self acessando: 'gravar' com: [
		self existe
			ifTrue: [ | s |
				s := e fileAccessor privateWriteableFile: e.
				[s binary. s truncate: 0. s nextPutAll: bytes] ensure: [s close]]
			ifFalse: [
				e parent assureExistence.
				e binaryContents: bytes]].
	entradaGuardada := nil.
	caminho asFileEntry fileSize = bytes size ifFalse: [
		ImperiumErro signal: 'ImperiumArquivo: gravei ' , bytes size printString , ' bytes mas o arquivo ficou com ' , caminho asFileEntry fileSize printString , ': ' , caminho]! !

!ImperiumArquivo methodsFor: 'gravacao'!
acrescentar: umTexto
	"acrescenta ao fim (cria se não existir)"
	| e |
	self emUso ifTrue: [self falhaEmUso: 'acrescentar'].
	e := caminho asFileEntry.
	self acessando: 'acrescentar' com: [
		e parent assureExistence.
		e appendStreamDo: [:s | s binary. s nextPutAll: (ImperiumTexto bytesDe: umTexto)]].
	entradaGuardada := nil! !

!ImperiumArquivo methodsFor: 'gravacao'!
acrescentarLinha: umTexto
	^self acrescentar: umTexto asString , (String with: Character lf)! !

!ImperiumArquivo methodsFor: 'printing'!
printOn: aStream
	| e |
	aStream nextPutAll: 'ImperiumArquivo '.
	e := self entrada.
	aStream nextPutAll: e name.
	([e exists] on: Error do: [:x | x return: false])
		ifFalse: [aStream nextPutAll: ' (não existe)']
		ifTrue: [aStream nextPutAll: ' ('; nextPutAll: (ImperiumTexto tamanhoLegivel: e fileSize); nextPutAll: ', '; nextPutAll: (ImperiumTexto data: self data); nextPut: $)]! !

!ImperiumArquivo methodsFor: 'json'!
comoJson
	| d |
	d := OrderedDictionary new.
	d at: 'caminho' put: caminho.
	self existe ifTrue: [d at: 'tamanho' put: self tamanho; at: 'data' put: self data printString].
	^d! !

!ImperiumWin32Arquivo class methodsFor: 'kernel32'!
atributos: caminhoUtf16 nivel: n info: umBuffer
	<apicall: int32 'GetFileAttributesExW' (byte* int32 byte*) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumWin32Arquivo class methodsFor: 'kernel32'!
atributosDe: umCaminho
	"WIN32_FILE_ATTRIBUTE_DATA (36 bytes: atributos, criação, acesso, escrita, tamanho alto e baixo) ou nil. Não abre o arquivo: vale também para arquivo travado."
	| info |
	info := ByteArray new: 36.
	(self atributos: (ImperiumWin32 utf16De: umCaminho) nivel: 0 info: info) = 0 ifTrue: [^nil].
	^info! !

!ImperiumPasta class methodsFor: 'criacao'!
em: umCaminho
	^self new setCaminho: umCaminho asString! !

!ImperiumPasta class methodsFor: 'atalhos'!
arquivos: padrao em: umaListaDePastas
	"arquivos que casam com o padrão, em todas as subpastas de cada pasta da lista"
	| lista vistos |
	lista := ImperiumLista new.
	vistos := Set new.
	umaListaDePastas do: [:p |
		((p isString ifTrue: [self em: p] ifFalse: [p]) todosOsArquivos: padrao) do: [:a |
			(vistos includes: a caminho asLowercase) ifFalse: [vistos add: a caminho asLowercase. lista add: a]]].
	^lista! !

!ImperiumPasta methodsFor: 'initialization'!
setCaminho: umCaminho
	caminho := umCaminho! !

!ImperiumPasta methodsFor: 'acesso'!
caminho
	^caminho! !

!ImperiumPasta methodsFor: 'acesso'!
entrada
	^caminho asDirectoryEntry! !

!ImperiumPasta methodsFor: 'acesso'!
existe
	^[self entrada exists] on: Error do: [:x | x return: false]! !

!ImperiumPasta methodsFor: 'acesso'!
nome
	^self entrada name! !

!ImperiumPasta methodsFor: 'acesso'!
pai
	^ImperiumPasta em: self entrada parent pathName! !

!ImperiumPasta methodsFor: 'acesso'!
arquivo: umNome
	^ImperiumArquivo em: (self entrada // umNome) pathName! !

!ImperiumPasta methodsFor: 'acesso'!
pasta: umNome
	^ImperiumPasta em: (self entrada / umNome) pathName! !

!ImperiumPasta methodsFor: 'private'!
padroes: padrao
	^((padrao ifNil: ['*']) findTokens: ';') collect: [:p | p withBlanksTrimmed]! !

!ImperiumPasta methodsFor: 'private'!
nome: umNome casa: padroes
	^(padroes detect: [:p | p match: umNome] ifNone: [nil]) notNil! !

!ImperiumPasta methodsFor: 'private'!
filhosDe: umDirectoryEntry
	^[umDirectoryEntry children] on: Error do: [:x | x return: #()]! !

!ImperiumPasta methodsFor: 'listar'!
arquivos
	^self arquivos: '*'! !

!ImperiumPasta methodsFor: 'listar'!
arquivos: padrao
	"arquivos diretos que casam com o padrão ('*.st' ou '*.st;*.md'; sem diferença de caixa), por nome"
	| ps lista |
	ps := self padroes: padrao.
	lista := ImperiumLista new.
	(self filhosDe: self entrada) do: [:c |
		(c isFileEntry and: [self nome: c name casa: ps]) ifTrue: [lista add: (ImperiumArquivo entrada: c)]].
	^lista ordenadosPor: #nome! !

!ImperiumPasta methodsFor: 'listar'!
pastas
	^self pastas: '*'! !

!ImperiumPasta methodsFor: 'listar'!
pastas: padrao
	| ps lista |
	ps := self padroes: padrao.
	lista := ImperiumLista new.
	(self filhosDe: self entrada) do: [:c |
		(c isDirectoryEntry and: [self nome: c name casa: ps]) ifTrue: [lista add: (ImperiumPasta em: c pathName)]].
	^lista ordenadosPor: #nome! !

!ImperiumPasta methodsFor: 'listar'!
todosOsArquivos
	^self todosOsArquivos: '*'! !

!ImperiumPasta methodsFor: 'listar'!
todosOsArquivos: padrao
	"arquivos desta pasta e de todas as subpastas que casam com o padrão (até 200.000)"
	| lista |
	lista := ImperiumLista new.
	self percorre: self entrada em: lista padroes: (self padroes: padrao).
	^lista! !

!ImperiumPasta methodsFor: 'private'!
percorre: umDir em: lista padroes: ps
	(self filhosDe: umDir) do: [:c |
		lista size >= 200000 ifTrue: [^self].
		c isDirectoryEntry
			ifTrue: [self percorre: c em: lista padroes: ps]
			ifFalse: [(self nome: c name casa: ps) ifTrue: [lista add: (ImperiumArquivo entrada: c)]]]! !

!ImperiumPasta methodsFor: 'contar'!
contar
	"arquivos e pastas diretos, e o tamanho dos arquivos diretos"
	| fs nd bytes |
	fs := 0. nd := 0. bytes := 0.
	(self filhosDe: self entrada) do: [:c |
		c isDirectoryEntry
			ifTrue: [nd := nd + 1]
			ifFalse: [fs := fs + 1. bytes := bytes + c fileSize]].
	^(ImperiumTexto conta: fs de: 'arquivo') , ', ' , (ImperiumTexto conta: nd de: 'pasta') , ', ' , (ImperiumTexto tamanhoLegivel: bytes)! !

!ImperiumPasta methodsFor: 'contar'!
contar: padrao
	"quantos arquivos, em todas as subpastas, casam com o padrão"
	^(self todosOsArquivos: padrao) size! !

!ImperiumPasta methodsFor: 'contar'!
resumoArvore
	"Totais da árvore inteira, as extensões e as subpastas que mais pesam e o arquivo mais recente, em poucas linhas."
	| totais exts subs ws maisRecente topo |
	totais := Array new: 3 withAll: 0.	"arquivos pastas bytes"
	exts := Dictionary new.
	subs := Dictionary new.
	maisRecente := nil.
	(self filhosDe: self entrada) do: [:c | | acc |
		c isDirectoryEntry
			ifTrue: [
				acc := Array new: 2 withAll: 0.
				subs at: c name put: acc.
				totais at: 2 put: (totais at: 2) + 1.
				self acumula: c totais: totais exts: exts sub: acc recente: [:f | (maisRecente isNil or: [f modificationTime > maisRecente modificationTime]) ifTrue: [maisRecente := f]]]
			ifFalse: [
				self conta: c totais: totais exts: exts sub: nil.
				(maisRecente isNil or: [c modificationTime > maisRecente modificationTime]) ifTrue: [maisRecente := c]]].
	ws := WriteStream on: String new.
	ws nextPutAll: self nome; nextPutAll: ': '; nextPutAll: (ImperiumTexto conta: (totais at: 1) de: 'arquivo'); nextPutAll: ' em ';
		nextPutAll: (ImperiumTexto conta: (totais at: 2) de: 'pasta'); nextPutAll: ', '; nextPutAll: (ImperiumTexto tamanhoLegivel: (totais at: 3)).
	topo := (exts associations asArray sort: [:a :b | (a value at: 2) >= (b value at: 2)]).
	topo isEmpty ifFalse: [
		ws nextPut: Character lf; nextPutAll: 'extensões: '.
		(topo copyFrom: 1 to: (topo size min: 5)) do: [:a | ws nextPutAll: a key; space; nextPutAll: (ImperiumTexto milhar: (a value at: 1)); nextPutAll: ' ('; nextPutAll: (ImperiumTexto tamanhoLegivel: (a value at: 2)); nextPut: $)] separatedBy: [ws nextPutAll: ' | '].
		topo size > 5 ifTrue: [ws nextPutAll: ' | +'; print: topo size - 5; nextPutAll: ' tipos']].
	topo := (subs associations asArray sort: [:a :b | (a value at: 2) >= (b value at: 2)]).
	topo isEmpty ifFalse: [
		ws nextPut: Character lf; nextPutAll: 'subpastas: '.
		(topo copyFrom: 1 to: (topo size min: 5)) do: [:a | ws nextPutAll: a key; space; nextPutAll: (ImperiumTexto milhar: (a value at: 1)); nextPutAll: ' arq. ('; nextPutAll: (ImperiumTexto tamanhoLegivel: (a value at: 2)); nextPut: $)] separatedBy: [ws nextPutAll: ' | '].
		topo size > 5 ifTrue: [ws nextPutAll: ' | +'; print: topo size - 5; nextPutAll: ' pastas']].
	maisRecente ifNotNil: [
		ws nextPut: Character lf; nextPutAll: 'mais recente: '; nextPutAll: (self relativo: maisRecente pathName); nextPutAll: ' ('; nextPutAll: (ImperiumTexto data: maisRecente modificationTime); nextPut: $)].
	^ImperiumTexto corta: ws contents em: 900! !

!ImperiumPasta methodsFor: 'private'!
acumula: umDir totais: totais exts: exts sub: acc recente: blocoRecente
	(self filhosDe: umDir) do: [:c |
		c isDirectoryEntry
			ifTrue: [totais at: 2 put: (totais at: 2) + 1. self acumula: c totais: totais exts: exts sub: acc recente: blocoRecente]
			ifFalse: [self conta: c totais: totais exts: exts sub: acc. blocoRecente value: c]]! !

!ImperiumPasta methodsFor: 'private'!
conta: umFileEntry totais: totais exts: exts sub: acc
	| t i n ext par |
	t := umFileEntry fileSize.
	totais at: 1 put: (totais at: 1) + 1.
	totais at: 3 put: (totais at: 3) + t.
	acc ifNotNil: [acc at: 1 put: (acc at: 1) + 1. acc at: 2 put: (acc at: 2) + t].
	n := umFileEntry name.
	i := n lastIndexOf: $..
	ext := i = 0 ifTrue: ['(sem)'] ifFalse: [(n copyFrom: i to: n size) asLowercase].
	par := exts at: ext ifAbsentPut: [Array new: 2 withAll: 0].
	par at: 1 put: (par at: 1) + 1.
	par at: 2 put: (par at: 2) + t! !

!ImperiumPasta methodsFor: 'private'!
relativo: umCaminho
	| c |
	c := umCaminho asString.
	(c size > caminho size and: [(c copyFrom: 1 to: caminho size) asLowercase = caminho asLowercase])
		ifTrue: [^c copyFrom: caminho size + 2 to: c size].
	^c! !

!ImperiumPasta methodsFor: 'procurar'!
procurar: umTexto em: padrao
	"linhas que contêm o texto nos arquivos (todas as subpastas) que casam com o padrão, como 'caminho relativo:n: linha'; até 200; pula arquivo acima de 8 MB"
	| achados |
	achados := ImperiumLista new.
	(self todosOsArquivos: padrao) do: [:a |
		(achados size < 200 and: [a tamanho <= 8388608]) ifTrue: [
			([a procurar: umTexto caixa: true maximo: 200 - achados size] on: Error do: [:x | x return: #()])
				do: [:l | achados add: (self relativo: a caminho) , ':' , l]]].
	^achados! !

!ImperiumPasta methodsFor: 'procurar'!
procurar: umTexto
	^self procurar: umTexto em: '*'! !

!ImperiumPasta methodsFor: 'printing'!
printOn: aStream
	| fs ds |
	aStream nextPutAll: 'ImperiumPasta '; nextPutAll: caminho.
	self existe ifFalse: [aStream nextPutAll: ' (não existe)'. ^self].
	fs := 0. ds := 0.
	(self filhosDe: self entrada) do: [:c | c isDirectoryEntry ifTrue: [ds := ds + 1] ifFalse: [fs := fs + 1]].
	aStream nextPutAll: ' ('; nextPutAll: (ImperiumTexto conta: fs de: 'arquivo'); nextPutAll: ', '; nextPutAll: (ImperiumTexto conta: ds de: 'pasta'); nextPut: $)! !

!ImperiumPasta methodsFor: 'json'!
comoJson
	^OrderedDictionary new at: 'pasta' put: caminho; yourself! !

!ImperiumHttp class methodsFor: 'criacao'!
new
	^super new iniciaPadroes! !

!ImperiumHttp class methodsFor: 'atalhos'!
get: umaUrl
	^self new get: umaUrl! !

!ImperiumHttp class methodsFor: 'atalhos'!
post: umaUrl texto: umTexto
	^self new post: umaUrl texto: umTexto! !

!ImperiumHttp class methodsFor: 'atalhos'!
post: umaUrl json: umObjeto
	^self new post: umaUrl json: umObjeto! !

!ImperiumHttp methodsFor: 'initialization'!
iniciaPadroes
	limite := 20.
	maximo := 8388608.
	cabecalhos := OrderedDictionary new! !

!ImperiumHttp methodsFor: 'opcoes'!
limite: segundos
	"limite total da requisição (padrão 20 s)"
	limite := segundos! !

!ImperiumHttp methodsFor: 'opcoes'!
maximoDeBytes: n
	"quanto do corpo guardar (padrão 8 MB)"
	maximo := n! !

!ImperiumHttp methodsFor: 'opcoes'!
cabecalho: umNome valor: umValor
	cabecalhos at: umNome put: umValor! !

!ImperiumHttp methodsFor: 'requisicoes'!
get: umaUrl
	^self requisita: 'GET' url: umaUrl corpo: nil tipo: nil! !

!ImperiumHttp methodsFor: 'requisicoes'!
post: umaUrl texto: umTexto
	^self requisita: 'POST' url: umaUrl corpo: umTexto tipo: 'text/plain; charset=utf-8'! !

!ImperiumHttp methodsFor: 'requisicoes'!
post: umaUrl json: umObjeto
	^self requisita: 'POST' url: umaUrl
		corpo: (umObjeto isString ifTrue: [umObjeto] ifFalse: [ImperiumJson escrever: umObjeto])
		tipo: 'application/json; charset=utf-8'! !

!ImperiumHttp methodsFor: 'requisicoes'!
post: umaUrl corpo: umTexto tipo: umTipo
	^self requisita: 'POST' url: umaUrl corpo: umTexto tipo: umTipo! !

!ImperiumHttp methodsFor: 'private'!
preparaPedido: req
	req headerAt: 'Accept-Encoding' put: 'identity'.
	cabecalhos keysAndValuesDo: [:k :v | req headerAt: k put: v]! !

!ImperiumHttp methodsFor: 'private'!
bytesDoConteudo: conteudo
	conteudo isNil ifTrue: [^ByteArray new].
	(conteudo isKindOf: ByteArray) ifTrue: [^conteudo].
	(conteudo isKindOf: String) ifTrue: [^conteudo asByteArray].
	^conteudo asString asUtf8Bytes! !

!ImperiumHttp methodsFor: 'private'!
requisita: metodo url: umaUrl corpo: corpo tipo: tipo
	"A requisição roda num processo à parte; quem chama espera no semáforo até o limite. Estourou: o processo é encerrado e a conexão fechada."
	| cliente resp conteudo falha sem t0 proc expirou cab dados b |
	(Smalltalk includesKey: #WebClient) ifFalse: [ImperiumErro signal: 'ImperiumHttp: carregue o pacote WebClient (Feature require: ''WebClient'')'].
	dados := corpo ifNotNil: [(ImperiumTexto bytesDe: corpo) asString].
	sem := Semaphore new.
	t0 := Time millisecondClockValue.
	cliente := (Smalltalk at: #WebClient) new.
	cliente timeout: limite.
	proc := [
		[resp := metodo = 'GET'
				ifTrue: [cliente httpGet: umaUrl do: [:req | self preparaPedido: req]]
				ifFalse: [cliente httpPost: umaUrl content: dados type: tipo do: [:req | self preparaPedido: req]].
		 conteudo := resp content]
			on: Error do: [:e | falha := e description. e return: nil].
		sem signal] newProcess.
	proc resume.
	expirou := sem waitTimeoutMSecs: limite * 1000.
	expirou ifTrue: [proc terminate].
	[cliente close] on: Error do: [:e | e return: nil].
	cab := OrderedDictionary new.
	resp ifNotNil: [[resp headersDo: [:k :v | cab at: k asLowercase put: v]] on: Error do: [:e | e return: nil]].
	b := self bytesDoConteudo: conteudo.
	^ImperiumResposta new
		setMetodo: metodo url: umaUrl codigo: (resp ifNotNil: [resp code])
		cabecalhos: cab
		bytes: (b size > maximo ifTrue: [b copyFrom: 1 to: maximo] ifFalse: [b])
		truncada: b size > maximo
		duracaoMs: Time millisecondClockValue - t0
		erro: (expirou ifTrue: [nil] ifFalse: [falha])
		tempoEsgotado: expirou
		limite: limite! !

!ImperiumResposta methodsFor: 'initialization'!
setMetodo: m url: u codigo: c cabecalhos: h bytes: b truncada: t duracaoMs: d erro: e tempoEsgotado: te limite: l
	metodo := m. url := u. codigo := c. cabecalhos := h. bytes := b. truncada := t.
	duracaoMs := d. erro := e. tempoEsgotado := te. limite := l! !

!ImperiumResposta methodsFor: 'acesso'!
codigo
	^codigo! !

!ImperiumResposta methodsFor: 'acesso'!
cabecalhos
	"OrderedDictionary com os nomes em minúsculas"
	^cabecalhos! !

!ImperiumResposta methodsFor: 'acesso'!
cabecalho: umNome
	^cabecalhos at: umNome asLowercase ifAbsent: [nil]! !

!ImperiumResposta methodsFor: 'acesso'!
bytes
	^bytes! !

!ImperiumResposta methodsFor: 'acesso'!
tamanho
	^bytes size! !

!ImperiumResposta methodsFor: 'acesso'!
duracaoMs
	^duracaoMs! !

!ImperiumResposta methodsFor: 'acesso'!
erro
	"nil, ou o motivo da falha (conexão recusada, nome não resolvido...)"
	^erro! !

!ImperiumResposta methodsFor: 'acesso'!
tempoEsgotado
	^tempoEsgotado! !

!ImperiumResposta methodsFor: 'acesso'!
truncada
	^truncada! !

!ImperiumResposta methodsFor: 'acesso'!
url
	^url! !

!ImperiumResposta methodsFor: 'acesso'!
ok
	^erro isNil and: [tempoEsgotado not and: [codigo notNil and: [codigo between: 200 and: 299]]]! !

!ImperiumResposta methodsFor: 'texto'!
texto
	^textoGuardado ifNil: [textoGuardado := ImperiumTexto deBytes: bytes]! !

!ImperiumResposta methodsFor: 'texto'!
json
	^ImperiumJson ler: self texto! !

!ImperiumResposta methodsFor: 'texto'!
linhas
	^ImperiumTexto linhasDeBytes: bytes! !

!ImperiumResposta methodsFor: 'texto'!
primeiras: n
	| ls |
	ls := self linhas.
	^ImperiumTexto junta: (ls copyFrom: 1 to: (n min: ls size))! !

!ImperiumResposta methodsFor: 'texto'!
contendo: umTexto
	"linhas do corpo que contêm o texto (sem diferença de caixa), como 'n: linha'"
	| ls achados |
	ls := self linhas.
	achados := ImperiumLista new.
	1 to: ls size do: [:i |
		((ls at: i) includesSubstring: umTexto asString caseSensitive: false)
			ifTrue: [achados add: i printString , ': ' , (ImperiumTexto corta: (ls at: i) withBlanksTrimmed em: 200)]].
	^achados! !

!ImperiumResposta methodsFor: 'texto'!
resumo
	| ws ls |
	ws := WriteStream on: String new.
	ws print: self.
	ls := self linhas.
	ws nextPut: Character lf; nextPutAll: (ImperiumTexto conta: ls size de: 'linha').
	(ls copyFrom: 1 to: (ls size min: 5)) do: [:l | ws nextPut: Character lf; nextPutAll: (ImperiumTexto corta: l em: 160)].
	ls size > 5 ifTrue: [ws nextPut: Character lf; nextPutAll: '...'].
	^ImperiumTexto corta: ws contents em: 800! !

!ImperiumResposta methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'ImperiumResposta '; nextPutAll: metodo; space.
	tempoEsgotado ifTrue: [aStream nextPutAll: 'TEMPO ESGOTADO ('; print: limite; nextPutAll: ' s) '; nextPutAll: (ImperiumTexto corta: url em: 80). ^self].
	erro ifNotNil: [aStream nextPutAll: 'FALHOU: '; nextPutAll: (ImperiumTexto corta: erro em: 120); nextPutAll: ' ('; nextPutAll: (ImperiumTexto corta: url em: 80); nextPut: $). ^self].
	aStream print: codigo; nextPutAll: ' em '; nextPutAll: (ImperiumTexto duracao: duracaoMs); nextPutAll: ', '; nextPutAll: (ImperiumTexto milhar: bytes size); nextPutAll: ' bytes'.
	truncada ifTrue: [aStream nextPutAll: ' (truncada)'].
	(self cabecalho: 'content-type') ifNotNil: [:t | aStream nextPutAll: ', '; nextPutAll: (ImperiumTexto corta: t em: 40)]! !

!ImperiumResposta methodsFor: 'json'!
comoJson
	^OrderedDictionary new
		at: 'url' put: url; at: 'codigo' put: codigo; at: 'ok' put: self ok;
		at: 'bytes' put: bytes size; at: 'tipo' put: (self cabecalho: 'content-type'); yourself! !

!ImperiumLeitorJson class methodsFor: 'ler'!
ler: umTexto
	^self new ler: umTexto! !

!ImperiumLeitorJson class methodsFor: 'ler'!
maximoDeNiveis
	^1000! !

!ImperiumLeitorJson class methodsFor: 'ler'!
especiais
	"bytes que interrompem um texto entre aspas: controles (0 a 31), aspas e barra invertida"
	Especiais ifNil: [
		Especiais := ByteArray new: 256.
		1 to: 32 do: [:k | Especiais at: k put: 1].
		Especiais at: 35 put: 1; at: 93 put: 1].
	^Especiais! !

!ImperiumLeitorJson methodsFor: 'ler'!
ler: umTexto
	| v |
	bytes := ImperiumTexto paraUtf8: (ImperiumTexto bytesDe: umTexto).
	tam := bytes size.
	pos := 1.
	nivel := 0.
	self pulaBrancos.
	pos > tam ifTrue: [self falha: 'texto vazio'].
	v := self valor.
	self pulaBrancos.
	pos <= tam ifTrue: [self falha: 'texto sobrando depois do valor'].
	^v! !

!ImperiumLeitorJson methodsFor: 'private'!
falha: motivo
	| trecho ini |
	ini := pos min: tam.
	trecho := tam = 0
		ifTrue: ['']
		ifFalse: [(bytes copyFrom: (ini - 12 max: 1) to: (ini + 12 min: tam)) collect: [:b | b < 32 ifTrue: [32] ifFalse: [b]]].
	ImperiumErro signal: 'ImperiumJson: o texto não é JSON válido: ' , motivo , ' (posição ' , pos printString ,
		(trecho isEmpty ifTrue: [')'] ifFalse: [', perto de "' , (ImperiumTexto deBytes: trecho asByteArray) , '")'])! !

!ImperiumLeitorJson methodsFor: 'private'!
olha
	^pos <= tam ifTrue: [bytes at: pos] ifFalse: [nil]! !

!ImperiumLeitorJson methodsFor: 'private'!
digito: b
	^b notNil and: [b between: 48 and: 57]! !

!ImperiumLeitorJson methodsFor: 'private'!
pulaBrancos
	| b |
	[pos <= tam and: [(b := bytes at: pos) = 32 or: [b = 10 or: [b = 13 or: [b = 9]]]]] whileTrue: [pos := pos + 1]! !

!ImperiumLeitorJson methodsFor: 'private'!
entra
	nivel := nivel + 1.
	nivel > self class maximoDeNiveis ifTrue: [self falha: 'aninhamento acima de ' , (ImperiumTexto milhar: self class maximoDeNiveis) , ' níveis']! !

!ImperiumLeitorJson methodsFor: 'private'!
valor
	| b |
	b := self olha.
	b isNil ifTrue: [self falha: 'fim do texto onde se esperava um valor'].
	b = 123 ifTrue: [^self objeto].
	b = 91 ifTrue: [^self lista].
	b = 34 ifTrue: [^self cadeia].
	(b = 45 or: [self digito: b]) ifTrue: [^self numero].
	b = 116 ifTrue: [^self palavra: 'true' valor: true].
	b = 102 ifTrue: [^self palavra: 'false' valor: false].
	b = 110 ifTrue: [^self palavra: 'null' valor: nil].
	self falha: 'caractere inesperado'! !

!ImperiumLeitorJson methodsFor: 'private'!
palavra: umaPalavra valor: umValor
	| p |
	p := umaPalavra asByteArray.
	(pos + p size - 1 <= tam and: [(bytes copyFrom: pos to: pos + p size - 1) = p]) ifFalse: [self falha: 'esperava ' , umaPalavra].
	pos := pos + p size.
	^umValor! !

!ImperiumLeitorJson methodsFor: 'private'!
objeto
	| d k |
	self entra.
	pos := pos + 1.
	d := OrderedDictionary new.
	self pulaBrancos.
	self olha = 125 ifTrue: [pos := pos + 1. nivel := nivel - 1. ^d].
	[self pulaBrancos.
	 self olha = 34 ifFalse: [self falha: 'esperava o nome da chave entre aspas'].
	 k := self cadeia.
	 self pulaBrancos.
	 self olha = 58 ifFalse: [self falha: 'esperava ":" depois da chave'].
	 pos := pos + 1.
	 self pulaBrancos.
	 d at: k put: self valor.
	 self pulaBrancos.
	 self olha = 44] whileTrue: [pos := pos + 1].
	self olha = 125 ifFalse: [self falha: 'esperava "," ou "}" no objeto'].
	pos := pos + 1.
	nivel := nivel - 1.
	^d! !

!ImperiumLeitorJson methodsFor: 'private'!
lista
	| itens |
	self entra.
	pos := pos + 1.
	itens := OrderedCollection new.
	self pulaBrancos.
	self olha = 93 ifTrue: [pos := pos + 1. nivel := nivel - 1. ^#()].
	[self pulaBrancos.
	 itens add: self valor.
	 self pulaBrancos.
	 self olha = 44] whileTrue: [pos := pos + 1].
	self olha = 93 ifFalse: [self falha: 'esperava "," ou "]" na lista'].
	pos := pos + 1.
	nivel := nivel - 1.
	^itens asArray! !

!ImperiumLeitorJson methodsFor: 'private'!
cadeia
	"Texto entre aspas. Os trechos sem escape são copiados por primitiva; controle cru (quebra de linha, tabulação) é recusado, como manda o JSON."
	| ws i b |
	pos := pos + 1.
	ws := WriteStream on: (ByteArray new: 32).
	[i := pos > tam ifTrue: [0] ifFalse: [ByteArray findFirstInBytes: bytes inSet: self class especiais startingAt: pos].
	 i = 0 ifTrue: [pos := tam + 1. self falha: 'texto entre aspas sem fechar'].
	 i > pos ifTrue: [ws nextPutAll: (bytes copyFrom: pos to: i - 1)].
	 pos := i.
	 b := bytes at: pos.
	 b = 34] whileFalse: [
		b = 92
			ifTrue: [self escapeEm: ws]
			ifFalse: [self falha: 'caractere de controle cru dentro do texto (use \n, \t, \u00XX)']].
	pos := pos + 1.
	^ImperiumTexto deBytes: ws contents! !

!ImperiumLeitorJson methodsFor: 'private'!
escapeEm: ws
	| c cp baixo salva |
	pos + 1 > tam ifTrue: [self falha: 'escape incompleto'].
	c := bytes at: pos + 1.
	pos := pos + 2.
	c = 34 ifTrue: [^ws nextPut: 34].
	c = 92 ifTrue: [^ws nextPut: 92].
	c = 47 ifTrue: [^ws nextPut: 47].
	c = 98 ifTrue: [^ws nextPut: 8].
	c = 102 ifTrue: [^ws nextPut: 12].
	c = 110 ifTrue: [^ws nextPut: 10].
	c = 114 ifTrue: [^ws nextPut: 13].
	c = 116 ifTrue: [^ws nextPut: 9].
	c = 117 ifFalse: [pos := pos - 2. self falha: 'escape inválido (só \" \\ \/ \b \f \n \r \t \uXXXX)'].
	cp := self hex4.
	(cp between: 16rD800 and: 16rDBFF) ifTrue: [
		(pos + 1 <= tam and: [(bytes at: pos) = 92 and: [(bytes at: pos + 1) = 117]])
			ifTrue: [
				salva := pos.
				pos := pos + 2.
				baixo := self hex4.
				(baixo between: 16rDC00 and: 16rDFFF)
					ifTrue: [cp := 16r10000 + ((cp - 16rD800) bitShift: 10) + (baixo - 16rDC00)]
					ifFalse: [pos := salva. cp := 16rFFFD]]
			ifFalse: [cp := 16rFFFD]].
	(cp between: 16rD800 and: 16rDFFF) ifTrue: [cp := 16rFFFD].
	ws nextPutAll: (ImperiumTexto utf8DeCodigo: cp)! !

!ImperiumLeitorJson methodsFor: 'private'!
hex4
	| v b d |
	pos + 3 > tam ifTrue: [self falha: '\u precisa de 4 dígitos hexadecimais'].
	v := 0.
	0 to: 3 do: [:k |
		b := bytes at: pos + k.
		d := (b between: 48 and: 57)
			ifTrue: [b - 48]
			ifFalse: [(b between: 65 and: 70)
				ifTrue: [b - 55]
				ifFalse: [(b between: 97 and: 102) ifTrue: [b - 87] ifFalse: [self falha: '\u precisa de 4 dígitos hexadecimais']]].
		v := v * 16 + d].
	pos := pos + 4.
	^v! !

!ImperiumLeitorJson methodsFor: 'private'!
numero
	"-?(0|[1-9][0-9]*)(.[0-9]+)?([eE][+-]?[0-9]+)?  Sem fração nem expoente: Integer exato. Com: Float, pela conta exata arredondada uma vez só."
	| neg m nfrac temFrac temExp exp sinal e mag |
	neg := self olha = 45.
	neg ifTrue: [pos := pos + 1].
	(self digito: self olha) ifFalse: [self falha: 'número sem dígito'].
	m := 0.
	self olha = 48
		ifTrue: [pos := pos + 1. (self digito: self olha) ifTrue: [self falha: 'número com zero à esquerda']]
		ifFalse: [[self digito: self olha] whileTrue: [m := m * 10 + (self olha - 48). pos := pos + 1]].
	nfrac := 0.
	temFrac := self olha = 46.
	temFrac ifTrue: [
		pos := pos + 1.
		(self digito: self olha) ifFalse: [self falha: 'número sem dígito depois do ponto'].
		[self digito: self olha] whileTrue: [m := m * 10 + (self olha - 48). nfrac := nfrac + 1. pos := pos + 1]].
	exp := 0.
	temExp := self olha = 101 or: [self olha = 69].
	temExp ifTrue: [
		pos := pos + 1.
		sinal := 1.
		(self olha = 43 or: [self olha = 45]) ifTrue: [self olha = 45 ifTrue: [sinal := -1]. pos := pos + 1].
		(self digito: self olha) ifFalse: [self falha: 'expoente sem dígito'].
		[self digito: self olha] whileTrue: [exp := exp * 10 + (self olha - 48). pos := pos + 1].
		exp := exp * sinal].
	(temFrac or: [temExp]) ifFalse: [^neg ifTrue: [m negated] ifFalse: [m]].
	m = 0 ifTrue: [^neg ifTrue: [0.0 negated] ifFalse: [0.0]].
	e := exp - nfrac.
	mag := m printString size + e.
	mag > 400 ifTrue: [^neg ifTrue: [Float infinity negated] ifFalse: [Float infinity]].
	mag < -400 ifTrue: [^neg ifTrue: [0.0 negated] ifFalse: [0.0]].
	m := e >= 0 ifTrue: [(m * (10 raisedTo: e)) asFloat] ifFalse: [(m / (10 raisedTo: e negated)) asFloat].
	^neg ifTrue: [m negated] ifFalse: [m]! !

!ImperiumJson class methodsFor: 'criacao'!
de: umObjeto
	^self new setDado: umObjeto! !

!ImperiumJson class methodsFor: 'criacao'!
ler: umTexto
	"JSON em texto -> ImperiumJson (objeto vira OrderedDictionary, lista vira Array). Leitor estrito (RFC 8259): texto malformado ou sobrando dá ImperiumErro de uma linha."
	^self de: ([ImperiumLeitorJson ler: umTexto]
		on: Error do: [:e |
			(e isKindOf: ImperiumErro)
				ifTrue: [e pass]
				ifFalse: [ImperiumErro signal: 'ImperiumJson: o texto não é JSON válido (' , (ImperiumTexto corta: e description em: 120) , ')']])! !

!ImperiumJson class methodsFor: 'criacao'!
deArquivo: umCaminho
	^self ler: (ImperiumArquivo em: umCaminho) texto! !

!ImperiumJson class methodsFor: 'escrever'!
escrever: umObjeto
	"objeto do Smalltalk -> JSON compacto (Dictionary, coleções, textos, números, true/false/nil e quem responde a comoJson)"
	| ws |
	ws := WriteStream on: String new.
	self escreve: umObjeto em: ws nivel: nil.
	^ws contents! !

!ImperiumJson class methodsFor: 'escrever'!
escreverIndentado: umObjeto
	| ws |
	ws := WriteStream on: String new.
	self escreve: umObjeto em: ws nivel: 0.
	^ws contents! !

!ImperiumJson class methodsFor: 'escrever'!
escreve: x em: ws nivel: n
	x isNil ifTrue: [^ws nextPutAll: 'null'].
	x == true ifTrue: [^ws nextPutAll: 'true'].
	x == false ifTrue: [^ws nextPutAll: 'false'].
	(x isKindOf: ImperiumJson) ifTrue: [^self escreve: x dado em: ws nivel: n].
	x isNumber ifTrue: [^self escreveNumero: x em: ws].
	x isString ifTrue: [^self escreveTexto: x em: ws].
	(x isKindOf: Dictionary) ifTrue: [^self escreveObjeto: x em: ws nivel: n].
	(x isKindOf: Collection) ifTrue: [^self escreveLista: x em: ws nivel: n].
	(x respondsTo: #comoJson) ifTrue: [^self escreve: x comoJson em: ws nivel: n].
	^self escreveTexto: x printString em: ws! !

!ImperiumJson class methodsFor: 'escrever'!
escreveNumero: x em: ws
	x isInteger ifTrue: [^ws print: x].
	x isFloat ifTrue: [
		(x isNaN or: [x isInfinite]) ifTrue: [^ws nextPutAll: 'null'].
		^ws print: x].
	^self escreveNumero: x asFloat em: ws! !

!ImperiumJson class methodsFor: 'escrever'!
escreveTexto: s em: ws
	| hex |
	hex := '0123456789abcdef'.
	ws nextPut: $".
	s do: [:c | | cp |
		cp := c codePoint.
		c = $"
			ifTrue: [ws nextPutAll: '\"']
			ifFalse: [c = $\
				ifTrue: [ws nextPutAll: '\\']
				ifFalse: [cp = 10
					ifTrue: [ws nextPutAll: '\n']
					ifFalse: [cp = 13
						ifTrue: [ws nextPutAll: '\r']
						ifFalse: [cp = 9
							ifTrue: [ws nextPutAll: '\t']
							ifFalse: [cp < 32
								ifTrue: [ws nextPutAll: '\u00'; nextPut: (hex at: cp // 16 + 1); nextPut: (hex at: cp \\ 16 + 1)]
								ifFalse: [ws nextPut: c]]]]]]].
	ws nextPut: $"! !

!ImperiumJson class methodsFor: 'escrever'!
quebra: ws nivel: n
	n ifNotNil: [ws nextPut: Character lf. n timesRepeat: [ws nextPutAll: '  ']]! !

!ImperiumJson class methodsFor: 'escrever'!
escreveObjeto: d em: ws nivel: n
	| primeiro |
	d isEmpty ifTrue: [^ws nextPutAll: '{}'].
	ws nextPut: ${.
	primeiro := true.
	d keysAndValuesDo: [:k :v |
		primeiro ifFalse: [ws nextPut: $,].
		primeiro := false.
		self quebra: ws nivel: (n ifNotNil: [n + 1]).
		self escreveTexto: k asString em: ws.
		ws nextPut: $:.
		n ifNotNil: [ws space].
		self escreve: v em: ws nivel: (n ifNotNil: [n + 1])].
	self quebra: ws nivel: n.
	ws nextPut: $}! !

!ImperiumJson class methodsFor: 'escrever'!
escreveLista: c em: ws nivel: n
	| primeiro |
	c isEmpty ifTrue: [^ws nextPutAll: '[]'].
	ws nextPut: $[.
	primeiro := true.
	c do: [:v |
		primeiro ifFalse: [ws nextPut: $,].
		primeiro := false.
		self quebra: ws nivel: (n ifNotNil: [n + 1]).
		self escreve: v em: ws nivel: (n ifNotNil: [n + 1])].
	self quebra: ws nivel: n.
	ws nextPut: $]! !

!ImperiumJson class methodsFor: 'private'!
ehLista: x
	^(x isKindOf: SequenceableCollection) and: [x isString not]! !

!ImperiumJson class methodsFor: 'private'!
embrulha: x
	((x isKindOf: Dictionary) or: [self ehLista: x]) ifTrue: [^self de: x].
	^x! !

!ImperiumJson class methodsFor: 'private'!
nomesCurtos: umaColecao
	| ws |
	ws := WriteStream on: String new.
	(umaColecao asArray copyFrom: 1 to: (umaColecao size min: 8)) do: [:k | ws nextPutAll: k asString] separatedBy: [ws nextPutAll: ', '].
	umaColecao size > 8 ifTrue: [ws nextPutAll: ', ... (+'; print: umaColecao size - 8; nextPut: $)].
	^ws contents! !

!ImperiumJson class methodsFor: 'private'!
resumoDe: x nivel: n
	| ws mostrados |
	x isNil ifTrue: [^'null'].
	x == true ifTrue: [^'true'].
	x == false ifTrue: [^'false'].
	x isNumber ifTrue: [^x printString].
	x isString ifTrue: [^'texto "' , (ImperiumTexto corta: x em: 40) , '"'].
	(x isKindOf: Dictionary) ifTrue: [
		x isEmpty ifTrue: [^'objeto vazio'].
		n <= 0 ifTrue: [^'objeto (' , (ImperiumTexto conta: x size de: 'chave') , ': ' , (self nomesCurtos: x keys) , ')'].
		ws := WriteStream on: String new.
		ws nextPutAll: 'objeto ('; nextPutAll: (ImperiumTexto conta: x size de: 'chave'); nextPutAll: '): '.
		mostrados := 0.
		x keysAndValuesDo: [:k :v |
			mostrados < 12 ifTrue: [
				mostrados > 0 ifTrue: [ws nextPutAll: '; '].
				ws nextPutAll: k asString; nextPutAll: ': '; nextPutAll: (self resumoDe: v nivel: n - 1)].
			mostrados := mostrados + 1].
		x size > 12 ifTrue: [ws nextPutAll: '; ... (+'; print: x size - 12; nextPutAll: ' chaves)'].
		^ws contents].
	(self ehLista: x) ifTrue: [
		x isEmpty ifTrue: [^'lista vazia'].
		n <= 0 ifTrue: [^'lista (' , x size printString , ')'].
		^'lista (' , x size printString , ') de ' , (self resumoDe: x first nivel: n - 1)].
	^x printString! !

!ImperiumJson methodsFor: 'initialization'!
setDado: umObjeto
	dado := umObjeto! !

!ImperiumJson methodsFor: 'acesso'!
dado
	"o objeto do Smalltalk por trás (OrderedDictionary, Array, texto, número...)"
	^dado! !

!ImperiumJson methodsFor: 'acesso'!
valor
	^dado! !

!ImperiumJson methodsFor: 'acesso'!
em: umCaminho
	"Caminho por pontos: 'a.b.0.c' (índice de lista a partir de 0; -1 = último). Objeto ou lista voltam como ImperiumJson; o resto, como valor."
	| atual |
	atual := dado.
	(umCaminho asString findTokens: '.') do: [:parte | atual := self passo: parte em: atual caminho: umCaminho].
	^self class embrulha: atual! !

!ImperiumJson methodsFor: 'acesso'!
em: umCaminho ifAbsent: umBloco
	^[self em: umCaminho] on: ImperiumErro do: [:e | e return: umBloco value]! !

!ImperiumJson methodsFor: 'private'!
passo: parte em: x caminho: umCaminho
	| i |
	(x isKindOf: Dictionary) ifTrue: [
		^x at: parte ifAbsent: [
			ImperiumErro signal: 'ImperiumJson: a chave "' , parte , '" não existe em "' , umCaminho , '" (chaves: ' , (self class nomesCurtos: x keys) , ')']].
	(self class ehLista: x) ifTrue: [
		i := [parte asNumber] on: Error do: [:e | e return: nil].
		(i isNil or: [i isInteger not]) ifTrue: [ImperiumErro signal: 'ImperiumJson: "' , parte , '" não é índice de lista em "' , umCaminho , '"'].
		i < 0 ifTrue: [i := x size + i].
		(i between: 0 and: x size - 1) ifFalse: [
			ImperiumErro signal: 'ImperiumJson: índice ' , parte , ' fora da lista de ' , x size printString , ' em "' , umCaminho , '"'].
		^x at: i + 1].
	^ImperiumErro signal: 'ImperiumJson: "' , parte , '" não se aplica a ' , (self class resumoDe: x nivel: 0) , ' em "' , umCaminho , '"'! !

!ImperiumJson methodsFor: 'acesso'!
chaves
	(dado isKindOf: Dictionary) ifFalse: [^ImperiumLista new].
	^ImperiumLista de: dado keys! !

!ImperiumJson methodsFor: 'acesso'!
tamanho
	^dado size! !

!ImperiumJson methodsFor: 'colecao'!
size
	"mesmo que tamanho: a lista ou o objeto vindo de JSON responde como coleção do Smalltalk"
	^dado size! !

!ImperiumJson methodsFor: 'colecao'!
isEmpty
	^dado size = 0! !

!ImperiumJson methodsFor: 'colecao'!
notEmpty
	^dado size > 0! !

!ImperiumJson methodsFor: 'colecao'!
elementos
	"lista: os itens; objeto: os valores (como no Dictionary do Smalltalk); objeto e lista internos como ImperiumJson"
	(dado isKindOf: Dictionary) ifTrue: [^dado values asArray collect: [:x | self class embrulha: x]].
	(self class ehLista: dado) ifTrue: [^dado asArray collect: [:x | self class embrulha: x]].
	^Array with: dado! !

!ImperiumJson methodsFor: 'colecao'!
do: umBloco
	self elementos do: umBloco! !

!ImperiumJson methodsFor: 'colecao'!
collect: umBloco
	^ImperiumLista de: (self elementos collect: umBloco)! !

!ImperiumJson methodsFor: 'colecao'!
select: umBloco
	^ImperiumLista de: (self elementos select: umBloco)! !

!ImperiumJson methodsFor: 'colecao'!
detect: umBloco ifNone: outroBloco
	^self elementos detect: umBloco ifNone: outroBloco! !

!ImperiumJson methodsFor: 'colecao'!
inject: inicial into: umBloco
	^self elementos inject: inicial into: umBloco! !

!ImperiumJson methodsFor: 'colecao'!
first
	^self elementos first! !

!ImperiumJson methodsFor: 'colecao'!
last
	^self elementos last! !

!ImperiumJson methodsFor: 'colecao'!
at: chaveOuIndice
	"lista: índice do Smalltalk (a partir de 1); objeto: a chave. Para índice a partir de 0, use em:"
	(dado isKindOf: Dictionary) ifTrue: [^self class embrulha: (dado at: chaveOuIndice ifAbsent: [ImperiumErro signal: 'ImperiumJson: a chave "' , chaveOuIndice asString , '" não existe (chaves: ' , (self class nomesCurtos: dado keys) , ')'])].
	(self class ehLista: dado) ifTrue: [
		(chaveOuIndice isInteger and: [chaveOuIndice between: 1 and: dado size])
			ifFalse: [ImperiumErro signal: 'ImperiumJson: índice ' , chaveOuIndice printString , ' fora da lista de ' , dado size printString , ' (at: começa em 1; em: começa em 0)'].
		^self class embrulha: (dado at: chaveOuIndice)].
	^ImperiumErro signal: 'ImperiumJson: at: não se aplica a ' , (self class resumoDe: dado nivel: 0)! !

!ImperiumJson methodsFor: 'colecao'!
keys
	^self chaves! !

!ImperiumJson methodsFor: 'colecao'!
includesKey: umaChave
	^(dado isKindOf: Dictionary) and: [dado includesKey: umaChave]! !

!ImperiumJson methodsFor: 'acesso'!
itens
	"lista: os elementos (objeto e lista como ImperiumJson); objeto: as associações chave -> valor"
	(dado isKindOf: Dictionary) ifTrue: [^ImperiumLista de: dado associations].
	(self class ehLista: dado) ifTrue: [^ImperiumLista de: (dado asArray collect: [:x | self class embrulha: x])].
	^ImperiumLista with: dado! !

!ImperiumJson methodsFor: 'acesso'!
valores: umCaminho
	"numa lista de objetos, o valor do caminho em cada um (nil onde não houver)"
	^self itens collect: [:x | (x isKindOf: ImperiumJson) ifTrue: [x em: umCaminho ifAbsent: [nil]] ifFalse: [nil]]! !

!ImperiumJson methodsFor: 'texto'!
texto
	^self class escrever: dado! !

!ImperiumJson methodsFor: 'texto'!
textoIndentado
	^self class escreverIndentado: dado! !

!ImperiumJson methodsFor: 'texto'!
resumo
	"chaves e tamanhos, sem despejar os valores"
	^ImperiumTexto corta: (self class resumoDe: dado nivel: 2) em: 800! !

!ImperiumJson methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'ImperiumJson '; nextPutAll: (ImperiumTexto corta: (self class resumoDe: dado nivel: 1) em: 200)! !

!ImperiumJson methodsFor: 'json'!
comoJson
	^dado! !
