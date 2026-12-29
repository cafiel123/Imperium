# Programas do Windows em Smalltalk puro, 25/12/2026

`Imperium-Programas.st` (categoria `Imperium-Programas`) comanda Excel, Word, PowerPoint, MS Project e AutoCAD (e qualquer programa COM de processo próprio) **sem Python**: FFI direto no `ole32.dll` (CoInitializeEx, CLSIDFromProgID, CoCreateInstance com CLSCTX_LOCAL_SERVER) e no `oleaut32.dll` (BSTR, VARIANT, SAFEARRAY), e `IDispatch` chamado pela tabela virtual (GetIDsOfNames, Invoke, Release), com a função chamada pelo endereço. O Revit vai pelo RevitBridge (`ImperiumRevit`). Substitui a `ilha_python` (as duas não se carregam juntas). Nenhum arquivo `.py`.

## Usar

    Compiler evaluate: 'G:\Meu Drive\Imperium\nucleo\programas\carrega.st' asFileEntry fileContents.
    xl := ImperiumPrograma abrir: 'Excel.Application'.   ws := xl Workbooks Add Worksheets: 1.
    (ws Range: 'A1:J10') Value: matriz.   (ws Range: 'A1:J10') Value.   "tabela 10 x 10 (100 valores), 1ª linha: …"
    acad := ImperiumPrograma abrir: 'AutoCAD.Application'.  ms := acad Documents Add ModelSpace.
    ms AddLine: (ImperiumCom duplos: #(0 0 0)) with: (ImperiumCom duplos: #(300 400 0)).   ms itens.   acad fechar.

- **Mesma interface da ilha_python**: `ImperiumPrograma abrir: registrado: fechar pid progid compartilhada abertoEmMs vivo aplicacao`; o relato de `fechar` tem as chaves `saiu forcado ms fechados problemas vivoDepois pid compartilhada`. Procurador `ImperiumComObjeto`: unária = propriedade ou método; **1 argumento** = grava se o `ITypeInfo` diz que o membro se grava, senão chama com o argumento; 2 ou mais = chama. Explícitos: `ler: gravar:valor: chamar: chamar:com: chamar:com:nomeados: item: item:put: valor itens do: soltar impTipo`. `itens` usa o enumerador (`_NewEnum`): vale para coleção que começa em 1 (Office) e em 0 (AutoCAD).
- **Valores**: nil, booleano, inteiro, Float, texto (acento e emoji), data (`DateAndTime`/`Date` ↔ data do COM, pelos campos locais), objeto COM; Array de Arrays = SAFEARRAY 2D numa chamada só; `ImperiumCom duplos:` / `ImperiumCom arranjo:tipo:` = SAFEARRAY tipado (pontos do AutoCAD); erro de célula = texto do Excel (`'#DIV/0!'`); `ImperiumCom ausente` = argumento opcional omitido.
- **Resposta curta por padrão**: todo SAFEARRAY volta como `ImperiumComTabela` (um Array com `printString` de dimensões, contagem e começo: 10.000 células = 87 caracteres); o dado completo está em `at:`, `linhas`, `asArray`.
- **Erros** (`ImperiumComErro`, com `hresult`): uma linha em português, com a descrição do programa, o HRESULT e o membro. Programa ocupado: repete por até 60 s.
- **Segurança**: ponteiro nulo conferido antes de cada chamada; todo ponteiro vivo fica numa `ImperiumComCelula` e recebe `Release` **uma vez só**; `ImperiumCom` zera o registro na partida da imagem (sem `Release`) e faz `fechaTudo` no `shutDown:` (antes de salvar ou sair).
- **Regras de COM**: só `LocalServer32`; nunca `GetActiveObject`; o pid sai do `Hwnd` ou da diferença de processos, e instância que não se prova nova é recusada; **PowerPoint, Project e AutoCAD já abertos = recusa antes de qualquer chamada** (reaproveitam ou se anexam à instância aberta); `fechar` encerra só o pid aberto por aqui, e só se ele não sair em 15 s.
- **ImperiumRevit** (TCP de linhas JSON do RevitBridge, por socket do Cuis): `responde estado consultar: ensaiar: executar: versao novoProjeto:modelo: sair`. Não abre o Revit: quem precisa sobe uma instância do Revit com o RevitBridge antes (porta 47101 a 47105).
- **Fonte `planilha` da linguagem** (`ImperiumLinguagem`): `da planilha "C:\x.xlsx", onde valor > 10` ou `fonte: planilha "C:\x.xlsx|Planilha1"` (a aba é opcional; nome ou trecho único). **Desde 28/12/2026, `.xlsx` e `.xlsm` são lidos direto do arquivo, sem Excel** (`lerPlanilhaDireto:aba:`, pela família `nucleo\planilha`; nada é gravado): 1 a 300 ms contra 3,3 a 11,6 s pelo Excel, e o servidor não para. O Excel próprio e invisível (`lerPlanilhaPeloExcel:aba:`: pasta **só leitura**, área usada numa chamada, fechada sem salvar, instância encerrada) só entra para `.xls`, arquivo que a leitura direta não lê e planilha com fórmula sem valor guardado (gravada sem passar pelo Excel, como a da `ImperiumPlanilhaNova`). 1ª linha = nomes das colunas. Paridade conferida em 28/12/2026 em cópias de duas planilhas grandes de trabalho: 297.386 células, 0 diferenças. O `carrega.st` cadastra a fonte se a linguagem já estiver na imagem (no `pacotes.txt` ela vem antes).
- **Armadilha do `Range.Value` (achada em 28/12/2026)**: célula com formato de moeda volta como *Currency* do COM, com 4 casas (2.780,3050147 → 2.780,305). Para número inteiro use `Value2`; o `Value` serve para data. A leitura pelo Excel da fonte `planilha` junta os dois (`celula:ou:`: número do `Value2`, o resto do `Value`). Vale para qualquer molde seu: `(ws Range: 'A1:B9') Value2`.
- **ImperiumPython**: Python como ilha externa pela ponte de processos (um `python -I -X utf8 -c` novo por pedido ou por `emLote:`, pedido em JSON pela entrada padrão): `avaliar: avaliar:com: executar: executar:com: emLote: estado fechar padrao limite: impressao impressaoTotal ultimaSaida`. Sem estado entre pedidos e sem `importar:`/`ImperiumPyObjeto`. Erro = `ImperiumPyErro` numa linha com rastro curto; `print` cortado em 4.000 caracteres; tempo esgotado encerra a árvore e avisa.

## Testar

    powershell -NoProfile -ExecutionPolicy Bypass -File "G:\Meu Drive\Imperium\montagem\roda_cuis.ps1" -Script "G:\Meu Drive\Imperium\nucleo\programas\teste.st" -Imagem agente_C -Recriar -Limite 400

Placares em `%LOCALAPPDATA%\imperium_trabalho\imperium_C\` (última linha de cada arquivo), rodada de 25/12/2026:
- `teste.st` (Excel, Word, PowerPoint, Python, Revit fora do ar): **OK 49 / FALHA 0** → `resultado_teste.txt`
- `teste_project.st`: **OK 8 / FALHA 0** → `resultado_project.txt`
- `teste_autocad.st` (limite 500): **OK 8 / FALHA 0** → `resultado_autocad.txt`
- `teste_revit.st <porta> <pid>` (com o Revit subido antes): **OK 11 / FALHA 0** → `resultado_revit.txt`
- `teste_salvar.st` e depois `teste_salvar_confere.st` (sem `-Recriar`): **OK 5 / FALHA 0** → `resultado_salvar.txt`
- `teste_planilha.st` (numa cópia da imagem final, que tem a linguagem): **OK 9 / FALHA 0** → `resultado_planilha.txt` (repetido em 28/12/2026 com a leitura direta: OK 9 / FALHA 0)
- `teste_colunas_planilha.st` (28/12/2026; sem COM, numa cópia da imagem que tem a linguagem e a família planilha): nome de coluna, colchetes, banco, leitura direta e `Value2` → `%LOCALAPPDATA%\imperium_trabalho\imperium_tl\teste_colunas\<rodada>\resultado.txt`
- Rodada final (04h49–04h55), sobre a cópia `final_c` da `Imperium.image` de 04h24, sem recarregar o pacote: Revit **OK 11 / FALHA 0** e salvar **OK 5 / FALHA 0**. `teste_revit.st` e `teste_salvar.st` só carregam o pacote numa imagem que ainda não o tem.

Todos conferem que não sobrou processo (pids antes × depois). Os arquivos de teste (`.mpp`, `.dwg`, `.rvt`) são novos e ficam só nessa pasta. O `teste.st` começa conferindo, no fonte, que cada método foi compilado.

## Medido (subir / leitura simples / fechar)

| Programa | Subir | Leitura simples | Fechar | Comparação com a ilha_python |
|---|---|---|---|---|
| Excel | 0,73 a 0,84 s | 2 ms; chamada pequena 0,18 ms | 1,9 s | 0,8 s / 0,11 a 0,29 ms / 2,9 s |
| Word | 0,9 s | 1 ms | 2,7 s | 0,9 a 1,0 s / — / 2,9 s |
| PowerPoint | 0,6 a 2,2 s | 0 a 1 ms | 2,4 s | 0,6 a 0,7 s / — / 2,5 s |
| MS Project | 1,0 a 1,3 s | 2 ms | 1,7 a 2,5 s | não testado na ilha |
| AutoCAD | 15 a 24 s | 2 a 27 ms | 1,7 a 2,2 s | não testado na ilha |
| Revit | 20 a 61 s (abridor externo) | ping 10 ms; versão 0,65 s | 6,3 a 7,3 s | não testado na ilha |
| Excel 100 / 10.000 células numa chamada | grava 7 a 51 ms / 72 a 114 ms | lê 0 a 2 ms / 5 a 26 ms | | 8 a 25 ms / 0 a 2 ms (100) |
| Python | 82 a 93 ms por pedido; lote de 100 em 59 a 83 ms | | | processo vivo: 0,11 a 0,29 ms |
| Memória | sem processo extra (VM +4 MB) | | | + trabalhador Python de 30 MB |

## Riscos

- **Chamada COM síncrona: a VM inteira para enquanto ela dura** (servidor incluído). O AutoCAD trava a imagem por 15 a 24 s ao subir; recálculo ou macro longa, o mesmo.
- No `shutDown:` o relógio do Cuis já parou e `Delay wait` derruba a VM: as esperas passam por `ImperiumCom pausa:` (vira `Sleep` do Windows nessa hora).
- Estruturas da memória supõem Windows de 64 bits (a VM de 32 é recusada). No Cuis, `DateAndTime>>year` é um objeto `Year`: usar `yearNumber` ou `dayMonthYearDo:`.
- `ImperiumRevit` com o Revit fechado custa ~2 a 20 s por chamada (procura nas 6 portas).
- Salvar sem sair (`snapshot: true andQuit: false`) trava o Cuis sem janela mesmo sem COM (não é deste pacote).

## Não testado

Recusa do Project e do AutoCAD já abertos (nenhum estava aberto; o caminho é o do PowerPoint, testado); eventos COM; dois processos do Smalltalk no COM ao mesmo tempo.

## Arquivos

`Imperium-Programas.st` (classes `ImperiumCom`, `ImperiumComCelula`, `ImperiumComObjeto`, `ImperiumComTabela`, `ImperiumComArranjo`, `ImperiumComErro`, `ImperiumPrograma`, `ImperiumConexaoLinhas`, `ImperiumRevit`, `ImperiumRevitErro`, `ImperiumPython`, `ImperiumPyErro`; extensão `Object>>isImpComObjeto`), `carrega.st`, `teste.st`, `teste_project.st`, `teste_autocad.st`, `teste_revit.st`, `teste_salvar.st`, `teste_salvar_confere.st`, `teste_planilha.st`, `teste_colunas_planilha.st`.
