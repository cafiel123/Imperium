# c3d/ordem.py - ordem de desenho no Model: o que fica por baixo e o que fica por cima.
# usa comum.py
# Argumentos: fundo (camadas, a primeira é a mais funda), topo (camadas, a última é a mais alta), superficies = sim ou nao
#   (padrão sim: as superfícies ficam logo acima do fundo e abaixo de todo o resto; os rótulos das curvas, acima delas).
ESCREVE = True


def principal(tr):
    ms = modelo(tr)
    t = tr.GetObject(ms.DrawOrderTableId, W)
    por_camada, sups = {}, []
    s_ids = {i.Handle.ToString() for i in cdoc.GetSurfaceIds()}
    for i in ms:
        if i.Handle.ToString() in s_ids:
            sups.append(i)
        else:
            por_camada.setdefault(tr.GetObject(i, R).Layer.upper(), []).append(i)

    def move(ids, onde):
        if ids:                                 # coleção vazia derruba o programa
            c = ADS.ObjectIdCollection()
            for i in ids:
                c.Add(i)
            onde(c)
        return len(ids)

    n = move(sups, t.MoveToBottom) if sim("superficies", True) else 0
    f = sum(move(por_camada.get(c.upper(), []), t.MoveToBottom) for c in reversed(lista(arg("fundo"))))
    a = sum(move(por_camada.get(c.upper(), []), t.MoveToTop) for c in lista(arg("topo")))
    log(f"@@ORDEM {f} no fundo | {n} superfície(s) acima | {a} no topo")
