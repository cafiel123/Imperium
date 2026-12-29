"Teste do módulo accore. Copia os dois CASA_ARQ_R00.dwg para a pasta de trabalho e compara com a biblioteca Python (gabarito.py e acc_lote.py).
 Uso (cópia própria da imagem): imperium.sh -bruto -max 0 -t 900 -f teste.st   Answer uma linha por item e o placar OK n / FALHA n."
| aqui k ent lib rel ok falha checa erroDe py le perto t0 ms casas j r rc antes L L2 g g2 mod txt lin h1 h2 longo dest dest2 novos camada tPy tSt casa cx x |
aqui := ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\accore').
lib := ((ImperiumWin32 variavel: 'IMPERIUM_CAD_PY') ifNil: ['']) , ''.
k := (ImperiumWin32 variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_cad\B\teste_' , Time primMillisecondClock printString.
ent := k , '\entrada'. ent asDirectoryEntry assureExistence.
rel := WriteStream on: String new. ok := 0. falha := 0.
checa := [:n :b | | v |
	v := [b value] on: Error do: [:e | e return: 'ERRO ' , e description asString].
	v == true ifTrue: [ok := ok + 1. rel nextPutAll: 'ok     ' , n; newLine]
		ifFalse: [falha := falha + 1. rel nextPutAll: 'FALHOU ' , n , ' -> ' , (ImperiumTexto corta: v printString em: 400); newLine]].
erroDe := [:b | [b value. 'sem erro'] on: Error do: [:e | e return: e messageText asString]].
py := [:args | | s | s := (ImperiumProcesso programa: 'python' argumentos: #('-B' '-X' 'utf8') , args) limite: 400; executa.
	s ok ifFalse: [ImperiumErro signal: 'python: ' , (ImperiumTexto corta: s erro em: 300)]. s].
le := [:arqs | | f | f := k , '\le_' , Time primMillisecondClock printString , '.json'.
	py value: {aqui , '\gabarito.py'. 'le'. f} , arqs. (ImperiumJson ler: (ImperiumArquivo em: f) texto) dado].
perto := [:a :b | (a - b) abs < 1.0e-5].
casas := {ent , '\casa ação antigo.dwg'. ent , '\casa imperium.dwg'}.
ImperiumAccoreWin copia: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\casa_autocad\metodo_antigo\CASA_ARQ_R00.dwg') para: casas first.
ImperiumAccoreWin copia: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\casa_autocad\metodo_imperium\CASA_ARQ_R00.dwg') para: casas second.
antes := casas collect: [:c | ImperiumAccoreWin sha256: c].
"pastas protegidas de exemplo, no lugar da variável IMPERIUM_PROTEGIDOS; devolvidas no fim"
ImperiumAccoreWin pastasProtegidas: #('C:\exemplo\acervo' 'X:\').

"1. funções sem AutoCAD, contra o cad_comum.py"
py value: {aqui , '\gabarito.py'. 'puros'. k , '\puros.json'. casas first}.
j := (ImperiumJson ler: (ImperiumArquivo em: k , '\puros.json') texto) dado.
checa value: 'base sem comentários = tira_comentarios_lisp' value: [ImperiumLisp base asArray = (j at: 'base') asArray].
checa value: 'literal LISP = lisp_str' value: [((j at: 'textos') asArray collect: [:t | ImperiumLisp texto: t]) = (j at: 'literais') asArray].
checa value: 'caminho LISP = caminho_lisp' value: [(ImperiumLisp caminho: casas first) = (j at: 'caminho_lisp')].
checa value: 'SHA-256 = hashlib' value: [antes first = (j at: 'sha256')].
checa value: '.scr byte a byte = grava_scr' value: [(ImperiumAccore bytesDoScr: (j at: 'textos')) asArray = (j at: 'scr') asArray].
checa value: 'cabeçalho = CAB_SCR' value: [ImperiumAccore cabecalho asArray = (j at: 'cabecalho') asArray].
checa value: 'caminho real = realpath (10 casos)' value: [((j at: 'caminhos') asArray collect: [:c | ImperiumAccoreWin real: c]) = (j at: 'real') asArray
	or: [((j at: 'caminhos') asArray collect: [:c | ImperiumAccoreWin real: c]) , (j at: 'real') asArray]].
checa value: 'protegido: pasta, subpasta, unidade, barra comum, caixa e vizinha de nome parecido' value: [
	({'C:\exemplo\acervo'. 'c:/Exemplo/ACERVO/x.dwg'. 'X:\x.dwg'. 'C:\exemplo\acervo2\x.dwg'. 'C:\exemplo\trabalho\x.dwg'} collect: [:c | ImperiumAccoreWin protegido: c]) asArray = #(true true true false false)].
checa value: 'número: 5, 1/4, -0.5, UTM' value: [ | a | a := {5. -0.5. 8411234.5678. -490000.5. 1/4. 1.0e-7. 12345678.0. 0. 1.0e20} collect: [:n | ImperiumLisp real: n].
	a = #('5.0' '-0.5' '8411234.5678' '-490000.5' '0.25' '0.0000001' '12345678.0' '0.0' '1.0e20') or: [a]].
checa value: 'recusas: ponto, cor, parêntese, aspas, formato' value: [
	{[ImperiumLisp ponto: 3]. [ImperiumLisp new camada: 'a' cor: 300]. [ImperiumLisp new cru: '(princ "a"']. [ImperiumLisp new cru: '(princ "a)']. [(ImperiumAccore em: casas first) formato: '1999']}
		allSatisfy: [:b | ((erroDe value: b) beginsWith: 'Imperium')]].
checa value: 'recusa: saída no acervo, console no acervo, arquivo inexistente, sem LISP' value: [
	((erroDe value: [(ImperiumAccore em: casas first) saida: 'C:\exemplo\acervo\x'; expr: '(princ)'; roda]) beginsWith: 'RECUSADO')
	and: [((erroDe value: [ImperiumAccore rodaCopia: 'C:\exemplo\acervo\x.dwg' linhas: #() tempo: 5 produto: nil]) beginsWith: 'RECUSADO')
	and: [((erroDe value: [ImperiumAccore em: ent , '\nao.dwg']) includesSubString: 'não existe')
	and: [((erroDe value: [(ImperiumAccore em: casas first) roda]) includesSubString: 'informe')]]]].
checa value: 'recusa: saída igual à entrada' value: [(erroDe value: [(ImperiumAccore em: casas first) saida: ent; sufixo: ''; substituir; expr: '(princ)'; roda]) beginsWith: 'RECUSADO: a saída é'].

"2. consulta, contra o acc_lote.py --consulta"
t0 := Time primMillisecondClock.
r := ImperiumAccore contaCamadas: ent , '\*.dwg'.
tSt := Time primMillisecondClock - t0.
rel nextPutAll: r printString; newLine.
t0 := Time primMillisecondClock.
py value: {lib , '\acc_lote.py'. ent , '\*.dwg'. '--expr'. '(cav-conta-camadas)'. '--consulta'. '--saida'. k , '\py'}.
tPy := Time primMillisecondClock - t0.
j := (ImperiumJson ler: (ImperiumArquivo em: k , '\py\consulta.json') texto) dado.
checa value: 'consulta: 2 arquivos ok, original_intacto' value: [r ok and: [r itens size = 2 and: [r originalIntacto]]].
checa value: 'consulta: mensagens = marcas do acc_lote.py, linha por linha, nos dois' value: [
	(r itens collect: [:i | (i mensagens collect: [:m | '@@' , m]) asArray]) asArray = (j collect: [:d | (d at: 'marcas') asArray]) asArray].
g := le value: casas.
checa value: 'consulta: contagem por camada = ezdxf (menos a viewport geral de cada folha)' value: [
	(1 to: 2) allSatisfy: [:n | | d | d := (r itens at: n) camadas. (d inject: 0 into: [:s :v | s + v]) between: ((g at: n) at: 'camadas') sum - 12 and: ((g at: n) at: 'camadas') sum]].
checa value: 'tabela: 20 linhas' value: [r camadas size = 20 and: [r tabela size = 20]].
checa value: 'variáveis' value: [ | v | v := ((ImperiumAccore em: casas second) consulta; lisp: (ImperiumLisp new var: #('INSUNITS' 'DIMASSOC' 'NAOEXISTE' 'ACADVER')); roda) primeiro variaveis.
	((v at: 'INSUNITS') = '6' and: [(v at: 'NAOEXISTE') = 'nil' and: [(v at: 'ACADVER') beginsWith: '25']]) or: [v]].

"3. gravação: uma chamada de cada função de desenho e edição"
mod := (g at: 1) at: 'ents'.
txt := mod detect: [:e | (e at: 'tipo') = 'TEXT']. lin := mod detect: [:e | (e at: 'tipo') = 'LINE'].
h1 := txt at: 'handle'. h2 := lin at: 'handle'. x := (mod reverse detect: [:e | (e at: 'tipo') = 'CIRCLE']) at: 'handle'.
camada := 'TESTE ação Ø ≥ m²'.
longo := String streamContents: [:ws | 1 to: 60 do: [:n | ws nextPutAll: 'trecho ' , n printString , ' ção; ']].
L := ImperiumLisp new
	camada: camada cor: 3 tipo: 'DASHED' espessura: 0.3;
	camada: 'TESTE 2' cor: 5;
	pl: camada pontos: {100@100. 110.5@100. 110.5@105.25. 100@105.25} fechada: true;
	pl: camada pontos: ((1 to: 40) collect: [:n | (100 + n) @ (n / 3)]) fechada: false;
	linha: camada de: 100@110 ate: #(110 112 0);
	circulo: camada centro: 105@120 raio: 1.75;
	texto: camada em: 100@130 altura: 0.25 texto: 'Área "útil" = 15 m²; Ø 32 \ ≥ 2 ação';
	texto: camada em: 100@131 altura: 0.25 texto: 'girado' rotacao: 90 estilo: 'NAO EXISTE';
	mtexto: camada em: 100@140 altura: 0.25 largura: 8 texto: 'linha um' , (String with: Character lf) , 'linha dois ação';
	mtexto: camada em: 100@150 altura: 0.25 largura: 8 texto: longo;
	cota: camada de: 100@100 ate: 110.5@100 linha: 105@98;
	cru: '(entmake (list (quote (0 . "BLOCK")) (quote (2 . "BL TESTE")) (quote (70 . 0)) (quote (10 0.0 0.0 0.0)))) ; comentário
(entmake (list (quote (0 . "CIRCLE")) (quote (8 . "0")) (quote (10 0.0 0.0 0.0)) (quote (40 . 0.5))))

(entmake (list (quote (0 . "ENDBLK"))))';
	bloco: 'BL TESTE' camada: camada em: 120@100 escala: 2 rotacao: 45;
	bloco: 'NAO HA' camada: camada em: 120@100 escala: 1 rotacao: 0;
	hachura: camada padrao: 'SOLID' escala: 1 pontos: {130@100. 135@100. 135@104};
	hachura: camada padrao: 'ANSI31' escala: 0.1 pontos: {140@100. 145@100. 145@104. 140@104};
	trocaTexto: h1 por: 'TROCADO ação';
	moveHandles: {h2} dx: 1000 dy: 0.5;
	apaga: x; apaga: 'FFFFFF';
	linha: 'TESTE 2' de: 0@0 ate: 1@1;
	moveCamada: 'TESTE 2' para: camada;
	msg: 'fim ção';
	yourself.
dest := k , '\saida'.
r := (ImperiumAccore em: casas first) lisp: L; sufixo: ' - R01'; saida: dest; roda.
rel nextPutAll: r printString; newLine.
checa value: 'gravação ok e original intacto' value: [r ok and: [r originalIntacto and: [r primeiro saida = (dest , '\casa ação antigo - R01.dwg') and: [r primeiro saida asFileEntry exists]]]].
checa value: 'mensagens da gravação' value: [ | m | m := r mensagens asArray.
	m = {'ERRO bloco inexistente: NAO HA'. 'MOVE-H 1 de 1'. 'ERRO handle FFFFFF não existe'. 'MOVE-CAMADA TESTE 2|' , camada , '|1'. 'fim ção'} or: [m]].
L gravaEm: k , '\rodada.lsp'.
(ImperiumArquivo em: k , '\chamadas.lsp') gravar: L fonte.
py value: {lib , '\acc_lote.py'. casas first. '--lisp'. k , '\chamadas.lsp'. '--saida'. k , '\py'. '--sufixo'. ' - PY'}.
L2 := (ImperiumAccore em: casas first) semBase; lisp: k , '\rodada.lsp'; sufixo: ' - UNICO'; saida: dest; roda.
g2 := le value: {r primeiro saida. k , '\py\casa ação antigo - PY.dwg'. L2 primeiro saida}.
checa value: 'cópia do Smalltalk = cópia do acc_lote.py, entidade por entidade (ezdxf)' value: [(g2 at: 1) = (g2 at: 2)
	or: [{((g2 at: 1) at: 'ents') size. ((g2 at: 2) at: 'ents') size}]].
checa value: 'gravaEm: (.lsp único, sem a base) dá a mesma cópia' value: [(g2 at: 1) = (g2 at: 3)].
novos := ((g2 at: 1) at: 'ents') select: [:e | (e at: 'camada') = camada].
casa := [:tipo | novos select: [:e | (e at: 'tipo') = tipo]].
checa value: 'camada com acento, cor 3 e 0,30 mm' value: [(((g2 at: 1) at: 'cores') at: camada) = 3 and: [(((g2 at: 1) at: 'espessuras') at: camada) = 30]].
checa value: 'polilinhas: 4 pontos fechada e 40 aberta' value: [ | p | p := casa value: 'LWPOLYLINE'.
	p size = 2 and: [p first at: 'fechada'] and: [((p first at: 'pts') asArray collect: [:q | q asArray]) = #(#(100.0 100.0) #(110.5 100.0) #(110.5 105.25) #(100.0 105.25))]
		and: [(p second at: 'pts') size = 40 and: [perto value: (p second at: 'pts') last second value: 40/3]]].
checa value: 'texto com acento, aspas, barra e símbolo, letra por letra' value: [(casa value: 'TEXT') anySatisfy: [:e | (e at: 'texto') = 'Área "útil" = 15 m²; Ø 32 \ ≥ 2 ação']].
checa value: 'cota mede 10,50' value: [ | c | c := casa value: 'DIMENSION'. c size = 1 and: [perto value: (c first at: 'medida') value: 10.5]].
checa value: 'mtexto: quebra vira \P; texto de ' , longo size printString , ' caracteres inteiro' value: [ | m | m := casa value: 'MTEXT'.
	((m anySatisfy: [:e | (e at: 'texto') = 'linha um\Plinha dois ação']) and: [m anySatisfy: [:e | (e at: 'texto') = longo]]) or: [m collect: [:e | (e at: 'texto') size]]].
checa value: 'círculo, 2 linhas, bloco e 2 hachuras' value: [((casa value: 'CIRCLE') first at: 'raio') = 1.75 and: [(casa value: 'LINE') size = 2 and: [((casa value: 'INSERT') first at: 'bloco') = 'BL TESTE' and: [(casa value: 'HATCH') size = 2]]]].
cx := (g2 at: 1) at: 'ents'.
checa value: 'handle: texto trocado, linha movida 1000, círculo apagado' value: [ | a b |
	a := cx detect: [:e | (e at: 'handle') = h1]. b := cx detect: [:e | (e at: 'handle') = h2].
	(a at: 'texto') = 'TROCADO ação' and: [(perto value: (b at: 'pts') first first value: (lin at: 'pts') first first + 1000) and: [cx noneSatisfy: [:e | (e at: 'handle') = x]]]].
checa value: 'nada mais mudou: entidades do Model = antes - 1 + 13' value: [cx size = (mod size - 1 + 13) or: [{cx size. mod size}]].

"4. saída existente, substituir, falhas e limite de tempo"
r := (ImperiumAccore em: casas first) lisp: (ImperiumLisp new msg: 'x'); sufixo: ' - R01'; saida: dest; roda.
checa value: 'saída existente é pulada, nada roda' value: [r ok not and: [r primeiro pulado and: [r primeiro rodada isNil]]].
j := ImperiumAccoreWin sha256: dest , '\casa ação antigo - R01.dwg'.
r := (ImperiumAccore em: casas first) lisp: (ImperiumLisp new camada: 'SO ESTA' cor: 1); sufixo: ' - R01'; saida: dest; substituir; roda.
checa value: 'substituir troca a saída' value: [r ok and: [(ImperiumAccoreWin sha256: dest , '\casa ação antigo - R01.dwg') ~= j]].
r := (ImperiumAccore em: casas first) consulta; saida: dest; tempo: 4; semBase; expr: '(while T (setq a 1))'; roda.
checa value: 'laço infinito: tempo esgotado, processo morto, log gravado, FILEDIA 1/1' value: [
	(r ok not and: [r primeiro motivo = 'TEMPO ESGOTADO' and: [(ImperiumWin32 vivo: r primeiro rodada pid) not and: [r primeiro arquivoLog asFileEntry exists and: [r filedia = #(1 1)]]]]) or: [r printString]].
r := (ImperiumAccore em: casas first) consulta; expr: '(+ 1 "a")'; expr: '(funcao-que-nao-ha)'; roda.
checa value: 'erro de LISP aparece no relato' value: [r erros size >= 2 or: [r erros asArray]].
r := (ImperiumAccore em: casas first) lisp: (ImperiumLisp new camada: 'K' cor: 1; cota: 'K' de: 0@0 ate: 5@0 linha: 2@ -1 estilo: 'Standard'; yourself); expr: '(+ 1 "a")';
	lisp: (ImperiumLisp new linha: 'K' de: 0@0 ate: 1@1; msg: 'depois'; yourself); sufixo: ' - ERRO'; saida: dest; roda.
g2 := le value: {r primeiro saida}.
checa value: 'erro no meio: conta 1 erro, segue e salva; cota com estilo' value: [
	(r ok and: [r erros size = 1 and: [r mensagens asArray = #('depois') and: [(((g2 first at: 'ents') select: [:e | (e at: 'camada') = 'K']) collect: [:e | e at: 'tipo']) asArray = #('DIMENSION' 'LINE')]]]) or: [r printString]].
checa value: 'baixo nível: rodaCopia sobre cópia própria, pasta corrente = a da cópia, pasta apagada' value: [ | p c b |
	p := ImperiumAccore novaPasta. c := ImperiumAccoreWin copia: casas first para: p , '\entrada.dwg'.
	b := ImperiumAccore rodaCopia: c linhas: ImperiumAccore cabecalho , ImperiumLisp base , #('(command "_.ZOOM" "_E")' '(cav-msg (getvar "DWGPREFIX"))') , ImperiumAccore rodape tempo: 300 produto: nil.
	(b terminou and: [b motivo isNil and: [b mensagens asArray = {p , '\'} and: [(ImperiumAccore apagaPasta: p) and: [p asDirectoryEntry exists not]]]]) or: [b printString]].
"Civil 3D"
r := (ImperiumAccore em: casas second) consulta; c3d; lisp: (ImperiumLisp new contaCamadas); roda.
rel nextPutAll: 'C3D: ' , r printString; newLine.
checa value: 'produto C3D: mesma contagem' value: [r ok and: [r mensagens size = 10]].

"5. conjunto: georref, insere, xref, limpa, mono, papel, DXF"
r := (ImperiumAccore em: casas second) lisp: (ImperiumLisp new georref: 30 escala: 2 tx: 490000.5 ty: 8411000.25; yourself); saida: dest; sufixo: ' - GEO'; formato: 'DXF'; roda.
g2 := le value: {r primeiro saida. casas second}.
checa value: 'georref em DXF: p'' = e.R.p + t em todas as linhas' value: [ | n a b |
	n := 0. a := Dictionary new. ((g2 at: 2) at: 'ents') do: [:e | (e at: 'tipo') = 'LINE' ifTrue: [a at: (e at: 'handle') put: (e at: 'pts')]].
	((g2 at: 1) at: 'ents') do: [:e | (e at: 'tipo') = 'LINE' ifTrue: [ | p q c s | p := (a at: (e at: 'handle')) first. q := (e at: 'pts') first. c := 30 degreesToRadians cos. s := 30 degreesToRadians sin.
		((perto value: q first value: 2 * ((c * p first) - (s * p second)) + 490000.5) and: [perto value: q second value: 2 * ((s * p first) + (c * p second)) + 8411000.25]) ifTrue: [n := n + 1]]].
	(n > 50 and: [n = a size]) or: [{n. a size. r printString}]].
r := (ImperiumAccore em: casas second) lisp: (ImperiumLisp new xrefSobrepor: casas first em: 0@0 escala: 1; insereDwg: casas first em: 500@0; yourself); saida: dest; sufixo: ' - JUNTO'; roda.
g2 := le value: {r primeiro saida}.
checa value: 'xref absoluto em sobreposição e DWG inserido explodido' value: [
	((g2 first at: 'xrefs') size = 1 and: [((g2 first at: 'xrefs') first asLowercase copyReplaceAll: '/' with: '\') = casas first asLowercase
		and: [(g2 first at: 'ents') size >= (((g at: 1) at: 'ents') size + ((g at: 2) at: 'ents') size)]]) or: [{r printString. g2 first at: 'xrefs'. (g2 first at: 'ents') size}]].
L2 := ImperiumLisp new layout: 'ARQ-01'; texto: '0' em: 10@10 altura: 3 texto: 'NO PAPEL'; limpa; mono; yourself.
r := (ImperiumAccore em: casas second) lisp: L2; saida: dest; sufixo: ' - MONO'; roda.
rel nextPutAll: 'mono: ' , r printString; newLine.
g2 := le value: {r primeiro saida}.
checa value: 'limpa e mono: cores 7 ou cinza; texto na folha, não no Model' value: [
	((g2 first at: 'cores') values allSatisfy: [:c | #(7 8 9 250 251 252 253 254) includes: c abs]) and: [(r mensagens includes: 'LIMPA ok') and: [((g2 first at: 'ents') noneSatisfy: [:e | (e at: 'texto' ifAbsent: ['']) = 'NO PAPEL'])
		and: [((g2 first at: 'camadas') at: '0') = ((((g at: 2) at: 'camadas') at: '0') + 1)]]]].

(ImperiumArquivo em: k , '\um.scr') gravar: '_.CIRCLE 700,700 3'.
(ImperiumArquivo em: k , '\um.lsp') gravar: '; comentário
(defun minha (x) (cav-msg (strcat "ARQ ação " x))) ; fim

(minha "ok")'.
r := (ImperiumAccore em: casas second) lisp: k , '\um.lsp'; lisp: (ImperiumLisp new camada: 'OUTRA' cor: 2; corrente: '0'; model; yourself); scr: k , '\um.scr'; formato: '2010'; saida: dest; sufixo: ' - 2010'; guardaLog; roda.
g2 := le value: {r primeiro saida}.
checa value: 'lsp e scr de arquivo, corrente, formato 2010, log guardado' value: [
	(r mensagens asArray = #('ARQ ação ok') and: [((ImperiumArquivo em: r primeiro saida) bytes copyFrom: 1 to: 6) asString = 'AC1024' and: [r primeiro arquivoLog asFileEntry exists
		and: [(g2 first at: 'ents') anySatisfy: [:e | (e at: 'raio' ifAbsent: [0]) = 3.0 and: [(e at: 'camada') = '0']]]]]) or: [{r printString. r mensagens asArray. ((ImperiumArquivo em: r primeiro saida) bytes copyFrom: 1 to: 6) asString}]].

"6. fim"
checa value: 'originais iguais, SHA-256' value: [(casas collect: [:c | ImperiumAccoreWin sha256: c]) = antes].
checa value: 'relato em JSON' value: [r gravaJson: k , '\relato.json'. ((ImperiumJson ler: (ImperiumArquivo em: k , '\relato.json') texto) em: '0.original_intacto') = true].
ImperiumAccoreWin gravaFiledia: 0.
checa value: 'FILEDIA: zerado de propósito e devolvido nos dois perfis' value: [ImperiumAccore filedia = #(0 0) and: [ImperiumAccore restauraFiledia = #('ACAD-8101:409' 'ACAD-8100:409') and: [ImperiumAccore filedia = #(1 1)]]].
ImperiumAccore restauraFiledia.
checa value: 'pasta de trabalho vazia no fim' value: [(ImperiumAccore pastaPadrao , '\_trabalho') asDirectoryEntry children isEmpty].
k asDirectoryEntry recursiveDelete.
ImperiumAccoreWin pastasProtegidas: nil.
rel nextPutAll: 'consulta nos 2 DWG: Smalltalk ' , tSt printString , ' ms; acc_lote.py ' , tPy printString , ' ms'; newLine.
rel nextPutAll: 'OK ' , ok printString , ' / FALHA ' , falha printString.
rel contents
