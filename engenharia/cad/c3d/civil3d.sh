#!/bin/bash
# Civil 3D num comando so: espera a RAM, abre uma copia da imagem, roda o roteiro (que abre, desenha, plota e fecha o Civil 3D pela
# ImperiumC3dSessao), fecha a copia e mostra a resposta. So volta no fim ou no erro (saida 1). O servidor oficial (47300) nao fica preso.
#   bash "/g/Meu Drive/Imperium/engenharia/cad/c3d/civil3d.sh" roteiro.st [segundos]      (padrao 330 s, mais a espera da RAM)
# roteiro.st: uma expressao, por exemplo  ImperiumC3d abrindo: 'C:\x\base.dwg' salvando: 'C:\x\saida\plato.dwg' fazendo: [:s | ... ]
# C3D_IMAGEM = imagem de partida (padrao Imperium); C3D_MINUTOS = espera maxima da RAM (padrao 30).
RAIZ="$(cd "$(dirname "$0")/../../.." && pwd)"; RAIZM="$(cygpath -m "$RAIZ")"; RAIZW="$(cygpath -w "$RAIZ")"
{
[ -f "$1" ] || { echo "ERRO: roteiro nao encontrado: $1"; exit 1; }
A="$(cygpath -w "$(realpath "$1")")"; T="${2:-330}"; N=cad_civil3d
S="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../servidor" && pwd)"; L="$LOCALAPPDATA/Programs/Imperium/servidor"; [ -f "$L/imperium.sh" ] && S="$L"
K="$LOCALAPPDATA/imperium_trabalho/imperium_cad/c3d/imagem"; I="$LOCALAPPDATA/Programs/Cuis/CuisImage"; mkdir -p "$K/estado"
ps1() { powershell -NoProfile -ExecutionPolicy Bypass -File "$@" </dev/null; }
imperium() { CUIS_EVAL_PORT=47327 CUIS_EVAL_IMAGE=$N CUIS_EVAL_TOKEN_FILE="$K/token.txt" bash "$S/imperium.sh" "$@"; }
fecha() { ps1 "$(cygpath -w "$S/fecha_imperium.ps1")" -Imagem $N -Token "$(cygpath -w "$K/token.txt")" -PastaEstado "$(cygpath -w "$K/estado")" >/dev/null; rm -f "$I/$N.image" "$I/$N.changes"; }
[ -e "$I/$N.image" ] && { imperium -ping >/dev/null && { echo "ERRO: ja ha um roteiro do Civil 3D em andamento"; exit 1; }; }
# espera da RAM pelo servidor principal (ImperiumRam, familia ambiente)
M="${C3D_MINUTOS:-30}"; R="$(bash "$S/imperium.sh" -bruto -max 0 -t $((M * 60 + 30)) "ImperiumRam espera: 56 minutos: $M")"
case "$R" in LIVRE*) ;; *) echo "ERRO: RAM alta; Civil 3D nao aberto ($R)"; exit 1 ;; esac
E=$SECONDS
cp "$I/${C3D_IMAGEM:-Imperium}.image" "$I/$N.image" && cp "$I/${C3D_IMAGEM:-Imperium}.changes" "$I/$N.changes" || exit 1
trap fecha EXIT
R="$(ps1 "$(cygpath -w "$S/abre_imperium.ps1")" -Imagem $N -Porta 47327 -Ocioso 10 -Token "$(cygpath -w "$K/token.txt")" -PastaEstado "$(cygpath -w "$K/estado")")" || { echo "ERRO: a copia da imagem nao abriu: $R"; exit 1; }
# imagem montada antes de 28/12/2026: carrega o modulo
imperium "((Smalltalk includesKey: #ImperiumC3dSessao) and: [(Smalltalk at: #ImperiumC3dSessao) includesSelector: #estilo:]) ifFalse: [Compiler evaluate: 'G:\\Meu Drive\\Imperium\\engenharia\\cad\\c3d\\carrega.st' asFileEntry fileContents]. #pronto" >/dev/null || { echo "ERRO: nao carreguei o modulo c3d"; exit 1; }
R="$(imperium -bruto -max 0 -t "$T" -f "$A")"; C=$?
printf '%s\n' "$R"; echo "comando inteiro: $((SECONDS-E)) s, depois de $E s de espera da RAM"
case "$R" in ERRO*) C=1 ;; esac
exit $C
}
