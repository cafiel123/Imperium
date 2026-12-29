'Imperium-Linguagem: linguagem de texto simples do Imperium (frase e ficha), compilada para objetos e blocos. 25/12/2026.'!

"Cuis sem iniciais de autor abre uma janela de pergunta ao criar classe: define antes."
(Utilities authorInitialsPerSe isNil or: [Utilities authorInitialsPerSe isEmpty])
	ifTrue: [Utilities setAuthorName: 'Imperium' initials: 'imperium']!

Error subclass: #ImperiumErroLinguagem
	instanceVariableNames: 'linha palavra motivo aceitos sugestao passo totalPassos'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Linguagem'!

ImperiumErroLinguagem comment: 'Erro de frase ou ficha, em português: linha, palavra, motivo e a lista do que cabia naquele ponto.'!

Object subclass: #ImperiumLinguagem
	instanceVariableNames: ''
	classVariableNames: 'Acentos Fontes Ponte'
	poolDictionaries: ''
	category: 'Imperium-Linguagem'!

ImperiumLinguagem comment: 'Entrada única: ImperiumLinguagem rodar: texto / explicar: texto / compilar: texto (descobre se é frase ou ficha). Apoio: normalização sem acento, números, datas, texto de célula, comparação.'!

Object subclass: #ImperiumLeitor
	instanceVariableNames: 'linha tokens pos'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Linguagem'!

ImperiumLeitor comment: 'Divide uma linha em palavras, textos entre aspas, números, datas, operadores, vírgulas e parênteses, e anda por eles. Cada token = {tipo. valor. norma. original}.'!

Object subclass: #ImperiumTabela
	instanceVariableNames: 'colunas linhas total rotulo origem milissegundos aviso'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Linguagem'!

ImperiumTabela comment: 'Resultado de qualquer ilha: colunas (nomes) e linhas (Array de Arrays). texto: n = cabeçalho + n linhas separadas por TAB.'!

Object subclass: #ImperiumFonte
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Linguagem'!

ImperiumFonte subclass: #ImperiumFonteBanco
	instanceVariableNames: 'tabela'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Linguagem'!

ImperiumFonte subclass: #ImperiumFontePasta
	instanceVariableNames: 'caminho padroes subpastas'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Linguagem'!

ImperiumFonte subclass: #ImperiumFonteArquivo
	instanceVariableNames: 'caminho'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Linguagem'!

ImperiumFonte subclass: #ImperiumFonteComando
	instanceVariableNames: 'linguagem comando diretorio'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Linguagem'!

ImperiumFonte subclass: #ImperiumFonteNome
	instanceVariableNames: 'nome'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Linguagem'!

ImperiumFonte subclass: #ImperiumFonteBloco
	instanceVariableNames: 'palavra bloco colunasFixas descricao alvo'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Linguagem'!

ImperiumFonteBloco comment: 'Fonte cadastrada por bloco: ImperiumLinguagem registraFonte: ''planilha'' bloco: [:alvo | ...]. O bloco recebe o texto entre aspas e devolve ImperiumTabela, ImperiumPgResultado, coleção de dicionários, matriz com cabeçalho na 1a linha, coleção de textos ou texto.'!

Object subclass: #ImperiumCondicao
	instanceVariableNames: 'campo operador valor nomeConjunto campoConjunto subconsulta negado'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Linguagem'!

ImperiumCondicao comment: 'Um filtro: campo operador valor, ou campo [não] está em <nome>[.coluna] / (outra frase). Vira SQL com $n (banco) ou bloco [:linha | ...] (demais ilhas).'!

Object subclass: #ImperiumConsulta
	instanceVariableNames: 'linha fonte condicoes agregacao campoAgregado grupos ordem descendo limite colunas nome mostrar mostrarN ehConjunto palavraOrdem'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Linguagem'!

ImperiumConsulta comment: 'Uma frase ou uma ficha compilada: fonte + filtros + conta (conte, some, média) por grupos + ordem + limite + colunas + nome guardado + mostrar. Ordem fixa dos passos: filtro, conta, ordem, limite, colunas.'!

Object subclass: #ImperiumRoteiro
	instanceVariableNames: 'forma texto consultas definidos resultados resposta ponte passos'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Linguagem'!

ImperiumRoteiro comment: 'Frases ou fichas compiladas, em ordem. executar roda e guarda os nomes; resposta = texto curto do que foi mostrado; explicar = o que vai fazer, sem executar.'!

Object subclass: #ImperiumAnalisador
	instanceVariableNames: 'leitor programa'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Linguagem'!

ImperiumAnalisador comment: 'Gramática comum da frase e da ficha (fonte, condições, campos, valores), sobre um ImperiumLeitor.'!

Object subclass: #ImperiumFrase
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Linguagem'!

ImperiumFrase comment: 'Frases em português, uma por linha. ImperiumFrase compilar: / rodar: / explicar:.'!

Object subclass: #ImperiumFicha
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Linguagem'!

ImperiumFicha comment: 'Fichas de linhas chave: valor, separadas por linha em branco ou por ficha: nome. ImperiumFicha compilar: / rodar: / explicar:.'!


"======================== ImperiumErroLinguagem ========================"!

!ImperiumErroLinguagem class methodsFor: 'sinal'!
linha: n palavra: p aceitos: lista
	^ self new setLinha: n palavra: p motivo: nil aceitos: lista; signal! !

!ImperiumErroLinguagem class methodsFor: 'sinal'!
linha: n palavra: p motivo: m aceitos: lista
	^ self new setLinha: n palavra: p motivo: m aceitos: lista; signal! !

!ImperiumErroLinguagem methodsFor: 'acesso'!
setLinha: n palavra: p motivo: m aceitos: lista
	| pref |
	linha := n. motivo := m.
	palavra := (p notNil and: [p size > 60]) ifTrue: [(p copyFrom: 1 to: 57) , '...'] ifFalse: [p].
	aceitos := lista isNil ifTrue: [#()] ifFalse: [lista asArray collect: [:x | x asString]].
	sugestao := nil.
	(m isNil and: [p notNil and: [p size >= 3]]) ifTrue: [
		pref := ImperiumLinguagem norma: (p copyFrom: 1 to: (p size min: 4)).
		sugestao := aceitos detect: [:a | (ImperiumLinguagem norma: a) beginsWith: pref] ifNone: [nil]]! !

!ImperiumErroLinguagem methodsFor: 'acesso'!
linha
	^ linha! !

!ImperiumErroLinguagem methodsFor: 'acesso'!
palavra
	^ palavra! !

!ImperiumErroLinguagem methodsFor: 'acesso'!
aceitos
	^ aceitos! !

!ImperiumErroLinguagem methodsFor: 'acesso'!
motivo
	^ motivo! !

!ImperiumErroLinguagem methodsFor: 'acesso'!
passo: k de: n
	"Em que passo do roteiro o erro aconteceu (n = nil na compilação, quando o total ainda não se sabe)."
	passo isNil ifTrue: [passo := k. totalPassos := n]! !

!ImperiumErroLinguagem methodsFor: 'acesso'!
passo
	^ passo! !

!ImperiumErroLinguagem methodsFor: 'texto'!
messageText
	"Uma linha só. 'passo k de n' aparece quando o roteiro tem mais de um passo."
	| partes s |
	partes := OrderedCollection new.
	(passo notNil and: [passo > 1 or: [totalPassos notNil and: [totalPassos > 1]]]) ifTrue: [
		partes add: 'passo '; add: passo printString.
		totalPassos notNil ifTrue: [partes add: ' de '; add: totalPassos printString].
		partes add: (linha notNil ifTrue: [' (linha ' , linha printString , '): '] ifFalse: [': '])]
	ifFalse: [
		linha notNil ifTrue: [partes add: 'linha '; add: linha printString; add: ': ']].
	motivo isNil
		ifTrue: [partes add: (palavra isNil
			ifTrue: ['a frase acabou antes da hora']
			ifFalse: ['não entendi ''' , palavra , ''''])]
		ifFalse: [palavra notNil ifTrue: [partes add: ''''; add: palavra; add: ''': ']. partes add: motivo].
	sugestao notNil ifTrue: [partes add: ' (você quis dizer '''; add: sugestao; add: '''?)'].
	aceitos notEmpty ifTrue: [partes add: '; aqui cabem: '; add: (ImperiumLinguagem juntar: aceitos com: ', ')].
	s := ImperiumLinguagem juntar: partes.
	(s includes: Character lf) ifTrue: [s := s copyReplaceAll: (String with: Character lf) with: ' '].
	(s includes: Character cr) ifTrue: [s := s copyReplaceAll: (String with: Character cr) with: ' '].
	^ s! !

!ImperiumErroLinguagem methodsFor: 'texto'!
description
	^ self messageText! !


"======================== ImperiumLinguagem: apoio ========================"!

!ImperiumLinguagem class methodsFor: 'texto'!
juntar: partes
	"Concatena mantendo UnicodeString (o WriteStream sobre String perde o que passa de Latin-1).
	 Por metades (dividir e juntar): custo n log n, e não n ao quadrado como o inject."
	| a n |
	a := partes asArray.
	n := a size.
	n = 0 ifTrue: [^ ''].
	n = 1 ifTrue: [^ a first asString].
	n <= 8 ifTrue: [^ a inject: '' into: [:x :y | x , y asString]].
	^ (self juntar: (a copyFrom: 1 to: n // 2)) , (self juntar: (a copyFrom: n // 2 + 1 to: n))! !

!ImperiumLinguagem class methodsFor: 'texto'!
juntar: partes com: separador
	| r |
	r := OrderedCollection new.
	partes do: [:p | r add: p asString] separatedBy: [r add: separador].
	^ self juntar: r! !

!ImperiumLinguagem class methodsFor: 'texto'!
acentos
	Acentos isNil ifTrue: [ | de para |
		de := 'áàâãäéèêëíìîïóòôõöúùûüç'.
		para := 'aaaaaeeeeiiiiooooouuuuc'.
		Acentos := Dictionary new.
		1 to: de size do: [:i | Acentos at: (de at: i) put: (para at: i)]].
	^ Acentos! !

!ImperiumLinguagem class methodsFor: 'texto'!
norma: s
	"Minúsculas e sem acento, para comparar palavra-chave: contém = contem, Média = media."
	| t mapa |
	s isNil ifTrue: [^ ''].
	t := s asString asLowercase.
	mapa := self acentos.
	(t anySatisfy: [:c | mapa includesKey: c]) ifFalse: [^ t].
	^ self juntar: (t asArray collect: [:c | (mapa at: c ifAbsent: [c]) asString])! !

!ImperiumLinguagem class methodsFor: 'texto'!
dois: n
	^ n < 10 ifTrue: ['0' , n printString] ifFalse: [n printString]! !

!ImperiumLinguagem class methodsFor: 'texto'!
texto: v
	"Texto curto de um valor (célula de resposta, comparação de conjunto)."
	| c n |
	v isNil ifTrue: [^ ''].
	v isString ifTrue: [^ v].
	v == true ifTrue: [^ 'verdadeiro'].
	v == false ifTrue: [^ 'falso'].
	(v isKindOf: DateAndTime) ifTrue: [
		^ v yearNumber printString , '-' , (self dois: v monthIndex) , '-' , (self dois: v dayOfMonth) , ' ' , (self dois: v hour) , ':' , (self dois: v minute)].
	(v isKindOf: Date) ifTrue: [
		^ v yearNumber printString , '-' , (self dois: v monthIndex) , '-' , (self dois: v dayOfMonth)].
	(v isNumber and: [v isFraction and: [v class name ~= #ImperiumDecimal]]) ifTrue: [
		"fração comum (média feita aqui): duas casas"
		n := (v * 100) rounded.
		c := (n abs \\ 100) printString.
		c size < 2 ifTrue: [c := '0' , c].
		^ (n < 0 ifTrue: ['-'] ifFalse: ['']) , (n abs // 100) printString , '.' , c].
	v isFloat ifTrue: [^ ((v * 100) rounded / 100) asFloat printString].
	^ v printString! !

!ImperiumLinguagem class methodsFor: 'texto'!
celula: v
	| s |
	s := self texto: v.
	(s includes: Character tab) ifTrue: [s := s copyReplaceAll: (String with: Character tab) with: ' '].
	(s includes: Character cr) ifTrue: [s := s copyReplaceAll: (String with: Character cr) with: ' '].
	(s includes: Character lf) ifTrue: [s := s copyReplaceAll: (String with: Character lf) with: ' '].
	s size > 80 ifTrue: [s := (s copyFrom: 1 to: 77) , '...'].
	^ s! !

!ImperiumLinguagem class methodsFor: 'texto'!
literal: v
	"Valor como o dono escreveria (para explicar)."
	v isNil ifTrue: [^ 'nulo'].
	v isString ifTrue: [^ '"' , v , '"'].
	^ self texto: v! !

!ImperiumLinguagem class methodsFor: 'valores'!
numeroDe: s
	"Número exato (Integer ou fração) de um texto como 40, -3, 1234567.89; nil se não for número. 1.27.2 não é número."
	| t neg int frac den ponto v |
	s isNil ifTrue: [^ nil].
	s isNumber ifTrue: [^ s].
	s isString ifFalse: [^ nil].
	t := s withBlanksTrimmed.
	t isEmpty ifTrue: [^ nil].
	(t includes: $,) ifTrue: [t := self semMilhar: t. t isNil ifTrue: [^ nil]].
	neg := t first = $-.
	neg ifTrue: [t := t copyFrom: 2 to: t size].
	(t isEmpty or: [t first = $. or: [t last = $.]]) ifTrue: [^ nil].
	int := 0. frac := 0. den := 1. ponto := false.
	t do: [:c |
		c = $.
			ifTrue: [ponto ifTrue: [^ nil]. ponto := true]
			ifFalse: [
				c isDigit ifFalse: [^ nil].
				ponto
					ifTrue: [frac := frac * 10 + c digitValue. den := den * 10]
					ifFalse: [int := int * 10 + c digitValue]]].
	v := int + (frac / den).
	^ neg ifTrue: [v negated] ifFalse: [v]! !

!ImperiumLinguagem class methodsFor: 'valores'!
semMilhar: t
	"Número no jeito brasileiro (1.234,56 / 12,5 / -0,75) para o jeito do Smalltalk (1234.56); nil se não for.
	 Com vírgula, o ponto só vale como milhar em grupos de 3. Sem vírgula, o ponto é decimal (como no banco)."
	| partes inteira grupos |
	(t occurrencesOf: $,) = 1 ifFalse: [^ nil].
	partes := t subStrings: ','.
	(partes size = 2 and: [partes last notEmpty and: [partes last allSatisfy: [:c | c isDigit]]]) ifFalse: [^ nil].
	inteira := partes first.
	(inteira includes: $.) ifTrue: [
		grupos := inteira subStrings: '.'.
		((inteira occurrencesOf: $.) = (grupos size - 1)
			and: [(grupos first size between: 1 and: 4)
			and: [(grupos allButFirst allSatisfy: [:g | g size = 3])]]) ifFalse: [^ nil].
		inteira := self juntar: grupos].
	^ inteira , '.' , partes last! !

!ImperiumLinguagem class methodsFor: 'valores'!
dataDe: s
	"Date de aaaa-mm-dd; nil se não for data."
	| t a m d |
	s isString ifFalse: [^ nil].
	t := s withBlanksTrimmed.
	(t size >= 10 and: [(t at: 5) = $- and: [(t at: 8) = $-]]) ifFalse: [^ nil].
	t size > 10 ifTrue: [(' T' includes: (t at: 11)) ifFalse: [^ nil]].
	a := self numeroDe: (t copyFrom: 1 to: 4).
	m := self numeroDe: (t copyFrom: 6 to: 7).
	d := self numeroDe: (t copyFrom: 9 to: 10).
	(a isInteger and: [m isInteger and: [d isInteger and: [m between: 1 and: 12] and: [d between: 1 and: 31]]]) ifFalse: [^ nil].
	^ [Date year: a month: m day: d] on: Error do: [:e | e return: nil]! !

!ImperiumLinguagem class methodsFor: 'valores'!
compara: v com: x
	"-1, 0 ou 1 (v diante de x), convertendo v para o tipo de x; nil se não dá para comparar."
	| n d t |
	x isNumber ifTrue: [
		n := self numeroDe: v.
		n isNil ifTrue: [^ nil].
		^ n < x ifTrue: [-1] ifFalse: [n = x ifTrue: [0] ifFalse: [1]]].
	(x == true or: [x == false]) ifTrue: [ | b |
		b := v == true or: [#('true' 't' 'sim' 'verdadeiro' '1') includes: (self norma: (self texto: v))].
		^ b = x ifTrue: [0] ifFalse: [1]].
	(x isKindOf: Date) ifTrue: [
		d := (v isKindOf: Date) ifTrue: [v] ifFalse: [
			(v isKindOf: DateAndTime) ifTrue: [v date] ifFalse: [self dataDe: (self texto: v)]].
		d isNil ifTrue: [^ nil].
		^ d < x ifTrue: [-1] ifFalse: [d = x ifTrue: [0] ifFalse: [1]]].
	v isNil ifTrue: [^ nil].
	t := (self texto: v) withBlanksTrimmed.
	^ t = x ifTrue: [0] ifFalse: [t < x ifTrue: [-1] ifFalse: [1]]! !

!ImperiumLinguagem class methodsFor: 'valores'!
valor: a antesDe: b
	"Ordem crescente para ordenar linhas: números pelo valor, datas pela data, o resto pelo texto; nulo no fim."
	| na nb |
	a isNil ifTrue: [^ false].
	b isNil ifTrue: [^ true].
	na := self numeroDe: a. nb := self numeroDe: b.
	(na notNil and: [nb notNil]) ifTrue: [^ na <= nb].
	((a isKindOf: Magnitude) and: [(b isKindOf: Magnitude) and: [a class = b class]]) ifTrue: [^ a <= b].
	^ (self texto: a) <= (self texto: b)! !

!ImperiumLinguagem class methodsFor: 'valores'!
chaveDeColuna: s
	"Forma de comparar nome de coluna: minúsculas, sem acento, só letras e dígitos, palavras separadas por um espaço ('Valor (R$)' -> 'valor r', 'valor_total' -> 'valor total')."
	| t ws |
	t := self norma: (self texto: s).
	ws := WriteStream on: String new.
	t do: [:c | (c isLetter or: [c isDigit]) ifTrue: [ws nextPut: c] ifFalse: [ws nextPut: $ ]].
	^ self juntar: (ws contents subStrings: ' ') com: ' '! !

!ImperiumLinguagem class methodsFor: 'valores'!
indiceDaColuna: nome em: cols
	"Posição da coluna (0 = não achou ou ficou ambíguo): o nome exato; senão o mesmo nome sem caixa, acento nem símbolo
	 ('Item' = 'item', 'R$' = 'r$', 'medido' = '% medido'); senão a única coluna cujo nome começa por essas palavras ('valor' = 'valor (r$)')."
	| i k ks cand |
	nome isNil ifTrue: [^ 0].
	i := cols indexOf: nome.
	i > 0 ifTrue: [^ i].
	k := self chaveDeColuna: nome.
	k isEmpty ifTrue: [^ 0].
	ks := cols asArray collect: [:c | self chaveDeColuna: c].
	cand := (1 to: ks size) select: [:j | (ks at: j) = k].
	cand size = 1 ifTrue: [^ cand first].
	cand size > 1 ifTrue: [^ 0].
	cand := (1 to: ks size) select: [:j | (ks at: j) beginsWith: k , ' '].
	cand size = 1 ifTrue: [^ cand first].
	^ 0! !

!ImperiumLinguagem class methodsFor: 'valores'!
nomeComSimbolo: s
	"Palavra que serve de nome de coluna fora do banco: letras, dígitos, _ e os símbolos $ % º ª (R$, %medido, nº), com ao menos uma letra ou dígito."
	s isEmpty ifTrue: [^ false].
	(s anySatisfy: [:c | c isLetter or: [c isDigit]]) ifFalse: [^ false].
	^ s allSatisfy: [:c | c isLetter or: [c isDigit or: ['_$%ºª' includes: c]]]! !

!ImperiumLinguagem class methodsFor: 'valores'!
identificadorValido: s
	"Nome de coluna ou de tabela que pode ir no SQL sem citar: letra ou _, depois letras, dígitos ou _ (ASCII)."
	s isEmpty ifTrue: [^ false].
	(s first isLetter or: [s first = $_]) ifFalse: [^ false].
	^ s allSatisfy: [:c | (c codePoint < 128) and: [c isLetter or: [c isDigit or: [c = $_]]]]! !

!ImperiumLinguagem class methodsFor: 'configuracao'!
ponte
	"Ponte do banco usada pelas frases (ImperiumPontePg default, salvo troca)."
	Ponte isNil ifTrue: [
		(Smalltalk includesKey: #ImperiumPontePg) ifFalse: [
			^ ImperiumErroLinguagem linha: nil palavra: 'banco' motivo: 'a ponte do banco (Imperium-PonteBanco.st) não está carregada' aceitos: nil].
		Ponte := (Smalltalk at: #ImperiumPontePg) default].
	^ Ponte! !

!ImperiumLinguagem class methodsFor: 'configuracao'!
ponte: umaPonte
	Ponte := umaPonte! !

!ImperiumLinguagem class methodsFor: 'fontes'!
fontes
	"Cadastro das fontes: palavra (sem acento) -> quem sabe criar a fonte (responde fonteDe: analisador e exemploDeFonte).
	 banco, comando e nome guardado são da gramática; o resto entra por aqui, sem mexer no analisador."
	Fontes isNil ifTrue: [
		Fontes := Dictionary new.
		Fontes at: 'pasta' put: ImperiumFontePasta; at: 'arquivo' put: ImperiumFonteArquivo].
	^ Fontes! !

!ImperiumLinguagem class methodsFor: 'fontes'!
registraFonte: palavra classe: umaClasse
	"umaClasse responde fonteDe: umAnalisador (devolve uma ImperiumFonte) e exemploDeFonte (texto para a lista de erro)."
	(palavra isEmpty or: [(ImperiumLinguagem identificadorValido: (self norma: palavra)) not]) ifTrue: [
		^ ImperiumErroLinguagem linha: nil palavra: palavra motivo: 'nome de fonte inválido (letras, dígitos e _)' aceitos: nil].
	((#('banco' 'tabela' 'comando' 'rode' 'mostre' 'powershell' 'python' 'cmd' 'bash' 'no' 'em' 'de' 'do' 'da' 'dos' 'das') , ImperiumFicha chaves , ImperiumAnalisador reservadas)
		includes: (self norma: palavra)) ifTrue: [
		^ ImperiumErroLinguagem linha: nil palavra: palavra motivo: 'essa palavra é da gramática' aceitos: nil].
	self fontes at: (self norma: palavra) put: umaClasse.
	^ umaClasse! !

!ImperiumLinguagem class methodsFor: 'fontes'!
registraFonte: palavra bloco: umBloco
	^ self registraFonte: palavra bloco: umBloco colunas: nil explica: nil! !

!ImperiumLinguagem class methodsFor: 'fontes'!
registraFonte: palavra bloco: umBloco colunas: lista explica: texto
	"Fonte simples: [:alvo | ...] recebe o texto entre aspas (da <palavra> ""alvo"") e devolve as linhas.
	 colunas: as colunas que a fonte sempre traz (deixa a compilação conferir nomes); nil = só na execução."
	^ self registraFonte: palavra classe: (ImperiumFonteBloco palavra: palavra bloco: umBloco colunas: lista explica: texto)! !

!ImperiumLinguagem class methodsFor: 'fontes'!
esqueceFonte: palavra
	self fontes removeKey: (self norma: palavra) ifAbsent: [nil]! !

!ImperiumLinguagem class methodsFor: 'fontes'!
fonteRegistrada: palavraNorma
	palavraNorma isNil ifTrue: [^ nil].
	^ self fontes at: palavraNorma ifAbsent: [nil]! !

!ImperiumLinguagem class methodsFor: 'fontes'!
exemplosDeFontes
	^ (self fontes keys asSortedCollection collect: [:k | (self fontes at: k) exemploDeFonte]) asArray! !

!ImperiumLinguagem class methodsFor: 'configuracao'!
limiteDoBanco
	"Linhas trazidas do banco quando a frase não diz o limite."
	^ 200! !

!ImperiumLinguagem class methodsFor: 'entrada'!
ehFicha: texto
	"Ficha quando a primeira linha útil é chave: valor com uma chave conhecida."
	texto lines do: [:l | | s k |
		s := l withBlanksTrimmed.
		(s isEmpty or: [s first = $#]) ifFalse: [
			k := s indexOf: $:.
			k = 0 ifTrue: [^ false].
			^ ImperiumFicha chaves includes: (self norma: (s copyFrom: 1 to: k - 1) withBlanksTrimmed)]].
	^ false! !

!ImperiumLinguagem class methodsFor: 'entrada'!
compilar: texto
	^ (self ehFicha: texto) ifTrue: [ImperiumFicha compilar: texto] ifFalse: [ImperiumFrase compilar: texto]! !

!ImperiumLinguagem class methodsFor: 'entrada'!
rodar: texto
	"Compila e executa; devolve o texto da resposta (ou 'ERRO linha n: ...')."
	^ [(self compilar: texto) rodar]
		on: ImperiumErroLinguagem do: [:e | e return: 'ERRO ' , e messageText]! !

!ImperiumLinguagem class methodsFor: 'entrada'!
explicar: texto
	"O que a frase ou ficha vai fazer (SQL, comando, passos), sem executar."
	^ [(self compilar: texto) explicar]
		on: ImperiumErroLinguagem do: [:e | e return: 'ERRO ' , e messageText]! !


"======================== ImperiumLeitor ========================"!

!ImperiumLeitor class methodsFor: 'criacao'!
linha: n texto: s
	^ self new setLinha: n tokens: (self tokens: s linha: n)! !

!ImperiumLeitor class methodsFor: 'criacao'!
ehDePalavra: c
	"Letras, dígitos e _ . * ? - (caminho e curinga) e, desde 28/12/2026, $ % º ª (nome de coluna como R$ e %medido)."
	^ c isLetter or: [c isDigit or: ['_.*?-$%ºª' includes: c]]! !

!ImperiumLeitor class methodsFor: 'criacao'!
tokens: s linha: n
	| cs i j toks ch txt |
	cs := s asArray.
	i := 1.
	toks := OrderedCollection new.
	[i <= cs size] whileTrue: [
		ch := cs at: i.
		ch isSeparator
			ifTrue: [i := i + 1]
			ifFalse: [
				ch = $"
					ifTrue: [
						j := i + 1.
						[j <= cs size and: [(cs at: j) ~= $"]] whileTrue: [j := j + 1].
						j > cs size ifTrue: [
							^ ImperiumErroLinguagem linha: n palavra: (self pedaco: s de: i ate: cs size)
								motivo: 'aspas abertas e não fechadas' aceitos: #('"texto entre aspas"')].
						txt := self pedaco: s de: i + 1 ate: j - 1.
						toks add: {#texto. txt. txt. '"' , txt , '"'}.
						i := j + 1]
					ifFalse: [
						ch = $[ ifTrue: [
							"[nome da coluna]: nome com espaço ou símbolo, tal como está no cabeçalho. A norma leva os colchetes, para nunca casar com palavra-chave."
							j := i + 1.
							[j <= cs size and: [(cs at: j) ~= $]]] whileTrue: [j := j + 1].
							j > cs size ifTrue: [
								^ ImperiumErroLinguagem linha: n palavra: (self pedaco: s de: i ate: cs size)
									motivo: 'colchete aberto e não fechado' aceitos: #('[nome da coluna]')].
							txt := (self pedaco: s de: i + 1 ate: j - 1) withBlanksTrimmed.
							txt isEmpty ifTrue: [^ ImperiumErroLinguagem linha: n palavra: '[]' motivo: 'colchetes vazios' aceitos: #('[nome da coluna]')].
							toks add: {#palavra. txt. '[' , (ImperiumLinguagem norma: txt) , ']'. '[' , txt , ']'}.
							i := j + 1] ifFalse: [
						ch = $, ifTrue: [toks add: {#virgula. ','. ','. ','}. i := i + 1] ifFalse: [
						ch = $( ifTrue: [toks add: {#abre. '('. '('. '('}. i := i + 1] ifFalse: [
						ch = $) ifTrue: [toks add: {#fecha. ')'. ')'. ')'}. i := i + 1] ifFalse: [
						('<>=' includes: ch)
							ifTrue: [
								j := i.
								[j <= cs size and: [('<>=' includes: (cs at: j))]] whileTrue: [j := j + 1].
								txt := self pedaco: s de: i ate: j - 1.
								(#('=' '<>' '>' '<' '>=' '<=') includes: txt) ifFalse: [
									^ ImperiumErroLinguagem linha: n palavra: txt aceitos: #('=' '<>' '>' '<' '>=' '<=')].
								toks add: {#op. txt asSymbol. txt. txt}.
								i := j]
							ifFalse: [
								(self ehDePalavra: ch) ifFalse: [
									^ ImperiumErroLinguagem linha: n palavra: ch asString motivo: 'caractere que a linguagem não usa (texto vai entre aspas)' aceitos: nil].
								j := i.
								[j <= cs size and: [self ehDePalavra: (cs at: j)]] whileTrue: [j := j + 1].
								txt := self pedaco: s de: i ate: j - 1.
								toks add: (self classifica: txt).
								i := j]]]]]]]].
	^ toks asArray! !

!ImperiumLeitor class methodsFor: 'criacao'!
pedaco: s de: i ate: j
	"Trecho do texto original, por índice de caractere: uma cópia só (o valor de 1 MB entre aspas custa tempo linear)."
	i > j ifTrue: [^ ''].
	^ s copyFrom: i to: j! !

!ImperiumLeitor class methodsFor: 'criacao'!
classifica: txt
	| v |
	v := ImperiumLinguagem numeroDe: txt.
	v notNil ifTrue: [^ {#numero. v. txt. txt}].
	v := ImperiumLinguagem dataDe: txt.
	(v notNil and: [txt size = 10]) ifTrue: [^ {#data. v. txt. txt}].
	^ {#palavra. txt. ImperiumLinguagem norma: txt. txt}! !

!ImperiumLeitor methodsFor: 'acesso'!
setLinha: n tokens: t
	linha := n. tokens := t. pos := 1! !

!ImperiumLeitor methodsFor: 'acesso'!
linha
	^ linha! !

!ImperiumLeitor methodsFor: 'acesso'!
fim
	^ pos > tokens size! !

!ImperiumLeitor methodsFor: 'acesso'!
tipo
	^ self fim ifTrue: [nil] ifFalse: [(tokens at: pos) at: 1]! !

!ImperiumLeitor methodsFor: 'acesso'!
valor
	^ self fim ifTrue: [nil] ifFalse: [(tokens at: pos) at: 2]! !

!ImperiumLeitor methodsFor: 'acesso'!
norma
	^ self fim ifTrue: [nil] ifFalse: [(tokens at: pos) at: 3]! !

!ImperiumLeitor methodsFor: 'acesso'!
original
	^ self fim ifTrue: [nil] ifFalse: [(tokens at: pos) at: 4]! !

!ImperiumLeitor methodsFor: 'acesso'!
normaAdiante: k
	"Norma da palavra k posições à frente (nil se não for palavra)."
	| i |
	i := pos + k.
	i > tokens size ifTrue: [^ nil].
	((tokens at: i) at: 1) = #palavra ifFalse: [^ nil].
	^ (tokens at: i) at: 3! !

!ImperiumLeitor methodsFor: 'acesso'!
avanca
	| t |
	t := tokens at: pos.
	pos := pos + 1.
	^ t at: 2! !

!ImperiumLeitor methodsFor: 'acesso'!
eh: palavra
	"A próxima é esta palavra (sem acento, minúscula)? Não consome."
	^ self tipo = #palavra and: [self norma = palavra]! !

!ImperiumLeitor methodsFor: 'acesso'!
aceita: palavra
	(self eh: palavra) ifTrue: [pos := pos + 1. ^ true].
	^ false! !

!ImperiumLeitor methodsFor: 'acesso'!
espera: palavra aceitos: lista
	(self aceita: palavra) ifFalse: [self falha: lista]! !

!ImperiumLeitor methodsFor: 'acesso'!
falha: aceitos
	^ ImperiumErroLinguagem linha: linha palavra: self original aceitos: aceitos! !

!ImperiumLeitor methodsFor: 'acesso'!
falha: aceitos motivo: m
	^ ImperiumErroLinguagem linha: linha palavra: self original motivo: m aceitos: aceitos! !


"======================== ImperiumTabela ========================"!

!ImperiumTabela class methodsFor: 'criacao'!
colunas: c linhas: l
	^ self new setColunas: c linhas: l! !

!ImperiumTabela methodsFor: 'acesso'!
setColunas: c linhas: l
	colunas := c asArray. linhas := l asArray. total := linhas size! !

!ImperiumTabela methodsFor: 'acesso'!
colunas
	^ colunas! !

!ImperiumTabela methodsFor: 'acesso'!
linhas
	^ linhas! !

!ImperiumTabela methodsFor: 'acesso'!
size
	^ linhas size! !

!ImperiumTabela methodsFor: 'acesso'!
total
	"Linhas antes do limite."
	^ total! !

!ImperiumTabela methodsFor: 'acesso'!
total: n
	total := n! !

!ImperiumTabela methodsFor: 'acesso'!
rotulo
	^ rotulo! !

!ImperiumTabela methodsFor: 'acesso'!
rotulo: s
	rotulo := s! !

!ImperiumTabela methodsFor: 'acesso'!
origem
	^ origem! !

!ImperiumTabela methodsFor: 'acesso'!
origem: s
	origem := s! !

!ImperiumTabela methodsFor: 'acesso'!
milissegundos
	^ milissegundos! !

!ImperiumTabela methodsFor: 'acesso'!
aviso
	"Texto curto quando a leitura foi cortada (ex.: pasta com mais arquivos que o teto)."
	^ aviso! !

!ImperiumTabela methodsFor: 'acesso'!
aviso: s
	aviso := s! !

!ImperiumTabela methodsFor: 'acesso'!
milissegundos: n
	milissegundos := n! !

!ImperiumTabela methodsFor: 'acesso'!
coluna: nome
	| i |
	i := ImperiumLinguagem indiceDaColuna: nome em: colunas.
	i = 0 ifTrue: [^ ImperiumErroLinguagem linha: nil palavra: nome motivo: 'essa coluna não existe' aceitos: colunas].
	^ linhas collect: [:l | l at: i]! !

!ImperiumTabela methodsFor: 'acesso'!
valor
	"Primeiro valor da primeira linha."
	^ linhas isEmpty ifTrue: [nil] ifFalse: [linhas first first]! !

!ImperiumTabela methodsFor: 'acesso'!
registros
	^ linhas collect: [:l | | d | d := OrderedDictionary new. colunas with: l do: [:c :v | d at: c put: v]. d]! !

!ImperiumTabela methodsFor: 'texto'!
cabecalho
	| partes |
	partes := OrderedCollection new.
	rotulo notNil ifTrue: [partes add: rotulo; add: ': '].
	partes add: linhas size printString; add: (linhas size = 1 ifTrue: [' linha x '] ifFalse: [' linhas x ']).
	partes add: colunas size printString; add: (colunas size = 1 ifTrue: [' coluna'] ifFalse: [' colunas']).
	(total notNil and: [total > linhas size]) ifTrue: [partes add: ' (de '; add: total printString; add: ')'].
	aviso notNil ifTrue: [partes add: ' [aviso: '; add: aviso; add: ']'].
	^ ImperiumLinguagem juntar: partes! !

!ImperiumTabela methodsFor: 'texto'!
texto
	^ self texto: 10! !

!ImperiumTabela methodsFor: 'texto'!
texto: n
	"Cabeçalho, nomes das colunas e até n linhas separadas por TAB."
	| partes tab nl |
	tab := String with: Character tab.
	nl := String with: Character lf.
	partes := OrderedCollection new.
	partes add: self cabecalho; add: nl.
	colunas do: [:c | partes add: c] separatedBy: [partes add: tab].
	(linhas copyFrom: 1 to: (n min: linhas size)) do: [:l |
		partes add: nl.
		l do: [:v | partes add: (ImperiumLinguagem celula: v)] separatedBy: [partes add: tab]].
	linhas size > n ifTrue: [partes add: nl; add: '... mais '; add: (linhas size - n) printString; add: ' linhas'].
	^ ImperiumLinguagem juntar: partes! !

!ImperiumTabela methodsFor: 'texto'!
printOn: aStream
	aStream nextPutAll: 'Tabela '; print: linhas size; nextPutAll: ' x '; print: colunas size.
	(total notNil and: [total > linhas size]) ifTrue: [aStream nextPutAll: ' (de '; print: total; nextPutAll: ')']! !


"======================== Fontes ========================"!

!ImperiumFonte class methodsFor: 'cadastro'!
fonteDe: umAnalisador
	"Fonte cadastrada: lê o resto da cláusula (em geral um texto entre aspas) e devolve a fonte. Padrão: um texto."
	^ self new setAlvo: umAnalisador texto! !

!ImperiumFonte class methodsFor: 'cadastro'!
exemploDeFonte
	^ 'da ' , self name , ' "..."'! !

!ImperiumFonte class methodsFor: 'cadastro'!
tabelaDe: r
	"Converte o que uma fonte devolve em ImperiumTabela: ImperiumTabela, resultado com colunas/linhas, coleção de dicionários,
	 matriz (Array de linhas, 1a linha = nomes das colunas), coleção de textos (numero, linha), texto (uma linha por linha)."
	| n cols |
	(r isKindOf: ImperiumTabela) ifTrue: [^ r].
	r isNil ifTrue: [^ ImperiumTabela colunas: #() linhas: #()].
	r isString ifTrue: [^ self tabelaDe: r lines].
	((r respondsTo: #colunas) and: [r respondsTo: #linhas]) ifTrue: [^ ImperiumTabela colunas: r colunas asArray linhas: r linhas asArray].
	(r isCollection and: [r isEmpty]) ifTrue: [^ ImperiumTabela colunas: #() linhas: #()].
	r isCollection ifFalse: [^ ImperiumTabela colunas: #('valor') linhas: {{r}}].
	(r anyOne isKindOf: Dictionary) ifTrue: [
		cols := OrderedCollection new.
		r do: [:d | d keysDo: [:k | (cols includes: k asString) ifFalse: [cols add: k asString]]].
		^ ImperiumTabela colunas: cols asArray linhas: (r asArray collect: [:d | cols asArray collect: [:k | d at: k ifAbsent: [d at: k asSymbol ifAbsent: [nil]]]])].
	r anyOne isString ifTrue: [
		n := 0.
		^ ImperiumTabela colunas: #('numero' 'linha') linhas: (r asArray collect: [:l | n := n + 1. {n. l}])].
	(r anyOne isCollection) ifTrue: [ | a |
		a := r asArray.
		cols := a first asArray collect: [:x | ImperiumLinguagem norma: (ImperiumLinguagem texto: x) withBlanksTrimmed].
		^ ImperiumTabela colunas: cols linhas: (a allButFirst collect: [:l | | v | v := l asArray.
			(1 to: cols size) collect: [:i | i <= v size ifTrue: [v at: i] ifFalse: [nil]]])].
	^ ImperiumTabela colunas: #('valor') linhas: (r asArray collect: [:x | {x}])! !

!ImperiumFonte methodsFor: 'cadastro'!
setAlvo: umTexto
	"Fontes que só recebem um texto (caminho, endereço...) guardam aqui; quem tem mais partes reescreve fonteDe:."
	^ self! !

!ImperiumFonte methodsFor: 'tipo'!
ehBanco
	^ false! !

!ImperiumFonte methodsFor: 'tipo'!
ehPasta
	^ false! !

!ImperiumFonte methodsFor: 'tipo'!
temLinhas
	"Tem a coluna linha (arquivo de texto e comando)."
	^ false! !

!ImperiumFonte methodsFor: 'tipo'!
colunasConhecidasEm: definidos
	"Colunas sabidas na compilação (nil = só na execução)."
	^ nil! !

!ImperiumFonteBanco class methodsFor: 'criacao'!
tabela: t
	^ self new setTabela: t! !

!ImperiumFonteBanco methodsFor: 'acesso'!
setTabela: t
	tabela := t! !

!ImperiumFonteBanco methodsFor: 'acesso'!
tabela
	^ tabela! !

!ImperiumFonteBanco methodsFor: 'tipo'!
ehBanco
	^ true! !

!ImperiumFonteBanco methodsFor: 'texto'!
explicar
	^ 'banco, tabela ' , tabela! !

!ImperiumFontePasta class methodsFor: 'criacao'!
caminho: c
	^ self new setCaminho: c! !

!ImperiumFontePasta class methodsFor: 'cadastro'!
fonteDe: umAnalisador
	^ self caminho: umAnalisador texto! !

!ImperiumFontePasta class methodsFor: 'cadastro'!
exemploDeFonte
	^ 'da pasta "..."'! !

!ImperiumFontePasta methodsFor: 'acesso'!
setCaminho: c
	caminho := c. padroes := nil. subpastas := false! !

!ImperiumFontePasta methodsFor: 'acesso'!
padroes: lista
	padroes := lista! !

!ImperiumFontePasta methodsFor: 'acesso'!
subpastas: b
	subpastas := b! !

!ImperiumFontePasta methodsFor: 'tipo'!
ehPasta
	^ true! !

!ImperiumFontePasta methodsFor: 'tipo'!
colunasConhecidasEm: definidos
	^ #('nome' 'extensao' 'tamanho' 'data' 'pasta' 'caminho')! !

!ImperiumFontePasta methodsFor: 'texto'!
explicar
	^ 'pasta "' , caminho , '"' , (padroes isNil ifTrue: [', todos os arquivos'] ifFalse: [', arquivos ' , (ImperiumLinguagem juntar: padroes com: ' ')]) , (subpastas ifTrue: [' (com subpastas)'] ifFalse: [' (sem subpastas)'])! !

!ImperiumFontePasta methodsFor: 'leitura'!
lerEm: programa consulta: c
	| dir lista bloco achados t |
	dir := caminho asDirectoryEntry.
	dir exists ifFalse: [^ ImperiumErroLinguagem linha: c linha palavra: caminho motivo: 'essa pasta não existe' aceitos: nil].
	lista := OrderedCollection new.
	achados := 0.
	bloco := [:f |
		(padroes isNil or: [padroes anySatisfy: [:p | (p copyReplaceAll: '?' with: '#') match: f name]]) ifTrue: [
			achados := achados + 1.
			lista size < self class teto ifTrue: [lista add: f]]].
	subpastas ifTrue: [dir allFilesDo: bloco] ifFalse: [dir files do: bloco].
	t := (ImperiumTabela colunas: (self colunasConhecidasEm: nil)
		linhas: (lista collect: [:f | {f name. f extension. f fileSize. f modificationTime. f parent pathName. f pathName}]))
		origem: 'pasta'; yourself.
	achados > lista size ifTrue: [
		t aviso: 'a pasta tem ' , achados printString , ' arquivos; só os ' , lista size printString , ' primeiros entram na conta'].
	^ t! !

!ImperiumFontePasta class methodsFor: 'limites'!
teto
	"Arquivos lidos por pasta, no máximo (o resto é só contado e vira aviso)."
	^ 20000! !

!ImperiumFonteArquivo class methodsFor: 'criacao'!
caminho: c
	^ self new setCaminho: c! !

!ImperiumFonteArquivo class methodsFor: 'cadastro'!
fonteDe: umAnalisador
	^ self caminho: umAnalisador texto! !

!ImperiumFonteArquivo class methodsFor: 'cadastro'!
exemploDeFonte
	^ 'do arquivo "..."'! !

!ImperiumFonteArquivo methodsFor: 'acesso'!
setCaminho: c
	caminho := c! !

!ImperiumFonteArquivo methodsFor: 'tipo'!
ehTabela
	^ #('.csv' '.tsv') anySatisfy: [:e | caminho asLowercase endsWith: e]! !

!ImperiumFonteArquivo methodsFor: 'tipo'!
temLinhas
	^ self ehTabela not! !

!ImperiumFonteArquivo methodsFor: 'tipo'!
colunasConhecidasEm: definidos
	^ self ehTabela ifTrue: [nil] ifFalse: [#('numero' 'linha')]! !

!ImperiumFonteArquivo methodsFor: 'texto'!
explicar
	^ 'arquivo "' , caminho , '"' , (self ehTabela ifTrue: [' (tabela: a 1a linha dá as colunas)'] ifFalse: [' (uma linha por registro: numero, linha)'])! !

!ImperiumFonteArquivo methodsFor: 'leitura'!
lerEm: programa consulta: c
	| f conteudo ls sep cols n |
	f := caminho asFileEntry.
	f exists ifFalse: [^ ImperiumErroLinguagem linha: c linha palavra: caminho motivo: 'esse arquivo não existe' aceitos: nil].
	f fileSize > 20000000 ifTrue: [^ ImperiumErroLinguagem linha: c linha palavra: caminho motivo: 'arquivo maior que 20 MB' aceitos: nil].
	conteudo := f fileContents.
	ls := conteudo lines.
	[ls notEmpty and: [ls last withBlanksTrimmed isEmpty]] whileTrue: [ls := ls allButLast].
	self ehTabela ifFalse: [
		n := 0.
		^ (ImperiumTabela colunas: #('numero' 'linha') linhas: (ls collect: [:l | n := n + 1. {n. l}])) origem: 'arquivo'; yourself].
	ls := ls reject: [:l | l withBlanksTrimmed isEmpty].
	ls isEmpty ifTrue: [^ (ImperiumTabela colunas: #() linhas: #()) origem: 'arquivo'; yourself].
	sep := (ls first includes: $;) ifTrue: [$;] ifFalse: [(ls first includes: Character tab) ifTrue: [Character tab] ifFalse: [$,]].
	cols := (self partes: ls first sep: sep) collect: [:x | ImperiumLinguagem norma: x].
	^ (ImperiumTabela colunas: cols
		linhas: ((ls allButFirst) collect: [:l | | p |
			p := self partes: l sep: sep.
			(1 to: cols size) collect: [:i | i <= p size ifTrue: [p at: i] ifFalse: [nil]]]))
		origem: 'arquivo'; yourself! !

!ImperiumFonteArquivo methodsFor: 'leitura'!
partes: linha sep: sep
	"Campos de uma linha de CSV: campo entre aspas guarda o separador; aspas duplas dentro dele valem uma aspa."
	| r atual cs i c dentro aspas |
	r := OrderedCollection new. atual := OrderedCollection new.
	cs := linha asArray. i := 1. dentro := false. aspas := false.
	[i <= cs size] whileTrue: [
		c := cs at: i.
		dentro
			ifTrue: [
				c = $"
					ifTrue: [
						(i < cs size and: [(cs at: i + 1) = $"])
							ifTrue: [atual add: $". i := i + 1]
							ifFalse: [dentro := false]]
					ifFalse: [atual add: c]]
			ifFalse: [
				c = sep
					ifTrue: [
						r add: (aspas ifTrue: [ImperiumLinguagem juntar: atual] ifFalse: [(ImperiumLinguagem juntar: atual) withBlanksTrimmed]).
						atual := OrderedCollection new. aspas := false]
					ifFalse: [
						(c = $" and: [(atual allSatisfy: [:x | x isSeparator])])
							ifTrue: [atual := OrderedCollection new. dentro := true. aspas := true]
							ifFalse: [atual add: c]]].
		i := i + 1].
	r add: (aspas ifTrue: [ImperiumLinguagem juntar: atual] ifFalse: [(ImperiumLinguagem juntar: atual) withBlanksTrimmed]).
	^ r asArray! !

!ImperiumFonteComando class methodsFor: 'criacao'!
linguagem: l comando: c diretorio: d
	^ self new setLinguagem: l comando: c diretorio: d! !

!ImperiumFonteComando methodsFor: 'acesso'!
setLinguagem: l comando: c diretorio: d
	linguagem := l. comando := c. diretorio := d! !

!ImperiumFonteComando methodsFor: 'tipo'!
temLinhas
	^ true! !

!ImperiumFonteComando methodsFor: 'tipo'!
colunasConhecidasEm: definidos
	^ #('numero' 'linha')! !

!ImperiumFonteComando methodsFor: 'texto'!
explicar
	| p |
	p := linguagem = #programa
		ifTrue: [ | ps | ps := self partes.
			'programa ' , ps first , (ps size > 1
				ifTrue: [', argumentos ' , (ImperiumLinguagem juntar: (ps allButFirst collect: [:a | '[' , a , ']']) com: ' ')]
				ifFalse: [''])]
		ifFalse: [linguagem , ': ' , comando].
	^ 'comando ' , p , (diretorio isNil ifTrue: [''] ifFalse: [' (na pasta "' , diretorio , '")']) , ', uma linha da saída por registro (numero, linha), limite 60 s'! !

!ImperiumFonteComando methodsFor: 'leitura'!
partes
	"Divide o comando por espaços; trecho entre aspas simples fica inteiro."
	| r atual dentro |
	r := OrderedCollection new. atual := OrderedCollection new. dentro := false.
	comando asArray do: [:c |
		c = $'
			ifTrue: [dentro := dentro not]
			ifFalse: [
				(c isSeparator and: [dentro not])
					ifTrue: [atual notEmpty ifTrue: [r add: (ImperiumLinguagem juntar: atual)]. atual := OrderedCollection new]
					ifFalse: [atual add: c]]].
	atual notEmpty ifTrue: [r add: (ImperiumLinguagem juntar: atual)].
	^ r asArray! !

!ImperiumFonteComando methodsFor: 'leitura'!
lerEm: programa consulta: c
	| P proc s ps ls n |
	P := Smalltalk at: #ImperiumProcesso ifAbsent: [
		^ ImperiumErroLinguagem linha: c linha palavra: 'rode' motivo: 'a ponte de processos (Imperium-PonteProcesso.st) não está carregada' aceitos: nil].
	linguagem = #programa ifTrue: [
		ps := self partes.
		ps isEmpty ifTrue: [^ ImperiumErroLinguagem linha: c linha palavra: '""' motivo: 'comando vazio' aceitos: nil].
		proc := P programa: ps first argumentos: ps allButFirst].
	linguagem = #powershell ifTrue: [proc := P preparaPowershell: comando].
	linguagem = #python ifTrue: [proc := P preparaPython: comando args: #()].
	linguagem = #cmd ifTrue: [proc := P preparaCmd: comando].
	linguagem = #bash ifTrue: [proc := P preparaBash: comando].
	diretorio notNil ifTrue: [proc diretorio: diretorio].
	proc limite: 60.
	s := proc executa.
	s falha notNil ifTrue: [^ ImperiumErroLinguagem linha: c linha palavra: comando motivo: 'não consegui rodar: ' , s falha asString aceitos: nil].
	ls := s linhas.
	(ls isEmpty and: [s ok not]) ifTrue: [ls := s linhasDeErro].
	n := 0.
	^ (ImperiumTabela colunas: #('numero' 'linha') linhas: (ls collect: [:l | n := n + 1. {n. l}]))
		origem: 'comando (código ' , s codigo printString , ')'; yourself! !

!ImperiumFonteBloco class methodsFor: 'criacao'!
palavra: p bloco: b colunas: lista explica: texto
	^ self new setPalavra: p bloco: b colunas: lista explica: texto! !

!ImperiumFonteBloco methodsFor: 'acesso'!
setPalavra: p bloco: b colunas: lista explica: texto
	palavra := p. bloco := b. colunasFixas := lista isNil ifTrue: [nil] ifFalse: [lista asArray]. descricao := texto! !

!ImperiumFonteBloco methodsFor: 'cadastro'!
fonteDe: umAnalisador
	"O cadastro guarda este molde; cada frase ganha uma cópia com o seu alvo."
	^ self copy setAlvo: umAnalisador texto! !

!ImperiumFonteBloco methodsFor: 'cadastro'!
exemploDeFonte
	^ 'da ' , palavra , ' "..."'! !

!ImperiumFonteBloco methodsFor: 'cadastro'!
setAlvo: umTexto
	alvo := umTexto! !

!ImperiumFonteBloco methodsFor: 'tipo'!
temLinhas
	^ colunasFixas notNil and: [colunasFixas includes: 'linha']! !

!ImperiumFonteBloco methodsFor: 'tipo'!
colunasConhecidasEm: definidos
	^ colunasFixas! !

!ImperiumFonteBloco methodsFor: 'texto'!
explicar
	^ palavra , ' "' , alvo asString , '"' , (descricao isNil ifTrue: [' (fonte cadastrada)'] ifFalse: [' (' , descricao , ')'])! !

!ImperiumFonteBloco methodsFor: 'leitura'!
lerEm: programa consulta: c
	| r |
	r := [bloco value: alvo] on: Error do: [:e |
		(e isKindOf: ImperiumErroLinguagem) ifTrue: [e pass].
		^ ImperiumErroLinguagem linha: c linha palavra: palavra
			motivo: 'a fonte falhou: ' , e class name , ': ' , (e messageText ifNil: [e description]) asString aceitos: nil].
	^ (ImperiumFonte tabelaDe: r) origem: palavra; yourself! !

!ImperiumFonteNome class methodsFor: 'criacao'!
nome: n
	^ self new setNome: n! !

!ImperiumFonteNome methodsFor: 'acesso'!
setNome: n
	nome := n! !

!ImperiumFonteNome methodsFor: 'acesso'!
nome
	^ nome! !

!ImperiumFonteNome methodsFor: 'tipo'!
colunasConhecidasEm: definidos
	^ (definidos at: nome ifAbsent: [^ nil]) colunasDeSaidaEm: definidos! !

!ImperiumFonteNome methodsFor: 'texto'!
explicar
	^ 'resultado guardado ' , nome! !

!ImperiumFonteNome methodsFor: 'leitura'!
lerEm: programa consulta: c
	^ programa resultadoDe: nome linha: c linha! !


"======================== ImperiumCondicao ========================"!

!ImperiumCondicao class methodsFor: 'criacao'!
campo: c operador: op valor: v
	^ self new setCampo: c operador: op valor: v! !

!ImperiumCondicao class methodsFor: 'criacao'!
campo: c emNome: n coluna: col negado: neg
	^ (self new setCampo: c operador: #em valor: nil) setNome: n coluna: col sub: nil negado: neg! !

!ImperiumCondicao class methodsFor: 'criacao'!
campo: c emSub: sub negado: neg
	^ (self new setCampo: c operador: #em valor: nil) setNome: nil coluna: nil sub: sub negado: neg! !

!ImperiumCondicao methodsFor: 'acesso'!
setCampo: c operador: op valor: v
	campo := c. operador := op. valor := v. negado := false! !

!ImperiumCondicao methodsFor: 'acesso'!
setNome: n coluna: col sub: sub negado: neg
	nomeConjunto := n. campoConjunto := col. subconsulta := sub. negado := neg! !

!ImperiumCondicao methodsFor: 'acesso'!
campo
	^ campo! !

!ImperiumCondicao methodsFor: 'acesso'!
operador
	^ operador! !

!ImperiumCondicao methodsFor: 'acesso'!
subconsulta
	^ subconsulta! !

!ImperiumCondicao methodsFor: 'acesso'!
nomeConjunto
	^ nomeConjunto! !

!ImperiumCondicao methodsFor: 'texto'!
explicar
	| ops |
	operador = #em ifTrue: [
		^ campo , (negado ifTrue: [' não está em '] ifFalse: [' está em ']) ,
			(subconsulta isNil
				ifTrue: ['valores de ' , nomeConjunto , (campoConjunto isNil ifTrue: [''] ifFalse: ['.' , campoConjunto])]
				ifFalse: ['(' , subconsulta explicarCurto , ')'])].
	ops := Dictionary new.
	ops at: #contem put: ' contém '; at: #naoContem put: ' não contém '; at: #comeca put: ' começa com '; at: #termina put: ' termina com '.
	^ campo , (ops at: operador ifAbsent: [' ' , operador , ' ']) , (ImperiumLinguagem literal: valor)! !

!ImperiumCondicao methodsFor: 'banco'!
param: v em: ps
	ps add: v.
	^ '$' , ps size printString! !

!ImperiumCondicao methodsFor: 'banco'!
escapaLike: s
	^ ((s copyReplaceAll: '\' with: '\\') copyReplaceAll: '%' with: '\%') copyReplaceAll: '_' with: '\_'! !

!ImperiumCondicao methodsFor: 'banco'!
sqlEm: programa params: ps explicando: soExplicar
	"Pedaço do WHERE com $n; os valores vão para ps, na ordem."
	| s vals |
	operador = #em ifTrue: [
		(subconsulta notNil and: [subconsulta fonte ehBanco])
			ifTrue: [s := campo , ' in (' , (subconsulta sqlEm: programa params: ps explicando: soExplicar colunaUnica: campo) , ')']
			ifFalse: [
				soExplicar
					ifTrue: [s := campo , ' in ($valores de ' , (subconsulta isNil ifTrue: [nomeConjunto , (campoConjunto isNil ifTrue: [''] ifFalse: ['.' , campoConjunto])] ifFalse: ['(' , subconsulta explicarCurto , ')']) , ')']
					ifFalse: [
						vals := (self valoresEm: programa) asArray.
						s := vals isEmpty
							ifTrue: ['false']
							ifFalse: [campo , ' in (' , (ImperiumLinguagem juntar: (vals collect: [:v | self param: v em: ps]) com: ', ') , ')']]].
		^ negado ifTrue: ['not (' , s , ')'] ifFalse: [s]].
	operador = #contem ifTrue: [^ campo , '::text ilike ' , (self param: '%' , (self escapaLike: valor) , '%' em: ps)].
	operador = #naoContem ifTrue: [^ 'not (' , campo , '::text ilike ' , (self param: '%' , (self escapaLike: valor) , '%' em: ps) , ')'].
	operador = #comeca ifTrue: [^ campo , '::text ilike ' , (self param: (self escapaLike: valor) , '%' em: ps)].
	operador = #termina ifTrue: [^ campo , '::text ilike ' , (self param: '%' , (self escapaLike: valor) em: ps)].
	valor isNil ifTrue: [
		operador = #= ifTrue: [^ campo , ' is null'].
		operador = #<> ifTrue: [^ campo , ' is not null']].
	^ campo , ' ' , operador , ' ' , (self param: valor em: ps)! !

!ImperiumCondicao methodsFor: 'execucao'!
valoresEm: programa
	"Conjunto de textos (sem espaços nas pontas) da outra ilha: o nome guardado ou a frase entre parênteses."
	| t col |
	t := subconsulta isNil
		ifTrue: [programa resultadoDe: nomeConjunto linha: nil]
		ifFalse: [subconsulta executarEm: programa].
	t colunas isEmpty ifTrue: [^ Set new].
	col := campoConjunto ifNil: [(t colunas includes: campo) ifTrue: [campo] ifFalse: [t colunas first]].
	^ ((t coluna: col) collect: [:v | (ImperiumLinguagem texto: v) withBlanksTrimmed]) asSet! !

!ImperiumCondicao methodsFor: 'execucao'!
testa: v
	| n x cmp |
	x := valor.
	operador = #contem ifTrue: [^ (ImperiumLinguagem norma: (ImperiumLinguagem texto: v)) includesSubString: (ImperiumLinguagem norma: x)].
	operador = #naoContem ifTrue: [^ ((ImperiumLinguagem norma: (ImperiumLinguagem texto: v)) includesSubString: (ImperiumLinguagem norma: x)) not].
	operador = #comeca ifTrue: [^ (ImperiumLinguagem norma: (ImperiumLinguagem texto: v)) beginsWith: (ImperiumLinguagem norma: x)].
	operador = #termina ifTrue: [^ (ImperiumLinguagem norma: (ImperiumLinguagem texto: v)) endsWith: (ImperiumLinguagem norma: x)].
	x isNil ifTrue: [
		n := v isNil or: [(ImperiumLinguagem texto: v) withBlanksTrimmed isEmpty].
		^ operador = #= ifTrue: [n] ifFalse: [n not]].
	cmp := ImperiumLinguagem compara: v com: x.
	cmp isNil ifTrue: [^ operador = #<>].
	operador = #= ifTrue: [^ cmp = 0].
	operador = #<> ifTrue: [^ cmp ~= 0].
	operador = #> ifTrue: [^ cmp > 0].
	operador = #< ifTrue: [^ cmp < 0].
	operador = #>= ifTrue: [^ cmp >= 0].
	operador = #<= ifTrue: [^ cmp <= 0].
	^ false! !

!ImperiumCondicao methodsFor: 'execucao'!
blocoPara: cols em: programa consulta: c
	"Compila o filtro para um bloco sobre a linha (Array)."
	| i conj neg |
	i := ImperiumLinguagem indiceDaColuna: campo em: cols.
	i = 0 ifTrue: [^ ImperiumErroLinguagem linha: c linha palavra: campo motivo: 'essa coluna não existe aqui' aceitos: cols].
	operador = #em ifTrue: [
		conj := self valoresEm: programa.
		neg := negado.
		^ [:l | (conj includes: (ImperiumLinguagem texto: (l at: i)) withBlanksTrimmed) ~= neg]].
	(#(#contem #naoContem #comeca #termina) includes: operador) ifTrue: [ | nx op |
		"o valor procurado se normaliza uma vez só, não uma vez por linha"
		nx := ImperiumLinguagem norma: valor.
		op := operador.
		^ [:l | | nv |
			nv := ImperiumLinguagem norma: (ImperiumLinguagem texto: (l at: i)).
			op = #contem
				ifTrue: [nv includesSubString: nx]
				ifFalse: [op = #naoContem
					ifTrue: [(nv includesSubString: nx) not]
					ifFalse: [op = #comeca ifTrue: [nv beginsWith: nx] ifFalse: [nv endsWith: nx]]]]].
	^ [:l | self testa: (l at: i)]! !


"======================== ImperiumConsulta ========================"!

!ImperiumConsulta class methodsFor: 'criacao'!
linha: n
	^ self new setLinha: n! !

!ImperiumConsulta methodsFor: 'acesso'!
setLinha: n
	linha := n. condicoes := OrderedCollection new. grupos := #(). descendo := false. ehConjunto := false! !

!ImperiumConsulta methodsFor: 'acesso'!
linha
	^ linha! !

!ImperiumConsulta methodsFor: 'acesso'!
fonte
	^ fonte! !

!ImperiumConsulta methodsFor: 'acesso'!
fonte: f
	fonte := f! !

!ImperiumConsulta methodsFor: 'acesso'!
condicoes
	^ condicoes! !

!ImperiumConsulta methodsFor: 'acesso'!
adicionaCondicao: c
	condicoes add: c! !

!ImperiumConsulta methodsFor: 'acesso'!
agregacao
	^ agregacao! !

!ImperiumConsulta methodsFor: 'acesso'!
agrega: tipo campo: c
	agregacao := tipo. campoAgregado := c! !

!ImperiumConsulta methodsFor: 'acesso'!
campoAgregado
	^ campoAgregado! !

!ImperiumConsulta methodsFor: 'acesso'!
grupos
	^ grupos! !

!ImperiumConsulta methodsFor: 'acesso'!
grupos: lista
	grupos := lista asArray! !

!ImperiumConsulta methodsFor: 'acesso'!
ordem
	^ ordem! !

!ImperiumConsulta methodsFor: 'acesso'!
ordem: c descendo: b
	ordem := c. descendo := b! !

!ImperiumConsulta methodsFor: 'acesso'!
palavraOrdem: p
	palavraOrdem := p! !

!ImperiumConsulta methodsFor: 'acesso'!
palavraOrdem
	^ palavraOrdem! !

!ImperiumConsulta methodsFor: 'acesso'!
limite
	^ limite! !

!ImperiumConsulta methodsFor: 'acesso'!
limite: n
	limite := n! !

!ImperiumConsulta methodsFor: 'acesso'!
colunas
	^ colunas! !

!ImperiumConsulta methodsFor: 'acesso'!
colunas: lista
	colunas := lista asArray! !

!ImperiumConsulta methodsFor: 'acesso'!
nome
	^ nome! !

!ImperiumConsulta methodsFor: 'acesso'!
nome: n
	nome := n! !

!ImperiumConsulta methodsFor: 'acesso'!
mostrar
	^ mostrar! !

!ImperiumConsulta methodsFor: 'acesso'!
mostrar: b
	mostrar := b! !

!ImperiumConsulta methodsFor: 'acesso'!
mostrarN
	^ mostrarN ifNil: [10]! !

!ImperiumConsulta methodsFor: 'acesso'!
mostrarN: n
	mostrarN := n! !

!ImperiumConsulta methodsFor: 'acesso'!
ehConjunto: b
	ehConjunto := b! !

!ImperiumConsulta methodsFor: 'colunas'!
nomeDaConta
	agregacao = #conte ifTrue: [^ 'contagem'].
	agregacao = #some ifTrue: [^ 'soma'].
	agregacao = #media ifTrue: [^ 'media'].
	^ nil! !

!ImperiumConsulta methodsFor: 'colunas'!
colunasDeEntradaEm: definidos
	^ fonte colunasConhecidasEm: definidos! !

!ImperiumConsulta methodsFor: 'colunas'!
colunasAntesDoCorteEm: definidos
	"Colunas depois da conta e antes de 'colunas' (nil = só na execução)."
	agregacao notNil ifTrue: [^ grupos , {self nomeDaConta}].
	^ self colunasDeEntradaEm: definidos! !

!ImperiumConsulta methodsFor: 'colunas'!
colunasDeSaidaEm: definidos
	colunas notNil ifTrue: [^ colunas].
	^ self colunasAntesDoCorteEm: definidos! !

!ImperiumConsulta methodsFor: 'texto'!
passos
	"Lista dos passos, em português, na ordem em que rodam."
	| r |
	r := OrderedCollection new.
	r add: fonte explicar.
	condicoes notEmpty ifTrue: [r add: 'filtro: ' , (ImperiumLinguagem juntar: (condicoes collect: [:c | c explicar]) com: ' e ')].
	agregacao notNil ifTrue: [
		r add: (agregacao = #conte ifTrue: ['conta as linhas'] ifFalse: [(agregacao = #some ifTrue: ['soma '] ifFalse: ['média de ']) , campoAgregado]) ,
			(grupos isEmpty ifTrue: [''] ifFalse: [' por ' , (ImperiumLinguagem juntar: grupos com: ' e ')]) , ' (coluna ' , self nomeDaConta , ')'].
	ordem notNil ifTrue: [r add: 'ordem: ' , ordem , (descendo ifTrue: [' decrescente'] ifFalse: [' crescente'])].
	limite notNil ifTrue: [r add: 'primeiros ' , limite printString].
	colunas notNil ifTrue: [r add: 'colunas ' , (ImperiumLinguagem juntar: colunas com: ' ')].
	^ r! !

!ImperiumConsulta methodsFor: 'texto'!
explicarCurto
	fonte ehBanco ifTrue: [ | ps | ps := OrderedCollection new. ^ 'banco: ' , (self sqlEm: nil params: ps explicando: true colunaUnica: nil)].
	^ ImperiumLinguagem juntar: self passos com: ' -> '! !

!ImperiumConsulta methodsFor: 'texto'!
destino
	| r |
	r := OrderedCollection new.
	nome notNil ifTrue: [r add: 'guarda em ' , nome].
	mostrar == true ifTrue: [r add: 'mostra ' , self mostrarN printString , ' linhas'].
	mostrar == false ifTrue: [r add: 'não mostra'].
	^ r! !

!ImperiumConsulta methodsFor: 'texto'!
explicarEm: programa
	"Texto do que vai rodar: SQL com parâmetros (banco) ou passos (demais ilhas). Não executa."
	| partes ps sql |
	partes := OrderedCollection new.
	partes add: 'linha ' , linha printString.
	fonte ehBanco
		ifTrue: [
			ps := OrderedCollection new.
			sql := self sqlEm: programa params: ps explicando: true colunaUnica: nil.
			partes add: ' (banco, só leitura):'; add: (String with: Character lf); add: '  ' , sql.
			ps notEmpty ifTrue: [ | i |
				i := 0.
				partes add: (String with: Character lf); add: '  parâmetros: ';
					add: (ImperiumLinguagem juntar: (ps collect: [:v | i := i + 1. '$' , i printString , ' = ' , (ImperiumLinguagem literal: v)]) com: '; ')].
			partes add: (String with: Character lf); add: '  limite de linhas trazidas: ' , (limite ifNil: [ImperiumLinguagem limiteDoBanco]) printString]
		ifFalse: [
			partes add: ':'.
			ps := 0.
			self passos do: [:p | ps := ps + 1. partes add: (String with: Character lf); add: '  ' , ps printString , '. ' , p]].
	self destino notEmpty ifTrue: [partes add: (String with: Character lf); add: '  -> ' , (ImperiumLinguagem juntar: self destino com: '; ')].
	^ ImperiumLinguagem juntar: partes! !

!ImperiumConsulta methodsFor: 'banco'!
expressaoDaConta
	agregacao = #conte ifTrue: [^ 'count(*) as contagem'].
	agregacao = #some ifTrue: [^ 'sum(' , campoAgregado , ') as soma'].
	^ 'round(avg(' , campoAgregado , ')::numeric, 2) as media'! !

!ImperiumConsulta methodsFor: 'banco'!
sqlEm: programa params: ps explicando: soExplicar colunaUnica: campoDeFora
	"SELECT só de leitura, com $n para cada valor. colunaUnica: frase entre parênteses dentro de outra (uma coluna)."
	| sel s |
	sel := campoDeFora notNil
		ifTrue: [colunas notNil ifTrue: [colunas first] ifFalse: [agregacao notNil ifTrue: [self nomeDaConta] ifFalse: [campoDeFora]]]
		ifFalse: [
			agregacao isNil
				ifTrue: [colunas isNil ifTrue: ['*'] ifFalse: [ImperiumLinguagem juntar: colunas com: ', ']]
				ifFalse: [ImperiumLinguagem juntar: (grupos , {self expressaoDaConta}) com: ', ']].
	(campoDeFora notNil and: [agregacao notNil]) ifTrue: [
		s := 'select ' , sel , ' from (' , (self sqlEm: programa params: ps explicando: soExplicar colunaUnica: nil) , ') as sub'.
		^ s].
	s := 'select ' , sel , ' from ' , fonte tabela.
	condicoes notEmpty ifTrue: [
		s := s , ' where ' , (ImperiumLinguagem juntar: (condicoes collect: [:c | c sqlEm: programa params: ps explicando: soExplicar]) com: ' and ')].
	(agregacao notNil and: [grupos notEmpty]) ifTrue: [s := s , ' group by ' , (ImperiumLinguagem juntar: grupos com: ', ')].
	ordem notNil ifTrue: [s := s , ' order by ' , ordem , (descendo ifTrue: [' desc nulls last'] ifFalse: [''])].
	limite notNil ifTrue: [s := s , ' limit ' , limite printString].
	^ s! !

!ImperiumConsulta methodsFor: 'execucao'!
executarEm: programa
	| t t0 |
	t0 := Time millisecondClockValue.
	t := fonte ehBanco
		ifTrue: [self executaNoBancoEm: programa]
		ifFalse: [self processa: (fonte lerEm: programa consulta: self) em: programa].
	t milissegundos: Time millisecondClockValue - t0.
	t rotulo: (nome ifNil: ['linha ' , linha printString]).
	^ t! !

!ImperiumConsulta methodsFor: 'execucao'!
executaNoBancoEm: programa
	| ps sql r t lim erro |
	ps := OrderedCollection new.
	sql := self sqlEm: programa params: ps explicando: false colunaUnica: nil.
	"Resultado guardado ou usado como conjunto alimenta outro passo: vem inteiro (até 10.000), não só as 200 da tela."
	lim := limite ifNil: [(ehConjunto or: [nome notNil]) ifTrue: [10000] ifFalse: [ImperiumLinguagem limiteDoBanco]].
	erro := Smalltalk at: #ImperiumPgErro ifAbsent: [Error].
	"O tratador roda antes de desfazer a pilha, ainda dentro do mutex da ponte: só guarda a mensagem; a lista de colunas vem depois."
	r := [programa ponte query: sql args: ps asArray limite: lim]
		on: erro do: [:ex | ex return: ex messageText asString].
	r isString ifTrue: [^ self erroDoBanco: r em: programa].
	t := ImperiumTabela colunas: r colunas linhas: r linhas.
	t total: (r total ifNil: [r size]); origem: 'banco'.
	"Corte sem total conhecido vira aviso; com total, o cabeçalho já diz '(de N)' (menos texto)."
	(limite isNil and: [r truncado == true and: [r total isNil]]) ifTrue: [
		t aviso: 'o banco tinha mais de ' , r size printString , ' linhas; só ' , r size printString , ' entraram'].
	^ t! !

!ImperiumConsulta methodsFor: 'execucao'!
erroDoBanco: msg em: programa
	"Erro do banco em português, com a linha; coluna ou tabela inexistente traz a lista do que existe."
	| lista partes |
	lista := nil.
	partes := fonte tabela subStrings: '.'.
	[(msg includesSubString: '42703') ifTrue: [
		lista := (programa ponte query: 'select column_name::text from information_schema.columns where table_schema = $1 and table_name = $2 order by ordinal_position'
			args: (partes size = 2 ifTrue: [{partes first. partes last}] ifFalse: [{'public'. partes first}]) limite: 100) coluna: 1].
	 (msg includesSubString: '42P01') ifTrue: [
		lista := (programa ponte query: 'select table_schema || ''.'' || table_name from information_schema.tables where table_schema = $1 order by 1'
			args: {partes size = 2 ifTrue: [partes first] ifFalse: ['public']} limite: 60) coluna: 1]]
		on: Error do: [:e | lista := nil].
	^ ImperiumErroLinguagem linha: linha palavra: nil motivo: 'o banco respondeu: ' , msg aceitos: lista! !

!ImperiumConsulta methodsFor: 'execucao'!
indice: c em: cols
	| i |
	i := ImperiumLinguagem indiceDaColuna: c em: cols.
	i = 0 ifTrue: [^ ImperiumErroLinguagem linha: linha palavra: c motivo: 'essa coluna não existe aqui' aceitos: cols].
	^ i! !

!ImperiumConsulta methodsFor: 'execucao'!
processa: t em: programa
	"Passos nas ilhas fora do banco: filtro (blocos), conta, ordem, limite, colunas."
	| cols ls blocos r i total ix |
	cols := t colunas.
	blocos := condicoes collect: [:c | c blocoPara: cols em: programa consulta: self].
	ls := blocos isEmpty ifTrue: [t linhas] ifFalse: [t linhas select: [:l | blocos allSatisfy: [:b | b value: l]]].
	agregacao notNil ifTrue: [r := self agrega: ls colunas: cols. cols := r first. ls := r last].
	ordem notNil ifTrue: [
		i := self indice: ordem em: cols.
		ls := (ls asSortedCollection: [:a :b |
			descendo
				ifTrue: [(b at: i) isNil or: [(a at: i) notNil and: [ImperiumLinguagem valor: (b at: i) antesDe: (a at: i)]]]
				ifFalse: [ImperiumLinguagem valor: (a at: i) antesDe: (b at: i)]]) asArray].
	total := ls size.
	limite notNil ifTrue: [ls := ls copyFrom: 1 to: (limite min: ls size)].
	colunas notNil ifTrue: [
		ix := colunas collect: [:c | self indice: c em: cols].
		ls := ls collect: [:l | ix collect: [:k | l at: k]].
		cols := ix collect: [:k | cols at: k]].
	^ (ImperiumTabela colunas: cols linhas: ls) total: total; origem: t origem; aviso: t aviso; yourself! !

!ImperiumConsulta methodsFor: 'execucao'!
agrega: ls colunas: cols
	"Agrupa por texto dos grupos (ordem crescente) e faz a conta."
	| gi ai chaves acc r tab |
	gi := grupos collect: [:g | self indice: g em: cols].
	ai := campoAgregado isNil ifTrue: [nil] ifFalse: [self indice: campoAgregado em: cols].
	tab := String with: Character tab.
	chaves := OrderedCollection new.
	acc := Dictionary new.
	ls do: [:l | | k e n |
		k := ImperiumLinguagem juntar: (gi collect: [:i | ImperiumLinguagem texto: (l at: i)]) com: tab.
		e := acc at: k ifAbsent: [chaves add: k. acc at: k put: {gi collect: [:i | l at: i]. 0. 0. 0}].
		e at: 2 put: (e at: 2) + 1.
		ai notNil ifTrue: [
			n := ImperiumLinguagem numeroDe: (l at: ai).
			n notNil ifTrue: [e at: 3 put: (e at: 3) + n. e at: 4 put: (e at: 4) + 1]]].
	r := chaves collect: [:k | | e v |
		e := acc at: k.
		v := agregacao = #conte ifTrue: [e at: 2] ifFalse: [
			agregacao = #some ifTrue: [e at: 3] ifFalse: [(e at: 4) = 0 ifTrue: [nil] ifFalse: [(e at: 3) / (e at: 4)]]].
		(e at: 1) , {v}].
	gi notEmpty ifTrue: [r := (r asSortedCollection: [:a :b | ImperiumLinguagem valor: a first antesDe: b first]) asArray].
	^ {(gi collect: [:i | cols at: i]) asArray , {self nomeDaConta}. r asArray}! !


"======================== ImperiumRoteiro ========================"!

!ImperiumRoteiro class methodsFor: 'criacao'!
forma: f texto: t
	^ self new setForma: f texto: t! !

!ImperiumRoteiro methodsFor: 'acesso'!
setForma: f texto: t
	forma := f. texto := t. consultas := OrderedCollection new. definidos := OrderedDictionary new. resultados := Dictionary new! !

!ImperiumRoteiro methodsFor: 'acesso'!
forma
	^ forma! !

!ImperiumRoteiro methodsFor: 'acesso'!
consultas
	^ consultas! !

!ImperiumRoteiro methodsFor: 'acesso'!
definidos
	"nome -> consulta que o guarda (para a compilação conferir nomes e colunas)."
	^ definidos! !

!ImperiumRoteiro methodsFor: 'acesso'!
adiciona: c
	consultas add: c.
	c nome notNil ifTrue: [definidos at: c nome put: c]! !

!ImperiumRoteiro methodsFor: 'acesso'!
ponte
	^ ponte ifNil: [ImperiumLinguagem ponte]! !

!ImperiumRoteiro methodsFor: 'acesso'!
ponte: p
	ponte := p! !

!ImperiumRoteiro methodsFor: 'acesso'!
resultados
	^ resultados! !

!ImperiumRoteiro methodsFor: 'acesso'!
resultadoDe: n linha: l
	^ resultados at: n ifAbsent: [
		ImperiumErroLinguagem linha: l palavra: n motivo: 'esse nome ainda não tem resultado' aceitos: resultados keys asArray]! !

!ImperiumRoteiro methodsFor: 'acesso'!
resposta
	^ resposta! !

!ImperiumRoteiro methodsFor: 'execucao'!
executar
	"Roda tudo, em ordem; guarda os nomes; monta a resposta. Devolve a última tabela."
	| ultimo mostrados nl k |
	resultados := Dictionary new.
	mostrados := OrderedCollection new.
	passos := OrderedCollection new.
	ultimo := nil.
	k := 0.
	consultas do: [:c | | t |
		k := k + 1.
		t := self executa: c passo: k.
		passos add: {c. t}.
		c nome notNil ifTrue: [resultados at: c nome put: t].
		ultimo := t.
		(c mostrar == true or: [c == consultas last and: [c mostrar isNil]]) ifTrue: [mostrados add: {c. t}]].
	nl := String with: Character lf.
	resposta := mostrados isEmpty
		ifTrue: [ultimo isNil ifTrue: ['(nada)'] ifFalse: [ultimo cabecalho]]
		ifFalse: [ImperiumLinguagem juntar: (mostrados collect: [:p | p last texto: p first mostrarN]) com: nl].
	^ ultimo! !

!ImperiumRoteiro methodsFor: 'execucao'!
executa: c passo: k
	"Roda um passo; erro (da linguagem ou de qualquer ilha) sai em uma linha, dizendo o passo e o porquê."
	^ [[c executarEm: self]
		on: ImperiumErroLinguagem do: [:e | e passo: k de: consultas size. e pass]]
		on: Error do: [:e |
			(e isKindOf: ImperiumErroLinguagem)
				ifTrue: [e pass]
				ifFalse: [ | novo |
					novo := ImperiumErroLinguagem new
						setLinha: c linha palavra: nil motivo: 'falhou: ' , e class name , ': ' , (e messageText ifNil: [e description]) asString aceitos: nil.
					novo passo: k de: consultas size.
					novo signal]]! !

!ImperiumRoteiro methodsFor: 'texto'!
resumo
	"Uma linha por passo, depois de executar: nome ou linha, linhas e milissegundos (para conferir o encadeamento sem despejar os dados)."
	passos isNil ifTrue: [^ '(não executado)'].
	^ ImperiumLinguagem juntar: (passos collect: [:p | (p last rotulo ifNil: ['?']) , ' ' , p last size printString , ' linhas, ' , (p last milissegundos ifNil: [0]) printString , ' ms']) com: '; '! !

!ImperiumRoteiro methodsFor: 'execucao'!
rodar
	self executar.
	^ resposta! !

!ImperiumRoteiro methodsFor: 'texto'!
explicar
	consultas isEmpty ifTrue: [^ '(nada a fazer)'].
	^ ImperiumLinguagem juntar: (consultas collect: [:c | c explicarEm: self]) com: (String with: Character lf)! !

!ImperiumRoteiro methodsFor: 'texto'!
printOn: aStream
	aStream nextPutAll: 'Roteiro (';nextPutAll: forma; nextPutAll: ', '; print: consultas size; nextPutAll: (consultas size = 1 ifTrue: [' passo)'] ifFalse: [' passos)'])! !


"======================== ImperiumAnalisador: gramática comum ========================"!

!ImperiumAnalisador class methodsFor: 'criacao'!
para: umPrograma
	^ self new setPrograma: umPrograma! !

!ImperiumAnalisador class methodsFor: 'listas'!
inicios
	^ #('do banco, tabela <esquema.tabela>') , ImperiumLinguagem exemplosDeFontes ,
		#('rode "..." [em "pasta"]' 'rode no powershell|python|cmd|bash "..."' 'de <nome guardado>' 'mostre <nome guardado>')! !

!ImperiumAnalisador class methodsFor: 'listas'!
operadores
	^ #('=' '<>' '>' '<' '>=' '<=' 'contém' 'não contém' 'começa com' 'termina com' 'está em' 'não está em')! !

!ImperiumAnalisador class methodsFor: 'listas'!
valores
	^ #('número' '"texto"' 'aaaa-mm-dd' 'verdadeiro' 'falso' 'nulo')! !

!ImperiumAnalisador class methodsFor: 'listas'!
reservadas
	^ #('e' 'verdadeiro' 'falso' 'sim' 'nao' 'nulo' 'por' 'em')! !

!ImperiumAnalisador methodsFor: 'acesso'!
setPrograma: p
	programa := p! !

!ImperiumAnalisador methodsFor: 'acesso'!
leitor
	^ leitor! !

!ImperiumAnalisador methodsFor: 'acesso'!
leitor: l
	leitor := l! !

!ImperiumAnalisador methodsFor: 'acesso'!
linha: n texto: s
	leitor := ImperiumLeitor linha: n texto: s! !

!ImperiumAnalisador methodsFor: 'pecas'!
texto
	leitor tipo = #texto ifFalse: [^ leitor falha: #('"texto entre aspas"')].
	^ leitor avanca! !

!ImperiumAnalisador methodsFor: 'pecas'!
inteiro
	(leitor tipo = #numero and: [leitor valor isInteger and: [leitor valor > 0]]) ifFalse: [^ leitor falha: #('número inteiro maior que zero')].
	^ leitor avanca! !

!ImperiumAnalisador methodsFor: 'pecas'!
campo
	"Nome de coluna: letras, dígitos e _ (fora do banco também R$, %medido, nº); com espaço ou outro símbolo, entre colchetes: [Valor (R$)].
	 O banco aceita só letras, dígitos e _ (finaliza: confere)."
	| s |
	leitor tipo = #palavra ifFalse: [^ leitor falha: #('<coluna>' '[nome da coluna]')].
	s := leitor valor.
	(leitor original beginsWith: '[') ifTrue: [leitor avanca. ^ s].
	(((ImperiumLinguagem identificadorValido: s) or: [ImperiumLinguagem nomeComSimbolo: s]) and: [(self class reservadas includes: leitor norma) not])
		ifFalse: [^ leitor falha: #('<coluna> (letras, dígitos e _)' '[nome da coluna]') motivo: 'não serve como nome de coluna'].
	leitor avanca.
	^ s! !

!ImperiumAnalisador methodsFor: 'pecas'!
campos
	"Um ou mais campos separados por e (ou vírgula, na ficha)."
	| r |
	r := OrderedCollection with: self campo.
	[(leitor aceita: 'e') or: [leitor tipo = #virgula and: [programa forma = #ficha and: [leitor avanca. true]]]]
		whileTrue: [r add: self campo].
	^ r asArray! !

!ImperiumAnalisador methodsFor: 'pecas'!
camposAteVirgula
	"colunas a b c: palavras até a vírgula ou o fim (na ficha, vírgula também separa)."
	| r |
	r := OrderedCollection with: self campo.
	[leitor fim or: [leitor tipo = #fecha or: [leitor tipo = #virgula and: [programa forma ~= #ficha]]]] whileFalse: [
		leitor tipo = #virgula ifTrue: [leitor avanca].
		leitor aceita: 'e'.
		r add: self campo].
	^ r asArray! !

!ImperiumAnalisador methodsFor: 'pecas'!
nomeDeTabela
	| s ps |
	leitor tipo = #palavra ifFalse: [^ leitor falha: #('<esquema.tabela>')].
	s := leitor valor.
	ps := s subStrings: '.'.
	((ps size between: 1 and: 2) and: [(s occurrencesOf: $.) = (ps size - 1) and: [ps allSatisfy: [:p | ImperiumLinguagem identificadorValido: p]]])
		ifFalse: [^ leitor falha: #('<esquema.tabela>') motivo: 'nome de tabela inválido'].
	leitor avanca.
	^ s! !

!ImperiumAnalisador methodsFor: 'pecas'!
nomeNovo
	| s |
	leitor tipo = #palavra ifFalse: [^ leitor falha: #('<nome>')].
	s := leitor valor.
	((ImperiumLinguagem identificadorValido: s) and: [(self class reservadas includes: leitor norma) not])
		ifFalse: [^ leitor falha: #('<nome> (letras, dígitos e _)') motivo: 'não serve como nome'].
	(programa definidos includesKey: s) ifTrue: [^ leitor falha: #() motivo: 'esse nome já foi usado; escolha outro'].
	(ImperiumLinguagem fonteRegistrada: leitor norma) notNil ifTrue: [^ leitor falha: #() motivo: 'esse nome é de uma fonte cadastrada; escolha outro'].
	leitor avanca.
	^ s! !

!ImperiumAnalisador methodsFor: 'pecas'!
nomeConhecido
	| s |
	leitor tipo = #palavra ifFalse: [^ leitor falha: self nomesOuAviso].
	s := leitor valor.
	(programa definidos includesKey: s) ifFalse: [^ leitor falha: self nomesOuAviso motivo: 'não conheço esse nome'].
	leitor avanca.
	^ s! !

!ImperiumAnalisador methodsFor: 'pecas'!
nomesOuAviso
	^ programa definidos isEmpty
		ifTrue: [#('(nenhum nome guardado antes; use guarde como <nome>)')]
		ifFalse: [programa definidos keys asArray]! !

!ImperiumAnalisador methodsFor: 'pecas'!
palavraEntre: lista
	"Consome uma das palavras (sem acento) e devolve como símbolo."
	lista do: [:p | (leitor aceita: (ImperiumLinguagem norma: p)) ifTrue: [^ (ImperiumLinguagem norma: p) asSymbol]].
	^ leitor falha: lista! !

!ImperiumAnalisador methodsFor: 'pecas'!
valor
	| t |
	t := leitor tipo.
	(#(#numero #texto #data) includes: t) ifTrue: [^ leitor avanca].
	t = #palavra ifTrue: [
		(#('verdadeiro' 'sim') includes: leitor norma) ifTrue: [leitor avanca. ^ true].
		(#('falso' 'nao') includes: leitor norma) ifTrue: [leitor avanca. ^ false].
		leitor norma = 'nulo' ifTrue: [leitor avanca. ^ nil].
		(self class reservadas includes: leitor norma) ifFalse: [^ leitor avanca]].
	^ leitor falha: self class valores! !

!ImperiumAnalisador methodsFor: 'pecas'!
comandoEm: linguagem
	| cmd dir |
	cmd := self texto.
	dir := (leitor aceita: 'em') ifTrue: [self texto] ifFalse: [nil].
	^ ImperiumFonteComando linguagem: linguagem comando: cmd diretorio: dir! !

!ImperiumAnalisador methodsFor: 'pecas'!
padroesPara: c
	"arquivos *.st [*.md ...] [com subpastas]"
	| ps |
	c fonte ehPasta ifFalse: [^ leitor falha: #() motivo: 'arquivos só cabe depois de da pasta'].
	ps := OrderedCollection new.
	[leitor tipo = #palavra and: [(leitor eh: 'com') not]] whileTrue: [ps add: leitor avanca].
	leitor tipo = #texto ifTrue: [ps add: leitor avanca].
	ps isEmpty ifTrue: [^ leitor falha: #('*.ext (padrão de nome)')].
	c fonte padroes: ps asArray.
	(leitor aceita: 'com') ifTrue: [leitor espera: 'subpastas' aceitos: #('subpastas'). c fonte subpastas: true]! !

!ImperiumAnalisador methodsFor: 'condicoes'!
condicoesPara: c
	c adicionaCondicao: self condicao.
	[leitor aceita: 'e'] whileTrue: [c adicionaCondicao: self condicao]! !

!ImperiumAnalisador methodsFor: 'condicoes'!
condicao
	| campo op neg |
	campo := self campo.
	leitor tipo = #op ifTrue: [op := leitor avanca. ^ ImperiumCondicao campo: campo operador: op valor: self valor].
	(leitor aceita: 'contem') ifTrue: [^ ImperiumCondicao campo: campo operador: #contem valor: self texto].
	(leitor aceita: 'comeca') ifTrue: [leitor espera: 'com' aceitos: #('com'). ^ ImperiumCondicao campo: campo operador: #comeca valor: self texto].
	(leitor aceita: 'termina') ifTrue: [leitor espera: 'com' aceitos: #('com'). ^ ImperiumCondicao campo: campo operador: #termina valor: self texto].
	neg := leitor aceita: 'nao'.
	(neg and: [leitor aceita: 'contem']) ifTrue: [^ ImperiumCondicao campo: campo operador: #naoContem valor: self texto].
	(leitor aceita: 'esta') ifTrue: [leitor espera: 'em' aceitos: #('em'). ^ self conjuntoPara: campo negado: neg].
	^ leitor falha: (neg ifTrue: [#('está em' 'contém')] ifFalse: [self class operadores])! !

!ImperiumAnalisador methodsFor: 'condicoes'!
conjuntoPara: campo negado: neg
	"está em <nome>[.coluna] ou está em (outra frase)."
	| sub s k nome col |
	leitor tipo = #abre ifTrue: [
		leitor avanca.
		sub := self consultaDaFraseAninhada: true.
		leitor tipo = #fecha ifFalse: [^ leitor falha: #(')' ', (vírgula) e outra cláusula')].
		leitor avanca.
		sub ehConjunto: true.
		^ ImperiumCondicao campo: campo emSub: sub negado: neg].
	leitor tipo = #palavra ifFalse: [^ leitor falha: (self nomesOuAviso , #('(outra frase entre parênteses)'))].
	s := leitor valor.
	(programa definidos includesKey: s)
		ifTrue: [nome := s. col := nil]
		ifFalse: [
			k := s findLast: [:ch | ch = $.].
			(k > 1 and: [programa definidos includesKey: (s copyFrom: 1 to: k - 1)])
				ifFalse: [^ leitor falha: (self nomesOuAviso , #('(outra frase entre parênteses)')) motivo: 'não conheço esse nome'].
			nome := s copyFrom: 1 to: k - 1.
			col := s copyFrom: k + 1 to: s size].
	leitor avanca.
	^ ImperiumCondicao campo: campo emNome: nome coluna: col negado: neg! !

!ImperiumAnalisador methodsFor: 'frase'!
consultaDaFraseAninhada: aninhada
	| c |
	c := ImperiumConsulta linha: leitor linha.
	self fonteDaFrasePara: c.
	[leitor fim or: [aninhada and: [leitor tipo = #fecha]]] whileFalse: [
		leitor tipo = #virgula ifFalse: [^ leitor falha: #(', (vírgula) e outra cláusula' 'fim da linha')].
		leitor avanca.
		self clausulaPara: c aninhada: aninhada].
	self finaliza: c.
	^ c! !

!ImperiumAnalisador methodsFor: 'frase'!
fonteDaFrasePara: c
	"do|da|de <fonte cadastrada> ... vem primeiro (pasta, arquivo e o que outros pacotes cadastrarem)."
	| fab |
	((#('do' 'da' 'de' 'dos' 'das') includes: leitor norma) and: [(fab := ImperiumLinguagem fonteRegistrada: (leitor normaAdiante: 1)) notNil])
		ifTrue: [leitor avanca; avanca. ^ c fonte: (fab fonteDe: self)].
	(leitor aceita: 'do') ifTrue: [
		(leitor aceita: 'banco') ifTrue: [
			leitor tipo = #virgula ifTrue: [leitor avanca].
			leitor espera: 'tabela' aceitos: #('tabela <esquema.tabela>').
			^ c fonte: (ImperiumFonteBanco tabela: self nomeDeTabela)].
		^ leitor falha: self class inicios].
	((leitor eh: 'da') or: [(leitor eh: 'dos') or: [leitor eh: 'das']]) ifTrue: [leitor avanca. ^ leitor falha: self class inicios].
	(leitor aceita: 'rode') ifTrue: [
		(leitor aceita: 'no') ifTrue: [^ c fonte: (self comandoEm: (self palavraEntre: #('powershell' 'python' 'cmd' 'bash')))].
		^ c fonte: (self comandoEm: #programa)].
	(leitor aceita: 'de') ifTrue: [^ c fonte: (ImperiumFonteNome nome: self nomeConhecido)].
	(leitor aceita: 'mostre') ifTrue: [c fonte: (ImperiumFonteNome nome: self nomeConhecido). c mostrar: true. ^ c].
	^ leitor falha: self class inicios! !

!ImperiumAnalisador methodsFor: 'frase'!
clausulasPara: c
	| r |
	r := OrderedCollection withAll: #('onde' 'some <coluna>' 'conte' 'média de <coluna>' 'ordenado por <coluna>' 'os N maiores' 'os N menores' 'os primeiros N' 'colunas <a b c>' 'guarde como <nome>' 'mostre [N]').
	c fonte temLinhas ifTrue: [r addFirst: 'linhas contendo "..."'].
	c fonte ehPasta ifTrue: [r addFirst: 'arquivos *.ext [com subpastas]'].
	^ r asArray! !

!ImperiumAnalisador methodsFor: 'frase'!
clausulaPara: c aninhada: aninhada
	| n w |
	(leitor aceita: 'onde') ifTrue: [^ self condicoesPara: c].
	(leitor eh: 'arquivos') ifTrue: [leitor avanca. ^ self padroesPara: c].
	(leitor eh: 'linhas') ifTrue: [
		c fonte temLinhas ifFalse: [^ leitor falha: #('onde <coluna> contém "..."') motivo: 'linhas contendo só cabe em arquivo de texto e comando'].
		leitor avanca.
		(leitor aceita: 'contendo') ifTrue: [^ c adicionaCondicao: (ImperiumCondicao campo: 'linha' operador: #contem valor: self texto)].
		(leitor aceita: 'sem') ifTrue: [^ c adicionaCondicao: (ImperiumCondicao campo: 'linha' operador: #naoContem valor: self texto)].
		^ leitor falha: #('contendo "..."' 'sem "..."')].
	(leitor eh: 'conte') ifTrue: [self contaNova: c. leitor avanca. c agrega: #conte campo: nil. ^ self porPara: c].
	(leitor eh: 'some') ifTrue: [self contaNova: c. leitor avanca. c agrega: #some campo: self campo. ^ self porPara: c].
	(leitor eh: 'media') ifTrue: [self contaNova: c. leitor avanca. leitor aceita: 'de'. c agrega: #media campo: self campo. ^ self porPara: c].
	(leitor aceita: 'ordenado') ifTrue: [
		leitor espera: 'por' aceitos: #('por <coluna>').
		n := self campo.
		w := (leitor aceita: 'decrescente') or: [(leitor aceita: 'crescente') and: [false]].
		^ c ordem: n descendo: w].
	(leitor aceita: 'os') ifTrue: [
		(leitor aceita: 'primeiros') ifTrue: [^ c limite: self inteiro].
		leitor tipo = #numero ifFalse: [^ leitor falha: #('os N maiores' 'os N menores' 'os primeiros N')].
		n := self inteiro.
		w := self palavraEntre: #('maiores' 'menores').
		c limite: n.
		(leitor aceita: 'por')
			ifTrue: [^ c ordem: self campo descendo: w = #maiores]
			ifFalse: [c ordem: #padrao descendo: w = #maiores. ^ c palavraOrdem: w]].
	(leitor aceita: 'colunas') ifTrue: [^ c colunas: self camposAteVirgula].
	(leitor eh: 'guarde') ifTrue: [
		aninhada ifTrue: [^ leitor falha: #() motivo: 'frase entre parênteses não guarda nome'].
		leitor avanca.
		leitor espera: 'como' aceitos: #('como <nome>').
		^ c nome: self nomeNovo].
	(leitor aceita: 'mostre') ifTrue: [
		c mostrar: true.
		leitor tipo = #numero ifTrue: [c mostrarN: self inteiro].
		^ c].
	^ leitor falha: (self clausulasPara: c)! !

!ImperiumAnalisador methodsFor: 'frase'!
contaNova: c
	c agregacao notNil ifTrue: [^ leitor falha: #() motivo: 'só uma conta (conte, some ou média) por frase; guarde e faça outra frase']! !

!ImperiumAnalisador methodsFor: 'frase'!
porPara: c
	(leitor aceita: 'por') ifTrue: [c grupos: self campos]! !

!ImperiumAnalisador methodsFor: 'validacao'!
erroNa: c palavra: p motivo: m aceitos: lista
	^ ImperiumErroLinguagem linha: c linha palavra: p motivo: m aceitos: lista! !

!ImperiumAnalisador methodsFor: 'validacao'!
finaliza: c
	"Confere colunas sabidas na compilação e resolve 'os N maiores' sem 'por'."
	| entrada meio tem nomes |
	c fonte isNil ifTrue: [^ self erroNa: c palavra: nil motivo: 'falta a fonte' aceitos: self class inicios].
	"No banco o nome vai ao SQL como está: só letras, dígitos e _ (sem colchete nem símbolo), e o casamento é exato.
	 Nas outras fontes, o nome casa sem caixa, acento nem símbolo (ImperiumLinguagem indiceDaColuna:em:)."
	c fonte ehBanco ifTrue: [
		nomes := OrderedCollection new.
		c condicoes do: [:k | k campo notNil ifTrue: [nomes add: k campo]].
		nomes addAll: c grupos.
		c campoAgregado notNil ifTrue: [nomes add: c campoAgregado].
		c ordem isString ifTrue: [nomes add: c ordem].
		c colunas notNil ifTrue: [nomes addAll: c colunas].
		nomes do: [:n | (ImperiumLinguagem identificadorValido: n) ifFalse: [
			self erroNa: c palavra: n motivo: 'no banco, nome de coluna é só letras, dígitos e _' aceitos: nil]]].
	tem := [:n :lista | c fonte ehBanco
		ifTrue: [lista includes: n]
		ifFalse: [(ImperiumLinguagem indiceDaColuna: n em: lista) > 0]].
	entrada := c colunasDeEntradaEm: programa definidos.
	entrada notNil ifTrue: [
		c condicoes do: [:k | (tem value: k campo value: entrada) ifFalse: [self erroNa: c palavra: k campo motivo: 'essa coluna não existe aqui' aceitos: entrada]].
		(c campoAgregado notNil and: [(tem value: c campoAgregado value: entrada) not]) ifTrue: [
			self erroNa: c palavra: c campoAgregado motivo: 'essa coluna não existe aqui' aceitos: entrada].
		c grupos do: [:g | (tem value: g value: entrada) ifFalse: [self erroNa: c palavra: g motivo: 'essa coluna não existe aqui' aceitos: entrada]]].
	(c agregacao notNil and: [c colunas notNil]) ifTrue: [
		self erroNa: c palavra: 'colunas' motivo: 'não combina com conte, some ou média; o resultado já traz só' aceitos: c grupos , {c nomeDaConta}].
	meio := c colunasAntesDoCorteEm: programa definidos.
	c ordem = #padrao ifTrue: [
		c agregacao notNil
			ifTrue: [c ordem: c nomeDaConta descendo: c palavraOrdem = #maiores]
			ifFalse: [
				(meio notNil and: [meio includes: 'tamanho'])
					ifTrue: [c ordem: 'tamanho' descendo: c palavraOrdem = #maiores]
					ifFalse: [self erroNa: c palavra: c palavraOrdem asString motivo: 'diga por qual coluna (os N ' , c palavraOrdem , ' por <coluna>)'
						aceitos: (meio ifNil: [#('por <coluna>')])]]].
	meio notNil ifTrue: [
		(c ordem notNil and: [(tem value: c ordem value: meio) not]) ifTrue: [self erroNa: c palavra: c ordem motivo: 'essa coluna não existe aqui' aceitos: meio].
		c colunas notNil ifTrue: [c colunas do: [:k | (tem value: k value: meio) ifFalse: [self erroNa: c palavra: k motivo: 'essa coluna não existe aqui' aceitos: meio]]]].
	(c agregacao notNil and: [c ordem notNil and: [c fonte ehBanco and: [((c grupos , {c nomeDaConta}) includes: c ordem) not]]]) ifTrue: [
		self erroNa: c palavra: c ordem motivo: 'depois da conta, a ordem é por uma destas' aceitos: c grupos , {c nomeDaConta}]! !


"======================== ImperiumFrase ========================"!

!ImperiumFrase class methodsFor: 'entrada'!
compilar: texto
	"Uma frase por linha; linha vazia ou começada por # é ignorada. Devolve um ImperiumRoteiro (não executa)."
	| prog an n |
	prog := ImperiumRoteiro forma: #frase texto: texto.
	an := ImperiumAnalisador para: prog.
	n := 0.
	texto lines do: [:l | | s c |
		n := n + 1.
		s := l withBlanksTrimmed.
		(s isEmpty or: [s first = $#]) ifFalse: [
			c := [an linha: n texto: s. an consultaDaFraseAninhada: false]
				on: ImperiumErroLinguagem do: [:e | e passo: prog consultas size + 1 de: nil. e pass].
			prog adiciona: c]].
	^ prog! !

!ImperiumFrase class methodsFor: 'entrada'!
rodar: texto
	^ [(self compilar: texto) rodar] on: ImperiumErroLinguagem do: [:e | e return: 'ERRO ' , e messageText]! !

!ImperiumFrase class methodsFor: 'entrada'!
explicar: texto
	^ [(self compilar: texto) explicar] on: ImperiumErroLinguagem do: [:e | e return: 'ERRO ' , e messageText]! !


"======================== ImperiumFicha ========================"!

!ImperiumFicha class methodsFor: 'listas'!
chaves
	^ #('ficha' 'fonte' 'arquivos' 'onde' 'contendo' 'contar' 'somar' 'media' 'agrupar' 'ordem' 'limite' 'maiores' 'menores' 'colunas' 'mostrar' 'guardar')! !

!ImperiumFicha class methodsFor: 'listas'!
chavesParaErro
	^ #('ficha' 'fonte' 'arquivos' 'onde' 'contendo' 'contar' 'somar' 'média' 'agrupar' 'ordem' 'limite' 'maiores' 'menores' 'colunas' 'mostrar' 'guardar')! !

!ImperiumFicha class methodsFor: 'listas'!
fontes
	^ #('banco <esquema.tabela>') ,
		(ImperiumLinguagem fontes keys asSortedCollection asArray collect: [:k | k , ' "..."']) ,
		#('comando "..." [em "pasta"]' 'powershell|python|cmd|bash "..."' '<nome de outra ficha>')! !

!ImperiumFicha class methodsFor: 'entrada'!
compilar: texto
	"Fichas de linhas chave: valor. Linha vazia ou ficha: <nome> começa ficha nova. # = comentário."
	| prog an atual usadas n |
	prog := ImperiumRoteiro forma: #ficha texto: texto.
	an := ImperiumAnalisador para: prog.
	atual := nil. usadas := Set new.
	n := 0.
	[texto lines do: [:l | | s k chave valor |
		n := n + 1.
		s := l withBlanksTrimmed.
		s isEmpty
			ifTrue: [atual notNil ifTrue: [self fecha: atual em: prog com: an. atual := nil]]
			ifFalse: [
				s first = $# ifFalse: [
					k := s indexOf: $:.
					k = 0 ifTrue: [
						^ ImperiumErroLinguagem linha: n palavra: ((s subStrings: ' ') first) motivo: 'falta o dois-pontos (chave: valor)' aceitos: self chavesParaErro].
					chave := ImperiumLinguagem norma: (s copyFrom: 1 to: k - 1) withBlanksTrimmed.
					valor := (s copyFrom: k + 1 to: s size) withBlanksTrimmed.
					(self chaves includes: chave) ifFalse: [
						^ ImperiumErroLinguagem linha: n palavra: (s copyFrom: 1 to: k - 1) withBlanksTrimmed aceitos: self chavesParaErro].
					chave = 'ficha'
						ifTrue: [
							atual notNil ifTrue: [self fecha: atual em: prog com: an].
							atual := ImperiumConsulta linha: n. usadas := Set new.
							an linha: n texto: valor.
							atual nome: an nomeNovo.
							self fimDe: an]
						ifFalse: [
							atual isNil ifTrue: [atual := ImperiumConsulta linha: n. usadas := Set new].
							(usadas includes: chave) ifTrue: [
								^ ImperiumErroLinguagem linha: n palavra: chave motivo: 'chave repetida nesta ficha' aceitos: nil].
							usadas add: chave.
							an linha: n texto: valor.
							self aplica: chave em: atual com: an linha: n.
							self fimDe: an]]]].
	atual notNil ifTrue: [self fecha: atual em: prog com: an]]
		on: ImperiumErroLinguagem do: [:e | e passo: prog consultas size + 1 de: nil. e pass].
	^ prog! !

!ImperiumFicha class methodsFor: 'entrada'!
fimDe: an
	an leitor fim ifFalse: [an leitor falha: #('fim da linha')]! !

!ImperiumFicha class methodsFor: 'entrada'!
fecha: c em: prog com: an
	an finaliza: c.
	prog adiciona: c! !

!ImperiumFicha class methodsFor: 'entrada'!
aplica: chave em: c com: an linha: n
	| L w |
	L := an leitor.
	chave = 'fonte' ifTrue: [^ self fonte: c com: an].
	(c fonte isNil and: [(#('fonte' 'mostrar' 'guardar') includes: chave) not]) ifTrue: [
		^ ImperiumErroLinguagem linha: n palavra: chave motivo: 'a fonte vem antes' aceitos: #('fonte: ...')].
	chave = 'arquivos' ifTrue: [^ an padroesPara: c].
	chave = 'onde' ifTrue: [^ an condicoesPara: c].
	chave = 'contendo' ifTrue: [
		c fonte temLinhas ifFalse: [^ L falha: #('onde: <coluna> contém "..."') motivo: 'contendo só cabe em arquivo de texto e comando'].
		^ c adicionaCondicao: (ImperiumCondicao campo: 'linha' operador: #contem valor: an texto)].
	(#('contar' 'somar' 'media') includes: chave) ifTrue: [
		c agregacao notNil ifTrue: [^ ImperiumErroLinguagem linha: n palavra: chave motivo: 'só uma conta (contar, somar ou média) por ficha' aceitos: nil].
		chave = 'contar' ifTrue: [
			(L aceita: 'sim') ifFalse: [L aceita: 'linhas'].
			^ c agrega: #conte campo: nil].
		^ c agrega: (chave = 'somar' ifTrue: [#some] ifFalse: [#media]) campo: an campo].
	chave = 'agrupar' ifTrue: [L aceita: 'por'. ^ c grupos: an campos].
	chave = 'ordem' ifTrue: [
		w := an campo.
		^ c ordem: w descendo: ((L aceita: 'decrescente') or: [(L aceita: 'crescente') and: [false]])].
	chave = 'limite' ifTrue: [^ c limite: an inteiro].
	(#('maiores' 'menores') includes: chave) ifTrue: [
		c limite: an inteiro.
		(L aceita: 'por')
			ifTrue: [^ c ordem: an campo descendo: chave = 'maiores']
			ifFalse: [c ordem: #padrao descendo: chave = 'maiores'. ^ c palavraOrdem: chave asSymbol]].
	chave = 'colunas' ifTrue: [^ c colunas: an camposAteVirgula].
	chave = 'mostrar' ifTrue: [
		L tipo = #numero ifTrue: [c mostrar: true. ^ c mostrarN: an inteiro].
		(L aceita: 'sim') ifTrue: [^ c mostrar: true].
		(L aceita: 'nao') ifTrue: [^ c mostrar: false].
		^ L falha: #('sim' 'não' 'N (quantas linhas)')].
	chave = 'guardar' ifTrue: [^ c nome: an nomeNovo].
	^ ImperiumErroLinguagem linha: n palavra: chave aceitos: self chavesParaErro! !

!ImperiumFicha class methodsFor: 'entrada'!
fonte: c com: an
	| L |
	L := an leitor.
	(L aceita: 'banco') ifTrue: [L aceita: 'tabela'. ^ c fonte: (ImperiumFonteBanco tabela: an nomeDeTabela)].
	(L aceita: 'comando') ifTrue: [^ c fonte: (an comandoEm: #programa)].
	(L tipo = #palavra and: [(ImperiumLinguagem fonteRegistrada: L norma) notNil]) ifTrue: [ | fab |
		fab := ImperiumLinguagem fonteRegistrada: L norma.
		L avanca.
		^ c fonte: (fab fonteDe: an)].
	#('powershell' 'python' 'cmd' 'bash') do: [:p | (L aceita: p) ifTrue: [^ c fonte: (an comandoEm: p asSymbol)]].
	(L tipo = #palavra and: [an programaDefine: L valor]) ifTrue: [^ c fonte: (ImperiumFonteNome nome: an nomeConhecido)].
	^ L falha: self fontes! !

!ImperiumFicha class methodsFor: 'entrada'!
rodar: texto
	^ [(self compilar: texto) rodar] on: ImperiumErroLinguagem do: [:e | e return: 'ERRO ' , e messageText]! !

!ImperiumFicha class methodsFor: 'entrada'!
explicar: texto
	^ [(self compilar: texto) explicar] on: ImperiumErroLinguagem do: [:e | e return: 'ERRO ' , e messageText]! !

!ImperiumAnalisador methodsFor: 'acesso'!
programaDefine: s
	^ programa definidos includesKey: s! !
