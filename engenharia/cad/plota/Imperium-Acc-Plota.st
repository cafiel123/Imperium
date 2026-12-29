'Imperium-Acc-Plota: plotagem de pranchas e de janela do Model em PDF pelo accoreconsole, sem janela (conversão de acc_plota.py). Requer os módulos dxf, accore e pdf da pasta cad. 26/12/2026.'!

Object subclass: #ImperiumAccPlota
	instanceVariableNames: 'arquivo escolha model papel deitado ctb escala razao area janela mono dpi saida tempo substituir permitirAcervo guardaLog unico desenho perdidas'
	classVariableNames: 'Papeis'
	poolDictionaries: ''
	category: 'Imperium-Cad'!

Object subclass: #ImperiumAccPlotaItem
	instanceVariableNames: 'nome pdf papel deitado ctb area escala janela esperada ok motivo folhaMm avisos imagem bytes'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!

Object subclass: #ImperiumAccPlotaRelato
	instanceVariableNames: 'itens vazios segundos pasta unico originalIntacto erros arquivoLog perdidas'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!

Object subclass: #ImperiumAccPlotaPapel
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!

!ImperiumAccPlota commentStamp: '26/Dec/2026' prior: 0!
Plota layouts ou uma janela do Model em PDF, um arquivo por folha, sobre cópia do DWG.
	(ImperiumAccPlota em: 'C:\p\a.dwg') todas; roda.
	(ImperiumAccPlota em: 'C:\p\a.dwg') layouts: #('ARQ-01'); papel: 'A3'; saida: 'C:\p\pdf'; png: 100; roda.
	(ImperiumAccPlota em: 'C:\p\a.dwg') model: '0,0,10,5'; papel: 'A4'; roda.
Sem opções, cada layout sai com o papel, o lado e a CTB gravados nele, em 1:1 (ou com a janela gravada, se a página foi configurada assim). Resposta: ImperiumAccPlotaRelato.!

!ImperiumAccPlotaPapel commentStamp: '26/Dec/2026' prior: 0!
Papéis do DWG To PDF.pc3. A0, 2A0 e 4A0 só existem em pé: a folha deitada sai desse papel com a orientação Landscape.
	ImperiumAccPlotaPapel nome: 'A0' deitado: true   'ISO full bleed A0 (841.00 x 1189.00 MM)'!


"======================== ImperiumAccPlotaPapel ========================"!

!ImperiumAccPlotaPapel class methodsFor: 'tabela'!
medidas
	"sigla, lado menor e lado maior em mm (ISO full bleed)"
	^#(#('A0' 841 1189) #('A1' 594 841) #('A2' 420 594) #('A3' 297 420) #('A4' 210 297) #('A5' 148 210)
		#('B0' 1000 1414) #('B1' 707 1000) #('B2' 500 707) #('B3' 353 500) #('B4' 250 353) #('B5' 176 250)
		#('2A0' 1189 1682) #('4A0' 1682 2378))! !

!ImperiumAccPlotaPapel class methodsFor: 'tabela'!
soEmPe
	^#('A0' '2A0' '4A0')! !

!ImperiumAccPlotaPapel class methodsFor: 'tabela'!
medidaDe: sigla
	"{menor. maior} ou nil"
	| s |
	s := sigla asUppercase withBlanksTrimmed.
	self medidas do: [:m | m first = s ifTrue: [^{m second. m third}]].
	^nil! !

!ImperiumAccPlotaPapel class methodsFor: 'tabela'!
nome: sigla deitado: sim
	"nome que o -PLOT aceita, ou nil se a sigla não é da tabela"
	| s m |
	s := sigla asUppercase withBlanksTrimmed.
	m := self medidaDe: s.
	m ifNil: [^nil].
	^(sim and: [(self soEmPe includes: s) not])
		ifTrue: [self nome: s largura: m second altura: m first]
		ifFalse: [self nome: s largura: m first altura: m second]! !

!ImperiumAccPlotaPapel class methodsFor: 'tabela'!
nome: sigla largura: w altura: h
	^'ISO full bleed ' , sigla , ' (' , w printString , '.00 x ' , h printString , '.00 MM)'! !

!ImperiumAccPlotaPapel class methodsFor: 'tabela'!
todos
	"os ISO full bleed que existem no DWG To PDF.pc3"
	| r |
	r := OrderedCollection new.
	self medidas do: [:m |
		r add: (self nome: m first deitado: false).
		(self soEmPe includes: m first) ifFalse: [r add: (self nome: m first deitado: true)]].
	^r! !

!ImperiumAccPlotaPapel class methodsFor: 'tabela'!
maisProximo: par
	"sigla de A0 a A4 ou B0 com as medidas mais próximas (em qualquer posição)"
	| menor maior melhor dif |
	menor := par first min: par second. maior := par first max: par second.
	#('A0' 'A1' 'A2' 'A3' 'A4' 'B0') do: [:s | | m d |
		m := self medidaDe: s.
		d := (m first - menor) abs + (m second - maior) abs.
		(dif isNil or: [d < dif]) ifTrue: [dif := d. melhor := s]].
	^melhor! !

!ImperiumAccPlotaPapel class methodsFor: 'tabela'!
medidasDoNome: umNome
	"{largura. altura} em mm lidas do nome do papel ('... (841.00 x 594.00 MM)', também em polegadas), ou nil"
	| i t p f |
	i := umNome lastIndexOf: $(.
	i = 0 ifTrue: [^nil].
	t := (umNome copyFrom: i + 1 to: umNome size) reject: [:c | c = $)].
	p := t findTokens: ' '.
	(p size >= 3 and: [(p at: 2) = 'x']) ifFalse: [^nil].
	f := (p size > 3 and: [(p at: 4) asLowercase beginsWith: 'inch']) ifTrue: [25.4] ifFalse: [1.0].
	^[{(p at: 1) asNumber * f. (p at: 3) asNumber * f}] on: Error do: [:e | e return: nil]! !


"======================== ImperiumAccPlota: criação e programas ========================"!

!ImperiumAccPlota class methodsFor: 'criacao'!
em: umCaminho
	^self new setArquivo: umCaminho! !

!ImperiumAccPlota class methodsFor: 'configuracao'!
pastaPadrao
	^(ImperiumWin32 variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_cad\plota'! !

!ImperiumAccPlota class methodsFor: 'configuracao'!
impressora
	^'DWG To PDF.pc3'! !

!ImperiumAccPlota class methodsFor: 'configuracao'!
pastasDeEstilos
	"Plot Styles do usuário, de todas as versões instaladas do AutoCAD"
	| raiz r |
	r := OrderedCollection new.
	raiz := (ImperiumWin32 variavel: 'APPDATA') , '\Autodesk'.
	raiz asDirectoryEntry exists ifFalse: [^r].
	(raiz asDirectoryEntry directoryNames asArray sort: [:a :b | a > b]) do: [:v |
		(v beginsWith: 'AutoCAD ') ifTrue: [
			(raiz , '\' , v) asDirectoryEntry directoryNames do: [:n | | base |
				base := raiz , '\' , v , '\' , n.
				base asDirectoryEntry directoryNames do: [:l | | p |
					p := base , '\' , l , '\Plotters\Plot Styles'.
					p asDirectoryEntry exists ifTrue: [r add: p]]]]].
	^r! !

!ImperiumAccPlota class methodsFor: 'papeis'!
papeis
	"nomes de papel aceitos pelo DWG To PDF.pc3 desta máquina, perguntados ao AutoCAD uma vez (cerca de 3 s)"
	^Papeis ifNil: [Papeis := self perguntaPapeis]! !

!ImperiumAccPlota class methodsFor: 'papeis'!
esquecePapeis
	Papeis := nil! !

!ImperiumAccPlota class methodsFor: 'papeis'!
perguntaPapeis
	"um DXF vazio basta: o -PLOT responde ? com a lista"
	| pasta r lista |
	pasta := ImperiumAccore novaPasta.
	[(ImperiumArquivo em: pasta , '\vazio.dxf') gravar: (ImperiumTexto junta: #('0' 'SECTION' '2' 'ENTITIES' '0' 'ENDSEC' '0' 'EOF')).
	r := ImperiumAccore rodaCopia: pasta , '\vazio.dxf'
		linhas: ImperiumAccore cabecalho , {'(command "_.-PLOT" "_Y" "Model" "' , self impressora , '" "?")'. '(command)'} , ImperiumAccore rodape
		tempo: 60 produto: nil.
	lista := OrderedCollection new.
	r linhasDoLog do: [:l | | t |
		t := l withBlanksTrimmed.
		(t size > 4 and: [t first = $" and: [t last = $" and: [t includes: $(]]]) ifTrue: [lista add: (t copyFrom: 2 to: t size - 1)]]]
		ensure: [ImperiumAccore apagaPasta: pasta].
	lista isEmpty ifTrue: [^ImperiumErro signal: 'ImperiumAccPlota: o AutoCAD não listou os papéis de ' , self impressora , ' (' , r motivo asString , ')'].
	^lista asArray! !

!ImperiumAccPlota class methodsFor: 'papeis'!
existePapel: umNome
	(ImperiumAccPlotaPapel todos includes: umNome) ifTrue: [^true].
	(umNome beginsWith: 'ISO full bleed A0') ifTrue: [^false].
	^self papeis includes: umNome! !

!ImperiumAccPlota class methodsFor: 'juntar'!
une: pdfs em: destino
	"PDF único, na ordem da lista (pdfunite do poppler). Não grava sobre arquivo existente."
	| r |
	destino asFileEntry exists ifTrue: [^ImperiumErro signal: 'já existe, nada gravado: ' , destino].
	pdfs isEmpty ifTrue: [^ImperiumErro signal: 'ImperiumAccPlota: nenhum PDF para juntar'].
	r := (ImperiumProcesso programa: (ImperiumPdfConfere programa: 'pdfunite') argumentos: pdfs asArray , {destino}) limite: 300; executa.
	destino asFileEntry exists ifFalse: [^ImperiumErro signal: 'pdfunite não juntou as folhas: ' , (ImperiumTexto corta: r erro asString em: 200)].
	^destino! !

!ImperiumAccPlota class methodsFor: 'ligacao com o desenho'!
dwg: caminho folhas: nomes pasta: pasta
	"A mesma mensagem do ImperiumDesPlota: um PDF por folha, na ordem de nomes; responde os caminhos"
	| r |
	r := (self em: caminho) layouts: nomes; saida: pasta; roda.
	r ok ifFalse: [^ImperiumErro signal: 'não plotou: ' , r faltas].
	^(r itens collect: [:i | i pdf]) asArray! !

!ImperiumAccPlota class methodsFor: 'ligacao com o desenho'!
ligaAoDesenho
	"O módulo desenho passa a plotar por aqui. Vale só na imagem; recarregar o desenho desfaz."
	| c |
	c := Smalltalk at: #ImperiumDesPlota ifAbsent: [^ImperiumErro signal: 'ImperiumAccPlota: carregue antes o módulo desenho'].
	c class compile: 'dwg: caminho folhas: nomes pasta: pasta
	"ligado ao módulo plota por ImperiumAccPlota ligaAoDesenho"
	^ImperiumAccPlota dwg: caminho folhas: nomes pasta: pasta' classified: 'plotagem'.
	c class compile: 'une: pdfs em: destino
	"ligado ao módulo plota por ImperiumAccPlota ligaAoDesenho"
	^ImperiumAccPlota une: pdfs em: destino' classified: 'plotagem'! !


"======================== ImperiumAccPlota: o que e como ========================"!

!ImperiumAccPlota methodsFor: 'initialization'!
setArquivo: umCaminho
	arquivo := ImperiumAccoreWin completo: umCaminho.
	arquivo asFileEntry exists ifFalse: [ImperiumErro signal: 'ImperiumAccPlota: não existe: ' , arquivo].
	mono := false. tempo := 900. substituir := false. permitirAcervo := false. guardaLog := false! !

!ImperiumAccPlota methodsFor: 'o que plotar'!
todas
	"todos os layouts, na ordem das abas; os vazios ficam de fora e saem na lista vazios"
	escolha := #todas! !

!ImperiumAccPlota methodsFor: 'o que plotar'!
layouts: nomes
	"coleção de nomes, ou texto separado por vírgula"
	escolha := nomes isString
		ifTrue: [((nomes findTokens: ',') collect: [:n | n withBlanksTrimmed]) reject: [:n | n isEmpty]]
		ifFalse: [nomes asArray].
	escolha isEmpty ifTrue: [ImperiumErro signal: 'ImperiumAccPlota: nenhum layout informado']! !

!ImperiumAccPlota methodsFor: 'o que plotar'!
model: umaJanela
	"janela do Model em unidades do desenho: 'x1,y1,x2,y2' ou #(x1 y1 x2 y2)"
	model := self janelaDe: umaJanela! !

!ImperiumAccPlota methodsFor: 'o que plotar'!
janelaDe: j
	| v |
	v := j isString ifTrue: [ImperiumDxfGeo janela: j] ifFalse: [
		j size = 4 ifTrue: [{(j at: 1) min: (j at: 3). (j at: 2) min: (j at: 4). (j at: 1) max: (j at: 3). (j at: 2) max: (j at: 4)}]].
	(v isNil or: [(v at: 1) >= (v at: 3) or: [(v at: 2) >= (v at: 4)]]) ifTrue: [ImperiumErro signal: 'ImperiumAccPlota: a janela é x1,y1,x2,y2, com largura e altura'].
	^v! !

!ImperiumAccPlota methodsFor: 'opcoes'!
papel: p
	"'A0' a 'A5', 'B0' a 'B5', '2A0', '4A0' ou o nome exato (ImperiumAccPlota papeis). Sem isto vale o papel gravado"
	papel := p! !

!ImperiumAccPlota methodsFor: 'opcoes'!
deitado
	deitado := true! !

!ImperiumAccPlota methodsFor: 'opcoes'!
retrato
	"folha em pé. Sem deitado nem retrato, vale o lado gravado no layout (Model: deitado)"
	deitado := false! !

!ImperiumAccPlota methodsFor: 'opcoes'!
ctb: nomeOuCaminho
	"procurada no caminho dado, na pasta do DWG e em Plot Styles"
	ctb := nomeOuCaminho! !

!ImperiumAccPlota methodsFor: 'opcoes'!
escala: e
	"'1:1', '20:1' (mm da folha : unidade do desenho) ou 'ajustar'"
	(e = 'ajustar' or: [ | p | p := e findTokens: ':='. p size = 2 and: [p allSatisfy: [:x | x notEmpty and: [(x allSatisfy: [:c | c isDigit or: [c = $.]]) and: [x asNumber > 0]]]]])
		ifFalse: [ImperiumErro signal: 'ImperiumAccPlota: escala é 1:1, 20:1 ou ajustar, veio ' , e printString].
	escala := e. razao := nil! !

!ImperiumAccPlota methodsFor: 'opcoes'!
naEscala: n
	"Model em 1:n, contando a unidade do desenho ($INSUNITS): em metros, naEscala: 50 plota 20 mm por metro"
	(n isNumber and: [n > 0]) ifFalse: [ImperiumErro signal: 'ImperiumAccPlota: naEscala: espera um número, como 50'].
	razao := n. escala := nil! !

!ImperiumAccPlota methodsFor: 'opcoes'!
area: a
	"'layout' (padrão), 'extents' ou, com janela:, 'janela'"
	(#('layout' 'extents' 'janela') includes: a) ifFalse: [ImperiumErro signal: 'ImperiumAccPlota: área é layout, extents ou janela'].
	area := a! !

!ImperiumAccPlota methodsFor: 'opcoes'!
janela: j
	"janela dentro do layout, em mm da folha"
	janela := self janelaDe: j. area := 'janela'! !

!ImperiumAccPlota methodsFor: 'opcoes'!
mono
	"recolore a cópia para a cor 7 antes de plotar (cinzas 8, 9 e 250 a 254 ficam)"
	mono := true! !

!ImperiumAccPlota methodsFor: 'opcoes'!
png: umDpi
	"grava também a imagem de cada folha, <pdf>-1.png"
	dpi := umDpi! !

!ImperiumAccPlota methodsFor: 'opcoes'!
unico: nomeDoPdf
	"junta as folhas também num PDF só, na pasta de saída"
	unico := nomeDoPdf! !

!ImperiumAccPlota methodsFor: 'opcoes'!
saida: umaPasta
	saida := umaPasta! !

!ImperiumAccPlota methodsFor: 'opcoes'!
tempo: segundos
	"limite do accoreconsole (padrão 900 s)"
	tempo := segundos! !

!ImperiumAccPlota methodsFor: 'opcoes'!
substituir
	"troca o PDF anterior de mesmo nome, e só depois de o novo ficar pronto"
	substituir := true! !

!ImperiumAccPlota methodsFor: 'opcoes'!
permitirAcervo
	"libera gravar numa pasta protegida (IMPERIUM_PROTEGIDOS)"
	permitirAcervo := true! !

!ImperiumAccPlota methodsFor: 'opcoes'!
guardaLog
	"grava o log em <saida>\_logs mesmo quando tudo dá certo"
	guardaLog := true! !


"======================== ImperiumAccPlota: preparação ========================"!

!ImperiumAccPlota methodsFor: 'preparacao'!
desenho
	^desenho ifNil: [desenho := ImperiumDwg abrir: arquivo]! !

!ImperiumAccPlota methodsFor: 'preparacao'!
pastaDoArquivo
	^arquivo copyFrom: 1 to: (arquivo lastIndexOf: $\) - 1! !

!ImperiumAccPlota methodsFor: 'preparacao'!
nomeBase
	| n i |
	n := arquivo copyFrom: (arquivo lastIndexOf: $\) + 1 to: arquivo size.
	i := n lastIndexOf: $..
	^i > 1 ifTrue: [n copyFrom: 1 to: i - 1] ifFalse: [n]! !

!ImperiumAccPlota methodsFor: 'preparacao'!
pastaDeSaida
	^ImperiumAccoreWin completo: (saida ifNil: [self class pastaPadrao])! !

!ImperiumAccPlota methodsFor: 'preparacao'!
seguro: umNome
	^(umNome collect: [:c | ('<>:"/\|?*' includes: c) ifTrue: [$_] ifFalse: [c]]) withBlanksTrimmed! !

!ImperiumAccPlota methodsFor: 'preparacao'!
vazio: umLayout
	^(umLayout entidades allSatisfy: [:e | e tipo = 'VIEWPORT']) and: [umLayout entidades size <= 1]! !

!ImperiumAccPlota methodsFor: 'preparacao'!
layoutsEscolhidos: vazios
	| todos |
	escolha ifNil: [^#()].
	todos := self desenho layouts reject: [:l | l nome = 'Model'].
	escolha == #todas ifTrue: [
		^todos reject: [:l | (self vazio: l) and: [vazios add: l nome. true]]].
	^escolha collect: [:n |
		todos detect: [:l | l nome asLowercase = n asLowercase] ifNone: [
			ImperiumErro signal: 'ImperiumAccPlota: layout ' , n printString , ' não existe. Há: ' , ((todos collect: [:l | l nome]) inject: '' into: [:a :b | a isEmpty ifTrue: [b] ifFalse: [a , ', ' , b]])]]! !

!ImperiumAccPlota methodsFor: 'preparacao'!
estiloPadrao
	"desenho em modo de estilo com nome (PSTYLEMODE 0) usa .stb"
	^(self desenho cab: 'PSTYLEMODE' senao: 1) = 0 ifTrue: ['monochrome.stb'] ifFalse: ['monochrome.ctb']! !

!ImperiumAccPlota methodsFor: 'preparacao'!
achaCtb: nomeOuCaminho
	"caminho do arquivo de penas, ou nil"
	(nomeOuCaminho includes: $\) ifTrue: [^nomeOuCaminho asFileEntry exists ifTrue: [nomeOuCaminho]].
	({self pastaDoArquivo} , self class pastasDeEstilos asArray) do: [:p |
		(p , '\' , nomeOuCaminho) asFileEntry exists ifTrue: [^p , '\' , nomeOuCaminho]].
	^nil! !

!ImperiumAccPlota methodsFor: 'preparacao'!
penasDe: item gravada: nome
	| t |
	t := ctb ifNil: [nome isEmpty ifTrue: [self estiloPadrao] ifFalse: [nome]].
	(t includes: $/) ifTrue: [t := t copyReplaceAll: '/' with: '\'].
	item ctb: (t copyFrom: (t lastIndexOf: $\) + 1 to: t size).
	(self achaCtb: t) ifNil: [item falha: 'tabela de penas não encontrada na pasta do DWG nem em Plot Styles: ' , t , ' (use ctb:)']! !

!ImperiumAccPlota methodsFor: 'preparacao'!
escolhePapelDe: item sentido: sim
	"com papel: informado; o lado pedido manda, e o papel vem no lado que existir"
	| n |
	item deitado: sim.
	n := (ImperiumAccPlotaPapel nome: papel deitado: sim) ifNil: [papel].
	(self class existePapel: n) ifFalse: [^ImperiumErro signal: 'ImperiumAccPlota: papel não existe no ' , self class impressora , ': ' , papel , ' (ver ImperiumAccPlota papeis)'].
	item papel: n; esperada: (self folha: (ImperiumAccPlotaPapel medidasDoNome: n) deitada: sim)! !

!ImperiumAccPlota methodsFor: 'preparacao'!
folha: par deitada: sim
	par ifNil: [^nil].
	^sim ifTrue: [{par first max: par second. par first min: par second}] ifFalse: [{par first min: par second. par first max: par second}]! !

!ImperiumAccPlota methodsFor: 'preparacao'!
itemDe: umLayout
	| item mm lado gravado |
	item := ImperiumAccPlotaItem new setNome: umLayout nome.
	mm := umLayout papelMm.
	lado := mm first >= mm second.
	umLayout rotacaoDoPapel \\ 180 = 90 ifTrue: [lado := lado not].
	gravado := self nomeDoPapel: umLayout.
	(gravado notEmpty and: [self class existePapel: gravado]) ifFalse: [ | s medida |
		s := ImperiumAccPlotaPapel maisProximo: mm.
		medida := ImperiumAccPlotaPapel medidaDe: s.
		item avisa: 'papel gravado "' , (gravado isEmpty ifTrue: ['-'] ifFalse: [gravado]) , '" (' , mm first rounded printString , ' x ' , mm second rounded printString , ' mm) não existe no ' , self class impressora , ': usado ' , s.
		((medida first - (mm first min: mm second)) abs max: (medida second - (mm first max: mm second)) abs) > 5
			ifTrue: [item avisa: 'as medidas da folha mudaram: conferir o corte'].
		gravado := ImperiumAccPlotaPapel nome: s deitado: lado].
	papel
		ifNil: [item papel: gravado; deitado: (deitado ifNil: [lado]);
			esperada: (self folha: ((ImperiumAccPlotaPapel medidasDoNome: gravado) ifNil: [mm]) deitada: item deitado)]
		ifNotNil: [self escolhePapelDe: item sentido: (deitado ifNil: [lado])].
	self areaDe: item layout: umLayout gravado: gravado.
	(item area = 'layout' and: [umLayout escala ~= '1:1' and: [escala isNil]]) ifTrue: [item avisa: 'escala gravada ' , umLayout escala , ', plotado em 1:1'].
	(#('layout' 'gravada') includes: item area) & (item deitado ~= lado) ifTrue: [item avisa: 'lado diferente do gravado no layout: a folha pode sair cortada'].
	item area = 'gravada'
		ifTrue: [item escala: 'gravada']
		ifFalse: [item escala: (escala ifNil: [item area = 'layout' ifTrue: ['1:1'] ifFalse: ['ajustar']])].
	(item area = 'janela' and: [item janela isNil]) ifTrue: [
		janela ifNil: [ImperiumErro signal: 'ImperiumAccPlota: área janela pede janela:'].
		item janela: janela].
	self penasDe: item gravada: umLayout ctb.
	^item! !

!ImperiumAccPlota methodsFor: 'preparacao'!
areaDe: item layout: umLayout gravado: papelGravado
	"Layout gravado com área janela, extents etc.: plotar a área layout em 1:1 cortaria a folha. Sem opção nenhuma vale a configuração gravada inteira;
	 com papel, lado, escala ou CTB trocados, a janela gravada (ou extents) ajustada à folha."
	| tipo w |
	area ifNotNil: [^item area: area].
	tipo := umLayout tipoDeArea.
	(tipo = 'layout' or: [tipo isNil]) ifTrue: [
		^item area: ((self mesmaFolha: item papel que: papelGravado) ifTrue: ['layout'] ifFalse: ['extents'])].
	(papel isNil and: [deitado isNil and: [ctb isNil and: [escala isNil and: [umLayout impressora = self class impressora and: [item papel = (self nomeDoPapel: umLayout)]]]]])
		ifTrue: [^item area: 'gravada'].
	tipo = 'window' ifTrue: [
		w := #(48 49 140 141) collect: [:c | umLayout plot: c senao: 0.0].
		((w at: 1) < (w at: 3) and: [(w at: 2) < (w at: 4)]) ifTrue: [^item area: 'janela'; janela: w]].
	item area: 'extents'! !

!ImperiumAccPlota methodsFor: 'preparacao'!
nomeDoPapel: umLayout
	^(umLayout papel collect: [:c | c = $_ ifTrue: [$ ] ifFalse: [c]]) withBlanksTrimmed! !

!ImperiumAccPlota methodsFor: 'preparacao'!
mesmaFolha: a que: b
	| ma mb |
	a = b ifTrue: [^true].
	ma := ImperiumAccPlotaPapel medidasDoNome: a. mb := ImperiumAccPlotaPapel medidasDoNome: b.
	(ma isNil or: [mb isNil]) ifTrue: [^false].
	^((ma first min: ma second) - (mb first min: mb second)) abs < 1 and: [((ma first max: ma second) - (mb first max: mb second)) abs < 1]! !

!ImperiumAccPlota methodsFor: 'preparacao'!
itemDoModel
	| item sim |
	item := ImperiumAccPlotaItem new setNome: 'Model'.
	sim := deitado ifNil: [true].
	papel ifNil: [papel := 'A3'. self escolhePapelDe: item sentido: sim. papel := nil] ifNotNil: [self escolhePapelDe: item sentido: sim].
	item area: 'janela'; janela: model; escala: (escala ifNil: ['ajustar']).
	razao ifNotNil: [ | mm |
		mm := self desenho fatorUnidade first * 1000.0 / razao.
		(self desenho insunits = 0) ifTrue: [item avisa: 'desenho sem unidade: naEscala: contou 1 unidade = 1 m'].
		item escala: (ImperiumLisp real: mm) , ':1'.
		self confereFolha: item milimetros: mm].
	self penasDe: item gravada: ''.
	^item! !

!ImperiumAccPlota methodsFor: 'preparacao'!
confereFolha: item milimetros: mm
	| w h f |
	w := (model at: 3) - (model at: 1) * mm. h := (model at: 4) - (model at: 2) * mm.
	f := item esperada.
	(f notNil and: [w > (f first + 0.5) or: [h > (f second + 0.5)]]) ifTrue: [
		item avisa: 'a janela pede ' , w rounded printString , ' x ' , h rounded printString , ' mm e não cabe na folha']! !

!ImperiumAccPlota methodsFor: 'preparacao'!
nomesDosPdfs: itens
	| usados |
	usados := Set new.
	itens do: [:i | | base c n |
		base := self pastaDeSaida , '\' , self nomeBase , ' - ' , (self seguro: i nome).
		c := base. n := 1.
		[usados includes: c asLowercase] whileTrue: [n := n + 1. c := base , ' (' , n printString , ')'].
		usados add: c asLowercase.
		i pdf: c , '.pdf']! !

!ImperiumAccPlota methodsFor: 'preparacao'!
caminhoDoUnico
	| n |
	unico ifNil: [^nil].
	n := self seguro: unico.
	(n asLowercase endsWith: '.pdf') ifFalse: [n := n , '.pdf'].
	^self pastaDeSaida , '\' , n! !

!ImperiumAccPlota methodsFor: 'preparacao'!
confereSaidas: caminhos
	caminhos do: [:c |
		ImperiumAccoreWin confereSaida: c entradas: {arquivo} permitir: permitirAcervo.
		(substituir not and: [c asFileEntry exists]) ifTrue: [ImperiumErro signal: 'já existe, nada gravado: ' , c , ' (use substituir)']]! !

!ImperiumAccPlota methodsFor: 'preparacao'!
levaApoio: pasta
	"Ao lado da cópia vão as penas, as fontes SHX e os xrefs e imagens de caminho relativo (o AutoCAD procura pelo nome na pasta do desenho)"
	| leva |
	perdidas := OrderedCollection new.
	leva := [:origem | | n |
		n := origem copyFrom: (origem lastIndexOf: $\) + 1 to: origem size.
		(pasta , '\' , n) asFileEntry exists ifFalse: [ImperiumAccoreWin copia: origem para: pasta , '\' , n]].
	#('*.ctb' '*.stb' '*.shx') do: [:f |
		((ImperiumPasta em: self pastaDoArquivo) arquivos: f) do: [:a | leva value: a caminho]].
	(ctb notNil and: [ctb includes: $\]) ifTrue: [leva value: ctb].
	((self desenho xrefs collect: [:b | b caminhoDoXref]) asArray , self desenho imagens asArray) do: [:c | | r |
		(c notNil and: [c notEmpty]) ifTrue: [
			r := self achaReferencia: (c copyReplaceAll: '/' with: '\').
			r
				ifNil: [perdidas add: c]
				ifNotNil: [leva value: r]]]! !

!ImperiumAccPlota methodsFor: 'preparacao'!
achaReferencia: c
	"o caminho gravado; relativo conta da pasta do DWG; por fim, só o nome, ao lado do DWG"
	| base n |
	base := self pastaDoArquivo.
	n := c copyFrom: (c lastIndexOf: $\) + 1 to: c size.
	{((c size > 1 and: [(c at: 2) = $:]) or: [c beginsWith: '\\']) ifTrue: [c] ifFalse: [ImperiumAccoreWin completo: base , '\' , c]. base , '\' , n}
		do: [:x | x asFileEntry exists ifTrue: [^x]].
	^nil! !


"======================== ImperiumAccPlota: script ========================"!

!ImperiumAccPlota methodsFor: 'script'!
linhasDe: item em: pdf
	"Papel, unidade, lado e área sempre explícitos. A área layout não tem [Center] no deslocamento: 0,0."
	| esc sentido trecho |
	item area = 'gravada' ifTrue: [
		^{'(setvar "CTAB" ' , (ImperiumLisp texto: item nome) , ')'.
		'(command "_.-PLOT" "_N" ' , (ImperiumLisp texto: item nome) , ' "" "' , self class impressora , '" ' , (ImperiumLisp caminho: pdf) , ' "_N" "_Y")'}].
	esc := item escala = 'ajustar' ifTrue: ['_F'] ifFalse: [item escala].
	sentido := item deitado ifTrue: ['_L'] ifFalse: ['_P'].
	trecho := item area = 'layout' ifTrue: ['"_L" "' , esc , '" "0,0"'] ifFalse: [
		item area = 'extents' ifTrue: ['"_E" "' , esc , '" "_C"'] ifFalse: [ | j |
			j := item janela.
			'"_W" ''' , (ImperiumLisp ponto: {j at: 1. j at: 2}) , ' ''' , (ImperiumLisp ponto: {j at: 3. j at: 4}) , ' "' , esc , '" "_C"']].
	item nome = 'Model' ifTrue: [
		^{'(setvar "TILEMODE" 1)'. '(command "_.UCS" "_W")'. '(if (/= (getvar "VIEWTWIST") 0.0) (command "_.PLAN" "_W"))'.
		'(command "_.-PLOT" "_Y" "Model" "' , self class impressora , '" ' , (ImperiumLisp texto: item papel) , ' "_M" "' , sentido , '" "_N" ' , trecho ,
			' "_Y" ' , (ImperiumLisp texto: item ctb) , ' "_Y" "_A" ' , (ImperiumLisp caminho: pdf) , ' "_N" "_Y")'}].
	^{'(setvar "CTAB" ' , (ImperiumLisp texto: item nome) , ')'.
	'(command "_.-PLOT" "_Y" ' , (ImperiumLisp texto: item nome) , ' "' , self class impressora , '" ' , (ImperiumLisp texto: item papel) , ' "_M" "' , sentido , '" "_N" ' , trecho ,
		' "_Y" ' , (ImperiumLisp texto: item ctb) , ' "_Y" "_N" "_N" "_N" ' , (ImperiumLisp caminho: pdf) , ' "_N" "_Y")'}! !

!ImperiumAccPlota methodsFor: 'script'!
plota: itens copia: copia pasta: pasta
	"Uma passada do console com todos. Answer a rodada"
	| ls |
	ls := OrderedCollection new.
	ls addAll: ImperiumAccore cabecalho.
	mono ifTrue: [ls addAll: ImperiumLisp base; add: '(cav-mono)'].
	itens do: [:i | ls addAll: (self linhasDe: i em: (self provisorio: i em: pasta))].
	ls addAll: ImperiumAccore rodape.
	^ImperiumAccore rodaCopia: copia linhas: ls tempo: tempo produto: nil! !

!ImperiumAccPlota methodsFor: 'script'!
provisorio: item em: pasta
	"Título do PDF = nome do arquivo na plotagem: por isso já nasce com o nome final"
	^pasta , '\pdf' , (item pdf copyFrom: (item pdf lastIndexOf: $\) to: item pdf size)! !

!ImperiumAccPlota methodsFor: 'script'!
saiu: item em: pasta
	| f |
	f := (self provisorio: item em: pasta) asFileEntry.
	^f exists and: [f fileSize > 1000]! !


"======================== ImperiumAccPlota: roda ========================"!

!ImperiumAccPlota methodsFor: 'executar'!
roda
	"Answer ImperiumAccPlotaRelato"
	| t0 vazios itens uteis h0 pasta copia rodadas pendentes relato i junto |
	t0 := Time primMillisecondClock.
	(escolha isNil and: [model isNil]) ifTrue: [^ImperiumErro signal: 'ImperiumAccPlota: diga o que plotar: todas, layouts: ou model:'].
	(permitirAcervo not and: [ImperiumAccoreWin protegido: self pastaDeSaida]) ifTrue: [
		^ImperiumErro signal: 'RECUSADO: ' , self pastaDeSaida , ' está numa pasta protegida. Grave na pasta de trabalho ou use permitirAcervo.'].
	h0 := ImperiumAccoreWin sha256: arquivo.
	vazios := OrderedCollection new.
	itens := OrderedCollection new.
	model ifNotNil: [itens add: self itemDoModel].
	itens addAll: ((self layoutsEscolhidos: vazios) collect: [:l | self itemDe: l]).
	self nomesDosPdfs: itens.
	junto := self caminhoDoUnico.
	self confereSaidas: ((itens collect: [:x | x pdf]) asArray , (junto ifNil: [#()] ifNotNil: [{junto}])).
	uteis := itens select: [:x | x ok isNil].
	rodadas := OrderedCollection new.
	relato := ImperiumAccPlotaRelato new.
	pasta := ImperiumAccore novaPasta.
	[uteis isEmpty ifFalse: [
		i := arquivo lastIndexOf: $..
		copia := ImperiumAccoreWin copia: arquivo para: pasta , '\entrada' , (arquivo copyFrom: i to: arquivo size) asLowercase.
		self levaApoio: pasta.
		(pasta , '\pdf') asDirectoryEntry assureExistence.
		rodadas add: (self plota: uteis copia: copia pasta: pasta).
		pendentes := uteis reject: [:x | self saiu: x em: pasta].
		"um -PLOT recusado derruba o resto do script: os que faltaram vão um a um"
		(uteis size > 1 and: [rodadas last tempoEsgotado not]) ifTrue: [
			pendentes do: [:x | rodadas add: (self plota: {x} copia: copia pasta: pasta)]].
		self pastaDeSaida asDirectoryEntry assureExistence.
		uteis do: [:x |
			(self saiu: x em: pasta)
				ifTrue: [self entrega: x de: (self provisorio: x em: pasta)]
				ifFalse: [x falha: (self motivoDe: rodadas)]]].
	(junto notNil and: [itens notEmpty and: [itens allSatisfy: [:x | x ok]]]) ifTrue: [ | tmp |
		tmp := pasta , '\_unico.pdf'.
		itens size = 1 ifTrue: [ImperiumAccoreWin copia: itens first pdf para: tmp] ifFalse: [self class une: (itens collect: [:x | x pdf]) em: tmp].
		ImperiumAccoreWin move: tmp para: junto substituindo: substituir.
		relato unico: junto]]
		ensure: [ImperiumAccore apagaPasta: pasta].
	relato setItens: itens asArray vazios: vazios asArray pasta: self pastaDeSaida
		perdidas: (perdidas ifNil: [#()]) intacto: (ImperiumAccoreWin sha256: arquivo) = h0
		erros: (rodadas inject: #() into: [:a :r | a , r erros asArray]).
	(rodadas notEmpty and: [guardaLog or: [relato ok not]]) ifTrue: [relato arquivoLog: (self gravaLog: rodadas)].
	^relato segundos: Time primMillisecondClock - t0 / 1000.0! !

!ImperiumAccPlota methodsFor: 'executar'!
entrega: item de: provisorio
	| p png |
	ImperiumAccoreWin move: provisorio para: item pdf substituindo: substituir.
	item bytes: item pdf asFileEntry fileSize.
	p := ImperiumPdfConfere em: item pdf.
	item folhaMm: (p tamanhoMm: 1).
	item confereFolha.
	dpi ifNil: [^self].
	png := (item pdf copyFrom: 1 to: item pdf size - 4) , '-1.png'.
	item imagem: (p substituir: substituir; permitirAcervo: permitirAcervo; pagina: 1 dpi: dpi em: png)! !

!ImperiumAccPlota methodsFor: 'executar'!
motivoDe: rodadas
	| r |
	r := rodadas last.
	r tempoEsgotado ifTrue: [^'TEMPO ESGOTADO: o console foi encerrado'].
	"papel recusado: a resposta seguinte, _M, cai na linha de comando"
	(r linhasDoLog anySatisfy: [:l | (l includesSubString: 'No Matching Media') or: [l includesSubString: 'Unknown command "M"']]) ifTrue: [^'papel não existe no ' , self class impressora].
	r erros isEmpty ifFalse: [^ImperiumTexto corta: r erros first em: 160].
	^r motivo ifNil: ['o AutoCAD não gravou o PDF']! !

!ImperiumAccPlota methodsFor: 'executar'!
gravaLog: rodadas
	| c |
	c := self pastaDeSaida , '\_logs\' , self nomeBase , '_plota_' , Time primMillisecondClock printString , '.log'.
	(ImperiumArquivo em: c) gravar: (String streamContents: [:s |
		rodadas do: [:r | r linhasDoLog do: [:l | s nextPutAll: l; newLine]] separatedBy: [s nextPutAll: '----------'; newLine]]).
	^c! !

!ImperiumAccPlota methodsFor: 'printing'!
printOn: s
	arquivo ifNil: [^super printOn: s].
	s nextPutAll: 'ImperiumAccPlota '; nextPutAll: arquivo! !


"======================== ImperiumAccPlotaItem ========================"!

!ImperiumAccPlotaItem methodsFor: 'initialization'!
setNome: n
	nome := n. avisos := OrderedCollection new. bytes := 0! !

!ImperiumAccPlotaItem methodsFor: 'acesso'!
nome
	^nome! !

!ImperiumAccPlotaItem methodsFor: 'acesso'!
pdf
	^pdf! !

!ImperiumAccPlotaItem methodsFor: 'acesso'!
pdf: c
	pdf := c! !

!ImperiumAccPlotaItem methodsFor: 'acesso'!
papel
	"o nome dado ao -PLOT"
	^papel! !

!ImperiumAccPlotaItem methodsFor: 'acesso'!
papel: p
	papel := p! !

!ImperiumAccPlotaItem methodsFor: 'acesso'!
deitado
	^deitado! !

!ImperiumAccPlotaItem methodsFor: 'acesso'!
deitado: b
	deitado := b! !

!ImperiumAccPlotaItem methodsFor: 'acesso'!
ctb
	^ctb! !

!ImperiumAccPlotaItem methodsFor: 'acesso'!
ctb: c
	ctb := c! !

!ImperiumAccPlotaItem methodsFor: 'acesso'!
area
	^area! !

!ImperiumAccPlotaItem methodsFor: 'acesso'!
area: a
	area := a! !

!ImperiumAccPlotaItem methodsFor: 'acesso'!
escala
	^escala! !

!ImperiumAccPlotaItem methodsFor: 'acesso'!
escala: e
	escala := e! !

!ImperiumAccPlotaItem methodsFor: 'acesso'!
janela
	^janela! !

!ImperiumAccPlotaItem methodsFor: 'acesso'!
janela: j
	janela := j! !

!ImperiumAccPlotaItem methodsFor: 'acesso'!
esperada
	"{largura. altura} em mm que a folha deve ter"
	^esperada! !

!ImperiumAccPlotaItem methodsFor: 'acesso'!
esperada: par
	esperada := par! !

!ImperiumAccPlotaItem methodsFor: 'acesso'!
folhaMm
	"{largura. altura} medidas no PDF"
	^folhaMm! !

!ImperiumAccPlotaItem methodsFor: 'acesso'!
folhaMm: par
	folhaMm := par! !

!ImperiumAccPlotaItem methodsFor: 'acesso'!
bytes
	^bytes! !

!ImperiumAccPlotaItem methodsFor: 'acesso'!
bytes: n
	bytes := n! !

!ImperiumAccPlotaItem methodsFor: 'acesso'!
imagem
	"ImperiumPdfConfereImagem, se houve png:"
	^imagem! !

!ImperiumAccPlotaItem methodsFor: 'acesso'!
imagem: i
	imagem := i! !

!ImperiumAccPlotaItem methodsFor: 'acesso'!
avisos
	^avisos! !

!ImperiumAccPlotaItem methodsFor: 'acesso'!
avisa: t
	(avisos includes: t) ifFalse: [avisos add: t]! !

!ImperiumAccPlotaItem methodsFor: 'acesso'!
ok
	^ok! !

!ImperiumAccPlotaItem methodsFor: 'acesso'!
motivo
	^motivo! !

!ImperiumAccPlotaItem methodsFor: 'acesso'!
falha: t
	ok := false. motivo := t! !

!ImperiumAccPlotaItem methodsFor: 'acesso'!
confereFolha
	ok := true.
	(esperada notNil and: [(1 to: 2) anySatisfy: [:i | ((esperada at: i) - (folhaMm at: i)) abs > 2]]) ifTrue: [
		self falha: 'folha saiu com ' , folhaMm first printString , ' x ' , folhaMm second printString , ' mm']! !

!ImperiumAccPlotaItem methodsFor: 'printing'!
folha
	"'A2 deitado 594 x 420 mm'"
	| s |
	folhaMm ifNil: [^papel asString].
	s := ImperiumAccPlotaPapel maisProximo: folhaMm.
	ImperiumAccPlotaPapel medidas do: [:m |
		((m second - (folhaMm first min: folhaMm second)) abs + (m third - (folhaMm first max: folhaMm second)) abs) <= 4 ifTrue: [
			^m first , (folhaMm first > folhaMm second ifTrue: [' deitado '] ifFalse: [' em pé ']) , folhaMm first printString , ' x ' , folhaMm second printString , ' mm']].
	^folhaMm first printString , ' x ' , folhaMm second printString , ' mm'! !

!ImperiumAccPlotaItem methodsFor: 'printing'!
printOn: s
	nome ifNil: [^super printOn: s].
	s nextPutAll: (ok == true ifTrue: ['OK '] ifFalse: ['FALHA ']); nextPutAll: nome.
	ok == true
		ifTrue: [s nextPutAll: ': '; nextPutAll: self folha; nextPutAll: ', '; nextPutAll: escala; nextPutAll: ', '; nextPutAll: ctb;
			nextPutAll: ', '; print: (bytes / 1000.0) rounded; nextPutAll: ' kB']
		ifFalse: [s nextPutAll: ': '; nextPutAll: motivo asString].
	avisos do: [:a | s nextPutAll: ' [aviso: '; nextPutAll: a; nextPut: $]]! !


"======================== ImperiumAccPlotaRelato ========================"!

!ImperiumAccPlotaRelato methodsFor: 'initialization'!
setItens: a vazios: v pasta: p perdidas: r intacto: b erros: e
	itens := a. perdidas := r. vazios := v. pasta := p. originalIntacto := b. erros := e! !

!ImperiumAccPlotaRelato methodsFor: 'acesso'!
itens
	^itens! !

!ImperiumAccPlotaRelato methodsFor: 'acesso'!
primeiro
	^itens first! !

!ImperiumAccPlotaRelato methodsFor: 'acesso'!
pdfs
	"caminhos dos que saíram"
	^((itens select: [:i | i ok]) collect: [:i | i pdf]) asArray! !

!ImperiumAccPlotaRelato methodsFor: 'acesso'!
vazios
	"layouts sem nada, não plotados"
	^vazios! !

!ImperiumAccPlotaRelato methodsFor: 'acesso'!
perdidas
	"xrefs e imagens do desenho que não foram achados (não saem no PDF)"
	^perdidas! !

!ImperiumAccPlotaRelato methodsFor: 'acesso'!
unico
	^unico! !

!ImperiumAccPlotaRelato methodsFor: 'acesso'!
unico: c
	unico := c! !

!ImperiumAccPlotaRelato methodsFor: 'acesso'!
segundos
	^segundos! !

!ImperiumAccPlotaRelato methodsFor: 'acesso'!
segundos: n
	segundos := n! !

!ImperiumAccPlotaRelato methodsFor: 'acesso'!
erros
	"linhas de erro do console"
	^erros! !

!ImperiumAccPlotaRelato methodsFor: 'acesso'!
arquivoLog
	^arquivoLog! !

!ImperiumAccPlotaRelato methodsFor: 'acesso'!
arquivoLog: c
	arquivoLog := c! !

!ImperiumAccPlotaRelato methodsFor: 'acesso'!
originalIntacto
	^originalIntacto! !

!ImperiumAccPlotaRelato methodsFor: 'acesso'!
ok
	^itens notEmpty and: [itens allSatisfy: [:i | i ok == true]]! !

!ImperiumAccPlotaRelato methodsFor: 'acesso'!
faltas
	^(itens reject: [:i | i ok == true]) inject: '' into: [:a :i | (a isEmpty ifTrue: [''] ifFalse: [a , '; ']) , i nome , ' (' , i motivo asString , ')']! !

!ImperiumAccPlotaRelato methodsFor: 'acesso'!
tabela
	^ImperiumTabela colunas: #('layout' 'situacao' 'folha' 'papel' 'area' 'escala' 'ctb' 'kB' 'pdf' 'avisos')
		linhas: (itens collect: [:i | {i nome. i ok == true ifTrue: ['OK'] ifFalse: [i motivo]. i folhaMm ifNil: [''] ifNotNil: [i folha]. i papel. i area. i escala. i ctb.
			(i bytes / 1000.0) rounded. i pdf. i avisos inject: '' into: [:a :b | a isEmpty ifTrue: [b] ifFalse: [a , '; ' , b]]}])! !

!ImperiumAccPlotaRelato methodsFor: 'printing'!
printOn: s
	| bons |
	itens ifNil: [^super printOn: s].
	bons := itens select: [:i | i ok == true].
	s nextPutAll: 'ImperiumAccPlota '; print: bons size; nextPut: $/; print: itens size; nextPutAll: ' folhas'.
	bons isEmpty ifFalse: [ | tipos |
		tipos := OrderedCollection new.
		bons do: [:i | (tipos includes: i folha) ifFalse: [tipos add: i folha]].
		s nextPutAll: ' ('. tipos do: [:t | s nextPutAll: t] separatedBy: [s nextPutAll: ', ']. s nextPut: $)].
	s nextPutAll: ', '; nextPutAll: ((((segundos * 10) rounded / 10.0) printString) copyReplaceAll: '.' with: ','); nextPutAll: ' s, original_intacto '; nextPutAll: (originalIntacto ifTrue: ['sim'] ifFalse: ['NÃO']);
		nextPutAll: ', em '; nextPutAll: pasta.
	unico ifNotNil: [s nextPutAll: ', único '; nextPutAll: (unico copyFrom: (unico lastIndexOf: $\) + 1 to: unico size)].
	vazios isEmpty ifFalse: [s nextPutAll: ', vazios: '. vazios do: [:v | s nextPutAll: v] separatedBy: [s nextPutAll: ', ']].
	perdidas isEmpty ifFalse: [s nextPutAll: ', '; print: perdidas size; nextPutAll: ' xref/imagem sem arquivo (ver perdidas)'].
	self ok ifFalse: [s nextPutAll: ' | FALHA: '; nextPutAll: self faltas].
	itens do: [:i | i ok == true ifTrue: [i avisos do: [:a | s nextPutAll: ' | '; nextPutAll: i nome; nextPutAll: ': '; nextPutAll: a]]]! !
