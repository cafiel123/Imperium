# Módulo geo: georreferência e terreno sem Civil 3D

Conversão de `georref.py` e `terreno_offline.py` (biblioteca Python de referência, fora deste repositório) para Smalltalk (Cuis 7.8, categoria `Imperium-Cad`). O Python é o gabarito do teste.

| Arquivo | O que é |
|---|---|
| `Imperium-Geo.st` | as 6 classes: `ImperiumGeorref`, `ImperiumTin`, `ImperiumTinDelaunay`, `ImperiumTinPerfil`, `ImperiumTinVolume`, `ImperiumTinUtil` |
| `carrega.st` | carrega o módulo (`ChangeSet fileIn: '…\engenharia\cad\geo\carrega.st' asFileEntry`) |
| `teste.st` | compara com o Python: `imperium.sh -bruto -max 0 -f teste.st` → `OK 271 / FALHA 0` |
| `gabarito\` | nuvens em CSV (sementes fixas) e saídas do Python de referência (o `gera_gabarito.py` que as refaz não vem neste repositório) |

Requer da imagem: `Imperium-Sistema` (`ImperiumArquivo`, `ImperiumJson`, `ImperiumTexto`, `ImperiumErro`, `ImperiumProcesso` só no teste) e `ImperiumTabela`. Nenhuma extensão de classe de outro pacote.

## Georreferência

```smalltalk
ImperiumGeorref texto: '0,0=10,5; 10,0=19.99390827,5.348994967'
"ImperiumGeorref giro 2,000000°, escala 1,00000000, translação (10,0000; 5,0000), 2 pares, resíduo máximo 0,0 cm"
(ImperiumGeorref texto: '…') lisp          "'(cav-georref 1.9999999999 1.000000000000 10.000000 5.000000)', igual ao Python"
ImperiumGeorref pares: {0@0 -> (10@5). 1@0 -> (11@5)}     "ou {{x. y}. {e. n}}"
```
- Escala 1 por padrão; `escala: 0.01` (desenho em cm); `escalaLivre` calcula (só para conferir).
- `giro` (graus), `escala`, `tx`, `ty`, `residuos`, `residuoMaximo` (m), `aceitavel` (false com 3 pares ou mais e resíduo acima de 5 cm), `tabela`, `relatorio` (a tela do Python), `aplica: ponto`, `aplicaTodos: pontos`, `gravaLisp: caminho`.
- Aplicar no DWG é do módulo `plota` (fase 2): usar o texto de `lisp`.

## Terreno

```smalltalk
| t | t := ImperiumTin deCsv: '…\nuvem_1300.csv'.                    "x;y;z por linha, decimal , ou ."
t perfil: '495410.5,8411610.25;495480,8411700;…' passo: 1;
  volumePlano: 13 poligono: '495420,8411615;495555,8411622.5;…' malha: 0.25 empolamento: 1.25. t
"ImperiumTin 1.300 pontos, 2.580 triângulos, cota 8,439 a 19,830, área 24.894,97 m² | perfil 324,55 m, 324 estacas,
 cota 9,300 a 16,536, 60 fora da TIN | plano 13,000: corte 16.902,72 m³, aterro 10.228,14 m³, área 12.287,50 m²,
 corte empolado 21.128,40 m³"
t cotaX: 495480 y: 8411700            "9.889571729749209; nil fora da superfície"
t gravaEm: 'C:\…\pasta'               "pontos.csv, perfil.csv, perfil.svg, terreno.json; devolve os caminhos"
```
- `ImperiumTin pontos: colecaoDeXYZ` (entrada para a fase 2) e `ImperiumTin limpa: pontos ignoraZ0: true` (a limpeza que o Python faz nos pontos do DWG: tira Z = 0 e repetidos em 3 casas).
- `arestaMax: m` (descarta triângulo da borda; nil = sem limite; apaga perfil e volume já calculados, porque deixam de valer), `triangulos`, `quantosTriangulos`, `area2d`, `cotaMinima`, `cotaMaxima`, `cotaEm: ponto`, `pontos`, `linhasIgnoradas`, `milissegundos`.
- `perfil:` / `perfil:passo:` → `ImperiumTinPerfil`: `pontos` ({estaca. x. y. cota}), `extensao`, `semCota`, `tabela`, `csv`, `svg`, `svgPlano: cota`.
- `volumePlano:poligono:` (malha 0,25 m) → `ImperiumTinVolume`: `corte`, `aterro`, `corteEmpolado`, `areaPoligono`, `areaAmostrada`, `areaSemCota`, `completo` (false = mais de 1 % do polígono fora da superfície).
- Polígono e polilinha em texto usam ponto decimal (`x,y;x,y`), como no Python; também aceitam coleção de pontos.

## Triangulação
Delaunay incremental (Bowyer-Watson com vértice no infinito, pontos em ordem de Hilbert), sobre coordenadas com origem na média. O sinal de cada conta é decidido em ponto flutuante quando passa do limite de erro e em inteiros exatos quando não passa; por isso grade regular, pontos em linha e coordenada UTM não quebram a malha. `t malha problemas` confere a estrutura e a condição de Delaunay (0 = correta); `t malha exatos` conta as contas exatas.

## Conferido contra o Python
- Georref: 27 casos, tela inteira igual (inclui a linha LISP); giro de 2° + (10; 5) recuperado com resíduo 0.
- Nuvem de 1.300 pontos em UTM: os mesmos 2.580 triângulos; cota em 600 pontos sorteados e no perfil com diferença máxima de 3,6e-15 m; área e volumes dentro de 1e-12 relativo. `pontos.csv` e `perfil.csv` idênticos byte a byte. Também com `arestaMax`, polígono saindo da superfície e 20.000 pontos.
- Sólidos de 2.400 m³ exatos: cunha 2.400,00 e pirâmide 2.400,21 nos dois programas (0,21 é da malha de 0,25 m).
- 400 nuvens degeneradas (repetidos, em linha, mesmo círculo): malha correta e área igual à da envoltória.

## Tempo

| | Imperium | Python |
|---|---|---|
| Triangular 1.300 pontos | 11 a 15 ms | 7 ms (scipy, em C) |
| Triangular 20.000 pontos | 190 a 250 ms | 166 ms |
| Grade regular de 651 pontos (contas exatas) | 63 a 76 ms | 7 ms |
| Tarefa inteira pela linha de comando (1.300 pontos, perfil e volume) | 0,8 s com o servidor aberto, sem gravar arquivos | 3,3 a 4,3 s (grava CSV, PNG e JSON) |
| `georref` | menos de 0,1 ms por cálculo dentro da imagem | 0,5 s pela linha de comando |

## Diferenças do Python
- Imagem do perfil em SVG, no lugar do PNG do matplotlib.
- Grade regular: a diagonal de cada quadrado é ambígua e pode ser outra; quantidade e área iguais. Em terreno não plano isso muda um pouco a cota dentro do quadrado.
- Pontos repetidos na mesma posição: vale um, os outros são contados na resposta (`repetidos fora`); o que fica pode não ser o que o scipy escolhe.
- Nunca grava por cima (o Python regrava a pasta) e a pasta de saída é sempre informada. Pasta protegida (`IMPERIUM_PROTEGIDOS`, separadas por `;`; `ImperiumTinUtil protegidas:` fixa outra lista) recusada; só `gravaEm:permitirAcervo: true` libera. Nome curto do Windows (`~1`) numa unidade que tem pasta protegida também é recusado.
- Linha do CSV sem 3 números é ignorada e contada (aviso a partir de 2; uma é o cabeçalho). Pares de georreferência coincidentes dão erro, em vez de giro 0.
- `georref.py` não aceita `--par -x,y=…` (precisa de `--par=-x,y=…`); aqui x negativo não tem problema.

## Fora desta fase
Pontos tirados do DWG (`--camadas`, `--perfil-handle`, `--poligono-handle`) e `--aplica` do georref: módulo `plota`, com o leitor do `dxf`. Até 16.777.215 pontos.

Ilhas: nenhuma. O Python só entra para refazer o gabarito.
