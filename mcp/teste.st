"Teste da ImperiumAjuda (Imperium-Ajuda.st) dentro da imagem.
 Uso: roda_cuis.ps1 -Script teste.st -Imagem agente_M [<resultado.txt>]
 Grava 'OK nome' / 'FALHA nome: detalhe' e no fim 'OK n / FALHA n'; com falha, termina em erro (código 1 no lançador).
 O teste do servidor MCP de ponta a ponta é o teste_mcp.st (em Smalltalk). Este aqui é só o teste unitário da ImperiumAjuda."
| args saida A ok falha teste r |
args := Smalltalk startUpScriptArguments.
saida := (args size >= 1 ifTrue: [args at: 1] ifFalse: [((Smalltalk at: #ImperiumWin32 ifAbsent: [nil]) ifNotNil: [:w | (w variavel: 'LOCALAPPDATA'), '\imperium_trabalho\imperium_M\resultado_teste.txt']) ifNil: ['resultado_teste.txt']]) asFileEntry.
ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\mcp\Imperium-Ajuda.st') asFileEntry.
A := Smalltalk at: #ImperiumAjuda.
ok := 0. falha := 0.
saida forceWriteStreamDo: [:s | s nextPutAll: 'teste ImperiumAjuda ', Date today printString, ' ', Time now printString; newLine].
teste := [:nome :bloco | | v |
	v := [bloco value] on: Error do: [:e | e return: 'erro: ', e description].
	v == true
		ifTrue: [ok := ok + 1. saida appendStreamDo: [:s | s nextPutAll: 'OK ', nome; newLine]]
		ifFalse: [falha := falha + 1. saida appendStreamDo: [:s | s nextPutAll: 'FALHA ', nome, ': ', v printString; newLine]]].
A carregaCartoes: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\mcp\cartoes').
teste value: 'resumo: uma frase por família, com a ImperiumAjuda' value: [r := A texto: ''. (r includesSubString: 'planilha: ler') and: [(r includesSubString: 'imperium_ajuda(') and: [A familias allSatisfy: [:f | r includesSubString: (f at: 1), ': ', (f at: 5)]]]].
teste value: 'cartão pelo nome da pasta, com acento, e pela categoria' value: [r := A texto: 'manutencao'. (r beginsWith: 'manutencao: ') and: [r = (A texto: 'Manutenção') and: [r = (A texto: 'Imperium-Manutencao')]]].
teste value: 'cartão sem as linhas do teste' value: [((A texto: 'pdf') lines anySatisfy: [:l | l beginsWith: '#']) not].
teste value: 'classes da família do cartão' value: [((A texto: 'classes pdf') beginsWith: 'Imperium-Pdf: ')].
teste value: 'família sem cartão lista as classes' value: [(A cartoes includesKey: 'fila') or: [(A texto: 'fila') beginsWith: 'Imperium-Fila: ']].
teste value: 'pedaços de nome' value: [(A palavras: 'ImperiumComparaPlanilha') = #('compara' 'planilha') and: [(A palavras: 'corDoFundo') = #('cor' 'do' 'fundo') and: [(A palavras: 'lerPDFDe:') = #('ler' 'pdf' 'de')]]].
teste value: 'pdf não acha corDoFundo' value: [((A busca: 'pdf') includesSubString: 'corDoFundo') not].
teste value: 'duas palavras, com raiz: comparar planilhas' value: [r := A busca: 'comparar planilhas'. r includesSubString: 'imperium_ajuda(''planilha'')'].
teste value: 'sinônimo: diff' value: [r := A busca: 'diff'. (r includesSubString: 'Compara') or: [r includesSubString: 'Diferenca']].
teste value: 'classe antes de mensagem' value: [r := A busca: 'compara'. (r indexOfSubCollection: 'ImperiumDwgCompara - ' startingAt: 1) < (r indexOfSubCollection: '>>' startingAt: 1)].
teste value: 'busca em até 1200 caracteres' value: [#('compara' 'fotos' 'texto' 'pdf' 'caminho' 'em') allSatisfy: [:p | (A busca: p) size <= 1200]].
teste value: 'segunda atualização do índice não relê nada' value: [A atualizaIndice = 0].
teste value: 'exemplo do comentário sai inteiro' value: [r := A texto: 'ImperiumAjuda'. A classes allSatisfy: [:c | (A exemplo: c) isEmpty or: [(A exemplo: c) size > 700 or: [(A resumido: (A comentario: c) max: 500) includesSubString: (A exemplo: c)]]]].
teste value: 'classe mostra as mensagens públicas' value: [r := A texto: 'ImperiumAjuda'. (r includesSubString: '[consulta]') and: [r includesSubString: 'texto:']].
teste value: 'nome sem caixa' value: [((A texto: 'imperiumajuda') beginsWith: 'ImperiumAjuda (Imperium-Mcp')].
teste value: 'fonte de método do lado da classe' value: [((A texto: 'ImperiumAjuda class>>juntar:') beginsWith: 'juntar:')].
teste value: 'método inexistente' value: [((A texto: 'ImperiumAjuda class>>naoExiste') includesSubString: 'não entende')].
teste value: 'busca por palavra' value: [((A texto: 'caracteresPorToken') includesSubString: 'ImperiumMedida class>>caracteresPorToken')].
teste value: 'busca sem achado' value: [((A texto: 'zzqqxx') beginsWith: 'nada com')].
teste value: 'acento no assunto' value: [(A texto: 'ação') = (A texto: 'acao') and: [(A texto: 'zzqqção') beginsWith: 'nada com "zzqqção"']].
teste value: 'categoria privada fica fora' value: [(A publica: 'private') not and: [(A publica: 'privado') not and: [A publica: 'consulta']]].
teste value: 'comentário padrão do Cuis conta como vazio' value: [(A comentario: Object) isString].
teste value: 'resumo cabe no corte de 3000 com qualquer número de famílias' value: [(A texto: '') size <= 2900].
teste value: '"classes" e o nome da família listam as classes, com ou sem Imperium-' value: [r := A texto: 'classes mcp'. (r beginsWith: 'Imperium-Mcp: ') and: [(r includesSubString: 'ImperiumAjuda') and: [r = (A texto: 'classes Imperium-Mcp')]]].
teste value: 'estado em uma linha' value: [r := A estado. (r includesSubString: 'heap') and: [(r includes: Character lf) not]].
"referência das funções (27/12/2026)"
teste value: 'cartão termina com a linha da referência' value: [A familias allSatisfy: [:f | (A cartoes includesKey: f first) not or: [((A texto: f first) lines last beginsWith: 'Mais funções: imperium_ajuda(''api ', f first, ''')') and: [(A texto: f first) size < 3000]]]].
teste value: 'a linha não entra no cartão que o teste dos cartões mede' value: [((A cartao: 'pdf') includesSubString: 'Mais funções:') not].
teste value: 'api de todas as famílias: 1ª página abaixo do corte do MCP' value: [A familias allSatisfy: [:f | r := A texto: 'api ', f first. (r beginsWith: 'api ', f first, ': ') and: [r size between: 100 and: 2950]]].
teste value: 'api revit: citadas no cartão primeiro, com argumentos' value: [r := A texto: 'api revit'. (r includesSubString: 'nivel: nome cota: metros — ') and: [r lines second beginsWith: '== no cartão, ']].
teste value: 'as páginas trazem todas as mensagens públicas da família, uma vez cada' value: [ | todas n esperado |
	todas := OrderedCollection new. n := 1.
	[r := A texto: 'api revit ', n printString. r includesSubString: '; só há '] whileFalse: [
		(r lines allButFirst reject: [:l | l beginsWith: '== ']) do: [:l | (l includesSubString: ' — ') ifTrue: [todas add: l] ifFalse: [todas addAll: (l copyReplaceAll: ' · ' with: (String with: Character lf)) lines]].
		n := n + 1].
	esperado := 0.
	(A classes select: [:c | (A semPrefixo: c category) = 'revit']) do: [:c | esperado := esperado + (A seletoresPublicos: c) size + (A seletoresPublicos: c class) size].
	n > 2 and: [todas size = esperado]].
teste value: 'api com palavra, com ou sem acento' value: [r := A texto: 'api cad nível'. (r includesSubString: 'nivel: z em: p') and: [r = (A texto: 'api cad nivel')]].
teste value: 'api de uma classe, com ou sem Imperium, e a mãe' value: [((A texto: 'api ImperiumC3d') beginsWith: 'api ImperiumC3d (') and: [(A texto: 'api c3d') = (A texto: 'api ImperiumC3d') and: [(A texto: 'api ImperiumRevitVivo') includesSubString: 'herda de ImperiumRevit']]].
teste value: 'api pelo apelido da família' value: [(A texto: 'api autocad') = (A texto: 'api cad')].
teste value: 'api revit csharp: assinatura e comentário' value: [r := A texto: 'api revit csharp'. (r includesSubString: '== arquitetura') and: [(r includesSubString: 'Level UpPavimento(string k, string nome, double cotaCm') and: [r size <= 2950]]].
teste value: 'api revit csharp com palavra' value: [r := A texto: 'api revit csharp etiqueta porta'. (r includesSubString: 'EtiquetaAberturas(') and: [(r includesSubString: 'UpNivel(') not]].
teste value: 'nenhuma página do C# passa do corte' value: [(1 to: 30) allSatisfy: [:n | (A texto: 'api revit csharp ', n printString) size <= 2950]].
teste value: 'página que não existe, família sem C#, nome desconhecido, sem nada' value: [((A texto: 'api revit 99') includesSubString: 'só há') and: [((A texto: 'api pdf csharp') includesSubString: 'não tem biblioteca') and: [((A texto: 'api zzqq') beginsWith: 'não há família') and: [(A texto: 'api') beginsWith: 'imperium_ajuda(''api cad'')']]]].
teste value: 'assinatura com e sem comentário' value: [(A assinatura: #procura: em: A class) first = 'procura: termos' and: [((A assinatura: #busca: em: A class) second beginsWith: 'Famílias, classes') and: [(A assinatura: #vocabulario em: A class) second isEmpty]]].
saida appendStreamDo: [:s | s nextPutAll: 'OK ', ok printString, ' / FALHA ', falha printString; newLine].
falha > 0 ifTrue: [self error: 'teste ImperiumAjuda: ', falha printString, ' falha(s)'].
