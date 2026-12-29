"Seção do teste independente do agente T: servidor: token, Origin, erros, tempo esgotado, tamanhos e corte. Avaliada pelo teste_independente.st (não roda sozinha)."
| V anota corta guarda teste confere igual ps achar req pedir st corpo ev toque abertaFecha marca tok porta srvPid base lf crlf tab r s0 s1 t res lista |
V := Smalltalk at: #ImperiumTV.
anota := V at: #anota. corta := V at: #corta. guarda := V at: #guarda. teste := V at: #teste. confere := V at: #confere.
igual := V at: #igual. ps := V at: #ps. achar := V at: #achar. req := V at: #req. pedir := V at: #pedir. st := V at: #st.
corpo := V at: #corpo. ev := V at: #ev. toque := V at: #toque. abertaFecha := V at: #abertaFecha. marca := V at: #marca.
tok := V at: #tok. porta := V at: #porta. srvPid := V at: #srvPid. base := V at: #base. lf := V at: #lf. crlf := V at: #crlf. tab := V at: #tab.
"---------- servidor: token ----------"
teste value: 'servidor: GET /ping sem token responde' value: false value: 15 value: [
	r := pedir value: (req value: 'GET' value: '/ping' value: #() value: nil) value: 5.
	confere value: ((st value: r) = 200 and: [(corpo value: r) = 'ok']) value: (abertaFecha value: r)].
teste value: 'servidor: o token do arquivo existe e não está vazio' value: false value: 5 value: [
	confere value: tok size >= 32 value: 'tamanho do token: ' , tok size printString , ' caracteres (valor não mostrado)'].
lista := {
	{'sem X-Token'. #()}.
	{'X-Token errado (mesmo tamanho)'. {'X-Token: ' , (String new: tok size withAll: $0)}}.
	{'X-Token vazio'. #('X-Token: ')}.
	{'X-Token só com espaços'. #('X-Token:     ')}.
	{'X-Token com espaço no meio'. {'X-Token: ' , (tok copyFrom: 1 to: 10) , ' ' , (tok copyFrom: 11 to: tok size)}}.
	{'X-Token sem o último caractere'. {'X-Token: ' , tok allButLast}}.
	{'X-Token com um caractere a mais'. {'X-Token: ' , tok , 'x'}}.
	{'token em Authorization: Bearer'. {'Authorization: Bearer ' , tok}}.
	{'token em outro cabeçalho (Y-X-Token)'. {'Y-X-Token: ' , tok}}.
	{'X-Token em maiúsculas trocadas no valor'. {'X-Token: ' , tok asUppercase}}}.
lista do: [:caso |
	teste value: 'servidor: 403 e nada roda com ' , caso first value: false value: 15 value: [
		r := pedir value: (req value: 'POST' value: '/eval' value: caso last value: marca) value: 5.
		confere value: (st value: r) = 403 value: (abertaFecha value: r)]].
teste value: 'servidor: token pela query string (?x-token= e ?token=) é recusado' value: false value: 20 value: [
	r := pedir value: (req value: 'POST' value: '/eval?x-token=' , tok value: #() value: marca) value: 5.
	s0 := pedir value: (req value: 'POST' value: '/eval?token=' , tok , '&X-Token=' , tok value: #() value: marca) value: 5.
	confere value: ((st value: r) = 403 and: [(st value: s0) = 403]) value: (abertaFecha value: r) , ' / ' , (abertaFecha value: s0)].
teste value: 'servidor: todas as rotas sem token dão 403 (/diga /salvar /sair /xyz, GET /eval, PUT, OPTIONS)' value: false value: 30 value: [
	res := {{'POST'. '/diga'}. {'POST'. '/salvar'}. {'POST'. '/sair'}. {'POST'. '/xyz'}. {'GET'. '/eval'}. {'PUT'. '/eval'}. {'DELETE'. '/sair'}. {'POST'. '/EVAL'}} collect: [:mc |
		r := pedir value: (req value: mc first value: mc last value: #() value: marca) value: 5.
		mc first , ' ' , mc last , '=' , (st value: r) printString].
	s0 := pedir value: (req value: 'GET' value: '/ping' value: #() value: nil) value: 5.
	confere value: ((res allSatisfy: [:x | x endsWith: '=403']) and: [(corpo value: s0) = 'ok'])
		value: (res inject: '' into: [:a :b | a , b , ' ']) , '; depois, ping: ' , (corpo value: s0)].
teste value: 'servidor: nome do cabeçalho em minúsculas (x-token) é aceito' value: false value: 15 value: [
	r := pedir value: (req value: 'POST' value: '/eval' value: {'x-token: ' , tok} value: '3+4') value: 5.
	confere value: ((st value: r) = 200 and: [(corpo value: r) = '7']) value: (abertaFecha value: r)].
teste value: 'servidor: nome do cabeçalho em MAIÚSCULAS (X-TOKEN) é aceito' value: false value: 15 value: [
	r := pedir value: (req value: 'POST' value: '/eval' value: {'X-TOKEN: ' , tok} value: '3+4') value: 5.
	confere value: ((st value: r) = 200 and: [(corpo value: r) = '7']) value: (abertaFecha value: r)].
teste value: 'servidor: espaços em volta do valor do token (OWS do HTTP) são tolerados' value: false value: 15 value: [
	r := pedir value: (req value: 'POST' value: '/eval' value: {'X-Token:    ' , tok , '   '} value: '3+4') value: 5.
	confere value: ((st value: r) = 200 and: [(corpo value: r) = '7']) value: (abertaFecha value: r)].
teste value: 'servidor: nada do que veio sem token válido rodou (#ImperiumT_Rodou ausente)' value: false value: 15 value: [
	r := ev value: 'Smalltalk includesKey: #ImperiumT_Rodou' value: #() value: 5.
	confere value: (corpo value: r) = 'false' value: (abertaFecha value: r)].

"---------- servidor: Origin (navegador) ----------"
teste value: 'servidor: requisição com Origin de navegador e token válido é recusada (defesa contra página web/rebinding)' value: false value: 15 value: [
	r := ev value: '3+4' value: #('Origin: http://exemplo.invalido') value: 5.
	confere value: (st value: r) = 403 value: (abertaFecha value: r)].
teste value: 'servidor: pré-voo CORS (OPTIONS com Origin) não libera o navegador' value: false value: 15 value: [
	r := pedir value: (req value: 'OPTIONS' value: '/eval'
		value: #('Origin: http://exemplo.invalido' 'Access-Control-Request-Method: POST' 'Access-Control-Request-Headers: x-token') value: nil) value: 5.
	confere value: ((st value: r) ~= 200 and: [(achar value: ((r at: #cab ifAbsent: ['']) asLowercase) value: 'access-control-allow') not])
		value: (abertaFecha value: r)].

"---------- servidor: erros ----------"
toque value.
teste value: 'servidor: erro de sintaxe em uma linha (400), sem derrubar' value: false value: 15 value: [
	r := ev value: '3 + ' value: #() value: 5.
	confere value: ((st value: r) = 400 and: [((corpo value: r) beginsWith: 'ERRO DE SINTAXE') and: [((corpo value: r) includes: Character lf) not]]) value: (abertaFecha value: r)].
teste value: 'servidor: erro de execução (1/0) em uma linha (500)' value: false value: 15 value: [
	r := ev value: '1/0' value: #() value: 5.
	confere value: ((st value: r) = 500 and: [(achar value: (corpo value: r) value: 'ZeroDivide') and: [((corpo value: r) includes: Character lf) not]]) value: (abertaFecha value: r)].
teste value: 'servidor: mensagem não entendida em uma linha' value: false value: 15 value: [
	r := ev value: 'nil fooImpT' value: #() value: 5.
	confere value: ((st value: r) = 500 and: [((corpo value: r) includes: Character lf) not]) value: (abertaFecha value: r)].
teste value: 'servidor: erro com quebra de linha na mensagem sai em uma linha' value: false value: 15 value: [
	r := ev value: 'self error: ''linha1'' , (String with: Character lf) , ''linha2''' value: #() value: 5.
	confere value: ((st value: r) = 500 and: [(achar value: (corpo value: r) value: 'linha1') and: [(achar value: (corpo value: r) value: 'linha2') not]]) value: (abertaFecha value: r)].
teste value: 'servidor: variável não declarada vira erro (400) e não abre menu' value: false value: 15 value: [
	r := ev value: 'xImpTNaoDeclarada + 1' value: #() value: 5.
	confere value: ((st value: r) = 400 and: [achar value: (corpo value: r) value: 'nao declarada']) value: (abertaFecha value: r)].
teste value: 'servidor: pedido de confirmação (PopUpMenu confirm:) vira erro, não trava' value: false value: 20 value: [
	r := ev value: 'PopUpMenu confirm: ''teste do agente T''' value: #('X-Timeout: 8') value: 12.
	confere value: ((st value: r) = 500 and: [achar value: (corpo value: r) value: 'interacao']) value: (abertaFecha value: r)].
teste value: 'servidor: self halt vira erro, não trava' value: false value: 20 value: [
	r := ev value: 'self halt. 1' value: #('X-Timeout: 8') value: 12.
	confere value: ((st value: r) = 500) value: (abertaFecha value: r)].
teste value: 'servidor: depois dos erros, 3+4 = 7' value: false value: 15 value: [
	r := ev value: '3+4' value: #() value: 5.
	confere value: (corpo value: r) = '7' value: (abertaFecha value: r)].

"---------- servidor: tempo esgotado ----------"
teste value: 'servidor: [true] whileTrue com X-Timeout 2 dá 504 e o servidor segue' value: false value: 30 value: [
	r := ev value: '[true] whileTrue' value: #('X-Timeout: 2') value: 15.
	s0 := ev value: '3+4' value: #() value: 5.
	confere value: ((st value: r) = 504 and: [(r at: #ms) < 6000 and: [(corpo value: s0) = '7']])
		value: (abertaFecha value: r) , ' / depois: ' , (abertaFecha value: s0)].
teste value: 'servidor: espera longa (Delay 60 s) com X-Timeout 1 dá 504 rápido' value: false value: 30 value: [
	r := ev value: '(Delay forSeconds: 60) wait. 1' value: #('X-Timeout: 1') value: 15.
	confere value: ((st value: r) = 504 and: [(r at: #ms) < 4000]) value: (abertaFecha value: r)].
teste value: 'servidor: X-Timeout absurdo (texto, negativo) cai no padrão sem erro' value: false value: 20 value: [
	r := ev value: '3+4' value: #('X-Timeout: abc') value: 5.
	s0 := ev value: '3+4' value: #('X-Timeout: -5') value: 5.
	confere value: ((corpo value: r) = '7' and: [(corpo value: s0) = '7']) value: (abertaFecha value: r) , ' / ' , (abertaFecha value: s0)].

"---------- servidor: tamanhos e corte ----------"
toque value.
teste value: 'servidor: corpo de 1 MB' value: false value: 60 value: [
	r := ev value: '"' , (String new: 1048576 withAll: $x) , '" 42' value: #() value: 50.
	confere value: (corpo value: r) = '42' value: (abertaFecha value: r)].
teste value: 'servidor: corpo de 10 MB' value: false value: 120 value: [
	r := ev value: '"' , (String new: 10485760 withAll: $x) , '" 42' value: #() value: 110.
	confere value: (corpo value: r) = '42' value: (abertaFecha value: r)].
teste value: 'servidor: resposta de 3 MB com X-Max 0 chega inteira e com Content-Length certo' value: false value: 60 value: [
	r := ev value: 'String new: 3000000 withAll: $a' value: #('X-Max: 0' 'X-Bruto: 1') value: 50.
	t := (r at: #cab ifAbsent: ['']) lines detect: [:l | l asLowercase beginsWith: 'content-length:'] ifNone: [''].
	confere value: ((r at: #bytes ifAbsent: [#[]]) size = 3000000 and: [(t copyAfter: $:) withBlanksTrimmed asNumber = 3000000])
		value: 'recebidos ' , (r at: #bytes ifAbsent: [#[]]) size printString , ' bytes; ' , t].
teste value: 'servidor: X-Max corta texto acentuado sem partir caractere (UTF-8 válido)' value: false value: 15 value: [
	r := ev value: '''ação'' , ''çãõ''' value: #('X-Max: 5') value: 5.
	confere value: ((ImperiumWin32 utf8Valido: (r at: #bytes ifAbsent: [#[]])) and: [(corpo value: r) beginsWith: '''ação…'])
		value: (abertaFecha value: r)].
teste value: 'servidor: X-Max corta logo depois de um emoji (4 bytes) sem partir' value: false value: 15 value: [
	r := ev value: '''a'' , (UnicodeString fromUtf8Bytes: #[240 159 152 128]) , ''bcd''' value: #('X-Max: 2' 'X-Bruto: 1') value: 5.
	s0 := ev value: '''a'' , (UnicodeString fromUtf8Bytes: #[240 159 152 128]) , ''bcd''' value: #('X-Max: 1' 'X-Bruto: 1') value: 5.
	confere value: ((ImperiumWin32 utf8Valido: (r at: #bytes ifAbsent: [#[]])) and: [(ImperiumWin32 utf8Valido: (s0 at: #bytes ifAbsent: [#[]]))
			and: [((r at: #bytes) copyFrom: 1 to: 5) = #[97 240 159 152 128] and: [(corpo value: s0) beginsWith: 'a…']]])
		value: (abertaFecha value: r) , ' / ' , (abertaFecha value: s0)].
teste value: 'servidor: Content-Length da resposta = bytes UTF-8 (com acento)' value: false value: 15 value: [
	r := ev value: '''ação 漢字 🙂''' value: #() value: 5.
	t := (r at: #cab ifAbsent: ['']) lines detect: [:l | l asLowercase beginsWith: 'content-length:'] ifNone: [''].
	confere value: ((t copyAfter: $:) withBlanksTrimmed asNumber = (r at: #bytes ifAbsent: [#[]]) size and: [igual value: (corpo value: r) value: '''ação 漢字 🙂'''])
		value: t , ', recebidos ' , (r at: #bytes ifAbsent: [#[]]) size printString].

