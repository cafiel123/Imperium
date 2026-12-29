'Extensão declarada do ImperiumCom (Imperium-Programas) para o AutoCAD: (1) SAFEARRAY de objetos (VT_DISPATCH), exigido pelos contornos da hachura; (2) ligar-se a uma instância já aberta (GetActiveObject), só para ler o AutoCAD do usuário. Atenção: arranjoTipado: SUBSTITUI o método de mesmo nome de Imperium-Programas.st; é o mesmo código mais o tipo 9. objetos:, pegaAtivo:reservado:em:, ativo:dono:, ponteiroAtivo:, ponteiroAtivoDaAreaComum:, programaDoAtivo, naAreaComum:, correnteDe:tamanho: e desembrulha:iid:em: são novos.'!

!ImperiumCom class methodsFor: '*Imperium-Cad'!
objetos: umaColecao
	"Arranjo de objetos COM (SAFEARRAY de VT_DISPATCH), como o AutoCAD pede nos contornos da hachura."
	^ImperiumComArranjo elementos: umaColecao tipo: 9! !

!ImperiumCom class methodsFor: '*Imperium-Cad'!
arranjoTipado: umArranjo
	"SAFEARRAY de 1 dimensão com elementos do tipo pedido (base 0). Igual ao de Imperium-Programas.st, mais o tipo 9 (VT_DISPATCH):
	 cada objeto recebe AddRef, porque o SafeArrayDestroy dá um Release em cada um."
	| els vt cb limites psa saida hr dados b ok |
	els := umArranjo elementos asArray.
	vt := umArranjo tipo.
	vt = 12 ifTrue: [^self arranjoDe: els].
	cb := ({5 -> 8. 3 -> 4. 2 -> 2. 8 -> 8. 9 -> 8. 11 -> 2} asDictionary) at: vt ifAbsent: [^ImperiumComErro sinaliza: 'tipo de arranjo não suportado: ' , vt printString hresult: 0].
	limites := ByteArray new: 8.
	limites uint32At: 1 put: els size.
	limites int32At: 5 put: 0.
	psa := self criaArranjo: vt dimensoes: 1 limites: limites.
	psa = 0 ifTrue: [^ImperiumComErro sinaliza: 'não consegui criar o SAFEARRAY tipado' hresult: 0].
	els isEmpty ifTrue: [^psa].
	saida := ByteArray new: 8.
	hr := self acessaArranjo: psa em: saida.
	hr < 0 ifTrue: [self destroiArranjo: psa. ^self erro: hr em: 'SafeArrayAccessData'].
	dados := saida uint64At: 1.
	b := ByteArray new: els size * cb.
	ok := false.
	[els withIndexDo: [:x :i | | o |
		o := (i - 1) * cb + 1.
		vt = 5 ifTrue: [b doubleAt: o put: x asFloat].
		vt = 3 ifTrue: [b int32At: o put: x asInteger].
		vt = 2 ifTrue: [b int16At: o put: x asInteger].
		vt = 11 ifTrue: [b int16At: o put: (x == true ifTrue: [-1] ifFalse: [0])].
		vt = 8 ifTrue: [b uint64At: o put: (self bstrDe: x asString)].
		vt = 9 ifTrue: [ | p |
			p := x impPonteiro.
			self chama: p indice: 1 sinal: 'up' com: #().
			b uint64At: o put: p]].
	 ok := true]
		ensure: [
			self copiaPara: dados de: b tamanho: b size.
			self liberaArranjo: psa.
			ok ifFalse: [self destroiArranjo: psa]].
	^psa! !

!ImperiumCom class methodsFor: '*Imperium-Cad'!
pegaAtivo: clsid reservado: zero em: saida
	<apicall: int32 'GetActiveObject' (byte* int64 byte*) module: 'oleaut32.dll'>
	^self externalCallFailed! !

!ImperiumCom class methodsFor: '*Imperium-Cad'!
ativo: progid dono: d
	"Objeto da instância JÁ ABERTA do programa (nunca abre outra), ou nil se não há nenhuma. Olha primeiro na área de trabalho desta imagem; depois, na área comum do usuário."
	| g ptr |
	self inicia.
	g := self clsidDe: progid.
	g ifNil: [^nil].
	ptr := (self ponteiroAtivo: g) ifNil: [self ponteiroAtivoDaAreaComum: progid].
	^ptr ifNotNil: [self objeto: ptr dono: d]! !

!ImperiumCom class methodsFor: '*Imperium-Cad'!
ponteiroAtivo: clsid
	"IDispatch da instância registrada na ROT vista por esta imagem, ou nil."
	| saida hr punk |
	saida := ByteArray new: 8.
	hr := self pegaAtivo: clsid reservado: 0 em: saida.
	(hr < 0 or: [(punk := saida uint64At: 1) = 0]) ifTrue: [^nil].
	saida := ByteArray new: 8.
	hr := self chama: punk indice: 0 sinal: 'ipbb' com: {self guid: '{00020400-0000-0000-C000-000000000046}'. saida}.
	self chama: punk indice: 2 sinal: 'up' com: #().
	hr < 0 ifTrue: [^self erro: hr em: 'QueryInterface IDispatch'].
	^saida uint64At: 1! !

!ImperiumCom class methodsFor: '*Imperium-Cad'!
ponteiroAtivoDaAreaComum: progid
	"A ROT é separada por área de trabalho do Windows, e o servidor do Imperium vive numa área invisível: GetActiveObject daqui não vê o programa que o usuário abriu.
	 Um PowerShell sem janela, criado na área comum (Default), pega o objeto e o empacota (CoMarshalInterface); aqui ele é desempacotado e a conversa segue direta com o programa. ~1 s."
	| l bytes stm saida hr |
	l := self naAreaComum: (self programaDoAtivo copyReplaceAll: '@PROGID@' with: progid).
	(l beginsWith: 'OBJREF ') ifFalse: [^nil].
	l := (l copyFrom: 8 to: l size) withBlanksTrimmed.
	bytes := ByteArray new: l size // 2.
	1 to: bytes size do: [:i | bytes at: i put: (l at: i * 2 - 1) digitValue * 16 + (l at: i * 2) digitValue].
	stm := self correnteDe: bytes tamanho: bytes size.
	stm = 0 ifTrue: [^ImperiumComErro sinaliza: 'não criei a corrente do objeto ativo' hresult: 0].
	saida := ByteArray new: 8.
	hr := self desembrulha: stm iid: (self guid: '{00020400-0000-0000-C000-000000000046}') em: saida.
	self chama: stm indice: 2 sinal: 'up' com: #().
	hr < 0 ifTrue: [^self erro: hr em: 'CoUnmarshalInterface'].
	^saida uint64At: 1! !

!ImperiumCom class methodsFor: '*Imperium-Cad'!
naAreaComum: comando
	"Roda o comando num PowerShell sem janela criado na área de trabalho comum (WinSta0\Default); $saida é o que ele responde. Answer o texto ('' se nada voltou em 30 s).
	 O COM liga o processo à área em que ele nasce: trocar a área da linha de execução depois não adianta (testado)."
	| arq texto si pi area ok h fim r |
	arq := (ImperiumWin32 variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_cad\ativo_' , Time millisecondClockValue printString , '.txt'.
	arq asFileEntry parent assureExistence.
	texto := '$ProgressPreference=''SilentlyContinue'';' , comando , ';[IO.File]::WriteAllText(''' , arq , ''',$saida)'.
	area := self bstrDe: 'WinSta0\Default'.
	si := ByteArray new: 104.
	si uint32At: 1 put: 104; int64At: 17 put: area; uint32At: 61 put: 1.
	pi := ByteArray new: 24.
	[ok := ImperiumWin32 criaProcesso: nil
		linha: (ImperiumWin32 utf16De: '"' , (ImperiumProcesso executavel: #powershell) , '" -NoProfile -NonInteractive -ExecutionPolicy Bypass -EncodedCommand ' , (ImperiumWin32 base64: (ImperiumWin32 utf16SemZero: texto)))
		atrProc: nil atrThread: nil herda: 0 flags: 16r08000000 ambiente: nil diretorio: nil inicio: si info: pi] ensure: [self soltaBstr: area].
	ok = 0 ifTrue: [^ImperiumComErro sinaliza: 'não iniciei o PowerShell na área comum' hresult: 0].
	h := pi int64At: 1.
	ImperiumWin32 fecha: (pi int64At: 9).
	fim := Time millisecondClockValue + 30000.
	[(ImperiumWin32 espera: h ms: 0) = 258 and: [Time millisecondClockValue < fim]] whileTrue: [self pausa: 30].
	(ImperiumWin32 espera: h ms: 0) = 258 ifTrue: [ImperiumWin32 terminaProcesso: h codigo: 1].
	ImperiumWin32 fecha: h.
	arq asFileEntry exists ifFalse: [^''].
	r := (ImperiumArquivo em: arq) texto.
	arq asFileEntry delete.
	^r! !

!ImperiumCom class methodsFor: '*Imperium-Cad'!
correnteDe: bytes tamanho: n
	<apicall: uint64 'SHCreateMemStream' (byte* uint32) module: 'shlwapi.dll'>
	^self externalCallFailed! !

!ImperiumCom class methodsFor: '*Imperium-Cad'!
desembrulha: corrente iid: iid em: saida
	<apicall: int32 'CoUnmarshalInterface' (uint64 byte* byte*) module: 'ole32.dll'>
	^self externalCallFailed! !

!ImperiumCom class methodsFor: '*Imperium-Cad'!
programaDoAtivo
	^'$ErrorActionPreference=''Stop''
Add-Type -TypeDefinition @"
using System; using System.Text; using System.Runtime.InteropServices; using System.Runtime.InteropServices.ComTypes; using System.Threading;
public static class ImperiumAtivo {
 [DllImport("ole32.dll", CharSet=CharSet.Unicode)] static extern int CLSIDFromProgID(string p, out Guid g);
 [DllImport("oleaut32.dll")] static extern int GetActiveObject(ref Guid g, IntPtr r, out IntPtr o);
 [DllImport("ole32.dll")] static extern int CreateStreamOnHGlobal(IntPtr h, bool d, out IStream s);
 [DllImport("ole32.dll")] static extern int CoMarshalInterface(IStream s, ref Guid i, IntPtr o, uint c, IntPtr z, uint f);
 static string saida = "NADA";
 public static string Pega(string progid) { Thread t = new Thread(delegate() { try { Faz(progid); } catch (Exception e) { saida = "ERRO " + e.Message; } }); t.SetApartmentState(ApartmentState.MTA); t.Start(); t.Join(); return saida; }
 static void Faz(string progid) {
  Guid g; if (CLSIDFromProgID(progid, out g) !!= 0) return;
  IntPtr o; int hr = GetActiveObject(ref g, IntPtr.Zero, out o);
  if (hr !!= 0) { saida = "NADA 0x" + hr.ToString("X8"); return; }
  Guid d = new Guid("00020400-0000-0000-C000-000000000046");
  IStream s; CreateStreamOnHGlobal(IntPtr.Zero, true, out s);
  hr = CoMarshalInterface(s, ref d, o, 0, IntPtr.Zero, 0);
  if (hr !!= 0) { saida = "ERRO CoMarshalInterface 0x" + hr.ToString("X8"); return; }
  System.Runtime.InteropServices.ComTypes.STATSTG st; s.Stat(out st, 1);
  byte[] b = new byte[(int)st.cbSize]; s.Seek(0, 0, IntPtr.Zero); s.Read(b, b.Length, IntPtr.Zero);
  StringBuilder x = new StringBuilder("OBJREF "); foreach (byte y in b) x.Append(y.ToString("X2")); saida = x.ToString();
 }
}
"@
$saida=[ImperiumAtivo]::Pega(''@PROGID@'')'! !
