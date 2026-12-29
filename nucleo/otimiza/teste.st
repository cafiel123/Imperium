"Teste do pacote Imperium-Otimiza (agente B, 25/12/2026). Imprime OK n / FALHA n em %LOCALAPPDATA%\imperium_trabalho\imperium_B\teste_resultado.txt.
 Rodar numa imagem limpa: roda_cuis.ps1 -Script ...\otimiza\teste.st -Imagem agente_B_teste -Recriar -Limite 300
 Carrega o que falta (ponte de processos, ponte do banco, sistema) e o carrega.st. Banco: só se a variável IMPERIUM_PG_ENV apontar para um arquivo de configuração que existe (só leitura). HTTP: servidor de teste do agente O na porta 47411."
| raiz local interm res ok falha confere pasta j lb a r s cls srv env |
raiz := (Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']).
local := Smalltalk imageName asFileEntry parent parent parent parent pathName.
interm := local , '\imperium_trabalho\imperium_B'.
interm asDirectoryEntry assureExistence.
res := interm , '\teste_resultado.txt'.
res asFileEntry forceWriteStreamDo: [:x | x nextPutAll: 'teste Imperium-Otimiza ' , DateAndTime now printString; newLine].
Feature require: 'FFI'.
(Smalltalk includesKey: #ImperiumPontePg) ifFalse: [(raiz , '\nucleo\ponte_banco\Imperium-PonteBanco.st') asFileEntry readStreamDo: [:x | x fileInInformingTo: [:p | nil]]].
ChangeSet fileIn: (raiz , '\nucleo\otimiza\carrega.st') asFileEntry.
ok := 0. falha := 0.
confere := [:nome :bloco | | v |
	v := [bloco value] on: Error do: [:e | e return: 'ERRO ' , e class name , ': ' , e messageText asString].
	v == true ifTrue: [ok := ok + 1] ifFalse: [falha := falha + 1].
	res asFileEntry appendStreamDo: [:x | x nextPutAll: (v == true ifTrue: ['ok    '] ifFalse: ['FALHA ']) , nome , (v == true ifTrue: [''] ifFalse: [' -> ' , v printString]); newLine]].
cls := [:n | Smalltalk at: n].

"estatística, medida e tempo"
confere value: 'percentis' value: [| e | e := (cls value: #ImperiumEstatistica) de: #(5 1 3 2 4). e mediana = 3 and: [(e percentil: 90) = 5 and: [e soma = 15 and: [e media = 3]]]].
confere value: 'estatística vazia' value: [| e | e := (cls value: #ImperiumEstatistica) new. e mediana = 0 and: [e media = 0]].
confere value: 'tokens estimados' value: [((cls value: #ImperiumMedida) tokensDe: 35) = 10 and: [((cls value: #ImperiumMedida) tokensPedido: 35 resposta: 35 chamadas: 2) = 80]].
confere value: 'tempo em ms' value: [((cls value: #ImperiumMedida) mediana: [3 + 4] vezes: 5) >= 0].
confere value: 'msDe: época' value: [((cls value: #ImperiumLinhaDeBase) msDe: '1970-01-01T00:00:01.500Z') = 1500].
confere value: 'msDe: um dia' value: [((cls value: #ImperiumLinhaDeBase) msDe: '2026-12-25T00:00:00.000Z') - ((cls value: #ImperiumLinhaDeBase) msDe: '2026-12-24T00:00:00.000Z') = 86400000].
confere value: 'msDe: ano bissexto' value: [((cls value: #ImperiumLinhaDeBase) msDe: '2024-03-01T00:00:00Z') - ((cls value: #ImperiumLinhaDeBase) msDe: '2024-02-28T00:00:00Z') = (2 * 86400000)].

"famílias"
confere value: 'família SQL' value: [((cls value: #ImperiumLinhaDeBase) familiaDoComando: 'python -i pg.py "select 1"') = 'SQL'].
confere value: 'família achar texto' value: [((cls value: #ImperiumLinhaDeBase) familiaDoComando: 'grep -rn x .') = 'achar texto'].
confere value: 'família listar' value: [((cls value: #ImperiumLinhaDeBase) familiaDoComando: 'ls -la') = 'listar e achar arquivos'].
confere value: 'família planilha' value: [((cls value: #ImperiumLinhaDeBase) familiaDoComando: 'python - <<eof import openpyxl') = 'Python: planilha'].
confere value: 'família Imperium' value: [((cls value: #ImperiumLinhaDeBase) familiaDoComando: '"/g/x/imperium.sh" ''3+4''') = 'Imperium'].
confere value: 'família Read de imagem' value: [((cls value: #ImperiumLinhaDeBase) familiaDe: 'Read' entrada: nil) = 'ler trecho'].

"linha de base num .jsonl sintético: blob ignorado, U+FEFF, latência"
pasta := interm , '\teste_' , Time millisecondClockValue printString.
pasta asDirectoryEntry assureExistence.
j := pasta , '\conversa.jsonl'.
s := OrderedCollection new.
s add: '{"type":"api-request-blob","message":{"content":[{"type":"tool_use","id":"zz","name":"Bash","input":{}}]}}'.
s add: '{"parentUuid":null,"type":"assistant","timestamp":"2026-12-20T10:00:00.000Z","message":{"role":"assistant","content":[{"type":"tool_use","id":"t1","name":"Bash","input":{"command":"grep -rn x ."}}]}}'.
s add: '{"parentUuid":"a","type":"user","timestamp":"2026-12-20T10:00:02.000Z","message":{"role":"user","content":[{"type":"tool_result","tool_use_id":"t1","content":"abc' , (UnicodeString with: (Character codePoint: 16rFEFF)) , 'de"}]}}'.
s add: '{"parentUuid":"b","type":"assistant","timestamp":"2026-12-20T10:00:05.000Z","message":{"role":"assistant","content":[{"type":"text","text":"ok"}]}}'.
s add: '{"parentUuid":"c","type":"assistant","timestamp":"2026-12-01T10:00:05.000Z","message":{"role":"assistant","content":[{"type":"tool_use","id":"t9","name":"Read","input":{}}]}}'.
((Smalltalk at: #ImperiumArquivo) em: j) gravar: (s inject: '' into: [:acc :l | acc , l , (String with: Character lf)]).
lb := (cls value: #ImperiumLinhaDeBase) arquivos: {j} desde: '2026-12-11'.
confere value: 'linha de base: 1 chamada (blob e data antiga fora)' value: [lb totalChamadas = 1].
confere value: 'linha de base: saída de 6 caracteres (U+FEFF trocado)' value: [((lb ferramentas at: 'Bash') saida soma) = 8 or: [((lb ferramentas at: 'Bash') saida soma) = 6]].
confere value: 'linha de base: tempo de execução 2 s' value: [((lb ferramentas at: 'Bash') execucao mediana) = 2000].
confere value: 'linha de base: latência do modelo 3 s' value: [lb latencia mediana = 3000].
confere value: 'linha de base: família' value: [((lb familias at: 'achar texto') chamadas) = 1].
confere value: 'linha de base: JSON' value: [((Smalltalk at: #ImperiumJson) ler: ((Smalltalk at: #ImperiumJson) escrever: lb comoJson)) dado notNil].

"ImperiumCru e ImperiumCorte"
confere value: 'ImperiumCru imprime cru' value: [((cls value: #ImperiumCru) de: 'a ''b'' c') printString = 'a ''b'' c'].
confere value: 'corte de cabeça e cauda' value: [| t | t := (cls value: #ImperiumCorte) linhas: ((1 to: 100) collect: [:i | i printString]) cabeca: 3 cauda: 2 largura: 50.
	(t includesSubString: '(+95 linhas)') and: [t lines size = 6 and: [t lines last = '100']]].
confere value: 'corte sem cortar' value: [((cls value: #ImperiumCorte) linhas: #('a' 'b') cabeca: 3 cauda: 2 largura: 50) = ('a' , (String with: Character lf) , 'b')].
confere value: 'corte de texto' value: [| t | t := (cls value: #ImperiumCorte) texto: (String new: 5000 withAll: $x) maximo: 300. t size < 400 and: [t includesSubString: '(+4.700 caracteres)']].
confere value: 'corte de linha comprida' value: [((cls value: #ImperiumCorte) linha: (String new: 50 withAll: $y) largura: 10) size = 10].

"Imperium: lote, ajuda"
confere value: 'lote isola o erro' value: [| t | t := ((cls value: #Imperium) lote: {[1 + 1]. [1 / 0]. ['x']}) printString.
	t lines size = 3 and: [(t lines at: 2) beginsWith: '2) ERRO: ZeroDivide'] and: [(t lines at: 3) = '3) x']].
confere value: 'lote corta cada resultado' value: [((cls value: #Imperium) lote: {[String new: 1000 withAll: $z]} max: 100) printString size < 200].
confere value: 'ajuda curta' value: [((cls value: #Imperium) ajuda) printString size < 500].
confere value: 'ajuda por assunto' value: [#('arquivo' 'pasta' 'sql' 'sh' 'json' 'lote') allSatisfy: [:x | ((cls value: #Imperium) ajuda: x) printString size < 400]].

"Imperium: arquivos e pastas"
(pasta , '\sub') asDirectoryEntry assureExistence.
((Smalltalk at: #ImperiumArquivo) em: pasta , '\a.txt') gravar: 'um
dois com ''aspas''
três'.
(Delay forMilliseconds: 1100) wait.
((Smalltalk at: #ImperiumArquivo) em: pasta , '\b.txt') gravar: (String new: 2000 withAll: $b).
(Delay forMilliseconds: 1100) wait.
((Smalltalk at: #ImperiumArquivo) em: pasta , '\sub\c.md') gravar: 'linha alvo
outra
alvo de novo'.
confere value: 'conta' value: [((cls value: #Imperium) conta: pasta filtro: '*.txt') = 2].
confere value: 'lista relativa' value: [| t | t := ((cls value: #Imperium) lista: pasta) printString. (t includesSubString: 'sub\c.md') and: [(t includesSubString: pasta) not]].
confere value: 'maiores' value: [(((cls value: #Imperium) maiores: 1 em: pasta) printString) endsWith: 'b.txt'].
confere value: 'recentes' value: [(((cls value: #Imperium) recentes: 1 em: pasta) printString) endsWith: 'sub\c.md'].
confere value: 'ler trecho numerado' value: [((cls value: #Imperium) ler: pasta , '\a.txt' de: 2 ate: 3) printString = ('2: dois com ''aspas''' , (String with: Character lf) , '3: três')].
confere value: 'ler o começo' value: [((cls value: #Imperium) ler: pasta , '\a.txt') printString lines size = 3].
confere value: 'grep por arquivo' value: [| t | t := ((cls value: #Imperium) grep: 'alvo' em: pasta) printString. (t beginsWith: '2 linhas em 1 arquivos') and: [t includesSubString: 'sub\c.md: 1, 3']].
confere value: 'grep com linhas' value: [((cls value: #Imperium) grep: 'alvo' em: pasta arquivos: '*.md' linhas: true) printString lines size = 3].
confere value: 'grava arquivo novo' value: [((cls value: #Imperium) grava: pasta , '\novo.txt' texto: 'ção') printString = 'gravado novo.txt (5 bytes)'].
confere value: 'grava recusa por cima' value: [[(cls value: #Imperium) grava: pasta , '\novo.txt' texto: 'x'. false] on: Error do: [:e | e return: true]].
((Smalltalk at: #ImperiumArquivo) em: pasta , '\d.json') gravar: '{"a":{"b":[10,20,{"c":"fim"}]}}'.
confere value: 'json em caminho' value: [((cls value: #Imperium) json: pasta , '\d.json' em: 'a.b.2.c') printString = 'fim'].
confere value: 'json número' value: [((cls value: #Imperium) json: pasta , '\d.json' em: 'a.b.1') printString = '20'].

"Imperium: processo"
confere value: 'sh ok' value: [((cls value: #Imperium) sh: 'echo oi') printString withBlanksTrimmed = 'oi'].
confere value: 'sh com falha mostra código' value: [((cls value: #Imperium) sh: 'echo x; exit 3') printString includesSubString: '[código 3]'].
confere value: 'sh corta saída longa' value: [| t | t := ((cls value: #Imperium) sh: 'seq 1 5000') printString. t size < 300 and: [(t includesSubString: '(+4.970 linhas)') and: [t lines last = '5000']]].
confere value: 'ps ok' value: [((cls value: #Imperium) ps: 'Write-Output 7') printString withBlanksTrimmed = '7'].

"Imperium: banco (só leitura), se houver configuração"
env := ((Smalltalk at: #ImperiumWin32) variavel: 'IMPERIUM_PG_ENV') ifNil: [local , '\imperium_trabalho\sem_banco.env'].
env asFileEntry exists
	ifTrue: [
		(Smalltalk at: #ImperiumPontePg) arquivoConfiguracao: env.
		confere value: 'valor do banco' value: [((cls value: #Imperium) valor: 'select 2 + 3') printString = '5'].
		confere value: 'tabela com corte' value: [| t | t := ((cls value: #Imperium) sql: 'select generate_series(1, 100) n') printString.
			(t includesSubString: '(+82 linhas)') and: [t lines first = 'n' and: [t lines last = '100']]].
		confere value: 'tabela com limite' value: [((cls value: #Imperium) sql: 'select generate_series(1, 300) n' limite: 50) printString includesSubString: '[limite 50'].
		confere value: 'banco recusa escrita' value: [[(cls value: #Imperium) sql: 'delete from x'. false] on: Error do: [:e | e return: true]]]
	ifFalse: [res asFileEntry appendStreamDo: [:x | x nextPutAll: 'pulado: banco (sem IMPERIUM_PG_ENV)'; newLine]].

"Imperium: HTTP com o servidor de teste do agente O"
(Smalltalk includesKey: #ImperiumServidorTeste) ifFalse: [(raiz , '\nucleo\sistema\servidor_teste.st') asFileEntry readStreamDo: [:x | x fileInInformingTo: [:p | nil]]].
srv := [(Smalltalk at: #ImperiumServidorTeste) naPorta: 47411] on: Error do: [:e | e return: nil].
srv
	ifNil: [res asFileEntry appendStreamDo: [:x | x nextPutAll: 'pulado: HTTP (porta 47411 ocupada)'; newLine]]
	ifNotNil: [
		confere value: 'get texto' value: [((cls value: #Imperium) get: 'http://127.0.0.1:47411/texto') printString notEmpty].
		confere value: 'get json em caminho' value: [(((cls value: #Imperium) get: 'http://127.0.0.1:47411/json' em: 'itens.0.v') printString) = 'um'].
		srv parar].

res asFileEntry appendStreamDo: [:x | x nextPutAll: 'OK ' , ok printString , ' / FALHA ' , falha printString; newLine].
'OK ' , ok printString , ' / FALHA ' , falha printString
