"Teste da biblioteca de AutoCAD por COM: guardas (sem AutoCAD), uma subida só do AutoCAD próprio e invisível, desenho novo, folha A3, PDF, gravação,
 cópia de DWG existente, leitura pelo caminho do usuário (GetActiveObject) contra a própria instância, vigia de janela modal, fechamento pelo pid, e
 releitura do DWG pelo Python de referência (ezdxf + ODA), que é só o gabarito.
 Antes: a fila do COM (com.lock) já com quem chama. Tudo em %LOCALAPPDATA%\imperium_trabalho\imperium_cad\E\teste_<hora>\. Answer o placar; grava resultado_teste.txt."
| Cad erroDe ok falha rel checa pasta antes cad d m f folha dwg pdf png copia c2 r t0 tempos mede gab py casa usuario aberta hTexto hCota hHach vig poli pdf2 inv n fecho mtr par |
Cad := Smalltalk at: #ImperiumAcad.
"pastas protegidas de exemplo, no lugar da variável IMPERIUM_PROTEGIDOS; devolvidas no fim"
Cad protegidas: #('C:\exemplo\acervo' 'X:\').
pasta := (ImperiumWin32 variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_cad\E\teste_' , ((DateAndTime now printString first: 19) select: [:c | c isDigit]).
pasta asDirectoryEntry assureExistence.
casa := pasta , '\origem.dwg'.
casa asFileEntry binaryContents: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\casa_autocad\metodo_imperium\CASA_ARQ_R00.dwg') asFileEntry binaryContents.
rel := WriteStream on: String new. ok := 0. falha := 0. tempos := WriteStream on: String new.
checa := [:q :b | | v |
	v := [b value] on: Error do: [:e | 'ERRO ' , e class name , ': ' , e messageText asString].
	v == true ifTrue: [ok := ok + 1. rel nextPutAll: 'ok     ' , q; newLine] ifFalse: [falha := falha + 1. rel nextPutAll: 'FALHOU ' , q , ' -> ' , v printString; newLine]].
mede := [:q :b | | t v | t := Time millisecondClockValue. v := b value. tempos nextPutAll: q , ' ' , (Time millisecondClockValue - t) printString , ' ms; '. v].
erroDe := [:b | [b value. 'sem erro'] on: Error do: [:e | e messageText asString]].
par := Compiler evaluate: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\com\teste_acad_com.st') asFileEntry fileContents.
t0 := Time millisecondClockValue.
antes := ImperiumCom pidsDe: 'acad.exe'.

"--- sem AutoCAD"
checa value: 'acervo protegido, com barra comum e sem diferença de caixa' value: [
	(Cad protegido: 'c:/exemplo/ACERVO/x.dwg') and: [(Cad protegido: 'X:\x.dwg') and: [(Cad protegido: 'C:\Exemplo\Acervo\sub\a.dwg') and: [(Cad protegido: 'C:\exemplo\trabalho\a.dwg') not]]]].
checa value: 'saída no acervo, sobre arquivo existente e em caminho relativo: recusadas' value: [
	((erroDe value: [Cad confereSaida: 'C:\exemplo\acervo\x.dwg']) beginsWith: 'RECUSADO') and: [
		((erroDe value: [Cad confereSaida: casa]) includesSubString: 'já existe') and: [(erroDe value: [Cad confereSaida: 'x.dwg']) includesSubString: 'caminho completo']]].
checa value: 'SHA-256 igual ao do Python' value: [
	(Cad sha256: casa) = (ImperiumProcesso python: 'import hashlib;print(hashlib.sha256(open(r"' , casa , '","rb").read()).hexdigest())') saida withBlanksTrimmed].
antes isEmpty ifTrue: [
	checa value: 'sem instância aberta: estado avisa e não abre nada (como o acad_com.py)' value: [
		Cad estado = 'nenhum AutoCAD aberto (nada foi aberto)' and: [(ImperiumCom pidsDe: 'acad.exe') isEmpty]]].

"--- a ROT é separada por área de trabalho: o programa aberto na área do usuário tem que ser visto daqui (objeto de teste, sem AutoCAD)"
checa value: 'GetActiveObject alcança a área comum do Windows' value: [ | arqPy |
	arqPy := pasta , '\rot.py'.
	(ImperiumArquivo em: arqPy) gravar: 'import pythoncom,pywintypes,time,win32com.server.util as u
class T:
    _public_methods_=["oi"]
    def oi(self): return "oi da área comum"
o=u.wrap(T()); h=pythoncom.RegisterActiveObject(o,pywintypes.IID("{72C24DD5-D70A-438B-8A42-98424B88AFB8}"),0)
t=time.time()
while time.time()-t<12: pythoncom.PumpWaitingMessages(); time.sleep(.05)
'.
	ImperiumCom naAreaComum: 'Start-Process -WindowStyle Hidden ''' , (ImperiumProcesso executavel: #python) , ''' (''"' , arqPy , '"''); Start-Sleep 2; $saida=1'.
	(ImperiumCom ponteiroAtivo: (ImperiumCom clsidDe: 'WScript.Shell')) isNil and: [
		r := mede value: 'ligar na área comum' value: [ImperiumCom ativo: 'WScript.Shell' dono: ImperiumCom].
		(r chamar: 'oi') = 'oi da área comum']].

"--- uma subida só"
antes isEmpty ifFalse: [checa value: 'AutoCAD já aberto: abrir recusa' value: [(erroDe value: [Cad abre]) includesSubString: 'já está aberto']].
antes isEmpty ifTrue: [
cad := mede value: 'subir' value: [Cad abreLimite: 400].
[
checa value: 'instância própria, nova e invisível' value: [cad propria and: [(ImperiumWin32 vivo: cad pid) and: [(cad aplicacao ler: 'Visible') = false]]].
dwg := pasta , '\teste_ação.dwg'. pdf := pasta , '\A3-01.pdf'. png := pasta , '\janela.png'.
mede value: 'desenhar' value: [
	d := cad novo.
	d camada: 'PAREDE' cor: 3 tipo: nil espessura: 0.3; camada: 'TEXTO' cor: 2; camada: 'COTA' cor: 1;
		camada: 'EIXO' cor: 8 tipo: 'DASHED' espessura: 0.09; camada: 'HACHURA' cor: 9; camada: 'MÓVEL' cor: 4; camada: 'VIEWPORT' cor: 7; naoPlota: 'VIEWPORT'.
	d estiloDeCota: 'COTA50' escala: 0.05 casas: 2.
	m := d model.
	m camada: 'HACHURA'; rgb: #(230 220 200).
	hHach := (m hachura: #(#(#(0 0) #(12.5 0) #(12.5 8) #(0 8)) #(#(2 2) #(4 2) #(4 4) #(2 4))) padrao: 'SOLID' escala: 1 angulo: 0) ler: 'Handle'.
	m rgb: nil.
	m hachura: #(#(#(20 0) #(24 0) #(24 3) #(20 3))) padrao: 'ANSI31' escala: 0.1 angulo: 45.
	m camada: 'PAREDE'.
	poli := m poli: #(#(0 0) #(12.5 0) #(12.5 8) #(0 8)) fechada: true.
	m camada: 'EIXO'; linhaDe: 0@4 a: 12.5@4; circulo: #(6 4) raio: 1.5; arco: #(6 4) raio: 2 de: 0 ate: 90.
	m camada: 'TEXTO'; estiloDeTexto: 'ARIAL'.
	hTexto := (m texto: 'Ação de João: laje nº 1, área ≥ 100 m²' em: #(1 6.5) altura: 0.25) ler: 'Handle'.
	m texto: 'GIRADO' em: #(11 4) altura: 0.25 giro: 90 alinhado: #centro.
	m mtexto: 'Observação:\Psegunda linha' em: #(1 1.5) largura: 5 altura: 0.2.
	m camada: 'COTA'; estiloDeCota: 'COTA50'.
	hCota := (m cotaDe: #(0 0) a: #(12.5 0) linha: #(0 -1) giro: 0) ler: 'Handle'.
	m cotaDe: #(0 0) a: #(3 4) linha: #(-1 1).
	d bloco: 'PORTA_80' base: #(0 0) com: [:b |
		b camada: '0'; linhaDe: #(0 0) a: #(0 0.8); arco: #(0 0) raio: 0.8 de: 0 ate: 90; atributo: 'COD' valor: 'P?' em: #(0.1 0.1) altura: 0.1].
	m camada: 'MÓVEL'.
	m insere: 'PORTA_80' em: #(3 0) escala: 1 giro: 0 atributos: (Dictionary new at: 'COD' put: 'P1'; yourself).
	m insere: 'PORTA_80' em: #(8 0) escala: 2 giro: 90].
checa value: 'área 100,00, medida da cota 12,50 e 5,00 pelo COM' value: [
	((poli ler: 'Area') - 100) abs < 1.0e-9 and: [(((d handle: hCota) ler: 'Measurement') - 12.5) abs < 1.0e-9]].
checa value: 'bloco repetido, camada inexistente, handle inexistente e papel desconhecido: erro em uma linha' value: [
	((erroDe value: [d bloco: 'porta_80' base: #(0 0) com: [:b | b]]) includesSubString: 'já existe') and: [
		((erroDe value: [d move: {hTexto} paraCamada: 'NAO_HA']) includesSubString: 'camada inexistente') and: [
			((erroDe value: [d handle: 'FFFFF']) includesSubString: 'não há entidade') and: [(erroDe value: [d folha: 'X' papel: 'A9' com: [:x | x]]) includesSubString: 'papel desconhecido']]]].
checa value: 'troca de texto por handle; em entidade que não é texto, recusa' value: [
	((d trocaTexto: hTexto por: 'Área útil Ø 20') includesSubString: 'Área útil Ø 20') and: [
		((d handle: hTexto) ler: 'TextString') = 'Área útil Ø 20' and: [(erroDe value: [d trocaTexto: hHach por: 'x']) includesSubString: 'não texto']]].
checa value: 'mover de camada por handle e por camada' value: [
	(d move: {hTexto} paraCamada: 'COTA') = 1 and: [(d moveTudoDa: 'TEXTO' paraCamada: 'EIXO') = 2 and: [
		(d moveTudoDa: 'COTA' paraCamada: 'TEXTO') = 3 and: [((d handle: hTexto) ler: 'Layer') = 'TEXTO']]]].
checa value: 'camadas: cor, tipo, espessura e não plota' value: [
	r := d camadas linhas.
	((r detect: [:l | l first = 'EIXO']) copyFrom: 2 to: 4) = {8. 'DASHED'. 0.09} and: [(r detect: [:l | l first = 'PAREDE']) fourth = 0.3 and: [(r detect: [:l | l first = 'VIEWPORT']) last = false]]].
checa value: 'LISP: valor, texto com acento, erro em uma linha' value: [
	(mede value: 'lisp' value: [d lisp: '(+ 1 2)']) = '3' and: [(d lisp: '(strcat "ção" "é")') = 'çãoé' and: [(erroDe value: [d lisp: '(foo 1)']) beginsWith: 'LISP: ']]].
folha := mede value: 'folha A3' value: [d folha: 'A3-01' papel: 'A3' com: [:x |
	f := x.
	x camada: '0'; retangulo: #(10 10 410 287); estiloDeTexto: 'ARIAL'; texto: 'PLANTA BAIXA: ESC. 1:50' em: #(210 20) altura: 5 giro: 0 alinhado: #centro.
	x camada: 'VIEWPORT'; viewportEm: #(210 155) largura: 380 altura: 240 alvo: #(6.25 4) escala: 50]].
d apagaFolhas: #('Layout1' 'Layout2').
checa value: 'folhas: Model e A3-01' value: [d layouts asArray = #('Model' 'A3-01') and: [f tamanho >= 3]].
mede value: 'plotar PDF' value: [f plotaEm: pdf].
checa value: 'PDF A3 (420 x 297 mm), 1 página' value: [
	r := (ImperiumProcesso programa: 'pdfinfo.exe' argumentos: {pdf}) executa saida.
	(r includesSubString: 'Pages:           1') and: [(r includesSubString: '1191 x 842') or: [(r includesSubString: '1190.') and: [r includesSubString: 'A3']]] ].
checa value: 'plotar por cima de PDF existente: recusado' value: [(erroDe value: [f plotaEm: pdf]) includesSubString: 'já existe'].
checa value: 'imagem PNG de uma janela do Model, com a configuração de página devolvida' value: [
	r := ((d doc ler: 'ModelSpace') ler: 'Layout') ler: 'ConfigName'.
	mede value: 'PNG' value: [d plotaJanela: #(-2 -2 14 10) em: png].
	png asFileEntry fileSize > 1000 and: [(((d doc ler: 'ModelSpace') ler: 'Layout') ler: 'ConfigName') = r]].
checa value: 'purge e audit' value: [d ativa: 'Model'. d purgeAudit = 'PURGE + AUDIT ok'].
mede value: 'gravar' value: [d salvaEm: dwg].
checa value: 'gravou em arquivo novo; gravar de novo por cima, recusado; FILEDIA = 1' value: [
	dwg asFileEntry fileSize > 10000 and: [((erroDe value: [d salvaEm: dwg]) includesSubString: 'já existe') and: [(d var: 'FILEDIA') = 1]]].
inv := d inventario.

"--- caminho do usuário (acad_com.py), contra a própria instância"
usuario := Cad aberto.
checa value: 'estado e documento ativo pelo GetActiveObject (mesmo pid)' value: [
	usuario pid = cad pid and: [usuario propria not and: [(usuario estado includesSubString: 'teste_ação.dwg') and: [usuario ativo nome = 'teste_ação.dwg']]]].
checa value: 'escrita fora da marca, com nome errado, gravar, fechar e abrir: recusados' value: [
	((erroDe value: [usuario ativo camada: 'X' cor: 1]) beginsWith: 'RECUSADO') and: [
		((erroDe value: [usuario escreverEm: 'outro.dwg' fazendo: [:x | x]]) includesSubString: 'o documento ativo é') and: [
			((erroDe value: [usuario novo]) beginsWith: 'RECUSADO') and: [
				((erroDe value: [usuario ativo salva]) beginsWith: 'RECUSADO') and: [(erroDe value: [usuario ativo fecha]) beginsWith: 'RECUSADO']]]]].
checa value: 'escrita na marca: 3 entidades novas, e um desfazer só tira as 3' value: [
	n := d model tamanho.
	usuario escreverEm: 'teste_ação.dwg' fazendo: [:x |
		x camada: 'DO_USUARIO' cor: 5. x model camada: 'DO_USUARIO'; circulo: #(0 0) raio: 1; texto: 'x' em: #(0 0) altura: 1; insere: 'PORTA_80' em: #(1 1)].
	aberta := d model tamanho.
	d doc chamar: 'SendCommand' com: #('_.U ').
	aberta = (n + 3) and: [d model tamanho = n]].
checa value: 'seleção do usuário: tabela com handle, tipo e camada (vazia aqui)' value: [usuario ativo selecao colunas asArray = #('handle' 'tipo' 'camada')].
usuario fecha.
checa value: 'desligar do AutoCAD do usuário não fecha nada' value: [ImperiumWin32 vivo: cad pid].
d fecha.

"--- cópia de DWG existente, xref, georreferência, PDF único"
c2 := mede value: 'copiar e abrir' value: [cad copiaDe: casa em: pasta , '\copia.dwg'].
checa value: 'cópia aberta com as 599 entidades do Model e 5 layouts' value: [c2 model tamanho = 599 and: [c2 layouts size = 5]].
pdf2 := pasta , '\todas.pdf'.
checa value: 'PDF único com as 4 folhas da cópia' value: [
	(mede value: 'plotar 4 folhas' value: [c2 plotaTudoEm: pdf2]) = 4 and: [((ImperiumProcesso programa: 'pdfinfo.exe' argumentos: {pdf2}) executa saida) includesSubString: 'Pages:           4']].
checa value: 'PDF único: as mesmas palavras do PDF já entregue do mesmo DWG' value: [ | txt |
	txt := [:q | (((ImperiumProcesso programa: 'pdftotext.exe' argumentos: {'-enc'. 'UTF-8'. q. '-'}) executa saida) findTokens: String crlfString , ' ' , String tab , (String with: (Character codePoint: 12))) asArray sort: [:x :y | x <= y]].
	r := {txt value: pdf2. txt value: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\casa_autocad\metodo_imperium\CASA_ARQ_R00.pdf')}.
	(r first = r second and: [r first size > 200]) or: [r collect: [:x | x size]]].
checa value: 'xref em overlay' value: [c2 model xref: dwg em: #(100 0) escala: 1. c2 blocos includes: 'teste_ação'].
checa value: 'georreferência: gira 90, escala 2, move (1000; 2000)' value: [ | l |
	l := c2 model linhaDe: #(1 0) a: #(3 0).
	mede value: 'georref' value: [c2 georrefAngulo: 90 escala: 2 x: 1000 y: 2000].
	r := (l ler: 'StartPoint') asArray , (l ler: 'EndPoint') asArray.
	(r with: #(1000 2002 0 1000 2006 0) collect: [:a :b | (a - b) abs]) allSatisfy: [:x | x < 1.0e-6]].
checa value: 'grava a cópia; o original fica com o mesmo SHA-256' value: ["aberto no AutoCAD, o arquivo não se deixa ler: SHA-256 da cópia depois de fechar"
	c2 salva. c2 fecha. c2 originalIntacto and: [(Cad sha256: c2 caminho) ~= (Cad sha256: casa)]].

"--- os mesmos comandos pelo acad_com.py, noutra cópia do mesmo DWG"
checa value: 'comparação com o acad_com.py chegou ao fim' value: [par first valueWithArguments: {cad. checa. mede. casa. pasta. dwg}. true].

"--- janela modal: religar o Page Setup Manager e ver o vigia cancelar"
checa value: 'vigia: a modal que prendia a chamada COM é cancelada e registrada' value: [
	((cad aplicacao ler: 'Preferences') ler: 'Display') gravar: 'LayoutShowPlotSetup' valor: true.
	d := cad novo.
	mede value: 'modal' value: [d doc gravar: 'ActiveLayout' valor: ((d doc ler: 'Layouts') chamar: 'Add' com: #('MODAL'))].
	((cad aplicacao ler: 'Preferences') ler: 'Display') gravar: 'LayoutShowPlotSetup' valor: false.
	vig := cad janelasCanceladas. vig size = 1 and: [vig first includesSubString: 'Page Setup']].
rel nextPutAll: 'vigia: ' , vig asArray printString; newLine.
(ImperiumArquivo em: pasta , '\parcial.txt') gravar: rel contents.
] ensure: [fecho := mede value: 'fechar' value: [cad fecha]].
rel nextPutAll: fecho; newLine.
checa value: 'fechou só o que abriu: pid morto, nenhum acad.exe a mais, FILEDIA = 1 no registro' value: [
	(ImperiumWin32 vivo: cad pid) not and: [(ImperiumCom pidsDe: 'acad.exe') isEmpty and: [Cad filedia allSatisfy: [:v | v isNil or: [v = 1]]]]].

"--- as duas cópias, uma contra a outra"
rel nextPutAll: (par second value: checa value: pasta); newLine.

"--- releitura do DWG gravado pelo gabarito (Python de referência)"
py := 'import sys,json
sys.path.insert(0,__import__("os").environ.get("IMPERIUM_CAD_PY",""))
import cad_comum as cc
from collections import Counter
d=cc.abrir(r"' , dwg , '",verbose=False); m=d.modelspace(); q=lambda t:list(m.query(t))
f=d.layouts.get("A3-01"); v=[x for x in f.query("VIEWPORT") if x.dxf.layer=="VIEWPORT"][0]
p=q("LWPOLYLINE")[0]; pts=[(a,b) for a,b,*_ in p.get_points()]
area=abs(sum(pts[i-1][0]*pts[i][1]-pts[i][0]*pts[i-1][1] for i in range(len(pts))))/2
print(json.dumps({"n":len(m),"tc":{f"{t}|{c}":n for (t,c),n in Counter((e.dxftype(),e.dxf.layer) for e in m).items()},
"area":area,"fechada":p.closed,"textos":sorted(e.dxf.text for e in q("TEXT")),"mtext":[e.plain_text() for e in q("MTEXT")],
"cotas":sorted(round(e.dxf.actual_measurement,6) for e in q("DIMENSION")),
"cotatxt":sorted(x.plain_text() for e in q("DIMENSION") for x in d.blocks.get(e.dxf.geometry).query("MTEXT")),
"blocos":[[e.dxf.name,round(e.dxf.insert.x,6),round(e.dxf.insert.y,6),e.dxf.xscale,round(e.dxf.rotation,3),[a.dxf.text for a in e.attribs]] for e in q("INSERT")],
"rgb":[list(e.rgb) for e in q("HATCH") if e.rgb],"aneis":sorted(len(e.paths) for e in q("HATCH")),"pad":sorted(e.dxf.pattern_name for e in q("HATCH")),
"layouts":[l.name for l in d.layouts],"papel":[f.dxf.paper_width,f.dxf.paper_height],"ins":d.header["$INSUNITS"],
"vc":[v.dxf.view_center_point.x+v.dxf.view_target_point.x,v.dxf.view_center_point.y+v.dxf.view_target_point.y],"vh":v.dxf.view_height,"vp":[v.dxf.center.x,v.dxf.center.y,v.dxf.width,v.dxf.height]}))'.
r := (ImperiumProcesso python: py) saida.
gab := [(ImperiumJson ler: r) dado] on: Error do: [:e | rel nextPutAll: 'gabarito: ' , r; newLine. Dictionary new].
checa value: 'gabarito: contagem por tipo e camada igual, uma a uma' value: [ | nomes esperado |
	esperado := {'HATCH|HACHURA' -> 2. 'LWPOLYLINE|PAREDE' -> 1. 'LINE|EIXO' -> 1. 'CIRCLE|EIXO' -> 1. 'ARC|EIXO' -> 1. 'TEXT|EIXO' -> 1. 'MTEXT|EIXO' -> 1. 'TEXT|TEXTO' -> 1. 'DIMENSION|TEXTO' -> 2. 'INSERT|MÓVEL' -> 2} asDictionary.
	((gab at: 'tc') keys asSet = esperado keys asSet and: [esperado keys allSatisfy: [:k | (esperado at: k) = ((gab at: 'tc') at: k)]]) or: [(gab at: 'tc') printString]].
checa value: 'gabarito: inventário do ImperiumAcad soma o mesmo que o ezdxf no Model' value: [
	((inv linhas select: [:l | l first = 'Model']) inject: 0 into: [:s :l | s + l last]) = (gab at: 'n')].
checa value: 'gabarito: área da polilinha 100,00 e fechada' value: [((gab at: 'area') - 100) abs < 1.0e-6 and: [(gab at: 'fechada') == true]].
checa value: 'gabarito: textos com acento' value: [
	((gab at: 'textos') asArray = #('GIRADO' 'Área útil Ø 20') and: [((gab at: 'mtext') first) includesSubString: 'Observação:']) or: [{gab at: 'textos'. gab at: 'mtext'}]].
checa value: 'gabarito: cotas medem 5,00 e 12,50, e o texto desenhado tem vírgula' value: [
	(((gab at: 'cotas') asArray collect: [:x | (x * 1000) rounded]) = #(5000 12500) and: [(gab at: 'cotatxt') asArray = #('12,50' '5,00')]) or: [gab at: 'cotatxt']].
checa value: 'gabarito: bloco inserido 2 vezes (posição, escala, giro, atributo)' value: [
	mtr := (gab at: 'blocos') asArray collect: [:b | b asArray].
	(mtr size = 2 and: [mtr first second = 3 and: [mtr first last asArray = #('P1') and: [mtr second second = 8 and: [mtr second fourth = 2 and: [mtr second fifth = 90]]]]]) or: [mtr]].
checa value: 'gabarito: hachura sólida com furo e cor RGB, e a ANSI31' value: [
	((gab at: 'rgb') first asArray = #(230 220 200) and: [(gab at: 'aneis') asArray = #(1 2) and: [(gab at: 'pad') asArray = #('ANSI31' 'SOLID')]]) or: [{gab at: 'rgb'. gab at: 'aneis'. gab at: 'pad'}]].
checa value: 'gabarito: folha A3 em mm, desenho em metros' value: [
	((gab at: 'ins') = 6 and: [((gab at: 'papel') first max: (gab at: 'papel') second) rounded = 420 and: [(gab at: 'layouts') asSet = #('Model' 'A3-01') asSet]]) or: [{gab at: 'ins'. gab at: 'papel'. gab at: 'layouts'}]].
checa value: 'gabarito: viewport no lugar, 1:50 e centrada em (6,25; 4,00)' value: [
	((((gab at: 'vc') asArray with: #(6.25 4) collect: [:a :b | (a - b) abs]) allSatisfy: [:x | x < 0.001]) and: [
		((gab at: 'vh') - 12) abs < 0.001 and: [((gab at: 'vp') asArray collect: [:x | x rounded]) = #(210 155 380 240)]]) or: [{gab at: 'vc'. gab at: 'vh'. gab at: 'vp'}]].
].
rel nextPutAll: 'tempos: ' , tempos contents , 'total ' , (Time millisecondClockValue - t0) printString , ' ms'; newLine.
rel nextPutAll: 'pasta ' , pasta; newLine; nextPutAll: 'OK ' , ok printString , ' / FALHA ' , falha printString.
(ImperiumArquivo em: pasta , '\resultado_teste.txt') gravar: rel contents.
Cad protegidas: nil.
rel contents
