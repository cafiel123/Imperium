#!/bin/bash
# ABRE O CIVIL 3D (instancia propria, invisivel). So com o PC sem outro trabalho no ar: ver o aviso do LEIA-ME.
#   bash "/g/Meu Drive/Imperium/engenharia/cad/c3d/roda_civil3d.sh"            roda o teste_civil3d.st (~4 min)
#   bash "/g/Meu Drive/Imperium/engenharia/cad/c3d/roda_civil3d.sh" outro.st   roda outro .st no lugar
# Espera RAM < 56 % e CPU < 80 %, cria a copia cad_F, carrega com + c3d, roda e fecha.
# A RAM e o tempo sao olhados pelo vigia da ImperiumC3dSessao (encerra so o pid proprio acima de 79 %).
RAIZ="$(cd "$(dirname "$0")/../../.." && pwd)"; RAIZM="$(cygpath -m "$RAIZ")"; RAIZW="$(cygpath -w "$RAIZ")"
D="$RAIZ/engenharia/cad/c3d"; K="$LOCALAPPDATA/imperium_trabalho/imperium_cad/F"; L="$LOCALAPPDATA/imperium_trabalho/imperium_conf/com.lock"
S="$RAIZM/servidor"; I="$LOCALAPPDATA/Programs/Cuis/CuisImage"
A="${1:-$D/teste_civil3d.st}"
ps1() { powershell -NoProfile -ExecutionPolicy Bypass -File "$@" </dev/null; }
imperium() { CUIS_EVAL_PORT=47326 CUIS_EVAL_IMAGE=cad_F CUIS_EVAL_TOKEN_FILE="$K/token.txt" bash "$RAIZ/servidor/imperium.sh" "$@"; }
# RAM e CPU pelo servidor principal (ImperiumRam, familia ambiente)
ram() { bash "$S/imperium.sh" -bruto -max 0 -t "${2:-60}" "$1"; }
R="$(ram "ImperiumRam espera: 56 minutos: 45" 2730)"; case "$R" in LIVRE*) ;; *) echo "$R"; exit 1 ;; esac
[ -e "$L" ] && { echo "FILA DO COM OCUPADA: $(cat "$L")"; exit 1; }
tasklist | grep -qi acad.exe && { echo "HA acad.exe ABERTO: nada feito"; exit 1; }
cp "$I/Imperium.image" "$I/cad_F.image" && cp "$I/Imperium.changes" "$I/cad_F.changes" || exit 1
ps1 "$S/abre_imperium.ps1" -Imagem cad_F -Porta 47326 -Ocioso 10 -Token "$(cygpath -w "$K/token.txt")" -PastaEstado "$(cygpath -w "$K/estado")" || exit 1
imperium "Compiler evaluate: '${RAIZW}\engenharia\cad\com\carrega.st' asFileEntry fileContents"
imperium "Compiler evaluate: '${RAIZW}\engenharia\cad\c3d\carrega.st' asFileEntry fileContents"
ram "ImperiumRam status"
imperium -t 540 -max 0 -bruto -f "$(cygpath -w "$A")" | tee "$K/ultima_rodada.txt"
ram "ImperiumRam status"
ps1 "$S/fecha_imperium.ps1" -Imagem cad_F -Token "$(cygpath -w "$K/token.txt")" -PastaEstado "$(cygpath -w "$K/estado")"
tasklist | grep -i acad.exe; ls "$L" 2>/dev/null; true
