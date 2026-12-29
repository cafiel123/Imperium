| d r planta f p k |
k := (ImperiumWin32 variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_cad\M\exemplo'.
d := ImperiumDesenho novo: 'm'. d substitui; camada: 'PAREDE' cor: 6 espessura: 0.6; camada: 'FINA' cor: 1 espessura: 0.1; camada: 'TEXTO' cor: 2 espessura: 0.2; camada: 'COR' cor: 8.
d usa: {#textos->'TEXTO'. #cotas->'TEXTO'. #titulos->'TEXTO'. #quadros->'TEXTO'. #hachuras->'COR'. #molduras->'PAREDE'}.
r := ImperiumDesRegiao new mais: #(#(0 0 5 0.15) #(0 3.85 5 4) #(0 0 0.15 4) #(4.85 0 5 4)); menos: #(#(1 0 1.9 0.15) #(2 3.85 3.5 4)).
planta := d modelo na: 0@0 escala: 50 faz: [:m |
	m preenche: r cor: #(232 140 100) contorno: 'PAREDE'; camada: 'FINA'; porta: 1@0.15 fechada: 1.9@0.15 aberta: 1@1.05; retangulo: #(2 3.85 3.5 4).
	m textos: #('SALA' 'A = 17,39 m²' '±0,00') em: 2.5@2 alturas: #(3.5 2.5 2.5).
	m cotasX: #(0 0.15 1 1.9 4.85 5) y: 0 linha: -0.6; cotasX: #(0 5) y: 0 linha: -0.95; cotasY: #(0 0.15 3.85 4) x: 0 linha: -0.6].
f := d folha: 'ARQ-01' formato: 'A3'. f moldura; vista: planta centro: 130@170 titulo: 'PLANTA BAIXA'.
p := f quadro: 'QUADRO DE ÁREAS' colunas: #(60 26) cabecalho: #('AMBIENTE' 'ÁREA (m²)') linhas: #(#('SALA' 17.39)) em: 300@280.
p := f legenda: 'LEGENDA' itens: {'Alvenaria'->#(232 140 100)} em: p.
f notas: 'NOTAS' itens: #('Medidas em metros; as cotas prevalecem sobre a escala.') em: p largura: 100.
f carimbo: {'OBRA'->'EDIFICAÇÃO DE EXEMPLO'. 'TITULO'->'PLANTA BAIXA'. 'DATA'->'26/12/2026'. 'REVISAO'->'R00'}.
{d confere. d dxf: k , '.dxf'. d dwg: k , '.dwg'. d pdf: k , '.pdf'}
