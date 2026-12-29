'Imperium-Planilha-Grava: .xlsx novo sem abrir o Excel (ImperiumPlanilhaNova, ImperiumAbaNova) e relatório da comparação em .xlsx. 27/12/2026.'!

Object subclass: #ImperiumPlanilhaNova
	instanceVariableNames: 'abas formatos autor'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Planilha'!

Object subclass: #ImperiumAbaNova
	instanceVariableNames: 'planilha nome cabecalho linhas larguras formatos sinais'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Planilha'!

!ImperiumPlanilhaNova commentStamp: 'W06 27/Dec/2026' prior: 0!
Planilha .xlsx nova, em Smalltalk, sem abrir o Excel: | p | p := ImperiumPlanilhaNova new. (p aba: 'Resumo') cabecalho: #('Item' 'R$'); linhas: dados; larguras: #(10 18); formato: '#,##0.00' colunas: #(2); sinal: 2. p gravarEm: 'C:\x\r.xlsx'. Valor: número, texto, true/false, Date, DateAndTime, nil ou ImperiumFormula. Nunca grava sobre arquivo que existe.!

!ImperiumAbaNova commentStamp: 'W06 27/Dec/2026' prior: 0!
Aba da ImperiumPlanilhaNova: cabecalho: (negrito, 1ª linha congelada e filtro), linha: linhas:, larguras: (na ordem das colunas), formato:colunas: (código do Excel em inglês), sinal: coluna (condicional do usuário: negativo vermelho, positivo verde).!

!ImperiumFormula methodsFor: 'acesso'!
texto
	^texto! !

!ImperiumPlanilhaNova methodsFor: 'montar'!
aba: umNome
	"a aba com esse nome, criada se não existe. Até 31 caracteres, sem : \ / ? * [ ]"
	| n |
	abas ifNil: [abas := OrderedCollection new].
	n := umNome collect: [:c | (':\/?*[]' includes: c) ifTrue: [$_] ifFalse: [c]].
	n size > 31 ifTrue: [n := n copyFrom: 1 to: 31].
	^abas detect: [:a | a nome = n] ifNone: [abas add: (ImperiumAbaNova new setPlanilha: self nome: n)]! !

!ImperiumPlanilhaNova methodsFor: 'montar'!
autor: umTexto
	autor := umTexto! !

!ImperiumPlanilhaNova methodsFor: 'private'!
estilo: codigo
	"índice do estilo de um formato numérico; 0 geral, 1 cabeçalho"
	formatos ifNil: [formatos := OrderedCollection new].
	(formatos includes: codigo) ifFalse: [formatos add: codigo].
	^(formatos indexOf: codigo) + 1! !

!ImperiumPlanilhaNova methodsFor: 'gravar'!
gravarEm: umCaminho
	| z tipos rels livro i xmls |
	(abas isNil or: [abas isEmpty]) ifTrue: [^ImperiumErro signal: 'planilha sem nenhuma aba'].
	(ImperiumCaminho existe: umCaminho) ifTrue: [^ImperiumErro signal: 'já existe, nada gravado: ' , umCaminho].
	xmls := abas collect: [:a | a xml].
	z := ImperiumZipNovo new.
	tipos := WriteStream on: String new. rels := WriteStream on: String new. livro := WriteStream on: String new.
	i := 0.
	abas do: [:a |
		i := i + 1.
		tipos nextPutAll: '<Override PartName="/xl/worksheets/sheet'; print: i; nextPutAll: '.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>'.
		rels nextPutAll: '<Relationship Id="rId'; print: i; nextPutAll: '" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet'; print: i; nextPutAll: '.xml"/>'.
		livro nextPutAll: '<sheet name="'; nextPutAll: (ImperiumXml protege: a nome); nextPutAll: '" sheetId="'; print: i; nextPutAll: '" r:id="rId'; print: i; nextPutAll: '"/>'].
	z add: '[Content_Types].xml' texto: self cab , '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/><Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/><Override PartName="/docProps/core.xml" ContentType="application/vnd.openxmlformats-package.core-properties+xml"/>' , tipos contents , '</Types>'.
	z add: '_rels/.rels' texto: self cab , '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/><Relationship Id="rId2" Type="http://schemas.openxmlformats.org/package/2006/relationships/metadata/core-properties" Target="docProps/core.xml"/></Relationships>'.
	z add: 'docProps/core.xml' texto: self cab , '<cp:coreProperties xmlns:cp="http://schemas.openxmlformats.org/package/2006/metadata/core-properties" xmlns:dc="http://purl.org/dc/elements/1.1/"><dc:creator>' , (ImperiumXml protege: (autor ifNil: [''])) , '</dc:creator></cp:coreProperties>'.
	z add: 'xl/workbook.xml' texto: self cab , '<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><sheets>' , livro contents , '</sheets>' , self filtros , '<calcPr calcId="124519" fullCalcOnLoad="1"/></workbook>'.
	z add: 'xl/_rels/workbook.xml.rels' texto: self cab , '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">' , rels contents , '<Relationship Id="rId' , (i + 1) printString , '" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/></Relationships>'.
	z add: 'xl/styles.xml' texto: self estilos.
	i := 0.
	xmls do: [:x | i := i + 1. z add: 'xl/worksheets/sheet' , i printString , '.xml' texto: x].
	z gravarEm: umCaminho.
	^umCaminho! !

!ImperiumPlanilhaNova methodsFor: 'private'!
cab
	^'<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' , String lfString! !

!ImperiumPlanilhaNova methodsFor: 'private'!
filtros
	"nome oculto que o Excel espera de cada filtro"
	| i t |
	i := -1.
	t := String streamContents: [:ws | abas do: [:a |
		i := i + 1.
		a faixaDoFiltro ifNotNil: [:f | ws nextPutAll: '<definedName name="_xlnm._FilterDatabase" localSheetId="'; print: i; nextPutAll: '" hidden="1">''';
			nextPutAll: (ImperiumXml protege: (a nome copyReplaceAll: '''' with: '''''')); nextPutAll: '''!!'; nextPutAll: f; nextPutAll: '</definedName>']]].
	^t isEmpty ifTrue: [''] ifFalse: ['<definedNames>' , t , '</definedNames>']! !

!ImperiumPlanilhaNova methodsFor: 'private'!
estilos
	| fs n |
	fs := formatos ifNil: [#()].
	^String streamContents: [:ws |
		ws nextPutAll: self cab; nextPutAll: '<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'.
		fs isEmpty ifFalse: [
			ws nextPutAll: '<numFmts count="'; print: fs size; nextPutAll: '">'.
			n := 163.
			fs do: [:f | n := n + 1. ws nextPutAll: '<numFmt numFmtId="'; print: n; nextPutAll: '" formatCode="'; nextPutAll: (ImperiumXml protege: f); nextPutAll: '"/>'].
			ws nextPutAll: '</numFmts>'].
		ws nextPutAll: '<fonts count="2"><font><sz val="11"/><name val="Calibri"/><family val="2"/></font><font><b/><sz val="11"/><name val="Calibri"/><family val="2"/></font></fonts><fills count="2"><fill><patternFill patternType="none"/></fill><fill><patternFill patternType="gray125"/></fill></fills><borders count="1"><border><left/><right/><top/><bottom/><diagonal/></border></borders><cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs><cellXfs count="'; print: fs size + 2; nextPutAll: '"><xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/><xf numFmtId="0" fontId="1" fillId="0" borderId="0" xfId="0" applyFont="1" applyAlignment="1"><alignment vertical="center" wrapText="1"/></xf>'.
		n := 163.
		fs do: [:f | n := n + 1. ws nextPutAll: '<xf numFmtId="'; print: n; nextPutAll: '" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"/>'].
		ws nextPutAll: '</cellXfs><cellStyles count="1"><cellStyle name="Normal" xfId="0" builtinId="0"/></cellStyles><dxfs count="2"><dxf><font><color rgb="FF9C0006"/></font><fill><patternFill patternType="solid"><fgColor rgb="FFFFC7CE"/><bgColor rgb="FFFFC7CE"/></patternFill></fill></dxf><dxf><font><color rgb="FF006100"/></font><fill><patternFill patternType="solid"><fgColor rgb="FFC6EFCE"/><bgColor rgb="FFC6EFCE"/></patternFill></fill></dxf></dxfs></styleSheet>']! !

!ImperiumPlanilhaNova methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'ImperiumPlanilhaNova: '; nextPutAll: (ImperiumTexto junta: ((abas ifNil: [#()]) collect: [:a | a printString]))! !

!ImperiumAbaNova methodsFor: 'private'!
setPlanilha: p nome: n
	planilha := p. nome := n.
	linhas := OrderedCollection new. larguras := #(). formatos := Dictionary new. sinais := OrderedCollection new! !

!ImperiumAbaNova methodsFor: 'montar'!
nome
	^nome! !

!ImperiumAbaNova methodsFor: 'montar'!
cabecalho: textos
	cabecalho := textos asArray! !

!ImperiumAbaNova methodsFor: 'montar'!
linha: valores
	linhas add: valores asArray! !

!ImperiumAbaNova methodsFor: 'montar'!
linhas: variasLinhas
	variasLinhas do: [:l | self linha: l]! !

!ImperiumAbaNova methodsFor: 'montar'!
tabela: umaImpTabela
	self cabecalho: umaImpTabela colunas; linhas: umaImpTabela linhas! !

!ImperiumAbaNova methodsFor: 'montar'!
larguras: numeros
	larguras := numeros! !

!ImperiumAbaNova methodsFor: 'montar'!
formato: codigo colunas: numeros
	"'#,##0.00' nas colunas 3 e 4: formato: '#,##0.00' colunas: #(3 4)"
	numeros do: [:c | formatos at: c put: (planilha estilo: codigo)]! !

!ImperiumAbaNova methodsFor: 'montar'!
sinal: coluna
	"condicional de sinal na coluna: negativo FFFFC7CE/FF9C0006, positivo FFC6EFCE/FF006100"
	sinais add: coluna! !

!ImperiumAbaNova methodsFor: 'private'!
ultimaLinha
	^linhas size + (cabecalho ifNil: [0] ifNotNil: [1])! !

!ImperiumAbaNova methodsFor: 'private'!
faixaDoFiltro
	^(cabecalho notNil and: [linhas notEmpty]) ifTrue: ['$A$1:$' , (ImperiumEndereco letra: cabecalho size) , '$' , self ultimaLinha printString] ifFalse: [nil]! !

!ImperiumAbaNova methodsFor: 'private'!
xml
	| l |
	^String streamContents: [:ws |
		ws nextPutAll: planilha cab; nextPutAll: '<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'.
		cabecalho ifNotNil: [ws nextPutAll: '<sheetViews><sheetView workbookViewId="0"><pane ySplit="1" topLeftCell="A2" activePane="bottomLeft" state="frozen"/><selection pane="bottomLeft"/></sheetView></sheetViews>'].
		larguras isEmpty ifFalse: [
			ws nextPutAll: '<cols>'.
			larguras withIndexDo: [:w :i | ws nextPutAll: '<col min="'; print: i; nextPutAll: '" max="'; print: i; nextPutAll: '" width="'; print: w; nextPutAll: '" customWidth="1"/>'].
			ws nextPutAll: '</cols>'].
		ws nextPutAll: '<sheetData>'.
		l := 0.
		cabecalho ifNotNil: [l := 1. self linha: l valores: cabecalho estilo: 1 em: ws].
		linhas do: [:v | l := l + 1. self linha: l valores: v estilo: nil em: ws].
		ws nextPutAll: '</sheetData>'.
		self faixaDoFiltro ifNotNil: [:f | ws nextPutAll: '<autoFilter ref="'; nextPutAll: (f copyWithout: $$); nextPutAll: '"/>'].
		linhas isEmpty ifFalse: [sinais do: [:c | | letra |
			letra := ImperiumEndereco letra: c.
			ws nextPutAll: '<conditionalFormatting sqref="'; nextPutAll: letra; print: (cabecalho ifNil: [1] ifNotNil: [2]); nextPut: $:; nextPutAll: letra; print: self ultimaLinha;
				nextPutAll: '"><cfRule type="cellIs" dxfId="0" priority="'; print: c * 2 - 1; nextPutAll: '" operator="lessThan"><formula>0</formula></cfRule><cfRule type="cellIs" dxfId="1" priority="'; print: c * 2;
				nextPutAll: '" operator="greaterThan"><formula>0</formula></cfRule></conditionalFormatting>']].
		ws nextPutAll: '</worksheet>']! !

!ImperiumAbaNova methodsFor: 'private'!
linha: n valores: valores estilo: fixo em: ws
	ws nextPutAll: '<row r="'; print: n; nextPutAll: '">'.
	valores withIndexDo: [:v :c | v ifNotNil: [ | e |
		e := fixo ifNil: [formatos at: c ifAbsent: [0]].
		(e = 0 and: [(v isKindOf: Date) or: [v isKindOf: DateAndTime]]) ifTrue: [
			e := planilha estilo: (((v isKindOf: Date) or: [v hour = 0 and: [v minute = 0 and: [v second = 0]]]) ifTrue: ['dd/mm/yyyy'] ifFalse: ['dd/mm/yyyy hh:mm'])].
		ws nextPutAll: '<c r="'; nextPutAll: (ImperiumEndereco linha: n coluna: c); nextPut: $".
		e = 0 ifFalse: [ws nextPutAll: ' s="'; print: e; nextPut: $"].
		self valor: v em: ws]].
	ws nextPutAll: '</row>'! !

!ImperiumAbaNova methodsFor: 'private'!
valor: v em: ws
	| t |
	v isNumber ifTrue: [
		"dinheiro exato (ImperiumDecimal, fração) vai como o Float mais perto"
		ws nextPutAll: '><v>'; nextPutAll: (v isInteger ifTrue: [v printString] ifFalse: [ImperiumEndereco inteiroOuRepr: v asFloat]); nextPutAll: '</v></c>'. ^self].
	(v isKindOf: Boolean) ifTrue: [ws nextPutAll: ' t="b"><v>'; nextPutAll: (v ifTrue: ['1'] ifFalse: ['0']); nextPutAll: '</v></c>'. ^self].
	(v isKindOf: ImperiumFormula) ifTrue: [ws nextPutAll: '><f>'; nextPutAll: (ImperiumXml protege: (v texto copyFrom: 2 to: v texto size)); nextPutAll: '</f></c>'. ^self].
	(v isKindOf: Date) ifTrue: [ws nextPutAll: '><v>'; print: (v - (Date year: 1899 month: 12 day: 30)) days; nextPutAll: '</v></c>'. ^self].
	(v isKindOf: DateAndTime) ifTrue: [
		ws nextPutAll: '><v>'; nextPutAll: (ImperiumEndereco inteiroOuRepr:
			(((Date year: v yearNumber month: v monthIndex day: v dayOfMonth) - (Date year: 1899 month: 12 day: 30)) days * 86400 + (v hour * 3600) + (v minute * 60) + v second) / 86400.0);
			nextPutAll: '</v></c>'. ^self].
	t := v asString.
	t size > 32767 ifTrue: [t := t copyFrom: 1 to: 32767].
	ws nextPutAll: ' t="inlineStr"><is><t xml:space="preserve">'; nextPutAll: (ImperiumXml protege: t); nextPutAll: '</t></is></c>'! !

!ImperiumAbaNova methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'aba '''; nextPutAll: nome; nextPutAll: ''' ('; print: linhas size; nextPutAll: ' linhas)'! !

!ImperiumRevisoes methodsFor: 'texto'!
gravarXlsx: umCaminho
	"Resumo, Totais, Alterações e Comentários, com o que o texto corta. Sem abrir o Excel."
	| p a num |
	ImperiumCaminho confereSaida: umCaminho entradas: {antes caminho. depois caminho}.
	num := '#,##0.00##;-#,##0.00##;0'.
	p := ImperiumPlanilhaNova new.
	(p aba: 'Resumo') cabecalho: #('Aba' 'Casamento' 'Linhas casadas' 'Incluídos' 'Excluídos' 'Renumerados' 'Edições' 'Recalculados' 'Totais alterados' 'Comentários' 'Links');
		linhas: self resumo linhas; larguras: #(34 22 14 11 11 13 10 13 15 13 8).
	a := p aba: 'Totais'.
	a cabecalho: {'Aba'. 'Item/rótulo'. 'Célula ' , rotuloA. 'Célula ' , rotuloB. 'Coluna'. 'Antes'. 'Depois'. 'Diferença'};
		linhas: (self totais collect: [:x | {x aba. x item isEmpty ifTrue: [x descricao] ifFalse: [x item]. x celulaA. x celulaB. x nomeDaColuna. x antes. x depois. x diferenca}]);
		larguras: #(26 40 12 12 34 18 18 18); formato: num colunas: #(6 7 8); sinal: 8.
	a := p aba: 'Alterações'.
	a cabecalho: {'Aba'. 'Item'. 'Descrição'. 'Célula ' , rotuloA. 'Célula ' , rotuloB. 'Col'. 'Cabeçalho'. 'Tipo'. 'Antes'. 'Depois'. 'Diferença'. 'Fórmula antes'. 'Fórmula depois'};
		larguras: #(22 10 45 11 11 6 28 18 18 18 16 40 40); formato: num colunas: #(9 10 11); sinal: 11.
	self diferencas do: [:d |
		{d edicoes. d recalculados. d totais} do: [:g | g do: [:x |
			a linha: {x aba. x item. x descricao. x celulaA. x celulaB. x coluna. x cabecalho. x tipo. x antes. x depois. x diferenca. x formulaA. x formulaB}]].
		d renumerados do: [:x | a linha: {d aba. x second. x last. x third. x fourth. ''. ''. 'item renumerado'. x first. x second. nil. ''. ''}].
		d descricoes do: [:x | a linha: {d aba. x first. x last. x second. x third. ''. ''. 'descrição alterada'. x fourth. x last. nil. ''. ''}].
		{d incluidos. d excluidos} do: [:g | g do: [:x |
			a linha: {x aba. x item. x descricao. x celulaA. x celulaB. ''. ''. x tipo. ''. x antes , x depois. nil. ''. ''}]]].
	a := p aba: 'Comentários'.
	a cabecalho: {'Aba'. 'Item'. 'Célula ' , rotuloA. 'Célula ' , rotuloB. 'Tipo'. 'Antes'. 'Depois'}; larguras: #(22 10 11 11 12 70 70).
	self diferencas do: [:d | {d comentarios. d links} do: [:g | g do: [:x | a linha: {x aba. x item. x celulaA. x celulaB. x tipo. x antes. x depois}]]].
	^p gravarEm: umCaminho! !
