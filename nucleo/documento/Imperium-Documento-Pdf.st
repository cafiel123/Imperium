'Imperium-Documento-Pdf: PDF e campos pelo Word em instância própria e invisível (ImperiumWordProprio, ImperiumDocPdf) e os comandos doc-texto, doc-campos, doc-preenche e docx2pdf do ImperiumCaixa cx: (ImperiumDocCx). 27/12/2026.'!

Object subclass: #ImperiumWordProprio
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Documento'!

Object subclass: #ImperiumDocPdf
	instanceVariableNames: 'arquivos pasta destino campos gravaCampos marcadores porCima propriedades avisos folhas'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Documento'!

Object subclass: #ImperiumDocCx
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Documento'!

!ImperiumWordProprio commentStamp: 'W08 27/Dec/2026' prior: 0!
Word em instância própria e invisível, que sempre fecha sem salvar: ImperiumWordProprio com: [:wd | ...]. O bloco recebe a ImperiumPrograma. Fila do COM e RAM são de quem chama. Nunca o Word que o usuário abriu.!

!ImperiumDocPdf commentStamp: 'W08 27/Dec/2026' prior: 0!
PDF pelo Word: (ImperiumDocPdf de: 'C:\x\oficio.docx') roda. de: aceita um caminho, uma lista ou curinga no nome. em: pasta, para: 'C:\x\nome.pdf' (um arquivo), atualizaCampos (sumário e campos, só no PDF), gravaCampos (também no .docx), marcadores (dos títulos), semPropriedades (sem título e autor), porCima (senão 'nome (2).pdf'). O Word abre uma cópia fora do Drive: o original não é aberto nem travado. Answer o texto, uma linha por PDF, com as páginas.!

!ImperiumDocCx commentStamp: 'W08 27/Dec/2026' prior: 0!
Linha de comando da família: doc-texto (o do cx.py), doc-campos, doc-preenche e docx2pdf (os quatro .ps1). registra põe os comandos no ImperiumCaixa cx:.!

!ImperiumWordProprio class methodsFor: 'usar'!
com: umBloco
	"Answer o que o bloco devolver; a instância fecha sem salvar em qualquer caso, inclusive o modelo Normal"
	| wd |
	wd := ImperiumPrograma abrir: 'Word.Application'.
	"nada além de invisível e sem alertas: AutomationSecurity 3 trava a exportação (suplemento do Acrobat) e ScreenUpdating falso tira do PDF as bordas do cabeçalho e do rodapé"
	^[umBloco value: wd]
		ensure: [
			[(wd ler: 'NormalTemplate') gravar: 'Saved' valor: true] on: Error do: [:e | nil].
			wd fechar]! !

!ImperiumDocPdf class methodsFor: 'criar'!
de: umOuVarios
	^self new setArquivos: (umOuVarios isString ifTrue: [{umOuVarios}] ifFalse: [umOuVarios asArray])! !

!ImperiumDocPdf methodsFor: 'private'!
setArquivos: lista
	| l |
	l := OrderedCollection new.
	lista do: [:c |
		((c includes: $*) or: [c includes: $?])
			ifTrue: [(ImperiumListagem filhosDe: (ImperiumCaminho pastaDe: c)) do: [:i |
				(i ehPasta not and: [ImperiumNome casa: i nome com: (ImperiumCaminho nome: c)]) ifTrue: [l add: i caminho]]]
			ifFalse: [
				(ImperiumCaminho existe: c) ifFalse: [^ImperiumErro signal: 'o arquivo não existe: ' , c].
				l add: (ImperiumCaminho absoluto: c)]].
	arquivos := (l reject: [:c | (ImperiumCaminho nome: c) beginsWith: '~$']) asArray.
	arquivos isEmpty ifTrue: [^ImperiumErro signal: 'nenhum arquivo encontrado em: ' , lista first].
	campos := false. gravaCampos := false. marcadores := false. porCima := false. propriedades := true! !

!ImperiumDocPdf methodsFor: 'opcoes'!
em: umaPasta
	pasta := umaPasta! !

!ImperiumDocPdf methodsFor: 'opcoes'!
para: umPdf
	arquivos size = 1 ifFalse: [^ImperiumErro signal: 'para: serve a um documento só; com vários, em: pasta'].
	destino := umPdf! !

!ImperiumDocPdf methodsFor: 'opcoes'!
atualizaCampos
	"sumário, números de página e demais campos do corpo; o .docx não muda"
	campos := true! !

!ImperiumDocPdf methodsFor: 'opcoes'!
gravaCampos
	"atualiza e grava também no .docx (o editável sai com o sumário preenchido), por cima, com autor e último a gravar como estavam"
	campos := true. gravaCampos := true! !

!ImperiumDocPdf methodsFor: 'opcoes'!
marcadores
	"marcadores do PDF a partir dos títulos"
	marcadores := true! !

!ImperiumDocPdf methodsFor: 'opcoes'!
semPropriedades
	"o PDF sai sem título nem autor (padrão: os do .docx)"
	propriedades := false! !

!ImperiumDocPdf methodsFor: 'opcoes'!
porCima
	porCima := true! !

!ImperiumDocPdf methodsFor: 'consultar'!
folhas
	"páginas de cada documento, depois de roda"
	^folhas! !

!ImperiumDocPdf methodsFor: 'consultar'!
arquivos
	^arquivos! !

!ImperiumDocPdf methodsFor: 'private'!
pdfDe: c
	"o caminho do PDF e o aviso, se já existe"
	| p livre |
	p := destino
		ifNotNil: [ImperiumCaminho absoluto: destino]
		ifNil: [ImperiumCaminho junta: (pasta ifNil: [ImperiumCaminho pastaDe: c] ifNotNil: [ImperiumCaminho absoluto: pasta]) com: (ImperiumCaminho nome: (ImperiumCaminho semExtensao: c)) , '.pdf'].
	(porCima or: [(ImperiumCaminho existe: p) not]) ifTrue: [^p].
	livre := ImperiumCaminho livre: p.
	avisos add: 'aviso: ''' , p , ''' já existe; gravando em ''' , livre , ''' (porCima para substituir)'.
	^livre! !

!ImperiumDocPdf methodsFor: 'rodar'!
roda
	"Uma linha por PDF. Os documentos vão um de cada vez, na mesma instância do Word"
	| tmp feitos |
	avisos := OrderedCollection new. folhas := OrderedCollection new. feitos := OrderedCollection new.
	tmp := ImperiumCaminho junta: (ImperiumCaminho tmp: 'imperium_docpdf') com: 'p' , Time millisecondClockValue printString , '_' , (1000 atRandom) printString.
	ImperiumCaminho garantePasta: tmp.
	[ImperiumWordProprio com: [:wd | arquivos withIndexDo: [:c :i | | d copia pdf |
		pdf := self pdfDe: c.
		d := ImperiumCaminho garantePasta: (ImperiumCaminho junta: tmp com: i printString).
		"mesmo nome: o campo FILENAME sai certo"
		copia := ImperiumCaminho junta: d com: (ImperiumCaminho nome: c).
		ImperiumCaixa publica: c em: copia.
		folhas add: (self exporta: copia para: (ImperiumCaminho junta: d com: 'saida.pdf') no: wd).
		ImperiumCaixa publica: (ImperiumCaminho junta: d com: 'saida.pdf') em: pdf porCima: porCima.
		gravaCampos ifTrue: [self devolve: copia para: c em: d].
		feitos add: 'PDF gerado: ' , pdf , ' (' , folhas last printString , ' páginas)']]]
			ensure: [[(ImperiumCaminho existe: tmp) ifTrue: [tmp asDirectoryEntry recursiveDelete]] on: Error do: [:e | nil]].
	^ImperiumTexto junta: avisos , feitos! !

!ImperiumDocPdf methodsFor: 'private'!
exporta: docx para: pdf no: wd
	"answer as páginas"
	| doc n |
	"arquivo, sem perguntar conversão, só leitura, fora dos recentes do usuário"
	doc := (wd ler: 'Documents') chamar: 'Open' com: {docx. false. gravaCampos not. false}.
	campos ifTrue: [ | indices |
		indices := (doc ler: 'TablesOfContents') itens.
		gravaCampos ifTrue: [indices do: [:t | t chamar: 'Update']].
		self atualiza: doc.
		indices do: [:t | t chamar: 'Update'; chamar: 'UpdatePageNumbers'].
		doc chamar: 'Repaginate'].
	gravaCampos ifTrue: [doc chamar: 'Save'].
	"17 = PDF; 0 impressão; 0 documento todo; 0 só o conteúdo; propriedades; marcadores dos títulos; estrutura; PDF/A não"
	doc chamar: 'ExportAsFixedFormat' com: {pdf. 17. false. 0. 0. 1. 1. 0. propriedades. true. marcadores ifTrue: [1] ifFalse: [0]. true. true. false}.
	n := doc chamar: 'ComputeStatistics' com: #(2).
	doc chamar: 'Close' com: #(0).
	^n! !

!ImperiumDocPdf methodsFor: 'private'!
atualiza: doc
	"Campo de formulário fica de fora: a atualização apagaria o que foi digitado nele"
	| cs |
	cs := doc ler: 'Fields'.
	((doc ler: 'FormFields') ler: 'Count') = 0 ifTrue: [^cs chamar: 'Update'].
	"70 texto, 71 caixa de seleção, 83 lista"
	cs itens do: [:f | (#(70 71 83) includes: (f ler: 'Type')) ifFalse: [f chamar: 'Update']]! !

!ImperiumDocPdf methodsFor: 'private'!
devolve: copia para: original em: d
	"o Word grava o nome do usuário do Windows como último a gravar: volta o que estava"
	| antes novo saida |
	saida := copia.
	(ImperiumCaminho extensao: original) = '.docx' ifTrue: [
		antes := (ImperiumDocx em: original) propriedades.
		novo := ImperiumDocxNovo de: copia.
		#('autor' 'modificadoPor') do: [:p | novo propriedade: p poe: (antes at: p)].
		saida := novo gravarEm: (ImperiumCaminho junta: d com: 'gravado.docx')].
	ImperiumCaixa publica: saida em: original porCima: true! !

!ImperiumDocPdf methodsFor: 'printing'!
printOn: aStream
	arquivos ifNil: [^super printOn: aStream].
	aStream nextPutAll: 'ImperiumDocPdf '; print: arquivos size; nextPutAll: ' documento(s)'; nextPutAll: (campos ifTrue: [', campos atualizados'] ifFalse: ['']); nextPutAll: (gravaCampos ifTrue: [' e gravados'] ifFalse: [''])! !

!ImperiumDocCx class methodsFor: 'registrar'!
registra
	ImperiumCaixa
		registra: 'doc-texto' bloco: [:a | self texto: a];
		registra: 'doc-campos' bloco: [:a | self campos: a];
		registra: 'doc-preenche' bloco: [:a | self preenche: a];
		registra: 'docx2pdf' bloco: [:a | self pdf: a]! !

!ImperiumDocCx class methodsFor: 'private'!
opcoes: args aceitas: pares uso: uso
	| r |
	r := ImperiumCaixa opcoes: args aceitas: pares.
	r first isEmpty ifTrue: [^ImperiumErro signal: 'uso: ' , uso].
	^r! !

!ImperiumDocCx class methodsFor: 'comandos'!
texto: args
	"doc-texto ARQ.docx [--tudo]"
	| r d |
	r := self opcoes: args aceitas: #(('--tudo' liga)) uso: 'doc-texto ARQ.docx [--tudo]'.
	d := ImperiumDocx em: r first first.
	^(r second includesKey: '--tudo') ifTrue: [d textoCompleto] ifFalse: [d texto]! !

!ImperiumDocCx class methodsFor: 'comandos'!
campos: args
	"doc-campos ARQ.docx"
	^(ImperiumDocx em: (self opcoes: args aceitas: #() uso: 'doc-campos ARQ.docx') first first) tabelaDeCampos texto: 200! !

!ImperiumDocCx class methodsFor: 'comandos'!
preenche: args
	"doc-preenche MODELO.docx SAIDA.docx --campo nome=valor [--campo ...] [--troca antigo=novo ...]"
	| uso r d par t |
	uso := 'doc-preenche MODELO.docx SAIDA.docx --campo nome=valor [--troca antigo=novo]'.
	r := self opcoes: args aceitas: #(('--campo' lista) ('--troca' lista)) uso: uso.
	r first size = 2 ifFalse: [^ImperiumErro signal: 'uso: ' , uso].
	par := [:x | (x includes: $=) ifFalse: [^ImperiumErro signal: 'falta o = em ' , x]. (x copyUpTo: $=) -> (x copyAfter: $=)].
	d := ImperiumDocxNovo de: r first first.
	t := d preenche: ((r second at: '--campo' ifAbsent: [#()]) collect: par).
	(r second at: '--troca' ifAbsent: [#()]) do: [:x | | a | a := par value: x. t := t , '; ' , (d troca: a key por: a value) printString , ' troca(s) de ' , a key].
	^(d gravarEm: r first second) , ': ' , t! !

!ImperiumDocCx class methodsFor: 'comandos'!
pdf: args
	"docx2pdf ARQ... [--saida PASTA] [--pdf ARQ.pdf] [--campos] [--grava-campos] [--marcadores] [--sem-propriedades] [--por-cima]"
	| r o p |
	r := self opcoes: args aceitas: #(('--saida' texto) ('--pdf' texto) ('--campos' liga) ('--grava-campos' liga) ('--marcadores' liga) ('--sem-propriedades' liga) ('--por-cima' liga))
		uso: 'docx2pdf ARQ... [--saida PASTA] [--pdf ARQ.pdf] [--campos] [--grava-campos] [--marcadores] [--sem-propriedades] [--por-cima]'.
	o := r second.
	p := ImperiumDocPdf de: r first.
	(o includesKey: '--saida') ifTrue: [p em: (o at: '--saida')].
	(o includesKey: '--pdf') ifTrue: [p para: (o at: '--pdf')].
	(o includesKey: '--campos') ifTrue: [p atualizaCampos].
	(o includesKey: '--grava-campos') ifTrue: [p gravaCampos].
	(o includesKey: '--marcadores') ifTrue: [p marcadores].
	(o includesKey: '--sem-propriedades') ifTrue: [p semPropriedades].
	(o includesKey: '--por-cima') ifTrue: [p porCima].
	^p roda! !
