# Manutenção: disco, pastas temporárias e registros de conversa (família W30)

Categoria `Imperium-Manutencao`, 9 classes, sobre a `nucleo\caixa`.

- **Carregar**: `ChangeSet fileIn: 'G:\Meu Drive\Imperium\nucleo\manutencao\carrega.st' asFileEntry` (numa chamada; usar na seguinte).
  Carrega a `nucleo\caixa` se ela não estiver na imagem.
- **Testar**: `imperium.sh -bruto -max 0 -t 400 -f teste.st` numa cópia da imagem (15 casos). Os registros de conversa do teste são montados
  pelo próprio teste; nenhum registro real é lido.
- **Nada sai do lugar**: a família não apaga, não move e não marca nada. O que altera o disco volta como **comando escrito**.
- **Memória**: registro de conversa se lê em pedaços de 1 MB, uma linha por vez; linha acima de 2 MB é pulada sem guardar e contada (`puladas`).

## Classes

| Classe | Faz |
|---|---|
| `ImperiumTranscricao` | leitura em fluxo dos registros `.jsonl` das conversas do Claude Code (`%USERPROFILE%\.claude\projects`) |
| `ImperiumMensagensDigitadas` | as mensagens digitadas por pessoa num período (sem respostas, rotinas automáticas nem mensagens de sistema) |
| `ImperiumAgilidade` | indicadores por semana das sessões: horas ativas, turnos, ferramentas, scripts novos, erros, tema |
| `ImperiumMapaDisco` | ocupação por pasta e maiores arquivos de um disco ou de uma pasta |
| `ImperiumTempParada` | pastas temporárias paradas há mais de N horas (só lista; apagar volta como comando) |

Apoio, útil a outras famílias: `ImperiumPadrao` (expressão regular com grupos, a imagem não traz nenhuma), `ImperiumContagem` (Counter),
`ImperiumFormato` (número e coluna como o `format` do Python), `ImperiumSorteioPython` (o `random` do Python, número por número).

## API, com expressão e resposta

`T` = pasta de teste; `P` = lista com a pasta dos registros de teste.

```
((ImperiumMensagensDigitadas inicio: '2026-12-13T03:00') ate: '2026-12-21T02:59') comMeio; pastas: P; roda; yourself
    → ImperiumMensagensDigitadas 25 em 3 sessões (3 registros, 0 linhas puladas)
(… o mesmo …) porFonte
    → ImperiumContagem typed 16, meio 4, queued 3, INT 1, sem-origem 1
a := (ImperiumAgilidade cortes: #('2026-12-06' '2026-12-13' '2026-12-20')) raiz: '…\projects'; yourself.  a em: #msgs
    → #(4 7)
(ImperiumMapaDisco em: 'G:\Meu Drive\Imperium\nucleo') deAcervo; varre; yourself
    → ImperiumMapaDisco G:\Meu Drive\Imperium\nucleo: 3,9 MB, 310 arquivos, 0 pastas negadas, 0 desvios pulados, 1,1 s
((ImperiumMapaDisco em: 'G:\Meu Drive\Imperium\nucleo') deAcervo; tabela: 1) texto: 2
    → 20 linhas x 4 colunas: pasta, tamanho, arquivos, última alteração (planilha 763,1 KB 54 27/12/2026 …)
ImperiumTempParada new horas: 24; saem; yourself
    → ImperiumTempParada 283 pastas paradas, 4.91 GB
ImperiumTempParada new comando
    → 'python -I "<IMPERIUM_SCRIPTS>\limpa_temp.py" --executar --horas 24'
(ImperiumPadrao de: 'REV ?(\d+)') todosEm: 'REV 03 e REV04'
    → #('03' '04')
(ImperiumContagem de: #('a' 'b' 'a')) textoPor: ' · '
    → 'a 2 · b 1'
(ImperiumSorteioPython semente: 7) sorteia
    → 0.32383276483316237
```

Sem `pastas:` ou `raiz:`, `ImperiumMensagensDigitadas` e `ImperiumAgilidade` leem todas as pastas de projeto de `%USERPROFILE%\.claude\projects`
(podem ser vários GB): rodar em cópia própria da imagem, com `-t` maior, porque a chamada prende o servidor enquanto lê.

## O que grava, e só quando pedido

| Mensagem | Grava |
|---|---|
| `ImperiumMensagensDigitadas gravarEm:` | `humanas_depois.txt` e `.tsv` na pasta dada |
| `ImperiumAgilidade gravarEm:` | `semanas.txt`, `scripts.csv`, `turnos.csv` na pasta dada |
| `ImperiumMapaDisco gravar:` | o CSV e o dos maiores arquivos |

**Texto digitado nas conversas**: aparece nos arquivos acima e em `ImperiumAgilidade texto`. Para mostrar sem texto: `resumo`, `tabela`, `porFonte`,
`em:` e o `printString`. Senha digitada sai como `***` (só na extração).

**Vira comando escrito, não executado aqui**: `ImperiumTempParada comando` (apagar as pastas paradas pelo `limpa_temp.py` externo, procurado em
`IMPERIUM_SCRIPTS`).

## Comportamento

1. Linha de registro acima de 2 MB é pulada. Ajuste: `ImperiumTranscricao maximoDaLinha:`.
2. `ImperiumMapaDisco deAcervo` corta a junção que volta para a pasta onde já se está. No limite dos 300 ou 400 maiores arquivos, empate de
   tamanho é resolvido pelo caminho.
3. `ImperiumTempParada` testa se a imagem está em uso pedindo leitura exclusiva.

## Ilhas

- **Windows por FFI**: SHA-512 do BCrypt, para a semente em texto do `ImperiumSorteioPython`.

## Limites

- `ImperiumPadrao`: sem retrovisor `(?<= )` nem `\1` dentro do padrão; repetição de grupo sobre texto muito longo é recursiva.
- O teste não mede memória nem tempo numa sessão de centenas de MB, nem `ImperiumMapaDisco` sobre o `C:\` inteiro.
- O comando escrito não é executado pelo teste.
