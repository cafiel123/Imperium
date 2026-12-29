"Comparação direta com o acad_com.py (referência em Python): o mesmo DWG em duas cópias, abertas na mesma instância própria do AutoCAD; em cada uma os mesmos comandos,
 numa pelo ImperiumAcad aberto (caminho do usuário), na outra pelo acad_com.py. Só roda dentro do teste.st. Answer {fase com o AutoCAD no ar. fase depois de fechado}."
| feitos |
feitos := Dictionary new.
{[:cad :checa :mede :casa :pasta :dwg | | Cad py s p us bloco comSt comPy o lin l st h x erros par n |
	Cad := Smalltalk at: #ImperiumAcad.
	erros := OrderedCollection new.
	py := [:args | | q |
		q := (ImperiumProcesso programa: (ImperiumProcesso executavel: #python) argumentos: {((ImperiumWin32 variavel: 'IMPERIUM_CAD_PY') ifNil: ['']) , '\acad_com.py'} , args) limite: 120; executa.
		q ok ifFalse: [erros add: args first , ': ' , (q erro last: (300 min: q erro size))].
		q saida].
	par := Dictionary new.
	"--- pelo ImperiumAcad"
	s := cad copiaDe: casa em: pasta , '\par_st.dwg'.
	us := Cad aberto.
	bloco := (s blocos sort: [:a :b | a <= b]) first.
	n := s model tamanho.
	s ativa: 'Model'. "o georref do acad_com.py entra em laço com uma folha ativa (o ROTATE da linha de comando só alcança o espaço corrente)"
	mede value: 'escrita ImperiumAcad (7 comandos)' value: [
	us escreverEm: 'par_st.dwg' fazendo: [:d | | m |
		m := d model.
		d camada: 'PAR_TESTE' cor: 5 tipo: 'DASHED' espessura: 0.3.
		m camada: 'PAR_TESTE'.
		m texto: 'Ação ≥ 20 m²' em: #(1 2) altura: 0.3 giro: 30 alinhado: #esquerda.
		m insere: bloco em: #(3 4) escala: 2 giro: 45.
		par at: #cotaSt put: ((m cotaDe: #(0 0) a: #(3 4) linha: #(-1 1)) ler: 'Measurement').
		m camada: nil. m xref: dwg em: #(100 0) escala: 1.
		par at: #lispSt put: (d lisp: '(strcat "ção " (rtos (* 2 3.5) 2 2))').
		d georrefAngulo: 30 escala: 1.5 x: 1000 y: 2000]].
	comSt := mede value: 'estado + camadas ImperiumAcad' value: [{us ativo resumo. us ativo camadas linhas}].
	us fecha.
	s salva; fecha.
	"--- pelo acad_com.py"
	p := cad copiaDe: casa em: pasta , '\par_py.dwg'. p ativa: 'Model'.
	mede value: 'escrita acad_com.py (7 comandos)' value: [
		py value: #('cria-camada' 'PAR_TESTE' '--cor' '5' '--tipo' 'DASHED' '--espessura' '0.30' '--doc' 'par_py.dwg').
		py value: #('texto' 'Ação ≥ 20 m²' '--pt' '1,2' '--altura' '0.3' '--rot' '30' '--camada' 'PAR_TESTE' '--doc' 'par_py.dwg').
		py value: {'bloco'. bloco. '--pt'. '3,4'. '--escala'. '2'. '--rot'. '45'. '--camada'. 'PAR_TESTE'. '--doc'. 'par_py.dwg'}.
		par at: #cotaPy put: (py value: #('cota' '--p1' '0,0' '--p2' '3,4' '--linha=-1,1' '--camada' 'PAR_TESTE' '--doc' 'par_py.dwg')).
		py value: {'xref'. dwg. '--pt'. '100,0'. '--doc'. 'par_py.dwg'}.
		par at: #lispPy put: (py value: #('lisp' '(strcat "ção " (rtos (* 2 3.5) 2 2))' '--doc' 'par_py.dwg')).
		par at: #geoPy put: (py value: #('georref' '--ang' '30' '--esc' '1.5' '--tx' '1000' '--ty' '2000' '--doc' 'par_py.dwg'))].
	comPy := mede value: 'estado + camadas acad_com.py' value: [{py value: #('estado'). py value: #('camadas')}].
	checa value: 'acad_com.py rodou os 9 comandos sem erro' value: [erros isEmpty or: [erros asArray]].
	checa value: 'par: cota, LISP e nº de entidades do georref iguais' value: [
		((par at: #cotaPy) includesSubString: '= 5.0000') and: [((par at: #cotaSt) - 5) abs < 1.0e-9 and: [
			(par at: #lispPy) withBlanksTrimmed = (par at: #lispSt) and: [((par at: #geoPy) includesSubString: (n + 4) printString) or: [par]]]]].
	checa value: 'par: estado igual (entidades, camadas, layouts, INSUNITS)' value: [ | a |
		a := comPy first.
		((a includesSubString: 'ATIVO: par_py.dwg') and: [(a includesSubString: 'entidades no model: ' , p model tamanho printString , ' | camadas: ' , comSt second size printString , ' | layouts: ' , p layouts size printString) and: [
			(comSt first beginsWith: 'par_st.dwg: ' , p model tamanho printString , ' entidades no Model, ' , comSt second size printString , ' camadas') and: [
			a includesSubString: 'INSUNITS = ' , (p var: 'INSUNITS') printString]]]) or: [{a. comSt first}]].
	checa value: 'par: tabela de camadas igual, uma a uma (nome, cor, tipo, espessura, ligada, congelada, travada)' value: [
		lin := comPy second lines select: [:y | y withBlanksTrimmed notEmpty].
		lin := lin collect: [:y | (y findTokens: ' ') inject: '' into: [:a :b | a , ' ' , b]].
		st := comSt second collect: [:c | ((c first , ' cor ' , c second printString , ' ' , c third , ' esp ' , (c fourth < 0 ifTrue: ['-'] ifFalse: [(c fourth * 100) rounded printString , ' ']) ,
			(c fifth ifTrue: [' lig'] ifFalse: [' DESL']) , (c sixth ifTrue: [' CONG'] ifFalse: ['']) , (c seventh ifTrue: [' TRAV'] ifFalse: [''])) findTokens: ' ') inject: '' into: [:a :b | a , ' ' , b]].
		(lin size = st size and: [(1 to: lin size) allSatisfy: [:i | | a b |
			a := lin at: i. b := st at: i.
			(b includesSubString: ' esp -') "padrão, por camada ou por bloco: o Python mostra o código"
				ifTrue: [(a beginsWith: (b copyFrom: 1 to: (b indexOfSubCollection: ' esp -' startingAt: 1) + 5)) and: [(a findTokens: ' ') last = (b findTokens: ' ') last]]
				ifFalse: [a = b]]]) or: [{lin asArray. st asArray}]].
	checa value: 'par: variáveis iguais' value: [
		((py value: #('var' 'INSUNITS' 'FILEDIA' 'LTSCALE')) lines asArray copyFrom: 1 to: 3) = ({'INSUNITS'. 'FILEDIA'. 'LTSCALE'} collect: [:v | v , ' = ' , (p var: v) printString])].
	checa value: 'par: seleção (o mesmo objeto selecionado, lido pelos dois)' value: [
		h := (p model objeto item: 0) ler: 'Handle'.
		p doc chamar: 'SendCommand' com: {'(progn (sssetfirst nil (ssadd (handent "' , h , '"))) (princ)) '}.
		x := py value: #('selecao').
		us := Cad aberto. o := us ativo selecao linhas. us fecha.
		((x includesSubString: o size printString , ' objeto(s)') and: [o size = 1 and: [o first first = h and: [x includesSubString: h]]]) or: [{x. o}]].
	checa value: 'par: acad_com.py recusa --doc errado, como o escreverEm:' value: [
		n := erros size. l := (ImperiumProcesso programa: (ImperiumProcesso executavel: #python) argumentos: {((ImperiumWin32 variavel: 'IMPERIUM_CAD_PY') ifNil: ['']) , '\acad_com.py'. 'purge-audit'. '--doc'. 'outro.dwg'}) executa.
		l ok not and: [l erro includesSubString: 'RECUSADO']].
	mede value: 'PNG acad_com.py' value: [feitos at: #png put: (py value: {'plota-png'. '--janela=990,1990,1030,2040'. '-o'. pasta , '\par_py.png'. '--doc'. 'par_py.dwg'})].
	feitos at: #erros put: erros asArray.
	p salva; fecha].
[:checa :pasta | | r |
	r := (ImperiumProcesso python: 'import sys
sys.path.insert(0,__import__("os").environ.get("IMPERIUM_CAD_PY",""))
import cad_comum as cc
A=cc.abrir(r"' , pasta , '\par_st.dwg",verbose=False).modelspace(); B=cc.abrir(r"' , pasta , '\par_py.dwg",verbose=False).modelspace()
P=("start","end","center","insert","align_point","major_axis","vtx0","vtx1","vtx2","vtx3","defpoint","defpoint2","defpoint3","text_midpoint")
N=("radius","start_angle","end_angle","height","rotation","xscale","yscale","actual_measurement","ratio","angle","const_width")
def f(e):
    v=[]
    for a in P:
        if e.dxf.hasattr(a): v+=list(e.dxf.get(a))[:3]
    for a in N:
        if e.dxf.hasattr(a):
            x=e.dxf.get(a); v.append(x%360 if "angle" in a or a=="rotation" else x)
    t=e.dxftype()
    if t=="LWPOLYLINE": v+=[c for q in e.get_points("xyb") for c in q]
    if t=="HATCH":
        for q in e.paths:
            if hasattr(q,"vertices"): v+=[c for w in q.vertices for c in w]
    return (t,e.dxf.layer,e.dxf.get("text","") if t in("TEXT","DIMENSION") else "",e.dxf.get("name","") if t=="INSERT" else "",len(v)),v
a=[f(e) for e in A]; b=[f(e) for e in B]
dif=[i for i,(x,y) in enumerate(zip(a,b)) if x[0]!=y[0]]
g=lambda p,q,ang: abs(p-q)
m=0; pior=None; n=0
for (x,u),(y,w) in zip(a,b):
    if x!=y: continue
    for p,q in zip(u,w):
        n+=1; d=abs(p-q); d=min(d,abs(d-360))
        if d>m: m=d; pior=(x,p,q)
print(len(a),len(b),len(dif),n,"IGUAL" if len(a)==len(b) and not dif and m<1e-6 else "DIFERE","maior diferença %.1e"%m,pior if m>=1e-6 else "",[(a[i],b[i]) for i in dif[:2]] or "")') .
	checa value: 'par: os dois DWG gravados iguais no ezdxf, entidade a entidade (tipo, camada, texto, todas as coordenadas)' value: [
		(r saida includesSubString: 'IGUAL') or: [r saida , r erro]].
	'acad_com.py: PNG ' , (feitos at: #png ifAbsent: ['-']) withBlanksTrimmed , '; erros ' , (feitos at: #erros ifAbsent: [#()]) printString , '; comparação ' , r saida withBlanksTrimmed]}
