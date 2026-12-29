# engenharia: a parte de Engenharia Civil

O que conhece documento, regra ou programa de projeto de engenharia: desenho técnico (DWG, DXF, PDF de prancha) e projeto no Revit. O que serve a
qualquer assunto (arquivo, PDF em geral, planilha, banco, processos) fica em `nucleo\`.

## O que entra aqui
- **Entra**: o que conhece desenho, norma ou programa de projeto. Categoria das classes: `Imperium-Cad` (desenho técnico) e `Imperium-Revit` (Revit).
- **Não entra**: ferramenta genérica (ler PDF, somar CSV, calcular hash). Vai para `nucleo\`.
- **Dependência só num sentido**: `engenharia\` usa `nucleo\`, nunca o contrário.

## Famílias

| Pasta | O que faz | Detalhes |
|---|---|---|
| `cad` | desenho técnico em Smalltalk: lê, confere, compara, quantifica, desenha e plota DWG e DXF (ODA, accoreconsole, AutoCAD e Civil 3D por COM), georreferência e terreno, conferência visual de PDF de prancha | `cad\LEIA-ME.md` e o `LEIA-ME.md` de cada módulo |
| `revit` | Revit 2025 pelo RevitBridge: C# ao vivo com ensaio e diff, projeto de arquitetura simples por mensagens em português ou por uma especificação em JSON, conferência automática da prancha | `revit\LEIA-ME.md` e `revit\ESPECIFICACAO_PROJETO.md` |

As duas famílias já vêm na imagem `Imperium` (lista em `montagem\pacotes.txt`). Numa imagem que não as tenha, cada pasta tem o seu `carrega.st`:
```smalltalk
ChangeSet fileIn: '<raiz>\engenharia\cad\dxf\carrega.st' asFileEntry
ChangeSet fileIn: '<raiz>\engenharia\revit\carrega.st' asFileEntry
```
`<raiz>` = pasta do Imperium. Uma chamada para carregar, a seguinte para usar.

## Configuração (variáveis de ambiente)
| Variável | Família | Para quê |
|---|---|---|
| `IMPERIUM_PROTEGIDOS` | `cad` | pastas onde nada se grava sem permissão expressa, separadas por `;` (vazia = nenhuma) |
| `IMPERIUM_CAD_PY` | `cad` | biblioteca Python de CAD de referência, usada só como gabarito nos testes |
| `IMPERIUM_REVITBRIDGE` | `revit` | pasta do RevitBridge (complemento do Revit, fora deste repositório); vazia = sem ponte |

## Regras
- O arquivo de origem só se lê. Gravação vai para a pasta de trabalho (`%LOCALAPPDATA%\imperium_trabalho\...`) ou para a saída pedida, sem sobrescrever.
- Programa pesado (AutoCAD, Civil 3D, Revit, Excel por COM) entra na fila `com.lock` e respeita o teto de memória (`ImperiumRam`, de `nucleo\ambiente`).
