"Teste da família Revit, sem Revit: paridade com a revit_live.py contra uma ponte de mentira, montagem do C# e compilação dele contra a API. FALHA 0 = aprovado.
 Antes: carrega.st. Uso (cópia da imagem no ar): imperium.sh -bruto -max 0 -t 300 -f teste.st
 Grava só em %LOCALAPPDATA%\imperium_trabalho\imperium_inc\W07\teste. A ponte de mentira fica na porta 47457."
| base ok falha linhas teste erroDe igual M m V py g r p2 pedidosPy resp P p s x exemplo iguais todas z aqui n quadrado cs |
aqui := ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\revit\').
ChangeSet fileIn: (aqui , 'Imperium-Revit-Mentira.st') asFileEntry.
M := Smalltalk at: #ImperiumRevitMentira. V := Smalltalk at: #ImperiumRevitVivo. P := Smalltalk at: #ImperiumRevitProjeto.
base := (ImperiumWin32 variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_inc\W07\teste'.
base asDirectoryEntry assureExistence.
ok := 0. falha := 0. linhas := OrderedCollection new.
teste := [:nome :bloco | | v |
	v := [bloco value] on: Error do: [:e | e return: 'erro: ' , e class name , ' ' , e description].
	v == true ifTrue: [ok := ok + 1. linhas add: 'ok ' , nome] ifFalse: [falha := falha + 1. linhas add: 'FALHA ' , nome , ': ' , ((v asString) copyFrom: 1 to: (v asString size min: 500))]].
erroDe := [:bloco | [bloco value. 'sem erro'] on: ImperiumRevitErro do: [:e | e return: e messageText]].
"igualdade de JSON: mesmas chaves e valores; nil = ausente"
igual := nil.
igual := [:a :b |
	(a respondsTo: #keysAndValuesDo:) & (a isKindOf: Dictionary)
		ifTrue: [(b isKindOf: Dictionary) and: [((a keys asSet addAll: b keys; yourself) allSatisfy: [:k | igual value: (a at: k ifAbsent: [nil]) value: (b at: k ifAbsent: [nil])])]]
		ifFalse: [(a isString not and: [a isKindOf: SequenceableCollection])
			ifTrue: [(b isString not and: [b isKindOf: SequenceableCollection]) and: [a size = b size and: [(1 to: a size) allSatisfy: [:i | igual value: (a at: i) value: (b at: i)]]]]
			ifFalse: [a = b]]].
iguais := [:a :b | a size ~= b size ifTrue: ['tamanhos ' , a size printString , ' x ' , b size printString] ifFalse: [
	n := (1 to: a size) detect: [:i | (igual value: (a at: i) value: (b at: i)) not] ifNone: [0].
	n = 0 or: ['item ' , n printString , ': ' , ((ImperiumPython json: (a at: n)) copyFrom: 1 to: ((ImperiumPython json: (a at: n)) size min: 200)) , ' x ' , ((ImperiumPython json: (b at: n)) copyFrom: 1 to: ((ImperiumPython json: (b at: n)) size min: 200))]]].
[
"---------- todos os métodos compilados ----------"
teste value: 'todos os métodos dos fontes estão na imagem' value: [ | faltam total |
	faltam := OrderedCollection new. total := 0.
	#('Imperium-Revit-Vivo.st' 'Imperium-Revit-Projeto.st' 'Imperium-Revit-Especificacao.st') do: [:f | | ls |
		ls := (ImperiumArquivo em: aqui , f) linhas.
		ls withIndexDo: [:l :i | | t cls sel |
			((l beginsWith: '!Imperium') and: [l includesSubString: ' methodsFor: ']) ifTrue: [
				t := (l copyFrom: 2 to: l size) findTokens: ' '.
				cls := Smalltalk at: t first asSymbol. t second = 'class' ifTrue: [cls := cls class].
				sel := [Parser new parseSelector: (ls at: i + 1)] on: Error do: [:e | nil].
				total := total + 1.
				(cls includesSelector: sel) ifFalse: [faltam add: cls name , '>>' , sel asString]]]].
	faltam isEmpty and: [total > 130 or: [total printString]] ].

"---------- paridade com a revit_live.py ----------"
m := M em: 47457.
py := (ImperiumProcesso preparaPython: aqui , 'gabarito.py' args: {base , '\gabarito.json'}) ambiente: (Dictionary new at: 'REVITBRIDGE_PORT' put: '47457'; at: 'PYTHONDONTWRITEBYTECODE' put: '1'; yourself); limite: 100; executa.
teste value: 'o gabarito em Python rodou contra a ponte de mentira' value: [(py saida beginsWith: 'ok') or: [py saida , py erro]].
g := (ImperiumArquivo em: base , '\gabarito.json') json dado.
pedidosPy := m pedidos asArray.
m zera.
r := V porta: 47457. r extras: false.
teste value: 'biblioteca da ponte: mesma fonte e mesma versão (hash)' value: [((V lib: false) last = (g at: 'hash') and: [(V lib: false) first size = (g at: 'fonte')]) or: [(V lib: false) last , ' ' , (V lib: false) first size printString , ' x ' , (g at: 'hash') , ' ' , (g at: 'fonte') printString]].
resp := OrderedCollection new.
z := [:codigo :tx | resp add: (r roda: codigo tx: tx) dado].
x := [:codigo | resp add: (r roda: codigo tx: nil fresco: false args: nil limite: 600 lib: false ensaio: false) dado].
z value: '1+1' value: false.
z value: 'UpWall("muro/ção", P(0,0), P(500,0)); Log()' value: 'muro'.
resp add: (r roda: 'UpX()' tx: nil fresco: false args: nil limite: 600 lib: true ensaio: true) dado.
z value: 'ERRO_NULL' value: nil.
z value: 'ERRO_CS0103' value: nil.
x value: 'VELHA'.
z value: '2+2' value: false.
x value: 'VELHA'.
z value: 'FUNCAO_NOVA()' value: 'nova'.
resp add: (r roda: '3+3' tx: nil fresco: true args: nil limite: 77 lib: true ensaio: false) dado.
resp add: (r roda: 'args' tx: false fresco: false args: (Dictionary new at: 'a' put: #(1 2.5 'ação'); at: 'b' put: nil; yourself) limite: 600 lib: true ensaio: false) dado.
resp add: (Dictionary new at: 'foto' put: (r foto: 'Planta "A" ção' px: 900); yourself).
resp add: (Dictionary new at: 'foto' put: (r foto: nil px: 1400); yourself).
s := [:t | Dictionary new at: 'ok' put: true; at: 'changes' put: (t linhas collect: [:l | | d | d := Dictionary new. #('t' 'tx' 'op' '+' '~' '-' 'cats') with: l do: [:k :v | d at: k put: v]. d]); yourself].
resp add: (s value: (r mudancasMinhas: false guarda: false)).
resp add: (s value: (r mudancasMinhas: true guarda: true)).
resp add: r zera dado.
resp add: (r comando: 'docs' pares: #()).
resp add: (r comando: 'open' pares: {'path'. 'C:\x\Casa ção.rvt'}).
resp add: (r comando: 'new' pares: {'template'. 'T.rte'. 'path'. 'C:\x\n.rvt'}).
resp add: (r comando: 'save' pares: {'esperado'. 'Casa'}).
x value: 'SEMAVISOS'.
resp add: (r roda: 'UpX()' tx: nil fresco: false args: nil limite: 600 lib: true ensaio: true) dado.
teste value: 'mesmos pedidos à ponte, um a um (' , pedidosPy size printString , ')' value: [iguais value: m pedidos asArray value: pedidosPy].
teste value: 'mesmas respostas, uma a uma (22 chamadas)' value: [iguais value: resp asArray value: (g at: 'respostas') asArray].
teste value: 'mesmas dicas de erro' value: [
	(g at: 'dicas') allSatisfy: [:par | | d |
		d := Dictionary new at: 'ok' put: false; at: 'error' put: par first; yourself.
		par first = 'compilação' ifTrue: [d at: 'diagnostics' put: #('a CS1061' 'b IntegerValue')].
		(ImperiumRevitResposta de: d) dicas = par last asArray]].
teste value: 'literal de texto igual ao json.dumps' value: [(g at: 'textos') allSatisfy: [:par | (ImperiumCs texto: par first) = par last or: [linhas add: '  ' , (ImperiumCs texto: par first) , ' x ' , par last. false]]].

"---------- cliente ----------"
m zera. r := V porta: 47457. r esperas: #(1 1 1).
teste value: 'com os extras a versão muda e a biblioteca traz as duas partes' value: [(V lib: true) last ~= (V lib: false) last and: [((V lib: true) first includesSubString: 'UpAbertura(') and: [(V lib: true) first beginsWith: (V lib: false) first]]].
teste value: 'consultar: carrega a biblioteca sozinho e devolve o resultado' value: [(V consultar: '1') = 'feito ção' and: [m pedidos size = 3]].
teste value: 'segunda consulta: um pedido só' value: [n := m pedidos size. V consultar: '1'. m pedidos size = (n + 1)].
teste value: 'executar:transacao: resposta em uma linha' value: [x := (V executar: 'a' transacao: 'muro') printString. x = 'ok: feito ção | +3 ~1 -0 (Paredes +3 ~1) | 42 ms' or: [x]].
teste value: 'ensaiar: diz que desfez' value: [x := (V ensaiar: 'a') printString. (x beginsWith: 'ensaio (desfeito): feito') or: [x]].
teste value: 'erro numa linha, com dica' value: [x := erroDe value: [V consultar: 'ERRO_NULL']. ((x beginsWith: 'Revit: NullReferenceException') and: [(x includesSubString: '(transação desfeita)') and: [(x includesSubString: 'dica: algum K()') and: [(x includes: Character lf) not]]]) or: [x]].
teste value: 'resposta grande sai cortada no printString e inteira no resultado' value: [
	m quando: 'GRANDE' devolve: (m ok: {'result'. ((1 to: 900) collect: [:i | i]) asArray. 'ms'. 1}).
	x := V executar: 'GRANDE' transacao: 't'. x resultado size = 900 and: [x printString size < 460]].
teste value: 'documento maior que um pacote chega inteiro (200 mil caracteres com acento)' value: [
	m quando: 'ENORME' devolve: (m ok: {'result'. (String streamContents: [:w | 20000 timesRepeat: [w nextPutAll: 'paredes ção']])}).
	(V consultar: 'ENORME') size = 220000].
teste value: 'resumo do estado em uma linha' value: [x := V padrao resumo asString. x = 'Casa ção | vista Térreo | seleção 0 | chaves 7 | avisos 2 | C:\x\Casa ção.rvt' or: [x]].
teste value: 'arquivos: junta .csx numa transação' value: [
	(ImperiumArquivo em: base , '\a.csx') gravar: 'var a = 1;' substituindo: true. (ImperiumArquivo em: base , '\b.csx') gravar: 'a + 1' substituindo: true.
	r arquivos: {base , '\a.csx'. base , '\b.csx'} tx: 'dois' ensaio: false.
	x := m pedidos last at: 'code'. (x endsWith: 'var a = 1;' , (String with: Character lf) , 'a + 1') or: [x]].
teste value: 'novo: recusa arquivo que já existe' value: [x := erroDe value: [r novo: base , '\a.csx' modelo: 'x.rte' porCima: false]. (x includesSubString: 'já existe') or: [x]].
teste value: 'fechaRevit recusa instância que não abriu' value: [ | pidReal |
	pidReal := V pid. V classPool at: #PidAberto put: nil.
	x := erroDe value: [V fechaRevit]. V classPool at: #PidAberto put: pidReal. (x beginsWith: 'recusado') or: [x]].
teste value: 'linha de abertura do Revit' value: [x := V comandoDeAbertura: 'C:\a b\x.ps1' porta: 47105 rvt: 'C:\m n.rvt'. x = 'conhost.exe --headless powershell.exe -NoProfile -ExecutionPolicy Bypass -File "C:\a b\x.ps1" -Rvt "C:\m n.rvt" -Porta 47105' or: [x]].

"---------- literais e geometria ----------"
teste value: 'metro vira cm sem resto de ponto flutuante' value: [x := #(4.35 0.15 -1.005 0 2.8 0.07 1.23456) collect: [:v | ImperiumCs cm: v]. x = #('435' '15' '-100.5' '0' '280' '7' '123.456') or: [x printString]].
teste value: 'mm e fator: ponto decimal, sem expoente' value: [x := {ImperiumCs de: 0.15. ImperiumCs de: 1/3. ImperiumCs de: 0.00001. ImperiumCs de: 50. ImperiumCs de: nil. ImperiumCs de: true}. x = #('0.15' '0.333333' '0.00001' '50' 'null' 'true') or: [x printString]].
quadrado := {0@0. 6@0. 6@4. 0@4}.
cs := [:pts | (pts collect: [:q | ImperiumCs cmPonto: q]) asArray].
teste value: 'contorno para dentro e para fora' value: [
	x := {cs value: (P desloca: quadrado por: 0.075). cs value: (P desloca: quadrado reversed por: 0.075). cs value: (P desloca: quadrado por: -0.4)}.
	x = {#('7.5, 7.5' '592.5, 7.5' '592.5, 392.5' '7.5, 392.5'). #('7.5, 392.5' '592.5, 392.5' '592.5, 7.5' '7.5, 7.5'). #('-40, -40' '640, -40' '640, 440' '-40, 440')} or: [x printString]].
teste value: 'contorno em L, canto reentrante' value: [
	x := cs value: (P desloca: {0@0. 4@0. 4@2. 2@2. 2@4. 0@4} por: 0.1).
	x = #('10, 10' '390, 10' '390, 190' '190, 190' '190, 390' '10, 390') or: [x printString]].
teste value: 'contorno torto é recusado' value: [((erroDe value: [P desloca: {0@0. 1@0. 2@0} por: 1]) includesSubString: 'sem área') and: [(erroDe value: [P desloca: {0@0. 0@0. 1@0. 1@1} por: 1]) includesSubString: 'iguais']].

"---------- projeto ----------"
m zera. V porta: 47457.
p := P novo: 'C:\x\QUIOSQUE.rvt'.
teste value: 'novo: manda o template de arquitetura e o caminho' value: [x := m pedidos last. (x at: 'cmd') = 'new' and: [(x at: 'template') = P modeloPadrao and: [(x at: 'path') = 'C:\x\QUIOSQUE.rvt']]].
teste value: 'o template padrão existe nesta máquina' value: [P modeloPadrao asFileEntry exists].
exemplo := [:q |
	q dados: {'obra'. 'QUIOSQUE "ção"'. 'autor'. 'Fulano'}; nivel: 'Térreo' cota: 0; nivel: 'Cobertura' cota: 2.7; apagaNiveisSobrando;
	paredes: 'ext' contorno: {0@0. 5@0. 5@3. 0@3} esp: 0.15; parede: 'int' de: 3@0.075 ate: 3@2.925 esp: 0.1;
	porta: 'P1' em: 'ext/1' ponto: 1@0 medida: 0.9@2.1 abre: 1@1; porta: 'P2' em: 'int' ponto: 3@1 medida: 0.7@2.1 abre: 4@1 dobradica: 3@0 tipo: 'porta|door';
	janela: 'J1' em: 'ext/3' ponto: 1.5@3 medida: 1@1 peitoril: 1.1; janela: 'J2' em: 'ext/2' ponto: 5@1.5 medida: 0.6@0.6 peitoril: 1.5;
	piso: 'piso' contorno: {0@0. 5@0. 5@3. 0@3} esp: 0.1; laje: 'laje' contorno: {0@0. 5@0. 5@3. 0@3} esp: 0.12 beiral: 0.3; une: 'laje' com: 'ext/';
	ambiente: 'LOJA' em: 1.5@1.5; ambiente: 'DEPÓSITO' em: 4@1.5 numero: '02';
	planta: 'PLANTA' escala: 50; corte: 'CORTE AA' de: -0.5@1.5 ate: 5.5@1.5 escala: 50; fachada: #sul nome: 'FACHADA' escala: 50; perspectiva: 'PERSPECTIVA' escala: 50;
	etiquetas: 'PLANTA'; cotas: 'PLANTA'; cota: 'x1' na: 'PLANTA' em: 1.5@1 sentido: #x; cotasCorte: 'CORTE AA' em: 1.5@1.5; texto: 'n1' na: 'PLANTA' em: 1@1 diz: 'NOTA' altura: 2.5;
	tabelaAmbientes: 'AMBIENTES'; tabelaPortas: 'PORTAS'; tabelaJanelas: 'JANELAS'; tabela: 'PAREDES' categoria: 'Walls' campos: #('Tipo|Type' 'Comprimento|Length') ordem: #('Tipo|Type') totais: #('Comprimento|Length');
	folha: 'ARQ-01' nome: 'QUIOSQUE' formato: 'A2'; poe: 'PLANTA' em: 150@290; poe: 'AMBIENTES' em: 420@400;
	carimbo: {'obra'. 'QUIOSQUE'. 'titulo'. 'PLANTA'. 'rev'. 'R00'. 'escala'. '1:50'}; camposDaFolha: {'SHEET_DRAWN_BY'. 'X'}; revisao: 'R00 - EMISSÃO INICIAL' data: '27/12/2026';
	apaga: 'nada/'; codigo: 'Conta(BuiltInCategory.OST_Walls)' rotulo: 'conta'].
exemplo value: p.
teste value: 'a fila tem uma linha por mensagem (paredes = 4, cotas = 5; 44 contadas à mão)' value: [p fila size = 44 or: [p fila size printString , ' ' , (p fila collect: [:a | a key]) asArray printString]].
s := p script.
todas := [:t | s includesSubString: t].
teste value: 'paredes pela face externa: eixo a meia espessura, lado de fora à esquerda' value: [(todas value: 'UpParede("ext/1", 492.5, 7.5, 7.5, 7.5, 15, Lv("Térreo"), Lv("Cobertura"), 0, null)') or: [((s findTokens: (String with: Character lf)) detect: [:l | l includesSubString: 'ext/1'])]].
teste value: 'porta com lado de abrir e dobradiça' value: [todas value: 'UpAbertura("porta/P2", BuiltInCategory.OST_Doors, "int", 300, 100, 70, 210, 0, "P2", "porta|door", null, new double[] { 400, 100 }, new double[] { 300, 0 })'].
teste value: 'laje com beiral no nível de topo' value: [todas value: 'UpPisoEsp("laje", new double[] { -30, -30, 530, -30, 530, 330, -30, 330 }, 12, Lv("Cobertura"), 0, true)'].
teste value: 'corte da planta sobe acima do peitoril mais alto' value: [todas value: 'UpPlantaA("vista/PLANTA", Lv("Térreo"), "PLANTA", 50, 160, 40)'].
teste value: 'aspas e acento no C#' value: [todas value: 'Campos(doc.ProjectInformation, new string[] { "PROJECT_NAME", "QUIOSQUE \"ção\"", "PROJECT_AUTHOR", "Fulano" })'].
teste value: 'repetir a mensagem troca a linha, não duplica' value: [n := p fila size. p ambiente: 'LOJA' em: 1.4@1.5. p fila size = n and: [p script includesSubString: '"ambiente/LOJA", 140, 150']].
teste value: 'o C# de todas as mensagens compila contra a API do Revit 2025' value: [x := V compila: p script. x = 'ok' or: [x]].
teste value: 'o compilador acusa erro de verdade' value: [(V compila: 'UpAbertura(1);') includesSubString: 'ERRO'].
teste value: 'as leituras também compilam' value: [x := V compila: 'object a = ConfereFolha((ViewSheet)K("folha/A")); a = Tipos("x"); a = LeTabela((ViewSchedule)_vista("T")); a = Quantidades(); a = ExportaPdf(new View[] { (ViewSheet)K("folha/A") }, "p", "n", true); a = Foto("v", 1400);'. x = 'ok' or: [x]].
teste value: 'ensaia manda dry e guarda a fila' value: [n := p fila size. p ensaia. (m pedidos last at: 'dry') == true and: [p fila size = n]].
teste value: 'erro no meio: a fila continua, com o rótulo na mensagem' value: [
	m quando: 'JANELA_RUIM' devolve: (m falha: 'Exception: [janela J1] o vão não cabe' diag: nil).
	p codigo: 'JANELA_RUIM' rotulo: 'conta'. n := p fila size. x := erroDe value: [p aplica].
	((x includesSubString: '[janela J1]') and: [p fila size = n]) or: [x]].
teste value: 'consertar uma linha e aplicar esvazia a fila; o nome vai na transação' value: [p codigo: '1' rotulo: 'conta'. p aplica: 'modelo'. p fila isEmpty and: [(m pedidos last at: 'tx') = 'modelo']].
teste value: 'aplicar sem nada não chama o Revit' value: [n := m pedidos size. p aplica asString = 'nada na fila' and: [m pedidos size = n]].
teste value: 'atual devolve o projeto entre chamadas' value: [P atual == p].
teste value: 'quantidades em CSV com vírgula' value: [
	m quando: 'Quantidades()' devolve: (m ok: {'result'. {{'Parede'. 'Genérico - 150 mm; ext'. 15.4. 'm'}. {'Porta'. 'P1'. 2. 'un'}}}).
	p quantidadesEm: base , '\q.csv'.
	x := (ImperiumArquivo em: base , '\q.csv') linhas asArray. (x first: 3) = #('grupo;item;quantidade;unidade' 'Parede;Genérico - 150 mm, ext;15,4;m' 'Porta;P1;2;un') or: [x printString]].
teste value: 'conferencia da folha em linhas' value: [
	m quando: 'ConfereFolha(' devolve: (m ok: {'result'. #('ARQ-01: papel 594 x 420' 'PLANTA: 20,30 a 90,80')}).
	p conferencia asString = ('ARQ-01: papel 594 x 420' , (String with: Character lf) , 'PLANTA: 20,30 a 90,80')].
teste value: 'tabela do Revit vira ImperiumTabela, sem linha vazia' value: [
	m quando: 'LeTabela(' devolve: (m ok: {'result'. #(#('Nome' 'Área') #('' '') #('LOJA' '7,84'))}).
	x := p tabela: 'AMBIENTES'. x colunas asArray = #('Nome' 'Área') and: [x linhas size = 1]].
teste value: 'salva com o título esperado (não grava por cima de outro documento)' value: [p salva. (m pedidos last at: 'cmd') = 'save' and: [(m pedidos last at: 'esperado') = 'QUIOSQUE']].
teste value: 'pdf: recusa existente; pede pasta e nome sem extensão; acusa arquivo que não saiu' value: [
	(ImperiumArquivo em: base , '\ja.pdf') gravar: 'x' substituindo: true.
	x := erroDe value: [p pdf: base , '\ja.pdf']. z := erroDe value: [p pdf: base , '\nao_sai.pdf'].
	((x includesSubString: 'já existe') and: [(z includesSubString: 'não gerou') and: [(m pedidos last at: 'code') includesSubString: 'ExportaPdf(new View[] { (ViewSheet)K("folha/ARQ-01") }, ' , (ImperiumCs texto: base) , ', "nao_sai", true)']]) or: [x , z , (m pedidos last at: 'code')]].
teste value: 'erros de uso em uma linha' value: [ | q |
	q := P new.
	#(1 2 3 4) with: {[q parede: 'a' de: 0@0 ate: 1@0 esp: 0.1]. [q fachada: #cima nome: 'x' escala: 50]. [q poe: 'x' em: 1@1]. [q folha: 'A' nome: 'b' formato: 'A2'; carimbo: {'cor'. 'azul'}]} do: [:i :b | x := erroDe value: b. x = 'sem erro' ifTrue: [linhas add: '  caso ' , i printString , ' passou sem erro'. falha := falha + 1]].
	true].

teste value: 'o exemplo do LEIA-ME roda inteiro e o C# dele compila' value: [ | md i f |
	md := (ImperiumArquivo em: aqui , 'LEIA-ME.md') texto.
	i := (md indexOfSubCollection: '<!-- exemplo -->' startingAt: 1) + 16. i := (md indexOfSubCollection: 'smalltalk' startingAt: i) + 9.
	f := md indexOfSubCollection: '```' startingAt: i.
	m quando: 'ExportaPdf(' devolve: (m ok: {'result'. #('x')}).
	n := m pedidos size.
	x := md copyFrom: i to: f - 1. x := x copyReplaceAll: 'C:\x\' with: base , '\'.
	(ImperiumArquivo em: base , '\CASA_ARQ-01_R00.pdf') gravar: 'x' substituindo: true.
	x := erroDe value: [Compiler evaluate: x].
	z := (m pedidos allButFirst: n) select: [:q | (q at: 'cmd') = 'exec' and: [((q at: 'code') includesSubString: 'Fecho()') ]].
	((x includesSubString: 'CASA_ARQ-01_R00.pdf já existe') and: [z size = 1 and: [(V compila: ((z first at: 'code') allButFirst: 20)) = 'ok']]) or: [x , ' / ' , z size printString , ' / ' , (z ifEmpty: [''] ifNotEmpty: [V compila: ((z first at: 'code') allButFirst: 20)])]].

"---------- peças de prancha e trava de memória ----------"
teste value: 'peças novas: o C# de cada uma compila contra a API' value: [ | q |
	q := P new. q revit: V padrao.
	q nivel: 'Térreo' cota: 0; nivel: 'Cobertura' cota: 2.7; calcada: 'c' contorno: quadrado largura: 0.6 esp: 0.08; piso: 'x' contorno: quadrado furo: {1@1. 2@1. 2@2} esp: 0.1 nivel: 'Térreo' desloca: 0.02;
		porta: 'a' marcaDeTipo: 'P1' em: 'ext/1' ponto: 1@0 medida: 0.9@2.1 abre: 1@1; janela: 'b' marcaDeTipo: 'J1' em: 'ext/1' ponto: 3@0 medida: 1@1 peitoril: 1.1;
		linhasNivel: 'CORTE' esquerda: 5 direita: 30; preencheCorte: 'CORTE'; preencheCorte: 'PLANTA' cinza: 120 padrao: 'diagonal'; etiquetasDeTipo: 'PLANTA'; arruma: 'PLANTA'; tabelaPortasPorTipo: 'PORTAS'; tabelaJanelasPorTipo: 'JANELAS'.
	x := q script. s := x. z := V compila: x , ' ; Choques(_vista("PLANTA")); PreparaEtiquetas();'.
	(z = 'ok' and: [q fila size = 13]) or: [q fila size printString , ' ' , z]].
teste value: 'calçada: contorno de fora a 0,60 e furo no próprio contorno' value: [todas value: 'UpAnel("c", new double[] { -60, -60, 660, -60, 660, 460, -60, 460 }, new double[] { 0, 0, 600, 0, 600, 400, 0, 400 }, 8, Lv("Térreo"), 0)'].
teste value: 'porta por tipo: peça sem marca, tipo com o código' value: [todas value: 'UpAbertura("porta/a", BuiltInCategory.OST_Doors, "ext/1", 100, 0, 90, 210, 0, "", ".", "P1", new double[] { 100, 100 }, null, "P1")'].
teste value: 'etiquetar porta prepara a família antes da transação' value: [
	n := m pedidos size. p etiquetas: 'PLANTA'. p aplica. x := (m pedidos allButFirst: n) collect: [:q | q at: 'code' ifAbsent: ['']].
	(x size = 2 and: [(x first includesSubString: 'PreparaEtiquetas()') and: [x last includesSubString: 'Fecho()']]) or: [x printString]].
teste value: 'novo: com o mesmo arquivo aberto fecha-o antes e tira o vazio depois; com outro caminho, só cria' value: [
	m quando: '_velho.Close(false)' devolve: (m ok: {'result'. true}). m quando: 'StartsWith("vazio_")' devolve: (m ok: {'result'. nil}). n := m pedidos size.
	r novo: 'C:\x' modelo: 'T.rte' porCima: true. x := (m pedidos allButFirst: n) collect: [:q | q at: 'cmd']. n := m pedidos size.
	r novo: 'C:\outra\x' modelo: 'T.rte' porCima: true. z := (m pedidos allButFirst: n) collect: [:q | q at: 'cmd'].
	(x asArray = #('docs' 'exec' 'new' 'exec') and: [z asArray = #('docs' 'new')]) or: [x printString , z printString]].
teste value: 'o C# que fecha o arquivo aberto compila' value: [x := V compila: V codigoLimpaVazio , ' ' , (V codigoSolta: 'C:\a b\ção.rvt'). x = 'ok' or: [x]].
teste value: 'limite de RAM: padrão 58, ajustável até 80, recusa fora da faixa' value: [ | antes |
	antes := V limiteRam. V limiteRam: nil. x := {V limiteRam. (V limiteRam: 65; limiteRam). erroDe value: [V limiteRam: 95]}. V limiteRam: antes.
	((x first: 2) = #(58 65) and: [x last includesSubString: '95']) or: [x printString]].
teste value: 'recusa por RAM: valor lido, limite e como mudar' value: [
	x := V recusaDeRam: 'RAM 71,2 % (11,2 de 15,7 GB)'.
	((x includesSubString: 'RAM 71,2 %') and: [(x includesSubString: 'RAM ' , V limiteRam printString , ' %') and: [(x includesSubString: 'limiteRam: 60') and: [(V numeroDepoisDe: 'RAM ' em: x) = 71.2]]]) or: [x]].

"---------- especificação e conferência ----------"
teste value: 'especificação: o exemplo do ESPECIFICACAO_PROJETO.md é válido e o C# das três fases compila' value: [ | md i f e q |
	md := (ImperiumArquivo em: aqui , 'ESPECIFICACAO_PROJETO.md') texto.
	i := (md indexOfSubCollection: '<!-- exemplo -->' startingAt: 1) + 16. i := (md indexOfSubCollection: 'json' startingAt: i) + 4. f := md indexOfSubCollection: '```' startingAt: i.
	e := ImperiumRevitEspecificacao de: (md copyFrom: i to: f - 1). x := e valida. q := P new. q revit: V padrao. e projeto: q. s := ''.
	x isEmpty ifTrue: [#(enfileiraModelo enfileiraVistas enfileiraFolhas) do: [:k | e perform: k. s := s , (q script copyReplaceAll: 'Fecho()' with: '')]. x := V compila: s , ' Fecho(); ApagaChaves("a"); ConferePrancha("ARQ-01"); AreasAmbientes();'].
	x = 'ok' or: [x printString]].
teste value: 'especificação: parede solta vai ao eixo; porta do contorno abre para dentro; dobradiça na parede próxima; peças iguais' value: [
	#('UpParede("int2", 500, 7.5, 500, 392.5, 10' 'UpAbertura("porta/P1", BuiltInCategory.OST_Doors, "ext/1", 250, 7.5, 90, 210, 0, "", ".", "P1", new double[] { 250, 107.5 }, null, "P1")'
		'"porta/P2", BuiltInCategory.OST_Doors, "int2", 500, 100, 70, 210, 0, "", ".", "P2", new double[] { 600, 160 }, new double[] { 500, 0 }' '"janela/J1-2", BuiltInCategory.OST_Windows, "ext/3", 360, 392.5' 'UpPrancha("folha/ARQ-01", "ARQ-01", "LOJA", null, new string[] { "PLANTA BAIXA"') allSatisfy: [:k | (s includesSubString: k) or: [linhas add: '  falta ' , k. false]]].
teste value: 'especificação: todos os erros de uma vez, antes do Revit' value: [ | e |
	e := ImperiumRevitEspecificacao de: '{"arquivo": "C:\\x\\a.rvt", "cobertura": 1, "paredes": [{"contorno": [6, 4], "espessura": 1}], "portas": [{"marca": "P1", "em": [3, 2], "medida": [0.8, 2.1]}, {"marca": "P2", "em": [0.2, 0], "medida": [0.8, 2.1]}, {"marca": "P3", "em": [3, 0], "medida": [0.8, 2.1], "abre": "leste"}], "janelas": [{"marca": "J1", "em": [3.5, 0], "medida": [1, 1]}], "folhas": [{"vistas": ["NADA"]}]}'.
	x := e valida.
	(#('"cobertura"' '"espessura"' 'P1: o ponto 3;2' 'P2: o vão não cabe' 'ao longo da parede' 'P3 e J1 se sobrepõem' '"NADA"') allSatisfy: [:k | x anySatisfy: [:z1 | z1 includesSubString: k]]) and: [x size = 7 and: [(erroDe value: [e monta]) beginsWith: 'especificação com 7 erro']]] .
teste value: 'especificação: campo com tipo errado é acusado antes do Revit (totais da tabela, número escrito como texto)' value: [ | e |
	e := ImperiumRevitEspecificacao de: '{"arquivo": "C:\\x\\a.rvt", "paredes": [{"contorno": [6, 4]}], "janelas": [{"marca": "J1", "em": [3, 0], "medida": [1, 1], "peitoril": "1,10"}], "laje": {"beiral": true}, "tabelas": [{"tabela": "ESQ", "categoria": "Windows", "campos": ["Largura"], "totais": true}]}'.
	x := e valida.
	(x asArray = #('janelas: "peitoril" tem de ser um número' 'tabelas: "totais" tem de ser uma lista de textos' 'laje: "beiral" tem de ser um número')) or: [x printString]].
teste value: 'especificação: contorno em L, lado pelo rumo, corte olhando para leste' value: [ | e q |
	e := ImperiumRevitEspecificacao de: '{"arquivo": "C:\\x\\a.rvt", "paredes": [{"contorno": [[0,0],[8,0],[8,4],[5,4],[5,7],[0,7]]}], "portas": [{"marca": "P1", "parede": "ext/leste", "em": 2, "medida": [0.8, 2.1]}], "vistas": [{"planta": "P"}, {"corte": "BB", "x": 2, "olha": "leste"}], "laje": false}'.
	x := e valida. q := P new. q revit: V padrao. e projeto: q. e enfileiraModelo. e enfileiraVistas. s := q script.
	(x isEmpty and: [(s includesSubString: '"porta/P1", BuiltInCategory.OST_Doors, "ext/2", 792.5, 200') and: [(s includesSubString: 'UpCorteA("vista/BB", 200, 700, 200, 0') and: [(s includesSubString: 'UneParedes') not and: [(s includesSubString: 'CotaCorteAuto') not]]]]) or: [x printString , s]].
teste value: 'confere: devolve a lista como veio; vazia = nada a acertar' value: [
	m quando: 'ConferePrancha(' devolve: (m ok: {'result'. #('ARQ-01 | PLANTA | etiqueta P1 x ext/1 (2 x 1 mm) em 1; 0')}).
	x := p confere. (x size = 1 and: [(m pedidos last at: 'code') includesSubString: 'ConferePrancha(new string[] {  })']) or: [x printString , (m pedidos last at: 'code')]].

"---------- ponte fora do ar ----------"
teste value: 'queda no meio: insiste e volta a falar' value: [
	r := V porta: 47457. r esperas: #(1 2 2). r responde. r estado.
	m fecha. [(Delay forMilliseconds: 1500) wait. m := M em: 47457] fork.
	(r estado at: 'doc') = 'Casa ção'].
m fecha.
teste value: 'porta fixa fora do ar: erro claro e rápido' value: [
	n := Time millisecondClockValue. V porta: 47457. x := erroDe value: [V consultar: '1'].
	(x beginsWith: 'RevitBridge fora do ar na porta 47457') and: [Time millisecondClockValue - n < 8000]].
] ensure: [m ifNotNil: [m fecha]. V esquecer].
(String streamContents: [:w | linhas do: [:l | w nextPutAll: l; nextPut: Character lf]]) , 'OK ' , ok printString , ' / FALHA ' , falha printString
