# AutoCAD por COM em Smalltalk (módulo E)

Substitui o `acad_com.py` da biblioteca Python de referência (comandos no AutoCAD já aberto) e acrescenta a biblioteca geral de desenho por COM numa instância própria e invisível: desenhar, cotar, hachurar, blocos, folhas, plotar, gravar em arquivo novo.
Placar do `teste.st` em 26/12/2026: **OK 50 / FALHA 0** (inclui 9 verificações contra o `acad_com.py` nos mesmos arquivos e 10 contra o ezdxf).

Carregar (numa chamada; usar na seguinte): `Compiler evaluate: 'G:\Meu Drive\Imperium\engenharia\cad\com\carrega.st' asFileEntry fileContents`

| Arquivo | Conteúdo |
|---|---|
| `Imperium-Acad.st` | `ImperiumAcad` (o programa), `ImperiumAcadDesenho` (documento), `ImperiumAcadEspaco` (onde se desenha), `ImperiumAcadFolha` (layout), `ImperiumAcadVigia` (janela modal e tempo limite), `ImperiumAcadErro` |
| `Imperium-Acad-Pdf.st` | `ImperiumAcadPdf junta: caminhos em: destino`, junta PDFs do DWG To PDF sem programa externo |
| `Imperium-Com-Extensao.st` | extensões do `ImperiumCom` (seção 6) |
| `teste.st`, `teste_acad_com.st` | bateria; o segundo é chamado pelo primeiro |

COM longo trava o servidor: usar em **cópia própria da imagem**, com a fila `com.lock` e `ImperiumRam espera: 58` antes.

## 1. Exemplo (respostas reais)

```smalltalk
ImperiumAcad usando: [:cad | | d m f |
	d := cad novo.                                             "ImperiumAcadDesenho Drawing2.dwg; em metros (novoEm: 4 = mm, 5 = cm)"
	d camada: 'PAREDE' cor: 3 tipo: nil espessura: 0.3; camada: 'COTA' cor: 1.
	d estiloDeCota: 'COTA50' escala: 0.05 casas: 2.            "0.05 = 1:50 em metro"
	m := d model.
	m camada: 'PAREDE'; retangulo: #(0 0 10 5).
	m texto: 'Sala' em: #(1 1) altura: 0.25.
	m camada: 'COTA'; estiloDeCota: 'COTA50'; cotaDe: #(0 0) a: #(10 0) linha: #(0 -1) giro: 0.
	f := d folha: 'A3-01' papel: 'A3' com: [:x |
		x retangulo: #(10 10 410 287).
		x viewportEm: #(210 150) largura: 380 altura: 240 alvo: #(5 2.5) escala: 50].
	d apagaFolhas: #('Layout1' 'Layout2').
	f plotaEm: 'C:\trab\A3-01.pdf'.                            "'C:\trab\A3-01.pdf'"
	d salvaEm: 'C:\trab\novo.dwg']                             "'C:\trab\novo.dwg'"
```

## 2. O programa (`ImperiumAcad`)

| Expressão | Resposta |
|---|---|
| `ImperiumAcad usando: [:cad \| …]`, `usando:limite: s` | abre a instância própria, avalia, **fecha sempre** (padrão 900 s) |
| `ImperiumAcad abre` / `abreLimite: 300`; `cad fecha` | `ImperiumAcad pid 18044 próprio`; `'AutoCAD pid 20176 fechado em 2363 ms'` |
| `ImperiumAcad abre` com AutoCAD já aberto | `ERRO: AutoCAD.Application já está aberto (pid 18044); … nada foi tocado` |
| `ImperiumAcad estado` | `'nenhum AutoCAD aberto (nada foi aberto)'` ou `'AutoCAD 25.0s pid 18044 (do usuário), 2 documentos [Drawing1.dwg] [novo.dwg *]; ativo novo.dwg: 3 entidades no Model, 4 camadas, layout Model, INSUNITS 6, FILEDIA 1, CMDACTIVE 0'` (`*` = não salvo) |
| `cad copiaDe: 'C:\x.dwg' em: 'C:\trab\copia.dwg'` | `ImperiumAcadDesenho copia.dwg`; o original nunca é aberto e a cópia é conferida por SHA-256 |
| `cad abreSoLeitura: 'C:\x.dwg'` | abre só para ler |
| `cad janelasCanceladas` | linhas do vigia (`'janela cancelada: Page Setup Manager (#32770) …'`) |
| `ImperiumAcad filedia`, `restauraFiledia` | `#(1 1)` (perfis do AutoCAD e do Civil 3D); quantos corrigiu |
| `ImperiumAcad confereSaida: 'C:\exemplo\acervo\x.dwg'` | `ERRO: RECUSADO: … está numa pasta protegida` |
| `ImperiumAcad protegidas` · `protegidas: #('C:\exemplo\acervo')` · `protegidas: nil` | pastas protegidas: da variável `IMPERIUM_PROTEGIDOS` (separadas por `;`), ou a lista fixada; `nil` volta à variável |
| `ImperiumAcad permitindoAcervo: [ … ]` | libera gravar numa pasta protegida dentro do bloco; sobre arquivo existente, nunca |

### AutoCAD do usuário (equivalência com o `acad_com.py`)

`u := ImperiumAcad aberto`. Ler é livre; escrever, só pelo nome do documento ativo e numa marca de desfazer (um Ctrl+Z). Nunca salva, fecha, cria nem abre desenho dele. `u fecha` só desliga.

| `acad_com.py` | Aqui |
|---|---|
| `estado` · `camadas` · `selecao` · `var A B` | `ImperiumAcad estado` · `u ativo camadas` · `u ativo selecao` · `u ativo vars: #('A' 'B')` → `'INSUNITS=6 CLAYER=''0'''` |
| `… --doc X.dwg` | `u escreverEm: 'X.dwg' fazendo: [:d \| …]`; nome errado → `ERRO: RECUSADO: o documento ativo é 'novo.dwg', não 'outro.dwg'` |
| `cria-camada N --cor --tipo --espessura` | `d camada: 'N' cor: 5 tipo: 'DASHED' espessura: 0.3` |
| `texto` · `bloco` · `cota` · `xref` | `d model texto:em:altura:giro:alinhado:` · `insere:em:escala:giro:` · `cotaDe:a:linha:` · `xref:em:escala:` |
| `georref` | `d georrefAngulo: 30 escala: 1.5 x: 1000 y: 2000` → nº de entidades |
| `purge-audit` · `lisp "(…)"` · `plota-png` | `d purgeAudit` · `d lisp: '(+ 1 2)'` → `'3'` · `d plotaJanela: #(x0 y0 x1 y1) em: 'p.png'` |

## 3. Desenho (`ImperiumAcadDesenho`)

- Variáveis: `var:`, `var:valor:`, `vars:`. Unidade: `mmPorUnidade`. Resumo: `resumo`.
- Camadas: `camadas` (tabela: nome cor tipo espessura ligada congelada travada plota), `camada:cor:`, `camada:cor:tipo:espessura:`, `naoPlota:`.
- Estilos: `estiloDeTexto:fonte:`, `estiloDeCota:escala:casas:` (2,5 mm de papel, traço arquitetônico, vírgula).
- Blocos: `bloco: 'P1' base: #(0 0) com: [:b | …]`, `blocos` → `#('_ArchTick')`.
- Por handle: `trocaTexto: '2CA' por: 'Sala: 50 m²'` → `'2CA: ''Sala'' -> ''Sala: 50 m²'''`; `move: {'2CA'} paraCamada: 'COTA'` → `1`; `moveTudoDa:paraCamada:`; `handle:`.
- Leitura: `inventario` (espaço, tipo, camada, n), `layouts` → `#('Model' 'A3-01')`, `espacos`, `selecao`.
- LISP: `lisp: '(foo 1)'` → `ERRO: LISP: no function definition: FOO`. Resposta até 460 caracteres.
- Folhas: `folha:papel:com:` (A0 a A4, paisagem, monochrome.ctb), `folha:papel:ctb:com:`, `apagaFolhas:`, `ativa:`.
- Plotar: `plota: 'ARQ-01' em:`, `plotaTudoEm:` (todas as folhas num PDF) → nº de páginas, `plotaJanela:em:` (`.png` ou `.pdf`).
- Gravar: `salvaEm:` (arquivo novo; repetido → `ERRO: RECUSADO: já existe, nada gravado: …`), `salva` (na própria cópia), `originalIntacto` → `true`, `fecha`.

## 4. Onde se desenha (`ImperiumAcadEspaco`: Model, folha ou bloco)

Pontos `#(x y)`, `#(x y z)` ou `x@y`; ângulos em graus. `camada:`, `rgb:`, `estiloDeTexto:`, `estiloDeCota:` valem para o que vier depois. Cada mensagem devolve o objeto COM (`ler: 'Handle'`, `ler: 'Area'`).
`linhaDe:a:` · `poli:` · `poli:fechada:` · `retangulo: #(x0 y0 x1 y1)` · `circulo:raio:` · `arco:raio:de:ate:` · `texto:em:altura:` · `texto:em:altura:giro:alinhado:` (`#esquerda #meioEsquerda #centro #meioDireita`) · `mtexto:em:largura:altura:` · `cotaDe:a:linha:` (alinhada) · `cotaDe:a:linha:giro:` · `hachura:` (sólida) · `hachura: {contorno. furo} padrao: 'ANSI31' escala: 0.1 angulo: 45` · `atributo:valor:em:altura:` · `insere:em:` · `insere:em:escala:giro:atributos:` · `xref:em:escala:`.
Na folha, também `viewportEm:largura:altura:alvo:escala:` e `plotaEm:`.

## 5. Tempo × Python (26/12/2026, CASA_ARQ_R00.dwg, 599 entidades)

| Trabalho | ImperiumAcad | `acad_com.py` |
|---|---|---|
| 7 comandos de escrita (camada, texto, bloco, cota, xref, lisp, georref) | 1,2 a 1,4 s | 3,4 a 4,7 s |
| `estado` + `camadas` | 33 a 49 ms | 1,3 a 1,9 s |
| PNG de uma janela | 3,2 a 3,7 s | 3,4 a 4,1 s |

O Python paga um processo novo por comando. No PNG o tempo é do AutoCAD. Sem par no Python: subir 14 a 16 s; fechar 2 a 3 s; desenho de teste 0,6 a 0,8 s; 100 linhas 94 ms; folha A3 0,5 s; PDF de uma folha 3,0 a 3,4 s; 4 folhas A2 num PDF 12 a 13 s. Ligar-se a um programa na área do usuário: 0,6 a 1,2 s.
RAM com o AutoCAD aberto: 45 a 49 % da máquina (cerca de 1,2 GB dele).

**Conferência contra o Python**: os mesmos comandos em duas cópias do mesmo DWG; as duas gravadas e lidas pelo ezdxf: 603 entidades e 5.679 números, diferença máxima 0.

## 6. Extensões e o que saber antes de montar a imagem

- `ImperiumCom class>>arranjoTipado:` **substitui** o método de `Imperium-Programas.st` (mesmo código mais o tipo 9, objetos). Outra extensão do mesmo método não deve ser carregada junto.
- Métodos novos no `ImperiumCom class`: `objetos:`, `pegaAtivo:reservado:em:`, `ativo:dono:`, `ponteiroAtivo:`, `ponteiroAtivoDaAreaComum:`, `naAreaComum:`, `correnteDe:tamanho:`, `desembrulha:iid:em:`, `programaDoAtivo`.
- **A lista de objetos COM ativos é separada por área de trabalho do Windows.** O servidor do Imperium vive numa área invisível e, sozinho, não vê o AutoCAD do usuário. `ativo:dono:` olha na área daqui e depois na comum, por um PowerShell sem janela que devolve o objeto empacotado.
- O AutoCAD aberto por aqui nasce na área invisível: não aparece para o usuário, e um script rodado fora do Imperium não o enxerga.

## 7. Proteções

- **Vigia**: PowerShell sem janela que cancela janela modal aberta há mais de 6 s e encerra só o pid próprio no tempo limite. Com `pid:limite:prazo:ram:`, também com a RAM da máquina acima do corte em duas leituras (usado pela `ImperiumC3dSessao`; o `ImperiumAcad` segue sem esse corte).
- **Preferências do usuário** mexidas na sessão (Page Setup Manager ao criar folha, viewport automática, pasta dos plotters): devolvidas no `fecha`. Até lá ficam em `%LOCALAPPDATA%\imperium_trabalho\imperium_cad\preferencias_a_devolver.txt`; se a sessão for interrompida, a próxima as devolve. `ImperiumAcad preferenciasPendentes` → `nil` quando não há nada a devolver.
- **PDF sem abrir visualizador**: cópia do `DWG To PDF.pc3` com essa opção desligada, em `…\imperium_cad\plotadores`. No AutoCAD do usuário usa-se o pc3 dele, que abre o PDF.
- AutoCAD ocupado no `fecha`: é encerrado pelo pid; pode levar cerca de 60 s até desistir da chamada (caminho não exercitado pelo teste).

## 8. Diferenças em relação ao `acad_com.py`

Em 27/12/2026 o laço do `georref` do `acad_com.py` com folha ativa foi corrigido (provado no accoreconsole, ainda não no AutoCAD com janela).

- `georref`: o Python gira pela linha de comando e **entra em laço se uma folha estiver ativa** (visto em 26/12/2026, com a ARQ-01 ativa); aqui é por COM e funciona com qualquer layout ativo. No teste as duas cópias estão no Model.
- `plota-png`: aqui a configuração de página do Model é devolvida e arquivo existente é recusado; o Python muda a página e apaga o arquivo anterior.
- `camadas`: espessura em mm; padrão, por camada e por bloco viram `-1` (o Python mostra o código). Traz também `plota`.
- `estado`: não lista CANNOSCALE, CECOLOR e DIMLAYER; usar `vars:`.

## 9. Fora, ilhas e limites

- **Fora**: Civil 3D (módulo `c3d`); chamada (leader), cota angular e de raio, elipse, spline, tabela, folha em retrato. Dá para criar pelo objeto COM: `m cria: 'AddEllipse' com: {…}`.
- **Ilhas**: nenhuma em Python (só o gabarito do teste). PowerShell com C# no vigia e na ligação com a área comum; `certutil`, `reg` e `taskkill` do Windows.
- Só testado no AutoCAD 2025 em inglês.
- **Não testado com um AutoCAD de verdade aberto pelo usuário na tela.** O caminho do usuário foi testado contra a própria instância, e a travessia entre áreas, com um objeto COM de teste. No primeiro uso real, começar por `ImperiumAcad estado` e `camadas`.
- `ImperiumAcad aberto` liga-se à primeira instância registrada: com mais de uma aberta, conferir o pid no `estado`.
- `georrefAngulo:…` move o Model e não as viewports: depois dele as folhas ficam vazias até reposicionar. Camada travada não foi testada.
- Com o arquivo aberto no AutoCAD, o SHA-256 dele não se calcula: fechar antes.
- `ImperiumAcadPdf` só lê PDF com tabela xref simples (o do DWG To PDF).

## 10. Rodar o teste

Numa cópia da imagem, com `com.lock` seu e nenhum AutoCAD aberto: `imperium.sh -max 0 -bruto -t 540 -f teste.st` (~85 s). Resultado e arquivos em `%LOCALAPPDATA%\imperium_trabalho\imperium_cad\E\teste_<hora>\`.
