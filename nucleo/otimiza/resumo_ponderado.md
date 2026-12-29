| Família da linha de base | Chamadas em 2 semanas | Tarefas da bancada | Tokens por chamada ant. → Imperium. | Chamadas por tarefa ant. → Imperium. | Tempo total por tarefa ant. → Imperium. (s) |
|---|---|---|---|---|---|
| ler trecho | 425 | 5 | 664 → 608 | 1 → 1 | 3,5 → 3,4 |
| achar texto | 361 | 4 | 651 → 257 | 1 → 1 | 3,4 → 3,4 |
| gravar e editar | 245 | 2 | 118 → 94 | 1 → 1 | 3,5 → 3,4 |
| listar e achar arquivos | 240 | 5 | 309 → 144 | 1 → 1 | 3,7 → 3,4 |
| Python: JSON | 158 | 2 | 110 → 88 | 1 → 1 | 3,8 → 3,4 |
| SQL | 146 | 4 | 194 → 120 | 1 → 1 | 4,0 → 3,4 |
| Python: código na hora (outros) | 111 | 2 | 102 → 74 | 1 → 1 | 3,6 → 3,4 |
| HTTP | 82 | 2 | 81 → 61 | 1 → 1 | 3,6 → 3,4 |
| processo (sistema) | 53 | 4 | 66 → 50 | 1 → 1 | 3,5 → 3,5 |
| processo (outros comandos) | 49 | 4 | 66 → 50 | 1 → 1 | 3,5 → 3,5 |
| Python: arquivos | 46 | 1 | 722 → 359 | 1 → 1 | 3,5 → 3,4 |
| Python: SQL | 12 | 4 | 194 → 120 | 1 → 1 | 4,0 → 3,4 |
| processo (git) | 2 | 4 | 66 → 50 | 1 → 1 | 3,5 → 3,5 |

**Ponderado pela frequência real** (1930 chamadas cobertas pela fase 1, de 4457 na linha de base; 2527 ficam para a fase 2 ou não têm equivalente):

- tokens (pedido + resposta + envelope): 726572 → 476812 = ganho de 34 %
- chamadas de ferramenta: 1930 → 1930 = ganho de 0 %
- tempo total (relógio + latência do modelo de 3391 ms por chamada): 6897,9 s → 6573,1 s = ganho de 5 %
- aplicado ao volume real das famílias cobertas (caracteres de entrada + saída das 2 semanas, mesmo estimador): 2082624 → 1517216 tokens (ganho de 27 %)
- só o tempo de execução da ferramenta (sem a latência do modelo): 353,3 s → 28,4 s = ganho de 92 %

**Lote (teto, não previsão)**: 1519 chamadas da fase 1 vieram em cadeias de 2 ou mais, sem mensagem do usuário no meio. Se todas fossem independentes, um lote por cadeia pouparia 1090 chamadas (56 % das cobertas) e 3696,2 s de latência do modelo em 2 semanas. Medido em T32 e T33: 3 → 1 e 5 → 1 chamadas.
