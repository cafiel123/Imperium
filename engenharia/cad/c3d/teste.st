"Teste do lançador do Civil 3D. NÃO abre AutoCAD nem Civil 3D: testa a montagem contra o c3d_roda.py original, as recusas e o ciclo
 disparo → log → resultado com um Civil 3D FINGIDO (a execução real está no teste_civil3d.st).
 Rodar: imperium.sh -bruto -max 0 -t 110 -f teste.st, numa cópia própria da imagem (ver LEIA-ME)."
| raiz C Inst Tar Res Graf Fing Erro ErroCom W Json P trab saida ok falha checa casos gab compara difs lf py sim app t r exec antes chaves chaveTeste p w ms t0 pasta Ses sessao civil reg base Lote terra seco tex |
raiz := ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\c3d').
Compiler evaluate: (raiz , '\carrega.st') asFileEntry fileContents.
ChangeSet fileIn: (raiz , '\teste_apoio.st') asFileEntry.
C := Smalltalk at: #ImperiumC3d. Inst := Smalltalk at: #ImperiumC3dInstancia. Tar := Smalltalk at: #ImperiumC3dTarefa. Res := Smalltalk at: #ImperiumC3dResultado.
Graf := Smalltalk at: #ImperiumC3dGrafo. Fing := Smalltalk at: #ImperiumC3dTesteFingido. Erro := Smalltalk at: #ImperiumC3dErro. ErroCom := Smalltalk at: #ImperiumComErro.
W := Smalltalk at: #ImperiumWin32. Json := Smalltalk at: #ImperiumJson. P := Smalltalk at: #ImperiumProcesso.
trab := (W variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_cad\F\teste'.
"pastas protegidas de exemplo, no lugar da variável IMPERIUM_PROTEGIDOS; devolvidas no fim"
(Smalltalk at: #ImperiumAcad) protegidas: #('C:\exemplo\acervo' 'X:\').
pasta := trab , '\smalltalk'.
lf := String with: Character lf.
saida := WriteStream on: String new. ok := 0. falha := 0.
[(trab , '\andamento.txt') asFileEntry delete] on: Error do: [:e | nil].
checa := [:nome :bloco | | v |
	((Smalltalk at: #ImperiumArquivo) em: trab , '\andamento.txt') acrescentarLinha: Time now printString , ' ' , nome.
	v := [bloco value] on: Error do: [:e | 'ERRO ' , e class name , ': ' , e messageText asString].
	v == true ifTrue: [ok := ok + 1. saida nextPutAll: 'ok     ' , nome , lf]
		ifFalse: [falha := falha + 1. saida nextPutAll: 'FALHOU ' , nome , ' -> ' , v printString , lf]].
py := [:args | (P programa: (P executavelPadrao: #python) argumentos: {'-B'. '-X'. 'utf8'. raiz , '\teste_gabarito.py'} , args) limite: 60; maximoDeBytes: 4000000; executa].

"1. carga"
checa value: 'todos os métodos do fonte foram compilados' value: [ | fonte faltam n |
	fonte := ((Smalltalk at: #ImperiumArquivo) em: raiz , '\Imperium-C3d.st') linhas asArray , ((Smalltalk at: #ImperiumArquivo) em: raiz , '\Imperium-C3d-Sessao.st') linhas asArray , ((Smalltalk at: #ImperiumArquivo) em: raiz , '\Imperium-C3d-Desenho.st') linhas asArray. faltam := OrderedCollection new. n := 0.
	fonte withIndexDo: [:l :i | | k nome classe sel |
		k := (l beginsWith: '!Imperium') ifTrue: [l indexOfSubCollection: ' methodsFor:' startingAt: 1 ifAbsent: [0]] ifFalse: [0].
		k > 0 ifTrue: [
			nome := (l copyFrom: 2 to: k - 1) findTokens: ' '.
			classe := Smalltalk at: nome first asSymbol.
			nome size > 1 ifTrue: [classe := classe class].
			sel := (Smalltalk at: #Parser) new parseSelector: (fonte at: i + 1).
			n := n + 1.
			(classe includesSelector: sel) ifFalse: [faltam add: nome first , '>>' , sel]]].
	(n > 120 and: [faltam isEmpty]) or: [{n. faltam asArray}]].

"2. montagem contra o c3d_roda.py original"
casos := {
	{'info'. {}}.
	{'perfil'. {'handle' -> '1A2B'. 'superficie' -> 'TN'. 'pv' -> '496000,8411800'. 'passo' -> '2.5'. 'nome' -> 'EIXO MURO'}}.
	{'superficie_pontos'. {'csv' -> 'C:/dados/pontos de ação.csv'. 'nome' -> ('TN "2026-11" ç ≥ m² \ ''x''' , (UnicodeString with: (Character codePoint: 16r1F600)))}}.
	{'volume'. {'base' -> 'TN'. 'comparacao' -> 'PROJETO'}}}.
[(trab , '\casos.json') asFileEntry delete] on: Error do: [:e | nil].
((Smalltalk at: #ImperiumArquivo) em: trab , '\casos.json') gravar: (Json escrever: (casos collect: [:c | | d a |
	a := OrderedDictionary new. c second do: [:x | a at: x key put: x value].
	d := OrderedDictionary new. d at: 'script' put: c first; at: 'args' put: a. d])) substituindo: true.
r := py value: {'gabarito'. trab , '\casos.json'. trab , '\python'}.
gab := [(Json ler: r saida) dado] on: Error do: [:e | saida nextPutAll: 'gabarito: ' , r saida , r erro , lf. nil].
checa value: 'gabarito do Python gerado (4 casos)' value: [(gab at: 'casos') size = 4].
checa value: 'prelúdio e poslúdio iguais aos da origem' value: [Tar preludio = (gab at: 'preludio') and: [Tar posludio = (gab at: 'posludio')]].
compara := nil.
compara := [:a :b :onde |
	(a isKindOf: Dictionary)
		ifTrue: [
			((b isKindOf: Dictionary) and: [a keys asArray = b keys asArray])
				ifFalse: [difs add: onde , ' (chaves ou ordem)']
				ifTrue: [a keysAndValuesDo: [:k :v | compara value: v value: (b at: k) value: onde , '.' , k]]]
		ifFalse: [((a isKindOf: SequenceableCollection) and: [a isString not])
			ifTrue: [
				((b isKindOf: SequenceableCollection) and: [b isString not and: [a size = b size]])
					ifFalse: [difs add: onde , ' (lista)']
					ifTrue: [a withIndexDo: [:v :i | compara value: v value: (b at: i) value: onde , '.' , (i - 1) printString]]]
			ifFalse: [(a = b and: [a isString = b isString]) ifFalse: [difs add: onde]]]].
casos withIndexDo: [:c :i |
	checa value: '.dyn de ' , c first , ' igual ao do Python, campo a campo (só GUID e nome do log mudam)' value: [ | a b dyn logPy tarefa bytes cru |
		tarefa := (C script: c first) argumentos: c second; doc: 'X.dwg'; pasta: pasta; yourself.
		dyn := tarefa monta.
		cru := (dyn asFileEntry) binaryContents.
		a := (Json deArquivo: dyn) dado.
		b := (Json deArquivo: (((gab at: 'casos') at: i) at: 'dyn')) dado.
		logPy := (((b at: 'Nodes') first at: 'Code') copyUpTo: Character lf). 
		logPy := logPy copyFrom: 'CAV_LOG = r''' size + 1 to: logPy size - 1.
		(a at: 'Nodes') first at: 'Code' put: (((a at: 'Nodes') first at: 'Code') copyReplaceAll: tarefa log with: logPy).
		difs := OrderedCollection new.
		compara value: a value: b value: ''.
		((difs asArray sort: [:x :y | x <= y]) = #('.Nodes.0.Id' '.Nodes.0.Inputs.0.Id' '.Nodes.0.Outputs.0.Id' '.Uuid' '.View.NodeViews.0.Id')
			and: [((a at: 'Nodes') first at: 'Id') = (((a at: 'View') at: 'NodeViews') first at: 'Id')
			and: [cru allSatisfy: [:x | x < 128]]]) or: [difs asArray]]].
checa value: 'GUIDs: Uuid versão 4 com hifens; ids de 32 hexadecimais, sem repetir' value: [ | g h |
	g := Graf guid. h := Graf guidSemHifen.
	g size = 36 and: [(g at: 15) = $4 and: [('89ab' includes: (g at: 20)) and: [h size = 32 and: [h ~= Graf guidSemHifen
		and: [h allSatisfy: [:x | '0123456789abcdef' includes: x]]]]]]].
checa value: 'info, superficie_pontos e volume com SHA-256 igual ao original; perfil só com a correção dos estilos; os quatro compilam' value: [
	(gab at: 'copias') size = 4 and: [(gab at: 'copias') allSatisfy: [:x | (x at: 'igual') and: [x at: 'compila']]]].

"3. catálogo e recusas"
checa value: 'catálogo com os quatro scripts da origem e os sete de desenho' value: [(C catalogo linhas collect: [:l | l first]) asArray
	= #('info' 'perfil' 'superficie_pontos' 'volume' 'estilo' 'rotulos' 'contorno' 'perfil_desenho' 'ordem' 'preenche' 'cotas')].
exec := [:bloco | [bloco value. 'sem erro'] on: Erro do: [:e | e messageText]].
checa value: 'argumento que falta, que sobra e script desconhecido: erro em uma linha' value: [
	(exec value: [((C script: 'volume') argumento: 'base' valor: 'TN'; pasta: pasta) monta]) = 'volume: falta o argumento comparacao'
	and: [(exec value: [((C script: 'info') argumento: 'x' valor: 1; pasta: pasta) monta]) = 'info: argumento desconhecido: x'
	and: [((exec value: [((C script: 'superficie_pontos') argumento: 'nome' valor: 'A'; pasta: pasta) monta]) includesSubString: 'csv, handles')
	and: [(exec value: [C script: 'nada']) beginsWith: 'script fora do catálogo']]]].
checa value: 'saída fora de %LOCALAPPDATA% recusada (outra pasta, outra unidade, ..)' value: [
	{'C:\exemplo\acervo\x'. 'X:\x'. (W variavel: 'LOCALAPPDATA') , '\..\..\x'} allSatisfy: [:x |
		(exec value: [(C script: 'info') pasta: x]) beginsWith: 'recusado: a pasta de saída']].

"4. sem Civil 3D aberto (de verdade, se não houver acad.exe)"
antes := (Smalltalk at: #ImperiumCom) pidsDe: 'acad.exe'.
antes isEmpty
	ifFalse: [saida nextPutAll: 'PULADO  caminho sem Civil 3D: há acad.exe aberto e o teste não toca nele (rodar de novo sem ele)' , lf]
	ifTrue: [
		t0 := Time millisecondClockValue.
		checa value: 'info, volume e estado respondem "Civil 3D não está aberto: …" e nada abre' value: [ | a b |
			a := C info. b := C volume: {'base' -> 'TN'. 'comparacao' -> 'P'} doc: 'X.dwg'.
			(a printString beginsWith: 'Civil 3D não está aberto: ') and: [(b printString beginsWith: 'Civil 3D não está aberto: ')
				and: [a ok not and: [a log isNil and: [(C estado beginsWith: 'Civil 3D não está aberto: ')
				and: [((Smalltalk at: #ImperiumCom) pidsDe: 'acad.exe') isEmpty]]]]]].
		ms := Time millisecondClockValue - t0.
		saida nextPutAll: 'MEDIDA  as três recusas: ' , ms printString , ' ms' , lf.
		checa value: 'GetActiveObject sem instância: nil' value: [(Inst objetoAtivo: 'AutoCAD.Application.25') isNil]].

"5. ciclo completo com o Civil 3D FINGIDO: o código do nó roda de verdade num Python com os módulos .NET fingidos"
sim := [:titulo :nomeDoc :segundos | Fing new titulo: titulo nome: nomeDoc aoEnviar: [:cmd |
	(cmd beginsWith: 'AeccRun') ifTrue: [ | d |
		d := (cmd findTokens: lf) second.
		segundos ifNotNil: [[py value: {'simula'. d. segundos}] fork]]]].
checa value: 'AutoCAD puro: recusado pelo título' value: [
	(exec value: [Inst com: (sim value: 'Autodesk AutoCAD 2025 - [X.dwg]' value: 'X.dwg' value: nil)]) beginsWith: 'Civil 3D não está aberto: a instância que respondeu é'].
app := sim value: 'Autodesk Civil 3D 2025 - [X.dwg]' value: 'X.dwg' value: '1.2'.
checa value: 'info: dispara, espera o @@FIM e lê as marcas (simulado)' value: [
	r := (C script: 'info') pasta: pasta; tempo: 30; instancia: (Inst com: app); roda.
	(r ok and: [(r marcas: 'COGO') size = 1 and: [r tabela linhas first first = 'COGO']]) or: [{r printString. r texto}]].
saida nextPutAll: 'MEDIDA  ' , r printString , lf.
checa value: 'comandos enviados iguais aos do Python (fora o nome do .dyn)' value: [ | meus deles norma |
	norma := [:l | l collect: [:x | (x beginsWith: 'AeccRun') ifTrue: [(x copyUpTo: Character lf) , '|' , ((x includes: $\) printString) , '|' , ((x select: [:ch | ch = Character lf]) size printString)] ifFalse: [x]]].
	meus := norma value: app enviados asArray. deles := norma value: (((gab at: 'casos') first at: 'enviados') asArray).
	(meus = deles and: [(app enviados second includesSubString: (r dyn copyReplaceAll: '\' with: '/'))]) or: [{meus. deles}]].
checa value: 'documento trocado e doc: que falta: recusados sem enviar nada' value: [ | a b |
	app := sim value: 'Autodesk Civil 3D 2025' value: 'OUTRO.dwg' value: nil.
	a := (C script: 'volume') argumentos: {'base' -> 'A'. 'comparacao' -> 'B'}; doc: 'X.dwg'; pasta: pasta; instancia: (Inst com: app); roda.
	b := (C script: 'volume') argumentos: {'base' -> 'A'. 'comparacao' -> 'B'}; pasta: pasta; instancia: (Inst com: app); roda.
	(a motivo includesSubString: 'o documento ativo é ''OUTRO.dwg''') and: [(b motivo includesSubString: 'informe doc:') and: [app enviados isEmpty]]].
checa value: 'erro do script (ERRO no log e exceção do Python) vira resultado não ok (simulado)' value: [ | a b |
	app := sim value: 'Autodesk Civil 3D 2025' value: 'X.dwg' value: '0'.
	a := (C script: 'volume') argumentos: {'base' -> 'A'. 'comparacao' -> 'B'}; doc: 'x.DWG'; pasta: pasta; tempo: 30; instancia: (Inst com: app); roda.
	((Smalltalk at: #ImperiumArquivo) em: trab , '\quebra.py') gravar: 'def principal(tr):' , lf , '    log("@@A 1")' , lf , '    raise ValueError("ação inválida")' , lf substituindo: true.
	b := (C arquivo: trab , '\quebra.py') pasta: pasta; tempo: 30; instancia: (Inst com: app); roda.
	(a terminou and: [a ok not and: [(a motivo beginsWith: 'ERRO superfície não encontrada') and: [b terminou and: [b ok not
		and: [b motivo = 'ERRO ValueError: ação inválida' and: [(b marcas: 'A') = #('1')]]]]]]) or: [{a printString. b printString. b texto}]].
checa value: 'sem @@FIM no tempo: resultado diz, e FILEDIA volta a 1 mesmo assim' value: [ | a |
	app := sim value: 'Autodesk Civil 3D 2025' value: 'X.dwg' value: nil.
	a := (C script: 'info') pasta: pasta; tempo: 1; instancia: (Inst com: app); roda.
	a ok not and: [(a motivo beginsWith: 'sem log em 1 s') and: [app enviados last = '(setvar "FILEDIA" 1) ']]].

"6. FILEDIA no registro: chaves reais só lidas; a gravação é ensaiada numa chave de teste, apagada no fim"
chaves := Inst chavesFiledia.
checa value: 'FILEDIA = 1 nos perfis que existem' value: [ | v | v := chaves collect: [:k | Inst filediaEm: k]. (v allSatisfy: [:x | x isNil or: [x = 1]]) or: [v]].
chaveTeste := 'Software\imperium_trabalho_teste_c3d'.
checa value: 'restauraFiledia grava 1 onde está 0 e não cria chave' value: [
	P cmd: 'reg add HKCU\' , chaveTeste , ' /v FileDialog /t REG_DWORD /d 0 /f'.
	p := Inst restauraFilediaEm: {chaveTeste. chaveTeste , '_nao_existe'}.
	w := {p size. Inst filediaEm: chaveTeste. Inst filediaEm: chaveTeste , '_nao_existe'}.
	P cmd: 'reg delete HKCU\' , chaveTeste , ' /f'.
	(w = {1. 1. nil} and: [(Inst filediaEm: chaveTeste) isNil]) or: [w]].

"7. sessão num comando só, com o programa fingido: ordem, variáveis, registro (chave de teste), fila e limpeza"
Ses := Smalltalk at: #ImperiumC3dTesteSessao.
base := trab , '\base.dwg'. (base asFileEntry) binaryContents: #[65 67 49 48].
[(trab , '\sessao') asDirectoryEntry recursiveDelete] on: Error do: [:e | nil].
P cmd: 'reg add "' , Ses chave , '" /v CurVer /t REG_SZ /d ACAD-8100:409 /f'.
P cmd: 'reg add "' , Ses chave , '\ACAD-8100:409\x" /v Fica /t REG_SZ /d antes /f'.
reg := [:v | ((P programa: 'reg.exe' argumentos: {'query'. Ses chave , '\ACAD-8100:409\x'. '/v'. v}) executa linhas detect: [:l | l includesSubString: 'REG_SZ'] ifNone: ['']) withBlanksTrimmed].
sessao := [:arq :limite :bloco |
	civil := (Smalltalk at: #ImperiumC3dTesteCivil) new.
	civil aoEnviar: [:cmd | (cmd beginsWith: 'AeccRun') ifTrue: [ | d | d := (cmd findTokens: lf) second. [py value: {'simula'. d. '0'}] fork]].
	(Ses new civil: civil; origem: base arquivo: arq limite: limite; yourself) roda: bloco].
checa value: 'sessão: abre, roda, grava e fecha numa chamada; variáveis e registro devolvidos, nada de sobra' value: [ | s |
	s := sessao value: trab , '\sessao\a.dwg' value: 60 value: [:x |
		P cmd: 'reg add "' , Ses chave , '\ACAD-8100:409\x" /v Fica /t REG_SZ /d mudou /f'.
		P cmd: 'reg add "' , Ses chave , '\ACAD-8100:409\x" /v "Nasceu \ aqui" /t REG_SZ /d sim /f'.
		P cmd: 'reg add "' , Ses chave , '" /v CurVer /t REG_SZ /d OUTRO /f'.
		(civil variaveis at: 'DWGCHECK') = 0 ifFalse: [x error: 'DWGCHECK'].
		x info. 'feito'].
	(s ok and: [s valor = 'feito' and: [(s marcas: 'COGO') size = 1 and: [s saida = 'fechado'
		and: [civil feitos asArray = #('Open' 'Save' 'Close' 'Close' 'Quit')
		and: [(civil variaveis keys allSatisfy: [:k | (civil variaveis at: k) = 7])
		and: [((reg value: 'Fica') endsWith: 'antes') and: [(reg value: 'Nasceu \ aqui') = ''
		and: [s leCurVer = 'ACAD-8100:409'
		and: [(trab , '\sessao\a.dwg') asFileEntry exists
		and: [Ses trava asFileEntry exists not and: [Ses pendencia asFileEntry exists not]]]]]]]]]]])
		or: [{s printString. civil feitos asArray. reg value: 'Fica'. reg value: 'Nasceu \ aqui'. s leCurVer. civil variaveis}]].
checa value: 'sessão: lote de dois scripts numa execução só do Dynamo, cada um com os seus argumentos' value: [ | s cod |
	((Smalltalk at: #ImperiumArquivo) em: trab , '\p1.py') gravar: 'def principal(tr):' , lf , '    global X' , lf , '    X = 1' , lf , '    log("@@A " + CAV_ARGS["v"])' , lf substituindo: true.
	((Smalltalk at: #ImperiumArquivo) em: trab , '\p2.py') gravar: 'def principal(tr):' , lf , '    log("@@B " + CAV_ARGS["v"] + " " + str("X" in globals()))' , lf substituindo: true.
	cod := 0. 
	s := sessao value: trab , '\sessao\b.dwg' value: 60 value: [:x |
		(x lote: {trab , '\p1.py' -> {'v' -> 'ação "1"'}. trab , '\p2.py' -> {'v' -> '2'}}) texto].
	(s ok and: [s marcas = #('@@A ação "1"' '@@B 2 False') and: [((s valor findTokens: lf) select: [:l | l beginsWith: 'PASSO ']) size = 2
		and: [s etapas size = 4]]]) or: [{s printString. s valor}]].
checa value: 'sessão: erro no meio interrompe, fecha, não grava e apaga a cópia; o passo seguinte do lote não roda' value: [ | s |
	((Smalltalk at: #ImperiumArquivo) em: trab , '\ruim.py') gravar: 'def principal(tr):' , lf , '    raise ValueError("de propósito")' , lf substituindo: true.
	s := sessao value: trab , '\sessao\c.dwg' value: 60 value: [:x | x lote: {trab , '\ruim.py' -> {}. trab , '\p2.py' -> {'v' -> '2'}}].
	(s ok not and: [s motivo = 'lote: ERRO ValueError: de propósito' and: [s marcas isEmpty and: [(civil feitos includes: 'Save') not
		and: [(civil feitos includes: 'Quit') and: [(trab , '\sessao\c.dwg') asFileEntry exists not
		and: [Ses trava asFileEntry exists not and: [s printString beginsWith: 'ERRO no Civil 3D: lote: ERRO ValueError']]]]]]]) or: [s printString]].
checa value: 'sessão: recusas antes de abrir (arquivo que existe, acervo, origem que falta, fila ocupada, memória alta)' value: [ | m a |
	m := [:o :d | (Ses new civil: nil; origem: o arquivo: d limite: 60; yourself) roda: [:x | nil]].
	((Smalltalk at: #ImperiumArquivo) em: Ses trava) gravar: 'OUTRO agora' substituindo: true.
	a := {(m value: base value: trab , '\sessao\a.dwg') motivo. (m value: base value: 'C:\exemplo\acervo\x.dwg') motivo.
		(m value: trab , '\nada.dwg' value: trab , '\sessao\d.dwg') motivo. (m value: base value: trab , '\sessao\d.dwg') motivo.
		exec value: [ | y | y := (Smalltalk at: #ImperiumC3dSessao) new. y class ramMax: 0. [y esperaMemoria: 0] ensure: [y class ramMax: nil]]}.
	(((a first includesSubString: 'já existe') and: [(a second includesSubString: 'protegida') and: [(a third beginsWith: 'não existe') and: [(a fourth includesSubString: 'OUTRO agora')
		and: [(a fifth includesSubString: 'Civil 3D não aberto') and: [Ses trava asFileEntry exists]]]]]) or: [a])].
[Ses trava asFileEntry delete] on: Error do: [:e | nil].
checa value: 'sessão interrompida: a próxima devolve o registro que ela guardou' value: [ | y |
	y := Ses new civil: nil; origem: base arquivo: trab , '\sessao\e.dwg' limite: 60; yourself.
	y guardaAjustes.
	P cmd: 'reg add "' , Ses chave , '\ACAD-8100:409\x" /v Fica /t REG_SZ /d quebrado /f'.
	(sessao value: trab , '\sessao\f.dwg' value: 60 value: [:x | nil]) ok
		and: [((reg value: 'Fica') endsWith: 'antes') and: [Ses pendencia asFileEntry exists not]]].
P cmd: 'reg delete "' , Ses chave , '" /f'.
#(#ImperiumC3dTesteSessao #ImperiumC3dTesteCivil) do: [:c | (Smalltalk at: c) removeFromSystem].

"8. terraplenagem (Imperium-C3d-Desenho): os scripts de desenho rodam num Civil 3D fingido em Python (teste_desenho.py), num plano inclinado de conta exata:
 terreno z = 100 + 0,04 x em 100 x 50 m; projeto plano na cota 101,5 no quadrado (20;10) a (60;40), área 1.200 m²; passagem em x = 37,5"
Lote := Smalltalk at: #ImperiumC3dLote.
terra := {
	'superficie_pontos' -> {'nome' -> 'TN'. 'csv' -> (C csv: ((0 to: 100 by: 10) asArray inject: #() into: [:a :x | a , ((0 to: 50 by: 10) asArray collect: [:y | {x. y. 100 + (x / 25)}])]) em: trab , '\terra_tn.csv')}.
	'superficie_pontos' -> {'nome' -> 'PROJETO'. 'csv' -> (C csv: (#(#(20 10) #(60 10) #(60 40) #(20 40)) collect: [:x | {x first @ x second. 101.5}]) em: trab , '\terra_pj.csv')}.
	'volume' -> {'base' -> 'TN'. 'comparacao' -> 'PROJETO'}}.
seco := [:passos :opcoes | | l x |
	l := Lote new passos: passos; pasta: pasta; yourself. l monta.
	x := (P programa: (P executavelPadrao: #python) argumentos: {'-B'. '-X'. 'utf8'. raiz , '\teste_desenho.py'. l instVarNamed: 'dyn'} , opcoes) limite: 60; executa.
	{(((Res leLog: l log) findTokens: lf) collect: [:q | q withBlanksTrimmed]) asArray. [(Json deArquivo: (((l instVarNamed: 'dyn') copyReplaceAll: '.dyn' with: '.json'))) dado] on: Error do: [:e | x erro]}].
checa value: 'argumentos: fração, número e listas de pontos viram o texto que o script lê' value: [ | x |
	x := (C script: 'contorno') argumentos: {'pontos' -> {20@15. 60.5@15}. 'escala' -> (1/2). 'em' -> (3@4). 'altura' -> #(1 2.5). 'nome' -> 'A,B'}; yourself.
	x := x instVarNamed: 'argumentos'.
	((x at: 'pontos') = '20,15;60.5,15' and: [(x at: 'escala') = '0.5' and: [(x at: 'em') = '3,4' and: [(x at: 'altura') = '1,2.5' and: [(x at: 'nome') = 'A,B']]]]) or: [x]].
checa value: 'contorno sem dizer de onde vem: recusado antes de disparar' value: [
	(exec value: [((C script: 'contorno') argumento: 'nome' valor: 'A'; pasta: pasta) monta]) = 'contorno: informe pontos, handle ou superficie (um só)'].
checa value: 'nenhum script do módulo percorre enum por reflexão (o que parou o Civil 3D)' value: [
	#('comum' 'estilo' 'rotulos' 'contorno' 'perfil_desenho' 'ordem' 'preenche' 'cotas') allSatisfy: [:n |
		(((Smalltalk at: #ImperiumArquivo) em: raiz , '\' , n , '.py') linhas reject: [:l | l withBlanksTrimmed beginsWith: '#']) noneSatisfy: [:l |
			(l includesSubString: 'Enum.Get') or: [l includesSubString: 'GetClrType']]]].
checa value: 'estilo: curvas ligadas na superfície do terreno, projeto e volume sem exibição; mestra que não é 5 vezes a intermediária é recusada' value: [ | a b |
	a := seco value: terra , {'estilo' -> {'superficie' -> 'TN'. 'intermediaria' -> 0.2. 'mestra' -> 1. 'triangulos' -> 'sim'}.
		'estilo' -> {'superficie' -> 'PROJETO,VOL TN x PROJETO'. 'oculta' -> 'sim'}} value: #().
	b := seco value: (terra first: 1) , {'estilo' -> {'superficie' -> 'TN'. 'intermediaria' -> 0.25. 'mestra' -> 1}} value: #().
	((a first includes: '@@ESTILO CURVAS 0.2 E 1 | curvas 0.2 e 1 m | visível: Triangles, MajorContour, MinorContour | 1 superfície(s)')
		and: [((a second at: 'estilos') at: 'TN') = 'CURVAS 0.2 E 1' and: [((a second at: 'estilos') at: 'VOL TN x PROJETO') = 'SEM EXIBICAO'
		and: [b first anySatisfy: [:l | l beginsWith: 'ERRO a curva mestra (1.0) tem de ser 5 vezes a intermediária (0.25)']]]]) or: [{a first. b first}]].
checa value: 'rótulos: em cima da curva certa, ligados à superfície; se o do Civil 3D sai errado, viram texto e a resposta diz' value: [ | a b passos txt |
	passos := terra , {'rotulos' -> {'superficie' -> 'TN'. 'mestra' -> 1. 'escala' -> 250}}.
	a := seco value: passos value: #(). b := seco value: passos value: #('--ruim').
	txt := (b second at: 'entidades') select: [:e | (e at: 'camada') = 'ROTULOS-CURVAS'].
	((a first anySatisfy: [:l | l beginsWith: '@@ROTULOS 9 | rótulos do Civil 3D, ligados à superfície'])
		and: [(((a second at: 'entidades') select: [:e | (e at: 'tipo') = 'SurfaceContourLabelGroup']) size = 9)
		and: [(b first anySatisfy: [:l | l beginsWith: '@@ROTULOS 9 | TEXTOS soltos, não acompanham a superfície; o rótulo do Civil 3D saiu diferente'])
		and: [txt size = 9 and: [txt allSatisfy: [:e | ((100 + ((e at: 'x') / 25)) - ((e at: 'texto') copyReplaceAll: ',' with: '.') asNumber) abs < 0.01]]]]]) or: [{a first. b first. txt}]].
checa value: 'contorno: área, perímetro, uma cota por lado, vértices e o texto em lugar livre' value: [ | a es nomes |
	a := seco value: terra , {'contorno' -> {'pontos' -> {20@10. 20@40. 60@40. 60@10}. 'nome' -> 'PLATÔ'. 'escala' -> 250. 'vertices' -> 'V'. 'hachura' -> 'ANSI31'. 'curvas' -> 'TN'. 'mestra' -> 1}} value: #().
	es := a second at: 'entidades'. nomes := (es select: [:e | e includesKey: 'texto']) collect: [:e | e at: 'texto'].
	((a first includes: '@@AREA 1200.000 m2 | perímetro 140.000 m') and: [(es select: [:e | (e at: 'tipo') = 'AlignedDimension']) size = 4
		and: [(#('V1' 'V2' 'V3' 'V4' 'PLATÔ\PA = 1.200,00 m²') allSatisfy: [:n | nomes includes: n])
		and: [(es detect: [:e | (e at: 'texto' ifAbsent: ['']) beginsWith: 'PLATÔ']) at: 'x' ifPresent: [:x | ((x - 25) abs > 3 and: [(x - 50) abs > 3])]]]]) or: [{a first. nomes}]].
tex := {'eixo' -> {0@25. 100@25}. 'superficie' -> 'TN'. 'projeto' -> 'PROJETO'. 'em' -> (200@0). 'passo' -> 10. 'cota_min' -> 99. 'cota_max' -> 105. 'escala' -> 500. 'exagero' -> 5}.
checa value: 'perfil: cotas exatas nas estacas, passagem de aterro para corte em x = 37,5 e tudo dentro da vista anunciada' value: [ | a es areas v dentro |
	a := seco value: terra , {'perfil_desenho' -> tex} value: #(). es := a second at: 'entidades'.
	areas := es select: [:e | (e at: 'camada') = 'PERFIL-AREAS']. v := C vistaDoPerfil: tex.
	dentro := [:x :y | (x - v third x) abs <= (v first / 4) and: [(y - v third y) abs <= (v second / 4)]].
	((a first includes: '@@ESTACA E3 30.000 25.000 101.200 101.500') and: [(a first includes: '@@ESTACA E10 100.000 25.000 104.000 -')
		and: [areas size = 2 and: [(areas allSatisfy: [:h | (h at: 'ps') anySatisfy: [:q | (q first - 237.5) abs < 0.001]])
		and: [(es select: [:e | (e at: 'camada') beginsWith: 'PERFIL-']) allSatisfy: [:e |
			(e includesKey: 'ps') ifTrue: [(e at: 'ps') allSatisfy: [:q | dentro value: q first value: q second]] ifFalse: [dentro value: (e at: 'x') value: (e at: 'y')]]]]]]) or: [{a first. areas. v}]].
checa value: 'perfil: passagem que cai exatamente numa estaca separa aterro e corte' value: [ | a areas |
	a := seco value: (terra first: 1) , {'superficie_pontos' -> {'nome' -> 'PROJETO'. 'csv' -> (C csv: (#(#(0 0) #(100 0) #(100 50) #(0 50)) collect: [:x | {x first @ x second. 101}]) em: trab , '\terra_pj2.csv')}.
		'perfil_desenho' -> {'eixo' -> {0@25. 100@25}. 'superficie' -> 'TN'. 'projeto' -> 'PROJETO'. 'passo' -> 5}} value: #().
	areas := (a second at: 'entidades') select: [:e | (e at: 'camada') = 'PERFIL-AREAS'].
	(areas size = 2 and: [((areas first at: 'ps') collect: [:q | q first]) max < 25.001 and: [((areas second at: 'ps') collect: [:q | q first]) min > 24.999]]) or: [{a first. areas}]].
checa value: 'ordem e quadro: hachura no fundo, superfícies acima dela; as marcas recebem volume e área do lote; marca sem valor é erro' value: [ | a b es |
	a := seco value: terra , {'contorno' -> {'superficie' -> 'PROJETO'. 'escala' -> 250. 'hachura' -> 'ANSI31'. 'cotas' -> 'nao'}. 'ordem' -> {'fundo' -> 'CONTORNO-HACHURA'}. 'preenche' -> {'COTA' -> '101,50'}} value: #().
	b := seco value: terra , {'preenche' -> #()} value: #(). es := a second at: 'entidades'.
	((es first at: 'tipo') = 'Hatch' and: [((es copyFrom: 2 to: 4) allSatisfy: [:e | (e at: 'tipo') beginsWith: 'Tin'])
		and: [(a second at: 'quadro') last = '101,50' and: [(a second at: 'quadro') fourth = '1.200,00' and: [(a first includes: '@@QUADRO AREA 1200.00')
		and: [b first anySatisfy: [:l | l = 'ERRO marca sem valor: @AREA@, @COTA@']]]]]]) or: [{a. b first}]].

checa value: 'nenhum acad.exe a mais no fim' value: [((Smalltalk at: #ImperiumCom) pidsDe: 'acad.exe') allSatisfy: [:x | antes includes: x]].
Fing removeFromSystem.
(Smalltalk at: #ImperiumAcad) protegidas: nil.
saida nextPutAll: 'OK ' , ok printString , ' / FALHA ' , falha printString.
saida contents
