# Correio: a mensagem como dado e a ponte com o Outlook (família W23)

Categoria `Imperium-Correio`, 4 classes.

**Montar nunca envia.** Toda mensagem volta como `ImperiumMensagemDeCorreio` (destinatário, assunto, corpo, anexos). Enviar ou gravar rascunho é
uma chamada à parte, no `ImperiumOutlook`, que exige a frase exata de confirmação.

- **Carregar**: `ChangeSet fileIn: 'G:\Meu Drive\Imperium\nucleo\correio\carrega.st' asFileEntry` (numa chamada; usar na seguinte). Traz a
  `nucleo\caixa` e a expressão regular da `nucleo\cascata` se faltarem.
- **Testar**: `imperium.sh -bruto -max 0 -t 300 -f teste.st` (18 casos: relato, recusas, mensagem como dado e guardas). O Outlook não é
  aberto nem procurado.
- **Destinatário padrão**: a variável de ambiente `IMPERIUM_EMAIL`. Vazia ou ausente, o relato sai sem destinatário (rascunho a preencher).

## Situação

| Parte | Situação |
|---|---|
| Relato em texto, com anexos e recusas (corpo vazio, anexo que falta, mais de 20 MB) | pronto, com teste |
| `ImperiumOutlook`: ler pastas, listar rascunhos, salvar cópia de anexo | escrito, **não conferido com o Outlook** |
| `ImperiumOutlook envia:confirmando:` e `rascunho:no:confirmando:` | escrito, atrás da frase de confirmação, **não conferido com o Outlook** |
| Abrir o Outlook quando está fechado; forçar o Enviar/Receber; esperar a Caixa de Saída esvaziar | de fora (a última: `naCaixaDeSaida:` responde na hora, sem esperar) |

## API, com expressão e resposta

`W` = pasta do teste.

```
ImperiumCorreio relato: 'Relato do dia' arquivo: 'W\corpo.txt' anexos: #('W\Declaração comum.pdf')
    → ImperiumMensagemDeCorreio texto, 1 destinatário, assunto de 13, corpo de 28 caracteres, 1 anexo
ImperiumOutlook envia: msg confirmando: 'sim'
    → ERRO: ImperiumErro: nada foi feito: falta a confirmação 'ENVIAR'
ImperiumOutlook com: [:o | o rascunhos]
    → ERRO: ImperiumErro: o Outlook está fechado; ele não é aberto daqui
```

- `ImperiumMensagemDeCorreio`: `para assunto corpo formato anexos nomesDosAnexos original ehResposta comoDicionario confere tamanhoDosAnexos`. O
  `printString` nunca mostra endereço, assunto nem texto.
- `ImperiumMensagemRecebida`: o que interessa de uma mensagem que já está no correio (pasta, remetente, assunto, data, nomes dos anexos).
- `ImperiumOutlook com: [:o | o mensagensEm: #('caixa de entrada') desde: data]`: só leitura, a mais nova primeiro, pasta a pasta.

## Comportamento

1. Recusas com texto próprio (`anexos somam 21,0 MB (mais de 20 MB): nada enviado`), nesta ordem: corpo, anexos que faltam, tamanho.
2. O marcador `email_enviado.ok` não é gravado por conta própria: `marcaEnvioEm: pasta` é chamado depois de um envio de verdade.
3. Na resposta a todos, o texto da mensagem original entra embaixo só quando o Outlook monta a resposta; antes disso, `corpo` é só o nosso.

## Ilha

Outlook por COM (`ImperiumCom` da imagem): é a única porta para a caixa de correio local. O Outlook é instância única: a ponte se liga ao que
está aberto e não entra na lista de programas que o Imperium fecha.
