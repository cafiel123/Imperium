| Família da linha de base | Chamadas em 2 semanas | Tarefas da bancada | Tokens por chamada ant. → Imperium. | Chamadas por tarefa ant. → Imperium. | Tempo total por tarefa ant. → Imperium. (s) |
|---|---|---|---|---|---|
| ler trecho | 425 | 2 | 3017 → 1248 | 2 → 1 | 6,9 → 3,4 |
| achar texto | 361 | 2 | 939 → 156 | (3/2) → 1 | 5,2 → 3,4 |
| listar e achar arquivos | 240 | 4 | 706 → 184 | (5/4) → 1 | 4,5 → 3,4 |
| Python: JSON | 158 | 5 | 5033 → 110 | 1 → 1 | 3,5 → 3,4 |
| SQL | 146 | 1 | 265 → 175 | 2 → 1 | 7,3 → 3,4 |
| Python: código na hora (outros) | 111 | 2 | 180 → 120 | 1 → 1 | 3,5 → 3,4 |
| Python: SQL | 12 | 1 | 265 → 175 | 2 → 1 | 7,3 → 3,4 |

**Ponderado pela frequência real** (1453 chamadas cobertas pela fase 1, de 4457 na linha de base; 3004 ficam para a fase 2 ou não têm equivalente):

- tokens (pedido + resposta + envelope): 2647675 → 689190 = ganho de 74 %
- chamadas de ferramenta: 2276 → 1453 = ganho de 36 %
- tempo total (relógio + latência do modelo de 3391 ms por chamada): 7985,0 s → 4967,5 s = ganho de 38 %
- aplicado ao volume real das famílias cobertas (caracteres de entrada + saída das 2 semanas, mesmo estimador): 1613246 → 532283 tokens (ganho de 67 %)
- só o tempo de execução da ferramenta (sem a latência do modelo): 265,4 s → 40,4 s = ganho de 85 %

**Lote (teto, não previsão)**: 1519 chamadas da fase 1 vieram em cadeias de 2 ou mais, sem mensagem do usuário no meio. Se todas fossem independentes, um lote por cadeia pouparia 1090 chamadas (75 % das cobertas) e 3696,2 s de latência do modelo em 2 semanas. Medido em T32 e T33: 3 → 1 e 5 → 1 chamadas.
