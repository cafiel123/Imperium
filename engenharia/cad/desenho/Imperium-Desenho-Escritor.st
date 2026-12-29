'Imperium-Desenho-Escritor: grava o ImperiumDesenho em DXF R2018 (AC1032), texto puro, e plota as folhas do DWG pelo accoreconsole. 26/12/2026.'!

Object subclass: #ImperiumDesEscritor
	instanceVariableNames: 's desenho proximo ultimo alcas cotas ordem'
	classVariableNames: '' poolDictionaries: '' category: 'Imperium-Cad'!

ImperiumDesEscritor comment: 'Escritor de DXF. c:v: grava um par; inicia:dono: começa uma entidade com alça nova; alca: nome dá a alça fixa de uma tabela, bloco ou objeto. A ordem de gravação é a ordem de desenho (fundo primeiro).'!

Object subclass: #ImperiumDesPlota
	instanceVariableNames: ''
	classVariableNames: '' poolDictionaries: '' category: 'Imperium-Cad'!

ImperiumDesPlota comment: 'Plotagem das folhas em PDF, pela configuração gravada em cada layout (accoreconsole, módulo accore). Classe isolada: o módulo plota pode substituí-la mantendo dwg:folhas:pasta: e une:em:.'!

!ImperiumDesEscritor methodsFor: 'pares'!
c: codigo v: valor
	s nextPutAll: codigo printString; nextPut: Character lf.
	valor isString
		ifTrue: [s nextPutAll: valor]
		ifFalse: [valor isInteger ifTrue: [s nextPutAll: valor printString] ifFalse: [self numero: valor]].
	s nextPut: Character lf!

numero: x
	"até 10 casas; sem expoente nas medidas comuns"
	| f |
	f := x asFloat.
	(f - f) = 0.0 ifFalse: [^ImperiumDesenho erro: 'coordenada inválida: ' , f printString].
	f abs < 1.0e6 ifTrue: [f := (f * 1.0e10) rounded / 1.0e10].
	(f ~= 0.0 and: [f abs < 1.0e-3]) ifTrue: [ | t |
		t := (f abs * 1.0e10) rounded printString.
		^s nextPutAll: (f < 0 ifTrue: ['-0.'] ifFalse: ['0.']); nextPutAll: (String new: 10 - t size withAll: $0); nextPutAll: t].
	s nextPutAll: f printString!

ponto: codigo v: p
	self c: codigo v: p x; c: codigo + 10 v: p y; c: codigo + 20 v: 0.0!

marca: nome
	self c: 100 v: nome!

linha: texto
	"TEXT: acento circunflexo é código de controle no DXF"
	^texto copyReplaceAll: '^' with: '^ '!

mtexto: texto
	^(((texto copyReplaceAll: '\' with: '\\') copyReplaceAll: '{' with: '\{') copyReplaceAll: '}' with: '\}') copyReplaceAll: '^' with: '^ '!

paragrafo: texto
	"em pedaços de 250 caracteres: 3, 3, …, 1"
	| i |
	i := 1.
	[texto size - i >= 250] whileTrue: [self c: 3 v: (texto copyFrom: i to: i + 249). i := i + 250].
	self c: 1 v: (texto copyFrom: i to: texto size)!

nova
	proximo := proximo + 1.
	^proximo - 1!

hex: n
	^n printStringBase: 16!

alca: nome
	^alcas at: nome ifAbsentPut: [self hex: self nova]!

ultimo
	^ultimo!

inicia: tipo dono: h
	ultimo := self hex: self nova.
	self c: 0 v: tipo; c: 5 v: ultimo; c: 330 v: h!

comumDeBloco
	self c: 100 v: 'AcDbEntity'; c: 8 v: '0'; c: 62 v: 0!

objeto: tipo alca: a dono: h
	self c: 0 v: tipo; c: 5 v: a; c: 330 v: h!

blocoDaCota: umaCota
	^cotas at: umaCota! !

!ImperiumDesEscritor methodsFor: 'arquivo'!
escreve: d
	"o DXF em texto"
	| corpo |
	desenho := d. proximo := 1. alcas := Dictionary new. cotas := IdentityDictionary new. ordem := OrderedCollection new.
	s := WriteStream on: (UnicodeString new: 0).
	d espacos do: [:e | e itens do: [:i | (i isKindOf: ImperiumDesCota) ifTrue: [ordem add: i. cotas at: i put: '*D' , ordem size printString]]].
	self preparaCotas.
	self classes; tabelas; blocos; entidades; objetos.
	self c: 0 v: 'EOF'.
	corpo := s contents.
	s := WriteStream on: (UnicodeString new: 0).
	self cabecalho.
	^s contents , corpo!

preparaCotas
	"garante um estilo no arquivo mesmo sem cota"
	desenho estilosDeCota isEmpty ifTrue: [desenho estiloDeCota: 'COTA-FOLHA' fator: 1].
	desenho camadas do: [:c | self alca: 'camada ' , c nome]!

marcasUsadas
	| m |
	m := OrderedCollection new.
	desenho estilosDeCota do: [:e | (e blocoDaMarca isEmpty or: [m includes: e blocoDaMarca]) ifFalse: [m add: e blocoDaMarca]].
	^m!

secao: nome faz: umBloco
	self c: 0 v: 'SECTION'; c: 2 v: nome.
	umBloco value.
	self c: 0 v: 'ENDSEC'!

cabecalho
	| k |
	k := desenho modelo caixa ifNil: [#(0 0 1 1)].
	self secao: 'HEADER' faz: [
		{'ACADVER'. 1. 'AC1032'. 'DWGCODEPAGE'. 3. 'ANSI_1252'. 'INSBASE'. 10. 0 @ 0. 'EXTMIN'. 10. k first @ k second. 'EXTMAX'. 10. k third @ k fourth.
		'LTSCALE'. 40. 1.0. 'TEXTSTYLE'. 7. desenho estilos last key. 'CLAYER'. 8. '0'. 'DIMSTYLE'. 2. desenho estilosDeCota first nome.
		'LUNITS'. 70. 2. 'LUPREC'. 70. 3. 'AUNITS'. 70. 0. 'AUPREC'. 70. 1. 'HANDSEED'. 5. (self hex: proximo + 16). 'TILEMODE'. 70. 1. 'PSLTSCALE'. 70. 1.
		'MEASUREMENT'. 70. 1. 'INSUNITS'. 70. self insunits. 'LWDISPLAY'. 290. 1} withIndexDo: [:v :i |
			i \\ 3 = 1 ifTrue: [self c: 9 v: '$' , v].
			i \\ 3 = 2 ifTrue: [ultimo := v].
			i \\ 3 = 0 ifTrue: [(v isKindOf: Point) ifTrue: [self ponto: ultimo v: v] ifFalse: [self c: ultimo v: v]]].
		self variaveisDeCota: desenho estilosDeCota first]!

variaveisDeCota: e
	"as do estilo corrente; sem elas, cota nova ou regenerada no AutoCAD sai com a configuração de fábrica por cima do estilo"
	{'SCALE'. 40. e fator. 'ASZ'. 40. e tamanho asFloat. 'EXO'. 40. e afastamento asFloat. 'DLI'. 40. 7.0. 'EXE'. 40. e passagem asFloat. 'TXT'. 40. e texto asFloat. 'CEN'. 40. 0.0.
	'GAP'. 40. e folga asFloat. 'LFAC'. 40. e fatorDeMedida. 'TIH'. 70. 0. 'TOH'. 70. 0. 'TAD'. 70. 1. 'ZIN'. 70. 0. 'AZIN'. 70. 0. 'TOFL'. 70. 1. 'TIX'. 70. 1. 'DEC'. 70. e casas. 'TDEC'. 70. e casas.
	'ADEC'. 70. e casasDoAngulo. 'DSEP'. 70. 44. 'TMOVE'. 70. 2. 'LUNIT'. 70. 2. 'BLK'. 1. (e blocoDaMarca isEmpty ifTrue: [''] ifFalse: ['_' , e blocoDaMarca]).
	'TXSTY'. 7. (e estiloDeTexto ifNil: [desenho estilos last key]). 'POST'. 1. ((e prefixo , e sufixo) isEmpty ifTrue: [''] ifFalse: [e prefixo , '<>' , e sufixo]).
	'FXL'. 40. (e chamadaFixa ifNil: [1]) asFloat. 'FXLON'. 70. (e chamadaFixa ifNil: [0] ifNotNil: [1]). 'LWD'. 70. -2. 'LWE'. 70. -2} withIndexDo: [:v :i |
		i \\ 3 = 1 ifTrue: [self c: 9 v: '$DIM' , v].
		i \\ 3 = 2 ifTrue: [ultimo := v].
		i \\ 3 = 0 ifTrue: [self c: ultimo v: v]]!

insunits
	^(Dictionary newFrom: {'m' -> 6. 'cm' -> 5. 'mm' -> 4}) at: desenho unidade!

classes
	self secao: 'CLASSES' faz: [
		#(#('ACDBDICTIONARYWDFLT' 'AcDbDictionaryWithDefault') #('ACDBPLACEHOLDER' 'AcDbPlaceHolder') #('LAYOUT' 'AcDbLayout')) do: [:x |
			self c: 0 v: 'CLASS'; c: 1 v: x first; c: 2 v: x second; c: 3 v: 'ObjectDBX Classes'; c: 90 v: 0; c: 91 v: 0; c: 280 v: 0; c: 281 v: 0]]!

tabela: nome total: n faz: umBloco
	self c: 0 v: 'TABLE'; c: 2 v: nome; c: 5 v: (self alca: 'tabela ' , nome); c: 330 v: '0'; marca: 'AcDbSymbolTable'; c: 70 v: n.
	nome = 'DIMSTYLE' ifTrue: [self marca: 'AcDbDimStyleTable'].
	umBloco value.
	self c: 0 v: 'ENDTAB'!

registro: tabela classe: classe nome: nome alca: a
	self c: 0 v: tabela; c: (tabela = 'DIMSTYLE' ifTrue: [105] ifFalse: [5]) v: a; c: 330 v: (self alca: 'tabela ' , tabela);
		marca: 'AcDbSymbolTableRecord'; marca: classe; c: 2 v: nome!

tabelas
	self secao: 'TABLES' faz: [
		self tabelaVport; tabelaLtype; tabelaLayer; tabelaStyle.
		#('VIEW' 'UCS') do: [:n | self tabela: n total: 0 faz: []].
		self tabela: 'APPID' total: 1 faz: [self registro: 'APPID' classe: 'AcDbRegAppTableRecord' nome: 'ACAD' alca: (self alca: 'app ACAD'); c: 70 v: 0].
		self tabelaDimstyle; tabelaBlockRecord]!

tabelaVport
	| k c h |
	k := desenho modelo caixa ifNil: [#(0 0 1 1)].
	c := k first + k third / 2 @ (k second + k fourth / 2).
	h := (k fourth - k second max: k third - k first / 1.8) * 1.05 max: 1.0e-3.
	self tabela: 'VPORT' total: 1 faz: [
		self registro: 'VPORT' classe: 'AcDbViewportTableRecord' nome: '*Active' alca: (self hex: self nova).
		{70. 0. 10. 0.0. 20. 0.0. 11. 1.0. 21. 1.0. 12. c x. 22. c y. 13. 0.0. 23. 0.0. 14. 1.0. 24. 1.0. 15. 1.0. 25. 1.0. 16. 0.0. 26. 0.0. 36. 1.0.
		17. 0.0. 27. 0.0. 37. 0.0. 40. h. 41. 1.8. 42. 50.0. 43. 0.0. 44. 0.0. 50. 0.0. 51. 0.0. 71. 0. 72. 1000. 73. 1. 74. 3. 75. 0. 76. 0. 77. 0. 78. 0} pairsDo: [:a :b | self c: a v: b]]!

tabelaLtype
	self tabela: 'LTYPE' total: desenho tipos size + 3 faz: [
		#('ByBlock' 'ByLayer' 'Continuous') do: [:n |
			self registro: 'LTYPE' classe: 'AcDbLinetypeTableRecord' nome: n alca: (self hex: self nova).
			self c: 70 v: 0; c: 3 v: ''; c: 72 v: 65; c: 73 v: 0; c: 40 v: 0.0].
		desenho tipos do: [:t |
			self registro: 'LTYPE' classe: 'AcDbLinetypeTableRecord' nome: t key alca: (self hex: self nova).
			self c: 70 v: 0; c: 3 v: t key; c: 72 v: 65; c: 73 v: t value size; c: 40 v: (t value inject: 0.0 into: [:a :x | a + x abs]).
			t value do: [:x | self c: 49 v: x asFloat; c: 74 v: 0]]]!

tabelaLayer
	| lista |
	lista := desenho camadas asArray.
	self tabela: 'LAYER' total: lista size + 1 faz: [
		lista do: [:c |
			self registro: 'LAYER' classe: 'AcDbLayerTableRecord' nome: c nome alca: (self alca: 'camada ' , c nome).
			self c: 70 v: 0; c: 62 v: c aci.
			c rgb ifNotNil: [:r | self c: 420 v: r].
			self c: 6 v: c tipo.
			c plota ifFalse: [self c: 290 v: 0].
			self c: 370 v: c espessura; c: 390 v: (self alca: 'estilo de plotagem')].
		(desenho achaCamada: 'Defpoints') ifNil: [
			self registro: 'LAYER' classe: 'AcDbLayerTableRecord' nome: 'Defpoints' alca: (self hex: self nova).
			self c: 70 v: 0; c: 62 v: 7; c: 6 v: 'Continuous'; c: 290 v: 0; c: 370 v: -3; c: 390 v: (self alca: 'estilo de plotagem')]]!

tabelaStyle
	| lista |
	lista := desenho estilos asArray.
	(lista anySatisfy: [:e | e key asLowercase = 'standard']) ifFalse: [lista := {'Standard' -> lista first value} , lista].
	self tabela: 'STYLE' total: lista size faz: [
		lista do: [:e |
			self registro: 'STYLE' classe: 'AcDbTextStyleTableRecord' nome: e key alca: (self alca: 'texto ' , e key asLowercase).
			self c: 70 v: 0; c: 40 v: 0.0; c: 41 v: 1.0; c: 50 v: 0.0; c: 71 v: 0; c: 42 v: 2.5; c: 3 v: e value; c: 4 v: '']]!

tabelaDimstyle
	self tabela: 'DIMSTYLE' total: desenho estilosDeCota size faz: [
		desenho estilosDeCota do: [:e |
			self registro: 'DIMSTYLE' classe: 'AcDbDimStyleTableRecord' nome: e nome alca: (self alca: 'cota ' , e nome).
			self c: 70 v: 0.
			(e prefixo , e sufixo) isEmpty ifFalse: [self c: 3 v: e prefixo , '<>' , e sufixo].
			{40. e fator. 41. e tamanho asFloat. 42. e afastamento asFloat. 43. 7.0. 44. e passagem asFloat. 49. (e chamadaFixa ifNil: [1]) asFloat. 140. e texto asFloat. 141. 0.0.
			144. e fatorDeMedida. 147. e folga asFloat. 73. 0. 74. 0. 77. 1. 78. 0. 79. 0. 172. 1. 174. 1. 176. 0. 177. 0. 178. 0. 179. e casasDoAngulo.
			271. e casas. 272. e casas. 275. 0. 277. 2. 278. 44. 279. 2. 290. (e chamadaFixa ifNil: [0] ifNotNil: [1]).
			340. (self alca: 'texto ' , (e estiloDeTexto ifNil: [desenho estilos last key]) asLowercase)} pairsDo: [:a :b | self c: a v: b].
			e blocoDaMarca isEmpty ifFalse: [self c: 342 v: (self alca: 'bloco _' , e blocoDaMarca)].
			self c: 371 v: -2; c: 372 v: -2]]!

nomeDaFolha: f
	| i |
	i := desenho folhas indexOf: f.
	^i = 1 ifTrue: ['*Paper_Space'] ifFalse: ['*Paper_Space' , (i - 2) printString]!

espacosDoArquivo
	"{nome do bloco. folha ou nil. nome do layout}; sem folha, um layout A3 vazio, exigido pelo AutoCAD"
	| r |
	r := OrderedCollection with: {'*Model_Space'. nil. 'Model'}.
	desenho folhas isEmpty ifTrue: [r add: {'*Paper_Space'. (ImperiumDesFolha new inicia: desenho nome: 'Layout1' formato: 'A3' retrato: false). 'Layout1'}].
	desenho folhas do: [:f | r add: {self nomeDaFolha: f. f. f nome}].
	^r!

tabelaBlockRecord
	| nomes |
	nomes := self espacosDoArquivo asArray collect: [:e | {e first. self alca: 'layout ' , e third}].
	nomes := nomes , ((self marcasUsadas asArray collect: [:m | {'_' , m. '0'}]) , (desenho blocos asArray collect: [:b | {b nome. '0'}]) , (ordem asArray collect: [:k | {cotas at: k. '0'}])).
	self tabela: 'BLOCK_RECORD' total: nomes size faz: [
		nomes do: [:n |
			self registro: 'BLOCK_RECORD' classe: 'AcDbBlockTableRecord' nome: n first alca: (self alca: 'bloco ' , n first).
			self c: 340 v: n second; c: 70 v: 0; c: 280 v: 1; c: 281 v: 0]]!

bloco: nome marcas: n faz: umBloco
	"umBloco recebe a alça do dono"
	| h |
	h := self alca: 'bloco ' , nome.
	self inicia: 'BLOCK' dono: h.
	self marca: 'AcDbEntity'; c: 8 v: '0'; marca: 'AcDbBlockBegin'; c: 2 v: nome; c: 70 v: n; ponto: 10 v: 0 @ 0; c: 3 v: nome; c: 1 v: ''.
	umBloco value: h.
	self inicia: 'ENDBLK' dono: h.
	self marca: 'AcDbEntity'; c: 8 v: '0'; marca: 'AcDbBlockEnd'!

blocos
	self secao: 'BLOCKS' faz: [
		self espacosDoArquivo withIndexDo: [:e :i |
			self bloco: e first marcas: 0 faz: [:h | i > 2 ifTrue: [self folha: e second dono: h]]].
		self marcasUsadas do: [:m | self bloco: '_' , m marcas: 0 faz: [:h | self marcaDeCota: m dono: h]].
		desenho blocos do: [:b |
			self bloco: b nome marcas: ((b itens anySatisfy: [:x | x isKindOf: ImperiumDesAtributo]) ifTrue: [2] ifFalse: [0]) faz: [:h | b itens do: [:e | e escreveEm: self dono: h]]].
		ordem do: [:k | self bloco: (cotas at: k) marcas: 1 faz: [:h | k desenhoEm: self dono: h]]]!

marcaDeCota: m dono: h
	m = 'Oblique' ifTrue: [self inicia: 'LINE' dono: h; comumDeBloco; marca: 'AcDbLine'; ponto: 10 v: -0.5 @ -0.5; ponto: 11 v: 0.5 @ 0.5].
	m = 'ArchTick' ifTrue: [self inicia: 'LWPOLYLINE' dono: h; comumDeBloco; marca: 'AcDbPolyline'; c: 90 v: 2; c: 70 v: 0; c: 43 v: 0.15; c: 10 v: -0.5; c: 20 v: -0.5; c: 10 v: 0.5; c: 20 v: 0.5].
	m = 'DotSmall' ifTrue: [self inicia: 'LWPOLYLINE' dono: h; comumDeBloco; marca: 'AcDbPolyline'; c: 90 v: 2; c: 70 v: 1; c: 43 v: 0.25; c: 10 v: -0.125; c: 20 v: 0.0; c: 42 v: 1.0; c: 10 v: 0.125; c: 20 v: 0.0; c: 42 v: 1.0]!

folha: f dono: h
	"a viewport da própria folha (id 1) vem primeiro"
	self inicia: 'VIEWPORT' dono: h; marca: 'AcDbEntity'; c: 67 v: 1; c: 8 v: '0'.
	self viewportCentro: f largura / 2 @ (f altura / 2) largura: f largura altura: f altura id: 1 vista: f largura / 2 @ (f altura / 2) alturaDaVista: f altura congeladas: #() marcas: 32768.
	f itens do: [:e | e escreveEm: self dono: h]!

viewportCentro: c largura: w altura: h id: n vista: v alturaDaVista: hv congeladas: nomes marcas: m
	self marca: 'AcDbViewport'; ponto: 10 v: c; c: 40 v: w asFloat; c: 41 v: h asFloat; c: 68 v: n; c: 69 v: n.
	{12. v x. 22. v y. 13. 0.0. 23. 0.0. 14. 10.0. 24. 10.0. 15. 10.0. 25. 10.0. 16. 0.0. 26. 0.0. 36. 1.0. 17. 0.0. 27. 0.0. 37. 0.0. 42. 50.0. 43. 0.0. 44. 0.0.
	45. hv. 50. 0.0. 51. 0.0. 72. 1000} pairsDo: [:a :b | self c: a v: b].
	nomes do: [:x | self c: 331 v: (self alca: 'camada ' , x)].
	{90. m. 1. ''. 281. 0. 71. 1. 74. 0. 110. 0.0. 120. 0.0. 130. 0.0. 111. 1.0. 121. 0.0. 131. 0.0. 112. 0.0. 122. 1.0. 132. 0.0. 79. 0. 146. 0.0. 170. 0} pairsDo: [:a :b | self c: a v: b]!

entidades
	"modelo e primeira folha"
	self secao: 'ENTITIES' faz: [ | e |
		desenho modelo itens do: [:x | x escreveEm: self dono: (self alca: 'bloco *Model_Space')].
		e := self espacosDoArquivo second.
		self folha: e second dono: (self alca: 'bloco *Paper_Space')]!

dicionario: a dono: h pares: pares
	self objeto: 'DICTIONARY' alca: a dono: h; marca: 'AcDbDictionary'; c: 281 v: 1.
	pares do: [:p | self c: 3 v: p key; c: 350 v: p value]!

objetos
	| raiz |
	raiz := self alca: 'raiz'.
	self secao: 'OBJECTS' faz: [
		self dicionario: raiz dono: '0' pares: (#('ACAD_GROUP' 'ACAD_LAYOUT' 'ACAD_MLINESTYLE' 'ACAD_PLOTSETTINGS' 'ACAD_PLOTSTYLENAME') collect: [:n | n -> (self alca: n)]).
		self dicionario: (self alca: 'ACAD_GROUP') dono: raiz pares: #().
		self dicionario: (self alca: 'ACAD_PLOTSETTINGS') dono: raiz pares: #().
		self dicionario: (self alca: 'ACAD_LAYOUT') dono: raiz pares: (self espacosDoArquivo collect: [:e | e third -> (self alca: 'layout ' , e third)]).
		self dicionario: (self alca: 'ACAD_MLINESTYLE') dono: raiz pares: {'Standard' -> (self alca: 'mline')}.
		self objeto: 'ACDBDICTIONARYWDFLT' alca: (self alca: 'ACAD_PLOTSTYLENAME') dono: raiz; marca: 'AcDbDictionary'; c: 281 v: 1; c: 3 v: 'Normal'; c: 350 v: (self alca: 'estilo de plotagem');
			marca: 'AcDbDictionaryWithDefault'; c: 340 v: (self alca: 'estilo de plotagem').
		self objeto: 'ACDBPLACEHOLDER' alca: (self alca: 'estilo de plotagem') dono: (self alca: 'ACAD_PLOTSTYLENAME').
		self objeto: 'MLINESTYLE' alca: (self alca: 'mline') dono: (self alca: 'ACAD_MLINESTYLE'); marca: 'AcDbMlineStyle'; c: 2 v: 'Standard'; c: 70 v: 0; c: 3 v: ''; c: 62 v: 256;
			c: 51 v: 90.0; c: 52 v: 90.0; c: 71 v: 2; c: 49 v: 0.5; c: 62 v: 256; c: 6 v: 'BYLAYER'; c: 49 v: -0.5; c: 62 v: 256; c: 6 v: 'BYLAYER'.
		self espacosDoArquivo withIndexDo: [:e :i | self layout: e ordem: i - 1]]!

layout: e ordem: i
	"configuração de página gravada: DWG To PDF, ISO full bleed, 1:1, área = layout"
	| f w h k |
	f := e second. w := f ifNil: [420] ifNotNil: [f largura]. h := f ifNil: [297] ifNotNil: [f altura].
	k := (f ifNil: [desenho modelo caixa] ifNotNil: [{0. 0. w. h}]) ifNil: [#(0 0 1 1)].
	self objeto: 'LAYOUT' alca: (self alca: 'layout ' , e third) dono: (self alca: 'ACAD_LAYOUT'); marca: 'AcDbPlotSettings'.
	{1. ''. 2. (f ifNil: ['none_device'] ifNotNil: ['DWG To PDF.pc3']). 4. (f ifNil: [''] ifNotNil: [f papel]). 6. ''. 40. 0.0. 41. 0.0. 42. 0.0. 43. 0.0. 44. (f ifNil: [w] ifNotNil: [f papelMm first]) asFloat. 45. (f ifNil: [h] ifNotNil: [f papelMm second]) asFloat.
	46. 0.0. 47. 0.0. 48. 0.0. 49. 0.0. 140. 0.0. 141. 0.0. 142. 1.0. 143. 1.0. 70. (f ifNil: [1712] ifNotNil: [688]). 72. 1. 73. ((f notNil and: [f girado]) ifTrue: [1] ifFalse: [0]). 74. (f ifNil: [0] ifNotNil: [5]).
	7. (f ifNil: [''] ifNotNil: [f ctb]). 75. (f ifNil: [0] ifNotNil: [16]). 76. 0. 77. 2. 78. 300. 147. 1.0. 148. 0.0. 149. 0.0} pairsDo: [:a :b | self c: a v: b].
	self marca: 'AcDbLayout'; c: 1 v: e third; c: 70 v: 1; c: 71 v: i.
	{10. 0.0. 20. 0.0. 11. w asFloat. 21. h asFloat. 12. 0.0. 22. 0.0. 32. 0.0. 14. k first. 24. k second. 34. 0.0. 15. k third. 25. k fourth. 35. 0.0. 146. 0.0.
	13. 0.0. 23. 0.0. 33. 0.0. 16. 1.0. 26. 0.0. 36. 0.0. 17. 0.0. 27. 1.0. 37. 0.0. 76. 0. 330. (self alca: 'bloco ' , e first)} pairsDo: [:a :b | self c: a v: b]! !

"======================== ImperiumDesPlota ========================"!

!ImperiumDesPlota class methodsFor: 'plotagem'!
dwg: caminho folhas: nomes pasta: pasta
	"um PDF por folha em pasta, na ordem de nomes, pela configuração gravada no layout. O DWG tem de ser cópia de trabalho. Responde os caminhos"
	| pdfs linhas r faltam |
	pdfs := (1 to: nomes size) collect: [:i | pasta , '\folha_' , i printString , '.pdf'].
	linhas := OrderedCollection new.
	linhas addAll: ImperiumAccore cabecalho.
	nomes with: pdfs do: [:n :p |
		linhas add: '(setvar "CTAB" ' , (ImperiumLisp texto: n) , ')'.
		linhas add: '(command "_.-PLOT" "_N" ' , (ImperiumLisp texto: n) , ' "" "DWG To PDF.pc3" ' , (ImperiumLisp caminho: p) , ' "_N" "_Y")'].
	linhas addAll: ImperiumAccore rodape.
	r := ImperiumAccore rodaCopia: caminho linhas: linhas tempo: 60 + (30 * nomes size) produto: nil.
	faltam := (1 to: nomes size) reject: [:i | (pdfs at: i) asFileEntry exists and: [(pdfs at: i) asFileEntry fileSize > 1000]].
	faltam isEmpty ifFalse: [^ImperiumDesenho erro: 'não plotou ' , (nomes at: faltam first) , ' (' , (r motivo ifNil: [(r linhasDoLog anySatisfy: [:l | l includesSubString: 'No Matching Media']) ifTrue: ['papel não existe no DWG To PDF.pc3'] ifFalse: ['sem PDF']]) , '): ' , (ImperiumTexto corta: (r erros inject: '' into: [:a :b | a , b asString , ' ']) em: 300)].
	^pdfs!

une: pdfs em: destino
	"PDF único com o pdfunite do poppler"
	| r |
	r := (ImperiumProcesso programa: self pdfunite argumentos: pdfs asArray , {destino}) limite: 120; executa.
	destino asFileEntry exists ifFalse: [^ImperiumDesenho erro: 'pdfunite não juntou as folhas: ' , (ImperiumTexto corta: r erro asString em: 200)].
	^destino!

pdfunite
	| base p |
	base := (ImperiumWin32 variavel: 'LOCALAPPDATA') , '\Microsoft\WinGet\Packages'.
	(base asDirectoryEntry directoryNames select: [:n | n includesSubString: 'Poppler']) do: [:n |
		((base , '\' , n) asDirectoryEntry directoryNames select: [:v | v beginsWith: 'poppler']) do: [:v |
			p := base , '\' , n , '\' , v , '\Library\bin\pdfunite.exe'.
			p asFileEntry exists ifTrue: [^p]]].
	^'pdfunite.exe'! !
