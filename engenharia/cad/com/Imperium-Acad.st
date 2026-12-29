'ImperiumAcad: AutoCAD por COM no Imperium. Instância própria e invisível (abrir, desenhar, plotar, gravar em arquivo novo, fechar pelo pid) e o AutoCAD já aberto pelo usuário (ler; escrever só no documento nomeado, numa marca de desfazer). Requer Imperium-Programas.st, Imperium-Com-Extensao.st, Imperium-PonteProcesso.st, ImperiumTabela. Categoria Imperium-Cad.'!

Error subclass: #ImperiumAcadErro
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!

Object subclass: #ImperiumAcad
	instanceVariableNames: 'programa aplicacao propria pid prefs antigas vigia cores limite relato arquivos'
	classVariableNames: 'PermiteAcervo Protegidas'
	poolDictionaries: ''
	category: 'Imperium-Cad'!

Object subclass: #ImperiumAcadDesenho
	instanceVariableNames: 'acad doc nome origem hashOrigem caminho emMarca model aberto'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!

Object subclass: #ImperiumAcadEspaco
	instanceVariableNames: 'desenho objeto camada rgb estiloTexto estiloCota'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!

ImperiumAcadEspaco subclass: #ImperiumAcadFolha
	instanceVariableNames: 'nome largura altura'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!

Object subclass: #ImperiumAcadVigia
	instanceVariableNames: 'processo registro pid'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!

!ImperiumAcadErro commentStamp: '' prior: 0!
Erro da biblioteca de AutoCAD, em uma linha.!

!ImperiumAcad commentStamp: '' prior: 0!
O AutoCAD.
	ImperiumAcad usando: [:cad | | d | d := cad novo. ... d salvaEm: 'C:\trab\novo.dwg']     instância própria, invisível, fechada no fim aconteça o que acontecer
	ImperiumAcad estado          uma linha sobre o AutoCAD do usuário (nunca abre o programa)
	ImperiumAcad aberto          o AutoCAD do usuário: ler livre; escrever só por  escreverEm: 'X.dwg' fazendo: [:d | ...]
Nada se grava numa pasta protegida nem sobre arquivo existente.!

!ImperiumAcadDesenho commentStamp: '' prior: 0!
Um documento do AutoCAD: camadas, estilos, blocos, variáveis, texto por handle, LISP, folhas, plotagem, gravar em arquivo novo. model = ImperiumAcadEspaco do Model.!

!ImperiumAcadEspaco commentStamp: '' prior: 0!
Onde se desenha: o Model, uma folha ou a definição de um bloco. Pontos são {x. y}, {x. y. z} ou x@y; ângulos em graus. camada:, rgb:, estiloDeTexto: e estiloDeCota: valem para o que vier depois. Cada mensagem de desenho responde o objeto COM criado.!

!ImperiumAcadFolha commentStamp: '' prior: 0!
Folha de papel (layout), em milímetros, com viewports e plotagem em PDF.!

!ImperiumAcadVigia commentStamp: '' prior: 0!
Vigia externo das janelas modais. A chamada COM é síncrona: se o AutoCAD invisível abre uma janela modal, a imagem para e ninguém responde a janela. O vigia é um PowerShell sem janela que, de segundo em segundo, olha as janelas do pid: a modal que passa do prazo é cancelada (WM_CLOSE) e registrada; passado o limite total, o processo (só esse pid) é encerrado e a chamada COM volta com erro.!

!ImperiumAcad class methodsFor: 'abrir'!
abre
	"Instância própria, nova e invisível; vigia de janelas armado, limite total de 15 min. Quem abre fecha: prefira usando:."
	^self abreLimite: 900! !

!ImperiumAcad class methodsFor: 'abrir'!
abreLimite: segundos
	^self new iniciaPropria: segundos! !

!ImperiumAcad class methodsFor: 'abrir'!
usando: umBloco
	^self usando: umBloco limite: 900! !

!ImperiumAcad class methodsFor: 'abrir'!
usando: umBloco limite: segundos
	"Abre, avalia o bloco com a instância e fecha sempre."
	| a |
	a := self abreLimite: segundos.
	^[umBloco value: a] ensure: [a fecha]! !

!ImperiumAcad class methodsFor: 'aberto pelo usuario'!
aberto
	"O AutoCAD que já está aberto (GetActiveObject). Nunca abre outro: sem instância, erro em uma linha."
	^self new ligaAberto! !

!ImperiumAcad class methodsFor: 'aberto pelo usuario'!
estado
	"Uma linha. Sem AutoCAD aberto, diz isso."
	| a |
	a := [self aberto] on: ImperiumAcadErro do: [:e | ^e messageText].
	^[a estado] ensure: [a solta]! !

!ImperiumAcad class methodsFor: 'guardas'!
protegidas
	"Pastas onde a biblioteca não grava sem permissão expressa: a lista fixada por protegidas: ou, sem ela, a variável de ambiente IMPERIUM_PROTEGIDOS (caminhos separados por ;). Vazia = nenhuma."
	| v |
	Protegidas ifNotNil: [^Protegidas].
	v := ImperiumWin32 variavel: 'IMPERIUM_PROTEGIDOS'.
	v isNil ifTrue: [^#()].
	^((v findTokens: ';') collect: [:p | p withBlanksTrimmed copyReplaceAll: '/' with: '\']) asArray reject: [:p | p isEmpty]! !

!ImperiumAcad class methodsFor: 'guardas'!
protegidas: umaLista
	"Fixa a lista de pastas protegidas no lugar da variável IMPERIUM_PROTEGIDOS (nil = volta à variável). Serve aos testes."
	Protegidas := umaLista! !

!ImperiumAcad class methodsFor: 'guardas'!
protegido: umCaminho
	"true se o caminho cai numa pasta protegida (sem diferença de caixa; barra comum ou invertida)."
	| p |
	p := (umCaminho asString copyReplaceAll: '/' with: '\') asLowercase.
	^self protegidas anySatisfy: [:d | | r |
		r := (d copyReplaceAll: '/' with: '\') asLowercase.
		(r size > 1 and: [r last = $\]) ifTrue: [r := r copyFrom: 1 to: r size - 1].
		p = r or: [p beginsWith: r , '\']]! !

!ImperiumAcad class methodsFor: 'guardas'!
permitindoAcervo: umBloco
	"Dentro do bloco a gravação numa pasta protegida é aceita (sobre arquivo existente, nunca)."
	PermiteAcervo := true.
	^umBloco ensure: [PermiteAcervo := false]! !

!ImperiumAcad class methodsFor: 'guardas'!
confereSaida: umCaminho
	"Caminho completo, fora do acervo, arquivo inexistente e pasta existente. Answer o caminho com barras do Windows."
	| p e |
	p := umCaminho asString copyReplaceAll: '/' with: '\'.
	((p size > 3 and: [p second = $: and: [p third = $\]]) and: [(p includesSubString: '\..') not])
		ifFalse: [^ImperiumAcadErro signal: 'RECUSADO: use o caminho completo da saída (' , p , ')'].
	((self protegido: p) and: [PermiteAcervo ~~ true]) ifTrue: [^ImperiumAcadErro signal: 'RECUSADO: ' , p , ' está numa pasta protegida'].
	e := p asFileEntry.
	e exists ifTrue: [^ImperiumAcadErro signal: 'RECUSADO: já existe, nada gravado: ' , p].
	e parent exists ifFalse: [e parent assureExistence].
	^p! !

!ImperiumAcad class methodsFor: 'guardas'!
sha256: umCaminho
	| r |
	r := (ImperiumProcesso programa: 'certutil.exe' argumentos: {'-hashfile'. umCaminho. 'SHA256'}) executa.
	(r ok and: [r linhas size > 1]) ifFalse: [^ImperiumAcadErro signal: 'não calculei o SHA-256 de ' , umCaminho].
	^((r linhas at: 2) reject: [:c | c isSeparator]) asLowercase! !

!ImperiumAcad class methodsFor: 'guardas'!
pastaDoPc3
	^(ImperiumWin32 variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_cad\plotadores'! !

!ImperiumAcad class methodsFor: 'preferencias'!
arquivoDasPreferencias
	^(ImperiumWin32 variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_cad\preferencias_a_devolver.txt'! !

!ImperiumAcad class methodsFor: 'preferencias'!
guardaPreferencias: tres
	"{mostrar o Page Setup Manager. criar viewport. PrinterConfigPath}, uma por linha"
	self arquivoDasPreferencias asFileEntry parent assureExistence.
	(ImperiumArquivo em: self arquivoDasPreferencias) gravar: (tres inject: '' into: [:a :x | a , x asString , String lfString]) substituindo: true! !

!ImperiumAcad class methodsFor: 'preferencias'!
preferenciasPendentes
	"As preferências que uma sessão interrompida não devolveu, ou nil."
	| l |
	self arquivoDasPreferencias asFileEntry exists ifFalse: [^nil].
	l := (ImperiumArquivo em: self arquivoDasPreferencias) linhas asArray.
	l size < 3 ifTrue: [^nil].
	^{l first = 'true'. l second = 'true'. l third}! !

!ImperiumAcad class methodsFor: 'filedia'!
chavesDoFileDialog
	"Perfis do AutoCAD (8101) e do Civil 3D (8100), 2025 em inglês."
	^#('ACAD-8101:409' 'ACAD-8100:409') collect: [:k |
		'HKCU\Software\Autodesk\AutoCAD\R25.0\' , k , '\FixedProfile\General Configuration']! !

!ImperiumAcad class methodsFor: 'filedia'!
filedia
	"Valor do FILEDIA gravado no registro, por perfil (nil = perfil sem o valor)."
	^self chavesDoFileDialog collect: [:k | | r l |
		r := (ImperiumProcesso programa: 'reg.exe' argumentos: {'query'. k. '/v'. 'FileDialog'}) executa.
		l := r linhas detect: [:x | x includesSubString: 'REG_DWORD'] ifNone: [nil].
		l ifNotNil: [(l findTokens: ' ') last = '0x1' ifTrue: [1] ifFalse: [0]]]! !

!ImperiumAcad class methodsFor: 'filedia'!
restauraFiledia
	"Devolve FILEDIA = 1 onde estiver 0. Answer quantos perfis foram corrigidos."
	| n |
	n := 0.
	self filedia with: self chavesDoFileDialog do: [:v :k | v = 0 ifTrue: [
		(ImperiumProcesso programa: 'reg.exe' argumentos: {'add'. k. '/v'. 'FileDialog'. '/t'. 'REG_DWORD'. '/d'. '1'. '/f'}) executa.
		n := n + 1]].
	^n! !

!ImperiumAcad methodsFor: 'abrir'!
iniciaPropria: segundos
	limite := segundos.
	propria := true.
	cores := Dictionary new.
	programa := ImperiumPrograma abrir: 'AutoCAD.Application'.
	aplicacao := programa aplicacao.
	pid := programa pid.
	[vigia := ImperiumAcadVigia pid: pid limite: segundos.
	 self preparaPreferencias] on: Error do: [:e | | t | t := e messageText asString. self fecha. ^ImperiumAcadErro signal: 'não preparei o AutoCAD: ' , t]! !

!ImperiumAcad methodsFor: 'abrir'!
preparaPreferencias
	"Ativar uma folha nova abre o Page Setup Manager (modal, invisível) e prende a chamada COM para sempre. São preferências do usuário: devolvidas no fecha.
	 Os valores de antes ficam em arquivo até a devolução: se a sessão for interrompida (AutoCAD morto, PC reiniciado), a próxima usa os do arquivo."
	prefs := (aplicacao ler: 'Preferences') ler: 'Display'.
	arquivos := (aplicacao ler: 'Preferences') ler: 'Files'.
	antigas := self class preferenciasPendentes ifNil: [{prefs ler: 'LayoutShowPlotSetup'. prefs ler: 'LayoutCreateViewport'. self semPastaDoPc3: (arquivos ler: 'PrinterConfigPath')}].
	self class guardaPreferencias: antigas.
	self geraPc3: antigas third.
	arquivos gravar: 'PrinterConfigPath' valor: antigas third , ';' , self class pastaDoPc3.
	prefs gravar: 'LayoutShowPlotSetup' valor: false.
	prefs gravar: 'LayoutCreateViewport' valor: false! !

!ImperiumAcad methodsFor: 'abrir'!
devolvePreferencias
	antigas ifNil: [^self].
	prefs gravar: 'LayoutShowPlotSetup' valor: antigas first.
	prefs gravar: 'LayoutCreateViewport' valor: antigas second.
	arquivos gravar: 'PrinterConfigPath' valor: antigas third.
	self class arquivoDasPreferencias asFileEntry delete.
	antigas := nil! !

!ImperiumAcad methodsFor: 'abrir'!
ligaAberto
	propria := false.
	cores := Dictionary new.
	aplicacao := ImperiumCom ativo: 'AutoCAD.Application' dono: self.
	aplicacao ifNil: [^ImperiumAcadErro signal: 'nenhum AutoCAD aberto (nada foi aberto)'].
	pid := ImperiumPrograma pidDaJanela: aplicacao! !

!ImperiumAcad methodsFor: 'fechar'!
fecha
	"Instância própria: devolve as preferências, fecha sem salvar, confere pelo pid e devolve FILEDIA = 1. Instância do usuário: só se desliga dela.
	 Answer uma linha."
	| f |
	propria ifFalse: [self solta. ^'AutoCAD do usuário: desligado, nada fechado'].
	programa ifNil: [^relato ifNil: ['nada aberto']].
	[self devolvePreferencias] on: Error do: [:e | "ocupado ou travado: nem o Quit seria atendido. As preferências ficam no arquivo e a próxima sessão as devolve."
		self mata].
	f := [programa fechar] ensure: [self mata. vigia ifNotNil: [vigia encerra]].
	programa := nil. aplicacao := nil. prefs := nil. arquivos := nil. cores := Dictionary new.
	self class restauraFiledia.
	^relato := 'AutoCAD pid ' , pid printString , ((f at: 'saiu') ifTrue: [' fechado'] ifFalse: [' NÃO FECHOU']) ,
		((f at: 'forcado') ifTrue: [' (à força)'] ifFalse: ['']) , ' em ' , (f at: 'ms') printString , ' ms'! !

!ImperiumAcad methodsFor: 'fechar'!
mata
	"Encerra o processo que esta instância abriu, se ainda estiver vivo (só o pid dela)."
	(propria and: [pid notNil and: [(ImperiumCom pidsDe: 'acad.exe') includes: pid]]) ifTrue: [
		(ImperiumProcesso programa: 'taskkill.exe' argumentos: {'/PID'. pid printString. '/F'}) executa]! !

!ImperiumAcad methodsFor: 'fechar'!
solta
	ImperiumCom soltaDoDono: self.
	aplicacao := nil! !

!ImperiumAcad methodsFor: 'acesso'!
aplicacao
	aplicacao ifNil: [^ImperiumAcadErro signal: 'o AutoCAD já foi fechado'].
	^aplicacao! !

!ImperiumAcad methodsFor: 'acesso'!
pid
	^pid! !

!ImperiumAcad methodsFor: 'acesso'!
progid
	"nome usado pelo ImperiumCom na impressão dos objetos"
	^'AutoCAD.Application'! !

!ImperiumAcad methodsFor: 'acesso'!
propria
	^propria! !

!ImperiumAcad methodsFor: 'acesso'!
versao
	^self aplicacao ler: 'Version'! !

!ImperiumAcad methodsFor: 'acesso'!
janelasCanceladas
	"Linhas do vigia: janelas modais que ele cancelou nesta sessão."
	^vigia ifNil: [#()] ifNotNil: [:v | v ocorrencias]! !

!ImperiumAcad methodsFor: 'acesso'!
estado
	"Uma linha: versão, pid, documentos e o documento ativo."
	| ds d s |
	s := WriteStream on: String new.
	s nextPutAll: 'AutoCAD ' , self versao , ' pid ' , pid printString , (propria ifTrue: [' (próprio)'] ifFalse: [' (do usuário)']).
	ds := (self aplicacao ler: 'Documents') itens.
	s nextPutAll: ', ' , (ImperiumTexto conta: ds size de: 'documento').
	ds do: [:x | s nextPutAll: ' [' , (x ler: 'Name') , ((x ler: 'Saved') ifTrue: [''] ifFalse: [' *']) , ']'].
	ds isEmpty ifFalse: [
		d := self ativo.
		s nextPutAll: '; ativo ' , d resumo].
	^s contents! !

!ImperiumAcad methodsFor: 'acesso'!
cor: umRgb
	"AcCmColor de {r. g. b}, criada uma vez por sessão."
	^cores at: umRgb asArray ifAbsent: [ | c |
		c := self aplicacao chamar: 'GetInterfaceObject' com: {'AutoCAD.AcCmColor.' , (self versao copyUpTo: $.)}.
		c chamar: 'SetRGB' com: umRgb asArray.
		cores at: umRgb asArray put: c]! !

!ImperiumAcad methodsFor: 'acesso'!
printOn: aStream
	aStream nextPutAll: 'ImperiumAcad pid '; print: pid.
	aStream nextPutAll: (propria ifTrue: [' próprio'] ifFalse: [' do usuário']).
	aplicacao ifNil: [aStream nextPutAll: ' (fechado)']! !

!ImperiumAcad methodsFor: 'plotar'!
pc3DePdf
	"Dispositivo de PDF: na instância própria, a cópia que não abre o visualizador; no AutoCAD do usuário, o dele (que abre o PDF no navegador)."
	^propria ifTrue: ['IMPERIUM DWG To PDF.pc3'] ifFalse: ['DWG To PDF.pc3']! !

!ImperiumAcad methodsFor: 'plotar'!
semPastaDoPc3: caminhos
	"Tira a pasta de trabalho que uma sessão interrompida tenha deixado na preferência."
	^((caminhos findTokens: ';') reject: [:d | d = self class pastaDoPc3]) inject: '' into: [:a :d | a isEmpty ifTrue: [d] ifFalse: [a , ';' , d]]! !

!ImperiumAcad methodsFor: 'plotar'!
geraPc3: caminhos
	"Cópia do DWG To PDF.pc3 do usuário com 'abrir o PDF depois de plotar' desligado (View_New_File), na pasta de trabalho; o original não muda.
	 Sem isto, cada plotagem abre o PDF no visualizador do usuário (Chrome). O pc3 só é aceito pelo nome, numa pasta do PrinterConfigPath (caminho completo falha).
	 Formato: cabeçalho + 'pmzlibcodec' + adler32 do trecho comprimido, tamanho aberto e tamanho comprimido (4 bytes cada) + zlib."
	| de b s i t novo z a c |
	de := (caminhos findTokens: ';') collect: [:d | (d last = $\ ifTrue: [d] ifFalse: [d , '\']) , 'DWG To PDF.pc3'].
	de := de detect: [:f | f asFileEntry exists] ifNone: [^ImperiumAcadErro signal: 'não achei o DWG To PDF.pc3'].
	b := de asFileEntry binaryContents.
	i := (b asString indexOfSubCollection: 'pmzlibcodec' startingAt: 1) + 11.
	i = 11 ifTrue: [^ImperiumAcadErro signal: 'formato desconhecido: ' , de].
	t := (ZLibReadStream on: (b copyFrom: i + 12 to: b size)) upToEnd asByteArray asString.
	s := t copyReplaceAll: ('name="View_New_File' , String lfString , '  value=TRUE') with: ('name="View_New_File' , String lfString , '  value=FALSE').
	(s includesSubString: ('name="View_New_File' , String lfString , '  value=FALSE')) ifFalse: [^ImperiumAcadErro signal: 'o pc3 não tem a opção View_New_File: ' , de].
	z := ZLibWriteStream on: (ByteArray new: 4000).
	z nextPutAll: s asByteArray; close.
	z := z encodedStream contents.
	novo := (b copyFrom: 1 to: i + 11) copy.
	a := 1. c := 0.
	z do: [:x | a := a + x \\ 65521. c := c + a \\ 65521].
	novo uint32At: i put: c * 65536 + a.
	novo uint32At: i + 4 put: s size; uint32At: i + 8 put: z size.
	self class pastaDoPc3 asDirectoryEntry assureExistence.
	(self class pastaDoPc3 , '\IMPERIUM DWG To PDF.pc3') asFileEntry forceWriteStreamDo: [:w | w binary. w nextPutAll: novo , z]! !

!ImperiumAcad methodsFor: 'documentos'!
soPropria: oque
	propria ifFalse: [^ImperiumAcadErro signal: 'RECUSADO: ' , oque , ' só na instância própria, nunca no AutoCAD do usuário']! !

!ImperiumAcad methodsFor: 'documentos'!
novo
	"Desenho novo em metros."
	^self novoEm: 6! !

!ImperiumAcad methodsFor: 'documentos'!
novoEm: insunits
	"insunits: 4 = mm, 5 = cm, 6 = m."
	| d |
	self soPropria: 'criar desenho'.
	d := ImperiumAcadDesenho new acad: self doc: ((self aplicacao ler: 'Documents') chamar: 'Add' com: #('acadiso.dwt')).
	d preparaNovo: insunits.
	^d! !

!ImperiumAcad methodsFor: 'documentos'!
abreSoLeitura: umCaminho
	"Abre o DWG só para ler (não se grava)."
	self soPropria: 'abrir arquivo'.
	umCaminho asFileEntry exists ifFalse: [^ImperiumAcadErro signal: 'não existe: ' , umCaminho].
	^ImperiumAcadDesenho new acad: self doc: ((self aplicacao ler: 'Documents') chamar: 'Open' com: {umCaminho. true})! !

!ImperiumAcad methodsFor: 'documentos'!
copiaDe: umDwg em: destino
	"Copia o DWG para um arquivo novo, confere o SHA-256 e abre a cópia para trabalhar. O original nunca é aberto."
	| alvo h |
	self soPropria: 'abrir arquivo'.
	umDwg asFileEntry exists ifFalse: [^ImperiumAcadErro signal: 'não existe: ' , umDwg].
	alvo := self class confereSaida: destino.
	h := self class sha256: umDwg.
	alvo asFileEntry binaryContents: umDwg asFileEntry binaryContents.
	(self class sha256: alvo) = h ifFalse: [^ImperiumAcadErro signal: 'a cópia saiu diferente do original: ' , alvo].
	^(ImperiumAcadDesenho new acad: self doc: ((self aplicacao ler: 'Documents') chamar: 'Open' com: {alvo})) origem: umDwg hash: h caminho: alvo! !

!ImperiumAcad methodsFor: 'documentos'!
ativo
	"Documento ativo, para ler."
	(((self aplicacao ler: 'Documents') ler: 'Count') = 0) ifTrue: [^ImperiumAcadErro signal: 'nenhum documento aberto'].
	^ImperiumAcadDesenho new acad: self doc: (self aplicacao ler: 'ActiveDocument')! !

!ImperiumAcad methodsFor: 'documentos'!
escreverEm: nomeDoAtivo fazendo: umBloco
	"Escrita no documento ativo, que tem que se chamar nomeDoAtivo; tudo numa marca de desfazer (1 Ctrl+Z). Não salva: quem salva é o usuário."
	| d |
	d := self ativo.
	d nome asLowercase = nomeDoAtivo asLowercase ifFalse: [
		^ImperiumAcadErro signal: 'RECUSADO: o documento ativo é ''' , d nome , ''', não ''' , nomeDoAtivo , ''''].
	^d naMarca: [umBloco value: d]! !

!ImperiumAcadDesenho methodsFor: 'preparar'!
acad: a doc: d
	acad := a. doc := d. aberto := true. emMarca := false.
	nome := d ler: 'Name'.
	caminho := d ler: 'FullName'! !

!ImperiumAcadDesenho methodsFor: 'preparar'!
origem: o hash: h caminho: c
	origem := o. hashOrigem := h. caminho := c! !

!ImperiumAcadDesenho methodsFor: 'preparar'!
preparaNovo: insunits
	self var: 'INSUNITS' valor: insunits; var: 'MEASUREMENT' valor: 1; var: 'BACKGROUNDPLOT' valor: 0;
		var: 'PSLTSCALE' valor: 1; var: 'FILLMODE' valor: 1.
	self estiloDeTexto: 'ARIAL' fonte: 'Arial'.
	self doc gravar: 'ActiveTextStyle' valor: ((self doc ler: 'TextStyles') item: 'ARIAL')! !

!ImperiumAcadDesenho methodsFor: 'acesso'!
doc
	aberto ifFalse: [^ImperiumAcadErro signal: 'o desenho já foi fechado: ' , nome].
	^doc! !

!ImperiumAcadDesenho methodsFor: 'acesso'!
acad
	^acad! !

!ImperiumAcadDesenho methodsFor: 'acesso'!
nome
	^nome! !

!ImperiumAcadDesenho methodsFor: 'acesso'!
caminho
	^caminho! !

!ImperiumAcadDesenho methodsFor: 'acesso'!
model
	^model ifNil: [model := ImperiumAcadEspaco new desenho: self objeto: (self doc ler: 'ModelSpace')]! !

!ImperiumAcadDesenho methodsFor: 'acesso'!
mmPorUnidade
	"Milímetros por unidade do desenho, pelo INSUNITS."
	| u |
	u := self var: 'INSUNITS'.
	^({1 -> 25.4. 2 -> 304.8. 4 -> 1.0. 5 -> 10.0. 6 -> 1000.0. 7 -> 1000000.0} asDictionary)
		at: u ifAbsent: [ImperiumAcadErro signal: 'desenho sem unidade (INSUNITS ' , u printString , ')']! !

!ImperiumAcadDesenho methodsFor: 'acesso'!
resumo
	^nome , ': ' , ((self doc ler: 'ModelSpace') ler: 'Count') printString , ' entidades no Model, ' ,
		((self doc ler: 'Layers') ler: 'Count') printString , ' camadas, layout ' , ((self doc ler: 'ActiveLayout') ler: 'Name') ,
		', INSUNITS ' , (self var: 'INSUNITS') printString , ', FILEDIA ' , (self var: 'FILEDIA') printString ,
		', CMDACTIVE ' , (self var: 'CMDACTIVE') printString! !

!ImperiumAcadDesenho methodsFor: 'acesso'!
printOn: aStream
	aStream nextPutAll: 'ImperiumAcadDesenho '; nextPutAll: nome asString.
	aberto ifFalse: [aStream nextPutAll: ' (fechado)']! !

!ImperiumAcadDesenho methodsFor: 'escrita'!
escreve: umBloco
	"Toda escrita passa aqui. Instância própria: livre. AutoCAD do usuário: só dentro de naMarca:, e com o mesmo documento ainda ativo."
	acad propria ifTrue: [^umBloco value].
	emMarca ifFalse: [^ImperiumAcadErro signal: 'RECUSADO: no AutoCAD do usuário, escreva por escreverEm: ''' , nome , ''' fazendo: [...]'].
	((acad aplicacao ler: 'ActiveDocument') ler: 'Name') = nome
		ifFalse: [^ImperiumAcadErro signal: 'RECUSADO: o usuário trocou de desenho; nada mais foi escrito'].
	^umBloco value! !

!ImperiumAcadDesenho methodsFor: 'escrita'!
naMarca: umBloco
	"Um Ctrl+Z desfaz tudo o que o bloco fez. FILEDIA volta a 1 no fim."
	emMarca ifTrue: [^umBloco value].
	self doc chamar: 'StartUndoMark'.
	emMarca := true.
	^umBloco ensure: [
		emMarca := false.
		[self doc chamar: 'EndUndoMark'. self doc chamar: 'SetVariable' com: #('FILEDIA' 1)] on: ImperiumComErro do: [:e | nil]]! !

!ImperiumAcadDesenho methodsFor: 'variaveis'!
var: n
	^self doc chamar: 'GetVariable' com: {n}! !

!ImperiumAcadDesenho methodsFor: 'variaveis'!
var: n valor: v
	^self escreve: [self doc chamar: 'SetVariable' com: {n. v}. v]! !

!ImperiumAcadDesenho methodsFor: 'variaveis'!
vars: nomes
	"Uma linha: NOME=valor ..."
	^nomes inject: '' into: [:a :n | a , (a isEmpty ifTrue: [''] ifFalse: [' ']) , n , '=' ,
		([(self var: n) printString] on: ImperiumComErro do: [:e | '?'])]! !

!ImperiumAcadDesenho methodsFor: 'camadas'!
camadas
	"ImperiumTabela: nome cor tipo espessura (mm; -1 = padrão) ligada congelada travada plota"
	^ImperiumTabela colunas: #('nome' 'cor' 'tipo' 'espessura' 'ligada' 'congelada' 'travada' 'plota')
		linhas: ((self doc ler: 'Layers') itens collect: [:l | | e |
			e := l ler: 'Lineweight'.
			{l ler: 'Name'. l ler: 'Color'. l ler: 'Linetype'. e < 0 ifTrue: [-1] ifFalse: [e / 100.0].
				l ler: 'LayerOn'. l ler: 'Freeze'. l ler: 'Lock'. l ler: 'Plottable'}]) asArray! !

!ImperiumAcadDesenho methodsFor: 'camadas'!
camada: n cor: c
	^self camada: n cor: c tipo: nil espessura: nil! !

!ImperiumAcadDesenho methodsFor: 'camadas'!
camada: n cor: c tipo: t espessura: mm
	"Cria ou ajusta a camada. t: tipo de linha do acadiso.lin, ou nil; mm: espessura (0.30), ou nil."
	^self escreve: [ | l |
		l := (self doc ler: 'Layers') chamar: 'Add' com: {n}.
		l gravar: 'Color' valor: c.
		t ifNotNil: [self carregaTipo: t. l gravar: 'Linetype' valor: t].
		mm ifNotNil: [l gravar: 'Lineweight' valor: (mm * 100) rounded].
		l]! !

!ImperiumAcadDesenho methodsFor: 'camadas'!
naoPlota: n
	^self escreve: [((self doc ler: 'Layers') item: n) gravar: 'Plottable' valor: false]! !

!ImperiumAcadDesenho methodsFor: 'camadas'!
carregaTipo: t
	| ts |
	ts := self doc ler: 'Linetypes'.
	(ts itens anySatisfy: [:x | (x ler: 'Name') asLowercase = t asLowercase]) ifFalse: [ts chamar: 'Load' com: {t. 'acadiso.lin'}]! !

!ImperiumAcadDesenho methodsFor: 'estilos'!
estiloDeTexto: n fonte: f
	^self escreve: [ | ts |
		ts := (self doc ler: 'TextStyles') chamar: 'Add' com: {n}.
		ts chamar: 'SetFont' com: {f. false. false. 0. 34}.
		ts]! !

!ImperiumAcadDesenho methodsFor: 'estilos'!
estiloDeCota: n escala: f casas: casas
	"Estilo com texto de 2,5 mm de papel e traço arquitetônico, vírgula decimal, linhas de chamada de 2,5 mm. f = unidades do desenho por mm de papel (1:50 em metro = 0.05).
	 O DIMDSEP recusa inteiro por COM: vai em texto."
	^self escreve: [ | ds |
		{{'DIMTXSTY'. 'ARIAL'}. {'DIMTXT'. 2.5}. {'DIMGAP'. 0.6}. {'DIMTAD'. 1}. {'DIMTIH'. 0}. {'DIMTOH'. 0}. {'DIMTIX'. 1}. {'DIMTMOVE'. 2}. {'DIMTOFL'. 1}.
		  {'DIMLUNIT'. 2}. {'DIMDEC'. casas}. {'DIMZIN'. 0}. {'DIMRND'. 0.0}. {'DIMBLK'. '_ArchTick'}. {'DIMASZ'. 1.5}. {'DIMTSZ'. 0.0}.
		  {'DIMEXE'. 1.2}. {'DIMEXO'. 0.0}. {'DIMFXLON'. 1}. {'DIMFXL'. 2.5}. {'DIMLFAC'. 1.0}. {'DIMADEC'. 0}. {'DIMSCALE'. f asFloat}. {'DIMDSEP'. ','}} do: [:p |
			self var: p first valor: p second].
		ds := (self doc ler: 'DimStyles') chamar: 'Add' com: {n}.
		ds chamar: 'CopyFrom' com: {self doc}.
		n]! !

!ImperiumAcadDesenho methodsFor: 'blocos'!
bloco: n base: p com: umBloco
	"Define o bloco n; umBloco recebe o espaço da definição e desenha nele."
	((self doc ler: 'Blocks') itens anySatisfy: [:b | (b ler: 'Name') asLowercase = n asLowercase])
		ifTrue: [^ImperiumAcadErro signal: 'o bloco já existe: ' , n].
	^self escreve: [ | e |
		e := ImperiumAcadEspaco new desenho: self objeto: ((self doc ler: 'Blocks') chamar: 'Add' com: {ImperiumAcadEspaco pt: p. n}).
		umBloco value: e.
		e]! !

!ImperiumAcadDesenho methodsFor: 'blocos'!
blocos
	"Nomes dos blocos definidos (sem os de layout nem os anônimos)."
	^((self doc ler: 'Blocks') itens collect: [:b | b ler: 'Name']) asArray reject: [:n | n first = $*]! !

!ImperiumAcadDesenho methodsFor: 'handles'!
handle: h
	"Objeto COM do handle."
	^[self doc chamar: 'HandleToObject' com: {h}] on: ImperiumComErro do: [:e | ImperiumAcadErro signal: 'não há entidade com o handle ' , h printString]! !

!ImperiumAcadDesenho methodsFor: 'handles'!
trocaTexto: h por: texto
	"TEXT, MTEXT e atributo: o conteúdo. Cota: o texto por cima da medida ('' devolve a medida). Answer 'antigo -> novo'."
	| o t campo antigo |
	o := self handle: h.
	t := o ler: 'ObjectName'.
	campo := (t includesSubString: 'Dimension') ifTrue: ['TextOverride'] ifFalse: [
		(#('AcDbText' 'AcDbMText' 'AcDbAttribute' 'AcDbAttributeDefinition') includes: t)
			ifTrue: ['TextString'] ifFalse: [^ImperiumAcadErro signal: 'o handle ' , h , ' é ' , t , ', não texto nem cota']].
	antigo := o ler: campo.
	self escreve: [o gravar: campo valor: texto].
	^h , ': ' , antigo printString , ' -> ' , (o ler: campo) printString! !

!ImperiumAcadDesenho methodsFor: 'handles'!
move: handles paraCamada: n
	"Answer quantas mudaram. A camada tem que existir."
	self camadaExiste: n.
	^self escreve: [handles do: [:h | (self handle: h) gravar: 'Layer' valor: n]. handles size]! !

!ImperiumAcadDesenho methodsFor: 'handles'!
moveTudoDa: de paraCamada: para
	"Todas as entidades do Model e das folhas que estão na camada de. Answer quantas."
	| k |
	self camadaExiste: de; camadaExiste: para.
	k := 0.
	self escreve: [self espacos do: [:e | e objeto itens do: [:x |
		(x ler: 'Layer') asLowercase = de asLowercase ifTrue: [x gravar: 'Layer' valor: para. k := k + 1].
		x soltar]]].
	^k! !

!ImperiumAcadDesenho methodsFor: 'handles'!
camadaExiste: n
	((self doc ler: 'Layers') itens anySatisfy: [:l | (l ler: 'Name') asLowercase = n asLowercase])
		ifFalse: [^ImperiumAcadErro signal: 'camada inexistente: ' , n]! !

!ImperiumAcadDesenho methodsFor: 'leitura'!
espacos
	"Model e folhas, como ImperiumAcadEspaco."
	^(self doc ler: 'Layouts') itens asArray collect: [:l | ImperiumAcadEspaco new desenho: self objeto: (l ler: 'Block')]! !

!ImperiumAcadDesenho methodsFor: 'leitura'!
layouts
	^((self doc ler: 'Layouts') itens asArray sort: [:a :b | (a ler: 'TabOrder') <= (b ler: 'TabOrder')]) collect: [:l | l ler: 'Name']! !

!ImperiumAcadDesenho methodsFor: 'leitura'!
inventario
	"ImperiumTabela espaço, tipo, camada, n de tudo o que está no Model e nas folhas."
	| ls |
	ls := OrderedCollection new.
	(self doc ler: 'Layouts') itens do: [:l | | d n |
		n := l ler: 'Name'. d := Dictionary new.
		(l ler: 'Block') itens do: [:e | | k |
			k := {n. e ler: 'ObjectName'. e ler: 'Layer'}.
			d at: k put: (d at: k ifAbsent: [0]) + 1.
			e soltar].
		(d keys asArray sort: [:a :b | (a second , ' ' , a third) <= (b second , ' ' , b third)]) do: [:k | ls add: k , {d at: k}]].
	^ImperiumTabela colunas: #('espaco' 'tipo' 'camada' 'n') linhas: ls asArray! !

!ImperiumAcadDesenho methodsFor: 'leitura'!
selecao
	"O que está selecionado na tela: ImperiumTabela handle, tipo, camada. Por índice: o enumerador deste conjunto vem vazio."
	| ss |
	ss := self doc ler: 'PickfirstSelectionSet'.
	^ImperiumTabela colunas: #('handle' 'tipo' 'camada')
		linhas: ((0 to: (ss ler: 'Count') - 1) asArray collect: [:i | | e | e := ss item: i. {e ler: 'Handle'. e ler: 'ObjectName'. e ler: 'Layer'}])! !

!ImperiumAcadDesenho methodsFor: 'manutencao'!
purgeAudit
	^self escreve: [
		3 timesRepeat: [self doc chamar: 'PurgeAll'].
		self doc chamar: 'AuditInfo' com: {true}.
		'PURGE + AUDIT ok']! !

!ImperiumAcadDesenho methodsFor: 'manutencao'!
lisp: expressao
	"Roda a expressão AutoLISP na linha de comando e answer o resultado em texto (volta pela USERS1, até 460 caracteres). Erro de LISP vira erro em uma linha."
	^self escreve: [ | v n |
		self doc chamar: 'SetVariable' com: #('USERS1' '').
		self doc chamar: 'SendCommand' com: {'(progn (vl-load-com) (setvar "USERS1" ((lambda (r / s) (setq s (if (vl-catch-all-error-p r) (strcat "@@ERRO " (vl-catch-all-error-message r)) (vl-princ-to-string r))) (if (> (strlen s) 460) (substr s 1 460) (if (= s "") " " s))) (vl-catch-all-apply (function (lambda () ' , expressao , '))))) (princ)) '}.
		n := 0.
		[v := self var: 'USERS1'. v = '' and: [(n := n + 1) < 150]] whileTrue: [ImperiumCom pausa: 200].
		v = '' ifTrue: [^ImperiumAcadErro signal: 'o LISP não respondeu em 30 s (parênteses abertos ou comando esperando resposta): ' , expressao].
		(v beginsWith: '@@ERRO ') ifTrue: [^ImperiumAcadErro signal: 'LISP: ' , (v copyFrom: 8 to: v size)].
		v withBlanksTrimmed]! !

!ImperiumAcadDesenho methodsFor: 'manutencao'!
georrefAngulo: graus escala: f x: tx y: ty
	"Transformação de Helmert no Model inteiro: gira e escala pela origem, depois move. Answer quantas entidades."
	| ob o pi2 |
	pi2 := Float pi / 180.
	^self escreve: [
		ob := self model objeto itens.
		o := ImperiumAcadEspaco pt: #(0 0).
		ob do: [:e |
			graus = 0 ifFalse: [e chamar: 'Rotate' com: {o. graus * pi2}].
			f = 1 ifFalse: [e chamar: 'ScaleEntity' com: {o. f asFloat}].
			e chamar: 'Move' com: {o. ImperiumAcadEspaco pt: {tx. ty}}.
			e soltar].
		ob size]! !

!ImperiumAcadDesenho methodsFor: 'folhas'!
tamanhoDe: papel
	"{largura altura} em mm, paisagem."
	^({'A4' -> #(297.0 210.0). 'A3' -> #(420.0 297.0). 'A2' -> #(594.0 420.0). 'A1' -> #(841.0 594.0). 'A0' -> #(1189.0 841.0)} asDictionary)
		at: papel ifAbsent: [ImperiumAcadErro signal: 'papel desconhecido: ' , papel printString , ' (A0 a A4)']! !

!ImperiumAcadDesenho methodsFor: 'folhas'!
folha: n papel: papel com: umBloco
	"Folha nova, paisagem, 1:1 em mm, DWG To PDF e monochrome.ctb; umBloco recebe a ImperiumAcadFolha."
	^self folha: n papel: papel ctb: 'monochrome.ctb' com: umBloco! !

!ImperiumAcadDesenho methodsFor: 'folhas'!
folha: n papel: papel ctb: ctb com: umBloco
	| tam f |
	tam := self tamanhoDe: papel.
	(self layouts anySatisfy: [:x | x asLowercase = n asLowercase]) ifTrue: [^ImperiumAcadErro signal: 'a folha já existe: ' , n].
	^self escreve: [ | l midia |
		l := (self doc ler: 'Layouts') chamar: 'Add' com: {n}.
		l gravar: 'ConfigName' valor: 'DWG To PDF.pc3'.
		l chamar: 'RefreshPlotDeviceInfo'.
		midia := (l chamar: 'GetCanonicalMediaNames') asArray detect: [:m |
			m beginsWith: 'ISO_full_bleed_' , papel , '_(' , (self duasCasas: tam first)] ifNone: [ImperiumAcadErro signal: 'o DWG To PDF não tem o papel ' , papel].
		l gravar: 'CanonicalMediaName' valor: midia.
		l gravar: 'PaperUnits' valor: 1; gravar: 'PlotType' valor: 5; gravar: 'UseStandardScale' valor: true; gravar: 'StandardScale' valor: 16;
			gravar: 'PlotRotation' valor: 0; gravar: 'StyleSheet' valor: ctb; gravar: 'PlotWithPlotStyles' valor: true;
			gravar: 'PlotWithLineweights' valor: true; gravar: 'PlotHidden' valor: false.
		self doc gravar: 'ActiveLayout' valor: l.
		f := ImperiumAcadFolha new desenho: self objeto: (self doc ler: 'PaperSpace').
		f nome: n largura: tam first altura: tam second.
		umBloco value: f.
		f]! !

!ImperiumAcadDesenho methodsFor: 'folhas'!
duasCasas: x
	"297.0 -> '297.00'"
	^x truncated printString , '.' , (((x - x truncated) * 100) rounded printString padded: #left to: 2 with: $0)! !

!ImperiumAcadDesenho methodsFor: 'folhas'!
apagaFolhas: nomes
	^self escreve: [(self doc ler: 'Layouts') itens do: [:l | (nomes includes: (l ler: 'Name')) ifTrue: [l chamar: 'Delete']]]! !

!ImperiumAcadDesenho methodsFor: 'folhas'!
ativa: nomeDoLayout
	^self escreve: [self doc gravar: 'ActiveLayout' valor: ((self doc ler: 'Layouts') item: nomeDoLayout)]! !

!ImperiumAcadDesenho methodsFor: 'plotar'!
plota: nomeDoLayout em: umPdf
	"PDF de uma folha, pela configuração de página que ela tem. Answer o caminho."
	| p ok |
	p := acad class confereSaida: umPdf.
	self ativa: nomeDoLayout.
	self escreve: [self doc chamar: 'SetVariable' com: #('BACKGROUNDPLOT' 0). (self doc ler: 'ActiveLayout') chamar: 'RefreshPlotDeviceInfo'].
	ok := (self doc ler: 'Plot') chamar: 'PlotToFile' com: {p. acad pc3DePdf}.
	(ok == true and: [p asFileEntry exists]) ifFalse: [^ImperiumAcadErro signal: 'a plotagem não saiu: ' , nomeDoLayout].
	^p! !

!ImperiumAcadDesenho methodsFor: 'plotar'!
plotaTudoEm: umPdf
	"Todas as folhas (menos o Model), na ordem das abas, num PDF só. Answer quantas páginas."
	| p partes |
	p := acad class confereSaida: umPdf.
	partes := (self layouts reject: [:n | n = 'Model']) withIndexCollect: [:n :i | self plota: n em: p , '.' , i printString , '.pdf'].
	^[ImperiumAcadPdf junta: partes em: p] ensure: [partes do: [:x | x asFileEntry delete]]! !

!ImperiumAcadDesenho methodsFor: 'plotar'!
plotaJanela: r em: umArquivo
	"Imagem de conferência do Model na janela {x0. y0. x1. y1}: .png (1600 pontos) ou .pdf (A3). A configuração de página do Model é devolvida depois."
	| p png lay guarda ok disp |
	p := acad class confereSaida: umArquivo.
	png := p asLowercase endsWith: '.png'.
	disp := png ifTrue: ['PublishToWeb PNG.pc3'] ifFalse: [acad pc3DePdf].
	^self escreve: [
		self doc gravar: 'ActiveLayout' valor: ((self doc ler: 'Layouts') item: 'Model').
		self doc chamar: 'SetVariable' com: #('BACKGROUNDPLOT' 0).
		lay := self model objeto ler: 'Layout'.
		guarda := (self doc ler: 'PlotConfigurations') chamar: 'Add' com: {'IMPERIUM_GUARDA'. true}.
		guarda chamar: 'CopyFrom' com: {lay}.
		[ | ms |
			lay chamar: 'RefreshPlotDeviceInfo'.
			lay gravar: 'ConfigName' valor: disp.
			lay chamar: 'RefreshPlotDeviceInfo'.
			ms := (lay chamar: 'GetCanonicalMediaNames') asArray.
			lay gravar: 'CanonicalMediaName' valor: (ms detect: [:m | m includesSubString: (png ifTrue: ['1600'] ifFalse: ['ISO_full_bleed_A3_(420'])] ifNone: [ms first]).
			lay chamar: 'SetWindowToPlot' com: {ImperiumCom duplos: {r first. r second}. ImperiumCom duplos: {r third. r fourth}}.
			lay gravar: 'PlotType' valor: 4; gravar: 'UseStandardScale' valor: true; gravar: 'StandardScale' valor: 0; gravar: 'CenterPlot' valor: true.
			ok := (self doc ler: 'Plot') chamar: 'PlotToFile' com: {p. disp}]
				ensure: [lay chamar: 'CopyFrom' com: {guarda}. guarda chamar: 'Delete'].
		(ok == true and: [p asFileEntry exists]) ifFalse: [ImperiumAcadErro signal: 'a imagem não saiu: ' , p].
		p]! !

!ImperiumAcadDesenho methodsFor: 'gravar'!
salvaEm: umDwg
	"Grava em arquivo novo (formato 2018), nunca por cima. Só na instância própria. Answer o caminho."
	| p |
	acad soPropria: 'gravar'.
	p := acad class confereSaida: umDwg.
	self doc chamar: 'SaveAs' com: {p. 64}.
	p asFileEntry exists ifFalse: [^ImperiumAcadErro signal: 'não gravou: ' , p].
	nome := self doc ler: 'Name'. caminho := p.
	^p! !

!ImperiumAcadDesenho methodsFor: 'gravar'!
salva
	"Grava na própria cópia de trabalho (copiaDe:em:) ou no arquivo já criado por salvaEm:."
	acad soPropria: 'gravar'.
	(caminho isNil or: [caminho isEmpty]) ifTrue: [^ImperiumAcadErro signal: 'desenho ainda sem arquivo: use salvaEm:'].
	(self doc ler: 'ReadOnly') ifTrue: [^ImperiumAcadErro signal: 'desenho aberto só para leitura: use salvaEm:'].
	self doc chamar: 'Save'.
	^caminho! !

!ImperiumAcadDesenho methodsFor: 'gravar'!
originalIntacto
	"true se o original de copiaDe:em: continua com o mesmo SHA-256."
	origem ifNil: [^ImperiumAcadErro signal: 'este desenho não é cópia de outro'].
	^(acad class sha256: origem) = hashOrigem! !

!ImperiumAcadDesenho methodsFor: 'gravar'!
fecha
	"Fecha sem salvar. Só na instância própria."
	acad soPropria: 'fechar'.
	aberto ifFalse: [^self].
	self doc chamar: 'Close' com: {false}.
	aberto := false. model := nil! !

!ImperiumAcadEspaco class methodsFor: 'pontos'!
pt: p
	p isPoint ifTrue: [^ImperiumCom duplos: {p x. p y. 0.0}].
	^ImperiumCom duplos: {p first. p second. p size > 2 ifTrue: [p third] ifFalse: [0.0]}! !

!ImperiumAcadEspaco methodsFor: 'acesso'!
desenho: d objeto: o
	desenho := d. objeto := o! !

!ImperiumAcadEspaco methodsFor: 'acesso'!
objeto
	^objeto! !

!ImperiumAcadEspaco methodsFor: 'acesso'!
camada: n
	camada := n! !

!ImperiumAcadEspaco methodsFor: 'acesso'!
rgb: umRgb
	"{r. g. b} para o que vier depois; nil volta à cor da camada."
	rgb := umRgb! !

!ImperiumAcadEspaco methodsFor: 'acesso'!
estiloDeTexto: n
	estiloTexto := n! !

!ImperiumAcadEspaco methodsFor: 'acesso'!
estiloDeCota: n
	estiloCota := n! !

!ImperiumAcadEspaco methodsFor: 'acesso'!
tamanho
	^objeto ler: 'Count'! !

!ImperiumAcadEspaco methodsFor: 'acesso'!
printOn: aStream
	aStream nextPutAll: self class name; space; nextPutAll: (objeto ler: 'Name'); nextPutAll: ': '; print: self tamanho; nextPutAll: ' entidades'! !

!ImperiumAcadEspaco methodsFor: 'desenhar'!
pt: p
	^self class pt: p! !

!ImperiumAcadEspaco methodsFor: 'desenhar'!
cria: metodo com: args
	"Cria a entidade e põe a camada e a cor correntes."
	^desenho escreve: [self veste: (objeto chamar: metodo com: args)]! !

!ImperiumAcadEspaco methodsFor: 'desenhar'!
veste: ob
	camada ifNotNil: [ob gravar: 'Layer' valor: camada].
	rgb ifNotNil: [ob gravar: 'TrueColor' valor: (desenho acad cor: rgb)].
	^ob! !

!ImperiumAcadEspaco methodsFor: 'desenhar'!
linhaDe: a a: b
	^self cria: 'AddLine' com: {self pt: a. self pt: b}! !

!ImperiumAcadEspaco methodsFor: 'desenhar'!
poli: pts
	^self poli: pts fechada: false! !

!ImperiumAcadEspaco methodsFor: 'desenhar'!
poli: pts fechada: f
	| c ob |
	c := OrderedCollection new.
	pts do: [:p | p isPoint ifTrue: [c add: p x; add: p y] ifFalse: [c add: p first; add: p second]].
	ob := self cria: 'AddLightWeightPolyline' com: {ImperiumCom duplos: c}.
	f ifTrue: [ob gravar: 'Closed' valor: true].
	^ob! !

!ImperiumAcadEspaco methodsFor: 'desenhar'!
retangulo: r
	"r = {x0. y0. x1. y1}"
	^self poli: {{r first. r second}. {r third. r second}. {r third. r fourth}. {r first. r fourth}} fechada: true! !

!ImperiumAcadEspaco methodsFor: 'desenhar'!
circulo: c raio: r
	^self cria: 'AddCircle' com: {self pt: c. r asFloat}! !

!ImperiumAcadEspaco methodsFor: 'desenhar'!
arco: c raio: r de: g0 ate: g1
	"graus, no sentido anti-horário"
	^self cria: 'AddArc' com: {self pt: c. r asFloat. g0 * Float pi / 180. g1 * Float pi / 180}! !

!ImperiumAcadEspaco methodsFor: 'textos'!
texto: s em: p altura: h
	^self texto: s em: p altura: h giro: 0 alinhado: #esquerda! !

!ImperiumAcadEspaco methodsFor: 'textos'!
texto: s em: p altura: h giro: g alinhado: a
	"a: #esquerda (pela base), #meioEsquerda, #centro, #meioDireita (pelo meio da altura)"
	| ob |
	ob := self cria: 'AddText' com: {s. self pt: p. h asFloat}.
	g = 0 ifFalse: [ob gravar: 'Rotation' valor: g * Float pi / 180].
	estiloTexto ifNotNil: [ob gravar: 'StyleName' valor: estiloTexto].
	a = #esquerda ifFalse: [
		ob gravar: 'Alignment' valor: ((#(#meioEsquerda #centro #meioDireita) indexOf: a ifAbsent: [^ImperiumAcadErro signal: 'alinhamento desconhecido: ' , a printString]) + 8).
		ob gravar: 'TextAlignmentPoint' valor: (self pt: p)].
	^ob! !

!ImperiumAcadEspaco methodsFor: 'textos'!
mtexto: s em: p largura: w altura: h
	"p = canto superior esquerdo; \P quebra a linha"
	| ob |
	ob := self cria: 'AddMText' com: {self pt: p. w asFloat. s}.
	ob gravar: 'Height' valor: h asFloat.
	estiloTexto ifNotNil: [ob gravar: 'StyleName' valor: estiloTexto].
	^ob! !

!ImperiumAcadEspaco methodsFor: 'cotas'!
cotaDe: a a: b linha: l
	"alinhada com a-b; l = ponto por onde passa a linha de cota"
	^self vesteCota: (self cria: 'AddDimAligned' com: {self pt: a. self pt: b. self pt: l})! !

!ImperiumAcadEspaco methodsFor: 'cotas'!
cotaDe: a a: b linha: l giro: g
	"girada: 0 = horizontal, 90 = vertical"
	^self vesteCota: (self cria: 'AddDimRotated' com: {self pt: a. self pt: b. self pt: l. g * Float pi / 180})! !

!ImperiumAcadEspaco methodsFor: 'cotas'!
vesteCota: ob
	estiloCota ifNotNil: [ob gravar: 'StyleName' valor: estiloCota].
	^ob! !

!ImperiumAcadEspaco methodsFor: 'hachuras'!
hachura: pts
	"Preenchimento sólido de um contorno (lista de pontos)."
	^self hachura: {pts} padrao: 'SOLID' escala: 1 angulo: 0! !

!ImperiumAcadEspaco methodsFor: 'hachuras'!
hachura: aneis padrao: n escala: e angulo: g
	"aneis: o 1º é o contorno de fora, os outros são furos. Os contornos auxiliares são apagados; fica só a hachura. e e g não valem para SOLID."
	| lacos ob |
	lacos := aneis collect: [:pts | self poli: pts fechada: true].
	^[ob := self cria: 'AddHatch' com: {1. n. false. 0}.
	  lacos withIndexDo: [:l :i | ob chamar: (i = 1 ifTrue: ['AppendOuterLoop'] ifFalse: ['AppendInnerLoop']) com: {ImperiumCom objetos: {l}}].
	  n = 'SOLID' ifFalse: [
		ob gravar: 'PatternScale' valor: e asFloat.
		ob gravar: 'PatternAngle' valor: g * Float pi / 180].
	  ob chamar: 'Evaluate'.
	  ob]
		ensure: [lacos do: [:l | l chamar: 'Delete'. l soltar]]! !

!ImperiumAcadEspaco methodsFor: 'blocos'!
atributo: tag valor: v em: p altura: h
	"Definição de atributo (dentro de bloco:base:com:)."
	^self cria: 'AddAttribute' com: {h asFloat. 0. tag. self pt: p. tag. v}! !

!ImperiumAcadEspaco methodsFor: 'blocos'!
insere: n em: p
	^self insere: n em: p escala: 1 giro: 0! !

!ImperiumAcadEspaco methodsFor: 'blocos'!
insere: n em: p escala: e giro: g
	^self cria: 'InsertBlock' com: {self pt: p. n. e asFloat. e asFloat. e asFloat. g * Float pi / 180}! !

!ImperiumAcadEspaco methodsFor: 'blocos'!
insere: n em: p escala: e giro: g atributos: umDicionario
	| ob |
	ob := self insere: n em: p escala: e giro: g.
	(ob chamar: 'GetAttributes') do: [:a |
		(umDicionario at: (a ler: 'TagString') ifAbsent: [nil]) ifNotNil: [:v | a gravar: 'TextString' valor: v]].
	^ob! !

!ImperiumAcadEspaco methodsFor: 'blocos'!
xref: umDwg em: p escala: e
	"Referência externa em overlay."
	| n |
	umDwg asFileEntry exists ifFalse: [^ImperiumAcadErro signal: 'não existe: ' , umDwg].
	n := ImperiumPrograma nomeDoArquivo: umDwg.
	^self cria: 'AttachExternalReference' com: {umDwg. n copyFrom: 1 to: n size - 4. self pt: p. e asFloat. e asFloat. e asFloat. 0.0. true}! !

!ImperiumAcadFolha methodsFor: 'acesso'!
nome: n largura: w altura: h
	nome := n. largura := w. altura := h! !

!ImperiumAcadFolha methodsFor: 'acesso'!
nome
	^nome! !

!ImperiumAcadFolha methodsFor: 'acesso'!
largura
	^largura! !

!ImperiumAcadFolha methodsFor: 'acesso'!
altura
	^altura! !

!ImperiumAcadFolha methodsFor: 'viewports'!
viewportEm: c largura: w altura: h alvo: p escala: e
	"Viewport travada com centro c na folha (mm), mostrando o ponto p do Model no centro, em 1:e.
	 O ZoomCenter recusa o AutoCAD invisível. A viewport nova nasce com o centro de vista no meio da folha, e o alvo desconta esse meio
	 (lido por COM antes de plotar, o centro viria com o valor antigo, em polegadas: por isso sai do tamanho do papel)."
	^desenho escreve: [ | v q |
		q := p isPoint ifTrue: [{p x. p y}] ifFalse: [p].
		v := self cria: 'AddPViewport' com: {self pt: c. w asFloat. h asFloat}.
		v chamar: 'Display' com: {true}.
		v gravar: 'Target' valor: (self pt: {q first - (largura / 2). q second - (altura / 2)}).
		v gravar: 'CustomScale' valor: desenho mmPorUnidade / e asFloat.
		v gravar: 'DisplayLocked' valor: true.
		v]! !

!ImperiumAcadFolha methodsFor: 'plotar'!
plotaEm: umPdf
	^desenho plota: nome em: umPdf! !

!ImperiumAcadVigia class methodsFor: 'criar'!
pid: p limite: segundos
	^self new pid: p limite: segundos prazo: 6! !

!ImperiumAcadVigia methodsFor: 'rodar'!
pid: p limite: segundos prazo: s
	^self pid: p limite: segundos prazo: s ram: 0! !

!ImperiumAcadVigia methodsFor: 'rodar'!
pid: p limite: segundos prazo: s ram: corte
	"Sobe o PowerShell sem janela e segue; prazo = segundos que uma modal pode ficar aberta; corte = % de RAM da máquina acima da qual,
	 em duas leituras seguidas, o processo é encerrado (0 = não olha)."
	| falha pasta |
	pid := p.
	pasta := (ImperiumWin32 variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_cad\vigia'.
	pasta asDirectoryEntry assureExistence.
	registro := pasta , '\' , p printString , '_' , Time millisecondClockValue printString , '.txt'.
	processo := ImperiumProcesso preparaPowershell: ((((self programa
		copyReplaceAll: '@PID@' with: p printString)
		copyReplaceAll: '@LIMITE@' with: segundos printString)
		copyReplaceAll: '@PRAZO@, @RAM@' with: s printString , ', ' , corte printString)
		copyReplaceAll: '@REGISTRO@' with: registro).
	falha := processo inicia.
	falha ifNotNil: [ImperiumAcadErro signal: 'o vigia não subiu: ' , falha]! !

!ImperiumAcadVigia methodsFor: 'rodar'!
encerra
	"Para o vigia (o AutoCAD já saiu). O registro vazio é apagado."
	processo ifNil: [^self].
	[processo encerraArvore] ensure: [processo fechaTudo. processo := nil].
	(self linhas allSatisfy: [:l | l beginsWith: 'vigia']) ifTrue: [registro asFileEntry exists ifTrue: [registro asFileEntry delete]]! !

!ImperiumAcadVigia methodsFor: 'consultar'!
linhas
	^registro asFileEntry exists
		ifTrue: [(ImperiumArquivo em: registro) linhas asArray]
		ifFalse: [#()]! !

!ImperiumAcadVigia methodsFor: 'consultar'!
ocorrencias
	^self linhas reject: [:l | l beginsWith: 'vigia']! !

!ImperiumAcadVigia methodsFor: 'consultar'!
registro
	^registro! !

!ImperiumAcadVigia methodsFor: 'consultar'!
printOn: aStream
	aStream nextPutAll: 'vigia do pid '; print: pid; nextPutAll: ', '; print: self ocorrencias size; nextPutAll: ' janelas canceladas'! !

!ImperiumAcadVigia methodsFor: 'programa'!
programa
	"O AutoCAD aberto por COM nasce na mesma área de trabalho de quem o abriu (a invisível, no servidor do Imperium), e o vigia, filho desta imagem, também: EnumWindows olha a área certa.
	 Modal = janela visível com dona desabilitada. Janela de andamento (Progress) não se cancela."
	^'$ErrorActionPreference=''Stop''
Add-Type -TypeDefinition @"
using System; using System.Text; using System.Collections.Generic; using System.Runtime.InteropServices; using System.Threading; using System.Diagnostics; using System.IO;
public static class ImperiumVigia {
 delegate bool P(IntPtr h, IntPtr l);
 [DllImport("user32.dll")] static extern bool EnumWindows(P p, IntPtr l);
 [DllImport("user32.dll")] static extern bool EnumChildWindows(IntPtr h, P p, IntPtr l);
 [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint p);
 [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern int GetWindowTextW(IntPtr h, StringBuilder s, int n);
 [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern int GetClassNameW(IntPtr h, StringBuilder s, int n);
 [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
 [DllImport("user32.dll")] static extern bool IsWindowEnabled(IntPtr h);
 [DllImport("user32.dll")] static extern IntPtr GetWindow(IntPtr h, uint c);
 [DllImport("user32.dll")] static extern bool PostMessageW(IntPtr h, uint m, IntPtr w, IntPtr l);
 [DllImport("kernel32.dll")] static extern int GlobalMemoryStatusEx(byte[] b);
 static uint Ram() { byte[] b = new byte[64]; b[0] = 64; GlobalMemoryStatusEx(b); return BitConverter.ToUInt32(b, 4); }
 static string Txt(IntPtr h) { StringBuilder s = new StringBuilder(300); GetWindowTextW(h, s, 300); return s.ToString().Replace("\r", " ").Replace("\n", " "); }
 static string Cls(IntPtr h) { StringBuilder s = new StringBuilder(300); GetClassNameW(h, s, 300); return s.ToString(); }
 public static void Roda(int pid, int limite, int prazo, int ram, string reg) { Thread t = new Thread(delegate() { Laco(pid, limite, prazo, ram, reg); }); t.Start(); t.Join(); }
 static void Diz(string reg, string s) { File.AppendAllText(reg, s + "\n", new UTF8Encoding(false)); }
 static void Laco(int pid, int limite, int prazo, int ram, string reg) {
  int cheia = 0;
  Diz(reg, "vigia armado");
  Dictionary<IntPtr, int> visto = new Dictionary<IntPtr, int>();
  Stopwatch rel = Stopwatch.StartNew();
  Process alvo; try { alvo = Process.GetProcessById(pid); } catch { return; }
  while (!!alvo.HasExited) {
   List<IntPtr> modais = new List<IntPtr>();
   EnumWindows(delegate(IntPtr h, IntPtr l) {
    uint q; GetWindowThreadProcessId(h, out q);
    if (q == (uint)pid && IsWindowVisible(h) && IsWindowEnabled(h)) {
     IntPtr o = GetWindow(h, 4);
     if (o !!= IntPtr.Zero && !!IsWindowEnabled(o) && Txt(h).IndexOf("Progress", StringComparison.OrdinalIgnoreCase) < 0) modais.Add(h);
    } return true; }, IntPtr.Zero);
   foreach (IntPtr h in modais) {
    int n; visto.TryGetValue(h, out n); visto[h] = ++n;
    if (n >= prazo && (n - prazo) % 5 == 0) {
     StringBuilder c = new StringBuilder();
     EnumChildWindows(h, delegate(IntPtr f, IntPtr l) { string x = Txt(f); if (Cls(f) == "Static" && x.Length > 3 && c.Length < 200) c.Append(" | ").Append(x); return true; }, IntPtr.Zero);
     Diz(reg, "janela cancelada: " + Txt(h) + " (" + Cls(h) + ")" + c);
     PostMessageW(h, 0x10, IntPtr.Zero, IntPtr.Zero);
    }
   }
   if (rel.Elapsed.TotalSeconds > limite) { Diz(reg, "TEMPO ESGOTADO: " + limite + " s, AutoCAD pid " + pid + " encerrado"); try { alvo.Kill(); } catch {} return; }
   cheia = ram > 0 && Ram() > ram ? cheia + 1 : 0;
   if (cheia >= 2) { Diz(reg, "RAM acima de " + ram + " %: pid " + pid + " encerrado"); try { alvo.Kill(); } catch {} return; }
   Thread.Sleep(1000);
  }
 }
}
"@
[ImperiumVigia]::Roda(@PID@, @LIMITE@, @PRAZO@, @RAM@, ''@REGISTRO@'')
'! !
