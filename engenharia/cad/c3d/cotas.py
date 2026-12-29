# c3d/cotas.py - cota da superfície em pontos dados, sem desenhar nada: uma linha @@PONTO número x y z por ponto.
# usa comum.py
# Argumentos: superficie; pontos ('x,y;x,y;...').


def principal(tr):
    s = superficie(tr, arg("superficie"))
    if s is None:
        return
    for i, (x, y) in enumerate(pontos(arg("pontos")), 1):
        z = cota_em(s, x, y)
        log(f"@@PONTO {i} {x:.3f} {y:.3f} " + ("fora" if z is None else ponto_decimal(z, 3)))
