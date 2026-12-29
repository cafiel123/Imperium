# Fala natural com o Imperium (rota /diga do servidor). Cliente fino sobre servidor\imperium.ps1 (sobe o servidor sozinho).
#   diga.ps1 'quantos arquivos pdf ha em C:\pasta'      texto livre (vai pelo corpo da requisicao, em UTF-8)
#   'texto' | diga.ps1 -                                texto pelo stdin
#   diga.ps1 -f arquivo.txt                             texto de um arquivo UTF-8 (melhor caminho para acento vindo do bash)
#   diga.ps1 confirma c1   |   diga.ps1 cancela c1      confirma ou cancela um pedido de escrita
# -Porta (CUIS_EVAL_PORT, 47300)  -Imagem (CUIS_EVAL_IMAGE, Imperium)  -Max (caracteres; padrao do servidor)
# Texto com acento nunca vai pela linha de comando do Smalltalk: vai no corpo do POST /diga.
# Chamado de outro PowerShell (& .\diga.ps1 'texto'), o acento chega certo; vindo do bash pela linha de comando, use -f ou o stdin.
# Sem acento neste arquivo de proposito (PowerShell 5.1 le .ps1 sem BOM como ANSI).
[CmdletBinding(PositionalBinding=$false)]
param(
    [Parameter(Position = 0, ValueFromRemainingArguments)][string[]]$Texto,
    [Alias('f')][string]$Arquivo,
    [int]$Porta = $(if ($env:CUIS_EVAL_PORT) { [int]$env:CUIS_EVAL_PORT } else { 47300 }),
    [string]$Imagem = $(if ($env:CUIS_EVAL_IMAGE) { $env:CUIS_EVAL_IMAGE } else { 'Imperium' }),
    [int]$Max = -1
)
[Console]::OutputEncoding = New-Object Text.UTF8Encoding($false)
$imperium = Join-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) 'servidor\imperium.ps1'
if ($Arquivo) { $t = [IO.File]::ReadAllText((Resolve-Path $Arquivo).Path, [Text.Encoding]::UTF8) }
elseif ($Texto -and $Texto.Count -eq 1 -and $Texto[0] -eq '-') { $t = [Console]::In.ReadToEnd() }
elseif ($Texto) { $t = $Texto -join ' ' }
else { "uso: diga.ps1 'texto livre' | - | -f arquivo.txt | confirma <id> | cancela <id>"; exit 1 }
& $imperium -Rota diga -Codigo $t -Porta $Porta -Imagem $Imagem -Max $Max
exit $LASTEXITCODE
