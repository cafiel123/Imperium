"Confere os cartões das famílias (mcp\cartoes\*.txt) e roda as receitas que não dependem de programa.
 Uso, com a variável de ambiente da sua cópia da imagem:  bash testa_cartoes.sh [planilha pdf ...]   (sem nome = todos)
 ou  imperium.sh -bruto -max 0 -t 900 -f teste_cartoes.st   (nomes em Smalltalk at: #ImperiumCartoesDoTeste put: #('pdf')).
 Receita com '# arquivo:' cujo original não existe (os exemplos C:\exemplo\... não vêm no repositório) conta como não rodada, junto com as de programa.
 Lê os arquivos do disco, não os da imagem: não é preciso carregar o cartão antes. Formato em mcp\cartoes\LEIA-ME.md.
 Resposta: uma linha por falha, uma por cartão e, no fim, 'OK n / FALHA n / DEPENDE DE PROGRAMA n'."
| raiz A srv quais relato ok falha depende confere tmp nomes |
raiz := (Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']).
ChangeSet fileIn: (raiz, '\mcp\Imperium-Ajuda.st') asFileEntry.
A := Smalltalk at: #ImperiumAjuda. srv := Smalltalk at: #ImperiumServidor.
A carregaCartoes: raiz, '\mcp\cartoes'.
quais := Smalltalk at: #ImperiumCartoesDoTeste ifAbsent: [#()].
Smalltalk removeKey: #ImperiumCartoesDoTeste ifAbsent: [nil].
tmp := (ImperiumWin32 variavel: 'LOCALAPPDATA'), '\imperium_trabalho\imperium_cartoes'.
relato := OrderedCollection new. ok := 0. falha := 0. depende := 0.
confere := [:nome :passou :detalhe |
	passou ifTrue: [ok := ok + 1] ifFalse: [falha := falha + 1. relato add: 'FALHA ', nome, ': ', detalhe]].

nomes := A familias collect: [:f | f at: 1].
quais isEmpty ifTrue: [
	confere value: 'lista' value: nomes asSet size = nomes size value: 'nome repetido em _familias.txt'.
	A familias do: [:f |
		confere value: (f at: 1), ' na lista' value: ((f at: 5) size <= 45) value: 'frase com ', (f at: 5) size printString, ' caracteres (máximo 45)'.
		confere value: (f at: 1), ' na lista' value: (raiz, '\', (f at: 3)) asDirectoryEntry exists value: 'a pasta não existe: ', (f at: 3)].
	confere value: 'resumo' value: (A texto: '') size <= 2900 value: (A texto: '') size printString, ' caracteres (máximo 2900)'.
	((raiz, '\mcp\cartoes') asDirectoryEntry fileNames) do: [:n |
		((n endsWith: '.txt') and: [n first ~= $_]) ifTrue: [
			confere value: n value: (nomes includes: (n copyFrom: 1 to: n size - 4)) value: 'arquivo sem linha em _familias.txt']]].
quais do: [:n | confere value: n value: (A cartoes includesKey: n) value: 'não há cartão com esse nome'].

A cartoes keys asArray sort do: [:nome | (quais isEmpty or: [quais includes: nome]) ifTrue: [ | texto visivel linhas receitas atual antes entrada pasta |
	texto := A cartoes at: nome. visivel := A cartao: nome. linhas := texto lines. antes := falha.
	pasta := tmp, '\', nome.
	confere value: nome value: visivel size <= 2500 value: visivel size printString, ' caracteres visíveis (máximo 2500)'.
	confere value: nome value: (linhas first beginsWith: nome, ': ') value: 'a 1ª linha começa por "', nome, ': "'.
	#('Entrada: ' 'Antigo: ' 'Mais: ') do: [:x |
		confere value: nome value: (linhas select: [:l | l beginsWith: x]) size = 1 value: 'falta (ou repete) a linha "', x, '"'].
	entrada := linhas detect: [:l | l beginsWith: 'Entrada: '] ifNone: [''].
	(entrada findBetweenSubStrs: ' ,;.():=''') do: [:p |
		((p beginsWith: 'Imperium') and: [p size = 8 or: [(p at: 9) isUppercase or: [(p at: 9) isDigit]]]) ifTrue: [
			confere value: nome value: (Smalltalk includesKey: p asSymbol) value: 'Entrada: não há a classe ', p]].
	(linhas select: [:l | (l beginsWith: 'Mais: ') and: [l size > 6]]) do: [:l | | c |
		c := ((l copyFrom: 7 to: l size) findBetweenSubStrs: ' ;,') first.
		confere value: nome value: (raiz, '\', c) asFileEntry exists value: 'Mais: não existe ', c].
	"receitas: {código. resposta. contém. programa. arquivos. limite}"
	receitas := OrderedCollection new. atual := nil.
	linhas do: [:l |
		(l beginsWith: '> ') ifTrue: [
			(atual isNil or: [(atual at: 2) notNil]) ifTrue: [atual := {''. nil. OrderedCollection new. nil. OrderedCollection new. 110}. receitas add: atual].
			atual at: 1 put: (atual at: 1), (l copyFrom: 3 to: l size), (String with: Character lf)].
		(l beginsWith: '= ') ifTrue: [atual isNil
			ifTrue: [confere value: nome value: false value: 'linha "= " sem receita antes']
			ifFalse: [atual at: 2 put: (l copyFrom: 3 to: l size)]].
		(l beginsWith: '#') ifTrue: [ | chave valor i |
			chave := (l copyFrom: 2 to: l size) withBlanksTrimmed. valor := ''.
			i := chave indexOf: $:.
			i > 0 ifTrue: [valor := (chave copyFrom: i + 1 to: chave size) withBlanksTrimmed. chave := (chave copyFrom: 1 to: i - 1) withBlanksTrimmed].
			(#('contem' 'programa' 'arquivo' 'limite' 'nota') includes: chave)
				ifFalse: [confere value: nome value: false value: 'linha # desconhecida: ', l]
				ifTrue: [
					chave = 'nota' ifFalse: [
						atual isNil
							ifTrue: [confere value: nome value: false value: 'linha # antes da 1ª receita: ', l]
							ifFalse: [
								chave = 'contem' ifTrue: [(atual at: 3) add: valor].
								chave = 'programa' ifTrue: [atual at: 4 put: valor].
								chave = 'arquivo' ifTrue: [(atual at: 5) add: valor].
								chave = 'limite' ifTrue: [atual at: 6 put: valor asNumber]]]]]].
	confere value: nome value: (receitas size between: 3 and: 6) value: receitas size printString, ' receitas (de 3 a 6)'.
	receitas withIndexDo: [:r :i | | rotulo cod seletores compilou resp faltam |
		rotulo := nome, ' receita ', i printString.
		cod := r at: 1.
		confere value: rotulo value: (r at: 2) notNil value: 'falta a linha "= " com a resposta'.
		"sintaxe, classes e mensagens que existem, sem rodar"
		compilou := true.
		seletores := [[((Parser new parse: cod class: UndefinedObject noPattern: true) generate) messages]
			on: UndeclaredVariableReference, UndeclaredVariable, UndeclaredVariableWarning, SyntaxErrorNotification do: [:e | compilou := false. e return: #()]]
			on: Error do: [:e | compilou := false. e return: #()].
		confere value: rotulo value: compilou value: 'não compila (sintaxe ou nome não declarado)'.
		seletores do: [:s | (Smalltalk isThereAnImplementorOf: s) ifFalse: [
			confere value: rotulo value: false value: 'ninguém entende a mensagem ', s]].
		faltam := (r at: 5) reject: [:a | ((a copyFrom: (a findString: ' = ') + 3 to: a size) withBlanksTrimmed) asFileEntry exists].
		(r at: 4) notNil
			ifTrue: [depende := depende + 1. relato add: rotulo, ': depende de programa (', (r at: 4), '), não rodada']
			ifFalse: [faltam notEmpty
			ifTrue: [depende := depende + 1. relato add: rotulo, ': falta o arquivo de exemplo (', faltam first, '), não rodada']
			ifFalse: [
				confere value: rotulo value: (r at: 3) notEmpty value: 'falta "# contem: ..." (ou "# programa: ...")'.
				compilou ifTrue: [
					(pasta, '\saida') asDirectoryEntry assureExistence.
					(r at: 5) do: [:a | | par origem destino |
						"arquivo: nome.ext = caminho do original"
						par := a findString: ' = '.
						origem := (a copyFrom: par + 3 to: a size) withBlanksTrimmed asFileEntry.
						destino := (pasta, '\', (a copyFrom: 1 to: par - 1) withBlanksTrimmed) asFileEntry.
						origem exists
							ifFalse: [confere value: rotulo value: false value: 'não existe o original ', origem pathName]
							ifTrue: [(destino exists and: [destino fileSize = origem fileSize]) ifFalse: [
								(Smalltalk at: #ImperiumProcesso) python: 'import shutil,sys; shutil.copyfile(r"""', origem pathName, '""", r"""', destino pathName, '""")']]].
					cod := cod copyReplaceAll: 'C:\x\' with: pasta, '\'.
					resp := srv comLimite: (r at: 6) fazer: [srv executar: cod formato: 'doit' maximo: 6000 bruto: false].
					(r at: 3) isEmpty ifTrue: [relato add: rotulo, ' respondeu: ', (resp at: 2)].
					(r at: 3) do: [:c |
						confere value: rotulo value: ((resp at: 2) includesSubString: c) value: 'a resposta não contém "', c, '": ', ((resp at: 2) copyFrom: 1 to: ((resp at: 2) size min: 300))]]]]].
	relato add: nome, ': ', visivel size printString, ' caracteres, ', receitas size printString, ' receitas, ', (falha - antes) printString, ' falhas']].
relato add: 'OK ', ok printString, ' / FALHA ', falha printString, ' / DEPENDE DE PROGRAMA ', depende printString.
relato inject: '' into: [:a :b | a isEmpty ifTrue: [b] ifFalse: [a, (String with: Character lf), b]]
