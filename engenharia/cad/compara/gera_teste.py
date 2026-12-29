# -*- coding: utf-8 -*-
"""gera_teste.py - revisões editadas para o teste da comparação (só teste).
Uso: python gera_teste.py <pasta> <arquivo.dwg|dxf> [...]  -> <pasta>/<nome>_ed.dxf e <nome>_ed.json (o que foi mexido, por handle)
Em cada tipo de entidade do model: 1a = desloca 0,5; 2a = cor; 3a = camada; 4a = apaga; 5a = apaga e redesenha igual; 6a = duplica; 7a = desloca 0,0001 (abaixo da tolerância)."""
import json, sys
from collections import defaultdict
from pathlib import Path
sys.path.insert(0, __import__("os").environ.get("IMPERIUM_CAD_PY", ""))  # biblioteca Python de CAD de referência
import cad_comum as cc

pasta = Path(sys.argv[1])
for arq in sys.argv[2:]:
    d = cc.abrir(arq, verbose=False)
    m = d.modelspace()
    d.layers.add("NOVA Ç")
    tipos = defaultdict(list)
    for e in m:
        tipos[e.dxftype()].append(e)
    feito = defaultdict(list)
    for t in ("LINE", "CIRCLE", "ARC", "TEXT", "MTEXT", "LWPOLYLINE", "INSERT", "SOLID", "ELLIPSE", "HATCH", "SPLINE", "POINT"):
        l = tipos[t]
        for i, op in enumerate(("desloca", "cor", "camada", "apaga", "redesenha", "duplica", "ruido")):
            if i >= len(l) or (t == "HATCH" and op in ("desloca", "ruido") and not l[i].paths):
                continue
            e = l[i]; h = e.dxf.handle
            if op == "desloca": e.translate(0.5, 0, 0)
            elif op == "ruido": e.translate(0.0001, 0, 0)
            elif op == "cor": e.dxf.color = 3 if e.dxf.color != 3 else 4
            elif op == "camada": e.dxf.layer = "NOVA Ç"
            else:
                if op != "apaga": m.add_entity(e.copy())
                if op != "duplica": m.delete_entity(e)
            feito[op].append([t, h])
    if tipos["TEXT"]:
        e = tipos["TEXT"][-1]; e.dxf.text = "TROCADO ção"; feito["texto"].append(["TEXT", e.dxf.handle])
    if tipos["DIMENSION"]:
        e = tipos["DIMENSION"][-1]; e.dxf.text = "VAR."; feito["texto"].append(["DIMENSION", e.dxf.handle])
    n = Path(arq).stem
    d.saveas(pasta / f"{n}_ed.dxf")
    (pasta / f"{n}_ed.json").write_text(json.dumps(feito), encoding="utf-8")
