# Demonstracao da fala natural do Imperium, sem janela, numa copia propria da imagem final (final_n), porta 47360.
#   powershell -NoProfile -ExecutionPolicy Bypass -File "G:\Meu Drive\Imperium\nucleo\natural\demonstra.ps1"
# 1. Copia Imperium.image para final_n (sem Imperium.image, a base limpa) e abre o servidor sem janela (servidor\abre_imperium.ps1, oculto.ps1).
# 2. Manda demonstra.st pela rota /eval (carrega o pacote, prepara a pasta de amostra e uma memoria de frases vazia).
# 3. Para cada linha de demonstra_frases.txt: POST /diga com a frase (corpo UTF-8) e /eval 'ImperiumNatural ultimaFicha'.
# 4. Mede a memoria do processo (WorkingSet) antes e depois e fecha o servidor (fecha_imperium.ps1, sem salvar).
# Saida: na tela e em %LOCALAPPDATA%\imperium_trabalho\imperium_N\demonstracao_ultima.txt (UTF-8).
# Custo: 3 chamadas ao claude -p por execucao (frase nova, escrita, maliciosa); as outras saem da memoria.
# Sem acento neste arquivo de proposito (PowerShell 5.1 le .ps1 sem BOM como ANSI); as frases ficam em demonstra_frases.txt (UTF-8).
[CmdletBinding()]
param([string]$Imagem = 'final_n', [int]$Porta = 47360)
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = New-Object Text.UTF8Encoding($false)
$aqui = $PSScriptRoot
$raiz = Split-Path (Split-Path $aqui -Parent) -Parent
$imperium = Join-Path $raiz 'servidor\imperium.ps1'
$trab = Join-Path $env:LOCALAPPDATA 'imperium_trabalho\imperium_N'
New-Item -ItemType Directory -Force $trab | Out-Null
$saida = Join-Path $trab 'demonstracao_ultima.txt'
$linhas = New-Object System.Collections.Generic.List[string]
function Diz([string]$t) { $t; $linhas.Add($t) }

$env:CUIS_EVAL_PORT = "$Porta"; $env:CUIS_EVAL_IMAGE = $Imagem; $env:CUIS_EVAL_OCIOSO = '10'
$img = Join-Path $env:LOCALAPPDATA 'Programs\Cuis\CuisImage'
& (Join-Path $raiz 'servidor\fecha_imperium.ps1') -Imagem $Imagem | Out-Null
$fonteImg = if (Test-Path (Join-Path $img 'Imperium.image')) { 'Imperium' } else { 'Cuis7.8' }
Copy-Item (Join-Path $img ($fonteImg + '.image')) (Join-Path $img ($Imagem + '.image')) -Force
Copy-Item (Join-Path $img ($fonteImg + '.changes')) (Join-Path $img ($Imagem + '.changes')) -Force
$t = [Diagnostics.Stopwatch]::StartNew()
$abre = & powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $raiz 'servidor\abre_imperium.ps1') -Imagem $Imagem -Porta $Porta -Ocioso 10 2>&1
Diz ("servidor: " + ($abre -join ' ') + " (subiu em " + $t.ElapsedMilliseconds + " ms)")
$estado = Join-Path $env:LOCALAPPDATA ("imperium_trabalho\cuis_servidores\" + $Imagem + '.txt')
$procId = $null
if (Test-Path $estado) { foreach ($l in Get-Content $estado) { if ($l -match '^pid=(\d+)') { $procId = [int]$Matches[1] } } }
function Mem { if ($procId) { try { [math]::Round((Get-Process -Id $procId).WorkingSet64 / 1MB, 1) } catch { 'nao medido' } } else { 'nao medido' } }
Diz ("memoria do processo sem o pacote: " + (Mem) + " MB")
$t.Restart()
$prep = & $imperium -Rota eval -f (Join-Path $aqui 'demonstra.st') -Max 0 -Bruto
Diz ("preparo: " + ($prep -join ' ') + " (" + $t.ElapsedMilliseconds + " ms)")
Diz ("memoria do processo com o pacote: " + (Mem) + " MB")
$P = Join-Path $trab 'amostra'
$n = 0
foreach ($l in (Get-Content (Join-Path $aqui 'demonstra_frases.txt') -Encoding UTF8)) {
    if ($l.Trim() -eq '' -or $l.TrimStart().StartsWith('#')) { continue }
    $i = $l.IndexOf('|'); $rotulo = $l.Substring(0, $i).Trim(); $frase = $l.Substring($i + 1).Trim().Replace('{P}', $P)
    $n++
    Diz ''
    Diz ("=== " + $n + ". " + $rotulo)
    $t.Restart()
    $resp = & $imperium -Rota diga -Codigo $frase -Max 0
    $ms = $t.ElapsedMilliseconds
    $ficha = & $imperium -Rota eval -Codigo 'ImperiumNatural ultimaFicha' -Max 0 -Bruto
    foreach ($f in $ficha) { Diz $f }
    Diz ("resposta: " + ($resp -join ' / '))
    Diz ("tempo no cliente (HTTP ida e volta): " + $ms + " ms")
}
Diz ''
Diz ("memoria do processo no fim: " + (Mem) + " MB")
$fr = & $imperium -Rota eval -Codigo 'ImperiumNatural frases' -Max 0 -Bruto
Diz "frases aprendidas no fim:"
foreach ($f in $fr) { Diz ("  " + $f) }
& (Join-Path $raiz 'servidor\fecha_imperium.ps1') -Imagem $Imagem | Out-Null
Diz "servidor fechado (sem salvar a imagem)"
[IO.File]::WriteAllText($saida, ($linhas -join "`r`n"), (New-Object Text.UTF8Encoding($false)))
