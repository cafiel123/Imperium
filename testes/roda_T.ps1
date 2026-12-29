# Roda os testes independentes do agente T de ponta a ponta. Sem acento de proposito (PowerShell 5.1 le .ps1 sem BOM como ANSI).
#   powershell -NoProfile -ExecutionPolicy Bypass -File "G:\Meu Drive\Imperium\testes\roda_T.ps1" [-Remontar]
# 1. monta a imagem agente_T (so se faltar, ou com -Remontar) e prepara o apoio (prepara_T.ps1).
# 2. para cada fase (1, 2, 3): abre um servidor de teste NOVO (imagem agente_T_srv, porta 47390, token proprio), roda a fase
#    na imagem agente_T e encerra o servidor pelo pid (so o que este script abriu).
# 3. placar.st grava a ultima linha 'OK n / FALHA m' em %LOCALAPPDATA%\imperium_trabalho\imperium_T\resultado_teste.txt.
# 4. apaga os arquivos de teste (pasta sis, ecoargs.exe, eco_T.bat, token, estado); ficam o resultado e os logs.
[CmdletBinding()]
param([switch]$Remontar, [string]$Base = '', [string]$Nome = 'agente_T', [int]$Porta = 47390)
# -Base  imagem de origem (ex.: Imperium): COPIA Base.image/.changes para <Nome>.* e testa a copia (nunca grava na origem).
# -Nome  imagem de teste (padrao agente_T); o servidor de teste usa <Nome>_srv e os testes isolados <Nome>_iso.
# -Porta porta do servidor de teste; a seguinte (Porta+1) serve aos testes de HTTP para porta fechada e tempo esgotado.
$raiz = Split-Path $PSScriptRoot -Parent
$aqui = Join-Path $raiz 'testes'
$t = Join-Path $env:LOCALAPPDATA 'imperium_trabalho\imperium_T'
$res = Join-Path $t 'resultado_teste.txt'
$tok = Join-Path $t 'token_T.txt'
$logs = Join-Path $t 'logs'
$est = Join-Path $t 'estado'
$roda = Join-Path $raiz 'montagem\roda_cuis.ps1'
$abre = Join-Path $raiz 'servidor\abre_imperium.ps1'
New-Item -ItemType Directory -Force $t, $logs, $est | Out-Null
$pastaImg = Join-Path $env:LOCALAPPDATA 'Programs\Cuis\CuisImage'
$img = Join-Path $pastaImg ($Nome + '.image')
if ($Base) {
    if ($Base -eq $Nome) { 'ERRO: -Base e -Nome iguais; a imagem de origem nunca e usada direto.'; exit 2 }
    Copy-Item (Join-Path $pastaImg ($Base + '.image')) $img -Force
    Copy-Item (Join-Path $pastaImg ($Base + '.changes')) (Join-Path $pastaImg ($Nome + '.changes')) -Force
    "copia de $Base para $Nome"
} elseif ($Remontar -or -not (Test-Path $img)) {
    & powershell -NoProfile -ExecutionPolicy Bypass -File $roda -Script (Join-Path $aqui 'monta_T.st') -Imagem $Nome -Recriar -Limite 300 (Join-Path $t 'monta_T.txt') | Select-Object -First 2
}
& powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $aqui 'prepara_T.ps1') -Nome $Nome
if (Test-Path $res) { Remove-Item $res -Force }
foreach ($fase in 1, 2, 3) {
    $ocioso = if ($fase -eq 1) { 1 } else { 5 }
    $saida = & powershell -NoProfile -ExecutionPolicy Bypass -File $abre -Imagem ($Nome + '_srv') -Porta $Porta -Ocioso $ocioso -Token $tok -PastaLog $logs -PastaEstado $est
    $srv = 0
    if ("$saida" -match 'pid (\d+)') { $srv = [int]$Matches[1] }
    "fase ${fase}: servidor de teste pid $srv"
    $linhas = & powershell -NoProfile -ExecutionPolicy Bypass -File $roda -Script (Join-Path $aqui 'teste_independente.st') -Imagem $Nome -Limite 1200 "$fase" "$srv" "$Porta" $tok $res ($Nome + '_iso')
    $codigo = $LASTEXITCODE
    $linhas | Select-Object -First 1
    if ($codigo -ne 0) { Add-Content -Path $res -Encoding UTF8 -Value "FALHA fase ${fase}: o roda_cuis.ps1 saiu com codigo $codigo (ver o log em cuis_logs\${Nome}__teste_independente.log)" }
    if ($srv -gt 0) {
        $p = Get-Process -Id $srv -ErrorAction SilentlyContinue
        if ($p -and $p.ProcessName -eq 'Squeak') { Stop-Process -Id $srv -Force; "servidor de teste $srv encerrado pelo pid" }
    }
}
& powershell -NoProfile -ExecutionPolicy Bypass -File $roda -Script (Join-Path $aqui 'placar.st') -Imagem $Nome -Limite 60 $res | Select-Object -First 1
foreach ($x in @('sis', 'ecoargs.exe', 'eco_T.bat', 'token_T.txt', 'estado', 'resultado_isolado.txt')) {
    $c = Join-Path $t $x
    if (Test-Path -LiteralPath $c) { Remove-Item -LiteralPath ('\\?\' + $c) -Recurse -Force -ErrorAction SilentlyContinue }
}
Get-Content $res -Encoding UTF8 -Tail 2
