'Imperium-Documento-Leitura: lê .docx sem abrir o Word (ImperiumDocx) e acha os campos que se preenchem (ImperiumDocCampo). 27/12/2026.'!

Object subclass: #ImperiumDocx
	instanceVariableNames: 'zip partes principal'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Documento'!

Object subclass: #ImperiumDocCampo
	instanceVariableNames: 'tipo nome instrucao dono parte pares resultado controle fase'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Documento'!

!ImperiumDocx commentStamp: 'W08 27/Dec/2026' prior: 0!
Documento .docx lido direto do zip, sem abrir o Word: (ImperiumDocx em: 'C:\x\oficio.docx') texto (parágrafos e tabelas na ordem, como o cx.py doc-texto), textoCompleto (mais controles de conteúdo, caixas de texto, cabeçalho e rodapé), paragrafos, tabelas, tabela: n (ImperiumTabela), procurar: 'termo', campos (ImperiumLista de ImperiumDocCampo), propriedades, imagens. Só lê: para alterar, ImperiumDocxNovo de: modelo.!

!ImperiumDocCampo commentStamp: 'W08 27/Dec/2026' prior: 0!
Um campo do documento. tipo: #controle (controle de conteúdo, pela marca ou pelo título), #formulario (FORMTEXT), #mesclagem (MERGEFIELD), #indicador, #chave ({{nome}} no texto) ou #campo (PAGE, TOC, REF: o Word é que atualiza). nome, valor, instrucao, preenchivel. Preencher: ImperiumDocxNovo preenche:.!

!ImperiumDocx class methodsFor: 'abrir'!
em: umCaminho
	^self new setZip: (ImperiumZip em: umCaminho)! !

!ImperiumDocx methodsFor: 'private'!
setZip: z
	| rel |
	zip := z. partes := Dictionary new.
	(z tem: '_rels/.rels') ifFalse: [^ImperiumErro signal: 'não é documento do Office: ' , z caminho].
	rel := (ImperiumDocXml ler: (z bytesDe: '_rels/.rels')) elementos detect: [:r | (r em: 'Type') endsWith: '/officeDocument'] ifNone: [nil].
	principal := rel ifNotNil: [ | a | a := rel em: 'Target'. (a beginsWith: '/') ifTrue: [a copyFrom: 2 to: a size] ifFalse: [a]].
	((z tem: principal) and: [self documento nomeCompleto = 'w:document']) ifFalse: [^ImperiumErro signal: 'não é .docx: ' , z caminho]! !

!ImperiumDocx methodsFor: 'acesso'!
caminho
	^zip caminho! !

!ImperiumDocx methodsFor: 'acesso'!
nomes
	"as partes do pacote"
	^zip nomes! !

!ImperiumDocx methodsFor: 'acesso'!
parte: nome
	"a raiz da parte, lida uma vez"
	^partes at: nome ifAbsentPut: [ImperiumDocXml ler: (zip bytesDe: nome)]! !

!ImperiumDocx methodsFor: 'acesso'!
documento
	^self parte: principal! !

!ImperiumDocx methodsFor: 'acesso'!
corpo
	^self documento um: 'w:body'! !

!ImperiumDocx methodsFor: 'private'!
partesComo: marca
	"'header' -> as partes de cabeçalho, na ordem do nome"
	^((self nomes select: [:n | ('word/' , marca , '*.xml') match: n]) asSortedCollection: [:a :b | a size < b size or: [a size = b size and: [a <= b]]]) asArray! !

!ImperiumDocx methodsFor: 'private'!
partesDeTexto
	^{principal} , (self partesComo: 'header') , (self partesComo: 'footer')! !

!ImperiumDocx methodsFor: 'texto'!
linhas
	"Parágrafos que têm texto e linhas de tabela ('a | b'), na ordem do corpo: o doc-texto do cx.py"
	| out t |
	out := OrderedCollection new.
	self corpo filhos do: [:el | el isString ifFalse: [
		el nome = 'p' ifTrue: [
			t := ImperiumDocXml apara: el textoDoParagrafo.
			t isEmpty ifFalse: [out add: t]].
		el nome = 'tbl' ifTrue: [(self linhasDaTabela: el) do: [:l |
			out add: (String streamContents: [:ws | l do: [:c | ws nextPutAll: c] separatedBy: [ws nextPutAll: ' | ']])]]]].
	^out asArray! !

!ImperiumDocx methodsFor: 'texto'!
texto
	^ImperiumTexto junta: self linhas! !

!ImperiumDocx methodsFor: 'texto'!
textoCompleto
	"Todos os parágrafos, inclusive os de controle de conteúdo (sumário), caixa de texto, cabeçalho e rodapé"
	^ImperiumTexto junta: (self partesDeTexto inject: OrderedCollection new into: [:out :n | | l |
		l := OrderedCollection new.
		self paragrafosDe: (self parte: n) do: [:p | | t | t := ImperiumDocXml apara: (self proprios: p). t isEmpty ifFalse: [l add: t]].
		(l notEmpty and: [n ~= principal]) ifTrue: [out add: '=== ' , (ImperiumCaminho nome: n) , ' ==='].
		out addAll: l; yourself])! !

!ImperiumDocx methodsFor: 'private'!
paragrafosDe: no do: umBloco
	"todo w:p, em qualquer nível; a cópia antiga (mc:Fallback) de uma caixa de texto não conta duas vezes"
	no filhos asArray do: [:f | (f isString or: [f nomeCompleto = 'mc:Fallback']) ifFalse: [
		f nomeCompleto = 'w:p' ifTrue: [umBloco value: f].
		self paragrafosDe: f do: umBloco]]! !

!ImperiumDocx methodsFor: 'private'!
proprios: p
	^ImperiumDocXml junta: ((self runsDe: p) collect: [:r | r textoDoRun])! !

!ImperiumDocx methodsFor: 'private'!
runsDe: p
	"os w:r do parágrafo, também dentro de hiperligação, controle e inserção, sem os das caixas de texto nem os excluídos"
	| l |
	l := OrderedCollection new.
	self poeRunsDe: p em: l.
	^l! !

!ImperiumDocx methodsFor: 'private'!
poeRunsDe: no em: l
	no filhos do: [:f | f isString ifFalse: [
		f nomeCompleto = 'w:r'
			ifTrue: [l add: f]
			ifFalse: [(#('w:p' 'w:del' 'w:pPr') includes: f nomeCompleto) ifFalse: [self poeRunsDe: f em: l]]]]! !

!ImperiumDocx methodsFor: 'texto'!
paragrafos
	"os do corpo que têm texto, sem os das tabelas"
	^((self corpo varios: 'w:p') collect: [:p | ImperiumDocXml apara: p textoDoParagrafo]) asArray reject: [:t | t isEmpty]! !

!ImperiumDocx methodsFor: 'texto'!
procurar: termo
	"ImperiumLista das linhas que contêm o termo, sem diferença de acento nem de caixa; procura no texto completo"
	| i l |
	i := 0. l := OrderedCollection new.
	(self textoCompleto findTokens: String lfString) do: [:t |
		i := i + 1.
		(ImperiumNome contem: termo em: t) ifTrue: [l add: i printString , ': ' , (ImperiumNome curto: t em: 200)]].
	^ImperiumLista de: l! !

!ImperiumDocx methodsFor: 'tabelas'!
elementosTabela
	^(self corpo varios: 'w:tbl') asArray! !

!ImperiumDocx methodsFor: 'tabelas'!
celulasDe: tbl
	"Array de linhas; cada linha, a célula (w:tc) de cada coluna da grade: mescla para o lado repete a célula, mescla para baixo traz a de cima"
	| acima |
	acima := Dictionary new.
	^(tbl varios: 'w:tr') asArray collect: [:tr | | linha pos novo |
		linha := OrderedCollection new. novo := Dictionary new.
		pos := self inteiro: 'w:gridBefore' de: (tr um: 'w:trPr') senao: 0.
		(tr varios: 'w:tc') do: [:tc | | pr raiz vm |
			pr := tc um: 'w:tcPr'.
			vm := pr ifNotNil: [pr um: 'w:vMerge'].
			raiz := (vm notNil and: [((vm em: 'w:val') ifNil: ['continue']) = 'continue'])
				ifTrue: [acima at: pos ifAbsent: [tc]] ifFalse: [tc].
			novo at: pos put: raiz.
			(self inteiro: 'w:gridSpan' de: (raiz um: 'w:tcPr') senao: 1) timesRepeat: [linha add: raiz].
			pos := pos + (self inteiro: 'w:gridSpan' de: pr senao: 1)].
		acima := novo.
		linha asArray]! !

!ImperiumDocx methodsFor: 'private'!
inteiro: nome de: pr senao: n
	pr ifNil: [^n].
	^(pr um: nome) ifNil: [n] ifNotNil: [:e | (e em: 'w:val') ifNil: [n] ifNotNil: [:v | (ImperiumDocXml inteiro: v) ifNil: [n]]]! !

!ImperiumDocx methodsFor: 'private'!
linhasDaTabela: tbl
	^(self celulasDe: tbl) collect: [:l | l collect: [:tc | (ImperiumDocXml apara: tc textoDaCelula) copyReplaceAll: String lfString with: ' ']]! !

!ImperiumDocx methodsFor: 'tabelas'!
tabela: n
	"ImperiumTabela da n-ésima tabela do corpo; a 1ª linha dá os nomes das colunas"
	| ls max |
	n > self elementosTabela size ifTrue: [^ImperiumErro signal: 'o documento tem ' , self elementosTabela size printString , ' tabela(s)'].
	ls := self linhasDaTabela: (self elementosTabela at: n).
	ls isEmpty ifTrue: [^ImperiumTabela colunas: #() linhas: #()].
	max := ls inject: 0 into: [:m :l | m max: l size].
	ls := ls collect: [:l | l , (Array new: max - l size withAll: '')].
	^ImperiumTabela colunas: ls first linhas: (ls copyFrom: 2 to: ls size)! !

!ImperiumDocx methodsFor: 'tabelas'!
tabelas
	^(1 to: self elementosTabela size) collect: [:i | self tabela: i]! !

!ImperiumDocx methodsFor: 'campos'!
campos
	"ImperiumLista de ImperiumDocCampo, do corpo, do cabeçalho e do rodapé"
	^ImperiumLista de: (self partesDeTexto inject: OrderedCollection new into: [:l :n | l addAll: (self camposDe: n); yourself])! !

!ImperiumDocx methodsFor: 'campos'!
tabelaDeCampos
	^ImperiumTabela colunas: #('tipo' 'nome' 'valor' 'parte') linhas: (self campos asArray collect: [:c | {c tipo asString. c nome. c valor. ImperiumCaminho nome: c parte}])! !

!ImperiumDocx methodsFor: 'private'!
camposDe: nomeDaParte
	| raiz l pilha abertos |
	raiz := self parte: nomeDaParte.
	l := OrderedCollection new. pilha := OrderedCollection new. abertos := OrderedCollection new.
	self anda: raiz faz: [:pai :f | | n |
		n := f nomeCompleto.
		n = 'w:sdt' ifTrue: [l add: (ImperiumDocCampo controle: f pai: pai em: nomeDaParte)].
		n = 'w:fldSimple' ifTrue: [l add: (ImperiumDocCampo simples: f pai: pai em: nomeDaParte)].
		(n = 'w:bookmarkStart' and: [((f em: 'w:name') beginsWith: '_') not]) ifTrue: [abertos add: (l add: (ImperiumDocCampo indicador: f em: nomeDaParte))].
		n = 'w:bookmarkEnd' ifTrue: [abertos := abertos reject: [:c | c fechaIndicador: (f em: 'w:id')]].
		n = 'w:r' ifTrue: [
			abertos do: [:c | c run: f pai: pai].
			f filhos do: [:x | x isString ifFalse: [ | k |
				k := x nomeCompleto.
				k = 'w:fldChar' ifTrue: [ | tipo |
					tipo := x em: 'w:fldCharType'.
					tipo = 'begin' ifTrue: [pilha addLast: (l add: (ImperiumDocCampo complexo: x em: nomeDaParte))].
					tipo = 'separate' ifTrue: [pilha isEmpty ifFalse: [pilha last separa]].
					tipo = 'end' ifTrue: [pilha isEmpty ifFalse: [pilha removeLast run: f pai: pai; fecha]]].
				k = 'w:instrText' ifTrue: [pilha isEmpty ifFalse: [pilha last instrucao: x texto]].
				k = 'w:t' ifTrue: [pilha do: [:c | c resultado: f]]]].
			pilha do: [:c | c run: f pai: pai]]].
	self paragrafosDe: raiz do: [:p | (self chavesEm: (self proprios: p)) do: [:c | l add: (ImperiumDocCampo chave: c em: nomeDaParte)]].
	^l! !

!ImperiumDocx methodsFor: 'private'!
anda: no faz: umBloco
	no filhos asArray do: [:f | (f isString or: [f nomeCompleto = 'mc:Fallback']) ifFalse: [
		umBloco value: no value: f.
		self anda: f faz: umBloco]]! !

!ImperiumDocx methodsFor: 'private'!
chavesEm: t
	"os nomes entre {{ e }}"
	| l i j |
	l := OrderedCollection new. i := 1.
	[(i := t indexOfSubCollection: '{{' startingAt: i) > 0 and: [(j := t indexOfSubCollection: '}}' startingAt: i + 2) > 0]] whileTrue: [
		l add: (t copyFrom: i + 2 to: j - 1).
		i := j + 2].
	^l! !

!ImperiumDocx methodsFor: 'acesso'!
propriedades
	"autor, modificadoPor, titulo, assunto, comentarios, palavras, categoria, situacao, revisao, criado e modificado; '' quando vazio"
	| d r |
	d := OrderedDictionary new.
	r := (zip tem: 'docProps/core.xml') ifTrue: [self parte: 'docProps/core.xml'].
	self class nomesDePropriedade do: [:p | d at: p first put: ((r ifNotNil: [r um: p second]) ifNil: [''] ifNotNil: [:e | e texto])].
	^d! !

!ImperiumDocx class methodsFor: 'private'!
nomesDePropriedade
	^#(('autor' 'dc:creator') ('modificadoPor' 'cp:lastModifiedBy') ('titulo' 'dc:title') ('assunto' 'dc:subject') ('comentarios' 'dc:description') ('palavras' 'cp:keywords') ('categoria' 'cp:category') ('situacao' 'cp:contentStatus') ('revisao' 'cp:revision') ('criado' 'dcterms:created') ('modificado' 'dcterms:modified'))! !

!ImperiumDocx methodsFor: 'acesso'!
imagens
	"ImperiumTabela: parte e tamanho em bytes"
	^ImperiumTabela colunas: #('imagem' 'bytes') linhas: ((self nomes select: [:n | 'word/media/*' match: n]) collect: [:n | {n. zip tamanhoDe: n}])! !

!ImperiumDocx methodsFor: 'printing'!
printOn: aStream
	zip ifNil: [^super printOn: aStream].
	aStream nextPutAll: self class name; space; nextPutAll: (ImperiumCaminho nome: self caminho); nextPutAll: ': '; print: self paragrafos size; nextPutAll: ' parágrafos, ';
		print: self elementosTabela size; nextPutAll: ' tabelas, '; print: self imagens linhas size; nextPutAll: ' imagens'! !

!ImperiumDocCampo class methodsFor: 'private'!
controle: sdt pai: pai em: p
	| pr |
	pr := sdt um: 'w:sdtPr'.
	^self new setTipo: #controle
		nome: ((#('w:tag' 'w:alias') collect: [:n | (pr ifNotNil: [pr um: n]) ifNil: [''] ifNotNil: [:e | (e em: 'w:val') ifNil: ['']]]) detect: [:t | t notEmpty] ifNone: [''])
		dono: sdt parte: p! !

!ImperiumDocCampo class methodsFor: 'private'!
simples: f pai: pai em: p
	| c |
	c := self new setTipo: #campo nome: '' dono: f parte: p.
	c instrucao: ((f em: 'w:instr') ifNil: ['']); separa.
	(f todosOs: 'w:r') do: [:r | c resultado: r].
	c run: f pai: pai; fecha.
	^c! !

!ImperiumDocCampo class methodsFor: 'private'!
complexo: fldChar em: p
	^self new setTipo: #campo nome: '' dono: fldChar parte: p! !

!ImperiumDocCampo class methodsFor: 'private'!
indicador: b em: p
	^(self new setTipo: #indicador nome: (b em: 'w:name') dono: b parte: p) separa! !

!ImperiumDocCampo class methodsFor: 'private'!
chave: umNome em: p
	^self new setTipo: #chave nome: umNome dono: nil parte: p! !

!ImperiumDocCampo methodsFor: 'private'!
setTipo: t nome: n dono: d parte: p
	tipo := t. nome := n. dono := d. parte := p. instrucao := ''.
	pares := OrderedCollection new. resultado := OrderedCollection new. fase := #instrucao! !

!ImperiumDocCampo methodsFor: 'private'!
instrucao: t
	fase = #instrucao ifTrue: [instrucao := instrucao , t]! !

!ImperiumDocCampo methodsFor: 'private'!
separa
	fase := #resultado! !

!ImperiumDocCampo methodsFor: 'private'!
run: r pai: pai
	(pares notEmpty and: [pares last last == r]) ifFalse: [pares add: {pai. r}].
	tipo = #indicador ifTrue: [self resultado: r]! !

!ImperiumDocCampo methodsFor: 'private'!
resultado: r
	(fase = #resultado and: [(resultado identityIncludes: r) not]) ifTrue: [resultado add: r]! !

!ImperiumDocCampo methodsFor: 'private'!
fechaIndicador: id
	^(dono em: 'w:id') = id! !

!ImperiumDocCampo methodsFor: 'private'!
fecha
	"fim do campo: o tipo e o nome saem da instrução"
	| ts |
	fase := #fechado.
	ts := instrucao findTokens: ' ' , String tab.
	ts isEmpty ifTrue: [^self].
	(ts first asUppercase beginsWith: 'FORM') ifTrue: [
		tipo := #formulario.
		nome := (((dono um: 'w:ffData') ifNotNil: [:d | d um: 'w:name']) ifNotNil: [:n | n em: 'w:val']) ifNil: ['']. ^self].
	(ts first asUppercase = 'MERGEFIELD' and: [ts size > 1]) ifTrue: [
		tipo := #mesclagem.
		"nome com espaço vem entre aspas"
		nome := (ts second beginsWith: '"') ifTrue: [(instrucao copyAfter: $") copyUpTo: $"] ifFalse: [ts second]. ^self].
	nome := ts first asUppercase! !

!ImperiumDocCampo methodsFor: 'acesso'!
tipo
	^tipo! !

!ImperiumDocCampo methodsFor: 'acesso'!
nome
	^nome! !

!ImperiumDocCampo methodsFor: 'acesso'!
instrucao
	^ImperiumDocXml apara: instrucao! !

!ImperiumDocCampo methodsFor: 'acesso'!
parte
	^parte! !

!ImperiumDocCampo methodsFor: 'acesso'!
dono
	^dono! !

!ImperiumDocCampo methodsFor: 'acesso'!
pares
	"{pai. run} de tudo o que forma o campo"
	^pares! !

!ImperiumDocCampo methodsFor: 'acesso'!
runs
	"os runs do valor"
	^tipo = #controle ifTrue: [((dono um: 'w:sdtContent') ifNil: [^#()]) todosOs: 'w:r'] ifFalse: [resultado]! !

!ImperiumDocCampo methodsFor: 'acesso'!
valor
	tipo = #chave ifTrue: [^''].
	^ImperiumDocXml junta: (self runs collect: [:r | r textoDoRun])! !

!ImperiumDocCampo methodsFor: 'acesso'!
preenchivel
	^tipo ~= #campo and: [nome notEmpty]! !

!ImperiumDocCampo methodsFor: 'printing'!
printOn: aStream
	tipo ifNil: [^super printOn: aStream].
	aStream nextPutAll: tipo; space; nextPutAll: nome.
	tipo = #chave ifFalse: [aStream nextPutAll: ' = '''; nextPutAll: (ImperiumNome curto: self valor em: 40); nextPut: $']! !
