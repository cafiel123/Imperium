"Gera a referência das bibliotecas em C# que as famílias expõem ao código do projeto. 27/12/2026.
 Para cada biblioteca, extrai as funções públicas (declaração no começo da linha, nome sem _ na frente) com o comentário de cima e
 grava mcp\cartoes\api\api_<família>_<biblioteca>.txt. Na montagem o carrega.st põe os arquivos na imagem; quem consulta usa imperium_ajuda('api revit csharp').
 Uso, sempre que um .csx mudar e antes de remontar (serve qualquer imagem do Imperium; nada fica nela):
   bash 'G:/Meu Drive/Imperium/servidor/imperium.sh' -bruto -max 0 -f 'G:/Meu Drive/Imperium/mcp/gera_api_csharp.st'
 .csx novo numa dessas pastas entra sozinho; família nova com C# = uma linha juntaPasta.
 Arquivo .cs: só os membros públicos da classe Ctx (o que o RevitBridge dá pronto a todo script).
 O RevitBridge (Live.cs e a lib dele) é lido da pasta revit_bridge das pastas de IMPERIUM_SCRIPTS; sem a variável, só entram as bibliotecas da engenharia\revit\lib."
| ponte lista juntaPasta saida lf relato relativo palavrasFora funcao limpa |
ponte := (ImperiumWin32 arquivoDosScripts: 'revit_bridge') ifNotNil: [:s | s, '\'].
lista := OrderedCollection new.
"{família. ordem na referência. nome. arquivo}: todo .csx da pasta da família e, depois, o que vem com a ponte"
juntaPasta := [:familia :ordem :pasta |
	(((pasta asDirectoryEntry fileNames select: [:n | n endsWith: '.csx']) asArray sort) do: [:n |
		lista add: {familia. ordem. n copyFrom: 1 to: n size - 4. pasta, '\', n}])].
juntaPasta value: 'revit' value: 1 value: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\revit\lib').
ponte ifNotNil: [
	lista add: {'revit'. 2. 'contexto'. ponte, 'Live.cs'}.
	juntaPasta value: 'revit' value: 3 value: ponte, 'lib'].
saida := ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\mcp\cartoes\api').
lf := String with: Character lf.
relato := OrderedCollection new.
palavrasFora := #('return' 'else' 'new' 'throw' 'await' 'var' 'using' 'case' 'in').
limpa := [:x | | t |
	t := x copyReplaceAll: (String with: Character tab) with: ' '.
	[t includesSubString: '  '] whileTrue: [t := t copyReplaceAll: '  ' with: ' '].
	t withBlanksTrimmed].
"{nome. assinatura} da declaração que começa na linha i, ou nil. O parêntese da função é o primeiro com um nome antes dele, e esse nome tem um tipo antes."
funcao := [:ls :i | | l abre r |
	l := ls at: i. abre := l indexOf: $(. r := nil.
	[r isNil and: [abre > 0]] whileTrue: [ | antes nome tipo j nivel |
		antes := l copyFrom: 1 to: abre - 1.
		(antes notEmpty and: [antes last = $>]) ifTrue: [	"T Tipo<T>(...)"
			j := antes size. nivel := 0.
			[nivel := nivel + ((antes at: j) = $> ifTrue: [1] ifFalse: [(antes at: j) = $< ifTrue: [-1] ifFalse: [0]]). nivel > 0 and: [j > 1]] whileTrue: [j := j - 1].
			antes := antes copyFrom: 1 to: j - 1].
		j := antes size.
		[j > 0 and: [(antes at: j) isAlphaNumeric or: [(antes at: j) = $_]]] whileTrue: [j := j - 1].
		nome := antes copyFrom: j + 1 to: antes size.
		tipo := (antes copyFrom: 1 to: j) withBlanksTrimmed.
		(nome notEmpty and: [tipo notEmpty and: [(antes at: j) = $  and: [(tipo includes: $=) not and: [(palavrasFora includes: (tipo findBetweenSubStrs: ' ') first) not]]]]) ifTrue: [ | texto k fim |
			"até o parêntese que fecha, juntando linhas se preciso"
			texto := l. k := i. fim := nil.
			[fim isNil and: [k <= ls size]] whileTrue: [
				nivel := 0.
				abre to: texto size do: [:p | fim ifNil: [
					(texto at: p) = $( ifTrue: [nivel := nivel + 1].
					(texto at: p) = $) ifTrue: [nivel := nivel - 1. nivel = 0 ifTrue: [fim := p]]]].
				fim ifNil: [k := k + 1. k <= ls size ifTrue: [texto := texto, ' ', (ls at: k)]]].
			fim ifNotNil: [r := {nome. limpa value: (texto copyFrom: 1 to: fim)}]].
		abre := l indexOf: $( startingAt: abre + 1 ifAbsent: [0]].
	r].

lista do: [:b | | arq ls publicas semComentario r coment nova |
	arq := (b at: 4) asFileEntry.
	arq exists
		ifFalse: [relato add: 'ERRO: não existe ', (b at: 4)]
		ifTrue: [
			ls := arq fileContents asString.
			(ls notEmpty and: [ls first codePoint = 16rFEFF]) ifTrue: [ls := ls copyFrom: 2 to: ls size].
			ls := ls lines asArray collect: [:l | l copyWithout: Character cr].
			((b at: 4) endsWith: '.cs') ifTrue: [ | de ate |
				"os membros da Ctx, sem o recuo de 8 e sem o public"
				de := ls findFirst: [:l | l withBlanksTrimmed beginsWith: 'public class Ctx'].
				ate := (de + 1 to: ls size) detect: [:i | (ls at: i) = '    }'] ifNone: [ls size].
				ls := (ls copyFrom: de + 1 to: ate - 1) collect: [:l | | x |
					x := l withBlanksTrimmed.
					(x beginsWith: 'public ') ifTrue: [x copyFrom: 8 to: x size] ifFalse: [(x beginsWith: '//') ifTrue: [x] ifFalse: ['    ', x]]]].
			relativo := (b at: 4) copyReplaceAll: 'G:\Meu Drive\' with: ''.
			ponte ifNotNil: [relativo := relativo copyReplaceAll: ponte with: 'revit_bridge\'].
			r := OrderedCollection new.
			r add: '# ', (b at: 2) printString, ' biblioteca ', (b at: 3), ' (', relativo, '; gerado pelo mcp\gera_api_csharp.st, não editar)'.
			publicas := 0. semComentario := 0. coment := OrderedCollection new.
			ls withIndexDo: [:l :i |
				(l beginsWith: '//')
					ifTrue: [ | t |
						t := l copyFrom: ((1 to: l size) detect: [:x | (l at: x) ~= $/] ifNone: [l size + 1]) to: l size.
						t := t withBlanksTrimmed.
						(t beginsWith: '-----')
							ifTrue: [
								coment := OrderedCollection new.
								t := (t copyWithout: $-) withBlanksTrimmed.
								t isEmpty ifFalse: [r add: '== ', t]]
							ifFalse: [coment add: t]]
					ifFalse: [
						nova := nil.
						(l notEmpty and: [l first isLetter]) ifTrue: [
							nova := funcao value: ls value: i.
							"dado público da Ctx (doc, uidoc, Sel), que não tem parêntese de função"
							(nova isNil and: [(b at: 4) endsWith: '.cs']) ifTrue: [ | corte |
								corte := l findString: '=>'.
								corte = 0 ifTrue: [corte := l indexOf: $;].
								corte > 1 ifTrue: [ | x | x := (l copyFrom: 1 to: corte - 1) withBlanksTrimmed. nova := {(x findBetweenSubStrs: ' ') last. x}]]].
						(nova notNil and: [nova first first ~= $_]) ifTrue: [ | c |
							c := limpa value: (coment inject: '' into: [:a :x | a, ' ', x]).
							publicas := publicas + 1.
							c isEmpty ifTrue: [semComentario := semComentario + 1].
							r add: (c isEmpty ifTrue: [nova second] ifFalse: [nova second, ' — ', c])].
						coment := OrderedCollection new]].
			saida asDirectoryEntry assureExistence.
			(saida, '\api_', (b at: 1), '_', (b at: 3), '.txt') asFileEntry fileContents: (r inject: '' into: [:a :x | a, x, lf]).
			relato add: (b at: 3), ': ', publicas printString, ' funções, ', semComentario printString, ' sem comentário']].
relato inject: '' into: [:a :x | a isEmpty ifTrue: [x] ifFalse: [a, lf, x]]
