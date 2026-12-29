"Teste da ponte de processos (Imperium-PonteProcesso.st) em imagem limpa.
 Uso: roda_cuis.ps1 -Script teste_processo.st -Imagem agente_X -Recriar [-Limite 300] [<ponte.st> [<resultado.txt> [<ajudante_teste.cs>]]]
 Grava uma linha por teste: 'ok nome: detalhe' ou 'FALHOU: nome: motivo'; a última é 'FIM: n falha(s)'.
 Sem Python como apoio (25/12/2026): o programa de teste é o ajudante_teste.exe, compilado pelo PowerShell (Add-Type) a partir
 do ajudante_teste.cs ao lado deste arquivo, em %LOCALAPPDATA%\imperium_trabalho\imperium_S. Python só aparece no teste da ilha
 (ImperiumProcesso python:), que é pulado se não houver python no PATH."
| args ponte saidaArq anota teste P W r texto lista esperado h0 h1 tempos pidNeto contador vigia pasta n hIni proc r2 sp exe aj fonte bat lf |
args := Smalltalk startUpScriptArguments.
ponte := args size >= 1 ifTrue: [args at: 1] ifFalse: [((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\pontes\Imperium-PonteProcesso.st')].
Utilities setAuthorName: 'Imperium Teste' initials: 'impT'.
Feature require: 'FFI'.
ChangeSet fileIn: ponte asFileEntry.
P := Smalltalk at: #ImperiumProcesso.
W := Smalltalk at: #ImperiumWin32.
pasta := (W variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_S'.
pasta asDirectoryEntry assureExistence.
saidaArq := (args size >= 2 ifTrue: [args at: 2] ifFalse: [pasta , '\resultado_teste_processo.txt']) asFileEntry.
saidaArq forceWriteStreamDo: [:s | s nextPutAll: 'teste_processo ' , Date today printString , ' ' , Time now printString; newLine].
anota := [:t | saidaArq appendStreamDo: [:s | s nextPutAll: t; newLine]].
lf := String with: Character lf.
teste := [:nome :bloco | | res |
	res := [bloco value] on: Error do: [:e | e return: 'FALHOU: erro Smalltalk: ' , e description].
	(res isString and: [res beginsWith: 'FALHOU'])
		ifTrue: [anota value: 'FALHOU: ' , nome , ': ' , (res copyFrom: 8 to: res size)]
		ifFalse: [anota value: 'ok ' , nome , ': ' , res asString]].
anota value: 'carregado: ' , ponte , ' (Undeclared: ' , (Smalltalk at: #Undeclared) keys asArray printString , ')'.

"programa de apoio: compilado uma vez por rodada"
aj := pasta , '\ajudante_teste.exe'.
fonte := args size >= 3 ifTrue: [args at: 3] ifFalse: [((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\pontes\ajudante_teste.cs')].
r := P powershell: 'if (Test-Path ''' , aj , ''') { Remove-Item ''' , aj , ''' -Force }; Add-Type -Path ''' , fonte , ''' -OutputAssembly ''' , aj , ''' -OutputType ConsoleApplication'.
anota value: 'apoio: ' , r printString , ' -> ' , aj asFileEntry exists printString.
(P programa: aj argumentos: #('sai' '0')) executa.
Smalltalk garbageCollect.
hIni := P handlesAbertos.

teste value: 'acento (saida e argumento, ida e volta)' value: [
	texto := 'ação é ç ü ñ Ø 漢字 🙂'.
	r := (P programa: aj argumentos: {'texto'. texto}) executa.
	(r ok and: [r linhas size = 2 and: [(r linhas at: 1) = texto and: [(r linhas at: 2) = texto]]])
		ifTrue: [r printString] ifFalse: ['FALHOU: ' , r printString , ' -> ' , r saida printString]].

teste value: 'argumentos com espaco e aspas' value: [
	lista := #('a b' 'c"d' 'e\' 'pasta com espaco\' 'f\"g' '' 'h\\ i' '"' 'x y "z"' 'ç 🙂').
	"o ajudante devolve cada argumento numa linha, em hexadecimal: compara item a item"
	r := (P programa: aj argumentos: (#('hex') , lista)) executa.
	esperado := lista collect: [:x | (W utf8De: x) inject: '' into: [:acc :b | acc , (String with: ('0123456789abcdef' at: b // 16 + 1) with: ('0123456789abcdef' at: b \\ 16 + 1))]].
	(r ok and: [r linhas asArray = esperado asArray])
		ifTrue: [r printString , ', ' , lista size printString , ' argumentos identicos']
		ifFalse: ['FALHOU: recebeu ' , r saida printString , ' linha ' , r linhaDeComando]].

teste value: 'codigo de saida diferente de zero' value: [
	r := (P programa: aj argumentos: #('sai' '7')) executa.
	(r codigo = 7 and: [r ok not]) ifTrue: [r printString] ifFalse: ['FALHOU: ' , r printString]].

teste value: 'saida de erro separada' value: [
	r := (P programa: aj argumentos: #('outerr')) executa.
	(r saida = ('para out' , lf) and: [r erro = ('para err' , lf)])
		ifTrue: [r printString] ifFalse: ['FALHOU: out=' , r saida printString , ' err=' , r erro printString]].

teste value: 'entrada (stdin) com acento' value: [
	texto := 'linha 1 ção' , lf , 'linha 2 漢'.
	r := (P programa: aj argumentos: #('copia')) entrada: texto; executa.
	r saida = texto ifTrue: [r printString] ifFalse: ['FALHOU: ' , r saida printString]].

teste value: 'entrada grande (300 KB) sem travar' value: [
	texto := String new: 300000 withAll: $a.
	r := (P programa: aj argumentos: #('conta')) entrada: texto; limite: 20; executa.
	(r ok and: [r saida = ('300000' , lf)]) ifTrue: [r printString] ifFalse: ['FALHOU: ' , r printString , ' ' , r saida printString]].

teste value: '200 KB de saida (e 100 KB de erro ao mesmo tempo)' value: [
	r := (P programa: aj argumentos: #('grande')) limite: 30; executa.
	(r ok and: [r linhas size = 2048 and: [r linhasDeErro size = 1024 and: [(r ultimas: 1) = ('02047' , (String new: 94 withAll: $x))]]])
		ifTrue: [r printString , ', ' , r bytesSaida size printString , ' bytes']
		ifFalse: ['FALHOU: ' , r printString]].

contador := 0.
vigia := [[contador < 100000] whileTrue: [(Delay forMilliseconds: 50) wait. contador := contador + 1]] newProcess.
vigia priority: Processor userSchedulingPriority; resume.
teste value: 'limite de 3 s (dorme 60), filho morto pelo pid' value: [
	r := (P programa: aj argumentos: #('dorme' '60')) limite: 3; executa.
	(r tempoEsgotado and: [(r duracao between: 2.9 and: 6) and: [(P vivo: r pid) not]])
		ifTrue: [r printString , ', pid ' , r pid printString , ' morto, outro processo da imagem andou ' , contador printString , ' passos de 50 ms']
		ifFalse: ['FALHOU: ' , r printString , ' vivo=' , (P vivo: r pid) printString]].
vigia terminate.

teste value: 'limite mata a arvore (cmd -> ajudante neto)' value: [
	r := (P preparaCmd: '"' , aj , '" pid') limite: 3; executa.
	pidNeto := (r linhas detect: [:l | l notEmpty and: [l first isDigit]] ifNone: ['0']) asNumber.
	(r tempoEsgotado and: [pidNeto > 0 and: [(P vivo: pidNeto) not and: [(P vivo: r pid) not]]])
		ifTrue: [r printString , ', cmd ' , r pid printString , ' e neto ' , pidNeto printString , ' mortos']
		ifFalse: ['FALHOU: ' , r printString , ' neto=' , pidNeto printString , ' saida=' , r saida printString]].

teste value: 'powershell' value: [
	r := P powershell: 'Write-Output ("ação " + (1+2)); [Console]::Error.WriteLine("aviso"); exit 3'.
	(r codigo = 3 and: [r saida = ('ação 3' , lf) and: [r erro = ('aviso' , lf)]])
		ifTrue: [r printString] ifFalse: ['FALHOU: ' , r printString , ' out=' , r saida printString , ' err=' , (r erro copyFrom: 1 to: (r erro size min: 200)) printString]].

teste value: 'bash (Git Bash)' value: [
	r := P bash: 'echo "ação $((1+2))"; echo err >&2; exit 4'.
	(r codigo = 4 and: [r saida = ('ação 3' , lf) and: [r erro = ('err' , lf)]])
		ifTrue: [r printString , ' (' , P caminhoDoBash , ')'] ifFalse: ['FALHOU: ' , r printString , ' out=' , r saida printString , ' err=' , r erro printString]].

teste value: 'cmd' value: [
	r := P cmd: 'echo ação& echo erro 1>&2& exit /b 5'.
	(r codigo = 5 and: [r saida = ('ação' , lf) and: [r erro withBlanksTrimmed = 'erro']])
		ifTrue: [r printString] ifFalse: ['FALHOU: ' , r printString , ' out=' , r saida printString , ' err=' , r erro printString]].

teste value: 'cmd com aspas, & e | dentro das aspas, ! e %VAR%' value: [
	r := (P preparaCmd: '"' , aj , '" texto "a&b|c ç !x!" & echo %IMPERIUM_X%') ambiente: (Dictionary new at: 'IMPERIUM_X' put: 'vê'; yourself); executa.
	(r ok and: [r linhas asArray allButFirst = #('a&b|c ç !x!' 'vê')])
		ifTrue: [r printString] ifFalse: ['FALHOU: ' , r printString , ' out=' , r saida printString , ' err=' , r erro printString]].

bat := pasta , '\eco_S.bat'.
bat asFileEntry forceWriteStreamDo: [:s | s nextPutAll: '@echo [%1]'; nextPut: Character cr; nextPut: Character lf].
teste value: '.bat com & no argumento: recusado antes de criar o processo (BatBadBut)' value: [
	r := (P programa: bat argumentos: #('a&echo INJETADO_S')) executa.
	r2 := (P programa: bat argumentos: #('x\" & echo INJETADO_S2')) executa.
	((r falha notNil and: [(r saida includesSubString: 'INJETADO') not]) and: [r2 falha notNil and: [(r2 saida includesSubString: 'INJETADO') not]])
		ifTrue: [r printString] ifFalse: ['FALHOU: ' , r printString , ' saida=' , r saida printString , ' / ' , r2 printString , ' ' , r2 saida printString]].
teste value: '.bat com argumento comum (espaco) roda' value: [
	r := (P programa: bat argumentos: #('a b')) executa.
	(r ok and: [r saida withBlanksTrimmed = '["a b"]']) ifTrue: [r printString , ' ' , r saida withBlanksTrimmed] ifFalse: ['FALHOU: ' , r printString , ' ' , r saida printString]].

teste value: 'sem janela (o filho nao tem janela de console)' value: [
	r := (P programa: aj argumentos: #('janela')) executa.
	r saida withBlanksTrimmed = '0' ifTrue: [r printString , ', GetConsoleWindow = 0'] ifFalse: ['FALHOU: janela ' , r saida printString]].

teste value: '20 execucoes seguidas (tempo e handles)' value: [
	(P programa: aj argumentos: #('sai' '0')) executa.
	Smalltalk garbageCollect.
	h0 := P handlesAbertos.
	n := 0.
	tempos := (1 to: 20) collect: [:i | | x | x := (P programa: aj argumentos: #('conta12')) executa. x ok ifFalse: [n := n + 1]. x duracaoMs].
	Smalltalk garbageCollect.
	h1 := P handlesAbertos.
	(n = 0 and: [(h1 - h0) <= 3])
		ifTrue: ['media ' , ((tempos inject: 0 into: [:a :b | a + b]) // 20) printString , ' ms (min ' , (tempos inject: tempos first into: [:a :b | a min: b]) printString , ', max ' , (tempos inject: 0 into: [:a :b | a max: b]) printString , '), handles da VM ' , h0 printString , ' -> ' , h1 printString]
		ifFalse: ['FALHOU: ' , n printString , ' execucoes falharam; handles ' , h0 printString , ' -> ' , h1 printString]].

teste value: 'diretorio de trabalho' value: [
	r := (P programa: aj argumentos: #('cwd')) diretorio: pasta; executa.
	r saida withBlanksTrimmed asLowercase = pasta asLowercase ifTrue: [r printString , ' ' , r saida withBlanksTrimmed] ifFalse: ['FALHOU: ' , r saida printString]].

teste value: 'variavel de ambiente extra (e as da VM herdadas)' value: [
	r := (P programa: aj argumentos: #('env' 'IMPERIUM_TESTE'))
		ambiente: (Dictionary new at: 'IMPERIUM_TESTE' put: 'valor com espaço ç'; yourself); executa.
	(r linhas asArray = #('valor com espaço ç' 'True')) ifTrue: [r printString] ifFalse: ['FALHOU: ' , r saida printString]].

teste value: 'programa inexistente' value: [
	r := (P programa: 'programa_que_nao_existe_xyz' argumentos: #('a')) executa.
	(r falha notNil and: [r ok not]) ifTrue: [r printString] ifFalse: ['FALHOU: ' , r printString]].

teste value: 'printOn: de uma linha; primeiras:/ultimas:' value: [
	r := (P programa: aj argumentos: #('conta12')) executa.
	texto := r printString.
	((texto beginsWith: 'ajudante_teste ok 0 em ') and: [(texto endsWith: ' s, 12 linhas') and: [(texto includes: Character lf) not
		and: [(r primeiras: 2) = ('0' , lf , '1') and: [(r ultimas: 1) = '11']]]])
		ifTrue: [texto] ifFalse: ['FALHOU: ' , texto printString]].

teste value: 'saida limitada (3 MB com maximo de 100 KB)' value: [
	r := (P programa: aj argumentos: #('linhas' '30000')) maximoDeBytes: 100000; limite: 30; executa.
	(r ok and: [r truncada and: [r bytesSaida size = 100000 and: [r totalDeBytes = (30000 * 101) and: [(r ultimas: 1) = ('029999' , (String new: 94 withAll: $y)) and: [(r printString includesSubString: 'truncada') and: [(r amostra occurrencesOf: Character lf) = 10]]]]]])
		ifTrue: [r printString] ifFalse: ['FALHOU: ' , r printString , ' total=' , r totalDeBytes printString , ' ult=' , (r ultimas: 1) printString]].

teste value: 'printOn: so o erro-padrao cortado diz o tamanho certo (nao "guardou 0 de 0")' value: [
	r := (P programa: aj argumentos: #('soerro' '200000')) maximoDeBytes: 1000; executa.
	texto := r printString.
	((texto includesSubString: 'guardou 0 de 0') not and: [texto includesSubString: 'erro truncado: guardou 1000 de 200001 bytes'])
		ifTrue: [texto] ifFalse: ['FALHOU: ' , texto]].

teste value: 'executavel por configuracao' value: [
	exe := P executavelPadrao: #powershell.
	P executavel: #powershell caminho: exe.
	r := P powershell: 'Write-Output 1'.
	P executavel: #powershell caminho: nil.
	(r ok and: [(r linhaDeComando includesSubString: exe) and: [(P executavel: #powershell) = exe]])
		ifTrue: [r printString , ', ' , exe , '; padroes: ' , P executaveis size printString , ' linguagens']
		ifFalse: ['FALHOU: ' , r linhaDeComando]].

teste value: 'duas execucoes ao mesmo tempo (pipes nao se misturam)' value: [
	r2 := nil.
	sp := [r2 := (P programa: aj argumentos: #('dorme' '2' 'longo')) executa] newProcess.
	sp priority: Processor userSchedulingPriority; resume.
	(Delay forMilliseconds: 300) wait.
	r := (P programa: aj argumentos: #('dorme' '0' 'curto')) executa.
	[r2 isNil] whileTrue: [(Delay forMilliseconds: 50) wait].
	(r ok and: [r2 ok and: [r duracaoMs < 1000 and: [r saida withBlanksTrimmed = 'curto' and: [r2 saida withBlanksTrimmed = 'longo']]]])
		ifTrue: ['curto ' , r printString , ' / longo ' , r2 printString]
		ifFalse: ['FALHOU: curto ' , r printString , ' longo ' , r2 printString]].

teste value: 'processo Smalltalk interrompido nao deixa orfao' value: [
	proc := (P programa: aj argumentos: #('dorme' '60')) limite: 60; yourself.
	sp := [proc executa] newProcess.
	sp priority: Processor userSchedulingPriority; resume.
	(Delay forMilliseconds: 800) wait.
	pidNeto := proc pid.
	sp terminate.
	(Delay forMilliseconds: 500) wait.
	(pidNeto notNil and: [(P vivo: pidNeto) not])
		ifTrue: ['pid ' , pidNeto printString , ' morto ao terminar o processo Smalltalk']
		ifFalse: ['FALHOU: pid ' , pidNeto printString , ' vivo']].

teste value: 'janela: filho e conhost sem janela (vistos da mesma area de trabalho)' value: [
	proc := P programa: aj argumentos: #('dorme' '3' 'MARCA_JANELA').
	sp := [proc executa] newProcess.
	sp priority: Processor userSchedulingPriority; resume.
	(Delay forMilliseconds: 1000) wait.
	r := P powershell: '$f=' , proc pid printString , '; $p=Get-Process -Id $f; $c=@(Get-CimInstance Win32_Process -Filter ("ParentProcessId=" + $f) | ForEach-Object { $h=(Get-Process -Id $_.ProcessId -ErrorAction SilentlyContinue).MainWindowHandle; "$($_.Name):$h" }); "filho=$($p.MainWindowHandle) " + ($c -join " ")'.
	[proc pid notNil and: [P vivo: proc pid]] whileTrue: [(Delay forMilliseconds: 100) wait].
	((r saida includesSubString: 'filho=0') and: [((r saida withBlanksTrimmed findTokens: ' ') detect: [:x | ((x endsWith: ':0') or: [x = 'filho=0']) not] ifNone: [nil]) isNil])
		ifTrue: [r saida withBlanksTrimmed]
		ifFalse: ['FALHOU: ' , r saida printString , ' ' , r erro printString]].

teste value: 'ilha Python (ImperiumProcesso python:), so se houver python no PATH' value: [
	(P localiza: 'python')
		ifNil: ['sem python no PATH: pulado']
		ifNotNil: [:py |
			r := P python: 'print(40 + 2)'.
			(r ok and: [r saida withBlanksTrimmed = '42']) ifTrue: [r printString] ifFalse: ['FALHOU: ' , r printString]]].

teste value: 'handles da VM na bateria inteira' value: [
	Smalltalk garbageCollect.
	h1 := P handlesAbertos.
	(h1 - hIni) <= 5 ifTrue: ['inicio ' , hIni printString , ' -> fim ' , h1 printString] ifFalse: ['FALHOU: inicio ' , hIni printString , ' -> fim ' , h1 printString]].

n := 0. saidaArq fileContents linesDo: [:l | (l beginsWith: 'FALHOU') ifTrue: [n := n + 1]].
anota value: 'FIM: ' , n printString , ' falha(s)'.
Smalltalk quitPrimitive: 0.
