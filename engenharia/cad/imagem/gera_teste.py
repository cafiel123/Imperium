"""Desenho sintético do teste do módulo imagem: gera_teste.py <pasta>. Grava imagem.dxf, extra.dxf (o mesmo mais os casos em que o
resultado daqui é outro de propósito), foto.png e foto.jpg."""
import os, struct, sys
import ezdxf
from ezdxf import xclip
from ezdxf.enums import TextEntityAlignment as TA
from PIL import Image

pasta = sys.argv[1]
png, jpg = os.path.join(pasta, "foto.png"), os.path.join(pasta, "foto.jpg")
im = Image.new("RGB", (120, 80), (30, 120, 200))
for x in range(60):
    for y in range(40):
        im.putpixel((x, y), (220, 40, 40))
im.save(png); im.save(jpg, quality=95)

def gera(extra):
    d = ezdxf.new("R2018", setup=True)
    d.header["$INSUNITS"] = 6; d.header["$PDMODE"] = 35; d.header["$PDSIZE"] = 0.6; d.header["$LTSCALE"] = 1.0
    L = d.layers
    L.add("AZUL", color=5); L.add("VERDE", color=3); L.add("SETE", color=7); L.add("OFF", color=1).off(); L.add("GELO", color=1).freeze()
    L.add("TRACO", color=1, linetype="DASHED"); L.add("TRANSP", color=4).transparency = 0.5; L.add("LARANJA", color=30); L.add("ROXO", color=200); L.add("CONG_VP", color=94)
    m = d.modelspace()
    A = lambda n: {"layer": n}
    # 1 linhas, curvas, tipos de linha
    m.add_line((0, 0), (10, 0), A("AZUL")); m.add_circle((3, 3), 2, A("VERDE")); m.add_arc((8, 3), 2, 30, 200, A("VERDE"))
    m.add_ellipse((14, 3), (3, 1), 0.4, dxfattribs=A("VERDE")); m.add_spline([(18, 1), (20, 5), (22, 1), (24, 5)], dxfattribs=A("VERDE"))
    m.add_line((0, -2), (24, -2), A("TRACO")); m.add_line((0, 7), (10, 7), A("SETE")); m.add_line((0, 8), (10, 8), A("OFF")); m.add_line((0, 9), (10, 9), A("GELO"))
    m.add_circle((30, 3), 2, A("TRACO"))
    # 2 largura, com variação e arco
    m.add_lwpolyline([(0, 12, .4, .4, 0), (5, 12, .4, 1.2, 0), (9, 15, 1.2, 0, 0), (12, 12, 0, 0, 0)], dxfattribs=A("LARANJA"))
    m.add_lwpolyline([(14, 12, .5, .5, 1), (18, 12, .5, .5, 1)], close=True, dxfattribs=A("LARANJA"))
    m.add_lwpolyline([(21, 11, .3, .3, 0), (26, 11, .3, .3, 0), (26, 15, .3, .3, 0), (21, 15, .3, .3, 0)], close=True, dxfattribs=A("LARANJA"))
    # 3 hachuras
    h = m.add_hatch(color=1, dxfattribs=A("AZUL")); h.set_pattern_fill("ANSI31", scale=0.05)
    h.paths.add_polyline_path([(0, 18), (8, 18), (8, 24), (0, 24)], is_closed=True, flags=1); h.paths.add_edge_path(flags=16).add_arc((4, 21), 1.5, 0, 360)
    h = m.add_hatch(color=6); h.set_pattern_fill("AR-SAND", scale=0.02); h.paths.add_polyline_path([(10, 18), (16, 18), (13, 24)], is_closed=True)
    h = m.add_hatch(color=2); h.paths.add_polyline_path([(18, 18), (26, 18), (26, 24), (18, 24)], is_closed=True, flags=1); h.paths.add_polyline_path([(20, 20), (24, 20), (24, 22), (20, 22)], is_closed=True, flags=16)
    m.add_solid([(28, 18), (32, 18), (28, 24), (32, 24)], dxfattribs=A("TRANSP"))
    h = m.add_hatch(color=30); h.set_pattern_fill("HONEY", scale=0.04); h.paths.add_polyline_path([(34, 18), (40, 18), (40, 24), (34, 24)], is_closed=True)
    # 4 textos
    for i, al in enumerate([TA.LEFT, TA.CENTER, TA.RIGHT, TA.MIDDLE, TA.TOP_LEFT, TA.BOTTOM_RIGHT, TA.MIDDLE_CENTER]):
        m.add_text(f"Ação {i} gjp", height=0.6, dxfattribs={"layer": "ROXO", "style": "OpenSans"} if i == 6 else A("ROXO")).set_placement((5 + 7 * i, 28), align=al)
    m.add_text("AJUSTADO", height=0.6, dxfattribs=A("ROXO")).set_placement((0, 30), (8, 31), align=TA.FIT)
    m.add_text("GIRADO", height=0.8, rotation=35, dxfattribs={"layer": "ROXO", "width": 0.7}).set_placement((12, 30))
    for i in range(9):
        m.add_mtext("Texto corrido que quebra na " + ("largura da caixa de texto" if extra else "segunda metade comprida") + "\\Psegunda linha", dxfattribs={"layer": "ROXO", "char_height": 0.4, "width": 5, "attachment_point": i + 1, "insert": (3 + 8 * (i % 3), 44 - 4 * (i // 3))})
    if extra: m.add_mtext(r"{\fArial|b1|i0|c0|p34;Negrito} normal \H1.5x;maior\H0.4; \C1;vermelho \S1/2; \W0.7;estreito \Q15;inclinado\P\pxqc;centrado no meio", dxfattribs={"layer": "ROXO", "char_height": 0.4, "width": 12, "insert": (28, 44)})
    m.add_mtext(r"\A1;4,20", dxfattribs={"layer": "ROXO", "char_height": 0.6, "attachment_point": 5, "insert": (32, 38), "rotation": 90})
    # 5 bloco: camada 0, por bloco, escala desigual, matriz, atributo
    b = d.blocks.new("PECA"); b.add_line((0, 0), (1, 0)); b.add_circle((.5, .5), .3, {"color": 0}); b.add_lwpolyline([(0, 0), (1, 0), (1, 1), (0, 1)], close=True, dxfattribs=A("VERDE")); b.add_line((0, 1), (1, 2), A("OFF"))
    b.add_attdef("COD", (0, -.5), dxfattribs={"height": .3})
    r = m.add_blockref("PECA", (0, 48), {"layer": "LARANJA", "color": 4}); r.add_auto_attribs({"COD": "P-01"})
    m.add_blockref("PECA", (3, 48), {"layer": "LARANJA", "xscale": 3, "yscale": 1, "rotation": 20})
    m.add_blockref("PECA", (10, 48), {"layer": "LARANJA", "column_count": 4, "row_count": 2, "column_spacing": 1.5, "row_spacing": 2.5})
    m.add_blockref("PECA", (18, 48), {"layer": "OFF"}); m.add_blockref("PECA", (20, 48), {"layer": "AZUL", "yscale": -1})
    r = m.add_blockref("PECA", (24, 48), {"layer": "AZUL", "xscale": 3, "yscale": 3}); xclip.XClip(r).set_block_clipping_path([(0.2, 0.2), (0.8, 0.9)])
    # 6 cota, chamada, linha múltipla, máscara, ponto, faces
    m.add_linear_dim((0, 56), (0, 54), (6, 54), dimstyle="EZDXF", override={"dimtxt": .4, "dimasz": .3}, dxfattribs=A("VERDE")).render()  # o gráfico da cota fica na camada 0, por bloco
    m.add_leader([(10, 54), (12, 56), (14, 56)], dimstyle="EZDXF", override={"dimasz": .4}, dxfattribs=A("VERDE"))
    ml = m.add_mline([(16, 54), (22, 54), (22, 57)], close=False, dxfattribs=A("VERDE"))
    m.add_line((26, 55), (32, 55), A("VERDE"))
    if extra: m.add_wipeout([(28, 54), (30, 54), (30, 56), (28, 56)])
    m.add_point((34, 55), A("VERDE"))
    m.add_3dface([(36, 54), (38, 54), (38, 56), (36, 56)], dxfattribs={"layer": "VERDE"})
    pf = m.add_polyface(A("AZUL")); pf.append_face([(40, 54, 0), (42, 54, 0), (42, 56, 0), (40, 56, 0)])
    pm = m.add_polymesh((3, 2), A("AZUL"))
    for i in range(3):
        for j in range(2):
            pm.set_mesh_vertex((i, j), (44 + i, 54 + 2 * j, 0))
    m.add_ray((0, 60), (1, .2), A("VERDE")); m.add_xline((35, 60), (1, 0), A("VERDE"))
    q = m.add_multileader_mtext("Standard"); q.set_content("CHAMADA 1", char_height=.5, color=1); q.set_leader_properties(color=3); q.set_arrow_properties(size=.4)
    from ezdxf.render import mleader; from ezdxf.math import Vec2
    q.add_leader_line(mleader.ConnectionSide.left, [Vec2(38, 28)]); q.build(insert=Vec2(42, 31))
    # 7 imagens: PNG, JPG e uma que não existe
    for i, f in enumerate([png, jpg, r"C:\nao\existe.png"]):
        m.add_image(d.add_image_def(f, (120, 80)), (0 + 8 * i, 64), (6, 4), dxfattribs=A("VERDE"))
    # 8 ordem de desenho: o quadrado azul foi feito depois e mandado para trás
    v = m.add_hatch(color=1); v.paths.add_polyline_path([(30, 64), (34, 64), (34, 68), (30, 68)], is_closed=True)
    t = m.add_hatch(color=5); t.paths.add_polyline_path([(32, 66), (37, 66), (37, 70), (32, 70)], is_closed=True)
    m.set_redraw_order({t.dxf.handle: "1"})
    m.add_circle((10, 3), .8, A("CONG_VP"))
    # 9 objeto com gráfico proxy (o que o Civil 3D deixa no DWG)
    c = lambda t, b: struct.pack("<2L", len(b) + 8, t) + b
    v3 = lambda *x: struct.pack("<3d", *x)
    def s4(t):
        b = t.encode("utf-16-le") + b"\0\0"
        return b + b"\0" * (-len(b) % 4)
    g = c(14, struct.pack("<L", 1)) + c(6, struct.pack("<L", 3) + v3(40, 64, 0) + v3(44, 64, 0) + v3(44, 67, 0)) + c(22, struct.pack("<L", 0xC20000FF)) + c(2, v3(42, 66, 0) + struct.pack("<d", 1.0) + v3(0, 0, 1))
    g += c(20, struct.pack("<L", 1)) + c(7, struct.pack("<L", 3) + v3(45, 64, 0) + v3(47, 64, 0) + v3(46, 66, 0)) + c(4, v3(46, 68, 0) + struct.pack("<d", 1.0) + v3(0, 0, 1) + v3(1, 0, 0) + struct.pack("<dL", 1.5, 0))
    g += c(36, v3(40, 69, 0) + v3(0, 0, 1) + v3(1, 0, 0) + struct.pack("<3d", .6, 1, 0) + s4("PROXY ção"))
    if extra: g += c(5, v3(48, 64, 0) + v3(49, 65, 0) + v3(50, 64, 0) + struct.pack("<L", 0))
    g += c(29, struct.pack("<16d", 1, 0, 0, 0, 0, 1, 0, 3, 0, 0, 1, 0, 0, 0, 0, 1)) + c(3, v3(48, 64, 0) + v3(49, 65, 0) + v3(50, 64, 0)) + c(31, b"")
    g = struct.pack("<2L", len(g) + 8, 9) + g
    # pranchas
    p = d.layout("Layout1"); p.page_setup(size=(420, 297), margins=(0, 0, 0, 0), units="mm")
    p.add_lwpolyline([(5, 5), (415, 5), (415, 292), (5, 292)], close=True, dxfattribs=A("AZUL")); p.add_text("PRANCHA", height=5, dxfattribs=A("ROXO")).set_placement((20, 15))
    w = p.add_viewport((110, 180), (180, 120), (12, 6), 22, status=2); w.dxf.layer = "0"; w.freeze("CONG_VP")
    w = p.add_viewport((310, 180), (180, 120), (12, 20), 30, status=3); w.dxf.view_twist_angle = 30
    w = p.add_viewport((110, 70), (100, 80), (12, 6), 22, status=4); circ = p.add_circle((110, 70), 38, A("VERDE")); w.dxf.clipping_boundary_handle = circ.dxf.handle; w.dxf.flags = w.dxf.flags | 65536
    saida = os.path.join(pasta, "extra.dxf" if extra else "imagem.dxf"); d.saveas(saida)
    # o proxy entra direto no texto do DXF, no fim das entidades do model
    tx = open(saida, encoding="utf-8").read()
    dono = m.block_record_handle
    hx = g.hex().upper(); ped = "".join(f"310\n{hx[i:i+254]}\n" for i in range(0, len(hx), 254))
    ent = f"0\nACAD_PROXY_ENTITY\n5\nFFF0\n330\n{dono}\n100\nAcDbEntity\n8\nAZUL\n100\nAcDbProxyEntity\n90\n498\n91\n500\n92\n{len(g)}\n{ped}93\n0\n94\n0\n"
    i = tx.index("\nENTITIES\n") + len("\nENTITIES\n"); j = tx.index("  0\nENDSEC", i) if "  0\nENDSEC" in tx[i:] else tx.index("\n0\nENDSEC", i) + 1
    open(saida, "w", encoding="utf-8", newline="\n").write(tx[:j] + ent + tx[j:])

gera(False); gera(True)
