#!/bin/bash
# Cliente enxuto do Imperium (servidor Imperium-Servidor.st, Cuis sem janela). Feito para a IA: resposta curta.
#   imperium.sh 'codigo'            avalia Smalltalk e imprime o printString do resultado
#   imperium.sh -f arquivo.st       manda o arquivo (doit ou chunks de .st, detectado pelo servidor)
#   echo 'codigo' | imperium.sh -   le o codigo do stdin
#   imperium.sh -diga 'texto livre'  linguagem natural (rota /diga, ImperiumNatural), se o pacote estiver na imagem
#   imperium.sh -ping | -salvar | -sair
# Opcoes (antes do codigo): -max N (caracteres da resposta; padrao 2000; 0 = sem corte)
#   -pilha (erro com ate 5 quadros da pilha; sem ela, erro em uma linha)   -bruto (asString em vez de printString)
#   -t N (limite da avaliacao em s; padrao 120)
# Variaveis: CUIS_EVAL_PORT (47300), CUIS_EVAL_TIMEOUT, CUIS_EVAL_MAX, CUIS_EVAL_IMAGE (Imperium),
#   CUIS_EVAL_OCIOSO (20 min ate sair sozinho; vale quando este script abre o servidor), CUIS_EVAL_TOKEN_FILE.
# Sob demanda: sem servidor na porta, abre a imagem pelo abre_imperium.ps1 e so entao manda o pedido.
# Antes de abrir (ou reabrir uma copia que caiu) o abre_imperium.ps1 olha a memoria: com a RAM acima de CUIS_EVAL_RAM_MAX (72 %)
#   por CUIS_EVAL_RAM_ESPERA segundos (60), nao abre e responde em uma linha que e preciso liberar memoria.
#   Com o servidor no ar, a memoria nao e consultada.
# Saida: 0 = ok; 1 = a avaliacao deu erro (a linha comeca com ERRO); 2 = nao subiu o servidor (ou RAM alta); 3 = falha de rede.
# O token vai ao curl por arquivo de cabecalho (-H @arquivo), nunca pela linha de comando.
# As chaves fazem o bash ler o arquivo inteiro antes de comecar: trocar o arquivo no meio de uma chamada nao a estraga.
{
PORTA="${CUIS_EVAL_PORT:-47300}"
TEMPO="${CUIS_EVAL_TIMEOUT:-120}"
MAX="${CUIS_EVAL_MAX:-}"
IMAGEM="${CUIS_EVAL_IMAGE:-Imperium}"
OCIOSO="${CUIS_EVAL_OCIOSO:-20}"
URL="http://127.0.0.1:$PORTA"
TOKENF="${CUIS_EVAL_TOKEN_FILE:-$LOCALAPPDATA/imperium_trabalho/imperium_token.txt}"
PILHA=0; BRUTO=0

while [ $# -gt 0 ]; do
  case "$1" in
    -max)   MAX="$2"; shift 2 ;;
    -t)     TEMPO="$2"; shift 2 ;;
    -pilha) PILHA=1; shift ;;
    -bruto) BRUTO=1; shift ;;
    *) break ;;
  esac
done

abre() {
  local abre_ps saida aqui
  aqui="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"   # so aqui: achar a pasta custa processos, e com o servidor no ar nao precisa
  abre_ps="$(cygpath -w "$aqui/abre_imperium.ps1" 2>/dev/null || echo "$aqui/abre_imperium.ps1")"
  saida="$(powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$abre_ps" -Imagem "$IMAGEM" -Porta "$PORTA" -Ocioso "$OCIOSO" -Token "$(cygpath -w "$TOKENF")" 2>&1 | tr -d '\r' | tr '\n' ' ')"
  case "$saida" in "ERRO: RAM em "*) echo "${saida%% }"; exit 2 ;; esac   # recusa por memoria: a linha ja vem pronta
  if [ "$(curl -s -m 3 "$URL/ping")" != "ok" ]; then
    echo "ERRO: nao consegui subir o servidor ($IMAGEM, porta $PORTA): ${saida:0:400}"; exit 2
  fi
}

case "$1" in
  -ping)   R="$(curl -s -m 3 "$URL/ping")"; [ "$R" = "ok" ] && { echo ok; exit 0; }; echo "sem resposta na porta $PORTA"; exit 3 ;;
  -salvar) ROTA=salvar; SRC="" ;;
  -sair)   ROTA=sair;   SRC="" ;;
  -f)      ROTA=eval;   [ -f "$2" ] || { echo "ERRO: arquivo nao existe: $2"; exit 1; }; SRC="@$2" ;;
  -)       ROTA=eval;   SRC="@-"; ENTRADA="$(cat)" ;;
  -diga)   ROTA=diga;   SRC="@-"; ENTRADA="$2" ;;
  "")      echo "uso: imperium.sh [-max N] [-pilha] [-bruto] [-t N] 'codigo' | -f arquivo.st | - | -diga 'texto' | -ping | -salvar | -sair"; exit 1 ;;
  *)       ROTA=eval;   SRC="@-"; ENTRADA="$1" ;;
esac

HDR="${TOKENF%.*}.hdr"
cabecalho() {
  # arquivo local com a linha X-Token (refeito quando o token muda); printf e $(<) sao do proprio bash
  if [ ! -f "$HDR" ] || [ "$TOKENF" -nt "$HDR" ]; then
    (umask 077; printf 'X-Token: %s\r\n' "$(<"$TOKENF")" > "$HDR")
  fi
}
EXTRA=(-H "X-Timeout: $TEMPO")
[ -n "$MAX" ] && EXTRA+=(-H "X-Max: $MAX")
[ "$PILHA" = 1 ] && EXTRA+=(-H "X-Pilha: 1")
[ "$BRUTO" = 1 ] && EXTRA+=(-H "X-Bruto: 1")

envia() {
  # o codigo vai pelo stdin: o curl do Windows recodifica argumentos (acento chegaria errado).
  # A resposta sai direto do curl, sem passar por variavel (cada $( ) e cada | abre um processo, caro com a maquina cheia).
  cabecalho
  local op=(-s --fail-with-body -m "$((TEMPO + 30))" -X POST -H @"$HDR" -H "Expect:" "${EXTRA[@]}"
    -H "Content-Type: text/plain; charset=utf-8" --data-binary "$SRC" "$URL/$ROTA")
  if [ "$SRC" = "@-" ]; then curl "${op[@]}" < <(printf '%s' "$ENTRADA"); else curl "${op[@]}"; fi
}

if [ ! -f "$TOKENF" ]; then
  [ "$ROTA" = "sair" ] && { echo "servidor nao esta no ar"; exit 0; }
  abre
fi
envia; CODIGO=$?
if [ $CODIGO -eq 7 ]; then            # 7 = conexao recusada: nao ha servidor na porta
  [ "$ROTA" = "sair" ] && { echo "servidor nao esta no ar na porta $PORTA"; exit 0; }
  abre; envia; CODIGO=$?
fi
# 22 = o servidor respondeu com erro (4xx ou 5xx), e o texto ja saiu
if [ $CODIGO -ne 0 ] && [ $CODIGO -ne 22 ]; then
  [ "$ROTA" = "sair" ] && [ $CODIGO -eq 52 ] && { echo "saindo sem salvar"; exit 0; }
  echo "ERRO: curl saiu com codigo $CODIGO"; exit 3
fi
echo
[ $CODIGO -eq 0 ] && exit 0
exit 1
}
