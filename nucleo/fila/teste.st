"Teste da família Fila: API por objetos, linha de comando, trava e procura, em filas de mentira. FALHA 0 = aprovado.
 Antes: carrega.st. Uso (cópia da imagem no ar): imperium.sh -bruto -max 0 -t 400 -f teste.st
 Grava só em filas de mentira, em %LOCALAPPDATA%\imperium_trabalho\imperium_inc\W24\teste\<rodada>."
| base ok falha linhas teste igual erroDe r x f p t0 lf |
lf := String with: Character lf.
base := (ImperiumWin32 variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_inc\W24\teste\' , ((DateAndTime now printString copyFrom: 1 to: 19) copyReplaceAll: ':' with: '-').
ImperiumCaminho garantePasta: base.
ok := 0. falha := 0. linhas := OrderedCollection new.
teste := [:nome :bloco | | v |
	v := [bloco value] on: Error do: [:e | e return: 'erro: ' , e class name , ' ' , e description].
	v == true ifTrue: [ok := ok + 1. linhas add: 'ok ' , nome] ifFalse: [falha := falha + 1. linhas add: 'FALHA ' , nome , ': ' , (ImperiumNome curto: v asString em: 500)]].
igual := [:a :b | a = b ifTrue: [true] ifFalse: [(a isNil or: [b isNil]) ifTrue: ['um dos dois não existe'] ifFalse: [ | i |
	i := 1. [i <= (a size min: b size) and: [(a at: i) = (b at: i)]] whileTrue: [i := i + 1].
	'diferem na posição ' , i printString , ': [' , (a copyFrom: (i - 20 max: 1) to: (i + 60 min: a size)) , '] x [' , (b copyFrom: (i - 20 max: 1) to: (i + 60 min: b size)) , ']']]].

"---------- API por objetos ----------"
ImperiumEstado relogio: '27/12/2026 12:00'.
x := base , '\api'.
(ImperiumArquivo em: base , '\saida_a.txt') gravar: 'a' substituindo: true.
f := ImperiumFila em: x.
teste value: 'printOn: sem fila' value: [f printString = ('ImperiumFila ' , x , ' (sem fila)') or: [f printString]].
teste value: 'cria:titulo:itens:' value: [(ImperiumFila cria: x titulo: 'API' itens: #('A|um' 'B|dois' 'C|três')) beginsWith: 'Fila criada: ' , x].
teste value: 'printOn: com contagem' value: [f printString = ('ImperiumFila ' , x , ' (pendente 3)') or: [f printString]].
teste value: 'assume, item, marca com os campos' value: [
	f assume.
	r := ((f item: 'A') saida: base , '\saida_a.txt'; conferido: 'aberto'; falta: 'nada'; nota: 'n') feito.
	(r = ('A: em_andamento -> feito' , lf , 'fila: pendente 2, feito 1') and: [(f item: 'A') status = 'feito' and: [
		(f item: 'A') saidas = {base , '\saida_a.txt'} and: [(f item: 'A') notas = #('27/12/2026 12:00 n')]]]) or: [r]].
teste value: 'falhou: guarda o motivo; itens: filtra' value: [
	(f item: 'B') falhou: 'sem fonte'.
	((f itens: 'falhou') collect: [:i | i id]) asArray = #('B') and: [(f itens size) = 3]].
teste value: 'resumo' value: [
	igual value: f resumo value: 'API: pendente 1, feito 1, falhou 1' , lf , 'próximo: C - três' , lf , 'B falhou: 27/12/2026 12:00 sem fonte'].
teste value: 'ImperiumFilaItem printOn:' value: [(f item: 'C') printString = 'ImperiumFilaItem C pendente - três'].
teste value: 'caminho relativo é recusado (pasta e saída), sem gravar' value: [
	erroDe := [:b | [b value. 'sem erro'] on: ImperiumErro do: [:e | e return: e messageText]].
	r := (ImperiumArquivo em: x , '\FILA_ESTADO.json') bytes.
	((erroDe value: [ImperiumFila em: 'pasta']) beginsWith: 'o caminho tem de ser completo') and: [
	((erroDe value: [((f item: 'C') saida: 'x.txt') feito]) beginsWith: 'o caminho tem de ser completo') and: [
	r = (ImperiumArquivo em: x , '\FILA_ESTADO.json') bytes and: [(ImperiumCaminho existe: x , '\FILA_ESTADO.lock') not]]]].
teste value: 'argumentos errados: erro claro' value: [
	p := {'status'. 'marcar "' , x , '" A'. 'decidir "' , x , '" um --resposta x'. 'status "' , x , '" --xis'. 'nada'} collect: [:l | erroDe value: [ImperiumFila cmd: l]].
	p = {'status: esperava 1 argumento(s) antes das opções, veio 0'. 'marcar: falta --status'. 'decidir: o número da pergunta não é inteiro: um'. 'opção desconhecida: --xis'.
		'comando desconhecido: nada. ' , ImperiumFila ajuda} or: [p printString]].

"---------- trava ----------"
teste value: 'trava ocupada: espera e segue quando liberam' value: [
	ImperiumEstado poe: #[49] em: x , '\FILA_ESTADO.lock'.
	[(Delay forMilliseconds: 1500) wait. ImperiumEstado apaga: x , '\FILA_ESTADO.lock'] fork.
	t0 := Time millisecondClockValue.
	f proximo.
	(Time millisecondClockValue - t0) between: 1000 and: 5000].

"---------- procurar ----------"
ImperiumEstado relogio: nil.
ImperiumCaminho garantePasta: base , '\cen\SUPERADO\y'; garantePasta: base , '\cen\.oculta'; garantePasta: base , '\cen\a\b\c\d'; garantePasta: base , '\cen\ruim'.
{'\cen\SUPERADO\y'. '\cen\.oculta'. '\cen\a\b\c'. '\cen\a\b\c\d'} do: [:s | ImperiumEstado copia: x , '\FILA_ESTADO.json' para: base , s , '\FILA_ESTADO.json'].
teste value: 'procurar: arquivo ilegível é listado, no fim' value: [
	ImperiumEstado poe: #[123 123] em: base , '\cen\ruim\FILA_ESTADO.json'.
	r := ImperiumTexto linhasDeTexto: (ImperiumFila procura: base).
	((r at: r size - 1) beginsWith: 'fechada ?  (ilegível: ') and: [r last = ('        ' , base , '\cen\ruim')]].
ImperiumEstado relogio: nil.
linhas add: 'OK ' , ok printString , ' / FALHA ' , falha printString.
(ImperiumArquivo em: base , '\resultado.txt') gravar: (ImperiumTexto junta: linhas).
ImperiumTexto junta: ((linhas select: [:l | l beginsWith: 'FALHA']) , {linhas last})
