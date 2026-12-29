# c3d/rotulos.py - cota escrita sobre as curvas mestras: rótulos do Civil 3D, ligados à superfície (mudou a superfície, muda a cota).
# usa comum.py
# Argumentos: superficie; mestra (intervalo, padrão 2.5: o mesmo do estilo); escala (da vista que mostra a planta, 250 = 1:250);
#   altura (mm da folha, padrão 2.5); casas (padrão 2); distancia (mm da folha entre dois rótulos da mesma curva, padrão 70);
#   camada (padrão ROTULOS-CURVAS); cor; evita ('x0,y0,x1,y1;...', caixas em que não se escreve);
#   modo = rotulo (padrão) ou texto (textos soltos, que NÃO acompanham a superfície).
# O lugar é escolhido aqui: trecho mais reto da curva, longe de linhas, textos e cotas que já estão no Model.
# Se o rótulo do Civil 3D não sair com a cota certa, são apagados e escritos como texto, e a linha @@ROTULOS diz.
ESCREVE = True


def lugares(ps, fechada, meia, passo, distancia, ocupado, larg, alt, limite, sobre=None):
    """[(x, y, giro)] nos trechos mais retos da curva, a "distancia" um do outro.
    sobre(x, y) diz se o ponto está na superfície: a caixa do rótulo tem de caber inteira nela. Curva que corre
    pela borda (cota mínima ou máxima do terreno) fica sem lugar: ali o Civil 3D não gera o rótulo da cota máxima."""
    if fechada and ps[0] != ps[-1]:
        ps = ps + [ps[0]]
    ac = [0.0]
    for a, b in zip(ps, ps[1:]):
        ac.append(ac[-1] + math.hypot(b[0] - a[0], b[1] - a[1]))
    total = ac[-1]
    if total < larg * 1.6:
        return []

    def em(d):
        d = d % total if fechada else min(max(d, 0.0), total)
        lo, hi = 0, len(ac) - 1
        while hi - lo > 1:
            m = (lo + hi) // 2
            lo, hi = (m, hi) if ac[m] <= d else (lo, m)
        t = (d - ac[lo]) / ((ac[hi] - ac[lo]) or 1.0)
        return ps[lo][0] + t * (ps[hi][0] - ps[lo][0]), ps[lo][1] + t * (ps[hi][1] - ps[lo][1])

    cand, d = [], 0.0 if fechada else meia * 1.5
    while d <= (total if fechada else total - meia * 1.5):
        a, b, p = em(d - meia), em(d + meia), em(d)
        c = math.hypot(b[0] - a[0], b[1] - a[1])
        if c > meia:
            ux, uy = (b[0] - a[0]) / c, (b[1] - a[1]) / c
            desvio = max(abs((q[0] - p[0]) * uy - (q[1] - p[1]) * ux) for q in (em(d + meia * f) for f in (-1, -0.7, -0.35, 0.35, 0.7, 1)))
            g = math.atan2(uy, ux)
            if abs(g) > math.pi / 2 + 0.01:
                g -= math.copysign(math.pi, g)
            dentro = limite[0] + meia < p[0] < limite[2] - meia and limite[1] + meia < p[1] < limite[3] - meia
            if dentro and desvio < alt * 0.45 and ocupado.batidas(p[0], p[1], larg, alt, g) == 0:
                cand.append((desvio + alt * 0.1 * abs(g), d, p[0], p[1], g))
        d += passo
    def cabe(x, y, g):                          # os quatro cantos da caixa do rótulo, na superfície
        ux, uy = math.cos(g), math.sin(g)
        return all(sobre(x + i * meia * ux - j * alt * 0.5 * uy, y + i * meia * uy + j * alt * 0.5 * ux) for i in (-1, 1) for j in (-1, 1))

    r = []
    for x in sorted(cand):
        if all(min(abs(x[1] - y[1]), total - abs(x[1] - y[1]) if fechada else 1e99) > distancia for y in r):
            if sobre is None or cabe(x[2], x[3], x[4]):
                r.append(x)
    return [(x[2], x[3], x[4]) for x in r]


def textos_de(ent, fundo=4):
    """[(texto, altura)] do que o rótulo mostra, por EXPLODE em memória."""
    r = []
    try:
        c = ADS.DBObjectCollection()
        ent.Explode(c)
    except Exception:
        return r
    for o in c:
        nm = o.GetType().Name
        if nm == "MText":
            r.append((str(o.Text).strip(), float(o.TextHeight)))
        elif nm == "DBText":
            r.append((str(o.TextString).strip(), float(o.Height)))
        elif fundo and nm not in ("Line", "Polyline", "Solid", "Wipeout"):
            r += textos_de(o, fundo - 1)
        o.Dispose()
    return r


def escala_de_anotacao(tr, n):
    """CANNOSCALE e as vistas das folhas nessa escala: o rótulo do Civil 3D é dimensionado por ela."""
    cs = db.ObjectContextManager.GetContextCollection("ACDB_ANNOTATIONSCALES")
    nm = f"1:{n:g} (m)"
    if not cs.HasContext(nm):
        a = ADS.AnnotationScale()
        a.Name, a.PaperUnits, a.DrawingUnits = nm, 1.0, n / 1000.0
        cs.AddContext(a)
    for i in cs:                                # GetContext devolve ObjectContext, sem a conversão que a propriedade pede
        if i.Name == nm:
            esc = i
    db.Cannoscale = esc
    k = 0
    for i in tr.GetObject(db.BlockTableId, R):
        b = tr.GetObject(i, R)
        if b.IsLayout and nm and i != ADS.SymbolUtilityServices.GetBlockModelSpaceId(db):
            for j in b:
                v = tr.GetObject(j, R)
                if v.GetType().Name == "Viewport" and abs(v.CustomScale - 1000.0 / n) < 1e-3:
                    v.UpgradeOpen()
                    f = v.CustomScale
                    v.AnnotationScale = esc
                    v.CustomScale = f
                    k += 1
    return k


def estilo_do_rotulo(tr, alt, casas, cam):
    import re
    from Autodesk.Civil.DatabaseServices.Styles import LabelStyleComponentType as CT
    todos = cdoc.Styles.LabelStyles.SurfaceLabelStyles.ContourLabelStyles
    nm = f"COTA DA MESTRA {alt:g} mm {casas} casas"
    i = por_nome(todos, nm, tr)
    e = tr.GetObject(todos.Add(nm) if i is None else i, W)
    e.Properties.Label.Layer.Value = cam
    try:
        e.Properties.Label.TextStyle.Value = tr.GetObject(estilo_de_texto(tr), R).Name
    except Exception as x:
        log("rotulos: estilo de texto do modelo mantido:", str(x).splitlines()[0])
    cs = list(e.GetComponents(CT.Text))
    c = tr.GetObject(cs[0] if cs else e.AddComponent("COTA", CT.Text), W)
    antes = str(c.Text.Contents.Value)
    base = antes if "Surface Elevation" in antes else "<[Surface Elevation(Um|P2|RN|AP|Sn|OF)]>"
    novo = re.sub(r"\|P\d+", f"|P{casas}", base).replace("|AP|", "|AC|")
    c.Text.Contents.Value = novo
    c.Text.Color.Value = cor_de(arg("cor"))
    c.Border.Visible.Value = False
    c.Border.BackgroundMask.Value = True
    log(f"rotulos: conteúdo {antes} -> {novo}; altura do modelo {c.Text.Height.Value}")
    return e.ObjectId, c


def principal(tr):
    s = superficie(tr, arg("superficie"), W)
    if s is None:
        return
    alt, casas, dist = num("altura", 2.5), int(num("casas", 2)), mm(num("distancia", 70))
    cam = camada(tr, arg("camada", "ROTULOS-CURVAS"), "7", 0.18)
    lim = limites(s)
    ms = modelo(tr)
    oc = Ocupado(mm(0.5))
    oc.do_modelo(tr, ms, lim)
    for c in str(arg("evita", "")).split(";"):
        if c.strip():
            oc.caixa(*[float(v) for v in c.replace(",", " ").split()])
    achados = []                                # (x, y, giro, cota)
    cotas = cotas_mestras(s, num("mestra", 2.5))
    sem = []
    for z in cotas:
        w, k = mm(largura(ptbr(z, casas), alt) + 1.6), 0
        for ps, fechada in curvas_da_cota(tr, s, z):
            for x, y, g in lugares(ps, fechada, w / 2, mm(1), dist, oc, w, mm(alt + 1.2), lim, lambda x, y: cota_em(s, x, y) is not None):
                achados.append((x, y, g, z))
                oc.caixa(x - w / 2, y - mm(alt), x + w / 2, y + mm(alt))
                k += 1
        if not k:
            sem.append(ptbr(z, casas))
    log(f"rotulos: {len(achados)} lugares em {len(cotas)} cotas mestras; limites da superfície {[round(v, 3) for v in lim]}")
    feitos, motivo = [], ""
    if arg("modo", "rotulo") == "rotulo" and achados:
        n = escala_de_anotacao(tr, num("escala", 250.0))
        log(f"rotulos: escala de anotação em {n} vista(s)")
        est, comp = estilo_do_rotulo(tr, alt, casas, cam)

        def cria(x, y, g):
            v = AG.Point2dCollection()
            for f in (-1, 1):
                v.Add(AG.Point2d(x - f * mm(0.3) * math.sin(g), y + f * mm(0.3) * math.cos(g)))
            o = tr.GetObject(CDS.SurfaceContourLabelGroup.Create(s.ObjectId, v, est, est, est), W)
            o.IsMinorContourLabelVisible = False
            o.IsUserContourLabelVisible = False
            o.IsLabelLineVisible = False
            o.Layer = cam
            return o

        o = cria(*achados[0][:3])
        t = textos_de(o)
        log(f"rotulos: primeiro rótulo mostra {t}")
        if t and t[0][1] > 0 and abs(t[0][1] / mm(alt) - 1) > 0.01:     # a unidade da altura do estilo depende do modelo do desenho
            comp.Text.Height.Value = comp.Text.Height.Value * mm(alt) / t[0][1]
            log(f"rotulos: altura do estilo ajustada para {comp.Text.Height.Value}")
        feitos = [o] + [cria(*a[:3]) for a in achados[1:]]
        ruins = []
        for o, a in zip(feitos, achados):
            t = textos_de(o)
            if [x[0] for x in t] != [ptbr(a[3], casas).replace(".", "")] and [x[0] for x in t] != [ptbr(a[3], casas)] or abs(t[0][1] / mm(alt) - 1) > 0.05:
                ruins.append((ptbr(a[3], casas), t))
        if ruins:
            motivo = f"; o rótulo do Civil 3D saiu diferente do esperado em {len(ruins)}: {ruins[0]}"
            for o in feitos:
                o.Erase()
            feitos = []
    if achados and not feitos:
        for x, y, g, z in achados:
            texto(tr, ms, ptbr(z, casas), x, y, alt, cam, math.degrees(g), cor=arg("cor"))
    fim = f" | sem lugar ou só no canto: {', '.join(sem)}" if sem else ""
    log(f"@@ROTULOS {len(achados)} | " + ("rótulos do Civil 3D, ligados à superfície" if feitos
        else "TEXTOS soltos, não acompanham a superfície" + motivo) + fim)
