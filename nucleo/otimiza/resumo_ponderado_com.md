| Família da linha de base | Chamadas em 2 semanas | Tarefas da bancada | Tokens por chamada ant. → Imperium. | Chamadas por tarefa ant. → Imperium. | Tempo total por tarefa ant. → Imperium. (s) |
|---|---|---|---|---|---|

**Ponderado pela frequência real** (0 chamadas cobertas pela fase 1, de 4457 na linha de base; 4457 ficam para a fase 2 ou não têm equivalente):

- tokens (pedido + resposta + envelope): 0 → 0 = ganho de 0 %
- chamadas de ferramenta: 0 → 0 = ganho de 0 %
- tempo total (relógio + latência do modelo de 3391 ms por chamada): 0,0 s → 0,0 s = ganho de 0 %
- aplicado ao volume real das famílias cobertas (caracteres de entrada + saída das 2 semanas, mesmo estimador): 0 → 0 tokens (ganho de 0 %)
- só o tempo de execução da ferramenta (sem a latência do modelo): 0,0 s → 0,0 s = ganho de 0 %

**Lote (teto, não previsão)**: 1519 chamadas da fase 1 vieram em cadeias de 2 ou mais, sem mensagem do usuário no meio. Se todas fossem independentes, um lote por cadeia pouparia 1090 chamadas (109000 % das cobertas) e 3696,2 s de latência do modelo em 2 semanas. Medido em T32 e T33: 3 → 1 e 5 → 1 chamadas.
