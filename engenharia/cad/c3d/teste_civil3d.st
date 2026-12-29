"Teste com um Civil 3D 2025 DE VERDADE, aberto e fechado pela ImperiumC3dSessao (instância própria, invisível, desenho novo do modelo métrico): roda os
 quatro scripts pelo ImperiumC3d e pelo c3d_roda.py e confere os números com a conta exata.
 Rodar pelo roda_civil3d.sh (espera a RAM, abre uma cópia da imagem e a fecha), ou numa cópia própria da imagem, depois do carrega.st:
   imperium.sh -bruto -max 0 -t 540 -f teste_civil3d.st        (o Civil 3D soma cerca de 21 pontos de RAM)"
| antes W A Com Inst C P b lf pasta sess app saida ok falha checa reg r rodaPy plano h1 h2 pl chave curVer rPy meu marca ordena |
W := Smalltalk at: #ImperiumWin32. A := Smalltalk at: #ImperiumArquivo. Com := Smalltalk at: #ImperiumCom. P := Smalltalk at: #ImperiumProcesso.
C := Smalltalk at: #ImperiumC3d. Inst := Smalltalk at: #ImperiumC3dInstancia.
b := (W variavel: 'LOCALAPPDATA') , '\imperium_trabalho\'. lf := String with: Character lf.
(Com pidsDe: 'acad.exe') isEmpty ifFalse: [^'PULADO: há acad.exe aberto e o teste não toca nele'].
pasta := b , 'imperium_cad\F\civil3d_' , ((DateAndTime now printString copyFrom: 1 to: 19) copyReplaceAll: ':' with: '-').
pasta asDirectoryEntry assureExistence.
chave := 'HKCU\Software\Autodesk\AutoCAD\R25.0'.
curVer := [((P programa: 'reg.exe' argumentos: {'query'. chave. '/v'. 'CurVer'}) executa linhas detect: [:l | l includesSubString: 'REG_SZ']) withBlanksTrimmed].
"o .reg traz os valores de cada chave numa ordem que muda quando um é apagado e volta: compara chave e valor, sem a ordem"
ordena := [:ls | | k | k := ''. (ls collect: [:l | (l beginsWith: '[') ifTrue: [k := l]. k , '|' , l]) sort: [:x :y | x <= y]].
reg := [:nome | (P programa: 'reg.exe' argumentos: {'export'. chave , '\ACAD-8100:409'. pasta , '\' , nome. '/y'}) executa. ordena value: (A em: pasta , '\' , nome) linhas asArray].
antes := {reg value: 'antes.reg'. curVer value}.
saida := WriteStream on: String new. ok := 0. falha := 0.
checa := [:nome :bloco | | v |
	v := [bloco value] on: Error do: [:e | e return: 'ERRO ' , e class name , ': ' , e messageText asString].
	v == true ifTrue: [ok := ok + 1. saida nextPutAll: 'ok     ' , nome , lf]
		ifFalse: [falha := falha + 1. saida nextPutAll: 'FALHOU ' , nome , ' -> ' , v printString , lf]].
rodaPy := [:script :args | | x |
	x := (P programa: 'python' argumentos: {'-X'. 'utf8'. ((ImperiumWin32 variavel: 'IMPERIUM_CAD_PY') ifNil: ['']) , '\c3d_roda.py'. script. '--doc'. 'C3D_TESTE.dwg'} , args) limite: 100; executa.
	x ok ifFalse: [self error: x saida , x erro].
	x saida].
"só as linhas @@ e ERRO do que o Python mostra"
marca := [:texto | ((texto findTokens: lf) select: [:l | (l beginsWith: '@@') or: [l beginsWith: 'ERRO']]) asArray].
	plano := [:nome :f | (A em: pasta , '\' , nome) gravar: (String streamContents: [:s | s nextPutAll: 'x;y;z' , lf.
		0 to: 100 by: 10 do: [:x | 0 to: 50 by: 10 do: [:y | s nextPutAll: x printString , ';' , y printString , ';' , (((f value: x) printString) copyReplaceAll: '.' with: ',') , lf]]])].
	plano value: 'tn.csv' value: [:x | 100 + (x * 4 / 100.0)]. plano value: 'projeto.csv' value: [:x | 101].
sess := C abrindo: (Smalltalk at: #ImperiumC3dSessao) modelo salvando: pasta , '\C3D_TESTE.dwg' limite: 480 fazendo: [:sessao |
	checa value: 'estado: título e documento ativo' value: [C estado = 'Autodesk Civil 3D 2025 - [C3D_TESTE.dwg] | documento ativo: C3D_TESTE.dwg' or: [C estado]].

	checa value: 'info no desenho vazio' value: [r := C info. saida nextPutAll: 'MEDIDA  ' , r printString , lf. (r ok and: [r marcas: 'SUP']) isEmpty or: [r texto]].
	checa value: 'documento trocado: recusado sem gravar' value: [
		((C volume: {'base' -> 'A'. 'comparacao' -> 'B'} doc: 'OUTRO.dwg') motivo) includesSubString: 'o documento ativo é ''C3D_TESTE.dwg'''].
	checa value: 'superficiePontos: TN, 66 pontos, cota 100 a 104 (nome com acento, CSV com vírgula)' value: [
		r := C superficiePontos: {'nome' -> 'TN ação'. 'csv' -> ((pasta , '\tn.csv') copyReplaceAll: '\' with: '/')} doc: 'C3D_TESTE.dwg'.
		saida nextPutAll: 'MEDIDA  ' , r printString , lf.
		(r ok and: [(r marcas: 'SUP') = #('TN ação | 66 pontos do CSV + 0 das curvas | pontos na TIN 66 | cota 100.000 a 104.000')]) or: [r texto]].
	checa value: 'superficiePontos: PROJETO, plano na cota 101' value: [
		r := C superficiePontos: {'nome' -> 'PROJETO'. 'csv' -> ((pasta , '\projeto.csv') copyReplaceAll: '\' with: '/')} doc: 'C3D_TESTE.dwg'.
		(r ok and: [(r marcas: 'SUP') first endsWith: 'cota 101.000 a 101.000']) or: [r texto]].
	checa value: 'superficiePontos: nome repetido não sobrescreve' value: [
		r := C superficiePontos: {'nome' -> 'PROJETO'. 'csv' -> ((pasta , '\projeto.csv') copyReplaceAll: '\' with: '/')} doc: 'C3D_TESTE.dwg'.
		(r ok not and: [r motivo beginsWith: 'ERRO já existe superfície ''PROJETO''']) or: [r texto]].
	checa value: 'volume: corte 5.625, aterro 625, líquido -5.000 m³ (conta exata dos dois planos)' value: [
		r := C volume: {'base' -> 'TN ação'. 'comparacao' -> 'PROJETO'} doc: 'C3D_TESTE.dwg'.
		saida nextPutAll: 'MEDIDA  ' , r printString , lf.
		(r ok and: [(r marcas: 'VOLUME') = #('VOL TN ação x PROJETO | corte 5625.000 m3 | aterro 625.000 m3 | líquido -5000.000 m3')]) or: [r texto]].
	"duas polilinhas de eixo, (10,10) a (90,10): uma para cada caminho"
	app := Inst ativa.
	pl := (app documento ler: 'ModelSpace') chamar: 'AddLightWeightPolyline' com: {Com duplos: #(10 10 90 10)}. h1 := pl ler: 'Handle'.
	pl := (app documento ler: 'ModelSpace') chamar: 'AddLightWeightPolyline' com: {Com duplos: #(10 10 90 10)}. h2 := pl ler: 'Handle'.
	pl := nil.
	checa value: 'perfil: 80 m, cotas 100,4 a 103,6 a cada 20 m (conta exata)' value: [
		r := C perfil: {'handle' -> h1. 'superficie' -> 'TN ação'. 'nome' -> 'EIXO 1'. 'pv' -> '0,200'. 'passo' -> '20'} doc: 'C3D_TESTE.dwg'.
		saida nextPutAll: 'MEDIDA  ' , r printString , lf. meu := r marcas.
		(r ok and: [(r marcas: 'ALI') = #('EIXO 1 | comprimento 80.000 | perfil cota 100.400 a 103.600')
			and: [(r marcas: 'COTA') = #('0.00 100.400' '20.00 101.200' '40.00 102.000' '60.00 102.800' '80.00 103.600')]]) or: [r texto]].
	checa value: 'info: 3 superfícies, 1 alinhamento e 1 perfil; a mesma saída do c3d_roda.py' value: [
		r := C info. rPy := marca value: (rodaPy value: ((ImperiumWin32 variavel: 'IMPERIUM_CAD_PY') ifNil: ['']) , '\c3d\info.py' value: #()).
		(r ok and: [(r marcas: 'SUP') size = 3 and: [(r marcas: 'ALI') size = 1 and: [(r marcas: 'PERFIL') size = 1
			and: [rPy = (r marcas , #('@@FIM'))]]]]) or: [{r texto. rPy}]].
	checa value: 'superfície pelo c3d_roda.py: a mesma linha' value: [
		rPy := marca value: (rodaPy value: ((ImperiumWin32 variavel: 'IMPERIUM_CAD_PY') ifNil: ['']) , '\c3d\superficie_pontos.py' value: {'--arg'. 'nome=TN py'. '--arg'. 'csv=' , pasta , '\tn.csv'}).
		rPy first = '@@SUP TN py | 66 pontos do CSV + 0 das curvas | pontos na TIN 66 | cota 100.000 a 104.000' or: [rPy]].
	checa value: 'volume pelo c3d_roda.py: a mesma linha' value: [
		rPy := marca value: (rodaPy value: ((ImperiumWin32 variavel: 'IMPERIUM_CAD_PY') ifNil: ['']) , '\c3d\volume.py' value: {'--arg'. 'base=TN py'. '--arg'. 'comparacao=PROJETO'}).
		rPy first = '@@VOLUME VOL TN py x PROJETO | corte 5625.000 m3 | aterro 625.000 m3 | líquido -5000.000 m3' or: [rPy]].
	checa value: 'perfil.py original falha (coleção de estilos não aceita [0]); a cópia corrigida, pelo c3d_roda.py, dá as mesmas linhas' value: [ | falhou |
		falhou := rodaPy value: ((ImperiumWin32 variavel: 'IMPERIUM_CAD_PY') ifNil: ['']) , '\c3d\perfil.py' value: {'--arg'. 'handle=' , h2. '--arg'. 'superficie=TN py'. '--arg'. 'nome=EIXO py'}.
		rPy := marca value: (rodaPy value: C pasta , '\perfil.py' value: {'--arg'. 'handle=' , h2. '--arg'. 'superficie=TN py'. '--arg'. 'nome=EIXO 2'. '--arg'. 'pv=0,400'. '--arg'. 'passo=20'}).
		((falhou includesSubString: 'TypeError: unindexable object')
			and: [(rPy collect: [:l | l copyReplaceAll: 'EIXO 2' with: 'EIXO 1']) = (meu , #('@@FIM'))]) or: [{falhou. rPy}]].
	checa value: 'lote na sessão: volume (repetido com outro nome) e info numa execução só' value: [
		r := sessao lote: {'volume' -> {'base' -> 'TN ação'. 'comparacao' -> 'PROJETO'. 'nome' -> 'VOL LOTE'}. 'info' -> #()}.
		saida nextPutAll: 'MEDIDA  ' , r printString , lf.
		((r marcas: 'VOLUME') = #('VOL LOTE | corte 5625.000 m3 | aterro 625.000 m3 | líquido -5000.000 m3') and: [(r marcas: 'SUP') size = 6]) or: [r texto]].
	checa value: 'terraplenagem: curvas de 0,2 e 1 m, rótulos do Civil 3D ligados à superfície, contorno de 1.200 m², perfil exato, ordem' value: [
		r := sessao lote: {
			'estilo' -> {'superficie' -> 'TN ação'. 'intermediaria' -> 0.2. 'mestra' -> 1. 'triangulos' -> 'sim'. 'borda' -> 'sim'}.
			'estilo' -> {'superficie' -> 'PROJETO,VOL LOTE'. 'oculta' -> 'sim'}.
			'contorno' -> {'pontos' -> {20@10. 60@10. 60@40. 20@40}. 'nome' -> 'PLATÔ'. 'escala' -> 250. 'vertices' -> 'V'. 'hachura' -> 'ANSI31'. 'curvas' -> 'TN ação'. 'mestra' -> 1}.
			'rotulos' -> {'superficie' -> 'TN ação'. 'mestra' -> 1. 'escala' -> 250}.
			'perfil_desenho' -> {'eixo' -> {0@25. 100@25}. 'superficie' -> 'TN ação'. 'projeto' -> 'PROJETO'. 'em' -> (200@0). 'passo' -> 20}.
			'ordem' -> {'fundo' -> 'CONTORNO-HACHURA,PERFIL-AREAS'}}.
		saida nextPutAll: 'MEDIDA  ' , r printString , lf.
		(((r marcas: 'ROTULOS') first includesSubString: 'rótulos do Civil 3D, ligados') and: [((r marcas: 'AREA') first beginsWith: '1200.000 m2')
			and: [((r marcas: 'ESTACA') at: 3) = 'E2 40.000 25.000 101.600 101.000' and: [((r marcas: 'ORDEM') first beginsWith: '3 no fundo')
			and: [(r marcas: 'ESTILO') first includesSubString: 'curvas 0.2 e 1 m']]]]) or: [r texto]].
	checa value: 'FILEDIA = 1 na sessão' value: [((app documento chamar: 'GetVariable' com: #('FILEDIA')) = 1)].
	app solta].
saida nextPutAll: 'MEDIDA  ' , (sess printString copyUpTo: Character lf) , lf.
checa value: 'sessão ok, fechada sem forçar, nenhuma janela e DWG gravado' value: [
	(sess ok and: [sess saida = 'fechado' and: [sess janelas isEmpty and: [(pasta , '\C3D_TESTE.dwg') asFileEntry exists]]]) or: [sess printString]].
checa value: 'ajustes do usuário no Civil 3D devolvidos, valor por valor' value: [
	(reg value: 'fim.reg') = antes first and: [curVer value = antes second]].
checa value: 'nenhum acad.exe no fim e FILEDIA = 1 no registro' value: [
	(Com pidsDe: 'acad.exe') isEmpty and: [(Inst chavesFiledia collect: [:k | Inst filediaEm: k]) allSatisfy: [:x | x isNil or: [x = 1]]]].
saida nextPutAll: 'pasta: ' , pasta , lf , 'OK ' , ok printString , ' / FALHA ' , falha printString.
saida contents
