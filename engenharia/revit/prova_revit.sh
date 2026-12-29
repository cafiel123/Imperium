#!/bin/bash
# Etapa 2 da W07: prova no Revit. Abre a cópia inc_W07 da imagem e um Revit próprio na porta 47105, roda o teste_revit.st e fecha os dois.
# Uso: bash prova_revit.sh [ficar]      "ficar" = deixa o Revit e a imagem abertos para acertar e repetir (depois: bash prova_revit.sh fecha)
# Só começa com a RAM abaixo de 58 % e com a fila de programas pesados (com.lock) livre.
RAIZ="$(cd "$(dirname "$0")/../.." && pwd)"; RAIZM="$(cygpath -m "$RAIZ")"; RAIZW="$(cygpath -w "$RAIZ")"
AQUI="$RAIZ/engenharia/revit"; SERV="$RAIZM/servidor"
K="$LOCALAPPDATA/imperium_trabalho/imperium_inc/W07"; CI="$LOCALAPPDATA/Programs/Cuis/CuisImage"; TRAVA="$LOCALAPPDATA/imperium_trabalho/imperium_conf/com.lock"
export CUIS_EVAL_PORT=47357 CUIS_EVAL_IMAGE=inc_W07 CUIS_EVAL_OCIOSO=30 CUIS_EVAL_TOKEN_FILE="$K/token.txt"
imperium(){ bash "$RAIZ/servidor/imperium.sh" -bruto -max 0 "$@"; }
fecha(){
  local r; r="$(imperium -t 110 "ImperiumRevitVivo fechaRevit")"; echo "Revit: $r"
  powershell -NoProfile -ExecutionPolicy Bypass -File "$SERV/fecha_imperium.ps1" -Imagem inc_W07 -Token "$(cygpath -w "$K/token.txt")" -PastaEstado "$(cygpath -w "$K/estado")"
  grep -q '^W07 ' "$TRAVA" 2>/dev/null && rm "$TRAVA"
}
[ "$1" = fecha ] && { fecha; exit; }
# espera da RAM pelo servidor principal (ImperiumRam, familia ambiente), fora da copia inc_W07
R="$(env -u CUIS_EVAL_PORT -u CUIS_EVAL_IMAGE -u CUIS_EVAL_OCIOSO -u CUIS_EVAL_TOKEN_FILE bash "$RAIZ/servidor/imperium.sh" -bruto -max 0 -t 120 "ImperiumRam espera: 58")"
case "$R" in LIVRE*) ;; *) echo "$R"; exit 1 ;; esac
mkdir -p "$(dirname "$TRAVA")" "$K"
( set -o noclobber; echo "W07 $(date '+%Y-%m-%d %H:%M:%S')" > "$TRAVA" ) 2>/dev/null || { echo "com.lock ocupado: $(cat "$TRAVA")"; exit 1; }
if [ "$(curl -s -m 3 http://127.0.0.1:47357/ping)" != ok ]; then
  cp "$CI/Imperium.image" "$CI/inc_W07.image" && cp "$CI/Imperium.changes" "$CI/inc_W07.changes"
  powershell -NoProfile -ExecutionPolicy Bypass -File "$SERV/abre_imperium.ps1" -Imagem inc_W07 -Porta 47357 -Ocioso 30 -Token "$(cygpath -w "$K/token.txt")" -PastaEstado "$(cygpath -w "$K/estado")"
fi
imperium "ChangeSet fileIn: '${RAIZW}\engenharia\revit\carrega.st' asFileEntry. #carregado"
R="$(imperium -t 115 "ImperiumRevitVivo abreRevit: 47105")"; echo "$R"
case "$R" in abrindo*) ;; *) fecha; exit 1;; esac
for i in 1 2 3 4 5; do R="$(imperium -t 115 "ImperiumRevitVivo espera: 100")"; echo "$R"; case "$R" in "no ar"*) break;; esac; done
case "$R" in "no ar"*) imperium -t 900 -f "$AQUI/teste_revit.st";; *) echo "o Revit não respondeu em 8 min";; esac
[ "$1" = ficar ] || fecha
