"Teste da ilha NAVEGADOR/HTML (agente W), em imagem limpa.
 Uso: roda_cuis.ps1 -Script ""G:\Meu Drive\Imperium\nucleo\navegador\teste.st"" -Imagem agente_W -Recriar -Limite 400 [<resultado.txt>]
 Grava uma linha por verificação ('ok nome: detalhe' ou 'FALHA nome: motivo') e, na última linha, 'OK n / FALHA n'.
 Só páginas locais: arquivos criados numa pasta nova por rodada em %LOCALAPPDATA%\imperium_trabalho\imperium_W\teste
 e um servidor HTTP em Smalltalk (WebServer) só em 127.0.0.1:47401, fechado no fim. A porta 47400 (do agente W, sem
 ninguém escutando) serve de 'conexão recusada'. Nenhum site externo. O Edge roda sem janela, com o perfil próprio;
 no fim confere que não sobrou msedge.exe com esse perfil."
| args lf H Pg N A T L E PS W base dir saidaArq anota teste confere nOk nFalha r p t srv porta url urlArq servir html
  grande ws k antesPids depoisPids novos meus tempos t0 ms mediaHttp mediaEdge tab arq paginaJs paginaRel paginaMal
  paginaForm paginaAcento latin bytesLatin f nav png pdf rt rtHtml rtPag lista |
args := Smalltalk startUpScriptArguments.
ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\navegador\carrega.st') asFileEntry.
H := Smalltalk at: #ImperiumHtml. Pg := Smalltalk at: #ImperiumPagina. N := Smalltalk at: #ImperiumNavegador. A := Smalltalk at: #ImperiumArquivo.
T := Smalltalk at: #ImperiumTexto. L := Smalltalk at: #ImperiumTabela. E := Smalltalk at: #ImperiumErro. PS := Smalltalk at: #ImperiumPowerShell.
W := Smalltalk at: #ImperiumWin32.
lf := String with: Character lf.
base := (W variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_W'.
saidaArq := (args size >= 1 ifTrue: [args at: 1] ifFalse: [base , '\resultado_teste.txt']) asFileEntry.
saidaArq forceWriteStreamDo: [:s | s nextPutAll: 'teste Imperium-Navegador ' , Date today printString , ' ' , Time now printString ,
	' (Undeclared: ' , (Smalltalk at: #Undeclared) keys asArray printString , ')'; newLine].
anota := [:x | saidaArq appendStreamDo: [:s | s nextPutAll: x asString; newLine]].
nOk := 0. nFalha := 0.
teste := [:nome :bloco | | res |
	res := [bloco value] on: Error do: [:e | e return: 'FALHOU: erro Smalltalk: ' , e description].
	(res isString and: [res beginsWith: 'FALHOU'])
		ifTrue: [nFalha := nFalha + 1. anota value: 'FALHA ' , nome , ': ' , (res copyFrom: 9 to: res size)]
		ifFalse: [nOk := nOk + 1. anota value: 'ok ' , nome , ': ' , (res asString copyReplaceAll: lf with: ' ⏎ ')]].
confere := [:condicao :detalhe | condicao ifTrue: [detalhe] ifFalse: ['FALHOU: ' , detalhe]].
dir := base , '\teste\rodada ' , ((DateAndTime now printString copyFrom: 1 to: 19) copyReplaceAll: ':' with: '-') , '\pasta com espaço e ação'.
dir asDirectoryEntry assureExistence.

"---------- páginas de teste ----------"
paginaAcento := '<!DOCTYPE html><html><head><meta charset="utf-8"><title>Ação &amp; reação</title></head><body>',
	'<h1>Relatório de medição</h1><p>Concreto: &ccedil;&atilde;o &#231;&#xE3;o &eacute; &mdash; &euro; 10 &#x1F642; 漢字</p>',
	'<p>linha<br>quebrada</p><table id="t"><tr><th>Serviço</th><th>Situação</th></tr><tr><td>Fundação</td><td>Concluída</td></tr></table>',
	'<a href="b.html">próxima página</a></body></html>'.
paginaMal := '<html><body><div class=a><p>um<p>dois<ul><li>x<li>y</ul></div></div></span><b><i>negrito</b> depois</i>',
	'<table><td>solto</td><tr><td>a<td>b</table><p title=sem aspas>fim < 3 e 4 > 2 &naoexiste; &amp <!-- comentário <p>não</p> -->',
	'<SCRIPT>if (a<b) document.write("</p>")</SCRIPT><img src=x.png alt="foto"><br/><textarea>&lt;b&gt;</textarea><!-- sem fim <p>sumiu'.
paginaJs := '<html><head><meta charset="utf-8"><title>JS ação</title></head><body><p id="a">original</p><script>',
	'document.getElementById("a").textContent="mudou pelo JS ção";',
	'var t=document.createElement("table");t.id="tj";t.innerHTML="<tr><th>Nome</th><th>Valor</th></tr><tr><td>José</td><td>10</td></tr>";document.body.appendChild(t);',
	'setTimeout(function(){var e=document.createElement("span");e.id="tarde";e.textContent="depois de 500 ms";document.body.appendChild(e);},500);',
	'</script></body></html>'.
paginaRel := '<html><head><title>Relativos</title></head><body>',
	'<a href="irmao.html">1</a><a href="../acima.html">2</a><a href="../../../raiz.html">3</a><a href="/abs/x.html">4</a>',
	'<a href="?q=1">5</a><a href="#topo">6</a><a href="//outro.local/p">7</a><a href="https://exemplo.local/a">8</a>',
	'<a href="mailto:a@b.c">9</a><a href="./img/../foto%20x.png">10</a><a href="">11</a><a href="docs/relatório ação.pdf">12</a>',
	'<a href=" espaço.html ">13</a><a><img alt="sem href"></a><a href="z.html"><img src="i.png" alt="imagem"></a></body></html>'.
paginaForm := '<html><body><form action="enviar?x=1" id="f1"><input name="usuario" value="José"><input type="password" name="senha" value="segredo123">',
	'<input type="hidden" name="tk" value="abc"><input type="checkbox" name="lembrar" checked><input type="radio" name="r" value="1">',
	'<select name="uf"><option value="PB">Paraíba<option value="PE" selected>Pernambuco</select>',
	'<select name="m" multiple><option selected>a<option>b<option selected>c</select><textarea name="obs">linha  um</textarea>',
	'<button type="submit" name="ok" value="sim">Enviar</button></form>',
	'<form method="post" action="/login"><input name="u"><input type="password" name="p"></form></body></html>'.

"Latin-1 (bytes que não são UTF-8 válido): ação em ISO-8859-1"
bytesLatin := #[60 112 62 97 231 227 111 32 233 60 47 112 62].

"página de ~1 MB: tabela de 4.500 linhas, um link por linha"
ws := WriteStream on: (String new: 1100000).
ws nextPutAll: '<html><head><meta charset="utf-8"><title>Grande</title></head><body><table id="g"><thead><tr><th>Nº</th><th>Serviço</th><th>Local</th><th>Quantidade</th><th>Link</th></tr></thead><tbody>'.
1 to: 4500 do: [:x |
	ws nextPutAll: '<tr class="l"><td>'; print: x; nextPutAll: '</td><td>Execução de alvenaria de vedação com bloco cerâmico, item número '; print: x;
		nextPutAll: '</td><td>Bloco ação, pavimento térreo e 1º andar</td><td>'; print: x * 3; nextPutAll: ',50</td><td><a href="item/'; print: x; nextPutAll: '.html">ver item '; print: x; nextPutAll: '</a></td></tr>'; nextPutAll: lf].
ws nextPutAll: '</tbody></table></body></html>'.
grande := ws contents.

"arquivos no disco (file://)"
(A em: dir , '\acento.html') gravar: paginaAcento.
(A em: dir , '\js.html') gravar: paginaJs.
(A em: dir , '\rel.html') gravar: paginaRel.
(A em: dir , '\grande.html') gravar: grande.

"---------- servidor HTTP local (WebServer, só 127.0.0.1) ----------"
porta := 47401.
url := 'http://127.0.0.1:' , porta printString.
servir := [:req :conteudo :tipo | [req sendResponseCode: 200 content: (T bytesDe: conteudo) asString type: tipo close: true] on: Error do: [:e | e return: nil]].
srv := (Smalltalk at: #WebServer) new.
srv addService: '/acento.html' action: [:req | servir value: req value: paginaAcento value: 'text/html; charset=utf-8'].
srv addService: '/js.html' action: [:req | servir value: req value: paginaJs value: 'text/html; charset=utf-8'].
srv addService: '/rel/sub/pagina.html' action: [:req | servir value: req value: paginaRel value: 'text/html; charset=utf-8'].
srv addService: '/grande.html' action: [:req | servir value: req value: grande value: 'text/html; charset=utf-8'].
srv addService: '/latin1.html' action: [:req | [req sendResponseCode: 200 content: bytesLatin asString type: 'text/html; charset=iso-8859-1' close: true] on: Error do: [:e | e return: nil]].
srv addService: '/lento' action: [:req | [(Delay forSeconds: 15) wait. servir value: req value: '<p>tarde</p>' value: 'text/html'] on: Error do: [:e | e return: nil]].
srv listenOn: porta interface: #[127 0 0 1].

"msedge.exe antes (todos os pids e os do perfil W)"
antesPids := ((PS rodar: 'Get-Process msedge -ErrorAction SilentlyContinue | ForEach-Object { $_.Id }') linhas reject: [:x | x withBlanksTrimmed isEmpty]) asSet.
meus := N processosDoPerfil.
teste value: 'ambiente: Edge achado e nenhum msedge do perfil W antes' value: [
	confere value: (N disponivel and: [meus isEmpty]) value: N executavel , ' · msedge antes: ' , antesPids size printString].

"---------- leitor: acento, entidades, título, texto visível ----------"
teste value: 'leitor: acento UTF-8 e entidades (nomeadas, decimais, hexadecimais, emoji)' value: [
	p := H ler: paginaAcento.
	t := p texto.
	confere value: (p titulo = 'Ação & reação' and: [(t includesSubString: 'ção ção é — € 10 🙂 漢字') and: [t includesSubString: 'Relatório de medição']])
		value: p titulo , ' | ' , (T corta: t em: 90)].
teste value: 'leitor: br e blocos viram linhas; título fora do texto visível' value: [
	p := H ler: paginaAcento.
	confere value: ((p contendo: 'linha') asArray = #('linha') and: [(p contendo: 'quebrada') size = 1 and: [(p texto includesSubString: 'reação') not]])
		value: (p primeiras: 4) printString].
teste value: 'leitor: Latin-1 (bytes que não são UTF-8) vira texto correto' value: [
	p := H ler: bytesLatin.
	confere value: p texto = 'ação é' value: p texto printString].
teste value: 'leitor: texto visível sem script, style, hidden e display:none' value: [
	p := H ler: '<style>.x{}</style><p>vê</p><script>var oculto=1</script><p hidden>esc1</p><div style="display: none">esc2</div><input type=hidden value=esc3><noscript>esc4</noscript><p>fim</p>'.
	confere value: p texto = ('vê' , lf , 'fim') value: p texto printString].

"---------- tabelas ----------"
teste value: 'tabela: colspan e rowspan espalhados na grade' value: [
	p := H ler: '<table><tr><th>A</th><th>B</th><th>C</th></tr><tr><td colspan="2">ab</td><td rowspan="2">c</td></tr><tr><td>1</td><td>2</td></tr><tr><td rowspan=0>z</td><td colspan=2>x</td></tr><tr><td>y</td></tr></table>'.
	tab := p tabela: 1.
	confere value: (tab colunas = #('A' 'B' 'C') and: [tab linhas = #(#('ab' 'ab' 'c') #('1' '2' 'c') #('z' 'x' 'x') #('z' 'y' ''))])
		value: (tab texto: 5) printString].
teste value: 'tabela: cabeçalho em duas linhas (thead) dá nomes compostos; caption vira rótulo' value: [
	p := H ler: '<table><caption>Relatório ação</caption><thead><tr><th colspan=2>Período</th><th rowspan=2>Total</th></tr><tr><th>Início</th><th>Fim</th></tr></thead><tbody><tr><td>01/11</td><td>30/11</td><td>R$ 1.234.567,89</td></tr></tbody></table>'.
	tab := p tabela: 1.
	confere value: (tab colunas = #('Período / Início' 'Período / Fim' 'Total') and: [tab rotulo = 'Relatório ação' and: [(tab coluna: 'Total') first = 'R$ 1.234.567,89']])
		value: tab colunas printString , ' ' , tab rotulo printString].
teste value: 'tabela: aninhada fica separada; sem th as colunas são c1, c2...' value: [
	p := H ler: '<table><tr><td>fora<table><tr><td>dentro</td></tr></table></td><td>2</td></tr></table>'.
	confere value: (p tabelas size = 2 and: [((p tabela: 1) colunas = #('c1' 'c2')) and: [(p tabela: 2) linhas = #(#('dentro'))]])
		value: p tabelas printString].

"---------- HTML malformado ----------"
teste value: 'malformado: p, li e td sem fechar; fim sem início; aninhamento errado' value: [
	p := H ler: paginaMal.
	confere value: ((p busca: 'div.a p') size = 2 and: [(p busca: 'li') size = 2 and: [(p texto includesSubString: 'negrito depois') and: [
		(p tabela: 1) linhas = #(#('solto' '') #('a' 'b'))]]])
		value: (p busca: 'div.a p') printString , ' · ' , (p tabela: 1) linhas printString].
teste value: 'malformado: atributo sem aspas, < solto, entidade desconhecida, & sem ;, comentário e SCRIPT em maiúsculas' value: [
	p := H ler: paginaMal.
	t := p texto.
	confere value: ((p primeiro: 'p[title=sem]') notNil and: [(t includesSubString: 'fim < 3 e 4 > 2 &naoexiste; &') and: [
		(t includesSubString: 'não') not and: [(t includesSubString: 'document') not and: [(t includesSubString: 'sumiu') not]]]])
		value: (T corta: t em: 160) printString].
teste value: 'malformado: textarea com entidade e img vazia' value: [
	p := H ler: paginaMal.
	confere value: ((p primeiro: 'textarea') textoLinha = '<b>' and: [((p primeiro: 'img') atributo: 'alt') = 'foto'])
		value: (p primeiro: 'textarea') printString].
teste value: 'malformado: lixo puro não quebra (bytes 0-255, < e & soltos)' value: [
	p := H ler: ((1 to: 3000) collect: [:x | #(60 38 62 34 39 47 33 45 0 255 200 10 32 97 116 100) atRandom]) asByteArray.
	confere value: (p printString size < 200) value: p printString].

"---------- busca ----------"
teste value: 'busca: tag, #id, .classe, [atributo=valor] e descendência' value: [
	p := H ler: '<div id="m" class="caixa azul"><a class="x" href="/1">um</a><span><a href="/2" data-k="v">dois</a></span></div><a href="/3">três</a>'.
	confere value: ((p busca: 'a') size = 3 and: [(p primeiro: '#m') tag = 'div' and: [(p busca: '.caixa.azul') size = 1 and: [
		(p busca: 'div a') size = 2 and: [(p busca: 'div span a') size = 1 and: [(p primeiro: 'a[data-k=v]') textoLinha = 'dois' and: [(p busca: 'a.x') size = 1]]]]]])
		value: (p busca: 'div a') printString].

"---------- formulários ----------"
teste value: 'formulário: campos, ação resolvida, senha mascarada, select e checkbox' value: [
	p := H ler: paginaForm url: 'http://127.0.0.1:47401/pasta/form.html'.
	f := p formularios first.
	r := f valores.
	confere value: (f acao = 'http://127.0.0.1:47401/pasta/enviar?x=1' and: [f metodo = 'GET' and: [(r at: 'senha') = '***' and: [
		(r at: 'usuario') = 'José' and: [(r at: 'lembrar') = 'on' and: [(r at: 'r') = '' and: [(r at: 'uf') = 'PE' and: [(r at: 'm') = 'a, c' and: [
		(r at: 'obs') = 'linha um' and: [(f printString includesSubString: 'segredo') not and: [(p formularios at: 2) metodo = 'POST']]]]]]]]]])
		value: f printString].
teste value: 'formulário: a senha não aparece em lugar nenhum da resposta' value: [
	p := H ler: paginaForm.
	t := p formularios printString , (p formularios first campos texto: 20) , p printString.
	confere value: (t includesSubString: 'segredo') not value: (T corta: (p formularios first campos texto: 3) em: 120)].

"---------- links relativos ----------"
teste value: 'links: relativos resolvidos (., .., /, ?, #, //, esquema, vazio, acento, espaço)' value: [
	p := H ler: paginaRel url: url , '/rel/sub/pagina.html'.
	lista := p links coluna: 'url'.
	confere value: (lista asArray = {
		url , '/rel/sub/irmao.html'. url , '/rel/acima.html'. url , '/raiz.html'. url , '/abs/x.html'.
		url , '/rel/sub/pagina.html?q=1'. url , '/rel/sub/pagina.html#topo'. 'http://outro.local/p'. 'https://exemplo.local/a'.
		'mailto:a@b.c'. url , '/rel/sub/foto%20x.png'. url , '/rel/sub/pagina.html'. url , '/rel/sub/docs/relatório ação.pdf'.
		url , '/rel/sub/espaço.html'. url , '/rel/sub/z.html'} and: [(p links coluna: 'texto') last = 'imagem'])
		value: (p links texto: 3) printString].
teste value: 'links: base href e página em file:// com espaço e acento no caminho' value: [
	p := H ler: '<base href="/outra/base/"><a href="z.html">z</a>' url: url , '/a/b.html'.
	r := H arquivo: dir , '\rel.html'.
	confere value: ((p links coluna: 'url') first = (url , '/outra/base/z.html') and: [
		((r links coluna: 'url') first endsWith: '/pasta%20com%20espa%C3%A7o%20e%20a%C3%A7%C3%A3o/irmao.html') and: [(r links coluna: 'url') first beginsWith: 'file:///C:/']])
		value: (r links coluna: 'url') first].
teste value: 'links: filtro e urls distintas' value: [
	p := H ler: paginaRel url: url , '/rel/sub/pagina.html'.
	confere value: ((p links: 'exemplo') size = 1 and: [p urls size = 14]) value: (p links: 'exemplo') printString , ' · ' , p urls size printString].

"---------- página de 1 MB ----------"
teste value: 'grande: 1 MB lido sem navegador (texto em memória)' value: [
	t0 := Time millisecondClockValue.
	p := H ler: grande.
	tab := p tabela: 1.
	k := p links size.
	ms := Time millisecondClockValue - t0.
	confere value: (p tamanho > 1000000 and: [tab size = 4500 and: [k = 4500 and: [(tab colunas at: 2) = 'Serviço' and: [ms < 5000]]]])
		value: (T tamanhoLegivel: p tamanho) , ', ' , tab printString , ', ' , k printString , ' links, ' , ms printString , ' ms (leitura + tabela + links)'].
teste value: 'grande: 1 MB por HTTP local (ImperiumHtml get:)' value: [
	p := H get: url , '/grande.html'.
	confere value: (p ok and: [p codigo = 200 and: [(p tabela: 1) size = 4500]]) value: p printString].
teste value: 'grande: 1 MB pelo Edge sem janela (DOM depois do JavaScript)' value: [
	p := N abrir: url , '/grande.html'.
	confere value: (p ok and: [p tamanho > 1000000 and: [(p tabela: 1) size = 4500 and: [p links size = 4500]]]) value: p printString].

"---------- escritor -> leitor (ida e volta) ----------"
rt := (L colunas: #('Nome' 'Cidade' 'Observação') linhas: {{'José'. 'São Paulo'. 'a < b & c > d'}. {'Ana "Bia"'. 'Belo Horizonte'. '漢字 🙂'}}) rotulo: 'Pessoas ação'; yourself.
rtHtml := H pagina: 'Relatório ação' corpo: {H tabela: rt. H lista: #('um' 'dois & três' 'ç'). H paragrafo: 'fim <ok>'. H link: 'Ação' url: 'b.html?x=1&y=2'}.
teste value: 'escritor: página válida em UTF-8 (doctype, meta charset, lang, escape)' value: [
	confere value: ((rtHtml includesSubString: 'DOCTYPE html') and: [(rtHtml includesSubString: '<meta charset="utf-8">') and: [(rtHtml includesSubString: 'lang="pt-BR"') and: [
		(rtHtml includesSubString: 'a &lt; b &amp; c &gt; d') and: [(rtHtml includesSubString: 'Ana &quot;Bia&quot;') and: [rtHtml includesSubString: 'São Paulo']]]]])
		value: (T tamanhoLegivel: (T bytesDe: rtHtml) size)].
teste value: 'ida e volta: escritor -> leitor devolve a mesma tabela, lista, título e link' value: [
	rtPag := H ler: rtHtml.
	tab := rtPag tabela: 1.
	confere value: (rtPag titulo = 'Relatório ação' and: [tab colunas = rt colunas and: [tab linhas = rt linhas and: [tab rotulo = 'Pessoas ação' and: [
		((rtPag busca: 'li') collect: [:x | x textoLinha]) asArray = #('um' 'dois & três' 'ç') and: [
		(rtPag links coluna: 'url') first = 'b.html?x=1&y=2' and: [(rtPag contendo: 'fim <ok>') size = 1]]]]]])
		value: (tab texto: 2) printString].
teste value: 'ida e volta: gravado em disco (UTF-8 sem BOM) e relido; e pelo Edge' value: [
	arq := H gravar: rtHtml em: dir , '\ida_e_volta.html'.
	r := H arquivo: dir , '\ida_e_volta.html'.
	p := N abrir: dir , '\ida_e_volta.html'.
	confere value: ((arq bytes first: 3) asArray = #(60 33 68) and: [(r tabela: 1) linhas = rt linhas and: [(p tabela: 1) linhas = rt linhas and: [p titulo = 'Relatório ação']]])
		value: arq printString , ' · ' , p printString].
teste value: 'escritor: gravar não grava por cima' value: [
	r := [H gravar: '<p>outro</p>' em: dir , '\ida_e_volta.html'. 'gravou por cima'] on: E do: [:e | e return: 'recusou'].
	confere value: (r = 'recusou' and: [(H arquivo: dir , '\ida_e_volta.html') titulo = 'Relatório ação']) value: r].
teste value: 'escritor: outerHTML de um nó é HTML que o leitor relê igual' value: [
	p := H ler: paginaAcento.
	t := (p primeiro: 'table') html.
	r := H ler: t.
	confere value: ((r tabela: 1) linhas = (p tabela: 1) linhas and: [(r tabela: 1) colunas = #('Serviço' 'Situação')]) value: (T corta: t em: 100)].

"---------- Edge sem janela ----------"
teste value: 'edge: JavaScript altera o DOM (texto, tabela criada e setTimeout de 500 ms)' value: [
	p := N abrir: dir , '\js.html'.
	r := H arquivo: dir , '\js.html'.
	confere value: (p ok and: [(p texto includesSubString: 'mudou pelo JS ção') and: [(p primeiro: '#tarde') notNil and: [
		(p tabela: 1) linhas first = #('José' '10') and: [(r texto includesSubString: 'original') and: [r tabelas isEmpty]]]]])
		value: p printString , ' · estático: ' , r printString].
teste value: 'edge: página por HTTP local com acento e tabela' value: [
	p := N abrir: url , '/acento.html'.
	confere value: (p ok and: [p titulo = 'Ação & reação' and: [((p tabela: 1) coluna: 'Situação') first = 'Concluída' and: [
		(p links coluna: 'url') first = (url , '/b.html')]]])
		value: p printString].
teste value: 'edge: links relativos resolvidos contra a URL aberta' value: [
	p := N abrir: url , '/rel/sub/pagina.html'.
	confere value: ((p links coluna: 'url') asArray = ((H ler: paginaRel url: url , '/rel/sub/pagina.html') links coluna: 'url') asArray) value: (p links texto: 2) printString].
teste value: 'edge: tempo esgotado (servidor demora 15 s, limite 4 s)' value: [
	t0 := Time millisecondClockValue.
	p := (N new limite: 4; yourself) abrir: url , '/lento'.
	ms := Time millisecondClockValue - t0.
	confere value: (p tempoEsgotado and: [p ok not and: [ms < 12000 and: [p erro includesSubString: 'tempo esgotado']]]) value: p printString].
teste value: 'edge: arquivo inexistente' value: [
	p := N abrir: dir , '\nao existe.html'.
	confere value: (p ok not and: [p erro includesSubString: 'arquivo não existe']) value: p printString].
teste value: 'edge: conexão recusada (127.0.0.1:47400, ninguém escutando)' value: [
	p := N abrir: 'http://127.0.0.1:47400/x'.
	confere value: (p ok not and: [p erro includesSubString: 'conexão recusada']) value: p printString].
teste value: 'edge: foto em PNG e PDF da página' value: [
	png := N foto: dir , '\js.html' em: dir , '\foto.png'.
	pdf := N pdf: dir , '\acento.html' em: dir , '\pagina.pdf'.
	confere value: ((png bytes first: 4) asArray = #(137 80 78 71) and: [((pdf bytes first: 4) asArray = #(37 80 68 70))])
		value: png printString , ' · ' , pdf printString].
teste value: 'edge: foto não grava por cima' value: [
	r := [N foto: dir , '\js.html' em: dir , '\foto.png'. 'gravou por cima'] on: E do: [:e | e return: e messageText].
	confere value: (r includesSubString: 'já existe') value: r].
teste value: 'edge: foto: de página lida de texto (vai por um .html temporário)' value: [
	png := (H ler: paginaAcento) foto: dir , '\foto_texto.png'.
	confere value: (png existe and: [png tamanho > 1000]) value: png printString].

"---------- HTTP estático (sem navegador) ----------"
teste value: 'http: página com acento e tabela' value: [
	p := H get: url , '/acento.html'.
	confere value: (p ok and: [p origem = 'http' and: [p titulo = 'Ação & reação' and: [(p tabela: 1) size = 1]]]) value: p printString].
teste value: 'http: Latin-1 com charset no cabeçalho' value: [
	p := H get: url , '/latin1.html'.
	confere value: p texto = 'ação é' value: p texto printString].
teste value: 'http: JavaScript não roda (o DOM fica como veio)' value: [
	p := H get: url , '/js.html'.
	confere value: ((p texto includesSubString: 'original') and: [(p primeiro: '#tarde') isNil]) value: p printString].
teste value: 'http: tempo esgotado (limite 2 s)' value: [
	p := H get: url , '/lento' limite: 2.
	confere value: (p tempoEsgotado and: [p ok not]) value: p printString].
teste value: 'http: conexão recusada e rota inexistente' value: [
	p := H get: 'http://127.0.0.1:47400/x' limite: 5.
	r := H get: url , '/nada.html'.
	confere value: (p ok not and: [(p erro includesSubString: 'conexão recusada') and: [r ok not and: [r erro = 'HTTP 404']]]) value: p printString , ' · ' , r printString].
teste value: 'arquivo: inexistente dá erro sem exceção' value: [
	p := H arquivo: dir , '\nao existe.html'.
	confere value: (p ok not and: [p erro includesSubString: 'não existe']) value: p printString].

"---------- medição: estático x Edge (mesma página, 5 vezes) ----------"
teste value: 'medição: HTTP estático x Edge, mesma página (média de 5)' value: [
	tempos := OrderedCollection new.
	5 timesRepeat: [t0 := Time millisecondClockValue. H get: url , '/acento.html'. tempos add: Time millisecondClockValue - t0].
	mediaHttp := (tempos inject: 0 into: [:s :x | s + x]) / 5.
	tempos := OrderedCollection new.
	5 timesRepeat: [t0 := Time millisecondClockValue. N abrir: url , '/acento.html'. tempos add: Time millisecondClockValue - t0].
	mediaEdge := (tempos inject: 0 into: [:s :x | s + x]) / 5.
	confere value: mediaHttp < mediaEdge value: 'ImperiumHtml get: ' , (T umDecimal: mediaHttp) , ' ms · ImperiumNavegador abrir: ' , (T umDecimal: mediaEdge) , ' ms'].

"---------- respostas curtas ----------"
teste value: 'resposta curta: página, tabela, links, busca e navegador cabem numa linha' value: [
	p := H ler: grande.
	t := {p printString. (p tabela: 1) printString. p links printString. (p busca: 'td') printString. N new printString. p formularios printString}.
	confere value: ((t detect: [:x | x size > 1200 or: [x includesSubString: lf]] ifNone: [nil]) isNil and: [(t first size) < 200])
		value: (t collect: [:x | x size]) printString , ' caracteres · ' , t first].

"---------- fim: servidor e processos ----------"
srv destroy.
teste value: 'fim: servidor de teste fechado' value: [
	r := H get: url , '/acento.html' limite: 3.
	confere value: r ok not value: r printString].
(Delay forMilliseconds: 1500) wait.
depoisPids := ((PS rodar: 'Get-Process msedge -ErrorAction SilentlyContinue | ForEach-Object { $_.Id }') linhas reject: [:x | x withBlanksTrimmed isEmpty]) asSet.
novos := depoisPids reject: [:x | antesPids includes: x].
meus := N processosDoPerfil.
teste value: 'fim: nenhum msedge.exe do perfil W sobrou' value: [
	confere value: meus isEmpty value: 'msedge antes ' , antesPids size printString , ', depois ' , depoisPids size printString ,
		', novos fora do perfil W ' , novos size printString , ', do perfil W ' , meus size printString].

anota value: 'OK ' , nOk printString , ' / FALHA ' , nFalha printString.
Smalltalk quitPrimitive: 0
