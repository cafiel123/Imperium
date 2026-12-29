"Exemplos de composição e medição de tempo dos objetos do sistema (agente O).
 Uso: roda_cuis.ps1 -Script exemplos.st -Imagem agente_O -Limite 400 [<resultado.txt>]
 Sobe o servidor de teste em Smalltalk em 127.0.0.1:47341 (servidor_teste.st, como o teste.st) e o fecha no fim. Só lê; grava só na pasta de teste."
| args B PS A P H J T W base cuis saidaArq anota exemplo mede srv url r pasta g pequeno textoJson t |
args := Smalltalk startUpScriptArguments.
ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\sistema\carrega.st') asFileEntry.
B := Smalltalk at: #ImperiumBash. PS := Smalltalk at: #ImperiumPowerShell. A := Smalltalk at: #ImperiumArquivo. P := Smalltalk at: #ImperiumPasta.
H := Smalltalk at: #ImperiumHttp. J := Smalltalk at: #ImperiumJson. T := Smalltalk at: #ImperiumTexto. W := Smalltalk at: #ImperiumWin32.
base := (W variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_O'.
cuis := (W variavel: 'LOCALAPPDATA') , '\Programs\Cuis\Packages'.
saidaArq := (args size >= 1 ifTrue: [args at: 1] ifFalse: [base , '\exemplos_resultado.txt']) asFileEntry.
saidaArq forceWriteStreamDo: [:s | s nextPutAll: 'exemplos ' , DateAndTime now printString; newLine].
anota := [:x | saidaArq appendStreamDo: [:s | s nextPutAll: x asString; newLine]].
exemplo := [:titulo :codigo | | t0 res txt ms |
	t0 := Time millisecondClockValue.
	res := [Compiler evaluate: codigo] on: Error do: [:e | e return: 'ERRO: ' , e description].
	txt := res printString.
	ms := Time millisecondClockValue - t0.
	anota value: '### ' , titulo.
	anota value: 'EXPRESSAO: ' , codigo.
	anota value: 'RESPOSTA (' , txt size printString , ' caracteres, ' , ms printString , ' ms):'.
	anota value: txt.
	anota value: ''].
mede := [:nome :vezes :bloco | | t0 ms |
	bloco value.
	t0 := Time millisecondClockValue.
	vezes timesRepeat: [bloco value].
	ms := Time millisecondClockValue - t0.
	anota value: 'MEDIDA ' , nome , ': ' , (T umDecimal: ms / vezes) , ' ms por chamada (' , vezes printString , ' chamadas)'].

url := 'http://127.0.0.1:47341'.
ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\sistema\servidor_teste.st') asFileEntry.
srv := [(Smalltalk at: #ImperiumServidorTeste) naPorta: 47341] on: Error do: [:e | e return: nil].
anota value: 'servidor de teste: ' , srv printString.
1 to: 40 do: [:i | ((H new limite: 1; get: url , '/') ok) ifFalse: [(Delay forMilliseconds: 200) wait]].

exemplo value: '1. Nas pastas do Imperium e dos pacotes do Cuis, os 5 maiores .st e quantas linhas cada um tem'
	value: '((ImperiumPasta arquivos: ''*.st'' em: #(''G:\Meu Drive\Imperium'' ''' , cuis , ''')) maiores: 5) collect: [:a | a nome -> a contaLinhas]'.
exemplo value: '2. PowerShell + JSON: os 3 maiores .exe do System32, só os nomes'
	value: '(ImperiumPowerShell rodar: ''Get-ChildItem $env:windir\System32 -Filter *.exe | Sort-Object Length -Descending | Select-Object -First 3 Name,Length | ConvertTo-Json -Compress'') json valores: ''Name'''.
exemplo value: '3. Em que arquivos .st (todas as subpastas) aparece "Feature require:", com o número da linha'
	value: '(ImperiumPasta em: ''G:\Meu Drive\Imperium'') procurar: ''Feature require:'' em: ''*.st'''.
exemplo value: '4. HTTP + JSON: o campo v de cada item de uma API local'
	value: '((ImperiumHttp get: ''http://127.0.0.1:47341/json'') json em: ''itens'') valores: ''v'''.
exemplo value: '5. As 3 primeiras linhas do .md mais recente da árvore'
	value: '(((ImperiumPasta em: ''G:\Meu Drive\Imperium'') todosOsArquivos: ''*.md'') recentes: 1) first primeiras: 3'.
exemplo value: '6. Resumo de uma árvore inteira (pacotes do Cuis)'
	value: '(ImperiumPasta em: ''' , cuis , ''') resumoArvore'.
exemplo value: '7. Bash: saída grande resumida (contagem, começo e fim)'
	value: '(ImperiumBash rodar: ''seq 1 300000'') resumo'.

"medições"
pasta := base , '\medicao'.
pequeno := A em: pasta , '\pequeno ç.txt'.
pequeno existe ifFalse: [pequeno gravar: ((1 to: 20) inject: '' into: [:acc :i | acc , 'linha ' , i printString , ' ação' , (String with: Character lf)])].
g := A em: pasta , '\grande.txt'.
g existe ifFalse: [ | ws |
	ws := WriteStream on: String new.
	1 to: 50000 do: [:i | ws nextPutAll: 'linha '; nextPutAll: i printString; space; nextPutAll: (String new: 60 withAll: $x); nextPut: Character lf].
	g gravar: ws contents].
textoJson := J escrever: ((1 to: 2000) collect: [:i | OrderedDictionary new at: 'id' put: i; at: 'nome' put: 'item ção ' , i printString; at: 'v' put: i / 3.0; yourself]).
mede value: 'ImperiumBash rodar: echo' value: 10 value: [B rodar: 'echo oi'].
mede value: 'ImperiumPowerShell rodar: Write-Output' value: 5 value: [PS rodar: 'Write-Output oi'].
mede value: 'ImperiumArquivo texto (pequeno, 20 linhas)' value: 50 value: [pequeno texto].
mede value: 'ImperiumArquivo existe + tamanho + data' value: 50 value: [pequeno existe. pequeno tamanho. pequeno data].
mede value: 'ImperiumArquivo contaLinhas (3,5 MB, 50.000 linhas)' value: 5 value: [g contaLinhas].
mede value: 'ImperiumArquivo linhas (3,5 MB)' value: 3 value: [g linhas].
mede value: 'ImperiumArquivo procurar: (3,5 MB)' value: 5 value: [g procurar: 'linha 43210 '].
mede value: 'ImperiumArquivo primeiras: 5 (3,5 MB)' value: 20 value: [g primeiras: 5].
mede value: 'ImperiumArquivo ultimas: 5 (3,5 MB)' value: 20 value: [g ultimas: 5].
mede value: 'ImperiumArquivo gravar:substituindo: (1 KB, local)' value: 20 value: [(A em: pasta , '\gravado.txt') gravar: (String new: 1000 withAll: $a) substituindo: true].
mede value: 'ImperiumPasta arquivos (Drive G:, raiz do Imperium)' value: 10 value: [(P em: (Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium'])) arquivos].
mede value: 'ImperiumPasta todosOsArquivos (pacotes do Cuis, local)' value: 3 value: [(P em: cuis) todosOsArquivos].
mede value: 'ImperiumPasta resumoArvore (Drive G:, Imperium)' value: 3 value: [(P em: (Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium'])) resumoArvore].
mede value: 'ImperiumHttp get (127.0.0.1)' value: 20 value: [H get: url , '/json'].
mede value: 'ImperiumHttp post json (127.0.0.1)' value: 20 value: [H post: url , '/eco' json: #(1 2 3)].
mede value: 'ImperiumHttp get https://example.com' value: 3 value: [H get: 'https://example.com'].
mede value: 'ImperiumJson ler (pequeno)' value: 200 value: [J ler: '{"a":{"b":[10,{"c":"fim"}]},"t":"ação"}'].
mede value: 'ImperiumJson ler (' , (T tamanhoLegivel: textoJson size) , ', 2.000 objetos)' value: 3 value: [J ler: textoJson].
mede value: 'ImperiumJson escrever (2.000 objetos)' value: 3 value: [J escrever: (J ler: textoJson) dado].
mede value: 'ImperiumJson em: a.b.1.c' value: 500 value: [(J ler: '{"a":{"b":[10,{"c":"fim"}]}}') em: 'a.b.1.c'].
srv ifNotNil: [srv parar].
anota value: 'servidor fechado: ' , srv printString.
Smalltalk quitPrimitive: 0
