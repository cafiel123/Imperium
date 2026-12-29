# c3d/superficie_pontos.py - cria superfície TIN a partir de pontos (CSV) e/ou de curvas do desenho (rodar pelo c3d_roda.py).
# NÃO TESTADO nesta rodada (22/11/2026). Base validada em 09-10/10/2026:
#   - AddVertices(Point3dCollection) é o caminho confiável (PointGroupsDefinition.AddPointGroup deixou só parte dos pontos);
#   - AddStandardBreakline não existe nesta rota: curva vira pontos densos (passo em CAV_ARGS["passo"]);
#   - nome de estilo/objeto não aceita / nem , ("Key contains invalid character").
# Argumentos: nome (obrigatório), csv (x;y;z por linha, decimal , ou .), handles (polilinhas 3D/2D com elevação,
#             separadas por vírgula), passo (m, padrão 1.0), estilo (nome do estilo de superfície; opcional).
ESCREVE = True


def principal(tr):
    W = ADS.OpenMode.ForWrite
    nm = CAV_ARGS["nome"]
    if por_nome(cdoc.GetSurfaceIds(), nm, tr) is not None:
        log(f"ERRO já existe superfície '{nm}' (não sobrescrevo; use outro nome)")
        return
    pts = AG.Point3dCollection()
    n_csv = n_cur = 0
    if CAV_ARGS.get("csv"):
        for linha in open(CAV_ARGS["csv"], encoding="utf-8-sig"):
            c = [x.strip().replace(",", ".") for x in linha.replace(";", " ").replace("\t", " ").split()]
            if len(c) < 3:
                continue
            try:
                pts.Add(AG.Point3d(float(c[0]), float(c[1]), float(c[2])))
                n_csv += 1
            except ValueError:
                pass            # cabeçalho
    passo = float(CAV_ARGS.get("passo", 1.0))
    for h in [x for x in CAV_ARGS.get("handles", "").split(",") if x]:
        cv = tr.GetObject(handle_id(db, h.strip()), ADS.OpenMode.ForRead)
        L = cv.GetDistanceAtParameter(cv.EndParam)
        k = max(1, int(L / passo))
        for i in range(k + 1):
            p = cv.GetPointAtDist(min(L, i * L / k))
            pts.Add(p)
            n_cur += 1
    sid = CDS.TinSurface.Create(db, nm)
    s = tr.GetObject(sid, W)
    if CAV_ARGS.get("estilo"):
        for st in cdoc.Styles.SurfaceStyles:
            if nome(tr.GetObject(st, ADS.OpenMode.ForRead)) == CAV_ARGS["estilo"]:
                s.StyleId = st      # StyleName (setter) lança "need to override": usar StyleId
                break
    s.AddVertices(pts)
    s.Rebuild()
    g = s.GetGeneralProperties()
    log(f"@@SUP {nm} | {n_csv} pontos do CSV + {n_cur} das curvas | pontos na TIN {g.NumberOfPoints} | "
        f"cota {g.MinimumElevation:.3f} a {g.MaximumElevation:.3f}")
