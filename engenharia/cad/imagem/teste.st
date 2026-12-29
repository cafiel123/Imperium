"Teste da imagem de conferência (módulo J) contra o dwg_imagem.py: tamanho da página e do PNG, enquadramento, posição de cada traço (pixel a pixel, os dois PDFs pelo mesmo pdftoppm), comprimento e área por cor, opções, recusas.
 Uso, numa cópia da imagem com o carrega.st já rodado: imperium.sh -t 900 -max 0 -bruto -f teste.st
 O gabarito (Python, só no teste) roda sozinho quando falta o arquivo em <pasta>\py; relatório em %LOCALAPPDATA%\imperium_trabalho\imperium_cad\J\teste\resultado_teste.txt"
| W Img Json Proc pasta aqui lib lf rel nOk nFalha falhas teste py erroDe casos roda faltam pdfs mapa solta med tempos medidas aplica ppm |
W := Smalltalk at: #ImperiumWin32. Img := Smalltalk at: #ImperiumDwgImagem. Json := Smalltalk at: #ImperiumLeitorJson. Proc := Smalltalk at: #ImperiumProcesso.
aqui := ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\imagem\'). lib := ((ImperiumWin32 variavel: 'IMPERIUM_CAD_PY') ifNil: ['']) , ''.
pasta := (W variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_cad\J\teste\'.
"pastas protegidas de exemplo, no lugar da variável IMPERIUM_PROTEGIDOS; devolvidas no fim"
(Smalltalk at: #ImperiumOda) protegidas: #('C:\exemplo\acervo' 'X:\').
#('py' 'imperium') do: [:x | (pasta , x) asDirectoryEntry assureExistence].
lf := Character lf. rel := WriteStream on: String new. nOk := 0. nFalha := 0. falhas := OrderedCollection new. tempos := OrderedCollection new.
teste := [:nome :bloco | | r |
	r := [bloco value] on: Error do: [:e | e return: 'FALHOU: erro ' , e class name , ': ' , (e messageText ifNil: ['']) asString].
	r == true ifTrue: [r := 'certo']. r == false ifTrue: [r := 'FALHOU: diferente'].
	r := r asString.
	(r beginsWith: 'FALHOU')
		ifTrue: [nFalha := nFalha + 1. falhas add: nome , ' -> ' , r. rel nextPutAll: 'FALHA ' , nome , ' -> ' , r; nextPut: lf]
		ifFalse: [nOk := nOk + 1. rel nextPutAll: 'ok ' , nome , ': ' , r; nextPut: lf]].
erroDe := [:bloco | [bloco value. 'sem erro'] on: Error do: [:e | e return: (e messageText ifNil: ['']) asString]].
py := [:args | | r |
	r := (Proc programa: 'python' argumentos: {'-X'. 'utf8'. aqui , 'gabarito.py'} , args) limite: 600; executa.
	r ok ifFalse: [(Smalltalk at: #ImperiumErro) signal: 'python: ' , r erro asString]. r saida].

"---------- casos: {nome. desenho. opções do Python. as mesmas em Smalltalk. tolerância de tinta sem par (por mil)}. m no nome = tudo em preto"
casos := {
	{'t1_model_m'. 'casa_t1.dwg'. #('--mono'). [:i | i mono]. 3}.
	{'t2_arq01_m'. 'casa_t2.dwg'. #('--espaco' 'ARQ-01' '--mono'). [:i | i espaco: 'ARQ-01'; mono]. 3}.
	{'t1_arq02_m'. 'casa_t1.dwg'. #('--espaco' 'ARQ-02' '--mono'). [:i | i espaco: 'ARQ-02'; mono]. 3}.
	{'t2_janela_m'. 'casa_t2.dwg'. #('--janela' '0,0,6,5' '--mono'). [:i | i janela: '0,0,6,5'; mono]. 3}.
	{'t1_texto_m'. 'casa_t1.dwg'. #('--texto' 'cozinha' '--tamanho' '6,5' '--mono'). [:i | i texto: 'cozinha' tamanho: '6,5'; mono]. 3}.
	{'t1_papel_m'. 'casa_t1.dwg'. #('--janela=-1,-1,10,12' '--papel' '165,195' '--px' '1000' '--mono'). [:i | i janela: #(10 12 -1 -1); papel: '165,195'; px: 1000; mono]. 3}.
	{'t1_camadas'. 'casa_t1.dwg'. #('--camadas' 'HACHURA|0\.60'). [:i | i camadas: 'HACHURA|0\.60']. 3}.
	{'t1_ocultar'. 'casa_t1.dwg'. #('--ocultar' '0\.[12]0'). [:i | i ocultar: '0\.[12]0']. 3}.
	{'t1_espessura_m'. 'casa_t1.dwg'. #('--espaco' 'ARQ-01' '--espessura' '--mono'). [:i | i espaco: 'ARQ-01'; espessuras; mono]. 3}.
	{'grande_m'. 'grande.dxf'. #('--janela' '0,0,40,30' '--mono'). [:i | i janela: '0,0,40,30'; mono]. nil}.
	{'imagem_m'. 'imagem.dxf'. #('--mono'). [:i | i mono]. 5}.
	{'imagem_folha_m'. 'imagem.dxf'. #('--espaco' 'Layout1' '--mono'). [:i | i espaco: 'Layout1'; mono]. 5}.
	{'imagem_cor'. 'imagem.dxf'. #(). [:i | i]. nil}.
	{'imagem_preto'. 'imagem.dxf'. #('--fundo' 'preto'). [:i | i fundoPreto]. nil}}.
(pasta , 'imagem.dxf') asFileEntry exists ifFalse: [(Proc python: 'import sys,runpy; sys.argv=[''x'',r''' , (pasta allButLast) , ''']; runpy.run_path(r''' , aqui , 'gera_teste.py'')')].
teste value: 'desenhos de teste no lugar' value: [ | f | f := casos reject: [:c | (pasta , c second) asFileEntry exists]. f isEmpty ifTrue: [casos size printString , ' casos'] ifFalse: ['FALHOU: falta ' , f first second]].

"---------- gabarito: um PDF por caso e o PNG de seis"
ppm := #('t1_model_m' 't2_arq01_m' 't1_papel_m' 't1_texto_m' 'imagem_cor' 'imagem_folha_m').
faltam := OrderedCollection new.
casos do: [:c | ({'.pdf'} , ((ppm includes: c first) ifTrue: [{'.png'}] ifFalse: [#()])) do: [:x | | s |
	s := pasta , 'py\' , c first , x.
	s asFileEntry exists ifFalse: [faltam add: ((String with: Character tab) join: {pasta , c second} , c third , {'-o'. s})]]].
faltam isEmpty ifFalse: [
	(pasta , 'casos.txt') asFileEntry forceWriteStreamDo: [:s | faltam do: [:l | s nextPutAll: l; nextPut: lf]].
	py value: {'roda'. lib. pasta , 'casos.txt'}].

"---------- as mesmas em Smalltalk"
roda := [:c :x | | i | i := (Img de: pasta , c second) substitui. c fourth value: i. i gravaEm: pasta , 'imperium\' , c first , x. i].
casos do: [:c | | i | teste value: c first , ': grava o PDF' value: [i := roda value: c value: '.pdf'. tempos add: c first -> i naoDesenhados. i printString]. i := nil. Smalltalk garbageCollect].
ppm do: [:n | | c i b1 b2 dim |
	c := casos detect: [:x | x first = n].
	dim := [:a | | b | b := a asFileEntry binaryContents asByteArray. {((b at: 17) * 256 + (b at: 18)) * 65536 + ((b at: 19) * 256) + (b at: 20). ((b at: 21) * 256 + (b at: 22)) * 65536 + ((b at: 23) * 256) + (b at: 24)}].
	teste value: n , ': PNG do mesmo tamanho' value: [
		i := roda value: c value: '.png'. b1 := dim value: pasta , 'imperium\' , n , '.png'. b2 := dim value: pasta , 'py\' , n , '.png'.
		(b1 = b2 and: [b1 = i tamanhoPx]) ifTrue: [b1 printString] ifFalse: ['FALHOU: ' , b1 printString , ' x ' , b2 printString , ' x ' , i tamanhoPx printString]]].

"---------- posição da tinta: os dois PDFs em cinza a 100 dpi; tinta sem par a até 2 pixels"
mapa := [:a | | b k n v |
	(Proc programa: ((Smalltalk at: #ImperiumCaminho) executavel: 'pdftoppm') argumentos: {'-r'. '100'. '-gray'. '-singlefile'. a. pasta , 'imperium\~m'}) limite: 120; executa.
	b := (pasta , 'imperium\~m.pgm') asFileEntry binaryContents asByteArray. (pasta , 'imperium\~m.pgm') asFileEntry delete.
	"P5 largura altura 255"
	v := OrderedCollection new. k := 4. n := 0.
	[v size < 3] whileTrue: [(b at: k) > 47 ifTrue: [n := n * 10 + (b at: k) - 48] ifFalse: [v add: n. n := 0]. k := k + 1].
	{v first. v second. b copyFrom: k to: b size}].
solta := [:p :q | | w h a b total so |
	w := p first. h := p second. a := p third. b := q third. total := so := 0.
	1 to: a size do: [:i |
		(a at: i) < 160 ifTrue: [
			total := total + 1.
			(b at: i) < 235 ifFalse: [ | x y achou |
				x := i - 1 \\ w. y := i - 1 // w. achou := false.
				(y - 2 max: 0) to: (y + 2 min: h - 1) do: [:yy | (x - 2 max: 0) to: (x + 2 min: w - 1) do: [:xx | (b at: yy * w + xx + 1) < 235 ifTrue: [achou := true]]].
				achou ifFalse: [so := so + 1]]]].
	{so. total}].
casos do: [:c | c fifth ifNotNil: [:tol |
	teste value: c first , ': mesma tinta no mesmo lugar' value: [ | a b x y |
		a := mapa value: pasta , 'imperium\' , c first , '.pdf'. b := mapa value: pasta , 'py\' , c first , '.pdf'.
		(a first: 2) = (b first: 2)
			ifFalse: ['FALHOU: página ' , (a first: 2) printString , ' x ' , (b first: 2) printString]
			ifTrue: [
				x := solta value: a value: b. y := solta value: b value: a.
				((x first * 1000 <= (x second * tol)) and: [y first * 1000 <= (y second * tol) and: [x second > 500]])
					ifTrue: [x second printString , ' pixels; sem par: ' , x first printString , ' aqui, ' , y first printString , ' no Python']
					ifFalse: ['FALHOU: sem par ' , x printString , ' aqui, ' , y printString , ' no Python']]]]].

"---------- por cor: caixa e comprimento dos traços, caixa e área dos cheios, lidos dos dois PDFs pelo mesmo leitor"
med := [:nomes | | f |
	f := pasta , 'imperium\mede.json'.
	py value: {'mede'. f} , nomes.
	Json ler: f asFileEntry binaryContents asByteArray].
medidas := {med value: (casos collect: [:c | pasta , 'imperium\' , c first , '.pdf']). med value: (casos collect: [:c | pasta , 'py\' , c first , '.pdf'])}.
casos do: [:c | | a b |
	a := medidas first at: c first , '.pdf'. b := medidas second at: c first , '.pdf'.
	teste value: c first , ': página em pontos' value: [(a at: 'pagina') = (b at: 'pagina') ifTrue: [(a at: 'pagina') printString] ifFalse: ['FALHOU: ' , (a at: 'pagina') printString , ' x ' , (b at: 'pagina') printString]]].
"t = traço, c = cheio, b = só a caixa do cheio (letra: a área sai somada de outro jeito em cada PDF)"
#(#('imagem_cor' #('bf00ff') #('b')) #('t1_camadas' #('e88c64') #('c')) #('t1_ocultar' #('e88c64' '00ffff' 'ff00ff') #('c' 't'))
	#('imagem_cor' #('ff7f00' 'ffff00' '00ffff') #('c')) #('imagem_preto' #('ff7f00' 'ffff00' '00ffff') #('c'))) do: [:k |
	k second do: [:cor | k third do: [:oque |
		teste value: k first , ', cor ' , cor , (oque = 't' ifTrue: [': caixa e comprimento do traço'] ifFalse: [': caixa e área do preenchimento']) value: [ | a b d j |
			j := oque = 't' ifTrue: [1] ifFalse: [4].
			a := (((medidas first at: k first , '.pdf') at: 'cores') at: cor). b := (((medidas second at: k first , '.pdf') at: 'cores') at: cor).
			(a at: j) isNil & (b at: j) isNil
				ifTrue: ['nada nos dois']
				ifFalse: [
					d := (1 to: 4) inject: 0 into: [:m :q | m max: (((a at: j) at: q) - ((b at: j) at: q)) abs].
					(d < (oque = 'b' ifTrue: [0.2] ifFalse: [0.15]) and: [oque = 'b' or: [((a at: j + 1) - (b at: j + 1)) abs <= ((b at: j + 1) * 0.004 max: 0.5)]])
						ifTrue: ['caixa a ' , ((Smalltalk at: #ImperiumDxfCsv) curto: d) , ' pt, ' , ((Smalltalk at: #ImperiumDxfCsv) curto: (a at: j + 1)) , ' x ' , ((Smalltalk at: #ImperiumDxfCsv) curto: (b at: j + 1))]
						ifFalse: ['FALHOU: ' , (a copyFrom: j to: j + 2) printString , ' x ' , (b copyFrom: j to: j + 2) printString]]]]]].

"---------- o que aqui é melhor que o gabarito, e recusas"
teste value: 'camada de cor 7 sai preta no papel branco, aqui e no Python' value: [ | a b |
	a := ((medidas first at: 'imagem_cor.pdf') at: 'cores') at: '000000' ifAbsent: [nil]. b := ((medidas second at: 'imagem_cor.pdf') at: 'cores') at: '000000' ifAbsent: [nil].
	(a notNil and: [(a at: 2) > 100 and: [b notNil and: [(b at: 1) notNil and: [(b at: 2) > 100]]]]) ifTrue: [(a at: 2) rounded printString , ' pt de traço preto; no Python, ' , (b at: 2) rounded printString] ifFalse: ['FALHOU: ' , a printString , b printString]].
teste value: 'nada ficou sem desenhar no sintético' value: [ | i | i := (tempos detect: [:t | t key = 'imagem_m']) value. i isEmpty ifTrue: ['lista vazia'] ifFalse: ['FALHOU: ' , i printString]].
teste value: 'bloco sem definição não derruba a imagem (o dwg_imagem.py para com erro)' value: [ | i |
	i := (Img de: pasta , 'sint.dxf') substitui; gravaEm: pasta , 'imperium\sint.png'; yourself.
	(i naoDesenhados anySatisfy: [:a | a key = 'INSERT sem definição']) ifTrue: [i printString] ifFalse: ['FALHOU: ' , i printString]].
teste value: 'R12 sem layout' value: [((Img de: pasta , 'r12.dxf') substitui; gravaEm: pasta , 'imperium\r12.png'; yourself) printString].
teste value: 'não sobrescreve sem substitui' value: [ | m | m := erroDe value: [(Img de: pasta , 'imagem.dxf') gravaEm: pasta , 'imperium\imagem_m.pdf']. (m includesSubString: 'já existe') ifTrue: [m] ifFalse: ['FALHOU: ' , m]].
#('C:\exemplo\acervo\x.png' 'X:\x.pdf') do: [:s | teste value: 'recusa o acervo: ' , s value: [ | m |
	m := erroDe value: [(Img de: pasta , 'imagem.dxf') gravaEm: s]. ((m beginsWith: 'RECUSADO') and: [s asFileEntry exists not]) ifTrue: ['recusou'] ifFalse: ['FALHOU: ' , m]]].
{{'texto que não há'. [:i | (i texto: 'zzz') gravaEm: pasta , 'imperium\x.png']. 'não encontrado em Model'}. {'prancha que não há'. [:i | (i espaco: 'ZZ') gravaEm: pasta , 'imperium\x.png']. 'não existe. Há: Model'}.
	{'extensão que não é png nem pdf'. [:i | i gravaEm: pasta , 'imperium\x.jpg']. '.png ou .pdf'}. {'janela com três números'. [:i | i janela: '1,2,3'; yourself]. 'espera x1,y1,x2,y2'}. {'regex com erro'. [:i | i camadas: '(a']. 'parêntese'}} do: [:k |
	teste value: 'erro de uma linha: ' , k first value: [ | m | m := erroDe value: [k second value: (Img de: pasta , 'imagem.dxf')]. ((m includesSubString: k third) and: [(m includes: lf) not]) ifTrue: [m] ifFalse: ['FALHOU: ' , m]]].
teste value: 'nenhum temporário na pasta' value: [ | l | l := (((Smalltalk at: #ImperiumPasta) em: pasta , 'imperium') arquivos: '*~*') nomes. l isEmpty ifTrue: ['limpa'] ifFalse: ['FALHOU: ' , l printString]].
teste value: 'desenho de origem intacto' value: [ | a b |
	a := (Smalltalk at: #ImperiumHash) arquivo: pasta , 'casa_t1.dwg'. b := (Smalltalk at: #ImperiumHash) arquivo: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\casa_autocad\metodo_antigo\CASA_ARQ_R00.dwg'). a = b].

(Smalltalk at: #ImperiumOda) protegidas: nil.
rel nextPutAll: 'OK ' , nOk printString , ' / FALHA ' , nFalha printString; nextPut: lf.
(pasta , 'resultado_teste.txt') asFileEntry forceWriteStreamDo: [:s | s nextPutAll: rel contents].
String streamContents: [:s |
	s nextPutAll: 'OK ' , nOk printString , ' / FALHA ' , nFalha printString; nextPut: lf.
	falhas do: [:f | s nextPutAll: 'FALHA ' , (f size > 400 ifTrue: [(f first: 400) , '…'] ifFalse: [f]); nextPut: lf]]
