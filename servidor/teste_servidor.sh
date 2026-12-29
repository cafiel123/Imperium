#!/bin/bash
# Teste do servidor do Imperium numa COPIA da imagem final (Imperium_teste, porta 47301), nunca na Imperium.
#   bash teste_servidor.sh [--sem-ocioso]
#   TESTE_IMAGEM, TESTE_PORTA e TESTE_PASTA trocam a copia, a porta e a pasta de saida (duas baterias ao mesmo tempo)
# Copia Imperium.image para Imperium_teste.image, roda os testes e fecha so o Squeak que abriu (pelo pid).
# Resultado: uma linha "ok ..." ou "FALHOU ..." por teste em %LOCALAPPDATA%/imperium_trabalho/imperium_S/teste_servidor.txt
AQUI="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
IMPERIUM="$AQUI/imperium.sh"
TI="${TESTE_IMAGEM:-Imperium_teste}"; TP="${TESTE_PORTA:-47301}"   # quem roda ao mesmo tempo que outro usa as suas
[ "$TI" = Imperium ] && { echo "TESTE_IMAGEM nao pode ser a Imperium"; exit 1; }
export CUIS_EVAL_IMAGE="$TI" CUIS_EVAL_PORT="$TP"
LA="$(cygpath -u "$LOCALAPPDATA")"
PASTA="${TESTE_PASTA:-$LA/imperium_trabalho/imperium_S}"; mkdir -p "$PASTA"
SAIDA="$PASTA/teste_servidor.txt"; : > "$SAIDA"
IMG="$LA/Programs/Cuis/CuisImage"
ESTADO="$LA/imperium_trabalho/cuis_servidores/$TI.txt"
URL="http://127.0.0.1:$TP"
OK=0; FALHA=0
r() { if [ "$1" = ok ]; then OK=$((OK+1)); else FALHA=$((FALHA+1)); fi; echo "$1 $2" | tee -a "$SAIDA"; }
confere() { # nome esperado obtido
  if [ "$2" = "$3" ]; then r ok "$1: ${3:0:120}"; else r FALHOU "$1: esperado [${2:0:80}] veio [${3:0:200}]"; fi; }
ms() { date +%s%3N; }
pid_teste() { sed -n 's/^pid=//p' "$ESTADO" 2>/dev/null | tr -d '\r'; }
vivo() { [ -n "$1" ] && powershell.exe -NoProfile -Command "if (Get-Process -Id $1 -ErrorAction SilentlyContinue) { 'sim' } else { 'nao' }" | tr -d '\r'; }
conta_squeak() { powershell.exe -NoProfile -Command "@(Get-CimInstance Win32_Process -Filter \"Name='Squeak.exe'\" | Where-Object { \$_.CommandLine -like '*$TI.image*' }).Count" | tr -d '\r'; }
fecha() { powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$(cygpath -w "$AQUI/fecha_imperium.ps1")" -Imagem $TI | tr -d '\r'; }

ORIGEM="${TESTE_ORIGEM:-Imperium}"   # imagem copiada para o teste (TESTE_ORIGEM=Imperium_S para a montada dos fontes novos)
[ -n "$TESTE_SAIDA" ] && { SAIDA="$TESTE_SAIDA"; : > "$SAIDA"; }
TOKENF="${CUIS_EVAL_TOKEN_FILE:-$LOCALAPPDATA/imperium_trabalho/imperium_token.txt}"
fecha >/dev/null
cp "$IMG/$ORIGEM.image" "$IMG/$TI.image"; cp "$IMG/$ORIGEM.changes" "$IMG/$TI.changes"
echo "origem: $ORIGEM.image $(date +%H:%M)" >> "$SAIDA"

# 0. RAM acima do limite: nao abre, uma linha, saida 2 (limite de 1 % para forcar; espera de 4 s em vez de 60); com o servidor fora do ar
export CUIS_EVAL_RAM_ESPERA=4
t0=$(ms); v="$(CUIS_EVAL_RAM_MAX=1 "$IMPERIUM" '3 + 4')"; c=$?; t1=$(ms)
[ $((t1-t0)) -ge 4000 ] && r ok "RAM alta: esperou antes de recusar ($((t1-t0)) ms)" || r FALHOU "RAM alta: recusou em $((t1-t0)) ms, sem esperar"
[ $c -eq 2 ] && [[ "$v" == "ERRO: RAM em "*"(limite 1 %)"*"espera" ]] && [ "$(printf '%s\n' "$v" | wc -l)" -eq 1 ] && r ok "imperium.sh com RAM alta nao abre: ${v:0:90}" || r FALHOU "imperium.sh com RAM alta: [$v] saida $c"
v="$(powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$(cygpath -w "$AQUI/imperium.ps1")" -Porta $TP -Imagem $TI -RamMax 1 '3 + 4' | tr -d '\r')"; c=${PIPESTATUS[0]}
[[ "$v" == "ERRO: RAM em "*"(limite 1 %)"*"espera" ]] && [ "$(printf '%s\n' "$v" | wc -l)" -eq 1 ] && r ok "imperium.ps1 com RAM alta nao abre: ${v:0:90}" || r FALHOU "imperium.ps1 com RAM alta: [$v]"
v="$(CUIS_EVAL_RAM_MAX=1 powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$(cygpath -w "$AQUI/abre_imperium.ps1")" -Porta $TP -Imagem $TI)"; c=$?; v="${v//$'\r'/}"
[ $c -eq 3 ] && [[ "$v" == "ERRO: RAM em "*"(limite 1 %)"*"espera" ]] && r ok "abre_imperium.ps1 direto (caminho do MCP) com RAM alta nao abre, saida 3" || r FALHOU "abre_imperium.ps1 com RAM alta: [$v] saida $c"
unset CUIS_EVAL_RAM_ESPERA
confere "RAM alta: nenhum Squeak aberto" "0" "$(conta_squeak)"
# 1. subida sob demanda
t0=$(ms); v="$("$IMPERIUM" '3 + 4')"; t1=$(ms)
confere "subida sob demanda pelo imperium.sh ($((t1-t0)) ms)" "7" "$v"
confere "ping" "ok" "$("$IMPERIUM" -ping)"
confere "RAM alta com o servidor no ar: responde" "7" "$(CUIS_EVAL_RAM_MAX=1 "$IMPERIUM" '3 + 4')"
# 2. token
v="$(curl -s -X POST --data-binary '3+4' "$URL/eval")"; confere "sem token = 403" "recusado: token ausente ou invalido" "$v"
v="$(curl -s -X POST -H 'X-Token: errado' --data-binary '3+4' "$URL/eval")"; confere "token errado = 403" "recusado: token ausente ou invalido" "$v"
# 3. erros em uma linha
v="$("$IMPERIUM" '1/0')"; c=$?; n=$(printf '%s\n' "$v" | wc -l)
[ $c -eq 1 ] && [ "$n" -eq 1 ] && [[ "$v" == "ERRO: ZeroDivide"* ]] && r ok "erro em uma linha, saida 1: $v" || r FALHOU "erro em uma linha: [$v] linhas $n saida $c"
v="$("$IMPERIUM" -pilha '1/0')"; n=$(printf '%s\n' "$v" | wc -l)
[ "$n" -gt 1 ] && r ok "-pilha traz $n linhas" || r FALHOU "-pilha: $n linhas"
v="$("$IMPERIUM" '3 + ')"; n=$(printf '%s\n' "$v" | wc -l)
[[ "$v" == "ERRO DE SINTAXE"* ]] && [ "$n" -eq 1 ] && r ok "sintaxe em uma linha: ${v:0:100}" || r FALHOU "sintaxe: [$v]"
v="$("$IMPERIUM" 'xyz := 3')"; [[ "$v" == "ERRO: variavel nao declarada: xyz"* ]] && r ok "nao declarada: ${v:0:60}" || r FALHOU "nao declarada: [$v]"
v="$("$IMPERIUM" "PopUpMenu confirm: 'apagar?'")"; [[ "$v" == ERRO*interacao* ]] && r ok "interacao bloqueada: ${v:0:90}" || r FALHOU "interacao: [${v:0:200}]"
t0=$(ms); v="$("$IMPERIUM" -t 2 '(Delay forSeconds: 10) wait. 1')"; t1=$(ms)
[[ "$v" == "TEMPO ESGOTADO"* ]] && [ $((t1-t0)) -lt 5000 ] && r ok "tempo esgotado em $((t1-t0)) ms" || r FALHOU "tempo esgotado: [$v] $((t1-t0)) ms"
confere "servidor segue depois do tempo esgotado" "2" "$("$IMPERIUM" '1 + 1')"
# 4. corte e acento
v="$("$IMPERIUM" 'String new: 5000 withAll: $a')"; [ ${#v} -lt 2100 ] && [[ "$v" == *"+3002 caracteres" ]] && r ok "corte padrao: ${#v} caracteres (${v: -20})" || r FALHOU "corte padrao: ${#v} [${v: -40}]"
v="$("$IMPERIUM" -max 0 'String new: 5000 withAll: $a')"; confere "-max 0 = sem corte (5002 com aspas)" "5002" "${#v}"
v="$("$IMPERIUM" -max 10 -bruto 'String new: 50 withAll: $b')"; [[ "$v" == "bbbbbbbbbb"*"+40 caracteres" ]] && r ok "-max 10 -bruto: $v" || r FALHOU "-max 10: [$v]"
confere "acento ida e volta" "'ação é ç 漢字' 11" "$("$IMPERIUM" -bruto "| t | t := 'ação é ç 漢字'. t printString, ' ', t size printString")"
# 5. chunks por -f
F="$PASTA/chunk_teste.st"
printf "Object subclass: #ImperiumTesteChunk\n\tinstanceVariableNames: ''\n\tclassVariableNames: ''\n\tpoolDictionaries: ''\n\tcategory: 'Imperium-Teste'!\n\n!ImperiumTesteChunk class methodsFor: 'x'!\nresposta\n\t^42! !\n" > "$F"
confere "-f arquivo em chunks" "'fileIn ok'" "$("$IMPERIUM" -f "$F")"
confere "classe do chunk responde" "42" "$("$IMPERIUM" '(Smalltalk at: #ImperiumTesteChunk) resposta')"
# 6. ponte de processos por dentro do servidor
confere "ponte de processos: bash" "42" "$("$IMPERIUM" -bruto "(ImperiumProcesso bash: 'echo \$((40+2))') saida withBlanksTrimmed")"
confere "ponte de processos: powershell" "ok ps" "$("$IMPERIUM" -bruto "(ImperiumProcesso powershell: 'Write-Output \"ok ps\"') saida withBlanksTrimmed")"
confere "ponte de processos: cmd" "ok cmd" "$("$IMPERIUM" -bruto "(ImperiumProcesso cmd: 'echo ok cmd') saida withBlanksTrimmed")"
v="$("$IMPERIUM" -bruto "(ImperiumProcesso cmd: 'echo 1') printString")"; [[ "$v" == *"cmd ok 0"* ]] && r ok "ImperiumSaida numa linha: $v" || r FALHOU "ImperiumSaida: [$v]"
# 7. ponte do banco por dentro do servidor (so leitura)
confere "ponte do banco: select 1+1" "2" "$("$IMPERIUM" "| p | ImperiumPontePg arquivoConfiguracao: ((ImperiumLibPq variavel: 'IMPERIUM_PG_ENV') ifNil: [(ImperiumLibPq variavel: 'LOCALAPPDATA'), '\\imperium_trabalho\\pg_leitura.env']). p := ImperiumPontePg new. [p valor: 'select 1+1'] ensure: [p desconectar]")"
# 7b. rota /diga (linguagem natural) e comentario da classe
v="$("$IMPERIUM" -diga 'quantos arquivos há na pasta?')"; c=$?
if [ "$("$IMPERIUM" "Smalltalk includesKey: #ImperiumNatural")" = "true" ]; then
  [ $c -eq 0 ] && [ -n "$v" ] && r ok "/diga com ImperiumNatural: ${v:0:100}" || r FALHOU "/diga com ImperiumNatural: [$v] saida $c"
else
  [[ "$v" == "linguagem natural não carregada"* ]] && [ $c -eq 0 ] && r ok "/diga sem ImperiumNatural: ${v:0:60}" || r FALHOU "/diga sem ImperiumNatural: [$v] saida $c"
  # substituto so nesta copia da imagem, para conferir a rota (texto com acento, corte e erro em uma linha)
  "$IMPERIUM" "| c | c := Object subclass: #ImperiumNatural instanceVariableNames: '' classVariableNames: '' poolDictionaries: '' category: 'Imperium-Teste'. c class compile: 'respondeTexto: t (t beginsWith: ''erro'') ifTrue: [^1/0]. ^''entendi: '', t'. 1" > /dev/null
  confere "/diga com substituto do ImperiumNatural" "entendi: olá, mundo" "$("$IMPERIUM" -diga 'olá, mundo')"
  v="$("$IMPERIUM" -diga 'erro de propósito')"; c=$?
  [ $c -eq 1 ] && [[ "$v" == "ERRO: ZeroDivide"* ]] && [ "$(printf '%s\n' "$v" | wc -l)" -eq 1 ] && r ok "/diga com erro em uma linha: $v" || r FALHOU "/diga erro: [$v] saida $c"
  "$IMPERIUM" "(Smalltalk at: #ImperiumNatural) removeFromSystem. 1" > /dev/null
fi
v="$(curl -s -X POST --data-binary 'oi' "$URL/diga")"; confere "/diga sem token = 403" "recusado: token ausente ou invalido" "$v"
v="$("$IMPERIUM" -bruto "ImperiumServidor comment")"; [[ "$v" == "Servidor HTTP local"* ]] && r ok "comentario do ImperiumServidor: ${v:0:50}" || r FALHOU "comentario: [${v:0:80}]"
# 8. corpo grande
for n in 102400 1048576; do { printf "'"; head -c $n /dev/zero | tr '\0' a; printf "' size"; } > "$PASTA/corpo_$n.st"; done
t0=$(ms); v="$("$IMPERIUM" -f "$PASTA/corpo_102400.st")"; t1=$(ms); confere "corpo de 100 KB ($((t1-t0)) ms)" "102400" "$v"
t0=$(ms); v="$("$IMPERIUM" -f "$PASTA/corpo_1048576.st")"; t1=$(ms); confere "corpo de 1 MB ($((t1-t0)) ms)" "1048576" "$v"
# 9. cinco requisicoes simultaneas (cada uma espera 2 s)
t0=$(ms)
for i in 1 2 3 4 5; do ( "$IMPERIUM" "(Delay forSeconds: 2) wait. $i * 10" > "$PASTA/sim_$i.txt" ) & done; wait
t1=$(ms); v="$(cat "$PASTA"/sim_?.txt | tr '\n' ' ')"
[ "$v" = "10 20 30 40 50 " ] && [ $((t1-t0)) -lt 5000 ] && r ok "5 simultaneas em $((t1-t0)) ms: $v" || r FALHOU "5 simultaneas: [$v] $((t1-t0)) ms"
# 10. imperium.ps1
confere "imperium.ps1" "7" "$(powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$(cygpath -w "$AQUI/imperium.ps1")" -Porta $TP -Imagem $TI '3 + 4' | tr -d '\r')"
# 11. salvar, sair e reabrir (o servidor religa sozinho na imagem salva)
"$IMPERIUM" 'Smalltalk at: #ImperiumMarcaTeste put: 2026' > /dev/null
v="$("$IMPERIUM" -salvar)"; [[ "$v" == salvo* ]] && r ok "salvar: $v" || r FALHOU "salvar: [$v]"
p="$(pid_teste)"; "$IMPERIUM" -sair > /dev/null; sleep 2
confere "sair encerra o processo $p" "nao" "$(vivo "$p")"
confere "reabre a imagem salva e acha a marca" "2026" "$("$IMPERIUM" 'Smalltalk at: #ImperiumMarcaTeste')"
fecha > /dev/null
# 12. duas subidas ao mesmo tempo
( "$IMPERIUM" '1' > "$PASTA/dupla_1.txt" ) & ( "$IMPERIUM" '2' > "$PASTA/dupla_2.txt" ) & wait
confere "duas subidas juntas respondem" "1 2" "$(cat "$PASTA/dupla_1.txt") $(cat "$PASTA/dupla_2.txt")"
confere "duas subidas juntas: um Squeak so" "1" "$(conta_squeak)"
fecha > /dev/null
# 12b. defeitos achados pelo agente T (25/12/2026); cada um falhava antes da correcao
"$IMPERIUM" '1' > /dev/null
privada() { powershell.exe -NoProfile -Command "[int]((Get-Process -Id $(pid_teste)).PrivateMemorySize64 / 1MB)" | tr -d '\r'; }
cru() { # metodo caminho cabecalhos-extra corpo -> primeira linha da resposta
  exec 3<>/dev/tcp/127.0.0.1/$TP || { echo "sem conexao"; return; }
  printf '%s %s HTTP/1.1\r\nHost: 127.0.0.1\r\nX-Token: %s\r\n%sConnection: close\r\n\r\n%s' "$1" "$2" "$(<"$TOKENF")" "$3" "$4" >&3
  timeout 6 cat <&3 | head -1 | tr -d '\r'; exec 3<&-; }
v="$(cru POST /eval '' '3+4')"; [[ "$v" == *" 411 "* ]] && r ok "T10: POST sem Content-Length = 411: $v" || r FALHOU "T10: POST sem Content-Length: [$v]"
v="$(curl -s -o /dev/null -w '%{http_code}' -X POST -H @"${TOKENF%.*}.hdr" -H 'Transfer-Encoding: chunked' --data-binary '3+4' "$URL/eval")"
confere "T10: corpo em partes (chunked) = 411" "411" "$v"
v="$(curl -s -w ' %{http_code}' -X POST -H @"${TOKENF%.*}.hdr" -H 'Origin: http://exemplo.invalid' -H 'Content-Type: text/plain' --data-binary '3+4' "$URL/eval")"
[[ "$v" == recusado*" 403" ]] && r ok "T11: Origin de navegador com token valido = 403: ${v:0:60}" || r FALHOU "T11: Origin: [$v]"
m0=$(privada)
for i in 1 2 3 4 5; do eval "exec $((10+i))<>/dev/tcp/127.0.0.1/$TP"; printf 'POST /eval HTTP/1.1\r\nHost: x\r\nContent-Length: 62914560\r\n\r\n' >&$((10+i)); done
sleep 3; m1=$(privada)
for i in 1 2 3 4 5; do eval "exec $((10+i))<&-"; done
[ $((m1 - m0)) -lt 60 ] && r ok "T4: Content-Length de 60 MB sem token em 5 conexoes nao reserva memoria: ${m0} -> ${m1} MB" || r FALHOU "T4: memoria ${m0} -> ${m1} MB"
confere "T4: servidor segue no ar" "ok" "$("$IMPERIUM" -ping)"
t0=$(ms); v="$("$IMPERIUM" -t 1 '[(Delay forSeconds: 20) wait] ensure: [(Delay forSeconds: 20) wait]. 1')"; t1=$(ms)
[[ "$v" == "TEMPO ESGOTADO"* ]] && [ $((t1-t0)) -lt 6000 ] && r ok "T9: espera dentro de ensure: (2 x 20 s) com -t 1 responde em $((t1-t0)) ms" || r FALHOU "T9: [$v] em $((t1-t0)) ms"
v="$("$IMPERIUM" '[[true] whileTrue] forkAt: Processor userSchedulingPriority. 1')"
t0=$(ms); v2="$("$IMPERIUM" -t 4 '3+4')"; t1=$(ms)
confere "T3: laco deixado por forkAt: nao trava a chamada seguinte ($((t1-t0)) ms)" "7" "$v2"
v="$("$IMPERIUM" "(Process allInstances select: [:p | p isTerminated not and: [p priority = Processor userBackgroundPriority and: [p name = 'unnamed']]]) size > 0")"
confere "T3: o laco deixado desceu para a prioridade de fundo" "true" "$v"
( "$IMPERIUM" -t 2 '[[true] whileTrue] ensure: [[true] whileTrue]' > "$PASTA/ensure_laco.txt" ) &
sleep 6
t0=$(ms); v="$("$IMPERIUM" -ping)"; v2="$("$IMPERIUM" -t 5 '1 + 1')"; t1=$(ms)
[ "$v" = ok ] && [ "$v2" = 2 ] && r ok "T1: laco dentro de ensure: nao congela o servidor (ping e 1+1 em $((t1-t0)) ms)" || r FALHOU "T1: ping [$v] 1+1 [$v2]"
wait
confere "T1: a chamada do laco respondeu 504" "TEMPO ESGOTADO" "$(cut -c1-14 "$PASTA/ensure_laco.txt")"
v="$("$IMPERIUM" -bruto "| p | p := ImperiumPontePg default. [(p valor: 'select 1') printString, ' ', ((p printString includesSubString: 'senha') or: [p printString includesSubString: 'PASSWORD']) printString] ensure: [p desconectar]")"
confere "b: banco achado sozinho pelo servidor (IMPERIUM_PG_ENV), sem senha no printString" "1 false" "$v"
confere "d: aviso de .changes nao limpo desligado" "false" "$("$IMPERIUM" "Preferences at: #warnAndOfferLastUserChanges")"
v="$("$IMPERIUM" -salvar)"; v2="$("$IMPERIUM" '6 * 7')"
[[ "$v" == salvo* ]] && [ "$v2" = 42 ] && r ok "a: /salvar sem sair e a imagem segue respondendo: $v" || r FALHOU "a: salvar [$v] depois [$v2]"
fecha > /dev/null
# 12c. token em arquivo proprio: o imperium.sh passa o arquivo ao abre_imperium.ps1 (-Token), servidor e cliente usam o mesmo
TOK2="$PASTA/token_teste_S.txt"; rm -f "$TOK2" "${TOK2%.*}.hdr"
confere "token proprio (CUIS_EVAL_TOKEN_FILE) sobe e responde" "10" "$(CUIS_EVAL_TOKEN_FILE="$TOK2" "$IMPERIUM" '5 + 5')"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$(cygpath -w "$AQUI/fecha_imperium.ps1")" -Imagem $TI -Token "$(cygpath -w "$TOK2")" > /dev/null
rm -f "$TOK2" "${TOK2%.*}.hdr"
# 13. ociosidade de 1 min (o padrao e 20)
if [ "$1" != "--sem-ocioso" ]; then
  CUIS_EVAL_OCIOSO=1 "$IMPERIUM" '1' > /dev/null; p="$(pid_teste)"; t0=$(ms)
  while [ "$(vivo "$p")" = "sim" ] && [ $(( $(ms) - t0 )) -lt 100000 ]; do sleep 5; done
  t1=$(ms)
  [ "$(vivo "$p")" = "nao" ] && [ $((t1-t0)) -ge 55000 ] && r ok "ocioso 1 min: saiu sozinho em $(( (t1-t0)/1000 )) s" || r FALHOU "ocioso 1 min: vivo=$(vivo "$p") $(( (t1-t0)/1000 )) s"
fi
fecha > /dev/null
echo "RESUMO: $OK ok / $FALHA falha(s)" | tee -a "$SAIDA"
