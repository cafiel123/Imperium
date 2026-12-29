# Copia servidor\ e montagem\ da casa (Drive) para o disco local, onde o cliente roda bem mais rapido, e confere o SHA-256.
#   copia_local.ps1 [-Destino <pasta>]        padrao: %LOCALAPPDATA%\Programs\Imperium
# A casa continua sendo a fonte. A copia local nunca se edita a mao: mudou algo em servidor\ ou montagem\, rode este script de novo
# (o monta_imagem.ps1 ja o chama no fim). As duas pastas vao juntas porque o abre_imperium.ps1 procura a montagem ao lado.
# Ficam de fora as subpastas (instalador, com o zip do Cuis, e SUPERADO): o cliente nao usa.
# O token nao e copiado: cliente e servidor seguem lendo %LOCALAPPDATA%\imperium_trabalho\imperium_token.txt.
# So grava o que mudou, por troca de nome (quem esta usando o arquivo antigo termina com ele).
# Saida: 0 = copia igual a casa; 1 = falhou (linha ERRO).
# Sem acento neste arquivo de proposito (PowerShell 5.1 le .ps1 sem BOM como ANSI).
[CmdletBinding(PositionalBinding=$false)]
param([string]$Destino = (Join-Path $env:LOCALAPPDATA 'Programs\Imperium'))
$ErrorActionPreference = 'Stop'
try {
    $casa = Split-Path $PSScriptRoot -Parent
    $Destino = [IO.Path]::GetFullPath($Destino).TrimEnd('\')
    if ([IO.Path]::GetFullPath($casa).TrimEnd('\') -eq $Destino) { 'ERRO: esta e a propria copia local; rode o copia_local.ps1 da casa, no Drive.'; exit 1 }
    $manifesto = Join-Path $Destino 'copia_sha256.txt'
    $linhas = @(); $novos = 0; $falhas = @()
    foreach ($sub in 'servidor', 'montagem') {
        $para = Join-Path $Destino $sub
        New-Item -ItemType Directory -Force $para | Out-Null
        foreach ($f in Get-ChildItem -LiteralPath (Join-Path $casa $sub) -File) {
            $alvo = Join-Path $para $f.Name
            $sha = (Get-FileHash -LiteralPath $f.FullName -Algorithm SHA256).Hash
            if (-not (Test-Path -LiteralPath $alvo) -or (Get-FileHash -LiteralPath $alvo -Algorithm SHA256).Hash -ne $sha) {
                $tmp = "$alvo.novo"
                Copy-Item -LiteralPath $f.FullName $tmp -Force
                Move-Item -LiteralPath $tmp $alvo -Force
                $novos++
            }
            if ((Get-FileHash -LiteralPath $alvo -Algorithm SHA256).Hash -ne $sha) { $falhas += "$sub\$($f.Name)" }
            $linhas += "$sha  $sub\$($f.Name)"
        }
    }
    if ($linhas.Count -eq 0) { "ERRO: nada para copiar em $casa (Drive fechado?)"; exit 1 }
    # o que saiu da casa sai da copia (so o que este script gravou antes, pela lista anterior)
    $fora = 0
    if (Test-Path -LiteralPath $manifesto) {
        $atuais = @($linhas | ForEach-Object { $_.Substring(66) })
        foreach ($l in Get-Content -LiteralPath $manifesto) {
            if ($l -match '^[0-9A-F]{64}  ((servidor|montagem)\\[^\\]+)$' -and $atuais -notcontains $Matches[1]) {
                $velho = Join-Path $Destino $Matches[1]
                if (Test-Path -LiteralPath $velho) { Remove-Item -LiteralPath $velho -Force; $fora++ }
            }
        }
    }
    Set-Content -LiteralPath $manifesto -Value $linhas -Encoding ASCII
    if ($falhas.Count) { "ERRO: SHA-256 diferente depois de copiar: $($falhas -join ', ')"; exit 1 }
    "copia local: $($linhas.Count) arquivos iguais a casa pelo SHA-256 ($novos gravados, $fora retirados) em $Destino"
    exit 0
} catch { "ERRO: a copia local nao foi concluida: $($_.Exception.Message)"; exit 1 }
