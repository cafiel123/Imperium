#!/usr/bin/env bash
# Reexecuta as baterias de uma entrega em imagem recriada e grava uma linha por bateria.
# Uso: bash confere_entregas.sh <rotulo> <imagem> <script relativo>[:limite] ...
# Resumo: %LOCALAPPDATA%\imperium_trabalho\imperium_conf\resumo_<rotulo>.txt (uma linha por bateria)
R="$(cd "$(dirname "$0")/.." && pwd -W)"
OUT="$LOCALAPPDATA/imperium_trabalho/imperium_conf"
mkdir -p "$OUT"
ROT="$1"; IMG="$2"; shift 2
: > "$OUT/resumo_$ROT.txt"
for item in "$@"; do
  scr="${item%%:*}"; lim=""
  [ "$item" != "$scr" ] && lim="${item##*:}"
  nome="$(basename "$scr" .st)"
  t0=$(date +%s)
  if [ -n "$lim" ]; then
    powershell -NoProfile -ExecutionPolicy Bypass -File "$R/montagem/roda_cuis.ps1" -Script "$(cygpath -w "$R/$scr")" -Imagem "$IMG" -Recriar -Limite "$lim" > "$OUT/${ROT}_$nome.log" 2>&1
  else
    powershell -NoProfile -ExecutionPolicy Bypass -File "$R/montagem/roda_cuis.ps1" -Script "$(cygpath -w "$R/$scr")" -Imagem "$IMG" -Recriar > "$OUT/${ROT}_$nome.log" 2>&1
  fi
  cod=$?
  echo "$nome | saida $cod | $(( $(date +%s) - t0 )) s | $(tail -n 3 "$OUT/${ROT}_$nome.log" | tr '\r\n' '  ' | cut -c1-240)" >> "$OUT/resumo_$ROT.txt"
done
echo "FIM $ROT $(date +%H:%M)" >> "$OUT/resumo_$ROT.txt"
