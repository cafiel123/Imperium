'Imperium-Pdf: um PDF como objeto (ImperiumPdf: informação, texto, procura), imagem de folha ou região (ImperiumPdfRender), busca em lote (ImperiumPdfBusca), juntar faixas (ImperiumPdfMontagem) e os comandos pdf-* do cx (ImperiumPdfCx). 26/12/2026.'!

Object subclass: #ImperiumPdf
	instanceVariableNames: 'caminho ficha'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Pdf'!

Object subclass: #ImperiumPdfAchado
	instanceVariableNames: 'folha trecho'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Pdf'!

Object subclass: #ImperiumPdfRender
	instanceVariableNames: 'caminho folhas dpi regiao unidade busca margem maximoOcorrencias motor maximoMp avisos'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Pdf'!

Object subclass: #ImperiumPdfImagem
	instanceVariableNames: 'arquivo folha total medida rotacao dpi regiao aviso'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Pdf'!

Object subclass: #ImperiumPdfBusca
	instanceVariableNames: 'termos lugares regex exato contexto maximo achados semTexto erros ignorados reserva quantos comAchado ms'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Pdf'!

Object subclass: #ImperiumPdfMontagem
	instanceVariableNames: 'saida partes base iguais porCima folhas diferentes avisos'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Pdf'!

Object subclass: #ImperiumPdfCx
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Pdf'!

!ImperiumPdf commentStamp: 'W05 26/Dec/2026' prior: 0!
Um PDF pelo caminho completo. Só lê.
	p := ImperiumPdf em: 'C:\x\a.pdf'.   p folhas.  p info.  p titulo.  p sumario.
	p texto: '3-5'.   p procurar: 'QDF'.
	p imagem: 1 em: 'C:\saida'.   p imagens folhas: '1-3'; dpi: 200; regiao: #carimbo; em: 'C:\saida'.
	p comparaCom: 'C:\x\assinado.pdf'.
Seleção de folhas em toda a família: número, '3-5,8', '10-' (até o fim), '-4', 'todas', coleção de números ou nil (todas).!

!ImperiumPdfRender commentStamp: 'W05 26/Dec/2026' prior: 0!
PNG de folhas ou regiões, para olhar. Nunca sobrescreve (nome (2).png). em: pasta responde ImperiumLista de ImperiumPdfImagem; texto dá as linhas do pdf_render.py.
regiao: #carimbo #topo #base #esquerda #direita #centro #q1..#q4, 'x0,y0,x1,y1' ou Array, na unidade: #frac (padrão) #pt #mm, origem no alto à esquerda. busca: recorta em volta de cada ocorrência.!

!ImperiumPdfBusca commentStamp: 'W05 26/Dec/2026' prior: 0!
Termo(s) no texto de vários PDFs e pastas (com as subpastas): (ImperiumPdfBusca termos: #('QDF-01') em: #('C:\x')) roda. Opções: regex, exato, contexto: maximoPorArquivo:. Resultado: achados (ImperiumTabela), texto (relatório), semTexto, erros, gravar: (.csv ou .md).!

!ImperiumPdfMontagem commentStamp: 'W05 26/Dec/2026' prior: 0!
Junta faixas de PDFs num arquivo novo: (ImperiumPdfMontagem em: 'C:\s.pdf') partes: #('C:\a.pdf:1-10' 'C:\b.pdf'); base: 'C:\antes.pdf' iguais: '1-10'; roda. Confere o número de folhas e, com base:iguais:, que o texto dessas folhas não mudou.!

!ImperiumPdfCx commentStamp: 'W05 26/Dec/2026' prior: 0!
Linha de comando: registra na ImperiumCaixa os comandos pdf-info, pdf-texto, pdf-render e pdf-monta do cx.py e mais pdf-busca, pdf-compara, pdf-comprime e pdf-assina (os scripts avulsos), com as mesmas opções.!


"======================== ImperiumPdf ========================"!

!ImperiumPdf class methodsFor: 'criar'!
em: umCaminho
	| c |
	c := ImperiumCaminho absoluto: umCaminho asString.
	((ImperiumCaminho existe: c) and: [(ImperiumCaminho ehPasta: c) not]) ifFalse: [^ImperiumErro signal: 'o PDF não existe: ' , c].
	^self new setCaminho: c! !

!ImperiumPdf class methodsFor: 'folhas'!
numeros: selecao de: total
	"'3-5,8' -> #(3 4 5 8), só as que existem; nil, '' e 'todas' = todas"
	| r |
	(selecao isNil or: [selecao = '']) ifTrue: [^(1 to: total) asArray].
	selecao isInteger ifTrue: [^(selecao between: 1 and: total) ifTrue: [{selecao}] ifFalse: [#()]].
	selecao isString ifFalse: [^selecao asArray select: [:n | n between: 1 and: total]].
	r := OrderedCollection new.
	(selecao findTokens: ',') do: [:parte | | t i a b |
		t := ImperiumPdfPy apara: parte.
		(#('todas' '*') includes: t) ifTrue: [^(1 to: total) asArray].
		i := t indexOf: $- ifAbsent: [0].
		i = 0
			ifTrue: [t isEmpty ifFalse: [r add: (self inteiro: t ou: 0 de: selecao)]]
			ifFalse: [
				a := self inteiro: (ImperiumPdfPy apara: (t copyFrom: 1 to: i - 1)) ou: 1 de: selecao.
				b := self inteiro: (ImperiumPdfPy apara: (t copyFrom: i + 1 to: t size)) ou: total de: selecao.
				r addAll: ((a max: 1) to: (b min: total))]].
	^(r select: [:n | n between: 1 and: total]) asArray! !

!ImperiumPdf class methodsFor: 'folhas'!
inteiro: t ou: padrao de: selecao
	t isEmpty ifTrue: [^padrao].
	(t allSatisfy: [:c | c codePoint between: 48 and: 57]) ifFalse: [^ImperiumErro signal: 'folhas: não entendi ''' , selecao , ''' (use 3-5,8)'].
	^t asNumber! !

!ImperiumPdf class methodsFor: 'saida'!
novaSaida: umCaminho entradas: lista porCima: sim
	"Caminho completo, com a pasta criada; recusa a própria entrada e, sem porCima, arquivo que já existe"
	| s |
	s := ImperiumCaminho absoluto: umCaminho.
	ImperiumCaminho confereSaida: s entradas: (lista reject: [:e | e isNil]).
	(sim ~~ true and: [ImperiumCaminho existe: s]) ifTrue: [
		^ImperiumErro signal: 'já existe ' , s , '. Use porCima: true (--por-cima) ou outro nome'].
	ImperiumCaminho garantePasta: (ImperiumCaminho pastaDe: s).
	^s! !

!ImperiumPdf class methodsFor: 'saida'!
comTemporaria: umBloco
	"Pasta própria em %LOCALAPPDATA%\imperium_trabalho\imperium_pdf, apagada no fim"
	| pasta |
	pasta := (ImperiumCaminho tmp: 'imperium_pdf') , '\' , ImperiumWin32 idDoProcessoAtual printString , '_' , Time millisecondClockValue printString , '_' , (1000000 atRandom) printString.
	ImperiumCaminho garantePasta: pasta.
	^[umBloco value: pasta] ensure: [[pasta asDirectoryEntry recursiveDelete] on: Error do: [:e | e return: nil]]! !

!ImperiumPdf class methodsFor: 'saida'!
avisoDeAssinatura: umCaminho motor: m
	"nil, ou o aviso de que a saída perde a assinatura digital da entrada"
	| n |
	n := m pede: 'nbytes' com: {'arq'. umCaminho}.
	^n = 0 ifTrue: [nil] ifFalse: ['aviso: ' , (ImperiumCaminho nome: umCaminho) , ' tem ' , n printString , ' assinatura(s) digital(is); na saída elas deixam de valer']! !

!ImperiumPdf methodsFor: 'initialization'!
setCaminho: c
	caminho := c! !

!ImperiumPdf methodsFor: 'informacao'!
caminho
	^caminho! !

!ImperiumPdf methodsFor: 'private'!
ficha
	^ficha ifNil: [ficha := ImperiumPdfMotor durante: [:m | | d f |
		d := (m abre: caminho) copy.
		f := (d at: 'n') = 0 ifTrue: [nil] ifFalse: [(m folhas: #(1) de: caminho quer: #('medida')) first].
		d at: 'folha' put: f.
		d]]! !

!ImperiumPdf methodsFor: 'informacao'!
folhas
	"número de folhas"
	^self ficha at: 'n'! !

!ImperiumPdf methodsFor: 'informacao'!
titulo
	"título interno ('' se não houver)"
	^self ficha at: 'titulo'! !

!ImperiumPdf methodsFor: 'informacao'!
criptografado
	^self ficha at: 'cripto'! !

!ImperiumPdf methodsFor: 'informacao'!
tamanho
	^(ImperiumItem em: caminho) tamanho! !

!ImperiumPdf methodsFor: 'informacao'!
medidaMm
	"#(largura altura) da 1ª folha"
	^self class mm: (self ficha at: 'folha')! !

!ImperiumPdf class methodsFor: 'folhas'!
mm: folha
	| r |
	r := folha at: 'rect'.
	^ImperiumPdfPy tupla: {(r at: 3) asFloat - (r at: 1) asFloat / 72 * 25.4. (r at: 4) asFloat - (r at: 2) asFloat / 72 * 25.4}! !

!ImperiumPdf methodsFor: 'informacao'!
info
	"Uma linha: folhas, tamanho, formato da 1ª folha e título interno"
	| m |
	m := self medidaMm.
	^(ImperiumCaminho nome: caminho) , ': ' , self folhas printString , ' folhas · ' , (ImperiumBr mb: self tamanho) , ' · 1ª folha ' ,
		m first printString , '×' , m second printString , ' mm · título interno: ' , (self titulo isEmpty ifTrue: ['(vazio)'] ifFalse: [self titulo]) ,
		(self criptografado ifTrue: [' · CRIPTOGRAFADO'] ifFalse: [''])! !

!ImperiumPdf methodsFor: 'informacao'!
medidas
	"ImperiumTabela com a largura e a altura em mm e a rotação de cada folha"
	^ImperiumTabela colunas: #('folha' 'largura mm' 'altura mm' 'rotação')
		linhas: ((ImperiumPdfMotor durante: [:m | m folhas: (1 to: self folhas) de: caminho quer: #('medida')]) asArray collect: [:f | | r |
			r := self class mm: f.
			{f at: 'p'. r first. r second. f at: 'rot'}])! !

!ImperiumPdf methodsFor: 'informacao'!
sumario
	"ImperiumTabela nível, título, folha"
	^ImperiumTabela colunas: #('nivel' 'titulo' 'folha')
		linhas: ((ImperiumPdfMotor durante: [:m | m abre: caminho. m pede: 'sumario' com: {'arq'. caminho}]) asArray collect: [:l | l asArray first: 3])! !

!ImperiumPdf methodsFor: 'informacao'!
assinaturasDigitais
	"quantas assinaturas digitais (/ByteRange) o arquivo traz"
	^ImperiumPdfMotor durante: [:m | m pede: 'nbytes' com: {'arq'. caminho}]! !

!ImperiumPdf methodsFor: 'texto'!
textos: selecao
	"Array de folha -> texto"
	^ImperiumPdfMotor durante: [:m | | r |
		r := OrderedCollection new.
		m folhas: (self class numeros: selecao de: self folhas) de: caminho quer: #('texto') emGruposDe: 40 do: [:f | r add: (f at: 'p') -> (f at: 'texto')].
		r asArray]! !

!ImperiumPdf methodsFor: 'texto'!
texto
	^self texto: nil! !

!ImperiumPdf methodsFor: 'texto'!
texto: selecao
	"Texto das folhas; mais de uma folha, com '=== fl. n ===' antes de cada"
	| ts |
	ts := self textos: selecao.
	ts size = 1 ifTrue: [^ImperiumPdfPy apara: ts first value].
	^self comTitulos: ts! !

!ImperiumPdf methodsFor: 'private'!
comTitulos: ts
	^String streamContents: [:ws |
		ts do: [:t | ws nextPut: Character lf; nextPutAll: '=== fl. '; print: t key; nextPutAll: ' ==='; nextPut: Character lf; nextPutAll: (ImperiumPdfPy apara: t value)]
			separatedBy: [ws nextPut: Character lf]]! !

!ImperiumPdf methodsFor: 'texto'!
procurar: umTermo
	^self procurar: umTermo em: nil contexto: 70! !

!ImperiumPdf methodsFor: 'texto'!
procurar: umTermo em: selecao
	^self procurar: umTermo em: selecao contexto: 70! !

!ImperiumPdf methodsFor: 'texto'!
procurar: umTermo em: selecao contexto: n
	"ImperiumLista de ImperiumPdfAchado, sem diferença de acento nem de caixa"
	| alvo achados |
	alvo := ImperiumNome dobra: umTermo.
	alvo isEmpty ifTrue: [^ImperiumErro signal: 'procurar: termo vazio'].
	achados := OrderedCollection new.
	(self textos: selecao) do: [:t | | dt |
		dt := ImperiumNome dobra: t value.
		dt size = t value size ifFalse: [dt := ImperiumPdfPy dobra: t value].
		(self class ocorrencias: alvo em: dt) do: [:i | | trecho |
			trecho := t value copyFrom: (i - n max: 1) to: (i + alvo size - 1 + n min: t value size).
			(trecho includes: Character lf) ifTrue: [trecho := trecho copyReplaceAll: (String with: Character lf) with: ' '].
			achados add: (ImperiumPdfAchado new setFolha: t key trecho: trecho)]].
	^ImperiumLista de: achados! !

!ImperiumPdf class methodsFor: 'texto'!
ocorrencias: termo em: t
	"posições de início, sem sobreposição"
	| r i |
	r := OrderedCollection new.
	i := 1.
	[i := t indexOfSubCollection: termo startingAt: i ifAbsent: [0]. i > 0] whileTrue: [r add: i. i := i + termo size].
	^r! !

!ImperiumPdf methodsFor: 'imagem'!
imagens
	^ImperiumPdfRender de: caminho! !

!ImperiumPdf methodsFor: 'imagem'!
imagem: numero em: pasta
	"PNG da folha a 110 dpi; answer a ImperiumPdfImagem"
	^((self imagens folhas: numero) em: pasta) first! !

!ImperiumPdf methodsFor: 'comparar'!
comparaCom: outroCaminho
	^ImperiumPdfComparacao de: caminho com: outroCaminho! !

!ImperiumPdf methodsFor: 'printing'!
printOn: aStream
	caminho ifNil: [^super printOn: aStream].
	aStream nextPutAll: 'ImperiumPdf '; nextPutAll: (ficha ifNil: [caminho] ifNotNil: [self info])! !

!ImperiumPdfAchado methodsFor: 'acesso'!
setFolha: f trecho: t
	folha := f. trecho := t! !

!ImperiumPdfAchado methodsFor: 'acesso'!
folha
	^folha! !

!ImperiumPdfAchado methodsFor: 'acesso'!
trecho
	^trecho! !

!ImperiumPdfAchado methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'fl. '; print: folha; nextPutAll: ': …'; nextPutAll: trecho; nextPutAll: '…'! !


"======================== imagem ========================"!

!ImperiumPdfRender class methodsFor: 'criar'!
de: umCaminho
	^self new setCaminho: (ImperiumPdf em: umCaminho) caminho! !

!ImperiumPdfRender class methodsFor: 'regioes'!
atalhos
	^#(('carimbo' 0.62 0.70 1 1) ('topo' 0 0 1 0.25) ('base' 0 0.75 1 1) ('esquerda' 0 0 0.5 1) ('direita' 0.5 0 1 1) ('centro' 0.25 0.25 0.75 0.75)
		('q1' 0 0 0.5 0.5) ('q2' 0.5 0 1 0.5) ('q3' 0 0.5 0.5 1) ('q4' 0.5 0.5 1 1))! !

!ImperiumPdfRender class methodsFor: 'regioes'!
pastaPadrao
	^ImperiumCaminho tmp: 'pdf_render'! !

!ImperiumPdfRender methodsFor: 'initialization'!
setCaminho: c
	caminho := c. dpi := 110. unidade := #frac. margem := 60. maximoOcorrencias := 10. motor := #pymupdf. maximoMp := 40.0! !

!ImperiumPdfRender methodsFor: 'opcoes'!
folhas: selecao
	"padrão: a 1ª (com busca:, todas)"
	folhas := selecao! !

!ImperiumPdfRender methodsFor: 'opcoes'!
dpi: n
	dpi := n! !

!ImperiumPdfRender methodsFor: 'opcoes'!
zoom: fator
	"zoom 2 = 144 dpi"
	dpi := (fator * 72) truncated! !

!ImperiumPdfRender methodsFor: 'opcoes'!
regiao: umaRegiao
	"#carimbo…, 'x0,y0,x1,y1' ('0,5; 0,5; 1; 1' com vírgula decimal) ou Array de 4 números"
	regiao := umaRegiao! !

!ImperiumPdfRender methodsFor: 'opcoes'!
unidade: qual
	"#frac, #pt ou #mm"
	(#(#frac #pt #mm) includes: qual asSymbol) ifFalse: [^ImperiumErro signal: 'unidade: frac, pt ou mm'].
	unidade := qual asSymbol! !

!ImperiumPdfRender methodsFor: 'opcoes'!
busca: umTermo
	"uma imagem em volta de cada ocorrência"
	busca := umTermo! !

!ImperiumPdfRender methodsFor: 'opcoes'!
margem: pontos
	margem := pontos! !

!ImperiumPdfRender methodsFor: 'opcoes'!
maximoOcorrencias: n
	maximoOcorrencias := n! !

!ImperiumPdfRender methodsFor: 'opcoes'!
motor: qual
	"#pymupdf ou #poppler (outra renderização)"
	(#(#pymupdf #poppler) includes: qual asSymbol) ifFalse: [^ImperiumErro signal: 'motor: pymupdf ou poppler'].
	motor := qual asSymbol! !

!ImperiumPdfRender methodsFor: 'opcoes'!
maximoMp: n
	"acima disso o dpi é reduzido, com aviso"
	maximoMp := n asFloat! !

!ImperiumPdfRender methodsFor: 'gravar'!
em: pasta
	"ImperiumLista de ImperiumPdfImagem; pasta nil = a padrão, fora do Drive"
	| destino |
	destino := ImperiumCaminho garantePasta: (pasta isNil ifTrue: [self class pastaPadrao] ifFalse: [ImperiumCaminho absoluto: pasta]).
	^ImperiumPdfMotor durante: [:m | | total trabalhos radical |
		total := (m abre: caminho) at: 'n'.
		trabalhos := self trabalhosCom: m total: total.
		radical := ImperiumPdfPy radical: caminho em: 60.
		ImperiumLista de: (trabalhos collect: [:t | self grava: t em: destino radical: radical total: total motor: m])]! !

!ImperiumPdfRender methodsFor: 'private'!
trabalhosCom: m total: total
	"{folha. clip em pontos ou nil. sufixo}"
	| alvo r fichas |
	alvo := ImperiumPdf numeros: (folhas ifNil: [busca isNil ifTrue: [1] ifFalse: [nil]]) de: total.
	alvo isEmpty ifTrue: [^ImperiumErro signal: 'nenhuma folha: o PDF tem ' , total printString , ' (pedido: ' , folhas asString , ')'].
	r := OrderedCollection new.
	busca isNil ifTrue: [
		fichas := m folhas: alvo de: caminho quer: #('medida').
		fichas do: [:f | | c | c := self clipDe: f. r add: {f. c first. c second}].
		^r].
	alvo do: [:n |
		r size < maximoOcorrencias ifTrue: [ | f i |
			f := (m folhas: {n} de: caminho quer: #('medida') termo: busca) first.
			i := 0.
			(f at: 'busca') do: [:q | | v |
				i := i + 1.
				v := self dobro: q.
				r size < maximoOcorrencias ifTrue: [
					r add: {f. self recorta: {(v at: 1) - margem. (v at: 2) - margem. (v at: 3) + margem. (v at: 4) + margem} na: f. 'busca' , i printString}]]]].
	r isEmpty ifTrue: [^ImperiumErro signal: '''' , busca , ''' não encontrado no texto das páginas ' , alvo first printString , '–' , alvo last printString , ' (PDF digitalizado não tem texto).'].
	^r! !

!ImperiumPdfRender methodsFor: 'private'!
dobro: lista
	^lista asArray collect: [:v | v asFloat]! !

!ImperiumPdfRender methodsFor: 'private'!
recorta: c na: f
	| r x |
	r := self dobro: (f at: 'rect').
	x := {(c at: 1) max: (r at: 1). (c at: 2) max: (r at: 2). (c at: 3) min: (r at: 3). (c at: 4) min: (r at: 4)}.
	((x at: 1) < (x at: 3) and: [(x at: 2) < (x at: 4)]) ifFalse: [^ImperiumErro signal: 'região fora da folha ' , (f at: 'p') printString].
	^x! !

!ImperiumPdfRender methodsFor: 'private'!
clipDe: f
	"{clip ou nil. sufixo}"
	| r w h atalho k c |
	regiao isNil ifTrue: [^{nil. ''}].
	r := self dobro: (f at: 'rect').
	w := (r at: 3) - (r at: 1). h := (r at: 4) - (r at: 2).
	atalho := (regiao isString) ifTrue: [self class atalhos detect: [:a | a first = regiao asString] ifNone: [nil]].
	atalho ifNotNil: [^{{(atalho at: 2) * w. (atalho at: 3) * h. (atalho at: 4) * w. (atalho at: 5) * h}. atalho first}].
	c := self numerosDaRegiao.
	unidade = #frac ifTrue: [c := {(c at: 1) * w. (c at: 2) * h. (c at: 3) * w. (c at: 4) * h}].
	unidade = #mm ifTrue: [k := 72 / 25.4. c := c collect: [:v | v * k]].
	^{self recorta: c na: f. 'reg'}! !

!ImperiumPdfRender methodsFor: 'private'!
numerosDaRegiao
	| partes |
	partes := regiao isString
		ifFalse: [regiao asArray]
		ifTrue: [((regiao includes: $;)
			ifTrue: [(regiao findTokens: ';') collect: [:t | (ImperiumPdfPy apara: t) copyReplaceAll: ',' with: '.']]
			ifFalse: [((regiao reject: [:c | c = Character space]) findTokens: ',')]) asArray].
	partes := partes collect: [:v | v isNumber ifTrue: [v asFloat] ifFalse: [
		((v notEmpty and: [v allSatisfy: [:c | c isDigit or: [c = $. or: [c = $-]]]]) and: [v last isDigit and: [v first ~= $.]])
			ifFalse: [^ImperiumErro signal: 'região: não entendi ''' , regiao asString , ''''].
		v asNumber asFloat]].
	partes size = 4 ifFalse: [^ImperiumErro signal: 'região: são 4 números (x0,y0,x1,y1) ou um atalho: ' , (ImperiumPdfPy junta: (self class atalhos collect: [:a | a first]) com: ', ')].
	^partes! !

!ImperiumPdfRender methodsFor: 'private'!
dpiPara: area
	"{dpi. aviso ou nil}"
	| mp novo |
	mp := ((area at: 3) - (area at: 1) / 72 * dpi) * ((area at: 4) - (area at: 2) / 72 * dpi) / 1.0e6.
	mp <= maximoMp ifTrue: [^{dpi. nil}].
	novo := (dpi * (maximoMp / mp) sqrt) truncated.
	^{novo. 'dpi reduzido de ' , dpi printString , ' para ' , novo printString , ' (' , (ImperiumBr de: (ImperiumPdfPy fixo: mp casas: 1) asNumber asFloat) ,
		' MP > ' , (ImperiumBr de: maximoMp) , ' MP; use --max-mp para mudar)'}! !

!ImperiumPdfRender methodsFor: 'private'!
grava: t em: destino radical: radical total: total motor: m
	| f clip area d nome |
	f := t first. clip := t second.
	area := clip ifNil: [self dobro: (f at: 'rect')].
	d := self dpiPara: area.
	nome := radical , '_p' , (f at: 'p') printString , (t third isEmpty ifTrue: [''] ifFalse: ['_' , t third]) , '.png'.
	nome := ImperiumCaminho livre: destino , '\' , nome.
	motor = #poppler
		ifTrue: [self poppler: (f at: 'p') clip: clip dpi: d first em: nome]
		ifFalse: [m pede: 'render' com: {'arq'. caminho. 'p'. f at: 'p'. 'dpi'. d first. 'clip'. clip. 'png'. nome}].
	^ImperiumPdfImagem new setArquivo: nome folha: f total: total dpi: d first regiao: clip aviso: d second! !

!ImperiumPdfRender methodsFor: 'private'!
poppler: n clip: clip dpi: d em: nome
	| exe args k r |
	exe := ImperiumCaminho executavel: 'pdftoppm'.
	exe isNil ifTrue: [^ImperiumErro signal: 'pdftoppm (poppler) não encontrado; use motor: #pymupdf'].
	args := OrderedCollection withAll: {'-f'. n printString. '-l'. n printString. '-r'. d printString. '-png'. '-singlefile'}.
	clip ifNotNil: [
		k := d / 72.0.
		args addAll: {'-x'. ((clip at: 1) * k) truncated printString. '-y'. ((clip at: 2) * k) truncated printString.
			'-W'. ((clip at: 3) - (clip at: 1) * k) truncated printString. '-H'. ((clip at: 4) - (clip at: 2) * k) truncated printString}].
	r := (ImperiumProcesso programa: exe argumentos: args asArray , {caminho. nome copyFrom: 1 to: nome size - 4}) limite: 600; executa.
	r ok ifFalse: [^ImperiumErro signal: 'pdftoppm: ' , (ImperiumNome curto: (r erro isEmpty ifTrue: [r printString] ifFalse: [r erro]) em: 300)]! !

!ImperiumPdfImagem methodsFor: 'acesso'!
setArquivo: a folha: f total: n dpi: d regiao: c aviso: v
	arquivo := a. folha := f at: 'p'. total := n. medida := ImperiumPdf mm: f. rotacao := f at: 'rot'. dpi := d. regiao := c. aviso := v! !

!ImperiumPdfImagem methodsFor: 'acesso'!
arquivo
	^arquivo! !

!ImperiumPdfImagem methodsFor: 'acesso'!
folha
	^folha! !

!ImperiumPdfImagem methodsFor: 'acesso'!
dpi
	^dpi! !

!ImperiumPdfImagem methodsFor: 'acesso'!
aviso
	^aviso! !

!ImperiumPdfImagem methodsFor: 'acesso'!
linha
	"a linha que o pdf_render.py imprime"
	^arquivo , '  (pág. ' , folha printString , '/' , total printString , ', folha ' , medida first printString , '×' , medida second printString , ' mm, rot ' ,
		rotacao printString , '°, ' , dpi printString , ' dpi' , (regiao isNil ifTrue: [''] ifFalse: [', região ' , (ImperiumPdfPy repr: (ImperiumPdfPy tupla: regiao)) , ' pt']) , ')'! !

!ImperiumPdfImagem methodsFor: 'printing'!
printOn: aStream
	arquivo ifNil: [^super printOn: aStream].
	aviso ifNotNil: [aStream nextPutAll: 'aviso: '; nextPutAll: aviso; nextPut: Character lf].
	aStream nextPutAll: self linha! !


"======================== busca em lote ========================"!

!ImperiumPdfBusca class methodsFor: 'criar'!
termos: umaLista em: lugares
	"cada um: texto ou coleção de textos; lugares = PDFs e pastas"
	^self new setTermos: (umaLista isString ifTrue: [{umaLista}] ifFalse: [umaLista asArray])
		lugares: (lugares isString ifTrue: [{lugares}] ifFalse: [lugares asArray])! !

!ImperiumPdfBusca methodsFor: 'initialization'!
setTermos: t lugares: l
	(t isEmpty or: [t anySatisfy: [:x | (ImperiumPdfPy colapsa: x) isEmpty]]) ifTrue: [^ImperiumErro signal: 'busca: termo vazio'].
	termos := t. lugares := l. regex := false. exato := false. contexto := 70. maximo := 50! !

!ImperiumPdfBusca methodsFor: 'opcoes'!
regex
	"os termos são expressões regulares do Python"
	regex := true! !

!ImperiumPdfBusca methodsFor: 'opcoes'!
exato
	"diferencia maiúscula e acento"
	exato := true! !

!ImperiumPdfBusca methodsFor: 'opcoes'!
contexto: n
	contexto := n! !

!ImperiumPdfBusca methodsFor: 'opcoes'!
maximoPorArquivo: n
	maximo := n! !

!ImperiumPdfBusca methodsFor: 'executar'!
roda
	| t0 |
	t0 := Time millisecondClockValue.
	achados := OrderedCollection new. semTexto := OrderedCollection new. erros := OrderedCollection new. ignorados := OrderedCollection new. reserva := OrderedCollection new.
	quantos := 0.
	ImperiumPdfMotor durante: [:m |
		self arquivosDo: [:arq :rel | quantos := quantos + 1. self procuraEm: arq relativo: rel motor: m]].
	comAchado := (achados collect: [:a | a last]) asSet size.
	ms := Time millisecondClockValue - t0! !

!ImperiumPdfBusca methodsFor: 'private'!
arquivosDo: umBloco
	lugares do: [:l | | c |
		c := l.
		(ImperiumCaminho ehPasta: c)
			ifTrue: [
				(c size > 3 and: [c last = $\ or: [c last = $/]]) ifTrue: [c := c allButLast].
				ImperiumListagem percorre: c ordenada: true fora: #() do: [:i |
					(i nome asLowercase endsWith: '.pdf') ifTrue: [umBloco value: i caminho value: i relativo]]]
			ifFalse: [
				((c asLowercase endsWith: '.pdf') and: [ImperiumCaminho existe: c])
					ifTrue: [umBloco value: c value: (ImperiumCaminho nome: c)]
					ifFalse: [ignorados add: c]]]! !

!ImperiumPdfBusca methodsFor: 'private'!
procuraEm: arq relativo: rel motor: m
	"Pelo PyMuPDF; se o arquivo não abrir nele, pelo pdftotext"
	| antes |
	antes := achados size.
	[ | n | n := (m abre: arq) at: 'n'.
	  self folhasDe: n leitura: [:ns | (m folhas: ns de: arq quer: #('corrido')) asArray collect: [:f | f at: 'corrido']] arquivo: arq relativo: rel motor: m]
		on: ImperiumErro do: [:e | | t falha |
			falha := e messageText.
			[achados size > antes] whileTrue: [achados removeLast].
			t := self pelosTextosDoPoppler: arq falha: falha.
			t ifNotNil: [reserva add: {arq. falha}. self folhasDe: t size leitura: [:ns | ns collect: [:i | t at: i]] arquivo: arq relativo: rel motor: m].
			e return: nil].
	[m fechaDocumento: arq] on: ImperiumErro do: [:e | e return: nil]! !

!ImperiumPdfBusca methodsFor: 'private'!
pelosTextosDoPoppler: arq falha: falha
	| exe r t partes |
	exe := ImperiumCaminho executavel: 'pdftotext'.
	exe isNil ifTrue: [erros add: {arq. falha , '; pdftotext não encontrado'}. ^nil].
	r := (ImperiumProcesso programa: exe argumentos: {'-enc'. 'UTF-8'. arq. '-'}) limite: 300; maximoDeBytes: 67108864; executa.
	r ok ifFalse: [
		t := r erro isEmpty ifTrue: [r printString] ifFalse: [ImperiumWin32 textoDeUtf8: r bytesErro].
		t := (t copyFrom: 1 to: (t size min: 200)) reject: [:c | c = Character cr].
		erros add: {arq. t}. ^nil].
	t := r saida.
	partes := OrderedCollection new.
	[t isEmpty] whileFalse: [ | i |
		i := t indexOf: Character newPage ifAbsent: [t size + 1].
		partes add: (ImperiumPdfPy colapsa: (t copyFrom: 1 to: i - 1)).
		i >= t size ifTrue: [i = t size ifTrue: [partes add: '']. t := ''] ifFalse: [t := t copyFrom: i + 1 to: t size]].
	partes isEmpty ifTrue: [partes add: ''].
	^partes asArray! !

!ImperiumPdfBusca methodsFor: 'private'!
folhasDe: n leitura: leBloco arquivo: arq relativo: rel motor: m
	"Lê 25 folhas por vez; para no máximo por arquivo"
	| cont algum |
	cont := 0. algum := false.
	1 to: n by: 25 do: [:ini | | ns textos spans |
		ns := (ini to: (ini + 24 min: n)) asArray.
		textos := leBloco value: ns.
		(textos anySatisfy: [:t | t notEmpty]) ifTrue: [algum := true].
		spans := self spansEm: textos motor: m.
		1 to: ns size do: [:k |
			1 to: termos size do: [:q |
				((spans at: k) at: q) do: [:s |
					cont < maximo ifTrue: [
						achados add: {rel. ns at: k. n. termos at: q. self trechoDe: (textos at: k) span: s. arq}.
						cont := cont + 1]]].
			cont >= maximo ifTrue: [
				achados add: {rel. ''. ''. ''. '(parou em ' , maximo printString , ' ocorrências; use --max-por-arquivo)'. arq}.
				^self]]].
	algum ifFalse: [semTexto add: arq]! !

!ImperiumPdfBusca methodsFor: 'private'!
spansEm: textos motor: m
	"Por texto, por termo: lista de {início. fim} (base 0, fim exclusivo)"
	| alvos ts |
	alvos := exato ifTrue: [textos] ifFalse: [textos collect: [:t | ImperiumPdfPy dobra: t]].
	regex ifTrue: [
		^m pede: 'acha' com: {'padroes'. (termos collect: [:t | exato ifTrue: [{t. 0}] ifFalse: [{ImperiumNome semAcento: t. 2}]]). 'textos'. alvos. 'maximo'. maximo}].
	ts := termos collect: [:t | ImperiumPdfPy colapsa: (exato ifTrue: [t] ifFalse: [ImperiumPdfPy dobra: t])].
	^alvos collect: [:a | ts collect: [:t | (ImperiumPdf ocorrencias: t em: a) asArray collect: [:i | {i - 1. i - 1 + t size}]]]! !

!ImperiumPdfBusca methodsFor: 'private'!
trechoDe: t span: s
	| i f |
	i := s first. f := s last.
	^(i > contexto ifTrue: ['…'] ifFalse: ['']) , (t copyFrom: (i - contexto max: 0) + 1 to: i) , '«' , (t copyFrom: i + 1 to: f) , '»' ,
		(t copyFrom: f + 1 to: (f + contexto min: t size)) , (f + contexto < t size ifTrue: ['…'] ifFalse: [''])! !

!ImperiumPdfBusca methodsFor: 'private'!
feito
	achados ifNil: [self roda]! !

!ImperiumPdfBusca methodsFor: 'resultado'!
achados
	"ImperiumTabela arquivo, página, páginas, termo, trecho, caminho completo"
	self feito.
	^ImperiumTabela colunas: #('arquivo' 'página' 'páginas' 'termo' 'trecho' 'caminho completo') linhas: achados asArray! !

!ImperiumPdfBusca methodsFor: 'resultado'!
semTexto
	"PDFs digitalizados, sem camada de texto"
	self feito.
	^semTexto asArray! !

!ImperiumPdfBusca methodsFor: 'resultado'!
erros
	"Array de {caminho. motivo}"
	self feito.
	^erros asArray! !

!ImperiumPdfBusca methodsFor: 'resultado'!
peloPoppler
	"Array de {caminho. motivo}: PDFs que o PyMuPDF não leu e o pdftotext leu"
	self feito.
	^reserva asArray! !

!ImperiumPdfBusca methodsFor: 'resultado'!
ignorados
	"lugares que não são PDF nem pasta"
	self feito.
	^ignorados asArray! !

!ImperiumPdfBusca methodsFor: 'resultado'!
cabecalho
	self feito.
	^'# Busca ' , (ImperiumPdfPy repr: termos asOrderedCollection) , ' em ' , quantos printString , ' PDF(s): ' , achados size printString , ' ocorrência(s) em ' ,
		comAchado printString , ' arquivo(s) (' , (ImperiumPdfPy fixo: ms / 1000 casas: 0) , ' s)'! !

!ImperiumPdfBusca methodsFor: 'resultado'!
texto
	"relatório em Markdown, como o do pdf_texto_busca.py"
	| lf |
	lf := Character lf.
	^String streamContents: [:ws |
		ws nextPutAll: self cabecalho; nextPut: lf.
		achados isEmpty ifFalse: [
			ws nextPut: lf; nextPutAll: (ImperiumNome tabelaMd: #('arquivo' 'pág.' 'termo' 'trecho') linhas: (achados collect: [:a |
				{a at: 1. (a at: 2) = '' ifTrue: [''] ifFalse: [(a at: 2) printString , '/' , (a at: 3) printString]. a at: 4. a at: 5}]))].
		semTexto isEmpty ifFalse: [
			ws nextPut: lf; nextPut: lf; nextPutAll: '## Sem camada de texto ('; print: semTexto size; nextPutAll: ') — digitalizados; olhar com pdf_render.py'; nextPut: lf.
			semTexto do: [:x | ws nextPut: lf; nextPutAll: '- '; nextPutAll: x]].
		erros isEmpty ifFalse: [
			ws nextPut: lf; nextPut: lf; nextPutAll: '## Não abriram ('; print: erros size; nextPut: $); nextPut: lf.
			erros do: [:x | ws nextPut: lf; nextPutAll: '- '; nextPutAll: x first; nextPutAll: ': '; nextPutAll: x second]]]! !

!ImperiumPdfBusca methodsFor: 'resultado'!
gravar: umCaminho
	"Em .csv (';', UTF-8 com BOM) ou .md; nunca sobre arquivo existente. Answer a linha de resumo."
	self feito.
	(ImperiumCaminho existe: umCaminho) ifTrue: [^ImperiumErro signal: 'já existe ' , umCaminho].
	(ImperiumCaminho extensao: umCaminho) = '.csv'
		ifTrue: [ImperiumCsv gravar: {self achados colunas} , achados asArray em: umCaminho]
		ifFalse: [
			(ImperiumCaminho extensao: umCaminho) = '.md' ifFalse: [^ImperiumErro signal: 'gravar: use .csv ou .md'].
			(ImperiumArquivo em: umCaminho) gravar: (self texto copyReplaceAll: (String with: Character lf) with: (String with: Character cr with: Character lf))].
	^self cabecalho , (String with: Character lf) , '→ ' , umCaminho! !

!ImperiumPdfBusca methodsFor: 'printing'!
printOn: aStream
	achados ifNil: [^aStream nextPutAll: 'ImperiumPdfBusca '; nextPutAll: (ImperiumPdfPy repr: termos asOrderedCollection)].
	aStream nextPutAll: (self cabecalho allButFirst: 2).
	semTexto isEmpty ifFalse: [aStream nextPutAll: '; sem texto: '; print: semTexto size].
	erros isEmpty ifFalse: [aStream nextPutAll: '; não abriram: '; print: erros size].
	reserva isEmpty ifFalse: [aStream nextPutAll: '; lidos pelo pdftotext: '; print: reserva size].
	ignorados isEmpty ifFalse: [aStream nextPutAll: '; ignorados: '; print: ignorados size]! !


"======================== juntar faixas ========================"!

!ImperiumPdfMontagem class methodsFor: 'criar'!
em: umCaminho
	^self new setSaida: umCaminho! !

!ImperiumPdfMontagem methodsFor: 'initialization'!
setSaida: s
	saida := s. porCima := false. partes := #()! !

!ImperiumPdfMontagem methodsFor: 'opcoes'!
partes: lista
	"'C:\a.pdf' (inteiro), 'C:\a.pdf:3-9,12' ou {'C:\a.pdf'. seleção de folhas}"
	partes := lista asArray collect: [:p | p isString ifTrue: [self separa: p] ifFalse: [p asArray]]! !

!ImperiumPdfMontagem methodsFor: 'opcoes'!
base: umPdf iguais: selecao
	"confere que essas folhas da saída têm o mesmo texto das folhas de mesmo número da base"
	base := umPdf. iguais := selecao! !

!ImperiumPdfMontagem methodsFor: 'opcoes'!
porCima: sim
	porCima := sim! !

!ImperiumPdfMontagem methodsFor: 'private'!
separa: p
	| i resto |
	i := p lastIndexOf: $: ifAbsent: [0].
	i <= 2 ifTrue: [^{p. nil}].
	resto := p copyFrom: i + 1 to: p size.
	(resto allSatisfy: [:c | '0123456789-,' includes: c]) ifFalse: [^{p. nil}].
	^{p copyFrom: 1 to: i - 1. resto}! !

!ImperiumPdfMontagem methodsFor: 'executar'!
roda
	"Grava ao lado (nome.parte) e só troca de nome depois de conferir a contagem"
	| alvo listas esperado parte |
	partes isEmpty ifTrue: [^ImperiumErro signal: 'montagem: faltam as partes'].
	alvo := ImperiumPdf novaSaida: saida entradas: (partes collect: [:p | p first]) , {base} porCima: porCima.
	avisos := OrderedCollection new.
	ImperiumPdfMotor durante: [:m |
		listas := partes collect: [:p | | arq |
			arq := (ImperiumPdf em: p first) caminho.
			{arq. ImperiumPdf numeros: p second de: ((m abre: arq) at: 'n')}].
		esperado := listas inject: 0 into: [:s :l | s + l second size].
		esperado = 0 ifTrue: [^ImperiumErro signal: 'montagem: nenhuma folha nas faixas pedidas'].
		(listas collect: [:l | l first]) asSet do: [:arq | (ImperiumPdf avisoDeAssinatura: arq motor: m) ifNotNil: [:a | avisos add: a]].
		parte := ImperiumCaminho livre: alvo , '.parte'.
		[folhas := m pede: 'monta' com: {'saida'. parte. 'partes'. listas}.
		 folhas = esperado ifFalse: [^ImperiumErro signal: 'saída com ' , folhas printString , ' folhas, esperado ' , esperado printString].
		 self class move: parte para: alvo]
			ifCurtailed: [self class apaga: parte].
		diferentes := (base isNil or: [iguais isNil]) ifTrue: [nil] ifFalse: [self confere: alvo motor: m]].
	saida := alvo! !

!ImperiumPdfMontagem methodsFor: 'private'!
confere: alvo motor: m
	| b s ns |
	b := (ImperiumPdf em: base) caminho.
	s := (m abre: b) at: 'n'.
	ns := ImperiumPdf numeros: iguais de: (s min: ((m abre: alvo) at: 'n')).
	^((m folhas: ns de: b quer: #('marca')) asArray with: (m folhas: ns de: alvo quer: #('marca')) asArray
		collect: [:x :y | (x at: 'marca') = (y at: 'marca') ifTrue: [nil] ifFalse: [x at: 'p']]) reject: [:x | x isNil]! !

!ImperiumPdfMontagem class methodsFor: 'arquivo'!
move: de para: destino
	"Copia por cima do destino, confere o SHA-256 e apaga a parte (nunca move sobre arquivo do Drive)"
	ImperiumCaixaWin copia: de para: destino.
	(ImperiumHash iguais: de e: destino) ifFalse: [^ImperiumErro signal: 'gravação incompleta: ' , destino].
	self apaga: de! !

!ImperiumPdfMontagem class methodsFor: 'arquivo'!
apaga: arq
	[arq asFileEntry exists ifTrue: [arq asFileEntry delete]] on: Error do: [:e | e return: nil]! !

!ImperiumPdfMontagem methodsFor: 'resultado'!
folhas
	^folhas! !

!ImperiumPdfMontagem methodsFor: 'resultado'!
diferentes
	"folhas com texto diferente da base; nil se não conferiu"
	^diferentes! !

!ImperiumPdfMontagem methodsFor: 'resultado'!
ok
	^folhas notNil and: [diferentes isNil or: [diferentes isEmpty]]! !

!ImperiumPdfMontagem methodsFor: 'resultado'!
texto
	| t lf |
	folhas ifNil: [self roda].
	lf := String with: Character lf.
	t := (ImperiumCaminho nome: saida) , ': ' , folhas printString , ' folhas, ' , (ImperiumBr mb: (ImperiumItem em: saida) tamanho).
	diferentes ifNotNil: [
		t := t , lf , 'folhas ' , iguais asString , ' contra ' , (ImperiumCaminho nome: base) , ': ' ,
			(diferentes isEmpty ifTrue: ['texto igual em todas'] ifFalse: ['DIFEREM ' , (ImperiumPdfPy repr: (diferentes first: (diferentes size min: 20)) asOrderedCollection)])].
	avisos do: [:a | t := t , lf , a].
	^t! !

!ImperiumPdfMontagem methodsFor: 'printing'!
printOn: aStream
	folhas ifNil: [^aStream nextPutAll: 'ImperiumPdfMontagem '; nextPutAll: saida asString].
	aStream nextPutAll: self texto! !


"======================== linha de comando ========================"!

!ImperiumPdfCx class methodsFor: 'registrar'!
registra
	ImperiumCaixa
		registra: 'pdf-info' bloco: [:a | self info: a];
		registra: 'pdf-texto' bloco: [:a | self texto: a];
		registra: 'pdf-render' bloco: [:a | self render: a];
		registra: 'pdf-monta' bloco: [:a | self monta: a];
		registra: 'pdf-busca' bloco: [:a | self busca: a];
		registra: 'pdf-compara' bloco: [:a | self compara: a];
		registra: 'pdf-comprime' bloco: [:a | self comprime: a];
		registra: 'pdf-assina' bloco: [:a | self assina: a]! !

!ImperiumPdfCx class methodsFor: 'private'!
opcoes: args aceitas: pares minimo: n uso: uso
	"{posicionais. opções}"
	| r |
	((args includes: '-h') or: [args includes: '--help']) ifTrue: [^ImperiumErro signal: 'uso: ' , uso].
	r := ImperiumCaixa opcoes: args aceitas: pares.
	r first size < n ifTrue: [^ImperiumErro signal: 'uso: ' , uso].
	^r! !

!ImperiumPdfCx class methodsFor: 'comandos'!
info: args
	| r p |
	r := self opcoes: args aceitas: #(('--toc' liga)) minimo: 1 uso: 'pdf-info ARQ [--toc]'.
	p := ImperiumPdf em: r first first.
	(r second includesKey: '--toc') ifFalse: [^p info].
	^ImperiumPdfMotor durante: [:m | String streamContents: [:ws |
		ws nextPutAll: p info.
		p sumario linhas do: [:l |
			ws nextPut: Character lf.
			l first timesRepeat: [ws nextPutAll: '  '].
			ws nextPutAll: l second; nextPutAll: ' … fl. '; print: l third]]]! !

!ImperiumPdfCx class methodsFor: 'comandos'!
texto: args
	| r o p achados |
	r := self opcoes: args aceitas: #(('--paginas' texto) ('--busca' texto) ('--contexto' inteiro)) minimo: 1 uso: 'pdf-texto ARQ [--paginas 3-5] [--busca T] [--contexto 70]'.
	o := r second.
	p := ImperiumPdf em: r first first.
	(o includesKey: '--busca') ifFalse: [^self semQuebraFinal: (p comTitulos: (p textos: (o at: '--paginas' ifAbsent: [nil])))].
	^ImperiumPdfMotor durante: [:m |
		achados := p procurar: (o at: '--busca') em: (o at: '--paginas' ifAbsent: [nil]) contexto: (o at: '--contexto' ifAbsent: [70]).
		String streamContents: [:ws |
			achados do: [:a | ws print: a; nextPut: Character lf].
			ws print: achados size; nextPutAll: ' ocorrência(s) de '''; nextPutAll: (o at: '--busca'); nextPutAll: ''' em ';
				print: (ImperiumPdf numeros: (o at: '--paginas' ifAbsent: [nil]) de: p folhas) size; nextPutAll: ' folha(s)']]! !

!ImperiumPdfCx class methodsFor: 'private'!
semQuebraFinal: t
	| n |
	n := t size.
	[n > 0 and: [(t at: n) = Character lf]] whileTrue: [n := n - 1].
	^t copyFrom: 1 to: n! !

!ImperiumPdfCx class methodsFor: 'comandos'!
render: args
	| r o x |
	r := self opcoes: args
		aceitas: #(('--pagina' inteiro) ('--paginas' texto) ('--dpi' inteiro) ('--zoom' numero) ('--regiao' texto) ('--unidade' texto) ('--busca' texto)
			('--margem' numero) ('--max-ocorrencias' inteiro) ('--motor' texto) ('--max-mp' numero) ('--saida' texto))
		minimo: 1 uso: 'pdf-render ARQ.pdf [--pagina N | --paginas 1-3,7] [--dpi 110 | --zoom 2] [--regiao carimbo|topo|base|esquerda|direita|centro|q1..q4|x0,y0,x1,y1] [--unidade frac|pt|mm] [--busca T --margem 60 --max-ocorrencias 10] [--motor pymupdf|poppler] [--max-mp 40] [--saida PASTA]'.
	o := r second.
	x := ImperiumPdfRender de: r first first.
	{'--pagina' -> #folhas:. '--paginas' -> #folhas:. '--dpi' -> #dpi:. '--zoom' -> #zoom:. '--regiao' -> #regiao:. '--unidade' -> #unidade:. '--busca' -> #busca:.
		'--margem' -> #margem:. '--max-ocorrencias' -> #maximoOcorrencias:. '--motor' -> #motor:. '--max-mp' -> #maximoMp:} do: [:p |
			(o at: p key ifAbsent: [nil]) ifNotNil: [:v | x perform: p value with: v]].
	^ImperiumPdfPy junta: ((x em: (o at: '--saida' ifAbsent: [nil])) asArray collect: [:i | i printString]) com: (String with: Character lf)! !

!ImperiumPdfCx class methodsFor: 'comandos'!
monta: args
	| r o x |
	r := self opcoes: args aceitas: #(('--base' texto) ('--iguais' texto) ('--por-cima' liga)) minimo: 2 uso: 'pdf-monta SAIDA PARTE.pdf[:3-9] ... [--base ANTES.pdf --iguais 1-457] [--por-cima]'.
	o := r second.
	x := (ImperiumPdfMontagem em: r first first) partes: r first allButFirst; base: (o at: '--base' ifAbsent: [nil]) iguais: (o at: '--iguais' ifAbsent: [nil]);
		porCima: (o includesKey: '--por-cima'); yourself.
	x roda.
	x ok ifFalse: [^ImperiumErro signal: x texto].
	^x texto! !

!ImperiumPdfCx class methodsFor: 'comandos'!
busca: args
	| r o x |
	r := self opcoes: args aceitas: #(('--termo' lista) ('--regex' liga) ('--exato' liga) ('--contexto' inteiro) ('--max-por-arquivo' inteiro) ('--saida' texto))
		minimo: 2 uso: 'pdf-busca TERMO PDF|PASTA ... [--termo T2] [--regex] [--exato] [--contexto 70] [--max-por-arquivo 50] [--saida achados.csv|.md]'.
	o := r second.
	x := ImperiumPdfBusca termos: {r first first} , (o at: '--termo' ifAbsent: [#()]) asArray em: r first allButFirst.
	(o includesKey: '--regex') ifTrue: [x regex].
	(o includesKey: '--exato') ifTrue: [x exato].
	x contexto: (o at: '--contexto' ifAbsent: [70]); maximoPorArquivo: (o at: '--max-por-arquivo' ifAbsent: [50]).
	x roda.
	^(o at: '--saida' ifAbsent: [nil]) ifNil: [self semQuebraFinal: x texto] ifNotNil: [:s | x gravar: s]! !

!ImperiumPdfCx class methodsFor: 'comandos'!
compara: args
	| r o x |
	r := self opcoes: args aceitas: #(('--saida' texto) ('--dpi' inteiro) ('--tol-px' inteiro) ('--sem-diffpdf' liga) ('--json' texto))
		minimo: 2 uso: 'pdf-compara ENVIADO ASSINADO (PDFs ou pastas) [--saida PASTA] [--dpi 50] [--tol-px 0] [--sem-diffpdf] [--json res.json]'.
	o := r second.
	x := ImperiumPdfComparacao de: r first first com: r first second.
	x saida: (o at: '--saida' ifAbsent: [nil]); dpi: (o at: '--dpi' ifAbsent: [50]); tolerancia: (o at: '--tol-px' ifAbsent: [0]); diffPdf: (o includesKey: '--sem-diffpdf') not.
	x roda.
	(o at: '--json' ifAbsent: [nil]) ifNotNil: [:j | x gravarJson: j].
	^x texto! !

!ImperiumPdfCx class methodsFor: 'comandos'!
comprime: args
	| r o x |
	r := self opcoes: args aceitas: #(('--dpi' inteiro) ('--qualidade' inteiro) ('--paginas' texto) ('--por-cima' liga))
		minimo: 2 uso: 'pdf-comprime ENTRADA.pdf SAIDA.pdf [--dpi 150] [--qualidade 75] [--paginas 1-558] [--por-cima]'.
	o := r second.
	x := (ImperiumPdfCompressao de: r first first em: r first second) dpi: (o at: '--dpi' ifAbsent: [150]); qualidade: (o at: '--qualidade' ifAbsent: [75]);
		folhas: (o at: '--paginas' ifAbsent: [nil]); porCima: (o includesKey: '--por-cima'); yourself.
	x roda.
	x ok ifFalse: [^ImperiumErro signal: x texto].
	^x texto! !

!ImperiumPdfCx class methodsFor: 'comandos'!
assina: args
	| r p modo x |
	r := self opcoes: args aceitas: #(('--por-cima' liga)) minimo: 3 uso: 'pdf-assina rodape|bloco ENTRADA.pdf SAIDA.pdf ASSINATURA.png FOLHAS · pdf-assina extrai ASSINADO.pdf SAIDA.png'.
	p := r first. modo := p first.
	modo = 'extrai' ifTrue: [^ImperiumPdfAssinatura extraiDe: p second em: p third].
	((#('rodape' 'bloco') includes: modo) and: [p size = 5]) ifFalse: [^ImperiumErro signal: 'uso: pdf-assina rodape|bloco ENTRADA.pdf SAIDA.pdf ASSINATURA.png FOLHAS'].
	x := (ImperiumPdfAssinatura de: p second em: p third) imagem: p fourth; porCima: (r second includesKey: '--por-cima'); yourself.
	x perform: (modo , ':') asSymbol with: p fifth.
	^x texto! !
