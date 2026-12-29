'Imperium-Pdf-Grava: compressão das fotos com conferência folha a folha (ImperiumPdfCompressao) e imagem de assinatura em folhas (ImperiumPdfAssinatura). Sempre em arquivo novo. 26/12/2026.'!

Object subclass: #ImperiumPdfCompressao
	instanceVariableNames: 'entrada saida dpi qualidade bloco folhas porCima de ate total falhas diferencas retratos aviso tamanhoAntes tamanhoDepois'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Pdf'!

Object subclass: #ImperiumPdfAssinatura
	instanceVariableNames: 'entrada saida png porCima postas problemas modo xref aviso ultimaFicha'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Pdf'!

!ImperiumPdfCompressao commentStamp: 'W05 26/Dec/2026' prior: 0!
Leva as imagens acima do limite de dpi ao dpi pedido (JPEG), sem tocar em fonte nem no conteúdo da folha, em arquivo novo, e confere tudo.
	c := (ImperiumPdfCompressao de: 'C:\a.pdf' em: 'C:\b.pdf') dpi: 150; qualidade: 75; folhas: '1-558'; roda; yourself.
	c ok.  c texto.  c falhas.  c diferencas.  c imagensDeConferencia: 'C:\ver'.
Conferência: folhas, marcadores, rótulos, texto, imagens, fontes e links por folha e a diferença visual de cada folha. A conferência por texto não pega
fonte trocada: olhar também uma folha de cada tipo, antes e depois (imagensDeConferencia:).!

!ImperiumPdfAssinatura commentStamp: 'W05 26/Dec/2026' prior: 0!
Põe a imagem de uma assinatura em folhas de um PDF, em arquivo novo, sem mexer no resto.
	a := (ImperiumPdfAssinatura de: 'C:\a.pdf' em: 'C:\b.pdf') imagem: 'C:\ass.png'.
	a rodape: '1-14'.   (acima do número da folha, em lugar livre)   a bloco: 3.   (sobre a linha ____)
	ImperiumPdfAssinatura extraiDe: 'C:\exemplo\assinado.pdf' em: 'C:\ass.png'.
postas: {folha. folha onde ficou. retângulo. livre ou não}; sobrepostas; problemas; texto. Assinatura de pessoa só com ordem dela.!


"======================== compressão ========================"!

!ImperiumPdfCompressao class methodsFor: 'criar'!
de: umPdf em: outroPdf
	^self new setEntrada: (ImperiumPdf em: umPdf) caminho saida: outroPdf! !

!ImperiumPdfCompressao methodsFor: 'initialization'!
setEntrada: e saida: s
	entrada := e. saida := s. dpi := 150. qualidade := 75. bloco := 40. porCima := false! !

!ImperiumPdfCompressao methodsFor: 'opcoes'!
dpi: n
	dpi := n! !

!ImperiumPdfCompressao methodsFor: 'opcoes'!
qualidade: n
	"JPEG, 1 a 100"
	qualidade := n! !

!ImperiumPdfCompressao methodsFor: 'opcoes'!
folhas: intervalo
	"'1-558': só essas são comprimidas; as outras entram do original"
	folhas := intervalo! !

!ImperiumPdfCompressao methodsFor: 'opcoes'!
porCima: sim
	porCima := sim! !

!ImperiumPdfCompressao methodsFor: 'executar'!
roda
	| alvo parte |
	alvo := ImperiumPdf novaSaida: saida entradas: {entrada} porCima: porCima.
	ImperiumPdfMotor durante: [:m |
		total := (m abre: entrada) at: 'n'.
		self intervalo.
		aviso := ImperiumPdf avisoDeAssinatura: entrada motor: m.
		tamanhoAntes := (ImperiumItem em: entrada) tamanho.
		parte := ImperiumCaminho livre: alvo , '.parte'.
		[self comprimeEm: parte com: m.
		 ImperiumPdfMontagem move: parte para: alvo]
			ensure: [ImperiumPdfMontagem apaga: parte].
		saida := alvo.
		tamanhoDepois := (ImperiumItem em: saida) tamanho.
		self confereCom: m]! !

!ImperiumPdfCompressao methodsFor: 'opcoes'!
bloco: n
	"Quantas folhas comprimir de cada vez (padrão 40): PDF grande vai em blocos, juntados no fim, para caber no teto de memória"
	bloco := n! !

!ImperiumPdfCompressao methodsFor: 'private'!
comprimeEm: parte com: m
	"Documento inteiro que cabe num bloco sai direto; senão, blocos em arquivos locais e a remontagem com o que ficou de fora do intervalo"
	| pedaco |
	pedaco := [:arq :i :f | m pede: 'comprime' com: {'arq'. entrada. 'saida'. arq. 'de'. i. 'ate'. f. 'dpi'. dpi. 'qualidade'. qualidade}].
	(de = 1 and: [ate = total and: [total <= bloco]]) ifTrue: [^pedaco value: parte value: 1 value: total].
	ImperiumPdf comTemporaria: [:pasta | | partes |
		partes := (de to: ate by: bloco) asArray collect: [:i | | arq |
			arq := pasta , '\' , i printString , '.pdf'.
			pedaco value: arq value: i value: (i + bloco - 1 min: ate).
			arq].
		m pede: 'remonta' com: {'arq'. entrada. 'saida'. parte. 'de'. de. 'ate'. ate. 'partes'. partes}]! !

!ImperiumPdfCompressao methodsFor: 'private'!
intervalo
	| ns |
	folhas isNil ifTrue: [de := 1. ate := total. ^self].
	ns := ImperiumPdf numeros: folhas de: total.
	(ns notEmpty and: [ns = (ns first to: ns last) asArray]) ifFalse: [^ImperiumErro signal: 'comprimir: use um intervalo só (1-558) dentro das ' , total printString , ' folhas'].
	de := ns first. ate := ns last! !

!ImperiumPdfCompressao methodsFor: 'private'!
confereCom: m
	| n nomes |
	falhas := OrderedCollection new.
	n := (m abre: saida) at: 'n'.
	n = total ifFalse: [falhas add: 'folhas (' , total printString , ' → ' , n printString , ')'].
	m abre: entrada.
	(m pede: 'marcadores' com: {'arq'. entrada}) = (m pede: 'marcadores' com: {'arq'. saida}) ifFalse: [falhas add: 'marcadores ou rótulos de folha'].
	nomes := #('texto' 'imagens' 'fontes' 'links').
	diferencas := OrderedCollection new. retratos := OrderedCollection new.
	ImperiumPdf comTemporaria: [:pasta |
		1 to: (n min: total) by: 25 do: [:i | | ns ra rb |
			ns := (i to: (i + 24 min: (n min: total))) asArray.
			ra := (m folhas: ns de: entrada quer: #('medida' 'retrato')) asArray.
			rb := (m folhas: ns de: saida quer: #('medida' 'retrato')) asArray.
			ra with: rb do: [:x :y |
				retratos add: {x at: 'p'. ImperiumPdf mm: x. ((x at: 'retrato') at: 3) asArray. (x at: 'retrato') at: 2}.
				1 to: 4 do: [:k | (self forma: ((x at: 'retrato') at: k)) = (self forma: ((y at: 'retrato') at: k)) ifFalse: [
					falhas add: (nomes at: k) , ' da fl. ' , (x at: 'p') printString]].
				diferencas add: (self diferencaNa: (x at: 'p') motor: m pasta: pasta)]]].
	(diferencas notEmpty and: [diferencas max > 4]) ifTrue: [falhas add: 'diferença visual alta na fl. ' , self piorFolha printString]! !

!ImperiumPdfCompressao methodsFor: 'private'!
forma: x
	^x printString! !

!ImperiumPdfCompressao methodsFor: 'private'!
diferencaNa: n motor: m pasta: pasta
	"Média da diferença em cinza (0 a 255) da folha desenhada a 60 dpi, antes e depois"
	| r xa xb w h soma |
	r := m pede: 'cinza' com: {'a'. entrada. 'b'. saida. 'p'. n. 'dpi'. 60. 'pasta'. pasta}.
	(r at: 'iguais') ifTrue: [^0.0].
	xa := (pasta , '\z0.bin') asFileEntry binaryContents. xb := (pasta , '\z1.bin') asFileEntry binaryContents.
	h := ((r at: 'a') at: 2) min: ((r at: 'b') at: 2). w := ((r at: 'a') at: 3) min: ((r at: 'b') at: 3).
	soma := 0.
	0 to: h - 1 do: [:y | | i j |
		i := y * ((r at: 'a') at: 1). j := y * ((r at: 'b') at: 1).
		1 to: w do: [:x | soma := soma + ((xa at: i + x) - (xb at: j + x)) abs]].
	^soma asFloat / (w * h)! !

!ImperiumPdfCompressao methodsFor: 'resultado'!
ok
	^falhas notNil and: [falhas isEmpty]! !

!ImperiumPdfCompressao methodsFor: 'resultado'!
falhas
	^falhas asArray! !

!ImperiumPdfCompressao methodsFor: 'resultado'!
diferencas
	"diferença visual de cada folha, 0 a 255"
	^diferencas asArray! !

!ImperiumPdfCompressao methodsFor: 'resultado'!
piorFolha
	^diferencas indexOf: diferencas max! !

!ImperiumPdfCompressao methodsFor: 'resultado'!
folhasTipo
	"Uma folha de cada tipo (formato + fontes + ter imagem ou não), até 12, mais a de maior diferença visual"
	| vistos r |
	vistos := Set new. r := OrderedCollection new.
	retratos do: [:t | | chave |
		chave := {t second. t third. t fourth > 0} printString.
		((vistos includes: chave) or: [r size >= 12]) ifFalse: [vistos add: chave. r add: t first]].
	(r includes: self piorFolha) ifFalse: [r add: self piorFolha].
	^r asArray! !

!ImperiumPdfCompressao methodsFor: 'resultado'!
imagensDeConferencia: pasta
	"PNG das folhasTipo antes e depois, a 100 dpi: antes_<nome>_pN.png e depois_…; answer o Array dos caminhos, para olhar"
	^ImperiumPdfMotor durante: [:m | | r |
		r := OrderedCollection new.
		self folhasTipo do: [:n |
			{'antes' -> entrada. 'depois' -> saida} do: [:p |
				r add: (((ImperiumPdfRender de: p value) folhas: n; dpi: 100; em: pasta , '\' , p key) first) arquivo]].
		r asArray]! !

!ImperiumPdfCompressao methodsFor: 'resultado'!
texto
	| lf fora mb |
	falhas ifNil: [self roda].
	lf := Character lf.
	mb := [:b | (ImperiumPdfPy fixo: b / 1.0e6 casas: 1) , ' MB'].
	^String streamContents: [:ws |
		ws nextPutAll: 'diferença visual por folha (0–255): máx '; nextPutAll: (ImperiumPdfPy fixo: diferencas max casas: 2); nextPutAll: ' na fl. '; print: self piorFolha;
			nextPutAll: ', média '; nextPutAll: (ImperiumPdfPy fixo: (diferencas inject: 0 into: [:s :x | s + x]) / diferencas size casas: 2).
		fora := (1 to: diferencas size) asArray reject: [:i | i between: de and: ate].
		fora isEmpty ifFalse: [ws nextPutAll: '; fora do intervalo máx '; nextPutAll: (ImperiumPdfPy fixo: (fora collect: [:i | diferencas at: i]) max casas: 2)].
		ws nextPut: lf; nextPutAll: (mb value: tamanhoAntes); nextPutAll: ' → '; nextPutAll: (mb value: tamanhoDepois); nextPutAll: ' (';
			nextPutAll: (ImperiumPdfPy fixo: 1 - (tamanhoDepois asFloat / tamanhoAntes) * 100 casas: 0); nextPutAll: '% menor), '; print: dpi; nextPutAll: ' dpi, JPEG '; print: qualidade;
			nextPutAll: ', folhas '; print: de; nextPut: $-; print: ate; nextPutAll: ' comprimidas'; nextPut: lf.
		falhas isEmpty
			ifTrue: [ws nextPutAll: 'conferido: '; print: total; nextPutAll: ' folhas; marcadores, rótulos, texto, imagens, fontes e links por folha iguais ao original']
			ifFalse: [ws nextPutAll: 'FALHOU a conferência: '; nextPutAll: (ImperiumPdfPy junta: (falhas first: (falhas size min: 20)) com: ', ')].
		aviso ifNotNil: [ws nextPut: lf; nextPutAll: aviso]]! !

!ImperiumPdfCompressao methodsFor: 'printing'!
printOn: aStream
	falhas ifNil: [^aStream nextPutAll: 'ImperiumPdfCompressao '; nextPutAll: entrada asString].
	aStream nextPutAll: self texto! !


"======================== assinatura ========================"!

!ImperiumPdfAssinatura class methodsFor: 'criar'!
de: umPdf em: outroPdf
	^self new setEntrada: (ImperiumPdf em: umPdf) caminho saida: outroPdf! !

!ImperiumPdfAssinatura class methodsFor: 'extrair'!
extraiDe: umPdf em: umPng
	"Grava a imagem da assinatura (154 × 111 px) que está na 1ª folha de um PDF assinado, com a transparência"
	| r p |
	p := ImperiumPdf novaSaida: umPng entradas: {umPdf} porCima: false.
	r := ImperiumPdfMotor durante: [:m | m abre: umPdf. m pede: 'extrai' com: {'arq'. umPdf. 'p'. 1. 'largura'. 154. 'altura'. 111. 'png'. p}].
	r isNil ifTrue: [^ImperiumErro signal: 'assinatura: não achei imagem de 154 × 111 px na 1ª folha de ' , umPdf].
	^'assinatura: ' , p , ' ' , r first printString , ' x ' , r second printString , ' alpha ' , r third printString! !

!ImperiumPdfAssinatura methodsFor: 'initialization'!
setEntrada: e saida: s
	entrada := e. saida := s. porCima := false! !

!ImperiumPdfAssinatura methodsFor: 'opcoes'!
imagem: umPng
	(ImperiumCaminho existe: umPng) ifFalse: [^ImperiumErro signal: 'assinatura: a imagem não existe: ' , umPng].
	png := umPng! !

!ImperiumPdfAssinatura methodsFor: 'opcoes'!
porCima: sim
	porCima := sim! !

!ImperiumPdfAssinatura methodsFor: 'private'!
em: selecao faz: umBloco modo: qual
	"umBloco: motor, ficha da folha. Grava a saída no fim, se alguma folha recebeu a imagem."
	| alvo parte |
	png isNil ifTrue: [^ImperiumErro signal: 'assinatura: falta imagem:'].
	modo := qual. postas := OrderedCollection new. problemas := OrderedCollection new. xref := 0.
	alvo := ImperiumPdf novaSaida: saida entradas: {entrada. png} porCima: porCima.
	ImperiumPdfMotor durante: [:m | | ns |
		"documento novo no motor: a imagem fica só na cópia aberta aqui"
		m fechaDocumento: entrada.
		ns := ImperiumPdf numeros: selecao de: ((m abre: entrada) at: 'n').
		aviso := ImperiumPdf avisoDeAssinatura: entrada motor: m.
		[ns do: [:n | umBloco value: m value: (self ficha: n motor: m)].
		 postas isEmpty ifTrue: [^ImperiumErro signal: 'assinatura: nenhuma folha recebeu a imagem' , (problemas isEmpty ifTrue: [''] ifFalse: [' (' , (ImperiumPdfPy repr: problemas) , ')'])].
		 parte := ImperiumCaminho livre: alvo , '.parte'.
		 [m pede: 'salva' com: {'arq'. entrada. 'saida'. parte}.
		  ImperiumPdfMontagem move: parte para: alvo] ensure: [ImperiumPdfMontagem apaga: parte]]
			ensure: [[m fechaDocumento: entrada] on: ImperiumErro do: [:e | e return: nil]]].
	saida := alvo! !

!ImperiumPdfAssinatura methodsFor: 'private'!
ficha: n motor: m
	^(m folhas: {n} de: entrada quer: #('medida' 'blocos' 'palavras' 'imagens')) first! !

!ImperiumPdfAssinatura methodsFor: 'private'!
poe: r na: n motor: m
	xref := m pede: 'poe' com: {'arq'. entrada. 'p'. n. 'rect'. r. 'png'. png. 'xref'. xref}! !

!ImperiumPdfAssinatura methodsFor: 'private'!
rect: q
	^(q asArray first: 4) collect: [:v | v asFloat]! !

!ImperiumPdfAssinatura methodsFor: 'private'!
rect: p cruza: q
	^(p at: 1) < (p at: 3) and: [(p at: 2) < (p at: 4) and: [(q at: 1) < (q at: 3) and: [(q at: 2) < (q at: 4) and: [
		((p at: 1) max: (q at: 1)) < ((p at: 3) min: (q at: 3)) and: [((p at: 2) max: (q at: 2)) < ((p at: 4) min: (q at: 4))]]]]]! !

!ImperiumPdfAssinatura methodsFor: 'private'!
largura: f
	^(f at: 'rect') third asFloat - (f at: 'rect') first asFloat! !

!ImperiumPdfAssinatura methodsFor: 'private'!
altura: f
	^(f at: 'rect') fourth asFloat - (f at: 'rect') second asFloat! !

!ImperiumPdfAssinatura methodsFor: 'private'!
semImagem: f em: r
	"imagem de fundo (90% da largura ou mais) não conta"
	^((f at: 'imagens') anySatisfy: [:i | (self rect: (self rect: i) cruza: r) and: [i third asFloat - i first asFloat < ((self largura: f) * 0.9)]]) not! !

!ImperiumPdfAssinatura methodsFor: 'private'!
livre: f em: r
	^((f at: 'blocos') anySatisfy: [:b | (self rect: (self rect: b) cruza: r) and: [(ImperiumPdfPy apara: b fifth) notEmpty]]) not and: [self semImagem: f em: r]! !

!ImperiumPdfAssinatura methodsFor: 'private'!
livreDePalavras: f em: r
	^((f at: 'palavras') anySatisfy: [:p | self rect: (self rect: p) cruza: r]) not and: [self semImagem: f em: r]! !

!ImperiumPdfAssinatura methodsFor: 'private'!
numeroEm: t desde: i
	"{número. posição seguinte} dos algarismos a partir de i; nil se não houver"
	| f |
	f := i.
	[f <= t size and: [(t at: f) isDigit]] whileTrue: [f := f + 1].
	^f = i ifTrue: [nil] ifFalse: [{(t copyFrom: i to: f - 1) asNumber. f}]! !

!ImperiumPdfAssinatura methodsFor: 'assinar'!
rodape: selecao
	"Acima do 'Página x de y', à direita; se o lugar estiver ocupado, na faixa livre entre o conteúdo e o rodapé"
	self em: selecao faz: [:m :f | | r |
		r := self lugarNoRodape: f.
		postas add: {f at: 'p'. f at: 'p'. r. self livre: f em: r}.
		self poe: r na: (f at: 'p') motor: m] modo: #rodape! !

!ImperiumPdfAssinatura methodsFor: 'private'!
lugarNoRodape: f
	| marca q x1 y1 topo cands r x |
	marca := (f at: 'blocos') asArray select: [:b | | t i |
		t := b fifth. i := 1.
		[i <= t size and: [ImperiumPdfPy emBranco: (t at: i)]] whileTrue: [i := i + 1].
		t := t copyFrom: i to: t size.
		(t beginsWith: 'Página ') and: [(self numeroEm: t desde: 8) notNil]].
	marca isEmpty
		ifTrue: [x1 := (self largura: f) - 40. y1 := (self altura: f) - 110]
		ifFalse: [q := self rect: marca last. x1 := q third. y1 := q second - 2].
	topo := ((f at: 'imagens') asArray collect: [:i | i second asFloat]) select: [:y | y > ((self altura: f) * 0.9)].
	topo := topo isEmpty ifTrue: [(self altura: f) - 50] ifFalse: [topo min].
	cands := {
		{x1 - 62. y1 - 45. x1. y1}.
		{42.0. topo - 38. 95.0. topo - 1}.
		{42.0. topo - 33. 88.0. topo - 1}.
		{42.0. topo - 27. 80.0. topo - 1}.
		{x1 - 120. topo - 36. x1 - 70. topo - 1}.
		{232.0. topo - 38. 285.0. topo - 1}}.
	r := cands detect: [:c | self livre: f em: c] ifNone: [nil].
	(r isNil and: [self livreDePalavras: f em: (cands at: 4)]) ifTrue: [r := cands at: 4].
	x := 42.
	[r isNil and: [x < (x1 truncated - 120)]] whileTrue: [ | c |
		c := {x asFloat. topo - 36. x + 50.0. topo - 1}.
		(self livre: f em: c) ifTrue: [r := c].
		x := x + 6].
	^r ifNil: [cands first]! !

!ImperiumPdfAssinatura methodsFor: 'assinar'!
bloco: numero
	"Sobre a linha ____ do bloco de assinatura (a última da folha)"
	self em: (numero isString ifTrue: [numero] ifFalse: [{numero}]) faz: [:m :f | | b |
		b := (f at: 'blocos') asArray select: [:x | x fifth includesSubString: '_____'].
		b isEmpty
			ifTrue: [problemas add: {f at: 'p'. 'SEM LINHA'}]
			ifFalse: [ | r | b := self rect: b last. ultimaFicha := b.
				r := self sobre: b largura: 96 altura: 69 folga: 2.
				self poe: r na: (f at: 'p') motor: m.
				postas add: {f at: 'p'. f at: 'p'. r. true}]] modo: #bloco! !

!ImperiumPdfAssinatura methodsFor: 'private'!
sobre: b largura: w altura: h folga: k
	| cx |
	cx := b first + b third / 2.
	^{cx - (w / 2.0). b fourth - h - k. cx + (w / 2.0). b fourth - k}! !

!ImperiumPdfAssinatura methodsFor: 'resultado'!
postas
	"Array de {folha pedida. folha onde ficou. retângulo em pontos. lugar livre?}"
	^postas asArray collect: [:p | {p first. p second. ImperiumPdfPy tupla: p third. p fourth}]! !

!ImperiumPdfAssinatura methodsFor: 'resultado'!
sobrepostas
	^((postas reject: [:p | p fourth]) collect: [:p | p first]) asArray! !

!ImperiumPdfAssinatura methodsFor: 'resultado'!
problemas
	^problemas asArray! !

!ImperiumPdfAssinatura methodsFor: 'resultado'!
texto
	"o que o assina_pdf.py imprime no mesmo modo"
	| t ls |
	postas ifNil: [^'ainda não assinou: use rodape: ou bloco:'].
	ls := self postas.
	modo = #rodape ifTrue: [
		t := OrderedCollection new.
		ls withIndexDo: [:p :i | (p fourth not or: [i = 1 or: [i = ls size]]) ifTrue: [
			t add: (ImperiumPdfPy repr: {p first. p third. p fourth ifTrue: ['livre'] ifFalse: ['SOBREPOSTO']})]].
		t add: 'folhas assinadas: ' , ls size printString , ' | sobrepostas: ' , (ImperiumPdfPy repr: self sobrepostas asOrderedCollection)].
	modo = #bloco ifTrue: [
		t := ls asOrderedCollection collect: [:p | 'bloco fl. ' , p first printString , ' ' , (ImperiumPdfPy repr: p third) , ' linha ' , (ImperiumPdfPy repr: (ImperiumPdfPy tupla: ultimaFicha))]].
	aviso ifNotNil: [t add: aviso].
	^ImperiumPdfPy junta: t com: (String with: Character lf)! !

!ImperiumPdfAssinatura methodsFor: 'printing'!
printOn: aStream
	entrada ifNil: [^super printOn: aStream].
	aStream nextPutAll: 'ImperiumPdfAssinatura '; nextPutAll: (ImperiumCaminho nome: entrada).
	postas ifNotNil: [aStream nextPutAll: ': '; print: postas size; nextPutAll: ' folha(s) em '; nextPutAll: saida asString; nextPutAll: ', sobrepostas: '; print: self sobrepostas size]! !
