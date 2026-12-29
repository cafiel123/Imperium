"Teste do leitor de DXF/DWG e do ODA (módulo A): cada número comparado com a saída do ezdxf e do cad_comum.py sobre os mesmos arquivos.
 Uso, numa cópia da imagem com o carrega.st já rodado: imperium.sh -t 900 -max 0 -bruto -f teste.st
 Responde o placar e as falhas; o relatório completo fica em %LOCALAPPDATA%\imperium_trabalho\imperium_cad\A\teste\resultado_teste.txt.
 O gabarito sai do gabarito.py (Python, só no teste): roda sozinho quando o .jsonl não existe; apague os .jsonl para refazer."
| W Oda Dwg Dxf Csv Geo Tex Json Tab pasta aqui rel nOk nFalha falhas teste confere dif lf py campos registra compara arquivos tempos erroDe fn hexa doc origem sobre longe mesma solto uni |
W := Smalltalk at: #ImperiumWin32. Oda := Smalltalk at: #ImperiumOda. Dwg := Smalltalk at: #ImperiumDwg. Dxf := Smalltalk at: #ImperiumDxf. Csv := Smalltalk at: #ImperiumDxfCsv.
Geo := Smalltalk at: #ImperiumDxfGeo. Tex := Smalltalk at: #ImperiumDxfTexto. Json := Smalltalk at: #ImperiumLeitorJson. Tab := Smalltalk at: #ImperiumTabela.
aqui := ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\dxf\').
"pastas protegidas de exemplo, no lugar da variável IMPERIUM_PROTEGIDOS; devolvidas no fim"
Oda protegidas: #('C:\exemplo\acervo' 'X:\').
pasta := (W variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_cad\A\teste'.
pasta asDirectoryEntry assureExistence.
lf := Character lf.
rel := WriteStream on: String new. nOk := 0. nFalha := 0. falhas := OrderedCollection new. tempos := OrderedCollection new.
teste := [:nome :bloco | | r |
	r := [bloco value] on: Error do: [:e | e return: 'FALHOU: erro ' , e class name , ': ' , (e messageText ifNil: ['']) asString].
	r == true ifTrue: [r := 'igual'].
	r == false ifTrue: [r := 'FALHOU: diferente'].
	r := r asString.
	(r beginsWith: 'FALHOU')
		ifTrue: [nFalha := nFalha + 1. falhas add: nome , ' -> ' , r. rel nextPutAll: 'FALHA ' , nome , ' -> ' , r; nextPut: lf]
		ifFalse: [nOk := nOk + 1. rel nextPutAll: 'ok ' , nome , ': ' , r; nextPut: lf]].
confere := [:obtido :esperado | obtido = esperado ifTrue: ['igual'] ifFalse: ['FALHOU: obtido ' , obtido printString , ' esperado ' , esperado printString]].
erroDe := [:bloco | [bloco value. 'sem erro'] on: Error do: [:e | e return: (e messageText ifNil: ['']) asString]].
py := [:args | | r |
	r := ((Smalltalk at: #ImperiumProcesso) programa: 'python' argumentos: {'-X'. 'utf8'. aqui , 'gabarito.py'. pasta} , args) limite: 600; executa.
	r ok ifFalse: [(Smalltalk at: #ImperiumErro) signal: 'gabarito.py: ' , r erro asString].
	r saida].
"maior diferença entre dois valores (relativa acima de 1); 1.0e99 = estrutura, texto ou tipo diferente"
dif := nil.
dif := [:a :b | | m |
	(a isNumber and: [b isNumber])
		ifTrue: [m := (a - b) abs / ((a abs max: b abs) max: 1). m]
		ifFalse: [
			((a isKindOf: SequenceableCollection) and: [(b isKindOf: SequenceableCollection) and: [a isString not and: [b isString not]]])
				ifTrue: [
					a size = b size
						ifFalse: [1.0e99]
						ifTrue: [m := 0. 1 to: a size do: [:i | m := m max: (dif value: (a at: i) value: (b at: i))]. m]]
				ifFalse: [a = b ifTrue: [0] ifFalse: [1.0e99]]]].

"CIRCLE e ELLIPSE inteiras: o ezdxf percorre ao contrário ou parte de outro eixo; confere se cada ponto dele cai na curva (a Bezier de 90 graus se afasta até 0,0273 % do raio)"
sobre := [:ps :x | | u v w pior a b |
	u := x second. v := x third. pior := 0.
	ps do: [:p |
		w := Geo de: p menos: x first.
		a := (Geo escalar: w com: u) / (Geo escalar: u com: u). b := (Geo escalar: w com: v) / (Geo escalar: v com: v).
		w := Geo de: w menos: (Geo soma: (Geo vetor: u vezes: a) com: (Geo vetor: v vezes: b)).
		pior := pior max: ((((a * a) + (b * b)) sqrt - 1.0) abs * (Geo tamanho: u) max: (Geo tamanho: w)) - ((Geo tamanho: u) * 2.8e-4) - ((Geo tamanho: p) * 1.0e-12)].
	pior].
"distância do ponto à poligonal"
longe := [:p :ps | | melhor |
	melhor := 1.0e99.
	2 to: ps size do: [:i | | q d t w |
		q := ps at: i - 1. d := Geo de: (ps at: i) menos: q. w := Geo de: p menos: q.
		t := Geo escalar: d com: d.
		t := t = 0.0 ifTrue: [0.0] ifFalse: [((Geo escalar: w com: d) / t max: 0.0) min: 1.0].
		melhor := melhor min: (Geo distancia: w ate: (Geo vetor: d vezes: t))].
	melhor].
"contornos com outra divisão da mesma curva: maior distância de um ao outro, nos dois sentidos"
mesma := [:as :bs |
	as size = bs size ifFalse: [1.0e99] ifTrue: [ | m |
		m := 0. 1 to: as size do: [:i |
			(as at: i) do: [:p | m := m max: (longe value: p value: (bs at: i))].
			(bs at: i) do: [:p | m := m max: (longe value: p value: (as at: i))]]. m]].
"MTEXT sem largura e com espaço: o ezdxf quebra a linha a cada palavra (o AutoCAD não quebra)"
solto := [:e | e tipo = 'MTEXT' and: [(e em: 41 senao: 0.0) = 0.0 and: [e texto includes: Character space]]].
"o ezdxf deixa \U+XXXX sem trocar em parte dos textos; o AutoCAD mostra o caractere, e o leitor também"
uni := [:x | Tex unicode: x].

"---------- arquivos e gabarito"
origem := {'casa_t1' -> ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\casa_autocad\metodo_antigo\CASA_ARQ_R00.dwg').
	'casa_t2' -> ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\casa_autocad\metodo_imperium\CASA_ARQ_R00.dwg').
	'real_1' -> 'C:\exemplo\desenho_real_1.dwg'.
	'real_2' -> 'C:\exemplo\desenho_real_2.dwg'}.
"os dois últimos são DWG reais de projeto, opcionais e só lidos (cópia para a pasta de trabalho); se não existirem, ficam fora do teste"
origem := origem select: [:a | (pasta , '\' , a key , '.dwg') asFileEntry exists or: [a value asFileEntry exists]].
origem do: [:a | | dst |
	dst := pasta , '\' , a key , '.dwg'.
	dst asFileEntry exists ifFalse: [
		dst asFileEntry forceWriteStreamDo: [:s | s binary; nextPutAll: a value asFileEntry binaryContents]]].
(pasta , '\grande.dxf') asFileEntry exists ifFalse: [py value: #('--sintetico')].
(origem collect: [:a | a key]) do: [:n | (pasta , '\' , n , '.dxf') asFileEntry exists ifFalse: [py value: {'--cache'. pasta , '\' , n , '.dwg'}]].
(pasta , '\funcoes.json') asFileEntry exists ifFalse: [py value: #('--funcoes')].
arquivos := (origem collect: [:a | a key]) , #('sint' 'sint2000' 'r12' 'grande').
arquivos do: [:n | (pasta , '\' , n , '.jsonl') asFileEntry exists ifFalse: [py value: {pasta , '\' , n , '.dxf'}]].

"---------- leitor: cada arquivo, cada entidade, cada campo"
registra := [:campo :obtido :esperado :quem | | c m |
	c := campos at: campo ifAbsentPut: [{0. 0. nil} copy].
	m := dif value: obtido value: esperado.
	c at: 1 put: c first + 1.
	m > (c at: 2) ifTrue: [c at: 2 put: m. c at: 3 put: quem , ' obtido ' , (obtido printString) , ' esperado ' , (esperado printString)]].
compara := [:e :j :explodida | | quem t p n q |
	t := j at: 't'. quem := t , ' ' , (j at: 'h') asString.
	registra value: 'tipo' value: e tipo value: t value: quem.
	registra value: 'camada' value: (explodida ifTrue: [e camadaEfetiva] ifFalse: [e camada]) value: (j at: 'c') value: quem.
	registra value: 'handle' value: (explodida ifTrue: [e handleRaiz] ifFalse: [e handle]) value: (j at: 'h') value: quem.
	explodida ifTrue: [registra value: 'bloco de origem' value: e blocoRaiz value: (j at: 'b') value: quem].
	q := j at: 'cx'. q isString ifTrue: [q := nil].
	"com \U+XXXX sem trocar, o ezdxf mede o texto pelo código: caixa sem comparação"
	((j at: 'txt' ifAbsent: ['']) , (j at: 'tq' ifAbsent: ['']) asString includesSubString: '\U+') ifFalse: [
		registra value: ((((t = 'TEXT' or: [t = 'MTEXT']) and: [e base uniforme not]) or: [(t = 'INSERT' and: [e matrizDoBloco uniforme not]) or: [(solto value: e) or: [((t includesSubString: 'DIMENSION') and: [e desenhoDaCota anySatisfy: solto]) or: [
			(#('HATCH' 'ARC' 'ELLIPSE' 'LWPOLYLINE' 'POLYLINE') includes: t) and: [(dif value: (e caminhos collect: [:c | c achata: 0.001]) asArray value: (j at: 'p')) > 1.0e-9]]]]])
			ifTrue: ['(informativo) caixa de texto deformado por bloco de escala desigual (e do INSERT que o contém) e de MTEXT sem largura, que o ezdxf quebra a cada palavra; e de curva dividida em outro número de Beziers (arco de 90 graus com o último bit arredondado)']
			ifFalse: ['caixa']) value: e caixa value: q value: quem].
	p := j at: 'p'.
	p isEmpty ifFalse: [
		q := (e caminhos collect: [:c | c achata: 0.001]) asArray.
		((t = 'CIRCLE' or: [t = 'ELLIPSE']) and: [e fechada])
			ifTrue: [registra value: 'curvas inteiras: pontos do ezdxf sobre a curva (folga da Bezier, 0,028 % do raio)' value: (sobre value: p first value: e eixos) value: 0 value: quem]
			ifFalse: [
				((q collect: [:c | c size]) = (p collect: [:c | c size]) and: [(dif value: q value: p) <= 1.0e-9])
					ifTrue: [registra value: 'contornos achatados ponto a ponto' value: q value: p value: quem]
					ifFalse: ["flecha pedida: 0,001 em cada um; a Bezier de 90 graus se afasta 0,0273 % do raio (hachura: da diagonal da caixa)"
						registra value: 'contornos com outra divisão da curva (até 0,002 + 0,028 % do raio)' value: ((mesma value: q value: p) - 0.002
							- (2.8e-4 * (e raio ifNil: [ | k | k := e caixa. Geo distancia: {k first. k second. 0.0} ate: {k third. k fourth. 0.0}])) max: 0) value: 0 value: quem]]].
	q := j at: 'q'.
	registra value: 'cor, tipo de linha, espessura, invisível' value: {e cor. e tipoDeLinha. e espessura. e invisivel} value: q value: quem.
	n := j at: 'n'.
	n isEmpty ifFalse: [
		q := nil.
		(t = 'CIRCLE' or: [t = 'ARC']) ifTrue: [
			q := {e centro. e raio}. n size > 2 ifTrue: [q := q , {e anguloInicial \\ 360. e anguloFinal \\ 360}]].
		t = 'ELLIPSE' ifTrue: [q := {e centro. e raio. e razao}].
		t = 'LWPOLYLINE' ifTrue: [q := {e pontos. e bulges. e fechada}].
		t = 'TEXT' ifTrue: [
			q := {e insercao. e alinhamento first. e alinhamento second. e altura}. n size > 4 ifTrue: [q := q , {e rotacao \\ 360}]].
		t = 'MTEXT' ifTrue: [q := {e insercao. e altura. e rotacao \\ 360. e em: 71 senao: 1}].
		t = 'INSERT' ifTrue: [q := {e insercao. e escalaXYZ. e copias}. n size > 3 ifTrue: [q := q , {e rotacao \\ 360}]].
		t = 'HATCH' ifTrue: [q := {e lacos size. e padrao. e solida. e estiloDaHachura}].
		(t includesSubString: 'DIMENSION') ifTrue: [q := {e tipoDeCota. e estiloDeCota nome}].
		t = 'VIEWPORT' ifTrue: [q := {e centro. e escalaDaVista}].
		"0 e 360 graus são o mesmo ângulo"
		(q isArray and: [q size = n size]) ifTrue: [
			1 to: q size do: [:i | ((q at: i) isNumber and: [(n at: i) isNumber and: [((q at: i) - (n at: i)) abs - 360 between: -1.0e-6 and: 1.0e-6]]) ifTrue: [q at: i put: (n at: i)]]].
		registra value: 'números de ' , t value: q value: n value: quem].
	j at: 'dim' ifPresent: [:x |
		registra value: 'cota: medida, texto, sobrescrita, ponto do texto' value: {e medida. e textoExibido. e sobrescrita. e pontoDoTexto} value: x value: quem].
	j at: 'txt' ifPresent: [:x |
		registra value: 'texto limpo' value: e texto value: (uni value: x) value: quem.
		(j at: 'tq') ifNotNil: [:y | registra value: 'MTEXT com quebras' value: e textoComQuebras value: (uni value: y) value: quem].
		registra value: 'altura do texto' value: e altura value: (j at: 'alt') value: quem].
	j at: 'atr' ifPresent: [:x |
		registra value: 'atributos (etiqueta, texto, caixa)' value: ((e atributos collect: [:a | {a em: 2. a texto. a caixa}]) asArray) value: x value: quem]].
arquivos do: [:nome | | bytes ini fim linha d cab lista pos atual total contagem r ms |
	ms := Time millisecondsToRun: [d := Dwg abrir: pasta , '\' , nome , '.dxf'].
	bytes := (pasta , '\' , nome , '.jsonl') asFileEntry binaryContents asByteArray.
	ini := 1. fim := bytes indexOf: 10 startingAt: 1 ifAbsent: [0].
	cab := Json ler: (bytes copyFrom: 1 to: fim - 1).
	tempos add: nome , ' leitura ' , ms printString , ' ms (ezdxf ' , (cab at: 'ms') rounded printString , ' ms)'.
	(teste value: nome , ' cabeçalho' value: [
		confere value: {d versao. d insunits. d cab: '$LTSCALE'. d cab: 'CLAYER' senao: '0'. d fatorUnidade first}
			value: {cab at: 'acadver'. cab at: 'insunits'. cab at: 'ltscale'. cab at: 'clayer'. cab at: 'fator'}]).
	(teste value: nome , ' EXTMIN e EXTMAX' value: [
		confere value: {d cab: 'EXTMIN' senao: {0.0. 0.0. 0.0}. d cab: 'EXTMAX' senao: {0.0. 0.0. 0.0}} value: {cab at: 'extmin'. cab at: 'extmax'}]).
	(teste value: nome , ' camadas' value: [
		confere value: ((d camadas collect: [:c | {c nome. c cor. c tipoDeLinha. c espessura. c plota. c ligada. c congelada. c travada}]) asArray) value: (cab at: 'camadas')]).
	(teste value: nome , ' blocos (nome, entidades, xref, base)' value: [
		confere value: ((d blocos collect: [:b | {b nome. b entidades size. b xref. b base}]) asArray) value: (cab at: 'blocos')]).
	(teste value: nome , ' xrefs, imagens, estilos de texto e de cota' value: [
		confere value: {(d xrefs collect: [:b | {b nome. b caminhoDoXref}]) asArray. d imagens asArray. (d estilosDeTexto collect: [:s | {s nome. s em: 3 senao: ''}]) asArray. (d estilosDeCota collect: [:s | s nome]) asArray copyWithout: 'Standard'}
			value: {cab at: 'xrefs'. cab at: 'imagens'. cab at: 'estilos'. (cab at: 'dimstyles') copyWithout: 'Standard' "o ezdxf acrescenta o Standard que falta"}]).
	(teste value: nome , ' layouts (página, papel, ctb, escala, viewports)' value: [
		d versao = 'AC1009' ifTrue: [cab at: 'layouts' put: #()]. "o R12 não tem layouts; o ezdxf inventa um Layout1 vazio"
		r := ((d layouts reject: [:l | l nome = 'Model']) collect: [:l |
			{l nome. l ordem. l impressora. l papel. l ctb. l papelMm first. l papelMm second. l tipoDeArea. l escala. l viewports size. l escalasDasViewports}]) asArray.
		confere value: r value: ((cab at: 'layouts') collect: [:l | l asArray]) asArray]).
	(teste value: nome , ' nomes dos espaços (o Model sempre primeiro; o ezdxf segue a ordem do dicionário)' value: [
		((d espacos: '*') first key = 'Model')
			ifFalse: ['FALHOU: o primeiro não é o Model']
			ifTrue: [confere value: ((d espacos: '*') collect: [:a | a key]) asArray sort value: (cab at: 'ordem') asArray sort]]).
	campos := OrderedDictionary new. atual := nil. total := 0. contagem := Dictionary new. pos := 0.
	ini := fim + 1.
	[ini < bytes size] whileTrue: [
		fim := bytes indexOf: 10 startingAt: ini ifAbsent: [bytes size + 1].
		linha := Json ler: (bytes copyFrom: ini to: fim - 1).
		ini := fim + 1.
		(linha at: 'e') = atual ifFalse: [
			atual ifNotNil: [registra value: 'quantidade por espaço' value: lista size value: pos value: atual].
			atual := linha at: 'e'. pos := 0.
			lista := atual = '*' ifTrue: [d entidades explodidas] ifFalse: [(d espacos: '*') detect: [:a | a key = atual] ifNone: [nil -> #()]. (d espaco: atual)]].
		pos := pos + 1. total := total + 1.
		atual = 'Model' ifTrue: [contagem at: (linha at: 't') put: (contagem at: (linha at: 't') ifAbsent: [0]) + 1].
		pos <= lista size ifTrue: [ | e |
			e := lista at: pos.
			[compara value: e value: linha value: atual = '*'] on: Error do: [:x |
				registra value: 'erro' value: x class name , ' ' , (x messageText ifNil: ['']) asString value: '' value: (linha at: 't') , ' ' , (linha at: 'h') asString. x return: nil].
			atual = '*' ifFalse: [registra value: 'handle: acha a entidade' value: (d handle: (linha at: 'h')) == e value: true value: (linha at: 'h')]]].
	registra value: 'quantidade por espaço' value: lista size value: pos value: atual.
	registra value: 'porTipo do model' value: ((d porTipo inject: 0 into: [:s :a | (contagem at: a key ifAbsent: [0]) = a value ifTrue: [s + 1] ifFalse: [s - 1000]])) value: contagem size value: 'model'.
	campos associationsDo: [:a | | c |
		c := a value.
		(a key beginsWith: '(informativo)')
			ifTrue: [rel nextPutAll: '   ' , nome , ' ' , a key , ': ' , c first printString , ' comparados, maior diferença ' , c second printString , ' em ' , c third asString; nextPut: lf]
			ifFalse: [teste value: nome , ' ' , a key value: [
			c second <= 1.0e-9
				ifTrue: [c first printString , ' comparados, maior diferença ' , (c second = 0 ifTrue: ['0'] ifFalse: [c second printString])]
				ifFalse: ['FALHOU: ' , c first printString , ' comparados, maior diferença ' , c second printString , ' em ' , (c third size > 900 ifTrue: [c third first: 900] ifFalse: [c third])]]]].
	rel nextPutAll: '   ' , nome , ': ' , total printString , ' linhas do gabarito'; nextPut: lf].

"---------- funções soltas do cad_comum.py"
fn := Json ler: (pasta , '\funcoes.json') asFileEntry binaryContents asByteArray.
hexa := [:c | c asFileEntry binaryContents asByteArray hex asLowercase].
teste value: 'protegido:' value: [({'C:\exemplo\acervo'. 'c:/Exemplo/ACERVO/x.dwg'. 'X:\x.dwg'. 'C:\exemplo\acervo2\x.dwg'. 'C:\exemplo\trabalho\x.dwg'} collect: [:c | Oda protegido: c]) asArray = #(true true true false false)].
teste value: 'real: (junções resolvidas)' value: [confere value: ((fn at: 'cams') collect: [:c | Oda real: c]) asArray value: (fn at: 'real')].
teste value: 'decimal: 3 casas' value: [confere value: ((fn at: 'nums') collect: [:v | Csv decimal: v asFloat casas: 3]) asArray value: (fn at: 'fix3')].
teste value: 'decimal: 0 casas' value: [confere value: ((fn at: 'nums') collect: [:v | Csv decimal: v asFloat casas: 0]) asArray value: (fn at: 'fix0')].
teste value: 'arredonda: como round()' value: [confere value: ((fn at: 'nums') collect: [:v | Csv arredonda: v casas: 2]) asArray value: (fn at: 'round2')].
teste value: 'campo: como num_br()' value: [confere value: ((fn at: 'nums') collect: [:v | Csv campo: v casas: 3]) asArray value: (fn at: 'numbr')].
teste value: 'curto: como :g (sem expoente)' value: [ | a b |
	a := OrderedCollection new. b := OrderedCollection new.
	(fn at: 'nums') withIndexDo: [:v :i | (((fn at: 'g') at: i) includes: $e) ifFalse: [a add: (Csv curto: v). b add: ((fn at: 'g') at: i)]].
	confere value: a asArray value: b asArray].
teste value: 'ImperiumDxfFonte: largura do texto, base e descida' value: [ | F x |
	F := Smalltalk at: #ImperiumDxfFonte.
	x := ((fn at: 'fontes') collect: [:l | | f | f := F de: l first. {l first. f largura: 'Sem largura ção 12,5' altura: 0.5. f base: 0.5. f descida: 0.5}]) asArray.
	(dif value: x value: (fn at: 'fontes')) <= 1.0e-12 ifTrue: ['igual em ' , x size printString , ' fontes'] ifFalse: ['FALHOU: ' , x printString , (fn at: 'fontes') printString]].
teste value: 'semAcento:' value: [confere value: ((fn at: 'txts') collect: [:t | Tex semAcento: t]) asArray value: (fn at: 'semacento')].
teste value: 'sha256:' value: [(fn at: 'sha') keys allSatisfy: [:k | (Oda sha256: pasta , '\' , k) = ((fn at: 'sha') at: k)]].
teste value: 'janela: e ponto:dentroDe:' value: [ | j |
	j := Geo janela: '10,2,3,20'.
	confere value: {Geo janela: '10;2, 3 20'. Geo ponto: #(5 5) dentroDe: j. Geo ponto: #(2 5) dentroDe: j. Geo ponto: #(2 5) dentroDe: nil. Geo ponto: #(3 20) dentroDe: j}
		value: {fn at: 'janela'} , (fn at: 'dentro')].
teste value: 'CSV byte a byte' value: [ | c |
	c := pasta , '\imperium.csv'.
	Csv gravar: c cabecalho: #('camada' 'm' 'obs') linhas: {{'PAREDE Ç'. 1.2345. nil}. {'com ; e "aspas"'. 12. true}. {'duas' , (String with: lf) , 'linhas'. -0.5. ''}} casas: 3 substituindo: true permitirAcervo: false.
	confere value: (hexa value: c) value: (fn at: 'csv')].
teste value: 'CSV de uma coluna, 1 casa' value: [ | c |
	c := pasta , '\imp1.csv'.
	Csv gravar: c cabecalho: #('só') linhas: #(#(nil) #(2.0)) casas: 1 substituindo: true permitirAcervo: false.
	confere value: (hexa value: c) value: (fn at: 'csv1')].
teste value: 'CSV não sobrescreve sem substituindo:' value: [ | m |
	m := erroDe value: [Csv gravar: pasta , '\imperium.csv' cabecalho: #('a') linhas: #()].
	(m = 'sem erro' or: [(hexa value: pasta , '\imperium.csv') ~= (fn at: 'csv')]) ifTrue: ['FALHOU: ' , m] ifFalse: ['recusou: ' , m]].
teste value: 'CSV recusa o acervo' value: [ | m |
	m := erroDe value: [Csv gravar: 'C:\exemplo\acervo\nao_grava_teste.csv' cabecalho: #('a') linhas: #()].
	((m beginsWith: 'RECUSADO') and: ['C:\exemplo\acervo\nao_grava_teste.csv' asFileEntry exists not]) ifTrue: ['recusou'] ifFalse: ['FALHOU: ' , m]].

"---------- ODA: cache, conversão e guardas"
teste value: 'dwg pelo cache do ODA = DXF do cad_comum.py' value: [ | d a b ms1 ms2 cam |
	Oda pastaCache: pasta , '\cache'.
	cam := Oda pastaCache , '\' , (Oda chaveDe: pasta , '\casa_t1.dwg') , '.dxf'.
	cam asFileEntry exists ifTrue: [cam asFileEntry delete].
	ms1 := Time millisecondsToRun: [d := Dwg abrir: pasta , '\casa_t1.dwg'].
	ms2 := Time millisecondsToRun: [Dwg abrir: pasta , '\casa_t1.dwg'].
	tempos add: 'casa_t1.dwg sem cache ' , ms1 printString , ' ms, com cache ' , ms2 printString , ' ms'.
	b := Dxf ler: pasta , '\casa_t1.dxf'.
	a := [:x | (x espacos: '*') collect: [:s | {s key. (s value collect: [:e | {e handle. e tipo. e camada. e caixa. e texto}]) asArray}]].
	(d fonte = cam and: [d nome = 'casa_t1' and: [(dif value: (a value: d) asArray value: (a value: b) asArray) <= 1.0e-12]])].
teste value: 'converter: dwg -> dxf -> dwg -> dxf conserva as entidades' value: [ | s t1 t2 t3 a b res sha |
	s := pasta , '\conv'. s asDirectoryEntry assureExistence.
	s asDirectoryEntry files do: [:f | f delete].
	sha := Oda sha256: pasta , '\casa_t2.dwg'.
	t1 := Oda converter: pasta , '\casa_t2.dwg' para: nil saida: s.
	t2 := Oda converter: s , '\casa_t2.dxf' para: 'dwg' saida: s versao: 'ACAD2013' audit: true substituir: false permitirAcervo: false.
	(s , '\volta') asDirectoryEntry assureExistence. (s , '\volta') asDirectoryEntry files do: [:f | f delete].
	t3 := Oda converter: {s , '\casa_t2.dwg'} para: 'dxf' saida: s , '\volta'.
	tempos add: 'converter: dwg->dxf ' , (t1 linhas first at: 5) printString , ' ms, dxf->dwg ' , (t2 linhas first at: 5) printString , ' ms'.
	a := Dwg abrir: s , '\casa_t2.dxf'. b := Dwg abrir: s , '\volta\casa_t2.dxf'.
	res := {t1. t2. t3} collect: [:t | t linhas first second].
	(res asArray = #('OK' 'OK' 'OK') and: [a porTipo = b porTipo and: [(dif value: a caixa value: b caixa) < 1.0e-9 and: [(Oda sha256: pasta , '\casa_t2.dwg') = sha and: [
		((s , '\casa_t2.dwg') asFileEntry binaryContents first: 6) asString = 'AC1027']]]])
			ifTrue: ['OK, DWG R2013, original com o mesmo SHA-256'] ifFalse: ['FALHOU: ' , t1 printString , t2 printString , t3 printString]].
teste value: 'converter: já existe = PULADO; substituir: true regrava' value: [ | s a b |
	s := pasta , '\conv'.
	a := Oda converter: pasta , '\casa_t2.dwg' para: 'dxf' saida: s.
	b := Oda converter: pasta , '\casa_t2.dwg' para: 'dxf' saida: s versao: 'ACAD2018' audit: false substituir: true permitirAcervo: false.
	((a linhas first second beginsWith: 'PULADO') and: [b linhas first second = 'OK' and: [(Dwg abrir: s , '\casa_t2.dxf') entidades size = 599]]) ifTrue: ['PULADO e OK'] ifFalse: ['FALHOU: ' , a printString , b printString]].
teste value: 'converter: curinga no nome' value: [ | s t |
	s := pasta , '\conv\curinga'. s asDirectoryEntry assureExistence. s asDirectoryEntry files do: [:f | f delete].
	t := Oda converter: pasta , '\casa_t?.dwg' para: 'dxf' saida: s.
	confere value: (t linhas collect: [:l | {l first. l second}]) asArray value: #(#('casa_t1.dwg' 'OK') #('casa_t2.dwg' 'OK'))].
teste value: 'converter: sobre a própria entrada, no acervo, inexistente e corrompido' value: [ | a b c f |
	a := (Oda converter: pasta , '\casa_t1.dxf' para: 'dxf' saida: pasta versao: 'ACAD2018' audit: false substituir: true permitirAcervo: false) linhas first second.
	b := erroDe value: [Oda converter: pasta , '\casa_t1.dwg' para: 'dxf' saida: 'C:\exemplo\acervo'].
	c := (Oda converter: pasta , '\nao_ha.dwg' para: 'dxf' saida: pasta , '\conv') linhas first second.
	(pasta , '\ruim.dwg') asFileEntry forceWriteStreamDo: [:x | x nextPutAll: 'isto não é um DWG'].
	f := (Oda converter: pasta , '\ruim.dwg' para: 'dxf' saida: pasta , '\conv') linhas first second.
	((a beginsWith: 'FALHA: RECUSADO') and: [(b beginsWith: 'RECUSADO') and: [(c beginsWith: 'FALHA') and: [f beginsWith: 'FALHA']]])
		ifTrue: ['quatro recusas'] ifFalse: ['FALHOU: ' , {a. b. c. f} printString]].
teste value: 'versão desconhecida, arquivo inexistente, não DXF, DXF binário e layout inexistente dão erro de uma linha' value: [ | r |
	r := {
		erroDe value: [Oda converter: 'x.dwg' para: nil saida: pasta , '\conv' versao: 'ACAD9999' audit: false substituir: false permitirAcervo: false].
		erroDe value: [Dwg abrir: pasta , '\nao_ha.dwg'].
		erroDe value: [Dxf ler: pasta , '\funcoes.json'].
		erroDe value: [Dxf deBytes: 'AutoCAD Binary DXF' asByteArray , #[13 10 26 0 0 0]].
		erroDe value: [(Dxf ler: pasta , '\sint.dxf') espaco: 'PR-99'].
		erroDe value: [Dxf deBytes: #[]]}.
	(r allSatisfy: [:m | m ~= 'sem erro' and: [(m includes: lf) not and: [m beginsWith: 'Imperium']]]) ifTrue: ['seis erros de uma linha'] ifFalse: ['FALHOU: ' , r printString]].
teste value: 'nenhuma pasta temporária do ODA sobra' value: [
	(({pasta , '\cache'. Oda pastaTrabalho}) allSatisfy: [:p | p asDirectoryEntry directoryNames noneSatisfy: [:n | n beginsWith: 'oda_' , W idDoProcessoAtual printString]])].
Oda pastaCache: nil.

"---------- exemplos do LEIA-ME: expressão -> resposta (d = CASA_ARQ_R00 do método antigo; s = desenho sintético)"
Smalltalk at: #ImperiumDxfTesteD put: (Dwg abrir: pasta , '\casa_t1.dxf'); at: #ImperiumDxfTesteS put: (Dwg abrir: pasta , '\sint.dxf').
doc := (aqui , 'exemplos.txt') asFileEntry.
doc exists ifTrue: [ | ls i |
	"pares de linhas: expressão / resposta; linha em branco e linha que começa com # e espaço separam"
	ls := (doc fileContents lines) reject: [:l | l isEmpty or: [l beginsWith: '# ']].
	i := 1.
	[i < ls size] whileTrue: [ | e r x |
		e := ls at: i. x := ls at: i + 1. i := i + 2.
		r := [(Compiler evaluate: '| d s | d := Smalltalk at: #ImperiumDxfTesteD. s := Smalltalk at: #ImperiumDxfTesteS. ' , e) printString] on: Error do: [:y | y return: 'ERRO ' , (y messageText ifNil: ['']) asString].
		teste value: 'exemplo ' , e value: [confere value: r value: x]]].
Smalltalk removeKey: #ImperiumDxfTesteD; removeKey: #ImperiumDxfTesteS.

"---------- placar"
Oda protegidas: nil.
rel nextPutAll: 'tempos: '; nextPut: lf. tempos do: [:t | rel nextPutAll: '   ' , t; nextPut: lf].
rel nextPutAll: 'OK ' , nOk printString , ' / FALHA ' , nFalha printString; nextPut: lf.
(pasta , '\resultado_teste.txt') asFileEntry forceWriteStreamDo: [:s | s nextPutAll: rel contents].
String streamContents: [:s |
	s nextPutAll: 'OK ' , nOk printString , ' / FALHA ' , nFalha printString; nextPut: lf.
	falhas do: [:f | s nextPutAll: 'FALHA ' , (f size > 700 ifTrue: [(f first: 700) , '…'] ifFalse: [f]); nextPut: lf].
	tempos do: [:t | s nextPutAll: t; nextPut: lf]]
