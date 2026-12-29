"Teste do ImperiumExcelProprio (Excel invisível, em instância própria). Abre um Excel próprio e invisível: só com a RAM abaixo de 58 % e o com.lock na mão. Nada é gravado."
| pid r erro |
r := ImperiumExcelProprio com: [:xl | | ws |
	pid := xl pid.
	ws := (xl Workbooks chamar: 'Add') Worksheets: 1.
	(ws Range: 'A1:B1') Value: #(#(2 3)).
	(ws Range: 'C1') gravar: 'Formula' valor: '=A1*B1'.
	{xl ler: 'Visible'. xl ler: 'DisplayAlerts'. xl ler: 'ScreenUpdating'. xl ler: 'EnableEvents'. xl ler: 'AskToUpdateLinks'. xl ler: 'AutomationSecurity'. (ws Range: 'C1') Value}].
erro := [ImperiumExcelProprio com: [:xl | pid := {pid. xl pid}. 1/0]] on: ZeroDivide do: [:e | e return: 'erro repassado'].
(r = #(false false false false false 3 6.0) and: [erro = 'erro repassado' and: [(pid anySatisfy: [:p | ImperiumProcesso vivo: p]) not]])
	ifTrue: ['OK 3 / FALHA 0']
	ifFalse: ['OK 0 / FALHA 1: ' , r printString , ' ' , erro printString , ' ' , pid printString]
