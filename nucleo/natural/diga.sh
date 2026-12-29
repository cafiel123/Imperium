#!/usr/bin/env bash
# Fala natural com o Imperium (rota /diga do servidor). Cliente fino sobre servidor/imperium.sh (sobe o servidor sozinho).
#   diga.sh 'quantos arquivos pdf há em C:\pasta'     texto livre (vai pelo corpo, em UTF-8, pelo stdin do curl)
#   echo 'texto' | diga.sh -                           texto pelo stdin
#   diga.sh -f arquivo.txt                             texto de um arquivo UTF-8
#   diga.sh confirma c1  |  diga.sh cancela c1         confirma ou cancela um pedido de escrita
# Variaveis: CUIS_EVAL_PORT (47300), CUIS_EVAL_IMAGE (Imperium), CUIS_EVAL_TIMEOUT, CUIS_EVAL_MAX (as do imperium.sh).
# Texto com acento nunca vai pela linha de comando do Smalltalk: o imperium.sh manda o corpo pelo stdin do curl.
AQUI="$(cd "$(dirname "$0")" && pwd)"
IMPERIUM="$AQUI/../../servidor/imperium.sh"
case "$1" in
  "") echo "uso: diga.sh 'texto livre' | - | -f arquivo.txt | confirma <id> | cancela <id>"; exit 1 ;;
  -)  TEXTO="$(cat)" ;;
  -f) [ -f "$2" ] || { echo "ERRO: arquivo nao existe: $2"; exit 1; }; TEXTO="$(cat "$2")" ;;
  *)  TEXTO="$*" ;;
esac
exec "$IMPERIUM" -diga "$TEXTO"
