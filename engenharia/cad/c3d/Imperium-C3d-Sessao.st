'Imperium-C3d-Sessao: o Civil 3D num comando só. Abre uma instância própria e invisível, roda o roteiro (superfície, volume, perfil, script seu), plota, grava e fecha; só volta no fim ou no erro, com tempo máximo. Requer Imperium-C3d e o módulo com (ImperiumAcad, ImperiumAcadVigia). 27/12/2026.'!

ImperiumC3dTarefa subclass: #ImperiumC3dLote
	instanceVariableNames: 'passos'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!

ImperiumC3dInstancia subclass: #ImperiumC3dInstanciaDaSessao
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!

ImperiumAcad subclass: #ImperiumC3dAcad
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!

Object subclass: #ImperiumC3dSessao
	instanceVariableNames: 'proc vigia aplicacao cad pasta curVer dono arquivo origem limite variaveis etapas marcas arquivos valor motivo janelas saida t0 total'
	classVariableNames: 'RamMax'
	poolDictionaries: ''
	category: 'Imperium-Cad'!

!ImperiumC3dLote commentStamp: 'I4 27/Dec/2026' prior: 0!
Vários scripts numa execução só do Dynamo (cada execução custa alguns segundos). Cada passo tem os seus argumentos e a sua transação, com Commit; o primeiro ERRO interrompe os seguintes. O log traz uma linha PASSO por script, com o tempo.!

!ImperiumC3dInstanciaDaSessao commentStamp: 'I4 27/Dec/2026' prior: 0!
A ligação da ImperiumC3dSessao vista por uma tarefa: ao soltar, larga só o documento, porque o programa é da sessão.!

!ImperiumC3dAcad commentStamp: 'I4 27/Dec/2026' prior: 0!
ImperiumAcad sobre o Civil 3D que a ImperiumC3dSessao abriu: dá as folhas, a plotagem sem visualizador e as preferências devolvidas no fim.!

!ImperiumC3dSessao commentStamp: 'I4 27/Dec/2026' prior: 0!
O Civil 3D num comando só, em instância própria e invisível, fechada no fim aconteça o que acontecer.
	ImperiumC3d abrindo: 'C:\x\base.dwg' salvando: 'C:\x\saida\plato.dwg' fazendo: [:s |
		s lote: {'superficie_pontos' -> {'nome' -> 'TN'. 'csv' -> 'C:/x/tn.csv'}. 'volume' -> {'base' -> 'TN'. 'comparacao' -> 'PROJETO'}}.
		s plota: 'TER-01' em: 'C:\x\saida\plato.pdf']
	ImperiumC3d novo: 'C:\x\saida\tn.dwg' fazendo: [:s | ...]      desenho novo do modelo métrico do Civil 3D
Responde a própria sessão: ok, motivo, marcas, marcas: 'VOLUME', valor (o que o bloco respondeu), etapas, arquivos, janelas. No erro, nada fica gravado.
O de origem nunca é aberto (vai uma cópia); arquivo que já existe e pasta do acervo são recusados.
O COM prende a imagem enquanto o Civil 3D trabalha: usar numa cópia da imagem (civil3d.sh faz tudo).!

!ImperiumC3d class methodsFor: 'comando único'!
abrindo: umDwg salvando: novoDwg fazendo: umBloco
	"Abre o Civil 3D próprio numa cópia de umDwg, roda umBloco com a ImperiumC3dSessao, grava novoDwg e fecha. Limite de 270 s (chamar com -t 300)."
	^self abrindo: umDwg salvando: novoDwg limite: 270 fazendo: umBloco! !

!ImperiumC3d class methodsFor: 'comando único'!
abrindo: umDwg salvando: novoDwg limite: segundos fazendo: umBloco
	^ImperiumC3dSessao new origem: umDwg arquivo: novoDwg limite: segundos; roda: umBloco! !

!ImperiumC3d class methodsFor: 'comando único'!
novo: novoDwg fazendo: umBloco
	"O mesmo, a partir do modelo métrico do Civil 3D."
	^self abrindo: ImperiumC3dSessao modelo salvando: novoDwg fazendo: umBloco! !

!ImperiumC3dLote methodsFor: 'preparo'!
passos: pares
	"{'volume' -> {'base' -> 'TN'. ...}. 'C:\x\meu.py' -> {}. ...}: nome do catálogo ou caminho de um .py"
	nome := 'lote'.
	passos := pares asArray collect: [:p |
		((ImperiumC3d fichaDe: p key) ifNil: [ImperiumC3d arquivo: p key] ifNotNil: [:f | ImperiumC3d script: p key]) argumentos: p value; yourself].
	corpo := 'ESCREVE = True'! !

!ImperiumC3dLote methodsFor: 'preparo'!
passos
	^passos! !

!ImperiumC3dLote methodsFor: 'montagem'!
confereArgumentos
	passos do: [:p | p confereArgumentos]! !

!ImperiumC3dLote methodsFor: 'montagem'!
codigoComLog: umCaminho
	| ws |
	ws := WriteStream on: String new.
	ws nextPutAll: 'CAV_LOG = r'''; nextPutAll: umCaminho; nextPut: $'; nextPut: Character lf;
		nextPutAll: 'CAV_ARGS = {}'; nextPut: Character lf; nextPutAll: 'PASSOS = ['; nextPut: Character lf.
	passos do: [:p | p comoPassoEm: ws].
	ws nextPut: $]; nextPut: Character lf;
		nextPutAll: self class superclass preludio; nextPut: Character lf;
		nextPutAll: self class posludioDoLote.
	^ws contents! !

!ImperiumC3dLote class methodsFor: 'modelo'!
posludioDoLote
	"Trava uma vez; por passo: nomes próprios, transação, principal(tr) e Commit sempre. ERRO no log (ou exceção) interrompe.
	 CAV_MARCAS: as linhas @@ dos passos anteriores (o 'preenche' tira dali os volumes e a área)."
	^'
import time
_cav_log = log
_cav_erro = []
CAV_MARCAS = []
def log(*a):
    if a and str(a[0]).startswith(''ERRO''):
        _cav_erro.append(1)
    if a and str(a[0]).startswith(''@@''):
        CAV_MARCAS.append('' ''.join(str(x) for x in a))
    _cav_log(*a)
_cav_base = {k: v for k, v in globals().items() if k not in (''PASSOS'', ''_cav_base'')}
_cav_lock = adoc.LockDocument()
try:
    for _n, _a, _c in PASSOS:
        _t = time.time()
        tr = db.TransactionManager.StartTransaction()
        try:
            _g = dict(_cav_base)
            _g[''CAV_ARGS''] = _a
            exec(compile(_c, _n, ''exec''), _g)
            _g[''principal''](tr)
        except Exception:
            log(''ERRO'', traceback.format_exc())
        finally:
            try:
                tr.Commit()
            except Exception:
                log(''ERRO no commit'', traceback.format_exc())
            tr.Dispose()
        log(f''PASSO {_n} | {time.time() - _t:.2f} s'')
        if _cav_erro:
            break
finally:
    _cav_lock.Dispose()
    _cav_log(''@@FIM'')
    _cav_f.close()
OUT = ''ok''
'! !

!ImperiumC3dInstanciaDaSessao methodsFor: 'uso'!
solta
	documento ifNotNil: [:d | [d soltar] on: Error do: [:e | nil]].
	documento := nil! !

!ImperiumC3dAcad class methodsFor: 'criar'!
sobre: umaAplicacao pid: n
	^self new sobre: umaAplicacao pid: n! !

!ImperiumC3dAcad methodsFor: 'abrir'!
sobre: umaAplicacao pid: n
	"Liga-se ao programa que a sessão abriu e fecha; daqui só saem folhas e plotagem."
	propria := true.
	cores := Dictionary new.
	aplicacao := umaAplicacao.
	pid := n! !

!ImperiumC3dSessao class methodsFor: 'lugares'!
modelo
	^(ImperiumWin32 variavel: 'LOCALAPPDATA') , '\Autodesk\C3D 2025\enu\Template\_Autodesk Civil 3D (Metric) NCS.dwt'! !

!ImperiumC3dSessao class methodsFor: 'lugares'!
chave
	^'HKCU\Software\Autodesk\AutoCAD\R25.0'! !

!ImperiumC3dSessao class methodsFor: 'lugares'!
trava
	"Fila única do COM, a mesma dos outros módulos."
	^(ImperiumWin32 variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_conf\com.lock'! !

!ImperiumC3dSessao class methodsFor: 'lugares'!
pendencia
	"1ª linha = .reg a devolver, 2ª = CurVer: fica aqui enquanto a sessão está aberta, para a próxima devolver se o PC cair no meio."
	^ImperiumC3d pastaDeSaida , '\ajustes_a_devolver.txt'! !

!ImperiumC3dSessao class methodsFor: 'memória'!
ramMax
	"% de RAM acima da qual o Civil 3D (21 a 23 pontos, medido) não é aberto: com ele, a máquina passaria do teto de 80 %."
	^RamMax ifNil: [57]! !

!ImperiumC3dSessao class methodsFor: 'memória'!
ramMax: n
	RamMax := n! !

!ImperiumC3dSessao class methodsFor: 'memória'!
variaveis
	"Do AutoCAD, para nenhuma janela pedir clique: DWG de outro programa, objeto proxy, comandos e atributos com diálogo, confirmações, recuperação. Guardadas antes e devolvidas no fim."
	^#(#('DWGCHECK' 0) #('PROXYNOTICE' 0) #('CMDDIA' 0) #('ATTDIA' 0) #('EXPERT' 5) #('RECOVERYMODE' 0) #('BACKGROUNDPLOT' 0) #('ISAVEBAK' 0))! !

!ImperiumC3dSessao methodsFor: 'preparo'!
origem: umDwg arquivo: novoDwg limite: segundos
	origem := umDwg. arquivo := novoDwg. limite := segundos.
	etapas := OrderedCollection new. marcas := OrderedCollection new. arquivos := OrderedCollection new. variaveis := OrderedCollection new.
	janelas := #()! !

!ImperiumC3dSessao methodsFor: 'preparo'!
progid
	"nome usado pelo ImperiumCom na impressão dos objetos"
	^'AutoCAD.Application.25'! !

!ImperiumC3dSessao methodsFor: 'comando único'!
roda: umBloco
	"Do começo ao fim; responde sempre a própria sessão, também no erro."
	t0 := Time millisecondClockValue.
	[[self etapa: 'abrir' em: [self abre].
	  valor := umBloco value: self.
	  self etapa: 'gravar' em: [self grava]]
		on: Error
		do: [:e | motivo := self motivoDe: e]]
		ensure: [
			self etapa: 'fechar' em: [self fecha].
			total := Time millisecondClockValue - t0].
	motivo ifNotNil: [self apagaOQueFez]! !

!ImperiumC3dSessao methodsFor: 'comando único'!
etapa: umNome em: umBloco
	| t |
	t := Time millisecondClockValue.
	^umBloco ensure: [etapas add: umNome -> (Time millisecondClockValue - t)]! !

!ImperiumC3dSessao methodsFor: 'comando único'!
motivoDe: umErro
	"Se foi o vigia que encerrou o programa, o erro do COM é só a consequência."
	| l |
	l := (vigia ifNil: [#()] ifNotNil: [:v | v ocorrencias]) detect: [:x | (x beginsWith: 'TEMPO ESGOTADO') or: [x beginsWith: 'RAM acima']] ifNone: [nil].
	^l ifNil: [umErro messageText ifNil: [umErro class name asString] ifNotNil: [:t | t asString]]! !

!ImperiumC3dSessao methodsFor: 'roteiro'!
lote: pares
	"Vários scripts numa execução só (o mais rápido): {'superficie_pontos' -> {...}. 'volume' -> {...}. 'C:\x\meu.py' -> {}}."
	^self executa: (ImperiumC3dLote new passos: pares; yourself) como: 'lote'! !

!ImperiumC3dSessao methodsFor: 'roteiro'!
script: umNome com: pares
	^self executa: ((ImperiumC3d script: umNome) argumentos: pares; yourself) como: umNome! !

!ImperiumC3dSessao methodsFor: 'roteiro'!
arquivo: umPy com: pares
	"Script seu, que define principal(tr)."
	^self executa: ((ImperiumC3d arquivo: umPy) argumentos: pares; yourself) como: (ImperiumPrograma nomeDoArquivo: umPy)! !

!ImperiumC3dSessao methodsFor: 'roteiro'!
superficiePontos: pares
	^self script: 'superficie_pontos' com: pares! !

!ImperiumC3dSessao methodsFor: 'roteiro'!
volume: pares
	^self script: 'volume' com: pares! !

!ImperiumC3dSessao methodsFor: 'roteiro'!
perfil: pares
	^self script: 'perfil' com: pares! !

!ImperiumC3dSessao methodsFor: 'roteiro'!
info
	^self script: 'info' com: #()! !

!ImperiumC3dSessao methodsFor: 'roteiro'!
executa: umaTarefa como: umNome
	"Responde o ImperiumC3dResultado; script que falha interrompe o roteiro."
	| r |
	r := self etapa: umNome em: [
		umaTarefa doc: self nome; tempo: (self segundosQueFaltam max: 5); instancia: self instancia; roda].
	marcas addAll: r marcas.
	r ok ifFalse: [^ImperiumC3dErro sinaliza: umNome , ': ' , r motivo].
	^r! !

!ImperiumC3dSessao methodsFor: 'roteiro'!
plota: umaFolha em: umPdf
	"PDF da folha, pela configuração gravada nela, pelo próprio Civil 3D e sem abrir visualizador."
	^self etapa: 'plotar' em: [arquivos add: (self desenho plota: umaFolha em: umPdf). arquivos last]! !

!ImperiumC3dSessao methodsFor: 'roteiro'!
plotaTudoEm: umPdf
	^self etapa: 'plotar' em: [ | n | n := self desenho plotaTudoEm: umPdf. arquivos add: umPdf. n]! !

!ImperiumC3dSessao methodsFor: 'roteiro'!
desenho
	"ImperiumAcadDesenho do arquivo aberto: camadas, model, folhas, lisp:, var:. As preferências só são tocadas quando ele é pedido."
	cad ifNil: [
		cad := ImperiumC3dAcad sobre: aplicacao pid: proc pid.
		cad preparaPreferencias].
	^cad ativo! !

!ImperiumC3dSessao methodsFor: 'resultado'!
ok
	^motivo isNil! !

!ImperiumC3dSessao methodsFor: 'resultado'!
motivo
	"Por que não deu certo, em uma linha; nil se deu."
	^motivo! !

!ImperiumC3dSessao methodsFor: 'resultado'!
valor
	"O que o bloco respondeu."
	^valor! !

!ImperiumC3dSessao methodsFor: 'resultado'!
marcas
	^marcas asArray! !

!ImperiumC3dSessao methodsFor: 'resultado'!
marcas: chave
	"Conteúdo das linhas @@CHAVE de todos os scripts da sessão."
	| p |
	p := '@@' , chave , ' '.
	^(self marcas select: [:l | l beginsWith: p]) collect: [:l | l copyFrom: p size + 1 to: l size]! !

!ImperiumC3dSessao methodsFor: 'resultado'!
arquivos
	^arquivos asArray! !

!ImperiumC3dSessao methodsFor: 'resultado'!
etapas
	"Associações nome -> milissegundos, na ordem."
	^etapas asArray! !

!ImperiumC3dSessao methodsFor: 'resultado'!
janelas
	"Janelas que o vigia teve de cancelar (vazio = nenhuma pediu clique)."
	^janelas! !

!ImperiumC3dSessao methodsFor: 'resultado'!
saida
	"Como o programa fechou."
	^saida! !

!ImperiumC3dSessao methodsFor: 'resultado'!
nome
	^ImperiumPrograma nomeDoArquivo: arquivo! !

!ImperiumC3dSessao methodsFor: 'resultado'!
segundos
	"Do começo ao fim, com o que o roteiro fez entre as etapas."
	^(total ifNil: [0]) / 1000.0! !

!ImperiumC3dSessao methodsFor: 'printing'!
printOn: aStream
	| s |
	s := [:ms | | d | d := (ms / 100.0) rounded. (d // 10) printString , ',' , (d \\ 10) printString].
	motivo
		ifNil: [aStream nextPutAll: 'Civil 3D ok em ']
		ifNotNil: [aStream nextPutAll: 'ERRO no Civil 3D: '; nextPutAll: motivo; nextPutAll: ' | nada gravado | '].
	aStream nextPutAll: (s value: (total ifNil: [0])); nextPutAll: ' s ('.
	etapas do: [:e | aStream nextPutAll: e key; space; nextPutAll: (s value: e value)] separatedBy: [aStream nextPutAll: ', '].
	aStream nextPutAll: '); '; nextPutAll: (saida ifNil: ['não foi aberto']); nextPutAll: '; '.
	janelas isEmpty
		ifTrue: [aStream nextPutAll: 'nenhuma janela']
		ifFalse: [janelas do: [:j | aStream nextPutAll: j] separatedBy: [aStream nextPutAll: ' / ']].
	marcas do: [:m | aStream nextPut: Character lf; nextPutAll: m].
	motivo ifNil: [arquivos do: [:a | aStream nextPut: Character lf; nextPutAll: a]]! !

!ImperiumC3dSessao methodsFor: 'abrir'!
abre
	self confere; guardaAjustes; lanca; liga; abreDesenho! !

!ImperiumC3dSessao methodsFor: 'abrir'!
confere
	"Tudo o que se pode recusar antes de abrir o programa."
	(ImperiumCom pidsDe: 'acad.exe') isEmpty ifFalse: [
		^ImperiumC3dErro sinaliza: 'há AutoCAD ou Civil 3D aberto; nada foi tocado'].
	origem asFileEntry exists ifFalse: [^ImperiumC3dErro sinaliza: 'não existe: ' , origem].
	arquivo := ImperiumAcad confereSaida: arquivo.
	self esperaMemoria: 60.
	self class trava asFileEntry exists ifTrue: [
		^ImperiumC3dErro sinaliza: 'fila do COM ocupada (' , (ImperiumArquivo em: self class trava) texto withBlanksTrimmed , '); nada foi aberto'].
	self class trava asFileEntry parent assureExistence.
	(ImperiumArquivo em: self class trava) gravar: self marcaDaTrava! !

!ImperiumC3dSessao methodsFor: 'abrir'!
marcaDaTrava
	^dono ifNil: [dono := 'ImperiumC3dSessao ' , DateAndTime now printString]! !

!ImperiumC3dSessao methodsFor: 'abrir'!
esperaMemoria: segundos
	"Espera a RAM baixar do limite; a espera longa é do civil3d.sh (ImperiumRam espera:minutos:)."
	| ate p |
	ate := Time millisecondClockValue + (segundos * 1000).
	[p := self ram. p > self class ramMax] whileTrue: [
		Time millisecondClockValue > ate ifTrue: [
			^ImperiumC3dErro sinaliza: 'RAM em ' , p rounded printString , ' %, acima de ' , self class ramMax printString , ' %: Civil 3D não aberto'].
		(Delay forMilliseconds: 2000) wait]! !

!ImperiumC3dSessao methodsFor: 'abrir'!
ram
	| b |
	b := ByteArray new: 64.
	b uint32At: 1 put: 64.
	(ImperiumAmbienteWin memoria: b) = 0 ifTrue: [^ImperiumC3dErro sinaliza: 'o Windows não informou a memória'].
	^100.0 * (1 - ((b int64At: 17) / (b int64At: 9)))! !

!ImperiumC3dSessao methodsFor: 'abrir'!
guardaAjustes
	"O perfil do Civil 3D e o CurVer (qual produto o COM abre) são do usuário: guardados em arquivo e devolvidos no fim."
	pasta := ImperiumC3d pastaDeSaida , '\sessao_' , (ImperiumC3dGrafo hex: 4).
	pasta asDirectoryEntry assureExistence.
	self class pendencia asFileEntry exists ifTrue: [self devolvePendencia].
	curVer := self leCurVer.
	self exporta: 'antes.reg'.
	((pasta , '\antes.reg') asFileEntry exists and: [curVer notNil]) ifFalse: [
		curVer := nil.
		^ImperiumC3dErro sinaliza: 'não guardei os ajustes do Civil 3D; nada foi aberto'].
	(ImperiumArquivo em: self class pendencia) gravar: pasta , '\antes.reg' , String lfString , curVer , String lfString substituindo: true! !

!ImperiumC3dSessao methodsFor: 'abrir'!
leCurVer
	| l |
	l := (ImperiumProcesso programa: 'reg.exe' argumentos: {'query'. self class chave. '/v'. 'CurVer'}) executa linhas
		detect: [:x | x includesSubString: 'REG_SZ'] ifNone: [^nil].
	^(l findTokens: ' ') last withBlanksTrimmed! !

!ImperiumC3dSessao methodsFor: 'abrir'!
exporta: umNome
	(ImperiumProcesso programa: 'reg.exe' argumentos: {'export'. self class chave , '\ACAD-8100:409'. pasta , '\' , umNome. '/y'}) executa! !

!ImperiumC3dSessao methodsFor: 'abrir'!
devolvePendencia
	"Sessão anterior interrompida no meio (PC reiniciado, imagem encerrada): devolve o que ela guardou."
	| l |
	l := (ImperiumArquivo em: self class pendencia) linhas asArray.
	(l size >= 2 and: [l first asFileEntry exists]) ifTrue: [
		(ImperiumProcesso programa: 'reg.exe' argumentos: {'import'. l first}) executa.
		self gravaCurVer: l second].
	self class pendencia asFileEntry delete! !

!ImperiumC3dSessao methodsFor: 'abrir'!
gravaCurVer: v
	(ImperiumProcesso programa: 'reg.exe' argumentos: {'add'. self class chave. '/v'. 'CurVer'. '/t'. 'REG_SZ'. '/d'. v. '/f'}) executa! !

!ImperiumC3dSessao methodsFor: 'abrir'!
lanca
	"Sem desenho na linha de comando: o DWG aberto por ela passa pela janela 'Open - Foreign DWG File'; o aberto pelo COM, não."
	proc := ImperiumProcesso programa: 'C:\Program Files\Autodesk\AutoCAD 2025\acad.exe' argumentos: {'/ld'. 'C:\Program Files\Autodesk\AutoCAD 2025\AecBase.dbx'.
		'/p'. '<<C3D_Metric>>'. '/product'. 'C3D'. '/language'. 'en-US'. '/nologo'}.
	proc inicia ifNotNil: [:f | proc := nil. ^ImperiumC3dErro sinaliza: f].
	vigia := ImperiumAcadVigia new pid: proc pid limite: self segundosQueFaltam prazo: 3 ram: 79; yourself! !

!ImperiumC3dSessao methodsFor: 'abrir'!
segundosQueFaltam
	^limite - ((Time millisecondClockValue - t0) // 1000) max: 1! !

!ImperiumC3dSessao methodsFor: 'abrir'!
vivo
	^proc notNil and: [(ImperiumCom pidsDe: 'acad.exe') includes: proc pid]! !

!ImperiumC3dSessao methodsFor: 'abrir'!
liga
	"Espera a instância própria responder e ficar parada."
	ImperiumCom inicia.
	[(aplicacao := self ligacao) isNil] whileTrue: [
		self vivo ifFalse: [^ImperiumC3dErro sinaliza: 'o Civil 3D fechou sozinho ao abrir'].
		self segundosQueFaltam <= 5 ifTrue: [^ImperiumC3dErro sinaliza: 'o Civil 3D não respondeu no tempo da sessão'].
		(Delay forMilliseconds: 500) wait]! !

!ImperiumC3dSessao methodsFor: 'abrir'!
ligacao
	"Só a lista COM desta área de trabalho, e só o pid próprio: nunca o programa do usuário."
	| ptr o |
	^[ptr := ImperiumCom ponteiroAtivo: (ImperiumCom clsidDe: self progid).
	  ptr ifNil: [nil] ifNotNil: [
		o := ImperiumCom objeto: ptr dono: self.
		((ImperiumPrograma pidDaJanela: o) = proc pid and: [self parado: o]) ifTrue: [o] ifFalse: [o soltar. nil]]]
		on: ImperiumComErro do: [:e | e return: nil]! !

!ImperiumC3dSessao methodsFor: 'abrir'!
parado: umaAplicacao
	^[((umaAplicacao chamar: 'GetAcadState') ler: 'IsQuiescent') == true] on: ImperiumComErro do: [:e | e return: false]! !

!ImperiumC3dSessao methodsFor: 'abrir'!
abreDesenho
	"Cópia da origem, aberta pelo COM depois de calar as janelas (as variáveis pedem um documento, nem que seja o Drawing1)."
	| docs |
	arquivo asFileEntry binaryContents: origem asFileEntry binaryContents.
	arquivos add: arquivo.
	docs := aplicacao ler: 'Documents'.
	(docs ler: 'Count') = 0 ifTrue: [docs chamar: 'Add'].
	self silencia.
	docs chamar: 'Open' com: {arquivo. false}.
	[(self parado: aplicacao) and: [self nomeAtivo asLowercase = self nome asLowercase]] whileFalse: [
		self vivo ifFalse: [^ImperiumC3dErro sinaliza: 'o Civil 3D fechou sozinho ao abrir o desenho'].
		self segundosQueFaltam <= 5 ifTrue: [^ImperiumC3dErro sinaliza: 'o desenho não ficou ativo: ' , self nomeAtivo].
		(Delay forMilliseconds: 250) wait].
	((aplicacao ler: 'Caption') includesSubString: 'Civil 3D') ifFalse: [
		^ImperiumC3dErro sinaliza: 'não é o Civil 3D: ' , (aplicacao ler: 'Caption')]! !

!ImperiumC3dSessao methodsFor: 'abrir'!
nomeAtivo
	^[((aplicacao ler: 'ActiveDocument') ler: 'Name') asString] on: ImperiumComErro do: [:e | e return: '']! !

!ImperiumC3dSessao methodsFor: 'abrir'!
silencia
	self class variaveis do: [:p | self guarda: p first e: p second]! !

!ImperiumC3dSessao methodsFor: 'abrir'!
guarda: v e: novo
	"Guarda o valor de antes (uma vez) e põe o novo. Variável que esta versão não tem, ou que é só de leitura, fica como está."
	| d |
	[d := aplicacao ler: 'ActiveDocument'.
	 (variaveis anySatisfy: [:a | a key = v]) ifFalse: [variaveis add: v -> (d chamar: 'GetVariable' com: {v})].
	 d chamar: 'SetVariable' com: {v. novo}] on: ImperiumComErro do: [:e | nil]! !

!ImperiumC3dSessao methodsFor: 'abrir'!
instancia
	"Para a ImperiumC3dTarefa: ela solta a instância no fim, e a daqui tem de durar a sessão inteira."
	^ImperiumC3dInstanciaDaSessao new setAplicacao: aplicacao! !

!ImperiumC3dSessao methodsFor: 'fechar'!
grava
	"No formato e no lugar em que a cópia já está."
	self nomeAtivo asLowercase = self nome asLowercase ifFalse: [^ImperiumC3dErro sinaliza: 'o documento ativo mudou: ' , self nomeAtivo].
	(aplicacao ler: 'ActiveDocument') chamar: 'Save'! !

!ImperiumC3dSessao methodsFor: 'fechar'!
fecha
	"Sempre: devolve variáveis e preferências, fecha sem salvar o que sobrou, confere pelo pid, devolve o registro e solta a fila."
	proc ifNotNil: [
		self vivo ifTrue: [self fechaPeloCom].
		self esperaSair: 30.
		saida := self vivo ifTrue: [proc encerraArvore. 'fechado à força'] ifFalse: ['fechado'].
		proc fechaTudo.
		ImperiumCom soltaDoDono: self.
		cad ifNotNil: [ImperiumCom soltaDoDono: cad]].
	vigia ifNotNil: [janelas := vigia ocorrencias asArray. vigia encerra. vigia := nil].
	self devolveAjustes.
	(dono notNil and: [self class trava asFileEntry exists and: [(ImperiumArquivo em: self class trava) texto beginsWith: dono]])
		ifTrue: [self class trava asFileEntry delete].
	proc := nil. aplicacao := nil. cad := nil! !

!ImperiumC3dSessao methodsFor: 'fechar'!
fechaPeloCom
	| docs n |
	aplicacao ifNil: [^proc encerraArvore].
	variaveis do: [:a | [(aplicacao ler: 'ActiveDocument') chamar: 'SetVariable' com: {a key. a value}] on: Error do: [:e | nil]].
	cad ifNotNil: [[cad devolvePreferencias] on: Error do: [:e | nil]].
	[docs := aplicacao ler: 'Documents'.
	 n := docs ler: 'Count'.
	 n to: 1 by: -1 do: [:i | (docs item: i - 1) chamar: 'Close' com: {false}]] on: Error do: [:e | nil].
	[aplicacao chamar: 'Quit'] on: Error do: [:e | nil]! !

!ImperiumC3dSessao methodsFor: 'fechar'!
esperaSair: segundos
	| ate |
	ate := Time millisecondClockValue + (segundos * 1000).
	[self vivo and: [Time millisecondClockValue < ate]] whileTrue: [(Delay forMilliseconds: 200) wait]! !

!ImperiumC3dSessao methodsFor: 'fechar'!
devolveAjustes
	"Valor por valor: importa o que havia e apaga o que nasceu na sessão. Com outro AutoCAD já aberto pelo usuário, não mexe no registro dele."
	ImperiumC3dInstancia restauraFiledia.
	curVer ifNil: [^self].
	(ImperiumCom pidsDe: 'acad.exe') isEmpty ifTrue: [
		proc ifNotNil: [
			self exporta: 'depois.reg'.
			(ImperiumProcesso programa: 'reg.exe' argumentos: {'import'. pasta , '\antes.reg'}) executa.
			self apagaValores: ((self valoresDe: 'depois.reg') difference: (self valoresDe: 'antes.reg'))].
		self gravaCurVer: curVer].
	self class pendencia asFileEntry exists ifTrue: [self class pendencia asFileEntry delete].
	curVer := nil! !

!ImperiumC3dSessao methodsFor: 'fechar'!
apagaValores: pares
	"Todos de uma vez, por um .reg de exclusão (UTF-16, como o que o Windows exporta)."
	| t |
	pares isEmpty ifTrue: [^self].
	t := WriteStream on: String new.
	t nextPutAll: 'Windows Registry Editor Version 5.00'.
	pares do: [:x | #(13 10 13 10) do: [:c | t nextPut: (Character codePoint: c)].
		t nextPut: $[; nextPutAll: x key; nextPut: $]; nextPut: (Character codePoint: 13); nextPut: (Character codePoint: 10);
			nextPut: $"; nextPutAll: x value; nextPutAll: '"=-'].
	#(13 10) do: [:c | t nextPut: (Character codePoint: c)].
	(pasta , '\apaga.reg') asFileEntry binaryContents: #[255 254] , (ImperiumWin32 utf16SemZero: t contents) asByteArray.
	(ImperiumProcesso programa: 'reg.exe' argumentos: {'import'. pasta , '\apaga.reg'}) executa! !

!ImperiumC3dSessao methodsFor: 'fechar'!
valoresDe: umReg
	"Conjunto de chave -> nome do valor (como está escrito no .reg) de um .reg exportado."
	| s k |
	s := Set new. k := ''.
	(ImperiumArquivo em: pasta , '\' , umReg) linhas do: [:l |
		(l beginsWith: '[') ifTrue: [k := l copyFrom: 2 to: (l lastIndexOf: $]) - 1].
		(l beginsWith: '"') ifTrue: [s add: k -> (l copyFrom: 2 to: (l indexOfSubCollection: '"=' startingAt: 2) - 1)]].
	^s! !

!ImperiumC3dSessao methodsFor: 'fechar'!
apagaOQueFez
	"Sessão que falhou não deixa arquivo pela metade: só o que ela mesma criou."
	arquivos do: [:a | [a asFileEntry exists ifTrue: [a asFileEntry delete]] on: Error do: [:e | nil]].
	arquivos := OrderedCollection new! !
