"Seção do teste independente do agente T: ponte de processos. Avaliada pelo teste_independente.st (não roda sozinha)."
| V anota corta guarda teste confere igual ps achar req pedir st corpo ev toque abertaFecha marca tok porta srvPid base lf crlf tab r s0 s1 t res lista ecoExe decodifica bat erros h0 h1 e0 e1 perdas handlesExternos filho neto |
V := Smalltalk at: #ImperiumTV.
anota := V at: #anota. corta := V at: #corta. guarda := V at: #guarda. teste := V at: #teste. confere := V at: #confere.
igual := V at: #igual. ps := V at: #ps. achar := V at: #achar. req := V at: #req. pedir := V at: #pedir. st := V at: #st.
corpo := V at: #corpo. ev := V at: #ev. toque := V at: #toque. abertaFecha := V at: #abertaFecha. marca := V at: #marca.
tok := V at: #tok. porta := V at: #porta. srvPid := V at: #srvPid. base := V at: #base. lf := V at: #lf. crlf := V at: #crlf. tab := V at: #tab.
"---------- ponte de processos ----------"
ecoExe := base , '\ecoargs.exe'.
decodifica := [:texto | ((texto lines select: [:l | l notEmpty]) collect: [:l | | b64 by |
	b64 := l copyFrom: 2 to: l size - 1.
	by := b64 isEmpty ifTrue: [ByteArray new] ifFalse: [b64 base64Decoded asByteArray].
	by isEmpty ifTrue: [''] ifFalse: [CharacterSequence fromUtf8Bytes: by]]) asArray].
teste value: 'processo: argumentos com espaço, aspas, acento, emoji, %VAR%, & | ^ < >, quebra de linha, vazio, barras' value: false value: 30 value: [
	lista := {'a b'. 'aspas "duplas"'. 'aspas ''simples'''. 'ação ñ 漢 🙂'. '%PATH%'. 'a&b'. 'a|b'. 'a^b'. 'a<b>c'. 'linha1' , lf , 'linha2'. ''.
		'barra\'. 'fim com barra e espaço \'. '\\srv\x y\'. '"'. '\"'. 'tab' , tab , 'x'. '*'. '   '. 'a\\"b'}.
	r := (ImperiumProcesso programa: ecoExe argumentos: lista) executa.
	res := decodifica value: r saida.
	erros := OrderedCollection new.
	1 to: lista size do: [:k | (res size >= k and: [igual value: (res at: k) value: (lista at: k)]) ifFalse: [erros add: k]].
	confere value: (r codigo = lista size and: [res size = lista size and: [erros isEmpty]])
		value: r printString , '; ' , res size printString , ' de ' , lista size printString , ' argumentos voltaram; diferentes: ' , erros asArray printString].
bat := base , '\eco_T.bat'.
(ImperiumArquivo em: bat) gravar: '@echo off' , crlf , 'echo [%~1]' , crlf substituindo: true.
teste value: 'processo: argumento com & para um .bat não executa comando injetado (BatBadBut)' value: false value: 30 value: [
	r := (ImperiumProcesso programa: bat argumentos: #('a&echo.INJETADO_T')) executa.
	confere value: (r linhas includes: 'INJETADO_T') not value: r printString , '; saída: ' , (corta value: r saida)].
teste value: 'processo: argumento com aspas e & para um .bat não executa comando injetado' value: false value: 30 value: [
	r := (ImperiumProcesso programa: bat argumentos: #('x" & echo.INJETADO_T2 & "y')) executa.
	confere value: (r linhas anySatisfy: [:l | l withBlanksTrimmed = 'INJETADO_T2']) not value: r printString , '; saída: ' , (corta value: r saida)].
teste value: 'processo: saída de 1 MB inteira' value: false value: 60 value: [
	r := ImperiumProcesso bash: 'head -c 1048576 /dev/zero | tr ''\0'' x'.
	confere value: (r totalDeBytes = 1048576 and: [r saida size = 1048576]) value: r printString].
teste value: 'processo: saída de 10 MB sem travar (tubo cheio)' value: false value: 90 value: [
	r := ImperiumProcesso bash: 'head -c 10485760 /dev/zero | tr ''\0'' x'.
	confere value: (r totalDeBytes = 10485760 and: [r tempoEsgotado not and: [r duracaoMs < 30000]]) value: r printString].
teste value: 'processo: 10 MB só no erro-padrão, com código 3' value: false value: 90 value: [
	r := ImperiumProcesso bash: 'head -c 10485760 /dev/zero | tr ''\0'' e 1>&2; exit 3'.
	confere value: (r codigo = 3 and: [r saida isEmpty and: [r bytesErro size > 0 and: [r tempoEsgotado not]]])
		value: r printString , '; erro guardado: ' , r bytesErro size printString , ' bytes'].
teste value: 'processo: resumo (printString) de saída com só o erro-padrão cortado não diz "guardou 0 de 0 bytes"' value: false value: 60 value: [
	r := ImperiumProcesso bash: 'head -c 2000000 /dev/zero | tr ''\0'' e 1>&2'.
	confere value: (achar value: r printString value: 'guardou 0 de 0') not value: r printString].
teste value: 'processo: código de saída 7 (bash) e 259 (cmd, = STILL_ACTIVE)' value: false value: 30 value: [
	r := ImperiumProcesso bash: 'exit 7'.
	s0 := ImperiumProcesso cmd: 'exit 259'.
	confere value: (r codigo = 7 and: [s0 codigo = 259 and: [s0 tempoEsgotado not and: [s0 duracaoMs < 10000]]]) value: r printString , ' / ' , s0 printString].
teste value: 'processo: programa inexistente vira falha, sem exceção' value: false value: 20 value: [
	r := (ImperiumProcesso programa: 'imperium_t_programa_que_nao_existe' argumentos: #('x')) executa.
	s0 := (ImperiumProcesso programa: 'C:\nao\existe\imperium_t.exe' argumentos: #()) executa.
	confere value: (r falha notNil and: [r ok not and: [s0 falha notNil]]) value: r printString , ' / ' , s0 printString].
teste value: 'processo: diretório de trabalho inexistente vira falha' value: false value: 20 value: [
	r := (ImperiumProcesso programa: ecoExe argumentos: #('x')) diretorio: base , '\nao_existe_T'; executa.
	confere value: (r falha notNil and: [r ok not]) value: r printString].
teste value: 'processo: limite de tempo mata o filho E o neto (pids conferidos)' value: false value: 40 value: [
	r := (ImperiumProcesso programa: ecoExe argumentos: #('--neto-espera')) limite: 4; executa.
	t := r saida.
	filho := (((t copyAfter: $=) copyUpTo: $ ) select: [:c | c isDigit]) asNumber.
	neto := (((t copyAfterLast: $=) copyUpTo: Character lf) select: [:c | c isDigit]) asNumber.
	(Delay forMilliseconds: 300) wait.
	confere value: (r tempoEsgotado and: [r duracaoMs < 10000 and: [filho notNil and: [neto notNil
			and: [(ImperiumProcesso vivo: filho) not and: [(ImperiumProcesso vivo: neto) not]]]]])
		value: r printString , '; filho ' , filho printString , ' vivo? ' , (filho ifNotNil: [:x | (ImperiumProcesso vivo: x) printString]) ,
			'; neto ' , neto printString , ' vivo? ' , (neto ifNotNil: [:x | (ImperiumProcesso vivo: x) printString])].
teste value: 'processo: neto que segura o tubo depois de o filho sair é encerrado' value: false value: 40 value: [
	r := (ImperiumProcesso programa: ecoExe argumentos: #('--neto-sai')) limite: 5; executa.
	t := r saida.
	neto := (((t copyAfterLast: $=) copyUpTo: Character lf) select: [:c | c isDigit]) asNumber.
	(Delay forMilliseconds: 300) wait.
	confere value: (neto notNil and: [(ImperiumProcesso vivo: neto) not])
		value: r printString , ' (código ' , r codigo printString , ', tempoEsgotado ' , r tempoEsgotado printString , '); neto ' , neto printString ,
			' vivo? ' , (neto ifNotNil: [:x | (ImperiumProcesso vivo: x) printString])].
teste value: 'processo: saída sem fim (yes) com limite 2 s termina e devolve o que veio' value: false value: 30 value: [
	r := (ImperiumProcesso preparaBash: 'yes') limite: 2; executa.
	confere value: (r tempoEsgotado and: [r duracaoMs < 8000 and: [r totalDeBytes > 0]]) value: r printString].
teste value: 'processo: nenhuma janela de console (programa, cmd e PowerShell)' value: false value: 40 value: [
	r := (ImperiumProcesso programa: ecoExe argumentos: #('--janela')) executa.
	s0 := ImperiumProcesso cmd: '"' , ecoExe , '" --janela'.
	s1 := ImperiumProcesso powershell: '& ''' , ecoExe , ''' --janela'.
	confere value: ((achar value: r saida value: 'janela=0 ') and: [(achar value: s0 saida value: 'janela=0 ') and: [achar value: s1 saida value: 'janela=0 ']])
		value: 'programa: ' , r saida , ' | cmd: ' , s0 saida withBlanksTrimmed , ' | powershell: ' , s1 saida withBlanksTrimmed].
teste value: 'processo: cmd com & ^ %VAR% e aspas' value: false value: 30 value: [
	r := ImperiumProcesso cmd: 'echo a^&b& echo %OS%& echo "x y"'.
	confere value: (r linhas size = 3 and: [(r linhas at: 1) withBlanksTrimmed = 'a&b' and: [(r linhas at: 2) withBlanksTrimmed = 'Windows_NT' and: [(r linhas at: 3) withBlanksTrimmed = '"x y"']]])
		value: r printString , ': ' , r linhas printString].
handlesExternos := [(ps value: '$pp = (Get-CimInstance Win32_Process -Filter "ProcessId=$PID").ParentProcessId; (Get-Process -Id $pp).HandleCount') asNumber].
teste value: 'processo: 200 execuções seguidas sem perder saída e sem vazar handle' value: false value: 240 value: [
	(ImperiumProcesso programa: ecoExe argumentos: #('x')) executa.
	(Delay forMilliseconds: 300) wait.
	h0 := ImperiumProcesso handlesAbertos. e0 := handlesExternos value.
	perdas := 0.
	1 to: 200 do: [:k | | s |
		s := (ImperiumProcesso programa: ecoExe argumentos: #('x')) executa.
		(s saida = ('<eA==>' , lf) and: [s codigo = 1]) ifFalse: [perdas := perdas + 1]].
	(Delay forMilliseconds: 500) wait.
	Smalltalk garbageCollect.
	h1 := ImperiumProcesso handlesAbertos. e1 := handlesExternos value.
	confere value: (perdas = 0 and: [(h1 - h0) <= 10 and: [(e1 - e0) <= 10]])
		value: 'saídas perdidas ou erradas: ' , perdas printString , '; handles (ImperiumWin32) ' , h0 printString , ' -> ' , h1 printString ,
			'; handles do processo (Get-Process) ' , e0 printString , ' -> ' , e1 printString].

