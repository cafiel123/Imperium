'Imperium-Caixa: porta de entrada da família (ImperiumCaixa: linha de comando do cx.py, publicar), folha de contato (ImperiumFolhaDeContato), abrir e conferir janela (ImperiumJanela) e Excel próprio (ImperiumExcelProprio). 26/12/2026.'!

Object subclass: #ImperiumCaixa
	instanceVariableNames: ''
	classVariableNames: 'Comandos'
	poolDictionaries: ''
	category: 'Imperium-Caixa'!

Object subclass: #ImperiumFolhaDeContato
	instanceVariableNames: 'fotos colunas lado legenda'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Caixa'!

Object subclass: #ImperiumJanela
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Caixa'!

Object subclass: #ImperiumExcelProprio
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Caixa'!

!ImperiumCaixa commentStamp: 'W01 26/Dec/2026' prior: 0!
Porta de entrada (lado da classe). publica:em: publica:em:porCima: (copia a peça final e confere o SHA-256), lista: tmp:. cx: 'lista "C:\x" --rec' aceita a linha de comando do cx.py e devolve o mesmo texto: comando daqui, comando registrado por outra família (registra:bloco:) ou, na falta, o próprio cx.py. opcoes:aceitas: lê argumentos de linha de comando.!

!ImperiumFolhaDeContato commentStamp: 'W01 26/Dec/2026' prior: 0!
Folha de contato de fotos num arquivo só. (ImperiumFolhaDeContato de: fotosOuPasta) colunas: 4; lado: 400; legenda: #nome (#data #nada); gravarEm: 'C:\x\folha.png'. O desenho é a única ilha em Python da família (Pillow: ler JPG, girar pelo EXIF, reduzir).!

!ImperiumJanela commentStamp: 'W01 26/Dec/2026' prior: 0!
Janelas na tela do usuário (lado da classe): titulos, contendo:, abre: arquivo (PDF pelo Acrobat) e confere se a janela apareceu: 'ABERTA: ...' ou 'NÃO ABRIU ...'. A imagem do Imperium roda numa área de trabalho invisível: por isso a área do usuário é indicada em cada chamada.!

!ImperiumExcelProprio commentStamp: 'W01 26/Dec/2026' prior: 0!
Excel em instância própria e invisível, sem macro, evento, aviso nem atualização de vínculo, que sempre fecha: ImperiumExcelProprio com: [:xl | ...]. O bloco recebe a ImperiumPrograma. Fila do COM e RAM são de quem chama.!

!ImperiumCaixa class methodsFor: 'atalhos'!
lista: umaPasta
	^ImperiumListagem em: umaPasta! !

!ImperiumCaixa class methodsFor: 'atalhos'!
tmp: frente
	^ImperiumCaminho tmp: frente! !

!ImperiumCaixa class methodsFor: 'publicar'!
publica: origem em: destino
	"Copia a peça final para a pasta de destino e confere o SHA-256; recusa destino que já existe"
	^self publica: origem em: destino porCima: false! !

!ImperiumCaixa class methodsFor: 'publicar'!
publica: origem em: destino porCima: sim
	"destino: arquivo, ou pasta (existente ou terminada em barra). Por cima, zera e escreve no próprio arquivo, sem mover antes."
	| alvo h t |
	(ImperiumCaminho existe: origem) ifFalse: [^ImperiumErro signal: 'a origem não existe: ' , origem].
	((destino endsWith: '\') or: [(destino endsWith: '/') or: [ImperiumCaminho ehPasta: destino]])
		ifTrue: [
			alvo := ImperiumCaminho absoluto: destino.
			alvo := ImperiumCaminho junta: alvo com: (ImperiumCaminho nome: origem)]
		ifFalse: [alvo := ImperiumCaminho absoluto: destino].
	ImperiumCaminho confereSaida: alvo entradas: {origem}.
	(sim ~~ true and: [ImperiumCaminho existe: alvo]) ifTrue: [
		^ImperiumErro signal: 'já existe ' , alvo , '. Use porCima: true (--por-cima) ou outro nome; arquivo original leva backup antes'].
	h := ImperiumHash arquivo: origem.
	ImperiumCaminho garantePasta: (ImperiumCaminho pastaDe: alvo).
	1 to: 2 do: [:tentativa |
		ImperiumCaixaWin copia: origem para: alvo.
		"fora do disco C: (Google Drive), espera 1 s antes de conferir"
		((ImperiumCaminho real: alvo) asLowercase beginsWith: 'c:') ifFalse: [(Delay forSeconds: 1) wait].
		t := (ImperiumItem em: alvo) tamanho.
		(t = (ImperiumItem em: origem) tamanho and: [(ImperiumHash arquivo: alvo) = h])
			ifTrue: [^'publicado: ' , alvo , ' · ' , (ImperiumBr mb: t) , ' · SHA-256 ' , (h copyFrom: 1 to: 12) , ' conferido']].
	^ImperiumErro signal: 'hash diferente depois de 2 tentativas em ' , alvo , ' (Drive em streaming?)'! !

!ImperiumCaixa class methodsFor: 'linha de comando'!
cx: linhaOuArgumentos
	"A linha do cx.py ('lista ""C:\x y"" --rec') ou o Array dos argumentos -> o texto que o cx.py imprimiria"
	| args cmd bloco |
	args := linhaOuArgumentos isString ifTrue: [self separa: linhaOuArgumentos] ifFalse: [linhaOuArgumentos asArray].
	args isEmpty ifTrue: [^self ajuda].
	cmd := args first.
	args := args allButFirst.
	bloco := self comandos at: cmd ifAbsent: [nil].
	bloco ifNotNil: [^bloco value: args].
	cmd = 'lista' ifTrue: [^self cxLista: args].
	cmd = 'tmp' ifTrue: [^self tmp: (self um: args de: 'tmp FRENTE')].
	cmd = 'publica' ifTrue: [^self cxPublica: args].
	cmd = 'img-folha' ifTrue: [^self cxFolha: args].
	cmd = 'abre' ifTrue: [^self cxAbre: args].
	^self cxAntigo: {cmd} , args! !

!ImperiumCaixa class methodsFor: 'linha de comando'!
registra: umComando bloco: umBloco
	"Outra família assume um comando do cx.py ('pdf-info', 'xl'...): o bloco recebe o Array de argumentos e devolve o texto. nil desfaz."
	umBloco isNil
		ifTrue: [self comandos removeKey: umComando ifAbsent: [nil]]
		ifFalse: [self comandos at: umComando put: umBloco].
	^umComando! !

!ImperiumCaixa class methodsFor: 'linha de comando'!
comandos
	^Comandos ifNil: [Comandos := Dictionary new]! !

!ImperiumCaixa class methodsFor: 'linha de comando'!
ajuda
	| daqui |
	daqui := #('lista' 'tmp' 'publica' 'img-folha' 'abre').
	^String streamContents: [:ws |
		ws nextPutAll: 'ImperiumCaixa cx: ''<comando> ...''. Em Smalltalk: '.
		(daqui , (ImperiumNome ordena: self comandos keys por: [:k | k])) do: [:c | ws nextPutAll: c] separatedBy: [ws nextPutAll: ', '].
		ws nextPutAll: '. Pelo cx.py: '.
		(#('pdf-info' 'pdf-texto' 'pdf-render' 'pdf-monta' 'xl' 'xl-pdf' 'doc-texto') reject: [:c | self comandos includesKey: c])
			do: [:c | ws nextPutAll: c] separatedBy: [ws nextPutAll: ', ']]! !

!ImperiumCaixa class methodsFor: 'argumentos'!
separa: umaLinha
	"Separa por espaço; aspas duplas juntam. A barra invertida é só uma letra."
	| lista atual aspas tem |
	lista := OrderedCollection new.
	atual := WriteStream on: String new.
	aspas := false. tem := false.
	umaLinha do: [:c |
		c = $"
			ifTrue: [aspas := aspas not. tem := true]
			ifFalse: [
				(aspas not and: [c isSeparator])
					ifTrue: [tem ifTrue: [lista add: atual contents. atual := WriteStream on: String new. tem := false]]
					ifFalse: [atual nextPut: c. tem := true]]].
	aspas ifTrue: [^ImperiumErro signal: 'aspas sem fechar: ' , (ImperiumNome curto: umaLinha em: 80)].
	tem ifTrue: [lista add: atual contents].
	^lista asArray! !

!ImperiumCaixa class methodsFor: 'argumentos'!
opcoes: args aceitas: pares
	"pares: #(('--rec' liga) ('--saida' texto) ('--cols' inteiro) ('--min-mb' numero) ('--excluir' lista)).
	 Answer {posicionais. Dictionary}; opção não dada fica fora do dicionário. Aceita --op valor e --op=valor."
	| soltos d rs |
	soltos := OrderedCollection new.
	d := Dictionary new.
	rs := ReadStream on: args asArray.
	[rs atEnd] whileFalse: [ | a nome valor i par |
		a := rs next.
		(a beginsWith: '--')
			ifFalse: [soltos add: a]
			ifTrue: [
				i := a indexOf: $= ifAbsent: [0].
				nome := i = 0 ifTrue: [a] ifFalse: [a copyFrom: 1 to: i - 1].
				par := pares detect: [:p | p first = nome] ifNone: [^ImperiumErro signal: 'opção desconhecida: ' , nome].
				par second = #liga
					ifTrue: [d at: nome put: true]
					ifFalse: [
						valor := i > 0 ifTrue: [a copyFrom: i + 1 to: a size] ifFalse: [rs atEnd ifTrue: [^ImperiumErro signal: 'falta o valor de ' , nome] ifFalse: [rs next]].
						par second = #lista
							ifTrue: [(d at: nome ifAbsentPut: [OrderedCollection new]) add: valor]
							ifFalse: [d at: nome put: (self valor: valor tipo: par second opcao: nome)]]]].
	^{soltos asArray. d}! !

!ImperiumCaixa class methodsFor: 'private'!
valor: v tipo: tipo opcao: nome
	| digitos |
	tipo = #texto ifTrue: [^v].
	digitos := tipo = #inteiro ifTrue: ['0123456789'] ifFalse: ['0123456789.'].
	(v notEmpty and: [(v allSatisfy: [:c | digitos includes: c]) and: [v first ~= $. and: [v last ~= $. and: [(v occurrencesOf: $.) <= 1]]]])
		ifFalse: [^ImperiumErro signal: 'valor inválido em ' , nome , ': ' , v].
	^v asNumber! !

!ImperiumCaixa class methodsFor: 'private'!
um: args de: uso
	args size = 1 ifFalse: [^ImperiumErro signal: 'uso: ' , uso].
	^args first! !

!ImperiumCaixa class methodsFor: 'comandos'!
cxLista: args
	| r l d |
	r := self opcoes: args aceitas: #(('--rec' liga) ('--filtro' texto) ('--recentes' inteiro) ('--min-mb' numero)).
	l := ImperiumListagem em: (self um: r first de: 'lista PASTA [--rec] [--filtro *.pdf] [--recentes N] [--min-mb X]').
	d := r second.
	(d includesKey: '--rec') ifTrue: [l recursiva].
	l filtro: (d at: '--filtro' ifAbsent: [nil]); recentes: (d at: '--recentes' ifAbsent: [nil]); minimoMb: (d at: '--min-mb' ifAbsent: [0]).
	^l texto! !

!ImperiumCaixa class methodsFor: 'comandos'!
cxPublica: args
	| r |
	r := self opcoes: args aceitas: #(('--por-cima' liga)).
	r first size = 2 ifFalse: [^ImperiumErro signal: 'uso: publica ORIGEM DESTINO [--por-cima]'].
	^self publica: r first first em: r first second porCima: (r second includesKey: '--por-cima')! !

!ImperiumCaixa class methodsFor: 'comandos'!
cxFolha: args
	| r d |
	r := self opcoes: args aceitas: #(('--saida' texto) ('--cols' inteiro) ('--lado' inteiro) ('--legenda' texto)).
	d := r second.
	(r first notEmpty and: [d includesKey: '--saida']) ifFalse: [^ImperiumErro signal: 'uso: img-folha FOTOS...|PASTA --saida X.png [--cols 4 --lado 400 --legenda nome|data|nada]'].
	^(ImperiumFolhaDeContato de: r first)
		colunas: (d at: '--cols' ifAbsent: [4]); lado: (d at: '--lado' ifAbsent: [400]); legenda: (d at: '--legenda' ifAbsent: ['nome']);
		gravarEm: (d at: '--saida')! !

!ImperiumCaixa class methodsFor: 'comandos'!
cxAbre: args
	| r |
	r := self opcoes: args aceitas: #(('--espera' inteiro)).
	^ImperiumJanela abre: (self um: r first de: 'abre ARQ [--espera 45]') espera: (r second at: '--espera' ifAbsent: [45])! !

!ImperiumCaixa class methodsFor: 'comandos'!
caminhoDoCx
	"O cx.py externo, para os comandos que nenhuma família assumiu: <IMPERIUM_SCRIPTS>\cx.py; sem a variável, só o nome"
	| d |
	d := ImperiumWin32 variavel: 'IMPERIUM_SCRIPTS'.
	(d isNil or: [d withBlanksTrimmed isEmpty]) ifTrue: [^'cx.py'].
	^ImperiumCaminho junta: d withBlanksTrimmed com: 'cx.py'! !

!ImperiumCaixa class methodsFor: 'comandos'!
cxAntigo: args
	"Comando que nenhuma família assumiu ainda: roda o cx.py e devolve a saída"
	| r t |
	r := (ImperiumProcesso preparaPython: self caminhoDoCx args: args) limite: 110; executa.
	r ok ifFalse: [^ImperiumErro signal: 'cx.py: ' , (ImperiumNome curto: (r erro isEmpty ifTrue: [r printString] ifFalse: [(ImperiumTexto linhasDeTexto: r erro) last]) em: 300)].
	t := r saida.
	[t notEmpty and: [t last = Character lf or: [t last = Character cr]]] whileTrue: [t := t copyFrom: 1 to: t size - 1].
	^t! !

!ImperiumFolhaDeContato class methodsFor: 'criar'!
de: fotosOuPasta
	"Um caminho ou uma coleção deles: foto, pasta (as imagens dela, por nome) ou curinga no nome ('C:\x\*.jpg')"
	^self new setFotos: (fotosOuPasta isString ifTrue: [{fotosOuPasta}] ifFalse: [fotosOuPasta])! !

!ImperiumFolhaDeContato methodsFor: 'initialization'!
setFotos: entradas
	| todas |
	colunas := 4. lado := 400. legenda := #nome.
	todas := OrderedCollection new.
	entradas do: [:e | todas addAll: (self expande: e asString)].
	fotos := (todas select: [:f | #('.jpg' '.jpeg' '.png' '.webp' '.bmp' '.tif' '.tiff') includes: (ImperiumCaminho extensao: f)]) asArray! !

!ImperiumFolhaDeContato methodsFor: 'private'!
expande: e
	| pasta padrao achados |
	(ImperiumCaminho ehPasta: e)
		ifTrue: [pasta := e. padrao := '*']
		ifFalse: [
			((e includes: $*) or: [e includes: $?]) ifFalse: [^{e}].
			pasta := ImperiumCaminho pastaDe: e. padrao := ImperiumCaminho nome: e].
	achados := ((ImperiumListagem filhosDe: pasta) ifNil: [#()]) select: [:i | (i nome beginsWith: '.') not and: [ImperiumNome casa: i nome com: padrao]].
	^(ImperiumNome ordena: achados por: [:i | i nome]) collect: [:i | ImperiumCaminho junta: pasta com: i nome]! !

!ImperiumFolhaDeContato methodsFor: 'opcoes'!
colunas: n
	n < 1 ifTrue: [^ImperiumErro signal: 'colunas: precisa ser 1 ou mais'].
	colunas := n! !

!ImperiumFolhaDeContato methodsFor: 'opcoes'!
lado: pixels
	"lado de cada quadro"
	lado := pixels! !

!ImperiumFolhaDeContato methodsFor: 'opcoes'!
legenda: qual
	"#nome, #data ou #nada"
	(#(#nome #data #nada) includes: qual asSymbol) ifFalse: [^ImperiumErro signal: 'legenda: nome, data ou nada'].
	legenda := qual asSymbol! !

!ImperiumFolhaDeContato methodsFor: 'acesso'!
fotos
	^fotos! !

!ImperiumFolhaDeContato methodsFor: 'private'!
legendaDe: f numero: n
	legenda = #nada ifTrue: [^''].
	^ImperiumNome curto: n printString , '. ' , (legenda = #nome ifTrue: [ImperiumCaminho nome: f] ifFalse: [ImperiumBr momento: (ImperiumItem em: f) quando]) em: 48! !

!ImperiumFolhaDeContato methodsFor: 'gravar'!
gravarEm: umCaminho
	"Desenha e grava; answer o resumo em uma linha. Não aceita gravar sobre uma das fotos."
	| pedido r n |
	fotos isEmpty ifTrue: [^ImperiumErro signal: 'nenhuma imagem'].
	ImperiumCaminho confereSaida: umCaminho entradas: fotos.
	n := 0.
	pedido := OrderedDictionary new.
	pedido at: 'saida' put: umCaminho; at: 'cols' put: colunas; at: 'lado' put: lado;
		at: 'faixa' put: (legenda = #nada ifTrue: [0] ifFalse: [26]);
		at: 'fotos' put: (fotos collect: [:f | n := n + 1. {f. self legendaDe: f numero: n}]).
	r := (ImperiumProcesso preparaPython: self class programa args: #()) entrada: (ImperiumJson escrever: pedido); limite: 110; executa.
	r ok ifFalse: [^ImperiumErro signal: 'folha de contato: ' , (ImperiumNome curto: (r erro isEmpty ifTrue: [r printString] ifFalse: [(ImperiumTexto linhasDeTexto: r erro) last]) em: 300)].
	^umCaminho , ': ' , fotos size printString , ' imagens, ' , colunas printString , ' colunas, ' , r saida withBlanksTrimmed , ' px'! !

!ImperiumFolhaDeContato class methodsFor: 'ilha'!
programa
	"A ilha: só o desenho, com o Pillow. Lê o pedido em JSON pela entrada padrão e escreve o tamanho final."
	^'import json, sys
from PIL import Image, ImageDraw, ImageFont, ImageOps
p = json.load(sys.stdin); cols, lado, faixa, fotos = p["cols"], p["lado"], p["faixa"], p["fotos"]
tela = Image.new("RGB", (cols * lado, (len(fotos) + cols - 1) // cols * (lado + faixa)), "white")
try:
    fonte = ImageFont.truetype("arial.ttf", 15)
except Exception:
    fonte = ImageFont.load_default()
dr = ImageDraw.Draw(tela)
for i, (f, t) in enumerate(fotos):
    im = ImageOps.exif_transpose(Image.open(f)).convert("RGB")
    im.thumbnail((lado - 6, lado - 6))
    x, y = (i % cols) * lado, (i // cols) * (lado + faixa)
    tela.paste(im, (x + (lado - im.width) // 2, y + (lado - im.height) // 2))
    if faixa:
        dr.text((x + 4, y + lado + 4), t, fill="black", font=fonte)
tela.save(p["saida"], quality=88)
print(f"{tela.width}\u00d7{tela.height}")
'! !

!ImperiumJanela class methodsFor: 'consultar'!
titulos
	"Títulos das janelas visíveis na tela do usuário, da frente para trás"
	^self titulosEm: 'Default'! !

!ImperiumJanela class methodsFor: 'consultar'!
contendo: umTexto
	"títulos que contêm o texto, sem diferença de acento nem de caixa"
	^self titulos select: [:t | ImperiumNome contem: umTexto em: t]! !

!ImperiumJanela class methodsFor: 'consultar'!
titulosEm: area
	"area: 'Default' (a do usuário) ou 'ImperiumOculto' (a invisível, dos testes)"
	| h n lista usado r titulos buf |
	h := ImperiumCaixaWin abreArea: (ImperiumCaixaWin w: area) flags: 0 herda: 0 acesso: 16r41.
	h = 0 ifTrue: [^ImperiumErro signal: 'ImperiumJanela: não abri a área de trabalho ' , area , ' (erro ' , ImperiumWin32 ultimoErro printString , ' do Windows)'].
	titulos := OrderedCollection new.
	[n := 1024.
	 usado := ByteArray new: 4.
	 [lista := ByteArray new: n * 8.
	  r := ImperiumCaixaWin listaJanelas: h proxima: 0 filhas: 0 semImersivas: 1 linha: 0 maximo: n em: lista usado: usado.
	  r = 16rC0000023 and: [n < 65536]] whileTrue: [n := n * 4].
	 r = 0 ifFalse: [^ImperiumErro signal: 'ImperiumJanela: o Windows não listou as janelas (' , (r printStringBase: 16) , ')'].
	 buf := ByteArray new: 1024.
	 1 to: ((usado uint32At: 1) min: n) do: [:i | | j k |
		j := lista int64At: i * 8 - 7.
		(j > 1 and: [(ImperiumCaixaWin visivel: j) ~= 0]) ifTrue: [
			k := ImperiumCaixaWin titulo: j em: buf tamanho: 512.
			k > 0 ifTrue: [titulos add: (ImperiumCaixaWin texto: buf desde: 1 caracteres: k)]]]]
		ensure: [ImperiumCaixaWin fechaArea: h].
	^ImperiumLista de: titulos! !

!ImperiumJanela class methodsFor: 'abrir'!
abre: umCaminho
	^self abre: umCaminho espera: 45! !

!ImperiumJanela class methodsFor: 'abrir'!
abre: umCaminho espera: segundos
	"Abre na tela do usuário e confere a janela pelo título (nome do arquivo ou título interno do PDF)"
	^self abre: umCaminho espera: segundos chaves: #() area: 'Default'! !

!ImperiumJanela class methodsFor: 'abrir'!
abre: umCaminho espera: segundos chaves: outrasChaves area: area
	| arq chaves fim achada |
	arq := ImperiumCaminho absoluto: umCaminho.
	(ImperiumCaminho existe: arq) ifFalse: [^'NÃO ABRIU: arquivo não existe (' , arq , ')'].
	chaves := OrderedCollection with: (ImperiumCaminho nome: (ImperiumCaminho semExtensao: arq)).
	chaves addAll: outrasChaves.
	(ImperiumCaminho extensao: arq) = '.pdf' ifTrue: [(self tituloDoPdf: arq) ifNotNil: [:t | chaves add: t]].
	chaves := (chaves collect: [:c | | d | d := ImperiumNome dobra: c. d copyFrom: 1 to: (d size min: 40)]) reject: [:c | c isEmpty].
	self lanca: (self comandoPara: arq) area: area.
	fim := Time millisecondClockValue + (segundos * 1000).
	[achada := (self titulosEm: area) detect: [:t | | d | d := ImperiumNome dobra: t. chaves anySatisfy: [:c | d includesSubString: c]] ifNone: [nil].
	 achada isNil and: [Time millisecondClockValue < fim]] whileTrue: [(Delay forMilliseconds: 500) wait].
	achada ifNotNil: [^'ABERTA: ' , achada].
	^'NÃO ABRIU em ' , segundos printString , ' s (procurei ' , (chaves asArray inject: '' into: [:s :c | s isEmpty ifTrue: [c] ifFalse: [s , ', ' , c]]) , ' nos títulos das janelas visíveis)'! !

!ImperiumJanela class methodsFor: 'private'!
tituloDoPdf: arq
	"Pelo comando pdf-info (da família PDF, quando registrada; senão do cx.py); nil se não houver"
	| t marca i |
	marca := 'título interno: '.
	t := [(ImperiumTexto linhasDeTexto: (ImperiumCaixa cx: {'pdf-info'. arq})) first] on: Error do: [:e | e return: ''].
	i := t indexOfSubCollection: marca startingAt: 1 ifAbsent: [^nil].
	t := t copyFrom: i + marca size to: t size.
	^t = '(vazio)' ifTrue: [nil] ifFalse: [t]! !

!ImperiumJanela class methodsFor: 'private'!
acrobat
	^#('C:\Program Files\Adobe\Acrobat DC\Acrobat\Acrobat.exe' 'C:\Program Files (x86)\Adobe\Acrobat Reader DC\Reader\AcroRd32.exe'
		'C:\Program Files\Adobe\Acrobat Reader DC\Reader\AcroRd32.exe') detect: [:p | ImperiumCaminho existe: p] ifNone: [nil]! !

!ImperiumJanela class methodsFor: 'private'!
comandoPara: arq
	"PDF: Acrobat (a associação do Windows abriria o Chrome). O resto: a associação do Windows. Programa .exe: ele mesmo."
	| ac |
	(ImperiumCaminho extensao: arq) = '.exe' ifTrue: [^'"' , arq , '"'].
	((ImperiumCaminho extensao: arq) = '.pdf' and: [(ac := self acrobat) notNil]) ifTrue: [^'"' , ac , '" "' , arq , '"'].
	^'rundll32.exe shell32.dll,ShellExec_RunDLL "' , arq , '"'! !

!ImperiumJanela class methodsFor: 'private'!
lanca: comando area: area
	"CreateProcess com a área de trabalho indicada; answer o pid. Não espera nem encerra: a janela fica com quem a abriu."
	| nome si pi ok |
	nome := ImperiumCom bstrDe: 'WinSta0\' , area.
	[si := ByteArray new: 104.
	 si uint32At: 1 put: 104; int64At: 17 put: nome.
	 pi := ByteArray new: 24.
	 ok := ImperiumWin32 criaProcesso: nil linha: (ImperiumWin32 utf16De: comando) atrProc: nil atrThread: nil herda: 0 flags: 16r08000000
		ambiente: nil diretorio: nil inicio: si info: pi.
	 ok = 0 ifTrue: [^ImperiumErro signal: 'não abri (erro ' , ImperiumWin32 ultimoErro printString , ' do Windows): ' , comando]]
		ensure: [ImperiumCom soltaBstr: nome].
	ImperiumWin32 fecha: (pi int64At: 1); fecha: (pi int64At: 9).
	^pi uint32At: 17! !

!ImperiumExcelProprio class methodsFor: 'usar'!
com: umBloco
	"Answer o que o bloco devolver; a instância fecha sem salvar em qualquer caso"
	| xl |
	xl := ImperiumPrograma abrir: 'Excel.Application'.
	^[#(('ScreenUpdating' false) ('EnableEvents' false) ('AskToUpdateLinks' false) ('AutomationSecurity' 3)) do: [:p |
		[xl gravar: p first valor: p second] on: Error do: [:e | e return: nil]].
	  umBloco value: xl]
		ensure: [xl fechar]! !
