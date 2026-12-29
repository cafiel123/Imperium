"Teste do inventário (módulo G): cada campo contra o inventario.json, os CSV e a tela do dwg_inventario.py sobre os mesmos arquivos.
 Uso, numa cópia da imagem com o carrega.st já rodado: imperium.sh -t 900 -max 0 -bruto -f teste.st
 O gabarito (Python, só no teste) roda sozinho quando falta o .txt em <pasta>\py; relatório em %LOCALAPPDATA%\imperium_trabalho\imperium_cad\G\teste\resultado_teste.txt"
| W Inv Json pasta aqui lib lf cr rel nOk nFalha falhas teste py dif arquivos bytes erroDe tempos guarda |
W := Smalltalk at: #ImperiumWin32. Inv := Smalltalk at: #ImperiumDwgInventario. Json := Smalltalk at: #ImperiumLeitorJson.
aqui := ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\inventario\'). lib := ((ImperiumWin32 variavel: 'IMPERIUM_CAD_PY') ifNil: ['']) , '\'.
pasta := (W variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_cad\G\teste'.
"pastas protegidas de exemplo, no lugar da variável IMPERIUM_PROTEGIDOS; devolvidas no fim"
(Smalltalk at: #ImperiumOda) protegidas: #('C:\exemplo\acervo' 'X:\').
(pasta , '\py') asDirectoryEntry assureExistence.
lf := Character lf. cr := Character cr.
rel := WriteStream on: String new. nOk := 0. nFalha := 0. falhas := OrderedCollection new. tempos := OrderedCollection new.
teste := [:nome :bloco | | r |
	r := [bloco value] on: Error do: [:e | e return: 'FALHOU: erro ' , e class name , ': ' , (e messageText ifNil: ['']) asString].
	r == true ifTrue: [r := 'igual']. r == false ifTrue: [r := 'FALHOU: diferente'].
	r := r asString.
	(r beginsWith: 'FALHOU')
		ifTrue: [nFalha := nFalha + 1. falhas add: nome , ' -> ' , r. rel nextPutAll: 'FALHA ' , nome , ' -> ' , r; nextPut: lf]
		ifFalse: [nOk := nOk + 1. rel nextPutAll: 'ok ' , nome , ': ' , r; nextPut: lf]].
erroDe := [:bloco | [bloco value. 'sem erro'] on: Error do: [:e | e return: (e messageText ifNil: ['']) asString]].
bytes := [:c | c asFileEntry binaryContents asByteArray].
py := [:args | | r |
	r := ((Smalltalk at: #ImperiumProcesso) programa: 'python' argumentos: {'-X'. 'utf8'} , args) limite: 600; executa.
	r ok ifFalse: [(Smalltalk at: #ImperiumErro) signal: 'python: ' , r erro asString]. r saida].
"primeira diferença entre dois valores do JSON, com o caminho; nil se iguais (número: 1e-9 relativo)"
dif := nil.
dif := [:a :b :onde | | r |
	(a isNumber and: [b isNumber])
		ifTrue: [(a - b) abs / ((a abs max: b abs) max: 1) <= 1.0e-9 ifTrue: [nil] ifFalse: [onde , ': ' , a printString , ' x ' , b printString]]
		ifFalse: [((a isKindOf: Dictionary) and: [b isKindOf: Dictionary])
			ifTrue: [
				a keys asSet = b keys asSet
					ifFalse: [onde , ': chaves ' , a keys asArray printString , ' x ' , b keys asArray printString]
					ifTrue: [r := nil. a keysAndValuesDo: [:k :v | r ifNil: [r := dif value: v value: (b at: k) value: onde , '.' , k asString]]. r]]
			ifFalse: [((a isKindOf: SequenceableCollection) and: [(b isKindOf: SequenceableCollection) and: [a isString not and: [b isString not]]])
				ifTrue: [
					a size = b size
						ifFalse: [onde , ': tamanho ' , a size printString , ' x ' , b size printString]
						ifTrue: [r := nil. 1 to: a size do: [:i | r ifNil: [r := dif value: (a at: i) value: (b at: i) value: onde , '.' , i printString]]. r]]
				ifFalse: [a = b ifTrue: [nil] ifFalse: [onde , ': ' , a printString , ' x ' , b printString]]]]].
guarda := [:r | r isNil ifTrue: ['igual'] ifFalse: ['FALHOU: ' , r]].

"---------- arquivos: cópias das duas casas, dois DWG reais de projeto, opcionais, os sintéticos do módulo dxf e um com lixo distante e objetos do Civil 3D"
(pasta , '\lixo.dxf') asFileEntry exists ifFalse: [py value: {aqui , 'gera_teste.py'. pasta}].
arquivos := #('casa_t1.dwg' 'casa_t2.dwg' 'real_1.dwg' 'real_2.dwg' 'sint.dxf' 'sint2000.dxf' 'r12.dxf' 'grande.dxf' 'lixo.dxf') select: [:a | (pasta , '\' , a) asFileEntry exists].
teste value: 'os sete desenhos de teste no lugar (real_1 e real_2 são opcionais)' value: [(#('casa_t1.dwg' 'casa_t2.dwg' 'sint.dxf' 'sint2000.dxf' 'r12.dxf' 'grande.dxf' 'lixo.dxf') allSatisfy: [:x | arquivos includes: x]) ifTrue: [arquivos size printString] ifFalse: ['FALHOU: só ' , arquivos asArray printString]].
arquivos do: [:a | | n inv j d tela obtida saida ms |
	n := a copyFrom: 1 to: a size - 4. saida := pasta , '\py\' , n.
	(saida , '.txt') asFileEntry exists ifFalse: [
		d := py value: {lib , 'dwg_inventario.py'. pasta , '\' , a. '--saida'. pasta , '\py'}.
		(saida , '.txt') asFileEntry forceWriteStreamDo: [:s | s nextPutAll: d]].
	j := Json ler: (bytes value: saida , '_inventario.json').
	ms := Time millisecondsToRun: [inv := Inv de: pasta , '\' , a. d := inv dicionario. inv resumo].
	tempos add: a , ' ' , ms printString , ' ms'.
	teste value: n , ': mesmos campos do json' value: [guarda value: (dif value: d keys asSet asArray size value: j keys size value: 'campos')].
	"no R12 não há layout nem estilo de cota: o ezdxf acrescenta os dois"
	j keysAndValuesDo: [:k :v |
		teste value: n , ': ' , k value: [ | meu dele |
			meu := d at: k ifAbsent: ['(não há)']. dele := v.
			k = 'arquivo'
				ifTrue: [guarda value: (dif value: meu asLowercase value: dele asLowercase value: k)]
				ifFalse: [
					"o ezdxf acrescenta o estilo de cota Standard quando falta e, no R12, um Layout1 que não existe no arquivo"
					(k = 'estilos_cota' and: [(meu includes: 'Standard') not]) ifTrue: [dele := dele reject: [:x | x = 'Standard']].
					(k = 'layouts' and: [n = 'r12']) ifTrue: [dele := #()].
					guarda value: (dif value: meu value: dele value: k)]]].
	tela := ((ImperiumArquivo em: saida , '.txt') texto reject: [:c | c = cr]) lines reject: [:l | (l beginsWith: 'saída: ') or: [l isEmpty or: [n = 'r12' and: [l beginsWith: '  layout ']]]].
	obtida := (inv resumo reject: [:c | c = cr]) lines.
	teste value: n , ': resumo linha por linha' value: [guarda value: (dif value: obtida asArray value: tela asArray value: 'linha')].
	teste value: n , ': gravaEm: json e CSV' value: [ | g |
		g := inv gravaEm: pasta , '\imperium' substituindo: true.
		(guarda value: (dif value: (Json ler: (bytes value: g first)) value: d value: 'json'))].
	#('_camadas.csv' '_blocos.csv') do: [:x |
		teste value: n , ': ' , x , ' byte a byte' value: [(bytes value: pasta , '\imperium\' , n , x) = (bytes value: saida , x)]]].

"---------- mensagens soltas e guardas"
teste value: 'tabelas e atalhos' value: [ | i |
	i := Inv de: pasta , '\lixo.dxf'.
	(i lixo size = 50 and: [i quantosLonge = 59 and: [i proxies size = 3 and: [(i camadasVazias includes: 'VAZIA') and: [i entidades linhas first = #('Model' 'LINE' 1200)]]]])
		ifTrue: [i printString] ifFalse: ['FALHOU: ' , i printString , i lixo size printString , i entidades printString]].
teste value: 'objeto AECC_ e AEC_ solto no DXF entra em proxies (aqui o dwg_inventario.py para com erro)' value: [ | i |
	i := Inv doDesenho: ((Smalltalk at: #ImperiumDxf) deBytes: (((bytes value: pasta , '\lixo.dxf') asString copyReplaceAll: 'ACAD_PROXY_ENTITY' with: 'AECC_COGO_POINT') asByteArray)).
	i proxies linhas = #(#('Model' 'TOPO' 2) #('Model' 'SUP' 1) #('Model' '0' 1))].
teste value: 'gravaEm: não sobrescreve sem substituindo: true' value: [ | m |
	m := erroDe value: [(Inv de: pasta , '\lixo.dxf') gravaEm: pasta , '\imperium'].
	(m includesSubString: 'já existe') ifTrue: [m] ifFalse: ['FALHOU: ' , m]].
teste value: 'gravaEm: recusa o acervo' value: [ | m |
	m := erroDe value: [(Inv de: pasta , '\lixo.dxf') gravaEm: 'C:\exemplo\acervo'].
	((m beginsWith: 'RECUSADO') and: ['C:\exemplo\acervo\lixo_inventario.json' asFileEntry exists not]) ifTrue: ['recusou'] ifFalse: ['FALHOU: ' , m]].
teste value: 'arquivo inexistente: erro de uma linha' value: [ | m |
	m := erroDe value: [Inv de: pasta , '\nao_ha.dwg']. ((m includesSubString: 'não encontrado') and: [(m includes: lf) not]) ifTrue: [m] ifFalse: ['FALHOU: ' , m]].
teste value: 'model vazio: sem extensão, sem erro' value: [ | i |
	i := Inv doDesenho: ((Smalltalk at: #ImperiumDxf) deBytes: ((String with: lf) join: #('0' 'SECTION' '2' 'ENTITIES' '0' 'ENDSEC' '0' 'EOF' '')) asByteArray).
	(i extensaoReal isEmpty and: [(i dicionario includesKey: 'extensao_real_model') not and: [i resumo lines size = 3]]) ifTrue: ['ok'] ifFalse: ['FALHOU: ' , i resumo]].

"---------- placar"
(Smalltalk at: #ImperiumOda) protegidas: nil.
rel nextPutAll: 'tempos: ' , (', ' join: tempos); nextPut: lf; nextPutAll: 'OK ' , nOk printString , ' / FALHA ' , nFalha printString; nextPut: lf.
(pasta , '\resultado_teste.txt') asFileEntry forceWriteStreamDo: [:s | s nextPutAll: rel contents].
String streamContents: [:s |
	s nextPutAll: 'OK ' , nOk printString , ' / FALHA ' , nFalha printString; nextPut: lf.
	falhas do: [:f | s nextPutAll: 'FALHA ' , (f size > 500 ifTrue: [(f first: 500) , '…'] ifFalse: [f]); nextPut: lf].
	s nextPutAll: (', ' join: tempos)]
