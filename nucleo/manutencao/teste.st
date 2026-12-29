"Teste da família Manutenção: apoio (padrão, contagem, sorteio), leitura em fluxo de registros .jsonl de ensaio, mensagens digitadas,
 agilidade, mapa de disco e pastas temporárias paradas. FALHA 0 = aprovado.
 Antes: carrega.st. Uso (cópia da imagem no ar): imperium.sh -bruto -max 0 -t 400 -f teste.st
 Grava só em %LOCALAPPDATA%\imperium_trabalho\imperium_inc\W30\teste\<rodada>; os registros de conversa são montados aqui (nenhum registro real é lido)."
| base ok falha linhas teste igual r x y lf proj reg linha |
lf := String with: Character lf.
base := (ImperiumWin32 variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_inc\W30\teste\' , ((DateAndTime now printString copyFrom: 1 to: 19) copyReplaceAll: ':' with: '-').
ImperiumCaminho garantePasta: base.
ok := 0. falha := 0. linhas := OrderedCollection new.
teste := [:nome :bloco | | v |
	v := [bloco value] on: Error do: [:e | e return: 'erro: ' , e description].
	v == true ifTrue: [ok := ok + 1. linhas add: 'ok ' , nome] ifFalse: [falha := falha + 1. linhas add: 'FALHA ' , nome , ': ' , (ImperiumNome curto: v asString em: 300)]].
igual := [:a :b | a = b ifTrue: [true] ifFalse: ['[' , a printString , '] x [' , b printString , ']']].

"---------- apoio ----------"
teste value: 'ImperiumSorteioPython: o random do Python com semente 7' value: [igual value: (ImperiumSorteioPython semente: 7) sorteia value: 0.32383276483316237].
teste value: 'ImperiumPadrao todosEm:' value: [igual value: ((ImperiumPadrao de: 'REV ?(\d+)') todosEm: 'REV 03 e REV04') asArray value: #('03' '04')].
teste value: 'ImperiumPadrao troca:por:' value: [igual value: ((ImperiumPadrao de: '(senha|pwd)(\s*[:=]\s*)\S+' opcoes: 'i') troca: 'Senha: abc e pwd=1 fim' por: '\1\2***') value: 'Senha: *** e pwd=*** fim'].
teste value: 'ImperiumPadrao recusa o que não conhece' value: [
	#('a(b' '*a' '(?<=x)a' 'a[b' '\q') allSatisfy: [:p | [ImperiumPadrao de: p. false] on: ImperiumErro do: [:e | e return: true]]].
teste value: 'ImperiumContagem textoPor:' value: [igual value: ((ImperiumContagem de: #('a' 'b' 'a')) textoPor: ' · ') value: 'a 2 · b 1'].

"---------- registros de ensaio ----------"
proj := base , '\projetos\projeto-exemplo'.
ImperiumCaminho garantePasta: proj.
reg := proj , '\abcdef12-0000-teste.jsonl'.
linha := [:tipo :texto :hora :id :extra |
	'{"type":"' , tipo , '","message":{"role":"' , tipo , '","content":"' , texto , '"},"timestamp":"2026-12-14T' , hora , ':00.000Z","uuid":"' , id , '"' , extra , '}'].
(ImperiumArquivo em: reg) gravar: (ImperiumTexto junta: {
	(linha valueWithArguments: {'user'. 'Abra a planilha do Projeto A'. '10:00'. 'u1'. ',"origin":{"kind":"human"}'}).
	(linha valueWithArguments: {'assistant'. 'Abri.'. '10:01'. 'a1'. ''}).
	(linha valueWithArguments: {'user'. 'minha senha: abc123'. '10:05'. 'u2'. ',"origin":{"kind":"human"}'}).
	(linha valueWithArguments: {'user'. 'Você é um agente de rotina'. '10:06'. 'u3'. ''}).
	(linha valueWithArguments: {'user'. 'nota interna'. '10:07'. 'u4'. ',"isMeta":true'})}) , lf.

"---------- conversas ----------"
teste value: 'ImperiumTranscricao: linha de 3 MB é pulada no limite padrão, a seguinte é lida' value: [
	ImperiumCaminho garantePasta: base , '\limite'. y := OrderedCollection new.
	(ImperiumArquivo em: base , '\limite\g.jsonl') gravar: (ByteArray new: 3000000 withAll: 97) , #[10 98 99 10 100].
	x := ImperiumTranscricao linhasDe: base , '\limite\g.jsonl' do: [:b | y add: b].
	(x = #(3 1) and: [y asArray = {#[98 99]. #[100]}]) or: [x printString]].
teste value: 'ImperiumTranscricao linhasDe: devolve o arquivo inteiro' value: [
	x := WriteStream on: (ByteArray new: 1000). ImperiumTranscricao linhasDe: reg do: [:b | x nextPutAll: b; nextPut: 10].
	(ImperiumHash bytes: x contents algoritmo: #sha256) = (ImperiumHash arquivo: reg)].
teste value: 'ImperiumTranscricao registrosEm: acha o .jsonl' value: [igual value: ((ImperiumTranscricao registrosEm: proj) collect: [:i | i nome]) asArray value: #('abcdef12-0000-teste.jsonl')].
x := (ImperiumMensagensDigitadas inicio: '2026-12-13T00:00') pastas: {proj}; yourself.
teste value: 'ImperiumMensagensDigitadas: só as digitadas (sem resposta, rotina nem meta)' value: [
	x roda. igual value: (x porFonte em: 'typed') value: 2].
teste value: 'ImperiumMensagensDigitadas: senha digitada sai como ***' value: [
	x gravarEm: base , '\st1'.
	r := (ImperiumArquivo em: base , '\st1\humanas_depois.tsv') texto.
	((r includesSubString: 'abc123') not and: [(r includesSubString: '***') and: [r includesSubString: 'Projeto A']]) or: [r]].
teste value: 'ImperiumMensagensDigitadas: fora do período não conta' value: [
	y := (ImperiumMensagensDigitadas inicio: '2026-12-15T00:00') pastas: {proj}; yourself.
	y roda. igual value: (y porFonte em: 'typed') value: 0].
teste value: 'ImperiumAgilidade: uma semana, sem erro' value: [
	y := (ImperiumAgilidade cortes: #('2026-12-13' '2026-12-20')) raiz: base , '\projetos'; yourself.
	(y em: #msgs) size = 1 or: [(y em: #msgs) printString]].

"---------- disco ----------"
ImperiumCaminho garantePasta: base , '\disco\a'; garantePasta: base , '\disco\b'.
(ImperiumArquivo em: base , '\disco\a\grande.bin') gravar: (ByteArray new: 20000 withAll: 1).
(ImperiumArquivo em: base , '\disco\b\pequeno.bin') gravar: (ByteArray new: 1000 withAll: 1).
x := (ImperiumMapaDisco em: base , '\disco') unidade: 1024; yourself.
teste value: 'ImperiumMapaDisco: texto com as duas pastas' value: [r := x texto. ((r includesSubString: 'a') and: [r includesSubString: 'b']) or: [r]].
teste value: 'ImperiumMapaDisco gravar: o CSV e o dos maiores arquivos' value: [
	x gravar: base , '\mapa.csv'.
	r := (ImperiumArquivo em: base , '\mapa_maiores_arquivos.csv') texto.
	((ImperiumCaminho existe: base , '\mapa.csv') and: [(r includesSubString: 'grande.bin') and: [(r indexOfSubCollection: 'grande.bin' startingAt: 1) < (r indexOfSubCollection: 'pequeno.bin' startingAt: 1)]]) or: [r]].
ImperiumCaminho garantePasta: base , '\local\Temp\claude\s\abc'.
(ImperiumArquivo em: base , '\local\Temp\claude\s\abc\x.bin') gravar: 'x'.
teste value: 'ImperiumTempParada: lista sem apagar nada; comando só escrito' value: [
	(ImperiumTempParada new base: base , '\local\Temp'; manter: #('fica')) texto.
	(ImperiumCaminho existe: base , '\local\Temp\claude\s\abc\x.bin') and: [(ImperiumTempParada new manter: #('fica')) comando endsWith: 'limpa_temp.py" --executar --horas 24 --manter "fica"']].

linhas add: 'OK ' , ok printString , ' / FALHA ' , falha printString.
ImperiumTexto junta: linhas
