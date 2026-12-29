# Monta a imagem Imperium a partir da imagem base limpa (Cuis7.8.image), sem janela.
#   monta_imagem.ps1 [-Imagem Imperium] [-Pacotes <arquivo>] [-LimiteCarregador 300] [-Limite 1500] [-LimiteConferencia 900]
# Carrega FFI, Network-Kernel, a ponte de processos, a ponte do banco, o servidor e os carregadores extras
# listados em pacotes.txt (um caminho de carrega.st por linha, relativo a raiz do Imperium; # = comentario).
# Carregador que falha, estoura o tempo ou nao existe vai para o relato e a montagem segue.
# Monta numa imagem de trabalho (<Imagem>_montando); so no fim, se salvou, troca pela imagem final.
# A imagem anterior fica como <Imagem>_anterior.image (uma so, a mais recente).
# Recusa montar se a imagem estiver aberta (feche antes com servidor\fecha_imperium.ps1).
# No fim, com a Imperium montada, refaz a copia local do cliente (copia_local.ps1: servidor\ e montagem\ em
# %LOCALAPPDATA%\Programs\Imperium). Se so a copia falhar, a montagem vale (saida 0) e a linha ERRO da copia aparece.
# Relato: %LOCALAPPDATA%\imperium_trabalho\cuis_logs\<Imagem>__montagem.txt
# Saida: 0 = montada; 1 = falhou (a imagem final nao foi tocada); 4 = imagem aberta;
#        5 = conflito entre pacotes (mesma classe ou metodo em dois arquivos; a imagem final nao foi tocada);
#        6 = conferencia classe por classe nao rodou, parou no meio ou acusou falta (a imagem final nao foi tocada).
# Sem acento neste arquivo de proposito (PowerShell 5.1 le .ps1 sem BOM como ANSI).
[CmdletBinding(PositionalBinding=$false)]
param(
    [string]$Imagem = 'Imperium',
    [string]$Pacotes = '',
    [int]$LimiteCarregador = 300,
    [int]$Limite = 1500,
    [int]$LimiteConferencia = 900
)
$ErrorActionPreference = 'Stop'
if (-not $Pacotes) { $Pacotes = Join-Path $PSScriptRoot 'pacotes.txt' }
$pastaImg = Join-Path $env:LOCALAPPDATA 'Programs\Cuis\CuisImage'
$pastaLog = Join-Path $env:LOCALAPPDATA 'imperium_trabalho\cuis_logs'
New-Item -ItemType Directory -Force $pastaLog | Out-Null
$relato = Join-Path $pastaLog ($Imagem + '__montagem.txt')
$trab = $Imagem + '_montando'
$abertas = Get-CimInstance Win32_Process -Filter "Name='Squeak.exe'" | Where-Object { $_.CommandLine -like ('*\' + $Imagem + '.image*') -or $_.CommandLine -like ('*\' + $trab + '.image*') }
if ($abertas) { "ERRO: a imagem $Imagem esta aberta (pid $(@($abertas)[0].ProcessId)); feche antes (servidor\fecha_imperium.ps1)."; exit 4 }

$t0 = Get-Date
$saida = & powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot 'roda_cuis.ps1') -Script (Join-Path $PSScriptRoot 'monta_imagem.st') -Imagem $trab -Recriar -Limite $Limite (Split-Path $PSScriptRoot -Parent) $relato $Pacotes "$LimiteCarregador" 2>&1
$codigo = $LASTEXITCODE
$seg = [math]::Round(((Get-Date) - $t0).TotalSeconds, 1)
$img = Join-Path $pastaImg ($trab + '.image')
$salvou = (Test-Path $relato) -and (Select-String -Path $relato -Pattern '^SALVANDO' -Quiet) -and ((Get-Item $img).LastWriteTime -gt $t0)
if ($codigo -ne 0 -or -not $salvou) {
    "ERRO: a montagem falhou (saida $codigo, $seg s); a imagem $Imagem nao foi tocada."
    $saida | Select-Object -First 25
    if (Test-Path $relato) { Get-Content $relato -Encoding UTF8 | Select-Object -First 40 }
    exit 1
}
# conferencia classe por classe (classes e metodos dos fontes x imagem), sem salvar a imagem de trabalho
$confTxt = Join-Path $pastaLog ($Imagem + '__conferencia.txt')
if (Test-Path $confTxt) { Remove-Item $confTxt -Force }
$null = & powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot 'roda_cuis.ps1') -Script (Join-Path $PSScriptRoot 'confere_imagem.st') -Imagem $trab -Limite $LimiteConferencia (Split-Path $PSScriptRoot -Parent) $Pacotes $confTxt 2>&1
# conflito entre pacotes (mesma classe ou mesmo metodo em dois arquivos) = falha: a imagem final nao e trocada
$conflitos = @()
if (Test-Path $confTxt) { $conflitos += @(Get-Content $confTxt -Encoding UTF8 | Where-Object { $_ -like 'CONFLITO*' }) }
$conflitos += @(Get-Content $relato -Encoding UTF8 | Where-Object { $_ -like '*CONFLITO:*' })
if ($conflitos.Count -gt 0) {
    "ERRO: $($conflitos.Count) conflito(s) entre pacotes; a imagem $Imagem nao foi trocada (a montada ficou em $trab.image)."
    $conflitos | Select-Object -First 20 | ForEach-Object { $_.Substring(0, [Math]::Min(220, $_.Length)) }
    exit 5
}
# conferencia que nao chegou ao fim ou que acusou falta tambem segura a troca (27/12/2026)
$conf = @(); if (Test-Path $confTxt) { $conf = @(Get-Content $confTxt -Encoding UTF8) }
$fim = @($conf | Where-Object { $_ -like 'FIM:*' })
$faltas = @($conf | Where-Object { $_ -like 'FALTA*' })
if ($fim.Count -eq 0) {
    "ERRO: a conferencia classe por classe nao rodou ou parou no meio; a imagem $Imagem nao foi trocada (a montada ficou em $trab.image). Veja $pastaLog\$($trab)__confere_imagem.log"
    exit 6
}
if ($faltas.Count -gt 0) {
    "ERRO: $($faltas.Count) falta(s) na conferencia; a imagem $Imagem nao foi trocada (a montada ficou em $trab.image). Lista: $confTxt"
    $faltas | Select-Object -First 20 | ForEach-Object { $_.Substring(0, [Math]::Min(220, $_.Length)) }
    Get-Content $relato -Encoding UTF8 | Where-Object { $_ -match '^(FALHOU|AUSENTE)' } | ForEach-Object { $_.Substring(0, [Math]::Min(220, $_.Length)) }
    exit 6
}
foreach ($ext in 'image', 'changes') {
    $final = Join-Path $pastaImg "$Imagem.$ext"
    $ant = Join-Path $pastaImg ($Imagem + '_anterior.' + $ext)
    if (Test-Path $final) { Move-Item $final $ant -Force }
    Move-Item (Join-Path $pastaImg "$trab.$ext") $final
}
$mb = [math]::Round((Get-Item (Join-Path $pastaImg "$Imagem.image")).Length / 1MB, 1)
"montada: $Imagem.image ($mb MB) em $seg s; relato $relato"
Get-Content $relato -Encoding UTF8 | Where-Object { $_ -match '^(FALHOU|AUSENTE|carregadores|classes)' }
"conferencia classe por classe: $(@($conf | Where-Object { $_ -like 'ok *' }).Count) ok; $($fim[0]) ($confTxt)"
if ($Imagem -eq 'Imperium') { & powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot 'copia_local.ps1') }
exit 0
