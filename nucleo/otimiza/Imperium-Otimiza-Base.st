'Imperium-Otimiza-Base.st (agente B, 25/12/2026): medição. ImperiumEstatistica (percentis), ImperiumMedida (tempo e tokens estimados) e ImperiumLinhaDeBase (estatística das conversas gravadas do Claude Code, lida em Smalltalk, só números).'!

Object subclass: #ImperiumEstatistica
	instanceVariableNames: 'valores ordenados'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Otimiza'!

!ImperiumEstatistica commentStamp: 'imperium 12/25/2026' prior: 0!
Série de números com contagem, soma, média e percentis (p50, p90, p99). Só guarda números.!

!ImperiumEstatistica class methodsFor: 'criação'!
new
	^super new iniciar! !

!ImperiumEstatistica class methodsFor: 'criação'!
de: umaColecao
	| e |
	e := self new.
	umaColecao do: [:x | e add: x].
	^e! !

!ImperiumEstatistica methodsFor: 'iniciar'!
iniciar
	valores := OrderedCollection new.
	ordenados := nil! !

!ImperiumEstatistica methodsFor: 'uso'!
add: x
	valores add: x.
	ordenados := nil.
	^x! !

!ImperiumEstatistica methodsFor: 'uso'!
size
	^valores size! !

!ImperiumEstatistica methodsFor: 'uso'!
soma
	^valores inject: 0 into: [:a :b | a + b]! !

!ImperiumEstatistica methodsFor: 'uso'!
media
	valores isEmpty ifTrue: [^0].
	^self soma / valores size! !

!ImperiumEstatistica methodsFor: 'uso'!
ordenados
	^ordenados ifNil: [ordenados := valores asArray sort]! !

!ImperiumEstatistica methodsFor: 'uso'!
percentil: p
	"percentil pelo posto mais próximo (p de 0 a 100)"
	| o k |
	o := self ordenados.
	o isEmpty ifTrue: [^0].
	k := ((p / 100) * o size) ceiling max: 1.
	^o at: (k min: o size)! !

!ImperiumEstatistica methodsFor: 'uso'!
mediana
	^self percentil: 50! !

!ImperiumEstatistica methodsFor: 'uso'!
maximo
	^self ordenados isEmpty ifTrue: [0] ifFalse: [self ordenados last]! !

!ImperiumEstatistica methodsFor: 'printing'!
printOn: s
	s nextPutAll: 'n='; print: self size;
		nextPutAll: ' p50='; print: (self percentil: 50) rounded;
		nextPutAll: ' p90='; print: (self percentil: 90) rounded;
		nextPutAll: ' p99='; print: (self percentil: 99) rounded;
		nextPutAll: ' média='; print: self media rounded! !

Object subclass: #ImperiumMedida
	instanceVariableNames: ''
	classVariableNames: 'CaracteresPorToken EnvelopePorChamada'
	poolDictionaries: ''
	category: 'Imperium-Otimiza'!

!ImperiumMedida commentStamp: 'imperium 12/25/2026' prior: 0!
Estimador declarado de tokens e cronômetro. tokens = caracteres / 3,5 (texto misto de código e português) + 30 tokens de envelope por chamada de ferramenta (bloco tool_use com id e nome + bloco tool_result). ImperiumMedida mediana: [bloco] vezes: 5 devolve a mediana em ms.!

!ImperiumMedida class methodsFor: 'tokens'!
caracteresPorToken
	^CaracteresPorToken ifNil: [7/2]! !

!ImperiumMedida class methodsFor: 'tokens'!
caracteresPorToken: n
	CaracteresPorToken := n! !

!ImperiumMedida class methodsFor: 'tokens'!
envelopePorChamada
	^EnvelopePorChamada ifNil: [30]! !

!ImperiumMedida class methodsFor: 'tokens'!
envelopePorChamada: n
	EnvelopePorChamada := n! !

!ImperiumMedida class methodsFor: 'tokens'!
tokensDe: caracteres
	^(caracteres / self caracteresPorToken) ceiling! !

!ImperiumMedida class methodsFor: 'tokens'!
tokensPedido: p resposta: r chamadas: c
	^(self tokensDe: p + r) + (c * self envelopePorChamada)! !

!ImperiumMedida class methodsFor: 'tempo'!
ms: umBloco
	| t0 |
	t0 := Time millisecondClockValue.
	umBloco value.
	^Time millisecondClockValue - t0! !

!ImperiumMedida class methodsFor: 'tempo'!
mediana: umBloco vezes: n
	"roda n vezes e devolve a mediana do tempo de relógio em ms"
	^(ImperiumEstatistica de: ((1 to: n) collect: [:i | self ms: umBloco])) mediana! !

Object subclass: #ImperiumEstatFerramenta
	instanceVariableNames: 'nome entrada saida execucao erros imagens'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Otimiza'!

!ImperiumEstatFerramenta commentStamp: 'imperium 12/25/2026' prior: 0!
Números de uma ferramenta na linha de base: chamadas, caracteres da entrada (JSON do input) e da saída (texto do tool_result), tempo de execução e erros.!

!ImperiumEstatFerramenta class methodsFor: 'criação'!
nome: n
	^self new setNome: n! !

!ImperiumEstatFerramenta methodsFor: 'iniciar'!
setNome: n
	nome := n.
	entrada := ImperiumEstatistica new.
	saida := ImperiumEstatistica new.
	execucao := ImperiumEstatistica new.
	erros := 0.
	imagens := 0! !

!ImperiumEstatFerramenta methodsFor: 'acesso'!
nome
	^nome! !

!ImperiumEstatFerramenta methodsFor: 'acesso'!
entrada
	^entrada! !

!ImperiumEstatFerramenta methodsFor: 'acesso'!
saida
	^saida! !

!ImperiumEstatFerramenta methodsFor: 'acesso'!
execucao
	^execucao! !

!ImperiumEstatFerramenta methodsFor: 'acesso'!
erros
	^erros! !

!ImperiumEstatFerramenta methodsFor: 'acesso'!
imagens
	^imagens! !

!ImperiumEstatFerramenta methodsFor: 'acesso'!
chamadas
	^entrada size! !

!ImperiumEstatFerramenta methodsFor: 'uso'!
maisErro
	erros := erros + 1! !

!ImperiumEstatFerramenta methodsFor: 'uso'!
maisImagens: n
	imagens := imagens + n! !

!ImperiumEstatFerramenta methodsFor: 'printing'!
printOn: s
	s nextPutAll: nome; nextPutAll: ': '; print: self chamadas; nextPutAll: ' chamadas; saída '; print: saida! !

Object subclass: #ImperiumLinhaDeBase
	instanceVariableNames: 'desde ferramentas familias pendentes esperaDesde latencia arquivos linhas bytes analisadas ms semResultado bashTipos comBom ilegiveis cadeia cadeias'
	classVariableNames: 'Ultima'
	poolDictionaries: ''
	category: 'Imperium-Otimiza'!

!ImperiumLinhaDeBase commentStamp: 'imperium 12/25/2026' prior: 0!
Linha de base real da "forma anterior": lê os .jsonl das conversas do Claude Code (só as linhas de mensagem; api-request-blob e demais tipos ficam fora, porque repetem o que já foi contado) e conta, por ferramenta, chamadas, tamanho da entrada e da saída, tempo de execução e latência do modelo entre o resultado e a próxima mensagem. Só números: nenhum texto das conversas é guardado.
Uso: (ImperiumLinhaDeBase pasta: 'C:\...\projects\X' desde: '2026-12-11') relatorio.!

!ImperiumLinhaDeBase class methodsFor: 'criação'!
pasta: umaPasta desde: dataIso
	^self new rodarPasta: umaPasta desde: dataIso! !

!ImperiumLinhaDeBase class methodsFor: 'criação'!
arquivos: listaDeCaminhos desde: dataIso
	^self new rodarArquivos: listaDeCaminhos desde: dataIso! !

!ImperiumLinhaDeBase class methodsFor: 'criação'!
ultima
	^Ultima! !

!ImperiumLinhaDeBase class methodsFor: 'tempo'!
msDe: ts
	"'2026-12-20T13:45:12.345Z' -> ms desde 1970 (UTC)"
	| d y mo dd h mi sec frac yy era yoe doy doe dias n |
	d := [:a :b | n := 0. a to: b do: [:i | n := n * 10 + (ts at: i) digitValue]. n].
	ts size < 19 ifTrue: [^nil].
	y := d value: 1 value: 4. mo := d value: 6 value: 7. dd := d value: 9 value: 10.
	h := d value: 12 value: 13. mi := d value: 15 value: 16. sec := d value: 18 value: 19.
	frac := (ts size >= 23 and: [(ts at: 20) = $.]) ifTrue: [d value: 21 value: 23] ifFalse: [0].
	yy := mo <= 2 ifTrue: [y - 1] ifFalse: [y].
	era := yy // 400.
	yoe := yy - (era * 400).
	doy := (153 * (mo + (mo > 2 ifTrue: [-3] ifFalse: [9])) + 2) // 5 + dd - 1.
	doe := yoe * 365 + (yoe // 4) - (yoe // 100) + doy.
	dias := era * 146097 + doe - 719468.
	^((dias * 86400) + (h * 3600) + (mi * 60) + sec) * 1000 + frac! !

!ImperiumLinhaDeBase class methodsFor: 'famílias'!
familiaDe: nome entrada: entrada
	"família de tarefa (a mesma da bancada) de uma chamada de ferramenta"
	| c n |
	n := nome asString.
	(#('Read' 'NotebookRead') includes: n) ifTrue: [| p |
		p := ((entrada isKindOf: Dictionary) ifTrue: [entrada at: 'file_path' ifAbsent: ['']] ifFalse: ['']) asString asLowercase.
		(#('.png' '.jpg' '.jpeg' '.gif' '.bmp' '.webp' '.pdf') anySatisfy: [:x | p endsWith: x]) ifTrue: [^'ver imagem (Read de PNG/PDF)'].
		^'ler trecho'].
	n = 'Grep' ifTrue: [^'achar texto'].
	n = 'Glob' ifTrue: [^'listar e achar arquivos'].
	(#('Write' 'Edit' 'NotebookEdit' 'MultiEdit') includes: n) ifTrue: [^'gravar e editar'].
	"extras de uma extensão local (ImperiumWin32 extras: #otimizaFerramentas): #('prefixo do nome' 'família'), na ordem"
	(ImperiumWin32 extras: #otimizaFerramentas) do: [:par | (n beginsWith: par first) ifTrue: [^par last]].
	(n beginsWith: 'mcp__playwright') | (n beginsWith: 'mcp__claude-in-chrome') ifTrue: [^'navegador'].
	(#('WebFetch' 'WebSearch') includes: n) ifTrue: [^'HTTP'].
	(n beginsWith: 'mcp__imperium') ifTrue: [^'Imperium'].
	(#('Bash' 'PowerShell') includes: n) ifFalse: [^'controle (Agent, Skill, ToolSearch...)'].
	c := ((entrada isKindOf: Dictionary) ifTrue: [entrada at: 'command' ifAbsent: ['']] ifFalse: ['']) asString asLowercase.
	^self familiaDoComando: c! !

!ImperiumLinhaDeBase class methodsFor: 'famílias'!
familiaDoComando: c
	"classificação por palavras do comando (minúsculas); a ordem importa"
	| tem |
	tem := [:lista | lista anySatisfy: [:p | c includesSubString: p]].
	(tem value: #('imperium.sh' 'imperium.ps1' 'roda_cuis' 'abre_imperium' 'fecha_imperium' 'monta_imagem')) ifTrue: [^'Imperium'].
	(tem value: #('pg.py' 'psql' 'select ')) ifTrue: [^'SQL'].
	(tem value: #('curl ' 'invoke-webrequest' 'invoke-restmethod')) ifTrue: [^'HTTP'].
	(tem value: #('python' 'py -' '.py')) ifTrue: [^self familiaPython: c].
	(tem value: #('grep ' 'rg ' 'select-string' 'findstr')) ifTrue: [^'achar texto'].
	(tem value: #('cat ' 'head ' 'tail ' 'sed -n' 'get-content' 'type ' 'wc ')) ifTrue: [^'ler trecho'].
	(tem value: #('ls ' 'ls' 'find ' 'dir ' 'get-childitem' 'test-path' 'get-item' 'measure-object' 'du ')) ifTrue: [^'listar e achar arquivos'].
	(tem value: #('set-content' 'out-file' 'copy-item' 'move-item' 'new-item' 'cp ' 'mv ' 'mkdir' '> ' 'tee ')) ifTrue: [^'gravar e editar'].
	(tem value: #('git ')) ifTrue: [^'processo (git)'].
	(tem value: #('get-process' 'stop-process' 'start-process' 'schtasks' 'get-ciminstance' 'tasklist' 'taskkill')) ifTrue: [^'processo (sistema)'].
	^'processo (outros comandos)'! !

!ImperiumLinhaDeBase class methodsFor: 'famílias'!
familiaPython: c
	"Python pelo assunto (palavras do comando ou do código embutido); a ordem importa"
	| tem |
	tem := [:lista | lista anySatisfy: [:p | c includesSubString: p]].
	(tem value: #('win32com' 'dispatch' 'pythoncom' 'comtypes' 'msproject' 'revitbridge' 'accoreconsole' 'ezdxf')) ifTrue: [^'Python: programas (COM, CAD, Revit)'].
	(tem value: #('openpyxl' 'xlsx' 'xlrd' 'pandas' 'cx.py xl')) ifTrue: [^'Python: planilha'].
	(tem value: #('fitz' 'pymupdf' 'pdf' 'pdfplumber' 'docx' 'pptx' 'cx.py doc')) ifTrue: [^'Python: PDF e Word'].
	"extras de uma extensão local: #(#('termo'...) 'família'), antes do SQL (#otimizaPythonAntesDoSql) e depois do HTTP (#otimizaPythonDepoisDoHttp)"
	(ImperiumWin32 extras: #otimizaPythonAntesDoSql) do: [:par | (tem value: par first) ifTrue: [^par last]].
	(tem value: #('pg.py' 'psycopg' 'select ')) ifTrue: [^'Python: SQL'].
	(tem value: #('playwright' 'selenium' 'requests' 'urllib' 'http')) ifTrue: [^'Python: HTTP e navegador'].
	(ImperiumWin32 extras: #otimizaPythonDepoisDoHttp) do: [:par | (tem value: par first) ifTrue: [^par last]].
	(tem value: #('json')) ifTrue: [^'Python: JSON'].
	(tem value: #('os.walk' 'glob' 'pathlib' 'os.listdir' 'shutil' 'hashlib' 'cx.py lista')) ifTrue: [^'Python: arquivos'].
	(tem value: #('python -c' 'python -i -c' 'python -i -x utf8 -c' 'python - <<' 'python -i - <<' 'python -i -x utf8 - <<')) ifTrue: [^'Python: código na hora (outros)'].
	^'Python: script pronto (outros)'! !

!ImperiumLinhaDeBase methodsFor: 'leitura'!
iniciar: dataIso
	desde := dataIso.
	ferramentas := Dictionary new.
	familias := Dictionary new.
	pendentes := Dictionary new.
	latencia := ImperiumEstatistica new.
	bashTipos := Dictionary new.
	arquivos := 0. linhas := 0. bytes := 0. analisadas := 0. semResultado := 0. comBom := 0. ilegiveis := 0. cadeia := 0. cadeias := Dictionary new! !

!ImperiumLinhaDeBase methodsFor: 'leitura'!
rodarPasta: umaPasta desde: dataIso
	| lista |
	lista := (umaPasta asDirectoryEntry files select: [:f | (f name endsWith: '.jsonl')
		and: [f modificationTime date yyyymmdd >= dataIso]]) collect: [:f | f pathName].
	^self rodarArquivos: lista desde: dataIso! !

!ImperiumLinhaDeBase methodsFor: 'leitura'!
rodarArquivos: lista desde: dataIso
	| t0 |
	self iniciar: dataIso.
	t0 := Time millisecondClockValue.
	lista do: [:c | self lerArquivo: c].
	semResultado := semResultado + pendentes size.
	ms := Time millisecondClockValue - t0.
	Ultima := self.
	^self! !

!ImperiumLinhaDeBase methodsFor: 'leitura'!
lerArquivo: caminho
	| resto |
	arquivos := arquivos + 1.
	esperaDesde := nil.
	caminho asFileEntry readStreamDo: [:s |
		s binary.
		resto := nil.
		[s atEnd] whileFalse: [| bloco ini i |
			bloco := (s next: 4194304) asByteArray.
			resto ifNotNil: [bloco := resto , bloco].
			ini := 1.
			[(i := ByteArray indexOfByte: 10 inBytes: bloco startingAt: ini) > 0] whileTrue: [
				self linha: bloco de: ini ate: i - 1.
				ini := i + 1].
			resto := ini > bloco size ifTrue: [nil] ifFalse: [bloco copyFrom: ini to: bloco size]].
		resto ifNotNil: [self linha: resto de: 1 ate: resto size]].
	self fechaCadeia! !

!ImperiumLinhaDeBase methodsFor: 'leitura'!
linha: b de: a ate: z
	"só linhas de mensagem ({""parentUuid""...): as de tipo próprio ({""type"":...) repetem dados (api-request-blob) ou não são chamadas"
	| j lb |
	linhas := linhas + 1.
	bytes := bytes + (z - a + 1).
	z - a < 30 ifTrue: [^self].
	((b at: a) = 123 and: [(b at: a + 1) = 34 and: [(b at: a + 2) = 112]]) ifFalse: [^self].
	lb := b copyFrom: a to: z.
	j := [ImperiumJson ler: (ImperiumTexto deBytes: lb)] on: Error do: [:e | e return: nil].
	j ifNil: [
		"U+FEFF no meio do texto vira nil no UnicodeString do Cuis 7.8 (at: devolve nil) e derruba o leitor JSON: troca por espaços e tenta de novo"
		self class trocaBomInterno: lb.
		j := [ImperiumJson ler: (ImperiumTexto deBytes: lb)] on: Error do: [:e | e return: nil].
		j ifNotNil: [comBom := comBom + 1]].
	j ifNil: [ilegiveis := ilegiveis + 1. ^self].
	analisadas := analisadas + 1.
	self mensagem: j dado! !

!ImperiumLinhaDeBase class methodsFor: 'leitura'!
trocaBomInterno: bytes
	"EF BB BF -> 3 espaços, no próprio ByteArray"
	| i |
	i := 1.
	[(i := ByteArray indexOfByte: 239 inBytes: bytes startingAt: i) > 0 and: [i + 2 <= bytes size]] whileTrue: [
		((bytes at: i + 1) = 187 and: [(bytes at: i + 2) = 191]) ifTrue: [bytes at: i put: 32; at: i + 1 put: 32; at: i + 2 put: 32].
		i := i + 1].
	^bytes! !

!ImperiumLinhaDeBase methodsFor: 'leitura'!
mensagem: d
	| tipo ts t conteudo |
	ts := d at: 'timestamp' ifAbsent: [nil].
	(ts isNil or: [(ts copyFrom: 1 to: 10) < desde]) ifTrue: [^self].
	t := self class msDe: ts.
	tipo := d at: 'type' ifAbsent: [nil].
	conteudo := (d at: 'message' ifAbsent: [nil]) ifNotNil: [:m | (m isKindOf: Dictionary) ifTrue: [m at: 'content' ifAbsent: [nil]]].
	tipo = 'assistant' ifTrue: [
		(esperaDesde notNil and: [t - esperaDesde between: 0 and: 600000]) ifTrue: [latencia add: t - esperaDesde].
		esperaDesde := nil.
		(conteudo isKindOf: Array) ifTrue: [conteudo do: [:bl | ((bl isKindOf: Dictionary) and: [(bl at: 'type' ifAbsent: [nil]) = 'tool_use']) ifTrue: [self usoDe: bl em: t]]].
		^self].
	tipo = 'user' ifTrue: [| achou |
		achou := false.
		(conteudo isKindOf: Array) ifTrue: [conteudo do: [:bl | ((bl isKindOf: Dictionary) and: [(bl at: 'type' ifAbsent: [nil]) = 'tool_result']) ifTrue: [achou := true. self resultadoDe: bl em: t]]].
		achou ifTrue: [esperaDesde := t] ifFalse: [self fechaCadeia]]! !

!ImperiumLinhaDeBase methodsFor: 'leitura'!
estatDe: nome
	^ferramentas at: nome ifAbsentPut: [ImperiumEstatFerramenta nome: nome]! !

!ImperiumLinhaDeBase methodsFor: 'leitura'!
usoDe: bloco em: t
	| id nome entrada e fam |
	id := bloco at: 'id' ifAbsent: [nil].
	(id isNil or: [pendentes includesKey: id]) ifTrue: [^self].
	nome := (bloco at: 'name' ifAbsent: ['?']) asString.
	entrada := bloco at: 'input' ifAbsent: [nil].
	e := self estatDe: nome.
	e entrada add: (ImperiumJson escrever: entrada) size.
	fam := self class familiaDe: nome entrada: entrada.
	(#('Skill' 'Agent') includes: nome) ifTrue: [| k |
		k := nome , ' ' , ((entrada isKindOf: Dictionary) ifTrue: [(entrada at: 'skill' ifAbsent: [entrada at: 'subagent_type' ifAbsent: ['(padrão)']]) asString] ifFalse: ['?']).
		bashTipos at: k put: (bashTipos at: k ifAbsent: [0]) + 1].
	(#('Bash' 'PowerShell') includes: nome) ifTrue: [| k |
		k := nome , ' → ' , fam.
		bashTipos at: k put: (bashTipos at: k ifAbsent: [0]) + 1].
	(self class familiasFase1 includes: fam) ifTrue: [cadeia := cadeia + 1] ifFalse: [self fechaCadeia].
	pendentes at: id put: {e. t. fam. (ImperiumJson escrever: entrada) size}! !

!ImperiumLinhaDeBase methodsFor: 'leitura'!
resultadoDe: bloco em: t
	| id par e c n img fam f |
	id := bloco at: 'tool_use_id' ifAbsent: [nil].
	par := pendentes removeKey: id ifAbsent: [nil].
	par ifNil: [^self].
	e := par first.
	c := bloco at: 'content' ifAbsent: [''].
	n := 0. img := 0.
	(c isKindOf: Array)
		ifTrue: [c do: [:x | (x isKindOf: Dictionary) ifTrue: [
			(x at: 'type' ifAbsent: [nil]) = 'image' ifTrue: [img := img + 1].
			(x at: 'text' ifAbsent: [nil]) ifNotNil: [:tx | n := n + tx size]]]]
		ifFalse: [n := c asString size].
	fam := par third.
	(img > 0 and: [fam = 'ler trecho']) ifTrue: [fam := 'ver imagem (Read de PNG/PDF)'].
	f := familias at: fam ifAbsentPut: [ImperiumEstatFerramenta nome: fam].
	{e. f} do: [:x |
		x saida add: n.
		x maisImagens: img.
		x == f ifTrue: [x entrada add: (par at: 4)].
		(bloco at: 'is_error' ifAbsent: [false]) == true ifTrue: [x maisErro].
		(t - par second between: 0 and: 3600000) ifTrue: [x execucao add: t - par second]]! !

!ImperiumLinhaDeBase methodsFor: 'resultado'!
ferramentas
	^ferramentas! !

!ImperiumLinhaDeBase methodsFor: 'resultado'!
familias
	^familias! !

!ImperiumLinhaDeBase methodsFor: 'resultado'!
latencia
	^latencia! !

!ImperiumLinhaDeBase methodsFor: 'resultado'!
bashTipos
	^bashTipos! !

!ImperiumLinhaDeBase methodsFor: 'resultado'!
totalChamadas
	^ferramentas inject: 0 into: [:a :e | a + e chamadas]! !

!ImperiumLinhaDeBase methodsFor: 'resultado'!
desempenho
	^'ImperiumLinhaDeBase: ' , arquivos printString , ' arquivos, ' , (ImperiumTexto milhar: linhas) , ' linhas, ' , (ImperiumTexto tamanhoLegivel: bytes) ,
		', ' , (ImperiumTexto milhar: analisadas) , ' linhas de mensagem lidas como JSON, em ' , (ImperiumTexto duracao: ms) ,
		' (' , ((bytes / 1048576) / ((ms max: 1) / 1000)) rounded printString , ' MB/s); sem resultado: ' , semResultado printString , '; com U+FEFF trocado: ' , comBom printString , '; ilegíveis: ' , ilegiveis printString! !

!ImperiumLinhaDeBase methodsFor: 'resultado'!
printOn: s
	s nextPutAll: self desempenho; nextPutAll: '; '; print: self totalChamadas; nextPutAll: ' chamadas de '; print: ferramentas size; nextPutAll: ' ferramentas'! !

!ImperiumLinhaDeBase methodsFor: 'resultado'!
comoJson
	| d fs fa |
	d := OrderedDictionary new.
	d at: 'desde' put: desde; at: 'arquivos' put: arquivos; at: 'linhas' put: linhas; at: 'bytes' put: bytes;
		at: 'linhas_json' put: analisadas; at: 'ms' put: ms; at: 'chamadas' put: self totalChamadas; at: 'sem_resultado' put: semResultado; at: 'com_bom' put: comBom; at: 'ilegiveis' put: ilegiveis.
	d at: 'latencia_modelo_ms' put: (self estatJson: latencia).
	fs := OrderedDictionary new.
	(ferramentas values asArray sort: [:a :b | a chamadas >= b chamadas]) do: [:e |
		fs at: e nome put: (OrderedDictionary new
			at: 'chamadas' put: e chamadas; at: 'erros' put: e erros; at: 'imagens' put: e imagens;
			at: 'entrada' put: (self estatJson: e entrada); at: 'saida' put: (self estatJson: e saida);
			at: 'execucao_ms' put: (self estatJson: e execucao); yourself)].
	d at: 'ferramentas' put: fs.
	fa := OrderedDictionary new.
	(familias values asArray sort: [:a :b | a chamadas >= b chamadas]) do: [:e |
		fa at: e nome put: (OrderedDictionary new
			at: 'chamadas' put: e chamadas; at: 'erros' put: e erros; at: 'imagens' put: e imagens;
			at: 'entrada' put: (self estatJson: e entrada); at: 'saida' put: (self estatJson: e saida);
			at: 'execucao_ms' put: (self estatJson: e execucao); yourself)].
	d at: 'familias' put: fa.
	fa := OrderedDictionary new.
	(bashTipos associations asArray sort: [:a :b | a value >= b value]) do: [:as | fa at: as key put: as value].
	d at: 'comandos' put: fa.
	fa := OrderedDictionary new.
	(cadeias keys asArray sort) do: [:k | fa at: k printString put: (cadeias at: k)].
	d at: 'cadeias_fase1' put: fa.
	d at: 'lote_teto' put: self loteTeto.
	^d! !

!ImperiumLinhaDeBase methodsFor: 'resultado'!
estatJson: e
	^OrderedDictionary new at: 'n' put: e size; at: 'soma' put: e soma; at: 'media' put: e media rounded;
		at: 'p50' put: (e percentil: 50); at: 'p90' put: (e percentil: 90); at: 'p99' put: (e percentil: 99); at: 'max' put: e maximo; yourself! !

!ImperiumLinhaDeBase class methodsFor: 'famílias'!
familiasFase1
	"famílias que a fase 1 (sem COM nem navegador) cobre"
	^#('listar e achar arquivos' 'achar texto' 'ler trecho' 'gravar e editar' 'Python: arquivos' 'Python: JSON' 'Python: código na hora (outros)' 'SQL' 'Python: SQL' 'HTTP' 'processo (outros comandos)' 'processo (sistema)' 'processo (git)')! !

!ImperiumLinhaDeBase methodsFor: 'leitura'!
fechaCadeia
	"cadeia = chamadas seguidas de famílias da fase 1, sem mensagem do usuário nem outra ferramenta no meio"
	cadeia > 0 ifTrue: [cadeias at: cadeia put: (cadeias at: cadeia ifAbsent: [0]) + 1].
	cadeia := 0! !

!ImperiumLinhaDeBase methodsFor: 'resultado'!
cadeias
	^cadeias! !

!ImperiumLinhaDeBase methodsFor: 'resultado'!
loteTeto
	"teto do que um lote economiza: numa cadeia de k chamadas, k - 1 (supõe todas independentes; é o máximo, não a previsão)"
	| em economia |
	em := 0. economia := 0.
	cadeias keysAndValuesDo: [:k :n | k >= 2 ifTrue: [em := em + (k * n). economia := economia + ((k - 1) * n)]].
	^OrderedDictionary new at: 'chamadas_em_cadeias_de_2_ou_mais' put: em; at: 'chamadas_economizaveis_no_teto' put: economia; yourself! !
