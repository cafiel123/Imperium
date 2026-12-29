'Imperium-Documento-Xml: elemento de XML que se edita e se grava de volta (ImperiumDocXml), com a leitura de texto do Word. Requer a ImperiumXml da família Planilha (nucleo\planilha\Imperium-Planilha-Zip.st). 27/12/2026.'!

ImperiumXml subclass: #ImperiumDocXml
	instanceVariableNames: ''
	classVariableNames: 'Ordens'
	poolDictionaries: ''
	category: 'Imperium-Documento'!

!ImperiumDocXml commentStamp: 'W08 27/Dec/2026' prior: 0!
Elemento do .docx que se altera no lugar e se grava de volta: ImperiumDocXml ler: bytes. Nomes sempre completos ('w:p'). um: 'w:pPr' (o primeiro, ou nil), garante: 'w:pPr' (acha ou cria na posição que o esquema do Word pede), atributo:poe:, tira:, acrescenta:, copia, xml. Texto como o python-docx dá: textoDoRun, textoDoParagrafo, textoDaCelula.!

!ImperiumDocXml class methodsFor: 'criar'!
novo: umNome
	^self new setNome: umNome atributos: #()! !

!ImperiumDocXml class methodsFor: 'criar'!
novo: umNome com: pares
	"pares: {'w:val'. 'center'. 'w:w'. '10'}"
	^self new setNome: umNome atributos: pares asArray! !

!ImperiumDocXml class methodsFor: 'texto'!
branco: c
	"o que o strip() do Python tira"
	| n |
	n := c codePoint.
	n <= 32 ifTrue: [^n = 32 or: [(n between: 9 and: 13) or: [n >= 28]]].
	n < 133 ifTrue: [^false].
	^n = 133 or: [n = 160 or: [n = 5760 or: [(n between: 8192 and: 8202) or: [#(8232 8233 8239 8287 12288) includes: n]]]]! !

!ImperiumDocXml class methodsFor: 'texto'!
apara: t
	| i f |
	i := 1. f := t size.
	[i <= f and: [self branco: (t at: i)]] whileTrue: [i := i + 1].
	[f >= i and: [self branco: (t at: f)]] whileTrue: [f := f - 1].
	^(i = 1 and: [f = t size]) ifTrue: [t] ifFalse: [t copyFrom: i to: f]! !

!ImperiumDocXml class methodsFor: 'texto'!
inteiro: t
	"o número de um atributo, ou nil"
	| x |
	x := t ifNil: [^nil].
	(x notEmpty and: [x allSatisfy: [:c | c isDigit or: [c = $- or: [c = $.]]]]) ifFalse: [^nil].
	^[x asNumber truncated] on: Error do: [:e | e return: nil]! !

!ImperiumDocXml class methodsFor: 'private'!
ordens
	"ordem dos filhos que o esquema do Word pede"
	^Ordens ifNil: [Ordens := Dictionary new
		at: 'w:pPr' put: #('w:pStyle' 'w:keepNext' 'w:keepLines' 'w:pageBreakBefore' 'w:framePr' 'w:widowControl' 'w:numPr' 'w:suppressLineNumbers' 'w:pBdr' 'w:shd' 'w:tabs' 'w:suppressAutoHyphens' 'w:kinsoku' 'w:wordWrap' 'w:overflowPunct' 'w:topLinePunct' 'w:autoSpaceDE' 'w:autoSpaceDN' 'w:bidi' 'w:adjustRightInd' 'w:snapToGrid' 'w:spacing' 'w:ind' 'w:contextualSpacing' 'w:mirrorIndents' 'w:suppressOverlap' 'w:jc' 'w:textDirection' 'w:textAlignment' 'w:textboxTightWrap' 'w:outlineLvl' 'w:divId' 'w:cnfStyle' 'w:rPr' 'w:sectPr' 'w:pPrChange');
		at: 'w:rPr' put: #('w:rStyle' 'w:rFonts' 'w:b' 'w:bCs' 'w:i' 'w:iCs' 'w:caps' 'w:smallCaps' 'w:strike' 'w:dstrike' 'w:outline' 'w:shadow' 'w:emboss' 'w:imprint' 'w:noProof' 'w:snapToGrid' 'w:vanish' 'w:webHidden' 'w:color' 'w:spacing' 'w:w' 'w:kern' 'w:position' 'w:sz' 'w:szCs' 'w:highlight' 'w:u' 'w:effect' 'w:bdr' 'w:shd' 'w:fitText' 'w:vertAlign' 'w:rtl' 'w:cs' 'w:em' 'w:lang' 'w:eastAsianLayout' 'w:specVanish' 'w:oMath');
		at: 'w:tblPr' put: #('w:tblStyle' 'w:tblpPr' 'w:tblOverlap' 'w:bidiVisual' 'w:tblStyleRowBandSize' 'w:tblStyleColBandSize' 'w:tblW' 'w:jc' 'w:tblCellSpacing' 'w:tblInd' 'w:tblBorders' 'w:shd' 'w:tblLayout' 'w:tblCellMar' 'w:tblLook');
		at: 'w:tcPr' put: #('w:cnfStyle' 'w:tcW' 'w:gridSpan' 'w:hMerge' 'w:vMerge' 'w:tcBorders' 'w:shd' 'w:noWrap' 'w:tcMar' 'w:textDirection' 'w:tcFitText' 'w:vAlign' 'w:hideMark');
		at: 'w:textInput' put: #('w:type' 'w:default' 'w:maxLength' 'w:format');
		at: 'w:p' put: #('w:pPr'); at: 'w:r' put: #('w:rPr'); at: 'w:tc' put: #('w:tcPr');
		at: 'w:tr' put: #('w:tblPrEx' 'w:trPr'); at: 'w:tbl' put: #('w:tblPr' 'w:tblGrid');
		yourself]! !

!ImperiumDocXml methodsFor: 'acesso'!
um: umNome
	"o primeiro filho com esse nome completo, ou nil"
	^filhos detect: [:f | f isString not and: [f nomeCompleto = umNome]] ifNone: [nil]! !

!ImperiumDocXml methodsFor: 'acesso'!
varios: umNome
	^filhos select: [:f | f isString not and: [f nomeCompleto = umNome]]! !

!ImperiumDocXml methodsFor: 'acesso'!
cada: umNome faz: umBloco
	"Em qualquer nível abaixo, na ordem do documento: o bloco recebe o pai e o elemento"
	filhos asArray do: [:f | f isString ifFalse: [
		f nomeCompleto = umNome ifTrue: [umBloco value: self value: f].
		f cada: umNome faz: umBloco]]! !

!ImperiumDocXml methodsFor: 'acesso'!
todosOs: umNome
	| l |
	l := OrderedCollection new.
	self cada: umNome faz: [:pai :f | l add: f].
	^l! !

!ImperiumDocXml methodsFor: 'acesso'!
textoDireto
	^self texto! !

!ImperiumDocXml methodsFor: 'editar'!
atributo: umNome poe: valor
	"troca no lugar ou acrescenta no fim"
	1 to: atributos size by: 2 do: [:i | (atributos at: i) = umNome ifTrue: [
		atributos := atributos copy. atributos at: i + 1 put: valor asString. ^self]].
	atributos := atributos , {umNome. valor asString}! !

!ImperiumDocXml methodsFor: 'editar'!
atributos: pares
	1 to: pares size by: 2 do: [:i | self atributo: (pares at: i) poe: (pares at: i + 1)]! !

!ImperiumDocXml methodsFor: 'editar'!
acrescenta: umNo
	filhos size = 0 ifTrue: [filhos := OrderedCollection new].
	filhos add: umNo.
	^umNo! !

!ImperiumDocXml methodsFor: 'editar'!
acrescenta: umNo em: posicao
	filhos size = 0 ifTrue: [filhos := OrderedCollection new].
	filhos add: umNo beforeIndex: posicao.
	^umNo! !

!ImperiumDocXml methodsFor: 'editar'!
tira: umNo
	| i |
	filhos size = 0 ifTrue: [^self].
	i := filhos findFirst: [:f | f == umNo].
	i > 0 ifTrue: [filhos removeAt: i]! !

!ImperiumDocXml methodsFor: 'editar'!
tiraOs: umNome
	filhos size = 0 ifFalse: [filhos := filhos reject: [:f | f isString not and: [f nomeCompleto = umNome]]]! !

!ImperiumDocXml methodsFor: 'editar'!
esvazia
	filhos := #()! !

!ImperiumDocXml methodsFor: 'editar'!
troca: umNo por: varios
	| i |
	i := filhos findFirst: [:f | f == umNo].
	i = 0 ifTrue: [^ImperiumErro signal: 'o elemento não está mais no documento'].
	filhos removeAt: i.
	varios reverseDo: [:n | filhos add: n beforeIndex: i]! !

!ImperiumDocXml methodsFor: 'editar'!
poeTexto: t
	"o texto direto; espaço na ponta pede xml:space, como no Word"
	filhos := OrderedCollection with: t.
	(self class apara: t) size < t size ifTrue: [self atributo: 'xml:space' poe: 'preserve']! !

!ImperiumDocXml methodsFor: 'editar'!
garante: umNome
	"o primeiro filho com esse nome; se não há, cria na ordem do esquema"
	| ordem meu i |
	(self um: umNome) ifNotNil: [:f | ^f].
	ordem := self class ordens at: nome ifAbsent: [#()].
	meu := ordem indexOf: umNome ifAbsent: [^self acrescenta: (self class novo: umNome)].
	i := filhos findFirst: [:f | | o |
		o := f isString ifTrue: [0] ifFalse: [ordem indexOf: f nomeCompleto ifAbsent: [0]].
		o > meu or: [o = 0 and: [f isString not]]].
	^i = 0
		ifTrue: [self acrescenta: (self class novo: umNome)]
		ifFalse: [self acrescenta: (self class novo: umNome) em: i]! !

!ImperiumDocXml methodsFor: 'editar'!
garante: umNome com: pares
	| f |
	f := self garante: umNome.
	f atributos: pares.
	^f! !

!ImperiumDocXml methodsFor: 'editar'!
copia
	"cópia inteira, com os filhos"
	| n |
	n := self class new setNome: nome atributos: atributos copy.
	filhos do: [:f | n acrescenta: (f isString ifTrue: [f] ifFalse: [f copia])].
	^n! !

!ImperiumDocXml methodsFor: 'texto do Word'!
textoDoRun
	"w:t, tabulação, quebra de linha e hífen; quebra de página e de coluna não viram texto"
	filhos size = 0 ifTrue: [^''].
	^self class junta: ((filhos collect: [:f | f isString ifTrue: [''] ifFalse: [f textoNoRun]]) reject: [:t | t isEmpty])! !

!ImperiumDocXml methodsFor: 'texto do Word'!
textoNoRun
	nome = 'w:t' ifTrue: [^self texto].
	(nome = 'w:tab' or: [nome = 'w:ptab']) ifTrue: [^String tab].
	nome = 'w:cr' ifTrue: [^String lfString].
	nome = 'w:noBreakHyphen' ifTrue: [^'-'].
	nome = 'w:br' ifTrue: [ | tipo | tipo := self em: 'w:type'. ^(tipo isNil or: [tipo = 'textWrapping']) ifTrue: [String lfString] ifFalse: ['']].
	^''! !

!ImperiumDocXml methodsFor: 'texto do Word'!
textoDoParagrafo
	^self class junta: ((filhos collect: [:f |
		f isString ifTrue: [''] ifFalse: [
			f nomeCompleto = 'w:r' ifTrue: [f textoDoRun] ifFalse: [
				f nomeCompleto = 'w:hyperlink' ifTrue: [self class junta: ((f varios: 'w:r') collect: [:r | r textoDoRun])] ifFalse: ['']]]])
		reject: [:t | t isEmpty])! !

!ImperiumDocXml methodsFor: 'texto do Word'!
textoDaCelula
	^String streamContents: [:ws |
		(self varios: 'w:p') do: [:p | ws nextPutAll: p textoDoParagrafo] separatedBy: [ws nextPut: Character lf]]! !

!ImperiumDocXml methodsFor: 'texto do Word'!
textoCorrido
	"todo o texto dos runs abaixo, em qualquer nível (controle, inserção, hiperligação)"
	^self class junta: ((self todosOs: 'w:r') collect: [:r | r textoDoRun])! !

!ImperiumDocXml methodsFor: 'gravar'!
em: ws escapa: t atributo: sim
	| ini c s |
	(t includesAnyOf: '&<>"' , String crString , String lfString , String tab) ifFalse: [^ws nextPutAll: t].
	ini := 1.
	1 to: t size do: [:i |
		c := (t at: i) codePoint.
		s := nil.
		c < 63 ifTrue: [
			c = 38 ifTrue: [s := '&amp;'] ifFalse: [c = 60 ifTrue: [s := '&lt;'] ifFalse: [c = 62 ifTrue: [s := '&gt;'] ifFalse: [
			c = 13 ifTrue: [s := '&#13;'] ifFalse: [sim ifTrue: [
				c = 34 ifTrue: [s := '&quot;'] ifFalse: [c = 10 ifTrue: [s := '&#10;'] ifFalse: [c = 9 ifTrue: [s := '&#9;']]]]]]]]].
		s ifNotNil: [
			i > ini ifTrue: [ws nextPutAll: (t copyFrom: ini to: i - 1)].
			ws nextPutAll: s. ini := i + 1]].
	ini <= t size ifTrue: [ws nextPutAll: (t copyFrom: ini to: t size)]! !

!ImperiumDocXml methodsFor: 'gravar'!
gravaEm: ws
	ws nextPut: $<; nextPutAll: nome.
	1 to: atributos size by: 2 do: [:i |
		ws nextPut: Character space; nextPutAll: (atributos at: i); nextPutAll: '="'.
		self em: ws escapa: (atributos at: i + 1) atributo: true.
		ws nextPut: $"].
	filhos size = 0 ifTrue: [^ws nextPutAll: '/>'].
	ws nextPut: $>.
	filhos do: [:f | f isString ifTrue: [self em: ws escapa: f atributo: false] ifFalse: [f gravaEm: ws]].
	ws nextPutAll: '</'; nextPutAll: nome; nextPut: $>! !

!ImperiumDocXml methodsFor: 'gravar'!
xml
	"a parte inteira, com a declaração"
	^String streamContents: [:ws |
		ws nextPutAll: '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'; nextPut: Character lf.
		self gravaEm: ws]! !
