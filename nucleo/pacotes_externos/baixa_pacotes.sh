#!/usr/bin/env bash
# Baixa (ou confere) os pacotes externos do Cuis em %LOCALAPPDATA%\Programs\Cuis\Packages\Externos,
# cada repositório fixo no commit que passou nos testes (29/12/2026). Sem acento nos comandos de propósito.
#   bash "G:/Meu Drive/Imperium/nucleo/pacotes_externos/baixa_pacotes.sh"
# Trocar de versão = mudar o commit aqui, rodar testa_pacotes.st numa imagem de rascunho e remontar a imagem.
set -u
E="${LOCALAPPDATA//\\//}/Programs/Cuis/Packages/Externos"
mkdir -p "$E"
# pasta | repositório | commit
while IFS='|' read -r pasta repo commit; do
  [ -z "$pasta" ] && continue
  if [ ! -d "$E/$pasta/.git" ]; then git clone -q "https://github.com/$repo" "$E/$pasta" || { echo "ERRO clone $repo"; continue; }; fi
  git -C "$E/$pasta" cat-file -e "$commit" 2>/dev/null || git -C "$E/$pasta" fetch -q origin
  git -C "$E/$pasta" -c advice.detachedHead=false checkout -q "$commit" && echo "ok $pasta $commit" || echo "ERRO checkout $pasta $commit"
done <<'LISTA'
Calendars|Cuis-Smalltalk/Calendars|f98c8ca8936b6dc0aaaf9e980388d88bce663457
Measures|Cuis-Smalltalk/Measures|a4e7e24e9454df2a450bbc7b30be120e050895bb
Numerics|Cuis-Smalltalk/Numerics|a050fb94fa84ceb9f87f31041b88e99f4fdb93ee
Cuis-Smalltalk-Refactoring|hernanwilkinson/Cuis-Smalltalk-Refactoring|835d6d6c602ba5f934299ff2f03ea5f6308b0f15
Cuis-Smalltalk-Mail|snfeld/Cuis-Smalltalk-Mail|37e24b6e1a2f4a4f79193557e8ac496eda895a38
LISTA
