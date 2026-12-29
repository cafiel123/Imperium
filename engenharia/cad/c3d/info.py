# c3d/info.py - SÓ LEITURA: inventário Civil 3D do documento ativo (rodar pelo c3d_roda.py).
# NÃO TESTADO nesta rodada (22/11/2026). APIs usadas validadas nas sessões de 09/10 a 11/11/2026.
# Saída: linhas @@SUP, @@ALI, @@PERFIL, @@COGO, @@REDE no log.
ESCREVE = False


def principal(tr):
    R = ADS.OpenMode.ForRead
    for sid in cdoc.GetSurfaceIds():
        s = tr.GetObject(sid, R)
        g = s.GetGeneralProperties()
        try:
            t = s.GetTerrainProperties()
            a2d = round(t.SurfaceArea2D, 2)
        except Exception:
            a2d = ''
        log(f"@@SUP {nome(s)} | tipo {s.GetType().Name} | pontos {g.NumberOfPoints} | cota {g.MinimumElevation:.3f} a "
            f"{g.MaximumElevation:.3f} (média {g.MeanElevation:.3f}) | área 2D {a2d}")
    for aid in cdoc.GetAlignmentIds():
        al = tr.GetObject(aid, R)
        log(f"@@ALI {nome(al)} | comprimento {al.Length:.3f} | estacas {al.StartingStation:.3f} a {al.EndingStation:.3f}")
        for pid in al.GetProfileIds():
            p = tr.GetObject(pid, R)
            log(f"@@PERFIL {nome(al)} / {nome(p)} | tipo {p.ProfileType} | cota {p.ElevationMin:.3f} a {p.ElevationMax:.3f}")
    log(f"@@COGO {cdoc.CogoPoints.Count} pontos | grupos {cdoc.PointGroups.Count}")
    for nid in cdoc.GetPipeNetworkIds():
        n = tr.GetObject(nid, R)
        log(f"@@REDE {nome(n)} | tubos {n.GetPipeIds().Count} | estruturas {n.GetStructureIds().Count}")
    log(f"@@CANNOSCALE {Application.GetSystemVariable('CANNOSCALE')}")
