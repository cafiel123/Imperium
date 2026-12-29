'Imperium-Cascata-Apoio: o que a cascata usa por baixo: expressão regular pequena (ImperiumCascataRegex), curinga de caminho inteiro (ImperiumCuringa) e leitura de arquivo para conferência (ImperiumCascataConteudo). Requer nucleo\caixa, nucleo\fila (ImperiumEstado) e o pacote Compression. 27/12/2026.'!

Object subclass: #ImperiumCascataRegex
	instanceVariableNames: 'padrao pos grupos total raiz texto'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cascata'!

Object subclass: #ImperiumCuringa
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cascata'!

Object subclass: #ImperiumCascataConteudo
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cascata'!

Object subclass: #ImperiumSumidouro
	instanceVariableNames: 'crc saida dentro vazia'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cascata'!

!ImperiumSumidouro commentStamp: 'W25 27/Dec/2026' prior: 0!
Recebe em pedaços os bytes de uma parte de pacote e guarda só o CRC e, com semMarcasEm:, o texto fora das marcas XML. Assim uma aba de centenas de MB não precisa caber na memória.!

!ImperiumCascataRegex commentStamp: 'W25 27/Dec/2026' prior: 0!
Expressão regular pequena, sem diferença de caixa, com a escrita do Python: literais . [a-z] [^x] \d \w \s \b ^ $ ( ) (?: ) | * + ? {m,n} e as formas com ? no fim (o menor trecho). (ImperiumCascataRegex com: 'REV ?(\d+)') grupos: 'Projeto A REV04.xlsx' -> #('04'); nil se não casar. O que não conhece vira ImperiumErro.!

!ImperiumCuringa commentStamp: 'W25 27/Dec/2026' prior: 0!
Curinga em qualquer parte do caminho, como o glob do Python (lado da classe): ImperiumCuringa caminhos: 'C:\exemplo\*\RELAT*.pdf'. tem: diz se o caminho tem * ? ou [.!

!ImperiumCascataConteudo commentStamp: 'W25 27/Dec/2026' prior: 0!
Leitura de arquivo para conferência (lado da classe): texto: (PDF, .docx, .xlsx, .pptx ou texto), abre: (true, ou ImperiumErro), paginas: (PDF). O pacote do Office é lido aqui, com o CRC de cada parte conferido. PDF é a ilha: texto e contagem de páginas pelo PyMuPDF, o mesmo do script antigo.!

!ImperiumCascataRegex class methodsFor: 'criar'!
com: umPadrao
	^self new setPadrao: umPadrao! !

!ImperiumCascataRegex methodsFor: 'initialization'!
setPadrao: p
	padrao := p. pos := 1. total := 0.
	raiz := self alternativas.
	pos <= padrao size ifTrue: [self falha: 'parêntese sobrando']! !

!ImperiumCascataRegex methodsFor: 'private'!
falha: motivo
	^ImperiumErro signal: 'expressão regular: ' , motivo , ' em ' , padrao! !

!ImperiumCascataRegex methodsFor: 'leitura do padrao'!
olha
	^pos <= padrao size ifTrue: [padrao at: pos] ifFalse: [nil]! !

!ImperiumCascataRegex methodsFor: 'leitura do padrao'!
alternativas
	| l |
	l := OrderedCollection with: self sequencia.
	[self olha = $|] whileTrue: [pos := pos + 1. l add: self sequencia].
	^l size = 1 ifTrue: [l first] ifFalse: [{#ou. l asArray}]! !

!ImperiumCascataRegex methodsFor: 'leitura do padrao'!
sequencia
	| l |
	l := OrderedCollection new.
	[self olha isNil or: [self olha = $| or: [self olha = $)]]] whileFalse: [l add: (self repeticaoDe: self atomo)].
	^{#seq. l asArray}! !

!ImperiumCascataRegex methodsFor: 'leitura do padrao'!
repeticaoDe: atomo
	| c min max preguicosa |
	c := self olha.
	c = $* ifTrue: [min := 0. max := nil. pos := pos + 1] ifFalse: [
	c = $+ ifTrue: [min := 1. max := nil. pos := pos + 1] ifFalse: [
	c = $? ifTrue: [min := 0. max := 1. pos := pos + 1] ifFalse: [ | f partes |
		c = ${ ifFalse: [^atomo].
		f := padrao indexOf: $} startingAt: pos ifAbsent: [self falha: 'chave sem fechar'].
		partes := (padrao copyFrom: pos + 1 to: f - 1).
		(partes notEmpty and: [partes allSatisfy: [:x | '0123456789,' includes: x]]) ifFalse: [self falha: 'chave não suportada'].
		(partes includes: $,)
			ifFalse: [min := max := partes asNumber]
			ifTrue: [ | i |
				i := partes indexOf: $,.
				min := i = 1 ifTrue: [0] ifFalse: [(partes copyFrom: 1 to: i - 1) asNumber].
				max := i = partes size ifTrue: [nil] ifFalse: [(partes copyFrom: i + 1 to: partes size) asNumber]].
		pos := f + 1]]].
	preguicosa := self olha = $?.
	preguicosa ifTrue: [pos := pos + 1].
	(self olha notNil and: ['*+' includes: self olha]) ifTrue: [self falha: 'repetição dupla'].
	^{#vezes. atomo. min. max. preguicosa}! !

!ImperiumCascataRegex methodsFor: 'leitura do padrao'!
atomo
	| c n r |
	c := self olha.
	pos := pos + 1.
	c = $( ifTrue: [
		n := nil.
		(self olha = $?)
			ifTrue: [
				((padrao copyFrom: pos to: (pos + 1 min: padrao size)) = '?:') ifFalse: [self falha: 'grupo (?...) não suportado'].
				pos := pos + 2]
			ifFalse: [n := total := total + 1].
		r := self alternativas.
		self olha = $) ifFalse: [self falha: 'parêntese sem fechar'].
		pos := pos + 1.
		^n isNil ifTrue: [r] ifFalse: [{#grupo. n. r}]].
	c = $[ ifTrue: [^self classe].
	c = $. ifTrue: [^{#letra. [:x | x ~= 10]}].
	c = $^ ifTrue: [^#(inicio)].
	c = $$ ifTrue: [^#(fim)].
	(c = $\ and: [self olha = $b]) ifTrue: [pos := pos + 1. ^#(borda)].
	c = $\ ifTrue: [^{#letra. self escape}].
	('*+?' includes: c) ifTrue: [self falha: 'repetição sem nada antes'].
	^{#letra. self igualA: c codePoint}! !

!ImperiumCascataRegex methodsFor: 'leitura do padrao'!
escape
	"depois da barra: \d \D \w \W \s \S ou o próprio sinal"
	| c b |
	c := self olha ifNil: [self falha: 'barra no fim'].
	pos := pos + 1.
	b := (c = $d or: [c = $D]) ifTrue: [[:x | x between: 48 and: 57]] ifFalse: [
		(c = $w or: [c = $W]) ifTrue: [[:x | self palavra: x]] ifFalse: [
		(c = $s or: [c = $S]) ifTrue: [[:x | (x between: 9 and: 13) or: [x = 32 or: [x = 160]]]] ifFalse: [nil]]].
	b ifNotNil: [^('DWS' includes: c) ifTrue: [[:x | (b value: x) not]] ifFalse: [b]].
	c = $t ifTrue: [^self igualA: 9].
	c = $n ifTrue: [^self igualA: 10].
	(c isLetter or: [c isDigit]) ifTrue: [self falha: 'escape \' , (String with: c) , ' não suportado'].
	^self igualA: c codePoint! !

!ImperiumCascataRegex methodsFor: 'private'!
palavra: x
	^x = 95 or: [(x between: 48 and: 57) or: [(Character codePoint: x) isLetter]]! !

!ImperiumCascataRegex methodsFor: 'private'!
igualA: n
	^[:x | x = n]! !

!ImperiumCascataRegex methodsFor: 'leitura do padrao'!
classe
	| nega testes c b |
	nega := self olha = $^.
	nega ifTrue: [pos := pos + 1].
	testes := OrderedCollection new.
	[(c := self olha) isNil ifTrue: [self falha: 'colchete sem fechar'].
	 c = $] and: [testes notEmpty]] whileFalse: [
		pos := pos + 1.
		(c = $\ and: ['dDwWsS' includes: (self olha ifNil: [$ ])])
			ifTrue: [testes add: self escape]
			ifFalse: [
				c = $\ ifTrue: [c := self olha. pos := pos + 1].
				((self olha = $-) and: [pos < padrao size and: [(padrao at: pos + 1) ~= $]]])
					ifTrue: [
						b := padrao at: pos + 1.
						b = $\ ifTrue: [self falha: 'intervalo com escape não suportado'].
						pos := pos + 2.
						testes add: (self de: c codePoint a: b codePoint)]
					ifFalse: [testes add: (self igualA: c codePoint)]]].
	pos := pos + 1.
	^{nega ifTrue: [#naoLetra] ifFalse: [#letra]. [:x | testes anySatisfy: [:t | t value: x]]}! !

!ImperiumCascataRegex methodsFor: 'private'!
de: a a: b
	^[:x | x between: a and: b]! !

!ImperiumCascataRegex methodsFor: 'procurar'!
grupos: umTexto
	"Array com o texto de cada grupo (nil para o que não entrou) do primeiro trecho que casa; nil se nenhum"
	texto := umTexto.
	1 to: texto size + 1 do: [:i |
		grupos := Array new: total.
		(self no: raiz em: i cont: [:j | true]) ifTrue: [
			^grupos collect: [:g | g ifNotNil: [texto copyFrom: g first to: g second - 1]]]].
	^nil! !

!ImperiumCascataRegex methodsFor: 'procurar'!
casa: umTexto
	^(self grupos: umTexto) notNil! !

!ImperiumCascataRegex methodsFor: 'private'!
letra: i serve: bloco
	"sem diferença de caixa: a letra, a minúscula ou a maiúscula dela"
	| c |
	c := texto at: i.
	^(bloco value: c codePoint) or: [(bloco value: c asLowercase codePoint) or: [bloco value: c asUppercase codePoint]]! !

!ImperiumCascataRegex methodsFor: 'private'!
no: n em: i cont: k
	| t antes |
	t := n first.
	t == #seq ifTrue: [^self lista: n second de: 1 em: i cont: k].
	t == #letra ifTrue: [^i <= texto size and: [(self letra: i serve: n second) and: [k value: i + 1]]].
	t == #naoLetra ifTrue: [^i <= texto size and: [(self letra: i serve: n second) not and: [k value: i + 1]]].
	t == #vezes ifTrue: [^self vezes: n ja: 0 em: i cont: k].
	t == #ou ifTrue: [^n second anySatisfy: [:x | self no: x em: i cont: k]].
	t == #inicio ifTrue: [^i = 1 and: [k value: i]].
	t == #fim ifTrue: [^(i = (texto size + 1) or: [i = texto size and: [(texto at: i) codePoint = 10]]) and: [k value: i]].
	t == #borda ifTrue: [
		^((i > 1 and: [self palavra: (texto at: i - 1) codePoint]) ~= (i <= texto size and: [self palavra: (texto at: i) codePoint])) and: [k value: i]].
	"grupo"
	antes := grupos at: n second.
	(self no: n third em: i cont: [:j | | dentro |
		dentro := grupos at: n second.
		grupos at: n second put: {i. j}.
		(k value: j) or: [grupos at: n second put: dentro. false]]) ifTrue: [^true].
	grupos at: n second put: antes.
	^false! !

!ImperiumCascataRegex methodsFor: 'private'!
lista: nos de: k em: i cont: cont
	k > nos size ifTrue: [^cont value: i].
	^self no: (nos at: k) em: i cont: [:j | self lista: nos de: k + 1 em: j cont: cont]! !

!ImperiumCascataRegex methodsFor: 'private'!
vezes: n ja: q em: i cont: k
	"n = {#vezes. nó. mínimo. máximo. menor trecho primeiro}"
	| mais |
	mais := [((n at: 4) isNil or: [q < (n at: 4)]) and: [
		self no: n second em: i cont: [:j | (j > i or: [q < n third]) ifTrue: [self vezes: n ja: q + 1 em: j cont: k] ifFalse: [k value: j]]]].
	q < n third ifTrue: [^mais value].
	^(n at: 5) ifTrue: [(k value: i) or: mais] ifFalse: [mais value or: [k value: i]]! !

!ImperiumCuringa class methodsFor: 'procurar'!
tem: umCaminho
	^umCaminho anySatisfy: [:c | c = $* or: [c = $? or: [c = $[]]]! !

!ImperiumCuringa class methodsFor: 'procurar'!
caminhos: umCaminho
	"Array de caminhos, na ordem do Windows; nome que começa por ponto só entra se o padrão começar por ponto; ** vale como *"
	| pasta nome pastas achados |
	(self tem: umCaminho) ifFalse: [^(ImperiumCaminho existe: umCaminho) ifTrue: [{umCaminho}] ifFalse: [#()]].
	pasta := ImperiumCaminho pastaDe: umCaminho.
	nome := ImperiumCaminho nome: umCaminho.
	pastas := (self tem: pasta) ifTrue: [self caminhos: pasta] ifFalse: [{pasta}].
	achados := OrderedCollection new.
	pastas do: [:p |
		(self tem: nome)
			ifFalse: [
				(nome isEmpty ifTrue: [ImperiumCaminho ehPasta: p] ifFalse: [ImperiumCaminho existe: (ImperiumCaminho junta: p com: nome)])
					ifTrue: [achados add: (ImperiumCaminho junta: p com: nome)]]
			ifTrue: [
				(ImperiumCaminho ehPasta: p) ifTrue: [
					((ImperiumListagem filhosDe: p) ifNil: [#()]) do: [:i |
						(((nome beginsWith: '.') or: [(i nome beginsWith: '.') not]) and: [ImperiumNome casa: i nome com: nome])
							ifTrue: [achados add: (ImperiumCaminho junta: p com: i nome)]]]]].
	^achados asArray! !

!ImperiumCascataConteudo class methodsFor: 'zip'!
comZip: umCaminho do: umBloco
	| z |
	(ImperiumCaminho existe: umCaminho) ifFalse: [^ImperiumErro signal: 'o arquivo não existe: ' , umCaminho].
	z := ZipArchive new.
	^[[z readFrom: umCaminho] on: Error do: [:e | ImperiumErro signal: 'não é um pacote zip válido (' , (ImperiumNome curto: e description em: 100) , ')'].
	  z members isEmpty ifTrue: [ImperiumErro signal: 'não é um pacote zip válido (sem partes)'].
	  umBloco value: z] ensure: [z close]! !

!ImperiumCascataConteudo class methodsFor: 'zip'!
passa: membro para: umSumidouro
	"Descompacta uma parte em pedaços, com o CRC conferido"
	[membro rewindData; extractTo: umSumidouro] on: Error do: [:e |
		^ImperiumErro signal: 'parte estragada: ' , membro fileName , ' (' , (ImperiumNome curto: e description em: 80) , ')'].
	umSumidouro crc = membro crc32 ifFalse: [^ImperiumErro signal: 'parte estragada: ' , membro fileName , ' (CRC diferente)']! !

!ImperiumCascataConteudo class methodsFor: 'conferir'!
abre: umCaminho
	"true ou false; o que não dá para ler é ImperiumErro. Office: pacote íntegro com [Content_Types].xml; PDF: começo e fim; .json: leitura; o resto: texto em UTF-8"
	| ext b |
	ext := ImperiumCaminho extensao: umCaminho.
	(#('.xlsx' '.docx' '.pptx' '.xlsm') includes: ext) ifTrue: [
		^self comZip: umCaminho do: [:z |
			(z memberNamed: '[Content_Types].xml') notNil and: [
				z members do: [:m | self passa: m para: ImperiumSumidouro new].
				true]]].
	(ImperiumCaminho existe: umCaminho) ifFalse: [^ImperiumErro signal: 'o arquivo não existe: ' , umCaminho].
	ext = '.pdf' ifTrue: [^self abrePdf: umCaminho].
	b := (ImperiumArquivo em: umCaminho) bytes.
	(ImperiumTexto utf8Valido: b) ifFalse: [^ImperiumErro signal: 'não é texto em UTF-8'].
	ext = '.json' ifTrue: [ImperiumJson ler: b].
	^true! !

!ImperiumCascataConteudo class methodsFor: 'private'!
abrePdf: umCaminho
	| t ini fim |
	t := (ImperiumItem em: umCaminho) tamanho.
	t < 5 ifTrue: [^false].
	umCaminho asFileEntry readStreamDo: [:s |
		s binary.
		ini := (s next: 5) asByteArray.
		s position: (t - 2048 max: 0).
		fim := (s next: (t min: 2048)) asByteArray].
	^ini asString = '%PDF-' and: [fim asString includesSubString: '%%EOF']! !

!ImperiumCascataConteudo class methodsFor: 'conferir'!
paginas: umPdf
	^(self python: 'import sys, fitz
with fitz.open(sys.argv[1]) as d:
    print(d.page_count)' de: umPdf) withBlanksTrimmed asNumber! !

!ImperiumCascataConteudo class methodsFor: 'conferir'!
texto: umCaminho
	^ImperiumTexto deBytes: (self bytesDoTexto: umCaminho)! !

!ImperiumCascataConteudo class methodsFor: 'conferir'!
bytesDoTexto: umCaminho
	"UTF-8"
	| ext |
	ext := ImperiumCaminho extensao: umCaminho.
	ext = '.pdf' ifTrue: [
		^ImperiumTexto bytesDe: (self python: 'import sys, fitz
sys.stdout.reconfigure(encoding="utf-8", errors="replace")
with fitz.open(sys.argv[1]) as d:
    print("\n".join(pg.get_text() for pg in d))' de: umCaminho)].
	(#('.docx' '.xlsx' '.pptx') includes: ext) ifTrue: [^self textoDoPacote: umCaminho].
	^(ImperiumArquivo em: umCaminho) bytesUtf8! !

!ImperiumCascataConteudo class methodsFor: 'conferir'!
termos: termos em: umCaminho
	"Os termos que aparecem no arquivo, sem diferença de caixa. O texto é visto em trechos de 1 MB, com sobra entre eles: arquivo grande não multiplica a memória"
	| b procurados achados ini fim t sobra |
	b := self bytesDoTexto: umCaminho.
	procurados := termos asArray collect: [:x | (ImperiumTexto bytesDe: (ImperiumNome minusculas: x)) asString].
	achados := Array new: procurados size withAll: false.
	sobra := (procurados inject: 0 into: [:m :x | m max: x size]) * 3 + 16.
	ini := 1.
	[fim := ini + sobra + 1048575 min: b size.
	 [fim < b size and: [(b at: fim + 1) >= 128]] whileTrue: [fim := fim + 1].
	 t := (ImperiumTexto bytesDe: (ImperiumNome minusculas: (ImperiumTexto deBytes: (b copyFrom: ini to: fim)))) asString.
	 1 to: procurados size do: [:k | ((achados at: k) not and: [t includesSubString: (procurados at: k)]) ifTrue: [achados at: k put: true]].
	 fim < b size] whileTrue: [
		ini := fim - sobra.
		[ini > 1 and: [(b at: ini) >= 128]] whileTrue: [ini := ini - 1]].
	^((1 to: termos size) select: [:k | achados at: k]) asArray collect: [:k | termos at: k]! !

!ImperiumCascataConteudo class methodsFor: 'private'!
textoDoPacote: umCaminho
	"O texto das partes que importam, com cada marca XML trocada por um espaço"
	| ws |
	ws := WriteStream on: (ByteArray new: 65536).
	self comZip: umCaminho do: [:z |
		z members do: [:m | | n |
			n := m fileName.
			((n endsWith: '.xml') and: [(n beginsWith: 'word/') or: [(n beginsWith: 'ppt/slides/') or: [n = 'xl/sharedStrings.xml' or: [n beginsWith: 'xl/worksheets/']]]])
				ifTrue: [self passa: m para: (ImperiumSumidouro new semMarcasEm: ws). ws nextPut: 32]]].
	^ws contents! !

!ImperiumCascataConteudo class methodsFor: 'ilha'!
python: codigo de: umCaminho
	| r |
	r := (ImperiumProcesso preparaPython: codigo args: {umCaminho}) limite: 300; maximoDeBytes: 67108864; executa.
	r ok ifFalse: [^ImperiumErro signal: 'PyMuPDF: ' , (ImperiumNome curto: (r erro isEmpty ifTrue: [r printString] ifFalse: [(ImperiumTexto linhasDeTexto: r erro) last]) em: 200)].
	^r saida! !

!ImperiumSumidouro methodsFor: 'initialization'!
initialize
	crc := 16rFFFFFFFF.
	dentro := false. vazia := false! !

!ImperiumSumidouro methodsFor: 'initialization'!
semMarcasEm: umStream
	"cada marca <...> vira um espaço"
	saida := umStream! !

!ImperiumSumidouro methodsFor: 'acesso'!
crc
	^crc bitXor: 16rFFFFFFFF! !

!ImperiumSumidouro methodsFor: 'receber'!
nextPutAll: bytes
	self next: bytes size putAll: bytes startingAt: 1! !

!ImperiumSumidouro methodsFor: 'receber'!
next: n putAll: b startingAt: i
	"O que o descompactador chama: b é reaproveitado, então nada dele é guardado"
	n = 0 ifTrue: [^self].
	crc := ZipWriteStream updateCrc: crc from: i to: i + n - 1 in: b.
	saida ifNotNil: [self separa: b de: i ate: i + n - 1]! !

!ImperiumSumidouro methodsFor: 'private'!
separa: b de: inicio ate: fim
	| pos k |
	pos := inicio.
	[pos <= fim] whileTrue: [
		k := ByteArray indexOfByte: (dentro ifTrue: [62] ifFalse: [60]) inBytes: b startingAt: pos.
		(k = 0 or: [k > fim]) ifTrue: [k := fim + 1].
		dentro
			ifTrue: [
				k > pos ifTrue: [vazia := false].
				k <= fim ifTrue: [saida nextPutAll: (vazia ifTrue: ['<>'] ifFalse: [' ']) asByteArray. dentro := false]]
			ifFalse: [
				k > pos ifTrue: [saida next: k - pos putAll: b startingAt: pos].
				k <= fim ifTrue: [dentro := true. vazia := true]].
		pos := k + 1]! !

!ImperiumSumidouro methodsFor: 'receber'!
binary
	"pedido pelo descompactador; aqui é sempre em bytes"! !
