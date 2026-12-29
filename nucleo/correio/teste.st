"Teste da família Correio: mensagem montada como dado, recusas e guardas do Outlook. FALHA 0 = aprovado.
 Antes: carrega.st. Uso (cópia da imagem no ar): imperium.sh -bruto -max 0 -t 300 -f teste.st
 O Outlook não é aberto nem procurado. Grava só em %LOCALAPPDATA%\imperium_trabalho\imperium_inc\W23\teste."
| base ok falha linhas teste lf x erroDe msg corpoArq anexo grande |
lf := String with: Character lf.
base := (ImperiumWin32 variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_inc\W23\teste'.
ImperiumCaminho garantePasta: base.
ok := 0. falha := 0. linhas := OrderedCollection new.
teste := [:nome :bloco | | v |
	v := [bloco value] on: Error do: [:e | e return: 'erro: ' , e description].
	v == true ifTrue: [ok := ok + 1. linhas add: 'ok ' , nome] ifFalse: [falha := falha + 1. linhas add: 'FALHA ' , nome , ': ' , (ImperiumNome curto: v asString em: 300)]].
erroDe := [:bloco | [bloco value. 'sem erro'] on: ImperiumErro do: [:e | e return: e messageText]].
corpoArq := base , '\corpo.txt'.
(ImperiumArquivo em: corpoArq) gravar: '  Primeira linha' , (String with: Character cr with: Character lf) , 'Segunda linha  ' , lf substituindo: true.
anexo := base , '\Declaração comum.pdf'.
(ImperiumArquivo em: anexo) gravar: '%PDF-1.4 exemplo' substituindo: true.

"---------- relato em texto ----------"
teste value: 'relato: corpo do arquivo, CRLF vira LF e pontas aparadas' value: [
	msg := ImperiumCorreio relato: 'Relato do dia' arquivo: corpoArq.
	msg corpo = ('Primeira linha' , lf , 'Segunda linha') or: [msg corpo printString]].
teste value: 'relato: formato texto e assunto preservado' value: [
	msg := ImperiumCorreio relato: 'Relato do dia' arquivo: corpoArq.
	msg formato = #texto and: [msg assunto = 'Relato do dia']].
teste value: 'relato: assunto cortado em 200 caracteres' value: [
	msg := ImperiumCorreio relato: (String new: 250 withAll: $a) texto: 'x' anexos: #().
	msg assunto size = 200].
teste value: 'relato: anexo entra pelo caminho absoluto' value: [
	msg := ImperiumCorreio relato: 'Com anexo' arquivo: corpoArq anexos: {anexo}.
	msg anexos size = 1 and: [msg nomesDosAnexos first = 'Declaração comum.pdf']].
teste value: 'destinatário padrão = IMPERIUM_EMAIL (nil quando vazia)' value: [
	x := ImperiumWin32 variavel: 'IMPERIUM_EMAIL'.
	msg := ImperiumCorreio relato: 'x' texto: 'y' anexos: #().
	(x isNil or: [(ImperiumCorreio apara: x) isEmpty]) ifTrue: [msg para isNil] ifFalse: [msg para = (ImperiumCorreio apara: x)]].

"---------- recusas ----------"
teste value: 'corpo vazio é recusado' value: [
	(erroDe value: [ImperiumCorreio relato: 'x' texto: '   ' anexos: #()]) = 'corpo vazio: nada enviado'].
teste value: 'anexo que falta é recusado' value: [
	x := erroDe value: [ImperiumCorreio relato: 'x' texto: 'y' anexos: {base , '\nao_existe.pdf'}].
	x beginsWith: 'anexo não encontrado, nada enviado'].
teste value: 'pasta como anexo é recusada' value: [
	x := erroDe value: [ImperiumCorreio relato: 'x' texto: 'y' anexos: {base}].
	x beginsWith: 'anexo não encontrado'].
teste value: 'anexos acima de 20 MB são recusados' value: [
	grande := base , '\grande.bin'.
	(ImperiumArquivo em: grande) gravar: (String new: 21 * 1024 * 1024 withAll: $x) substituindo: true.
	x := erroDe value: [ImperiumCorreio relato: 'x' texto: 'y' anexos: {grande}].
	(x includesSubString: 'mais de 20 MB') or: [x]].
teste value: 'arquivo do corpo que falta é recusado' value: [
	(erroDe value: [ImperiumCorreio relato: 'x' arquivo: base , '\nada.txt']) beginsWith: 'arquivo do corpo não encontrado'].

"---------- mensagem como dado ----------"
teste value: 'html: escapa & < > aspas e acentos em número' value: [
	(ImperiumCorreio html: 'a&b<c>"é') = 'a&amp;b&lt;c&gt;&quot;&#233;'].
teste value: 'momento no formato dd/mm/aaaa hh:mm' value: [
	(ImperiumCorreio momento: (DateAndTime year: 2026 month: 1 day: 5 hour: 0 minute: 7 second: 0)) = '05/01/2026 00:07'].
teste value: 'linha do email_enviado.ok' value: [
	msg := ImperiumMensagemDeCorreio para: 'a@b.c' assunto: 'marca — ção' corpo: 'x'.
	x := msg linhaDoMarcador: (DateAndTime year: 2026 month: 12 day: 29 hour: 8 minute: 8 second: 0).
	x = ('29/12/2026 08:08 | marca — ção' , lf)].
teste value: 'comoDicionario traz os campos' value: [
	msg := ImperiumMensagemDeCorreio para: 'a@b.c' assunto: 's' html: '<p>y</p>'.
	(msg comoDicionario keys asArray = #('para' 'assunto' 'formato' 'corpo' 'anexos' 'resposta')) and: [(msg comoDicionario at: 'formato') = 'html']].
teste value: 'resposta a uma mensagem recebida' value: [ | r |
	r := ImperiumMensagemRecebida pasta: '\\caixa\entrada' remetente: 'x@y.z' assunto: 'Assunto' quando: DateAndTime now anexos: #('a.pdf').
	msg := (ImperiumMensagemDeCorreio para: nil assunto: nil html: '<p>ok</p>') emRespostaA: r; yourself.
	msg ehResposta and: [r ehMensagem and: [r anexos size = 1]]].

"---------- guardas ----------"
teste value: 'sem a frase, nada é enviado nem gravado' value: [
	msg := ImperiumMensagemDeCorreio para: 'a@b.c' assunto: 'Projeto A' corpo: 'texto'.
	x := {erroDe value: [ImperiumOutlook envia: msg confirmando: nil]. erroDe value: [ImperiumOutlook envia: msg confirmando: 'sim']. erroDe value: [ImperiumOutlook rascunho: msg no: nil confirmando: 'ENVIAR']}.
	(x allSatisfy: [:t | t beginsWith: 'nada foi feito: falta a confirmação']) or: [x printString]].
teste value: 'Outlook fechado não é aberto' value: [
	ImperiumOutlook aberto
		ifTrue: [true]
		ifFalse: [((erroDe value: [ImperiumOutlook com: [:o | o rascunhos]]) beginsWith: 'o Outlook está fechado') and: [ImperiumOutlook aberto not]]].
teste value: 'printString sem endereço, assunto nem texto' value: [
	msg := ImperiumMensagemDeCorreio para: 'a@b.c' assunto: 'Projeto A' corpo: 'texto secreto'.
	x := msg printString.
	((x includesSubString: '@') or: [(x includesSubString: 'Projeto') or: [x includesSubString: 'secreto']]) not or: [x]].
((linhas select: [:s | s beginsWith: 'FALHA']) , {'OK ' , ok printString , ' / FALHA ' , falha printString}) inject: '' into: [:s :t | s , t , lf]
