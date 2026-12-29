"Teste da linguagem de texto simples (Imperium-Linguagem.st): frase, ficha, explicar, erros e as ilhas banco, pasta, arquivo e comando.
 Uso: roda_cuis.ps1 -Script G:\Meu Drive\Imperium\nucleo\linguagem\teste.st -Imagem agente_L -Recriar [arquivo_do_banco.env]
 Sem argumento, banco = o da variável IMPERIUM_PG_ENV (ou as variáveis PG* do ambiente); qualquer PostgreSQL serve, porque as
 consultas usam só o catálogo (pg_catalog.pg_type dos tipos de oid abaixo de 30, que é igual em toda instalação). Nada se grava no banco.
 Arquivos de teste e resultado em %LOCALAPPDATA%\imperium_trabalho\imperium_L\ (teste_resultado.txt). Última linha: OK n / FALHA n."
| args pasta saida anota ok falhas t L F Fi P E w esc r p erro sqlDe antes txt |
args := Smalltalk startUpScriptArguments.
Compiler evaluate: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\linguagem\carrega.st') asFileEntry fileContents.
L := Smalltalk at: #ImperiumLinguagem. F := Smalltalk at: #ImperiumFrase. Fi := Smalltalk at: #ImperiumFicha. E := Smalltalk at: #ImperiumErroLinguagem.
P := Smalltalk at: #ImperiumPontePg.
P arquivoConfiguracao: (args size >= 1 ifTrue: [args at: 1] ifFalse: [nil]).
pasta := ((Smalltalk at: #ImperiumLibPq) variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_L'.
pasta asDirectoryEntry assureExistence.
w := pasta , '\'.
saida := (w , 'teste_resultado.txt') asFileEntry.
saida forceWriteStreamDo: [:s | s nextPutAll: 'TESTE DA LINGUAGEM - ' , Date today printString , ' ' , Time now printString; newLine].
anota := [:x | saida appendStreamDo: [:s | s nextPutAll: x asString; newLine]].
esc := [:nome :conteudo | (w , nome) asFileEntry forceWriteStreamDo: [:s | s nextPutAll: conteudo]].
esc value: 'itens_conferir.txt' value: 'bool
int4
text
nao_tipo
int8
xyz
'.
esc value: 'esperados.txt' value: 'Imperium-PonteProcesso.st
teste_processo.st
LEIA-ME.md
Imperium-PonteJson.st
exemplos.st
'.
esc value: 'notas.csv' value: 'nota;fornecedor;filial;valor;data
101;Alfa Cimentos;01;149000.25;2026-11-20
102;Alfa Cimentos;01;344000.50;2026-12-01
103;Beta Aços;02;1000000.00;2026-12-10
104;Gama Elétrica;02;12500.00;2026-12-15
105;Beta Aços;02;980.75;2026-12-18
106;Delta Areia;01;55.00;2026-12-19
'.
ok := 0. falhas := 0.
t := [:nome :bloco | | v |
	v := [bloco value] on: Error do: [:ex | ex return: 'ERRO ' , ex class name , ': ' , ex messageText asString].
	(v == true or: [(v isString and: [v beginsWith: 'OK'])])
		ifTrue: [ok := ok + 1. anota value: 'OK     ' , nome , (v isString ifTrue: [' | ' , v] ifFalse: [''])]
		ifFalse: [falhas := falhas + 1. anota value: 'FALHA  ' , nome , ' | ' , v printString]].
"erro: texto da mensagem do ImperiumErroLinguagem que a compilação (ou a execução) levanta"
erro := [:texto | [(L compilar: texto) executar. 'sem erro'] on: E do: [:e | e return: e messageText]].
sqlDe := [:texto | | c ps | c := (L compilar: texto) consultas last. ps := OrderedCollection new. c sqlEm: nil params: ps explicando: true colunaUnica: nil].

"---------- compilação e explicar (não executa) ----------"
"Banco do teste: pg_catalog.pg_type, que todo PostgreSQL tem. Os tipos de oid abaixo de 30 são sempre os mesmos 14
 (bool, bytea, char, name, int8, int2, int2vector, int4, regproc, text, oid, tid, xid, cid)."
t value: '01 frase do banco vira SQL com $n' value: [
	r := sqlDe value: 'do banco, tabela pg_catalog.pg_type, onde typlen = 4 e typbyval = falso, some typlen por typcategory'.
	r = 'select typcategory, sum(typlen) as soma from pg_catalog.pg_type where typlen = $1 and typbyval = $2 group by typcategory' ifTrue: ['OK ' , r] ifFalse: [r]].
t value: '02 explicar mostra os parâmetros' value: [
	r := L explicar: 'do banco, tabela pg_catalog.pg_type, onde typlen = 4 e typbyval = falso, some typlen por typcategory'.
	(r includesSubString: '$1 = 4; $2 = falso') ifTrue: ['OK'] ifFalse: [r]].
t value: '03 explicar não executa (nenhuma consulta nova ao banco)' value: [
	antes := P default consultas.
	L explicar: 'do banco, tabela pg_catalog.pg_type, onde typlen = 4, os 3 maiores por oid'.
	L explicar: 'rode no python "print(1)"'.
	P default consultas = antes ifTrue: ['OK ' , antes printString , ' consultas antes e depois'] ifFalse: [P default consultas printString]].
t value: '04 os 3 maiores depois da conta = order by soma desc limit 3' value: [
	r := sqlDe value: 'do banco, tabela pg_catalog.pg_type, onde typlen = 4, some typlen por typtype, os 3 maiores'.
	(r endsWith: 'group by typtype order by soma desc nulls last limit 3') ifTrue: ['OK'] ifFalse: [r]].
t value: '05 contém vira ilike com parâmetro' value: [
	p := (F compilar: 'do banco, tabela pg_catalog.pg_type, onde typname contém "50%"') consultas first.
	txt := OrderedCollection new.
	r := p sqlEm: nil params: txt explicando: true colunaUnica: nil.
	((r endsWith: 'typname::text ilike $1') and: [txt first = '%50\%%']) ifTrue: ['OK ' , txt first] ifFalse: [r , ' ' , txt printString]].
t value: '06 frase do banco dentro de frase do banco = um SQL só' value: [
	r := sqlDe value: 'do banco, tabela pg_catalog.pg_type, onde typlen está em (do banco, tabela pg_catalog.pg_type, onde typname = "int4", colunas typlen), colunas typname typlen'.
	(r = 'select typname, typlen from pg_catalog.pg_type where typlen in (select typlen from pg_catalog.pg_type where typname = $1)') ifTrue: ['OK'] ifFalse: [r]].
t value: '07 ficha e frase dão o mesmo SQL' value: [ | a b |
	a := sqlDe value: 'do banco, tabela pg_catalog.pg_type, onde typlen = 4 e typbyval = falso, some typlen por typcategory, os 1 maiores'.
	b := sqlDe value: 'fonte: banco pg_catalog.pg_type
onde: typlen = 4 e typbyval = falso
somar: typlen
agrupar: typcategory
maiores: 1'.
	a = b ifTrue: ['OK'] ifFalse: [a , ' <> ' , b]].
t value: '08 sem acento e com acento são a mesma palavra (média / media, contém / contem)' value: [
	(sqlDe value: 'do banco, tabela pg_catalog.pg_type, Média de typlen por typcategory') = (sqlDe value: 'do banco, tabela pg_catalog.pg_type, media de typlen por typcategory')].
t value: '09 descobre ficha x frase' value: [
	((L ehFicha: '# comentário
fonte: pasta "c:\x"') and: [(L ehFicha: 'da pasta "C:\x", arquivos *.st') not]) ifTrue: ['OK'] ifFalse: [false]].
t value: '10 explicar do comando mostra programa e argumentos' value: [
	r := L explicar: 'rode "git log --oneline -3" em "C:\exemplo\repositorio"'.
	(r includesSubString: 'programa git, argumentos [log] [--oneline] [-3] (na pasta "C:\exemplo\repositorio")') ifTrue: ['OK'] ifFalse: [r]].

"---------- execução nas ilhas ----------"
t value: '11 banco: soma de typlen por typbyval (false = 70, true = 32)' value: [
	p := (L compilar: 'do banco, tabela pg_catalog.pg_type, onde oid < 30 e typlen > 0, some typlen por typbyval, ordenado por typbyval') executar.
	((p linhas first = {false. 70}) and: [(p linhas last at: 2) = 32]) ifTrue: ['OK ' , p printString] ifFalse: [p texto]].
t value: '12 banco: os 3 maiores por oid (o primeiro é cid, de tamanho 4)' value: [
	p := (L compilar: 'do banco, tabela pg_catalog.pg_type, onde oid < 30, colunas oid typname typlen, os 3 maiores por oid') executar.
	((p size = 3) and: [((p linhas first at: 2) = 'cid') and: [(p linhas first last) = 4]]) ifTrue: ['OK'] ifFalse: [p texto]].
t value: '13 banco: conte por typlen (3 2 1 5 1 1 1)' value: [
	p := (L compilar: 'do banco, tabela pg_catalog.pg_type, onde oid < 30, conte por typlen, ordenado por typlen') executar.
	((p coluna: 'contagem') asArray = #(3 2 1 5 1 1 1)) ifTrue: ['OK'] ifFalse: [p texto]].
t value: '14 banco: valor com aspas vai como parâmetro (sem injeção)' value: [
	p := (L compilar: 'do banco, tabela pg_catalog.pg_type, onde typname = "x'' or 1=1 --", conte') executar.
	p valor = 0 ifTrue: ['OK 0 linhas'] ifFalse: [p texto]].
t value: '15 pasta: arquivos *.st da pasta da linguagem' value: [
	p := (L compilar: 'da pasta "G:\Meu Drive\Imperium\nucleo\linguagem", arquivos *.st, colunas nome') executar.
	((p coluna: 'nome') includes: 'Imperium-Linguagem.st') ifTrue: ['OK ' , p size printString , ' arquivos'] ifFalse: [p texto]].
t value: '16 pasta: os 2 maiores em ordem decrescente de tamanho' value: [
	p := (L compilar: 'da pasta "G:\Meu Drive\Imperium\nucleo\linguagem", os 2 maiores') executar.
	((p size = 2) and: [((p coluna: 'tamanho') first) >= ((p coluna: 'tamanho') last)]) ifTrue: ['OK'] ifFalse: [p texto]].
t value: '17 pasta: conte por extensao' value: [
	p := (L compilar: 'da pasta "G:\Meu Drive\Imperium\nucleo\linguagem", conte por extensao') executar.
	(p colunas = #('extensao' 'contagem') and: [(p linhas detect: [:l | l first = 'st'] ifNone: [nil]) notNil]) ifTrue: ['OK ' , (p linhas collect: [:l | l first , '=' , l last printString]) printString] ifFalse: [p texto]].
t value: '18 arquivo de texto: linhas contendo' value: [
	p := (L compilar: 'do arquivo "' , w , 'esperados.txt", linhas contendo "imperium-"') executar.
	p size = 2 ifTrue: ['OK'] ifFalse: [p texto]].
t value: '19 csv: onde valor > 100, some valor por filial (soma exata)' value: [
	p := (L compilar: 'do arquivo "' , w , 'notas.csv", onde valor > 100, some valor por filial') executar.
	(p linhas first = {'01'. 49300075 / 100}) ifTrue: ['OK ' , (L texto: (p linhas first last))] ifFalse: [p texto]].
t value: '20 csv: média de valor (duas casas)' value: [
	p := (L compilar: 'do arquivo "' , w , 'notas.csv", onde filial = "02", média de valor') executar.
	(L texto: p valor) = '337826.92' ifTrue: ['OK 337826.92'] ifFalse: [L texto: p valor]].
t value: '21 csv: contém sem acento nem caixa (aços = ACOS)' value: [
	p := (L compilar: 'do arquivo "' , w , 'notas.csv", onde fornecedor contém "ACOS"') executar.
	p size = 2 ifTrue: ['OK'] ifFalse: [p texto]].
t value: '22 csv: data como valor (aaaa-mm-dd)' value: [
	p := (L compilar: 'do arquivo "' , w , 'notas.csv", onde data >= 2026-12-15, conte') executar.
	p valor = 3 ifTrue: ['OK'] ifFalse: [p texto]].
t value: '23 comando python, linhas contendo' value: [
	p := (L compilar: 'rode no python "for i in range(5): print(''linha'', i)", linhas contendo "3"') executar.
	(p size = 1 and: [(p linhas first last) = 'linha 3']) ifTrue: ['OK'] ifFalse: [p texto]].
t value: '24 comando programa com pasta (dir da pasta da linguagem)' value: [
	p := (L compilar: 'rode "cmd /c dir /b *.st" em "G:\Meu Drive\Imperium\nucleo\linguagem"') executar.
	((p size >= 3) and: [(p coluna: 'linha') includes: 'Imperium-Linguagem.st']) ifTrue: ['OK ' , p origem] ifFalse: [p texto]].
t value: '25 cruzamento banco x arquivo na mesma frase (nomes da lista que não são tipos)' value: [
	p := (L compilar: 'do arquivo "' , w , 'itens_conferir.txt", onde linha não está em (do banco, tabela pg_catalog.pg_type, onde oid < 30, colunas typname)') executar.
	((p coluna: 'linha') asArray = #('nao_tipo' 'xyz')) ifTrue: ['OK ' , (p coluna: 'linha') printString] ifFalse: [p texto]].
t value: '26 cruzamento pasta x arquivo na mesma frase (esperados que faltam)' value: [
	p := (L compilar: 'do arquivo "' , w , 'esperados.txt", onde linha não está em (da pasta "G:\Meu Drive\Imperium\nucleo\pontes", colunas nome)') executar.
	((p coluna: 'linha') asArray = #('Imperium-PonteJson.st' 'exemplos.st')) ifTrue: ['OK'] ifFalse: [p texto]].
t value: '27 guarde como + está em nome.coluna na frase seguinte' value: [
	p := L compilar: 'do banco, tabela pg_catalog.pg_type, onde oid < 30, colunas typname typlen, guarde como tipos
do arquivo "' , w , 'itens_conferir.txt", onde linha está em tipos.typname'.
	p executar.
	(p resposta includesSubString: 'int8') & ((p resultados at: 'tipos') size = 14) & (p resposta lines first = 'linha 2: 4 linhas x 2 colunas')
		ifTrue: ['OK ' , p resposta lines first] ifFalse: [p resposta]].
t value: '28 só o último aparece; mostre N corta a resposta' value: [
	p := L compilar: 'do arquivo "' , w , 'notas.csv", guarde como notas
de notas, onde filial = "01", mostre 1
de notas, conte'.
	p executar.
	r := p resposta lines.
	((r first = 'linha 2: 3 linhas x 5 colunas') and: [(r includes: '... mais 2 linhas') and: [r last = '6']]) ifTrue: ['OK'] ifFalse: [p resposta]].
t value: '29 fichas encadeadas por nome (banco -> arquivo)' value: [
	r := L rodar: 'ficha: tipos
fonte: banco pg_catalog.pg_type
onde: oid < 30
colunas: typname, typlen

ficha: fora
fonte: arquivo "' , w , 'itens_conferir.txt"
onde: linha não está em tipos.typname
mostrar: sim'.
	(r lines first = 'fora: 2 linhas x 2 colunas') ifTrue: ['OK'] ifFalse: [r]].
t value: '30 ficha de pasta com subpastas e maiores' value: [
	r := L rodar: 'fonte: pasta "G:\Meu Drive\Imperium"
arquivos: *.ps1 com subpastas
maiores: 2
colunas: nome, tamanho'.
	(r lines first = 'linha 1: 2 linhas x 2 colunas' or: [r lines first beginsWith: 'linha 1: 2 linhas x 2 colunas (de']) ifTrue: ['OK ' , r lines first] ifFalse: [r]].

"---------- erros em português ----------"
t value: '31 palavra desconhecida: linha, palavra e o que cabia' value: [
	r := erro value: '# consulta
do banco, tabela pg_catalog.pg_type, ordene por typname'.
	((r beginsWith: 'linha 2: não entendi ''ordene''') and: [(r includesSubString: 'aqui cabem: onde, some <coluna>, conte') and: [r includesSubString: 'ordenado por <coluna>, os N maiores']]) ifTrue: ['OK ' , r] ifFalse: [r]].
t value: '32 começo desconhecido lista as fontes' value: [
	r := erro value: 'pegue o banco'.
	((r beginsWith: 'linha 1: não entendi ''pegue''') and: [r includesSubString: 'do banco, tabela <esquema.tabela>']) ifTrue: ['OK'] ifFalse: [r]].
t value: '33 aspas sem fechar' value: [
	r := erro value: 'da pasta "C:\x'.
	(r includesSubString: 'aspas abertas e não fechadas') ifTrue: ['OK'] ifFalse: [r]].
t value: '34 coluna inexistente da pasta, na compilação' value: [
	r := erro value: 'da pasta "C:\x", os 3 maiores por tamanhoo'.
	((r includesSubString: '''tamanhoo'': essa coluna não existe aqui') and: [r includesSubString: 'nome, extensao, tamanho']) ifTrue: ['OK'] ifFalse: [r]].
t value: '35 nome não guardado' value: [
	r := erro value: 'de notas, conte'.
	(r includesSubString: '''notas'': não conheço esse nome') ifTrue: ['OK'] ifFalse: [r]].
t value: '36 ficha: chave desconhecida com sugestão' value: [
	r := erro value: 'fonte: banco pg_catalog.pg_type
ordenar: typname'.
	((r beginsWith: 'linha 2: não entendi ''ordenar''') and: [r includesSubString: 'você quis dizer ''ordem''']) ifTrue: ['OK ' , r] ifFalse: [r]].
t value: '37 ficha: sem dois-pontos' value: [
	r := erro value: 'fonte: banco pg_catalog.pg_type
limite 5'.
	(r beginsWith: 'linha 2: ''limite'': falta o dois-pontos') ifTrue: ['OK'] ifFalse: [r]].
t value: '38 ficha: chave repetida' value: [
	r := erro value: 'fonte: banco pg_catalog.pg_type
limite: 5
limite: 6'.
	(r includesSubString: 'linha 3: ''limite'': chave repetida') ifTrue: ['OK'] ifFalse: [r]].
t value: '39 banco: coluna inexistente traz as colunas da tabela' value: [
	r := erro value: 'do banco, tabela pg_catalog.pg_type, onde valorx > 1'.
	((r beginsWith: 'linha 1: o banco respondeu: PostgreSQL 42703') and: [r includesSubString: 'typname']) ifTrue: ['OK'] ifFalse: [r]].
t value: '40 caractere estranho (tentativa de ; no nome da tabela)' value: [
	r := erro value: 'do banco, tabela pg_catalog.pg_type;drop'.
	(r includesSubString: ''';'': caractere que a linguagem não usa') ifTrue: ['OK'] ifFalse: [r]].
t value: '41 linhas contendo no banco não cabe' value: [
	r := erro value: 'do banco, tabela pg_catalog.pg_type, linhas contendo "x"'.
	(r includesSubString: 'linhas contendo só cabe em arquivo de texto e comando') ifTrue: ['OK'] ifFalse: [r]].
t value: '42 os N maiores sem coluna e sem conta' value: [
	r := erro value: 'do banco, tabela pg_catalog.pg_type, os 5 maiores'.
	(r includesSubString: 'diga por qual coluna') ifTrue: ['OK'] ifFalse: [r]].
t value: '43 duas contas na mesma frase' value: [
	r := erro value: 'do banco, tabela pg_catalog.pg_type, conte, some typlen'.
	(r includesSubString: 'só uma conta') ifTrue: ['OK'] ifFalse: [r]].
t value: '44 operador que falta na condição' value: [
	r := erro value: 'do banco, tabela pg_catalog.pg_type, onde typlen 40'.
	((r includesSubString: 'não entendi ''40''') and: [r includesSubString: 'contém, não contém']) ifTrue: ['OK'] ifFalse: [r]].
t value: '45 arquivo que não existe (erro na execução, com a linha)' value: [
	r := erro value: 'do arquivo "' , w , 'nao_existe.txt", conte'.
	(r includesSubString: 'esse arquivo não existe') ifTrue: ['OK'] ifFalse: [r]].
t value: '46 rodar devolve ERRO em texto, sem exceção' value: [
	r := L rodar: 'do banco, tabela pg_catalog.pg_type, ordene'.
	(r beginsWith: 'ERRO linha 1') ifTrue: ['OK'] ifFalse: [r]].

"---------- casos que ficaram de fora na 1a rodada (retomada de 25/12/2026) ----------"
esc value: 'aspas.csv' value: 'nome,cidade,valor
"Silva, João","Rio de Janeiro, RJ",10
"Aço ""A""",Recife,5
Lima,"Natal, RN",7
'.
esc value: 'br.csv' value: 'item;valor
1;1.234,56
2;0,44
3;10
4;1.000.000,00
'.
t value: '47 rode no cmd (dois comandos com &)' value: [
	p := (L compilar: 'rode no cmd "echo um& echo dois"') executar.
	((p coluna: 'linha') asArray = #('um' 'dois')) ifTrue: ['OK ' , p origem] ifFalse: [p texto]].
t value: '48 rode no bash (; e | dentro do comando)' value: [
	p := (L compilar: 'rode no bash "echo um; echo dois | tr a-z A-Z"') executar.
	((p coluna: 'linha') asArray = #('um' 'DOIS')) ifTrue: ['OK ' , p origem] ifFalse: [p texto]].
t value: '49 csv com aspas e vírgula dentro do campo' value: [
	p := (L compilar: 'do arquivo "' , w , 'aspas.csv", onde cidade contém "janeiro"') executar.
	((p size = 1) and: [(p linhas first at: 1) = 'Silva, João' and: [(p linhas first at: 2) = 'Rio de Janeiro, RJ' and: [(p linhas first at: 3) = '10']]])
		ifTrue: ['OK ' , (p linhas first at: 1)] ifFalse: [p texto]].
t value: '50 csv: aspas duplas dentro do campo e soma das 3 linhas' value: [
	p := (L compilar: 'do arquivo "' , w , 'aspas.csv"') executar.
	((p coluna: 'nome') asArray = #('Silva, João' 'Aço "A"' 'Lima')) & ((L compilar: 'do arquivo "' , w , 'aspas.csv", some valor') executar valor = 22)
		ifTrue: ['OK'] ifFalse: [(p coluna: 'nome') printString]].
t value: '51 número com vírgula decimal (1.234,56) soma e compara' value: [ | s n |
	s := (L compilar: 'do arquivo "' , w , 'br.csv", some valor') executar valor.
	n := (L compilar: 'do arquivo "' , w , 'br.csv", onde valor > 1000, conte') executar valor.
	(s = (100124500 / 100) and: [n = 2]) ifTrue: ['OK soma ' , (L texto: s) , ', acima de 1000: 2'] ifFalse: [(L texto: s) , ' / ' , n printString]].
t value: '52 vírgula decimal: o que é e o que não é número' value: [ | casos |
	casos := {'1.234,56' -> (123456 / 100). '12,5' -> (25 / 2). '-0,75' -> (-3 / 4). '1.000.000,00' -> 1000000.
		'1,234.56' -> nil. '1.23,4' -> nil. '1,2,3' -> nil. ',5' -> nil. '1.234' -> (1234 / 1000)}.
	r := casos reject: [:a | (L numeroDe: a key) = a value].
	r isEmpty ifTrue: ['OK ' , casos size printString , ' casos'] ifFalse: [(r collect: [:a | a key -> (L numeroDe: a key)]) printString]].
t value: '53 pasta com mais de 20.000 arquivos: corta e avisa' value: [ | dir s0 seg c |
	dir := w , 'muitos'.
	s0 := Time millisecondClockValue.
	c := (Smalltalk at: #ImperiumProcesso) powershell: '$d = ''' , dir , '''; New-Item -ItemType Directory -Force $d | Out-Null; 1..20050 | ForEach-Object { [IO.File]::WriteAllText("$d\a$_.txt", "x") }; (Get-ChildItem $d -File).Count'.
	s0 := Time millisecondClockValue - s0.
	seg := Time millisecondClockValue.
	p := (L compilar: 'da pasta "' , dir , '", conte') executar.
	seg := Time millisecondClockValue - seg.
	r := p cabecalho.
	((c saida withBlanksTrimmed = '20050') and: [p valor = 20000 and: [r includesSubString: 'aviso: a pasta tem 20050 arquivos; só os 20000 primeiros entram na conta']])
		ifTrue: ['OK ' , r , ' (leitura e conta em ' , seg printString , ' ms; criação dos arquivos ' , s0 printString , ' ms)'] ifFalse: [c saida , ' | ' , r]].
t value: '54 pasta grande com filtro de nome abaixo do teto: sem aviso' value: [
	p := (L compilar: 'da pasta "' , w , 'muitos", arquivos a1????.txt, conte') executar.
	((p valor = 10000) and: [p aviso isNil]) ifTrue: ['OK ' , p cabecalho] ifFalse: [p cabecalho , ' valor ' , p valor printString]].
"remove só a pasta de arquivos que este teste criou"
(Smalltalk at: #ImperiumProcesso) powershell: 'Remove-Item -LiteralPath ''' , w , 'muitos'' -Recurse -Force'.
t value: '55 limpeza da pasta de 20.050 arquivos do teste' value: [
	(w , 'muitos') asDirectoryEntry exists not].

"---------- rodada 3 (25/12/2026): defeito 15 (valor longo), roteiro de vários passos, fontes cadastradas ----------"
t value: '56 defeito 15: valor de 100 KB e de 1 MB entre aspas em tempo linear' value: [ | grande f t1 t2 c1 c2 |
	grande := [:n | 'do arquivo "' , w , 'notas.csv", onde fornecedor contém "' , (String new: n withAll: $x) , 'ç"'].
	f := grande value: 100000.
	t1 := Time millisecondClockValue. c1 := (L compilar: f) executar. t1 := Time millisecondClockValue - t1.
	f := grande value: 1000000.
	t2 := Time millisecondClockValue. p := L compilar: f. c2 := p executar. t2 := Time millisecondClockValue - t2.
	r := ((p consultas first condicoes first) instVarNamed: 'valor') size.
	((c1 size = 0) and: [c2 size = 0 and: [r = 1000001 and: [t1 < 1000 and: [t2 < 10000]]]])
		ifTrue: ['OK 100 KB em ' , t1 printString , ' ms; 1 MB em ' , t2 printString , ' ms (compilar + rodar)'] ifFalse: [{t1. t2. r. c1 size. c2 size} printString]].
t value: '57 defeito 15 na ficha e no juntar: (200 mil pedaços)' value: [ | t1 t2 s |
	t1 := Time millisecondClockValue.
	p := L compilar: 'fonte: arquivo "' , w , 'notas.csv"
onde: fornecedor contém "' , (String new: 1000000 withAll: $y) , '"'.
	t1 := Time millisecondClockValue - t1.
	t2 := Time millisecondClockValue.
	s := L juntar: ((1 to: 200000) collect: [:i | 'ab']).
	t2 := Time millisecondClockValue - t2.
	((s size = 400000) and: [t1 < 10000 and: [t2 < 3000]]) ifTrue: ['OK ficha de 1 MB em ' , t1 printString , ' ms; juntar de 200 mil em ' , t2 printString , ' ms'] ifFalse: [{t1. t2. s size} printString]].
t value: '58 roteiro de 3 passos encadeados: uma resposta só e curta' value: [
	p := L compilar: 'do banco, tabela pg_catalog.pg_type, onde oid < 30, colunas typname, guarde como tipos
do arquivo "' , w , 'itens_conferir.txt", onde linha está em tipos.typname, guarde como dentro
de dentro, conte'.
	p executar.
	((p resposta lines asArray = #('linha 3: 1 linha x 1 coluna' 'contagem' '4')) and: [(p resumo subStrings: ';') size = 3])
		ifTrue: ['OK resposta de ' , p resposta size printString , ' caracteres; resumo: ' , p resumo] ifFalse: [p resposta , ' | ' , p resumo]].
t value: '59 erro na execução diz o passo e o porquê, em uma linha' value: [
	r := erro value: 'do arquivo "' , w , 'notas.csv", guarde como notas
do arquivo "' , w , 'nao_existe.txt", guarde como x
de notas, conte'.
	((r beginsWith: 'passo 2 de 3 (linha 2): ') and: [(r includesSubString: 'esse arquivo não existe') and: [(r includes: Character lf) not]])
		ifTrue: ['OK ' , r] ifFalse: [r]].
t value: '60 erro de compilação no 3o passo diz o passo' value: [
	r := erro value: 'do arquivo "' , w , 'notas.csv", guarde como notas
de notas, conte
de notas, ordene por valor'.
	(r beginsWith: 'passo 3 (linha 3): não entendi ''ordene''') ifTrue: ['OK'] ifFalse: [r]].
L registraFonte: 'numeros' bloco: [:alvo | (1 to: alvo asNumber) collect: [:i | Dictionary new at: 'n' put: i; at: 'quadrado' put: i * i; yourself]]
	colunas: #('n' 'quadrado') explica: 'quadrados de 1 a n'.
L registraFonte: 'matriz' bloco: [:alvo | #(#('Item' 'Valor') #('a' 10) #('b' 20))].
L registraFonte: 'quebra' bloco: [:alvo | 1 / 0].
t value: '61 fonte cadastrada por bloco, na frase e na ficha, sem mexer no analisador' value: [ | a b |
	a := (L compilar: 'dos numeros "5", onde n > 2, some quadrado') executar valor.
	b := (L compilar: 'fonte: numeros "4"
somar: quadrado') executar valor.
	(a = 50 and: [b = 30]) ifTrue: ['OK 50 e 30'] ifFalse: [{a. b} printString]].
t value: '62 fonte cadastrada: colunas conferidas na compilação' value: [
	r := erro value: 'dos numeros "3", onde cubo > 1'.
	(r includesSubString: '''cubo'': essa coluna não existe aqui; aqui cabem: n, quadrado') ifTrue: ['OK'] ifFalse: [r]].
t value: '63 fonte que devolve matriz com cabeçalho (como Range Value do Excel)' value: [
	(L compilar: 'da matriz "Plan1!A1:B3", some valor') executar valor = 30].
t value: '64 erro dentro da fonte cadastrada: passo, fonte e causa numa linha' value: [
	r := erro value: 'dos numeros "2", guarde como a
da quebra "x", conte'.
	((r beginsWith: 'passo 2 de 2 (linha 2): ''quebra'': a fonte falhou: ZeroDivide') and: [(r includes: Character lf) not]) ifTrue: ['OK ' , r] ifFalse: [r]].
t value: '65 explicar mostra a fonte cadastrada sem executar' value: [
	r := L explicar: 'dos numeros "5", some quadrado'.
	(r includesSubString: 'numeros "5" (quadrados de 1 a n)') ifTrue: ['OK'] ifFalse: [r]].
t value: '66 cadastro recusa palavra da gramática e nome igual a fonte' value: [ | a b |
	a := [L registraFonte: 'banco' bloco: [:x | x]. 'aceitou'] on: E do: [:e | e return: e messageText].
	b := erro value: 'dos numeros "2", guarde como matriz'.
	((a includesSubString: 'essa palavra é da gramática') and: [b includesSubString: 'esse nome é de uma fonte cadastrada'])
		ifTrue: ['OK'] ifFalse: [a , ' | ' , b]].
t value: '67 fonte cadastrada aparece na lista do que cabe; esquecida, some' value: [ | a b |
	a := erro value: 'pegue os numeros'.
	L esqueceFonte: 'numeros'.
	b := erro value: 'dos numeros "2"'.
	((a includesSubString: 'da numeros "..."') and: [(b includesSubString: 'não entendi') and: [(b includesSubString: 'da numeros') not]])
		ifTrue: ['OK'] ifFalse: [a , ' | ' , b]].
L esqueceFonte: 'matriz'. L esqueceFonte: 'quebra'.
t value: '68 defeito achado: resultado do banco guardado vem inteiro (todas as funções do pg_proc), não só 200' value: [ | n |
	n := P default valor: 'select count(*) from pg_catalog.pg_proc'.
	p := L compilar: 'do banco, tabela pg_catalog.pg_proc, colunas proname, guarde como funcoes
de funcoes, conte'.
	p executar.
	((n > 200) and: [(p resultados at: 'funcoes') size = n and: [p resposta lines last = n printString]]) ifTrue: ['OK ' , n printString] ifFalse: [p resumo]].
t value: '69 consulta de tela do banco sem limite avisa o corte de 200' value: [
	p := (L compilar: 'do banco, tabela pg_catalog.pg_proc, colunas proname') executar.
	((p size = 200) and: [(p cabecalho includesSubString: '(de ') or: [p cabecalho includesSubString: 'aviso: o banco tinha mais de 200 linhas']])
		ifTrue: ['OK ' , p cabecalho] ifFalse: [p cabecalho]].

anota value: ''.
anota value: 'OK ' , ok printString , ' / FALHA ' , falhas printString , ' (gravado em ' , Date today printString , ' ' , Time now printString , ')'.
