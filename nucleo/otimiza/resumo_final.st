"Resumo final do agente B (fase 1 + fase 2): junta bancada_resultado.json, _fase2 e _com e pondera pela linha de base (linha_de_base_fase2.json).
 Rodar: roda_cuis.ps1 -Script ...\otimiza\resumo_final.st -Imagem final_B_banc [S09,S10,G01,G05]. Grava nucleo\otimiza\resumo_final.md (ou _conservador.md, sem as tarefas da lista)."
| raiz local interm ts lat b txt arq fora sufixo |
raiz := (Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']).
local := Smalltalk imageName asFileEntry parent parent parent parent pathName.
interm := local , '\imperium_trabalho\imperium_B'.
(raiz , '\nucleo\otimiza\Imperium-Otimiza-Bancada.st') asFileEntry readStreamDo: [:s | s fileInInformingTo: [:p | nil]].
fora := (Smalltalk startUpScriptArguments at: 1 ifAbsent: ['nenhuma']) subStrings: ','.
sufixo := (fora includes: 'nenhuma') ifTrue: [''] ifFalse: ['_conservador'].
ts := OrderedCollection new.
#('' '_fase2' '_com') do: [:suf | | r |
	r := (ImperiumJson deArquivo: interm , '\bancada_resultado' , suf , '.json') dado.
	lat := r at: 'latencia_modelo_ms'.
	ts addAll: ((r at: 'tarefas') reject: [:t | fora includes: (t at: 'id')])].
b := (ImperiumJson deArquivo: interm , '\linha_de_base_fase2.json') dado.
txt := (Smalltalk at: #ImperiumBancada) resumoGeral: ts asArray latencia: lat linhaDeBase: b.
arq := ImperiumArquivo em: raiz , '\nucleo\otimiza\resumo_final' , sufixo , '.md'.
arq existe ifTrue: [arq gravar: txt substituindo: true] ifFalse: [arq gravar: txt].
'ok'
