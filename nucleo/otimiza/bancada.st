"Bancada do agente B (25/12/2026): forma anterior × Imperium, tarefa a tarefa (tarefas.txt), com o resultado conferido.
 Rodar pelo bancada.ps1 (sobe o servidor agente_B na porta 47410 e roda este script numa cópia da imagem, agente_B_banc).
 Argumentos opcionais: <repetições (5)> <só estas tarefas, separadas por vírgula>.
 Saídas: %LOCALAPPDATA%\imperium_trabalho\imperium_B\bancada_resultado.json, bancada_log.txt e nucleo\otimiza\tabela_bancada.md."
| args raiz local interm fixa token porta b marc posix ctB lb lat srvTeste rep so post r t0 otim ws arqTabela nomeTarefas sufixo imgSrv |
args := Smalltalk startUpScriptArguments.
rep := (args at: 1 ifAbsent: ['5']) asNumber.
so := (#('-' 'todas') includes: (args at: 2 ifAbsent: ['todas'])) ifTrue: [#()] ifFalse: [(args at: 2) subStrings: ','].
nomeTarefas := args at: 3 ifAbsent: ['tarefas.txt'].
sufixo := args at: 4 ifAbsent: [''].
(#('-' 'nenhum') includes: sufixo) ifTrue: [sufixo := ''].
imgSrv := args at: 5 ifAbsent: ['agente_B'].
raiz := (Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']).
local := Smalltalk imageName asFileEntry parent parent parent parent pathName.
interm := local , '\imperium_trabalho\imperium_B'.
fixa := interm , '\bancada'.
token := interm , '\token.txt'.
porta := 47410.
fixa asDirectoryEntry assureExistence.
(fixa , '\recentes2') asDirectoryEntry assureExistence.
(interm , '\bancada_log.txt') asFileEntry forceWriteStreamDo: [:s | s nextPutAll: 'bancada ' , DateAndTime now printString; newLine].

"1. classes da bancada (ficam fora da imagem final)"
(raiz , '\nucleo\otimiza\Imperium-Otimiza-Bancada.st') asFileEntry readStreamDo: [:s | s fileInInformingTo: [:p | nil]].
(raiz , '\nucleo\sistema\servidor_teste.st') asFileEntry readStreamDo: [:s | s fileInInformingTo: [:p | nil]].
ctB := Smalltalk at: #ImperiumBancada.

"2. arquivos de teste (nascem uma vez; nada se apaga)"
(ImperiumArquivo em: fixa , '\pequeno.txt') existe ifFalse: [
	ws := WriteStream on: String new.
	1 to: 120 do: [:i | ws nextPutAll: 'linha ' , i printString , ': texto de teste com ''aspas'' e acentuação (ção, ã, é)'; nextPut: Character lf].
	(ImperiumArquivo em: fixa , '\pequeno.txt') gravar: ws contents].
(ImperiumArquivo em: fixa , '\dados.json') existe ifFalse: [
	(ImperiumArquivo em: fixa , '\dados.json') gravar: (ImperiumJson escreverIndentado: (OrderedDictionary new
		at: 'origem' put: 'bancada'; at: 'dados' put: ((1 to: 500) collect: [:i | OrderedDictionary new at: 'nome' put: 'nome_' , (i - 1) printString; at: 'valor' put: i * 3; yourself]) asArray; yourself))].
(ImperiumArquivo em: fixa , '\tabela.csv') existe ifFalse: [
	ws := WriteStream on: String new.
	ws nextPutAll: 'grupo,valor'; nextPut: Character lf.
	1 to: 1000 do: [:i | ws nextPutAll: (String with: ('ABCDE' at: i \\ 5 + 1)); nextPut: $,; print: i \\ 97; nextPut: Character lf].
	(ImperiumArquivo em: fixa , '\tabela.csv') gravar: ws contents].
(ImperiumArquivo em: fixa , '\pagina.html') existe ifFalse: [
	ws := WriteStream on: String new.
	ws nextPutAll: '<!DOCTYPE html><html lang="pt-BR"><head><meta charset="utf-8"><title>Relatório de teste</title><style>td{padding:2px}</style></head><body><h1>Relatório de teste</h1><p>Página gerada pela bancada.</p><table><thead><tr><th>Item</th><th>Descrição</th><th>Valor</th></tr></thead><tbody>'; nextPut: Character lf.
	1 to: 100 do: [:i | ws nextPutAll: '<tr><td>' , i printString , '</td><td class="d">serviço número ' , i printString , ' com ação</td><td class="v">' , (i * 7) printString , '</td></tr>'; nextPut: Character lf].
	ws nextPutAll: '</tbody></table><ul>'.
	1 to: 20 do: [:i | ws nextPutAll: '<li><a href="docs/doc' , i printString , (i odd ifTrue: ['.pdf'] ifFalse: ['.html']) , '">documento ' , i printString , '</a></li>'; nextPut: Character lf].
	ws nextPutAll: '</ul></body></html>'.
	(ImperiumArquivo em: fixa , '\pagina.html') gravar: ws contents].
1 to: 4 do: [:i | | a |
	a := ImperiumArquivo em: fixa , '\recentes2\r' , i printString , '.txt'.
	a existe ifFalse: [a gravar: 'arquivo ' , i printString. (Delay forMilliseconds: 1100) wait]].

"3. servidor HTTP de teste na porta 47411 (o do agente O, aqui só usado)"
srvTeste := (Smalltalk at: #ImperiumServidorTeste) naPorta: 47411.

"4. o servidor do Imperium (agente_B, 47410): banco só leitura e memória de frases nesta pasta"
post := [:codigo | ((ImperiumHttp new limite: 120; cabecalho: 'X-Token' valor: (ImperiumArquivo em: token) texto withBlanksTrimmed; yourself)
	post: 'http://127.0.0.1:' , porta printString , '/eval' corpo: codigo tipo: 'text/plain; charset=utf-8') texto].
r := post value: 'ImperiumPontePg arquivoConfiguracao: nil. ImperiumNatural arquivoDeFrases: ''' , interm , '\frases_bancada_' , (Time millisecondClockValue printString) , '.json''. [ImperiumPontePg default valor: ''select 1''] on: Error do: [:e | (e messageText copyReplaceAll: ''password='' with: ''senha='') ]'.
(interm , '\bancada_log.txt') asFileEntry appendStreamDo: [:s | s nextPutAll: 'preparo do servidor: ' , r; newLine].

"5. latência do modelo (mediana entre um resultado de ferramenta e a próxima mensagem) da linha de base"
lat := 3381.
(ImperiumArquivo em: interm , '\linha_de_base.json') existe ifTrue: [
	lat := (ImperiumJson deArquivo: interm , '\linha_de_base.json') em: 'latencia_modelo_ms.p50'].

"6. marcadores e tarefas"
posix := [:w | '/' , (String with: w first asLowercase) , ((w copyFrom: 3 to: w size) copyReplaceAll: '\' with: '/')].
marc := Dictionary new.
marc at: 'P' put: local , '\Programs\Cuis\Packages'.
marc at: 'BIG' put: (marc at: 'P') , '\BaseImageTests.pck.st'.
marc at: 'MED' put: (marc at: 'P') , '\Features\JSON.pck.st'.
marc at: 'F' put: fixa.
marc at: 'SMALL' put: fixa , '\pequeno.txt'.
marc at: 'J' put: fixa , '\dados.json'.
marc at: 'C' put: fixa , '\tabela.csv'.
marc at: 'R' put: fixa , '\recentes2'.
marc at: 'U' put: 'http://127.0.0.1:47411'.
"{PG} e {CX}: scripts Python da forma anterior, na pasta da variável IMPERIUM_SCRIPTS (as tarefas que os usam falham sem eles)"
marc at: 'PG' put: (posix value: (((Smalltalk at: #ImperiumWin32) variavel: 'IMPERIUM_SCRIPTS') ifNil: ['C:\scripts']) , '\pg.py').
marc at: 'CX' put: (posix value: (((Smalltalk at: #ImperiumWin32) variavel: 'IMPERIUM_SCRIPTS') ifNil: ['C:\scripts']) , '\cx.py').
#('P' 'BIG' 'MED' 'F' 'SMALL' 'J' 'C' 'R') do: [:k | marc at: k , 'b' put: (posix value: (marc at: k))].
"os nomes com sufixo b vêm antes na troca, para {Pb} não virar {P}b"
marc := (marc associations asArray sort: [:x :y | x key size >= y key size]) inject: OrderedDictionary new into: [:d :as | d at: as key put: as value. d].

b := ctB new.
b porta: porta; arquivoToken: token; impSh: '/g/Meu Drive/Imperium/servidor/imperium.sh'; repeticoes: rep; latenciaModelo: lat;
	log: interm , '\bancada_log.txt'.
b imagem: imgSrv.
b lerTarefas: raiz , '\nucleo\otimiza\' , nomeTarefas marcadores: marc.
so isEmpty ifFalse: [b tarefas removeAll: (b tarefas reject: [:x | so includes: x id])].
t0 := Time millisecondClockValue.
b rodar.

"7. otimizações sem par na forma anterior: ajuda curta × ajuda por reflexão; lote × chaves; cru × printString"
otim := OrderedCollection new.
(sufixo isEmpty ifFalse: [#()] ifTrue: [#(#('ajuda geral' 'ImperiumAjuda texto: ''''' 'Imperium ajuda')
  #('ajuda de um assunto (arquivos)' 'ImperiumAjuda texto: ''ImperiumArquivo''' 'Imperium ajuda: ''arquivo''')
  #('ajuda de um assunto (banco)' 'ImperiumAjuda texto: ''ImperiumPontePg''' 'Imperium ajuda: ''sql''')
  #('texto com aspas (20 linhas de .st)' '(ImperiumArquivo em: ''{MED}'') primeiras: 20' 'Imperium cru: ((ImperiumArquivo em: ''{MED}'') primeiras: 20)')
  #('tabela do banco (18 linhas)' '(ImperiumPontePg default query: ''select n.nspname, count(*) n from pg_class c join pg_namespace n on n.oid = c.relnamespace where c.relkind in (''''r'''',''''v'''') and n.nspname not in (''''pg_catalog'''',''''information_schema'''',''''pg_toast'''') group by 1 order by 1'') texto: 50' 'Imperium sql: ''select n.nspname, count(*) n from pg_class c join pg_namespace n on n.oid = c.relnamespace where c.relkind in (''''r'''',''''v'''') and n.nspname not in (''''pg_catalog'''',''''information_schema'''',''''pg_toast'''') group by 1 order by 1''')
  #('tabela grande (200 linhas)' '(ImperiumPontePg default query: ''select oid, proname, pronargs from pg_catalog.pg_proc order by 1'' limite: 200) texto: 200' 'Imperium sql: ''select oid, proname, pronargs from pg_catalog.pg_proc order by 1''')
  #('saída longa de comando (seq 1 5000)' '(ImperiumBash rodar: ''seq 1 5000'') saida' 'Imperium sh: ''seq 1 5000''')
  #('onde aparece um texto em 35 .st' '(ImperiumPasta em: ''{P}'') procurar: ''requires'' em: ''*.st''' 'Imperium grep: ''requires'' em: ''{P}'' arquivos: ''*.st'''))]) 
	do: [:par | | antes depois ta td ma md |
		antes := (par at: 2) copyReplaceAll: '{MED}' with: (marc at: 'MED').
		antes := antes copyReplaceAll: '{P}' with: (marc at: 'P').
		depois := (par at: 3) copyReplaceAll: '{MED}' with: (marc at: 'MED').
		depois := depois copyReplaceAll: '{P}' with: (marc at: 'P').
		ma := ImperiumEstatistica new. md := ImperiumEstatistica new.
		rep timesRepeat: [ma add: (ImperiumMedida ms: [ta := post value: antes]). md add: (ImperiumMedida ms: [td := post value: depois])].
		otim add: {par first. antes size. ta size. ma mediana. depois size. td size. md mediana}].

"8. resultado"
(interm , '\bancada_resultado' , sufixo , '.json') asFileEntry forceWriteStreamDo: [:s |
	s nextPutAll: (ImperiumJson escreverIndentado: (OrderedDictionary new
		at: 'data' put: DateAndTime now printString; at: 'repeticoes' put: rep; at: 'latencia_modelo_ms' put: lat;
		at: 'estimador' put: 'tokens = caracteres / 3,5 + 30 por chamada';
		at: 'tarefas' put: b comoJson;
		at: 'otimizacoes' put: (otim collect: [:o | OrderedDictionary new at: 'nome' put: o first; at: 'pedido_antes' put: (o at: 2); at: 'resposta_antes' put: (o at: 3); at: 'ms_antes' put: (o at: 4); at: 'pedido_depois' put: (o at: 5); at: 'resposta_depois' put: (o at: 6); at: 'ms_depois' put: (o at: 7); yourself]) asArray;
		yourself))].
arqTabela := raiz , '\nucleo\otimiza\tabela_bancada' , sufixo , '.md'.
ws := WriteStream on: String new.
ws nextPutAll: '# Bancada do agente B: forma anterior × Imperium'; nextPut: Character lf; nextPut: Character lf.
ws nextPutAll: 'Rodada de ' , DateAndTime now printString , '; ' , rep printString , ' repetições (mediana); tokens = caracteres / 3,5 + 30 por chamada; tempo total = tempo de relógio + chamadas × ' , lat printString , ' ms (latência mediana do modelo na linha de base). Duração: ' , (ImperiumTexto duracao: Time millisecondClockValue - t0) , '.'; nextPut: Character lf; nextPut: Character lf.
ws nextPutAll: b tabela; nextPut: Character lf.
ws nextPutAll: '## Otimizações (Imperium sem × com o pacote Imperium-Otimiza)'; nextPut: Character lf; nextPut: Character lf.
ws nextPutAll: '| Caso | Pedido antes → depois (car.) | Resposta antes → depois (car.) | Ganho na resposta | ms antes → depois |'; nextPut: Character lf.
ws nextPutAll: '|---|---|---|---|---|'; nextPut: Character lf.
otim do: [:o |
	ws nextPutAll: '| '; nextPutAll: o first; nextPutAll: ' | '; print: (o at: 2); nextPutAll: ' → '; print: (o at: 5);
		nextPutAll: ' | '; print: (o at: 3); nextPutAll: ' → '; print: (o at: 6);
		nextPutAll: ' | '; print: (b ganho: (o at: 3) depois: (o at: 6)); nextPutAll: ' % | ';
		print: (o at: 4); nextPutAll: ' → '; print: (o at: 7); nextPutAll: ' |'; nextPut: Character lf].
(ImperiumArquivo em: arqTabela) existe
	ifTrue: [(ImperiumArquivo em: arqTabela) gravar: ws contents substituindo: true]
	ifFalse: [(ImperiumArquivo em: arqTabela) gravar: ws contents].
(ImperiumArquivo em: interm , '\linha_de_base.json') existe ifTrue: [| txt arqR |
	txt := ctB resumo: (ImperiumJson deArquivo: interm , '\bancada_resultado' , sufixo , '.json') dado linhaDeBase: (ImperiumJson deArquivo: interm , '\linha_de_base.json') dado.
	arqR := ImperiumArquivo em: raiz , '\nucleo\otimiza\resumo_ponderado' , sufixo , '.md'.
	arqR existe ifTrue: [arqR gravar: txt substituindo: true] ifFalse: [arqR gravar: txt]].
srvTeste parar.
(interm , '\bancada_log.txt') asFileEntry appendStreamDo: [:s | s nextPutAll: 'FIM ' , (ImperiumTexto duracao: Time millisecondClockValue - t0); newLine].
Transcript show: 'bancada: ' , (b tarefas count: [:x | x medidas at: 'bateu' ifAbsent: [false]]) printString , ' de ' , b tarefas size printString , ' bateram; tabela em ' , arqTabela; newLine.
'ok'
