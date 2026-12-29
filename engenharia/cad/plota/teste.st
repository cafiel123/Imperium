"Teste do módulo plota contra acc_plota.py, georref.py --aplica e terreno_offline.py, sobre os mesmos arquivos.
 Uso, numa cópia própria da imagem com o carrega.st do plota e o do desenho rodados: imperium.sh -bruto -max 0 -t 900 -f teste.st
 Responde as linhas que falharam, as informativas e o placar OK n / FALHA n. Espera a RAM antes de cada AutoCAD."
| aqui lib k ent ok falha rel checa erroDe info ram py le pdfs igual casa papeis dwg r r2 a b par json t0 nomes g rp tp perto tot antes d mm desenho p1 p2 lista unidade sobras |
aqui := ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\plota').
lib := ((ImperiumWin32 variavel: 'IMPERIUM_CAD_PY') ifNil: ['']) , '\'.
k := (ImperiumWin32 variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_cad\L\teste_' , Time primMillisecondClock printString.
ent := k , '\ent'. (ent , '\base') asDirectoryEntry assureExistence.
rel := WriteStream on: String new. ok := 0. falha := 0.
checa := [:n :bl | | v |
	v := [bl value] on: Error do: [:e | e return: 'ERRO ' , e description asString].
	v == true ifTrue: [ok := ok + 1] ifFalse: [falha := falha + 1. rel nextPutAll: 'FALHOU ' , n , ' -> ' , (ImperiumTexto corta: v printString em: 500); newLine]].
info := [:t | rel nextPutAll: '   ' , t; newLine].
erroDe := [:bl | [bl value. 'sem erro'] on: Error do: [:e | e return: e messageText asString]].
ram := [ | s |
	s := (Smalltalk at: #ImperiumRam ifAbsent: [nil]) ifNil: ['LIVRE'] ifNotNil: [:r | r espera: 62 minutos: 10].
	(s beginsWith: 'LIVRE') ifFalse: [ImperiumErro signal: 'RAM não baixou']].
py := [:args | | s | s := (ImperiumProcesso programa: 'python' argumentos: #('-B' '-X' 'utf8') , args) limite: 400; executa.
	s ok ifFalse: [ImperiumErro signal: 'python: ' , (ImperiumTexto corta: s erro em: 300)]. s].
json := [:f | (ImperiumJson ler: (ImperiumArquivo em: f) texto) dado].
pdfs := [:arqs | | f | f := k , '\pdf_' , Time primMillisecondClock printString , '.json'. py value: {aqui , '\gabarito.py'. 'pdf'. f} , arqs asArray. json value: f].
le := [:arqs | | f | f := k , '\le_' , Time primMillisecondClock printString , '.json'. py value: {aqui , '\gabarito.py'. 'le'. f} , arqs asArray. json value: f].
perto := [:x :y :t | (x - y) abs <= t].
"mesma folha, mesmo texto e nenhuma região diferente na imagem a 60 dpi"
igual := [:n :x :y | | j |
	j := pdfs value: {x. y}.
	checa value: n , ': páginas, folha e texto' value: [(j first at: 'paginas') = (j second at: 'paginas') and: [(j first at: 'mm') = (j second at: 'mm') and: [(j first at: 'palavras') = (j second at: 'palavras')]]].
	checa value: n , ': imagem' value: [ | dif |
		dif := (ImperiumPdfConfere em: x) diffCom: y pagina: 1 dpi: 60 em: k , '\dif_' , Time primMillisecondClock printString , '.png' diffPdf: false.
		dif regioes = 0 ifTrue: [true] ifFalse: [dif printString]]].

"0. desenhos de teste"
casa := ent , '\CASA_ARQ_R00.dwg'.
ImperiumAccoreWin copia: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\casa_autocad\metodo_antigo\CASA_ARQ_R00.dwg') para: casa.
py value: {aqui , '\gabarito.py'. 'gera'. ent}.
#('camadas' 'terreno' 'ruins' 'stb' 'comxref') do: [:n | ImperiumOda converter: ent , '\' , n , '.dxf' para: 'dwg' saida: ent].
ImperiumOda converter: ent , '\base\sub.dxf' para: 'dwg' saida: ent , '\base'.
papeis := ent , '\papeis.dwg'.
d := ImperiumDesenho novo: 'm'. d substitui; camada: 'L' cor: 6 espessura: 0.5; camada: 'T' cor: 2 espessura: 0.2.
d usa: {#textos->'T'. #cotas->'T'. #titulos->'T'. #quadros->'T'. #hachuras->'T'. #molduras->'L'}.
a := d modelo na: 0@0 escala: 100 faz: [:m | m camada: 'L'; retangulo: #(0 0 8 5). m texto: 'MODELO çãõ' em: 4@2.5 altura: 5 alinha: #meio].
#('A0' 'A1' 'A2' 'A3' 'A4') do: [:p | #(false true) do: [:ret | | f i |
	f := d folha: p , (ret ifTrue: ['-EM-PE'] ifFalse: ['-DEITADO']) formato: p retrato: ret.
	f moldura. i := f interna. f camada: 'L'.
	f vista: a centro: ((i at: 1) + (i at: 3) / 2) @ ((i at: 2) + (i at: 4) / 2) titulo: 'VISTA'.
	f texto: 'TOPO' em: ((i at: 1) + 5) @ ((i at: 4) - 12) altura: 6 alinha: #esquerda.
	f texto: 'BASE' em: ((i at: 3) - 5) @ ((i at: 2) + 5) altura: 6 alinha: #direita]].
desenho := d.
d dwg: papeis.
sobras := (ImperiumAccore pastaPadrao , '\_trabalho') asDirectoryEntry directoryNames asSet.
antes := {casa. papeis} collect: [:c | ImperiumAccoreWin sha256: c].

"1. papéis"
ram value.
checa value: 'papéis: a tabela existe no AutoCAD' value: [ImperiumAccPlota esquecePapeis. ImperiumAccPlota papeis size > 50 and: [ImperiumAccPlotaPapel todos allSatisfy: [:n | ImperiumAccPlota papeis includes: n]]].
checa value: 'papéis: não há A0, 2A0 nem 4A0 deitado' value: [(ImperiumAccPlota papeis select: [:n | (n includesSubString: 'A0 (1189.00 x 841') or: [(n includesSubString: 'A0 (1682.00 x 1189') or: [n includesSubString: 'A0 (2378']]]) isEmpty].
checa value: 'papéis: todos os ISO full bleed estão na tabela' value: [((ImperiumAccPlota papeis select: [:n | n beginsWith: 'ISO full bleed']) reject: [:n | ImperiumAccPlotaPapel todos includes: n]) isEmpty].
checa value: 'papel: nomes' value: [(ImperiumAccPlotaPapel nome: 'a0' deitado: true) = 'ISO full bleed A0 (841.00 x 1189.00 MM)' and: [(ImperiumAccPlotaPapel nome: 'A3' deitado: true) = 'ISO full bleed A3 (420.00 x 297.00 MM)' and: [(ImperiumAccPlotaPapel nome: 'A3' deitado: false) = 'ISO full bleed A3 (297.00 x 420.00 MM)' and: [(ImperiumAccPlotaPapel nome: 'X' deitado: true) isNil]]]].
checa value: 'papel: medidas em polegada' value: [ | v | v := ImperiumAccPlotaPapel medidasDoNome: 'ANSI A (11.00 x 8.50 Inches)'. perto value: v first value: 279.4 value: 0.001].

"2. todas as folhas da casa, com a configuração gravada"
ram value.
tp := Time millisecondsToRun: [rp := py value: {lib , 'acc_plota.py'. casa. '--todos'. '--saida'. k , '\py1'}].
ram value.
t0 := Time millisecondsToRun: [r := (ImperiumAccPlota em: casa) todas; saida: k , '\st1'; unico: 'CASA completa'; png: 50; roda].
info value: 'casa, 4 folhas A2: aqui ' , t0 printString , ' ms (com PNG e PDF único), acc_plota.py ' , tp printString , ' ms (sem)'.
checa value: 'casa: relato' value: [r ok and: [r itens size = 4 and: [r originalIntacto and: [r vazios isEmpty and: [r erros isEmpty and: [r perdidas isEmpty and: [(r printString includes: Character lf) not]]]]]]].
nomes := #('ARQ-01' 'ARQ-02' 'ARQ-03' 'ARQ-04').
checa value: 'casa: nomes dos PDFs' value: [(r itens collect: [:i | i pdf]) asArray = (nomes collect: [:n | k , '\st1\CASA_ARQ_R00 - ' , n , '.pdf']) asArray].
nomes do: [:n | igual value: 'casa ' , n value: k , '\py1\CASA_ARQ_R00 - ' , n , '.pdf' value: k , '\st1\CASA_ARQ_R00 - ' , n , '.pdf'].
checa value: 'casa: PNG das 4' value: [r itens allSatisfy: [:i | i imagem notNil and: [((i pdf copyFrom: 1 to: i pdf size - 4) , '-1.png') asFileEntry exists]]].
checa value: 'casa: único com 4 páginas na ordem' value: [ | j | j := pdfs value: {r unico} , r pdfs. (j first at: 'paginas') = 4 and: [(j first at: 'palavras') asArray = ((j allButFirst inject: #() into: [:x :y | x , (y at: 'palavras') asArray]))]].
checa value: 'casa: tabela' value: [r tabela linhas size = 4 and: [(r tabela coluna: 'situacao') asSet asArray = #('OK')]].
checa value: 'não sobrescreve' value: [(erroDe value: [(ImperiumAccPlota em: casa) layouts: 'ARQ-01'; saida: k , '\st1'; roda]) includesSubString: 'já existe'].

"3. A0 a A4, deitado e em pé, pelo que está gravado"
ram value. py value: {lib , 'acc_plota.py'. papeis. '--todos'. '--saida'. k , '\py2'}.
ram value. r := (ImperiumAccPlota em: papeis) todas; saida: k , '\st2'; roda.
checa value: 'papéis: 10 folhas' value: [r ok and: [r itens size = 10]].
lista := pdfs value: r pdfs. b := pdfs value: (r pdfs collect: [:c | c copyReplaceAll: '\st2\' with: '\py2\']).
1 to: r itens size do: [:n | | i medida deit |
	i := r itens at: n.
	deit := i nome endsWith: 'DEITADO'. medida := ImperiumAccPlotaPapel medidaDe: (i nome first: 2).
	checa value: 'papel ' , i nome , ': folha certa' value: [i folhaMm = (deit ifTrue: [medida reversed] ifFalse: [medida]) and: [i avisos isEmpty]].
	checa value: 'papel ' , i nome , ': desenho inteiro' value: [ | w | w := (lista at: n) at: 'palavras'. (w includes: 'TOPO') and: [(w includes: 'BASE') and: [(w includes: 'MODELO') and: [w includes: 'çãõ']]]].
	igual value: 'papel ' , i nome value: ((i pdf) copyReplaceAll: '\st2\' with: '\py2\') value: i pdf].

"4. papel trocado: A0 a A4, nos dois lados"
#('A0' 'A1' 'A2' 'A3' 'A4') do: [:s | | medida |
	medida := ImperiumAccPlotaPapel medidaDe: s.
	ram value. r := (ImperiumAccPlota em: papeis) layouts: #('A3-DEITADO' 'A3-EM-PE'); papel: s; saida: k , '\st3_' , s; roda.
	lista := pdfs value: r pdfs.
	checa value: 'papel: ' , s , ' sobre A3 deitado e em pé' value: [r ok and: [(r itens first folhaMm = medida reversed) and: [r itens second folhaMm = medida and: [
		lista allSatisfy: [:j | ((j at: 'palavras') includes: 'TOPO') and: [(j at: 'palavras') includes: 'BASE']]]]]].
	ram value. py value: {lib , 'acc_plota.py'. papeis. '--layouts'. 'A3-DEITADO'. '--papel'. s. '--saida'. k , '\py3_' , s}.
	igual value: 'papel: ' , s , ' deitado' value: k , '\py3_' , s , '\papeis - A3-DEITADO.pdf' value: r itens first pdf].
ram value. r := (ImperiumAccPlota em: papeis) layouts: 'A3-DEITADO'; papel: 'A4'; retrato; saida: k , '\st3_r'; roda.
checa value: 'papel: A4 em pé sobre A3 deitado' value: [ | j | j := pdfs value: r pdfs. r ok and: [r primeiro folhaMm = #(210 297) and: [(j first at: 'palavras') includes: 'BASE']]].
ram value. r := (ImperiumAccPlota em: papeis) layouts: 'A3-DEITADO'; retrato; saida: k , '\st3_a'; roda.
checa value: 'lado trocado sem papel: avisa' value: [r ok and: [r primeiro avisos first includesSubString: 'lado diferente']].
ram value. r := (ImperiumAccPlota em: papeis) layouts: 'A4-DEITADO'; papel: 'ISO expand A4 (210.00 x 297.00 MM)'; saida: k , '\st3_x'; roda.
checa value: 'papel pelo nome exato' value: [r ok and: [r primeiro folhaMm = #(297 210)]].
checa value: 'papel que não existe' value: [(erroDe value: [(ImperiumAccPlota em: papeis) layouts: 'A4-DEITADO'; papel: 'A9'; saida: k; roda]) includesSubString: 'papel não existe'].

"5. Model, escala, mono, CTB, extents e janela"
ram value. py value: {lib , 'acc_plota.py'. casa. '--model'. '--janela'. '0,0,10,8'. '--papel'. 'A4'. '--saida'. k , '\py4'}.
ram value. r := (ImperiumAccPlota em: casa) model: '0,0,10,8'; papel: 'A4'; saida: k , '\st4'; roda.
igual value: 'model A4' value: k , '\py4\CASA_ARQ_R00 - Model.pdf' value: r primeiro pdf.
ram value. py value: {lib , 'acc_plota.py'. casa. '--model'. '--janela'. '0,0,10,8'. '--papel'. 'A3'. '--mono'. '--saida'. k , '\py5'}.
ram value. r := (ImperiumAccPlota em: casa) model: #(10 8 0 0); mono; saida: k , '\st5'; roda.
igual value: 'model A3 mono' value: k , '\py5\CASA_ARQ_R00 - Model.pdf' value: r primeiro pdf.
ram value. r := (ImperiumAccPlota em: papeis) model: '-0.2,-0.2,8.2,5.2'; naEscala: 50; retrato; papel: 'A4'; saida: k , '\st6'; roda.
checa value: 'naEscala: 50, retângulo de 8 x 5 m = 160 x 100 mm' value: [ | c | c := ((pdfs value: r pdfs) first at: 'caixa') asArray.
	r primeiro folhaMm = #(210 297) and: [(perto value: (c at: 3) - (c at: 1) value: 160 value: 0.6) and: [perto value: (c at: 4) - (c at: 2) value: 100 value: 0.6]]].
checa value: 'naEscala: avisa o que não cabe' value: [ram value. r := (ImperiumAccPlota em: papeis) model: '-1,-1,9,6'; naEscala: 25; papel: 'A4'; saida: k , '\st7'; roda. r ok and: [r primeiro avisos first includesSubString: 'não cabe']].
ram value. py value: {lib , 'acc_plota.py'. casa. '--layouts'. 'ARQ-01'. '--ctb'. 'acad.ctb'. '--area'. 'extents'. '--saida'. k , '\py8'}.
ram value. r := (ImperiumAccPlota em: casa) layouts: 'arq-01'; ctb: 'acad.ctb'; area: 'extents'; saida: k , '\st8'; roda.
igual value: 'extents com acad.ctb' value: k , '\py8\CASA_ARQ_R00 - ARQ-01.pdf' value: r primeiro pdf.
ram value. py value: {lib , 'acc_plota.py'. casa. '--layouts'. 'ARQ-01'. '--area'. 'janela'. '--janela'. '400,10,590,150'. '--papel'. 'A3'. '--saida'. k , '\py9'}.
ram value. r := (ImperiumAccPlota em: casa) layouts: 'ARQ-01'; janela: '400,10,590,150'; papel: 'A3'; saida: k , '\st9'; roda.
igual value: 'janela do layout' value: k , '\py9\CASA_ARQ_R00 - ARQ-01.pdf' value: r primeiro pdf.
checa value: 'CTB que não existe: falha sem abrir o AutoCAD' value: [r := (ImperiumAccPlota em: casa) layouts: 'ARQ-01'; ctb: 'nada.ctb'; saida: k , '\st10'; roda.
	r ok not and: [(r faltas includesSubString: 'nada.ctb') and: [r segundos < 1.5]]].
ram value. ImperiumAccore filedia.
r := (ImperiumAccore em: casa) expr: '(setvar "TILEMODE" 1)'; expr: '(command "_.UCS" "_Z" 30)'; expr: '(command "_.PLAN" "_C")'; saida: k , '\giro'; sufixo: ''; roda.
ram value. r2 := (ImperiumAccPlota em: r primeiro saida) model: '0,0,10,8'; papel: 'A4'; saida: k , '\st11'; roda.
igual value: 'model com vista e UCS girados sai de norte para cima' value: k , '\st4\CASA_ARQ_R00 - Model.pdf' value: r2 primeiro pdf.

"6. papel gravado inválido, layout vazio, .stb, xref relativo"
ram value. rp := py value: {lib , 'acc_plota.py'. ent , '\ruins.dwg'. '--todos'. '--saida'. k , '\py12'}.
ram value. r := (ImperiumAccPlota em: ent , '\ruins.dwg') todas; saida: k , '\st12'; roda.
checa value: 'papel inválido: trocado e avisado' value: [r ok and: [(r itens collect: [:i | i folhaMm]) asArray first = #(841 594) and: [(r itens at: 2) folhaMm = #(297 420) and: [r itens allSatisfy: [:i | (i avisos first includesSubString: 'não existe no DWG To PDF') ]]]]].
checa value: 'papel inválido: avisa a medida diferente' value: [(r itens at: 3) avisos anySatisfy: [:x | x includesSubString: 'medidas da folha']].
checa value: 'layout vazio fora, como no Python' value: [r vazios = #('Layout1' 'VAZIO') and: [r vazios allSatisfy: [:x | rp saida includesSubString: 'VAZIO ' , x]]].
igual value: 'papel inválido A1' value: k , '\py12\ruins - RUIM A1.pdf' value: r itens first pdf.
ram value. r := (ImperiumAccPlota em: ent , '\stb.dwg') layouts: 'RUIM A1'; saida: k , '\st13'; roda.
checa value: '.stb: usa monochrome.stb' value: [r ok and: [r primeiro ctb = 'monochrome.stb']].
ram value. py value: {lib , 'acc_plota.py'. ent , '\comxref.dwg'. '--model'. '--janela=-1,-1,9,6'. '--saida'. k , '\py14'}.
ram value. r := (ImperiumAccPlota em: ent , '\comxref.dwg') model: '-1,-1,9,6'; saida: k , '\st14'; roda.
lista := pdfs value: {r primeiro pdf. k , '\py14\comxref - Model.pdf'}.
checa value: 'xref relativo aparece, aqui e no Python' value: [((lista first at: 'palavras') includes: 'XREF') and: [(lista second at: 'palavras') includes: 'XREF']].
checa value: 'xref que falta: informado' value: [r perdidas size = 1 and: [(r perdidas first includesSubString: 'nao_existe') and: [r printString includesSubString: '1 xref/imagem sem arquivo']]].

"7. guardas"
checa value: 'layout que não existe' value: [(erroDe value: [(ImperiumAccPlota em: casa) layouts: 'X'; saida: k; roda]) includesSubString: 'Há: ARQ-01, ARQ-02'].
checa value: 'nada a plotar' value: [(erroDe value: [(ImperiumAccPlota em: casa) roda]) includesSubString: 'diga o que plotar'].
checa value: 'arquivo que não existe' value: [(erroDe value: [ImperiumAccPlota em: ent , '\nada.dwg']) includesSubString: 'não existe'].
checa value: 'janela inválida' value: [((erroDe value: [(ImperiumAccPlota em: casa) model: '1,1,1,5']) includesSubString: 'janela') and: [(erroDe value: [(ImperiumAccPlota em: casa) model: #(1 2)]) includesSubString: 'janela']].
checa value: 'escala inválida' value: [(erroDe value: [(ImperiumAccPlota em: casa) escala: '1:x']) includesSubString: 'escala'].
"pastas protegidas de exemplo, no lugar da variável IMPERIUM_PROTEGIDOS; devolvidas logo depois"
ImperiumAccoreWin pastasProtegidas: #('C:\exemplo\acervo' 'X:\').
#('C:\exemplo\acervo' 'C:\exemplo\acervo\x' 'X:\x') do: [:p |
	checa value: 'acervo recusado: ' , p value: [(erroDe value: [(ImperiumAccPlota em: casa) layouts: 'ARQ-01'; saida: p; roda]) includesSubString: 'RECUSADO']].
ImperiumAccoreWin pastasProtegidas: nil.
checa value: 'substituir' value: [ | h | h := ImperiumAccoreWin sha256: k , '\st4\CASA_ARQ_R00 - Model.pdf'. ram value.
	r := (ImperiumAccPlota em: casa) model: '0,0,5,4'; papel: 'A4'; saida: k , '\st4'; substituir; roda. r ok and: [(ImperiumAccoreWin sha256: r primeiro pdf) ~= h]].
checa value: 'originais intactos' value: [({casa. papeis} collect: [:c | ImperiumAccoreWin sha256: c]) = antes].
checa value: 'papel recusado pelo AutoCAD: falha com motivo, sem travar' value: [ | guardados x |
	guardados := ImperiumAccPlota papeis. ram value.
	[ImperiumAccPlota classPool at: #Papeis put: guardados , #('Papel falso (100.00 x 50.00 MM)').
	x := (ImperiumAccPlota em: casa) layouts: 'ARQ-01'; papel: 'Papel falso (100.00 x 50.00 MM)'; tempo: 60; saida: k , '\st15'; roda] ensure: [ImperiumAccPlota classPool at: #Papeis put: guardados].
	x ok not and: [(x faltas includesSubString: 'papel não existe') and: [x arquivoLog notNil and: [ImperiumAccore filedia first = 1]]]].

"8. módulo desenho plotando por aqui"
ram value. d pdf: k , '\des\antes_*.pdf' folhas: #('A0-DEITADO' 'A3-EM-PE').
p1 := (Smalltalk at: #ImperiumDesPlota) class sourceCodeAt: #dwg:folhas:pasta:. p2 := (Smalltalk at: #ImperiumDesPlota) class sourceCodeAt: #une:em:.
[ImperiumAccPlota ligaAoDesenho. ram value.
checa value: 'desenho ligado' value: [d pdf: {k , '\des\depois_*.pdf'. k , '\des\junto.pdf'} folhas: #('A0-DEITADO' 'A3-EM-PE').
	((pdfs value: {k , '\des\junto.pdf'}) first at: 'paginas') = 2]]
	ensure: [{p1. p2} do: [:s | (Smalltalk at: #ImperiumDesPlota) class compile: s classified: 'plotagem']].
#('A0-DEITADO' 'A3-EM-PE') do: [:n | igual value: 'desenho ' , n value: k , '\des\antes_' , n , '.pdf' value: k , '\des\depois_' , n , '.pdf'].

"9. georreferência aplicada"
g := ImperiumGeorref texto: '0,0=495410.25,8411600.5; 10,5=495416.411244,8411609.330127; 3,8=495408.848076,8411608.428203'.
checa value: 'resíduo alto é recusado' value: [ | x | x := ImperiumGeorref texto: '0,0=10,5; 10,0=20,5; 0,10=10.5,15'. (erroDe value: [ImperiumAccPlotaGeorref aplica: x em: casa]) includesSubString: 'acima de 5 cm'].
g := ImperiumGeorref texto: '0,0=495410.25,8411600.5; 10,0=495418.910254,8411605.5'.
ram value. py value: {lib , 'georref.py'. '--par'. '0,0=495410.25,8411600.5'. '--par'. '10,0=495418.910254,8411605.5'. '--aplica'. casa. '--saida'. k , '\py_geo'}.
ram value. r := (ImperiumAccPlotaGeorref em: casa) georref: g; saida: k , '\st_geo'; roda.
checa value: 'georref: relato' value: [r ok and: [r originalIntacto and: [r mensagens includes: 'GEORREF 615 entidades']]].
lista := le value: {k , '\py_geo\CASA_ARQ_R00 - GEORREF.dwg'. r primeiro saida}.
checa value: 'georref: 615 entidades iguais às do Python' value: [lista first size = 615 and: [lista first = lista second]].
checa value: 'georref: LINE, LWPOLYLINE e CIRCLE contra a conta' value: [ | o n pior |
	o := ImperiumDwg abrir: casa. n := ImperiumDwg abrir: r primeiro saida. pior := 0.
	(o entidades tipos: #('LINE' 'LWPOLYLINE' 'CIRCLE')) do: [:e | | f pe pf |
		f := n handle: e handle. pe := e tipo = 'CIRCLE' ifTrue: [{e centro}] ifFalse: [e pontos]. pf := f tipo = 'CIRCLE' ifTrue: [{f centro}] ifFalse: [f pontos].
		pe with: pf do: [:u :v | | q | q := g aplica: {u at: 1. u at: 2}. pior := pior max: (((ImperiumTinUtil par: q) at: 1) - (v at: 1)) abs. pior := pior max: (((ImperiumTinUtil par: q) at: 2) - (v at: 2)) abs]].
	pior < 1.0e-5 ifTrue: [true] ifFalse: [pior]].
tot := [:c :f | | o n fora |
	o := ImperiumDwg abrir: ent , '\camadas.dwg'. n := ImperiumDwg abrir: f. fora := Set new.
	(o entidades tipo: 'LINE') do: [:e | | q v | q := ImperiumTinUtil par: (g aplica: {e pontos first at: 1. e pontos first at: 2}). v := (n handle: e handle) pontos first.
		(((q at: 1) - (v at: 1)) abs < 1.0e-5 and: [((q at: 2) - (v at: 2)) abs < 1.0e-5]) ifFalse: [fora add: e camada]].
	fora].
ram value. py value: {lib , 'georref.py'. '--par'. '0,0=495410.25,8411600.5'. '--par'. '10,0=495418.910254,8411605.5'. '--aplica'. ent , '\camadas.dwg'. '--saida'. k , '\py_geo'}.
ram value. r := (ImperiumAccPlotaGeorref em: ent , '\camadas.dwg') georref: g; saida: k , '\st_geo'; roda.
checa value: 'georref: camada travada, congelada e desligada vão junto' value: [ | s | s := tot value: nil value: r primeiro saida. s isEmpty ifTrue: [true] ifFalse: [s]].
checa value: 'georref.py: também leva a camada travada' value: [ | s | s := tot value: nil value: k , '\py_geo\camadas - GEORREF.dwg'. s isEmpty ifTrue: [true] ifFalse: [s]].
checa value: 'georref: situação das camadas devolvida' value: [ | o n | o := ImperiumDwg abrir: ent , '\camadas.dwg'. n := ImperiumDwg abrir: r primeiro saida.
	o camadas allSatisfy: [:c | | m | m := n camada: c nome. m travada = c travada and: [m congelada = c congelada and: [m ligada = c ligada]]]].

"10. padrões de camada contra o re do Python"
lista := (json value: ent , '\padroes.json') reject: [:x | (([(ImperiumAccPlotaPadrao de: (x at: 1)) acha: (x at: 2)] on: Error do: [:e | e return: e messageText]) = (x at: 3))].
checa value: 'padrão de camada: ' , (json value: ent , '\padroes.json') size printString , ' casos' value: [lista isEmpty ifTrue: [true] ifFalse: [lista asArray]].
checa value: 'padrão não suportado é recusado' value: [#('a{2}' '(?i)a' 'a**' '(a' 'a)' '\bA' '[ab' '*a') allSatisfy: [:x | (erroDe value: [ImperiumAccPlotaPadrao de: x]) includesSubString: 'não entendido']].

"11. terreno a partir do DWG"
mm := json value: ent , '\handles.json'.
unidade := [:n :arq :args :t :comPerfil :comVolume | | jp js |
	py value: {lib , 'terreno_offline.py'. arq} , args , {'--saida'. k , '\pt_' , n}.
	t gravaEm: k , '\stt_' , n.
	jp := json value: k , '\pt_' , n , '\terreno.json'. js := json value: k , '\stt_' , n , '\terreno.json'.
	checa value: 'terreno ' , n , ': pontos.csv idêntico' value: [(ImperiumAccoreWin sha256: k , '\pt_' , n , '\pontos.csv') = (ImperiumAccoreWin sha256: k , '\stt_' , n , '\pontos.csv')].
	checa value: 'terreno ' , n , ': triângulos e área' value: [(jp at: 'n_triangulos') = (js at: 'n_triangulos') and: [(jp at: 'n_pontos') = (js at: 'n_pontos') and: [perto value: (jp at: 'area_2d') value: (js at: 'area_2d') value: 1.0e-6]]].
	comPerfil ifTrue: [checa value: 'terreno ' , n , ': perfil.csv idêntico' value: [(ImperiumAccoreWin sha256: k , '\pt_' , n , '\perfil.csv') = (ImperiumAccoreWin sha256: k , '\stt_' , n , '\perfil.csv')]].
	comVolume ifTrue: [checa value: 'terreno ' , n , ': volume' value: [ | a1 b1 | a1 := jp at: 'volume'. b1 := js at: 'volume'.
		#('corte_m3' 'aterro_m3' 'area_poligono' 'area_amostrada' 'area_sem_cota') allSatisfy: [:c | perto value: (a1 at: c) value: (b1 at: c) value: 1.0e-6 * ((a1 at: c) abs max: 1)]]].
	info value: n , ': ' , (ImperiumTexto corta: t printString em: 330)].
a := ImperiumAccPlotaTerreno em: ent , '\terreno.dwg'.
a perfilHandle: (mm at: 'eixo') passo: 2; volumePlano: 12 poligonoHandle: (mm at: 'poligono') malha: 0.5 empolamento: 1.25.
unidade valueWithArguments: {'tudo'. ent , '\terreno.dwg'. {'--perfil-handle'. mm at: 'eixo'. '--passo'. '2'. '--plano'. '12'. '--poligono-handle'. mm at: 'poligono'. '--malha'. '0.5'. '--empolamento'. '1.25'}. a. true. true}.
a := (ImperiumAccPlotaTerreno em: ent , '\terreno.dxf') camadas: 'pto-topo|^pontos'; ignoraZ0; arestaMax: 12; yourself.
a perfilHandle: (mm at: 'linha'); volumePlano: 12 poligonoHandle: (mm at: 'poligono').
unidade valueWithArguments: {'filtrado'. ent , '\terreno.dxf'. {'--camadas'. 'pto-topo|^pontos'. '--ignora-z0'. '--aresta-max'. '12'. '--perfil-handle'. mm at: 'linha'. '--plano'. '12'. '--poligono-handle'. mm at: 'poligono'}. a. true. true}.
checa value: 'handle errado' value: [((erroDe value: [a linhaDe: 'FFFFF']) includesSubString: 'não existe') and: [(erroDe value: [a linhaDe: (mm at: 'circulo')]) includesSubString: 'é CIRCLE']].
checa value: 'camada sem ponto' value: [(erroDe value: [(ImperiumAccPlotaTerreno em: ent , '\terreno.dxf') camadas: 'NADA'; tin]) includesSubString: 'só 0 pontos'].

checa value: 'FILEDIA = 1' value: [ImperiumAccore filedia allSatisfy: [:x | x isNil or: [x = 1]]].
checa value: 'nenhuma pasta de trabalho deixada' value: [((ImperiumAccore pastaPadrao , '\_trabalho') asDirectoryEntry directoryNames asSet) = sobras].
rel nextPutAll: 'pasta: ' , k; newLine; nextPutAll: 'OK ' , ok printString , ' / FALHA ' , falha printString.
rel contents
