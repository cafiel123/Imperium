"Teste da família Cascata: peças de apoio (expressão regular, curinga, conteúdo), execução com falha, caminho protegido e linha de comando. FALHA 0 = aprovado.
 Antes: carrega.st. Uso (cópia da imagem no ar): imperium.sh -bruto -max 0 -t 400 -f teste.st
 Mapas e arquivos de mentira, em %LOCALAPPDATA%\imperium_trabalho\imperium_inc\W25\teste\<rodada>."
| base ok falha linhas teste igual r x lf erroDe c p q s |
lf := String with: Character lf.
base := (ImperiumWin32 variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_inc\W25\teste\' , ((DateAndTime now printString copyFrom: 1 to: 19) copyReplaceAll: ':' with: '-').
ImperiumCaminho garantePasta: base.
ok := 0. falha := 0. linhas := OrderedCollection new.
teste := [:nome :bloco | | v |
	v := [bloco value] on: Error do: [:e | e return: 'erro: ' , e class name , ' ' , e description].
	v == true ifTrue: [ok := ok + 1. linhas add: 'ok ' , nome] ifFalse: [falha := falha + 1. linhas add: 'FALHA ' , nome , ': ' , (ImperiumNome curto: v asString em: 600)]].
igual := [:a :b | a = b ifTrue: [true] ifFalse: [ | i |
	i := 1. [i <= (a size min: b size) and: [(a at: i) = (b at: i)]] whileTrue: [i := i + 1].
	'diferem na posição ' , i printString , ': [' , (a copyFrom: (i - 40 max: 1) to: (i + 60 min: a size)) , '] x [' , (b copyFrom: (i - 40 max: 1) to: (i + 60 min: b size)) , ']']].
erroDe := [:b | [b value. 'sem erro'] on: ImperiumErro do: [:e | e return: e messageText]].

"---------- peças de apoio ----------"
teste value: 'expressão regular: grupos, caixa e sem casamento' value: [
	p := {
		{'REV ?(\d+)'. 'Projeto A REV04.xlsx'. #('04')}.
		{'bloco ([a-z])'. 'BLOCO A - planta'. #('A')}.
		{'^(\w+)\.pdf$'. 'relatorio.pdf'. #('relatorio')}.
		{'(\d+)'. 'sem numero'. nil}}.
	(p detect: [:k | ((ImperiumCascataRegex com: k first) grupos: k second) ~= k third] ifNone: [nil])
		ifNil: [true] ifNotNil: [:k | k printString , ' veio ' , ((ImperiumCascataRegex com: k first) grupos: k second) printString]].
teste value: 'expressão regular que não conhece: erro' value: [
	#('(?=a)' '(a' 'a)' '[a' '*a' 'a{x}' '\1' 'a**') allSatisfy: [:t | (erroDe value: [ImperiumCascataRegex com: t]) beginsWith: 'expressão regular: ']].
teste value: 'curinga em qualquer parte do caminho' value: [
	x := base , '\cur'.
	#('\a\RELAT1.pdf' '\b\RELAT2.pdf' '\b\outro.txt') do: [:n | ImperiumCaminho garantePasta: (ImperiumCaminho pastaDe: x , n). ImperiumEstado poe: #[49] em: x , n].
	r := ImperiumCuringa caminhos: x , '\*\RELAT*.pdf'.
	(r size = 2 and: [(r collect: [:k | ImperiumCaminho nome: k]) asSet = #('RELAT1.pdf' 'RELAT2.pdf') asSet]) or: [r printString]].

"---------- execução e conteúdo ----------"
teste value: 'programa que não existe e passo que passa do limite: FALHOU, e o resto segue' value: [
	q := base , '\f.json'.
	(ImperiumArquivo em: q) gravar: (ImperiumJson escrever: (ImperiumJson ler: '{"nome":"f","fontes":[],"derivados":[
		{"id":"a","gerador":{"passos":[{"comando":["nao_existe_xyz.exe"]}]}},
		{"id":"b","gerador":{"passos":[{"timeout":1,"comando":["{PY}","-I","-c","import time; time.sleep(20)"]}]}},
		{"id":"c","depende_de":["b"],"gerador":{"situacao":"manual"}}],"variaveis":{"PY":"python"}}') dado).
	c := (ImperiumCascata mapa: q) estado: base , '\f_estado.json'; rodada: base , '\f_rodada'.
	r := c executa.
	((c resultados collect: [:k | k at: 'resultado']) asArray = #('FALHOU (ver o log do passo)' 'FALHOU (ver o log do passo)' 'AGUARDA b (não regerado nesta rodada)')
		and: [(r includesSubString: 'código passou do limite de 1 s') and: [r includesSubString: 'código nao iniciou: programa nao encontrado']]) or: [r]].
teste value: 'caminho protegido: a simulação recusa gravar dentro dele' value: [
	q := base , '\j.json'.
	s := (base , '\protegida') copyReplaceAll: '\' with: '\\'.
	(ImperiumArquivo em: q) gravar: '{"nome":"j","protegidos":[{"caminho":"' , s , '","motivo":"acervo"}],"fontes":[],"derivados":[{"id":"a","saida":"' , s , '\\x\\y.txt","gerador":{"passos":[{"comando":["x"]}]}}]}'.
	c := (ImperiumCascata mapa: q) estado: base , '\j_estado.json'; rodada: base , '\j_rodada'.
	c simula.
	igual value: (c resultados first at: 'resultado') value: 'PROTEGIDO: acervo (use --saida-em para gravar em outra pasta)'].
teste value: 'termos em texto de mais de 1 MB, na emenda dos trechos' value: [
	s := WriteStream on: (ByteArray new: 2300000).
	[s position < 1048560] whileTrue: [s nextPutAll: #[195 167 97]].
	s nextPutAll: (ImperiumTexto bytesDe: ' PALAVRA Proibida é '); nextPutAll: (ByteArray new: 1200000 withAll: 120); nextPutAll: (ImperiumTexto bytesDe: 'fim').
	ImperiumEstado poe: s contents em: base , '\grande.txt'.
	(ImperiumCascataConteudo termos: #('çab' 'palavra proibida' 'XXfim' 'não há') em: base , '\grande.txt') = #('palavra proibida' 'XXfim')].
teste value: 'argumentos errados: erro claro (o mapa j.json vem do teste anterior)' value: [
	p := {'plano'. 'plano --mapa exemplo x'. 'xis'. 'plano --mapa "' , base , '\j.json" --estado e.json'} collect: [:l | erroDe value: [ImperiumCascata cmd: l]].
	p = {'plano: falta --mapa'. 'plano: argumento sobrando: x'. 'comando desconhecido: xis. ' , ImperiumCascata ajuda. 'o caminho tem de ser completo (C:\...): e.json'} or: [p printString]].
linhas add: 'OK ' , ok printString , ' / FALHA ' , falha printString.
(ImperiumArquivo em: base , '\resultado.txt') gravar: (ImperiumTexto junta: linhas).
ImperiumTexto junta: ((linhas select: [:l | l beginsWith: 'FALHA']) , {linhas last})
