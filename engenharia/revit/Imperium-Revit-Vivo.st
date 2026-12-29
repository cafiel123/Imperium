'Imperium-Revit-Vivo: cliente do RevitBridge ao vivo (o que a revit_live.py faz a mais que o ImperiumRevit): biblioteca C# carregada e conferida pela versão, ensaio, diff, avisos, dicas de erro, mudanças do usuário, imagem da vista. Requer Imperium-Programas (ImperiumRevit) e nucleo\caixa (ImperiumHash). 27/12/2026.'!

Object subclass: #ImperiumCs
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Revit'!

Object subclass: #ImperiumRevitResposta
	instanceVariableNames: 'dado imagem'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Revit'!

ImperiumRevit subclass: #ImperiumRevitVivo
	instanceVariableNames: 'fixa respondeu esperas extras ultima'
	classVariableNames: 'Vivo Lib PidAberto PidsAntes PortaAberta LimiteRam'
	poolDictionaries: ''
	category: 'Imperium-Revit'!

!ImperiumCs commentStamp: '27/Dec/2026' prior: 0!
Escreve valores do Smalltalk como literais do C# do Revit. Medida entra em metro e sai em cm (a biblioteca C# trabalha em cm); folha em mm.
	ImperiumCs texto: 'a"b'.   ImperiumCs cm: 4.35  (435).   ImperiumCs pontos: {0@0. 6@4}.   ImperiumCs de: nil  (null).!

!ImperiumRevitResposta commentStamp: '27/Dec/2026' prior: 0!
Resposta de um exec: resultado saida diff avisos ms vars; erro diagnosticos desfeita dicas quando ok = false. printString = uma linha; dado = o dicionário inteiro.!

!ImperiumRevitVivo commentStamp: '27/Dec/2026' prior: 0!
C# no Revit aberto, com a biblioteca (lib\*.csx do RevitBridge + engenharia\revit\lib) já carregada.
	ImperiumRevitVivo consultar: 'Conta(BuiltInCategory.OST_Walls)'.      resultado, sem transação
	ImperiumRevitVivo ensaiar: 'UpWall("m/1", P(0,0), P(500,0))'.         roda, mostra o que mudaria e desfaz
	ImperiumRevitVivo executar: '…' transacao: 'muro'.                     uma transação (Ctrl+Z desfaz)
	ImperiumRevitVivo mudancas.   ImperiumRevitVivo foto: 'PLANTA'.   ImperiumRevitVivo abre: 'C:\x.rvt'.
	ImperiumRevitVivo abreRevit: 47105.   ImperiumRevitVivo espera: 100.   ImperiumRevitVivo fechaRevit.
Para elaborar projeto, use ImperiumRevitProjeto.!

!ImperiumCs class methodsFor: 'literais'!
texto: umTexto
	"Literal de texto; o mesmo escape do json.dumps (acento fica como está)."
	| s h |
	umTexto ifNil: [^'null'].
	s := WriteStream on: (String new: umTexto size + 8).
	s nextPut: $".
	umTexto asString do: [:c | | v |
		v := c codePoint.
		c = $" ifTrue: [s nextPutAll: '\"'] ifFalse: [
		c = $\ ifTrue: [s nextPutAll: '\\'] ifFalse: [
		v = 10 ifTrue: [s nextPutAll: '\n'] ifFalse: [
		v = 13 ifTrue: [s nextPutAll: '\r'] ifFalse: [
		v = 9 ifTrue: [s nextPutAll: '\t'] ifFalse: [
		v < 32
			ifTrue: [h := (v printStringRadix: 16) asLowercase. h := (h includes: $r) ifTrue: [h copyAfter: $r] ifFalse: [h]. s nextPutAll: '\u'; nextPutAll: (h padded: #left to: 4 with: $0)]
			ifFalse: [s nextPut: c]]]]]]].
	s nextPut: $".
	^s contents! !

!ImperiumCs class methodsFor: 'literais'!
num: n casas: k
	"Decimal com ponto, arredondado em k casas, sem zeros no fim e sem expoente."
	| f i t |
	f := 10 raisedTo: k.
	i := (n asFraction * f) rounded.
	t := (i abs \\ f) printString padded: #left to: k with: $0.
	[t notEmpty and: [t last = $0]] whileTrue: [t := t allButLast].
	^(i < 0 ifTrue: ['-'] ifFalse: ['']) , (i abs // f) printString , (t isEmpty ifTrue: [''] ifFalse: ['.' , t])! !

!ImperiumCs class methodsFor: 'literais'!
cm: metros
	^self num: metros asFraction * 100 casas: 4! !

!ImperiumCs class methodsFor: 'literais'!
cmPonto: p
	^(self cm: p x) , ', ' , (self cm: p y)! !

!ImperiumCs class methodsFor: 'literais'!
parOuNulo: p
	"new[] { x, y } em cm, como double; nil vira null"
	p ifNil: [^'null'].
	^'new double[] { ' , (self cmPonto: p) , ' }'! !

!ImperiumCs class methodsFor: 'literais'!
pontos: lista
	| s |
	s := WriteStream on: String new.
	s nextPutAll: 'new double[] { '.
	lista do: [:p | s nextPutAll: (self cmPonto: p)] separatedBy: [s nextPutAll: ', '].
	s nextPutAll: ' }'.
	^s contents! !

!ImperiumCs class methodsFor: 'literais'!
textos: lista
	| s |
	lista ifNil: [^'null'].
	s := WriteStream on: String new.
	s nextPutAll: 'new string[] { '.
	lista do: [:t | s nextPutAll: (self texto: t)] separatedBy: [s nextPutAll: ', '].
	s nextPutAll: ' }'.
	^s contents! !

!ImperiumCs class methodsFor: 'literais'!
de: x
	x ifNil: [^'null'].
	x == true ifTrue: [^'true'].
	x == false ifTrue: [^'false'].
	x isInteger ifTrue: [^x printString].
	x isNumber ifTrue: [^self num: x casas: 6].
	^self texto: x! !

!ImperiumRevitResposta class methodsFor: 'criacao'!
de: umDicionario
	^self new setDado: umDicionario! !

!ImperiumRevitResposta class methodsFor: 'dicas'!
tabelaDeDicas
	"(trecho do erro . dica), na ordem da revit_live.py"
	^#(
	#('ModificationOutsideTransaction' 'o script altera o modelo mas rodou com -q/--notx: tire o -q')
	#('Starting a new transaction is not permitted' 'o exec já abre a transação: não abra outra (ou rode com --notx e abra as suas)')
	#('NullReferenceException' 'algum K()/ByKey()/LookupParameter()/FirstOrDefault() devolveu null: confira chave, nome do parâmetro ou do tipo')
	#('tipo não encontrado' 'liste o que existe: All<WallType>().Select(t => t.Name) ou All<FamilySymbol>().Select(s => s.FamilyName + " : " + s.Name)')
	#('ShortCurveTolerance' 'o Revit recusa curva menor que ~0,8 mm: junte ou descarte o trecho antes de criar')
	#('too short' 'o Revit recusa curva menor que ~0,8 mm (doc.Application.ShortCurveTolerance): junte ou descarte o trecho')
	#('curto demais' 'o Revit recusa curva menor que ~0,8 mm (doc.Application.ShortCurveTolerance): junte ou descarte o trecho')
	#('CS0103' 'nome inexistente: variável de um exec que falhou não fica no REPL; ou é função da lib (rode ''lib'')')
	#('CS0128' 'variável já existe no REPL de um exec anterior: reutilize sem ''var'' ou troque o nome')
	#('CS1061' 'membro não existe nesse tipo: confira a API do Revit 2025 (ex.: ElementId.Value, não IntegerValue)')
	#('IntegerValue' 'Revit 2025: use ElementId.Value (long)')
	#('is read-only' 'parâmetro somente leitura: mude o parâmetro de origem (tipo, nível, restrição)')
	#('não confirmada' 'o Revit desfez a transação por erro de modelo: veja ''warnings'' na resposta')
	#('failed to insert elbow' 'o tipo não tem a conexão: tubo = preferências de roteamento com a faixa de diâmetro; eletroduto = tipo ''com conexões'' + família de curva carregada')
	#('CS0104' 'nome ambíguo entre a API do Revit e o .NET (ex.: Group): escreva Autodesk.Revit.DB.<Nome>')
	#('CS1503' 'tipo de argumento errado: muitas APIs pedem ElementId (v.Id) e não o elemento; CreateViewTemplate devolve View')
	#('timeout' 'Revit ocupado ou diálogo modal aberto: confira a janela; repita depois'))! !

!ImperiumRevitResposta methodsFor: 'criacao'!
setDado: d
	dado := d! !

!ImperiumRevitResposta methodsFor: 'acesso'!
dado
	^dado! !

!ImperiumRevitResposta methodsFor: 'acesso'!
em: chave
	^dado at: chave ifAbsent: [nil]! !

!ImperiumRevitResposta methodsFor: 'acesso'!
ok
	^(self em: 'ok') == true! !

!ImperiumRevitResposta methodsFor: 'acesso'!
resultado
	^self em: 'result'! !

!ImperiumRevitResposta methodsFor: 'acesso'!
saida
	^(self em: 'out') ifNil: ['']! !

!ImperiumRevitResposta methodsFor: 'acesso'!
diff
	^self em: 'diff'! !

!ImperiumRevitResposta methodsFor: 'acesso'!
avisos
	^(self em: 'warnings') ifNil: [#()]! !

!ImperiumRevitResposta methodsFor: 'acesso'!
erro
	^self em: 'error'! !

!ImperiumRevitResposta methodsFor: 'acesso'!
diagnosticos
	^(self em: 'diagnostics') ifNil: [#()]! !

!ImperiumRevitResposta methodsFor: 'acesso'!
desfeita
	^(self em: 'rolled_back') == true! !

!ImperiumRevitResposta methodsFor: 'acesso'!
ensaio
	^(self em: 'dry') == true! !

!ImperiumRevitResposta methodsFor: 'acesso'!
ms
	^self em: 'ms'! !

!ImperiumRevitResposta methodsFor: 'acesso'!
variaveis
	^((self em: 'vars') ifNil: [#()]) reject: [:v | v beginsWith: '_']! !

!ImperiumRevitResposta methodsFor: 'acesso'!
imagem
	^imagem! !

!ImperiumRevitResposta methodsFor: 'acesso'!
imagem: caminho
	imagem := caminho! !

!ImperiumRevitResposta methodsFor: 'acesso'!
dicas
	"até 3 dicas para o erro, na ordem da tabela"
	| t o |
	t := String streamContents: [:s |
		s nextPutAll: (self erro ifNil: ['']) asString.
		self diagnosticos do: [:d | s nextPutAll: d asString] separatedBy: [s space]].
	t := t asLowercase.
	o := OrderedCollection new.
	self class tabelaDeDicas do: [:par |
		(o size < 3 and: [t includesSubString: par first asLowercase]) ifTrue: [o add: par last]].
	^o asArray! !

!ImperiumRevitResposta methodsFor: 'texto'!
textoDoDiff
	| d c |
	d := self diff ifNil: [^'nada mudou'].
	c := d at: 'cats' ifAbsent: [nil].
	^String streamContents: [:s |
		s nextPut: $+; print: (d at: 'added'); nextPutAll: ' ~'; print: (d at: 'modified'); nextPutAll: ' -'; print: (d at: 'deleted').
		(c notNil and: [c notEmpty]) ifTrue: [
			s nextPutAll: ' ('.
			c keysAndValuesDo: [:k :v | s nextPutAll: k asString; space; nextPutAll: v asString] separatedByOn: s.
			s nextPut: $)]]! !

!ImperiumRevitResposta methodsFor: 'texto'!
mensagemDeErro
	"uma linha: erro | diagnósticos (até 3) | avisos | dica"
	| t |
	t := String streamContents: [:s |
		s nextPutAll: 'Revit: '; nextPutAll: (self erro ifNil: ['erro sem descrição']) asString.
		self desfeita ifTrue: [s nextPutAll: ' (transação desfeita)'].
		(self diagnosticos asOrderedCollection first: (self diagnosticos size min: 3)) do: [:d | s nextPutAll: ' | '; nextPutAll: d asString].
		(self avisos asOrderedCollection first: (self avisos size min: 3)) do: [:d | s nextPutAll: ' | aviso: '; nextPutAll: d asString].
		self dicas do: [:d | s nextPutAll: ' | dica: '; nextPutAll: d]].
	^(t copyReplaceAll: (String with: Character cr) with: '') copyReplaceAll: (String with: Character lf) with: ' '! !

!ImperiumRevitResposta methodsFor: 'texto'!
textoDoResultado: maximo
	| r t |
	r := self resultado ifNil: [^''].
	t := r isString ifTrue: [r] ifFalse: [ImperiumJson escrever: r].
	^t size > maximo ifTrue: [(t copyFrom: 1 to: maximo) , '… +' , (t size - maximo) printString] ifFalse: [t]! !

!ImperiumRevitResposta methodsFor: 'printing'!
printOn: s
	self ok ifFalse: [^s nextPutAll: self mensagemDeErro].
	s nextPutAll: (self ensaio ifTrue: ['ensaio (desfeito)'] ifFalse: ['ok']).
	(self textoDoResultado: 400) ifNotEmpty: [:t | s nextPutAll: ': '; nextPutAll: t].
	self diff ifNotNil: [:d | s nextPutAll: ' | '; nextPutAll: self textoDoDiff].
	self avisos ifNotEmpty: [:a | s nextPutAll: ' | '; print: a size; nextPutAll: ' avisos: '; nextPutAll: a first asString].
	self saida ifNotEmpty: [:t | s nextPutAll: ' | saída: '; nextPutAll: ((t copyFrom: 1 to: (t size min: 300)) copyReplaceAll: (String with: Character lf) with: ' / ')].
	imagem ifNotNil: [s nextPutAll: ' | imagem '; nextPutAll: imagem].
	self ms ifNotNil: [:m | s nextPutAll: ' | '; print: m; nextPutAll: ' ms']! !

!Dictionary methodsFor: '*Imperium-Revit'!
keysAndValuesDo: umBloco separatedByOn: s
	"cada par, com vírgula entre eles no stream s"
	| primeiro |
	primeiro := true.
	self keysAndValuesDo: [:k :v |
		primeiro ifFalse: [s nextPutAll: ', '].
		primeiro := false.
		umBloco value: k value: v]! !

!ImperiumRevitVivo class methodsFor: 'acesso'!
padrao
	(Vivo isKindOf: self) ifFalse: [Vivo := self new descobre; yourself].
	^Vivo! !

!ImperiumRevitVivo class methodsFor: 'acesso'!
porta: n
	^Vivo := self new porta: n; fixa: true; yourself! !

!ImperiumRevitVivo class methodsFor: 'acesso'!
esquecer
	Vivo := nil! !

!ImperiumRevitVivo class methodsFor: 'biblioteca'!
pastaDaPonte
	"Pasta do RevitBridge (o complemento do Revit e o cliente dele: lib\*.csx, abre_instancia_opcional.ps1, bin\), dita pela variável de ambiente IMPERIUM_REVITBRIDGE (sem ela, <IMPERIUM_SCRIPTS>\revit_bridge); termina em \. Vazia = sem ponte: só a biblioteca desta pasta, e abreRevit: recusa."
	| v |
	v := (ImperiumWin32 variavel: 'IMPERIUM_REVITBRIDGE') ifNil: [''].
	v := v withBlanksTrimmed copyReplaceAll: '/' with: '\'.
	v isEmpty ifTrue: [(ImperiumWin32 variavel: 'IMPERIUM_SCRIPTS') ifNotNil: [:s | s withBlanksTrimmed notEmpty ifTrue: [v := (s withBlanksTrimmed copyReplaceAll: '/' with: '\') , '\revit_bridge']]].
	(v notEmpty and: [v last ~= $\]) ifTrue: [v := v , '\'].
	^v! !

!ImperiumRevitVivo class methodsFor: 'biblioteca'!
pastaDosExtras
	^((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\revit\lib\')! !

!ImperiumRevitVivo class methodsFor: 'biblioteca'!
arquivosCsx: pasta
	^((ImperiumPasta em: pasta) arquivos: '*.csx') asArray sort: [:a :b | a nome asLowercase < b nome asLowercase]! !

!ImperiumRevitVivo class methodsFor: 'biblioteca'!
lib: comExtras
	"{fonte. hash}: os .csx da ponte em ordem de nome, como a revit_live.py junta, e depois os da engenharia\revit\lib. Relê só quando um arquivo muda."
	| arqs sinal par fonte |
	arqs := self pastaDaPonte isEmpty ifTrue: [#()] ifFalse: [self arquivosCsx: self pastaDaPonte , 'lib'].
	comExtras ifTrue: [arqs := arqs , (self arquivosCsx: self pastaDosExtras)].
	sinal := arqs collect: [:a | {a caminho. a tamanho. a data printString}].
	Lib ifNil: [Lib := Dictionary new].
	par := Lib at: comExtras ifAbsent: [nil].
	(par notNil and: [par first = sinal]) ifTrue: [^par last].
	fonte := String streamContents: [:s |
		arqs do: [:a | s nextPutAll: (self semCr: a texto)] separatedBy: [s nextPut: Character lf]].
	par := {fonte. (ImperiumHash bytes: (ImperiumWin32 utf8De: fonte) algoritmo: #sha1) copyFrom: 1 to: 12}.
	Lib at: comExtras put: {sinal. par}.
	^par! !

!ImperiumRevitVivo class methodsFor: 'biblioteca'!
semCr: t
	"quebras de linha como o Python as lê em modo texto"
	| cr lf |
	cr := String with: Character cr. lf := String with: Character lf.
	(t includes: Character cr) ifFalse: [^t].
	^(t copyReplaceAll: cr , lf with: lf) copyReplaceAll: cr with: lf! !

!ImperiumRevitVivo class methodsFor: 'atalhos'!
executar: codigo transacao: nome
	^self padrao executar: codigo transacao: nome! !

!ImperiumRevitVivo class methodsFor: 'atalhos'!
foto: vista
	^self padrao foto: vista px: 1400! !

!ImperiumRevitVivo class methodsFor: 'atalhos'!
mudancas
	^self padrao mudancas! !

!ImperiumRevitVivo class methodsFor: 'atalhos'!
abre: rvt
	^self padrao abre: rvt! !

!ImperiumRevitVivo class methodsFor: 'biblioteca'!
compila: codigo
	"Compila C# contra a API do Revit SEM abrir o Revit, com a biblioteca na frente. Answer 'ok' ou os erros. Monta o compilador (engenharia\revit\compila) no 1º uso; cerca de 3 s."
	| pasta exe origem arq r |
	origem := ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\revit\compila\').
	pasta := (ImperiumWin32 variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_compila_revit'.
	exe := pasta , '\bin\Release\net10.0\compila.dll'.
	(ImperiumProcesso powershell: 'New-Item -ItemType Directory -Force "' , pasta , '" | Out-Null; if (-not (Test-Path "' , exe , '") -or (Get-Item "' , origem , 'Program.cs").LastWriteTime -gt (Get-Item "' , exe , '").LastWriteTime) { Copy-Item "' , origem , '*" "' , pasta , '" -Force; dotnet build "' , pasta , '" -c Release -v q -nologo }') ok
		ifFalse: [^ImperiumRevitErro signal: 'o compilador de conferência não foi montado'].
	arq := pasta , '\lib.csx'.
	(ImperiumArquivo em: arq) gravar: (self lib: true) first substituindo: true.
	(ImperiumArquivo em: pasta , '\codigo.csx') gravar: codigo substituindo: true.
	r := (ImperiumProcesso programa: 'dotnet.exe' argumentos: {exe. arq. pasta , '\codigo.csx'}) limite: 100; executa.
	^(r saida includesSubString: 'ERRO') ifTrue: [r saida] ifFalse: [r ok ifTrue: ['ok'] ifFalse: [r saida , r erro]]! !

!ImperiumRevitVivo class methodsFor: 'abrir e fechar'!
abreRevit: n
	^self abreRevit: n rvt: nil! !

!ImperiumRevitVivo class methodsFor: 'abrir e fechar'!
abreRevit: n rvt: caminho
	"Sobe uma instância própria, minimizada, na porta n, pelo abre_instancia_opcional.ps1 (que responde ao aviso do complemento). Volta na hora: depois, espera:.
	 O processo nasce pelo WMI para não morrer com a ponte de processos do Imperium. Recusa com a RAM acima de limiteRam (58 %; muda com limiteRam:)."
	| cmd r ps lido |
	(self new porta: n; responde) ifTrue: [^ImperiumRevitErro signal: 'já há um RevitBridge na porta ' , n printString].
	(caminho notNil and: [caminho asFileEntry exists not]) ifTrue: [^ImperiumRevitErro signal: 'arquivo não existe: ' , caminho].
	lido := self ramLivrePara: self limiteRam.
	lido ifNotNil: [^ImperiumRevitErro signal: (self recusaDeRam: lido)].
	self pastaDaPonte isEmpty ifTrue: [^ImperiumRevitErro signal: 'defina IMPERIUM_REVITBRIDGE (pasta do RevitBridge, com o abre_instancia_opcional.ps1)'].
	PidsAntes := (ImperiumCom pidsDe: 'REVIT.EXE') asArray. PidAberto := nil. PortaAberta := n.
	ps := self pastaDaPonte , 'abre_instancia_opcional.ps1'.
	cmd := self comandoDeAbertura: ps porta: n rvt: caminho.
	r := ImperiumProcesso powershell:
		'$r = Invoke-CimMethod Win32_Process -MethodName Create -Arguments @{ CommandLine = ''' , (cmd copyReplaceAll: '''' with: '''''') , ''' }; "criado " + $r.ReturnValue'.
	(r saida includesSubString: 'criado 0') ifFalse: [^ImperiumRevitErro signal: 'o Windows não abriu o Revit: ' , ((r saida , ' ' , r erro) copyReplaceAll: (String with: Character lf) with: ' ')].
	self porta: n.
	^ImperiumCru de: 'abrindo na porta ' , n printString , '; agora: ImperiumRevitVivo espera: 100'! !

!ImperiumRevitVivo class methodsFor: 'abrir e fechar'!
limiteRam
	"RAM em uso (%) até a qual abreRevit: abre o programa"
	^LimiteRam ifNil: [58]! !

!ImperiumRevitVivo class methodsFor: 'abrir e fechar'!
limiteRam: porCento
	"De 30 a 80 (o teto de RAM da máquina); nil volta ao padrão de 58. O Revit com um projeto pequeno soma uns 20 pontos (medido: 56,8 antes, 77,5 depois): acima de 60, passa do teto de 80."
	(porCento isNil or: [porCento isNumber and: [porCento between: 30 and: 80]]) ifFalse: [^ImperiumRevitErro signal: 'limite de RAM fora de 30 a 80 %: ' , porCento printString].
	LimiteRam := porCento! !

!ImperiumRevitVivo class methodsFor: 'abrir e fechar'!
recusaDeRam: lido
	^'Revit não aberto. Lido agora: ' , lido , '. Limite para abrir: RAM ' , self limiteRam printString , ' % e CPU 80 %. Para mudar: ImperiumRevitVivo limiteRam: 60 (aceita até 80, mas o Revit soma uns 20 pontos); ou libere memória e repita abreRevit:'! !

!ImperiumRevitVivo class methodsFor: 'abrir e fechar'!
ramLivrePara: porCento
	"nil se a RAM está abaixo do limite e a CPU abaixo de 80 %, tentando por uns 30 s; senão, a última leitura do ImperiumRam status, em uma linha. Sem a família ambiente na imagem, não confere."
	| lido ram cpu medidor |
	medidor := Smalltalk at: #ImperiumRam ifAbsent: [^nil].
	5 timesRepeat: [
		lido := medidor status asString withBlanksTrimmed.
		ram := self numeroDepoisDe: 'RAM ' em: lido. cpu := self numeroDepoisDe: 'CPU ' em: lido.
		(ram notNil and: [ram < porCento and: [cpu isNil or: [cpu < 80]]]) ifTrue: [^nil].
		(ram notNil and: [ram > (porCento + 8)]) ifTrue: [^lido].
		(Delay forSeconds: 5) wait].
	^lido isEmpty ifTrue: ['sem leitura do ImperiumRam status'] ifFalse: [lido]! !

!ImperiumRevitVivo class methodsFor: 'abrir e fechar'!
numeroDepoisDe: rotulo em: texto
	"'RAM 55,4 % (…)' -> 55.4; nil se não achar"
	| i s |
	i := texto indexOfSubCollection: rotulo startingAt: 1. i = 0 ifTrue: [^nil].
	s := ((texto copyFrom: i + rotulo size to: texto size) findTokens: ' ') first copyReplaceAll: ',' with: '.'.
	^[Number readFrom: s readStream] on: Error do: [:e | e return: nil]! !

!ImperiumRevitVivo class methodsFor: 'abrir e fechar'!
comandoDeAbertura: ps1 porta: n rvt: caminho
	^'conhost.exe --headless powershell.exe -NoProfile -ExecutionPolicy Bypass -File "' , ps1 , '"' ,
		(caminho ifNil: [''] ifNotNil: [' -Rvt "' , caminho , '"']) , ' -Porta ' , n printString! !

!ImperiumRevitVivo class methodsFor: 'abrir e fechar'!
espera: segundos
	"Espera a instância aberta por abreRevit: responder. Repita enquanto disser 'ainda abrindo' (o Revit leva de 20 s a 3 min)."
	| t0 novos |
	PortaAberta ifNil: [^ImperiumRevitErro signal: 'nada a esperar: use antes abreRevit:'].
	t0 := Time millisecondClockValue.
	[self padrao responde] whileFalse: [
		Time millisecondClockValue - t0 > (segundos * 1000) ifTrue: [^ImperiumCru de: 'ainda abrindo (porta ' , PortaAberta printString , ')'].
		(Delay forSeconds: 2) wait].
	novos := (ImperiumCom pidsDe: 'REVIT.EXE') reject: [:p | PidsAntes includes: p].
	PidAberto := novos size = 1 ifTrue: [novos first] ifFalse: [nil].
	^ImperiumCru de: 'no ar na porta ' , PortaAberta printString , ', pid ' , (PidAberto ifNil: ['não identificado'] ifNotNil: [:p | p printString]) , ', ' , ((Time millisecondClockValue - t0) // 1000) printString , ' s'! !

!ImperiumRevitVivo class methodsFor: 'abrir e fechar'!
fechaRevit
	"Fecha SEM salvar a instância aberta por abreRevit: (e só ela); espera o processo sair."
	| fim |
	PidAberto ifNil: [^ImperiumRevitErro signal: 'recusado: não há Revit aberto por abreRevit: com pid conhecido'].
	(self porta: PortaAberta) sair.	"sempre a porta que abreRevit: abriu, mesmo que o padrão tenha mudado"
	fim := Time millisecondClockValue + 90000.
	[(ImperiumWin32 vivo: PidAberto) and: [Time millisecondClockValue < fim]] whileTrue: [(Delay forMilliseconds: 500) wait].
	(ImperiumWin32 vivo: PidAberto) ifTrue: [^ImperiumRevitErro signal: 'o Revit (pid ' , PidAberto printString , ') não saiu em 90 s'].
	PidAberto := nil. PortaAberta := nil. self esquecer.
	^ImperiumCru de: 'fechado sem salvar'! !

!ImperiumRevitVivo class methodsFor: 'abrir e fechar'!
pid
	^PidAberto! !

!ImperiumRevitVivo methodsFor: 'acesso'!
fixa: umBooleano
	"porta fixa: não procura outra quando ela não responde (como a REVITBRIDGE_PORT)"
	fixa := umBooleano! !

!ImperiumRevitVivo methodsFor: 'acesso'!
esperas
	"segundos entre tentativas quando a porta que já respondeu passa a recusar conexão (o ouvinte leva um tempo depois de comando pesado)"
	^esperas ifNil: [#(2 4 8 16)]! !

!ImperiumRevitVivo methodsFor: 'acesso'!
esperas: lista
	esperas := lista! !

!ImperiumRevitVivo methodsFor: 'acesso'!
extras
	^extras ifNil: [true]! !

!ImperiumRevitVivo methodsFor: 'acesso'!
extras: umBooleano
	"false = só a biblioteca da ponte, igual à da revit_live.py"
	extras := umBooleano! !

!ImperiumRevitVivo methodsFor: 'acesso'!
ultima
	"a última resposta de exec, inteira"
	^ultima! !

!ImperiumRevitVivo methodsFor: 'conexão'!
tentaConexao
	| c |
	porta ifNil: [^nil].
	c := [ImperiumConexaoLinhas porta: porta erro: ImperiumRevitErro] on: Error do: [:e | nil].
	c ifNotNil: [respondeu := true].
	^c! !

!ImperiumRevitVivo methodsFor: 'conexão'!
conexao
	"Conexão nova; se a porta já respondeu antes, insiste com espera crescente; depois procura outra porta (a menos que seja fixa)."
	| c |
	c := self tentaConexao.
	(c isNil and: [respondeu == true and: [(ImperiumCom pidsDe: 'REVIT.EXE') notEmpty]]) ifTrue: [
		self esperas do: [:s | c ifNil: [(Delay forSeconds: s) wait. c := self tentaConexao]]].
	c ifNotNil: [^c].
	fixa == true ifTrue: [^ImperiumRevitErro signal: 'RevitBridge fora do ar na porta ' , porta printString , ' (Revit fechado, ainda abrindo ou complemento não carregado)'].
	self descobre.
	^self tentaConexao ifNil: [self foraDoAr]! !

!ImperiumRevitVivo methodsFor: 'conexão'!
pede: cmd pares: umArray limite: segundos
	"Um pedido; a resposta crua (Dictionary), mesmo com ok = false. Valor nil não vai no pedido."
	| d c linha |
	d := Dictionary new.
	d at: 'cmd' put: cmd; at: 'timeout' put: segundos.
	1 to: umArray size by: 2 do: [:i | (umArray at: i + 1) ifNotNil: [:v | d at: (umArray at: i) put: v]].
	c := self conexao.
	[c envia: (ImperiumPython json: d).
	linha := c recebeLinha: segundos + 30] ensure: [c fecha].
	^(ImperiumJson ler: (ImperiumWin32 textoDeUtf8: linha asByteArray)) dado! !

!ImperiumRevitVivo methodsFor: 'conexão'!
comando: cmd pares: umArray
	^self comando: cmd pares: umArray limite: 900! !

!ImperiumRevitVivo methodsFor: 'conexão'!
comando: cmd pares: umArray limite: segundos
	| r |
	r := self pede: cmd pares: umArray limite: segundos.
	(r at: 'ok' ifAbsent: [false]) == true ifFalse: [^ImperiumRevitErro signal: (ImperiumRevitResposta de: r) mensagemDeErro].
	^r! !

!ImperiumRevitVivo methodsFor: 'biblioteca'!
carregaLib
	^self carregaLib: false! !

!ImperiumRevitVivo methodsFor: 'biblioteca'!
carregaLib: fresco
	"Manda a biblioteca inteira ao REPL do Revit. Resposta: ok, lib (versão), ms."
	| par r |
	par := self class lib: self extras.
	r := self pede: 'exec' pares: {'code'. par first , (String with: Character lf) , '_libHash = "' , par last , '";'. 'tx'. false. 'fresh'. fresco} limite: 120.
	(r at: 'ok' ifAbsent: [false]) == true ifFalse: [^ImperiumRevitResposta de: r].
	^ImperiumRevitResposta de: (Dictionary new at: 'ok' put: true; at: 'lib' put: par last; at: 'result' put: 'biblioteca ' , par last; at: 'ms' put: (r at: 'ms' ifAbsent: [nil]); yourself)! !

!ImperiumRevitVivo methodsFor: 'biblioteca'!
precisaLib: r
	"A resposta diz que a biblioteca falta ou é de outra versão?"
	| q |
	r ok ifTrue: [^false].
	((r erro ifNil: ['']) asString includesSubString: 'LIB_STALE') ifTrue: [^true].
	(r diagnosticos anySatisfy: [:d | d asString includesSubString: '''__L''']) ifTrue: [^true].
	"função nova falha na compilação, antes de o __L conferir a versão: pergunta a versão carregada"
	(r erro = 'compilação' and: [r diagnosticos anySatisfy: [:d | d asString includesSubString: 'CS0103']]) ifTrue: [
		q := ImperiumRevitResposta de: (self pede: 'exec' pares: {'code'. '_libHash'. 'tx'. false} limite: 30).
		^q ok not or: [q resultado ~= (self class lib: self extras) last]].
	^false! !

!ImperiumRevitVivo methodsFor: 'exec'!
roda: codigo tx: tx
	^self roda: codigo tx: tx fresco: false args: nil limite: 600 lib: true ensaio: false! !

!ImperiumRevitVivo methodsFor: 'exec'!
roda: codigo tx: tx fresco: fresco args: args limite: segundos lib: comLib ensaio: ensaio
	"O rx() da revit_live.py. tx: nil = transação padrão, texto = nome, false = sem transação. Answer ImperiumRevitResposta, com ok = false em caso de erro."
	| par corpo pedido r c f |
	f := fresco.
	par := comLib ifTrue: [self class lib: self extras].
	(comLib and: [f]) ifTrue: [
		r := self carregaLib: true.
		r ok ifFalse: [^ultima := r].
		f := false].
	ensaio ifTrue: [
		((self pede: 'state' pares: #() limite: 30) includesKey: 'doc_warnings') ifFalse: [
			^ultima := ImperiumRevitResposta de: (Dictionary new at: 'ok' put: false; at: 'error' put: 'ensaio recusado: o add-in carregado neste Revit é anterior à v_det10 e gravaria de verdade (o Revit foi aberto antes da publicação). Use cópia do modelo, ou peça ao usuário para reabrir o Revit.'; yourself)]].
	"o prefixo fica na mesma linha do código: o nº de linha dos erros não muda"
	corpo := comLib ifTrue: ['__L("' , par last , '");' , codigo] ifFalse: [codigo].
	pedido := {'code'. corpo. 'fresh'. f. 'dry'. (ensaio ifTrue: [true]). 'tx'. tx. 'args'. args}.
	r := ImperiumRevitResposta de: (self pede: 'exec' pares: pedido limite: segundos).
	(comLib and: [self precisaLib: r]) ifTrue: [
		"biblioteca de outra versão já no REPL: com os extras, recomeça o REPL, senão a função que mudou de argumentos fica ambígua com a antiga"
		c := self carregaLib: (self extras and: [r diagnosticos noneSatisfy: [:d | d asString includesSubString: '''__L''']]).
		c ok ifFalse: [^ultima := c].
		r := ImperiumRevitResposta de: (self pede: 'exec' pares: pedido limite: segundos)].
	^ultima := r! !

!ImperiumRevitVivo methodsFor: 'exec'!
confere: r
	r ok ifFalse: [^ImperiumRevitErro signal: r mensagemDeErro].
	^r! !

!ImperiumRevitVivo methodsFor: 'exec'!
consultar: codigo
	"C# sem transação; answer o resultado da última expressão."
	^(self confere: (self roda: codigo tx: false)) resultado! !

!ImperiumRevitVivo methodsFor: 'exec'!
executar: codigo transacao: nome
	^self confere: (self roda: codigo tx: nome)! !

!ImperiumRevitVivo methodsFor: 'exec'!
ensaiar: codigo
	^self confere: (self roda: codigo tx: nil fresco: false args: nil limite: 600 lib: true ensaio: true)! !

!ImperiumRevitVivo methodsFor: 'exec'!
arquivos: caminhos tx: tx ensaio: ensaio
	"Vários .csx numa transação só (exec -f a -f b)."
	| t |
	t := String streamContents: [:s |
		caminhos do: [:c | s nextPutAll: (self class semCr: (ImperiumArquivo em: c) texto)] separatedBy: [s nextPut: Character lf]].
	^self confere: (self roda: t tx: tx fresco: false args: nil limite: 600 lib: true ensaio: ensaio)! !

!ImperiumRevitVivo methodsFor: 'exec'!
zera
	"Descarta o REPL e o dicionário S do Revit."
	^ImperiumRevitResposta de: (self comando: 'reset' pares: #() limite: 30)! !

!ImperiumRevitVivo methodsFor: 'ver'!
estado
	"Documento ativo, vista, seleção do usuário, chaves e avisos (só leitura)."
	^self comando: 'state' pares: #() limite: 30! !

!ImperiumRevitVivo methodsFor: 'ver'!
foto: vista px: n
	"PNG da vista (nil = ativa); answer o caminho do arquivo no disco."
	^self consultar: 'Foto(' , (ImperiumCs texto: vista) , ', ' , n asInteger printString , ')'! !

!ImperiumRevitVivo methodsFor: 'ver'!
resumo
	"uma linha: documento, vista, seleção, chaves, avisos"
	| e v |
	e := self estado. v := e at: 'view' ifAbsent: [nil].
	^ImperiumCru de: ((e at: 'doc' ifAbsent: [nil]) ifNil: ['nenhum documento']) asString , ' | vista ' , (v ifNil: ['-'] ifNotNil: [(v at: 'name') asString]) ,
		' | seleção ' , ((e at: 'selection' ifAbsent: [#()]) ifNil: [#()]) size printString , ' | chaves ' , (e at: 'keys' ifAbsent: ['?']) asString ,
		' | avisos ' , (e at: 'doc_warnings' ifAbsent: ['? (complemento anterior à v_det10)']) asString , ' | ' , ((e at: 'path' ifAbsent: ['']) ifNil: ['']) asString! !

!ImperiumRevitVivo methodsFor: 'ver'!
mudancas
	"O que o usuário mudou desde a última leitura, uma linha por transação."
	^self mudancasMinhas: false guarda: false! !

!ImperiumRevitVivo methodsFor: 'ver'!
mudancasCruasMinhas: minhas guarda: guarda
	^(self comando: 'changes' pares: {'clear'. guarda not. 'mine'. minhas} limite: 30) at: 'changes' ifAbsent: [#()]! !

!ImperiumRevitVivo methodsFor: 'ver'!
mudancasMinhas: minhas guarda: guarda
	"ImperiumTabela: t, tx, op, +, ~, -, categorias. minhas = true inclui as transações do próprio cliente; guarda = true não zera a fila."
	^ImperiumTabela
		colunas: #('t' 'tx' 'op' '+' '~' '-' 'cats')
		linhas: ((self mudancasCruasMinhas: minhas guarda: guarda) collect: [:c | | cats |
			cats := Dictionary new.
			(c at: 'elements' ifAbsent: [#()]) do: [:e | | k |
				k := e at: 'cat' ifAbsent: [nil].
				cats at: k put: (cats at: k ifAbsent: [0]) + 1].
			{c at: 't'. c at: 'tx'. (c at: 'op') asString copyReplaceAll: 'Transaction' with: ''. (c at: 'added') size. (c at: 'modified') size. (c at: 'deleted') size. cats}]) asArray! !

!ImperiumRevitVivo methodsFor: 'arquivo'!
abre: rvt
	^(self comando: 'open' pares: {'path'. rvt}) at: 'title'! !

!ImperiumRevitVivo methodsFor: 'arquivo'!
novo: caminhoRvt modelo: caminhoRte porCima: umBooleano
	| soltou r |
	(umBooleano not and: [caminhoRvt asFileEntry exists]) ifTrue: [^ImperiumRevitErro signal: 'recusado: ' , caminhoRvt , ' já existe (porCima: true para refazer)'].
	soltou := self solta: caminhoRvt.
	r := self comando: 'new' pares: {'template'. caminhoRte. 'path'. caminhoRvt}.
	soltou ifTrue: [self roda: self class codigoLimpaVazio tx: false fresco: false args: nil limite: 120 lib: false ensaio: false].
	^r at: 'title'! !

!ImperiumRevitVivo methodsFor: 'arquivo'!
solta: caminhoRvt
	"Se o arquivo está aberto, fecha-o sem salvar, para poder ser refeito. O Revit não fecha o documento ativo: entra um vazio da pasta temporária no lugar, que novo: tira depois.
	 Sem isso o comando new do complemento dá erro e deixa ~<nome>_novo.rvt na pasta. Answer se havia algo aberto."
	| igual |
	igual := caminhoRvt asLowercase copyReplaceAll: '/' with: '\'.
	(((self comando: 'docs' pares: #()) at: 'docs') anySatisfy: [:d |
		(((d at: 'path' ifAbsent: ['']) ifNil: ['']) asLowercase copyReplaceAll: '/' with: '\') = igual]) ifFalse: [^false].
	self confere: (self roda: (self class codigoSolta: caminhoRvt) tx: false fresco: false args: nil limite: 300 lib: false ensaio: false).
	^true! !

!ImperiumRevitVivo class methodsFor: 'arquivo'!
codigoLimpaVazio
	"C# que fecha e apaga os vazios que codigoSolta: deixou, menos o que estiver ativo"
	^'foreach (var _d in app.Documents.Cast<Document>().Where(d => !!d.IsFamilyDocument && Path.GetFileName(d.PathName).StartsWith("vazio_") && d.PathName !!= uiapp.ActiveUIDocument?.Document?.PathName).ToList()) { var _p = Path.GetDirectoryName(_d.PathName); _d.Close(false); try { Directory.Delete(_p, true); } catch { } }'! !

!ImperiumRevitVivo class methodsFor: 'arquivo'!
codigoSolta: caminhoRvt
	"C# que fecha sem salvar o documento desse caminho, com um vazio ativo no lugar"
	^'var _alvo = ' , (ImperiumCs texto: (caminhoRvt copyReplaceAll: '/' with: '\')) , '; var _velho = app.Documents.Cast<Document>().FirstOrDefault(d => !!d.IsFamilyDocument && string.Equals(d.PathName, _alvo, StringComparison.OrdinalIgnoreCase)); if (_velho !!= null) { var _dir = Path.Combine(Path.GetTempPath(), "revit_live", "vazio_" + Guid.NewGuid().ToString("N")); Directory.CreateDirectory(_dir); var _arq = Path.Combine(_dir, "vazio_" + DateTime.Now.ToString("HHmmssfff") + ".rvt"); var _v = app.NewProjectDocument(UnitSystem.Metric); _v.SaveAs(_arq); _v.Close(false); uiapp.OpenAndActivateDocument(_arq); _velho.Close(false); } _velho !!= null'! !

!ImperiumRevitVivo methodsFor: 'arquivo'!
salva: tituloEsperado
	"Salva o documento ativo; com título esperado, o complemento recusa se o ativo for outro."
	^(self comando: 'save' pares: {'esperado'. tituloEsperado}) at: 'path'! !

!ImperiumRevitVivo methodsFor: 'arquivo'!
documentos
	^((self comando: 'docs' pares: #()) at: 'docs') collect: [:d | d at: 'title']! !
