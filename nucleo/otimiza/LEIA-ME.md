# Medição e otimização do Imperium (25/12/2026)

Mede o Imperium contra a forma anterior (comando solto no Bash ou no PowerShell, ferramenta Read/Grep/Glob, script Python de linha de comando) e traz as otimizações que a medição mostrou valerem a pena.

## Arquivos
| Arquivo | O quê |
|---|---|
| `Imperium-Otimiza-Base.st` | `ImperiumEstatistica` (percentis), `ImperiumMedida` (estimador de tokens declarado e cronômetro), `ImperiumLinhaDeBase` (estatística das conversas gravadas do Claude Code, só números) |
| `Imperium-Otimiza.st` | `ImperiumCru` (texto sem aspas), `ImperiumCorte` (cabeça e cauda), `Imperium` (atalhos de uma mensagem, lote, ajuda curta) |
| `carrega.st`, `teste.st` | carregador da imagem final e teste (`OK n / FALHA n`) |
| `Imperium-Otimiza-Bancada.st`, `bancada.st`, `tarefas.txt`, `bancada.ps1` | bancada reexecutável (fica fora da imagem final) |
| `pacotes_B.txt` | carregadores da imagem da bancada (os da raiz + este) |
| `resumo.st`, `resumo_ponderado*.md` | resumo ponderado de uma rodada da bancada (fase 1) |
| `tarefas_com.txt`, `resumo_final.st` | fase 2: tarefas com COM; total ponderado das rodadas |
| `resumo_final.md`, `resumo_final_conservador.md` | saídas da fase 2 |

## Usar (5 linhas)
    Imperium ajuda.   Imperium ajuda: 'pasta'.                                "ajuda em 390 e 250 caracteres"
    Imperium ler: 'C:\a.txt' de: 100 ate: 130.   Imperium grep: 'x' em: 'C:\p' arquivos: '*.st'.
    Imperium lista: 'C:\p' filtro: '*.md'.   Imperium maiores: 5 em: 'C:\p'.   Imperium conta: 'C:\p' filtro: '*.st'.
    Imperium sql: 'select ...'.   Imperium valor: 'select count(*) from t'.   Imperium sh: 'cmd'.   Imperium ps: 'cmd'.
    Imperium lote: {[expr1]. [expr2]. [expr3]}.    "uma chamada, uma linha por resultado, erro isolado"

Linha de base: `(ImperiumLinhaDeBase pasta: '<pasta do projeto em .claude\projects>' desde: '2026-12-11') comoJson`.

## Testar e medir
    powershell -NoProfile -ExecutionPolicy Bypass -File "G:\Meu Drive\Imperium\montagem\roda_cuis.ps1" -Script "G:\Meu Drive\Imperium\nucleo\otimiza\teste.st" -Imagem agente_B_teste -Recriar -Limite 300
    powershell -NoProfile -ExecutionPolicy Bypass -File "G:\Meu Drive\Imperium\nucleo\otimiza\bancada.ps1" [-Montar] [-Repeticoes 5] [-Tarefas T01,T02]

O teste grava em `%LOCALAPPDATA%\imperium_trabalho\imperium_B\teste_resultado.txt`; a bancada, em `bancada_resultado.json` e `bancada_log.txt` (mesma pasta) e numa tabela daqui. A bancada sobe o próprio servidor (`agente_B`, porta 47410, token próprio) e o servidor HTTP de teste na porta 47411; fecha os dois no fim.

Banco: o teste e a bancada usam a configuração da variável `IMPERIUM_PG_ENV` (sem ela, o teste pula o banco); as consultas da bancada são do catálogo do PostgreSQL (`pg_catalog`), que existe em qualquer banco. As tarefas com `{PG}` e `{CX}` comparam com scripts Python de linha de comando da forma anterior, procurados na pasta da variável `IMPERIUM_SCRIPTS`; sem eles, essas tarefas falham e as outras seguem.

## Não testado
COM (Excel, Word, PowerPoint, Project, AutoCAD), Revit e navegador: fase 2. A rota MCP foi medida pelo HTTP direto ao `/eval` (o que a ferramenta `imperium` faz), sem o processo do MCP no meio.
