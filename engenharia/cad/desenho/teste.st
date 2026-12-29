"Teste do módulo desenho, numa cópia própria da imagem com o carrega.st rodado:
	imperium.sh -bruto -max 0 -t 600 -f teste.st
 Responde uma linha por verificação e o placar OK n / FALHA n. Usa o ezdxf (gabarito.py), o ODA, o accoreconsole (em série) e o poppler."
| aqui k ok falha s checa erroDe py d d2 g r nl pdf txt ler info t bin aud antes z ctx linhas mil tMil regiao esperado h poppler |
aqui := ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\desenho').
k := (ImperiumWin32 variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_cad\M\teste_' , Time primMillisecondClock printString.
"pastas protegidas de exemplo, no lugar da variável IMPERIUM_PROTEGIDOS; devolvidas no fim"
(Smalltalk at: #ImperiumOda) protegidas: #('C:\exemplo\acervo' 'X:\').
(k , '\ação') asDirectoryEntry assureExistence.
s := WriteStream on: (UnicodeString new: 0). ok := 0. falha := 0.
checa := [:n :b | | v |
	v := [b value] on: Error do: [:e | e return: 'ERRO ' , e description asString].
	v == true ifTrue: [ok := ok + 1. s nextPutAll: 'ok     ' , n; newLine]
		ifFalse: [falha := falha + 1. s nextPutAll: 'FALHOU ' , n , ' -> ' , (ImperiumTexto corta: v printString em: 500); newLine]].
erroDe := [:b | [b value. 'sem erro'] on: Error do: [:e | e return: e messageText asString]].
py := [:arqs | | p | p := (ImperiumProcesso programa: 'python' argumentos: {'-B'. '-X'. 'utf8'. aqui , '\gabarito.py'. k , '\g.json'} , arqs) limite: 120; executa.
	p ok ifFalse: [ImperiumErro signal: 'python: ' , (ImperiumTexto corta: p erro em: 300)].
	(ImperiumJson ler: (ImperiumArquivo em: k , '\g.json') texto) dado].
poppler := [:prog :args | ((ImperiumProcesso programa: (ImperiumDesPlota pdfunite copyReplaceAll: 'pdfunite' with: prog) argumentos: args) limite: 60; executa) saida].

"1. contas"
checa value: 'número: 4,68; -0,15; 0,00; 1234,5; 3; sem -0,00' value: [
	{ImperiumDesenho numero: 4.675 casas: 2. ImperiumDesenho numero: -0.15 casas: 2. ImperiumDesenho numero: 0 casas: 2. ImperiumDesenho numero: 1234.5 casas: 1. ImperiumDesenho numero: 3 casas: 0. ImperiumDesenho numero: -0.001 casas: 2. ImperiumDesenho numero: 0.285 casas: 2}
		= #('4,68' '-0,15' '0,00' '1234,5' '3' '0,00' '0,29')].
checa value: 'espessura mais próxima do AutoCAD' value: [(#(0.1 0.2 0.3 0.4 0.6 0.55 5) collect: [:e | ImperiumDesenho espessura: e]) asArray = #(9 20 30 40 60 53 211)].
checa value: 'ângulo de 8 direções' value: [(#(#(1 0) #(1 1) #(0 1) #(-1 1) #(-1 0) #(-1 -1) #(0 -1) #(1 -1)) collect: [:v | (ImperiumDesenho angulo: v first @ v second) rounded]) asArray = #(0 45 90 135 180 225 270 315)].
checa value: 'legível: nunca de cabeça para baixo' value: [(#(0 90 180 270 135 200 359) collect: [:v | (ImperiumDesenho legivel: v) rounded]) asArray = #(0 90 0 90 -45 20 -1)].
regiao := ImperiumDesRegiao new mais: #(#(0 0 9 0.15) #(0 10.85 9 11) #(0 0 0.15 11) #(8.85 0 9 11) #(4.35 0 4.5 11)); menos: #(#(1 0 2 0.15) #(4.35 3 4.5 4)).
checa value: 'região: área conferida à mão' value: [(regiao area - ((9 * 11) - (8.7 * 10.7) + (0.15 * 10.7) - 0.15 - 0.15)) abs < 1.0e-9 or: [regiao area]].
checa value: 'região: 2 vãos abrem os dois ambientes num contorno só' value: [regiao contornos size = 1 or: [regiao contornos size]].
checa value: 'região: anel tem contorno e furo; cantos que só se tocam não se juntam' value: [ | a b |
	a := ImperiumDesRegiao new mais: #(0 0 3 3); menos: #(1 1 2 2). b := ImperiumDesRegiao new mais: #(#(0 0 1 1) #(1 1 2 2)).
	(a contornos collect: [:c | c size]) asArray = #(4 4) and: [a area = 8.0 and: [(b contornos collect: [:c | c size]) asArray = #(4 4) and: [b area = 2.0]]]].
checa value: 'bulge 1 = semicírculo (caixa)' value: [
	((ImperiumDesenho caixaDe: (ImperiumDesPolilinha achata: {0@0. 1@0} bulges: #(1 0) fechada: false)) collect: [:n | (n * 1000) rounded]) asArray = #(0 -500 1000 0)].
checa value: 'padrões do acadiso.pat' value: [(ImperiumDesenho padrao: 'ansi31') asArray first asArray = #(45 0 0 0 3.175) and: [ImperiumDesenho padroes size > 60]].

"2. recusas em uma linha"
d2 := ImperiumDesenho novo: 'm'.
checa value: 'recusas: 16 erros próprios, sem entidade fantasma' value: [ | bs ms |
	bs := {[ImperiumDesenho novo: 'pé']. [d2 modelo camada: 'X']. [d2 modelo texto: 'a' em: 0@0]. [d2 modelo linha: 3 ate: 0@0]. [d2 modelo circulo: 0@0 raio: 0]. [d2 camada: 'a*b' cor: 1]. [d2 camada: 'A' cor: 300].
		[d2 camada: 'A' cor: 1 espessura: 0.1 tipo: 'ZIGUE']. [d2 folha: 'F' formato: 'A5']. [d2 modelo inserir: 'NADA' em: 0@0]. [d2 modelo hachura: #(0 0 1 1) padrao: 'NADA']. [d2 usa: {#nada->'0'}].
		[d2 modelo escala: 0]. [d2 pdf: k , '\x.pdf']. [d2 modelo polilinha: {0@0}]. [d2 modelo retangulo: #(1 2 3)]}.
	ms := bs collect: [:b | erroDe value: b].
	((ms allSatisfy: [:m | (m beginsWith: 'ImperiumDesenho: ') and: [(m includes: Character lf) not]]) and: [d2 modelo itens isEmpty]) or: [ms]].
checa value: 'recusas: cota de comprimento zero e atributo desconhecido saem do desenho' value: [ | m n |
	m := d2 modelo. m escala: 50. d2 bloco: 'B' faz: [:b | b linha: 0@0 ate: 1@0].
	(erroDe value: [m cotaH: 0@0 ate: 0@1 y: 2]) , (erroDe value: [m inserir: 'B' em: 0@0 atributos: {'Q'->'1'}]).
	n := m itens size. n = 0 or: [n]].
checa value: 'acervo recusado' value: [(erroDe value: [d2 dxf: 'C:\exemplo\acervo\x.dxf']) includesSubString: 'RECUSADO'].

"3. desenho completo: conferência própria, DXF e ezdxf"
d := Compiler evaluate: (ImperiumArquivo em: aqui , '\exemplo_completo.st') texto.
checa value: 'exemplo: todos os tipos' value: [
	((d porTipo collect: [:a | a key]) asSortedCollection asArray) = #('ARC' 'CIRCLE' 'DIMENSION' 'ELLIPSE' 'HATCH' 'INSERT' 'LEADER' 'LINE' 'LWPOLYLINE' 'MTEXT' 'POINT' 'SOLID' 'TEXT' 'VIEWPORT') or: [d porTipo]].
checa value: 'exemplo: confere sem achado' value: [d confere linhas isEmpty or: [d confere texto: 10]].
d dxf: k , '\ação\completo.dxf'.
checa value: 'não sobrescreve sem substitui' value: [(erroDe value: [d dxf: k , '\ação\completo.dxf']) includesSubString: 'já existe'].
d dwg: k , '\ação\completo.dwg'.
z := ImperiumDesenho novo: 'cm'. z dxf: k , '\vazio.dxf'.
r := py value: {k , '\ação\completo.dxf'. k , '\vazio.dxf'}.
g := r at: k , '\ação\completo.dxf'.
checa value: 'ezdxf: readfile + audit com 0 erro e 0 conserto' value: [((g at: 'erros') isEmpty and: [(g at: 'consertos') isEmpty]) or: [{g at: 'erros'. g at: 'consertos'}]].
checa value: 'ezdxf: contagem por tipo igual' value: [(d porTipo allSatisfy: [:a | ((g at: 'tipo') at: a key ifAbsent: 0) = a value]) and: [(g at: 'tipo') size = d porTipo size]].
checa value: 'ezdxf: contagem por camada igual' value: [(d porCamada allSatisfy: [:a | ((g at: 'camada') at: a key ifAbsent: 0) = a value]) and: [(g at: 'camada') size = d porCamada size]].
checa value: 'ezdxf: medida calculada = gravada, bloco da cota com 5 ou mais entidades' value: [(((g at: 'cotas') allSatisfy: [:c | (c second - c third) abs < 1.0e-6 and: [c fourth >= 5]]) and: [(g at: 'cotas') size = 27])
	or: [g at: 'cotas']].
checa value: 'ezdxf: camadas com cor, espessura, tipo e plota' value: [ | cs | cs := g at: 'camadas'.
	((cs at: 'GROSSA') asArray = #(6 60 'Continuous' 1 -1) and: [(cs at: 'EIXO') asArray = #(1 9 'TRACO-PONTO' 1 -1) and: [((cs at: 'VIEWPORTS') at: 4) = 0]]) or: [cs]].
checa value: 'ezdxf: papel, CTB e viewports na escala exata e travadas' value: [
	(((g at: 'layouts') collect: [:l | l asArray]) asArray = #(#('Model' '' '') #('ARQ-01' 'ISO_full_bleed_A3_(420.00_x_297.00_MM)' 'monochrome.ctb') #('ARQ-02' 'ISO_full_bleed_A4_(210.00_x_297.00_MM)' 'monochrome.ctb'))
	and: [((g at: 'viewports') collect: [:v | v first]) asArray = #(0.05 0.05 0.025 0.05) and: [(g at: 'viewports') allSatisfy: [:v | (v second bitAnd: 16384) > 0]]]) or: [{g at: 'layouts'. g at: 'viewports'}]].
checa value: 'ezdxf: cores RGB pedidas' value: [(g at: 'cor_rgb') asSortedCollection asArray = ({#(232 140 100). #(150 195 235). #(196 98 72). #(222 196 145)} collect: [:c | c first * 65536 + (c second * 256) + c third]) asSortedCollection asArray].
checa value: 'ezdxf: atributos do carimbo' value: [ | a | a := g at: 'atributos'. (a at: 'NUMERO') = '02/02' and: [(a at: 'ESCALA') = '1:50' and: [(a at: 'TITULO') = 'CORTE AA']]].
checa value: 'ezdxf: textos com acento iguais aos pedidos' value: [ | meus |
	meus := OrderedCollection new.
	{d modelo} , d folhas asArray do: [:e | e itens do: [:i | (i class == ImperiumDesTexto) ifTrue: [meus add: i texto]]].
	meus asBag = (g at: 'textos') asBag or: [(g at: 'textos') first: 10]].
checa value: 'desenho vazio em cm: 0 erro' value: [ | v | v := r at: k , '\vazio.dxf'. (v at: 'erros') isEmpty and: [(v at: 'consertos') isEmpty and: [(v at: 'insunits') = 5]]].

"4. volta pelo leitor do módulo dxf (DXF e DWG gravado pelo accoreconsole)"
ler := ImperiumDwg abrir: k , '\ação\completo.dwg'.
esperado := Bag new. d modelo itens do: [:e | esperado add: e tipoDxf].
checa value: 'DWG relido: model com os mesmos tipos' value: [((ler porTipo allSatisfy: [:a | (esperado occurrencesOf: a key) = a value]) and: [(ler porTipo inject: 0 into: [:x :a | x + a value]) = d modelo itens size]) or: [ler porTipo]].
checa value: 'DWG relido: números das 25 cotas lineares iguais' value: [ | lidas minhas |
	lidas := (((ler tipo: 'DIMENSION') select: [:c | (c em: 70) \\ 8 < 2]) collect: [:c | c textoExibido copyWithout: $ ]) asBag.
	minhas := ((d modelo itens select: [:e | (e isKindOf: ImperiumDesCota) and: [(#('R' 'Ø') includes: (e textoExibido first: 1)) not and: [(e textoExibido includes: $°) not]]]) collect: [:c | c textoExibido copyWithout: $ ]) asBag.
	lidas = minhas or: [{lidas asArray. minhas asArray}]].
checa value: 'DWG relido: caixa do model igual (1 mm)' value: [ | a b | a := (ImperiumDwg abrir: k , '\ação\completo.dxf') caixa. b := ler caixa. ((1 to: 4) allSatisfy: [:i | ((a at: i) - (b at: i)) abs < 0.001]) or: [{a. b}]].

"5. AutoCAD: AUDIT no DXF puro e no DWG; contagem por ssget"
aud := [:arq | | p c x |
	p := ImperiumAccore novaPasta. c := p , '\' , (ImperiumOda nomeDe: arq). ImperiumAccoreWin copia: arq para: c.
	x := [ImperiumAccore rodaCopia: c linhas: ImperiumAccore cabecalho , #('(command "_.AUDIT" "_Y")' '(princ (strcat "\n@@COTAS " (itoa (sslength (ssget "_X" (list (cons 0 "DIMENSION")))))))'
		'(princ (strcat "\n@@TEXTOS " (itoa (sslength (ssget "_X" (list (cons 0 "TEXT")))))))' '(princ (strcat "\n@@HACH " (itoa (sslength (ssget "_X" (list (cons 0 "HATCH")))))))') , ImperiumAccore rodape tempo: 60 produto: nil]
		ensure: [ImperiumAccore apagaPasta: p].
	{x terminou. x linhasDoLog anySatisfy: [:l | l includesSubString: 'Total errors found 0 fixed 0']. x mensagens asArray. x erros asArray}].
esperado := {true. true. {'COTAS ' , (d porTipo detect: [:a | a key = 'DIMENSION']) value printString. 'TEXTOS ' , (d porTipo detect: [:a | a key = 'TEXT']) value printString. 'HACH ' , (d porTipo detect: [:a | a key = 'HATCH']) value printString}. #()}.
#('completo.dxf' 'completo.dwg') do: [:n | | x | x := aud value: k , '\ação\' , n.
	checa value: 'accoreconsole abre ' , n , ', AUDIT 0 erro, contagens iguais' value: [x = esperado or: [x]]].

"6. PDF"
d pdf: {k , '\ação\todas.pdf'. k , '\ação\*_R00.pdf'}.
nl := String newLineString.
info := poppler value: 'pdfinfo' value: {'-f'. '1'. '-l'. '2'. k , '\ação\todas.pdf'}.
checa value: 'PDF único: 2 páginas, A3 paisagem e A4 retrato' value: [(((info includesSubString: 'Page    1 size:  1190') or: [info includesSubString: 'Page    1 size:  1191']) and: [(info includesSubString: 'Page    2 size:  595') and: [info includesSubString: 'x 842']]) or: [info]].
checa value: 'PDF por folha com o nome no lugar do *' value: [(k , '\ação\ARQ-01_R00.pdf') asFileEntry exists and: [(k , '\ação\ARQ-02_R00.pdf') asFileEntry exists]].
txt := poppler value: 'pdftotext' value: {'-layout'. '-enc'. 'UTF-8'. k , '\ação\todas.pdf'. '-'}.
checa value: 'PDF: cotas, acentos e símbolos saem como texto' value: [ | faltam |
	faltam := #('0,85' '2,70' '6,00' '5,70' '36°' 'R 0,60' 'PISO CERÂMICO' 'A = 10,55 m²' 'EDIFICAÇÃO DE EXEMPLO' '±0,00' '+2,80' 'CÓD.' 'área ≥' '0,90 × 2,10' '{entre chaves}' 'barra \ invertida' 'PROJETO ARQUITETÔNICO') reject: [:x | txt includesSubString: x].
	faltam isEmpty or: [faltam]].
checa value: 'nenhuma pasta temporária sobrando' value: [ | p | p := ((ImperiumWin32 variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_cad\desenho') asDirectoryEntry. p exists not or: [p directoryNames isEmpty or: [p directoryNames]]].

"7. os cinco formatos, paisagem e retrato, numa rodada"
z := ImperiumDesenho novo: 'mm'.
#('A0' 'A1' 'A2' 'A3' 'A4') do: [:f | #(false true) do: [:q | (z folha: f , (q ifTrue: ['R'] ifFalse: ['P']) formato: f retrato: q) moldura]].
z pdf: k , '\formatos.pdf'.
info := poppler value: 'pdfinfo' value: {'-f'. '1'. '-l'. '10'. k , '\formatos.pdf'}.
checa value: 'formatos A0 a A4, medida da página até 1 pt' value: [ | medidas alvo |
	medidas := ((info findTokens: String newLineString , Character cr asString) select: [:l | (l beginsWith: 'Page ') and: [l includesSubString: 'size:']]) collect: [:l | | p | p := (l copyFrom: (l indexOf: $:) + 1 to: l size) findTokens: ' '. {p first asNumber. p third asNumber}].
	alvo := (#(#(1189 841) #(841 594) #(594 420) #(420 297) #(297 210)) inject: #() into: [:a :m | a , {m. {m second. m first}}]).
	alvo := {alvo second} , alvo allButFirst. "A0 deitado: papel em pé com giro de 270 graus na página"
	((medidas size = 10 and: [(info findTokens: String newLineString) anySatisfy: [:l | (l includesSubString: 'rot:') and: [l includesSubString: '270']]]) and: [(medidas size = 10 and: [(1 to: 10) allSatisfy: [:i | ((medidas at: i) first - ((alvo at: i) first * 72 / 25.4)) abs < 1.01 and: [((medidas at: i) second - ((alvo at: i) second * 72 / 25.4)) abs < 1.01]]])]) or: [medidas]].

"8. a conferência acha o que foi plantado"
z := ImperiumDesenho novo: 'm'. z camada: 'T' cor: 2.
z modelo camada: 'T'; escala: 50; texto: 'UM' em: 0@0; texto: 'DOIS' em: 0.05@0; texto: 'TRÊS' em: 3@0; linha: 3.05@ -1 ate: 3.05@1; linha: 0@2.5 ate: 9@2.5. (z modelo texto: 'X' em: 5@0) gira: 180.
h := z folha: 'F' formato: 'A4'. h moldura. h linha: 0@0 ate: 50@50. h viewport: #(100 100 200 180) centro: 2@1 escala: 50. h viewport: #(210 100 230 120) centro: 90@90 escala: 50.
checa value: 'confere: 6 defeitos plantados' value: [((z confere coluna: 'problema') asSet asSortedCollection asArray) = #('fora da moldura' 'texto de cabeça para baixo' 'texto sobre linha' 'texto sobre texto' 'viewport corta' 'viewport vazia') or: [z confere texto: 20]].

"9. número da cota estreita não bate em nada"
z := ImperiumDesenho novo: 'm'.
t := z modelo na: 0@0 escala: 50 faz: [:v |
	v cotasX: #(0 0.15 0.3 0.45 0.6 1.5 1.65 4) y: 0 linha: -0.9; cotasX: #(0 0.6 0.75 4) y: 0 linha: -1.4; cotasY: #(0 0.1 0.2 0.35 2) x: 0 linha: -0.9; cotasX: #(0 0.15 0.3 4) y: 2 linha: 2.6].
checa value: 'cadeias apertadas: sem texto sobre texto' value: [((z confere coluna: 'problema') select: [:p | p = 'texto sobre texto']) isEmpty or: [z confere texto: 20]].
z dxf: k , '\cadeias.dxf'.

"9b. defeitos relatados em 27/12/2026: marca da cota, sublinhado, rótulos do carimbo, janela Foreign DWG"
z := ImperiumDesenho novo: 'm'.
z modelo na: 0@0 escala: 50 faz: [:v | v cotasX: #(0 1 1.37 1.75 2.15 3 3.15 3.55 4.2) y: 0 linha: -0.6; cotasX: #(0 4.2) y: 0 linha: -1; cotasY: #(0 0.38 0.8 1.25 3) x: 0 linha: -0.6].
checa value: 'cota estreita no meio da cadeia: nenhum número encosta na marca, e cada um fica no próprio vão' value: [ | fora |
	fora := z modelo itens select: [:c | (#('0,37' '0,38' '0,40' '0,15') includes: c textoExibido) and: [ | q x | q := c textos first first. x := c pontosDeDefinicao.
		(q x between: x first x and: x second x) not and: [(q y between: x first y and: x second y) not]]].
	"a primeira da cadeia vertical (0,38) vai para fora da ponta livre"
	(z confere linhas isEmpty and: [fora size <= 1]) or: [{z confere texto: 20. fora collect: [:c | c textoExibido]}]].
checa value: 'confere acusa o número posto em cima da marca' value: [ | y c |
	y := ImperiumDesenho novo: 'm'.
	y modelo na: 0@0 escala: 50 faz: [:v | c := (v cotasX: #(0 1 1.4 2.4) y: 0 linha: -0.6) second. c textoEm: 1.2@ -0.5125].
	((y confere coluna: 'problema') asArray) = #('texto sobre linha') or: [y confere texto: 9]].
checa value: 'número deslocado da marca do começo quando cabe justo, e fixado ali para o AutoCAD' value: [ | y c |
	y := ImperiumDesenho novo: 'm'.
	y modelo na: 0@0 escala: 50 faz: [:v | c := (v cotasX: #(0 1 1.45 2.4) y: 0 linha: -0.6) second].
	(c cabe and: [c desvio > 0 and: [c noLugarPadrao not and: [c textos first first x > 1.225 and: [y confere linhas isEmpty]]]]) or: [{c desvio. c textos}]].
checa value: 'sublinhado do título livre da cedilha e do g; o confere vê a letra que desce' value: [ | y |
	y := ImperiumDesenho novo: 'm'. y modelo escala: 50; titulo: 'IMPLANTAÇÃO E SEÇÃO gjpqy' escala: 50 em: 0@0.
	y confere linhas isEmpty and: [
		y modelo texto: 'SEÇÃO' em: 5@0 altura: 5; linha: 5@ -0.07 ate: 7@ -0.07; texto: 'SALA' em: 9@0 altura: 5; linha: 9@ -0.07 ate: 11@ -0.07.
		((y confere coluna: 'o que') asArray) = #('SEÇÃO') or: [y confere texto: 9]]].
checa value: 'carimbo: nenhum texto menor que 2,5 mm' value: [ | alturas |
	alturas := ((d achaBloco: 'CARIMBO') itens select: [:e | e isKindOf: ImperiumDesTexto]) collect: [:e | e textos isEmpty ifTrue: [e quadroVisivel third * 2] ifFalse: [e textos first third * 2]].
	(alturas size = 18 and: [alturas min >= 2.5]) or: [alturas]].
checa value: 'dwg: leva a marca Trusted DWG (sem a janela Foreign DWG File); dwgPeloOda: não leva' value: [ | tem |
	d dwgPeloOda: k , '\ação\oda.dwg'.
	tem := [:cam :frase | | bs | bs := ByteArray streamContents: [:w | frase do: [:c | w nextPut: c codePoint; nextPut: 0]].
		((cam asFileEntry binaryContents) indexOfSubCollection: bs startingAt: 1 ifAbsent: [0]) > 0].
	(tem value: k , '\ação\completo.dwg' value: 'Trusted DWG') and: [(tem value: k , '\ação\oda.dwg' value: 'Trusted DWG') not and: [tem value: k , '\ação\oda.dwg' value: 'Open Design Alliance']]].

"10. 1.000 entidades"
mil := ImperiumDesenho novo: 'm'. mil camada: 'A' cor: 1. mil modelo camada: 'A'; escala: 50.
tMil := Time millisecondsToRun: [1 to: 100 do: [:i | | x y m | x := i \\ 10 * 8.0. y := i // 10 * 6.0. m := mil modelo.
	m linha: x@y ate: x+1@y; retangulo: {x. y. x+2. y+1}; circulo: x@y raio: 0.5; arco: x@y raio: 0.7 de: 10 ate: 80; texto: 'Área ' , i printString em: x@(y+2); texto: 'x' em: x@(y+3) altura: 3.5 alinha: #meio;
		cotaH: x@y ate: x+2@y y: y-1; hachura: {x. y. x+1. y+1} cor: #(10 20 30); linha: x@y ate: x@(y+1); elipse: x@y raioX: 1 raioY: 0.5]].
t := Time millisecondsToRun: [mil dxf: k , '\mil.dxf'].
checa value: '1.000 entidades: criar em ' , tMil printString , ' ms, gravar em ' , t printString , ' ms (menos de 1 s)' value: [mil modelo itens size = 1000 and: [t < 1000]].
checa value: '1.000 entidades: ezdxf sem erro e 1.000 lidas' value: [ | x | x := (py value: {k , '\mil.dxf'. k , '\cadeias.dxf'}) at: k , '\mil.dxf'. (x at: 'erros') isEmpty and: [((x at: 'tipo') values inject: 0 into: [:a :b | a + b]) = 1000]].

"11. exemplos.txt: mesma resposta"
ctx := Dictionary new. linhas := OrderedCollection new.
(ImperiumArquivo em: aqui , '\exemplos.txt') texto linesDo: [:l | l isEmpty ifFalse: [linhas add: l]].
Smalltalk at: #ImperiumDesTesteCtx put: ctx.
checa value: 'exemplos.txt (' , (linhas size // 2) printString , ' expressões)' value: [ | dif |
	dif := OrderedCollection new.
	1 to: linhas size by: 2 do: [:i | | x l |
		l := linhas at: i.
		x := [(Compiler evaluate: '[:ctx :d :m | | f r v | f := d folhas isEmpty ifFalse: [d folhas first]. r := ctx at: ''r'' ifAbsent: nil. v := ctx at: ''v'' ifAbsent: nil. ctx at: ''q'' put: ([' , l , '] value). ctx at: ''r'' put: r; at: ''v'' put: v. ctx at: ''q'']')
			value: ctx value: (ctx at: 'd' ifAbsentPut: [ | n | n := ImperiumDesenho novo: 'm'. n camada: 'PAREDE' cor: 6 espessura: 0.6; camada: 'TEXTO' cor: 2 espessura: 0.2; camada: 'COR' cor: 8. n]) value: (ctx at: 'd') modelo]
			on: Error do: [:e | e return: 'ERRO: ' , e messageText asString].
		x := (x isString and: [x beginsWith: 'ERRO']) ifTrue: [x] ifFalse: [x printString copyReplaceAll: nl with: ' / '].
		('    ' , x) = (linhas at: i + 1) ifFalse: [dif add: l , ' -> ' , x]].
	dif isEmpty or: [dif]].
Smalltalk removeKey: #ImperiumDesTesteCtx.
checa value: 'FILEDIA = 1' value: [ImperiumAccore filedia asArray allSatisfy: [:x | x = 1 or: [x isNil]]].
(Smalltalk at: #ImperiumOda) protegidas: nil.
s nextPutAll: 'OK ' , ok printString , ' / FALHA ' , falha printString , '   (arquivos em ' , k , ')'.
s contents
