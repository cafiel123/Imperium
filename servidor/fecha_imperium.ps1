# Fecha a imagem do Cuis aberta pelo abre_imperium.ps1, pelo pid gravado (nunca pelo nome do processo).
#   fecha_imperium.ps1 [-Imagem Imperium] [-Salvar] [-Token <arquivo>] [-PastaEstado <pasta>]
# -Salvar  pede POST /salvar (snapshot) antes de sair. Sem ele, sai SEM salvar (POST /sair).
# Se o servidor nao responde, encerra o processo pelo pid (so se o pid e a hora de inicio batem com o estado gravado).
# Sem acento neste arquivo de proposito (PowerShell 5.1 le .ps1 sem BOM como ANSI).
[CmdletBinding(PositionalBinding=$false)]
param(
    [string]$Imagem = 'Imperium',
    [switch]$Salvar,
    [string]$Token = (Join-Path $env:LOCALAPPDATA 'imperium_trabalho\imperium_token.txt'),
    [string]$PastaEstado = (Join-Path $env:LOCALAPPDATA 'imperium_trabalho\cuis_servidores'),
    [int]$Espera = 30
)
$arqEstado = Join-Path $PastaEstado ($Imagem + '.txt')
if (-not (Test-Path $arqEstado)) { "nada a fechar: sem estado gravado para $Imagem"; exit 0 }
$h = @{}
foreach ($l in Get-Content $arqEstado) { $i = $l.IndexOf('='); if ($i -gt 0) { $h[$l.Substring(0, $i)] = $l.Substring($i + 1) } }
$p = Get-Process -Id ([int]$h.pid) -ErrorAction SilentlyContinue
if ($p -and ($p.ProcessName -ne 'Squeak' -or ($h.inicio -and $p.StartTime.ToUniversalTime().Ticks -ne [long]$h.inicio))) { $p = $null }
if (-not $p) { Remove-Item $arqEstado -Force; "processo $($h.pid) ja nao existe; estado limpo"; exit 0 }

function Send-Rota([string]$rota, [int]$seg) {
    try {
        $r = [Net.WebRequest]::Create("http://127.0.0.1:$($h.porta)/$rota")
        $r.Method = 'POST'; $r.Timeout = $seg * 1000; $r.Proxy = $null; $r.ContentLength = 0
        $r.Headers.Add('X-Token', ([IO.File]::ReadAllText($Token)).Trim())
        $resp = $r.GetResponse()
        $txt = (New-Object IO.StreamReader($resp.GetResponseStream())).ReadToEnd(); $resp.Close(); return $txt
    } catch { return "ERRO: $($_.Exception.Message)" }
}
if ($Salvar) {
    $s = Send-Rota 'salvar' 200
    "salvar: $s"
    if ($s -notlike 'salvo*') { 'ERRO: nao salvou; a imagem continua aberta.'; exit 1 }
}
$null = Send-Rota 'sair' 10
if (-not $p.WaitForExit($Espera * 1000)) {
    Stop-Process -Id $p.Id -Force
    "pid $($p.Id) nao saiu em $Espera s; encerrado pelo pid"
} else { "pid $($p.Id) fechado" + $(if ($Salvar) { ' (salvo antes)' } else { ' (sem salvar)' }) }
Remove-Item $arqEstado -Force
exit 0
