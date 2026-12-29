# Projeto do Revit por especificação (`ImperiumRevitEspecificacao`)

Um JSON descreve a edificação; uma chamada monta modelo, vistas, cotas, tabelas, folhas, PDF e CSV, confere a prancha e devolve o resumo.
Serve a **edificação térrea de arquitetura simples**: paredes retas, portas, janelas, pisos, laje plana, calçada, platibanda.

```smalltalk
ImperiumRevitProjeto monta: 'C:\x\CASA.json'.            "caminho ou o próprio texto JSON; recusa .rvt que já existe"
e := ImperiumRevitEspecificacao de: 'C:\x\CASA.json'.
e valida.                                           "lista de erros do texto, sem Revit; vazia = pode montar"
e monta.   e refaz.                                 "refaz = monta por cima do .rvt que existir"
e atualiza.                                         "JSON mudado: no modelo montado, só altera o que mudou"
e entrega.                                          "depois de acertos à mão: folha, conferência, salvar, PDF e CSV de novo"
```

O Revit tem de estar no ar (`ImperiumRevitVivo abreRevit: 47105`, `ImperiumRevitVivo espera: 100`). A montagem leva de 10 a 70 s conforme a memória livre.

## Exemplo completo

<!-- exemplo -->
```json
{"arquivo": "C:\\x\\LOJA_R00.rvt", "obra": "LOJA", "autor": "RESPONSÁVEL",
 "paredes": [{"contorno": [7, 4]}, {"de": [5, 0], "ate": [5, 4]}],
 "portas": [{"marca": "P1", "em": [2.5, 0], "medida": [0.9, 2.1]}, {"marca": "P2", "em": [5, 1], "medida": [0.7, 2.1], "abre": "DEPÓSITO"}],
 "janelas": [{"marca": "J1", "em": [[1.2, 4], [3.6, 4]], "medida": [1.2, 1]}, {"marca": "J2", "em": [7, 2.8], "medida": [0.6, 0.6], "peitoril": 1.6}],
 "laje": {"beiral": 0.3},
 "ambientes": [["LOJA", 2.4, 1.9], ["DEPÓSITO", 6, 1.6]]}
```

## Campos

Medidas em **metro**; pontos `[x, y]`; x para leste, y para norte. Campo com nome errado é acusado por `valida`, e campo com valor de tipo errado também (texto onde vai número, `true` onde vai lista, número onde vai texto):
nada com tipo errado chega à montagem. Só `arquivo` e `paredes` são obrigatórios.

| Campo | Conteúdo | Sem ele |
|---|---|---|
| `arquivo` | caminho do `.rvt` | obrigatório |
| `obra` `cliente` `autor` `data` `revisao` `numero` `endereco` | dados do projeto e do carimbo | obra `PROJETO`, data de hoje, `R00`; `autor` fica vazio e a conferência acusa |
| `escala` | escala das vistas que não disserem a sua | 50 |
| `niveis` | `[["Térreo", 0], ["Cobertura", 2.8]]`: a base e o topo das paredes, nessa ordem | esses dois |
| `paredes` | `{"nome", "contorno", "esp"}` pelas faces **externas**: `[comprimento, largura]` com o canto em 0,0, ou lista de pontos. `{"nome", "de", "ate", "esp"}` pelo **eixo**; a ponta que cai dentro da parede que encontra vai sozinha ao eixo dela. `altura` = fixa; `tipo` = regex do tipo do modelo | nome `ext` e 0,15 no contorno; `int<n>` e 0,10 na solta; até o topo |
| `portas` | `{"marca", "em", "medida": [largura, altura], "abre", "dobradica", "parede", "tipo"}` | |
| `janelas` | `{"marca", "em", "medida", "peitoril", "parede", "tipo"}` | peitoril 1,10 |
| `piso` `laje` | `{"esp"}` e `{"esp", "beiral"}`, no primeiro contorno; `false` tira | 0,10, sem beiral |
| `calcada` | `{"largura", "esp", "desloca"}`, em volta do contorno | não tem; `true` = 0,60, 0,08, 5 cm abaixo do piso |
| `platibanda` | `{"altura", "esp", "tipo"}`, sobre a beira da laje | não tem; `true` = 0,60 e 0,15 |
| `pisos` | outros pisos e lajes: `{"nome", "contorno", "furo", "esp", "nivel", "desloca"}` | |
| `ambientes` | `["NOME", x, y]` ou `{"nome", "em", "numero", "area"}`; com `area`, a conferência compara (0,05 m²) | números 01, 02… |
| `vistas` | lista; ver abaixo | planta, corte AA, fachada sul e perspectiva |
| `textos` | `{"na": vista, "em", "diz", "altura" em mm}` | altura 2,5 |
| `tabelas` | `"ambientes"` `"portas"` `"janelas"` `"paredes"` `"pisos"`, ou `{"tabela", "categoria", "campos", "ordem", "totais"}` | as três primeiras que tiverem linha |
| `folhas` | `{"numero", "nome", "titulo", "formato", "vistas", "poe", "escala", "pdf"}` | uma, com tudo |
| `pasta` `csv` | onde saem PDF e CSV; nome do CSV | a pasta do `.rvt`; `QUANTIDADES.csv` |

**Portas e janelas**
- `em`: ponto `[x, y]` perto da parede (a parede é achada sozinha); lista de pontos = várias peças iguais; número = posição ao longo da parede, e então
  `parede` é obrigatória.
- `parede`: `"int2"`, `"ext/1"` (lado do 1º ao 2º ponto; em `[comprimento, largura]`: 1 sul, 2 leste, 3 norte, 4 oeste) ou por lado, `"ext/sul"`.
- A marca é do **tipo**: peças de mesma marca têm a mesma medida e viram uma linha na tabela.
- `abre`: nome do ambiente, `"dentro"`, `"fora"`, `"norte"`…, ou ponto. Sem ele, a porta do contorno abre para dentro e a interna fica como o Revit puser.
- `dobradica`: `"norte"`… ou ponto. Sem ela, do lado da parede mais próxima, se ficar a menos de 1 m do vão.

**Vistas**: cada item tem um destes, mais `escala`:
- `{"planta": "PLANTA BAIXA", "cotas", "etiquetas", "preenche"}`: `cotas` = `true`, `false` ou os lados de fora (`["sul", "oeste"]`);
  `preenche` = cinza, `false` ou regex de um padrão de hachura (`"diagonal"`).
- `{"corte": "CORTE AA", "y": 2.1, "olha": "sul"}` corta ao longo de x; `"x": 3` corta ao longo de y (`"olha": "leste"`); `de` e `ate` = linha livre.
  Sem linha, vai no lado maior, onde não cruza etiqueta de ambiente nem número de cota; dita uma linha que cruza, a conferência acusa. `cotas` = `false` ou o ponto `[x, y]`; sem ele, o lugar livre é achado sozinho.
- `{"fachada": "sul", "nome": "FACHADA FRONTAL"}`.
- `{"perspectiva": "PERSPECTIVA", "azimute": 300, "elevacao": 30}`: isométrica; de onde se olha (0 leste, 90 norte, 270 sul).

**Folhas**: a disposição é automática, pelo tamanho real de cada desenho, com as tabelas na coluna acima do carimbo. Sem `formato`, o menor de A3 a A0 em que
tudo cabe; o que não couber no formato pedido vai no seguinte, com nota. `vistas` = nomes das vistas e das tabelas da folha. `poe` = `{"CORTE AA": [450, 300]}`
fixa o centro do desenho em mm. PDF: `<OBRA>_<numero>_<revisao>.pdf`.

## Código por cima

```smalltalk
e := ImperiumRevitEspecificacao de: 'C:\x\CASA.json'.
e modelo: [:p | p parede: 'mureta' de: 0@6 ate: 4@6 esp: 0.1 altura: 1 tipo: nil];     "junto com as paredes, antes das vistas"
	prancha: [:p | p cota: 'c1' na: 'PLANTA BAIXA' em: 2@1 sentido: #x];                "antes de a folha se dispor"
	monta.
"ou depois, sem refazer nada:"
ImperiumRevitProjeto atual texto: 'n1' na: 'PLANTA BAIXA' em: 1@1 diz: 'PISO CERÂMICO' altura: 2.
e entrega.
```

Chaves do que a especificação cria, para alterar com as mensagens de `ImperiumRevitProjeto`: `ext/1`, nome da parede solta; `porta/P1`, `porta/P1-2` (a 2ª peça da mesma marca);
`janela/J1`; `ambiente/NOME` (repetido: `NOME#2`); `piso`, `laje`, `calcada`, `platibanda/1`; `vista/NOME`; `folha/ARQ-01`.

## Limites
- `atualiza` só apaga o que saiu do JSON se a montagem foi feita na mesma sessão do Imperium; o que veio de código à mão nunca é apagado.
- Fora do formato, porque a biblioteca não faz: vários pavimentos, telhado inclinado, escada, forro, guarda-corpo, estrutura, instalações, terreno, parede curva.
  Parede inclinada em planta é modelada, mas não entra na cota automática nem na conferência de sobreposição.
- O Revit deixa cópias `<nome>.0001.rvt` a cada vez que salva.
