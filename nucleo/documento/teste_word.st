"Teste do que passa pelo Word: PDF e campos, sobre um .docx mínimo montado aqui (o mesmo do teste.st).
 Antes: carrega.st, o com.lock na mão e a RAM abaixo do limite. Um Word por vez, próprio e invisível.
 Grava só em %LOCALAPPDATA%\imperium_trabalho\imperium_inc\W08\teste_word\<rodada>."
| L base ok falha linhas teste igual lf x y d h antes docx modelo |
lf := String lfString.
L := (ImperiumWin32 variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_inc\W08\'.
base := L , 'teste_word\' , ((DateAndTime now printString copyFrom: 1 to: 19) copyReplaceAll: ':' with: '-') , '\'.
ImperiumCaminho garantePasta: base.
antes := ImperiumCom pidsDe: 'WINWORD.EXE'.
ok := 0. falha := 0. linhas := OrderedCollection new.
teste := [:nome :bloco | | v |
	v := [bloco value] on: Error do: [:e | e return: 'erro: ' , e description].
	v == true ifTrue: [ok := ok + 1] ifFalse: [falha := falha + 1. linhas add: 'FALHA ' , nome , ': ' , (ImperiumNome curto: v asString em: 900)]].
igual := [:s :t | s = t ifTrue: [true] ifFalse: ['[' , s asString , '] x [' , t asString , ']']].
docx := [:caminho | | w |
	w := 'xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"'.
	(ImperiumZipNovo new)
		add: '[Content_Types].xml' texto: '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/></Types>';
		add: '_rels/.rels' texto: '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/></Relationships>';
		add: 'word/document.xml' texto: '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><w:document ' , w , '><w:body>' ,
			'<w:p><w:r><w:t xml:space="preserve">Ofício nº {{numero}} de {{data}}</w:t></w:r></w:p>' ,
			'<w:p><w:r><w:t xml:space="preserve">Relatório do </w:t></w:r><w:r><w:rPr><w:b/></w:rPr><w:t>Projeto A</w:t></w:r></w:p>' ,
			'<w:tbl><w:tr><w:tc><w:p><w:r><w:t>Item</w:t></w:r></w:p></w:tc><w:tc><w:p><w:r><w:t>Valor</w:t></w:r></w:p></w:tc></w:tr>' ,
			'<w:tr><w:tc><w:p><w:r><w:t>1</w:t></w:r></w:p></w:tc><w:tc><w:p><w:r><w:t>10,00</w:t></w:r></w:p></w:tc></w:tr></w:tbl>' ,
			'<w:sectPr><w:pgSz w:w="11906" w:h="16838"/><w:pgMar w:top="1440" w:right="1440" w:bottom="1440" w:left="1440" w:header="708" w:footer="708" w:gutter="0"/></w:sectPr></w:body></w:document>';
		gravarEm: caminho].
modelo := base , 'modelo.docx'.
docx value: modelo.
d := ImperiumDocxNovo de: modelo.
d preenche: {'numero'->'001/2026'. 'data'->'29/12/2026'}.
d tabela: 1 repete: 2 com: #(('1' '10,00') ('2' '20,50')).
d legenda: 'Quadro 1'; quadro: #('Item' 'Valor (R$)') linhas: #(('**a**' '1,00') ('Total' '1,00')) larguras: #(60 40) centro: #(2) total: true corpo: 9.
d gravarEm: base , 'pronto.docx'.
h := ImperiumHash arquivo: base , 'pronto.docx'.

teste value: 'peça montada e preenchida por aqui abre no Word e vira PDF' value: [
	x := (ImperiumDocPdf de: base , 'pronto.docx') atualizaCampos; para: base , 'pronto.pdf'; roda.
	y := (ImperiumProcesso programa: (ImperiumCaminho executavel: 'pdftotext') argumentos: {'-enc'. 'UTF-8'. '-layout'. base , 'pronto.pdf'. '-'}) executa saida.
	((x endsWith: '(1 páginas)') and: [#('001/2026 de 29/12/2026' 'Projeto A' '20,50' 'Total') allSatisfy: [:t | y includesSubString: t]]) or: [x , y]].
teste value: 'o PDF que existe não é substituído; o .docx não muda' value: [
	x := (ImperiumDocPdf de: base , 'pronto.docx') roda.
	((x includesSubString: 'já existe; gravando em') and: [(ImperiumCaminho existe: base , 'pronto (2).pdf') and: [(ImperiumHash arquivo: base , 'pronto.docx') = h]]) or: [x]].
teste value: 'semPropriedades e para: geram o PDF pedido' value: [
	x := (ImperiumDocPdf de: base , 'pronto.docx') semPropriedades; para: base , 'pronto3.pdf'; roda.
	(ImperiumCaminho existe: base , 'pronto3.pdf') or: [x]].
teste value: 'erro no meio fecha o Word e não deixa PDF' value: [
	(ImperiumArquivo em: base , 'ruim.docx') gravar: 'isto não é um documento'.
	x := [(ImperiumDocPdf de: base , 'ruim.docx') roda] on: Error do: [:e | e return: 'erro ' , e description].
	((x beginsWith: 'erro') and: [(ImperiumCaminho existe: base , 'ruim.pdf') not]) or: [x]].
teste value: 'nenhum Word nem pasta temporária sobrando' value: [
	igual value: {(ImperiumCom pidsDe: 'WINWORD.EXE') asArray. (ImperiumListagem filhosDe: (ImperiumCaminho tmp: 'imperium_docpdf')) size} printString value: {antes asArray. 0} printString].
linhas add: base.
linhas add: 'OK ' , ok printString , ' / FALHA ' , falha printString.
ImperiumTexto junta: linhas
