# Objetos do sistema, 25/12/2026

`Imperium-Sistema.st` (categoria `Imperium-Sistema`) dá à IA bash, PowerShell, arquivos, pastas, HTTP e JSON como objetos.
Em vez de montar linha de comando e ler saída bruta, a IA manda uma mensagem e recebe resposta curta e estruturada:
todo `printOn:` cabe numa linha, com contagem e corte, e o detalhe só vem a pedido.

## Carregar

    ChangeSet fileIn: 'G:\Meu Drive\Imperium\nucleo\sistema\carrega.st' asFileEntry.

Exige FFI, JSON e WebClient (o `carrega.st` faz o `Feature require:`) e a ponte de processos, que é carregada se ainda não estiver na imagem.

## Usar (5 linhas)

    (ImperiumBash rodar: 'ls -la') resumo.        (ImperiumPowerShell new limite: 5; rodar: 'Get-Date') saida.
    (ImperiumArquivo em: 'C:\x\a b ção.txt') procurar: 'erro'.   "'12: linha com erro', ..."
    ((ImperiumPasta em: 'C:\x') todosOsArquivos: '*.st;*.md') maiores: 5.
    (ImperiumHttp get: 'https://example.com') contendo: '<title>'.   (ImperiumHttp post: url json: dicionario) json.
    (ImperiumJson ler: texto) em: 'itens.0.nome'.   (ImperiumJson ler: texto) resumo.   ImperiumJson escrever: objeto.

- **ImperiumBash / ImperiumPowerShell** `rodar:` devolve **ImperiumResultado**: `saida erro codigo ok linhas primeiras: ultimas: contendo: resumo json duracaoMs tempoEsgotado truncada`. Padrões: 30 s e 256 KB guardados de cada saída (o resto é lido e contado). Opções: `limite: diretorio: entrada: ambiente: maximoDeBytes:`. O bash é o Git Bash, achado nas pastas padrão do Git sem depender do PATH (o do WSL nunca entra).
- **ImperiumArquivo**: `existe tamanho data nome extensao texto linhas contaLinhas linhasDe:ate: primeiras: ultimas: procurar: procurar:caixa: ocorrencias: json`. `primeiras:` e `ultimas:` leem só o pedaço. A gravação é sempre explícita: `gravar:` nunca grava sobre arquivo que já existe, `gravar:substituindo: true` regrava no próprio arquivo e confere o tamanho, `acrescentar:` e `acrescentarLinha:` escrevem no fim. Nada apaga. Grava em UTF-8 sem BOM. Na leitura o BOM sai, o UTF-16 com BOM (FF FE, que é o que o `>` do PowerShell 5.1 grava, e FE FF) é convertido, e um arquivo que não é UTF-8 é lido como Latin-1. Um arquivo aberto com exclusividade por outro processo continua com `existe` = true, mas ler ou gravar nele dá um ImperiumErro "em uso por outro processo (ou sem permissão)". Nenhum erro cru do Cuis (`FileWriteError`) sai. A `data` vem do `GetFileAttributesExW` (FFI), com a resolução do NTFS (100 ns) e na hora local; o Cuis sozinho (`FileEntry modificationTime`) só dá segundos inteiros e fica de reserva. `resumoArvore` continua com os segundos do Cuis.
- **ImperiumPasta**: `arquivos arquivos: '*.st;*.md' pastas todosOsArquivos: contar contar: resumoArvore procurar:em: arquivo: pasta:` e `ImperiumPasta arquivos: padrao em: listaDePastas`. As listas são **ImperiumLista**: `maiores: menores: recentes: ordenadosPor: decrescentePor: primeiras: contendo: soma: nomes texto resumo`.
- **ImperiumHttp**: GET e POST (texto e JSON) pelo **WebClient do Cuis**. O HTTPS funciona com o SqueakSSL.dll da VM, então o `curl.exe` não foi preciso. O limite é de tempo total (padrão 20 s; a requisição roda num processo à parte e é encerrada quando o limite estoura), e o corpo guardado vai até 8 MB. A resposta é um **ImperiumResposta**: `codigo cabecalhos cabecalho: texto json linhas contendo: resumo ok`. Uma falha de rede vira `erro`, sem exceção.
- **ImperiumJson**: o leitor é estrito (RFC 8259) e próprio (`ImperiumLeitorJson`, trabalha sobre os bytes UTF-8). O do pacote JSON aceitava entrada inválida e ignorava o `E` maiúsculo, e foi trocado em 25/12/2026. Recusam-se, com ImperiumErro de uma linha que dá o motivo e a posição: texto vazio, malformado (`01`, `1.`, `.5`, `NaN`, `"\x"`, quebra de linha crua dentro de aspas...), o que sobra depois do valor e mais de 1.000 níveis. Lê `1E+20` e `1E-06`. Um número sem fração nem expoente vira Integer exato; com eles, vira Float (`1e400` = infinito). O caminho é por pontos, com índice a partir de 0 (`-1` é o último). Tem `resumo` (chaves e tamanhos), `chaves itens valores: texto textoIndentado`. Lista e objeto vindos de JSON também respondem como coleção do Smalltalk: `size isEmpty notEmpty do: collect: select: detect:ifNone: inject:into: first last at: keys includesKey:`. No `at:` o índice começa em 1, como no Smalltalk; no `em:` começa em 0, como no JSON. O e `escrever:` serve Dictionary, coleções e quem responde a `comoJson` (ImperiumArquivo, ImperiumLista, ImperiumResultado, ImperiumResposta).
- Os erros são da classe **ImperiumErro**, com mensagem em português: arquivo que já existe, chave que não existe (a mensagem lista as chaves), JSON inválido.

## Testar

    powershell -NoProfile -ExecutionPolicy Bypass -File ..\..\montagem\roda_cuis.ps1 -Script teste.st -Imagem agente_O -Recriar -Limite 300

O resultado vai para `%LOCALAPPDATA%\imperium_trabalho\imperium_O\resultado_teste.txt`. Rodada final, 25/12/2026 às 04:51: **`OK 72 / FALHA 0`** na imagem limpa `agente_O` e numa cópia da `Imperium.image` de 04:24 (`final_o`, com o placar em `resultado_teste_final_o.txt`). Para rodar na cópia: `... -Script teste.st -Imagem final_o -Limite 300 <arquivo de placar>`, sem `-Recriar`. Antes disso, às 03:32, foram 69 verificações (`OK 69 / FALHA 0`): as 59 originais e mais 10 dos defeitos 7, 12, 13 e 14 apontados pelo agente T e do corte das respostas. As 10 novas falhavam com o código anterior (`OK 59 / FALHA 10`).
Entre elas: acento e emoji na ida e na volta (bash, PowerShell, stdin, nome de arquivo e de pasta, HTTP, JSON), caminho com espaço, comando que estoura o tempo (bash e PowerShell, 2 s), saída grande cortada (`seq 1 300000`: 1,99 MB, 256 KB guardados, `ultimas: 1` = `300000`), arquivo de 50.000 linhas, recusa de gravar por cima, BOM, Latin-1, HTTP 404, tempo esgotado, corpo cortado, conexão recusada e HTTPS.
O teste sobe o próprio servidor HTTP em Smalltalk (`servidor_teste.st`, classe `ImperiumServidorTeste`). É o WebServer do pacote WebClient, que fica só em 127.0.0.1:47341, num processo próprio da imagem, com as rotas `/ /texto /json /lento /grande /404 /eco`. No fim o servidor é fechado e o teste confere que a porta passa a recusar conexão. O teste não usa Python. O único acesso externo é um GET a https://example.com. `exemplos.st` roda os exemplos e as medições abaixo.

## Medições (25/12/2026, média por chamada)

| Objeto | ms |
|---|---|
| `ImperiumBash rodar: 'echo oi'` | 54,8 |
| `ImperiumPowerShell rodar: 'Write-Output oi'` | 236,0 |
| `ImperiumArquivo texto` (20 linhas) / `existe`+`tamanho`+`data` | 0,9 / 0,8 |
| `ImperiumArquivo contaLinhas` / `linhas` / `procurar:` (3,5 MB, 50.000 linhas) | 5,8 / 27,0 / 8,2 |
| `ImperiumArquivo primeiras: 5` / `ultimas: 5` (3,5 MB) | 1,3 / 1,3 |
| `ImperiumArquivo gravar:substituindo:` (1 KB, disco local) | 1,8 |
| `ImperiumPasta arquivos` (raiz do Imperium, Drive G:) / `resumoArvore` (Imperium) | 1,3 / 13,0 |
| `ImperiumHttp get` / `post json` (127.0.0.1, servidor em Smalltalk) / `get https://example.com` | 1,0 / 1,0 / 68,3 |
| `ImperiumJson ler` (101,7 KB, 2.000 objetos) / `escrever` (o mesmo) | 9,7 (leitor estrito; antes 13,0) / 14,7 |
| `ImperiumJson ler` pequeno + `em: 'a.b.1.c'` | < 0,1 |

## Composição: uma linha no lugar de várias chamadas (respostas reais)

1. Os 5 maiores `.st` de duas árvores e quantas linhas cada um tem (antes: listar, ordenar e contar linhas arquivo por arquivo). **173 caracteres, 27 ms**:
   `((ImperiumPasta arquivos: '*.st' em: #('G:\Meu Drive\Imperium' '%LOCALAPPDATA%\Programs\Cuis\Packages')) maiores: 5) collect: [:a | a nome -> a contaLinhas]`

       ImperiumLista de 5 itens: 'BaseImageTests.pck.st' -> 37843 | 'Sound.pck.st' -> 12862 | 'WebClient.pck.st' -> 7403 | 'Network-Kernel.pck.st' -> 4642 | 'Compression.pck.st' -> 4796

2. PowerShell + JSON: os 3 maiores `.exe` do System32, só os nomes. **65 caracteres, 343 ms**:
   `(ImperiumPowerShell rodar: 'Get-ChildItem $env:windir\System32 -Filter *.exe | Sort-Object Length -Descending | Select-Object -First 3 Name,Length | ConvertTo-Json -Compress') json valores: 'Name'`

       ImperiumLista de 3 itens: MRT.exe | OneDriveSetup.exe | nvidia-pcc.exe

3. Em que `.st` (todas as subpastas) aparece um texto, com o número da linha (antes: grep e depois a leitura de cada trecho). **972 caracteres, 397 ms** (22 achados; a resposta mostrava 10 e a contagem). Desde 25/12/2026, 03:30, a ImperiumLista mostra 5: a mesma busca, com 26 achados, deu **404 caracteres**. A resposta abaixo é a da primeira rodada:
   `(ImperiumPasta em: 'G:\Meu Drive\Imperium') procurar: 'Feature require:' em: '*.st'`

       ImperiumLista de 22 itens: pontes\Imperium-PonteProcesso.st:1: 'Imperium-PonteProcesso: executa um programa externo a partir do Cuis no Windows, sem janela, ... (+132 caracteres) | pontes\teste_processo.st:18: Feature require: 'FFI'. | ponte_banco\Imperium-PonteBanco.st:7: Feature require: 'FFI'! | servidor\Imperium-Servidor.st:10: Feature require: 'Network-Kernel'! | servidor\inicia_servidor.st:13: Feature require: 'Network-Kernel'. | ... (+mais achados)

4. HTTP + JSON: o campo `v` de cada item de uma API (antes: curl, depois leitura do JSON e extração). **32 caracteres, 1 ms**:
   `((ImperiumHttp get: 'http://127.0.0.1:47341/json') json em: 'itens') valores: 'v'`

       ImperiumLista de 2 itens: um | dois 漢

5. As 3 primeiras linhas do `.md` mais recente da árvore (antes: listar por data, achar e ler). **74 caracteres, 34 ms**:
   `(((ImperiumPasta em: 'G:\Meu Drive\Imperium') todosOsArquivos: '*.md') recentes: 1) first primeiras: 3`

       '# Imperium: divisão de tarefas entre os agentes (25/12/2026)

       ## O que é'

6. Resumo de uma árvore inteira. **190 caracteres, 1 ms**: `(ImperiumPasta em: '%LOCALAPPDATA%\Programs\Cuis\Packages') resumoArvore`

       Packages: 35 arquivos em 2 pastas, 3,3 MB
       extensões: .st 35 (3,3 MB)
       subpastas: Features 21 arq. (1,4 MB) | System 13 arq. (544,5 KB)
       mais recente: BaseImageTests.pck.st (03/06/2026 09:00)

7. Saída de 1,99 MB resumida. **134 caracteres**: `(ImperiumBash rodar: 'seq 1 300000') resumo` devolve a contagem (45.542 linhas guardadas, de 1.988.895 bytes), as 5 primeiras linhas e as 3 últimas (`299998 299999 300000`).

## O que não foi testado

- HTTP com proxy, com redirecionamento e com corpo `chunked` grande: o corte de 8 MB é feito depois da leitura. POST em HTTPS. Arquivo acima de 64 MB (`texto` recusa; `primeiras:` e `ultimas:` funcionam, mas não foram medidas nesse tamanho). Caminho de rede (UNC).
- `procurar:caixa: false` ignora a caixa só nas letras ASCII. Árvore com mais de 200.000 arquivos (é o teto). Gravar no Drive G: (os testes gravam só em `%LOCALAPPDATA%`).
- O bash roda sem `--login`, então `.bashrc` e `.bash_profile` não são lidos.

## Notas de manutenção

- A ponte carregou sem erro e sem nada não declarado depois da troca para `Imperium`, mas a categoria dela é `Imperium-PonteProcesso`, fora do padrão `Imperium-<Assunto>`.
- `ImperiumWin32 textoDeUtf8:` valida o UTF-8 byte a byte em Smalltalk. `ImperiumTexto deBytes:` faz o mesmo pulando os trechos ASCII pela primitiva e pode ser usado no lugar. A ponte não foi alterada.
