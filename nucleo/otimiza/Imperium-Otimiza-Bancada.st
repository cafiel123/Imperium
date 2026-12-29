'Imperium-Otimiza-Bancada.st (agente B, 25/12/2026): bancada reexecutável que compara a forma anterior (comando solto no Bash ou no PowerShell, ferramenta Read/Grep/Glob simulada pelo equivalente, script Python) com o Imperium (uma chamada ao /eval ou ao /diga), com o mesmo resultado conferido. Fica fora da imagem final: o bancada.st carrega este arquivo.'!

Object subclass: #ImperiumTarefaBancada
	instanceVariableNames: 'id familia descricao anteriores imperium rota chave unica repeticoes medidas basico antes semSh basicoChave maximo'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Otimiza-Bancada'!

!ImperiumTarefaBancada commentStamp: 'imperium 12/25/2026' prior: 0!
Uma tarefa da bancada: as chamadas da forma anterior ({ferramenta. comando}...), o código do Imperium, a rota (#eval ou #diga) e a chave de conferência (bloco texto -> valor comparável). {N} no texto vira um número único a cada execução (para gravações).!

!ImperiumTarefaBancada methodsFor: 'acesso'!
id: i familia: f descricao: d anteriores: a imperium: c chave: k
	id := i. familia := f. descricao := d. anteriores := a. imperium := c. chave := k.
	rota := #eval. unica := false. repeticoes := nil.
	medidas := Dictionary new! !

!ImperiumTarefaBancada methodsFor: 'acesso'!
id
	^id! !

!ImperiumTarefaBancada methodsFor: 'acesso'!
familia
	^familia! !

!ImperiumTarefaBancada methodsFor: 'acesso'!
descricao
	^descricao! !

!ImperiumTarefaBancada methodsFor: 'acesso'!
anteriores
	^anteriores! !

!ImperiumTarefaBancada methodsFor: 'acesso'!
imperium
	^imperium! !

!ImperiumTarefaBancada methodsFor: 'acesso'!
rota
	^rota! !

!ImperiumTarefaBancada methodsFor: 'acesso'!
rota: r
	rota := r! !

!ImperiumTarefaBancada methodsFor: 'acesso'!
chave
	^chave! !

!ImperiumTarefaBancada methodsFor: 'acesso'!
unica
	^unica! !

!ImperiumTarefaBancada methodsFor: 'acesso'!
unica: b
	unica := b! !

!ImperiumTarefaBancada methodsFor: 'acesso'!
repeticoes
	^repeticoes! !

!ImperiumTarefaBancada methodsFor: 'acesso'!
repeticoes: n
	repeticoes := n! !

!ImperiumTarefaBancada methodsFor: 'acesso'!
medidas
	^medidas! !

!ImperiumTarefaBancada methodsFor: 'acesso'!
basico
	^basico! !

!ImperiumTarefaBancada methodsFor: 'acesso'!
basico: codigo
	"o mesmo pedido com os objetos Imperium* sem o pacote de otimização (antes × depois)"
	basico := codigo! !

!ImperiumTarefaBancada methodsFor: 'acesso'!
antes
	^antes! !

!ImperiumTarefaBancada methodsFor: 'acesso'!
antes: codigo
	"código mandado ao /eval antes de cada repetição (preparo, fora da medida)"
	antes := codigo! !

!ImperiumTarefaBancada methodsFor: 'acesso'!
semSh
	^semSh ifNil: [false]! !

!ImperiumTarefaBancada methodsFor: 'acesso'!
semSh: b
	semSh := b! !

!ImperiumTarefaBancada methodsFor: 'acesso'!
chaveAnterior
	^(chave isKindOf: Array) ifTrue: [chave first] ifFalse: [chave]! !

!ImperiumTarefaBancada methodsFor: 'acesso'!
chaveImperium
	^(chave isKindOf: Array) ifTrue: [chave second] ifFalse: [chave]! !

!ImperiumTarefaBancada methodsFor: 'printing'!
printOn: s
	s nextPutAll: id; nextPutAll: ' '; nextPutAll: descricao! !

Object subclass: #ImperiumBancada
	instanceVariableNames: 'tarefas porta arquivoToken impSh repeticoes pastaSaida contador latenciaModelo envelope log descricaoBash imagem'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Otimiza-Bancada'!

!ImperiumBancada commentStamp: 'imperium 12/25/2026' prior: 0!
Roda as tarefas, mede (caracteres do pedido e da resposta, tokens estimados por ImperiumMedida, chamadas, mediana de 5 do tempo de relógio) e confere se o resultado bate. Imperium por duas vias: HTTP direto ao /eval (o que a ferramenta MCP faz) e imperium.sh pelo Git Bash (o que a ferramenta Bash faria).!

!ImperiumBancada class methodsFor: 'criação'!
new
	^super new iniciar! !

!ImperiumBancada methodsFor: 'iniciar'!
iniciar
	tarefas := OrderedCollection new.
	repeticoes := 5.
	contador := 0.
	latenciaModelo := 3381.
	descricaoBash := 'Conta os arquivos .st da pasta de pacotes'! !

!ImperiumBancada methodsFor: 'config'!
porta: p
	porta := p! !

!ImperiumBancada methodsFor: 'config'!
arquivoToken: a
	arquivoToken := a! !

!ImperiumBancada methodsFor: 'config'!
impSh: c
	impSh := c! !

!ImperiumBancada methodsFor: 'config'!
repeticoes: n
	repeticoes := n! !

!ImperiumBancada methodsFor: 'config'!
pastaSaida: p
	pastaSaida := p! !

!ImperiumBancada methodsFor: 'config'!
latenciaModelo: ms
	latenciaModelo := ms! !

!ImperiumBancada methodsFor: 'config'!
log: umArquivo
	log := umArquivo! !

!ImperiumBancada methodsFor: 'config'!
tarefas
	^tarefas! !

!ImperiumBancada methodsFor: 'tarefas'!
tarefa: i familia: f descricao: d anteriores: a imperium: c chave: k
	^tarefas add: (ImperiumTarefaBancada new id: i familia: f descricao: d anteriores: a imperium: c chave: k)! !

!ImperiumBancada methodsFor: 'rodar'!
anota: t
	log ifNotNil: [log asFileEntry appendStreamDo: [:s | s nextPutAll: t; nextPut: Character lf]]! !

!ImperiumBancada methodsFor: 'rodar'!
troca: texto
	| n |
	(texto includesSubString: '{N}') ifFalse: [^texto].
	contador := contador + 1.
	n := (Time millisecondClockValue \\ 100000000) printString , '_' , contador printString.
	^texto copyReplaceAll: '{N}' with: n! !

!ImperiumBancada methodsFor: 'rodar'!
token
	^(ImperiumArquivo em: arquivoToken) texto withBlanksTrimmed! !

!ImperiumBancada methodsFor: 'rodar'!
pedidoJsonAnterior: par
	"o que a IA escreve na chamada: {""command"": ..., ""description"": ...} no Bash/PowerShell; {""file_path"": ...} no Read; {""pattern"": ...} no Grep/Glob"
	| f c |
	f := par first. c := par second.
	f = #read ifTrue: [^ImperiumJson escrever: (OrderedDictionary new at: 'file_path' put: (par at: 3); at: 'offset' put: (par at: 4) asNumber; at: 'limit' put: (par at: 5) asNumber - (par at: 4) asNumber + 1; yourself)].
	f = #grep ifTrue: [^ImperiumJson escrever: (OrderedDictionary new at: 'pattern' put: (par at: 3); at: 'path' put: (par at: 4); at: 'glob' put: (par at: 5); at: 'output_mode' put: 'content'; yourself)].
	f = #glob ifTrue: [^ImperiumJson escrever: (OrderedDictionary new at: 'pattern' put: (par at: 3); at: 'path' put: (par at: 4); yourself)].
	f = #write ifTrue: [^ImperiumJson escrever: (OrderedDictionary new at: 'file_path' put: (par at: 3); at: 'content' put: ((par at: 4) copyReplaceAll: '\n' with: (String with: Character lf)); yourself)].
	^ImperiumJson escrever: (OrderedDictionary new at: 'command' put: c; at: 'description' put: descricaoBash; yourself)! !

!ImperiumBancada methodsFor: 'rodar'!
rodaAnterior: par
	"saída que entraria no contexto (corte de 30.000 caracteres, como a ferramenta Bash)"
	| f c r t |
	f := par first. c := self troca: par second.
	(f = #powershell)
		ifTrue: [r := (ImperiumPowerShell new limite: 120; yourself) rodar: c]
		ifFalse: [r := (ImperiumBash new limite: 120; yourself) rodar: c].
	t := r saida , r erro.
	f = #read ifTrue: [t := self formatoRead: r saida desde: (par at: 4) asNumber].
	f = #write ifTrue: [t := 'File created successfully at: ' , (par at: 3) , ' ' , r saida withBlanksTrimmed].
	t size > 30000 ifTrue: [t := t copyFrom: 1 to: 30000].
	^t! !

!ImperiumBancada methodsFor: 'rodar'!
formatoRead: texto desde: i
	"formato da ferramenta Read (cat -n): número alinhado em 6 e tabulação"
	| ws |
	ws := WriteStream on: String new.
	texto lines withIndexDo: [:l :k | | n |
		n := (i + k - 1) printString.
		ws nextPutAll: (String new: (6 - n size max: 0) withAll: $ ); nextPutAll: n; nextPut: Character tab; nextPutAll: l; nextPut: Character lf].
	^ws contents! !

!ImperiumBancada methodsFor: 'rodar'!
rodaImperiumHttp: codigo rota: r
	^self rodaImperiumHttp: codigo rota: r max: nil! !

!ImperiumBancada methodsFor: 'rodar'!
rodaImperiumHttp: codigo rota: r max: m
	"POST ao servidor; m = corte da resposta (X-Max; nil = padrão do servidor, 2000)"
	| resp h |
	h := ImperiumHttp new limite: 180; cabecalho: 'X-Token' valor: self token; yourself.
	m ifNotNil: [h cabecalho: 'X-Max' valor: m printString].
	resp := h post: 'http://127.0.0.1:' , porta printString , '/' , r asString corpo: codigo tipo: 'text/plain; charset=utf-8'.
	^resp texto! !

!ImperiumBancada methodsFor: 'rodar'!
rodaImperiumSh: codigo rota: r max: m
	"imperium.sh pelo Git Bash, com o código no stdin (como a ferramenta Bash faria); m = -max"
	| res op |
	op := m ifNil: [''] ifNotNil: [' -max ' , m printString].
	res := (ImperiumBash new limite: 180;
		entrada: codigo;
		ambiente: (Dictionary new at: 'CUIS_EVAL_PORT' put: porta printString; at: 'CUIS_EVAL_IMAGE' put: (imagem ifNil: ['agente_B']); at: 'CUIS_EVAL_TOKEN_FILE' put: arquivoToken; yourself);
		yourself) rodar: (r = #diga
			ifTrue: ['"' , impSh , '"' , op , ' -diga "$(cat)"']
			ifFalse: ['"' , impSh , '"' , op , ' -']).
	^res saida withBlanksTrimmed! !

!ImperiumBancada methodsFor: 'rodar'!
medir: umBloco vezes: n
	"tempos (ms) e a última saída"
	| tempos ultima |
	tempos := ImperiumEstatistica new.
	n timesRepeat: [| t0 |
		t0 := Time millisecondClockValue.
		ultima := umBloco value.
		tempos add: Time millisecondClockValue - t0].
	^{tempos. ultima}! !

!ImperiumBancada methodsFor: 'rodar'!
rodar
	tarefas do: [:t | self rodarTarefa: t].
	^self! !

!ImperiumBancada methodsFor: 'rodar'!
normaliza: texto
	"resposta do /eval sem o embrulho do printString de String"
	| t d |
	t := texto withBlanksTrimmed.
	(t size >= 2 and: [t first = $' and: [t last = $']]) ifFalse: [^t].
	d := t copyFrom: 2 to: t size - 1.
	"só é printString se as aspas de dentro vierem todas dobradas"
	((d copyReplaceAll: '''''' with: '') includes: $') ifTrue: [^t].
	^d copyReplaceAll: '''''' with: ''''! !

!ImperiumBancada methodsFor: 'rodar'!
chaveDe: bloco em: texto
	^[bloco value: texto] on: Error do: [:e | e return: 'ERRO na chave: ' , e messageText asString]! !

!ImperiumBancada methodsFor: 'rodar'!
medirComAntes: t bloco: umBloco vezes: n
	| tempos ultima |
	tempos := ImperiumEstatistica new.
	n timesRepeat: [| t0 |
		t antes ifNotNil: [:c | self rodaImperiumHttp: c rota: #eval].
		t0 := Time millisecondClockValue.
		ultima := umBloco value.
		tempos add: Time millisecondClockValue - t0].
	^{tempos. ultima}! !

!ImperiumBancada methodsFor: 'rodar'!
pedidoImperium: codigo rota: r
	"o que a IA escreve na ferramenta MCP: {""codigo"": ...} (ou {""texto"": ...} na fala)"
	^(ImperiumJson escrever: (OrderedDictionary new at: (r = #diga ifTrue: ['texto'] ifFalse: ['codigo']) put: codigo; yourself)) size! !

!ImperiumBancada methodsFor: 'rodar'!
rodarTarefa: t
	| n m ant http sh bas codigo k1 k2 k3 k4 pedidoAnt |
	n := t repeticoes ifNil: [repeticoes].
	m := t medidas.
	self anota: 'tarefa ' , t id , ' ...'.
	[ant := self medir: [t anteriores inject: '' into: [:acc :par | acc , (self rodaAnterior: par)]] vezes: n.
	 pedidoAnt := t anteriores inject: 0 into: [:acc :par | acc + (self pedidoJsonAnterior: par) size].
	 codigo := t imperium.
	 http := self medirComAntes: t bloco: [self rodaImperiumHttp: (self troca: codigo) rota: t rota max: t maximo] vezes: n.
	 t semSh ifFalse: [sh := self medirComAntes: t bloco: [self rodaImperiumSh: (self troca: codigo) rota: t rota max: t maximo] vezes: (n min: 3)].
	 t basico ifNotNil: [:cb | bas := self medirComAntes: t bloco: [self rodaImperiumHttp: (self troca: cb) rota: t rota max: t maximo] vezes: n].
	 k1 := self chaveDe: t chaveAnterior em: ant second.
	 k2 := self chaveDe: t chaveImperium em: (self normaliza: http second).
	 k3 := sh ifNil: [k2] ifNotNil: [self chaveDe: t chaveImperium em: (self normaliza: sh second)].
	 k4 := bas ifNil: [k2] ifNotNil: [self chaveDe: (t basicoChave ifNil: [t chaveImperium]) em: (self normaliza: bas second)].
	 m at: 'anterior_chamadas' put: t anteriores size;
		at: 'anterior_pedido' put: pedidoAnt;
		at: 'anterior_resposta' put: ant second size;
		at: 'anterior_ms' put: ant first mediana;
		at: 'imperium_chamadas' put: 1;
		at: 'imperium_pedido' put: (self pedidoImperium: codigo rota: t rota) + (t maximo ifNil: [0] ifNotNil: [:x | 8 + x printString size]);
		at: 'imperium_resposta' put: http second size;
		at: 'imperium_ms' put: http first mediana;
		at: 'chave_anterior' put: k1 printString;
		at: 'chave_imperium' put: k2 printString;
		at: 'bateu_http' put: k1 = k2;
		at: 'bateu_sh' put: k2 = k3;
		at: 'bateu_basico' put: k2 = k4;
		at: 'bateu' put: (k1 = k2 and: [k2 = k3 and: [k2 = k4]]);
		at: 'amostra_imperium' put: (ImperiumCorte linha: (http second copyReplaceAll: (String with: Character lf) with: ' | ') largura: 160).
	 sh ifNotNil: [m at: 'imperium_sh_ms' put: sh first mediana; at: 'imperium_sh_resposta' put: sh second size].
	 bas ifNotNil: [m at: 'basico_chamadas' put: 1; at: 'basico_pedido' put: (self pedidoImperium: t basico rota: t rota);
		at: 'basico_resposta' put: bas second size; at: 'basico_ms' put: bas first mediana]]
		on: Error do: [:e | m at: 'erro' put: e class name , ': ' , e messageText asString. m at: 'bateu' put: false].
	self anota: '  ' , (m at: 'bateu') printString , ' ' , (m at: 'erro' ifAbsent: ['']) , ' ' , (m at: 'chave_anterior' ifAbsent: ['']) , ' × ' , (m at: 'chave_imperium' ifAbsent: [''])! !

!ImperiumBancada methodsFor: 'resultado'!
tokensDe: t lado: lado
	| m |
	m := t medidas.
	^ImperiumMedida tokensPedido: (m at: lado , '_pedido' ifAbsent: [0]) resposta: (m at: lado , '_resposta' ifAbsent: [0]) chamadas: (m at: lado , '_chamadas' ifAbsent: [1])! !

!ImperiumBancada methodsFor: 'resultado'!
tempoTotal: t lado: lado
	"tempo de relógio + chamadas × latência mediana do modelo entre um resultado e a próxima mensagem (linha de base)"
	| m |
	m := t medidas.
	^(m at: lado , '_ms' ifAbsent: [0]) + ((m at: lado , '_chamadas' ifAbsent: [1]) * latenciaModelo)! !

!ImperiumBancada methodsFor: 'resultado'!
ganho: antes depois: depois
	antes = 0 ifTrue: [^0].
	^((antes - depois) * 100 / antes) rounded! !

!ImperiumBancada methodsFor: 'resultado'!
comoJson
	^(tarefas collect: [:t | | d |
		d := OrderedDictionary new.
		d at: 'id' put: t id; at: 'familia' put: t familia; at: 'descricao' put: t descricao; at: 'rota' put: t rota asString.
		t medidas keysAndValuesDo: [:k :v | d at: k put: v].
		d at: 'anterior_tokens' put: (self tokensDe: t lado: 'anterior');
			at: 'imperium_tokens' put: (self tokensDe: t lado: 'imperium');
			at: 'anterior_total_ms' put: (self tempoTotal: t lado: 'anterior');
			at: 'imperium_total_ms' put: (self tempoTotal: t lado: 'imperium').
		d]) asArray! !

!ImperiumBancada methodsFor: 'resultado'!
tabela
	"tabela em markdown, tarefa a tarefa"
	| ws ok |
	ws := WriteStream on: String new.
	ok := 0.
	ws nextPutAll: '| # | Tarefa | Família | Tokens ant. | Tokens Imperium. | Ganho tokens | Chamadas ant. → Imperium. | ms ant. | ms Imperium. (HTTP) | ms imperium.sh | Tempo total ant. → Imperium. (s) | Bateu |'; nextPut: Character lf.
	ws nextPutAll: '|---|---|---|---|---|---|---|---|---|---|---|---|'; nextPut: Character lf.
	tarefas do: [:t | | m ta ti |
		m := t medidas.
		ta := self tokensDe: t lado: 'anterior'. ti := self tokensDe: t lado: 'imperium'.
		(m at: 'bateu' ifAbsent: [false]) ifTrue: [ok := ok + 1].
		ws nextPutAll: '| '; nextPutAll: t id; nextPutAll: ' | '; nextPutAll: t descricao; nextPutAll: ' | '; nextPutAll: t familia;
			nextPutAll: ' | '; print: ta; nextPutAll: ' | '; print: ti; nextPutAll: ' | '; print: (self ganho: ta depois: ti); nextPutAll: ' % | ';
			print: (m at: 'anterior_chamadas' ifAbsent: [0]); nextPutAll: ' → '; print: (m at: 'imperium_chamadas' ifAbsent: [0]);
			nextPutAll: ' | '; print: (m at: 'anterior_ms' ifAbsent: [0]); nextPutAll: ' | '; print: (m at: 'imperium_ms' ifAbsent: [0]);
			nextPutAll: ' | '; print: (m at: 'imperium_sh_ms' ifAbsent: [0]);
			nextPutAll: ' | '; nextPutAll: (self class segundos: (self tempoTotal: t lado: 'anterior'));
			nextPutAll: ' → '; nextPutAll: (self class segundos: (self tempoTotal: t lado: 'imperium'));
			nextPutAll: ' | '; nextPutAll: ((m at: 'bateu' ifAbsent: [false]) ifTrue: ['sim'] ifFalse: ['NÃO ' , (m at: 'erro' ifAbsent: [''])]); nextPutAll: ' |'; nextPut: Character lf].
	ws nextPut: Character lf; nextPutAll: 'Bateram: '; print: ok; nextPutAll: ' de '; print: tarefas size; nextPut: Character lf.
	^ws contents! !

!ImperiumBancada class methodsFor: 'chaves'!
numero: texto
	"primeiro número inteiro do texto (ignora o ponto de milhar)"
	| ws achou |
	ws := WriteStream on: String new.
	achou := false.
	texto do: [:c |
		c isDigit
			ifTrue: [ws nextPut: c. achou := true]
			ifFalse: [(achou and: [c ~= $.]) ifTrue: [^ws contents asNumber]]].
	^achou ifTrue: [ws contents asNumber] ifFalse: [nil]! !

!ImperiumBancada class methodsFor: 'chaves'!
numeros: texto
	"todos os inteiros do texto, na ordem"
	| r ws |
	r := OrderedCollection new.
	ws := WriteStream on: String new.
	(texto , ' ') do: [:c |
		c isDigit
			ifTrue: [ws nextPut: c]
			ifFalse: [ws contents isEmpty ifFalse: [r add: ws contents asNumber. ws := WriteStream on: String new]]].
	^r asArray! !

!ImperiumBancada class methodsFor: 'chaves'!
palavras: texto terminadasEm: sufixo
	"conjunto ordenado das palavras (nome de arquivo sem a pasta) que terminam no sufixo"
	| r |
	r := Set new.
	(texto subStrings: ' |	,;:''"()[]{}' , (String with: Character lf with: Character cr)) do: [:p | | q |
		q := (p subStrings: '\/') ifEmpty: [p] ifNotEmpty: [:l | l last].
		(q asLowercase endsWith: sufixo) ifTrue: [r add: q]].
	^r asArray sort! !

!ImperiumBancada class methodsFor: 'chaves'!
linhasLimpas: texto
	"linhas sem espaços nas pontas, sem as vazias"
	^((texto lines collect: [:l | l withBlanksTrimmed]) reject: [:l | l isEmpty]) asArray! !

!ImperiumTarefaBancada methodsFor: 'acesso'!
basicoChave
	^basicoChave! !

!ImperiumTarefaBancada methodsFor: 'acesso'!
basicoChave: bloco
	basicoChave := bloco! !

!ImperiumBancada class methodsFor: 'chaves'!
semRodape: texto
	"tira as linhas de rodapé: '(n linha(s))' do pg.py e '[limite ...]' do Imperium"
	^ImperiumTexto junta: ((texto lines collect: [:l | l withBlanksTrimmed]) reject: [:l | l notEmpty and: [l first = $( or: [l first = $[]]])! !

!ImperiumBancada class methodsFor: 'chaves'!
extrator: nome
	"bloco texto -> valor comparável, pelo nome usado no tarefas.txt"
	| n |
	n := nome withBlanksTrimmed.
	n = 'numero' ifTrue: [^[:t | self numero: t]].
	n = 'numeros' ifTrue: [^[:t | self numeros: t]].
	n = 'numeroSemRodape' ifTrue: [^[:t | self numero: (self semRodape: t)]].
	n = 'numerosSemRodape' ifTrue: [^[:t | self numeros: (self semRodape: t)]].
	n = 'ultimoNumero' ifTrue: [^[:t | (self numeros: t) last]].
	n = 'linhas' ifTrue: [^[:t | self linhasLimpas: t]].
	n = 'contagem' ifTrue: [^[:t | (self linhasLimpas: t) size]].
	n = 'linhasRead' ifTrue: [^[:t | self linhasLimpas: (ImperiumTexto junta: (t lines collect: [:l | (l includes: Character tab) ifTrue: [l copyAfter: Character tab] ifFalse: [l]]))]].
	n = 'linhasNum' ifTrue: [^[:t | self linhasLimpas: (ImperiumTexto junta: (t lines collect: [:l | | p | p := l copyUpTo: $:. ((p notEmpty and: [p allSatisfy: [:c | c isDigit]]) and: [p size < l size]) ifTrue: [l copyFrom: p size + 2 to: l size] ifFalse: [l]]))]].
	n = 'numerosAntesDoDoisPontos' ifTrue: [^[:t | ((self linhasLimpas: t) collect: [:l | self numero: (l copyUpTo: $:)]) asArray]].
	n = 'numerosAposDoisPontos' ifTrue: [^[:t | self numeros: (t copyAfter: $:)]].
	n = 'tokens' ifTrue: [^[:t | self tokens: t]].
	n = 'primeiraPalavra' ifTrue: [^[:t | self primeirasPalavras: t]].
	n = 'valoresDecimais' ifTrue: [^[:t | self decimais: (self semRodape: t)]].
	n = 'pares' ifTrue: [^[:t | self pares: t]].
	n = 'loteNumeros' ifTrue: [^[:t | self numeros: (ImperiumTexto junta: (t lines collect: [:l | self semPrefixoDeLote: l]))]].
	n = 'nomesDeArquivo' ifTrue: [^[:t | self nomesDeArquivo: t]].
	n = 'nomesLinha' ifTrue: [^[:t | self nomesLinha: t]].
	n = 'chavesTopo' ifTrue: [^[:t | self chavesTopo: t]].
	n = 'pares2' ifTrue: [^[:t | self pares2: t]].
	n = 'ultimas20' ifTrue: [^[:t | | l | l := (self linhasLimpas: t) collect: [:x | (self semPrefixoDeLote: x) withBlanksTrimmed]. l copyFrom: (l size - 19 max: 1) to: l size]].
	n = 'ultimas20Read' ifTrue: [^[:t | | l | l := (self extrator: 'linhasRead') value: t. l copyFrom: (l size - 19 max: 1) to: l size]].
	n = 'jsonRead' ifTrue: [^[:t | self chavesTopo: (self semPrefixoRead: t)]].
	(n beginsWith: 'jsonTamRead:') ifTrue: [^[:t | ((ImperiumJson ler: (self semPrefixoRead: t)) em: (n copyFrom: 13 to: n size)) tamanho]].
	n = 'somaLinhasEm' ifTrue: [^[:t | self somaLinhasEm: t]].
	(n beginsWith: 'jsonTam:') ifTrue: [^[:t | ((ImperiumJson ler: t) em: (n copyFrom: 9 to: n size)) tamanho]].
	(n beginsWith: 'contaSufixo:') ifTrue: [^[:t | ((self linhasLimpas: t) select: [:l | l asLowercase endsWith: (n copyFrom: 13 to: n size)]) size]].
	(n beginsWith: 'palavras') ifTrue: [^[:t | self palavras: t terminadasEm: (n copyFrom: 9 to: n size)]].
	(n beginsWith: 'contem:') ifTrue: [^[:t | ((n copyFrom: 8 to: n size) subStrings: ';') collect: [:x | t includesSubString: x]]].
	^self error: 'extrator desconhecido: ' , n! !

!ImperiumBancada class methodsFor: 'chaves'!
tokens: texto
	"sequências de letras, dígitos e _"
	| r ws |
	r := OrderedCollection new.
	ws := WriteStream on: String new.
	(texto , ' ') do: [:c |
		(c isLetter or: [c isDigit or: [c = $_]])
			ifTrue: [ws nextPut: c]
			ifFalse: [ws contents isEmpty ifFalse: [r add: ws contents. ws := WriteStream on: String new]]].
	^r asArray! !

!ImperiumBancada class methodsFor: 'chaves'!
primeirasPalavras: texto
	"primeira palavra de cada linha, sem separadores de tabela e rodapés"
	| r |
	r := Set new.
	(self linhasLimpas: texto) do: [:l | | p |
		p := (l subStrings: ' |	') ifEmpty: [nil] ifNotEmpty: [:x | x first].
		(p notNil and: [(p allSatisfy: [:c | c = $- or: [c = $+]]) not and: [p first ~= $( and: [p first ~= $[]]]) ifTrue: [r add: p]].
	^r asArray sort! !

!ImperiumBancada class methodsFor: 'chaves'!
decimais: texto
	"valores com parte fracionária, em qualquer dos dois formatos (1.234,56 do pg.py e 1234.56 do Imperium), como frações exatas, na ordem"
	| r ws fecha |
	r := OrderedCollection new.
	ws := WriteStream on: String new.
	fecha := [| s v |
		s := ws contents.
		ws := WriteStream on: String new.
		[s notEmpty and: [s last isDigit not]] whileTrue: [s := s allButLast].
		(s includes: $,)
			ifTrue: [s := (s copyWithout: $.) copyReplaceAll: ',' with: '.']
			ifFalse: [(s occurrencesOf: $.) > 1 ifTrue: [s := '']].
		(s includes: $.) ifTrue: [| i |
			i := s indexOf: $..
			v := ((s copyFrom: 1 to: i - 1) , (s copyFrom: i + 1 to: s size)) asNumber / (10 raisedTo: s size - i).
			v isInteger ifFalse: [r add: v]]].
	(texto , ' ') do: [:c |
		(c isDigit or: [(c = $. or: [c = $,]) and: [ws contents notEmpty]])
			ifTrue: [ws nextPut: c]
			ifFalse: [ws contents isEmpty ifFalse: [fecha value]]].
	^r asArray! !

!ImperiumBancada class methodsFor: 'chaves'!
pares: texto
	"linhas de duas palavras em que a primeira é uma letra só (grupo e valor), como 'A=123'"
	^((self linhasLimpas: texto) collect: [:l | | p | p := l subStrings: ' 	|'. (p size = 2 and: [p first size = 1]) ifTrue: [p first , '=' , p second] ifFalse: [nil]]) reject: [:x | x isNil]! !


!ImperiumBancada methodsFor: 'tarefas'!
lerTarefas: caminho marcadores: dic
	"lê o tarefas.txt (formato no cabeçalho dele) e troca os marcadores {X} pelo valor"
	| atual chaveAtual troca linhas fecha |
	troca := [:s | | r | r := s. dic keysAndValuesDo: [:k :v | r := r copyReplaceAll: '{' , k , '}' with: v]. r].
	linhas := (ImperiumArquivo em: caminho) linhas.
	atual := nil.
	fecha := [atual ifNotNil: [:a | self fechaTarefa: a troca: troca]].
	linhas do: [:l0 | | l |
		l := l0.
		(l beginsWith: '#') ifFalse: [
		(l beginsWith: '== ')
			ifTrue: [| partes |
				fecha value.
				partes := ((l copyFrom: 4 to: l size) subStrings: '|') collect: [:x | x withBlanksTrimmed].
				atual := Dictionary new.
				atual at: 'id' put: partes first; at: 'familia' put: (partes at: 2); at: 'descricao' put: (partes at: 3); at: 'ant' put: OrderedCollection new.
				chaveAtual := nil]
			ifFalse: [atual ifNotNil: [:a |
				(l beginsWith: 'ant ')
					ifTrue: [| i | i := l indexOf: $:. (a at: 'ant') add: {(l copyFrom: 5 to: i - 1) withBlanksTrimmed asSymbol. (l copyFrom: i + 1 to: l size) withBlanksTrimmed}. chaveAtual := #ant]
					ifFalse: [| i k |
						i := l indexOf: $:.
						k := i > 0 ifTrue: [l copyFrom: 1 to: i - 1] ifFalse: [''].
						(#('imperium' 'bas' 'chave' 'antes' 'opcoes') includes: k)
							ifTrue: [a at: k put: (l copyFrom: i + 1 to: l size) withBlanksTrimmed. chaveAtual := k]
							ifFalse: [(chaveAtual = #ant and: [l notEmpty]) ifTrue: [| ult | ult := (a at: 'ant') last. (a at: 'ant') at: (a at: 'ant') size put: {ult first. ult second , (String with: Character lf) , l}].
								(chaveAtual notNil and: [chaveAtual ~= #ant and: [l notEmpty]]) ifTrue: [
								a at: chaveAtual put: (a at: chaveAtual) , (String with: Character lf) , l]]]]]]].
	fecha value.
	^tarefas! !

!ImperiumBancada methodsFor: 'tarefas'!
fechaTarefa: a troca: troca
	| t ants chaves op |
	ants := (a at: 'ant') collect: [:par | | f partes |
		f := par first.
		partes := ((par second) subStrings: '|') .
		partes := (par second includesSubString: '||')
			ifTrue: [(self partesDe: par second) collect: [:x | troca value: x]]
			ifFalse: [{troca value: par second}].
		({f} , partes) asArray].
	chaves := ((a at: 'chave') subStrings: '/') collect: [:x | self class extrator: x].
	t := self tarefa: (a at: 'id') familia: (a at: 'familia') descricao: (a at: 'descricao')
		anteriores: ants asArray imperium: (troca value: (a at: 'imperium'))
		chave: (chaves size = 1 ifTrue: [chaves first] ifFalse: [chaves asArray]).
	(a at: 'bas' ifAbsent: [nil]) ifNotNil: [:b | t basico: (troca value: b)].
	(a at: 'antes' ifAbsent: [nil]) ifNotNil: [:b | t antes: (troca value: b)].
	op := (a at: 'opcoes' ifAbsent: ['']) substrings.
	op do: [:o |
		o = 'diga' ifTrue: [t rota: #diga].
		o = 'semSh' ifTrue: [t semSh: true].
		(o beginsWith: 'rep=') ifTrue: [t repeticoes: (o copyFrom: 5 to: o size) asNumber].
		(o beginsWith: 'max=') ifTrue: [t maximo: (o copyFrom: 5 to: o size) asNumber].
		(o beginsWith: 'basicoChave=') ifTrue: [t basicoChave: (self class extrator: (o copyFrom: 13 to: o size))]].
	^t! !

!ImperiumBancada methodsFor: 'tarefas'!
partesDe: texto
	"divide por ' || '"
	| r resto i |
	r := OrderedCollection new.
	resto := texto.
	[(i := resto findString: '||') > 0] whileTrue: [
		r add: (resto copyFrom: 1 to: i - 1) withBlanksTrimmed.
		resto := resto copyFrom: i + 2 to: resto size].
	r add: resto withBlanksTrimmed.
	^r asArray! !

!ImperiumBancada class methodsFor: 'chaves'!
segundos: ms
	"ms -> '3,4' (segundos com uma casa, vírgula decimal)"
	| d |
	d := (ms / 100) rounded.
	^(d // 10) printString , ',' , (d \\ 10) printString! !

!ImperiumBancada class methodsFor: 'resumo'!
mapaDeFamilias
	"família da linha de base -> família das tarefas da bancada que a representam (nil = fora da fase 1)"
	^Dictionary new
		at: 'listar e achar arquivos' put: 'listar e achar arquivos';
		at: 'achar texto' put: 'achar texto';
		at: 'ler trecho' put: 'ler trecho';
		at: 'gravar e editar' put: 'gravar e editar';
		at: 'Python: arquivos' put: 'Python: arquivos';
		at: 'Python: JSON' put: 'Python: JSON';
		at: 'Python: código na hora (outros)' put: 'Python: código na hora (outros)';
		at: 'SQL' put: 'SQL';
		at: 'Python: SQL' put: 'SQL';
		at: 'HTTP' put: 'HTTP';
		at: 'processo (outros comandos)' put: 'processo (outros comandos)';
		at: 'processo (sistema)' put: 'processo (outros comandos)';
		at: 'processo (git)' put: 'processo (outros comandos)';
		yourself! !

!ImperiumBancada class methodsFor: 'resumo'!
resumo: resultado linhaDeBase: base
	"markdown: ganho ponderado pela frequência real (chamadas por família na linha de base)"
	| tarefas fams mapa ws totA totI chA chI tA tI cob semCob lat tokA tokI realA realI eA eI |
	tarefas := resultado at: 'tarefas'.
	lat := resultado at: 'latencia_modelo_ms'.
	fams := base at: 'familias'.
	mapa := self mapaDeFamilias.
	ws := WriteStream on: String new.
	ws nextPutAll: '| Família da linha de base | Chamadas em 2 semanas | Tarefas da bancada | Tokens por chamada ant. → Imperium. | Chamadas por tarefa ant. → Imperium. | Tempo total por tarefa ant. → Imperium. (s) |'; nextPut: Character lf.
	ws nextPutAll: '|---|---|---|---|---|---|'; nextPut: Character lf.
	totA := 0. totI := 0. chA := 0. chI := 0. tA := 0. tI := 0. cob := 0. semCob := 0. realA := 0. realI := 0. eA := 0. eI := 0.
	fams keysAndValuesDo: [:nome :e | | n alvo ts |
		n := e at: 'chamadas'.
		alvo := mapa at: nome ifAbsent: [nil].
		ts := alvo ifNil: [#()] ifNotNil: [tarefas select: [:t | (t at: 'familia') = alvo and: [(t at: 'bateu' ifAbsent: [false]) == true]]].
		ts isEmpty
			ifTrue: [semCob := semCob + n]
			ifFalse: [| ma mi ca ci xa xi k |
				k := ts size.
				ma := (ts inject: 0 into: [:a :t | a + (t at: 'anterior_tokens')]) / k.
				mi := (ts inject: 0 into: [:a :t | a + (t at: 'imperium_tokens')]) / k.
				ca := (ts inject: 0 into: [:a :t | a + (t at: 'anterior_chamadas')]) / k.
				ci := (ts inject: 0 into: [:a :t | a + (t at: 'imperium_chamadas')]) / k.
				xa := (ts inject: 0 into: [:a :t | a + (t at: 'anterior_total_ms')]) / k.
				xi := (ts inject: 0 into: [:a :t | a + (t at: 'imperium_total_ms')]) / k.
				cob := cob + n.
				totA := totA + (n * ma). totI := totI + (n * mi).
				chA := chA + (n * ca). chI := chI + (n * ci).
				tA := tA + (n * xa). tI := tI + (n * xi).
				eA := eA + (n * ((ts inject: 0 into: [:a :t | a + (t at: 'anterior_ms')]) / k)). eI := eI + (n * ((ts inject: 0 into: [:a :t | a + (t at: 'imperium_ms')]) / k)).
				"tokens reais da família (entrada + saída da linha de base) × razão Imperium/anterior medida na bancada"
				realA := realA + ((((e at: 'entrada') at: 'soma') + ((e at: 'saida') at: 'soma')) / 7 * 2) + (n * 30).
				realI := realI + (((((e at: 'entrada') at: 'soma') + ((e at: 'saida') at: 'soma')) / 7 * 2) + (n * 30) * (mi / ma)).
				ws nextPutAll: '| '; nextPutAll: nome; nextPutAll: ' | '; print: n; nextPutAll: ' | '; print: k;
					nextPutAll: ' | '; print: ma rounded; nextPutAll: ' → '; print: mi rounded;
					nextPutAll: ' | '; print: ca; nextPutAll: ' → '; print: ci;
					nextPutAll: ' | '; nextPutAll: (self segundos: xa); nextPutAll: ' → '; nextPutAll: (self segundos: xi); nextPutAll: ' |'; nextPut: Character lf]].
	ws nextPut: Character lf.
	ws nextPutAll: '**Ponderado pela frequência real** ('; print: cob; nextPutAll: ' chamadas cobertas pela fase 1, de '; print: cob + semCob;
		nextPutAll: ' na linha de base; '; print: semCob; nextPutAll: ' ficam para a fase 2 ou não têm equivalente):'; nextPut: Character lf; nextPut: Character lf.
	ws nextPutAll: '- tokens (pedido + resposta + envelope): '; print: totA rounded; nextPutAll: ' → '; print: totI rounded;
		nextPutAll: ' = ganho de '; print: (self new ganho: totA depois: totI); nextPutAll: ' %'; nextPut: Character lf.
	ws nextPutAll: '- chamadas de ferramenta: '; print: chA rounded; nextPutAll: ' → '; print: chI rounded;
		nextPutAll: ' = ganho de '; print: (self new ganho: chA depois: chI); nextPutAll: ' %'; nextPut: Character lf.
	ws nextPutAll: '- tempo total (relógio + latência do modelo de '; print: lat; nextPutAll: ' ms por chamada): ';
		nextPutAll: (self segundos: tA); nextPutAll: ' s → '; nextPutAll: (self segundos: tI);
		nextPutAll: ' s = ganho de '; print: (self new ganho: tA depois: tI); nextPutAll: ' %'; nextPut: Character lf.
	ws nextPutAll: '- aplicado ao volume real das famílias cobertas (caracteres de entrada + saída das 2 semanas, mesmo estimador): ';
		print: realA rounded; nextPutAll: ' → '; print: realI rounded; nextPutAll: ' tokens (ganho de '; print: (self new ganho: realA depois: realI); nextPutAll: ' %)'; nextPut: Character lf.
	ws nextPutAll: '- só o tempo de execução da ferramenta (sem a latência do modelo): '; nextPutAll: (self segundos: eA); nextPutAll: ' s → ';
		nextPutAll: (self segundos: eI); nextPutAll: ' s = ganho de '; print: (self new ganho: eA depois: eI); nextPutAll: ' %'; nextPut: Character lf.
	(base at: 'lote_teto' ifAbsent: [nil]) ifNotNil: [:lt | | em ec |
		em := lt at: 'chamadas_em_cadeias_de_2_ou_mais'. ec := lt at: 'chamadas_economizaveis_no_teto'.
		ws nextPut: Character lf; nextPutAll: '**Lote (teto, não previsão)**: '; print: em;
			nextPutAll: ' chamadas da fase 1 vieram em cadeias de 2 ou mais, sem mensagem do usuário no meio. Se todas fossem independentes, um lote por cadeia pouparia ';
			print: ec; nextPutAll: ' chamadas ('; print: (ec * 100 / (cob max: 1)) rounded; nextPutAll: ' % das cobertas) e ';
			nextPutAll: (self segundos: ec * lat); nextPutAll: ' s de latência do modelo em 2 semanas. Medido em T32 e T33: 3 → 1 e 5 → 1 chamadas.'; nextPut: Character lf].
	^ws contents! !

!ImperiumTarefaBancada methodsFor: 'acesso'!
maximo
	^maximo! !

!ImperiumTarefaBancada methodsFor: 'acesso'!
maximo: n
	maximo := n! !

!ImperiumBancada methodsFor: 'config'!
imagem: nome
	"imagem do servidor (para o imperium.sh); padrão agente_B"
	imagem := nome! !

!ImperiumBancada class methodsFor: 'chaves'!
semPrefixoDeLote: l
	"tira o 'n) ' do começo da linha do Imperium lote:, se houver"
	| i |
	i := l indexOf: $).
	(i > 1 and: [((l copyFrom: 1 to: i - 1) allSatisfy: [:c | c isDigit]) and: [i < l size and: [(l at: i + 1) = $ ]]]) ifTrue: [^l copyFrom: i + 2 to: l size].
	^l! !

!ImperiumBancada class methodsFor: 'chaves'!
nomesDeArquivo: texto
	"palavras com extensão de 2 a 5 letras ou dígitos (nome sem a pasta), ordenadas e sem repetição"
	| r |
	r := Set new.
	(texto subStrings: '	|,;:''"()[]{}' , (String with: Character lf with: Character cr)) do: [:p | | q i e |
		q := ((p subStrings: '\/') ifEmpty: [p] ifNotEmpty: [:l | l last]) withBlanksTrimmed.
		i := q lastIndexOf: $..
		e := i > 0 ifTrue: [q copyFrom: i + 1 to: q size] ifFalse: [''].
		(i > 1 and: [(e size between: 2 and: 5) and: [(e allSatisfy: [:c | c isLetter or: [c isDigit]]) and: [(e allSatisfy: [:c | c isDigit]) not]]]) ifTrue: [r add: q]].
	^r asArray sort! !

!ImperiumBancada class methodsFor: 'chaves'!
chavesTopo: texto
	"chaves de primeiro nível: do JSON, se o texto for JSON; senão as palavras do texto (resposta do Imperium), em tokens ordenados"
	| j |
	j := [ImperiumJson ler: texto] on: Error do: [:e | e return: nil].
	j ifNotNil: [^(self tokens: (j chaves asArray inject: '' into: [:a :k | a , ' ' , k])) asSet asArray sort].
	^(self tokens: texto) asSet asArray sort! !

!ImperiumBancada class methodsFor: 'chaves'!
pares2: texto
	"pares palavra=número (palavra seguida de número), sem a linha de cabeçalho 'linha 1: ...' da linguagem"
	| ls tk r |
	ls := (self linhasLimpas: texto) reject: [:l | l beginsWith: 'linha '].
	tk := self tokens: (ImperiumTexto junta: ls).
	r := OrderedCollection new.
	1 to: tk size - 1 do: [:i | (((tk at: i) allSatisfy: [:c | c isDigit]) not and: [(tk at: i + 1) allSatisfy: [:c | c isDigit]]) ifTrue: [r add: (tk at: i) , '=' , (tk at: i + 1)]].
	^r asArray sort! !

!ImperiumBancada class methodsFor: 'chaves'!
somaLinhasEm: texto
	"soma dos n de 'n linhas em k arquivos' (resposta do Imperium grep:)"
	| s |
	s := 0.
	texto lines do: [:l | | i | i := l findString: ' linhas em '. i > 0 ifTrue: [s := s + (self numero: (self semPrefixoDeLote: (l copyFrom: 1 to: i)))]].
	^s! !

!ImperiumBancada class methodsFor: 'chaves'!
semPrefixoRead: texto
	"tira o número e a tabulação do formato da ferramenta Read"
	^ImperiumTexto junta: (texto lines collect: [:l | (l includes: Character tab) ifTrue: [l copyAfter: Character tab] ifFalse: [l]])! !

!ImperiumBancada class methodsFor: 'chaves'!
nomesLinha: texto
	"nome de arquivo de cada linha, sem data, hora, tamanho e unidade no começo (nomes com espaço inteiros), sem a pasta"
	| r |
	r := Set new.
	(self linhasLimpas: texto) do: [:l0 | | tk l nome |
		l := self semPrefixoDeLote: l0.
		tk := (l subStrings: ' ') asOrderedCollection.
		[tk notEmpty and: [(tk first allSatisfy: [:c | c isDigit or: ['/:.,' includes: c]]) or: [#('B' 'KB' 'MB' 'GB') includes: tk first]]] whileTrue: [tk removeFirst].
		nome := tk inject: '' into: [:a :x | a isEmpty ifTrue: [x] ifFalse: [a , ' ' , x]].
		nome := (nome subStrings: '\/') ifEmpty: [nome] ifNotEmpty: [:p | p last].
		(nome includes: $.) ifTrue: [r add: nome]].
	^r asArray sort! !

!ImperiumBancada class methodsFor: 'resumo'!
mapaGeral
	"mapaDeFamilias + as famílias da fase 2 (COM e PDF); navegador fica fora (a bancada só mediu HTML local, não portal)"
	^self mapaDeFamilias
		at: 'Python: programas (COM, CAD, Revit)' put: 'Python: programas (COM, CAD, Revit)';
		at: 'Python: PDF e Word' put: 'Python: PDF e Word';
		yourself! !

!ImperiumBancada class methodsFor: 'resumo'!
resumoGeral: tarefas latencia: lat linhaDeBase: base
	"por chamada da forma anterior (assim o lote medido nas tarefas reais entra no ganho), ponderado pelas chamadas de cada família na linha de base"
	| fams mapa ws a i ca ci ta ti ea ei realA realI cob tot |
	fams := base at: 'familias'.
	mapa := self mapaGeral.
	ws := WriteStream on: String new.
	ws nextPutAll: '| Família da linha de base | Chamadas em 2 semanas | Tarefas medidas | Tokens por chamada ant. → Imperium. | Chamadas Imperium. ÷ ant. | Tempo total por chamada ant. → Imperium. (s) |'; nextPut: Character lf.
	ws nextPutAll: '|---|---|---|---|---|---|'; nextPut: Character lf.
	a := 0. i := 0. ca := 0. ci := 0. ta := 0. ti := 0. ea := 0. ei := 0. realA := 0. realI := 0. cob := 0. tot := 0.
	fams keysAndValuesDo: [:nome :e | | n alvo ts sa si sca sci sta sti sea sei |
		n := e at: 'chamadas'. tot := tot + n.
		alvo := mapa at: nome ifAbsent: [nil].
		ts := alvo ifNil: [#()] ifNotNil: [tarefas select: [:t | (t at: 'familia') = alvo and: [(t at: 'bateu' ifAbsent: [false]) == true]]].
		ts isEmpty ifFalse: [| soma |
			soma := [:k | ts inject: 0 into: [:x :t | x + (t at: k)]].
			sca := soma value: 'anterior_chamadas'. sci := soma value: 'imperium_chamadas'.
			sa := (soma value: 'anterior_tokens') / sca. si := (soma value: 'imperium_tokens') / sca.
			sta := (soma value: 'anterior_total_ms') / sca. sti := (soma value: 'imperium_total_ms') / sca.
			sea := (soma value: 'anterior_ms') / sca. sei := (soma value: 'imperium_ms') / sca.
			cob := cob + n.
			a := a + (n * sa). i := i + (n * si). ca := ca + n. ci := ci + (n * sci / sca).
			ta := ta + (n * sta). ti := ti + (n * sti). ea := ea + (n * sea). ei := ei + (n * sei).
			realA := realA + ((((e at: 'entrada') at: 'soma') + ((e at: 'saida') at: 'soma')) / 7 * 2) + (n * 30).
			realI := realI + (((((e at: 'entrada') at: 'soma') + ((e at: 'saida') at: 'soma')) / 7 * 2) + (n * 30) * (si / sa)).
			ws nextPutAll: '| '; nextPutAll: nome; nextPutAll: ' | '; print: n; nextPutAll: ' | '; print: ts size;
				nextPutAll: ' | '; print: sa rounded; nextPutAll: ' → '; print: si rounded;
				nextPutAll: ' | '; print: (sci * 100 / sca) rounded; nextPutAll: ' %';
				nextPutAll: ' | '; nextPutAll: (self segundos: sta); nextPutAll: ' → '; nextPutAll: (self segundos: sti); nextPutAll: ' |'; nextPut: Character lf]].
	ws nextPut: Character lf.
	ws nextPutAll: 'Cobertas: '; print: cob; nextPutAll: ' de '; print: tot; nextPutAll: ' chamadas ('; print: (cob * 100 / (tot max: 1)) rounded; nextPutAll: ' %).'; nextPut: Character lf.
	ws nextPutAll: '- tokens: '; print: a rounded; nextPutAll: ' → '; print: i rounded; nextPutAll: ' ('; print: (self new ganho: a depois: i); nextPutAll: ' %)'; nextPut: Character lf.
	ws nextPutAll: '- tokens sobre o volume real das famílias cobertas: '; print: realA rounded; nextPutAll: ' → '; print: realI rounded; nextPutAll: ' ('; print: (self new ganho: realA depois: realI); nextPutAll: ' %; economia de '; print: (realA - realI) rounded; nextPutAll: ' tokens em 2 semanas)'; nextPut: Character lf.
	ws nextPutAll: '- chamadas: '; print: ca rounded; nextPutAll: ' → '; print: ci rounded; nextPutAll: ' ('; print: (self new ganho: ca depois: ci); nextPutAll: ' %)'; nextPut: Character lf.
	ws nextPutAll: '- tempo total (latência do modelo '; print: lat; nextPutAll: ' ms por chamada): '; nextPutAll: (self segundos: ta); nextPutAll: ' s → '; nextPutAll: (self segundos: ti); nextPutAll: ' s ('; print: (self new ganho: ta depois: ti); nextPutAll: ' %)'; nextPut: Character lf.
	ws nextPutAll: '- só execução: '; nextPutAll: (self segundos: ea); nextPutAll: ' s → '; nextPutAll: (self segundos: ei); nextPutAll: ' s ('; print: (self new ganho: ea depois: ei); nextPutAll: ' %)'; nextPut: Character lf.
	^ws contents! !
