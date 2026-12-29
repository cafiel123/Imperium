"Carregador do pacote Imperium-Otimiza (agente B, 25/12/2026): medição (ImperiumEstatistica, ImperiumMedida, ImperiumLinhaDeBase) e otimizações (ImperiumCru, ImperiumCorte, Imperium).
 Precisa do sistema (ImperiumTexto, ImperiumJson, ImperiumArquivo, ImperiumPasta, ImperiumBash, ImperiumHttp) e da ponte do banco já na imagem. A bancada (Imperium-Otimiza-Bancada.st) fica fora."
(Smalltalk includesKey: #ImperiumTexto) ifFalse: [ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\sistema\carrega.st') asFileEntry].
#('Imperium-Otimiza-Base.st' 'Imperium-Otimiza.st') do: [:n |
	(((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\otimiza\') , n) asFileEntry readStreamDo: [:s | s fileInInformingTo: [:p | nil]]].
'ok'
