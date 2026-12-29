'Imperium-Cad-Lisp: gerador das chamadas de cav_base.lsp (funções AutoLISP desta pasta) a partir do Smalltalk. O LISP da base não é reescrito, só carregado. 26/12/2026.'!

Object subclass: #ImperiumLisp
	instanceVariableNames: 'linhas chamadas espacoDefinido'
	classVariableNames: 'CaminhoBase'
	poolDictionaries: ''
	category: 'Imperium-Cad'!

!ImperiumLisp commentStamp: 'agB 26/Dec/2026' prior: 0!
Monta o LISP de uma rodada: uma mensagem por função cav-..., em cascata.
	ImperiumLisp new camada: 'EIXO Ø' cor: 1; pl: 'EIXO Ø' pontos: {0@0. 5@0. 5@3} fechada: true; texto: 'EIXO Ø' em: 1@1 altura: 0.2 texto: 'Área ≥ 15 m²'; fonte
Ponto = Point (x@y) ou Array #(x y) / #(x y z). Número sai com ponto decimal; texto sai com aspas e barras escapadas. O primeiro desenho põe TILEMODE 1 (Model); para o papel, layout: antes.!

!ImperiumLisp class methodsFor: 'base'!
caminhoBase
	"a cav_base.lsp que vem nesta pasta (engenharia\cad\accore), salvo outra fixada por caminhoBase:"
	^CaminhoBase ifNil: [((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\accore\cav_base.lsp')]! !

!ImperiumLisp class methodsFor: 'base'!
caminhoBase: umCaminho
	"nil volta ao padrão"
	CaminhoBase := umCaminho! !

!ImperiumLisp class methodsFor: 'base'!
base
	"Linhas da cav_base.lsp, sem comentários nem linhas em branco"
	^self tiraComentarios: (ImperiumArquivo em: self caminhoBase) texto! !

!ImperiumLisp class methodsFor: 'base'!
tiraComentarios: fonte
	"Answer as linhas sem comentário ; (fora de texto) e sem linhas em branco: linha em branco no .scr repete o último comando"
	| saida |
	saida := OrderedCollection new.
	fonte asString linesDo: [:linha | | ws dentro esc fim t |
		ws := WriteStream on: String new.
		dentro := false. esc := false. fim := false.
		linha do: [:c |
			fim ifFalse: [
				dentro
					ifTrue: [
						ws nextPut: c.
						esc ifTrue: [esc := false] ifFalse: [
							c = $\ ifTrue: [esc := true].
							c = $" ifTrue: [dentro := false]]]
					ifFalse: [
						c = $; ifTrue: [fim := true] ifFalse: [
							c = $" ifTrue: [dentro := true].
							ws nextPut: c]]]].
		t := self semBrancosNoFim: ws contents.
		t isEmpty ifFalse: [saida add: t]].
	^saida! !

!ImperiumLisp class methodsFor: 'base'!
semBrancosNoFim: t
	| n |
	n := t size.
	[n > 0 and: [(t at: n) codePoint <= 32]] whileTrue: [n := n - 1].
	^t copyFrom: 1 to: n! !

!ImperiumLisp class methodsFor: 'valores'!
texto: s
	"Literal AutoLISP. Texto longo vira (strcat ...) em linhas de até 200 caracteres."
	| t ws |
	t := s asString.
	t size <= 200 ifTrue: [^self literal: t].
	ws := WriteStream on: String new.
	ws nextPutAll: '(strcat'.
	1 to: t size by: 200 do: [:i |
		ws newLine; nextPutAll: (self literal: (t copyFrom: i to: (i + 199 min: t size)))].
	ws nextPut: $).
	^ws contents! !

!ImperiumLisp class methodsFor: 'valores'!
literal: t
	| ws ant |
	ws := WriteStream on: String new.
	ws nextPut: $".
	ant := nil.
	t do: [:c | | k |
		k := c codePoint.
		(c = $\ or: [c = $"])
			ifTrue: [ws nextPut: $\; nextPut: c]
			ifFalse: [
				k = 13 ifTrue: [ws nextPutAll: '\n'] ifFalse: [
				k = 10 ifTrue: [ant = 13 ifFalse: [ws nextPutAll: '\n']] ifFalse: [
				k = 9 ifTrue: [ws nextPutAll: '\t'] ifFalse: [
				k >= 32 ifTrue: [ws nextPut: c]]]]].
		ant := k].
	ws nextPut: $".
	^ws contents! !

!ImperiumLisp class methodsFor: 'valores'!
caminho: umCaminho
	"Caminho absoluto com / no lugar de \"
	^self texto: ((ImperiumAccoreWin completo: umCaminho) collect: [:c | c = $\ ifTrue: [$/] ifFalse: [c]])! !

!ImperiumLisp class methodsFor: 'valores'!
real: n
	"Número com ponto decimal (o LISP precisa de real, não de inteiro, nas coordenadas)"
	| f |
	(n isKindOf: Number) ifFalse: [^ImperiumErro signal: 'ImperiumLisp: esperava número, veio ' , n printString].
	f := n asFloat.
	(f isNaN or: [f isInfinite]) ifTrue: [^ImperiumErro signal: 'ImperiumLisp: número inválido ' , n printString].
	^self posicional: f printString! !

!ImperiumLisp class methodsFor: 'valores'!
posicional: t
	"8.4112345678e6 -> 8411234.5678, sem perder dígito; expoente fora de -8 a 15 fica como está (o LISP também lê)"
	| i e sinal m ponto digitos |
	i := t indexOf: $e.
	i = 0 ifTrue: [^t].
	e := (t copyFrom: i + 1 to: t size) asNumber.
	(e between: -8 and: 15) ifFalse: [^t].
	m := t copyFrom: 1 to: i - 1.
	sinal := ''.
	m first = $- ifTrue: [sinal := '-'. m := m copyFrom: 2 to: m size].
	ponto := m indexOf: $..
	digitos := (m copyFrom: 1 to: ponto - 1) , (m copyFrom: ponto + 1 to: m size).
	ponto := ponto - 1 + e.
	[digitos size > (ponto + 1 max: 1) and: [digitos last = $0]] whileTrue: [digitos := digitos copyFrom: 1 to: digitos size - 1].
	ponto <= 0 ifTrue: [^sinal , '0.' , (String new: ponto negated withAll: $0) , digitos].
	ponto >= digitos size ifTrue: [digitos := digitos , (String new: ponto - digitos size + 1 withAll: $0)].
	^sinal , (digitos copyFrom: 1 to: ponto) , '.' , (digitos copyFrom: ponto + 1 to: digitos size)! !

!ImperiumLisp class methodsFor: 'valores'!
inteiro: n
	n isInteger ifFalse: [^ImperiumErro signal: 'ImperiumLisp: esperava inteiro, veio ' , n printString].
	^n printString! !

!ImperiumLisp class methodsFor: 'valores'!
ponto: p
	"(x y z) sem o apóstrofo"
	| v |
	v := (p isKindOf: Point) ifTrue: [{p x. p y}] ifFalse: [
		(p isKindOf: SequenceableCollection) ifTrue: [p asArray] ifFalse: [#()]].
	(v size between: 2 and: 3) ifFalse: [^ImperiumErro signal: 'ImperiumLisp: ponto é x@y ou #(x y z), veio ' , p printString].
	^'(' , (self real: v first) , ' ' , (self real: v second) , ' ' , (self real: (v size = 3 ifTrue: [v third] ifFalse: [0])) , ')'! !

!ImperiumLisp class methodsFor: 'valores'!
pontos: lista minimo: n
	"'((x y z) ...), 4 por linha"
	| ws i |
	lista size < n ifTrue: [^ImperiumErro signal: 'ImperiumLisp: preciso de ' , n printString , ' pontos, vieram ' , lista size printString].
	ws := WriteStream on: String new.
	ws nextPutAll: '''('.
	i := 0.
	lista do: [:p |
		(i > 0 and: [i \\ 4 = 0]) ifTrue: [ws newLine].
		ws nextPutAll: (self ponto: p).
		i := i + 1].
	ws nextPut: $).
	^ws contents! !

!ImperiumLisp class methodsFor: 'valores'!
textoOuNil: s
	^s ifNil: ['nil'] ifNotNil: [self texto: s]! !

!ImperiumLisp class methodsFor: 'valores'!
textos: lista
	| ws |
	ws := WriteStream on: String new.
	ws nextPutAll: '(list'.
	lista do: [:s | ws newLine; nextPutAll: (self texto: s)].
	ws nextPut: $).
	^ws contents! !

!ImperiumLisp methodsFor: 'initialization'!
initialize
	linhas := OrderedCollection new.
	chamadas := 0.
	espacoDefinido := false! !

!ImperiumLisp methodsFor: 'acesso'!
linhas
	^linhas! !

!ImperiumLisp methodsFor: 'acesso'!
chamadas
	^chamadas! !

!ImperiumLisp methodsFor: 'acesso'!
fonte
	"Só as chamadas desta rodada"
	^String streamContents: [:ws | linhas do: [:l | ws nextPutAll: l; newLine]]! !

!ImperiumLisp methodsFor: 'acesso'!
fonteCompleta
	"Base + chamadas: o .lsp único da rodada"
	^String streamContents: [:ws |
		self class base do: [:l | ws nextPutAll: l; newLine].
		ws nextPutAll: self fonte]! !

!ImperiumLisp methodsFor: 'acesso'!
gravaEm: umCaminho
	"Grava o .lsp único (UTF-8 com BOM) em arquivo novo"
	ImperiumAccoreWin confereSaida: umCaminho entradas: #() permitir: false.
	(ImperiumArquivo em: umCaminho) gravar: #[239 187 191] , (ImperiumTexto bytesDe: self fonteCompleta).
	^umCaminho! !

!ImperiumLisp methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'ImperiumLisp: '; print: chamadas; nextPutAll: (chamadas = 1 ifTrue: [' chamada, '] ifFalse: [' chamadas, ']); print: linhas size; nextPutAll: ' linhas'! !

!ImperiumLisp methodsFor: 'livre'!
cru: umTexto
	"LISP escrito à mão; comentários e linhas em branco saem. Fechado em (progn ... (princ)) para o retorno não colar na mensagem"
	| ls |
	ls := self class tiraComentarios: umTexto.
	ls isEmpty ifTrue: [^self].
	self balanceado: ls texto: umTexto.
	chamadas := chamadas + 1.
	linhas add: '(progn'.
	linhas addAll: ls.
	linhas add: '(princ))'! !

!ImperiumLisp methodsFor: 'livre'!
balanceado: ls texto: umTexto
	"Parêntese ou aspas sem par deixariam o console esperando: erro antes de rodar"
	| n dentro esc |
	n := 0. dentro := false. esc := false.
	ls do: [:l | l do: [:c |
		dentro
			ifTrue: [esc ifTrue: [esc := false] ifFalse: [
				c = $\ ifTrue: [esc := true].
				c = $" ifTrue: [dentro := false]]]
			ifFalse: [
				c = $" ifTrue: [dentro := true].
				c = $( ifTrue: [n := n + 1].
				c = $) ifTrue: [n := n - 1. n < 0 ifTrue: [^ImperiumErro signal: 'ImperiumLisp: parêntese a mais em ' , (ImperiumTexto corta: umTexto em: 80)]]]]].
	(n > 0 or: [dentro]) ifTrue: [^ImperiumErro signal: 'ImperiumLisp: parêntese ou aspas sem fechar em ' , (ImperiumTexto corta: umTexto em: 80)]! !

!ImperiumLisp methodsFor: 'livre'!
poe: umTexto
	chamadas := chamadas + 1.
	umTexto linesDo: [:l | linhas add: l]! !

!ImperiumLisp methodsFor: 'livre'!
chama: funcao com: partes
	"partes já em LISP"
	self poe: (String streamContents: [:ws |
		ws nextPut: $(; nextPutAll: funcao.
		partes do: [:p | ws nextPut: $ ; nextPutAll: p].
		ws nextPut: $)])! !

!ImperiumLisp methodsFor: 'livre'!
desenha: funcao com: partes
	espacoDefinido ifFalse: [self model].
	self chama: funcao com: partes! !

!ImperiumLisp methodsFor: 'espaco'!
model
	"Desenhar no Model (padrão do primeiro desenho)"
	espacoDefinido := true.
	linhas add: '(setvar "TILEMODE" 1)'! !

!ImperiumLisp methodsFor: 'espaco'!
layout: nome
	"Desenhar na folha (espaço do papel) do layout"
	espacoDefinido := true.
	linhas add: '(setvar "CTAB" ' , (self class texto: nome) , ')'; add: '(command "_.PSPACE")'! !

!ImperiumLisp methodsFor: 'camadas'!
camada: nome cor: aci
	self camada: nome cor: aci tipo: nil espessura: nil! !

!ImperiumLisp methodsFor: 'camadas'!
camada: nome cor: aci tipo: tipo espessura: mm
	"cor ACI 1 a 255; tipo de linha do acadiso.lin ou nil; espessura em mm ou nil. A camada fica corrente."
	(aci isInteger and: [aci between: 1 and: 255]) ifFalse: [^ImperiumErro signal: 'ImperiumLisp: cor ACI de 1 a 255, veio ' , aci printString].
	self chama: 'cav-camada' com: {self class texto: nome. self class inteiro: aci. self class textoOuNil: tipo.
		mm ifNil: ['nil'] ifNotNil: [self class real: mm]}! !

!ImperiumLisp methodsFor: 'camadas'!
corrente: nome
	self chama: 'cav-corrente' com: {self class texto: nome}! !

!ImperiumLisp methodsFor: 'camadas'!
moveCamada: de para: para
	"Resultado na linha @@MOVE-CAMADA de|para|n"
	self poe: '(cav-msg (strcat "MOVE-CAMADA " ' , (self class texto: de) , ' "|" ' , (self class texto: para) , ' "|" (itoa (cav-move-camada '
		, (self class texto: de) , ' ' , (self class texto: para) , '))))'! !

!ImperiumLisp methodsFor: 'desenho'!
pl: camada pontos: lista fechada: sim
	self desenha: 'cav-pl' com: {self class texto: camada. self class pontos: lista minimo: 2. sim == true ifTrue: ['T'] ifFalse: ['nil']}! !

!ImperiumLisp methodsFor: 'desenho'!
linha: camada de: p1 ate: p2
	self desenha: 'cav-linha' com: {self class texto: camada. '''' , (self class ponto: p1). '''' , (self class ponto: p2)}! !

!ImperiumLisp methodsFor: 'desenho'!
circulo: camada centro: c raio: r
	self desenha: 'cav-circulo' com: {self class texto: camada. '''' , (self class ponto: c). self class real: r}! !

!ImperiumLisp methodsFor: 'desenho'!
texto: camada em: p altura: h texto: s
	self texto: camada em: p altura: h texto: s rotacao: 0 estilo: nil! !

!ImperiumLisp methodsFor: 'desenho'!
texto: camada em: p altura: h texto: s rotacao: graus estilo: estilo
	"TEXT à esquerda; estilo nil = corrente"
	self desenha: 'cav-texto' com: {self class texto: camada. '''' , (self class ponto: p). self class real: h. self class texto: s.
		self class real: graus. self class textoOuNil: estilo}! !

!ImperiumLisp methodsFor: 'desenho'!
mtexto: camada em: p altura: h largura: larg texto: s
	"Quebra de linha do texto vira \P"
	| t |
	t := String streamContents: [:ws | | ant |
		s asString do: [:c |
			c codePoint = 13 ifTrue: [ws nextPutAll: '\P'] ifFalse: [
				c codePoint = 10 ifTrue: [ant = 13 ifFalse: [ws nextPutAll: '\P']] ifFalse: [ws nextPut: c]].
			ant := c codePoint]].
	self desenha: 'cav-mtexto' com: {self class texto: camada. '''' , (self class ponto: p). self class real: h. self class real: larg. self class texto: t}! !

!ImperiumLisp methodsFor: 'desenho'!
cota: camada de: p1 ate: p2 linha: p3
	self cota: camada de: p1 ate: p2 linha: p3 estilo: nil! !

!ImperiumLisp methodsFor: 'desenho'!
cota: camada de: p1 ate: p2 linha: p3 estilo: estilo
	"Cota alinhada p1-p2, linha de cota passando por p3. A camada precisa existir."
	self desenha: 'cav-cota' com: {self class texto: camada. self class textoOuNil: estilo. '''' , (self class ponto: p1). '''' , (self class ponto: p2). '''' , (self class ponto: p3)}! !

!ImperiumLisp methodsFor: 'desenho'!
bloco: nome camada: camada em: p escala: e rotacao: graus
	self desenha: 'cav-bloco' com: {self class texto: camada. self class texto: nome. '''' , (self class ponto: p). self class real: e. self class real: graus}! !

!ImperiumLisp methodsFor: 'desenho'!
hachura: camada padrao: padrao escala: e pontos: lista
	"padrao 'SOLID' ou nome do .pat"
	self desenha: 'cav-hachura' com: {self class texto: camada. self class texto: padrao. self class real: e. self class pontos: lista minimo: 3}! !

!ImperiumLisp methodsFor: 'edicao'!
trocaTexto: handle por: novo
	self chama: 'cav-troca-texto' com: {self class texto: handle. self class texto: novo}! !

!ImperiumLisp methodsFor: 'edicao'!
apaga: handle
	"Handle inexistente sai como @@ERRO"
	| h |
	h := self class texto: handle.
	self poe: '(if (not (cav-apaga ' , h , ')) (cav-msg (strcat "ERRO handle " ' , h , ' " não existe")))'! !

!ImperiumLisp methodsFor: 'edicao'!
moveHandles: lista dx: dx dy: dy
	"Só entidades do Model. Resultado em @@MOVE-H n de total"
	self model.
	self poe: '(cav-msg (strcat "MOVE-H " (itoa (cav-move-h ' , (self class textos: lista) , ' ' , (self class real: dx) , ' ' , (self class real: dy)
		, ')) " de ' , lista size printString , '"))'! !

!ImperiumLisp methodsFor: 'conjunto'!
georref: graus escala: e tx: tx ty: ty
	"p' = escala * R(graus) * p + t, no Model inteiro"
	self chama: 'cav-georref' com: ({graus. e. tx. ty} collect: [:n | self class real: n])! !

!ImperiumLisp methodsFor: 'conjunto'!
xrefSobrepor: caminho em: p escala: e
	self chama: 'cav-xref-sobrepor' com: {self class caminho: caminho. '''' , (self class ponto: p). self class real: e}! !

!ImperiumLisp methodsFor: 'conjunto'!
insereDwg: caminho em: p
	self chama: 'cav-insere-dwg' com: {self class caminho: caminho. '''' , (self class ponto: p)}! !

!ImperiumLisp methodsFor: 'conjunto'!
limpa
	self chama: 'cav-limpa' com: #()! !

!ImperiumLisp methodsFor: 'conjunto'!
mono
	"Só em cópia para plotar"
	self chama: 'cav-mono' com: #()! !

!ImperiumLisp methodsFor: 'consulta'!
contaCamadas
	self chama: 'cav-conta-camadas' com: #()! !

!ImperiumLisp methodsFor: 'consulta'!
var: nomes
	"Um nome ou uma lista: @@VAR nome=valor"
	self poe: '(progn (cav-var ' , (self class textos: (nomes isString ifTrue: [{nomes}] ifFalse: [nomes])) , ') (princ))'! !

!ImperiumLisp methodsFor: 'consulta'!
msg: texto
	self chama: 'cav-msg' com: {self class texto: texto}! !
