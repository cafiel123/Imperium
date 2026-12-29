'Imperium-Revit-Projeto: elaboração de projeto no Revit em mensagens curtas (metro no modelo, milímetro na folha). Cada mensagem vira uma linha de C# na fila; aplica manda tudo numa transação só. Requer Imperium-Revit-Vivo. 27/12/2026.'!

Object subclass: #ImperiumRevitProjeto
	instanceVariableNames: 'revit fila caminho titulo base topo niveis peitoril folha'
	classVariableNames: 'Atual'
	poolDictionaries: ''
	category: 'Imperium-Revit'!

!ImperiumRevitProjeto commentStamp: '27/Dec/2026' prior: 0!
Projeto no Revit aberto. As mensagens de modelar só enfileiram; ensaia, aplica, foto:, conferencia, quantidades, salva e pdf: falam com o Revit.
	p := ImperiumRevitProjeto novo: 'C:\x\CASA.rvt'.
	p nivel: 'Térreo' cota: 0; nivel: 'Cobertura' cota: 2.8; paredes: 'ext' contorno: {0@0. 6@0. 6@4. 0@4} esp: 0.15; aplica.
	ImperiumRevitProjeto atual   (na chamada seguinte)
Chaves: a do primeiro argumento ('ext/1' = lado do 1º ao 2º ponto); porta/P1, janela/J1, ambiente/NOME, vista/NOME, folha/NUMERO.
Repetir uma mensagem com o mesmo rótulo troca a linha na fila; aplicar de novo só altera o que mudou.!

!ImperiumRevitProjeto class methodsFor: 'criacao'!
modeloPadrao
	"Template de arquitetura em português do Revit 2025"
	^'C:\ProgramData\Autodesk\RVT 2025\Templates\Portuguese\DefaultBRAPTB.rte'! !

!ImperiumRevitProjeto class methodsFor: 'criacao'!
novo: caminhoRvt
	^self novo: caminhoRvt modelo: self modeloPadrao porCima: false! !

!ImperiumRevitProjeto class methodsFor: 'criacao'!
novo: caminhoRvt modelo: rte porCima: umBooleano
	"Arquivo novo pelo template, já salvo e ativo, em metros. Recusa caminho que já existe, a menos que porCima."
	| p |
	p := self new.
	p caminho: caminhoRvt.
	p revit novo: caminhoRvt modelo: rte porCima: umBooleano.
	p unidades: 'm'.
	^Atual := p! !

!ImperiumRevitProjeto class methodsFor: 'criacao'!
abre: caminhoRvt
	| p |
	p := self new.
	p caminho: caminhoRvt.
	p revit abre: caminhoRvt.
	^Atual := p! !

!ImperiumRevitProjeto class methodsFor: 'criacao'!
aberto
	"Sobre o documento que está ativo no Revit."
	| p c |
	p := self new.
	c := p revit estado at: 'path' ifAbsent: [nil].
	(c notNil and: [c notEmpty]) ifTrue: [p caminho: c].
	^Atual := p! !

!ImperiumRevitProjeto class methodsFor: 'criacao'!
atual
	^Atual ifNil: [ImperiumRevitErro signal: 'nenhum projeto: use novo:, abre: ou aberto']! !

!ImperiumRevitProjeto class methodsFor: 'geometria'!
desloca: pontos por: d
	"Polígono com os lados deslocados d para dentro (d > 0) ou para fora (d < 0); vale para qualquer sentido de giro."
	| n area sinal |
	n := pontos size.
	area := 0.
	pontos withIndexDo: [:p :i | | q | q := pontos at: i \\ n + 1. area := area + (p x * q y) - (q x * p y)].
	area = 0 ifTrue: [^ImperiumRevitErro signal: 'contorno sem área'].
	sinal := area sign.
	^(1 to: n) collect: [:i | | a b c u v k |
		a := pontos at: i - 2 \\ n + 1. b := pontos at: i. c := pontos at: i \\ n + 1.
		u := self normal: a ate: b. v := self normal: b ate: c.
		k := 1 + (u x * v x) + (u y * v y).
		k abs < 1.0e-6 ifTrue: [ImperiumRevitErro signal: 'contorno com volta de 180 graus no ponto ' , b printString].
		b + (u + v * (d * sinal / k))]! !

!ImperiumRevitProjeto class methodsFor: 'geometria'!
normal: a ate: b
	"normal unitária à esquerda de a para b"
	| dx dy r |
	dx := (b x - a x) asFloat. dy := (b y - a y) asFloat. r := (dx * dx + (dy * dy)) sqrt.
	r = 0 ifTrue: [^ImperiumRevitErro signal: 'dois pontos iguais no contorno: ' , a printString].
	^(dy negated / r) @ (dx / r)! !

!ImperiumRevitProjeto class methodsFor: 'geometria'!
horario: pontos
	"true se o contorno gira no sentido horário"
	| s n |
	n := pontos size. s := 0.
	pontos withIndexDo: [:p :i | | q | q := pontos at: i \\ n + 1. s := s + (p x * q y) - (q x * p y)].
	^s < 0! !

!ImperiumRevitProjeto methodsFor: 'acesso'!
revit
	^revit ifNil: [ImperiumRevitVivo padrao]! !

!ImperiumRevitProjeto methodsFor: 'acesso'!
revit: umCliente
	revit := umCliente! !

!ImperiumRevitProjeto methodsFor: 'acesso'!
caminho
	^caminho! !

!ImperiumRevitProjeto methodsFor: 'acesso'!
caminho: c
	caminho := c.
	titulo := (c findTokens: '\/') last.
	(titulo asLowercase endsWith: '.rvt') ifTrue: [titulo := titulo copyFrom: 1 to: titulo size - 4]! !

!ImperiumRevitProjeto methodsFor: 'acesso'!
fila
	"pares rótulo -> C#"
	^fila ifNil: [fila := OrderedCollection new]! !

!ImperiumRevitProjeto methodsFor: 'printing'!
printOn: s
	s nextPutAll: 'ImperiumRevitProjeto '; nextPutAll: (titulo ifNil: ['(sem arquivo)']); nextPutAll: ', '; print: self fila size; nextPutAll: ' na fila'! !

!ImperiumRevitProjeto methodsFor: 'fila'!
linha: rotulo codigo: cs
	"Enfileira uma linha de C#; o mesmo rótulo troca a que já está lá."
	| nova i |
	nova := rotulo -> cs.
	i := self fila findFirst: [:a | a key = rotulo].
	i = 0 ifTrue: [fila add: nova] ifFalse: [fila at: i put: nova]! !

!ImperiumRevitProjeto methodsFor: 'fila'!
tira: rotulo
	fila := self fila reject: [:a | a key = rotulo]! !

!ImperiumRevitProjeto methodsFor: 'fila'!
descarta
	fila := nil! !

!ImperiumRevitProjeto methodsFor: 'fila'!
script
	"O C# da fila, uma linha por mensagem, com o fecho que devolve o resumo."
	^String streamContents: [:s |
		self fila do: [:a |
			s nextPutAll: 'Faz('; nextPutAll: (ImperiumCs texto: a key); nextPutAll: ', () => { '; nextPutAll: a value; nextPutAll: '; });'; nextPut: Character lf].
		s nextPutAll: 'Fecho()']! !

!ImperiumRevitProjeto methodsFor: 'fila'!
aplica
	^self aplica: 'projeto'! !

!ImperiumRevitProjeto methodsFor: 'fila'!
aplica: nome
	"Manda a fila numa transação. Deu certo: a fila esvazia. Deu erro: nada fica no modelo e a fila continua; mande de novo só a mensagem errada (mesmo rótulo) e aplique."
	| r |
	self fila isEmpty ifTrue: [^ImperiumCru de: 'nada na fila'].
	(self fila anySatisfy: [:a | a value includesSubString: 'EtiquetaAberturas(']) ifTrue: [self revit consultar: 'PreparaEtiquetas()'].	"carrega família: não cabe dentro da transação"
	r := self revit confere: (self revit roda: self script tx: nome).
	fila := nil.
	^r! !

!ImperiumRevitProjeto methodsFor: 'fila'!
ensaia
	"Roda a fila, devolve o que mudaria e desfaz; a fila continua."
	self fila isEmpty ifTrue: [^ImperiumCru de: 'nada na fila'].
	^self revit ensaiar: self script! !

!ImperiumRevitProjeto methodsFor: 'fila'!
emDia
	"Antes de ler ou exportar: aplica o que estiver na fila."
	self fila isEmpty ifFalse: [self aplica]! !

!ImperiumRevitProjeto methodsFor: 'privado'!
nivelCs: nome
	nome ifNil: [^ImperiumRevitErro signal: 'diga antes os níveis (nivel:cota:) ou pavimento:ate:'].
	^'Lv(' , (ImperiumCs texto: nome) , ')'! !

!ImperiumRevitProjeto methodsFor: 'privado'!
vistaCs: nome
	^'_vista(' , (ImperiumCs texto: nome) , ')'! !

!ImperiumRevitProjeto methodsFor: 'privado'!
plantaCs: nome
	^'(ViewPlan)' , (self vistaCs: nome)! !

!ImperiumRevitProjeto methodsFor: 'privado'!
folhaCs: numero
	^'(ViewSheet)K(' , (ImperiumCs texto: 'folha/' , numero) , ')'! !

!ImperiumRevitProjeto methodsFor: 'privado'!
folhaAtual
	^folha ifNil: [ImperiumRevitErro signal: 'diga antes a folha (folha:nome:formato:)']! !

!ImperiumRevitProjeto methodsFor: 'projeto'!
unidades: u
	"'m', 'cm' ou 'mm', com vírgula decimal"
	self linha: 'unidades' codigo: 'Unidades(' , (ImperiumCs texto: u) , ')'! !

!ImperiumRevitProjeto methodsFor: 'projeto'!
dados: pares
	"Informações do projeto: {'obra'. 'CASA'. 'cliente'. '…'}. Aceita obra, cliente, numero, data, autor, endereco, situacao ou o nome do parâmetro na tela."
	| de lista |
	de := Dictionary new.
	#('obra' 'PROJECT_NAME' 'cliente' 'CLIENT_NAME' 'numero' 'PROJECT_NUMBER' 'data' 'PROJECT_ISSUE_DATE' 'autor' 'PROJECT_AUTHOR' 'endereco' 'PROJECT_ADDRESS' 'situacao' 'PROJECT_STATUS')
		pairsDo: [:a :b | de at: a put: b].
	lista := OrderedCollection new.
	1 to: pares size by: 2 do: [:i | lista add: (de at: (pares at: i) ifAbsent: [pares at: i]); add: (pares at: i + 1) asString].
	self linha: 'dados' codigo: 'Campos(doc.ProjectInformation, ' , (ImperiumCs textos: lista) , ')'! !

!ImperiumRevitProjeto methodsFor: 'projeto'!
nivel: nome cota: metros
	"O 1º nível dito vira a base das paredes e o 2º, o topo (muda com pavimento:ate:). Aproveita o nível do template em vez de duplicar."
	niveis ifNil: [niveis := Dictionary new].
	niveis at: nome put: metros.
	base ifNil: [base := nome] ifNotNil: [(topo isNil and: [nome ~= base]) ifTrue: [topo := nome]].
	self linha: 'nivel ' , nome codigo: 'UpPavimento(' , (ImperiumCs texto: 'nivel/' , nome) , ', ' , (ImperiumCs texto: nome) , ', ' , (ImperiumCs cm: metros) , ')'! !

!ImperiumRevitProjeto methodsFor: 'projeto'!
pavimento: umNivel ate: outroNivel
	"nível de base e de topo do que vier a seguir"
	base := umNivel. topo := outroNivel! !

!ImperiumRevitProjeto methodsFor: 'projeto'!
apagaNiveisSobrando
	self linha: 'niveis sobrando' codigo: 'ApagaNiveisSobrando()'! !

!ImperiumRevitProjeto methodsFor: 'projeto'!
codigo: cs rotulo: rotulo
	"Qualquer C# (biblioteca inteira à mão), na mesma fila e transação."
	self linha: rotulo codigo: cs! !

!ImperiumRevitProjeto methodsFor: 'modelo'!
parede: k de: a ate: b esp: e
	"Pelo eixo, da base ao topo. O lado de fora fica à esquerda de quem vai de a para b."
	self parede: k de: a ate: b esp: e altura: nil tipo: nil! !

!ImperiumRevitProjeto methodsFor: 'modelo'!
parede: k de: a ate: b esp: e altura: h tipo: rx
	"h nil = até o nível de topo; rx = regex do tipo de parede (nil = genérica com a espessura e)"
	self linha: 'parede ' , k codigo: 'UpParede(' , (ImperiumCs texto: k) , ', ' , (ImperiumCs cmPonto: a) , ', ' , (ImperiumCs cmPonto: b) , ', ' , (ImperiumCs cm: (e ifNil: [0])) , ', ' , (self nivelCs: base) , ', ' ,
		(h ifNil: [self nivelCs: topo] ifNotNil: ['null']) , ', ' , (ImperiumCs cm: (h ifNil: [0])) , ', ' , (ImperiumCs texto: rx) , ')'! !

!ImperiumRevitProjeto methodsFor: 'modelo'!
paredes: k contorno: pontos esp: e
	"Paredes pelas faces EXTERNAS do contorno. O lado do ponto i ao i+1 tem a chave k/i."
	self paredes: k contorno: pontos esp: e tipo: nil! !

!ImperiumRevitProjeto methodsFor: 'modelo'!
paredes: k contorno: pontos esp: e tipo: rx
	| eixo n gira |
	eixo := self class desloca: pontos por: e / 2.
	n := pontos size.
	gira := self class horario: pontos.
	1 to: n do: [:i | | a b |
		a := eixo at: i. b := eixo at: i \\ n + 1.
		gira
			ifTrue: [self parede: k , '/' , i printString de: a ate: b esp: e altura: nil tipo: rx]
			ifFalse: [self parede: k , '/' , i printString de: b ate: a esp: e altura: nil tipo: rx]]! !

!ImperiumRevitProjeto methodsFor: 'modelo'!
porta: marca em: parede ponto: p medida: larguraPorAltura
	self porta: marca em: parede ponto: p medida: larguraPorAltura abre: nil dobradica: nil tipo: nil! !

!ImperiumRevitProjeto methodsFor: 'modelo'!
porta: marca em: parede ponto: p medida: larguraPorAltura abre: q
	"q = ponto qualquer do lado para onde a folha gira"
	self porta: marca em: parede ponto: p medida: larguraPorAltura abre: q dobradica: nil tipo: nil! !

!ImperiumRevitProjeto methodsFor: 'modelo'!
porta: marca em: parede ponto: p medida: larguraPorAltura abre: q dobradica: d tipo: rx
	"parede = chave; p = centro do vão (cai no eixo da parede); d = ponto do lado das dobradiças; rx = regex de 'Família : Tipo'"
	self linha: 'porta ' , marca codigo: (self abertura: 'OST_Doors' chave: 'porta/' , marca parede: parede ponto: p medida: larguraPorAltura peitoril: 0 marca: marca abre: q dobradica: d tipo: rx)! !

!ImperiumRevitProjeto methodsFor: 'modelo'!
janela: marca em: parede ponto: p medida: larguraPorAltura peitoril: h
	self janela: marca em: parede ponto: p medida: larguraPorAltura peitoril: h tipo: nil! !

!ImperiumRevitProjeto methodsFor: 'modelo'!
janela: marca em: parede ponto: p medida: larguraPorAltura peitoril: h tipo: rx
	peitoril := (peitoril ifNil: [0]) max: h.
	self linha: 'janela ' , marca codigo: (self abertura: 'OST_Windows' chave: 'janela/' , marca parede: parede ponto: p medida: larguraPorAltura peitoril: h marca: marca abre: nil dobradica: nil tipo: rx)! !

!ImperiumRevitProjeto methodsFor: 'privado'!
abertura: cat chave: k parede: parede ponto: p medida: m peitoril: h marca: marca abre: q dobradica: d tipo: rx
	^'UpAbertura(' , (ImperiumCs texto: k) , ', BuiltInCategory.' , cat , ', ' , (ImperiumCs texto: parede) , ', ' , (ImperiumCs cmPonto: p) , ', ' , (ImperiumCs cmPonto: m) , ', ' , (ImperiumCs cm: h) , ', ' , (ImperiumCs texto: marca) , ', ' ,
		(ImperiumCs texto: (rx ifNil: ['.'])) , ', null, ' , (ImperiumCs parOuNulo: q) , ', ' , (ImperiumCs parOuNulo: d) , ')'! !

!ImperiumRevitProjeto methodsFor: 'modelo'!
piso: k contorno: pontos esp: e
	"no nível de base, face de cima no nível"
	self piso: k contorno: pontos esp: e nivel: base desloca: 0 estrutural: false! !

!ImperiumRevitProjeto methodsFor: 'modelo'!
laje: k contorno: pontos esp: e beiral: b
	"no nível de topo, face de cima no nível, com o contorno b para fora"
	self piso: k contorno: (self class desloca: pontos por: b negated) esp: e nivel: topo desloca: 0 estrutural: true! !

!ImperiumRevitProjeto methodsFor: 'modelo'!
piso: k contorno: pontos esp: e nivel: n desloca: z estrutural: umBooleano
	"z = face de cima acima (+) ou abaixo (-) do nível"
	self linha: 'piso ' , k codigo: 'UpPisoEsp(' , (ImperiumCs texto: k) , ', ' , (ImperiumCs pontos: pontos) , ', ' , (ImperiumCs cm: e) , ', ' , (self nivelCs: n) , ', ' , (ImperiumCs cm: z) , ', ' , (ImperiumCs de: umBooleano) , ')'! !

!ImperiumRevitProjeto methodsFor: 'modelo'!
une: laje com: prefixo
	"A laje corta as paredes com o prefixo (tira do 3D e do corte a linha da parede dentro da laje; a área da parede cai a espessura da laje)."
	self linha: 'une ' , laje , ' ' , prefixo codigo: 'UneParedes(' , (ImperiumCs texto: laje) , ', ' , (ImperiumCs texto: prefixo) , ')'! !

!ImperiumRevitProjeto methodsFor: 'modelo'!
ambiente: nome em: p
	self ambiente: nome em: p numero: nil! !

!ImperiumRevitProjeto methodsFor: 'modelo'!
ambiente: nome em: p numero: n
	self linha: 'ambiente ' , nome codigo: 'UpAmbiente(' , (ImperiumCs texto: 'ambiente/' , nome) , ', ' , (ImperiumCs cmPonto: p) , ', ' , (ImperiumCs texto: nome) , ', ' , (self nivelCs: base) , ', ' , (ImperiumCs texto: n) , ')'! !

!ImperiumRevitProjeto methodsFor: 'modelo'!
apaga: prefixo
	"Apaga o que tem chave com esse prefixo ('porta/P1', 'ext/', 'cota/')."
	self linha: 'apaga ' , prefixo codigo: 'Del(' , (ImperiumCs texto: prefixo) , ')'! !

!ImperiumRevitProjeto methodsFor: 'vistas'!
planta: nome escala: e
	"Do nível de base, recortada no modelo com margem para as cotas. O plano de corte sobe sozinho acima do peitoril mais alto (janela acima do corte não aparece)."
	self planta: nome nivel: base escala: e corte: (1.2 max: (peitoril ifNil: [0]) + 0.1) margem: 40! !

!ImperiumRevitProjeto methodsFor: 'vistas'!
planta: nome nivel: n escala: e corte: h margem: mm
	self linha: 'planta ' , nome codigo: 'UpPlantaA(' , (ImperiumCs texto: 'vista/' , nome) , ', ' , (self nivelCs: n) , ', ' , (ImperiumCs texto: nome) , ', ' , (ImperiumCs de: e) , ', ' , (ImperiumCs cm: h) , ', ' , (ImperiumCs de: mm) , ')'! !

!ImperiumRevitProjeto methodsFor: 'vistas'!
corte: nome de: a ate: b escala: e
	"a fica à esquerda da vista; olha para a esquerda de quem vai de a para b; altura = a do modelo. A linha se alonga sozinha até a marca sair das cotas."
	self linha: 'corte ' , nome codigo: 'UpCorteA(' , (ImperiumCs texto: 'vista/' , nome) , ', ' , (ImperiumCs cmPonto: a) , ', ' , (ImperiumCs cmPonto: b) , ', ' , (ImperiumCs texto: nome) , ', ' , (ImperiumCs de: e) , ')'! !

!ImperiumRevitProjeto methodsFor: 'vistas'!
fachada: lado nome: nome escala: e
	"lado: #sul #norte #leste #oeste (a fachada vista de fora)"
	(#(sul norte leste oeste) includes: lado asSymbol) ifFalse: [^ImperiumRevitErro signal: 'lado desconhecido: ' , lado].
	self linha: 'fachada ' , nome codigo: 'UpFachada(' , (ImperiumCs texto: 'vista/' , nome) , ', ' , (ImperiumCs texto: lado) , ', ' , (ImperiumCs texto: nome) , ', ' , (ImperiumCs de: e) , ')'! !

!ImperiumRevitProjeto methodsFor: 'vistas'!
perspectiva: nome escala: e
	self perspectiva: nome escala: e azimute: 300 elevacao: 30! !

!ImperiumRevitProjeto methodsFor: 'vistas'!
perspectiva: nome escala: e azimute: a elevacao: h
	"Isométrica sombreada; a = de onde se olha, em graus (0 leste, 90 norte, 270 sul); h = graus acima do horizonte. Só vale na criação."
	self linha: 'perspectiva ' , nome codigo: 'Up3D(' , (ImperiumCs texto: 'vista/' , nome) , ', ' , (ImperiumCs texto: nome) , ', ' , (ImperiumCs de: e) , ', ' , (ImperiumCs de: a) , ', ' , (ImperiumCs de: h) , ')'! !

!ImperiumRevitProjeto methodsFor: 'anotacao'!
etiquetas: planta
	"Nome e área nos ambientes; marca nas portas e janelas."
	self linha: 'etiquetas ' , planta codigo: 'EtiquetaAmbientes(' , (self plantaCs: planta) , '); EtiquetaAberturas(' , (self plantaCs: planta) , ')'! !

!ImperiumRevitProjeto methodsFor: 'anotacao'!
cotas: planta
	"Por fora, nos quatro lados (vãos, paredes, total), e as medidas livres de cada ambiente."
	self cotasExternas: planta lados: #(sul norte leste oeste); cotasInternas: planta! !

!ImperiumRevitProjeto methodsFor: 'anotacao'!
cotasExternas: planta lados: lados
	self cotasExternas: planta lados: lados linhas: 'vaos,paredes,total'! !

!ImperiumRevitProjeto methodsFor: 'anotacao'!
cotasExternas: planta lados: lados linhas: quais
	"quais: 'vaos,paredes,total' ou parte; a 1ª fica a 15 mm de papel da parede, as outras a cada 7 mm"
	lados do: [:l | self linha: 'cotas ' , planta , ' ' , l codigo: 'CotasExternas(' , (self plantaCs: planta) , ', ' , (ImperiumCs texto: l) , ', ' , (ImperiumCs texto: quais) , ')']! !

!ImperiumRevitProjeto methodsFor: 'anotacao'!
cotasInternas: planta
	self cotasInternas: planta fx: 0.1 fy: 0.88! !

!ImperiumRevitProjeto methodsFor: 'anotacao'!
cotasInternas: planta fx: fx fy: fy
	"fy = altura da linha da largura dentro do ambiente (0 embaixo, 1 em cima); fx = posição da linha do comprimento (0 à esquerda)"
	self linha: 'cotas internas ' , planta codigo: 'CotasInternas(' , (self plantaCs: planta) , ', ' , (ImperiumCs de: fx) , ', ' , (ImperiumCs de: fy) , ')'! !

!ImperiumRevitProjeto methodsFor: 'anotacao'!
cota: k na: planta em: p sentido: xOuY
	"Uma cota livre entre as faces de parede que cercam p; a linha passa por p. sentido: #x ou #y"
	self linha: 'cota ' , k codigo: 'CotaLivre(' , (ImperiumCs texto: 'cota/' , planta , '/' , k) , ', ' , (self plantaCs: planta) , ', ' , (ImperiumCs cmPonto: p) , ', ' , (ImperiumCs texto: xOuY) , ')'! !

!ImperiumRevitProjeto methodsFor: 'anotacao'!
cotasCorte: corte em: p
	"Pé-direito (piso à laje) e cotas de nível no ponto p da planta."
	self linha: 'cotas corte ' , corte codigo: 'CotaCorte(' , (ImperiumCs texto: 'cota/' , corte) , ', (ViewSection)' , (self vistaCs: corte) , ', ' , (ImperiumCs cmPonto: p) , ')'! !

!ImperiumRevitProjeto methodsFor: 'anotacao'!
texto: k na: vista em: p diz: t altura: mm
	"p em metros no modelo"
	self linha: 'texto ' , k codigo: 'UpTexto(' , (ImperiumCs texto: 'texto/' , vista , '/' , k) , ', ' , (self vistaCs: vista) , ', P(' , (ImperiumCs cmPonto: p) , '), ' , (ImperiumCs texto: t) , ', TipoTexto(' , (ImperiumCs de: mm) , '))'! !

!ImperiumRevitProjeto methodsFor: 'tabelas'!
tabelaAmbientes: nome
	self linha: 'tabela ' , nome codigo: 'TabelaAmbientes(' , (ImperiumCs texto: 'vista/' , nome) , ', ' , (ImperiumCs texto: nome) , ')'! !

!ImperiumRevitProjeto methodsFor: 'tabelas'!
tabelaPortas: nome
	"marca, tipo, largura, altura e quantidade"
	self linha: 'tabela ' , nome codigo: 'TabelaEsquadrias(' , (ImperiumCs texto: 'vista/' , nome) , ', BuiltInCategory.OST_Doors, ' , (ImperiumCs texto: nome) , ')'! !

!ImperiumRevitProjeto methodsFor: 'tabelas'!
tabelaJanelas: nome
	self linha: 'tabela ' , nome codigo: 'TabelaEsquadrias(' , (ImperiumCs texto: 'vista/' , nome) , ', BuiltInCategory.OST_Windows, ' , (ImperiumCs texto: nome) , ')'! !

!ImperiumRevitProjeto methodsFor: 'tabelas'!
tabela: nome categoria: cat campos: campos ordem: ordem totais: totais
	"cat = nome do BuiltInCategory sem OST_ ('Walls'); campos na ordem das colunas; 'Área|Area' = o primeiro que existir"
	self linha: 'tabela ' , nome codigo: 'UpTabelaF(' , (ImperiumCs texto: 'vista/' , nome) , ', BuiltInCategory.OST_' , cat , ', ' , (ImperiumCs texto: nome) , ', ' , (ImperiumCs textos: campos) , ', ' , (ImperiumCs textos: ordem) , ', false, ' , (ImperiumCs textos: totais) , ', ' , (ImperiumCs de: totais notNil) , ')'! !

!ImperiumRevitProjeto methodsFor: 'folha'!
folha: numero nome: nome formato: f
	"Formato 'A0' a 'A4': usa a margem do modelo com esse formato no nome ou faz uma simples, com quadro de carimbo. As mensagens seguintes valem para esta folha."
	folha := numero.
	self linha: 'folha ' , numero codigo: 'UpFolhaF(' , (ImperiumCs texto: 'folha/' , numero) , ', ' , (ImperiumCs texto: numero) , ', ' , (ImperiumCs texto: nome) , ', ' , (ImperiumCs texto: f) , ')'! !

!ImperiumRevitProjeto methodsFor: 'folha'!
poe: vista em: p
	"p = centro da vista em mm, a partir do canto inferior esquerdo do papel; tabela: canto superior esquerdo"
	self linha: 'poe ' , vista codigo: 'Poe(' , (self folhaCs: self folhaAtual) , ', ' , (self vistaCs: vista) , ', ' , (ImperiumCs de: p x) , ', ' , (ImperiumCs de: p y) , ')'! !

!ImperiumRevitProjeto methodsFor: 'folha'!
carimbo: pares
	"Quadro da margem feita aqui: {'obra'. '…'. 'titulo'. '…'. 'rev'. 'R00'. 'escala'. '1:50'. 'data'. '…'. 'autor'. '…'. 'formato'. 'A2'}"
	| d s ruim |
	d := Dictionary new.
	1 to: pares size by: 2 do: [:i | d at: (pares at: i) put: (pares at: i + 1) asString].
	ruim := d keys detect: [:k | (#('obra' 'titulo' 'folha' 'rev' 'escala' 'data' 'autor' 'formato') includes: k) not] ifNone: [nil].
	ruim ifNotNil: [^ImperiumRevitErro signal: 'campo de carimbo desconhecido: ' , ruim].
	d at: 'folha' ifAbsentPut: [self folhaAtual].
	s := String streamContents: [:w | #('obra' 'titulo' 'folha' 'rev' 'escala' 'data' 'autor' 'formato') do: [:c | w nextPutAll: ', '; nextPutAll: (ImperiumCs texto: (d at: c ifAbsent: [nil]))]].
	self linha: 'carimbo ' , self folhaAtual codigo: 'Carimbo(' , (ImperiumCs texto: 'carimbo/' , self folhaAtual) , ', ' , (self folhaCs: self folhaAtual) , s , ')'! !

!ImperiumRevitProjeto methodsFor: 'folha'!
camposDaFolha: pares
	"Parâmetros da folha e da margem do template, pelo nome na tela ou do BuiltInParameter ('SHEET_DRAWN_BY')."
	self linha: 'campos ' , self folhaAtual codigo: 'Campos(' , (self folhaCs: self folhaAtual) , ', ' , (ImperiumCs textos: pares) , ')'! !

!ImperiumRevitProjeto methodsFor: 'folha'!
revisao: descricao data: d
	self linha: 'revisao ' , self folhaAtual codigo: 'UpRevisao(' , (self folhaCs: self folhaAtual) , ', ' , (ImperiumCs texto: descricao) , ', ' , (ImperiumCs texto: d) , ')'! !

!ImperiumRevitProjeto methodsFor: 'ler'!
conferencia
	"Retângulo de cada vista e tabela da folha, em mm, com FORA DA MARGEM e SOBREPOE quando houver."
	self emDia.
	^ImperiumCru de: ((self revit consultar: 'ConfereFolha(' , (self folhaCs: self folhaAtual) , ')') inject: '' into: [:a :b | a isEmpty ifTrue: [b] ifFalse: [a , (String with: Character lf) , b]])! !

!ImperiumRevitProjeto methodsFor: 'ler'!
tipos: rx
	"Famílias e tipos do modelo: 'porta', 'A2', 'Parede | Gen'"
	self emDia.
	^self revit consultar: 'Tipos(' , (ImperiumCs texto: rx) , ')'! !

!ImperiumRevitProjeto methodsFor: 'ler'!
tabela: nome
	"A tabela como o Revit a mostra (ImperiumTabela)."
	| l |
	self emDia.
	l := (self revit consultar: 'LeTabela((ViewSchedule)' , (self vistaCs: nome) , ')') reject: [:x | x allSatisfy: [:c | c isNil or: [c isEmpty]]].
	l isEmpty ifTrue: [^ImperiumTabela colunas: #() linhas: #()].
	^ImperiumTabela colunas: l first asArray linhas: (l allButFirst collect: [:x | x asArray]) asArray! !

!ImperiumRevitProjeto methodsFor: 'ler'!
quantidades
	"grupo, item, quantidade, unidade, tirados do modelo"
	self emDia.
	^ImperiumTabela colunas: #('grupo' 'item' 'quantidade' 'unidade') linhas: ((self revit consultar: 'Quantidades()') collect: [:x | x asArray]) asArray! !

!ImperiumRevitProjeto methodsFor: 'ler'!
quantidadesEm: csv
	"Grava as quantidades em CSV com ; e vírgula decimal (UTF-8); troca o arquivo se já existir."
	| t s |
	t := self quantidades.
	s := String streamContents: [:w |
		w nextPutAll: 'grupo;item;quantidade;unidade'; nextPut: Character lf.
		t linhas do: [:l |
			l withIndexDo: [:c :i |
				i > 1 ifTrue: [w nextPut: $;].
				w nextPutAll: (c isNumber ifTrue: [(ImperiumCs num: c casas: 3) copyReplaceAll: '.' with: ','] ifFalse: [c asString copyReplaceAll: ';' with: ','])].
			w nextPut: Character lf]].
	(ImperiumArquivo em: csv) gravar: s substituindo: true.
	^ImperiumCru de: t linhas size printString , ' linhas em ' , csv! !

!ImperiumRevitProjeto methodsFor: 'ler'!
foto: vista
	self emDia.
	^self revit foto: vista px: 1400! !

!ImperiumRevitProjeto methodsFor: 'ler'!
niveis
	self emDia.
	^((self revit comando: 'levels' pares: #()) at: 'levels') collect: [:l | (l at: 'name') -> (l at: 'elev_cm')]! !

!ImperiumRevitProjeto methodsFor: 'arquivo'!
salva
	self emDia.
	^self revit salva: titulo! !

!ImperiumRevitProjeto methodsFor: 'arquivo'!
pdf: arquivo
	"A folha atual em PDF; recusa arquivo que já existe."
	^self pdf: {self folhaAtual} em: arquivo porCima: false! !

!ImperiumRevitProjeto methodsFor: 'arquivo'!
pdf: numeros em: arquivo porCima: umBooleano
	"Folhas num PDF só. Answer o caminho gerado."
	| pasta nome r |
	(umBooleano not and: [arquivo asFileEntry exists]) ifTrue: [^ImperiumRevitErro signal: 'recusado: ' , arquivo , ' já existe (porCima: true para trocar)'].
	self emDia.
	nome := (arquivo findTokens: '\/') last.
	pasta := arquivo copyFrom: 1 to: arquivo size - nome size - 1.
	(nome asLowercase endsWith: '.pdf') ifTrue: [nome := nome copyFrom: 1 to: nome size - 4].
	r := self revit consultar: 'ExportaPdf(new View[] { ' , (numeros inject: '' into: [:a :n | (a isEmpty ifTrue: [''] ifFalse: [a , ', ']) , (self folhaCs: n)]) , ' }, ' , (ImperiumCs texto: pasta) , ', ' , (ImperiumCs texto: nome) , ', true)'.
	arquivo asFileEntry exists ifFalse: [^ImperiumRevitErro signal: 'o Revit não gerou ' , arquivo , '; gerou: ' , r printString].
	^arquivo! !

!ImperiumRevitProjeto methodsFor: 'modelo'!
porta: k marcaDeTipo: t em: parede ponto: p medida: larguraPorAltura abre: q
	"Várias portas iguais: k = nome da peça (chave porta/k), t = código do tipo ('P1'), que vira tipo próprio com essa marca. A peça fica sem marca, para o Revit não acusar marca repetida."
	self porta: k marcaDeTipo: t em: parede ponto: p medida: larguraPorAltura abre: q dobradica: nil tipo: nil! !

!ImperiumRevitProjeto methodsFor: 'modelo'!
porta: k marcaDeTipo: t em: parede ponto: p medida: larguraPorAltura abre: q dobradica: d tipo: rx
	self linha: 'porta ' , k codigo: (self abertura: 'OST_Doors' chave: 'porta/' , k parede: parede ponto: p medida: larguraPorAltura peitoril: 0 marcaDeTipo: t abre: q dobradica: d tipo: rx)! !

!ImperiumRevitProjeto methodsFor: 'modelo'!
janela: k marcaDeTipo: t em: parede ponto: p medida: larguraPorAltura peitoril: h
	"Várias janelas iguais: k = nome da peça (chave janela/k), t = código do tipo ('J1')"
	self janela: k marcaDeTipo: t em: parede ponto: p medida: larguraPorAltura peitoril: h tipo: nil! !

!ImperiumRevitProjeto methodsFor: 'modelo'!
janela: k marcaDeTipo: t em: parede ponto: p medida: larguraPorAltura peitoril: h tipo: rx
	peitoril := (peitoril ifNil: [0]) max: h.
	self linha: 'janela ' , k codigo: (self abertura: 'OST_Windows' chave: 'janela/' , k parede: parede ponto: p medida: larguraPorAltura peitoril: h marcaDeTipo: t abre: nil dobradica: nil tipo: rx)! !

!ImperiumRevitProjeto methodsFor: 'privado'!
abertura: cat chave: k parede: parede ponto: p medida: m peitoril: h marcaDeTipo: t abre: q dobradica: d tipo: rx
	^'UpAbertura(' , (ImperiumCs texto: k) , ', BuiltInCategory.' , cat , ', ' , (ImperiumCs texto: parede) , ', ' , (ImperiumCs cmPonto: p) , ', ' , (ImperiumCs cmPonto: m) , ', ' , (ImperiumCs cm: h) , ', "", ' ,
		(ImperiumCs texto: (rx ifNil: ['.'])) , ', ' , (ImperiumCs texto: t) , ', ' , (ImperiumCs parOuNulo: q) , ', ' , (ImperiumCs parOuNulo: d) , ', ' , (ImperiumCs texto: t) , ')'! !

!ImperiumRevitProjeto methodsFor: 'modelo'!
calcada: k contorno: pontos largura: l esp: e
	"Piso em anel em volta do contorno, l metros para fora, no nível de base"
	self calcada: k contorno: pontos largura: l esp: e desloca: 0! !

!ImperiumRevitProjeto methodsFor: 'modelo'!
calcada: k contorno: pontos largura: l esp: e desloca: z
	"z = face de cima acima (+) ou abaixo (-) do nível de base: -0.05 = calçada 5 cm mais baixa"
	self piso: k contorno: (self class desloca: pontos por: l negated) furo: pontos esp: e nivel: base desloca: z! !

!ImperiumRevitProjeto methodsFor: 'modelo'!
piso: k contorno: pontos furo: dentro esp: e nivel: n desloca: z
	"Piso com um furo: o que fica entre o contorno de fora (pontos) e o de dentro. O de dentro não encosta no de fora."
	self linha: 'piso ' , k codigo: 'UpAnel(' , (ImperiumCs texto: k) , ', ' , (ImperiumCs pontos: pontos) , ', ' , (ImperiumCs pontos: dentro) , ', ' , (ImperiumCs cm: e) , ', ' , (self nivelCs: n) , ', ' , (ImperiumCs cm: z) , ')'! !

!ImperiumRevitProjeto methodsFor: 'vistas'!
linhasNivel: vista esquerda: mm1 direita: mm2
	"Linhas de nível do corte ou da fachada: quanto passam do desenho de cada lado, em mm de papel. corte: e fachada: já as deixam com 4 e 24; a cabeça fica à direita."
	self linha: 'linhas de nivel ' , vista codigo: 'LinhasNivel(' , (self vistaCs: vista) , ', ' , (ImperiumCs de: mm1) , ', ' , (ImperiumCs de: mm2) , ')'! !

!ImperiumRevitProjeto methodsFor: 'vistas'!
preencheCorte: vista
	"Cinza sólido no que a vista corta: paredes, pisos, lajes, telhados e estrutura. Vale para planta e corte."
	self preencheCorte: vista cinza: 200 padrao: nil! !

!ImperiumRevitProjeto methodsFor: 'vistas'!
preencheCorte: vista cinza: tom padrao: rx
	"tom 0 (preto) a 255 (branco); rx = regex do nome de um padrão de hachura do modelo ('diagonal'), nil = sólido"
	self linha: 'preenche corte ' , vista codigo: 'PreencheCorte(' , (self vistaCs: vista) , ', ' , (ImperiumCs de: tom) , ', ' , (ImperiumCs texto: rx) , ')'! !

!ImperiumRevitProjeto methodsFor: 'anotacao'!
etiquetasDeTipo: planta
	"Como etiquetas:, com a marca do TIPO nas portas e janelas (todas as portas P1 mostram P1)"
	self linha: 'etiquetas ' , planta codigo: 'EtiquetaAmbientes(' , (self plantaCs: planta) , '); EtiquetaAberturas(' , (self plantaCs: planta) , ', 5, true)'! !

!ImperiumRevitProjeto methodsFor: 'anotacao'!
arruma: vista
	"Afasta etiquetas e números de cota do que encostam (etiquetas: e as cotas já fazem isso no fim do aplica); use depois de mover algo à mão ou por codigo:rotulo:"
	self linha: 'arruma ' , vista codigo: 'AArrumar(' , (self vistaCs: vista) , ')'! !

!ImperiumRevitProjeto methodsFor: 'ler'!
choques: vista
	"O que ainda se encosta na vista: lista de textos 'etiqueta P1 x linha de cota'; vazia = tudo com folga"
	self emDia.
	^(self revit consultar: 'Choques(' , (self vistaCs: vista) , ')') asArray! !

!ImperiumRevitProjeto methodsFor: 'tabelas'!
tabelaPortasPorTipo: nome
	"uma linha por marca de tipo: marca, largura, altura e quantidade"
	self linha: 'tabela ' , nome codigo: 'TabelaEsquadrias(' , (ImperiumCs texto: 'vista/' , nome) , ', BuiltInCategory.OST_Doors, ' , (ImperiumCs texto: nome) , ', false)'! !

!ImperiumRevitProjeto methodsFor: 'tabelas'!
tabelaJanelasPorTipo: nome
	self linha: 'tabela ' , nome codigo: 'TabelaEsquadrias(' , (ImperiumCs texto: 'vista/' , nome) , ', BuiltInCategory.OST_Windows, ' , (ImperiumCs texto: nome) , ', false)'! !
