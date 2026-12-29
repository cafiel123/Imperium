'Imperium-Pdf-Compara: enviado × assinado, revisão × revisão (ImperiumPdfComparacao, ImperiumPdfPar, ImperiumPdfFolhaPar) e diferença de linhas de texto (ImperiumPdfLinhas). 26/12/2026.'!

Object subclass: #ImperiumPdfComparacao
	instanceVariableNames: 'a b saida dpi tolerancia diffPdf pares soA soB ms'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Pdf'!

Object subclass: #ImperiumPdfPar
	instanceVariableNames: 'a b dono dados folhas objetosA objetosB iguais'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Pdf'!

Object subclass: #ImperiumPdfFolhaPar
	instanceVariableNames: 'par numero fa fb igualConteudo igualPixels pasta dados novas'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Pdf'!

Object subclass: #ImperiumPdfLinhas
	instanceVariableNames: 'a b ondeEmB'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Pdf'!

!ImperiumPdfComparacao commentStamp: 'W05 26/Dec/2026' prior: 0!
Compara dois PDFs, ou duas pastas casando os arquivos pelo nome. Só lê.
	c := ImperiumPdfComparacao de: 'C:\enviado.pdf' com: 'C:\assinado.pdf'.
	c veredito.  c paginasDiferentes.  c tabela.  c texto (relatório do pdf_compara.py).  c gravarJson: 'C:\r.json'.
Opções antes de rodar: saida: (pasta dos PNG e PDF de diferença), dpi: 50, tolerancia: 0 (pixels por folha), diffPdf: true.
Ordem: SHA-256; o enviado está inteiro no começo do assinado?; folha a folha: formato, texto, conteúdo, recursos, imagens novas, anotações, pixels; por fim o diff-pdf.!

!ImperiumPdfLinhas commentStamp: 'W05 26/Dec/2026' prior: 0!
Diferença entre duas listas de linhas, pelo mesmo método do difflib do Python (maior bloco igual, com a regra das linhas repetidas demais). (ImperiumPdfLinhas de: l1 com: l2) mudancas -> '-linha' e '+linha'.!


"======================== diferença de linhas ========================"!

!ImperiumPdfLinhas class methodsFor: 'criar'!
de: l1 com: l2
	^self new setA: l1 asArray b: l2 asArray! !

!ImperiumPdfLinhas methodsFor: 'initialization'!
setA: l1 b: l2
	| teto |
	a := l1. b := l2.
	ondeEmB := Dictionary new.
	b withIndexDo: [:l :j | (ondeEmB at: l ifAbsentPut: [OrderedCollection new]) add: j].
	b size >= 200 ifTrue: [
		teto := b size // 100 + 1.
		ondeEmB := ondeEmB select: [:js | js size <= teto]]! !

!ImperiumPdfLinhas methodsFor: 'private'!
maiorDe: alo ate: ahi e: blo ate: bhi
	"{i. j. tamanho}; limites base 1, fim exclusivo"
	| bi bj n antes |
	bi := alo. bj := blo. n := 0.
	antes := Dictionary new.
	alo to: ahi - 1 do: [:i | | agora |
		agora := Dictionary new.
		(ondeEmB at: (a at: i) ifAbsent: [#()]) do: [:j | | k |
			(j >= blo and: [j < bhi]) ifTrue: [
				k := (antes at: j - 1 ifAbsent: [0]) + 1.
				agora at: j put: k.
				k > n ifTrue: [bi := i - k + 1. bj := j - k + 1. n := k]]].
		antes := agora].
	[bi > alo and: [bj > blo and: [(a at: bi - 1) = (b at: bj - 1)]]] whileTrue: [bi := bi - 1. bj := bj - 1. n := n + 1].
	[bi + n < ahi and: [bj + n < bhi and: [(a at: bi + n) = (b at: bj + n)]]] whileTrue: [n := n + 1].
	^{bi. bj. n}! !

!ImperiumPdfLinhas methodsFor: 'private'!
blocos
	"blocos iguais em ordem, os vizinhos juntos, com o de tamanho 0 no fim"
	| fila achados juntos |
	fila := OrderedCollection with: {1. a size + 1. 1. b size + 1}.
	achados := OrderedCollection new.
	[fila isEmpty] whileFalse: [ | f m |
		f := fila removeLast.
		m := self maiorDe: (f at: 1) ate: (f at: 2) e: (f at: 3) ate: (f at: 4).
		(m at: 3) > 0 ifTrue: [
			achados add: m.
			((f at: 1) < (m at: 1) and: [(f at: 3) < (m at: 2)]) ifTrue: [fila add: {f at: 1. m at: 1. f at: 3. m at: 2}].
			((m at: 1) + (m at: 3) < (f at: 2) and: [(m at: 2) + (m at: 3) < (f at: 4)]) ifTrue: [
				fila add: {(m at: 1) + (m at: 3). f at: 2. (m at: 2) + (m at: 3). f at: 4}]]].
	achados := achados asArray sort: [:p :q | (p at: 1) < (q at: 1) or: [(p at: 1) = (q at: 1) and: [(p at: 2) <= (q at: 2)]]].
	juntos := OrderedCollection new.
	achados do: [:m | | u |
		(juntos notEmpty and: [u := juntos last. (u at: 1) + (u at: 3) = (m at: 1) and: [(u at: 2) + (u at: 3) = (m at: 2)]])
			ifTrue: [u at: 3 put: (u at: 3) + (m at: 3)]
			ifFalse: [juntos add: m copy]].
	juntos add: {a size + 1. b size + 1. 0}.
	^juntos! !

!ImperiumPdfLinhas methodsFor: 'resultado'!
mudancas
	"Array de '-saiu' e '+entrou', na ordem"
	| r i j |
	r := OrderedCollection new.
	i := j := 1.
	self blocos do: [:m |
		i to: (m at: 1) - 1 do: [:k | r add: '-' , (a at: k)].
		j to: (m at: 2) - 1 do: [:k | r add: '+' , (b at: k)].
		i := (m at: 1) + (m at: 3). j := (m at: 2) + (m at: 3)].
	^r asArray! !


"======================== comparação ========================"!

!ImperiumPdfComparacao class methodsFor: 'criar'!
de: umCaminho com: outro
	"dois PDFs ou duas pastas: ENVIADO (ou revisão antiga) e ASSINADO (ou nova)"
	^self new setA: umCaminho asString b: outro asString! !

!ImperiumPdfComparacao methodsFor: 'initialization'!
setA: x b: y
	a := x. b := y. dpi := 50. tolerancia := 0. diffPdf := true! !

!ImperiumPdfComparacao methodsFor: 'opcoes'!
saida: pasta
	saida := pasta! !

!ImperiumPdfComparacao methodsFor: 'opcoes'!
saida
	^saida ifNil: [saida := ImperiumCaminho tmp: 'pdf_compara']! !

!ImperiumPdfComparacao methodsFor: 'opcoes'!
dpi: n
	dpi := n! !

!ImperiumPdfComparacao methodsFor: 'opcoes'!
dpi
	^dpi! !

!ImperiumPdfComparacao methodsFor: 'opcoes'!
tolerancia: pixels
	tolerancia := pixels! !

!ImperiumPdfComparacao methodsFor: 'opcoes'!
tolerancia
	^tolerancia! !

!ImperiumPdfComparacao methodsFor: 'opcoes'!
diffPdf: sim
	diffPdf := sim! !

!ImperiumPdfComparacao methodsFor: 'opcoes'!
diffPdf
	^diffPdf! !

!ImperiumPdfComparacao methodsFor: 'executar'!
roda
	| t0 |
	t0 := Time millisecondClockValue.
	ImperiumCaminho garantePasta: self saida.
	pares := (self casaArquivos collect: [:p | (ImperiumPdfPar new setA: p first b: p second dono: self) roda; yourself]) asArray.
	ms := Time millisecondClockValue - t0! !

!ImperiumPdfComparacao methodsFor: 'private'!
casaArquivos
	| la lb |
	soA := #(). soB := #().
	((self ehArquivo: a) and: [self ehArquivo: b]) ifTrue: [^{{a. b}}].
	((ImperiumCaminho ehPasta: a) and: [ImperiumCaminho ehPasta: b]) ifFalse: [^ImperiumErro signal: 'passe dois arquivos PDF ou duas pastas'].
	la := self pdfsDe: a. lb := self pdfsDe: b.
	soA := ImperiumNome ordena: ((la keys reject: [:k | lb includesKey: k]) collect: [:k | la at: k]) por: [:n | n].
	soB := ImperiumNome ordena: ((lb keys reject: [:k | la includesKey: k]) collect: [:k | lb at: k]) por: [:n | n].
	^(ImperiumNome ordena: (la keys select: [:k | lb includesKey: k]) por: [:k | k]) collect: [:k |
		{ImperiumCaminho junta: a com: (la at: k). ImperiumCaminho junta: b com: (lb at: k)}]! !

!ImperiumPdfComparacao methodsFor: 'private'!
ehArquivo: x
	^(ImperiumCaminho existe: x) and: [(ImperiumCaminho ehPasta: x) not]! !

!ImperiumPdfComparacao methodsFor: 'private'!
pdfsDe: pasta
	| d |
	d := Dictionary new.
	(ImperiumListagem filhosDe: pasta) do: [:i | (i nome asLowercase endsWith: '.pdf') ifTrue: [d at: (ImperiumNome minusculas: i nome) put: i nome]].
	^d! !

!ImperiumPdfComparacao methodsFor: 'resultado'!
pares
	"Array de ImperiumPdfPar"
	pares ifNil: [self roda].
	^pares! !

!ImperiumPdfComparacao methodsFor: 'resultado'!
veredito
	"o do par; com pastas, 'n pares: …' por veredito"
	| conta |
	self pares size = 1 ifTrue: [^pares first veredito].
	conta := OrderedDictionary new.
	pares do: [:p | conta at: p veredito put: (conta at: p veredito ifAbsent: [0]) + 1].
	^pares size printString , ' pares' , (String streamContents: [:ws | conta keysAndValuesDo: [:k :v | ws nextPutAll: '; '; print: v; nextPutAll: ' '; nextPutAll: k]]) ,
		(soA isEmpty ifTrue: [''] ifFalse: ['; só em A: ' , soA size printString]) , (soB isEmpty ifTrue: [''] ifFalse: ['; só em B: ' , soB size printString])! !

!ImperiumPdfComparacao methodsFor: 'resultado'!
paginasDiferentes
	"do primeiro par"
	^self pares first paginasDiferentes! !

!ImperiumPdfComparacao methodsFor: 'resultado'!
soEmA
	self pares.
	^soA! !

!ImperiumPdfComparacao methodsFor: 'resultado'!
soEmB
	self pares.
	^soB! !

!ImperiumPdfComparacao methodsFor: 'resultado'!
tabela
	"ImperiumTabela com uma linha por par"
	^ImperiumTabela colunas: self colunas linhas: (self pares collect: [:p | p linha])! !

!ImperiumPdfComparacao methodsFor: 'private'!
colunas
	^#('arquivo' 'veredito' 'páginas' 'SHA-256 A (16)' 'SHA-256 B (16)' 'bytes B−A' 'A inteiro no início de B' 'assinaturas digitais A/B' 'diff-pdf')! !

!ImperiumPdfComparacao methodsFor: 'resultado'!
texto
	"relatório em Markdown, como o do pdf_compara.py"
	| lf |
	self pares.
	lf := Character lf.
	^String streamContents: [:ws |
		ws nextPutAll: '# Comparação de PDFs: '; nextPutAll: a; nextPutAll: ' × '; nextPutAll: b; nextPut: lf; nextPut: lf;
			nextPutAll: (ImperiumNome tabelaMd: self colunas linhas: (pares collect: [:p | p linha])); nextPut: lf.
		soA isEmpty ifFalse: [ws nextPut: lf; nextPutAll: 'só em A: '; nextPutAll: (ImperiumPdfPy repr: soA asOrderedCollection); nextPut: lf].
		soB isEmpty ifFalse: [ws nextPut: lf; nextPutAll: 'só em B: '; nextPutAll: (ImperiumPdfPy repr: soB asOrderedCollection); nextPut: lf].
		pares do: [:p | p detalheEm: ws].
		ws nextPut: lf; nextPut: $_; nextPutAll: (ImperiumPdfPy fixo: ms / 1000 casas: 0); nextPutAll: ' s; saídas gráficas em '; nextPutAll: saida; nextPut: $_]! !

!ImperiumPdfComparacao methodsFor: 'resultado'!
gravarJson: umCaminho
	(ImperiumArquivo em: umCaminho) gravar: (ImperiumJson escreverIndentado: (self pares collect: [:p | p dados])).
	^umCaminho! !

!ImperiumPdfComparacao methodsFor: 'printing'!
printOn: aStream
	a ifNil: [^super printOn: aStream].
	aStream nextPutAll: 'ImperiumPdfComparacao '; nextPutAll: (ImperiumCaminho nome: a).
	pares ifNotNil: [aStream nextPutAll: ': '; nextPutAll: self veredito]! !


"======================== um par de arquivos ========================"!

!ImperiumPdfPar methodsFor: 'initialization'!
setA: x b: y dono: c
	a := x. b := y. dono := c. dados := OrderedDictionary new. folhas := #().
	objetosA := Dictionary new. objetosB := Dictionary new. iguais := Set new! !

!ImperiumPdfPar methodsFor: 'executar'!
roda
	| ha hb |
	ha := ImperiumHash arquivo: a. hb := ImperiumHash arquivo: b.
	dados at: 'arquivo' put: (ImperiumCaminho nome: a); at: 'a' put: a; at: 'b' put: b; at: 'sha_a' put: ha; at: 'sha_b' put: hb;
		at: 'tam_a' put: (ImperiumItem em: a) tamanho; at: 'tam_b' put: (ImperiumItem em: b) tamanho.
	ImperiumPdfMotor durante: [:m |
		dados at: 'assinaturas_a' put: (m pede: 'nbytes' com: {'arq'. a}); at: 'assinaturas_b' put: (m pede: 'nbytes' com: {'arq'. b}).
		ha = hb ifTrue: [^dados at: 'veredito' put: 'IDÊNTICOS (bit a bit)'].
		dados at: 'a_inteiro_no_inicio_de_b' put: (m pede: 'comeca' com: {'arq'. b. 'com'. a}); at: 'b_inteiro_no_inicio_de_a' put: (m pede: 'comeca' com: {'arq'. a. 'com'. b}).
		ImperiumPdf comTemporaria: [:pasta | self folhasCom: m em: pasta].
		m fechaDocumento: a; fechaDocumento: b].
	self conclui.
	dono diffPdf ifTrue: [self rodaDiffPdf]! !

!ImperiumPdfPar methodsFor: 'private'!
folhasCom: m em: pasta
	| na nb |
	na := (m abre: a) at: 'n'. nb := (m abre: b) at: 'n'.
	dados at: 'paginas' put: {na. nb}.
	folhas := ((1 to: (na min: nb)) asArray collect: [:i |
		(ImperiumPdfFolhaPar new setPar: self numero: i pasta: pasta) comparaCom: m]).
	dados at: 'pags' put: (folhas collect: [:f | f dados])! !

!ImperiumPdfPar methodsFor: 'private'!
conclui
	| n difs |
	n := dados at: 'paginas'.
	difs := self paginasDiferentes.
	dados at: 'paginas_diferentes' put: difs.
	dados at: 'veredito' put: (n first ~= n second
		ifTrue: ['DIFERENTES (páginas ' , n first printString , ' × ' , n second printString , ')']
		ifFalse: [difs isEmpty not
			ifTrue: ['DIFERENTES (págs. ' , (ImperiumPdfPy junta: (difs collect: [:d | d printString]) com: ', ') , ')']
			ifFalse: [(folhas allSatisfy: [:f | f veredito = 'IGUAL'])
				ifTrue: ['MESMO CONTEÚDO (bytes diferentes)']
				ifFalse: ['MESMO CONTEÚDO + ASSINATURA/CARIMBO ACRESCENTADO']]])! !

!ImperiumPdfPar methodsFor: 'private'!
rodaDiffPdf
	| exe destino r |
	exe := ImperiumCaminho executavel: 'diff-pdf'.
	exe isNil ifTrue: [^self].
	destino := ImperiumCaminho livre: dono saida , '\' , self radical , '_diff-pdf.pdf'.
	r := (ImperiumProcesso programa: exe argumentos: {'--output-diff=' , destino. '-s'. '-m'. '--dpi=' , dono dpi printString. a. b}) limite: 900; executa.
	(r falha notNil or: [r tempoEsgotado])
		ifTrue: [dados at: 'diffpdf_rc' put: 'erro: ' , r printString]
		ifFalse: [
			dados at: 'diffpdf_rc' put: r codigo; at: 'diffpdf' put: ((ImperiumCaminho existe: destino) ifTrue: [destino] ifFalse: [nil]);
				at: 'diffpdf_s' put: (ImperiumPdfPy arredonda: r duracaoMs / 1000)]! !

!ImperiumPdfPar methodsFor: 'acesso'!
radical
	^ImperiumPdfPy radical: a em: 50! !

!ImperiumPdfPar methodsFor: 'acesso'!
a
	^a! !

!ImperiumPdfPar methodsFor: 'acesso'!
b
	^b! !

!ImperiumPdfPar methodsFor: 'acesso'!
dono
	^dono! !

!ImperiumPdfPar methodsFor: 'acesso'!
dados
	"OrderedDictionary com os mesmos nomes do --json do pdf_compara.py"
	^dados! !

!ImperiumPdfPar methodsFor: 'acesso'!
veredito
	^dados at: 'veredito'! !

!ImperiumPdfPar methodsFor: 'acesso'!
folhas
	"Array de ImperiumPdfFolhaPar"
	^folhas! !

!ImperiumPdfPar methodsFor: 'acesso'!
paginasDiferentes
	^(folhas select: [:f | f veredito = 'DIFERENTE']) collect: [:f | f numero]! !

!ImperiumPdfPar methodsFor: 'recursos'!
mesmoObjeto: xa que: xb motor: m
	"Mesmo objeto nos dois PDFs, sem ligar para a numeração: compara o conteúdo e segue as referências na ordem.
	 Um arquivo regravado renumera tudo. Acima de 5.000 pares, desiste e responde false."
	| vistos fila |
	vistos := Set new.
	fila := OrderedCollection with: {xa. xb}.
	[fila isEmpty] whileFalse: [ | p oa ob |
		p := fila removeLast.
		((vistos includes: p) or: [iguais includes: p]) ifFalse: [
			vistos size > 5000 ifTrue: [^false].
			vistos add: p.
			oa := self objeto: p first em: objetosA de: a motor: m.
			ob := self objeto: p second em: objetosB de: b motor: m.
			(oa first = ob first and: [oa second size = ob second size]) ifFalse: [^false].
			oa second with: ob second do: [:u :v | fila add: {u. v}]]].
	"todos os pares visitados bateram e o conjunto é fechado: valem para as próximas folhas"
	iguais addAll: vistos.
	^true! !

!ImperiumPdfPar methodsFor: 'recursos'!
objeto: x em: cache de: arq motor: m
	"{marca do conteúdo. referências}; busca no motor em lotes, com os objetos ligados a ele"
	^cache at: x ifAbsent: [
		(m pede: 'objetos' com: {'arq'. arq. 'xs'. {x}. 'fora_'. cache keys asArray. 'maximo'. 300}) do: [:o | cache at: o first put: {o second. o third asArray}].
		cache at: x]! !

!ImperiumPdfPar methodsFor: 'relatorio'!
linha
	| inteiro n rc |
	inteiro := dados at: 'a_inteiro_no_inicio_de_b' ifAbsent: [nil].
	n := dados at: 'paginas' ifAbsent: [#()].
	rc := dados at: 'diffpdf_rc' ifAbsent: [''].
	^{dados at: 'arquivo'. self veredito. ImperiumPdfPy junta: (n collect: [:x | x printString]) com: '×'.
		(dados at: 'sha_a') first: 16. (dados at: 'sha_b') first: 16. ImperiumBr de: (dados at: 'tam_b') - (dados at: 'tam_a').
		inteiro isNil ifTrue: [''] ifFalse: [inteiro ifTrue: ['sim'] ifFalse: ['não']].
		(dados at: 'assinaturas_a') printString , '/' , (dados at: 'assinaturas_b') printString.
		rc = 0 ifTrue: ['igual'] ifFalse: [rc = 1 ifTrue: ['diferente'] ifFalse: [rc asString]]}! !

!ImperiumPdfPar methodsFor: 'relatorio'!
detalheEm: ws
	| lf |
	(dados includesKey: 'pags') ifFalse: [^self].
	lf := Character lf.
	ws nextPut: lf; nextPutAll: '## '; nextPutAll: (dados at: 'arquivo'); nextPutAll: ' — '; nextPutAll: self veredito; nextPut: lf.
	(dados at: 'a_inteiro_no_inicio_de_b') ifTrue: [
		ws nextPutAll: '- o arquivo A está inteiro, byte a byte, no início de B; B só acrescentou '; nextPutAll: (ImperiumBr de: (dados at: 'tam_b') - (dados at: 'tam_a'));
			nextPutAll: ' bytes (atualização incremental, típica de assinatura digital).'; nextPut: lf].
	(dados at: 'diffpdf' ifAbsent: [nil]) ifNotNil: [:d | ws nextPutAll: '- diff-pdf: '; nextPutAll: d; nextPut: lf].
	ws nextPut: lf; nextPutAll: (ImperiumNome tabelaMd: #('pág.' 'veredito' 'texto igual' 'conteúdo' 'px dif.' 'observações') linhas: (folhas collect: [:f | f linha])); nextPut: lf! !

!ImperiumPdfPar methodsFor: 'printing'!
printOn: aStream
	a ifNil: [^super printOn: aStream].
	aStream nextPutAll: (ImperiumCaminho nome: a); nextPutAll: ': '; nextPutAll: (dados at: 'veredito' ifAbsent: ['não rodou'])! !


"======================== uma folha ========================"!

!ImperiumPdfFolhaPar methodsFor: 'initialization'!
setPar: p numero: n pasta: t
	par := p. numero := n. pasta := t. dados := OrderedDictionary new! !

!ImperiumPdfFolhaPar methodsFor: 'acesso'!
numero
	^numero! !

!ImperiumPdfFolhaPar methodsFor: 'acesso'!
dados
	^dados! !

!ImperiumPdfFolhaPar methodsFor: 'acesso'!
veredito
	^dados at: 'veredito'! !

!ImperiumPdfFolhaPar methodsFor: 'comparar'!
comparaCom: m
	| r extra |
	r := m pede: 'par' com: {'a'. par a. 'b'. par b. 'p'. numero. 'dpi'. par dono dpi. 'pasta'. pasta}.
	fa := r at: 'a'. fb := r at: 'b'. igualConteudo := r at: 'conteudo_igual'. igualPixels := r at: 'pixels_iguais'.
	dados at: 'pag' put: numero;
		at: 'formato_igual' put: ((fa at: 'rect') asArray = (fb at: 'rect') asArray and: [(fa at: 'rot') = (fb at: 'rot')]).
	self texto.
	extra := self conteudo.
	self recursosCom: m.
	self anotacoes.
	self pixels.
	self julga: (self acrescimoSoDeImagem: extra).
	fa := fb := novas := nil! !

!ImperiumPdfFolhaPar methodsFor: 'private'!
texto
	| ta tb mud |
	ta := fa at: 'texto'. tb := fb at: 'texto'.
	dados at: 'texto_igual' put: ta = tb.
	ta = tb ifTrue: [^self].
	mud := (ImperiumPdfLinhas de: (ImperiumPdfPy linhas: ta) com: (ImperiumPdfPy linhas: tb)) mudancas
		reject: [:l | (l beginsWith: '---') or: [l beginsWith: '+++']].
	dados at: 'texto_dif' put: (mud first: (mud size min: 12)); at: 'texto_dif_n' put: mud size! !

!ImperiumPdfFolhaPar methodsFor: 'private'!
conteudo
	"Answer os bytes acrescentados ao fluxo da folha; #[] se nada, nil se o original não está inteiro no novo"
	| ca cb i |
	igualConteudo ifTrue: [dados at: 'conteudo' put: 'igual'. ^#[]].
	ca := (pasta , '\c0.bin') asFileEntry binaryContents. cb := (pasta , '\c1.bin') asFileEntry binaryContents.
	i := ca isEmpty ifTrue: [0] ifFalse: [self posicaoDe: ca em: cb].
	dados at: 'conteudo' put: (i > 0 ifTrue: ['original intacto + acréscimo'] ifFalse: ['alterado']).
	^i > 0 ifTrue: [(cb copyFrom: 1 to: i - 1) , (cb copyFrom: i + ca size to: cb size)] ifFalse: [nil]! !

!ImperiumPdfFolhaPar methodsFor: 'private'!
posicaoDe: ca em: cb
	| i ultimo k n |
	n := ca size. ultimo := cb size - n + 1. i := 1.
	[i <= ultimo] whileTrue: [
		i := ByteArray indexOfByte: ca first inBytes: cb startingAt: i.
		(i = 0 or: [i > ultimo]) ifTrue: [^0].
		k := 2.
		[k <= n and: [(ca at: k) = (cb at: i + k - 1)]] whileTrue: [k := k + 1].
		k > n ifTrue: [^i].
		i := i + 1].
	^0! !

!ImperiumPdfFolhaPar methodsFor: 'private'!
recursosCom: m
	| ra rb faltando alterados |
	ra := OrderedDictionary new. rb := OrderedDictionary new.
	(fa at: 'recursos') do: [:x | ra at: x first , '/' , x second put: x].
	(fb at: 'recursos') do: [:x | rb at: x first , '/' , x second put: x].
	faltando := OrderedCollection new. alterados := OrderedCollection new. novas := OrderedCollection new.
	ra keysAndValuesDo: [:k :x | | y |
		y := rb at: k ifAbsent: [nil].
		y isNil
			ifTrue: [faltando add: x second]
			ifFalse: [(par mesmoObjeto: x third que: y third motor: m) ifFalse: [alterados add: x second]]].
	rb keysAndValuesDo: [:k :x | (ra includesKey: k) ifFalse: [novas add: x]].
	dados at: 'recursos_faltando' put: faltando; at: 'recursos_alterados' put: alterados; at: 'recursos_novos' put: (novas collect: [:x | x second])! !

!ImperiumPdfFolhaPar methodsFor: 'private'!
acrescimoSoDeImagem: extra
	"o que entrou no fluxo desenha só imagens novas e não escreve texto"
	| s i |
	(extra isNil or: [extra isEmpty]) ifTrue: [^true].
	(self escreveTexto: extra) ifTrue: [^false].
	s := (novas select: [:x | x first = 'XObject']) collect: [:x | ImperiumTexto bytesDe: x second].
	i := 1.
	[i := ByteArray indexOfByte: 47 inBytes: extra startingAt: i. i > 0] whileTrue: [ | f g |
		f := i + 1.
		[f <= extra size and: [(extra at: f) ~= 47 and: [(self branco: (extra at: f)) not]]] whileTrue: [f := f + 1].
		g := f.
		[g <= extra size and: [self branco: (extra at: g)]] whileTrue: [g := g + 1].
		(f > (i + 1) and: [g > f and: [g < extra size and: [(extra at: g) = 68 and: [(extra at: g + 1) = 111]]]]) ifTrue: [
			(s includes: (extra copyFrom: i + 1 to: f - 1)) ifFalse: [^false]].
		i := i + 1].
	^true! !

!ImperiumPdfFolhaPar methodsFor: 'private'!
branco: byte
	^byte = 32 or: [byte between: 9 and: 13]! !

!ImperiumPdfFolhaPar methodsFor: 'private'!
escreveTexto: bytes
	"operador Tj ou TJ solto no fluxo"
	| i letra |
	letra := [:k | k < 1 or: [k > bytes size or: [ | x | x := bytes at: k.
		((x between: 48 and: 57) or: [(x between: 65 and: 90) or: [(x between: 97 and: 122) or: [x = 95]]]) not]]].
	i := 1.
	[i := ByteArray indexOfByte: 84 inBytes: bytes startingAt: i. i > 0] whileTrue: [
		(i < bytes size and: [((bytes at: i + 1) = 106 or: [(bytes at: i + 1) = 74]) and: [(letra value: i - 1) and: [letra value: i + 2]]]) ifTrue: [^true].
		i := i + 1].
	^false! !

!ImperiumPdfFolhaPar methodsFor: 'private'!
anotacoes
	| aa ab |
	aa := (fa at: 'anots') asArray collect: [:x | {x first. ImperiumPdfPy tupla: x second}].
	ab := (fb at: 'anots') asArray collect: [:x | {x first. ImperiumPdfPy tupla: x second}].
	dados at: 'anotacoes_novas' put: (ab reject: [:x | aa includes: x]) asOrderedCollection;
		at: 'anotacoes_removidas' put: (aa reject: [:x | ab includes: x]) asOrderedCollection! !

!ImperiumPdfFolhaPar methodsFor: 'private'!
imagensNovas
	"retângulos, em pontos, das imagens de B cujo conteúdo não existe em A"
	| marcas |
	((fa at: 'imagens') isNil or: [(fb at: 'imagens') isNil]) ifTrue: [^#()].
	marcas := ((fa at: 'imagens') asArray collect: [:x | x first]) asSet.
	^((fb at: 'imagens') asArray reject: [:x | marcas includes: x first]) collect: [:x | x second asArray collect: [:v | v asFloat]]! !

!ImperiumPdfFolhaPar methodsFor: 'private'!
pixels
	| w h pa pb mascara n fora blocos nome |
	w := fb at: 'largura'. h := fb at: 'altura'.
	(w = (fa at: 'largura') and: [h = (fa at: 'altura')]) ifFalse: [
		^dados at: 'px_dif' put: -1; at: 'px_dif_fora_imagens_novas' put: -1; at: 'regioes' put: OrderedCollection new].
	igualPixels ifTrue: [
		^dados at: 'px_dif' put: 0; at: 'px_dif_fora_imagens_novas' put: 0; at: 'regioes' put: OrderedCollection new].
	pa := (pasta , '\p0.bin') asFileEntry binaryContents. pb := (pasta , '\p1.bin') asFileEntry binaryContents.
	mascara := self mascaraDe: self imagensNovas largura: w altura: h.
	n := fora := 0.
	blocos := Set new.
	0 to: h - 1 do: [:y | | i k |
		i := y * w * 3. k := y * w.
		1 to: w do: [:x |
			((pa at: i + 1) - (pb at: i + 1)) abs + ((pa at: i + 2) - (pb at: i + 2)) abs + ((pa at: i + 3) - (pb at: i + 3)) abs > 30 ifTrue: [
				n := n + 1.
				(mascara at: k + x) = 0 ifTrue: [fora := fora + 1].
				blocos add: (y // 40) * 100000 + (x - 1 // 40).
				pb at: i + 1 put: 255; at: i + 2 put: 0; at: i + 3 put: 0].
			i := i + 3]].
	dados at: 'px_dif' put: n; at: 'px_dif_fora_imagens_novas' put: fora; at: 'regioes' put: (self regioes: blocos).
	n > par dono tolerancia ifTrue: [
		nome := ImperiumCaminho livre: par dono saida , '\' , par radical , '_p' , numero printString , '_dif.png'.
		nome asFileEntry forceWriteStreamDo: [:s | s binary. s nextPutAll: (self class pngRgb: pb largura: w altura: h)].
		dados at: 'png_dif' put: nome]! !

!ImperiumPdfFolhaPar methodsFor: 'private'!
mascaraDe: rects largura: w altura: h
	| m k |
	m := ByteArray new: w * h.
	k := par dono dpi / 72.0.
	rects do: [:r |
		(((r at: 2) * k) truncated - 3 max: 0) to: (((r at: 4) * k) truncated + 3 min: h) - 1 do: [:y |
			(((r at: 1) * k) truncated - 3 max: 0) to: (((r at: 3) * k) truncated + 3 min: w) - 1 do: [:x | m at: y * w + x + 1 put: 1]]].
	^m! !

!ImperiumPdfFolhaPar methodsFor: 'private'!
regioes: blocos
	"Quadros de 40 pixels vizinhos juntos num retângulo, em pontos; até 20"
	| grupos escala |
	escala := 72.0 / par dono dpi.
	grupos := OrderedCollection new.
	(blocos asArray sort: [:p :q | p <= q]) do: [:c | | y x g |
		y := c // 100000. x := c \\ 100000.
		g := grupos detect: [:gr | (gr last: (gr size min: 30)) anySatisfy: [:o | (y - o first) abs <= 1 and: [(x - o second) abs <= 1]]] ifNone: [nil].
		g ifNil: [grupos add: (OrderedCollection with: {y. x})] ifNotNil: [g add: {y. x}]].
	^(grupos first: (grupos size min: 20)) asOrderedCollection collect: [:g | | ys xs |
		ys := g collect: [:o | o first]. xs := g collect: [:o | o second].
		{xs min * 40. ys min * 40. xs max + 1 * 40. ys max + 1 * 40} collect: [:v | ImperiumPdfPy arredonda: v * escala]]! !

!ImperiumPdfFolhaPar methodsFor: 'private'!
julga: soImagem
	| texto formato conteudo igualNaTela px fora |
	texto := dados at: 'texto_igual'. formato := dados at: 'formato_igual'. conteudo := dados at: 'conteudo'.
	px := dados at: 'px_dif'. fora := dados at: 'px_dif_fora_imagens_novas'.
	igualNaTela := px ~= -1 and: [px <= par dono tolerancia].
	(texto and: [formato and: [igualNaTela and: [conteudo = 'igual' and: [(dados at: 'recursos_alterados') isEmpty]]]]) ifTrue: [
		^dados at: 'veredito' put: (((dados at: 'anotacoes_novas') isEmpty and: [(dados at: 'anotacoes_removidas') isEmpty])
			ifTrue: ['IGUAL'] ifFalse: ['IGUAL + ASSINATURA/ANOTAÇÃO'])].
	(texto and: [formato and: [conteudo ~= 'alterado' and: [soImagem and: [(dados at: 'recursos_faltando') isEmpty and: [(dados at: 'recursos_alterados') isEmpty
		and: [fora ~= -1 and: [fora <= par dono tolerancia]]]]]]]) ifTrue: [
			dados at: 'areas_acrescidas' put: (self imagensNovas collect: [:r | ImperiumPdfPy tupla: r]) asOrderedCollection.
			^dados at: 'veredito' put: 'ACRÉSCIMO DE CARIMBO/IMAGEM (original intacto)'].
	dados at: 'veredito' put: ((texto and: [formato and: [igualNaTela]])
		ifTrue: ['IGUAL NA TELA (estrutura interna diferente)'] ifFalse: ['DIFERENTE'])! !

!ImperiumPdfFolhaPar class methodsFor: 'png'!
pngRgb: bytes largura: w altura: h
	"PNG de 8 bits por canal, sem perda"
	| cru z s passo |
	passo := w * 3.
	cru := ByteArray new: passo + 1 * h.
	0 to: h - 1 do: [:y | cru replaceFrom: y * (passo + 1) + 2 to: y + 1 * (passo + 1) with: bytes startingAt: y * passo + 1].
	z := ZLibWriteStream on: (ByteArray new: 65536).
	z nextPutAll: cru; close.
	s := WriteStream on: (ByteArray new: 65536).
	s nextPutAll: #[137 80 78 71 13 10 26 10].
	self bloco: 'IHDR' dados: (self quatro: w) , (self quatro: h) , #[8 2 0 0 0] em: s.
	self bloco: 'IDAT' dados: z encodedStream contents em: s.
	self bloco: 'IEND' dados: #[] em: s.
	^s contents! !

!ImperiumPdfFolhaPar class methodsFor: 'png'!
bloco: tipo dados: b em: s
	| corpo |
	corpo := tipo asByteArray , b.
	s nextPutAll: (self quatro: b size); nextPutAll: corpo;
		nextPutAll: (self quatro: ((ZipWriteStream updateCrc: 16rFFFFFFFF from: 1 to: corpo size in: corpo) bitXor: 16rFFFFFFFF))! !

!ImperiumPdfFolhaPar class methodsFor: 'png'!
quatro: n
	^ByteArray with: (n bitShift: -24) with: ((n bitShift: -16) bitAnd: 255) with: ((n bitShift: -8) bitAnd: 255) with: (n bitAnd: 255)! !

!ImperiumPdfFolhaPar methodsFor: 'relatorio'!
linha
	| obs corta |
	obs := OrderedCollection new.
	corta := [:c :n | ImperiumPdfPy repr: (c first: (c size min: n)) asOrderedCollection].
	(dados at: 'texto_dif' ifAbsent: [#()]) isEmpty ifFalse: [
		obs add: 'texto: ' , (dados at: 'texto_dif_n') printString , ' linhas mudaram, ex.: ' ,
			(ImperiumPdfPy junta: (((dados at: 'texto_dif') first: ((dados at: 'texto_dif') size min: 4)) collect: [:l | ImperiumNome curto: l em: 60]) com: ' | ')].
	#(('recursos_alterados' 'recursos alterados: ' 6) ('recursos_faltando' 'recursos removidos: ' 6) ('recursos_novos' 'recursos novos: ' 6)
		('areas_acrescidas' 'áreas acrescidas (pt): ' 4) ('anotacoes_novas' 'anotações/campos novos: ' 4)) do: [:t | | c |
			c := dados at: t first ifAbsent: [#()].
			c isEmpty ifFalse: [obs add: t second , (corta value: c value: t third)]].
	(self veredito ~= 'IGUAL' and: [(dados at: 'regioes') notEmpty]) ifTrue: [
		obs add: 'regiões com pixel diferente (pt): ' , (corta value: (dados at: 'regioes') value: 4)].
	(dados at: 'png_dif' ifAbsent: [nil]) ifNotNil: [:p | obs add: 'PNG: ' , p].
	^{numero. self veredito. (dados at: 'texto_igual') ifTrue: ['sim'] ifFalse: ['NÃO']. dados at: 'conteudo'. ImperiumBr de: (dados at: 'px_dif').
		ImperiumPdfPy junta: obs com: '; '}! !

!ImperiumPdfFolhaPar methodsFor: 'printing'!
printOn: aStream
	numero ifNil: [^super printOn: aStream].
	aStream nextPutAll: 'fl. '; print: numero; nextPutAll: ': '; nextPutAll: (dados at: 'veredito' ifAbsent: ['?'])! !
