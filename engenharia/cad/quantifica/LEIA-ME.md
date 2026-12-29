# Comprimentos e áreas de DWG/DXF por camada (módulo H)

Mede o desenho sem AutoCAD e entrega cada número com o handle da entidade, pronto para memória de cálculo: converte `dwg_quantifica.py`, com a planilha. Só lê o desenho. Situação em 27/12/2026: `teste.st` com **OK 314 / FALHA 0** e `teste_excel.st` com **OK 114 / FALHA 0**.

Carregar: `ChangeSet fileIn: 'G:\Meu Drive\Imperium\engenharia\cad\quantifica\carrega.st' asFileEntry` (numa chamada; usar na seguinte). Carrega o que faltar: `dxf`, a expressão regular do `textos` e o pacote `Compression`. Classes `ImperiumDwgQuantifica` e `ImperiumDwgQuantificaPlanilha`, categoria `Imperium-Cad`; nenhuma extensão de classe de outro pacote.

## API (respostas reais; `T` = pasta de teste)

```smalltalk
| q | q := ImperiumDwgQuantifica de: 'T\casa_t1.dwg'.
"ImperiumDwgQuantifica casa_t1.dwg (Model): 340 entidades, 1139,583 m, 1414,332 m² (1204,510 sem os 46 contornos repetidos)"
(q daCamada: '0.40mm') texto: 3
"handle tipo bloco comprimento_m area_m2 duplicata_de / 1F6 LINE - 0.4 / 1F7 LINE - 0.25 / 1FA LINE - 0.4 / ... mais 6 linhas"
q planilhaEm: 'T\med\q.xlsx' substituindo: true.                "T\med\q.xlsx"
((ImperiumDwgQuantifica de: 'T\casa_t2.dwg') tipos: 'HATCH'; janela: '0,0,9,11'; por: 'bloco'; resumo)
"casa_t2.dwg | fator desenho->m: 1.0 ($INSUNITS 6 = metros) | 13 entidades medidas … - / HACHURA  13  0,000  7,695  7,695"
```

| Opção (refaz a leitura) | Efeito |
|---|---|
| `camadas: 'GRADIL\|MURO'`, `excluir: 'TRACEJ'` | expressão regular no nome da camada, sem diferenciar maiúscula nem acento |
| `tipos: 'LWPOLYLINE,HATCH'` | só esses tipos |
| `espaco: 'ARQ-02'`, `espaco: '*'` | uma prancha; todos os espaços (padrão: Model) |
| `janela: '0,0,9,11'` ou `#(0 0 9 11)` | só o que tem o centro dentro |
| `semBlocos` | não entra nos blocos (padrão: entra em todos os níveis; a camada 0 herda a do bloco) |
| `inclinado` | comprimento em 3D (padrão: em planta) |
| `fator: 0.01` | desenho para metro, quando falta a unidade: a linha impressa avisa `SEM UNIDADE no desenho: adotado 1; informe fator:` |
| `por: 'camada'`, `'camada_tipo'`, `'bloco'` | agrupamento do resumo e da planilha |

| Resultado | Resposta |
|---|---|
| `q resumo` | a tela do script, com o aviso de contorno repetido |
| `q grupos` | `Tabela 7 x 6`: camada, n_entidades, comprimento_m, area_m2, n_com_area, area_m2_sem_duplicata |
| `q entidades` | `Tabela 340 x 13`: espaco, camada, tipo, **handle**, bloco, comprimento_m, area_m2, fechada, vertices, x, y, duplicata_de, nota |
| `q repetidos`, `q fator` | `46`, `#(1.0 '$INSUNITS 6 = metros')` |
| `q avisos` | `{'ACAD_PROXY_ENTITY na camada TOPO não medido' -> 2 . …}` |
| `q gravaEm: 'C:\saida'` | `<nome>_entidades.csv`, `_resumo.csv`, `_quantifica.json` (`nil` = pasta de trabalho) |
| `q planilhaEm: 'C:\x\q.xlsx'` | abas ENTIDADES, RESUMO (CONT.SES e SOMASES sobre ENTIDADES) e FONTE (arquivo, SHA-256, fator, filtros) |
| `q dicionario`, `q desenho` | tudo com os nomes do JSON; o `ImperiumDxf` aberto |

`gravaEm:` e `planilhaEm:` recusam o acervo e arquivo que já existe; `substituindo: true` regrava. Handle de bloco explodido: `C2/PAR/PILAR` (bloco inserido C2, bloco PAR, bloco interno PILAR).

**Contorno repetido**: polilinha + hachura no mesmo lugar somam a área duas vezes. A coluna `duplicata_de` aponta a primeira. No resumo e no CSV, `area_m2_sem_duplicata` desconta só a repetição **na mesma camada**; na planilha a fórmula desconta **qualquer** repetição (regra do script original, mantida). A linha impressa também desconta todas.

## A planilha
Gravada direto pelo Smalltalk (zip + XML), **sem abrir o Excel**: 0,09 s, sem fila do COM e sem memória. Cada fórmula leva o valor já calculado, então lê-se também sem recálculo. Conferida nos dois lados: célula a célula, fórmula e formato contra a do Python (openpyxl) e aberta no Excel, com recálculo completo (`=CONT.SES(ENTIDADES!$B$2:$B$74;A2;ENTIDADES!$C$2:$C$74;B2)`), 114 células iguais ao valor guardado.

## Teste
`imperium.sh -t 900 -max 0 -bruto -f teste.st` (1min13s com o gabarito pronto). São 15 casos (arquivo + opções): as duas casas (cópias), 10.000 entidades, os sintéticos do módulo `dxf` e os do `gera_teste.py` (arcos, extrusão, estilos de hachura, blocos espelhados, em matriz e em escala desigual, 3D, sem unidade, UTM). Para **cada entidade, pelo handle**: comprimento, área, vértices, fechamento, bloco, centro, duplicata e nota; mais resumo, avisos, tela, CSV e planilha.
Tolerância 1e-9 em reta, polilinha, arco e círculo; os dois CSV saem **byte a byte iguais**, incluindo a casa. Curva achatada (ELLIPSE, SPLINE, hachura com arco): até 2e-5.
`teste_excel.st`: à parte, com `nucleo\caixa` carregado, `com.lock` e RAM livre.

### Diferenças em relação ao Python
| Caso | Aqui | Python |
|---|---|---|
| Bloco girado dentro de bloco em escala desigual | comprimento exato (0,6182 m) | aproxima (0,8246 m) |
| ARC de 0 a 360 graus | a volta inteira | 0 |
| Polilinha longe da origem (UTM) | área calculada a partir do primeiro ponto, sem perder algarismo | pelas coordenadas cheias (igual no caso testado) |
| `espaco: '*'` | Model primeiro | ordem interna do arquivo: muda qual das duas repetidas fica como a primeira |
| Entidade sem caixa (polilinha de um vértice) | x e y vazios | `inf` |
| Aviso de unidade | `informe o fator 0.01` | `passe --fator 0.01` |
| Centro de texto e arco em bloco de escala desigual | caixa medida de outro jeito (ver `dxf`) | até 0,7 % |

## Tempo (mediana de 5, DXF já no cache nos dois)
| Tarefa | Imperium | Python |
|---|---|---|
| Resumo por camada da casa | 0,033 s | 2,160 s |
| Planilha com handle e SOMASES | 0,087 s | 2,248 s |
| Hachuras de uma região, por bloco | 0,022 s | 1,555 s |

Só a medição: DWG real de 1,5 MB, 0,85 s; 10.000 entidades, 0,3 s.

## Limites e o que ficou de fora
- REGION, 3DSOLID, BODY, SURFACE, MESH e objeto do Civil 3D não são medidos: saem em `avisos` (só o proxy foi provado; os outros não apareceram nos desenhos de teste). Malha de POLYLINE sai com zero e nota.
- A área é em planta; para superfície inclinada, corrigir fora.
- Área de ELLIPSE inteira é a do plano dela.
- MPOLYGON não é medido (o script também não mede).
- Hachura cujo contorno foi gravado aberto é fechada com uma reta, como no script.

Ilhas: nenhuma. ODA só para DWG, pelo módulo `dxf`. Python e Excel só nos testes. O gabarito dos dois DWG reais chega a 730 MB de memória no Python: rodar com a máquina folgada.

Arquivos: `Imperium-Dwg-Quantifica.st` · `carrega.st` · `teste.st`, `teste_excel.st`, `gera_teste.py`
