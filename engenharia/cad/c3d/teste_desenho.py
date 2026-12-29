# c3d/teste_desenho.py - roda o .dyn montado pelo ImperiumC3dLote num Civil 3D FINGIDO (só do teste: superfície por scipy, entidades em memória).
#   python teste_desenho.py <arquivo.dyn>     grava o log que o .dyn pede e, ao lado do .dyn, <nome>.json com o que foi desenhado
# Serve para as contas (curvas, lugares, volumes, corte e aterro) e para os textos; a API de verdade está no teste_civil3d.st.
import json
import math
import sys
import types

import numpy as np
from scipy.spatial import Delaunay


class Coisa:
    """Objeto que aceita qualquer atributo; lista vazia de cobranças: quem erra o nome da API só descobre no Civil 3D."""

    def __init__(self, *a, **k):
        self.__dict__.update(k)

    def GetType(self):
        nm = type(self).__name__
        return types.SimpleNamespace(Name=nm, GetProperty=lambda n, f: types.SimpleNamespace(CanRead=True, GetValue=lambda o, i: o.Name), BaseType=None)

    def UpgradeOpen(self):
        pass

    def Dispose(self):
        pass

    def Erase(self):
        self.apagado = True

    @property
    def ObjectId(self):
        return self

    @property
    def Handle(self):
        return types.SimpleNamespace(ToString=lambda: str(id(self)))


class P2:
    def __init__(self, x, y, z=0.0):
        self.X, self.Y, self.Z = float(x), float(y), float(z)


class Lista(list):
    Add = list.append


class Enum:
    def __getattr__(self, n):
        return n


class Tabela(Coisa):
    def __init__(self):
        self.itens = {}

    def Has(self, n):
        return n in self.itens

    def __getitem__(self, n):
        return self.itens[n]

    def __iter__(self):
        return iter(self.itens.values())

    def Add(self, o):
        if isinstance(o, str):
            o = Estilo(Name=o)
        self.itens[o.Name] = o
        return o


class Valor:
    def __init__(self, v=None):
        self.Value = v


class Estilo(Coisa):
    def __init__(self, Name):
        self.Name, self.vistas = Name, {}
        self.ContourStyle = Coisa(MinorContourInterval=2.0, MajorContourInterval=10.0)
        self.Properties = Coisa(Label=Coisa(Layer=Valor(), TextStyle=Valor()))
        self.t = Coisa(Text=Coisa(Contents=Valor("<[Surface Elevation(Um|P1|RN|AP|Sn|OF)]>"), Height=Valor(0.003), Color=Valor()),
                       Border=Coisa(Visible=Valor(), BackgroundMask=Valor()))

    def GetDisplayStylePlan(self, t):
        return self.vistas.setdefault(t, Coisa(Visible=True))

    GetDisplayStyleModel = GetDisplayStylePlan

    def GetComponents(self, t):
        return [self.t]


class Line(Coisa):
    pass


class Polyline(Coisa):
    def __init__(self):
        self.ps, self.Closed = [], False

    def AddVertexAt(self, i, p, *a):
        self.ps.insert(i, (p.X, p.Y))

    def todos(self):
        return self.ps + ([self.ps[0]] if self.Closed else [])

    StartParam = 0.0

    @property
    def EndParam(self):
        return float(len(self.todos()) - 1)

    def GetPointAtParameter(self, k):
        t = self.todos()
        i = min(int(k), len(t) - 2)
        f = k - i
        return P2(t[i][0] + f * (t[i + 1][0] - t[i][0]), t[i][1] + f * (t[i + 1][1] - t[i][1]))

    def GetDistanceAtParameter(self, k):
        t = self.todos()
        return sum(math.dist(a, b) for a, b in list(zip(t, t[1:]))[:int(k)])

    def GetPointAtDist(self, d):
        t, k = self.todos(), 0
        while k < len(t) - 2 and d > math.dist(t[k], t[k + 1]):
            d -= math.dist(t[k], t[k + 1])
            k += 1
        return self.GetPointAtParameter(k + min(1.0, d / (math.dist(t[k], t[k + 1]) or 1.0)))

    @property
    def GeometricExtents(self):
        return Coisa(MinPoint=P2(min(p[0] for p in self.ps), min(p[1] for p in self.ps)), MaxPoint=P2(max(p[0] for p in self.ps), max(p[1] for p in self.ps)))


class MText(Coisa):
    def SetDatabaseDefaults(self, d):
        pass

    @property
    def GeometricExtents(self):
        w = max(len(l) for l in self.Contents.split("\\P")) * self.TextHeight * 0.6 / 2
        return Coisa(MinPoint=P2(self.Location.X - w, self.Location.Y - self.TextHeight), MaxPoint=P2(self.Location.X + w, self.Location.Y + self.TextHeight))


class DBText(MText):
    pass


class Hatch(Coisa):
    def SetHatchPattern(self, t, n):
        self.padrao = n

    def AppendLoop(self, t, v, b):
        self.ps = [(p.X, p.Y) for p in v]
        assert len(v) == len(b) and self.ps[0] == self.ps[-1]

    def EvaluateHatch(self, b):
        pass


class AlignedDimension(Coisa):
    def __init__(self, a, b, c, t, e):
        self.a, self.b, self.TextPosition = (a.X, a.Y), (b.X, b.Y), c

    @property
    def GeometricExtents(self):
        return Coisa(MinPoint=self.TextPosition, MaxPoint=self.TextPosition)


class TinSurface(Coisa):
    def AddVertices(self, pts):
        self.p = np.array([(q.X, q.Y, q.Z) for q in pts])

    def Rebuild(self):
        self.t = Delaunay(self.p[:, :2])

    def FindElevationAtXY(self, x, y):
        i = int(self.t.find_simplex((x, y), tol=1e-9))
        if i < 0:
            raise ValueError("fora da superfície")
        a, b, c = self.p[self.t.simplices[i]]
        m = np.linalg.solve([[a[0], b[0], c[0]], [a[1], b[1], c[1]], [1, 1, 1]], [x, y, 1])
        return float(m @ [a[2], b[2], c[2]])

    def GetGeneralProperties(self):
        return Coisa(NumberOfPoints=len(self.p), MinimumElevation=float(self.p[:, 2].min()), MaximumElevation=float(self.p[:, 2].max()))

    @property
    def GeometricExtents(self):
        return Coisa(MinPoint=P2(*self.p[:, :2].min(0)), MaxPoint=P2(*self.p[:, :2].max(0)))

    def arestas(self):
        return {tuple(sorted((int(s[i]), int(s[j])))) for s in self.t.simplices for i, j in ((0, 1), (1, 2), (0, 2))}

    def SampleElevations(self, a, b):
        r = [(0.0, a), (1.0, b)]
        d = np.array([b.X - a.X, b.Y - a.Y])
        for i, j in self.arestas():
            p, q = self.p[i], self.p[j]
            e = q[:2] - p[:2]
            det = d[0] * -e[1] + e[0] * d[1]
            if abs(det) < 1e-12:
                continue
            w = p[:2] - [a.X, a.Y]
            u, v = (w[0] * -e[1] + e[0] * w[1]) / det, (d[0] * w[1] - d[1] * w[0]) / det
            if -1e-9 <= u <= 1 + 1e-9 and -1e-9 <= v <= 1 + 1e-9:
                r.append((u, P2(a.X + u * d[0], a.Y + u * d[1])))
        return [p for _, p in sorted(r, key=lambda k: k[0])]

    def ExtractContoursAt(self, z):
        z, liga = z + 1e-7, {}
        for s in self.t.simplices:
            c = []
            for i, j in ((0, 1), (1, 2), (0, 2)):
                k = tuple(sorted((int(s[i]), int(s[j]))))
                if (self.p[k[0]][2] < z) != (self.p[k[1]][2] < z):
                    c.append(k)
            if len(c) == 2:
                liga.setdefault(c[0], []).append(c[1])
                liga.setdefault(c[1], []).append(c[0])

        def no(k):
            p, q = self.p[k[0]], self.p[k[1]]
            f = (z - p[2]) / (q[2] - p[2])
            return P2(*(p[:2] + f * (q[:2] - p[:2])))
        r, vistos = [], set()
        for k in sorted(liga, key=lambda k: len(liga[k])):
            if k in vistos:
                continue
            c, pl = k, Polyline()
            while c is not None:
                vistos.add(c)
                pl.AddVertexAt(len(pl.ps), no(c))
                fim, c = c, next((x for x in liga[c] if x not in vistos), None)
            pl.Closed = k in liga[fim] and len(pl.ps) > 2
            r.append(pl)
        return r

    def ExtractBorder(self, t):
        pl = Polyline()
        liga = {}
        for i, j in self.t.convex_hull:
            liga.setdefault(int(i), []).append(int(j))
            liga.setdefault(int(j), []).append(int(i))
        a = c = next(iter(liga))
        antes = None
        while True:
            pl.AddVertexAt(len(pl.ps), P2(*self.p[c][:2]))
            c, antes = next(x for x in liga[c] if x != antes), c
            if c == a:
                break
        pl.Closed = True
        return [pl]


class TinVolumeSurface(Coisa):
    def GetVolumeProperties(self):
        c = a = 0.0
        x0, y0 = self.b.p[:, :2].min(0)
        x1, y1 = self.b.p[:, :2].max(0)
        n = 200
        dx, dy = (x1 - x0) / n, (y1 - y0) / n
        for i in range(n):
            for j in range(n):
                x, y = x0 + (i + .5) * dx, y0 + (j + .5) * dy
                try:
                    h = self.a.FindElevationAtXY(x, y) - self.b.FindElevationAtXY(x, y)
                except ValueError:
                    continue
                c, a = c + max(h, 0) * dx * dy, a + max(-h, 0) * dx * dy
        return Coisa(UnadjustedCutVolume=c, UnadjustedFillVolume=a, UnadjustedNetVolume=a - c)


class SurfaceContourLabelGroup(Coisa):
    def Explode(self, c):
        x, y = np.mean([(p.X, p.Y) for p in self.v], 0)
        m = DBText(TextString=f"{round(self.s.FindElevationAtXY(x, y), 2):.2f}".replace(".", "," if "|AC|" in self.e.t.Text.Contents.Value else "."),
                   Height=self.e.t.Text.Height.Value * ESCALA[0].DrawingUnits * 1000 / 1.0)
        if RUIM:
            m.TextString = "?"
        c.Add(m)


ESCALA, superficies, modelo, RUIM = [None], Lista(), Lista(), "--ruim" in sys.argv


def cria_tin(d, n):
    s = TinSurface(Name=n)
    superficies.append(s)
    modelo.append(s)
    return s


def cria_vol(n, b, c):
    s = TinVolumeSurface(Name=n, a=b, b=c)
    superficies.append(s)
    modelo.append(s)
    return s


def cria_rotulo(s, v, *e):
    o = SurfaceContourLabelGroup(s=s, v=v, e=e[0])
    modelo.append(o)
    return o


class Modelo(Coisa):
    IsLayout, Name = True, "*Model_Space"

    def __iter__(self):
        return iter([o for o in list(modelo) if not getattr(o, "apagado", False)])

    def AppendEntity(self, o):
        modelo.append(o)


class Ordem(Coisa):
    def move(self, c, topo):
        assert len(c), "coleção vazia"
        resto = [o for o in modelo if not any(o is x for x in c)]
        modelo[:] = resto + list(c) if topo else list(c) + resto

    def MoveToBottom(self, c):
        self.move(c, False)

    def MoveToTop(self, c):
        self.move(c, True)


ms, camadas, cotas, fontes = Modelo(), Tabela(), Tabela(), Tabela()
ms.DrawOrderTableId = Ordem()
fontes.Add(Estilo("ARIAL"))
quadro = [DBText(TextString=t, Location=P2(1000 + i, 1000), Contents=t, TextHeight=1.0, Layer="TEXTO") for i, t in enumerate(("@CORTE@", "@ATERRO@", "@SALDO@", "@AREA@", "@COTA@"))]
folha = Coisa(IsLayout=True)
folha.__class__ = type("Folha", (Coisa,), {"__iter__": lambda s: iter(quadro)})
blocos = [ms, folha]
db = Coisa(LayerTableId=camadas, DimStyleTableId=cotas, TextStyleTableId=fontes, Textstyle=None, BlockTableId=blocos)
db.TransactionManager = Coisa(StartTransaction=lambda: Coisa(GetObject=lambda i, m: i, AddNewlyCreatedDBObject=lambda o, b: None, Commit=lambda: None))
contextos = type("Contextos", (Lista,), {"HasContext": lambda s, n: any(x.Name == n for x in s), "AddContext": Lista.append})()
db.ObjectContextManager = Coisa(GetContextCollection=lambda n: contextos)
type(db).Cannoscale = property(lambda s: ESCALA[0], lambda s, v: ESCALA.__setitem__(0, v))
cdoc = Coisa(GetSurfaceIds=lambda: superficies, Styles=Coisa(SurfaceStyles=Tabela(), LabelStyles=Coisa(SurfaceLabelStyles=Coisa(ContourLabelStyles=Tabela()))))


def modulo(n, **k):
    m = types.ModuleType(n)
    m.__dict__.update(k)
    sys.modules[n] = m
    pai, _, f = n.rpartition(".")
    if pai:
        if pai not in sys.modules:
            modulo(pai)
        setattr(sys.modules[pai], f, m)
    return m


Tr = types.SimpleNamespace
modulo("clr", AddReference=lambda n: None)
modulo("System", Int64=int)
modulo("System.Reflection", BindingFlags=Tr(Public=1, Instance=2, DeclaredOnly=4))
modulo("Autodesk.AutoCAD.ApplicationServices", Application=Tr(DocumentManager=Tr(MdiActiveDocument=Tr(Database=db, LockDocument=lambda: Coisa()))))
modulo("Autodesk.AutoCAD.DatabaseServices", OpenMode=Enum(), LineWeight=Enum(), LayerTableRecord=Coisa, DimStyleTableRecord=Coisa, Polyline=Polyline, Hatch=Hatch, MText=MText,
       HatchPatternType=Enum(), HatchLoopTypes=Enum(), AttachmentPoint=Enum(), AlignedDimension=AlignedDimension, DBObjectCollection=Lista, ObjectIdCollection=Lista,
       AnnotationScale=Coisa, SymbolUtilityServices=Tr(GetBlockModelSpaceId=lambda d: ms), Handle=int)
modulo("Autodesk.AutoCAD.Geometry", Point2d=P2, Point3d=P2, Point2dCollection=Lista, Point3dCollection=Lista, DoubleCollection=Lista)
modulo("Autodesk.AutoCAD.Colors", Color=Tr(FromRgb=lambda *a: a, FromColorIndex=lambda m, i: i), ColorMethod=Enum())
modulo("Autodesk.Civil", SurfaceExtractionSettingsType=Enum())
modulo("Autodesk.Civil.ApplicationServices", CivilApplication=Tr(ActiveDocument=cdoc))
modulo("Autodesk.Civil.DatabaseServices", TinSurface=Tr(Create=cria_tin), TinVolumeSurface=Tr(Create=cria_vol), SurfaceContourLabelGroup=Tr(Create=cria_rotulo))
modulo("Autodesk.Civil.DatabaseServices.Styles", SurfaceDisplayStyleType=Enum(), LabelStyleComponentType=Enum())

dyn = sys.argv[1]
exec(compile(json.load(open(dyn, encoding="utf-8"))["Nodes"][0]["Code"], dyn, "exec"), {"__name__": "no"})
r = []
for o in ms:
    d = {"tipo": type(o).__name__, "camada": getattr(o, "Layer", "")}
    if hasattr(o, "ps"):
        d["ps"] = o.ps
        d["fechada"] = bool(getattr(o, "Closed", True))
    if isinstance(o, MText):
        d.update(texto=o.Contents, x=o.Location.X, y=o.Location.Y, altura=o.TextHeight, giro=math.degrees(o.Rotation))
    if isinstance(o, AlignedDimension):
        d.update(a=o.a, b=o.b, x=o.TextPosition.X, y=o.TextPosition.Y)
    if isinstance(o, SurfaceContourLabelGroup):
        d["ps"] = [(p.X, p.Y) for p in o.v]
    r.append(d)
json.dump({"entidades": r, "quadro": [q.TextString for q in quadro], "estilos": {str(getattr(s, "Name", "")): getattr(getattr(s, "StyleId", None), "Name", None) for s in superficies}},
          open(dyn[:-4] + ".json", "w", encoding="utf-8"), ensure_ascii=False)
