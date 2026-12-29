// pecas.csx — peças gerais de prancha, carregadas depois da arquitetura.csx: piso em anel, etiqueta por tipo, linhas de nível curtas,
// preenchimento do que é cortado e a arrumação de etiquetas e números de cota (folga, sem sobrepor). Modelo em cm, papel em mm.

// ---------------------------------------------------------------- piso em anel
/// piso com furo: contorno de fora e contorno de dentro (cm). Só troca se um dos contornos mudou. desloc = face de cima acima (+) ou abaixo (−) do nível
Floor UpAnel(string k, double[] fora, double[] dentro, double espCm, Level nv, double deslocCm = 0, string tipo = null)
{
    var t = tipo != null ? Tipo<FloorType>(tipo) : TipoPiso(espCm);
    List<XYZ> Pts(double[] a) { var o = new List<XYZ>(); for (int i = 0; i + 1 < a.Length; i += 2) o.Add(PN(a[i], a[i + 1], nv)); return o; }
    CurveLoop Laco(List<XYZ> p) { var cs = new List<Curve>(); for (int i = 0; i < p.Count; i++) cs.Add(Line.CreateBound(p[i], p[(i + 1) % p.Count])); return CurveLoop.Create(cs); }
    var a1 = Pts(fora); var a2 = Pts(dentro); var todos = a1.Concat(a2).ToList(); var f = K(k) as Floor; bool havia = f != null, igual = false, m = false;
    if (havia)
    {
        var at = new List<XYZ>(); if (doc.GetElement(f.SketchId) is Sketch sk) foreach (CurveArray ca in sk.Profile) foreach (Curve c in ca) at.Add(c.GetEndPoint(0));
        igual = f.LevelId == nv.Id && at.Count == todos.Count && todos.All(p => at.Any(q => _perto(q.X, p.X) && _perto(q.Y, p.Y)));
        if (!igual) { doc.Delete(f.Id); _idx.Remove(k); }
    }
    if (!igual) f = SK(Floor.Create(doc, new List<CurveLoop> { Laco(a1), Laco(a2) }, t.Id, nv.Id), k);
    else if (f.GetTypeId() != t.Id) { f.ChangeTypeId(t.Id); m = true; }
    m |= _poe(f, BuiltInParameter.FLOOR_HEIGHTABOVELEVEL_PARAM, Ft(deslocCm)); _poe(f, BuiltInParameter.FLOOR_PARAM_IS_STRUCTURAL, 0);
    if (havia && !igual) _log.Add("trocou " + k); else _reg(!havia, m, k); return f;
}

// ---------------------------------------------------------------- etiqueta por marca e por tipo
/// marca de TIPO do símbolo, sem repetir: tira a mesma marca dos tipos que ninguém usa; se outro tipo em uso a tem, avisa em nota
bool MarcaTipo(FamilySymbol s, string marca)
{
    var c = (BuiltInCategory)s.Category.Id.Value; var usados = new HashSet<ElementId>(Cat(c).OfType<FamilyInstance>().Select(x => x.Symbol.Id));
    foreach (var o in Col().OfCategory(c).OfClass(typeof(FamilySymbol)).Cast<FamilySymbol>().Where(x => x.Id != s.Id && x.get_Parameter(BuiltInParameter.ALL_MODEL_TYPE_MARK)?.AsString() == marca))
        if (usados.Contains(o.Id)) Nota("a marca de tipo " + marca + " está em dois tipos em uso: " + s.Name + " e " + o.Name); else _poe(o, BuiltInParameter.ALL_MODEL_TYPE_MARK, "");
    return _poe(s, BuiltInParameter.ALL_MODEL_TYPE_MARK, marca);
}
/// SEM transação aberta. O template tem etiqueta de porta que mostra a marca da peça e de janela que mostra a do tipo: faz a que falta de cada uma,
/// trocando a categoria da outra. Uma vez por modelo; devolve quantas fez
int PreparaEtiquetas()
{
    int n = 0;
    foreach (var (de, para, nome) in new[] { (BuiltInCategory.OST_DoorTags, BuiltInCategory.OST_WindowTags, "Etiqueta de janela - marca"), (BuiltInCategory.OST_WindowTags, BuiltInCategory.OST_DoorTags, "Etiqueta de porta - marca de tipo") })
    {
        if (All<Family>().Any(f => f.Name == nome)) continue;
        var fam = Col().OfCategory(de).OfClass(typeof(FamilySymbol)).Cast<FamilySymbol>().Select(s => s.Family).FirstOrDefault(f => !f.Name.StartsWith("Etiqueta de ") && f.IsEditable); if (fam == null) continue;
        var fd = doc.EditFamily(fam); var pasta = Path.Combine(Path.GetTempPath(), "revit_live", Guid.NewGuid().ToString("N")); Directory.CreateDirectory(pasta); var rfa = Path.Combine(pasta, nome + ".rfa");
        try { using (var t = new Transaction(fd, "categoria")) { t.Start(); fd.OwnerFamily.FamilyCategory = fd.Settings.Categories.get_Item(para); t.Commit(); } fd.SaveAs(rfa); } finally { fd.Close(false); }
        using (var t = new Transaction(doc, "Claude: " + nome)) { t.Start(); if (doc.LoadFamily(rfa)) n++; t.Commit(); }
        try { Directory.Delete(pasta, true); } catch { }
    }
    return n;
}

// ---------------------------------------------------------------- linhas de nível curtas
/// alcance do modelo na horizontal da vista (pés, a partir da origem dela)
(double a, double b) _alcance(View v)
{
    double a = 1e9, b = -1e9; var o = v.Origin; var r = v.RightDirection;
    foreach (var e in _corpo()) { var q = e.get_BoundingBox(null); if (q == null) continue; foreach (var x in new[] { q.Min.X, q.Max.X }) foreach (var y in new[] { q.Min.Y, q.Max.Y }) { var d = (new XYZ(x, y, 0) - new XYZ(o.X, o.Y, 0)).DotProduct(r); a = Math.Min(a, d); b = Math.Max(b, d); } }
    return (a, b);
}
/// guarda = true: não mexe na linha que já é curta (até 60 mm além do desenho), para não desfazer um ajuste pedido
/// num corte ou fachada, as linhas de nível só passam do desenho os mm de papel pedidos de cada lado; a cabeça (nome e cota) fica à direita
int LinhasNivel(View v, double esqMm = 4, double dirMm = 24, bool guarda = false)
{
    doc.Regenerate(); var (a, b) = _alcance(v); if (a > b) return 0; double e = v.Scale / 304.8; var o = v.Origin; var r = v.RightDirection; int n = 0;
    foreach (var nv in new FilteredElementCollector(doc, v.Id).OfClass(typeof(Level)).Cast<Level>().ToList())
    {
        var c = nv.GetCurvesInView(DatumExtentType.ViewSpecific, v).Concat(nv.GetCurvesInView(DatumExtentType.Model, v)).FirstOrDefault(); if (c == null) continue;
        var p = c.GetEndPoint(0); var q = c.GetEndPoint(1); double dp = (p - o).DotProduct(r), dq = (q - o).DotProduct(r); bool direto = dp < dq;
        if (guarda && nv.GetDatumExtentTypeInView(DatumEnds.End0, v) == DatumExtentType.ViewSpecific && Math.Min(dp, dq) <= a + 1e-3 && Math.Max(dp, dq) >= b - 1e-3 && a - Math.Min(dp, dq) < 60 * e && Math.Max(dp, dq) - b < 60 * e) continue;
        double x0 = a - esqMm * e, x1 = b + dirMm * e; double np = direto ? x0 : x1, nq = direto ? x1 : x0;
        var (cab, pe) = direto ? (DatumEnds.End1, DatumEnds.End0) : (DatumEnds.End0, DatumEnds.End1); bool m = false;
        if (!_perto(np, dp, 1e-3) || !_perto(nq, dq, 1e-3)) { nv.SetCurveInView(DatumExtentType.ViewSpecific, v, Line.CreateBound(p + r * (np - dp), q + r * (nq - dq))); m = true; }
        if (!nv.IsBubbleVisibleInView(cab, v)) { nv.ShowBubbleInView(cab, v); m = true; }
        if (nv.IsBubbleVisibleInView(pe, v)) { nv.HideBubbleInView(pe, v); m = true; }
        if (m) n++;
    }
    if (n > 0) _log.Add("ajustou linhas de nível " + v.Name); return n;
}

// ---------------------------------------------------------------- preenchimento do que é cortado
/// paredes, pisos, lajes, telhados e estrutura cortados na vista com preenchimento: cinza 0 (preto) a 255 (branco); padrao = regex de um padrão de hachura do modelo (null = sólido)
void PreencheCorte(View v, int cinza = 200, string padrao = null, int linha = 5)
{
    var fs = All<FillPatternElement>().Where(f => f.GetFillPattern().Target == FillPatternTarget.Drafting).ToList(); var r = padrao == null ? null : new Regex(padrao, RegexOptions.IgnoreCase);
    var f0 = padrao == null ? fs.FirstOrDefault(f => f.GetFillPattern().IsSolidFill) : fs.FirstOrDefault(f => r.IsMatch(f.Name));
    if (f0 == null) throw new Exception("padrão de hachura não encontrado: " + (padrao ?? "sólido") + "; há: " + string.Join(", ", fs.Select(f => f.Name).Take(25)));
    var cor = new Color((byte)cinza, (byte)cinza, (byte)cinza); bool m = false;
    foreach (var c in new[] { BuiltInCategory.OST_Walls, BuiltInCategory.OST_Floors, BuiltInCategory.OST_Roofs, BuiltInCategory.OST_StructuralColumns, BuiltInCategory.OST_StructuralFraming, BuiltInCategory.OST_StructuralFoundation, BuiltInCategory.OST_Columns })
    {
        var id = new ElementId(c); var o = v.GetCategoryOverrides(id); var k = o.CutForegroundPatternColor;
        if (o.CutForegroundPatternId == f0.Id && k.IsValid && k.Red == cinza && o.CutLineWeight == linha) continue;
        v.SetCategoryOverrides(id, o.SetCutForegroundPatternId(f0.Id).SetCutForegroundPatternColor(cor).SetCutForegroundPatternVisible(true).SetCutLineWeight(linha)); m = true;
    }
    _log.Add((m ? "ajustou" : "manteve") + " preenchimento de corte " + v.Name);
}

// ---------------------------------------------------------------- arrumação: folga entre etiquetas, números de cota e desenho (mm de papel, no plano da vista)
class _Ret { public double x0, y0, x1, y1, peso; public ElementId id; public int seg = -1; public string que; public bool fino;
    public _Ret Vai(double dx, double dy) => new _Ret { x0 = x0 + dx, y0 = y0 + dy, x1 = x1 + dx, y1 = y1 + dy, peso = peso, id = id, seg = seg, que = que, fino = fino }; }
(double x, double y) _pap(View v, XYZ p) { var d = p - v.Origin; double e = 304.8 / v.Scale; return (d.DotProduct(v.RightDirection) * e, d.DotProduct(v.UpDirection) * e); }
_Ret _retCaixa(View v, BoundingBoxXYZ b, double peso, ElementId id, string que)
{
    var r = new _Ret { x0 = 1e9, y0 = 1e9, x1 = -1e9, y1 = -1e9, peso = peso, id = id, que = que };
    foreach (var x in new[] { b.Min.X, b.Max.X }) foreach (var y in new[] { b.Min.Y, b.Max.Y }) foreach (var z in new[] { b.Min.Z, b.Max.Z })
    { var q = _pap(v, b.Transform.OfPoint(new XYZ(x, y, z))); r.x0 = Math.Min(r.x0, q.x); r.x1 = Math.Max(r.x1, q.x); r.y0 = Math.Min(r.y0, q.y); r.y1 = Math.Max(r.y1, q.y); }
    return r;
}
_Ret _retLinha(double ax, double ay, double bx, double by, double peso, ElementId id, string que) => new _Ret { x0 = Math.Min(ax, bx) - 0.1, x1 = Math.Max(ax, bx) + 0.1, y0 = Math.Min(ay, by) - 0.1, y1 = Math.Max(ay, by) + 0.1, peso = peso, id = id, que = que, fino = true };
// um trecho de cota: meio e tamanho em mm, direção (dx, dy), posição do texto; seg = -1 na cota de um trecho só
class _Tre { public Dimension d; public DimensionSegment s; public int i; public double ox, oy, tam, dx, dy, tx, ty, larg, alt; public string txt; }
double _largTexto(string t, double h) => t.Sum(c => c == ',' || c == '.' || c == ' ' ? 0.39 : 0.78) * h;
List<_Tre> _trechos(View v, Dimension d)
{
    var o = new List<_Tre>(); if (d is SpotDimension || !(d.Curve is Line l)) return o; double h = (d.DimensionType?.get_Parameter(BuiltInParameter.TEXT_SIZE)?.AsDouble() ?? 0.00656) * 304.8, e = 304.8 / v.Scale;
    double dx = l.Direction.DotProduct(v.RightDirection), dy = l.Direction.DotProduct(v.UpDirection);
    // sentido de leitura: da esquerda para a direita ou de baixo para cima
    if (dx < -1e-6 || (Math.Abs(dx) <= 1e-6 && dy < 0)) { dx = -dx; dy = -dy; }
    void Um(DimensionSegment s, int i, XYZ or, XYZ tp, double? val, string txt)
    { if (or == null || tp == null || val == null) return; var a = _pap(v, or); var b = _pap(v, tp); txt = txt ?? ""; o.Add(new _Tre { d = d, s = s, i = i, ox = a.x, oy = a.y, tam = val.Value * e, dx = dx, dy = dy, tx = b.x, ty = b.y, alt = h * 1.15, larg = _largTexto(txt, h), txt = txt }); }
    if (d.NumberOfSegments > 1) { int i = 0; foreach (DimensionSegment s in d.Segments) Um(s, i++, s.Origin, s.TextPosition, s.Value, s.ValueString); }
    else Um(null, -1, d.Origin, d.TextPosition, d.Value, d.ValueString);
    return o;
}
// caixa do número: o ponto de texto do Revit fica no meio da base, junto à linha; o texto cresce para o lado de cima da leitura
_Ret _retNumero(_Tre t)
{
    double nx = -t.dy, ny = t.dx, cx = t.tx + nx * t.alt * _numSobe, cy = t.ty + ny * t.alt * _numSobe; bool deitado = Math.Abs(t.dx) > Math.Abs(t.dy);
    double w = (deitado ? t.larg : t.alt) / 2, h = (deitado ? t.alt : t.larg) / 2; return new _Ret { x0 = cx - w, x1 = cx + w, y0 = cy - h, y1 = cy + h, peso = 5, id = t.d.Id, seg = t.i, que = "cota " + t.txt };
}
double _numSobe = 0.5;
/// tudo o que ocupa lugar na vista: paredes, vãos, etiquetas, textos, números, linhas de cota e de chamada, linha de corte
List<_Ret> Ocupado(View v)
{
    var o = new List<_Ret>(); bool pl = v is ViewPlan; BoundingBoxXYZ Cx(Element e) => e.get_BoundingBox(v);
    double wx0 = 1e9, wy0 = 1e9, wx1 = -1e9, wy1 = -1e9;
    foreach (var w in new FilteredElementCollector(doc, v.Id).OfClass(typeof(Wall)).Cast<Wall>())
    {
        _Ret r;
        if (pl && w.Location is LocationCurve lc && lc.Curve is Line l)
        {
            var a = _pap(v, l.GetEndPoint(0)); var b = _pap(v, l.GetEndPoint(1)); double m = w.Width / 2 * 304.8 / v.Scale; bool reta = Math.Abs(a.x - b.x) < 0.01 || Math.Abs(a.y - b.y) < 0.01; if (!reta) continue;
            bool hz = Math.Abs(a.y - b.y) < 0.01; r = new _Ret { x0 = Math.Min(a.x, b.x) - (hz ? 0 : m), x1 = Math.Max(a.x, b.x) + (hz ? 0 : m), y0 = Math.Min(a.y, b.y) - (hz ? m : 0), y1 = Math.Max(a.y, b.y) + (hz ? m : 0), peso = 3, id = w.Id, que = "parede" };
        }
        else { var b = Cx(w); if (b == null) continue; r = _retCaixa(v, b, 0, w.Id, "parede"); }
        wx0 = Math.Min(wx0, r.x0); wx1 = Math.Max(wx1, r.x1); wy0 = Math.Min(wy0, r.y0); wy1 = Math.Max(wy1, r.y1); if (r.peso > 0) o.Add(r);
    }
    foreach (var c in new[] { BuiltInCategory.OST_Doors, BuiltInCategory.OST_Windows }) foreach (var f in new FilteredElementCollector(doc, v.Id).OfCategory(c).OfClass(typeof(FamilyInstance)).Cast<FamilyInstance>())
    {
        var b = Cx(f); var arco = pl ? _giro(f) : null;
        if (arco != null) { var ps = arco.Tessellate().Concat(new[] { arco.Center }).Select(p => _pap(v, p)).ToList(); o.Add(new _Ret { x0 = ps.Min(p => p.x), x1 = ps.Max(p => p.x), y0 = ps.Min(p => p.y), y1 = ps.Max(p => p.y), peso = 2, id = f.Id, que = "vão" }); }
        else if (b != null)
        {
            // a caixa da janela em planta traz partes que não se desenham (até 50 cm para fora): fica só o que está na parede
            var r = _retCaixa(v, b, 2, f.Id, "vão"); var h = pl && f.Host != null ? o.FirstOrDefault(q => q.id == f.Host.Id) : null;
            if (h != null) { r.x0 = Math.Max(r.x0, h.x0); r.x1 = Math.Min(r.x1, h.x1); r.y0 = Math.Max(r.y0, h.y0); r.y1 = Math.Min(r.y1, h.y1); }
            o.Add(r);
        }
    }
    foreach (var e in new FilteredElementCollector(doc, v.Id).WhereElementIsNotElementType().Where(x => x is IndependentTag || x is SpatialElementTag || x is TextNote || x is SpotDimension)) { var b = Cx(e); if (b != null) o.Add(_retCaixa(v, b, 5, e.Id, e is TextNote ? "texto" : e is SpotDimension ? "cota de nível" : "etiqueta")); }
    foreach (var d in new FilteredElementCollector(doc, v.Id).OfClass(typeof(Dimension)).Cast<Dimension>()) foreach (var t in _trechos(v, d))
    {
        o.Add(_retNumero(t)); double mx = t.dx * t.tam / 2, my = t.dy * t.tam / 2; var ln = _retLinha(t.ox - mx, t.oy - my, t.ox + mx, t.oy + my, 3, d.Id, "linha de cota"); ln.seg = t.i; o.Add(ln);
        // linhas de chamada: da parede até 2 mm além da linha de cota
        bool hz = Math.Abs(t.dx) > Math.Abs(t.dy);
        foreach (int s in new[] { -1, 1 })
        {
            double x = t.ox + s * mx, y = t.oy + s * my, x2 = x, y2 = y;
            if (hz) { if (y < wy0) { y2 = wy0; y -= 2; } else if (y > wy1) { y2 = wy1; y += 2; } else { y -= 1.5; y2 += 1.5; } } else { if (x < wx0) { x2 = wx0; x -= 2; } else if (x > wx1) { x2 = wx1; x += 2; } else { x -= 1.5; x2 += 1.5; } }
            o.Add(_retLinha(x, y, x2, y2, 2, d.Id, "linha de chamada"));
        }
    }
    // beira de piso (calçada, soleira): linha que etiqueta não deve cruzar
    if (v is ViewPlan vp && vp.GenLevel != null) foreach (var f in new FilteredElementCollector(doc, v.Id).OfClass(typeof(Floor)).Cast<Floor>().Where(x => x.LevelId == vp.GenLevel.Id))
        if (doc.GetElement(f.SketchId) is Sketch sk) foreach (CurveArray ca in sk.Profile) foreach (Curve c in ca) if (c is Line)
        { var a = _pap(v, c.GetEndPoint(0)); var b = _pap(v, c.GetEndPoint(1)); if (Math.Abs(a.x - b.x) < 0.01 || Math.Abs(a.y - b.y) < 0.01) o.Add(_retLinha(a.x, a.y, b.x, b.y, 1, f.Id, "beira de piso")); }
    if (pl) foreach (var s in Col().OfClass(typeof(ViewSection)).Cast<ViewSection>().Where(x => !x.IsTemplate && x.ViewType == ViewType.Section && !x.IsHidden(v)))
    { var c = s.CropBox; var a = _pap(v, c.Transform.OfPoint(new XYZ(c.Min.X, 0, 0))); var b = _pap(v, c.Transform.OfPoint(new XYZ(c.Max.X, 0, 0))); if (Math.Abs(a.x - b.x) < 0.01 || Math.Abs(a.y - b.y) < 0.01) o.Add(_retLinha(a.x, a.y, b.x, b.y, 2, s.Id, "linha de corte")); }
    return o;
}
// quanto a caixa r invade o que está em volta (0 = livre), com a folga em mm
double _choque(_Ret r, List<_Ret> oc, double folga, Func<_Ret, bool> fora)
{
    double c = 0; foreach (var b in oc) { if (fora(b)) continue; double f = b.fino ? folga / 2 : folga; double ox = Math.Min(r.x1, b.x1) - Math.Max(r.x0, b.x0) + f, oy = Math.Min(r.y1, b.y1) - Math.Max(r.y0, b.y0) + f; if (ox > 1e-6 && oy > 1e-6) c += b.peso * (1 + Math.Min(ox, oy)); }
    return c;
}
XYZ _anda(View v, XYZ p, double dx, double dy) => p + v.RightDirection * (dx * v.Scale / 304.8) + v.UpDirection * (dy * v.Scale / 304.8);
HashSet<ElementId> _pendentes = new HashSet<ElementId>();
/// marca a vista para ser arrumada no fecho do roteiro
void AArrumar(View v) => _pendentes.Add(v.Id);
void ArrumaPendentes() { var l = _pendentes.ToList(); _pendentes.Clear(); foreach (var id in l) if (doc.GetElement(id) is View v) Arruma(v); }
/// afasta etiquetas e números de cota do que encostam: só mexe no que está em choque e só se achar lugar melhor. Número que não cabe entre as linhas de
/// chamada sai com guia. Devolve quantos moveu; o que continuar em choque vira nota
int Arruma(View v, double folga = 0.8)
{
    doc.Regenerate(); var oc = Ocupado(v); int n = 0;
    void Troca(_Ret velho, _Ret novo) { oc.Remove(velho); oc.Add(novo); }
    // 1. números de cota: os curtos primeiro
    foreach (var t in new FilteredElementCollector(doc, v.Id).OfClass(typeof(Dimension)).Cast<Dimension>().SelectMany(d => _trechos(v, d)).OrderBy(t => t.tam).ToList())
    {
        var r = oc.FirstOrDefault(q => q.id == t.d.Id && q.seg == t.i && q.que.StartsWith("cota ")); if (r == null) continue;
        bool Meu(_Ret q) => object.ReferenceEquals(q, r) || (q.id == t.d.Id && q.seg == t.i && q.que == "linha de cota"); double atual = _choque(r, oc, folga, Meu); if (atual <= 0) continue;
        bool curto = t.tam < t.larg + 1.2; double nx = -t.dy, ny = t.dx; double melhor = atual, bx = 0, by = 0;
        // volta à posição de origem (no meio do trecho) antes de procurar
        double zero = (t.ox - t.tx) * t.dx + (t.oy - t.ty) * t.dy; var cand = new List<(double a, double u)>();
        if (!curto) for (double a = 0; a <= (t.tam - t.larg) / 2 - 0.6; a += 1) { cand.Add((a, 0)); cand.Add((-a, 0)); }
        else
        {
            double fora = t.tam / 2 + t.larg / 2 + 0.9;
            foreach (double u in new[] { 0, t.alt * 1.5, -(t.alt + 1.6), t.alt * 1.5 + 1, -(t.alt + 2.6), t.alt * 1.5 + 2.5, -(t.alt + 4) }) foreach (double a in new[] { 0, fora, -fora, fora + 1.5, -fora - 1.5, fora + 4, -fora - 4 }) if (u != 0 || a != 0) cand.Add((a, u));
        }
        foreach (var (a, u) in cand)
        {
            double x = t.dx * (zero + a) + nx * u, y = t.dy * (zero + a) + ny * u; double c = _choque(r.Vai(x, y), oc, folga, Meu) * 10 + (Math.Abs(a) + Math.Abs(u) * 1.2) * 0.05;
            if (c < melhor * (melhor == atual ? 10 : 1) - 0.01) { melhor = c; bx = x; by = y; }
        }
        if (melhor == atual || (Math.Abs(bx) < 0.05 && Math.Abs(by) < 0.05)) continue;
        try { if (curto && !t.d.HasLeader) t.d.HasLeader = true; } catch { }
        try { if (t.s != null) t.s.TextPosition = _anda(v, t.s.TextPosition, bx, by); else t.d.TextPosition = _anda(v, t.d.TextPosition, bx, by); } catch (Exception ex) { Nota("cota " + t.txt + ": o Revit não deixou mover o número (" + ex.Message + ")"); continue; }
        Troca(r, r.Vai(bx, by)); n++;
    }
    // 2. etiquetas de porta e janela: em volta do vão; de ambiente: dentro dele
    foreach (var tg in new FilteredElementCollector(doc, v.Id).WhereElementIsNotElementType().Where(x => x is IndependentTag || x is RoomTag).ToList())
    {
        var r = oc.FirstOrDefault(q => q.id == tg.Id); if (r == null) continue; bool Meu(_Ret q) => object.ReferenceEquals(q, r); double cx = (r.x0 + r.x1) / 2, cy = (r.y0 + r.y1) / 2, mw = (r.x1 - r.x0) / 2, mh = (r.y1 - r.y0) / 2;
        double atual = _choque(r, oc, folga, Meu), melhor = atual * 10, bx = 0, by = 0; if (atual <= 0) continue;
        void Tenta2(double x, double y, double custo) { var q = r.Vai(x - cx, y - cy); double c = _choque(q, oc, folga, Meu) * 10 + custo; if (c < melhor - 0.01) { melhor = c; bx = x - cx; by = y - cy; } }
        if (tg is IndependentTag it)
        {
            var fi = it.GetTaggedLocalElementIds().Select(i => doc.GetElement(i)).OfType<FamilyInstance>().FirstOrDefault(); if (!(fi?.Host is Wall w)) continue;
            var p = _pap(v, ((LocationPoint)fi.Location).Point); double ex = w.Orientation.DotProduct(v.RightDirection), ey = w.Orientation.DotProduct(v.UpDirection), m = w.Width / 2 * 304.8 / v.Scale; double meia = Math.Abs(ex) > 0.5 ? mw : mh; double lado0 = (cx - p.x) * ex + (cy - p.y) * ey >= 0 ? 1 : -1;
            for (double d = 1.2; d <= 26; d += 1) foreach (int s in new[] { 1, -1 }) foreach (double a in new[] { 0, 2, -2, 4, -4, 7, -7, 10, -10, 14, -14 })
            { double k = s * lado0 * (m + d + meia); Tenta2(p.x + ex * k - ey * a, p.y + ey * k + ex * a, d * 0.15 + Math.Abs(a) * 0.12 + (s < 0 ? 0.4 : 0)); }
        }
        else if (tg is RoomTag rt && rt.Room != null)
        {
            var b = _retCaixa(v, rt.Room.get_BoundingBox(null), 0, null, ""); double fx = b.x1 - b.x0 > 2 * mw + 2 ? 1 : 0, fy = b.y1 - b.y0 > 2 * mh + 2 ? 1 : 0; double z = v is ViewPlan vp && vp.GenLevel != null ? vp.GenLevel.Elevation + 1 : 1;
            for (double x = b.x0 + mw + 1; x <= b.x1 - mw - 1; x += 1) for (double y = b.y0 + mh + 1; y <= b.y1 - mh - 1; y += 1)
            { var c3 = _anda(v, v.Origin, x, y); if (rt.Room.IsPointInRoom(new XYZ(c3.X, c3.Y, z))) Tenta2(x, y, (Math.Abs(x - cx) + Math.Abs(y - cy)) * 0.1); }
        }
        if (Math.Abs(bx) < 0.05 && Math.Abs(by) < 0.05) { Nota("sem lugar livre para a etiqueta " + (tg is IndependentTag q1 ? q1.TagText : ((RoomTag)tg).TagText) + " em " + v.Name); continue; }
        if (tg is IndependentTag i2) i2.TagHeadPosition = _anda(v, i2.TagHeadPosition, bx, by); else { var r2 = (RoomTag)tg; r2.TagHeadPosition = _anda(v, r2.TagHeadPosition, bx, by); }
        var fim = r.Vai(bx, by); Troca(r, fim); n++;
        if (_choque(fim, oc, 0, q => object.ReferenceEquals(q, fim)) > 0) Nota("etiqueta " + (tg is IndependentTag q2 ? q2.TagText : ((RoomTag)tg).Room.Name) + " em " + v.Name + ": sem lugar livre, ficou no de menor choque (veja Choques)");
    }
    if (n > 0) { doc.Regenerate(); _log.Add("arrumou " + v.Name + " (" + n + ")"); } return n;
}
/// o que ainda se encosta na vista, em texto: "etiqueta P1 x linha de cota"; vazio = tudo com folga
List<string> Choques(View v, double folga = 0.2)
{
    if (doc.IsModifiable) doc.Regenerate(); var oc = Ocupado(v); var r = new List<string>(); string Nome(_Ret q) { var e = doc.GetElement(q.id); return q.que + (e is IndependentTag t ? " " + t.TagText : e is RoomTag rt ? " " + rt.Room?.Name : e is TextNote n ? " " + n.Text.Trim() : ""); }
    foreach (var a in oc.Where(q => q.que.StartsWith("cota") || q.que == "etiqueta" || q.que == "texto")) foreach (var b in oc)
    {
        if (object.ReferenceEquals(a, b) || (a.id == b.id && a.seg == b.seg && b.que == "linha de cota") || (b.id == a.id && a.que == "cota de nível")) continue; if (!b.fino && b.peso == 5 && oc.IndexOf(b) < oc.IndexOf(a)) continue;
        if (_choque(a, new List<_Ret> { b }, folga, q => false) > 0) r.Add(Nome(a) + " x " + Nome(b));
    }
    return r.Distinct().ToList();
}
