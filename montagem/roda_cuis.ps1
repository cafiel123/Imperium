# Roda um script .st no Cuis sem janela nenhuma (area invisivel do Windows, oculto.ps1), pelo involucro executa_com_log.st (grava o erro e sempre sai).
#   roda_cuis.ps1 -Script <alvo.st> [-Imagem <nome>] [-Recriar] [-Limite <s>] [-Fica] [argumentos do alvo...]
# -Imagem  nome (sem pasta nem extensao) da imagem em CuisImage; padrao Imperium (a imagem final). Cada agente usa a sua.
# -Recriar copia a imagem base limpa (Cuis7.8) por cima da imagem escolhida antes de rodar (fora da raiz padrao, grava nela a ImperiumRaiz desta arvore).
#          Na imagem Imperium so com -Forcar (quem monta a Imperium e o monta_imagem.ps1).
# -Fica    nao espera o fim (script que deixa servidor no ar); devolve o pid.
# Sem acento neste arquivo de proposito (PowerShell 5.1 le .ps1 sem BOM como ANSI).
[CmdletBinding(PositionalBinding=$false)]
param(
    [Parameter(Mandatory)][string]$Script,
    [string]$Imagem = 'Imperium',
    [switch]$Forcar,
    [switch]$Recriar,
    [switch]$Fica,
    [int]$Limite = 500,
    [Parameter(ValueFromRemainingArguments)][string[]]$Parametros = @()
)
$base = Join-Path $env:LOCALAPPDATA 'Programs\Cuis'
$img = Join-Path $base 'CuisImage'
$vm = Join-Path $base 'CuisVM.app\Contents\Windows-x86_64\Squeak.exe'
$involucro = Join-Path $PSScriptRoot 'executa_com_log.st'
$pastaLog = Join-Path $env:LOCALAPPDATA 'imperium_trabalho\cuis_logs'
New-Item -ItemType Directory -Force $pastaLog | Out-Null
$log = Join-Path $pastaLog ('{0}__{1}.log' -f $Imagem, [IO.Path]::GetFileNameWithoutExtension($Script))
$arqImagem = Join-Path $img ($Imagem + '.image')
if ($Recriar -and $Imagem -eq 'Imperium' -and -not $Forcar) {
    'ERRO: -Recriar apagaria a imagem Imperium; use outra imagem (-Imagem agente_X) ou -Forcar.'; exit 2
}
if ($Recriar -or -not (Test-Path $arqImagem)) {
    Copy-Item (Join-Path $img 'Cuis7.8.image') $arqImagem -Force
    Copy-Item (Join-Path $img 'Cuis7.8.changes') (Join-Path $img ($Imagem + '.changes')) -Force
    # Imagem limpa de uma arvore fora da raiz padrao: grava nela a ImperiumRaiz desta arvore antes de rodar, porque os scripts
    # e carregadores leem (Smalltalk at: #ImperiumRaiz ifAbsent: [raiz padrao]) e, sem isto, carregariam os fontes da raiz padrao.
    $raiz = Split-Path $PSScriptRoot -Parent
    if ($raiz -ne 'G:\Meu Drive\Imperium') {
        . (Join-Path $PSScriptRoot 'oculto.ps1')
        $prep = Join-Path $pastaLog ($Imagem + '__raiz.st')
        [IO.File]::WriteAllText($prep, ("Smalltalk at: #ImperiumRaiz put: '" + $raiz.Replace("'", "''") + "'.`r`nSmalltalk snapshot: true andQuit: true embedded: false clearAllClassState: false`r`n"))
        $pr = Start-Oculto -Programa $vm -Argumentos ((@('-headless', ('"{0}"' -f $arqImagem), '-s', ('"{0}"' -f $involucro), ('"{0}"' -f $prep), ('"{0}"' -f ($log + '.raiz'))) -join ' ')) -Pasta $base
        if ($null -eq (Wait-Oculto $pr -Segundos 120)) { Stop-Process -Id $pr.Id -Force }
    }
}
if (Test-Path $log) { Remove-Item $log -Force }
$lista = @('-headless', ('"{0}"' -f $arqImagem), '-s', ('"{0}"' -f $involucro), ('"{0}"' -f (Resolve-Path $Script).Path), ('"{0}"' -f $log))
foreach ($a in $Parametros) { $lista += ('"{0}"' -f $a) }
. (Join-Path $PSScriptRoot 'oculto.ps1')
$t0 = Get-Date
$p = Start-Oculto -Programa $vm -Argumentos ($lista -join ' ') -Pasta $base
if ($Fica) { "pid $($p.Id)  log $log"; exit 0 }
$codigo = Wait-Oculto $p -Segundos $Limite
$seg = [int]((Get-Date) - $t0).TotalSeconds
if ($null -eq $codigo) {
    Stop-Process -Id $p.Id -Force
    "ESTOUROU o limite de $Limite s; processo $($p.Id) encerrado."
    $codigo = 99
}
"saiu: $codigo em $seg s  (imagem $Imagem)"
if (Test-Path $log) { Get-Content $log -Encoding UTF8 -TotalCount 60 } else { 'SEM LOG: o involucro nao chegou a rodar.' }
exit $codigo
