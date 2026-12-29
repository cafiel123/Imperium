# Ilha NAVEGADOR/HTML, 25/12/2026

`Imperium-Navegador.st` (categoria `Imperium-Navegador`) lê e escreve HTML em Smalltalk puro e abre páginas pelo Microsoft Edge sem janela.
Toda resposta é curta por padrão: a página se imprime numa linha (título, origem, tamanho, nº de links, tabelas e formulários, tempo); o detalhe vem só a pedido (`texto: n`, `primeiras:`, `contendo:`, `links:`, `tabela:`, `coluna:`, `busca:`).

## Classes

- **ImperiumHtml**: leitor tolerante (bytes UTF-8; Latin-1 é convertido; entidades nomeadas, decimais e hexadecimais; p, li, td, tr, option sem fechar; fim sem início; comentário sem fim; script/style/title/textarea crus) e escritor (`escapar: tabela: lista: listaNumerada: paragrafo: titulo:nivel: link:url: pagina:corpo: gravar:em:`, UTF-8, `lang="pt-BR"`, `meta charset`).
- **ImperiumPagina**: `titulo texto texto: linhas primeiras: contendo: links links: urls tabelas tabela: formularios busca: primeiro: html foto: pdf: ok erro codigo origem tamanho duracaoMs`.
- **ImperiumHtmlNo**: nó (`tag atributo: id classes href texto textoLinha html busca: primeiro: elementos pai`).
- **ImperiumFormulario**: `acao` (URL absoluta) `metodo nome campos` (ImperiumTabela nome/tipo/valor) `valores nomes`. **Senha preenchida sai sempre como `***`.**
- **ImperiumNavegador**: Edge `--headless=new`, perfil próprio em `%LOCALAPPDATA%\imperium_trabalho\imperium_W\perfil`, pela `ImperiumProcesso` (sem janela, limite de tempo, árvore encerrada no fim), um Edge por vez. `abrir:` (DOM depois do JavaScript, `--dump-dom`), `foto:em:` (PNG), `pdf:em:`; `limite:` (s, padrão 30), `espera:` (ms de tempo virtual para o JS, padrão 2000), `largura:altura:`. Foto e PDF nunca gravam por cima.
- Tabelas são **ImperiumTabela** (de `nucleo\linguagem\`): colspan e rowspan repetem o valor nas células cobertas; linhas de `thead` ou só de `th` dão os nomes das colunas (duas linhas de cabeçalho viram `Grupo / Coluna`); `caption` vira rótulo; sem cabeçalho, `c1 c2 ...`.

## Usar (5 linhas)

    (ImperiumHtml get: 'http://127.0.0.1:8080/relatorio.html') tabelas.       "página estática: ImperiumHttp + leitor, ~1 ms"
    (ImperiumNavegador abrir: 'http://127.0.0.1:8080/painel') texto: 500.      "página com JavaScript: Edge sem janela, ~0,7 s"
    ((ImperiumHtml arquivo: 'C:\x\pagina.html') links: 'pdf') coluna: 'url'.   "links absolutos que contêm 'pdf'"
    ((ImperiumNavegador abrir: url) tabela: 1) coluna: 'Valor'.                 "coluna de uma tabela montada pelo JS"
    ImperiumHtml gravar: (ImperiumHtml pagina: 'Relatório' corpo: {ImperiumHtml tabela: t}) em: 'C:\x\r.html'.

## Qual caminho usar

| Caso | Caminho | Tempo medido (25/12/2026) |
|---|---|---|
| Página estática (o HTML já traz o conteúdo), arquivo do disco, texto na memória | `ImperiumHtml get:` / `arquivo:` / `ler:` | 1,0 ms por página pequena em 127.0.0.1; 1 MB lido em 0,2 s |
| Conteúdo montado por JavaScript (tabela criada no navegador, setTimeout, SPA) | `ImperiumNavegador abrir:` | 0,7 s por página pequena; 2,1 s para 1 MB |
| Imagem ou PDF da página | `foto:` / `pdf:` (na `ImperiumPagina` ou no `ImperiumNavegador`) | uma execução do Edge (não cronometrada à parte) |

Regra: comece por `ImperiumHtml get:`; se o texto ou a tabela que se espera não estiver lá (`contendo:` vazio, `tabelas` vazio), use o Edge. Página com login fica fora (perfil temporário, sem senha salva).

## Carregar e testar

    ChangeSet fileIn: 'G:\Meu Drive\Imperium\nucleo\navegador\carrega.st' asFileEntry.
    powershell -NoProfile -ExecutionPolicy Bypass -File "G:\Meu Drive\Imperium\montagem\roda_cuis.ps1" -Script "G:\Meu Drive\Imperium\nucleo\navegador\teste.st" -Imagem agente_W -Recriar -Limite 400

Resultado em `%LOCALAPPDATA%\imperium_trabalho\imperium_W\resultado_teste.txt` (última linha = placar). Em 25/12/2026: **OK 45 / FALHA 0** em imagem limpa (40 s) e também na imagem montada pelo `monta_imagem.ps1` com todos os pacotes do `pacotes.txt` + este (5 carregadores ok, 0 conflito).
O teste só usa páginas locais: arquivos `file://` numa pasta com espaço e acento e um servidor WebServer em Smalltalk em 127.0.0.1:47401 (fechado no fim); a porta 47400 serve de "conexão recusada". Confere no fim que não sobrou `msedge.exe` com o perfil W.

## Não testado

Site externo (de propósito), HTTPS pelo Edge, páginas com login, frames/iframes (o conteúdo do iframe não entra), `pre` com espaços múltiplos (as linhas ficam, os espaços colapsam), elementos SVG/MathML além do básico, charset declarado só no `<meta>` diferente de UTF-8 e Latin-1 (Windows-1252 é lido como Latin-1).
