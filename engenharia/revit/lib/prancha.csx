// prancha.csx — o que a especificação e a conferência usam, carregado depois da pecas.csx: tamanho real do desenho de cada vista, folha que se dispõe
// sozinha (formato, posição e título), cota de corte no lugar livre e a conferência automática da prancha. Modelo em cm, papel em mm.

// ---------------------------------------------------------------- tamanho real do desenho
// medido no template: o círculo da cabeça passa 9 mm da ponta da linha; nome e cota ficam antes dela, 5 mm acima e abaixo
double _cabecaNivel = 9;
/// retângulo do que está DESENHADO na vista (mm de papel, no plano da vista), sem a sobra do recorte
_Ret Conteudo(View v)
{
    if (doc.IsModifiable) doc.Regenerate(); var rs = new List<_Ret>();
    foreach (var e in _corpo()) { var b = e.get_BoundingBox(null); if (b != null) rs.Add(_retCaixa(v, b, 0, e.Id, "corpo")); }
    if (!(v is View3D))
    {
        rs.AddRange(Ocupado(v).Where(r => r.que != "parede" && r.que != "linha de corte")); rs.AddRange(_cortesEm(v));
        if (v is ViewSection) rs.AddRange(_niveisDe(v).Select(q => q.r));
    }
    if (rs.Count == 0) { var o = v.Outline; return new _Ret { x0 = o.Min.U * 304.8, x1 = o.Max.U * 304.8, y0 = o.Min.V * 304.8, y1 = o.Max.V * 304.8 }; }
    return new _Ret { x0 = rs.Min(r => r.x0), x1 = rs.Max(r => r.x1), y0 = rs.Min(r => r.y0), y1 = rs.Max(r => r.y1) };
}
// marcas dos cortes que aparecem na vista, com a cabeça. Medido no template: a cabeça vai até 24 mm além da ponta da esquerda e o fim da linha, 11 mm além da outra
List<_Ret> _cortesEm(View v)
{
    var o = new List<_Ret>(); var cat = new ElementId(BuiltInCategory.OST_Sections); if (v is View3D || v.GetCategoryHidden(cat)) return o;
    foreach (var s in Col().OfClass(typeof(ViewSection)).Cast<ViewSection>().Where(x => !x.IsTemplate && x.ViewType == ViewType.Section && x.Id != v.Id && !x.IsHidden(v)))
    {
        var c = s.CropBox; var y = v is ViewPlan ? 0 : (c.Min.Y + c.Max.Y) / 2; (double x, double y) a, b;
        if (v is ViewPlan) { a = _pap(v, c.Transform.OfPoint(new XYZ(c.Min.X, 0, 0))); b = _pap(v, c.Transform.OfPoint(new XYZ(c.Max.X, 0, 0))); }
        else { if (Math.Abs(s.ViewDirection.DotProduct(v.ViewDirection)) > 0.01) continue; a = _pap(v, c.Transform.OfPoint(new XYZ(0, c.Max.Y, 0))); b = _pap(v, c.Transform.OfPoint(new XYZ(0, c.Min.Y, 0))); }
        double dx = b.x - a.x, dy = b.y - a.y, l = Math.Sqrt(dx * dx + dy * dy); if (l < 1) continue; dx /= l; dy /= l; double ax = a.x - dx * 24, ay = a.y - dy * 24, bx = b.x + dx * 11, by = b.y + dy * 11, g = 9;
        o.Add(new _Ret { x0 = Math.Min(ax, bx) - Math.Abs(dy) * g, x1 = Math.Max(ax, bx) + Math.Abs(dy) * g, y0 = Math.Min(ay, by) - Math.Abs(dx) * g, y1 = Math.Max(ay, by) + Math.Abs(dx) * g, id = s.Id, que = "marca de " + s.Name });
    }
    return o;
}
// linhas de nível de um corte ou fachada, com a cabeça: retângulo em mm e se a cabeça aparece
List<(Level nv, _Ret r, bool cab)> _niveisDe(View v)
{
    var o = new List<(Level, _Ret, bool)>();
    foreach (var nv in new FilteredElementCollector(doc, v.Id).OfClass(typeof(Level)).Cast<Level>())
    {
        var c = nv.GetCurvesInView(DatumExtentType.ViewSpecific, v).Concat(nv.GetCurvesInView(DatumExtentType.Model, v)).FirstOrDefault(); if (c == null) continue;
        var a = _pap(v, c.GetEndPoint(0)); var b = _pap(v, c.GetEndPoint(1)); bool c0 = nv.IsBubbleVisibleInView(DatumEnds.End0, v), c1 = nv.IsBubbleVisibleInView(DatumEnds.End1, v);
        double x0 = Math.Min(a.x, b.x), x1 = Math.Max(a.x, b.x); bool dir = (c0 && a.x > b.x) || (c1 && b.x > a.x), esq = (c0 && a.x < b.x) || (c1 && b.x < a.x);
        o.Add((nv, new _Ret { x0 = x0 - (esq ? _cabecaNivel : 0), x1 = x1 + (dir ? _cabecaNivel : 0), y0 = a.y - 5, y1 = a.y + 6, id = nv.Id, que = "nível " + nv.Name }, c0 || c1));
    }
    return o;
}
/// onde cai na folha (mm, canto inferior esquerdo = 0,0) a origem da vista; somar o ponto em mm de papel da vista
(double x, double y) _zeroNaFolha(Viewport vp)
{
    var v = (View)doc.GetElement(vp.ViewId); var s = (ViewSheet)doc.GetElement(vp.SheetId); var o = _origem(s);
    var p = vp.GetProjectionToSheetTransform().OfPoint(v.GetModelToProjectionTransforms()[0].GetModelToProjectionTransform().OfPoint(v.Origin)); return ((p.X - o.X) * 304.8, (p.Y - o.Y) * 304.8);
}
_Ret _naFolha(Viewport vp) { var z = _zeroNaFolha(vp); return Conteudo((View)doc.GetElement(vp.ViewId)).Vai(z.x, z.y); }

// ---------------------------------------------------------------- folha que se dispõe sozinha
class _Item { public View v; public double w, h, x, y; public _Ret r; public bool tab; }
(double w, double h) _papel(string f) => f == "A0" ? (1189, 841) : f == "A1" ? (841, 594) : f == "A2" ? (594, 420) : f == "A3" ? (420, 297) : f == "A4" ? (210, 297) : throw new Exception("formato desconhecido: " + f + " (A0 a A4)");
const double _TIT = 19;
// vistas em fileiras a partir do alto, na ordem dada; a fileira vai até xa (coluna das tabelas) enquanto fica acima do carimbo, e até xb ao lado dele; false = não coube.
// A sobra é repartida entre as vistas e entre as fileiras
bool _fileiras(List<_Item> it, double x0, double y0, double xa, double xb, double y1, double yc, double vao)
{
    var fs = new List<List<_Item>>(); double larg = 0, topo = y1, h = 0;
    foreach (var i in it)
    {
        double Lim(double alt) => topo - alt >= yc ? xa : xb;
        if (fs.Count > 0 && x0 + larg + vao + i.w <= Lim(Math.Max(h, i.h)) + 0.01) { fs.Last().Add(i); larg += vao + i.w; h = Math.Max(h, i.h); continue; }
        if (fs.Count > 0) topo -= h + vao; if (x0 + i.w > Lim(i.h) + 0.01) return false; fs.Add(new List<_Item> { i }); larg = i.w; h = i.h;
    }
    double sobra = topo - h - y0; if (sobra < -0.01) return false;
    foreach (double parte in new[] { 1, 0.75, 0.5, 0.25, 0 })
    {
        double sy = Math.Min(25, sobra / (fs.Count + 1)) * parte, y = y1 - sy; bool ok = true;
        foreach (var f in fs)
        {
            double a = f.Max(i => i.h), s = f.Sum(i => i.w) + vao * (f.Count - 1), lim = y - a >= yc ? xa : xb, sx = (lim - x0 - s) / (f.Count + 1), x = x0 + sx; if (sx < -0.01) { ok = false; break; }
            // na mesma fileira os desenhos se apoiam na mesma linha de baixo
            foreach (var i in f) { i.x = x; i.y = y - a; x += i.w + vao + sx; }
            y -= a + vao + sy;
        }
        if (ok) return true;
    }
    return false;
}
IEnumerable<List<_Item>> _ordens(List<_Item> it)
{
    yield return it; if (it.Count > 6) { yield return it.OrderByDescending(i => i.h).ToList(); yield return it.OrderByDescending(i => i.w).ToList(); yield break; }
    IEnumerable<List<_Item>> P(List<_Item> l) { if (l.Count <= 1) { yield return l; yield break; } for (int k = 0; k < l.Count; k++) { var resto = l.ToList(); resto.RemoveAt(k); foreach (var p in P(resto)) { var o = new List<_Item> { l[k] }; o.AddRange(p); yield return o; } } }
    foreach (var p in P(it)) yield return p;
}
// tabelas empilhadas na coluna acima do carimbo e vistas em fileiras no resto; sem espaço assim, tudo encaixado nos vazios
bool _dispoe(List<_Item> it, string formato)
{
    var (W, H) = _papel(formato); double x0 = 22, y0 = 12, x1 = W - 12, y1 = H - 12, vao = 8; var ts = it.Where(i => i.tab).ToList(); var vs = it.Where(i => !i.tab).ToList();
    double col = ts.Count == 0 ? 0 : ts.Max(i => i.w), yt = y1 - 3, yc = 60 + vao; foreach (var t in ts) { t.x = x1 - col; t.y = yt - t.h; yt = t.y - vao; }
    if (yt + vao >= yc) foreach (var o in _ordens(vs)) if (_fileiras(o, x0, y0, ts.Count > 0 ? x1 - col - vao : x1, x1 - 180 - vao, y1, yc, vao)) return true;
    var livres = new List<_Ret> { new _Ret { x0 = x0, y0 = 60 + vao, x1 = x1, y1 = y1 }, new _Ret { x0 = x0, y0 = y0, x1 = x1 - 180 - vao, y1 = y1 } };
    foreach (var i in it.OrderByDescending(q => q.w * q.h))
    {
        var l = livres.Where(q => q.x1 - q.x0 >= i.w && q.y1 - q.y0 >= i.h).OrderByDescending(q => q.y1).ThenBy(q => q.x0).FirstOrDefault(); if (l == null) return false;
        i.x = l.x0; i.y = l.y1 - i.h; var u = new _Ret { x0 = i.x - vao, x1 = i.x + i.w + vao, y0 = i.y - vao, y1 = i.y + i.h + vao }; var novos = new List<_Ret>();
        foreach (var q in livres)
        {
            if (u.x0 >= q.x1 || u.x1 <= q.x0 || u.y0 >= q.y1 || u.y1 <= q.y0) { novos.Add(q); continue; }
            if (u.x0 > q.x0) novos.Add(new _Ret { x0 = q.x0, x1 = u.x0, y0 = q.y0, y1 = q.y1 }); if (u.x1 < q.x1) novos.Add(new _Ret { x0 = u.x1, x1 = q.x1, y0 = q.y0, y1 = q.y1 });
            if (u.y0 > q.y0) novos.Add(new _Ret { x0 = q.x0, x1 = q.x1, y0 = q.y0, y1 = u.y0 }); if (u.y1 < q.y1) novos.Add(new _Ret { x0 = q.x0, x1 = q.x1, y0 = u.y1, y1 = q.y1 });
        }
        livres = novos;
    }
    return true;
}
Dictionary<ElementId, (double w, double h)> _medeTabelas(IEnumerable<View> ts)
{
    var o = new Dictionary<ElementId, (double, double)>(); var l = ts.ToList(); if (l.Count == 0) return o; var s = ViewSheet.Create(doc, ElementId.InvalidElementId); var si = l.Select(t => ScheduleSheetInstance.Create(doc, s.Id, t.Id, XYZ.Zero)).ToList(); doc.Regenerate();
    foreach (var i in si) { var b = i.get_BoundingBox(s); o[i.ScheduleId] = ((b.Max.X - b.Min.X) * 304.8, (b.Max.Y - b.Min.Y) * 304.8); } doc.Delete(s.Id); return o;
}
/// folha montada sozinha: acha o menor formato em que as vistas e as tabelas cabem (ou usa o pedido), dispõe pelo tamanho real de cada desenho e põe o título embaixo dele.
/// formato null = automático. Se não couber no pedido, usa o seguinte que couber e avisa em nota. Repetir com as mesmas vistas não mexe em nada
ViewSheet UpPrancha(string k, string numero, string nome, string formato, params string[] vistas)
{
    var vs = vistas.Select(_vista).ToList(); foreach (var v in vs) if (!(v is ViewSchedule) && _pendentes.Remove(v.Id)) Arruma(v);
    foreach (var v in vs) if (v is ViewSection) MostraCat(v, false, BuiltInCategory.OST_Sections); else if (v is ViewSchedule q) AjustaColunas(q);
    var tam = _medeTabelas(vs.Where(v => v is ViewSchedule));
    var it = vs.Select(v => { if (v is ViewSchedule) return new _Item { v = v, tab = true, w = tam[v.Id].w, h = tam[v.Id].h }; var r = Conteudo(v); return new _Item { v = v, r = r, w = Math.Max(r.x1 - r.x0, 45), h = r.y1 - r.y0 + _TIT }; }).ToList();
    var fs = new[] { "A3", "A2", "A1", "A0" }.ToList(); if (formato != null) { fs.Remove(formato); fs = new[] { formato }.Concat(fs.Where(f => _papel(f).w > _papel(formato).w)).ToList(); }
    var ok = fs.FirstOrDefault(f => _dispoe(it, f)) ?? throw new Exception("as vistas não cabem numa folha só, nem A0: divida em mais folhas ou diminua a escala");
    if (formato != null && ok != formato) Nota("folha " + numero + ": não coube em " + formato + ", foi em " + ok);
    var margem = UpMargem(ok); var s = UpFolhaF(k, numero, nome, ok, "^" + Regex.Escape(margem) + " : "); TrocaMargem(s, margem);
    foreach (var i in it) if (i.tab) Poe(s, i.v, i.x, i.y + i.h); else PoeDesenho(s, i.v, i.x + i.w / 2, i.y + _TIT + (i.h - _TIT) / 2);
    return s;
}
/// colunas da tabela com a largura do texto (letra de 3,5 mm do template), para nada quebrar em duas linhas
void AjustaColunas(ViewSchedule vs)
{
    var d = vs.Definition; var ls = LeTabela(vs); var cs = d.GetFieldOrder().Select(i => d.GetField(i)).Where(f => !f.IsHidden).ToList(); double L(string s) => (s ?? "").Sum(c => char.IsUpper(c) ? 2.9 : 2.3) + 5;
    for (int i = 0; i < cs.Count; i++) { int c = i; var ts = ls.Where(l => l.Count > c && l[c] != vs.Name).Select(l => L(l[c])).ToList(); double w = Math.Min(90, Math.Max(20, Math.Max(L(cs[i].ColumnHeading), ts.DefaultIfEmpty(0).Max()))) / 304.8; if (Math.Abs(cs[i].SheetColumnWidth - w) > 1e-4) cs[i].SheetColumnWidth = w; }
}
/// troca a margem da folha (muda o formato), mantendo o que está nela
void TrocaMargem(ViewSheet s, string familia)
{
    var tb = new FilteredElementCollector(doc, s.Id).OfCategory(BuiltInCategory.OST_TitleBlocks).OfClass(typeof(FamilyInstance)).Cast<FamilyInstance>().FirstOrDefault(); if (tb == null || tb.Symbol.FamilyName == familia) return;
    var sy = Col().OfCategory(BuiltInCategory.OST_TitleBlocks).OfClass(typeof(FamilySymbol)).Cast<FamilySymbol>().First(x => x.FamilyName == familia); if (!sy.IsActive) sy.Activate(); tb.Symbol = sy; doc.Regenerate(); _log.Add("ajustou margem " + s.SheetNumber);
}
/// formato da margem da folha ("A2")
string FormatoDe(ViewSheet s) => new FilteredElementCollector(doc, s.Id).OfCategory(BuiltInCategory.OST_TitleBlocks).OfClass(typeof(FamilyInstance)).Cast<FamilyInstance>().Select(x => Regex.Match(x.Symbol.FamilyName, "A[0-4]").Value).FirstOrDefault() ?? "";
/// apaga os elementos com essas chaves exatas (Del apaga pelo prefixo)
void ApagaChaves(params string[] ks) { foreach (var k in ks) { var e = K(k); if (e == null) continue; doc.Delete(e.Id); _idx.Remove(k); _log.Add("apagou " + k); } }
/// põe a vista na folha pelo centro do DESENHO (e não do recorte), em mm, com o título logo embaixo, alinhado à esquerda dele
void PoeDesenho(ViewSheet s, View v, double xmm, double ymm)
{
    var vp = s.GetAllViewports().Select(i => (Viewport)doc.GetElement(i)).FirstOrDefault(q => q.ViewId == v.Id); bool novo = vp == null, m = false;
    if (novo) { if (!Viewport.CanAddViewToSheet(doc, s.Id, v.Id)) throw new Exception("a vista '" + v.Name + "' já está em outra folha"); vp = Viewport.Create(doc, s.Id, v.Id, _origem(s) + new XYZ(xmm / 304.8, ymm / 304.8, 0)); }
    doc.Regenerate(); var r = _naFolha(vp); double dx = xmm - (r.x0 + r.x1) / 2, dy = ymm - (r.y0 + r.y1) / 2;
    if (Math.Abs(dx) > 0.1 || Math.Abs(dy) > 0.1) { vp.SetBoxCenter(vp.GetBoxCenter() + new XYZ(dx / 304.8, dy / 304.8, 0)); m = true; r = r.Vai(dx, dy); doc.Regenerate(); }
    var o = _origem(s); double comp = Math.Min(Math.Max(r.x1 - r.x0, 40), 90) / 304.8; if (Math.Abs(vp.LabelLineLength - comp) > 1e-4) { vp.LabelLineLength = comp; m = true; doc.Regenerate(); }
    var l = vp.GetLabelOutline(); if (l != null && !l.IsEmpty)
    {
        var d = new XYZ(r.x0 / 304.8 + o.X - l.MinimumPoint.X, (r.y0 - 3) / 304.8 + o.Y - l.MaximumPoint.Y, 0);
        if (d.GetLength() * 304.8 > 0.2) { vp.LabelOffset = vp.LabelOffset + d; m = true; }
    }
    _reg(novo, m, "viewport " + v.Name);
}

// ---------------------------------------------------------------- cota de corte no lugar livre
/// pé-direito e cotas de nível no ponto do corte em que elas não caem sobre porta, janela ou parede: procura ao longo da linha, dentro dos ambientes
void CotaCorteAuto(string k, ViewSection v)
{
    doc.Regenerate(); var oc = Ocupado(v).Where(q => q.que == "vão").ToList(); var o = v.Origin; var r = v.RightDirection; double e = v.Scale / 304.8;
    var rooms = Cat(BuiltInCategory.OST_Rooms).Cast<Room>().Where(q => q.Area > 0).ToList(); if (rooms.Count == 0) throw new Exception("sem ambientes: diga o ponto da cota do corte");
    var (a, b) = _alcance(v); double melhor = 1e9; XYZ pm = null; double passo = 1.5 * e;
    // trechos contínuos do corte dentro de um ambiente: a cota precisa de 4 mm antes dela e uns 26 mm depois
    for (double t = a; t <= b; t += passo)
    {
        var p = new XYZ(o.X, o.Y, 0) + r * t; Room Em(double d) { var q = p + r * (d * e); return rooms.FirstOrDefault(x => x.IsPointInRoom(new XYZ(q.X, q.Y, ((LocationPoint)x.Location).Point.Z + 1))); }
        var rm = Em(0); if (rm == null) continue; double c = 0; foreach (double d in new[] { -6.0, -3, 8, 16, 24, 31 }) if (Em(d)?.Id != rm.Id) c += d < 10 ? 20 : 6; double piso = _pap(v, new XYZ(p.X, p.Y, ((Level)doc.GetElement(rm.LevelId)).Elevation)).y;
        double x = t / e; foreach (var q in oc) { if (q.x0 < x + 3 && q.x1 > x - 5) c += 30; if (q.x0 < x + 32 && q.x1 > x + 3 && q.y0 < piso + 9) c += 3; }
        c -= Math.Min(rm.Area, 1000) * 0.002; if (c < melhor - 1e-6) { melhor = c; pm = p; }
    }
    if (pm == null) throw new Exception("a linha do corte não passa por ambiente nenhum"); CotaCorte(k, v, Cm(pm.X), Cm(pm.Y));
}

// ---------------------------------------------------------------- conferência da prancha
string _br(double v, int casas = 1) => Math.Round(v, casas).ToString("0." + new string('#', casas), System.Globalization.CultureInfo.InvariantCulture).Replace('.', ',');
string _quem(Element e) { if (e == null) return "?"; var k = KeyOf(e); if (k != null) return k; var m = e.get_Parameter(BuiltInParameter.ALL_MODEL_MARK)?.AsString(); return (e.Category?.Name ?? e.GetType().Name) + " " + (string.IsNullOrEmpty(m) ? e.Id.ToString() : m); }
string _nomeRet(_Ret q) { var e = doc.GetElement(q.id); return e is IndependentTag t ? "etiqueta " + t.TagText : e is RoomTag rt ? "etiqueta " + (rt.Room?.get_Parameter(BuiltInParameter.ROOM_NAME)?.AsString() ?? "de ambiente") : e is TextNote n ? "texto '" + n.Text.Trim() + "'" : q.que == "vão" || q.que == "parede" ? _quem(e) : q.que; }
// num corte, as paredes cortadas pelo plano
List<_Ret> _cortadas(View v)
{
    var o = new List<_Ret>(); if (v.ViewType != ViewType.Section) return o;
    foreach (var w in new FilteredElementCollector(doc, v.Id).OfClass(typeof(Wall)).Cast<Wall>())
    {
        if (!(w.Location is LocationCurve lc && lc.Curve is Line l)) continue; var n = v.ViewDirection; double a = (l.GetEndPoint(0) - v.Origin).DotProduct(n), b = (l.GetEndPoint(1) - v.Origin).DotProduct(n); if (a * b > 0 || Math.Abs(a - b) < 1e-6) continue;
        var bb = w.get_BoundingBox(null); if (bb == null) continue; var c = _pap(v, l.GetEndPoint(0) + (l.GetEndPoint(1) - l.GetEndPoint(0)) * (a / (a - b))); double m = w.Width / 2 * 304.8 / v.Scale / Math.Max(0.2, Math.Abs(l.Direction.DotProduct(n)));
        o.Add(new _Ret { x0 = c.x - m, x1 = c.x + m, y0 = _pap(v, bb.Min).y, y1 = _pap(v, bb.Max).y, peso = 3, id = w.Id, que = "parede" });
    }
    return o;
}
/// o que se encosta numa vista, com a medida da sobreposição (mm de papel) e o ponto do modelo (m)
List<string> ChoquesMedidos(View v, double folga = 0.2)
{
    var oc = Ocupado(v); oc.AddRange(_cortadas(v)); if (v is ViewSection) oc.AddRange(_cortesEm(v).Select(q => { double m = (q.x0 + q.x1) / 2; return new _Ret { x0 = m - 0.1, x1 = m + 0.1, y0 = q.y0, y1 = q.y1, peso = 2, id = q.id, que = "linha de corte", fino = true }; })); if (v is ViewSection) oc.AddRange(_niveisDe(v).Where(q => q.cab).Select(q => new _Ret { x0 = q.r.x1 - _cabecaNivel - 1 - Math.Max(8, q.nv.Name.Length * 2.2), x1 = q.r.x1, y0 = q.r.y0, y1 = q.r.y1, peso = 5, id = q.nv.Id, que = q.r.que })); var o = new List<(string par, double area, string txt)>();
    bool Anota(_Ret q) => q.que.StartsWith("cota") || q.que == "etiqueta" || q.que == "texto" || q.que.StartsWith("nível");
    for (int i = 0; i < oc.Count; i++) { var a = oc[i]; if (!Anota(a)) continue; for (int j = 0; j < oc.Count; j++)
    {
        var b = oc[j]; if (i == j || (Anota(b) && j < i)) continue; if (a.id == b.id && (a.que == "cota de nível" || (a.seg == b.seg && b.que == "linha de cota"))) continue;
        double f = b.fino ? folga / 2 : folga, ox = Math.Min(a.x1, b.x1) - Math.Max(a.x0, b.x0), oy = Math.Min(a.y1, b.y1) - Math.Max(a.y0, b.y0); if (ox + f <= 1e-6 || oy + f <= 1e-6) continue;
        string na = _nomeRet(a), nb = _nomeRet(b); var p = _anda(v, v.Origin, (Math.Max(a.x0, b.x0) + Math.Min(a.x1, b.x1)) / 2, (Math.Max(a.y0, b.y0) + Math.Min(a.y1, b.y1)) / 2); string onde = v is ViewPlan ? _br(Cm(p.X) / 100, 2) + "; " + _br(Cm(p.Y) / 100, 2) : _br(Cm(p.X) / 100, 2) + "; " + _br(Cm(p.Y) / 100, 2) + "; z " + _br(Cm(p.Z) / 100, 2);
        string que = a.id == b.id && b.que == "linha de chamada" ? na + ": o número não cabe entre as linhas de chamada" : na + (b.que == "vão" ? " em cima de " : " x ") + nb;
        double sx = Math.Max(0, ox), sy = Math.Max(0, oy); o.Add((que, sx * sy, que + (b.fino ? " (cruza " + _br(Math.Max(sx, sy)) + " mm)" : sx * sy <= 0 ? " (encosta)" : " (" + _br(sx) + " x " + _br(sy) + " mm)") + " em " + onde));
    } }
    return o.GroupBy(q => q.par).Select(g => g.OrderByDescending(q => q.area).First().txt + (g.Count() > 1 && !g.Key.Contains("linha") ? " [" + g.Count() + " vezes]" : "")).ToList();
}
/// CONFERÊNCIA DA PRANCHA: lista do que está errado em cada folha, uma linha por item ("ARQ-01 | PLANTA | …"); vazia = nada a acertar.
/// folhas = números (nenhum = todas). Cobre: sobreposição de anotação, cota sem número ou que não cabe, porta, janela e ambiente sem etiqueta, marca repetida,
/// vista ou tabela fora da margem ou por cima de outra, vista fora de folha, carimbo vazio, nível sem cota em corte e fachada, ambiente sem área e avisos do Revit
List<string> ConferePrancha(params string[] folhas)
{
    var o = new List<string>(); var todas = All<ViewSheet>().Where(s => !s.IsPlaceholder).OrderBy(s => s.SheetNumber).ToList(); var ss = todas.Where(s => folhas.Length == 0 || folhas.Contains(s.SheetNumber)).ToList(); if (ss.Count == 0) o.Add("não há folha" + (folhas.Length > 0 ? " " + string.Join(", ", folhas) : ""));
    var semEtq = new Dictionary<ElementId, (string onde, string txt)>(); var comEtq = new HashSet<ElementId>(); var cats = new[] { BuiltInCategory.OST_Doors, BuiltInCategory.OST_Windows };
    foreach (var s in ss)
    {
        void Diz(string vista, string t) => o.Add(s.SheetNumber + " | " + (vista == null ? "" : vista + " | ") + t);
        var org = _origem(s); double W = (s.Outline.Max.U - s.Outline.Min.U) * 304.8, H = (s.Outline.Max.V - s.Outline.Min.V) * 304.8; var tb = new FilteredElementCollector(doc, s.Id).OfCategory(BuiltInCategory.OST_TitleBlocks).OfClass(typeof(FamilyInstance)).Cast<FamilyInstance>().FirstOrDefault(); bool minha = tb != null && tb.Symbol.FamilyName.StartsWith("Margem A");
        var q = new List<(string n, string dono, _Ret r)>(); _Ret Pap(XYZ a, XYZ b) => new _Ret { x0 = (a.X - org.X) * 304.8, y0 = (a.Y - org.Y) * 304.8, x1 = (b.X - org.X) * 304.8, y1 = (b.Y - org.Y) * 304.8 };
        foreach (var id in s.GetAllViewports())
        {
            var vp = (Viewport)doc.GetElement(id); var v = (View)doc.GetElement(vp.ViewId); q.Add(("o desenho", v.Name, _naFolha(vp))); var l = vp.GetLabelOutline(); if (l != null && !l.IsEmpty) q.Add(("o título", v.Name, Pap(l.MinimumPoint, l.MaximumPoint)));
            if (v is View3D || v.ViewType == ViewType.Legend || v.ViewType == ViewType.DraftingView) continue;
            foreach (var c in ChoquesMedidos(v)) Diz(v.Name, c);
            foreach (var d in new FilteredElementCollector(doc, v.Id).OfClass(typeof(Dimension)).Cast<Dimension>().Where(x => !(x is SpotDimension)))
            {
                void Trecho(double? val, string vs, string sobre) { if (!string.IsNullOrEmpty(sobre)) Diz(v.Name, "cota com texto digitado no lugar do número: '" + sobre + "' (" + _quem(d) + ")"); else if (string.IsNullOrWhiteSpace(vs)) Diz(v.Name, "cota sem número (" + _quem(d) + ")"); else if (val != null && Cm(val.Value) < 0.5) Diz(v.Name, "cota de valor nulo: " + vs + " (" + _quem(d) + ")"); }
                if (d.NumberOfSegments > 1) foreach (DimensionSegment g in d.Segments) Trecho(g.Value, g.ValueString, g.ValueOverride); else Trecho(d.Value, d.ValueString, d.ValueOverride);
            }
            if (v is ViewPlan pl && pl.GenLevel != null && v.ViewType == ViewType.FloorPlan)
            {
                var com = new HashSet<ElementId>(); foreach (var t in new FilteredElementCollector(doc, v.Id).OfClass(typeof(IndependentTag)).Cast<IndependentTag>()) foreach (var i in t.GetTaggedLocalElementIds()) { com.Add(i); if (string.IsNullOrWhiteSpace(t.TagText) || t.TagText.Contains("?")) Diz(v.Name, "etiqueta vazia em " + _quem(doc.GetElement(i))); }
                foreach (var t in new FilteredElementCollector(doc, v.Id).OfClass(typeof(SpatialElementTag)).OfType<RoomTag>()) if (t.Room != null) { com.Add(t.Room.Id); if (string.IsNullOrWhiteSpace(t.TagText)) Diz(v.Name, "etiqueta vazia no ambiente " + t.Room.Name); }
                var raiz = "etq/" + v.Name + "/"; foreach (var e in cats.SelectMany(c => Cat(c)).OfType<FamilyInstance>().Where(x => x.LevelId == pl.GenLevel.Id).Cast<Element>().Concat(Cat(BuiltInCategory.OST_Rooms).Cast<Room>().Where(x => x.LevelId == pl.GenLevel.Id && x.Area > 0)))
                    if (com.Contains(e.Id) || K(raiz + (KeyOf(e) ?? e.Id.ToString())) != null) comEtq.Add(e.Id); else semEtq[e.Id] = (s.SheetNumber + " | " + v.Name, _quem(e) + " sem etiqueta");
            }
            if (v is ViewSection)
            {
                var ns = _niveisDe(v); var spots = new FilteredElementCollector(doc, v.Id).OfClass(typeof(SpotDimension)).Cast<SpotDimension>().Select(x => x.Origin.Z).ToList(); var zs = _corpo().Select(x => x.get_BoundingBox(null)).Where(x => x != null).ToList(); double zmin = zs.Select(x => x.Min.Z).DefaultIfEmpty(0).Min() - 0.5, zmax = zs.Select(x => x.Max.Z).DefaultIfEmpty(0).Max() + 0.5;
                foreach (var nv in All<Level>().Where(n => n.Elevation > zmin && n.Elevation < zmax)) if (!ns.Any(n => n.nv.Id == nv.Id && n.cab) && !spots.Any(z => Math.Abs(z - nv.Elevation) < 1e-3)) Diz(v.Name, "nível " + nv.Name + " (" + _br(Cm(nv.Elevation) / 100, 2) + ") sem cota");
            }
        }
        foreach (var t in Col().OfClass(typeof(ScheduleSheetInstance)).Cast<ScheduleSheetInstance>().Where(x => x.OwnerViewId == s.Id && !x.IsTitleblockRevisionSchedule)) { var bb = t.get_BoundingBox(s); if (bb == null) continue; var r = Pap(bb.Min, bb.Max); q.Add(("a tabela", doc.GetElement(t.ScheduleId).Name, new _Ret { x0 = r.x0 + 2, y0 = r.y0 + 2, x1 = r.x1 - 2, y1 = r.y1 - 2 })); var ls = LeTabela((ViewSchedule)doc.GetElement(t.ScheduleId)); if (ls.Count(l => l.Any(c => !string.IsNullOrWhiteSpace(c))) < 2) Diz(doc.GetElement(t.ScheduleId).Name, "tabela sem linhas"); }
        if (q.Count == 0) Diz(null, "folha vazia");
        foreach (var a in q)
        {
            double e = 20 - a.r.x0, b = 10 - a.r.y0, d = a.r.x1 - (W - 10), c = a.r.y1 - (H - 10); double sai = Math.Max(Math.Max(e, b), Math.Max(c, d));
            if (sai > 0.3) Diz(a.dono, a.n + " passa da margem " + _br(sai) + " mm " + (sai == e ? "à esquerda" : sai == b ? "embaixo" : sai == c ? "em cima" : "à direita"));
            if (minha && a.r.x1 > W - 190 + 0.3 && a.r.y0 < 60 - 0.3) Diz(a.dono, a.n + " entra no carimbo (" + _br(Math.Min(a.r.x1 - (W - 190), a.r.x1 - a.r.x0)) + " x " + _br(60 - a.r.y0) + " mm)");
        }
        for (int i = 0; i < q.Count; i++) for (int j = i + 1; j < q.Count; j++)
        { var a = q[i]; var b = q[j]; double ox = Math.Min(a.r.x1, b.r.x1) - Math.Max(a.r.x0, b.r.x0), oy = Math.Min(a.r.y1, b.r.y1) - Math.Max(a.r.y0, b.r.y0); if (ox > 0.5 && oy > 0.5) Diz(a.dono, a.n + " x " + b.n + (a.dono == b.dono ? " dela" : " de " + b.dono) + " (" + _br(ox) + " x " + _br(oy) + " mm)"); }
        // carimbo
        if (tb == null) Diz(null, "folha sem margem e sem carimbo");
        else if (minha)
        {
            foreach (var (c, rot, larg) in new[] { ("obra", "OBRA", 180), ("titulo", "TÍTULO", 180), ("folha", "FOLHA", 60), ("rev", "REVISÃO", 60), ("escala", "ESCALA", 60), ("data", "DATA", 60), ("autor", "RESPONSÁVEL", 60), ("formato", "FORMATO", 60) })
            {
                var t = K("carimbo/" + s.SheetNumber + "/" + c) as TextNote; if (t == null || string.IsNullOrWhiteSpace(t.Text)) { Diz("carimbo", rot + " vazio"); continue; } var b = t.get_BoundingBox(s); if (b != null) { double w = (b.Max.X - b.Min.X) * 304.8; if (w > larg - 3) Diz("carimbo", rot + " não cabe na célula: '" + t.Text.Trim() + "' tem " + _br(w) + " mm, cabem " + (larg - 3)); }
                if (c == "formato" && !tb.Symbol.FamilyName.EndsWith(" " + t.Text.Trim())) Diz("carimbo", "FORMATO diz " + t.Text.Trim() + " e a margem é " + tb.Symbol.FamilyName);
            }
        }
        else foreach (var bp in new[] { BuiltInParameter.SHEET_NAME, BuiltInParameter.SHEET_DRAWN_BY, BuiltInParameter.SHEET_CHECKED_BY, BuiltInParameter.SHEET_ISSUE_DATE })
        { var pr = s.get_Parameter(bp); var t = pr?.AsString() ?? ""; if (pr != null && (t.Trim() == "" || Regex.IsMatch(t, "^(Autor|Author|Verificador|Checker|Sem nome|Unnamed|Data de emissão|Issue Date)$", RegexOptions.IgnoreCase))) Diz("carimbo", pr.Definition.Name + (t.Trim() == "" ? " vazio" : " com o texto padrão '" + t + "'")); }
        if (string.IsNullOrWhiteSpace(s.Name) || Regex.IsMatch(s.Name, "^(Sem nome|Unnamed)$")) Diz(null, "folha sem nome");
    }
    foreach (var e in semEtq.Where(e => !comEtq.Contains(e.Key))) o.Add(e.Value.onde + " | " + e.Value.txt);
    // modelo
    foreach (var c in cats)
    {
        var fs = Cat(c).OfType<FamilyInstance>().ToList();
        foreach (var g in fs.GroupBy(x => x.get_Parameter(BuiltInParameter.ALL_MODEL_MARK)?.AsString() ?? "").Where(g => g.Key != "" && g.Count() > 1)) o.Add("modelo | marca " + g.Key + " repetida em " + g.Count() + " peças: " + string.Join(", ", g.Select(_quem)));
        foreach (var g in fs.Select(x => x.Symbol).GroupBy(x => x.Id).Select(x => x.First()).GroupBy(x => x.get_Parameter(BuiltInParameter.ALL_MODEL_TYPE_MARK)?.AsString() ?? "").Where(g => g.Key != "" && g.Count() > 1 && fs.Any(f => g.Any(t => t.Id == f.Symbol.Id) && string.IsNullOrEmpty(f.get_Parameter(BuiltInParameter.ALL_MODEL_MARK)?.AsString())))) o.Add("modelo | marca de tipo " + g.Key + " em " + g.Count() + " tipos em uso: " + string.Join(", ", g.Select(t => t.Name)));
        foreach (var f in fs.Where(x => string.IsNullOrEmpty(x.get_Parameter(BuiltInParameter.ALL_MODEL_MARK)?.AsString()) && string.IsNullOrEmpty(x.Symbol.get_Parameter(BuiltInParameter.ALL_MODEL_TYPE_MARK)?.AsString()))) o.Add("modelo | " + _quem(f) + " sem marca");
    }
    var rs = Cat(BuiltInCategory.OST_Rooms).Cast<Room>().ToList(); foreach (var r in rs.Where(x => x.Area <= 0)) o.Add("modelo | ambiente " + r.get_Parameter(BuiltInParameter.ROOM_NAME)?.AsString() + " sem área (aberto, repetido ou fora das paredes)");
    foreach (var g in rs.GroupBy(x => x.Number ?? "").Where(g => g.Key != "" && g.Count() > 1)) o.Add("modelo | número de ambiente " + g.Key + " repetido: " + string.Join(", ", g.Select(x => x.get_Parameter(BuiltInParameter.ROOM_NAME)?.AsString())));
    foreach (var g in doc.GetWarnings().GroupBy(w => w.GetDescriptionText())) o.Add("modelo | aviso do Revit" + (g.Count() > 1 ? " (" + g.Count() + " vezes)" : "") + ": " + g.Key + " [" + string.Join(", ", g.SelectMany(w => w.GetFailingElements()).Distinct().Take(6).Select(i => _quem(doc.GetElement(i)))) + "]");
    if (folhas.Length == 0)
    {
        var na = new HashSet<ElementId>(todas.SelectMany(s => s.GetAllViewports()).Select(i => ((Viewport)doc.GetElement(i)).ViewId).Concat(Col().OfClass(typeof(ScheduleSheetInstance)).Cast<ScheduleSheetInstance>().Select(x => x.ScheduleId)));
        foreach (var k in Ks("vista/")) if (K(k) is View v && !na.Contains(v.Id)) o.Add("vista " + v.Name + " não está em folha nenhuma");
    }
    return o.Distinct().ToList();
}
/// áreas dos ambientes, em ordem de número: [nome, m², número]
List<object[]> AreasAmbientes() => Cat(BuiltInCategory.OST_Rooms).Cast<Room>().OrderBy(r => r.Number).Select(r => new object[] { r.get_Parameter(BuiltInParameter.ROOM_NAME).AsString(), Math.Round(r.Area * 0.09290304, 2), r.Number }).ToList();
