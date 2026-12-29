"Seção do teste independente do agente T: sistema: arquivos, JSON e HTTP. Avaliada pelo teste_independente.st (não roda sozinha)."
| V anota corta guarda teste confere igual ps achar req pedir st corpo ev toque abertaFecha marca tok porta srvPid base lf crlf tab r s0 s1 t res dirS bytesDe arq sem j erros sockets |
V := Smalltalk at: #ImperiumTV.
anota := V at: #anota. corta := V at: #corta. guarda := V at: #guarda. teste := V at: #teste. confere := V at: #confere.
igual := V at: #igual. ps := V at: #ps. achar := V at: #achar. req := V at: #req. pedir := V at: #pedir. st := V at: #st.
corpo := V at: #corpo. ev := V at: #ev. toque := V at: #toque. abertaFecha := V at: #abertaFecha. marca := V at: #marca.
tok := V at: #tok. porta := V at: #porta. srvPid := V at: #srvPid. base := V at: #base. lf := V at: #lf. crlf := V at: #crlf. tab := V at: #tab.
"---------- sistema: arquivos ----------"
dirS := base , '\sis'.
bytesDe := [:caminho :bytes | | e | e := caminho asFileEntry. e parent assureExistence. e binaryContents: bytes].
teste value: 'sistema: arquivo com acento, espaço e emoji no nome (gravar e ler)' value: false value: 20 value: [
	arq := ImperiumArquivo em: dirS , '\pasta com espaço ação\arquivo ção ñ 漢 🙂.txt'.
	arq gravar: 'conteúdo ação 🙂' , lf substituindo: true.
	confere value: (arq existe and: [igual value: arq texto value: 'conteúdo ação 🙂' , lf]) value: arq printString].
teste value: 'sistema: caminho com mais de 260 caracteres (gravar, existe, ler)' value: false value: 30 value: [
	t := dirS.
	[t size < 300] whileTrue: [t := t , '\pasta_de_nome_comprido_para_passar_de_260'].
	t := t , '\arquivo_longo.txt'.
	res := [arq := ImperiumArquivo em: t. arq gravar: 'longo' substituindo: true. {arq existe. arq texto}] on: Error do: [:e | e return: e class name , ': ' , e messageText].
	confere value: (res isArray and: [res first == true and: [res last = 'longo']]) value: 'caminho de ' , t size printString , ' caracteres: ' , (corta value: res printString)].
teste value: 'sistema: BOM UTF-8 sai na leitura' value: false value: 20 value: [
	bytesDe value: dirS , '\bom8.txt' value: #[239 187 191 97 98 99 10 100].
	arq := ImperiumArquivo em: dirS , '\bom8.txt'.
	confere value: (arq texto = ('abc' , lf , 'd') and: [arq linhas size = 2 and: [(arq primeiras: 1) = 'abc']]) value: arq texto printString].
teste value: 'sistema: arquivo UTF-16 com BOM (o que o PowerShell 5.1 grava com >) é lido como texto' value: false value: 20 value: [
	bytesDe value: dirS , '\bom16.txt' value: #[255 254 97 0 231 0 13 0 10 0 98 0].
	arq := ImperiumArquivo em: dirS , '\bom16.txt'.
	confere value: (igual value: arq texto value: 'aç' , crlf , 'b') value: 'texto lido: ' , arq texto printString].
teste value: 'sistema: CRLF, LF e misto: linhas e contaLinhas batem' value: false value: 20 value: [
	res := {#[97 13 10 98 13 10]. #[97 10 98]. #[97 13 10 98 10 99]. #[97 10 10 98 10]} collect: [:bs |
		bytesDe value: dirS , '\quebras.txt' value: bs.
		arq := ImperiumArquivo em: dirS , '\quebras.txt'.
		{arq linhas size. arq contaLinhas. (arq linhas collect: [:l | l]) asArray}].
	confere value: (res allSatisfy: [:x | (x at: 1) = (x at: 2)]) value: res printString].
teste value: 'sistema: CR sozinho (quebra antiga do Mac): linhas e contaLinhas batem' value: false value: 20 value: [
	bytesDe value: dirS , '\so_cr.txt' value: #[97 13 98 13 99].
	arq := ImperiumArquivo em: dirS , '\so_cr.txt'.
	confere value: arq linhas size = arq contaLinhas value: 'linhas ' , arq linhas printString , ', contaLinhas ' , arq contaLinhas printString].
teste value: 'sistema: arquivo vazio' value: false value: 20 value: [
	bytesDe value: dirS , '\vazio.txt' value: #[].
	arq := ImperiumArquivo em: dirS , '\vazio.txt'.
	res := {arq texto. arq linhas size. arq contaLinhas. arq primeiras: 3. arq ultimas: 3. (arq procurar: 'x') size}.
	confere value: res = {''. 0. 0. ''. ''. 0} value: res printString].
teste value: 'sistema: arquivo travado por outro processo dá erro claro (ImperiumErro que não diga "não existe"), sem travar' value: false value: 40 value: [
	arq := ImperiumArquivo em: dirS , '\travado.txt'.
	arq gravar: 'travado' substituindo: true.
	sem := Semaphore new.
	[ImperiumProcesso powershell: '$f = [IO.File]::Open(''' , arq caminho , ''', ''Open'', ''ReadWrite'', ''None''); Start-Sleep -Seconds 8; $f.Close()'. sem signal] forkAt: 31.
	(Delay forSeconds: 3) wait.
	res := {[arq texto. 'leu sem erro'] on: Error do: [:e | e return: e class name , ': ' , e messageText].
		[arq gravar: 'novo' substituindo: true. 'gravou sem erro'] on: Error do: [:e | e return: e class name , ': ' , e messageText]}.
	sem waitTimeoutMSecs: 15000.
	confere value: (res allSatisfy: [:x | (x beginsWith: 'ImperiumErro') and: [(achar value: x value: 'não existe') not]]) value: res printString].
teste value: 'sistema: pasta e arquivo inexistentes dão ImperiumErro ou lista vazia' value: false value: 20 value: [
	res := {[(ImperiumPasta em: dirS , '\nao_existe_T') arquivos size printString] on: Error do: [:e | e return: e class name , ': ' , e messageText].
		[(ImperiumArquivo em: dirS , '\nao_existe_T.txt') texto] on: Error do: [:e | e return: e class name , ': ' , e messageText].
		[(ImperiumArquivo em: dirS , '\nao_existe_T.txt') primeiras: 2] on: Error do: [:e | e return: e class name , ': ' , e messageText]}.
	confere value: (res allSatisfy: [:x | x = '0' or: [x beginsWith: 'ImperiumErro']]) value: res printString].

"---------- sistema: JSON ----------"
j := ImperiumJson.
teste value: 'sistema: JSON com escapes simples' value: false value: 10 value: [
	t := (j ler: '"\"\\\/\b\f\n\r\t"') dado.
	confere value: (t asArray collect: [:c | c codePoint]) = #(34 92 47 8 12 10 13 9) value: (t asArray collect: [:c | c codePoint]) printString].
teste value: 'sistema: JSON \u (ç, ã) e par substituto (emoji)' value: false value: 10 value: [
	t := (j ler: '"\u00e7\u00E3"') dado.
	s0 := (j ler: '"\ud83d\ude00"') dado.
	confere value: ((igual value: t value: 'çã') and: [s0 size = 1 and: [s0 first codePoint = 16r1F600]]) value: t printString , ' / ' , (s0 asArray collect: [:c | c codePoint printStringHex]) printString].
teste value: 'sistema: JSON substituto solto vira U+FFFD' value: false value: 10 value: [
	t := (j ler: '"\ud83dx"') dado.
	s0 := (j ler: '"\ude00"') dado.
	confere value: ((t asArray collect: [:c | c codePoint]) = #(16rFFFD 120) and: [(s0 asArray collect: [:c | c codePoint]) = #(16rFFFD)])
		value: (t asArray collect: [:c | c codePoint]) printString , ' / ' , (s0 asArray collect: [:c | c codePoint]) printString].
teste value: 'sistema: JSON números grandes e com expoente (E maiúsculo, como o JSON permite)' value: false value: 10 value: [
	res := {(j ler: '123456789012345678901234567890') dado. (j ler: '-1.5E-3') dado. (j ler: '1E2') dado. (j ler: '0.1') dado. (j ler: '-0') dado}.
	confere value: ((res at: 1) = 123456789012345678901234567890 and: [((res at: 2) - -0.0015) abs < 1.0e-12 and: [(res at: 3) = 100 and: [(res at: 4) = 0.1]]])
		value: res printString].
teste value: 'sistema: JSON 1e400 não quebra (infinito ou erro claro)' value: false value: 10 value: [
	t := [(j ler: '1e400') dado] on: ImperiumErro do: [:e | e return: 'ImperiumErro'].
	confere value: (t = 'ImperiumErro' or: [t isInfinite or: [t = (10 raisedTo: 400)]]) value: (corta value: t printString)].
teste value: 'sistema: JSON do ConvertTo-Json do PowerShell (1E+20 e 1E-06) lido com o valor certo' value: false value: 30 value: [
	r := (ImperiumPowerShell rodar: '@{v=1e20; w=0.000001} | ConvertTo-Json -Compress') json.
	confere value: ((r em: 'v') = 1.0e20 and: [((r em: 'w') - 1.0e-6) abs < 1.0e-12]) value: 'o PowerShell mandou 1E+20 e 1E-06; o ImperiumJson leu ' , (r em: 'v') printString , ' e ' , (r em: 'w') printString].
teste value: 'sistema: JSON com 500 níveis de aninhamento (ler e escrever de volta)' value: false value: 20 value: [
	t := (String new: 500 withAll: $[) , '1' , (String new: 500 withAll: $]).
	s0 := j escrever: (j ler: t) dado.
	confere value: s0 = t value: 'ida e volta igual: ' , (s0 = t) printString].
teste value: 'sistema: JSON com 100.000 níveis não derruba a imagem' value: false value: 60 value: [
	t := (String new: 100000 withAll: $[) , (String new: 100000 withAll: $]).
	s0 := [(j ler: t) dado. 'leu'] on: ImperiumErro do: [:e | e return: 'ImperiumErro'].
	confere value: (s0 = 'leu' or: [s0 = 'ImperiumErro']) value: s0].
teste value: 'sistema: JSON malformado de vários jeitos dá ImperiumErro sem travar' value: false value: 60 value: [
	erros := OrderedCollection new.
	#('' '   ' '{' '[1,2' '{"a":1,}' '{"a" 1}' '[1 2]' '{a:1}' 'tru' 'nul' '"abc' '"\x"' '"\u12"' '"\u12' '01' '1.' '.5' '--1' 'NaN' 'Infinity' '''a''' '[1,]' '{"a":}' '"a
b"') do: [:x | | rr |
		rr := guarda value: 3 value: [[(j ler: x) dado. 'aceitou'] on: ImperiumErro do: [:e | e return: 'ImperiumErro']].
		rr = 'ImperiumErro' ifFalse: [erros add: x printString , ' -> ' , rr printString]].
	confere value: erros isEmpty value: 'não deram ImperiumErro: ' , erros asArray printString].
teste value: 'sistema: JSON com lixo depois do valor ([1]] e {"a":1} xyz) dá erro' value: false value: 20 value: [
	res := #('[1]]' '{"a":1} xyz' '1 2' 'true false') collect: [:x | x -> ([(j ler: x) dado printString] on: ImperiumErro do: [:e | e return: 'ImperiumErro'])].
	confere value: (res allSatisfy: [:a | a value = 'ImperiumErro']) value: res printString].
teste value: 'sistema: JSON escrever e ler de volta texto com controle, aspas, barra e emoji' value: false value: 10 value: [
	t := 'a"b\c' , (String with: (Character codePoint: 1) with: Character tab with: Character lf) , 'ação 🙂'.
	s0 := (j ler: (j escrever: {t. Float nan. 1/3})) dado.
	confere value: ((igual value: s0 first value: t) and: [(s0 at: 2) isNil]) value: (j escrever: {t. Float nan. 1/3})].

"---------- sistema: HTTP ----------"
teste value: 'sistema: HTTP para porta fechada dá erro rápido, sem exceção' value: false value: 30 value: [
	r := (ImperiumHttp new limite: 10) get: 'http://127.0.0.1:' , (V at: #porta2) printString , '/'.
	confere value: (r ok not and: [r tempoEsgotado not and: [(r instVarNamed: 'erro') notNil and: [(r instVarNamed: 'duracaoMs') < 6000]]]) value: r printString].
teste value: 'sistema: HTTP com tempo esgotado (servidor que aceita e não responde)' value: false value: 30 value: [
	sockets := Socket newTCP.
	sockets listenOn: (V at: #porta2) backlogSize: 4 interface: #[127 0 0 1].
	r := [(ImperiumHttp new limite: 2) get: 'http://127.0.0.1:' , (V at: #porta2) printString , '/lento'] ensure: [sockets destroy].
	confere value: (r tempoEsgotado and: [(r instVarNamed: 'duracaoMs') < 5000]) value: r printString].

