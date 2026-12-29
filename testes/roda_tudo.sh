#!/bin/bash
# Roda TODAS as baterias de teste do Imperium, uma por uma, e grava o placar de cada uma.
#   bash roda_tudo.sh [filtro]      filtro = trecho do caminho (ex.: planilha); sem filtro = todas
# Cópia própria da imagem (base IMPERIUM_BASE, padrão Imperium; cópia IMPERIUM_TODOS_IMG, padrão ImperiumTodos; porta IMPERIUM_TODOS_PORTA, padrão 47335; token próprio): nunca a Imperium nem a ImperiumMcp.
# Teste cujo cabeçalho manda "roda_cuis.ps1 ... -Recriar" roda pelo roda_cuis numa imagem limpa recriada (${IMG}RC);
# os outros rodam na cópia no ar, pelo imperium.sh -f. Placar = última linha "OK n / FALHA m" da saída ou do resultado gravado.
# Ficam de fora (motivo na tabela): o que precisa do Revit ou do Civil 3D abertos, o que grava a própria imagem e os apoios. A bateria do agente T (roda_T.ps1), a do servidor e a dos cartões rodam no fim.
# COM: segura o com.lock a rodada inteira (um Excel, Word, AutoCAD ou Project por vez, instância própria).
# Saída: %LOCALAPPDATA%\imperium_trabalho\imperium_todos\placar.tsv e um log por teste em ...\logs.
R="$(cd "$(dirname "$0")/.." && pwd)"; RW="$(cygpath -w "$R")"
LA="$(cygpath -u "$LOCALAPPDATA")"; W="$LA/imperium_trabalho/imperium_todos"; mkdir -p "$W/logs" "$W/estado"
BASE="${IMPERIUM_BASE:-Imperium}"; IMG="${IMPERIUM_TODOS_IMG:-ImperiumTodos}"; PORTA="${IMPERIUM_TODOS_PORTA:-47335}"; TOK="$W/token.txt"
CI="$LA/Programs/Cuis/CuisImage"; CLI="$LA/Programs/Imperium/servidor/imperium.sh"
LOCK="$LA/imperium_trabalho/imperium_conf/com.lock"; FILTRO="$1"
PLACAR="$W/placar.tsv"; printf 'teste\tmodo\tresultado\tsegundos\n' > "$PLACAR"

if [ -f "$LOCK" ]; then echo "com.lock ocupado: $(cat "$LOCK")"; exit 3; fi
echo "roda_tudo $(date '+%d/%m/%Y %H:%M')" > "$LOCK"; trap 'grep -q roda_tudo "$LOCK" 2>/dev/null && rm -f "$LOCK"' EXIT

abre() {
  cp "$CI/$BASE.image" "$CI/$IMG.image"; cp "$CI/$BASE.changes" "$CI/$IMG.changes"
  powershell -NoProfile -ExecutionPolicy Bypass -File "$RW\\servidor\\abre_imperium.ps1" -Imagem $IMG -Porta $PORTA -Ocioso 60 \
    -Token "$(cygpath -w "$TOK")" -PastaEstado "$(cygpath -w "$W/estado")" | tail -1
}
fecha() { powershell -NoProfile -ExecutionPolicy Bypass -File "$RW\\servidor\\fecha_imperium.ps1" -Imagem $IMG -Token "$(cygpath -w "$TOK")" -PastaEstado "$(cygpath -w "$W/estado")" | tail -1; }
export CUIS_EVAL_PORT=$PORTA CUIS_EVAL_IMAGE=$IMG CUIS_EVAL_TOKEN_FILE="$TOK"
vivo() { bash "$CLI" -t 10 -ping >/dev/null 2>&1; }

placar_de() {  # $1 = log; $2 = marca de tempo
  local p; p=$(grep -aoE 'OK +[0-9]+ */ *FALHA +[0-9]+[^|]*' "$1" | tail -1)
  if [ -z "$p" ]; then
    local f; f=$(find "$LA/imperium_trabalho" -maxdepth 3 -type f \( -name '*.txt' -o -name '*.md' \) -newer "$2" 2>/dev/null | xargs -r grep -laE 'OK +[0-9]+ */ *FALHA +[0-9]+' 2>/dev/null | xargs -r ls -t 2>/dev/null | head -1)
    [ -n "$f" ] && p="$(grep -aoE 'OK +[0-9]+ */ *FALHA +[0-9]+[^|]*' "$f" | tail -1) (em $(basename "$f"))"
  fi
  [ -z "$p" ] && p="SEM PLACAR: $(tr -d '\r' < "$1" | grep -v '^\s*$' | tail -2 | tr '\n' ' ' | cut -c1-200)"
  echo "$p"
}

pula() {  # motivo para ficar de fora, ou vazio
  case "$1" in
    */teste_revit.st) echo "precisa do Revit aberto";;
    */c3d/teste_civil3d.st|*/c3d/teste.st) echo "precisa do Civil 3D aberto";;
    */c3d/teste_apoio.st) echo "apoio de outro teste";;
    */programas/teste_salvar.st|*/programas/teste_salvar_confere.st) echo "grava a própria imagem e pede reinício";;
    */mcp/teste_cartoes.st) echo "roda pelo testa_cartoes.sh, no fim";;
    *) echo "";;
  esac
}

abre
# ./privado = extensão local (lista extra do IMPERIUM_PACOTES_EXTRA): os testes dela rodam por conta própria
LISTA=$(cd "$R" && find . \( -path ./desenvolvimento -o -path '*SUPERADO*' -o -path '*historico*' -o -path ./testes -o -path ./privado \) -prune -o -name 'teste*.st' -print | sort)
for rel in $LISTA; do
  [ -n "$FILTRO" ] && [[ "$rel" != *"$FILTRO"* ]] && continue
  f="$R/${rel#./}"; fw="$(cygpath -w "$f")"; nome="${rel#./}"; log="$W/logs/$(echo "$nome" | tr '/' '_').log"
  motivo=$(pula "$rel"); if [ -n "$motivo" ]; then printf '%s\tpulado\t%s\t0\n' "$nome" "$motivo" >> "$PLACAR"; echo "PULA $nome ($motivo)"; continue; fi
  marca="$W/estado/marca"; touch "$marca"; sleep 1; t0=$(date +%s)
  if head -c 1500 "$f" | grep -q "roda_cuis.ps1.*-Recriar"; then
    modo=roda_cuis
    powershell -NoProfile -ExecutionPolicy Bypass -File "$RW\\montagem\\roda_cuis.ps1" -Script "$fw" -Imagem ${IMG}RC -Recriar -Limite 900 > "$log" 2>&1
  else
    modo=eval
    vivo || { echo "servidor caiu; reabrindo"; fecha >/dev/null; abre; }
    bash "$CLI" -bruto -max 0 -t 900 -f "$fw" > "$log" 2>&1
  fi
  s=$(( $(date +%s) - t0 )); p=$(placar_de "$log" "$marca")
  printf '%s\t%s\t%s\t%s\n' "$nome" "$modo" "$p" "$s" >> "$PLACAR"; echo "$nome [$modo, ${s}s]: $p"
done
fecha
[ -n "$FILTRO" ] && exit 0

# Baterias de fora do laço
rm -f "$LOCK"   # elas abrem as próprias imagens e não usam COM
t0=$(date +%s); TESTE_ORIGEM=$BASE TESTE_IMAGEM=${IMG}S TESTE_PORTA=47336 bash "$R/servidor/teste_servidor.sh" > "$W/logs/servidor.log" 2>&1
s=$(( $(date +%s) - t0 )); ok=$(grep -c '^ok' "$LA/imperium_trabalho/imperium_S/teste_servidor.txt" 2>/dev/null); fa=$(grep -c '^FALHOU' "$LA/imperium_trabalho/imperium_S/teste_servidor.txt" 2>/dev/null)
printf 'servidor/teste_servidor.sh\tsh\tOK %s / FALHA %s\t%s\n' "$ok" "$fa" "$s" >> "$PLACAR"; echo "servidor: OK $ok / FALHA $fa"
abre >/dev/null; t0=$(date +%s); bash "$R/mcp/testa_cartoes.sh" > "$W/logs/cartoes.log" 2>&1; s=$(( $(date +%s) - t0 ))
printf 'mcp/testa_cartoes.sh\tsh\t%s\t%s\n' "$(placar_de "$W/logs/cartoes.log" "$W/estado/marca")" "$s" >> "$PLACAR"; fecha >/dev/null
t0=$(date +%s); powershell -NoProfile -ExecutionPolicy Bypass -File "$RW\\testes\\roda_T.ps1" -Base $BASE -Nome ${IMG}T > "$W/logs/agente_T.log" 2>&1; s=$(( $(date +%s) - t0 ))
printf 'testes/roda_T.ps1\tps1\t%s\t%s\n' "$(tail -1 "$LA/imperium_trabalho/imperium_T/resultado_teste.txt" 2>/dev/null)" "$s" >> "$PLACAR"
for n in $IMG ${IMG}RC ${IMG}T ${IMG}T_srv ${IMG}T_iso ${IMG}S; do rm -f "$CI/$n.image" "$CI/$n.changes"; done
echo "FIM $(date '+%H:%M') — placar em $PLACAR"
