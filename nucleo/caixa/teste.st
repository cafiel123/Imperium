"Teste da família Caixa: número e data, texto, caminho e hash, lista e publica, janela, inventário e banco. FALHA 0 = aprovado.
 Antes: carrega.st. Uso (cópia da imagem no ar): imperium.sh -bruto -max 0 -t 400 -f teste.st
 Grava só em %LOCALAPPDATA%\imperium_trabalho\imperium_inc\W01\teste\<rodada>. O banco só é testado se a conexão padrão da ImperiumPontePg responder.
 O Excel (ImperiumExcelProprio) tem teste à parte: teste_excel.st."
| base ok falha linhas teste lf r arv igual x y inv csvA erroDe pub banco |
lf := String with: Character lf.
base := (ImperiumWin32 variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_inc\W01\teste\' , ((DateAndTime now printString copyFrom: 1 to: 19) copyReplaceAll: ':' with: '-').
ImperiumCaminho garantePasta: base.
ok := 0. falha := 0. linhas := OrderedCollection new.
teste := [:nome :bloco | | v |
	v := [bloco value] on: Error do: [:e | e return: 'erro: ' , e description].
	v == true ifTrue: [ok := ok + 1. linhas add: 'ok ' , nome] ifFalse: [falha := falha + 1. linhas add: 'FALHA ' , nome , ': ' , (ImperiumNome curto: v asString em: 400)]].
igual := [:a :b | a = b ifTrue: [true] ifFalse: [ | i |
	i := 1. [i <= (a size min: b size) and: [(a at: i) = (b at: i)]] whileTrue: [i := i + 1].
	'diferem na posição ' , i printString , ': [' , (a copyFrom: (i - 20 max: 1) to: (i + 60 min: a size)) , '] x [' , (b copyFrom: (i - 20 max: 1) to: (i + 60 min: b size)) , ']']].
erroDe := [:bloco | [bloco value. 'sem erro'] on: ImperiumErro do: [:e | e return: e messageText]].

"árvore de teste"
arv := base , '\arvore'.
#('\sub2\fundo' '\Vazia') do: [:p | ImperiumCaminho garantePasta: arv , p].
{'\b.txt'->'b'. '\_z.TXT'->'conteúdo maior que o do b'. '\A.txt'->'a'. '\sub2\copia.txt'->'c'. '\sub2\fundo\F2.txt'->'f2'} do: [:par |
	(ImperiumArquivo em: arv , par key) gravar: par value].

"---------- número e data ----------"
teste value: 'ImperiumBr de: nil, booleano, data, texto' value: [
	x := {ImperiumBr de: nil. ImperiumBr de: true. ImperiumBr de: (Date year: 2026 month: 12 day: 5). ImperiumBr de: (DateAndTime year: 2026 month: 12 day: 5 hour: 3 minute: 7 second: 0). ImperiumBr de: 'abc'}.
	x = #('' 'VERDADEIRO' '05/12/2026' '05/12/2026 03:07' 'abc') or: [x printString]].
teste value: 'ImperiumBr de:casas: decimal exato (meio para longe do zero) e inteiro com casas' value: [
	x := {ImperiumBr de: (ImperiumDecimal lerTexto: '2.665') casas: 2. ImperiumBr de: (ImperiumDecimal lerTexto: '-2345678.915') casas: 2. ImperiumBr de: 12 casas: 2. ImperiumBr de: 1/3}.
	x = #('2,67' '-2.345.678,92' '12,00' '0,333333') or: [x printString]].
teste value: 'ImperiumBr le: ida e volta' value: [
	x := #('1.234,56' 'R$ 2.345.678,91' '-1.234' '(12,50)' '-R$ 3,00' '0,5' '1234,5' '1.234.567') collect: [:t | (ImperiumBr le: t) printString].
	(x = #('1234.56' '2345678.91' '-1234' '-12.50' '-3' '0.5' '1234.5' '1234567') and: [(ImperiumBr le: '  ') isNil]) or: [x printString]].
teste value: 'ImperiumBr le: recusa o ambíguo e o torto' value: [
	#('12.5' '1.23,4' 'abc' '1,2,3' '1,' '1.2345' ',' '.' '-') allSatisfy: [:t | ((erroDe value: [ImperiumBr le: t]) beginsWith: 'ImperiumBr')]].
teste value: 'ImperiumBr reais:' value: [(ImperiumBr reais: 1234.5) = 'R$ 1.234,50' and: [(ImperiumBr reais: -3) = '-R$ 3,00']].
teste value: 'ImperiumBr mb:' value: [(ImperiumBr mb: 21 * 1024 * 1024) = '21,0 MB' or: [ImperiumBr mb: 21 * 1024 * 1024]].

"---------- texto ----------"
teste value: 'ImperiumNome contem:em: e seguro:' value: [(ImperiumNome contem: 'relatorio' em: 'O RELATÓRIO 42') and: [(ImperiumNome seguro: 'a/b:c') = 'a_b_c']].
teste value: 'ImperiumNome semAcento:' value: [(ImperiumNome semAcento: 'Ação já é') = 'Acao ja e' or: [ImperiumNome semAcento: 'Ação já é']].
teste value: 'ImperiumCsv ida e volta (separador, aspas, quebra, acento)' value: [
	x := {{'a'. 'b;c'. 'd"e'}. {'ção 漢'. ''. 'x' , lf , 'y'}. {''. ''. ''}}.
	(ImperiumCsv ler: (ImperiumCsv escrever: x)) = x or: [(ImperiumCsv ler: (ImperiumCsv escrever: x)) printString]].

"---------- caminho e hash ----------"
teste value: 'ImperiumCaminho semExtensao: extensao: nome:' value: [
	(ImperiumCaminho semExtensao: 'C:\exemplo\Planilha.REV03.xlsx') = 'C:\exemplo\Planilha.REV03' and: [
	(ImperiumCaminho extensao: 'C:\exemplo\Planilha.REV03.xlsx') = '.xlsx' and: [(ImperiumCaminho nome: 'C:\exemplo\Planilha.REV03.xlsx') = 'Planilha.REV03.xlsx']]].
teste value: 'ImperiumCaminho mesmo:que: sem diferença de caixa' value: [
	(ImperiumCaminho mesmo: arv , '\b.txt' que: arv , '\B.TXT') and: [(ImperiumCaminho mesmo: arv , '\b.txt' que: arv , '\A.txt') not]].
teste value: 'ImperiumCaminho confereSaida:entradas: recusa' value: [
	(erroDe value: [ImperiumCaminho confereSaida: arv , '\b.txt' entradas: {arv , '\B.txt'}]) beginsWith: 'a saída não pode ser a própria entrada'].
teste value: 'ImperiumHash texto: e md5 / sha1 (vetores conhecidos)' value: [
	(ImperiumHash texto: 'abc') = 'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad' and: [
	(ImperiumHash bytes: 'abc' asByteArray algoritmo: #md5) = '900150983cd24fb0d6963f7d28e17f72' and: [
	(ImperiumHash bytes: 'abc' asByteArray algoritmo: #sha1) = 'a9993e364706816aba3e25717850c26c9cd0d89d']]].
teste value: 'ImperiumHash arquivo: = texto:' value: [(ImperiumHash arquivo: arv , '\b.txt') = (ImperiumHash texto: 'b')].
teste value: 'ImperiumHash erro de arquivo que não existe' value: [(erroDe value: [ImperiumHash arquivo: base , '\nada']) beginsWith: 'não consegui ler'].

"---------- lista e publica ----------"
teste value: 'cx lista --rec traz os arquivos da árvore' value: [
	x := ImperiumCaixa cx: {'lista'. arv. '--rec'}.
	(#('b.txt' 'copia.txt' 'F2.txt') allSatisfy: [:n | x includesSubString: n]) or: [x]].
teste value: 'cx: com a linha num texto só (aspas)' value: [(ImperiumCaixa cx: 'lista "' , arv , '" --rec') = (ImperiumCaixa cx: {'lista'. arv. '--rec'})].
teste value: 'ImperiumListagem: junção em laço não prende a varredura' value: [
	ImperiumCaminho garantePasta: base , '\laco\a'; garantePasta: base , '\laco\b'.
	(ImperiumArquivo em: base , '\laco\a\1.txt') gravar: '1'.
	ImperiumProcesso cmd: 'mklink /J "' , base , '\laco\a\para_b" "' , base , '\laco\b" & mklink /J "' , base , '\laco\b\para_a" "' , base , '\laco\a" & mklink /J "' , base , '\laco\a\topo" "' , base , '\laco"'.
	x := ((ImperiumListagem em: base , '\laco') recursiva; itens) collect: [:i | i relativo].
	x asArray = #('a\1.txt' 'a\para_b\para_a\1.txt' 'b\para_a\1.txt') or: [x printString]].
teste value: 'lista de pasta que não existe' value: [(erroDe value: [ImperiumCaixa cx: {'lista'. base , '\nada'}]) beginsWith: 'a pasta não existe'].
teste value: 'opção desconhecida' value: [(erroDe value: [ImperiumCaixa cx: 'lista C:\ --xis']) = 'opção desconhecida: --xis'].
teste value: 'publica: copia e confere o SHA-256' value: [
	x := ImperiumCaixa cx: {'publica'. arv , '\_z.TXT'. base , '\pub\novo\'}.
	((x beginsWith: 'publicado') and: [ImperiumHash iguais: arv , '\_z.TXT' e: base , '\pub\novo\_z.TXT']) or: [x]].
pub := base , '\pub\novo\_z.TXT'.
teste value: 'publica: recusa destino que existe e não toca nele' value: [
	(erroDe value: [ImperiumCaixa publica: arv , '\b.txt' em: pub]) beginsWith: 'já existe ' , pub].
teste value: 'publica: por cima, com arquivo menor (não sobra resto)' value: [
	((ImperiumCaixa publica: arv , '\b.txt' em: pub porCima: true) beginsWith: 'publicado') and: [ImperiumHash iguais: arv , '\b.txt' e: pub]].
teste value: 'publica: arquivo vazio' value: [
	(ImperiumArquivo em: base , '\vazio.txt') gravar: ''.
	((ImperiumCaixa publica: base , '\vazio.txt' em: base , '\pub\vazio.txt') beginsWith: 'publicado') and: [(ImperiumItem em: base , '\pub\vazio.txt') tamanho = 0]].
teste value: 'publica: recusa a própria origem, também pela junção' value: [
	ImperiumProcesso cmd: 'mklink /J "' , base , '\junta" "' , arv , '"'.
	(erroDe value: [ImperiumCaixa publica: base , '\junta\A.txt' em: arv , '\A.txt' porCima: true]) beginsWith: 'a saída não pode'].
teste value: 'publica: conteúdo da recusa anterior intacto' value: [(ImperiumArquivo em: arv , '\A.txt') texto = 'a'].
teste value: 'img-folha: sem imagem' value: [(erroDe value: [(ImperiumFolhaDeContato de: arv) gravarEm: base , '\x.png']) = 'nenhuma imagem'].

"---------- registro de comandos ----------"
teste value: 'registra:bloco: assume o comando e nil desfaz' value: [
	x := ImperiumCaixa comandos copy.
	[x keysDo: [:k | ImperiumCaixa registra: k bloco: nil].
	ImperiumCaixa registra: 'doc-texto' bloco: [:a | 'meu ' , a first].
	y := (ImperiumCaixa cx: 'doc-texto oi') = 'meu oi' and: [ImperiumCaixa ajuda includesSubString: 'abre, doc-texto. Pelo'].
	ImperiumCaixa registra: 'doc-texto' bloco: nil.
	y and: [(ImperiumCaixa comandos includesKey: 'doc-texto') not]]
		ensure: [x keysAndValuesDo: [:k :b | ImperiumCaixa registra: k bloco: b]]].

"---------- janela ----------"
teste value: 'abre: programa de teste na área invisível (nada aparece na tela)' value: [
	x := ImperiumPowerShell new limite: 60; rodar: 'Add-Type -OutputType WindowsApplication -ReferencedAssemblies System.Windows.Forms -OutputAssembly "' , base , '\janela de teste w01.exe" -TypeDefinition ''
using System.Windows.Forms; public class P { public static void Main() { var f = new Form(); f.Text = "Janela de TESTE W01 - ok"; var t = new Timer(); t.Interval = 6000; t.Tick += (a, b) => Application.Exit(); t.Start(); Application.Run(f); } }'''.
	x ok ifFalse: [x erro] ifTrue: [
		y := ImperiumJanela abre: base , '\janela de teste w01.exe' espera: 10 chaves: #() area: 'ImperiumOculto'.
		y = 'ABERTA: Janela de TESTE W01 - ok' or: [y]]].
teste value: 'a janela de teste não foi para a tela visível' value: [(ImperiumJanela contendo: 'teste w01') isEmpty].

"---------- inventário ----------"
csvA := base , '\inv.csv'.
teste value: 'inventário com hash: uma linha por arquivo' value: [
	inv := (ImperiumInventario de: arv em: csvA) comHash; excluir: '*.pyc'; roda; yourself.
	x := (ImperiumArquivo em: csvA) texto.
	(#('b.txt' '_z.TXT' 'A.txt' 'copia.txt' 'F2.txt') allSatisfy: [:n | x includesSubString: n]) or: [x]].
teste value: 'inventário: recusa CSV que existe e CSV dentro da pasta' value: [
	((erroDe value: [(ImperiumInventario de: arv em: csvA) roda]) includesSubString: 'já existe') and: [
	(erroDe value: [(ImperiumInventario de: arv em: arv , '\x.csv') roda]) includesSubString: 'dentro da pasta']].
"muda a árvore: altera, inclui, exclui, move e mexe só na data"
(ImperiumArquivo em: arv , '\b.txt') gravar: 'outro conteúdo' substituindo: true.
(ImperiumArquivo em: arv , '\novo.txt') gravar: 'incluído'.
(ImperiumProcesso powershell: '$a = ''' , arv , '''; Move-Item -LiteralPath "$a\sub2\fundo\F2.txt" "$a\Vazia\Movido.txt"; Remove-Item -LiteralPath "$a\A.txt"; (Get-Item -LiteralPath "$a\sub2\copia.txt").LastWriteTime = "2026-01-02 03:04:05"').
(ImperiumInventario de: arv em: base , '\depois.csv') comHash; excluir: '*.pyc'; roda.
teste value: 'comparação com hash: incluído, alterado, movido e só a data' value: [
	x := (ImperiumInventario compara: csvA com: base , '\depois.csv') resumo.
	(#('incluídos: 1' 'alterados: 1' 'movidos/renomeados: 1' 'só a data mudou: 1') allSatisfy: [:t | x includesSubString: t]) or: [x]].

"---------- banco (só com a conexão padrão configurada) ----------"
banco := [ImperiumBanco valor: 'select 1'. true] on: Error do: [:e | e return: false].
banco
	ifFalse: [linhas add: 'banco: sem conexão, testes do banco pulados']
	ifTrue: [
		teste value: 'ImperiumBanco %s, %%, $1 e literal com %' value: [
			(ImperiumBanco valor: 'select %s + %s' com: #(3 4)) = 7 and: [
			(ImperiumBanco valor: 'select $1 || ''x''' com: #('ção')) = 'çãox' and: [
			(ImperiumBanco valor: 'select 17 %% %s' com: #(5)) = 2 and: [
			(ImperiumBanco valor: 'select count(*) from (values (''abc''), (''xbc'')) v(t) where t like ''a%''') = 1 and: [
			(ImperiumBanco consulta: 'select generate_series(1, 500)') size = 500]]]]].
		teste value: 'ImperiumBanco texto: número com 2 casas no padrão brasileiro' value: [
			x := ImperiumBanco texto: 'select 1234.5::numeric a, -0.004::numeric b'.
			((x includesSubString: '1.234,50') and: [x includesSubString: '0,00']) or: [x]].
		teste value: 'ImperiumBanco cru: valores como o banco dá' value: [
			x := ImperiumBanco cru: #('select 1 a' 'select 2.50 b').
			((x includesSubString: '# select 1 a') and: [x includesSubString: '2.50']) or: [x]].
		teste value: 'ImperiumBanco recusa escrita' value: [([ImperiumBanco consulta: 'delete from exemplo'. ''] on: ImperiumPgErro do: [:e | e return: e messageText]) beginsWith: 'Recusado (somente leitura)'].
		ImperiumBanco fecha].
linhas add: 'OK ' , ok printString , ' / FALHA ' , falha printString.
(ImperiumArquivo em: base , '\resultado.txt') gravar: (ImperiumTexto junta: linhas).
ImperiumTexto junta: ((linhas select: [:l | l beginsWith: 'FALHA']) , {linhas last})
