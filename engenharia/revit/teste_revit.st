"Prova da família Revit no Revit 2025 de verdade: um quiosque de 5 x 3 m do zero à folha em PDF, com leitura de volta. Só roda numa instância aberta por ImperiumRevitVivo abreRevit: (é o que o prova_revit.sh faz).
 Grava só em %LOCALAPPDATA%\imperium_trabalho\imperium_inc\W07\revit\<hora>. FALHA 0 = aprovado; as linhas MEDIDA e LIDO são para olhar.
 Uso: imperium.sh -bruto -max 0 -t 900 -f teste_revit.st"
| V P p r x n base ok falha linhas teste mede exemplo resumo cotas txt |
V := Smalltalk at: #ImperiumRevitVivo. P := Smalltalk at: #ImperiumRevitProjeto.
V pid ifNil: [^'recusado: a instância não foi aberta por ImperiumRevitVivo abreRevit:, pode ser a do usuário'].
base := (ImperiumWin32 variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_inc\W07\revit\' , ((DateAndTime now printString copyFrom: 1 to: 19) copyReplaceAll: ':' with: '-').
base asDirectoryEntry assureExistence.
ok := 0. falha := 0. linhas := OrderedCollection new.
teste := [:nome :bloco | | v t0 |
	t0 := Time millisecondClockValue.
	v := [bloco value] on: Error do: [:e | e return: 'erro: ' , e class name , ' ' , e description].
	t0 := ' [' , (Time millisecondClockValue - t0) printString , ' ms]'.
	v == true ifTrue: [ok := ok + 1. linhas add: 'ok ' , nome , t0] ifFalse: [falha := falha + 1. linhas add: 'FALHA ' , nome , t0 , ': ' , ((v asString) copyFrom: 1 to: (v asString size min: 900))].
	(ImperiumArquivo em: base , '\resultado.txt') gravar: (String streamContents: [:w | linhas do: [:l | w nextPutAll: l; nextPut: Character lf]]) substituindo: true].
mede := [:nome :bloco | | t0 y | t0 := Time millisecondClockValue. y := bloco value. linhas add: '  MEDIDA ' , nome , ': ' , (Time millisecondClockValue - t0) printString , ' ms'. y].
resumo := [:resposta :chave | ((resposta resultado at: 'log') ifNil: [Dictionary new]) at: chave ifAbsent: [0]].
exemplo := [:q |
	q dados: {'obra'. 'QUIOSQUE'. 'autor'. 'RESPONSÁVEL'}; nivel: 'Térreo' cota: 0; nivel: 'Cobertura' cota: 2.7;
	paredes: 'ext' contorno: {0@0. 5@0. 5@3. 0@3} esp: 0.15; parede: 'int' de: 3@0.075 ate: 3@2.925 esp: 0.1;
	porta: 'P1' em: 'ext/1' ponto: 1@0 medida: 0.9@2.1 abre: 1@1; porta: 'P2' em: 'int' ponto: 3@1 medida: 0.7@2.1 abre: 4@1 dobradica: 3@0 tipo: nil;
	janela: 'J1' em: 'ext/3' ponto: 1.5@3 medida: 1@1 peitoril: 1.1; janela: 'J2' em: 'ext/2' ponto: 5@1.5 medida: 0.6@0.6 peitoril: 1.5;
	piso: 'piso' contorno: {0@0. 5@0. 5@3. 0@3} esp: 0.1; laje: 'laje' contorno: {0@0. 5@0. 5@3. 0@3} esp: 0.12 beiral: 0.3; une: 'laje' com: 'ext/'; une: 'laje' com: 'int';
	ambiente: 'LOJA' em: 1.5@1.5 numero: '01'; ambiente: 'DEPÓSITO' em: 4.15@1.5 numero: '02'].

teste value: 'documento novo pelo template de arquitetura' value: [mede value: 'novo' value: [p := P novo: base , '\QUIOSQUE.rvt']. (base , '\QUIOSQUE.rvt') asFileEntry exists].
teste value: 'biblioteca com os extras entra no REPL' value: [r := V padrao carregaLib. linhas add: '  LIDO ' , r printString. r ok].
teste value: 'famílias do template (para o LEIA-ME)' value: [
	#('^Portas|^Doors' '^Janelas|^Windows' '^Identif|^Etiq|Tags' 'Margem|Carimbo|Title|Bloco' '^Parede .*Gen|^Piso .*Gen' '^Cota .*Linear|^Texto') do: [:q | linhas add: '  LIDO ' , q , ' = ' , (p tipos: q) printString]. true].
exemplo value: p.
teste value: 'ensaio mostra o que mudaria e desfaz' value: [
	n := V consultar: 'Conta(BuiltInCategory.OST_Walls)'. x := p ensaia. linhas add: '  LIDO ' , x printString.
	x ensaio and: [(V consultar: 'Conta(BuiltInCategory.OST_Walls)') = n and: [p fila notEmpty]]].
teste value: 'modelo aplicado numa transação, sem aviso do Revit' value: [r := mede value: 'modelo' value: [p aplica: 'modelo']. linhas add: '  LIDO ' , r printString. r ok and: [r avisos isEmpty or: [r avisos printString]]].
teste value: 'níveis: nome e cota, aproveitando os do template' value: [x := p niveis. linhas add: '  LIDO ' , x printString. (x anySatisfy: [:a | a key = 'Térreo' and: [a value = 0]]) and: [(x anySatisfy: [:a | a key = 'Cobertura' and: [(a value - 270) abs < 0.01]]) and: [x size = 2 or: [x printString]]]].
teste value: 'lado de fora das paredes do contorno aponta para fora' value: [x := V consultar: 'new[] { ((Wall)K("ext/1")).Orientation.Y, ((Wall)K("ext/3")).Orientation.Y, ((Wall)K("ext/2")).Orientation.X, ((Wall)K("ext/4")).Orientation.X }'. (x first < -0.9 and: [x second > 0.9 and: [x third > 0.9 and: [x fourth < -0.9]]]) or: [x printString]].
teste value: 'espessuras 15 e 10 cm; altura até a Cobertura' value: [x := V consultar: 'new[] { Cm(((Wall)K("ext/1")).Width), Cm(((Wall)K("int")).Width), Cm(((Wall)K("ext/1")).get_Parameter(BuiltInParameter.WALL_USER_HEIGHT_PARAM).AsDouble()) }'. ((x first - 15) abs < 0.01 and: [(x second - 10) abs < 0.01 and: [(x third - 270) abs < 0.01]]) or: [x printString]].
teste value: 'portas e janelas: medida, peitoril e marca' value: [
	x := V consultar: 'new[] { "porta/P1", "porta/P2", "janela/J1", "janela/J2" }.Select(k => { var f = (FamilyInstance)K(k); return string.Join(" ", _num(Cm(_medida(f.Symbol, true).AsDouble())), _num(Cm(_medida(f.Symbol, false).AsDouble())), _num(Cm(f.get_Parameter(BuiltInParameter.INSTANCE_SILL_HEIGHT_PARAM)?.AsDouble() ?? 0)), f.get_Parameter(BuiltInParameter.ALL_MODEL_MARK).AsString()); }).ToList()'.
	x asArray = #('90 210 0 P1' '70 210 0 P2' '100 100 110 J1' '60 60 150 J2') or: [x printString]].
teste value: 'as portas giram para o lado pedido (P1 para dentro da loja, P2 para o depósito, dobradiça embaixo)' value: [
	x := V consultar: 'new[] { "porta/P1", "porta/P2" }.Select(k => { var a = _giro((FamilyInstance)K(k)); return a == null ? null : new[] { Cm(a.Evaluate(0.5, true).X), Cm(a.Evaluate(0.5, true).Y), Cm(a.Center.Y) }; }).ToList()'.
	(x first notNil and: [x second notNil and: [x first second > 7.5 and: [x second first > 300 and: [x second third < 100]]]]) or: [x printString]].
teste value: 'áreas dos ambientes = conta à mão (2,80 x 2,70 e 1,80 x 2,70)' value: [
	x := V consultar: 'new[] { "ambiente/LOJA", "ambiente/DEPÓSITO" }.Select(k => ((Room)K(k)).Area * 0.09290304).ToList()'.
	((x first - 7.56) abs < 0.01 and: [(x second - 4.86) abs < 0.01]) or: [x printString]].
teste value: 'repetir tudo só diz manteve' value: [exemplo value: p. r := p aplica: 'repete'. linhas add: '  LIDO ' , r printString. ((resumo value: r value: 'criou') + (resumo value: r value: 'trocou') + (resumo value: r value: 'ajustou')) = 0 or: [r resultado printString]].
teste value: 'mudar uma janela mexe só nela' value: [p janela: 'J1' em: 'ext/3' ponto: 1.8@3 medida: 1@1 peitoril: 1.1. r := p aplica: 'janela'. (resumo value: r value: 'ajustou') = 1 and: [(r diff at: 'added') = 0 or: [r printString]]].

p planta: 'PLANTA BAIXA' escala: 50; corte: 'CORTE AA' de: 0@2.1 ate: 5@2.1 escala: 50; fachada: #sul nome: 'FACHADA FRONTAL' escala: 50; perspectiva: 'PERSPECTIVA' escala: 50.
teste value: 'planta, corte, fachada e 3D' value: [r := mede value: 'vistas' value: [p aplica: 'vistas']. linhas add: '  LIDO ' , r printString. r ok].
p etiquetas: 'PLANTA BAIXA'; cotas: 'PLANTA BAIXA'; cotasCorte: 'CORTE AA' em: 0.6@1.5.
teste value: 'etiquetas e cotas: a única nota é a do DEPÓSITO, onde a etiqueta não cabe sem a linha de corte' value: [r := mede value: 'etiquetas e cotas' value: [p aplica: 'anotação']. linhas add: '  LIDO ' , r printString. ((r resultado at: 'notas') allSatisfy: [:q | q includesSubString: 'DEPÓSITO']) or: [(r resultado at: 'notas') printString]].
teste value: 'número e etiqueta não se encostam, salvo a linha de corte' value: [x := p choques: 'PLANTA BAIXA'. linhas add: '  LIDO ' , x printString. (x allSatisfy: [:q | q endsWith: 'linha de corte']) or: [x printString]].
teste value: 'valores das cotas: totais 5,00 e 3,00; livres 2,80, 2,70 e 1,80; pé-direito 2,58' value: [
	cotas := V consultar: 'Keys("cota/").Where(k => k.Value is Dimension d && !(d is SpotDimension)).ToDictionary(k => k.Key, k => { var d = (Dimension)k.Value; return d.NumberOfSegments > 0 ? string.Join(" ", d.Segments.Cast<DimensionSegment>().Select(s => s.ValueString)) : d.ValueString; })'.
	linhas add: '  LIDO ' , cotas printString.
	txt := [:k :v | ((cotas at: 'cota/' , k ifAbsent: ['?']) copyReplaceAll: '.' with: ',') = v].
	(txt value: 'PLANTA BAIXA/sul/total' value: '5,00') and: [(txt value: 'PLANTA BAIXA/oeste/total' value: '3,00') and: [(txt value: 'PLANTA BAIXA/ambiente/LOJA/x' value: '2,80') and: [(txt value: 'PLANTA BAIXA/ambiente/DEPÓSITO/x' value: '1,80') and: [(txt value: 'PLANTA BAIXA/ambiente/LOJA/y' value: '2,70') and: [txt value: 'CORTE AA/pe-direito' value: '2,58']]]]]].
teste value: 'textos das etiquetas' value: [
	x := V consultar: 'Keys("etq/").Select(k => k.Key + "=" + (k.Value is IndependentTag t ? t.TagText : k.Value is SpatialElementTag s ? s.TagText : k.Value is TextNote n ? n.Text.Trim() : "?")).ToList()'.
	linhas add: '  LIDO ' , x printString.
	x size = 6 and: [#('P1' 'P2' 'J1' 'J2') allSatisfy: [:q | x anySatisfy: [:e | e endsWith: '=' , q]]]].
teste value: 'repetir vistas, etiquetas e cotas só diz manteve' value: [
	p planta: 'PLANTA BAIXA' escala: 50; corte: 'CORTE AA' de: 0@2.1 ate: 5@2.1 escala: 50; fachada: #sul nome: 'FACHADA FRONTAL' escala: 50; perspectiva: 'PERSPECTIVA' escala: 50; etiquetas: 'PLANTA BAIXA'; cotas: 'PLANTA BAIXA'; cotasCorte: 'CORTE AA' em: 0.6@1.5.
	r := p aplica: 'repete'. (resumo value: r value: 'criou') + (resumo value: r value: 'trocou') + (resumo value: r value: 'ajustou') = 0 or: [r resultado printString]].
teste value: 'escala 1:50 nas quatro vistas' value: [x := V consultar: 'new[] { "PLANTA BAIXA", "CORTE AA", "FACHADA FRONTAL", "PERSPECTIVA" }.Select(n => _vista(n).Scale).ToList()'. x asArray = #(50 50 50 50) or: [x printString]].
p tabelaAmbientes: 'AMBIENTES'; tabelaPortas: 'PORTAS'; tabelaJanelas: 'JANELAS'; folha: 'ARQ-01' nome: 'QUIOSQUE' formato: 'A2';
	poe: 'PLANTA BAIXA' em: 150@300; poe: 'CORTE AA' em: 400@320; poe: 'FACHADA FRONTAL' em: 140@110; poe: 'PERSPECTIVA' em: 330@130; poe: 'AMBIENTES' em: 440@240; poe: 'PORTAS' em: 440@185; poe: 'JANELAS' em: 440@125;
	carimbo: {'obra'. 'QUIOSQUE'. 'titulo'. 'PLANTA, CORTE E FACHADA'. 'rev'. 'R00'. 'escala'. '1:50'. 'data'. '27/12/2026'. 'autor'. 'RESPONSÁVEL'. 'formato'. 'A2'}.
teste value: 'tabelas, folha e carimbo' value: [r := mede value: 'folha' value: [p aplica: 'folha']. linhas add: '  LIDO ' , r printString. (r resultado at: 'notas') isEmpty or: [(r resultado at: 'notas') printString]].
teste value: 'tabelas lidas de volta' value: [#('AMBIENTES' 'PORTAS' 'JANELAS') do: [:t | linhas add: '  LIDO ' , t , ' = ' , ((p tabela: t) texto: 9)]. (p tabela: 'AMBIENTES') linhas size >= 2].
teste value: 'folha sem sobreposição nem fora da margem' value: [x := p conferencia asString. linhas add: '  LIDO ' , x. ((x includesSubString: 'FORA') or: [x includesSubString: 'SOBREPOE']) not].
teste value: 'papel A2' value: [(p conferencia asString includesSubString: '594 x 420')].
teste value: 'quantidades: portas 2, janelas 2, piso 15,00 m², laje 20,16 m²' value: [
	p quantidadesEm: base , '\QUANTIDADES.csv'. x := (ImperiumArquivo em: base , '\QUANTIDADES.csv') texto. linhas add: '  LIDO ' , x.
	(x includesSubString: ';15;m') and: [(x includesSubString: ';20,16;m') and: [(x includesSubString: 'Ambiente;LOJA;7,56')]]].
teste value: 'imagens para olhar' value: [#('PLANTA BAIXA' 'CORTE AA' 'FACHADA FRONTAL' 'PERSPECTIVA') do: [:v | linhas add: '  IMAGEM ' , v , ' = ' , (p foto: v)]. true].
teste value: 'salvar e exportar o PDF' value: [mede value: 'salva' value: [p salva]. x := mede value: 'pdf' value: [p pdf: base , '\QUIOSQUE_ARQ-01_R00.pdf']. linhas add: '  PDF ' , x. x asFileEntry fileSize > 10000].
teste value: 'documento salvo, com chaves e sem aviso novo' value: [x := V padrao resumo asString. linhas add: '  LIDO ' , x. (V padrao estado at: 'modified') == false].
teste value: 'mudanças: as próprias aparecem com minhas = true' value: [(V padrao mudancasMinhas: true guarda: false) linhas notEmpty].
(ImperiumArquivo em: base , '\resultado.txt') gravar: (String streamContents: [:w | linhas do: [:l | w nextPutAll: l; nextPut: Character lf]. w nextPutAll: 'OK ' , ok printString , ' / FALHA ' , falha printString]) substituindo: true.
"---------- especificação e conferência automática ----------"
teste value: 'a conferência do quiosque não acusa etiqueta faltando nem aviso do Revit' value: [x := p confere. linhas add: '  LIDO ' , x printString. x allSatisfy: [:l | (l includesSubString: 'sem etiqueta') not and: [(l includesSubString: 'aviso do Revit') not]]].
teste value: 'o exemplo do ESPECIFICACAO_PROJETO.md monta do zero sem nada a acertar' value: [ | md i f e |
	md := (ImperiumArquivo em: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\revit\ESPECIFICACAO_PROJETO.md')) texto.
	i := (md indexOfSubCollection: '<!-- exemplo -->' startingAt: 1) + 16. i := (md indexOfSubCollection: 'json' startingAt: i) + 4. f := md indexOfSubCollection: '```' startingAt: i.
	e := ImperiumRevitEspecificacao de: ((md copyFrom: i to: f - 1) copyReplaceAll: 'C:\\x\\' with: (base copyReplaceAll: '\' with: '\\') , '\\').
	x := mede value: 'especificação' value: [e monta]. linhas add: '  LIDO ' , x asString.
	((x asString includesSubString: 'conferência: nada a acertar') and: [(x asString includesSubString: 'avisos do Revit: 0') and: [(base , '\LOJA_ARQ-01_R00.pdf') asFileEntry exists and: [(base , '\QUANTIDADES.csv') asFileEntry exists]]]) or: [x asString]].
teste value: 'defeitos plantados são todos acusados' value: [
	V padrao confere: (V padrao roda: 'var pl = (ViewPlan)_vista("PLANTA BAIXA"); var tags = new FilteredElementCollector(doc, pl.Id).OfClass(typeof(IndependentTag)).Cast<IndependentTag>().ToList(); var t2 = tags.First(t => t.TagText == "J2"); t2.TagHeadPosition = ((LocationPoint)K("janela/J2").Location).Point; doc.Delete(tags.First(t => t.TagText == "P2").Id); _poe(K("porta/P1"), BuiltInParameter.ALL_MODEL_MARK, "X"); _poe(K("porta/P2"), BuiltInParameter.ALL_MODEL_MARK, "X"); ((Dimension)K("cota/PLANTA BAIXA/sul/total")).ValueOverride = "7 metros"; { var d = (Dimension)K("cota/PLANTA BAIXA/sul/paredes"); var g = d.Segments.get_Item(0); g.ResetTextPosition(); } doc.Delete(K("carimbo/ARQ-01/data").Id); _idx.Remove("carimbo/ARQ-01/data"); PoeDesenho((ViewSheet)K("folha/ARQ-01"), _vista("CORTE AA"), 40, 200); 1' tx: 'defeitos').
	x := V consultar: 'ConferePrancha()'. linhas add: '  LIDO ' , x printString.
	#('etiqueta J2' 'porta/P2 sem etiqueta' 'marca X repetida' 'texto digitado' 'não cabe entre' 'DATA vazio' 'CORTE AA | o desenho passa da margem' 'aviso do Revit') allSatisfy: [:k | (x anySatisfy: [:l | l includesSubString: k]) or: [linhas add: '  não acusou ' , k. false]]].
(String streamContents: [:w | linhas do: [:l | w nextPutAll: l; nextPut: Character lf]]) , 'pasta ' , base , (String with: Character lf) , 'OK ' , ok printString , ' / FALHA ' , falha printString
