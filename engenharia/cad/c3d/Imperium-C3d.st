'Imperium-C3d: lançador de scripts Python (API .NET do Civil 3D) dentro do Civil 3D já aberto, pelo Dynamo (AeccRunDynamoScript). Conversão do c3d_roda.py da biblioteca Python de referência. Requer Imperium-Sistema (ImperiumJson, ImperiumArquivo), Imperium-Linguagem (ImperiumTabela), Imperium-PonteProcesso (ImperiumWin32) e Imperium-Programas (ImperiumCom), mais a extensão do ImperiumCom do módulo com. Nunca abre o Civil 3D. 26/12/2026.'!

Error subclass: #ImperiumC3dErro
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!

Object subclass: #ImperiumC3d
	instanceVariableNames: ''
	classVariableNames: 'Pasta'
	poolDictionaries: ''
	category: 'Imperium-Cad'!

Object subclass: #ImperiumC3dInstancia
	instanceVariableNames: 'aplicacao documento'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!

Object subclass: #ImperiumC3dGrafo
	instanceVariableNames: 'codigo'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!

Object subclass: #ImperiumC3dTarefa
	instanceVariableNames: 'nome corpo argumentos doc tempo pasta instancia log dyn'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!

Object subclass: #ImperiumC3dResultado
	instanceVariableNames: 'nome motivo log dyn segundos texto'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Cad'!

!ImperiumC3dErro commentStamp: 'cadF 26/Dec/2026' prior: 0!
Recusa ou falha do lançador do Civil 3D, em uma linha.!

!ImperiumC3d commentStamp: 'cadF 26/Dec/2026' prior: 0!
Entrada do módulo: roda scripts Python prontos dentro do Civil 3D que já está aberto. Nunca abre o programa.
	ImperiumC3d estado.      ImperiumC3d catalogo.      ImperiumC3d info.
	ImperiumC3d volume: {'base' -> 'TN'. 'comparacao' -> 'PROJETO'} doc: 'X.dwg'.
	(ImperiumC3d script: 'perfil') argumento: 'handle' valor: '1A2B'; argumento: 'superficie' valor: 'TN'; doc: 'X.dwg'; roda.
	(ImperiumC3d arquivo: 'C:\x\meu.py') monta      (só gera o .dyn, sem Civil 3D)
Provado num Civil 3D 2025 de verdade em 26/12/2026 (teste_civil3d.st). Gravar sempre numa cópia do desenho.!

!ImperiumC3dInstancia commentStamp: 'cadF 26/Dec/2026' prior: 0!
Liga-se ao Civil 3D já aberto (GetActiveObject); nunca cria instância. O AutoCAD puro responde ao mesmo ProgID: quem decide é o título da janela (Caption). Também devolve FILEDIA = 1 no registro.!

!ImperiumC3dGrafo commentStamp: 'cadF 26/Dec/2026' prior: 0!
Arquivo .dyn do Dynamo (JSON) com um único nó Python (CPython3) que leva o código.!

!ImperiumC3dTarefa commentStamp: 'cadF 26/Dec/2026' prior: 0!
Um script com seus argumentos: monta o código e o .dyn, dispara no Civil 3D aberto e espera o @@FIM no log. roda sempre responde um ImperiumC3dResultado (recusa também, em uma linha).!

!ImperiumC3dResultado commentStamp: 'cadF 26/Dec/2026' prior: 0!
Resultado de uma tarefa: ok, terminou, motivo, texto (log inteiro), marcas (linhas @@), marcas: 'SUP', erros, tabela, log e dyn (caminhos), relê (lê o log de novo).!

!ImperiumC3dErro class methodsFor: 'sinal'!
sinaliza: umTexto
	^self new signal: umTexto! !

!ImperiumC3d class methodsFor: 'pastas'!
pasta
	"Pasta do módulo, onde estão os scripts .py."
	^Pasta ifNil: [((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\engenharia\cad\c3d')]! !

!ImperiumC3d class methodsFor: 'pastas'!
pasta: umCaminho
	Pasta := umCaminho! !

!ImperiumC3d class methodsFor: 'pastas'!
pastaDeSaida
	"Onde nascem o .dyn e o log."
	^(ImperiumWin32 variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_cad\c3d'! !

!ImperiumC3d class methodsFor: 'catálogo'!
fichas
	"nome, grava no desenho?, argumentos obrigatórios, opcionais, o que faz."
	^#(
		('info' false () () 'inventário: superfícies, alinhamentos, perfis, pontos COGO e redes')
		('perfil' true ('handle' 'superficie') ('nome' 'pv' 'passo' 'exagero') 'alinhamento por polilinha, perfil do terreno e vista de perfil')
		('superficie_pontos' true ('nome') ('csv' 'handles' 'passo' 'estilo') 'superfície TIN por pontos (CSV) e curvas do desenho')
		('volume' true ('base' 'comparacao') ('nome') 'corte e aterro entre duas superfícies')
		('estilo' true ('superficie') ('nome' 'intermediaria' 'mestra' 'camada_mestra' 'camada_intermediaria' 'cor_mestra' 'cor_intermediaria' 'espessura_mestra'
			'espessura_intermediaria' 'curvas' 'triangulos' 'borda' 'pontos' 'oculta' 'camada') 'curvas mestras e intermediárias, triângulos, borda; ou superfície sem exibição')
		('rotulos' true ('superficie') ('mestra' 'escala' 'altura' 'casas' 'distancia' 'camada' 'cor' 'evita' 'modo' 'fonte') 'cota escrita sobre as curvas mestras, ligada à superfície')
		('contorno' true () ('pontos' 'handle' 'superficie' 'nome' 'escala' 'camada' 'cor' 'espessura' 'hachura' 'escala_hachura' 'cor_hachura' 'cotas' 'afastamento'
			'vertices' 'area' 'em' 'curvas' 'mestra' 'altura' 'camada_cotas' 'camada_textos' 'fonte') 'platô ou lote em planta: contorno, hachura, cotas dos lados, vértices e área')
		('perfil_desenho' true ('eixo' 'superficie') ('projeto' 'em' 'passo' 'prefixo' 'escala' 'exagero' 'cota_min' 'cota_max' 'intervalo' 'altura' 'nome_terreno' 'nome_projeto'
			'faixa_terreno' 'faixa_projeto' 'cor_terreno' 'cor_projeto' 'cor_corte' 'cor_aterro' 'cor_grade' 'fonte') 'perfil longitudinal desenhado: grade, terreno, projeto, corte e aterro, faixas')
		('ordem' true () ('fundo' 'topo' 'superficies') 'ordem de desenho por camada e das superfícies')
		('preenche' true () ('*') 'troca as marcas @NOME@ dos textos pelos valores do lote ou pelos informados')
		('cotas' false ('superficie' 'pontos') () 'cota da superfície em pontos dados, sem desenhar'))! !

!ImperiumC3d class methodsFor: 'catálogo'!
fichaDe: umNome
	^self fichas detect: [:f | f first = umNome] ifNone: [nil]! !

!ImperiumC3d class methodsFor: 'catálogo'!
catalogo
	"Tabela dos scripts prontos."
	| junta |
	junta := [:l | l isEmpty ifTrue: ['-'] ifFalse: [l inject: '' into: [:a :x | a isEmpty ifTrue: [x] ifFalse: [a , ', ' , x]]]].
	^ImperiumTabela
		colunas: #('script' 'grava' 'obrigatorios' 'opcionais' 'faz')
		linhas: (self fichas collect: [:f | {
			f first.
			(f at: 2) ifTrue: ['sim'] ifFalse: ['não'].
			junta value: (f at: 3).
			junta value: (f at: 4).
			f at: 5}])! !

!ImperiumC3d class methodsFor: 'uso'!
estado
	"Uma linha: há Civil 3D aberto? Qual o documento ativo? Só lê."
	| i |
	^[i := ImperiumC3dInstancia ativa.
	  [i titulo , ' | documento ativo: ' , i nomeDoDocumento] ensure: [i solta]]
		on: ImperiumC3dErro, ImperiumComErro do: [:e | e messageText]! !

!ImperiumC3d class methodsFor: 'uso'!
script: umNome
	"Tarefa de um script do catálogo."
	(self fichaDe: umNome) ifNil: [
		^ImperiumC3dErro sinaliza: 'script fora do catálogo: ' , umNome , ' (há ' , ((self fichas collect: [:f | f first]) inject: '' into: [:a :x | a isEmpty ifTrue: [x] ifFalse: [a , ', ' , x]]) , '; outro .py: ImperiumC3d arquivo:)'].
	^ImperiumC3dTarefa new nome: umNome corpo: (self leScript: self pasta , '\' , umNome , '.py')! !

!ImperiumC3d class methodsFor: 'uso'!
arquivo: umCaminho
	"Tarefa de um script seu (define principal(tr); com ESCREVE = True exige o documento)."
	^ImperiumC3dTarefa new nome: umCaminho corpo: (self leScript: umCaminho)! !

!ImperiumC3d class methodsFor: 'uso'!
leScript: umCaminho
	"Texto do script, com CRLF virando LF. Com a linha '# usa comum.py', vem junto o comum.py do módulo (textos, camadas, lugar livre)."
	| a t lf |
	a := ImperiumArquivo em: umCaminho.
	a existe ifFalse: [^ImperiumC3dErro sinaliza: 'script não encontrado: ' , umCaminho].
	lf := String with: Character lf.
	t := a texto copyReplaceAll: (String with: Character cr with: Character lf) with: lf.
	^(t includesSubString: '# usa comum.py' , lf) ifTrue: [(self leScript: self pasta , '\comum.py') , lf , t] ifFalse: [t]! !

!ImperiumC3d class methodsFor: 'uso'!
info
	^(self script: 'info') roda! !

!ImperiumC3d class methodsFor: 'uso'!
perfil: pares doc: umNome
	^self roda: 'perfil' com: pares doc: umNome! !

!ImperiumC3d class methodsFor: 'uso'!
superficiePontos: pares doc: umNome
	^self roda: 'superficie_pontos' com: pares doc: umNome! !

!ImperiumC3d class methodsFor: 'uso'!
volume: pares doc: umNome
	^self roda: 'volume' com: pares doc: umNome! !

!ImperiumC3d class methodsFor: 'uso'!
roda: umScript com: pares doc: umNome
	"pares: {'chave' -> valor. ...}"
	^(self script: umScript) argumentos: pares; doc: umNome; roda! !

!ImperiumC3dInstancia class methodsFor: 'win32'!
gravaRegistro: chave sub: subchave valor: v tipo: t dados: d tamanho: n
	<apicall: int32 'RegSetKeyValueW' (int64 byte* byte* uint32 byte* uint32) module: 'advapi32.dll'>
	^self externalCallFailed! !

!ImperiumC3dInstancia class methodsFor: 'win32'!
leRegistro: chave sub: subchave valor: v flags: f tipo: t dados: d tamanho: n
	<apicall: int32 'RegGetValueW' (int64 byte* byte* uint32 int64 byte* byte*) module: 'advapi32.dll'>
	^self externalCallFailed! !

!ImperiumC3dInstancia class methodsFor: 'ligação'!
objetoAtivo: progid
	"Objeto COM da instância já aberta desse ProgID, ou nil. Nunca cria instância.
	 O servidor do Imperium vive numa área de trabalho invisível, e a lista de objetos COM ativos é separada por área: ativo:dono: (extensão do módulo com)
	 olha aqui e depois na área comum, onde fica o programa que o usuário abriu."
	^ImperiumCom ativo: progid dono: nil! !

!ImperiumC3dInstancia class methodsFor: 'ligação'!
ativa
	"Instância do Civil 3D aberto; sem ele, ImperiumC3dErro. Sem acad.exe no ar, nem chega a usar o COM."
	| pids app |
	pids := ImperiumCom pidsDe: 'acad.exe'.
	pids isEmpty ifTrue: [
		^ImperiumC3dErro sinaliza: 'Civil 3D não está aberto: nenhum acad.exe em execução (este módulo não abre o programa; abra o desenho no Civil 3D e repita)'].
	app := self objetoAtivo: 'AutoCAD.Application.25'.
	app ifNil: [
		^ImperiumC3dErro sinaliza: 'Civil 3D não está aberto: há acad.exe (pid ' , pids first printString , '), mas ele não responde pelo COM como AutoCAD 2025 (ainda subindo ou outra versão)'].
	^self com: app! !

!ImperiumC3dInstancia class methodsFor: 'ligação'!
com: umaAplicacao
	"Confere pelo título que é o Civil 3D."
	| i t |
	i := self new setAplicacao: umaAplicacao.
	t := [i titulo] on: ImperiumComErro do: [:e | i solta. ^ImperiumC3dErro sinaliza: 'o Civil 3D não respondeu: ' , e messageText].
	(t includesSubString: 'Civil 3D') ifFalse: [
		i solta.
		^ImperiumC3dErro sinaliza: 'Civil 3D não está aberto: a instância que respondeu é ''' , t , ''' (o AutoCAD puro atende pelo mesmo nome)'].
	^i! !

!ImperiumC3dInstancia class methodsFor: 'filedia'!
chavesFiledia
	"Perfis do AutoCAD 2025 e do Civil 3D 2025 (HKEY_CURRENT_USER)."
	^#('ACAD-8101:409' 'ACAD-8100:409') collect: [:p |
		'Software\Autodesk\AutoCAD\R25.0\' , p , '\FixedProfile\General Configuration']! !

!ImperiumC3dInstancia class methodsFor: 'filedia'!
filediaEm: subchave
	"Valor de FileDialog na chave, ou nil se não existir."
	| dados tam |
	dados := ByteArray new: 4.
	tam := ByteArray new: 4.
	tam uint32At: 1 put: 4.
	(self leRegistro: -2147483647 sub: (ImperiumWin32 utf16De: subchave) valor: (ImperiumWin32 utf16De: 'FileDialog')
		flags: 16r10 tipo: 0 dados: dados tamanho: tam) = 0 ifFalse: [^nil].
	^dados uint32At: 1! !

!ImperiumC3dInstancia class methodsFor: 'filedia'!
restauraFiledia
	"Devolve FileDialog = 1 nos dois perfis (só onde a chave existe). Answer os perfis corrigidos."
	^self restauraFilediaEm: self chavesFiledia! !

!ImperiumC3dInstancia class methodsFor: 'filedia'!
restauraFilediaEm: chaves
	^chaves select: [:k | | v dados |
		v := self filediaEm: k.
		(v notNil and: [v ~= 1]) and: [
			dados := ByteArray new: 4.
			dados uint32At: 1 put: 1.
			(self gravaRegistro: -2147483647 sub: (ImperiumWin32 utf16De: k) valor: (ImperiumWin32 utf16De: 'FileDialog')
				tipo: 4 dados: dados tamanho: 4) = 0]]! !

!ImperiumC3dInstancia methodsFor: 'acesso'!
setAplicacao: umaAplicacao
	aplicacao := umaAplicacao! !

!ImperiumC3dInstancia methodsFor: 'acesso'!
titulo
	^(aplicacao ler: 'Caption') asString! !

!ImperiumC3dInstancia methodsFor: 'acesso'!
documento
	^documento ifNil: [documento := aplicacao ler: 'ActiveDocument']! !

!ImperiumC3dInstancia methodsFor: 'acesso'!
nomeDoDocumento
	^(self documento ler: 'Name') asString! !

!ImperiumC3dInstancia methodsFor: 'uso'!
exigeDocumento: umNome
	"O usuário pode ter trocado de desenho: o ativo tem de ser o informado."
	| ativo |
	ativo := self nomeDoDocumento.
	ativo asLowercase = umNome asLowercase ifFalse: [
		^ImperiumC3dErro sinaliza: 'recusado: o documento ativo é ''' , ativo , ''', não ''' , umNome , '''']! !

!ImperiumC3dInstancia methodsFor: 'uso'!
envia: umTexto
	"SendCommand; o ImperiumCom já repete enquanto o programa diz que está ocupado."
	^self documento chamar: 'SendCommand' com: {umTexto}! !

!ImperiumC3dInstancia methodsFor: 'uso'!
solta
	"Só as referências; o Civil 3D segue aberto."
	{documento. aplicacao} do: [:o | o ifNotNil: [[o soltar] on: Error do: [:e | nil]]].
	documento := nil! !

!ImperiumC3dGrafo class methodsFor: 'criação'!
codigo: umTexto
	^self new setCodigo: umTexto! !

!ImperiumC3dGrafo class methodsFor: 'criação'!
hex: n
	"n bytes aleatórios em hexadecimal minúsculo."
	| s d |
	d := '0123456789abcdef'.
	s := WriteStream on: String new.
	Random withDefaultDo: [:r | n * 2 timesRepeat: [s nextPut: (d at: (r nextInteger: 16))]].
	^s contents! !

!ImperiumC3dGrafo class methodsFor: 'criação'!
guid
	"UUID versão 4, com hifens."
	| h |
	h := self hex: 16.
	h at: 13 put: $4.
	h at: 17 put: ('89ab' at: ('0123456789abcdef' indexOf: (h at: 17)) - 1 \\ 4 + 1).
	^(h copyFrom: 1 to: 8) , '-' , (h copyFrom: 9 to: 12) , '-' , (h copyFrom: 13 to: 16) , '-' , (h copyFrom: 17 to: 20) , '-' , (h copyFrom: 21 to: 32)! !

!ImperiumC3dGrafo class methodsFor: 'criação'!
guidSemHifen
	^self guid reject: [:c | c = $-]! !

!ImperiumC3dGrafo methodsFor: 'acesso'!
setCodigo: umTexto
	codigo := umTexto! !

!ImperiumC3dGrafo methodsFor: 'montagem'!
dic: pares
	"Lista plana chave, valor, chave, valor... na ordem."
	| d |
	d := OrderedDictionary new.
	1 to: pares size by: 2 do: [:i | d at: (pares at: i) put: (pares at: i + 1)].
	^d! !

!ImperiumC3dGrafo methodsFor: 'montagem'!
porta: umNome descricao: umTexto
	^self dic: {'Id'. self class guidSemHifen. 'Name'. umNome. 'Description'. umTexto. 'Level'. 2. 'KeepListStructure'. false.
		'UsingDefaultValue'. false. 'UseLevels'. false}! !

!ImperiumC3dGrafo methodsFor: 'montagem'!
no: id
	^self dic: {'VariableInputPorts'. true. 'Id'. id. 'EngineName'. 'CPython3'. 'Engine'. 'CPython3'.
		'Inputs'. {self porta: 'IN[0]' descricao: 'Input #0'}.
		'Outputs'. {self porta: 'OUT' descricao: 'Result'}.
		'ConcreteType'. 'PythonNodeModels.PythonNode, PythonNodeModels'. 'Description'. 'Python'.
		'Code'. codigo. 'NodeType'. 'PythonScriptNode'. 'Replication'. 'Disabled'}! !

!ImperiumC3dGrafo methodsFor: 'montagem'!
vista: id
	^self dic: {
		'Dynamo'. self dic: {'ScaleFactor'. 1. 'Version'. '3.0.3.7597'. 'HasRunWithoutCrash'. true. 'RunType'. 'Automatic'.
			'RunPeriod'. '1000'. 'IsVisibleInDynamoLibrary'. true}.
		'Camera'. self dic: {'Name'. '_Background Preview'. 'EyeX'. -17. 'EyeY'. 24. 'EyeZ'. 50. 'LookX'. 12. 'LookY'. -13.
			'LookZ'. -58. 'UpX'. 0. 'UpY'. 1. 'UpZ'. 0}.
		'ConnectorPins'. #().
		'NodeViews'. {self dic: {'Id'. id. 'Name'. 'Python Script'. 'IsSetAsInput'. false. 'IsSetAsOutput'. false.
			'Excluded'. false. 'ShowGeometry'. true. 'X'. 100. 'Y'. 100}}.
		'Annotations'. #(). 'X'. 0. 'Y'. 0. 'Zoom'. 1}! !

!ImperiumC3dGrafo methodsFor: 'montagem'!
dados
	"O grafo inteiro como dicionários e listas (GUIDs novos a cada chamada)."
	| id |
	id := self class guidSemHifen.
	^self dic: {'Uuid'. self class guid. 'IsCustomNode'. false. 'Description'. ''. 'Name'. 'cav_c3d'.
		'ElementResolver'. self dic: {'ResolutionMap'. OrderedDictionary new}. 'Inputs'. #(). 'Outputs'. #().
		'Nodes'. {self no: id}. 'Connectors'. #(). 'Dependencies'. #(). 'NodeLibraryDependencies'. #().
		'Thumbnail'. ''. 'GraphDocumentationURL'. nil. 'ExtensionWorkspaceData'. #(). 'Author'. 'Imperium'. 'Bindings'. #().
		'Linting'. self dic: {'warningCount'. 0. 'errorCount'. 0. 'activeLinterId'. '7b75fb44-43fd-4631-a878-29f4d5d8399a'. 'activeLinter'. 'None'}.
		'View'. self vista: id}! !

!ImperiumC3dGrafo methodsFor: 'montagem'!
json
	"JSON só com ASCII (acento vira \uXXXX), como o json.dumps do Python."
	| ws |
	ws := WriteStream on: String new.
	(ImperiumJson escreverIndentado: self dados) do: [:c | | cp |
		cp := c codePoint.
		cp < 128
			ifTrue: [ws nextPut: c]
			ifFalse: [cp < 16r10000
				ifTrue: [self escapa: cp em: ws]
				ifFalse: [
					self escapa: 16rD800 + (cp - 16r10000 bitShift: -10) em: ws.
					self escapa: 16rDC00 + (cp - 16r10000 bitAnd: 16r3FF) em: ws]]].
	^ws contents! !

!ImperiumC3dGrafo methodsFor: 'montagem'!
escapa: n em: ws
	ws nextPutAll: '\u'; nextPutAll: (n printStringBase: 16 length: 4 padded: true) asLowercase! !

!ImperiumC3dGrafo methodsFor: 'montagem'!
gravaEm: umCaminho
	"Cria o arquivo; nunca grava sobre um que existe."
	(ImperiumArquivo em: umCaminho) gravar: self json! !

!ImperiumC3dTarefa class methodsFor: 'modelo'!
preludio
	"Python que roda antes do script (igual ao da biblioteca de origem): log, nome, por_nome, handle_id, adoc, db, cdoc."
	^'
import clr, sys, json, traceback
clr.AddReference(''AcMgd''); clr.AddReference(''AcCoreMgd''); clr.AddReference(''AcDbMgd'')
clr.AddReference(''AecBaseMgd''); clr.AddReference(''AeccDbMgd'')
import System
from System.Reflection import BindingFlags
from Autodesk.AutoCAD.ApplicationServices import Application
import Autodesk.AutoCAD.DatabaseServices as ADS
import Autodesk.AutoCAD.Geometry as AG
from Autodesk.Civil.ApplicationServices import CivilApplication
import Autodesk.Civil.DatabaseServices as CDS
_cav_f = open(CAV_LOG, ''w'', encoding=''utf-8'')
def log(*a):
    _cav_f.write('' ''.join(str(x) for x in a) + ''\n''); _cav_f.flush()
def nome(ob):
    """Name de objeto Civil: a propriedade de StyleBase é só escrita e esconde a de DBObject (PythonNet)."""
    t = ob.GetType()
    while t is not None:
        p = t.GetProperty(''Name'', BindingFlags.Public | BindingFlags.Instance | BindingFlags.DeclaredOnly)
        if p is not None and p.CanRead:
            return str(p.GetValue(ob, None))
        t = t.BaseType
    return ''?''
def por_nome(ids, alvo, tr):
    for i in ids:
        o = tr.GetObject(i, ADS.OpenMode.ForRead)
        if nome(o) == alvo:
            return i
    return None
def handle_id(db, h):
    return db.GetObjectId(False, ADS.Handle(System.Int64(int(h, 16))), 0)
adoc = Application.DocumentManager.MdiActiveDocument
db = adoc.Database
cdoc = CivilApplication.ActiveDocument
'! !

!ImperiumC3dTarefa class methodsFor: 'modelo'!
posludio
	"Python que roda depois: trava, transação, principal(tr), Commit sempre e @@FIM."
	^'
_cav_lock = adoc.LockDocument()
tr = db.TransactionManager.StartTransaction()
try:
    principal(tr)
except Exception:
    log(''ERRO'', traceback.format_exc())
finally:
    try:
        tr.Commit()
    except Exception:
        log(''ERRO no commit'', traceback.format_exc())
    tr.Dispose()
    _cav_lock.Dispose()
    log(''@@FIM'')
    _cav_f.close()
OUT = ''ok''
'! !

!ImperiumC3dTarefa class methodsFor: 'modelo'!
textoPython: s
	"Texto entre aspas como o json.dumps(ensure_ascii=False), que também é um literal do Python."
	| ws |
	ws := WriteStream on: String new.
	ws nextPut: $".
	s do: [:c | | cp |
		cp := c codePoint.
		cp = 34 ifTrue: [ws nextPutAll: '\"'] ifFalse: [
		cp = 92 ifTrue: [ws nextPutAll: '\\'] ifFalse: [
		cp >= 32 ifTrue: [ws nextPut: c] ifFalse: [
		cp = 10 ifTrue: [ws nextPutAll: '\n'] ifFalse: [
		cp = 13 ifTrue: [ws nextPutAll: '\r'] ifFalse: [
		cp = 9 ifTrue: [ws nextPutAll: '\t'] ifFalse: [
		cp = 8 ifTrue: [ws nextPutAll: '\b'] ifFalse: [
		cp = 12 ifTrue: [ws nextPutAll: '\f'] ifFalse: [
			ws nextPutAll: '\u'; nextPutAll: (cp printStringBase: 16 length: 4 padded: true) asLowercase]]]]]]]]].
	ws nextPut: $".
	^ws contents! !

!ImperiumC3dTarefa methodsFor: 'preparo'!
initialize
	super initialize.
	argumentos := OrderedDictionary new.
	tempo := 100.
	pasta := ImperiumC3d pastaDeSaida! !

!ImperiumC3dTarefa methodsFor: 'preparo'!
nome: umNome corpo: umTexto
	nome := umNome.
	corpo := umTexto! !

!ImperiumC3dTarefa methodsFor: 'preparo'!
argumento: chave valor: v
	"Vira CAV_ARGS['chave'] no script (sempre texto). Número decimal: ponto, como o Python lê."
	argumentos at: chave asString put: (self comoTexto: v)! !

!ImperiumC3dTarefa methodsFor: 'preparo'!
comoTexto: v
	"Fração vira decimal; lista de pontos (x@y ou #(x y ...)) vira 'x,y;x,y'; o resto, o próprio texto."
	(v isKindOf: Fraction) ifTrue: [^v asFloat printString].
	v isPoint ifTrue: [^(self comoTexto: v x) , ',' , (self comoTexto: v y)].
	(v isString not and: [v isKindOf: SequenceableCollection]) ifTrue: [ | sep |
		sep := (v notEmpty and: [v first isNumber or: [v first isString]]) ifTrue: [','] ifFalse: [';'].
		^v inject: '' into: [:a :x | a isEmpty ifTrue: [self comoTexto: x] ifFalse: [a , sep , (self comoTexto: x)]]].
	^v asString! !

!ImperiumC3dTarefa methodsFor: 'preparo'!
argumentos: pares
	"{'chave' -> valor. ...} ou Dictionary."
	(pares isKindOf: Dictionary)
		ifTrue: [pares keysAndValuesDo: [:k :v | self argumento: k valor: v]]
		ifFalse: [pares do: [:p | self argumento: p key valor: p value]]! !

!ImperiumC3dTarefa methodsFor: 'preparo'!
doc: umNome
	"Nome do documento ativo (ex.: X.dwg); obrigatório quando o script grava no desenho."
	doc := umNome! !

!ImperiumC3dTarefa methodsFor: 'preparo'!
tempo: segundos
	"Espera pelo @@FIM (padrão 100 s, dentro do limite de 120 s de uma chamada ao Imperium)."
	tempo := segundos! !

!ImperiumC3dTarefa methodsFor: 'preparo'!
pasta: umCaminho
	"Pasta do .dyn e do log: só dentro de %LOCALAPPDATA% (o acervo nunca recebe intermediário)."
	| p raiz |
	p := umCaminho copyReplaceAll: '/' with: '\'.
	raiz := (ImperiumWin32 variavel: 'LOCALAPPDATA') , '\'.
	((p asLowercase beginsWith: raiz asLowercase) and: [(p includesSubString: '..') not]) ifFalse: [
		^ImperiumC3dErro sinaliza: 'recusado: a pasta de saída tem de ficar dentro de ' , raiz , ' (veio ' , umCaminho , ')'].
	pasta := p! !

!ImperiumC3dTarefa methodsFor: 'preparo'!
instancia: umaInstancia
	"Só para ensaio: troca o Civil 3D aberto por outra ImperiumC3dInstancia."
	instancia := umaInstancia! !

!ImperiumC3dTarefa methodsFor: 'montagem'!
escreve
	"O script grava no desenho? (mesma regra da biblioteca de origem)"
	^corpo includesSubString: 'ESCREVE = True'! !

!ImperiumC3dTarefa methodsFor: 'montagem'!
confereArgumentos
	"Só para script do catálogo: falta ou sobra de argumento vira erro antes de disparar."
	| f falta sobra |
	f := ImperiumC3d fichaDe: nome.
	f ifNil: [^self].
	falta := (f at: 3) reject: [:k | argumentos includesKey: k].
	falta isEmpty ifFalse: [^ImperiumC3dErro sinaliza: nome , ': falta o argumento ' , falta first].
	sobra := argumentos keys reject: [:k | ((f at: 3) includes: k) or: [((f at: 4) includes: k) or: [(f at: 4) includes: '*']]].
	sobra isEmpty ifFalse: [^ImperiumC3dErro sinaliza: nome , ': argumento desconhecido: ' , sobra asArray first].
	(nome = 'superficie_pontos' and: [(argumentos includesKey: 'csv') not and: [(argumentos includesKey: 'handles') not]])
		ifTrue: [^ImperiumC3dErro sinaliza: nome , ': informe csv, handles ou os dois'].
	(nome = 'contorno' and: [(#('pontos' 'handle' 'superficie') select: [:k | argumentos includesKey: k]) size ~= 1])
		ifTrue: [^ImperiumC3dErro sinaliza: nome , ': informe pontos, handle ou superficie (um só)']! !

!ImperiumC3dTarefa methodsFor: 'montagem'!
codigoComLog: umCaminho
	"O Python completo que vai no nó do Dynamo."
	| ws primeiro |
	ws := WriteStream on: String new.
	ws nextPutAll: 'CAV_LOG = r'''; nextPutAll: umCaminho; nextPut: $'; nextPut: Character lf; nextPutAll: 'CAV_ARGS = {'.
	primeiro := true.
	argumentos keysAndValuesDo: [:k :v |
		primeiro ifFalse: [ws nextPutAll: ', '].
		primeiro := false.
		ws nextPutAll: (self class textoPython: k); nextPutAll: ': '; nextPutAll: (self class textoPython: v)].
	ws nextPut: $}; nextPut: Character lf;
		nextPutAll: self class preludio; nextPut: Character lf;
		nextPutAll: corpo; nextPut: Character lf;
		nextPutAll: self class posludio.
	^ws contents! !

!ImperiumC3dTarefa methodsFor: 'montagem'!
comoPassoEm: ws
	"(nome, argumentos, script) em Python, para o ImperiumC3dLote."
	ws nextPut: $(; nextPutAll: (self class textoPython: nome); nextPutAll: ', {'.
	argumentos keysAndValuesDo: [:k :v |
		ws nextPutAll: (self class textoPython: k); nextPutAll: ': '; nextPutAll: (self class textoPython: v); nextPutAll: ', '].
	ws nextPutAll: '}, '; nextPutAll: (self class textoPython: corpo); nextPutAll: '),'; nextPut: Character lf! !

!ImperiumC3dTarefa methodsFor: 'montagem'!
monta
	"Grava o .dyn, com nome novo a cada vez (nome repetido travou o COM). Não precisa do Civil 3D. Answer o caminho."
	| rid |
	self confereArgumentos.
	rid := (DateAndTime now asUTC - (DateAndTime year: 1970 month: 1 day: 1 hour: 0 minute: 0 second: 0 offset: Duration zero)) totalSeconds truncated printString
		, '_' , (ImperiumC3dGrafo hex: 3).
	log := pasta , '\log_' , rid , '.txt'.
	dyn := pasta , '\cav_' , rid , '.dyn'.
	(ImperiumC3dGrafo codigo: (self codigoComLog: log)) gravaEm: dyn.
	^dyn! !

!ImperiumC3dTarefa methodsFor: 'montagem'!
log
	^log! !

!ImperiumC3dTarefa methodsFor: 'execução'!
roda
	"Dispara no Civil 3D aberto e espera o @@FIM. Answer sempre um ImperiumC3dResultado."
	| i |
	^[i := instancia ifNil: [ImperiumC3dInstancia ativa].
	  [self rodaEm: i] ensure: [i solta]]
		on: ImperiumC3dErro, ImperiumComErro, ImperiumErro
		do: [:e | ImperiumC3dResultado nome: nome motivo: e messageText log: log dyn: dyn segundos: 0]! !

!ImperiumC3dTarefa methodsFor: 'execução'!
rodaEm: i
	| t0 falha s |
	self escreve ifTrue: [
		doc ifNil: [^ImperiumC3dErro sinaliza: 'recusado: ' , nome , ' grava no desenho; informe doc: ''<nome do documento ativo>'''].
		i exigeDocumento: doc].
	self monta.
	t0 := Time millisecondClockValue.
	[[i envia: '(setvar "FILEDIA" 0) '.
	  i envia: 'AeccRunDynamoScript' , (String with: Character lf) , (dyn copyReplaceAll: '\' with: '/') , (String with: Character lf).
	  self espera]
		on: ImperiumComErro do: [:e | falha := 'o Civil 3D parou de responder: ' , e messageText]]
		ensure: [
			[i envia: '(setvar "FILEDIA" 1) '] on: Error do: [:e | nil].
			ImperiumC3dInstancia restauraFiledia].
	s := (Time millisecondClockValue - t0 / 1000.0) rounded.
	^ImperiumC3dResultado nome: nome motivo: falha log: log dyn: dyn segundos: s! !

!ImperiumC3dTarefa methodsFor: 'execução'!
espera
	"Até o @@FIM aparecer no log ou o tempo acabar."
	| fim |
	fim := Time millisecondClockValue + (tempo * 1000).
	[Time millisecondClockValue < fim] whileTrue: [
		((ImperiumC3dResultado leLog: log) includesSubString: '@@FIM') ifTrue: [^true].
		(Delay forMilliseconds: 200) wait].
	^false! !

!ImperiumC3dTarefa methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'ImperiumC3dTarefa '; nextPutAll: nome asString; nextPutAll: ' ('; print: argumentos size; nextPutAll: ' argumentos)'! !

!ImperiumC3dResultado class methodsFor: 'criação'!
nome: n motivo: m log: l dyn: d segundos: s
	^self new setNome: n motivo: m log: l dyn: d segundos: s! !

!ImperiumC3dResultado class methodsFor: 'criação'!
leLog: umCaminho
	"Texto do log, ou vazio se ainda não existe ou está em gravação."
	umCaminho ifNil: [^''].
	^[| a |
		a := ImperiumArquivo em: umCaminho.
		a existe ifTrue: [a texto] ifFalse: ['']] on: Error do: [:e | '']! !

!ImperiumC3dResultado methodsFor: 'acesso'!
setNome: n motivo: m log: l dyn: d segundos: s
	nome := n. motivo := m. log := l. dyn := d. segundos := s.
	self rele! !

!ImperiumC3dResultado methodsFor: 'acesso'!
rele
	"Lê o log de novo (script que passou do tempo de espera)."
	texto := self class leLog: log! !

!ImperiumC3dResultado methodsFor: 'acesso'!
texto
	^texto! !

!ImperiumC3dResultado methodsFor: 'acesso'!
log
	^log! !

!ImperiumC3dResultado methodsFor: 'acesso'!
dyn
	^dyn! !

!ImperiumC3dResultado methodsFor: 'acesso'!
segundos
	^segundos! !

!ImperiumC3dResultado methodsFor: 'acesso'!
terminou
	^texto includesSubString: '@@FIM'! !

!ImperiumC3dResultado methodsFor: 'acesso'!
ok
	^motivo isNil and: [self terminou and: [self erros isEmpty]]! !

!ImperiumC3dResultado methodsFor: 'acesso'!
motivo
	"Por que não deu certo, em uma linha; nil se deu."
	motivo ifNotNil: [^motivo].
	self terminou ifFalse: [
		^texto isEmpty
			ifTrue: ['sem log em ' , segundos printString , ' s: Civil 3D ocupado, diálogo aberto ou comando AeccRunDynamoScript ausente (rele lê o log de novo)']
			ifFalse: ['sem @@FIM em ' , segundos printString , ' s: o script não terminou ou o Civil 3D caiu (rele lê o log de novo)']].
	^self erros isEmpty ifTrue: [nil] ifFalse: [self erros first]! !

!ImperiumC3dResultado methodsFor: 'acesso'!
linhas
	^ImperiumTexto linhasDeTexto: texto! !

!ImperiumC3dResultado methodsFor: 'acesso'!
marcas
	"Linhas @@ do script, sem o @@FIM."
	^((self linhas select: [:l | l beginsWith: '@@']) reject: [:l | l beginsWith: '@@FIM']) asArray! !

!ImperiumC3dResultado methodsFor: 'acesso'!
marcas: chave
	"Conteúdo das linhas @@CHAVE (SUP, ALI, PERFIL, COGO, REDE, VOLUME, COTA)."
	| p |
	p := '@@' , chave , ' '.
	^(self marcas select: [:l | l beginsWith: p]) collect: [:l | l copyFrom: p size + 1 to: l size]! !

!ImperiumC3dResultado methodsFor: 'acesso'!
tabela
	"Marcas em duas colunas."
	^ImperiumTabela colunas: #('marca' 'conteudo') linhas: (self marcas collect: [:l | | i |
		i := l indexOf: $  ifAbsent: [l size + 1].
		{l copyFrom: 3 to: i - 1. l copyFrom: (i + 1 min: l size + 1) to: l size}])! !

!ImperiumC3dResultado methodsFor: 'acesso'!
erros
	"Linhas ERRO; a do Python traz a última linha do traceback junto."
	| ls |
	ls := self linhas.
	^((1 to: ls size) select: [:i | (ls at: i) beginsWith: 'ERRO']) asArray collect: [:i | | l j |
		l := ls at: i.
		(l includesSubString: 'Traceback') ifFalse: [l] ifTrue: [
			j := i + 1.
			[j <= ls size and: [(ls at: j) isEmpty or: [(ls at: j) first = $ ]]] whileTrue: [j := j + 1].
			j <= ls size ifTrue: ['ERRO ' , (ls at: j)] ifFalse: [l]]]! !

!ImperiumC3dResultado methodsFor: 'printing'!
printOn: aStream
	| m |
	m := self motivo.
	m ifNotNil: [
		(m beginsWith: 'Civil 3D não está aberto') ifFalse: [aStream nextPutAll: nome asString; nextPutAll: ': '].
		^aStream nextPutAll: m].
	aStream nextPutAll: nome asString; nextPutAll: ' ok em '; print: segundos; nextPutAll: ' s, ';
		print: self marcas size; nextPutAll: ' marcas; log '; nextPutAll: log! !
