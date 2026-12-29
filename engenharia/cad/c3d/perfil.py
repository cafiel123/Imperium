# c3d/perfil.py - alinhamento a partir de uma polilinha + perfil do terreno + vista de perfil (rodar pelo c3d_roda.py).
# NÃO TESTADO nesta rodada (22/11/2026). Partes validadas em 09-10/10/2026: ProfileView.Create(alId, Point3d),
# exagero vertical do estilo "Major Grids" = 10x (zerar para 1:1 em GraphStyle.VerticalExaggeration), faixa de cotas
# automática falha em vista curta (fixar ElevationRangeMode = UserSpecified), nome da vista sem <>/\":;=|,*?.
# Argumentos: handle (polilinha do eixo), superficie (nome), nome (do alinhamento), pv (x,y da vista de perfil),
#             passo (m, para listar as cotas, padrão 5), exagero (padrão 1).
ESCREVE = True


def primeiro(colecao):
    """Primeiro estilo: no PythonNet a coleção de estilos não aceita [0] ("unindexable object"), só o laço."""
    for i in colecao:
        return i
    return ADS.ObjectId.Null


def principal(tr):
    nm = CAV_ARGS.get("nome", "EIXO CAV").replace("/", "-").replace(",", " ")
    sid = por_nome(cdoc.GetSurfaceIds(), CAV_ARGS["superficie"], tr)
    if sid is None:
        log("ERRO superfície não encontrada")
        return
    op = CDS.PolylineOptions()
    op.PlineId = handle_id(db, CAV_ARGS["handle"])
    op.AddCurvesBetweenTangents = False
    op.EraseExistingEntities = False
    camada = db.Clayer
    aid = CDS.Alignment.Create(cdoc, op, nm, ADS.ObjectId.Null, camada,
                               primeiro(cdoc.Styles.AlignmentStyles), primeiro(cdoc.Styles.LabelSetStyles.AlignmentLabelSetStyles))
    al = tr.GetObject(aid, ADS.OpenMode.ForRead)
    pid = CDS.Profile.CreateFromSurface(f"TN - {nm}", aid, sid, camada,
                                        primeiro(cdoc.Styles.ProfileStyles), primeiro(cdoc.Styles.LabelSetStyles.ProfileLabelSetStyles))
    p = tr.GetObject(pid, ADS.OpenMode.ForRead)
    x, y = [float(v) for v in CAV_ARGS.get("pv", "0,0").split(",")]
    pv = tr.GetObject(CDS.ProfileView.Create(aid, AG.Point3d(x, y, 0)), ADS.OpenMode.ForWrite)
    log(f"@@ALI {nm} | comprimento {al.Length:.3f} | perfil cota {p.ElevationMin:.3f} a {p.ElevationMax:.3f}")
    passo = float(CAV_ARGS.get("passo", 5))
    e = al.StartingStation
    while e <= al.EndingStation + 1e-6:
        try:
            log(f"@@COTA {e:.2f} {p.ElevationAt(e):.3f}")
        except Exception:
            log(f"@@COTA {e:.2f} sem cota (fora da superfície)")
        e += passo
    log("@@PV criada; conferir o exagero vertical do estilo (padrão do template = 10x) por imagem antes de entregar")
