# nucleo: a parte geral do Imperium

O que serve a qualquer assunto: arquivos, números, banco, PDF, planilha, programas do Windows. **Nada daqui depende de um assunto de engenharia.** O que é de Engenharia Civil fica em `engenharia\`.

## O que entra aqui
- **Entra**: o que qualquer pessoa usaria do mesmo jeito, em qualquer trabalho. Categoria das classes: `Imperium-<Assunto>`.
- **Não entra**: o que depende de um domínio de engenharia (prancha, norma técnica, desenho, modelo BIM). Vai para `engenharia\`.
- **Dependência só num sentido**: `engenharia\` usa `nucleo\`; `nucleo\` não usa `engenharia\`.

## Famílias

| Pasta | O que faz |
|---|---|
| `caixa` | listar pasta, número e data pt-BR, SHA-256, CSV, inventário, publicar arquivo conferido, banco só leitura. **Base das outras** |
| `pdf` | texto, busca, imagem, comparação, montagem, compressão e assinatura de PDF |
| `planilha` | leitura fiel de `.xlsx`, comparação de revisões, gravação de arquivo novo |

Outras famílias aqui: `documento`, `ambiente`, `correio`, `fila`, `cascata`, `manutencao`, `helper` e `pacotes_externos` (API e placar no `LEIA-ME.md` de cada uma).

## Usar
`<raiz>` = pasta do Imperium. Uma chamada para carregar, a seguinte para usar:
```smalltalk
ChangeSet fileIn: '<raiz>\nucleo\caixa\carrega.st' asFileEntry
ImperiumBr de: 1234567.89 casas: 2        "'1.234.567,89'"
```
`pdf` e `planilha` carregam a `caixa` sozinhas. As famílias já vêm na imagem `Imperium` (lista em `montagem\pacotes.txt`).

## Cada família tem
`Imperium-*.st` (fonte), `carrega.st`, `LEIA-ME.md` (API) e, quando o teste não depende de material de trabalho, `teste.st` (placar `OK n / FALHA n`).

## A base
`pontes`, `ponte_banco`, `sistema`, `otimiza`, `linguagem`, `navegador`, `programas` e `natural` são a base da imagem e entram primeiro. `servidor\` e `mcp\` também são gerais, mas ficam na raiz: são as portas de entrada, chamadas de fora.
