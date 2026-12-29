"Desenho de exemplo com todos os tipos de entidade, uma folha A3 com carimbo e uma A4 retrato. Responde o ImperiumDesenho; quem chama grava (dxf:, dwg:, pdf:)."
| d m a b c f g p |
d := ImperiumDesenho novo: 'm'.
d camada: 'FINA' cor: 1 espessura: 0.1; camada: 'TRACEJADA' cor: 1 espessura: 0.1 tipo: 'TRACEJADA'; camada: 'EIXO' cor: 1 espessura: 0.1 tipo: 'TRACO-PONTO';
	camada: 'TEXTO' cor: 2 espessura: 0.2; camada: 'MÉDIA' cor: 3 espessura: 0.3; camada: 'GROSSA' cor: 6 espessura: 0.6; camada: 'COR' cor: 8.
d usa: {#textos->'TEXTO'. #cotas->'TEXTO'. #titulos->'TEXTO'. #hachuras->'COR'. #quadros->'MÉDIA'. #molduras->'GROSSA'}.
d bloco: 'EIXO-ID' escala: 50 faz: [:x | x circulo: 0@0 raio: 0.2; atributo: 'N' em: 0@0 altura: 2.5 valor: '?'. (x itens detect: [:e | e tipoDxf = 'ATTDEF']) alinha: #meio].
m := d modelo.

"vista 1 (1:50): geometria, textos, hachuras, cotas em cadeia"
a := m na: 0@0 escala: 50 faz: [:v | | r |
	r := ImperiumDesRegiao new mais: #(#(0 0 6 0.15) #(0 3.85 6 4) #(0 0 0.15 4) #(5.85 0 6 4) #(3 0 3.15 4)); menos: #(#(1 0 1.9 0.15) #(3 1 3.15 1.8) #(3.8 3.85 5.3 4)).
	v preenche: r cor: #(232 140 100) contorno: 'GROSSA'.
	v camada: 'FINA'; porta: 1@0.15 fechada: 1.9@0.15 aberta: 1@1.05; porta: 3.15@1 fechada: 3.15@1.8 aberta: 3.95@1.
	v linhas: #(#(3.8 3.85 5.3 3.85) #(3.8 4 5.3 4) #(3.8 3.925 5.3 3.925)).
	v camada: 'EIXO'; linha: -0.4@2.6 ate: 6.4@2.6.
	v camada: 'FINA'; inserir: 'EIXO-ID' em: 6.6@2.6 atributos: {'N'->'A'}.
	(v inserir: 'EIXO-ID' em: -0.6@2.6 atributos: {'N'->'B'}) gira: 0.
	v textos: #('SALA DE ESTAR' 'A = 10,55 m²' 'PISO CERÂMICO') em: 1.5@3.2 alturas: #(3.5 2.5 2.5).
	v textos: #('COZINHA' 'A = 9,99 m²') em: 4.7@3.2 alturas: #(3.5 2.5).
	v nivelEmPlanta: 0 em: 0.6@1.7.
	v hachura: {#(4.4 0.4 5.6 1.6). (v camada: 'FINA'; circulo: 5@1 raio: 0.3)} padrao: 'ANSI31'.
	v retangulo: #(4.4 0.4 5.6 1.6).
	v cotasX: #(0 0.15 1 1.9 3 3.15 5.85 6) y: 0 linha: -0.6; cotasX: #(0 6) y: 0 linha: -0.95; cotasX: #(0 3.8 5.3 6) y: 4 linha: 4.6.
	v cotasY: #(0 0.15 3.85 4) x: 0 linha: -1; cotasY: #(0 1 1.8 4) x: 6 linha: 7.1.
	v camada: 'GROSSA'; corte: 'A' de: -1.7@2 ate: -1.4@2 seta: 0@1; corte: 'A' de: 7.8@2 ate: 7.5@2 seta: 0@1].

"vista 2 (1:25): curvas, chamada, cotas alinhada, angular, raio e diâmetro"
b := m na: 20@0 escala: 25 faz: [:v |
	v camada: 'MÉDIA'; polilinha: {0@0. 1.2@0. 1.2@0.6. 0.4@0.6} bulges: #(0 0.4142 0 0) fechada: true.
	(v hachura: {{0.2@0.1. 0.9@0.1. 0.9@0.4. 0.2@0.4}. #(0.4 0.2 0.6 0.3)} cor: #(150 195 235)).
	v cota: 1.2@0.6 ate: 0.4@0.6 linha: 0.8@0.85.
	v cota: 0.4@0.6 ate: 0@0 linha: -0.05@0.45.
	v circulo: 2@0.4 raio: 0.35; cotaDiametro: 2@0.4 raio: 0.35 angulo: 30.
	v arco: 3@0.1 raio: 0.6 de: 20 ate: 160; cotaRaio: 3@0.1 raio: 0.6 angulo: 90.
	v elipse: 2@ -0.5 raioX: 0.5 raioY: 0.2 gira: 20.
	v linha: 0@ -0.8 ate: 0.9@ -0.8; linha: 0@ -0.8 ate: 0.7@ -0.3; cotaAngular: 0@ -0.8 de: 0.9@ -0.8 ate: 0.7@ -0.3 raio: 0.6.
	v camada: 'TRACEJADA'; linha: -0.2@ -1 ate: 3.8@ -1.
	v camada: 'FINA'; pontoEm: 3@0.1.
	v chamada: #('CHAPA DE AÇO Ø 12,5' 'ESP. 3 mm') de: 2.4@ -0.35 a: 2.8@ -0.55.
	(v polilinha: {3.3@ -0.2. 3.8@ -0.2. 3.8@0.3}) largura: 0.03.
	v seta: 0.2@1.05 ate: 0.9@1.05.
	(v texto: 'texto girado 45°' em: 3.5@0.5 altura: 2.5) gira: 45].

"vista 3 (1:50): corte com níveis e fundo em cor"
c := m na: 0@ -12 escala: 50 faz: [:v |
	v preenche: {-0.6@2.89. 3@4.15. 6.6@2.89. 6.6@2.99. 3@4.25. -0.6@2.99} cor: #(196 98 72) contorno: 'GROSSA'.
	v preenche: (ImperiumDesRegiao new mais: #(#(0 0 0.15 2.8) #(5.85 0 6 2.8) #(0 2.8 6 2.9)); menos: #(0 1 0.15 2.2)) cor: #(232 140 100) contorno: 'GROSSA'.
	v hachura: #(-1 -0.6 7 -0.15) cor: #(222 196 145).
	v camada: 'MÉDIA'; linha: -1@ -0.15 ate: 7@ -0.15.
	v nivel: 0 em: 3@0; nivel: 2.8 em: 3@2.8; nivel: -0.15 em: 6.6@ -0.15.
	v linha: 0.15@0 ate: 5.85@0.
	v cotasY: #(-0.15 0 1 2.2 2.8 2.9) x: 0 linha: -1.2; cotasX: #(0.15 5.85) y: 1 linha: 1].

f := d folha: 'ARQ-01' formato: 'A3'. f moldura.
f vista: a centro: 125@215 titulo: 'PLANTA BAIXA'.
f vista: c centro: 125@80 titulo: 'CORTE AA'.
(f vista: b centro: 320@235 titulo: 'DETALHES') congela: 'EIXO'.
p := f quadro: 'QUADRO DE ESQUADRIAS' colunas: #(14 60 26 14 50) cabecalho: #('CÓD.' 'TIPO' 'L × H (m)' 'QTD.' 'LOCAL')
	linhas: #(#('P1' 'Porta de abrir, madeira' '0,90 × 2,10' 2 'Sala') #('J1' 'Janela de correr, alumínio e vidro' '1,50 × 1,20' 1 'Cozinha, área de serviço e circulação dos fundos')) em: 235@168.
p := f legenda: 'LEGENDA' itens: {'Alvenaria'->#(232 140 100). 'Solo'->#(222 196 145). 'Piso existente'->'ANSI31'} em: p.
f notas: 'NOTAS' itens: #('Medidas e níveis em metros; as cotas prevalecem sobre a escala.' 'Paredes em alvenaria de bloco cerâmico com 0,15 m acabada, inclinação i = 35 %.') em: 320@(p y + 29.5) largura: 85.
f norte: 390@80 raio: 6.
f carimbo: {'OBRA'->'EDIFICAÇÃO DE EXEMPLO'. 'LOCAL'->'RUA PROJETADA, LOTE 12,00 × 25,00 m'. 'DISCIPLINA'->'PROJETO ARQUITETÔNICO'. 'TITULO'->'PLANTA, CORTE E DETALHES'. 'DATA'->'26/12/2026'. 'REVISAO'->'R00'}.

g := d folha: 'ARQ-02' formato: 'A4' retrato: true. g moldura.
g vista: c centro: 114@200 titulo: 'CORTE AA'.
g mtexto: 'Parágrafo com quebra automática, acento e símbolo: área ≥ 10 m², Ø 12,5 mm, 35 °C.
Segunda linha {entre chaves} e barra \ invertida.' em: 40@110 altura: 3 largura: 120.
#(#esquerda #centro #direita #meioEsquerda #meio #meioDireita #topoEsquerda #topo #topoDireita) withIndexDo: [:k :i | | q |
	q := (60 + (i - 1 \\ 3 * 50)) @ (90 - (i - 1 // 3 * 8)).
	g pontoEm: q.
	g texto: k asString em: q altura: 2.5 alinha: k].
g carimbo: {'OBRA'->'EDIFICAÇÃO DE EXEMPLO COM NOME COMPRIDO QUE PRECISA APERTAR PARA CABER NA LARGURA DO CARIMBO'. 'TITULO'->'CORTE AA'. 'DATA'->'26/12/2026'. 'REVISAO'->'R00'}.
d
