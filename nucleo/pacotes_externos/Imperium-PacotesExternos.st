'Imperium-PacotesExternos: porta de entrada dos pacotes externos do Cuis carregados na imagem (unidades, datas e dias úteis, álgebra linear, refatoração e e-mail), com atalhos em português. 29/12/2026.'!

Object subclass: #ImperiumPacotesExternos
	instanceVariableNames: ''
	classVariableNames: 'Unidades'
	poolDictionaries: ''
	category: 'Imperium-PacotesExternos'!

ImperiumPacotesExternos comment: 'Porta de entrada dos pacotes externos do Cuis que estão na imagem: Aconcagua (medida com unidade), Chalten (datas, meses e dias úteis), Numerics (LinearAlgebra, NumericalMethods, ProbabilityDistributions, Math3D), ExtraRefactorings (refatoração por código, sem janela), Mail (IMAP e SMTP) e Locales. O que está carregado: ImperiumPacotesExternos quadro. Medida: ImperiumPacotesExternos medida: 12.5 em: ''m''; valor noutra unidade: ImperiumPacotesExternos valorDe: x em: ''cm''. Data: ImperiumPacotesExternos data: ''30/04/2025''; de volta a texto: texto: umaData. Prazo: somaDias: 270 a: ''31/03/2024''; somaMeses: 13 a: ''31/03/2024''; diasEntre: ''31/03/2024'' e: ''30/04/2025''. Dias úteis (sábado, domingo e os feriados que se passam): diasUteisEntre: ''01/12/2026'' e: ''31/12/2026'' feriados: #(''25/12/2026''); somaDiasUteis: 5 a: ''22/12/2026'' feriados: #(''25/12/2026''). Matriz: FloatMatrix withRows: #(#(2 1) #(1 3)) (inverse, determinant, transposed, *; precisão simples, cerca de 7 algarismos). Refatoração: (RenameInstanceVariable from: ''a'' to: ''b'' in: UmaClasse) apply; as extras (MoveMethod, MoveInstanceVariable, ExtractClass, ExtractToMethodObject, IntroduceNullObject) têm a chamada nos testes do ExtraRefactoringsTests. E-mail: ImapClient (ler) e SmtpClient (enviar); enviar e-mail só com ordem expressa. Cuidado: o Aconcagua soma unidades diferentes sem erro (2 m + 3 kg vira uma medida composta); some só a mesma grandeza.'!


"======================== o que está carregado ========================"!

!ImperiumPacotesExternos class methodsFor: 'quadro'!
pacotes
	"Os pacotes externos que o carrega.st põe na imagem, na ordem de carga."
	^ #('Locales' 'Aconcagua' 'Chalten' 'LinearAlgebra' 'NumericalMethods' 'ProbabilityDistributions' 'Math3D' 'ExtraRefactorings' 'Mail-MailAttachment' 'Mail-ImapClient' 'Mail-SmtpClient')! !

!ImperiumPacotesExternos class methodsFor: 'quadro'!
paraQue: umNome
	"Para que serve o pacote, numa frase."
	^ (Dictionary newFromPairs: #(
		'Locales' 'idioma e país (Locale current)'
		'Aconcagua' 'medida com unidade (m, cm, kg...), soma e conversão'
		'Chalten' 'datas, meses, prazos e dias úteis (calendário gregoriano)'
		'LinearAlgebra' 'matriz: inversa, determinante, sistema linear'
		'NumericalMethods' 'métodos numéricos'
		'ProbabilityDistributions' 'distribuições de probabilidade'
		'Math3D' 'vetores e transformações 3D'
		'ExtraRefactorings' 'refatoração por código (mover método, extrair classe...)'
		'Mail-MailAttachment' 'anexo de e-mail'
		'Mail-ImapClient' 'ler e-mail por IMAP'
		'Mail-SmtpClient' 'enviar e-mail por SMTP (enviar só com ordem expressa)')) at: umNome ifAbsent: ['']! !

!ImperiumPacotesExternos class methodsFor: 'quadro'!
versaoDe: umNome
	"Versão carregada do pacote (ex.: 1.25), ou AUSENTE."
	| p |
	p := CodePackage installedPackages at: umNome ifAbsent: [nil].
	p ifNil: [^ 'AUSENTE'].
	^ [p provides version printString , '.' , p provides revision printString] on: Error do: [:e | e return: 'carregado']! !

!ImperiumPacotesExternos class methodsFor: 'quadro'!
quadro
	"Uma linha por pacote: nome, versão carregada (ou AUSENTE) e para que serve."
	^ String newLineString join: (self pacotes collect: [:n | n , '  ' , (self versaoDe: n) , '  ' , (self paraQue: n)])! !


"======================== medida com unidade (Aconcagua) ========================"!

!ImperiumPacotesExternos class methodsFor: 'medida'!
esquece
	"Refaz as unidades na próxima chamada."
	Unidades := nil! !

!ImperiumPacotesExternos class methodsFor: 'medida'!
montaUnidades
	"Uma instância por unidade (a mesma sempre), para que soma, comparação e conversão funcionem entre chamadas."
	| d m kg h |
	d := Dictionary new.
	m := BaseUnit nameForOne: 'metro' nameForMany: 'metros' sign: 'm'.
	d at: 'm' put: m.
	d at: 'cm' put: (ProportionalDerivedUnit baseUnit: m conversionFactor: 1/100 nameForOne: 'centímetro' nameForMany: 'centímetros' sign: 'cm').
	d at: 'mm' put: (ProportionalDerivedUnit baseUnit: m conversionFactor: 1/1000 nameForOne: 'milímetro' nameForMany: 'milímetros' sign: 'mm').
	d at: 'km' put: (ProportionalDerivedUnit baseUnit: m conversionFactor: 1000 nameForOne: 'quilômetro' nameForMany: 'quilômetros' sign: 'km').
	kg := BaseUnit nameForOne: 'quilo' nameForMany: 'quilos' sign: 'kg'.
	d at: 'kg' put: kg.
	d at: 'g' put: (ProportionalDerivedUnit baseUnit: kg conversionFactor: 1/1000 nameForOne: 'grama' nameForMany: 'gramas' sign: 'g').
	d at: 't' put: (ProportionalDerivedUnit baseUnit: kg conversionFactor: 1000 nameForOne: 'tonelada' nameForMany: 'toneladas' sign: 't').
	h := BaseUnit nameForOne: 'hora' nameForMany: 'horas' sign: 'h'.
	d at: 'h' put: h.
	d at: 'min' put: (ProportionalDerivedUnit baseUnit: h conversionFactor: 1/60 nameForOne: 'minuto' nameForMany: 'minutos' sign: 'min').
	d at: 'un' put: (BaseUnit nameForOne: 'unidade' nameForMany: 'unidades' sign: 'un').
	Unidades := d! !

!ImperiumPacotesExternos class methodsFor: 'medida'!
unidade: umSinal
	"A unidade pelo sinal: m cm mm km kg g t h min un."
	Unidades ifNil: [self montaUnidades].
	^ Unidades at: umSinal ifAbsent: [Error signal: 'unidade desconhecida: ' , umSinal printString , '; conhecidas: ' , (Unidades keys asSortedCollection asArray) printString]! !

!ImperiumPacotesExternos class methodsFor: 'medida'!
unidades
	"Os sinais conhecidos."
	Unidades ifNil: [self montaUnidades].
	^ Unidades keys asSortedCollection asArray! !

!ImperiumPacotesExternos class methodsFor: 'medida'!
medida: umNumero em: umSinal
	"Ex.: medida: 12.5 em: 'm'. Produto de duas medidas dá área ou volume (3 m * 4 m = 12 metro*metro)."
	^ umNumero * (self unidade: umSinal)! !

!ImperiumPacotesExternos class methodsFor: 'medida'!
valorDe: umaMedida em: umSinal
	"O número da medida convertida para a unidade (ex.: 10,5 m em cm = 1050)."
	^ (umaMedida convertTo: (self unidade: umSinal)) amount! !


"======================== datas, prazos e dias úteis (Chalten) ========================"!

!ImperiumPacotesExternos class methodsFor: 'datas'!
data: umaData
	"Data do Chalten a partir de 'dd/mm/aaaa', de um Date do Cuis ou de uma data do Chalten."
	| p |
	(umaData isKindOf: FixedGregorianDate) ifTrue: [^ umaData].
	umaData isString ifFalse: [^ FixedGregorianDate yearNumber: umaData yearNumber monthNumber: umaData monthIndex dayNumber: umaData dayOfMonth].
	p := (umaData withBlanksTrimmed subStrings: '/') collect: [:x | x asNumber].
	(p size = 3 and: [p allSatisfy: [:x | x isInteger]]) ifFalse: [^ Error signal: 'data em dd/mm/aaaa: ' , umaData printString].
	^ FixedGregorianDate yearNumber: p third monthNumber: p second dayNumber: p first! !

!ImperiumPacotesExternos class methodsFor: 'datas'!
texto: umaData
	"A data em dd/mm/aaaa."
	| d dois |
	d := self data: umaData.
	dois := [:n | n < 10 ifTrue: ['0' , n printString] ifFalse: [n printString]].
	^ (dois value: d dayNumber) , '/' , (dois value: d month number) , '/' , d year number printString! !

!ImperiumPacotesExternos class methodsFor: 'datas'!
hoje
	^ self data: Date today! !

!ImperiumPacotesExternos class methodsFor: 'datas'!
somaDias: umNumero a: umaData
	"Dias corridos."
	^ (self data: umaData) next: umNumero * TimeUnits day! !

!ImperiumPacotesExternos class methodsFor: 'datas'!
somaMeses: umNumero a: umaData
	"Meses de calendário; fim de mês fica no fim do mês (31/03/2024 + 13 meses = 30/04/2025)."
	^ (self data: umaData) next: umNumero * TimeUnits month! !

!ImperiumPacotesExternos class methodsFor: 'datas'!
diasEntre: umaData e: outraData
	"Dias corridos de uma data à outra (número; negativo se a segunda for antes)."
	^ ((self data: umaData) distanceTo: (self data: outraData)) amount! !

!ImperiumPacotesExternos class methodsFor: 'dias úteis'!
calendarioUtil: feriados
	"Filtro do Chalten com os dias úteis: tira sábado, domingo e os feriados (coleção de 'dd/mm/aaaa' ou datas)."
	| f |
	f := TimeLineFilter new.
	f addDayRule: GregorianDay saturday; addDayRule: GregorianDay sunday.
	feriados do: [:x | f addDateRule: (self data: x)].
	^ f negated! !

!ImperiumPacotesExternos class methodsFor: 'dias úteis'!
ehDiaUtil: umaData feriados: feriados
	^ (self calendarioUtil: feriados) includes: (self data: umaData)! !

!ImperiumPacotesExternos class methodsFor: 'dias úteis'!
diasUteisEntre: umaData e: outraData feriados: feriados
	"Quantos dias úteis de uma data à outra, as duas contadas."
	| f d fim n |
	f := self calendarioUtil: feriados.
	d := self data: umaData.
	fim := self data: outraData.
	n := 0.
	[d <= fim] whileTrue: [(f includes: d) ifTrue: [n := n + 1]. d := d next].
	^ n! !

!ImperiumPacotesExternos class methodsFor: 'dias úteis'!
somaDiasUteis: umNumero a: umaData feriados: feriados
	"O n-ésimo dia útil depois da data (a data é o ponto de partida e não conta)."
	| f d falta |
	umNumero < 0 ifTrue: [^ Error signal: 'somaDiasUteis: só para frente (número >= 0)'].
	f := self calendarioUtil: feriados.
	d := self data: umaData.
	falta := umNumero.
	[falta > 0] whileTrue: [d := d next. (f includes: d) ifTrue: [falta := falta - 1]].
	^ d! !
