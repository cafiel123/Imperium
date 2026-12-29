'Imperium-Planilha-Comandos: comentários de uma revisão para outra (ImperiumComentarios), PDF de uma aba (ImperiumPlanilha pdfDaAba:) e os comandos xl, xl-pdf, xl-dump, xl-diff e xl-comentarios do ImperiumCaixa cx:. 27/12/2026.'!

Object subclass: #ImperiumComentarios
	instanceVariableNames: 'origem destino porItem coluna abas substituir plano'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Planilha'!

Object subclass: #ImperiumPlanilhaCx
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Planilha'!

!ImperiumComentarios commentStamp: 'W06 27/Dec/2026' prior: 0!
Copia comentários de uma revisão para uma CÓPIA de outra: (ImperiumComentarios de: 'C:\exemplo\REV02.xlsx' para: 'C:\exemplo\REV03.xlsx') porItem; gravarEm: 'C:\exemplo\REV03 com comentários.xlsx'. plano mostra antes, sem abrir nada. Sem porItem, mesma célula. O destino nunca é gravado; a cópia passa pelo Excel (única ilha) e é relida para conferir. Lado da classe: ImperiumComentarios lista: planilha abas: nil (ImperiumTabela).!

!ImperiumPlanilhaCx commentStamp: 'W06 27/Dec/2026' prior: 0!
Linha de comando da família, com o texto dos scripts antigos: xl e xl-pdf (cx.py), xl-dump (xl_dump.py), xl-diff (xl_diff.py), xl-comentarios (xl_comentarios.py). registra põe os comandos no ImperiumCaixa cx:.!

!ImperiumComentarios class methodsFor: 'listar'!
lista: umCaminho abas: nomesOuNil
	"aba, célula, item, autor, tipo, data e texto de cada comentário"
	| p linhas |
	p := ImperiumPlanilha em: umCaminho.
	linhas := OrderedCollection new.
	((nomesOuNil ifNil: [p abas]) collect: [:n | p nomeDaAba: n]) do: [:n | | a itens |
		(p contaComentariosDa: n) > 0 ifTrue: [
			a := p aba: n faixa: nil comentarios: true links: false mesclas: false.
			itens := Dictionary new.
			a colunaDoItem ifNotNil: [:c | (a blocos: c) do: [:b | b value do: [:l | itens at: l put: ((b key copyUpTo: $#) copyReplaceAll: 'TXT:' with: '')]]].
			a comentarios keys asArray sort do: [:k | (a comentarios at: k) do: [:x |
				linhas add: {n. ImperiumEndereco linha: (k bitShift: -15) coluna: (k bitAnd: 32767). itens at: (k bitShift: -15) ifAbsent: ['']. x first. x third. x fourth. ImperiumEndereco apara: x second}]]]].
	^ImperiumTabela colunas: #('aba' 'célula' 'item' 'autor' 'tipo' 'data' 'texto') linhas: linhas! !

!ImperiumComentarios class methodsFor: 'copiar'!
de: caminhoOrigem para: caminhoDestino
	^self new setOrigem: caminhoOrigem destino: caminhoDestino! !

!ImperiumComentarios methodsFor: 'private'!
setOrigem: x destino: y
	origem := x. destino := y. porItem := false. substituir := false! !

!ImperiumComentarios methodsFor: 'opcoes'!
porItem
	"casa a linha pelo código do item (quando a revisão nova incluiu ou excluiu linhas)"
	porItem := true. plano := nil! !

!ImperiumComentarios methodsFor: 'opcoes'!
colunaDoItem: letra
	coluna := ImperiumEndereco coluna: letra. plano := nil! !

!ImperiumComentarios methodsFor: 'opcoes'!
abas: nomes
	abas := nomes. plano := nil! !

!ImperiumComentarios methodsFor: 'opcoes'!
substituir
	"troca o comentário que já está na célula de destino"
	substituir := true! !

!ImperiumComentarios methodsFor: 'consultar'!
plano
	"Array de linhas {situação. aba. aba destino. item. célula origem. célula destino. texto. comentário que já estava}"
	| po pd nomes lista |
	plano ifNotNil: [^plano].
	po := ImperiumPlanilha em: origem. pd := ImperiumPlanilha em: destino.
	nomes := (ImperiumCasamento nomes: po abas com: pd abas) first.
	lista := OrderedCollection new.
	((abas ifNil: [po abas select: [:n | (po tamanhoDa: n) < 30000000]]) collect: [:n | po nomeDaAba: n]) do: [:n |
		(po contaComentariosDa: n) > 0 ifTrue: [ | a b nd cs |
			a := po aba: n faixa: nil comentarios: true links: false mesclas: false.
			nd := nomes at: n ifAbsent: [nil].
			nd ifNotNil: [b := pd aba: nd faixa: nil comentarios: true links: false mesclas: false].
			(nd notNil and: [porItem]) ifTrue: [cs := ImperiumCasamento de: a com: b colunaA: (coluna ifNil: [a colunaDoItem]) colunaB: (coluna ifNil: [b colunaDoItem])].
			a comentarios keys asArray sort do: [:k | | l c t ld item jaTem situacao |
				l := k bitShift: -15. c := k bitAnd: 32767.
				t := a comentarioDaChave: k.
				ld := cs ifNil: [l] ifNotNil: [cs linhaNova: l].
				item := cs ifNil: [''] ifNotNil: [(((ld ifNotNil: [cs chaveB: ld]) ifNil: [(cs chaveA: l) ifNil: ['']]) copyUpTo: $#) copyReplaceAll: 'TXT:' with: ''].
				jaTem := ''.
				nd isNil
					ifTrue: [situacao := 'SEM DESTINO (aba não existe no destino)'. ld := nil. item := '']
					ifFalse: [ld isNil
						ifTrue: [situacao := 'SEM DESTINO (linha excluída)']
						ifFalse: [
							jaTem := b comentarioDaChave: (ImperiumEndereco chave: ld com: c).
							situacao := jaTem isEmpty ifTrue: ['INSERIR'] ifFalse: [(ImperiumEndereco junta: jaTem) = (ImperiumEndereco junta: t) ifTrue: ['JÁ EXISTIA'] ifFalse: ['CONFLITO']].
							situacao = 'CONFLITO' ifFalse: [jaTem := '']]].
				lista add: {situacao. n. nd ifNil: ['']. item. ImperiumEndereco linha: l coluna: c. ld ifNil: [''] ifNotNil: [ImperiumEndereco linha: ld coluna: c]. t. jaTem}]]].
	^plano := lista asArray! !

!ImperiumComentarios methodsFor: 'consultar'!
resumo
	"'INSERIR: 3; JÁ EXISTIA: 12'"
	| d |
	d := Dictionary new.
	self plano do: [:p | d at: p first put: (d at: p first ifAbsent: [0]) + 1].
	^String streamContents: [:ws | (ImperiumNome ordena: d keys por: [:k | k]) do: [:k | ws nextPutAll: k; nextPutAll: ': '; print: (d at: k)] separatedBy: [ws nextPutAll: '; ']]! !

!ImperiumComentarios methodsFor: 'consultar'!
tabela
	^ImperiumNome tabelaMd: #('situação' 'aba' 'item' 'origem' 'destino' 'texto' 'comentário que já estava')
		linhas: (self plano collect: [:p | {p first. p second. p fourth. p at: 5. p at: 6. ImperiumNome curto: (p at: 7) em: 140. ImperiumNome curto: (p at: 8) em: 100}])! !

!ImperiumComentarios methodsFor: 'gravar'!
aFazer
	^self plano select: [:p | p first = 'INSERIR' or: [substituir and: [p first = 'CONFLITO']]]! !

!ImperiumComentarios methodsFor: 'gravar'!
gravarEm: umCaminho
	"Copia o destino, insere pelo Excel e confere relendo a cópia. Answer uma linha, com o caminho usado ('nome (2)' se já existia).
	 A fila do COM e a RAM são de quem chama."
	| saida lista falhas p t |
	ImperiumCaminho confereSaida: umCaminho entradas: {origem. destino}.
	lista := self aFazer.
	lista isEmpty ifTrue: [^'nada a inserir: nenhuma cópia foi criada (' , self resumo , ')'].
	saida := ImperiumCaminho livre: umCaminho.
	t := Time millisecondClockValue.
	ImperiumCaixaWin copia: destino para: saida.
	self insere: lista em: saida.
	p := ImperiumPlanilha em: saida.
	falhas := OrderedCollection new.
	(lista collect: [:x | x third]) asSet do: [:n | | a |
		a := p aba: n faixa: nil comentarios: true links: false mesclas: false.
		lista do: [:x | (x third = n and: [(ImperiumEndereco junta: ((a comentario: (x at: 6)) ifNil: [''])) ~= (ImperiumEndereco junta: (x at: 7))]) ifTrue: [falhas add: n , '!!' , (x at: 6)]]].
	^lista size printString , ' comentários gravados em ' , ((Time millisecondClockValue - t) // 1000) printString , ' s; conferência relendo a cópia: ' ,
		(falhas isEmpty ifTrue: ['OK'] ifFalse: [falhas size printString , ' FALHAS ' , (ImperiumPlanilha lista: falhas asArray)]) , ' → ' , saida! !

!ImperiumComentarios methodsFor: 'private'!
insere: lista em: saida
	ImperiumExcelProprio com: [:xl | | wb |
		wb := xl Workbooks chamar: 'Open' com: {saida. 0. false}.
		(wb ler: 'ReadOnly') == true ifTrue: [ImperiumErro signal: 'a cópia abriu como somente leitura: ' , saida].
		lista do: [:p | | ws cel nota larg porLinha linhas |
			ws := wb Worksheets: p third.
			cel := ws Range: (p at: 6).
			p first = 'CONFLITO' ifTrue: [
				#('Comment' 'CommentThreaded') do: [:q | [(cel ler: q) ifNotNil: [:c | c chamar: 'Delete']] on: Error do: [:e | e return: nil]]].
			nota := [cel chamar: 'AddComment' com: {p at: 7}] on: Error do: [:e | e return: nil].
			nota ifNil: [
				"célula escondida por mescla: vai para a primeira da mescla"
				cel := (cel ler: 'MergeArea') ler: 'Cells' com: #(1 1).
				nota := cel chamar: 'AddComment' com: {p at: 7}.
				p at: 6 put: ((cel ler: 'Address') copyWithout: $$)].
			larg := (p at: 7) size < 400 ifTrue: [300] ifFalse: [430].
			porLinha := (larg / 5.6) truncated.
			linhas := (ImperiumTexto linhasDeTexto: (p at: 7)) inject: 0 into: [:s :l | s + ((l size max: 1) / porLinha) ceiling].
			(nota ler: 'Shape') gravar: 'Width' valor: larg; gravar: 'Height' valor: (14 + (11.5 * linhas) min: 600).
			p at: 1 put: (p first = 'INSERIR' ifTrue: ['INSERIDO'] ifFalse: ['SUBSTITUÍDO'])].
		wb chamar: 'Save'.
		wb Close: false]! !

!ImperiumComentarios methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'ImperiumComentarios '; nextPutAll: (ImperiumCaminho nome: origem); nextPutAll: ' → '; nextPutAll: (ImperiumCaminho nome: destino).
	plano ifNotNil: [aStream nextPutAll: ': '; nextPutAll: self resumo]! !

!ImperiumPlanilha methodsFor: 'PDF'!
pdfDaAba: pedido em: pasta
	^self pdfDaAba: pedido faixa: nil em: pasta! !

!ImperiumPlanilha methodsFor: 'PDF'!
pdfDaAba: pedido faixa: textoOuNil em: pasta
	"PDF de uma aba pelo Excel (ilha), aberto só leitura e fechado sem salvar. '{TOTAL}' na faixa vira a última linha com TOTAL
	 ('A1:O{TOTAL}'). Answer {caminho. faixa}. A fila do COM e a RAM são de quem chama."
	| nome destino faixa |
	nome := self nomeDaAba: pedido.
	ImperiumCaminho garantePasta: (ImperiumCaminho absoluto: pasta).
	destino := ImperiumCaminho junta: (ImperiumCaminho absoluto: pasta) com: (ImperiumNome seguro: (ImperiumCaminho nome: (ImperiumCaminho semExtensao: self caminho)) , ' - ' , nome , '.pdf').
	faixa := textoOuNil.
	(faixa notNil and: [faixa includesSubString: '{TOTAL}']) ifTrue: [faixa := faixa copyReplaceAll: '{TOTAL}' with: (self ultimaLinhaComTotal: nome) printString].
	ImperiumExcelProprio com: [:xl | | wb ws |
		wb := xl Workbooks chamar: 'Open' com: #() nomeados: (Dictionary new at: 'Filename' put: self caminho; at: 'ReadOnly' put: true; at: 'UpdateLinks' put: 0; yourself).
		ws := wb Worksheets: nome.
		(faixa ifNil: [ws] ifNotNil: [ws Range: faixa]) chamar: 'ExportAsFixedFormat' com: {0. destino. 0. true. false}.
		wb Close: false].
	^{destino. faixa}! !

!ImperiumPlanilha methodsFor: 'PDF'!
ultimaLinhaComTotal: nome
	"última linha com TOTAL no texto ou na fórmula; sem nenhuma, a última preenchida"
	| r fim |
	r := 0. fim := 1.
	self aba: nome cadaLinha: [:l :cs |
		fim := fim max: l.
		(cs anySatisfy: [:c | | t | t := c formula ifNil: [c valor]. t isString and: [t asUppercase includesSubString: 'TOTAL']]) ifTrue: [r := l]].
	^r = 0 ifTrue: [fim] ifFalse: [r]! !

!ImperiumPlanilhaCx class methodsFor: 'registrar'!
registra
	ImperiumCaixa
		registra: 'xl' bloco: [:a | self xl: a];
		registra: 'xl-pdf' bloco: [:a | self pdf: a];
		registra: 'xl-dump' bloco: [:a | self dump: a];
		registra: 'xl-diff' bloco: [:a | self diff: a];
		registra: 'xl-comentarios' bloco: [:a | self comentarios: a]! !

!ImperiumPlanilhaCx class methodsFor: 'private'!
opcoes: args aceitas: pares soltos: n uso: uso
	| r |
	r := ImperiumCaixa opcoes: args aceitas: pares.
	r first size = n ifFalse: [^ImperiumErro signal: 'uso: ' , uso].
	^r! !

!ImperiumPlanilhaCx class methodsFor: 'private'!
corta: t
	"sem a quebra do fim"
	| s |
	s := t.
	[s notEmpty and: [s last = Character lf]] whileTrue: [s := s copyFrom: 1 to: s size - 1].
	^s! !

!ImperiumPlanilhaCx class methodsFor: 'private'!
itens: texto
	^((texto findTokens: ',') collect: [:x | x withBlanksTrimmed]) reject: [:x | x isEmpty]! !

!ImperiumPlanilhaCx class methodsFor: 'comandos'!
xl: args
	"xl PLAN [--abas] [--aba X] [--procura T] [--celulas L855,O857] [--item 8.1.15] [--max 60]"
	| r o arq p |
	r := self opcoes: args aceitas: #(('--abas' liga) ('--aba' texto) ('--procura' texto) ('--celulas' texto) ('--item' texto) ('--max' inteiro)) soltos: 1
		uso: 'xl PLAN [--abas] [--aba X] [--procura T] [--celulas L855,O857] [--item 8.1.15] [--max 60]'.
	o := r second. arq := r first first.
	(o includesKey: '--item') ifTrue: [
		^self dump: {arq. '--item'. o at: '--item'} , ((o includesKey: '--aba') ifTrue: [{'--aba'. o at: '--aba'}] ifFalse: [#()])].
	p := ImperiumPlanilha em: arq.
	(o includesKey: '--celulas') ifTrue: [^self celulas: (self itens: (o at: '--celulas')) de: p aba: (o at: '--aba' ifAbsent: [ImperiumErro signal: '--celulas pede --aba'])].
	(o includesKey: '--procura') ifTrue: [ | n max t termo |
		n := 0. max := o at: '--max' ifAbsent: [60]. termo := o at: '--procura'.
		t := String streamContents: [:ws | p procura: termo aba: (o at: '--aba' ifAbsent: [nil]) do: [:a :c :x |
			n := n + 1.
			n <= max ifTrue: [ws nextPutAll: a; nextPut: $!!; nextPutAll: c endereco; nextPutAll: ': '; nextPutAll: (ImperiumNome curto: x em: 140); nextPut: Character lf]]].
		^t , n printString , ' célula(s) com ''' , termo , '''' , (n > max ifTrue: [' (mostrando ' , max printString , ')'] ifFalse: [''])].
	^ImperiumTexto junta: ((p fichas reject: [:f | f fourth = 'chartsheet']) collect: [:f | | d |
		d := ImperiumEndereco faixa: (p dimensaoDa: f first).
		f first , '  (' , (ImperiumEndereco pythonDe: (d ifNotNil: [d third])) , ' linhas × ' , (ImperiumEndereco pythonDe: (d ifNotNil: [d fourth])) , ' colunas)' ,
			(f second = 'visible' ifTrue: [''] ifFalse: ['  [oculta]'])])! !

!ImperiumPlanilhaCx class methodsFor: 'comandos'!
celulas: enderecos de: p aba: pedido
	| a es |
	es := enderecos collect: [:e | ImperiumEndereco de: e].
	"só até a última linha pedida"
	a := p aba: pedido faixa: {nil. nil. es inject: 1 into: [:m :e | m max: e key]. nil}.
	^ImperiumTexto junta: (enderecos collect: [:e | | v c |
		c := a celula: e.
		v := c ifNotNil: [c valor].
		String streamContents: [:ws |
			ws nextPutAll: pedido; nextPut: $!!; nextPutAll: e; nextPutAll: ' = '; nextPutAll: ((v isFloat or: [v isKindOf: Boolean]) ifTrue: [ImperiumBr de: v] ifFalse: [ImperiumEndereco pythonDe: v]).
			(c notNil and: [c formula notNil]) ifTrue: [ws nextPutAll: '   fórmula '; nextPutAll: c formula].
			(a comentario: e) ifNotNil: [:t | ws nextPutAll: '   comentário: '; nextPutAll: (ImperiumNome curto: t em: 120)].
			(a link: e) ifNotNil: [:t | ws nextPutAll: '   link: '; nextPutAll: t]]])! !

!ImperiumPlanilhaCx class methodsFor: 'comandos'!
pdf: args
	"xl-pdf PLAN --aba 'Resumo' [--intervalo A1:O{TOTAL}] --saida PASTA"
	| r o q folhas |
	r := self opcoes: args aceitas: #(('--aba' texto) ('--intervalo' texto) ('--saida' texto)) soltos: 1 uso: 'xl-pdf PLAN --aba X [--intervalo A1:O{TOTAL}] --saida PASTA'.
	o := r second.
	((o includesKey: '--aba') and: [o includesKey: '--saida']) ifFalse: [^ImperiumErro signal: 'uso: xl-pdf PLAN --aba X [--intervalo A1:O{TOTAL}] --saida PASTA'].
	q := (ImperiumPlanilha em: r first first) pdfDaAba: (o at: '--aba') faixa: (o at: '--intervalo' ifAbsent: [nil]) em: (o at: '--saida').
	"'nome.pdf: 3 folhas · ...'"
	folhas := ImperiumCaixa cx: {'pdf-info'. q first}.
	folhas := (folhas copyFrom: (ImperiumCaminho nome: q first) size + 3 to: folhas size) copyUpTo: Character space.
	^q first , (q second ifNil: [''] ifNotNil: [:f | ' (intervalo ' , f , ')']) , ' · ' , folhas , ' folha(s)'! !

!ImperiumPlanilhaCx class methodsFor: 'comandos'!
dump: args
	"xl-dump ARQ [--listar] [--aba X] [--intervalo A1:Q50] [--item 1.28,11] [--col-item A] [--grade] [--formulas] [--saida ARQ.md|.csv]"
	| r o arq p a nome linhasOk csv cab saida t nm titulo valor intervalo |
	r := self opcoes: args aceitas: #(('--listar' liga) ('--aba' texto) ('--intervalo' texto) ('--item' texto) ('--col-item' texto) ('--grade' liga) ('--formulas' liga) ('--saida' texto)) soltos: 1
		uso: 'xl-dump ARQ [--listar] [--aba X] [--intervalo A1:Q50] [--item 1.28,11] [--col-item A] [--grade] [--formulas] [--saida ARQ.md|.csv]'.
	o := r second. arq := r first first.
	saida := o at: '--saida' ifAbsent: [nil].
	saida ifNotNil: [ImperiumCaminho confereSaida: saida entradas: {arq}].
	p := ImperiumPlanilha em: arq.
	titulo := '# ' , (ImperiumCaminho nome: arq).
	((o includesKey: '--listar') or: [(o includesKey: '--aba') not]) ifTrue: [
		t := p tabelaDeAbas.
		^titulo , String lfString , String lfString , (ImperiumNome tabelaMd: t colunas linhas: t linhas)].
	nome := p nomeDaAba: (o at: '--aba').
	intervalo := o at: '--intervalo' ifAbsent: [nil].
	a := p aba: nome faixa: intervalo.
	(o includesKey: '--item') ifTrue: [ | c pedidos |
		c := (o at: '--col-item' ifAbsent: [nil]) ifNil: [a colunaDoItem] ifNotNil: [:l | ImperiumEndereco coluna: l].
		c ifNil: [^ImperiumErro signal: 'não achei a coluna de item; informe --col-item.'].
		pedidos := (self itens: (o at: '--item')) asArray.
		linhasOk := (a linhasDosItens: pedidos coluna: c) asSet.
		linhasOk isEmpty ifTrue: [^ImperiumErro signal: 'itens ' , (ImperiumPlanilha lista: pedidos) , ' não encontrados na coluna ' , (ImperiumEndereco letra: c) , ' da aba ''' , nome , '''.']].
	csv := saida notNil and: [(ImperiumCaminho extensao: saida) = '.csv'].
	valor := [:v | (csv and: [v isFloat]) ifTrue: [(ImperiumEndereco inteiroOuRepr: v) copyReplaceAll: '.' with: ','] ifFalse: [ImperiumBr de: v]].
	(o includesKey: '--grade')
		ifTrue: [t := self grade: a linhas: linhasOk formulas: (o includesKey: '--formulas') valor: valor. cab := t first. t := t second]
		ifFalse: [cab := #('célula' 'valor' 'fórmula' 'comentário' 'link' 'mescla'). t := self ficha: a linhas: linhasOk valor: valor].
	csv ifTrue: [
		ImperiumCsv gravar: {cab} , t em: saida.
		^t size printString , ' linhas → ' , saida].
	(o includesKey: '--grade') ifFalse: [
		t := t collect: [:l | {l first. ImperiumNome curto: l second em: 200. ImperiumNome curto: l third em: 200. ImperiumNome curto: l fourth em: 300. ImperiumNome curto: (l at: 5) em: 120. l last}]].
	nm := (a mesclas select: [:m | linhasOk isNil or: [((m at: 1) to: (m at: 3)) anySatisfy: [:l | linhasOk includes: l]]]) size.
	t := titulo , ' · aba ''' , nome , '''' , (intervalo ifNil: [''] ifNotNil: [' · ' , intervalo]) , ((o at: '--item' ifAbsent: [nil]) ifNil: [''] ifNotNil: [:i | ' · itens ' , i]) ,
		String lfString , String lfString , (ImperiumNome tabelaMd: cab linhas: t) , String lfString , String lfString , t size printString , ' linhas; mesclas na faixa: ' , nm printString.
	saida ifNil: [^t].
	(ImperiumArquivo em: saida) gravar: t , String lfString.
	^((t copyFrom: (t lastIndexOf: Character lf) + 1 to: t size) copyUpTo: $;) , ' → ' , saida! !

!ImperiumPlanilhaCx class methodsFor: 'private'!
grade: a linhas: linhasOk formulas: comFormulas valor: valor
	"{cabeçalho. linhas} da tabela linha × coluna"
	| rows cols |
	rows := a linhas select: [:l | linhasOk isNil or: [linhasOk includes: l]].
	cols := Set new.
	rows do: [:l | (a celulasDaLinha: l) do: [:c | cols add: c coluna]].
	cols := cols asArray sort.
	^{#('linha') , (cols collect: [:c | ImperiumEndereco letra: c]).
		rows collect: [:l | {l} , (cols collect: [:k | | c |
			c := a linha: l coluna: k.
			c isNil ifTrue: [''] ifFalse: [
				(c formula notNil and: [comFormulas or: [c valor isNil]]) ifTrue: [c formula] ifFalse: [valor value: c valor]]])]}! !

!ImperiumPlanilhaCx class methodsFor: 'private'!
ficha: a linhas: linhasOk valor: valor
	"uma linha por célula com valor, fórmula, comentário ou link"
	| chaves |
	chaves := Set new.
	a celulasDo: [:c | chaves add: (ImperiumEndereco chave: c linha com: c coluna)].
	a comentarios keysDo: [:k | chaves add: k].
	a links keysDo: [:k | chaves add: k].
	linhasOk ifNotNil: [chaves := chaves select: [:k | linhasOk includes: (k bitShift: -15)]].
	^chaves asArray sort collect: [:k | | l c cel m |
		l := k bitShift: -15. c := k bitAnd: 32767.
		cel := a linha: l coluna: c.
		m := a mesclaLinha: l coluna: c.
		{ImperiumEndereco linha: l coluna: c.
			cel ifNil: [''] ifNotNil: [valor value: cel valor].
			(cel ifNotNil: [cel formula]) ifNil: [''].
			a comentarioDaChave: k.
			(a links at: k ifAbsent: [nil]) ifNil: [''].
			m ifNil: [''] ifNotNil: [(ImperiumAba textoDaMescla: m) , (((m at: 1) = l and: [(m at: 2) = c]) ifTrue: [''] ifFalse: [' (escondida)'])]}]! !

!ImperiumPlanilhaCx class methodsFor: 'comandos'!
diff: args
	"xl-diff ANTES DEPOIS [--aba X]... [--col-item A] [--tol N] [--md ARQ] [--xlsx ARQ] [--max-md 300] [--limite-mb 20] [--rotulos A,B]"
	| r o d t |
	r := self opcoes: args aceitas: #(('--aba' lista) ('--col-item' texto) ('--tol' texto) ('--md' texto) ('--xlsx' texto) ('--max-md' inteiro) ('--limite-mb' numero) ('--rotulos' texto)) soltos: 2
		uso: 'xl-diff ANTES DEPOIS [--aba X]... [--col-item A] [--tol 0.000001] [--md ARQ] [--xlsx ARQ] [--max-md 300] [--limite-mb 20] [--rotulos A,B]'.
	o := r second.
	d := ImperiumRevisoes de: r first first para: r first second.
	o at: '--aba' ifPresent: [:x | d abas: x asArray].
	o at: '--col-item' ifPresent: [:x | d colunaDoItem: x].
	o at: '--tol' ifPresent: [:x | d tolerancia: x asNumber asFloat].
	o at: '--max-md' ifPresent: [:x | d maximo: x].
	o at: '--limite-mb' ifPresent: [:x | d limiteMb: x].
	o at: '--rotulos' ifPresent: [:x | d rotulos: x].
	{o at: '--md' ifAbsent: [nil]. o at: '--xlsx' ifAbsent: [nil]} do: [:s | s ifNotNil: [
		ImperiumCaminho confereSaida: s entradas: r first.
		(ImperiumCaminho existe: s) ifTrue: [^ImperiumErro signal: 'já existe, nada gravado: ' , s]]].
	t := (o at: '--md' ifAbsent: [nil])
		ifNil: [d texto]
		ifNotNil: [:s | d gravarMd: s. d cabecalho , String lfString , String lfString , 'Markdown completo → ' , s].
	^t , ((o at: '--xlsx' ifAbsent: [nil]) ifNil: [''] ifNotNil: [:s | d gravarXlsx: s. String lfString , 'xlsx → ' , s])! !

!ImperiumPlanilhaCx class methodsFor: 'comandos'!
comentarios: args
	"xl-comentarios listar ARQ [--aba X]... [--saida ARQ.csv|.md]  |  copiar ORIGEM DESTINO --saida COPIA [--aba X]... [--por celula|item] [--col-item A] [--substituir] [--simular] [--relatorio ARQ.csv]"
	args isEmpty ifTrue: [^ImperiumErro signal: 'uso: xl-comentarios listar ARQ | copiar ORIGEM DESTINO --saida COPIA'].
	args first = 'listar' ifTrue: [^self listaComentarios: args allButFirst].
	args first = 'copiar' ifTrue: [^self copiaComentarios: args allButFirst].
	^ImperiumErro signal: 'xl-comentarios: listar ou copiar'! !

!ImperiumPlanilhaCx class methodsFor: 'private'!
listaComentarios: args
	| r t saida md |
	r := self opcoes: args aceitas: #(('--aba' lista) ('--saida' texto)) soltos: 1 uso: 'xl-comentarios listar ARQ [--aba X]... [--saida ARQ.csv|.md]'.
	t := ImperiumComentarios lista: r first first abas: (r second at: '--aba' ifAbsent: [nil]).
	saida := r second at: '--saida' ifAbsent: [nil].
	saida ifNotNil: [ImperiumCaminho confereSaida: saida entradas: r first].
	(saida notNil and: [(ImperiumCaminho extensao: saida) = '.csv'])
		ifTrue: [ImperiumCsv gravar: {t colunas} , t linhas em: saida]
		ifFalse: [
			md := '# Comentários de ' , (ImperiumCaminho nome: r first first) , ': ' , t size printString , String lfString , String lfString ,
				(ImperiumNome tabelaMd: t colunas linhas: (t linhas collect: [:l | (l copyFrom: 1 to: 6) , {ImperiumNome curto: l last em: 300}])).
			saida ifNil: [^md].
			(ImperiumArquivo em: saida) gravar: md].
	^t size printString , ' comentários → ' , saida! !

!ImperiumPlanilhaCx class methodsFor: 'private'!
copiaComentarios: args
	| r o c saida feito uso por nada |
	uso := 'xl-comentarios copiar ORIGEM DESTINO --saida COPIA [--aba X]... [--por celula|item] [--col-item A] [--substituir] [--simular] [--relatorio ARQ.csv]'.
	r := self opcoes: args aceitas: #(('--aba' lista) ('--saida' texto) ('--por' texto) ('--col-item' texto) ('--substituir' liga) ('--simular' liga) ('--relatorio' texto)) soltos: 2 uso: uso.
	o := r second.
	saida := o at: '--saida' ifAbsent: [^ImperiumErro signal: 'uso: ' , uso].
	por := o at: '--por' ifAbsent: ['celula'].
	(#('celula' 'item') includes: por) ifFalse: [^ImperiumErro signal: 'uso: ' , uso].
	ImperiumCaminho confereSaida: saida entradas: r first.
	c := ImperiumComentarios de: r first first para: r first second.
	por = 'item' ifTrue: [c porItem].
	o at: '--aba' ifPresent: [:x | c abas: x asArray].
	o at: '--col-item' ifPresent: [:x | c colunaDoItem: x].
	(o includesKey: '--substituir') ifTrue: [c substituir].
	feito := ''. nada := ''.
	(o includesKey: '--simular')
		ifTrue: [feito := ' (SIMULAÇÃO)']
		ifFalse: [
			c aFazer isEmpty
				ifTrue: [nada := 'Nada a inserir: nenhuma cópia foi criada.' , String lfString]
				ifFalse: [ | t |
					t := c gravarEm: saida.
					nada := 'Excel: ' , (t copyUpTo: $→) withBlanksTrimmed , String lfString.
					feito := ' (gravado em ' , (t copyFrom: (t indexOf: $→) + 2 to: t size) , ')']].
	o at: '--relatorio' ifPresent: [:x |
		ImperiumCsv gravar: {#('situação' 'aba origem' 'aba destino' 'item' 'célula origem' 'célula destino' 'texto' 'comentário que já estava')} , c plano em: x].
	^nada , String lfString , '# Cópia de comentários: ' , (ImperiumCaminho nome: r first first) , ' → ' , (ImperiumCaminho nome: r first second) , feito , String lfString ,
		'- por: ' , (por = 'celula' ifTrue: ['mesma célula'] ifFalse: ['item (casamento de linhas)']) , String lfString , '- ' , c resumo , String lfString , String lfString , c tabela ,
		((o at: '--relatorio' ifAbsent: [nil]) ifNil: [''] ifNotNil: [:x | String lfString , String lfString , 'relatório → ' , x])! !
