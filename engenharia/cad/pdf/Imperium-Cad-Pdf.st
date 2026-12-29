'Imperium-Cad (módulo C, pdf): conferência visual de PDF de prancha. PNG por página, recorte por fração da folha, antes x depois e diff-pdf. Conversão de pdf_confere.py (referência em Python). Carregar pelo carrega.st.'!

Object subclass: #ImperiumPdfConfere
	instanceVariableNames: 'caminho folhas substituir permitirAcervo limite'
	classVariableNames: 'Programas Serie'
	poolDictionaries: ''
	category: 'Imperium-Cad'!

Object subclass: #ImperiumPdfConfereImagem
	instanceVariableNames: 'arquivo pagina dpi largura altura ms'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!

Object subclass: #ImperiumPdfConfereMapa
	instanceVariableNames: 'largura altura bytes'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!

Object subclass: #ImperiumPdfConfereDiff
	instanceVariableNames: 'antes depois pagina dpi largura altura marca soAntes soDepois caixas arquivo aviso diffPdf ms'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!

Object subclass: #ImperiumPdfConfereDiffPdf
	instanceVariableNames: 'iguais arquivo ms'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!

Object subclass: #ImperiumPdfConfereGuarda
	instanceVariableNames: ''
	classVariableNames: 'Protegidas'
	poolDictionaries: ''
	category: 'Imperium-Cad'!

!ImperiumPdfConfere commentStamp: '' prior: 0!
Um PDF de prancha para conferir por imagem, sem abrir visualizador. Só lê o PDF; a saída é sempre arquivo novo.
	p := ImperiumPdfConfere em: 'C:\x\prancha.pdf'.
	p paginas.   p tamanhoMm: 1.   p info.
	p pagina: 1 dpi: 100 em: 'C:\x\p1.png'.
	p todasEm: 'C:\x\png' dpi: 100.
	p recorte: '0.72,0.80,1,1' pagina: 1 dpi: 300 em: 'C:\x\carimbo.png'.
	p diffCom: 'C:\x\revisao_nova.pdf' pagina: 1 dpi: 80 em: 'C:\x\diff.png'.
	p diffPdfCom: 'C:\x\revisao_nova.pdf' em: 'C:\x\diff.pdf'.
Opções: substituir: true (grava sobre saída existente), permitirAcervo: true (só com permissão expressa), limite: segundos.!

!ImperiumPdfConfereDiff commentStamp: '' prior: 0!
Antes x depois de uma página: vermelho = só no ANTES (sumiu), azul = só no DEPOIS (entrou), cinza = igual.
regioes (quantas), caixas (texto pronto para o recorte:, da maior para a menor), tabela (ImperiumTabela), soAntes, soDepois, iguais, arquivo, diffPdf.!

!ImperiumPdfConfereMapa commentStamp: '' prior: 0!
Imagem em tons de cinza, um byte por pixel (PGM do pdftoppm), com redimensionamento bicúbico igual ao do Pillow e gravação de PNG com paleta.!

!ImperiumPdfConfereGuarda commentStamp: '' prior: 0!
Onde não se grava: as pastas protegidas (variável IMPERIUM_PROTEGIDOS). Resolve junção e caminho relativo pelo kernel32 antes de comparar.!


"======================== guarda do acervo ========================"!

!ImperiumPdfConfereGuarda class methodsFor: 'kernel32'!
completo: nome tamanho: n em: buffer parte: p
	<apicall: uint32 'GetFullPathNameW' (byte* uint32 byte* int64) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumPdfConfereGuarda class methodsFor: 'kernel32'!
abre: nome acesso: a partilha: s seguranca: sa modo: m opcoes: o modelo: t
	<apicall: int64 'CreateFileW' (byte* uint32 uint32 int64 uint32 uint32 int64) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumPdfConfereGuarda class methodsFor: 'kernel32'!
nomeFinal: h em: buffer tamanho: n opcoes: o
	<apicall: uint32 'GetFinalPathNameByHandleW' (int64 byte* uint32 uint32) module: 'kernel32.dll'>
	^self externalCallFailed! !

!ImperiumPdfConfereGuarda class methodsFor: 'caminhos'!
absoluto: umCaminho
	"Caminho completo, com barras do Windows e sem . ou .. (não exige que exista)."
	| b n |
	b := ByteArray new: 65536.
	n := self completo: (ImperiumWin32 utf16De: umCaminho) tamanho: 32767 em: b parte: 0.
	(n = 0 or: [n > 32767]) ifTrue: [ImperiumErro signal: 'caminho inválido: ' , umCaminho].
	^(ImperiumWin32 textoDeUtf16: (b copyFrom: 1 to: n * 2)) first! !

!ImperiumPdfConfereGuarda class methodsFor: 'caminhos'!
real: umCaminho
	"Caminho final, com as junções resolvidas a partir da pasta existente mais próxima."
	| base resto i h b n final |
	base := self absoluto: umCaminho.
	resto := ''.
	[(ImperiumWin32Arquivo atributosDe: base) isNil] whileTrue: [
		i := base findLast: [:c | c = $\].
		i <= 3 ifTrue: [^self absoluto: umCaminho].
		resto := (base copyFrom: i to: base size) , resto.
		base := base copyFrom: 1 to: i - 1].
	h := self abre: (ImperiumWin32 utf16De: base) acesso: 0 partilha: 7 seguranca: 0 modo: 3 opcoes: 16r02000000 modelo: 0.
	h = -1 ifTrue: [^self absoluto: umCaminho].
	b := ByteArray new: 65536.
	n := [self nomeFinal: h em: b tamanho: 32767 opcoes: 0] ensure: [ImperiumWin32 fecha: h].
	(n = 0 or: [n > 32767]) ifTrue: [^self absoluto: umCaminho].
	final := (ImperiumWin32 textoDeUtf16: (b copyFrom: 1 to: n * 2)) first.
	(final beginsWith: '\\?\') ifTrue: [final := final copyFrom: 5 to: final size].
	((final endsWith: '\') and: [resto notEmpty]) ifTrue: [final := final copyFrom: 1 to: final size - 1].
	^final , resto! !

!ImperiumPdfConfereGuarda class methodsFor: 'acervo'!
protegidas
	"Pastas onde nada se grava sem permissão expressa: a lista fixada por protegidas: ou, sem ela, a variável de ambiente IMPERIUM_PROTEGIDOS (caminhos separados por ;). Vazia = nenhuma."
	| v |
	Protegidas ifNotNil: [^Protegidas].
	v := ImperiumWin32 variavel: 'IMPERIUM_PROTEGIDOS'.
	v isNil ifTrue: [^#()].
	^((v findTokens: ';') collect: [:p | p withBlanksTrimmed copyReplaceAll: '/' with: '\']) asArray reject: [:p | p isEmpty]! !

!ImperiumPdfConfereGuarda class methodsFor: 'acervo'!
protegidas: umaLista
	"Fixa a lista de pastas protegidas no lugar da variável IMPERIUM_PROTEGIDOS (nil = volta à variável). Serve aos testes."
	Protegidas := umaLista! !

!ImperiumPdfConfereGuarda class methodsFor: 'acervo'!
protegido: umCaminho
	| formas |
	formas := {self absoluto: umCaminho. self real: umCaminho} collect: [:c | c asLowercase , '\'].
	^self protegidas anySatisfy: [:p | | q |
		q := (p copyReplaceAll: '/' with: '\') asLowercase.
		(q size > 1 and: [q last = $\]) ifTrue: [q := q copyFrom: 1 to: q size - 1].
		q := q , '\'.
		formas anySatisfy: [:c | c beginsWith: q]]! !

!ImperiumPdfConfereGuarda class methodsFor: 'acervo'!
confere: umaSaida entradas: lista permitir: permitir substituir: substituir
	"Responde o caminho absoluto da saída, ou erro em uma linha. Nada é criado aqui."
	| s r |
	s := self absoluto: umaSaida.
	r := (self real: s) asLowercase.
	lista do: [:e | (self real: e) asLowercase = r ifTrue: [
		ImperiumErro signal: 'RECUSADO: a saída é o próprio arquivo de entrada: ' , s]].
	(permitir not and: [self protegido: s]) ifTrue: [
		ImperiumErro signal: 'RECUSADO: ' , s , ' está numa pasta protegida (permitirAcervo: true só com permissão expressa)'].
	(substituir not and: [(ImperiumWin32Arquivo atributosDe: s) notNil]) ifTrue: [
		ImperiumErro signal: 'já existe, nada gravado: ' , s , ' (substituir: true para trocar)'].
	^s! !


"======================== mapa de pixels ========================"!

!ImperiumPdfConfereMapa class methodsFor: 'criação'!
largura: l altura: a bytes: b
	^self new setLargura: l altura: a bytes: b! !

!ImperiumPdfConfereMapa class methodsFor: 'criação'!
lePgm: umCaminho
	"PGM binário (P5, 8 bits) do pdftoppm -gray."
	| b i numero l a |
	b := umCaminho asFileEntry binaryContents.
	(b size > 10 and: [(b at: 1) = 80 and: [(b at: 2) = 53]]) ifFalse: [ImperiumErro signal: 'não é PGM binário: ' , umCaminho].
	i := 3.
	numero := [ | n |
		[(b at: i) <= 32] whileTrue: [i := i + 1].
		n := 0.
		[(b at: i) > 32] whileTrue: [n := n * 10 + (b at: i) - 48. i := i + 1].
		n].
	l := numero value. a := numero value.
	numero value = 255 ifFalse: [ImperiumErro signal: 'PGM fora de 8 bits: ' , umCaminho].
	b size - i = (l * a) ifFalse: [ImperiumErro signal: 'PGM incompleto: ' , umCaminho].
	^self largura: l altura: a bytes: (b copyFrom: i + 1 to: b size)! !

!ImperiumPdfConfereMapa methodsFor: 'acesso'!
setLargura: l altura: a bytes: b
	largura := l. altura := a. bytes := b! !

!ImperiumPdfConfereMapa methodsFor: 'acesso'!
largura
	^largura! !

!ImperiumPdfConfereMapa methodsFor: 'acesso'!
altura
	^altura! !

!ImperiumPdfConfereMapa methodsFor: 'acesso'!
bytes
	^bytes! !

!ImperiumPdfConfereMapa methodsFor: 'redimensionar'!
pesosDe: tamDe para: tamPara
	"Pesos inteiros (22 bits) do filtro bicúbico (a = -0,5), como no Pillow: Array de {primeiro (base 0). pesos}."
	| escala filtro suporte |
	escala := tamDe asFloat / tamPara.
	filtro := escala max: 1.0.
	suporte := 2.0 * filtro.
	^(0 to: tamPara - 1) asArray collect: [:xx | | centro ini fim pesos soma |
		centro := xx + 0.5 * escala.
		ini := (centro - suporte + 0.5) truncated max: 0.
		fim := (centro + suporte + 0.5) truncated min: tamDe.
		pesos := (0 to: fim - ini - 1) asArray collect: [:x | | d |
			d := (x + ini - centro + 0.5 * (1.0 / filtro)) abs.
			d < 1.0
				ifTrue: [(1.5 * d - 2.5) * d * d + 1.0]
				ifFalse: [d < 2.0 ifTrue: [((d - 5.0) * d + 8.0) * d - 4.0 * -0.5] ifFalse: [0.0]]].
		soma := pesos inject: 0.0 into: [:s :p | s + p].
		{ini. pesos collect: [:p | | v |
			v := p / soma * 4194304.
			(v < 0.0 ifTrue: [v - 0.5] ifFalse: [v + 0.5]) truncated]}]! !

!ImperiumPdfConfereMapa methodsFor: 'redimensionar'!
largura: l altura: a
	"Cópia redimensionada (bicúbico do Pillow: primeiro as linhas, depois as colunas; cada passo só se a medida mudar)."
	| meio pesos de novo p ini soma k |
	meio := bytes.
	l = largura ifFalse: [
		pesos := self pesosDe: largura para: l.
		novo := ByteArray new: l * altura.
		0 to: altura - 1 do: [:y |
			de := y * largura.
			1 to: l do: [:x |
				p := pesos at: x. ini := de + (p at: 1). p := p at: 2. soma := 2097152.
				1 to: p size do: [:j | soma := soma + ((p at: j) * (meio at: ini + j))].
				k := soma bitShift: -22.
				novo at: y * l + x put: (k < 0 ifTrue: [0] ifFalse: [k > 255 ifTrue: [255] ifFalse: [k]])]].
		meio := novo].
	a = altura ifFalse: [
		pesos := self pesosDe: altura para: a.
		novo := ByteArray new: l * a.
		1 to: a do: [:y |
			p := pesos at: y. ini := (p at: 1) * l. p := p at: 2.
			1 to: l do: [:x |
				soma := 2097152. de := ini + x.
				1 to: p size do: [:j | soma := soma + ((p at: j) * (meio at: de)). de := de + l].
				k := soma bitShift: -22.
				novo at: y - 1 * l + x put: (k < 0 ifTrue: [0] ifFalse: [k > 255 ifTrue: [255] ifFalse: [k]])]].
		meio := novo].
	^self class largura: l altura: a bytes: meio! !

!ImperiumPdfConfereMapa methodsFor: 'png'!
bloco: tipo dados: dados em: s
	| corpo crc |
	corpo := tipo asByteArray , dados.
	crc := (ZipWriteStream updateCrc: 16rFFFFFFFF from: 1 to: corpo size in: corpo) bitXor: 16rFFFFFFFF.
	s nextPutAll: (self quatro: dados size); nextPutAll: corpo; nextPutAll: (self quatro: crc)! !

!ImperiumPdfConfereMapa methodsFor: 'png'!
quatro: n
	^ByteArray with: (n bitShift: -24) with: ((n bitShift: -16) bitAnd: 255) with: ((n bitShift: -8) bitAnd: 255) with: (n bitAnd: 255)! !

!ImperiumPdfConfereMapa methodsFor: 'png'!
pngComPaleta: cores
	"Bytes de um PNG de 2 bits por pixel; os meus bytes (0 a 3) são índices de cores (lista de 4 trincas RGB)."
	| passo cru i s z j paleta |
	passo := largura + 3 // 4.
	cru := ByteArray new: passo + 1 * altura.
	j := 0.
	0 to: altura - 1 do: [:y |
		i := y * largura.
		j := j + 1.
		1 to: largura // 4 do: [:x |
			cru at: (j := j + 1) put: ((((bytes at: i + 1) * 4 + (bytes at: i + 2)) * 4 + (bytes at: i + 3)) * 4 + (bytes at: i + 4)).
			i := i + 4].
		largura \\ 4 > 0 ifTrue: [ | v |
			v := 0.
			1 to: 4 do: [:x | v := v * 4 + (x <= (largura \\ 4) ifTrue: [bytes at: i + x] ifFalse: [0])].
			cru at: (j := j + 1) put: v]].
	z := ZLibWriteStream on: (ByteArray new: 65536).
	z nextPutAll: cru; close.
	paleta := WriteStream on: ByteArray new.
	cores do: [:c | c do: [:v | paleta nextPut: v]].
	s := WriteStream on: (ByteArray new: 65536).
	s nextPutAll: #[137 80 78 71 13 10 26 10].
	self bloco: 'IHDR' dados: (self quatro: largura) , (self quatro: altura) , #[2 3 0 0 0] em: s.
	self bloco: 'PLTE' dados: paleta contents em: s.
	self bloco: 'IDAT' dados: z encodedStream contents em: s.
	self bloco: 'IEND' dados: #[] em: s.
	^s contents! !


"======================== resultados ========================"!

!ImperiumPdfConfereImagem class methodsFor: 'criação'!
arquivo: a pagina: p dpi: d ms: t
	"As medidas saem do cabeçalho do PNG gravado."
	| b |
	b := a asFileEntry readStreamDo: [:s | s binary. s next: 24].
	^self new setArquivo: a pagina: p dpi: d largura: (b copyFrom: 17 to: 20) altura: (b copyFrom: 21 to: 24) ms: t! !

!ImperiumPdfConfereImagem methodsFor: 'acesso'!
setArquivo: a pagina: p dpi: d largura: l altura: h ms: t
	| n |
	n := [:b | b inject: 0 into: [:s :v | s * 256 + v]].
	arquivo := a. pagina := p. dpi := d. largura := n value: l. altura := n value: h. ms := t! !

!ImperiumPdfConfereImagem methodsFor: 'acesso'!
arquivo
	^arquivo! !

!ImperiumPdfConfereImagem methodsFor: 'acesso'!
pagina
	^pagina! !

!ImperiumPdfConfereImagem methodsFor: 'acesso'!
largura
	^largura! !

!ImperiumPdfConfereImagem methodsFor: 'acesso'!
altura
	^altura! !

!ImperiumPdfConfereImagem methodsFor: 'acesso'!
ms
	^ms! !

!ImperiumPdfConfereImagem methodsFor: 'impressão'!
printOn: s
	s nextPutAll: 'OK '; nextPutAll: arquivo; nextPutAll: ' (p. '; print: pagina; nextPutAll: ', ';
		print: largura; nextPutAll: ' x '; print: altura; nextPutAll: ' px a '; print: dpi; nextPutAll: ' dpi, '; print: ms; nextPutAll: ' ms)'! !

!ImperiumPdfConfereDiffPdf methodsFor: 'acesso'!
setIguais: i arquivo: a ms: t
	iguais := i. arquivo := a. ms := t! !

!ImperiumPdfConfereDiffPdf methodsFor: 'acesso'!
iguais
	^iguais! !

!ImperiumPdfConfereDiffPdf methodsFor: 'acesso'!
arquivo
	"nil quando o diff-pdf não gravou o PDF de diferenças."
	^arquivo! !

!ImperiumPdfConfereDiffPdf methodsFor: 'acesso'!
ms
	^ms! !

!ImperiumPdfConfereDiffPdf methodsFor: 'impressão'!
printOn: s
	s nextPutAll: 'diff-pdf: '; nextPutAll: (iguais ifTrue: ['iguais'] ifFalse: ['diferentes']).
	arquivo ifNotNil: [s nextPutAll: ' -> '; nextPutAll: arquivo].
	s nextPutAll: ' ('; print: ms; nextPutAll: ' ms)'! !

!ImperiumPdfConfereDiff class methodsFor: 'criação'!
antes: a depois: b pagina: p dpi: d mapa: ma mapa: mb
	^self new setAntes: a depois: b pagina: p dpi: d mapa: ma mapa: mb! !

!ImperiumPdfConfereDiff methodsFor: 'cálculo'!
setAntes: a depois: b pagina: p dpi: d mapa: ma mapa: mb
	| outro |
	antes := a. depois := b. pagina := p. dpi := d. largura := ma largura. altura := ma altura.
	outro := mb.
	(mb largura = largura and: [mb altura = altura]) ifFalse: [
		aviso := 'tamanhos diferentes: ' , largura printString , ' x ' , altura printString , ' e ' , mb largura printString , ' x ' , mb altura printString , ' px (papel mudou?), DEPOIS redimensionado'.
		outro := mb largura: largura altura: altura].
	self marca: ma bytes com: outro bytes.
	caixas := self iguais ifTrue: [#()] ifFalse: [self regioesComRaio: (d // 10 max: 2)]! !

!ImperiumPdfConfereDiff methodsFor: 'cálculo'!
marca: pa com: pb
	"0 = branco, 1 = tinta nas duas, 2 = só no antes, 3 = só no depois. Tinta = cinza abaixo de 200."
	| sa sb |
	marca := ByteArray new: pa size.
	sa := sb := 0.
	1 to: pa size do: [:i |
		(pa at: i) < 200
			ifTrue: [(pb at: i) < 200 ifTrue: [marca at: i put: 1] ifFalse: [marca at: i put: 2. sa := sa + 1]]
			ifFalse: [(pb at: i) < 200 ifTrue: [marca at: i put: 3. sb := sb + 1]]].
	soAntes := sa. soDepois := sb! !

!ImperiumPdfConfereDiff methodsFor: 'cálculo'!
distanciasAte: raio
	"Distância em quadras (cima, baixo, lados) ao pixel diferente mais próximo, com teto raio + 1. <= raio equivale à dilatação em cruz repetida raio vezes."
	| teto dist n i v u |
	teto := raio + 1.
	n := marca size.
	dist := (teto > 255 ifTrue: [Array] ifFalse: [ByteArray]) new: n.
	i := 0.
	1 to: altura do: [:y |
		v := teto.
		1 to: largura do: [:x |
			i := i + 1.
			(marca at: i) >= 2
				ifTrue: [v := 0]
				ifFalse: [
					v < teto ifTrue: [v := v + 1].
					y > 1 ifTrue: [u := (dist at: i - largura) + 1. u < v ifTrue: [v := u]]].
			dist at: i put: v]].
	i := n + 1.
	altura to: 1 by: -1 do: [:y |
		v := teto.
		largura to: 1 by: -1 do: [:x |
			i := i - 1.
			v < teto ifTrue: [v := v + 1].
			y < altura ifTrue: [u := (dist at: i + largura) + 1. u < v ifTrue: [v := u]].
			(u := dist at: i) < v ifTrue: [v := u] ifFalse: [v < u ifTrue: [dist at: i put: v]]]].
	^dist! !

!ImperiumPdfConfereDiff methodsFor: 'cálculo'!
regioesComRaio: raio
	"Regiões ligadas (4 vizinhos) da máscara engrossada, por trechos de linha e união de conjuntos.
	 Responde {x0. y0. x1. y1} em pixel (fim exclusivo), da maior caixa para a menor."
	| dist pai cx raiz antesL agora i x ini k id r t a b saida |
	dist := self distanciasAte: raio.
	pai := OrderedCollection new. cx := OrderedCollection new.
	raiz := [:n | | m | m := n. [(pai at: m) = m] whileFalse: [pai at: m put: (pai at: (pai at: m)). m := pai at: m]. m].
	antesL := OrderedCollection new.
	0 to: altura - 1 do: [:y |
		agora := OrderedCollection new.
		i := y * largura. x := 1. k := 1.
		[x <= largura] whileTrue: [
			(dist at: i + x) > raio ifTrue: [x := x + 1] ifFalse: [
				ini := x.
				[x <= largura and: [(dist at: i + x) <= raio]] whileTrue: [x := x + 1].
				id := nil.
				[k <= antesL size and: [((antesL at: k) at: 2) < ini]] whileTrue: [k := k + 1].
				[k <= antesL size and: [((antesL at: k) at: 1) < x]] whileTrue: [
					r := raiz value: ((antesL at: k) at: 3).
					id ifNil: [id := r] ifNotNil: [
						id = r ifFalse: [
							a := cx at: id. b := cx at: r.
							cx at: id put: {(a at: 1) min: (b at: 1). (a at: 2) min: (b at: 2). (a at: 3) max: (b at: 3). (a at: 4) max: (b at: 4)}.
							pai at: r put: id]].
					k := k + 1].
				"o último trecho de cima pode tocar também o próximo desta linha"
				k > 1 ifTrue: [k := k - 1].
				id
					ifNil: [pai add: pai size + 1. id := pai size. cx add: {ini - 1. y. x - 1. y + 1}]
					ifNotNil: [
						t := cx at: id.
						t at: 1 put: ((t at: 1) min: ini - 1).
						t at: 3 put: ((t at: 3) max: x - 1).
						t at: 4 put: y + 1].
				agora add: {ini. x - 1. id}]].
		antesL := agora].
	saida := OrderedCollection new.
	pai withIndexDo: [:p :n | p = n ifTrue: [saida add: (cx at: n)]].
	^(saida asArray sort: [:p :q | self caixa: p antesDe: q])! !

!ImperiumPdfConfereDiff methodsFor: 'cálculo'!
caixa: p antesDe: q
	"Maior área primeiro; no empate, a ordem do Python (y0, y1, x0, x1 decrescentes)."
	| u v |
	u := {(p at: 3) - (p at: 1) * ((p at: 4) - (p at: 2)). p at: 2. p at: 4. p at: 1. p at: 3}.
	v := {(q at: 3) - (q at: 1) * ((q at: 4) - (q at: 2)). q at: 2. q at: 4. q at: 1. q at: 3}.
	1 to: 5 do: [:i | (u at: i) = (v at: i) ifFalse: [^(u at: i) > (v at: i)]].
	^true! !

!ImperiumPdfConfereDiff methodsFor: 'cálculo'!
milesimos: parte de: todo
	"Fração com 3 casas e ponto, arredondada como o '.3f' do Python (sobre o valor binário, meio para o par)."
	| v n resto t |
	v := (parte asFloat / todo) asTrueFraction * 1000.
	n := v floor. resto := v - n.
	(resto > (1/2) or: [resto = (1/2) and: [n odd]]) ifTrue: [n := n + 1].
	t := (n \\ 1000) printString.
	[t size < 3] whileTrue: [t := '0' , t].
	^(n // 1000) printString , '.' , t! !

!ImperiumPdfConfereDiff methodsFor: 'cálculo'!
png
	"Bytes da imagem marcada: branco, cinza, vermelho, azul."
	^(ImperiumPdfConfereMapa largura: largura altura: altura bytes: marca)
		pngComPaleta: #(#(255 255 255) #(170 170 170) #(220 0 0) #(0 70 230))! !

!ImperiumPdfConfereDiff methodsFor: 'acesso'!
arquivo: a diffPdf: d ms: t
	"Fecha o resultado; a máscara sai da memória."
	arquivo := a. diffPdf := d. ms := t. marca := nil! !

!ImperiumPdfConfereDiff methodsFor: 'acesso'!
regioes
	^caixas size! !

!ImperiumPdfConfereDiff methodsFor: 'acesso'!
caixasEmPixel
	"{x0. y0. x1. y1} de cada região, fim exclusivo, da maior para a menor."
	^caixas copy! !

!ImperiumPdfConfereDiff methodsFor: 'acesso'!
caixas
	"Textos 'x0,y0,x1,y1' em fração da folha, prontos para recorte:pagina:dpi:em:."
	^caixas asArray collect: [:c |
		(self milesimos: (c at: 1) de: largura) , ',' , (self milesimos: (c at: 2) de: altura) , ',' ,
		(self milesimos: (c at: 3) de: largura) , ',' , (self milesimos: (c at: 4) de: altura)]! !

!ImperiumPdfConfereDiff methodsFor: 'acesso'!
tabela
	| textos |
	textos := self caixas.
	^ImperiumTabela colunas: #('regiao' 'caixa' 'largura px' 'altura px')
		linhas: ((1 to: caixas size) collect: [:i | | c | c := caixas at: i. {i. textos at: i. (c at: 3) - (c at: 1). (c at: 4) - (c at: 2)}])! !

!ImperiumPdfConfereDiff methodsFor: 'acesso'!
iguais
	^soAntes + soDepois = 0! !

!ImperiumPdfConfereDiff methodsFor: 'acesso'!
soAntes
	^soAntes! !

!ImperiumPdfConfereDiff methodsFor: 'acesso'!
soDepois
	^soDepois! !

!ImperiumPdfConfereDiff methodsFor: 'acesso'!
largura
	^largura! !

!ImperiumPdfConfereDiff methodsFor: 'acesso'!
altura
	^altura! !

!ImperiumPdfConfereDiff methodsFor: 'acesso'!
pagina
	^pagina! !

!ImperiumPdfConfereDiff methodsFor: 'acesso'!
arquivo
	^arquivo! !

!ImperiumPdfConfereDiff methodsFor: 'acesso'!
aviso
	^aviso! !

!ImperiumPdfConfereDiff methodsFor: 'acesso'!
diffPdf
	^diffPdf! !

!ImperiumPdfConfereDiff methodsFor: 'acesso'!
ms
	^ms! !

!ImperiumPdfConfereDiff methodsFor: 'impressão'!
printOn: s
	marca ifNotNil: [^s nextPutAll: 'ImperiumPdfConfereDiff em cálculo'].
	antes ifNil: [^super printOn: s].
	s nextPutAll: 'OK '; nextPutAll: arquivo; nextPutAll: ' (p. '; print: pagina; nextPutAll: ', '; print: largura; nextPutAll: ' x '; print: altura;
		nextPutAll: ' px a '; print: dpi; nextPutAll: ' dpi): '.
	self iguais
		ifTrue: [s nextPutAll: '0 regiões diferentes']
		ifFalse: [s print: self regioes; nextPutAll: (self regioes = 1 ifTrue: [' região diferente, '] ifFalse: [' regiões diferentes, ']);
			print: soAntes; nextPutAll: ' px só no ANTES (vermelho), '; print: soDepois; nextPutAll: ' px só no DEPOIS (azul)'].
	aviso ifNotNil: [s nextPutAll: '; aviso: '; nextPutAll: aviso].
	diffPdf ifNotNil: [s nextPutAll: '; '; print: diffPdf].
	s nextPutAll: '; '; print: ms; nextPutAll: ' ms'! !


"======================== ImperiumPdfConfere ========================"!

!ImperiumPdfConfere class methodsFor: 'criação'!
em: umCaminho
	| c |
	c := ImperiumPdfConfereGuarda absoluto: umCaminho.
	(ImperiumWin32Arquivo atributosDe: c) ifNil: [ImperiumErro signal: 'PDF não existe: ' , c].
	^self new setCaminho: c! !

!ImperiumPdfConfere class methodsFor: 'programas'!
programa: nome
	"Caminho do executável: PATH, depois as pastas do winget. Guardado enquanto o arquivo existir."
	| achado raiz |
	Programas ifNil: [Programas := Dictionary new].
	achado := Programas at: nome ifAbsent: [nil].
	(achado notNil and: [(ImperiumWin32Arquivo atributosDe: achado) notNil]) ifTrue: [^achado].
	raiz := (ImperiumWin32 variavel: 'LOCALAPPDATA') , '\Microsoft\WinGet'.
	((((ImperiumWin32 variavel: 'PATH') ifNil: ['']) findTokens: ';') asOrderedCollection
		add: raiz , '\Links'; yourself) , (self pastasDoWinget: raiz , '\Packages') do: [:p | | c |
			c := (p endsWith: '\') ifTrue: [p , nome , '.exe'] ifFalse: [p , '\' , nome , '.exe'].
			(ImperiumWin32Arquivo atributosDe: c) ifNotNil: [Programas at: nome put: c. ^c]].
	ImperiumErro signal: nome , ' não encontrado (winget install oschwartz10612.Poppler; winget install vslavik.diff-pdf)'! !

!ImperiumPdfConfere class methodsFor: 'programas'!
pastasDoWinget: raiz
	| r |
	r := OrderedCollection new.
	(ImperiumWin32Arquivo atributosDe: raiz) ifNil: [^r].
	raiz asDirectoryEntry directories do: [:d |
		(d name beginsWith: 'oschwartz10612.Poppler') ifTrue: [
			d directories do: [:v | r add: v pathName , '\Library\bin']].
		(d name beginsWith: 'vslavik.diff-pdf') ifTrue: [r add: d pathName]].
	^r! !

!ImperiumPdfConfere class methodsFor: 'programas'!
paralelo: blocos
	"Avalia os blocos em até 4 processos da imagem e responde os resultados na ordem. O primeiro erro volta depois que todos param."
	| r fim proximo processos falha |
	r := Array new: blocos size. fim := Semaphore new. proximo := 0.
	processos := (1 to: (blocos size min: 4)) collect: [:n |
		[[[proximo < blocos size] whileTrue: [ | i |
			i := proximo := proximo + 1.
			r at: i put: ([(blocos at: i) value] on: Error do: [:e | e return: e])]]
				ensure: [fim signal]] newProcess].
	[processos do: [:p | p priority: Processor activePriority; resume].
	 processos do: [:p | fim wait]] ifCurtailed: [processos do: [:p | p terminate]].
	falha := r detect: [:x | x isKindOf: Error] ifNone: [nil].
	falha ifNotNil: [ImperiumErro signal: (falha messageText ifNil: [falha class name asString])].
	^r! !

!ImperiumPdfConfere class methodsFor: 'temporários'!
comTemporaria: umBloco
	"Pasta própria em %LOCALAPPDATA%\imperium_trabalho\imperium_cad\pdf_tmp, apagada no fim."
	| pasta |
	Serie := (Serie ifNil: [0]) + 1.
	pasta := (ImperiumWin32 variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_cad\pdf_tmp\' , ImperiumWin32 idDoProcessoAtual printString , '_' , Time millisecondClockValue printString , '_' , Serie printString.
	pasta asDirectoryEntry assureExistence.
	^[umBloco value: pasta] ensure: [[pasta asDirectoryEntry recursiveDelete] on: Error do: [:e | ]]! !

!ImperiumPdfConfere class methodsFor: 'temporários'!
publica: bytes em: destino
	"Grava e confere o tamanho no disco."
	destino asFileEntry parent assureExistence.
	destino asFileEntry forceWriteStreamDo: [:s | s binary. s nextPutAll: bytes].
	destino asFileEntry fileSize = bytes size ifFalse: [ImperiumErro signal: 'gravação incompleta: ' , destino].
	^destino! !

!ImperiumPdfConfere methodsFor: 'opções'!
setCaminho: c
	caminho := c. substituir := false. permitirAcervo := false. limite := 600! !

!ImperiumPdfConfere methodsFor: 'opções'!
substituir: umBooleano
	"true = pode gravar sobre uma saída que já existe (nunca sobre o PDF de entrada)."
	substituir := umBooleano! !

!ImperiumPdfConfere methodsFor: 'opções'!
permitirAcervo: umBooleano
	"true libera gravar numa pasta protegida."
	permitirAcervo := umBooleano! !

!ImperiumPdfConfere methodsFor: 'opções'!
limite: segundos
	"Tempo máximo de cada programa externo (padrão 600 s)."
	limite := segundos! !

!ImperiumPdfConfere methodsFor: 'informação'!
caminho
	^caminho! !

!ImperiumPdfConfere methodsFor: 'informação'!
folhas
	"Uma entrada por página: {largura. altura} em pontos, já girada pelo /Rotate, pelo pdfinfo."
	^folhas ifNil: [folhas := self leFolhas]! !

!ImperiumPdfConfere methodsFor: 'informação'!
leFolhas
	| r lista |
	r := self roda: 'pdfinfo' argumentos: {'-enc'. 'UTF-8'. '-f'. '1'. '-l'. '99999'. caminho} aceita: #(0).
	lista := OrderedCollection new.
	r linhas do: [:l | | t |
		(l beginsWith: 'Page ') ifTrue: [
			t := l findTokens: ' '.
			(t size >= 6 and: [(t at: 3) = 'size:']) ifTrue: [lista add: {(t at: 4) asNumber asFloat. (t at: 6) asNumber asFloat}].
			(t size >= 4 and: [(t at: 3) = 'rot:' and: [(t at: 4) asNumber \\ 180 = 90]]) ifTrue: [
				lista at: (t at: 2) asNumber put: lista last reversed]]].
	lista isEmpty ifTrue: [ImperiumErro signal: 'pdfinfo não informou nenhuma página: ' , caminho].
	^lista asArray! !

!ImperiumPdfConfere methodsFor: 'informação'!
paginas
	^self folhas size! !

!ImperiumPdfConfere methodsFor: 'informação'!
tamanho: pagina
	"Pontos (1/72 de polegada)."
	(pagina isInteger and: [pagina between: 1 and: self paginas]) ifFalse: [
		ImperiumErro signal: 'página ' , pagina printString , ' não existe (o PDF tem ' , self paginas printString , '): ' , caminho].
	^self folhas at: pagina! !

!ImperiumPdfConfere methodsFor: 'informação'!
tamanhoMm: pagina
	^(self tamanho: pagina) collect: [:v | (v / 72 * 25.4) rounded]! !

!ImperiumPdfConfere methodsFor: 'informação'!
papel: pagina
	"'A2 paisagem', ou as medidas em mm quando não é série A (tolerância de 2 mm)."
	| m lados |
	m := self tamanhoMm: pagina.
	lados := {m min. m max}.
	#(#('A0' 841 1189) #('A1' 594 841) #('A2' 420 594) #('A3' 297 420) #('A4' 210 297)) do: [:p |
		(((p at: 2) - lados first) abs <= 2 and: [((p at: 3) - lados last) abs <= 2]) ifTrue: [
			^(p at: 1) , (m first > m last ifTrue: [' paisagem'] ifFalse: [' retrato'])]].
	^m first printString , ' x ' , m last printString , ' mm'! !

!ImperiumPdfConfere methodsFor: 'informação'!
info
	^ImperiumTabela colunas: #('pagina' 'papel' 'largura mm' 'altura mm' 'largura pt' 'altura pt')
		linhas: ((1 to: self paginas) collect: [:n | | t m | t := self tamanho: n. m := self tamanhoMm: n.
			{n. self papel: n. m first. m last. t first. t last}])! !

!ImperiumPdfConfere methodsFor: 'informação'!
printOn: s
	caminho ifNil: [^super printOn: s].
	s nextPutAll: 'ImperiumPdfConfere '; nextPutAll: caminho.
	folhas ifNotNil: [s nextPutAll: ': '; print: folhas size; nextPutAll: ' página(s), '; nextPutAll: (self papel: 1)]! !

!ImperiumPdfConfere methodsFor: 'imagem'!
pagina: n dpi: dpi em: saida
	"PNG colorido da página inteira."
	self tamanho: n.
	^self png: n dpi: dpi recorte: nil em: (self saida: saida entradas: {caminho})! !

!ImperiumPdfConfere methodsFor: 'imagem'!
paginas: lista dpi: dpi em: pasta
	"PNG de várias páginas, 4 por vez: <nome do pdf>-p<n>.png. Lista: coleção ou intervalo."
	| nome saidas |
	nome := caminho asFileEntry nameWithoutExtension.
	lista do: [:n | self tamanho: n].
	saidas := lista asArray collect: [:n | self saida: pasta , '\' , nome , '-p' , n printString , '.png' entradas: {caminho}].
	^ImperiumLista new addAll: (self class paralelo: ((1 to: saidas size) asArray collect: [:i |
		[self png: (lista asArray at: i) dpi: dpi recorte: nil em: (saidas at: i)]])); yourself! !

!ImperiumPdfConfere methodsFor: 'imagem'!
todasEm: pasta dpi: dpi
	^self paginas: (1 to: self paginas) dpi: dpi em: pasta! !

!ImperiumPdfConfere methodsFor: 'imagem'!
recorte: caixa pagina: n dpi: dpi em: saida
	"Caixa em fração da folha (0 a 1, origem no canto superior esquerdo): 'x0,y0,x1,y1' ou Array. Carimbo de A1: '0.72,0.80,1,1'."
	| c t w h r |
	c := ((caixa isString ifTrue: [caixa findTokens: ', '] ifFalse: [caixa]) asArray collect: [:v |
		(v isString ifTrue: [v asNumber] ifFalse: [v]) asFloat]).
	(c size = 4 and: [(c allSatisfy: [:v | v between: 0 and: 1]) and: [(c at: 1) < (c at: 3) and: [(c at: 2) < (c at: 4)]]]) ifFalse: [
		ImperiumErro signal: 'caixa inválida (x0,y0,x1,y1 de 0 a 1, com x0 < x1 e y0 < y1): ' , caixa asString].
	t := self tamanho: n.
	w := t first / 72 * dpi. h := t last / 72 * dpi.
	r := {((c at: 1) * w) truncated. ((c at: 2) * h) truncated. ((c at: 3) - (c at: 1) * w) truncated. ((c at: 4) - (c at: 2) * h) truncated}.
	((r at: 3) < 1 or: [(r at: 4) < 1]) ifTrue: [ImperiumErro signal: 'recorte menor que 1 pixel: ' , caixa asString].
	^self png: n dpi: dpi recorte: r em: (self saida: saida entradas: {caminho})! !

!ImperiumPdfConfere methodsFor: 'comparação'!
diffCom: outro pagina: n dpi: dpi em: saida
	"Eu sou o ANTES; outro (caminho) é o DEPOIS. Grava a imagem marcada e, ao lado, o PDF do diff-pdf (o documento inteiro)."
	^self diffCom: outro pagina: n dpi: dpi em: saida diffPdf: true! !

!ImperiumPdfConfere methodsFor: 'comparação'!
diffCom: outro pagina: n dpi: dpi em: saida diffPdf: comDiffPdf
	| t0 b png pdf r d |
	t0 := Time millisecondClockValue.
	b := self class em: outro. b limite: limite.
	png := self saida: saida entradas: {caminho. b caminho}.
	comDiffPdf ifTrue: [pdf := self saida: (self semExtensao: png) , '.pdf' entradas: {caminho. b caminho}].
	r := self class paralelo: ({
		[self tamanho: n. self mapa: n dpi: dpi].
		[b tamanho: n. b mapa: n dpi: dpi]} , (comDiffPdf ifTrue: [{[self rodaDiffPdf: b caminho em: pdf]}] ifFalse: [#()])).
	d := ImperiumPdfConfereDiff antes: caminho depois: b caminho pagina: n dpi: dpi mapa: (r at: 1) mapa: (r at: 2).
	self class publica: d png em: png.
	^d arquivo: png diffPdf: (comDiffPdf ifTrue: [r at: 3] ifFalse: [nil]) ms: Time millisecondClockValue - t0! !

!ImperiumPdfConfere methodsFor: 'comparação'!
diffTodasCom: outro dpi: dpi em: pasta
	"Todas as páginas, sem diff-pdf: <nome>-diff-p<n>.png. Quantidade de páginas diferente = erro."
	| b nome |
	b := self class em: outro.
	b paginas = self paginas ifFalse: [
		ImperiumErro signal: 'quantidade de páginas diferente: ' , self paginas printString , ' no ANTES e ' , b paginas printString , ' no DEPOIS (compare página a página)'].
	nome := caminho asFileEntry nameWithoutExtension.
	^ImperiumLista new addAll: ((1 to: self paginas) collect: [:n |
		self diffCom: outro pagina: n dpi: dpi em: pasta , '\' , nome , '-diff-p' , n printString , '.png' diffPdf: false]); yourself! !

!ImperiumPdfConfere methodsFor: 'comparação'!
diffPdfCom: outro em: saidaPdf
	"diff-pdf no documento inteiro (72 dpi), com o PDF de diferenças gravado."
	| b |
	b := self class em: outro.
	^self rodaDiffPdf: b caminho em: (self saida: saidaPdf entradas: {caminho. b caminho})! !

!ImperiumPdfConfere methodsFor: 'privado'!
saida: s entradas: lista
	^ImperiumPdfConfereGuarda confere: s entradas: lista permitir: permitirAcervo substituir: substituir! !

!ImperiumPdfConfere methodsFor: 'privado'!
semExtensao: umCaminho
	| i |
	i := umCaminho findLast: [:c | c = $.].
	^i > (umCaminho findLast: [:c | c = $\]) ifTrue: [umCaminho copyFrom: 1 to: i - 1] ifFalse: [umCaminho]! !

!ImperiumPdfConfere methodsFor: 'privado'!
roda: programa argumentos: lista aceita: codigos
	"Roda sem janela, com tempo limite, e responde o ImperiumSaida; fora dos códigos aceitos, erro em uma linha."
	| r |
	r := (ImperiumProcesso programa: (self class programa: programa) argumentos: lista) limite: limite; executa.
	r tempoEsgotado ifTrue: [ImperiumErro signal: programa , ' passou de ' , limite printString , ' s: ' , caminho].
	(codigos includes: r codigo) ifFalse: [
		ImperiumErro signal: programa , ' falhou (código ' , r codigo printString , '): ' ,
			(r falha ifNil: [r linhasDeErro isEmpty ifTrue: [''] ifFalse: [r linhasDeErro last]]) asString , ' ' , caminho].
	^r! !

!ImperiumPdfConfere methodsFor: 'privado'!
rasteriza: n dpi: dpi opcoes: opcoes em: base
	^self roda: 'pdftoppm'
		argumentos: {'-r'. dpi printString. '-f'. n printString. '-l'. n printString. '-singlefile'} , opcoes , {caminho. base}
		aceita: #(0)! !

!ImperiumPdfConfere methodsFor: 'privado'!
png: n dpi: dpi recorte: r em: destino
	| t0 op |
	t0 := Time millisecondClockValue.
	op := #('-png').
	r ifNotNil: [op := op , ({'-x'. r at: 1. '-y'. r at: 2. '-W'. r at: 3. '-H'. r at: 4} collect: [:v | v isString ifTrue: [v] ifFalse: [v printString]])].
	self class comTemporaria: [:pasta |
		self rasteriza: n dpi: dpi opcoes: op em: pasta , '\pg'.
		self class publica: (pasta , '\pg.png') asFileEntry binaryContents em: destino].
	^ImperiumPdfConfereImagem arquivo: destino pagina: n dpi: dpi ms: Time millisecondClockValue - t0! !

!ImperiumPdfConfere methodsFor: 'privado'!
mapa: n dpi: dpi
	"A página em cinza, na memória (PGM: dispensa decodificar PNG)."
	^self class comTemporaria: [:pasta |
		self rasteriza: n dpi: dpi opcoes: #('-gray') em: pasta , '\pg'.
		ImperiumPdfConfereMapa lePgm: pasta , '\pg.pgm']! !

!ImperiumPdfConfere methodsFor: 'privado'!
rodaDiffPdf: outro em: destino
	| t0 r gravado |
	t0 := Time millisecondClockValue.
	gravado := false.
	self class comTemporaria: [:pasta | | tmp |
		tmp := pasta , '\diff.pdf'.
		r := self roda: 'diff-pdf' argumentos: {'--output-diff=' , tmp. '--dpi=72'. caminho. outro} aceita: #(0 1).
		(ImperiumWin32Arquivo atributosDe: tmp) ifNotNil: [
			self class publica: tmp asFileEntry binaryContents em: destino. gravado := true]].
	^ImperiumPdfConfereDiffPdf new setIguais: r codigo = 0 arquivo: (gravado ifTrue: [destino] ifFalse: [nil]) ms: Time millisecondClockValue - t0! !
