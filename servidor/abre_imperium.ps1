# Abre uma imagem do Cuis sem janela com o servidor de avaliacao no ar (Imperium-Servidor.st).
#   abre_imperium.ps1 [-Imagem Imperium] [-Porta 47300] [-Ocioso 20] [-Espera 90] [-Recarregar] [-Token <arquivo>] [-PastaLog <pasta>]
# -Imagem     nome da imagem em CuisImage (sem extensao); se nao existir, nasce da imagem base limpa.
# -Porta      porta em 127.0.0.1.
# -Ocioso     minutos sem requisicao ate o servidor sair sozinho, SEM salvar (0 = nunca).
# -Recarregar carrega o Imperium-Servidor.st de novo mesmo que a classe ja esteja na imagem.
# -Token      arquivo do token (criado com gerador criptografico se nao existir). -PastaLog: logs do servidor.
# -PgEnv      arquivo de configuracao do banco para a ponte (IMPERIUM_PG_ENV; padrao %LOCALAPPDATA%\imperium_trabalho\pg_leitura.env).
# -RamMax     limite de memoria em % (CUIS_EVAL_RAM_MAX; padrao 72). So vale para ABRIR: com a imagem no ar, nao se consulta.
# -EsperaRam  segundos que se espera a memoria baixar antes de recusar (CUIS_EVAL_RAM_ESPERA; padrao 60).
#             Esta e a unica conferencia: imperium.sh, imperium.ps1 e o MCP passam por aqui. Com folga (7 pontos abaixo do limite: 65 %),
#             uma leitura basta e abre na hora. Senao, mediana de 5 leituras, uma por segundo (a memoria oscila), decidida
#             assim que 3 delas concordam. O MCP aguarda 180 s no total: nao passar de 60 aqui.
# Sem janela: o Squeak sobe numa area de trabalho invisivel (oculto.ps1).
# Nao abre duas vezes a mesma imagem: se ela ja esta aberta e responde, so devolve pid e porta.
# Grava o estado em %LOCALAPPDATA%\imperium_trabalho\cuis_servidores\<Imagem>.txt (pid, porta, inicio).
# Saida: uma linha "pid <n> porta <p> ..."; codigo 0 = no ar; 1 = falhou; 3 = memoria alta, nao abriu (linha "ERRO: RAM em ...");
#   4 = imagem aberta sem responder.
# Variaveis IMPERIUM_*: a que nao esta no processo e lida da variavel de usuario do Windows antes de abrir a imagem
#   (assim o servidor ve a configuracao gravada por setx sem reiniciar quem o chama). A do processo sempre vence.
# Sem acento neste arquivo de proposito (PowerShell 5.1 le .ps1 sem BOM como ANSI).
[CmdletBinding(PositionalBinding=$false)]
param(
    [string]$Imagem = 'Imperium',
    [int]$Porta = 47300,
    [int]$Ocioso = 20,
    [int]$Espera = 90,
    [switch]$Recarregar,
    [string]$Token = (Join-Path $env:LOCALAPPDATA 'imperium_trabalho\imperium_token.txt'),
    [string]$PastaLog = (Join-Path $env:LOCALAPPDATA 'imperium_trabalho\cuis_logs'),
    [string]$PastaEstado = (Join-Path $env:LOCALAPPDATA 'imperium_trabalho\cuis_servidores'),
    [int]$RamMax = $(if ($env:CUIS_EVAL_RAM_MAX) { [int]$env:CUIS_EVAL_RAM_MAX } else { 72 }),
    [int]$EsperaRam = $(if ($env:CUIS_EVAL_RAM_ESPERA) { [int]$env:CUIS_EVAL_RAM_ESPERA } else { 60 }),
    [string]$PgEnv = $(if ($env:IMPERIUM_PG_ENV) { $env:IMPERIUM_PG_ENV } else { Join-Path $env:LOCALAPPDATA 'imperium_trabalho\pg_leitura.env' })
)
$ErrorActionPreference = 'Stop'
foreach ($nome in @([Environment]::GetEnvironmentVariables('User').Keys)) {
    if ($nome -like 'IMPERIUM_*' -and -not [Environment]::GetEnvironmentVariable($nome, 'Process')) {
        [Environment]::SetEnvironmentVariable($nome, [Environment]::GetEnvironmentVariable($nome, 'User'), 'Process')
    }
}
if (-not $PSBoundParameters.ContainsKey('PgEnv') -and $env:IMPERIUM_PG_ENV) { $PgEnv = $env:IMPERIUM_PG_ENV }
$relogio = [Diagnostics.Stopwatch]::StartNew()
$base = Join-Path $env:LOCALAPPDATA 'Programs\Cuis'
$pastaImg = Join-Path $base 'CuisImage'
$vm = Join-Path $base 'CuisVM.app\Contents\Windows-x86_64\Squeak.exe'
$aqui = $PSScriptRoot
$involucro = Join-Path (Split-Path $aqui -Parent) 'montagem\executa_com_log.st'
$partida = Join-Path $aqui 'inicia_servidor.st'
$fonte = Join-Path $aqui 'Imperium-Servidor.st'
$pastaEstado = $PastaEstado
$pastaLog = $PastaLog
$arqToken = $Token
. (Join-Path (Split-Path $aqui -Parent) 'montagem\oculto.ps1')
New-Item -ItemType Directory -Force $pastaEstado, $pastaLog, (Split-Path $arqToken -Parent) | Out-Null
$arqEstado = Join-Path $pastaEstado ($Imagem + '.txt')
$arqImagem = Join-Path $pastaImg ($Imagem + '.image')

function Test-Ping([int]$p) {
    try {
        $r = [Net.WebRequest]::Create("http://127.0.0.1:$p/ping")
        $r.Timeout = 2000; $r.Proxy = $null
        $resp = $r.GetResponse()
        $txt = (New-Object IO.StreamReader($resp.GetResponseStream())).ReadToEnd()
        $resp.Close()
        return ($txt -eq 'ok')
    } catch { return $false }
}
# Porta em escuta? Pela tabela de TCP do sistema (instantaneo). Motivo: no Windows, conectar numa porta fechada
# de 127.0.0.1 pelo .NET so desiste depois de ~2 s; o /ping so e tentado quando ha alguem escutando.
function Test-Escuta([int]$p) {
    foreach ($e in [Net.NetworkInformation.IPGlobalProperties]::GetIPGlobalProperties().GetActiveTcpListeners()) { if ($e.Port -eq $p) { return $true } }
    return $false
}
function Test-Pronto([int]$p) { (Test-Escuta $p) -and (Test-Ping $p) }
function Read-Estado {
    if (-not (Test-Path $arqEstado)) { return $null }
    $h = @{}
    foreach ($l in Get-Content $arqEstado) { $i = $l.IndexOf('='); if ($i -gt 0) { $h[$l.Substring(0, $i)] = $l.Substring($i + 1) } }
    return $h
}
function Get-ProcessoVivo($estado) {
    if ($null -eq $estado -or -not $estado.pid) { return $null }
    $p = Get-Process -Id ([int]$estado.pid) -ErrorAction SilentlyContinue
    if ($null -eq $p) { return $null }
    if ($p.ProcessName -ne 'Squeak') { return $null }
    if ($estado.inicio -and ($p.StartTime.ToUniversalTime().Ticks -ne [long]$estado.inicio)) { return $null }
    return $p
}

# Memoria fisica em uso, em % (memoria fisica total menos a disponivel); $null = nao deu para ler, e ai a conferencia nao impede.
function Read-Ram {
    try {
        if (-not $script:medidor) { Add-Type -AssemblyName Microsoft.VisualBasic; $script:medidor = New-Object Microsoft.VisualBasic.Devices.ComputerInfo }
        return 100.0 * ($script:medidor.TotalPhysicalMemory - $script:medidor.AvailablePhysicalMemory) / $script:medidor.TotalPhysicalMemory
    } catch { return $null }
}
# Espera a memoria caber. Devolve $null se pode abrir, ou a mediana (%) se passou de -EsperaRam e continua alta.
# O prazo conta do inicio do script: quem ficou na trava atras de uma espera nao espera tudo de novo.
function Wait-Ram {
    $ult = New-Object 'System.Collections.Generic.List[double]'
    while ($true) {
        $v = Read-Ram
        if ($null -eq $v) { return $null }
        if ($ult.Count -eq 0 -and $v -lt ($RamMax - 7)) { return $null }   # folga: nao vale esperar mais leituras
        $ult.Add($v); if ($ult.Count -gt 5) { $ult.RemoveAt(0) }
        $altas = @($ult | Where-Object { $_ -gt $RamMax })
        if (($ult.Count - $altas.Count) -ge 3) { return $null }     # 3 de 5 dentro do limite = mediana dentro do limite
        if ($altas.Count -ge 3 -and $relogio.Elapsed.TotalSeconds -ge $EsperaRam) { return ($ult | Sort-Object)[[int][math]::Floor($ult.Count / 2)] }
        Start-Sleep -Milliseconds 1000
    }
}

# trava por imagem: duas chamadas ao mesmo tempo nao abrem duas imagens
$mutex = New-Object Threading.Mutex($false, ('Local\cuis_abre_' + $Imagem))
try { [void]$mutex.WaitOne(($Espera + $EsperaRam + 30) * 1000) } catch [Threading.AbandonedMutexException] { }
try {
    $estado = Read-Estado
    $vivo = Get-ProcessoVivo $estado
    if ($vivo) {
        $pp = [int]$estado.porta
        $t0 = Get-Date
        while (-not (Test-Pronto $pp) -and ((Get-Date) - $t0).TotalSeconds -lt $Espera -and -not $vivo.HasExited) { Start-Sleep -Milliseconds 250 }
        if (Test-Pronto $pp) {
            "pid $($vivo.Id) porta $pp (ja estava aberta)"
            if ($pp -ne $Porta) { "AVISO: a imagem $Imagem ja esta no ar na porta $pp (pedida $Porta)." }
            exit 0
        }
        "ERRO: a imagem $Imagem esta aberta (pid $($vivo.Id)) e nao responde na porta $pp. Feche com fecha_imperium.ps1 -Imagem $Imagem."
        exit 4
    }
    # imagem aberta por fora do estado gravado?
    $outros = Get-CimInstance Win32_Process -Filter "Name='Squeak.exe'" | Where-Object { $_.CommandLine -like ('*\' + $Imagem + '.image*') }
    if ($outros) {
        "ERRO: a imagem $Imagem ja esta aberta por outro processo (pid $(@($outros)[0].ProcessId)); nao abro de novo."
        exit 4
    }
    if (Test-Escuta $Porta) {
        $ocupada = Get-NetTCPConnection -LocalPort $Porta -State Listen -ErrorAction SilentlyContinue
        "ERRO: a porta $Porta esta ocupada (pid $(@($ocupada)[0].OwningProcess))."; exit 1
    }

    $ram = Wait-Ram
    if ($null -ne $ram) {
        "ERRO: RAM em $($ram.ToString('N1', [Globalization.CultureInfo]::GetCultureInfo('pt-BR'))) % (limite $RamMax %): a imagem $Imagem nao foi aberta depois de $EsperaRam s; feche programas (ou ajuste CUIS_EVAL_RAM_MAX) e tente de novo depois de outra espera"
        exit 3
    }

    if (-not (Test-Path $arqToken)) {
        $b = New-Object byte[] 24
        [Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($b)
        $tok = -join ($b | ForEach-Object { $_.ToString('x2') })
        [IO.File]::WriteAllText($arqToken, $tok, (New-Object Text.UTF8Encoding($false)))
        Remove-Variable tok
    }
    if (-not (Test-Path $arqImagem)) {
        Copy-Item (Join-Path $pastaImg 'Cuis7.8.image') $arqImagem
        Copy-Item (Join-Path $pastaImg 'Cuis7.8.changes') (Join-Path $pastaImg ($Imagem + '.changes'))
    }
    $log = Join-Path $pastaLog ('{0}__inicia_servidor.log' -f $Imagem)
    if (Test-Path $log) { Remove-Item $log -Force }
    $rec = if ($Recarregar) { '1' } else { '0' }
    $lista = @('-headless', ('"{0}"' -f $arqImagem), '-s', ('"{0}"' -f $involucro), ('"{0}"' -f $partida), ('"{0}"' -f $log),
        "$Porta", "$Ocioso", ('"{0}"' -f ($fonte -replace '\\', '/')), $rec)
    $lista += ('"{0}"' -f ($arqToken -replace '\\', '/'))
    $lista += ('"{0}"' -f ((Join-Path $pastaLog ('servidor_' + $Imagem + '.log')) -replace '\\', '/'))
    # banco: o Squeak herda a variavel e a ponte le o arquivo na hora de conectar (o caminho vai, a senha nao)
    if ($PgEnv -and (Test-Path $PgEnv)) { $env:IMPERIUM_PG_ENV = $PgEnv }
    $t0 = Get-Date
    $r = Start-Oculto -Programa $vm -Argumentos ($lista -join ' ') -Pasta $base
    $p = Get-Process -Id $r.Id
    while (-not $p.HasExited -and -not (Test-Pronto $Porta) -and ((Get-Date) - $t0).TotalSeconds -lt $Espera) { Start-Sleep -Milliseconds 50 }
    $seg = [math]::Round(((Get-Date) - $t0).TotalSeconds, 1)
    if ($p.HasExited -or -not (Test-Pronto $Porta)) {
        "ERRO: o servidor nao respondeu em $Espera s (saiu: $($p.HasExited))."
        if (Test-Path $log) { Get-Content $log -Encoding UTF8 -TotalCount 15 }
        if (-not $p.HasExited) { Stop-Process -Id $p.Id -Force }
        exit 1
    }
    @("pid=$($p.Id)", "porta=$Porta", "inicio=$($p.StartTime.ToUniversalTime().Ticks)", "imagem=$Imagem", "ocioso=$Ocioso") | Set-Content -Path $arqEstado -Encoding ASCII
    "pid $($p.Id) porta $Porta (subiu em $seg s)"
    exit 0
} finally {
    try { $mutex.ReleaseMutex() } catch { }
    $mutex.Dispose()
}
