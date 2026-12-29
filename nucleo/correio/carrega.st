"Carrega a família Correio (mensagem montada como dado; ponte com o Outlook atrás de confirmação). Requer a imagem do Imperium; carrega nucleo\caixa e a expressão regular da nucleo\cascata se faltarem.
 Uso: ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\correio\carrega.st') asFileEntry"
(Smalltalk includesKey: #ImperiumCom) ifFalse: [Error signal: 'nucleo\correio: falta a imagem do Imperium (ImperiumCom)'].
(Smalltalk includesKey: #ImperiumCaixa) ifFalse: [
	ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\caixa\carrega.st') asFileEntry].
(Smalltalk includesKey: #ImperiumCascataRegex) ifFalse: [
	ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\cascata\carrega.st') asFileEntry].
#('Imperium-Correio' 'Imperium-Correio-Outlook') do: [:n |
	ChangeSet fileIn: (((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\correio\') , n , '.st') asFileEntry].
