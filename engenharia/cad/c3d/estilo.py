# c3d/estilo.py - estilo de superfície: curvas mestras e intermediárias, triângulos, borda e pontos, ligados ou desligados.
# usa comum.py
# Argumentos: superficie (um ou mais nomes, separados por vírgula); nome (do estilo; o que já existe é reaproveitado e alterado);
#   intermediaria, mestra (intervalos em m, padrão 0.5 e 2.5; a mestra tem de ser 5 vezes a intermediária);
#   camada_mestra, camada_intermediaria (criadas se faltarem), cor_mestra, cor_intermediaria ('r,g,b' ou índice; sem elas, a da camada),
#   espessura_mestra, espessura_intermediaria (mm); curvas, triangulos, borda, pontos = sim ou nao (padrão: só as curvas);
#   oculta = sim (nada aparece: superfície de projeto e de volume); camada (da própria superfície).
# As partes do estilo vão pelo NOME: percorrer o enum por reflexão (System.Enum.GetValues, GetNames) parou o Civil 3D em duas sessões.
ESCREVE = True
PARTES = ("Points", "Triangles", "Boundary", "MajorContour", "MinorContour", "UserContours", "Gridded", "Directions",
          "Elevations", "Slopes", "SlopeArrows", "Watersheds")


def principal(tr):
    from Autodesk.Civil.DatabaseServices.Styles import SurfaceDisplayStyleType as T
    alvos = [superficie(tr, n, W) for n in lista(arg("superficie"))]
    if not alvos or None in alvos:
        return
    menor, maior, oculta = num("intermediaria", 0.5), num("mestra", 2.5), sim("oculta")
    # Visto em 28/12/2026: com 0,25 e 1,00 a propriedade lida de volta dizia 1,00, mas o Civil 3D desenhou as mestras a cada 1,25 (a razão 5 do
    # estilo novo ficou). Até haver prova de outra razão no programa, recusar é melhor que desenhar mestra em cota errada.
    if not oculta and sim("curvas", True) and (menor <= 0 or abs(maior / menor - 5) > 1e-6):
        log(f"ERRO a curva mestra ({maior}) tem de ser 5 vezes a intermediária ({menor}): com outra razão o Civil 3D desenha as mestras em cota errada")
        return
    nm = str(arg("nome", "SEM EXIBICAO" if oculta else f"CURVAS {menor:g} E {maior:g}")).replace("/", "-").replace(",", " ")
    curvas = not oculta and sim("curvas", True)
    vistas = {}
    if curvas:
        vistas["MajorContour"] = (camada(tr, arg("camada_mestra", "CURVAS-MESTRAS"), "34", 0.4), arg("cor_mestra"), num("espessura_mestra"))
        vistas["MinorContour"] = (camada(tr, arg("camada_intermediaria", "CURVAS-INTERMEDIARIAS"), "32", 0.13), arg("cor_intermediaria"),
                                  num("espessura_intermediaria"))
    for chave, parte in (("triangulos", "Triangles"), ("borda", "Boundary"), ("pontos", "Points")):
        if not oculta and sim(chave):
            vistas[parte] = (camada(tr, "SUPERFICIE-" + chave.upper(), "8", 0.09), None, None)
    todos = cdoc.Styles.SurfaceStyles
    i = por_nome(todos, nm, tr)
    e = tr.GetObject(todos.Add(nm) if i is None else i, W)
    for p in PARTES:
        for vista in (e.GetDisplayStylePlan, e.GetDisplayStyleModel):
            c = vista(getattr(T, p))
            c.Visible = p in vistas
            if p in vistas:
                cam, cor, esp = vistas[p]
                c.Layer = cam
                c.Color = cor_de(cor)
                c.Lineweight = espessura(esp)
    if curvas:
        k = e.ContourStyle
        k.MinorContourInterval = menor
        k.MajorContourInterval = maior
        k.MinorContourInterval = menor          # a mestra nova reescreve a intermediária quando a razão muda
        if abs(k.MinorContourInterval - menor) > 1e-6 or abs(k.MajorContourInterval - maior) > 1e-6:
            log(f"ERRO o Civil 3D ficou com curvas {k.MinorContourInterval} e {k.MajorContourInterval}, não {menor} e {maior}")
            return
    for s in alvos:
        s.StyleId = e.ObjectId                  # StyleName (setter) lança "need to override"
        if arg("camada"):
            s.Layer = camada(tr, arg("camada"))
    log(f"@@ESTILO {nm} | " + (f"curvas {menor:g} e {maior:g} m" if curvas else "sem curvas") + " | visível: "
        + (", ".join(p for p in PARTES if p in vistas) or "nada") + f" | {len(alvos)} superfície(s)")
