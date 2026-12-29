"Teste das correções de 28/12/2026 na linguagem e na fonte planilha: nome de coluna sem caixa, acento nem símbolo, por começo único,
 entre colchetes ([Valor (R$)]) e com $ % º ª; banco recusa nome que não é letras, dígitos e _; fonte planilha lê .xlsx direto, sem Excel,
 e cai no Excel só com fórmula sem valor guardado; leitura pelo Excel não corta o número de célula de moeda (Value2).
 Sem COM: nada abre o Excel. Grava só em %LOCALAPPDATA%\imperium_trabalho\imperium_tl\teste_colunas\<rodada>. Última linha: OK n / FALHA n."
| base ok falha linhas teste arq arq2 arq3 p r t0 ms tam0 data0 pids |
base := (ImperiumWin32 variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_tl\teste_colunas\' ,
	((DateAndTime now printString copyFrom: 1 to: 19) copyReplaceAll: ':' with: '-') , '\'.
ImperiumCaminho garantePasta: base.
ok := 0. falha := 0. linhas := OrderedCollection new.
teste := [:nome :bloco | | v |
	v := [bloco value] on: Error do: [:e | e return: 'erro: ' , e description].
	v == true ifTrue: [ok := ok + 1. linhas add: 'OK     ' , nome] ifFalse: [falha := falha + 1. linhas add: 'FALHA  ' , nome , ': ' , (ImperiumNome curto: v asString em: 400)]].
r := [:a :fr | (ImperiumLinguagem rodar: 'da planilha "' , a , '", ' , fr) asString].

"1. Casamento de nome de coluna"
teste value: '01 nome exato' value: [(ImperiumLinguagem indiceDaColuna: 'item' em: #('item' 'valor (r$)')) = 1].
teste value: '02 sem caixa nem acento' value: [(ImperiumLinguagem indiceDaColuna: 'Descrição' em: #('item' 'descricao')) = 2].
teste value: '03 sem símbolo' value: [(ImperiumLinguagem indiceDaColuna: 'medido' em: #('item' '% medido')) = 2].
teste value: '04 começo único' value: [(ImperiumLinguagem indiceDaColuna: 'valor' em: #('item' 'valor (r$)')) = 2].
teste value: '05 começo ambíguo = 0' value: [(ImperiumLinguagem indiceDaColuna: 'valor' em: #('valor a' 'valor b')) = 0].
teste value: '06 igual ambíguo = 0' value: [(ImperiumLinguagem indiceDaColuna: 'valor' em: #('Valor' 'valor!')) = 0].
teste value: '07 exato vence o ambíguo' value: [(ImperiumLinguagem indiceDaColuna: 'Valor' em: #('Valor' 'valor!')) = 1].
teste value: '08 começo só por palavra inteira' value: [(ImperiumLinguagem indiceDaColuna: 'val' em: #('valor (r$)')) = 0].
teste value: '09 _ igual a espaço' value: [(ImperiumLinguagem indiceDaColuna: 'valor_total' em: #('Valor Total')) = 1].
teste value: '10 ImperiumTabela coluna: sem caixa' value: [((ImperiumTabela colunas: #('item' 'valor (r$)') linhas: #(#('a' 1))) coluna: 'Valor') = #(1)].

"2. Leitor"
teste value: '11 colchetes viram uma palavra com o texto exato' value: [| t | t := ImperiumLeitor tokens: 'onde [Valor (R$)] > 1' linha: 1.
	(t at: 2) = {#palavra. 'Valor (R$)'. '[valor (r$)]'. '[Valor (R$)]'}].
teste value: '12 colchete aberto avisa' value: [(ImperiumLinguagem rodar: 'da pasta "C:\", onde [nome > 1') includesSubString: 'colchete aberto e não fechado'].
teste value: '13 colchetes vazios avisam' value: [(ImperiumLinguagem rodar: 'da pasta "C:\", colunas []') includesSubString: 'colchetes vazios'].
teste value: '14 R$ é palavra' value: [((ImperiumLeitor tokens: 'R$' linha: 1) first at: 1) = #palavra].
teste value: '15 ; continua recusado' value: [(ImperiumLinguagem rodar: 'da pasta "C:\"; conte') includesSubString: 'caractere que a linguagem não usa'].
teste value: '16 [de] não vira palavra-chave' value: [((ImperiumLeitor tokens: '[de]' linha: 1) first at: 3) = '[de]'].

"3. Banco: nome vai ao SQL como está"
teste value: '17 banco recusa colchete com espaço' value: [(ImperiumLinguagem rodar: 'do banco, tabela information_schema.tables, onde [table schema] = "public", conte')
	includesSubString: 'no banco, nome de coluna é só letras, dígitos e _'].
teste value: '18 banco recusa R$' value: [(ImperiumLinguagem rodar: 'do banco, tabela information_schema.tables, colunas R$')
	includesSubString: 'no banco, nome de coluna é só letras, dígitos e _'].
teste value: '19 banco com nome comum segue igual' value: [(ImperiumLinguagem explicar: 'do banco, tabela information_schema.tables, onde table_schema = "public", conte')
	includesSubString: 'table_schema = $1'].

"4. Fonte planilha, direto do arquivo"
arq := base , 'cabecalhos.xlsx'.
p := ImperiumPlanilhaNova new.
(p aba: 'Itens') cabecalho: #('Item' 'Valor (R$)' '% Medido' 'Descrição'); linha: #('1.1.1' 1200.5 0.5 'Concreto'); linha: #('4.4.2' 80 1 'Forma');
	linha: #('5.1' 15000 0.25 'Aço').
p gravarEm: arq.
arq2 := base , 'com_formula.xlsx'.
p := ImperiumPlanilhaNova new.
(p aba: 'R') cabecalho: #('a' 'b'); linha: {1. ImperiumFormula de: '=A2*2'}.
p gravarEm: arq2.
tam0 := arq asFileEntry fileSize. data0 := arq asFileEntry modificationTime.
pids := ImperiumCom pidsDe: 'EXCEL.EXE'.
t0 := Time millisecondClockValue.
teste value: '20 colunas Item (caixa diferente do cabeçalho)' value: [(r value: arq value: 'colunas Item') includesSubString: '3 linhas x 1 coluna'].
ms := Time millisecondClockValue - t0.
teste value: '21 ordem pelo começo do nome' value: [| s | s := r value: arq value: 'ordenado por valor decrescente, colunas item valor'.
	(s findString: '5.1') < (s findString: '1.1.1')].
teste value: '22 filtro por [Valor (R$)]' value: [(r value: arq value: 'onde [Valor (R$)] > 100, conte') includesSubString: (String with: Character lf) , '2'].
teste value: '23 soma por coluna com acento' value: [(r value: arq value: 'some valor por Descrição') includesSubString: 'Aço'].
teste value: '24 coluna de saída com o nome do cabeçalho' value: [(r value: arq value: 'colunas item medido') includesSubString: '% medido'].
teste value: '25 roteiro: guarde como e de' value: [(ImperiumLinguagem rodar: 'da planilha "' , arq , '", onde valor > 100, guarde como b' , (String with: Character lf) , 'de b, colunas Item') includesSubString: '5.1'].
teste value: '26 sem Excel e rápido (< 1.500 ms)' value: [((ImperiumCom pidsDe: 'EXCEL.EXE') = pids) and: [ms < 1500]].
teste value: '27 o arquivo lido não mudou' value: [arq asFileEntry fileSize = tam0 and: [arq asFileEntry modificationTime = data0]].
teste value: '28 fórmula sem valor guardado vai para o Excel (direto = nil)' value: [(ImperiumPrograma lerPlanilhaDireto: arq2 aba: nil) isNil].
teste value: '29 .xls vai para o Excel (direto = nil)' value: [(ImperiumPrograma lerPlanilhaDireto: base , 'x.xls' aba: nil) isNil].
teste value: '30 aba pelo nome' value: [(ImperiumPrograma lerPlanilhaDireto: arq aba: 'Itens') size = 4].

"5. Leitura pelo Excel: célula de moeda"
teste value: '31 número vem do Value2' value: [(ImperiumPrograma celula: 2780.305 ou: 2780.3050147600006) = 2780.3050147600006].
teste value: '32 data e texto vêm do Value' value: [| d | d := DateAndTime now. ((ImperiumPrograma celula: d ou: 46000.5) = d) and: [(ImperiumPrograma celula: 'x' ou: 'x') = 'x']].
teste value: '33 vazio continua vazio' value: [(ImperiumPrograma celula: nil ou: nil) isNil].

linhas add: ''.
linhas add: 'OK ' , ok printString , ' / FALHA ' , falha printString.
arq3 := base , 'resultado.txt'.
(ImperiumArquivo em: arq3) gravar: (ImperiumLinguagem juntar: linhas asArray com: (String with: Character lf)).
^ (ImperiumLinguagem juntar: (linhas asArray select: [:l | l beginsWith: 'FALHA']) com: ' | ') , ' >> OK ' , ok printString , ' / FALHA ' , falha printString
