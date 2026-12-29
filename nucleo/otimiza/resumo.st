"Resumo ponderado (agente B): lê bancada_resultado.json e linha_de_base.json de %LOCALAPPDATA%\imperium_trabalho\imperium_B e grava nucleo\otimiza\resumo_ponderado.md.
 Rodar: roda_cuis.ps1 -Script ...\otimiza\resumo.st -Imagem agente_B_banc (imagem com o sistema; a bancada é carregada aqui)."
| raiz local interm r b txt arq |
raiz := (Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']).
local := Smalltalk imageName asFileEntry parent parent parent parent pathName.
interm := local , '\imperium_trabalho\imperium_B'.
(Smalltalk includesKey: #ImperiumBancada) ifFalse: [(raiz , '\nucleo\otimiza\Imperium-Otimiza-Bancada.st') asFileEntry readStreamDo: [:s | s fileInInformingTo: [:p | nil]]].
r := (ImperiumJson deArquivo: interm , '\bancada_resultado.json') dado.
b := (ImperiumJson deArquivo: interm , '\linha_de_base.json') dado.
txt := (Smalltalk at: #ImperiumBancada) resumo: r linhaDeBase: b.
arq := ImperiumArquivo em: raiz , '\nucleo\otimiza\resumo_ponderado.md'.
arq existe ifTrue: [arq gravar: txt substituindo: true] ifFalse: [arq gravar: txt].
'ok'
