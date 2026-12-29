"Teste do módulo geo: compara com o georref.py e o terreno_offline.py (arquivos de gabarito\, feitos por gabarito\gera_gabarito.py).
 Rodar na imagem com o carrega.st: imperium.sh -bruto -max 0 -f teste.st   (última linha: OK n / FALHA n)
 Tolerâncias: cota, estaca, área e volume 1e-12 relativo (1e-12 m abaixo de 1); translação 1e-6 m; textos e CSVs idênticos byte a byte."
| pasta g ok falhas confere perto erroDe casos p10 terrenos limpeza numeros texto tempos saida bytesDe sorteio ruins raizTemp aberto |
pasta := ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\geo\').
g := pasta , 'gabarito\'.
ok := 0. falhas := OrderedCollection new. tempos := OrderedCollection new.
confere := [:nome :v | v == true ifTrue: [ok := ok + 1] ifFalse: [falhas add: nome]].
perto := [:a :b | (a isNil or: [b isNil]) ifTrue: [a isNil and: [b isNil]] ifFalse: [(a - b) abs <= (1.0e-12 * (b abs max: 1))]].
erroDe := [:bloco | [bloco value. ''] on: Error do: [:x | x return: x messageText]].
bytesDe := [:caminho | caminho asFileEntry binaryContents].

"1. números: leitura (float do Python) e escrita (%.nf)"
numeros := (ImperiumJson ler: (ImperiumArquivo em: g , 'numeros.json') texto) valor.
ruins := numeros reject: [:d | | v |
	v := ImperiumTinUtil numero: (d at: 'texto').
	(ImperiumTinUtil fixo: v casas: 0) = (d at: 'f0') and: [(ImperiumTinUtil fixo: v casas: 3) = (d at: 'f3')
		and: [(ImperiumTinUtil fixo: v casas: 6) = (d at: 'f6') and: [(ImperiumTinUtil fixo: v casas: 10) = (d at: 'f10')]]]].
confere value: 'numeros como o Python (' , ruins size printString , ' diferentes)' value: ruins isEmpty.
confere value: 'numero invalido' value: (#('' 'x' '1.0.2' '1e' '-' '1 2') allSatisfy: [:t | (ImperiumTinUtil numero: t) isNil]).
confere value: 'br com milhar' value: (ImperiumTinUtil br: -1234567.891 casas: 2) = '-1.234.567,89'.

"2. georref: saída de tela inteira (inclui a linha LISP), valores e resíduos"
casos := (ImperiumJson ler: (ImperiumArquivo em: g , 'georref.json') texto) valor.
casos do: [:c | | h |
	h := ImperiumGeorref texto: (c at: 'pares').
	(c at: 'escala') ifNil: [h escalaLivre] ifNotNil: [:e | h escala: e].
	confere value: 'georref texto: ' , (c at: 'nome') value: h relatorio = (c at: 'saida').
	confere value: 'georref valores: ' , (c at: 'nome') value: ((h giro - (c at: 'giro')) abs < 1.0e-10 and: [(h escala - (c at: 'esc')) abs < 1.0e-13
		and: [(h tx - (c at: 'tx')) abs < 1.0e-6 and: [(h ty - (c at: 'ty')) abs < 1.0e-6]]]).
	confere value: 'georref residuos: ' , (c at: 'nome') value: ((1 to: h residuos size) allSatisfy: [:i | ((h residuos at: i) - ((c at: 'res') at: i)) abs < 1.0e-8])].
p10 := ImperiumGeorref texto: (casos first at: 'pares').
confere value: 'giro 2, translacao (10; 5), residuo 0' value: ((p10 giro - 2) abs < 1.0e-12 and: [(p10 tx - 10) abs < 1.0e-12 and: [(p10 ty - 5) abs < 1.0e-12 and: [p10 residuoMaximo < 1.0e-12]]]).
confere value: 'aplica Point' value: ((p10 aplica: 0 @ 0) dist: 10 @ 5) < 1.0e-12.
confere value: 'aplicaTodos texto' value: ((p10 aplicaTodos: '0,0;40,25') size = 2).
confere value: 'pares por associacao' value: (ImperiumGeorref pares: {0 @ 0 -> (10 @ 5). 1 @ 0 -> (11 @ 5)}) lisp = '(cav-georref 0.0000000000 1.000000000000 10.000000 5.000000)'.
confere value: 'par trocado nao e aceitavel' value: (ImperiumGeorref texto: ((casos detect: [:c | (c at: 'nome') = 'par trocado']) at: 'pares')) aceitavel not.
confere value: '1 par recusado' value: ((erroDe value: [ImperiumGeorref texto: '0,0=1,1']) includesSubString: '2 pares').
confere value: 'pares coincidentes' value: ((erroDe value: [(ImperiumGeorref texto: '1,1=1,1;1,1=1,1') giro]) includesSubString: 'coincidentes').

"3. terreno: triângulos, área, cotas ponto a ponto, volumes e CSVs"
raizTemp := ((ImperiumProcesso cmd: 'echo %LOCALAPPDATA%') saida withBlanksTrimmed) , '\imperium_trabalho\imperium_cad\D\teste_' , Time localMillisecondClock printString , '\'.
terrenos := (ImperiumJson ler: (ImperiumArquivo em: g , 'terreno.json') texto) valor.
terrenos do: [:c | | t nome j meus deles v pf bruto dif msLe msPerfil msVolume |
	nome := c at: 'nome'. j := c at: 'json'.
	msLe := [t := ImperiumTin deCsv: g , (c at: 'csv')] timeToRun.
	(c at: 'aresta') ifNotNil: [:m | t arestaMax: m].
	confere value: nome , ': pontos' value: t pontos size = (j at: 'n_pontos').
	confere value: nome , ': quantidade de triangulos' value: t quantosTriangulos = (j at: 'n_triangulos').
	confere value: nome , ': area 2D' value: (perto value: t area2d value: (j at: 'area_2d')).
	confere value: nome , ': malha de Delaunay sem problema' value: t malha problemas = 0.
	nome = 'grade' ifFalse: [
		"na grade regular os 4 cantos estão no mesmo círculo: a diagonal é livre e pode ser outra"
		meus := (t triangulos collect: [:x | | y | y := x asArray copy sort: [:a :b | a < b]. ((y at: 1) * 1048576 + (y at: 2)) * 1048576 + (y at: 3)]) asSet.
		deles := ((c at: 'triangulos') collect: [:y | ((y at: 1) * 1048576 + (y at: 2)) * 1048576 + (y at: 3)]) asSet.
		confere value: nome , ': os mesmos triangulos' value: meus = deles].
	msPerfil := [pf := t perfil: (c at: 'perfil') passo: (c at: 'passo')] timeToRun.
	bruto := c at: 'perfil_bruto'. dif := 0.0.
	confere value: nome , ': estacas' value: pf pontos size = bruto size.
	confere value: nome , ': cotas do perfil' value: ((1 to: bruto size) allSatisfy: [:i | | a b |
		a := pf pontos at: i. b := (bruto at: i) asArray.
		((a at: 4) notNil and: [(b at: 4) notNil]) ifTrue: [dif := dif max: ((a at: 4) - (b at: 4)) abs].
		(1 to: 4) allSatisfy: [:k | perto value: (a at: k) value: (b at: k)]]).
	confere value: nome , ': extensao' value: (perto value: pf extensao value: ((j at: 'perfil') at: 'comprimento')).
	confere value: nome , ': fora da TIN' value: pf semCota = ((j at: 'perfil') at: 'pontos_sem_cota').
	msVolume := 0.
	(c at: 'plano') ifNotNil: [
		msVolume := [v := t volumePlano: (c at: 'plano') poligono: (c at: 'poligono') malha: (c at: 'malha') empolamento: (c at: 'empolamento')] timeToRun.
		v dados keysAndValuesDo: [:k :x | confere value: nome , ': ' , k value: (perto value: x value: ((j at: 'volume') at: k))]].
	saida := t gravaEm: raizTemp , nome.
	confere value: nome , ': pontos.csv identico' value: (bytesDe value: raizTemp , nome , '\pontos.csv') = (bytesDe value: g , nome , '\pontos.csv').
	confere value: nome , ': perfil.csv identico' value: (bytesDe value: raizTemp , nome , '\perfil.csv') = (bytesDe value: g , nome , '\perfil.csv').
	confere value: nome , ': terreno.json legivel' value: ((ImperiumJson ler: (ImperiumArquivo em: raizTemp , nome , '\terreno.json') texto) em: 'n_triangulos') = (j at: 'n_triangulos').
	confere value: nome , ': uma linha' value: ((t printString includes: Character lf) not and: [t printString size < 420]).
	tempos add: nome , ': triangula ' , t milissegundos printString , ' ms (scipy ' , ((c at: 'ms_delaunay') roundTo: 0.1) printString , '), le+triangula ' , msLe printString ,
		', perfil ' , msPerfil printString , ', volume ' , msVolume printString , ' ms; main do Python ' , (c at: 'ms_total') rounded printString , ' ms; maior diferenca de cota ' , dif printString.
	tempos add: '   ' , t printString].

"4. limpeza dos pontos do DWG (coleta do Python)"
limpeza := (ImperiumJson ler: (ImperiumArquivo em: g , 'limpeza.json') texto) valor.
#('com_z0' 'sem_z0') with: #(false true) do: [:k :ig | | r |
	r := ImperiumTin limpa: (limpeza at: 'pontos') ignoraZ0: ig.
	confere value: 'limpa ' , k value: (r collect: [:x | x asArray]) = ((limpeza at: k) asArray collect: [:x | x asArray])].

"5. casos difíceis: grades inteiras pequenas com repetidos, pontos em linha e no mesmo círculo; a área tem de ser a da envoltória"
sorteio := Random seed: 26. ruins := 0.
1 to: 400 do: [:k | | lado pts t ord cadeia area2 unicos |
	lado := 2 + (k \\ 6).
	pts := (1 to: 4 + (k \\ 40)) asArray collect: [:i | {495000.0 + (sorteio next * lado) truncated. 8411000.0 + (sorteio next * lado) truncated. 1.0}].
	unicos := pts asSet size.
	t := [ImperiumTin pontos: pts] on: ImperiumErro do: [:x | x return: nil].
	ord := (pts collect: [:x | {(x at: 1) truncated - 495000. (x at: 2) truncated - 8411000}]) asSet asArray sort: [:a :b | (a at: 1) < (b at: 1) or: [(a at: 1) = (b at: 1) and: [(a at: 2) < (b at: 2)]]].
	area2 := 0.
	{ord. ord reversed} do: [:o |
		cadeia := OrderedCollection new.
		o do: [:x |
			[cadeia size >= 2 and: [ | a b |
				a := cadeia at: cadeia size - 1. b := cadeia last.
				(((b at: 1) - (a at: 1)) * ((x at: 2) - (a at: 2)) - (((b at: 2) - (a at: 2)) * ((x at: 1) - (a at: 1)))) <= 0]] whileTrue: [cadeia removeLast].
			cadeia add: x].
		1 to: cadeia size - 1 do: [:i | area2 := area2 + (((cadeia at: i) at: 1) * ((cadeia at: i + 1) at: 2) - (((cadeia at: i + 1) at: 1) * ((cadeia at: i) at: 2)))]].
	t
		ifNil: [area2 = 0 ifFalse: [ruins := ruins + 1]]
		ifNotNil: [(t malha problemas = 0 and: [(t area2d * 2 - area2) abs < 1.0e-6 and: [t pontos size - t malha repetidos size = unicos]]) ifFalse: [ruins := ruins + 1]]].
confere value: '400 nuvens degeneradas (' , ruins printString , ' com problema)' value: ruins = 0.

"6. erros e guardas"
confere value: 'pontos em linha' value: ((erroDe value: [ImperiumTin pontos: #(#(0 0 1) #(1 1 1) #(2 2 1) #(5 5 1))]) includesSubString: 'mesma reta').
confere value: '2 pontos' value: ((erroDe value: [ImperiumTin pontos: #(#(0 0 1) #(1 1 1))]) includesSubString: '2 pontos').
confere value: 'csv inexistente' value: ((erroDe value: [ImperiumTin deCsv: 'C:\nao\existe.csv']) includesSubString: 'não existe').
aberto := ImperiumTin deCsv: g , 'piramide_2400.csv'.
confere value: 'cota do vertice' value: (aberto cotaX: 495515 y: 8411712) = 10.0.
confere value: 'cota fora' value: (aberto cotaEm: 495600 @ 8411712) isNil.
confere value: 'poligono invalido' value: ((erroDe value: [aberto volumePlano: 0 poligono: '0,0;1,1']) includesSubString: '3 pontos').
confere value: 'nao sobrescreve' value: ((erroDe value: [aberto gravaEm: raizTemp , 'nuvem']) includesSubString: 'já existe').
"pastas protegidas de exemplo, no lugar da variável IMPERIUM_PROTEGIDOS; devolvidas no fim"
ImperiumTinUtil protegidas: #('C:\exemplo\acervo' 'X:\').
#('C:\exemplo\acervo' 'c:/Exemplo/ACERVO/x' 'C:\exemplo\trabalho\..\acervo' 'X:\x' 'C:\exemplo\ACERVO~1') do: [:x |
	confere value: 'acervo recusado: ' , x value: ((erroDe value: [aberto gravaEm: x]) includesSubString: 'RECUSADO')].
confere value: 'pasta de trabalho aceita' value: ((ImperiumTinUtil protegido: 'C:\exemplo\trabalho\x') or: [ImperiumTinUtil protegido: 'C:\exemplo\acervo2\x']) not.
ImperiumTinUtil protegidas: nil.
confere value: 'svg do perfil' value: ([:x | (x beginsWith: '<svg ') and: [(x endsWith: '</svg>') and: [(x includesSubString: 'cota (m)') and: [x includesSubString: 'plano 13,00']]]] value: (ImperiumArquivo em: raizTemp , 'nuvem\perfil.svg') texto withBlanksTrimmed).
confere value: 'gravaLisp' value: ((bytesDe value: (p10 gravaLisp: raizTemp , 'g.lsp')) asString = (p10 lisp , (String with: Character cr with: Character lf))).
confere value: 'gravaLisp nao sobrescreve' value: ((erroDe value: [p10 gravaLisp: raizTemp , 'g.lsp']) includesSubString: 'já existe').

(raizTemp includesSubString: '\imperium_cad\D\teste_') ifTrue: [raizTemp asDirectoryEntry recursiveDelete].
texto := String streamContents: [:s |
	tempos do: [:t | s nextPutAll: t; lf].
	falhas do: [:f | s nextPutAll: 'FALHOU ' , f; lf].
	s nextPutAll: 'OK ' , ok printString , ' / FALHA ' , falhas size printString].
texto
