# Revit pelo Imperium (família W07)

Categoria `Imperium-Revit`. Cliente do RevitBridge (complemento do Revit, fora deste repositório; ver "RevitBridge e biblioteca C#") em Smalltalk, com uma API de
projeto em português: cada mensagem curta vira uma linha de C#, e tudo vai ao Revit numa transação só.

- **Carregar**: `ChangeSet fileIn: 'G:\Meu Drive\Imperium\engenharia\revit\carrega.st' asFileEntry` (numa chamada; usar na seguinte).
- **Testar sem Revit**: `imperium.sh -bruto -max 0 -t 300 -f teste.st` numa cópia da imagem.
- **Provar no Revit**: `bash prova_revit.sh` (abre a cópia da imagem e um Revit próprio, roda `teste_revit.st`, fecha os dois).

| Classe | Para quê |
|---|---|
| `ImperiumRevitEspecificacao` | projeto inteiro por um JSON: modelo, vistas, folhas, PDF, CSV e conferência numa chamada. Campos, padrões e exemplo em **`ESPECIFICACAO_PROJETO.md`** |
| `ImperiumRevitProjeto` | elaborar o projeto: níveis, paredes, portas, janelas, pisos, ambientes, vistas, etiquetas, cotas, tabelas, folha, PDF |
| `ImperiumRevitVivo` (filha de `ImperiumRevit`) | C# livre com a biblioteca carregada, ensaio, mudanças feitas à mão no Revit, imagem, abrir e fechar o Revit |
| `ImperiumRevitResposta` | a resposta: `resultado diff avisos erro dicas ms`; impressa em uma linha |
| `ImperiumCs` | valores do Smalltalk como literais de C# |

## Por onde começar

Edificação térrea simples: **especificação** (`ImperiumRevitProjeto monta: 'C:\x\CASA.json'`), e o que ela não disser, por cima, com as mensagens abaixo e `e entrega`.
Para saber se a prancha está certa: `p confere`, em vez de imagem.

## Conferência automática da prancha

`p confere` (todas as folhas) ou `p confere: #('ARQ-01')`: uma linha por defeito, `folha | vista | elemento (medida) em x; y`; **lista vazia = nada a acertar**. Só lê.

| Acusa | Como sai |
|---|---|
| etiqueta, texto, número de cota, cota de nível ou cabeça de nível sobre outra anotação, parede, porta, janela, linha de cota, de chamada ou de corte | `etiqueta J1 x ext/1 (8 x 2 mm) em 1,5; 0,1` |
| cota sem número, de valor nulo, com texto digitado, ou cujo número não cabe | `cota 0,15: o número não cabe entre as linhas de chamada` |
| porta, janela ou ambiente sem etiqueta em nenhuma planta das folhas; etiqueta vazia | `porta/P2 sem etiqueta` |
| marca repetida; marca de tipo em dois tipos; peça sem marca; número de ambiente repetido | `modelo | marca X repetida em 2 peças: …` |
| desenho, título ou tabela fora da margem, no carimbo ou sobre outro (pelo tamanho do **desenho**, não do recorte, que a `conferencia` usa) | `o título passa da margem 3,7 mm embaixo` |
| vista ou tabela com chave que não está em folha; folha ou tabela vazia | `vista SOLTA não está em folha nenhuma` |
| carimbo: campo vazio, valor que não cabe, formato trocado; na margem do template, o texto padrão | `carimbo | DATA vazio` |
| nível sem cota em corte e fachada | `nível Cobertura (2,8) sem cota` |
| ambiente sem área; avisos do Revit | `modelo | aviso do Revit: …` |

`p areas` devolve `#(nome m² número)` de cada ambiente. Não vê: parede inclinada, vista de desenho e legenda, linha de detalhe, hachura, cota que faltou pôr,
e defeito de projeto (porta batendo em porta, por exemplo). O tamanho das cabeças de nível e de corte é o do template em português; em outro, muda.

## Projeto do zero à folha em PDF, por mensagens

**Unidades**: metro no modelo (pontos `x@y`), **milímetro de papel** na folha. As mensagens só enfileiram; quem fala com o Revit é
`ensaia`, `aplica`, e tudo o que lê ou exporta (que aplica antes o que estiver na fila).

<!-- exemplo -->
```smalltalk
| p c |
p := ImperiumRevitProjeto novo: 'C:\x\CASA.rvt'.
c := {0@0. 5@0. 5@3. 0@3}.
p nivel: 'Térreo' cota: 0; nivel: 'Cobertura' cota: 2.7;
	paredes: 'ext' contorno: c esp: 0.15; parede: 'int' de: 3@0.075 ate: 3@2.925 esp: 0.1;
	porta: 'P1' em: 'ext/1' ponto: 1@0 medida: 0.9@2.1 abre: 1@1;
	porta: 'P2' em: 'int' ponto: 3@1 medida: 0.7@2.1 abre: 4@1;
	janela: 'J1' em: 'ext/3' ponto: 1.5@3 medida: 1@1 peitoril: 1.1;
	piso: 'piso' contorno: c esp: 0.1; laje: 'laje' contorno: c esp: 0.12 beiral: 0.3; une: 'laje' com: 'ext/';
	ambiente: 'LOJA' em: 1.5@1.5; ambiente: 'DEPÓSITO' em: 4.15@1.5;
	planta: 'PLANTA BAIXA' escala: 50; corte: 'CORTE AA' de: 0@2.1 ate: 5@2.1 escala: 50;
	fachada: #sul nome: 'FACHADA' escala: 50; perspectiva: 'PERSPECTIVA' escala: 50;
	etiquetas: 'PLANTA BAIXA'; cotas: 'PLANTA BAIXA'; cotasCorte: 'CORTE AA' em: 0.6@1.5;
	tabelaAmbientes: 'AMBIENTES'; tabelaPortas: 'PORTAS'; tabelaJanelas: 'JANELAS';
	folha: 'ARQ-01' nome: 'CASA' formato: 'A2'; poe: 'PLANTA BAIXA' em: 150@300; poe: 'CORTE AA' em: 400@320;
	poe: 'FACHADA' em: 140@110; poe: 'PERSPECTIVA' em: 330@130;
	poe: 'AMBIENTES' em: 440@240; poe: 'PORTAS' em: 440@185; poe: 'JANELAS' em: 440@125;
	carimbo: {'obra'. 'CASA'. 'titulo'. 'PLANTA E CORTE'. 'rev'. 'R00'. 'escala'. '1:50'}.
p aplica: 'casa'. p salva. p pdf: 'C:\x\CASA_ARQ-01_R00.pdf'
```

Numa chamada seguinte, `ImperiumRevitProjeto atual` devolve o mesmo projeto. Melhor em 3 ou 4 passos do que num só (modelo → vistas e cotas → folha),
olhando `p foto: 'PLANTA BAIXA'` e `p conferencia` entre eles.

**Como corrigir**: mandar de novo a mensagem com o mesmo rótulo (`p janela: 'J1' …`) e `p aplica`. Só o elemento daquela chave muda.
Se `aplica` der erro, nada fica no modelo e a fila continua; o erro traz o rótulo (`[janela J1] …`): repetir só aquela mensagem e aplicar.
Aplicado sem conserto possível: `p descarta`.

**Resposta de `aplica`**: `ok: {"log":{"criou":12},"notas":[],"mudou":[]} | +34 ~3 -0 (Paredes +5) | 1.234 ms`. **Ler `notas`**: é o que não saiu como
pedido sem derrubar a transação (etiqueta trocada por texto, giro de porta não conferido, ambiente sem área).

### Mensagens de `ImperiumRevitProjeto`

```smalltalk
ImperiumRevitProjeto novo: 'C:\x\A.rvt'.                          "template de arquitetura pt-BR (modeloPadrao); recusa arquivo existente"
ImperiumRevitProjeto novo: 'C:\x\A.rvt' modelo: 'C:\…\T.rte' porCima: true.
ImperiumRevitProjeto abre: 'C:\x\A.rvt'.   ImperiumRevitProjeto aberto.   ImperiumRevitProjeto atual.
"projeto"
p unidades: 'm'.                                             "'m' (já vem do novo:), 'cm', 'mm'; vírgula decimal"
p dados: {'obra'. 'CASA'. 'cliente'. 'X'. 'autor'. 'Y'. 'data'. '27/12/2026'. 'numero'. '001'}.
p nivel: 'Térreo' cota: 0.                                   "1º nível = base, 2º = topo; aproveita o do template"
p pavimento: 'Superior' ate: 'Cobertura'.                    "troca base e topo do que vier depois"
p apagaNiveisSobrando.
"modelo"
p paredes: 'ext' contorno: {0@0. 6@0. 6@4. 0@4} esp: 0.15.   "pontos = face EXTERNA; lado i ao i+1 = chave 'ext/i'"
p paredes: 'ext' contorno: pontos esp: 0.15 tipo: 'Tijolo'.  "regex do tipo de parede do modelo; o esp continua a valer para o deslocamento do eixo"
p parede: 'int' de: 3@0.075 ate: 3@3.925 esp: 0.1.           "pelo EIXO, até o eixo das paredes que encontra"
p parede: 'mureta' de: 0@6 ate: 4@6 esp: 0.1 altura: 1 tipo: nil.
p porta: 'P1' em: 'ext/1' ponto: 1@0 medida: 0.8@2.1.        "ponto = centro do vão; largura@altura; duplica o tipo se a medida não existe"
p porta: 'P1' em: 'ext/1' ponto: 1@0 medida: 0.8@2.1 abre: 1@1.           "1@1 = lado para onde a folha gira"
p porta: 'P1' em: 'ext/1' ponto: 1@0 medida: 0.8@2.1 abre: 1@1 dobradica: 0@0 tipo: 'Simples'.
p janela: 'J1' em: 'ext/1' ponto: 3@0 medida: 1.2@1 peitoril: 1.1.        "e … peitoril:tipo:"
p piso: 'piso' contorno: pontos esp: 0.1.                    "nível de base; face de cima no nível"
p laje: 'cob' contorno: pontos esp: 0.1 beiral: 0.4.         "nível de topo; contorno 0,40 para fora"
p piso: 'x' contorno: pontos esp: 0.1 nivel: 'Térreo' desloca: -0.05 estrutural: false.
p calcada: 'calc' contorno: pontos largura: 0.6 esp: 0.08 desloca: -0.05.      "piso em anel em volta do contorno; face de cima 5 cm abaixo do nível de base"
p piso: 'x' contorno: fora furo: dentro esp: 0.1 nivel: 'Térreo' desloca: 0.   "o mesmo, com os dois contornos à mão"
p porta: 'fundos' marcaDeTipo: 'P1' em: 'ext/3' ponto: 2@4 medida: 0.8@2.1 abre: 2@3.   "portas iguais: nome da peça + código do tipo; sem marca repetida"
p janela: 'n1' marcaDeTipo: 'J1' em: 'ext/3' ponto: 4@4 medida: 1.2@1 peitoril: 1.1.    "e … abre:dobradica:tipo: / … peitoril:tipo:"
p une: 'cob' com: 'ext/'.                                   "a laje corta as paredes com esse prefixo"
p ambiente: 'SALA' em: 2@2.   p ambiente: 'SALA' em: 2@2 numero: '01'.
p apaga: 'porta/P1'.                                         "tudo o que tem chave com o prefixo"
"vistas"
p planta: 'PLANTA' escala: 50.                               "corte a 1,20 m ou acima do peitoril mais alto já dito: dizer as janelas antes"
p planta: 'PLANTA' nivel: 'Térreo' escala: 50 corte: 1.5 margem: 40.      "margem do recorte em mm de papel"
p corte: 'CORTE AA' de: 0@2 ate: 6@2 escala: 50.             "olha para a esquerda de quem vai de a para b"
p fachada: #sul nome: 'FACHADA' escala: 50.                  "#sul #norte #leste #oeste, vista de fora"
p linhasNivel: 'CORTE AA' esquerda: 4 direita: 24.           "mm de papel além do desenho; é o que corte: e fachada: já fazem; cabeça à direita"
p preencheCorte: 'PLANTA'.                                   "cinza no que é cortado; vale para planta e corte"
p preencheCorte: 'PLANTA' cinza: 120 padrao: 'diagonal'.     "hachura: regex do padrão do modelo; tom 0 a 255"
p perspectiva: '3D' escala: 50.   p perspectiva: '3D' escala: 50 azimute: 225 elevacao: 30.
"anotação"
p etiquetas: 'PLANTA'.                                       "ambiente: nome e área; porta e janela: marca"
p etiquetasDeTipo: 'PLANTA'.                                 "porta e janela: marca do TIPO"
p arruma: 'PLANTA'.                                          "afasta etiqueta e número de cota do que encostam; etiquetas: e cotas já fazem no fim do aplica"
p choques: 'PLANTA'.                                         "o que ainda se encosta: #('etiqueta P1 x linha de cota'); vazio = tudo com folga"
p cotas: 'PLANTA'.                                           "4 lados por fora + as medidas livres de cada ambiente"
p cotasExternas: 'PLANTA' lados: #(sul oeste).               "vãos a 15 mm da parede, paredes a 22, total a 29"
p cotasExternas: 'PLANTA' lados: #(norte) linhas: 'vaos,total'.
p cotasInternas: 'PLANTA' fx: 0.1 fy: 0.88.                  "posição das linhas dentro do ambiente, 0 a 1"
p cota: 'c1' na: 'PLANTA' em: 2@1 sentido: #x.               "entre as faces de parede que cercam o ponto"
p cotasCorte: 'CORTE AA'.                                    "o mesmo, no lugar livre do corte"
p cotasCorte: 'CORTE AA' em: 2@2.                            "pé-direito e cotas de nível"
p texto: 'n1' na: 'PLANTA' em: 1@1 diz: 'NOTA' altura: 2.5.
"tabelas e folha"
p tabelaAmbientes: 'AMBIENTES'.   p tabelaPortas: 'PORTAS'.   p tabelaJanelas: 'JANELAS'.
p tabelaPortasPorTipo: 'PORTAS'.   p tabelaJanelasPorTipo: 'JANELAS'.     "uma linha por marca de tipo"
p tabela: 'PAREDES' categoria: 'Walls' campos: #('Tipo' 'Comprimento') ordem: #('Tipo') totais: #('Comprimento').
p folha: 'ARQ-01' nome: 'CASA' formato: 'A2'.                "usa a margem do modelo com A2 no nome; sem ela, faz uma simples com quadro de carimbo"
p prancha: 'ARQ-01' nome: 'CASA' vistas: #('PLANTA' 'CORTE AA' 'PORTAS').       "folha que se dispõe sozinha, no menor formato em que cabe; e … formato: 'A2' vistas:"
p poeDesenho: 'PLANTA' em: 150@290.                          "centro do DESENHO (poe: usa o do recorte), com o título logo embaixo"
p poe: 'PLANTA' em: 150@290.                                 "centro da vista em mm; tabela: canto superior esquerdo"
p carimbo: {'obra'. 'CASA'. 'titulo'. 'PLANTA'. 'rev'. 'R00'. 'escala'. '1:50'. 'data'. '…'. 'autor'. '…'. 'formato'. 'A2'}.
p camposDaFolha: {'SHEET_DRAWN_BY'. 'X'}.                    "se a margem é a do template: parâmetros dela"
p revisao: 'R00 - EMISSÃO INICIAL' data: '27/12/2026'.
p codigo: 'Une(K("a"), K("b"))' rotulo: 'une'.               "qualquer C# na mesma fila"
"falar com o Revit"
p ensaia.   p aplica: 'modelo'.   p fila.   p tira: 'janela J1'.   p descarta.
p confere.            "o que está errado em todas as folhas; vazio = nada (ver acima)"
p conferencia.        "ARQ-01: papel 594 x 420 / PLANTA: 20,30 a 90,80 [FORA DA MARGEM] [SOBREPOE x]"
p foto: 'PLANTA'.     "caminho do PNG"
p tipos: 'porta'.     "famílias e tipos do modelo"
p tabela: 'PORTAS'.   p quantidades.   p quantidadesEm: 'C:\x\QUANTIDADES.csv'.   p niveis.
p salva.   p pdf: 'C:\x\A.pdf'.   p pdf: #('ARQ-01' 'ARQ-02') em: 'C:\x\A.pdf' porCima: true.
```

## C# livre e Revit: `ImperiumRevitVivo`

```smalltalk
ImperiumRevitVivo abreRevit: 47105.   ImperiumRevitVivo espera: 100.   "repetir o espera: enquanto disser 'ainda abrindo'"
ImperiumRevitVivo limiteRam: 60.                                  "RAM (%) até a qual abreRevit: abre; padrão 58, de 30 a 80; nil volta ao padrão"
ImperiumRevitVivo porta: 47105.                                   "fixa a porta de outra instância"
ImperiumRevitVivo padrao resumo.                                  "Casa ção | vista Térreo | seleção 0 | chaves 7 | avisos 2 | C:\x\Casa ção.rvt"
ImperiumRevitVivo consultar: 'Conta(BuiltInCategory.OST_Walls)'.  "resultado, sem transação"
ImperiumRevitVivo ensaiar: 'UpWall("m/1", P(0,0), P(500,0))'.     "ensaio (desfeito): … | +3 ~1 -0 (Paredes +3 ~1) | 42 ms"
ImperiumRevitVivo executar: '…' transacao: 'muro'.                "ok: … | +3 ~1 -0 (Paredes +3 ~1) | 42 ms"
ImperiumRevitVivo padrao arquivos: #('C:\a.csx' 'C:\b.csx') tx: 'dois' ensaio: false.
ImperiumRevitVivo mudancas.                                       "o que se mudou à mão no Revit, uma linha por transação (ImperiumTabela)"
ImperiumRevitVivo foto: 'PLANTA'.   ImperiumRevitVivo abre: 'C:\x\A.rvt'.   ImperiumRevitVivo padrao zera.
ImperiumRevitVivo compila: 'UpNivel("a", "b", 1)'.                "'ok' ou os erros, SEM Revit (cerca de 3 s)"
ImperiumRevitVivo fechaRevit.                                     "sem salvar; só a instância aberta por abreRevit:"
```

- Biblioteca = os 4 `.csx` da ponte (`base`, `doc`, `modelo`, `rapido`; aqui em **cm**) + `lib\arquitetura.csx`, `lib\pecas.csx` e `lib\prancha.csx` desta pasta. Vai ao Revit na 1ª chamada e
  de novo só quando muda. `extras: false` usa só a da ponte, com a mesma versão do cliente Python da ponte (`revit_live.py`).
- Erro em uma linha, com até 3 diagnósticos e dica: `Revit: NullReferenceException: … (transação desfeita) | dica: …`.
- **Trava de memória**: `abreRevit:` lê a RAM e a CPU (tenta por uns 30 s) e só abre com a RAM abaixo de `limiteRam`. Ao recusar, diz o valor lido, o limite e
  como mudar. O Revit com um projeto pequeno somou uns 20 pontos (56,8 antes, 75 a 77,5 depois); limite acima de 60 tende a passar do teto de 80.
- `novo:…porCima: true` com o mesmo arquivo já aberto fecha o aberto **sem salvar** e refaz (o comando `new` do complemento, sozinho, dá erro nesse caso e deixa
  `~<nome>_novo.rvt` na pasta).
- O servidor corta em 120 s por padrão: comando longo pede `-t` maior.

## RevitBridge e biblioteca C#

O Imperium fala com o Revit pelo **RevitBridge**, um complemento do Revit (C#, `Bridge.cs` e `Live.cs`) que não faz parte deste repositório. A pasta dele é dada pela
variável de ambiente **`IMPERIUM_REVITBRIDGE`** (sem ela, `<IMPERIUM_SCRIPTS>\revit_bridge`; as duas vazias = sem ponte). Dela saem:
- `lib\*.csx`: a biblioteca da ponte (`base`, `doc`, `modelo`, `rapido`), carregada antes da desta pasta;
- `abre_instancia_opcional.ps1`: usado por `ImperiumRevitVivo abreRevit:` (sem a variável, `abreRevit:` recusa);
- `bin\v_det10\RevitBridge.dll` e as DLLs do Roslyn: usadas pelo compilador de conferência (`compila\`, `ImperiumRevitVivo compila:`), que lê só `IMPERIUM_REVITBRIDGE`.

O C# do projeto por especificação (`lib\arquitetura.csx`, `lib\pecas.csx`, `lib\prancha.csx`) mora nesta pasta. É lido do disco a cada chamada: melhoria na biblioteca
vale na chamada seguinte, sem remontar a imagem. A leitura do JSON fica em `Imperium-Revit-Especificacao.st` e `Imperium-Revit-Projeto.st`.

**Tipo errado é acusado na validação**: tabela de tipos por campo (`ImperiumRevitEspecificacao class>>tipos`: número, texto, ponto, lista de textos), conferida em
`confere:parte:`; item com tipo errado fica de fora da leitura. Também: `em` vazio ou de outra forma = "falta em"; `cotas` da vista (true, false, lados ou ponto);
`furo` de piso; nome de ambiente; `arquivo` que não é texto não estoura a validação.

## O que veio do antigo

| Antes | Agora |
|---|---|
| `revit_live.py exec -q` / `--tx` / `--dry` / `--fresh` / `--nolib` | `consultar:` / `executar:transacao:` / `ensaiar:` / `roda:tx:fresco:args:limite:lib:ensaio:` |
| `state`, `changes`, `img`, `lib`, `reset` | `padrao resumo` (inteiro: `estado`), `mudancas`, `foto:`, `padrao carregaLib`, `padrao zera` |
| `revit_bridge.py open`, `new`, `save` e os outros comandos | `abre:`, `novo:modelo:porCima:`, `salva:`; qualquer outro: `comando:pares:` |
| `abre_instancia_opcional.ps1` | chamado por `abreRevit:` |

Diferenças assumidas: a resposta impressa é uma linha (o antigo imprimia o JSON); porta que nunca respondeu não é insistida por 2 min; a procura vai até a 47106.

## Ilhas

- **Os `.csx`, `Bridge.cs` e `Live.cs`** rodam dentro do Revit: continuam em C#.
- **`abre_instancia_opcional.ps1`**: responde ao aviso de complemento não certificado; nasce pelo WMI, porque a ponte de processos encerra os filhos.
- **`dotnet`** (`compila\`): só para conferir C# sem Revit. **Python**: só no gabarito do teste, que não vem neste repositório.

## Provas

**Sem Revit, `teste.st`: OK 65 / FALHA 0.** Pedidos e respostas iguais aos do cliente Python da ponte (`revit_live.py`, pelo gabarito do teste), um a um, contra uma ponte de mentira que segue o
protocolo do `Live.cs` (respostas compostas à mão); versão da biblioteca; dicas; geometria; fila, erro e conserto; e o C# de todas as mensagens compila
contra a API do Revit 2025.

**No Revit 2025, `teste_revit.st`: OK 32 / FALHA 0** (com a conferência, o exemplo da especificação do zero ao PDF e defeitos plantados), um quiosque de 5 x 3 m do zero ao PDF, lido de volta: níveis aproveitados do template; paredes de
15 e 10 cm com o lado de fora para fora; portas e janelas com medida, peitoril e marca; giro das portas para o lado pedido; áreas 7,56 e 4,86 m² = conta à
mão; valores das cotas; etiquetas; tabelas; escala 1:50; folha A2 sem sobreposição; quantidades; salvar; PDF; **repetir tudo só diz manteve**; mover uma
janela mexe só nela. Folha e detalhes olhados ampliados.

| Passo (quiosque) | Tempo |
|---|---|
| Abrir o Revit até responder | 29 s |
| Documento novo pelo template | 9,4 s o primeiro da sessão; 1,8 a 2,2 s os seguintes |
| Biblioteca no REPL | 2,9 s a primeira (12,3 s com a espera do Revit); 0,4 a 1,1 s depois |
| Modelo (25 elementos) | 0,8 a 1,0 s |
| 4 vistas · etiquetas e cotas · tabelas, folha e carimbo | 0,1 a 0,2 s · 0,4 a 0,5 s · 1,4 a 1,8 s |
| Salvar · PDF | 0,2 a 0,4 s · 2,1 a 4,8 s |

RAM: 45 % antes, 62 a 63,5 % com o Revit e o Imperium abertos, 46 % depois de fechar.

### O que a prova ensinou

- **O template aplica um modelo de vista que trava a escala em 1:100**: `planta:`, `corte:`, `fachada:` e `perspectiva:` soltam a vista dele.
- **A etiqueta de janela do template mostra a marca do TIPO, e a de porta, a da peça.** Antes de aplicar etiquetas, o projeto carrega as duas que faltam
  (`Etiqueta de janela - marca`, `Etiqueta de porta - marca de tipo`), feitas trocando a categoria das do template; uma vez por modelo, fora da transação.
- **Arrumação** (`lib\pecas.csx`): trabalha em mm de papel com paredes, giros, etiquetas, textos, números, linhas de cota e de chamada, beira de piso e linha de corte.
  Só mexe no que está em choque; repetir não move de novo. Número que não cabe entre as linhas de chamada sai ao lado, com guia reta. Etiqueta que não cabe
  sem encostar fica no lugar de menor choque e vira nota: mudar o ponto do ambiente ou a linha do corte. Parede inclinada não entra na conta.
- Com calçada, a primeira linha de cota começa 6 mm depois dela.
- **O template só tem margem A1.** A2 e A3 saem da margem simples feita aqui, que é a do quadro do `carimbo:`.
- **A linha do corte se alonga 34 mm de papel** para a marca ficar fora das cotas; por isso a vista do corte ocupa o modelo + 68 mm. Na planta com corte,
  a caixa também: contar com modelo + cerca de 110 mm de largura na folha (modelo sem o beiral). A linha atravessa a planta: passá-la fora das etiquetas.
- **Centro da folha**: o título fica 10 mm à esquerda e uns 17 mm abaixo da vista; a `conferencia` já o mostra. O retângulo da tabela tem 2 mm de folga.
- **Laje na cota do topo da parede**: sem `une:com:` as linhas da parede aparecem na laje; com ela, a área da parede perde a faixa da laje.
- Etiqueta de ambiente fica no ponto do `ambiente:em:`; em ambiente estreito, escolher o ponto longe do giro da porta.
- `cotasCorte:em:` põe a cota no ponto dado: escolher um que não caia sobre janela ao fundo.
- Biblioteca alterada com o Revit aberto: o REPL recomeça sozinho (variáveis suas se perdem), senão a função nova fica ambígua com a antiga.

**Não provado no Revit**: `abre:`, `aberto`, `pavimento:ate:` com vários pavimentos, contorno que não seja retângulo, `tipo:`,
`texto:`, `cota:na:em:sentido:`, `tabela:categoria:`, `camposDaFolha:`, `revisao:`, `apagaNiveisSobrando`, A3, PDF de várias folhas (compilam e foram conferidos só na montagem).

## Ficou de fora

- Comandos prontos do suplemento sem mensagem própria (muro, armadura, pranchas de ferro, IFC, DWG…): por `comando:pares:`.
- Estrutura, tubo, eletroduto e terreno: já existem no C# (`UpViga`, `UpTubo`, `UpTopo`…) e entram por `codigo:rotulo:`; sem mensagem em português.
- Escada, telhado inclinado, guarda-corpo, forro, parede inclinada na cota automática, perspectiva cônica.
- Tabela única de portas e janelas: são duas; falta conferir se a tabela de várias categorias do Revit aceita largura e altura.
