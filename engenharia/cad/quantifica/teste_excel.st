"Abre no Excel (instância própria e invisível, só leitura) uma planilha gravada pelo planilhaEm:, recalcula tudo e confere cada fórmula do RESUMO com o valor que o Smalltalk guardou nela.
 Uso: RAM abaixo do limite, com.lock na mão, nucleo\caixa carregado, depois do teste.st: imperium.sh -t 120 -max 0 -bruto -f teste_excel.st"
| pasta ok falha r |
pasta := (ImperiumWin32 variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_cad\H\teste\imperium\'. ok := 0. falha := OrderedCollection new.
r := (Smalltalk at: #ImperiumExcelProprio) com: [:xl | | w |
	w := xl Workbooks chamar: 'Open' com: {pasta , 'medidas.xlsx'. 0. true}.
	#(1 2) do: [:passo | | v |
		"1 = o que está guardado; 2 = depois do recálculo completo"
		passo = 2 ifTrue: [xl chamar: 'CalculateFull' com: #()].
		v := ((w Worksheets: 'RESUMO') Range: 'A2:F20') Value.
		passo = 1 ifTrue: [Smalltalk at: #HGuardado put: v] ifFalse: [
			v with: (Smalltalk at: #HGuardado) do: [:a :b | a with: b do: [:x :y |
				((x isNumber and: [y isNumber and: [(x - y) abs <= 1.0e-9]]) or: [x = y]) ifTrue: [ok := ok + 1] ifFalse: [falha add: x printString , ' x ' , y printString]]]]].
	{((w Worksheets: 'RESUMO') Range: 'C2') FormulaLocal. ((w Worksheets: 'RESUMO') Range: 'F2') Text. ((w Worksheets: 'RESUMO') Range: 'A2:F3') Value. (w Worksheets: 'ENTIDADES') UsedRange Address}].
Smalltalk removeKey: #HGuardado ifAbsent: [].
'OK ' , ok printString , ' / FALHA ' , falha size printString , ' ' , falha asArray printString , ' ' , r printString
