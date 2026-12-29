"Último carregador da montagem (27/12/2026): com todas as famílias já na imagem, relê os cartões e deixa pronto o índice da busca do imperium_ajuda.
 Sem este passo a primeira busca depois de abrir o servidor leria os comentários de todos os métodos (uns 6 s); com ele, só relê a classe que mudar.
 Uso: a última linha do montagem\pacotes.txt; à mão, ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\mcp\carrega_indice.st') asFileEntry."
(Smalltalk includesKey: #ImperiumAjuda) ifFalse: [
	Compiler evaluate: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\mcp\carrega.st') asFileEntry fileContents].
(Smalltalk at: #ImperiumAjuda) carregaCartoes: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\mcp\cartoes'); esqueceIndice; atualizaIndice
