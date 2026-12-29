'Imperium-Navegador: leitor e escritor de HTML em Smalltalk puro (ImperiumHtml), nós do documento (ImperiumHtmlNo), página lida (ImperiumPagina), formulários (ImperiumFormulario) e o Microsoft Edge sem janela (ImperiumNavegador). Agente W, 25/12/2026. Requer nucleo\sistema\ (ImperiumTexto, ImperiumArquivo, ImperiumHttp, ImperiumLista, ImperiumErro), nucleo\pontes\ (ImperiumProcesso, ImperiumWin32) e nucleo\linguagem\ (ImperiumTabela).'!

Object subclass: #ImperiumHtmlNo
	instanceVariableNames: 'tag atributos filhos pai bytes'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Navegador'!

Object subclass: #ImperiumHtml
	instanceVariableNames: 'b n i pilha raiz amp'
	classVariableNames: 'Blocos Cp1252 Cru Entidades FechaP Ocultos Vazios'
	poolDictionaries: ''
	category: 'Imperium-Navegador'!

Object subclass: #ImperiumPagina
	instanceVariableNames: 'url origem codigo duracaoMs erro tempoEsgotado bytes raiz cacheTexto cacheLinks cacheTabelas'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Navegador'!

Object subclass: #ImperiumFormulario
	instanceVariableNames: 'acao metodo nome campos'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Navegador'!

Object subclass: #ImperiumNavegador
	instanceVariableNames: 'limite espera largura altura ultimaSaida'
	classVariableNames: 'Executavel Pasta Trava'
	poolDictionaries: ''
	category: 'Imperium-Navegador'!

!ImperiumHtmlNo commentStamp: 'agW 25/Dec/2026' prior: 0!
Nó do documento HTML. Elemento: tag (minúsculas), atributos (OrderedDictionary), filhos, pai. Texto: tag nil e bytes (UTF-8, entidades já decodificadas). texto textoLinha atributo: id classes href busca: primeiro: elementos html.!

!ImperiumHtml commentStamp: 'agW 25/Dec/2026' prior: 0!
Leitor tolerante e escritor de HTML, em Smalltalk puro, sobre bytes UTF-8 (Latin-1 é convertido). Leitura: ImperiumHtml ler: texto [url: base] / get: url / arquivo: caminho devolvem ImperiumPagina. Escrita: escapar: tabela: lista: listaNumerada: paragrafo: titulo:nivel: link:url: pagina:corpo: gravar:em:.!

!ImperiumPagina commentStamp: 'agW 25/Dec/2026' prior: 0!
Página lida (texto, ImperiumHttp ou Edge). printOn: de uma linha (título, origem, tamanho, nº de links, tabelas e formulários, tempo). titulo texto texto: linhas primeiras: contendo: links links: urls tabelas tabela: formularios busca: primeiro: html foto: pdf: ok erro.!

!ImperiumFormulario commentStamp: 'agW 25/Dec/2026' prior: 0!
Formulário da página: acao (URL absoluta), metodo, nome, campos (ImperiumTabela nome/tipo/valor; senha sempre mascarada como ***), valores, nomes.!

!ImperiumNavegador commentStamp: 'agW 25/Dec/2026' prior: 0!
Microsoft Edge sem janela (--headless=new), perfil próprio em %LOCALAPPDATA%\imperium_trabalho\imperium_W\perfil, pela ImperiumProcesso (limite de tempo, árvore encerrada no fim). ImperiumNavegador abrir: url (DOM depois do JavaScript) / foto: url em: png / pdf: url em: pdf. (ImperiumNavegador new limite: 10; espera: 500; abrir: url).!

"======================== ImperiumHtmlNo ========================"!

!ImperiumHtmlNo class methodsFor: 'criacao'!
tag: umNome atributos: umDicionario
	^self new setTag: umNome atributos: umDicionario!

texto: umByteArray
	^self new setBytes: umByteArray! !

!ImperiumHtmlNo methodsFor: 'initialization'!
setTag: umNome atributos: umDicionario
	tag := umNome. atributos := umDicionario!

setBytes: umByteArray
	bytes := umByteArray! !

!ImperiumHtmlNo methodsFor: 'arvore'!
adiciona: umNo
	filhos ifNil: [filhos := OrderedCollection new].
	filhos add: umNo.
	umNo pai: self.
	^umNo!

pai
	^pai!

pai: umNo
	pai := umNo!

filhos
	^filhos ifNil: [#()]!

filhosDo: umBloco
	filhos ifNotNil: [:f | f do: umBloco]!

elementos
	"Filhos que são elementos (sem os nós de texto)."
	^self filhos select: [:f | f ehElemento]!

todosDo: umBloco
	"Elementos descendentes, em ordem de documento."
	filhos ifNotNil: [:f | f do: [:x | x ehElemento ifTrue: [umBloco value: x. x todosDo: umBloco]]]!

ultimoFilho
	^(filhos isNil or: [filhos isEmpty]) ifTrue: [nil] ifFalse: [filhos last]!

acrescenta: umByteArray
	bytes := bytes , umByteArray! !

!ImperiumHtmlNo methodsFor: 'acesso'!
tag
	^tag!

atributos
	^atributos!

bytes
	^bytes!

ehTexto
	^tag isNil!

ehElemento
	^tag notNil!

atributo: umNome
	^atributos ifNil: [nil] ifNotNil: [:a | a at: umNome ifAbsent: [nil]]!

id
	^self atributo: 'id'!

href
	^self atributo: 'href'!

classes
	^(self atributo: 'class') ifNil: [#()] ifNotNil: [:c | c substrings]! !

!ImperiumHtmlNo methodsFor: 'texto'!
texto
	"Texto visível, com quebra de linha nos blocos."
	self ehTexto ifTrue: [^ImperiumTexto deBytes: bytes].
	^ImperiumHtml textoDe: self!

textoLinha
	"Texto visível numa linha só (espaços colapsados)."
	self ehTexto ifTrue: [^ImperiumTexto deBytes: (ImperiumHtml colapsa: bytes linhaUnica: true)].
	^ImperiumHtml textoDe: self linhaUnica: true!

html
	"HTML do nó (outerHTML), reescrito pelo escritor."
	^ImperiumHtml escreveNo: self! !

!ImperiumHtmlNo methodsFor: 'busca'!
busca: umSeletor
	"Elementos descendentes que casam com o seletor (tag, #id, .classe, [atributo], [atributo=valor], descendência por espaço)."
	^ImperiumHtml busca: umSeletor em: self!

primeiro: umSeletor
	^ImperiumHtml primeiro: umSeletor em: self! !

!ImperiumHtmlNo methodsFor: 'printing'!
printOn: aStream
	| t cs |
	self ehTexto ifTrue: [aStream nextPutAll: 'texto '; print: (ImperiumTexto corta: self textoLinha em: 60). ^self].
	aStream nextPut: $<; nextPutAll: tag.
	self id ifNotNil: [:x | aStream nextPut: $#; nextPutAll: x].
	cs := self classes.
	(cs first: (cs size min: 3)) do: [:c | aStream nextPut: $.; nextPutAll: c].
	self href ifNotNil: [:h | aStream nextPutAll: ' href='; nextPutAll: (ImperiumTexto corta: h em: 80)].
	aStream nextPut: $>.
	t := ImperiumTexto corta: self textoLinha em: 60.
	t isEmpty ifFalse: [aStream space; print: t]! !

"======================== ImperiumHtml: conjuntos ========================"!

!ImperiumHtml class methodsFor: 'conjuntos'!
vazios
	^Vazios ifNil: [Vazios := Set withAll: #('area' 'base' 'br' 'col' 'embed' 'hr' 'img' 'input' 'link' 'meta' 'param' 'source' 'track' 'wbr' 'keygen')]!

cru
	"Elementos cujo conteúdo é texto cru até a marca de fim."
	^Cru ifNil: [Cru := Set withAll: #('script' 'style' 'textarea' 'title' 'xmp' 'iframe' 'noembed' 'noframes' 'noscript')]!

fechaP
	^FechaP ifNil: [FechaP := Set withAll: #('address' 'article' 'aside' 'blockquote' 'center' 'details' 'dialog' 'dir' 'div' 'dl' 'fieldset' 'figcaption' 'figure' 'footer' 'form' 'h1' 'h2' 'h3' 'h4' 'h5' 'h6' 'header' 'hgroup' 'hr' 'main' 'menu' 'nav' 'ol' 'p' 'pre' 'section' 'summary' 'table' 'ul' 'li' 'dd' 'dt')]!

blocos
	^Blocos ifNil: [Blocos := Set withAll: #('address' 'article' 'aside' 'blockquote' 'body' 'caption' 'center' 'details' 'dialog' 'dd' 'div' 'dl' 'dt' 'fieldset' 'figcaption' 'figure' 'footer' 'form' 'h1' 'h2' 'h3' 'h4' 'h5' 'h6' 'header' 'hr' 'html' 'legend' 'li' 'main' 'nav' 'ol' 'option' 'p' 'pre' 'section' 'summary' 'table' 'tbody' 'thead' 'tfoot' 'tr' 'ul' 'textarea')]!

ocultos
	"Elementos que não entram no texto visível."
	^Ocultos ifNil: [Ocultos := Set withAll: #('head' 'script' 'style' 'template' 'noscript' 'title' 'datalist' 'iframe' 'object' 'noembed' 'noframes')]!

cp1252
	"Pontos de código 128 a 159 lidos como Windows-1252 (o que os navegadores fazem com &#150; e afins)."
	^Cp1252 ifNil: [Cp1252 := #(16r20AC 129 16r201A 16r0192 16r201E 16r2026 16r2020 16r2021 16r02C6 16r2030 16r0160 16r2039 16r0152 141 16r017D 143 144 16r2018 16r2019 16r201C 16r201D 16r2022 16r2013 16r2014 16r02DC 16r2122 16r0161 16r203A 16r0153 157 16r017E 16r0178)]!

entidades
	"Entidades nomeadas: as básicas, todo o Latin-1 (160 a 255) e as tipográficas comuns."
	| d latin extras |
	Entidades ifNotNil: [^Entidades].
	d := Dictionary new.
	extras := #('amp' 38 'lt' 60 'gt' 62 'quot' 34 'apos' 39 'AMP' 38 'LT' 60 'GT' 62 'QUOT' 34 'COPY' 169 'REG' 174
		'OElig' 338 'oelig' 339 'Scaron' 352 'scaron' 353 'Yuml' 376 'fnof' 402 'circ' 710 'tilde' 732
		'ensp' 8194 'emsp' 8195 'thinsp' 8201 'zwnj' 8204 'zwj' 8205 'lrm' 8206 'rlm' 8207
		'ndash' 8211 'mdash' 8212 'lsquo' 8216 'rsquo' 8217 'sbquo' 8218 'ldquo' 8220 'rdquo' 8221 'bdquo' 8222
		'dagger' 8224 'Dagger' 8225 'bull' 8226 'hellip' 8230 'permil' 8240 'prime' 8242 'Prime' 8243
		'lsaquo' 8249 'rsaquo' 8250 'euro' 8364 'trade' 8482 'larr' 8592 'uarr' 8593 'rarr' 8594 'darr' 8595 'harr' 8596
		'minus' 8722 'radic' 8730 'infin' 8734 'asymp' 8776 'ne' 8800 'equiv' 8801 'le' 8804 'ge' 8805 'sum' 8721
		'Delta' 916 'Omega' 937 'alpha' 945 'beta' 946 'gamma' 947 'delta' 948 'mu' 956 'pi' 960 'sigma' 963 'omega' 969
		'hearts' 9829 'check' 10003).
	1 to: extras size by: 2 do: [:k | d at: (extras at: k) put: (extras at: k + 1)].
	latin := #('nbsp' 'iexcl' 'cent' 'pound' 'curren' 'yen' 'brvbar' 'sect' 'uml' 'copy' 'ordf' 'laquo' 'not' 'shy' 'reg' 'macr'
		'deg' 'plusmn' 'sup2' 'sup3' 'acute' 'micro' 'para' 'middot' 'cedil' 'sup1' 'ordm' 'raquo' 'frac14' 'frac12' 'frac34' 'iquest'
		'Agrave' 'Aacute' 'Acirc' 'Atilde' 'Auml' 'Aring' 'AElig' 'Ccedil' 'Egrave' 'Eacute' 'Ecirc' 'Euml' 'Igrave' 'Iacute' 'Icirc' 'Iuml'
		'ETH' 'Ntilde' 'Ograve' 'Oacute' 'Ocirc' 'Otilde' 'Ouml' 'times' 'Oslash' 'Ugrave' 'Uacute' 'Ucirc' 'Uuml' 'Yacute' 'THORN' 'szlig'
		'agrave' 'aacute' 'acirc' 'atilde' 'auml' 'aring' 'aelig' 'ccedil' 'egrave' 'eacute' 'ecirc' 'euml' 'igrave' 'iacute' 'icirc' 'iuml'
		'eth' 'ntilde' 'ograve' 'oacute' 'ocirc' 'otilde' 'ouml' 'divide' 'oslash' 'ugrave' 'uacute' 'ucirc' 'uuml' 'yacute' 'thorn' 'yuml').
	latin withIndexDo: [:nome :k | d at: nome put: 159 + k].
	Entidades := d.
	^d! !

"======================== ImperiumHtml: leitura (lado da classe) ========================"!

!ImperiumHtml class methodsFor: 'leitura'!
ler: textoOuBytes
	"ImperiumPagina a partir de um texto ou de bytes (UTF-8 ou Latin-1). Links relativos ficam como estão."
	^self ler: textoOuBytes url: nil!

ler: textoOuBytes url: umaUrl
	"ImperiumPagina a partir de um texto ou de bytes; umaUrl é a base dos links relativos."
	| t0 bs no pag |
	t0 := Time millisecondClockValue.
	bs := self normaliza: textoOuBytes.
	no := self new analisa: bs.
	pag := ImperiumPagina new setUrl: umaUrl bytes: bs raiz: no.
	pag origem: 'texto'; duracaoMs: Time millisecondClockValue - t0.
	^pag!

get: umaUrl
	"Página estática por ImperiumHttp (sem navegador, sem JavaScript). Limite de 20 s."
	^self get: umaUrl limite: 20!

get: umaUrl limite: segundos
	| http r t0 pag |
	t0 := Time millisecondClockValue.
	http := ImperiumHttp new.
	http limite: segundos.
	r := http get: umaUrl.
	pag := self ler: (r bytes ifNil: [ByteArray new]) url: umaUrl.
	pag origem: 'http'; codigo: r codigo; tempoEsgotado: r tempoEsgotado; duracaoMs: Time millisecondClockValue - t0.
	r tempoEsgotado
		ifTrue: [pag erro: 'tempo esgotado (limite ' , segundos printString , ' s)']
		ifFalse: [
			r erro notNil
				ifTrue: [pag erro: (self erroHttp: r erro)]
				ifFalse: [(r codigo notNil and: [r codigo >= 400]) ifTrue: [pag erro: 'HTTP ' , r codigo printString]]].
	^pag!

erroHttp: umTexto
	"Falha de rede do WebClient em português, com o original entre parênteses."
	| t |
	t := umTexto asString.
	(t includesSubString: 'ConnectionRefused') ifTrue: [^'conexão recusada (' , t , ')'].
	(t includesSubString: 'NameLookupFailure') ifTrue: [^'nome não resolvido (' , t , ')'].
	(t includesSubString: 'ConnectionTimedOut') ifTrue: [^'tempo de conexão esgotado (' , t , ')'].
	^t!

arquivo: umCaminho
	"Página a partir de um arquivo .html do disco (sem navegador)."
	| a pag u |
	a := ImperiumArquivo em: umCaminho.
	u := ImperiumNavegador urlDe: umCaminho.
	a existe ifFalse: [
		pag := self ler: '' url: u.
		pag origem: 'arquivo'; erro: 'arquivo não existe: ' , umCaminho.
		^pag].
	pag := self ler: a bytes url: u.
	pag origem: 'arquivo'.
	^pag!

normaliza: textoOuBytes
	"Bytes UTF-8 sem BOM. Bytes que não são UTF-8 válido são lidos como Latin-1 e convertidos."
	| bs |
	textoOuBytes isNil ifTrue: [^ByteArray new].
	bs := (textoOuBytes isKindOf: ByteArray) ifTrue: [textoOuBytes] ifFalse: [ImperiumTexto bytesDe: textoOuBytes].
	bs := ImperiumTexto semBOM: bs.
	(String isAscii: bs) ifTrue: [^bs].
	(ImperiumTexto utf8Valido: bs) ifTrue: [^bs].
	^bs asString asUtf8Bytes! !

!ImperiumHtml class methodsFor: 'entidades'!
decodifica: bs de: ini ate: fim
	"Bytes de ini a fim com as entidades (&nome; &#n; &#xh;) trocadas pelo caractere em UTF-8."
	| k ws j |
	fim < ini ifTrue: [^ByteArray new].
	k := ByteArray indexOfByte: 38 inBytes: bs startingAt: ini.
	(k = 0 or: [k > fim]) ifTrue: [^bs copyFrom: ini to: fim].
	ws := WriteStream on: (ByteArray new: fim - ini + 1).
	j := ini.
	[k > 0 and: [k <= fim]] whileTrue: [
		k > j ifTrue: [ws nextPutAll: (bs copyFrom: j to: k - 1)].
		j := self entidade: bs em: k ate: fim escreve: ws.
		k := j > fim ifTrue: [0] ifFalse: [ByteArray indexOfByte: 38 inBytes: bs startingAt: j]].
	j <= fim ifTrue: [ws nextPutAll: (bs copyFrom: j to: fim)].
	^ws contents!

entidade: bs em: k ate: fim escreve: ws
	"k aponta para o &. Escreve o caractere (ou o & literal) e devolve a posição seguinte."
	| p cp hex dig v nome |
	p := k + 1.
	(p <= fim and: [(bs at: p) = 35]) ifTrue: [
		p := p + 1.
		hex := false.
		(p <= fim and: [(bs at: p) = 120 or: [(bs at: p) = 88]]) ifTrue: [hex := true. p := p + 1].
		cp := 0. dig := 0.
		[p <= fim and: [(v := self digito: (bs at: p) hex: hex) notNil]] whileTrue: [
			cp := cp * (hex ifTrue: [16] ifFalse: [10]) + v.
			cp > 16r10FFFF ifTrue: [cp := 16r110000].
			dig := dig + 1.
			p := p + 1].
		dig = 0 ifTrue: [ws nextPut: 38. ^k + 1].
		(p <= fim and: [(bs at: p) = 59]) ifTrue: [p := p + 1].
		self utf8: (self pontoDeCodigo: cp) em: ws.
		^p].
	[p <= fim and: [p - k <= 32 and: [self ehAlfanumerico: (bs at: p)]]] whileTrue: [p := p + 1].
	nome := (bs copyFrom: k + 1 to: p - 1) asString.
	v := self entidades at: nome ifAbsent: [nil].
	v isNil ifTrue: [ws nextPut: 38. ^k + 1].
	(p <= fim and: [(bs at: p) = 59]) ifTrue: [p := p + 1].
	self utf8: v em: ws.
	^p!

ehAlfanumerico: c
	^(c between: 48 and: 57) or: [(c between: 65 and: 90) or: [c between: 97 and: 122]]!

digito: c hex: ehHex
	(c between: 48 and: 57) ifTrue: [^c - 48].
	ehHex ifFalse: [^nil].
	(c between: 97 and: 102) ifTrue: [^c - 87].
	(c between: 65 and: 70) ifTrue: [^c - 55].
	^nil!

pontoDeCodigo: cp
	(cp = 0 or: [cp > 16r10FFFF or: [cp between: 16rD800 and: 16rDFFF]]) ifTrue: [^16rFFFD].
	(cp between: 128 and: 159) ifTrue: [^self cp1252 at: cp - 127].
	^cp!

utf8: cp em: ws
	cp < 128 ifTrue: [ws nextPut: cp. ^self].
	cp < 2048 ifTrue: [
		ws nextPut: 192 + (cp bitShift: -6); nextPut: 128 + (cp bitAnd: 63).
		^self].
	cp < 65536 ifTrue: [
		ws nextPut: 224 + (cp bitShift: -12); nextPut: 128 + ((cp bitShift: -6) bitAnd: 63); nextPut: 128 + (cp bitAnd: 63).
		^self].
	ws nextPut: 240 + (cp bitShift: -18); nextPut: 128 + ((cp bitShift: -12) bitAnd: 63);
		nextPut: 128 + ((cp bitShift: -6) bitAnd: 63); nextPut: 128 + (cp bitAnd: 63)! !

!ImperiumHtml class methodsFor: 'texto'!
textoDe: umNo
	^self textoDe: umNo linhaUnica: false!

textoDe: umNo linhaUnica: umaLinha
	"Texto visível do nó: sem script, style, head, hidden e display:none; espaços colapsados; blocos em linhas próprias."
	| ws |
	ws := WriteStream on: (ByteArray new: 1024).
	"o próprio nó nunca é pulado (title, textarea e um td oculto também têm texto); só os descendentes"
	umNo ehTexto
		ifTrue: [self coleta: umNo em: ws pre: false]
		ifFalse: [umNo filhosDo: [:f | self coleta: f em: ws pre: umNo tag = 'pre']].
	^ImperiumTexto deBytes: (self colapsa: ws contents linhaUnica: umaLinha)!

coleta: umNo em: ws pre: emPre
	"Bytes do texto visível. A quebra do código-fonte vira espaço (fora de pre); o byte 10 marca só as quebras de bloco."
	| t bloco st a dentroDePre |
	umNo ehTexto ifTrue: [
		emPre
			ifTrue: [ws nextPutAll: umNo bytes]
			ifFalse: [ws nextPutAll: (umNo bytes collect: [:c | c = 10 ifTrue: [32] ifFalse: [c]])].
		^self].
	t := umNo tag.
	(self ocultos includes: t) ifTrue: [^self].
	a := umNo atributos.
	a ifNotNil: [
		(a includesKey: 'hidden') ifTrue: [^self].
		st := a at: 'style' ifAbsent: [nil].
		(st notNil and: [(st copyWithout: $ ) asLowercase includesSubString: 'display:none']) ifTrue: [^self].
		(t = 'input' and: [(a at: 'type' ifAbsent: ['']) asLowercase = 'hidden']) ifTrue: [^self]].
	t = 'br' ifTrue: [ws nextPut: 10. ^self].
	bloco := self blocos includes: t.
	bloco ifTrue: [ws nextPut: 10].
	(t = 'td' or: [t = 'th']) ifTrue: [ws nextPut: 9].
	dentroDePre := emPre or: [t = 'pre'].
	umNo filhosDo: [:f | self coleta: f em: ws pre: dentroDePre].
	bloco ifTrue: [ws nextPut: 10]!

colapsa: bs linhaUnica: umaLinha
	"Espaços em sequência viram um; quebras em sequência viram uma; nada no começo nem no fim. NBSP conta como espaço."
	| ws espaco quebra k c tam |
	tam := bs size.
	ws := WriteStream on: (ByteArray new: tam).
	espaco := false. quebra := false. k := 1.
	[k <= tam] whileTrue: [
		c := bs at: k.
		c = 10
			ifTrue: [umaLinha ifTrue: [espaco := true] ifFalse: [quebra := true]]
			ifFalse: [
				(c = 32 or: [c = 9 or: [c = 13 or: [c = 12]]])
					ifTrue: [espaco := true]
					ifFalse: [
						(c = 194 and: [k < tam and: [(bs at: k + 1) = 160]])
							ifTrue: [espaco := true. k := k + 1]
							ifFalse: [
								ws position > 0 ifTrue: [
									quebra
										ifTrue: [ws nextPut: 10]
										ifFalse: [espaco ifTrue: [ws nextPut: 32]]].
								ws nextPut: c.
								espaco := false. quebra := false]]].
		k := k + 1].
	^ws contents! !

!ImperiumHtml class methodsFor: 'busca'!
busca: umSeletor em: umNo
	"ImperiumLista dos elementos descendentes de umNo que casam com o seletor."
	| partes lista |
	partes := self compilaSeletor: umSeletor.
	lista := ImperiumLista new.
	partes isEmpty ifTrue: [^lista].
	umNo todosDo: [:e | (self casa: e partes: partes) ifTrue: [lista add: e]].
	^lista!

primeiro: umSeletor em: umNo
	"O primeiro elemento que casa (ou nil); para no primeiro."
	| partes |
	partes := self compilaSeletor: umSeletor.
	partes isEmpty ifTrue: [^nil].
	umNo todosDo: [:e | (self casa: e partes: partes) ifTrue: [^e]].
	^nil!

compilaSeletor: umSeletor
	^(umSeletor asString substrings collect: [:p | self compoe: p]) asArray!

compoe: umTexto
	"{tag. id. classes. atributos} de um seletor simples: div#id.classe[atr=valor]."
	| s tag id classes atrs k c ini fim |
	s := umTexto.
	tag := nil. id := nil.
	classes := OrderedCollection new. atrs := OrderedCollection new.
	k := 1.
	[k <= s size and: [('#.[' includes: (s at: k)) not]] whileTrue: [k := k + 1].
	k > 1 ifTrue: [tag := (s copyFrom: 1 to: k - 1) asLowercase. tag = '*' ifTrue: [tag := nil]].
	[k <= s size] whileTrue: [
		c := s at: k.
		c = $[
			ifTrue: [
				fim := s indexOf: $] startingAt: k.
				fim = 0 ifTrue: [fim := s size + 1].
				atrs add: (self atributoDoSeletor: (s copyFrom: k + 1 to: fim - 1)).
				k := fim + 1]
			ifFalse: [
				ini := k + 1. k := ini.
				[k <= s size and: [('#.[' includes: (s at: k)) not]] whileTrue: [k := k + 1].
				c = $#
					ifTrue: [id := s copyFrom: ini to: k - 1]
					ifFalse: [classes add: (s copyFrom: ini to: k - 1)]]].
	^{tag. id. classes asArray. atrs asArray}!

atributoDoSeletor: umTexto
	| k v |
	k := umTexto indexOf: $=.
	k = 0 ifTrue: [^{umTexto withBlanksTrimmed asLowercase. nil}].
	v := (umTexto copyFrom: k + 1 to: umTexto size) withBlanksTrimmed.
	(v size >= 2 and: [(v first = $" or: [v first = $']) and: [v last = v first]]) ifTrue: [v := v copyFrom: 2 to: v size - 1].
	^{(umTexto copyFrom: 1 to: k - 1) withBlanksTrimmed asLowercase. v}!

casa: e compound: c
	| tag id classes atrs cs |
	tag := c at: 1. id := c at: 2. classes := c at: 3. atrs := c at: 4.
	(tag notNil and: [e tag ~= tag]) ifTrue: [^false].
	(id notNil and: [(e atributo: 'id') ~= id]) ifTrue: [^false].
	classes isEmpty ifFalse: [
		cs := e classes.
		(classes detect: [:x | (cs includes: x) not] ifNone: [nil]) notNil ifTrue: [^false]].
	atrs do: [:a | | v |
		v := e atributo: (a at: 1).
		v isNil ifTrue: [^false].
		((a at: 2) notNil and: [v ~= (a at: 2)]) ifTrue: [^false]].
	^true!

casa: e partes: partes
	"Descendência: o último seletor casa com e; os anteriores, com ancestrais, da direita para a esquerda."
	| k anc |
	(self casa: e compound: partes last) ifFalse: [^false].
	k := partes size - 1.
	anc := e pai.
	[k >= 1] whileTrue: [
		[anc notNil and: [(self casa: anc compound: (partes at: k)) not]] whileTrue: [anc := anc pai].
		anc isNil ifTrue: [^false].
		anc := anc pai.
		k := k - 1].
	^true! !

!ImperiumHtml class methodsFor: 'tabelas'!
tabelaDe: noTabela
	"ImperiumTabela de um elemento table: colspan e rowspan repetem o valor nas células cobertas; as linhas de cabeçalho (thead ou só th) dão os nomes das colunas."
	| linhas celulas grade h larg nomes dados t cap rot |
	linhas := OrderedCollection new.
	self linhasDe: noTabela cabecalho: false em: linhas.
	celulas := linhas collect: [:par | self celulasDe: par first].
	h := 0.
	[h < linhas size and: [| par cs |
		par := linhas at: h + 1.
		cs := celulas at: h + 1.
		par last or: [cs notEmpty and: [(cs detect: [:x | x tag ~= 'th'] ifNone: [nil]) isNil]]]] whileTrue: [h := h + 1].
	(h = linhas size and: [h > 1]) ifTrue: [h := 1].
	grade := self grade: celulas.
	larg := grade inject: 0 into: [:m :l | m max: l size].
	grade := grade collect: [:l | l size < larg ifTrue: [l , (Array new: larg - l size withAll: '')] ifFalse: [l]].
	nomes := (1 to: larg) collect: [:c | | partes |
		partes := OrderedCollection new.
		1 to: h do: [:r | | v |
			v := (grade at: r) at: c.
			(v isEmpty or: [partes includes: v]) ifFalse: [partes add: v]].
		partes isEmpty ifTrue: ['c' , c printString] ifFalse: [self junta: partes com: ' / ']].
	nomes := self unicos: nomes.
	dados := (grade copyFrom: h + 1 to: grade size) collect: [:l | l asArray].
	t := ImperiumTabela colunas: nomes asArray linhas: dados asArray.
	cap := noTabela elementos detect: [:x | x tag = 'caption'] ifNone: [nil].
	rot := cap ifNil: [noTabela id] ifNotNil: [cap textoLinha].
	(rot notNil and: [rot notEmpty]) ifTrue: [t rotulo: rot].
	t origem: 'html'.
	^t!

linhasDe: umNo cabecalho: emThead em: lista
	"Pares {tr. está no thead}, sem entrar em tabela aninhada."
	umNo filhosDo: [:f |
		f ehElemento ifTrue: [
			f tag = 'tr'
				ifTrue: [lista add: {f. emThead}]
				ifFalse: [
					(#('thead' 'tbody' 'tfoot') includes: f tag)
						ifTrue: [self linhasDe: f cabecalho: f tag = 'thead' em: lista]
						ifFalse: [(#('table' 'td' 'th' 'caption') includes: f tag) ifFalse: [self linhasDe: f cabecalho: emThead em: lista]]]]]!

celulasDe: umTr
	^umTr elementos select: [:c | c tag = 'td' or: [c tag = 'th']]!

grade: celulasPorLinha
	"Array de linhas (Arrays de textos) com colspan e rowspan espalhados."
	| total ocup larguras c cs rs v |
	total := celulasPorLinha size.
	ocup := Dictionary new.
	larguras := Array new: total withAll: 0.
	celulasPorLinha withIndexDo: [:cels :r |
		c := 1.
		cels do: [:cel |
			[ocup includesKey: r @ c] whileTrue: [c := c + 1].
			cs := (self inteiro: (cel atributo: 'colspan') padrao: 1 maximo: 1000) max: 1.
			rs := self inteiro: (cel atributo: 'rowspan') padrao: 1 maximo: 65534.
			rs = 0 ifTrue: [rs := total - r + 1].
			rs := rs min: total - r + 1.
			v := cel textoLinha.
			0 to: rs - 1 do: [:dr |
				0 to: cs - 1 do: [:dc | ocup at: (r + dr) @ (c + dc) put: v].
				larguras at: r + dr put: ((larguras at: r + dr) max: c + cs - 1)].
			c := c + cs]].
	^(1 to: total) collect: [:r | (1 to: (larguras at: r)) collect: [:cc | ocup at: r @ cc ifAbsent: ['']]]!

inteiro: umTexto padrao: d maximo: m
	| digitos |
	umTexto isNil ifTrue: [^d].
	digitos := umTexto select: [:ch | ch isDigit].
	(digitos isEmpty or: [digitos size > 6]) ifTrue: [^digitos isEmpty ifTrue: [d] ifFalse: [m]].
	^digitos asNumber min: m!

unicos: nomes
	"Nomes repetidos ganham ' (2)', ' (3)'..."
	| vistos |
	vistos := Dictionary new.
	^nomes collect: [:nm | | k |
		k := (vistos at: nm ifAbsent: [0]) + 1.
		vistos at: nm put: k.
		k = 1 ifTrue: [nm] ifFalse: [nm , ' (' , k printString , ')']]!

junta: partes com: separador
	| r |
	r := nil.
	partes do: [:p | r := r isNil ifTrue: [p asString] ifFalse: [r , separador , p asString]].
	^r ifNil: ['']! !

!ImperiumHtml class methodsFor: 'formularios'!
formularioDe: noForm base: umaUrl
	| acao metodo nome linhas |
	acao := self resolve: ((noForm atributo: 'action') ifNil: ['']) base: umaUrl.
	metodo := ((noForm atributo: 'method') ifNil: ['get']) asUppercase.
	nome := (noForm atributo: 'name') ifNil: [noForm atributo: 'id'].
	linhas := OrderedCollection new.
	noForm todosDo: [:e | (self campoDe: e) ifNotNil: [:l | linhas add: l]].
	^ImperiumFormulario new setAcao: acao metodo: metodo nome: nome
		campos: ((ImperiumTabela colunas: #('nome' 'tipo' 'valor') linhas: linhas asArray) rotulo: 'campos'; origem: 'html'; yourself)!

campoDe: e
	"{nome. tipo. valor} de um campo, ou nil. Senha preenchida sai como ***."
	| t tipo v opcoes sel |
	t := e tag.
	t = 'input' ifTrue: [
		tipo := ((e atributo: 'type') ifNil: ['text']) asLowercase.
		v := (e atributo: 'value') ifNil: [''].
		(tipo = 'checkbox' or: [tipo = 'radio']) ifTrue: [
			v := (e atributo: 'checked') isNil ifTrue: [''] ifFalse: [(e atributo: 'value') ifNil: ['on']]].
		(tipo = 'password' and: [v notEmpty]) ifTrue: [v := '***'].
		^{self nomeDoCampo: e. tipo. v}].
	t = 'textarea' ifTrue: [^{self nomeDoCampo: e. 'textarea'. e textoLinha}].
	t = 'select' ifTrue: [
		opcoes := OrderedCollection new.
		e todosDo: [:o | o tag = 'option' ifTrue: [opcoes add: o]].
		sel := opcoes select: [:o | (o atributo: 'selected') notNil].
		(sel isEmpty and: [opcoes notEmpty and: [(e atributo: 'multiple') isNil]]) ifTrue: [sel := {opcoes first}].
		v := self junta: (sel collect: [:o | (o atributo: 'value') ifNil: [o textoLinha]]) com: ', '.
		^{self nomeDoCampo: e. 'select (' , opcoes size printString , (opcoes size = 1 ifTrue: [' opção)'] ifFalse: [' opções)']). v}].
	t = 'button' ifTrue: [
		^{self nomeDoCampo: e. 'button ' , ((e atributo: 'type') ifNil: ['submit']). (e atributo: 'value') ifNil: [e textoLinha]}].
	^nil!

nomeDoCampo: e
	^(e atributo: 'name') ifNil: [(e atributo: 'id') ifNil: ['']]! !

!ImperiumHtml class methodsFor: 'urls'!
resolve: href base: base
	"URL absoluta de href em relação a base (RFC 3986, simplificado): esquema, //, /, ?, # e caminho relativo com . e .."
	| h esq resto p aut caminho prefixo dir k |
	href isNil ifTrue: [^base].
	h := href asString withBlanksTrimmed.
	base isNil ifTrue: [^h].
	(self esquema: h) notNil ifTrue: [^h].
	esq := self esquema: base.
	esq isNil ifTrue: [^h].
	resto := base copyFrom: esq size + 2 to: base size.
	(resto beginsWith: '//') ifFalse: [^h].
	p := self primeiroDe: '/?#' em: resto desde: 3.
	aut := resto copyFrom: 3 to: p - 1.
	caminho := resto copyFrom: p to: resto size.
	prefixo := esq , '://' , aut.
	h isEmpty ifTrue: [^prefixo , (self ate: '#' em: caminho)].
	(h beginsWith: '//') ifTrue: [^esq , ':' , h].
	h first = $# ifTrue: [^prefixo , (self ate: '#' em: caminho) , h].
	h first = $? ifTrue: [^prefixo , (self ate: '?#' em: caminho) , h].
	h first = $/ ifTrue: [^prefixo , (self tiraPontos: h)].
	dir := self ate: '?#' em: caminho.
	k := dir lastIndexOf: $/.
	dir := k = 0 ifTrue: ['/'] ifFalse: [dir copyFrom: 1 to: k].
	^prefixo , (self tiraPontos: dir , h)!

esquema: umTexto
	"Esquema em minúsculas (http, file, mailto...) ou nil. Uma letra só não conta (C:\ é disco)."
	| k |
	k := umTexto indexOf: $:.
	k < 3 ifTrue: [^nil].
	umTexto first isLetter ifFalse: [^nil].
	2 to: k - 1 do: [:x | | ch |
		ch := umTexto at: x.
		(ch isLetter or: [ch isDigit or: ['+-.' includes: ch]]) ifFalse: [^nil]].
	^(umTexto copyFrom: 1 to: k - 1) asLowercase!

primeiroDe: caracteres em: umTexto desde: ini
	ini to: umTexto size do: [:x | (caracteres includes: (umTexto at: x)) ifTrue: [^x]].
	^umTexto size + 1!

ate: caracteres em: umTexto
	^umTexto copyFrom: 1 to: (self primeiroDe: caracteres em: umTexto desde: 1) - 1!

tiraPontos: umTexto
	"Tira os segmentos . e .. do caminho (antes de ? e #)."
	| p cam sufixo segs ini saida |
	p := self primeiroDe: '?#' em: umTexto desde: 1.
	cam := umTexto copyFrom: 1 to: p - 1.
	sufixo := umTexto copyFrom: p to: umTexto size.
	segs := OrderedCollection new.
	ini := 1.
	1 to: cam size do: [:x | (cam at: x) = $/ ifTrue: [segs add: (cam copyFrom: ini to: x - 1). ini := x + 1]].
	segs add: (cam copyFrom: ini to: cam size).
	saida := OrderedCollection new.
	segs withIndexDo: [:sg :x |
		sg = '.'
			ifTrue: [x = segs size ifTrue: [saida add: '']]
			ifFalse: [
				sg = '..'
					ifTrue: [saida size > 1 ifTrue: [saida removeLast]. x = segs size ifTrue: [saida add: '']]
					ifFalse: [saida add: sg]]].
	^(self junta: saida com: '/') , sufixo! !

!ImperiumHtml class methodsFor: 'escrita'!
textoDoValor: v
	v isNil ifTrue: [^''].
	v isString ifTrue: [^v].
	^v printString!

poe: v em: ws
	"Escreve o valor em bytes UTF-8, com & < > e aspas escapados."
	self escapaBytes: (ImperiumTexto bytesDe: (self textoDoValor: v)) em: ws!

escapaBytes: bs em: ws
	bs do: [:c |
		c = 38 ifTrue: [ws nextPutAll: '&amp;' asByteArray] ifFalse: [
		c = 60 ifTrue: [ws nextPutAll: '&lt;' asByteArray] ifFalse: [
		c = 62 ifTrue: [ws nextPutAll: '&gt;' asByteArray] ifFalse: [
		c = 34 ifTrue: [ws nextPutAll: '&quot;' asByteArray] ifFalse: [
		ws nextPut: c]]]]]!

cru: umTexto em: ws
	ws nextPutAll: (ImperiumTexto bytesDe: umTexto)!

fragmento: umBloco
	"Roda umBloco com um stream de bytes e devolve o texto (UTF-8 decodificado)."
	| ws |
	ws := WriteStream on: (ByteArray new: 1024).
	umBloco value: ws.
	^ImperiumTexto deBytes: ws contents!

escapar: umTexto
	"Texto com & < > e aspas escapados, pronto para ir no HTML."
	^self fragmento: [:ws | self poe: umTexto em: ws]!

tabela: umaTabela
	"<table> de uma ImperiumTabela (colunas viram th; rótulo vira caption) ou de uma coleção de linhas."
	| cols linhas lf |
	lf := String with: Character lf.
	(umaTabela respondsTo: #colunas)
		ifTrue: [cols := umaTabela colunas. linhas := umaTabela linhas]
		ifFalse: [cols := nil. linhas := umaTabela].
	^self fragmento: [:ws |
		self cru: '<table>' , lf em: ws.
		((umaTabela respondsTo: #rotulo) and: [umaTabela rotulo notNil]) ifTrue: [
			self cru: '<caption>' em: ws. self poe: umaTabela rotulo em: ws. self cru: '</caption>' , lf em: ws].
		cols ifNotNil: [
			self cru: '<thead><tr>' em: ws.
			cols do: [:c | self cru: '<th>' em: ws. self poe: c em: ws. self cru: '</th>' em: ws].
			self cru: '</tr></thead>' , lf em: ws].
		self cru: '<tbody>' , lf em: ws.
		linhas do: [:l |
			self cru: '<tr>' em: ws.
			l do: [:v | self cru: '<td>' em: ws. self poe: v em: ws. self cru: '</td>' em: ws].
			self cru: '</tr>' , lf em: ws].
		self cru: '</tbody>' , lf , '</table>' , lf em: ws]!

lista: umaColecao
	^self lista: umaColecao tag: 'ul'!

listaNumerada: umaColecao
	^self lista: umaColecao tag: 'ol'!

lista: umaColecao tag: umaTag
	| lf |
	lf := String with: Character lf.
	^self fragmento: [:ws |
		self cru: '<' , umaTag , '>' , lf em: ws.
		umaColecao do: [:x | self cru: '<li>' em: ws. self poe: x em: ws. self cru: '</li>' , lf em: ws].
		self cru: '</' , umaTag , '>' , lf em: ws]!

paragrafo: umTexto
	^self fragmento: [:ws | self cru: '<p>' em: ws. self poe: umTexto em: ws. self cru: '</p>' , (String with: Character lf) em: ws]!

titulo: umTexto nivel: k
	| t |
	t := 'h' , ((k max: 1) min: 6) printString.
	^self fragmento: [:ws | self cru: '<' , t , '>' em: ws. self poe: umTexto em: ws. self cru: '</' , t , '>' , (String with: Character lf) em: ws]!

link: umTexto url: umaUrl
	^self fragmento: [:ws | self cru: '<a href="' em: ws. self poe: umaUrl em: ws. self cru: '">' em: ws. self poe: umTexto em: ws. self cru: '</a>' em: ws]!

pagina: umTitulo corpo: fragmentos
	"Documento HTML completo em UTF-8 (meta charset, lang pt-BR, título em h1). fragmentos: um texto já em HTML ou uma coleção deles."
	| lf partes |
	lf := String with: Character lf.
	partes := fragmentos isString ifTrue: [{fragmentos}] ifFalse: [fragmentos].
	^self fragmento: [:ws |
		self cru: '<!!DOCTYPE html>' , lf , '<html lang="pt-BR">' , lf , '<head>' , lf , '<meta charset="utf-8">' , lf , '<title>' em: ws.
		self poe: umTitulo em: ws.
		self cru: '</title>' , lf , '<style>body{font-family:sans-serif}table{border-collapse:collapse}th,td{border:1px solid #999;padding:2px 6px}</style>' , lf , '</head>' , lf , '<body>' , lf , '<h1>' em: ws.
		self poe: umTitulo em: ws.
		self cru: '</h1>' , lf em: ws.
		partes do: [:f | self cru: f asString em: ws].
		self cru: lf , '</body>' , lf , '</html>' , lf em: ws]!

gravar: umHtml em: umCaminho
	"Grava em UTF-8 sem BOM. Nunca grava por cima (ImperiumArquivo gravar:). Devolve o ImperiumArquivo."
	| a |
	a := ImperiumArquivo em: umCaminho.
	a gravar: umHtml.
	^ImperiumArquivo em: umCaminho!

escreveNo: umNo
	^self fragmento: [:ws | self serializa: umNo em: ws]!

serializa: umNo em: ws
	| t |
	umNo ehTexto ifTrue: [
		(umNo pai notNil and: [#('script' 'style') includes: umNo pai tag])
			ifTrue: [ws nextPutAll: umNo bytes]
			ifFalse: [self escapaBytes: umNo bytes em: ws].
		^self].
	t := umNo tag.
	t = '#documento' ifTrue: [umNo filhosDo: [:f | self serializa: f em: ws]. ^self].
	self cru: '<' , t em: ws.
	umNo atributos ifNotNil: [:a | a keysAndValuesDo: [:k :v |
		self cru: ' ' , k , '="' em: ws. self poe: v em: ws. self cru: '"' em: ws]].
	self cru: '>' em: ws.
	(self vazios includes: t) ifTrue: [^self].
	umNo filhosDo: [:f | self serializa: f em: ws].
	self cru: '</' , t , '>' em: ws! !

"======================== ImperiumHtml: analisador (instância) ========================"!

!ImperiumHtml methodsFor: 'analise'!
analisa: umByteArray
	"Árvore de ImperiumHtmlNo a partir de bytes UTF-8. Nunca falha: o que não entende vira texto ou é ignorado."
	b := umByteArray. n := b size. i := 1.
	raiz := ImperiumHtmlNo tag: '#documento' atributos: nil.
	pilha := OrderedCollection with: raiz.
	[i <= n] whileTrue: [self passo].
	^raiz!

topo
	^pilha last!

decodifica: ini ate: fim
	"Bytes de ini a fim com as entidades decodificadas. O próximo & do documento fica guardado (amp): sem isso,
	 cada nó de texto sem & procuraria até o fim do documento (1 MB levava 6 s; assim, uma fração disso)."
	fim < ini ifTrue: [^ByteArray new].
	(amp notNil and: [amp >= ini]) ifFalse: [
		amp := ByteArray indexOfByte: 38 inBytes: b startingAt: ini.
		amp = 0 ifTrue: [amp := n + 1]].
	amp > fim ifTrue: [^b copyFrom: ini to: fim].
	^ImperiumHtml decodifica: b de: ini ate: fim!

passo
	| j c |
	j := ByteArray indexOfByte: 60 inBytes: b startingAt: i.
	j = 0 ifTrue: [self texto: i ate: n. i := n + 1. ^self].
	j > i ifTrue: [self texto: i ate: j - 1].
	i := j.
	j = n ifTrue: [self texto: j ate: j. i := n + 1. ^self].
	c := b at: j + 1.
	c = 33 ifTrue: [^self declaracao].
	c = 47 ifTrue: [^self fimDeTag].
	c = 63 ifTrue: [^self pulaAte: 62].
	(self ehLetra: c) ifTrue: [^self inicioDeTag].
	self texto: j ate: j.
	i := j + 1!

ehLetra: c
	^(c between: 65 and: 90) or: [c between: 97 and: 122]!

ehEspaco: c
	^c = 32 or: [c = 10 or: [c = 9 or: [c = 13 or: [c = 12]]]]!

ehNome: c
	^c > 32 and: [c ~= 47 and: [c ~= 62]]!

pulaAte: umByte
	| k |
	k := i > n ifTrue: [0] ifFalse: [ByteArray indexOfByte: umByte inBytes: b startingAt: i].
	i := k = 0 ifTrue: [n + 1] ifFalse: [k + 1]!

declaracao
	"Comentário (até -->; sem fim, vai até o fim do texto) ou declaração (DOCTYPE, CDATA): nada entra na árvore."
	| k fim |
	(i + 3 <= n and: [(b at: i + 2) = 45 and: [(b at: i + 3) = 45]]) ifFalse: [^self pulaAte: 62].
	k := i + 4.
	fim := 0.
	[fim = 0 and: [k <= n]] whileTrue: [
		k := ByteArray indexOfByte: 62 inBytes: b startingAt: k.
		k = 0
			ifTrue: [k := n + 1]
			ifFalse: [
				(k >= (i + 6) and: [(b at: k - 1) = 45 and: [(b at: k - 2) = 45]])
					ifTrue: [fim := k]
					ifFalse: [k := k + 1]]].
	i := fim = 0 ifTrue: [n + 1] ifFalse: [fim + 1]!

fimDeTag
	| k nome |
	k := i + 2.
	[k <= n and: [self ehNome: (b at: k)]] whileTrue: [k := k + 1].
	nome := (b copyFrom: i + 2 to: k - 1) asString asLowercase.
	i := k.
	self pulaAte: 62.
	nome isEmpty ifFalse: [self fechaTag: nome]!

inicioDeTag
	| k nome atrs autoFecha c ini nomeA valor q e |
	k := i + 1.
	[k <= n and: [self ehNome: (b at: k)]] whileTrue: [k := k + 1].
	nome := (b copyFrom: i + 1 to: k - 1) asString asLowercase.
	atrs := nil. autoFecha := false.
	[k <= n and: [(c := b at: k) ~= 62]] whileTrue: [
		(self ehEspaco: c)
			ifTrue: [k := k + 1]
			ifFalse: [
				c = 47
					ifTrue: [(k < n and: [(b at: k + 1) = 62]) ifTrue: [autoFecha := true]. k := k + 1]
					ifFalse: [
						ini := k.
						[k <= n and: [(c := b at: k) ~= 61 and: [c ~= 62 and: [c ~= 47 and: [(self ehEspaco: c) not]]]]] whileTrue: [k := k + 1].
						k = ini ifTrue: [k := k + 1].
						nomeA := (b copyFrom: ini to: k - 1) asString asLowercase.
						[k <= n and: [self ehEspaco: (b at: k)]] whileTrue: [k := k + 1].
						valor := nil.
						(k <= n and: [(b at: k) = 61 and: [nomeA ~= '=']]) ifTrue: [
							k := k + 1.
							[k <= n and: [self ehEspaco: (b at: k)]] whileTrue: [k := k + 1].
							(k <= n and: [(q := b at: k) = 34 or: [q = 39]])
								ifTrue: [
									e := k + 1 > n ifTrue: [0] ifFalse: [ByteArray indexOfByte: q inBytes: b startingAt: k + 1].
									e = 0 ifTrue: [e := n + 1].
									valor := self decodifica: k + 1 ate: e - 1.
									k := e + 1]
								ifFalse: [
									ini := k.
									[k <= n and: [(c := b at: k) ~= 62 and: [(self ehEspaco: c) not]]] whileTrue: [k := k + 1].
									valor := self decodifica: ini ate: k - 1]].
						(nomeA isEmpty or: [nomeA = '=']) ifFalse: [
							atrs ifNil: [atrs := OrderedDictionary new].
							(atrs includesKey: nomeA) ifFalse: [
								atrs at: nomeA put: (valor ifNil: [''] ifNotNil: [ImperiumTexto deBytes: valor])]]]]].
	i := k + 1.
	self abre: nome atributos: atrs autoFecha: autoFecha!

abre: nome atributos: atrs autoFecha: autoFecha
	| no |
	self fechaImplicitosPara: nome.
	no := ImperiumHtmlNo tag: nome atributos: atrs.
	self topo adiciona: no.
	(ImperiumHtml cru includes: nome) ifTrue: [^self conteudoCru: no].
	(ImperiumHtml vazios includes: nome) ifTrue: [^self].
	(autoFecha and: [#('path' 'circle' 'rect' 'line' 'polyline' 'polygon' 'ellipse' 'use' 'stop' 'image') includes: nome]) ifTrue: [^self].
	pilha addLast: no!

fechaImplicitosPara: nome
	"Regras de fechamento implícito do HTML (p, li, dd/dt, a, option, partes de tabela) e tr implícito para td solto."
	| tr |
	(pilha size > 1 and: [self topo tag = 'head']) ifTrue: [
		(#('title' 'meta' 'link' 'style' 'script' 'base' 'noscript' 'template') includes: nome) ifFalse: [pilha removeLast]].
	(ImperiumHtml fechaP includes: nome) ifTrue: [self fecha: #('p') limites: #('td' 'th' 'table' 'caption' 'button' 'template' 'object')].
	nome = 'li' ifTrue: [self fecha: #('li') limites: #('ul' 'ol' 'menu' 'td' 'th' 'table')].
	(nome = 'dd' or: [nome = 'dt']) ifTrue: [self fecha: #('dd' 'dt') limites: #('dl' 'td' 'th' 'table')].
	nome = 'a' ifTrue: [self fecha: #('a') limites: #('td' 'th' 'table')].
	nome = 'option' ifTrue: [self fecha: #('option') limites: #('select' 'datalist' 'optgroup')].
	nome = 'optgroup' ifTrue: [self fecha: #('optgroup' 'option') limites: #('select')].
	(#('thead' 'tbody' 'tfoot') includes: nome) ifTrue: [self fecha: #('thead' 'tbody' 'tfoot' 'caption') limites: #('table')].
	nome = 'tr' ifTrue: [self fecha: #('tr' 'caption') limites: #('table' 'thead' 'tbody' 'tfoot')].
	(nome = 'td' or: [nome = 'th']) ifTrue: [
		self fecha: #('td' 'th') limites: #('tr' 'table').
		(#('table' 'thead' 'tbody' 'tfoot') includes: self topo tag) ifTrue: [
			tr := ImperiumHtmlNo tag: 'tr' atributos: nil.
			self topo adiciona: tr.
			pilha addLast: tr]]!

fecha: nomes limites: limites
	"Procura, do topo para baixo, um dos nomes; para num limite. Achou: fecha tudo até ele (inclusive)."
	| k t |
	k := pilha size.
	[k > 1] whileTrue: [
		t := (pilha at: k) tag.
		(nomes includes: t) ifTrue: [[pilha size >= k] whileTrue: [pilha removeLast]. ^true].
		(limites includes: t) ifTrue: [^false].
		k := k - 1].
	^false!

fechaTag: nome
	"Marca de fim. </html> e </body> são ignoradas (o que vier depois continua no corpo); </br> vale como <br>; fim sem início é ignorado."
	(nome = 'html' or: [nome = 'body']) ifTrue: [^self].
	nome = 'br' ifTrue: [^self abre: 'br' atributos: nil autoFecha: true].
	(ImperiumHtml vazios includes: nome) ifTrue: [^self].
	self fecha: {nome} limites: (self limitesDoFim: nome)!

limitesDoFim: nome
	(#('td' 'th' 'tr' 'thead' 'tbody' 'tfoot' 'caption') includes: nome) ifTrue: [^#('table')].
	nome = 'table' ifTrue: [^#()].
	nome = 'li' ifTrue: [^#('ul' 'ol' 'td' 'th' 'table')].
	^#('td' 'th' 'table' 'caption')!

conteudoCru: no
	"Conteúdo de script, style, title, textarea... até a marca de fim (maiúsculas ou minúsculas); title e textarea têm entidades decodificadas."
	| nome m k fim c |
	nome := no tag.
	m := nome size.
	k := i.
	fim := 0.
	[fim = 0 and: [k <= n]] whileTrue: [
		k := ByteArray indexOfByte: 60 inBytes: b startingAt: k.
		k = 0
			ifTrue: [k := n + 1]
			ifFalse: [
				((k + 2 + m) <= n and: [(b at: k + 1) = 47 and: [(self casaNome: nome em: k + 2) and: [
						c := b at: k + 2 + m. (self ehEspaco: c) or: [c = 62 or: [c = 47]]]]])
					ifTrue: [fim := k]
					ifFalse: [k := k + 1]]].
	fim = 0 ifTrue: [fim := n + 1].
	fim > i ifTrue: [
		no adiciona: (ImperiumHtmlNo texto: ((#('title' 'textarea') includes: nome)
			ifTrue: [self decodifica: i ate: fim - 1]
			ifFalse: [b copyFrom: i to: fim - 1]))].
	i := fim.
	i <= n ifTrue: [self pulaAte: 62]!

casaNome: nome em: k
	1 to: nome size do: [:x | | c |
		c := b at: k + x - 1.
		(c between: 65 and: 90) ifTrue: [c := c + 32].
		c = (nome at: x) asciiValue ifFalse: [^false]].
	^true!

texto: ini ate: fim
	"Nó de texto (junta com o anterior se for texto). Texto que não é só espaço dentro do head fecha o head."
	| bs t ultimo |
	bs := self decodifica: ini ate: fim.
	t := self topo.
	(t tag = 'head' and: [pilha size > 1 and: [(bs detect: [:c | (self ehEspaco: c) not] ifNone: [nil]) notNil]]) ifTrue: [
		pilha removeLast.
		t := self topo].
	ultimo := t ultimoFilho.
	(ultimo notNil and: [ultimo ehTexto])
		ifTrue: [ultimo acrescenta: bs]
		ifFalse: [t adiciona: (ImperiumHtmlNo texto: bs)]! !

"======================== ImperiumPagina ========================"!

!ImperiumPagina methodsFor: 'initialization'!
setUrl: umaUrl bytes: umByteArray raiz: umNo
	url := umaUrl. bytes := umByteArray. raiz := umNo. tempoEsgotado := false! !

!ImperiumPagina methodsFor: 'acesso'!
url
	^url!

origem
	"texto, arquivo, http ou edge"
	^origem!

origem: umTexto
	origem := umTexto!

codigo
	^codigo!

codigo: n
	codigo := n!

duracaoMs
	^duracaoMs!

duracaoMs: n
	duracaoMs := n!

erro
	^erro!

erro: umTexto
	erro := umTexto!

tempoEsgotado
	^tempoEsgotado!

tempoEsgotado: umBooleano
	tempoEsgotado := umBooleano!

raiz
	^raiz!

bytes
	^bytes!

tamanho
	^bytes size!

ok
	^erro isNil and: [tempoEsgotado not and: [codigo isNil or: [codigo < 400]]]!

html
	"O HTML inteiro (é o despejo: só quando precisar)."
	^ImperiumTexto deBytes: bytes!

base
	"URL base dos links: <base href> resolvido contra a url da página, ou a própria url."
	| bn |
	bn := raiz primeiro: 'base[href]'.
	^bn ifNil: [url] ifNotNil: [ImperiumHtml resolve: (bn atributo: 'href') base: url]! !

!ImperiumPagina methodsFor: 'texto'!
titulo
	^(raiz primeiro: 'title') ifNil: [''] ifNotNil: [:t | t textoLinha]!

texto
	"Texto visível inteiro (despejo: prefira texto: n, primeiras:, contendo:)."
	^cacheTexto ifNil: [cacheTexto := ImperiumHtml textoDe: raiz]!

texto: n
	^ImperiumTexto corta: self texto em: n!

linhas
	^ImperiumLista withAll: (ImperiumTexto linhasDeTexto: self texto)!

primeiras: n
	| ls |
	ls := ImperiumTexto linhasDeTexto: self texto.
	^ImperiumLista withAll: (ls first: (n min: ls size))!

contendo: umTermo
	"Linhas do texto visível que contêm o termo (sem diferenciar maiúsculas)."
	^ImperiumLista withAll: ((ImperiumTexto linhasDeTexto: self texto) select: [:l | l includesSubstring: umTermo asString caseSensitive: false])! !

!ImperiumPagina methodsFor: 'links'!
links
	"ImperiumTabela texto/url com as URLs absolutas (a e area com href)."
	| bu linhas |
	cacheLinks ifNotNil: [^cacheLinks].
	bu := self base.
	linhas := OrderedCollection new.
	raiz todosDo: [:e |
		((e tag = 'a' or: [e tag = 'area']) and: [(e atributo: 'href') notNil]) ifTrue: [
			linhas add: {self textoDoLink: e. ImperiumHtml resolve: (e atributo: 'href') base: bu}]].
	cacheLinks := (ImperiumTabela colunas: #('texto' 'url') linhas: linhas asArray) rotulo: 'links'; origem: 'html'; yourself.
	^cacheLinks!

textoDoLink: e
	| t img |
	t := e textoLinha.
	t isEmpty ifFalse: [^t].
	img := e primeiro: 'img[alt]'.
	img ifNotNil: [^img atributo: 'alt'].
	^(e atributo: 'title') ifNil: ['']!

links: umFiltro
	"Links cujo texto ou url contém o filtro (sem diferenciar maiúsculas)."
	| f |
	f := umFiltro asString.
	^(ImperiumTabela colunas: #('texto' 'url') linhas: (self links linhas select: [:l |
		((l at: 1) includesSubstring: f caseSensitive: false) or: [(l at: 2) includesSubstring: f caseSensitive: false]]))
		rotulo: 'links com ' , f; origem: 'html'; yourself!

urls
	"URLs distintas, na ordem em que aparecem."
	| vistas lista |
	vistas := Set new.
	lista := ImperiumLista new.
	self links linhas do: [:l | (vistas includes: (l at: 2)) ifFalse: [vistas add: (l at: 2). lista add: (l at: 2)]].
	^lista! !

!ImperiumPagina methodsFor: 'estrutura'!
tabelas
	"ImperiumLista de ImperiumTabela, uma por <table> (as aninhadas também, cada uma por si)."
	^cacheTabelas ifNil: [cacheTabelas := ImperiumLista withAll: ((ImperiumHtml busca: 'table' em: raiz) collect: [:t | ImperiumHtml tabelaDe: t])]!

tabela: k
	^self tabelas at: k!

formularios
	| bu |
	bu := self base.
	^ImperiumLista withAll: ((ImperiumHtml busca: 'form' em: raiz) collect: [:f | ImperiumHtml formularioDe: f base: bu])!

busca: umSeletor
	^ImperiumHtml busca: umSeletor em: raiz!

primeiro: umSeletor
	^ImperiumHtml primeiro: umSeletor em: raiz! !

!ImperiumPagina methodsFor: 'navegador'!
foto: umCaminho
	"PNG da página pelo Edge sem janela. Página sem url (lida de texto) vai antes para um .html temporário."
	^ImperiumNavegador new foto: self urlParaNavegador em: umCaminho!

pdf: umCaminho
	^ImperiumNavegador new pdf: self urlParaNavegador em: umCaminho!

urlParaNavegador
	| cam |
	(url notNil and: [(url beginsWith: 'http') or: [url beginsWith: 'file:']]) ifTrue: [^url].
	cam := ImperiumNavegador pastaTemporaria , '\pagina_' , Time millisecondClockValue printString , '.html'.
	(ImperiumArquivo em: cam) gravar: bytes.
	^ImperiumNavegador urlDe: cam! !

!ImperiumPagina methodsFor: 'printing'!
resumo
	^self printString!

printOn: aStream
	| nf |
	aStream nextPutAll: 'ImperiumPagina '.
	erro notNil ifTrue: [
		aStream nextPutAll: 'ERRO: '; nextPutAll: erro; nextPutAll: ' ('; nextPutAll: (origem ifNil: ['texto']).
		url ifNotNil: [aStream space; nextPutAll: (ImperiumTexto corta: url em: 100)].
		duracaoMs ifNotNil: [aStream nextPutAll: ', '; nextPutAll: (ImperiumTexto duracao: duracaoMs)].
		aStream nextPut: $).
		^self].
	aStream print: (ImperiumTexto corta: self titulo em: 60); nextPutAll: ' ('; nextPutAll: (origem ifNil: ['texto']).
	codigo ifNotNil: [aStream space; print: codigo].
	aStream nextPutAll: '): '; nextPutAll: (ImperiumTexto tamanhoLegivel: bytes size).
	aStream nextPutAll: ', '; nextPutAll: (ImperiumTexto conta: self links size de: 'link').
	aStream nextPutAll: ', '; nextPutAll: (ImperiumTexto conta: self tabelas size de: 'tabela').
	nf := (ImperiumHtml busca: 'form' em: raiz) size.
	nf > 0 ifTrue: [aStream nextPutAll: ', '; nextPutAll: (ImperiumTexto conta: nf de: 'formulário' plural: 'formulários')].
	duracaoMs ifNotNil: [aStream nextPutAll: ', '; nextPutAll: (ImperiumTexto duracao: duracaoMs)]!

comoJson
	^OrderedDictionary new
		at: 'url' put: url; at: 'origem' put: origem; at: 'codigo' put: codigo; at: 'erro' put: erro;
		at: 'titulo' put: (erro ifNil: [self titulo]); at: 'bytes' put: bytes size;
		at: 'links' put: self links size; at: 'tabelas' put: self tabelas size; at: 'duracaoMs' put: duracaoMs;
		yourself! !

"======================== ImperiumFormulario ========================"!

!ImperiumFormulario methodsFor: 'initialization'!
setAcao: umaUrl metodo: umMetodo nome: umNome campos: umaTabela
	acao := umaUrl. metodo := umMetodo. nome := umNome. campos := umaTabela! !

!ImperiumFormulario methodsFor: 'acesso'!
acao
	^acao!

metodo
	^metodo!

nome
	^nome!

campos
	"ImperiumTabela nome/tipo/valor (senha preenchida = ***)."
	^campos!

nomes
	^ImperiumLista withAll: ((campos linhas collect: [:l | l at: 1]) reject: [:x | x isEmpty])!

valores
	"OrderedDictionary nome -> valor (os campos sem nome ficam de fora)."
	| d |
	d := OrderedDictionary new.
	campos linhas do: [:l | (l at: 1) isEmpty ifFalse: [d at: (l at: 1) put: (l at: 3)]].
	^d! !

!ImperiumFormulario methodsFor: 'printing'!
printOn: aStream
	| ns |
	aStream nextPutAll: 'ImperiumFormulario '; nextPutAll: metodo; space; nextPutAll: (ImperiumTexto corta: (acao ifNil: ['?']) em: 100).
	nome ifNotNil: [aStream nextPutAll: ' ('; nextPutAll: nome; nextPut: $)].
	ns := self nomes.
	aStream nextPutAll: ': '; nextPutAll: (ImperiumTexto conta: campos size de: 'campo').
	ns isEmpty ifFalse: [aStream nextPutAll: ' ('; nextPutAll: (ImperiumTexto corta: (ImperiumHtml junta: (ns first: (ns size min: 8)) com: ', ') em: 120); nextPut: $)]! !

"======================== ImperiumNavegador ========================"!

!ImperiumNavegador class methodsFor: 'criacao'!
new
	^super new iniciaPadroes!

abrir: umaUrl
	"ImperiumPagina com o DOM depois do JavaScript (Edge sem janela). umaUrl: http, https, file ou caminho do disco."
	^self new abrir: umaUrl!

foto: umaUrl em: umCaminho
	^self new foto: umaUrl em: umCaminho!

pdf: umaUrl em: umCaminho
	^self new pdf: umaUrl em: umCaminho! !

!ImperiumNavegador class methodsFor: 'ambiente'!
pasta
	"Pasta de trabalho (perfil e temporários)."
	^Pasta ifNil: [Pasta := (ImperiumWin32 variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_W']!

pasta: umCaminho
	Pasta := umCaminho!

perfil
	^self pasta , '\perfil'!

pastaTemporaria
	| p |
	p := self pasta , '\tmp'.
	p asDirectoryEntry assureExistence.
	^p!

executavel
	^Executavel ifNil: [Executavel := self procuraEdge]!

executavel: umCaminho
	"Troca o msedge.exe (nil volta a procurar nas pastas padrão)."
	Executavel := umCaminho!

procuraEdge
	| sufixo |
	sufixo := '\Microsoft\Edge\Application\msedge.exe'.
	#('ProgramFiles(x86)' 'ProgramFiles' 'LOCALAPPDATA') do: [:v | | raizV cam |
		raizV := [ImperiumWin32 variavel: v] on: Error do: [:e | e return: nil].
		(raizV notNil and: [raizV notEmpty]) ifTrue: [
			cam := raizV , sufixo.
			([cam asFileEntry exists] on: Error do: [:e | e return: false]) ifTrue: [^cam]]].
	^nil!

disponivel
	^self executavel notNil!

trava
	"Um Edge por vez no mesmo perfil."
	^Trava ifNil: [Trava := Semaphore forMutualExclusion]!

urlDe: umTexto
	"Caminho do disco (C:\... ou \\servidor\...) vira file:///; o resto fica como está."
	| s |
	s := umTexto asString.
	(s size >= 3 and: [(s at: 2) = $: and: [(s at: 3) = $\ or: [(s at: 3) = $/]]]) ifTrue: [^self urlDeArquivo: s].
	(s beginsWith: '\\') ifTrue: [^self urlDeArquivo: s].
	^s!

urlDeArquivo: umCaminho
	"file:/// com os bytes UTF-8 fora do conjunto seguro em %XX (espaço, acento)."
	| bs ws unc hx |
	unc := umCaminho beginsWith: '\\'.
	bs := ImperiumTexto bytesDe: (umCaminho copyReplaceAll: '\' with: '/').
	ws := WriteStream on: String new.
	ws nextPutAll: (unc ifTrue: ['file:'] ifFalse: ['file:///']).
	bs do: [:c |
		((self ehAlfanumerico: c) or: [#(47 58 45 46 95 126) includes: c])
			ifTrue: [ws nextPut: (Character codePoint: c)]
			ifFalse: [
				hx := c printStringBase: 16.
				ws nextPut: $%; nextPutAll: (hx size = 1 ifTrue: ['0' , hx] ifFalse: [hx])]].
	^ws contents!

ehAlfanumerico: c
	^(c between: 48 and: 57) or: [(c between: 65 and: 90) or: [c between: 97 and: 122]]!

processosDoPerfil
	"Pids dos msedge.exe que usam o perfil do Imperium (para conferir que nada sobrou). Usa o PowerShell (~0,3 s)."
	| r |
	r := ImperiumPowerShell rodar: 'Get-CimInstance Win32_Process -Filter "Name=''msedge.exe''" | Where-Object { $_.CommandLine -like ''*' , self perfil , '*'' } | ForEach-Object { $_.ProcessId }'.
	^ImperiumLista withAll: (r linhas reject: [:l | l withBlanksTrimmed isEmpty])! !

!ImperiumNavegador methodsFor: 'initialization'!
iniciaPadroes
	limite := 30. espera := 2000. largura := 1280. altura := 800! !

!ImperiumNavegador methodsFor: 'opcoes'!
limite
	^limite!

limite: segundos
	"Limite total do Edge (padrão 30 s); estourou, a árvore inteira é encerrada."
	limite := segundos!

espera
	^espera!

espera: ms
	"Tempo virtual para o JavaScript (padrão 2000 ms, --virtual-time-budget)."
	espera := ms!

largura: l altura: a
	largura := l. altura := a!

ultimaSaida
	"ImperiumSaida da última execução do Edge (para diagnóstico)."
	^ultimaSaida! !

!ImperiumNavegador methodsFor: 'execucao'!
argumentosBase
	^{'--headless=new'. '--disable-gpu'. '--no-first-run'. '--no-default-browser-check'. '--disable-extensions'.
	  '--disable-sync'. '--disable-background-networking'. '--disable-component-update'. '--disable-default-apps'.
	  '--mute-audio'. '--user-data-dir=' , self class perfil}!

roda: extras url: umaUrl
	| exe p |
	exe := self class executavel.
	exe isNil ifTrue: [ImperiumErro signal: 'ImperiumNavegador: Microsoft Edge (msedge.exe) não encontrado'].
	self class perfil asDirectoryEntry assureExistence.
	p := ImperiumProcesso programa: exe argumentos: self argumentosBase , extras , {umaUrl}.
	p limite: limite; maximoDeBytes: 64 * 1024 * 1024.
	ultimaSaida := self class trava critical: [p executa].
	^ultimaSaida!

abrir: umaUrl
	| u s pag e t0 |
	t0 := Time millisecondClockValue.
	u := self class urlDe: umaUrl.
	s := self roda: {'--virtual-time-budget=' , espera printString. '--dump-dom'} url: u.
	pag := ImperiumHtml ler: s bytesSaida url: u.
	e := self erroDe: s.
	(e isNil and: [s bytesSaida isEmpty]) ifTrue: [e := 'o Edge não devolveu o DOM'].
	pag origem: 'edge'; duracaoMs: Time millisecondClockValue - t0; tempoEsgotado: s tempoEsgotado; erro: e.
	^pag!

foto: umaUrl em: umCaminho
	"PNG (largura x altura, padrão 1280x800) da página depois do JavaScript. Nunca grava por cima. Devolve o ImperiumArquivo."
	^self gera: {'--screenshot=' , umCaminho. '--window-size=' , largura printString , ',' , altura printString.
		'--hide-scrollbars'. '--virtual-time-budget=' , espera printString} url: umaUrl em: umCaminho tipo: 'PNG'!

pdf: umaUrl em: umCaminho
	"PDF da página (sem cabeçalho e rodapé do navegador). Nunca grava por cima. Devolve o ImperiumArquivo."
	^self gera: {'--print-to-pdf=' , umCaminho. '--no-pdf-header-footer'. '--virtual-time-budget=' , espera printString}
		url: umaUrl em: umCaminho tipo: 'PDF'!

gera: extras url: umaUrl em: umCaminho tipo: umNome
	| a s e |
	(ImperiumArquivo em: umCaminho) existe ifTrue: [
		ImperiumErro signal: 'ImperiumNavegador: ' , umCaminho , ' já existe (nada foi gravado por cima; escolha outro nome)'].
	s := self roda: extras url: (self class urlDe: umaUrl).
	e := self erroDe: s.
	a := ImperiumArquivo em: umCaminho.
	e notNil ifTrue: [ImperiumErro signal: 'ImperiumNavegador: ' , umNome , ' não gerado: ' , e].
	(a existe and: [a tamanho > 0]) ifFalse: [ImperiumErro signal: 'ImperiumNavegador: o Edge não gerou o ' , umNome].
	^a!

erroDe: s
	"Motivo da falha em português, ou nil."
	| e k cod |
	s falha notNil ifTrue: [^'o Edge não iniciou: ' , s falha asString].
	s tempoEsgotado ifTrue: [^'tempo esgotado (limite ' , limite printString , ' s)'].
	e := s erro.
	k := e findString: 'Page load failed'.
	k > 0 ifTrue: [k := e findString: 'net::ERR_' startingAt: k].
	k > 0 ifTrue: [
		cod := (e copyFrom: k to: e size) substrings first.
		^(self traduz: cod) , ' (' , cod , ')'].
	(s codigo notNil and: [s codigo ~= 0]) ifTrue: [^'o Edge saiu com código ' , s codigo printString].
	^nil!

traduz: umCodigo
	(umCodigo includesSubString: 'CONNECTION_REFUSED') ifTrue: [^'conexão recusada'].
	(umCodigo includesSubString: 'NAME_NOT_RESOLVED') ifTrue: [^'nome não resolvido'].
	(umCodigo includesSubString: 'FILE_NOT_FOUND') ifTrue: [^'arquivo não existe'].
	(umCodigo includesSubString: 'TIMED_OUT') ifTrue: [^'tempo de conexão esgotado'].
	(umCodigo includesSubString: 'INTERNET_DISCONNECTED') ifTrue: [^'sem internet'].
	(umCodigo includesSubString: 'ADDRESS_UNREACHABLE') ifTrue: [^'endereço inalcançável'].
	(umCodigo includesSubString: 'CERT') ifTrue: [^'certificado inválido'].
	(umCodigo includesSubString: 'INVALID_URL') ifTrue: [^'URL inválida'].
	(umCodigo includesSubString: 'CONNECTION_RESET') ifTrue: [^'conexão interrompida'].
	^'falha ao carregar a página'! !

!ImperiumNavegador methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'ImperiumNavegador Edge sem janela (limite '; print: limite; nextPutAll: ' s, espera ';
		nextPutAll: (ImperiumTexto milhar: espera); nextPutAll: ' ms, '; print: largura; nextPut: $x; print: altura;
		nextPutAll: (self class disponivel ifTrue: [')'] ifFalse: [', msedge.exe não encontrado)'])! !
