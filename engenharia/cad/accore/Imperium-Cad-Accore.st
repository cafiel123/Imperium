'Imperium-Cad-Accore: accoreconsole do AutoCAD 2025 sem janela, sobre cópia do DWG (conversão de cad_comum.py e acc_lote.py). Requer: Imperium-PonteProcesso, Imperium-Sistema, Imperium-Linguagem (ImperiumTabela), Imperium-Cad-AccoreWin, Imperium-Cad-Lisp. 26/12/2026.'!

Object subclass: #ImperiumAccore
	instanceVariableNames: 'arquivos partes comBase consulta sufixo saida formato produto tempo substituir permitirAcervo guardaLog'
	classVariableNames: 'Sequencia'
	poolDictionaries: ''
	category: 'Imperium-Cad'!

Object subclass: #ImperiumAccoreRodada
	instanceVariableNames: 'codigo tempoEsgotado segundos log mensagens erros fim pid falha'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!

Object subclass: #ImperiumAccoreItem
	instanceVariableNames: 'arquivo saida ok pulado rodada originalIntacto arquivoLog motivo'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!

Object subclass: #ImperiumAccoreRelato
	instanceVariableNames: 'itens consulta segundos filedia'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!

!ImperiumAccore commentStamp: 'agB 26/Dec/2026' prior: 0!
Roda LISP ou comandos sobre um ou vários DWG pelo accoreconsole. O original nunca é aberto: cada um é copiado, e o SHA-256 é conferido antes e depois.
	(ImperiumAccore em: 'C:\p\*.dwg') consulta; lisp: (ImperiumLisp new contaCamadas); roda.
	(ImperiumAccore em: 'C:\p\a.dwg') lisp: umImpLisp; sufixo: ' - R01'; saida: 'C:\p\saida'; roda.
Resposta: ImperiumAccoreRelato, em uma linha. Uso de baixo nível (plotagem etc.): ImperiumAccore rodaCopia:linhas:tempo:produto:.!

!ImperiumAccoreRodada commentStamp: 'agB 26/Dec/2026' prior: 0!
O que uma execução do accoreconsole devolveu: codigo, segundos, tempoEsgotado, log, mensagens (linhas @@ sem o prefixo), erros, terminou (chegou ao @@FIM).!

!ImperiumAccore class methodsFor: 'criacao'!
em: arquivosOuCuringa
	"Um caminho, um curinga ('C:\p\*.dwg') ou uma coleção deles"
	^self new setArquivos: (arquivosOuCuringa isString ifTrue: [{arquivosOuCuringa}] ifFalse: [arquivosOuCuringa])! !

!ImperiumAccore class methodsFor: 'criacao'!
contaCamadas: arquivosOuCuringa
	"Atalho: consulta com a contagem de entidades por camada"
	^(self em: arquivosOuCuringa) consulta; lisp: (ImperiumLisp new contaCamadas); roda! !

!ImperiumAccore class methodsFor: 'configuracao'!
executavel
	^'C:\Program Files\Autodesk\AutoCAD 2025\accoreconsole.exe'! !

!ImperiumAccore class methodsFor: 'configuracao'!
pastaPadrao
	^(ImperiumWin32 variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_cad\accore'! !

!ImperiumAccore class methodsFor: 'configuracao'!
cabecalho
	"Variáveis postas no começo de todo script (as mesmas do CAB_SCR do Python)"
	^#('(setvar "CMDECHO" 0)' '(setvar "FILEDIA" 0)' '(setvar "OSMODE" 0)' '(setvar "QAFLAGS" 0)'
		'(setvar "CECOLOR" "BYLAYER")' '(setvar "CELTYPE" "BYLAYER")' '(setvar "CELWEIGHT" -1)'
		'(setvar "BACKGROUNDPLOT" 0)' '(setvar "EXPERT" 5)')! !

!ImperiumAccore class methodsFor: 'configuracao'!
rodape
	"Fim de todo script: marca de término e saída sem salvar"
	^#('(princ "\n@@FIM")' '_QUIT' '_Y')! !

!ImperiumAccore class methodsFor: 'filedia'!
filedia
	"#(AutoCAD Civil3D); 1 = janela de abrir e salvar ligada"
	^ImperiumAccoreWin filedia! !

!ImperiumAccore class methodsFor: 'filedia'!
restauraFiledia
	^ImperiumAccoreWin restauraFiledia! !

!ImperiumAccore class methodsFor: 'baixo nivel'!
bytesDoScr: linhas
	"UTF-16 LE com BOM e CRLF: acento, Ø, ≥ e m² passam"
	^#[255 254] , (ImperiumWin32 utf16SemZero: (String streamContents: [:ws |
		linhas do: [:l | ws nextPutAll: l; nextPut: Character cr; nextPut: Character lf]]))! !

!ImperiumAccore class methodsFor: 'baixo nivel'!
novaPasta
	"Pasta de trabalho exclusiva de uma rodada"
	| p |
	[Sequencia := (Sequencia ifNil: [0]) + 1.
	p := self pastaPadrao , '\_trabalho\' , Time primMillisecondClock printString , '_' , Sequencia printString.
	p asDirectoryEntry exists] whileTrue.
	p asDirectoryEntry assureExistence.
	^p! !

!ImperiumAccore class methodsFor: 'baixo nivel'!
apagaPasta: p
	"Só pastas criadas por novaPasta. O Windows segura a pasta por um instante depois que o console fecha: até 20 tentativas, 3 s"
	(p asLowercase beginsWith: (self pastaPadrao , '\_trabalho\') asLowercase) ifFalse: [^ImperiumErro signal: 'ImperiumAccore: não é pasta de trabalho: ' , p].
	1 to: 20 do: [:n |
		[p asDirectoryEntry recursiveDelete] on: Error do: [:e | e return: nil].
		p asDirectoryEntry exists ifFalse: [^true].
		(Delay forMilliseconds: 150) wait].
	^false! !

!ImperiumAccore class methodsFor: 'baixo nivel'!
rodaCopia: dwg linhas: linhas tempo: segundos produto: produto
	"Roda o console sobre dwg, que DEVE ser cópia de trabalho. As linhas vão como estão (use cabecalho e rodape). Entrada padrão fechada, sem janela,
	 tempo limite com encerramento da árvore, FILEDIA devolvido a 1 sempre. Answer ImperiumAccoreRodada."
	| alvo pasta scr args s |
	self executavel asFileEntry exists ifFalse: [^ImperiumErro signal: 'ImperiumAccore: accoreconsole não encontrado em ' , self executavel].
	alvo := ImperiumAccoreWin completo: dwg.
	(ImperiumAccoreWin protegido: alvo) ifTrue: [^ImperiumErro signal: 'RECUSADO: o accoreconsole só roda sobre cópia de trabalho, não no acervo (' , alvo , ').'].
	alvo asFileEntry exists ifFalse: [^ImperiumErro signal: 'ImperiumAccore: não existe: ' , alvo].
	pasta := alvo copyFrom: 1 to: (alvo lastIndexOf: $\) - 1.
	Sequencia := (Sequencia ifNil: [0]) + 1.
	scr := pasta , '\_cav_' , Time primMillisecondClock printString , '_' , Sequencia printString , '.scr'.
	(ImperiumArquivo em: scr) gravar: (self bytesDoScr: linhas).
	args := {'/i'. alvo. '/s'. scr. '/l'. 'en-US'}.
	produto ifNotNil: [args := args , {'/product'. produto}].
	[s := (ImperiumProcesso programa: self executavel argumentos: args) diretorio: pasta; limite: segundos; maximoDeBytes: 33554432; executa]
		ensure: [
			[scr asFileEntry delete] on: Error do: [:e | e return: nil].
			self restauraFiledia].
	^ImperiumAccoreRodada new setSaida: s! !

!ImperiumAccore methodsFor: 'initialization'!
initialize
	partes := OrderedCollection new.
	comBase := true. consulta := false. sufixo := ' - CAV'. formato := '2018'. tempo := 600.
	substituir := false. permitirAcervo := false. guardaLog := false! !

!ImperiumAccore methodsFor: 'initialization'!
setArquivos: lista
	| a |
	a := OrderedCollection new.
	lista do: [:x | | c i achados |
		c := ImperiumAccoreWin completo: x.
		((c includes: $*) or: [c includes: $?])
			ifTrue: [
				i := c lastIndexOf: $\.
				achados := (ImperiumPasta em: (c copyFrom: 1 to: i - 1)) arquivos: (c copyFrom: i + 1 to: c size).
				achados isEmpty ifTrue: [ImperiumErro signal: 'ImperiumAccore: nenhum arquivo em ' , c].
				a addAll: ((achados collect: [:f | f caminho]) asArray sort: [:p :q | p asLowercase <= q asLowercase])]
			ifFalse: [
				c asFileEntry exists ifFalse: [ImperiumErro signal: 'ImperiumAccore: não existe: ' , c].
				a add: c]].
	a isEmpty ifTrue: [ImperiumErro signal: 'ImperiumAccore: informe ao menos um arquivo'].
	arquivos := a asArray! !

!ImperiumAccore methodsFor: 'conteudo'!
lisp: umImpLispOuArquivo
	"ImperiumLisp, ou caminho de um .lsp. Pode repetir; a ordem vale."
	(umImpLispOuArquivo isKindOf: ImperiumLisp)
		ifTrue: [partes add: umImpLispOuArquivo]
		ifFalse: [partes add: (ImperiumLisp tiraComentarios: (ImperiumArquivo em: umImpLispOuArquivo) texto)]! !

!ImperiumAccore methodsFor: 'conteudo'!
expr: textoLisp
	"Expressão LISP direta"
	partes add: (ImperiumLisp new cru: textoLisp; yourself)! !

!ImperiumAccore methodsFor: 'conteudo'!
scr: umCaminho
	"Script de linha de comando, como está (fora de (command ...) espaço = Enter)"
	partes add: (ImperiumArquivo em: umCaminho) linhas! !

!ImperiumAccore methodsFor: 'conteudo'!
semBase
	"Não carrega a cav_base.lsp"
	comBase := false! !

!ImperiumAccore methodsFor: 'opcoes'!
consulta
	"Só lê: não salva nada"
	consulta := true! !

!ImperiumAccore methodsFor: 'opcoes'!
sufixo: t
	sufixo := t! !

!ImperiumAccore methodsFor: 'opcoes'!
saida: umaPasta
	saida := umaPasta! !

!ImperiumAccore methodsFor: 'opcoes'!
formato: f
	"'2018' (padrão), '2013', '2010', '2007', '2004', '2000' ou 'DXF'"
	| t |
	t := f asString asUppercase.
	(#('2018' '2013' '2010' '2007' '2004' '2000' 'DXF') includes: t) ifFalse: [^ImperiumErro signal: 'ImperiumAccore: formato não previsto: ' , t].
	formato := t! !

!ImperiumAccore methodsFor: 'opcoes'!
c3d
	"Abre com os módulos do Civil 3D"
	produto := 'C3D'! !

!ImperiumAccore methodsFor: 'opcoes'!
produto: p
	produto := p! !

!ImperiumAccore methodsFor: 'opcoes'!
tempo: segundos
	"Limite por arquivo (padrão 600 s)"
	tempo := segundos! !

!ImperiumAccore methodsFor: 'opcoes'!
substituir
	"Troca a saída anterior, e só depois de a nova ficar pronta"
	substituir := true! !

!ImperiumAccore methodsFor: 'opcoes'!
permitirAcervo
	"Libera gravar numa pasta protegida (IMPERIUM_PROTEGIDOS)"
	permitirAcervo := true! !

!ImperiumAccore methodsFor: 'opcoes'!
guardaLog
	"Grava o log de todos em <saida>\_logs (sem isto, só o dos que falham)"
	guardaLog := true! !

!ImperiumAccore methodsFor: 'executar'!
extensao
	^formato = 'DXF' ifTrue: ['.dxf'] ifFalse: ['.dwg']! !

!ImperiumAccore methodsFor: 'executar'!
pastaDeSaida
	^ImperiumAccoreWin completo: (saida ifNil: [self class pastaPadrao , '\lote'])! !

!ImperiumAccore methodsFor: 'executar'!
corpo
	"Linhas da base e das partes"
	| ls |
	ls := OrderedCollection new.
	comBase ifTrue: [ls addAll: ImperiumLisp base].
	partes do: [:p | ls addAll: ((p isKindOf: ImperiumLisp) ifTrue: [p linhas] ifFalse: [p])].
	^ls! !

!ImperiumAccore methodsFor: 'executar'!
destinoDe: arq
	| n i |
	n := arq copyFrom: (arq lastIndexOf: $\) + 1 to: arq size.
	i := n lastIndexOf: $..
	i > 1 ifTrue: [n := n copyFrom: 1 to: i - 1].
	^self pastaDeSaida , '\' , n , sufixo , self extensao! !

!ImperiumAccore methodsFor: 'executar'!
roda
	"Answer ImperiumAccoreRelato"
	| corpo itens t0 |
	partes isEmpty ifTrue: [^ImperiumErro signal: 'ImperiumAccore: informe lisp:, expr: ou scr:'].
	(permitirAcervo not and: [ImperiumAccoreWin protegido: self pastaDeSaida]) ifTrue: [
		^ImperiumErro signal: 'RECUSADO: ' , self pastaDeSaida , ' está numa pasta protegida. Grave na pasta de trabalho ou use permitirAcervo.'].
	consulta ifFalse: [arquivos do: [:a | ImperiumAccoreWin confereSaida: (self destinoDe: a) entradas: arquivos permitir: permitirAcervo]].
	t0 := Time primMillisecondClock.
	corpo := self corpo.
	itens := arquivos collect: [:a | self rodaUm: a corpo: corpo].
	self class restauraFiledia.
	^ImperiumAccoreRelato new setItens: itens consulta: consulta segundos: Time primMillisecondClock - t0 / 1000.0 filedia: self class filedia! !

!ImperiumAccore methodsFor: 'executar'!
rodaUm: arq corpo: corpo
	| item destino h0 pasta copia tmp ls r pronto i |
	destino := consulta ifFalse: [self destinoDe: arq].
	item := ImperiumAccoreItem new setArquivo: arq saida: destino.
	(destino notNil and: [substituir not and: [destino asFileEntry exists]]) ifTrue: [^item pulado: 'saída já existe (use substituir)'].
	h0 := ImperiumAccoreWin sha256: arq.
	pasta := self class novaPasta.
	[i := arq lastIndexOf: $..
	copia := ImperiumAccoreWin copia: arq para: pasta , '\entrada' , (arq copyFrom: i to: arq size) asLowercase.
	tmp := pasta , '\saida' , self extensao.
	ls := OrderedCollection new.
	ls addAll: self class cabecalho; addAll: corpo.
	consulta ifFalse: [
		ls add: '(command "_.SAVEAS" ' , (formato = 'DXF' ifTrue: ['"DXF" "16"'] ifFalse: ['"' , formato , '"']) , ' ' , (ImperiumLisp caminho: tmp) , ')'].
	ls addAll: self class rodape.
	r := self class rodaCopia: copia linhas: ls tempo: tempo produto: produto.
	item rodada: r.
	pronto := r terminou.
	(pronto and: [consulta not]) ifTrue: [
		pronto := tmp asFileEntry exists and: [tmp asFileEntry fileSize > 0].
		pronto
			ifFalse: [item motivo: 'o SAVEAS não gravou a saída']
			ifTrue: [
				self pastaDeSaida asDirectoryEntry assureExistence.
				ImperiumAccoreWin move: tmp para: destino substituindo: substituir]].
	item ok: pronto.
	item originalIntacto: (ImperiumAccoreWin sha256: arq) = h0.
	(guardaLog or: [pronto not]) ifTrue: [self gravaLog: item]]
		ensure: [self class apagaPasta: pasta].
	^item! !

!ImperiumAccore methodsFor: 'executar'!
gravaLog: item
	| n c |
	n := item nome , '_' , Time primMillisecondClock printString , '.log'.
	c := self pastaDeSaida , '\_logs\' , n.
	(ImperiumArquivo em: c) gravar: item log.
	item arquivoLog: c! !

!ImperiumAccoreRodada methodsFor: 'initialization'!
setSaida: umaImpSaida
	codigo := umaImpSaida codigo.
	falha := umaImpSaida falha.
	pid := umaImpSaida pid.
	tempoEsgotado := umaImpSaida tempoEsgotado.
	segundos := umaImpSaida duracao.
	self setLog: umaImpSaida bytesSaida! !

!ImperiumAccoreRodada methodsFor: 'initialization'!
setLog: bytesUtf16
	"Linhas @@ = mensagens; o console cola o retorno nil da função no fim da linha, e ele é tirado (menos em '=nil', valor de variável)"
	| ls |
	ls := ImperiumTexto linhasDeBytes: ((ImperiumTexto paraUtf8: #[255 254] , bytesUtf16) copyWithout: 0).
	log := ls.
	mensagens := OrderedCollection new.
	erros := OrderedCollection new.
	fim := false.
	ls do: [:l | | m i |
		(l beginsWith: '@@') ifTrue: [
			m := l.
			i := m findString: '"\n@@' startingAt: 1.
			i > 0 ifTrue: [m := m copyFrom: 1 to: i - 1].
			((m endsWith: 'nil') and: [(m endsWith: '=nil') not]) ifTrue: [m := m copyFrom: 1 to: m size - 3].
			(m beginsWith: '@@FIM') ifTrue: [fim := true] ifFalse: [mensagens add: (m copyFrom: 3 to: m size)]].
		(self ehErro: l) ifTrue: [erros add: l withBlanksTrimmed]]! !

!ImperiumAccoreRodada methodsFor: 'private'!
ehErro: linha
	"As palavras do acc_lote.py, sem o eco da própria base nem as contagens do AUDIT"
	| m |
	(linha size > 400 or: [linha isEmpty]) ifTrue: [^false].
	(#('error' 'Unknown command' 'Invalid' 'bad argument' 'no function')
		anySatisfy: [:p | (linha findString: p startingAt: 1 caseSensitive: false) > 0]) ifFalse: [^false].
	m := linha asLowercase.
	^((m includesSubString: 'errors found 0') or: [m includesSubString: 'errors to fix']) not! !

!ImperiumAccoreRodada methodsFor: 'acesso'!
codigo
	^codigo! !

!ImperiumAccoreRodada methodsFor: 'acesso'!
pid
	^pid! !

!ImperiumAccoreRodada methodsFor: 'acesso'!
segundos
	^segundos! !

!ImperiumAccoreRodada methodsFor: 'acesso'!
tempoEsgotado
	^tempoEsgotado! !

!ImperiumAccoreRodada methodsFor: 'acesso'!
terminou
	"true se o script chegou ao @@FIM dentro do tempo"
	^fim and: [tempoEsgotado not]! !

!ImperiumAccoreRodada methodsFor: 'acesso'!
motivo
	falha ifNotNil: [^falha].
	tempoEsgotado ifTrue: [^'TEMPO ESGOTADO'].
	fim ifFalse: [^'o script não chegou ao fim'].
	^nil! !

!ImperiumAccoreRodada methodsFor: 'acesso'!
mensagens
	^mensagens! !

!ImperiumAccoreRodada methodsFor: 'acesso'!
erros
	^erros! !

!ImperiumAccoreRodada methodsFor: 'acesso'!
linhasDoLog
	^log! !

!ImperiumAccoreRodada methodsFor: 'acesso'!
log
	^ImperiumTexto junta: log! !

!ImperiumAccoreRodada methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'accoreconsole '; nextPutAll: (self motivo ifNil: ['ok']); nextPutAll: ', '; nextPutAll: (ImperiumAccoreRelato decimal: segundos);
		nextPutAll: ' s, '; print: mensagens size; nextPutAll: ' mensagens, '; print: erros size; nextPutAll: ' erros'! !

!ImperiumAccoreItem methodsFor: 'initialization'!
setArquivo: a saida: s
	arquivo := a. saida := s. ok := false. pulado := false! !

!ImperiumAccoreItem methodsFor: 'acesso'!
pulado: umMotivo
	pulado := true. motivo := umMotivo! !

!ImperiumAccoreItem methodsFor: 'acesso'!
pulado
	^pulado! !

!ImperiumAccoreItem methodsFor: 'acesso'!
rodada: r
	rodada := r! !

!ImperiumAccoreItem methodsFor: 'acesso'!
rodada
	^rodada! !

!ImperiumAccoreItem methodsFor: 'acesso'!
ok: b
	ok := b! !

!ImperiumAccoreItem methodsFor: 'acesso'!
ok
	^ok! !

!ImperiumAccoreItem methodsFor: 'acesso'!
motivo: t
	motivo := t! !

!ImperiumAccoreItem methodsFor: 'acesso'!
motivo
	^motivo ifNil: [rodada ifNotNil: [rodada motivo]]! !

!ImperiumAccoreItem methodsFor: 'acesso'!
arquivo
	^arquivo! !

!ImperiumAccoreItem methodsFor: 'acesso'!
nome
	^arquivo copyFrom: (arquivo lastIndexOf: $\) + 1 to: arquivo size! !

!ImperiumAccoreItem methodsFor: 'acesso'!
saida
	"Caminho do arquivo gravado; nil em consulta"
	^saida! !

!ImperiumAccoreItem methodsFor: 'acesso'!
originalIntacto: b
	originalIntacto := b! !

!ImperiumAccoreItem methodsFor: 'acesso'!
originalIntacto
	^originalIntacto ~~ false! !

!ImperiumAccoreItem methodsFor: 'acesso'!
arquivoLog: c
	arquivoLog := c! !

!ImperiumAccoreItem methodsFor: 'acesso'!
arquivoLog
	^arquivoLog! !

!ImperiumAccoreItem methodsFor: 'acesso'!
segundos
	^rodada ifNil: [0] ifNotNil: [rodada segundos]! !

!ImperiumAccoreItem methodsFor: 'acesso'!
mensagens
	^rodada ifNil: [#()] ifNotNil: [rodada mensagens]! !

!ImperiumAccoreItem methodsFor: 'acesso'!
erros
	^rodada ifNil: [#()] ifNotNil: [rodada erros]! !

!ImperiumAccoreItem methodsFor: 'acesso'!
log
	^rodada ifNil: [''] ifNotNil: [rodada log]! !

!ImperiumAccoreItem methodsFor: 'acesso'!
camadas
	"Dicionário camada -> entidades, das linhas @@CAMADA (contaCamadas)"
	| d |
	d := OrderedDictionary new.
	self mensagens do: [:m | (m beginsWith: 'CAMADA ') ifTrue: [ | i |
		i := m lastIndexOf: $|.
		d at: (m copyFrom: 8 to: i - 1) put: (m copyFrom: i + 1 to: m size) asNumber]].
	^d! !

!ImperiumAccoreItem methodsFor: 'acesso'!
variaveis
	"Dicionário nome -> texto do valor, das linhas @@VAR (var:)"
	| d |
	d := OrderedDictionary new.
	self mensagens do: [:m | (m beginsWith: 'VAR ') ifTrue: [ | i |
		i := m indexOf: $=.
		d at: (m copyFrom: 5 to: i - 1) put: (m copyFrom: i + 1 to: m size)]].
	^d! !

!ImperiumAccoreItem methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: (pulado ifTrue: ['PULADO '] ifFalse: [ok ifTrue: ['OK '] ifFalse: ['FALHA ']]); nextPutAll: self nome.
	pulado ifFalse: [
		aStream nextPutAll: ' '; nextPutAll: (ImperiumAccoreRelato decimal: self segundos); nextPutAll: ' s, '; print: self mensagens size; nextPutAll: ' mensagens, ';
			print: self erros size; nextPutAll: ' erros'].
	(ok and: [saida notNil]) ifTrue: [aStream nextPutAll: ' -> '; nextPutAll: saida].
	ok ifFalse: [self motivo ifNotNil: [:t | aStream nextPutAll: ': '; nextPutAll: t]].
	self originalIntacto ifFalse: [aStream nextPutAll: ' ORIGINAL ALTERADO']! !

!ImperiumAccoreRelato class methodsFor: 'texto'!
decimal: segundos
	"Uma casa, com vírgula"
	| d |
	d := (segundos * 10) rounded.
	^(d // 10) printString , ',' , (d \\ 10) printString! !

!ImperiumAccoreRelato methodsFor: 'initialization'!
setItens: i consulta: c segundos: s filedia: f
	itens := i. consulta := c. segundos := s. filedia := f! !

!ImperiumAccoreRelato methodsFor: 'acesso'!
itens
	^itens! !

!ImperiumAccoreRelato methodsFor: 'acesso'!
primeiro
	^itens first! !

!ImperiumAccoreRelato methodsFor: 'acesso'!
segundos
	^segundos! !

!ImperiumAccoreRelato methodsFor: 'acesso'!
filedia
	^filedia! !

!ImperiumAccoreRelato methodsFor: 'acesso'!
ok
	"true se todos rodaram e nenhum original mudou"
	^itens allSatisfy: [:i | i ok and: [i originalIntacto]]! !

!ImperiumAccoreRelato methodsFor: 'acesso'!
originalIntacto
	^itens allSatisfy: [:i | i originalIntacto]! !

!ImperiumAccoreRelato methodsFor: 'acesso'!
mensagens
	"Todas, na ordem dos arquivos"
	^itens inject: OrderedCollection new into: [:s :i | s addAll: i mensagens; yourself]! !

!ImperiumAccoreRelato methodsFor: 'acesso'!
erros
	^itens inject: OrderedCollection new into: [:s :i | s addAll: i erros; yourself]! !

!ImperiumAccoreRelato methodsFor: 'acesso'!
tabela
	"ImperiumTabela arquivo x mensagem"
	| ls |
	ls := OrderedCollection new.
	itens do: [:i | i mensagens do: [:m | ls add: {i nome. m}]].
	^ImperiumTabela colunas: #('arquivo' 'mensagem') linhas: ls! !

!ImperiumAccoreRelato methodsFor: 'acesso'!
camadas
	"ImperiumTabela arquivo x camada x entidades"
	| ls |
	ls := OrderedCollection new.
	itens do: [:i | i camadas keysAndValuesDo: [:k :v | ls add: {i nome. k. v}]].
	^ImperiumTabela colunas: #('arquivo' 'camada' 'entidades') linhas: ls! !

!ImperiumAccoreRelato methodsFor: 'json'!
gravaJson: umCaminho
	"Relato no formato do acc_lote.py, em arquivo novo"
	ImperiumAccoreWin confereSaida: umCaminho entradas: #() permitir: false.
	(ImperiumArquivo em: umCaminho) gravar: (ImperiumJson escrever: (itens collect: [:i | | d |
		d := OrderedDictionary new.
		d at: 'arquivo' put: i arquivo; at: 'ok' put: i ok; at: 's' put: (i segundos * 10) rounded / 10.0; at: 'saida' put: i saida;
			at: 'marcas' put: (i mensagens collect: [:m | '@@' , m]) asArray; at: 'erros' put: i erros asArray;
			at: 'original_intacto' put: i originalIntacto; at: 'log' put: i arquivoLog.
		d]) asArray).
	^umCaminho! !

!ImperiumAccoreRelato methodsFor: 'printing'!
printOn: aStream
	| avisos ruins |
	aStream nextPutAll: 'ImperiumAccore '; nextPutAll: (consulta ifTrue: ['consulta '] ifFalse: ['gravação ']); print: (itens select: [:i | i ok]) size; nextPut: $/;
		print: itens size; nextPutAll: ' ok, '; nextPutAll: (ImperiumAccoreRelato decimal: segundos); nextPutAll: ' s, '; print: self mensagens size;
		nextPutAll: ' mensagens, '; print: self erros size; nextPutAll: ' erros, original_intacto '; nextPutAll: (self originalIntacto ifTrue: ['sim'] ifFalse: ['NÃO']);
		nextPutAll: ', FILEDIA '.
	filedia do: [:f | aStream nextPutAll: (f ifNil: ['-'] ifNotNil: [f printString])] separatedBy: [aStream nextPut: $/].
	avisos := self mensagens select: [:m | m beginsWith: 'ERRO'].
	avisos isEmpty ifFalse: [aStream nextPutAll: '; '; nextPutAll: avisos first. avisos size > 1 ifTrue: [aStream nextPutAll: ' (+'; print: avisos size - 1; nextPut: $)]].
	ruins := itens reject: [:i | i ok].
	ruins isEmpty ifFalse: [aStream nextPutAll: '; '; print: ruins first. ruins size > 1 ifTrue: [aStream nextPutAll: ' (+'; print: ruins size - 1; nextPut: $)]]! !
