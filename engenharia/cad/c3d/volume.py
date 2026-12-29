# c3d/volume.py - corte e aterro entre duas superfícies (TIN volume surface) (rodar pelo c3d_roda.py).
# NÃO TESTADO no Civil 3D. TinVolumeSurface.Create/GetVolumeProperties seguem a API documentada do Civil 3D 2025 e
# precisam de 1º uso conferido contra o Panorama/relatório de volumes. Para cubagem por seção, a outra via é a de
# materiais por seção (GetTotalVolumeResultDataForMaterialList).
# Argumentos: base, comparacao (nomes das superfícies), nome (da superfície de volume, padrão "VOL base x comparacao").
ESCREVE = True


def principal(tr):
    b = por_nome(cdoc.GetSurfaceIds(), CAV_ARGS["base"], tr)
    c = por_nome(cdoc.GetSurfaceIds(), CAV_ARGS["comparacao"], tr)
    if b is None or c is None:
        log(f"ERRO superfície não encontrada: base={b} comparacao={c}")
        return
    nm = CAV_ARGS.get("nome", f"VOL {CAV_ARGS['base']} x {CAV_ARGS['comparacao']}").replace("/", "-").replace(",", " ")
    vid = CDS.TinVolumeSurface.Create(nm, b, c)
    v = tr.GetObject(vid, ADS.OpenMode.ForRead)
    p = v.GetVolumeProperties()
    log(f"@@VOLUME {nm} | corte {p.UnadjustedCutVolume:.3f} m3 | aterro {p.UnadjustedFillVolume:.3f} m3 | "
        f"líquido {p.UnadjustedNetVolume:.3f} m3")
