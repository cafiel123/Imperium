"Teste da comparação (módulo K): cada diferença, cada total e a tela contra o dwg_compara.py sobre os mesmos pares, e contra a lista do que foi editado de propósito.
 Uso, numa cópia da imagem com o carrega.st já rodado: imperium.sh -t 900 -max 0 -bruto -f teste.st
 O gabarito (Python, só no teste) roda sozinho quando falta <pasta>\py\<caso>.txt; relatório em %LOCALAPPDATA%\imperium_trabalho\imperium_cad\K\teste\resultado_teste.txt"
| W Cmp Json Dwg pasta aqui lib lf cr rel nOk nFalha falhas teste py bytes erroDe tempos casos linhasDe |
W := Smalltalk at: #ImperiumWin32. Cmp := Smalltalk at: #ImperiumDwgCompara. Json := Smalltalk at: #ImperiumLeitorJson. Dwg := Smalltalk at: #ImperiumDwg.
aqui := ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\compara\'). lib := ((ImperiumWin32 variavel: 'IMPERIUM_CAD_PY') ifNil: ['']) , '\'.
pasta := (W variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_cad\K\teste'.
"pastas protegidas de exemplo, no lugar da variável IMPERIUM_PROTEGIDOS; devolvidas no fim"
(Smalltalk at: #ImperiumOda) protegidas: #('C:\exemplo\acervo' 'X:\').
(pasta , '\py') asDirectoryEntry assureExistence.
lf := Character lf. cr := Character cr.
rel := WriteStream on: String new. nOk := 0. nFalha := 0. falhas := OrderedCollection new. tempos := OrderedCollection new.
teste := [:nome :bloco | | r |
	r := [bloco value] on: Error do: [:e | e return: 'FALHOU: erro ' , e class name , ': ' , (e messageText ifNil: ['']) asString].
	r == true ifTrue: [r := 'igual']. r == false ifTrue: [r := 'FALHOU: diferente'].
	r := r asString.
	(r beginsWith: 'FALHOU')
		ifTrue: [nFalha := nFalha + 1. falhas add: nome , ' -> ' , r. rel nextPutAll: 'FALHA ' , nome , ' -> ' , r; nextPut: lf]
		ifFalse: [nOk := nOk + 1. rel nextPutAll: 'ok ' , nome , ': ' , r; nextPut: lf]].
erroDe := [:bloco | [bloco value. 'sem erro'] on: Error do: [:e | e return: (e messageText ifNil: ['']) asString]].
bytes := [:c | c asFileEntry binaryContents asByteArray].
linhasDe := [:t | ((t reject: [:c | c = cr]) lines reject: [:l | l isEmpty]) asArray].
py := [:args | | r |
	r := ((Smalltalk at: #ImperiumProcesso) programa: 'python' argumentos: {'-X'. 'utf8'} , args) limite: 600; executa.
	r ok ifFalse: [(Smalltalk at: #ImperiumErro) signal: 'python: ' , r erro asString]. r saida].

#('casa_t1.dwg' 'sint.dxf') do: [:a |
	(pasta , '\' , (a copyFrom: 1 to: a size - 4) , '_ed.dxf') asFileEntry exists ifFalse: [py value: {aqui , 'gera_teste.py'. pasta. pasta , '\' , a}]].

"---------- casos: nome, antes, depois, opções do Python, as mesmas aqui"
casos := {
	{'edicao_casa'. 'casa_t1.dwg'. 'casa_t1_ed.dxf'. #(). [:t | t]}.
	{'edicao_sint'. 'sint.dxf'. 'sint_ed.dxf'. #(). [:t | t]}.
	{'duas_casas'. 'casa_t1.dwg'. 'casa_t2.dwg'. #(). [:t | t]}.
	{'duas_casas_tol'. 'casa_t1.dwg'. 'casa_t2.dwg'. #('--tol' '0.1' '--camadas' '^0\.[12]' '--espaco' 'Model'). [:t | t tol: 0.1; camadas: '^0\.[12]'; espaco: 'Model']}.
	{'edicao_layout'. 'casa_t1.dwg'. 'casa_t1_ed.dxf'. #('--espaco' 'ARQ-02' '--tol' '1'). [:t | t espaco: 'ARQ-02'; tol: 1]}.
	{'edicao_tol_fina'. 'casa_t1.dwg'. 'casa_t1_ed.dxf'. #('--tol' '0.00001' '--espaco' 'Model'). [:t | t tol: 0.00001; espaco: 'Model']}.
	{'r12_consigo'. 'r12.dxf'. 'r12.dxf'. #('--espaco' 'Model'). [:t | t espaco: 'Model']}}.
casos do: [:c | | nome saida tela j x ms base minhas dele |
	nome := c first. saida := pasta , '\py\' , nome.
	(saida , '.txt') asFileEntry exists ifFalse: [
		tela := py value: {lib , 'dwg_compara.py'. pasta , '\' , c second. pasta , '\' , c third} , c fourth , {'--saida'. saida}.
		(saida , '.txt') asFileEntry forceWriteStreamDo: [:s | s nextPutAll: tela]].
	tela := (linhasDe value: (ImperiumArquivo em: saida , '.txt') texto) reject: [:l | l beginsWith: 'saída: '].
	base := (c second copyFrom: 1 to: c second size - 4) , '__X__' , (c third copyFrom: 1 to: c third size - 4).
	j := Json ler: (bytes value: saida , '\' , base , '.json').
	x := c fifth value: (Cmp antes: pasta , '\' , c second depois: pasta , '\' , c third).
	ms := Time millisecondsToRun: [x diferencas]. tempos add: nome , ' ' , ms printString , ' ms'.
	teste value: nome , ': totais, redesenhadas e duplicatas' value: [ | a b |
		a := {x igual. x mudou. x entrou. x saiu. x redesenhadas. x duplicatasNovas}.
		b := (#('igual' 'mudou' 'entrou' 'saiu') collect: [:k | (j at: 'total') at: k ifAbsent: [0]]) , {j at: 'redesenhadas_iguais'. j at: 'duplicatas_novas'}.
		a = b ifTrue: [x placar] ifFalse: ['FALHOU: ' , a printString , ' x ' , b printString]].
	teste value: nome , ': por camada e tipo' value: [ | a b |
		a := x porCamadaTipo linhas.
		b := ((j at: 'por_camada_tipo') collect: [:g | #('camada' 'tipo' 'igual' 'mudou' 'entrou' 'saiu') collect: [:k | g at: k ifAbsent: [0]]]) asArray.
		a = b ifTrue: [a size printString , ' grupos'] ifFalse: ['FALHOU: ' , a printString , ' x ' , b printString]].
	teste value: nome , ': tela' value: [ | a |
		a := linhasDe value: x resumo. a = tela ifTrue: [a size printString , ' linhas'] ifFalse: ['FALHOU: ' , a first , ' x ' , tela first]].
	minhas := (linhasDe value: (ImperiumArquivo em: (x gravaEm: pasta , '\imperium\' , nome substituindo: true) first) texto) asSortedCollection asArray.
	dele := (linhasDe value: (ImperiumArquivo em: saida , '\' , base , '.csv') texto) asSortedCollection asArray.
	teste value: nome , ': CSV, cada diferença com handle, posição e o que mudou' value: [
		minhas = dele ifTrue: ['mesmas ' , minhas size printString , ' linhas'] ifFalse: [ | a b semXY |
			a := minhas reject: [:l | dele includes: l]. b := dele reject: [:l | minhas includes: l].
			"no sintético, o centro da caixa de um MTEXT sem largura e de um INSERT de escala desigual com texto dentro sai diferente (dxf\LEIA-ME.md)"
			semXY := [:ls | (ls collect: [:l | (l findTokens: ';') copyWithout: '']) asArray collect: [:k | (k copyFrom: 1 to: 5) , (k copyFrom: 8 to: k size)]].
			(nome = 'edicao_sint' and: [((a collect: [:l | (l findTokens: ';') third]) = #('E0' 'AC')) and: [(semXY value: a) = (semXY value: b)]])
				ifTrue: ['mesmas ' , minhas size printString , ' linhas; em 2, outro centro de caixa'] ifFalse: [
			'FALHOU: ' , a size printString , ' só aqui, ' , b size printString , ' só no Python: ' , (a first: (a size min: 3)) printString , ' x ' , (b first: (b size min: 3)) printString]]].
	teste value: nome , ': json relido' value: [ | r |
		r := Json ler: (bytes value: pasta , '\imperium\' , nome , '\' , base , '.json').
		((r at: 'total') at: 'igual') = x igual and: [(r at: 'por_camada_tipo') size = x porCamadaTipo size]]].

"---------- contra a lista do que foi editado (sem o Python no meio)"
#('casa_t1.dwg' 'sint.dxf') do: [:a | | n x ed de |
	n := a copyFrom: 1 to: a size - 4.
	ed := Json ler: (bytes value: pasta , '\' , n , '_ed.json').
	x := (Cmp antes: pasta , '\' , a depois: pasta , '\' , n , '_ed.dxf') espaco: 'Model'.
	de := [:sit | ((x diferencas: sit) coluna: 'handle') asSet].
	teste value: n , ': só o que foi editado aparece como mudou, saiu e entrou' value: [ | hs mud sai borda |
		hs := [:ops | | r | r := Set new. ops do: [:o | (ed at: o ifAbsent: [#()]) do: [:p | r add: p second]]. r].
		mud := hs value: #('desloca' 'cor' 'camada' 'texto'). sai := hs value: #('apaga' 'redesenha').
		"0,0001 de deslocamento fica abaixo da tolerância, salvo na borda do arredondamento: aí as duas ferramentas acusam"
		borda := (de value: 'mudou') select: [:h | ((hs value: #('ruido')) includes: h) and: [(mud includes: h) not]]. mud addAll: borda.
		((de value: 'mudou') = mud and: [(de value: 'saiu') = sai and: [x entrou = ((ed at: 'redesenha') size + (ed at: 'duplica') size) and: [x redesenhadas = (ed at: 'redesenha') size and: [x duplicatasNovas = (ed at: 'duplica') size]]]])
			ifTrue: [x placar , ' | redesenhadas ' , x redesenhadas printString , ' | na borda ' , borda size printString] ifFalse: [ | m |
				m := (de value: 'mudou').
				'FALHOU: ' , x printString , ' a mais ' , (m reject: [:h | mud includes: h]) asArray printString , ' a menos ' , (mud reject: [:h | m includes: h]) asArray printString , ' saiu ' , (de value: 'saiu') asArray printString , ' x ' , sai asArray printString]]].

"---------- mensagens soltas e guardas"
teste value: 'semDiferenca, par: e printString' value: [ | x p |
	x := Cmp antes: pasta , '\casa_t1.dwg' depois: pasta , '\casa_t1_ed.dxf'. p := x par: 'c3a'.
	(x semDiferenca not and: [p second texto = 'TROCADO ção' and: [p first texto ~= p second texto and: [(x par: '7A') second isNil and: [
		(x camadas: 'nao existe'; semDiferenca)]]]]) ifTrue: [p printString] ifFalse: ['FALHOU: ' , p printString]].
teste value: 'desenhos já abertos: o mesmo dos dois lados não tem diferença' value: [ | a b x |
	a := Dwg abrir: pasta , '\sint.dxf'. b := Dwg abrir: pasta , '\sint.dxf'. x := Cmp antes: a depois: b.
	x semDiferenca ifTrue: [x printString] ifFalse: ['FALHOU: ' , x printString]].
teste value: 'gravaEm: não sobrescreve, recusa o acervo; tol: e arquivo inexistente dão erro de uma linha' value: [ | x r |
	x := Cmp antes: pasta , '\r12.dxf' depois: pasta , '\r12.dxf'. x gravaEm: pasta , '\imperium\recusa' substituindo: true.
	r := {erroDe value: [x gravaEm: pasta , '\imperium\recusa']. erroDe value: [x gravaEm: 'C:\exemplo\acervo']. erroDe value: [x tol: 0]. erroDe value: [Cmp antes: pasta , '\r12.dxf' depois: pasta , '\nao_ha.dwg']}.
	((r first includesSubString: 'já existe') and: [(r second beginsWith: 'RECUSADO') and: [(r third includesSubString: 'tolerância') and: [(r fourth includesSubString: 'não encontrado') and: [
		(r noneSatisfy: [:m | m includes: lf]) and: ['C:\exemplo\acervo\r12__X__r12.csv' asFileEntry exists not]]]]]) ifTrue: ['quatro recusas'] ifFalse: ['FALHOU: ' , r printString]].

"---------- placar"
(Smalltalk at: #ImperiumOda) protegidas: nil.
rel nextPutAll: 'tempos: ' , (', ' join: tempos); nextPut: lf; nextPutAll: 'OK ' , nOk printString , ' / FALHA ' , nFalha printString; nextPut: lf.
(pasta , '\resultado_teste.txt') asFileEntry forceWriteStreamDo: [:s | s nextPutAll: rel contents].
String streamContents: [:s |
	s nextPutAll: 'OK ' , nOk printString , ' / FALHA ' , nFalha printString; nextPut: lf.
	falhas do: [:f | s nextPutAll: 'FALHA ' , (f size > 700 ifTrue: [(f first: 700) , '…'] ifFalse: [f]); nextPut: lf].
	s nextPutAll: (', ' join: tempos)]
