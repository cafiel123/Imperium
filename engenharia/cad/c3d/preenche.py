# c3d/preenche.py - troca as marcas @NOME@ dos textos (Model, folhas e atributos) pelos valores.
# usa comum.py
# Argumentos: os que quiser, NOME -> texto (ex.: 'COTA' -> '102,50'). No mesmo lote do volume e do contorno já existem sozinhos:
#   CORTE, ATERRO, SALDO (= corte - aterro, dos valores arredondados) e AREA, com 2 casas. O valor informado vale mais que o calculado.
# Uma linha @@QUADRO NOME valor por marca (número com ponto decimal, para CSV). Marca que sobrar no desenho é ERRO.
ESCREVE = True


def valores():
    v = {}
    for l in globals().get("CAV_MARCAS", []):
        if l.startswith("@@AREA "):
            v["AREA"] = float(l.split()[1])
        if l.startswith("@@VOLUME "):
            for nm in ("corte", "aterro"):
                v[nm.upper()] = round(float(l.split(f"| {nm} ")[1].split()[0]) + 1e-9, 2)
            v["SALDO"] = v["CORTE"] - v["ATERRO"]
    return v


def principal(tr):
    import re
    calc = valores()
    textos = {k: ptbr(x) for k, x in calc.items()}
    textos.update({k.upper(): x for k, x in CAV_ARGS.items()})
    trocadas, sobras = 0, []

    def troca(t):
        return re.sub(r"@([A-Z0-9_]+)@", lambda m: textos.get(m.group(1), m.group(0)), t)

    def confere(o, campo):
        nonlocal trocadas
        a = str(getattr(o, campo))
        if "@" not in a:
            return
        b = troca(a)
        if b != a:
            o.UpgradeOpen()
            setattr(o, campo, b)
            trocadas += 1
        sobras.extend(re.findall(r"@[A-Z0-9_]+@", b))

    for i in tr.GetObject(db.BlockTableId, R):
        b = tr.GetObject(i, R)
        if not b.IsLayout:
            continue
        for j in b:
            o = tr.GetObject(j, R)
            tipo = o.GetType().Name
            if tipo == "DBText":
                confere(o, "TextString")
            elif tipo == "MText":
                confere(o, "Contents")
            elif tipo == "BlockReference":
                for a in o.AttributeCollection:
                    confere(tr.GetObject(a, R), "TextString")
    for k in sorted(textos):
        v = ponto_decimal(calc[k], 2) if k in calc and k not in CAV_ARGS else textos[k].replace(".", "").replace(",", ".")
        log(f"@@QUADRO {k} {v}")
    log(f"@@PREENCHE {trocadas} texto(s)")
    if sobras:
        log("ERRO marca sem valor: " + ", ".join(sorted(set(sobras))))
