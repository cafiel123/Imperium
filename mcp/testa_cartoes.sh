#!/bin/bash
# Confere os cartoes das familias (mcp/cartoes) e roda as receitas: testa_cartoes.sh [planilha pdf ...]; sem nome = todos.
# Usa a imagem das variaveis do imperium.sh (CUIS_EVAL_PORT, CUIS_EVAL_IMAGE, CUIS_EVAL_TOKEN_FILE). Recusa a imagem oficial:
# o teste recarrega a ImperiumAjuda e ocupa o servidor por minutos.
AQUI="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
IMPERIUM="$AQUI/../servidor/imperium.sh"
if [ "${CUIS_EVAL_IMAGE:-Imperium}" = "Imperium" ] || [ "${CUIS_EVAL_PORT:-47300}" = "47300" ]; then
  echo "ERRO: defina CUIS_EVAL_IMAGE, CUIS_EVAL_PORT e CUIS_EVAL_TOKEN_FILE de uma copia da imagem"; exit 2
fi
LISTA=""
for n in "$@"; do
  LISTA="$LISTA '$n'"
  rm -rf "$LOCALAPPDATA/imperium_trabalho/imperium_cartoes/$n/saida"
done
[ $# -eq 0 ] && rm -rf "$LOCALAPPDATA/imperium_trabalho/imperium_cartoes/"*/saida
bash "$IMPERIUM" "Smalltalk at: #ImperiumCartoesDoTeste put: #($LISTA)" >/dev/null || exit 2
R="$(bash "$IMPERIUM" -bruto -max 0 -t 1500 -f "$AQUI/teste_cartoes.st")"
printf '%s\n' "$R"
case "$R" in *"/ FALHA 0 /"*) exit 0 ;; *) exit 1 ;; esac
