"Teste da família Documento sem o Word: ler, preencher, montar e as guardas, sobre um .docx mínimo montado aqui. Antes: carrega.st.
 Uso: imperium.sh -bruto -max 0 -t 300 -f teste.st. Grava só em %LOCALAPPDATA%\imperium_trabalho\imperium_inc\W08\teste\<rodada>.
 Documentos próprios: as cópias que estiverem em ...\W08\varre (nunca o original) passam pela leitura completa."
| L base ok falha linhas teste igual lf d x y erro modelo hash docx |
lf := String lfString.
L := (ImperiumWin32 variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_inc\W08\'.
base := L , 'teste\' , ((DateAndTime now printString copyFrom: 1 to: 19) copyReplaceAll: ':' with: '-') , '\'.
ImperiumCaminho garantePasta: base.
ok := 0. falha := 0. linhas := OrderedCollection new.
teste := [:nome :bloco | | v |
	v := [bloco value] on: Error do: [:e | e return: 'erro: ' , e description].
	v == true ifTrue: [ok := ok + 1] ifFalse: [falha := falha + 1. linhas add: 'FALHA ' , nome , ': ' , (ImperiumNome curto: v asString em: 700)]].
igual := [:s :t | s = t ifTrue: [true] ifFalse: ['[' , s asString , '] x [' , t asString , ']']].
erro := [:bloco :trecho | [bloco value. 'não deu erro'] on: Error do: [:e | e return: ((e description includesSubString: trecho) ifTrue: [true] ifFalse: [e description])]].

"o .docx mínimo: dois parágrafos com chaves, um com negrito, uma tabela 2 x 2 e a seção"
docx := [:caminho | | w |
	w := 'xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"'.
	(ImperiumZipNovo new)
		add: '[Content_Types].xml' texto: '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/></Types>';
		add: '_rels/.rels' texto: '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/></Relationships>';
		add: 'word/document.xml' texto: '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><w:document ' , w , '><w:body>' ,
			'<w:p><w:r><w:t xml:space="preserve">Ofício nº {{numero}} de {{data}}</w:t></w:r></w:p>' ,
			'<w:p><w:r><w:t xml:space="preserve">Relatório do </w:t></w:r><w:r><w:rPr><w:b/></w:rPr><w:t>Projeto A</w:t></w:r><w:r><w:t xml:space="preserve">, Bloco A, Urgente</w:t></w:r></w:p>' ,
			'<w:tbl><w:tr><w:tc><w:p><w:r><w:t>Item</w:t></w:r></w:p></w:tc><w:tc><w:p><w:r><w:t>Valor</w:t></w:r></w:p></w:tc></w:tr>' ,
			'<w:tr><w:tc><w:p><w:r><w:t>1</w:t></w:r></w:p></w:tc><w:tc><w:p><w:r><w:t>10,00</w:t></w:r></w:p></w:tc></w:tr></w:tbl>' ,
			'<w:sectPr><w:pgSz w:w="11906" w:h="16838"/><w:pgMar w:top="1440" w:right="1440" w:bottom="1440" w:left="1440" w:header="708" w:footer="708" w:gutter="0"/></w:sectPr></w:body></w:document>';
		gravarEm: caminho].
modelo := base , 'modelo.docx'.
docx value: modelo.
hash := ImperiumHash arquivo: modelo.

"leitura"
teste value: 'texto: parágrafos e tabela' value: [
	x := (ImperiumDocx em: modelo) texto.
	((x includesSubString: 'Ofício nº {{numero}} de {{data}}') and: [(x includesSubString: 'Relatório do Projeto A') and: [x includesSubString: '10,00']]) or: [x]].
teste value: 'tabela como ImperiumTabela' value: [
	x := (ImperiumDocx em: modelo) tabela: 1.
	igual value: (x coluna: 'Valor') asArray printString value: #('10,00') printString].
teste value: 'procurar sem acento' value: [igual value: ((ImperiumDocx em: modelo) procurar: 'RELATORIO DO PROJETO') size value: 1].
teste value: 'campos do modelo: as chaves' value: [
	igual value: ((ImperiumDocx em: modelo) campos asArray collect: [:c | c tipo , ':' , c nome]) printString value: #('chave:numero' 'chave:data') printString].
teste value: 'arquivo que não é .docx' value: [
	(ImperiumArquivo em: base , 'nada.docx') gravar: 'isto não é um documento'.
	erro value: [ImperiumDocx em: base , 'nada.docx'] value: 'não é zip'].
teste value: 'linha de comando doc-texto = texto' value: [igual value: (ImperiumCaixa cx: {'doc-texto'. modelo}) value: (ImperiumDocx em: modelo) texto].

"preenchimento"
teste value: 'preenche as chaves e troca texto' value: [
	d := ImperiumDocxNovo de: modelo.
	x := d preenche: {'numero'->'001/2026'. 'data'->'29/12/2026'}.
	y := d troca: 'Bloco A' por: 'Bloco B'.
	d tabela: 1 linha: 2 coluna: 2 poe: '20,50'.
	d gravarEm: base , 'cheio.docx'.
	((x beginsWith: '2 campo(s) preenchido(s)') and: [y = 1]) or: [x , ' / ' , y printString]].
teste value: 'conteúdo preenchido' value: [
	x := (ImperiumDocx em: base , 'cheio.docx') texto.
	((x includesSubString: 'Ofício nº 001/2026 de 29/12/2026') and: [(x includesSubString: 'Bloco B') and: [(x includesSubString: '20,50') and: [(x includesSubString: '{{') not]]]) or: [x]].
teste value: 'chave que não existe no modelo é avisada' value: [
	x := (ImperiumDocxNovo de: modelo) preenche: {'numero'->'1'. 'data'->'2'. 'inexistente'->'x'}.
	(x includesSubString: 'não existe no modelo: inexistente') or: [x]].
teste value: 'tabela: repete a linha modelo' value: [
	d := ImperiumDocxNovo de: modelo.
	d tabela: 1 repete: 2 com: #(('1' '10,00') ('2' '20,50')).
	d gravarEm: base , 'repete.docx'.
	igual value: (((ImperiumDocx em: base , 'repete.docx') tabela: 1) coluna: 'Valor') asArray printString value: #('10,00' '20,50') printString].
teste value: 'linha de comando doc-preenche' value: [
	x := ImperiumCaixa cx: {'doc-preenche'. modelo. base , 'linha.docx'. '--campo'. 'numero=7=a'. '--troca'. 'Urgente=Comum'}.
	((x endsWith: '; 1 troca(s) de Urgente') and: [(ImperiumDocx em: base , 'linha.docx') texto beginsWith: 'Ofício nº 7=a de']) or: [x]].

"montagem"
teste value: 'peça montada: esvazia, margens, parágrafo e quadro' value: [
	d := ImperiumDocxNovo de: modelo.
	d esvazia; margensTimbre.
	(d par: '**1. OBJETO**') semRecuo; antes: 12; depois: 6.
	d par: 'Texto com **negrito**, *itálico* & <sinais> R$ 1.234,56 – fim.'.
	d legenda: 'Quadro 1'.
	d quadro: #('Item' 'Descrição' 'Valor (R$)') linhas: #(('1' 'Serviço **A**' '100,00') ('' 'Total' '100,00')) larguras: #(18 102.5 40) centro: #(1 3) total: true corpo: 9.
	d gravarEm: base , 'montada.docx'.
	x := ImperiumDocx em: base , 'montada.docx'.
	((x texto includesSubString: '1. OBJETO') and: [(x texto includesSubString: '{{') not and: [((x tabela: 1) coluna: 'Valor (R$)') asArray = #('100,00' '100,00')]]) or: [x texto]].
teste value: 'limpeza das propriedades' value: [
	d := ImperiumDocxNovo de: modelo. d propriedadesDe: 'Empresa Exemplo'; propriedade: 'titulo' poe: 'Ofício & anexo'; gravarEm: base , 'prop.docx'.
	x := (ImperiumDocx em: base , 'prop.docx') propriedades.
	igual value: {x at: 'autor'. x at: 'modificadoPor'. x at: 'comentarios'. x at: 'titulo'} printString value: {'Empresa Exemplo'. 'Empresa Exemplo'. ''. 'Ofício & anexo'} printString].

"guardas"
teste value: 'não grava por cima' value: [erro value: [(ImperiumDocxNovo de: modelo) gravarEm: base , 'cheio.docx'] value: 'já existe'].
teste value: 'não grava no próprio modelo' value: [erro value: [(ImperiumDocxNovo de: modelo) gravarEm: modelo] value: 'própria entrada'].
teste value: 'o modelo não mudou' value: [igual value: (ImperiumHash arquivo: modelo) value: hash].
teste value: 'célula que não existe' value: [erro value: [(ImperiumDocxNovo de: modelo) tabela: 1 linha: 9 coluna: 1 poe: 'x'] value: 'não tem a célula'].

"varredura larga, se a pasta existir"
(ImperiumCaminho existe: L , 'varre') ifTrue: [ | n bons |
	n := 0. bons := 0.
	(ImperiumListagem filhosDe: L , 'varre') do: [:i | n := n + 1.
		[(ImperiumDocx em: i caminho) textoCompleto; campos. bons := bons + 1] on: Error do: [:e | linhas add: i nome , ': ' , e description. e return: nil]].
	teste value: 'texto completo e campos de ' , n printString , ' documentos' value: [igual value: bons value: n]].
linhas add: 'OK ' , ok printString , ' / FALHA ' , falha printString.
ImperiumTexto junta: linhas
