"Teste dos textos (módulo I): cada item contra o textos.json, os CSV e a tela do dwg_textos.py sobre os mesmos arquivos e opções.
 Uso, numa cópia da imagem com o carrega.st já rodado: imperium.sh -t 900 -max 0 -bruto -f teste.st
 O gabarito (Python, só no teste) roda sozinho quando falta <pasta>\py\<caso>.txt; relatório em %LOCALAPPDATA%\imperium_trabalho\imperium_cad\I\teste\resultado_teste.txt"
| W Tx Pad Json Csv pasta aqui lib lf cr rel nOk nFalha falhas teste py bytes erroDe tempos casos informa porEspaco igualItem linhasDe perto visivel |
W := Smalltalk at: #ImperiumWin32. Tx := Smalltalk at: #ImperiumDwgTextos. Pad := Smalltalk at: #ImperiumDwgTextosPadrao. Json := Smalltalk at: #ImperiumLeitorJson. Csv := Smalltalk at: #ImperiumDxfCsv.
aqui := ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\textos\'). lib := ((ImperiumWin32 variavel: 'IMPERIUM_CAD_PY') ifNil: ['']) , '\'.
pasta := (W variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_cad\I\teste'.
"pastas protegidas de exemplo, no lugar da variável IMPERIUM_PROTEGIDOS; devolvidas no fim"
(Smalltalk at: #ImperiumOda) protegidas: #('C:\exemplo\acervo' 'X:\').
(pasta , '\py') asDirectoryEntry assureExistence.
lf := Character lf. cr := Character cr.
rel := WriteStream on: String new. nOk := 0. nFalha := 0. falhas := OrderedCollection new. tempos := OrderedCollection new. informa := OrderedDictionary new.
teste := [:nome :bloco | | r |
	r := [bloco value] on: Error do: [:e | e return: 'FALHOU: erro ' , e class name , ': ' , (e messageText ifNil: ['']) asString].
	r == true ifTrue: [r := 'igual']. r == false ifTrue: [r := 'FALHOU: diferente'].
	r := r asString.
	(r beginsWith: 'FALHOU')
		ifTrue: [nFalha := nFalha + 1. falhas add: nome , ' -> ' , r. rel nextPutAll: 'FALHA ' , nome , ' -> ' , r; nextPut: lf]
		ifFalse: [nOk := nOk + 1. rel nextPutAll: 'ok ' , nome , ': ' , r; nextPut: lf]].
erroDe := [:bloco | [bloco value. 'sem erro'] on: Error do: [:e | e return: (e messageText ifNil: ['']) asString]].
bytes := [:c | c asFileEntry binaryContents asByteArray].
linhasDe := [:t | ((t reject: [:c | c = cr]) lines reject: [:l | l isEmpty]) asArray].
py := [:args | | r |
	r := ((Smalltalk at: #ImperiumProcesso) programa: 'python' argumentos: {'-X'. 'utf8'} , args) limite: 600; executa.
	r ok ifFalse: [(Smalltalk at: #ImperiumErro) signal: 'python: ' , r erro asString]. r saida].
perto := [:a :b | (a isNumber and: [b isNumber]) ifTrue: [(a - b) abs / ((a abs max: b abs) max: 1) <= 1.0e-9] ifFalse: [a = b]].
"nil se o item é o mesmo; senão o campo diferente. As diferenças conhecidas entram na contagem de informa"
igualItem := [:m :d | | r conta |
	r := nil. conta := [:k | informa at: k put: (informa at: k ifAbsent: [0]) + 1].
	Tx colunas with: m do: [:c :v | | w |
		w := d at: c.
		(r notNil or: [(perto value: v value: w) or: [(c = 'medida' or: [c = 'x' or: [c = 'y']]) and: [v isNumber and: [w isNumber and: [(v - w) abs < 1.0001e-4 and: [c ~= 'medida']]]]]]) ifFalse: [
			(c = 'rotacao' and: [((v - w) abs \\ 360) < 0.011 or: [((v - w) abs \\ 360) > 359.989]]) ifTrue: [conta value: 'mesmo ângulo com outra volta (0 e 360, 270 e -90)'] ifFalse: [
			(c = 'rotacao' and: [w = 0 and: [(d at: 'tipo') = 'MTEXT']]) ifTrue: [conta value: 'MTEXT girado pelo vetor de direção: o Python informa 0'] ifFalse: [
			(c = 'rotacao' and: [(v + w - 180) abs \\ 360 < 0.011]) ifTrue: [conta value: 'texto espelhado: o Python informa o ângulo sem o espelho (180 menos ele)'] ifFalse: [
			(c = 'texto' and: [(w includesSubString: '\U+') and: [v = ((Smalltalk at: #ImperiumDxfTexto) unicode: w)]]) ifTrue: [visivel := visivel + 1. conta value: '\U+XXXX que o ezdxf deixa sem trocar'] ifFalse: [
			(c = 'x' and: [(v + w) abs < 1.0001e-4]) ifTrue: [visivel := visivel + 1. conta value: 'texto espelhado (extrusão -Z): o Python informa o x com o sinal trocado'] ifFalse: [
				r := c , ' ' , v printString , ' x ' , w printString , ' em ' , (d at: 'handle') asString , ' ' , (d at: 'texto')]]]]]]].
	r].
"a ordem dos layouts muda (no Python é a do dicionário do arquivo); dentro de cada um é a mesma"
porEspaco := [:lista :chave | lista asArray sorted: [:a :b | (chave value: a) <= (chave value: b)]].

(pasta , '\quadro.dxf') asFileEntry exists ifFalse: [py value: {aqui , 'gera_teste.py'. pasta}].

"---------- expressão regular contra o re do Python"
teste value: 'expressão regular: re.search(padrão, texto, re.I)' value: [ | j ruins n |
	j := Json ler: (bytes value: pasta , '\padroes.json'). ruins := OrderedCollection new. n := 0.
	(j at: 'padroes') withIndexDo: [:p :i | | x |
		x := Pad de: p.
		(j at: 'textos') withIndexDo: [:t :k |
			n := n + 1. (x casaEm: t) = (((j at: 'casa') at: i) at: k) ifFalse: [ruins add: p -> t]]].
	ruins isEmpty ifTrue: [n printString , ' pares iguais'] ifFalse: ['FALHOU: ' , ruins asArray printString]].
teste value: 'expressão regular: padrão errado dá erro de uma linha' value: [ | r |
	r := #('(ab' 'ab)' '[abc' '*a' 'a{x}' 'a\' '\1' '(?<n>a)' '[z-a]') collect: [:p | erroDe value: [Pad de: p]].
	(r allSatisfy: [:m | (m beginsWith: 'ImperiumDwgTextosPadrao: ') and: [(m includes: lf) not]]) ifTrue: [r size printString , ' recusas'] ifFalse: ['FALHOU: ' , r printString]].
teste value: 'numero:algarismos: como :.4g' value: [ | a |
	a := {0.0. 1.0. 0.012345678. 1.23456. 123.456. 9999.4. 9999.5. 12345.0. 1.0e-5. 0.00012345. -98765.4321. 1.0e10. 3600.0. 0.99996} collect: [:v | Tx numero: v algarismos: 4].
	a = #('0' '1' '0.01235' '1.235' '123.5' '9999' '1e+04' '1.234e+04' '1e-05' '0.0001234' '-9.877e+04' '1e+10' '3600' '1') ifTrue: ['igual em 14 números'] ifFalse: ['FALHOU: ' , a printString]].

"---------- casos: nome, arquivo, opções do Python, as mesmas aqui"
casos := {
	{'casa_t1'. 'casa_t1.dwg'. #(). [:t | t]}.
	{'casa_t2'. 'casa_t2.dwg'. #(). [:t | t]}.
	{'casa_t1_cotas'. 'casa_t1.dwg'. #('--cotas' '--espaco' 'Model'). [:t | t soCotas; espaco: 'Model']}.
	{'casa_t1_busca'. 'casa_t1.dwg'. #('--busca' 'su[ií]te|cozinha|^J[0-9]+$'). [:t | t busca: 'su[ií]te|cozinha|^J[0-9]+$']}.
	{'casa_t1_janela'. 'casa_t1.dwg'. #('--janela' '0,0,12,12' '--linhas' '0.2' '--espaco' 'Model'). [:t | t janela: '0,0,12,12'; espaco: 'Model'. 0.2]}.
	{'casa_t1_layout'. 'casa_t1.dwg'. #('--espaco' 'ARQ-02' '--camadas' '^0\.[12]'). [:t | t espaco: 'ARQ-02'; camadas: '^0\.[12]']}.
	{'varios_busca'. 'casa_t?.dwg'. #('--busca' 'garagem|varanda|planta'). [:t | t busca: 'garagem|varanda|planta']}.
	{'grande'. 'grande.dxf'. #('--busca' 'ponto [0-9]*7 cao'). [:t | t busca: 'ponto [0-9]*7 cao']}.
	{'sint'. 'sint.dxf'. #(). [:t | t]}.
	{'sint_blocos'. 'sint.dxf'. #('--blocos'). [:t | t comBlocos]}.
	{'sint2000'. 'sint2000.dxf'. #(). [:t | t]}.
	{'r12'. 'r12.dxf'. #('--espaco' 'Model'). [:t | t espaco: 'Model']}.
	{'quadro'. 'quadro.dxf'. #('--linhas' '0.15' '--camadas' 'QUADRO'). [:t | t camadas: 'QUADRO'. 0.15]}.
	{'quadro_tudo'. 'quadro.dxf'. #(). [:t | t]}.
	{'quadro_blocos'. 'quadro.dxf'. #('--blocos' '--busca' 'cx.*110|fundo'). [:t | t comBlocos; busca: 'cx.*110|fundo']}}.
casos do: [:c | | nome saida tela tol tx ms j meus deles antes base extra conhecidas |
	nome := c first. saida := pasta , '\py\' , nome. visivel := 0. antes := informa values inject: 0 into: [:t :v | t + v].
	(saida , '.txt') asFileEntry exists ifFalse: [
		tela := py value: {lib , 'dwg_textos.py'. pasta , '\' , c second} , c third , {'--saida'. saida}.
		(saida , '.txt') asFileEntry forceWriteStreamDo: [:s | s nextPutAll: tela]].
	tela := (linhasDe value: (ImperiumArquivo em: saida , '.txt') texto) collect: [:l | | k | k := l findString: ' -> C:'. k = 0 ifTrue: [l] ifFalse: [l copyFrom: 1 to: k - 1]].
	base := ((c second includes: $?) ifTrue: ['varios'] ifFalse: [c second copyFrom: 1 to: c second size - 4]) , ((c third includes: '--busca') ifTrue: ['_busca'] ifFalse: ['']).
	j := Json ler: (bytes value: saida , '\' , base , '_textos.json').
	tx := Tx em: pasta , '\' , c second.
	tol := c fourth value: tx. tol isNumber ifFalse: [tol := nil].
	ms := Time millisecondsToRun: [tx linhas]. tempos add: nome , ' ' , ms printString , ' ms'.
	meus := porEspaco value: tx linhas value: [:l | l second]. deles := porEspaco value: j value: [:d | d at: 'espaco'].
	extra := meus size - deles size.
	nome = 'sint_blocos'
		ifTrue: [
			"INSERT em matriz (3 x 2) de bloco com 2 textos: o Python lê só a primeira cópia; aqui saem as 6"
			teste value: nome , ': itens' value: [ | sobra ruim |
				sobra := OrderedCollection withAll: meus. ruim := nil.
				deles do: [:d | | a | a := sobra detect: [:m | (igualItem value: m value: d) isNil] ifNone: [nil]. a isNil ifTrue: [ruim := ruim ifNil: [d]] ifFalse: [sobra remove: a]].
				informa removeKey: 'mesmo ângulo com outra volta (0 e 360, 270 e -90)' ifAbsent: [].
				(ruim isNil and: [extra = 10 and: [sobra allSatisfy: [:m | m sixth = 'PEÇA']]]) ifTrue: [deles size printString , ' iguais; mais 10 das outras 5 cópias do INSERT em matriz'] ifFalse: ['FALHOU: ' , ruim printString , ' extra ' , extra printString]]]
		ifFalse: [
			teste value: nome , ': itens campo a campo' value: [ | ruim |
				ruim := extra = 0 ifTrue: [nil] ifFalse: ['quantidade ' , meus size printString , ' x ' , deles size printString].
				ruim isNil ifTrue: [meus with: deles do: [:m :d | ruim ifNil: [ruim := igualItem value: m value: d]]].
				ruim isNil ifTrue: [meus size printString , ' itens'] ifFalse: ['FALHOU: ' , ruim]].
			conhecidas := (informa values inject: 0 into: [:t :v | t + v]) - antes.
			conhecidas > 0 ifTrue: [rel nextPutAll: '   (' , nome , ': ' , conhecidas printString , ' diferenças conhecidas; ' , (visivel > 0 ifTrue: ['tela e CSV'] ifFalse: ['textos.csv']) , ' sem comparação)'; nextPut: lf].
			visivel = 0 ifTrue: [
				teste value: nome , ': tela' value: [ | t a b |
					t := linhasDe value: (tol isNil ifTrue: [tx resumo] ifFalse: [tx resumoDoQuadro: tol]).
					"mais de 60 itens em vários layouts: a ordem dos layouts muda o que aparece; confere o rodapé"
					(tx size > 60 and: [tol isNil and: [(c third includes: 'Model') not and: [t ~= tela]]])
						ifTrue: [(t last = tela last) ifTrue: ['rodapé igual'] ifFalse: ['FALHOU: ' , t last , ' x ' , tela last]]
						ifFalse: [
							a := t asSortedCollection asArray. b := tela asSortedCollection asArray.
							a = b ifTrue: [t = tela ifTrue: ['igual, ' , t size printString , ' linhas'] ifFalse: ['mesmas linhas, layouts em outra ordem']] ifFalse: [ | k |
								k := (1 to: (a size min: b size)) detect: [:i | (a at: i) ~= (b at: i)] ifNone: [0]. k = 0 ifTrue: ['FALHOU: ' , a size printString , ' x ' , b size printString] ifFalse: ['FALHOU: ' , (a at: k) , ' x ' , (b at: k)]]]].
				(conhecidas = 0 or: [tol notNil]) ifTrue: [teste value: nome , ': CSV' value: [ | g x y |
					g := tx gravaEm: pasta , '\imperium\' , nome quadro: tol substituindo: true.
					(g allSatisfy: [:f | ((f endsWith: '.json') or: [conhecidas > 0 and: [f endsWith: '_textos.csv']]) or: [
						x := bytes value: f. y := bytes value: saida , ((f copyFrom: (pasta , '\imperium\' , nome) size + 1 to: f size)).
						x = y or: [(x asString lines asSortedCollection asArray) = (y asString lines asSortedCollection asArray)]]])
							ifTrue: ['mesmas linhas em ' , (g size - 1 - (conhecidas sign)) printString , ' CSV'] ifFalse: ['FALHOU: ' , g printString]]].
				teste value: nome , ': json relido' value: [ | r |
					r := Json ler: (bytes value: (tx gravaEm: pasta , '\imperium\' , nome quadro: nil substituindo: true) second).
					(r size = tx size and: [r isEmpty or: [(r last at: 'texto') = (tx linhas last at: 11) and: [r last keys asArray = Tx colunas]]])]]]].

"---------- mensagens soltas e guardas"
teste value: 'arquivo que não abre no meio da lista vai para falhas' value: [ | t |
	(pasta , '\ruim.dxf') asFileEntry forceWriteStreamDo: [:s | s nextPutAll: 'isto não é um DXF'].
	t := (Tx em: {pasta , '\ruim.dxf'. pasta , '\quadro.dxf'. pasta , '\nao_ha.dwg'}) busca: 'caixa'.
	(t size = 5 and: [t falhas size = 2 and: [t resumo lines last includesSubString: '2 arquivo(s) não abriram']]) ifTrue: [t printString] ifFalse: ['FALHOU: ' , t printString]].
teste value: 'um arquivo só: o erro sai' value: [ | m | m := erroDe value: [(Tx em: pasta , '\nao_ha.dwg') size]. (m includesSubString: 'não encontrado') ifTrue: [m] ifFalse: ['FALHOU: ' , m]].
teste value: 'busca com \d (o Python passa o padrão para maiúsculas e lê \D)' value: [
	((Tx em: pasta , '\quadro.dxf' busca: '^\d+,\d\d$') textos) = #('12,50' '3,20')].
teste value: 'trocar a opção refaz a leitura; sobrescritas; quadro: com colunas iguais' value: [ | t a b q |
	t := Tx em: pasta , '\quadro.dxf' busca: 'caixa'. a := t size. b := (t busca: nil; soCotas) size.
	q := ((Tx em: pasta , '\quadro.dxf') camadas: 'QUADRO') quadro: 0.15.
	(a = 5 and: [b = 5 and: [t sobrescritas size = 1 and: [q colunas size = 8 and: [(q coluna: 'col4') = #('QTD' '12,50' '' '3,20')]]]]) ifTrue: ['ok'] ifFalse: ['FALHOU: ' , {a. b. t sobrescritas size. q colunas. q linhas} printString]].
teste value: 'doDesenho: e janela: em lista' value: [ | t |
	t := Tx doDesenho: ((Smalltalk at: #ImperiumDwg) abrir: pasta , '\quadro.dxf'). t janela: {16. -2. -1. 0.12}. t size = 15 ifTrue: ['15'] ifFalse: ['FALHOU: ' , t size printString]].
teste value: 'gravaEm: não sobrescreve e recusa o acervo' value: [ | a b |
	(Tx em: pasta , '\quadro.dxf') gravaEm: pasta , '\imperium\recusa' quadro: nil substituindo: true.
	a := erroDe value: [(Tx em: pasta , '\quadro.dxf') gravaEm: pasta , '\imperium\recusa'].
	b := erroDe value: [(Tx em: pasta , '\quadro.dxf') gravaEm: 'C:\exemplo\acervo'].
	((a includesSubString: 'já existe') and: [(b beginsWith: 'RECUSADO') and: ['C:\exemplo\acervo\quadro_textos.csv' asFileEntry exists not]]) ifTrue: ['duas recusas'] ifFalse: ['FALHOU: ' , a , ' | ' , b]].

"---------- placar"
(Smalltalk at: #ImperiumOda) protegidas: nil.
informa keysAndValuesDo: [:k :v | rel nextPutAll: '   (informativo) ' , k , ': ' , v printString; nextPut: lf].
rel nextPutAll: 'tempos: ' , (', ' join: tempos); nextPut: lf; nextPutAll: 'OK ' , nOk printString , ' / FALHA ' , nFalha printString; nextPut: lf.
(pasta , '\resultado_teste.txt') asFileEntry forceWriteStreamDo: [:s | s nextPutAll: rel contents].
String streamContents: [:s |
	s nextPutAll: 'OK ' , nOk printString , ' / FALHA ' , nFalha printString; nextPut: lf.
	falhas do: [:f | s nextPutAll: 'FALHA ' , (f size > 500 ifTrue: [(f first: 500) , '…'] ifFalse: [f]); nextPut: lf].
	informa keysAndValuesDo: [:k :v | s nextPutAll: '(informativo) ' , k , ': ' , v printString; nextPut: lf].
	s nextPutAll: (', ' join: tempos)]
