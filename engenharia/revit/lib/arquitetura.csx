// arquitetura.csx — complemento da lib\*.csx do RevitBridge (base, doc, modelo, rapido), carregado depois dela pelo ImperiumRevitVivo.
// Paredes com espessura, portas, janelas, ambientes, etiquetas, cotas automáticas, folha com margem e carimbo, conferência da folha,
// quantidades. Mesmo padrão: Up<Coisa>(chave, …) acha pela chave, compara e só altera o que mudou. Modelo em cm, folha em mm.

List<string> _notas = new List<string>();
/// recado que volta na resposta (Fecho): o que não saiu como pedido, sem derrubar a transação
void Nota(string s) { if (!_notas.Contains(s)) _notas.Add(s); }
/// roda uma linha do roteiro; o erro volta com o rótulo dela na frente
void Faz(string rotulo, Action a) { try { a(); } catch (Exception ex) { _pendentes.Clear(); throw new Exception("[" + rotulo + "] " + ex.Message, ex); } }
/// fecho do roteiro: resumo do log, notas e o que foi ajustado, trocado ou apagado
object Fecho() { ArrumaPendentes(); var n = _notas.ToList(); _notas.Clear(); return new { log = LogResumo(), notas = n, mudou = _log.Where(s => !s.StartsWith("criou") && !s.StartsWith("manteve")).Take(20).ToList() }; }
string _num(double v) => Math.Round(v, 4).ToString(System.Globalization.CultureInfo.InvariantCulture);
bool _perto(double a, double b, double tol = 1e-4) => Math.Abs(a - b) < tol;
bool _poe(Element e, BuiltInParameter bp, object v)
{
    var q = e.get_Parameter(bp); if (q == null || q.IsReadOnly) return false;
    if (v is ElementId id) { if (q.AsElementId() == id) return false; return q.Set(id); }
    if (v is string s) { if ((q.AsString() ?? "") == s) return false; return q.Set(s); }
    if (v is int i) { if (q.AsInteger() == i) return false; return q.Set(i); }
    var d = (double)v; if (_perto(q.AsDouble(), d, 1e-6)) return false; return q.Set(d);
}
void _reg(bool novo, bool m, string k) => _log.Add((novo ? "criou " : m ? "ajustou " : "manteve ") + k);
/// ponto em cm na elevação do nível
XYZ PN(double xcm, double ycm, Level nv) => new XYZ(Ft(xcm), Ft(ycm), nv.Elevation);
View _vista(string nome) => Vista(nome) ?? throw new Exception("vista não encontrada: " + nome);

// ---------------------------------------------------------------- projeto
/// unidades de comprimento do projeto: "m" (2 casas) ou "cm" ou "mm"; vírgula decimal
void Unidades(string u = "m")
{
    var us = doc.GetUnits();
    var t = u == "mm" ? UnitTypeId.Millimeters : u == "cm" ? UnitTypeId.Centimeters : UnitTypeId.Meters;
    us.SetFormatOptions(SpecTypeId.Length, new FormatOptions(t) { Accuracy = u == "m" ? 0.01 : 1 });
    us.SetFormatOptions(SpecTypeId.Area, new FormatOptions(UnitTypeId.SquareMeters, SymbolTypeId.MSup2) { Accuracy = 0.01 });
    us.DecimalSymbol = DecimalSymbol.Comma; us.DigitGroupingSymbol = DigitGroupingSymbol.Dot;
    doc.SetUnits(us);
}
/// dados do projeto e de qualquer elemento: nome do parâmetro na tela, ou nome do BuiltInParameter; o que não existe vira nota
void Campos(Element e, params string[] pares)
{
    for (int i = 0; i + 1 < pares.Length; i += 2)
    {
        Parameter p = Enum.TryParse<BuiltInParameter>(pares[i], out var bp) ? e.get_Parameter(bp) : e.LookupParameter(pares[i]);
        if (p == null || p.IsReadOnly) { Nota("campo ausente ou só leitura: " + pares[i]); continue; }
        if (p.StorageType == StorageType.String) { if ((p.AsString() ?? "") != pares[i + 1]) p.Set(pares[i + 1]); }
        else p.SetValueString(pares[i + 1]);
    }
}
/// nível com chave: usa o da chave, o de mesmo nome, ou adota um do template (mesma cota primeiro) em vez de duplicar
Level UpPavimento(string k, string nome, double cotaCm)
{
    if (K(k) == null && !All<Level>().Any(l => l.Name == nome))
    {
        var livres = All<Level>().Where(l => KeyOf(l) == null).OrderBy(l => Math.Abs(l.Elevation - Ft(cotaCm))).ToList();
        if (livres.Count > 0) SK(livres[0], k);
    }
    return UpNivel(k, nome, cotaCm);
}
/// apaga os níveis do template que ninguém adotou (e as vistas deles); devolve quantos
int ApagaNiveisSobrando()
{
    int n = 0;
    foreach (var l in All<Level>().Where(x => KeyOf(x) == null).ToList()) { var nm = l.Name; try { doc.Delete(l.Id); _log.Add("apagou nível " + nm); n++; } catch (Exception ex) { Nota("nível " + nm + " não saiu: " + ex.Message); } }
    _idxOk = false; return n;
}

// ---------------------------------------------------------------- tipos com espessura e com medida
T _tipoEsp<T>(double espCm, string rx, Func<T, bool> serve, Func<T, double> larg) where T : HostObjAttributes
{
    var r = new Regex(rx, RegexOptions.IgnoreCase); var ts = All<T>().Where(serve).ToList(); double w = Ft(espCm);
    int Camadas(T t) { var c = t.GetCompoundStructure(); return c == null ? 99 : c.LayerCount; }
    var ja = ts.Where(t => r.IsMatch(t.Name) && _perto(larg(t), w, 1e-5)).OrderBy(Camadas).FirstOrDefault(); if (ja != null) return ja;
    var b = ts.Where(t => r.IsMatch(t.Name)).OrderBy(Camadas).FirstOrDefault() ?? ts.OrderBy(Camadas).FirstOrDefault() ?? throw new Exception("o modelo não tem tipo de " + typeof(T).Name);
    var nome = "Genérico - " + _num(espCm * 10) + " mm"; int i = 2; while (ts.Any(t => t.Name == nome)) nome = "Genérico - " + _num(espCm * 10) + " mm (" + i++ + ")";
    var n = (T)b.Duplicate(nome); var cs = n.GetCompoundStructure();
    if (cs != null && cs.LayerCount == 1) cs.SetLayerWidth(0, w);
    else cs = CompoundStructure.CreateSingleLayerCompoundStructure(MaterialFunctionAssignment.Structure, w, cs == null ? ElementId.InvalidElementId : cs.GetMaterialId(Math.Max(0, cs.GetFirstCoreLayerIndex())));
    n.SetCompoundStructure(cs); _log.Add("criou tipo " + nome); return n;
}
/// parede básica com a espessura pedida: a do modelo ou uma cópia da genérica
WallType TipoParede(double espCm, string rx = "Gen[ée]ric") => _tipoEsp<WallType>(espCm, rx, t => t.Kind == WallKind.Basic, t => t.Width);
/// piso (ou laje) com a espessura pedida
FloorType TipoPiso(double espCm, string rx = "Gen[ée]ric") => _tipoEsp<FloorType>(espCm, rx, t => !t.IsFoundationSlab, t => t.GetCompoundStructure()?.GetWidth() ?? 0);
string _exato(string nome) => "^" + Regex.Escape(nome) + "$";

Parameter _medida(Element t, bool larg)
{
    foreach (var bp in larg ? new[] { BuiltInParameter.DOOR_WIDTH, BuiltInParameter.WINDOW_WIDTH, BuiltInParameter.FAMILY_WIDTH_PARAM, BuiltInParameter.GENERIC_WIDTH }
                            : new[] { BuiltInParameter.DOOR_HEIGHT, BuiltInParameter.WINDOW_HEIGHT, BuiltInParameter.FAMILY_HEIGHT_PARAM, BuiltInParameter.GENERIC_HEIGHT })
    { var p = t.get_Parameter(bp); if (p != null && p.StorageType == StorageType.Double) return p; }
    foreach (var n in larg ? new[] { "Largura", "Width" } : new[] { "Altura", "Height" }) { var p = t.LookupParameter(n); if (p != null && p.StorageType == StorageType.Double) return p; }
    return null;
}
/// tipo de porta ou janela com largura × altura: o que já existe, ou cópia do primeiro da família (regex em "Família : Tipo") com as medidas trocadas
FamilySymbol TipoMedida(BuiltInCategory c, double largCm, double altCm, string rx = ".", string nome = null)
{
    var r = new Regex(rx, RegexOptions.IgnoreCase); var ruim = new Regex("cortina|curtain|dupla|double|vão|opening", RegexOptions.IgnoreCase);
    var ss = Col().OfCategory(c).OfClass(typeof(FamilySymbol)).Cast<FamilySymbol>().Where(s => r.IsMatch(s.FamilyName + " : " + s.Name) && _medida(s, true) != null && _medida(s, false) != null)
                  .OrderBy(s => rx == "." && ruim.IsMatch(s.FamilyName) ? 1 : 0).ThenBy(s => s.FamilyName).ToList();
    if (ss.Count == 0) throw new Exception("nenhuma família de " + c + " com '" + rx + "' no modelo (veja 'tipos'; carregue uma com CarregaFamilia)");
    bool Mede(FamilySymbol s) => _perto(_medida(s, true).AsDouble(), Ft(largCm), 1e-5) && _perto(_medida(s, false).AsDouble(), Ft(altCm), 1e-5);
    bool pedido = nome != null; nome = nome ?? _num(largCm) + " x " + _num(altCm) + " cm"; var fam = ss[0].FamilyName;
    var t = ss.FirstOrDefault(s => s.Name == nome && Mede(s)) ?? ss.FirstOrDefault(s => s.FamilyName == fam && s.Name == nome) ?? (pedido ? null : ss.FirstOrDefault(s => s.FamilyName == fam && Mede(s)));
    if (t == null) { t = (FamilySymbol)ss.FirstOrDefault(s => !_medida(s, true).IsReadOnly && !_medida(s, false).IsReadOnly)?.Duplicate(nome) ?? throw new Exception("as medidas de " + fam + " são calculadas: escolha outra família"); _log.Add("criou tipo " + fam + " : " + nome); }
    if (pedido && !Mede(t) && Cat(c).OfType<FamilyInstance>().Any(x => x.Symbol.Id == t.Id)) Nota("o tipo " + nome + " passou a " + _num(largCm) + " x " + _num(altCm) + " cm: vale para todas as peças desse tipo");
    if (!Mede(t)) { _medida(t, true).Set(Ft(largCm)); _medida(t, false).Set(Ft(altCm)); }
    if (!t.IsActive) { t.Activate(); doc.Regenerate(); }
    return t;
}
/// tipos carregados: "Categoria | Família : Tipo | L x A cm" (regex na linha toda)
List<string> Tipos(string rx = ".", int max = 60)
{
    var r = new Regex(rx, RegexOptions.IgnoreCase); var o = new List<string>();
    foreach (var s in All<FamilySymbol>()) { var a = _medida(s, true); var h = _medida(s, false); o.Add(s.Category?.Name + " | " + s.FamilyName + " : " + s.Name + (a != null && h != null ? " | " + _num(Cm(a.AsDouble())) + " x " + _num(Cm(h.AsDouble())) : "")); }
    foreach (var t in All<WallType>()) o.Add("Parede | " + t.Name + " | " + _num(Cm(t.Width)));
    foreach (var t in All<FloorType>()) o.Add("Piso | " + t.Name + " | " + _num(Cm(t.GetCompoundStructure()?.GetWidth() ?? 0)));
    foreach (var t in All<TextNoteType>()) o.Add("Texto | " + t.Name);
    foreach (var t in All<DimensionType>()) o.Add("Cota | " + t.StyleType + " | " + t.Name);
    return o.Where(x => r.IsMatch(x)).OrderBy(x => x).Take(max).ToList();
}
/// carrega um .rfa (nada faz se a família já está no modelo); devolve o nome da família
string CarregaFamilia(string rfa)
{
    var n = Path.GetFileNameWithoutExtension(rfa); if (All<Family>().Any(f => f.Name == n)) return n;
    if (!doc.LoadFamily(rfa, out var fam)) throw new Exception("o Revit não carregou " + rfa);
    foreach (var id in fam.GetFamilySymbolIds()) { var s = (FamilySymbol)doc.GetElement(id); if (!s.IsActive) s.Activate(); }
    _log.Add("criou família " + fam.Name); return fam.Name;
}

// ---------------------------------------------------------------- paredes, pisos, aberturas, ambientes
/// parede pelo eixo a→b (cm), do nível nv até o nível topo (ou com altura fixa). tipo = regex; null = genérica com a espessura
Wall UpParede(string k, double ax, double ay, double bx, double by, double espCm, Level nv, Level topo, double alturaCm = 0, string tipo = null, double topoCm = 0)
{
    var t = tipo != null ? Tipo<WallType>(tipo) : TipoParede(espCm); int n = _log.Count;
    var w = UpWall(k, PN(ax, ay, nv), PN(bx, by, nv), nv, _exato(t.Name), topo == null ? alturaCm : 0);
    bool m = false;
    if (topo != null) { m |= _poe(w, BuiltInParameter.WALL_HEIGHT_TYPE, topo.Id); m |= _poe(w, BuiltInParameter.WALL_TOP_OFFSET, Ft(topoCm)); }
    if (m && _log.Count > n && _log[_log.Count - 1] == "manteve " + k) _log[_log.Count - 1] = "ajustou " + k;
    return w;
}
/// piso ou laje pelo contorno, com a espessura; desloc = topo acima (+) ou abaixo (−) do nível
Floor UpPisoEsp(string k, double[] xy, double espCm, Level nv, double deslocCm = 0, bool estrutural = false, string tipo = null)
{
    var t = tipo != null ? Tipo<FloorType>(tipo) : TipoPiso(espCm); var pts = new List<XYZ>();
    for (int i = 0; i + 1 < xy.Length; i += 2) pts.Add(PN(xy[i], xy[i + 1], nv));
    var f = UpFloor(k, pts, nv, _exato(t.Name));
    _poe(f, BuiltInParameter.FLOOR_HEIGHTABOVELEVEL_PARAM, Ft(deslocCm)); _poe(f, BuiltInParameter.FLOOR_PARAM_IS_STRUCTURAL, estrutural ? 1 : 0);
    return f;
}
ViewPlan _plantaDe(ElementId nivel) => Col().OfClass(typeof(ViewPlan)).Cast<ViewPlan>().Where(v => !v.IsTemplate && v.ViewType == ViewType.FloorPlan && v.GenLevel != null && v.GenLevel.Id == nivel).FirstOrDefault();
/// arco do giro da folha, como a planta desenha; null se o símbolo não tem arco
Arc _giro(FamilyInstance fi)
{
    var vp = _plantaDe(fi.LevelId); var o = vp == null ? new Options { DetailLevel = ViewDetailLevel.Fine } : new Options { View = vp };
    Arc melhor = null;
    void Olha(GeometryElement ge) { if (ge == null) return; foreach (var g in ge) { if (g is GeometryInstance gi) Olha(gi.GetInstanceGeometry()); else if (g is Arc a && a.IsBound && Math.Abs(a.Normal.Z) > 0.99 && a.Radius > Ft(25) && (melhor == null || a.Radius > melhor.Radius)) melhor = a; } }
    Olha(fi.get_Geometry(o)); return melhor;
}
/// porta ou janela no ponto da parede mais próximo de p. abre = ponto do lado para onde a folha gira; dobradica = ponto do lado das dobradiças
FamilyInstance UpAbertura(string k, BuiltInCategory c, string parede, double x, double y, double largCm, double altCm, double peitorilCm = 0, string marca = null, string tipo = ".", string nomeTipo = null, double[] abre = null, double[] dobradica = null, string marcaTipo = null)
{
    var w = K(parede) as Wall ?? throw new Exception("parede sem chave '" + parede + "'"); var nv = (Level)doc.GetElement(w.LevelId);
    var sym = TipoMedida(c, largCm, altCm, tipo, nomeTipo); var cv = ((LocationCurve)w.Location).Curve; var p = cv.Project(PN(x, y, nv)).XYZPoint;
    double t = p.DistanceTo(cv.GetEndPoint(0)), folga = Ft(largCm) / 2; if (t < folga || cv.Length - t < folga) throw new Exception("o vão não cabe na parede '" + parede + "' nesse ponto");
    var fi = K(k) as FamilyInstance; bool novo = fi == null, troca = false, m = false;
    if (!novo && fi.Host?.Id != w.Id) { doc.Delete(fi.Id); _idx.Remove(k); fi = null; }
    if (fi == null) { doc.Regenerate(); fi = SK(doc.Create.NewFamilyInstance(p, sym, w, nv, StructuralType.NonStructural), k); troca = !novo; }
    else
    {
        if (fi.GetTypeId() != sym.Id) { fi.Symbol = sym; m = true; }
        var lp = (LocationPoint)fi.Location; if (!_perto(lp.Point.X, p.X) || !_perto(lp.Point.Y, p.Y)) { lp.Point = new XYZ(p.X, p.Y, lp.Point.Z); m = true; }
    }
    if (c == BuiltInCategory.OST_Windows || peitorilCm > 0) m |= _poe(fi, BuiltInParameter.INSTANCE_SILL_HEIGHT_PARAM, Ft(peitorilCm));
    if (marca != null) m |= _poe(fi, BuiltInParameter.ALL_MODEL_MARK, marca);
    if (marcaTipo != null) m |= MarcaTipo(sym, marcaTipo);
    if (abre != null || dobradica != null)
    {
        doc.Regenerate(); var arco = _giro(fi);
        if (arco == null) Nota(k + ": o símbolo não mostra o giro; confira o sentido de abertura na planta");
        else
        {
            var d = (cv.GetEndPoint(1) - cv.GetEndPoint(0)).Normalize(); var n = XYZ.BasisZ.CrossProduct(d);
            if (abre != null && ((arco.Evaluate(0.5, true) - p).DotProduct(n)) * ((PN(abre[0], abre[1], nv) - p).DotProduct(n)) < 0) { fi.flipFacing(); m = true; doc.Regenerate(); arco = _giro(fi); }
            if (dobradica != null && arco != null && ((arco.Center - p).DotProduct(d)) * ((PN(dobradica[0], dobradica[1], nv) - p).DotProduct(d)) < 0) { fi.flipHand(); m = true; }
        }
    }
    if (troca) _log.Add("trocou " + k); else _reg(novo, m, k); return fi;
}
/// une a laje (ou piso) às paredes com o prefixo: a laje corta a parede e a face de cima fica limpa
int UneParedes(string laje, string prefixo)
{
    doc.Regenerate(); var l = K(laje) ?? throw new Exception("sem elemento com a chave " + laje); int n = 0;
    foreach (var k in Ks(prefixo)) if (K(k) is Wall w) { bool ja = JoinGeometryUtils.AreElementsJoined(doc, l, w); Une(l, w); if (!ja) n++; }
    _log.Add((n > 0 ? "ajustou união " : "manteve união ") + laje + " + " + prefixo); return n;
}
/// ambiente no ponto, com nome e número
Room UpAmbiente(string k, double x, double y, string nome, Level nv, string numero = null)
{
    doc.Regenerate(); var r = K(k) as Room; bool novo = r == null, m = false; var p = PN(x, y, nv);
    if (novo) r = SK(doc.Create.NewRoom(nv, new UV(p.X, p.Y)), k);
    else if (r.Location is LocationPoint lp && (!_perto(lp.Point.X, p.X) || !_perto(lp.Point.Y, p.Y))) { lp.Point = new XYZ(p.X, p.Y, lp.Point.Z); m = true; }
    m |= _poe(r, BuiltInParameter.ROOM_NAME, nome); if (numero != null) m |= _poe(r, BuiltInParameter.ROOM_NUMBER, numero);
    doc.Regenerate(); if (r.Area <= 0) Nota("ambiente " + nome + " sem área: o ponto não está fechado por paredes");
    _reg(novo, m, k); return r;
}

// ---------------------------------------------------------------- vistas
/// vista 3D isométrica (azimute de onde o observador olha, 0 = leste, 90 = norte; elevação em graus acima do horizonte)
View3D Up3D(string k, string nome, int escala = 50, double azimute = 300, double elevacao = 30, bool sombreada = true)
{
    var v = K(k) as View3D; bool novo = v == null;
    if (novo)
    {
        v = SK(View3D.CreateIsometric(doc, VFT(ViewFamily.ThreeDimensional).Id), k);
        double a = azimute * Math.PI / 180, e = elevacao * Math.PI / 180;
        var olho = new XYZ(Math.Cos(e) * Math.Cos(a), Math.Cos(e) * Math.Sin(a), Math.Sin(e)); var f = olho.Negate(); var up = f.CrossProduct(XYZ.BasisZ).CrossProduct(f).Normalize();
        v.SetOrientation(new ViewOrientation3D(olho * 100, up, f));
        foreach (var c in new[] { BuiltInCategory.OST_Levels, BuiltInCategory.OST_SectionBox }) { var id = new ElementId(c); if (v.CanCategoryBeHidden(id)) v.SetCategoryHidden(id, true); }
        if (sombreada) v.DisplayStyle = DisplayStyle.ShadingWithEdges;
    }
    bool m = _ajVista(v, nome, 0, null); Solta(v, escala); _reg(novo, m, k); return v;
}
List<Element> _corpo() => Cats(BuiltInCategory.OST_Walls, BuiltInCategory.OST_Floors, BuiltInCategory.OST_Roofs, BuiltInCategory.OST_StructuralColumns, BuiltInCategory.OST_StructuralFraming, BuiltInCategory.OST_Stairs);
/// caixa do modelo em pés (paredes, pisos, telhados, estrutura)
BoundingBoxXYZ _caixa()
{
    doc.Regenerate(); var bs = _corpo().Select(e => e.get_BoundingBox(null)).Where(b => b != null).ToList(); if (bs.Count == 0) throw new Exception("o modelo está vazio: modele antes de criar corte ou fachada");
    return new BoundingBoxXYZ { Min = new XYZ(bs.Min(b => b.Min.X), bs.Min(b => b.Min.Y), bs.Min(b => b.Min.Z)), Max = new XYZ(bs.Max(b => b.Max.X), bs.Max(b => b.Max.Y), bs.Max(b => b.Max.Z)) };
}
/// corte pela linha a→b (cm; a fica à esquerda), alongada para fora do modelo (sobraMm de papel), com a altura do modelo mais a margem em mm de papel
ViewSection UpCorteA(string k, double ax, double ay, double bx, double by, string nome, int escala = 50, double profCm = 300, double margemMm = 12, double sobraMm = 34)
{
    var c = _caixa(); double g = margemMm / 10 * escala; var a = P(ax, ay); var b = P(bx, by); var d = (b - a).Normalize();
    // as pontas saem do modelo o bastante para a marca do corte ficar fora das três linhas de cota
    double folga = Ft(sobraMm / 10 * escala); var cantos = new[] { c.Min, c.Max, new XYZ(c.Min.X, c.Max.Y, 0), new XYZ(c.Max.X, c.Min.Y, 0) }.Select(p => (p - a).DotProduct(d)).ToList();
    var a2 = a + d * Math.Min(0, cantos.Min() - folga); var b2 = a + d * Math.Max(a.DistanceTo(b), cantos.Max() + folga);
    var v = UpCorte(k, a2, b2, Cm(c.Min.Z) - g, Cm(c.Max.Z) + g, profCm, nome, 0); Solta(v, escala); LinhasNivel(v, 4, 24, true); return v;
}
/// fachada vista de fora: lado "sul", "norte", "leste" ou "oeste", já recortada no modelo
ViewSection UpFachada(string k, string lado, string nome, int escala = 50, double margemMm = 12)
{
    double g = lado == "sul" ? 90 : lado == "norte" ? 270 : lado == "leste" ? 180 : lado == "oeste" ? 0 : throw new Exception("lado desconhecido: " + lado);
    var c = _caixa(); var o = (c.Min + c.Max) / 2; var d = new XYZ(Math.Round(Math.Cos(g * Math.PI / 180)), Math.Round(Math.Sin(g * Math.PI / 180)), 0);
    double meio = Math.Abs(d.X) > 0.5 ? (c.Max.X - c.Min.X) / 2 : (c.Max.Y - c.Min.Y) / 2; var p = new XYZ(o.X, o.Y, 0) - d * (meio + Ft(200));
    var pl = Col().OfClass(typeof(ViewPlan)).Cast<ViewPlan>().First(x => !x.IsTemplate && x.ViewType == ViewType.FloorPlan);
    var v = UpElev(k, p, g, nome, 0, pl); Solta(v, escala); Ajusta(v, margemMm); MostraCat(v, false, BuiltInCategory.OST_Sections); LinhasNivel(v, 4, 24, true); return v;
}
/// solta a vista do modelo de vista que o template aplica sozinho (ele trava a escala em 1:100) e põe a escala pedida
void Solta(View v, int escala) { if (v.ViewTemplateId != ElementId.InvalidElementId) v.ViewTemplateId = ElementId.InvalidElementId; if (v.Scale != escala) v.Scale = escala; }
/// planta para prancha: escala livre, corte na altura dada, recortada no modelo, sem as marcas de fachada
ViewPlan UpPlantaA(string k, Level nv, string nome, int escala = 50, double corteCm = 120, double margemMm = 40)
{
    var v = UpPlanta(k, nv, nome, 0); Solta(v, escala); FaixaVista(v, corteCm, Math.Max(corteCm, 230)); MostraCat(v, false, BuiltInCategory.OST_Elev); Ajusta(v, margemMm); return v;
}
/// recorta a vista (planta, corte, elevação) no tamanho do modelo mais a margem, em mm de papel; numa elevação ou corte, alcança o fundo do modelo
void Ajusta(View v, double margemMm = 12)
{
    doc.Regenerate(); var es = _corpo(); if (es.Count == 0) { Nota("nada para enquadrar em " + v.Name); return; }
    var cb = v.CropBox; var inv = cb.Transform.Inverse; double x0 = 1e9, y0 = 1e9, x1 = -1e9, y1 = -1e9, fundo = 0;
    foreach (var e in es)
    {
        var b = e.get_BoundingBox(null); if (b == null) continue;
        foreach (var x in new[] { b.Min.X, b.Max.X }) foreach (var y in new[] { b.Min.Y, b.Max.Y }) foreach (var z in new[] { b.Min.Z, b.Max.Z })
        { var q = inv.OfPoint(new XYZ(x, y, z)); x0 = Math.Min(x0, q.X); x1 = Math.Max(x1, q.X); y0 = Math.Min(y0, q.Y); y1 = Math.Max(y1, q.Y); fundo = Math.Max(fundo, -q.Z); }
    }
    double g = margemMm / 304.8 * v.Scale; var a = new XYZ(x0 - g, y0 - g, cb.Min.Z); var c = new XYZ(x1 + g, y1 + g, cb.Max.Z);
    if (!(v.CropBoxActive && a.IsAlmostEqualTo(cb.Min, 1e-3) && c.IsAlmostEqualTo(cb.Max, 1e-3))) { cb.Min = a; cb.Max = c; v.CropBox = cb; v.CropBoxActive = true; _log.Add("ajustou recorte " + v.Name); }
    v.CropBoxVisible = false;
    if (v.ViewType == ViewType.Elevation) { _poe(v, BuiltInParameter.VIEWER_BOUND_FAR_CLIPPING, 1); _poe(v, BuiltInParameter.VIEWER_BOUND_OFFSET_FAR, fundo + Ft(50)); }
}

// ---------------------------------------------------------------- etiquetas
bool _texto(Func<string> le, IEnumerable<ElementId> tipos, Action<ElementId> troca, Func<string, bool> serve)
{
    doc.Regenerate(); if (serve(le() ?? "")) return true;
    foreach (var t in tipos) { troca(t); doc.Regenerate(); if (serve(le() ?? "")) return true; }
    return false;
}
/// etiqueta de ambiente com nome e área em todos os ambientes do nível da planta
int EtiquetaAmbientes(ViewPlan v)
{
    doc.Regenerate(); int n = 0;
    var ts = Col().OfCategory(BuiltInCategory.OST_RoomTags).OfClass(typeof(FamilySymbol)).Cast<FamilySymbol>().OrderBy(s => Regex.IsMatch(s.FamilyName + s.Name, "área|area", RegexOptions.IgnoreCase) ? 0 : 1).ToList();
    if (ts.Count == 0) throw new Exception("o modelo não tem família de etiqueta de ambiente");
    foreach (var r in Cat(BuiltInCategory.OST_Rooms).Cast<Room>().Where(x => x.LevelId == v.GenLevel.Id && x.Area > 0))
    {
        var k = "etq/" + v.Name + "/" + (KeyOf(r) ?? r.Id.ToString()); if (K(k) != null) { _log.Add("manteve " + k); continue; }
        var p = ((LocationPoint)r.Location).Point; var t = SK(doc.Create.NewRoomTag(new LinkElementId(r.Id), new UV(p.X, p.Y), v.Id), k);
        var m2 = Math.Floor(r.Area * 0.09290304).ToString("0"); var nome = r.get_Parameter(BuiltInParameter.ROOM_NAME).AsString();
        foreach (var s in ts) if (!s.IsActive) s.Activate();
        if (!_texto(() => t.TagText, ts.Select(s => s.Id), id => t.ChangeTypeId(id), x => x.Contains(m2) && x.Contains(nome))) Nota("a etiqueta do ambiente " + nome + " não mostra nome e área: '" + (t.TagText ?? "") + "'");
        _log.Add("criou " + k); n++;
    }
    AArrumar(v); return n;
}
/// etiqueta com a marca em cada porta e janela do nível da planta, fora da parede (do lado contrário ao giro), a mm de papel dela; no fecho, sai de cima do que encostar.
/// porTipo = mostra a marca do TIPO (peça sem marca própria também cai nela)
int EtiquetaAberturas(ViewPlan v, double mm = 5, bool porTipo = false)
{
    doc.Regenerate(); int n = 0;
    foreach (var (c, ct) in new[] { (BuiltInCategory.OST_Doors, BuiltInCategory.OST_DoorTags), (BuiltInCategory.OST_Windows, BuiltInCategory.OST_WindowTags) })
    {
        var ts = Col().OfCategory(ct).OfClass(typeof(FamilySymbol)).Cast<FamilySymbol>().ToList(); foreach (var s in ts) if (!s.IsActive) s.Activate(); ElementId serviu = null;
        foreach (var fi in Cat(c).Cast<FamilyInstance>().Where(x => x.LevelId == v.GenLevel.Id && x.Host is Wall))
        {
            var marca = fi.get_Parameter(BuiltInParameter.ALL_MODEL_MARK)?.AsString() ?? ""; var mt = fi.Symbol.get_Parameter(BuiltInParameter.ALL_MODEL_TYPE_MARK)?.AsString() ?? ""; bool tipo = porTipo || marca == ""; if (tipo) marca = mt; var k = "etq/" + v.Name + "/" + (KeyOf(fi) ?? fi.Id.ToString());
            if (K(k) is IndependentTag velha && velha.TagText != marca && ts.Count > 0) { doc.Delete(velha.Id); _idx.Remove(k); }
            if (K(k) != null) { _log.Add("manteve " + k); continue; }
            if (marca == "") { Nota("sem marca para etiquetar: " + (KeyOf(fi) ?? fi.Id.ToString())); continue; }
            var w = (Wall)fi.Host; var p = ((LocationPoint)fi.Location).Point; var nor = w.Orientation; var g = _giro(fi);
            if (g != null && (g.Evaluate(0.5, true) - p).DotProduct(nor) > 0) nor = nor.Negate();
            var q = p + nor * (w.Width / 2 + mm / 304.8 * v.Scale); IndependentTag t = null;
            if (ts.Count > 0)
            {
                var ordem = ts.OrderBy(s => s.Id == serviu ? 0 : Regex.IsMatch(s.FamilyName, tipo ? "marca de tipo" : "- marca$") ? 1 : 2).Select(s => s.Id).ToList(); bool Mostra(string x) => x == marca;
                t = Tag(v, fi, q); t.TagHeadPosition = q; if (serviu != null && t.GetTypeId() != serviu) t.ChangeTypeId(serviu);
                bool foi = _texto(() => t.TagText, ordem, id => t.ChangeTypeId(id), Mostra);
                if (!foi && !tipo && Cat(c).OfType<FamilyInstance>().Where(x => x.Symbol.Id == fi.Symbol.Id).Select(x => x.get_Parameter(BuiltInParameter.ALL_MODEL_MARK)?.AsString() ?? "").Distinct().Count() == 1)
                {   // só há etiqueta que mostra a marca de tipo: vale quando o tipo tem uma marca só
                    MarcaTipo(fi.Symbol, marca); foi = _texto(() => t.TagText, ordem, id => t.ChangeTypeId(id), Mostra);
                }
                if (foi) serviu = t.GetTypeId(); else { doc.Delete(t.Id); t = null; }
            }
            if (t != null) { t.HasLeader = false; t.TagHeadPosition = q; SK(t, k); _log.Add("criou " + k); }
            else { UpTexto(k, v, q, marca, TipoTexto(2.5), 0, HorizontalTextAlignment.Center); Nota("nenhuma etiqueta de " + c + " mostra a marca: " + marca + " foi como texto"); }
            n++;
        }
    }
    AArrumar(v); return n;
}
/// nome (regex exato) do tipo de texto com a altura em mm; cria a partir do padrão
string TipoTexto(double mm, bool negrito = false)
{
    var nome = "Texto " + _num(mm) + " mm" + (negrito ? " negrito" : ""); var t = All<TextNoteType>().FirstOrDefault(x => x.Name == nome);
    if (t == null)
    {
        t = (TextNoteType)((TextNoteType)doc.GetElement(doc.GetDefaultElementTypeId(ElementTypeGroup.TextNoteType))).Duplicate(nome);
        t.get_Parameter(BuiltInParameter.TEXT_SIZE).Set(mm / 304.8); _poe(t, BuiltInParameter.TEXT_STYLE_BOLD, negrito ? 1 : 0); _poe(t, BuiltInParameter.TEXT_BACKGROUND, 1); _poe(t, BuiltInParameter.TEXT_BOX_VISIBILITY, 0);
    }
    return _exato(nome);
}

// ---------------------------------------------------------------- cotas
/// tipo de cota linear nas unidades do projeto, texto em mm; cria a partir do padrão
string TipoCota(double mm = 2)
{
    var nome = "Cota " + _num(mm) + " mm"; if (All<DimensionType>().Any(x => x.Name == nome)) return _exato(nome);
    var b = doc.GetElement(doc.GetDefaultElementTypeId(ElementTypeGroup.LinearDimensionType)) as DimensionType ?? All<DimensionType>().First(x => x.StyleType == DimensionStyleType.Linear && x.Name != "");
    var t = (DimensionType)b.Duplicate(nome); _poe(t, BuiltInParameter.TEXT_SIZE, mm / 304.8);
    // guia reta, e só quando o número sai de entre as linhas de chamada
    _poe(t, BuiltInParameter.DIM_LEADER_DISPLAY_CONDITION, 1); _poe(t, BuiltInParameter.DIM_LEADER_TYPE, 0);
    try { t.SetUnitsFormatOptions(new FormatOptions()); } catch (Exception ex) { Nota("cota: unidade do tipo mantida (" + ex.Message + ")"); }
    return _exato(nome);
}
/// cota com chave: mantém se as referências e a linha são as mesmas; senão troca só ela
Dimension UpCota(string k, View v, IList<Reference> refs, XYZ a, XYZ b, string tipo = null)
{
    if (v is ViewSection) { var o = v.Origin; var nn = v.ViewDirection; a = a - nn * (a - o).DotProduct(nn); b = b - nn * (b - o).DotProduct(nn); }
    string Assina(IEnumerable<Reference> rs) => string.Join(",", rs.Select(r => r.ElementId.Value).OrderBy(x => x));
    var d = K(k) as Dimension; bool havia = d != null;
    if (havia)
    {
        var l = d.Curve as Line; var dir = (b - a).Normalize(); var w = a - l.Origin; double fora = (w - l.Direction * w.DotProduct(l.Direction)).GetLength();
        if (Assina(d.References.Cast<Reference>()) == Assina(refs) && fora < 1e-3 && Math.Abs(l.Direction.DotProduct(dir)) > 0.9999) { _log.Add("manteve " + k); return d; }
        doc.Delete(d.Id); _idx.Remove(k);
    }
    d = SK(Cota(v, refs, a, b, tipo ?? TipoCota()), k); _log.Add((havia ? "trocou " : "criou ") + k); AArrumar(v); return d;
}
class _Par { public Wall w; public bool horiz; public double eixo, meia, ini, fim; public List<(Reference r, double pos)> faces = new List<(Reference, double)>(); }
// paredes ortogonais do nível com as duas faces como referência (pés)
List<_Par> _paredes(ElementId nivel)
{
    var o = new List<_Par>();
    foreach (var w in Cat(BuiltInCategory.OST_Walls).OfType<Wall>().Where(x => x.LevelId == nivel && x.Location is LocationCurve))
    {
        var c = ((LocationCurve)w.Location).Curve; if (!(c is Line)) continue; var p = c.GetEndPoint(0); var q = c.GetEndPoint(1); bool h = _perto(p.Y, q.Y, 1e-3), vv = _perto(p.X, q.X, 1e-3);
        if (!h && !vv) { Nota("parede inclinada fora da cota automática: " + (KeyOf(w) ?? w.Id.ToString())); continue; }
        var x = new _Par { w = w, horiz = h, eixo = h ? p.Y : p.X, meia = w.Width / 2, ini = h ? Math.Min(p.X, q.X) : Math.Min(p.Y, q.Y), fim = h ? Math.Max(p.X, q.X) : Math.Max(p.Y, q.Y) };
        foreach (var r in FacesParede(w)) if (w.GetGeometryObjectFromReference(r) is PlanarFace f) x.faces.Add((r, h ? f.Origin.Y : f.Origin.X));
        o.Add(x);
    }
    return o;
}
List<Reference> _semRepetir(IEnumerable<(Reference r, double pos)> fs) { var o = new List<Reference>(); double u = double.NaN; foreach (var f in fs.OrderBy(x => x.pos)) { if (!double.IsNaN(u) && Math.Abs(f.pos - u) < 1e-3) continue; o.Add(f.r); u = f.pos; } return o; }
/// cotas por fora da planta, de dentro para fora: vãos, paredes e total. lado: "sul", "norte", "leste", "oeste"; distâncias em mm de papel
int CotasExternas(ViewPlan v, string lado, string linhas = "vaos,paredes,total", double mm1 = 15, double passo = 7)
{
    doc.Regenerate(); bool h = lado == "sul" || lado == "norte", menor = lado == "sul" || lado == "oeste"; if (!h && lado != "leste" && lado != "oeste") throw new Exception("lado desconhecido: " + lado);
    var ps = _paredes(v.GenLevel.Id); var lados = ps.Where(p => p.horiz == h).ToList(); var perp = ps.Where(p => p.horiz != h).ToList();
    if (lados.Count == 0 || perp.Count == 0) throw new Exception("a planta " + v.Name + " não tem paredes nos dois sentidos");
    double borda = menor ? lados.Min(p => p.eixo - p.meia) : lados.Max(p => p.eixo + p.meia);
    var frente = lados.Where(p => _perto(menor ? p.eixo - p.meia : p.eixo + p.meia, borda, 2e-3)).ToList(); double dentro = frente.Max(p => p.meia * 2);
    var faces = perp.SelectMany(p => p.faces).OrderBy(f => f.pos).ToList(); var ext = new[] { faces.First(), faces.Last() };
    var tocam = perp.Where(p => menor ? p.ini <= borda + dentro + 0.05 : p.fim >= borda - dentro - 0.05).SelectMany(p => p.faces).ToList();
    var vaos = new List<Reference>();
    foreach (var fi in Cats(BuiltInCategory.OST_Doors, BuiltInCategory.OST_Windows).OfType<FamilyInstance>().Where(x => x.Host != null && frente.Any(p => p.w.Id == x.Host.Id)))
    { var l = fi.GetReferences(FamilyInstanceReferenceType.Left); var r = fi.GetReferences(FamilyInstanceReferenceType.Right); if (l.Count > 0 && r.Count > 0) { vaos.Add(l[0]); vaos.Add(r[0]); } else Nota("vão sem referência de lado: " + KeyOf(fi)); }
    int n = 0; double z = v.GenLevel.Elevation, esc = v.Scale / 304.8;
    // calçada ou piso que passa da parede: a primeira linha começa 6 mm depois dele
    double alem = Cat(BuiltInCategory.OST_Floors).OfType<Floor>().Where(f => f.LevelId == v.GenLevel.Id).Select(f => f.get_BoundingBox(null)).Where(b => b != null).Select(b => menor ? borda - (h ? b.Min.Y : b.Min.X) : (h ? b.Max.Y : b.Max.X) - borda).DefaultIfEmpty(0).Max();
    if (alem > 1e-3) mm1 = Math.Max(mm1, alem / esc + 6);
    void Linha(string nome, IList<Reference> refs)
    {
        double t = borda + (menor ? -1 : 1) * (mm1 + passo * n) * esc; double i = faces.First().pos, f = faces.Last().pos;
        UpCota("cota/" + v.Name + "/" + lado + "/" + nome, v, refs, h ? new XYZ(i, t, z) : new XYZ(t, i, z), h ? new XYZ(f, t, z) : new XYZ(t, f, z)); n++;
    }
    if (linhas.Contains("vaos") && vaos.Count > 0) Linha("vaos", new[] { ext[0].r }.Concat(vaos).Concat(new[] { ext[1].r }).ToList());
    var par = _semRepetir(tocam); if (linhas.Contains("paredes") && par.Count > 2) Linha("paredes", par);
    if (linhas.Contains("total")) Linha("total", ext.Select(e => e.r).ToList());
    return n;
}
/// cota livre entre as duas faces de parede que cercam o ponto; dir "x" ou "y"; a linha passa pelo ponto
Dimension CotaLivre(string k, ViewPlan v, double x, double y, string dir)
{
    doc.Regenerate(); bool h = dir == "x"; double c = Ft(h ? x : y), t = Ft(h ? y : x), z = v.GenLevel.Elevation;
    var fs = _paredes(v.GenLevel.Id).Where(p => p.horiz != h && p.ini - 0.01 <= t && t <= p.fim + 0.01).SelectMany(p => p.faces).ToList();
    var a = fs.Where(f => f.pos < c).OrderByDescending(f => f.pos).Take(1).ToList(); var b = fs.Where(f => f.pos > c).OrderBy(f => f.pos).Take(1).ToList();
    if (a.Count == 0 || b.Count == 0) throw new Exception("não há parede dos dois lados do ponto");
    return UpCota(k, v, new List<Reference> { a[0].r, b[0].r }, h ? new XYZ(a[0].pos, t, z) : new XYZ(t, a[0].pos, z), h ? new XYZ(b[0].pos, t, z) : new XYZ(t, b[0].pos, z));
}
/// largura e comprimento livres de cada ambiente do nível; fx e fy = posição da linha dentro do ambiente (0 a 1): fy para a cota em x, fx para a cota em y
int CotasInternas(ViewPlan v, double fx = 0.1, double fy = 0.88)
{
    doc.Regenerate(); int n = 0;
    foreach (var r in Cat(BuiltInCategory.OST_Rooms).Cast<Room>().Where(q => q.LevelId == v.GenLevel.Id && q.Area > 0))
    {
        var b = r.get_BoundingBox(null); var k = "cota/" + v.Name + "/" + (KeyOf(r) ?? r.Id.ToString()); var p = ((LocationPoint)r.Location).Point;
        // a linha nunca fica a menos de 7 mm de papel da parede, para o número não cair em cima dela
        double e = 7 / 304.8 * v.Scale; double Entre(double m, double M, double f) => M - m < 2 * e ? (m + M) / 2 : Math.Min(M - e, Math.Max(m + e, m + (M - m) * f));
        CotaLivre(k + "/x", v, Cm(p.X), Cm(Entre(b.Min.Y, b.Max.Y, fy)), "x"); CotaLivre(k + "/y", v, Cm(Entre(b.Min.X, b.Max.X, fx)), Cm(p.Y), "y"); n += 2;
    }
    return n;
}
Reference _faceH(Element e, bool topo) { var h = e as HostObject ?? throw new Exception("não é piso nem laje: " + e?.Name); var fs = topo ? HostObjectUtils.GetTopFaces(h) : HostObjectUtils.GetBottomFaces(h); return fs.Count > 0 ? fs[0] : throw new Exception("sem face horizontal: " + KeyOf(e)); }
double _zFace(Element e, Reference r) => ((PlanarFace)e.GetGeometryObjectFromReference(r)).Origin.Z;
/// o ponto da planta cai na face de cima do piso (e não no furo dele)
bool _cobre(Floor f, XYZ p) { try { var g = (PlanarFace)f.GetGeometryObjectFromReference(_faceH(f, true)); return g.Project(new XYZ(p.X, p.Y, g.Origin.Z)) != null; } catch { return true; } }
/// num corte, no ponto (x, y): cota de pé-direito (topo do piso até o fundo da laje) e cota de nível nas duas faces. niveis = false tira as de nível
void CotaCorte(string k, ViewSection v, double x, double y, bool niveis = true)
{
    doc.Regenerate(); var p = new XYZ(Ft(x), Ft(y), 0); var o = v.Origin; var nn = v.ViewDirection; p = p - nn * (p - o).DotProduct(nn); double meio = (v.CropBox.Transform.OfPoint(v.CropBox.Min).Z + v.CropBox.Transform.OfPoint(v.CropBox.Max).Z) / 2;
    var ls = Cat(BuiltInCategory.OST_Floors).OfType<Floor>().Select(f => (f, b: f.get_BoundingBox(null))).Where(q => q.b != null && q.b.Min.X <= p.X && p.X <= q.b.Max.X && q.b.Min.Y <= p.Y && p.Y <= q.b.Max.Y && _cobre(q.f, p)).ToList();
    var baixo = ls.Where(q => q.b.Max.Z < meio).OrderByDescending(q => q.b.Max.Z).Select(q => q.f).FirstOrDefault(); var alto = ls.Where(q => q.b.Min.Z > meio).OrderBy(q => q.b.Min.Z).Select(q => q.f).FirstOrDefault();
    if (baixo == null || alto == null) throw new Exception("não achei piso e laje nesse ponto");
    var ra = _faceH(baixo, true); var rb = _faceH(alto, false); double za = _zFace(baixo, ra), zb = _zFace(alto, rb);
    UpCota(k + "/pe-direito", v, new List<Reference> { ra, rb }, new XYZ(p.X, p.Y, za), new XYZ(p.X, p.Y, zb));
    if (!niveis) return;
    var dir = v.RightDirection; double e = v.Scale / 304.8; int i = 0;
    foreach (var (el, topo) in new[] { (baixo, true), (alto, true) })
    {
        var kk = k + "/nivel-" + (i++ == 0 ? "piso" : "laje"); if (K(kk) != null) { _log.Add("manteve " + kk); continue; }
        var r = _faceH(el, topo); var q = new XYZ(p.X, p.Y, _zFace(el, r)) + dir * (12 * e);
        try { SK(CotaNivel(v, r, q, q + new XYZ(0, 0, 4 * e) + dir * (4 * e)), kk); _log.Add("criou " + kk); } catch (Exception ex) { Nota(kk + ": o Revit não pôs a cota de nível (" + ex.Message + ")"); }
    }
}

// ---------------------------------------------------------------- folha
/// família de margem com o formato (A1 a A4), feita do modelo de família do Revit; margem esquerda 20 mm, demais 10 mm; quadro do carimbo 180 × 50 mm
string UpMargem(string formato)
{
    var nome = "Margem " + formato; if (All<Family>().Any(f => f.Name == nome)) return nome;
    var raiz = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.CommonApplicationData), @"Autodesk\RVT " + app.VersionNumber + @"\Family Templates");
    var rft = Directory.GetFiles(raiz, formato + " m*tric*.rft", SearchOption.AllDirectories).OrderBy(f => f.Contains("Portuguese") ? 0 : 1).FirstOrDefault() ?? throw new Exception("sem modelo de margem " + formato + " em " + raiz);
    var fd = app.NewFamilyDocument(rft); string rfa;
    try
    {
        using (var t = new Transaction(fd, "margem"))
        {
            t.Start(); var vs = new FilteredElementCollector(fd).OfClass(typeof(ViewSheet)).Cast<View>().First();
            var cs = new FilteredElementCollector(fd).OfClass(typeof(CurveElement)).Cast<CurveElement>().Select(c => c.GeometryCurve).Where(c => c.IsBound).SelectMany(c => new[] { c.GetEndPoint(0), c.GetEndPoint(1) }).ToList();
            double x0 = cs.Min(p => p.X), y0 = cs.Min(p => p.Y), x1 = cs.Max(p => p.X), y1 = cs.Max(p => p.Y), u = 1 / 304.8;
            void L(double ax, double ay, double bx, double by) => fd.FamilyCreate.NewDetailCurve(vs, Line.CreateBound(new XYZ(ax, ay, 0), new XYZ(bx, by, 0)));
            double a = x0 + 20 * u, b = y0 + 10 * u, c1 = x1 - 10 * u, d = y1 - 10 * u; L(a, b, c1, b); L(c1, b, c1, d); L(c1, d, a, d); L(a, d, a, b);
            double q = c1 - 180 * u; L(q, b, q, b + 50 * u); L(q, b + 50 * u, c1, b + 50 * u);
            foreach (var yy in new[] { 12.0, 24.0, 36.0 }) L(q, b + yy * u, c1, b + yy * u);
            foreach (var xx in new[] { 60.0, 120.0 }) L(q + xx * u, b, q + xx * u, b + 24 * u);
            t.Commit();
        }
        var pasta = Path.Combine(Path.GetTempPath(), "revit_live", Guid.NewGuid().ToString("N")); Directory.CreateDirectory(pasta); rfa = Path.Combine(pasta, nome + ".rfa");
        fd.SaveAs(rfa, new SaveAsOptions { OverwriteExistingFile = true });
    }
    finally { fd.Close(false); }
    return CarregaFamilia(rfa);
}
/// folha no formato pedido: usa a margem do modelo com esse formato no nome; sem ela, faz a própria (UpMargem). margem = regex de "Família : Tipo"
ViewSheet UpFolhaF(string k, string numero, string nome, string formato = "A2", string margem = null)
{
    if (margem == null)
    {
        var r = new Regex(@"\b" + formato + @"\b", RegexOptions.IgnoreCase);
        var s = Col().OfCategory(BuiltInCategory.OST_TitleBlocks).OfClass(typeof(FamilySymbol)).Cast<FamilySymbol>().FirstOrDefault(x => r.IsMatch(x.FamilyName + " : " + x.Name));
        margem = s != null ? _exato(s.FamilyName + " : " + s.Name) : "^" + Regex.Escape(UpMargem(formato)) + " : ";
    }
    var f = UpFolha(k, numero, nome, margem); doc.Regenerate(); return f;
}
XYZ _origem(ViewSheet s) => new XYZ(s.Outline.Min.U, s.Outline.Min.V, 0);
/// põe a vista na folha: centro em mm a partir do canto inferior esquerdo do papel (tabela: canto superior esquerdo)
void Poe(ViewSheet s, View v, double xmm, double ymm) 
{
    var o = _origem(s); double x = xmm / 304.8 + o.X, y = ymm / 304.8 + o.Y;
    // o centro que o Revit devolve traz uma altura Z: compara só na folha, senão toda repetição diria que ajustou
    var vp = s.GetAllViewports().Select(i => (Viewport)doc.GetElement(i)).FirstOrDefault(q => q.ViewId == v.Id);
    if (vp != null) { var c = vp.GetBoxCenter(); if (_perto(c.X, x) && _perto(c.Y, y)) { _log.Add("manteve viewport " + v.Name); return; } }
    PoeVista(s, v, x * 304.8, y * 304.8);
}
/// carimbo no quadro da UpMargem: obra (linha de cima), título, e as seis células; textos com chave
void Carimbo(string k, ViewSheet s, string obra, string titulo, string folha, string rev, string escala, string data, string autor, string formato)
{
    var o = _origem(s); double w = (s.Outline.Max.U - s.Outline.Min.U) * 304.8; double q = w - 10 - 180, b = 10;
    void T(string id, double x, double y, string txt, double mm, bool neg) => UpTexto(k + "/" + id, s, o + Mm(q + x, b + y), txt, TipoTexto(mm, neg));
    void C(string id, double x, double y, string rot, string val, double mm = 3) { if (string.IsNullOrEmpty(val)) return; T(id + "-r", x + 1.5, y + 11.2, rot, 1.5, false); T(id, x + 3, y + 7.5, val, mm, true); }
    C("obra", 0, 37, "OBRA", obra, 4); C("titulo", 0, 24, "TÍTULO", titulo, 4);
    C("folha", 0, 12, "FOLHA", folha); C("rev", 60, 12, "REVISÃO", rev); C("escala", 120, 12, "ESCALA", escala);
    C("data", 0, 0, "DATA", data); C("autor", 60, 0, "RESPONSÁVEL", autor); C("formato", 120, 0, "FORMATO", formato);
}
/// revisão do projeto posta na folha (descrição e data)
void UpRevisao(ViewSheet s, string descricao, string data)
{
    var r = All<Revision>().FirstOrDefault(x => x.Description == descricao) ?? All<Revision>().FirstOrDefault(x => string.IsNullOrEmpty(x.Description) || x.Description == "Revisão 1" || x.Description == "Revision 1") ?? Revision.Create(doc);
    if (r.Description != descricao) r.Description = descricao; if (r.RevisionDate != data) r.RevisionDate = data;
    var ids = s.GetAdditionalRevisionIds(); if (!ids.Contains(r.Id)) { ids.Add(r.Id); s.SetAdditionalRevisionIds(ids); }
}
/// o que está na folha: retângulo de cada vista e tabela em mm (canto inferior esquerdo = 0,0), com SOBREPOE e FORA quando houver
List<string> ConfereFolha(ViewSheet s)
{
    var o = _origem(s); double W = (s.Outline.Max.U - s.Outline.Min.U) * 304.8, H = (s.Outline.Max.V - s.Outline.Min.V) * 304.8; var q = new List<(string n, double x0, double y0, double x1, double y1)>();
    void Add(string n, XYZ a, XYZ b) => q.Add((n, (a.X - o.X) * 304.8, (a.Y - o.Y) * 304.8, (b.X - o.X) * 304.8, (b.Y - o.Y) * 304.8));
    foreach (var id in s.GetAllViewports()) { var vp = (Viewport)doc.GetElement(id); var c = vp.GetBoxOutline(); var n = doc.GetElement(vp.ViewId).Name; Add(n, c.MinimumPoint, c.MaximumPoint);
        var l = vp.GetLabelOutline(); if (l != null && !l.IsEmpty) Add("título " + n, l.MinimumPoint, l.MaximumPoint); }
    foreach (var t in Col().OfClass(typeof(ScheduleSheetInstance)).Cast<ScheduleSheetInstance>().Where(x => x.OwnerViewId == s.Id && !x.IsTitleblockRevisionSchedule)) { var bb = t.get_BoundingBox(s); if (bb != null) Add(doc.GetElement(t.ScheduleId).Name, bb.Min, bb.Max); }
    var r = new List<string> { s.SheetNumber + ": papel " + Math.Round(W) + " x " + Math.Round(H) };
    foreach (var a in q)
    {
        var x = a.n + ": " + Math.Round(a.x0) + "," + Math.Round(a.y0) + " a " + Math.Round(a.x1) + "," + Math.Round(a.y1);
        if (a.x0 < 20 || a.y0 < 10 || a.x1 > W - 10 || a.y1 > H - 10) x += " FORA DA MARGEM";
        foreach (var b in q) if (b.n != a.n && a.n != "título " + b.n && b.n != "título " + a.n && a.x0 < b.x1 - 0.5 && b.x0 < a.x1 - 0.5 && a.y0 < b.y1 - 0.5 && b.y0 < a.y1 - 0.5) x += " SOBREPOE " + b.n;
        if (a.x1 > W - 190 && a.y0 < 60) x += " SOBREPOE carimbo";
        r.Add(x);
    }
    return r;
}

// ---------------------------------------------------------------- tabelas e quantidades
/// formato do campo da tabela: unidade "m", "cm", "mm" ou "m2" e nº de casas
void FormataCampo(ViewSchedule vs, string campo, string unidade, int casas = 2)
{
    var d = vs.Definition; var f = d.GetFieldOrder().Select(i => d.GetField(i)).FirstOrDefault(x => x.GetName() == campo) ?? throw new Exception("campo fora da tabela: " + campo);
    var u = unidade == "m2" ? UnitTypeId.SquareMeters : unidade == "mm" ? UnitTypeId.Millimeters : unidade == "cm" ? UnitTypeId.Centimeters : UnitTypeId.Meters;
    f.SetFormatOptions(new FormatOptions(u) { Accuracy = Math.Pow(10, -casas) });
}
/// tabela com os campos que existirem, na ordem dada; "A|B" = o primeiro nome disponível; o que faltar vira nota
ViewSchedule UpTabelaF(string k, BuiltInCategory c, string nome, string[] campos, string[] ordem = null, bool itemizar = false, string[] totais = null, bool totalGeral = false)
{
    var vs = K(k) as ViewSchedule; if (vs == null) { vs = SK(ViewSchedule.CreateSchedule(doc, new ElementId(c)), k); _log.Add("criou " + k); }
    var disp = new HashSet<string>(CamposDisponiveis(vs)); string Acha(string q) { var a = q.Split('|').FirstOrDefault(disp.Contains); if (a == null) Nota("tabela " + nome + ": campo não disponível " + q); return a; }
    string[] Lista(string[] q) => (q ?? new string[0]).Select(Acha).Where(a => a != null).ToArray();
    return UpTabela(k, c, nome, Lista(campos), Lista(ordem), itemizar, Lista(totais), totalGeral);
}
/// tabela de ambientes: nome e área
ViewSchedule TabelaAmbientes(string k, string nome = "AMBIENTES")
{
    var vs = UpTabelaF(k, BuiltInCategory.OST_Rooms, nome, new[] { "Nome|Name", "Área|Area" }, new[] { "Nome|Name" }, true, new[] { "Área|Area" }, true);
    foreach (var c in new[] { "Área", "Area" }) if (vs.Definition.GetFieldOrder().Any(i => vs.Definition.GetField(i).GetName() == c)) FormataCampo(vs, c, "m2"); return vs;
}
/// tabela de portas ou de janelas: marca, tipo, largura, altura e quantidade
ViewSchedule TabelaEsquadrias(string k, BuiltInCategory c, string nome, bool porMarca = true)
{
    var campos = porMarca ? new[] { "Marca|Mark", "Tipo|Type", "Largura|Width", "Altura|Height", "Contagem|Count" } : new[] { "Marca de tipo|Marca do tipo|Type Mark", "Largura|Width", "Altura|Height", "Contagem|Count" };
    var vs = UpTabelaF(k, c, nome, campos, new[] { campos[0] }, false); var d = vs.Definition;
    foreach (var i in d.GetFieldOrder()) { var f = d.GetField(i); if (Regex.IsMatch(f.GetName(), "^(Largura|Altura|Width|Height)$")) FormataCampo(vs, f.GetName(), "m"); f.SheetColumnWidth = (Regex.IsMatch(f.GetName(), "^(Tipo|Type)$") ? 38 : 25) / 304.8; }
    return vs;
}
/// quantidades do modelo: linhas [grupo, item, quantidade, unidade]
List<object[]> Quantidades()
{
    if (doc.IsModifiable) doc.Regenerate(); var o = new List<object[]>(); double M(Element e, BuiltInParameter p, double f) => (e.get_Parameter(p)?.AsDouble() ?? 0) * f; const double m1 = 0.3048, m2 = 0.09290304;
    foreach (var g in Cat(BuiltInCategory.OST_Walls).OfType<Wall>().GroupBy(w => w.WallType.Name).OrderBy(g => g.Key))
    { o.Add(new object[] { "Parede", g.Key + " - comprimento", Math.Round(g.Sum(w => M(w, BuiltInParameter.CURVE_ELEM_LENGTH, m1)), 3), "m" }); o.Add(new object[] { "Parede", g.Key + " - área", Math.Round(g.Sum(w => M(w, BuiltInParameter.HOST_AREA_COMPUTED, m2)), 3), "m²" }); }
    foreach (var f in Cat(BuiltInCategory.OST_Floors).OfType<Floor>().OrderBy(f => KeyOf(f))) o.Add(new object[] { "Piso e laje", (KeyOf(f) ?? "sem chave") + " (" + f.FloorType.Name + ")", Math.Round(M(f, BuiltInParameter.HOST_AREA_COMPUTED, m2), 3), "m²" });
    foreach (var (c, n) in new[] { (BuiltInCategory.OST_Doors, "Porta"), (BuiltInCategory.OST_Windows, "Janela") })
        foreach (var g in Cat(c).OfType<FamilyInstance>().GroupBy(x => x.Symbol.FamilyName + " : " + x.Name).OrderBy(g => g.Key))
            o.Add(new object[] { n, g.Key + " (" + string.Join(", ", g.Select(x => { var q = x.get_Parameter(BuiltInParameter.ALL_MODEL_MARK)?.AsString(); return string.IsNullOrEmpty(q) ? x.Symbol.get_Parameter(BuiltInParameter.ALL_MODEL_TYPE_MARK)?.AsString() : q; }).Where(x => !string.IsNullOrEmpty(x)).Distinct().OrderBy(x => x)) + ")", g.Count(), "un" });
    foreach (var r in Cat(BuiltInCategory.OST_Rooms).Cast<Room>().OrderBy(r => r.Number)) o.Add(new object[] { "Ambiente", r.get_Parameter(BuiltInParameter.ROOM_NAME).AsString(), Math.Round(r.Area * m2, 3), "m²" });
    return o;
}
