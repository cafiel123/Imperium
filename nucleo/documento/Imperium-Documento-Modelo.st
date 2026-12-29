'Imperium-Documento-Modelo: documento novo a partir de um modelo, sem abrir o Word (ImperiumDocxNovo, ImperiumDocPar): preenche campos, troca texto, mexe em tabela e monta parágrafo, quadro, legenda e imagem. 27/12/2026.'!

ImperiumDocx subclass: #ImperiumDocxNovo
	instanceVariableNames: 'mudadas novas'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Documento'!

Object subclass: #ImperiumDocPar
	instanceVariableNames: 'no fonte'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Documento'!

!ImperiumDocxNovo commentStamp: 'W08 27/Dec/2026' prior: 0!
Documento novo a partir de um modelo, que nunca é gravado. Preencher: | d | d := ImperiumDocxNovo de: 'C:\m\oficio.docx'. d preenche: {'numero'->'018/2026'. 'data'->'27/12/2026'}. d troca: 'Bloco A' por: 'Bloco B'. d gravarEm: 'C:\x\oficio 018.docx'. Montar em papel timbrado: d esvazia; margensTimbre. (d par: 'Texto com **negrito**') semRecuo. d legenda: 'Quadro 1'; quadro: cabecalho linhas: linhas. O que não foi mexido (estilos, cabeçalho, autor) sai igual ao modelo.!

!ImperiumDocPar commentStamp: 'W08 27/Dec/2026' prior: 0!
Parágrafo que se monta em cascata: centro esquerda direita justificado, recuo: cm, semRecuo, entrelinha: 1.5, antes: pt, depois: pt, juntoDoProximo, tamanho: pt, fonte:, negrito, italico, cor: '1F4E78', estilo: 'Ttulo1', texto: '**b** *i*', textoCru:, campo: ' PAGE '.!

!ImperiumDocxNovo class methodsFor: 'abrir'!
de: umModelo
	^self em: umModelo! !

!ImperiumDocxNovo methodsFor: 'private'!
setZip: z
	mudadas := Set new. novas := OrderedDictionary new.
	super setZip: z! !

!ImperiumDocxNovo methodsFor: 'private'!
muda: nome
	"a parte, que passa a ser gravada de novo"
	mudadas add: nome.
	^self parte: nome! !

!ImperiumDocxNovo methodsFor: 'private'!
corpoMudado
	mudadas add: principal.
	^self corpo! !

!ImperiumDocxNovo methodsFor: 'preencher'!
preenche: valores
	"valores: Dictionary ou Array de nome -> valor (texto; em caixa de seleção, true ou false). Answer uma linha: quantos, nomes sem campo no modelo e campos que ficaram sem valor"
	| d feitos sobra n |
	d := Dictionary new.
	(valores isKindOf: Dictionary) ifTrue: [valores keysAndValuesDo: [:k :v | d at: k asString put: v]] ifFalse: [valores do: [:a | d at: a key asString put: a value]].
	feitos := Set new. sobra := OrderedCollection new. n := 0.
	self partesDeTexto do: [:p | (self camposDe: p) do: [:c |
		(c preenchivel and: [c tipo ~= #chave]) ifTrue: [
			(d includesKey: c nome)
				ifTrue: [self muda: p. self campo: c poe: (d at: c nome). feitos add: c nome. n := n + 1]
				ifFalse: [(sobra includes: c nome) ifFalse: [sobra add: c nome]]]]].
	d keysAndValuesDo: [:k :v | | q |
		q := self troca: '{{' , k , '}}' por: v asString.
		q > 0 ifTrue: [feitos add: k. n := n + q]].
	self partesDeTexto do: [:p | self paragrafosDe: (self parte: p) do: [:x | (self chavesEm: (self proprios: x)) do: [:k |
		(sobra includes: k) ifFalse: [sobra add: k]]]].
	^String streamContents: [:ws | | semCampo |
		ws print: n; nextPutAll: ' campo(s) preenchido(s)'.
		semCampo := (ImperiumNome ordena: (d keys reject: [:k | feitos includes: k]) por: [:k | k]).
		semCampo isEmpty ifFalse: [ws nextPutAll: '; não existe no modelo: '. semCampo do: [:k | ws nextPutAll: k] separatedBy: [ws nextPutAll: ', ']].
		sobra isEmpty ifFalse: [ws nextPutAll: '; sem valor: '. sobra do: [:k | ws nextPutAll: k] separatedBy: [ws nextPutAll: ', ']]]! !

!ImperiumDocxNovo methodsFor: 'private'!
campo: c poe: valor
	| rs t |
	t := valor asString.
	c tipo = #controle ifTrue: [ | pr ct caixa |
		pr := c dono garante: 'w:sdtPr'.
		"o texto de exemplo sai; com o vínculo de dados o Word poria de volta o valor antigo ao abrir"
		#('w:showingPlcHdr' 'w:dataBinding' 'w15:dataBinding') do: [:n | pr tiraOs: n].
		ct := c dono garante: 'w:sdtContent'.
		caixa := pr um: 'w14:checkbox'.
		(caixa notNil and: [valor isKindOf: Boolean]) ifTrue: [ | e |
			(caixa garante: 'w14:checked') atributo: 'w14:val' poe: (valor ifTrue: ['1'] ifFalse: ['0']).
			e := caixa um: (valor ifTrue: ['w14:checkedState'] ifFalse: ['w14:uncheckedState']).
			t := ImperiumTexto deBytes: (ImperiumTexto utf8DeCodigo: ((e ifNotNil: [e em: 'w14:val']) ifNil: [valor ifTrue: [16r2612] ifFalse: [16r2610]] ifNotNil: [:h | Integer readFrom: h asUppercase readStream base: 16]))].
		(ct varios: 'w:p') asArray withIndexDo: [:p :i | i > 1 ifTrue: [ct tira: p]].
		rs := c runs.
		rs isEmpty ifTrue: [rs := {((ct todosOs: 'w:p') isEmpty ifTrue: [ct] ifFalse: [(ct todosOs: 'w:p') first]) acrescenta: (ImperiumDocXml novo: 'w:r')}].
		"estilo do texto de exemplo (cinza)"
		(rs first um: 'w:rPr') ifNotNil: [:rp | ((rp um: 'w:rStyle') ifNotNil: [:s | self ehEstiloDeExemplo: (s em: 'w:val')]) == true ifTrue: [rp tiraOs: 'w:rStyle']].
		^self runs: rs poe: t].
	rs := c runs.
	rs isEmpty ifTrue: [ | r pai fim |
		r := ImperiumDocXml novo: 'w:r'.
		c tipo = #indicador
			ifTrue: [
				pai := self paiDe: c dono em: (self parte: c parte).
				(#('w:p' 'w:hyperlink' 'w:sdtContent' 'w:ins') includes: pai nomeCompleto) ifFalse: [^ImperiumErro signal: 'o indicador ' , c nome , ' não está dentro de um parágrafo'].
				pai acrescenta: r em: (pai filhos indexOf: c dono) + 1]
			ifFalse: [
				fim := c pares last.
				(fim last um: 'w:rPr') ifNotNil: [:rp | r acrescenta: rp copia].
				fim last == c dono ifTrue: [fim last acrescenta: r] ifFalse: [fim first acrescenta: r em: (fim first filhos indexOf: fim last)]].
		rs := {r}].
	self runs: rs poe: t.
	"o valor também vira o padrão do formulário: atualizar campos no Word volta ao padrão"
	(c tipo = #formulario and: [t size <= 255]) ifTrue: [
		((c dono um: 'w:ffData') ifNotNil: [:ff | ff um: 'w:textInput']) ifNotNil: [:ti | ti garante: 'w:default' com: {'w:val'. t}]].
	c tipo = #mesclagem ifTrue: [self desliga: c mantendo: rs first]! !

!ImperiumDocxNovo methodsFor: 'private'!
ehEstiloDeExemplo: id
	"o estilo 'Placeholder Text' tem nome fixo; o identificador muda com o idioma"
	(zip tem: 'word/styles.xml') ifFalse: [^false].
	^(self parte: 'word/styles.xml') elementos anySatisfy: [:s | (s em: 'w:styleId') = id and: [((s um: 'w:name') ifNotNil: [:n | n em: 'w:val']) = 'Placeholder Text']]! !

!ImperiumDocxNovo methodsFor: 'private'!
desliga: c mantendo: r
	"campo de mala direta preenchido vira texto comum, senão a atualização de campos traria o nome de volta"
	c dono nomeCompleto = 'w:fldSimple' ifTrue: [^c pares first first troca: c dono por: {r}].
	c pares do: [:par |
		#('w:fldChar' 'w:instrText') do: [:n | par last tiraOs: n].
		(par last ~~ r and: [par last elementos allSatisfy: [:e | e nomeCompleto = 'w:rPr']]) ifTrue: [par first tira: par last]]! !

!ImperiumDocxNovo methodsFor: 'private'!
paiDe: umNo em: raiz
	self anda: raiz faz: [:pai :f | f == umNo ifTrue: [^pai]].
	^nil! !

!ImperiumDocxNovo methodsFor: 'private'!
runs: rs poe: t
	"o texto vai para o primeiro run, com o formato dele; os outros perdem o texto"
	rs asArray withIndexDo: [:r :i | self run: r poe: (i = 1 ifTrue: [t] ifFalse: [''])]! !

!ImperiumDocxNovo methodsFor: 'private'!
run: r poe: t
	| i |
	i := r filhos findFirst: [:f | f isString not and: [self ehTexto: f]].
	#('w:t' 'w:tab' 'w:br' 'w:cr' 'w:noBreakHyphen' 'w:ptab') do: [:n | r tiraOs: n].
	(i = 0 or: [i > (r filhos size + 1)]) ifTrue: [i := r filhos size + 1].
	(self conteudo: t) reverseDo: [:n | r acrescenta: n em: i]! !

!ImperiumDocxNovo methodsFor: 'private'!
ehTexto: f
	^#('w:t' 'w:tab' 'w:br' 'w:cr' 'w:noBreakHyphen' 'w:ptab') includes: f nomeCompleto! !

!ImperiumDocxNovo class methodsFor: 'private'!
conteudo: t
	"os elementos de um texto: w:t, w:tab e w:br"
	| l ini fecha |
	l := OrderedCollection new. ini := 1.
	fecha := [:i | i > ini ifTrue: [l add: ((ImperiumDocXml novo: 'w:t') poeTexto: (t copyFrom: ini to: i - 1); yourself)]. ini := i + 1].
	1 to: t size do: [:i | | c |
		c := t at: i.
		c = Character tab ifTrue: [fecha value: i. l add: (ImperiumDocXml novo: 'w:tab')].
		c = Character lf ifTrue: [
			(i > 1 and: [(t at: i - 1) = Character cr]) ifTrue: [ini := i + 1] ifFalse: [fecha value: i. l add: (ImperiumDocXml novo: 'w:br')]].
		c = Character cr ifTrue: [fecha value: i. l add: (ImperiumDocXml novo: 'w:br')]].
	fecha value: t size + 1.
	^l! !

!ImperiumDocxNovo methodsFor: 'private'!
conteudo: t
	^self class conteudo: t! !

!ImperiumDocxNovo methodsFor: 'trocar'!
troca: antigo por: novo
	"Em todo o documento, cabeçalho e rodapé, mesmo com o texto partido em vários runs; fica o formato de onde o trecho começa. Answer quantas trocas"
	| n |
	antigo isEmpty ifTrue: [^ImperiumErro signal: 'troca: o texto procurado está vazio'].
	n := 0.
	self partesDeTexto do: [:p | | q |
		q := 0.
		self paragrafosDe: (self parte: p) do: [:x | q := q + (self noParagrafo: x troca: antigo por: novo)].
		q > 0 ifTrue: [mudadas add: p. n := n + q]].
	^n! !

!ImperiumDocxNovo methodsFor: 'private'!
noParagrafo: p troca: antigo por: novo
	| segs ws t acha i |
	segs := OrderedCollection new.
	ws := WriteStream on: String new.
	(self runsDe: p) do: [:r | r filhos do: [:f | f isString ifFalse: [
		f nomeCompleto = 'w:t'
			ifTrue: [segs add: {r. f. ws position + 1. f texto size}. ws nextPutAll: f texto]
			ifFalse: [(#('w:rPr' 'w:lastRenderedPageBreak') includes: f nomeCompleto) ifFalse: [ws nextPut: (Character codePoint: 1)]]]]].
	t := ws contents.
	acha := OrderedCollection new. i := 1.
	[(i := t indexOfSubCollection: antigo startingAt: i) > 0] whileTrue: [acha add: i. i := i + antigo size].
	acha reverseDo: [:ini | | fim primeiro |
		fim := ini + antigo size - 1. primeiro := true.
		segs do: [:s | | a b x |
			a := ini max: s third. b := fim min: s third + s fourth - 1.
			a <= b ifTrue: [
				x := s second texto.
				s second poeTexto: (x copyFrom: 1 to: a - s third) , (primeiro ifTrue: [novo] ifFalse: ['']) , (x copyFrom: b - s third + 2 to: x size).
				primeiro := false]]].
	acha isEmpty ifFalse: [segs do: [:s | | x |
		x := s second texto.
		((x includes: Character lf) or: [(x includes: Character tab) or: [x includes: Character cr]]) ifTrue: [s first troca: s second por: (self conteudo: x)]]].
	^acha size! !

!ImperiumDocxNovo methodsFor: 'tabelas'!
tabela: n linha: l coluna: c poe: valor
	"linha e coluna desde 1, a 1ª linha é o cabeçalho; coluna conta pela grade (célula mesclada ocupa várias)"
	| ls |
	mudadas add: principal.
	n > self elementosTabela size ifTrue: [^ImperiumErro signal: 'o documento tem ' , self elementosTabela size printString , ' tabela(s)'].
	ls := self celulasDe: (self elementosTabela at: n).
	(l > ls size or: [c > (ls at: l) size]) ifTrue: [^ImperiumErro signal: 'a tabela ' , n printString , ' não tem a célula ' , l printString , ',' , c printString].
	self celula: ((ls at: l) at: c) poe: valor asString! !

!ImperiumDocxNovo methodsFor: 'private'!
celula: tc poe: t
	| ps rs |
	ps := (tc varios: 'w:p') asArray.
	(tc um: 'w:tbl') ifNil: [2 to: ps size do: [:i | tc tira: (ps at: i)]].
	rs := self runsDe: ps first.
	rs isEmpty ifTrue: [ | r |
		r := ps first acrescenta: (ImperiumDocXml novo: 'w:r').
		((ps first um: 'w:pPr') ifNotNil: [:pp | pp um: 'w:rPr']) ifNotNil: [:rp | r acrescenta: rp copia].
		rs := {r}].
	self runs: rs poe: t! !

!ImperiumDocxNovo methodsFor: 'tabelas'!
tabela: n repete: l com: valores
	"A linha l é o modelo: vira uma linha por elemento de valores (Array de textos, na ordem das células), com o mesmo formato"
	| tbl tr |
	mudadas add: principal.
	n > self elementosTabela size ifTrue: [^ImperiumErro signal: 'o documento tem ' , self elementosTabela size printString , ' tabela(s)'].
	tbl := self elementosTabela at: n.
	tr := (tbl varios: 'w:tr') at: l.
	tbl troca: tr por: (valores collect: [:v | | nova cs |
		nova := tr copia. cs := (nova varios: 'w:tc') asArray.
		v size > cs size ifTrue: [^ImperiumErro signal: 'a linha modelo tem ' , cs size printString , ' células e vieram ' , v size printString , ' valores'].
		v withIndexDo: [:x :i | self celula: (cs at: i) poe: x asString].
		nova])! !

!ImperiumDocxNovo methodsFor: 'propriedades'!
propriedade: nome poe: valor
	"nome como em propriedades: 'titulo', 'autor', 'assunto'..."
	| par core r tipos |
	par := self class nomesDePropriedade detect: [:p | p first = nome] ifNone: [^ImperiumErro signal: 'propriedade desconhecida: ' , nome].
	core := 'docProps/core.xml'.
	((zip tem: core) or: [partes includesKey: core]) ifFalse: [
		partes at: core put: (ImperiumDocXml ler: '<cp:coreProperties xmlns:cp="http://schemas.openxmlformats.org/package/2006/metadata/core-properties" xmlns:dc="http://purl.org/dc/elements/1.1/" xmlns:dcterms="http://purl.org/dc/terms/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"/>').
		self relacao: 'http://schemas.openxmlformats.org/package/2006/relationships/metadata/core-properties' alvo: core em: '_rels/.rels'.
		tipos := self muda: '[Content_Types].xml'.
		tipos acrescenta: (ImperiumDocXml novo: 'Override' com: {'PartName'. '/' , core. 'ContentType'. 'application/vnd.openxmlformats-package.core-properties+xml'})].
	r := self muda: core.
	(r garante: par second) esvazia; poeTexto: valor asString! !

!ImperiumDocxNovo methodsFor: 'propriedades'!
propriedadesDe: autor
	"autor e último a gravar = autor; comentários, assunto, palavras-chave, categoria e situação vazios (limpeza de metadados antes de entregar)"
	self propriedade: 'autor' poe: autor; propriedade: 'modificadoPor' poe: autor.
	#('comentarios' 'assunto' 'palavras' 'categoria' 'situacao') do: [:p | self propriedade: p poe: '']! !

!ImperiumDocxNovo methodsFor: 'private'!
relacao: tipo alvo: alvo em: arquivoDeRelacoes
	"answer o id novo"
	| raiz n id |
	((zip tem: arquivoDeRelacoes) or: [partes includesKey: arquivoDeRelacoes]) ifFalse: [
		partes at: arquivoDeRelacoes put: (ImperiumDocXml ler: '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"/>')].
	raiz := self muda: arquivoDeRelacoes.
	n := 1.
	[id := 'rId' , n printString. raiz elementos anySatisfy: [:r | (r em: 'Id') = id]] whileTrue: [n := n + 1].
	raiz acrescenta: (ImperiumDocXml novo: 'Relationship' com: {'Id'. id. 'Type'. tipo. 'Target'. alvo}).
	^id! !

!ImperiumDocxNovo methodsFor: 'montar'!
esvazia
	"tira o corpo; ficam o timbre, o rodapé, os estilos e a página"
	| b s |
	b := self corpoMudado. s := b um: 'w:sectPr'.
	b esvazia.
	s ifNotNil: [b acrescenta: s]! !

!ImperiumDocxNovo methodsFor: 'private'!
noFim: umNo
	"no fim do corpo, antes da seção"
	| b i |
	b := self corpoMudado.
	i := b filhos findFirst: [:f | f isString not and: [f nomeCompleto = 'w:sectPr']].
	^i = 0 ifTrue: [b acrescenta: umNo] ifFalse: [b acrescenta: umNo em: i]! !

!ImperiumDocxNovo methodsFor: 'montar'!
paragrafo
	"parágrafo sem nada, no estilo normal do modelo"
	^ImperiumDocPar em: (self noFim: (ImperiumDocXml novo: 'w:p'))! !

!ImperiumDocxNovo methodsFor: 'montar'!
par: texto
	"corpo de texto: Arial 12, justificado, entrelinha 1,5, recuo de 1,25 cm; **negrito** e *itálico* no texto"
	^self paragrafo justificado; entrelinha: 1.5; depois: 0; antes: 0; recuo: 1.25; texto: texto; yourself! !

!ImperiumDocxNovo methodsFor: 'montar'!
legenda: texto
	"Arial 10 negrito, centrada, presa ao quadro que vem depois"
	^self paragrafo centro; entrelinha: 1; depois: 3; antes: 6; tamanho: 10; negrito; texto: texto; juntoDoProximo; yourself! !

!ImperiumDocxNovo methodsFor: 'montar'!
quebraDePagina
	(self noFim: (ImperiumDocXml novo: 'w:p')) acrescenta: ((ImperiumDocXml novo: 'w:r') acrescenta: (ImperiumDocXml novo: 'w:br' com: #('w:type' 'page')); yourself)! !

!ImperiumDocxNovo methodsFor: 'montar'!
quadro: cabecalho linhas: linhas
	^self quadro: cabecalho linhas: linhas larguras: nil centro: #() total: false corpo: 9! !

!ImperiumDocxNovo methodsFor: 'montar'!
quadro: cabecalho linhas: linhas larguras: mm centro: colunas total: temTotal corpo: pt
	"Quadro com cabeçalho azul repetido em cada folha, bordas cinza, linhas que não se partem. larguras em mm (nil = 160 mm divididos por igual); colunas centradas (desde 1); total: a última linha em negrito sobre verde"
	| tbl grade larg util col linha n |
	n := cabecalho size.
	larg := mm ifNil: [(1 to: n) collect: [:i | 160 / n]].
	util := self larguraUtil.
	col := (util * 635 // n / 635) rounded printString.
	tbl := self noFim: (ImperiumDocXml novo: 'w:tbl').
	(tbl garante: 'w:tblPr')
		garante: 'w:tblW' com: #('w:type' 'auto' 'w:w' '0');
		garante: 'w:jc' com: #('w:val' 'center');
		garante: 'w:tblLayout' com: #('w:type' 'fixed');
		garante: 'w:tblLook' com: #('w:firstColumn' '1' 'w:firstRow' '1' 'w:lastColumn' '0' 'w:lastRow' '0' 'w:noHBand' '0' 'w:noVBand' '1' 'w:val' '04A0').
	self bordas: tbl.
	grade := tbl garante: 'w:tblGrid'.
	n timesRepeat: [grade acrescenta: (ImperiumDocXml novo: 'w:gridCol' com: {'w:w'. col})].
	linha := [:valores :fundo :bloco | | tr |
		tr := tbl acrescenta: (ImperiumDocXml novo: 'w:tr').
		(tr garante: 'w:trPr') acrescenta: (ImperiumDocXml novo: 'w:cantSplit').
		1 to: n do: [:j | | tc p |
			tc := tr acrescenta: (ImperiumDocXml novo: 'w:tc').
			(tc garante: 'w:tcPr') garante: 'w:tcW' com: {'w:w'. (self class twipsMm: (larg at: j)) printString. 'w:type'. 'dxa'}.
			fundo ifNotNil: [self sombreia: tc cor: fundo].
			p := ImperiumDocPar em: (tc acrescenta: (ImperiumDocXml novo: 'w:p')).
			p depois: 0; entrelinha: 1; juntoDoProximo.
			j <= valores size ifTrue: [bloco value: p value: j value: (valores at: j) asString]].
		tr].
	((linha value: cabecalho value: '1F4E78' value: [:p :j :v |
		p centro; run: v negrito: true italico: nil tamanho: pt cor: 'FFFFFF' oriental: false]) um: 'w:trPr') acrescenta: (ImperiumDocXml novo: 'w:tblHeader').
	linhas withIndexDo: [:l :i | | ultima |
		ultima := temTotal and: [i = linhas size].
		linha value: l value: (ultima ifTrue: ['E2EFDA'] ifFalse: [nil]) value: [:p :j :v |
			(colunas includes: j) ifTrue: [p centro] ifFalse: [p esquerda].
			(ImperiumDocPar separa: v por: '**') withIndexDo: [:x :k | x isEmpty ifFalse: [
				p run: x negrito: (ultima or: [k even]) italico: nil tamanho: pt cor: nil oriental: false]]]].
	self paragrafo depois: 2.
	^tbl! !

!ImperiumDocxNovo methodsFor: 'montar'!
sombreia: tc cor: hex
	(tc garante: 'w:tcPr') garante: 'w:shd' com: {'w:val'. 'clear'. 'w:color'. 'auto'. 'w:fill'. hex}! !

!ImperiumDocxNovo methodsFor: 'montar'!
bordas: tbl
	| b |
	b := (tbl garante: 'w:tblPr') garante: 'w:tblBorders'.
	#('w:top' 'w:left' 'w:bottom' 'w:right' 'w:insideH' 'w:insideV') do: [:l |
		b garante: l com: #('w:val' 'single' 'w:sz' '4' 'w:space' '0' 'w:color' 'BFBFBF')]! !

!ImperiumDocxNovo class methodsFor: 'medidas'!
twipsCm: cm
	^((cm * 360000) truncated / 635) rounded! !

!ImperiumDocxNovo class methodsFor: 'medidas'!
twipsMm: mm
	^((mm * 36000) truncated / 635) rounded! !

!ImperiumDocxNovo methodsFor: 'pagina'!
secao
	"a página da última seção"
	^self corpoMudado garante: 'w:sectPr'! !

!ImperiumDocxNovo methodsFor: 'pagina'!
larguraUtil
	"entre as margens, em vigésimos de ponto"
	| s m |
	s := self secao. m := s um: 'w:pgMar'.
	^((s um: 'w:pgSz') ifNil: [12240] ifNotNil: [:z | (ImperiumDocXml inteiro: (z em: 'w:w'))])
		- (m ifNil: [2880] ifNotNil: [(ImperiumDocXml inteiro: (m em: 'w:left')) + (ImperiumDocXml inteiro: (m em: 'w:right'))])! !

!ImperiumDocxNovo methodsFor: 'pagina'!
esquerda: e direita: d alto: a baixo: b cabecalho: c rodape: r
	"em cm"
	| f |
	f := [:x | (self class twipsCm: x) printString].
	self secao garante: 'w:pgMar' com: {'w:left'. f value: e. 'w:right'. f value: d. 'w:top'. f value: a. 'w:bottom'. f value: b. 'w:header'. f value: c. 'w:footer'. f value: r}! !

!ImperiumDocxNovo methodsFor: 'pagina'!
margensTimbre
	"margens para papel timbrado com cabeçalho alto: 3 / 2 / 4,5 / 3 cm, cabeçalho a 1,7 e rodapé a 1,2 cm"
	self esquerda: 3 direita: 2 alto: 4.5 baixo: 3 cabecalho: 1.7 rodape: 1.2! !

!ImperiumDocxNovo methodsFor: 'pagina'!
limpaRodape
	"tira o texto 'Página…' do rodapé, sem mexer na marca"
	self limpaRodapeCom: #('Página')! !

!ImperiumDocxNovo methodsFor: 'pagina'!
limpaRodapeCom: textos
	"tira do rodapé o texto dos parágrafos que contêm um dos textos dados (ex.: #('Página' 'Empresa Exemplo Ltda.')), sem mexer na marca"
	(self partesComo: 'footer') do: [:n | ((self muda: n) varios: 'w:p') do: [:p | | t |
		t := p textoDoParagrafo.
		(textos anySatisfy: [:x | t includesSubString: x]) ifTrue: [p tiraOs: 'w:r']]]! !

!ImperiumDocxNovo methodsFor: 'pagina'!
semLinhaNoTimbre
	"tira a linha (borda de parágrafo) do cabeçalho e do rodapé"
	(self partesComo: 'header') , (self partesComo: 'footer') do: [:n | ((self muda: n) varios: 'w:p') do: [:p |
		(p um: 'w:pPr') ifNotNil: [:pp | pp tiraOs: 'w:pBdr']]]! !

!ImperiumDocxNovo methodsFor: 'pagina'!
numeraNoAlto
	"número da página no alto, à direita, no cabeçalho comum da 1ª seção"
	| ref rel s alvo |
	s := ((self corpo todosOs: 'w:sectPr') ifEmpty: [^ImperiumErro signal: 'o modelo não tem seção']) first.
	ref := (s varios: 'w:headerReference') detect: [:h | (h em: 'w:type') = 'default'] ifNone: [^ImperiumErro signal: 'o modelo não tem cabeçalho comum'].
	rel := (self parte: self relacoes) elementos detect: [:r | (r em: 'Id') = (ref em: 'r:id')].
	alvo := (self muda: self pastaPrincipal , (rel em: 'Target')) acrescenta: (ImperiumDocXml novo: 'w:p') em: 1.
	^(ImperiumDocPar em: alvo) direita; depois: 0; tamanho: 10; campo: ' PAGE '; yourself! !

!ImperiumDocxNovo methodsFor: 'private'!
pastaPrincipal
	^principal copyFrom: 1 to: (principal findLast: [:c | c = $/])! !

!ImperiumDocxNovo methodsFor: 'private'!
relacoes
	^self pastaPrincipal , '_rels/' , (principal copyFrom: self pastaPrincipal size + 1 to: principal size) , '.rels'! !

!ImperiumDocxNovo methodsFor: 'montar'!
imagem: arquivo larguraMm: mm
	"PNG ou JPG num parágrafo centrado, na proporção do arquivo. Answer o ImperiumDocPar"
	| p |
	p := self paragrafo centro; yourself.
	self imagem: arquivo larguraMm: mm em: p no.
	^p! !

!ImperiumDocxNovo methodsFor: 'private'!
imagem: arquivo larguraMm: mm em: p
	| b dim ext n nome id cx cy num tipos |
	b := (ImperiumArquivo em: arquivo) bytes.
	dim := self class medidaDaImagem: b.
	ext := dim third.
	n := 1.
	[nome := 'word/media/image' , n printString , '.' , ext. (self nomes , novas keys asArray) anySatisfy: [:x | ('word/media/image' , n printString , '.*') match: x]] whileTrue: [n := n + 1].
	novas at: nome put: b.
	tipos := self muda: '[Content_Types].xml'.
	(tipos elementos anySatisfy: [:t | t nome = 'Default' and: [(t em: 'Extension') asLowercase = ext]])
		ifFalse: [tipos acrescenta: (ImperiumDocXml novo: 'Default' com: {'Extension'. ext. 'ContentType'. ext = 'png' ifTrue: ['image/png'] ifFalse: ['image/jpeg']}) em: 1].
	id := self relacao: 'http://schemas.openxmlformats.org/officeDocument/2006/relationships/image' alvo: '/' , nome em: self relacoes.
	mudadas add: principal.
	num := 1 + ((self documento todosOs: 'wp:docPr') inject: 0 into: [:m :e | m max: ((ImperiumDocXml inteiro: (e em: 'id')) ifNil: [0])]).
	cx := (mm * 36000) rounded printString. cy := (mm * 36000 * dim second / dim first) rounded printString.
	p acrescenta: (ImperiumDocXml ler: '<w:r xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:drawing><wp:inline xmlns:wp="http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing" distT="0" distB="0" distL="0" distR="0"><wp:extent cx="' , cx , '" cy="' , cy , '"/><wp:docPr id="' , num printString , '" name="Imagem ' , num printString , '"/><wp:cNvGraphicFramePr><a:graphicFrameLocks xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" noChangeAspect="1"/></wp:cNvGraphicFramePr><a:graphic xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main"><a:graphicData uri="http://schemas.openxmlformats.org/drawingml/2006/picture"><pic:pic xmlns:pic="http://schemas.openxmlformats.org/drawingml/2006/picture"><pic:nvPicPr><pic:cNvPr id="0" name="Imagem ' , num printString , '"/><pic:cNvPicPr/></pic:nvPicPr><pic:blipFill><a:blip xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" r:embed="' , id , '"/><a:stretch><a:fillRect/></a:stretch></pic:blipFill><pic:spPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="' , cx , '" cy="' , cy , '"/></a:xfrm><a:prstGeom prst="rect"/></pic:spPr></pic:pic></a:graphicData></a:graphic></wp:inline></w:drawing></w:r>')! !

!ImperiumDocxNovo class methodsFor: 'medidas'!
medidaDaImagem: b
	"{largura. altura. 'png' ou 'jpg'} em pixels, pelo começo do arquivo"
	| i m |
	(b size > 24 and: [(b copyFrom: 1 to: 4) = #[137 80 78 71]]) ifTrue: [^{b uint32At: 17 bigEndian: true. b uint32At: 21 bigEndian: true. 'png'}].
	(b size > 4 and: [(b at: 1) = 255 and: [(b at: 2) = 216]]) ifFalse: [^ImperiumErro signal: 'só PNG e JPG entram no documento'].
	i := 3.
	[i + 8 < b size] whileTrue: [
		(b at: i) = 255 ifFalse: [^ImperiumErro signal: 'JPG estragado'].
		m := b at: i + 1.
		((m between: 192 and: 207) and: [(#(196 200 204) includes: m) not]) ifTrue: [
			^{(b at: i + 7) * 256 + (b at: i + 8). (b at: i + 5) * 256 + (b at: i + 6). 'jpg'}].
		m = 255 ifTrue: [i := i + 1] ifFalse: [i := i + 2 + ((b at: i + 2) * 256 + (b at: i + 3))]].
	^ImperiumErro signal: 'JPG sem medida'! !

!ImperiumDocxNovo methodsFor: 'gravar'!
gravarEm: umCaminho
	"Arquivo novo; nunca por cima. Answer o caminho"
	| z todas |
	ImperiumCaminho confereSaida: umCaminho entradas: {self caminho}.
	(ImperiumCaminho existe: umCaminho) ifTrue: [^ImperiumErro signal: 'já existe, nada gravado: ' , umCaminho].
	z := ImperiumZipNovo new.
	todas := self nomes , ((partes keys reject: [:k | zip tem: k]) asArray).
	todas do: [:n | (n endsWith: '/') ifFalse: [
		(mudadas includes: n)
			ifTrue: [z add: n texto: (self parte: n) xml]
			ifFalse: [z add: n bytes: (zip bytesDe: n)]]].
	novas keysAndValuesDo: [:n :b | z add: n bytes: b].
	z gravarEm: umCaminho.
	^umCaminho! !

!ImperiumDocPar class methodsFor: 'criar'!
em: umNo
	^self new setNo: umNo! !

!ImperiumDocPar class methodsFor: 'texto'!
separa: t por: marca
	"como o split do Python"
	| l i j |
	l := OrderedCollection new. i := 1.
	[(j := t indexOfSubCollection: marca startingAt: i) > 0] whileTrue: [l add: (t copyFrom: i to: j - 1). i := j + marca size].
	l add: (t copyFrom: i to: t size).
	^l! !

!ImperiumDocPar methodsFor: 'private'!
setNo: umNo
	"fonte = {nome. tamanho. negrito. itálico. cor} do texto que ainda vai entrar"
	no := umNo. fonte := {'Arial'. 12. false. false. nil}! !

!ImperiumDocPar methodsFor: 'acesso'!
no
	^no! !

!ImperiumDocPar methodsFor: 'acesso'!
textoTodo
	^no textoDoParagrafo! !

!ImperiumDocPar methodsFor: 'private'!
pr
	^no garante: 'w:pPr'! !

!ImperiumDocPar methodsFor: 'paragrafo'!
centro
	self pr garante: 'w:jc' com: #('w:val' 'center')! !

!ImperiumDocPar methodsFor: 'paragrafo'!
esquerda
	self pr garante: 'w:jc' com: #('w:val' 'left')! !

!ImperiumDocPar methodsFor: 'paragrafo'!
direita
	self pr garante: 'w:jc' com: #('w:val' 'right')! !

!ImperiumDocPar methodsFor: 'paragrafo'!
justificado
	self pr garante: 'w:jc' com: #('w:val' 'both')! !

!ImperiumDocPar methodsFor: 'paragrafo'!
recuo: cm
	"da primeira linha"
	self pr garante: 'w:ind' com: {'w:firstLine'. (ImperiumDocxNovo twipsCm: cm) printString}! !

!ImperiumDocPar methodsFor: 'paragrafo'!
semRecuo
	self pr tiraOs: 'w:ind'! !

!ImperiumDocPar methodsFor: 'paragrafo'!
entrelinha: vezes
	self pr garante: 'w:spacing' com: {'w:line'. (vezes * 240) rounded printString. 'w:lineRule'. 'auto'}! !

!ImperiumDocPar methodsFor: 'paragrafo'!
antes: pt
	self pr garante: 'w:spacing' com: {'w:before'. (pt * 20) rounded printString}! !

!ImperiumDocPar methodsFor: 'paragrafo'!
depois: pt
	self pr garante: 'w:spacing' com: {'w:after'. (pt * 20) rounded printString}! !

!ImperiumDocPar methodsFor: 'paragrafo'!
juntoDoProximo
	self pr garante: 'w:keepNext'! !

!ImperiumDocPar methodsFor: 'paragrafo'!
estilo: identificador
	"o identificador do estilo no modelo ('Ttulo1' no Word em português)"
	self pr garante: 'w:pStyle' com: {'w:val'. identificador}! !

!ImperiumDocPar methodsFor: 'private'!
nosRuns: umBloco
	(no varios: 'w:r') do: [:r | umBloco value: (r garante: 'w:rPr')]! !

!ImperiumDocPar methodsFor: 'letra'!
tamanho: pt
	fonte at: 2 put: pt.
	self nosRuns: [:rp | rp garante: 'w:sz' com: {'w:val'. (pt * 2) rounded printString}]! !

!ImperiumDocPar methodsFor: 'letra'!
fonte: nome
	fonte at: 1 put: nome.
	self nosRuns: [:rp | rp garante: 'w:rFonts' com: {'w:ascii'. nome. 'w:hAnsi'. nome. 'w:eastAsia'. nome}]! !

!ImperiumDocPar methodsFor: 'letra'!
negrito
	"o parágrafo inteiro"
	fonte at: 3 put: true.
	self nosRuns: [:rp | self liga: 'w:b' em: rp como: true]! !

!ImperiumDocPar methodsFor: 'letra'!
italico
	fonte at: 4 put: true.
	self nosRuns: [:rp | self liga: 'w:i' em: rp como: true]! !

!ImperiumDocPar methodsFor: 'letra'!
cor: hex
	fonte at: 5 put: hex.
	self nosRuns: [:rp | rp garante: 'w:color' com: {'w:val'. hex}]! !

!ImperiumDocPar methodsFor: 'private'!
liga: marca em: rp como: sim
	sim
		ifTrue: [rp tiraOs: marca. rp garante: marca]
		ifFalse: [rp garante: marca com: #('w:val' '0')]! !

!ImperiumDocPar methodsFor: 'texto'!
texto: t
	"acrescenta; **negrito** e *itálico*"
	(self class separa: t por: '**') withIndexDo: [:parte :i |
		(self class separa: parte por: '*') withIndexDo: [:s :j | s isEmpty ifFalse: [
			self run: s negrito: ((fonte at: 3) or: [i even]) italico: ((fonte at: 4) or: [j even]) tamanho: (fonte at: 2) cor: (fonte at: 5) oriental: true]]]! !

!ImperiumDocPar methodsFor: 'texto'!
textoCru: t
	"acrescenta sem ler os asteriscos"
	self run: t negrito: (fonte at: 3) italico: (fonte at: 4) tamanho: (fonte at: 2) cor: (fonte at: 5) oriental: true! !

!ImperiumDocPar methodsFor: 'private'!
run: t negrito: b italico: i tamanho: pt cor: hex oriental: o
	"nil em negrito ou itálico = o do estilo"
	| r rp |
	r := no acrescenta: (ImperiumDocXml novo: 'w:r').
	rp := r garante: 'w:rPr'.
	rp garante: 'w:rFonts' com: {'w:ascii'. fonte at: 1. 'w:hAnsi'. fonte at: 1} , (o ifTrue: [{'w:eastAsia'. fonte at: 1}] ifFalse: [#()]).
	b ifNotNil: [self liga: 'w:b' em: rp como: b].
	i ifNotNil: [self liga: 'w:i' em: rp como: i].
	hex ifNotNil: [rp garante: 'w:color' com: {'w:val'. hex}].
	rp garante: 'w:sz' com: {'w:val'. (pt * 2) rounded printString}.
	(ImperiumDocxNovo conteudo: t) do: [:n | r acrescenta: n].
	^r! !

!ImperiumDocPar methodsFor: 'texto'!
campo: instrucao
	"campo do Word (' PAGE ', ' NUMPAGES ', ' DATE '); o valor aparece quando o Word atualiza"
	self campo: instrucao valor: '1'! !

!ImperiumDocPar methodsFor: 'texto'!
campo: instrucao valor: provisorio
	{ImperiumDocXml novo: 'w:fldChar' com: #('w:fldCharType' 'begin').
	 (ImperiumDocXml novo: 'w:instrText' com: #('xml:space' 'preserve')) poeTexto: instrucao; yourself.
	 ImperiumDocXml novo: 'w:fldChar' com: #('w:fldCharType' 'separate').
	 nil.
	 ImperiumDocXml novo: 'w:fldChar' com: #('w:fldCharType' 'end')} do: [:x |
		| r |
		r := self run: (x ifNil: [provisorio] ifNotNil: ['']) negrito: nil italico: nil tamanho: (fonte at: 2) cor: nil oriental: false.
		x ifNotNil: [r acrescenta: x]]! !

!ImperiumDocPar methodsFor: 'printing'!
printOn: aStream
	no ifNil: [^super printOn: aStream].
	aStream nextPutAll: 'ImperiumDocPar '''; nextPutAll: (ImperiumNome curto: self textoTodo em: 60); nextPut: $'! !
