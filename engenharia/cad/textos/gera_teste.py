# -*- coding: utf-8 -*-
"""gera_teste.py - desenho e gabarito de expressão regular do teste dos textos (só teste).
Uso: python gera_teste.py <pasta>  -> <pasta>/quadro.dxf (quadro desenhado, chamadas, cotas) e <pasta>/padroes.json (re.search do Python)"""
import json, re, sys
from pathlib import Path
import ezdxf
from ezdxf.math import Vec2

pasta = Path(sys.argv[1])
d = ezdxf.new("R2018", setup=True)
m = d.modelspace()
dados = [["ITEM", "DESCRIÇÃO", "UN", "QTD"], ["1.1", "Tubo Ø110 PVC", "m", "12,50"], ["1.2", "Caixa 60x60", "un"], ["2", "Lastro de brita; \"nº 1\"", "m³", "3,20", "obs."]]
for i, l in enumerate(dados):
    for j, c in enumerate(l):
        (m.add_text(c, height=0.2, dxfattribs={"insert": (j * 5, -i * 0.5 + (j % 3) * 0.05), "layer": "QUADRO"}) if j % 2 == 0
         else m.add_mtext(c, dxfattribs={"insert": (j * 5, -i * 0.5 + 0.1), "char_height": 0.2, "layer": "Quadro_Ç"}))
b = d.blocks.new("CX"); b.add_attdef("N", (0, 0), "x"); b.add_text("CX. 110", height=.1, dxfattribs={"insert": (1, 1)}); b.add_mtext("fundo\\Ptampa", dxfattribs={"insert": (1, 2), "char_height": .1})
for i, (sx, sy, r) in enumerate([(1, 1, 0), (2, 2, 200), (-1, 1, 30), (1, 1, 359)]):
    m.add_blockref("CX", (30 + 10 * i, 0), dxfattribs={"xscale": sx, "yscale": sy, "rotation": r}).add_auto_attribs({"N": f"caixa {i}"})
    e = m.add_linear_dim(base=(0, 10 + i), p1=(0, 9), p2=(0.0123456 * 10 ** (2 * i), 9), override={"dimdec": i}, text=["<>", "", "cota digitada", "~<> cm"][i]); e.render()
ml = m.add_multileader_mtext("Standard"); ml.set_content("Chamada %%c12\\Pduas", style="OpenSans"); ml.add_leader_line(ezdxf.render.mleader.ConnectionSide.left, [Vec2(-20, -15)]); ml.build(insert=Vec2(5, -20))
e = m.add_arc_dim_3p(base=(62, -28), center=(60, -30), p1=(64, -30), p2=(62, -26)); e.render()
d.saveas(pasta / "quadro.dxf")

ps = ["CX ?110|CAIXA 110", "^porta", "janela$", r"\d+,\d{2}", r"\bP\d+\b", r"[^a-z ]{3,}", "a.c", "a*b", "(ab)+c", "(?:x|y){2,3}z", "colou?r", ".*fim", r"\(.+?\)", r"[\d.,]+ m²", "ç|ã", "[À-ÿ]+", r"a\.b", "^$", "", "x{2}", "x{,2}y",
      "x{2,}", r"\s\s", r"^\S+$", "(a|ab)(c|bcd)(d*)$", "(?=.*b)(?=.*c)^a", "a(?!b)", r"[]x]", r"[a\-z]", r"[\w-]+@", "(a*)*b", "(|a)+c", r"\Bta", "Ø ?1[05]", "(?i)ABC", r"[^\d\s]\d", "a??b", r"\t|\n"]
ts = ["CX110", "caixa 110 cm", "Porta P12", "uma JANELA", "12,50 m²", "abc", "ABABC", "xyz xxz yyyz", "Color colour", "(a) (b)", "", "x", "xx", "xxxy", "a  b", "abcd", "acb", "a.b", "a]b", "a-b", "nome-x@y", "Ação ção", "estaca", "ta", "Ø10 Ø 15", "aaaaaaaaaab",
      "linha\nfim", "tab\taqui", "Área É", "Z9", "P1a"]
Path(pasta / "padroes.json").write_text(json.dumps({"padroes": ps, "textos": ts, "casa": [[bool(re.search(p, t, re.I)) for t in ts] for p in ps]}, ensure_ascii=False), encoding="utf-8")
