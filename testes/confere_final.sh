#!/usr/bin/env bash
# Roda as baterias na IMAGEM FINAL (copia de Imperium.image, sem recriar) e grava o placar de cada uma.
# Uso: bash confere_final.sh <rotulo> <script relativo>[:limite] ...
# Resumo: %LOCALAPPDATA%\imperium_trabalho\imperium_conf\final_<rotulo>.txt
R="$(cd "$(dirname "$0")/.." && pwd -W)"
CI="$LOCALAPPDATA/Programs/Cuis/CuisImage"
OUT="$LOCALAPPDATA/imperium_trabalho/imperium_conf"
mkdir -p "$OUT"
ROT="$1"; shift
IMG="final_$ROT"
RES="$OUT/final_$ROT.txt"
: > "$RES"
for item in "$@"; do
  scr="${item%%:*}"; lim="500"
  [ "$item" != "$scr" ] && lim="${item##*:}"
  nome="$(echo "$scr" | tr '/\\' '__' | sed 's/\.st$//')"
  cp -f "$CI/Imperium.image" "$CI/$IMG.image"; cp -f "$CI/Imperium.changes" "$CI/$IMG.changes"
  touch "$OUT/marca_$ROT"; sleep 1
  t0=$(date +%s)
  powershell -NoProfile -ExecutionPolicy Bypass -File "$R/montagem/roda_cuis.ps1" -Script "$(cygpath -w "$R/$scr")" -Imagem "$IMG" -Limite "$lim" > "$OUT/final_${ROT}_$nome.log" 2>&1
  cod=$?
  echo "== $nome | saida $cod | $(( $(date +%s) - t0 )) s | $(grep -aiE '^saiu|FIM ' "$OUT/final_${ROT}_$nome.log" | tr '\r\n' '  ' | cut -c1-120)" >> "$RES"
  find "$LOCALAPPDATA/imperium_trabalho" -maxdepth 2 -type f \( -name '*.txt' -o -name '*.log' \) -newer "$OUT/marca_$ROT" 2>/dev/null | grep -v -E 'imperium_conf|cuis_logs' | while read -r f; do
    echo "   $(basename "$(dirname "$f")")/$(basename "$f"): $(grep -aiE 'falha|OK [0-9]|RESUMO|FIM' "$f" | tail -n 1 | tr -d '\r' | cut -c1-110)" >> "$RES"
  done
done
echo "FIM $ROT $(date +%H:%M)" >> "$RES"
