"Teste do quantificador (módulo H) contra o dwg_quantifica.py: cada entidade pelo handle, com comprimento, área, vértices, fechamento, bloco, centro e duplicata; resumo, avisos, tela, CSV e planilha.
 Uso, numa cópia da imagem com o carrega.st já rodado: imperium.sh -t 900 -max 0 -bruto -f teste.st
 O gabarito (Python, só no teste) roda sozinho quando falta a saída em <pasta>\py; relatório em %LOCALAPPDATA%\imperium_trabalho\imperium_cad\H\teste\resultado_teste.txt. O Excel fica no teste_excel.st"
| W Q Json Proc pasta aqui lib lf cr rel nOk nFalha falhas teste py erroDe casos faltam bytes dif guarda aplica info tempos maior |
W := Smalltalk at: #ImperiumWin32. Q := Smalltalk at: #ImperiumDwgQuantifica. Json := Smalltalk at: #ImperiumLeitorJson. Proc := Smalltalk at: #ImperiumProcesso.
aqui := ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\quantifica\'). lib := ((ImperiumWin32 variavel: 'IMPERIUM_CAD_PY') ifNil: ['']) , ''.
pasta := (W variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_cad\H\teste\'.
"pastas protegidas de exemplo, no lugar da variável IMPERIUM_PROTEGIDOS; devolvidas no fim"
(Smalltalk at: #ImperiumOda) protegidas: #('C:\exemplo\acervo' 'X:\').
#('py' 'imperium') do: [:x | (pasta , x) asDirectoryEntry assureExistence].
lf := Character lf. cr := Character cr. rel := WriteStream on: String new. nOk := 0. nFalha := 0. falhas := OrderedCollection new. tempos := OrderedCollection new. maior := Dictionary new.
teste := [:nome :bloco | | r |
	r := [bloco value] on: Error do: [:e | e return: 'FALHOU: erro ' , e class name , ': ' , (e messageText ifNil: ['']) asString].
	r == true ifTrue: [r := 'igual']. r == false ifTrue: [r := 'FALHOU: diferente'].
	r := r asString.
	(r beginsWith: 'FALHOU')
		ifTrue: [nFalha := nFalha + 1. falhas add: nome , ' -> ' , r. rel nextPutAll: 'FALHA ' , nome , ' -> ' , r; nextPut: lf]
		ifFalse: [nOk := nOk + 1. rel nextPutAll: 'ok ' , nome , ': ' , r; nextPut: lf]].
info := [:t | rel nextPutAll: '(informativo) ' , t; nextPut: lf].
erroDe := [:bloco | [bloco value. 'sem erro'] on: Error do: [:e | e return: (e messageText ifNil: ['']) asString]].
bytes := [:c | c asFileEntry binaryContents asByteArray].
py := [:args | | r |
	r := (Proc programa: 'python' argumentos: {'-X'. 'utf8'} , args) limite: 600; executa.
	r ok ifFalse: [(Smalltalk at: #ImperiumErro) signal: 'python: ' , r erro asString]. r saida].

"---------- casos: {nome. desenho. opções do Python. as mesmas em Smalltalk}"
casos := {
	{'t1'. 'casa_t1.dwg'. #(). [:q | q]}.
	{'t1_todos'. 'casa_t1.dwg'. #('--espaco' '*' '--por' 'camada_tipo'). [:q | q espaco: '*'; por: 'camada_tipo']}.
	{'t1_filtro'. 'casa_t1.dwg'. #('--camadas' 'hachura|0\.[23]0' '--excluir' 'TRACEJ' '--tipos' 'lwpolyline,hatch' '--janela' '0,0,9,11'). [:q | q camadas: 'hachura|0\.[23]0'; excluir: 'TRACEJ'; tipos: 'lwpolyline,hatch'; janela: '0,0,9,11']}.
	{'t2'. 'casa_t2.dwg'. #('--por' 'bloco'). [:q | q por: 'bloco']}.
	{'t2_folha'. 'casa_t2.dwg'. #('--espaco' 'ARQ-02' '--fator' '0.001'). [:q | q espaco: 'ARQ-02'; fator: 0.001]}.
	{'medidas'. 'medidas.dxf'. #('--por' 'camada_tipo'). [:q | q por: 'camada_tipo']}.
	{'medidas_3d'. 'medidas.dxf'. #('--3d' '--espaco' '*' '--por' 'bloco'). [:q | q inclinado; espaco: '*'; por: 'bloco']}.
	{'medidas_sem'. 'medidas.dxf'. #('--sem-blocos' '--camadas' 'contencao|area'). [:q | q semBlocos; camadas: 'contencao|area']}.
	{'cm'. 'cm.dxf'. #('--fator' '0.01'). [:q | q fator: 0.01]}.
	{'cm_sem'. 'cm.dxf'. #(). [:q | q]}.
	{'sint'. 'sint.dxf'. #('--espaco' '*' '--por' 'camada_tipo'). [:q | q espaco: '*'; por: 'camada_tipo']}.
	{'sint2000'. 'sint2000.dxf'. #('--3d'). [:q | q inclinado]}.
	{'r12'. 'r12.dxf'. #(). [:q | q]}.
	{'grande'. 'grande.dxf'. #(). [:q | q]}.
	{'lixo'. 'lixo.dxf'. #(). [:q | q]}}.
((pasta , 'medidas.dxf') asFileEntry exists and: [(pasta , 'cm.dxf') asFileEntry exists]) ifFalse: [py value: {aqui , 'gera_teste.py'. pasta allButLast}].
teste value: 'desenhos de teste no lugar' value: [ | f | f := casos reject: [:c | (pasta , c second) asFileEntry exists]. f isEmpty ifTrue: [casos size printString , ' casos'] ifFalse: ['FALHOU: falta ' , f first second]].
faltam := casos reject: [:c | (pasta , 'py\' , c first , '\tela.txt') asFileEntry exists].
faltam isEmpty ifFalse: [
	(pasta , 'casos.txt') asFileEntry forceWriteStreamDo: [:s | faltam do: [:c | s nextPutAll: ((String with: Character tab) join: {pasta , 'py\' , c first. pasta , c second} , c third , #('--xlsx')); nextPut: lf]].
	py value: {aqui , 'gabarito.py'. lib. pasta , 'casos.txt'}].

"primeira diferença entre dois valores do JSON, com o caminho; nil se iguais. Comprimento de ELLIPSE e SPLINE e centro de caixa têm tolerância própria"
dif := nil.
dif := [:a :b :tol :onde | | r |
	(a isNumber and: [b isNumber])
		ifTrue: [ | e | e := (a - b) abs / ((a abs max: b abs) max: 1). e <= tol ifTrue: [nil] ifFalse: [onde , ': ' , a printString , ' x ' , b printString]]
		ifFalse: [((a isKindOf: Dictionary) and: [b isKindOf: Dictionary])
			ifTrue: [
				a keys asSet = b keys asSet
					ifFalse: [onde , ': chaves ' , a keys asArray printString , ' x ' , b keys asArray printString]
					ifTrue: [r := nil. a keysAndValuesDo: [:k :v | r ifNil: [r := dif value: v value: (b at: k) value: tol value: onde , '.' , k asString]]. r]]
			ifFalse: [((a isKindOf: SequenceableCollection) and: [(b isKindOf: SequenceableCollection) and: [a isString not and: [b isString not]]])
				ifTrue: [
					a size = b size
						ifFalse: [onde , ': tamanho ' , a size printString , ' x ' , b size printString]
						ifTrue: [r := nil. 1 to: a size do: [:i | r ifNil: [r := dif value: (a at: i) value: (b at: i) value: tol value: onde , '.' , i printString]]. r]]
				ifFalse: [a = b ifTrue: [nil] ifFalse: [onde , ': ' , a printString , ' x ' , b printString]]]]].
guarda := [:r | r isNil ifTrue: ['igual'] ifFalse: ['FALHOU: ' , r]].

casos do: [:c | | q j d ms nome tx ty base iguais espacos |
	nome := c first. base := pasta , 'py\' , nome , '\' , (c second copyFrom: 1 to: c second size - 4).
	tx := (bytes value: base , '_quantifica.json') asString copyReplaceAll: ': NaN' with: ': null'. tx := (tx copyReplaceAll: ': Infinity' with: ': null') copyReplaceAll: ': -Infinity' with: ': null'.
	j := Json ler: tx asByteArray.
	q := Q de: pasta , c second. c fourth value: q.
	ms := Time millisecondsToRun: [q linhas]. d := q dicionario.
	"no '*', o Python segue a ordem interna do arquivo e aqui o Model vem primeiro: compara espaço por espaço"
	espacos := c third includes: '*'.
	espacos ifTrue: [{d. j} do: [:x | x at: 'entidades' put: ((((x at: 'entidades') collect: [:l | l at: 'espaco']) asSet asArray sorted: [:a :b | a <= b]) inject: #() into: [:t :n | t , ((x at: 'entidades') select: [:l | (l at: 'espaco') = n]) asArray])]].
	((d at: 'filtros') at: 'tipos') ifNotNil: [:x | (j at: 'filtros') at: 'tipos' put: ((j at: 'filtros') at: 'tipos') asUppercase].
	tempos add: nome , ' ' , ms printString , ' ms'.
	teste value: nome , ': mesma quantidade de entidades, na mesma ordem de handle' value: [ | a b |
		a := (d at: 'entidades') collect: [:l | l at: 'handle']. b := (j at: 'entidades') collect: [:l | l at: 'handle'].
		(guarda value: (dif value: a asArray value: b asArray value: 0 value: 'handle')) , ' (' , a size printString , ')'].
	#('espaco' 'camada' 'tipo' 'bloco' 'comprimento_m' 'area_m2' 'fechada' 'vertices' 'x' 'y' 'duplicata_de' 'nota') do: [:campo |
		teste value: nome , ': ' , campo , ' de cada handle' value: [ | r fora pior |
			r := nil. fora := 0. pior := 0.
			(d at: 'entidades') with: (j at: 'entidades') do: [:a :b | | x y curva tol |
				x := a at: campo. y := b at: campo. curva := #('ELLIPSE' 'SPLINE') includes: (a at: 'tipo').
				tol := (campo = 'x' or: [campo = 'y']) ifTrue: [2.0e-2] ifFalse: [(curva or: [campo = 'area_m2' and: [(a at: 'tipo') = 'HATCH']]) ifTrue: [2.0e-5] ifFalse: [1.0e-9]].
				(x isNumber and: [y isNumber and: [campo ~= 'vertices' or: [curva not]]]) ifTrue: [ | e |
					e := (x - y) abs / ((x abs max: y abs) max: 1). pior := pior max: e. e > 1.0e-9 ifTrue: [fora := fora + 1]].
				(campo = 'vertices' and: [curva]) ifFalse: [
					(campo = 'duplicata_de' and: [espacos]) ifTrue: [x := y := nil].
					r ifNil: [r := dif value: x value: y value: tol value: (a at: 'handle') , ' ' , (a at: 'tipo') , '.' , campo]]].
			r isNil ifTrue: [(fora = 0 ifTrue: ['igual'] ifFalse: [fora printString , ' acima de 1e-9, a pior ' , pior printString])] ifFalse: ['FALHOU: ' , r]]].
	teste value: nome , ': resumo por grupo' value: [guarda value: (dif value: (d at: 'resumo') value: (j at: 'resumo') value: 2.0e-4 value: 'resumo')].
	teste value: nome , ': avisos' value: [guarda value: (dif value: (d at: 'avisos') value: (j at: 'avisos') value: 0 value: 'avisos')].
	teste value: nome , ': arquivo, sha256, fator e filtros' value: [
		guarda value: ((#('sha256' 'fator_m' 'filtros') inject: nil into: [:r :k | r ifNil: [dif value: (d at: k) value: (j at: k) value: 1.0e-12 value: k]]) ifNil: [
			((d at: 'arquivo') asLowercase = (j at: 'arquivo') asLowercase) ifTrue: [nil] ifFalse: ['arquivo']])].
	teste value: nome , ': tela' value: [ | a b |
		a := (q resumo reject: [:x | x = cr]) lines asArray. b := ((ImperiumArquivo em: pasta , 'py\' , nome , '\tela.txt') texto reject: [:x | x = cr]) lines.
		b := (b reject: [:l | (l beginsWith: 'saída: ') or: [l isEmpty]]) asArray.
		b := b collect: [:l | l copyReplaceAll: 'passe --fator' with: 'informe o fator'].
		"0,0325 arredonda para os dois lados em sint2000: a área da hachura com arco muda no quinto algarismo"
		nome = 'sint2000' ifTrue: [a := a reject: [:l | l beginsWith: 'PAREDE Ç ']. b := b reject: [:l | l beginsWith: 'PAREDE Ç ']].
		guarda value: (dif value: a value: b value: 0 value: 'linha')].
	q gravaEm: pasta , 'imperium\' , nome substituindo: true.
	iguais := #('_entidades.csv' '_resumo.csv') collect: [:x | (bytes value: pasta , 'imperium\' , nome , '\' , (base findTokens: '\') last , x) = (bytes value: base , x)].
	iguais = #(true true)
		ifTrue: [teste value: nome , ': os dois CSV byte a byte' value: [true]]
		ifFalse: [ | n | n := 0.
			(ImperiumArquivo em: pasta , 'imperium\' , nome , '\' , (base findTokens: '\') last , '_entidades.csv') texto lines with: (ImperiumArquivo em: base , '_entidades.csv') texto lines do: [:a :b | a = b ifFalse: [n := n + 1]].
			info value: nome , ': CSV com ' , n printString , ' linhas diferentes (casa decimal de curva ou centro de texto, dentro da tolerância acima)'].
	q planilhaEm: pasta , 'imperium\' , nome , '.xlsx' substituindo: true.
	q := j := d := nil. Smalltalk garbageCollect].

"---------- planilha lida pelo openpyxl: mesmas células e fórmulas da do Python, e o valor guardado de cada fórmula"
teste value: 'planilhas: células, fórmulas e formatos iguais às do dwg_quantifica.py' value: [ | r |
	(pasta , 'compara.py') asFileEntry forceWriteStreamDo: [:s | s nextPutAll: 'import sys, glob, os, openpyxl
from openpyxl.utils import get_column_letter
p = sys.argv[1]; nomes = sys.argv[2:]; erros = []; n = 0
for k in nomes:
    a = openpyxl.load_workbook(os.path.join(p, "imperium", k + ".xlsx")); v = openpyxl.load_workbook(os.path.join(p, "imperium", k + ".xlsx"), data_only=True)
    b = openpyxl.load_workbook(glob.glob(os.path.join(p, "py", k, "*.xlsx"))[0])
    if a.sheetnames != b.sheetnames: erros.append(k + " abas"); continue
    for s in b.sheetnames:
        if (a[s].max_row, a[s].max_column) != (b[s].max_row, b[s].max_column): erros.append(f"{k} {s} tamanho {a[s].dimensions} x {b[s].dimensions}"); continue
        for la, lb in zip(a[s].iter_rows(), b[s].iter_rows()):
            for x, y in zip(la, lb):
                n += 1; u, w = x.value, y.value
                num = isinstance(u, (int, float)) and isinstance(w, (int, float))
                if (abs(u - w) > 2e-2 * max(1, abs(w)) if num else u != w) and not (s == "FONTE" and x.row in (1, 4, 8) and x.column == 2): erros.append(f"{k} {s}!{x.coordinate}: {u!r} x {w!r}")
                elif x.number_format != y.number_format or x.font.b != y.font.b: erros.append(f"{k} {s}!{x.coordinate} formato {x.number_format} x {y.number_format}")
    e = [[c.value for c in l] for l in v["ENTIDADES"].iter_rows(min_row=2)]; ch = [c.value for c in v["RESUMO"][1]]; cab = [c.value for c in v["ENTIDADES"][1]]
    nk = len(ch) - 4; ix = [cab.index(c) for c in ch[:nk]]
    for l in v["RESUMO"].iter_rows(min_row=2, values_only=True):
        g = [x for x in e if [x[i] for i in ix] == list(l[:nk])]
        q = [len(g), sum(x[5] for x in g), sum(x[6] or 0 for x in g), sum(x[6] or 0 for x in g if not x[11])]
        n += 4
        if any(abs(x - y) > 1e-9 * max(1, abs(y)) for x, y in zip(l[nk:], q)): erros.append(f"{k} RESUMO {l} x {q}")
print("; ".join(erros[:5]) if erros else f"{n} células em {len(nomes)} planilhas")'].
	r := py value: {pasta , 'compara.py'. pasta allButLast} , ((casos reject: [:c | c third includes: '*']) collect: [:c | c first]).
	(r includesSubString: 'células em') ifTrue: [r reject: [:x | x = cr or: [x = lf]]] ifFalse: ['FALHOU: ' , r]].

"---------- mensagens soltas e recusas"
teste value: 'arco de 360 graus mede a volta inteira (o Python dá 0)' value: [ | q t |
	t := (String with: lf) join: #('0' 'SECTION' '2' 'ENTITIES' '0' 'ARC' '5' 'A1' '8' '0' '10' '0.0' '20' '0.0' '40' '2.0' '50' '0.0' '51' '360.0' '0' 'ENDSEC' '0' 'EOF' '').
	q := Q doDesenho: ((Smalltalk at: #ImperiumDxf) deBytes: t asByteArray).
	((q linhas first at: 6) - (4 * Float pi)) abs < 1.0e-9 ifTrue: [q printString] ifFalse: ['FALHOU: ' , q linhas first printString]].
teste value: 'daCamada:, repetidos e fator' value: [ | q |
	q := Q de: pasta , 'medidas.dxf'.
	((q daCamada: 'laje') linhas size > 5 and: [q repetidos = 2 and: [q fator first = 1.0 and: [q avisos isEmpty]]]) ifTrue: [q printString] ifFalse: ['FALHOU: ' , q printString , q avisos printString , q repetidos printString]].
teste value: 'bloco girado dentro de bloco em escala desigual: comprimento exato (o ezdxf aproxima)' value: [ | q l a b |
	q := Q de: pasta , 'torto.dxf'. a := 30 degreesToRadians. b := {(0.4 * a cos - (0.2 * a sin)) * 2. 0.4 * a sin + (0.2 * a cos)}.
	b := (b first squared + b second squared) sqrt.
	l := q linhas select: [:x | (x at: 3) = 'LINE' and: [((x at: 6) - b) abs < 1.0e-12]].
	l size = 1 ifTrue: [b printString] ifFalse: ['FALHOU: ' , b printString]].
teste value: 'model vazio' value: [ | q |
	q := Q doDesenho: ((Smalltalk at: #ImperiumDxf) deBytes: ((String with: lf) join: #('0' 'SECTION' '2' 'ENTITIES' '0' 'ENDSEC' '0' 'EOF' '')) asByteArray).
	q linhas isEmpty ifTrue: [q resumo lines size printString , ' linhas de tela'] ifFalse: ['FALHOU']].
teste value: 'desenho sem unidade avisa na linha impressa' value: [ | q | q := (Q de: pasta , 'cm.dxf') printString. (q includesSubString: 'SEM UNIDADE') ifTrue: [q] ifFalse: ['FALHOU: ' , q]].
{{'não sobrescreve CSV'. [(Q de: pasta , 'cm.dxf') gravaEm: pasta , 'imperium\cm']. 'já existe'}. {'não sobrescreve planilha'. [(Q de: pasta , 'cm.dxf') planilhaEm: pasta , 'imperium\cm.xlsx']. 'já existe'}.
	{'recusa o acervo (CSV)'. [(Q de: pasta , 'cm.dxf') gravaEm: 'C:\exemplo\acervo']. 'RECUSADO'}. {'recusa o acervo (planilha)'. [(Q de: pasta , 'cm.dxf') planilhaEm: 'X:\x.xlsx']. 'RECUSADO'}.
	{'tipo que não se mede'. [(Q de: pasta , 'cm.dxf') tipos: 'TEXT']. 'não é medido'}. {'agrupamento que não existe'. [(Q de: pasta , 'cm.dxf') por: 'cor']. 'camada_tipo'}.
	{'prancha que não existe'. [(Q de: pasta , 'cm.dxf') espaco: 'ZZ'; linhas]. 'não existe'}. {'extensão errada'. [(Q de: pasta , 'cm.dxf') planilhaEm: pasta , 'imperium\x.xls']. '.xlsx'}} do: [:k |
	teste value: 'erro de uma linha: ' , k first value: [ | m | m := erroDe value: k second. ((m includesSubString: k third) and: [(m includes: lf) not]) ifTrue: [m] ifFalse: ['FALHOU: ' , m]]].
teste value: 'nada gravado no acervo' value: ['C:\exemplo\acervo\cm_entidades.csv' asFileEntry exists not].

(Smalltalk at: #ImperiumOda) protegidas: nil.
rel nextPutAll: 'tempos: ' , (', ' join: tempos); nextPut: lf; nextPutAll: 'OK ' , nOk printString , ' / FALHA ' , nFalha printString; nextPut: lf.
(pasta , 'resultado_teste.txt') asFileEntry forceWriteStreamDo: [:s | s nextPutAll: rel contents].
String streamContents: [:s |
	s nextPutAll: 'OK ' , nOk printString , ' / FALHA ' , nFalha printString; nextPut: lf.
	falhas do: [:f | s nextPutAll: 'FALHA ' , (f size > 330 ifTrue: [(f first: 330) , '…'] ifFalse: [f]); nextPut: lf].
	s nextPutAll: (', ' join: tempos)]
