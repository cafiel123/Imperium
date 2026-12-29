"Teste do módulo C (pdf): cada função contra o pdf_confere.py nos mesmos arquivos. Roda no servidor da cópia da imagem, depois do carrega.st:
   imperium.sh -t 600 -max 0 -bruto -f ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\pdf\teste.st')
 Trabalha em %LOCALAPPDATA%\imperium_trabalho\imperium_cad\C\teste\<rodada>; as pastas de entrega da casa são só lidas.
 O Python aqui é só gabarito (pdf_confere.py e uma conferência de pixels e regiões com Pillow, numpy e scipy). Python que falha = FALHA do teste."
| P G base casa py nl ok falha linhas teste confere erroDe originais copia pdfs rodaPy numeros caixasPy ilha comparaDiff tPy tSt mini a b roda tem |
P := Smalltalk at: #ImperiumPdfConfere. G := Smalltalk at: #ImperiumPdfConfereGuarda.
"pastas protegidas de exemplo, no lugar da variável IMPERIUM_PROTEGIDOS; devolvidas no fim"
G protegidas: #('C:\exemplo\acervo' 'X:\').
casa := ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\casa_autocad\').
py := ((ImperiumWin32 variavel: 'IMPERIUM_CAD_PY') ifNil: ['']) , '\pdf_confere.py'.
nl := String with: Character lf.
base := (ImperiumWin32 variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_cad\C\teste\rodada_' , ((DateAndTime now printString copyFrom: 1 to: 19) copyReplaceAll: ':' with: '-').
#('antigo' 'imperium' 'python' 'smalltalk' 'pasta com ação') do: [:d | (base , '\' , d) asDirectoryEntry assureExistence].
ok := falha := 0. linhas := OrderedCollection new. tPy := Dictionary new. tSt := Dictionary new.
confere := [:condicao :detalhe | (condicao ifTrue: [''] ifFalse: ['FALHOU: ']) , detalhe asString].
teste := [:nome :bloco | | r |
	r := [bloco value] on: Error do: [:e | e return: 'FALHOU: erro: ' , e class name , ' ' , e description].
	(r beginsWith: 'FALHOU')
		ifTrue: [falha := falha + 1. linhas add: 'FALHA ' , nome , ': ' , (r copyFrom: 9 to: r size)]
		ifFalse: [ok := ok + 1. linhas add: 'ok ' , nome , ': ' , r]].
erroDe := [:bloco | [bloco value. 'NENHUM ERRO'] on: ImperiumErro do: [:e | e return: e messageText]].
"python comum, sem o -I do ImperiumProcesso python: (scipy está na pasta do usuário)"
roda := [:args | (ImperiumProcesso programa: 'python' argumentos: #('-X' 'utf8') , args) limite: 300; executa].
tem := [:texto :parte | texto includesSubstring: parte caseSensitive: true].
rodaPy := [:chave :args | | r |
	r := roda value: {py} , args.
	r ok ifFalse: [self error: 'pdf_confere.py falhou: ' , r erro].
	tPy at: chave put: (tPy at: chave ifAbsent: [0]) + r duracaoMs. r saida].
"números de px do texto do Python: ': N px só no ANTES (vermelho), M px só no DEPOIS'"
numeros := [:texto | | t i |
	t := texto findTokens: ' ,' , nl. i := (1 to: t size) select: [:k | (t at: k) = 'px' and: [k < t size and: [(t at: k + 1) = 'só']]].
	i asArray collect: [:k | (t at: k - 1) asNumber]].
caixasPy := [:texto | (texto findTokens: nl) asArray select: [:l | tem value: l value: 'alterada: caixa'] thenCollect: [:l | (l findTokens: ' ') at: 4]].
"Conferência independente: pixels iguais entre as duas imagens e todas as regiões (não só as 12 que o script imprime)."
ilha := 'import sys
import numpy as np
from PIL import Image
from scipy import ndimage
a = np.asarray(Image.open(sys.argv[1]).convert("RGB")).astype(int)
b = np.asarray(Image.open(sys.argv[2]).convert("RGB")).astype(int)
r = int(sys.argv[3])
dif = -1 if a.shape != b.shape else int((a != b).any(axis=-1).sum())
m = (a[:, :, 0] != a[:, :, 1]) | (a[:, :, 1] != a[:, :, 2])
n = 0
cs = []
if m.any():
    lab, n = ndimage.label(ndimage.binary_dilation(m, iterations=r))
    cs = sorted((s[1].start, s[0].start, s[1].stop, s[0].stop) for s in ndimage.find_objects(lab))
print(a.shape[1], a.shape[0], dif, n, ";".join(",".join(map(str, c)) for c in cs))'.
comparaDiff := [:rotulo :antes :depois :pag :dpi | | d texto sai r t minhas n cx |
	sai := base , '\python\' , rotulo , '.png'.
	texto := rodaPy value: 'diff' value: {'diff'. antes. depois. '--pagina'. pag printString. '--dpi'. dpi printString. '-o'. sai}.
	d := (P em: antes) diffCom: depois pagina: pag dpi: dpi em: base , '\smalltalk\' , rotulo , '.png'.
	tSt at: 'diff' put: (tSt at: 'diff' ifAbsent: [0]) + d ms.
	r := roda value: {'-c'. ilha. sai. d arquivo. (dpi // 10 max: 2) printString}.
	r ok ifFalse: [self error: r erro].
	t := r linhas first findTokens: ' '.
	n := numeros value: texto. cx := caixasPy value: texto.
	minhas := String streamContents: [:s |
		(d caixasEmPixel asArray sort: [:p :q | | k | k := (1 to: 4) detect: [:i | (p at: i) ~= (q at: i)] ifNone: [4]. (p at: k) <= (q at: k)])
			do: [:c | c do: [:v | s print: v] separatedBy: [s nextPut: $,]] separatedBy: [s nextPut: $;]].
	confere value: ((t at: 1) asNumber = d largura and: [(t at: 2) asNumber = d altura
		and: [(t at: 3) = '0' and: [(t at: 4) asNumber = d regioes
		and: [(t at: 5 ifAbsent: ['']) = minhas
		and: [n = {d soAntes. d soDepois}
		and: [cx = (d caixas first: (d regioes min: 12))
		and: [(tem value: texto value: 'aviso: tamanhos diferentes') = d aviso notNil
		and: [(tem value: texto value: 'diff-pdf: iguais') = d diffPdf iguais
		and: [((sai allButLast: 4) , '.pdf') asFileEntry exists = d diffPdf arquivo notNil]]]]]]]]])
		value: d printString , ' | Python: ' , t first , ' x ' , t second , ', ' , (t at: 4) , ' regiões, ' , n printString , ' px, ' , (t at: 3) , ' pixels divergentes'].

"PDF mínimo: caixa em pontos, giro e conteúdo"
mini := [:arq :w :h :giro :conteudo | arq asFileEntry forceWriteStreamDo: [:s |
	s nextPutAll: '%PDF-1.4' , nl , '1 0 obj <</Type/Catalog/Pages 2 0 R>> endobj' , nl , '2 0 obj <</Type/Pages/Kids[3 0 R]/Count 1>> endobj' , nl ,
		'3 0 obj <</Type/Page/Parent 2 0 R/MediaBox[0 0 ' , w printString , ' ' , h printString , ']/Rotate ' , giro printString , '/Contents 4 0 R/Resources<<>>>> endobj' , nl ,
		'4 0 obj <</Length ' , conteudo size printString , '>> stream' , nl , conteudo , nl , 'endstream endobj' , nl , 'trailer <</Root 1 0 R>>' , nl , '%%EOF' , nl]].

"cópias dos PDFs das duas entregas"
pdfs := #('CASA_ARQ-01_R00.pdf' 'CASA_ARQ-02_R00.pdf' 'CASA_ARQ-03_R00.pdf' 'CASA_ARQ-04_R00.pdf' 'CASA_ARQ_R00.pdf').
originais := Dictionary new.
#('antigo' 'imperium') do: [:m | pdfs do: [:n | | o c |
	o := casa , 'metodo_' , m , '\' , n. copia := base , '\' , m , '\' , n.
	c := o asFileEntry binaryContents. originais at: o put: c. originais at: copia put: c.
	P publica: c em: copia]].

"---------- informação ----------"
teste value: 'informação: 4 páginas A2' value: [ | p |
	p := P em: base , '\antigo\CASA_ARQ_R00.pdf'.
	confere value: (p paginas = 4 and: [(p tamanhoMm: 1) = #(594 420) and: [(p papel: 4) = 'A2 paisagem' and: [p info linhas size = 4]]]) value: p printString].

"---------- render de cada prancha ----------"
#('antigo' 'imperium') do: [:m | | r pasta p |
	pasta := base , '\' , m , '\CASA_ARQ_R00.pdf'.
	teste value: 'render 100 dpi das 4 pranchas, ' , m value: [
		rodaPy value: 'png' value: {'png'. pasta. '--saida'. base , '\python\png_' , m}.
		p := P em: pasta. p paginas.
		tSt at: 'png' put: (tSt at: 'png' ifAbsent: [0]) + ([r := p todasEm: base , '\smalltalk\png_' , m dpi: 100] durationToRun totalMilliseconds).
		confere value: (r size = 4 and: [r allSatisfy: [:i |
				i arquivo asFileEntry binaryContents = (base , '\python\png_' , m , '\' , i arquivo asFileEntry name) asFileEntry binaryContents]])
			value: '4 PNG idênticos byte a byte aos do Python, ' , r first largura printString , ' x ' , r first altura printString , ' px'].
	1 to: 4 do: [:n | teste value: 'recorte do carimbo a 300 dpi, ' , m , ' prancha ' , n printString value: [ | arq i nome t |
		arq := base , '\' , m , '\' , (pdfs at: n). nome := 'carimbo_' , m , n printString , '.png'.
		t := rodaPy value: 'recorte' value: {'recorte'. arq. '--caixa'. '0.72,0.80,1,1'. '-o'. base , '\python\' , nome}.
		i := (P em: arq) recorte: '0.72,0.80,1,1' pagina: 1 dpi: 300 em: base , '\smalltalk\' , nome.
		tSt at: 'recorte' put: (tSt at: 'recorte' ifAbsent: [0]) + i ms.
		confere value: (i arquivo asFileEntry binaryContents = (base , '\python\' , nome) asFileEntry binaryContents
				and: [tem value: t value: '(' , i largura printString , ' x ' , i altura printString , ' px'])
			value: 'idêntico ao do Python, ' , i largura printString , ' x ' , i altura printString , ' px']]].

"---------- diff ----------"
1 to: 4 do: [:n | teste value: 'diff A x B a 80 dpi, prancha ' , n printString value: [
	comparaDiff valueWithArguments: {'d80_' , n printString. base , '\antigo\' , (pdfs at: n). base , '\imperium\' , (pdfs at: n). 1. 80}]].
teste value: 'diff A x B a 150 dpi, documento de 4 folhas, página 3' value: [
	comparaDiff valueWithArguments: {'d150_3'. base , '\antigo\CASA_ARQ_R00.pdf'. base , '\imperium\CASA_ARQ_R00.pdf'. 3. 150}].
teste value: 'diff A x B a 15 dpi (raio mínimo 2)' value: [
	comparaDiff valueWithArguments: {'d15_1'. base , '\antigo\' , pdfs first. base , '\imperium\' , pdfs first. 1. 15}].
teste value: 'diff de um PDF contra ele mesmo' value: [ | r |
	r := comparaDiff valueWithArguments: {'mesmo'. base , '\antigo\' , pdfs first. base , '\antigo\' , pdfs first. 1. 80}.
	confere value: ((r beginsWith: 'OK') and: [tem value: r value: '0 regiões diferentes; diff-pdf: iguais']) value: r].
teste value: 'diffTodasCom: 4 páginas' value: [ | r |
	r := (P em: base , '\antigo\CASA_ARQ_R00.pdf') diffTodasCom: base , '\imperium\CASA_ARQ_R00.pdf' dpi: 80 em: base , '\smalltalk\todas'.
	confere value: (r size = 4 and: [((1 to: 4) allSatisfy: [:n | (r at: n) arquivo asFileEntry binaryContents = (base , '\smalltalk\d80_' , n printString , '.png') asFileEntry binaryContents])])
		value: (r asArray collect: [:d | d regioes]) printString , ' regiões, imagens iguais às das pranchas avulsas'].

"---------- papel diferente, giro, acento ----------"
a := base , '\pasta com ação\prancha ç A4.pdf'. b := base , '\pasta com ação\prancha ç A3.pdf'.
mini valueWithArguments: {a. 595. 842. 0. '2 w 50 50 495 742 re S 100 400 200 100 re f 0.6 g 320 600 90 90 re f'}.
mini valueWithArguments: {b. 842. 1191. 0. '3 w 70 70 702 1051 re S 142 566 283 141 re f 0.6 g 453 300 127 127 re f'}.
teste value: 'papel diferente (A4 x A3): bicúbico do Pillow, redução' value: [comparaDiff valueWithArguments: {'papel1'. a. b. 1. 80}].
teste value: 'papel diferente (A3 x A4): bicúbico do Pillow, ampliação' value: [comparaDiff valueWithArguments: {'papel2'. b. a. 1. 80}].
teste value: 'página com /Rotate 90: tamanho e recorte' value: [ | g i |
	g := base , '\pasta com ação\girada.pdf'.
	mini valueWithArguments: {g. 595. 842. 90. '2 w 50 50 495 742 re S 100 400 200 100 re f'}.
	rodaPy value: 'giro' value: {'recorte'. g. '--caixa'. '0.1,0.1,0.913,0.6'. '--dpi'. '113'. '-o'. base , '\python\girada.png'}.
	i := (P em: g) recorte: #(0.1 0.1 0.913 0.6) pagina: 1 dpi: 113 em: base , '\smalltalk\girada.png'.
	confere value: (((P em: g) papel: 1) = 'A4 paisagem' and: [i arquivo asFileEntry binaryContents = (base , '\python\girada.png') asFileEntry binaryContents])
		value: ((P em: g) papel: 1) , ', ' , i printString].

"---------- guardas e erros ----------"
a := base , '\antigo\' , pdfs first.
{
	'página inexistente' -> [(P em: a) pagina: 9 dpi: 50 em: base , '\x.png'] -> 'não existe (o PDF tem 1)'.
	'PDF inexistente' -> [P em: base , '\nada.pdf'] -> 'PDF não existe'.
	'caixa inválida' -> [(P em: a) recorte: '0.5,0,0.2,1' pagina: 1 dpi: 50 em: base , '\x.png'] -> 'caixa inválida'.
	'saída que já existe' -> [(P em: a) pagina: 1 dpi: 50 em: base , '\smalltalk\girada.png'] -> 'já existe, nada gravado'.
	'saída sobre a entrada' -> [(P em: a) substituir: true; pagina: 1 dpi: 50 em: base , '\antigo\..\antigo\' , pdfs first asUppercase] -> 'RECUSADO: a saída é o próprio arquivo'.
	'pasta protegida' -> [(P em: a) pagina: 1 dpi: 50 em: 'C:\exemplo\acervo\teste_x.png'] -> 'está numa pasta protegida'.
	'pasta protegida, com barra comum e volta' -> [(P em: a) pagina: 1 dpi: 50 em: 'C:/exemplo/trabalho/../ACERVO/teste_x.png'] -> 'está numa pasta protegida'.
	'unidade protegida' -> [(P em: a) diffPdfCom: a em: 'X:\teste_x.pdf'] -> 'está numa pasta protegida'.
	'quantidade de páginas diferente' -> [(P em: a) diffTodasCom: base , '\antigo\CASA_ARQ_R00.pdf' dpi: 50 em: base] -> 'quantidade de páginas diferente: 1 no ANTES e 4 no DEPOIS'.
	'arquivo que não é PDF' -> [(P em: base , '\smalltalk\girada.png') paginas] -> 'pdfinfo falhou'
} do: [:c | teste value: 'erro: ' , c key key value: [ | m |
	m := erroDe value: c key value.
	confere value: ((tem value: m value: c value) and: [(m includes: Character lf) not]) value: m]].
teste value: 'nada gravado no acervo nem pelas recusas' value: [
	confere value: ({'C:\exemplo\acervo\teste_x.png'. 'X:\teste_x.pdf'. base , '\x.png'}
		noneSatisfy: [:f | (ImperiumWin32Arquivo atributosDe: f) notNil]) value: '3 caminhos conferidos'].
teste value: 'originais e cópias intactos' value: [
	confere value: (originais keys allSatisfy: [:k | k asFileEntry binaryContents = (originais at: k)]) value: originais size printString , ' PDFs iguais byte a byte ao estado inicial'].
teste value: 'nenhuma pasta temporária deixada' value: [ | t |
	t := ((ImperiumWin32 variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_cad\pdf_tmp') asDirectoryEntry directories select: [:d | d name beginsWith: ImperiumWin32 idDoProcessoAtual printString , '_'].
	confere value: t isEmpty value: t size printString].

linhas add: 'TEMPO ms (Python | Smalltalk): ' , (#('png' 'recorte' 'diff') inject: '' into: [:s :k | s , k , ' ' , (tPy at: k ifAbsent: [0]) printString , ' | ' , (tSt at: k ifAbsent: [0]) printString , '; ']).
linhas add: 'pasta: ' , base.
G protegidas: nil.
linhas add: 'OK ' , ok printString , ' / FALHA ' , falha printString.
String streamContents: [:s | linhas do: [:l | s nextPutAll: l] separatedBy: [s nextPutAll: nl]]
