'Imperium-Pdf-Motor: a ilha de PDF (ImperiumPdfMotor: PyMuPDF num processo só, conversando por linhas de JSON) e as contas e textos na forma do Python (ImperiumPdfPy). 26/12/2026.'!

ImperiumProcesso subclass: #ImperiumPdfMotor
	instanceVariableNames: 'canal retendo pedacos documentos memoriaMb'
	classVariableNames: 'Abertos'
	poolDictionaries: ''
	category: 'Imperium-Pdf'!

Object subclass: #ImperiumPdfPy
	instanceVariableNames: ''
	classVariableNames: 'Dobras'
	poolDictionaries: ''
	category: 'Imperium-Pdf'!

!ImperiumPdfMotor commentStamp: 'W05 26/Dec/2026' prior: 0!
A ilha de PDF: um processo Python com o PyMuPDF que fica aberto só enquanto o bloco roda e atende vários pedidos (uma linha de JSON cada).
	ImperiumPdfMotor durante: [:m | m folhas: #(1 2) de: 'C:\x\a.pdf' quer: #('texto')].
Um durante: dentro de outro usa o mesmo processo: agrupar várias consultas num bloco paga a abertura uma vez só.
O motor só lê, desenha e grava PDF; escolha de folhas, comparação, conferência e relatório são das classes ImperiumPdf….
Teto de memória do processo: 1 GB (memoriaMb:), imposto pelo Windows; os documentos são lidos folha a folha.!

!ImperiumPdfPy commentStamp: 'W05 26/Dec/2026' prior: 0!
Contas e textos na forma do Python, para a saída bater com a dos scripts antigos (lado da classe): arredonda: (meio para o par) fixo:casas: repr: (Array = tupla, OrderedCollection = lista) apara: emBranco: linhas: dobra: radical:em:.!

!ImperiumPdfMotor class methodsFor: 'usar'!
durante: umBloco
	"umBloco recebe o motor. O processo fecha ao fim do bloco mais de fora, com erro ou sem."
	| eu motor |
	eu := Processor activeProcess.
	motor := self abertos at: eu ifAbsent: [nil].
	motor ifNotNil: [^umBloco value: motor].
	motor := self novo.
	^[motor abreCanal.
	  self abertos at: eu put: motor.
	  umBloco value: motor]
		ensure: [
			self abertos removeKey: eu ifAbsent: [nil].
			motor encerra]! !

!ImperiumPdfMotor class methodsFor: 'private'!
abertos
	^Abertos ifNil: [Abertos := IdentityDictionary new]! !

!ImperiumPdfMotor class methodsFor: 'private'!
novo
	^(self programa: (ImperiumProcesso executavel: #python) argumentos: {'-I'. '-X'. 'utf8'. '-c'. self programa})
		rotulo: 'motor de PDF'; limite: 900; memoriaMb: 1024; yourself! !

!ImperiumPdfMotor class methodsFor: 'usar'!
versao
	^self durante: [:m | (m pede: 'versao' com: #()) at: 'v']! !

!ImperiumPdfMotor methodsFor: 'opcoes'!
memoriaMb: n
	memoriaMb := n! !

!ImperiumPdfMotor methodsFor: 'private'!
fecha: umHandle
	"Durante o inicia, a ponta de escrita do filho fica guardada em vez de fechar"
	(retendo == true and: [umHandle notNil and: [umHandle = inW]]) ifTrue: [^canal := umHandle].
	^super fecha: umHandle! !

!ImperiumPdfMotor methodsFor: 'private'!
poe: bytes
	"o lePipe: entrega aqui o que chegou"
	pedacos add: bytes! !

!ImperiumPdfMotor methodsFor: 'private'!
abreCanal
	| falha |
	documentos := Dictionary new.
	self ambiente: (Dictionary new at: 'IMPERIUM_PDF_MB' put: memoriaMb printString; yourself).
	retendo := true.
	falha := [self inicia] ensure: [retendo := false].
	falha ifNotNil: [self encerra. ^ImperiumErro signal: 'motor de PDF: ' , falha]! !

!ImperiumPdfMotor methodsFor: 'private'!
encerra
	"Fecha a entrada (o Python termina sozinho), espera até 3 s e solta tudo; o que sobrar morre com o Job"
	| fim |
	canal ifNotNil: [super fecha: canal. canal := nil].
	hProc ifNotNil: [
		fim := Time millisecondClockValue + 3000.
		[(ImperiumWin32 espera: hProc ms: 0) = 0 or: [Time millisecondClockValue > fim]] whileFalse: [(Delay forMilliseconds: 3) wait].
		(ImperiumWin32 espera: hProc ms: 0) = 0 ifFalse: [self encerraArvore]].
	self fechaTudo! !

!ImperiumPdfMotor methodsFor: 'private'!
escreve: bytes
	| escritos pos n |
	escritos := ByteArray new: 4.
	pos := 1.
	[pos <= bytes size] whileTrue: [
		n := bytes size - pos + 1 min: 32768.
		(ImperiumWin32 escreve: canal buffer: (bytes copyFrom: pos to: pos + n - 1) tamanho: n escritos: escritos sobreposto: nil) = 0
			ifTrue: [^false].
		pos := pos + (escritos uint32At: 1)].
	^true! !

!ImperiumPdfMotor methodsFor: 'private'!
leLinha
	"Bytes da resposta, sem a quebra; nil se o motor caiu ou passou do limite"
	| buf estado pausa fim lixo |
	pedacos := OrderedCollection new.
	buf := ByteArray new: 65536.
	lixo := ImperiumColetor maximo: 65536.
	pausa := 1.
	fim := Time millisecondClockValue + (limite * 1000).
	[estado := self lePipe: outR buffer: buf em: self.
	 self lePipe: errR buffer: buf em: lixo.
	 estado = #quebrado ifTrue: [^nil].
	 pedacos notEmpty and: [pedacos last last = 10]] whileFalse: [
		Time millisecondClockValue > fim ifTrue: [self encerraArvore. ^nil].
		estado = #leu ifTrue: [pausa := 1] ifFalse: [(Delay forMilliseconds: pausa) wait. pausa := pausa + 1 min: 10]].
	^self junta: pedacos! !

!ImperiumPdfMotor methodsFor: 'private'!
junta: partes
	| tudo i |
	partes size = 1 ifTrue: [^partes first allButLast].
	tudo := ByteArray new: (partes inject: 0 into: [:s :p | s + p size]).
	i := 1.
	partes do: [:p | tudo replaceFrom: i to: i + p size - 1 with: p startingAt: 1. i := i + p size].
	^tudo allButLast! !

!ImperiumPdfMotor methodsFor: 'pedir'!
pede: umaOperacao com: pares
	"pares: {'nome'. valor. 'nome'. valor…}. Answer o que o motor devolveu (Dictionary, Array, número ou texto); erro do motor vira ImperiumErro."
	| d r |
	canal ifNil: [^ImperiumErro signal: 'motor de PDF fechado: use dentro de ImperiumPdfMotor durante:'].
	d := OrderedDictionary new.
	d at: 'op' put: umaOperacao.
	1 to: pares size by: 2 do: [:i | d at: (pares at: i) put: (pares at: i + 1)].
	r := (self escreve: (ImperiumTexto bytesDe: (ImperiumJson escrever: d)) , #[10]) ifTrue: [self leLinha] ifFalse: [nil].
	r ifNil: [
		super fecha: canal. canal := nil.
		^ImperiumErro signal: 'motor de PDF caiu em ' , umaOperacao , ' (passou de ' , memoriaMb printString , ' MB ou de ' , limite printString , ' s, ou foi encerrado)'].
	r := (ImperiumJson ler: r) dado.
	(r at: 'erro' ifAbsent: [nil]) ifNotNil: [:e | ^ImperiumErro signal: 'PDF: ' , (ImperiumNome curto: e em: 300)].
	^r at: 'r'! !

!ImperiumPdfMotor methodsFor: 'pedir'!
abre: umCaminho
	"Dictionary n, titulo, cripto; o documento fica aberto até o fim do bloco"
	^documentos at: umCaminho ifAbsent: [ | r |
		r := self pede: 'abre' com: {'arq'. umCaminho}.
		documentos at: umCaminho put: r.
		r]! !

!ImperiumPdfMotor methodsFor: 'pedir'!
fechaDocumento: umCaminho
	(documentos removeKey: umCaminho ifAbsent: [nil]) ifNotNil: [:d | self pede: 'fecha' com: {'arq'. umCaminho}]! !

!ImperiumPdfMotor methodsFor: 'pedir'!
folhas: numeros de: umCaminho quer: partes
	"Um Dictionary por folha. partes: 'medida' (rect, rot) 'texto' 'corrido' (espaços colapsados) 'marca' (hash do texto) 'blocos' 'palavras' 'imagens' 'retrato'"
	^self folhas: numeros de: umCaminho quer: partes termo: nil! !

!ImperiumPdfMotor methodsFor: 'pedir'!
folhas: numeros de: umCaminho quer: partes termo: umTermo
	"com termo, cada folha traz também 'busca': os retângulos do termo, na folha como é vista"
	self abre: umCaminho.
	^self pede: 'folhas' com: {'arq'. umCaminho. 'ps'. numeros asArray. 'quer'. partes. 'termo'. umTermo}! !

!ImperiumPdfMotor methodsFor: 'pedir'!
folhas: numeros de: umCaminho quer: partes emGruposDe: k do: umBloco
	"Como folhas:de:quer:, k de cada vez, para PDF grande não passar inteiro pela memória"
	| ns |
	ns := numeros asArray.
	1 to: ns size by: k do: [:i |
		(self folhas: (ns copyFrom: i to: (i + k - 1 min: ns size)) de: umCaminho quer: partes) do: umBloco]! !

!ImperiumPdfMotor class methodsFor: 'ilha'!
programa
	"Só motor: abrir, ler, desenhar, juntar, trocar imagem, gravar. Nenhuma decisão sobre o resultado."
	^'import sys, os, json, re, hashlib, ctypes
import ctypes.wintypes as w
def teto(mb):
    k = ctypes.WinDLL("kernel32"); k.CreateJobObjectW.restype = w.HANDLE; k.GetCurrentProcess.restype = w.HANDLE
    k.SetInformationJobObject.argtypes = [w.HANDLE, ctypes.c_int, ctypes.c_void_p, w.DWORD]
    k.AssignProcessToJobObject.argtypes = [w.HANDLE, w.HANDLE]
    j = k.CreateJobObjectW(None, None); b = ctypes.create_string_buffer(144)
    ctypes.c_uint32.from_buffer(b, 16).value = 0x100
    ctypes.c_uint64.from_buffer(b, 112).value = mb << 20
    k.SetInformationJobObject(j, 9, b, 144); k.AssignProcessToJobObject(j, k.GetCurrentProcess())
teto(int(os.environ.get("IMPERIUM_PDF_MB", "1024")))
fora = sys.stdout.buffer; sys.stdout = sys.stderr
import fitz
fitz.TOOLS.mupdf_display_errors(False); fitz.TOOLS.mupdf_display_warnings(False)
D = {}
SALVA = dict(garbage=4, deflate=True, deflate_images=True, deflate_fonts=True, use_objstms=1, compression_effort=100)
def sha(b): return hashlib.sha1(b).hexdigest()
def grava(nome, b):
    with open(nome, "wb") as f: f.write(b)
vezes = 0
def alivia():
    global vezes
    vezes += 1
    if vezes % 20 == 0: fitz.TOOLS.store_shrink(100)
def versao(): return {"v": fitz.VersionBind}
def abre(arq):
    d = D[arq] = fitz.open(arq)
    return {"n": d.page_count, "titulo": (d.metadata or {}).get("title") or "", "cripto": bool(d.is_encrypted)}
def fecha(arq):
    D.pop(arq).close()
def sumario(arq): return D[arq].get_toc()
def marcadores(arq): return json.dumps([D[arq].get_toc(), D[arq].get_page_labels()])
def folhas(arq, ps, quer, termo=None):
    out = []
    for p in ps:
        g = D[arq][p - 1]; r = {"p": p}
        if "medida" in quer: r["rect"] = list(g.rect); r["rot"] = g.rotation
        if "texto" in quer: r["texto"] = g.get_text()
        if "corrido" in quer: r["corrido"] = " ".join(g.get_text("text").split())
        if "marca" in quer: r["marca"] = sha(g.get_text().encode("utf-8", "surrogatepass"))
        if "blocos" in quer: r["blocos"] = [list(b[:5]) for b in g.get_text("blocks")]
        if "palavras" in quer: r["palavras"] = [list(b[:4]) for b in g.get_text("words")]
        if "imagens" in quer: r["imagens"] = [list(x) for im in g.get_images(full=True) for x in g.get_image_rects(im[0])]
        if "retrato" in quer:
            r["retrato"] = [sha(" ".join(g.get_text().split()).encode("utf-8", "surrogatepass")), len(g.get_image_info()),
                            [list(x) for x in sorted((f[3], f[1]) for f in g.get_fonts())], len(g.get_links())]
        if termo:
            r["busca"] = []
            for x in g.search_for(termo):
                v = x * g.rotation_matrix; v.normalize(); r["busca"].append(list(v))
        out.append(r)
    alivia()
    return out
def render(arq, p, dpi, clip, png):
    x = D[arq][p - 1].get_pixmap(dpi=dpi, clip=fitz.Rect(clip) if clip else None, annots=True)
    x.save(png); alivia()
    return [x.width, x.height]
def acha(padroes, textos, maximo):
    rx = [re.compile(p, f) for p, f in padroes]; out = []
    for t in textos:
        linha = []
        for r in rx:
            v = []
            for m in r.finditer(t):
                v.append([m.start(), m.end()])
                if len(v) >= maximo: break
            linha.append(v)
        out.append(linha)
    return out
def monta(saida, partes):
    out = fitz.open()
    for arq, ps in partes:
        with fitz.open(arq) as s:
            for f in ps: out.insert_pdf(s, from_page=f - 1, to_page=f - 1)
    n = out.page_count
    if n: out.save(saida, garbage=3, deflate=True)
    out.close(); alivia()
    return n
def nbytes(arq):
    n = 0; resto = b""
    with open(arq, "rb") as f:
        while b := f.read(1 << 20):
            b = resto + b; n += b.count(b"/ByteRange"); resto = b[-9:]
    return n
def comeca(arq, com):
    if os.path.getsize(arq) < os.path.getsize(com): return False
    with open(arq, "rb") as f, open(com, "rb") as g:
        while b := g.read(1 << 20):
            if f.read(len(b)) !!= b: return False
    return True
def recursos(d, g):
    res = {}; r = d.xref_get_key(g.xref, "Resources")
    for cat in ("XObject", "Font"):
        if r[0] == "xref": k = d.xref_get_key(int(r[1].split()[0]), cat)
        else:
            m = re.search(r"/" + cat + r"\s*(<<.*?>>|\d+ 0 R)", r[1] or "", re.S)
            k = ("dict", m.group(1)) if m else ("null", "")
        if k[0] == "xref": t = d.xref_object(int(k[1].split()[0]))
        elif k[0] == "dict": t = k[1]
        else: continue
        for nome, x in re.findall(r"/([^\s/<>\[\]]+)\s+(\d+)\s+0\s+R", t): res[(cat, nome)] = int(x)
    return [[c, n, x] for (c, n), x in res.items()]
def anots(g):
    return [[a.type[1], list(a.rect)] for a in g.annots() or []] + [["campo:" + (c.field_type_string or ""), list(c.rect)] for c in g.widgets() or []]
def par(a, b, p, dpi, pasta):
    out = []; con = []; pix = []
    for arq in (a, b):
        d = D[arq]; g = d[p - 1]
        try: im = [[x["digest"].hex(), list(x["bbox"])] for x in g.get_image_info(hashes=True)]
        except Exception: im = None
        c = g.read_contents(); x = g.get_pixmap(dpi=dpi, annots=False)
        con.append(c); pix.append(x)
        out.append({"rect": list(g.rect), "rot": g.rotation, "texto": g.get_text("text"), "recursos": recursos(d, g), "imagens": im,
                    "anots": anots(g), "largura": x.width, "altura": x.height, "canais": x.n})
    ic = con[0] == con[1]; ip = pix[0].samples_mv == pix[1].samples_mv
    for n in (0, 1):
        if not ic: grava(os.path.join(pasta, "c%d.bin" % n), con[n])
        if not ip and (pix[0].width, pix[0].height) == (pix[1].width, pix[1].height): grava(os.path.join(pasta, "p%d.bin" % n), pix[n].samples_mv)
    alivia()
    return {"a": out[0], "b": out[1], "conteudo_igual": ic, "pixels_iguais": ip}
TIRA = re.compile(r"/Length\s*(\d+\s+0\s+R|\d+)|/Filter\s*(/\w+|\[[^\]]*\])|/DecodeParms\s*(<<[^>]*>>|\[[^\]]*\])")
def objetos(arq, xs, fora_, maximo):
    d = D[arq]; visto = set(fora_); fila = list(xs); out = []
    while fila and len(out) < maximo:
        x = fila.pop(0)
        if x in visto: continue
        visto.add(x); o = TIRA.sub("", d.xref_object(x, compressed=True)); refs = [int(n) for n in re.findall(r"(\d+) 0 R", o)]
        s = sha(d.xref_stream(x) or b"") if d.xref_is_stream(x) else ""
        out.append([x, sha((" ".join(re.sub(r"\d+ 0 R", "R", o).split())).encode("utf-8", "surrogatepass")) + s, refs]); fila += refs
    return out
def cinza(a, b, p, dpi, pasta):
    x = [D[q][p - 1].get_pixmap(dpi=dpi, colorspace=fitz.csGRAY, alpha=False) for q in (a, b)]
    ig = x[0].samples_mv == x[1].samples_mv
    if not ig:
        for n in (0, 1): grava(os.path.join(pasta, "z%d.bin" % n), x[n].samples_mv)
    alivia()
    return {"iguais": ig, "a": [x[0].stride, x[0].h, x[0].w], "b": [x[1].stride, x[1].h, x[1].w]}
def comprime(arq, saida, de, ate, dpi, qualidade):
    d = fitz.open(arq); n = d.page_count
    if (de, ate) !!= (1, n): d.select(list(range(de - 1, ate)))
    M = fitz.mupdf; o = M.PdfImageRewriterOptions()
    for cor in ("color", "gray"):
        for tipo in ("lossless", "lossy"):
            q = f"{cor}_{tipo}_image_"
            setattr(o, q + "recompress_method", M.FZ_RECOMPRESS_JPEG); setattr(o, q + "subsample_method", M.FZ_SUBSAMPLE_BICUBIC)
            setattr(o, q + "subsample_threshold", dpi + 10); setattr(o, q + "subsample_to", dpi)
            setattr(o, q + "recompress_quality", str(qualidade))
    o.recompress_when = M.FZ_RECOMPRESS_WHEN_SMALLER
    d.rewrite_images(options=o)
    d.save(saida, **SALVA); d.close(); fitz.TOOLS.store_shrink(100)
    return n
def remonta(arq, saida, de, ate, partes):
    og, fim = fitz.open(arq), fitz.open(); n = og.page_count
    if de > 1: fim.insert_pdf(og, from_page=0, to_page=de - 2)
    for x in partes:
        with fitz.open(x) as pt: fim.insert_pdf(pt)
    if ate < n: fim.insert_pdf(og, from_page=ate, to_page=n - 1)
    fim.set_metadata(og.metadata)
    if og.get_page_labels(): fim.set_page_labels(og.get_page_labels())
    if og.get_toc(): fim.set_toc(og.get_toc())
    fim.save(saida, **SALVA); fim.close(); og.close(); fitz.TOOLS.store_shrink(100)
    return n
def poe(arq, p, rect, png, xref):
    g = D[arq][p - 1]; r = fitz.Rect(rect)
    if xref: return g.insert_image(r, xref=xref, keep_proportion=True, overlay=True)
    return g.insert_image(r, filename=png, keep_proportion=True, overlay=True)
def salva(arq, saida): D[arq].save(saida, garbage=0, deflate=True)
def extrai(arq, p, largura, altura, png):
    d = D[arq]; c = [im for im in d[p - 1].get_images(full=True) if (im[2], im[3]) == (largura, altura)]
    if not c: return None
    x = fitz.Pixmap(d, c[0][0])
    if c[0][1]:
        if x.alpha: x = fitz.Pixmap(x, 0)
        x = fitz.Pixmap(x, fitz.Pixmap(d, c[0][1]))
    x.save(png)
    return [x.width, x.height, int(x.alpha)]
OPS = {f.__name__: f for f in (versao, abre, fecha, sumario, marcadores, folhas, render, acha, monta, nbytes, comeca, par, objetos, cinza, comprime, remonta, poe, salva, extrai)}
for linha in sys.stdin.buffer:
    q = json.loads(linha)
    try: r = {"r": OPS[q.pop("op")](**q)}
    except MemoryError: r = {"erro": "passou do teto de memoria"}
    except Exception as e: r = {"erro": type(e).__name__ + ": " + " ".join(str(e).split())}
    fora.write(json.dumps(r, ensure_ascii=False).replace("\ufeff", "").encode("utf-8", "replace") + b"\n"); fora.flush()
'! !


"======================== forma do Python ========================"!

!ImperiumPdfPy class methodsFor: 'numeros'!
arredonda: x
	"Inteiro mais próximo; meio exato vai para o par"
	| f n resto |
	f := x isFloat ifTrue: [x asTrueFraction] ifFalse: [x].
	n := f floor. resto := f - n.
	^(resto > (1/2) or: [resto = (1/2) and: [n odd]]) ifTrue: [n + 1] ifFalse: [n]! !

!ImperiumPdfPy class methodsFor: 'numeros'!
tupla: numeros
	"Array dos números arredondados"
	^numeros asArray collect: [:v | self arredonda: v]! !

!ImperiumPdfPy class methodsFor: 'numeros'!
fixo: x casas: n
	"'12.30': n casas, com ponto e sem milhar"
	^((ImperiumBr de: x asFloat casas: n) copyReplaceAll: '.' with: '') copyReplaceAll: ',' with: '.'! !

!ImperiumPdfPy class methodsFor: 'textos'!
repr: x
	"Array -> (1, 2); OrderedCollection -> ['a', 'b']; texto entre aspas simples"
	x isString ifTrue: [^self reprTexto: x].
	(x isKindOf: OrderedCollection) ifTrue: [^'[' , (self junta: (x collect: [:v | self repr: v]) com: ', ') , ']'].
	(x isKindOf: Array) ifTrue: [^'(' , (self junta: (x collect: [:v | self repr: v]) com: ', ') , (x size = 1 ifTrue: [',)'] ifFalse: [')'])].
	^x printString! !

!ImperiumPdfPy class methodsFor: 'private'!
reprTexto: t
	| aspa |
	aspa := ((t includes: $') and: [(t includes: $") not]) ifTrue: [$"] ifFalse: [$'].
	^String streamContents: [:ws |
		ws nextPut: aspa.
		t do: [:c | | cp |
			cp := c codePoint.
			(c = aspa or: [c = $\])
				ifTrue: [ws nextPut: $\; nextPut: c]
				ifFalse: [cp = 10 ifTrue: [ws nextPutAll: '\n'] ifFalse: [cp = 13 ifTrue: [ws nextPutAll: '\r'] ifFalse: [cp = 9 ifTrue: [ws nextPutAll: '\t']
					ifFalse: [(self imprime: cp)
						ifTrue: [ws nextPut: c]
						ifFalse: [cp < 256
							ifTrue: [ws nextPutAll: '\x'; nextPutAll: (self hexa: cp digitos: 2)]
							ifFalse: [ws nextPutAll: '\u'; nextPutAll: (self hexa: cp digitos: 4)]]]]]]].
		ws nextPut: aspa]! !

!ImperiumPdfPy class methodsFor: 'private'!
imprime: cp
	cp < 32 ifTrue: [^false].
	cp < 127 ifTrue: [^true].
	(cp <= 160 or: [cp = 173]) ifTrue: [^false].
	cp < 16r2000 ifTrue: [^true].
	^((cp between: 16r2000 and: 16r200F) or: [(cp between: 16r2028 and: 16r202F) or: [(cp between: 16r205F and: 16r206F)
		or: [cp = 16r3000 or: [(cp between: 16rD800 and: 16rF8FF) or: [cp = 16rFEFF]]]]]) not! !

!ImperiumPdfPy class methodsFor: 'private'!
hexa: n digitos: k
	| t |
	t := (n printStringBase: 16) asLowercase.
	[t size < k] whileTrue: [t := '0' , t].
	^t! !

!ImperiumPdfPy class methodsFor: 'textos'!
junta: textos com: separador
	^String streamContents: [:ws | textos do: [:t | ws nextPutAll: t] separatedBy: [ws nextPutAll: separador]]! !

!ImperiumPdfPy class methodsFor: 'textos'!
emBranco: c
	"os espaços do Unicode que o strip() e o split() do Python tiram"
	| cp |
	cp := c codePoint.
	cp <= 32 ifTrue: [^cp = 32 or: [(cp between: 9 and: 13) or: [cp between: 28 and: 31]]].
	cp < 133 ifTrue: [^false].
	^cp = 133 or: [cp = 160 or: [cp = 16r1680 or: [(cp between: 16r2000 and: 16r200A) or: [cp = 16r2028 or: [cp = 16r2029 or: [cp = 16r202F or: [cp = 16r205F or: [cp = 16r3000]]]]]]]]! !

!ImperiumPdfPy class methodsFor: 'textos'!
apara: t
	"sem os espaços das pontas"
	| i f |
	i := 1. f := t size.
	[i <= f and: [self emBranco: (t at: i)]] whileTrue: [i := i + 1].
	[f >= i and: [self emBranco: (t at: f)]] whileTrue: [f := f - 1].
	^(i = 1 and: [f = t size]) ifTrue: [t] ifFalse: [t copyFrom: i to: f]! !

!ImperiumPdfPy class methodsFor: 'textos'!
colapsa: t
	"espaços e quebras repetidos viram um espaço"
	^String streamContents: [:ws | | dentro algum |
		dentro := false. algum := false.
		t do: [:c |
			(self emBranco: c)
				ifTrue: [dentro := false]
				ifFalse: [
					(dentro not and: [algum]) ifTrue: [ws space].
					dentro := algum := true.
					ws nextPut: c]]]! !

!ImperiumPdfPy class methodsFor: 'textos'!
linhas: t
	"como o splitlines()"
	| lista ini i n |
	lista := OrderedCollection new.
	ini := i := 1. n := t size.
	[i <= n] whileTrue: [ | cp |
		cp := (t at: i) codePoint.
		((cp between: 10 and: 13) or: [(cp between: 28 and: 30) or: [cp = 133 or: [cp = 16r2028 or: [cp = 16r2029]]]]) ifTrue: [
			lista add: (t copyFrom: ini to: i - 1).
			(cp = 13 and: [i < n and: [(t at: i + 1) codePoint = 10]]) ifTrue: [i := i + 1].
			ini := i + 1].
		i := i + 1].
	ini <= n ifTrue: [lista add: (t copyFrom: ini to: n)].
	^lista asArray! !

!ImperiumPdfPy class methodsFor: 'textos'!
dobra: t
	"minúsculas e sem acento, caractere por caractere: o comprimento não muda e o trecho se recorta do texto original"
	(String isAscii: (ImperiumTexto bytesDe: t)) ifTrue: [^t asLowercase].
	Dobras ifNil: [Dobras := Dictionary new].
	^String streamContents: [:ws | t do: [:c | | cp |
		cp := c codePoint.
		ws nextPut: (cp < 128 ifTrue: [c asLowercase] ifFalse: [Dobras at: cp ifAbsentPut: [ | d um |
			um := [:x | String streamContents: [:w | w nextPut: x]].
			d := ImperiumNome semAcento: (um value: c).
			d := ImperiumNome minusculas: (um value: (d isEmpty ifTrue: [c] ifFalse: [d first])).
			d isEmpty ifTrue: [c] ifFalse: [d first]]])]]! !

!ImperiumPdfPy class methodsFor: 'textos'!
radical: umCaminho em: n
	"nome do arquivo sem extensão, só com letra, número, _ - . e espaço, até n caracteres"
	| s |
	s := ImperiumCaminho nome: (ImperiumCaminho semExtensao: umCaminho).
	s := String streamContents: [:ws | s do: [:c | ws nextPut: ((c isAlphaNumeric or: ['_-. ' includes: c]) ifTrue: [c] ifFalse: [$_])]].
	^s copyFrom: 1 to: (s size min: n)! !
