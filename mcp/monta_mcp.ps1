# Monta a imagem do MCP imperium (servidor MCP em Smalltalk, por stdio) a partir de uma imagem pronta (padrao: Imperium).
#   monta_mcp.ps1 [-Origem Imperium] [-Destino ImperiumMcp]
# 1. copia <Origem>.image e .changes para <Destino>; 2. roda monta_mcp.st (sem avisos de .changes, tela que nao pinta, modo remoto) e grava;
# 3. (no monta_mcp.st) o .changes da imagem do MCP so e lido (Imperium-Mcp-Imagem.st): varias conversas abrem a imagem juntas. Motivo: o .changes
#    so aceita um escritor; com ele aberto por uma VM, a segunda VM da mesma imagem trava na partida.
#    So o servidor da porta 47300 (imagem Imperium) grava; o MCP so repassa.
# Recusa se a imagem de destino estiver aberta. Sem acento neste arquivo de proposito (PowerShell 5.1 le .ps1 sem BOM como ANSI).
[CmdletBinding(PositionalBinding=$false)]
param([string]$Origem = 'Imperium', [string]$Destino = 'ImperiumMcp')
$img = Join-Path $env:LOCALAPPDATA 'Programs\Cuis\CuisImage'
if ($Destino -eq 'Imperium' -or $Destino -eq 'Cuis7.8') { "ERRO: destino proibido: $Destino"; exit 2 }
$abertos = Get-CimInstance Win32_Process -Filter "Name='Squeak.exe'" | Where-Object { $_.CommandLine -like ('*\' + $Destino + '.image*') }
if ($abertos) { "ERRO: a imagem $Destino esta aberta (pid $(@($abertos)[0].ProcessId)); feche as conversas que usam o MCP e repita."; exit 4 }
if (-not (Test-Path (Join-Path $img ($Origem + '.image')))) { "ERRO: nao achei a imagem $Origem"; exit 3 }
$arqCh = Join-Path $img ($Destino + '.changes')
Copy-Item (Join-Path $img ($Origem + '.image')) (Join-Path $img ($Destino + '.image')) -Force
Copy-Item (Join-Path $img ($Origem + '.changes')) $arqCh -Force
$r = & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path (Split-Path $PSScriptRoot -Parent) 'montagem\roda_cuis.ps1') -Script (Join-Path $PSScriptRoot 'monta_mcp.st') -Imagem $Destino -Limite 120
$codigo = $LASTEXITCODE
$r | Select-Object -First 8
if ($codigo -ne 0) { "ERRO: monta_mcp.st saiu com $codigo"; exit 1 }
"pronto: $Destino.image (o .changes ao lado so e lido), da imagem $Origem"
exit 0
