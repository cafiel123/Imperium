# Bancada do agente B: forma anterior x Imperium (tarefas.txt), sem janela.
#   bancada.ps1 [-Montar] [-Repeticoes 5] [-Tarefas T01,T02] [-SemFechar]
# 1. -Montar (ou imagem agente_B sem o pacote): monta a agente_B pelo monta_imagem.ps1 com nucleo\otimiza\pacotes_B.txt.
# 2. Sobe o servidor agente_B na porta 47410 (token proprio em %LOCALAPPDATA%\imperium_trabalho\imperium_B\token.txt).
# 3. Copia a agente_B para agente_B_banc e roda o bancada.st nela (cliente; servidor de teste HTTP na 47411).
# 4. Fecha o servidor agente_B (pelo pid gravado), a nao ser com -SemFechar.
# Saidas: nucleo\otimiza\tabela_bancada.md e %LOCALAPPDATA%\imperium_trabalho\imperium_B\bancada_resultado.json / bancada_log.txt
# Sem acento neste arquivo de proposito (PowerShell 5.1 le .ps1 sem BOM como ANSI).
[CmdletBinding(PositionalBinding=$false)]
param(
    [switch]$Montar,
    [int]$Repeticoes = 5,
    [string]$Tarefas = '',
    [switch]$SemFechar,
    [string]$Imagem = 'agente_B',
    [string]$ArquivoTarefas = 'tarefas.txt',
    [string]$Sufixo = 'nenhum'
)
$ErrorActionPreference = 'Stop'
$raiz = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$interm = Join-Path $env:LOCALAPPDATA 'imperium_trabalho\imperium_B'
$token = Join-Path $interm 'token.txt'
$pastaImg = Join-Path $env:LOCALAPPDATA 'Programs\Cuis\CuisImage'
New-Item -ItemType Directory -Force $interm | Out-Null
$t0 = Get-Date

$conf = Join-Path $env:LOCALAPPDATA 'imperium_trabalho\cuis_logs\agente_B__conferencia.txt'
$temPacote = (Test-Path $conf) -and (Select-String -Path $conf -Pattern 'ImperiumLinhaDeBase' -Quiet)
if ($Imagem -eq 'agente_B' -and ($Montar -or -not $temPacote)) {
    & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $raiz 'servidor\fecha_imperium.ps1') -Imagem $Imagem 2>&1 | Out-Null
    $m = & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $raiz 'montagem\monta_imagem.ps1') -Imagem agente_B -Pacotes (Join-Path $PSScriptRoot 'pacotes_B.txt') 2>&1
    if ($LASTEXITCODE -ne 0) { 'ERRO na montagem da agente_B:'; $m | Select-Object -First 12; exit 1 }
    $m | Select-Object -First 2
}

$a = & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $raiz 'servidor\abre_imperium.ps1') -Imagem $Imagem -Porta 47410 -Ocioso 30 -Token $token 2>&1
if ($LASTEXITCODE -ne 0) { 'ERRO ao abrir o servidor agente_B:'; $a | Select-Object -First 5; exit 1 }

$ab = Get-CimInstance Win32_Process -Filter "Name='Squeak.exe'" | Where-Object { $_.CommandLine -like ('*\' + $Imagem + '_banc.image*') }
if ($ab) { "ERRO: agente_B_banc aberta (pid $(@($ab)[0].ProcessId))"; exit 4 }
Copy-Item (Join-Path $pastaImg ($Imagem + '.image')) (Join-Path $pastaImg ($Imagem + '_banc.image')) -Force
Copy-Item (Join-Path $pastaImg ($Imagem + '.changes')) (Join-Path $pastaImg ($Imagem + '_banc.changes')) -Force

$t = 'todas'; if ($Tarefas) { $t = $Tarefas }
$argsSt = @("$Repeticoes", $t, $ArquivoTarefas, $Sufixo, $Imagem)

$s = & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $raiz 'montagem\roda_cuis.ps1') -Script (Join-Path $PSScriptRoot 'bancada.st') -Imagem ($Imagem + '_banc') -Limite 3000 @argsSt 2>&1
$codigo = $LASTEXITCODE
$s | Select-Object -First 6

if (-not $SemFechar) {
    & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $raiz 'servidor\fecha_imperium.ps1') -Imagem $Imagem 2>&1 | Out-Null
}
$suf = ''; if ($Sufixo -ne 'nenhum') { $suf = $Sufixo }
$tab = Join-Path $PSScriptRoot ('tabela_bancada' + $suf + '.md')
if (Test-Path $tab) { Get-Content $tab -Encoding UTF8 | Select-String -Pattern '^Bateram' | ForEach-Object { $_.Line } }
"bancada: saida $codigo em $([math]::Round(((Get-Date) - $t0).TotalSeconds, 1)) s; log em $interm\bancada_log.txt"
exit $codigo
