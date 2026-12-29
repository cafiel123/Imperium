"Carrega o Imperium Helper (ImperiumHelper e o quemSou de todo objeto) e as descrições das classes que vieram sem comentário.
 Não depende de outro pacote; usa o ImperiumCru se a família otimiza estiver na imagem. Vai no fim do pacotes.txt, depois de todas as famílias.
 Uso: Compiler evaluate: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\helper\carrega.st') asFileEntry fileContents"
ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\helper\Imperium-Helper.st') asFileEntry.
ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\helper\Imperium-Helper-Descricoes.st') asFileEntry.
(Smalltalk at: #ImperiumHelper) esquece.
#carregado
