"Teste do Imperium Helper (nucleo\helper). Roda numa imagem que tem as famílias (cópia da Imperium) depois do carrega.st. Não grava nada.
 Uso: imperium.sh -bruto -max 0 -f teste.st (na cópia). Última linha: OK n / FALHA n."
| ok falha linhas teste esperados t0 ms r |
ok := 0. falha := 0. linhas := OrderedCollection new.
teste := [:nome :bloco | | v |
	v := [bloco value] on: Error do: [:e | e return: 'erro: ' , e description].
	v == true ifTrue: [ok := ok + 1. linhas add: 'OK     ' , nome] ifFalse: [falha := falha + 1. linhas add: 'FALHA  ' , nome , ': ' , (v asString copyFrom: 1 to: (v asString size min: 300))]].

teste value: '01 oi se apresenta' value: [(ImperiumHelper oi) asString includesSubString: 'Sou o Imperium Helper'].
teste value: '02 pedido vazio orienta' value: [(ImperiumHelper preciso: 'de um para') asString includesSubString: 'Diga em poucas palavras'].
teste value: '03 pedido sem resposta orienta' value: [(ImperiumHelper preciso: 'zzqxw kkvvj') asString includesSubString: 'Não achei objeto'].

"A porta certa em 1º lugar, para os pedidos de todo dia."
esperados := {
	'ler uma planilha do excel' -> #ImperiumPlanilha. 'consultar o banco postgres' -> #ImperiumPontePg. 'achar arquivos grandes numa pasta' -> #ImperiumPasta.
	'abrir um dwg do autocad' -> #ImperiumDwg. 'comparar duas revisões de planilha' -> #ImperiumRevisoes.
	'ler o texto de um pdf' -> #ImperiumPdf. 'página web com javascript' -> #ImperiumHtml. 'gravar uma planilha nova' -> #ImperiumPlanilhaNova.
	'abrir o word' -> #ImperiumDocx. 'cronograma no project' -> #ImperiumPrograma. 'juntar várias consultas numa chamada' -> #Imperium.
	'falar em português com o imperium' -> #ImperiumNatural. 'revit' -> #ImperiumRevit. 'rodar um comando no powershell' -> #ImperiumProcesso}.
t0 := Time millisecondClockValue.
esperados do: [:par | teste value: '04 porta para "' , par key , '" = ' , par value value: [| rk |
	rk := ImperiumHelper ranking: (ImperiumHelper termosDe: par key).
	rk first first name = par value ifTrue: [true] ifFalse: [((rk first: (3 min: rk size)) collect: [:x | x first name]) printString]]].
ms := Time millisecondClockValue - t0.
teste value: '05 os 14 pedidos em menos de 3 s' value: [ms < 3000 ifTrue: [true] ifFalse: [ms printString , ' ms']].

r := (ImperiumHelper preciso: 'ler uma planilha do excel') asString.
teste value: '06 resposta traz o que é e por onde chegar' value: [(r includesSubString: 'ImperiumPlanilha (planilha): ') and: [(r includesSubString: 'chegar: ImperiumPlanilha em:') and: [r includesSubString: 'imperium_ajuda(''planilha'')']]].
teste value: '07 ficha do objeto' value: [| f | f := (ImperiumHelper oQueE: #ImperiumPlanilha) asString.
	(f includesSubString: 'O que é e para que serve: ') and: [(f includesSubString: 'Como chegar: ') and: [f includesSubString: 'Mensagens']]].
teste value: '08 a classe diz quem é (quemSou)' value: [(ImperiumPlanilha quemSou) asString = (ImperiumHelper oQueE: ImperiumPlanilha) asString].
teste value: '09 o objeto diz quem é (quemSou)' value: [((ImperiumTabela colunas: #('a') linhas: #()) quemSou) asString beginsWith: 'ImperiumTabela'].
teste value: '10 nome que não existe dá os parecidos' value: [| f | f := (ImperiumHelper oQueE: 'ImperiumPlanilh') asString.
	(f includesSubString: 'Não há objeto') and: [f includesSubString: 'ImperiumPlanilha']].
teste value: '11 mapa das famílias' value: [| f | f := (ImperiumHelper familias) asString. (f includesSubString: ' famílias, ') and: [f includesSubString: 'planilha (']].
teste value: '12 uma família' value: [(ImperiumHelper familia: 'pdf') asString includesSubString: 'ImperiumPdf - Um PDF'].
teste value: '13 família que não existe orienta' value: [(ImperiumHelper familia: 'zzqxw') asString includesSubString: 'Não há família'].
teste value: '14 todo objeto Imperium diz o que é (sem comentário-modelo)' value: [| s |
	s := ImperiumHelper semDescricao reject: [:n | ((Smalltalk at: n) category asString includesSubString: 'Teste')].
	s isEmpty ifTrue: [true] ifFalse: [s printString]].
teste value: '15 só orienta: a resposta é texto' value: [| x | x := ImperiumHelper preciso: 'apague a pasta C:\x'. x isString or: [x class name = #ImperiumCru]].
teste value: '16 exemplo entre parênteses sai fechado' value: [| e | e := ImperiumHelper exemploDe: ImperiumPdfBusca. e notNil and: [(e occurrencesOf: $() = (e occurrencesOf: $))]].
teste value: '17 a ficha não estoura (até 3.000 caracteres)' value: [(ImperiumHelper oQueE: #ImperiumCom) asString size < 3000].

linhas add: ''.
linhas add: 'OK ' , ok printString , ' / FALHA ' , falha printString.
^ (linhas inject: '' into: [:a :b | a , b , String lfString])
