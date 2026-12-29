"Exemplos reais da linguagem (frase e ficha), rodados, com a conta de caracteres.
 Uso: roda_cuis.ps1 -Script G:\Meu Drive\Imperium\nucleo\linguagem\exemplos.st -Imagem agente_L [arquivo_do_banco.env]
 Precisa dos arquivos de teste que o teste.st cria em %LOCALAPPDATA%\imperium_trabalho\imperium_L\ (rode o teste.st antes).
 Banco: qualquer PostgreSQL (as consultas usam só o catálogo pg_catalog.pg_type); sem argumento, vale a variável IMPERIUM_PG_ENV.
 Conta: com Imperium = texto simples + resposta; sem Imperium = o que a IA escreveria hoje (SQL ou comando do PowerShell que
 faz o mesmo) + a saída bruta que ela leria, rodados de verdade aqui. Chamadas de ferramenta e o envelope JSON não entram."
| args L P Pr w saida anota exemplos nl bloco total |
args := Smalltalk startUpScriptArguments.
Compiler evaluate: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\linguagem\carrega.st') asFileEntry fileContents.
L := Smalltalk at: #ImperiumLinguagem. P := Smalltalk at: #ImperiumPontePg. Pr := Smalltalk at: #ImperiumProcesso.
P arquivoConfiguracao: (args size >= 1 ifTrue: [args at: 1] ifFalse: [nil]).
w := ((Smalltalk at: #ImperiumLibPq) variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_L\'.
saida := (w , 'exemplos_resultado.md') asFileEntry.
saida forceWriteStreamDo: [:s | s nextPutAll: '<!-- gerado por exemplos.st em ' , Date today printString , ' -->'; newLine].
anota := [:x | saida appendStreamDo: [:s | s nextPutAll: x asString; newLine]].
nl := String with: Character lf.
bloco := [:texto | L juntar: ((texto lines) collect: [:l | '    ' , l , nl])].
total := {0. 0}.
"{código. título. texto. equivalentes {{#sql ou #ps. texto}}}"
exemplos := {
	{'F1'. 'banco: conta por tamanho do tipo'.
	 'do banco, tabela pg_catalog.pg_type, onde oid < 30, conte por typlen, ordenado por typlen'.
	 {{#sql. 'select typlen, count(*) as contagem from pg_catalog.pg_type where oid < 30 group by typlen order by typlen'}}}.
	{'F2'. 'banco: os 3 tipos de oid maior abaixo de 30'.
	 'do banco, tabela pg_catalog.pg_type, onde oid < 30, colunas oid typname typlen, os 3 maiores por oid'.
	 {{#sql. 'select oid, typname, typlen from pg_catalog.pg_type where oid < 30 order by oid desc limit 3'}}}.
	{'F3'. 'pasta: os 5 maiores .st, com subpastas'.
	 'da pasta "G:\Meu Drive\Imperium", arquivos *.st com subpastas, os 5 maiores, colunas nome tamanho'.
	 {{#ps. 'Get-ChildItem -Path ''G:\Meu Drive\Imperium'' -Filter *.st -Recurse | Sort-Object Length -Descending | Select-Object -First 5 Name, Length'}}}.
	{'F4'. 'comando: git log com "corrige"'.
	 'rode "git log --oneline -30" em "G:\Meu Drive\Imperium", linhas contendo "corrige", os primeiros 3'.
	 {{#ps. 'git -C ''G:\Meu Drive\Imperium'' log --oneline -30 | Select-String corrige | Select-Object -First 3'}}}.
	{'F5'. 'arquivo csv: soma por filial das notas acima de 100'.
	 'do arquivo "' , w , 'notas.csv", onde valor > 100, some valor por filial'.
	 {{#ps. 'Import-Csv ''' , w , 'notas.csv'' -Delimiter '';'' | Where-Object { [double]$_.valor -gt 100 } | Group-Object filial | ForEach-Object { [pscustomobject]@{ filial = $_.Name; soma = ($_.Group | Measure-Object valor -Sum).Sum } }'}}}.
	{'F6'. 'cruza banco x arquivo: nomes da lista que não são tipos do banco'.
	 'do arquivo "' , w , 'itens_conferir.txt", onde linha não está em (do banco, tabela pg_catalog.pg_type, onde oid < 30, colunas typname)'.
	 {{#ps. 'Get-Content ''' , w , 'itens_conferir.txt'''}.
	  {#sql. 'select x from unnest(array[''bool'',''int4'',''text'',''nao_tipo'',''int8'',''xyz'']) as x where x not in (select typname::text from pg_catalog.pg_type where oid < 30)'}}}.
	{'F7'. 'cruza pasta x arquivo: arquivos esperados que faltam na pasta'.
	 'do arquivo "' , w , 'esperados.txt", onde linha não está em (da pasta "G:\Meu Drive\Imperium\nucleo\pontes", colunas nome)'.
	 {{#ps. '$p = (Get-ChildItem ''G:\Meu Drive\Imperium\nucleo\pontes'').Name; Get-Content ''' , w , 'esperados.txt'' | Where-Object { $_ -notin $p }'}}}.
	{'F8'. 'encadeado: guarda os tipos e confere a lista contra eles'.
	 'do banco, tabela pg_catalog.pg_type, onde oid < 30, colunas typname typlen, guarde como tipos
do arquivo "' , w , 'itens_conferir.txt", onde linha está em tipos.typname'.
	 {{#ps. 'Get-Content ''' , w , 'itens_conferir.txt'''}.
	  {#sql. 'select typname, typlen from pg_catalog.pg_type where oid < 30 and typname in (''bool'',''int4'',''text'',''nao_tipo'',''int8'',''xyz'')'}}}.
	{'K1'. 'ficha, banco: soma de typlen por typbyval'.
	 'fonte: banco pg_catalog.pg_type
onde: oid < 30 e typlen > 0
somar: typlen
agrupar: typbyval'.
	 {{#sql. 'select typbyval, sum(typlen) as soma from pg_catalog.pg_type where oid < 30 and typlen > 0 group by typbyval'}}}.
	{'K2'. 'ficha, banco: média de typlen por typcategory, maiores primeiro'.
	 'fonte: banco pg_catalog.pg_type
onde: oid < 30 e typlen > 0
média: typlen
agrupar: typcategory
maiores: 2'.
	 {{#sql. 'select typcategory, round(avg(typlen)::numeric, 2) as media from pg_catalog.pg_type where oid < 30 and typlen > 0 group by typcategory order by media desc limit 2'}}}.
	{'K3'. 'ficha, pasta: os 5 maiores .st, com subpastas'.
	 'fonte: pasta "G:\Meu Drive\Imperium"
arquivos: *.st com subpastas
maiores: 5
colunas: nome, tamanho'.
	 {{#ps. 'Get-ChildItem -Path ''G:\Meu Drive\Imperium'' -Filter *.st -Recurse | Sort-Object Length -Descending | Select-Object -First 5 Name, Length'}}}.
	{'K4'. 'ficha, comando: git log com "corrige"'.
	 'fonte: comando "git log --oneline -30" em "G:\Meu Drive\Imperium"
contendo: "corrige"
limite: 3'.
	 {{#ps. 'git -C ''G:\Meu Drive\Imperium'' log --oneline -30 | Select-String corrige | Select-Object -First 3'}}}.
	{'K5'. 'ficha, arquivo csv: soma por fornecedor, 2 maiores'.
	 'fonte: arquivo "' , w , 'notas.csv"
agrupar: fornecedor
somar: valor
maiores: 2'.
	 {{#ps. 'Import-Csv ''' , w , 'notas.csv'' -Delimiter '';'' | Group-Object fornecedor | ForEach-Object { [pscustomobject]@{ fornecedor = $_.Name; soma = ($_.Group | Measure-Object valor -Sum).Sum } } | Sort-Object soma -Descending | Select-Object -First 2'}}}.
	{'K6'. 'fichas encadeadas, banco x arquivo: nomes que não são tipos'.
	 'ficha: tipos
fonte: banco pg_catalog.pg_type
onde: oid < 30
colunas: typname

ficha: fora
fonte: arquivo "' , w , 'itens_conferir.txt"
onde: linha não está em tipos.typname'.
	 {{#ps. 'Get-Content ''' , w , 'itens_conferir.txt'''}.
	  {#sql. 'select x from unnest(array[''bool'',''int4'',''text'',''nao_tipo'',''int8'',''xyz'']) as x where x not in (select typname::text from pg_catalog.pg_type where oid < 30)'}}}.
	{'K7'. 'ficha, pasta x arquivo: esperados que faltam'.
	 'ficha: nomes
fonte: pasta "G:\Meu Drive\Imperium\nucleo\pontes"
colunas: nome

fonte: arquivo "' , w , 'esperados.txt"
onde: linha não está em nomes.nome'.
	 {{#ps. '$p = (Get-ChildItem ''G:\Meu Drive\Imperium\nucleo\pontes'').Name; Get-Content ''' , w , 'esperados.txt'' | Where-Object { $_ -notin $p }'}}}}.

exemplos do: [:ex | | texto resposta com sem partes ms |
	texto := ex at: 3.
	ms := Time millisecondClockValue.
	resposta := L rodar: texto.
	ms := Time millisecondClockValue - ms.
	com := texto size + resposta size.
	sem := 0. partes := OrderedCollection new.
	(ex at: 4) do: [:eq | | cmd out |
		cmd := eq last.
		out := eq first = #sql
			ifTrue: [(P default query: cmd limite: 200) texto: 200]
			ifFalse: [(Pr powershell: cmd) saida].
		sem := sem + cmd size + out size.
		partes add: (eq first = #sql ifTrue: ['SQL '] ifFalse: ['PowerShell ']) , cmd size printString , ' + saída ' , out size printString].
	total at: 1 put: (total at: 1) + com; at: 2 put: (total at: 2) + sem.
	anota value: '### ' , (ex at: 1) , ' - ' , (ex at: 2).
	anota value: ''.
	anota value: (bloco value: texto).
	anota value: 'Resposta (' , ms printString , ' ms):'.
	anota value: ''.
	anota value: (bloco value: resposta).
	anota value: 'Conta: com Imperium ' , texto size printString , ' + ' , resposta size printString , ' = **' , com printString ,
		'** caracteres; sem Imperium ' , (L juntar: partes com: ' + ') , ' = **' , sem printString , '** (' ,
		((com * 100 / sem) rounded) printString , ' %).'.
	anota value: ''].
anota value: 'Total dos ' , exemplos size printString , ' exemplos: com Imperium ' , (total at: 1) printString , ' caracteres; sem Imperium ' , (total at: 2) printString , ' (' , (((total at: 1) * 100 / (total at: 2)) rounded) printString , ' %).'.
anota value: ''.
anota value: '#### explicar (F6 e K2, sem executar)'.
anota value: ''.
anota value: (bloco value: (L explicar: ((exemplos at: 6) at: 3))).
anota value: (bloco value: (L explicar: ((exemplos at: 10) at: 3))).
