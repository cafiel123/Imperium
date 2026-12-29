# c3d/comum.py - funções dos scripts de desenho do módulo c3d (estilo, rotulos, contorno, perfil_desenho, ordem, preenche, cotas).
# O ImperiumC3d junta este arquivo ao script que tem a linha "# usa comum.py". Roda dentro do Civil 3D, depois do prelúdio.
# Medidas de texto, traço e folga em mm da folha: mm(2.5) dá o tamanho no modelo pela "escala" (250 = 1:250), desenho em metros.
import math
from Autodesk.AutoCAD.Colors import Color, ColorMethod

R, W = ADS.OpenMode.ForRead, ADS.OpenMode.ForWrite


def arg(chave, padrao=None):
    v = CAV_ARGS.get(chave)
    return padrao if v is None or v == "" else v


def num(chave, padrao=None):
    v = arg(chave)
    return padrao if v is None else float(str(v).replace(",", "."))


def sim(chave, padrao=False):
    v = arg(chave)
    return padrao if v is None else str(v).strip().lower() in ("sim", "true", "1", "s")


def mm(v):
    return v * num("escala", 250.0) / 1000.0


def lista(texto):
    return [x.strip() for x in str(texto or "").split(",") if x.strip()]


def pontos(texto):
    """'x,y;x,y' (ou espaço no lugar da vírgula) -> [(x, y)]"""
    r = []
    for p in str(texto or "").replace("|", ";").split(";"):
        c = p.replace(",", " ").split()
        if len(c) >= 2:
            r.append((float(c[0]), float(c[1])))
    return r


def ptbr(v, casas=2):
    """1002.3525 -> '1.002,35'; metade para cima, com folga para o erro do float"""
    n = int(math.floor(abs(v) * 10 ** casas + 0.5 + 1e-6))
    s = str(n).rjust(casas + 1, "0")
    i, d = (s[:-casas], s[-casas:]) if casas else (s, "")
    i = f"{int(i):,}".replace(",", ".")
    return ("-" if v < 0 and n else "") + i + ("," + d if casas else "")


def ponto_decimal(v, casas):
    return ptbr(v, casas).replace(".", "").replace(",", ".")


def cor_de(texto):
    """'120,70,20' = RGB; '1' = cor do índice; None = da camada"""
    c = lista(texto)
    if not c:
        return Color.FromColorIndex(ColorMethod.ByLayer, 256)
    if len(c) == 3:
        return Color.FromRgb(int(c[0]), int(c[1]), int(c[2]))
    return Color.FromColorIndex(ColorMethod.ByAci, int(c[0]))


ESPESSURAS = (0, 5, 9, 13, 15, 18, 20, 25, 30, 35, 40, 50, 53, 60, 70, 80, 90, 100, 106, 120, 140, 158, 200, 211)


def espessura(milimetros):
    if milimetros is None:
        return ADS.LineWeight.ByLayer
    v = min(ESPESSURAS, key=lambda e: abs(e - float(milimetros) * 100))
    return getattr(ADS.LineWeight, f"LineWeight{v:03d}")


def camada(tr, nm, cor="7", esp=0.18):
    """Nome da camada; cria a que falta e não mexe na que existe."""
    lt = tr.GetObject(db.LayerTableId, R)
    if not lt.Has(nm):
        c = ADS.LayerTableRecord()
        c.Name = nm
        c.Color = cor_de(cor)
        c.LineWeight = espessura(esp)
        tr.GetObject(db.LayerTableId, W).Add(c)
        tr.AddNewlyCreatedDBObject(c, True)
    return nm


def superficie(tr, nm, modo=ADS.OpenMode.ForRead):
    i = por_nome(cdoc.GetSurfaceIds(), nm, tr)
    if i is None:
        log(f"ERRO superfície não encontrada: {nm}")
        return None
    return tr.GetObject(i, modo)


def cota_em(s, x, y):
    """Cota da superfície em (x, y); None fora dela."""
    try:
        return s.FindElevationAtXY(float(x), float(y))
    except Exception:
        return None


def modelo(tr, modo=ADS.OpenMode.ForWrite):
    return tr.GetObject(ADS.SymbolUtilityServices.GetBlockModelSpaceId(db), modo)


def poe(tr, ms, ent, cam, cor=None, esp=None):
    ent.Layer = cam
    if cor is not None:
        ent.Color = cor_de(cor)
    if esp is not None:
        ent.LineWeight = espessura(esp)
    ms.AppendEntity(ent)
    tr.AddNewlyCreatedDBObject(ent, True)
    return ent


def polilinha(tr, ms, ps, cam, fechada=False, cor=None, esp=None):
    p = ADS.Polyline()
    for i, (x, y) in enumerate(ps):
        p.AddVertexAt(i, AG.Point2d(x, y), 0.0, 0.0, 0.0)
    p.Closed = fechada
    return poe(tr, ms, p, cam, cor, esp)


def hachura(tr, ms, ps, cam, cor=None, padrao="SOLID", escala=1.0):
    h = ADS.Hatch()
    poe(tr, ms, h, cam, cor)
    h.SetHatchPattern(ADS.HatchPatternType.PreDefined, padrao)
    if padrao != "SOLID":
        h.PatternScale = escala
        h.SetHatchPattern(ADS.HatchPatternType.PreDefined, padrao)
    v, b = AG.Point2dCollection(), AG.DoubleCollection()
    for x, y in list(ps) + [ps[0]]:
        v.Add(AG.Point2d(x, y))
        b.Add(0.0)
    h.AppendLoop(ADS.HatchLoopTypes.Default, v, b)
    h.EvaluateHatch(True)
    return h


def da_tabela(tr, tabela, nm):
    """Registro de uma tabela do desenho pelo nome, ou None: no PythonNet ela não aceita tabela[nome] ("unindexable object")."""
    for i in tr.GetObject(tabela, R):
        if str(tr.GetObject(i, R).Name).upper() == nm.upper():
            return i
    return None


def estilo_de_texto(tr):
    return da_tabela(tr, db.TextStyleTableId, arg("fonte", "ARIAL")) or db.Textstyle


def texto(tr, ms, t, x, y, altura, cam, giro=0.0, onde="MiddleCenter", fundo=True, cor=None):
    """Texto com fundo branco; altura em mm da folha, giro em graus."""
    m = ADS.MText()
    m.SetDatabaseDefaults(db)
    m.TextStyleId = estilo_de_texto(tr)
    m.Contents = t
    m.TextHeight = mm(altura)
    m.Attachment = getattr(ADS.AttachmentPoint, onde)
    m.Location = AG.Point3d(x, y, 0.0)
    m.Rotation = math.radians(giro)
    if fundo:
        m.BackgroundFill = True
        m.UseBackgroundColor = False
        m.BackgroundFillColor = Color.FromRgb(255, 255, 255)
        m.BackgroundScaleFactor = 1.2
    return poe(tr, ms, m, cam, cor)


def largura(t, altura):
    """Largura (mm da folha) do texto em Arial, linha mais comprida; a altura é a da maiúscula (0,716 da fonte)."""
    f = lambda c: 0.39 if c in ".,;:il |'-()" else 1.16 if c in "mMW" else 0.78 if c.isdigit() or c.islower() else 0.98
    return max(sum(f(c) for c in l) for l in t.split("\\P")) * altura


class Ocupado:
    """O que já está desenhado, em pontos, para pôr texto em lugar livre."""

    def __init__(self, passo):
        self.passo, self.celula, self.d = passo, passo * 8, {}

    def ponto(self, x, y):
        self.d.setdefault((int(x // self.celula), int(y // self.celula)), []).append((x, y))

    def segmento(self, a, b):
        n = max(1, int(math.hypot(b[0] - a[0], b[1] - a[1]) / self.passo) + 1)
        for i in range(n + 1):
            self.ponto(a[0] + (b[0] - a[0]) * i / n, a[1] + (b[1] - a[1]) * i / n)

    def caixa(self, x0, y0, x1, y1):
        n = max(1, int((y1 - y0) / self.passo) + 1)
        for i in range(n + 1):
            self.segmento((x0, y0 + (y1 - y0) * i / n), (x1, y0 + (y1 - y0) * i / n))

    def curva(self, c):
        try:
            a, b = c.StartParam, c.EndParam
            ta, tb = c.GetDistanceAtParameter(a), c.GetDistanceAtParameter(b)
            n = min(4000, max(1, int((tb - ta) / self.passo) + 1))
            for i in range(n + 1):
                p = c.GetPointAtDist(min(tb, ta + (tb - ta) * i / n))
                self.ponto(p.X, p.Y)
        except Exception:
            pass

    def batidas(self, x, y, larg, alt, giro=0.0):
        """Quantos pontos caem na caixa larg x alt (modelo) centrada em (x, y), girada em radianos."""
        c, s, r, n = math.cos(giro), math.sin(giro), math.hypot(larg, alt) / 2, 0
        for i in range(int((x - r) // self.celula), int((x + r) // self.celula) + 1):
            for j in range(int((y - r) // self.celula), int((y + r) // self.celula) + 1):
                for px, py in self.d.get((i, j), ()):
                    dx, dy = px - x, py - y
                    if abs(dx * c + dy * s) < larg / 2 and abs(dy * c - dx * s) < alt / 2:
                        n += 1
        return n

    def do_modelo(self, tr, ms, regiao):
        """Linhas, polilinhas, textos e cotas do Model dentro da região (x0, y0, x1, y1)."""
        for i in ms:
            o = tr.GetObject(i, R)
            nm = o.GetType().Name
            if nm not in ("Line", "Polyline", "Polyline2d", "Arc", "Circle", "DBText", "MText") and "Dimension" not in nm:
                continue
            try:
                e = o.GeometricExtents
            except Exception:
                continue
            a, b = e.MinPoint, e.MaxPoint
            if b.X < regiao[0] or a.X > regiao[2] or b.Y < regiao[1] or a.Y > regiao[3]:
                continue
            if nm in ("DBText", "MText"):
                self.caixa(a.X, a.Y, b.X, b.Y)
            elif "Dimension" in nm:
                p = o.TextPosition
                self.caixa(p.X - mm(6), p.Y - mm(6), p.X + mm(6), p.Y + mm(6))
            else:
                self.curva(o)


def curvas_da_cota(tr, s, z):
    """Curvas de nível da cota z como listas de pontos; as polilinhas extraídas são apagadas."""
    r = []
    try:
        ids = s.ExtractContoursAt(float(z))
    except Exception:
        return r
    for i in ids:
        c = tr.GetObject(i, W)
        a, b = c.GetDistanceAtParameter(c.StartParam), c.GetDistanceAtParameter(c.EndParam)
        ps, k = [], c.StartParam
        while k <= c.EndParam + 1e-9:
            p = c.GetPointAtParameter(min(k, c.EndParam))
            ps.append((p.X, p.Y))
            k += 1.0
        if len(ps) > 1 and b - a > 0:
            r.append((ps, bool(c.Closed)))
        c.Erase()
    return r


def cotas_mestras(s, passo):
    g = s.GetGeneralProperties()
    k = math.ceil(g.MinimumElevation / passo - 1e-9)
    r = []
    while k * passo <= g.MaximumElevation + 1e-9:
        r.append(round(k * passo, 6))
        k += 1
    return r


def limites(s):
    """Caixa da superfície. No Civil 3D ela vem folgada (100 m para cada lado no terreno de teste): não serve para saber
    se um ponto está no terreno; para isso, cota_em."""
    e = s.GeometricExtents
    return e.MinPoint.X, e.MinPoint.Y, e.MaxPoint.X, e.MaxPoint.Y
