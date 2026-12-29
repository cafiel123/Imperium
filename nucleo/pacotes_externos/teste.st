"Teste da família pacotes_externos (nucleo\pacotes_externos). Roda numa cópia da imagem com a família carregada. Não grava nada.
 Os valores esperados de data foram conferidos em Python (datetime). Última linha: OK n / FALHA n."
| ok falha linhas teste P m r |
ok := 0. falha := 0. linhas := OrderedCollection new.
teste := [:nome :bloco | | v |
	v := [bloco value] on: Error do: [:e | e return: 'erro: ' , e description].
	v == true ifTrue: [ok := ok + 1. linhas add: 'OK     ' , nome] ifFalse: [falha := falha + 1. linhas add: 'FALHA  ' , nome , ': ' , (v asString copyFrom: 1 to: (v asString size min: 300))]].
P := ImperiumPacotesExternos.

teste value: '01 todos os pacotes carregados' value: [| aus | aus := P pacotes select: [:n | (P versaoDe: n) = 'AUSENTE']. aus isEmpty ifTrue: [true] ifFalse: [aus printString]].
teste value: '02 quadro tem uma linha por pacote' value: [(P quadro lines size = P pacotes size) and: [P quadro includesSubString: 'Chalten']].
teste value: '03 classes dos pacotes na imagem' value: [#(#Locale #BaseUnit #FixedGregorianDate #TimeLineFilter #FloatMatrix #RenameInstanceVariable #MoveMethod #ExtractClass #ImapClient #SmtpClient) allSatisfy: [:c | Smalltalk includesKey: c]].

"medida"
teste value: '04 10 m + 50 cm = 10,5 m' value: [((P medida: 10 em: 'm') + (P medida: 50 em: 'cm')) = (P medida: 21/2 em: 'm')].
teste value: '05 10,5 m em cm = 1050' value: [(P valorDe: (P medida: 10.5 em: 'm') em: 'cm') = 1050].
teste value: '06 2,5 t em kg = 2500' value: [(P valorDe: (P medida: 2.5 em: 't') em: 'kg') = 2500].
teste value: '07 mesma unidade entre chamadas' value: [(P unidade: 'm') == (P unidade: 'm')].
teste value: '08 área 3 m x 4,5 m = 13,5' value: [((P medida: 3 em: 'm') * (P medida: 4.5 em: 'm')) amount = 13.5].
teste value: '09 unidade desconhecida avisa' value: [[P unidade: 'pé'. false] on: Error do: [:e | e return: (e messageText includesSubString: 'conhecidas')]].

"datas e prazos"
teste value: '10 data de texto e de volta' value: [(P texto: (P data: '30/04/2025')) = '30/04/2025'].
teste value: '11 data de um Date do Cuis' value: [(P texto: (P data: (Date year: 2026 month: 12 day: 9))) = '09/12/2026'].
teste value: '12 data malformada avisa' value: [[P data: '2026-12-29'. false] on: Error do: [:e | e return: (e messageText includesSubString: 'dd/mm/aaaa')]].
teste value: '13 31/03/2024 + 270 dias = 26/12/2024' value: [(P texto: (P somaDias: 270 a: '31/03/2024')) = '26/12/2024'].
teste value: '14 31/03/2024 + 13 meses = 30/04/2025 (fim de mês)' value: [(P texto: (P somaMeses: 13 a: '31/03/2024')) = '30/04/2025'].
teste value: '15 de 31/03/2024 a 30/04/2025 = 395 dias' value: [(P diasEntre: '31/03/2024' e: '30/04/2025') = 395].

"dias úteis"
teste value: '16 dezembro/2026 tem 23 dias úteis' value: [(P diasUteisEntre: '01/12/2026' e: '31/12/2026' feriados: #()) = 23].
teste value: '17 com o Natal, 22 dias úteis' value: [(P diasUteisEntre: '01/12/2026' e: '31/12/2026' feriados: #('25/12/2026')) = 22].
teste value: '18 22/12/2026 + 5 úteis (Natal feriado) = 30/12/2026' value: [(P texto: (P somaDiasUteis: 5 a: '22/12/2026' feriados: #('25/12/2026'))) = '30/12/2026'].
teste value: '19 31/12/2026 + 1 útil = 01/01/2027' value: [(P texto: (P somaDiasUteis: 1 a: '31/12/2026' feriados: #())) = '01/01/2027'].
teste value: '20 com 01/01 feriado = 04/01/2027' value: [(P texto: (P somaDiasUteis: 1 a: '31/12/2026' feriados: #('01/01/2027'))) = '04/01/2027'].
teste value: '21 sábado não é dia útil' value: [(P ehDiaUtil: '26/12/2026' feriados: #()) not and: [P ehDiaUtil: '28/12/2026' feriados: #()]].
teste value: '22 partir de um sábado funciona' value: [(P texto: (P somaDiasUteis: 1 a: '26/12/2026' feriados: #())) = '28/12/2026'].

"matriz, locale, refatoração, e-mail"
teste value: '23 inversa e determinante' value: [| a | a := FloatMatrix withRows: #(#(2 1) #(1 3)). (a determinant - 5) abs < 1.0e-5 and: [((a inverse i: 1 j: 1) - 0.6) abs < 1.0e-6]].
teste value: '24 locale pt-BR' value: [Locale current printString includesSubString: 'pt'].
teste value: '25 refatoração por código, sem janela' value: [| c res |
	c := Object subclass: #ImperiumTesteRefatoraX instanceVariableNames: 'velho' classVariableNames: '' poolDictionaries: '' category: 'Imperium-TesteRefatora'.
	c compile: 'usa ^velho'.
	(RenameInstanceVariable from: 'velho' to: 'novo' in: c) apply.
	res := (c instVarNames = #('novo')) and: [(c >> #usa) sourceCode includesSubString: 'novo'].
	c removeFromSystem.
	res].
teste value: '26 mensagem SMTP monta sem enviar' value: [(Smalltalk at: #SmtpMessage) new notNil].
teste value: '27 classe da família diz o que é' value: [P comment includesSubString: 'Porta de entrada'].

linhas add: ''.
linhas add: 'OK ' , ok printString , ' / FALHA ' , falha printString.
String newLineString join: linhas
