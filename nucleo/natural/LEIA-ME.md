# Fala natural do Imperium (25/12/2026)

`Imperium-Natural.st` (categoria `Imperium-Natural`, tudo em Smalltalk) deixa falar com o Imperium em português livre. O Imperium não roda modelo de IA dentro dele: só a frase **nova** vai a uma IA de fora (hoje o `claude -p`), que a compila em código Smalltalk sobre os objetos `Imperium*`; o código passa por um validador e a frase que deu certo fica na memória, de onde sai na hora, sem IA.

## Usar

    ImperiumNatural diga: 'quantos arquivos pdf há na pasta C:\pasta?'   "ImperiumRespostaNatural; imprime o texto curto"
    ImperiumNatural respondeTexto: umTexto      "String pronta (é o que a rota /diga do servidor chama)"
    ImperiumNatural confirma: 'c1'.  ImperiumNatural cancela: 'c1'.  ImperiumNatural pendentes.   "pela fala: 'confirma c1', 'cancela c1'"
    ImperiumNatural frases.  ImperiumNatural esquece: 'a frase'.  ImperiumNatural ultimaFicha.      "frase, origem, ms, tokens, código"
    ImperiumNatural ia: (ImperiumIAClaudeCLI modelo: 'sonnet').  ImperiumNatural corte: 300.  ImperiumNatural padrao tentativas: 0.

De fora: `nucleo\natural\diga.ps1 'texto'`, `diga.sh 'texto'` (ou `-` para stdin, `-f arquivo.txt`, `confirma c1`). O texto vai no corpo do `POST /diga`, em UTF-8.

## Caminho de uma frase (do mais barato ao mais caro)

1. **Memória** (`ImperiumMemoriaDeFrases`): minúsculas, sem acento, sem pontuação. Caminhos, textos entre aspas e números viram parâmetros: "quantos pdf há em C:\a" aprendida responde "quantos pdf há em C:\b" sem IA. Parâmetro que não aparece uma vez só no código deixa a frase só exata. Arquivo `nucleo\natural\frases_aprendidas.json` (UTF-8, legível, nasce na primeira frase aprendida; gravado por cima, com conferência de tamanho > 0). Código que sai da memória passa de novo pelo validador.
2. **Linguagem de frases** (`nucleo\linguagem`): se houver `ImperiumFrase impNatural:` (contrato: devolve nil ou código Smalltalk), usa. Senão, se houver `ImperiumLinguagem`, tenta compilar como frase ou ficha: compilou e só lê → roda; tem `rode ...` → pede confirmação; não compilou → segue.
3. **IA de fora** (`ImperiumIA`, trocável; único motor: `ImperiumIAClaudeCLI`). Pedido = prompt de sistema curto + cartão do catálogo + a frase. Se o código for recusado ou der erro, a IA tem **uma** chance de corrigir (`tentativas:`). **Caminhos não saem do computador**: cada caminho da frase (e do código e do erro mandados na correção) vai como `C:\exemplo1`, `C:\exemplo2.txt`... e o código que volta recebe o caminho real aqui; `ImperiumNatural padrao ultimoPedido` mostra o que foi. Só caminhos são trocados: nome de pessoa ou dado escrito solto na frase vai como está. `ImperiumNatural padrao anonimiza: false` desliga.

**Validador** (`ImperiumValidador`, pela árvore do compilador do Cuis, sem executar): passam só classes e seletores do catálogo e o básico (literais, blocos, coleções, texto, números, datas). Recusa `Smalltalk`, `Compiler`, `thisContext`, `perform:`, `class`, `instVar*`, `asSymbol`, crase (avalia na compilação), pragma, variável não declarada, classe fora da posição de receptor. Só leitura → roda (limite 30 s). Qualquer escrita (grava, apaga, roda comando, `at:put:`, símbolo de escrita usado como bloco) → `CONFIRMAR cN: <o que faria>` + o código; executa só com `confirma:` (vale 15 min, uma vez). Frase de escrita aprendida continua pedindo confirmação.

## Registrar um objeto no catálogo

Método de classe `impCatalogo` no seu pacote (entra sozinho, sem editar nada aqui):

    impCatalogo
        ^#('Uma linha do que a classe é.'
            (classe 'em:' leitura 'abre a pasta')
            (instancia 'arquivos' leitura 'lista')
            (instancia 'apaga' escrita 'apaga o arquivo'))

Sem mexer na classe: `ImperiumCatalogo registra: #Classe com: aquele Array`. Hoje o catálogo traz `String` (asDirectoryEntry, asFileEntry), `DirectoryEntry`, `FileEntry`, e, se estiverem na imagem, `ImperiumProcesso`/`ImperiumSaida`, `ImperiumPontePg`/`ImperiumPgResultado`, `ImperiumLinguagem` e o pacote de otimização (`Imperium` com os atalhos e `Imperium lote:`, `ImperiumCru`, `ImperiumCorte`; `Imperium sh:`, `ps:`, `grava:texto:` e `get:` contam como escrita) — registros feitos daqui, até os donos terem `impCatalogo` próprio, que tem precedência. `ImperiumCatalogo atual cartao` mostra o que vai à IA (de 2.711 caracteres com 12 objetos a 3.940 com 18, conforme o que está na imagem).

**Famílias de arquivos no catálogo (27/12/2026), só o que lê**: `ImperiumPlanilha` e `ImperiumAba` (`nucleo\planilha`) e `ImperiumPdf` (`nucleo\pdf`), em `ImperiumCatalogo class>>conhecidos`; o que grava (`ImperiumPlanilhaNova`, `ImperiumPdf>>imagem:em:`) fica fora. Família nova de leitura entra do mesmo jeito, pelo `impCatalogo` dela.

## Testar

    (cópia da imagem final; nunca a própria Imperium.image)
    copy "%LOCALAPPDATA%\Programs\Cuis\CuisImage\Imperium.image" e ".changes" para final_n.image / final_n.changes
    powershell -NoProfile -ExecutionPolicy Bypass -File "G:\Meu Drive\Imperium\montagem\roda_cuis.ps1" -Script "G:\Meu Drive\Imperium\nucleo\natural\teste_natural.st" -Imagem final_n -Limite 400 [ia haiku]

Na cópia da imagem final, 25/12/2026, 04:52: **OK 92 / FALHA 0**, com o bloco COM IA (haiku, 6 chamadas: leitura, memória, escrita, `Imperium conta:` com caminho anonimizado, `Imperium lote:`); sem IA, 87 / 0. Com o caminho com espaço (imagem final de 25/12/2026, 06:18): **sem IA 98 / 0, com IA 106 / 0** (inclui a frase do passo 14 da demonstração três vezes com a IA, as três `CONFIRMAR` numa chamada só). Em imagem limpa (`-Imagem agente_N -Recriar`) os testes do `Imperium` são pulados. Resultado em `%LOCALAPPDATA%\imperium_trabalho\imperium_N\teste_natural.txt`. Bancada da IA: `bancada_ia.st <modelo> [casos]`. Demonstração: `demonstra.ps1` (saída em `DEMONSTRACAO.md`).

## Medido (25/12/2026)

- Frase aprendida: 1,9 ms dentro da imagem (média de 50); 22 a 35 ms pelo HTTP (`/diga`, ida e volta).
- Frase nova, `claude -p` haiku: 1,2 a 4,0 s (média 2,6 s em 12 frases); entrada ~1.860 a 1.970 tokens (quase tudo em cache), saída 46 a 692 tokens. Sonnet, 4 frases: 1,2 a 2,0 s, saída 21 a 161 tokens.
- Acerto na primeira tentativa: haiku 10 de 12 com o prompt anterior; os 2 erros (pedido explícito de rodar comando) acertaram com o prompt atual (2 de 2). Sonnet 4 de 4 (subconjunto mais difícil). Padrão: haiku.
- Memória da VM: 70,3 MB sem o pacote, 77,4 MB com o pacote e o servidor (WorkingSet; 140 MB privados). Carga do pacote: ~0,5 s.
- Com o catálogo da imagem final (12 objetos), a entrada da IA subiu para ~2.620 tokens por frase nova (quase tudo lido do cache); haiku 2,1 a 4,2 s.
- Com 18 objetos no catálogo (27/12/2026): ~3.370 tokens por tentativa; 2 a 4 s quando acerta na primeira, 4 a 7 s com a correção.

## Limites

- Caminho com espaço sem aspas é reconhecido desde 25/12/2026: `G:\Meu Drive\x\novo.txt`, `Área de Trabalho\`, `Program Files (x86)\`, `...\nota final.txt` viram um parâmetro só (`ImperiumMemoriaDeFrases class>>fimDoCaminho:inicio:fim:`). Fica ambíguo o último trecho com espaço e sem extensão (`D:\a b` = `D:\a` + a palavra `b`) e mais de 3 palavras soltas entre duas barras: aí, aspas.
- O validador é por seletor, não por tipo: um seletor marcado escrita em qualquer classe vale como escrita em qualquer receptor (conservador). `at:put:` sempre pede confirmação.
- Laço infinito em código de leitura é cortado pelo limite de tempo (30 s), não pelo validador.
- Motor por chave de API: não implementado (subclasse de `ImperiumIA` com `compila: frase comCatalogo: cartao`).
