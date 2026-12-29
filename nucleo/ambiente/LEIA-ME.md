# Ambiente: RAM, processos, janelas e Agendador (família W20)

Categoria `Imperium-Ambiente`, 12 classes: uso de RAM e CPU, processos, uma passada de vigia de RAM, janelas, um Chrome com pasta de dados
própria para automação, leitura do Agendador do Windows com planos de mudança e uma fila de scripts do PowerShell.

- **Carregar**: `ChangeSet fileIn: 'G:\Meu Drive\Imperium\nucleo\ambiente\carrega.st' asFileEntry` (numa chamada; usar na seguinte).
  Carrega a `nucleo\caixa` se faltar.
- **Testar**: `imperium.sh -bruto -max 0 -t 400 -f teste.st` numa cópia da imagem (28 casos, cerca de 45 s).
  Padrões: RAM com teto 80 %, alerta 76, corte 79; CPU com máximo 80 %, pausa de 20 s; `piso.txt` na pasta do vigia.
- **O vigia de RAM que protege a máquina deve ser um processo à parte** (por exemplo, um `ram_guarda.ps1 vigia` em PowerShell): ele não pode
  depender deste servidor, que sai sozinho depois de parado.

## O que grava ou encerra, e como fica travado

Tudo nasce em **ensaio**: sem a mensagem `valendo` no objeto, a resposta começa por `ENSAIO` e nada muda.

| Mensagem | Com `valendo`, faz | Testado de verdade? |
|---|---|---|
| `ImperiumPlanoDeTarefas>>aplicaCom: pasta` (dos planos `diasUteis`, `semJanela`, `pausar`, `reativar`) | altera o **Agendador** pelo PowerShell, depois de guardar o XML anterior na pasta | **Não.** Só com executor de mentira; os XML são aceitos pelo Windows em memória e os comandos passam na análise de sintaxe |
| `ImperiumVigiaDeRam>>passo` e `roda:` | no corte de RAM, encerra o maior processo de trabalho de agente e os filhos; na CPU alta, pausa por 20 s o que mais usa CPU | Sim, só contra processo aberto pelo teste (`soPids:`) |
| `ImperiumChromeDosAgentes>>abre` | abre o Chrome dos agentes na área de trabalho indicada | Só com programa de teste, na área invisível |
| `ImperiumFilaSequencial>>roda` | roda os scripts da lista com `-Forcar` | Só com scripts de mentira |

Sem ensaio, porque a ordem já está no nome: `ImperiumProcessoVivo>>encerraArvoreValendo`, `suspendeValendo` e `retoma`, e `ImperiumRam retoma`.
Gravam só arquivo novo, na pasta indicada, e nunca por cima: `ImperiumAgendador exporta:`, `ImperiumPlanoDeTarefas>>gravaEm:`.
`ImperiumVigiaDeRam>>log:` e `ImperiumFilaSequencial>>log:` acrescentam ao arquivo indicado.
O resto só lê.

## API, com expressão e resposta

### RAM
```
ImperiumRam status                    → RAM 45,9 % (7,2 de 15,7 GB) | teto 80 % | folga ate o teto 5,4 GB | CPU 17 % (maximo 80 %)     (0,5 s: mede a CPU)
ImperiumRam agora                     → a mesma linha, só com a RAM, na hora
ImperiumRam cabe: 62                  → true          (pode abrir programa: RAM abaixo do limite, com o piso, e CPU abaixo de 80 %)
ImperiumRam agora pct / folga         → número; folga em GB até o teto de 80 %
ImperiumRam cpu / cpu: 1000           → % da CPU, medida em 0,5 s ou nos ms dados
ImperiumRam piso                      → #(72 45)      (limite e minutos do piso.txt; só sobe limite pedido de 60 % ou mais)
ImperiumRam topo texto: 12            → svchost  91  1523 ⏎ chrome  17  1518 ⏎ …      (nome, quantidade, MB)
ImperiumRam espera: 62                → 'LIVRE: RAM 57,5 % …' ou, em 90 s, 'NAO BAIXOU em 90 s: …'
ImperiumRam espera: 62 minutos: 15    → o mesmo, com os minutos do piso se forem mais; pede -t maior na chamada (o servidor corta em 120 s)
ImperiumRam retoma                    → solta o que um vigia tenha deixado pausado; answer os pids
```
A pasta do vigia (`log.txt`, `piso.txt`, `suspensos.txt`) é `%LOCALAPPDATA%\imperium_trabalho\ram_guarda`.

### Processos
```
(ImperiumProcessoVivo comNome: 'explorer') first linhaDeComando   → 'C:\Windows\Explorer.EXE'
ImperiumProcessoVivo comPid: 1234     → o processo ou nil;  pid pai nome criadoEm mb privadoMb linhaTem: arvore noAr
ImperiumProcessoVivo agora            → ImperiumLista com todos (377 numa medida)
```

### Vigia, uma passada
```
ImperiumVigiaDeRam new alvos          → ImperiumLista de 8 itens: Squeak.exe pid 25432 (218 MB) | …     (o que o vigia pode cortar)
ImperiumVigiaDeRam new passo          → ImperiumLista de 0 itens                                       (nada a dizer)
ImperiumVigiaDeRam new alerta: 76 corte: 79; cpuMax: 80; soPids: {1234}; valendo; roda: 60
```
O corte pede duas leituras seguidas no mesmo objeto; a pausa por CPU, a média de 6 leituras no máximo ou acima dele por duas voltas (nunca antes da 5ª).
Quem chama `passo` com `valendo` termina com `solta`, que retoma o que ficou pausado (`roda:` já faz isso). O pid pausado fica em `suspensos_imperium.txt`,
na pasta do vigia, separado do arquivo do vigia residente: `ImperiumRam retoma` lê os dois. `desdeAgora` limita a processo nascido depois.
Processo de trabalho de agente = accoreconsole, ODA File Converter, pdftoppm e parentes, AutoCAD por automação, Edge sem janela, Python (menos
servidores `mcp_` e Playwright) e imagem do Cuis com prefixo de cópia de trabalho (`cad_`, `inc_`, `agente_`, `teste_`…).

### Janelas
```
ImperiumJanelaAberta confere: 'Planilha REV 03'   → 'EXCEL | na área atual: sim | minimizada: não | Planilha REV 03 …' ou 'NENHUMA janela visível com …'
ImperiumJanelaAberta contendo: 'program manager'  → ImperiumLista de 1 item: explorer | na área atual: sim | minimizada: não | Program Manager
```
Abrir e conferir de uma vez: `ImperiumJanela abre:` (família Caixa).

### Chrome dos agentes (pasta de dados própria, separada do Chrome de uso diário: `IMPERIUM_CHROME_DADOS` e `IMPERIUM_CHROME_PERFIL`)
```
ImperiumChromeDosAgentes aberto       → false
ImperiumChromeDosAgentes estado       → 'Chrome dos agentes fechado.'
ImperiumChromeDosAgentes new agentesRodando      → rodadas de agente (roda_*.ps1) ou claude --chrome no ar
ImperiumChromeDosAgentes new minimizado; valendo; abre
```

### Agendador (só leitura)
```
ImperiumAgendador confere             → OK: 13 tarefas de agente, nenhuma no fim de semana, nenhuma com janela
ImperiumAgendador quadro texto: 30    → tarefa, estado, gatilhos, próxima, última, problemas
ImperiumAgendador tarefa: 'Minha tarefa'
    → Minha tarefa (pronta, seg-sex 00:00 a cada 10 min, próxima 28/12/2026 00:00)
ImperiumAgendador tarefas             → todas, menos as da pasta \Microsoft;  agentes = as que citam o claude
ImperiumAgendador exporta: pasta      → XML de cada tarefa de agente (UTF-16)
ImperiumAgendador valida: umXml       → true ou o motivo, sem registrar nada
```

### Planos de mudança
```
ImperiumAgendador diasUteis           → ImperiumPlanoDeTarefas (gatilhos só de segunda a sexta): 0 mudanças, ensaio
ImperiumAgendador diasUteis texto     → uma linha por gatilho
ImperiumAgendador semJanela           → ação passa a conhost --headless
ImperiumAgendador pausar texto        → desabilita: Minha tarefa ⏎ … ⏎ volta marcada para 28/12/2026 00:05: Minha tarefa
plano gravaEm: pasta             → <tarefa>.antes.xml, <tarefa>.depois.xml e aplica.ps1, para conferir ou rodar à mão
plano valendo; aplicaCom: pasta  → altera o Agendador
```
`aplicaCom:` recusa se o XML não for aceito ou se a tarefa tiver mudado depois da leitura.
`pausar` e `reativar` valem para as tarefas de agente (as que citam o claude). **Cuidado com `reativar`**: religa todas as tarefas de agente
desligadas, inclusive as que devem ficar assim. Para religar só algumas: `reativar: #('Minha tarefa')`.

### Fila
```
(ImperiumFilaSequencial scripts: {'C:\exemplo\roda_x.ps1'}) roda      → ENSAIO, nada rodado (falta valendo): ⏎ 1) C:\exemplo\roda_x.ps1
(ImperiumFilaSequencial scripts: {…}) trava: 'C:\exemplo\rodando.lock'  → começa só quando a trava sair
(ImperiumFilaSequencial scripts: {…}) comando                    → a linha que roda a fila pelo fila_sequencial.ps1 (em IMPERIUM_SCRIPTS), sem janela
```
Rodada de agente dura minutos ou horas: usar `comando`. `roda` é para script curto (60 s cada; `limite:trava:` muda).

## Comportamento

1. Dias úteis: gatilho com `Enabled` falso, data final ou repetição própria continua com eles; semanal de duas em duas semanas guarda a data
   de início; gatilho só de sábado e domingo é mantido e apontado.
2. Pausa: a volta religa só o que estava ativo, por tarefa própria e sem janela.
3. Janela: o título é procurado sem diferença de acento. `ImperiumJanelaAberta` lê a área de trabalho visível, mesmo com o servidor rodando
   numa área invisível.
4. A primeira linha da fila é `trava livre`, e a espera da trava tem limite.
5. A linha de comando de processo protegido, que o WMI devolve vazia, aqui aparece.
6. `vigia`: em ensaio, cada linha de corte começa por `ENSAIO, nada encerrado:`, e cada linha de pausa, por `ENSAIO, nada pausado:`.
7. A CPU é medida em 0,5 s pelo tempo ocioso do Windows.

## Ilhas

- **PowerShell**: só na gravação do Agendador (`aplicaCom:` com `valendo`) e na execução dos scripts da fila.
  A leitura do Agendador é pelo `Schedule.Service` do Windows, dentro do próprio processo.
- **Windows por FFI**: `NtQuerySystemInformation` e `NtQueryInformationProcess` (lista de processos e linha de comando), `GlobalMemoryStatusEx`, `GetSystemTimes`,
  `NtSuspendProcess` e `NtResumeProcess`,
  user32 e `IVirtualDesktopManager`. As duas primeiras têm formato pouco documentado: se o Windows mudar, o teste acusa.

## O que ficou de fora

- Vigia residente de RAM: fica num processo à parte, pelo motivo do começo.
- Reiniciar o Chrome dos agentes (fecha janela na tela): fica de fora; `agentesRodando` responde se é hora.

## O que o teste não cobre

- Gravação de verdade no Agendador e abertura do Chrome de verdade.
- Tarefa em pasta que exige administrador: só aparece o que uma conta comum enxerga.

## Medidas (mediana de 5, servidor no ar)

Caracteres do comando / caracteres da resposta / segundos.

| Tarefa | Um `powershell` por comando | Imperium |
|---|---|---|
| uso de RAM | 114 / 66 / 1,081 | 13 / 67 / 0,011 |
| maiores consumidores de RAM | 112 / 462 / 1,334 | 21 / 289 / 0,017 |
| a janela abriu à vista? | 148 / 66 / 0,974 | 42 / 67 / 0,022 |
| tarefas fora de segunda a sexta (simulação) | 125 / 1.462 / 2,531 | 28 / 1.463 / 0,137 |
| RAM, Chrome dos agentes e janela, juntos | 397 / 138 / 3,047 | 113 / 146 / 0,027 |

Imperium = pedido HTTP ao servidor já aberto, o caminho do MCP.
