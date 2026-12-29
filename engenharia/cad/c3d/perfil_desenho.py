# c3d/perfil_desenho.py - perfil longitudinal como desenho (linhas, hachuras e textos), com as cotas lidas das superfícies:
# grade de cotas, linha do terreno, linha do projeto, corte e aterro, faixas de estaca, distância e cotas.
# usa comum.py
# Argumentos: eixo ('x,y;x,y;...'); superficie (terreno); projeto (superfície do projeto; sem ela, só o terreno);
#   em ('x,y' do canto inferior esquerdo da grade no Model, padrão 0,0); passo (m entre estacas, padrão 5); prefixo (padrão E);
#   escala (horizontal, padrão 500); exagero (vertical, padrão 10: 1:500 na horizontal = 1:50 na vertical);
#   cota_min, cota_max (da grade; sem elas, saem das superfícies); intervalo (da grade de cotas, m, padrão 1);
#   altura (mm, padrão 2.5; faixas com 80 %); nome_terreno, nome_projeto (escritos no gráfico e nas faixas);
#   cor_terreno, cor_projeto, cor_corte, cor_aterro, cor_grade ('r,g,b' ou índice).
# Responde uma linha @@ESTACA nome x y z_terreno z_projeto por estaca e @@PERFIL com a grade (origem, cotas, comprimento).
# O perfil do Civil 3D (alinhamento e vista de perfil, objetos) é o script 'perfil'.
ESCREVE = True
FAIXAS = (8, 12, 17, 17, 17)                    # mm da folha: estaca, distância, terreno, projeto, diferença
ROTULO, SOBRA = 24, 6                           # mm à esquerda e à direita da grade


def principal(tr):
    tn = superficie(tr, arg("superficie"))
    pj = superficie(tr, arg("projeto")) if arg("projeto") else None
    if tn is None or (arg("projeto") and pj is None):
        return
    eixo = pontos(arg("eixo"))
    if len(eixo) < 2:
        log("ERRO eixo com menos de 2 pontos")
        return
    ac = [0.0]
    for a, b in zip(eixo, eixo[1:]):
        ac.append(ac[-1] + math.hypot(b[0] - a[0], b[1] - a[1]))
    total, passo, exa, alt = ac[-1], num("passo", 5.0), num("exagero", 10.0), num("altura", 2.5)

    def no_eixo(d):
        i = max(k for k in range(len(eixo) - 1) if ac[k] <= d + 1e-9)
        t = (d - ac[i]) / (ac[i + 1] - ac[i])
        return eixo[i][0] + t * (eixo[i + 1][0] - eixo[i][0]), eixo[i][1] + t * (eixo[i + 1][1] - eixo[i][1])

    def quebras(s):
        """Distâncias em que o eixo cruza as arestas da superfície."""
        r = []
        for i, (a, b) in enumerate(zip(eixo, eixo[1:])):
            try:
                for p in s.SampleElevations(AG.Point3d(a[0], a[1], 0), AG.Point3d(b[0], b[1], 0)):
                    r.append(ac[i] + math.hypot(p.X - a[0], p.Y - a[1]))
            except Exception as x:
                log("perfil_desenho: SampleElevations:", str(x).splitlines()[0])
        return r

    def linha(s, ds):
        """[[(d, z), ...], ...]: um trecho por parte do eixo dentro da superfície, com o fim achado por bissecção."""
        z = lambda d: cota_em(s, *no_eixo(d))
        r, atual, antes = [], [], None

        def borda(a, b):                        # a dentro, b fora
            for _ in range(40):
                m = (a + b) / 2
                a, b = (m, b) if z(m) is not None else (a, m)
            return a, z(a)
        for d in ds:
            v = z(d)
            if v is None:
                if atual:
                    atual.append(borda(antes, d))
                    r.append(atual)
                    atual = []
            else:
                if not atual and antes is not None:
                    atual.append(borda(d, antes))
                atual.append((d, v))
            antes = d
        if atual:
            r.append(atual)
        return [[p for i, p in enumerate(t) if not i or p[0] - t[i - 1][0] > 1e-5] for t in r]

    n = int(math.floor(total / passo + 1e-9))
    estacas = [i * passo for i in range(n + 1)]
    if total - estacas[-1] > 1e-6:
        estacas.append(total)
    ds = sorted({round(min(max(d, 0.0), total), 6) for d in estacas + quebras(tn) + (quebras(pj) if pj else [])})
    lt, lp = linha(tn, ds), linha(pj, ds) if pj else []
    if not lt:
        log("ERRO o eixo está fora da superfície do terreno")
        return
    zs = [z for t in lt + lp for _, z in t]
    inter = num("intervalo", 1.0)
    zmin = num("cota_min", math.floor(min(zs) / inter - 0.15) * inter)
    zmax = num("cota_max", math.ceil(max(zs) / inter + 0.15) * inter)
    if min(zs) < zmin - 1e-6 or max(zs) > zmax + 1e-6:
        log(f"ERRO o perfil vai de {min(zs):.3f} a {max(zs):.3f} e a grade só de {zmin} a {zmax}")
        return
    ox, oy = pontos(arg("em", "0,0"))[0]
    X, Y = lambda d: ox + d, lambda z: oy + (z - zmin) * exa
    ms = modelo(tr)
    c_grade, c_area = camada(tr, "PERFIL-GRADE", "9", 0.09), camada(tr, "PERFIL-AREAS", "8", 0.09)
    c_tn, c_pj, c_txt = camada(tr, "PERFIL-TERRENO", "7", 0.5), camada(tr, "PERFIL-PROJETO", "1", 0.5), camada(tr, "PERFIL-TEXTO", "7", 0.2)

    # corte e aterro: uma hachura por região entre as duas linhas
    regioes = []
    for t in lp:
        a = max(t[0][0], lt[0][0][0])
        atual = []
        for d in sorted({p[0] for p in t} | {x for x in ds if t[0][0] < x < t[-1][0]}):
            zt, zp = cota_em(tn, *no_eixo(d)), cota_em(pj, *no_eixo(d))
            if zp is None:
                zp = min(t, key=lambda p: abs(p[0] - d))[1]
            if zt is None or d < a:
                continue
            h = zt - zp
            if abs(h) < 1e-6:                   # a passagem cai bem num ponto lido: fecha uma região e abre a outra nele
                if atual:
                    regioes.append(atual + [(d, zt, zp, 0.0)])
                atual = [(d, zt, zp, 0.0)]
                continue
            if atual and h * atual[-1][3] < 0:
                u = atual[-1]
                k = u[3] / (u[3] - h)
                x = (u[0] + k * (d - u[0]), u[1] + k * (zt - u[1]), u[2] + k * (zp - u[2]), 0.0)
                regioes.append(atual + [x])
                atual = [x]
            atual.append((d, zt, zp, h))
        if len(atual) > 1:
            regioes.append(atual)
    livres = Ocupado(mm(0.5))
    for r in regioes:
        maior = max(r, key=lambda p: abs(p[3]))
        if abs(maior[3]) < 0.005:
            continue
        ps = [(X(p[0]), Y(p[1])) for p in r] + [(X(p[0]), Y(p[2])) for p in reversed(r)]
        ps = [p for i, p in enumerate(ps) if math.hypot(p[0] - ps[i - 1][0], p[1] - ps[i - 1][1]) > 1e-7]
        for p in (r[0], r[-1]):                 # os nomes não ficam sobre os fins da região
            livres.segmento((X(p[0]), Y(p[1])), (X(p[0]), Y(p[2])))
        hachura(tr, ms, ps, c_area, arg("cor_corte", "245,205,185") if maior[3] > 0 else arg("cor_aterro", "200,225,190"))
    # grade
    c, cinza = 0, arg("cor_grade", "165,165,165")
    while zmin + c * inter <= zmax + 1e-9:
        z = zmin + c * inter
        polilinha(tr, ms, [(X(0), Y(z)), (X(total), Y(z))], c_grade, cor=cinza)
        texto(tr, ms, ptbr(z), ox - mm(2), Y(z), alt, c_txt, onde="MiddleRight", fundo=False)
        c += 1
    for d in estacas:
        polilinha(tr, ms, [(X(d), Y(zmin)), (X(d), Y(zmax))], c_grade, cor=cinza)
    # linhas
    for ls, cam, cor in ((lt, c_tn, arg("cor_terreno")), (lp, c_pj, arg("cor_projeto"))):
        for t in ls:
            ps = [(X(d), Y(z)) for d, z in t]
            polilinha(tr, ms, ps, cam, cor=cor)
            for a, b in zip(ps, ps[1:]):
                livres.segmento(a, b)
    # textos no gráfico, onde não batem em linha
    nt, np = arg("nome_terreno", "TERRENO NATURAL"), arg("nome_projeto", "PROJETO")

    def escreve(t, cands):
        w, h = mm(largura(t, alt) + 1.5), mm(alt + 1.5)
        for x, y in cands:
            if X(0) + w / 2 < x < X(total) - w / 2 and Y(zmin) + h / 2 < y < Y(zmax) - h / 2 and not livres.batidas(x, y, w, h):
                texto(tr, ms, t, x, y, alt, c_txt)
                livres.caixa(x - w / 2, y - h / 2, x + w / 2, y + h / 2)
                return True
        return False
    for r in sorted(regioes, key=lambda r: -max(abs(p[3]) for p in r)):
        c = sorted(r, key=lambda p: -abs(p[3]))
        if abs(c[0][3]) * exa > mm(alt + 2):
            escreve("CORTE" if c[0][3] > 0 else "ATERRO", [(X(p[0]), Y((p[1] + p[2]) / 2)) for p in c])
    for t, ls, lado in ((nt, lt, 1), (np, lp, -1)):
        if ls and t:
            ps = sorted((p for l in ls for p in l), key=lambda p: p[0])
            meio = ps[len(ps) // 2][0]
            ps.sort(key=lambda p: abs(p[0] - meio))
            if not escreve(t, [(X(d), Y(z) + s * mm(f)) for f in (3, 5, 7, 10, 14, 18) for s in (lado, -lado) for d, z in ps]):
                log(f"perfil_desenho: sem lugar para o nome '{t}' no gráfico")
    # faixas
    nomes, y = ["ESTACA", "DIST. (m)", (arg("faixa_terreno", "TERRENO")), (arg("faixa_projeto", "PROJETO")), "TERR. - PROJ."], oy - mm(4)
    colunas = []
    for i, d in enumerate(estacas):
        x, yy = no_eixo(d)
        zt, zp = cota_em(tn, x, yy), cota_em(pj, x, yy) if pj else None
        e = f"{arg('prefixo', 'E')}{i}"
        if d == total and abs(d / passo - round(d / passo)) > 1e-6:
            e = f"{arg('prefixo', 'E')}{i - 1}+{ptbr(d - estacas[-2])}"
        h = 0.0 if zt is None or zp is None else float(ponto_decimal(zt, 3)) - float(ponto_decimal(zp, 3))   # das cotas escritas: a conta fecha na folha
        dif = "-" if zt is None or zp is None else ("+" if h > 5e-4 else "") + ptbr(h, 3)
        colunas.append((e, ptbr(d), "-" if zt is None else ptbr(zt, 3), "-" if zp is None else ptbr(zp, 3), dif))
        log(f"@@ESTACA {e} {ponto_decimal(x, 3)} {ponto_decimal(yy, 3)} " + ("fora" if zt is None else ponto_decimal(zt, 3)) + " "
            + ("-" if zp is None else ponto_decimal(zp, 3)))
    minimo = mm(alt * 0.8 + 0.6)
    for f, (nm, h) in enumerate(zip(nomes, FAIXAS)):
        if f > 2 and not pj:
            break
        polilinha(tr, ms, [(ox - mm(ROTULO), y - mm(h)), (X(total) + mm(SOBRA), y - mm(h)), (X(total) + mm(SOBRA), y), (ox - mm(ROTULO), y)], c_grade, True)
        texto(tr, ms, nm, ox - mm(ROTULO - 1), y - mm(h / 2), alt * 0.8, c_txt, onde="MiddleLeft", fundo=False)
        livre = -1e99
        for d, col in zip(estacas, colunas):
            t, dx = col[f], 0.0
            w = mm(largura(t, alt * 0.8)) if f == 0 else minimo
            if X(d) - w / 2 < livre:            # estaca quebrada encostada na anterior: só o excesso, um pouco à direita
                t = "+" + t.split("+")[1] if f == 0 and "+" in t else t
                w = mm(largura(t, alt * 0.8)) if f == 0 else minimo
                dx = livre + w / 2 - X(d)
                if X(d) + dx + w / 2 > X(total) + mm(SOBRA):
                    log(f"perfil_desenho: sem espaço para '{t}' na faixa {nm}")
                    continue
            livre = X(d) + max(dx, 0.0) + w / 2 + mm(0.6)
            texto(tr, ms, t, X(d) + max(dx, 0.0), y - mm(h / 2), alt * 0.8, c_txt, 0 if f == 0 or t == "-" else 90, fundo=False)
        y -= mm(h)
    log(f"@@PERFIL {total:.3f} m | {len(estacas)} estacas | terreno {min(z for t in lt for _, z in t):.3f} a {max(z for t in lt for _, z in t):.3f}"
        f" | grade {zmin:g} a {zmax:g} em {ox:.3f},{oy:.3f} | exagero {exa:g}")
