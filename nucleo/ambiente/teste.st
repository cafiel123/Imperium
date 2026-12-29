"Teste da família Ambiente: RAM e processos, vigia (com processos de mentira), janela, Chrome dos agentes na área invisível, Agendador
 (leitura e planos sobre XML de ensaio, executor de mentira) e fila de scripts. FALHA 0 = aprovado.
 Antes: carrega.st. Uso (cópia da imagem no ar): imperium.sh -bruto -max 0 -t 400 -f teste.st
 Grava só em %LOCALAPPDATA%\imperium_trabalho\imperium_inc\W20\teste\<rodada>. O Agendador só é lido; processo encerrado, só o que o próprio teste abriu;
 janela de teste, só na área de trabalho invisível."
| base ok falha linhas teste lf igual x y r ler sint p v seq n erroDe xmlDe mesmas copia norma exe c arvorePids cpus pid hora alvoCpu ps quadro real |
lf := String with: Character lf.
base := (ImperiumWin32 variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_inc\W20\teste\' , ((DateAndTime now printString copyFrom: 1 to: 19) copyReplaceAll: ':' with: '-').
ImperiumCaminho garantePasta: base , '\xml'.
ok := 0. falha := 0. linhas := OrderedCollection new.
teste := [:nome :bloco | | z |
	z := [bloco value] on: Error do: [:e | e return: 'erro: ' , e description].
	z == true ifTrue: [ok := ok + 1. linhas add: 'ok ' , nome] ifFalse: [falha := falha + 1. linhas add: 'FALHA ' , nome , ': ' , (ImperiumNome curto: z asString em: 600)]].
igual := [:a :b | a = b ifTrue: [true] ifFalse: ['veio [' , a asString , '] esperado [' , b asString , ']']].
mesmas := [:a :b | | sa sb |
	sa := a asArray reject: [:l | b includes: l]. sb := b asArray reject: [:l | a includes: l].
	(sa isEmpty and: [sb isEmpty and: [a size = b size]]) ifTrue: [true] ifFalse: ['só aqui ' , sa printString , ' só no antigo ' , sb printString , ' tamanhos ' , a size printString , ' e ' , b size printString]].
ler := [:nome | (ImperiumArquivo em: base , '\' , nome) linhas].
erroDe := [:bloco | [bloco value. 'sem erro'] on: ImperiumErro do: [:e | e return: e messageText]].

"---------- insumos ----------"
xmlDe := [:nome :gatilhos :acao |
	'<?xml version="1.0" encoding="UTF-16"?><Task version="1.3" xmlns="http://schemas.microsoft.com/windows/2004/02/mit/task"><RegistrationInfo><URI>\' , nome , '</URI></RegistrationInfo><Settings><Enabled>true</Enabled></Settings><Triggers>' , gatilhos , '</Triggers><Actions><Exec>' , acao , '</Exec></Actions></Task>'].
c := '<Command>powershell</Command><Arguments>-File "C:\exemplo\roda_a_1.ps1" -X "a &amp; b" -Cli claude</Arguments>'.
sint := {
	{'T1 semanal sab e dom'. '<CalendarTrigger><StartBoundary>2026-10-04T08:15:00</StartBoundary><ScheduleByWeek><WeeksInterval>1</WeeksInterval><DaysOfWeek><Sunday /><Monday /><Wednesday /><Saturday /></DaysOfWeek></ScheduleByWeek></CalendarTrigger>'. c}.
	{'T2 quinzenal com sab'. '<CalendarTrigger><StartBoundary>2026-10-09T08:15:00-03:00</StartBoundary><ScheduleByWeek><WeeksInterval>2</WeeksInterval><DaysOfWeek><Friday /><Saturday /></DaysOfWeek></ScheduleByWeek></CalendarTrigger>'. '<Command>C:\Windows\System32\conhost.exe</Command><Arguments>--headless powershell.exe -File "C:\exemplo\roda_b.ps1" -Cli claude</Arguments>'}.
	{'T3 logon, boot, unico'. '<LogonTrigger><Enabled>true</Enabled></LogonTrigger><BootTrigger /><TimeTrigger><StartBoundary>2026-12-30T23:40:00Z</StartBoundary></TimeTrigger>'. '<Command>cmd.exe</Command><Arguments>/c claude</Arguments>'}.
	{'T4 mensal'. '<CalendarTrigger><StartBoundary>2026-10-04T06:00:00</StartBoundary><ScheduleByMonth><DaysOfMonth><Day>1</Day></DaysOfMonth><Months><January /></Months></ScheduleByMonth></CalendarTrigger>'. '<Command>powershell.exe</Command><Arguments>-File "C:\exemplo\outra.ps1" -Cli claude</Arguments>'}.
	{'T5 repete 1h30 e diario'. '<TimeTrigger><Repetition><Interval>PT1H30M</Interval></Repetition><StartBoundary>2026-10-04T06:00:00.123-03:00</StartBoundary><Enabled>false</Enabled></TimeTrigger><CalendarTrigger><StartBoundary>2026-10-04T05:05:00-03:00</StartBoundary><ScheduleByDay><DaysInterval>1</DaysInterval></ScheduleByDay></CalendarTrigger>'. '<Command>PowerShell.exe</Command><Arguments>-File C:\EXEMPLO\CLAUDE_RODA_X.PS1</Arguments><WorkingDirectory>C:\exemplo</WorkingDirectory>'}.
	{'T6 sem claude'. '<CalendarTrigger><StartBoundary>2026-10-04T05:05:00-03:00</StartBoundary><ScheduleByDay><DaysInterval>1</DaysInterval></ScheduleByDay></CalendarTrigger>'. '<Command>notepad.exe</Command>'}}.
sint do: [:s | ImperiumAgendador gravaXml: (xmlDe value: s first value: s second value: s third) em: base , '\xml\' , s first , '.xml'].
seq := #(50 77 77 77 75 74 72.9 81 81 81 50 79.2 79.4 50 90 90 90 90 90 90 90 90 90 90 90 90 90 90 90 90 90 90 90 90 90 90 90 71 76 73 72 77 77 77 77 80 80 80 80 80 80 80 80 80 80 80 80 80 80 80 80 80 80 80 80 80 80 80 80 80 80 80 80 80 80 80 80 80 80 80 80 80 80 80 80 72).
cpus := #(50 50 50 50 96.5 88.5 90.5 92.5 94.5 96.5 88.5 90.5 92.5 94.5 96.5 88.5 90.5 92.5 94.5 96.5 88.5 40 40 40 40 40 85.5 85.5 85.5 85.5 85.5 85.5 85.5 85.5 85.5 85.5 85.5 85.5 85.5 85.5 85.5 85.5 85.5 85.5 85.5 99 99 99 99 99 99 99 99 99 99 99 99 99 99 99 99 30 30 30 30 30 30 30 30 30 30 83 83 83 83 83 83 83 83 83 83 83 83 83 83 83).
ps := #(
	(101 'accoreconsole.exe' 200 5 'accoreconsole /s x.scr') (102 'AcCoreConsole.exe' 900 -5 'velho demais') (103 'acad.exe' 950 5 'acad.exe /nologo') (104 'python.exe' 3584 5 'python inventario.py')
	(105 'acad.exe' 940 5 '"C:\x\acad.exe" /AUTOMATION') (106 'Squeak.exe' 800 5 'Squeak.exe "C:\Cuis\CuisImage\Imperium.image"') (107 'Squeak.exe' 810 5 'Squeak.exe "C:\Cuis\CuisImage\inc_W99.image" -s x')
	(108 'python.exe' 700 5 'python mcp_servidor\servidor.py') (109 'msedge.exe' 600 5 'msedge --type=renderer') (110 'msedge.exe' 610 5 'msedge --Headless --type=gpu') (111 'pdftoppm.exe' 50 5 'pdftoppm')
	(112 'pythonw.exe' 60 5 '') (113 'Squeak.exe' 820 5 'Squeak.exe "C:\inc_pasta\Imperium.image"') (114 'chrome.exe' 5000 5 'chrome') (115 'Squeak.exe' 830 5 'Squeak.exe "C:\inc_x\cad_1.image"')
	(116 'ODAFileConverter.exe' 70 5 'oda') (117 'python.exe' 3100 -1 'python antigo.py') (118 'acad.exe' 5 5 'acad -Embedding') (119 'Squeak.exe' 6 5 'Squeak.exe "C:\a\imperium_valida_3.image"')).
(ImperiumArquivo em: base , '\um.ps1') gravar: 'param([switch]$Forcar) "um $Forcar" | Out-File -Append "$PSScriptRoot\rodou.txt"'.
(ImperiumArquivo em: base , '\dois.ps1') gravar: 'param([switch]$Forcar) "dois $Forcar" | Out-File -Append "$PSScriptRoot\rodou.txt"; exit 3'.

"---------- RAM e processos ----------"
teste value: 'padrões do vigia e da RAM (alerta 76, corte 79, teto 80, CPU 80)' value: [
	v := ImperiumVigiaDeRam new printString.
	(ImperiumRam teto = 80 and: [ImperiumRam cpuMax = 80 and: [v = 'ImperiumVigiaDeRam alerta 76 %, corte 79 %, CPU 80 %, ensaio']]) or: [v]].
teste value: 'ImperiumRam status: RAM e CPU numa linha; CPU de 0 a 100' value: [
	x := ImperiumRam status. y := ImperiumRam cpu: 1000.
	((x beginsWith: 'RAM ') and: [(x includesSubString: ' | teto 80 % | ') and: [(x endsWith: ' % (maximo 80 %)') and: [y between: 0 and: 100]]]) or: [x , ' ' , y printString]].
teste value: 'ImperiumRam topo: 12 linhas em ordem, soma dos mesmos processos' value: [
	x := ImperiumRam topo. y := x coluna: 'MB'. x size = 12 and: [(2 to: 12) allSatisfy: [:i | (y at: i - 1) >= (y at: i)]]].
teste value: 'ImperiumRam espera: LIVRE e NAO BAIXOU' value: [
	x := ImperiumRam espera: 101. y := ImperiumRam espera: 0 segundos: 1.
	((x beginsWith: 'LIVRE: RAM ') and: [y beginsWith: 'NAO BAIXOU em 1 s: RAM ']) or: [x , ' / ' , y]].
teste value: 'ImperiumRam espera: volta quando baixa' value: [
	x := {80. 70. 61} readStream.
	(ImperiumRam espera: 62 segundos: 10 leitor: [ImperiumRam total: 100 * 1073741824 livre: (100 - x next) * 1073741824] cpu: [20] pausa: 10) beginsWith: 'LIVRE: RAM 61,0 %'].

"---------- vigia ----------"
n := -1.
v := ImperiumVigiaDeRam new leitor: [n := n + 1. ImperiumRam total: 17179869184 livre: 17179869184 * (100 - (seq at: n + 1)) / 100] relogio: [n < 30 ifTrue: [8 * n] ifFalse: [240 + (20 * (n - 30))]]
	processos: [n >= 45 ifTrue: [ImperiumLista new] ifFalse: [ImperiumLista de: (ps collect: [:q | ImperiumProcessoVivo nome: q second pid: q first criado: q fourth privadoMb: q third linha: q last cpu: (n >= 30 ifTrue: [200 - q first] ifFalse: [q first - 100]) * n])]]; desde: 0; leitorDeCpu: [cpus at: n + 1]; yourself.
x := OrderedCollection new.
seq do: [:s | x addAll: v passo].
teste value: 'vigia: ' , seq size printString , ' leituras simuladas dão todas as falas (pausa, retomada, alerta, corte, acima)' value: [
	y := x collect: [:l | (l copyReplaceAll: 'ENSAIO, nada encerrado: ' with: '') copyReplaceAll: 'ENSAIO, nada pausado: ' with: ''].
	(y size > 20 and: [#('PAUSA CPU' 'RETOMADO' 'CPU ALTA' 'ALERTA' 'NORMAL' 'CORTE: ' 'CORTE POR' 'ACIMA') allSatisfy: [:q | y anySatisfy: [:l | l beginsWith: q]]]) or: [y asArray printString]].
teste value: 'vigia: ensaio não encerra processo de verdade' value: [
	pid := ImperiumJanela lanca: 'python -I -c "import subprocess,sys,time; subprocess.Popen([sys.executable,''-I'',''-c'',''import time; time.sleep(90)'']); time.sleep(90)"' area: 'ImperiumOculto'.
	(Delay forSeconds: 2) wait.
	v := ImperiumVigiaDeRam new alerta: 0 corte: 0; soPids: {pid}; yourself.
	v passo. y := v passo.
	((y last beginsWith: 'ENSAIO, nada encerrado: CORTE: ') and: [(ImperiumProcessoVivo comPid: pid) notNil]) or: [y texto]].
teste value: 'vigia: valendo encerra o processo de mentira e o filho dele, e só eles' value: [
	p := ImperiumProcessoVivo comPid: pid. arvorePids := p arvore collect: [:q | q pid].
	v := ImperiumVigiaDeRam new alerta: 0 corte: 0; soPids: {pid}; valendo; log: base , '\vigia.log'; yourself.
	v passo. y := v passo.
	(arvorePids size >= 2 and: [p noAr not and: [(ImperiumProcessoVivo agora anySatisfy: [:q | arvorePids includes: q pid]) not and: [
		(y last includesSubString: 'encerrado python.exe pid ' , pid printString) and: [(y last includesSubString: 'falhou') not and: [
		(ImperiumArquivo em: base , '\vigia.log') contaLinhas = 2]]]]]) or: [arvorePids asArray printString , ' ' , y texto]].
teste value: 'vigia: valendo pausa por CPU um processo de mentira, e só ele, e depois o retoma' value: [ | gasta parado solto antesDaPausa arq |
	pid := ImperiumJanela lanca: 'python -I -c "exec(chr(10).join([''import time'',''f=time.time()+60'',''while time.time()<f: pass'']))"' area: 'ImperiumOculto'.
	(Delay forSeconds: 1) wait.
	arq := base , '\suspensos.txt'. hora := 0.
	gasta := [ | a b | a := (ImperiumProcessoVivo comPid: pid) cpuSegundos. (Delay forSeconds: 1) wait. b := (ImperiumProcessoVivo comPid: pid) cpuSegundos. b - a].
	antesDaPausa := gasta value.
	v := ImperiumVigiaDeRam new alerta: 101 corte: 101; soPids: {pid}; suspensosEm: arq; leitorDeCpu: [95]; valendo; yourself.
	v leitor: [ImperiumRam agora] relogio: [hora] processos: [ImperiumProcessoVivo agora].
	y := OrderedCollection new.
	5 timesRepeat: [y addAll: v passo. (Delay forMilliseconds: 200) wait].
	parado := gasta value. alvoCpu := (ImperiumArquivo em: arq) linhas asArray.
	hora := 20. v leitorDeCpu: [10]. y addAll: v passo.
	solto := gasta value.
	((y size = 2 and: [(y first = ('PAUSA CPU: media 95 %: suspenso por 20 s python.exe pid ' , pid printString)) and: [(y last beginsWith: 'RETOMADO: pid ' , pid printString) and: [
		antesDaPausa > 0.3 and: [parado < 0.05 and: [solto > 0.3 and: [alvoCpu = {pid printString} and: [(ImperiumCaminho existe: arq) not]]]]]]])
		or: [{y asArray. antesDaPausa asFloat. parado asFloat. solto asFloat. alvoCpu} printString])].
teste value: 'vigia: solta e ImperiumRam retomaDe: soltam o que ficou pausado; ensaio não pausa' value: [ | gasta a b d arq |
	arq := base , '\suspensos2.txt'. hora := 0.
	gasta := [ | p1 p2 | p1 := (ImperiumProcessoVivo comPid: pid) cpuSegundos. (Delay forSeconds: 1) wait. p2 := (ImperiumProcessoVivo comPid: pid) cpuSegundos. p2 - p1].
	copia := [ImperiumVigiaDeRam new alerta: 101 corte: 101; soPids: {pid}; suspensosEm: arq; leitorDeCpu: [95]; leitor: [ImperiumRam agora] relogio: [hora] processos: [ImperiumProcessoVivo agora]; yourself].
	v := copia value. 5 timesRepeat: [v passo. (Delay forMilliseconds: 200) wait]. a := gasta value.
	v := copia value valendo; yourself. 5 timesRepeat: [v passo. (Delay forMilliseconds: 200) wait]. b := gasta value.
	x := ImperiumRam retomaDe: {arq}. d := gasta value.
	y := v solta.
	(ImperiumProcessoVivo comPid: pid) encerraArvoreValendo.
	(a > 0.3 and: [b < 0.05 and: [x = {pid} and: [d > 0.3 and: [y = pid and: [(erroDe value: [(ImperiumProcessoVivo comPid: ImperiumWin32 idDoProcessoAtual) suspendeValendo]) includesSubString: 'própria imagem']]]]])
		or: [{a asFloat. b asFloat. x. d asFloat. y} printString]].
teste value: 'encerraArvoreValendo: powershell de mentira; recusa a própria imagem' value: [
	pid := ImperiumJanela lanca: 'powershell -NoProfile -Command Start-Sleep 90' area: 'ImperiumOculto'.
	p := ImperiumProcessoVivo comPid: pid. x := p noAr. p encerraArvoreValendo.
	(x and: [p noAr not and: [(erroDe value: [(ImperiumProcessoVivo comPid: ImperiumWin32 idDoProcessoAtual) encerraArvoreValendo]) includesSubString: 'própria imagem']])].

"---------- janela ----------"
teste value: 'ImperiumJanelaAberta confere: nenhuma janela' value: [x := ImperiumJanelaAberta confere: 'zz nada zz'. (x beginsWith: 'NENHUMA janela') or: [x]].
exe := base , '\chrome_teste_w20.exe'.
r := ImperiumPowerShell new limite: 60; rodar: 'Add-Type -OutputType WindowsApplication -ReferencedAssemblies System.Windows.Forms -OutputAssembly "' , exe , '" -TypeDefinition ''
using System.Windows.Forms; public class P { public static void Main() { var f = new Form(); f.Text = "Janela de TESTE W20 - ação"; var t = new Timer(); t.Interval = 9000; t.Tick += (a, b) => Application.Exit(); t.Start(); Application.Run(f); } }'''.
copia := [ImperiumChromeDosAgentes new programa: exe pasta: base , '\User Data Teste' area: 'ImperiumOculto'; yourself].
teste value: 'Chrome: as cinco opções, com a pasta de dados própria' value: [
	y := ImperiumChromeDosAgentes new opcoes. (y size = 5 and: [(y first beginsWith: '--user-data-dir=') and: [y first includesSubString: 'User Data']]) or: [y printString]].
teste value: 'Chrome: ensaio não abre; valendo abre na área invisível; aberto não abre de novo' value: [ | a b d e |
	r ok ifFalse: [r erro] ifTrue: [
		a := copia value abre. b := copia value processo isNil.
		d := copia value minimizado; valendo; abre. (Delay forSeconds: 2) wait.
		e := copia value valendo; abre.
		((a beginsWith: 'ENSAIO, nada aberto') and: [b and: [(d beginsWith: 'Chrome dos agentes aberto com: ') and: [e = 'Chrome dos agentes ja aberto com as opcoes.']]])
			or: [a , ' / ' , b printString , ' / ' , d , ' / ' , e]]].
teste value: 'Chrome: agentesRodando acha rodada e claude --chrome (powershell de mentira com esses textos na linha)' value: [ | dois |
	dois := {'# roda_teste_w.ps1'. '# C:\x\claude.exe -p oi --chrome'} collect: [:t | ImperiumJanela lanca: 'powershell -NoProfile -Command Start-Sleep 60 ' , t area: 'ImperiumOculto'].
	x := ImperiumChromeDosAgentes new agentesRodando collect: [:q | q pid].
	dois do: [:q | (ImperiumProcessoVivo comPid: q) encerraArvoreValendo].
	(dois allSatisfy: [:q | x includes: q]) or: [x printString]].
teste value: 'janela de teste: processo, título e minimizada, só na área invisível' value: [
	x := (ImperiumJanelaAberta em: 'ImperiumOculto') select: [:j | j titulo = 'Janela de TESTE W20 - ação'].
	(x size = 1 and: [x first processo = 'chrome_teste_w20' and: [x first minimizada and: [(ImperiumJanelaAberta contendo: 'teste w20') isEmpty]]]) or: [x texto]].
copia value processo ifNotNil: [:q | q encerraArvoreValendo].

"---------- Agendador ----------"
quadro := ImperiumLista de: (((ImperiumListagem filhosDe: base , '\xml') collect: [:i | ImperiumTarefa arquivo: i caminho])).
teste value: 'tarefas de verdade: nome, estado e quantidade = Get-ScheduledTask' value: [
	x := (ImperiumProcesso powershell: 'Get-ScheduledTask | Where-Object { $_.TaskPath -notlike "\Microsoft\*" } | ForEach-Object { $_.TaskPath + $_.TaskName + "|" + [int]$_.State }') linhas.
	mesmas value: ((ImperiumAgendador tarefas) collect: [:t | t caminho , '|' , ((#('desconhecido' 'desabilitada' 'na fila' 'pronta' 'rodando') indexOf: t estado) - 1) printString]) value: x].
real := ImperiumAgendador tarefas detect: [:t | t caminho = ('\' , t nome)] ifNone: [nil].
teste value: 'XML de uma tarefa = Export-ScheduledTask (a primeira da raiz, se houver)' value: [
	real isNil ifTrue: [true] ifFalse: [
		x := (ImperiumProcesso powershell: 'Export-ScheduledTask -TaskName ' , (ImperiumAgendador cita: real nome)) linhas.
		mesmas value: (ImperiumTexto linhasDeTexto: real xml) value: (x reject: [:l | l isEmpty])]].
x := ImperiumAgendador diasUteisDe: (quadro select: [:t | t ehDeAgente]).
teste value: 'diasUteis: o Windows aceita todos os XML novos e recusa um torto' value: [
	y := x valida. (y == true and: [(ImperiumAgendador valida: '<Task><x/></Task>') isString]) or: [y]].
teste value: 'diasUteis: depois da mudança nada mais dispara no fim de semana e a 2ª passada não muda nada' value: [
	y := x mudancas collect: [:m | ImperiumTarefa xml: m xmlNovo].
	((y noneSatisfy: [:t | t rodaNoFimDeSemana]) and: [(ImperiumAgendador diasUteisDe: y) mudancas isEmpty and: [x mudancas notEmpty]]) or: [x mudancas size]].
teste value: 'diasUteis: quinzenal guarda a data de início e gatilho desligado continua desligado' value: [
	((x mudancas detect: [:m | m tarefa nome beginsWith: 'T2']) xmlNovo includesSubString: '<StartBoundary>2026-10-09T08:15:00-03:00</StartBoundary>')
		and: [(x mudancas detect: [:m | m tarefa nome beginsWith: 'T5']) xmlNovo includesSubString: '<Enabled>false</Enabled>']].
teste value: 'semJanela sobre os XML de ensaio: o Windows aceita os novos' value: [
	y := ImperiumAgendador semJanelaDe: quadro. (y mudancas notEmpty and: [y valida == true]) or: [y valida printString]].
teste value: 'confere: aponta fim de semana e janela' value: [
	x := quadro detect: [:t | t nome beginsWith: 'T5']. x problemas = #('roda no fim de semana' 'abre janela') and: [(quadro detect: [:t | t nome beginsWith: 'T4']) problemas = #('abre janela')]].
teste value: 'pausar e reativar: as tarefas de agente; comandos sem erro de sintaxe' value: [
	x := ImperiumAgendador pausar.
	(ImperiumAgendador pausar gravaEm: base , '\pausa'). (ImperiumAgendador reativar gravaEm: base , '\reativa').
	r := ImperiumProcesso powershell: '$e=$null; foreach($a in ''pausa'',''reativa''){ $f="' , base , '\$a\aplica.ps1"; if (Test-Path $f) { [void][Management.Automation.Language.Parser]::ParseFile($f,[ref]$null,[ref]$e); $e.Count } else { 0 } }'.
	((ImperiumAgendador nomesDosAgentes = (ImperiumAgendador agentes collect: [:t | t nome]) asArray) and: [r linhas asArray = #('0' '0') and: [
		x mudancas size = ((ImperiumAgendador agentes count: [:t | t ativa]) + ((ImperiumAgendador agentes anySatisfy: [:t | t ativa]) ifTrue: [1] ifFalse: [0]))]]) or: [r saida , r erro , x texto]].
teste value: 'aplicaCom: em ensaio não grava; valendo confere, guarda o antes e manda os comandos (executor de mentira)' value: [ | mandados plano a b |
	real isNil ifTrue: [true] ifFalse: [
	mandados := OrderedCollection new.
	plano := ImperiumPlanoDeTarefas titulo: 'ensaio' mudancas: {(ImperiumMudancaDeTarefa tarefa: real linhas: #('x')) xmlNovo: real xml}.
	plano executor: [:cmd | mandados add: cmd].
	a := plano aplicaCom: base , '\plano'.
	b := mandados isEmpty and: [(ImperiumCaminho existe: base , '\plano') not].
	plano valendo; aplicaCom: base , '\plano'.
	((a beginsWith: 'ENSAIO') and: [b and: [mandados size = 1 and: [(mandados first beginsWith: 'Register-ScheduledTask -TaskPath ''\'' -TaskName ' , (ImperiumAgendador cita: real nome)) and: [
		(ImperiumTarefa arquivo: ((ImperiumMudancaDeTarefa tarefa: real linhas: #()) arquivo: 'antes' em: base , '\plano')) xml = real xml]]]]) or: [a , mandados asArray printString]]].
teste value: 'aplicaCom: recusa se a tarefa mudou depois da leitura' value: [ | plano velha |
	real isNil ifTrue: [true] ifFalse: [
	velha := ImperiumTarefa xml: real xml , (String with: Character lf).
	plano := ImperiumPlanoDeTarefas titulo: 'ensaio' mudancas: {(ImperiumMudancaDeTarefa tarefa: velha linhas: #('x')) xmlNovo: real xml}.
	plano executor: [:cmd | self error: 'não era para mandar']; valendo.
	(erroDe value: [plano aplicaCom: base , '\plano2']) includesSubString: 'mudou no Agendador']].

"---------- fila ----------"
teste value: 'fila: ensaio não roda; valendo roda na ordem, com -Forcar, e registra o código de saída' value: [ | rodou |
	rodou := [:q | (ImperiumCaminho existe: q) ifTrue: [(ImperiumArquivo em: q) linhas asArray] ifFalse: [#()]].
	x := (ImperiumFilaSequencial scripts: {base , '\um.ps1'. base , '\dois.ps1'}) trava: base , '\nada.lock'; log: base , '\fila_nova.log'; yourself.
	y := x roda. "ensaio"
	((y beginsWith: 'ENSAIO, nada rodado') and: [(rodou value: base , '\rodou.txt') isEmpty]) ifFalse: [y] ifTrue: [
		y := (x valendo; roda) collect: [:l | l copyFrom: 21 to: l size].
		(y first = 'trava livre' and: [y last = '=== fila concluida ===' and: [(y anySatisfy: [:l | (l beginsWith: 'fim ') and: [l endsWith: 'dois.ps1 (codigo 3)']]) and: [
			(rodou value: base , '\rodou.txt') = #('um True' 'dois True') and: [(ImperiumArquivo em: base , '\fila_nova.log') contaLinhas = 6]]]]) or: [y printString]]].
teste value: 'fila: trava que não sai é erro; comando para fora do servidor sem erro de sintaxe' value: [
	(ImperiumArquivo em: base , '\presa.lock') gravar: 'x'.
	y := erroDe value: [x trava: base , '\presa.lock'; limite: 5 trava: 1; roda].
	r := ImperiumFilaSequencial new comando. r := r copyFrom: (r indexOfSubCollection: '-Command "' startingAt: 1) + 10 to: r size - 1.
	(y beginsWith: 'a trava não saiu em 1 s') and: [
		(ImperiumProcesso powershell: '$e=$null; $null=[Management.Automation.Language.Parser]::ParseInput(' , (ImperiumAgendador cita: r) , ',[ref]$null,[ref]$e); $e.Count') linhas first = '0']].

linhas add: 'OK ' , ok printString , ' / FALHA ' , falha printString.
(ImperiumArquivo em: base , '\resultado.txt') gravar: (ImperiumTexto junta: linhas).
ImperiumTexto junta: ((linhas select: [:l | l beginsWith: 'FALHA']) , {linhas last})