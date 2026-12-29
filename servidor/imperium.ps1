# Avalia Smalltalk no Cuis sem janela (servidor Imperium-Servidor.st). Equivalente ao imperium.sh:
#   imperium.ps1 '<codigo>'   |   imperium.ps1 -f arquivo.st   |   ... | imperium.ps1 -
#   imperium.ps1 -Rota salvar | sair | ping     imperium.ps1 -Rota diga 'texto livre' (linguagem natural, se carregada)
# -Max N (caracteres; padrao 2000; 0 = sem corte)  -Pilha (erro com ate 5 quadros; sem ela, erro em uma linha)  -Bruto (asString)
# Saida: 0 = ok; 1 = a avaliacao deu erro; 2 = nao subiu o servidor; 3 = falha de rede.
# Variaveis de ambiente (ou parametros): CUIS_EVAL_PORT (-Porta, 47300), CUIS_EVAL_TIMEOUT (-Tempo, 120 s),
#   CUIS_EVAL_MAX (-Max, 2000; 0 = sem corte), CUIS_EVAL_IMAGE (-Imagem, Imperium), CUIS_EVAL_OCIOSO (-Ocioso, 20 min).
# Sob demanda: se o /ping nao responde, abre a imagem pelo abre_imperium.ps1 e espera o /ping antes de mandar.
# Antes de abrir (ou reabrir uma copia que caiu) o abre_imperium.ps1 olha a memoria: com a RAM acima de CUIS_EVAL_RAM_MAX
#   (-RamMax, 72 %) por CUIS_EVAL_RAM_ESPERA segundos (60), nao abre e responde em uma linha que e preciso
#   liberar memoria (saida 2). Com o servidor no ar, a memoria nao e consultada.
# Sem acento neste arquivo de proposito (PowerShell 5.1 le .ps1 sem BOM como ANSI).
[CmdletBinding(PositionalBinding=$false)]
param(
    [Parameter(Position = 0)][string]$Codigo,
    [Alias('f')][string]$Arquivo,
    [ValidateSet('eval', 'diga', 'salvar', 'sair', 'ping')][string]$Rota = 'eval',
    [int]$Porta = $(if ($env:CUIS_EVAL_PORT) { [int]$env:CUIS_EVAL_PORT } else { 47300 }),
    [int]$Tempo = $(if ($env:CUIS_EVAL_TIMEOUT) { [int]$env:CUIS_EVAL_TIMEOUT } else { 120 }),
    [int]$Max = $(if ($env:CUIS_EVAL_MAX) { [int]$env:CUIS_EVAL_MAX } else { -1 }),
    [string]$Imagem = $(if ($env:CUIS_EVAL_IMAGE) { $env:CUIS_EVAL_IMAGE } else { 'Imperium' }),
    [int]$Ocioso = $(if ($env:CUIS_EVAL_OCIOSO) { [int]$env:CUIS_EVAL_OCIOSO } else { 20 }),
    [int]$RamMax = $(if ($env:CUIS_EVAL_RAM_MAX) { [int]$env:CUIS_EVAL_RAM_MAX } else { 72 }),
    [switch]$Pilha,
    [switch]$Bruto,
    [string]$Token = $(if ($env:CUIS_EVAL_TOKEN_FILE) { $env:CUIS_EVAL_TOKEN_FILE } else { Join-Path $env:LOCALAPPDATA 'imperium_trabalho\imperium_token.txt' })
)
[Console]::OutputEncoding = New-Object Text.UTF8Encoding($false)
$url = "http://127.0.0.1:$Porta"
function Test-Ping {
    # sem ninguem escutando nao tenta conectar (no Windows o .NET leva ~2 s para desistir de porta fechada)
    $escuta = $false
    foreach ($e in [Net.NetworkInformation.IPGlobalProperties]::GetIPGlobalProperties().GetActiveTcpListeners()) { if ($e.Port -eq $Porta) { $escuta = $true } }
    if (-not $escuta) { return $false }
    try {
        $r = [Net.WebRequest]::Create("$url/ping"); $r.Timeout = 3000; $r.Proxy = $null
        $resp = $r.GetResponse(); $t = (New-Object IO.StreamReader($resp.GetResponseStream())).ReadToEnd(); $resp.Close()
        return ($t -eq 'ok')
    } catch { return $false }
}
if ($Rota -eq 'ping') { if (Test-Ping) { 'ok' } else { "sem resposta na porta $Porta" }; exit 0 }
if (-not (Test-Ping)) {
    if ($Rota -eq 'sair') { "servidor nao esta no ar na porta $Porta"; exit 0 }
    $env:CUIS_EVAL_RAM_MAX = "$RamMax"   # quem confere a memoria e o abre_imperium.ps1
    $saida = & powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot 'abre_imperium.ps1') -Imagem $Imagem -Porta $Porta -Ocioso $Ocioso -Token $Token 2>&1
    if ("$($saida -join ' ')" -like 'ERRO: RAM em *') { $saida; exit 2 }
    if (-not (Test-Ping)) { "ERRO: nao consegui subir o servidor ($Imagem, porta $Porta): $($saida -join ' ')"; exit 2 }
}
if ($Rota -eq 'eval' -or $Rota -eq 'diga') {
    if ($Arquivo) { $bytes = [IO.File]::ReadAllBytes((Resolve-Path $Arquivo).Path) }
    elseif ($Codigo -eq '-') { $bytes = [Text.Encoding]::UTF8.GetBytes([Console]::In.ReadToEnd()) }
    else { $bytes = [Text.Encoding]::UTF8.GetBytes($Codigo) }
} else { $bytes = New-Object byte[] 0 }
$req = [Net.HttpWebRequest]::Create("$url/$Rota")
$req.Method = 'POST'; $req.Proxy = $null; $req.Timeout = ($Tempo + 30) * 1000; $req.ReadWriteTimeout = ($Tempo + 30) * 1000
$req.ServicePoint.Expect100Continue = $false
$req.ContentType = 'text/plain; charset=utf-8'
$req.Headers.Add('X-Token', ([IO.File]::ReadAllText($Token)).Trim())
$req.Headers.Add('X-Timeout', "$Tempo")
if ($Max -ge 0) { $req.Headers.Add('X-Max', "$Max") }
if ($Pilha) { $req.Headers.Add('X-Pilha', '1') }
if ($Bruto) { $req.Headers.Add('X-Bruto', '1') }
$req.ContentLength = $bytes.Length
$s = $req.GetRequestStream(); $s.Write($bytes, 0, $bytes.Length); $s.Close()
try { $resp = $req.GetResponse() } catch [Net.WebException] { $resp = $_.Exception.Response; if (-not $resp) { "ERRO: $($_.Exception.Message)"; exit 3 } }
$leitor = New-Object IO.StreamReader($resp.GetResponseStream(), [Text.Encoding]::UTF8)
$texto = $leitor.ReadToEnd(); $status = [int]$resp.StatusCode; $resp.Close()
$texto
if ($status -eq 200) { exit 0 } else { exit 1 }
