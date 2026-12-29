"Platô de terraplenagem inteiro num comando: superfície TN, projeto, volumes, planta com curvas cotadas, perfil, quadro, prancha A2, CSV.
 bash 'G:/Meu Drive/Imperium/engenharia/cad/c3d/civil3d.sh' C:/x/roteiro.st     (cópia deste arquivo com os dados trocados; terreno.csv: P;X;Y;Z)
 Só os dados do projeto mudam: pasta, terreno, contorno, cota, eixo. A pasta de saída tem de estar vazia."
| pasta terreno contorno cota eixo pts d m f perfil q r |
pasta := 'C:\x\saida'. terreno := 'C:\x\terreno.csv'.
contorno := {20@15. 60@15. 60@45. 20@45}. cota := 102.5. eixo := {0@30. 80@30}.
pts := ((ImperiumArquivo em: terreno) linhas allButFirst select: [:l | l size > 3]) collect: [:l | ((l findTokens: ';') allButFirst: 1) collect: [:c | c asNumber]].
perfil := {'eixo' -> eixo. 'superficie' -> 'TN'. 'projeto' -> 'PROJETO'. 'em' -> (120@0). 'cota_min' -> 99. 'cota_max' -> 106. 'escala' -> 500. 'exagero' -> 10. 'nome_projeto' -> 'PLATÔ'. 'faixa_projeto' -> 'PLATÔ'. 'cor_projeto' -> '20,60,140'}.

"prancha: folha, planta de base, quadros e carimbo; as marcas @...@ recebem os números do Civil 3D"
d := ImperiumDesenho novo: 'm'. d substitui.
#(#('LIMITE' 7 0.25) #('EIXO' 1 0.3 'TRACO-PONTO') #('TEXTO' 7 0.2) #('COTAS' 7 0.15) #('MOLDURA' 7 0.5) #('PLATO' 5 0.6)) do: [:c | d camada: c first cor: c second espessura: c third tipo: (c size > 3 ifTrue: [c fourth] ifFalse: [nil])].
d usa: {#textos->'TEXTO'. #cotas->'COTAS'. #titulos->'TEXTO'. #quadros->'TEXTO'. #molduras->'MOLDURA'}.
m := d modelo na: 0@0 escala: 250 faz: [:v |
	v camada: 'LIMITE'; retangulo: #(0 0 80 60). v camada: 'EIXO'; linha: eixo first ate: eixo last.
	0 to: 16 do: [:i | v linha: (i * 5)@29.5 ate: (i * 5)@30.5. v texto: 'E' , i printString em: (i * 5 + 0.3)@30.4 altura: 2 alinha: #esquerda].
	v texto: 'EIXO' em: 82@30 altura: 2.5 alinha: #meioEsquerda.
	v cotasX: #(0 20 60 80) y: 0 linha: -2.5; cotasX: #(0 80) y: 0 linha: -4.7; cotasY: #(0 15 45 60) x: 0 linha: -2.5; cotasY: #(0 60) x: 0 linha: -4.7].
f := d folha: 'TER-01' formato: 'A2'. f moldura; vista: m centro: 205@270 titulo: 'PLANTA DO PLATÔ'.
r := ImperiumC3d vistaDoPerfil: perfil na: f centro: 480@300.
f camada: 'TEXTO'; texto: 'PERFIL LONGITUDINAL NO EIXO' em: 480@(r second - 7) altura: 4 alinha: #centro; texto: 'ESCALA HORIZONTAL 1:500     VERTICAL 1:50' em: 480@(r second - 12) altura: 2.5 alinha: #centro.
f norte: 372@112 raio: 9.
q := f quadro: 'QUADRO DE VOLUMES' colunas: #(75 40) cabecalho: #('GRANDEZA' 'VALOR') linhas: #(#('Área do platô (m²)' '@AREA@') #('Cota do platô (m)' '@COTA@') #('Volume de corte (m³)' '@CORTE@') #('Volume de aterro (m³)' '@ATERRO@') #('Saldo: corte - aterro (m³)' '@SALDO@')) em: 409@168.
f notas: 'NOTAS' itens: #('Medidas e cotas em metros.' 'Curvas de nível da superfície TN a cada 0,50 m; mestras a cada 2,50 m, com a cota escrita.' 'Volumes geométricos entre a superfície TN e o platô, sem empolamento e sem taludes.' 'TERR. - PROJ.: positivo = corte; negativo = aterro.') em: 32@98 largura: 150.
f legenda: 'LEGENDA' itens: {'Platô'->'ANSI31'. 'Corte no perfil'->#(245 205 185). 'Aterro no perfil'->#(200 225 190). 'Curva mestra (2,50 m)'->#(120 70 20). 'Curva intermediária (0,50 m)'->#(175 130 85)} em: 215@98.
f carimbo: {'OBRA'->'TERRAPLENAGEM'. 'LOCAL'->'TERRENO DE 80,00 x 60,00 m'. 'DISCIPLINA'->'TERRAPLENAGEM'. 'TITULO'->'PLATÔ DE TERRAPLENAGEM'. 'ESCALA'->'INDICADAS'. 'DATA'->'28/12/2026'. 'REVISAO'->'R00'}.
pasta asDirectoryEntry assureExistence. d dwg: pasta , '\base.dwg'.

"Civil 3D: uma abertura, um lote"
ImperiumC3d abrindo: pasta , '\base.dwg' salvando: pasta , '\PLATO_R00.dwg' limite: 130 fazendo: [:s |
	s lote: {
		'superficie_pontos' -> {'nome' -> 'TN'. 'csv' -> (ImperiumC3d csv: pts em: pasta , '\tn.csv')}.
		'superficie_pontos' -> {'nome' -> 'PROJETO'. 'csv' -> (ImperiumC3d csv: (contorno collect: [:p | {p. cota}]) em: pasta , '\projeto.csv')}.
		'volume' -> {'base' -> 'TN'. 'comparacao' -> 'PROJETO'. 'nome' -> 'VOLUME PLATO'}.
		'estilo' -> {'superficie' -> 'TN'. 'intermediaria' -> 0.5. 'mestra' -> 2.5. 'cor_mestra' -> '120,70,20'. 'cor_intermediaria' -> '175,130,85'. 'camada' -> 'TERRENO'}.
		'estilo' -> {'superficie' -> 'PROJETO,VOLUME PLATO'. 'oculta' -> 'sim'}.
		'contorno' -> {'pontos' -> contorno. 'nome' -> 'PLATÔ\PCOTA 102,50 m'. 'escala' -> 250. 'camada' -> 'PLATO'. 'cor' -> '20,60,140'. 'hachura' -> 'ANSI31'. 'cor_hachura' -> '150,175,205'. 'vertices' -> 'V'. 'cotas' -> 'nao'. 'curvas' -> 'TN'}.
		'rotulos' -> {'superficie' -> 'TN'. 'mestra' -> 2.5. 'escala' -> 250}.
		'perfil_desenho' -> perfil.
		'ordem' -> {'fundo' -> 'PLATO-HACHURA,PERFIL-AREAS'}.
		'preenche' -> {'COTA' -> '102,50'}}.
	s csv: 'QUADRO' cabecalho: 'grandeza;valor' em: pasta , '\VOLUMES.csv'; csv: 'ESTACA' cabecalho: 'estaca;x;y;z_tn' em: pasta , '\PERFIL.csv'.
	s plota: 'TER-01' em: pasta , '\PLATO_R00.pdf']
