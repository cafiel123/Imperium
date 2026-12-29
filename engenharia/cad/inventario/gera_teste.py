# -*- coding: utf-8 -*-
"""gera_teste.py - desenho sintético do teste do inventário (só teste).
Uso: python gera_teste.py <pasta>   -> <pasta>/lixo.dxf: lixo distante, objetos do Civil 3D, camadas com cor verdadeira e espessura, blocos aninhados"""
import sys
from pathlib import Path
import ezdxf

pasta = Path(sys.argv[1])
d = ezdxf.new("R2018", setup=True)
d.header["$INSUNITS"] = 0
m = d.modelspace()
a = d.layers.add("EIXO Ç", color=1, lineweight=50, linetype="CENTER"); a.rgb = (10, 200, 30)
d.layers.add("VAZIA")
b = d.blocks.new("INTERNO"); b.add_circle((0, 0), 1)
c = d.blocks.new("EXTERNO"); c.add_blockref("INTERNO", (1, 1)); c.add_blockref("INTERNO", (3, 1))
for i in range(1200):
    m.add_line((1000 + i / 20, 2000), (1000 + i / 20, 2000 + i / 20), dxfattribs={"layer": "EIXO Ç"})
m.add_blockref("EXTERNO", (1005, 2005)); m.add_blockref("INTERNO", (1006, 2006))
for i in range(58):
    m.add_circle((5e6 + 1000.123 * i, -3e6), 2, dxfattribs={"layer": "LONGE"})
m.add_text("perdido", height=2, dxfattribs={"insert": (-9e5, 7e5)})
d.saveas(pasta / "_l.dxf")
# objetos que o ezdxf não cria: escritos no texto do DXF, no fim das entidades do model
t = (pasta / "_l.dxf").read_text(encoding="utf-8")
dono = d.modelspace().layout_key
novo = "".join(f"  0\n{tp}\n  5\n{h}\n330\n{dono}\n100\nAcDbEntity\n  8\n{lay}\n" for tp, h, lay in
               ((("ACAD_PROXY_ENTITY", h, c) for h, c in (("FFF01", "TOPO"), ("FFF02", "TOPO"), ("FFF03", "SUP"), ("FFF04", "0")))))
i = t.index("ENTITIES"); j = t.index("  0\nENDSEC", i)
(pasta / "lixo.dxf").write_text(t[:j] + novo + t[j:], encoding="utf-8")
(pasta / "_l.dxf").unlink()
