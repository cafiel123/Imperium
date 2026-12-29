# c3d/contorno.py - contorno em planta (platô, lote, vala): polilinha, hachura, cota de cada lado, vértices, nome e área.
# usa comum.py
# Argumentos: pontos ('x,y;x,y;...'), handle (polilinha fechada que já existe; nada é redesenhado) ou superficie (a borda dela);
#   nome (escrito com a área; '\\P' quebra a linha); escala (da vista); camada (padrão CONTORNO), cor, espessura (mm);
#   hachura (padrão do AutoCAD, ex. ANSI31; sem ela não há), escala_hachura (padrão 2, na folha), cor_hachura;
#   cotas = fora (padrão), dentro ou nao; afastamento (mm da folha, padrão 7); vertices (prefixo, ex. V; sem ele, não escreve);
#   area = sim ou nao; em ('x,y': lugar do texto; sem ele, o ponto mais livre dentro do contorno);
#   curvas (superfície cujas curvas mestras o texto evita) e mestra (intervalo delas); altura (mm, padrão 2.5).
# Responde @@AREA área | perímetro e uma linha @@LADO por lado.
ESCREVE = True


def estilo_de_cota(tr, alt):
    n = f"C3D{num('escala', 250.0):g}"
    i = da_tabela(tr, db.DimStyleTableId, n)
    if i is not None:
        return i
    d = ADS.DimStyleTableRecord()
    d.Name = n
    d.Dimtxsty = estilo_de_texto(tr)
    d.Dimtxt, d.Dimtsz, d.Dimexo, d.Dimexe, d.Dimdle, d.Dimgap = mm(alt), mm(1.2), mm(1.5), mm(1.5), mm(1.2), mm(0.8)
    d.Dimtad, d.Dimdec, d.Dimzin, d.Dimtih, d.Dimtoh, d.Dimscale = 1, 2, 0, False, False, 1.0
    d.Dimdsep = ","
    d.Dimtfill = 1                              # fundo da folha atrás do número
    tr.GetObject(db.DimStyleTableId, W).Add(d)
    tr.AddNewlyCreatedDBObject(d, True)
    return d.ObjectId


def do_contorno(tr):
    if arg("pontos"):
        return pontos(arg("pontos")), True
    if arg("handle"):
        c, apaga = [tr.GetObject(handle_id(db, arg("handle")), R)], False
    else:
        s = superficie(tr, arg("superficie"))
        if s is None:
            return None, False
        from Autodesk.Civil import SurfaceExtractionSettingsType as E
        c, apaga = [tr.GetObject(i, W) for i in s.ExtractBorder(E.Plan)], True
    ps, k = [], c[0].StartParam
    while k <= c[0].EndParam + 1e-9:
        p = c[0].GetPointAtParameter(min(k, c[0].EndParam))
        if not ps or math.hypot(p.X - ps[-1][0], p.Y - ps[-1][1]) > 1e-6:
            ps.append((p.X, p.Y))
        k += 1.0
    if apaga:
        for o in c:
            o.Erase()
    # vértice no meio de um lado reto não é canto
    ps = ps[:-1] if math.hypot(ps[0][0] - ps[-1][0], ps[0][1] - ps[-1][1]) < 1e-6 else ps
    n = len(ps)
    return [p for i, p in enumerate(ps) if abs((p[0] - ps[i - 1][0]) * (ps[(i + 1) % n][1] - p[1])
            - (p[1] - ps[i - 1][1]) * (ps[(i + 1) % n][0] - p[0])) > 1e-6], apaga


def dentro(ps, x, y):
    r = False
    for (xa, ya), (xb, yb) in zip(ps, ps[1:] + ps[:1]):
        if (ya > y) != (yb > y) and x < (xb - xa) * (y - ya) / (yb - ya) + xa:
            r = not r
    return r


def principal(tr):
    ps, desenha = do_contorno(tr)
    if ps is None:
        return
    if len(ps) < 3:
        log(f"ERRO contorno com {len(ps)} ponto(s)")
        return
    lados = list(zip(ps, ps[1:] + ps[:1]))
    a2 = sum(a[0] * b[1] - b[0] * a[1] for a, b in lados)
    if a2 < 0:                                  # anti-horário: o lado de fora fica à direita de quem anda
        ps = ps[:1] + ps[:0:-1]
        lados = list(zip(ps, ps[1:] + ps[:1]))
    area, comp = abs(a2) / 2, [math.hypot(b[0] - a[0], b[1] - a[1]) for a, b in lados]
    ms = modelo(tr)
    cam = camada(tr, arg("camada", "CONTORNO"), "1", 0.6)
    alt, caixa = num("altura", 2.5), (min(p[0] for p in ps), min(p[1] for p in ps), max(p[0] for p in ps), max(p[1] for p in ps))
    if arg("hachura"):
        hachura(tr, ms, ps, camada(tr, cam + "-HACHURA", "9", 0.09), arg("cor_hachura"), arg("hachura"), mm(num("escala_hachura", 2)))
    oc = Ocupado(mm(0.5))
    oc.do_modelo(tr, ms, caixa)
    if desenha:
        polilinha(tr, ms, ps, cam, True, arg("cor"), num("espessura"))
        for a, b in lados:
            oc.segmento(a, b)
    if arg("cotas", "fora") in ("fora", "dentro"):
        est, ccam = estilo_de_cota(tr, alt), camada(tr, arg("camada_cotas", "COTAS"), "7", 0.15)
        f = mm(num("afastamento", 7)) * (1 if arg("cotas", "fora") == "fora" else -1)
        for (a, b), c in zip(lados, comp):
            nx, ny = (b[1] - a[1]) / c * f, (a[0] - b[0]) / c * f
            d = ADS.AlignedDimension(AG.Point3d(a[0], a[1], 0), AG.Point3d(b[0], b[1], 0),
                                     AG.Point3d((a[0] + b[0]) / 2 + nx, (a[1] + b[1]) / 2 + ny, 0), "", est)
            poe(tr, ms, d, ccam)
            oc.caixa((a[0] + b[0]) / 2 + nx - mm(6), (a[1] + b[1]) / 2 + ny - mm(3), (a[0] + b[0]) / 2 + nx + mm(6), (a[1] + b[1]) / 2 + ny + mm(3))
    tcam = camada(tr, arg("camada_textos", "TEXTO"), "7", 0.2)
    if arg("vertices"):
        n = len(ps)
        for i, p in enumerate(ps):
            q, r = ps[i - 1], ps[(i + 1) % n]
            u = [((p[0] - o[0]) / math.hypot(p[0] - o[0], p[1] - o[1]), (p[1] - o[1]) / math.hypot(p[0] - o[0], p[1] - o[1])) for o in (q, r)]
            vx, vy = u[0][0] + u[1][0], u[0][1] + u[1][1]
            m = math.hypot(vx, vy) or 1.0
            e = 1 if not dentro(ps, p[0] + vx / m * mm(1), p[1] + vy / m * mm(1)) else -1
            t = f"{arg('vertices')}{i + 1}"
            x, y = p[0] + e * vx / m * mm(alt * 1.5), p[1] + e * vy / m * mm(alt * 1.5)
            texto(tr, ms, t, x, y, alt, tcam)
            oc.caixa(x - mm(3), y - mm(2), x + mm(3), y + mm(2))
            log(f"@@VERTICE {t} {p[0]:.3f} {p[1]:.3f}")
    linhas = [arg("nome")] if arg("nome") else []
    if sim("area", True):
        linhas.append(f"A = {ptbr(area)} m²")
    if linhas:
        t = "\\P".join(linhas)
        w, h = mm(largura(t, alt) + 2), mm((t.count("\\P") + 1) * alt * 1.67 + 1)
        if arg("em"):
            x, y = pontos(arg("em"))[0]
        else:
            if arg("curvas"):
                s = superficie(tr, arg("curvas"), W)
                if s is None:
                    return
                for z in cotas_mestras(s, num("mestra", 2.5)):
                    for c, _ in curvas_da_cota(tr, s, z):
                        for a, b in zip(c, c[1:]):
                            oc.segmento(a, b)
            cx, cy, melhor = (caixa[0] + caixa[2]) / 2, (caixa[1] + caixa[3]) / 2, None
            for i in range(1, 40):
                for j in range(1, 40):
                    x, y = caixa[0] + (caixa[2] - caixa[0]) * i / 40, caixa[1] + (caixa[3] - caixa[1]) * j / 40
                    if all(dentro(ps, x + dx * w / 2, y + dy * h / 2) for dx in (-1, 1) for dy in (-1, 1)):
                        nota = (oc.batidas(x, y, w + mm(2), h + mm(2)), math.hypot(x - cx, y - cy))
                        if melhor is None or nota < melhor[0]:
                            melhor = (nota, x, y)
            if melhor is None:
                log("contorno: o texto não cabe dentro; ficou no centro")
                melhor = ((0, 0), cx, cy)
            elif melhor[0][0]:
                log("contorno: nenhum lugar livre para o texto; ficou no de menos linhas")
            x, y = melhor[1:]
        texto(tr, ms, t, x, y, alt, tcam)
    for i, c in enumerate(comp, 1):
        log(f"@@LADO {i} {c:.3f}")
    log(f"@@AREA {area:.3f} m2 | perímetro {sum(comp):.3f} m")
