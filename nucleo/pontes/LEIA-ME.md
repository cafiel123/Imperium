# Ponte de processos (Cuis 7.8, Windows), 25/12/2026

`Imperium-PonteProcesso.st` roda um programa externo a partir do Cuis, sem janela e sem shell, e devolve o resultado como objeto. Usa o kernel32 pelo FFI: CreateProcessW com CREATE_NO_WINDOW, pipes anônimos lidos só com o que já chegou (PeekNamedPipe, para nunca bloquear a VM) e um Job Object que mata a árvore inteira. A espera é feita em passos de 1 a 10 ms (Delay), e assim os outros processos da imagem continuam rodando.

## Carregar

Já vem na imagem `Imperium` (categoria `Imperium-PonteProcesso`). Em outra imagem:

    Feature require: 'FFI'.
    ChangeSet fileIn: 'G:\Meu Drive\Imperium\nucleo\pontes\Imperium-PonteProcesso.st' asFileEntry.

## Usar

    ImperiumProcesso python: 'print(1)'.                       "python ok 0 em 0,04 s, 1 linha"
    ImperiumProcesso python: 'C:\x\script.py' args: #('a b').  "um .py que existe roda como arquivo"
    ImperiumProcesso powershell: 'Get-Date'.    ImperiumProcesso bash: 'ls | head -3'.    ImperiumProcesso cmd: 'dir /b'.
    (ImperiumProcesso programa: 'git' argumentos: #('status' '-s'))
        diretorio: 'C:\repo'; ambiente: (Dictionary new at: 'X' put: 'y'; yourself);
        entrada: 'texto para o stdin'; limite: 10; maximoDeBytes: 200000; executa.
    (ImperiumProcesso preparaPython: '...' args: #()) limite: 5; executa.   "prepara* devolve o ImperiumProcesso para ajustar"

- **ImperiumSaida** (resultado): `printOn:` numa linha só, `ok`, `codigo`, `saida`, `erro` (UTF-8, CRLF vira LF), `linhas`, `linhasDeErro`, `primeiras: n`, `ultimas: n`, `amostra` (10 linhas e quantas ficaram de fora), `duracao`/`duracaoMs`, `pid`, `tempoEsgotado`, `truncada`, `totalDeBytes`, `falha` (o motivo, quando o programa nem iniciou), `linhaDeComando`, `bytesSaida`.
- **Saída limitada**: guarda até `maximoDeBytes:` de cada saída (padrão 1 MB). O resto é lido até o fim (o filho não trava por pipe cheio) e entra só na contagem. Os últimos 64 KB ficam guardados para `ultimas:`.
- **Limite de tempo** (padrão 60 s): quando estoura, encerra o Job (o filho e todos os descendentes), confirma que morreram e devolve o que tinha saído até ali, marcado TEMPO ESGOTADO. Ao terminar normalmente, o que o filho deixou vivo também é encerrado, ao fechar o Job. Se o processo Smalltalk for interrompido, o `ensure:` fecha tudo e mata a árvore.
- **Executáveis por linguagem**: `ImperiumProcesso executaveis` mostra o quadro. Para trocar: `ImperiumProcesso executavel: #powershell caminho: 'pwsh'`; com `nil` volta ao padrão. Padrões: python pelo PATH, Windows PowerShell 5.1, cmd pelo ComSpec e o bash do Git for Windows (achado pelo git do PATH ou pelas pastas padrão; o do WSL nunca entra).
- Argumentos citados pelas regras do CommandLineToArgvW. PowerShell vai por `-EncodedCommand`, com a saída em UTF-8. No cmd, um cmd de fora faz `chcp 65001` e passa o comando, por variável com expansão atrasada, a um cmd de dentro: aspas, `&`, `|` e `%VAR%` chegam intactos.
- `ImperiumProcesso vivo: pid` e `ImperiumProcesso handlesAbertos` servem para conferência.
- **.bat/.cmd** (25/12/2026): o Windows os roda pelo cmd.exe, que relê a linha com as regras dele (BatBadBut). Argumento com `& | < > ^ % ! ( )`, aspas ou quebra de linha é **recusado** antes de criar o processo (`falha` explica); comando de cmd de verdade vai por `ImperiumProcesso cmd:`.
- `printOn:` diz qual saída foi cortada: `(truncada: guardou X de Y bytes)` para a saída padrão e `(erro truncado: …)` para a de erro.

## Testar

    powershell -NoProfile -ExecutionPolicy Bypass -File "G:\Meu Drive\Imperium\montagem\roda_cuis.ps1" -Script "G:\Meu Drive\Imperium\nucleo\pontes\teste_processo.st" -Imagem agente_X -Recriar -Limite 300

O resultado sai em `%LOCALAPPDATA%\imperium_trabalho\imperium_S\resultado_teste_processo.txt` (ou no 2º argumento), uma linha `ok`/`FALHOU` por teste. **Sem Python como apoio**: o programa de teste é o `ajudante_teste.exe`, compilado pelo PowerShell (`Add-Type`) do `ajudante_teste.cs` desta pasta; Python só no teste da ilha `ImperiumProcesso python:` (pulado sem python no PATH). Rodada de 25/12/2026 (03:30): **29 ok / 0** com os fontes corrigidos; os fontes de antes dão 2 falhas (BatBadBut e o `printOn:` do erro cortado).

Nota: no Windows, um programa que sai com código diferente de zero às vezes leva cerca de 0,5 s a mais para terminar. Isso aparece também fora do Cuis (medido com `subprocess` do Python) e não vem da ponte.
