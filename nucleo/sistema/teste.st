"Teste dos objetos do sistema (agente O), em imagem limpa.
 Uso: roda_cuis.ps1 -Script teste.st -Imagem agente_O -Recriar -Limite 300 [<resultado.txt>]
 Grava uma linha por verificação ('ok nome: detalhe' ou 'FALHA nome: motivo') e no fim 'OK n / FALHA n'.
 Arquivos de teste numa pasta nova por rodada em %LOCALAPPDATA%\imperium_trabalho\imperium_O\teste.
 Sobe um servidor HTTP de teste em Smalltalk só em 127.0.0.1:47341 (servidor_teste.st: WebServer num processo próprio da imagem)
 e o fecha no fim. Nenhum Python. O único acesso externo é um GET a https://example.com."
| args lf B PS A P H J E T W base dir saidaArq anota teste confere nOk nFalha r t lista arq g curto pasta srv url j obj ws original novo b erros rs L |
args := Smalltalk startUpScriptArguments.
ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\sistema\carrega.st') asFileEntry.
B := Smalltalk at: #ImperiumBash. PS := Smalltalk at: #ImperiumPowerShell. A := Smalltalk at: #ImperiumArquivo. P := Smalltalk at: #ImperiumPasta.
H := Smalltalk at: #ImperiumHttp. J := Smalltalk at: #ImperiumJson. E := Smalltalk at: #ImperiumErro. T := Smalltalk at: #ImperiumTexto. W := Smalltalk at: #ImperiumWin32. L := Smalltalk at: #ImperiumLista.
lf := String with: Character lf.
base := (W variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_O'.
saidaArq := (args size >= 1 ifTrue: [args at: 1] ifFalse: [base , '\resultado_teste.txt']) asFileEntry.
saidaArq forceWriteStreamDo: [:s | s nextPutAll: 'teste Imperium-Sistema ' , Date today printString , ' ' , Time now printString , ' (Undeclared: ' , (Smalltalk at: #Undeclared) keys asArray printString , ')'; newLine].
anota := [:x | saidaArq appendStreamDo: [:s | s nextPutAll: x asString; newLine]].
nOk := 0. nFalha := 0.
teste := [:nome :bloco | | res |
	res := [bloco value] on: Error do: [:e | e return: 'FALHOU: erro Smalltalk: ' , e description].
	(res isString and: [res beginsWith: 'FALHOU'])
		ifTrue: [nFalha := nFalha + 1. anota value: 'FALHA ' , nome , ': ' , (res copyFrom: 9 to: res size)]
		ifFalse: [nOk := nOk + 1. anota value: 'ok ' , nome , ': ' , res asString]].
confere := [:condicao :detalhe | condicao ifTrue: [detalhe] ifFalse: ['FALHOU: ' , detalhe]].
dir := base , '\teste\rodada ' , ((DateAndTime now printString copyFrom: 1 to: 19) copyReplaceAll: ':' with: '-') , '\pasta com espaço e ação'.

"---------- bash ----------"
teste value: 'bash: acento ida e volta' value: [
	r := B rodar: 'echo "ação 漢字 🙂"'.
	confere value: (r ok and: [r linhas size = 1 and: [r linhas first = 'ação 漢字 🙂']]) value: r printString].
teste value: 'bash: código de saída diferente de zero' value: [
	r := B rodar: 'echo antes; exit 3'.
	confere value: (r codigo = 3 and: [r ok not and: [r saida = ('antes' , lf)]]) value: r printString].
teste value: 'bash: erro separado da saída' value: [
	r := B rodar: 'echo fora; echo dentro >&2'.
	confere value: (r saida = ('fora' , lf) and: [r erro = ('dentro' , lf)]) value: r printString].
teste value: 'bash: comando que estoura o tempo (limite 2 s, sleep 30)' value: [
	r := B new limite: 2; rodar: 'sleep 30'.
	confere value: (r tempoEsgotado and: [r duracaoMs < 6000 and: [r ok not]]) value: r printString].
teste value: 'bash: saída grande cortada (seq 1 300000)' value: [
	r := B rodar: 'seq 1 300000'.
	confere value: (r truncada and: [(r ultimas: 1) = '300000' and: [(r primeiras: 2) = ('1' , lf , '2') and: [r resumo size < 1500 and: [r printString size < 300]]]])
		value: r printString , '; resumo com ' , r resumo size printString , ' caracteres'].
teste value: 'bash: contendo (sem diferença de caixa, com número da linha)' value: [
	r := B rodar: 'printf "alfa\nbeta\ngama\nBETA\n"'.
	lista := r contendo: 'beta'.
	confere value: (lista size = 2 and: [lista first = '2: beta' and: [lista last = '4: BETA']]) value: lista printString].
teste value: 'bash: bash.exe achado sem depender do PATH' value: [
	t := B caminho.
	confere value: ((t endsWith: 'bash.exe') and: [(t includesSubstring: 'system32' caseSensitive: false) not]) value: t].
teste value: 'bash: entrada (stdin) com acento' value: [
	r := B new entrada: 'linha ção 漢'; rodar: 'cat'.
	confere value: (r saida = 'linha ção 漢') value: r printString].

"---------- PowerShell ----------"
teste value: 'powershell: acento ida e volta' value: [
	r := PS rodar: 'Write-Output "ação 漢字 🙂"'.
	confere value: (r ok and: [r linhas size = 1 and: [r linhas first = 'ação 漢字 🙂']]) value: r printString].
teste value: 'powershell: código de saída' value: [
	r := PS rodar: 'exit 5'.
	confere value: (r codigo = 5 and: [r ok not]) value: r printString].
teste value: 'powershell: comando que estoura o tempo (limite 2 s)' value: [
	r := PS new limite: 2; rodar: 'Start-Sleep -Seconds 30'.
	confere value: (r tempoEsgotado and: [r duracaoMs < 7000]) value: r printString].
teste value: 'powershell: linhas, primeiras e últimas' value: [
	r := PS rodar: '1..5 | ForEach-Object { "l$_" }'.
	confere value: (r linhas size = 5 and: [(r ultimas: 2) = ('l4' , lf , 'l5') and: [(r primeiras: 1) = 'l1']]) value: r printString].
teste value: 'powershell + json (ConvertTo-Json)' value: [
	r := PS rodar: '@{a=1; b=@(''x'',''ç'')} | ConvertTo-Json -Compress'.
	confere value: ((r json em: 'b.1') = 'ç' and: [(r json em: 'a') = 1]) value: r saida].

"---------- arquivo ----------"
arq := A em: dir , '\arquivo ção 漢.txt'.
original := 'linha 1 ação' , lf , 'linha 2 漢字 🙂' , lf.
teste value: 'arquivo: gravar novo (pasta com espaço e acento, nome com acento)' value: [
	t := arq existe.
	arq gravar: original.
	confere value: (t not and: [arq existe and: [arq texto = original]]) value: arq printString].
teste value: 'arquivo: não grava sobre arquivo existente' value: [
	r := [arq gravar: 'outro conteúdo'. 'gravou por cima'] on: E do: [:e | e return: e messageText].
	confere value: ((r includesSubstring: 'já existe' caseSensitive: true) and: [arq texto = original]) value: r].
teste value: 'arquivo: gravar substituindo: true' value: [
	novo := 'linha 1 ação' , lf , 'linha 2 漢字 🙂' , lf , 'linha 3 Ç' , lf.
	arq gravar: novo substituindo: true.
	confere value: (arq texto = novo) value: arq printString].
teste value: 'arquivo: acrescentar' value: [
	arq acrescentar: 'linha 4 fim'.
	confere value: ((arq texto endsWith: 'linha 4 fim') and: [arq contaLinhas = 4]) value: arq contaLinhas printString , ' linhas'].
teste value: 'arquivo: tamanho em bytes UTF-8 e data de hoje' value: [
	confere value: (arq tamanho = (T bytesDe: arq texto) size and: [arq data date = Date today]) value: arq tamanho printString , ' bytes, ' , (T data: arq data)].
teste value: 'arquivo: procurar texto com acento (número da linha)' value: [
	lista := arq procurar: '漢字'.
	confere value: (lista size = 1 and: [lista first = '2: linha 2 漢字 🙂']) value: lista printString].
teste value: 'arquivo: procurar sem diferença de caixa' value: [
	lista := arq procurar: 'LINHA' caixa: false.
	confere value: (lista size = 4 and: [(arq procurar: 'LINHA') isEmpty]) value: lista printString].
teste value: 'arquivo: substituir por conteúdo menor (zera antes de escrever)' value: [
	b := A em: dir , '\menor.txt'.
	b gravar: (String new: 5000 withAll: $z).
	b gravar: 'só isto' substituindo: true.
	confere value: (b texto = 'só isto' and: [b tamanho = 8]) value: b printString].
curto := A em: dir , '\curto.txt'.
curto gravar: 'a' , lf , 'b' , lf , 'c' , lf , 'd' , lf , 'e'.
teste value: 'arquivo: linhasDe: 2 ate: 3 e intervalo fora' value: [
	confere value: ((curto linhasDe: 2 ate: 3) = ('b' , lf , 'c') and: [(curto linhasDe: 9 ate: 12) isEmpty and: [curto linhas size = 5]]) value: (curto linhasDe: 2 ate: 3) printString].
g := A em: dir , '\grande.txt'.
ws := WriteStream on: String new.
1 to: 50000 do: [:i | ws nextPutAll: 'linha '; nextPutAll: i printString; nextPutAll: ' '; nextPutAll: (String new: 60 withAll: $x); nextPut: Character lf].
g gravar: ws contents.
teste value: 'arquivo grande (50.000 linhas): contaLinhas' value: [
	confere value: (g contaLinhas = 50000) value: g printString].
teste value: 'arquivo grande: primeiras: 2 e ultimas: 2 (lendo só o pedaço)' value: [
	t := (g primeiras: 2) , ' / ' , (g ultimas: 2).
	confere value: (((g primeiras: 2) beginsWith: 'linha 1 x') and: [((g ultimas: 1) beginsWith: 'linha 50000 x') and: [((g ultimas: 2) beginsWith: 'linha 49999 x')]]) value: (T corta: t em: 120)].
teste value: 'arquivo grande: procurar devolve o número da linha' value: [
	lista := g procurar: 'linha 43210 '.
	confere value: (lista size = 1 and: [lista first beginsWith: '43210: linha 43210 ']) value: (T corta: lista first em: 60)].
teste value: 'arquivo: inexistente (existe false, texto dá ImperiumErro)' value: [
	b := A em: dir , '\não existe.txt'.
	r := [b texto. 'leu'] on: E do: [:e | e return: e messageText].
	confere value: (b existe not and: [r includesSubstring: 'não existe' caseSensitive: true]) value: r].
teste value: 'arquivo: BOM do UTF-8 é tirado' value: [
	b := A em: dir , '\bom.txt'.
	b gravar: #[16rEF 16rBB 16rBF 97 98 99].
	confere value: (b texto = 'abc' and: [b tamanho = 6]) value: b texto printString].
teste value: 'arquivo: texto que não é UTF-8 é lido como Latin-1' value: [
	b := A em: dir , '\latin1.txt'.
	b gravar: #[99 231 227 111].
	t := b texto.
	confere value: (t size = 4 and: [(t at: 2) codePoint = 231 and: [(t at: 3) codePoint = 227]]) value: t printString].
teste value: 'arquivo: printString curto' value: [
	confere value: (arq printString size < 120) value: arq printString].
teste value: 'arquivo: json' value: [
	b := A em: dir , '\dado.json'.
	b gravar: '{"x": {"y": [1, "ção"]}}'.
	confere value: ((b json em: 'x.y.1') = 'ção') value: b json printString].

"---------- pasta ----------"
pasta := P em: dir.
(A em: dir , '\sub dir\fundo ç.md') gravar: 'conteúdo do fundo 漢字'.
teste value: 'pasta: listar com filtro e ordenação por nome' value: [
	lista := pasta arquivos: '*.txt'.
	confere value: (lista size = 6 and: [(lista collect: [:x | x nome]) asArray = ((lista collect: [:x | x nome]) asArray sort: [:p :q | p <= q])]) value: lista nomes printString].
teste value: 'pasta: dois padrões (*.json;*.txt)' value: [
	confere value: ((pasta arquivos: '*.json;*.TXT') size = 7) value: (pasta arquivos: '*.json;*.TXT') size printString].
teste value: 'pasta: maiores: 1 e recentes: 1' value: [
	confere value: ((pasta arquivos maiores: 1) first nome = 'grande.txt' and: [(pasta arquivos recentes: 1) size = 1]) value: (pasta arquivos maiores: 2) printString].
teste value: 'pasta: contar e contar: (recursivo)' value: [
	t := pasta contar.
	confere value: ((t beginsWith: '7 arquivos, 1 pasta,') and: [(pasta contar: '*.md') = 1]) value: t].
teste value: 'pasta: todosOsArquivos (subpasta com espaço e acento)' value: [
	lista := pasta todosOsArquivos.
	confere value: (lista size = 8 and: [(lista detect: [:x | x nome = 'fundo ç.md'] ifNone: [nil]) notNil]) value: lista size printString , ' arquivos'].
teste value: 'pasta: resumoArvore curto' value: [
	t := pasta resumoArvore.
	confere value: (t size < 1500 and: [(t includesSubstring: '.txt' caseSensitive: true) and: [t includesSubstring: 'sub dir' caseSensitive: true]]) value: (T corta: (t copyReplaceAll: lf with: ' // ') em: 400)].
teste value: 'pasta: procurar:em: em várias pastas' value: [
	lista := pasta procurar: '漢字' em: '*.txt;*.md'.
	confere value: (lista size = 2 and: [(lista first includesSubstring: '.txt:2: linha 2' caseSensitive: true)]) value: lista printString].
teste value: 'pasta: arquivos:em: com lista de pastas (sem repetir)' value: [
	lista := P arquivos: '*.md;*.json' em: {dir. dir , '\sub dir'}.
	confere value: (lista size = 2) value: lista printString].
teste value: 'pasta: inexistente' value: [
	b := P em: dir , '\não há'.
	confere value: (b existe not and: [(b printString includesSubstring: 'não existe' caseSensitive: true)]) value: b printString].
teste value: 'composição: os 2 maiores .txt e as linhas de cada' value: [
	lista := ((pasta todosOsArquivos: '*.txt') maiores: 2) collect: [:x | x nome -> x contaLinhas].
	confere value: (lista first = ('grande.txt' -> 50000) and: [lista printString size < 300]) value: lista printString].

"---------- HTTP (servidor de teste em 127.0.0.1) ----------"
url := 'http://127.0.0.1:47341'.
ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\sistema\servidor_teste.st') asFileEntry.
srv := [(Smalltalk at: #ImperiumServidorTeste) naPorta: 47341] on: Error do: [:e | e return: nil].
anota value: 'servidor de teste: ' , srv printString.
1 to: 40 do: [:i | ((H new limite: 1; get: url , '/') ok) ifFalse: [(Delay forMilliseconds: 200) wait]].
teste value: 'http: GET texto com acento e emoji' value: [
	r := H get: url , '/texto'.
	confere value: (r ok and: [r linhas first = 'olá, ação, 漢字 🙂' and: [r linhas size = 2]]) value: r printString].
teste value: 'http: GET json e caminho por pontos' value: [
	r := H get: url , '/json'.
	confere value: ((r json em: 'itens.1.v') = 'dois 漢' and: [(r json em: 'ok') = true and: [(r json em: 'nada') isNil]]) value: r json printString].
teste value: 'http: POST texto' value: [
	r := H post: url , '/eco' texto: 'corpo ção 漢'.
	confere value: ((r json em: 'corpo') = 'corpo ção 漢' and: [((r json em: 'tipo') beginsWith: 'text/plain')]) value: r texto].
teste value: 'http: POST json' value: [
	r := H post: url , '/eco' json: (OrderedDictionary new at: 'nome' put: 'ação'; at: 'n' put: 3; yourself).
	j := J ler: (r json em: 'corpo').
	confere value: ((j em: 'nome') = 'ação' and: [(j em: 'n') = 3 and: [((r json em: 'tipo') beginsWith: 'application/json')]]) value: r texto].
teste value: 'http: 404 e cabeçalhos' value: [
	r := H get: url , '/404'.
	confere value: (r codigo = 404 and: [r ok not and: [r texto = 'não achei' and: [((r cabecalho: 'Content-Type') beginsWith: 'text/plain')]]]) value: r printString].
teste value: 'http: tempo esgotado (limite 2 s, servidor demora 10 s)' value: [
	r := (H new limite: 2) get: url , '/lento'.
	confere value: (r tempoEsgotado and: [r duracaoMs < 5000 and: [r ok not]]) value: r printString].
teste value: 'http: corpo grande cortado (maximoDeBytes: 100000)' value: [
	r := (H new maximoDeBytes: 100000) get: url , '/grande'.
	confere value: (r truncada and: [r tamanho = 100000 and: [r printString size < 200]]) value: r printString].
teste value: 'http: conexão recusada vira erro, sem exceção' value: [
	r := (H new limite: 3) get: 'http://127.0.0.1:47349/'.
	confere value: (r ok not and: [r erro notNil]) value: r printString].
teste value: 'https: GET https://example.com' value: [
	r := H get: 'https://example.com'.
	confere value: (r ok and: [(r contendo: 'Example Domain') size >= 1]) value: r printString , ' ' , (r contendo: '<title>') printString].
srv ifNotNil: [srv parar].
teste value: 'http: servidor de teste fechado (a porta passa a recusar)' value: [
	(Delay forMilliseconds: 300) wait.
	r := (H new limite: 3) get: url , '/'.
	confere value: (srv notNil and: [srv ativo not and: [r ok not and: [r erro notNil]]]) value: srv printString , ' | ' , r printString].

"---------- JSON ----------"
teste value: 'json: \u e par substituto (emoji)' value: [
	t := (J ler: '{"a":"\u00e7\ud83d\ude42","b":"\u6f22"}') em: 'a'.
	confere value: (t = 'ç🙂' and: [((J ler: '{"b":"\u6f22"}') em: 'b') = '漢']) value: t printString].
teste value: 'json: caminho a.b.1.c, índice -1 e número' value: [
	j := J ler: '{"a":{"b":[10,{"c":"fim"}]}}'.
	confere value: ((j em: 'a.b.1.c') = 'fim' and: [(j em: 'a.b.-1.c') = 'fim' and: [(j em: 'a.b.0') = 10]]) value: (j em: 'a.b') printString].
teste value: 'json: chave inexistente dá ImperiumErro com as chaves' value: [
	r := [j em: 'a.x'. 'achou'] on: E do: [:e | e return: e messageText].
	confere value: (r includesSubstring: 'chaves: b' caseSensitive: true) value: r].
teste value: 'json: escrever e ler de volta (aspas, barra, acento, número, nulo)' value: [
	obj := OrderedDictionary new at: 'texto' put: 'aspas " barra \ ção 漢 🙂' , lf , 'fim'; at: 'n' put: 2.5; at: 'l' put: #(1 2 3); at: 'nada' put: nil; at: 'v' put: true; yourself.
	t := J escrever: obj.
	j := J ler: t.
	confere value: ((j em: 'texto') = (obj at: 'texto') and: [(j em: 'n') = 2.5 and: [(J escrever: j dado) = t]]) value: t].
teste value: 'json: resumo com chaves e tamanhos' value: [
	t := (J ler: '{"nome":"x","itens":[{"id":1,"v":"a"},{"id":2}],"ok":true}') resumo.
	confere value: ((t includesSubstring: 'itens: lista (2) de objeto (2 chaves: id, v)' caseSensitive: true) and: [t size < 300]) value: t].
teste value: 'json: texto indentado' value: [
	t := (J ler: '{"a":[1,2]}') textoIndentado.
	confere value: (t = ('{' , lf , '  "a": [' , lf , '    1,' , lf , '    2' , lf , '  ]' , lf , '}')) value: t printString].
teste value: 'json: escrever lista de ImperiumArquivo' value: [
	t := J escrever: (pasta arquivos: '*.txt').
	j := J ler: t.
	confere value: (j tamanho = 6 and: [((j em: '0.caminho') endsWith: '.txt')]) value: (T corta: t em: 120)].
teste value: 'json: texto inválido dá ImperiumErro' value: [
	r := [J ler: '{"a": '. 'leu'] on: E do: [:e | e return: e messageText].
	confere value: (r includesSubstring: 'não é JSON' caseSensitive: true) value: r].
teste value: 'json: valores: numa lista de objetos' value: [
	lista := (J ler: '[{"a":1},{"a":2},{"b":3}]') valores: 'a'.
	confere value: (lista asArray = #(1 2 nil)) value: lista printString].

"---------- defeitos 7, 12, 13 e 14 achados pelo agente T (25/12/2026) ----------"
teste value: 'defeito 7: JSON com E maiúsculo no expoente (1E+20, -1.5E-3, 1E2, 2e-2)' value: [
	rs := #('1E+20' '-1.5E-3' '1E2' '2e-2') collect: [:x | (J ler: x) dado].
	confere value: ((rs at: 1) = 1.0e20 and: [((rs at: 2) - -0.0015) abs < 1.0e-12 and: [(rs at: 3) = 100 and: [((rs at: 4) - 0.02) abs < 1.0e-12]]]) value: rs printString].
teste value: 'defeito 7: JSON do ConvertTo-Json (1E+20 e 1E-06)' value: [
	r := (PS rodar: '@{v=1e20; w=0.000001} | ConvertTo-Json -Compress') json.
	confere value: ((r em: 'v') = 1.0e20 and: [((r em: 'w') - 1.0e-6) abs < 1.0e-12]) value: (r em: 'v') printString , ' e ' , (r em: 'w') printString].
teste value: 'defeito 12: JSON malformado (27 formas) dá ImperiumErro de uma linha' value: [
	erros := OrderedCollection new.
	{''. '   '. '{'. '[1,2'. '{"a":1,}'. '{"a" 1}'. '[1 2]'. '{a:1}'. 'tru'. 'nul'. '"abc'. '"\x"'. '"\u12"'. '"\u12'. '01'. '1.'. '.5'. '--1'. 'NaN'. 'Infinity'. '''a'''. '[1,]'. '{"a":}'. '"a' , lf , 'b"'. '-'. '1e'. '+1'} do: [:x | | rr |
		rr := [(J ler: x) dado. 'aceitou'] on: E do: [:e | e return: e messageText].
		((rr beginsWith: 'ImperiumJson') and: [(rr includes: Character lf) not]) ifFalse: [erros add: x printString , ' -> ' , rr printString]].
	confere value: erros isEmpty value: (erros isEmpty ifTrue: ['27 recusados; ex.: ' , ([J ler: '01'] on: E do: [:e | e return: e messageText])] ifFalse: [erros asArray printString])].
teste value: 'defeito 12: JSON com lixo depois do valor dá ImperiumErro' value: [
	rs := #('[1]]' '{"a":1} xyz' '1 2' 'true false') collect: [:x | [(J ler: x) dado. 'aceitou'] on: E do: [:e | e return: 'ImperiumErro']].
	confere value: (rs allSatisfy: [:x | x = 'ImperiumErro']) value: rs printString].
teste value: 'defeito 12: JSON válido continua aceito (bordas)' value: [
	rs := #(' 1 ' '-0' '0.5' '[]' '{}' '"\/\b\f"' '[1,[2,[]],{"a":null}]' 'true' 'false' 'null' '1e400' '123456789012345678901234567890') collect: [:x | [(J ler: x) dado. 'ok'] on: E do: [:e | e return: e messageText]].
	confere value: ((rs allSatisfy: [:x | x = 'ok']) and: [((J ler: '123456789012345678901234567890') dado) = 123456789012345678901234567890 and: [(J ler: '1e400') dado isInfinite]]) value: rs printString].
teste value: 'defeito 12: JSON com 500 níveis vai e volta; 100.000 níveis dá ImperiumErro sem cair' value: [
	t := (String new: 500 withAll: $[) , '1' , (String new: 500 withAll: $]).
	r := [(J ler: (String new: 100000 withAll: $[) , (String new: 100000 withAll: $])) dado. 'leu'] on: E do: [:e | e return: 'ImperiumErro'].
	confere value: ((J escrever: (J ler: t) dado) = t and: [r = 'ImperiumErro']) value: '500 níveis ok; 100.000: ' , r].
teste value: 'defeito 13: arquivo UTF-16 LE com BOM (o > do PowerShell 5.1) lido como texto' value: [
	b := A em: dir , '\utf16le.txt'.
	b gravar: #[255 254 97 0 231 0 13 0 10 0 98 0].
	confere value: (b texto = ('aç' , (String with: Character cr) , lf , 'b') and: [b linhas asArray = #('aç' 'b') and: [b contaLinhas = 2 and: [(b procurar: 'ç') first = '1: aç' and: [(b primeiras: 1) = 'aç' and: [(b ultimas: 1) = 'b']]]]])
		value: b texto printString].
teste value: 'defeito 13: arquivo UTF-16 BE com BOM e emoji' value: [
	b := A em: dir , '\utf16be.txt'.
	b gravar: #[254 255 0 97 0 231 0 10 216 61 222 66].
	confere value: (b linhas asArray = #('aç' '🙂') and: [(b ocorrencias: '🙂') = 1]) value: b linhas printString].
teste value: 'defeito 14: arquivo travado por outro processo: leitura e gravação dizem "em uso", não "não existe"' value: [ | sem trava |
	b := A em: dir , '\travado.txt'.
	b gravar: 'travado'.
	sem := Semaphore new.
	[PS new limite: 15; rodar: '$f = [IO.File]::Open(''' , b caminho , ''', ''Open'', ''ReadWrite'', ''None''); Start-Sleep -Seconds 6; $f.Close()'. sem signal] fork.
	(Delay forSeconds: 2) wait.
	trava := {[b texto. 'leu'] on: Error do: [:e | e return: e class name , ': ' , e messageText].
		[b gravar: 'novo' substituindo: true. 'gravou'] on: Error do: [:e | e return: e class name , ': ' , e messageText].
		[b acrescentar: 'mais'. 'acrescentou'] on: Error do: [:e | e return: e class name , ': ' , e messageText].
		b existe}.
	sem waitTimeoutMSecs: 20000.
	confere value: (((trava first: 3) allSatisfy: [:x | (x beginsWith: 'ImperiumErro') and: [(x includesSubstring: 'em uso' caseSensitive: true) and: [(x includesSubstring: 'não existe' caseSensitive: true) not]]]) and: [trava last and: [b texto = 'travado']])
		value: (T corta: trava printString em: 400)].
teste value: 'respostas curtas: ImperiumLista de 50 itens imprime até 5 e o resumo da árvore cabe em 900' value: [
	lista := L de: ((1 to: 50) collect: [:i | 'item número ' , i printString]).
	confere value: (lista printString size < 300 and: [(lista printString includesSubstring: '(+45)' caseSensitive: true) and: [pasta resumoArvore size <= 900]]) value: lista printString].

"---------- rodada final (25/12/2026) ----------"
teste value: 'json: lista vinda de JSON entende size, do:, collect:, select:, inject:into:, at:, first, last, isEmpty' value: [ | soma |
	j := J ler: '[{"a":1},{"a":2},{"a":3}]'.
	soma := 0.
	j do: [:x | soma := soma + (x em: 'a')].
	confere value: (j size = 3 and: [soma = 6 and: [(j collect: [:x | x em: 'a']) asArray = #(1 2 3) and: [(j select: [:x | (x em: 'a') > 1]) size = 2
		and: [(j inject: 0 into: [:s :x | s + (x em: 'a')]) = 6 and: [((j at: 1) em: 'a') = 1 and: [(j first em: 'a') = 1 and: [(j last em: 'a') = 3
		and: [(J ler: '[]') isEmpty and: [j notEmpty]]]]]]]]]) value: j printString , ' size ' , j size printString].
teste value: 'json: objeto vindo de JSON entende size, at:, keys, includesKey:; at: fora dá ImperiumErro' value: [
	j := J ler: '{"x":1,"y":[5,6]}'.
	r := [(J ler: '[1]') at: 0. 'aceitou'] on: E do: [:e | e return: e messageText].
	confere value: (j size = 2 and: [(j at: 'x') = 1 and: [(j at: 'y') size = 2 and: [j keys size = 2 and: [(j includesKey: 'y') and: [(r includesSubstring: 'fora da lista' caseSensitive: true)]]]]]) value: r].
teste value: 'arquivo: data com fração de segundo (GetFileAttributesExW) e mesma hora local do Cuis' value: [ | a1 a2 d1 d2 dif |
	a1 := A em: dir , '\data1.txt'. a1 gravar: 'um'.
	(Delay forMilliseconds: 150) wait.
	a2 := A em: dir , '\data2.txt'. a2 gravar: 'dois'.
	d1 := a1 data. d2 := a2 data.
	dif := (d2 - d1) totalNanoSeconds.
	confere value: ((dif between: 100000000 and: 3000000000) and: [((d1 - a1 entrada modificationTime) totalNanoSeconds between: 0 and: 999999999) and: [(T data: d1) = (T data: a1 entrada modificationTime) or: [d1 second = 59]]])
		value: 'diferença ' , (dif // 1000000) printString , ' ms; ' , d1 printString , ' × ' , a1 entrada modificationTime printString].

anota value: 'OK ' , nOk printString , ' / FALHA ' , nFalha printString.
Smalltalk quitPrimitive: 0
