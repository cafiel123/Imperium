'Imperium-Dwg-Imagem: imagem de conferência (PNG ou PDF) de um DWG ou DXF sem AutoCAD (dwg_imagem.py em Smalltalk). Só leitura do desenho. 26/12/2026.'!

Object subclass: #ImperiumDwgImagem
	instanceVariableNames: 'doc espaco janela textoAlvo tamanho so menos mono fundo pixels papel espessura substitui caminho pontos largurasPx bytes ms traca'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!
ImperiumDwgImagem comment: '(ImperiumDwgImagem de: ''C:\x\planta.dwg'') gravaEm: ''C:\t\planta.png'' (ou .pdf). Antes de gravar: espaco: ''ARQ-01''; janela: ''0,0,12,12''; texto: ''COZINHA'' tamanho: ''8,6''; camadas: regex; ocultar: regex; mono; fundoPreto; px: 1600; papel: ''420,297''; espessuras; substitui.'!

Object subclass: #ImperiumDwgImagemFoto
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!
ImperiumDwgImagemFoto comment: 'Imagem anexada ao desenho, pronta para o PDF: {dicionário. bytes. comprimir?}. JPEG entra como está; PNG, BMP e GIF viram RGB.'!

!ImperiumDwgImagemFoto class methodsFor: 'leitura'!
abre: umCaminho perto: umDesenho
	"procura pelo caminho gravado, pelo caminho a partir da pasta do desenho e pelo nome na pasta do desenho; nil se não há"
	| pasta nome c |
	umCaminho isEmpty ifTrue: [^nil].
	nome := umCaminho copyReplaceAll: '/' with: '\'.
	pasta := umDesenho isNil ifTrue: [''] ifFalse: [ImperiumCaminho pastaDe: umDesenho].
	c := {nome. pasta , '\' , nome. pasta , '\' , (nome findTokens: '\') last} detect: [:x |
		(x size > 3 and: [(x at: 2) = $: or: [x beginsWith: '\\']]) and: [(ImperiumCaminho existe: x) and: [(ImperiumCaminho ehPasta: x) not]]] ifNone: [^nil].
	^[self le: c] on: Error do: [:e | e return: nil]! !

!ImperiumDwgImagemFoto class methodsFor: 'leitura'!
le: c
	| b |
	b := c asFileEntry binaryContents asByteArray.
	((b at: 1) = 16rFF and: [(b at: 2) = 16rD8]) ifTrue: [^self jpeg: b].
	^self forma: (Form fromFileEntry: c asFileEntry)! !

!ImperiumDwgImagemFoto class methodsFor: 'leitura'!
jpeg: b
	"largura, altura e canais do marcador SOF"
	| i m |
	i := 3.
	[i < b size] whileTrue: [
		m := b at: i + 1.
		(m between: 16rC0 and: 16rCF) & (#(16rC4 16rC8 16rCC) includes: m) not ifTrue: [ | canais |
			canais := b at: i + 9.
			^{'/Type /XObject /Subtype /Image /Width ' , ((b at: i + 7) * 256 + (b at: i + 8)) printString , ' /Height ' , ((b at: i + 5) * 256 + (b at: i + 6)) printString ,
				' /ColorSpace /' , (canais = 1 ifTrue: ['DeviceGray'] ifFalse: [canais = 4 ifTrue: ['DeviceCMYK'] ifFalse: ['DeviceRGB']]) , ' /BitsPerComponent 8 /Filter /DCTDecode'. b. false}].
		i := i + 2 + ((b at: i + 2) * 256) + (b at: i + 3)].
	^nil! !

!ImperiumDwgImagemFoto class methodsFor: 'leitura'!
forma: umaForm
	"RGB sobre branco; acima de 2 milhões de pixels, reduz por salto"
	| f w h passo r k bits l |
	f := umaForm asFormOfDepth: 32. passo := ((umaForm width * umaForm height) / 2000000.0) sqrt ceiling max: 1.
	w := umaForm width // passo. h := umaForm height // passo. bits := f bits. l := f width.
	r := ByteArray new: w * h * 3. k := 0.
	0 to: h - 1 do: [:y | 0 to: w - 1 do: [:x | | p a |
		p := bits at: y * passo * l + (x * passo) + 1. a := p bitShift: -24.
		#(-16 -8 0) do: [:d | | v |
			v := (p bitShift: d) bitAnd: 255.
			r at: (k := k + 1) put: (a = 255 ifTrue: [v] ifFalse: [v * a + (255 * (255 - a)) // 255])]]].
	^{'/Type /XObject /Subtype /Image /Width ' , w printString , ' /Height ' , h printString , ' /ColorSpace /DeviceRGB /BitsPerComponent 8'. r. true}! !

!ImperiumDwgImagem class methodsFor: 'criacao'!
de: umCaminho
	^self doDesenho: (ImperiumDwg abrir: umCaminho)! !

!ImperiumDwgImagem class methodsFor: 'criacao'!
doDesenho: umImpDxf
	"de um desenho já aberto, sem ler de novo"
	^self new setDoc: umImpDxf! !

!ImperiumDwgImagem class methodsFor: 'criacao'!
de: umCaminho em: saida
	"o Model inteiro"
	^(self de: umCaminho) gravaEm: saida! !

!ImperiumDwgImagem methodsFor: 'opcoes'!
setDoc: d
	doc := d. espaco := 'Model'. mono := false. fundo := 16rFFFFFF. pixels := 2400. espessura := false. substitui := false. tamanho := {20.0. 15.0}! !

!ImperiumDwgImagem methodsFor: 'opcoes'!
espaco: umNome
	"'Model' (padrão) ou o nome da prancha, que sai inteira com as viewports"
	espaco := umNome! !

!ImperiumDwgImagem methodsFor: 'opcoes'!
janela: j
	"'x1,y1,x2,y2' ou {x1. y1. x2. y2}, na unidade do espaço; nil tira"
	janela := (j isNil or: [j isString]) ifTrue: [ImperiumDxfGeo janela: j] ifFalse: [
		{((j at: 1) min: (j at: 3)) asFloat. ((j at: 2) min: (j at: 4)) asFloat. ((j at: 1) max: (j at: 3)) asFloat. ((j at: 2) max: (j at: 4)) asFloat}]! !

!ImperiumDwgImagem methodsFor: 'opcoes'!
texto: regex
	"centraliza no primeiro texto que casa (sem diferenciar maiúscula nem acento), numa janela de 20 x 15"
	textoAlvo := regex. janela := nil! !

!ImperiumDwgImagem methodsFor: 'opcoes'!
texto: regex tamanho: t
	self texto: regex. tamanho := self par: t! !

!ImperiumDwgImagem methodsFor: 'opcoes'!
par: t
	"'20,15' ou {20. 15}"
	| v |
	v := ((t isString ifTrue: [(t findTokens: ',; ') collect: [:x | x asNumber]] ifFalse: [t]) collect: [:x | x asFloat]) asArray.
	(v size = 2 and: [v first > 0 and: [v second > 0]]) ifFalse: [ImperiumErro signal: 'ImperiumDwgImagem: espera largura,altura'].
	^v! !

!ImperiumDwgImagem methodsFor: 'opcoes'!
camadas: regex
	"mostra só essas camadas"
	so := regex ifNotNil: [ImperiumDwgTextosPadrao de: regex]. traca := nil! !

!ImperiumDwgImagem methodsFor: 'opcoes'!
ocultar: regex
	menos := regex ifNotNil: [ImperiumDwgTextosPadrao de: regex]. traca := nil! !

!ImperiumDwgImagem methodsFor: 'opcoes'!
mono
	"tudo em preto, como a CTB monocromática"
	mono := true. traca := nil! !

!ImperiumDwgImagem methodsFor: 'opcoes'!
colorido
	mono := false. traca := nil! !

!ImperiumDwgImagem methodsFor: 'opcoes'!
fundoPreto
	fundo := 0. traca := nil! !

!ImperiumDwgImagem methodsFor: 'opcoes'!
px: n
	"largura do PNG em pixels (padrão 2400)"
	pixels := n! !

!ImperiumDwgImagem methodsFor: 'opcoes'!
papel: t
	"'largura,altura' da página em mm; nil = 420 de largura, altura na proporção"
	papel := t ifNotNil: [self par: t]! !

!ImperiumDwgImagem methodsFor: 'opcoes'!
espessuras
	"usa as espessuras de linha do desenho (padrão: linha fina uniforme)"
	espessura := true! !

!ImperiumDwgImagem methodsFor: 'opcoes'!
substitui
	"libera gravar por cima de uma imagem que já existe"
	substitui := true! !

!ImperiumDwgImagem methodsFor: 'geracao'!
achaTexto
	| p e o |
	p := ImperiumDwgTextosPadrao semAcentoDe: textoAlvo.
	e := (doc espaco: espaco) detect: [:x | (x tipo = 'TEXT' or: [x tipo = 'MTEXT']) and: [p casaEm: (ImperiumDxfTexto semAcento: x texto)]]
		ifNone: [ImperiumErro signal: 'ImperiumDwgImagem: texto ''' , textoAlvo , ''' não encontrado em ' , espaco].
	o := e insercao.
	^{o first - (tamanho first / 2.0). o second - (tamanho second / 2.0). o first + (tamanho first / 2.0). o second + (tamanho second / 2.0)}! !

!ImperiumDwgImagem methodsFor: 'geracao'!
paginaPara: caixa
	"{largura. altura} da folha em mm, como o dwg_imagem.py: 420 de largura e altura na proporção, de 50 a 2000"
	| r |
	papel ifNotNil: [^papel collect: [:v | ImperiumDxfCsv arredonda: v casas: 1]].
	r := caixa isNil ifTrue: [{420.0. 297.0}] ifFalse: [{caixa third - caixa first. caixa fourth - caixa second}].
	^{420.0. ImperiumDxfCsv arredonda: ((420.0 * r second / (r first max: 1.0e-9) min: 2000.0) max: 50.0) casas: 1}! !

!ImperiumDwgImagem methodsFor: 'geracao'!
pdf: comprime
	"bytes do PDF: true = para entregar (comprimido, linha de 0,1 pt); false = para virar PNG (linha fina de 0,7 pixel)"
	| jan lista caixa folha pt k m desenho area pdf ox oy lim |
	jan := janela ifNil: [textoAlvo ifNotNil: [self achaTexto]].
	(traca isNil or: [traca janela ~= jan]) ifTrue: [
		traca := (ImperiumDwgImagemTraca doc: doc) fundo: fundo; mono: mono; so: so menos: menos; janela: jan; yourself].
	lista := traca tracosDe: espaco.
	folha := self paginaPara: (jan ifNil: [(#('Model' 'model') includes: espaco) ifTrue: [ImperiumDxfGeo uniao: doc caixa com: traca caixaDosProxies] ifFalse: [nil]]).
	pt := folha collect: [:v | (v * 72 / 25.4) truncated].
	area := jan ifNil: [lista inject: nil into: [:c :t | t pena fundo ifTrue: [c] ifFalse: [ImperiumDxfGeo uniao: c com: t caixa]]].
	area ifNil: [area := {0.0. 0.0. 1.0. 1.0}].
	desenho := (pt first max: pt second) / (folha first max: folha second).
	k := ((folha first - 4.0) / ((area third - area first) max: 1.0e-9)) min: (folha second - 4.0) / ((area fourth - area second) max: 1.0e-9).
	ox := 2.0 + ((folha first - 4.0 - (k * (area third - area first))) / 2.0). oy := 2.0 + ((folha second - 4.0 - (k * (area fourth - area second))) / 2.0).
	k := k * desenho.
	"a origem do ezdxf é o alto da folha: a sobra do arredondamento da altura fica embaixo"
	m := {k. 0.0. 0.0. k. ox * desenho - (area first * k). pt second - (oy * desenho) - (area fourth * k)}.
	pdf := (ImperiumDwgImagemPdf largura: pt first altura: pt second) espessuraReal: espessura; fina: (comprime ifTrue: [0.1] ifFalse: [0.7 * 72 / self dpi]); yourself.
	fundo = 16rFFFFFF ifFalse: [pdf fundo: fundo].
	jan
		ifNil: [pdf tracos: lista matriz: m congeladas: nil escalaDoTraco: k]
		ifNotNil: [
			lim := {2.0 * desenho. pt second - ((folha second - 2.0) * desenho). (folha first - 2.0) * desenho. pt second - (2.0 * desenho)}.
			pdf limite: lim.
			pdf recorta: {{{lim first. lim second}. {lim third. lim second}. {lim third. lim fourth}. {lim first. lim fourth}}} matriz: #(1.0 0.0 0.0 1.0 0.0 0.0)
				faz: [pdf tracos: lista matriz: m congeladas: nil escalaDoTraco: k]].
	pontos := pt. janela := textoAlvo isNil ifTrue: [janela] ifFalse: [jan].
	^pdf bytes: comprime! !

!ImperiumDwgImagem methodsFor: 'geracao'!
gravaEm: saida
	"PNG ou PDF, pela extensão. Recusa o acervo, o próprio desenho e, sem substitui, arquivo que já existe. Devolve self, que imprime o resultado"
	| t0 ext dados |
	t0 := Time millisecondClockValue.
	caminho := ImperiumOda absoluto: saida.
	ext := (ImperiumCaminho extensao: caminho) asLowercase.
	(#('.png' '.pdf') includes: ext) ifFalse: [ImperiumErro signal: 'ImperiumDwgImagem: a saída é .png ou .pdf: ' , caminho].
	ImperiumOda checaSaida: caminho entradas: (doc caminho isNil ifTrue: [#()] ifFalse: [{doc caminho}]) permitirAcervo: false.
	(substitui not and: [ImperiumCaminho existe: caminho]) ifTrue: [ImperiumErro signal: 'ImperiumDwgImagem: já existe ' , caminho , ' (use substitui)'].
	ImperiumCaminho garantePasta: (ImperiumCaminho pastaDe: caminho).
	dados := self pdf: ext = '.pdf'.
	ext = '.pdf'
		ifTrue: [caminho asFileEntry forceWriteStreamDo: [:w | w binary. w nextPutAll: dados]. largurasPx := nil]
		ifFalse: [self rasteriza: dados].
	bytes := caminho asFileEntry fileSize.
	ms := Time millisecondClockValue - t0! !

!ImperiumDwgImagem methodsFor: 'geracao'!
dpi
	^(pixels / ((papel isNil ifTrue: [420.0] ifFalse: [papel first]) / 25.4)) truncated max: 30! !

!ImperiumDwgImagem methodsFor: 'geracao'!
rasteriza: dados
	"PDF -> PNG pelo pdftoppm, na mesma resolução inteira do dwg_imagem.py"
	| dpi tmp r base |
	dpi := self dpi.
	base := caminho copyFrom: 1 to: caminho size - 4.
	tmp := base , '.~' , Time millisecondClockValue printString.
	(tmp , '.pdf') asFileEntry forceWriteStreamDo: [:w | w binary. w nextPutAll: dados].
	[r := (ImperiumProcesso programa: ((ImperiumCaminho executavel: 'pdftoppm') ifNil: [ImperiumErro signal: 'ImperiumDwgImagem: pdftoppm (poppler) não encontrado'])
			argumentos: {'-r'. dpi printString. '-png'. '-singlefile'. tmp , '.pdf'. tmp}) limite: 120; executa.
	(r ok and: [(tmp , '.png') asFileEntry exists]) ifFalse: [ImperiumErro signal: 'ImperiumDwgImagem: o pdftoppm falhou: ' , (ImperiumDxfTexto umaLinha: r erro asString)].
	(ImperiumCaminho existe: caminho) ifTrue: [caminho asFileEntry delete].
	(tmp , '.png') asFileEntry rename: (ImperiumCaminho nome: caminho)] ensure: [
		{tmp , '.pdf'. tmp , '.png'} do: [:x | x asFileEntry exists ifTrue: [x asFileEntry delete]]].
	largurasPx := pontos collect: [:v | (v * dpi / 72.0) ceiling]! !

!ImperiumDwgImagem methodsFor: 'acesso'!
caminho
	^caminho! !

!ImperiumDwgImagem methodsFor: 'acesso'!
tamanhoPx
	"{largura. altura} do PNG; nil no PDF"
	^largurasPx! !

!ImperiumDwgImagem methodsFor: 'acesso'!
tamanhoMm
	^pontos collect: [:v | ImperiumDxfCsv arredonda: v * 25.4 / 72 casas: 1]! !

!ImperiumDwgImagem methodsFor: 'acesso'!
janela
	^janela! !

!ImperiumDwgImagem methodsFor: 'acesso'!
desenho
	"o ImperiumDxf lido"
	^doc! !

!ImperiumDwgImagem methodsFor: 'acesso'!
naoDesenhados
	"tipo -> quantidade do que ficou de fora da imagem"
	^traca isNil ifTrue: [#()] ifFalse: [traca fora asArray]! !

!ImperiumDwgImagem methodsFor: 'printing'!
printOn: aStream
	| n |
	caminho isNil ifTrue: [^aStream nextPutAll: 'ImperiumDwgImagem '; nextPutAll: doc nome; nextPutAll: ' ('; nextPutAll: espaco; nextPutAll: '), não gravada'].
	aStream nextPutAll: 'OK '; nextPutAll: caminho; nextPutAll: ' ('; nextPutAll: espaco; nextPutAll: ', '.
	largurasPx isNil
		ifTrue: [aStream nextPutAll: (ImperiumDxfCsv curto: self tamanhoMm first); nextPutAll: ' x '; nextPutAll: (ImperiumDxfCsv curto: self tamanhoMm second); nextPutAll: ' mm, ']
		ifFalse: [aStream print: largurasPx first; nextPutAll: ' x '; print: largurasPx second; nextPutAll: ' px, '].
	aStream print: (bytes / 1000.0) rounded; nextPutAll: ' kB, '; print: ms; nextPutAll: ' ms)'.
	janela ifNotNil: [
		aStream nextPutAll: ' janela '; nextPutAll: (ImperiumDxfCsv decimal: janela first casas: 2); nextPut: $,; nextPutAll: (ImperiumDxfCsv decimal: janela second casas: 2);
			nextPutAll: ' - '; nextPutAll: (ImperiumDxfCsv decimal: janela third casas: 2); nextPut: $,; nextPutAll: (ImperiumDxfCsv decimal: janela fourth casas: 2)].
	n := self naoDesenhados.
	n isEmpty ifFalse: [
		aStream nextPutAll: ' | não desenhados: '.
		(n first: (n size min: 4)) do: [:a | aStream nextPutAll: a key; space; print: a value] separatedBy: [aStream nextPutAll: ', '].
		n size > 4 ifTrue: [aStream nextPutAll: '…']]! !
