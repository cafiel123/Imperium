"""Desenho sintético do teste do módulo quantifica: gera_teste.py <pasta>. Grava medidas.dxf e torto.dxf (em metros) e cm.dxf (sem unidade)."""
import os, sys
import ezdxf
from ezdxf.math import Matrix44

pasta = sys.argv[1]
d = ezdxf.new("R2018", setup=True); d.header["$INSUNITS"] = 6
for n in ("MURO DE CONTENÇÃO", "ALAMBRADO", "ÁREA & CIA - 1", "LAJE"): d.layers.add(n)
m = d.modelspace(); A = lambda n: {"layer": n}
M, G, E, L = "MURO DE CONTENÇÃO", "ALAMBRADO", "ÁREA & CIA - 1", "LAJE"
# comprimentos, em planta e inclinados
m.add_line((0, 0, 0), (3, 4, 12), A(M)); m.add_arc((5, 5), 2, 350, 20, dxfattribs=A(M)); m.add_circle((9, 5), 1.5, A(M))
m.add_ellipse((14, 5), (3, 1), 0.4, 0.3, 4.0, A(G)); m.add_ellipse((22, 5), (3, 1), 0.4, dxfattribs=A(G))
m.add_spline([(18, 1), (20, 5), (22, 1), (24, 5)], dxfattribs=A(G))
m.add_open_spline([(0, 10), (2, 14), (5, 8), (7, 12), (9, 10)], dxfattribs=A(G)); m.add_open_spline([(12, 10), (15, 10), (15, 13), (12, 13), (12, 10)], dxfattribs=A(G))
# polilinhas: aberta, fechada pela marca, fechada por coincidência, com arco dos dois lados, 1 vértice
m.add_lwpolyline([(0, 20), (4, 20), (4, 23)], dxfattribs=A(E)); m.add_lwpolyline([(6, 20), (10, 20), (10, 23)], close=True, dxfattribs=A(E))
m.add_lwpolyline([(12, 20), (16, 20), (16, 23), (12, 23), (12, 20)], dxfattribs=A(E)); m.add_lwpolyline([(18, 20, .5), (22, 20, -.3), (22, 24, 0), (18, 24, 1)], format="xyb", close=True, dxfattribs=A(E))
m.add_lwpolyline([(24, 20)], dxfattribs=A(E)); m.add_lwpolyline([(26, 20), (27, 20), (26, 20)], dxfattribs=A(E))
m.add_lwpolyline([(6, 26), (9, 26, 0, 0, .4), (9, 29), (6, 29)], close=True, dxfattribs={"layer": E, "extrusion": (0, 0, -1), "elevation": 2})
m.add_polyline2d([(0, 30, .5), (4, 30, 0), (4, 33, 0)], format="xyb", close=True, dxfattribs=A(L)); m.add_polyline3d([(6, 30, 0), (10, 30, 3), (10, 33, 6)], close=True, dxfattribs=A(L)); m.add_polyline3d([(12, 30, 0), (16, 30, 3)], dxfattribs=A(L))
# hachuras: três estilos com três contornos dentro um do outro, com arco, e duplicando uma polilinha
for i in range(3):
    h = m.add_hatch(color=2, dxfattribs=A(L)); h.dxf.hatch_style = i; x = 12 * i
    for k, f in ((0, 1), (1, 16), (2, 0)): h.paths.add_polyline_path([(x + k, 40 + k), (x + 9 - k, 40 + k), (x + 9 - k, 49 - k), (x + k, 49 - k)], is_closed=True, flags=f)
h = m.add_hatch(color=1, dxfattribs=A(L)); h.paths.add_edge_path().add_arc((40, 44), 3, 0, 360); h.set_pattern_fill("ANSI31")
h = m.add_hatch(color=1, dxfattribs=A(E)); h.paths.add_polyline_path([(12, 20), (16, 20), (16, 23), (12, 23)], is_closed=True)
h = m.add_hatch(color=1, dxfattribs=A(L)); h.paths.add_polyline_path([(12, 20), (16, 20), (16, 23), (12, 23)], is_closed=True)
# blocos: camada 0, aninhado, escala desigual, espelho, giro, matriz
b = d.blocks.new("PILAR"); b.add_lwpolyline([(0, 0), (.4, 0, 0, 0, .3), (.4, .2), (0, .2)], close=True); b.add_circle((.2, .1), .05, A(L)); b.add_line((0, 0), (.4, .2)); b.add_arc((.2, .1), .1, 0, 90)
c = d.blocks.new("PAR"); c.add_blockref("PILAR", (0, 0)); c.add_blockref("PILAR", (1, 0), {"rotation": 30}); c.add_line((0, 0), (1, 0), A(G))
m.add_blockref("PAR", (0, 60), A(M)); m.add_blockref("PILAR", (4, 60), {"layer": M, "xscale": 2, "yscale": 1, "rotation": 15}); m.add_blockref("PAR", (10, 60), {"layer": M, "xscale": -1.5, "yscale": 1.5})
m.add_blockref("PILAR", (14, 60), {"layer": G, "column_count": 3, "row_count": 2, "column_spacing": 1, "row_spacing": 1, "xscale": 1.2, "yscale": 1.2})
m.add_text("texto não entra", dxfattribs=A(L))
p = d.layout("Layout1"); p.add_line((0, 0), (100, 0), A(G)); p.add_circle((50, 50), 10, A(L))
d.saveas(os.path.join(pasta, "medidas.dxf"))
# bloco girado dentro de bloco em escala desigual: o ezdxf aproxima, aqui a conta é exata
m.delete_all_entities(); m.add_blockref("PAR", (0, 0), {"xscale": 2}); d.saveas(os.path.join(pasta, "torto.dxf"))
d = ezdxf.new("R2010"); m = d.modelspace(); d.header["$INSUNITS"] = 0
m.add_lwpolyline([(0, 0), (500, 0), (500, 300), (0, 300)], close=True); m.add_line((8430000, 490000), (8430100, 490000)); m.add_lwpolyline([(8430000.25, 490000.5), (8430400.25, 490000.5), (8430400.25, 490250.5), (8430000.25, 490250.5)], close=True)
d.saveas(os.path.join(pasta, "cm.dxf"))
