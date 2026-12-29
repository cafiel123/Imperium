"Civil 3D num comando só: superfícies por pontos, volume, planta de uma folha em PDF, DWG gravado e programa fechado.
 bash 'G:/Meu Drive/Imperium/engenharia/cad/c3d/civil3d.sh' C:/x/roteiro.st     (cópia deste arquivo com os caminhos trocados)
 tn.csv e projeto.csv: x;y;z por linha. base.dwg: desenho já com a folha TER-01 (ImperiumDesenho grava um: módulo desenho)."
ImperiumC3d abrindo: 'C:\x\base.dwg' salvando: 'C:\x\saida\plato.dwg' fazendo: [:s |
	s lote: {
		'superficie_pontos' -> {'nome' -> 'TN'. 'csv' -> 'C:/x/tn.csv'}.
		'superficie_pontos' -> {'nome' -> 'PROJETO'. 'csv' -> 'C:/x/projeto.csv'}.
		'volume' -> {'base' -> 'TN'. 'comparacao' -> 'PROJETO'}}.
	s plota: 'TER-01' em: 'C:\x\saida\plato.pdf']
