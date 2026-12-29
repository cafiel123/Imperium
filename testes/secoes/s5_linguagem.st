"Seção do teste independente do agente T: linguagem: injeção de texto. Avaliada pelo teste_independente.st (não roda sozinha)."
| V anota corta guarda teste confere igual ps achar req pedir st corpo ev toque abertaFecha marca tok porta srvPid base lf crlf tab r s0 s1 t res L frase big dirS ecoExe envPg |
V := Smalltalk at: #ImperiumTV.
anota := V at: #anota. corta := V at: #corta. guarda := V at: #guarda. teste := V at: #teste. confere := V at: #confere.
igual := V at: #igual. ps := V at: #ps. achar := V at: #achar. req := V at: #req. pedir := V at: #pedir. st := V at: #st.
corpo := V at: #corpo. ev := V at: #ev. toque := V at: #toque. abertaFecha := V at: #abertaFecha. marca := V at: #marca.
tok := V at: #tok. porta := V at: #porta. srvPid := V at: #srvPid. base := V at: #base. lf := V at: #lf. crlf := V at: #crlf. tab := V at: #tab.
ecoExe := base , '\ecoargs.exe'. dirS := base , '\sis'. envPg := (ImperiumWin32 variavel: 'IMPERIUM_PG_ENV') ifNil: [(ImperiumWin32 variavel: 'LOCALAPPDATA') , '\imperium_trabalho\pg_leitura.env'].
"---------- linguagem: injeção de texto ----------"
L := ImperiumLinguagem.
L ponte: (ImperiumPontePg arquivo: envPg).
teste value: 'linguagem: valor com apóstrofo e SQL (union, --) vai como parâmetro, não como código' value: false value: 30 value: [
	frase := 'do banco, tabela pg_catalog.pg_namespace, onde nspname = "x'' union select ''contrabando'' --", colunas nspname'.
	t := L rodar: frase.
	s0 := L explicar: frase.
	confere value: ((achar value: t value: 'contrabando') not and: [achar value: s0 value: '$1']) value: (corta value: t) , ' || ' , (corta value: s0)].
teste value: 'linguagem: trecho de Smalltalk dentro de um valor não é executado' value: false value: 30 value: [
	(ImperiumArquivo em: dirS , '\linhas.txt') gravar: 'um' , lf , 'dois' , lf substituindo: true.
	t := L rodar: 'do arquivo "'' , (Smalltalk at: #ImperiumT_Inj1 put: 1) printString , ''"'.
	s0 := L rodar: 'do arquivo "' , dirS , '\linhas.txt", linhas contendo "] value. Smalltalk at: #ImperiumT_Inj2 put: 2. ["'.
	confere value: ((Smalltalk includesKey: #ImperiumT_Inj1) not and: [(Smalltalk includesKey: #ImperiumT_Inj2) not])
		value: (corta value: t) , ' || ' , (corta value: s0)].
teste value: 'linguagem: ponto e vírgula fora de aspas é erro, não segunda instrução' value: false value: 30 value: [
	t := L rodar: 'do banco, tabela pg_catalog.pg_namespace; delete from imperium_t_nao_existe'.
	confere value: (t beginsWith: 'ERRO') value: (corta value: t)].
teste value: 'linguagem: identificador com -- ou aspas não entra no SQL' value: false value: 30 value: [
	t := L rodar: 'do banco, tabela pg_catalog.pg_namespace, colunas nspname--'.
	s0 := L rodar: 'do banco, tabela pg_catalog.pg_namespace--, os primeiros 1'.
	confere value: ((t beginsWith: 'ERRO') and: [s0 beginsWith: 'ERRO']) value: (corta value: t) , ' || ' , (corta value: s0)].
teste value: 'linguagem: quebra de linha dentro de aspas é erro claro' value: false value: 30 value: [
	t := L rodar: 'do banco, tabela pg_catalog.pg_namespace, onde nspname = "a' , lf , 'b"'.
	confere value: (t isString and: [t beginsWith: 'ERRO']) value: (corta value: t)].
teste value: 'linguagem: frase vazia, só espaços e só quebras devolvem texto, sem exceção' value: false value: 30 value: [
	res := {''. '    '. lf , lf , crlf} collect: [:x | [L rodar: x] on: Error do: [:e | e return: 'EXCEÇÃO ' , e class name , ': ' , e messageText]].
	confere value: (res allSatisfy: [:x | x isString and: [(x beginsWith: 'EXCEÇÃO') not]]) value: res printString].
teste value: 'linguagem: valor de 1 MB entre aspas (o leitor junta os caracteres um a um)' value: false value: 60 value: [
	big := String new: 1048576 withAll: $a.
	s0 := Time millisecondClockValue.
	t := [L rodar: 'do banco, tabela pg_catalog.pg_namespace, onde nspname = "' , big , '"'] on: Error do: [:e | e return: 'EXCEÇÃO ' , e class name , ': ' , e messageText].
	confere value: (t isString and: [(t beginsWith: 'EXCEÇÃO') not]) value: (corta value: t) , ' em ' , (Time millisecondClockValue - s0) printString , ' ms'].
teste value: 'linguagem: frase enorme (5.000 cláusulas)' value: false value: 90 value: [
	t := WriteStream on: String new.
	t nextPutAll: 'do banco, tabela pg_catalog.pg_namespace'.
	5000 timesRepeat: [t nextPutAll: ', onde nspname = "x"'].
	s0 := Time millisecondClockValue.
	t := [L rodar: t contents] on: Error do: [:e | e return: 'EXCEÇÃO ' , e class name , ': ' , e messageText].
	confere value: (t isString and: [(t beginsWith: 'EXCEÇÃO') not]) value: (corta value: t) , ' em ' , (Time millisecondClockValue - s0) printString , ' ms'].
teste value: 'linguagem: rode "programa a&b" não passa por shell (& chega literal)' value: false value: 30 value: [
	t := L rodar: 'rode "' , ecoExe , ' a&b|c"'.
	confere value: (achar value: t value: '<YSZifGM=>') value: (corta value: t)].

