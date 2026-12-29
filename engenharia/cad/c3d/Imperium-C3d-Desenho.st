'Imperium-C3d-Desenho: terraplenagem desenhada na ImperiumC3dSessao sem código próprio: estilo de superfície, rótulos das curvas, contorno com cotas e área, perfil longitudinal, ordem de desenho e quadros. Cada mensagem roda o script do mesmo nome do catálogo; os mesmos nomes servem no lote:. Requer Imperium-C3d e Imperium-C3d-Sessao. 28/12/2026.'!

!ImperiumC3d class methodsFor: 'terraplenagem'!
csv: pontos em: umCaminho
	"Grava os pontos (#(x y z) ou {x@y. z}) no CSV que o superficie_pontos lê; responde o caminho, com barras."
	| lf num |
	(ImperiumAcad protegido: umCaminho) ifTrue: [^ImperiumC3dErro sinaliza: 'recusado: ' , umCaminho , ' está numa pasta protegida'].
	lf := String with: Character lf.
	num := [:v | v isInteger ifTrue: [v printString] ifFalse: [v asFloat printString]].
	(ImperiumArquivo em: umCaminho) gravar: (String streamContents: [:s | pontos do: [:p | | c |
		c := p first isPoint ifTrue: [{p first x. p first y. p second}] ifFalse: [p].
		c size < 3 ifTrue: [^ImperiumC3dErro sinaliza: 'ponto sem x, y e z: ' , p printString].
		s nextPutAll: (num value: c first); nextPut: $;; nextPutAll: (num value: c second); nextPut: $;; nextPutAll: (num value: c third); nextPutAll: lf]]) substituindo: true.
	^umCaminho copyReplaceAll: '\' with: '/'! !

!ImperiumC3d class methodsFor: 'terraplenagem'!
vistaDoPerfil: pares
	"{largura. altura (mm da folha). centro (x@y do Model)} do que o script perfil_desenho vai desenhar com os mesmos argumentos; exige cota_min e cota_max."
	| a n eixo esc k exa em l h baixo |
	a := Dictionary newFrom: pares asArray.
	n := [:c :padrao | | v | v := a at: c ifAbsent: [padrao]. v isNumber ifTrue: [v] ifFalse: [(v copyReplaceAll: ',' with: '.') asNumber]].
	#('eixo' 'cota_min' 'cota_max') do: [:c | (a includesKey: c) ifFalse: [^ImperiumC3dErro sinaliza: 'vista do perfil: falta ' , c]].
	eixo := self pontosDe: (a at: 'eixo').
	esc := n value: 'escala' value: 500. exa := n value: 'exagero' value: 10. k := esc / 1000.0.
	em := (self pontosDe: (a at: 'em' ifAbsent: ['0,0'])) first.
	l := 0. 2 to: eixo size do: [:i | l := l + ((eixo at: i) dist: (eixo at: i - 1))].
	h := ((n value: 'cota_max' value: 0) - (n value: 'cota_min' value: 0)) * exa.
	baixo := (a includesKey: 'projeto') ifTrue: [75] ifFalse: [41].
	^{24 + (l / k) + 6 + 2. baixo + (h / k) + 4.
		(em x + (l / 2.0) + (6 - 24 / 2.0 * k)) @ (em y + (h / 2.0) + (2 - baixo / 2.0 * k))}! !

!ImperiumC3d class methodsFor: 'terraplenagem'!
vistaDoPerfil: pares na: umaFolha centro: p
	"Viewport do ImperiumDesenho, na folha e na escala do perfil que o Civil 3D ainda vai desenhar; responde {x0. y0. x1. y1} na folha, para pôr o título."
	| v c w h r |
	v := self vistaDoPerfil: pares.
	w := v first / 2.0. h := v second / 2.0. c := p.
	r := {c x - w. c y - h. c x + w. c y + h}.
	umaFolha viewport: r centro: v third escala: ((Dictionary newFrom: pares asArray) at: 'escala' ifAbsent: [500]).
	^r! !

!ImperiumC3d class methodsFor: 'terraplenagem'!
pontosDe: v
	"'x,y;x,y' ou coleção de pontos -> pontos"
	v isPoint ifTrue: [^{v}].
	^(v isString ifTrue: [(v findTokens: ';') collect: [:t | (t findTokens: ', ') collect: [:x | x asNumber]]] ifFalse: [v])
		asArray collect: [:x | x isPoint ifTrue: [x] ifFalse: [x first @ x second]]! !

!ImperiumC3dSessao methodsFor: 'terraplenagem'!
estilo: pares
	"{'superficie' -> 'TN'. 'intermediaria' -> 0.5. 'mestra' -> 2.5}; superfície que não aparece: {'superficie' -> 'PROJETO,VOLUME'. 'oculta' -> 'sim'}"
	^self script: 'estilo' com: pares! !

!ImperiumC3dSessao methodsFor: 'terraplenagem'!
rotulos: pares
	"{'superficie' -> 'TN'. 'mestra' -> 2.5. 'escala' -> 250}: cota das curvas mestras, rótulo do Civil 3D ligado à superfície"
	^self script: 'rotulos' com: pares! !

!ImperiumC3dSessao methodsFor: 'terraplenagem'!
contorno: pares
	"{'pontos' -> {20@15. 60@15. 60@45. 20@45}. 'nome' -> 'PLATÔ'. 'escala' -> 250. 'vertices' -> 'V'}: contorno, cotas dos lados e área"
	^self script: 'contorno' com: pares! !

!ImperiumC3dSessao methodsFor: 'terraplenagem'!
perfilDesenho: pares
	"{'eixo' -> {0@30. 80@30}. 'superficie' -> 'TN'. 'projeto' -> 'PROJETO'. 'em' -> (120@0). 'escala' -> 500. 'exagero' -> 10}"
	^self script: 'perfil_desenho' com: pares! !

!ImperiumC3dSessao methodsFor: 'terraplenagem'!
ordem: pares
	"{'fundo' -> 'PLATO-HACHURA,PERFIL-AREAS'. 'topo' -> 'EIXO'}"
	^self script: 'ordem' com: pares! !

!ImperiumC3dSessao methodsFor: 'terraplenagem'!
preenche: pares
	"{'COTA' -> '102,50'}: troca @COTA@ nos textos. No lote:, depois do volume e do contorno, CORTE, ATERRO, SALDO e AREA saem sozinhos."
	^self script: 'preenche' com: pares! !

!ImperiumC3dSessao methodsFor: 'terraplenagem'!
cotas: pares
	"{'superficie' -> 'TN'. 'pontos' -> {0@30. 5@30}}: linhas @@PONTO, sem desenhar"
	^self script: 'cotas' com: pares! !

!ImperiumC3dSessao methodsFor: 'terraplenagem'!
csv: chave cabecalho: umaLinha em: umCaminho
	"Marcas @@CHAVE em CSV com ponto e vírgula, tantas colunas quantas o cabeçalho tem: s csv: 'ESTACA' cabecalho: 'estaca;x;y;z' em: '...\PERFIL.csv'"
	| n lf p |
	n := (umaLinha findTokens: ';') size. lf := String with: Character lf.
	(self marcas: chave) isEmpty ifTrue: [^ImperiumC3dErro sinaliza: 'nenhuma linha @@' , chave , ' nesta sessão'].
	p := ImperiumAcad confereSaida: umCaminho.
	(ImperiumArquivo em: p) gravar: (String streamContents: [:s |
		s nextPutAll: umaLinha; nextPutAll: lf.
		(self marcas: chave) do: [:l |
			((l findTokens: ' ') first: n) do: [:x | s nextPutAll: x] separatedBy: [s nextPut: $;].
			s nextPutAll: lf]]).
	arquivos add: p.
	^p! !
