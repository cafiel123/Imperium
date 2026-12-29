# Fila: trabalho longo com estado em disco (família W24)

Categoria `Imperium-Fila`, 4 classes. Fila de itens de trabalho com estado num `FILA_ESTADO.json`, no mesmo formato da linha de comando
`fila.py` (externa, opcional): os dois podem gravar na mesma fila, um depois do outro ou ao mesmo tempo (a trava `FILA_ESTADO.lock` é a mesma).

- **Carregar**: `ChangeSet fileIn: 'G:\Meu Drive\Imperium\nucleo\fila\carrega.st' asFileEntry` (carrega a `nucleo\caixa` se faltar; usar na chamada seguinte).
- **Testar**: `imperium.sh -bruto -max 0 -t 400 -f teste.st` numa cópia da imagem (11 casos: API por objetos, linha de comando, trava e procura).
- **Caminho sempre completo** (`C:\…`), na pasta e nas saídas: relativo é recusado.
- **`fila.py`**: o `FILA_ESTADO.md` e o `prompt` mandam rodá-lo; a pasta dele vem da variável de ambiente `IMPERIUM_SCRIPTS` (vazia = só o nome).
- **`ImperiumFila procura`** sem raiz procura em `%LOCALAPPDATA%\imperium_trabalho`.

## Comandos

| `fila.py` | Imperium (`f := ImperiumFila em: '<pasta>'`) |
|---|---|
| `criar` | `ImperiumFila cria: pasta titulo: t itens: #('A\|Bloco A\|…')`; completo: `cria:titulo:itens:contexto:regras:decisoes:` |
| `status` / (não havia) | `f status` / `f resumo` (poucas linhas: contagem, em andamento, próximo, falhas, perguntas) |
| `proximo` / `proximo --assumir` | `f proximo` / `f assume` |
| `prompt` | `f prompt: 'A'` |
| `marcar` | `((f item: 'A') saida: 'C:\exemplo\saida.txt'; conferido: '…'; falta: '…'; nota: '…') marca: 'feito'` (ou `feito`, `falhou: 'motivo'`) |
| `pergunta` / `decidir` | `f pergunta: 'A' texto: '…' adotado: '…'` / `f decide: 1 resposta: '…'` |
| `adicionar` / `relatorio` | `f adiciona: #('X\|título\|descrição')` / `f relatorio` |
| `procurar` | `ImperiumFila procura`, `procura:`, `procura:profundidade:` |
| a linha de sempre | `ImperiumFila cmd: 'marcar "C:\pasta" A --status feito --falta "nada"'` ou `cmd: {'marcar'. pasta. 'A'. …}` (valor com aspas duplas: só na forma de lista) |

Toda resposta é o texto que o `fila.py` imprime. Erro é `ImperiumErro` com a mesma mensagem (o `ERRO: ` da frente quem põe é o servidor).

## API, com expressão e resposta

```
(ImperiumFila em: P)                      → ImperiumFila C:\…\fila (pendente 14, em_andamento 2, feito 18)
(ImperiumFila em: P) resumo               → 'Projeto A: pendente 14, em_andamento 2, feito 18
                                        em andamento: A (26/12/2026 03:49), B (27/12/2026 01:18)
                                        próximo: C - Bloco C'
(ImperiumFila em: P) itens: 'falhou'      → ImperiumLista de 0 itens
(ImperiumFila em: P) item: 'A'            → ImperiumFilaItem A em_andamento - Bloco A     (titulo descricao status saidas notas prompt)
(ImperiumFila em: P) proximo              → 'C|Bloco C|descrição do item…'
(ImperiumFila em: P) pergunta: 'A' texto: 'Qual pasta?' adotado: 'a do item'   → 'pergunta 1 anotada; segue com: a do item'
(ImperiumFila em: P) decide: 1 resposta: 'outra'  → 'pergunta 1 respondida. Adotado era: a do item. Resposta: outra. ⏎ Se a resposta difere…'
(ImperiumFila em: P) adiciona: #('X1|Item novo|descrição')                       → 'acrescentados: X1'
```

`ImperiumEstado` (arquivo de estado, usado também pela `nucleo\cascata`): `grava: objeto em: caminho` (JSON; `.tmp`, `.bak` e troca de uma vez),
`le:`, `gravaTexto:em:` (CRLF), `comTrava:do:`, `copia:para:` (com a data), `agora`. `ImperiumEstado relogio: '27/12/2026 10:00'` fixa a hora (teste); `nil` desfaz.

## Comportamento

1. Pasta que não existe: erro de uma linha. Texto do erro de JSON ilegível no `procurar` é o do Imperium.
2. Arquivo ocupado por um instante na gravação: tenta por até 3 s.
3. Erro de argumento tem texto próprio, e a opção não aceita abreviação (`--stat`).
4. `criar` confere de novo, já com a trava, se a fila não apareceu nesse meio-tempo.
5. O `FILA_ESTADO.md` e o `prompt` continuam mandando rodar o `fila.py`: serve com o Imperium no ar ou não.

## Limites

- Ilhas: nenhuma.
- Espera de trava dura até 60 s e prende a chamada (o limite do servidor é 120 s).
- Não ensaiado: gravação com a pasta da fila em disco de rede ou em nuvem (o teste grava só no disco local); número com fração dentro do estado.

## Medidas (mediana de 5, servidor no ar; fila de 54 itens)

| Tarefa | `fila.py`: comando / resposta / s | Imperium: comando / resposta / s |
|---|---|---|
| status completo | 139 / 11.931 / 0,253 | 85 / 11.934 / 0,045 |
| onde a fila está (`resumo`) | 139 / 11.931 / 0,263 | 85 / 507 / 0,015 |
| marcar feito com saída | 295 / 65 / 0,246 | 237 / 66 / 0,073 |
| marcar + assumir o próximo + prompt | 594 / 4.557 / 0,715 | 304 / 4.930 / 0,145 |

No último, a resposta tem 8 % mais caracteres. Pelo servidor, `status` de fila grande passa do corte de 2.000 caracteres: usar `resumo`, ou `max` maior.
