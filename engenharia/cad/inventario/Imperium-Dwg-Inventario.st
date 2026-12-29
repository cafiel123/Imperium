'Imperium-Dwg-Inventario: raio-X de um DWG ou DXF sem abrir o AutoCAD (dwg_inventario.py em Smalltalk). Só leitura do desenho; usa o leitor do módulo dxf. 26/12/2026.'!

Object subclass: #ImperiumDwgInventario
	instanceVariableNames: 'doc porEspaco porCamada proxies extensao lixo quantosLonge inserts'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!
ImperiumDwgInventario comment: 'ImperiumDwgInventario de: ''C:\x\planta.dwg'' (ou .dxf). resumo = a tela do dwg_inventario.py; camadas, blocos, layouts, entidades, proxies, lixo = ImperiumTabela; extensaoReal; dicionario = tudo; gravaEm: pasta = json + 2 csv.'!

!ImperiumDwgInventario class methodsFor: 'criacao'!
de: umCaminho
	^self doDesenho: (ImperiumDwg abrir: umCaminho)! !

!ImperiumDwgInventario class methodsFor: 'criacao'!
doDesenho: umImpDxf
	"de um desenho já aberto, sem ler de novo"
	^self new setDoc: umImpDxf! !

!ImperiumDwgInventario class methodsFor: 'apoio'!
conta: chaves
	"lista de chave -> quantidade, da maior para a menor; no empate, a que apareceu primeiro (o most_common do Python)"
	| d |
	d := OrderedDictionary new.
	chaves do: [:k | d at: k put: (d at: k ifAbsent: [0]) + 1].
	^(d keys asArray collect: [:k | k -> (d at: k)]) sorted: [:a :b | a value >= b value]! !

!ImperiumDwgInventario class methodsFor: 'apoio'!
mediana: numeros
	| o n |
	o := numeros asArray sorted: [:a :b | a <= b]. n := o size.
	^n odd ifTrue: [o at: n // 2 + 1] ifFalse: [((o at: n // 2) + (o at: n // 2 + 1)) / 2.0]! !

!ImperiumDwgInventario methodsFor: 'analise'!
setDoc: d
	doc := d.
	self contaEntidades.
	self contaInsercoes! !

!ImperiumDwgInventario methodsFor: 'analise'!
contaEntidades
	| px |
	porCamada := Dictionary new. px := OrderedCollection new.
	porEspaco := (doc espacos: '*') collect: [:a |
		a value do: [:e | | c |
			c := e camada.
			porCamada at: c put: (porCamada at: c ifAbsent: [0]) + 1.
			e proxy ifTrue: [px add: {a key. c}]].
		a key -> (self class conta: (a value collect: [:e | e tipo]))].
	proxies := self class conta: px! !

!ImperiumDwgInventario methodsFor: 'analise'!
contaInsercoes
	"em todos os espaços e dentro dos outros blocos"
	inserts := Dictionary new.
	((doc espacos: '*') collect: [:a | a value]) , (doc blocos collect: [:b | b entidades]) do: [:l |
		l do: [:e | e tipoCru = 'INSERT' ifTrue: [inserts at: e nome put: (inserts at: e nome ifAbsent: [0]) + 1]]]! !

!ImperiumDwgInventario methodsFor: 'analise'!
medeExtensao
	"centro da caixa de cada entidade do model; longe = mais de 10 vezes a distância típica (95 %) à mediana, no mínimo 1000 unidades"
	| cs mx my ds tipico limite perto n |
	cs := OrderedCollection new.
	doc entidades do: [:e |
		e tipo = 'VIEWPORT' ifFalse: [
			e caixa ifNotNil: [:b | cs add: {(b first + b third) / 2.0. (b second + b fourth) / 2.0. e}]]].
	lixo := #(). quantosLonge := 0. extensao := #().
	cs isEmpty ifTrue: [^self].
	mx := self class mediana: (cs collect: [:c | c first]).
	my := self class mediana: (cs collect: [:c | c second]).
	ds := (cs collect: [:c | {(c first - mx) abs + (c second - my) abs. c}]) asArray sorted: [:a :b |
		a first < b first or: [a first = b first and: [a second first < b second first or: [a second first = b second first and: [a second second <= b second second]]]]].
	n := ds size.
	tipico := n > 20 ifTrue: [(ds at: (n * 0.95) truncated + 1) first] ifFalse: [ds last first].
	limite := tipico * 10 max: 1000.0.
	lixo := ds select: [:d | d first > limite]. quantosLonge := lixo size.
	lixo := (lixo first: (quantosLonge min: 50)) collect: [:d | | c |
		c := d second. {c third handle. c third tipo. c third camada. ImperiumDxfCsv arredonda: c first casas: 1. ImperiumDxfCsv arredonda: c second casas: 1}].
	perto := (ds select: [:d | d first <= limite]) collect: [:d | d second].
	extensao := {
		perto inject: Float infinity into: [:m :c | m min: c first]. perto inject: Float infinity into: [:m :c | m min: c second].
		perto inject: Float infinity negated into: [:m :c | m max: c first]. perto inject: Float infinity negated into: [:m :c | m max: c second]}
			collect: [:v | ImperiumDxfCsv arredonda: v casas: 3]! !

!ImperiumDwgInventario methodsFor: 'acesso'!
desenho
	"o ImperiumDxf lido"
	^doc! !

!ImperiumDwgInventario methodsFor: 'acesso'!
arquivo
	^doc caminho ifNil: ['(sem arquivo)'] ifNotNil: [:c | ImperiumOda nomeDe: c]! !

!ImperiumDwgInventario methodsFor: 'acesso'!
extensaoReal
	"{xmin. ymin. xmax. ymax} dos centros das entidades do model, sem o lixo distante; vazio se o model não tem o que medir"
	extensao ifNil: [self medeExtensao].
	^extensao! !

!ImperiumDwgInventario methodsFor: 'acesso'!
quantosLonge
	extensao ifNil: [self medeExtensao].
	^quantosLonge! !

!ImperiumDwgInventario methodsFor: 'acesso'!
lixo
	"entidades longe do resto do desenho (até 50): handle, tipo, camada, x, y"
	extensao ifNil: [self medeExtensao].
	^ImperiumTabela colunas: #('handle' 'tipo' 'camada' 'x' 'y') linhas: lixo! !

!ImperiumDwgInventario methodsFor: 'acesso'!
entidades
	"espaço, tipo, quantidade"
	| r |
	r := OrderedCollection new.
	porEspaco do: [:a | a value do: [:t | r add: {a key. t key. t value}]].
	^ImperiumTabela colunas: #('espaco' 'tipo' 'qtd') linhas: r! !

!ImperiumDwgInventario methodsFor: 'acesso'!
proxies
	"objetos do Civil 3D e de outros aplicativos: espaço, camada, quantidade"
	^ImperiumTabela colunas: #('espaco' 'camada' 'qtd') linhas: (proxies collect: [:a | a key , {a value}])! !

!ImperiumDwgInventario methodsFor: 'acesso'!
camadas
	"na ordem do arquivo; entidades = em todos os espaços"
	^ImperiumTabela colunas: #('camada' 'cor' 'true_color' 'tipo_linha' 'espessura' 'plota' 'ligada' 'congelada' 'travada' 'entidades')
		linhas: (doc camadas collect: [:c | {c nome. c cor. c corVerdadeira. c tipoDeLinha. c espessura. c plota. c ligada. c congelada. c travada. porCamada at: c nome ifAbsent: [0]}])! !

!ImperiumDwgInventario methodsFor: 'acesso'!
camadasVazias
	^((self camadas linhas select: [:l | l last = 0]) collect: [:l | l first]) asArray! !

!ImperiumDwgInventario methodsFor: 'acesso'!
blocos
	"definições, das mais inseridas para as menos; sem os desenhos de cota (*D) e as setas (*A)"
	^ImperiumTabela colunas: #('bloco' 'insercoes' 'entidades' 'xref' 'caminho')
		linhas: ((((doc blocos reject: [:b | (b nome beginsWith: '*D') or: [b nome beginsWith: '*A']]) collect: [:b |
			{b nome. inserts at: b nome ifAbsent: [0]. b entidades size. b xref. b xref ifTrue: [b caminhoDoXref] ifFalse: ['']}]) asArray) sorted: [:a :b | a second >= b second])! !

!ImperiumDwgInventario methodsFor: 'acesso'!
xrefs
	| b |
	b := self blocos.
	^ImperiumTabela colunas: b colunas linhas: (b linhas select: [:l | l fourth])! !

!ImperiumDwgInventario methodsFor: 'acesso'!
imagens
	^doc imagens asArray! !

!ImperiumDwgInventario methodsFor: 'acesso'!
layouts
	"pranchas na ordem das abas, com a configuração de plotagem gravada"
	^ImperiumTabela colunas: #('layout' 'ordem' 'entidades' 'viewports' 'impressora' 'papel' 'ctb' 'papel_mm' 'tipo_area' 'escala' 'escalas_viewports')
		linhas: ((doc layouts reject: [:l | l nome = 'Model']) collect: [:l |
			{l nome. l ordem. l entidades size. l viewports size. l impressora. l papel. l ctb. l papelMm collect: [:v | ImperiumDxfCsv arredonda: v casas: 1]. l tipoDeArea. l escala. l escalasDasViewports}])! !

!ImperiumDwgInventario methodsFor: 'acesso'!
estilosDeTexto
	^ImperiumTabela colunas: #('nome' 'fonte' 'altura') linhas: (doc estilosDeTexto collect: [:s | {s nome. s em: 3 senao: ''. s em: 40 senao: 0}])! !

!ImperiumDwgInventario methodsFor: 'acesso'!
estilosDeCota
	^(doc estilosDeCota collect: [:s | s nome]) asArray! !

!ImperiumDwgInventario methodsFor: 'saida'!
registros: umaTabela
	^umaTabela linhas collect: [:l | | d |
		d := OrderedDictionary new.
		umaTabela colunas with: l do: [:c :v | d at: c put: v].
		d]! !

!ImperiumDwgInventario methodsFor: 'saida'!
dicionario
	"tudo, com os nomes de campo do inventario.json do Python"
	| d xy tab esp |
	xy := [:n | (doc cab: n senao: #(0 0)) first: 2].
	d := OrderedDictionary new.
	d at: 'arquivo' put: doc caminho; at: 'versao_dxf' put: doc versao; at: 'acadver' put: doc versao; at: 'insunits' put: doc insunits; at: 'unidade' put: doc unidade.
	d at: 'extmin_cab' put: (xy value: 'EXTMIN'); at: 'extmax_cab' put: (xy value: 'EXTMAX'); at: 'insbase' put: (xy value: 'INSBASE').
	#('ltscale' 'dimscale' 'clayer' 'cecolor' 'tilemode') do: [:n | d at: n put: (doc cab: n asUppercase)].
	esp := OrderedDictionary new.
	porEspaco do: [:a | | t |
		t := OrderedDictionary new. a value do: [:x | t at: x key put: x value].
		esp at: a key put: t].
	d at: 'entidades_por_espaco' put: esp.
	d at: 'proxies_civil3d' put: (self registros: self proxies).
	self extensaoReal isEmpty ifFalse: [
		d at: 'extensao_real_model' put: extensao; at: 'lixo_distante' put: (self registros: self lixo); at: 'n_lixo_distante' put: quantosLonge].
	d at: 'camadas' put: (self registros: self camadas).
	tab := (self registros: self blocos) do: [:b | (b at: 'xref') ifFalse: [b removeKey: 'caminho']]; yourself.
	d at: 'blocos' put: tab; at: 'xrefs' put: (tab select: [:b | b at: 'xref']); at: 'imagens' put: self imagens.
	d at: 'layouts' put: (self registros: self layouts); at: 'estilos_texto' put: (self registros: self estilosDeTexto); at: 'estilos_cota' put: self estilosDeCota.
	^d! !

!ImperiumDwgInventario methodsFor: 'saida'!
resumo
	"as linhas que o dwg_inventario.py mostra na tela"
	| dec m e cam |
	dec := [:v :n | ImperiumDxfCsv decimal: v asFloat casas: n].
	m := (porEspaco detect: [:a | a key = 'Model']) value.
	cam := self camadas.
	^String streamContents: [:s |
		s nextPutAll: self arquivo; nextPutAll: '  |  '; nextPutAll: doc versao; nextPutAll: ' ('; nextPutAll: doc versao; nextPutAll: ')  |  unidade: '; nextPutAll: doc unidade; newLine.
		s nextPutAll: 'model: '; print: doc entidades size; nextPutAll: ' entidades  {'.
		(m first: (m size min: 8)) do: [:a | s nextPut: $'; nextPutAll: a key; nextPutAll: ''': '; print: a value] separatedBy: [s nextPutAll: ', '].
		s nextPut: $}; newLine.
		e := self extensaoReal.
		e isEmpty ifFalse: [
			s nextPutAll: 'extensão real do model: x '; nextPutAll: (dec value: e first value: 2); nextPutAll: ' a '; nextPutAll: (dec value: e third value: 2);
				nextPutAll: '  y '; nextPutAll: (dec value: e second value: 2); nextPutAll: ' a '; nextPutAll: (dec value: e fourth value: 2);
				nextPutAll: '  ('; nextPutAll: (dec value: e third - e first value: 1); nextPutAll: ' x '; nextPutAll: (dec value: e fourth - e second value: 1); nextPutAll: ' ud)'; newLine.
			quantosLonge > 0 ifTrue: [
				s nextPutAll: 'ATENÇÃO: '; print: quantosLonge; nextPutAll: ' entidade(s) longe do resto (lixo distante, ZOOM E inútil): '.
				(lixo first: (lixo size min: 5)) do: [:l |
					s nextPutAll: l second; space; nextPutAll: l first; nextPutAll: ' em ('; nextPutAll: (dec value: l fourth value: 0); nextPutAll: ', '; nextPutAll: (dec value: l fifth value: 0); nextPut: $)]
						separatedBy: [s nextPutAll: ', '].
				s newLine]].
		s nextPutAll: 'camadas: '; print: cam size; nextPutAll: ' ('; print: self camadasVazias size; nextPutAll: ' vazias)  |  blocos definidos: '; print: self blocos size;
			nextPutAll: '  |  xrefs: '; print: self xrefs size; nextPutAll: '  |  imagens: '; print: self imagens size.
		proxies isEmpty ifFalse: [
			s newLine; nextPutAll: 'objetos Civil 3D / proxy: '; print: (proxies inject: 0 into: [:t :a | t + a value]);
				nextPutAll: ' -> não regravar este DWG com ezdxf; editar só pelo accoreconsole/Civil 3D'].
		self layouts linhas do: [:l | | ou |
			ou := [:t | t isEmpty ifTrue: ['-'] ifFalse: [t]].
			s newLine; nextPutAll: '  layout '''; nextPutAll: l first; nextPutAll: ''': '; print: l third; nextPutAll: ' ent, '; print: l fourth; nextPutAll: ' vp | ';
				nextPutAll: (ou value: (l at: 5)); nextPutAll: ' | '; nextPutAll: (ou value: (l at: 6)); nextPutAll: ' | ctb '; nextPutAll: (ou value: (l at: 7));
				nextPutAll: ' | '; nextPutAll: ((l at: 9) ifNil: ['None']); space; nextPutAll: (l at: 10)]]! !

!ImperiumDwgInventario methodsFor: 'saida'!
gravaEm: umaPasta
	^self gravaEm: umaPasta substituindo: false! !

!ImperiumDwgInventario methodsFor: 'saida'!
gravaEm: umaPasta substituindo: sub
	"<nome>_inventario.json, _camadas.csv e _blocos.csv. umaPasta nil = pasta de trabalho\inventario. Recusa o acervo e, sem substituindo: true, arquivo que já existe. Devolve os três caminhos"
	| base nomes |
	base := (ImperiumOda pastaSaida: 'inventario' saida: umaPasta permitirAcervo: false) , '\' , doc nome.
	nomes := #('_inventario.json' '_camadas.csv' '_blocos.csv') collect: [:x | base , x].
	nomes do: [:n |
		ImperiumOda checaSaida: n entradas: {doc caminho} permitirAcervo: false.
		(sub ~~ true and: [n asFileEntry exists]) ifTrue: [ImperiumErro signal: 'ImperiumDwgInventario: já existe ' , n , ' (use substituindo: true)']].
	(ImperiumArquivo em: nomes first) gravar: (ImperiumJson escreverIndentado: self dicionario) substituindo: sub.
	ImperiumDxfCsv gravar: nomes second cabecalho: self camadas colunas linhas: self camadas linhas casas: 3 substituindo: sub permitirAcervo: false.
	ImperiumDxfCsv gravar: nomes third cabecalho: self blocos colunas linhas: self blocos linhas casas: 3 substituindo: sub permitirAcervo: false.
	^nomes! !

!ImperiumDwgInventario methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'ImperiumDwgInventario '; nextPutAll: self arquivo; nextPutAll: ' ('; nextPutAll: doc versaoNome; nextPutAll: ', '; nextPutAll: doc unidade;
		nextPutAll: '): model '; print: doc entidades size; nextPutAll: ' ent, '; print: (doc layouts reject: [:l | l nome = 'Model']) size; nextPutAll: ' layouts, ';
		print: doc camadas size; nextPutAll: ' camadas ('; print: self camadasVazias size; nextPutAll: ' vazias), '; print: self blocos size; nextPutAll: ' blocos, ';
		print: self xrefs size; nextPutAll: ' xrefs, '; print: self imagens size; nextPutAll: ' imagens, lixo distante '; print: self quantosLonge;
		nextPutAll: ', proxies '; print: (proxies inject: 0 into: [:t :a | t + a value])! !
